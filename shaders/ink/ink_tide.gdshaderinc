// The Living Tide. Every rat of the Colony has a place on the wave; each is drawn
// on its way from where it really is in the street to that place, or on it. The
// wave's outline is a row of `prof`, cut anew twelve times a second.
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D ground : filter_nearest, repeat_disable;     // 64 wide: where each rat is
uniform sampler2D roofs : filter_linear, repeat_disable;       // metres the street stands up
uniform sampler2D prof : filter_linear, repeat_disable;        // along it: forward, up, tangent
uniform vec4 crest[3];          // how far ahead, how wide, how gathered (0..1), height
uniform vec2 share = vec2(1.0); // of the rats, up to the first crest and the second
uniform vec3 origin;
uniform vec2 heading = vec2(0.0, -1.0);
uniform vec2 roof_at;
uniform float roof_span = 96.0;
uniform float beat;             // seconds, in twelfths
uniform float flow;             // how far the rats have run along it
uniform float way = 1.0;        // -1 while they go back
uniform float adults = 1e6;
uniform float rat_size = 1.3;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 lead_at = vec3(1e6);
uniform float window_radius = 2.4;

const float LANE = 1.25;        // the furrows the rats run in

float tide_env(float u, int k) {
	float a = abs(2.0 * u - 1.0);
	return pow(max(0.0, 1.0 - a * a * a), 0.6) * (0.9 + 0.1 * sin(u * crest[k].y * 0.55 + float(k) * 2.1 + beat * 1.9));
}

float tide_roof(vec2 at) {
	return textureLod(roofs, (at - roof_at) / roof_span + 0.5, 0.0).r;
}

void tide_surface(vec2 uv, int k, out vec3 p, out vec3 t, out vec3 n) {
	vec4 s = textureLod(prof, vec2((uv.y * 23.0 + 0.5) / 24.0, (float(k) + 0.5) / 3.0), 0.0);
	float e = tide_env(uv.x, k);
	float a = abs(2.0 * uv.x - 1.0);
	vec3 f = vec3(heading.x, 0.0, heading.y);
	vec3 side = vec3(-heading.y, 0.0, heading.x);
	vec3 base = origin + side * (uv.x - 0.5) * crest[k].y + f * (crest[k].x - a * a * 0.13 * crest[k].y);
	float k_x = 0.35 + 0.65 * e;
	p = base + f * s.x * k_x;
	// What hangs over stands as high as the crest it hangs from.
	p.y = s.y * e + tide_roof(base.xz + f.xz * min(s.x, 0.4) * k_x);
	t = normalize(f * s.z + vec3(0.0, s.w, 0.0));
	n = normalize(vec3(0.0, s.z, 0.0) - f * s.w);
}

bool tide_window(vec3 at, vec4 frag, mat4 view) {
	vec3 eye = (view * vec4(lead_at, 1.0)).xyz;
	return at.z > eye.z + 0.35 && length(at.xy - eye.xy) < window_radius && mod(frag.x + frag.y, 9.0) > 1.6;
}