// A printed leaf of the Perk picker. The knife's edge boils while the leaf is
// focused, the ink is a little starved along the grain, and the Colony's bites
// and the Reroll's rip are cut out of it.
shader_type canvas_item;

uniform vec2 box = vec2(284.0, 450.0);   // the texture in leaf units
uniform float boil = 0.0;                // how far the cut edge wanders
uniform float pose = 0.0;                // which drawing of the boil
uniform float shade = 1.0;
uniform float fade = 1.0;                // the whole leaf, for reduced motion
uniform float half_side = 0.0;           // -1 or 1 keeps one side of the rip
uniform int bite_count = 0;
uniform vec3 bites[28];                  // x, y, radius in leaf units
uniform float taint = 0.0;               // ink seeps in before the leaf tears
uniform float rot = 0.0;
uniform float burn = 0.0;                // Bonfire eats the leaf from below
uniform float invert = 0.0;              // one struck frame: ink for bone
const vec3 INK = vec3(0.098, 0.082, 0.071);
const vec3 BONE = vec3(1.0, 0.945, 0.812);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * box;
	vec2 w = vec2(noise(p * 0.11 + pose * 7.3), noise(p * 0.11 + 40.0 - pose * 5.1)) - 0.5;
	vec2 uv = UV + w * (0.5 + boil * smoothstep(278.0, 258.0, p.y)) / box;
	vec4 c = texture(TEXTURE, uv);
	// Starved ink: specks along the grain, and a faint grain over the bone.
	float lum = dot(c.rgb, vec3(0.333));
	float grain = noise(vec2(p.x * 0.75, p.y * 0.035 + 3.0));
	float patches = smoothstep(0.5, 0.8, noise(p * 0.022 + 9.0));
	float salt = step(0.80 - 0.10 * patches, noise(p * vec2(1.1, 0.42))) * smoothstep(0.35, 0.75, grain) * patches;
	if (lum < 0.5) {
		c.rgb = mix(c.rgb, BONE, salt * 0.20);
	} else {
		c.rgb = mix(c.rgb, INK, salt * 0.10);
	}
	if (invert > 0.5 && c.a > 0.0) {
		c.rgb = lum < 0.5 ? BONE : INK;
	}
	if (half_side != 0.0) {
		float cut = box.x * 0.5 + 26.0 * (noise(vec2(p.y * 0.028, 1.0)) - 0.5) + 13.0 * (noise(vec2(p.y * 0.16, 8.0)) - 0.5) + 4.0 * (noise(vec2(p.y * 0.7, 2.0)) - 0.5);
		float d = (p.x - cut) * half_side;
		if (d < 0.0) {
			c.a = 0.0;
		} else if (d < 3.6) {
			c.rgb = BONE;
		}
	}
	for (int i = 0; i < bite_count; i++) {
		vec2 q = p - bites[i].xy;
		float a = atan(q.y, q.x);
		float r = bites[i].z * (0.90 + 0.13 * abs(sin(a * 3.5 + float(i))));
		float d = length(q) - r;
		if (d < 0.0) {
			c.a = 0.0;
		} else if (d < 2.6) {
			c.rgb = BONE;
		}
	}
	if ((taint > 0.0 || rot > 0.0) && c.a > 0.0) {
		vec2 off = abs(uv - 0.5) * 2.0;
		float rim = max(off.x, off.y) * 0.75 + length(off) * 0.25;
		float mould = noise(p * 0.036 + 13.0) * 0.34 + noise(p * vec2(0.16, 0.08)) * 0.19;
		float torn = 1.62 - rim - mould - rot * 1.67 + 0.065 * grain;
		float stain = 1.0 - smoothstep(0.14, 0.46, torn + 0.42 * (1.0 - taint));
		float fibre = step(0.57, grain) * 0.085;
		vec3 red = mix(vec3(0.23, 0.01, 0.035), vec3(0.85, 0.085, 0.105), clamp(lum + fibre, 0.0, 1.0));
		c.rgb = mix(c.rgb, red, stain);
		if (rot > 0.0 && torn < 0.085) {
			c.rgb = torn < 0.035 + fibre * 0.27 ? INK : vec3(0.86, 0.075, 0.115);
		}
		c.a *= smoothstep(0.0, 0.022, torn) * (1.0 - smoothstep(0.84, 1.0, rot));
	}
	if (burn > 0.0) {
		float teeth = abs(fract(uv.x * 6.0 + 0.23) - 0.5) * 0.15
			+ 0.14 * noise(vec2(uv.x * 8.0, burn * 4.0));
		float edge = 1.20 - burn * 1.48 - teeth - uv.y;
		if (edge < 0.0) {
			c.a = 0.0;
		} else if (edge < 0.015) {
			c.rgb = BONE;
		} else if (edge < 0.047) {
			c.rgb = vec3(0.67, 0.13, 0.08);
		} else if (edge < 0.067) {
			c.rgb = INK;
		}
	}
	c.rgb *= shade;
	c.a *= fade;
	COLOR = c;
}
