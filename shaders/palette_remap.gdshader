// Whole-screen four-ink palette remap and start-of-Run fade (scripts/style/palette.gd).
// Runs on CanvasLayer 129 over the 3D page, HUD, menus, story plates and Transition.
//
// Each pixel's display sRGB colour is projected onto the two closed barycentric
// triangles sharing the INK-BONE spine: (INK, BONE, RED) and (INK, BONE, ENEMY).
// Using the hinged pair instead of a raw 3D tetrahedron inverse avoids amplifying
// 1/255 rounding noise on neutral greys (the default Verdigris tetrahedron has
// thickness ~0.008 in RGB). Near-variants outside the triangles snap to the nearest
// ink's weights while preserving their small offset, so dst == src is bit-exact
// identity on every pixel.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

// Source inks (display sRGB, matching screen_texture in 2D).
uniform vec3 src_ink = vec3(0.098039, 0.082353, 0.070588);
uniform vec3 src_bone = vec3(1.0, 0.945098, 0.811765);
uniform vec3 src_red = vec3(0.596078, 0.160784, 0.121569);
uniform vec3 src_enemy = vec3(0.16, 0.66, 0.60);

// Target inks (display sRGB).
uniform vec3 dst_ink = vec3(0.098039, 0.082353, 0.070588);
uniform vec3 dst_bone = vec3(1.0, 0.945098, 0.811765);
uniform vec3 dst_red = vec3(0.596078, 0.160784, 0.121569);
uniform vec3 dst_enemy = vec3(0.16, 0.66, 0.60);

// Start-of-Run fade: 0 = full colour, 1 = fully faded.
uniform float fade : hint_range(0.0, 1.0) = 0.0;
uniform float fade_chroma_min = 0.45;
uniform float fade_contrast_compress = 0.25;

// Closest point on the closed triangle (a, b, c) to p.
// Returns barycentric weights (wa, wb, wc) >= 0 with wa + wb + wc = 1, and squared distance.
vec3 project_tri(vec3 p, vec3 a, vec3 b, vec3 c, vec3 u, float uu, float qu, float s_ab, out float out_d2) {
	vec3 v = c - a;
	vec3 q = p - a;
	float uv = dot(u, v);
	float vv = dot(v, v);
	float qv = dot(q, v);
	float det = uu * vv - uv * uv;
	float s = 0.0;
	float t = 0.0;
	if (abs(det) > 1e-6) {
		float inv_det = 1.0 / det;
		s = (qu * vv - qv * uv) * inv_det;
		t = (qv * uu - qu * uv) * inv_det;
	}
	float r = 1.0 - s - t;
	if (r >= 0.0 && s >= 0.0 && t >= 0.0) {
		vec3 diff = q - s * u - t * v;
		out_d2 = dot(diff, diff);
		return vec3(r, s, t);
	}
	// Outside the triangle: the unique closest point lies on one of the three edges.
	vec3 diff_ab = q - s_ab * u;
	float best_d2 = dot(diff_ab, diff_ab);
	vec3 best_w = vec3(1.0 - s_ab, s_ab, 0.0);

	float t_ac = vv > 1e-6 ? clamp(qv / vv, 0.0, 1.0) : 0.0;
	vec3 diff_ac = q - t_ac * v;
	float d2_ac = dot(diff_ac, diff_ac);
	if (d2_ac < best_d2) {
		best_d2 = d2_ac;
		best_w = vec3(1.0 - t_ac, 0.0, t_ac);
	}

	vec3 e = c - b;
	float ee = dot(e, e);
	vec3 qb = p - b;
	float t_bc = ee > 1e-6 ? clamp(dot(qb, e) / ee, 0.0, 1.0) : 0.0;
	vec3 diff_bc = qb - t_bc * e;
	float d2_bc = dot(diff_bc, diff_bc);
	if (d2_bc < best_d2) {
		best_d2 = d2_bc;
		best_w = vec3(0.0, 1.0 - t_bc, t_bc);
	}

	out_d2 = best_d2;
	return best_w;
}

void fragment() {
	vec3 col = texture(screen_texture, SCREEN_UV).rgb;

	vec3 d_ink = dst_ink - src_ink;
	vec3 d_bone = dst_bone - src_bone;
	vec3 d_red = dst_red - src_red;
	vec3 d_enemy = dst_enemy - src_enemy;

	// Uniform branch: when all targets equal their sources, skip remap for exact identity.
	float delta_sum = dot(d_ink, d_ink) + dot(d_bone, d_bone) + dot(d_red, d_red) + dot(d_enemy, d_enemy);
	if (delta_sum > 1e-8) {
		vec3 u = src_bone - src_ink;
		float uu = dot(u, u);
		vec3 q = col - src_ink;
		float qu = dot(q, u);
		float s_ab = uu > 1e-6 ? clamp(qu / uu, 0.0, 1.0) : 0.0;

		float d2_r = 0.0;
		vec3 wr = project_tri(col, src_ink, src_bone, src_red, u, uu, qu, s_ab, d2_r);
		float d2_e = 0.0;
		vec3 we = project_tri(col, src_ink, src_bone, src_enemy, u, uu, qu, s_ab, d2_e);

		float pick_e = smoothstep(-0.0005, 0.0005, d2_r - d2_e);
		vec4 w = mix(vec4(wr.x, wr.y, wr.z, 0.0), vec4(we.x, we.y, 0.0, we.z), pick_e);

		// Residual-preserving barycentric rebuild:
		// inside either triangle this equals w.x*dst_ink + w.y*dst_bone + w.z*dst_red + w.w*dst_enemy;
		// near-variants outside snap to the nearest ink weights while keeping their small offset.
		col = clamp(col + w.x * d_ink + w.y * d_bone + w.z * d_red + w.w * d_enemy, vec3(0.0), vec3(1.0));
	}

	if (fade > 0.0001) {
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		col = mix(vec3(lum), col, mix(1.0, fade_chroma_min, fade));
		vec3 mid_grey = 0.5 * (dst_ink + dst_bone);
		col = mix(col, mid_grey, fade * fade_contrast_compress);
	}

	COLOR = vec4(col, 1.0);
}
