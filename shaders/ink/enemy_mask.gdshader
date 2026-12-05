shader_type spatial;
// Where a Prey that fights back stands on the page, its rim with it: nothing is
// printed, only the place is kept (stencil 4), so that its edge
// (enemy_edge_prey.gdshader) stays outside it. Brought a hair towards the camera so
// it wins against the body and rim it lies on.
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled;
stencil_mode write, 4;

// The surface's outermost rim, as its RIM pass has it (ink_titan).
uniform float rim_width = 0.0;
uniform float lift = 0.0;

void vertex() {
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), size, length(MODEL_MATRIX[2].xyz));
	VERTEX += NORMAL * rim_width * (0.55 + 0.45 * min(size, axes.z)) / axes;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.z += lift + 0.02;
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.002;
}
