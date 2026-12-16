shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;

// Match the living figure's view-space lift. Its place is kept for the line
// under cover too (roofs, branches, anything nearer the eye than the lifted
// figure by more than `cover` m), so the line goes round it there as well,
// hatched (lead_outline.gdshader). The wound's flash (keep_under off) colours
// only the part outside cover, as the opaque figure shows.
stencil_mode write, 1;
uniform float lift;
uniform vec4 tint : source_color = vec4(0.098, 0.082, 0.071, 0.002);
uniform bool keep_under = true;
uniform float cover = 0.1;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

void vertex() {
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += lift;
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	if (!keep_under) {
		float d = texture(depth_texture, SCREEN_UV).r;
		vec4 under = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
		if (under.z / under.w - (VERTEX.z + lift) > cover) {
			discard;
		}
	}
	ALBEDO = tint.rgb;
	ALPHA = tint.a;
}
