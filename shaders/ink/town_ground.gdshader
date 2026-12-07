shader_type spatial;
render_mode ambient_light_disabled, diffuse_lambert, specular_schlick_ggx;

#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D wash_texture : repeat_enable, filter_linear_mipmap;
uniform sampler2D albedo_texture : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 world_xz;
varying float shadow_lines;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	if (!OUTPUT_IS_SRGB) COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
}

void fragment() {
	vec2 strokes = texture(albedo_texture, UV).rg;
	vec3 marks = texture(wash_texture, world_xz / 5.2).rgb;
	float drawing = mix(strokes.r, strokes.g, COLOR.a);
	vec3 pigment = COLOR.rgb * mix(1.0, drawing, 0.53) * (0.975 + 0.04 * (marks.r - 0.47));
	float stroke = dot(world_xz, vec2(0.7071)) + (marks.g - 0.5) * 0.052;
	shadow_lines = ink_lines(stroke, 0.094, length(vec2(dFdx(stroke), dFdy(stroke))) * VIEWPORT_SIZE.y / 1080.0);
	ALBEDO = mix(pigment, ink_srgb_to_linear(vec3(0.165, 0.129, 0.106)), marks.b * 0.82);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float cast = smoothstep(0.35, 0.65, ATTENUATION);
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.92 * (1.0 - 0.56 * shadow_lines), 1.0, cast);
	} else {
		float reach = ATTENUATION * clamp(dot(NORMAL, LIGHT) * 0.6 + 0.4, 0.0, 1.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * (step(0.085, reach) * 0.4 + step(0.36, reach) * 0.6);
	}
}
