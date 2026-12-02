// Solid effects (particles, flames): flat colour inked by the page pass.
// COLOR.a brings the depth towards the camera (metres / 16): vfx_layers.gd.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, shadows_disabled;

#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform float glow = 0.0;
varying vec3 ink;

void vertex() {
	ink = ink_srgb_to_linear(COLOR.rgb);
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += COLOR.a * 16.0;
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	ALBEDO = ink;
	ROUGHNESS = 1.0;
	EMISSION = ink * glow;
}
