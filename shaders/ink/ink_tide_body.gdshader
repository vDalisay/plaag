// What is under the rats: one black block, cut on the hollow side with the long
// strokes that run up a wave and over.
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform;
#include "res://shaders/ink/ink_tide.gdshaderinc"

uniform vec4 bone : source_color = vec4(0.957, 0.902, 0.765, 1.0);
varying flat int v_k;

void vertex() {
	v_k = int(INSTANCE_CUSTOM.x);
	vec3 p;
	vec3 t;
	vec3 n;
	tide_surface(UV, v_k, p, t, n);
	NORMAL = normalize(mat3(VIEW_MATRIX) * n);
	VERTEX = (VIEW_MATRIX * vec4(p - n * 0.10 - (crest[v_k].z < 0.2 ? vec3(0.0, 40.0, 0.0) : vec3(0.0)), 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
}

void fragment() {
	if (tide_window(VERTEX, FRAGCOORD, VIEW_MATRIX)) {
		discard;
	}
	// Between the furrows: long knife strokes, broken, swelling towards the crest.
	float across = (UV.x - 0.5) * crest[v_k].y / LANE;
	float cell = floor(across + 0.5);
	float h = ink_hash21(vec2(cell, float(v_k) + 3.0));
	float along = UV.y * 3.0 + h * 5.0;
	float stroke = ink_hash21(vec2(cell, floor(along)));
	float q = fract(along);
	float wide = 0.17 * sin(3.14159 * pow(q, 0.8)) * smoothstep(0.02, 0.5, UV.y) * (0.45 + 0.75 * stroke);
	float cut = step(abs(across + 0.5 - cell - 0.5 + 0.07 * sin(UV.y * 17.0 + h * 6.0)), wide);
	if (!FRONT_FACING || UV.y > 0.9) {
		// Under the lip they stand closer.
		float thin = across * 2.0;
		float c2 = floor(thin);
		float h2 = ink_hash21(vec2(c2, 9.0 + float(v_k)));
		cut = max(cut, step(abs(fract(thin) - 0.5), 0.24 * smoothstep(0.55 + 0.2 * h2, 1.0, UV.y)));
	}
	cut *= step(0.4, tide_env(UV.x, v_k));	ALBEDO = mix(tint.rgb, bone.rgb, cut);
}