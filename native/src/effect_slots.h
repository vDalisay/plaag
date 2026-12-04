#pragma once

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>

namespace godot {
// All full effect pools recycle the first slot with the greatest age/life.
class EffectSlots : public RefCounted {
	GDCLASS(EffectSlots, RefCounted)

protected:
	static void _bind_methods();

public:
	static int oldest(const PackedFloat32Array &ages, const PackedFloat32Array &lives, int count);
};
} // namespace godot
