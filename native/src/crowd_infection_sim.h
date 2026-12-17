#pragma once

#include <godot_cpp/classes/node.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <vector>

namespace godot {
// One slot per permanent Crowd child, in tree order (not recruitment order).
// A retired slot may be renewed by a signal in the middle of this loop.
class CrowdInfectionSim : public RefCounted {
	GDCLASS(CrowdInfectionSim, RefCounted)
	struct Slot {
		uint64_t meter = 0, enabled_at = 0;
		double rate = 0;
	};
	std::vector<Slot> slots;
	uint64_t strikes_id = 0;

protected:
	static void _bind_methods();

public:
	void set_strikes(Node *arms) { strikes_id = arms ? arms->get_instance_id() : 0; }
	void schedule(int order, Node *meter, double rate);
	void suspend(int order);
	int advance(double delta);
};
} // namespace godot
