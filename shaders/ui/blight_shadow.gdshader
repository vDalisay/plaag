shader_type canvas_item;
render_mode unshaded;

uniform float shroud = 0.0;

void fragment() {
	if (shroud > 0.0) {
		vec2 side = (SCREEN_UV - 0.5) * vec2(2.0, 1.65);
		float edge = smoothstep(0.42, 1.08, length(side));
		float hatch = step(0.73, fract(dot(FRAGCOORD.xy, vec2(0.138, 0.095))));
		float dark = shroud * edge * (0.79 + 0.14 * hatch);
		COLOR.rgb = mix(COLOR.rgb, vec3(0.024, 0.009, 0.013), dark);
		COLOR.a += (1.0 - COLOR.a) * dark;
	}
}
