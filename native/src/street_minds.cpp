// The Crowd takes turns on the main thread. Draw from the actual Crowd dice
// here, interleaved with script hooks. Don't pre-roll even the compass samples:
// a wall suppresses that direction's roll.
#include "street_walk.h"

#include <algorithm>
#include <cmath>

using namespace godot;

namespace {
const Vector3 UP(0, 1, 0), RIGHT(1, 0, 0);
double angle(Vector3 v) { return std::atan2(double(v.x), double(v.z)); }
double slowed(StreetWalker *p) { return 1.0 - 0.3 * p->sick() * 0.01; }
Object *band_of(StreetWalker *p) {
	static const StringName band("band");
	return p->get(band);
}
uint64_t block_id(int x, int z) {
	return uint64_t(uint32_t(x)) << 32 | uint32_t(z);
}
} // namespace

void StreetWalk::set_paths(const PackedInt32Array &distances, Vector2i at, int side) {
	ERR_FAIL_COND(side < 3 || int64_t(side) * side != distances.size());
	steps = distances;
	corner = at;
	width = side;
}

int StreetWalk::steps_at(Vector3 pos) const {
	const int x = int(std::floor(pos.x)) - corner.x, z = int(std::floor(pos.z)) - corner.y;
	return x < 0 || z < 0 || x >= width || z >= width ? -1 : steps.ptr()[z * width + x];
}

Vector3 StreetWalk::toward(Vector3 pos) const {
	const int x = int(std::floor(pos.x)) - corner.x, z = int(std::floor(pos.z)) - corner.y;
	if (x < 1 || z < 1 || x >= width - 1 || z >= width - 1) return {};
	const int32_t *here = steps.ptr() + z * width + x;
	int best = *here < 0 ? 1 << 20 : *here;
	Vector2i dir;
	// Tie order is part of the route. No diagonal through a house corner.
	static const Vector2i near_cells[] = {{1,0}, {-1,0}, {0,1}, {0,-1}, {1,1}, {1,-1}, {-1,1}, {-1,-1}};
	for (auto n : near_cells) {
		const int d = here[n.y * width + n.x];
		if (d < 0 || d >= best) continue;
		if (n.x && n.y && (here[n.x] < 0 || here[n.y * width] < 0)) continue;
		best = d;
		dir = n;
	}
	if (dir == Vector2i()) return {};
	return Vector3(corner.x + x + dir.x + 0.5 - pos.x, 0, corner.y + z + dir.y + 0.5 - pos.z).normalized();
}

Vector3 StreetWalk::approach(StreetWalker *p, Vector3 goal, double gap, double speed) const {
	ERR_FAIL_NULL_V(p, Vector3());
	const Vector3 at = p->get_position();
	if (p->field_left <= 0 && gap > 3 && wall_ahead(at, (goal - at).normalized(), gap)) p->field_left = 0.7;
	if (p->field_left > 0 && p->detour_left <= 0) {
		const Vector3 along = toward(at);
		if (along != Vector3()) return along * speed;
	}
	return steer(p, goal, speed);
}

void StreetWalk::unwall(StreetWalker *p) const {
	const Vector3 pos = p->get_position();
	const Vector2 end = bounds.get_end();
	const auto clip_x = [&](double x) { return std::clamp(x, origin.x + 0.35, end.x - 0.35); };
	const auto clip_z = [&](double z) { return std::clamp(z, origin.y + 0.35, end.y - 0.35); };
	double x = clip_x(pos.x), z = clip_z(pos.z);
	for (int k = 0; k < 2 && !wall_x.is_empty(); ++k) {
		int i = std::clamp(int(std::floor((x - origin.x) / wall_cell)), 0, size.x - 1)
				+ size.x * std::clamp(int(std::floor((z - origin.y) / wall_cell)), 0, size.y - 1);
		if (!walls.ptr()[i]) break;
		const double dx = wall_x.ptr()[i], dz = wall_z.ptr()[i];
		if (dx * dx + dz * dz <= 0.0001) break;
		x += dx;
		z += dz;
	}
	p->set_position(Vector3(clip_x(x), pos.y, clip_z(z)));
}

void StreetWalk::stuck(StreetWalker *p, const Beat &b, double gap) {
	p->still = 0;
	++p->tries;
	b.minds->set("unstuck", int64_t(b.minds->get("unstuck")) + 1);
	const Vector3 at = p->get_position();
	if (p->tries > 3 && !bool(b.crowd->call("in_sight", at, 2.0))) {
		b.minds->set("helped_off", int64_t(b.minds->get("helped_off")) + 1);
		b.crowd->call("leave", p);
		return;
	}
	double best = -INFINITY;
	const double turn = b.dice->randf() * Math_TAU;
	for (int k = 0; k < 8; ++k) {
		const Vector3 dir = RIGHT.rotated(UP, turn + k * Math_TAU / 8.0);
		if (!open(at, dir, 1.4)) continue;
		double score = dir.dot(p->velocity.normalized()) * 0.6;
		if (!blocked(at.x + dir.x * 2.6, at.z + dir.z * 2.6)) score += 1.0;
		if (p->tries > 1) score -= 0.2 * std::abs(steps_at(at + dir * 2.0) - gap);
		if (score > best) {
			best = score;
			p->detour = dir;
		}
	}
	if (best == -INFINITY) {
		p->set_position(b.crowd->call("free_spot", at));
		p->detour = Vector3();
	}
	p->detour_left = 0.9;
	p->side = -p->side;
	p->velocity = p->detour * std::max(2.0, double(p->velocity.length()));
}

void StreetWalk::prepare_room(const Array &bosses, double delta) {
	bosses_near.clear();
	const double reach = std::max(5.2, 3.1 + 9.0 * delta * bosses.size());
	for (int i = 0; i < bosses.size(); ++i) {
		auto *boss = Object::cast_to<Node3D>(bosses[i].get_validated_object());
		if (!boss || bool(boss->get("is_beaten"))) continue;
		const Vector3 at = boss->get_position();
		for (int z = std::floor((at.z - reach) / 8); z <= std::floor((at.z + reach) / 8); ++z) {
			for (int x = std::floor((at.x - reach) / 8); x <= std::floor((at.x + reach) / 8); ++x) {
				bosses_near[block_id(x, z)].push_back(at);
			}
		}
	}
}

void StreetWalk::room(StreetWalker *p, double delta, bool move) const {
	if (p->state == STEP || p->state == ESCORT || p->state == REEL) return;
	if (!move && (p->state == STRIKE || p->state == SWING || p->state == JAB)) return;
	Vector3 pos = p->get_position();
	auto it = bosses_near.find(block_id(std::floor(pos.x / 8), std::floor(pos.z / 8)));
	if (it == bosses_near.end()) return;
	for (Vector3 at : it->second) {
		Vector3 off = pos - at;
		off.y = 0;
		const double d = off.length();
		if (!move) {
			if (d < 5.2) p->velocity += off / std::max(d, 0.2) * (5.2 - d) * 1.6;
		} else if (d <= 3.1) {
			const auto out = d > 0.1 ? off / d : RIGHT.rotated(UP, p->order * 2.4);
			for (double turn : {0.0, 0.9, -0.9, 1.6, -1.6}) {
				const Vector3 step = out.rotated(UP, turn) * std::min(9.0 * delta, 3.1 - d + 0.05);
				if (!blocked(double(pos.x) + step.x, double(pos.z) + step.z)) {
					pos += step;
					p->set_position(pos);
					break;
				}
			}
		}
	}
}

// Use the sampled house order, but check existence, destruction and bars live.
bool StreetWalk::seek(StreetWalker *p, Object *doors, const Vector3 &danger) {
	if (p->fights() || p->sick() > 55 || Math::fposmod(p->seed_value * 7.3, 1.0) > (p->may_fight ? 0.55 : 0.72)) return false;
	const int heading = doors->get("_heading_in");
	if (heading >= 14 || Array(doors->get("inside")).size() >= 60) return false;
	const Array houses = doors->get("_houses");
	Object *best = nullptr;
	double score = p->may_fight ? 11.0 : 14.0;
	const Vector3 pos = p->get_position();
	for (int i = 0; i < houses.size(); ++i) {
		Object *house = houses[i].get_validated_object();
		if (!house) continue;
		const Vector3 at = house->get("door_position");
		const double far = at.distance_to(pos);
		if (far >= score || at.distance_to(danger) < far * 0.9 + 1.5) continue;
		if ((at - pos).dot(danger - pos) > 0.35 * far * danger.distance_to(pos)) continue;
		if (bool(house->get("fallen")) || bool(house->call("is_barred"))) continue;
		score = far;
		best = house;
	}
	if (!best) return false;
	doors->set("_heading_in", heading + 1);
	p->state = SHELTER;
	p->set("door", best);
	p->wait = 4.5;
	return true;
}

void StreetWalk::shelter(StreetWalker *p, Object *doors, double slow) {
	Object *house = p->get("door").get_validated_object();
	if (!house || bool(house->get("fallen")) || p->wait <= 0) {
		doors->call("_give_up", p);
		return;
	}
	const Vector3 at = house->get("door_position"), pos = p->get_position();
	const double far = Vector2(at.x - pos.x, at.z - pos.z).length();
	if (bool(house->call("is_barred"))) {
		if (far < 1.4) {
			house->call("rattle_door");
			p->velocity = Vector3();
			p->wait = 0;
		} else doors->call("_give_up", p);
	} else if (far < 1.1) {
		doors->call("enter", p);
	} else {
		p->velocity = steer(p, at, (p->may_fight ? 3.9 : 4.4) * slow);
	}
}

void StreetWalk::startle(StreetWalker *p, const Beat &b, bool warn) {
	if (p->state == ALARM || p->state == PANIC || p->state == SHELTER || p->state == STEP || p->state == ARM || p->fights()) return;
	p->state = ALARM;
	p->wait = p->may_fight ? b.dice->randf_range(0.12, 0.3) : b.dice->randf_range(0.08, 0.18);
	if (!warn || alarms >= 3) return;
	++alarms;
	p->warned = 0.7;
	const Vector3 pos = p->get_position();
	for (int i = 0; i < b.people.size(); ++i) {
		auto *other = dynamic_cast<StreetWalker *>(static_cast<Object *>(b.people[i]));
		if (!other || other->state != MILL || other == p) continue;
		const double d = other->get_position().distance_to(pos);
		if (d < 6.5) {
			startle(other, b, false);
			other->wait = 0.15 + d * 0.11 + b.dice->randf() * 0.1;
		}
	}
}

void StreetWalk::mill(StreetWalker *p, const Beat &b, double gap) {
	if (b.fields && bool(b.minds->call("_field_mill", p, gap))) return;
	if (gap < (p->may_fight ? 8.5 : 12.0) || p->sick() > (p->may_fight ? 20.0 : 0.0)) {
		startle(p, b, true);
		return;
	}
	if (!p->may_fight) {
		p->flee_wait -= b.interval;
		p->wait = 0;
	}
	double &left = p->may_fight ? p->wait : p->flee_wait;
	if (left <= 0) {
		left = b.dice->randf_range(1.2, 3.8);
		const double x = b.dice->randf_range(-2.2, 2.2);
		const double z = b.dice->randf_range(-1.6, 1.6);
		p->velocity = b.dice->randf() < 0.6 ? steer(p, p->spot + Vector3(x, 0, z), 0.9) : Vector3();
	} else if (left < 0.9) p->velocity = Vector3();
}

void StreetWalk::flee(StreetWalker *p, Node3D *lead, Object *colony, const Ref<RandomNumberGenerator> &dice, Vector3 threat) {
	ERR_FAIL_COND(!p || !lead || !colony || dice.is_null());
	p->state = PANIC;
	const double hold_time = dice->randf_range(0.45, 0.85);
	if (p->may_fight) p->wait = hold_time;
	else {
		p->flee_wait = hold_time;
		p->wait = 0;
	}
	const Vector3 pos = p->get_position(), rat = lead->get_position();
	const Dictionary rats = colony->call("query_crowd", pos, 6.0);
	if (int(rats["count"]) > 0) threat = threat.lerp(rats["centre"], 0.55);
	const Vector3 heading = colony->get("heading"), off = pos - rat, lane = heading.cross(UP);
	const double dot = off.dot(lane);
	const double lateral = dot == 0 ? p->side : (dot > 0 ? 1 : -1);
	const double in_path = Math::smoothstep(-0.2, 0.6, double(off.normalized().dot(heading)));
	const int here = steps_at(pos);
	double best = -INFINITY;
	Vector3 way = -(rat - pos).normalized();
	const double turn = dice->randf() * 0.6;
	const double distance = pos.distance_to(threat);
	for (int k = 0; k < 10; ++k) {
		const auto dir = RIGHT.rotated(UP, turn + k * Math_TAU / 10.0);
		if (blocked(pos.x + dir.x * 0.9, pos.z + dir.z * 0.9)) continue;
		const auto there = pos + dir * 2.6;
		double score = there.distance_to(threat) - distance;
		score += in_path * lateral * dir.dot(lane) * 1.6;
		if (blocked(there.x, there.z)) score -= 2.2;
		const int next = steps_at(there);
		if (next >= 0 && here >= 0) score += 0.45 * std::clamp(next - here, -3, 3);
		score += dice->randf() * 0.5;
		if (score > best) {
			best = score;
			way = dir;
		}
	}
	p->velocity = way.rotated(UP, dice->randf_range(-0.2, 0.2)) * (p->may_fight ? 3.5 : 4.05) * slowed(p);
}

void StreetWalk::scare(StreetWalker *p, Object *minds) {
	ERR_FAIL_COND(!p || !minds);
	p->state = PANIC;
	minds->call("_drop", p);
	const Vector3 threat = minds->get("threat");
	if (!seek(p, minds->get("doors"), threat)) {
		Object *crowd = minds->get("crowd");
		flee(p, Object::cast_to<Node3D>(minds->get("_lead")), minds->get("_colony"), crowd->get("dice"), threat);
	}
}

void StreetWalk::march(StreetWalker *p, const Beat &b, double gap, double slow) {
	const auto infected = [&]() {
		if (p->core) return p->core->value > 0.0 && !p->core->_dead;
		return p->meter && bool(p->meter->call("is_infected"));
	};
	if (!p->may_fight && b.hostile.has(p->kind) && (gap < 12.0 || infected())) {
		startle(p, b, true);
		return;
	}
	StreetBand *sb = p->band_ref.ptr();
	Object *band = sb ? nullptr : band_of(p);
	const bool is_roused = sb ? sb->roused : bool(band->get("roused"));
	if (p->may_fight && is_roused) {
		p->state = CHARGE;
		p->wait = 0;
		return;
	}
	const Vector3 ahead = sb ? sb->heading : Vector3(band->get("heading"));
	const Vector3 across(-ahead.z, 0, ahead.x);
	const Vector3 anchor = sb ? sb->anchor : Vector3(band->get("anchor"));
	const double spd = sb ? sb->speed : double(band->get("speed"));
	const Vector3 line = anchor - ahead * p->slot.y * 1.25;
	Vector3 goal = line + across * p->slot.x * 1.15;
	if (blocked(goal.x, goal.z)) goal = line + across * p->slot.x * 0.4;
	p->velocity = steer(p, goal, spd * 1.45 * slow);
	if (b.pits && p->kind == flagellants) b.minds->call("_lash", p, goal, ahead, slow);
	if (p->kind == "pilgrims") {
		if (b.fields ? (gap < 12 || infected()) : (infected() && gap < 7)) startle(p, b, true);
	} else if (p->kind == "fishwives" && (gap < 12 || infected())) startle(p, b, true);
}

bool StreetWalk::clear_of_fire_fast(StreetWalker *p, double pace, const PackedVector3Array &incoming, Object *colony, bool has_persistent) const {
	ERR_FAIL_COND_V(!p || !colony, false);
	const Vector3 pos = p->get_position();
	const int n = incoming.size();
	const Vector3 *in_ptr = incoming.ptr();
	for (int i = 0; i < n; ++i) {
		const Vector3 center = in_ptr[i];
		if (center.distance_squared_to(pos) > 2.9) continue;
		Vector3 out = pos - center;
		out.y = 0;
		out = out.length_squared() > 0.01 ? out.normalized() : RIGHT.rotated(UP, p->order);
		p->velocity = steer(p, pos + out * 2.0, pace * 1.15);
		return true;
	}
	if (!has_persistent) return false;
	const int i = colony->call("persistent_zone_at", pos + p->velocity * 0.4);
	if (i < 0) return false;
	Vector3 out = pos - Vector3(colony->call("zone_center", i));
	out.y = 0;
	out.normalize();
	p->velocity = steer(p, pos + (out + out.cross(UP) * p->side * 0.9) * 2.0, pace);
	return true;
}

bool StreetWalk::clear_of_fire(StreetWalker *p, double pace, const PackedVector3Array &incoming, Object *colony) const {
	ERR_FAIL_COND_V(!p || !colony, false);
	static const StringName persistent("_has_persistent_zone");
	return clear_of_fire_fast(p, pace, incoming, colony, bool(colony->get(persistent)));
}

// The Watch holds two ranks until the Lead Rat is exposed or time runs out.
void StreetWalk::hold(StreetWalker *p, const Beat &b, Vector3 to, double gap, double pace, bool watch) {
	const Vector3 lead = b.lead->get_position();
	if (gap > 16.0) {
		p->velocity = approach(p, lead, gap, pace);
		return;
	}
	StreetBand *sb = p->band_ref.ptr();
	Object *band = sb ? nullptr : band_of(p);
	const double held = sb ? sb->held : double(band->get("held"));
	const bool closing = b.exposed_for > 0.3 || held > (watch ? 10.0 : 8.0);
	Vector3 goal;
	if (closing) {
		const double a = p->order * 2.399963;
		goal = lead + Vector3(std::cos(a), 0, std::sin(a)) * (1.5 + (p->order % 3) * 0.75);
	} else {
		const Vector3 out = sb ? sb->front : Vector3(band->get("front"));
		const double far = Math::lerp(8.5, 4.6, Math::smoothstep(1.0, 5.0, held));
		if (p->task == FLANK) {
			const double side = p->slot.x + 0.01;
			goal = lead + out.rotated(UP, (side > 0 ? 1 : side < 0 ? -1 : 0) * 1.75)
					* (far * 0.8 + std::fmod(double(p->slot.y), 3.0) * 0.8);
		} else {
			const int rank = int(p->slot.y) % 2;
			const double row = p->slot.y / 2.0;
			const double cols = sb ? double(sb->columns) : double(band->get("columns"));
			const double file = p->slot.x + std::floor(row) * (cols - 2.0) * (int(row) % 2 ? 1 : -1);
			goal = lead + out * (far + rank * 1.1) + Vector3(-out.z, 0, out.x) * file * 0.95;
		}
	}
	Vector3 offset = goal - p->get_position();
	offset.y = 0;
	if (offset.length() < 0.5 && !closing) {
		p->velocity = Vector3();
		p->yaw = Math::lerp_angle(p->yaw, angle(to), 0.4);
	} else p->velocity = approach(p, goal, offset.length(), pace);
	if (gap < (watch ? 4.6 : 3.4) && p->cooldown <= 0) b.crowd->call("begin_strike", p);
}

void StreetWalk::charge(StreetWalker *p, const Beat &b, Vector3 to, double gap, double slow) {
	if (!p->may_fight) {
		scare(p, b.minds);
		return;
	}
	StreetBand *sb = p->band_ref.ptr();
	Object *band = sb ? nullptr : band_of(p);
	static const StringName speed("speed"), cry("hue_and_cry"), blows("blows");
	double base = sb ? sb->speed : (band ? double(band->get(speed)) : 2.75);
	if (sb ? sb->hue_and_cry : (band && bool(band->get(cry)))) base *= 1.08;
	const double pace = (base + 0.14 * b.late) * slow;
	if (clear_of_fire_fast(p, pace, b.incoming, b.colony, b.has_persistent_zone)) return;
	int area = b.special ? int(b.minds->call("_area_charge", p, to, gap, pace)) : 0;
	if (area == 1) return;
	const bool watch = area == 2;
	const bool swing = p->cooldown <= 0.0 && gap > 1.2 && (sb ? sb->blows >= 1.0 : (band && double(band->get(blows)) >= 1.0));
	const Vector3 pos = p->get_position();
	Vector3 nearest(INFINITY, INFINITY, INFINITY);
	if (swing || (p->task == RATS && gap > 2.0)) {
		// The Endless Lead Rat has its own damage point for each pursuer.
		nearest = b.colony->call("nearest_rat", pos, 5.0);
	}
	if (swing && nearest.is_finite() && nearest.distance_squared_to(pos) < (watch ? 2.4 * 2.4 : 1.7)
			&& bool(b.crowd->call("begin_swing", p, nearest))) return;
	const Vector3 lead = b.lead->get_position();
	if (p->task == RATS) {
		if (nearest.is_finite() && gap > 2.0) {
			p->velocity = nearest.distance_squared_to(pos) > 1.7 ? steer(p, nearest, pace) : Vector3();
		} else p->velocity = approach(p, lead, gap, pace);
		if (gap < 2.6 && p->cooldown <= 0) b.crowd->call("begin_strike", p);
	} else if (p->task == LEAD) {
		const double a = p->order * 2.399963;
		const Vector3 goal = lead + Vector3(std::cos(a), 0, std::sin(a)) * (1.5 + (p->order % 4) * 0.7);
		p->velocity = approach(p, goal, gap, pace * 1.08);
		if (gap < (watch ? 4.6 : 3.6) && p->cooldown <= 0) b.crowd->call("begin_strike", p);
	} else if (p->task == LINE || p->task == FLANK) hold(p, b, to, gap, pace, watch);
}

void StreetWalk::act(StreetWalker *p, const Beat &b, Vector3 to, double gap) {
	const double slow = slowed(p);
	if (p->blind_left > 0 && p->state != REEL && bool(b.minds->call("_blind", p, b.interval, slow))) return;
	if (p->state == PANIC && b.abbey) b.minds->call("_chapel", p);
	switch (p->state) {
		case MARCH: march(p, b, gap, slow); break;
		case MILL: mill(p, b, gap); break;
		case ALARM:
			p->velocity = Vector3();
			p->yaw = Math::lerp_angle(p->yaw, angle(to), 0.5);
			if (p->wait <= 0) {
				if (bool(b.minds->call("_brave", p))) {
					p->state = ARM;
					p->wait = 0.6;
				} else scare(p, b.minds);
			}
			break;
		case ARM:
			p->velocity = Vector3();
			if (p->wait <= 0) b.minds->call("arm", p);
			break;
		case PANIC: {
			const bool fleeing = !p->may_fight;
			if (fleeing) {
				p->flee_wait -= b.interval;
				p->wait = 0.0;
			}
			if (b.harbour || b.pits) b.minds->call("_drop", p);
			if ((fleeing ? p->flee_wait : p->wait) <= 0) {
				if (gap > (fleeing ? 24.0 : 17.0)) {
					p->state = MILL;
					p->spot = p->get_position();
					p->velocity = Vector3();
					p->flee_wait = p->wait = 0;
				} else if (!seek(p, b.doors, b.threat)) flee(p, b.lead, b.colony, b.dice, b.threat);
			} else if (p->velocity.length_squared() > 0.1) {
				p->velocity = p->velocity.normalized() * (fleeing ? 4.05 : 3.5) * slow;
			}
			break;
		}
		case SHELTER: shelter(p, b.doors, slow); break;
		case CHARGE: charge(p, b, to, gap, slow); break;
		case ESCORT: b.minds->call("_escort", p, slow); break;
		case POST: b.minds->call("_post", p, b.interval, slow); break;
		case REEL:
			if (b.clock - p->flown >= p->flight) p->velocity *= 0.8;
			if (p->wait <= 0) {
				p->flight = 0;
				if (p->fights()) p->state = b.crowd->call("return_state", p);
				else flee(p, b.lead, b.colony, b.dice, b.threat);
			}
			break;
	}
}
