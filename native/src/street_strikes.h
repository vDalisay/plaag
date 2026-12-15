#pragma once

#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/classes/script.hpp>
#include <godot_cpp/variant/typed_array.hpp>

namespace godot {
class StreetWalker;

// StreetArms and its nested callbacks see one set of live budgets. A Bite
// can start another sweep, change its target's armour or retire its Band.
class StreetStrikes : public Node {
	GDCLASS(StreetStrikes, Node)

	uint64_t run_id = 0, overlay_id = 0;
	Ref<Script> meter_type, bite_type, hit_type;
	double height = 0;
	int64_t accent = 0, calm_gap = 0, gap = 0;
	Dictionary windows;
	bool measure = false, in_strike = false;
	int64_t strike_us = 0, numbers = 0;
	void mark(StreetWalker *person, Object *inf, double gained);
	void number(StreetWalker *person, Object *inf, double amount);
	static void apply(Object *inf, double gained);
	static bool ordinary(Object *inf);

protected:
	static void _bind_methods();

public:
#define STRIKE_FIELDS(F) \
	F(int64_t, INT, tests, 0) \
	F(int64_t, INT, hits, 0) \
	F(int64_t, INT, proc_hits, 0) \
	F(int64_t, INT, depth, 0) \
	F(int64_t, INT, peak_depth, 0) \
	F(String, STRING, cause, String()) \
	F(Vector3, VECTOR3, blast_at, Vector3()) \
	F(double, FLOAT, blast_force, 0.0)

#define STRIKE_FIELD(type, variant, name, initial) \
	type name = initial; \
	type get_##name() const { return name; } \
	void set_##name(const type &v) { name = v; }
	STRIKE_FIELDS(STRIKE_FIELD)
#undef STRIKE_FIELD

	void profile_strikes(bool enabled) {
		measure = enabled;
		strike_us = numbers = 0;
	}
	int64_t strike_time() const { return strike_us; }
	int64_t strike_numbers() const { return numbers; }
	void setup_hits(Node *run, const Ref<Script> &meter, const Ref<Script> &bite, const Ref<Script> &hit,
			double number_height, int64_t hit_ms, int64_t normal_gap, int64_t reduced_gap);
	void land(Node3D *person, double power, const String &kind, int generation, int budget);
	void plague(Node3D *person, Object *inf, double rate, double chunk);
	void bite_host(Node3D *person, Object *inf, double chunk, double bonus);
	static TypedArray<Node3D> swipe_targets(Node3D *owner, Vector3 heading, double front, double rear, double half);
	static Node3D *swipe(Node3D *owner, const TypedArray<Node3D> &people, Vector3 origin);
};
} // namespace godot
