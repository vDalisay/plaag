// One frame of the Colony sim: the Follow's trail and plan (follow.h), the
// crowd pass (crowd.h), then every follower rat's timers, Maturing, house
// states, Feeding, Surge targets, danger escapes, movement (movement.h),
// Bites and MultiMesh packing.
#pragma once

#include "sim_core.h"

namespace plaag {

void prepare_colony(SimCore &c, float delta);
void finish_colony(SimCore &c, float delta);
inline void step_colony(SimCore &c, float delta) {
	prepare_colony(c, delta);
	finish_colony(c, delta);
}

// Rebuilds the rat spatial hash (outdoor rats only).
void rebuild_spatial_hash(SimCore &c);

// The first danger zone holding (px, pz), or -1.
int zone_at(const SimCore &c, float px, float pz);

} // namespace plaag
