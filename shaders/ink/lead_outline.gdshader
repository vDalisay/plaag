shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;

// Two expanded silhouettes over the stencil. The figures have smooth hull
// normals, including where two flat faces meet. Width stays in page pixels.
stencil_mode read, compare_not_equal, 1;

uniform vec4 tint : source_color = vec4(0.6, 0.16, 0.12, 1.0);
uniform float width = 3.6;
global uniform float wind_motion;

void vertex() {
	vec2 outward = (MODELVIEW_NORMAL_MATRIX * NORMAL).xy;
	float beat = wind_motion < 0.5 ? 0.0 : floor(TIME * 4.0);
	float cut = sin(dot(VERTEX.xz, vec2(15.7, 18.1)) + beat);
	vec4 at = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	at.xy += outward / max(length(outward), 0.32) * width * (1.0 + 0.12 * cut)
			* 2.0 / 1080.0 * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0) * at.w;
	POSITION = at;
}

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = 1.0;
}