// One limb of the Drowned God. The mesh is a straight tentacle whose Y is the
// share of its length; the spine texture lays it where the pose wants it, two
// rows a limb: joints (xyz, girth) and the way its suckers look (xyz).
// INSTANCE_CUSTOM: x its first row, y seed, z how long it is, w 1 when it is small.
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D spine : filter_nearest, repeat_disable;
uniform float joints = 24.0;
uniform vec3 lead_at = vec3(1e6);
uniform float window_radius = 2.4;
uniform vec3 over = vec3(0.0, 1.50, 0.80);
uniform float rim_width = 0.16;
uniform vec4 bone : source_color = vec4(0.957, 0.902, 0.765, 1.0);

varying float v_skin;
varying flat float v_seed;
varying vec3 v_out;
varying flat float v_long;
varying float v_girth;
varying float v_wide;

vec4 joint(int row, int k) {
	return texelFetch(spine, ivec2(clamp(k, 0, int(joints) - 1), row), 0);
}

vec4 along(int row, float s) {
	float x = clamp(s, 0.0, 1.0) * (joints - 1.0);
	int k = int(min(floor(x), joints - 2.0));
	float f = x - float(k);
	vec4 a = joint(row, k - 1);
	vec4 b = joint(row, k);
	vec4 c = joint(row, k + 1);
	vec4 d = joint(row, k + 2);
	return b + 0.5 * f * (c - a + f * (2.0 * a - 5.0 * b + 4.0 * c - d + f * (3.0 * (b - c) + d - a)));
}

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
	}
	int row = int(INSTANCE_CUSTOM.x + 0.5);
	// A small one keeps every other sucker, and they are larger.
	if (INSTANCE_CUSTOM.w > 0.5 && UV2.y > 1.5) {
		VERTEX.xz = vec2(0.0);
	}
	float s = VERTEX.y;
	vec4 at = along(row, s);
	vec3 t = normalize(along(row, s + 0.012).xyz - along(row, s - 0.012).xyz + vec3(0.0, 1e-5, 0.0));
	vec3 n = along(row + 1, s).xyz;
	n = normalize(n - t * dot(n, t) + vec3(1e-5, 0.0, 0.0));
	vec3 b = cross(n, t);
	v_skin = UV2.x;
	v_seed = INSTANCE_CUSTOM.y;
	v_long = INSTANCE_CUSTOM.z;
	v_girth = at.w;
	v_wide = at.w * length(VERTEX.xz);
	vec3 out_dir = normalize(n * NORMAL.x + b * NORMAL.z + t * NORMAL.y);
	VERTEX = at.xyz + (n * VERTEX.x + b * VERTEX.z) * at.w;
	NORMAL = out_dir;
	// A small limb is cut over the crowd it works in, as grabs.gd carries whom it has.
	VERTEX += over * INSTANCE_CUSTOM.w;
#ifdef RIM
	VERTEX += out_dir * rim_width * max(0.3 + 0.7 * smoothstep(0.05, 0.9, at.w * (1.0 - 0.8 * s)), 1.2 * INSTANCE_CUSTOM.w * (1.0 - 0.55 * s));
#endif
	v_out = out_dir;
}

void fragment() {
	vec3 eye = (VIEW_MATRIX * vec4(lead_at, 1.0)).xyz;
	if (VERTEX.z > eye.z + 0.35 && length(VERTEX.xy - eye.xy) < window_radius) {
		if (mod(FRAGCOORD.x + FRAGCOORD.y, 9.0) > 1.6) {
			discard;
		}
	}
	ALBEDO = tint.rgb;
#ifndef RIM
	vec3 ink = COLOR.rgb;
	if (v_skin > 0.5) {
		// The knife follows the muscle: rows of cuts round the limb, in from both its
		// edges, long on the side the light comes from and short on the other, none
		// two alike; and a white line that keeps its edge off the black of the water.
		vec3 n = normalize((VIEW_MATRIX * vec4(normalize(v_out), 0.0)).xyz);
		float edge = length(n.xy);
		float side = 0.5 + 0.5 * dot(n.xy / max(edge, 0.01), vec2(-0.707, 0.707));
		float rows = UV.y * v_long / (0.15 + 0.11 * v_girth) + 0.9 * edge * edge + 0.5 * ink_noise(vec2(UV.y * 9.0, v_seed * 5.0));
		float id = floor(rows);
		float h = ink_hash21(vec2(id, v_seed * 7.0 + 1.0 + step(0.5, side)));
		float deep = mix(0.10, 0.80, side * side) * mix(0.55, 1.15, h);
		float w = 0.43 * smoothstep(1.0 - deep, 1.02, edge);
		float aa = fwidth(rows);
		float cut = (1.0 - smoothstep(w - aa, w + aa, abs(fract(rows) - 0.5))) * step(0.02, w);
		float in_from = v_wide * (1.0 - edge);
		float line = step(0.018, in_from) * step(in_from, 0.018 + (0.035 + 0.045 * side + 0.03 * (1.0 - smoothstep(0.35, 0.8, v_girth))) * mix(0.5, 1.0, ink_noise(vec2(UV.y * 40.0, v_seed * 3.0 + side * 5.0))));
		ink = mix(ink, bone.rgb, clamp(max(cut, line), 0.0, 1.0));
	}
	ALBEDO = ink * tint.rgb;
#endif
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
