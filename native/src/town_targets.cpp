#include "town_targets.h"
#include "colony_sim.h"
#include "street_walk.h"
#include "infection_core.h"
#include "street_strikes.h"
#include <chrono>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void TownTargets::_bind_methods() {
	ClassDB::bind_method(D_METHOD("set_strikes", "arms"), &TownTargets::set_strikes);
	ClassDB::bind_method(D_METHOD("index_arms", "street", "indoors", "origin", "reach", "cap", "prey"), &TownTargets::index_arms);
	ClassDB::bind_method(D_METHOD("arm_cells"), &TownTargets::arm_cells);
	ClassDB::bind_method(D_METHOD("around", "pos", "radius", "out"), &TownTargets::around);
	ClassDB::bind_method(D_METHOD("nearest", "pos", "radius", "exclude", "budget"), &TownTargets::nearest);
	ClassDB::bind_method(D_METHOD("last_tests"), &TownTargets::last_tests);
	ClassDB::bind_method(D_METHOD("tick_areas", "effects", "lead", "areas", "now", "budget", "measure"), &TownTargets::tick_areas);
	ClassDB::bind_method(D_METHOD("pulse_hits"), &TownTargets::pulse_hits);
	ClassDB::bind_method(D_METHOD("pulse", "pos", "radius", "power", "rate"), &TownTargets::pulse);
	ClassDB::bind_method(D_METHOD("sweep", "pos", "radius", "lead", "limit", "arms", "hit_budget", "test_budget", "power", "kind", "generation"), &TownTargets::sweep);
	ClassDB::bind_static_method("TownTargets", D_METHOD("nearest_slot", "points", "at"), &TownTargets::nearest_slot);
	ClassDB::bind_method(D_METHOD("sample", "people", "find_infection"), &TownTargets::sample);
	ClassDB::bind_method(D_METHOD("sample_corpses", "tree", "taken", "turn"), &TownTargets::sample_corpses);
	ClassDB::bind_method(D_METHOD("clear_corpses"), &TownTargets::clear_corpses);
	ClassDB::bind_method(D_METHOD("find_corpse", "tree", "position", "radius"), &TownTargets::find_corpse);
	ClassDB::bind_method(D_METHOD("apply_bites", "colony", "events", "meters"), &TownTargets::apply_bites);
	ClassDB::bind_method(D_METHOD("matches", "ids", "positions"), &TownTargets::matches);
	ClassDB::bind_method(D_METHOD("forget", "id"), &TownTargets::forget);
}

void TownTargets::sample(const Array &people, const Callable &find_infection) {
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
		if (walker) {
			if (walker->fallen) continue;
		} else {
			auto *core = dynamic_cast<InfectionCore *>(infection);
			if (core ? core->_dead : bool(infection->call(is_dead))) continue;
		}
		ids[n] = id;
		at[n++] = person->get_global_position();
	}
	handles.resize(n);
	positions.resize(n);
}

void TownTargets::submit(ColonySim *sim) {
	sim->set_townsfolk(handles, positions);
	if (send_meals) {
		sim->set_corpses(meals, places, left, maximum);
		send_meals = false;
	}
}

void TownTargets::refresh_bodies(SceneTree *tree) {
	static const StringName group("corpses");
	bool refresh = tree->get_node_count_in_group(group) != bodies.size();
	for (int i = 0; !refresh && i < bodies.size(); ++i) {
		auto *node = static_cast<Node3D *>(bodies[i].get_validated_object());
		refresh = !node || !node->is_inside_tree() || !node->is_in_group(group);
	}
	if (!refresh) return;
	const auto members = tree->get_nodes_in_group(group);
	bodies.clear();
	for (int i = 0; i < members.size(); ++i) {
		if (auto *node = Object::cast_to<Node3D>(members[i])) bodies.push_back(node);
	}
}

static int portions(Node3D *node) {
	static const StringName key("meals_left");
	const Variant value = node->get(key);
	return value.get_type() == Variant::INT ? int(value) : int(node->get_meta(key, 3));
}

Node3D *TownTargets::find_corpse(SceneTree *tree, Vector3 pos, double radius) {
	ERR_FAIL_NULL_V(tree, nullptr);
	refresh_bodies(tree);
	Node3D *best = nullptr;
	static const StringName feast("boss_feast");
	const double reach = radius * radius;
	double closest = reach;
	bool found_feast = false;
	for (int i = 0; i < bodies.size(); ++i) {
		auto *node = static_cast<Node3D *>(static_cast<Object *>(bodies[i]));
		if (portions(node) <= 0) continue;
		const Vector3 d = node->get_global_position() - pos;
		const double dist = double(d.x) * d.x + double(d.z) * d.z;
		if (dist > reach) continue;
		const bool boss = node->is_in_group(feast);
		if (boss != found_feast ? boss : dist <= closest) {
			found_feast = boss;
			closest = dist;
			best = node;
		}
	}
	return best;
}

void TownTargets::clear_corpses() {
	meals.clear();
	places.clear();
	left.clear();
	maximum.clear();
	send_meals = true;
}

void TownTargets::sample_corpses(SceneTree *tree, Node3D *taken, int turn) {
	ERR_FAIL_NULL(tree);
	static const StringName max_meals("max_meals");
	refresh_bodies(tree);
	const int count = bodies.size();
	meals.resize(count);
	places.resize(count);
	left.resize(count);
	maximum.resize(count);
	int n = 0;
	for (int i = 0; i < count; ++i) {
		auto *node = static_cast<Node3D *>(static_cast<Object *>(bodies[i]));
		if (node == taken) continue;
		const Variant limit = node->get(max_meals);
		meals.set(n, node->get_instance_id());
		places.set(n, node->get_global_position());
		left.set(n, portions(node));
		maximum.set(n, limit.get_type() == Variant::INT ? std::max(1, int(limit)) : 3);
		++n;
	}
	meals.resize(n);
	places.resize(n);
	left.resize(n);
	maximum.resize(n);
	if (turn >= 0 && n > 4) {
		auto *pos = places.ptrw();
		for (int i = 0; i < n; ++i) {
			if (i % 3 != turn) pos[i].x += 1e5f;
		}
	}
	send_meals = true;
}

// flush_events detached this batch before its first callback. A bite may
// synchronously kill its target, change stats or cause a nested flush.
void TownTargets::apply_bites(Object *colony, const Dictionary &ev, const Dictionary &meters) {
	ERR_FAIL_NULL(colony);
	static const StringName is_dead("is_dead"), bite("bite"), bit_grown("bit_grown"), landed("_landed");
	auto *arms = dynamic_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));
	const PackedInt64Array folk = ev["bite_folk"];
	const PackedVector3Array at = ev["bite_at"], dirs = ev["bite_dir"];
	const PackedByteArray breeds = ev["bite_breed"], grown = ev["bite_grown"];
	const double chunk = ev["bite_chunk"], rate = ev["bite_rate"];
	ERR_FAIL_COND(at.size() != folk.size() || dirs.size() != folk.size());
	for (int i = 0; i < folk.size(); ++i) {
		Object *inf = meters.get(folk[i], Variant()).get_validated_object();
		if (!inf) continue;
		auto *core = dynamic_cast<InfectionCore *>(inf);
		if (core ? core->_dead : bool(inf->call(is_dead))) continue;
		const int breed = i < breeds.size() ? breeds[i] : 0;
		const int size = i < grown.size() ? grown[i] : 0;
		const PackedFloat32Array power = colony->get("breed_bite");
		ERR_CONTINUE(breed >= power.size());
		colony->set(bit_grown, size);
		const double amount = chunk * power[breed] * (1.0 + double(colony->get("grown_bite")) * size);
		if (arms) arms->bite_host(dynamic_cast<Node3D *>(static_cast<Node *>(inf)->get_parent()), inf, amount, rate);
		else inf->call(bite, amount, rate);
		colony->call(landed, breed, folk[i], at[i], dirs[i], amount);
	}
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
				if (meter) {
					auto *core = dynamic_cast<InfectionCore *>(meter);
					if (!(core ? core->_dead : bool(meter->call(dead)))) {
						best = gap;
						result = p;
					}
				}
			}
		}
		return true;
	});
	return result;
}

bool TownTargets::pulse(const Vector3 &pos, double radius, double power, double rate) {
	// Direct blows can own a live toss/chain counter (Swollen Dead).
	return visit_pulse(pos, radius, power, rate, false);
}

bool TownTargets::visit_pulse(const Vector3 &pos, double radius, double power, double rate, bool area) {
	static const StringName folk("townsfolk"), dead("_dead"), fallback("catch_plague");
	auto *arms = dynamic_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));
	int reached = 0;
	const double r2 = radius * radius;
	// Each callback can change the next victim. Only snapshot membership.
	query(pos, radius, [&](const Target &t) {
		Node3D *p = t.person();
		if (!p) return true;
		auto *walker = dynamic_cast<StreetWalker *>(p);
		const bool is_folk = walker ? walker->is_townsfolk : p->is_in_group(folk);
		if (is_folk && p->get_position().distance_squared_to(pos) <= r2) {
			Object *meter = walker ? walker->meter : t.infection();
			if (!meter) return true;
			auto *core = walker ? walker->core : dynamic_cast<InfectionCore *>(meter);
			if (!(core ? core->_dead : bool(meter->get(dead)))) {
				++reached;
				if (arms) arms->plague(p, meter, rate, power, area);
				else meter->call(fallback, rate, power);
			}
		}
		return true;
	});
	reached_count = reached;
	return reached > 0;
}

PackedInt64Array TownTargets::tick_areas(Object *effects, Object *lead, Array areas, double now, int budget, bool measure) {
	PackedInt64Array totals;
	auto *arms = dynamic_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));
	ERR_FAIL_COND_V(!effects || !arms || !lead, totals);
	static const StringName draw("_area_marks"), dead("is_dead"), health("health"), maximum("max_health");
	using Clock = std::chrono::steady_clock;
	int64_t us = 0, calls = 0, hits = 0;
	// Reverse the original extent. Deaths can append areas during a pulse,
	// with their own due rolls, but none joins this traversal.
	for (int i = areas.size() - 1; i >= 0 && budget > 0; --i) {
		Dictionary area = areas[i];
		if (double(area["due"]) > now) continue;
		--budget;
		area["due"] = now + 1.0;
		if (area.has("burst") || bool(area.get("litter", false)) || bool(area.get("ring", false)) || bool(area.get("cloud", false))) {
			effects->call(draw, area);
		}
		arms->depth = area["depth"];
		Clock::time_point start;
		if (measure) start = Clock::now();
		const bool reached = visit_pulse(area["pos"], area["radius"], area["power"], 0, true);
		if (measure) {
			us += std::chrono::duration_cast<std::chrono::microseconds>(Clock::now() - start).count();
			++calls;
			hits += reached_count;
		}
		arms->depth = 0;
		if (reached && area.erase("mend") && !bool(lead->get(dead))) {
			lead->set(health, std::min(double(lead->get(maximum)), double(lead->get(health)) + 1.0));
		}
		area["radius"] = double(area["radius"]) + double(area.get("spread", 0));
		const int64_t life = int64_t(area["life"]) - 1;
		area["life"] = life;
		if (life <= 0) areas.remove_at(i);
	}
	if (measure) {
		totals.push_back(us);
		totals.push_back(calls);
		totals.push_back(hits);
	}
	return totals;
}

int TownTargets::sweep(const Vector3 &pos, double radius, const Vector3 &lead, double limit, Object *arms,
		int hit_budget, int test_budget, double power, const String &kind, int generation) const {
	auto *live = dynamic_cast<StreetStrikes *>(arms);
	ERR_FAIL_NULL_V(live, 0);
	int struck = 0;
	query(pos, radius, [&](const Target &t) {
		if (live->tests >= test_budget || live->hits >= hit_budget) return false;
		++live->tests;
		if (auto *p = t.person()) {
			const Vector3 at = p->get_global_position();
			const double dx = double(at.x) - pos.x, dz = double(at.z) - pos.z;
			if (at.distance_squared_to(lead) <= limit * limit && dx * dx + dz * dz <= radius * radius) {
				// Siege and impact feedback count every geometric intersection,
				// including stale/dead slots which consume no hit budget.
				++struck;
				live->land(p, power, kind, generation, hit_budget, true);
			}
		}
		return true;
	});
	return struck;
}
