shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// A cut board over the finished page (rite_sign.gd). Red climbs its black.
uniform sampler2D board : source_color, filter_linear_mipmap;
uniform vec3 red : source_color = vec3(0.6, 0.16, 0.12);
uniform bool prize = false;
uniform vec3 yellow : source_color = vec3(1.0, 0.815, 0.13);
uniform float fill = 0.0;

void fragment() {
	vec4 c = texture(board, UV);
	float x = UV.x * 11.0;
	float tooth = abs(fract(x + 0.37 * floor(x)) - 0.5) * 0.07;
	float level = 1.0 - (0.08 + fill * 0.86) - tooth;
	if (fill > 0.0 && UV.y > level && dot(c.rgb, vec3(0.33)) < 0.06) {
		c.rgb = red;
	}
	vec2 dx = dFdx(UV) * 2.3;
	vec2 dy = dFdy(UV) * 2.3;
	if (prize && c.a < 0.98) {
		float rim = max(max(texture(board, UV + dx).a, texture(board, UV - dx).a),
			max(texture(board, UV + dy).a, texture(board, UV - dy).a));
		c.rgb = mix(yellow, c.rgb, c.a);
		c.a = max(c.a, rim);
	}
	ALBEDO = c.rgb;
	ALPHA = c.a;
}