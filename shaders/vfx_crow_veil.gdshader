// The sky closing over the street when the Great Crow has grown (stages 3-5):
// its wings reach in over the page from every edge as a few great black pinions
// in three wings, with the shadow of the rest hatched along the edges. The page
// round the Lead Rat stays open. Printed after the page, under every printed
// mark (vfx_layers.gd VEIL), so the Colony's marks and every enemy warning go on
// over it. The sky is far off, so it is held to the screen, not to the street.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
stencil_mode read, compare_not_equal, 2;

#include "res://shaders/ink/ink_lib.gdshaderinc"

global uniform vec3 endless_lead_at;
uniform vec4 black_ink : source_color = vec4(0.071, 0.055, 0.051, 1.0);
uniform vec4 bone_ink : source_color = vec4(0.93, 0.87, 0.74, 1.0);
// 0 open sky .. 1 the sky shut but for the window.
uniform float strength = 1.0;
// The wings' turn round the page, stepped by the caller.
uniform float spin = 0.0;
// The drawing of the wing beat, 0..3.
uniform float beat = 0.0;
// Pinions in each of the three wings.
uniform float per_wing = 4.0;
// The paper kept open round the Lead Rat, in screen heights.
uniform float window = 0.30;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);
}

// How far from `o` to the edge of the box along `d`.
float to_edge(vec2 o, vec2 d, vec2 lo, vec2 hi) {
	float tx = d.x > 0.0 ? (hi.x - o.x) / d.x : (d.x < 0.0 ? (lo.x - o.x) / d.x : 1e3);
	float ty = d.y > 0.0 ? (hi.y - o.y) / d.y : (d.y < 0.0 ? (lo.y - o.y) / d.y : 1e3);
	return min(tx, ty);
}

void lay(inout vec4 page, vec3 ink, float a) {
	a = clamp(a, 0.0, 1.0);
	page.rgb = mix(page.rgb, ink, a);
	page.a = max(page.a, a);
}

void fragment() {
	float aspect = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	float px = 1.0 / VIEWPORT_SIZE.y;
	float aa = px * 0.75;
	vec4 clip = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(endless_lead_at, 1.0));
	vec2 lead = clip.xy / clip.w * 0.5 + 0.5;
	vec2 uv = SCREEN_UV;
	vec2 p = (uv - lead) * vec2(aspect, 1.0);
	vec2 lo = -lead * vec2(aspect, 1.0);
	vec2 hi = (1.0 - lead) * vec2(aspect, 1.0);
	float r = length(p);
	vec4 page = vec4(0.0);
	vec2 hatch_px = FRAGCOORD.xy * 1080.0 / VIEWPORT_SIZE.y;

	// The shadow of the wings along the edges: open hatching, torn on its inner side.
	float edge = min(min(uv.x, 1.0 - uv.x) * aspect, min(uv.y, 1.0 - uv.y));
	float a = atan(p.y, p.x);
	float band = (0.020 + 0.050 * strength) * (0.70 + 0.60 * ink_noise(vec2(cos(a), sin(a)) * 2.6 + spin * 0.4 + 11.0));
	if (edge < band && r > window) {
		lay(page, black_ink.rgb, step(mod(hatch_px.x + hatch_px.y, 7.0), 2.2));
	}

	// The pinions: three wings of them, each a black blade reaching in from the edge
	// towards the Lead Rat, tapering to its point, curling as it comes.
	float pulse_table[4] = float[4](0.0, 0.55, 1.0, 0.45);
	for (int w = 0; w < 3; w++) {
		float centre = spin + float(w) * 2.094 + 0.55 * (ink_hash21(vec2(float(w), 3.0)) - 0.5);
		float flex = pulse_table[int(mod(beat + float(w), 4.0))];
		for (int k = 0; k < 5; k++) {
			if (float(k) >= per_wing) {
				break;
			}
			float h = ink_hash21(vec2(float(w) * 7.0 + float(k), 19.0));
			float h2 = ink_hash21(vec2(float(w) * 5.0 + float(k), 41.0));
			float theta = centre + (float(k) - (per_wing - 1.0) * 0.5) * (0.20 + 0.06 * h2);
			vec2 dir = vec2(cos(theta), sin(theta));
			vec2 nrm = vec2(-dir.y, dir.x);
			float far_ = to_edge(vec2(0.0), dir, lo, hi);
			// The longest in the middle of a wing; lengths 1:2.6, none like the next.
			float middle = 1.0 - abs(float(k) - (per_wing - 1.0) * 0.5) / max(per_wing * 0.5, 1.0);
			float len = (0.10 + 0.17 * h + 0.10 * middle) * (0.55 + 0.45 * strength) * (1.0 + 0.10 * flex);
			float tip = max(window + 0.02, far_ - len);
			len = far_ - tip;
			float along = dot(p, dir);
			if (along < tip || len <= 0.0) {
				continue;
			}
			float s = (along - tip) / max(len, 1e-3);
			float bend = (h2 - 0.5) * 0.9 * (1.0 - 0.3 * flex);
			float across = dot(p, nrm) + bend * (along - tip) * (along - tip) / max(len, 0.05);
			float wide = (0.040 + 0.055 * h2 + 0.03 * middle) * (0.60 + 0.40 * strength);
			float w_at = wide * pow(clamp(s, 0.0, 1.4), 0.62);
			// The vane is bitten in two places, as a crow's is.
			float nick = 1.0 - 0.38 * step(0.86, fract(s * 2.3 + h * 5.0)) * step(0.0, across);
			float d = abs(across) - w_at * 0.5 * nick;
			lay(page, bone_ink.rgb, 1.0 - smoothstep(-aa, aa, d - 2.4 * px));
			lay(page, black_ink.rgb, 1.0 - smoothstep(-aa, aa, d));
			// One shaft of light along every other pinion, gone before the tip.
			if (int(mod(float(k + w), 2.0)) == 0) {
				float shaft = abs(across + w_at * 0.12) - wide * 0.07 * clamp((s - 0.12) * 1.6, 0.0, 1.0) * (1.25 - 0.5 * s);
				lay(page, bone_ink.rgb, (1.0 - smoothstep(-aa, aa, shaft)) * step(0.16, s) * step(s, 1.2));
			}
		}
	}
	if (r < window || page.a < 0.02) {
		discard;
	}
	ALBEDO = page.rgb;
	ALPHA = page.a;
}
