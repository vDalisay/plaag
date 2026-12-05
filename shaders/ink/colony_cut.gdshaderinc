// The Colony's rats cut as blocks (scripts/modes/endless/colony_cut.gd). Every
// drawing is baked into `poses`, a row of places and a row of normals each; a rat
// steps through them at twelve drawings a second, as the VAT model did
// (swarm_rat_vat.gdshader), and reads the sim's colour for what it is: alpha its
// stride (0 at a meal), the coat pale for the piebald one in five, red for a
// fresh hit. The RIM pass draws the bone rim round the hide and the limbs only.
#include "res://shaders/ink/ink_lib.gdshaderinc"

global uniform float wind_motion;
global uniform float wind_time; // Scaled, paused scene clock.
uniform sampler2D poses : filter_nearest, repeat_disable;
uniform float pose_rate = 12.0;
// Kept for round.gd, which darkened the old fur with it; these inks are fixed.
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 ink_color : source_color = vec4(0.098, 0.082, 0.071, 1.0);
uniform vec4 bone_color : source_color = vec4(0.957, 0.902, 0.765, 1.0);
uniform vec4 red_color : source_color = vec4(0.80, 0.11, 0.07, 1.0);
// The rim: metres at a size of one, and never thinner than this on a 1080 page.
uniform float rim_width = 0.045;
uniform float rim_pixels = 1.4;

// Where the dead lie (scripts/vfx/body_field.gd): rats climb over them, and are
// drawn a hand's breadth in front of them.
uniform sampler2D body_field : filter_linear, repeat_enable, hint_default_black;
uniform float body_span = 128.0;
uniform float body_most = 0.5;
// Endless Reduced motion: keep the throw's ground trajectory, omit the flip.
uniform bool ground_throws = false;

// The texture's rows: standing, four trotting, four galloping, two at a meal.
const int STAND = 0;
const int TROT = 1;
const int GALLOP = 5;
const int MEAL = 9;

varying flat vec3 v_ink;

void vertex() {
	float role = UV.x;
	int id = int(UV.y + 0.5);
	float phase = fract(float(INSTANCE_ID) * 0.618033989);
	float drawing = floor(wind_time * pose_rate + phase * 7.0);
	float stride = clamp((COLOR.a - 0.25) / 0.75, 0.0, 1.0);
	int pose = STAND;
	if (COLOR.a < 0.12) {
		// In to the meal and back with a mouthful, three drawings each.
		pose = MEAL + int(mod(floor(drawing / 3.0), 2.0));
	} else if (stride > 0.12) {
		// A drawing a step: a gallop is four of them, three a second.
		pose = (stride < 0.55 ? TROT : GALLOP) + int(mod(drawing + floor(phase * 4.0), 4.0));
	}
	VERTEX = texelFetch(poses, ivec2(id, pose * 2), 0).xyz;
	NORMAL = texelFetch(poses, ivec2(id, pose * 2 + 1), 0).xyz;
	// The sim writes display colours: a coat (brown, or pale piebald) bled red by a hit.
	bool hurt = COLOR.r - COLOR.g > 0.3;
	bool cut = (role > 2.5 && role < 3.5) || role > 5.5;
	v_ink = cut ? (hurt ? red_color.rgb : bone_color.rgb) : (role > 3.5 && role < 4.5 ? red_color.rgb : ink_color.rgb);
#ifdef RIM
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	// A pixel on the page in metres: the same everywhere on an orthographic page.
	float depth = mix(max(-(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z, 0.1), 1.0, PROJECTION_MATRIX[3][3]);
	float rim = max(rim_width * (0.55 + 0.45 * min(axes.y, axes.z)), rim_pixels * 2.0 * depth / (abs(PROJECTION_MATRIX[1][1]) * 1080.0));
	VERTEX += NORMAL * rim / axes;
	if (role > 1.5) {
		// What lies on the hide has no rim: its triangles close to nothing.
		VERTEX = vec3(0.0);
	}
	v_ink = hurt ? red_color.rgb : bone_color.rgb;
#endif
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
	ALBEDO = v_ink;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

#ifndef RIM
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI;
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * step(0.2, ATTENUATION) * 0.4;
	}
}
#endif
