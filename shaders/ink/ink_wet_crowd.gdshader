shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
#include "res://shaders/ink/ink_wet_rim.gdshaderinc"

uniform sampler2D pose_points : filter_nearest, repeat_disable;
uniform sampler2D pose_normals : filter_nearest, repeat_disable;
uniform int pose_rows = 1;

void vertex() {
	if (!wet_at(MODEL_MATRIX[3].xz)) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	} else {
		int across = textureSize(pose_points, 0).x;
		ivec2 at = ivec2(VERTEX_ID % across, int(INSTANCE_CUSTOM.x + 0.5) * pose_rows + VERTEX_ID / across);
		vec3 n = texelFetch(pose_normals, at, 0).xyz;
		vec4 view = MODELVIEW_MATRIX * vec4(texelFetch(pose_points, at, 0).xyz, 1.0);
		POSITION = PROJECTION_MATRIX * wet_hull(view, mat3(MODELVIEW_MATRIX) * n);
	}
}
