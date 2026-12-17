// ColonySim: the Colony's follower rats as one GDExtension object.
//
// The seam is data in, events out. Each frame the Colony (colony.gd) hands
// the sim plain data (configure() for tuning, set_lead() / set_townsfolk() /
// set_corpses() / set_houses() / set_danger_zones() / set_surge() for this
// frame), calls begin_step/finish_step or step(), then applies flush_events():
// Bites, deaths, births,
// maturings, meals and house Bites. The sim never touches game nodes except
// the two rat MultiMeshes it packs.
//
// Every rat has a stable int id (never reused within a Round); outside code
// reads and changes rats by id, never by array index.
#pragma once

#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_float64_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_int64_array.hpp>
#include <godot_cpp/variant/packed_vector3_array.hpp>
#include <godot_cpp/variant/vector3.hpp>

#include <vector>

#include "sim_core.h"
#include "nav_field_ops.h"
#include "town_targets.h"

using namespace godot;

class ColonySim : public RefCounted {
	GDCLASS(ColonySim, RefCounted)

public:
	enum State {
		STATE_FOLLOW = plaag::FOLLOW,
		STATE_FEED = plaag::FEED,
		STATE_RAID_GO = plaag::RAID_GO,
		STATE_FUNNEL_IN = plaag::FUNNEL_IN,
		STATE_INSIDE = plaag::INSIDE,
		STATE_POUR_OUT = plaag::POUR_OUT,
	};

private:
	// A MultiMesh the sim packs (plaag::BATCH_*), and its own room: grown by
	// doubling to what it shows, so each frame's upload is only as big as its batch.
	struct Batch {
		Ref<MultiMesh> mm;
		PackedFloat32Array upload;
		int room = 0;
		int last_visible = -1;
	};
	// Own the packed storage behind core.nav's read-only views.
	std::shared_ptr<const NavGridData> field;
	void install_grid(std::shared_ptr<const NavGridData> grid, float wall_cell, float flow_cell, bool patch);
	plaag::SimCore core;
	// Main thread owns the pending targets and grid. The pool task only
	// reads/writes plain simulation data and never calls back into Godot.
	Ref<TownTargets> pending;
	float step_delta = 0;
	bool measure_prepare = false;
	int64_t prepare_us = 0;
	int64_t task = -1;
	static void prepare(void *instance);
	void barrier() const {
		if (pending.is_valid()) const_cast<ColonySim *>(this)->finish_step();
	}
	Batch batches[plaag::BATCHES];

	void set_batch(int b, const Ref<MultiMesh> &mm);
	void upload();
	PackedVector3Array kill_marked(const std::vector<int> &victims);
	int index_of(int rat_id) const { return core.rats.index(rat_id); }

protected:
	static void _bind_methods();

public:
	ColonySim();
	~ColonySim() override;
	void begin_step(double delta, const Ref<TownTargets> &snapshot, bool measure);
	int64_t finish_step();
	int64_t last_prepare_us() const { barrier(); return prepare_us; }

	// ---- setup and per-frame inputs
	void configure(const Dictionary &params);
	void set_multimeshes(const Ref<MultiMesh> &adults, const Ref<MultiMesh> &pups);
	// One MultiMesh per Breed (Bloaters, Plague-bearers, Sewer Brutes, Runners).
	// Without them (empty, or nulls) Breed Adults are drawn with the plain Adults.
	void set_breed_multimeshes(const Array &meshes);
	void set_nav_grid(const Dictionary &grid);
	void set_nav_grid_from_native(const Ref<NavFieldOps> &ops, bool patch);
	static bool pocket_sealed(const PackedByteArray &solid, const PackedInt32Array &overlay,
			Vector2i size, Vector2 origin, double cell, Vector2 lead, int min_cells, double min_reach);
	void set_lead(const Vector3 &position, const Vector3 &velocity, float max_speed, float frenzy_mult);
	void set_townsfolk(const PackedInt64Array &handles, const PackedVector3Array &positions);
	void set_corpses(const PackedInt64Array &handles, const PackedVector3Array &positions,
			const PackedInt32Array &meals_left, const PackedInt32Array &max_meals);
	void set_houses(const PackedInt64Array &handles, const PackedVector3Array &doors,
			const PackedVector3Array &normals, const PackedInt32Array &living);
	void set_danger_zones(const PackedFloat32Array &zones);
	void set_surge(bool surging, const PackedVector3Array &targets);
	// The pointed spot of a Surge; a non-finite x puts it back round the Lead Rat.
	void set_surge_point(const Vector3 &at);
	void refresh_surge_targets(const PackedInt64Array &slots);
	void clear_surge_targets();

	// ---- the frame
	void step(double delta);
	bool has_events() const;
	Dictionary flush_events();

	// ---- rats by id
	// `breed` -1 rolls the rat's Breed from the births' shares (docs/adr/0009).
	int add_rat(bool pup, const Vector3 &position, int breed);
	int rat_breed(int rat_id) const;
	void set_rat_breed(int rat_id, int breed);
	// Living rats of each Breed (PLAIN first), all or Adults only.
	PackedInt32Array breed_counts(bool adults_only) const;
	int darts() const { barrier(); return core.darts; }
	// Black Lightning: leaps begun this Round, and one rat's leap from `from` (or
	// where it stands, if `from` is not finite) to `to` in `time` s, `height` m
	// high at the top, nose first. It lands where it leapt to.
	int leaps() const { barrier(); return core.leaps; }
	void leap(int rat_id, const Vector3 &from, const Vector3 &to, float time, float height);
	// The ids of the nearest outdoor Adults of `breed` within `reach` of `at` that
	// are on their feet (not thrown, leaping or knocked), `most` at most, nearest first.
	PackedInt32Array nearest_of_breed(int breed, const Vector3 &at, float reach, int most) const;
	// Outdoor rats in a `size` x `size` grid of `cell` m squares centred on
	// `center` (row-major, z rows), each count held at 255 (Black Fog's clearing).
	PackedByteArray rat_density(const Vector3 &center, float cell, int size) const;
	// Sewer Kings: living Brute Adults by the meals they have grown by (0 first),
	// and the meals that grew one this Round.
	PackedInt32Array grown_counts() const;
	int king_meals() const { barrier(); return core.king_meals; }
	// Dev and films: a Brute Adult grown by `meals` at once (its wounds kept).
	void set_rat_grown(int rat_id, int meals);
	void relayout();
	int rat_count() const { barrier(); return core.rats.count; }
	int adult_count() const { barrier(); return core.rats.adult_count; }
	int pup_count() const { barrier(); return core.rats.pup_count; }
	int outdoor_count() const;
	float feed_progress(int64_t handle) const {
		barrier();
		const int i = core.corpse_at(handle);
		return i >= 0 && core.rats.count > 0 ? core.corpse_feed_progress[i] : 0.0f;
	}
	int active_feeders() const { barrier(); return core.active_feeders; }
	float max_corpse_eaten() const { barrier(); return core.max_corpse_eaten; }
	Dictionary weigh_contacts(const Array &fighters, const PackedFloat64Array &reach,
			const Vector3 &lead, double surge_squared, const PackedFloat32Array &weights,
			const Dictionary &scattered, const PackedVector3Array &giants, double giant_weight) const;
	PackedInt32Array rat_ids() const;
	PackedInt32Array lure_adults(const Vector3 &from, const Vector3 &to, float width, int limit);
	void set_net(int64_t id, const Vector3 &at, float radius);
	void lure_goal(int id, const Vector3 &goal);
	void release_lure(int id);
	bool has_rat(int rat_id) const { barrier(); return index_of(rat_id) >= 0; }
	Vector3 rat_position(int rat_id) const;
	void set_rat_position(int rat_id, const Vector3 &position);
	float rat_hp(int rat_id) const;
	void set_rat_hp(int rat_id, float hp);
	float rat_maturity(int rat_id) const;
	void set_rat_maturity(int rat_id, float maturity);
	bool rat_is_pup(int rat_id) const;
	int rat_state(int rat_id) const;
	Dictionary rat_info(int rat_id) const;
	bool damage_rat(int rat_id, float damage);
	void kill_rat(int rat_id);
	PackedVector3Array kill_in_lane(const Vector3 &start, const Vector3 &end, double half_width);
	PackedVector3Array kill_in_marks(const PackedVector3Array &centres, double radius, const Vector3 &direction, double half, double feet);
	PackedVector3Array rat_positions(bool pups) const;

	// ---- Hide & Raid
	void hide_all_in(int64_t house, const Vector3 &door, const Vector3 &normal);
	void pour_all_out(int64_t house, const Vector3 &door, const Vector3 &normal);
	int raid_available_count() const;
	int start_raid(int64_t house, const Vector3 &door, const Vector3 &normal, int max_n, float duration);
	PackedInt64Array raid_house_handles() const;
	int raiders_inside() const;

	// ---- queries and strikes (outdoor rats only)
	Dictionary query_crowd(const Vector3 &center, float radius) const;
	PackedVector3Array mote_pickups(const PackedVector3Array &points, float radius) const;
	Vector3 nearest_follower(const Vector3 &center, float radius) const;
	int hit_circle(const Vector3 &center, float radius, bool pups_only, float damage);
	int hit_circles(const PackedVector3Array &centres, float radius, float damage);
	int hit_arc(const Vector3 &origin, const Vector3 &dir, float radius, float half_angle, float feet_radius, bool pups_only, float damage);
	int sweep_arc(const Vector3 &origin, const Vector3 &dir, float radius, float half_angle, float feet_radius, float strength, float pup_damage);
	// A heavy blow: kills the nearest rats within `core` (`most` at most; returns where they
	// were) and throws the others within `ring` through the air, the nearest `strength` metres.
	PackedVector3Array blast(const Vector3 &at, float core, int most, float ring, float strength, const Vector3 &ahead, float half);
	int knockback_circle(const Vector3 &from, float radius, float strength, bool kill_pups, float pup_damage);
	bool hit_one_near(const Vector3 &at, float radius, float damage);
	PackedVector3Array sample_adult_positions(int max_out);
	Array random_runner();
	// The Follow at a glance (the F7 tuner and tests): pooled, stopped, the
	// stream's length now, how much has drained in, its packing density.
	Dictionary follow_state() const;
};

VARIANT_ENUM_CAST(ColonySim::State);
