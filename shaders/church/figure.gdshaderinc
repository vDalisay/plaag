// The Church's figures: blocks printed over the finished page (after page.gdshader),
// so that bare white and the enemy ink stay what they are. Flat inks from a list
// of eight, hatched on the side away from the light; nothing is see-through.
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform vec4 inks[8] : source_color;
uniform vec3 lead_at = vec3(1e6);
uniform float window_radius = 2.1;
uniform float rim_width = 0.07;
uniform int rim_ink = 0;
// Metres the block is brought towards the page, so that no roof hides it.
uniform float lift = 0.0;
uniform float hatch = 0.17;
// 1: burnt blank, the last thing the Archangel is.
uniform float blank = 0.0;
// Two drawings of a page-flat block (a wing) need no shaded side.
uniform bool flat_tones = false;

varying flat int v_ink;
varying vec3 v_local;
varying vec3 v_out;

void vertex() {
	v_ink = int(COLOR.r * 10.0 + 0.5);
	float size = length(MODEL_MATRIX[1].xyz);
	v_local = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz;
	v_out = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
#ifdef RIM
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), size, length(MODEL_MATRIX[2].xyz));
	VERTEX += NORMAL * rim_width / max(axes, vec3(0.05));
#endif
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += lift;
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	vec3 eye = (VIEW_MATRIX * vec4(lead_at, 1.0)).xyz;
	if (length(VERTEX.xy - eye.xy) < window_radius && mod(FRAGCOORD.x + FRAGCOORD.y, 9.0) > 2.0) {
		discard;
	}
#ifdef RIM
	vec3 c = inks[rim_ink].rgb;
#else
	vec3 c = inks[v_ink].rgb;
	if (!flat_tones) {
		float lit = dot(v_out, normalize(vec3(-0.55, 0.62, 0.45)));
		float d = dot(v_local.xz, vec2(0.75, -0.55)) + v_local.y * 0.8;
		float px = length(vec2(dFdx(d), dFdy(d))) * VIEWPORT_SIZE.y / 1080.0;
		float pale = (v_ink == 1 || v_ink == 2 || v_ink == 4 || v_ink == 6) ? 1.0 : 0.0;
		float shade = smoothstep(0.12, -0.45, lit);
		float line = ink_lines(d, hatch, max(px * 1.4, hatch * mix(0.22, 0.62, shade)));
		c = mix(c, inks[0].rgb, pale * step(0.02, shade) * line);
	}
	if (blank > 0.5) {
		c = inks[2].rgb;
	}
#endif
	ALBEDO = c;
	ALPHA = 1.0;
}
