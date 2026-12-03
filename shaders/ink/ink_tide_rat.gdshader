shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, shadows_disabled;
#include "res://shaders/ink/ink_tide.gdshaderinc"

uniform sampler2D ground : filter_nearest, repeat_disable;
uniform vec2 share = vec2(1.0);
uniform float adults;
uniform float resolved;

// From the ground up the back, round the crest, then through the air.
vec2 runner(float v, float lane) {
	if (v < 0.74) {
		float a = mix(3.12, 5.53, v / 0.74);
		return vec2(0.51 + cos(a) * (0.37 - lane * 0.12), 0.88 + sin(a) * (0.70 - lane * 0.19));
	}
	float q = (v - 0.74) / 0.26;
	return vec2(0.51 + 0.7295 * (0.37 - lane * 0.12) + q * 0.45,
		0.88 - 0.6840 * (0.70 - lane * 0.19) - 0.36 * sin(q * 3.14159) + q * 0.53);
}

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	int k = c.z < share.x ? 0 : (c.z < share.y ? 1 : 2);
	int i = INSTANCE_ID;
	float m = smoothstep(0.0, 1.0, clamp(crest[k].z * 1.6 - c.y * 0.6, 0.0, 1.0));
	vec3 street = texelFetch(ground, ivec2(i & 63, i >> 6), 0).rgb;
	vec3 from = (VIEW_MATRIX * vec4(street, 1.0)).xyz;
	from.z += 1.6;
	float v = fract(c.y + beat * (calm ? 0.24 : 0.58) * (0.9 + c.x * 0.18));
	// A few larger rats spring from the lip. Give the jump a full silhouette
	// against the street, then pull the hindquarters over on the descent.
	bool leaper = i < 3 && !calm;
	if (leaper) {
		v = 0.73 + 0.27 * fract(beat * 1.14 + c.y);
	}
	vec2 xy = runner(v, c.x);
	vec3 to = section(xy, k, VIEW_MATRIX);
	vec3 along = section(runner(v + 0.004, c.x), k, VIEW_MATRIX) - to;
	if (leaper) {
		float flight = clamp((v - 0.74) / 0.26, 0.0, 1.0);
		to.y += sin(flight * 3.14159) * (1.0 + crest[k].w * 0.48);
		along.y *= 0.65;
	}
	float flip = heading.x < -0.02 ? -1.0 : 1.0;
	vec2 tangent = normalize(along.xy + vec2(0.0001, 0.0));
	vec2 dir = mix(vec2(flip, 0.0), tangent, m);
	dir /= max(0.001, length(dir));
	vec3 p = mix(from, to, m);
	float bound = float(i) < resolved ? 1.0 : (1.0 - smoothstep(0.30, 0.86, m));
	float size = mix(0.98, (1.10 + 0.32 * crest[k].w) * (leaper ? 1.58 : 1.0), m) * (0.78 + 0.55 * c.x) * (c.w < adults ? 1.0 : 0.7);
	vec2 local = (UV - vec2(0.5)) * vec2(size, -size * 0.49) * bound;
	p.xy += dir * local.x + vec2(-dir.y, dir.x) * local.y * flip;
	p.z += 0.28 + c.x * 0.09;
	VERTEX = p;
	NORMAL = vec3(0.0, 0.0, 1.0);
	POSITION = PROJECTION_MATRIX * vec4(p, 1.0);
}

void fragment() {
	vec4 cut = texture(block, UV);
	if (cut.a < 0.54 || tide_window(VERTEX, VIEW_MATRIX)) {
		discard;
	}
	ALBEDO = cut.rgb;
}

