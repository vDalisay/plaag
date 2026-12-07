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

// Sewer Kings: a grown Brute is wider than a hash cell, so after the crowd pass
// each one shoves the rats under its own body out of the way (and is shoved a
// little back). Only grown Brutes are looked at; each sees a bounded number.
void king_push(SimCore &c, float delta);

} // namespace plaag
