// A print laid flat on the Shire's desk (scripts/modes/endless/shire/shire.gd): the
// scroll's tiles, the landmarks printed apart, the boat, smoke, flags, crows and
// the things on the desk; with `desk`, the desk's own planks. Unshaded, cut out
// where the print is bare, and laid as bright as the window's light at its place
// (shire_light.gdshaderinc), so the page pass hatches the shade.
//
// A ravage burns an Area's standing prints into its ruin's (shire.gd): a ragged
// front runs out from `burn_from`, `burn_reach` metres when `burn` reaches 1, its
// edge licked in tongues that change with `burn_step` (the scene's drawing, twelve a
// second). `burn_side` 1, a standing print, is gone behind the front; 2, a ruin's,
// is there behind it; 3 draws the front itself over both: a black rim, red tongues
// with a bone heart, black char behind. 0: no ravage.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

#include "res://shaders/ink/shire_light.gdshaderinc"

uniform sampler2D print_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool desk = false;
// 0 under reduced motion: the clouds stand still.
uniform float motion = 1.0;
uniform float fps = 12.0;
uniform int burn_side = 0;
uniform vec2 burn_from = vec2(0.0);
uniform float burn_reach = 10.0;
uniform float burn = -1.0;
uniform float burn_step = 0.0;
// The fire's depth behind its front, metres.
uniform float burn_band = 1.3;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// The desk: dark planks running east-west, their grain in black, the north edge of
// each caught by the light. Linear colour, before the light.
vec3 planks(vec2 p) {
	float w = 12.5;
	float row = floor(p.y / w);
	float v = fract(p.y / w);
	float seed = ink_hash21(vec2(row, 3.0)) * 40.0;
	// The grain, warped round the plank's knots, broken in strokes.
	float g = v * 7.0 + sin(p.x * 0.031 + seed) * 0.9 + ink_fbm(vec2(p.x * 0.018, p.y * 0.21) + seed) * 2.6;
	float grain = smoothstep(0.80, 0.86, abs(fract(g) - 0.5) * 2.0);
	grain *= step(0.42, ink_noise(vec2(p.x * 0.09 + seed, g * 2.3)));
	// Butt joints along each row.
	float along = p.x + ink_hash21(vec2(row, 9.0)) * 70.0;
	float joint = smoothstep(43.6, 43.75, abs(mod(along, 88.0) - 44.0));
	float seam = 1.0 - smoothstep(0.012, 0.02, v);
	float lip = smoothstep(0.016, 0.022, v) * (1.0 - smoothstep(0.034, 0.05, v));
	lip *= step(0.3, ink_noise(vec2(p.x * 0.15, row)));
	vec3 wood = vec3(0.058, 0.046, 0.036);
	wood = mix(wood, vec3(0.010, 0.008, 0.007), max(grain, max(seam, joint)));
	wood = mix(wood, vec3(0.42, 0.36, 0.29), lip * (1.0 - joint));
	return wood;
}

// The fire about `p`: .x how far behind its front `p` lies (metres; under 0 not
// reached), .y how far out it lies of the reach (0..1 and a little past), .z how far
// inside a flame `p` is, the tongues licked out ahead of the front counted (under 0
// outside), .w how near the middle of its tongue (1 its middle, 0 between two).
vec4 burnt(vec2 p) {
	vec2 d = p - burn_from;
	float r = length(d);
	float m = max(r / burn_reach + (ink_fbm(p * 0.32) - 0.5) * 0.24, 0.0);
	float e = (burn - m) * burn_reach;
	// Tongues along the front, about 1.5 m apart, each its own height, licked anew
	// each drawing; near the end of the fire's run they burn lower.
	float s = atan(d.y, d.x) * max(r, 0.5) / 1.5;
	float cell = floor(s);
	float mid = 1.0 - abs(fract(s) - 0.5) * 2.0;
	float tall = (0.5 + 0.9 * ink_hash21(vec2(cell, burn_step))) * (1.0 - 0.6 * smoothstep(0.8, 1.05, m));
	float tongue = pow(mid, 1.6) * tall * step(0.0, burn);
	return vec4(e, m, e + tongue, mid);
}

void fragment() {
	if (burn_side == 3) {
		vec4 b = burnt(world.xz);
		// The fire burns shallower as it reaches the end of its run.
		float band = burn_band * (1.0 - 0.6 * smoothstep(0.8, 1.05, b.y));
		if (b.z < 0.0 || b.x > band) {
			discard;
		}
		// Red, each tongue's heart cut in bone down into the body, edged black ahead,
		// black char breaking up behind.
		vec3 col = vec3(0.46, 0.005, 0.002);
		float heart = step(0.72, b.w) * step(0.3, b.z) * step(b.x, band * 0.34);
		col = mix(col, vec3(0.86, 0.80, 0.62), heart);
		float rim = step(b.z, 0.14);
		float behind = step(band * 0.7, b.x) * step(0.4, ink_noise(world.xz * 1.7 + burn_step * 0.37) + (b.x / band - 0.7) * 3.0);
		col = mix(col, vec3(0.006, 0.005, 0.004), min(1.0, rim + behind));
		ALBEDO = col;
		ALPHA = 1.0;
	} else {
		if (burn_side == 1 && burnt(world.xz).z > 0.0) {
			discard;
		}
		if (burn_side == 2 && burnt(world.xz).x < burn_band * 0.55) {
			discard;
		}
		vec4 c;
		if (desk) {
			c = vec4(planks(world.xz), 1.0);
		} else {
			c = texture(print_tex, UV);
		}
		float k = shire_light(world.xz, TIME, motion, fps);
		ALBEDO = c.rgb * mix(k, 1.0, shire_is_key(c.rgb));
		ALPHA = c.a;
	}
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
