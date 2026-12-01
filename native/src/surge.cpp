#include "surge.h"

#include <algorithm>

namespace plaag {

void ring_offset(const Params &p, int n, float &ox, float &oz) {
	float rad = p.swarm_ring0;
	int ring_cap = 8;
	int ring = 0;
	while (n >= ring_cap) {
		n -= ring_cap;
		ring++;
		rad = p.swarm_ring0 + p.swarm_ring_gap * (float)ring;
		ring_cap = std::max(6, floori(TAU * rad / p.swarm_spacing));
	}
	const float a = TAU * ((float)n + 0.5f * (float)(ring % 2)) / (float)ring_cap;
	ox = std::sin(a) * rad;
	oz = std::cos(a) * rad;
}

int pick_target(const SimCore &c, float px, float pz) {
	int best = -1;
	float best_s = INF;
	for (int k = 0; k < (int)c.tg_x.size(); k++) {
		const float tx = c.tg_x[k];
		if (tx == INF) {
			continue;
		}
		const float dx = tx - px;
		const float dz = c.tg_z[k] - pz;
		const float sc = std::sqrt(dx * dx + dz * dz) + (float)c.tg_count[k] * SURGE_CROWD_COST;
		if (sc < best_s) {
			best_s = sc;
			best = k;
		}
	}
	return best;
}

void refresh_targets(SimCore &c, const int64_t *slots, int n) {
	c.tg_count.assign(n, 0);
	Rats &r = c.rats;
	for (int i = 0; i < r.count; i++) {
		const int k = r.tgt[i];
		if (k < 0) {
			continue;
		}
		if (k >= n || slots[k] == 0) {
			r.tgt[i] = -1;
		} else {
			c.tg_count[k]++;
		}
	}
}

void clear_targets(SimCore &c) {
	Rats &r = c.rats;
	for (int i = 0; i < r.count; i++) {
		r.tgt[i] = -1;
	}
	c.tg_count.clear();
	c.tg_x.clear();
	c.tg_z.clear();
}

} // namespace plaag
