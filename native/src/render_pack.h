// Packing the two rat MultiMeshes (Adults, Pups): a 3x4 transform and the
// rat's colour per visible rat, written straight into flat float buffers.
#pragma once

#include "sim_core.h"

namespace plaag {

// The rat's coat (sRGB, docs/adr/0002): brown, with about one in five a
// piebald pale coat. Fixed per rat (from its phase) so it survives swap-removes.
Rgb coat_of(const SimCore &c, int i);

// The next free slot of the Adult or Pup buffer (and counts it as visible).
inline float *next_slot(SimCore &c, bool pup) {
	if (pup) {
		return &c.pup_buf[(size_t)(c.pup_visible++) * STRIDE];
	}
	return &c.adult_buf[(size_t)(c.adult_visible++) * STRIDE];
}

// Writes the rat's colour: its cached coat, with wounds bleeding it toward red
// (by health lost) and a fresh hit flashing it red for HURT_FLASH s.
inline void write_colour(const SimCore &c, float *b, int i) {
	const Rats &r = c.rats;
	const bool pup = r.is_pup[i] != 0;
	const float mh = pup ? c.params.pup_health : c.params.rat_health;
	if (r.hurt_t[i] <= 0.0f && r.hp[i] >= mh) {
		// Unhurt (nearly every rat): its cached coat, no tint maths.
		const Rgb &cc = r.coat[i];
		b[12] = cc.r;
		b[13] = cc.g;
		b[14] = cc.b;
		return;
	}
	float tk = r.hp[i] < mh ? (1.0f - r.hp[i] / mh) * 0.55f : 0.0f;
	if (r.hurt_t[i] > 0.0f) {
		tk = std::fmin(1.0f, tk + r.hurt_t[i] * 4.0f);
	}
	const Rgb col = lerp_rgb(r.coat[i], c.params.hurt_red, tk);
	b[12] = col.r;
	b[13] = col.g;
	b[14] = col.b;
}

// A rat standing flat on the ground at its position and yaw, scaled by `scl`.
inline void pack_plain(SimCore &c, int i, float scl) {
	const Rats &r = c.rats;
	float *b = next_slot(c, r.is_pup[i] != 0);
	const float ca = std::cos(r.yaw[i]);
	const float sa = std::sin(r.yaw[i]);
	// Local half-turn for the -Z-facing mesh.
	b[0] = -ca * scl;
	b[1] = 0.0f;
	b[2] = -sa * scl;
	b[3] = r.pos_x[i];
	b[4] = 0.0f;
	b[5] = scl;
	b[6] = 0.0f;
	b[7] = 0.02f;
	b[8] = sa * scl;
	b[9] = 0.0f;
	b[10] = -ca * scl;
	b[11] = r.pos_z[i];
	write_colour(c, b, i);
	b[15] = 0.25f;
}

// A rat thrown through the air: an arc, and over and over, a pose at a time.
void pack_thrown(SimCore &c, int i, float scl);

// A running outdoor rat: run bob, the birth hop or maturing pop, and the Bite lunge.
void pack_outdoor(SimCore &c, int i, float vx, float vz, float step_dt, bool eating);

} // namespace plaag
