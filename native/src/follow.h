// The Follow: how the Colony moves when it is not Surging.
//
// While the Lead Rat moves, the Colony streams along the trail it left (see
// trail.h) as a short, fat comet: a wide head just behind the Lead Rat,
// tapering to the tail. Every outdoor rat holds a rank: rank 0 runs right
// behind the Lead Rat, the last rank at the tail (Pups by default; with
// Sheltered Brood the Pups take a middle band, ringed by Adults). Ranks are
// laid along the trail by how much open ground there is (a column in an
// alley, the full comet in a square), so each rank is a point on the trail
// plus the rat's own lane across it. Far back, the trail is smoothed so the
// tail cuts corners.
//
// When the Lead Rat stops, the stream keeps flowing in along the trail at
// drain_speed and pools round it: every pooled rat drifts gently in until it
// has neighbours all round, so the pool fills from the middle out like a
// liquid (front ranks arrive first and take the middle; Sheltered Brood keeps
// the Adults out of a core the Pups fill), slowly churning. A pool rank only
// caps how far out a rat may sit. When it
// moves off again, the whole pool pours after it at once: rats with no place
// on the walked trail yet run for its start and join the stream as it grows.
// The pool's rings are measured on open ground, so a pool by a house fills
// its open side.
//
// Each frame follow_begin() advances the trail and lays out the plan (one
// entry per rank); follow_aim() turns a rat's rank into a goal and a
// feed-forward velocity. movement.h does the rest (momentum, turn limits,
// crowd pushes, walls).
#pragma once

#include "sim_core.h"

namespace plaag {

// Distance kept clear behind the Lead Rat for its own space (u).
constexpr float LEAD_GAP = 0.9f;
// The head of the stream: within this distance behind the Lead Rat, rats run
// on the Lead Rat's (rippled) velocity; behind it, along the trail.
constexpr float HEAD_LEN = 6.0f;
// Innermost pool radius (the Lead Rat's own space).
constexpr float POOL_R0 = 0.8f;
// How fast a pooled rat drifts in toward the Lead Rat while it has room (u/s):
// the pool settles like a liquid, filling its middle and any gaps.
constexpr float POOL_SETTLE = 1.2f;
// How the comet's head width and length grow with the Colony (powers of count/400).
constexpr float WIDTH_GROWTH = 0.5f;
constexpr float LENGTH_GROWTH = 0.35f;
// How much the comet narrows from its head to its tail (0..1).
constexpr float TAPER = 0.5f;
// How much of the trail (per unit back) a rat smooths over
// when cutting corners (up to 3 u either side).
constexpr float CORNER_CUT = 0.35f;
// How far behind the Lead Rat the corner cutting starts (u).
constexpr float CUT_FROM = 2.0f;
// The pool's open-ground table: ring width (u) and most rings.
constexpr float POOL_DR = 0.5f;
constexpr int MAX_POOL_RINGS = 96;
// Walls thinner than this (u) along a ray do not cut the pool off behind them.
constexpr float POOL_THIN = 2.0f;
// Open ground the stream leaves along walls (a rat's width, both sides).
constexpr float WALL_CLEAR = 0.6f;
// How much tighter the stream packs in a chokepoint (rats climb over each other).
constexpr float CHOKE_PACK = 0.6f;
// Ranking: the walked trail is looked up every RANK_STEP (u); a rat further
// than RANK_REACH from it (or walled off from it) is ranked by its distance
// to the Lead Rat through the streets instead.
constexpr float RANK_STEP = 0.7f;
constexpr float RANK_REACH = 18.0f;
// Ranks handed lanes across the stream together, in the order they run.
constexpr int LANE_BLOCK = 48;
// Crowding (summed overlap, in personal spaces) a follower shrugs off, and
// how much more it takes before it stops pressing toward its place.
constexpr float CROWD_EASY = 0.2f;
constexpr float CROWD_FULL = 1.0f;

// Advances the trail, the stop/drain state and the Lead Rat's velocity
// history, re-ranks when needed, and lays out this frame's plan.
void follow_begin(SimCore &c, float delta);

// Hands out stream and pool ranks to every outdoor, non-Raiding rat.
void rank_colony(SimCore &c);

// Where rat `i` wants to be this frame in the Follow, and the velocity its
// place is moving at (feed-forward).
struct FollowAim {
	float gx = 0.0f;
	float gz = 0.0f;
	float fx = 0.0f;
	float fz = 0.0f;
	bool pooled = false;
};
FollowAim follow_aim(const SimCore &c, int i);

// For a stream rat walled off from its place: the nearest trail point behind
// its place (as a distance along the trail) it can run to in a straight
// line, or -1 when there is none in reach (then it takes the flow field).
float find_via(const SimCore &c, int i);

// How far from the stopped Lead Rat pool rank `pidx` may settle: the radius
// holding that many rats' area of open ground (walls cut the pool's rings).
float pool_radius(const StreamPlan &pl, int pidx);

} // namespace plaag
