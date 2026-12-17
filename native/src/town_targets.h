#pragma once

#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/variant/callable.hpp>
#include <unordered_map>
#include <godot_cpp/classes/scene_tree.hpp>
#include <godot_cpp/variant/typed_array.hpp>
class ColonySim;
#include "target_grid.h"

namespace godot {
// Scene-side target snapshots. The sim receives the same ordered pair of packed arrays.
class TownTargets : public RefCounted {
	GDCLASS(TownTargets, RefCounted)
	std::unordered_map<uint64_t, uint64_t> infections;
	PackedInt64Array handles;
	PackedVector3Array positions;
	// Cached group order, not a population count. Pool reuse can replace any
	// member without changing the count. Sample meal counts and positions live.
	TypedArray<Node3D> bodies;
	PackedInt64Array meals;
	PackedVector3Array places;
	PackedInt32Array left, maximum;
	bool send_meals = false;
	void refresh_bodies(SceneTree *tree);
	bool visit_pulse(const Vector3 &pos, double radius, double power, double rate, bool area);

	// Arms samples in process order, with a reach, a cap and optional indoor
	// targets. Never let a Colony physics snapshot replace this membership.
	struct Target {
		uint64_t id, meter;
		int x, z;
		Node3D *person() const;
		Object *infection() const;
	};
	std::vector<Target> targets;
	plaag::TargetGrid grid;
	Dictionary cells;
	int tested = 0;
	int reached_count = 0;
	uint64_t strikes_id = 0;
	void append_targets(const Array &people, const Vector3 &origin, double range_sq, int cap, Array &prey);
	template<class Visit> void query(const Vector3 &pos, double radius, Visit visit) const;

protected:
	static void _bind_methods();

public:
	void set_strikes(Node *arms) { strikes_id = arms ? arms->get_instance_id() : 0; }
	void index_arms(const Array &street, const Array &indoors, const Vector3 &origin, double reach, int cap, Array prey);
	Dictionary arm_cells();
	Array around(const Vector3 &pos, double radius, Array out) const;
	Node3D *nearest(const Vector3 &pos, double radius, int64_t exclude, int budget);
	int last_tests() const { return tested; }
	bool pulse(const Vector3 &pos, double radius, double power, double rate);
	int pulse_hits() const { return reached_count; }
	PackedInt64Array tick_areas(Object *effects, Object *lead, Array areas, double now, int budget, bool measure);
	int sweep(const Vector3 &pos, double radius, const Vector3 &lead, double limit, Object *arms,
			int hit_budget, int test_budget, double power, const String &kind, int generation) const;
	static int nearest_slot(const PackedVector3Array &points, const Vector3 &at);
	void sample(const Array &people, const Callable &find_infection);
	void sample_corpses(SceneTree *tree, Node3D *taken, int turn);
	void clear_corpses();
	Node3D *find_corpse(SceneTree *tree, Vector3 pos, double radius);
	void submit(ColonySim *sim);
	void apply_bites(Object *colony, const Dictionary &events, const Dictionary &meters);
	bool matches(const PackedInt64Array &ids, const PackedVector3Array &at) const {
		return handles == ids && positions == at;
	}
	void forget(int64_t id) { infections.erase(id); }
};
} // namespace godot
