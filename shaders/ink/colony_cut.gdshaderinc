// The Colony's rats cut as blocks (scripts/modes/endless/colony_cut.gd). Every
// drawing is baked into `poses`, three rows each: places, normals, and the second
// places a pull takes a corner to. A rat steps through them at twelve drawings a
// second, as the VAT model did (swarm_rat_vat.gdshader), and reads the sim's
// colour for what it is: alpha its stride (0 at a meal, 0.12 to 0.24 at a tug), red a fresh hit, and the
// coat's blue share its seed (colony_cut.gd palette()). The seed picks the rat's
// family of gouges, which of them are left out or cut short, and what else it
// carries; whatever it lacks closes to nothing. The RIM pass draws the bone rim
// round the hide and the limbs only.
#include "res://shaders/ink/ink_lib.gdshaderinc"

global uniform float wind_motion;
global uniform float wind_time; // Scaled, paused scene clock.
uniform sampler2D poses : filter_nearest, repeat_disable;
uniform float pose_rate = 12.0;
// Kept for round.gd, which darkened the old fur with it; these inks are fixed.
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 ink_color : source_color = vec4(0.098, 0.082, 0.071, 1.0);
uniform vec4 bone_color : source_color = vec4(0.957, 0.902, 0.765, 1.0);
uniform vec4 red_color : source_color = vec4(0.80, 0.11, 0.07, 1.0);
// The paler rat's hide: the second black (WOOD), never a grey panel.
uniform vec4 pale_color : source_color = vec4(0.290, 0.247, 0.208, 1.0);
// The rim: metres at a size of one, and never thinner than this on a 1080 page.
uniform float rim_width = 0.045;
uniform float rim_pixels = 1.4;
// The kind's families of gouges, and how often the first (the old cut) of them.
uniform int families = 6;
uniform float first_family = 0.10;

// Where the dead lie (scripts/vfx/body_field.gd): rats climb over them, and are
// drawn a hand's breadth in front of them.
uniform sampler2D body_field : filter_linear, repeat_enable, hint_default_black;
uniform float body_span = 128.0;
uniform float body_most = 0.5;
// Endless Reduced motion: keep the throw's ground trajectory, omit the flip.
uniform bool ground_throws = false;
// Rage (scripts/modes/endless/rage.gd; Adults only): 0 calm; 1 while it burns, the
// cuts and the rim (the cut round the block) print red and the red eyes swell, and a
// fresh hit flips them back to bone; 2 the strike's drawings, ink and red exchanged
// and the rat oversized.
uniform float rage = 0.0;
uniform float eye_swell = 0.016;
uniform float strike_size = 1.15;
// Sewer Kings: the drawn size (the instance's height axis) from which a rat wears
// what only a King wears. Never, unless this kind's material sets it.
uniform float king_from = 1e6;

// The texture's rows: standing, four trotting, four galloping, two at a meal, two
// at a tug.
const int STAND = 0;
const int TROT = 1;
const int GALLOP = 5;
const int MEAL = 9;
const int TUG = 11;

// What a rat may carry (colony_cut.gd T_*, the same numbers).
const int T_PALE = 7;
const int T_SADDLE = 8;
const int T_RUMP = 10;
const int T_SCAR = 11;
const int T_ONE_EYE = 13;
const int T_TORN_L = 14;
const int T_TORN_R = 15;
const int T_DOCKED = 16;
const int T_SHAGGY = 17;
const int T_SLEEK = 18;
// A Sewer King's (scripts/modes/endless/breeds.gd): shown on a rat drawn at king_from
// or more, a Brute grown by its meals (the sim's scale_of).
const int T_KING = 19;
const int T_SHORT = 60;

varying flat vec3 v_ink;

// The seed in the sim's colour: the coat's blue share, which a hit's red leaves
// be. The piebald coat, and a coat flashed wholly red, have none: -1, the plain rat.
float seed_of(vec3 c) {
	float gb = c.g + c.b;
	float s = gb > 1e-4 ? c.b / gb : 1.0;
	return s > 0.7 ? -1.0 : clamp((2.0 * s - 0.2) / 0.8, 0.0, 0.99999);
}

// A die of the rat's own, the same every frame: each die turns the seed at a rate
// and from an offset of its own.
float die(float u, int k) {
	uint h = uint(k) * 747796405u + 2891336453u;
	h = ((h >> ((h >> 28u) + 4u)) ^ h) * 277803737u;
	h = h ^ (h >> 22u);
	return fract(u * (29.0 + float(h >> 24u) * 0.73) + float(h & 65535u) / 65536.0);
}

int family_of(float u) {
	if (u < 0.0) {
		return 0;
	}
	float d = die(u, 1);
	if (d < first_family) {
		return 0;
	}
	return 1 + min(int((d - first_family) / (1.0 - first_family) * float(families - 1)), families - 2);
}

// Whether the rat with seed u has trait g. One in twelve is paler; of the rest
// one in six is splashed with bone (shoulders, flank or rump); one Adult in
// eight is scarred (a slash, claws, or a lost eye); one in fourteen is torn at
// each ear, one in eleven bitten at the tail; a quarter are shaggy, a quarter
// sleek. Each gouge is left out one time in six and cut short one in three.
bool trait_of(int g, float u) {
	if (u < 0.0) {
		return false;
	}
	if (g == T_PALE) {
		return die(u, 2) < 0.08;
	}
	if (g <= T_RUMP) {
		return die(u, 2) >= 0.08 && die(u, 3) < 0.16 && int(die(u, 4) * 3.0) == g - T_SADDLE;
	}
	if (g <= T_ONE_EYE) {
		return die(u, 5) < 0.13 && int(die(u, 6) * 3.0) == g - T_SCAR;
	}
	if (g == T_TORN_L) {
		return die(u, 7) < 0.07;
	}
	if (g == T_TORN_R) {
		return die(u, 8) < 0.07;
	}
	if (g == T_DOCKED) {
		return die(u, 9) < 0.09;
	}
	if (g == T_SHAGGY) {
		return die(u, 10) < 0.25;
	}
	if (g == T_SLEEK) {
		return die(u, 10) > 0.75;
	}
	return die(u, g) < (g >= T_SHORT ? 0.33 : 0.16);
}

// A tag: 0 always, +g when the rat has trait g, -g when it has not. A King's tag
// goes by its size, not its seed.
bool has(int code, float u, bool king) {
	if (abs(code) == T_KING) {
		return (code > 0) == king;
	}
	return code == 0 || (code > 0) == trait_of(abs(code), u);
}

void vertex() {
	int pull = int(UV.x / 8.0) - 128;
	float role = UV.x - float(pull + 128) * 8.0;
	int id = int(UV.y + 0.5);
	int fams = int(UV2.x + 0.5);
	int show = int(UV2.y + 0.5) - 128;
	float u = seed_of(COLOR.rgb);
	bool king = length(MODEL_MATRIX[1].xyz) >= king_from;
	bool here = has(show, u, king) && (fams == 0 || ((fams >> family_of(u)) & 1) != 0);
#ifdef RIM
	// What lies on the hide has no rim.
	here = here && role < 1.5;
#endif
	if (here) {
		float phase = fract(float(INSTANCE_ID) * 0.618033989);
		float drawing = floor(wind_time * pose_rate + phase * 7.0);
		float stride = clamp((COLOR.a - 0.25) / 0.75, 0.0, 1.0);
		int pose = STAND;
		if (COLOR.a < 0.12) {
			// In to the meal and back with a mouthful, three drawings each.
			pose = MEAL + int(mod(floor(drawing / 3.0), 2.0));
		} else if (COLOR.a < 0.24) {
			// At a tug (scripts/modes/endless/gnaws.gd, which the sim never sends):
			// braced back below 0.18, the wrench above, drawn by the pile's own beat.
			pose = COLOR.a < 0.18 ? TUG : TUG + 1;
		} else if (stride > 0.12) {
			// A drawing a step: a gallop is four of them, three a second.
			pose = (stride < 0.55 ? TROT : GALLOP) + int(mod(drawing + floor(phase * 4.0), 4.0));
		}
		VERTEX = texelFetch(poses, ivec2(id, pose * 3), 0).xyz;
		NORMAL = texelFetch(poses, ivec2(id, pose * 3 + 1), 0).xyz;
		if (pull != 0 && has(pull, u, king)) {
			VERTEX = texelFetch(poses, ivec2(id, pose * 3 + 2), 0).xyz;
		}
		bool raging = rage > 0.5;
		bool strike = rage > 1.5;
		bool eye = role > 3.5 && role < 4.5;
		if (strike) {
			VERTEX *= strike_size;
		} else if (raging && eye) {
			VERTEX += NORMAL * eye_swell;
		}
		// The sim's coat bled toward pure red by a hit: a fresh one bleeds the cuts
		// (in Rage, when every cut is red, it turns them back to bone).
		bool hurt = COLOR.r > 0.42;
		bool cut = (role > 2.5 && role < 3.5) || role > 5.5;
		if (role > 4.5 && role < 5.5) {
			// A bone splash stays bone.
			v_ink = bone_color.rgb;
		} else if (eye) {
			v_ink = strike ? ink_color.rgb : red_color.rgb;
		} else if (cut) {
			v_ink = !strike && hurt != raging ? red_color.rgb : bone_color.rgb;
		} else if (strike) {
			v_ink = red_color.rgb;
		} else {
			// Only the hide is paler: the legs and the tail, thin things, stay black.
			v_ink = role < 0.5 && trait_of(T_PALE, u) ? pale_color.rgb : ink_color.rgb;
		}
#ifdef RIM
		vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
		// A pixel on the page in metres: the same everywhere on an orthographic page.
		float depth = mix(max(-(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z, 0.1), 1.0, PROJECTION_MATRIX[3][3]);
		float rim = max(rim_width * (0.55 + 0.45 * min(axes.y, axes.z)), rim_pixels * 2.0 * depth / (abs(PROJECTION_MATRIX[1][1]) * 1080.0));
		VERTEX += NORMAL * rim / axes;
		v_ink = !strike && hurt != raging ? red_color.rgb : bone_color.rgb;
#endif
		vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float heap = textureLod(body_field, at.xz / body_span, 0.0).r;
		VERTEX.y += heap * body_most / max(length(MODEL_MATRIX[1].xyz), 0.05);
		vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		if (ground_throws && wind_motion < 0.5 && COLOR.a > 0.99) {
			float scale = length(MODEL_MATRIX[0].xyz);
			vec2 side = normalize(MODEL_MATRIX[0].xz);
			mat3 upright = mat3(vec3(side.x, 0.0, side.y), vec3(0.0, 1.0, 0.0), vec3(-side.y, 0.0, side.x));
			vec3 ground = vec3(MODEL_MATRIX[3].x, 0.06, MODEL_MATRIX[3].z);
			view = VIEW_MATRIX * vec4(ground + upright * VERTEX * scale, 1.0);
			NORMAL = normalize(transpose(mat3(MODEL_MATRIX)) * upright * NORMAL);
		}
		view.z += 0.35 * heap;
		POSITION = PROJECTION_MATRIX * view;
	} else {
		// What this rat lacks closes to nothing, and nothing is fetched for it.
		v_ink = ink_color.rgb;
		POSITION = vec4(0.0, 0.0, 0.0, 1.0);
	}
}

void fragment() {
	ALBEDO = v_ink;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

#ifndef RIM
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI;
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * step(0.2, ATTENUATION) * 0.4;
	}
}
#endif
