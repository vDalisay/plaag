// Rat storage and ids: SoA arrays, growth, and O(1) swap-remove.
#include "sim_core.h"

#include <algorithm>

namespace plaag {

void Rats::grow(int new_cap) {
	cap = new_cap;
	pos_x.resize(cap);
	pos_z.resize(cap);
	vel_x.resize(cap);
	vel_z.resize(cap);
	yaw.resize(cap);
	rank.resize(cap);
	pool_rank.resize(cap);
	lane.resize(cap);
	blocked.resize(cap);
	via_d.resize(cap);
	swarm_x.resize(cap);
	swarm_z.resize(cap);
	tgt.resize(cap);
	goal_x.resize(cap);
	goal_z.resize(cap);
	bite_cd.resize(cap);
	maturity.resize(cap);
	breed_cd.resize(cap);
	feed_left.resize(cap);
	state_t.resize(cap);
	knock_t.resize(cap);
	knock_vx.resize(cap);
	knock_vz.resize(cap);
	air_t.resize(cap);
	air_len.resize(cap);
	air_h.resize(cap);
	lunge_t.resize(cap);
	spawn_pop.resize(cap);
	phase.resize(cap);
	coat.resize(cap);
	hp.resize(cap);
	hurt_t.resize(cap);
	is_pup.resize(cap);
	breed.resize(cap);
	grown.resize(cap);
	dart_t.resize(cap);
	state.resize(cap);
	raiding.resize(cap);
	escaping.resize(cap);
	house.resize(cap);
	corpse.resize(cap);
	id.resize(cap);
}

int Rats::push() {
	const int i = count++;
	const int32_t rid = next_id++;
	if ((int32_t)index_of_id.size() <= rid) {
		index_of_id.resize(std::max<size_t>((size_t)rid + 1, index_of_id.size() * 2), -1);
	}
	index_of_id[rid] = i;
	id[i] = rid;
	return i;
}

void Rats::remove(int i) {
	index_of_id[id[i]] = -1;
	count--;
	if (i < count) {
		copy(count, i);
		index_of_id[id[i]] = i;
	}
	corpse[count] = 0;
}

void Rats::copy(int from, int to) {
	pos_x[to] = pos_x[from];
	pos_z[to] = pos_z[from];
	vel_x[to] = vel_x[from];
	vel_z[to] = vel_z[from];
	yaw[to] = yaw[from];
	rank[to] = rank[from];
	pool_rank[to] = pool_rank[from];
	lane[to] = lane[from];
	blocked[to] = blocked[from];
	via_d[to] = via_d[from];
	swarm_x[to] = swarm_x[from];
	swarm_z[to] = swarm_z[from];
	tgt[to] = tgt[from];
	goal_x[to] = goal_x[from];
	goal_z[to] = goal_z[from];
	bite_cd[to] = bite_cd[from];
	maturity[to] = maturity[from];
	breed_cd[to] = breed_cd[from];
	feed_left[to] = feed_left[from];
	state_t[to] = state_t[from];
	knock_t[to] = knock_t[from];
	knock_vx[to] = knock_vx[from];
	knock_vz[to] = knock_vz[from];
	air_t[to] = air_t[from];
	air_len[to] = air_len[from];
	air_h[to] = air_h[from];
	lunge_t[to] = lunge_t[from];
	spawn_pop[to] = spawn_pop[from];
	phase[to] = phase[from];
	coat[to] = coat[from];
	hp[to] = hp[from];
	hurt_t[to] = hurt_t[from];
	is_pup[to] = is_pup[from];
	breed[to] = breed[from];
	grown[to] = grown[from];
	dart_t[to] = dart_t[from];
	state[to] = state[from];
	raiding[to] = raiding[from];
	escaping[to] = escaping[from];
	house[to] = house[from];
	corpse[to] = corpse[from];
	id[to] = id[from];
}

void SpatialHash::build_storage(float x, float z, float w, float h) {
	bx = x;
	bz = z;
	cols = std::max(8, (int)std::ceil(w / HASH_CELL));
	rows = std::max(8, (int)std::ceil(h / HASH_CELL));
	head.assign((size_t)cols * rows, -1);
	cell_count.assign((size_t)cols * rows, 0);
}

void Events::clear() {
	bite_folk.clear();
	bite_rats.clear();
	bite_breed.clear();
	bite_grown.clear();
	bite_at.clear();
	bite_dir.clear();
	house_bites.clear();
	house_bite_rats.clear();
	meals.clear();
	births.clear();
	matured_rats.clear();
	maturings.clear();
	dead_rats.clear();
	deaths.clear();
	death_was_pup.clear();
	death_breed.clear();
	grew.clear();
	counts_changed = false;
}

SimCore::SimCore() {
	rng.seed(97);
	grow(INITIAL_CAP);
	hash.build_storage(nav.bx, nav.bz, nav.bw, nav.bh);
	folk_head.assign(hash.head.size(), -1);
}

void SimCore::grow(int new_cap) {
	new_cap = std::min(std::max(new_cap, rats.cap * 2), MAX_RATS);
	if (new_cap <= rats.cap) {
		return;
	}
	const int old_cap = rats.cap;
	rats.grow(new_cap);
	hash.next.resize(new_cap);
	sep_x.resize(new_cap);
	crowding.resize(new_cap);
	sep_z.resize(new_cap);
	nb_vx.resize(new_cap);
	nb_vz.resize(new_cap);
	for (std::vector<float> &b : buf) {
		b.resize((size_t)new_cap * STRIDE, 0.0f);
		// Colour alpha is always 1: set once here, never per frame.
		for (int k = old_cap; k < new_cap; k++) {
			b[(size_t)k * STRIDE + 15] = 1.0f;
		}
	}
}

uint8_t SimCore::roll_breed() {
	if (params.breed_cumulative[PLAIN] >= 1.0f) {
		return PLAIN; // no Breed taken: no roll, so the stream of draws is as before
	}
	const float u = rng.randf();
	for (int b = 0; b < BREEDS - 1; b++) {
		if (u < params.breed_cumulative[b]) {
			return (uint8_t)b;
		}
	}
	return (uint8_t)(BREEDS - 1);
}

int SimCore::house_slot(int64_t handle, bool add) {
	for (int k = 0; k < (int)houses.size(); k++) {
		if (houses[k].handle == handle) {
			return k;
		}
	}
	if (!add) {
		return -1;
	}
	HouseEntry e;
	e.handle = handle;
	houses.push_back(e);
	return (int)houses.size() - 1;
}

} // namespace plaag
