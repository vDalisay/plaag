#include "ink_motes.h"

#include <algorithm>
#include <cmath>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

using namespace godot;

enum { PUFF, DROP, TICK, FLAME };

void InkMotes::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "mesh", "oriented"), &InkMotes::setup);
	ClassDB::bind_method(D_METHOD("emit", "pos", "vel", "shape", "life", "curve", "color", "grav", "drag",
			"axis", "floor_y", "pre"), &InkMotes::emit, DEFVAL(0.0), DEFVAL(0.0), DEFVAL(Vector3()),
			DEFVAL(-INFINITY), DEFVAL(0.0));
	ClassDB::bind_method(D_METHOD("update", "dt"), &InkMotes::update);
	ClassDB::bind_method(D_METHOD("flush"), &InkMotes::flush);
	ClassDB::bind_method(D_METHOD("clear"), &InkMotes::clear);
	ClassDB::bind_method(D_METHOD("get_n"), &InkMotes::get_n);
	ClassDB::bind_method(D_METHOD("get_limit"), &InkMotes::get_limit);
	ClassDB::bind_method(D_METHOD("set_limit", "value"), &InkMotes::set_limit);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "n"), "", "get_n");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "limit"), "set_limit", "get_limit");
}

void InkMotes::setup(const Ref<MultiMesh> &target, bool is_oriented) {
	ERR_FAIL_COND(target.is_null() || target->get_transform_format() != MultiMesh::TRANSFORM_3D ||
			!target->is_using_colors() || target->is_using_custom_data());
	mesh = target;
	oriented = is_oriented;
	const int cap = mesh->get_instance_count();
	motes.resize(cap);
	data.resize(int64_t(cap) * 16);
	data.fill(0.0f);
	limit = cap;
}

bool InkMotes::step(Mote &m, double dt) {
	const double age = m.age + dt;
	if (age >= m.life) {
		return false;
	}
	m.age = age;
	Vector3 v = m.vel;
	v.y -= m.grav * dt;
	if (m.drag > 0) {
		v *= std::max(0.0, 1.0 - m.drag * dt);
	}
	Vector3 p = m.pos + v * dt;
	if (p.y < m.floor) {
		p.y = m.floor;
		v = Vector3();
	}
	m.pos = p;
	m.vel = v;
	return true;
}

static double smooth(double from, double to, double x) {
	const double t = std::clamp((x - from) / (to - from), 0.0, 1.0);
	return t * t * (3.0 - 2.0 * t);
}

void InkMotes::write(int i) {
	const Mote &m = motes[i];
	const double f = double(m.age) / m.life;
	double s = 1.0;
	Vector3 sh = m.shape;
	switch (m.curve) {
		case PUFF:
		case FLAME: {
			const double x = std::min(f / 0.18, 1.0);
			s = (1.0 - (1.0 - x) * (1.0 - x)) * (1.0 - smooth(0.45, 1.0, f)) * (0.75 + 0.4 * f);
			if (m.curve == FLAME) {
				sh.y *= 0.7 + 0.45 * std::abs(std::sin(m.age * 19.0 + m.seed));
			}
		} break;
		case DROP:
			s = std::min(f / 0.08, 1.0) * (1.0 - smooth(0.55, 1.0, f));
			break;
		case TICK:
			s = std::min(f / 0.1, 1.0) * (f < 0.5 ? 1.0 : (1.0 - f) * 2.0);
			break;
	}
	sh *= std::max(s, 0.0001);
	const Basis b = oriented
			? Basis(m.basis.get_column(0) * sh.x, m.basis.get_column(1) * sh.y, m.basis.get_column(2) * sh.z)
			: Basis::from_scale(sh);
	float *row = data.ptrw() + i * 16;
	for (int r = 0; r < 3; ++r) {
		row[r * 4] = b[r].x;
		row[r * 4 + 1] = b[r].y;
		row[r * 4 + 2] = b[r].z;
		row[r * 4 + 3] = m.pos[r];
	}
	row[12] = m.color.r;
	row[13] = m.color.g;
	row[14] = m.color.b;
	row[15] = m.color.a;
	changed = true;
}

void InkMotes::emit(const Vector3 &pos, const Vector3 &vel, const Vector3 &shape, double life, int curve,
		const Color &color, double grav, double drag, const Vector3 &axis, double floor_y, double pre) {
	if (limit <= 0 || life <= 0 || motes.empty()) {
		return;
	}
	int i = n;
	if (n < limit) {
		++n;
	} else {
		double most = -1.0;
		i = 0;
		for (int k = 0; k < n; ++k) {
			const double elapsed = double(motes[k].age) / motes[k].life;
			if (elapsed > most) {
				i = k;
				most = elapsed;
			}
		}
	}
	Mote &m = motes[i];
	m.pos = pos;
	m.vel = vel;
	m.shape = shape;
	m.floor = floor_y;
	m.age = 0;
	m.life = life;
	m.grav = grav;
	m.drag = drag;
	m.seed = UtilityFunctions::randf() * Math_TAU;
	m.curve = curve;
	m.color = color;
	if (oriented) {
		Vector3 z;
		if (axis.length_squared() > 0.000001) {
			z = axis.normalized();
		} else {
			const double x = UtilityFunctions::randf() - 0.5;
			const double y = UtilityFunctions::randf() - 0.5;
			z = Vector3(x, y, UtilityFunctions::randf() - 0.5).normalized();
		}
		const Vector3 up = std::abs(z.y) < 0.95 ? Vector3(0, 1, 0) : Vector3(1, 0, 0);
		const Vector3 x = up.cross(z).normalized();
		m.basis = Basis(x, z.cross(x), z);
	}
	if (pre > 0) {
		step(m, pre);
	}
	write(i);
}

void InkMotes::update(double dt) {
	int i = 0;
	while (i < n) {
		if (!step(motes[i], dt)) {
			--n;
			if (i < n) {
				motes[i] = motes[n];
			}
			changed = true;
			continue;
		}
		write(i);
		++i;
	}
}

void InkMotes::flush() {
	if (mesh.is_null()) {
		return;
	}
	if (changed && n) {
		mesh->set_buffer(data);
	}
	changed = false;
	if (shown != n) {
		shown = n;
		mesh->set_visible_instance_count(n);
	}
}

void InkMotes::clear() {
	n = 0;
	flush();
}
