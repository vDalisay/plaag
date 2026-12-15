#pragma once

#include <vector>
#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/classes/multi_mesh.hpp>
#include <godot_cpp/classes/random_number_generator.hpp>

namespace godot {
class PreyWalker : public Node3D {
	GDCLASS(PreyWalker, Node3D)
	struct Frame {
		Object *owner, *figures;
		Ref<RandomNumberGenerator> dice;
		double delta;
	};
	void hen(const Frame &f, Vector3 to, double distance);
	void pigeon(const Frame &f, Vector3 to, double distance);

protected:
	static void _bind_methods();

public:
#define PREY_FIELDS(F) \
	F(String, STRING, kind, String()) \
	F(int64_t, INT, flock, 0) \
	F(int64_t, INT, state, 0) \
	F(int64_t, INT, order, 0) \
	F(int64_t, INT, chicks, 0) \
	F(Vector3, VECTOR3, velocity, Vector3()) \
	F(Vector3, VECTOR3, spot, Vector3()) \
	F(Vector3, VECTOR3, knock, Vector3()) \
	F(double, FLOAT, yaw, 0) \
	F(double, FLOAT, wait, 0) \
	F(double, FLOAT, gap, 0) \
	F(double, FLOAT, turn, 0) \
	F(double, FLOAT, fury, 0) \
	F(double, FLOAT, hurt, 0) \
	F(double, FLOAT, nick, 0) \
	F(double, FLOAT, peck, 0) \
	F(double, FLOAT, aloft, 0) \
	F(double, FLOAT, bank, 0) \
	F(double, FLOAT, cruise, 0) \
	F(bool, BOOL, enraged, false) \
	F(double, FLOAT, size, 1)
#define PREY_FIELD(type, variant, name, initial) \
	type name = initial; \
	type get_##name() const { return name; } \
	void set_##name(const type &v) { name = v; }
	PREY_FIELDS(PREY_FIELD)
#undef PREY_FIELD
	void wander(const Ref<RandomNumberGenerator> &dice, double pace, double reach);
	static void advance(Object *owner, const Array &creatures, Node3D *lead, Object *colony,
			double delta, int64_t tick, double forget, double pounce, int cowed);
	static void pack(Object *owner, const Array &creatures, Object *figures, Rect2 view, bool wide,
			int64_t beat, double delta, bool calm, Object *run, int rat_poses);
};
} // namespace godot
