#pragma once

#include <vector>
#include <godot_cpp/classes/mesh_instance3d.hpp>
#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/multi_mesh_instance3d.hpp>
#include <godot_cpp/classes/ref_counted.hpp>

namespace godot {

// The copies of one shared part of the houses (wide_street.gd). Each piece keeps
// its own node, which says where it is and whether its house shows it.
class StreetCopies : public RefCounted {
	GDCLASS(StreetCopies, RefCounted)

	struct Copy {
		uint64_t part, parent;
		Transform3D transform;
		AABB bounds;
		Rect2 ground;
	};

	Ref<MultiMesh> mesh;
	MultiMeshInstance3D *node = nullptr;
	AABB local_bounds;
	std::vector<Copy> copies;
	PackedFloat32Array data;
	int capacity = 0;

	void place(Copy &copy, const Transform3D &xf) const;

protected:
	static void _bind_methods();

public:
	void setup(MultiMeshInstance3D *target, const AABB &part_bounds);
	void add(MeshInstance3D *part);
	void draw(const Rect2 &view);
	// Every piece draws itself again.
	void release();
	// Forgets pieces that are gone; true when none is left.
	bool prune();
};

} // namespace godot
