// Black Fog (breeds.gd, the Plague-bearers' Evolution): the fog that follows the
// swarm, printed after the page as sparse diagonal hatching in the ink, held to
// the page like the Great Crow's shadow so every line stays two pixels and more
// at every camera distance. Each patch of fog is a flat quad (breed_fog.gd); its
// lines are cut into strokes that taper to nothing, longer and fuller where the
// fog is thick and broken to slivers at its torn edge. It thins to nothing round
// the Lead Rat and wherever the swarm is packed (a count of rats a square, sent
// from the sim), so the street and the pool stay open and the fog reads at the
// edges. No alpha, no tone: a line is ink or it is not there.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
stencil_mode read, compare_not_equal, 2;

#include "res://shaders/ink/ink_lib.gdshaderinc"

global uniform vec3 endless_lead_at;
uniform vec4 black_ink : source_color = vec4(0.071, 0.055, 0.051, 1.0);
// Outdoor rats in each 2.2 m square round the Lead Rat (breed_fog.gd).
uniform sampler2D swarm : filter_linear, repeat_disable;
uniform vec2 swarm_origin = vec2(-52.8, -52.8);
uniform float swarm_size = 105.6;
// Rats in a square from which the fog thins, and those that clear it: it lies over
// the swarm's thin edges and is gone where the pool is packed.
uniform float thinning = 3.0;
uniform float packed = 9.0;
// Metres of paper kept round the Lead Rat.
uniform float paper = 3.5;
// Pixels (at 1080 lines) from one hatch line to the next, and the most of one in ink.
uniform float spacing = 10.0;
uniform float ink_width = 2.6;

varying vec3 world;
varying vec4 patch;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	patch = INSTANCE_CUSTOM;
}

void fragment() {
	// x: how thick the patch is (0..1), y: its own seed.
	float thick = patch.x;
	float seed = patch.y * 97.0;
	vec2 q = UV * 2.0 - 1.0;
	float d = length(q);
	// A torn edge: the patch reaches farther in some ways than in others.
	float a = atan(q.y, q.x);
	float reach = 0.72 + 0.28 * ink_noise(vec2(cos(a), sin(a)) * 1.6 + seed);
	float fog = (1.0 - smoothstep(reach * 0.35, reach, d)) * clamp(thick * 1.5, 0.0, 1.0);
	// The swarm clears it where it is packed.
	vec2 suv = (world.xz - swarm_origin) / swarm_size;
	float rats = texture(swarm, suv).r * 255.0;
	fog *= 1.0 - smoothstep(thinning, packed, rats);
	// Paper round the Lead Rat, torn.
	vec2 off = world.xz - endless_lead_at.xz;
	float la = atan(off.y, off.x);
	float torn = paper * (0.85 + 0.35 * ink_noise(vec2(cos(la), sin(la)) * 2.1 + 5.0));
	fog *= smoothstep(torn, torn + 2.5, length(off));
	if (fog < 0.04) {
		discard;
	}
	// Hatching held to the page, crossing the page's own diagonal (the lantern's night
	// and the Crow's shadow run the other way), so the fog reads as a thing in the street.
	vec2 px = FRAGCOORD.xy * 1080.0 / VIEWPORT_SIZE.y;
	float line_no = floor((px.x + px.y) / spacing);
	float across = mod(px.x + px.y, spacing);
	float along = (px.x - px.y) * 0.7071;
	// Each line is cut into strokes along it: a stroke stands where the noise is under
	// the fog's thickness, and tapers to a point at both ends.
	float n = ink_noise(vec2(along / 26.0 + line_no * 3.1, line_no * 0.71));
	float keep = fog * 0.95;
	float w = ink_width * clamp((keep - n) / 0.22, 0.0, 1.0);
	if (w < 0.9 || across > w) {
		discard;
	}
	ALBEDO = black_ink.rgb;
	ALPHA = 1.0;
}
