shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled;

// Match the living figure's view-space lift. Opaque roofs and branches
// reject the stencil and both outline passes at the same depth.
stencil_mode write, 1;
uniform float lift;
uniform vec4 tint : source_color = vec4(0.098, 0.082, 0.071, 0.002);

void vertex() {
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += lift;
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = tint.a;
}
