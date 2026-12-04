// The shadow the Great Crow throws on the street: its body laid flat, printed
// after the page as close hatching against the page's own diagonal, so it reads
// as a shadow over street, swarm and crowd and hides none of them. Never over
// the Lead Rat: a torn island of paper stays round him.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
stencil_mode read, compare_not_equal, 2;

#include "res://shaders/ink/ink_lib.gdshaderinc"

global uniform vec3 endless_lead_at;
uniform vec4 black_ink : source_color = vec4(0.071, 0.055, 0.051, 1.0);
// Metres of paper kept round the Lead Rat.
uniform float paper = 4.0;
// Pixels (at 1080 lines) from one hatch line to the next, and how many are ink.
uniform float spacing = 6.0;
uniform float ink_width = 1.7;

void fragment() {
	vec3 eye = (VIEW_MATRIX * vec4(endless_lead_at, 1.0)).xyz;
	vec2 off = VERTEX.xy - eye.xy;
	float a = atan(off.y, off.x);
	float torn = paper * (0.88 + 0.22 * ink_noise(vec2(cos(a), sin(a)) * 2.2 + 7.0));
	if (length(off) < torn) {
		discard;
	}
	vec2 px = FRAGCOORD.xy * 1080.0 / VIEWPORT_SIZE.y;
	if (mod(px.x - px.y, spacing) > ink_width) {
		discard;
	}
	ALBEDO = black_ink.rgb;
	ALPHA = 1.0;
}
