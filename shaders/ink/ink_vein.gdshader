// A vein crawling over the street from one sore to another (pox.gd): a torn black
// cut with a bone rim and twigs, red where the beat runs through it. Opaque, under
// the page pass like everything that lies in the street; brought a little towards
// the camera, so the swarm does not hide it. Steps at twelve drawings a second.
// INSTANCE_CUSTOM: x when it set out, y seed, z metres from the heart to its start
// (negative: the beat runs down it), w length in metres.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform float clock = 0.0;
uniform float wave = -100.0;
uniform float crawl = 5.0;
uniform float lift = 0.75;
uniform vec3 lead = vec3(0.0, -100.0, 0.0);
uniform float pool = 4.0;
uniform vec4 black_ink : source_color = vec4(0.098, 0.082, 0.071, 1.0);
uniform vec4 bone_ink : source_color = vec4(0.957, 0.902, 0.765, 1.0);
uniform vec4 red_ink : source_color = vec4(0.80, 0.11, 0.07, 1.0);

varying flat vec4 vein;
varying flat float wide;
varying vec2 ground;

void vertex() {
	vein = INSTANCE_CUSTOM;
	wide = length(MODEL_MATRIX[0].xyz);
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += lift;
	POSITION = PROJECTION_MATRIX * at;
}

float bend(float m, float pose) {
	return (ink_noise(vec2(m * 0.75 + vein.y * 31.0, pose * 3.1 + vein.y)) - 0.5) * 0.62
			+ (ink_noise(vec2(m * 2.3 + vein.y * 17.0, pose * 1.7)) - 0.5) * 0.26;
}

void fragment() {
	float len = vein.w;
	float m = UV.y * len;
	float x = (UV.x - 0.5) * wide;
	float age = max(0.0, clock - vein.x);
	float reach = age * crawl;
	float pose = floor(mod(clock * 2.4 + vein.y * 5.0, 3.0));
	// Both ends are tied to a sore; only the middle wriggles.
	float tied = smoothstep(0.0, 0.16, UV.y) * smoothstep(1.0, 0.84, UV.y);
	float mid = bend(m, pose) * tied * min(1.0, wide * 0.42);
	float tip = smoothstep(0.0, 1.6, reach - m);
	// As thick as a wrist where it leaves its parent, a thread where it ends, and it
	// gives out before it comes to the Lead Rat.
	float away = vein.z < 0.0 ? 1.0 - UV.y : UV.y;
	float room = smoothstep(pool, pool + 2.6, distance(ground, lead.xz));
	float taper = mix(1.35, 0.26, pow(away, 0.6)) * room;
	float thick = (0.15 + 0.13 * ink_noise(vec2(m * 1.3, vein.y * 9.0 + pose))) * tip * taper * clamp(wide * 0.42, 0.55, 1.5);
	float d = abs(x - mid) - thick;
	// Twigs: every so often a tapering one to either side.
	float cell = floor(m / 2.2);
	for (float k = -1.0; k < 1.5; k += 1.0) {
		float c = cell + k;
		float h = ink_hash21(vec2(c, vein.y * 57.0));
		float start = (c + 0.2 + 0.5 * h) * 2.2;
		float side = h > 0.5 ? 1.0 : -1.0;
		float off = (x - mid) * side;
		float far = (0.40 + 0.50 * ink_hash21(vec2(c * 3.1, vein.y))) * taper * min(1.2, wide * 0.42) * smoothstep(0.0, 2.0, reach - start);
		float bow = (ink_noise(vec2(off * 2.6, c * 7.0 + pose)) - 0.5) * 0.36;
		float line = abs(m - start - off * 0.9 - bow) * 0.72 - 0.11 * taper * (1.0 - off / max(far, 0.01)) * clamp(wide * 0.42, 0.6, 1.4);
		float cap = max(-off, off - far);
		d = min(d, max(line, cap));
	}
	if (m > reach || d > 0.075 * min(1.0, 0.4 + taper) || room <= 0.02) {
		discard;
	}
	vec3 ink = bone_ink.rgb;
	if (d < 0.0) {
		ink = black_ink.rgb;
		float from_heart = abs(vein.z) + (vein.z < 0.0 ? len - m : m);
		float beat = wave - from_heart;
		float core = abs(x - mid) - thick * (beat > 0.0 && beat < 4.0 ? 0.62 : 0.16);
		float cut = step(0.28, ink_noise(vec2(m * 3.2 - (beat > 0.0 && beat < 4.0 ? 0.0 : pose), vein.y * 41.0)));
		if (core < 0.0 && (cut > 0.5 || (beat > 0.0 && beat < 4.0))) {
			ink = red_ink.rgb;
		}
	}
	ALBEDO = ink;
}
