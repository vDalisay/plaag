// Black Lightning's strokes (breed_bolt.gd): the knife's line behind each Runner
// as it leaps from person to person, printed after the page in the ink. Each
// stroke is a thin ribbon (UV.x along it, UV.y across) that tapers to nothing at
// both ends and is nicked once, as a gouge is. No alpha: ink or nothing.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
stencil_mode read, compare_not_equal, 2;

#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform vec4 black_ink : source_color = vec4(0.071, 0.055, 0.051, 1.0);

void fragment() {
	float s = UV.x;
	// Fullest a third of the way from its tail, a point at either end.
	float body = s < 0.32 ? s / 0.32 : 1.0 - (s - 0.32) / 0.68;
	body = pow(clamp(body, 0.0, 1.0), 0.55);
	// One nick in the stroke, where the knife lifted.
	float nick = 1.0 - 0.5 * step(0.62, s) * step(s, 0.68);
	float across = abs(UV.y * 2.0 - 1.0);
	if (across > body * nick) {
		discard;
	}
	ALBEDO = black_ink.rgb;
	ALPHA = 1.0;
}
