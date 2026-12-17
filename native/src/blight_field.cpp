#include "blight_field.h"

#include <algorithm>
#include <cmath>

using namespace godot;

namespace {
constexpr int CAP = 150, FLIGHTS = 32;
constexpr double LIFE = 40, SETTLE = 0.18, TAKE = 0.75, PULL = 3.5, START = 7.5;
const Vector3 UP(0, 1, 0), ONE(1, 1, 1);
double drawn_size(double amount) {
	return amount >= 2.5 ? 0.56 : amount >= 1.1 ? 0.44 : 0.34;
}
} // namespace

void BlightField::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "mesh", "colors"), &BlightField::setup);
	ClassDB::bind_method(D_METHOD("drop", "pos", "velocity", "amount", "phase"), &BlightField::drop);
	ClassDB::bind_method(D_METHOD("drop_kill", "at", "amount", "nav", "dice"), &BlightField::drop_kill);
	ClassDB::bind_method(D_METHOD("count"), &BlightField::count);
	ClassDB::bind_method(D_METHOD("pull_all"), &BlightField::pull_all);
	ClassDB::bind_method(D_METHOD("advance", "delta", "magnet", "lead", "sim", "nav", "tick", "calm", "collect"), &BlightField::advance);
	ClassDB::bind_method(D_METHOD("get_dropped_count"), &BlightField::get_dropped_count);
	ClassDB::bind_method(D_METHOD("set_dropped_count", "v"), &BlightField::set_dropped_count);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "dropped_count"), "set_dropped_count", "get_dropped_count");
	ClassDB::bind_method(D_METHOD("get_dropped_value"), &BlightField::get_dropped_value);
	ClassDB::bind_method(D_METHOD("set_dropped_value", "v"), &BlightField::set_dropped_value);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "dropped_value"), "set_dropped_value", "get_dropped_value");
	ClassDB::bind_method(D_METHOD("get_merged_count"), &BlightField::get_merged_count);
	ClassDB::bind_method(D_METHOD("set_merged_count", "v"), &BlightField::set_merged_count);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "merged_count"), "set_merged_count", "get_merged_count");
}

void BlightField::setup(const Ref<MultiMesh> &target, const PackedColorArray &colors) {
	ERR_FAIL_COND(target.is_null() || colors.size() != 4 || target->get_instance_count() != CAP + FLIGHTS);
	mesh = target;
	inks = colors;
	upload.instantiate();
	upload->setup(mesh);
}

void BlightField::pull_all() {
	for (auto &m : motes) m.pulled = true;
}

bool BlightField::drop(Vector3 pos, Vector3 vel, double amount, double phase) {
	if (motes.size() < CAP) {
		motes.push_back({pos, vel, amount, phase});
		return false;
	}
	// Ties go to the first slot, also the fallback when all are pulled.
	Mote *best = &motes[0];
	float distance = INFINITY;
	for (auto &m : motes) {
		if (m.pulled) continue;
		float d = m.pos.distance_squared_to(pos);
		if (d < distance) {
			best = &m;
			distance = d;
			if (d == 0) break;
		}
	}
	best->amount += amount;
	best->age = 0;
	return true;
}

void BlightField::drop_kill(Vector3 at, double amount, const Ref<NavFieldOps> &nav, const Ref<RandomNumberGenerator> &dice) {
	if (amount <= 0.0 || !at.is_finite() || dice.is_null()) {
		return;
	}
	Vector3 origin(at.x, 0.0f, at.z);
	const auto grid = nav.is_valid() ? nav->snapshot() : nullptr;
	if (grid && grid->cols > 0 && grid->rows > 0) {
		auto blocked = [&](double wx, double wz) -> bool {
			const int c = int(std::floor((wx - double(grid->bounds.position.x)) * 2.0));
			const int r = int(std::floor((wz - double(grid->bounds.position.y)) * 2.0));
			if (c < 0 || c >= grid->cols || r < 0 || r >= grid->rows) return true;
			return grid->solid.ptr()[r * grid->cols + c] != 0;
		};
		if (blocked(origin.x, origin.z)) {
			static constexpr double radii[4] = {1.5, 3.0, 4.5, 6.0};
			bool found = false;
			for (double r : radii) {
				for (int i = 0; i < 8; ++i) {
					const double a = Math_TAU * double(i) / 8.0;
					const double tx = double(origin.x) + std::cos(a) * r;
					const double tz = double(origin.z) + std::sin(a) * r;
					if (!blocked(tx, tz)) {
						origin = Vector3(float(tx), 0.0f, float(tz));
						found = true;
						break;
					}
				}
				if (found) break;
			}
		}
	}
	int n = 1;
	if (amount > 6.5) {
		n = std::clamp(int(std::ceil(amount / 4.0)), 3, 6);
	} else if (amount > 4.2) {
		n = 3;
	} else if (amount > 1.25) {
		n = 2;
	}
	const double share = amount / double(n);
	const double base_angle = double(dice->randf()) * Math_TAU;
	const double step = Math_TAU / double(n);
	for (int i = 0; i < n; ++i) {
		const double angle = base_angle + step * double(i) + double(dice->randf_range(-0.35f, 0.35f));
		const double speed = n > 1 ? double(dice->randf_range(1.6f, 3.2f)) : double(dice->randf_range(0.7f, 1.7f));
		const double phase = double(dice->randf()) * Math_TAU;
		++dropped_count;
		dropped_value += share;
		const Vector3 velocity(float(std::cos(angle) * speed), 0.0f, float(std::sin(angle) * speed));
		if (drop(Vector3(origin.x, 0.24f, origin.z), velocity, share, phase)) {
			++merged_count;
		}
	}
}

void BlightField::fly(const Mote &m, Vector3 mouth) {
	Flight *f;
	if (flights.size() < FLIGHTS) f = &flights.emplace_back();
	else {
		f = &flights.front();
		for (auto &other : flights) if (other.age > f->age) f = &other;
	}
	*f = {Vector3(m.pos.x, 0, m.pos.z), Vector3(mouth.x, 0, mouth.z), drawn_size(m.amount)};
}

int BlightField::advance(double delta, double magnet, Vector3 lead, const Ref<ColonySim> &sim,
		const Ref<NavFieldOps> &nav, int64_t tick, bool calm, const Callable &collect) {
	for (int i = int(flights.size()) - 1; i >= 0; --i) {
		if ((flights[i].age += delta) >= 0.25) {
			flights[i] = flights.back();
			flights.pop_back();
		}
	}
	const bool live = lead.is_finite(), followers = sim.is_valid() && sim->rat_count() > 0;
	const double pull_sq = PULL * magnet * PULL * magnet;
	const auto grid = nav.is_valid() ? nav->snapshot() : nullptr;
	slots.clear();
	points.clear();
	for (int i = int(motes.size()) - 1; i >= 0; --i) {
		auto &m = motes[i];
		m.age += delta;
		if (!m.pulled && m.age >= LIFE) {
			slots.push_back(-1 - i);
			continue;
		}
		if (m.pulled && !live) {
			m.pulled = false;
			m.vel = Vector3();
		} else if (m.pulled) {
			const double dx = double(lead.x) - m.pos.x, dz = double(lead.z) - m.pos.z;
			const double d = std::sqrt(dx * dx + dz * dz);
			const double speed = std::min(25.0, std::max(START, double(m.vel.length())) + 28 * delta);
			if (d <= std::max(TAKE, speed * delta)) {
				slots.push_back(-1 - i);
				continue;
			}
			m.vel = Vector3(dx / d * speed, 0, dz / d * speed);
			m.pos.x += m.vel.x * delta;
			m.pos.z += m.vel.z * delta;
		} else if (m.vel.length_squared() > 0.0004) {
			const double x = m.pos.x + m.vel.x * delta, z = m.pos.z + m.vel.z * delta;
			bool wall = nav.is_valid() && !grid;
			if (grid) {
				const int c = std::floor((x - grid->bounds.position.x) * 2);
				const int r = std::floor((z - grid->bounds.position.y) * 2);
				wall = c < 0 || r < 0 || c >= grid->cols || r >= grid->rows || grid->solid.ptr()[r * grid->cols + c];
			}
			if (wall) m.vel = Vector3();
			else {
				m.pos.x = x;
				m.pos.z = z;
				m.vel *= std::exp(-7.5 * delta);
			}
		}
		if (m.age < SETTLE) continue;
		if (live) {
			const double dx = double(lead.x) - m.pos.x, dz = double(lead.z) - m.pos.z;
			const double d2 = dx * dx + dz * dz;
			if (d2 <= TAKE * TAKE) {
				slots.push_back(-1 - i);
				continue;
			}
			if (!m.pulled && d2 <= pull_sq) {
				m.pulled = true;
				const double d = std::sqrt(d2);
				if (d > 0.001) m.vel = Vector3(dx / d * START, 0, dz / d * START);
				continue;
			}
		}
		if (!m.pulled && followers) {
			slots.push_back(i);
			points.push_back(m.pos);
		}
	}
	// Resolve every mouth against the same snapshot. Then pay one slot at a
	// time, in reverse order, with the original swap before the callback.
	PackedVector3Array mouths;
	if (!points.is_empty()) mouths = sim->mote_pickups(points, 1.15 * magnet);
	int k = 0, expired = 0;
	for (int slot : slots) {
		const int i = slot < 0 ? -1 - slot : slot;
		const Mote m = motes[i];
		if (slot >= 0) {
			const Vector3 mouth = mouths[k++];
			if (!mouth.is_finite()) continue;
			if (mesh.is_valid()) fly(m, mouth);
		}
		motes[i] = motes.back();
		motes.pop_back();
		if (slot < 0 && !m.pulled && m.age >= LIFE) ++expired;
		else collect.call(m.pos, m.amount, slot < 0);
	}
	if (mesh.is_valid()) draw(tick, calm);
	return expired;
}

void BlightField::draw(int64_t tick, bool calm) {
	// Positions change between drawings. StreetPoseBuffer only uploads changed
	// rows' batch, so settled flicks retain their 12 Hz clock without holding pulls.
	upload->begin();
	for (const auto &m : motes) {
		if (!m.pulled && m.age >= LIFE - 5 && int(std::floor((LIFE - m.age) * 8)) % 2 == 1) continue;
		double size = drawn_size(m.amount), y = 0, yaw = m.phase;
		int ink = 0;
		if (m.age < SETTLE) {
			const double u = std::min(1.0, std::floor(m.age * 12 + 1) / 12 / SETTLE);
			y = std::sin(u * Math_PI) * 0.42;
			size *= Math::lerp(0.7, 1.12, u);
			ink = m.pulled ? 3 : 2;
		} else if (m.pulled) {
			ink = 3;
			y = 0.14;
			if (m.vel.length_squared() > 0.01) yaw = std::atan2(double(m.vel.z), -double(m.vel.x));
		} else if (!calm && (tick + int(m.phase * 7)) % 13 < 2) ink = 1;
		upload->put(Transform3D(Basis(UP, yaw).scaled(ONE * size), Vector3(m.pos.x, y, m.pos.z)), inks[ink]);
	}
	constexpr double steps[] = {0.42, 0.78, 1.0}, sizes[] = {0.95, 0.72, 0.46};
	for (const auto &f : flights) {
		const int k = std::min(int(std::floor(f.age * 12)), 2);
		const auto d = f.to - f.from;
		const double yaw = d.length_squared() > 0.0001 ? std::atan2(double(d.z), -double(d.x)) : 0;
		const auto pos = f.from.lerp(f.to, steps[k]) + UP * 0.3 * std::sin(Math_PI * std::min(steps[k], 0.9));
		upload->put(Transform3D(Basis(UP, yaw).scaled(ONE * f.size * sizes[k]), pos), inks[3]);
	}
	const int count = upload->flush();
	if (mesh->get_visible_instance_count() != count) mesh->set_visible_instance_count(count);
}
