// The Colony's own rats on their way into the Living Tide and home from it. Where
// each of them is on the street is a texel of `ground`; the rest is worked out here.
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D ground : filter_nearest, repeat_disable;
uniform vec4 crest[3];        // distance to the foot, breadth, gathered share, 1 or -1 running home
uniform vec3 origin;
uniform vec2 heading;
uniform vec2 share = vec2(1.0);
uniform float tall;
uniform float beat;
uniform float adults;
uniform bool calm;

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	int k = c.z < share.x ? 0 : (c.z < share.y ? 1 : 2);
	int i = INSTANCE_ID;
	vec4 w = crest[k];
	// Each leaves in its own time.
	float m = smoothstep(0.0, 1.0, clamp(w.z * 1.6 - c.y * 0.6, 0.0, 1.0));
	vec3 street = texelFetch(ground, ivec2(i & 63, i >> 6), 0).rgb;
	vec2 cross_way = vec2(-heading.y, heading.x);
	float across = c.x - 0.5;
	vec2 spot = origin.xz + heading * (w.x - (0.2 + 0.7 * c.y) * tall - across * across * 0.5 * w.y) + cross_way * across * w.y;
	vec2 at = mix(street.xz, spot, m);
	vec2 way = (spot - street.xz) * w.w;
	way = length(way) > 0.3 ? normalize(way) : heading * w.w;
	float size = (0.95 + 0.5 * c.x) * (float(i) < adults ? 1.0 : 0.65) * (1.0 - smoothstep(0.70, 1.0, m));
	vec3 p = VERTEX;
#ifdef RIM
	p += NORMAL * 0.095;
#endif
	p *= size;
	float hop = calm ? 0.0 : 0.24 * abs(sin(beat * 15.0 + c.x * 31.0)) * step(0.02, m);
	// -Z is the way it runs.
	vec3 world = vec3(at.x - way.y * p.x - way.x * p.z, street.y + p.y + hop, at.y + way.x * p.x - way.y * p.z);
	vec4 v = VIEW_MATRIX * vec4(world, 1.0);
	v.z += 1.6;
	VERTEX = v.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	POSITION = PROJECTION_MATRIX * v;
	COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
}

void fragment() {
#ifdef RIM
	ALBEDO = ink_srgb_to_linear(vec3(0.957, 0.902, 0.765));
#else
	ALBEDO = COLOR.rgb;
#endif
}
