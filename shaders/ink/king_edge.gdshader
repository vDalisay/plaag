shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled;
stencil_mode read, compare_not_equal, 1;

// Offset the skinned silhouette outwards in page pixels. The Lead Rat mask
// keeps the cut outside his body, ears, teeth and tail.
uniform vec4 tint : source_color;
uniform float lift;
uniform float width = 3.0;
uniform float boil = 1.0;

void vertex() {
	vec2 outwards = (MODELVIEW_NORMAL_MATRIX * NORMAL).xy;
	outwards /= max(length(outwards), 0.001);
	float facet = floor(atan(outwards.y, outwards.x + 0.00001) * 1.27324);
	float cut = fract(sin(facet * 12.9898 + floor(TIME * 4.0) * boil * 78.233) * 43758.5453);
	vec4 eye = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	eye.z += lift;
	vec4 at = PROJECTION_MATRIX * eye;
	at.xy += outwards * width * (0.90 + 0.20 * cut) * 2.0 / 1080.0 * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0) * at.w;
	POSITION = at;
}

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = 1.0;
}
