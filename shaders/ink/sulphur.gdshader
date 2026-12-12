shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/ink/ink_lib.gdshaderinc"

// One ground print. Thin the ink over the caster, do not fog the HUD or
// the escape edge. The actual damage radius is the separate priority mark.
uniform float age;
uniform float span;
uniform vec3 gas : source_color = vec3(0.20,0.64,0.51);
uniform vec3 soot : source_color = vec3(0.031,0.065,0.078);
global uniform float wind_motion;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float t = wind_motion < 0.5 ? 0.0 : floor(age * 10.0) * 0.1;
	float roll = ink_noise(p * 4.8 + vec2(0.1, 0.35) * t);
	float bank = ink_noise(p * 8.6 - vec2(t * 0.28, 0.0)) * 0.26 + roll * 0.74;
	// Overlapping lobes break the smoke into banks that roll downwind.
	float billow = ink_noise(p * 6.8 + vec2(roll * 1.8 - t * 0.36, bank * 2.6));
	float swell = billow * 0.74 + bank * 0.26;
	float cut = ink_lines((p.x + p.y) * 0.707, 0.041, 0.010);
	float crest = smoothstep(0.46, 0.5, swell) * (1.0 - smoothstep(0.5, 0.535, swell));
	float veil = (0.25 + 0.75 * smoothstep(0.18, 0.53, r)) * (1.0 - smoothstep(0.92, 1.0, r));
	float strength = mix(0.21, 0.52, smoothstep(0.29, 0.59, swell)) + 0.12 * cut + 0.21 * crest;
	ALBEDO = mix(soot, gas, max(crest, 0.37 + 0.36 * cut + 0.21 * step(0.48, bank)));
	ALPHA = strength * veil * mix(0.64, 1.0, smoothstep(0.0, 0.3, min(age, span - age)));
}
