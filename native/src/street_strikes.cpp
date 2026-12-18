#include "street_strikes.h"

#include "street_walk.h"
#include "street_death_queue.h"
#include "infection_core.h"
#include "crowd_infection_sim.h"
#include <godot_cpp/classes/engine.hpp>
#include <godot_cpp/classes/scene_tree.hpp>
#include <godot_cpp/classes/time.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <algorithm>
#include <cmath>

using namespace godot;

bool StreetStrikes::swiping = false;

namespace {
Object *infection(Node3D *person) {
	if (auto *walker = dynamic_cast<StreetWalker *>(person)) return walker->meter;
	static const NodePath path("Infection");
	return person->get_node_or_null(path);
}
}

void StreetStrikes::_bind_methods() {
#define BIND_FIELD(type, variant, name, initial) \
	ClassDB::bind_method(D_METHOD("get_" #name), &StreetStrikes::get_##name); \
	ClassDB::bind_method(D_METHOD("set_" #name, #name), &StreetStrikes::set_##name); \
	ADD_PROPERTY(PropertyInfo(Variant::variant, #name), "set_" #name, "get_" #name);
	STRIKE_FIELDS(BIND_FIELD)
#undef BIND_FIELD
	ClassDB::bind_method(D_METHOD("set_death_queue", "dq"), &StreetStrikes::set_death_queue);
	ClassDB::bind_method(D_METHOD("get_death_queue"), &StreetStrikes::get_death_queue);
	ClassDB::bind_method(D_METHOD("profile_strikes", "enabled"), &StreetStrikes::profile_strikes);
	ClassDB::bind_method(D_METHOD("strike_time"), &StreetStrikes::strike_time);
	ClassDB::bind_method(D_METHOD("strike_numbers"), &StreetStrikes::strike_numbers);
	ClassDB::bind_method(D_METHOD("setup_hits", "run", "meter", "bite", "hit", "height", "hit_ms", "gap", "calm_gap"), &StreetStrikes::setup_hits);
	ClassDB::bind_method(D_METHOD("begin_hits"), &StreetStrikes::begin_hits);
	ClassDB::bind_method(D_METHOD("expired_hits"), &StreetStrikes::expired_hits);
	ClassDB::bind_method(D_METHOD("land", "person", "power", "kind", "generation", "budget", "sweep"), &StreetStrikes::land, DEFVAL(false));
	ClassDB::bind_method(D_METHOD("crush", "people", "at", "radius"), &StreetStrikes::crush);
	ClassDB::bind_method(D_METHOD("miasma_reset"), &StreetStrikes::miasma_reset);
	ClassDB::bind_method(D_METHOD("miasma_step", "from", "r2", "amount"), &StreetStrikes::miasma_step);
	ClassDB::bind_static_method("StreetStrikes", D_METHOD("swipe_targets", "owner", "direction", "length", "half_width"), &StreetStrikes::swipe_targets);
	ClassDB::bind_static_method("StreetStrikes", D_METHOD("swipe", "owner", "people", "origin"), &StreetStrikes::swipe);
}

void StreetStrikes::set_death_queue(const Ref<StreetDeathQueue> &dq) {
	death_queue = dq;
}

Ref<StreetDeathQueue> StreetStrikes::get_death_queue() const {
	return death_queue;
}

void StreetStrikes::setup_hits(Node *run, const Ref<Script> &meter, const Ref<Script> &bite, const Ref<Script> &,
		double number_height, int64_t hit_ms, int64_t normal_gap, int64_t reduced_gap) {
	run_id = run->get_instance_id();
	overlay_id = 0;
	overlay_valid = false;
	impact_ring.unref();
	cached_tick = 0;
	tick_cache_depth = 0;
	pinned_checked = false;
	meter_type = meter;
	bite_type = bite;
	// StreetArms still supplies the overlay script as part of setup_hits.
	height = number_height;
	accent = hit_ms;
	gap = normal_gap;
	calm_gap = reduced_gap;
}

void StreetStrikes::lock_tick_cache() {
	if (tick_cache_depth == 0) {
		refresh_tick_cache();
		if (overlay_id != 0 && impact_ring.is_valid()) {
			auto *ov = static_cast<Node *>(ObjectDB::get_instance(overlay_id));
			overlay_valid = (ov && ov->is_inside_tree());
		} else {
			overlay_valid = false;
		}
	}
	++tick_cache_depth;
}

void StreetStrikes::unlock_tick_cache() {
	if (tick_cache_depth > 0) {
		--tick_cache_depth;
	}
}

void StreetStrikes::refresh_tick_cache() {
	if (tick_cache_depth > 0) return;
	const uint64_t frame = Engine::get_singleton()->get_physics_frames();
	if (cached_tick == frame) return;
	cached_tick = frame;
	static const StringName pinned("pinned"), clock("_frames_s"), calm("calm");
	auto *run = ObjectDB::get_instance(run_id);
	if (!pinned_checked && run) {
		cached_pinned = bool(run->get(pinned));
		pinned_checked = true;
	}
	cached_now = cached_pinned && run ? int64_t(double(run->get(clock)) * 1000.0)
			: int64_t(Time::get_singleton()->get_ticks_msec());
	cached_calm = meter_type.is_valid() && bool(meter_type->get(calm));
}

// Keep the fast walker's anchor (including roofs and held poses), but
// submit the same individual impact as InfectionComponent, before reuse.
void StreetStrikes::number(StreetWalker *p, double amount, bool colony_hit) {
	static const StringName feedback("infection_feedback"), impact("add_impact"),
			indoors("indoors"), crowd("crowd"), townsfolk("townsfolk"), ring_prop("ring");
	if (p->state == 0) return;
	if (!p->crowd_watched) {
		if (!p->is_inside_tree() || p->is_in_group(indoors) || (!p->is_in_group(crowd) && !p->is_in_group(townsfolk))) return;
	}
	bool recorded = false;
	if (tick_cache_depth > 0 && overlay_valid && impact_ring.is_valid()) {
		const Vector3 base_pos = p->crowd_watched ? p->get_position() : p->get_global_position();
		const Vector3 feet = p->held && p->held_pose >= 0 ? p->held_xf.origin : base_pos + p->perch;
		if (!feet.is_finite()) return;
		recorded = impact_ring->add_impact(feet + Vector3(0, height, 0), amount, swiping, false, colony_hit);
		if (recorded && measure) ++numbers;
		return;
	}
	auto *overlay = static_cast<Node *>(ObjectDB::get_instance(overlay_id));
	if (!overlay || !overlay->is_inside_tree()) {
		if (!p->is_inside_tree()) return;
		overlay = p->get_tree()->get_first_node_in_group(feedback);
		if (!overlay) {
			overlay_id = 0;
			overlay_valid = false;
			impact_ring.unref();
			return;
		}
		overlay_id = overlay->get_instance_id();
		impact_ring = overlay->get(ring_prop);
	}
	overlay_valid = impact_ring.is_valid();
	const Vector3 base_pos = p->crowd_watched ? p->get_position() : p->get_global_position();
	const Vector3 feet = p->held && p->held_pose >= 0 ? p->held_xf.origin : base_pos + p->perch;
	if (!feet.is_finite()) return;
	const Vector3 pos = feet + Vector3(0, height, 0);
	recorded = impact_ring.is_valid()
			? impact_ring->add_impact(pos, amount, swiping, false, colony_hit)
			: bool(overlay->call(impact, pos, amount, swiping, false, colony_hit));
	if (recorded && measure) ++numbers;
}

bool StreetStrikes::ordinary(Object *inf) {
	if (auto *core = dynamic_cast<InfectionCore *>(inf)) return core->is_ordinary();
	static const StringName shared("shared_meter"), ward("ward_left"), cap("gain_cap"), cleanse("cleanse_rate");
	return !inf->get(shared).get_validated_object() && double(inf->get(ward)) == 0 &&
			double(inf->get(cap)) <= 0 && double(inf->get(cleanse)) <= 0;
}

void StreetStrikes::mark(StreetWalker *person, InfectionCore *core, double gained, bool colony_hit) {
	if (gained <= 0) return;
	static const StringName struck("struck");
	number(person, gained, colony_hit);
	refresh_tick_cache();
	const int64_t now = cached_now;
	core->struck_until = now + accent;
	if (now - core->flash_from >= (cached_calm ? calm_gap : gap)) core->flash_from = now;
	if (person->crowd_watched) person->on_struck();
	else core->emit_signal(struck, now + accent);
}

// Match InfectionComponent._set_value. Read again after emitting: the
// listener can break armour, cause a second hit or even end this life.
void StreetStrikes::apply_core(StreetWalker *person, InfectionCore *core, double next_raw, const StringName &from) {
	static const StringName changed("value_changed"), infected("infected"), events("_death_events"), colony("colony");
	const StringName &source = from.is_empty() ? colony : from;
	const double old = core->value;
	const double next = std::clamp(next_raw, 0.0, 100.0);
	if (old == next) return;
	core->value = next;
	const bool watched = person && person->crowd_watched;
	if (watched) person->on_wounded(next);
	else core->emit_signal(changed, next);
	if (core->value > 0.0 && !core->_was_infected) {
		core->_was_infected = true;
		if (!death_queue.is_valid() || !person || !death_queue->try_handle_infected(person)) {
			core->emit_signal(infected);
		}
	}
	if (core->value >= 100.0 && !core->_dead) {
		core->_dead = true;
		core->killed_by = source;
		if (!death_queue.is_valid() || !person || !death_queue->try_handle_death(person, core, source)) {
			core->call(events, source);
		}
	}
}

void StreetStrikes::dot_plague(StreetWalker *walker, InfectionCore *core, double report_amount, double after) {
	number(walker, report_amount);
	apply_core(walker, core, after);
}

// The pulse visits living targets in cell order. Mirror the ordinary
// CrowdInfection catch, including resume *after* possible death/reuse.
void StreetStrikes::plague_walker(StreetWalker *walker, InfectionCore *core, double rate, double chunk, bool area) {
	static const StringName resume("resume");
	if (area && carry(walker, chunk, false)) return;
	const double initial_scale = core->gain_multiplier;
	mark(walker, core, chunk * initial_scale);
	const double scale = walker->crowd_watched ? initial_scale : core->gain_multiplier;
	if (rate * scale > core->slow_rate) core->slow_rate = rate * scale;
	apply_core(walker, core, core->value + chunk * scale);
	if (core->_dead || (core->slow_rate <= 0.0 && core->gain_cap <= 0.0)) return;
	if (core->batch.is_valid()) core->batch->schedule(int(core->slot), core, core->slow_rate);
	else core->call(resume);
}

void StreetStrikes::plague(Node3D *person, Object *inf, double rate, double chunk, bool area) {
	static const StringName catch_plague("catch_plague");
	static const String elite_s("elite");
	auto *walker = dynamic_cast<StreetWalker *>(person);
	auto *core = walker && walker->core ? walker->core : dynamic_cast<InfectionCore *>(inf);
	if (!walker || !core || walker->kind == elite_s || !core->is_ordinary()) {
		inf->call(catch_plague, rate, chunk);
		return;
	}
	plague_walker(walker, core, rate, chunk, area);
}

void StreetStrikes::bite_host(Node3D *person, Object *inf, double chunk, double bonus, const StringName &source) {
	static const StringName bite("bite"), bitten("bitten"), colony("colony");
	static const String elite_s("elite");
	auto *walker = dynamic_cast<StreetWalker *>(person);
	auto *core = walker && walker->core ? walker->core : dynamic_cast<InfectionCore *>(inf);
	if (!walker || !core || walker->kind == elite_s || !core->is_ordinary() || core->bites_raise_rate) {
		if (source.is_empty()) inf->call(bite, chunk, bonus);
		else inf->call(bite, chunk, bonus, source);
		return;
	}
	if (core->_dead) return;
	const double mult = (core->swipe_multiplier != 1.0 && swiping)
			? core->raw_chunk_multiplier * core->swipe_multiplier
			: core->raw_chunk_multiplier;
	const double gained = chunk * core->gain_multiplier * mult;
	// InfectionComponent.bite marks only the Colony's own bites as its hits.
	mark(walker, core, gained, source.is_empty() || source == colony);
	apply_core(walker, core, core->value + gained, source);
	if (swiping || !death_queue.is_valid() || !death_queue->try_handle_bitten(walker, core, gained)) {
		if (death_queue.is_valid() && death_queue->has_pending_counters()) {
			death_queue->sync_counters();
		}
		core->emit_signal(bitten, gained);
	}
}

// Siege._crush: whoever stands under the stone, whichever side they are on, in the
// order of a copy of the street, each bitten for 4000 by the town. Each death is
// settled before the next bite, as its script listeners did.
int StreetStrikes::crush(const Array &people, const Vector3 &at, double radius) {
	static const StringName town("town");
	std::vector<uint64_t> snap;
	snap.reserve(people.size());
	for (int i = 0; i < people.size(); ++i) {
		Object *o = people[i];
		snap.push_back(o ? o->get_instance_id() : 0);
	}
	const double r2 = radius * radius;
	int crushed = 0;
	for (const uint64_t id : snap) {
		auto *p = dynamic_cast<StreetWalker *>(ObjectDB::get_instance(id));
		if (!p || p->state == 0) continue;
		if (!(double(p->get_position().distance_squared_to(at)) < r2)) continue;
		++crushed;
		if (!p->meter) continue;
		bite_host(p, p->meter, 4000.0, 0.0, town);
		if (death_queue.is_valid()) {
			death_queue->flush_all();
		}
	}
	return crushed;
}

void StreetStrikes::miasma_reset() {
	miasma_hit.clear();
}

int StreetStrikes::miasma_step(const Vector3 &from, double r2, double amount) {
	SceneTree *tree = get_tree();
	if (!tree) return 0;
	static const StringName folk("townsfolk"), dead("_dead");
	const TypedArray<Node> people = tree->get_nodes_in_group(folk);
	int hits_landed = 0;
	for (int i = 0; i < people.size(); ++i) {
		auto *t = dynamic_cast<Node3D *>(static_cast<Object *>(people[i]));
		if (!t) continue;
		const uint64_t id = t->get_instance_id();
		if (miasma_hit.find(id) != miasma_hit.end()) continue;
		auto *walker = dynamic_cast<StreetWalker *>(t);
		const Vector3 pos = (walker && walker->crowd_watched) ? walker->get_position() : t->get_global_position();
		const double dx = double(pos.x) - double(from.x);
		const double dz = double(pos.z) - double(from.z);
		if (dx * dx + dz * dz > r2) continue;
		miasma_hit.insert(id);
		Object *inf = walker ? walker->meter : infection(t);
		if (!inf) continue;
		auto *core = walker ? walker->core : dynamic_cast<InfectionCore *>(inf);
		if (core ? core->_dead : bool(inf->get(dead))) continue;
		bite_host(t, inf, amount, 0.0);
		++hits_landed;
	}
	if (death_queue.is_valid()) {
		death_queue->flush_all();
	}
	return hits_landed;
}

bool StreetStrikes::carry(StreetWalker *p, double power, bool sweep) {
	// Keep held and indoor lives synchronous with their controller.
	if (p->held || !p->state) return false;
	if (sweep) ++sweeps;
	else ++contacts;
	if (contacts <= AREA_BUDGET && sweeps <= SWEEP_BUDGET && pending.empty() && due.empty()) return false;
	pending.push_back({p->get_instance_id(), p->ticket, depth, cause, blast_at, blast_force, power, sweep});
	return true;
}

int StreetStrikes::begin_hits() {
	contacts = sweeps = expired = 0;
	cached_tick = 0;
	if (pending.empty()) return 0;
	// Never budget the previous tick's hits twice. New cascades append to pending,
	// never to the list being visited. No targets or ranges are resampled.
	pending.swap(due);
	static const StringName dead("_dead");
	static const String elite_s("elite");
	const Vector3 origin = blast_at;
	lock_tick_cache();
	for (const Impact &hit : due) {
		auto *p = dynamic_cast<StreetWalker *>(ObjectDB::get_instance(hit.person));
		// An earlier blow can kill the target. A replacement in its slot
		// must never inherit the damage or generate a payout.
		if (!p || !p->state || !p->meter || p->ticket != hit.ticket ||
				(p->core ? p->core->_dead : bool(p->meter->get(dead)))) {
			++expired;
			continue;
		}
		cause = hit.kind;
		depth = hit.generation;
		blast_at = hit.origin;
		blast_force = hit.force;
		if (hit.sweep) strike(p, p->meter, hit.power);
		else if (p->core && p->kind != elite_s && p->core->is_ordinary()) plague_walker(p, p->core, 0, hit.power);
		else plague(p, p->meter, 0, hit.power);
	}
	unlock_tick_cache();
	depth = 0;
	cause = String();
	blast_at = origin;
	blast_force = 0;
	const int count = int(due.size());
	due.clear();
	if (death_queue.is_valid()) {
		death_queue->flush_all();
	}
	// Invalidate so priority-0 hits refresh Run._frames_s after Run._physics_process.
	cached_tick = 0;
	return count;
}

void StreetStrikes::land(Node3D *p, double power, const String &kind, int generation, int budget, bool sweep) {
	if (!p || hits >= budget) return;
	static const StringName deep("_deep_reach"), dead("_dead"), forms("forms"), twelfth("twelfth");
	static const String deep_s("deep"), dancer_s("dancer"), elite_s("elite");
	if (kind == deep_s && !bool(call(deep, p))) return;
	auto *walker = dynamic_cast<StreetWalker *>(p);
	Object *inf = walker ? walker->meter : infection(p);
	auto *core = walker ? walker->core : dynamic_cast<InfectionCore *>(inf);
	if (!inf || (core ? core->_dead : bool(inf->get(dead)))) return;
	++hits;
	if (kind == dancer_s) {
		const Dictionary active = get(forms);
		Object *clock = active.get("clock", Variant());
		if (clock) power *= double(clock->call(twelfth, p->get_global_position()));
	}
	depth = generation;
	peak_depth = std::max(peak_depth, depth);
	proc_hits += depth > 0;
	cause = kind;
	if (!sweep || !walker || !core || walker->kind == elite_s || !core->is_ordinary() || !carry(walker, power, true)) {
		strike(p, inf, power);
	}
	// The original completion clears both, even inside another strike.
	depth = 0;
	cause = String();
	if (!sweep && death_queue.is_valid()) {
		death_queue->flush_all();
	}
}

void StreetStrikes::strike(Node3D *p, Object *inf, double power) {
	if (measure && !in_strike) {
		in_strike = true;
		const auto start = std::chrono::steady_clock::now();
		bite_host(p, inf, power, 0.3);
		strike_us += std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - start).count();
		in_strike = false;
	} else {
		bite_host(p, inf, power, 0.3);
	}
}

// The Swipe samples the scene group once. Arms' spatial grid may be 0.12 s
// old, has a cap and uses cell order, so it cannot supply this list.
TypedArray<Node3D> StreetStrikes::swipe_targets(Node3D *owner, Vector3 direction, double length, double half_width) {
	TypedArray<Node3D> result;
	ERR_FAIL_COND_V(!owner || !owner->is_inside_tree(), result);
	static const StringName folk("townsfolk"), shared("shared_meter"), dead("_dead"), ward("ward_left");
	const auto people = owner->get_tree()->get_nodes_in_group(folk);
	const auto here = owner->get_global_position();
	const Vector3 across(-direction.z, 0, direction.x);
	auto eligible = [](Object *inf) {
		return inf && !bool(inf->get(dead)) && !std::isinf(double(inf->get(ward)));
	};
	for (int i = 0; i < people.size(); ++i) {
		auto *target = dynamic_cast<Node3D *>(static_cast<Object *>(people[i]));
		if (!target) continue;
		const Vector3 d = target->get_global_position() - here;
		const double along = d.dot(direction);
		if (along < 0 || along > length || std::abs(d.dot(across)) > half_width) continue;
		auto *inf = infection(target);
		if (!eligible(inf)) continue;
		Object *carrier = inf->get(shared);
		if (!carrier || eligible(carrier)) result.push_back(target);
	}
	return result;
}

Node3D *StreetStrikes::swipe(Node3D *owner, const TypedArray<Node3D> &people, Vector3 origin) {
	ERR_FAIL_NULL_V(owner, nullptr);
	static const StringName folk("townsfolk"), group("street_arms"), dead("_dead"), lead("lead_biting"),
			chunk("chunk"), bonus("rate_bonus"), bite("bite"), marks("_swipe_marks");
	auto *arms = dynamic_cast<StreetStrikes *>(owner->get_tree()->get_first_node_in_group(group));
	const Ref<Script> type = owner->get_script();
	uint64_t primary = 0;
	for (int i = 0; i < people.size(); ++i) {
		auto *p = static_cast<Node3D *>(people[i].get_validated_object());
		if (!p || !p->is_in_group(folk)) continue;
		Object *inf = infection(p);
		if (!inf || bool(inf->get(dead))) continue;
		const auto at = p->get_global_position();
		if (!primary) primary = p->get_instance_id();
		type->set(lead, true);
		swiping = true;
		if (arms) arms->bite_host(p, inf, owner->get(chunk), owner->get(bonus));
		else inf->call(bite, owner->get(chunk), owner->get(bonus));
		swiping = false;
		type->set(lead, false);
		owner->call(marks, at, origin);
	}
	if (arms && arms->death_queue.is_valid()) {
		arms->death_queue->flush_all();
	}
	return static_cast<Node3D *>(ObjectDB::get_instance(primary));
}
