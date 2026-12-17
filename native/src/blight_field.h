#pragma once

#include "colony_sim.h"
#include "street_pose_buffer.h"
#include <godot_cpp/classes/random_number_generator.hpp>

namespace godot {
// Physics slots and the short flight to a follower's mouth are independent.
// The drop stream and all Blight payouts still belong to blight_motes.gd.
class BlightField : public RefCounted {
	GDCLASS(BlightField, RefCounted)
	struct Mote {
		Vector3 pos, vel;
		double amount, phase, age = 0;
		bool pulled = false;
	};
	struct Flight {
		Vector3 from, to;
		double size, age = 0;
	};
	std::vector<Mote> motes;
	std::vector<Flight> flights;
	std::vector<int> slots;
	PackedVector3Array points;
	Ref<MultiMesh> mesh;
	Ref<StreetPoseBuffer> upload;
	PackedColorArray inks;
	void fly(const Mote &m, Vector3 mouth);
	void draw(int64_t tick, bool calm);

protected:
	static void _bind_methods();

public:
	int64_t dropped_count = 0;
	double dropped_value = 0.0;
	int64_t merged_count = 0;
	int64_t get_dropped_count() const { return dropped_count; }
	void set_dropped_count(int64_t v) { dropped_count = v; }
	double get_dropped_value() const { return dropped_value; }
	void set_dropped_value(double v) { dropped_value = v; }
	int64_t get_merged_count() const { return merged_count; }
	void set_merged_count(int64_t v) { merged_count = v; }

	void setup(const Ref<MultiMesh> &target, const PackedColorArray &colors);
	bool drop(Vector3 pos, Vector3 vel, double amount, double phase);
	void drop_kill(Vector3 at, double amount, const Ref<NavFieldOps> &nav, const Ref<RandomNumberGenerator> &dice);
	int count() const { return int(motes.size()); }
	void pull_all();
	int advance(double delta, double magnet, Vector3 lead, const Ref<ColonySim> &sim,
			const Ref<NavFieldOps> &nav, int64_t tick, bool calm, const Callable &collect);
};
} // namespace godot
