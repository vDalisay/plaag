// Holy light and what warns of it, printed over the finished page. The shape lies
// on whatever the page shows there (found again from the depth), so it climbs
// walls and roofs. Burning light takes the paper back to bare white and leaves
// what is black on it: rats, and the ink of the town.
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
uniform vec4 white : source_color = vec4(1.0, 0.996, 0.975, 1.0);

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
uniform float fill = 0.0;
uniform float seed = 0.0;

float turned(float a) {
	return abs(mod(a + PI, TAU) - PI);
}

// Metres outside the shape (below nothing: inside).
float shape(vec2 p, vec2 w, out float along) {
	vec2 q = vec2(dot(p, dir), dot(p, vec2(-dir.y, dir.x)));
	float r = length(p);
	float a = atan(q.y, q.x);
	along = r / max(size.x, 0.1);
	if (kind == ROUND) {
		return r - size.x;
	}
	if (kind == LANE) {
		along = q.x / size.x;
		vec2 d = abs(q - vec2(size.x * 0.5, 0.0)) - vec2(size.x * 0.5, size.y);
		return max(d.x, d.y);
	}
	if (kind == CROSS) {
		float one = max(abs(q.x) - size.x, abs(q.y) - size.y);
		float two = max(abs(q.y) - size.x, abs(q.x) - size.y);
		along = max(abs(q.x), abs(q.y)) / size.x;
		return min(one, two);
	}
	if (kind == CONE) {
		float step_a = TAU / float(count);
		float near = abs(mod(a + step_a * 0.5, step_a) - step_a * 0.5);
		float side = (near - size.y) * min(r, 14.0);
		return max(max(side, r - size.x), hole - r);
	}
	if (kind == RING) {
		float d = abs(r - size.x) - size.y;
		for (int i = 0; i < count; i++) {
			d = max(d, (gaps[i].y - turned(atan(p.y, p.x) - gaps[i].x)) * max(r, 1.0));
		}
		along = clamp((r - size.x + size.y) / (2.0 * size.y), 0.0, 1.0);
		return d;
	}
	// JUDGE: everywhere but the shelters, each a pair of folded wings.
	float out_d = 1e3;
	for (int i = 0; i < count; i++) {
		vec2 s = w - gaps[i].xy;
		float bite = 1.0 + 0.10 * sin(atan(s.y, s.x) * 11.0 + float(i));
		float e = (length(s / gaps[i].zw) / bite - 1.0) * min(gaps[i].z, gaps[i].w);
		out_d = min(out_d, e);
	}
	along = fract(length(p) / 16.0);
	return -out_d;
}

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 seen = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 1.0)).xyz;
	vec2 w = world.xz;
	vec2 p = w - origin;
	float along;
	float distance_to_edge = shape(p, w, along);
	if (distance_to_edge > 1.35) {
		discard;
	}
	float wob = (ink_noise(w * 1.1 + seed * 7.0) - 0.5) * 0.34 + (ink_noise(w * 4.3 + seed) - 0.5) * 0.16;
	float d = distance_to_edge + wob * (mode == LIT ? 1.6 : 0.6);
	float high = step(2.6, world.y);
	float r = length(p);
	float a = atan(p.y, p.x);
	vec3 c = pigment.rgb;
	float keep = 0.0;
	if (mode == WARN) {
		float edge = step(abs(d + 0.10), 0.13);
		// Hatching that fills the shape up to when it burns, cut across its length.
		float h = dot(w, vec2(0.707, 0.707));
		float lines = ink_lines(h, 0.62, 0.10 + 0.14 * fill);
		float reach = step(along, fill) * step(d, 0.0);
		// Barbs inwards from the edge.
		float barb = step(d, 0.0) * step(-0.75, d) * step(fract((kind == LANE || kind == CROSS ? w.x + w.y : a * max(r, 1.0)) * 0.8), 0.28 + d * 0.36);
		keep = max(max(edge, barb), reach * lines * (1.0 - high));
		c = mix(pigment.rgb, ink.rgb, step(abs(d - 0.10), 0.07));
		keep = max(keep, step(abs(d - 0.10), 0.07));
	} else if (mode == LIT) {
		vec3 scene = texture(screen_texture, SCREEN_UV).rgb;
		float tone = max(scene.r, max(scene.g, scene.b));
		float dark = step(tone, 0.10) + step(0.16, scene.r - max(scene.g, scene.b)) * step(0.1, scene.r);
		float inside = step(d, 0.0);
		float spokes = floor(a * 9.0 + seed);
		float ray_at = (fract(a * 9.0 + seed * 0.37) - 0.5) / 9.0 * r;
		float cut = step(abs(ray_at), 0.05 + 0.05 * ink_hash21(vec2(spokes, 3.0))) * step(ink_hash21(vec2(spokes, 9.0 + floor(seed))), 0.62);
		cut *= step(0.22 + 0.5 * ink_hash21(vec2(spokes, 1.0)), fract(r * 0.16 + ink_hash21(vec2(spokes, 5.0))));
		if (kind == LANE || kind == CROSS) {
			float s = dot(p, vec2(-dir.y, dir.x));
			float t = dot(p, dir);
			if (kind == CROSS && abs(t) < abs(s)) {
				float hold = s; s = t; t = hold;
			}
			float row = floor(s / 0.5);
			cut = step(abs(fract(s / 0.5) - 0.5), 0.13) * step(0.55, fract(t * 0.12 + ink_hash21(vec2(row, floor(seed)))));
		}
		c = mix(white.rgb, bright.rgb, cut * step(d, -0.35));
		// Black that stays black, so that what dies in it is seen.
		keep = inside * (1.0 - min(dark, 1.0) * (1.0 - high));
		float rim = step(abs(d - 0.06), 0.17);
		float tongue = step(0.0, d) * step(d, 0.9 * ink_noise(vec2(a * max(r, 1.0) * 1.6 + w.x * 0.4, seed * 3.0)) - 0.22);
		c = mix(c, bright.rgb, step(abs(d + 0.20), 0.12));
		c = mix(c, ink.rgb, max(rim, tongue));
		keep = max(keep, max(rim, tongue));
		if (high > 0.5) {
			keep *= max(rim, step(abs(fract(dot(w, vec2(0.6, -0.8)) / 0.55) - 0.5), 0.36));
		}
	} else {
		// Burnt out: a charred edge and a few cuts, going.
		float band = step(abs(d), 0.10 + 0.26 * (1.0 - fill) * ink_noise(w * 2.2 + seed));
		float scrape = ink_lines(dot(w, vec2(0.8, 0.6)), 0.9, 0.06) * step(d, 0.0) * step(0.42 + fill * 0.5, ink_noise(w * 0.8));
		keep = max(band, scrape) * step(fill, 0.2 + 0.8 * ink_noise(w * 1.7 + 3.0));
		c = ink.rgb;
	}
	if (keep < 0.5) {
		discard;
	}
	ALBEDO = c;
	ALPHA = 1.0;
}
