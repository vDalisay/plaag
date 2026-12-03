shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// A cut board over the finished page (rite_sign.gd). Red climbs its black.
uniform sampler2D board : source_color, filter_linear_mipmap;
uniform vec3 red : source_color = vec3(0.6, 0.16, 0.12);
uniform float fill = 0.0;

void fragment() {
	vec4 c = texture(board, UV);
	float x = UV.x * 11.0;
	float tooth = abs(fract(x + 0.37 * floor(x)) - 0.5) * 0.07;
	float level = 1.0 - (0.08 + fill * 0.86) - tooth;
	if (fill > 0.0 && UV.y > level && dot(c.rgb, vec3(0.33)) < 0.06) {
		c.rgb = red;
	}
	ALBEDO = c.rgb;
	ALPHA = c.a;
}