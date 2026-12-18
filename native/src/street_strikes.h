#pragma once

#include <unordered_set>
#include <vector>
#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/classes/script.hpp>
#include <godot_cpp/variant/typed_array.hpp>
#include "impact_ring.h"

namespace godot {
class StreetWalker;
class InfectionCore;
class StreetDeathQueue;

// StreetArms and its nested callbacks see one set of live budgets. A Bite
// can start another sweep, change its target's armour or retire its Band.
class StreetStrikes : public Node {
	GDCLASS(StreetStrikes, Node)

	uint64_t run_id = 0, overlay_id = 0;
	Ref<ImpactRing> impact_ring;
	Ref<Script> meter_type, bite_type;
	double height = 0;
	int64_t accent = 0, calm_gap = 0, gap = 0;
	uint64_t cached_tick = 0;
	int64_t cached_now = 0;
	bool cached_calm = false, cached_pinned = false, pinned_checked = false;
	bool overlay_valid = false;
	int tick_cache_depth = 0;
	static bool swiping;
	bool measure = false, in_strike = false;
	int64_t strike_us = 0, numbers = 0;
	void refresh_tick_cache();
	// colony_hit false: a hit that is not the Colony's (InfectionComponent._mark_hit).
	void mark(StreetWalker *person, InfectionCore *core, double gained, bool colony_hit = true);
	void number(StreetWalker *person, double amount, bool colony_hit = true);
	void apply_core(StreetWalker *person, InfectionCore *core, double next_raw, const StringName &source = StringName());
	static bool ordinary(Object *inf);

	// One admission window per live physics step, including every intervening
	// process frame. See the Late 2 measurements in lane A10.
	static constexpr int AREA_BUDGET = 352, SWEEP_BUDGET = 13;
	struct Impact {
		uint64_t person;
		int64_t ticket, generation;
		String kind;
		Vector3 origin;
		double force, power;
		bool sweep;
	};
	std::vector<Impact> pending, due;
	std::unordered_set<uint64_t> miasma_hit;
	int contacts = 0, sweeps = 0, expired = 0;
	bool carry(StreetWalker *person, double power, bool sweep);
	void strike(Node3D *person, Object *inf, double power);

protected:
	static void _bind_methods();

public:
#define STRIKE_FIELDS(F) \
	F(int64_t, INT, tests, 0) \
	F(int64_t, INT, hits, 0) \
	F(int64_t, INT, proc_hits, 0) \
	F(int64_t, INT, depth, 0) \
	F(int64_t, INT, peak_depth, 0) \
	F(int64_t, INT, bites, 0) \
	F(int64_t, INT, intake, 0) \
	F(int64_t, INT, peak_jobs, 0) \
	F(int64_t, INT, dropped, 0) \
	F(String, STRING, cause, String()) \
	F(Vector3, VECTOR3, blast_at, Vector3()) \
	F(double, FLOAT, blast_force, 0.0)

#define STRIKE_FIELD(type, variant, name, initial) \
	type name = initial; \
	type get_##name() const { return name; } \
	void set_##name(const type &v) { name = v; }
	STRIKE_FIELDS(STRIKE_FIELD)
#undef STRIKE_FIELD

	Ref<StreetDeathQueue> death_queue;
	void set_death_queue(const Ref<StreetDeathQueue> &dq);
	Ref<StreetDeathQueue> get_death_queue() const;
	void lock_tick_cache();
	void unlock_tick_cache();
	void profile_strikes(bool enabled) {
		measure = enabled;
		strike_us = numbers = 0;
	}
	int64_t strike_time() const { return strike_us; }
	int64_t strike_numbers() const { return numbers; }
	void setup_hits(Node *run, const Ref<Script> &meter, const Ref<Script> &bite, const Ref<Script> &hit,
			double number_height, int64_t hit_ms, int64_t normal_gap, int64_t reduced_gap);
	int begin_hits();
	int expired_hits() const { return expired; }
	void land(Node3D *person, double power, const String &kind, int generation, int budget, bool sweep = false);
	void plague(Node3D *person, Object *inf, double rate, double chunk, bool area = false);
	void plague_walker(StreetWalker *walker, InfectionCore *core, double rate, double chunk, bool area = false);
	void dot_plague(StreetWalker *walker, InfectionCore *core, double report_amount, double after);
	void bite_host(Node3D *person, Object *inf, double chunk, double bonus, const StringName &source = StringName());
	int crush(const Array &people, const Vector3 &at, double radius);
	void miasma_reset();
	int miasma_step(const Vector3 &from, double r2, double amount);
	static TypedArray<Node3D> swipe_targets(Node3D *owner, Vector3 direction, double length, double half_width);
	static Node3D *swipe(Node3D *owner, const TypedArray<Node3D> &people, Vector3 origin);
};
} // namespace godot
