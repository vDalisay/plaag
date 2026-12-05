// Small marks cut as blocks for the street (scripts/modes/endless/cut_marks.gd): the
// Blight mote and the burst a rat dies in. Every drawing of a mark is in one mesh;
// UV.x is a triangle's ink and UV.y the drawing it belongs to. The instance colour
// picks the drawing (red, in sixteenths) and brings the mark towards the camera
// (alpha, metres / 16: vfx_layers.gd). The RIM pass draws the bone rim round the
// black and red masses; what is cut into them has none.
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform vec4 ink_color : source_color = vec4(0.098, 0.082, 0.071, 1.0);
uniform vec4 bone_color : source_color = vec4(0.957, 0.902, 0.765, 1.0);
uniform vec4 red_color : source_color = vec4(0.80, 0.11, 0.07, 1.0);
// The rim: metres at a size of one, and never thinner than this on a 1080 page.
uniform float rim_width = 0.03;
uniform float rim_pixels = 1.4;

varying flat vec3 v_ink;

void vertex() {
	float role = UV.x;
	bool shown = abs(UV.y - floor(COLOR.r * 16.0 + 0.5)) < 0.5;
	// 0 ink and 1 red are masses; 2 bone, 3 red and 4 ink lie on them.
	v_ink = (role > 0.5 && role < 1.5) || (role > 2.5 && role < 3.5) ? red_color.rgb : (role > 1.5 && role < 2.5 ? bone_color.rgb : ink_color.rgb);
#ifdef RIM
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	// A pixel on the page in metres: the same everywhere on an orthographic page.
	float depth = mix(max(-(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z, 0.1), 1.0, PROJECTION_MATRIX[3][3]);
	float rim = max(rim_width * (0.55 + 0.45 * min(axes.x, axes.z)), rim_pixels * 2.0 * depth / (abs(PROJECTION_MATRIX[1][1]) * 1080.0));
	VERTEX += NORMAL * rim / axes;
	shown = shown && role < 1.5;
	v_ink = bone_color.rgb;
#endif
	if (!shown) {
		// Another drawing's triangles close to nothing.
		VERTEX = vec3(0.0);
	}
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.z += COLOR.a * 16.0;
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
