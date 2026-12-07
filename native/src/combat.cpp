#include "combat.h"

#include <algorithm>
#include <utility>

namespace plaag {

bool arc_contains(float ox, float oz, float dir_x, float dir_y, float dir_z,
		float radius, float half, float feet, float px, float pz) {
	const float x = px - ox;
	const float z = pz - oz;
	const float l2 = x * x + z * z;
	if (l2 > radius * radius) {
		return false;
	}
	if (l2 <= feet * feet) {
		return true;
	}
	// Unsigned angle between dir and (x, 0, z), as Vector3.signed_angle_to.
	const float cx = dir_y * z;
	const float cy = dir_z * x - dir_x * z;
	const float cz = -dir_y * x;
	const float cross_len = std::sqrt(cx * cx + cy * cy + cz * cz);
	const float dot = dir_x * x + dir_z * z;
	return std::fabs(std::atan2(cross_len, dot)) <= half;
}

void kill_at(SimCore &c, int i) {
	Rats &r = c.rats;
	if (i < 0 || i >= r.count) {
		return;
	}
	const bool was_pup = r.is_pup[i] != 0;
	const uint8_t breed = r.breed[i];
	r.breed_count[breed] = std::max(0, r.breed_count[breed] - 1);
	if (was_pup) {
		r.pup_count = std::max(0, r.pup_count - 1);
	} else {
		r.adult_count = std::max(0, r.adult_count - 1);
		r.breed_adults[breed] = std::max(0, r.breed_adults[breed] - 1);
	}
	Events &e = c.events;
	e.dead_rats.push_back(r.id[i]);
	c.lures.erase(r.id[i]);
	e.deaths.push_back(r.pos_x[i]);
	e.deaths.push_back(r.pos_z[i]);
	e.death_was_pup.push_back(was_pup ? 1 : 0);
	e.death_breed.push_back(was_pup ? (uint8_t)PLAIN : breed);
	r.remove(i);
	c.dirty_layout = true;
}

bool damage_at(SimCore &c, int i, float damage) {
	Rats &r = c.rats;
	r.hp[i] -= c.params.single_wounds && damage > 0.0f ? 1.0f : damage;
	if (r.hp[i] <= 0.0f) {
		kill_at(c, i);
		return true;
	}
	r.hurt_t[i] = HURT_FLASH;
	return false;
}

void index_townsfolk(SimCore &c) {
	for (int cell : c.folk_touched) {
		c.folk_head[cell] = -1;
	}
	c.folk_touched.clear();
	c.folk_entry_next.clear();
	c.folk_entry_k.clear();
	c.index_bites = c.rats.count > 128;
	if (!c.index_bites) {
		return;
	}
	const SpatialHash &h = c.hash;
	if (c.folk_head.size() != h.head.size()) {
		c.folk_head.assign(h.head.size(), -1);
	}
	const float reach = c.params.bite_range;
	// Registered last-to-first so each cell's list runs in snapshot order.
	for (int k = (int)c.folk_x.size() - 1; k >= 0; k--) {
		const int c0 = floori((c.folk_x[k] - reach - h.bx) / HASH_CELL);
		const int c1 = floori((c.folk_x[k] + reach - h.bx) / HASH_CELL);
		const int r0 = floori((c.folk_z[k] - reach - h.bz) / HASH_CELL);
		const int r1 = floori((c.folk_z[k] + reach - h.bz) / HASH_CELL);
		if (c1 < 0 || r1 < 0 || c0 >= h.cols || r0 >= h.rows) {
			continue;
		}
		for (int rr = std::max(0, r0); rr <= std::min(h.rows - 1, r1); rr++) {
			for (int cc = std::max(0, c0); cc <= std::min(h.cols - 1, c1); cc++) {
				const int cell = rr * h.cols + cc;
				if (c.folk_head[cell] < 0) {
					c.folk_touched.push_back(cell);
				}
				c.folk_entry_next.push_back(c.folk_head[cell]);
				c.folk_entry_k.push_back(k);
				c.folk_head[cell] = (int)c.folk_entry_k.size() - 1;
			}
		}
	}
}

void try_bite_street(SimCore &c, int i, float px, float pz, float r2, float cd_base) {
	int best = -1;
	float best_d2 = r2;
	if (c.index_bites) {
		const SpatialHash &h = c.hash;
		const int cc = clampi(floori((px - h.bx) / HASH_CELL), 0, h.cols - 1);
		const int rr = clampi(floori((pz - h.bz) / HASH_CELL), 0, h.rows - 1);
		for (int e = c.folk_head[rr * h.cols + cc]; e >= 0; e = c.folk_entry_next[e]) {
			const int k = c.folk_entry_k[e];
			const float dx = c.folk_x[k] - px;
			const float dz = c.folk_z[k] - pz;
			const float d2 = dx * dx + dz * dz;
			if (d2 <= best_d2) {
				best_d2 = d2;
				best = k;
			}
		}
	} else {
		for (int k = 0; k < (int)c.folk_x.size(); k++) {
			const float dx = c.folk_x[k] - px;
			const float dz = c.folk_z[k] - pz;
			const float d2 = dx * dx + dz * dz;
			if (d2 <= best_d2) {
				best_d2 = d2;
				best = k;
			}
		}
	}
	if (best < 0) {
		return;
	}
	Rats &r = c.rats;
	r.bite_cd[i] = cd_base;
	r.lunge_t[i] = 0.0f;
	const float dx = c.folk_x[best] - px;
	const float dz = c.folk_z[best] - pz;
	if (dx * dx + dz * dz > 0.0001f) {
		r.yaw[i] = std::atan2(dx, dz);
	}
	Events &e = c.events;
	e.bite_folk.push_back(c.folk_handle[best]);
	e.bite_rats.push_back(r.id[i]);
	e.bite_breed.push_back(r.breed[i]);
	e.bite_grown.push_back(r.grown[i]);
	e.bite_at.push_back(c.folk_x[best]);
	e.bite_at.push_back(c.folk_z[best]);
	e.bite_dir.push_back(dx);
	e.bite_dir.push_back(dz);
}

CrowdResult query_crowd(const SimCore &c, float cx, float cz, float radius) {
	CrowdResult out;
	const Rats &r = c.rats;
	const SpatialHash &h = c.hash;
	const float r2 = radius * radius;
	const int c0 = clampi(floori((cx - radius - h.bx) / HASH_CELL), 0, h.cols - 1);
	const int c1 = clampi(floori((cx + radius - h.bx) / HASH_CELL), 0, h.cols - 1);
	const int r0 = clampi(floori((cz - radius - h.bz) / HASH_CELL), 0, h.rows - 1);
	const int r1 = clampi(floori((cz + radius - h.bz) / HASH_CELL), 0, h.rows - 1);
	float sum_x = 0.0f;
	float sum_z = 0.0f;
	for (int rr = r0; rr <= r1; rr++) {
		const int row_off = rr * h.cols;
		for (int cc = c0; cc <= c1; cc++) {
			// The hash is from the last step; like the GDScript sim it can name
			// slots a death has since refilled or emptied (within capacity).
			for (int idx = h.head[row_off + cc]; idx >= 0; idx = h.next[idx]) {
				const float dx = r.pos_x[idx] - cx;
				const float dz = r.pos_z[idx] - cz;
				const float d2 = dx * dx + dz * dz;
				if (d2 <= r2) {
					out.count++;
					sum_x += r.pos_x[idx];
					sum_z += r.pos_z[idx];
					if (d2 < out.nearest_d2) {
						out.nearest_d2 = d2;
						out.nearest_x = r.pos_x[idx];
						out.nearest_z = r.pos_z[idx];
					}
				}
			}
		}
	}
	if (out.count > 0) {
		out.centre_x = sum_x / (float)out.count;
		out.centre_z = sum_z / (float)out.count;
	} else {
		out.centre_x = cx;
		out.centre_z = cz;
	}
	return out;
}

int hit_circle(SimCore &c, float cx, float cz, float radius, bool pups_only, float damage) {
	Rats &r = c.rats;
	const float r2 = radius * radius;
	int hits = 0;
	for (int i = r.count - 1; i >= 0; i--) {
		if (r.state[i] >= FUNNEL_IN || (pups_only && r.is_pup[i] == 0)) {
			continue;
		}
		const float dx = r.pos_x[i] - cx;
		const float dz = r.pos_z[i] - cz;
		if (dx * dx + dz * dz <= r2) {
			damage_at(c, i, damage);
			hits++;
		}
	}
	return hits;
}

// A trail of overlapping area marks is a single blow to each exposed rat.
int hit_circles(SimCore &c, const std::vector<std::pair<float, float>> &centres, float radius, float damage) {
	Rats &r = c.rats;
	const float r2 = radius * radius;
	int hits = 0;
	for (int i = r.count - 1; i >= 0; --i) {
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		for (const auto &centre : centres) {
			const float dx = r.pos_x[i] - centre.first;
			const float dz = r.pos_z[i] - centre.second;
			if (dx * dx + dz * dz <= r2) {
				damage_at(c, i, damage);
				++hits;
				break;
			}
		}
	}
	return hits;
}

int hit_arc(SimCore &c, float ox, float oz, float dx, float dy, float dz, float radius,
		float half, float feet, bool pups_only, float damage) {
	Rats &r = c.rats;
	int hits = 0;
	for (int i = r.count - 1; i >= 0; i--) {
		if (r.state[i] >= FUNNEL_IN || (pups_only && r.is_pup[i] == 0)) {
			continue;
		}
		if (arc_contains(ox, oz, dx, dy, dz, radius, half, feet, r.pos_x[i], r.pos_z[i])) {
			damage_at(c, i, damage);
			hits++;
		}
	}
	return hits;
}

int knockback_circle(SimCore &c, float fx, float fz, float radius, float strength, bool kill_pups, float pup_damage) {
	Rats &r = c.rats;
	const float r2 = radius * radius;
	int affected = 0;
	for (int i = r.count - 1; i >= 0; i--) {
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		const float dx = r.pos_x[i] - fx;
		const float dz = r.pos_z[i] - fz;
		const float d2 = dx * dx + dz * dz;
		if (d2 > r2) {
			continue;
		}
		if (kill_pups && r.is_pup[i] != 0) {
			damage_at(c, i, pup_damage);
		} else {
			const float dl = std::sqrt(d2);
			const float nx = dl > 0.01f ? dx / dl : std::sin(r.phase[i]);
			const float nz = dl > 0.01f ? dz / dl : std::cos(r.phase[i]);
			const float spd = 2.0f * strength / KNOCK_TIME;
			r.knock_vx[i] = nx * spd;
			r.knock_vz[i] = nz * spd;
			r.knock_t[i] = KNOCK_TIME;
			r.air_len[i] = 0.0f;
			if (r.state[i] == FEED) {
				r.state[i] = FOLLOW;
				r.corpse[i] = 0;
			}
		}
		affected++;
	}
	return affected;
}

std::vector<std::pair<float, float>> blast(SimCore &c, float ax, float az, float core, int most, float ring, float strength,
		float ahead_x, float ahead_z, float half) {
	Rats &r = c.rats;
	std::vector<std::pair<float, int>> near; // distance squared, id
	for (int i = 0; i < r.count; i++) {
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		const float dx = r.pos_x[i] - ax;
		const float dz = r.pos_z[i] - az;
		const float d2 = dx * dx + dz * dz;
		if (d2 <= core * core && (half <= 0.0f || arc_contains(ax, az, ahead_x, 0.0f, ahead_z, core, half, 0.5f, r.pos_x[i], r.pos_z[i]))) {
			near.push_back({ d2, r.id[i] });
		}
	}
	std::vector<std::pair<float, float>> dead;
	std::sort(near.begin(), near.end());
	for (int k = 0; k < (int)near.size() && k < most; k++) {
		const int i = r.index(near[k].second);
		if (i < 0) {
			continue;
		}
		const auto at = std::make_pair(r.pos_x[i], r.pos_z[i]);
		if (c.params.single_wounds) {
			if (damage_at(c, i, 1.0f)) {
				dead.push_back(at);
			}
		} else {
			dead.push_back(at);
			kill_at(c, i);
		}
	}
	for (int i = 0; i < r.count; i++) {
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		const float dx = r.pos_x[i] - ax;
		const float dz = r.pos_z[i] - az;
		const float d = std::sqrt(dx * dx + dz * dz);
		if (d > ring || (half > 0.0f && !arc_contains(ax, az, ahead_x, 0.0f, ahead_z, ring, half, 0.5f, r.pos_x[i], r.pos_z[i]))) {
			continue;
		}
		const float nx = d > 0.01f ? dx / d : std::sin(r.phase[i]);
		const float nz = d > 0.01f ? dz / d : std::cos(r.phase[i]);
		// The nearer the farther, and no two alike.
		const float part = (1.0f - 0.75f * d / ring) * c.rng.range(0.75f, 1.15f);
		r.air_h[i] = (0.35f + 0.22f * strength) * part;
		r.air_len[i] = 0.32f + 0.55f * std::sqrt(std::fmax(0.0f, part) * strength / 9.0f);
		// One in five goes over the others' heads.
		if (c.rng.range(0.0f, 1.0f) < 0.2f) {
			r.air_h[i] *= 2.3f;
			r.air_len[i] *= 1.35f;
		}
		r.air_t[i] = 0.0f;
		r.knock_t[i] = r.air_len[i];
		r.knock_vx[i] = nx * strength * part / r.air_len[i];
		r.knock_vz[i] = nz * strength * part / r.air_len[i];
		// On its way it is turned from what threw it.
		r.yaw[i] = std::atan2(nx, nz);
		r.lunge_t[i] = INF;
		if (r.state[i] == FEED) {
			r.state[i] = FOLLOW;
			r.corpse[i] = 0;
		}
	}
	return dead;
}

int sweep_arc(SimCore &c, float ox, float oz, float dx, float dy, float dz, float radius,
		float half, float feet, float strength, float pup_damage) {
	Rats &r = c.rats;
	int affected = 0;
	for (int i = r.count - 1; i >= 0; i--) {
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		if (!arc_contains(ox, oz, dx, dy, dz, radius, half, feet, r.pos_x[i], r.pos_z[i])) {
			continue;
		}
		if (r.is_pup[i] != 0) {
			damage_at(c, i, pup_damage);
		} else {
			const float ex = r.pos_x[i] - ox;
			const float ez = r.pos_z[i] - oz;
			const float dl = std::sqrt(ex * ex + ez * ez);
			const float nx = dl > 0.01f ? ex / dl : dx;
			const float nz = dl > 0.01f ? ez / dl : dz;
			const float spd = 2.0f * strength / KNOCK_TIME;
			r.knock_vx[i] = nx * spd;
			r.knock_vz[i] = nz * spd;
			r.knock_t[i] = KNOCK_TIME;
			r.air_len[i] = 0.0f;
		}
		affected++;
	}
	return affected;
}

bool hit_one_near(SimCore &c, float ax, float az, float radius, float damage) {
	Rats &r = c.rats;
	int best = -1;
	float best_d2 = radius * radius;
	for (int i = 0; i < r.count; i++) {
		if (r.state[i] >= FUNNEL_IN) {
			continue;
		}
		const float dx = r.pos_x[i] - ax;
		const float dz = r.pos_z[i] - az;
		const float d2 = dx * dx + dz * dz;
		if (d2 <= best_d2) {
			best_d2 = d2;
			best = i;
		}
	}
	if (best < 0) {
		return false;
	}
	damage_at(c, best, damage);
	return true;
}

} // namespace plaag
