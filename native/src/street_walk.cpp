#include "street_walk.h"

#include <algorithm>
#include <cmath>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void StreetWalker::_bind_methods() {
#define BIND_FIELD(type, variant, name, initial) \
	ClassDB::bind_method(D_METHOD("get_" #name), &StreetWalker::get_##name); \
	ClassDB::bind_method(D_METHOD("set_" #name, #name), &StreetWalker::set_##name); \
	ADD_PROPERTY(PropertyInfo(Variant::variant, #name), "set_" #name, "get_" #name);
	WALKER_FIELDS(BIND_FIELD)
#undef BIND_FIELD
	ClassDB::bind_method(D_METHOD("get_meter"), &StreetWalker::get_meter);
	ClassDB::bind_method(D_METHOD("set_meter", "meter"), &StreetWalker::set_meter);
	ADD_PROPERTY(PropertyInfo(Variant::OBJECT, "meter"), "set_meter", "get_meter");
}

void StreetWalk::_bind_methods() {
	ClassDB::bind_static_method("StreetWalk", D_METHOD("street_distances", "solid", "origin", "size", "corner", "reach"), &StreetWalk::street_distances);
	ClassDB::bind_method(D_METHOD("set_walls_from_native", "ops"), &StreetWalk::set_walls_from_native);
	ClassDB::bind_method(D_METHOD("set_walls", "solid", "bounds", "dimensions", "cell"), &StreetWalk::set_walls);
	ClassDB::bind_method(D_METHOD("ground_state", "at"), &StreetWalk::ground_state);
	ClassDB::bind_method(D_METHOD("wall_ahead", "at", "direction", "gap"), &StreetWalk::wall_ahead);
	ClassDB::bind_method(D_METHOD("steer", "person", "goal", "speed"), &StreetWalk::steer);
	ClassDB::bind_method(D_METHOD("refresh_cells", "people"), &StreetWalk::refresh_cells);
	ClassDB::bind_method(D_METHOD("elbow", "person", "radius"), &StreetWalk::elbow);
	ClassDB::bind_method(D_METHOD("last_split"), &StreetWalk::last_split);
	ClassDB::bind_method(D_METHOD("advance", "snapshot", "tick", "calls"), &StreetWalk::advance);
	ClassDB::bind_method(D_METHOD("set_batches", "buffers"), &StreetWalk::set_batches);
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

void StreetWalk::set_walls_from_native(const Ref<NavFieldOps> &ops) {
	ERR_FAIL_COND(ops.is_null() || !ops->snapshot());
	const auto &grid = *ops->snapshot();
	// PackedByteArray retains the same storage, without pinning the unused normals.
	set_walls(grid.solid, grid.bounds, Vector2i(grid.cols, grid.rows), 0.5);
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

// crowd_person.gd's states.
enum { AWAY, MARCH, MILL, PANIC, CHARGE, STRIKE, SWING, JAB, REEL, ALARM, ARM, SHELTER, STEP, ESCORT, POST };

static constexpr double ELBOW = 0.86;

// What every decision begins and ends with, and those that only wait.
void StreetWalk::decide(StreetWalker *p, const Beat &beat, const Calls &calls) {
	const double delta = beat.interval;
	if (p->state != STEP) {
		const int ground = ground_state(p->get_position());
		if (ground < 0) {
			calls.invoke(calls.leave, p);
			return;
		}
		if (ground > 0) {
			calls.invoke(calls.unwall, p);
		}
	}
	p->cooldown -= delta;
	p->touch_left -= delta;
	p->wait -= delta;
	p->warned -= delta;
	p->field_left -= delta;
	p->detour_left -= delta;
	Vector3 to_lead = beat.lead->get_position() - p->get_position();
	to_lead.y = 0;
	const double gap = to_lead.length();
	switch (p->state) {
		case STRIKE:
		case SWING:
		case JAB:
			p->velocity = Vector3();
			break;
		case MILL:
			if (!(gap < 8.5) && !(p->wait <= 0.0) && !(p->sick() > 20.0)) {
				if (p->wait < 0.9) {
					p->velocity = Vector3();
				}
			} else {
				calls.invoke(calls.act, p, delta, to_lead, gap);
			}
			break;
		case PANIC:
			if (p->wait <= 0.0) {
				calls.invoke(calls.act, p, delta, to_lead, gap);
			} else if (p->velocity.length_squared() > 0.1) {
				const double slow = 1.0 - 0.3 * p->sick() * 0.01;
				p->velocity = p->velocity.normalized() * 3.5 * slow;
			}
			break;
		default:
			calls.invoke(calls.act, p, delta, to_lead, gap);
	}
	if (p->state == POST && p->perch.y > 0.0) {
		return;
	}
	if (beat.rooms) {
		calls.invoke(calls.give_way, p);
	}
	// Room between people.
	if (p->state != STEP && p->state != SHELTER && p->state != REEL) {
		const Vector3 push = elbow(p, ELBOW);
		if (push != Vector3()) {
			const Vector3 after = p->get_position() + push * 0.1;
			if (!blocked(after.x, after.z)) {
				p->velocity += push * (p->state == STRIKE || p->state == SWING || p->state == JAB ? 0.5 : 1.0);
			}
		}
	}
	// Headway.
	const Vector3 at = p->get_position();
	if (p->velocity.length_squared() < 0.16 || p->state == STEP || p->state == AWAY) {
		p->still = 0.0;
		p->mark = at;
	} else if (at.distance_squared_to(p->mark) > 0.5) {
		p->mark = at;
		p->still = 0.0;
		p->tries = std::max<int64_t>(0, p->tries - 1);
	} else {
		p->still += delta;
		if (!(p->still < 1.0)) {
			calls.invoke(calls.stuck, p, gap);
		}
	}
}

StreetPoseBuffer *StreetWalk::batch(const String &key) const {
	const Ref<StreetPoseBuffer> *found = batches.getptr(key);
	return found ? found->ptr() : nullptr;
}

void StreetWalk::set_batches(const Dictionary &buffers) {
	batches.clear();
	const Array keys = buffers.keys();
	for (int i = 0; i < keys.size(); ++i) {
		const Ref<StreetPoseBuffer> buffer = buffers[keys[i]];
		batches.insert(String(keys[i]), buffer);
	}
}

// crowd.gd's _draw_person, which still draws whoever has a drawing of their own.
void StreetWalk::draw_person(StreetWalker *p, const Beat &beat, const Calls &calls) {
	enum { WALK = 0, RUN = 6, ATTACK = 12, DEATH = 16, IDLE = 20 };
	StreetPoseBuffer *body = batch(p->role);
	const double sick = p->sick();
	if (!body || p->role == archer || p->kind == elite || p->kind == crew ||
			(sick > 0.0 && p->bitten_at < 0.0)) {
		calls.invoke(calls.draw, p);
		return;
	}
	const int64_t clock = beat.pose_clock;
	int64_t pose = IDLE;
	const double moving = p->velocity.length_squared();
	double lean = 0.0;
	double lift = 0.0;
	const auto attack = [&](double wait, double whole) {
		return ATTACK + std::clamp<int64_t>(int64_t((1.0 - wait / whole) * 4.0), 0, 3);
	};
	switch (p->state) {
		case STRIKE:
			pose = attack(p->wait - 0.2, 0.78);
			break;
		case SWING:
			pose = attack(p->wait, 0.42);
			lean = p->wait > 0.18 ? -0.22 : 0.3;
			break;
		case JAB:
			pose = attack(p->wait, 0.34);
			lean = p->wait > 0.14 ? -0.4 : 0.5;
			break;
		case REEL:
			pose = DEATH;
			lean = -0.5;
			if (p->flight > 0.0 && !beat.calm) {
				const double u = std::clamp((beat.clock - p->flown) / p->flight, 0.0, 1.0);
				pose = DEATH + (u < 1.0 ? 1 : p->wait > 0.25 ? 3 : 0);
				lean = u < 1.0 ? -Math_TAU * std::floor(u * p->flight * 12.0) / 12.0 / p->flight : 0.0;
				lift = 4.0 * p->flight * 1.9 * u * (1.0 - u);
			}
			break;
		case PANIC:
		case SHELTER:
			pose = RUN + (clock + p->order) % 6;
			break;
		case ARM:
			pose = ATTACK;
			break;
		case STEP:
			pose = (p->inward ? RUN : WALK) + (clock + p->order) % 6;
			if (!p->inward && p->wait > 0.5) {
				pose = IDLE;
				lean = 0.25;
			}
			break;
		default:
			if (moving > 4.8) {
				pose = RUN + (clock + p->order) % 6;
			} else if (moving > 0.04) {
				pose = WALK + (clock * 2 / 3 + p->order) % 6;
			}
	}
	if (moving > 0.04 && p->state != REEL) {
		p->yaw = Math::lerp_angle(p->yaw, std::atan2(double(p->velocity.x), double(p->velocity.z)), 0.2);
	}
	Basis basis(Vector3(0, 1, 0), p->yaw);
	if (p->kind == flagellants) {
		lean += 0.12 + 0.26 * double((clock / 3 + p->order) % 3);
	}
	double plague = 0.0;
	if (sick > 0.0) {
		plague = std::max(0.42 + sick * 0.0055, 0.95 - (beat.clock - p->bitten_at) * 2.0);
		lean += 0.07 * std::sin(clock * 1.3 + p->seed_value) * sick * 0.02;
	}
	if (lean != 0.0) {
		basis = basis * Basis(Vector3(1, 0, 0), lean);
	}
	const Vector3 at = p->get_position();
	Transform3D xf(basis.scaled(Vector3(1, 1, 1) * p->size), at + Vector3(0, 1, 0) * lift);
	if (lift > 0.0) {
		xf.origin += Vector3(0, 1.1, 0) - basis.get_column(1) * 1.1;
	}
	body->put(xf, Color(pose, plague, p->seed_value, 0.0));
	if (sick > 0.0) {
		if (StreetPoseBuffer *buboes = batch(sores)) {
			buboes->put(xf.scaled_local(Vector3(1, 1, 1) * (0.85 + 0.15 * std::ceil(sick / 34.0))), Color());
		}
	}
	if (p->meter && p->meter->has_meta(plated)) {
		calls.invoke(calls.plate, int64_t(sick >= 25.0), xf);
	}
	if (!p->prop.is_empty()) {
		if (StreetPoseBuffer *prop = batch(p->prop)) {
			prop->put(xf, Color());
		}
	}
	if (p->warned > 0.0) {
		if (StreetPoseBuffer *shout = batch(shout_mark)) {
			shout->put(Transform3D(Basis::from_scale(Vector3(1, 1, 1) * (clock % 4 < 2 ? 1.25 : 1.0)), at), Color());
		}
	}
}

Array StreetWalk::advance(const Array &snapshot, const Dictionary &tick, const Dictionary &calls) {
	Array far;
	const int64_t number = tick["tick"], period = tick["period"];
	const double delta = tick["delta"];
	Beat beat;
	beat.lead = Object::cast_to<Node3D>(tick["lead"]);
	ERR_FAIL_COND_V(period <= 0 || !beat.lead, far);
	beat.heading = tick["heading"];
	beat.interval = delta * period;
	beat.clock = tick["clock"];
	beat.pose_clock = tick["pose_clock"];
	beat.touch_gap = tick["touch_gap"];
	beat.invulnerable = tick["invulnerable"];
	beat.behind = tick["behind"];
	beat.kept = tick["kept"];
	beat.view = tick["view"];
	beat.redraw = tick["redraw"];
	beat.rooms = tick["rooms"];
	beat.calm = tick["calm"];
	const bool bosses = tick["bosses"];
	const bool measure = tick.get("measure", false);
	std::chrono::steady_clock::time_point start;
	if (measure) {
		split = {};
		start = std::chrono::steady_clock::now();
	}
	const Calls call = { measure ? &split : nullptr, calls["act"], calls["leave"], calls["unwall"], calls["resolve"], calls["stuck"],
		calls["give_way"], calls["make_room"], calls["draw"], calls["draw_held"], calls["plate"] };
	for (int i = 0; i < snapshot.size(); ++i) {
		auto *person = Object::cast_to<StreetWalker>(snapshot[i]);
		if (!person || person->state == AWAY) {
			continue;
		}
		if (person->held) {
			if (beat.redraw) {
				call.invoke(call.draw_held, person);
			}
			continue;
		}
		if ((number + person->order) % period == 0) {
			decide(person, beat, call);
			if (person->state == AWAY) {
				continue;
			}
			bool due = false;
			switch (person->state) {
				case STRIKE:
					due = true;
					break;
				case SWING:
				case JAB:
					due = person->wait <= 0.0;
					break;
				case MILL:
					due = person->task != 0;
					break;
				case CHARGE:
				case ESCORT:
					// Either can only rise while the Crowd takes its turns.
					due = person->touch_left <= 0.0 && beat.touch_gap <= 0.0 && beat.invulnerable <= 0.15;
					break;
			}
			if (due) {
				call.invoke(call.resolve, person);
			}
			const Vector3 at = person->get_position();
			const Vector2 flat(at.x, at.z);
			if (!beat.behind.has_point(flat) && person->state != STEP && person->state != ESCORT && person->state != POST) {
				const Vector3 away = at - beat.lead->get_position();
				if (!beat.kept.has_point(flat) || away.dot(beat.heading) < -8.0) {
					far.append(person);
				}
			}
		}
		if (person->velocity != Vector3()) {
			person->set_position(person->get_position() + person->velocity * delta);
		}
		if (bosses) {
			call.invoke(call.make_room, person);
		}
		if (beat.redraw) {
			const Vector3 at = person->get_position();
			if (beat.view.has_point(Vector2(at.x, at.z))) {
				draw_person(person, beat, call);
			}
		}
	}
	if (measure) {
		split.total_ns = std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - start).count();
	}
	return far;
}

PackedInt64Array StreetWalk::last_split() const {
	PackedInt64Array result;
	result.push_back(split.act_count);
	result.push_back(split.act_ns / 1000);
	result.push_back(split.draw_count);
	result.push_back(split.draw_ns / 1000);
	result.push_back(split.other_ns / 1000);
	result.push_back((split.total_ns - split.act_ns - split.draw_ns - split.other_ns) / 1000);
	return result;
}
