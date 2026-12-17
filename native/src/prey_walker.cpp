#include "prey_walker.h"
#include <algorithm>
#include <cmath>

using namespace godot;

// State and pose numbers follow prey.gd, bird_meshes.gd and dog_meshes.gd.
namespace {
enum { AWAY, GRAZE, STARTLE, FLEE, FLY, STALK, SPRING, REST };
const Vector3 UP(0, 1, 0), RIGHT(1, 0, 0);
}

void PreyWalker::_bind_methods() {
#define BIND_FIELD(type, variant, name, initial) \
	ClassDB::bind_method(D_METHOD("get_" #name), &PreyWalker::get_##name); \
	ClassDB::bind_method(D_METHOD("set_" #name, #name), &PreyWalker::set_##name); \
	ADD_PROPERTY(PropertyInfo(Variant::variant, #name), "set_" #name, "get_" #name);
	PREY_FIELDS(BIND_FIELD)
#undef BIND_FIELD
	ClassDB::bind_method(D_METHOD("wander", "dice", "pace", "reach"), &PreyWalker::wander);
	ClassDB::bind_static_method("PreyWalker", D_METHOD("advance", "owner", "creatures", "lead", "colony", "delta", "tick", "forget", "pounce", "cowed"), &PreyWalker::advance);
	ClassDB::bind_static_method("PreyWalker", D_METHOD("pack", "owner", "creatures", "figures", "view", "wide", "beat", "delta", "calm", "run", "rat_poses"), &PreyWalker::pack);
}

void PreyWalker::wander(const Ref<RandomNumberGenerator> &dice, double pace, double reach) {
	ERR_FAIL_COND(dice.is_null());
	if (wait > 0) return;
	wait = dice->randf_range(0.5, 2.2);
	if (velocity == Vector3() && dice->randf() < 0.6) {
		const double x = dice->randf_range(-1, 1);
		const double z = dice->randf_range(-1, 1);
		velocity = (spot + Vector3(x, 0, z) * reach - get_position()).limit_length(1) * pace;
		wait = dice->randf_range(0.3, 0.9);
	} else velocity = Vector3();
}

void PreyWalker::hen(const Frame &f, Vector3 to, double distance) {
	if (state == STARTLE) state = GRAZE;
	if (state == GRAZE) {
		wander(f.dice, 1.0, 1.8);
		if (distance < double(f.owner->call("_alarm", 3.0))) {
			state = FLEE;
			wait = 0;
			gap = f.dice->randf_range(2.2, 3.6);
			if (f.figures) f.figures->call("puff", get_position(), 2);
		}
	} else if (state == FLEE) {
		if (wait <= 0) {
			wait = f.dice->randf_range(0.25, 0.55);
			const double angle = f.dice->randf_range(-1.25, 1.25);
			velocity = (-to.normalized()).rotated(UP, angle) * f.dice->randf_range(3.6, 5);
		}
		if (gap <= 0) {
			if (distance > 7) {
				state = GRAZE;
				spot = get_position();
				velocity = Vector3();
			} else {
				gap = f.dice->randf_range(1.6, 2.6);
				wait = 0.5;
				velocity *= 0.25;
			}
		}
	}
}

void PreyWalker::pigeon(const Frame &f, Vector3 to, double distance) {
	const double delta = f.delta;
	aloft += delta;
	if (state == GRAZE) {
		wander(f.dice, 0.9, 1.6);
		if (distance < double(f.owner->call("_alarm", 1.9))) {
			state = STARTLE;
			velocity = Vector3();
			wait = f.dice->randf_range(0.10, 0.62);
		}
	} else if (state == STARTLE && wait <= 0) {
		state = FLY;
		remove_from_group("townsfolk");
		const Vector3 out = (-to.normalized()).rotated(UP, f.dice->randf_range(-0.9, 0.9));
		const double pace = f.dice->randf_range(4.0, 6.5);
		velocity = out * pace + UP * f.dice->randf_range(4.5, 7.0);
		wait = f.dice->randf_range(1.5, 2.3);
		aloft = 0;
		cruise = Math::lerp(0.9, 2.7, (order * 37 % 10) / 9.0);
		turn = (flock % 2 ? 1 : -1) * Math::lerp(0.55, 1.15, (order * 23 % 7) / 6.0);
		if (order % 7 == 3) turn *= -0.6;
		if (f.figures) f.figures->call("puff", get_position(), 2);
	} else if (state == FLY) {
		const bool down = has_meta("down");
		if (!down) velocity.y = Math::lerp(double(velocity.y), cruise, 1 - std::exp(-1.9 * delta * Math::smoothstep(0.25, 0.7, aloft)));
		const double arc = Math::smoothstep(0.30, 0.75, aloft) * Math::smoothstep(2.1, 1.4, aloft);
		bank = down ? Math::lerp(bank, turn * 0.55 * Math::smoothstep(1.5, 4.0, double(get_position().y)), 1 - std::exp(-3 * delta)) : turn * arc;
		velocity = velocity.rotated(UP, bank * delta);
		if (wait <= 0) f.owner->call("_glide", this, delta);
	}
}

void PreyWalker::advance(Object *owner, const Array &creatures, Node3D *lead, Object *colony, double delta, int64_t tick, double forget, double pounce, int cowed) {
	ERR_FAIL_COND(!owner || !lead || !colony);
	const Frame f{owner, owner->get("figures"), owner->get("dice"), delta};
	// Like the Crowd these nodes are pooled. A departure changes the live
	// array immediately, never the order of the current physics tick.
	std::vector<PreyWalker *> turns;
	turns.reserve(creatures.size());
	for (int i = 0; i < creatures.size(); ++i) turns.push_back(dynamic_cast<PreyWalker *>(static_cast<Object *>(creatures[i])));
	for (auto *c : turns) {
		if (!c || c->state == AWAY) continue;
		Vector3 to = lead->get_position() - c->get_position();
		to.y = 0;
		const double distance = to.length();
		c->wait -= delta;
		c->gap -= delta;
		c->hurt = std::max(0.0, c->hurt - delta);
		c->nick -= delta;
		c->peck = std::max(0.0, c->peck - delta);
		if (c->state != FLY && distance > forget) {
			owner->call("_leave", c);
			continue;
		}
		if (c->state != FLY && distance < pounce * (0.7 + 0.35 * c->size) && double(owner->get("_pounce")) <= 0 && !bool(lead->get("is_dead"))) {
			owner->call("_pounce_on", c);
			if (c->state == AWAY) continue;
		}
		if (c->kind == "pigeon") c->pigeon(f, to, distance);
		else if (c->kind == "hen" || c->kind == "rooster") {
			const bool rooster = c->kind == "rooster";
			if (c->state == SPRING || (rooster && c->enraged) || ((rooster || c->chicks > 0) && int(colony->get("adult_count")) < cowed)) {
				owner->call("_guard", c, to, distance, delta);
			} else c->hen(f, to, distance);
		} else if (c->kind == "chick") {
			auto *mother = Object::cast_to<PreyWalker>(c->get("mother"));
			if (mother) {
				Vector3 back = -Vector3(std::sin(mother->yaw), 0, std::cos(mother->yaw));
				if (mother->state == STARTLE || mother->state == SPRING) back = -to.normalized();
				Vector3 place = mother->get_position() + back.rotated(UP, 0.5 * (c->order % 3 - 1)) * (0.55 + 0.22 * (c->order % 4));
				place.y = 0;
				const Vector3 off = place - c->get_position();
				c->velocity = off.length_squared() > 0.06 ? off.limit_length(1) * 4 : Vector3();
			} else c->hen(f, to, distance);
		} else if (c->kind == "cat") owner->call("_cat", c, to, distance, delta);
		else if (c->kind == "rat") owner->call("_rival", c, to, distance);
		else if (c->kind == "dog") owner->call("_dog", c, to, distance);
		else if (c->kind == "pig") {
			owner->call("_pig", c, to, distance, delta);
			if (static_cast<Object *>(c->get("lane"))) continue;
		}
		if (c->state == AWAY) continue;
		auto pos = c->get_position() + (c->velocity * (c->enraged && c->state != SPRING ? 2 : 1) + c->knock) * delta;
		c->knock *= std::exp(-9 * delta);
		if (c->state != FLY) {
			pos.y = pos.y > 0 ? std::max(0.0, pos.y - 6 * delta) : 0;
			if ((tick + c->order) % 3 == 0) {
				Object *nav = colony->get("nav");
				const Vector2 flat = nav->call("resolve_xy", Vector2(pos.x, pos.z));
				pos.x = flat.x;
				pos.z = flat.y;
			}
		}
		c->set_position(pos);
		if (Vector2(c->velocity.x, c->velocity.z).length_squared() > 0.04) {
			c->yaw = Math::lerp_angle(c->yaw, std::atan2(double(c->velocity.x), double(c->velocity.z)), 1 - std::exp(-12 * delta));
		}
	}
}

// PreyFigures still owns the meshes, flash pools and feathers. Append to
// exactly the same per-pose cursors so glides and carcasses can interleave.
void PreyWalker::pack(Object *owner, const Array &creatures, Object *figures, Rect2 view, bool wide,
		int64_t beat, double delta, bool calm, Object *run, int rat_poses) {
	ERR_FAIL_COND(!owner || !figures || !run);
	const Dictionary pools = figures->get("_pools");
	Dictionary counts = figures->get("_counts");
	Array used_keys = figures->get("_used_keys");
	static const StringName infection("infection"), flashing("flashing"), clock("now_ms");
	const int64_t now_ms = int64_t(run->call(clock));
	for (int i = 0; i < creatures.size(); ++i) {
		auto *c = dynamic_cast<PreyWalker *>(static_cast<Object *>(creatures[i]));
		if (!c) continue;
		Vector3 pos = c->get_position();
		if (!view.grow(pos.y).has_point(Vector2(pos.x, pos.z))) continue;
		Object *meter = c->get(infection);
		const auto &kind = c->kind;
		int pose = 0;
		Vector3 tilt, squash(1, 1, 1);
		double size = c->size;
		const int phase = beat + c->order * 5;
		const int hop = phase / 2 % 2;
		const double speed2 = c->velocity.length_squared();
		const bool rooster = kind == "rooster";
		enum { H_STAND, H_PECK, H_UP, H_DOWN, H_PUFFED, H_LEVEL, H_FOLD, H_DEAD, H_KICK, H_RAGE };
		if (kind == "pigeon") {
			enum { STAND, PECK, LOOK, CROUCH };
			if (c->state == FLY) {
				owner->call("_fly", pos, c->velocity, c->yaw, size, int(c->aloft * 12), c->order, c->bank, c->has_meta("down"));
				continue;
			}
			if (c->state == GRAZE) {
				if (c->aloft < 0.17) pose = CROUCH;
				else if (c->velocity != Vector3()) {
					pos.y += 0.06 * hop;
					tilt.x = 0.14 * hop;
				} else {
					const int rest = (phase + c->order * 11) % 41, k = rest % 13;
					pose = rest > 33 ? LOOK : (k == 1 || k == 2 || k == 4 || k == 5 ? PECK : STAND);
				}
			} else if (c->wait > 0.17) pose = LOOK;
			else {
				pose = CROUCH;
				squash = Vector3(1.08, 0.84, 1.08);
			}
		} else if (rooster || kind == "hen") {
			if (rooster && c->fury > 0) {
				c->fury -= delta;
				pose = beat % 2 ? H_UP : H_PUFFED;
				squash = Vector3(1.2, 1.12, 1.2);
				pos.y += 0.18 * (beat % 2);
			} else if (c->peck > 0) {
				pose = rooster ? H_FOLD : H_PECK;
				if (rooster) squash.y = 0.78;
				else tilt.x = 0.18;
			} else if (c->state == STARTLE) {
				pose = rooster && c->wait < 0.33 ? H_UP : H_PUFFED;
				squash = Vector3(1.16, c->wait < 0.14 ? 0.76 : 1.16, 1.16);
			} else if (c->state == SPRING) {
				if (rooster) {
					pose = c->wait > 0.32 ? H_DOWN : H_KICK;
					tilt.x = c->wait > 0.15 ? -0.21 : 0.06;
				} else {
					pose = c->wait > 0.14 ? H_FOLD : H_PECK;
					tilt.x = 0.16;
				}
			} else if (c->enraged && c->state != FLEE) {
				pose = H_RAGE;
				pos.y += (speed2 < 4 ? 0.05 : 0.14) * hop;
			} else if (c->state == FLEE || speed2 > 4) {
				constexpr int poses[] = {H_UP, H_LEVEL, H_DOWN, H_FOLD};
				constexpr double lift[] = {0.02, 0.14, 0.26, 0.12}, roll[] = {0.10, 0.18, -0.02, -0.14};
				pose = poses[phase & 3];
				pos.y += lift[phase & 3];
				tilt.z = roll[phase & 3] * (phase / 4 % 2 ? 1 : -1);
			} else pose = phase % 13 < 5 && c->velocity == Vector3() ? H_PECK : H_STAND;
		} else if (kind == "chick") {
			if (speed2 > 0.2 || c->state == FLEE) {
				pose = 1 + hop;
				pos.y += 0.10 * hop;
			} else if (phase % 17 < 4) tilt.x = 0.5;
		} else if (kind == "cat") pose = owner->call("_cat_pose", c, phase);
		else if (kind == "pig") {
			constexpr double lift[] = {0, 0.13, 0.04, 0.09}, rest[] = {0.72, 0.76, 0.83, 0.78};
			if (c->state == STARTLE) {
				const double lean = 1 - std::clamp(c->wait / 0.95, 0.0, 1.0);
				squash = Vector3(1.09, 1 - lean * 0.22, 1 - lean * 0.09);
				tilt.x = lean * 0.12;
			} else if (c->state == SPRING) {
				pose = 1 + phase % 2;
				squash = Vector3(1, 0.92, 1.07);
				if (!calm) pos.y += lift[phase % 4];
			} else if (c->state == REST) squash.y = calm ? 0.74 : rest[(phase / 2) % 4];
			else if (c->velocity != Vector3()) pose = 1 + (phase / 4) % 2;
		} else if (kind == "dog") {
			enum { BOUND = 1, CROUCH = 3, LEAP = 4, SNARL = 6, LAND = 7 };
			if (c->state == STARTLE) pose = c->wait > 0.42 ? SNARL : CROUCH;
			else if (c->state == SPRING) pose = c->wait > 0.06 ? LEAP : LAND;
			else if (c->peck > 0) pose = LAND;
			else if (c->velocity != Vector3()) pose = BOUND + hop;
		} else if (kind == "rat") {
			if (c->velocity != Vector3()) pose = phase & 3;
			if (c->state == STARTLE) pose = rat_poses;
			else if (c->state == SPRING) pose = rat_poses + (c->wait > 0.08 ? 1 : 2);
			else if (double(meter->get("value")) > 60) tilt.z = 0.25 * (phase / 3 % 2 * 2 - 1);
		}
		if (wide && (kind == "chick" || kind == "pigeon" || kind == "hen") && (c->state == GRAZE || c->state == FLEE)
				&& c->hurt <= 0 && c->peck <= 0) pose = 0;
		const bool struck = meter->call(flashing, now_ms);
		if (c->hurt > 0 && !calm) {
			static const Vector3 sizes[] = {{1.30, 0.62, 1.30}, {0.86, 1.22, 0.86}, {1.08, 0.94, 1.08}};
			constexpr double roll[] = {0, 0.30, -0.18};
			const int k = std::clamp(int((0.25 - c->hurt) * 12), 0, 2);
			squash = sizes[k];
			tilt.z += roll[k];
		}
		if (c->enraged) size *= 1.25;
		const String key = kind + String::num_int64(pose) + (struck ? "!" : "");
		const Ref<MultiMesh> mesh = pools.get(key, Variant());
		ERR_CONTINUE(mesh.is_null());
		const int slot = counts[key];
		if (slot >= mesh->get_instance_count()) continue;
		if (slot == 0) used_keys.append(key);
		const double lean = kind == "rat" ? 0 : -0.38 * std::clamp(1.4 - pos.y * 0.6, 0.0, 1.0);
		Basis basis = Basis(RIGHT, lean) * Basis(UP, c->yaw) * Basis::from_euler(tilt);
		if (kind == "rat") basis = basis * Basis(UP, Math_PI);
		mesh->set_instance_transform(slot, Transform3D(basis.scaled(squash * size), pos));
		counts[key] = slot + 1;
	}
}
