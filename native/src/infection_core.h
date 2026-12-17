#pragma once

#include <cstdint>
#include <godot_cpp/classes/node.hpp>
#include <godot_cpp/variant/string_name.hpp>
#include "crowd_infection_sim.h"

namespace godot {

// Native base for InfectionComponent holding the hot meter fields so StreetStrikes,
// TownTargets, CrowdInfectionSim and StreetWalk read/write them without Variant lookups.
class InfectionCore : public Node {
	GDCLASS(InfectionCore, Node)

protected:
	static void _bind_methods();

public:
#define INFECTION_EXPORT_FIELDS(F) \
	F(double, FLOAT, base_rate, 0.0) \
	F(double, FLOAT, gain_multiplier, 1.0) \
	F(bool, BOOL, bites_raise_rate, false) \
	F(double, FLOAT, cleanse_rate, 0.0) \
	F(double, FLOAT, bonus_decay, 0.0) \
	F(double, FLOAT, gain_cap, 0.0) \
	F(double, FLOAT, gain_half, 2.5) \
	F(double, FLOAT, ward_time, 3.0)

#define INFECTION_RUNTIME_FIELDS(F) \
	F(double, FLOAT, swipe_multiplier, 1.0) \
	F(double, FLOAT, raw_chunk_multiplier, 1.0) \
	F(double, FLOAT, ward_left, 0.0) \
	F(double, FLOAT, value, 0.0) \
	F(double, FLOAT, bonus_rate, 0.0) \
	F(double, FLOAT, slow_rate, 0.0) \
	F(int64_t, INT, struck_until, 0) \
	F(int64_t, INT, flash_from, -100000) \
	F(int64_t, INT, flash_ms, 167) \
	F(bool, BOOL, _was_infected, false) \
	F(bool, BOOL, _dead, false) \
	F(bool, BOOL, has_shared_meter, false) \
	F(StringName, STRING_NAME, killed_by, StringName()) \
	F(int64_t, INT, slot, -1)

#define CORE_FIELD(type, variant, name, initial) \
	type name = initial; \
	type get_##name() const { return name; } \
	void set_##name(const type &v) { name = v; }
	INFECTION_EXPORT_FIELDS(CORE_FIELD)
	INFECTION_RUNTIME_FIELDS(CORE_FIELD)
#undef CORE_FIELD

	Ref<CrowdInfectionSim> batch;
	Ref<CrowdInfectionSim> get_batch() const { return batch; }
	void set_batch(const Ref<CrowdInfectionSim> &v) { batch = v; }

	inline bool is_ordinary() const {
		return !has_shared_meter && ward_left == 0.0 && gain_cap <= 0.0 && cleanse_rate <= 0.0;
	}
};

} // namespace godot
