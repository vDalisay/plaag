// Endless street actors keep their usual nodes and Infection signals. The hot
// movement fields are shared with GDScript, including direct writes by Rites.
#pragma once
#include <chrono>
#include <godot_cpp/classes/random_number_generator.hpp>
#include <godot_cpp/variant/packed_int64_array.hpp>

#include <unordered_map>
#include <vector>

#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/templates/hash_map.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/callable.hpp>
#include <godot_cpp/variant/rect2.hpp>

#include "street_pose_buffer.h"
#include "nav_field_ops.h"
#include "infection_core.h"
#include "colony_sim.h"

namespace godot {
class StreetWalk;
class StreetDeathQueue;
class StreetFalls;

class StreetBand : public RefCounted {
	GDCLASS(StreetBand, RefCounted)

protected:
	static void _bind_methods();

public:
	int64_t dead = 0;
	int64_t living = 0;
	double price = 0.0;
	bool cordon_active = false;
	int64_t alive_count = 0;
	int64_t tier = 0;
	int64_t bitten = 0;
	Vector3 middle;
	double contact_reach = 0.0;
	double blows = 0.0;
	bool hue_and_cry = false;
	Vector3 anchor;
	Vector3 heading = Vector3(1, 0, 0);
	double speed = 2.0;
	int64_t columns = 2;
	double held = 0.0;
	Vector3 front;
	bool roused = false;

	int64_t get_dead() const { return dead; }
	void set_dead(int64_t v) { dead = v; }
	int64_t get_living() const { return living; }
	void set_living(int64_t v) { living = v; }
	double get_price() const { return price; }
	void set_price(double v) { price = v; }
	bool get_cordon_active() const { return cordon_active; }
	void set_cordon_active(bool v) { cordon_active = v; }
	int64_t get_alive_count() const { return alive_count; }
	void set_alive_count(int64_t v) { alive_count = v; }
	int64_t get_tier() const { return tier; }
	void set_tier(int64_t v) { tier = v; }
	int64_t get_bitten() const { return bitten; }
	void set_bitten(int64_t v) { bitten = v; }
	Vector3 get_middle() const { return middle; }
	void set_middle(const Vector3 &v) { middle = v; }
	double get_contact_reach() const { return contact_reach; }
	void set_contact_reach(double v) { contact_reach = v; }
	double get_blows() const { return blows; }
	void set_blows(double v) { blows = v; }
	bool get_hue_and_cry() const { return hue_and_cry; }
	void set_hue_and_cry(bool v) { hue_and_cry = v; }
	Vector3 get_anchor() const { return anchor; }
	void set_anchor(const Vector3 &v) { anchor = v; }
	Vector3 get_heading() const { return heading; }
	void set_heading(const Vector3 &v) { heading = v; }
	double get_speed() const { return speed; }
	void set_speed(double v) { speed = v; }
	int64_t get_columns() const { return columns; }
	void set_columns(int64_t v) { columns = v; }
	double get_held() const { return held; }
	void set_held(double v) { held = v; }
	Vector3 get_front() const { return front; }
	void set_front(const Vector3 &v) { front = v; }
	bool get_roused() const { return roused; }
	void set_roused(bool v) { roused = v; }
};

class StreetWalker : public Node3D {
	GDCLASS(StreetWalker, Node3D)

protected:
	static void _bind_methods();

public:
// What the Crowd's step reads every tick; the rest of a person is in crowd_person.gd.
#define WALKER_FIELDS(F) \
	F(bool, BOOL, may_fight, false) \
	F(Vector2, VECTOR2, slot, Vector2()) \
	F(Vector3, VECTOR3, spot, Vector3()) \
	F(Vector3, VECTOR3, detour, Vector3()) \
	F(double, FLOAT, flee_wait, 0.0) \
	F(double, FLOAT, blind_left, 0.0) \
	F(int64_t, INT, held_pose, -1) \
	F(Transform3D, TRANSFORM3D, held_xf, Transform3D()) \
	F(Vector3, VECTOR3, velocity, Vector3()) \
	F(int64_t, INT, order, 0) \
	F(int64_t, INT, state, 0) \
	F(bool, BOOL, held, false) \
	F(double, FLOAT, side, 1.0) \
	F(int64_t, INT, task, 0) \
	F(double, FLOAT, wait, 0.0) \
	F(double, FLOAT, cooldown, 0.0) \
	F(double, FLOAT, touch_left, 0.0) \
	F(double, FLOAT, warned, 0.0) \
	F(double, FLOAT, field_left, 0.0) \
	F(double, FLOAT, detour_left, 0.0) \
	F(double, FLOAT, still, 0.0) \
	F(int64_t, INT, tries, 0) \
	F(Vector3, VECTOR3, mark, Vector3()) \
	F(Vector3, VECTOR3, perch, Vector3()) \
	F(double, FLOAT, yaw, 0.0) \
	F(double, FLOAT, size, 1.0) \
	F(double, FLOAT, seed_value, 0.0) \
	F(double, FLOAT, flight, 0.0) \
	F(double, FLOAT, flown, 0.0) \
	F(double, FLOAT, bitten_at, -10.0) \
	F(bool, BOOL, inward, false) \
	F(bool, BOOL, fallen, false) \
	F(String, STRING, role, String()) \
	F(String, STRING, prop, String()) \
	F(String, STRING, kind, String()) \
	F(String, STRING, dropped_prop, String()) \
	F(int64_t, INT, ticket, 0) \
	F(bool, BOOL, is_townsfolk, false) \
	F(bool, BOOL, has_band, false) \
	F(bool, BOOL, plated, false) \
	F(bool, BOOL, crowd_watched, false) \
	F(bool, BOOL, director_watched, false) \
	F(bool, BOOL, pending_retire, false) \
	F(bool, BOOL, door_active, false) \
	F(bool, BOOL, custom_death, false)

#define WALKER_FIELD(type, variant, name, initial) \
	type name = initial; \
	type get_##name() const { return name; } \
	void set_##name(const type &v) { name = v; }
	WALKER_FIELDS(WALKER_FIELD)
#undef WALKER_FIELD

	Object *meter = nullptr; // their Infection, a child of this node
	InfectionCore *core = nullptr;
	Object *get_meter() const { return meter; }
	void set_meter(Object *v) {
		meter = v;
		core = dynamic_cast<InfectionCore *>(v);
	}
	double sick() const {
		if (core) return core->value;
		static const StringName value("value");
		return meter ? double(meter->get(value)) : 0.0;
	}
	bool fights() const { return may_fight && task != 0; }
	bool flashed = false;
	bool in_flashed = false;
	bool knocked = false; // the Watch's iron has given at 25 this life (on_wounded)
	uint64_t targets_owner = 0;
	StreetPoseBuffer *cached_role_buf = nullptr;
	String cached_role_key;
	StreetPoseBuffer *cached_prop_buf = nullptr;
	String cached_prop_key;
	uint64_t cached_walk_gen = 0;
	Ref<StreetBand> band_ref;
	Ref<StreetBand> get_band_ref() const { return band_ref; }
	void set_band_ref(const Ref<StreetBand> &v) { band_ref = v; }
	Ref<StreetWalk> hit_walk;
	Callable shed_cb;
	void watch_hits(const Ref<StreetWalk> &walk, const Callable &shed);
	void on_struck();
	void on_wounded(double val);
	void clear_flash() { flashed = false; }
};

class StreetMeal : public Node3D {
	GDCLASS(StreetMeal, Node3D)

protected:
	static void _bind_methods();

public:
	int64_t max_meals = 1;
	bool max_gorge = false;
	Ref<StreetFalls> pool;
	int64_t pool_slot = -1;
	int64_t meals_left = 0;
	double age = 0.0;
	bool eaten = false;
	int64_t generation = 0;
	bool in_corpses_group = false;

	int64_t get_max_meals() const { return max_meals; }
	void set_max_meals(int64_t v) { max_meals = v; }
	bool get_max_gorge() const { return max_gorge; }
	void set_max_gorge(bool v) { max_gorge = v; }
	Ref<StreetFalls> get_pool() const { return pool; }
	void set_pool(const Ref<StreetFalls> &v) { pool = v; }
	int64_t get_pool_slot() const { return pool_slot; }
	void set_pool_slot(int64_t v) { pool_slot = v; }
	int64_t get_meals_left() const { return meals_left; }
	void set_meals_left(int64_t v);
	double get_age() const { return age; }
	void set_age(double v) { age = v; }
	bool get_eaten() const { return eaten; }
	void set_eaten(bool v) { eaten = v; }
	int64_t get_generation() const { return generation; }
	void set_generation(int64_t v) { generation = v; }
	bool get_in_corpses_group() const { return in_corpses_group; }
	void set_in_corpses_group(bool v) { in_corpses_group = v; }
};

// Shared by the Crowd and its reusable meals. Neither the living order nor
// the order of landings may change when a fresh death reuses a meal.
class StreetFalls : public RefCounted {
	GDCLASS(StreetFalls, RefCounted)
	friend class StreetWalk;
	struct Fall {
		String role;
		Vector3 pos, vel;
		double t = 0, turn = 0, yaw, size, seed, spin, throe;
		uint64_t meal;
		int64_t generation, flash_from;
		bool swollen;
	};
	std::vector<Fall> flights;
	std::vector<int64_t> order;
	int limit = 0;

protected:
	static void _bind_methods();

public:
	std::vector<StreetMeal *> meal_ptrs;
	void setup(int capacity, int meals);
	void set_meals(const Array &meals_array);
	void age_meals(double delta, double meal_time);
	void release_meal(int slot);
	int next_meal(int64_t tick);
	int size() const { return int(flights.size()); }
	int capacity() const { return limit; }
	void launch(StreetWalker *person, Vector3 at, Vector3 velocity, double roll, bool swollen, Node3D *meal);
	void launch_native(StreetWalker *person, const Vector3 &at, const Vector3 &velocity, double roll, bool swollen, StreetMeal *meal);
};

class StreetWalk : public RefCounted {
	GDCLASS(StreetWalk, RefCounted)

	// Membership is sampled at the original 0.1 s beat. Read positions live:
	// an earlier walker can move, leave, or re-enter before its neighbour thinks.
	static constexpr int CELL_BUCKETS = 1024;
	static constexpr int CELL_MASK = CELL_BUCKETS - 1;
	struct CellNode {
		uint64_t key;
		uint64_t id;
		int next;
	};
	std::vector<int> cell_head;
	std::vector<int> cell_tail;
	std::vector<CellNode> cell_nodes;
	PackedByteArray walls;
	PackedFloat32Array wall_x, wall_z;
	Rect2 bounds;
	PackedInt32Array steps;
	Vector2i corner;
	int width = 0;
	std::vector<StreetWalker *> turns; // pooled nodes, valid until the end of advance()
	std::unordered_map<uint64_t, std::vector<Vector3>> bosses_near;
	std::vector<uint64_t> flashed_ids;
	double crowd_clock = 0.0;
	int alarms = 0;
	enum { AWAY, MARCH, MILL, PANIC, CHARGE, STRIKE, SWING, JAB, REEL, ALARM, ARM, SHELTER, STEP, ESCORT, POST };
	enum { NOTHING, RATS, LEAD, LINE, FLANK };
	Vector2 origin;
	Rect2 inner_bounds;
	Vector2i size;
	double wall_cell = 0.5;
	// Look up the actor's native String directly. Avoid converting every role
	// and prop to UTF-8 or allocating tag names per visible person.
	HashMap<String, Ref<StreetPoseBuffer>> batches;
	StreetPoseBuffer *buboes_buf = nullptr;
	StreetPoseBuffer *shout_buf = nullptr;
	uint64_t batches_gen = 0;
	Object *cached_crowd = nullptr;
	Object *cached_colony = nullptr;
	Object *cached_minds = nullptr;
	Object *cached_doors = nullptr;
	Ref<RandomNumberGenerator> cached_dice;
	Array cached_hostile;
	bool cached_abbey = false, cached_harbour = false, cached_fields = false, cached_pits = false;
	const String archer = "archer", elite = "elite", crew = "crew", flagellants = "flagellants";
	const String sores = "buboes", shout_mark = "shout";
	// The pennant on a pole that marks a hunter of the Lead Rat: never on the Watch.
	const String pennant = "hunter", town_guard = "town_guard", unplated = "unplated", lantern_watchman = "lantern_watchman";
	const StringName plated = "plated";
	Dictionary plate_meshes, plate_counts, plate_drawn;
	struct Plate {
		String key;
		Ref<MultiMesh> mesh;
		Array last;
		int count = 0, limit = 0;
		void place(const Transform3D &xf);
	};
	Plate plates[2];
	struct Split {
		int64_t act_count = 0, act_ns = 0, draw_count = 0, draw_ns = 0, other_ns = 0, total_ns = 0, copy_ns = 0;
	} split;
	struct Calls {
		Split *measure;
		Callable leave, resolve, archer, elite, held_elite, at_work;

		template<class... Args>
		void invoke(const Callable &fn, const Args &...args) const {
			if (!measure) {
				fn.call(args...);
				return;
			}
			const auto start = std::chrono::steady_clock::now();
			fn.call(args...);
			const auto ns = std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - start).count();
			if (&fn != &leave && &fn != &resolve) {
				++measure->draw_count;
				measure->draw_ns += ns;
			} else {
				measure->other_ns += ns;
			}
		}
	};
	struct Beat {
		Node3D *lead;
		Vector3 heading;
		double interval, clock, touch_gap, invulnerable;
		int64_t pose_clock;
		Rect2 behind, kept, view;
		bool redraw, calm, special, abbey, harbour, fields, pits, has_persistent_zone;
		Object *crowd, *colony, *minds, *doors;
		Ref<RandomNumberGenerator> dice;
		double late, exposed_for;
		Vector3 threat;
		Array hostile, people;
		PackedVector3Array incoming;
	};
	void unwall(StreetWalker *p) const;
	void prepare_room(const Array &bosses, double delta);
	void room(StreetWalker *p, double delta, bool move) const;
	void stuck(StreetWalker *p, const Beat &beat, double gap);
	void act(StreetWalker *p, const Beat &beat, Vector3 to, double gap);
	void startle(StreetWalker *p, const Beat &beat, bool warn);
	bool seek(StreetWalker *p, Object *doors, const Vector3 &danger);
	void shelter(StreetWalker *p, Object *doors, double slow);
	void march(StreetWalker *p, const Beat &beat, double gap, double slow);
	void mill(StreetWalker *p, const Beat &beat, double gap);
	void charge(StreetWalker *p, const Beat &beat, Vector3 to, double gap, double slow);
	void hold(StreetWalker *p, const Beat &beat, Vector3 to, double gap, double pace, bool watch);
	bool clear_of_fire_fast(StreetWalker *p, double pace, const PackedVector3Array &incoming, Object *colony, bool has_persistent) const;
	bool blocked(double x, double z) const;
	void decide(StreetWalker *p, const Beat &beat, const Calls &calls);
	void draw_person(StreetWalker *p, const Beat &beat, const Calls &calls, const Vector3 &at, Vector3 white = Vector3());
	StreetPoseBuffer *batch(const String &key) const;
	StreetPoseBuffer *role_batch(StreetWalker *p) const;
	StreetPoseBuffer *prop_batch(StreetWalker *p) const;
	bool open(const Vector3 &at, const Vector3 &dir, double reach) const;

protected:
	static void _bind_methods();

public:
	void set_paths(const PackedInt32Array &distances, Vector2i at, int side);
	int steps_at(Vector3 pos) const;
	Vector3 toward(Vector3 pos) const;
	Vector3 approach(StreetWalker *p, Vector3 goal, double gap, double speed) const;
	bool clear_of_fire(StreetWalker *p, double pace, const PackedVector3Array &incoming, Object *colony) const;
	void flee(StreetWalker *p, Node3D *lead, Object *colony, const Ref<RandomNumberGenerator> &dice, Vector3 threat);
	void scare(StreetWalker *p, Object *minds);
	void step_flung(const Ref<StreetFalls> &pool, double delta, bool redraw, bool calm, int64_t after, Object *crowd);
	void set_death_queue(const Ref<StreetDeathQueue> &dq);
	Ref<StreetDeathQueue> death_queue;
	void flash(StreetWalker *p, Vector3 offset, int64_t pose, double clock, bool calm, Callable work);
	void set_clock(double c) { crowd_clock = c; }
	double clock_value() const { return crowd_clock; }
	void mark_flashed(StreetWalker *p);
	Array get_flashed() const;
	void draw_flashed(Vector3 toward, int64_t pose_clock, double clock, bool calm, int64_t now, const Rect2 &drawn_view, Callable work);
	void refresh_cells(const Array &people);
	Array scan_look(const Array &people, const Array &bands, const Vector3 &lead_pos,
			bool king, const Ref<ColonySim> &sim, Array near_out) const;
	int64_t count_pressed(const Array &people, const Vector3 &lead_pos) const;
	static PackedInt32Array street_distances(const PackedByteArray &solid, Vector2i origin, Vector2i size,
			Vector2i corner, int reach);
	void set_walls_from_native(const Ref<NavFieldOps> &ops);
	void set_walls(const PackedByteArray &solid, Rect2 bounds, Vector2i dimensions, double cell);
	int ground_state(const Vector3 &at) const;
	bool wall_ahead(const Vector3 &at, const Vector3 &dir, double gap) const;
	Vector3 steer(StreetWalker *person, Vector3 goal, double speed) const;
	Vector3 elbow(StreetWalker *person, double radius) const;
	// Everyone's tick in the given order: the decision of those whose turn it is,
	// the step, the drawing. `calls` are what GDScript still decides (crowd.gd).
	// Returns those who are too far behind to be kept.
	PackedInt64Array last_split() const;
	Array advance(const Array &snapshot, const Dictionary &tick, const Dictionary &calls);
	void set_batches(const Dictionary &buffers, const Dictionary &meshes, const Dictionary &counts, const Dictionary &drawn);
	void setup_crowd(Object *crowd, Object *colony, Object *minds, Object *doors,
			const Ref<RandomNumberGenerator> &dice, const Array &hostile,
			bool abbey, bool harbour, bool fields, bool pits);
};
} // namespace godot

