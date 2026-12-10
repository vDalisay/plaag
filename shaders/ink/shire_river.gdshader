// The Shire's river (scripts/modes/endless/shire/shire.gd `_lay_river()`), cut after
// the user's concepts (docs/reference/woodcut/shire_scroll_map_by_the_user.png and
// shire_fires_by_the_user.png; the user's ask of 2026-12-10, "the water of this map
// needs to be improved a lot"). It is drawn whole on a ribbon laid along its course:
// UV.x is metres along the river, UV.y across the ribbon (0 the east edge, 1 the
// west), `half_m` metres each side of its line. It runs to the torn paper at its
// head and foot and frays there; the sheet prints none of it. Where a bridge is drawn
// over it (`bridges`, their middles; shire_scroll.gd `_bridge()`: the parapet's arch
// down to the foot of its own arch) it is left out, and the bridge on the sheet shows.
//
// The water is one teal band whose banks wander and are bitten, split by long paper
// cuts into two or three strands; a cut tapers in to a point, runs, and tapers out,
// so the strands part and join again. Slivers of teal peel off its banks; short
// cuts, and families of fine ones, run down with the current in the poses (twelve a
// second; the banks boil in three drawings); here and there the water curls, turning
// slowly; and below each bridge it comes out of the arch in a wake. Paper is where
// nothing is drawn: the sheet shows through.
//
// Below a ravaged Area by the water the river runs red (`blood`, metres along the
// river: it comes in at .x, runs whole to .y, then thins and breaks up to .z; off
// while .w is 0). The blood is one of the river's own strands, as in the user's
// concept: its west strand turns red, a pale cut between it and the teal, and
// swellings run down it faster than the water; red threads drawn out along the
// current mix into the teal beside it. `blood_run` is how far below .x it has run
// yet: when the fire first reaches the water it runs down from the ruin, its front a
// point. Laid as `trickle`, the ribbon is instead the blood's run off the ruin into
// the river, `trickle_len` metres long, the blood running down it first.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

#include "res://shaders/ink/shire_light.gdshaderinc"

uniform vec4 water : source_color = vec4(0.051, 0.478, 0.4, 1.0);
uniform float motion = 1.0;
uniform float fps = 12.0;
// The current, metres a second.
uniform float speed = 0.8;
// The ribbon's half-width, metres.
uniform float half_m = 1.3;
uniform vec4 blood = vec4(0.0);
uniform float blood_run = 1.0e6;
uniform bool trickle = false;
uniform float trickle_len = 1.0;
// The ribbon's first and last metre along (it frays there).
uniform vec2 reach = vec2(-1.0e6, 1.0e6);
uniform vec2 bridges[2];
uniform int bridges_n = 0;

varying vec3 world;

const vec3 RED = vec3(0.451, 0.009, 0.005);

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float wave(float a, float f, float seed) {
	return ink_noise(vec2(a * f, seed));
}

// 1 on a sliver in lane `lane` (metres across) of a run of them along `u`: cells of
// `cell` metres, a sliver in all but `keep` of them, `fat` its half-width at its
// fattest, tapering to a point at both ends.
float sliver(float u, float s, float lane, float cell, float fat, float keep, float seed) {
	float id = floor(u / cell);
	float h1 = ink_hash21(vec2(id, seed));
	float h2 = ink_hash21(vec2(id, seed + 1.7));
	if (ink_hash21(vec2(id, seed + 3.1)) < keep) {
		return 0.0;
	}
	float len = cell * mix(0.35, 0.8, h1);
	float x = (mod(u, cell) - h2 * (cell - len)) / len;
	if (x < 0.0 || x > 1.0) {
		return 0.0;
	}
	return step(abs(s - lane), fat * sin(3.14159 * pow(x, 0.7)));
}

// How far below the foot of a bridge's arch `p` (world x-z) lies, where a bridge is
// drawn over the river: negative under it, -1000 where there is none.
float below_bridge(vec2 p) {
	float most = -1000.0;
	for (int i = 0; i < bridges_n; i++) {
		vec2 c = bridges[i];
		float dx = p.x - c.x;
		if (abs(dx) < 2.7) {
			float top = c.y - 0.75 - sin((dx + 2.7) / 5.4 * 3.14159) - 0.17;
			if (p.y > top) {
				float d = p.y - (c.y + 1.33);
				if (d < 0.0) {
					return d;
				}
				most = most < -999.0 ? d : min(most, d);
			}
		}
	}
	return most;
}

// 1 on a curl of the water about (ac, sc), `r0` metres out at its widest, turned by
// `turn`: a cut spiralling in a turn and a half from a point outside to a point at
// its heart, fattest a little way in.
float curl(float a, float s, float ac, float sc, float r0, float turn) {
	vec2 d = vec2(a - ac, s - sc);
	float r = length(d);
	if (r > r0 * 1.15) {
		return 0.0;
	}
	float k = fract((atan(d.y, d.x) + turn) / 6.2832);
	for (int n = 0; n < 2; n++) {
		float x = (k + float(n)) / 1.45;
		if (x <= 1.0 && abs(r - r0 * mix(0.1, 1.0, x)) < 0.008 + 0.06 * sin(3.14159 * pow(x, 0.75))) {
			return 1.0;
		}
	}
	return 0.0;
}

void fragment() {
	float t = floor(TIME * fps) / fps * motion;
	float boil = mod(floor(TIME * 3.0) * motion, 3.0);
	float a = UV.x;
	float s = (UV.y - 0.5) * 2.0 * half_m;
	// 0 paper, 1 teal, 2 red.
	float ink = 0.0;
	if (trickle) {
		// The blood's run off the ruin: a red line, thin where it leaves the ruin and
		// fuller where it meets the river, swellings running down it.
		float run = blood_run + trickle_len;
		if (blood.w > 0.5 && a < run) {
			float w = mix(0.05, 0.13, clamp(a / trickle_len, 0.0, 1.0));
			w *= 1.0 + 0.3 * sin(6.2832 * (a - t * 0.9) / 1.1);
			w *= smoothstep(0.0, 0.8, run - a);
			float mid = (wave(a, 0.9, 41.0 + boil) - 0.5) * 0.12;
			ink = 2.0 * step(abs(s - mid), w);
		}
	} else {
		// The banks: a band wandering about the river's line, its edges bitten.
		float co = (wave(a, 0.05, 4.4) - 0.5) * 0.24;
		float hw = 0.66 + 0.32 * wave(a, 0.07, 1.3);
		float rag_w = (ink_noise(vec2(a * 2.3 + boil * 13.0, 2.0)) - 0.5) * 0.07;
		float rag_e = (ink_noise(vec2(a * 2.3 + boil * 13.0, 5.0)) - 0.5) * 0.07;
		float west = co + hw + rag_w;
		float east = co - hw + rag_e;
		if (s < west && s > east) {
			ink = 1.0;
		}
		// Slivers peeling off the banks.
		ink = max(ink, sliver(a, s, west + 0.14, 4.6, 0.05, 0.55, 7.0));
		ink = max(ink, sliver(a + 2.1, s, east - 0.14, 5.2, 0.05, 0.6, 9.0));
		// The long cuts that split it into strands, each tapering in and out.
		for (int j = 0; j < 2; j++) {
			float fj = float(j);
			float lane = co + hw * (j == 0 ? 0.3 : -0.32) + (wave(a, 0.11, 8.0 + fj * 3.0) - 0.5) * 0.36;
			float open = smoothstep(0.38, 0.62, wave(a, 0.04, 13.0 + fj * 7.0));
			if (abs(s - lane) < 0.07 * open + (ink_noise(vec2(a * 3.0, 17.0 + fj)) - 0.5) * 0.02 * open) {
				ink = 0.0;
			}
		}
		// Short cuts running down with the current, and a family of fine ones beside
		// them, each lane its own length and pace.
		if (ink > 0.5) {
			for (int j = 0; j < 3; j++) {
				float fj = float(j);
				float lane = co + hw * (0.62 - 0.6 * fj);
				float u = a - t * speed * (0.85 + 0.15 * fj) + fj * 4.3;
				if (sliver(u, s, lane, 3.8 + fj * 0.9, 0.05, 0.4, 21.0 + fj * 5.0) > 0.5) {
					ink = 0.0;
				}
			}
			for (int j = 0; j < 5; j++) {
				float fj = float(j);
				float lane = co + hw * (-0.78 + 0.37 * fj) + (wave(a, 0.23, 81.0 + fj) - 0.5) * 0.18;
				float u = a - t * speed * (0.9 + 0.07 * fj) + fj * 2.7;
				if (sliver(u, s, lane, 1.7 + 0.55 * fj, 0.028, 0.5, 91.0 + fj * 3.0) > 0.5) {
					ink = 0.0;
				}
			}
			// The water curls here and there, about one to nine metres, turning slowly.
			float id = floor((a + 3.0) / 9.0);
			if (ink_hash21(vec2(id, 61.0)) > 0.4) {
				float ac = (id + 0.25 + 0.5 * ink_hash21(vec2(id, 62.0))) * 9.0 - 3.0;
				float side = ink_hash21(vec2(id, 63.0)) < 0.5 ? -1.0 : 1.0;
				float r0 = mix(0.36, 0.48, ink_hash21(vec2(id, 64.0)));
				if (curl(ac + (a - ac) * side, s, ac, co + side * max(hw - r0 - 0.1, 0.0), r0, t * 0.7 + id) > 0.5) {
					ink = 0.0;
				}
			}
		}
		// Below a bridge the water comes out of its arch in a wake: two cuts parting.
		float down = below_bridge(world.xz);
		if (down >= 0.0 && down < 2.2 && ink > 0.5) {
			float flick = ink_noise(vec2(a * 4.0, 23.0 + boil * 7.0));
			for (int j = 0; j < 2; j++) {
				float lane = co + (j == 0 ? 1.0 : -1.0) * (0.14 + 0.3 * down);
				if (abs(s - lane) < 0.055 * (1.0 - down / 2.2) * step(0.3, flick)) {
					ink = 0.0;
				}
			}
		}
		// The blood: the west strand runs red, over the cuts in it.
		if (blood.w > 0.5 && s < west && s > east) {
			float from = a - blood.x;
			float front = blood_run + (ink_noise(vec2(s * 4.0, 6.1 + floor(TIME * 4.0) * motion)) - 0.5) * 0.8;
			if (from > -0.4 && a < blood.z && from < front) {
				float grow = smoothstep(-0.4, 2.5, from);
				float whole = 1.0 - smoothstep(blood.y - blood.x, blood.z - blood.x, from);
				// Its half-width, swellings running down it, and a point at its front.
				float rh = (0.22 + 0.1 * wave(a, 0.15, 27.0)) * grow * mix(0.45, 1.0, whole);
				rh *= 1.0 + 0.22 * sin(6.2832 * (a - t * 1.3) / 3.0);
				rh *= smoothstep(0.0, 1.6, front - from);
				// Down past where it runs whole it breaks into lengths, fewer as it goes.
				rh *= step(0.62 * (1.0 - whole), wave(a, 0.14, 31.0));
				// Along the west bank, a thin teal edge left outside it.
				float rc = west - 0.12 - rh;
				float d = abs(s - rc);
				if (d < rh) {
					ink = 2.0;
					// The light on the wet: cuts running down it faster than the water.
					if (sliver(a - t * 1.3, s, rc + (wave(a, 0.3, 37.0) - 0.5) * rh, 2.6, 0.04, 0.5, 43.0) > 0.5) {
						ink = 0.0;
					}
				} else if (d < rh + 0.06 && rh > 0.02) {
					ink = 0.0;
				} else if (ink > 0.5) {
					// Red threads drawn out along the current, mixing into the teal.
					float lane = co + hw * (-0.1 - 0.35 * wave(a, 0.08, 51.0));
					float u = a - t * speed * 1.1;
					if (sliver(u, s, lane, 4.4, 0.045, mix(0.85, 0.55, grow * whole), 57.0) > 0.5) {
						ink = 2.0;
					}
				}
			}
		}
	}
	if (!trickle) {
		// Left out under the bridges; frayed at the torn paper.
		float under = below_bridge(world.xz);
		if (under < 0.0 && under > -999.0) {
			ink = 0.0;
		}
		float fray = min(a - reach.x, reach.y - a);
		if (fray < 0.15 + 1.1 * ink_noise(vec2(s * 2.6, 71.0))) {
			ink = 0.0;
		}
	}
	ALBEDO = ink > 1.5 ? RED : water.rgb;
	ALPHA = step(0.5, ink);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
