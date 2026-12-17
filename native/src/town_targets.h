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

public:
	enum AreaFlags : uint8_t {
		AREA_BURST = 1,
		AREA_LITTER = 2,
		AREA_RING = 4,
		AREA_CLOUD = 8,
		AREA_MEND = 16,
	};
	struct PlagueArea {
		Vector3 pos;
		double radius = 0.0, power = 0.0, due = 0.0, spread = 0.0;
		int64_t depth = 0, life = 1;
		uint8_t flags = 0;
		String form;
	};
	std::vector<PlagueArea> native_areas;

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
	void queue_area_native(Vector3 pos, double radius, double power, int64_t life, double spread,
			uint8_t flags, const String &form, int64_t arms_depth, double clock, double might, double lasting);
	void queue_area_dict(const Dictionary &area, int64_t arms_depth, double clock, double might, double lasting);
	void withdraw_areas_form(const String &form);
	int areas_count() const { return int(native_areas.size()); }
	PackedInt64Array tick_areas_native(Object *effects, Object *lead, double now, int budget, bool measure);
	PackedInt64Array tick_areas(Object *effects, Object *lead, Array areas, double now, int budget, bool measure);
	int sweep(const Vector3 &pos, double radius, const Vector3 &lead, double limit, Object *arms,
			int hit_budget, int test_budget, double power, const String &kind, int generation) const;
	static int nearest_slot(const PackedVector3Array &points, const Vector3 &at);
	void sample(const Array &people, const Callable &find_infection);
	void sample_tree(SceneTree *tree, const Callable &find_infection);
	PackedInt64Array select_surge_targets(SceneTree *tree, const Vector3 &center, double surge_range,
			double swarm_enter, double surge_keep, int max_targets, Array surge_targets);
	void sample_corpses(SceneTree *tree, Node3D *taken, int turn);
	void clear_corpses();
	Node3D *find_corpse(SceneTree *tree, Vector3 pos, double radius);
	void submit(ColonySim *sim);
	void apply_bites(Object *colony, const Dictionary &events, const Dictionary &meters);
	bool matches(const PackedInt64Array &ids, const PackedVector3Array &at) const {
		return handles == ids && positions == at;
	}
	void forget(int64_t id);
};
} // namespace godot
