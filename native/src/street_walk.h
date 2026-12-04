// Endless street actors keep their usual nodes and Infection signals. The hot
// movement fields are shared with GDScript, including direct writes by Rites.
#pragma once

#include <unordered_map>
#include <vector>

#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/callable.hpp>
#include <godot_cpp/variant/rect2.hpp>

namespace godot {
class StreetWalker : public Node3D {
	GDCLASS(StreetWalker, Node3D)

protected:
	static void _bind_methods();

public:
	Vector3 velocity;
	int64_t order = 0;
	int64_t state = 0;
	bool held = false;
	double side = 1.0;
	double get_side() const { return side; }
	void set_side(double v) { side = v; }
	Vector3 get_velocity() const { return velocity; }
	void set_velocity(Vector3 v) { velocity = v; }
	int64_t get_order() const { return order; }
	void set_order(int64_t v) { order = v; }
	int64_t get_state() const { return state; }
	void set_state(int64_t v) { state = v; }
	bool get_held() const { return held; }
	void set_held(bool v) { held = v; }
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
	bool blocked(double x, double z) const;
	bool open(const Vector3 &at, const Vector3 &dir, double reach) const;

protected:
	static void _bind_methods();

public:
	void refresh_cells(const Array &people);
	static PackedInt32Array street_distances(const PackedByteArray &solid, Vector2i origin, Vector2i size,
			Vector2i corner, int reach);
	void set_walls(const PackedByteArray &solid, Rect2 bounds, Vector2i dimensions, double cell);
	int ground_state(const Vector3 &at) const;
	bool wall_ahead(const Vector3 &at, const Vector3 &dir, double gap) const;
	Vector3 steer(StreetWalker *person, Vector3 goal, double speed) const;
	Vector3 elbow(StreetWalker *person, double radius) const;
	void advance(const Array &snapshot, double delta, int64_t tick, int64_t period,
			const Callable &think, const Callable &make_room, bool redraw,
			const Rect2 &view, const Callable &draw, const Callable &draw_held);
};
} // namespace godot

