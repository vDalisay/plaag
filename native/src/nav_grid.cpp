#include "nav_grid.h"

#include <algorithm>
#include <cmath>

namespace plaag {

namespace {
inline int clamp_i(int v, int lo, int hi) { return v < lo ? lo : (v > hi ? hi : v); }
inline float clamp_f(float v, float lo, float hi) { return v < lo ? lo : (v > hi ? hi : v); }
} // namespace

void NavGrid::resolve(float &x, float &z) const {
	x = clamp_f(x, bx + 0.35f, end_x() - 0.35f);
	z = clamp_f(z, bz + 0.35f, end_z() - 0.35f);
	if (w_cols <= 0) {
		return;
	}
	for (int iter = 0; iter < 2; iter++) {
		const int c = clamp_i((int)std::floor((x - bx) / wall_cell), 0, w_cols - 1);
		const int r = clamp_i((int)std::floor((z - bz) / wall_cell), 0, w_rows - 1);
		const int idx = r * w_cols + c;
		if (solid[idx] == 0) {
			break;
		}
		const float px = push_x[idx];
		const float pz = push_z[idx];
		if (px * px + pz * pz > 0.0001f) {
			x += px;
			z += pz;
		} else {
			break;
		}
	}
	x = clamp_f(x, bx + 0.35f, end_x() - 0.35f);
	z = clamp_f(z, bz + 0.35f, end_z() - 0.35f);
}

void NavGrid::update_flow(float goal_x, float goal_z) {
	if (f_cols <= 0) {
		return;
	}
	const int gc = clamp_i((int)std::floor((goal_x - bx) / flow_cell), 0, f_cols - 1);
	const int gr = clamp_i((int)std::floor((goal_z - bz) / flow_cell), 0, f_rows - 1);
	if (gc == last_goal_c && gr == last_goal_r) {
		return;
	}
	last_goal_c = gc;
	last_goal_r = gr;
	std::fill(dist.begin(), dist.end(), -1);
	int head = 0;
	int tail = 0;
	const int start_idx = gr * f_cols + gc;
	// If the goal sits on a solid cell, seed from the nearest open neighbours.
	if (f_solid[start_idx] != 0) {
		bool found = false;
		for (int rad = 1; rad < 4; rad++) {
			for (int dr = -rad; dr <= rad; dr++) {
				for (int dc = -rad; dc <= rad; dc++) {
					const int nr = gr + dr;
					const int nc = gc + dc;
					if (nr >= 0 && nr < f_rows && nc >= 0 && nc < f_cols) {
						const int ni = nr * f_cols + nc;
						if (f_solid[ni] == 0) {
							dist[ni] = 0;
							queue[tail++] = ni;
							found = true;
						}
					}
				}
			}
			if (found) {
				break;
			}
		}
	} else {
		dist[start_idx] = 0;
		queue[tail++] = start_idx;
	}

	while (head < tail) {
		const int cur = queue[head++];
		const int d = dist[cur] + 1;
		const int cr = cur / f_cols;
		const int cc = cur - cr * f_cols;
		if (cc > 0) {
			const int ni = cur - 1;
			if (dist[ni] < 0 && f_solid[ni] == 0) {
				dist[ni] = d;
				queue[tail++] = ni;
			}
		}
		if (cc + 1 < f_cols) {
			const int ni = cur + 1;
			if (dist[ni] < 0 && f_solid[ni] == 0) {
				dist[ni] = d;
				queue[tail++] = ni;
			}
		}
		if (cr > 0) {
			const int ni = cur - f_cols;
			if (dist[ni] < 0 && f_solid[ni] == 0) {
				dist[ni] = d;
				queue[tail++] = ni;
			}
		}
		if (cr + 1 < f_rows) {
			const int ni = cur + f_cols;
			if (dist[ni] < 0 && f_solid[ni] == 0) {
				dist[ni] = d;
				queue[tail++] = ni;
			}
		}
	}
	generation++;
}

void NavGrid::solve_cell(int idx, int r, int c) {
	if (flow_stamp[idx] == generation) {
		return;
	}
	flow_stamp[idx] = generation;
	int best_d = dist[idx];
	if (best_d <= 0) {
		flow_x[idx] = 0.0f;
		flow_z[idx] = 0.0f;
		return;
	}
	float bxv = 0.0f;
	float bzv = 0.0f;
	for (int dr = -1; dr <= 1; dr++) {
		const int nr = r + dr;
		if (nr < 0 || nr >= f_rows) {
			continue;
		}
		for (int dc = -1; dc <= 1; dc++) {
			if (dr == 0 && dc == 0) {
				continue;
			}
			const int nc = c + dc;
			if (nc < 0 || nc >= f_cols) {
				continue;
			}
			// Don't cut diagonally across a wall corner.
			if (dr != 0 && dc != 0 && (f_solid[r * f_cols + nc] != 0 || f_solid[nr * f_cols + c] != 0)) {
				continue;
			}
			const int nd = dist[nr * f_cols + nc];
			if (nd >= 0 && nd < best_d) {
				best_d = nd;
				bxv = (float)dc;
				bzv = (float)dr;
			}
		}
	}
	const float l = std::sqrt(bxv * bxv + bzv * bzv);
	if (l > 0.001f) {
		flow_x[idx] = bxv / l;
		flow_z[idx] = bzv / l;
	} else {
		flow_x[idx] = 0.0f;
		flow_z[idx] = 0.0f;
	}
}

} // namespace plaag
