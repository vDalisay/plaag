#include "street_walk.h"

#include <cmath>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void StreetWalker::_bind_methods() {
	ClassDB::bind_method(D_METHOD("get_side"), &StreetWalker::get_side);
	ClassDB::bind_method(D_METHOD("set_side", "side"), &StreetWalker::set_side);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "side"), "set_side", "get_side");
	ClassDB::bind_method(D_METHOD("get_velocity"), &StreetWalker::get_velocity);
	ClassDB::bind_method(D_METHOD("set_velocity", "velocity"), &StreetWalker::set_velocity);
	ClassDB::bind_method(D_METHOD("get_order"), &StreetWalker::get_order);
	ClassDB::bind_method(D_METHOD("set_order", "order"), &StreetWalker::set_order);
	ClassDB::bind_method(D_METHOD("get_state"), &StreetWalker::get_state);
	ClassDB::bind_method(D_METHOD("set_state", "state"), &StreetWalker::set_state);
	ClassDB::bind_method(D_METHOD("get_held"), &StreetWalker::get_held);
	ClassDB::bind_method(D_METHOD("set_held", "held"), &StreetWalker::set_held);
	ADD_PROPERTY(PropertyInfo(Variant::VECTOR3, "velocity"), "set_velocity", "get_velocity");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "order"), "set_order", "get_order");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "state"), "set_state", "get_state");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "held"), "set_held", "get_held");
}

void StreetWalk::_bind_methods() {
	ClassDB::bind_static_method("StreetWalk", D_METHOD("street_distances", "solid", "origin", "size", "corner", "reach"), &StreetWalk::street_distances);
	ClassDB::bind_method(D_METHOD("set_walls", "solid", "bounds", "dimensions", "cell"), &StreetWalk::set_walls);
	ClassDB::bind_method(D_METHOD("ground_state", "at"), &StreetWalk::ground_state);
	ClassDB::bind_method(D_METHOD("wall_ahead", "at", "direction", "gap"), &StreetWalk::wall_ahead);
	ClassDB::bind_method(D_METHOD("steer", "person", "goal", "speed"), &StreetWalk::steer);
	ClassDB::bind_method(D_METHOD("refresh_cells", "people"), &StreetWalk::refresh_cells);
	ClassDB::bind_method(D_METHOD("elbow", "person", "radius"), &StreetWalk::elbow);
	ClassDB::bind_method(D_METHOD("advance", "snapshot", "delta", "tick", "period", "think",
			"make_room", "redraw", "view", "draw", "draw_held"), &StreetWalk::advance);
}

static uint64_t cell_id(int32_t x, int32_t z) {
	return (uint64_t(uint32_t(x)) << 32) | uint32_t(z);
}

PackedInt32Array StreetWalk::street_distances(const PackedByteArray &solid, Vector2i origin,
		Vector2i size, Vector2i corner, int reach) {
	ERR_FAIL_COND_V(reach < 2 || reach > 1024 || size.x < 0 || size.y < 0 ||
			int64_t(size.x) * size.y > solid.size(), PackedInt32Array());
	const int side = 2 * reach + 1;
	PackedInt32Array result;
	result.resize(side * side);
	int32_t *steps = result.ptrw();
	const uint8_t *walls = solid.ptr();
	const Vector2i offset = corner - origin;
	for (int z = 0; z < side; ++z) {
		for (int x = 0; x < side; ++x) {
			const int gx = offset.x + x, gz = offset.y + z;
			steps[z * side + x] = gx >= 0 && gz >= 0 && gx < size.x && gz < size.y &&
					!walls[gz * size.x + gx] ? -1 : -2;
		}
	}
	std::vector<int> queue;
	queue.reserve(side * side);
	const int centre = reach * side + reach;
	for (int dz = -2; dz <= 2; ++dz) {
		for (int dx = -2; dx <= 2; ++dx) {
			const int i = centre + dz * side + dx;
			if (steps[i] == -1 && (i == centre || steps[centre] == -2)) {
				steps[i] = 0;
				queue.push_back(i);
			}
		}
	}
	for (size_t head = 0; head < queue.size(); ++head) {
		const int i = queue[head];
		auto visit = [&](int neighbour) {
			if (steps[neighbour] == -1) {
				steps[neighbour] = steps[i] + 1;
				queue.push_back(neighbour);
			}
		};
		if (i % side > 0) visit(i - 1);
		if (i % side < side - 1) visit(i + 1);
		if (i >= side) visit(i - side);
		if (i < side * (side - 1)) visit(i + side);
	}
	return result;
}

void StreetWalk::set_walls(const PackedByteArray &solid, Rect2 bounds, Vector2i dimensions, double cell) {
	ERR_FAIL_COND(cell <= 0 || dimensions.x < 0 || dimensions.y < 0 || int64_t(dimensions.x) * dimensions.y > solid.size());
	walls = solid;
	origin = bounds.position;
	inner_bounds = bounds.grow(-0.5);
	size = dimensions;
	wall_cell = cell;
}

bool StreetWalk::blocked(double wx, double wz) const {
	const int x = std::floor((wx - origin.x) / wall_cell);
	const int z = std::floor((wz - origin.y) / wall_cell);
	return x < 0 || z < 0 || x >= size.x || z >= size.y || walls.ptr()[z * size.x + x];
}

int StreetWalk::ground_state(const Vector3 &at) const {
	if (!inner_bounds.has_point(Vector2(at.x, at.z))) return -1;
	return blocked(at.x, at.z) ? 1 : 0;
}

bool StreetWalk::wall_ahead(const Vector3 &at, const Vector3 &dir, double gap) const {
	for (double reach : {1.0, 2.2, 3.6, 5.2}) {
		if (reach < gap && blocked(at.x + dir.x * reach, at.z + dir.z * reach)) return true;
	}
	return false;
}

bool StreetWalk::open(const Vector3 &at, const Vector3 &dir, double reach) const {
	return !blocked(at.x + dir.x * 0.55, at.z + dir.z * 0.55) &&
			!blocked(at.x + dir.x * reach, at.z + dir.z * reach);
}

Vector3 StreetWalk::steer(StreetWalker *person, Vector3 goal, double speed) const {
	ERR_FAIL_NULL_V(person, Vector3());
	const Vector3 at = person->get_position();
	Vector3 to = goal - at;
	to.y = 0;
	const double far = to.length();
	if (far < 0.12) {
		return Vector3();
	}
	const Vector3 dir = to / far;
	speed *= std::min(1.0, far);
	if (!open(at, dir, std::min(1.3, far))) {
		constexpr double turns[] = {0.61, -0.61, 1.22, -1.22, 1.83, -1.83};
		for (double angle : turns) {
			const Vector3 turned = dir.rotated(Vector3(0, 1, 0), angle * person->side);
			if (open(at, turned, 1.1)) {
				if (angle < 0) {
					person->side = -person->side;
				}
				return turned * speed;
			}
		}
	}
	return dir * speed;
}

void StreetWalk::refresh_cells(const Array &people) {
	cells.clear();
	for (int i = 0; i < people.size(); ++i) {
		auto *person = Object::cast_to<StreetWalker>(people[i]);
		if (person) {
			const Vector3 at = person->get_position();
			cells[cell_id(Math::floor(at.x), Math::floor(at.z))].push_back(person->get_instance_id());
		}
	}
}

Vector3 StreetWalk::elbow(StreetWalker *person, double radius) const {
	ERR_FAIL_NULL_V(person, Vector3());
	const Vector3 at = person->get_position();
	const int cx = Math::floor(at.x);
	const int cz = Math::floor(at.z);
	const double r2 = radius * radius;
	Vector3 push;
	int met = 0;
	for (int x = cx - 1; x <= cx + 1; ++x) {
		for (int z = cz - 1; z <= cz + 1; ++z) {
			const auto cell = cells.find(cell_id(x, z));
			if (cell != cells.end()) {
				for (uint64_t id : cell->second) {
					auto *other = static_cast<StreetWalker *>(ObjectDB::get_instance(id));
					if (!other || other == person) {
						continue;
					}
					const Vector3 off = at - other->get_position();
					const double d2 = double(off.x) * off.x + double(off.z) * off.z;
					if (d2 > r2) {
						continue;
					}
					++met;
					if (d2 < 0.0004) {
						push += Vector3(0.5, 0, 0).rotated(Vector3(0, 1, 0), person->order * 2.4);
					} else {
						const double d = std::sqrt(d2);
						push += off * ((radius - d) / d);
					}
				}
			}
			// A full cell is visited before observing the old row cutoff.
			if (met > 5) {
				break;
			}
		}
	}
	push.y = 0;
	return push.limit_length(0.5) * 5.0;
}

void StreetWalk::advance(const Array &snapshot, double delta, int64_t tick, int64_t period,
		const Callable &think, const Callable &make_room, bool redraw,
		const Rect2 &view, const Callable &draw, const Callable &draw_held) {
	ERR_FAIL_COND(period <= 0);
	const bool bosses = !make_room.is_null();
	for (int i = 0; i < snapshot.size(); ++i) {
		auto *person = Object::cast_to<StreetWalker>(snapshot[i]);
		if (!person || person->state == 0) { // Person.AWAY
			continue;
		}
		if (person->held) {
			if (redraw) {
				draw_held.call(person);
			}
			continue;
		}
		if ((tick + person->order) % period == 0) {
			think.call(person);
			if (person->state == 0) {
				continue;
			}
		}
		if (person->velocity != Vector3()) {
			person->set_position(person->get_position() + person->velocity * delta);
		}
		if (bosses) {
			make_room.call(person);
		}
		if (redraw) {
			const Vector3 at = person->get_position();
			if (view.has_point(Vector2(at.x, at.z))) {
				draw.call(person);
			}
		}
	}
}

