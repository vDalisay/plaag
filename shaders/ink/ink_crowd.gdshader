// One townsperson drawn many times: every pose of a role lives in two textures,
// and each MultiMesh instance picks its pose, Infection and blotch seed.
// INSTANCE_CUSTOM: x pose, y Infection 0..1, z seed.
shader_type spatial;
render_mode ambient_light_disabled, diffuse_lambert, specular_schlick_ggx;

#define CROWD_SURFACE
uniform sampler2D pose_points : filter_nearest, repeat_disable;
uniform sampler2D pose_normals : filter_nearest, repeat_disable;
uniform int pose_rows = 1;
uniform bool fixed_pose = false;

void crowd_pose(inout vec3 vertex, inout vec3 normal, int id, vec4 custom) {
	if (fixed_pose) {
		return;
	}
	int width = textureSize(pose_points, 0).x;
	ivec2 at = ivec2(id % width, int(custom.x + 0.5) * pose_rows + id / width);
	vertex = texelFetch(pose_points, at, 0).xyz;
	normal = texelFetch(pose_normals, at, 0).xyz;
}

#include "res://shaders/ink/ink_surface_shared.gdshaderinc"
