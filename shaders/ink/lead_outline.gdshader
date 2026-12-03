shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;

// The Lead Rat's outline, printed after the page over everything: the figure
// set a little off in one direction, outside its own silhouette. Eight of these
// make the line. Each is cut to its own width, and re-cut a few times a second.
stencil_mode read, compare_not_equal, 1;

uniform vec4 tint : source_color = vec4(0.6, 0.16, 0.12, 1.0);
uniform vec2 way = vec2(1.0, 0.0);
// Pixels at 1080p.
uniform float width = 3.0;
uniform float boil = 1.0;
uniform float seed = 0.0;

void vertex() {
	float cut = fract(sin(seed * 12.9898 + floor(TIME * 4.0) * boil * 78.233) * 43758.5453);
	vec4 at = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	at.xy += way * width * (0.72 + 0.5 * cut) * 2.0 / 1080.0 * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0) * at.w;
	POSITION = at;
}

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = 1.0;
}