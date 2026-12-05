shader_type spatial;
// Where one of the Colony's crows is on the page (scripts/style/colony_line.gd):
// nothing is printed, only the place is kept (stencil 8), so that its red line
// (colony_line.gdshader) stays outside it. Brought a hair towards the camera so it
// wins against the body it lies on; a roof in front of the bird still hides it.
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled;
stencil_mode write, 8;

// The body's own rim in metres, if it keeps one (ink_titan's RIM pass).
uniform float rim_width = 0.0;

void vertex() {
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), size, length(MODEL_MATRIX[2].xyz));
	VERTEX += NORMAL * rim_width * (0.55 + 0.45 * min(size, axes.z)) / axes;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.z += 0.02;
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.002;
}
