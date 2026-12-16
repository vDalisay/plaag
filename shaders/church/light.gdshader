// Holy light and what warns of it, printed over the finished page. The shape lies
// on whatever the page shows there (found again from the depth), so it climbs
// walls and roofs. Light is cut, not poured: a torn opening of bone, the
// Church's bright ink in its edge and its cuts, and the black only a bite round it.
// A warning is the same shape as an outline of that ink with a few strokes of it
// over the ground it will take. Nothing on the page is louder.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Under an Exterminator (ink_exterminator*.gdshader).
stencil_mode read, compare_not_equal, 2;
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec4 bright : source_color;
uniform vec4 ink : source_color = vec4(0.098, 0.082, 0.07, 1.0);
uniform vec4 white : source_color = vec4(0.956863, 0.901961, 0.764706, 1.0);
// The street foes' light (light.gd `Patch.cut()`): its body cut, not poured. The street shows
// between strokes of bone laid along the light's way; the Church's ink stays round its edge and
// in its gouges. 0 leaves the poured bone (the Archangel's, the wards').
uniform float cut_body = 0.0;

const int ROUND = 0;
const int LANE = 1;
const int CONE = 2;
const int RING = 3;
const int JUDGE = 4;
const int CROSS = 5;
const int EYE = 6;
const int EYES = 7;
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
// The Archangel's eyes: open ones in its light along a lane, a cone or the judgement.
uniform float eyed = 0.0;
// Where every eye looks, on the ground (the Lead Rat).
uniform vec2 look = vec2(0.0);
// The Church's own blows (light.gd `open_holy`, beta 4): 1 holy light, cut as rays struck out
// from a bare centre; 2 holy fire (`Patch.fire()`), one sheet of bone flame rimmed black.
// 0 the plain light of everyone else who borrows this shader.
uniform float holy = 0.0;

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
	if (kind == EYE) {
		// One eye cut into the street: half its length, half its height.
		deep = size.y;
		e = 0.0;
		return max(abs(q.x) - size.x * 1.3, abs(q.y) - size.y * 1.6);
	}
	if (kind == EYES) {
		// A field of them, as far as the radius.
		deep = 1.0;
		e = 0.0;
		return r - size.x - 3.0;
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

// Torn strokes lying across a shape, `gap` metres apart: 1 inside one.
float hatch(vec2 along, float gap, float half_wide, float salt) {
	float row = floor(along.y / gap);
	float off = abs(fract(along.y / gap) - 0.5) * gap;
	float from = ink_hash21(vec2(row, salt + 1.0));
	// Every stroke swells and thins, and breaks off somewhere.
	float swell = 0.45 + 0.75 * ink_noise(vec2(along.x * 0.55 + from * 40.0, row * 3.7));
	float broken = step(0.30, ink_noise(vec2(along.x * 0.34 + from * 17.0, row * 1.9 + salt)));
	return step(off, half_wide * swell) * broken;
}

// Holy light's rays (beta 4): one grammar for every Church blow, sized by its patch. Rays
// are struck out from a bare centre, about a metre apart where they are widest: from the
// middle of a round, the point of a cone, the middle line of a ring's band, the root of a
// lane or the heart of a cross, along each arm. Gives x: across the ray's cell (-0.5..0.5),
// y: from the centre to the edge (0..1), z: the cell's width in metres here, w: which ray.
// How many rays go round a cone or a ring this far out: about a metre to two apart at its
// edge, and doubled as it grows, so that one that travels keeps its rays where they were
// and new ones open between them.
float rays_round(float reach) {
	return 12.0 * exp2(floor(log2(clamp(reach * 0.5, 1.0, 12.0))));
}

vec4 ray_cell(vec2 p, vec2 q, vec2 arm, float r) {
	if (kind == ROUND) {
		float n = max(10.0, floor(TAU * size.x / 1.05));
		float u = (atan(p.y, p.x) + PI) / TAU * n;
		return vec4(fract(u) - 0.5, r / max(size.x, 0.01), TAU * r / n, mod(floor(u), n));
	}
	if (kind == CONE) {
		float step_a = TAU / float(max(count, 1));
		float ang = atan(q.y, q.x);
		float which = floor((ang + step_a * 0.5) / step_a);
		float near = ang - which * step_a;
		float n = rays_round(size.x);
		float u = near / TAU * n;
		float from = min(hole, size.x - 0.5);
		return vec4(fract(u) - 0.5, (r - from) / max(size.x - from, 0.01), TAU * r / n, floor(u) + which * 31.0);
	}
	if (kind == RING) {
		// Turned with `dir`, so that a ring that rolls (the Cherub's Wheel) turns its rays.
		float n = rays_round(size.x);
		float u = (atan(q.y, q.x) + PI) / TAU * n;
		return vec4(fract(u) - 0.5, abs(r - size.x) / max(size.y, 0.01), TAU * size.x / n, mod(floor(u), n));
	}
	// Lanes and crosses: light runs along them, in streaks across their width.
	float n = max(2.0, floor(2.0 * size.y / 0.5));
	float u = (arm.y + size.y) / (2.0 * size.y) * n;
	float which = kind == CROSS ? (abs(q.x) > abs(q.y) ? 0.0 : 50.0) + (arm.x > 0.0 ? 0.0 : 100.0) : 0.0;
	return vec4(fract(u) - 0.5, (kind == CROSS ? abs(arm.x) : arm.x) / max(size.x, 0.01), 2.0 * size.y / n, floor(u) + which);
}

float seg(vec2 p, vec2 from, vec2 to, out float h) {
	vec2 pa = p - from;
	vec2 ba = to - from;
	h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h);
}

// One of the Archangel's eyes cut into the street. `l` is metres in its own frame,
// up the page; `a` half its length, `b` half its height; `open` 0 shut .. 1 wide;
// `grow` how far its time has gone; `seen` which way it looks. Gives the ink there:
// 1 the Church's, 2 white, 3 black, 0 none.
int an_eye(vec2 l, float a, float b, float open, float grow, float dot_m, vec2 seen) {
	float u = l.x / a;
	if (abs(u) > 1.3 || abs(l.y) > b * 1.7) {
		return 0;
	}
	float bow = max(0.0, 1.0 - u * u);
	float hair = max(0.10, dot_m * 2.0);
	float taper = 0.40 + 0.60 * bow;
	float shut = -0.32 * b * bow;
	float up = mix(shut, b * bow * 0.92, open);
	float lo = mix(shut, -0.70 * b * bow, open);
	int got = 0;
	float h;
	if (open < 0.04) {
		// Shut: one lid sagging and its lashes hanging, the Church's ink, white round
		// it so that it shows on a black crowd; the lid thickens as the time goes.
		float t = max(dot_m * 2.2, (0.11 + 0.20 * grow) * taper);
		float off = abs(l.y - shut);
		if (abs(u) <= 1.0 && off < t) {
			return 1;
		}
		for (int k = 0; k < 5; k++) {
			float uk = -0.62 + 0.31 * float(k) + 0.06 * sin(float(k) * 7.1);
			float y0 = -0.32 * b * (1.0 - uk * uk);
			float len = b * (0.36 + 0.22 * fract(float(k) * 0.618 + 0.3));
			float dd = seg(l, vec2(uk * a, y0), vec2(uk * a + uk * b * 0.5, y0 - len), h);
			float w = max(dot_m * 1.6, (0.06 + 0.09 * grow) * (1.0 - h * 0.75));
			if (dd < w) {
				return 1;
			}
			if (dd < w + hair) {
				got = 2;
			}
		}
		if (abs(u) <= 1.06 && off < t + hair) {
			got = 2;
		}
		return got;
	}
	float rim = max(dot_m * 2.4, (0.13 + 0.05 * b) * taper);
	float edge = max(0.08, dot_m * 1.4);
	if (abs(u) < 1.0 && l.y < up && l.y > lo) {
		// The iris looks at the Lead Rat, as far as the lids let it.
		float ri = 0.62 * b * min(1.0, open * 1.3);
		vec2 ic = vec2(seen.x * a * 0.30, seen.y * b * 0.14 - 0.08 * b);
		float di = length(l - ic);
		if (di < ri * 0.50) {
			return 3;
		}
		if (di < ri) {
			return 1;
		}
		if (di < ri + edge) {
			return 3;
		}
		if (up - l.y < rim || l.y - lo < rim * 0.7) {
			return 1;
		}
		return 2;
	}
	if (abs(u) < 1.1 && ((l.y >= up && l.y - up < edge * 1.6) || (l.y <= lo && lo - l.y < edge))) {
		return 3;
	}
	// Lashes up off the upper lid, none as long as the next.
	for (int k = 0; k < 6; k++) {
		float uk = -0.70 + 0.28 * float(k) + 0.05 * sin(float(k) * 5.3);
		float y0 = mix(-0.32 * b * (1.0 - uk * uk), b * (1.0 - uk * uk) * 0.92, open);
		float len = b * open * (0.32 + 0.30 * fract(float(k) * 0.618));
		float dd = seg(l, vec2(uk * a, y0), vec2(uk * a * 1.12, y0 + len), h);
		if (dd < max(dot_m * 1.6, 0.10 * (1.0 - h * 0.8))) {
			return 1;
		}
	}
	return 0;
}

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 seen = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 1.0)).xyz;
	vec3 down = normalize((INV_VIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
	// A dot of the page in metres: no line is ever thinner than it can be seen.
	float dot_m = 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	// Over rats and what else is low it lies as it does on the stones, or its edges crumble.
	vec2 w = world.y < 1.3 ? (world - down * (world.y / down.y)).xz : world.xz;
	// It is drawn lifted towards the eye (cast.gd `cut`), over the highest roof.
	if (slab_reach > 0.0 && world.y > 9.0 && dot(world, slab.xyz) - slab.w > 6.0 && abs(world.x - slab_at.x) < slab_reach) {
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
	d += ((ink_noise(w * 0.55 + 3.0) - 0.5) * 0.30 + (ink_noise(w * 2.1) - 0.5) * 0.12) * (strap ? 0.55 : 0.9);
	vec2 q = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
	// Along the arm one stands in, and across it.
	vec2 arm = kind == CROSS && abs(q.y) > abs(q.x) ? q.yx : q;
	vec3 c = bright.rgb;
	float keep = 0.0;
	// Holy light is cut as rays (beta 4); a shape too thin to hold them keeps its plain cut.
	bool rayed = holy > 0.5 && ((kind == ROUND && size.x > 0.6) || kind == CONE || (kind == RING && size.y > 0.38) || (strap && size.y > 0.28));
	bool fire = holy > 1.5 && (kind == ROUND || kind == RING || kind == LANE);
	vec4 rc = vec4(0.0);
	float s0 = 0.0;
	float hk = 0.0;
	if (rayed) {
		rc = ray_cell(p, q, arm, r);
		// The bare centre: no ray starts nearer it than this.
		s0 = kind == ROUND ? clamp(0.9 / size.x, 0.12, 0.45) : kind == CONE ? (size.x - hole > 3.0 ? 0.10 : 0.0) : kind == RING ? 0.18 : clamp(1.0 / max(size.x, 0.1), 0.04, 0.3);
		hk = ink_hash21(vec2(rc.w, 23.0));
	}
	if (kind == EYE || kind == EYES) {
		// Its eyes: shut in the street while they wait, open when they burn.
		vec2 l = q;
		float ea = size.x;
		float eb = size.y;
		vec2 mid = origin;
		bool there = true;
		if (kind == EYES) {
			// gaps[0]: a cell's length and height, the rows left shut (from, to);
			// gaps[1]: an eye's half length and half height.
			float j = floor(q.y / gaps[0].y + 0.5);
			float off = mod(j, 2.0) * 0.5 * gaps[0].x;
			float ii = floor((q.x - off) / gaps[0].x + 0.5);
			vec2 cc = vec2(ii * gaps[0].x + off, j * gaps[0].y);
			float sz = 0.86 + 0.07 * mod(ii * 7.0 + j * 13.0, 4.0);
			there = (j < gaps[0].z || j > gaps[0].w) && length(cc) < size.x;
			ea = gaps[1].x * sz;
			eb = gaps[1].y * sz;
			l = q - cc;
			mid = origin + dir * cc.x + vec2(-dir.y, dir.x) * cc.y;
		}
		l.y = -l.y;
		vec2 to = look - mid;
		vec2 seen = length(to) > 0.01 ? normalize(vec2(dot(to, dir), -dot(to, vec2(-dir.y, dir.x)))) : vec2(0.0);
		float open = mode == WARN ? smoothstep(0.84, 1.0, fill) * 0.28 : 1.0;
		int got = there ? an_eye(l, ea, eb, open, fill, dot_m, seen) : 0;
		if (mode == ASH) {
			// Burnt out: its lids in black, breaking up as it goes.
			got = (got == 1 || got == 3) && step(fill, 0.2 + 0.8 * ink_hash21(floor(l * 2.5) + 3.0)) > 0.5 ? 3 : 0;
		}
		keep = got > 0 ? 1.0 - high : 0.0;
		c = got == 1 ? bright.rgb : got == 2 ? white.rgb : ink.rgb;
	} else if (mode == WARN) {
		// A whole line of the Church's ink, white outside it so that it shows on a
		// black crowd, a few teeth driven in.
		float line = max(strap ? 0.20 : 0.26, dot_m * 4.0);
		float hair = max(0.11, dot_m * 2.0);
		float t = d - (strap ? 0.10 : 0.20) * strokes(e * 0.6, floor(wrap * 0.6), 1.0, 0.45, i);
		float band = step(t, 0.0) * step(-line, t);
		float halo = step(0.0, t) * step(t, hair);
		// Over the ground it will take: a few long strokes.
		float ground = 0.0;
		float thick = max(0.09, dot_m * 1.6);
		if (rayed) {
			// Holy: thin rays out of the bare centre, reaching further as the time goes; when
			// they touch the line it falls. A few are missing, none as long as the next.
			float reach = s0 + (1.0 - s0) * (0.12 + 0.88 * fill) * (0.80 + 0.20 * hk);
			float thin = max(dot_m * 2.0, 0.08 + 0.08 * rc.y);
			ground = step(abs(rc.x) * rc.z, thin) * step(s0, rc.y) * step(rc.y, reach) * step(0.16, hk);
		} else if (strap) {
			float lean = abs(arm.y) + 0.0;
			ground = hatch(vec2(arm.y, arm.x * 0.82 - lean * 0.60), 1.9, thick, 3.0);
		} else if (kind == ROUND || kind == CONE) {
			// Driven in from the edge, further as the time goes.
			float long = strokes(e * 0.5 + 0.25, floor(wrap * 0.5), 21.0, 0.40, i);
			ground = step(-d, deep * 0.95 * long * (0.15 + 0.85 * fill));
		} else {
			ground = hatch(vec2(w.x * 0.88 + w.y * 0.47, w.y * 0.88 - w.x * 0.47), kind == JUDGE ? 3.4 : 1.7, thick * (kind == JUDGE ? 1.8 : 1.4), 5.0);
		}
		ground *= step(d, -line * 0.5);
		float core = 0.0;
		float cut = 0.0;
		if (strap) {
			// Down the middle one line, as thick as the time that has gone, white on
			// both sides of it: that line is what is counted.
			vec2 mid = spine(p);
			float wide = max(dot_m * 1.8, 0.10 + size.y * 0.20 * fill) * (1.0 - 0.6 * mid.y * mid.y) + (ink_noise(w * 1.7) - 0.5) * 0.08;
			core = step(mid.x, wide) * step(d, -0.05);
			cut = step(mid.x, wide + hair) * step(d, -0.05) * (1.0 - core);
			ground *= step(wide + hair + 0.12, mid.x);
		}
		keep = max(max(band, halo), max(max(core, cut), ground * (1.0 - high) * (1.0 - standing)));
		c = mix(bright.rgb, white.rgb, max(halo, cut) * (1.0 - band));
	} else if (mode == LIT && fire) {
		// Holy fire (beta 4): bone flame rimmed black, one sheet of it. A band of black along
		// each edge, and out of the bone down its middle tongues of bone lick out into the
		// black towards both edges, leaning as flames do, none as long as the next; it
		// flickers through three drawings. On the lit page of a seal it is its black that
		// shows the flames, on the street its bone. The rim is its extent: nothing is drawn
		// outside it.
		float dark = step(tone, 0.10) + step(0.30, scene.r - max(scene.g, scene.b));
		float in_m = -d;
		float half_w = kind == ROUND ? size.x : size.y;
		float deep_m = min(half_w * 0.80, 1.4);
		float tongue = strokes(e * 0.8 + in_m * 1.1, floor(wrap * 0.8), salt + 50.0, 0.04, i);
		float black = step(in_m, deep_m * (1.0 - 0.84 * tongue));
		black = max(black, step(in_m, max(dot_m * 2.4, 0.12)));
		// What is black and dies in it is still seen, scratched into the bone.
		vec2 way = kind == LANE ? dir : normalize(p + 1e-4);
		float scratch = step(0.66, ink_noise(vec2(dot(w, vec2(-way.y, way.x)) * 3.4, dot(w, way) * 0.75 + salt)));
		float bites = max(min(dark, 1.0) * scratch * (1.0 - black), standing);
		keep = step(d, 0.0) * (1.0 - bites);
		c = mix(white.rgb, ink.rgb, black);
		if (high > 0.5) {
			// On walls and roofs only its black licks are cut.
			keep *= black;
		}
	} else if (mode == LIT) {
		float dark = step(tone, 0.10) + step(0.30, scene.r - max(scene.g, scene.b));
		float tear = (kind == JUDGE ? -0.55 : strap ? 0.34 : rayed ? 0.40 : 0.75) * strokes(e * 0.75, floor(wrap * 0.75), salt, 0.18, i);
		float t = d - tear;
		float inside = step(t, 0.0);
		float green = 0.0;
		float wedge = 0.0;
		float rim = max(kind == JUDGE ? 0.40 : 0.24, dot_m * 4.0);
		float line = 0.0;
		if (kind == JUDGE) {
			// Wedges of white from under it, cut apart by the Church's ink; a little of
			// the town between them.
			float a = (atan(p.y, p.x) + PI) / TAU * 29.0;
			float kk = floor(a);
			float f = fract(a) + (ink_noise(vec2(r * 0.55, kk * 3.1)) - 0.5) * 0.10 + (ink_noise(vec2(r * 2.3, kk)) - 0.5) * 0.04;
			float from = 0.04 + 0.14 * ink_hash21(vec2(mod(kk, 29.0), 3.0 + salt));
			float to = from + 0.52 + 0.28 * ink_hash21(vec2(mod(kk, 29.0), 8.0));
			float wedge = step(from, f) * step(f, to) * step(1.0 + 4.0 * ink_hash21(vec2(kk, 6.0)), r);
			float width = TAU / 29.0 * r;
			float bite = step(abs(f - to) * width, max(dot_m, 0.04 + 0.10 * ink_noise(vec2(r * 0.4, kk + 7.0)))) * step(2.0, r);
			green = step(0.0, to - f) * step((to - f) * width, 0.16 + 0.34 * ink_noise(vec2(r * 0.4, kk + 7.0)));
			green = max(green, step(0.0, f - from) * step((f - from) * width, 0.05 + 0.16 * ink_noise(vec2(r * 0.5, kk + 3.0))));
			inside *= max(wedge, bite);
			line = bite * step(d, -0.4);
			green = max(green, step(abs(t + 0.10), rim));
		} else if (rayed) {
			// Holy (beta 4): bare light, and the Church's ink between its rays, widening from
			// the bare centre out; they stop short of the rim, so that its edge is whole.
			green = step(-rim, t);
			float grow = smoothstep(s0, 1.0, rc.y);
			float wide = (0.26 + 0.30 * hk) * grow * step(0.10, hk);
			wedge = step(abs(rc.x), wide * 0.5) * step(d, -rim * 1.6);
		} else {
			green = step(-rim, t);
			// Gouges from the edge inwards, long and few.
			float long = strokes(e * 0.4 + 0.2, floor(wrap * 0.4), salt + 40.0, 0.46, i);
			green = max(green, step(d, -0.05) * step(-d, deep * (strap ? 0.40 : 0.66) * long));
			if (strap) {
				// And one broken line of it down the middle.
				vec2 mid = spine(p);
				green = max(green, step(mid.x, max(dot_m * 1.4, 0.14 * (1.0 - 0.7 * mid.y)) + (ink_noise(w * 1.7) - 0.5) * 0.06) * step(0.34, ink_noise(vec2(mid.y * 9.0, 2.0 + salt))));
			}
		}
		if (cut_body > 0.5 && kind != JUDGE && !rayed) {
			// Strokes of bone along the light's way, none as long as the next: rays out of a
			// cone (they spread as it goes), across a ring's band, down a lane.
			vec2 lay;
			if (kind == CONE) {
				float step_c = TAU / float(max(count, 1));
				float ang = atan(q.y, q.x);
				lay = vec2(r, (ang - floor((ang + step_c * 0.5) / step_c) * step_c) * 9.0);
			} else if (kind == RING) {
				lay = vec2(r * 2.2, atan(p.y, p.x) * max(size.x, 2.0));
			} else if (strap) {
				lay = vec2(arm.x, arm.y * 2.2);
			} else {
				lay = vec2(r * 2.2, atan(p.y, p.x) * max(size.x, 2.0));
			}
			float rays = hatch(lay, 0.56, max(dot_m * 1.4, 0.12), salt + 7.0);
			inside *= max(min(green, 1.0), rays);
		}
		c = mix(white.rgb, bright.rgb, min(max(green, wedge), 1.0));
		c = mix(c, ink.rgb, line);
		// What is black stays so in scratches, so that what dies in it is seen.
		vec2 way = strap ? (kind == LANE || abs(q.x) > abs(q.y) ? dir : vec2(-dir.y, dir.x)) : normalize(p + 1e-4);
		float scratch = step(0.66, ink_noise(vec2(dot(w, vec2(-way.y, way.x)) * 3.4, dot(w, way) * 0.75 + salt)));
		float bites = max(min(dark, 1.0) * scratch * (1.0 - min(green, 1.0)), standing);
		keep = inside * (1.0 - bites);
		// The dark bites it thinly, and a few strokes run away and die.
		float away = (kind == JUDGE ? 0.5 : strap ? 0.25 : 0.80) * strokes(e * 0.7 + 0.5, floor(wrap * 0.7), salt + 80.0, 0.35, i);
		float edge = kind == JUDGE ? 0.0 : step(0.0, t) * step(t, max(0.10, dot_m * 1.6) + away * step(0.02, away));
		c = mix(c, ink.rgb, edge);
		keep = max(keep, edge * (1.0 - high * step(0.3, t)));
		if (high > 0.5) {
			// On walls and roofs it is only cut in.
			keep *= max(step(abs(t + rim * 0.4), rim * 0.6), step(abs(fract(dot(w, vec2(0.6, -0.8)) / 0.62 + 0.7 * ink_noise(w * 0.5)) - 0.5), 0.14 + 0.36 * ink_noise(w * 0.8 + 5.0)));
		}
		if (eyed > 0.5 && keep > 0.5 && high < 0.5) {
			// Its light is full of its eyes, all on the Lead Rat.
			vec2 l = vec2(0.0);
			vec2 mid = origin;
			vec2 way = dir;
			float ea = 2.2;
			float eb = 1.1;
			if (kind == CONE) {
				float step_a = TAU / float(count);
				float ang = atan(q.y, q.x);
				float which = floor((ang + step_a * 0.5) / step_a);
				float turn = which * step_a;
				way = vec2(dir.x * cos(turn) - dir.y * sin(turn), dir.x * sin(turn) + dir.y * cos(turn));
				float along = dot(p, way);
				float cc = (floor(along / 5.6) + 0.5) * 5.6;
				l = vec2(along - cc, dot(p, vec2(-way.y, way.x)));
				eb = min(1.15, size.y * cc * 0.8);
				mid = origin + way * cc;
			} else if (kind == LANE) {
				float cc = (floor(q.x / 5.4) + 0.5) * 5.4;
				l = vec2(q.x - cc, q.y);
				eb = min(1.15, size.y * 0.72);
				mid = origin + dir * cc;
			} else if (kind == JUDGE) {
				way = vec2(1.0, 0.0);
				float j = floor(w.y / 7.6 + 0.5);
				float cx = (floor((w.x - mod(j, 2.0) * 5.0) / 10.0 + 0.5)) * 10.0 + mod(j, 2.0) * 5.0;
				mid = vec2(cx, j * 7.6);
				l = w - mid;
				ea = 2.7;
				eb = 1.35;
			}
			if (kind == CONE || kind == LANE || kind == JUDGE) {
				l.y = -l.y;
				vec2 to = look - mid;
				vec2 seen = length(to) > 0.01 ? normalize(vec2(dot(to, way), -dot(to, vec2(-way.y, way.x)))) : vec2(0.0);
				int got = an_eye(l, ea, eb, 1.0, 1.0, dot_m, seen);
				if (got == 1 || got == 3) {
					c = got == 1 ? bright.rgb : ink.rgb;
				}
			}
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
