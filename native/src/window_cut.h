#pragma once
#include <godot_cpp/classes/ref_counted.hpp>
namespace godot {
class WindowCut : public RefCounted {
	GDCLASS(WindowCut, RefCounted)
protected:
	static void _bind_methods();
public:
	static void apply(int64_t handle);
};
}
