// A print laid flat on the Shire's desk (scripts/modes/endless/shire/shire.gd): the
// scroll's tiles, the landmarks printed apart, the boat, smoke, flags, crows and
// the things on the desk; with `desk`, the desk's own planks. Unshaded, cut out
// where the print is bare, and laid as bright as the window's light at its place
// (shire_light.gdshaderinc), so the page pass hatches the shade.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

#include "res://shaders/ink/shire_light.gdshaderinc"

uniform sampler2D print_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool desk = false;
// 0 under reduced motion: the clouds stand still.
uniform float motion = 1.0;
uniform float fps = 12.0;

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

void fragment() {
	vec4 c;
	if (desk) {
		c = vec4(planks(world.xz), 1.0);
	} else {
		c = texture(print_tex, UV);
	}
	float k = shire_light(world.xz, TIME, motion, fps);
	ALBEDO = c.rgb * mix(k, 1.0, shire_is_key(c.rgb));
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
