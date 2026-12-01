// The crowd: what each outdoor rat feels from the rats around it, from the
// spatial hash at the start of the frame. Separation keeps a little personal
// space (distance-based, so the Colony reads as many rats, not a smear);
// alignment lets a rat take on its neighbours' run.
#pragma once

#include "sim_core.h"

namespace plaag {

// Fills c.sep_x/sep_z (this frame's push apart, as a displacement) and
// c.nb_vx/nb_vz (mean neighbour velocity; the rat's own when alone) and
// c.crowding (summed overlap, so a evenly packed rat reads as crowded too).
void crowd_pass(SimCore &c, float delta);

} // namespace plaag
