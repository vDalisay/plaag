// Printed area marks: woodcut waves, clouds, bursts, telegraphs, swipes and bite
// marks, laid flat on the street and drawn after the page pass (vfx_areas.gd).
// INSTANCE_CUSTOM: x kind (+ 100: too many of them about, only a thin outline),
// y how far along 0..1, z seed, w radius in metres.
// COLOR: rgb the accent ink, a the half angle of an arc / PI.
// Local +Z is the direction of an arc. Everything is hard-edged, in inks.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Under an Exterminator (he keeps his own place on the page: ink_exterminator*.gdshader).
stencil_mode read, compare_not_equal, 2;

#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 black_ink : source_color = vec4(0.071, 0.055, 0.051, 1.0);
uniform vec4 bone_ink : source_color = vec4(0.93, 0.87, 0.74, 1.0);
// Above this height the street is under something: the mark goes on as hatching.
uniform float roof = 3.6;
// Half the quad over the radius.
const float MARGIN = 1.4;

uniform bool protect = false;
uniform vec4 flight;
uniform int warning_count = 0;
uniform vec3 warning_ground[8];
varying vec2 street;
varying flat float kind;
varying flat float along;
varying flat float seed;
varying flat float friendly;
varying flat float radius;
varying flat vec3 accent;
varying flat float half_arc;
varying flat float thin;
// The Whip's strip (kind 27): its width over the radius, and +1 or -1 by its side.
varying flat vec2 strip;

void vertex() {
	street = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	thin = step(99.5, INSTANCE_CUSTOM.x);
	kind = INSTANCE_CUSTOM.x - 100.0 * thin;
	along = INSTANCE_CUSTOM.y;
	// Friendly prints carry the same 0..1 seed, shifted by two. Classification
	// stays independent of the selected enemy ink and accessibility palette.
	friendly = step(1.5, INSTANCE_CUSTOM.z);
	seed = INSTANCE_CUSTOM.z - 2.0 * friendly;
	radius = max(INSTANCE_CUSTOM.w, 0.05);
	accent = ink_srgb_to_linear(COLOR.rgb);
	half_arc = COLOR.a * PI;
	strip = vec2(length(MODEL_MATRIX[2].xyz) / max(length(MODEL_MATRIX[0].xyz), 1e-4), MODEL_MATRIX[2].z < 0.0 ? -1.0 : 1.0);
}

// Noise round the circle (no seam).
float around(float a, float k, float s) {
	return ink_noise(vec2(cos(a), sin(a)) * k + vec2(s * 17.3, s * 9.1) + 40.0);
}

// The radius of a circle cut with a knife: `n` strokes, each nearly straight and
// none as long as the next. `wob` is how far a corner may be off.
float cut(float a, float n, float s, float wob) {
	float x = a / TAU * n;
	float i = floor(x);
	// Corner i stands somewhere in the first two thirds of its step.
	if (x < i + 0.66 * ink_hash21(vec2(mod(i, n), s * 53.0 + 7.0))) {
		i -= 1.0;
	}
	float from = i + 0.66 * ink_hash21(vec2(mod(i, n), s * 53.0 + 7.0));
	float to = i + 1.0 + 0.66 * ink_hash21(vec2(mod(i + 1.0, n), s * 53.0 + 7.0));
	float d = (to - from) * TAU / n;
	float g = (x - from) * TAU / n;
	float p = 1.0 + wob * (2.0 * ink_hash21(vec2(mod(i, n), s * 37.0 + 1.0)) - 1.0);
	float q = 1.0 + wob * (2.0 * ink_hash21(vec2(mod(i + 1.0, n), s * 37.0 + 1.0)) - 1.0);
	float mid = 0.5 + 0.5 / cos(d * 0.5);
	return mid * p * q * sin(d) / (q * sin(d - g) + p * sin(g));
}

void lay(inout vec4 page, vec3 ink, float a) {
	a = clamp(a, 0.0, 1.0);
	page.rgb = mix(page.rgb, ink, a);
	page.a = max(page.a, a);
}

// 1 where |d| < w.
float line(float d, float w, float aa) {
	return 1.0 - smoothstep(w - aa, w + aa, abs(d));
}

float inside(float d, float aa) {
	return 1.0 - smoothstep(-aa, aa, d);
}

void wave(inout vec4 page, float r, float a, float aa, float t) {
	r /= cut(a, 15.0, seed + 12.0, 0.035);
	float m = 1.0 / radius;
	float front = mix(0.16, 1.0, 1.0 - (1.0 - t) * (1.0 - t));
	float thick = clamp(0.075 * radius, 0.30, 0.72) * m * mix(1.15, 0.6, t) * mix(1.0, 0.48, thin);
	// The crest: hooked cuts leaning the way round, uneven.
	float turns = floor(clamp(radius * 5.0, 14.0, 60.0));
	float u = a / TAU * turns + seed * 7.0 + around(a, 2.0, seed) * 1.4;
	float tooth = pow(fract(u), 1.7) * (0.55 + 0.45 * around(a, 4.0, seed + 2.0));
	float crest = front + thick * 0.6 * tooth;
	float hollow = front - thick * (0.5 + 0.5 * around(a, 5.0, seed + 5.0));
	float worn = smoothstep(0.55, 1.0, t);
	float breaks = step(worn * 0.95, around(a, 9.0, seed + 1.0) + 0.04);
	float rim = 0.09 * m;
	lay(page, bone_ink.rgb, inside(r - crest - rim, aa) * (1.0 - inside(r - hollow + rim, aa)) * breaks);
	float ink = inside(r - crest, aa) * (1.0 - inside(r - hollow, aa)) * breaks;
	lay(page, black_ink.rgb, ink);
	// A cut along the swell.
	float swell = (r - hollow) / max(crest - hollow, 1e-4);
	lay(page, bone_ink.rgb, step(abs(swell - 0.52 - 0.18 * sin(u * 3.0)), 0.07) * step(0.42, around(a, 14.0, seed + 8.0)) * ink * (1.0 - thin));
	// The red that follows it, in three broken strokes.
	for (int k = 0; k < 3 && thin < 0.5; k++) {
		float back = front - thick * (1.15 + 0.62 * float(k)) - 0.02 * around(a, 6.0, seed + float(k));
		float gone = step(0.36 + 0.16 * float(k) + worn * 0.5, around(a, 5.0 + 2.0 * float(k), seed + 11.0 + float(k)));
		float w = thick * (0.17 - 0.04 * float(k));
		lay(page, accent, line(r - back, w, aa) * gone * step(0.05, back));
	}
}

void cloud(inout vec4 page, vec2 p, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	float open = mix(0.55, 1.0, smoothstep(0.0, 0.16, t));
	// Lobes, as a cloud is cut: arcs meeting in points.
	float lobes = floor(clamp(radius * 3.2, 7.0, 22.0));
	// No lobe as wide or as deep as the next, and the line swells along each.
	float u = (a + 1.1 * (around(a, 1.2, seed + 1.0) - 0.5)) / TAU * lobes + floor(t * 4.0) * 0.21;
	float own = ink_hash21(vec2(mod(floor(u - floor(t * 4.0) * 0.21 + 0.001), lobes), seed * 23.0));
	float bulge = sqrt(max(0.0, 1.0 - pow(abs(fract(u) * 2.0 - 1.0), 2.0)));
	float edge = open * (0.80 + mix(0.07, 0.17, own) * bulge + 0.12 * (around(a, 2.0, seed) - 0.5));
	float worn = max(smoothstep(0.62, 1.0, t), 0.52 * thin);
	float keep = step(worn, around(a, 7.0, seed + 4.0) + 0.02);
	float line_w = clamp(0.026 * radius, 0.06, 0.13) * m * (0.45 + 0.75 * bulge) * mix(1.0, 0.6, thin);
	lay(page, bone_ink.rgb, line(r - edge, line_w + 0.07 * m, aa) * keep);
	lay(page, black_ink.rgb, line(r - edge, line_w, aa) * keep);
	// Curls inside: short arcs of red round wandering centres.
	float rows = r * radius / 0.62 + 1.7 * ink_noise(p * radius * 0.45 + seed * 9.0) - t * 1.6;
	float stroke = step(abs(fract(rows) - 0.5), 0.13);
	float gate = step(0.63 + worn * 0.42, ink_noise(vec2(cos(a), sin(a)) * 5.0 + vec2(floor(rows) * 3.1, seed * 5.0)));
	lay(page, accent, stroke * gate * inside(r - edge + 0.18 * m, aa) * (1.0 - thin));
}

// Open rays torn outwards round a small core, and a thin torn rim at the true
// radius. Strokes are cut in metres, so a wide one is no more solid than a small one.
void rupture(inout vec4 page, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	float open = mix(0.50, 1.0, 1.0 - pow(1.0 - t, 3.0));
	float n = thin > 0.5 ? 7.0 : 10.0 + floor(seed * 4.0);
	// Rays stand unevenly; `pull` undoes what the warp does to their width.
	float warp = around(a, 1.3, seed);
	float x = (a + 0.8 * (warp - 0.5)) / TAU * n;
	float pull = clamp(1.0 + 0.8 * (around(a + 0.02, 1.3, seed) - warp) / 0.02, 0.45, 2.0);
	float id = mod(floor(x), n);
	float h = ink_hash21(vec2(id, seed * 29.0));
	float lean = (ink_hash21(vec2(id, seed * 11.0 + 5.0)) - 0.5) * 0.5;
	float far = open * mix(0.52, 0.99, h);
	float near = mix(0.16, 0.86 * far, smoothstep(0.10, 1.0, t));
	float go = clamp((r - near) / max(far - near, 0.02), 0.0, 1.0);
	float off = abs(fract(x) - 0.5 - lean * go) * TAU / n * r / pull;
	float most = mix(0.34, 0.27, clamp((radius - 2.0) / 5.0, 0.0, 1.0)) * mix(0.7, 1.15, h) * mix(1.0, 0.5, thin);
	float w = min(most * m, 0.34 * TAU / n * r) * sqrt(1.0 - go) * smoothstep(-0.02, 0.22, go);
	float on = step(near, r) * step(r, far);
	lay(page, bone_ink.rgb, inside(off - w - 0.065 * m * step(0.001, w), aa) * on);
	lay(page, accent, inside(off - w, aa) * on);
	// The gouge down the middle leaves a ray open.
	lay(page, black_ink.rgb, inside(off - w * 0.34, aa) * on * step(0.25, go) * step(t, 0.75) * (1.0 - thin));
	float front = open * cut(a, 15.0, seed + 2.0, 0.07);
	float gate = step(0.44 + 0.34 * t, around(a, 6.0, seed + 5.0));
	float rim = (0.03 + 0.07 * around(a, 4.0, seed + 7.0)) * m;
	lay(page, bone_ink.rgb, line(r - front, rim + 0.05 * m, aa) * gate);
	lay(page, accent, line(r - front, rim, aa) * gate);
	float core = min(0.30, 0.60 * m) * (1.0 - smoothstep(0.15, 0.55, t)) * mix(1.35, 0.50, smoothstep(0.02, 0.5, abs(fract(x) - 0.5) * 2.0)) * (1.0 - thin);
	lay(page, bone_ink.rgb, inside(r - core - 0.07 * m, aa) * step(0.02 * m, core));
	lay(page, accent, inside(r - core, aa) * step(0.02 * m, core));
}

void crater(inout vec4 page, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	float open = smoothstep(0.0, 0.18, t);
	float worn = smoothstep(0.5, 1.0, t);
	float n = 11.0;
	float u = a / TAU * n + seed * 5.0;
	float h = ink_hash21(vec2(mod(floor(u - floor(seed * 5.0)), n), seed * 31.0));
	float wander = 0.18 * sin(r * (9.0 + 5.0 * h) + h * 20.0) * r;
	float off = abs(fract(u) - 0.5 - wander) * TAU / n * r;
	float far = open * (0.5 + 0.48 * h);
	float w = max(0.0, 0.22 * (1.0 - r / max(far, 0.01)) + 0.02) * m * (1.0 - 0.8 * worn) * min(sqrt(radius), 1.8) * mix(1.0, 0.35, thin);
	float on = inside(r - far, aa) * step(0.10 + 0.34 * smoothstep(0.15, 0.4, t), r);
	lay(page, bone_ink.rgb, inside(off - w - 0.075 * m, aa) * on);
	lay(page, black_ink.rgb, inside(off - w, aa) * on);
	float ring = (0.40 + 0.58 * open) * cut(a, 13.0, seed + 6.0, 0.055);
	float gate = step(0.40 + worn * 0.55 + 0.2 * thin, around(a, 5.0, seed + 3.0));
	float ring_w = (0.02 + 0.17 * around(a, 3.0, seed + 9.0)) * m * mix(1.0, 0.5, thin);
	lay(page, bone_ink.rgb, line(r - ring, ring_w + 0.07 * m, aa) * gate);
	lay(page, accent, line(r - ring, ring_w, aa) * gate);
}

void toll(inout vec4 page, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	for (int k = 0; k < (thin > 0.5 ? 1 : 4); k++) {
		float late = float(k) * 0.14;
		float f = clamp((t - late) / (1.0 - late), 0.0, 1.0);
		float front = mix(0.12, 1.0, 1.0 - (1.0 - f) * (1.0 - f)) * cut(a, 13.0 + 2.0 * float(k), seed + float(k), 0.045);
		float gate = step(0.30 + 0.6 * f * f, around(a, 6.0 + float(k) * 2.0, seed + float(k) * 3.0)) * step(late, t);
		float w = (0.17 - 0.028 * float(k)) * m * (1.2 - 0.7 * f) * clamp(sqrt(radius * 0.22), 0.7, 1.3) * (0.5 + 0.8 * around(a, 4.0, seed + float(k) * 2.0)) * mix(1.0, 0.4, thin);
		lay(page, bone_ink.rgb, line(r - front, w + 0.075 * m, aa) * gate);
		lay(page, k == 1 ? accent : black_ink.rgb, line(r - front, w, aa) * gate);
	}
}

void ticks(inout vec4 page, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	float front = mix(0.3, 0.95, 1.0 - (1.0 - t) * (1.0 - t));
	float n = floor(clamp(radius * 6.0, 9.0, 34.0));
	float u = fract(a / TAU * n + seed);
	float off = abs(u - 0.5) * TAU / n * r;
	float len = 0.20 * (1.0 - t * 0.7);
	float taper = 1.0 - abs(r - front) / max(len, 0.01);
	float w = 0.11 * m * taper * mix(1.0, 0.5, thin);
	float on = step(abs(r - front), len);
	lay(page, bone_ink.rgb, inside(off - w - 0.065 * m, aa) * on);
	lay(page, accent, inside(off - w, aa) * on);
}

void telegraph(inout vec4 page, vec2 p, float r, float a, float aa, float t, vec2 pix) {
	float m = 1.0 / radius;
	float sector = 1.0;
	float side = 1e3;
	if (half_arc > 0.0) {
		float off = abs(atan(p.x, p.y));
		sector = step(off, half_arc);
		side = off < half_arc + 1.2 ? abs(sin(off - half_arc)) * r + 0.06 * m * (ink_noise(p * radius * 1.3 + seed * 9.0) - 0.5) : 1e3;
	}
	bool lasting = t < 0.0;
	// Cut by hand: strokes of uneven length and weight, not a compass line.
	float strokes = floor(clamp(radius * 7.0 + 30.0, 36.0, 96.0));
	float q = r / cut(a, strokes, seed, min(0.06 * m, 0.04));
	float weight = around(a, 3.0, seed + 6.0);
	float edge_w = (lasting ? 0.02 : 0.035) + 0.10 * weight;
	float rim_w = edge_w + 0.035 + 0.06 * around(a, 7.0, seed + 2.0);
	float turn = floor(TIME * 12.0) / 12.0 * 0.35;
	float dash_at = (a + turn + 0.8 * around(a + turn, 2.0, seed)) / TAU * floor(radius * 5.0 + 5.0);
	float dash = lasting ? step(0.36, fract(dash_at)) : 1.0;
	// What is left of the time: red hatching eats the ground out to the edge. A bone
	// stroke beside each red one keeps it readable over ink and over red.
	if (!lasting) {
		float gone = t * cut(a, strokes - 1.0, seed + 4.0, 0.05);
		float fill = inside(r - gone, aa) * inside(q - 1.0, aa) * sector;
		float hatch = fract((pix.x - pix.y + 3.0 * ink_noise(pix * 0.06)) / 11.0);
		lay(page, bone_ink.rgb, step(hatch, 0.46) * fill);
		lay(page, accent, step(hatch, 0.28) * fill);
		lay(page, accent, line(r - gone, (0.03 + 0.07 * around(a, 5.0, seed + 3.0)) * m, aa) * sector);
	}
	float body = inside(q - 1.0, aa);
	lay(page, bone_ink.rgb, max(line(q - 1.0, rim_w * m, aa) * sector, line(side, rim_w * m, aa) * body) * dash);
	lay(page, (kind == 16.0 || (!lasting && t > 0.72)) ? accent : black_ink.rgb,
			max(line(q - 1.0, edge_w * m, aa) * sector, line(side, edge_w * m, aa) * body) * dash);
}

// The Piper's square, a lane with a seed under nought (piper.gd, vfx_areas.gd): a
// stave. Five lines cut straight along it, its edges the outer two; a bar across
// it at both square-cut ends and every measure between; two square notes in each
// measure, ink until they are about to strike, then the enemy's. The time fills it
// as any lane's does.
void stave(inout vec4 page, vec2 p, float aa, float t, vec2 pix) {
	float m = 1.0 / radius;
	float side = half_arc;
	float body = inside(max(abs(p.x) - side, abs(p.y) - 1.0), aa);
	float fill = step(p.y, mix(-1.0, 1.0, t)) * body;
	float hatch = fract((pix.x - pix.y + 3.0 * ink_noise(pix * 0.06)) / 11.0);
	lay(page, bone_ink.rgb, step(hatch, 0.46) * fill);
	lay(page, accent, step(hatch, 0.28) * fill);
	// Lines a quarter of its width apart; bars a measure, about 2.1 m, apart.
	float gap = side * 0.5;
	float near = abs(p.x - gap * clamp(floor(p.x / gap + 0.5), -2.0, 2.0));
	float edge = abs(abs(p.x) - side);
	float bars = max(2.0, floor(radius / 1.05 + 0.5));
	float y = (p.y * 0.5 + 0.5) * bars;
	float bar = abs(fract(y + 0.5) - 0.5) * 2.0 / bars;
	float end = 1.0 - abs(p.y);
	float lengthwise = step(abs(p.y), 1.0 + 0.02 * m);
	float across = step(abs(p.x), side + 0.02 * m);
	float lines = max(line(near, 0.028 * m, aa), line(edge, 0.055 * m, aa)) * lengthwise * step(abs(p.x), side + 0.06 * m);
	float bars_at = max(line(bar, 0.035 * m, aa), line(end, 0.07 * m, aa)) * across * lengthwise;
	// Two notes a measure, each on a line or a space of its own, 0.4 m square.
	float beat = min(floor(y * 2.0), bars * 2.0 - 1.0);
	float pitch = floor(ink_hash21(vec2(beat, seed * 7.0 + radius)) * 7.0) - 3.0;
	vec2 head = vec2(pitch * gap * 0.5, ((beat + 0.5) / (bars * 2.0)) * 2.0 - 1.0);
	vec2 off = abs(p - head) - vec2(0.2 * m);
	float note = inside(max(off.x, off.y), aa);
	float stem_side = pitch > 0.0 ? -1.0 : 1.0;
	float stem = line(p.y - head.y - 0.2 * m, 0.03 * m, aa) * step(0.0, (p.x - head.x) * stem_side) * step((p.x - head.x) * stem_side, min(0.8 * m, 1.6 * gap));
	float strike = step(0.72, t);
	lay(page, bone_ink.rgb, max(max(line(near, 0.06 * m, aa), line(edge, 0.10 * m, aa)) * lengthwise * step(abs(p.x), side + 0.10 * m),
			max(line(bar, 0.065 * m, aa), line(end, 0.11 * m, aa)) * across * lengthwise));
	lay(page, bone_ink.rgb, inside(max(off.x, off.y) - 0.05 * m, aa) * body);
	lay(page, black_ink.rgb, max(lines, bars_at));
	lay(page, black_ink.rgb, stem * body);
	lay(page, strike > 0.5 ? accent : black_ink.rgb, note * body);
}

// The Knight's thrust, a lane with a seed of a half to one (vfx_areas.gd "spear"):
// the run of his blade down the street. Its sides straight, its far end drawn to a
// point as full as the round of the danger, a black fuller down its middle to the
// point and a guard across it at his end. It fills from him as any lane does; at
// the strike its edges and the fuller turn to the enemy's ink.
void spear(inout vec4 page, vec2 p, float aa, float t, vec2 pix) {
	float m = 1.0 / radius;
	float side = half_arc;
	float head = clamp(0.95 * m, 0.18, 0.5);
	float u = clamp((p.y - (1.0 - head)) / head, 0.0, 1.0);
	float half_w = side * pow(max(1.0 - pow(u, 1.7), 0.0), 0.62);
	float d = max(abs(p.x) - half_w, abs(p.y) - 1.0) + 0.10 * m * (ink_noise(p * radius * 0.9 + 3.0) - 0.5);
	float body = inside(d, aa);
	float fill = step(p.y, mix(-1.0, 1.0, t)) * body;
	float hatch = fract((pix.x - pix.y + 3.0 * ink_noise(pix * 0.06)) / 9.0);
	lay(page, bone_ink.rgb, step(hatch, 0.46) * fill);
	lay(page, accent, step(hatch, 0.30) * fill);
	float edge_w = 0.06 + 0.03 * (ink_noise(p * radius * 1.4 + 7.0) - 0.4);
	float struck = step(0.72, t);
	lay(page, bone_ink.rgb, line(d, (edge_w + 0.08) * m, aa));
	lay(page, struck > 0.5 ? accent : black_ink.rgb, line(d, edge_w * m, aa));
	// The fuller: thin, from the guard to short of the point, wavering a little.
	float run = step(-0.86, p.y) * step(p.y, 1.0 - head * 0.25);
	float fuller = abs(p.x - 0.012 * sin(p.y * radius * 1.7));
	lay(page, bone_ink.rgb, line(fuller, 0.075 * m, aa) * run * body);
	lay(page, struck > 0.5 ? accent : black_ink.rgb, line(fuller, 0.035 * m, aa) * run * body);
	// The guard, across at his end, a hair over its sides so it reads as a cross.
	float guard = line(p.y + 0.86, 0.05 * m, aa) * step(abs(p.x), side * 1.05);
	lay(page, bone_ink.rgb, line(p.y + 0.86, 0.10 * m, aa) * step(abs(p.x), side * 1.12));
	lay(page, black_ink.rgb, guard);
}

// A lane: `half_arc` is its half width over its half length.
void lane(inout vec4 page, vec2 p, float aa, float t, vec2 pix) {
	if (seed < 0.0) {
		stave(page, p, aa, t, pix);
		return;
	}
	if (seed > 0.5 && seed < 1.0) {
		spear(page, p, aa, t, pix);
		return;
	}
	float m = 1.0 / radius;
	float side = half_arc;
	float slope = 0.0;
	// The Executioner's run (a seed over one, vfx_areas.gd): thorns along both
	// sides, each leaning the way he will come, no two alike.
	if (seed > 1.0) {
		float n = max(4.0, floor(radius / 0.62));
		float y = (p.y * 0.5 + 0.5) * n;
		float h = ink_hash21(vec2(floor(y) + 17.0 * step(0.0, p.x), 3.7));
		float u = fract(y);
		float tall = mix(0.30, 0.70, h) * m;
		side += tall * (u < 0.76 ? u / 0.76 : (1.0 - u) / 0.24);
		slope = tall * n * 0.5 * (u < 0.76 ? 1.0 / 0.76 : -1.0 / 0.24);
	}
	vec2 q = vec2((abs(p.x) - side) / sqrt(1.0 + slope * slope), abs(p.y) - 1.0);
	float d = max(q.x, q.y) + 0.16 * m * (ink_noise(p * radius * 0.8 + seed * 5.0) - 0.5);
	float edge_w = 0.07 + 0.04 * (ink_noise(p * radius * 1.4 + seed * 9.0) - 0.4);
	float fill = step(p.y, mix(-1.0, 1.0, t)) * inside(d, aa);
	float hatch = fract((pix.x - pix.y + 3.0 * ink_noise(pix * 0.06)) / 11.0);
	lay(page, bone_ink.rgb, step(hatch, 0.46) * fill);
	lay(page, accent, step(hatch, 0.28) * fill);
	lay(page, bone_ink.rgb, line(d, (edge_w + 0.08) * m, aa));
	lay(page, t > 0.72 ? accent : black_ink.rgb, line(d, edge_w * m, aa));
}

void surge(inout vec4 page, float r, float a, float aa) {
	float m = 1.0 / radius;
	float turn = floor(TIME * 12.0) / 12.0 * 0.5;
	float n = floor(radius * 3.2);
	float x = (a + turn + 0.8 * around(a + turn, 1.5, 0.3)) / TAU * n;
	float h = ink_hash21(vec2(mod(floor(x), n), 3.7));
	float off = fract(x) - 0.5;
	float long = mix(0.24, 0.44, h);
	float w = mix(0.07, 0.13, h) * m * clamp(1.0 - abs(off) / long, 0.0, 1.0);
	float on = step(abs(off), long);
	// Each stroke is straight and set a little askew.
	float at = 0.985 + off * (h - 0.5) * 0.14 - off * off * 0.5 / radius;
	lay(page, bone_ink.rgb, line(r - at, w + 0.055 * m, aa) * on);
	lay(page, accent, line(r - at, w, aa) * on);
}

void seep(inout vec4 page, vec2 p, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	float open = smoothstep(0.0, 0.12, t) * (1.0 - 0.35 * smoothstep(0.7, 1.0, t));
	float edge = open * (0.66 + 0.34 * around(a, 2.6, seed) + 0.10 * (around(a, 9.0, seed + 3.0) - 0.5));
	lay(page, bone_ink.rgb, line(r - edge, 0.115 * m, aa));
	lay(page, black_ink.rgb, line(r - edge, 0.06 * m, aa));
	float bubbles = ink_noise(p * radius * 3.4 + seed * 13.0 + floor(TIME * 6.0) * 0.37);
	lay(page, accent, step(0.73, bubbles) * inside(r - edge + 0.14 * m, aa) * (1.0 - thin));
}

// One claw's cut, `u` along it and `d` across: in as a hair, deepest late, hooked
// inward and gone. A gouge in black, its lips torn up in bone, red where it landed.
void claw(inout vec4 page, float u, float d, float aa, float thick, float head, float tail, float fresh, vec3 ink, float s) {
	if (u < tail || u > head) {
		return;
	}
	float body = clamp((u - tail) / max(head - tail, 1e-3), 0.0, 1.0);
	float taper = 1.50 * pow(body, 1.25) * pow(1.0 - body, 0.30);
	float flake = ink_noise(vec2(u * 26.0, s * 31.0));
	float torn = d > 0.0 ? 0.75 + 0.95 * step(0.50, flake) * flake : 0.80 + 0.35 * step(0.66, flake);
	float w = thick * taper;
	float rim = min(0.06 / radius, thick) * smoothstep(0.0, 0.3, taper);
	lay(page, black_ink.rgb, inside(abs(d) - w * torn - rim, aa));
	lay(page, bone_ink.rgb, inside(abs(d) - w * torn, aa));
	float core = abs(d + 0.14 * w) - w * 0.64;
	lay(page, black_ink.rgb, inside(core, aa));
	lay(page, ink, inside(core, aa) * fresh * step(abs(u - 0.52), 0.20));
	// A splinter torn loose beside it.
	lay(page, black_ink.rgb, inside(abs(d - thick * 2.1) - thick * 0.30 * taper, aa) * step(0.62, ink_noise(vec2(u * 9.0, s * 7.0 + 3.0))) * step(0.2, body));
}

// Four claws of one paw raked aslant across the front, side by side and not round
// a centre, the middle two longest; all gone in a third of a second.
void swipe(inout vec4 page, vec2 p, float r, float aa, float t) {
	vec2 q = vec2(p.x * (seed > 0.5 ? 1.0 : -1.0), p.y);
	q = mat2(vec2(0.92, 0.39), vec2(-0.39, 0.92)) * q;
	float thick = clamp(0.12 / radius + 0.022, 0.030, 0.10);
	const float BOW = 1.30;
	for (int k = 0; k < 4; k++) {
		float n = float(k);
		float own = ink_hash21(vec2(n, seed * 9.0));
		float f = clamp((t - own * 0.10) / 0.88, 0.0, 1.0);
		bool inner = k == 1 || k == 2;
		float reach = half_arc * (inner ? 0.50 : 0.36) * (0.92 + 0.16 * ink_hash21(vec2(seed * 5.0, n)));
		vec2 c = q - vec2(0.0, 0.84 - 0.215 * n - 0.03 * own - BOW);
		float a = atan(c.x, c.y) + 0.10 * (n - 1.5);
		float u = (a + reach) / (2.0 * reach);
		float hook = clamp((u - 0.62) / 0.38, 0.0, 1.0);
		float d = length(c) - BOW + 0.22 * hook * hook;
		claw(page, u, d, aa, thick * (inner ? 1.0 : 0.72), min(1.0, 0.30 + f * 1.9), max(0.0, f * 2.0 - 1.02),
				step(0.30, t) * float(inner), accent, seed + n * 0.37);
	}
}

// Endless: the Lead Rat's Whip (the Swipe, kind 27): one long thin claw stroke lashed
// out along the struck strip (vfx_recipes.gd "swipe"; area_sheet.cpp lays the print
// with p.x along the strip, the rat at p.x = -0.893, and p.y = 0..1 across it, `strip`
// giving its width over the radius and its side). Three drawings: in from the near
// flank as a hair; the whole length, deepest late; then only the far tip, the root
// gone. Left and right are mirrors. Black on bone, the rat's side: the black stroke in
// a torn bone lip, a hair along each edge of the strip so a miss still shows how far it
// reached, and our red only as one fleck at the tip.
void lash(inout vec4 page, vec2 p, float aa, float t) {
	float len_m = radius / 0.56;
	float wide_m = max(strip.x * radius, 0.3);
	float s = (p.x / 0.893 + 1.0) * 0.5;
	// Up the page on either side, so the left lash is the right one in a mirror.
	float v = (p.y - 0.5) * 2.0 * -strip.y;
	float px_m = 2.0 * aa / (1.0 / radius + 1.0 / wide_m);
	float head = min(1.0, 0.12 + t * 2.4);
	float tail = 0.04 + clamp((t - 0.5) * 1.6, 0.0, 0.78);
	float gone = 1.0 - smoothstep(0.86, 1.0, t);
	if (s < tail - 0.02 || s > head + 0.12 || gone <= 0.0) {
		return;
	}
	// The stroke: from under the rat's line at his flank, bowed up, out to the tip.
	float vc = mix(-0.42, 0.30, s) + 0.34 * sin(PI * s) * (1.0 - 0.3 * s) + 0.03 * sin(s * 17.0 + seed * 6.0);
	float slope = (0.72 + 0.34 * PI * cos(PI * s)) * 0.5 * wide_m / len_m;
	float d = (v - vc) * 0.5 * wide_m / sqrt(1.0 + slope * slope);
	float body = clamp((s - tail) / max(head - tail, 1e-3), 0.0, 1.0);
	float taper = pow(body, 0.7) * pow(1.0 - body, 0.35) / 0.513;
	float most = clamp(0.08 + 0.04 * wide_m, 0.10, 0.20);
	float thick = most * taper * gone;
	float flake = ink_noise(vec2(s * len_m * 5.0, seed * 31.0));
	float lip = min(max(0.045, px_m * 1.6), 0.09) * smoothstep(0.0, 0.25, taper) * (d > 0.0 ? 0.8 + 0.9 * step(0.55, flake) * flake : 0.9);
	float inside_s = step(tail, s) * step(s, head);
	float aam = px_m * 0.75;
	lay(page, bone_ink.rgb, inside(abs(d) - thick - lip, aam) * inside_s);
	lay(page, black_ink.rgb, inside(abs(d) - thick, aam) * inside_s);
	// A splinter of bone torn up in the black, deepest along the late part.
	float cut = abs(d - thick * 0.25) - thick * 0.16 * step(0.45, body) * step(body, 0.92);
	lay(page, bone_ink.rgb, inside(cut, aam) * inside_s * step(0.5, taper * gone));
	// The strip's two edges, a broken hair each, a beat behind the stroke.
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? 1.0 : -1.0;
		float e = (v - side * (0.86 - 0.05 * sin(s * 9.0 + side))) * 0.5 * wide_m;
		float from = tail + 0.10 + 0.05 * side;
		float to = head - 0.16 - 0.04 * side;
		float on = step(from, s) * step(s, to) * step(0.35, ink_noise(vec2(s * len_m * 2.2, seed * 11.0 + side * 5.0)));
		float hair = max(px_m * 0.9, 0.022) * gone;
		lay(page, bone_ink.rgb, inside(abs(e) - hair - max(px_m, 0.02), aam) * on);
		lay(page, black_ink.rgb, inside(abs(e) - hair, aam) * on);
	}
	// One fleck of red where the tip cracked, and two black ones thrown past it.
	float tip_v = mix(-0.42, 0.30, 1.0) + 0.03 * sin(17.0 + seed * 6.0);
	vec2 at = vec2((s - 1.0) * len_m, (v - tip_v) * 0.5 * wide_m);
	float fresh = step(0.40, t) * step(t, 0.86);
	lay(page, black_ink.rgb, inside(length(at - vec2(0.10, 0.03)) - 0.07 * fresh, aam) * fresh);
	lay(page, accent, inside(length(at - vec2(0.10, 0.03)) - 0.045 * fresh, aam) * fresh);
	lay(page, black_ink.rgb, inside(length((at - vec2(0.26, 0.10)) * vec2(0.6, 1.4)) - 0.035, aam) * fresh);
	lay(page, black_ink.rgb, inside(length((at - vec2(0.20, -0.09)) * vec2(0.7, 1.3)) - 0.028, aam) * fresh);
}

// Endless: the Executioner's axe swung round through its arc after his dash
// (barrage.gd). One long crescent cut at four fifths of the reach, in as a hair at his
// right where the swing starts and deepest past the middle; inside it a shorter one
// where the haft dragged, a beat late. The first drawing is cut oversized; then the
// cuts close from where they began. Red in the throat where it landed.
void cleave(inout vec4 page, vec2 p, float aa, float t) {
	vec2 q = p / (t < 0.25 ? 1.10 : 1.0);
	float r = length(q);
	float ang = atan(q.x, q.y);
	float thick = clamp(0.16 / radius + 0.03, 0.035, 0.09);
	for (int k = 0; k < 2; k++) {
		float n = float(k);
		bool edge = k == 0;
		float f = clamp((t - 0.09 * n) / 0.85, 0.0, 1.0);
		float reach = half_arc * (edge ? 0.94 : 0.62);
		float u = (ang + reach) / (2.0 * reach);
		float d = r - (edge ? 0.80 : 0.57) - 0.035 * sin(u * 5.0 + seed * 7.0);
		claw(page, u, d, aa, thick * (edge ? 1.0 : 0.55), min(1.0, 0.25 + f * 2.2), max(0.0, f * 2.0 - 1.0),
				step(0.25, t) * float(edge), accent, seed + n * 0.37);
	}
}

// Two rows of teeth closing on a body.
void bitten(inout vec4 page, vec2 p, float aa, float t) {
	float shut = smoothstep(0.0, 0.30, t);
	float fade = smoothstep(0.55, 1.0, t);
	float gap = mix(0.60, 0.04, shut);
	for (int k = 0; k < 2; k++) {
		vec2 q = vec2(p.x, p.y * (k == 0 ? 1.0 : -1.0) - gap - 0.18 * p.x * p.x);
		float u = (q.x * 0.5 + 0.5) * 4.0 + (k == 0 ? 0.0 : 0.5);
		float tri = 1.0 - abs(fract(u) * 2.0 - 1.0);
		float foot = 0.46 * (1.0 - tri);
		float d = max(max(foot - q.y, q.y - 0.52 + 0.4 * fade), abs(q.x) - 0.88);
		lay(page, black_ink.rgb, inside(d - 0.12, aa * 1.5) * (1.0 - fade));
		lay(page, bone_ink.rgb, inside(d, aa * 1.5) * (1.0 - fade));
	}
	lay(page, accent, line(p.y + 0.1 * sin(p.x * 9.0), 0.15 * shut * (1.0 - fade), aa) * step(abs(p.x), 0.95));
}

void star(inout vec4 page, float r, float a, float aa, float t) {
	float n = 8.0;
	float u = fract(a / TAU * n + seed) * 2.0 - 1.0;
	float id = mod(floor(a / TAU * n + seed), n);
	float far = mix(0.5, 1.0, ink_hash21(vec2(id, seed))) * mix(0.55, 1.0, smoothstep(0.0, 0.25, t));
	float near = smoothstep(0.2, 1.0, t) * far;
	float w = 0.16 * (1.0 - r / far) * mix(1.0, 0.4, thin);
	float off = abs(u) * PI / n * r;
	float on = inside(r - far, aa) * (1.0 - inside(r - near, aa));
	lay(page, bone_ink.rgb, inside(off - w - 0.05, aa) * on);
	lay(page, black_ink.rgb, inside(off - w, aa) * on);
}

void crosses(inout vec4 page, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	float front = mix(0.14, 0.96, 1.0 - (1.0 - t) * (1.0 - t));
	float n = floor(clamp(radius * 2.6, 8.0, 26.0));
	float u = fract(a / TAU * n + seed) - 0.5;
	vec2 q = vec2(u * TAU / n * front, r - front) * radius;
	float s = 0.46 * (1.0 - 0.55 * smoothstep(0.6, 1.0, t));
	float d = min(max(abs(q.x) - 0.11, abs(q.y) - s), max(abs(q.x) - s * 0.72, abs(q.y - 0.09) - 0.11));
	lay(page, black_ink.rgb, inside(d - 0.085, aa * radius));
	lay(page, accent, inside(d, aa * radius));
	lay(page, black_ink.rgb, line(r - front + 0.6 * m, 0.05 * m, aa) * step(0.25, around(a, 8.0, seed)));
}

// Blood thrown off a bite: tongues out of the wound, longest the way it is torn,
// each with a blob at its head and a drop flying on before it.
void splash(inout vec4 page, vec2 p, float r, float aa, float t) {
	float ang = atan(p.x, p.y);
	float n = 11.0;
	float u = (ang / TAU + 0.5) * n + seed;
	float id = mod(floor(u), n);
	float h = ink_hash21(vec2(id, seed * 17.0));
	float mid = ((floor(u) + 0.5 - seed) / n - 0.5) * TAU;
	float ahead = 0.34 + 0.66 * pow(0.5 + 0.5 * cos(mid), 1.6);
	float far = mix(0.45, 0.86, h) * ahead * mix(0.45, 1.0, smoothstep(0.0, 0.30, t));
	float near = smoothstep(0.30, 1.0, t) * far;
	float off = abs(fract(u) - 0.5) * TAU / n * r;
	float go = clamp((r - near) / max(far - near, 0.02), 0.0, 1.0);
	float worn = 1.0 - 0.75 * smoothstep(0.45, 1.0, t);
	float d = max(off - (0.035 + 0.055 * go * go) * worn, max(r - far, near - r));
	d = min(d, length(vec2(off, r - far)) - (0.055 + 0.06 * h) * worn);
	float flown = far * mix(1.0, 1.36, smoothstep(0.1, 0.7, t));
	d = min(d, length(vec2(off, r - flown)) - 0.052 * worn * step(0.35, h));
	d = min(d, r - 0.20 * (1.0 - smoothstep(0.2, 0.6, t)));
	lay(page, black_ink.rgb, inside(d - 0.045 / radius, aa));
	lay(page, accent, inside(d, aa));
}

// A stroke of blood from `from` to `to` along `dir`: thin at its root, fat and
// round at the head, bowed. Below 0 inside.
float tear(vec2 p, vec2 dir, float from, float to, float root, float head, float bow) {
	float x = dot(p, dir);
	float s = clamp((x - from) / max(to - from, 1e-3), 0.0, 1.0);
	float y = dot(p, vec2(-dir.y, dir.x)) - bow * s * s;
	return length(vec2(y, max(from - x, x - to))) - mix(root, head, s * s * (1.6 - 0.6 * s));
}

// Two shapes that run together as wet things do.
float meld(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0) / k;
	return min(a, b) - h * h * k * 0.25;
}

// Endless: blood thrown off a bite, five drawings. One mass with five tongues the way
// it was torn and one the other way, teardrops that let a drop go and run dry; a black
// shadow under it and a cut of light.
void spill(inout vec4 page, vec2 p, float r, float a, float aa, float t) {
	int pose = int(min(t * 5.0, 4.0));
	float dry = float[](0.0, 0.0, 0.0, 0.32, 1.0)[pose];
	float pool = float[](0.27, 0.23, 0.20, 0.17, 0.13)[pose];
	float d = r - pool * (0.70 + 0.60 * around(a, 1.5, seed));
	for (int i = 0; i < 6; i++) {
		float n = float(i);
		float h = ink_hash21(vec2(n, seed * 17.0));
		float h2 = ink_hash21(vec2(seed * 31.0, n + 3.0));
		float way = i < 5 ? (n - 2.0) * 0.46 + (h - 0.5) * 0.5 : PI + (h - 0.5) * 1.6;
		float far = (i < 5 ? (0.34 + 0.54 * h2 * h2) * (1.0 - 0.08 * abs(n - 2.0)) + (i == 2 ? 0.22 : 0.0) : 0.32) * (pose == 0 ? 0.6 : 1.0);
		vec2 dir = vec2(sin(way), cos(way));
		float bow = (h2 - 0.5) * 0.22;
		if (dry < 1.0 || i % 2 == 0) {
			d = meld(d, tear(p, dir, mix(0.04, far * 0.72, dry), far, mix(0.016, 0.004, dry), (0.045 + 0.055 * h) * (1.0 - 0.4 * dry), bow), 0.11 * (1.0 - 0.8 * dry));
		}
		if (pose >= 1 && h2 > 0.45 && i < 5) {
			float flown = far * (1.20 + 0.13 * float(pose));
			d = meld(d, tear(p - vec2(-dir.y, dir.x) * bow, dir, flown - 0.17, flown, 0.002, (0.024 + 0.036 * h2) * (pose > 3 ? 0.7 : 1.0), 0.0), 0.03);
		}
	}
	// Which way the edge faces on the page: light from the upper left.
	float lit = dot(normalize(vec2(dFdx(d), dFdy(d)) + vec2(1e-6)), vec2(-0.62, -0.78));
	lay(page, black_ink.rgb, inside(d - mix(0.014, 0.054, smoothstep(-0.1, 0.8, -lit)), aa));
	lay(page, accent, inside(d, aa));
	lay(page, bone_ink.rgb, line(d + 0.040, 0.010, aa * 0.7) * step(0.78, lit) * step(0.55, around(a, 2.2, seed + 4.0)) * step(float(pose), 3.5) * (1.0 - thin));
}
// Endless: two rows of a rat's teeth closing on a body, no two alike.
void gnash(inout vec4 page, vec2 p, float aa, float t) {
	float pose = min(floor(t * 4.0), 3.0);
	float gap = pose < 1.0 ? 0.46 : (pose < 2.0 ? -0.10 : -0.02 + 0.10 * pose);
	float gone = pose < 2.0 ? 0.0 : (pose - 1.0) * 0.18;
	for (int k = 0; k < 2; k++) {
		vec2 q = vec2(p.x, p.y * (k == 0 ? 1.0 : -1.0) - gap - 0.16 * p.x * p.x);
		float d = 1e3;
		for (int i = 0; i < 4; i++) {
			float h = ink_hash21(vec2(float(i) + float(k) * 7.0, seed * 13.0));
			float x = (float(i) - 1.5) * 0.42 + (h - 0.5) * 0.14 + (k == 0 ? 0.0 : 0.16);
			float long = (i == 1 || i == 2 ? 0.62 : 0.40) * (0.75 + 0.45 * h);
			d = min(d, max(tear(q - vec2(x, 0.0), vec2(0.0, 1.0), 0.46 - long, 0.60, 0.012, 0.175 - 0.05 * h, (h - 0.5) * 0.2), q.y - 0.5));
		}
		d += gone;
		// The gum they stand in.
		float jaw = max(abs(q.y - 0.56 - 0.05 * sin(q.x * 9.0 + seed * 20.0)) - 0.12, abs(q.x) - 0.82) + gone;
		lay(page, black_ink.rgb, inside(jaw, aa * 1.5));
		lay(page, black_ink.rgb, inside(d - 0.09, aa * 1.5));
		lay(page, bone_ink.rgb, inside(d, aa * 1.5));
		lay(page, black_ink.rgb, inside(d + 0.02, aa) * step(0.0, fract((q.x + 0.31) / 0.42) - 0.72) * step(0.08, q.y));
	}
	float wet = tear(p, vec2(0.98, 0.2), -0.75 * (1.0 - gone), 0.55, 0.02, 0.15, 0.2);
	lay(page, accent, inside(wet + 0.3 * gone, aa) * step(0.5, pose));
}

// Endless: the Lead Rat bites into a big body. Red thorns torn out round its jaws,
// fat at the root and sharp at the tip, none as long as the next, on a broken ring
// that hugs the mouth. The middle, where its head is, stays open, and so does the
// side its neck is on (local -Z). Four drawings at twelve a second: the strike cut
// oversized, then the thorns tear away from the jaws and let their drops fly.
// `half_arc` carries how hard it bit (0..PI/2): more thorns, fatter.
// A thorn, one stroke down each side: `root` wide where it leaves `from`, to a point
// at `to`, its tip bowed `bow` aside. `back` 0..1 tapers the root too (torn off);
// it has run out at `upto` of its length.
float thorn(vec2 p, vec2 dir, float from, float to, float root, float bow, float back, float upto) {
	float x = dot(p, dir);
	float s = clamp((x - from) / max(to - from, 1e-3), 0.0, 1.0);
	float y = dot(p, vec2(-dir.y, dir.x)) - bow * s * s;
	float w = root * (1.0 - s) * (1.0 + 0.8 * s) * mix(1.0, clamp(s * 4.0, 0.0, 1.0), back) * (1.0 - smoothstep(upto * 0.5, upto, s));
	return max(abs(y) - w, max(from - x, x - to));
}

// Endless: a hound's jaws shut on the street (Cerberus, elites.gd), +Z the way the
// head bit. Two bowed rows of bone fangs in black gums, the canines longest and
// leaning in, no two alike: apart and cut oversized in the first drawing, through
// each other in the second, then torn back off the stones. Red where they met.
void fangs(inout vec4 page, vec2 p, float aa, float t) {
	float pose = min(floor(t * 4.0), 3.0);
	vec2 c = p / (pose < 1.0 ? 1.12 : 1.0);
	float gap = pose < 1.0 ? 0.34 : (pose < 2.0 ? -0.10 : 0.02 + 0.14 * (pose - 2.0));
	float gone = pose < 2.0 ? 0.0 : (pose - 1.0) * 0.05;
	float wet = tear(c, vec2(0.98, 0.2), -0.62, 0.58, 0.02, 0.16, 0.2);
	lay(page, accent, inside(wet + 3.0 * gone, aa) * step(0.5, pose));
	for (int k = 0; k < 2; k++) {
		float up = k == 0 ? 1.0 : -1.0;
		vec2 q = vec2(c.x + (k == 0 ? 0.0 : 0.10), c.y * up - gap - 0.30 * c.x * c.x);
		float gum = max(abs(q.y - 0.56) - 0.08 - 0.05 * ink_noise(vec2(q.x * 7.0, seed * 9.0 + up)), abs(q.x) - 0.80 + 0.05 * up) + gone * 2.0;
		lay(page, black_ink.rgb, inside(gum, aa * 1.5));
		float d = 1e3;
		float gouge = 1e3;
		for (int i = 0; i < 5; i++) {
			float h = ink_hash21(vec2(float(i) + float(k) * 7.0, seed * 13.0));
			float x = (float(i) - 2.0) * 0.33 + (h - 0.5) * 0.08;
			bool canine = i == 0 || i == 4;
			// One fang in a row is snapped short.
			float long = (canine ? 0.60 : 0.30) * (0.80 + 0.35 * h) * (h > 0.86 ? 0.5 : 1.0);
			vec2 dir = normalize(vec2(-x * 0.45, -1.0));
			vec2 at = q - vec2(x, 0.50);
			float w = (canine ? 0.105 : 0.07) * (0.85 + 0.3 * h);
			d = min(d, thorn(at, dir, 0.0, long, w, (h - 0.5) * 0.10, 0.0, 2.0));
			if (canine) {
				gouge = min(gouge, thorn(at, dir, 0.04, long * 0.62, w * 0.30, (h - 0.5) * 0.10, 0.0, 2.0));
			}
		}
		d += gone;
		lay(page, black_ink.rgb, inside(d - 0.04, aa * 1.5));
		lay(page, bone_ink.rgb, inside(d, aa * 1.5));
		lay(page, black_ink.rgb, inside(gouge + gone, aa));
	}
}

// Endless: Embers, the street the Wyrm's gout set alight (bone_wyrm.gd), along
// +Z, `half_arc` its half width over its half length. A black scorch, ragged,
// ash flecked in it; tongues of fire lick out of it to either side and back from
// the way the fire went, red round a bone heart and rimmed black, boiling six
// times a second. Late they sink to sparks; the scorch stays to the end.
void embers(inout vec4 page, vec2 p, float aa, float t) {
	float m = 1.0 / radius;
	float w = half_arc;
	// The scorch: charred patches, not a lane. Ragged, broken through, their
	// edges bitten; ash flecked in them.
	float wide = w * 0.50 * (0.55 + 0.9 * ink_noise(vec2(p.y * radius * 0.7, seed * 7.0)));
	float bite = 0.25 * w * (ink_noise(vec2(p.y * radius * 3.1, p.x * radius * 2.3 + seed * 5.0)) - 0.5);
	float ends = abs(p.y) - 1.0 + 0.6 * m * ink_noise(vec2(p.x * radius * 1.7, seed * 3.0));
	float holes = ink_noise(p * radius * 0.9 + seed * 13.0);
	float scorch = max(max(abs(p.x - 0.12 * w * sin(p.y * radius * 0.8 + seed * 9.0)) - wide - bite, ends), (holes - 0.58) * 2.0 * w);
	lay(page, black_ink.rgb, inside(scorch, aa * 1.5));
	vec2 cell = floor(p * radius * 2.2);
	vec2 off = fract(p * radius * 2.2) - 0.5;
	float hf = ink_hash21(cell + seed * 5.0);
	lay(page, bone_ink.rgb, inside(length(off - vec2(hf - 0.5, fract(hf * 7.0) - 0.5) * 0.6) - 0.10, aa * radius * 2.2) * step(0.70, hf) * inside(scorch + 0.1 * w, aa));
	// Tongues: two to the metre, licking out to either side and back from the
	// way the fire went, as long as one another never; they boil six times a
	// second and sink as the fire dies.
	float boil = floor(TIME * 6.0);
	float n = max(4.0, floor(radius * 2.0 / 0.5));
	float here = floor((p.y + 1.0) * 0.5 * n);
	float burning = 1.0 - smoothstep(0.50, 0.90, t);
	for (int j = -2; j <= 3; j++) {
		float i = here + float(j);
		if (i < 0.0 || i >= n) {
			continue;
		}
		float h = ink_hash21(vec2(i, seed * 11.0 + boil));
		float h2 = ink_hash21(vec2(seed * 3.0 + boil, i * 1.7));
		float side = mod(i, 2.0) < 1.0 ? -1.0 : 1.0;
		vec2 root = vec2(side * (0.1 + 0.5 * h) * w * 0.8, ((i + 0.5) / n) * 2.0 - 1.0);
		vec2 dir = normalize(vec2(side * (0.35 + 0.6 * h), -0.8));
		vec2 q = p - root;
		if (burning > 0.0) {
			float long = (0.55 + 0.85 * h2) * m * burning;
			float bow = (h - 0.5) * long * 0.5;
			float fat = (0.10 + 0.05 * h) * m * burning;
			float tongue = thorn(q, dir, 0.0, long, fat, bow, 0.0, 2.0);
			lay(page, black_ink.rgb, inside(tongue - 0.06 * m, aa));
			lay(page, accent, inside(tongue, aa));
			lay(page, bone_ink.rgb, inside(thorn(q, dir, 0.02 * m, long * 0.5, fat * 0.42, bow * 0.5, 0.0, 2.0), aa));
		}
		// Sparks off it, more as the fire sinks.
		if (h2 > 1.0 - 0.6 * smoothstep(0.25, 0.8, t)) {
			vec2 at = root + dir * (0.4 + 0.9 * fract(h * 13.0)) * m + vec2(0.0, (h2 - 0.5) * 0.3 * m);
			float spark = length(p - at) - 0.07 * m;
			lay(page, black_ink.rgb, inside(spark - 0.04 * m, aa));
			lay(page, accent, inside(spark, aa));
		}
	}
}

// Endless: the furrow the Executioner's dragged axe tears down the street as he
// dashes (charge_lane.gd), along `dir`; `half_arc` its half width over its half
// length. One piece a stride, so the pieces' ragged ends run into one broken gouge.
// Its lips are cut where the cobbles heaved, broken, oftener on the lit side;
// the cobbles it threw lie beside it, and at the last it crumbles away.
float furrow_wide(float y, float w) {
	return w * 0.40 * (0.50 + 0.85 * ink_noise(vec2(y * 0.9, seed * 7.0)));
}

float furrow_mid(float y, float w) {
	return 0.12 * w * sin(y * 0.7 + seed * 9.0);
}

void furrow(inout vec4 page, vec2 p, float aa, float t) {
	float m = 1.0 / radius;
	float w = half_arc;
	float y = p.y * radius;
	float gone = smoothstep(0.62, 1.0, t);
	float bite = 0.24 * w * (ink_noise(vec2(y * 3.7, p.x * radius * 2.9 + seed * 5.0)) - 0.5);
	float ends = abs(p.y) - 1.0 + 0.55 * m * ink_noise(vec2(p.x * radius * 2.1, seed * 3.0));
	float holes = ink_noise(p * radius * 1.3 + seed * 13.0);
	float gouge = max(max(abs(p.x - furrow_mid(y, w)) - furrow_wide(y, w) - bite, ends), (holes - 0.80 + 0.62 * gone) * 2.0 * w);
	lay(page, black_ink.rgb, inside(gouge, aa * 1.5));
	// Five to the metre along it: a lip cut in the gouge's edge, a cobble thrown.
	float n = max(4.0, floor(radius * 2.0 * 2.5));
	float here = floor((p.y + 1.0) * 0.5 * n);
	for (int j = -1; j <= 1; j++) {
		float i = here + float(j);
		if (i < 0.0 || i >= n) {
			continue;
		}
		float h = ink_hash21(vec2(i, seed * 11.0));
		float h2 = ink_hash21(vec2(seed * 3.0, i * 1.7));
		float h3 = ink_hash21(vec2(i * 2.3 + seed, 5.0));
		float yc = ((i + 0.5) / n) * 2.0 - 1.0;
		float wy = furrow_wide(yc * radius, w);
		float xm = furrow_mid(yc * radius, w);
		if (h > 0.18) {
			float side = h2 < 0.68 ? -1.0 : 1.0;
			float long = (0.35 + 0.75 * h3) * m * (side < 0.0 ? 1.0 : 0.6);
			float fat = (0.07 + 0.06 * h) * m;
			vec2 root = vec2(xm + side * (wy - fat * 0.9), yc - long * 0.5);
			vec2 dir = normalize(vec2(-side * 0.05 * (h - 0.3), 1.0));
			float lip = thorn(p - root, dir, 0.0, long, fat, side * (h2 - 0.5) * long * 0.25, 1.0, 2.0);
			lay(page, bone_ink.rgb, inside(max(lip, (holes - 0.80 + 0.62 * gone) * 2.0 * w), aa));
		}
		if (h3 > 0.52 && fract(h3 * 31.0) > gone) {
			// A lump of street, none the size of the next, lit on the furrow's lit side.
			float side = fract(h * 17.0) < 0.5 ? -1.0 : 1.0;
			float big = (0.06 + 0.13 * fract(h2 * 23.0)) * m;
			vec2 at = vec2(xm + side * (wy + big + (0.1 + 0.9 * fract(h * 7.0)) * 0.30 * w), yc + (h2 - 0.5) * 1.6 / n);
			float turn = h * 6.28;
			mat2 r = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
			vec2 e = vec2(big, big * (0.55 + 0.45 * h3));
			vec2 q = r * (p - at);
			vec2 ql = r * (p - at - vec2(0.45 * big, 0.0));
			float lump = 0.40 * big * (ink_noise(q * radius * 6.0 + i * 3.1) - 0.5);
			float cob = (length(q / e) - 1.0) * e.y + lump;
			float lit = (length(ql / e) - 1.0) * e.y + lump;
			lay(page, black_ink.rgb, inside(cob, aa));
			lay(page, bone_ink.rgb, inside(max(cob + 0.03 * m, -lit), aa));
		}
	}
}

void maul(inout vec4 page, vec2 p, float a, float aa, float t) {
	float hard = clamp(half_arc / (PI * 0.5), 0.0, 1.0);
	int pose = int(clamp(floor(t * 4.5 + 0.25) - 1.0, 0.0, 3.0));
	float big = pose == 0 ? 1.15 : 1.0;
	vec2 q = p / big;
	float rq = length(q);
	float near = float[](0.42, 0.48, 0.62, 0.80)[pose];
	float spread = float[](1.0, 1.0, 1.05, 1.10)[pose];
	float thick = float[](1.0, 0.88, 0.66, 0.44)[pose] * (1.0 + 0.15 * hard);
	float torn = float[](0.0, 0.3, 1.0, 1.0)[pose];
	int n = 10 + int(floor(3.0 * hard + 0.5));
	// Half the gap left round the neck (rad).
	float open = 0.80;
	float d = 1e3;
	float gouge = 1e3;
	for (int i = 0; i < 13; i++) {
		if (i >= n) {
			break;
		}
		float k = float(i);
		float h = ink_hash21(vec2(k, seed * 19.0 + 3.0));
		float h2 = ink_hash21(vec2(seed * 41.0, k + 7.0));
		// At the last only every other thorn is left, as slivers.
		if (pose == 3 && h2 < 0.45) {
			continue;
		}
		float way = mix(-PI + open, PI - open, (k + 0.5 + (h - 0.5) * 0.7) / float(n));
		vec2 dir = vec2(sin(way), cos(way));
		vec2 side = vec2(-dir.y, dir.x);
		// Every third is a long fat one; the rest are shorter and slight.
		bool great = i % 3 == 1;
		float far = max(spread * mix(0.60, 1.0, h * h) * (great ? 1.0 : 0.80), near + 0.22);
		float root = (0.036 + 0.020 * h2) * (great ? 1.55 : 1.0) * thick;
		float bow = (h2 - 0.5) * 0.18;
		d = min(d, thorn(q, dir, near, far, root, bow, torn, 2.0));
		// A gouge down the long ones, dying out halfway.
		if (great && pose >= 1 && pose <= 2) {
			gouge = min(gouge, max(thorn(q, dir, near, far, root * 0.36, bow, 0.0, 0.55), near + 0.05 - dot(q, dir)));
		}
		// Drops let go off the tips, their tails behind them.
		if (pose >= 1 && h2 > 0.40) {
			float flown = min(far * (1.10 + 0.12 * float(pose)), 1.30 / big);
			float drop = (0.030 + 0.020 * h2) * (pose == 3 ? 0.7 : 1.0);
			vec2 off = q - side * bow;
			d = min(d, min(length(off - dir * flown) - drop, thorn(off, -dir, -flown, 0.13 - flown, drop * 0.95, 0.0, 0.0, 2.0)));
		}
	}
	// The broken ring round the mouth, in the first two drawings; each piece tapers.
	if (pose <= 1) {
		float front = clamp((PI - open - abs(atan(q.x, q.y))) * 3.0, 0.0, 1.0);
		float keep = clamp((around(a, 4.0, seed + 9.0) - 0.38 - 0.2 * float(pose)) * 6.0, 0.0, 1.0);
		float wide = (0.016 + 0.026 * around(a, 3.0, seed + 2.0)) * thick * front * keep;
		if (wide > 0.002) {
			d = meld(d, abs(rq - near + 0.02) - wide, 0.02);
		}
	}
	// Which way the edge faces on the page: light from the upper left.
	float lit = dot(normalize(vec2(dFdx(d), dFdy(d)) + vec2(1e-6)), vec2(-0.62, -0.78));
	lay(page, black_ink.rgb, inside(d - mix(0.008, 0.024, smoothstep(-0.1, 0.8, -lit)), aa));
	lay(page, accent, inside(d, aa));
	lay(page, black_ink.rgb, inside(gouge, aa) * inside(d + 0.006, aa) * (1.0 - thin));
}

// Five broken seams, each changing course twice. The raised lip takes the
// light from one side. The stone and red smear can sit in the middle.
void fissure(inout vec4 page, float r, float a, float aa, float t) {
	// One angular sector per split. Work in a flat local frame so each leg
	// stays straight, with a change of direction and a fork where the slab broke.
	float sector = a * 5.0 / TAU + seed;
	float h = ink_hash21(vec2(mod(floor(sector), 5.0), seed * 23.0));
	float angle = (fract(sector) - 0.5) * TAU / 5.0;
	vec2 q = r * vec2(cos(angle), sin(angle));
	float x = q.x;
	float hand = h > 0.5 ? 1.0 : -1.0;
	float reach = 0.74 + 0.34 * h;
	float tip = reach * smoothstep(0.0, 0.04, t);
	float y = hand * (0.24*x - 0.80*max(0.0,x-0.31) + 1.28*max(0.0,x-0.49) - 1.06*max(0.0,x-0.70));
	float width = mix(0.032, 0.006, clamp(x/reach, 0.0, 1.0));
	float ends = max(0.08 - x, x - tip);
	float split = max(abs(q.y - y) - width, ends);
	float edge = max(abs(q.y-y+0.009) - width, ends);
	float twig = hand * (0.074 + 0.56 * (x-0.31));
	float fork = max(abs(q.y - twig) - 0.013, max(0.31-x, x-min(tip,0.54+0.09*h)));
	float wear = smoothstep(0.78,1.0,t)*0.036;
	lay(page, accent, inside(edge+wear, aa));
	lay(page, black_ink.rgb, inside(min(split,fork)+wear, aa));
}

// The fence of a quest yard, one stake at a time, so no line closes round it. What
// is done of it is printed in the accent, clockwise from the far side; a lost yard
// (t < 0) is trampled. `half_arc` picks the stakes: palings, teeth, flames, rope.
void yard(inout vec4 page, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	int style = int(half_arc / PI * 8.0 + 0.5);
	float step_ = style == 0 ? 1.45 : style == 1 ? 1.60 : style == 2 ? 1.75 : 1.30;
	float n = floor(radius * TAU / step_);
	// Clockwise on the page from straight up it.
	float way = fract((a - PI * 0.5) / TAU);
	float x = way * n;
	float id = floor(x);
	float h = ink_hash21(vec2(id, 5.0 + float(style)));
	float g = ink_hash21(vec2(id, 11.0));
	float done = step((id + 0.5) / n, t);
	if (t < 0.0 ? h < 0.48 : g < 0.07) {
		return;
	}
	// Metres along the fence and outwards from it.
	float u = (fract(x) - 0.5) * TAU / n * r * radius;
	float v = (r - 1.0) * radius + 0.16 * (h - 0.5);
	float lean = (t < 0.0 ? 1.5 : 0.30) * (g - 0.5);
	float d = 1e3;
	float core = 1e3;
	if (style == 0) {
		float y = v + 0.62;
		float long = 1.05 + 0.35 * h;
		d = max(max(abs(u - lean * y) - 0.19 * (1.0 - 0.15 * y), y - long - 0.7 * (0.19 - abs(u - lean * y))), -y);
		core = max(max(abs(u - lean * y + 0.02) - 0.055, y - long + 0.28), 0.22 - y);
		// The rail, off at one end.
		d = min(d, max(abs(v + 0.18 + 0.24 * (h - 0.5) * u) - 0.062, abs(u) - (t < 0.0 ? 0.3 : 0.78)));
	} else if (style == 1) {
		// Two teeth, pointing in.
		float s = u < 0.0 ? -1.0 : 1.0;
		float y = 0.48 - v;
		float long = (s < 0.0 ? 1.15 : 0.85) + 0.3 * h;
		float w = 0.30 * sqrt(clamp(1.0 - y / long, 0.0, 1.0));
		float off = u - s * 0.33 - lean * 0.5 * y * y;
		d = max(abs(off) - w, max(-y, y - long));
		core = max(abs(off + 0.05) - w * 0.30, max(0.16 - y, y - long * 0.72));
	} else if (style == 2) {
		// A tongue: two bows meeting in a hooked tip.
		float beat = t < 0.0 ? 0.0 : floor(TIME * 6.0 + h * 8.0);
		float long = 1.40 + 0.6 * ink_hash21(vec2(id, mod(beat, 4.0)));
		float y = clamp((v + 0.50) / long, 0.0, 1.0);
		float bend = 0.34 * sin(y * 4.4 + h * 3.0) * y;
		float w = 0.40 * sqrt(y) * (1.0 - y) * 1.9 + 0.10 * (1.0 - y);
		d = max(abs(u - bend) - w, max(-(v + 0.50), v + 0.50 - long));
		core = max(abs(u - bend * 0.8) - w * 0.20, max(0.22 - v - 0.50, v + 0.50 - long * 0.62));
	} else {
		// A strand of rope, laid aslant.
		float c = u * 0.80 + v * 0.60;
		float e = v * 0.80 - u * 0.60 + lean * 0.4 * u;
		float lay_ = 1.0 - c * c / 0.40;
		d = max(abs(e - 0.16 * c) - 0.30 * sqrt(max(lay_, 0.0)), abs(c) - 0.63);
		core = max(abs(e - 0.16 * c + 0.07) - 0.075 * lay_, abs(c) - 0.36);
	}
	lay(page, bone_ink.rgb, inside(d - 0.13, aa * radius));
	lay(page, black_ink.rgb, inside(d, aa * radius));
	lay(page, done > 0.5 ? accent : bone_ink.rgb, inside(done > 0.5 ? d + 0.085 : core + 0.02, aa * radius) * (t < 0.0 ? 0.0 : 1.0));
	lay(page, black_ink.rgb, inside(core + 0.02, aa * radius) * done);
}

// A broken stone, `size` across, a few straight cuts round `q`, none square.
float shard(vec2 q, float size, float turn, float h) {
	float d = -1e3;
	float n = h > 0.5 ? 4.0 : 5.0;
	for (int i = 0; i < 5; i++) {
		if (float(i) >= n) {
			break;
		}
		float ang = turn + TAU * (float(i) + 0.36 * (ink_hash21(vec2(float(i), h * 91.0)) - 0.5)) / n;
		float reach = size * mix(0.62, 1.2, ink_hash21(vec2(h * 37.0, float(i))));
		d = max(d, dot(q, vec2(cos(ang), sin(ang))) - reach);
	}
	return d;
}

// A stone lying on the street: black, its upper left face cut out in bone.
void stone(inout vec4 page, vec2 q, float size, float h, float aa) {
	float turn = h * TAU;
	float d = shard(q, size, turn, h);
	float lee = shard(q - vec2(0.62, 0.78) * size * 0.55, size, turn, h);
	lay(page, black_ink.rgb, inside(d, aa));
	lay(page, bone_ink.rgb, inside(max(d + 0.18 * size, -lee), aa));
}

// Endless: where the Executioner's leap came down (executioner.gd "block"; the
// user's ask of 2026-12-14). A pit of PIT of the radius, one black mass with
// three bays bitten out of its knife-cut rim; the far wall, across from the light,
// lit in three slivers, and rubble on its floor. Nine cracks run out of it, fat
// at the rim and gone at the tip, the longest three and a half times the
// shortest, each broken once, every third forked; the stones it threw lie round
// it once they are down. The first drawing is struck oversized and the cracks
// run out over three; at the last it crumbles into holes and shrinks away.
// It lies ten seconds (vfx_recipes.gd _great_crater).
const float PIT = 0.40;

float pit_rim(float a) {
	float rim = PIT * cut(a, 13.0, seed + 3.0, 0.10) * (0.9 + 0.2 * around(a, 2.0, seed + 4.0));
	for (int b = 0; b < 3; b++) {
		float hb = ink_hash21(vec2(float(b), seed * 7.0));
		float at = TAU * (float(b) + hb * 0.8) / 3.0;
		float off = abs(mod(a - at + PI, TAU) - PI);
		rim -= (0.06 + 0.05 * hb) * max(0.0, 1.0 - off / (0.12 + 0.10 * hb));
	}
	return rim;
}

void pit(inout vec4 page, vec2 p, float r, float a, float aa, float t) {
	int pose = int(min(floor(t * 120.0), 3.0));
	float gone = smoothstep(0.66, 1.0, t);
	float big = (pose == 0 ? 1.12 : 1.0) * (1.0 - 0.22 * gone);
	float holes = ink_noise(p * radius * 1.1 + seed * 13.0);
	float eaten = (holes - 1.02 + 0.86 * gone) * 0.5;
	float rim = pit_rim(a) * big;
	float d = r - rim;
	float grow = float[](0.34, 0.64, 0.88, 1.0)[pose];
	float cracks = 1e3;
	for (int c = 0; c < 9; c++) {
		float k = float(c);
		float h = ink_hash21(vec2(k, seed * 23.0));
		float h2 = ink_hash21(vec2(seed * 29.0, k + 5.0));
		float way = TAU * (k + (h - 0.5) * 0.6) / 9.0;
		vec2 dir = vec2(cos(way), sin(way));
		float long = float[](1.55, 0.6, 1.1, 1.95, 0.7, 1.35, 0.55, 1.75, 0.9)[c] * 0.47 * grow * (1.0 - 0.75 * gone);
		float root = (0.026 + 0.016 * h2) * (1.0 - 0.5 * gone) * mix(1.0, 0.5, thin) * big;
		float from = PIT * 0.85 * big;
		// It broke twice on its way out, and every third split at the first.
		float knee = long * (0.30 + 0.16 * h);
		float knee2 = long * (0.62 + 0.14 * h2);
		float leg = max(thorn(p, dir, from, from + knee / 0.4, root, 0.0, 0.0, 2.0), dot(p, dir) - from - knee);
		float turn = (h2 - 0.5) * 1.2;
		vec2 dir2 = vec2(cos(way + turn), sin(way + turn));
		vec2 at = dir * (from + knee);
		leg = min(leg, max(thorn(p - at, dir2, -0.005, (knee2 - knee) / 0.55, root * 0.72, 0.0, 0.0, 2.0), dot(p - at, dir2) - (knee2 - knee)));
		vec2 dir3 = vec2(cos(way - turn * 0.7), sin(way - turn * 0.7));
		vec2 at2 = at + dir2 * (knee2 - knee);
		leg = min(leg, thorn(p - at2, dir3, -0.005, long - knee2, root * 0.42, (h - 0.5) * 0.05, 0.0, 2.0));
		if (c % 3 == 0) {
			vec2 dir4 = vec2(cos(way - turn - 0.5), sin(way - turn - 0.5));
			leg = min(leg, thorn(p - at, dir4, -0.005, (long - knee) * 0.4, root * 0.5, 0.0, 0.0, 2.0));
		}
		cracks = min(cracks, leg);
	}
	lay(page, black_ink.rgb, inside(max(min(d, cracks), eaten), aa));
	if (thin > 0.5) {
		return;
	}
	// The street heaved up round its edge in broken slabs, a face of each lit.
	for (int i = 0; i < 9; i++) {
		float k = float(i);
		float h = ink_hash21(vec2(k + 41.0, seed * 11.0));
		if (h < 0.18 || fract(h * 23.0) < gone) {
			continue;
		}
		float way = TAU * (k + (h - 0.5) * 0.5) / 9.0;
		float size = (0.034 + 0.040 * fract(h * 7.0)) * big;
		vec2 at = vec2(cos(way), sin(way)) * (pit_rim(mod(way + PI, TAU)) * big + size * 0.75);
		stone(page, p - at, size, h, aa);
	}
	// The wall across from the light (it comes from the upper left of the page).
	// Three pieces of it, each scored from the floor by slivers of shadow.
	for (int i = 0; i < 3; i++) {
		float centre = 4.04 + float[](-0.86, 0.02, 0.80)[i];
		float span = float[](0.42, 0.60, 0.32)[i];
		float rel = (mod(a - centre + PI, TAU) - PI) / span;
		float w = float[](0.070, 0.098, 0.052)[i] * max(0.0, 1.0 - rel * rel) * big * (1.0 - 0.6 * gone);
		float outer = rim - 0.018;
		float f = clamp((outer - r) / max(w, 1e-4), 0.0, 1.0);
		float x = rel * span / 0.085 + ink_hash21(vec2(float(i), seed * 3.0)) + 0.35 * f;
		x += 0.3 * sin(x * 1.3 + seed * 5.0);
		float hs = ink_hash21(vec2(floor(x) + float(i) * 17.0, seed * 9.0));
		float shade = step(fract(x), (0.10 + 0.26 * hs) * pow(f, 1.0 + 1.5 * hs) + 0.015) * step(0.2, hs);
		lay(page, bone_ink.rgb, step(abs(rel), 1.0) * step(0.006, w) * inside(r - outer, aa) * (1.0 - inside(r - outer + w, aa)) * (1.0 - shade) * inside(eaten, aa));
	}
	// Rubble on its floor, a face of each catching the light.
	for (int i = 0; i < 3; i++) {
		float h = ink_hash21(vec2(float(i) + 31.0, seed * 3.0));
		vec2 at = vec2(cos(h * TAU), sin(h * TAU)) * (0.08 + 0.16 * fract(h * 7.0)) * big;
		float size = (0.022 + 0.014 * fract(h * 13.0)) * big;
		float d1 = shard(p - at, size, h * TAU, h);
		float d2 = shard(p - at - vec2(0.62, 0.78) * size * 0.6, size, h * TAU, h);
		lay(page, bone_ink.rgb, inside(max(max(d1, -d2), eaten), aa) * step(0.8, 1.0 - gone));
	}
	// The stones it threw, once they have come down.
	if (t > 0.035) {
		for (int s = 0; s < 7; s++) {
			float k = float(s);
			float h = ink_hash21(vec2(k + 11.0, seed * 17.0));
			if (fract(h * 31.0) < gone) {
				continue;
			}
			float way = TAU * (k + 0.5 + (h - 0.5) * 0.7) / 7.0;
			vec2 at = vec2(cos(way), sin(way)) * mix(0.60, 1.18, ink_hash21(vec2(seed * 5.0, k + 2.0)));
			stone(page, p - at, float[](0.075, 0.030, 0.055, 0.022, 0.065, 0.040, 0.026)[s], h, aa);
		}
	}
}

// Endless: the Executioner's sweep bitten into the street (executioner.gd "arc";
// the user's ask of 2026-12-14), +Z the way the blade ran, `half_arc` its half
// width over its half length. A hairline where the edge first touched, skipping
// over the stones, swelling round his arc (it bows away from him, -X) into the
// bite at +0.82 where the axe stuck: blunt, ragged, its far wall lit. Three
// cracks off the bite and the stones it threw ahead; at the last it crumbles.
// It lies six seconds (vfx_recipes.gd _axe_scar).
void gouge(inout vec4 page, vec2 p, float aa, float t) {
	float m = 1.0 / radius;
	float gone = smoothstep(0.6, 1.0, t);
	float y = p.y;
	float u = clamp((y + 1.0) / 1.82, 0.0, 1.0);
	float mid = -0.27 * (1.0 - y * y);
	float swell = 1.0 + 0.55 * exp(-pow((y - 0.66) / 0.13, 2.0));
	float wide = half_arc * (0.06 + 0.94 * pow(u, 1.4)) * swell * (0.78 + 0.44 * ink_noise(vec2(y * radius * 1.7, seed * 7.0))) * (1.0 - 0.45 * gone);
	float jag = 0.08 * (ink_noise(vec2(p.x * radius * 3.0, seed * 3.0)) - 0.5);
	float ends = max(-1.0 - y, y - 0.82 + jag);
	float bite = 0.22 * wide * (ink_noise(vec2(y * radius * 3.1, p.x * radius * 2.7 + seed * 5.0)) - 0.5);
	float holes = ink_noise(p * radius * 1.3 + seed * 13.0);
	float eaten = (holes - 0.84 + 0.66 * gone) * 0.4;
	// Where the edge first ran over the stones it skipped.
	float skip = step(u, 0.3) * step(0.7, ink_noise(vec2(y * radius * 1.1, seed * 11.0)));
	float d = max(max(abs(p.x - mid) - wide - bite, ends), max(eaten, skip - 0.5));
	vec2 end = vec2(-0.27 * (1.0 - 0.82 * 0.82), 0.80);
	float cracks = 1e3;
	for (int c = 0; c < 3; c++) {
		float h = ink_hash21(vec2(float(c) + 3.0, seed * 19.0));
		float way = float[](-0.75, 0.12, 0.9)[c] + (h - 0.5) * 0.4;
		vec2 dir = vec2(sin(way), cos(way));
		float long = float[](0.30, 0.46, 0.22)[c] * (1.0 - 0.7 * gone);
		cracks = min(cracks, thorn(p - end, dir, -0.04, long, half_arc * (0.42 - 0.08 * float(c)), (h - 0.5) * 0.08, 0.0, 2.0));
	}
	cracks = max(cracks, eaten);
	float lit = dot(normalize(vec2(dFdx(d), dFdy(d)) + vec2(1e-6)), vec2(-0.62, -0.78));
	lay(page, black_ink.rgb, inside(min(d, cracks), aa));
	if (thin > 0.5) {
		return;
	}
	// Its far wall takes the light, cut in pieces.
	float band = (0.05 + 0.05 * u) * m * clamp((-lit - 0.2) * 2.5, 0.0, 1.0) * step(0.25, u) * (1.0 - gone);
	float pieces = step(0.32, ink_noise(vec2(y * radius * 1.9, seed * 4.0 + 2.0)));
	float edge = 0.035 * m;
	lay(page, bone_ink.rgb, inside(d + edge, aa) * (1.0 - inside(d + edge + band, aa)) * pieces * step(0.004 * m, band));
	// The stones it threw ahead of the bite, once they are down.
	if (t > 0.06) {
		for (int s = 0; s < 5; s++) {
			float k = float(s);
			float h = ink_hash21(vec2(k + 5.0, seed * 13.0));
			if (fract(h * 29.0) < gone) {
				continue;
			}
			float way = (k - 1.6) * 0.42 + (h - 0.5) * 0.4 - 0.25;
			vec2 at = end + vec2(sin(way), cos(way)) * (0.12 + 0.30 * fract(h * 7.0));
			stone(page, p - at, float[](0.16, 0.09, 0.12, 0.07, 0.10)[s] * m, h, aa);
		}
	}
}

// Endless: Cerberus's fire comes down on its circle (elites.gd; the user's call of
// 2026-12-16), the circle's width across. A flash of bone at its heart, struck
// oversized; black tongues torn out of it to the rim, each bent and some forked, in a
// bone edge; the enemy's ink in broken strokes round the rim; the stones it threw
// lying round it once they are down. Nine drawings at twelve a second (it lies 0.75 s,
// vfx_recipes.gd _hellfire): the tongues boil, shrink and are eaten away at the last.
void hellfire(inout vec4 page, vec2 p, float r, float a, float aa, float t) {
	float m = 1.0 / radius;
	int pose = int(min(floor(t * 9.0 + 0.01), 8.0));
	float gone = smoothstep(0.5, 1.0, t);
	float big = pose == 0 ? 1.15 : 1.0;
	float reach = float[](0.62, 0.90, 1.0, 1.0, 0.97, 0.94, 0.90, 0.85, 0.80)[pose] * big;
	float holes = ink_noise(p * radius * 1.3 + seed * 13.0 + float(pose / 3) * 2.3);
	float eaten = (holes - 1.05 + 1.05 * gone) * 0.5;
	float d = r - (0.26 + 0.07 * around(a, 3.0, seed)) * big * (1.0 - 0.45 * gone);
	for (int i = 0; i < 9; i++) {
		float k = float(i);
		float h = ink_hash21(vec2(k, seed * 23.0));
		float h2 = ink_hash21(vec2(seed * 41.0, k + 3.0));
		// They boil: every third drawing each leans another way.
		float way = TAU * (k + (h - 0.5) * 0.6) / 9.0 + 0.16 * (h2 - 0.5) * float(pose % 3 - 1);
		vec2 dir = vec2(cos(way), sin(way));
		float long = mix(0.58, 1.0, h * h) * reach;
		float root = (0.10 + 0.07 * h2) * big * (1.0 - 0.35 * gone);
		float bow = (h2 - 0.5) * 0.42 * long * (pose % 2 == 0 ? 1.0 : 0.7);
		d = min(d, thorn(p, dir, 0.05, long, root, bow, 0.0, 2.0));
		// Some split as they go.
		if (h2 > 0.42) {
			float side = h > 0.5 ? 0.5 : -0.5;
			vec2 dir2 = vec2(cos(way + side), sin(way + side));
			vec2 at = dir * long * 0.42 + vec2(-dir.y, dir.x) * bow * 0.18;
			d = min(d, thorn(p - at, dir2, -0.03, long * (0.30 + 0.22 * h), root * 0.55, -bow * 0.5, 0.0, 2.0));
		}
	}
	d = max(d, eaten);
	lay(page, bone_ink.rgb, inside(d - 0.075 * m, aa));
	lay(page, black_ink.rgb, inside(d, aa));
	if (thin > 0.5) {
		return;
	}
	// The flash at its heart: a bone star, struck largest and gone in four drawings.
	if (pose < 4) {
		float flash = float[](0.56, 0.40, 0.25, 0.13)[pose];
		float s = 1e3;
		for (int i = 0; i < 7; i++) {
			float k = float(i);
			float h = ink_hash21(vec2(k + 13.0, seed * 7.0));
			float way = TAU * (k + (h - 0.5) * 0.5) / 7.0 + 0.3;
			s = min(s, thorn(p, vec2(cos(way), sin(way)), -0.02, flash * mix(0.6, 1.0, h), (0.07 + 0.04 * h) * flash / 0.4, 0.0, 0.0, 2.0));
		}
		s = min(s, r - flash * 0.34 * (0.85 + 0.3 * around(a, 4.0, seed + 2.0)));
		lay(page, bone_ink.rgb, inside(s, aa));
	}
	// The enemy's ink at the rim, in broken strokes.
	if (pose >= 1) {
		float ring = mix(0.90, 1.0, smoothstep(1.0, 3.0, float(pose))) * cut(a, 13.0, seed + 6.0, 0.06);
		float gate = step(0.42 + 0.5 * gone, around(a, 5.0, seed + 3.0));
		float w = (0.035 + 0.075 * around(a, 3.0, seed + 9.0)) * m * (1.0 - 0.5 * gone);
		lay(page, bone_ink.rgb, line(r - ring, w + 0.06 * m, aa) * gate);
		lay(page, accent, line(r - ring, w, aa) * gate);
	}
	// The stones it threw, once they are down.
	if (pose >= 3) {
		for (int s = 0; s < 6; s++) {
			float k = float(s);
			float h = ink_hash21(vec2(k + 11.0, seed * 17.0));
			if (fract(h * 31.0) < gone * 0.9) {
				continue;
			}
			float way = TAU * (k + 0.5 + (h - 0.5) * 0.7) / 6.0;
			vec2 at = vec2(cos(way), sin(way)) * mix(0.70, 1.22, ink_hash21(vec2(seed * 5.0, k + 2.0)));
			stone(page, p - at, float[](0.10, 0.05, 0.08, 0.04, 0.09, 0.06)[s] * min(1.0, 1.48 * m), h, aa);
		}
	}
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0 * MARGIN;
	float r = length(p);
	float a = atan(p.y, p.x) + PI;
	float aa = max(fwidth(p.x) + fwidth(p.y), 1e-4) * 0.5;
	vec4 page = vec4(0.0);
	int k = int(kind + 0.5);
	if (k == 0) { wave(page, r, a, aa, along); }
	else if (k == 1) { cloud(page, p, r, a, aa, along); }
	else if (k == 2) { rupture(page, r, a, aa, along); }
	else if (k == 3) { crater(page, r, a, aa, along); }
	else if (k == 4) { toll(page, r, a, aa, along); }
	else if (k == 5) { ticks(page, r, a, aa, along); }
	else if (k == 6 || k == 16) { telegraph(page, p, r, a, aa, along, FRAGCOORD.xy * 1080.0 / VIEWPORT_SIZE.y); }
	else if (k == 7) { surge(page, r, a, aa); }
	else if (k == 8) { seep(page, p, r, a, aa, along); }
	else if (k == 9) { swipe(page, p, r, aa, along); }
	else if (k == 10) { bitten(page, p, aa, along); }
	else if (k == 11) { star(page, r, a, aa, along); }
	else if (k == 13) { lane(page, p, aa, along, FRAGCOORD.xy * 1080.0 / VIEWPORT_SIZE.y); }
	else if (k == 14) { splash(page, p, r, aa, along); }
	else if (k == 15) { fissure(page, r, a, aa, along); }
	else if (k == 17) { spill(page, p, r, a, aa, along); }
	else if (k == 18) { gnash(page, p, aa, along); }
	else if (k == 19) { yard(page, r, a, aa, along); }
	else if (k == 20) { maul(page, p, a, aa, along); }
	else if (k == 21) { cleave(page, p, aa, along); }
	else if (k == 22) { fangs(page, p, aa, along); }
	else if (k == 23) { embers(page, p, aa, along); }
	else if (k == 24) { furrow(page, p, aa, along); }
	else if (k == 25) { pit(page, p, r, a, aa, along); }
	else if (k == 26) { gouge(page, p, aa, along); }
	else if (k == 27) { lash(page, p, aa, along); }
	else if (k == 28) { hellfire(page, p, r, a, aa, along); }
	else { crosses(page, r, a, aa, along); }
	// Keep the first impression, outer contour, swipes and enemy ink intact.
	// Lift the inner ink by cutting away strokes only where a player must read.
	if (protect && along > 0.18 && r < 0.87 && friendly > 0.5 &&
			(k <= 5 || k == 8 || k == 11 || k == 14 || k == 15 || k == 17)) {
		vec2 delta = street - flight.xy;
		float u = clamp(dot(delta, flight.zw) / max(0.01, dot(flight.zw, flight.zw)), 0.0, 1.0);
		vec2 from_route = delta - u * flight.zw;
		bool clear = dot(from_route, from_route) < 10.24;
		for (int i = 0; i < warning_count && !clear; ++i) {
			vec2 off = street - warning_ground[i].xy;
			clear = dot(off, off) < warning_ground[i].z * warning_ground[i].z;
		}
		if (clear) {
			page.a *= step(fract((FRAGCOORD.x - FRAGCOORD.y) * 120.0 / VIEWPORT_SIZE.y), 0.21);
		}
	}
	// Hostile boundaries and charge lanes keep their full stroke even over
	// a lifted hunter. Only lesser marks break into hatching on tall figures.
	if (k != 6 && k != 13 && k != 16) {
		float raw = textureLod(depth_texture, SCREEN_UV, 0.0).x;
		vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
		float height = (INV_VIEW_MATRIX * vec4(view.xyz / view.w, 1.0)).y;
		if (height > roof) {
			page.a *= step(fract((FRAGCOORD.x + FRAGCOORD.y) * 1080.0 / VIEWPORT_SIZE.y / 7.0), 0.56);
		}
		if (height > 11.5 && k != 2 && k != 10 && k != 11) {
			page.a = 0.0;
		}
	}
	if (page.a < 0.02) {
		discard;
	}
	ALBEDO = page.rgb;
	ALPHA = page.a;
}
