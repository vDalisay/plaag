#include "town_targets.h"
#include "colony_sim.h"
#include "street_walk.h"
#include "street_death_queue.h"
#include "infection_core.h"
#include "street_strikes.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

using namespace godot;

void TownTargets::_bind_methods() {
	ClassDB::bind_method(D_METHOD("set_strikes", "arms"), &TownTargets::set_strikes);
	ClassDB::bind_method(D_METHOD("index_arms", "street", "indoors", "origin", "reach", "cap", "prey"), &TownTargets::index_arms);
	ClassDB::bind_method(D_METHOD("arm_cells"), &TownTargets::arm_cells);
	ClassDB::bind_method(D_METHOD("around", "pos", "radius", "out"), &TownTargets::around);
	ClassDB::bind_method(D_METHOD("nearest", "pos", "radius", "exclude", "budget"), &TownTargets::nearest);
	ClassDB::bind_method(D_METHOD("last_tests"), &TownTargets::last_tests);
	ClassDB::bind_method(D_METHOD("queue_area_dict", "area", "arms_depth", "clock", "might", "lasting"), &TownTargets::queue_area_dict);
	ClassDB::bind_method(D_METHOD("withdraw_areas_form", "form"), &TownTargets::withdraw_areas_form);
	ClassDB::bind_method(D_METHOD("areas_count"), &TownTargets::areas_count);
	ClassDB::bind_method(D_METHOD("tick_areas_native", "effects", "lead", "now", "budget", "measure"), &TownTargets::tick_areas_native);
	ClassDB::bind_method(D_METHOD("tick_areas", "effects", "lead", "areas", "now", "budget", "measure"), &TownTargets::tick_areas);
	ClassDB::bind_method(D_METHOD("pulse_hits"), &TownTargets::pulse_hits);
	ClassDB::bind_method(D_METHOD("pulse", "pos", "radius", "power", "rate"), &TownTargets::pulse);
	ClassDB::bind_method(D_METHOD("sweep", "pos", "radius", "lead", "limit", "arms", "hit_budget", "test_budget", "power", "kind", "generation"), &TownTargets::sweep);
	ClassDB::bind_static_method("TownTargets", D_METHOD("nearest_slot", "points", "at"), &TownTargets::nearest_slot);
	ClassDB::bind_method(D_METHOD("sample", "people", "find_infection"), &TownTargets::sample);
	ClassDB::bind_method(D_METHOD("sample_tree", "tree", "find_infection"), &TownTargets::sample_tree);
	ClassDB::bind_method(D_METHOD("select_surge_targets", "tree", "center", "surge_range", "swarm_enter", "surge_keep", "max_targets", "surge_targets"), &TownTargets::select_surge_targets);
	ClassDB::bind_method(D_METHOD("sample_corpses", "tree", "taken", "turn"), &TownTargets::sample_corpses);
	ClassDB::bind_method(D_METHOD("clear_corpses"), &TownTargets::clear_corpses);
	ClassDB::bind_method(D_METHOD("find_corpse", "tree", "position", "radius"), &TownTargets::find_corpse);
	ClassDB::bind_method(D_METHOD("apply_bites", "colony", "events", "meters"), &TownTargets::apply_bites);
	ClassDB::bind_method(D_METHOD("matches", "ids", "positions"), &TownTargets::matches);
	ClassDB::bind_method(D_METHOD("forget", "id"), &TownTargets::forget);
}

void TownTargets::forget(int64_t id) {
	infections.erase(id);
	if (auto *w = dynamic_cast<StreetWalker *>(ObjectDB::get_instance(id))) {
		if (w->targets_owner == get_instance_id()) {
			w->targets_owner = 0;
		}
	}
}

void TownTargets::sample_tree(SceneTree *tree, const Callable &find_infection) {
	ERR_FAIL_NULL(tree);
	static const StringName folk_sn("townsfolk");
	sample(tree->get_nodes_in_group(folk_sn), find_infection);
}

void TownTargets::sample(const Array &people, const Callable &find_infection) {
	const int size = people.size();
	handles.resize(size);
	positions.resize(size);
	auto *ids = handles.ptrw();
	auto *at = positions.ptrw();
	int n = 0;
	const uint64_t my_id = get_instance_id();
	static const StringName is_dead("is_dead");
	for (int i = 0; i < size; ++i) {
		Object *object = people[i];
		// StreetWalker already has our extension binding. Skip two ClassDB
		// lookups for the common case, retaining the engine cast for other hosts.
		auto *walker = dynamic_cast<StreetWalker *>(object);
		if (walker && walker->targets_owner == my_id && walker->meter) {
			if (walker->fallen) continue;
			ids[n] = walker->get_instance_id();
			at[n++] = walker->crowd_watched ? walker->get_position() : walker->get_global_position();
			continue;
		}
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
		if (walker) {
			walker->targets_owner = my_id;
			if (walker->fallen) continue;
		} else {
			auto *core = dynamic_cast<InfectionCore *>(infection);
			if (core ? core->_dead : bool(infection->call(is_dead))) continue;
		}
		ids[n] = id;
		at[n++] = (walker && walker->crowd_watched) ? walker->get_position() : person->get_global_position();
	}
	handles.resize(n);
	positions.resize(n);
}

PackedInt64Array TownTargets::select_surge_targets(SceneTree *tree, const Vector3 &center,
		double surge_range, double swarm_enter, double surge_keep, int max_targets, Array surge_targets) {
	PackedInt64Array slots;
	ERR_FAIL_NULL_V(tree, slots);
	static const StringName folk_sn("townsfolk"), ext_sn("exterminator"), is_dead_sn("is_dead");
	static const NodePath inf_path("Infection");

	auto swarm_alive = [&](Node3D *t, StreetWalker *walker) -> bool {
		if (!t || !t->is_inside_tree()) return false;
		if (walker) {
			if (walker->core) return !walker->core->_dead;
			return walker->meter && !bool(walker->meter->call(is_dead_sn));
		}
		const uint64_t id = t->get_instance_id();
		const auto found = infections.find(id);
		Object *inf = found != infections.end() ? ObjectDB::get_instance(found->second) : nullptr;
		if (!inf) inf = t->get_node_or_null(inf_path);
		if (!inf) return false;
		auto *core = dynamic_cast<InfectionCore *>(inf);
		return core ? !core->_dead : !bool(inf->call(is_dead_sn));
	};

	auto flat_pos = [](Node3D *t, StreetWalker *walker) -> Vector3 {
		const Vector3 gp = (walker && walker->crowd_watched) ? walker->get_position() : t->get_global_position();
		return Vector3(gp.x, 0.0f, gp.z);
	};

	auto reach_of = [&](Node3D *t, StreetWalker *walker) -> double {
		if (walker) return surge_range;
		return t->is_in_group(ext_sn) ? std::max(surge_range, swarm_enter) : surge_range;
	};

	const Vector3 p(center.x, 0.0f, center.z);
	std::vector<uint64_t> existing;
	const int cur_size = surge_targets.size();
	existing.reserve(cur_size);
	int free_slots = max_targets - cur_size;
	for (int k = 0; k < cur_size; ++k) {
		Object *obj = surge_targets[k].get_validated_object();
		auto *t = Object::cast_to<Node3D>(obj);
		if (!t) {
			if (surge_targets[k].get_type() != Variant::NIL) surge_targets[k] = Variant();
			++free_slots;
			continue;
		}
		auto *walker = dynamic_cast<StreetWalker *>(t);
		const double reach = reach_of(t, walker);
		if (!swarm_alive(t, walker) || double(p.distance_to(flat_pos(t, walker))) > reach * surge_keep) {
			surge_targets[k] = Variant();
			++free_slots;
		} else {
			existing.push_back(t->get_instance_id());
		}
	}

	if (free_slots > 0) {
		struct Cand {
			double dist;
			Node3D *node;
		};
		std::vector<Cand> cands;
		cands.reserve(64);
		const TypedArray<Node> people = tree->get_nodes_in_group(folk_sn);
		const int n = people.size();
		for (int i = 0; i < n; ++i) {
			Object *obj = people[i];
			auto *walker = dynamic_cast<StreetWalker *>(obj);
			Node3D *t = walker ? static_cast<Node3D *>(walker) : Object::cast_to<Node3D>(obj);
			if (!t) continue;
			const uint64_t id = t->get_instance_id();
			bool dup = false;
			for (uint64_t eid : existing) {
				if (eid == id) {
					dup = true;
					break;
				}
			}
			if (dup || !swarm_alive(t, walker)) continue;
			const double d = double(p.distance_to(flat_pos(t, walker)));
			if (d <= reach_of(t, walker)) {
				cands.push_back({d, t});
			}
		}
		std::stable_sort(cands.begin(), cands.end(), [](const Cand &a, const Cand &b) {
			return a.dist < b.dist;
		});
		int next_null = 0;
		for (const Cand &c : cands) {
			while (next_null < surge_targets.size() && surge_targets[next_null].get_type() != Variant::NIL) {
				++next_null;
			}
			if (next_null < surge_targets.size()) {
				surge_targets[next_null] = c.node;
				++next_null;
			} else if (surge_targets.size() < max_targets) {
				surge_targets.append(c.node);
			} else {
				break;
			}
		}
	}

	const int final_size = surge_targets.size();
	slots.resize(final_size);
	int64_t *sptr = slots.ptrw();
	for (int k = 0; k < final_size; ++k) {
		Object *obj = surge_targets[k].get_validated_object();
		sptr[k] = obj ? int64_t(obj->get_instance_id()) : 0;
	}
	return slots;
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
	if (auto *meal = dynamic_cast<StreetMeal *>(node)) return int(meal->meals_left);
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
		meals.set(n, node->get_instance_id());
		if (auto *meal = dynamic_cast<StreetMeal *>(node)) {
			places.set(n, meal->pool.is_valid() ? meal->get_position() : meal->get_global_position());
			left.set(n, int(meal->meals_left));
			maximum.set(n, std::max(1, int(meal->max_meals)));
		} else {
			places.set(n, node->get_global_position());
			const Variant limit = node->get(max_meals);
			left.set(n, portions(node));
			maximum.set(n, limit.get_type() == Variant::INT ? std::max(1, int(limit)) : 3);
		}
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
	static const StringName is_dead("is_dead"), bite("bite"), bit_grown("bit_grown"), landed("_landed"),
			breed_bite_sn("breed_bite"), grown_bite_sn("grown_bite"), vfx_used_sn("_bite_vfx_used"), bites_landed_sn("bites_landed");
	auto *arms = dynamic_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));
	const PackedInt64Array folk = ev["bite_folk"];
	const PackedVector3Array at = ev["bite_at"], dirs = ev["bite_dir"];
	const PackedByteArray breeds = ev["bite_breed"], grown = ev["bite_grown"];
	const double chunk = ev["bite_chunk"], rate = ev["bite_rate"];
	ERR_FAIL_COND(at.size() != folk.size() || dirs.size() != folk.size());
	const PackedFloat32Array power = colony->get(breed_bite_sn);
	const float *power_ptr = power.ptr();
	const int power_size = power.size();
	const double grown_mult = double(colony->get(grown_bite_sn));
	int64_t vfx_used = int64_t(colony->get(vfx_used_sn));
	int64_t skipped_landed = 0;
	if (arms) arms->lock_tick_cache();
	for (int i = 0; i < folk.size(); ++i) {
		Object *inf = meters.get(folk[i], Variant()).get_validated_object();
		if (!inf) continue;
		auto *core = dynamic_cast<InfectionCore *>(inf);
		if (core ? core->_dead : bool(inf->call(is_dead))) continue;
		const int breed = i < breeds.size() ? breeds[i] : 0;
		const int size = i < grown.size() ? grown[i] : 0;
		ERR_CONTINUE(breed >= power_size);
		if (breed != 0 && size != 0) colony->set(bit_grown, size);
		const double amount = chunk * double(power_ptr[breed]) * (1.0 + grown_mult * size);
		if (arms) arms->bite_host(dynamic_cast<Node3D *>(static_cast<Node *>(inf)->get_parent()), inf, amount, rate);
		else inf->call(bite, amount, rate);
		if (breed == 0 && vfx_used >= 14) {
			++skipped_landed;
		} else {
			colony->call(landed, breed, folk[i], at[i], dirs[i], amount);
			if (vfx_used < 14) ++vfx_used;
		}
	}
	if (arms) arms->unlock_tick_cache();
	if (skipped_landed > 0) {
		colony->set(bites_landed_sn, int64_t(colony->get(bites_landed_sn)) + skipped_landed);
	}
	if (arms && arms->death_queue.is_valid()) {
		arms->death_queue->flush_all();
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
	static const String elite_s("elite");
	auto *arms = dynamic_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));
	if (arms) arms->lock_tick_cache();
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
				if (arms) {
					if (walker && core && walker->kind != elite_s && core->is_ordinary()) {
						arms->plague_walker(walker, core, rate, power, area);
					} else {
						arms->plague(p, meter, rate, power, area);
					}
				} else {
					meter->call(fallback, rate, power);
				}
			}
		}
		return true;
	});
	if (arms) arms->unlock_tick_cache();
	reached_count = reached;
	if (!area && arms && arms->death_queue.is_valid()) {
		arms->death_queue->flush_all();
	}
	return reached > 0;
}

void TownTargets::queue_area_native(Vector3 pos, double radius, double power, int64_t life, double spread,
		uint8_t flags, const String &form, int64_t arms_depth, double clock, double might, double lasting) {
	constexpr int AREA_CAP = 64;
	constexpr int DEPTH_CAP = 4;
	const int64_t generation = arms_depth + 1;
	if (int(native_areas.size()) >= AREA_CAP || generation > DEPTH_CAP) {
		return;
	}
	if (native_areas.capacity() < AREA_CAP) {
		native_areas.reserve(AREA_CAP);
	}
	PlagueArea a;
	a.pos = pos;
	a.radius = radius;
	a.depth = generation;
	a.due = clock + UtilityFunctions::randf_range(0.05, 0.35);
	a.power = power * might;
	a.spread = spread;
	a.flags = flags;
	a.form = form;
	int64_t final_life = life;
	if (lasting > 1.0 && life > 1) {
		const double stretched = double(life) * lasting;
		final_life = int64_t(stretched) + (UtilityFunctions::randf() < stretched - std::floor(stretched) ? 1 : 0);
	}
	a.life = final_life;
	native_areas.push_back(a);
}

void TownTargets::queue_area_dict(const Dictionary &area, int64_t arms_depth, double clock, double might, double lasting) {
	uint8_t flags = 0;
	if (area.has("burst") && bool(area["burst"])) flags |= AREA_BURST;
	if (bool(area.get("litter", false))) flags |= AREA_LITTER;
	if (bool(area.get("ring", false))) flags |= AREA_RING;
	if (bool(area.get("cloud", false))) flags |= AREA_CLOUD;
	if (bool(area.get("mend", false))) flags |= AREA_MEND;
	queue_area_native(
			area["pos"],
			double(area["radius"]),
			double(area["power"]),
			int64_t(area.get("life", 1)),
			double(area.get("spread", 0.0)),
			flags,
			area.has("form") ? String(area["form"]) : String(),
			arms_depth,
			clock,
			might,
			lasting);
}

void TownTargets::withdraw_areas_form(const String &form) {
	for (int i = int(native_areas.size()) - 1; i >= 0; --i) {
		if (native_areas[i].form == form) {
			native_areas.erase(native_areas.begin() + i);
		}
	}
}

PackedInt64Array TownTargets::tick_areas_native(Object *effects, Object *lead, double now, int budget, bool measure) {
	PackedInt64Array totals;
	auto *arms = dynamic_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));
	ERR_FAIL_COND_V(!effects || !arms || !lead, totals);
	static const StringName draw_native("_area_marks_native"), dead("is_dead"), health("health"), maximum("max_health");
	using Clock = std::chrono::steady_clock;
	int64_t us = 0, calls = 0, hits = 0;
	for (int i = int(native_areas.size()) - 1; i >= 0 && budget > 0; --i) {
		if (native_areas[i].due > now) continue;
		--budget;
		native_areas[i].due = now + 1.0;
		const Vector3 pos = native_areas[i].pos;
		const double radius = native_areas[i].radius;
		const double power = native_areas[i].power;
		const int64_t depth = native_areas[i].depth;
		const uint8_t mark_flags = native_areas[i].flags & (AREA_BURST | AREA_LITTER | AREA_RING | AREA_CLOUD);
		if (mark_flags != 0) {
			native_areas[i].flags &= ~AREA_BURST;
			effects->call(draw_native, pos, radius, int(mark_flags));
		}
		arms->depth = depth;
		Clock::time_point start;
		if (measure) start = Clock::now();
		const bool reached = visit_pulse(pos, radius, power, 0, true);
		if (measure) {
			us += std::chrono::duration_cast<std::chrono::microseconds>(Clock::now() - start).count();
			++calls;
			hits += reached_count;
		}
		arms->depth = 0;
		if (reached && (native_areas[i].flags & AREA_MEND)) {
			native_areas[i].flags &= ~AREA_MEND;
			if (!bool(lead->get(dead))) {
				lead->set(health, std::min(double(lead->get(maximum)), double(lead->get(health)) + 1.0));
			}
		}
		native_areas[i].radius += native_areas[i].spread;
		const int64_t life = native_areas[i].life - 1;
		native_areas[i].life = life;
		if (life <= 0) native_areas.erase(native_areas.begin() + i);
	}
	if (arms->death_queue.is_valid()) {
		arms->death_queue->flush_all();
	}
	if (measure) {
		totals.push_back(us);
		totals.push_back(calls);
		totals.push_back(hits);
	}
	return totals;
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
	if (arms->death_queue.is_valid()) {
		arms->death_queue->flush_all();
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
	live->lock_tick_cache();
	query(pos, radius, [&](const Target &t) {
		if (live->tests >= test_budget || live->hits >= hit_budget) return false;
		++live->tests;
		if (auto *p = t.person()) {
			auto *walker = dynamic_cast<StreetWalker *>(p);
			const Vector3 at = (walker && walker->crowd_watched) ? walker->get_position() : p->get_global_position();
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
	live->unlock_tick_cache();
	if (live->death_queue.is_valid()) {
		live->death_queue->flush_all();
	}
	return struck;
}
