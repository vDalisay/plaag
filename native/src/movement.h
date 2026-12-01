// How a follower rat moves, whatever it wants (its Follow place, a Surge
// target, a corpse to Feed on, a Raid door, out of a danger zone): the
// caller works out a desired velocity, and move_rat() gives the rat momentum
// (a top acceleration and a top turn rate, so a turn ripples down the stream
// instead of snapping), its crowd push (crowd.h), the push off the Lead Rat,
// and slides it off walls.
#pragma once

#include "sim_core.h"

namespace plaag {

// Per-frame constants shared by every rat's movement.
struct MoveFrame {
	float lpx = 0.0f; // Lead Rat
	float lpz = 0.0f;
	float t_now = 0.0f;
	float top_speed = 6.0f;
	float surge_speed = 7.5f;
	float surge_r2 = 36.0f;
	bool has_nav = false;
	float nav_bx = -34.0f;
	float nav_bz = -34.0f;
	float nav_minx = -33.65f;
	float nav_minz = -33.65f;
	float nav_ex = 33.65f;
	float nav_ez = 33.65f;
	float inv_wcell = 2.0f;
	float inv_fcell = 1.0f;
};

MoveFrame make_move_frame(const SimCore &c);

// Pushes (x, z) out of a wall cell (one O(1) lookup); clamps to the District.
inline void wall_slide(const SimCore &c, const MoveFrame &f, float &x, float &z) {
	const NavGrid &n = c.nav;
	const int wc = clampi((int)((x - f.nav_bx) * f.inv_wcell), 0, n.w_cols - 1);
	const int wr = clampi((int)((z - f.nav_bz) * f.inv_wcell), 0, n.w_rows - 1);
	const int widx = wr * n.w_cols + wc;
	if (n.solid[widx] != 0) {
		x = clampf(x + n.push_x[widx], f.nav_minx, f.nav_ex);
		z = clampf(z + n.push_z[widx], f.nav_minz, f.nav_ez);
	}
}

// A knocked-back rat sliding out its shove.
void knock_slide(SimCore &c, const MoveFrame &f, int i, float step_dt);

// The way from rat `i` to (gx, gz): straight when the line is clear, else the
// flow field toward the Lead Rat (round houses), as long as the goal lies on
// the Lead Rat's side. `check` re-tests the line this frame (rats on a slice);
// otherwise the last answer stands. Returns the distance; (dir_x, dir_z) is unit.
float way_to(SimCore &c, const MoveFrame &f, int i, float gx, float gz, bool check, float &dir_x, float &dir_z);

// Moves rat `i` toward the desired velocity (dvx, dvz) with momentum and a
// turn-rate limit (`agility` scales both), adds its crowd push (times sep_w)
// and the push off the Lead Rat, slides it off walls and turns it to face its
// run. Returns the new velocity in (vx, vz).
void move_rat(SimCore &c, const MoveFrame &f, int i, float dvx, float dvz, float sep_w, float agility,
		float delta, float &vx, float &vz);

} // namespace plaag
