// An Abomination's body: bold flat tones, hatched on the shaded side, inside a
// pale or black rim (the RIM pass). Anything that would hide the Lead Rat opens
// along the hatch, as houses open for it.
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap;
global uniform vec3 endless_lead_at;
uniform float window_radius = 2.4;
uniform float rim_width = 0.07;
uniform bool vertex_tones = true;
// Flat inks with no shaded side: a rat is black, bone and red whichever way it runs.
uniform bool flat_tones = false;
// Metres the drawing is brought towards the page, so that no roof or tree hides it.
uniform float lift = 0.0;
// 0 on a figure that lies dead, so rats can swarm over its body while living kin stay lifted.
// Index 1, as in enemy_edge.gdshaderinc (index 0 there is edged).
instance uniform float lift_scale : instance_index(1) = 1.0;
// 1 for the two drawings after a hit lands (InfectionComponent.flashing): the body is
// printed in paper and its rim in ink, the same block knocked out. Index 2 wherever it
// is declared. A MultiMesh whose instances flash one by one (`custom_flash`) carries it
// in INSTANCE_CUSTOM.w instead.
instance uniform float flash : instance_index(2) = 0.0;
uniform bool custom_flash = false;
varying flat float v_flash;
// The street's value ladder (scripts/style/look.gd): 0 today, 1 quiet, 2 night, 3 dusk.
global uniform float ink_look;
// 1 in quiet2 and night2 (look.gd): the street's and the foes' cuts kept.
global uniform float ink_look_detail;
// 1 on what fights back and is drawn here (prey_figures.gd's cats, dogs and rival
// rats); the Exterminators' inks are a foe's whatever it says (FOE). Index 3 wherever
// it is declared.
instance uniform float foe : instance_index(3) = 0.0;

bool look_foe() {
#ifdef FOE
	return (ink_look > 0.5 && ink_look < 3.5);
#else
	return (ink_look > 0.5 && ink_look < 3.5) && foe > 0.5;
#endif
}

// A foe's ink in a trial look. Quiet and night grey its black mass and keep its bone;
// dusk prints its black in bone and its cuts in the hatched seam under bone, so it
// stands lighter than the grey street with its cuts still read. Our red and the
// enemy's ink stay as they are.
vec3 look_foe_ink(vec3 c) {
	float hi = max(c.r, max(c.g, c.b));
	if (hi > 0.02 && hi - min(c.r, min(c.g, c.b)) > 0.5 * hi) {
		return c;
	}
	float v0 = pow(clamp(dot(c, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0), 0.4545);
	float v = v0;
	v = ink_look < 1.5 ? mix(0.46, 0.97, v) : ink_look < 2.5 ? mix(0.52, 0.97, v) : mix(0.88, 0.74, v);
	if (ink_look_detail > 0.5) {
		// quiet2 and night2: the foe's cuts (folds, face, weapon, armour) drawn in black
		// wherever its tone turns, so the grey mass keeps its drawing.
		v = mix(v, 0.03, smoothstep(0.10, 0.30, fwidth(v0)));
	}
	return ink_srgb_to_linear(vec3(v)) * vec3(1.03, 1.0, 0.94);
}

// Its rim: bone on the night street, black on the pale and grey ones.
vec3 look_foe_rim() {
	return ink_look > 1.5 && ink_look < 2.5 ? ink_srgb_to_linear(vec3(0.93, 0.87, 0.74)) : vec3(0.0069, 0.0052, 0.0044);
}

#ifdef RIM_PIXELS
uniform float rim_pixels = 3.4;
#endif

#ifdef PRINTED
// Printed again over the finished page from this far off (metres the page is high),
// where the page's own lines would have filled every cut with black.
uniform float print_from = 22.0;
// From here the tones turn over as well (knife.gd).
uniform float turn_from = 44.0;
varying flat float v_far;
uniform vec4 pigment : source_color = vec4(0.04, 0.47, 0.43, 1.0);
#endif

varying vec3 v_local;
varying float v_hatch;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
	}
	float size = length(MODEL_MATRIX[1].xyz);
	v_local = VERTEX * size;
	v_flash = custom_flash ? max(flash, INSTANCE_CUSTOM.w) : flash;
#ifdef RIM
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), size, length(MODEL_MATRIX[2].xyz));
	float rim = rim_width;
#ifdef RIM_PIXELS
	// Never thinner on the page than this, however far off he stands.
	rim = max(rim, rim_pixels * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * 1080.0));
#endif
	VERTEX += NORMAL * rim * (0.55 + 0.45 * min(size, axes.z)) / axes;
#endif
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += lift * lift_scale;
#ifdef PRINTED
	at.z += 0.014;
#endif
	POSITION = PROJECTION_MATRIX * at;
#ifdef PRINTED
	float page_height = 2.0 / abs(PROJECTION_MATRIX[1][1]);
	v_far = step(turn_from, page_height);
	if (page_height < print_from) {
		POSITION = vec4(3.0, 3.0, 3.0, 1.0);
	}
#endif
}

void fragment() {
	float d = dot(v_local.xz, vec2(0.707)) + v_local.y * 0.62;
	v_hatch = ink_lines(d, 0.16, length(vec2(dFdx(d), dFdy(d))) * VIEWPORT_SIZE.y / 1080.0);
	vec3 eye = (VIEW_MATRIX * vec4(endless_lead_at, 1.0)).xyz;
	if (VERTEX.z > eye.z + 0.35 && length(VERTEX.xy - eye.xy) < window_radius) {
		// The page's own diagonal, in whole pixels: a cut, not a fade.
		if (mod(FRAGCOORD.x + FRAGCOORD.y, 9.0) > 1.6) {
			discard;
		}
	}
#ifdef RIM
	ALBEDO = tint.rgb;
#else
	ALBEDO = (vertex_tones ? COLOR.rgb : vec3(1.0)) * tint.rgb * texture(albedo_texture, UV).rgb;
#endif
#ifdef PRINTED
#ifndef RIM
	// What the knife marked in the tone's alpha turns over from far off (knife.gd).
	float turns = mix(1.0, COLOR.a, v_far);
	ALBEDO = turns < 0.4 ? vec3(0.0069, 0.0052, 0.0044) : turns > 0.6 && turns < 0.9 ? vec3(0.85, 0.74, 0.52)
			: turns < 0.6 || ALBEDO.r < ALBEDO.g * 0.2 ? pigment.rgb : ALBEDO;
#endif
	ALPHA = 1.0;
#endif
	if (look_foe()) {
#ifdef RIM
		ALBEDO = look_foe_rim();
#else
		ALBEDO = look_foe_ink(ALBEDO);
#endif
	}
	if (v_flash > 0.5) {
#ifdef RIM
		ALBEDO = vec3(0.0069, 0.0052, 0.0044);
#else
#ifdef PRINTED
		// Over the finished page the palest ink is bone.
		ALBEDO = vec3(0.85, 0.74, 0.52);
#else
		ALBEDO = vec3(1.0);
#endif
#endif
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

#ifndef RIM
void light() {
	if (v_flash > 0.5) {
		// Paper, whichever way it faces: no shade, no hatch.
		DIFFUSE_LIGHT += vec3(1.0);
	} else if (LIGHT_IS_DIRECTIONAL) {
		float lit = flat_tones ? 1.0 : smoothstep(-0.05, 0.06, dot(NORMAL, LIGHT));
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.62, 1.0, lit) * (1.0 - v_hatch * (1.0 - lit) * 0.9);
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * step(0.2, ATTENUATION) * 0.4;
	}
}
#endif
