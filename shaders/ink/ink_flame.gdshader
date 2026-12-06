// A woodcut flame: a camera-facing teardrop that licks upward in steps of
// 1/12 s, drawn in bands (red ink rim, amber body, cream core) inside a
// black pen outline. Opaque (cut out), so it sorts like the rest of the drawing.
// The quad stands on its base (QuadMesh centre_offset y = 0.5); the node's
// X/Y scale set the flame's width and height.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform vec4 ink_color : source_color = vec4(0.06, 0.05, 0.04, 1.0);
uniform vec4 rim_color : source_color = vec4(0.70, 0.13, 0.08, 1.0);
uniform vec4 body_color : source_color = vec4(0.96, 0.56, 0.17, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.92, 0.70, 1.0);
uniform float step_rate = 12.0;
/// Pulls the flame toward the camera so walls behind a torch don't cut it.
uniform float depth_pull = 0.7;

varying float phase;
// The street's value ladder (scripts/style/look.gd): in the trial looks red is a
// meaning, so a prop's flame is bone and grey inside its black line.
global uniform float ink_look;
// 1 in quiet2 and night2 (look.gd): the street's and the foes' cuts kept.
global uniform float ink_look_detail;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	phase = ink_hash21(origin.xz * 3.17 + origin.y);
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	// Spherical billboard anchored at the base.
	vec3 world = origin + INV_VIEW_MATRIX[0].xyz * VERTEX.x * sx + INV_VIEW_MATRIX[1].xyz * VERTEX.y * sy;
	vec4 view = VIEW_MATRIX * vec4(world, 1.0);
	view.z += depth_pull;
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	float t = floor(TIME * step_rate + phase * 7.0) / step_rate + phase * 13.0;
	float y = 1.0 - UV.y;
	float x = (UV.x - 0.5) * 2.0;
	// The whole flame sways, more at the top.
	float sway = (ink_noise(vec2(t * 2.3, phase * 9.0)) - 0.5) * 0.55
		+ (ink_noise(vec2(y * 2.2 - t * 3.1, phase * 5.0)) - 0.5) * 0.45;
	x -= sway * y * y;
	// Teardrop: a round foot, a tapering body.
	float foot = 0.26;
	float w = y < foot
		? sqrt(max(0.0, 1.0 - pow((foot - y) / foot, 2.0)))
		: pow(max(0.0, (1.0 - y) / (1.0 - foot)), 0.85);
	w *= 0.92;
	float d = abs(x) / max(w, 0.001);
	// Tongues: noise rising through the flame eats notches out of its top.
	float n = ink_noise(vec2(x * 2.6 + phase * 4.0, y * 3.4 - t * 4.2));
	float lick = ink_noise(vec2(x * 5.5 - phase * 3.0, y * 6.0 - t * 6.5));
	// Two or three tips that split the top, shifting every step.
	float tips = 0.5 + 0.5 * sin(x * 7.5 + phase * 6.0 + floor(t * 3.0) * 1.7);
	d += ((n - 0.5) * 1.15 + (lick - 0.5) * 0.45) * smoothstep(0.12, 0.9, y);
	d += tips * 0.55 * smoothstep(0.45, 1.0, y);
	float f = 1.0 - d;
	if (f <= 0.0 || y > 0.999) {
		discard;
	}
	// Inner bands sit lower in the flame than its outline.
	float heat = f * (1.15 - y * 0.85) + (ink_noise(vec2(x * 4.0, y * 5.0 - t * 4.0)) - 0.5) * 0.18;
	vec3 rim = rim_color.rgb;
	vec3 body = body_color.rgb;
	vec3 core = core_color.rgb;
	if (ink_look > 0.5 && abs(ink_look - 10.0) > 0.5) {
		rim = ink_srgb_to_linear(vec3(0.46, 0.43, 0.39));
		body = ink_srgb_to_linear(vec3(0.80, 0.76, 0.67));
		core = ink_srgb_to_linear(vec3(0.96, 0.92, 0.80));
		if (ink_look > 1.5 && ink_look < 2.5 && ink_look_detail > 0.5) {
			// night2: a flame burns below the foes' bone.
			rim = ink_srgb_to_linear(vec3(0.22, 0.20, 0.18));
			body = ink_srgb_to_linear(vec3(0.40, 0.37, 0.33));
			core = ink_srgb_to_linear(vec3(0.58, 0.55, 0.48));
		}
	}
	vec3 col = rim;
	col = mix(col, body, step(0.24, heat));
	col = mix(col, core, step(0.55, heat));
	// A pen outline of constant screen width.
	float edge = fwidth(f) * 1.7;
	col = mix(col, ink_color.rgb, 1.0 - step(edge, f));
	ALBEDO = col;
}
