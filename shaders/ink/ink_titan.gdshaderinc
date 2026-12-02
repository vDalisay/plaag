// An Abomination's body: bold flat tones, hatched on the shaded side, inside a
// pale or black rim (the RIM pass). Anything that would hide the Lead Rat opens
// along the hatch, as houses open for it.
#include "res://shaders/ink/ink_lib.gdshaderinc"

global uniform float wind_time;
uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap;
uniform vec3 lead_at = vec3(1e6);
uniform float window_radius = 2.4;
uniform float rim_width = 0.07;
uniform bool running = false;
uniform bool vertex_tones = true;
uniform sampler2D run_offsets : filter_nearest, repeat_disable;

varying vec3 v_local;
varying float v_hatch;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
	}
	float size = length(MODEL_MATRIX[1].xyz);
	if (running) {
		float phase = fract(float(INSTANCE_ID) * 0.618033989);
		float tq = floor(wind_time * 12.0 + phase * 7.0) / 12.0;
		float frame = floor(fract(tq * 2.25 + phase) * 16.0);
		VERTEX += (textureLod(run_offsets, vec2(UV2.x, (frame + 0.5) / 16.0), 0.0).rgb - 0.5) * 0.56;
	}
	v_local = VERTEX * size;
#ifdef RIM
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), size, length(MODEL_MATRIX[2].xyz));
	VERTEX += NORMAL * rim_width * (0.55 + 0.45 * min(size, axes.z)) / axes;
#endif
}

void fragment() {
	float d = dot(v_local.xz, vec2(0.707)) + v_local.y * 0.62;
	v_hatch = ink_lines(d, 0.16, length(vec2(dFdx(d), dFdy(d))) * VIEWPORT_SIZE.y / 1080.0);
	vec3 eye = (VIEW_MATRIX * vec4(lead_at, 1.0)).xyz;
	if (VERTEX.z > eye.z + 0.35 && length(VERTEX.xy - eye.xy) < window_radius) {
		// The page's own diagonal, in whole pixels: a cut, not a fade.
		if (mod(FRAGCOORD.x + FRAGCOORD.y, 9.0) > 1.6) {
			discard;
		}
	}
#ifdef RIM
	ALBEDO = tint.rgb;
#else
	ALBEDO = (vertex_tones ? COLOR.rgb : vec3(1.0)) * tint.rgb * texture(albedo_texture, UV).rgb;
#endif
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

#ifndef RIM
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float lit = smoothstep(-0.05, 0.06, dot(NORMAL, LIGHT));
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.62, 1.0, lit) * (1.0 - v_hatch * (1.0 - lit) * 0.9);
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * step(0.2, ATTENUATION) * 0.4;
	}
}
#endif
