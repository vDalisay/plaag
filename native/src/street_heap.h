#pragma once

#include <vector>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/vector3.hpp>

namespace godot {
// CPU half of BodyField. Keep the sum at float32 precision. The rendered
// heights and the Lead Rat both read the same quantised, wrapping map.
class StreetHeap : public RefCounted {
	GDCLASS(StreetHeap, RefCounted)
	PackedFloat32Array sum;
	mutable PackedByteArray pixels;
	mutable std::vector<int> dirty_cells;
	mutable std::vector<uint8_t> dirty_mask;
	int cells = 0, reach = 0;
	double width = 0, inv_width = 0, radius = 0, radius_sq = 0, inv_radius = 0;
	bool dirty = false;
	int wrap(int p) const {
		const int q = p % cells;
		return q < 0 ? q + cells : q;
	}

protected:
	static void _bind_methods();

public:
	void setup_heap(int size, double cell, double stamp_radius);
	void stamp(Vector3 at, double amount);
	void stamp_pair(Vector3 a, Vector3 b, double amount);
	void flush_pixels() const;
	double depth(Vector3 at) const;
	double sample_height(int x, int z) const;
	bool heap_dirty() const { return dirty; }
	PackedByteArray heap_bytes() {
		flush_pixels();
		dirty = false;
		return pixels;
	}
};
} // namespace godot
