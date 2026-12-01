// Surge: Adults break off the Follow and swarm the townsfolk round the Lead
// Rat. The Colony picks up to a dozen targets in stable slots; each Adult takes
// the cheapest target (distance plus a cost per rat already on it) and a place
// in the rings round it.
#pragma once

#include "sim_core.h"

namespace plaag {

// The n-th place round a Surge target: rings of ring0 + k * gap, filled in turn.
void ring_offset(const Params &p, int n, float &ox, float &oz);

// The best Surge target slot for a rat at (px, pz), or -1.
int pick_target(const SimCore &c, float px, float pz);

// The Colony refreshed its target slots (0 = free): rats whose target left drop
// it and are re-assigned on their next slice; counts are recounted.
void refresh_targets(SimCore &c, const int64_t *slots, int n);

// Release: every rat drops its Surge target and falls back into the Follow.
void clear_targets(SimCore &c);

} // namespace plaag
