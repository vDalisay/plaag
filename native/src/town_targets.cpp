#include "town_targets.h"
#include "street_walk.h"
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void TownTargets::_bind_methods() {
	ClassDB::bind_static_method("TownTargets", D_METHOD("nearest_slot", "points", "at"), &TownTargets::nearest_slot);
	ClassDB::bind_method(D_METHOD("send", "sim", "people", "find_infection"), &TownTargets::send);
	ClassDB::bind_method(D_METHOD("matches", "ids", "positions"), &TownTargets::matches);
	ClassDB::bind_method(D_METHOD("forget", "id"), &TownTargets::forget);
}

void TownTargets::send(const Ref<ColonySim> &sim, const Array &people, const Callable &find_infection) {
	ERR_FAIL_COND(sim.is_null());
	const int size = people.size();
	handles.resize(size);
	positions.resize(size);
	auto *ids = handles.ptrw();
	auto *at = positions.ptrw();
	int n = 0;
	static const StringName is_dead("is_dead");
	for (int i = 0; i < size; ++i) {
		auto *person = Object::cast_to<Node3D>(people[i]);
		if (!person) continue;
		const uint64_t id = person->get_instance_id();
		const auto found = infections.find(id);
		Object *infection = found == infections.end() ? nullptr : ObjectDB::get_instance(found->second);
		if (!infection) {
			infection = find_infection.call(person);
			if (!infection) continue;
			infections[id] = infection->get_instance_id();
		}
		// The Crowd's own say so themselves; everyone else is asked.
		const auto *walker = Object::cast_to<StreetWalker>(person);
		if (walker ? walker->fallen : bool(infection->call(is_dead))) continue;
		ids[n] = id;
		at[n++] = person->get_global_position();
	}
	handles.resize(n);
	positions.resize(n);
	sim->set_townsfolk(handles, positions);
}

// Masked slots have an infinite position. Equal distances keep the first slot.
int TownTargets::nearest_slot(const PackedVector3Array &points, const Vector3 &at) {
	const Vector3 *v = points.ptr();
	const int n = points.size();
	int best = -1;
	float distance = INFINITY;
	for (int i = 0; i < n; ++i) {
		const float d = v[i].distance_squared_to(at);
		if (d < distance) {
			best = i;
			distance = d;
			if (d == 0) break;
		}
	}
	return best;
}
