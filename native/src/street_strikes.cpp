#include "street_strikes.h"

#include "street_walk.h"
#include "crowd_infection_sim.h"
#include <godot_cpp/classes/scene_tree.hpp>
#include <godot_cpp/classes/time.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <algorithm>
#include <cmath>

using namespace godot;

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
	ClassDB::bind_method(D_METHOD("profile_strikes", "enabled"), &StreetStrikes::profile_strikes);
	ClassDB::bind_method(D_METHOD("strike_time"), &StreetStrikes::strike_time);
	ClassDB::bind_method(D_METHOD("strike_numbers"), &StreetStrikes::strike_numbers);
	ClassDB::bind_method(D_METHOD("setup_hits", "run", "meter", "bite", "hit", "height", "hit_ms", "gap", "calm_gap"), &StreetStrikes::setup_hits);
	ClassDB::bind_method(D_METHOD("land", "person", "power", "kind", "generation", "budget"), &StreetStrikes::land);
	ClassDB::bind_static_method("StreetStrikes", D_METHOD("swipe_targets", "owner", "direction", "length", "half_width"), &StreetStrikes::swipe_targets);
	ClassDB::bind_static_method("StreetStrikes", D_METHOD("swipe", "owner", "people", "origin"), &StreetStrikes::swipe);
}

void StreetStrikes::setup_hits(Node *run, const Ref<Script> &meter, const Ref<Script> &bite, const Ref<Script> &,
		double number_height, int64_t hit_ms, int64_t normal_gap, int64_t reduced_gap) {
	run_id = run->get_instance_id();
	meter_type = meter;
	bite_type = bite;
	// StreetArms still supplies the overlay script as part of setup_hits.
	height = number_height;
	accent = hit_ms;
	gap = normal_gap;
	calm_gap = reduced_gap;
}

// Keep the fast walker's anchor (including roofs and held poses), but
// submit the same individual impact as InfectionComponent, before reuse.
void StreetStrikes::number(StreetWalker *p, double amount) {
	static const StringName feedback("infection_feedback"), impact("add_impact"),
			indoors("indoors"), crowd("crowd"), townsfolk("townsfolk"), biting("lead_biting");
	if (!p->is_inside_tree() || p->state == 0 || p->is_in_group(indoors) ||
			(!p->is_in_group(crowd) && !p->is_in_group(townsfolk))) return;
	auto *overlay = static_cast<Node *>(ObjectDB::get_instance(overlay_id));
	if (!overlay || !overlay->is_inside_tree()) {
		overlay = p->get_tree()->get_first_node_in_group(feedback);
		if (!overlay) return;
		overlay_id = overlay->get_instance_id();
	}
	const Vector3 feet = p->held && p->held_pose >= 0 ? p->held_xf.origin : p->get_global_position() + p->perch;
	if (feet.is_finite() && bool(overlay->call(impact, feet + Vector3(0, height, 0), amount, bite_type->get(biting))) && measure) ++numbers;
}

bool StreetStrikes::ordinary(Object *inf) {
	static const StringName shared("shared_meter"), ward("ward_left"), cap("gain_cap"), cleanse("cleanse_rate");
	return !inf->get(shared).get_validated_object() && double(inf->get(ward)) == 0 &&
			double(inf->get(cap)) <= 0 && double(inf->get(cleanse)) <= 0;
}

void StreetStrikes::mark(StreetWalker *person, Object *inf, double gained) {
	if (gained <= 0) return;
	static const StringName pinned("pinned"), clock("_frames_s"), struck("struck"), until("struck_until"), calm("calm"), from("flash_from");
	number(person, gained);
	auto *run = ObjectDB::get_instance(run_id);
	// Match Run.now_ms(), including the pinned clock, for each impact.
	const int64_t now = run && bool(run->get(pinned)) ? int64_t(double(run->get(clock)) * 1000.0)
			: int64_t(Time::get_singleton()->get_ticks_msec());
	inf->set(until, now + accent);
	if (now - int64_t(inf->get(from)) >= (bool(meter_type->get(calm)) ? calm_gap : gap)) inf->set(from, now);
	inf->emit_signal(struck, now + accent);
}

// Match InfectionComponent._set_value. Read again after emitting: the
// listener can break armour, cause a second hit or even end this life.
void StreetStrikes::apply(Object *inf, double gained) {
	static const StringName value("value"), changed("value_changed"), first("_was_infected"),
			infected("infected"), dead("_dead"), killed("killed_by"), events("_death_events"), source("colony");
	const double old = inf->get(value);
	const double next = std::clamp(old + gained, 0.0, 100.0);
	if (old == next) return;
	inf->set(value, next);
	inf->emit_signal(changed, next);
	if (double(inf->get(value)) > 0 && !bool(inf->get(first))) {
		inf->set(first, true);
		inf->emit_signal(infected);
	}
	if (double(inf->get(value)) >= 100 && !bool(inf->get(dead))) {
		inf->set(dead, true);
		inf->set(killed, source);
		inf->call(events, source);
	}
}

// The pulse visits living targets in cell order. Mirror the ordinary
// CrowdInfection catch, including resume *after* possible death/reuse.
void StreetStrikes::plague(Node3D *person, Object *inf, double rate, double chunk) {
	static const StringName gain("gain_multiplier"), slow("slow_rate"), dead("_dead"), slot("slot"),
			batch("batch"), resume("resume"), catch_plague("catch_plague");
	auto *walker = dynamic_cast<StreetWalker *>(person);
	if (!walker || walker->kind == "elite" || !ordinary(inf)) {
		inf->call(catch_plague, rate, chunk);
		return;
	}
	mark(walker, inf, chunk * double(inf->get(gain)));
	const double scale = inf->get(gain); // struck listeners can change it
	const double previous = inf->get(slow);
	if (rate * scale > previous) inf->set(slow, rate * scale);
	apply(inf, chunk * scale);
	const double current = inf->get(slow);
	static const StringName cap("gain_cap");
	if (bool(inf->get(dead)) || (current <= 0 && double(inf->get(cap)) <= 0)) return;
	const Ref<CrowdInfectionSim> ticks = inf->get(batch);
	if (ticks.is_valid()) ticks->schedule(int(inf->get(slot)), static_cast<Node *>(inf), current);
	else inf->call(resume);
}

void StreetStrikes::bite_host(Node3D *person, Object *inf, double chunk, double bonus) {
	static const StringName bite("bite"), raises("bites_raise_rate"), gain("gain_multiplier"),
			mult("chunk_multiplier"), bitten("bitten"), dead("_dead");
	auto *walker = dynamic_cast<StreetWalker *>(person);
	if (!walker || walker->kind == "elite" || !ordinary(inf) || bool(inf->get(raises))) {
		inf->call(bite, chunk, bonus);
		return;
	}
	if (bool(inf->get(dead))) return;
	const double gained = chunk * double(inf->get(gain)) * double(inf->get(mult));
	mark(walker, inf, gained);
	apply(inf, gained);
	inf->emit_signal(bitten, gained);
}

void StreetStrikes::land(Node3D *p, double power, const String &kind, int generation, int budget) {
	if (!p || hits >= budget) return;
	static const StringName deep("_deep_reach"), dead("_dead"), forms("forms"), twelfth("twelfth");
	if (kind == "deep" && !bool(call(deep, p))) return;
	Object *inf = infection(p);
	if (!inf || bool(inf->get(dead))) return;
	++hits;
	if (kind == "dancer") {
		const Dictionary active = get(forms);
		Object *clock = active.get("clock", Variant());
		if (clock) power *= double(clock->call(twelfth, p->get_global_position()));
	}
	depth = generation;
	peak_depth = std::max(peak_depth, depth);
	proc_hits += depth > 0;
	cause = kind;
	if (measure && !in_strike) {
		in_strike = true;
		const auto start = std::chrono::steady_clock::now();
		bite_host(p, inf, power, 0.3);
		strike_us += std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now() - start).count();
		in_strike = false;
	} else {
		bite_host(p, inf, power, 0.3);
	}
	// The original completion clears both, even inside another strike.
	depth = 0;
	cause = String();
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
		if (arms) arms->bite_host(p, inf, owner->get(chunk), owner->get(bonus));
		else inf->call(bite, owner->get(chunk), owner->get(bonus));
		type->set(lead, false);
		owner->call(marks, at, origin);
	}
	return static_cast<Node3D *>(ObjectDB::get_instance(primary));
}
