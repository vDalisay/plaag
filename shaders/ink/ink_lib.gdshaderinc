// Shared helpers for the concept-sheet ink look (docs/adr/0002).
// Palette swatches (display sRGB) live in docs/dev/ink_model_contract.md.

float ink_hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float ink_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = ink_hash21(i);
	float b = ink_hash21(i + vec2(1.0, 0.0));
	float c = ink_hash21(i + vec2(0.0, 1.0));
	float d = ink_hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float ink_fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * ink_noise(p);
		p = p * 2.07 + vec2(13.1, 7.3);
		amp *= 0.5;
	}
	return v;
}

// Anti-aliased parallel pen lines along coordinate `d` (in the same units as `spacing`).
// Returns 1 on a line, 0 between lines.
float ink_lines(float d, float spacing, float width) {
	float aa = max(fwidth(d), 1e-4);
	float f = abs(fract(d / spacing) - 0.5) * spacing;
	return 1.0 - smoothstep(width * 0.5 - aa, width * 0.5 + aa, f);
}

vec3 ink_srgb_to_linear(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), greaterThan(c, vec3(0.04045)));
}
