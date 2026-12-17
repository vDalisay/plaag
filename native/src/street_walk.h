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

namespace godot {
class StreetWalk;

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
	F(int64_t, INT, ticket, 0) \
	F(bool, BOOL, is_townsfolk, false) \
	F(bool, BOOL, has_band, false) \
	F(bool, BOOL, plated, false) \
	F(bool, BOOL, crowd_watched, false)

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
	Ref<StreetWalk> hit_walk;
	Callable shed_cb;
	void watch_hits(const Ref<StreetWalk> &walk, const Callable &shed);
	void on_struck();
	void on_wounded(double val);
	void clear_flash() { flashed = false; }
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
	void setup(int capacity, int meals);
	void release_meal(int slot);
	int next_meal(int64_t tick);
	int size() const { return int(flights.size()); }
	void launch(StreetWalker *person, Vector3 at, Vector3 velocity, double roll, bool swollen, Node3D *meal);
};

class StreetWalk : public RefCounted {
	GDCLASS(StreetWalk, RefCounted)

	// Membership is sampled at the original 0.1 s beat. Read positions live:
	// an earlier walker can move, leave, or re-enter before its neighbour thinks.
	std::unordered_map<uint64_t, std::vector<uint64_t>> cells;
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
	const String archer = "archer", elite = "elite", crew = "crew", flagellants = "flagellants";
	const String sores = "buboes", shout_mark = "shout";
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
		bool redraw, calm, special, abbey, harbour, fields, pits;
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
	bool blocked(double x, double z) const;
	void decide(StreetWalker *p, const Beat &beat, const Calls &calls);
	void draw_person(StreetWalker *p, const Beat &beat, const Calls &calls, Vector3 white = Vector3());
	StreetPoseBuffer *batch(const String &key) const;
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
	void flash(StreetWalker *p, Vector3 offset, int64_t pose, double clock, bool calm, Callable work);
	void set_clock(double c) { crowd_clock = c; }
	double clock_value() const { return crowd_clock; }
	void mark_flashed(StreetWalker *p);
	Array get_flashed() const;
	void draw_flashed(Vector3 toward, int64_t pose_clock, double clock, bool calm, int64_t now, const Rect2 &drawn_view, Callable work);
	void refresh_cells(const Array &people);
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
};
} // namespace godot

