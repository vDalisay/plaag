#include "colony_step.h"

#include <algorithm>
#include <cstring>

#include "combat.h"
#include "crowd.h"
#include "follow.h"
#include "houses_feeding.h"
#include "movement.h"
#include "render_pack.h"
#include "surge.h"

namespace plaag {

void rebuild_spatial_hash(SimCore &c) {
	SpatialHash &h = c.hash;
	std::fill(h.head.begin(), h.head.end(), -1);
	std::fill(h.cell_count.begin(), h.cell_count.end(), 0);
	const Rats &r = c.rats;
	for (int i = 0; i < r.count; i++) {
		if (r.state[i] >= FUNNEL_IN) {
			h.next[i] = -1;
			continue;
		}
		const int cc = clampi(floori((r.pos_x[i] - h.bx) / HASH_CELL), 0, h.cols - 1);
		const int rr = clampi(floori((r.pos_z[i] - h.bz) / HASH_CELL), 0, h.rows - 1);
		const int cell = rr * h.cols + cc;
		h.next[i] = h.head[cell];
		h.head[cell] = i;
		h.cell_count[cell]++;
	}
}

int zone_at(const SimCore &c, float px, float pz) {
	for (int k = 0; k < (int)c.zones.size(); k++) {
		const Zone &z = c.zones[k];
		const float dx = px - z.cx;
		const float dz = pz - z.cz;
		if (dx * dx + dz * dz > z.r * z.r) {
			continue;
		}
		if (!z.active) {
			continue;
		}
		if (z.lane_half > 0.0f) {
			const float lx = px - z.live_cx, lz = pz - z.live_cz;
			if (std::abs(lx * z.dir_x + lz * z.dir_z) <= z.live_r &&
					std::abs(lx * z.dir_z - lz * z.dir_x) <= z.lane_half) return k;
		} else if (z.arc_half <= 0.0f) {
			const float lx = px - z.live_cx;
			const float lz = pz - z.live_cz;
			if (lx * lx + lz * lz <= z.live_r * z.live_r) {
				return k;
			}
		} else if (arc_contains(z.live_cx, z.live_cz, z.dir_x, z.dir_y, z.dir_z, z.live_r, z.arc_half, z.feet, px, pz)) {
			return k;
		}
	}
	return -1;
}

// The people a Runner may dart at this frame: the living near the Lead Rat.
static void find_dart_marks(SimCore &c, float lpx, float lpz) {
	c.dart_marks.clear();
	bool any = false;
	for (int b = 1; b < BREEDS; b++) {
		any = any || (c.params.breed[b].dart > 0.0f && c.rats.breed_adults[b] > 0);
	}
	if (!any) {
		return;
	}
	const float leash2 = DART_LEASH * DART_LEASH;
	for (int k = 0; k < (int)c.folk_x.size() && (int)c.dart_marks.size() < DART_MARKS; k++) {
		const float dx = c.folk_x[k] - lpx;
		const float dz = c.folk_z[k] - lpz;
		if (dx * dx + dz * dz <= leash2) {
			c.dart_marks.push_back(k);
		}
	}
}

// The nearest dart mark within `reach` of (px, pz), or -1.
static int nearest_mark(const SimCore &c, float px, float pz, float reach) {
	int best = -1;
	float best_d2 = reach * reach;
	for (const int k : c.dart_marks) {
		const float dx = c.folk_x[k] - px;
		const float dz = c.folk_z[k] - pz;
		const float d2 = dx * dx + dz * dz;
		if (d2 < best_d2) {
			best_d2 = d2;
			best = k;
		}
	}
	return best;
}

// Sewer Kings: a Brute's meal grows it by one, up to king_most, keeping its
// wounds as they were. False for any other rat, a King grown full, or before
// the Evolution.
static bool king_grows(SimCore &c, int i) {
	Rats &r = c.rats;
	const Params &p = c.params;
	if (!p.king_feeds || r.breed[i] != BRUTE || r.grown[i] >= p.king_most) {
		return false;
	}
	const float before = c.full_health(i);
	r.grown[i]++;
	r.hp[i] += c.full_health(i) - before;
	c.king_meals++;
	c.events.grew.push_back(r.pos_x[i]);
	c.events.grew.push_back(r.pos_z[i]);
	c.events.grew.push_back((float)r.grown[i]);
	return true;
}

void prepare_colony(SimCore &c, float delta) {
	c.time += delta;
	for (int b = 0; b < BATCHES; b++) {
		c.visible[b] = 0;
	}
	Rats &r = c.rats;
	if (r.count == 0) {
		return;
	}
	// Refresh the flow field toward the Lead Rat at ~10 Hz.
	c.flow_left -= delta;
	if (c.flow_left <= 0.0f) {
		c.flow_left = 0.1f;
		c.nav.update_flow(c.lead.x, c.lead.z);
	}

	rebuild_spatial_hash(c);
	// The Follow's trail and plan, then what every rat feels from its neighbours.
	follow_begin(c, delta);
	crowd_pass(c, delta);
	king_push(c, delta);
}

// The street snapshot is ready now. Neither the plan nor the neighbour pass
// reads it. Keep the ordered rat loop and all its event writes together.
void finish_colony(SimCore &c, float delta) {
	Rats &r = c.rats;
	if (!r.count) return;
	const Params &p = c.params;
	const MoveFrame f = make_move_frame(c);
	// Each Breed's Adults run at their own pace (Pups keep the plain one).
	MoveFrame fb[BREEDS];
	for (int b = 0; b < BREEDS; b++) {
		fb[b] = f;
		fb[b].top_speed = f.top_speed * p.breed[b].speed;
		fb[b].surge_speed = f.surge_speed * p.breed[b].speed;
	}
	const float lpx = f.lpx;
	const float lpz = f.lpz;
	const bool has_zones = !c.zones.empty();

	// Surge: this frame's target positions.
	const bool surging = c.surging;
	const int tn = surging ? (int)c.surge_in_x.size() : 0;
	c.tg_x.resize(tn);
	c.tg_z.resize(tn);
	if ((int)c.tg_count.size() != tn) {
		c.tg_count.resize(tn, 0);
	}
	for (int k = 0; k < tn; k++) {
		c.tg_x[k] = c.surge_in_x[k];
		c.tg_z[k] = c.surge_in_z[k];
	}

	index_townsfolk(c);
	find_dart_marks(c, lpx, lpz);

	const float bite_r2 = p.bite_range * p.bite_range;
	const float bite_cd_base = p.bite_cooldown / c.lead.frenzy_mult;
	float crown_mult = 1.0f;
	if (p.swarm_bite_scale > 0.0f) {
		crown_mult = 1.0f + (float)(r.count + 1) * p.swarm_bite_scale;
	}
	c.bite_chunk = p.bite_chunk * crown_mult;
	c.bite_rate = p.bite_rate_bonus * crown_mult;
	c.active_feeders = 0;
	c.max_corpse_eaten = 0.0f;
	const int slice = c.slice;
	c.slice = (c.slice + 1) % SLICE_COUNT;
	const float step_dt = delta;
	const bool has_t = !c.folk_x.empty();
	const float feed_lead_r2 = p.feed_lead_radius * p.feed_lead_radius;
	const float t_now = c.time;

	// Adults sent to the pointed spot with nobody to swarm pool round it in rings.
	const bool to_point = surging && c.surge_at;
	int point_slot = 0;

	const int n = r.count;
	for (int i = 0; i < n; i++) {
		uint8_t st = r.state[i];
		const bool is_slice = (i % SLICE_COUNT) == slice;
		if (r.breed_cd[i] > 0.0f) {
			r.breed_cd[i] = std::fmax(0.0f, r.breed_cd[i] - step_dt);
		}
		if (r.bite_cd[i] > 0.0f) {
			r.bite_cd[i] = std::fmax(0.0f, r.bite_cd[i] - step_dt);
		}
		if (r.hurt_t[i] > 0.0f) {
			r.hurt_t[i] = std::fmax(0.0f, r.hurt_t[i] - step_dt);
		}
		if (r.lunge_t[i] != INF) {
			r.lunge_t[i] += step_dt;
			if (r.lunge_t[i] >= LUNGE_TIME) {
				r.lunge_t[i] = INF;
			}
		}
		if (r.is_pup[i] != 0) {
			r.maturity[i] -= step_dt;
			if (r.maturity[i] <= 0.0f) {
				// Mature: the Pup grows into an Adult's health pool (its Breed's),
				// keeping its wounds, and shows its Breed.
				r.is_pup[i] = 0;
				r.coat[i] = coat_of(c, i);
				r.hp[i] += std::fmax(0.0f, c.full_health(i) - p.pup_health);
				r.pup_count = std::max(0, r.pup_count - 1);
				r.adult_count++;
				r.breed_adults[r.breed[i]]++;
				r.spawn_pop[i] = -0.28f;
				c.events.matured_rats.push_back(r.id[i]);
				c.events.maturings.push_back(r.pos_x[i]);
				c.events.maturings.push_back(r.pos_z[i]);
				c.events.counts_changed = true;
				c.dirty_layout = true;
			}
		}

		// ---- Indoor / funnel / pour states
		if (st == INSIDE) {
			step_inside(c, i, step_dt, is_slice, bite_cd_base);
			continue;
		}
		if (st == FUNNEL_IN) {
			step_funnel_in(c, i, step_dt);
			continue;
		}
		if (st == POUR_OUT) {
			step_pour_out(c, i, step_dt);
			continue;
		}

		// ---- Outdoor rat
		const float px = r.pos_x[i];
		const float pz = r.pos_z[i];
		const MoveFrame &f = r.is_pup[i] != 0 ? fb[PLAIN] : fb[r.breed[i]];
		// A Runner's dart: it runs out, rests, then is ready again.
		const float dart_reach = r.is_pup[i] != 0 ? 0.0f : p.breed[r.breed[i]].dart;
		if (r.dart_t[i] > 0.0f) {
			r.dart_t[i] -= step_dt;
			if (r.dart_t[i] <= 0.0f) {
				r.dart_t[i] = -DART_REST;
			}
		} else if (r.dart_t[i] < 0.0f) {
			r.dart_t[i] = std::fmin(0.0f, r.dart_t[i] + step_dt);
		}

		if (r.knock_t[i] > 0.0f) {
			knock_slide(c, f, i, step_dt);
			if (r.air_len[i] > 0.0f) {
				pack_thrown(c, i, c.scale_of(i));
			} else {
				pack_plain(c, i, c.scale_of(i));
			}
			continue;
		}

		// A lying net catches later arrivals too. No target, state or lure to restore.
		if (!c.nets.empty()) {
			bool held = false;
			for (const auto &entry : c.nets) {
				const auto &net = entry.second;
				const float dx = px - net.x, dz = pz - net.z;
				if (dx * dx + dz * dz <= net.radius_squared) {
					held = true;
					break;
				}
			}
			if (held) {
				r.vel_x[i] = r.vel_z[i] = 0.0f;
				pack_plain(c, i, c.scale_of(i));
				continue;
			}
		}

		if (!c.lures.empty()) {
			const auto lure = c.lures.find(r.id[i]);
			if (lure != c.lures.end()) {
				float dx = lure->second.first - px, dz = lure->second.second - pz;
				const float pull = std::min(5.0f, f.top_speed / std::max(0.01f, std::hypot(dx, dz)));
				float vx, vz;
				move_rat(c, f, i, dx * pull, dz * pull, 0.18f, 1.5f, step_dt, vx, vz);
				pack_outdoor(c, i, vx, vz, step_dt, false);
				continue; // neither Bite nor Feed while following the lure
			}
		}
		float gx = px; // goal
		float gz = pz;
		bool eating = false; // standing on a corpse
		bool hunting = false; // on a Surge target
		bool darting = false; // a Runner off at a person ahead
		bool following = false; // in the Follow (its place comes from follow_aim)
		if (st == RAID_GO) {
			r.state_t[i] -= step_dt;
			const int hid = r.house[i];
			const HouseEntry *h = (hid >= 0 && hid < (int)c.houses.size() && c.houses[hid].valid) ? &c.houses[hid] : nullptr;
			if (h == nullptr || r.state_t[i] <= 0.0f) {
				// Gave up: back to the Follow (it stands still this one frame).
				r.raiding[i] = 0;
				r.house[i] = -1;
				r.state[i] = FOLLOW;
				c.dirty_layout = true;
			} else {
				gx = h->door_x;
				gz = h->door_z;
				if ((gx - px) * (gx - px) + (gz - pz) * (gz - pz) < 1.1f) {
					r.state[i] = FUNNEL_IN;
					r.goal_x[i] = h->door_x - h->normal_x * 0.45f;
					r.goal_z[i] = h->door_z - h->normal_z * 0.45f;
					r.state_t[i] = FUNNEL_TIME;
					continue;
				}
			}
		} else {
			int k_t = r.tgt[i];
			if (surging && r.is_pup[i] == 0 && is_slice && (k_t < 0 || k_t >= tn || c.tg_x[k_t] == INF)) {
				k_t = pick_target(c, px, pz);
				r.tgt[i] = k_t;
				if (k_t >= 0) {
					ring_offset(p, c.tg_count[k_t], r.swarm_x[i], r.swarm_z[i]);
					c.tg_count[k_t]++;
				}
			}
			const bool use_swarm = surging && r.is_pup[i] == 0 && k_t >= 0 && k_t < tn && c.tg_x[k_t] != INF;
			if ((use_swarm || (to_point && r.is_pup[i] == 0)) && st == FEED) {
				r.state[i] = FOLLOW;
				st = FOLLOW;
				r.corpse[i] = 0;
			}
			if (st == FEED) {
				const int ci = c.corpse_at(r.corpse[i]);
				if (ci < 0 || c.corpse_meals[ci] <= 0) {
					r.state[i] = FOLLOW;
					st = FOLLOW;
					r.corpse[i] = 0;
				} else {
					const float d_lead = (px - lpx) * (px - lpx) + (pz - lpz) * (pz - lpz);
					if (d_lead > feed_lead_r2 + 20.0f) {
						r.state[i] = FOLLOW;
						st = FOLLOW;
						r.corpse[i] = 0;
					} else {
						gx = r.goal_x[i];
						gz = r.goal_z[i];
						if ((gx - px) * (gx - px) + (gz - pz) * (gz - pz) < 0.25f) {
							eating = true;
							c.active_feeders++;
							const int mm = std::max(1, c.corpse_max_meals[ci]);
							const float eaten_f = clampf(1.0f - (float)c.corpse_meals[ci] / (float)mm, 0.0f, 1.0f);
							if (eaten_f > c.max_corpse_eaten) {
								c.max_corpse_eaten = eaten_f;
							}
							r.feed_left[i] -= step_dt;
							const float progress = clampf(1.0f - r.feed_left[i] / std::fmax(p.feed_time, 0.001f), 0.0f, 1.0f);
							c.corpse_feed_progress[ci] = std::fmax(c.corpse_feed_progress[ci], progress);
							if (r.feed_left[i] <= 0.0f) {
								r.state[i] = FOLLOW;
								if (take_meal(c, i, ci)) {
									if (r.is_pup[i] != 0) {
										r.maturity[i] -= p.pup_feed_bonus;
									} else if (king_grows(c, i)) {
										// A Sewer King's meal goes into the King: no litter.
										r.breed_cd[i] = p.breed_cooldown;
									} else {
										r.breed_cd[i] = p.breed_cooldown;
										const int litter = 1 + p.extra_pups_per_feed;
										for (int k = 0; k < litter; k++) {
											c.events.births.push_back(px);
											c.events.births.push_back(pz);
										}
									}
								}
								r.corpse[i] = 0;
							}
						}
					}
				}
			}
			if (st == FOLLOW && !use_swarm && dart_reach > 0.0f && is_slice && r.escaping[i] == 0) {
				if (r.dart_t[i] == 0.0f && r.bite_cd[i] <= 0.0f) {
					// Ready: off at the nearest person by the Lead Rat, if one is in reach.
					const int k = nearest_mark(c, px, pz, dart_reach);
					if (k >= 0) {
						r.dart_t[i] = DART_TIME;
						r.goal_x[i] = c.folk_x[k];
						r.goal_z[i] = c.folk_z[k];
						c.darts++;
					} else {
						r.dart_t[i] = -0.5f; // look again in a moment
					}
				} else if (r.dart_t[i] > 0.0f) {
					// Keep on whoever is nearest the mark (people run).
					const int k = nearest_mark(c, r.goal_x[i], r.goal_z[i], 2.5f);
					if (k >= 0) {
						r.goal_x[i] = c.folk_x[k];
						r.goal_z[i] = c.folk_z[k];
					} else {
						r.dart_t[i] = -DART_REST;
					}
				}
			}
			if (st == FOLLOW) {
				if (use_swarm) {
					gx = c.tg_x[k_t] + r.swarm_x[i];
					gz = c.tg_z[k_t] + r.swarm_z[i];
					hunting = true;
				} else if (to_point && r.is_pup[i] == 0) {
					float ox, oz;
					ring_offset(p, point_slot++, ox, oz);
					gx = c.surge_px + ox;
					gz = c.surge_pz + oz;
					hunting = true;
				} else if (r.dart_t[i] > 0.0f && dart_reach > 0.0f) {
					gx = r.goal_x[i];
					gz = r.goal_z[i];
					darting = true;
				} else {
					const bool king = p.king_feeds && r.breed[i] == BRUTE && r.grown[i] < p.king_most;
					const bool may_feed = r.is_pup[i] ? (p.pups_feed_alone || (p.pups_feed && p.colony_feed)) : ((p.colony_feed || king) && r.breed_cd[i] <= 0.0f);
					if (is_slice && may_feed) {
						const float dl2 = (px - lpx) * (px - lpx) + (pz - lpz) * (pz - lpz);
						if (dl2 < feed_lead_r2) {
							const int ci = find_corpse(c, px, pz, p.feed_seek_radius);
							if (ci >= 0) {
								r.corpse[i] = c.corpse_handle[ci];
								const float ang = r.phase[i] + t_now;
								r.goal_x[i] = c.corpse_x[ci] + std::sin(ang) * 0.35f;
								r.goal_z[i] = c.corpse_z[ci] + std::cos(ang) * 0.35f;
								r.feed_left[i] = p.feed_time;
								r.state[i] = FEED;
							}
						}
					}
					following = true;
				}
			}
		}

		// ---- Danger: rats on a slice check the zones and run straight out.
		if (has_zones) {
			if (is_slice) {
				const int zi = zone_at(c, px, pz);
				if (zi >= 0) {
					const Zone &z = c.zones[zi];
					float ox = px - z.cx;
					float oz = pz - z.cz;
					if (z.lane_half > 0.0f) {
						// Escape across the lane, never along the charge.
						const float sign = ox * z.dir_z < oz * z.dir_x ? -1.0f : 1.0f;
						ox = sign * z.dir_z;
						oz = -sign * z.dir_x;
					}
					float ol = std::sqrt(ox * ox + oz * oz);
					if (ol < 0.01f) {
						ox = std::sin(r.phase[i]);
						oz = std::cos(r.phase[i]);
						ol = 1.0f;
					}
					r.goal_x[i] = px + (ox / ol) * 2.2f;
					r.goal_z[i] = pz + (oz / ol) * 2.2f;
					r.escaping[i] = 1;
				} else {
					r.escaping[i] = 0;
				}
			}
		} else if (r.escaping[i] != 0) {
			r.escaping[i] = 0;
		}

		// ---- Desired velocity, then momentum, crowd and walls.
		float dvx = 0.0f;
		float dvz = 0.0f;
		float sep_w = 1.0f;
		float agility = 1.0f;
		// crowd_pass invalidates this slot on its turn, including every
		// four-way navigation check. Never hold a choice across a change
		// of intent. Contacts, acceleration and bites still run below.
		using Steering = SimCore::Steering;
		auto &plan = c.steering[i];
		const auto intent = r.escaping[i] || eating ? Steering::NONE :
				following ? Steering::TRAIL : hunting ? Steering::SURGE : Steering::NONE;
		if (intent != Steering::NONE && plan.mode == intent) {
			dvx = plan.vx;
			dvz = plan.vz;
			if (hunting) agility = 1.5f;
		} else if (r.escaping[i] == 1) {
			// Out of the danger zone, straight away.
			const float dx = r.goal_x[i] - px;
			const float dz = r.goal_z[i] - pz;
			const float dl = std::sqrt(dx * dx + dz * dz);
			if (dl > 0.05f) {
				const float esp = f.top_speed * (r.is_pup[i] != 0 ? 0.75f : 1.15f);
				dvx = dx / dl * esp;
				dvz = dz / dl * esp;
			}
			sep_w = 0.35f;
			agility = 1.6f;
		} else if (eating) {
			// Standing on the corpse.
		} else if (following) {
			const FollowAim aim = follow_aim(c, i);
			float dir_x, dir_z;
			const float d = way_to(c, f, i, aim.gx, aim.gz, is_slice, dir_x, dir_z);
			if (r.blocked[i] != 0 && is_slice) {
				r.via_d[i] = find_via(c, i);
			}
			const Trail &tr = c.trail;
			// Packed in (a funnel, a full pool): press on toward its place less,
			// so the crowd queues and spreads instead of packing. (Not a rat
			// finding its way round a wall: a queue there must keep moving.)
			const float crowd = clampf((c.crowding[i] - CROWD_EASY) / CROWD_FULL, 0.0f, 1.0f);
			if (r.blocked[i] != 0 && r.via_d[i] >= tr.tail_d()) {
				// Walled off from its place: back along the trail to a point it can
				// see, then along the trail (the stream splits round the block).
				const TrailSample v = tr.sample(r.via_d[i]);
				const float vx_ = v.x - px;
				const float vz_ = v.z - pz;
				const float vl = std::sqrt(vx_ * vx_ + vz_ * vz_);
				if (vl > 1e-3f) {
					const float sp = std::fmin(vl * p.follow.cohesion + 2.0f, f.top_speed * 1.1f);
					dvx = vx_ / vl * sp;
					dvz = vz_ / vl * sp;
				}
			} else if (r.blocked[i] != 0) {
				// Round the wall by the flow field, at a run.
				dvx = dir_x * f.top_speed * 1.1f;
				dvz = dir_z * f.top_speed * 1.1f;
			} else {
				const float pull = std::fmin(d * p.follow.cohesion, f.top_speed * 1.2f) * (1.0f - crowd);
				dvx = aim.fx + dir_x * pull;
				dvz = aim.fz + dir_z * pull;
			}
			if (aim.pooled) {
				// A pool never presses in: a packed pool rat drops whatever part of
				// its run heads in toward the Lead Rat (it may still spread out).
				const float ox = px - lpx;
				const float oz = pz - lpz;
				const float ol = std::sqrt(ox * ox + oz * oz);
				if (crowd > 0.0f && ol > 1e-3f) {
					const float vin = (dvx * ox + dvz * oz) / ol;
					if (vin < 0.0f) {
						dvx -= ox / ol * vin * 0.9f * crowd;
						dvz -= oz / ol * vin * 0.9f * crowd;
					}
				}
			}
			const float cap = f.top_speed * 1.25f;
			const float dl = std::sqrt(dvx * dvx + dvz * dvz);
			if (dl > cap) {
				dvx *= cap / dl;
				dvz *= cap / dl;
			}
			// Take on the neighbours' run a little.
			const float al = clampf(p.follow.alignment, 0.0f, 1.0f) * 0.5f;
			dvx += (c.nb_vx[i] - dvx) * al;
			dvz += (c.nb_vz[i] - dvz) * al;
		} else {
			// A Surge target, a corpse or a Raid door.
			float dir_x, dir_z;
			float d;
			const bool direct = st == RAID_GO || darting || (hunting && (px - lpx) * (px - lpx) + (pz - lpz) * (pz - lpz) <= f.surge_r2);
			if (direct) {
				const float dx = gx - px;
				const float dz = gz - pz;
				d = std::sqrt(dx * dx + dz * dz);
				dir_x = d > 1e-4f ? dx / d : 0.0f;
				dir_z = d > 1e-4f ? dz / d : 0.0f;
			} else {
				d = way_to(c, f, i, gx, gz, is_slice, dir_x, dir_z);
			}
			if (d * d > 0.0025f) {
				const float sp = std::fmin(d * 3.4f, hunting || darting ? f.surge_speed : f.top_speed * (d > 4.5f ? 1.15f : 1.0f));
				dvx = dir_x * sp;
				dvz = dir_z * sp;
			}
			if (hunting || darting) {
				agility = 1.5f;
			}
			if (darting) {
				sep_w = 0.5f; // it slips through the crowd
			}
		}
		float vx = 0.0f;
		float vz = 0.0f;
		plan.mode = intent;
		plan.vx = dvx;
		plan.vz = dvz;
		move_rat(c, f, i, dvx, dvz, sep_w, agility, step_dt, vx, vz);

		if (r.is_pup[i] == 0 && r.bite_cd[i] <= 0.0f && is_slice && has_t) {
			try_bite_street(c, i, r.pos_x[i], r.pos_z[i], bite_r2, bite_cd_base);
			if (r.bite_cd[i] > 0.0f && r.dart_t[i] > 0.0f) {
				r.dart_t[i] = -DART_REST; // bitten: back to the stream
			}
		}

		pack_outdoor(c, i, vx, vz, step_dt, eating && !r.escaping[i]);
	}
}

} // namespace plaag
