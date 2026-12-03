shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;

// Where the Lead Rat is on the page: nothing is printed, only the place is kept
// so that its outline stays outside it.
stencil_mode write, 1;

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.002;
}