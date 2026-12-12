#pragma once

#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>

namespace godot {
// One buffer per existing Crowd MultiMesh, in the renderer's row-major 3D layout.
class StreetPoseBuffer : public RefCounted {
	GDCLASS(StreetPoseBuffer, RefCounted)

	Ref<MultiMesh> mesh;
	PackedFloat32Array data;
	int stride = 0;
	int count = 0;
	bool changed = false;

protected:
	static void _bind_methods();

public:
	static int wheel(const Dictionary &pools, Dictionary counts, const PackedStringArray &running,
			int runs, int drawing, const Vector3 &at, const Vector3 &dir, float size, double turned);
	void setup(const Ref<MultiMesh> &target);
	void begin() { count = 0; }
	bool put(const Transform3D &xf, const Color &pose);
	int flush();
};
} // namespace godot

