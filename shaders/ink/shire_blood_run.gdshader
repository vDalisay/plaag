// The blood running down the Shire's river below a ravaged Area by the water (the
// user's ask of 2026-12-10: the blood streams down the river as an effect, running
// red from the ruin, not a red block laid on the water). The particles' process:
// each is a tongue of blood (or a black clot) that pours in off the west bank at
// `head`, is carried down the river's course by the stream, drifts across it as it
// goes, is drawn out longer and thinner by the current, and shrinks to nothing
// somewhere between `breaks` and `ends` (metres along the river, as the glints'
// ribbon measures it). The river's course is `river`: a texel every so far along
// it, (x, z, its direction's x, z). It steps at the particles' fixed 12 a second, so
// it moves in poses like everything else; shire_blood_drop.gdshader cuts each one.
//
// What the draw pass reads: CUSTOM (length in metres, negative for a clot; width in
// metres; the way it points, radians in x-z; metres along the river) and COLOR (its
// four dice).
shader_type particles;
render_mode disable_force, disable_velocity;

uniform sampler2D river : filter_linear, repeat_disable;
uniform float river_len = 1.0;
uniform float head = 0.0;
uniform float breaks = 10.0;
// Metres of the bank below `head` that it pours in from.
uniform float spill = 4.0;
uniform float ends = 20.0;
// Metres a second, the stream's (the glints' own pace).
uniform float speed = 0.8;
// The river's half-width, metres.
uniform float half_w = 0.75;
uniform float y = 0.007;
// 0 holds every drop where it is (reduced motion, once the river is full).
uniform float motion = 1.0;
// The bridges, x-z: under them a tongue is gone from sight, as the water is.
uniform vec2 bridges[2];
uniform float under = 2.3;

float dice(uint n, uint k) {
	uint x = n * 1664525u + k * 1013904223u + 374761393u;
	x ^= x >> 16u;
	x *= 2246822519u;
	x ^= x >> 13u;
	x *= 3266489917u;
	x ^= x >> 16u;
	return float(x & 0xFFFFFFu) / 16777215.0;
}

vec4 course(float along) {
	float n = float(textureSize(river, 0).x);
	float u = clamp(along / river_len, 0.0, 1.0) * (n - 1.0) / n + 0.5 / n;
	return texture(river, vec2(u, 0.5));
}

// Across the river `from` metres below where it poured in: +1 the west bank, -1 the east.
// It comes in off the west bank and drifts out to its own lane, wandering a little.
float across(float from, vec4 h) {
	float lane = mix(-0.82, 0.86, fract(h.y * 7.31 + h.w));
	float q = smoothstep(-0.3, 2.5 + 5.0 * h.z, from);
	return mix(1.14 + 0.1 * h.w, lane, q) + 0.1 * sin(from * (0.8 + h.x) + h.w * 6.28) * q;
}

void start() {
	vec4 h = vec4(dice(NUMBER, 1u), dice(NUMBER, 2u), dice(NUMBER, 3u), dice(NUMBER, 4u));
	COLOR = h;
	// Born at the bank where it pours in, somewhere along `spill` of it.
	CUSTOM = vec4(0.0, 0.0, 0.0, head - 0.4 + h.x * spill);
	ACTIVE = true;
}

void process() {
	vec4 h = COLOR;
	float a = CUSTOM.w;
	// Across, it goes by how far it has come from where it poured in; drawn out, by
	// how far below the head it is.
	float born = head - 0.4 + h.x * spill;
	float from = a - born;
	float lat = across(from, h);
	// Faster in the middle of the stream than at its banks.
	float v = speed * (0.55 + 0.5 * h.y) * (1.0 - 0.3 * min(lat * lat, 1.0));
	a += v * DELTA * motion;
	from = a - born;
	lat = across(from, h);
	float below = a - head;
	// Where this one is gone: most of them before the threads' end, a few at it.
	float gone = mix(breaks, ends, pow(h.z, 0.8));
	if (a > gone) {
		ACTIVE = false;
	}
	bool clot = h.w < 0.14;
	// Drawn out by the current as it goes down, thinner as it lengthens; it shrinks
	// to nothing in the last metres before it is gone.
	float pull = 1.0 + 1.5 * smoothstep(0.0, max(breaks - head, 1.0), below);
	float last = 1.0 - smoothstep(gone - 2.5, gone, a);
	float len = mix(0.55, 1.25, h.x) * pow(pull, 0.85) * mix(0.45, 1.0, last);
	float wide = mix(0.28, 0.5, fract(h.x * 5.17 + h.z)) / pow(pull, 0.35) * last;
	// Pouring off the bank it is short and fat.
	float pour = smoothstep(-0.4, 0.8, from);
	len *= mix(0.55, 1.0, pour);
	if (clot) {
		len = mix(0.28, 0.46, h.x) * last;
		wide = len * 0.72;
	}
	vec4 c = course(a);
	vec2 dir = normalize(c.zw);
	vec2 west = vec2(-dir.y, dir.x);
	vec2 at = c.xy + west * lat * half_w;
	for (int i = 0; i < 2; i++) {
		if (distance(at, bridges[i]) < under) {
			len = 0.0;
			wide = 0.0;
		}
	}
	// It points down the stream, leaning the way it drifts across.
	float slope = (across(from + 0.15, h) - lat) / 0.15 * half_w;
	vec2 way = normalize(dir + west * slope);
	vec3 x_axis = vec3(way.x, 0.0, way.y) * max(len, 0.001);
	vec3 z_axis = vec3(-way.y, 0.0, way.x) * max(wide, 0.001);
	TRANSFORM = mat4(vec4(x_axis, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(z_axis, 0.0),
			vec4(at.x, y + h.y * 0.0005, at.y, 1.0));
	CUSTOM = vec4(clot ? -len : len, wide, atan(way.y, way.x), a);
}
