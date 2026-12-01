shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform float decay = 0.;
uniform vec4 trough_ink : source_color = vec4(.639,.675,.722,1.);
varying float strength;
varying vec3 pigment;
void vertex() {
	strength = COLOR.a;
	pigment = mix(trough_ink.rgb, vec3(.65,.69,.66), COLOR.r);
}
void fragment() {
	vec2 p = UV * 2. - 1.;
	float grain = ink_noise(p*13.);
	float distance_to_line = abs(length(p)-.85+(grain-.5)*.035);
	float pixel = max(fwidth(length(p)),.001);
	float line = 1.-smoothstep(.0,pixel*1.1,distance_to_line);
	ALBEDO = mix(pigment,vec3(.21,.22,.14),decay);
	ALPHA = line*smoothstep(.36,.59,grain)*strength*(1.-decay*.55);
}
