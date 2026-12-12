shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;

// Reserve the Lead Rat for the outline. Under a wheel or roof, print the
// hidden part in dark ink so the moving silhouette stays whole.
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
stencil_mode write, 1;

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 under = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	float cover = smoothstep(0.5, 0.9, under.z / under.w - VERTEX.z);
	ALBEDO = vec3(0.0069, 0.0052, 0.0044);
	ALPHA = mix(0.002, 0.75, cover);
}