// Immutable wall and obstacle masks shared with the street. Only the Colony
// writes the follower flow field and its BFS scratch buffers.
#pragma once

#include <cstdint>
#include <vector>

namespace plaag {

struct NavGrid {
	float bx = -34.0f; // bounds position
	float bz = -34.0f;
	float bw = 68.0f; // bounds size
	float bh = 68.0f;
	float wall_cell = 0.5f;
	float flow_cell = 1.0f;
	int w_cols = 0;
	int w_rows = 0;
	const uint8_t *solid = nullptr;
	const float *push_x = nullptr, *push_z = nullptr;

	int f_cols = 0;
	int f_rows = 0;
	const uint8_t *f_solid = nullptr;
	std::vector<float> flow_x, flow_z;
	std::vector<int32_t> dist;
	std::vector<int32_t> queue;
	std::vector<int32_t> flow_stamp;
	int generation = 0;
	int last_goal_c = -9999;
	int last_goal_r = -9999;

	bool has_walls() const { return w_cols > 0; }
	float end_x() const { return bx + bw; }
	float end_z() const { return bz + bh; }

	// Resolves world (x, z) out of walls and District bounds (NavField.resolve_xy).
	void resolve(float &x, float &z) const;
	// Recomputes the BFS toward `goal` when the goal moves into a new cell.
	void update_flow(float goal_x, float goal_z);
	// Caches the downhill direction of one flow cell, the first time it is read this BFS.
	void solve_cell(int idx, int r, int c);
};

} // namespace plaag
