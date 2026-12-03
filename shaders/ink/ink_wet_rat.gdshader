shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
#include "res://shaders/ink/ink_wet_rim.gdshaderinc"

global uniform float wind_time;
uniform sampler2D run_offsets : filter_nearest, repeat_disable;
uniform sampler2D body_field : filter_linear, repeat_enable, hint_default_black;
uniform float body_span = 128.0;
uniform float body_most = 0.5;

// The pose is shaders/swarm_rat_vat.gdshader's own.
void vertex() {
	if (!wet_at(MODEL_MATRIX[3].xz)) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	} else {
		float phase = fract(float(INSTANCE_ID) * 0.618033989);
		float tq = floor(wind_time * 12.0 + phase * 7.0) / 12.0;
		float frame = fract(tq * 2.25 + phase) * 16.0;
		vec3 encoded = textureLod(run_offsets, vec2(UV2.x, (floor(frame) + 0.5) / 16.0), 0.0).rgb;
		VERTEX += (encoded - 0.5) * 0.56 * clamp((COLOR.a - 0.25) / 0.75, 0.0, 1.0);
		float heap = textureLod(body_field, MODEL_MATRIX[3].xz / body_span, 0.0).r;
		VERTEX.y += heap * body_most / max(length(MODEL_MATRIX[1].xyz), 0.05);
		vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		view.z += 0.35 * heap;
		POSITION = PROJECTION_MATRIX * wet_hull(view, mat3(MODELVIEW_MATRIX) * NORMAL);
	}
}
