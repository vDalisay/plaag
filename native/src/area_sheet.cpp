#include "area_sheet.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <godot_cpp/classes/engine.hpp>
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

AreaSheet *AreaSheet::live_surge = nullptr;

AreaSheet::~AreaSheet() {
	if (live_surge == this) live_surge = nullptr;
}

// vfx_areas.gd's kinds.
enum { WAVE, CLOUD, RUPTURE, CRATER, TOLL, TICKS, TELEGRAPH, SURGE, SEEP, SWIPE, BITE, STAR, CROSSES, LANE, SPLASH, TEETH = 27 };
static constexpr int THIN = 100;
static constexpr double MARGIN = 1.4;
static constexpr double FPS = 12.0;
static constexpr int STRIDE = 20;

void AreaSheet::_bind_methods() {
	ClassDB::bind_static_method("AreaSheet", D_METHOD("solid_ink", "kind", "radius", "half"), &AreaSheet::solid_ink);
	ClassDB::bind_method(D_METHOD("setup", "mesh"), &AreaSheet::setup);
	ClassDB::bind_method(D_METHOD("join", "kind", "pos", "radius", "life", "lasts"), &AreaSheet::join);
	ClassDB::bind_method(D_METHOD("print", "kind", "at", "yaw", "radius", "half", "age", "life", "seed", "ink", "thin"), &AreaSheet::print);
	ClassDB::bind_method(D_METHOD("run", "dt", "view", "spent", "most", "cull", "held"), &AreaSheet::run);
	ClassDB::bind_method(D_METHOD("put", "kind", "at", "yaw", "radius", "half", "t", "seed", "ink", "print_radius"), &AreaSheet::put);
	ClassDB::bind_method(D_METHOD("begin"), &AreaSheet::begin);
	ClassDB::bind_method(D_METHOD("flush"), &AreaSheet::flush);
	ClassDB::bind_method(D_METHOD("get_n"), &AreaSheet::get_n);
	ClassDB::bind_method(D_METHOD("get_shown"), &AreaSheet::get_shown);
	ClassDB::bind_method(D_METHOD("get_cap"), &AreaSheet::get_cap);
	ClassDB::bind_method(D_METHOD("set_limit", "value"), &AreaSheet::set_limit);
	ClassDB::bind_method(D_METHOD("set_endless", "value"), &AreaSheet::set_endless);
	ClassDB::bind_method(D_METHOD("hold_surge", "at", "reach", "opening"), &AreaSheet::hold_surge);
	ClassDB::bind_method(D_METHOD("surge_hit", "at"), &AreaSheet::surge_hit);
	ClassDB::bind_method(D_METHOD("set_surge_clock", "clock"), &AreaSheet::set_surge_clock);
	ClassDB::bind_method(D_METHOD("surge_active"), &AreaSheet::surge_active);
	ClassDB::bind_method(D_METHOD("surge_radius", "dt"), &AreaSheet::surge_radius);
	ClassDB::bind_method(D_METHOD("get_surge_at"), &AreaSheet::get_surge_at);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "n"), "", "get_n");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "cap"), "", "get_cap");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "shown"), "", "get_shown");
}

void AreaSheet::setup(const Ref<MultiMesh> &target) {
	ERR_FAIL_COND(target.is_null() || !target->is_using_colors() || !target->is_using_custom_data());
	mesh = target;
	cap = limit = mesh->get_instance_count();
	marks.resize(cap);
	data.resize(int64_t(cap) * STRIDE);
	data.fill(0.0f);
}

void AreaSheet::set_limit(int value) {
	limit = value;
	n = std::min(n, limit);
}

void AreaSheet::hold_surge(const Vector3 &at, double reach, double opening) {
	surge_tick = int64_t(Engine::get_singleton()->get_physics_frames());
	surge_at = at;
	surge_reach = reach;
	surge_open = opening;
	live_surge = this;
}

void AreaSheet::surge_hit(const Vector3 &at) {
	if (surge_reach <= 0.0 || surge_clock - last_pop < 0.12) {
		return;
	}
	const double dx = double(at.x) - double(surge_at.x);
	const double dz = double(at.z) - double(surge_at.z);
	if (dx * dx + dz * dz > surge_reach * surge_reach) {
		return;
	}
	if (surge_tick < int64_t(Engine::get_singleton()->get_physics_frames()) - 1) {
		return;
	}
	last_pop = surge_clock;
}

void AreaSheet::notify_surge_hit(const Vector3 &at) {
	if (live_surge) {
		live_surge->surge_hit(at);
	}
}

bool AreaSheet::surge_active() const {
	return surge_tick == int64_t(Engine::get_singleton()->get_physics_frames());
}

double AreaSheet::surge_radius(double dt) const {
	const double kick = (surge_clock - dt - last_pop < 1.0 / FPS) ? 1.08 : 1.0;
	return surge_reach * surge_open * kick;
}

// About how many m2 of solid red and black a mark prints.
double AreaSheet::solid_ink(int kind, double r, double half) {
	switch (kind) {
		case WAVE: return 5.0 * r * std::clamp(0.075 * r, 0.30, 0.72);
		case CLOUD: return 0.15 * r * r;
		case RUPTURE: return 0.8 + 1.1 * r;
		case CRATER: return 0.30 * r * r;
		case TOLL: return 2.2 * r;
		case SEEP: return 0.35 * r * r;
		case SWIPE: return 0.18 * half * r * r;
		case BITE: return 0.6 * r * r;
		case STAR: return 0.30 * r * r;
		case SPLASH: return 0.35 * r * r;
	}
	return 0.2 * r * r;
}

int AreaSheet::join(int kind, const Vector3 &pos, double radius, double life, bool lasts) {
	int over = 0;
	for (int i = 0; i < n; ++i) {
		Mark &m = marks[i];
		if (m.kind != kind) {
			continue;
		}
		const double apart = Vector2(m.at.x - pos.x, m.at.z - pos.z).length();
		const double other = m.radius;
		if (apart < 0.45 * std::max(radius, other) && (lasts || m.age < 0.35 * m.life)) {
			m.radius = std::max(other, radius <= other * 1.5 ? std::min(apart + radius, other * 1.2 + 0.1) : radius);
			if (lasts) {
				m.life = std::max(double(m.life), m.age + life);
			}
			return -1;
		}
		over += apart < 0.6 * (radius + other);
	}
	return over;
}

void AreaSheet::print(int kind, const Vector3 &at, double yaw, double radius, double half, double age, double life,
		double seed, const Color &ink, int thin) {
	if (limit <= 0) {
		return;
	}
	int i = n;
	if (n < limit) {
		++n;
	} else {
		i = 0;
		double most = -1.0;
		for (int k = 0; k < n; ++k) {
			const double elapsed = double(marks[k].age) / marks[k].life;
			if (elapsed > most) {
				i = k;
				most = elapsed;
			}
		}
	}
	marks[i] = { kind, at, float(yaw), float(radius), float(half), float(age), float(life), float(seed), ink, uint8_t(thin) };
}

double AreaSheet::run(double dt, const Rect2 &view, double spent, double most, bool cull, int held) {
	shown = 0;
	const bool area = view.has_area();
	int i = 0;
	while (i < n) {
		Mark &m = marks[i];
		m.age += dt;
		if (m.age >= m.life) {
			--n;
			if (i < n) {
				marks[i] = marks[n];
			}
			continue;
		}
		++i;
		const Vector2 flat(m.at.x, m.at.z);
		if (cull && area && !view.grow(m.radius * MARGIN).has_point(flat)) {
			continue;
		}
		const double t = std::floor(m.age * FPS + 0.5) / FPS / m.life;
		if (area && view.grow(m.radius * 0.5).has_point(flat)) {
			const double solid = solid_ink(m.kind, m.radius, m.half);
			if (m.thin == 0 && spent + solid > most * view.get_area()) {
				m.thin = 1;
			}
			spent += solid * (m.thin == 1 ? 0.2 : 1.0);
		}
		write(shown, m.kind + (m.thin == 1 ? THIN : 0), m.at, m.yaw, m.radius, m.half, std::clamp(t, 0.0, 1.0), m.seed, m.ink, m.radius);
		++shown;
	}
	if (held && cull) {
		shown = std::min(shown, std::max(0, cap - held));
	}
	return spent;
}

void AreaSheet::put(int kind, const Vector3 &at, double yaw, double radius, double half, double t, double seed,
		const Color &ink, double print_radius) {
	if (shown < cap) {
		write(shown++, kind, at, yaw, radius, half, t, seed, ink, print_radius);
	}
}

void AreaSheet::write(int i, int kind, const Vector3 &at, double yaw, double radius, double half, double t,
		double seed, const Color &ink, double print_radius) {
	const real_t wide = radius * 2.0 * MARGIN;
	Basis b(Vector3(0, 1, 0), yaw);
	// Lay the existing teeth cut across the Swipe strip. Its arc spans
	// local X and occupies approximately the forward half of the print.
	if (kind % THIN == TEETH) {
		b.set_column(2, b.get_column(2) * (half / radius));
		half = Math_PI * 0.4;
	}
	// Endless cuts its blood anew (spill, gnash in the shader).
	if (endless && kind % THIN == SPLASH) {
		kind += 3;
	} else if (endless && kind % THIN == BITE) {
		kind += 8;
	}
	const float row[STRIDE] = {
		b[0].x * wide, b[0].y, b[0].z * wide, at.x,
		b[1].x * wide, b[1].y, b[1].z * wide, at.y,
		b[2].x * wide, b[2].y, b[2].z * wide, at.z,
		ink.r, ink.g, ink.b, float(half / Math_PI),
		float(kind), float(t), float(seed), float(print_radius),
	};
	if (std::memcmp(data.ptr() + i * STRIDE, row, sizeof(row)) != 0) {
		std::memcpy(data.ptrw() + i * STRIDE, row, sizeof(row));
		changed = true;
	}
}

void AreaSheet::flush() {
	if (changed && shown) {
		mesh->set_buffer(data);
		changed = false;
	}
	if (mesh->get_visible_instance_count() != shown) {
		mesh->set_visible_instance_count(shown);
	}
}
