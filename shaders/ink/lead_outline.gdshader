shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;

// Six cuts around the stencil preserve the nose, tail and notches in the ears.
stencil_mode read, compare_not_equal, 1;

uniform vec4 tint : source_color = vec4(0.6, 0.16, 0.12, 1.0);
uniform vec2 way = vec2(1.0, 0.0);
uniform float width = 3.6;
// Along the tail (its tones' alpha under 1: 0.5 at the root, 0 at the tip,
// rat_meshes.gd _lead_tail) the line is this wide at the root and runs out
// before the tip, so the tail keeps an edge of its own instead of lying boxed
// in the body's.
uniform float tail_width = 1.6;
uniform bool inner;
uniform float lift;
// Under cover (a roof, a branch, a tall foe nearer the eye than the lifted
// figure by more than `cover` m) the figure is hidden but its line shows
// through, the red hatched with ink so that it prints darker where the Lead Rat
// has gone under something (the owner's call of 11 December, point 16 of
// docs/work/gods/feedback_beta3.md). The bone edge stays.
uniform vec4 under_ink : source_color = vec4(0.098, 0.082, 0.071, 1.0);
// More than the figure is deep, so that its own rim never counts: a roof, an
// awning or a branch does, a passer-by's head hardly.
uniform float cover = 0.6;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
global uniform float wind_motion;

void vertex() {
	float beat = wind_motion < 0.5 ? 0.0 : floor(TIME * 4.0);
	float cut = sin(dot(VERTEX.xz, vec2(15.7, 18.1)) + beat);
	float wide = COLOR.a > 0.75 ? width : tail_width * smoothstep(0.04, 0.80, COLOR.a * 2.0);
	// Keep the outer bone cut legible at distant zoom.
	float ward = smoothstep(30.0, 48.0, 2.0 / abs(PROJECTION_MATRIX[1][1]));
	wide *= 1.0 + ward * (inner ? 0.08 : 0.38);
	vec4 eye = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	eye.z += lift;
	vec4 at = PROJECTION_MATRIX * eye;
	at.xy += way * wide * (1.0 + 0.12 * cut)
			* 2.0 / 1080.0 * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0) * at.w;
	POSITION = at;
}

void fragment() {
	ALBEDO = tint.rgb;
	if (inner) {
		float d = texture(depth_texture, SCREEN_UV).r;
		vec4 under = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
		// Diagonal cuts 8 px apart at 1080 lines, three fifths of them ink.
		float px = (FRAGCOORD.x + FRAGCOORD.y) / max(VIEWPORT_SIZE.y / 1080.0, 0.01);
		if (under.z / under.w - (VERTEX.z + lift) > cover && fract(px / 8.0) < 0.6) {
			ALBEDO = under_ink.rgb;
		}
	}
	ALPHA = 1.0;
}
