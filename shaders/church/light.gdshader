// Holy light and what warns of it, printed over the finished page. The shape lies
// on whatever the page shows there (found again from the depth), so it climbs
// walls and roofs. Light is cut, not poured: the paper is laid bare in a torn
// opening, black strokes run away from its edge and gouges run into it, and what
// is black on the page stays black.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Under an Exterminator (ink_exterminator*.gdshader).
stencil_mode read, compare_not_equal, 2;
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec4 pigment : source_color;
uniform vec4 bright : source_color;
uniform vec4 ink : source_color = vec4(0.098, 0.082, 0.07, 1.0);
uniform vec4 bone : source_color = vec4(0.957, 0.902, 0.765, 1.0);

const int ROUND = 0;
const int LANE = 1;
const int CONE = 2;
const int RING = 3;
const int JUDGE = 4;
const int CROSS = 5;
const int WARN = 0;
const int LIT = 1;
const int ASH = 2;

uniform int kind = 0;
uniform int mode = 0;
uniform vec2 origin;
uniform vec2 dir = vec2(1.0, 0.0);
// ROUND: radius. LANE, CROSS: length, half width. CONE: length, half angle. RING: radius, half width.
uniform vec2 size = vec2(3.0, 1.0);
uniform int count = 1;                  // of cones, or of gaps in a ring
uniform vec4 gaps[4];                   // RING: angle, half angle. JUDGE: shelter at xy, radii zw
uniform float hole = 1.2;
// A flat thing that stands over the street (the Archangel): the light falls behind it.
uniform vec4 slab = vec4(0.0, 0.0, 0.0, 1000.0);
uniform vec2 slab_at;
uniform float slab_reach = 0.0;
uniform float fill = 0.0;
uniform float seed = 0.0;

float turned(float a) {
	return abs(mod(a + PI, TAU) - PI);
}

// Metres outside the shape (below nothing: inside). `e` runs along its edge in
// strokes, `wrap` of them before they come round; `deep` is how far in it is to
// the middle of the shape.
float shape(vec2 p, vec2 w, out float e, out float wrap, out float deep) {
	vec2 q = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
	float r = length(p);
	float a = atan(q.y, q.x) + PI;
	wrap = 4096.0;
	deep = size.x;
	if (kind == ROUND) {
		wrap = max(11.0, floor(TAU * size.x / 0.62));
		e = a / TAU * wrap;
		return r - size.x;
	}
	if (kind == LANE) {
		vec2 d = abs(q - vec2(size.x * 0.5, 0.0)) - vec2(size.x * 0.5, size.y);
		deep = size.y;
		// Strokes lean along it.
		e = d.x > d.y ? q.y / 0.34 + 900.0 : (q.x - abs(d.y) * 0.9 * sign(d.y)) / 0.62 + (q.y > 0.0 ? 300.0 : 600.0);
		return max(d.x, d.y);
	}
	if (kind == CROSS) {
		vec2 k = abs(q.x) > abs(q.y) ? q : q.yx;
		vec2 d = abs(k) - vec2(size.x, size.y);
		deep = size.y;
		float arm = (abs(q.x) > abs(q.y) ? 0.0 : 1200.0) + (k.x > 0.0 ? 0.0 : 600.0);
		e = arm + (d.x > d.y ? k.y / 0.40 + 300.0 : (abs(k.x) - abs(d.y) * 0.9 * sign(d.y)) / 0.62 + (k.y > 0.0 ? 100.0 : 200.0));
		return max(d.x, d.y);
	}
	if (kind == CONE) {
		float step_a = TAU / float(count);
		float near = mod(a - PI + step_a * 0.5, step_a) - step_a * 0.5;
		float which = floor((a - PI + step_a * 0.5) / step_a);
		float side = (abs(near) - size.y) * min(r, 14.0);
		float d = max(max(side, r - size.x), hole - r);
		deep = max(0.4, size.y * r);
		e = side > r - size.x ? r / 0.62 + which * 60.0 + (near > 0.0 ? 1000.0 : 2000.0) : near * size.x / 0.45 + which * 40.0 + 3000.0;
		return d;
	}
	if (kind == RING) {
		float d = abs(r - size.x) - size.y;
		deep = size.y;
		wrap = floor(TAU * size.x / 0.62);
		e = a / TAU * wrap + (r > size.x ? 0.0 : 0.5);
		for (int i = 0; i < count; i++) {
			float side = (gaps[i].y - turned(atan(p.y, p.x) - gaps[i].x)) * max(r, 1.0);
			if (side > d) {
				d = side;
				e = r / 0.5 + float(i) * 77.0;
			}
		}
		return d;
	}
	// JUDGE: everywhere but the shelters, each a pair of folded wings.
	float out_d = 1e3;
	e = 0.0;
	for (int i = 0; i < count; i++) {
		vec2 s = w - gaps[i].xy;
		float at = atan(s.y, s.x);
		float far = (length(s / gaps[i].zw) - 1.0) * min(gaps[i].z, gaps[i].w);
		if (far < out_d) {
			out_d = far;
			wrap = max(9.0, floor(TAU * gaps[i].z / 0.7));
			e = (at + PI) / TAU * wrap;
		}
	}
	return -out_d;
}

// A row of knife strokes standing on an edge: how long the stroke is here. Each
// tapers to nothing, none as long as the next, some are missing.
float strokes(float e, float wrap, float salt, float missing, out float i) {
	i = floor(e);
	float f = fract(e);
	float k = mod(i, wrap);
	float peak = 0.30 + 0.4 * ink_hash21(vec2(k, salt + 2.0));
	float long = ink_hash21(vec2(k, salt + 5.0));
	long *= step(missing, ink_hash21(vec2(k, salt + 11.0)));
	float tri = f < peak ? f / peak : (1.0 - f) / (1.0 - peak);
	return long * long * tri + long * 0.3 * smoothstep(0.0, 0.2, tri);
}

// The middle of a lane or of a cross's arms: metres off it, and how far along
// from the root to the tip (0..1).
vec2 spine(vec2 p) {
	vec2 q = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
	if (kind == LANE) {
		return vec2(abs(q.y) + max(0.0, max(-q.x, q.x - size.x)) * 4.0, clamp(q.x / size.x, 0.0, 1.0));
	}
	vec2 k = abs(q.x) > abs(q.y) ? q : q.yx;
	return vec2(abs(k.y) + max(0.0, abs(k.x) - size.x) * 4.0, abs(k.x) / size.x);
}

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 seen = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 1.0)).xyz;
	vec3 down = normalize((INV_VIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
	// Over rats and what else is low it lies as it does on the stones, or its edges crumble.
	vec2 w = world.y < 1.3 ? (world - down * (world.y / down.y)).xz : world.xz;
	if (slab_reach > 0.0 && world.y > 1.2 && abs(dot(world, slab.xyz) - slab.w) < 3.2 && abs(world.x - slab_at.x) < slab_reach) {
		discard;
	}
	vec3 scene = texture(screen_texture, SCREEN_UV).rgb;
	float tone = max(scene.r, max(scene.g, scene.b));
	// What is black and stands up is not written on.
	float standing = step(0.9, world.y) * step(tone, 0.10);
	vec2 p = w - origin;
	float e;
	float wrap;
	float deep;
	float d = shape(p, w, e, wrap, deep);
	if (d > 2.4) {
		discard;
	}
	float high = step(2.6, world.y);
	float r = length(p);
	float i;
	// The drawing of it: one of three.
	float salt = mod(floor(seed), 3.0) * 31.0;
	// Lanes and crosses are straps: whole edges, and one line down the middle.
	bool strap = kind == LANE || kind == CROSS;
	// Never a straight edge, never a true circle.
	d += ((ink_noise(w * 0.55 + 3.0) - 0.5) * 0.30 + (ink_noise(w * 2.1) - 0.5) * 0.12) * (strap ? 0.55 : 1.0);
	vec3 c = pigment.rgb;
	float keep = 0.0;
	if (mode == WARN) {
		// A torn rim, its strokes of uneven length, gaps between: black, bone outside
		// it, the Church's ink inside.
		float k = floor(e * 0.5);
		float broken = step(0.16, ink_hash21(vec2(mod(k, wrap), 4.0)));
		float tooth = strokes(e, wrap, 1.0, 0.1, i);
		float t = d - 0.30 * tooth;
		float body = step(abs(t + 0.02), 0.11) * broken;
		float halo = step(abs(t - 0.20), 0.11) * broken;
		float inner = step(t, -0.13) * step(-0.13 - 0.34 * strokes(e * 1.0 + 0.5, wrap, 7.0, 0.2, i), t);
		// It fills with strokes driven in from the edge.
		float reach = strokes(e * 0.8 + 0.25, floor(wrap * 0.8), 21.0, 0.34, i);
		float driven = step(d, -0.1) * step(-d, 0.1 + deep * 0.95 * reach * fill * fill);
		keep = max(max(body, halo), max(inner, driven * (1.0 - high))) * (1.0 - standing);
		c = pigment.rgb;
		if (strap) {
			// Two whole edges with few teeth, and down the middle the Church's ink, as
			// thick as the time that has gone: that line is what is counted.
			t = d - 0.16 * strokes(e * 0.6, floor(wrap * 0.6), 1.0, 0.45, i);
			body = step(abs(t + 0.02), 0.075);
			halo = step(abs(t - 0.14), 0.075);
			vec2 mid = spine(p);
			float wide = (0.11 + size.y * 0.27 * fill) * (1.0 - 0.75 * mid.y * mid.y) + (ink_noise(w * 1.7) - 0.5) * 0.10;
			float core = step(mid.x, wide) * step(d, -0.05);
			float cut = step(mid.x, wide + 0.10) * step(d, -0.05) * (1.0 - core);
			keep = max(max(body, halo), max(core, cut)) * (1.0 - standing);
			body = max(body, cut);
			halo *= 1.0 - cut;
		}
		c = mix(c, bone.rgb, halo);
		c = mix(c, ink.rgb, body);
	} else if (mode == LIT) {
		float dark = step(tone, 0.10) + step(0.30, scene.r - max(scene.g, scene.b));
		float tear = (kind == JUDGE ? -0.55 : strap ? 0.40 : 0.85) * strokes(e, wrap, salt, 0.12, i);
		float t = d - tear;
		float inside = step(t, 0.0);
		float gouge = 0.0;
		float mark = 0.0;
		if (kind == JUDGE) {
			// Wedges of bare paper from under it; the town between them.
			float a = (atan(p.y, p.x) + PI) / TAU * 29.0;
			float kk = floor(a);
			float f = fract(a) + (ink_noise(vec2(r * 0.55, kk * 3.1)) - 0.5) * 0.10 + (ink_noise(vec2(r * 2.3, kk)) - 0.5) * 0.04;
			float from = 0.10 + 0.22 * ink_hash21(vec2(mod(kk, 29.0), 3.0 + salt));
			float to = from + 0.36 + 0.34 * ink_hash21(vec2(mod(kk, 29.0), 8.0));
			float wedge = step(from, f) * step(f, to) * step(2.0 + 5.0 * ink_hash21(vec2(kk, 6.0)), r);
			float width = TAU / 29.0 * r;
			gouge = step(abs(f - to) * width, 0.05 + 0.16 * ink_noise(vec2(r * 0.4, kk + 7.0))) * step(2.0, r) + step(abs(f - from) * width, 0.02 + 0.12 * ink_noise(vec2(r * 0.5, kk + 3.0))) * step(2.0, r);
			inside *= max(wedge, gouge);
			gouge *= step(d, -0.4);
		} else {
			// Gouges from the edge inwards, long and few.
			float long = strokes(e * 0.5 + 0.2, floor(wrap * 0.5), salt + 40.0, 0.38, i);
			gouge = step(d, -0.05) * step(-d, deep * (strap ? 0.42 : 0.72) * long);
			float more = strokes(e * 0.5 + 0.7, floor(wrap * 0.5), salt + 60.0, 0.78, i);
			mark = step(d, -0.18) * step(-d, deep * 0.5 * more) * (strap ? 0.0 : 1.0);
			if (strap) {
				// One broken line of ink down the middle.
				vec2 mid = spine(p);
				mark = step(mid.x, 0.17 * (1.0 - 0.7 * mid.y) + (ink_noise(w * 1.7) - 0.5) * 0.08) * step(0.30, ink_noise(vec2(mid.y * 9.0, 2.0 + salt)));
			}
		}
		c = bone.rgb;
		c = mix(c, pigment.rgb, mark);
		c = mix(c, ink.rgb, gouge);
		// Black that stays black, so that what dies in it is seen.
		keep = inside * (1.0 - min(dark, 1.0));
		// A black crowd is cut by it, lengthwise, or it would not be there at all; and
		// its edge is a bone line wherever it lies on black.
		vec2 way = kind == LANE || kind == CROSS ? (abs(dot(p, dir)) > abs(dot(p, vec2(-dir.y, dir.x))) || kind == LANE ? dir : vec2(-dir.y, dir.x)) : normalize(p + 1e-4);
		float scratch = step(0.50, ink_noise(vec2(dot(w, vec2(-way.y, way.x)) * 4.6, dot(w, way) * 0.62 + salt)));
		float over_black = min(dark, 1.0) * (1.0 - standing) * step(world.y, 1.6);
		if (over_black > 0.5 && inside > 0.5) {
			float edge = step(-0.16, t);
			float line = strap ? mark : 0.0;
			keep = max(keep, max(max(scratch * (1.0 - gouge), edge), line));
			c = line > 0.5 ? pigment.rgb : bone.rgb;
		}
		// Round it the dark is thick: strokes that run away from it and die.
		float away = (kind == JUDGE ? 0.9 : strap ? 0.55 : 1.45) * strokes(e * 1.0 + 0.5, wrap, salt + 80.0, 0.05, i);
		float rim = step(0.0, t) * step(t, 0.13 + away * step(0.02, away));
		if (kind == JUDGE) {
			rim = step(abs(t + 0.10), 0.16);
		}
		c = mix(c, ink.rgb, rim);
		keep = max(keep, rim * (1.0 - high * step(0.4, t)));
		if (high > 0.5) {
			// On walls and roofs it is only cut in.
			keep *= max(step(abs(t), 0.12), step(abs(fract(dot(w, vec2(0.6, -0.8)) / 0.62 + 0.7 * ink_noise(w * 0.5)) - 0.5), 0.08 + 0.34 * ink_noise(w * 0.8 + 5.0)));
		}
	} else {
		// Burnt out: a charred, broken edge and a few cuts, going.
		float tooth = strokes(e, wrap, 3.0, 0.2, i);
		float band = step(abs(d - 0.2 * tooth), (0.12 + 0.30 * tooth) * (1.0 - fill));
		float long = strokes(e * 0.5 + 0.2, floor(wrap * 0.5), 40.0, 0.4, i);
		float scrape = kind == JUDGE ? 0.0 : step(d, -0.05) * step(-d, min(deep, 3.0) * 0.6 * long * (1.0 - fill));
		keep = max(band, scrape) * step(fill, 0.25 + 0.75 * ink_hash21(vec2(floor(e), 5.0)));
		c = ink.rgb;
	}
	if (keep < 0.5) {
		discard;
	}
	ALBEDO = c;
	ALPHA = 1.0;
}
