shader_type spatial;
render_mode ambient_light_disabled, diffuse_lambert, specular_schlick_ggx;

#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D wash_texture : repeat_enable, filter_linear_mipmap;
uniform sampler2D albedo_texture : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 world_xz;
varying float shadow_lines;
// The street's value ladder (scripts/style/look.gd): 0 today, 1 quiet, 2 night, 3 dusk.
global uniform float ink_look;
// 1 in quiet2 and night2 (look.gd): the street's and the foes' cuts kept.
global uniform float ink_look_detail;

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
	float dirt = 0.82;
	if ((ink_look > 0.5 && ink_look < 3.5)) {
		// A trial look's ground: grey, calm, at its own value (look_street in
		// ink_surface_shared.gdshaderinc), with fewer marks where the look is quiet.
		float v = pow(clamp(dot(pigment, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0), 0.4545);
		vec2 r = ink_look < 1.5 ? vec2(0.80, 0.97) : ink_look < 2.5 ? vec2(0.19, 0.23) : vec2(0.49, 0.55);
		pigment = ink_srgb_to_linear(vec3(mix(r.x, r.y, v))) * vec3(1.02, 1.0, 0.97);
		dirt = ink_look < 1.5 ? 0.3 : ink_look < 2.5 ? 0.82 : 0.25;
	}
	ALBEDO = mix(pigment, ink_srgb_to_linear(vec3(0.165, 0.129, 0.106)), marks.b * dirt);
	// In the trial looks the street marks itself for the page (page.gdshader's `street`).
	ROUGHNESS = (ink_look > 0.5 && ink_look < 3.5) ? (ink_look_detail > 0.5 ? 0.25 : 0.5) : 1.0;
	SPECULAR = 0.0;
}

void light() {
	float cast = smoothstep(0.35, 0.65, ATTENUATION);
	if (LIGHT_IS_DIRECTIONAL) {
		// The cast shadow's hatching: lighter in the quiet and dusk looks.
		float shadow_ink = abs(ink_look - 9.0) < 0.5 ? 0.85 : (ink_look < 0.5 || ink_look > 3.5) ? 0.56 : ink_look < 1.5 ? (ink_look_detail > 0.5 ? 0.32 : 0.2) : ink_look < 2.5 ? 0.56 : 0.35;
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.92 * (1.0 - shadow_ink * (abs(ink_look - 9.0) < 0.5 ? 1.0 : shadow_lines)), 1.0, cast);
	} else {
		float reach = ATTENUATION * clamp(dot(NORMAL, LIGHT) * 0.6 + 0.4, 0.0, 1.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * (step(0.085, reach) * 0.4 + step(0.36, reach) * 0.6);
	}
}
