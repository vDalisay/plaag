// The river's glints on the Shire (scripts/modes/endless/shire/shire.gd): pale
// slivers running downstream on a ribbon laid along the river, in poses twelve a
// second (held under reduced motion), as bright as the window's light lets them.
// UV.x is metres along the river, UV.y across it (0..1).
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

#include "res://shaders/ink/shire_light.gdshaderinc"

uniform vec4 glint : source_color = vec4(0.486, 0.769, 0.714, 1.0);
uniform float motion = 1.0;
uniform float fps = 12.0;
// Metres a second downstream.
uniform float speed = 0.8;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = floor(TIME * fps) / fps * motion;
	float on = 0.0;
	// Three lanes, each its own run of slivers of uneven length and gap.
	for (int lane = 0; lane < 3; lane++) {
		float fl = float(lane);
		float u = UV.x - t * speed * (0.8 + 0.25 * fl) + fl * 5.3;
		float cell = 2.6 + fl * 0.7;
		float id = floor(u / cell);
		float h1 = ink_hash21(vec2(id, fl * 7.0 + 1.0));
		float h2 = ink_hash21(vec2(id, fl * 7.0 + 2.0));
		float h3 = ink_hash21(vec2(id, fl * 7.0 + 3.0));
		if (h3 < 0.3) {
			continue;
		}
		float len = cell * mix(0.3, 0.75, h1);
		float x = mod(u, cell) - h2 * (cell - len);
		float s = x / len;
		if (s < 0.0 || s > 1.0) {
			continue;
		}
		// Each a sliver: fat near its head, tapering to nothing.
		float fat = sin(pow(s, 0.6) * 3.14159);
		float mid = 0.2 + 0.3 * fl + (h1 - 0.5) * 0.08;
		float half_w = 0.05 * fat;
		on = max(on, step(abs(UV.y - mid), half_w));
	}
	float k = shire_light(world.xz, TIME, motion, fps);
	ALBEDO = glint.rgb * k;
	ALPHA = on;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
