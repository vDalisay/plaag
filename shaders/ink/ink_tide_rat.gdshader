shader_type spatial;
render_mode ambient_light_disabled, cull_disabled, skip_vertex_transform, shadows_disabled;
#include "res://shaders/ink/ink_tide.gdshaderinc"
uniform float edge = 0.0;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
	}
	vec4 c = INSTANCE_CUSTOM;
	int k = c.z < share.x ? 0 : (c.z < share.y ? 1 : 2);
	float h = fract(c.w * 0.61803399);
	float m = clamp(crest[k].z * 1.7 - h * 0.7, 0.0, 1.0);
	m = m * m * (3.0 - 2.0 * m);
	int i = int(c.w);
	vec3 at = texelFetch(ground, ivec2(i & 63, i >> 6), 0).rgb;
	vec3 up = vec3(0.0, 1.0, 0.0);
	float v = fract(c.y + flow * (0.85 + 0.3 * h));
	vec3 p;
	vec3 t;
	vec3 n;
	// In furrows, so that the cuts between them run with the wave.
	float across = (c.x - 0.5) * crest[k].y / LANE;
	float lane = floor(across) + 0.5 + (fract(c.w * 0.3247180) - 0.5) * 0.62;
	tide_surface(vec2(clamp(mix(across, lane, 0.9) * LANE / max(0.1, crest[k].y) + 0.5, 0.005, 0.995), v), k, p, t, n);
	p += n * 0.34 * fract(c.w * 0.5698403);
	vec3 go = vec3(p.x - at.x, 0.0, p.z - at.z) * way;
	go = length(go) > 0.05 ? normalize(go) : vec3(heading.x, 0.0, heading.y);
	float size = rat_size * (0.82 + 0.40 * fract(c.w * 0.7548777)) * (c.w < adults ? 1.0 : 0.66) * mix(1.0, smoothstep(0.0, 0.05, v), m);
	at = mix(at, p, m);
	at.y += sin(3.14159 * m) * 1.3 + 0.10 * step(0.5, fract(beat * 6.0 + h));
	n = normalize(mix(up, n, m));
	t = normalize(mix(go, t, m));
	// Nose up, over the rump of the one before.
	t = normalize(t + n * 0.42 * m);
	n = normalize(cross(cross(t, n), t));
	float j = (fract(c.w * 0.3819660) - 0.5) * 0.55;
	t = normalize(t * cos(j) + cross(n, t) * sin(j));
	vec3 z = -normalize(t - n * dot(t, n));
	mat3 b = mat3(cross(n, z), n, z);
	vec3 local = VERTEX * size;
	NORMAL = normalize(mat3(VIEW_MATRIX) * (b * NORMAL));
	VERTEX = (VIEW_MATRIX * vec4(at + b * local + n * 0.04, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
}

void fragment() {
	if (tide_window(VERTEX, FRAGCOORD, VIEW_MATRIX)) {
		discard;
	}
	// The rim is cut inside its outline: what lies under the next one keeps its own.
	ALBEDO = abs(dot(normalize(NORMAL), normalize(VIEW))) < edge ? tint.rgb : COLOR.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? 1.0 : step(0.2, ATTENUATION) * 0.4);
}