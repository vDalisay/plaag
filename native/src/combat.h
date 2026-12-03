// Combat: Adults Biting townsfolk in the street, and everything that strikes
// rats (Exterminator weapons, the Cat, traps, fire) through O(1) / O(n)
// queries. Deaths are queued as events for the Colony to apply.
#pragma once

#include <utility>

#include "sim_core.h"

namespace plaag {

struct CrowdResult {
	int count = 0;
	float centre_x = 0.0f;
	float centre_z = 0.0f;
	float nearest_x = INF;
	float nearest_z = INF;
	float nearest_d2 = INF;
};

// DangerZone.arc_contains: within `radius`, and within `half` rad of `dir` or
// within `feet` of the origin.
bool arc_contains(float ox, float oz, float dir_x, float dir_y, float dir_z,
		float radius, float half, float feet, float px, float pz);

// Removes rat `i` (swap-remove) and queues its death event.
void kill_at(SimCore &c, int i);
// Deals `damage` to rat `i`: kills it at 0 health, else flashes it red. True if it died.
bool damage_at(SimCore &c, int i, float damage);

// Indexes the living townsfolk by hash cell so a Bite only checks those in reach.
void index_townsfolk(SimCore &c);
// Rat `i` at (px, pz) Bites the nearest townsperson in reach, if any.
void try_bite_street(SimCore &c, int i, float px, float pz, float r2, float cd_base);

CrowdResult query_crowd(const SimCore &c, float cx, float cz, float radius);
int hit_circle(SimCore &c, float cx, float cz, float radius, bool pups_only, float damage);
int hit_circles(SimCore &c, const std::vector<std::pair<float, float>> &centres, float radius, float damage);
int hit_arc(SimCore &c, float ox, float oz, float dx, float dy, float dz, float radius,
		float half, float feet, bool pups_only, float damage);
int knockback_circle(SimCore &c, float fx, float fz, float radius, float strength, bool kill_pups, float pup_damage);
// Only within half of (dx, dz) when half > 0.
std::vector<std::pair<float, float>> blast(SimCore &c, float ax, float az, float core, int most, float ring, float strength,
		float dx, float dz, float half);
int sweep_arc(SimCore &c, float ox, float oz, float dx, float dy, float dz, float radius,
		float half, float feet, float strength, float pup_damage);
bool hit_one_near(SimCore &c, float ax, float az, float radius, float damage);

} // namespace plaag
