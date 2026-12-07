#include "render_pack.h"

namespace plaag {

Rgb coat_of(const SimCore &c, int i) {
	const Params &p = c.params;
	const float h = fposmod(c.rats.phase[i] * 7.31f, 1.0f);
	const Rgb col = h < PIEBALD ? lerp_rgb(p.coat_light, p.coat_cream, 0.35f) : lerp_rgb(p.coat_brown, p.coat_dark, h * 0.5f);
	return c.rats.is_pup[i] != 0 ? lerp_rgb(col, p.coat_cream, 0.25f) : col;
}

// A leap (Black Lightning; air_h below 0): no tumble. The rat flies nose first
// along its yaw, stretched out at the gallop, off its haunches with the nose up
// and down onto its forepaws, in drawings stepped at twelve a second.
static void pack_leap(SimCore &c, int i, float scl) {
	const Rats &r = c.rats;
	const float len = std::fmax(r.air_len[i], 0.01f);
	const float u = clampf(r.air_t[i] / len, 0.0f, 1.0f);
	const float posed = std::fmin(1.0f, std::floor(r.air_t[i] * 12.0f + 0.5f) / 12.0f / len);
	const float pitch = (0.5f - posed) * 0.9f;
	const float ca = std::cos(r.yaw[i]), sa = std::sin(r.yaw[i]);
	const float cp = std::cos(pitch), sp = std::sin(pitch);
	const float m[3][3] = {
		{ -ca, -sa * sp, -sa * cp },
		{ 0.0f, cp, -sp },
		{ sa, -ca * sp, -ca * cp },
	};
	// Long and thin in the air, longest at the top of the arc.
	const float stretch = 1.18f + 0.22f * std::sin(u * PI);
	const float axis[3] = { scl * 0.88f, scl * 0.88f, scl * stretch };
	float *b = next_slot(c, i);
	for (int k = 0; k < 3; k++) {
		b[k * 4 + 0] = m[k][0] * axis[0];
		b[k * 4 + 1] = m[k][1] * axis[1];
		b[k * 4 + 2] = m[k][2] * axis[2];
	}
	b[3] = r.pos_x[i];
	b[7] = 0.05f + 4.0f * (-r.air_h[i]) * u * (1.0f - u);
	b[11] = r.pos_z[i];
	write_colour(c, b, i);
	b[15] = 1.0f;
}

void pack_thrown(SimCore &c, int i, float scl) {
	const Rats &r = c.rats;
	if (r.air_h[i] < 0.0f) {
		pack_leap(c, i, scl);
		return;
	}
	const float len = std::fmax(r.air_len[i], 0.01f);
	const float u = clampf(r.air_t[i] / len, 0.0f, 1.0f);
	const float posed = std::floor(r.air_t[i] * 12.0f) / 12.0f / len;
	// One turn for a short throw, two for a long one, and a roll of its own.
	const float turn = -TAU * posed * (r.air_h[i] > 1.2f ? 2.0f : 1.0f);
	const float roll = std::sin(r.phase[i] * 5.0f) * 0.9f * std::sin(posed * PI);
	const float ca = std::cos(r.yaw[i]), sa = std::sin(r.yaw[i]);
	const float cp = std::cos(turn), sp = std::sin(turn);
	const float cr = std::cos(roll), sr = std::sin(roll);
	const float big = scl * (1.0f + 0.22f * std::sin(u * PI));
	// Yaw, then pitch about its side, then roll about its length; the mesh faces -Z.
	const float m[3][3] = {
		{ -ca * cr - sa * sp * sr, ca * sr - sa * sp * cr, -sa * cp },
		{ cp * sr, cp * cr, -sp },
		{ sa * cr - ca * sp * sr, -sa * sr - ca * sp * cr, -ca * cp },
	};
	float *b = next_slot(c, i);
	for (int k = 0; k < 3; k++) {
		b[k * 4 + 0] = m[k][0] * big;
		b[k * 4 + 1] = m[k][1] * big;
		b[k * 4 + 2] = m[k][2] * big;
	}
	b[3] = r.pos_x[i];
	b[7] = 0.02f + 4.0f * r.air_h[i] * u * (1.0f - u) + 0.12f * std::fabs(std::sin(turn * 0.5f));
	b[11] = r.pos_z[i];
	write_colour(c, b, i);
	b[15] = 1.0f;
}

void pack_outdoor(SimCore &c, int i, float vx, float vz, float step_dt, bool eating) {
	Rats &r = c.rats;
	const float a = r.yaw[i];
	const float ca = std::cos(a);
	const float sa = std::sin(a);
	float scl = c.scale_of(i);
	float bob = std::fabs(std::sin(c.time * 18.0f + r.phase[i])) * 0.05f * std::fmin((vx * vx + vz * vz) * 0.08f, 1.0f);
	const float spop = r.spawn_pop[i];
	if (spop > 0.0f) {
		const float pt = clampf(1.0f - spop / 0.34f, 0.0f, 1.0f);
		bob += std::sin(pt * PI) * 0.68f;
		scl *= lerpf(0.35f, 1.18f, std::sin(pt * PI * 0.85f));
		r.spawn_pop[i] = std::fmax(0.0f, spop - step_dt);
	} else if (spop < 0.0f) {
		const float mt = clampf(1.0f + spop / 0.28f, 0.0f, 1.0f);
		const float bump = std::sin(mt * PI);
		bob += bump * 0.28f;
		scl *= 1.0f + 0.48f * bump;
		r.spawn_pop[i] = std::fmin(0.0f, spop + step_dt);
	}
	float lz_off = 0.0f;
	float stretch = 1.0f;
	const float lt = r.lunge_t[i];
	if (lt != INF) {
		const float k = lt < 0.06f ? (lt / 0.06f) : (1.0f - (lt - 0.06f) / (LUNGE_TIME - 0.06f));
		lz_off = 0.38f * k;
		stretch = 1.0f + 0.26f * k;
	}
	const float sx = scl / std::sqrt(stretch);
	const float sz = scl * stretch;
	float *b = next_slot(c, i);
	// Local half-turn for the -Z-facing mesh; lunge offsets still use movement yaw.
	b[0] = -ca * sx;
	b[1] = 0.0f;
	b[2] = -sa * sz;
	b[3] = r.pos_x[i] + sa * lz_off;
	b[4] = 0.0f;
	b[5] = scl;
	b[6] = 0.0f;
	b[7] = bob;
	b[8] = sa * sx;
	b[9] = 0.0f;
	b[10] = -ca * sz;
	b[11] = r.pos_z[i] + ca * lz_off;
	write_colour(c, b, i);
	// The opaque fur shader reads alpha as pose weight. Zero means feeding.
	b[15] = eating ? 0.0f : 0.25f + 0.75f * clampf((vx * vx + vz * vz) * 0.15f, 0.0f, 1.0f);
}

} // namespace plaag
