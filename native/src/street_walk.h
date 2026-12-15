// Endless street actors keep their usual nodes and Infection signals. The hot
// movement fields are shared with GDScript, including direct writes by Rites.
#pragma once
#include <chrono>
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

namespace godot {
class StreetWalker : public Node3D {
	GDCLASS(StreetWalker, Node3D)

protected:
	static void _bind_methods();

public:
// What the Crowd's step reads every tick; the rest of a person is in crowd_person.gd.
#define WALKER_FIELDS(F) \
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
	F(String, STRING, kind, String())

#define WALKER_FIELD(type, variant, name, initial) \
	type name = initial; \
	type get_##name() const { return name; } \
	void set_##name(const type &v) { name = v; }
	WALKER_FIELDS(WALKER_FIELD)
#undef WALKER_FIELD

	Object *meter = nullptr; // their Infection, a child of this node
	Object *get_meter() const { return meter; }
	void set_meter(Object *v) { meter = v; }
	double sick() const { return meter ? double(meter->get(StringName("value"))) : 0.0; }
};

class StreetWalk : public RefCounted {
	GDCLASS(StreetWalk, RefCounted)

	// Membership is sampled at the original 0.1 s beat. Read positions live:
	// an earlier walker can move, leave, or re-enter before its neighbour thinks.
	std::unordered_map<uint64_t, std::vector<uint64_t>> cells;
	PackedByteArray walls;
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
	struct Split {
		int64_t act_count = 0, act_ns = 0, draw_count = 0, draw_ns = 0, other_ns = 0, total_ns = 0;
	} split;
	struct Calls {
		Split *measure;
		Callable act, leave, unwall, resolve, stuck, give_way, make_room, draw, draw_held, plate;

		template<class... Args>
		void invoke(const Callable &fn, const Args &...args) const {
			if (!measure) {
				fn.call(args...);
				return;
			}
			const auto start = std::chrono::steady_clock::now();
			fn.call(args...);
			const auto ns = std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - start).count();
			if (&fn == &act) {
				++measure->act_count;
				measure->act_ns += ns;
			} else if (&fn == &draw || &fn == &draw_held || &fn == &plate) {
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
		bool redraw, rooms, calm;
	};
	bool blocked(double x, double z) const;
	void decide(StreetWalker *p, const Beat &beat, const Calls &calls);
	void draw_person(StreetWalker *p, const Beat &beat, const Calls &calls);
	StreetPoseBuffer *batch(const String &key) const;
	bool open(const Vector3 &at, const Vector3 &dir, double reach) const;

protected:
	static void _bind_methods();

public:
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
	void set_batches(const Dictionary &buffers);
};
} // namespace godot

