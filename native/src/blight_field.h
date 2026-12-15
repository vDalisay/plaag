#pragma once

#include "colony_sim.h"
#include "street_pose_buffer.h"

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
	void setup(const Ref<MultiMesh> &target, const PackedColorArray &colors);
	bool drop(Vector3 pos, Vector3 vel, double amount, double phase);
	int count() const { return int(motes.size()); }
	void pull_all();
	int advance(double delta, double magnet, Vector3 lead, const Ref<ColonySim> &sim,
			const Ref<NavFieldOps> &nav, int64_t tick, bool calm, const Callable &collect);
};
} // namespace godot
