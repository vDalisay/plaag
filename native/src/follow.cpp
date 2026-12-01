#include "follow.h"

#include <algorithm>
#include <cmath>

namespace plaag {

namespace {

// Width the stream may take at `s` behind the Lead Rat: the open ground there,
// capped at the comet's width there (a narrow tip at the Lead Rat, its full
// width a little behind, tapering toward the tail over the comet's length).
float stream_width_at(float ext_l, float ext_r, float s, float w_max, float l_shape) {
	const float tip = 0.35f + 0.65f * clampf((s - LEAD_GAP) / 2.0f, 0.0f, 1.0f);
	const float taper = 1.0f - TAPER * clampf((s - 0.2f * l_shape) / l_shape, 0.0f, 1.0f);
	// Rats keep their own half-width off the walls.
	return std::max(0.9f, std::min(ext_l + ext_r - WALL_CLEAR, w_max * taper)) * tip;
}

// How many rats a unit of stream holds at `s`, as a width (times
// 1/spacing^2 per unit length): its width, plus some climbing over each other
// in a chokepoint.
float stream_capacity(float ext_l, float ext_r, float s, float w_max, float l_shape) {
	const float w = stream_width_at(ext_l, ext_r, s, w_max, l_shape);
	return w * (1.0f + CHOKE_PACK * clampf((3.0f - w) * 0.5f, 0.0f, 1.0f));
}

void record_lead_velocity(SimCore &c) {
	FollowState &fs = c.follow;
	const int k = fs.hist_n % FollowState::HIST;
	fs.hist_t[k] = c.time;
	fs.hist_vx[k] = c.lead.vx;
	fs.hist_vz[k] = c.lead.vz;
	fs.hist_n++;
	// The Lead Rat's velocity at a few delays, for the ripple down the head.
	const float ripple = std::max(0.0f, c.params.follow.ripple);
	const int have = std::min(fs.hist_n, FollowState::HIST);
	int back = 0; // walks from the newest sample backwards
	for (int d = 0; d < FollowState::DELAYS; d++) {
		const float want_t = c.time - ripple * (float)d / (float)(FollowState::DELAYS - 1);
		while (back + 1 < have) {
			const int kk = ((fs.hist_n - 1 - back) % FollowState::HIST + FollowState::HIST) % FollowState::HIST;
			if (fs.hist_t[kk] <= want_t) {
				break;
			}
			back++;
		}
		const int kk = ((fs.hist_n - 1 - back) % FollowState::HIST + FollowState::HIST) % FollowState::HIST;
		fs.delayed_vx[d] = fs.hist_vx[kk];
		fs.delayed_vz[d] = fs.hist_vz[kk];
	}
}

// Open ground either side of the trail at `s` behind the Lead Rat, the
// narrowest over the next two units toward the Lead Rat, so the stream
// funnels in before an alley instead of piling against its walls.
void open_at(const Trail &tr, float s, float &ext_l, float &ext_r) {
	ext_l = TRAIL_SCAN;
	ext_r = TRAIL_SCAN;
	for (int k = 0; k < 3; k++) {
		const float sk = std::max(0.0f, s - (float)k);
		const TrailSample ts = tr.sample(tr.head_d - sk);
		ext_l = std::min(ext_l, ts.ext_l);
		ext_r = std::min(ext_r, ts.ext_r);
	}
}

// The open ground round the stopped Lead Rat, ring by ring: rays out from it
// stop at the first wall, so a pool by a house fills the open side.
void plan_pool_rings(SimCore &c) {
	StreamPlan &pl = c.plan;
	const LeadInput &L = c.lead;
	const int n = std::max(c.follow.ranked, 1);
	const float need = POOL_R0 * POOL_R0 * PI + (float)n * pl.area;
	constexpr int RAYS = 32;
	bool open[RAYS];
	int walled[RAYS]; // rings in a row this ray has run through a wall
	for (int q = 0; q < RAYS; q++) {
		open[q] = true;
		walled[q] = 0;
	}
	pl.ring_area.clear();
	float cum = 0.0f;
	for (int ring = 0; ring < MAX_POOL_RINGS; ring++) {
		const float r0 = (float)ring * POOL_DR;
		const float rm = r0 + POOL_DR * 0.5f;
		int n_open = 0;
		for (int q = 0; q < RAYS; q++) {
			if (!open[q]) {
				continue;
			}
			const float ang = (float)q * (TAU / (float)RAYS);
			if (ring > 0 && is_blocked(c.nav, L.x + std::cos(ang) * rm, L.z + std::sin(ang) * rm)) {
				// A thin thing (a well, a cart) only shades the ground right
				// behind it; a house closes the ray.
				walled[q]++;
				if ((float)walled[q] * POOL_DR >= POOL_THIN) {
					open[q] = false;
				}
				continue;
			}
			walled[q] = 0;
			n_open++;
		}
		// Never less than a sliver, so a pool in a dead end still has somewhere to go.
		const float frac = std::max(0.08f, (float)n_open / (float)RAYS);
		cum += frac * PI * ((r0 + POOL_DR) * (r0 + POOL_DR) - r0 * r0);
		pl.ring_area.push_back(cum);
		if (cum >= need * 1.05f) {
			break;
		}
	}
}

void plan_stream(SimCore &c) {
	FollowState &fs = c.follow;
	StreamPlan &pl = c.plan;
	const Trail &tr = c.trail;
	const FollowTuning &t = c.params.follow;
	const int n = fs.ranked;
	pl.mode.resize(n);
	pl.x.resize(n);
	pl.z.resize(n);
	pl.tx.resize(n);
	pl.tz.resize(n);
	pl.c_off.resize(n);
	pl.half.resize(n);
	pl.s.resize(n);
	const float a = t.spacing * t.spacing;
	pl.area = a * std::max(0.2f, t.pool_spacing);
	const float big = (float)std::max(n, 1) / 400.0f;
	const float w_max = clampf(t.stream_width * std::pow(big, WIDTH_GROWTH), 1.0f, 40.0f);
	const float l_shape = std::max(3.0f, t.stream_length * std::pow(big, LENGTH_GROWTH));
	// Keep enough walked trail for a stream stretched thin down an alley.
	fs.start_d = std::max(fs.start_d, std::max(tr.tail_d(), tr.head_d - (l_shape * 4.0f + 20.0f)));
	const float l_avail = std::max(0.0f, tr.head_d - fs.start_d);

	if (fs.stopped || fs.pooled) {
		plan_pool_rings(c);
	}

	// How many rats the comet holds over its length (on the ground walked so
	// far, and as at the trail's start beyond it); packs denser when the
	// Colony would not fit, up to DENSITY_MAX, then grows longer.
	constexpr float DS = 0.35f;
	float cap = 0.0f;
	for (float s = LEAD_GAP; s < l_shape * 1.2f; s += DS) {
		float el, er;
		open_at(tr, std::min(s, l_avail), el, er);
		cap += stream_capacity(el, er, s, w_max, l_shape) * DS / a;
	}
	pl.density = clampf((float)n / std::max(cap, 1.0f), 1.0f, std::max(1.0f, t.packing));
	const float per = pl.density / a; // rats per unit area

	// Lay the ranks along the trail (nominal places, before the drain).
	int k = 0;
	float s = LEAD_GAP;
	float cum = 0.0f;
	while (k < n) {
		float el, er;
		open_at(tr, std::min(s, l_avail), el, er);
		const float step_cap = std::max(stream_capacity(el, er, s, w_max, l_shape) * DS * per, 1e-3f);
		const float next = cum + step_cap;
		while (k < n && (float)k + 0.5f <= next) {
			pl.s[k] = s + ((float)k + 0.5f - cum) / step_cap * DS;
			k++;
		}
		cum = next;
		s += DS;
	}

	// Shift by the drain and look each place up on the trail. Rats further
	// back than the walked trail make for its start at a run (just out of a
	// pool: the whole pool pours after the Lead Rat at once).
	for (k = 0; k < n; k++) {
		const float se = pl.s[k] - fs.drained;
		pl.s[k] = se;
		// Draining in after a stop, a place that reaches its ring of the pool
		// joins the pool there (rather than piling into the stream's head).
		const bool in_pool = fs.stopped && se <= pool_radius(pl, k);
		if (fs.pooled || se <= 0.0f || in_pool) {
			pl.mode[k] = PLAN_POOL;
			continue;
		}
		if (se > l_avail + 0.01f) {
			pl.mode[k] = PLAN_CATCH_UP;
			continue;
		}
		pl.mode[k] = PLAN_STREAM;
		// Far back, follow a smoothed trail: rats there cut the corners.
		const TrailSample ts = tr.sample(tr.head_d - se);
		float px = ts.x;
		float pz = ts.z;
		float tx = ts.tx;
		float tz = ts.tz;
		const float w = clampf((se - CUT_FROM) * CORNER_CUT, 0.0f, 3.0f);
		if (w > 0.2f) {
			const TrailSample fa = tr.sample(tr.head_d - std::max(0.0f, se - w));
			const TrailSample fb = tr.sample(tr.head_d - std::min(l_avail, se + w));
			const float mx = (fa.x + ts.x + fb.x) / 3.0f;
			const float mz = (fa.z + ts.z + fb.z) / 3.0f;
			if (!is_blocked(c.nav, mx, mz)) {
				px = mx;
				pz = mz;
			}
			const float dx = fa.x - fb.x;
			const float dz = fa.z - fb.z;
			const float dl = std::sqrt(dx * dx + dz * dz);
			if (dl > 0.1f) {
				tx = dx / dl;
				tz = dz / dl;
			}
		}
		pl.x[k] = px;
		pl.z[k] = pz;
		pl.tx[k] = tx;
		pl.tz[k] = tz;
		float el, er;
		open_at(tr, se, el, er);
		const float half = stream_width_at(el, er, se, w_max, l_shape) * 0.5f;
		pl.half[k] = half;
		// Keep the band inside the open ground either side of the path.
		const float lo = -el + half;
		const float hi = er - half;
		pl.c_off[k] = lo <= hi ? clampf(0.0f, lo, hi) : (er - el) * 0.5f;
	}
	const TrailSample st = tr.sample(fs.start_d);
	pl.start_x = st.x;
	pl.start_z = st.z;
	pl.start_tx = st.tx;
	pl.start_tz = st.tz;
}

// Hands out lanes across the stream in the order the rats already run in, a
// block of ranks at a time (Adults and Pups apart), so the stream fills its
// whole width without rats cutting across each other to reach their lanes.
// Rats off the walked trail keep the lanes they had.
void assign_lanes(SimCore &c) {
	Rats &r = c.rats;
	const FollowState &fs = c.follow;
	const std::vector<float> &side = c.rank_side;
	std::vector<int> by_rank(fs.ranked, -1);
	for (int i = 0; i < r.count; i++) {
		if (r.rank[i] >= 0 && r.rank[i] < fs.ranked) {
			by_rank[r.rank[i]] = i;
		}
	}
	std::vector<int> group;
	for (int b = 0; b < fs.ranked; b += LANE_BLOCK) {
		for (int pup = 0; pup < 2; pup++) {
			group.clear();
			for (int k = b; k < std::min(fs.ranked, b + LANE_BLOCK); k++) {
				const int i = by_rank[k];
				if (i >= 0 && (int)(r.is_pup[i] != 0) == pup && !std::isnan(side[i])) {
					group.push_back(i);
				}
			}
			const int m = (int)group.size();
			if (m < 2) {
				continue;
			}
			std::sort(group.begin(), group.end(), [&](int x, int y) { return side[x] < side[y]; });
			for (int j = 0; j < m; j++) {
				const int i = group[j];
				// A little of the rat's own wobble, so the lanes don't read as rows.
				const float jitter = (std::fmod(r.phase[i], TAU) / TAU - 0.5f) * 0.8f;
				r.lane[i] = clampf(-1.0f + 2.0f * ((float)j + 0.5f + jitter) / (float)m, -1.0f, 1.0f);
			}
		}
	}
}

// True when the way to the Lead Rat through the streets is much longer than
// the straight line from (x, z), `straight` away (a house is in between).
bool walled_off(const NavGrid &nav, float x, float z, float straight) {
	if (nav.f_cols <= 0 || nav.last_goal_c <= -9999 || !nav.has_walls()) {
		return false;
	}
	const int fc = clampi((int)((x - nav.bx) / nav.flow_cell), 0, nav.f_cols - 1);
	const int fr = clampi((int)((z - nav.bz) / nav.flow_cell), 0, nav.f_rows - 1);
	const int d = nav.dist[(size_t)fr * nav.f_cols + fc];
	return d < 0 || (float)d * nav.flow_cell > straight * 1.5f + 3.0f;
}

} // namespace

float pool_radius(const StreamPlan &pl, int pidx) {
	const float want = POOL_R0 * POOL_R0 * PI + ((float)pidx + 0.5f) * pl.area;
	const std::vector<float> &ra = pl.ring_area;
	if (ra.empty()) {
		return std::sqrt(want / PI);
	}
	const auto it = std::lower_bound(ra.begin(), ra.end(), want);
	if (it == ra.end()) {
		// Past the table: carry on as open ground.
		const float r_end = (float)ra.size() * POOL_DR;
		return std::sqrt(r_end * r_end + (want - ra.back()) / PI);
	}
	const int ring = (int)(it - ra.begin());
	const float below = ring > 0 ? ra[ring - 1] : 0.0f;
	const float f = (want - below) / std::max(1e-4f, *it - below);
	return ((float)ring + clampf(f, 0.0f, 1.0f)) * POOL_DR;
}

void rank_colony(SimCore &c) {
	Rats &r = c.rats;
	FollowState &fs = c.follow;
	const NavGrid &nav = c.nav;
	const Trail &tr = c.trail;
	const bool use_dist = nav.f_cols > 0 && nav.last_goal_c > -9999;
	struct Entry {
		float key;
		int i;
	};
	// The walked trail, sampled: a streaming rat is ranked by how far back
	// along it it is (not by straight distance to the Lead Rat, which would
	// always hand the head to the rats nearest the path and keep it narrow).
	struct Mark {
		float x, z, s, tx, tz;
	};
	std::vector<Mark> marks;
	const float lo = std::max(fs.start_d, tr.tail_d());
	if (!fs.pooled && tr.head_d - lo > 1.0f) {
		for (float d = tr.head_d; d >= lo; d -= RANK_STEP) {
			const TrailSample ts = tr.sample(d);
			marks.push_back({ ts.x, ts.z, tr.head_d - d, ts.tx, ts.tz });
		}
	}
	std::vector<float> &side = c.rank_side; // across the stream (+right), or NaN off the trail
	side.assign(r.count, NAN);
	std::vector<Entry> adults;
	std::vector<Entry> pups;
	adults.reserve(r.count);
	for (int i = 0; i < r.count; i++) {
		if (r.state[i] >= FUNNEL_IN || r.raiding[i] != 0) {
			r.rank[i] = -1;
			r.pool_rank[i] = -1;
			continue;
		}
		const float px = r.pos_x[i];
		const float pz = r.pos_z[i];
		if (!marks.empty()) {
			// The nearest trail mark; where the trail doubles back, the one
			// nearest the Lead Rat among the near ties.
			float best = INF;
			for (const Mark &m : marks) {
				best = std::min(best, (px - m.x) * (px - m.x) + (pz - m.z) * (pz - m.z));
			}
			const float tie = (std::sqrt(best) + 1.0f) * (std::sqrt(best) + 1.0f);
			for (const Mark &m : marks) {
				const float ex = px - m.x;
				const float ez = pz - m.z;
				if (ex * ex + ez * ez > tie) {
					continue;
				}
				if (best <= RANK_REACH * RANK_REACH && !line_blocked(nav, px, pz, m.x, m.z)) {
					// Back along the trail from the mark, less however far ahead of it the rat is.
					const float key = m.s - (ex * m.tx + ez * m.tz);
					side[i] = ex * -m.tz + ez * m.tx;
					(r.is_pup[i] != 0 ? pups : adults).push_back({ key, i });
				}
				break;
			}
			if (!std::isnan(side[i])) {
				continue;
			}
		}
		const float dx = px - c.lead.x;
		const float dz = pz - c.lead.z;
		const float eu = std::sqrt(dx * dx + dz * dz);
		float key = eu;
		if (use_dist) {
			// How far back it is by the streets, not as the crow flies.
			const int fc = clampi((int)((r.pos_x[i] - nav.bx) / nav.flow_cell), 0, nav.f_cols - 1);
			const int fr = clampi((int)((r.pos_z[i] - nav.bz) / nav.flow_cell), 0, nav.f_rows - 1);
			const int d = nav.dist[(size_t)fr * nav.f_cols + fc];
			if (d >= 0) {
				key = (float)d * nav.flow_cell + eu * 0.05f;
			}
		}
		(r.is_pup[i] != 0 ? pups : adults).push_back({ key, i });
	}
	auto by_key = [&](const Entry &x, const Entry &y) {
		return x.key != y.key ? x.key < y.key : r.id[x.i] < r.id[y.i];
	};
	std::sort(adults.begin(), adults.end(), by_key);
	std::sort(pups.begin(), pups.end(), by_key);
	const int na = (int)adults.size();
	const int np = (int)pups.size();
	fs.ranked = na + np;
	fs.ranked_pups = np;
	fs.band_lo = fs.band_hi = 0;
	int k = 0;
	if (c.params.pup_shelter && np > 0 && na > 0) {
		// Sheltered Brood: Adults at the head and the tail, the Pups' band between.
		const int head = (na * 2 + 5) / 10;
		const int tail = (na * 2 + 5) / 10;
		const int mid_a = na - head - tail;
		for (int q = 0; q < head; q++) {
			r.rank[adults[q].i] = k++;
		}
		fs.band_lo = k;
		int ai = head;
		int pi = 0;
		while (ai < head + mid_a || pi < np) {
			const bool take_pup = pi < np && (ai >= head + mid_a || pups[pi].key <= adults[ai].key);
			if (take_pup) {
				r.rank[pups[pi++].i] = k++;
			} else {
				r.rank[adults[ai++].i] = k++;
			}
		}
		fs.band_hi = k;
		for (; ai < na; ai++) {
			r.rank[adults[ai].i] = k++;
		}
		// The pool: Pups in the middle, then Adults, each in stream order.
		std::vector<Entry> all;
		all.reserve(fs.ranked);
		for (const Entry &e : adults) {
			all.push_back({ (float)r.rank[e.i] + 1.0e6f, e.i });
		}
		for (const Entry &e : pups) {
			all.push_back({ (float)r.rank[e.i], e.i });
		}
		std::sort(all.begin(), all.end(), [](const Entry &x, const Entry &y) { return x.key < y.key; });
		for (int q = 0; q < (int)all.size(); q++) {
			r.pool_rank[all[q].i] = q;
		}
	} else {
		for (const Entry &e : adults) {
			r.rank[e.i] = k;
			r.pool_rank[e.i] = k;
			k++;
		}
		for (const Entry &e : pups) {
			r.rank[e.i] = k;
			r.pool_rank[e.i] = k;
			k++;
		}
	}
	assign_lanes(c);
}

void follow_begin(SimCore &c, float delta) {
	FollowState &fs = c.follow;
	const LeadInput &L = c.lead;
	Trail &tr = c.trail;
	const FollowTuning &t = c.params.follow;
	const float jump = fs.have_lead ? std::hypot(L.x - fs.prev_x, L.z - fs.prev_z) : INF;
	if (!fs.have_lead || jump > 4.0f) {
		// First frame, or the Lead Rat was moved (respawn): a fresh trail, all pooled.
		tr.reset(c.nav, L.x, L.z);
		fs.start_d = tr.head_d;
		fs.drained = 0.0f;
		fs.pooled = true;
		fs.have_lead = true;
		c.dirty_layout = true;
	}
	const float before = tr.head_d;
	tr.advance(c.nav, L.x, L.z);
	const float moved = tr.head_d - before;
	fs.prev_x = L.x;
	fs.prev_z = L.z;
	fs.stopped = std::hypot(L.vx, L.vz) < 0.4f;
	record_lead_velocity(c);

	// Standing: the stream keeps flowing in along the trail. Running: it
	// streams out behind (out of a pool, the whole pool pours after it).
	float drain = 0.0f;
	if (fs.stopped) {
		if (!fs.pooled) {
			drain = std::max(0.0f, t.drain_speed);
			fs.drained += drain * delta;
		}
	} else {
		if (fs.pooled) {
			fs.pooled = false;
			fs.start_d = before;
			fs.drained = 0.0f;
		}
		fs.drained = std::max(0.0f, fs.drained - moved);
	}
	const float target_speed = (delta > 0.0f ? moved / delta : 0.0f) + drain;
	fs.stream_speed += (target_speed - fs.stream_speed) * std::fmin(1.0f, 10.0f * delta);

	// Re-rank when the Colony changed, once a second while it streams (rats
	// drift), and when a Surge ends.
	c.rerank_left -= delta;
	const bool surge_ended = c.was_surging && !c.surging;
	c.was_surging = c.surging;
	if (c.dirty_layout || (c.rerank_left <= 0.0f && !fs.pooled) || surge_ended) {
		c.dirty_layout = false;
		c.rerank_left = 1.0f;
		rank_colony(c);
	}
	plan_stream(c);

	// Everyone has flowed in (or it never left): one pool round the Lead Rat,
	// and the walked trail is spent.
	if (fs.stopped && !fs.pooled) {
		const bool all_in = fs.ranked == 0 || c.plan.mode[fs.ranked - 1] == PLAN_POOL || tr.head_d - fs.start_d < 0.5f;
		if (all_in) {
			fs.pooled = true;
			fs.start_d = tr.head_d;
			fs.drained = 0.0f;
			for (int k = 0; k < fs.ranked; k++) {
				c.plan.mode[k] = PLAN_POOL;
			}
		}
	}
}

FollowAim follow_aim(const SimCore &c, int i) {
	FollowAim aim;
	const Rats &r = c.rats;
	const FollowState &fs = c.follow;
	const StreamPlan &pl = c.plan;
	const FollowTuning &t = c.params.follow;
	const LeadInput &L = c.lead;
	const int k = r.rank[i];
	const float px = r.pos_x[i];
	const float pz = r.pos_z[i];
	uint8_t mode = PLAN_POOL;
	if (k >= 0 && k < fs.ranked && k < (int)pl.mode.size()) {
		mode = pl.mode[k];
	}

	if (mode == PLAN_STREAM) {
		float u = r.lane[i];
		if (fs.band_hi > fs.band_lo) {
			if (r.is_pup[i] != 0) {
				u *= 0.45f;
			} else if (k >= fs.band_lo && k < fs.band_hi) {
				u = (u < 0.0f ? -1.0f : 1.0f) * (0.55f + 0.45f * std::fabs(u));
			}
		}
		const float nx = -pl.tz[k]; // +normal: right of the way the Lead Rat went
		const float nz = pl.tx[k];
		const float off = pl.c_off[k] + u * pl.half[k];
		aim.gx = pl.x[k] + nx * off;
		aim.gz = pl.z[k] + nz * off;
		const float s = pl.s[k];
		// The front aims where the Lead Rat is going, not where it is.
		if (!fs.stopped && s < 4.0f) {
			const float w = t.lookahead * (1.0f - s / 4.0f);
			aim.gx += L.vx * w;
			aim.gz += L.vz * w;
		}
		// Feed-forward: the head runs on the Lead Rat's velocity, a little later
		// the further back (the ripple); behind the head, along the trail.
		const float head_w = clampf(1.0f - s / HEAD_LEN, 0.0f, 1.0f);
		const float df = clampf(s / HEAD_LEN, 0.0f, 1.0f) * (float)(FollowState::DELAYS - 1);
		const int d0 = std::min((int)df, FollowState::DELAYS - 2);
		const float dt_ = df - (float)d0;
		const float dvx = fs.delayed_vx[d0] + (fs.delayed_vx[d0 + 1] - fs.delayed_vx[d0]) * dt_;
		const float dvz = fs.delayed_vz[d0] + (fs.delayed_vz[d0 + 1] - fs.delayed_vz[d0]) * dt_;
		const float trail_vx = pl.tx[k] * fs.stream_speed;
		const float trail_vz = pl.tz[k] * fs.stream_speed;
		aim.fx = trail_vx + (dvx - trail_vx) * head_w;
		aim.fz = trail_vz + (dvz - trail_vz) * head_w;
		return aim;
	}

	if (mode == PLAN_CATCH_UP) {
		// No place on the walked trail yet: run for the trail's start, carried
		// along at the stream's pace, so the whole pool pours after the Lead Rat
		// at once rather than queueing for one point (rats there join the
		// stream as it lengthens).
		aim.gx = pl.start_x;
		aim.gz = pl.start_z;
		aim.fx = pl.start_tx * fs.stream_speed;
		aim.fz = pl.start_tz * fs.stream_speed;
		return aim;
	}

	// Pooled round the Lead Rat: a rat further out than the disc its pool rank
	// fills makes for the disc's edge; inside it, it drifts gently in until its
	// neighbours hold it (the crowd push then keeps the pool evenly spaced), so
	// the pool fills from the middle and closes any gap. Sheltered Brood keeps
	// the Adults out of the core the Pups fill. Neighbouring rings stir slowly
	// opposite ways.
	aim.pooled = true;
	const float cx = L.x;
	const float cz = L.z;
	const bool shelter = c.params.pup_shelter && fs.ranked_pups > 0 && fs.ranked > fs.ranked_pups;
	const int pidx = k >= 0 ? (shelter ? r.pool_rank[i] : k) : fs.ranked;
	const float rad = pool_radius(pl, pidx);
	const float ox = px - cx;
	const float oz = pz - cz;
	const float ol = std::sqrt(ox * ox + oz * oz);
	float inner = POOL_R0;
	if (shelter && r.is_pup[i] == 0) {
		// Pups take less room than Adults.
		inner = std::max(inner, pool_radius(pl, (int)((float)fs.ranked_pups * PUP_AREA)));
	}
	const float ux = ol > 1e-3f ? ox / ol : std::cos(r.phase[i]);
	const float uz = ol > 1e-3f ? oz / ol : std::sin(r.phase[i]);
	if (ol > rad) {
		aim.gx = cx + ux * rad;
		aim.gz = cz + uz * rad;
	} else if (ol < inner) {
		aim.gx = cx + ux * inner;
		aim.gz = cz + uz * inner;
	} else if (walled_off(c.nav, px, pz, ol)) {
		// A house between it and the Lead Rat: it waits where it is rather than
		// pressing into the wall (its way round comes once it's past its edge).
		aim.gx = px;
		aim.gz = pz;
	} else {
		// A goal just inside it, so the pull (distance x cohesion) is a drift.
		const float step = std::min(ol - inner, POOL_SETTLE / std::max(0.1f, t.cohesion));
		aim.gx = px - ux * step;
		aim.gz = pz - uz * step;
	}
	if (ol > POOL_R0 && t.pool_churn > 0.0f) {
		const float churn_dir = (((int)(ol / 1.5f)) & 1) ? -1.0f : 1.0f;
		const float w = t.pool_churn * churn_dir / ol;
		aim.fx = -oz * w;
		aim.fz = ox * w;
	}
	return aim;
}

float find_via(const SimCore &c, int i) {
	const Rats &r = c.rats;
	const StreamPlan &pl = c.plan;
	const Trail &tr = c.trail;
	const int k = r.rank[i];
	if (k < 0 || k >= (int)pl.mode.size() || pl.mode[k] != PLAN_STREAM) {
		return -1.0f;
	}
	const float px = r.pos_x[i];
	const float pz = r.pos_z[i];
	const float lo = tr.tail_d();
	float d = tr.head_d - pl.s[k];
	for (int step = 0; step < 32; step++) {
		d -= 2.0f;
		if (d < lo) {
			break;
		}
		const TrailSample ts = tr.sample(d);
		if (!line_blocked(c.nav, px, pz, ts.x, ts.z)) {
			return d;
		}
	}
	return -1.0f;
}

} // namespace plaag
