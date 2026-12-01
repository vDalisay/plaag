#include "houses_feeding.h"

#include <algorithm>

#include "render_pack.h"

namespace plaag {

namespace {

HouseEntry *valid_house(SimCore &c, int slot) {
	if (slot < 0 || slot >= (int)c.houses.size() || !c.houses[slot].valid) {
		return nullptr;
	}
	return &c.houses[slot];
}

// Registers the house (or refreshes its door) from a direct Colony call.
int register_house(SimCore &c, int64_t house, float door_x, float door_z, float nx, float nz) {
	const int hid = c.house_slot(house, true);
	HouseEntry &h = c.houses[hid];
	if (!h.valid) {
		h.valid = true;
		h.living = 0;
	}
	h.door_x = door_x;
	h.door_z = door_z;
	h.normal_x = nx;
	h.normal_z = nz;
	return hid;
}

} // namespace

void hide_all_in(SimCore &c, int64_t house, float door_x, float door_z, float nx, float nz) {
	const int hid = register_house(c, house, door_x, door_z, nx, nz);
	const float in_x = door_x - nx * 0.45f;
	const float in_z = door_z - nz * 0.45f;
	Rats &r = c.rats;
	for (int i = 0; i < r.count; i++) {
		if (r.raiding[i] != 0 || r.state[i] == INSIDE || r.state[i] == FUNNEL_IN) {
			continue;
		}
		r.state[i] = FUNNEL_IN;
		r.house[i] = hid;
		r.goal_x[i] = in_x;
		r.goal_z[i] = in_z;
		r.state_t[i] = FUNNEL_TIME;
		r.corpse[i] = 0;
	}
}

void pour_all_out(SimCore &c, int64_t house, float door_x, float door_z, float nx, float nz) {
	const int hid = c.house_slot(house, false);
	if (hid < 0) {
		return;
	}
	const float out_x = door_x + nx * 0.9f;
	const float out_z = door_z + nz * 0.9f;
	// door_normal x UP
	const float side_x = -nz;
	const float side_z = nx;
	Rats &r = c.rats;
	for (int i = 0; i < r.count; i++) {
		if (r.raiding[i] != 0 || r.house[i] != hid) {
			continue;
		}
		if (r.state[i] != INSIDE && r.state[i] != FUNNEL_IN) {
			continue;
		}
		const float a = c.rng.range(0.2f, 2.2f);
		const float b = c.rng.range(-1.6f, 1.6f);
		float sx = out_x + nx * a + side_x * b;
		float sz = out_z + nz * a + side_z * b;
		c.nav.resolve(sx, sz);
		r.pos_x[i] = door_x - nx * 0.35f;
		r.pos_z[i] = door_z - nz * 0.35f;
		r.goal_x[i] = sx;
		r.goal_z[i] = sz;
		r.state[i] = POUR_OUT;
		r.state_t[i] = FUNNEL_TIME;
		r.house[i] = -1;
	}
}

int raid_available_count(const SimCore &c) {
	const Rats &r = c.rats;
	int n = 0;
	for (int i = 0; i < r.count; i++) {
		if (r.is_pup[i] == 0 && r.raiding[i] == 0 && r.state[i] < FUNNEL_IN) {
			n++;
		}
	}
	return n;
}

int start_raid(SimCore &c, int64_t house, float door_x, float door_z, float nx, float nz, int max_n, float duration) {
	Rats &r = c.rats;
	std::vector<std::pair<float, int>> picks;
	for (int i = 0; i < r.count; i++) {
		if (r.is_pup[i] == 0 && r.raiding[i] == 0 && r.state[i] < FUNNEL_IN) {
			const float dx = r.pos_x[i] - door_x;
			const float dz = r.pos_z[i] - door_z;
			picks.emplace_back(dx * dx + dz * dz, i);
		}
	}
	if (picks.empty()) {
		return 0;
	}
	const int hid = register_house(c, house, door_x, door_z, nx, nz);
	std::stable_sort(picks.begin(), picks.end(), [](const auto &a, const auto &b) { return a.first < b.first; });
	const int sent = std::min(max_n, (int)picks.size());
	for (int k = 0; k < sent; k++) {
		const int i = picks[k].second;
		r.raiding[i] = 1;
		r.state[i] = RAID_GO;
		r.house[i] = hid;
		r.goal_x[i] = door_x;
		r.goal_z[i] = door_z;
		r.state_t[i] = RAID_GIVE_UP;
		r.feed_left[i] = duration;
		r.corpse[i] = 0;
	}
	c.dirty_layout = true;
	return sent;
}

std::vector<int64_t> raid_house_handles(const SimCore &c) {
	std::vector<int64_t> out;
	const Rats &r = c.rats;
	for (int i = 0; i < r.count; i++) {
		const int hid = r.house[i];
		if (r.raiding[i] == 0 || hid < 0 || hid >= (int)c.houses.size() || !c.houses[hid].valid) {
			continue;
		}
		const int64_t handle = c.houses[hid].handle;
		if (std::find(out.begin(), out.end(), handle) == out.end()) {
			out.push_back(handle);
		}
	}
	return out;
}

int raiders_inside(const SimCore &c) {
	const Rats &r = c.rats;
	int n = 0;
	for (int i = 0; i < r.count; i++) {
		const int hid = r.house[i];
		if (r.raiding[i] != 0 && r.state[i] == INSIDE && hid >= 0 && hid < (int)c.houses.size() && c.houses[hid].valid) {
			n++;
		}
	}
	return n;
}

void step_inside(SimCore &c, int i, float step_dt, bool is_slice, float cd_base) {
	Rats &r = c.rats;
	if (r.is_pup[i] == 0 && r.bite_cd[i] <= 0.0f && is_slice) {
		// Bite one of the living people inside (the Colony picks who).
		HouseEntry *h = valid_house(c, r.house[i]);
		if (h != nullptr && h->living > 0) {
			c.events.house_bites.push_back(h->handle);
			c.events.house_bite_rats.push_back(r.id[i]);
			r.bite_cd[i] = cd_base;
		}
	}
	if (r.raiding[i] == 0) {
		return;
	}
	r.state_t[i] += step_dt;
	r.feed_left[i] -= step_dt;
	HouseEntry *h = valid_house(c, r.house[i]);
	const bool done = h == nullptr || r.feed_left[i] <= 0.0f || (r.state_t[i] > RAID_MIN_INSIDE && h->living == 0);
	if (!done) {
		return;
	}
	if (h != nullptr) {
		const float side_x = -h->normal_z;
		const float side_z = h->normal_x;
		const float a = c.rng.range(0.5f, 1.3f);
		const float b = c.rng.range(-0.7f, 0.7f);
		r.pos_x[i] = h->door_x - h->normal_x * 0.3f;
		r.pos_z[i] = h->door_z - h->normal_z * 0.3f;
		r.goal_x[i] = h->door_x + h->normal_x * a + side_x * b;
		r.goal_z[i] = h->door_z + h->normal_z * a + side_z * b;
		r.state[i] = POUR_OUT;
		r.state_t[i] = FUNNEL_TIME;
	} else {
		r.state[i] = FOLLOW;
		r.raiding[i] = 0;
		r.house[i] = -1;
	}
}

void step_funnel_in(SimCore &c, int i, float step_dt) {
	Rats &r = c.rats;
	r.state_t[i] -= step_dt;
	const float f = clampf(step_dt / std::fmax(r.state_t[i] + step_dt, 0.02f), 0.0f, 1.0f);
	r.pos_x[i] = lerpf(r.pos_x[i], r.goal_x[i], f);
	r.pos_z[i] = lerpf(r.pos_z[i], r.goal_z[i], f);
	if (r.state_t[i] <= 0.0f) {
		r.state[i] = INSIDE;
		r.state_t[i] = 0.0f;
		return;
	}
	const float sc = lerpf(0.2f, 1.0f, clampf(r.state_t[i] / FUNNEL_TIME, 0.0f, 1.0f));
	pack_plain(c, i, (r.is_pup[i] != 0 ? PUP_SCALE : ADULT_SCALE) * sc);
}

void step_pour_out(SimCore &c, int i, float step_dt) {
	Rats &r = c.rats;
	r.state_t[i] -= step_dt;
	const float f = clampf(step_dt / std::fmax(r.state_t[i] + step_dt, 0.02f), 0.0f, 1.0f);
	r.pos_x[i] = lerpf(r.pos_x[i], r.goal_x[i], f);
	r.pos_z[i] = lerpf(r.pos_z[i], r.goal_z[i], f);
	if (r.state_t[i] <= 0.0f) {
		r.state[i] = FOLLOW;
		r.raiding[i] = 0;
		r.house[i] = -1;
		c.dirty_layout = true;
	}
	const float sc = lerpf(1.0f, 0.2f, clampf(r.state_t[i] / FUNNEL_TIME, 0.0f, 1.0f));
	pack_plain(c, i, (r.is_pup[i] != 0 ? PUP_SCALE : ADULT_SCALE) * sc);
}

int find_corpse(const SimCore &c, float px, float pz, float radius) {
	int best = -1;
	float best_d2 = radius * radius;
	for (int k = 0; k < (int)c.corpse_x.size(); k++) {
		if (c.corpse_meals[k] <= 0) {
			continue;
		}
		const float dx = c.corpse_x[k] - px;
		const float dz = c.corpse_z[k] - pz;
		const float d2 = dx * dx + dz * dz;
		if (d2 <= best_d2) {
			best_d2 = d2;
			best = k;
		}
	}
	return best;
}

bool take_meal(SimCore &c, int i, int ci) {
	if (ci < 0 || c.corpse_meals[ci] <= 0) {
		return false;
	}
	c.corpse_meals[ci]--;
	c.events.meals.push_back(c.corpse_handle[ci]);
	return true;
}

} // namespace plaag
