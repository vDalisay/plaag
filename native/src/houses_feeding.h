// Feeding on corpses, and the house states: Hide (the whole Colony slips in
// with the Lead Rat) and Raid (a few Adults go in on their own), with the
// funnel in through the door and the pour back out.
#pragma once

#include <vector>

#include "sim_core.h"

namespace plaag {

// ---- Hide & Raid (called by the Colony)
void hide_all_in(SimCore &c, int64_t house, float door_x, float door_z, float nx, float nz);
void pour_all_out(SimCore &c, int64_t house, float door_x, float door_z, float nx, float nz);
int raid_available_count(const SimCore &c);
int start_raid(SimCore &c, int64_t house, float door_x, float door_z, float nx, float nz, int max_n, float duration);
// Houses with at least one raider (each once), and the raiders inside right now.
std::vector<int64_t> raid_house_handles(const SimCore &c);
int raiders_inside(const SimCore &c);

// ---- per-frame house states (step_colony); each packs the rat if it is visible
void step_inside(SimCore &c, int i, float step_dt, bool is_slice, float cd_base);
void step_funnel_in(SimCore &c, int i, float step_dt);
void step_pour_out(SimCore &c, int i, float step_dt);

// ---- Feeding
// The nearest corpse with a meal left within `radius` of (px, pz), or -1.
int find_corpse(const SimCore &c, float px, float pz, float radius);
// Rat `i`, done Feeding, takes a meal from corpse slot `ci` (queued for the
// Colony to apply to the corpse). False when nothing was left.
bool take_meal(SimCore &c, int i, int ci);

} // namespace plaag
