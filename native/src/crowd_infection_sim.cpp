#include "crowd_infection_sim.h"
#include "infection_core.h"
#include "street_walk.h"
#include "street_death_queue.h"
#include "street_strikes.h"
#include <godot_cpp/classes/engine.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <algorithm>

using namespace godot;

void CrowdInfectionSim::_bind_methods() {
	ClassDB::bind_method(D_METHOD("set_strikes", "arms"), &CrowdInfectionSim::set_strikes);
	ClassDB::bind_method(D_METHOD("schedule", "order", "meter", "rate"), &CrowdInfectionSim::schedule);
	ClassDB::bind_method(D_METHOD("suspend", "order"), &CrowdInfectionSim::suspend);
	ClassDB::bind_method(D_METHOD("advance", "delta"), &CrowdInfectionSim::advance);
}

void CrowdInfectionSim::schedule(int order, Node *meter, double rate) {
	ERR_FAIL_COND(order < 0 || !meter);
	if (order >= int(slots.size())) slots.resize(order + 1);
	auto &slot = slots[order];
	// Like joining SceneTree's physics list, first run on the next step.
	if (!slot.meter) slot.enabled_at = Engine::get_singleton()->get_physics_frames();
	slot.meter = meter->get_instance_id();
	slot.rate = rate;
}

void CrowdInfectionSim::suspend(int order) {
	if (order >= 0 && order < int(slots.size())) slots[order] = {};
}

int CrowdInfectionSim::advance(double delta) {
	static const StringName value("value"), cap("gain_cap"), special("_step_special"), gain("_step_plague");
	const auto frame = Engine::get_singleton()->get_physics_frames();
	auto *arms = strikes_id ? dynamic_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id)) : nullptr;
	int active = 0;
	const int count = int(slots.size());
	for (int i = 0; i < count; ++i) {
		const Slot slot = slots[i];
		if (!slot.meter || slot.enabled_at == frame) continue;
		auto *meter = static_cast<Node *>(ObjectDB::get_instance(slot.meter));
		// An external owner can explicitly restore a guard's own callback.
		if (!meter || meter->is_physics_processing() || !meter->can_process()) continue;
		++active;
		auto *core = dynamic_cast<InfectionCore *>(meter);
		const double gain_cap = core ? core->gain_cap : double(meter->get(cap));
		if (slot.rate <= 0 || gain_cap > 0) {
			meter->call(special, delta);
			continue;
		}
		const double before = core ? core->value : double(meter->get(value));
		if (before <= 0 || before >= 100) continue;
		const double amount = slot.rate * delta;
		if (core && arms) {
			auto *walker = dynamic_cast<StreetWalker *>(core->get_parent());
			if (walker && walker->crowd_watched && walker->kind != "elite" && core->is_ordinary()) {
				if (!core->_dead) {
					arms->dot_plague(walker, core, std::min(amount, 100.0 - before), before + amount);
				}
				continue;
			}
		}
		// Damage numbers must see the old meter before a possible death.
		meter->call(gain, std::min(amount, 100.0 - before), before + amount);
	}
	if (arms && arms->death_queue.is_valid()) {
		arms->death_queue->flush_all();
	}
	return active;
}
