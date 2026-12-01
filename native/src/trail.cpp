#include "trail.h"

#include <algorithm>
#include <cmath>

namespace plaag {

bool is_blocked(const NavGrid &nav, float x, float z) {
	if (x < nav.bx + 0.35f || z < nav.bz + 0.35f || x > nav.end_x() - 0.35f || z > nav.end_z() - 0.35f) {
		return true;
	}
	if (!nav.has_walls()) {
		return false;
	}
	const int c = (int)((x - nav.bx) / nav.wall_cell);
	const int r = (int)((z - nav.bz) / nav.wall_cell);
	if (c < 0 || r < 0 || c >= nav.w_cols || r >= nav.w_rows) {
		return true;
	}
	return nav.solid[(size_t)r * nav.w_cols + c] != 0;
}

bool line_blocked(const NavGrid &nav, float x0, float z0, float x1, float z1) {
	if (!nav.has_walls()) {
		return false;
	}
	const float dx = x1 - x0;
	const float dz = z1 - z0;
	const float len = std::sqrt(dx * dx + dz * dz);
	const int steps = (int)(len / 0.5f);
	for (int k = 1; k <= steps; k++) {
		const float t = (float)k * 0.5f / len;
		if (is_blocked(nav, x0 + dx * t, z0 + dz * t)) {
			return true;
		}
	}
	return false;
}

float open_ground(const NavGrid &nav, float x, float z, float dx, float dz) {
	constexpr float STEP = 0.4f;
	constexpr float THIN = 1.7f; // obstacles thinner than this are looked past
	float d = STEP;
	while (d <= TRAIL_SCAN) {
		if (is_blocked(nav, x + dx * d, z + dz * d)) {
			// Past a thin obstacle?
			float e = d + STEP;
			bool clear = false;
			while (e <= d + THIN && e <= TRAIL_SCAN) {
				if (!is_blocked(nav, x + dx * e, z + dz * e)) {
					clear = true;
					break;
				}
				e += STEP;
			}
			if (!clear) {
				return std::max(0.0f, d - STEP * 0.5f);
			}
			d = e;
		}
		d += STEP;
	}
	return TRAIL_SCAN;
}

void Trail::reset(const NavGrid &nav, float x, float z) {
	n = 0;
	head_d = 0.0f;
	head_x = x;
	head_z = z;
	drop(nav, x, z, head_tx, head_tz);
}

void Trail::drop(const NavGrid &nav, float x, float z, float tx, float tz) {
	TrailPoint &p = pts[(size_t)(n % TRAIL_CAP)];
	p.x = x;
	p.z = z;
	p.d = head_d;
	p.tx = tx;
	p.tz = tz;
	// Normal = tangent turned right (+normal) / left (-normal).
	p.ext_r = open_ground(nav, x, z, -tz, tx);
	p.ext_l = open_ground(nav, x, z, tz, -tx);
	n++;
}

void Trail::advance(const NavGrid &nav, float x, float z) {
	if (n == 0) {
		reset(nav, x, z);
		return;
	}
	const TrailPoint &last = at(n - 1);
	float dx = x - last.x;
	float dz = z - last.z;
	float len = std::sqrt(dx * dx + dz * dz);
	// Drop points every TRAIL_STEP along the straight line from the last one.
	while (len >= TRAIL_STEP) {
		const TrailPoint &prev = at(n - 1);
		const float tx = dx / len;
		const float tz = dz / len;
		head_d = prev.d + TRAIL_STEP;
		drop(nav, prev.x + tx * TRAIL_STEP, prev.z + tz * TRAIL_STEP, tx, tz);
		const TrailPoint &np = at(n - 1);
		dx = x - np.x;
		dz = z - np.z;
		len = std::sqrt(dx * dx + dz * dz);
	}
	const TrailPoint &nl = at(n - 1);
	head_d = nl.d + len;
	head_x = x;
	head_z = z;
	if (len > 0.05f) {
		head_tx = dx / len;
		head_tz = dz / len;
	} else {
		head_tx = nl.tx;
		head_tz = nl.tz;
	}
}

TrailSample Trail::sample(float d) const {
	TrailSample s;
	if (n == 0 || d >= head_d) {
		const TrailPoint &nl = at(n > 0 ? n - 1 : 0);
		s.x = head_x;
		s.z = head_z;
		s.tx = head_tx;
		s.tz = head_tz;
		s.ext_l = n > 0 ? nl.ext_l : 0.0f;
		s.ext_r = n > 0 ? nl.ext_r : 0.0f;
		return s;
	}
	const TrailPoint &newest = at(n - 1);
	if (d >= newest.d) {
		// Between the newest point and the Lead Rat.
		const float seg = head_d - newest.d;
		const float t = seg > 1e-4f ? (d - newest.d) / seg : 0.0f;
		s.x = newest.x + (head_x - newest.x) * t;
		s.z = newest.z + (head_z - newest.z) * t;
		s.tx = head_tx;
		s.tz = head_tz;
		s.ext_l = newest.ext_l;
		s.ext_r = newest.ext_r;
		return s;
	}
	const int64_t lo_k = oldest();
	const TrailPoint &oldp = at(lo_k);
	if (d <= oldp.d) {
		s.x = oldp.x;
		s.z = oldp.z;
		s.tx = oldp.tx;
		s.tz = oldp.tz;
		s.ext_l = oldp.ext_l;
		s.ext_r = oldp.ext_r;
		return s;
	}
	// Points are TRAIL_STEP apart, so the index is direct.
	int64_t k = lo_k + (int64_t)((d - oldp.d) / TRAIL_STEP);
	k = std::clamp<int64_t>(k, lo_k, n - 2);
	while (k > lo_k && at(k).d > d) {
		k--;
	}
	while (k < n - 2 && at(k + 1).d < d) {
		k++;
	}
	const TrailPoint &a = at(k);
	const TrailPoint &b = at(k + 1);
	const float seg = b.d - a.d;
	const float t = seg > 1e-4f ? std::clamp((d - a.d) / seg, 0.0f, 1.0f) : 0.0f;
	s.x = a.x + (b.x - a.x) * t;
	s.z = a.z + (b.z - a.z) * t;
	float tx = a.tx + (b.tx - a.tx) * t;
	float tz = a.tz + (b.tz - a.tz) * t;
	const float tl = std::sqrt(tx * tx + tz * tz);
	if (tl > 1e-4f) {
		tx /= tl;
		tz /= tl;
	} else {
		tx = b.tx;
		tz = b.tz;
	}
	s.tx = tx;
	s.tz = tz;
	s.ext_l = std::min(a.ext_l, b.ext_l);
	s.ext_r = std::min(a.ext_r, b.ext_r);
	return s;
}

} // namespace plaag
