shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, shadows_disabled;
#include "res://shaders/ink/ink_tide.gdshaderinc"

varying flat float gathered;

void vertex() {
	int k = INSTANCE_ID;
	gathered = crest[k].z;
	vec2 xy = vec2(-0.12, -0.19) + UV * vec2(1.32, 1.26);
	VERTEX = section(xy, k, VIEW_MATRIX);
	NORMAL = vec3(0.0, 0.0, 1.0);
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
}

void fragment() {
	vec4 cut = texture(block, UV);
	// The woodblock builds from the feet up as the last rats join.
	if (cut.a < 0.55 || 1.0 - UV.y > smoothstep(0.24, 0.89, gathered) || tide_window(VERTEX, VIEW_MATRIX)) {
		discard;
	}
	ALBEDO = cut.rgb;
}

