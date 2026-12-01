// The Lead Rat's breadcrumb trail: a ring buffer of points dropped every
// TRAIL_STEP units along the path the Lead Rat took. The Follow stream lies
// along it, so the Colony flows the way the Lead Rat went (round houses,
// through alleys) instead of cutting straight at it.
//
// Every point also remembers how much open ground lies either side of the
// path (scanned on the wall grid when it is dropped), which is how wide the
// stream may spread there: a column in an alley, a broad river in a square.
#pragma once

#include <cstdint>
#include <vector>

#include "nav_grid.h"

namespace plaag {

constexpr int TRAIL_CAP = 8192;
constexpr float TRAIL_STEP = 0.35f;
// How far either side of the path the open-ground scan looks.
constexpr float TRAIL_SCAN = 16.0f;

struct TrailPoint {
	float x = 0.0f;
	float z = 0.0f;
	float d = 0.0f; // arc length from the start of the trail
	float tx = 1.0f; // unit tangent (direction the Lead Rat was going)
	float tz = 0.0f;
	float ext_l = 0.0f; // open ground to the left (along -normal) and right (+normal)
	float ext_r = 0.0f;
};

// A point on the trail, interpolated.
struct TrailSample {
	float x = 0.0f;
	float z = 0.0f;
	float tx = 1.0f;
	float tz = 0.0f;
	float ext_l = 0.0f;
	float ext_r = 0.0f;
};

struct Trail {
	std::vector<TrailPoint> pts = std::vector<TrailPoint>(TRAIL_CAP);
	int64_t n = 0; // points ever dropped; the newest is n - 1
	float head_d = 0.0f; // arc length at the Lead Rat itself
	float head_x = 0.0f;
	float head_z = 0.0f;
	float head_tx = 1.0f;
	float head_tz = 0.0f;

	const TrailPoint &at(int64_t k) const { return pts[(size_t)(k % TRAIL_CAP)]; }
	int64_t oldest() const { return n > TRAIL_CAP ? n - TRAIL_CAP : 0; }
	float tail_d() const { return n > 0 ? at(oldest()).d : head_d; }

	// Starts a fresh trail at (x, z).
	void reset(const NavGrid &nav, float x, float z);
	// The Lead Rat is at (x, z) now: drops points along the way it moved.
	void advance(const NavGrid &nav, float x, float z);
	// The trail at arc length `d` (clamped to the stored part).
	TrailSample sample(float d) const;

private:
	void drop(const NavGrid &nav, float x, float z, float tx, float tz);
};

// Open ground from (x, z) along (dx, dz), up to TRAIL_SCAN. A thin obstacle
// (a well, a cart) is looked past, so the stream can split round it.
float open_ground(const NavGrid &nav, float x, float z, float dx, float dz);

// True when (x, z) is inside a wall cell or outside the District.
bool is_blocked(const NavGrid &nav, float x, float z);

// True when the straight line between two points crosses a wall (0.5 u steps).
bool line_blocked(const NavGrid &nav, float x0, float z0, float x1, float z1);

} // namespace plaag
