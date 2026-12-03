// The black water the street sinks into, and the face that comes up under it.
// Pools lie where they were left (`pools`: xz, radius), run into one another and
// drain. Bone ripples run and break in it; foam works at its edge; rings spread
// round whoever stands in it (`life`); and round every open eye (`eyes`: xz,
// radius) the skin of the thing wrinkles. Twelve poses a second, hard edges only.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
#include "res://shaders/ink/ink_lib.gdshaderinc"

const int POOLS = 28;
const int LIFE = 32;
const int EYES = 14;
uniform vec4 ink : source_color = vec4(0.098, 0.082, 0.071, 1.0);
uniform vec4 bone : source_color = vec4(0.957, 0.902, 0.765, 1.0);
uniform vec4 grey : source_color = vec4(0.42, 0.38, 0.34, 1.0);
uniform vec4 pools[28];
uniform int pool_count = 0;
uniform vec4 life[32];
uniform int life_count = 0;
uniform vec4 eyes[14];
uniform int eye_count = 0;
uniform float beat = 0.0;
uniform vec3 dry[2];

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float pen(float d, float w) {
	float aa = max(fwidth(d), 1e-4);
	return 1.0 - smoothstep(w - aa, w + aa, abs(d));
}

void fragment() {
	float t = floor(beat * 12.0) / 12.0;
	vec2 p = world.xz;
	// How far inside the water, in metres. The shore is torn along the ground.
	float shore = -1e3;
	for (int i = 0; i < pool_count; i++) {
		float d = pools[i].z - distance(p, pools[i].xy);
		float k = 1.6;
		float h = clamp(0.5 + 0.5 * (d - shore) / k, 0.0, 1.0);
		shore = mix(shore, d, h) + k * h * (1.0 - h);
	}
	// Nowhere near any of it.
	if (shore < -1.75) {
		discard;
	}
	float torn = 2.3 * (ink_noise(p * 0.32) - 0.5) + 0.8 * (ink_noise(p * 1.15 + 9.0) - 0.5);
	float lap = 0.12 * sin(t * 2.1 + ink_noise(p * 0.5) * 9.0);
	float edge = shore + torn + lap;
	// It draws back from the Lead Rat and from the swarm at its heels, which stand on
	// pale ground and are never lost. Bare paper, whatever lies under it: blood, a
	// ditch or the canal.
	float one = distance(p, dry[0].xy) - dry[0].z;
	float two = distance(p, dry[1].xy) - dry[1].z;
	float join = clamp(0.5 + 0.5 * (two - one) / 1.6, 0.0, 1.0);
	float land = mix(two, one, join) - 1.6 * join * (1.0 - join) - 0.9 * (ink_noise(p * 1.1 + floor(t * 3.0) * 0.3) - 0.5) - 0.25 * (ink_noise(p * 4.0) - 0.5);
	if (edge < 0.0) {
		discard;
	}
	edge = min(edge, 1.2 * land);
	vec3 col = ink.rgb;
	float light = 0.0;
	if (land < 0.0) {
		// Short cuts run in from its torn edge.
		float a = atan(p.y - dry[one < two ? 0 : 1].y, p.x - dry[one < two ? 0 : 1].x) * 7.0;
		float cut = pen(fract(a) - 0.5, 0.16 * smoothstep(-0.55, -0.05, land)) * step(0.35, ink_hash21(vec2(floor(a), 2.0))) * smoothstep(-0.5, -0.45, land);
		ALBEDO = mix(bone.rgb, ink.rgb, cut);
	} else {

	// Ripples: long, along the screen, bending round each other, breaking up.
	float bend = 1.5 * ink_noise(p * vec2(0.16, 0.3) + vec2(t * 0.05, 0.0)) + 0.3 * sin(p.x * 0.5 + p.y * 0.35 + t * 0.6);
	float row = (p.y * 1.0 + bend) * 0.95;
	float id = floor(row);
	float offset = ink_hash21(vec2(id, 3.7));
	float run = p.x * 0.30 * (0.7 + 0.6 * offset) - t * (0.10 + 0.22 * (offset - 0.5));
	float swell = 0.5 + 0.5 * sin(run * TAU + offset * 9.0);
	float breaks = ink_noise(vec2(run * 2.2, id * 5.3));
	float gate = 0.60 + 0.10 * smoothstep(2.0, 9.0, edge);
	light = pen(fract(row) - 0.5, mix(0.02, 0.11, swell)) * step(gate, breaks);

	// The skin under the water: wrinkles round every eye, thickest at the lids,
	// running into each other between two eyes.
	float skin = 1e3;
	float blend = 2.4;
	float near = 1e3;
	for (int i = 0; i < eye_count; i++) {
		vec2 q = p - eyes[i].xy;
		float tilt = eyes[i].w;
		q = mat2(vec2(cos(tilt), -sin(tilt)), vec2(sin(tilt), cos(tilt))) * q;
		float d = (length(q * vec2(0.72, 1.0)) / max(eyes[i].z, 0.05) - 1.0) * eyes[i].z;
		near = min(near, d);
		float h = clamp(0.5 + 0.5 * (skin - d) / blend, 0.0, 1.0);
		skin = mix(skin, d, h) - blend * h * (1.0 - h);
	}
	if (eye_count > 0) {
		float reach = 3.4;
		float on = smoothstep(reach, reach * 0.4, skin) * step(0.0, skin);
		// Closer together at the lid, as folds are.
		float f = pow(max(skin, 0.0), 0.72) * 2.1 + 0.55 * (ink_noise(p * 0.8) - 0.5) + 0.10 * sin(t * 1.7);
		float fid = floor(f);
		float w = (0.21 * on) * (0.35 + 0.75 * ink_noise(vec2(atan(p.y, p.x) * 3.0, fid * 4.1) + p * 0.35));
		float fold = pen(fract(f) - 0.5, max(w, 0.001)) * step(0.02, w) * step(0.22, ink_noise(p * 1.3 + fid * 3.3));
		light = mix(light, 0.0, smoothstep(0.25, 0.6, on));
		light = max(light, fold);
	}

	// Rings round whoever stirs it.
	for (int i = 0; i < life_count; i++) {
		float d = distance(p, life[i].xy);
		float reach = life[i].z;
		if (d < reach) {
			float ring = fract((d - t * 1.1) / (0.34 * reach) + float(i) * 0.37) - 0.5;
			float on = pen(ring, 0.16 * (1.0 - d / reach) + 0.02) * step(0.30, ink_noise(p * 1.9 + floor(t * 4.0) * 0.7));
			light = max(light * step(reach * 0.45, d), on);
		}
	}

	// The shore: a black lip, foam that comes and goes, a second broken line.
	float foam = pen(edge - 0.34 - 0.16 * ink_noise(p * 2.6 + t * 0.8), 0.115) * step(0.24, ink_noise(p * 1.7 + 8.0 + floor(t * 3.0) * 0.4));
	float second = pen(edge - 0.95 - 0.30 * ink_noise(p * 1.7 - t * 0.5), 0.06) * step(0.46, ink_noise(p * 1.1 + 3.0));
	light = max(light, max(foam, second));
	col = mix(col, bone.rgb, light);
	ALBEDO = col;
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
