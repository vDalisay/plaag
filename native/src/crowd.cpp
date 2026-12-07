#include "crowd.h"

#include <cmath>

namespace plaag {

namespace {
// Rats looked at, and touching rats counted, per rat (a packed pile stays O(1)).
constexpr int MAX_SCAN = 96;
constexpr int MAX_NEIGHBOURS = 16;
constexpr int CELL_ORDER[9][2] = { { 0, 0 }, { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 }, { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } };
constexpr float ALIGN_R2 = 0.9f * 0.9f;
} // namespace

void crowd_pass(SimCore &c, float delta) {
	Rats &r = c.rats;
	const SpatialHash &h = c.hash;
	const FollowTuning &t = c.params.follow;
	const float inv_cell = 1.0f / HASH_CELL;
	const float strength = std::max(0.0f, t.separation);
	// Resting in a pool, rats keep the pool's roomier spacing (within one
	// hash cell, so the 3x3 cells round a rat still hold all it touches).
	const StreamPlan &pl = c.plan;
	const int planned = std::min(c.follow.ranked, (int)pl.mode.size());
	const float pool_space = std::min(HASH_CELL / std::max(t.spacing, 0.01f), std::sqrt(std::max(1.0f, t.pool_spacing)));
	c.space.resize(r.count);
	for (int i = 0; i < r.count; i++) {
		float sp = t.spacing * (r.is_pup[i] != 0 ? PUP_SPACE : c.params.breed[r.breed[i]].space);
		const int k = r.rank[i];
		if (!c.surging && k >= 0 && k < planned && pl.mode[k] == PLAN_POOL) {
			sp *= pool_space;
		}
		// A big Breed takes more room, but never more than a hash cell holds.
		c.space[i] = std::fmin(sp, HASH_CELL);
	}
	for (int i = 0; i < r.count; i++) {
		c.sep_x[i] = 0.0f;
		c.crowding[i] = 0.0f;
		c.sep_z[i] = 0.0f;
		c.nb_vx[i] = r.vel_x[i];
		c.nb_vz[i] = r.vel_z[i];
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		const float px = r.pos_x[i];
		const float pz = r.pos_z[i];
		const float ri = c.space[i];
		const int gc = clampi(floori((px - h.bx) * inv_cell), 0, h.cols - 1);
		const int gr = clampi(floori((pz - h.bz) * inv_cell), 0, h.rows - 1);
		float push_x = 0.0f;
		float push_z = 0.0f;
		float avx = 0.0f;
		float avz = 0.0f;
		int an = 0;
		int seen = 0;
		int touching = 0;
		float packed = 0.0f;
		// Own cell first, then the ring round it, so a packed pile still sees
		// the rats right on top of it.
		for (int q = 0; q < 9 && seen < MAX_SCAN && touching < MAX_NEIGHBOURS; q++) {
			const int rr = gr + CELL_ORDER[q][0];
			const int cc = gc + CELL_ORDER[q][1];
			if (rr < 0 || rr >= h.rows || cc < 0 || cc >= h.cols) {
				continue;
			}
			for (int j = h.head[(size_t)rr * h.cols + cc]; j >= 0 && seen < MAX_SCAN && touching < MAX_NEIGHBOURS; j = h.next[j]) {
				if (j == i) {
					continue;
				}
				seen++;
				const float dx = px - r.pos_x[j];
				const float dz = pz - r.pos_z[j];
				const float d2 = dx * dx + dz * dz;
				const float rj = c.space[j];
				const float rad = 0.5f * (ri + rj);
				if (d2 < rad * rad) {
					touching++;
					const float d = std::sqrt(d2);
					const float w = (rad - d) * 0.5f; // half the overlap: each rat takes its share
					packed += (rad - d) / rad;
					if (d > 1e-4f) {
						push_x += dx / d * w;
						push_z += dz / d * w;
					} else {
						// Exactly on top of each other: split by each rat's own phase
						// (not its array slot, which a swap-remove changes).
						const float a = r.phase[i] * 3.7f + (float)(r.id[i] & 15);
						push_x += std::sin(a) * w;
						push_z += std::cos(a) * w;
					}
				}
				if (d2 < ALIGN_R2) {
					avx += r.vel_x[j];
					avz += r.vel_z[j];
					an++;
				}
			}
		}
		// Resolve a share of the overlap each frame (`separation` per second).
		const float share = 1.0f - std::exp(-strength * delta);
		float sx = push_x * share;
		float sz = push_z * share;
		// Never shove more than a fraction of the personal space in one frame.
		const float cap = 0.4f * ri;
		const float sl = std::sqrt(sx * sx + sz * sz);
		if (sl > cap) {
			sx *= cap / sl;
			sz *= cap / sl;
		}
		c.sep_x[i] = sx;
		c.crowding[i] = packed;
		c.sep_z[i] = sz;
		if (an > 0) {
			c.nb_vx[i] = avx / (float)an;
			c.nb_vz[i] = avz / (float)an;
		}
	}
}

} // namespace plaag
