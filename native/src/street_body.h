#pragma once

#include "colony_sim.h"
#include "street_pose_buffer.h"
#include "street_walk.h"

namespace godot {
// One reusable ring slot. The Drowned God also reads and shortens its lifetime.
class StreetBody : public RefCounted {
	GDCLASS(StreetBody, RefCounted)
	Transform3D drawn;
	uint64_t meal_id = 0;
	void gnaw(Object *owner, Node3D *lead, Node3D *eaten, ColonySim *sim);
	void pose();

protected:
	static void _bind_methods();

public:
#define BODY_FIELDS(F) \
	F(Transform3D, TRANSFORM3D, xf, Transform3D()) \
	F(Color, COLOR, custom, Color()) \
	F(double, FLOAT, age, 0) \
	F(double, FLOAT, until, 0) \
	F(double, FLOAT, going, 0) \
	F(double, FLOAT, gone, 0) \
	F(double, FLOAT, lift, 0) \
	F(double, FLOAT, wear, 0) \
	F(double, FLOAT, seed, 0) \
	F(bool, BOOL, lies, false) \
	F(bool, BOOL, dirty, true) \
	F(int64_t, INT, generation, 0) \
	F(TypedArray<Vector3>, ARRAY, halves, TypedArray<Vector3>())
#define BODY_FIELD(type, variant, name, initial) \
	type name = initial; \
	type get_##name() const { return name; } \
	void set_##name(const type &v) { name = v; }
	BODY_FIELDS(BODY_FIELD)
#undef BODY_FIELD
	Vector3 head_v, feet_v;
	StreetBody() { halves.resize(2); }
	void place(Transform3D transform, double life, double sink, double height, double seed_value,
			Color data, Node3D *meal, Vector3 head, Vector3 feet);
	void place_native(const Transform3D &transform, double life, double sink, double height, double seed_value,
			const Color &data, StreetMeal *meal, const Vector3 &head, const Vector3 &feet);
	Node3D *get_meal() const { return meal_id ? static_cast<Node3D *>(ObjectDB::get_instance(meal_id)) : nullptr; }
	void set_meal(Node3D *node) { meal_id = node ? node->get_instance_id() : 0; }
	static int advance(const Array &ring, int end, const Ref<StreetPoseBuffer> &buffer, Rect2 view,
			Object *owner, Node3D *lead, Node3D *eaten, const Ref<ColonySim> &sim);
};
} // namespace godot
