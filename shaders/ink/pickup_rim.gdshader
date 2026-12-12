shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;

// A thin yellow reverse hull over the inked page, underneath hostile tells.
// Keep the original depth and the drawing selected by each MultiMesh slot.
uniform vec3 yellow : source_color = vec3(1.0, 0.815, 0.13);
uniform float pixels = 2.45;
uniform float lift = 0.0;
uniform bool mote = false;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 outward = MODELVIEW_NORMAL_MATRIX * NORMAL;
	float width = pixels * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * 1080.0);
	view.xyz += normalize(outward) * width;
	view.z += lift;
	if (mote) {
		// See cut_mark.gdshaderinc. No highlight on airborne fragments.
		float pose = floor(COLOR.r * 16.0 + 0.5);
		view.z += COLOR.a * 16.0;
		if (UV.x >= 1.5 || pose > 1.5 || abs(UV.y - pose) > 0.5) {
			view.xyz = vec3(0.0);
		}
	}
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	ALBEDO = yellow;
	ALPHA = 1.0;
}
