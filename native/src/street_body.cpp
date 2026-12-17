#include "street_body.h"

#include <algorithm>
#include <cmath>

using namespace godot;

void StreetBody::_bind_methods() {
#define BIND_FIELD(type, variant, name, initial) \
	ClassDB::bind_method(D_METHOD("get_" #name), &StreetBody::get_##name); \
	ClassDB::bind_method(D_METHOD("set_" #name, #name), &StreetBody::set_##name); \
	ADD_PROPERTY(PropertyInfo(Variant::variant, #name), "set_" #name, "get_" #name);
	BODY_FIELDS(BIND_FIELD)
#undef BIND_FIELD
	ClassDB::bind_method(D_METHOD("place", "transform", "life", "sink", "height", "seed_value",
			"data", "meal", "head", "feet"), &StreetBody::place);
	ClassDB::bind_method(D_METHOD("get_meal"), &StreetBody::get_meal);
	ClassDB::bind_method(D_METHOD("set_meal", "node"), &StreetBody::set_meal);
	ADD_PROPERTY(PropertyInfo(Variant::OBJECT, "meal"), "set_meal", "get_meal");
	ClassDB::bind_static_method("StreetBody", D_METHOD("advance", "ring", "end", "buffer", "view", "owner", "lead", "eaten", "sim"), &StreetBody::advance);
}

void StreetBody::place(Transform3D transform, double life, double sink, double height, double seed_value,
		Color data, Node3D *meal, Vector3 head, Vector3 feet) {
	static const StringName gen("generation");
	xf = transform;
	age = gone = wear = 0;
	until = life;
	going = sink;
	lift = height;
	seed = seed_value;
	custom = data;
	lies = dirty = true;
	set_meal(meal);
	if (auto *sm = dynamic_cast<StreetMeal *>(meal)) {
		generation = sm->generation;
	} else {
		generation = meal ? int64_t(meal->get(gen)) : 0;
	}
	head_v = head;
	feet_v = feet;
	halves[0] = head;
	halves[1] = feet;
}

void StreetBody::place_native(const Transform3D &transform, double life, double sink, double height, double seed_value,
		const Color &data, StreetMeal *meal, const Vector3 &head, const Vector3 &feet) {
	xf = transform;
	age = gone = wear = 0;
	until = life;
	going = sink;
	lift = height;
	seed = seed_value;
	custom = data;
	lies = dirty = true;
	meal_id = meal ? meal->get_instance_id() : 0;
	generation = meal ? meal->generation : 0;
	head_v = head;
	feet_v = feet;
	halves[0] = head;
	halves[1] = feet;
}

void StreetBody::gnaw(Object *owner, Node3D *lead, Node3D *eaten, ColonySim *sim) {
	static const StringName gen("generation"), consumed("eaten"), group("corpses");
	auto *meal = get_meal();
	if (!meal) {
		meal_id = 0;
		return;
	}
	if (auto *sm = dynamic_cast<StreetMeal *>(meal)) {
		if (sm->generation != generation) {
			meal_id = 0;
			return;
		}
		if (sm->eaten) {
			meal_id = 0;
			until = age;
			going = 0.5;
			owner->call("_eaten", this);
			return;
		}
		if (!sm->in_corpses_group && !sm->is_in_group(group)) {
			meal_id = 0;
			return;
		}
	} else {
		if (int64_t(meal->get(gen)) != generation) {
			meal_id = 0;
			return;
		}
		if (bool(meal->get(consumed))) {
			meal_id = 0;
			until = age;
			going = 0.5;
			owner->call("_eaten", this);
			return;
		}
		if (!meal->is_in_group(group)) {
			meal_id = 0;
			return;
		}
	}
	double progress = sim ? sim->feed_progress(meal_id) : 0;
	if (meal == eaten && lead) progress = std::max(progress, double(lead->call("meal_progress")));
	if (progress > 0) owner->call("_gnaw", this, progress);
}

void StreetBody::pose() {
	const double wide = (1 - 0.24 * wear) * (1 - 0.45 * gone);
	const double high = 0.40 * (1 - 0.35 * wear) * (1 - gone);
	const Vector3 mid = (Vector3(halves[0]) + Vector3(halves[1])) * 0.5;
	drawn.basis = Basis(xf.basis.get_column(0) * wide, xf.basis.get_column(1) * std::max(high, 0.02), xf.basis.get_column(2) * wide);
	Vector3 at = mid + (xf.origin - mid) * wide;
	at.y = xf.origin.y + lift * (1 - gone) - 0.10 * gone;
	if (wear > 0 && gone == 0) {
		const double shake = std::floor(age * 12) * 2.4 + seed * 9;
		at += Vector3(std::sin(shake), 0, std::cos(shake * 1.7)) * 0.07;
	}
	drawn.origin = at;
	dirty = false;
}

int StreetBody::advance(const Array &ring, int end, const Ref<StreetPoseBuffer> &buffer, Rect2 view,
		Object *owner, Node3D *lead, Node3D *eaten, const Ref<ColonySim> &sim) {
	ERR_FAIL_COND_V(end > ring.size() || buffer.is_null() || !owner, end);
	buffer->begin();
	int last = 0;
	for (int i = 0; i < end; ++i) {
		auto *body = dynamic_cast<StreetBody *>(static_cast<Object *>(ring[i]));
		if (!body || !body->lies) continue;
		body->age += 1.0 / 12;
		if (body->meal_id) body->gnaw(owner, lead, eaten, sim.ptr());
		if (body->age >= body->until) {
			body->gone = std::min(1.0, (body->age - body->until) / body->going);
			if (body->gone >= 1.0) {
				owner->call("_lift", body);
				continue;
			}
		}
		last = i + 1;
		const Vector3 &pos = body->xf.origin;
		if (!view.has_point(Vector2(pos.x, pos.z))) continue;
		if (body->dirty || body->wear > 0 || body->gone > 0) {
			ERR_CONTINUE(body->halves.size() < 2);
			body->pose();
		}
		buffer->put(body->drawn, body->custom);
	}
	return last;
}
