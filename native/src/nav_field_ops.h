#pragma once

#include <memory>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/rect2.hpp>

namespace godot {
// One immutable publication. Script readers share the same packed storage
// until a dynamic edit detaches it. BFS working memory stays per consumer.
struct NavGridData {
	Rect2 bounds;
	int cols, rows, flow_cols, flow_rows;
	PackedByteArray solid, flow;
	PackedFloat32Array x, z;

	explicit NavGridData(Rect2 rect);
	void allocate(bool closed);
};

class NavFieldOps : public RefCounted {
	GDCLASS(NavFieldOps, RefCounted)
	std::shared_ptr<const NavGridData> data;

protected:
	static void _bind_methods();

public:
	const std::shared_ptr<const NavGridData> &snapshot() const { return data; }
	void bake(Rect2 rect, const Array &blockers, double margin);
	void join_regions(Rect2 rect, const Array &regions);
	void publish(Rect2 rect, const PackedByteArray &solid, const PackedFloat32Array &x,
			const PackedFloat32Array &z, const PackedByteArray &flow);
	PackedByteArray solid() const { return data ? data->solid : PackedByteArray(); }
	PackedByteArray flow() const { return data ? data->flow : PackedByteArray(); }
	PackedFloat32Array push_x() const { return data ? data->x : PackedFloat32Array(); }
	PackedFloat32Array push_z() const { return data ? data->z : PackedFloat32Array(); }
};
} // namespace godot
