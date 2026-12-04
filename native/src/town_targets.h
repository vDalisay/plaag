#pragma once

#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/variant/callable.hpp>
#include <unordered_map>
#include "colony_sim.h"

namespace godot {
// Scene-side adapter. The sim still receives the same ordered pair of packed arrays.
class TownTargets : public RefCounted {
	GDCLASS(TownTargets, RefCounted)
	std::unordered_map<uint64_t, uint64_t> infections;
	PackedInt64Array handles;
	PackedVector3Array positions;

protected:
	static void _bind_methods();

public:
	void send(const Ref<ColonySim> &sim, const Array &people, const Callable &find_infection);
	void forget(int64_t id) { infections.erase(id); }
};
} // namespace godot
