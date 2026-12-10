// The river's glints on the Shire (scripts/modes/endless/shire/shire.gd): pale
// slivers running downstream on a ribbon laid along the river, in poses twelve a
// second (held under reduced motion), as bright as the window's light lets them.
// UV.x is metres along the river, UV.y across the ribbon (0..1), which is a little
// wider than the river so that its blood can stain the banks.
//
// Below a ravaged Area by the water the river bleeds (the user's ask of 2026-12-10,
// and again later that day: it streams, it is not a red block on the water). The
// blood in the water is a stain carried down by the stream: torn streaks of our red,
// drawn out along the current and sheared as two of them drift at their own pace,
// never more than about half the water. `blood` (metres along the ribbon): it comes
// in off the west bank at .x, spreads east as it goes down, is thickest to .y and
// thins to nothing at .z; off while .w is 0. `blood_run` is how far below .x it has
// run yet (it runs down from the ruin when the river first bleeds). The tongues and
// clots that the stream carries over it are particles (shire_blood_run.gdshader).
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

#include "res://shaders/ink/shire_light.gdshaderinc"

uniform vec4 glint : source_color = vec4(0.486, 0.769, 0.714, 1.0);
uniform float motion = 1.0;
uniform float fps = 12.0;
// Metres a second downstream.
uniform float speed = 0.8;
// The ribbon's half-width over the glints' own (their lanes keep to the middle).
uniform float wide = 1.4;
uniform vec4 blood = vec4(0.0);
uniform float blood_run = 1.0e6;
// The bridges, x-z: the ribbon stops short of them, and the blood comes out from
// under them torn, not cut square.
uniform vec2 bridges[2];

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// 1 on a sliver of the run in lane `fl` at `u` metres along, `y` across (0..1).
float run(float u, float y, float fl, float cell, float fat_k, float keep) {
	float id = floor(u / cell);
	float h1 = ink_hash21(vec2(id, fl * 7.0 + 1.0));
	float h2 = ink_hash21(vec2(id, fl * 7.0 + 2.0));
	float h3 = ink_hash21(vec2(id, fl * 7.0 + 3.0));
	if (h3 < keep) {
		return 0.0;
	}
	float len = cell * mix(0.3, 0.75, h1);
	float x = mod(u, cell) - h2 * (cell - len);
	float s = x / len;
	if (s < 0.0 || s > 1.0) {
		return 0.0;
	}
	// Each a sliver: fat near its head, tapering to nothing.
	float fat = sin(pow(s, 0.6) * 3.14159);
	float mid = 0.2 + 0.3 * mod(fl, 3.0) + (h1 - 0.5) * 0.08;
	return step(abs(y - mid), fat_k * fat);
}

void fragment() {
	float t = floor(TIME * fps) / fps * motion;
	// Across in the glints' own measure (0..1 over their old ribbon).
	float y = (UV.y - 0.5) * wide + 0.5;
	float on = 0.0;
	if (y > 0.0 && y < 1.0) {
		// Three lanes, each its own run of slivers of uneven length and gap.
		for (int lane = 0; lane < 3; lane++) {
			float fl = float(lane);
			on = max(on, run(UV.x - t * speed * (0.8 + 0.25 * fl) + fl * 5.3, y, fl, 2.6 + fl * 0.7, 0.05, 0.3));
		}
	}
	float k = shire_light(world.xz, TIME, motion, fps);
	vec3 col = glint.rgb * k;
	float red = 0.0;
	if (blood.w > 0.5) {
		float a = UV.x;
		float from = a - blood.x;
		// Across, signed: +1 on the west bank, where the Harbour burns; the river's own
		// edge lies at 0.9 of the ribbon, and the blood laps a little over it.
		float s = (UV.y - 0.5) * 2.0;
		float across = abs(s);
		float bank = 0.93 + (ink_noise(world.xz * 1.4) - 0.5) * 0.16;
		// Where it has run to yet, its front torn.
		float front = blood_run + (ink_noise(vec2(UV.y * 5.0, 6.1 + floor(TIME * 4.0) * motion)) - 0.5) * 1.4;
		if (from > -0.8 && a < blood.z && from < front) {
			// It has the west side first and spreads east as it goes down.
			float west = (s + 1.0) * 0.5;
			float spread = clamp(from / 7.0, 0.0, 1.0);
			float reach = 0.45 + 0.65 * spread;
			float side = smoothstep(1.0 - reach - 0.12, 1.0 - reach + 0.12, west);
			// Thickest where it pours in, thinning to nothing at its end.
			float thick = smoothstep(-0.8, 0.6, from) * (1.0 - smoothstep(blood.y - blood.x, blood.z - blood.x, from))
					* (0.44 + 0.1 * (1.0 - spread));
			for (int i = 0; i < 2; i++) {
				thick *= smoothstep(2.3, 3.3, distance(world.xz, bridges[i]) + (ink_noise(vec2(UV.y * 6.0, 9.1)) - 0.5) * 0.9);
			}
			// Torn streaks carried down by the stream, two at their own pace.
			float drift = t * speed;
			float n1 = ink_noise(vec2((a - drift * 0.6) * 0.42, UV.y * 6.5 + 1.3));
			float n2 = ink_noise(vec2((a - drift * 0.95) * 0.85, UV.y * 7.5 + 8.7));
			red = step(n1 * 0.6 + n2 * 0.4, side * thick) * step(across, bank);
		}
	}
	if (red > 0.5 && on < 0.5) {
		// Our red: the light never dims it.
		col = vec3(0.451, 0.009, 0.005);
		on = 1.0;
	}
	ALBEDO = col;
	ALPHA = on;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
