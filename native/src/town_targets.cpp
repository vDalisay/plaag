#include "town_targets.h"
#include "street_walk.h"
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void TownTargets::_bind_methods() {
	ClassDB::bind_method(D_METHOD("index_arms", "street", "indoors", "origin", "reach", "cap", "prey"), &TownTargets::index_arms);
	ClassDB::bind_method(D_METHOD("arm_cells"), &TownTargets::arm_cells);
	ClassDB::bind_method(D_METHOD("around", "pos", "radius", "out"), &TownTargets::around);
	ClassDB::bind_method(D_METHOD("nearest", "pos", "radius", "exclude", "budget"), &TownTargets::nearest);
	ClassDB::bind_method(D_METHOD("last_tests"), &TownTargets::last_tests);
	ClassDB::bind_method(D_METHOD("pulse", "pos", "radius", "power", "rate"), &TownTargets::pulse);
	ClassDB::bind_method(D_METHOD("sweep", "pos", "radius", "lead", "limit", "arms", "hit_budget", "test_budget", "power", "kind", "generation"), &TownTargets::sweep);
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
		Object *object = people[i];
		// StreetWalker already has our extension binding. Skip two ClassDB
		// lookups for the common case, retaining the engine cast for other hosts.
		auto *walker = dynamic_cast<StreetWalker *>(object);
		Node3D *person = walker ? walker : Object::cast_to<Node3D>(object);
		if (!person) continue;
		const uint64_t id = person->get_instance_id();
		const auto found = infections.find(id);
		Object *infection = found == infections.end() ? nullptr : (walker ? walker->meter : ObjectDB::get_instance(found->second));
		if (!infection) {
			infection = find_infection.call(person);
			if (!infection) continue;
			infections[id] = infection->get_instance_id();
		}
		// The Crowd's own say so themselves; everyone else is asked.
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

Node3D *TownTargets::Target::person() const {
	return static_cast<Node3D *>(ObjectDB::get_instance(id));
}

Object *TownTargets::Target::infection() const {
	if (auto *inf = ObjectDB::get_instance(meter)) return inf;
	static const NodePath path("Infection");
	auto *p = person();
	return p ? p->get_node_or_null(path) : nullptr;
}

void TownTargets::append_targets(const Array &people, const Vector3 &origin, double range_sq, int cap, Array &prey) {
	static const NodePath path("Infection");
	for (int i = 0; i < people.size() && int(targets.size()) < cap; ++i) {
		Object *object = people[i];
		auto *p = dynamic_cast<Node3D *>(object);
		if (!p) continue;
		const Vector3 at = p->get_global_position();
		if (origin.distance_squared_to(at) > range_sq) continue;
		const uint64_t id = p->get_instance_id();
		const auto found = infections.find(id);
		Object *meter = found == infections.end() ? nullptr : ObjectDB::get_instance(found->second);
		if (!meter) meter = p->get_node_or_null(path);
		targets.push_back({id, meter ? meter->get_instance_id() : 0,
				plaag::TargetGrid::cell(at.x), plaag::TargetGrid::cell(at.z)});
		prey.append(p);
	}
}

void TownTargets::index_arms(const Array &street, const Array &indoors, const Vector3 &origin, double reach, int cap, Array prey) {
	targets.clear();
	grid.clear();
	cells.clear();
	prey.clear();
	append_targets(street, origin, reach * reach, cap, prey);
	append_targets(indoors, origin, reach * reach, cap, prey);
	for (int i = int(targets.size()) - 1; i >= 0; --i) {
		grid.prepend(targets[i].x, targets[i].z, i);
	}
}

// Open Grave consumes keys in first-seen order and draws dice in that order.
Dictionary TownTargets::arm_cells() {
	if (cells.is_empty()) {
		for (const auto &t : targets) {
			const Vector2i cell(t.x, t.z);
			if (!cells.has(cell)) cells[cell] = Array();
			Array bucket = cells[cell];
			bucket.append(t.person());
		}
	}
	return cells;
}

template<class Visit>
void TownTargets::query(const Vector3 &pos, double radius, Visit visit) const {
	using plaag::TargetGrid;
	for (int x = TargetGrid::cell(pos.x - radius); x <= TargetGrid::cell(pos.x + radius); ++x) {
		for (int z = TargetGrid::cell(pos.z - radius); z <= TargetGrid::cell(pos.z + radius); ++z) {
			if (!grid.visit(x, z, [&](int i) { return visit(targets[i]); })) return;
		}
	}
}

Array TownTargets::around(const Vector3 &pos, double radius, Array out) const {
	out.clear();
	query(pos, radius, [&](const Target &t) {
		out.append(t.person());
		return true;
	});
	return out;
}

Node3D *TownTargets::nearest(const Vector3 &pos, double radius, int64_t exclude, int budget) {
	static const StringName dead("is_dead");
	double best = radius * radius;
	Node3D *result = nullptr;
	tested = 0;
	query(pos, radius, [&](const Target &t) {
		if (tested >= budget) return false;
		++tested;
		Node3D *p = t.person();
		if (p && t.id != uint64_t(exclude)) {
			const double gap = pos.distance_squared_to(p->get_global_position());
			if (gap <= best) {
				auto *meter = t.infection();
				if (meter && !bool(meter->call(dead))) {
					best = gap;
					result = p;
				}
			}
		}
		return true;
	});
	return result;
}

bool TownTargets::pulse(const Vector3 &pos, double radius, double power, double rate) const {
	static const StringName folk("townsfolk"), dead("is_dead"), catch_plague("catch_plague");
	bool reached = false;
	// Each callback can change the next victim. Only snapshot membership.
	query(pos, radius, [&](const Target &t) {
		Node3D *p = t.person();
		if (p && p->is_in_group(folk) && p->get_position().distance_squared_to(pos) <= radius * radius) {
			auto *meter = t.infection();
			if (meter && !bool(meter->call(dead))) {
				reached = true;
				meter->call(catch_plague, rate, power);
			}
		}
		return true;
	});
	return reached;
}

int TownTargets::sweep(const Vector3 &pos, double radius, const Vector3 &lead, double limit, Object *arms,
		int hit_budget, int test_budget, double power, const String &kind, int generation) const {
	static const StringName tests("tests"), hits("hits"), hit("_hit");
	ERR_FAIL_NULL_V(arms, 0);
	int checked = arms->get(tests), landed = arms->get(hits), struck = 0;
	query(pos, radius, [&](const Target &t) {
		if (checked >= test_budget || landed >= hit_budget) return false;
		++checked;
		if (auto *p = t.person()) {
			const Vector3 at = p->get_global_position();
			const double dx = double(at.x) - pos.x, dz = double(at.z) - pos.z;
			if (at.distance_squared_to(lead) <= limit * limit && dx * dx + dz * dz <= radius * radius) {
				++struck;
				// Re-entrant strikes share both budgets with their parent.
				arms->set(tests, checked);
				arms->call(hit, p, power, kind, generation);
				checked = arms->get(tests);
				landed = arms->get(hits);
			}
		}
		return true;
	});
	arms->set(tests, checked);
	return struck;
}
