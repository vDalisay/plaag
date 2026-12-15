// An eye of the Drowned God, on a flat quad: a bone ball between black lids, a red
// iris cut with black, and a beast's bar of a pupil.
// INSTANCE_CUSTOM: x how open 0..1 (in poses), y z where it looks (-1..1), w seed.
// `foe` (Wrath, turned on the Colony): none of our red. Its veins are black, its
// iris black cut with bone spokes, and the enemy's ink rims the bar of its pupil.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform vec4 ink : source_color = vec4(0.098, 0.082, 0.071, 1.0);
uniform vec4 bone : source_color = vec4(0.957, 0.902, 0.765, 1.0);
uniform vec4 red : source_color = vec4(0.72, 0.10, 0.07, 1.0);
uniform bool foe = false;
// EnemyInk.KEY: the page prints it in the player's chosen pigment.
uniform vec4 enemy : source_color = vec4(0.10, 0.72, 0.56, 1.0);
uniform float beat = 0.0;

varying flat vec4 how;

void vertex() {
	how = INSTANCE_CUSTOM;
}

float edge_of(float d) {
	float aa = max(fwidth(d), 1e-4);
	return 1.0 - smoothstep(-aa, aa, d);
}

void fragment() {
	// x -1..1 from corner to corner, y up the screen; the box is 1.0 x 0.72.
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y * 0.72;
	float open = how.x;
	float seed = how.w;
	float boil = floor(beat * 4.0 + seed * 9.0);
	float rough = 0.03 * (ink_noise(p * 7.0 + seed * 20.0) - 0.5) + 0.010 * (ink_noise(p * 14.0 + boil) - 0.5);
	float x = clamp(abs(p.x) / 0.93, 0.0, 1.0);
	// The lids: the upper one heavy and angry, the lower one slack.
	float arch = pow(max(0.0, 1.0 - x * x), 0.62);
	float brow = 0.10 * p.x * (seed > 0.5 ? 1.0 : -1.0);
	float top = 0.47 * arch * open + brow * 0.4 * open;
	float low = -0.40 * arch * mix(0.25, 1.0, open);
	float d = max(p.y - top, low - p.y) + rough;
	// The thick of the lid round it.
	float rim = max(p.y - 0.60 * arch - 0.03, -0.52 * arch - 0.03 - p.y) + rough;
	float lid = edge_of(rim);
	if (lid < 0.5 || x > 0.999) {
		discard;
	}
	vec3 col = ink.rgb;
	// Folds of the lid, in bone, following its curve.
	float up = (p.y - top) / max(0.60 * arch - top + 0.03, 0.02);
	float down = (low - p.y) / max(0.52 * arch + 0.03 + low, 0.02);
	float fold = p.y > 0.0 ? up : down;
	float rows = fold * mix(5.0, 2.6, open) + 0.25 * ink_noise(vec2(p.x * 4.0, seed * 7.0));
	float w = 0.26 * (1.0 - x * 0.8) * (0.35 + 0.65 * ink_noise(vec2(p.x * 5.0 + floor(rows) * 3.0, seed * 3.0)));
	float f = abs(fract(rows) - 0.5);
	col = mix(col, bone.rgb, (1.0 - smoothstep(w - fwidth(rows), w + fwidth(rows), f)) * step(0.0, fold) * step(0.12, w));
	float ball = edge_of(d);
	if (ball > 0.0) {
		vec3 wet = bone.rgb;
		vec2 look = vec2(how.y * 0.34, how.z * 0.13);
		vec2 q = p - look - vec2(0.0, 0.03);
		float r = length(q);
		float a = atan(q.y, q.x);
		// Veins from both corners.
		float ray = abs(fract(a * 3.5 + 0.8 * ink_noise(vec2(r * 9.0, floor(a * 3.5)))) - 0.5);
		wet = mix(wet, foe ? ink.rgb : red.rgb, step(ray, 0.035 + 0.05 * smoothstep(0.5, 0.95, abs(p.x))) * step(0.47, r) * step(0.45, ink_noise(vec2(floor(a * 3.5) * 5.0, seed * 9.0))));
		// The iris: a ragged red wheel in a black felloe.
		float iris = 0.375 + 0.012 * sin(a * 9.0 + seed * 20.0);
		wet = mix(wet, ink.rgb, edge_of(r - iris - 0.045));
		float spokes = abs(fract(a / TAU * 34.0 + 0.5 * ink_noise(vec2(a * 3.0, seed))) - 0.5);
		vec3 wheel = mix(red.rgb, ink.rgb, step(spokes, 0.11 + 0.30 * smoothstep(0.16, 0.02, r - 0.14) * 0.6) * step(0.18, r));
		if (foe) {
			// Black, its spokes cut in bone short of the felloe.
			wheel = mix(ink.rgb, bone.rgb, step(spokes, 0.045) * step(0.20, r) * step(r, iris - 0.06));
		}
		wheel = mix(wheel, bone.rgb, step(abs(r - 0.315), 0.016) * step(0.52, ink_noise(vec2(a * 5.0, seed * 4.0 + 2.0))));
		wet = mix(wet, wheel, edge_of(r - iris));
		// A goat's pupil, and it narrows as the eye does.
		vec2 bar = abs(q) - vec2(0.235, mix(0.05, 0.095, open));
		float slit = length(max(bar, 0.0)) + min(max(bar.x, bar.y), 0.0) - 0.05 + 0.03 * cos(q.x * 11.0) + rough;
		if (foe) {
			wet = mix(wet, enemy.rgb, edge_of(slit - 0.055));
		}
		wet = mix(wet, ink.rgb, edge_of(slit));
		// One cut of light.
		vec2 g = (q - vec2(-0.15, 0.17)) * mat2(vec2(0.86, 0.5), vec2(-0.5, 0.86));
		wet = mix(wet, bone.rgb, edge_of(max(abs(g.x) * 0.55 + abs(g.y) * 1.5 - 0.055, 0.0) - 0.001) * 1.0);
		// The shade of the upper lid, hatched.
		float shade = (top - p.y);
		float hatch = abs(fract((p.x * 0.9 + p.y * 0.6) * 24.0) - 0.5);
		wet = mix(wet, ink.rgb, step(hatch, 0.30 * (1.0 - smoothstep(0.02, 0.16, shade))));
		col = mix(col, wet, ball);
		col = mix(col, ink.rgb, 1.0 - smoothstep(0.018, 0.026, abs(d)));
	}
	// A thin bone rim so that the whole lid stands off the water.
	col = mix(col, bone.rgb, step(-0.028, rim) * step(0.35, ink_noise(p * 5.0 + seed * 11.0)));
	ALBEDO = col;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
