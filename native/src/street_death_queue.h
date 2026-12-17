#pragma once

#include <cmath>
#include <cstdint>
#include <vector>

#include <godot_cpp/classes/random_number_generator.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/templates/hash_map.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/packed_int64_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/string.hpp>
#include <godot_cpp/variant/string_name.hpp>
#include <godot_cpp/variant/transform3d.hpp>
#include <godot_cpp/variant/vector2.hpp>
#include <godot_cpp/variant/vector3.hpp>

#include "blight_field.h"
#include "colony_sim.h"
#include "ink_motes.h"
#include "nav_field_ops.h"
#include "street_body.h"
#include "street_heap.h"
#include "street_stains.h"
#include "street_walk.h"
#include "town_targets.h"

namespace godot {
class StreetStrikes;
class InfectionCore;

// Native death queue and batch flusher for ordinary Crowd deaths.
// Preserves exact RNG draw order, body stacking, corpse placement and payouts
// while eliminating per-death GDScript signal fan-out and array shifts.
class StreetDeathQueue : public RefCounted {
	GDCLASS(StreetDeathQueue, RefCounted)

	struct BodyRole {
		std::vector<Ref<StreetBody>> ring;
		int next = 0;
		int end = 0;
		Vector3 head_local;
		Vector3 feet_local;
		bool end_dirty = false;
	};

	struct QueuedMote {
		Vector3 pos;
		double amount = 0.0;
	};

	struct TitanSlot {
		uint64_t id = 0;
		int64_t kills = 0;
		int64_t stage = 0;
		bool is_wheel = false;
		bool skip_growth = false;
		bool dirty = false;
	};

	struct SiteZone {
		Vector3 at;
		double r2 = 0.0;
	};

	// Scene objects by instance_id (safe across scene reload).
	uint64_t crowd_id = 0;
	uint64_t director_id = 0;
	uint64_t effects_id = 0;
	uint64_t bodies_id = 0;
	uint64_t figures_id = 0;
	uint64_t gnaws_id = 0;
	uint64_t finds_id = 0;
	uint64_t chain_id = 0;
	uint64_t rites_id = 0;
	uint64_t sources_id = 0;
	uint64_t lead_id = 0;
	uint64_t vigil_id = 0;
	uint64_t breeds_id = 0;
	uint64_t colony_id = 0;
	uint64_t probe_id = 0;
	uint64_t strikes_id = 0;
	uint64_t pressure_id = 0;
	bool defer_retires = false;

	// Native references.
	Ref<StreetFalls> flung;
	Ref<StreetHeap> body_field;
	Ref<StreetStains> stains_ring;
	Ref<BlightField> blight_field;
	Ref<NavFieldOps> nav_ops;
	Ref<ColonySim> colony_sim;
	Ref<TownTargets> town_targets;
	Ref<InkMotes> strokes_motes;
	Ref<RandomNumberGenerator> crowd_dice;
	Ref<RandomNumberGenerator> motes_dice;
	Ref<RandomNumberGenerator> finds_dice;
	Ref<RandomNumberGenerator> gnaws_dice;

	// Configuration / per-tick synced flags.
	bool active = false;
	bool simple_area = false;
	bool has_figures = false;
	bool hud_news = false;
	bool probe_active = false;
	bool director_ended = false;
	bool director_has_stats_listeners = false;
	bool director_single_bite_listener = false;
	int64_t director_bites_per_spawn = 0;
	bool effects_simple_bite = true;
	bool arms_active = false;
	bool any_body_end_dirty = false;
	bool any_titan_dirty = false;
	bool wyrm_egg_active = false;
	bool breeds_swell_active = false;
	bool reduce_motion = false;
	bool vfx_full = true;
	bool vfx_ready = false;

	// Body ring cache.
	HashMap<String, BodyRole> body_roles;
	int64_t delta_lying = 0;
	int64_t delta_total_bodies = 0;

	// Gnaws / VFX state.
	double gnaws_clock = 0.0;
	double gnaws_jolt_at = -INFINITY;
	int64_t delta_gnaws_least = 0;
	int64_t delta_gnaws_jolts = 0;
	Vector3 vfx_cam_up = Vector3(0.0f, 1.0f, 0.0f);
	double vfx_ground_y = -1.0;
	double vfx_bite_lift_alpha = 0.2625;

	// Meal tick counter (mirrored from Crowd._meal_tick).
	int64_t meal_tick = 1;

	// Finds cache.
	double director_elapsed = 0.0;
	double finds_grace = 45.0;
	double finds_luck = 0.0;
	PackedVector2Array finds_positions;

	// Chain state.
	int64_t chain_length = 0;
	int64_t chain_tier = 0;
	int64_t chain_longest = 0;
	int64_t chain_best_tier = 0;
	double chain_left = 0.0;
	bool chain_dirty = false;

	// Effects state.
	double human_births = 0.0;
	int64_t death_pups = 0;
	int64_t carrion_tide = 0;
	int64_t carrion_deaths = 0;
	double burst = 0.0;
	double burst_power = 0.0;
	double rosary = 0.0;
	double runner_evolved = 0.0;
	double might = 1.0;
	double lasting = 1.0;
	double effects_clock = 0.0;
	bool orchard = false;
	bool bubo_active = false;
	double lead_burst_bonus = 0.0;
	int64_t colony_follower_cap = 100;
	int64_t colony_adult_count = 0;
	bool effects_dirty = false;
	double bite_crown = 0.0;
	double bite_king = 0.0;
	double bite_tide = 0.0;
	double bite_lancet = 0.0;
	double bite_chain = 0.0;
	double bite_shard = 0.0;
	double bite_overbite = 0.0;
	int64_t effects_bite_counter = 0;
	bool effects_bite_counter_dirty = false;

	// Arms / Titans / Rites state.
	bool arms_complex_on_death = false;
	std::vector<TitanSlot> titans;
	std::vector<SiteZone> rites_sites;

	// Pending Director / Vigil / Lead / Arms deltas.
	int64_t delta_pestilence = 0;
	int64_t delta_bones = 0;
	int64_t delta_dead = 0;
	int64_t delta_infected_add = 0;
	int64_t delta_infected_sub = 0;
	int64_t delta_director_bites = 0;
	int64_t delta_arms_bites = 0;
	int64_t known_dead = 0;
	double pending_repay = 0.0;
	bool lead_killed_flag = false;
	bool lead_combat_flag = false;

	// Batched queues.
	Array crowd_people;
	Array crowd_idle;
	Array arms_jobs;
	std::vector<QueuedMote> mote_queue;
	std::vector<StreetWalker *> retire_queue;

	bool finds_near(const Vector3 &at) const;
	void ensure_vfx();

protected:
	static void _bind_methods();

public:
	void setup_round(Object *crowd, Object *director, Object *effects, Object *bodies,
			Object *figures, Object *gnaws, Object *finds, Object *chain, Object *rites,
			Object *sources, Object *lead, Object *vigil, Object *breeds, Object *colony,
			Node *strikes, const Ref<StreetFalls> &p_flung, const Ref<StreetHeap> &p_body_field,
			const Ref<StreetStains> &p_stains_ring, const Ref<BlightField> &p_blight_field,
			const Ref<ColonySim> &p_colony_sim, const Ref<TownTargets> &p_town_targets,
			const Ref<RandomNumberGenerator> &p_crowd_dice, const Ref<RandomNumberGenerator> &p_motes_dice,
			const Ref<RandomNumberGenerator> &p_finds_dice, const Ref<RandomNumberGenerator> &p_gnaws_dice,
			bool p_simple_area, bool p_has_figures);

	void set_probe(Object *probe);
	void set_pressure(Object *pressure);
	void set_defer_retires(bool defer) { defer_retires = defer; }
	void set_hud_news(bool news) { hud_news = news; }
	void set_nav(const Ref<NavFieldOps> &ops) { nav_ops = ops; }
	void set_vfx(const Ref<InkMotes> &strokes, double lift_alpha, double ground_y, bool full);
	void update_frame_state(const Vector3 &cam_up, bool full, bool p_reduce_motion,
			double p_gnaws_clock, double p_director_elapsed, bool p_director_ended,
			int64_t p_known_dead, double p_effects_clock, int64_t p_follower_cap, int64_t p_meal_tick);

	void set_meal_tick(int64_t t) { meal_tick = t; }
	void set_known_dead(int64_t d) { known_dead = d + delta_dead; }
	void set_effects_clock(double c) { effects_clock = c; }
	void set_director_elapsed(double e) { director_elapsed = e; }
	void set_wyrm_egg_active(bool v) { wyrm_egg_active = v; }
	void set_breeds_swell_active(bool v) { breeds_swell_active = v; }
	void set_effects_bite_simple(bool v) { effects_simple_bite = v; }
	void set_effects_bite_params(double crown, double king, double tide, double lancet,
			double chain, double shard, double overbite, int64_t bite_counter);
	void set_effects_bite_counter(int64_t c) { effects_bite_counter = c; effects_bite_counter_dirty = false; }
	void set_colony_adult_count(int64_t n) { colony_adult_count = n; }
	void set_arms_active(bool v) { arms_active = v; }
	void set_finds_state(double grace, double luck, const PackedVector2Array &positions);
	void set_chain_state(int64_t length, int64_t tier, double left, int64_t longest, int64_t best_tier);
	void set_effects_state(double p_human_births, int64_t p_death_pups, int64_t p_carrion_tide,
			int64_t p_carrion_deaths, double p_burst, double p_burst_power, bool p_orchard,
			bool p_bubo_active, double p_rosary, double p_runner_evolved, double p_might,
			double p_lasting, double p_lead_burst_bonus);
	void set_arms_state(bool complex_on_death, const Array &titan_nodes);
	void set_rites_sites(const PackedVector3Array &positions, const PackedFloat32Array &radii_sq);

	void register_body_role(const String &role, const Array &ring, const Vector3 &head_local, const Vector3 &feet_local);
	void set_body_end(const String &role, int end);
	int get_body_end(const String &role) const;

	bool can_rest_native() const { return active && has_figures && bodies_id != 0; }
	void rest_native(const String &role, const Transform3D &xf, double seed_value, StreetMeal *meal, bool gnaw);
	void rest_script(const String &role, const Transform3D &xf, double seed_value, Node3D *meal, bool gnaw);

	// Fast native entry points called from StreetStrikes::apply_core / bite_host.
	bool try_handle_infected(StreetWalker *p);
	bool try_handle_bitten(StreetWalker *p, InfectionCore *core, double gained);
	bool try_handle_death(StreetWalker *p, InfectionCore *core, const StringName &source);

	bool has_pending_counters() const {
		return delta_pestilence != 0 || delta_dead != 0 || delta_bones != 0 ||
				delta_infected_add != 0 || delta_infected_sub != 0 ||
				delta_director_bites != 0 || delta_arms_bites != 0 ||
				chain_dirty || effects_dirty || effects_bite_counter_dirty ||
				any_titan_dirty || any_body_end_dirty ||
				delta_lying != 0 || delta_total_bodies != 0 ||
				delta_gnaws_least != 0 || delta_gnaws_jolts != 0 || pending_repay != 0.0 ||
				lead_killed_flag || lead_combat_flag;
	}
	bool has_pending_retires() const { return !retire_queue.empty(); }
	bool has_pending_motes() const { return !mote_queue.empty(); }

	void flush_retires();
	void flush_motes();
	void sync_counters();
	void flush_all();
};

} // namespace godot
