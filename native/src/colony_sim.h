// ColonySim: the Colony's follower rats as one GDExtension object.
//
// The seam is data in, events out. Each frame the Colony (colony.gd) hands
// the sim plain data (configure() for tuning, set_lead() / set_townsfolk() /
// set_corpses() / set_houses() / set_danger_zones() / set_surge() for this
// frame), calls step(), then applies flush_events(): Bites, deaths, births,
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
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_int64_array.hpp>
#include <godot_cpp/variant/packed_vector3_array.hpp>
#include <godot_cpp/variant/vector3.hpp>

#include "sim_core.h"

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
	};
	plaag::SimCore core;
	Batch batches[plaag::BATCHES];

	void set_batch(int b, const Ref<MultiMesh> &mm);
	void upload();
	int index_of(int rat_id) const { return core.rats.index(rat_id); }

protected:
	static void _bind_methods();

public:
	ColonySim();

	// ---- setup and per-frame inputs
	void configure(const Dictionary &params);
	void set_multimeshes(const Ref<MultiMesh> &adults, const Ref<MultiMesh> &pups);
	// One MultiMesh per Breed (Bloaters, Plague-bearers, Sewer Brutes, Runners).
	// Without them (empty, or nulls) Breed Adults are drawn with the plain Adults.
	void set_breed_multimeshes(const Array &meshes);
	void set_nav_grid(const Dictionary &grid);
	void set_lead(const Vector3 &position, const Vector3 &velocity, float max_speed, float frenzy_mult);
	void set_townsfolk(const PackedInt64Array &handles, const PackedVector3Array &positions);
	void set_corpses(const PackedInt64Array &handles, const PackedVector3Array &positions,
			const PackedInt32Array &meals_left, const PackedInt32Array &max_meals);
	void set_houses(const PackedInt64Array &handles, const PackedVector3Array &doors,
			const PackedVector3Array &normals, const PackedInt32Array &living);
	void set_danger_zones(const PackedFloat32Array &zones);
	void set_surge(bool surging, const PackedVector3Array &targets);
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
	int darts() const { return core.darts; }
	void relayout();
	int rat_count() const { return core.rats.count; }
	int adult_count() const { return core.rats.adult_count; }
	int pup_count() const { return core.rats.pup_count; }
	int outdoor_count() const;
	float feed_progress(int64_t handle) const {
		const int i = core.corpse_at(handle);
		return i >= 0 && core.rats.count > 0 ? core.corpse_feed_progress[i] : 0.0f;
	}
	int active_feeders() const { return core.active_feeders; }
	float max_corpse_eaten() const { return core.max_corpse_eaten; }
	PackedInt32Array rat_ids() const;
	PackedInt32Array lure_adults(const Vector3 &from, const Vector3 &to, float width, int limit);
	void lure_goal(int id, const Vector3 &goal);
	void release_lure(int id);
	bool has_rat(int rat_id) const { return index_of(rat_id) >= 0; }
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
