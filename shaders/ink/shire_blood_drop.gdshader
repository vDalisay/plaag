// One tongue of the blood running down the Shire's river (shire_blood_run.gdshader
// moves them), cut as the woodcut skill cuts blood: a teardrop, thin where it is
// drawn out upstream, fattest at about 70 % of its length, a round head downstream;
// the radius of a segment growing with s*s. A black shadow side is sawn into it away
// from the light, a bone cut lies inside it on the lit side (upper left, as on all
// blood) where it is wide enough to carry one, and the rest is our red. A clot is a
// small black drop. Hard edges, no fade: it shrinks to nothing instead.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

// Length (negative: a clot), width, the way it points (radians in x-z), along.
varying flat vec4 cut;
varying flat vec4 dice;

void vertex() {
	cut = INSTANCE_CUSTOM;
	dice = COLOR;
}

void fragment() {
	float len = abs(cut.x);
	float wide = cut.y;
	bool clot = cut.x < 0.0;
	// Metres: x down the stream from its tail, y across.
	vec2 p = vec2(UV.x * len, (UV.y - 0.5) * wide);
	float r_most = wide * 0.5;
	float tail = r_most * 0.2;
	float fat = max(len - r_most * 1.03, tail + 0.001);
	float s = clamp((p.x - tail) / (fat - tail), 0.0, 1.0);
	float r = r_most * (0.1 + 0.9 * s * s);
	vec2 off = p - vec2(mix(tail, fat, s), 0.0);
	float d = length(off) - r;
	if (d > 0.0 || wide < 0.01) {
		discard;
	}
	vec3 red = vec3(0.451, 0.009, 0.005);
	vec3 black = vec3(0.006, 0.005, 0.004);
	vec3 bone = vec3(0.86, 0.80, 0.62);
	vec3 col = red;
	if (clot) {
		col = black;
	} else {
		// Its edge's way out, in the world (x east, z south), against the light from the
		// upper left of the page (north-west).
		vec2 out_l = length(off) > 0.0001 ? normalize(off) : vec2(0.0, 1.0);
		vec2 way = vec2(cos(cut.z), sin(cut.z));
		vec2 side = vec2(-way.y, way.x);
		vec2 out_w = out_l.x * way + out_l.y * side;
		float lit = dot(out_w, normalize(vec2(-1.0, -1.0)));
		// The shadow side, sawn: teeth along it, each wider at its foot.
		float tooth = fract(p.x / max(len, 0.01) * (4.0 + 3.0 * dice.y) + dice.w * 3.0);
		float sawn = r * (0.2 + 0.4 * tooth) * smoothstep(-0.05, -0.4, lit);
		if (d > -sawn) {
			col = black;
		}
		// The light on the wet: a sliver along the lit side, tapering at both ends.
		float run = clamp((s - 0.3) / 0.6, 0.0, 1.0);
		float half_cut = r * 0.16 * sin(3.14159 * run) * step(0.3, wide);
		if (lit > 0.25 && abs(d + r * 0.48) < half_cut) {
			col = bone;
		}
	}
	ALBEDO = col;
}
