// Colony rat: vertex-animated (VAT) run cycle drawn in the ink look (shaders/ink/ink_surface.gdshader).
// Poses step at `pose_rate` per second like the six-drawing sheets (docs/adr/0002).
shader_type spatial;
render_mode ambient_light_disabled, diffuse_lambert, specular_schlick_ggx;

#include "res://shaders/ink/ink_lib.gdshaderinc"

global uniform float wind_motion;
global uniform float wind_time; // Scaled, paused scene clock.
// The street's value ladder (scripts/style/look.gd): on the night street the fur goes
// down to true black, under the street's own near-black, so the page cuts its lines in
// bone (page.gdshader).
global uniform float ink_look;
// 1 in quiet2 and night2 (look.gd): the street's and the foes' cuts kept.
global uniform float ink_look_detail;
uniform sampler2D run_offsets : filter_nearest, repeat_disable;
uniform float cycles_per_second = 2.25;
// Pose steps per second (0 = smooth playback).
uniform float pose_rate = 12.0;
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 ink_color : source_color = vec4(0.165, 0.129, 0.106, 1.0);
// Multiplies the fur (white = unchanged); Endless darkens it for its four inks.
uniform vec4 tint : source_color = vec4(1.0);
uniform float shade_tone : hint_range(0.3, 1.0) = 0.92;
uniform float hatch_strength : hint_range(0.0, 1.0) = 0.8;
uniform float hatch_spacing = 0.09;

// Where the dead lie (scripts/vfx/body_field.gd): rats climb over them, and are
// drawn a hand's breadth in front of them.
uniform sampler2D body_field : filter_linear, repeat_enable, hint_default_black;
uniform float body_span = 128.0;
uniform float body_most = 0.5;
// Endless Reduced motion: keep the throw's ground trajectory, omit the flip.
uniform bool ground_throws = false;

uniform float hatch_angle = 0.785;

varying vec3 v_local;
varying float v_hatch;

void vertex() {
	// The packed MultiMesh buffer carries display-space colours.
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
	}
	float phase = fract(float(INSTANCE_ID) * 0.618033989);
	float tq = pose_rate > 0.0 ? floor(wind_time * pose_rate + phase * 7.0) / pose_rate : wind_time;
	float frame = fract(tq * cycles_per_second + phase) * 16.0;
	vec2 lookup = vec2(UV2.x, (floor(frame) + 0.5) / 16.0);
	vec2 next = vec2(UV2.x, (mod(floor(frame) + 1.0, 16.0) + 0.5) / 16.0);
	float blend = pose_rate > 0.0 ? 0.0 : fract(frame);
	vec3 encoded = mix(textureLod(run_offsets, lookup, 0.0).rgb,
			textureLod(run_offsets, next, 0.0).rgb, blend);
	float stride = clamp((COLOR.a - 0.25) / 0.75, 0.0, 1.0);
	VERTEX += (encoded - 0.5) * 0.56 * stride;
	if (COLOR.a < 0.12) {
		// Feet plant while the shoulders dip, hold and wrench back (-Z is the nose).
		float pull = smoothstep(0.42, 0.78, fract(tq * 2.0 + phase));
		float shoulder = smoothstep(-0.15, 0.75, -VERTEX.z);
		VERTEX.y = VERTEX.y * mix(0.78, 0.94, pull) - shoulder * (0.09 - 0.07 * pull);
		VERTEX.z += shoulder * (-0.13 + 0.24 * pull);
	}
	v_local = VERTEX;
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float heap = textureLod(body_field, at.xz / body_span, 0.0).r;
	VERTEX.y += heap * body_most / max(length(MODEL_MATRIX[1].xyz), 0.05);
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (ground_throws && wind_motion < 0.5 && COLOR.a > 0.99) {
		float scale = length(MODEL_MATRIX[0].xyz);
		vec2 side = normalize(MODEL_MATRIX[0].xz);
		mat3 upright = mat3(vec3(side.x, 0.0, side.y), vec3(0.0, 1.0, 0.0), vec3(-side.y, 0.0, side.x));
		vec3 ground = vec3(MODEL_MATRIX[3].x, 0.06, MODEL_MATRIX[3].z);
		view = VIEW_MATRIX * vec4(ground + upright * VERTEX * scale, 1.0);
		NORMAL = normalize(transpose(mat3(MODEL_MATRIX)) * upright * NORMAL);
	}
	view.z += 0.35 * heap;
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	ALBEDO = COLOR.rgb * texture(albedo_texture, UV).rgb * tint.rgb;
	if (ink_look > 1.5 && ink_look < 2.5) {
		ALBEDO *= 0.3;
		if (ink_look_detail > 0.5) {
			// night2: a firmer bone rim where the fur turns from the eye.
			EMISSION = ink_srgb_to_linear(vec3(0.93, 0.87, 0.74)) * 0.5 * smoothstep(0.86, 0.99, 1.0 - abs(dot(NORMAL, VIEW)));
		}
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec2 dir = vec2(cos(hatch_angle), sin(hatch_angle));
	float d = dot(v_local.xz, dir) + v_local.y * 0.62;
	v_hatch = ink_lines(d, hatch_spacing, length(vec2(dFdx(d), dFdy(d))) * VIEWPORT_SIZE.y / 1080.0);
}

void light() {
	vec3 lc = LIGHT_COLOR / PI;
	if (LIGHT_IS_DIRECTIONAL) {
		float ndl = dot(NORMAL, LIGHT);
		float lit = smoothstep(-0.03, 0.10, ndl) * smoothstep(0.35, 0.65, ATTENUATION);
		float lines = v_hatch * max(1.0 - lit, 0.32 * (1.0 - smoothstep(0.16, 0.38, ndl))) * hatch_strength;
		DIFFUSE_LIGHT += lc * mix(shade_tone, 1.0, lit) * (1.0 - lines);
		SPECULAR_LIGHT += lc * ink_color.rgb * lines;
	} else {
		DIFFUSE_LIGHT += lc * clamp(dot(NORMAL, LIGHT) * 0.6 + 0.4, 0.0, 1.0) * ATTENUATION;
	}
}
