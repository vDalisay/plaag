// The river's glints on the Shire (scripts/modes/endless/shire/shire.gd): pale
// slivers running downstream on a ribbon laid along the river, in poses twelve a
// second (held under reduced motion), as bright as the window's light lets them.
// UV.x is metres along the river, UV.y across the ribbon (0..1), which is a little
// wider than the river so that its blood can stain the banks.
//
// Below a ravaged Area by the water the river bleeds (the user's ask of 2026-12-10):
// `blood` (world z, metres down the river) seeps in off the west bank at .x, ragged
// against the stream, and spreads east as it goes down until it fills the river, its
// edge torn into tongues that the stream carries; at .y it breaks into red threads
// that drift on down to .z, thinning as they go; clots drift black in the red. Off
// while .w is 0.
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
		float z = world.z;
		// Across, signed: +1 on the west bank, where the Harbour burns; the river's own
		// edge lies at 0.9 of the ribbon, and the blood laps a little over it.
		float s = (UV.y - 0.5) * 2.0;
		float across = abs(s);
		float bank = 0.93 + (ink_noise(world.xz * 1.4) - 0.5) * 0.16;
		// Its edges are carried down with the stream, in the glints' poses.
		float drift = t * speed * 0.45;
		// It seeps in off the west bank, ragged against the stream, and spreads east as
		// it goes down until it fills the river, its east edge torn into tongues.
		float head = blood.x - 0.4 - 1.8 * ink_noise(vec2(UV.y * 7.0, 1.7));
		float spread = clamp((z - head) / 5.0, 0.0, 1.0);
		float front = 0.92 - 2.1 * spread + (ink_noise(vec2(z * 0.9 - drift, 3.3)) - 0.5) * 0.8;
		// Pushing on down in slow pulses, its foot broken into tongues.
		float pulse = (ink_noise(vec2(floor(TIME * 3.0) * motion * 0.37, 4.1)) - 0.5) * 1.6;
		float tail = blood.y + pulse + (ink_noise(vec2(UV.y * 6.0, 2.9 + drift * 0.3)) - 0.5) * 4.0;
		float solid = step(head, z) * step(z, tail) * step(front, s) * step(across, bank);
		// The threads: long red slivers drifting down off its edge and its foot, fewer
		// the farther they go.
		float thin = clamp((z - blood.y) / max(blood.z - blood.y, 1.0), 0.0, 1.0);
		float threads = 0.0;
		if (z > head + 2.5 && z < blood.z) {
			for (int lane = 0; lane < 5; lane++) {
				float fl = float(lane);
				float yl = (UV.y - 0.5) * 1.25 + 0.5;
				threads = max(threads, run(UV.x - t * speed * (0.55 + 0.12 * fl) + fl * 3.1, yl, fl + 11.0, 3.4 + fl * 0.6,
						0.09 * (1.0 - 0.6 * thin), 0.25 + 0.7 * thin));
			}
			threads *= step(across, bank);
		}
		red = max(solid, threads);
		// Clots drifting black in the red.
		float clot = 0.0;
		for (int lane = 0; lane < 2; lane++) {
			float fl = float(lane);
			clot = max(clot, run(UV.x - t * speed * 0.6 + fl * 2.2, y, fl + 21.0, 1.9 + fl * 0.8, 0.06, 0.45));
		}
		if (solid > 0.5) {
			on = clot;
			col = vec3(0.006, 0.005, 0.004);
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
