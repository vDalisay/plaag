#include "ink_motes.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

using namespace godot;

enum { PUFF, DROP, TICK, FLAME };

void InkMotes::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "mesh", "oriented"), &InkMotes::setup);
	ClassDB::bind_method(D_METHOD("emit", "pos", "vel", "shape", "life", "curve", "color", "grav", "drag",
			"axis", "floor_y", "pre"), &InkMotes::emit, DEFVAL(0.0), DEFVAL(0.0), DEFVAL(Vector3()),
			DEFVAL(-INFINITY), DEFVAL(0.0));
	ClassDB::bind_method(D_METHOD("emit_bite", "pos", "away", "scale", "is_lead", "cam_up",
			"ground_y", "lift_alpha", "fleck_scale", "full"), &InkMotes::emit_bite);
	ClassDB::bind_method(D_METHOD("emit_dust_ring", "pos", "count", "r0", "speed", "size_y",
			"life", "ground_y", "lift_alpha", "fleck_scale"), &InkMotes::emit_dust_ring);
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
	frac.assign(cap, 0.0);
	shadow.assign(size_t(cap) * 16, 0.0f);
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
	float *row = shadow.data() + size_t(i) * 16;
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
		const double *f = frac.data();
		for (int k = 0; k < n; ++k) {
			if (f[k] > most) {
				i = k;
				most = f[k];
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
	frac[i] = double(m.age) / double(m.life);
	write(i);
}

void InkMotes::emit_bite(const Vector3 &pos, const Vector3 &away, double scale, bool is_lead,
		const Vector3 &cam_up, double ground_y, double lift_alpha, double fleck_scale, bool full) {
	constexpr double STROKE_K = 1.6;
	constexpr double STROKE_LEN_K = 1.5;
	const Color red(0.72f, 0.12f, 0.10f, float(lift_alpha));
	const Color sepia(0.42f, 0.36f, 0.29f, float(lift_alpha));
	const Color ink(0.06f, 0.05f, 0.04f, float(lift_alpha));
	const Color pale(0.93f, 0.88f, 0.76f, float(lift_alpha));
	const double k = is_lead ? 1.20 : 0.90;
	const Vector3 up(0, 1, 0);
	const Vector3 side = away.cross(up);
	const Vector3 contact = Vector3(pos.x, 0.52f, pos.z) - away * 0.14;
	const int raw_n = std::clamp(int(std::round(scale)) + (is_lead ? 4 : 2), 3, 6);
	const int count = full ? raw_n : std::max(1, (raw_n + 1) / 2);
	const double sx_f = STROKE_K * fleck_scale;
	const double sz_f = STROKE_LEN_K * fleck_scale;
	for (int i = 0; i < count; ++i) {
		const Vector3 jet = away.rotated(up, UtilityFunctions::randf_range(-0.48, 0.48));
		const double spd = UtilityFunctions::randf_range(1.7, 3.8);
		const double vy = UtilityFunctions::randf_range(0.7, 1.8);
		const Vector3 vel = jet * spd + up * vy;
		if (i == 0) {
			emit(contact, vel, Vector3(0.085 * k * sx_f, 0.065 * k * sx_f, 0.31 * k * sz_f),
					0.32 * fleck_scale, DROP, red, 8.0, 0.7, jet, -INFINITY, 0.0);
		} else {
			const Vector3 p = contact + side * UtilityFunctions::randf_range(-0.10, 0.10);
			const double sz = UtilityFunctions::randf_range(0.065, 0.12) * k;
			const double lf = UtilityFunctions::randf_range(0.27, 0.46);
			emit(p, vel, Vector3(0.95 * sz * sx_f, 0.75 * sz * sx_f, 2.3 * sz * sz_f),
					lf * fleck_scale, DROP, (i % 3 != 0) ? red : sepia, 9.0, 0.4, -vel, ground_y + 0.03, 0.0);
		}
	}
	const Vector3 slash = (away + cam_up * 0.65).normalized();
	emit(contact, away * 1.4, Vector3(0.082 * k * sx_f, 0.05 * k * sx_f, 0.77 * k * sz_f),
			0.16 * fleck_scale, TICK, ink, 0.0, 3.0, slash, -INFINITY, 0.0);
	if (is_lead) {
		emit(contact + side * 0.15, away, Vector3(0.06 * sx_f, 0.045 * sx_f, 0.50 * sz_f),
				0.13 * fleck_scale, TICK, pale, 0.0, 3.0, slash, -INFINITY, 0.0);
	}
}

void InkMotes::emit_dust_ring(const Vector3 &pos, int count, double r0, double speed, double size_y,
		double life, double ground_y, double lift_alpha, double fleck_scale) {
	if (count <= 0) {
		return;
	}
	constexpr double GRIT_K = 1.5;
	const double grain = std::clamp(size_y * 0.42, 0.045, 0.12);
	const double floor_y = ground_y + 0.02;
	const Color ink(0.06f, 0.05f, 0.04f, float(lift_alpha));
	const Color dust(0.44f, 0.41f, 0.37f, float(lift_alpha));
	const Color pale(0.93f, 0.88f, 0.76f, float(lift_alpha));
	const Vector3 up(0, 1, 0);
	const double glife = life * 1.35;
	const double slife = life * 1.6;
	const double ssize = grain * 0.7;
	for (int i = 0; i < count; ++i) {
		const double a = Math_TAU * double(i) / double(count) + UtilityFunctions::randf() * 0.4;
		const Vector3 o(std::cos(a), 0.0, std::sin(a));
		// _grit(pos + o * r0, o, 0.3, speed, 3, grain, life * 1.35)
		const Vector3 gpos = pos + o * r0;
		for (int j = 0; j < 3; ++j) {
			const double rot = UtilityFunctions::randf_range(-0.3, 0.3);
			const Vector3 oj = o.rotated(up, rot);
			const bool stone = (j % 5 == 4);
			const Color &col = (stone || j % 3 == 2) ? ink : (j % 3 == 1 ? dust : pale);
			const double b = grain * UtilityFunctions::randf_range(0.35, 1.0) * (stone ? 2.1 : 1.0);
			const double sx = UtilityFunctions::randf_range(0.7, 1.3);
			const double sy = UtilityFunctions::randf_range(0.45, 0.9);
			const double sz = UtilityFunctions::randf_range(0.8, 1.7);
			const double v_spd = UtilityFunctions::randf_range(0.4, 1.2);
			const double v_up = UtilityFunctions::randf_range(0.5, 2.2);
			const double p_off = UtilityFunctions::randf();
			const double l_mul = UtilityFunctions::randf_range(0.65, 1.15);
			// The same float32 steps as vfx_recipes.gd _grit and _ge, left to right.
			const Vector3 vel = (oj * speed) * v_spd + (up * v_up) * (stone ? 1.7 : 1.0);
			emit(Vector3(gpos.x, floor_y + 0.1, gpos.z) + (oj * p_off) * 0.3, vel,
					((Vector3(sx, sy, sz) * b) * GRIT_K) * fleck_scale, glife * l_mul * fleck_scale, DROP, col,
					stone ? 13.0 : 8.0, stone ? 0.5 : 1.5, Vector3(), floor_y, 0.0);
		}
		if (i % 3 == 0) {
			// _settle(pos + o * (r0 + speed * 0.12), o * speed * 0.25, 4, grain * 0.7, life * 1.6)
			const Vector3 spos = pos + o * (r0 + speed * 0.12);
			const Vector3 svel = (o * speed) * 0.25;
			const double at_y = floor_y + UtilityFunctions::randf_range(0.25, 0.7);
			const Vector3 at(spos.x, at_y, spos.z);
			for (int j = 0; j < 4; ++j) {
				const double b = ssize * UtilityFunctions::randf_range(0.4, 1.0);
				const double px = UtilityFunctions::randf_range(-0.3, 0.3);
				const double py = UtilityFunctions::randf_range(-0.12, 0.2);
				const double pz = UtilityFunctions::randf_range(-0.3, 0.3);
				const double vm = UtilityFunctions::randf_range(0.7, 1.2);
				const double vx = UtilityFunctions::randf_range(-0.25, 0.25);
				const double vy = UtilityFunctions::randf_range(0.0, 0.35);
				const double vz = UtilityFunctions::randf_range(-0.25, 0.25);
				const double sx = UtilityFunctions::randf_range(0.8, 1.3);
				const double sy = UtilityFunctions::randf_range(0.5, 0.9);
				const double sz = UtilityFunctions::randf_range(0.8, 1.4);
				const double lm = UtilityFunctions::randf_range(0.7, 1.1);
				const Color &col = (j % 3 == 0) ? pale : (j % 5 == 4 ? ink : dust);
				emit(at + Vector3(px, py, pz), svel * vm + Vector3(vx, vy, vz),
						((Vector3(sx, sy, sz) * b) * GRIT_K) * fleck_scale, slife * lm * fleck_scale, PUFF, col,
						0.45, 1.8, Vector3(), floor_y, 0.0);
			}
		}
	}
}

void InkMotes::update(double dt) {
	int i = 0;
	while (i < n) {
		if (!step(motes[i], dt)) {
			--n;
			if (i < n) {
				motes[i] = motes[n];
				frac[i] = frac[n];
			}
			changed = true;
			continue;
		}
		frac[i] = double(motes[i].age) / double(motes[i].life);
		write(i);
		++i;
	}
}

void InkMotes::flush() {
	if (mesh.is_null()) {
		return;
	}
	if (changed && n) {
		std::memcpy(data.ptrw(), shadow.data(), size_t(n) * 16 * sizeof(float));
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
