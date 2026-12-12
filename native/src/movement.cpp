#include "movement.h"

#include <algorithm>

namespace plaag {

MoveFrame make_move_frame(const SimCore &c) {
	MoveFrame f;
	const LeadInput &L = c.lead;
	const Params &p = c.params;
	f.lpx = L.x;
	f.lpz = L.z;
	f.t_now = c.time;
	f.top_speed = L.max_speed * p.speed_factor * L.frenzy_mult;
	f.surge_speed = f.top_speed * p.surge_speed_mult;
	f.surge_r2 = p.surge_radius * p.surge_radius;
	const NavGrid &n = c.nav;
	f.has_nav = n.has_walls();
	f.nav_bx = f.has_nav ? n.bx : -34.0f;
	f.nav_bz = f.has_nav ? n.bz : -34.0f;
	f.nav_ex = f.has_nav ? n.end_x() - 0.35f : 33.65f;
	f.nav_ez = f.has_nav ? n.end_z() - 0.35f : 33.65f;
	f.nav_minx = f.nav_bx + 0.35f;
	f.nav_minz = f.nav_bz + 0.35f;
	f.inv_wcell = 1.0f / n.wall_cell;
	f.inv_fcell = 1.0f / n.flow_cell;
	return f;
}

// Resolve at the face we actually entered. Pushing by the baked cell
// vector every frame threw a rat half a cell back into the crowd each time
// it pressed against a wall. Only use that recovery for an embedded start.
static void slide_step(const SimCore &c, const MoveFrame &f, float px, float pz,
        float &x, float &z, float &vx, float &vz) {
    auto blocked = [&](float a, float b) {
        const auto &n = c.nav;
        int col = clampi(int((a - f.nav_bx) * f.inv_wcell), 0, n.w_cols - 1);
        int row = clampi(int((b - f.nav_bz) * f.inv_wcell), 0, n.w_rows - 1);
        return n.solid[row * n.w_cols + col] != 0;
    };
    float dx = x - px, dz = z - pz;
    int steps = 1 + int(std::max(std::abs(dx), std::abs(dz)) * f.inv_wcell * 2.0f);
    if (steps == 1 && !blocked(x, z) && (!blocked(px, z) || !blocked(x, pz))) return;
    if (blocked(px, pz)) {
        wall_slide(c, f, x, z);
        return;
    }
    dx /= steps;
    dz /= steps;
    x = px;
    z = pz;
    for (int j = 0; j < steps; ++j) {
        if (blocked(x + dx, z)) {
            dx = vx = 0;
        } else {
            x += dx;
        }
        if (blocked(x, z + dz)) {
            dz = vz = 0;
        } else {
            z += dz;
        }
    }
}

void knock_slide(SimCore &c, const MoveFrame &f, int i, float step_dt) {
	Rats &r = c.rats;
	r.knock_t[i] = std::fmax(0.0f, r.knock_t[i] - step_dt);
	float k = r.knock_t[i] / KNOCK_TIME;
	if (r.air_len[i] > 0.0f) {
		// Thrown: as fast to the end, and it lands where it was thrown.
		r.air_t[i] = std::fmin(r.air_len[i], r.air_t[i] + step_dt);
		k = 1.0f;
		if (r.knock_t[i] <= 0.0f) {
			r.air_len[i] = 0.0f;
		}
	}
	float x = clampf(r.pos_x[i] + r.knock_vx[i] * k * step_dt, f.nav_minx, f.nav_ex);
	float z = clampf(r.pos_z[i] + r.knock_vz[i] * k * step_dt, f.nav_minz, f.nav_ez);
	if (f.has_nav) {
		slide_step(c, f, r.pos_x[i], r.pos_z[i], x, z, r.knock_vx[i], r.knock_vz[i]);
	}
	r.pos_x[i] = x;
	r.pos_z[i] = z;
	// The shove spends the rat's own run.
	r.vel_x[i] *= 0.9f;
	r.vel_z[i] *= 0.9f;
}

namespace {

int flow_index(const NavGrid &n, const MoveFrame &f, float x, float z, int &fr, int &fc) {
	fc = clampi((int)((x - f.nav_bx) * f.inv_fcell), 0, n.f_cols - 1);
	fr = clampi((int)((z - f.nav_bz) * f.inv_fcell), 0, n.f_rows - 1);
	return fr * n.f_cols + fc;
}

} // namespace

float way_to(SimCore &c, const MoveFrame &f, int i, float gx, float gz, bool check, float &dir_x, float &dir_z) {
	Rats &r = c.rats;
	const float px = r.pos_x[i];
	const float pz = r.pos_z[i];
	const float dx = gx - px;
	const float dz = gz - pz;
	const float d = std::sqrt(dx * dx + dz * dz);
	if (d < 1e-4f) {
		dir_x = 0.0f;
		dir_z = 0.0f;
		return 0.0f;
	}
	dir_x = dx / d;
	dir_z = dz / d;
	NavGrid &n = c.nav;
	if (!f.has_nav || n.f_cols <= 0) {
		return d;
	}
	if (check) {
		r.blocked[i] = (d > 12.0f || (d > 0.8f && line_blocked(n, px, pz, gx, gz))) ? 1 : 0;
	}
	if (r.blocked[i] == 0) {
		return d;
	}
	// A wall is in the way: take the flow field, if the goal lies toward the Lead Rat.
	int fr, fc, gr, gcc;
	const int here = flow_index(n, f, px, pz, fr, fc);
	const int there = flow_index(n, f, gx, gz, gr, gcc);
	const int dh = n.dist[here];
	const int dg = n.dist[there];
	if (dh >= 0 && (dg < 0 || dg < dh)) {
		n.solve_cell(here, fr, fc);
		const float fx = n.flow_x[here];
		const float fz = n.flow_z[here];
		if (fx != 0.0f || fz != 0.0f) {
			dir_x = fx;
			dir_z = fz;
		}
	}
	return d;
}

void move_rat(SimCore &c, const MoveFrame &f, int i, float dvx, float dvz, float sep_w, float agility,
		float delta, float &out_vx, float &out_vz) {
	Rats &r = c.rats;
	const FollowTuning &t = c.params.follow;
	const float px = r.pos_x[i];
	const float pz = r.pos_z[i];
	float vx = r.vel_x[i];
	float vz = r.vel_z[i];

	// Look a moment ahead: about to run into a wall? Steer off it now.
	if (f.has_nav) {
		const NavGrid &n = c.nav;
		const float ax = px + vx * 0.3f;
		const float az = pz + vz * 0.3f;
		const int wc = clampi((int)((ax - f.nav_bx) * f.inv_wcell), 0, n.w_cols - 1);
		const int wr = clampi((int)((az - f.nav_bz) * f.inv_wcell), 0, n.w_rows - 1);
		const int widx = wr * n.w_cols + wc;
		if (n.solid[widx] != 0) {
			const float qx = n.push_x[widx];
			const float qz = n.push_z[widx];
			const float ql = std::sqrt(qx * qx + qz * qz);
			if (ql > 1e-4f) {
				const float sp = std::sqrt(vx * vx + vz * vz);
				dvx += qx / ql * sp * 0.8f;
				dvz += qz / ql * sp * 0.8f;
			}
		}
	}

	// Momentum: swing the run toward the desired one at a limited turn rate,
	// speed up or brake at a limited acceleration.
	const float max_dv = t.acceleration * agility * delta;
	const float sp = std::sqrt(vx * vx + vz * vz);
	const float dsp = std::sqrt(dvx * dvx + dvz * dvz);
	if (sp < 0.3f) {
		float ex = dvx - vx;
		float ez = dvz - vz;
		const float el = std::sqrt(ex * ex + ez * ez);
		if (el > max_dv) {
			ex *= max_dv / el;
			ez *= max_dv / el;
		}
		vx += ex;
		vz += ez;
	} else {
		const float a0 = std::atan2(vz, vx);
		float da = 0.0f;
		float want = 0.0f;
		if (dsp > 0.05f) {
			da = std::atan2(dvz, dvx) - a0;
			da = std::remainder(da, TAU);
			want = dsp;
		}
		const float max_da = t.turn_rate * agility * delta;
		const float turn = clampf(da, -max_da, max_da);
		// Still facing away from where it wants to go: ease off while turning.
		const float target = want * std::fmax(0.0f, std::cos(da - turn));
		float ns = sp;
		if (target > ns) {
			ns = std::fmin(target, ns + max_dv);
		} else {
			ns = std::fmax(target, ns - max_dv);
		}
		const float a1 = a0 + turn;
		vx = std::cos(a1) * ns;
		vz = std::sin(a1) * ns;
	}

	// The crowd push is a contact: a rat shoved back off its neighbours loses
	// the run it had into them, relative to theirs (else a crowd running into
	// a pile packs it; a stream running together keeps its pace).
	const float sx = c.sep_x[i] * sep_w;
	const float sz = c.sep_z[i] * sep_w;
	const float sl = std::sqrt(sx * sx + sz * sz);
	if (sl > 1e-4f) {
		const float ux = sx / sl;
		const float uz = sz / sl;
		const float vn = (vx - c.nb_vx[i]) * ux + (vz - c.nb_vz[i]) * uz;
		if (vn < 0.0f) {
			const float k = std::fmin(1.0f, sl / (0.1f * t.spacing));
			vx -= vn * ux * k;
			vz -= vn * uz * k;
		}
	}
	float nx = px + vx * delta + sx;
	float nz = pz + vz * delta + sz;

	// Keep off the Lead Rat itself.
	const float ldx = px - f.lpx;
	const float ldz = pz - f.lpz;
	const float ld2 = ldx * ldx + ldz * ldz;
	if (ld2 < 0.65f && ld2 > 0.0001f) {
		const float ldl = std::sqrt(ld2);
		const float push = (1.0f - ldl / 0.806f) * 5.5f * delta;
		nx += ldx / ldl * push;
		nz += ldz / ldl * push;
	}

	nx = clampf(nx, f.nav_minx, f.nav_ex);
	nz = clampf(nz, f.nav_minz, f.nav_ez);
	if (f.has_nav) {
		slide_step(c, f, px, pz, nx, nz, vx, vz);
	}
	r.pos_x[i] = nx;
	r.pos_z[i] = nz;
	r.vel_x[i] = vx;
	r.vel_z[i] = vz;
	if (vx * vx + vz * vz > 0.16f) {
		r.yaw[i] = lerp_angle(r.yaw[i], std::atan2(vx, vz), std::fmin(1.0f, delta * 18.0f));
	}
	out_vx = vx;
	out_vz = vz;
}

} // namespace plaag
