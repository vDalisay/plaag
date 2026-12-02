shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "res://shaders/ink/wind.gdshaderinc"

varying float life;
varying float seed;

void vertex() {
	vec4 origin = MODEL_MATRIX[3];
	seed = INSTANCE_CUSTOM.z * 31.0;
	float age = max(0.0, wind_pose(origin.xz) - INSTANCE_CUSTOM.x);
	life = clamp(age / 3.3, 0.0, 1.0);
	float gust = wind_field(origin.xz, INSTANCE_CUSTOM.x + age * 0.5);
	float drift = (0.24 + 0.54 * gust) * age;
	// Wind catches the loose upper fibres before the foot of the plume.
	origin.xz += wind_direction * wind_motion * (drift + (0.5 - UV.y) * life * (0.8 + gust));
	origin.y += 0.16 + age * (0.66 - life * 0.12);
	float width = mix(0.10, 0.42, life) * INSTANCE_CUSTOM.y;
	float height = mix(0.14, 0.34, life) * INSTANCE_CUSTOM.y;
	// Expired and unused pool slots draw no fragments.
	float live = float(age < 3.3 && INSTANCE_CUSTOM.y > 0.0 && MODEL_MATRIX[0].x != 0.0);
	MODELVIEW_MATRIX = mat4(vec4(width * live,0,0,0), vec4(0,height * live,0,0),
			vec4(0,0,1,0), VIEW_MATRIX * origin);
}

// A seeded value field cuts holes across the engraving. Sample in plume
// coordinates so the torn edges travel with the smoke.
float grain(vec2 cell) {
	vec3 h = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.x + h.y) * h.z);
}

float wash(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(grain(cell), grain(cell + vec2(1,0)), f.x),
			mix(grain(cell + vec2(0,1)), grain(cell + vec2(1,1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float rag = wash(p * vec2(2.7, 3.4) + vec2(seed, life * 0.7));
	float strand = p.x + 0.24 * sin(p.y * 2.8 + seed + life) + p.y * 0.23 + (rag - 0.5) * 0.24;
	vec2 envelope = vec2(strand * 1.30, p.y);
	float bank = 0.83 - dot(envelope, envelope) + (rag - 0.52) * 1.25;
	float hatch = sin(strand * 23.0 + seed + rag * 1.8);
	float cut = bank + 0.31 * hatch - 0.50 - 0.69 * life * life;
	float aa = max(fwidth(cut), 0.001);
	if (cut < -aa) { discard; }
	ALBEDO = mix(vec3(0.30,0.27,0.22), vec3(0.61,0.56,0.46), rag);
	ALPHA = smoothstep(-aa, aa, cut) * (1.0 - smoothstep(0.70, 1.0, life));
}
