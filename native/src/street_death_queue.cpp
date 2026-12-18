#include "street_death_queue.h"

#include "infection_core.h"
#include "street_strikes.h"

#include <algorithm>
#include <cmath>
#include <godot_cpp/classes/scene_tree.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/math.hpp>

using namespace godot;

void StreetDeathQueue::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup_round", "crowd", "director", "effects", "bodies", "figures",
			"gnaws", "finds", "chain", "rites", "sources", "lead", "vigil", "breeds", "colony",
			"strikes", "flung", "body_field", "stains_ring", "blight_field", "colony_sim",
			"town_targets", "crowd_dice", "motes_dice", "finds_dice", "gnaws_dice",
			"simple_area", "has_figures"), &StreetDeathQueue::setup_round);
	ClassDB::bind_method(D_METHOD("set_probe", "probe"), &StreetDeathQueue::set_probe);
	ClassDB::bind_method(D_METHOD("set_pressure", "pressure"), &StreetDeathQueue::set_pressure);
	ClassDB::bind_method(D_METHOD("set_defer_retires", "defer"), &StreetDeathQueue::set_defer_retires);
	ClassDB::bind_method(D_METHOD("set_hud_news", "news"), &StreetDeathQueue::set_hud_news);
	ClassDB::bind_method(D_METHOD("set_nav", "ops"), &StreetDeathQueue::set_nav);
	ClassDB::bind_method(D_METHOD("set_vfx", "strokes", "lift_alpha", "ground_y", "full"), &StreetDeathQueue::set_vfx);
	ClassDB::bind_method(D_METHOD("update_frame_state", "cam_up", "full", "reduce_motion",
			"gnaws_clock", "director_elapsed", "director_ended", "known_dead",
			"effects_clock", "follower_cap", "meal_tick"), &StreetDeathQueue::update_frame_state);
	ClassDB::bind_method(D_METHOD("set_meal_tick", "tick"), &StreetDeathQueue::set_meal_tick);
	ClassDB::bind_method(D_METHOD("set_known_dead", "dead"), &StreetDeathQueue::set_known_dead);
	ClassDB::bind_method(D_METHOD("set_effects_clock", "clock"), &StreetDeathQueue::set_effects_clock);
	ClassDB::bind_method(D_METHOD("set_director_elapsed", "elapsed"), &StreetDeathQueue::set_director_elapsed);
	ClassDB::bind_method(D_METHOD("set_wyrm_egg_active", "active"), &StreetDeathQueue::set_wyrm_egg_active);
	ClassDB::bind_method(D_METHOD("set_breeds_swell_active", "active"), &StreetDeathQueue::set_breeds_swell_active);
	ClassDB::bind_method(D_METHOD("set_effects_bite_simple", "simple"), &StreetDeathQueue::set_effects_bite_simple);
	ClassDB::bind_method(D_METHOD("set_effects_bite_params", "crown", "king", "tide", "lancet", "chain", "shard", "overbite", "bite_counter"), &StreetDeathQueue::set_effects_bite_params);
	ClassDB::bind_method(D_METHOD("set_effects_bite_counter", "counter"), &StreetDeathQueue::set_effects_bite_counter);
	ClassDB::bind_method(D_METHOD("set_colony_adult_count", "count"), &StreetDeathQueue::set_colony_adult_count);
	ClassDB::bind_method(D_METHOD("set_arms_active", "active"), &StreetDeathQueue::set_arms_active);
	ClassDB::bind_method(D_METHOD("set_finds_state", "grace", "luck", "positions"), &StreetDeathQueue::set_finds_state);
	ClassDB::bind_method(D_METHOD("set_chain_state", "length", "tier", "left", "longest", "best_tier"), &StreetDeathQueue::set_chain_state);
	ClassDB::bind_method(D_METHOD("set_effects_state", "human_births", "death_pups", "carrion_tide",
			"carrion_deaths", "burst", "burst_power", "orchard", "bubo_active", "rosary",
			"runner_evolved", "might", "lasting", "lead_burst_bonus"), &StreetDeathQueue::set_effects_state);
	ClassDB::bind_method(D_METHOD("set_arms_state", "complex_on_death", "titan_nodes"), &StreetDeathQueue::set_arms_state);
	ClassDB::bind_method(D_METHOD("set_rites_sites", "positions", "radii_sq"), &StreetDeathQueue::set_rites_sites);
	ClassDB::bind_method(D_METHOD("register_body_role", "role", "ring", "head_local", "feet_local"), &StreetDeathQueue::register_body_role);
	ClassDB::bind_method(D_METHOD("set_body_end", "role", "end"), &StreetDeathQueue::set_body_end);
	ClassDB::bind_method(D_METHOD("get_body_end", "role"), &StreetDeathQueue::get_body_end);
	ClassDB::bind_method(D_METHOD("can_rest_native"), &StreetDeathQueue::can_rest_native);
	ClassDB::bind_method(D_METHOD("rest_script", "role", "xf", "seed_value", "meal", "gnaw"), &StreetDeathQueue::rest_script);
	ClassDB::bind_method(D_METHOD("has_pending_counters"), &StreetDeathQueue::has_pending_counters);
	ClassDB::bind_method(D_METHOD("has_pending_retires"), &StreetDeathQueue::has_pending_retires);
	ClassDB::bind_method(D_METHOD("has_pending_motes"), &StreetDeathQueue::has_pending_motes);
	ClassDB::bind_method(D_METHOD("flush_retires"), &StreetDeathQueue::flush_retires);
	ClassDB::bind_method(D_METHOD("flush_motes"), &StreetDeathQueue::flush_motes);
	ClassDB::bind_method(D_METHOD("sync_counters"), &StreetDeathQueue::sync_counters);
	ClassDB::bind_method(D_METHOD("flush_all"), &StreetDeathQueue::flush_all);
}

void StreetDeathQueue::setup_round(Object *crowd, Object *director, Object *effects, Object *bodies,
		Object *figures, Object *gnaws, Object *finds, Object *chain, Object *rites,
		Object *sources, Object *lead, Object *vigil, Object *breeds, Object *colony,
		Node *strikes, const Ref<StreetFalls> &p_flung, const Ref<StreetHeap> &p_body_field,
		const Ref<StreetStains> &p_stains_ring, const Ref<BlightField> &p_blight_field,
		const Ref<ColonySim> &p_colony_sim, const Ref<TownTargets> &p_town_targets,
		const Ref<RandomNumberGenerator> &p_crowd_dice, const Ref<RandomNumberGenerator> &p_motes_dice,
		const Ref<RandomNumberGenerator> &p_finds_dice, const Ref<RandomNumberGenerator> &p_gnaws_dice,
		bool p_simple_area, bool p_has_figures) {
	crowd_id = crowd ? crowd->get_instance_id() : 0;
	director_id = director ? director->get_instance_id() : 0;
	effects_id = effects ? effects->get_instance_id() : 0;
	bodies_id = bodies ? bodies->get_instance_id() : 0;
	figures_id = figures ? figures->get_instance_id() : 0;
	gnaws_id = gnaws ? gnaws->get_instance_id() : 0;
	finds_id = finds ? finds->get_instance_id() : 0;
	chain_id = chain ? chain->get_instance_id() : 0;
	rites_id = rites ? rites->get_instance_id() : 0;
	sources_id = sources ? sources->get_instance_id() : 0;
	lead_id = lead ? lead->get_instance_id() : 0;
	vigil_id = vigil ? vigil->get_instance_id() : 0;
	breeds_id = breeds ? breeds->get_instance_id() : 0;
	colony_id = colony ? colony->get_instance_id() : 0;
	strikes_id = strikes ? strikes->get_instance_id() : 0;

	flung = p_flung;
	body_field = p_body_field;
	stains_ring = p_stains_ring;
	blight_field = p_blight_field;
	colony_sim = p_colony_sim;
	town_targets = p_town_targets;
	crowd_dice = p_crowd_dice;
	motes_dice = p_motes_dice;
	finds_dice = p_finds_dice;
	gnaws_dice = p_gnaws_dice;

	simple_area = p_simple_area;
	has_figures = p_has_figures;
	active = (crowd_id != 0 && director_id != 0 && effects_id != 0 && flung.is_valid() && blight_field.is_valid());
	if (director) {
		static const StringName stats_sn("stats_changed"), bite_sn("bite_landed"), bps_sn("_bites_per_spawn");
		director_has_stats_listeners = director->get_signal_connection_list(stats_sn).size() > 0;
		director_single_bite_listener = director->get_signal_connection_list(bite_sn).size() == 1;
		director_bites_per_spawn = int64_t(director->get(bps_sn));
	}
	if (crowd) {
		static const StringName people_sn("people"), idle_sn("_idle");
		crowd_people = crowd->get(people_sn);
		crowd_idle = crowd->get(idle_sn);
	}
	if (strikes) {
		static const StringName jobs_sn("jobs");
		arms_jobs = strikes->get(jobs_sn);
	}
	if (colony) {
		static const StringName ac_sn("adult_count");
		colony_adult_count = int64_t(colony->get(ac_sn));
	}
	mote_queue.reserve(64);
	retire_queue.reserve(64);
}

void StreetDeathQueue::set_effects_bite_params(double crown, double king, double tide, double lancet,
		double chain, double shard, double overbite, int64_t bite_counter) {
	bite_crown = crown;
	bite_king = king;
	bite_tide = tide;
	bite_lancet = lancet;
	bite_chain = chain;
	bite_shard = shard;
	bite_overbite = overbite;
	effects_bite_counter = bite_counter;
	effects_bite_counter_dirty = false;
}

void StreetDeathQueue::set_probe(Object *probe) {
	probe_id = probe ? probe->get_instance_id() : 0;
	probe_active = probe_id != 0;
}

void StreetDeathQueue::set_pressure(Object *pressure) {
	pressure_id = pressure ? pressure->get_instance_id() : 0;
}

void StreetDeathQueue::set_vfx(const Ref<InkMotes> &strokes, double lift_alpha, double ground_y, bool full) {
	strokes_motes = strokes;
	vfx_bite_lift_alpha = lift_alpha;
	vfx_ground_y = ground_y;
	vfx_full = full;
	vfx_ready = strokes.is_valid();
}

void StreetDeathQueue::ensure_vfx() {
	if (vfx_ready) return;
	if (Object *g = ObjectDB::get_instance(gnaws_id)) {
		g->call("_bind_vfx_to_queue", this);
	}
}

void StreetDeathQueue::update_frame_state(const Vector3 &cam_up, bool full, bool p_reduce_motion,
		double p_gnaws_clock, double p_director_elapsed, bool p_director_ended,
		int64_t p_known_dead, double p_effects_clock, int64_t p_follower_cap, int64_t p_meal_tick) {
	vfx_cam_up = cam_up;
	vfx_full = full;
	reduce_motion = p_reduce_motion;
	gnaws_clock = p_gnaws_clock;
	director_elapsed = p_director_elapsed;
	director_ended = p_director_ended;
	known_dead = p_known_dead + delta_dead;
	effects_clock = p_effects_clock;
	colony_follower_cap = p_follower_cap;
	meal_tick = p_meal_tick;
}

void StreetDeathQueue::set_finds_state(double grace, double luck, const PackedVector2Array &positions) {
	finds_grace = grace;
	finds_luck = luck;
	finds_positions = positions;
}

void StreetDeathQueue::set_chain_state(int64_t length, int64_t tier, double left, int64_t longest, int64_t best_tier) {
	chain_length = length;
	chain_tier = tier;
	chain_left = left;
	chain_longest = longest;
	chain_best_tier = best_tier;
	chain_dirty = false;
}

void StreetDeathQueue::set_effects_state(double p_human_births, int64_t p_death_pups, int64_t p_carrion_tide,
		int64_t p_carrion_deaths, double p_burst, double p_burst_power, bool p_orchard,
		bool p_bubo_active, double p_rosary, double p_runner_evolved, double p_might,
		double p_lasting, double p_lead_burst_bonus) {
	human_births = p_human_births;
	death_pups = p_death_pups;
	carrion_tide = p_carrion_tide;
	carrion_deaths = p_carrion_deaths;
	burst = p_burst;
	burst_power = p_burst_power;
	orchard = p_orchard;
	bubo_active = p_bubo_active;
	rosary = p_rosary;
	runner_evolved = p_runner_evolved;
	might = p_might;
	lasting = p_lasting;
	lead_burst_bonus = p_lead_burst_bonus;
	effects_dirty = false;
}

void StreetDeathQueue::set_arms_state(bool complex_on_death, const Array &titan_nodes) {
	arms_complex_on_death = complex_on_death;
	titans.clear();
	static const StringName form_sn("form"), kills_sn("kills"), stage_sn("stage");
	static const String wheel_s("rat_wheel"), rk_s("rat_king"), wyrm_s("wyrm"), rider_s("rider");
	for (int i = 0; i < titan_nodes.size(); ++i) {
		Object *t = titan_nodes[i];
		if (!t) continue;
		const String f = t->get(form_sn);
		TitanSlot slot;
		slot.id = t->get_instance_id();
		slot.kills = int64_t(t->get(kills_sn));
		slot.stage = int64_t(t->get(stage_sn));
		slot.is_wheel = (f == wheel_s);
		slot.skip_growth = (f == rk_s || f == wyrm_s || f == rider_s);
		titans.push_back(slot);
	}
}

void StreetDeathQueue::set_rites_sites(const PackedVector3Array &positions, const PackedFloat32Array &radii_sq) {
	rites_sites.clear();
	const int n = std::min(positions.size(), radii_sq.size());
	rites_sites.reserve(n);
	for (int i = 0; i < n; ++i) {
		rites_sites.push_back({positions[i], double(radii_sq[i])});
	}
}

void StreetDeathQueue::register_body_role(const String &role, const Array &ring, const Vector3 &head_local, const Vector3 &feet_local) {
	BodyRole br;
	br.ring.reserve(ring.size());
	for (int i = 0; i < ring.size(); ++i) {
		Ref<StreetBody> b = ring[i];
		br.ring.push_back(b);
	}
	br.next = 0;
	br.end = 0;
	br.head_local = head_local;
	br.feet_local = feet_local;
	br.end_dirty = false;
	body_roles.insert(role, br);
}

void StreetDeathQueue::set_body_end(const String &role, int end) {
	if (BodyRole *br = body_roles.getptr(role)) {
		br->end = end;
		br->end_dirty = false;
	}
}

int StreetDeathQueue::get_body_end(const String &role) const {
	if (const BodyRole *br = body_roles.getptr(role)) {
		return br->end;
	}
	return 0;
}

bool StreetDeathQueue::finds_near(const Vector3 &at) const {
	const Vector2 *pts = finds_positions.ptr();
	const int n = finds_positions.size();
	constexpr double reach_sq = 6.0 * 6.0;
	for (int i = 0; i < n; ++i) {
		const double dx = double(pts[i].x) - double(at.x);
		const double dz = double(pts[i].y) - double(at.z);
		if (dx * dx + dz * dz < reach_sq) return true;
	}
	return false;
}

void StreetDeathQueue::rest_script(const String &role, const Transform3D &xf, double seed_value, Node3D *meal, bool gnaw) {
	rest_native(role, xf, seed_value, dynamic_cast<StreetMeal *>(meal), gnaw);
}

void StreetDeathQueue::rest_native(const String &role, const Transform3D &xf, double seed_value, StreetMeal *meal, bool gnaw) {
	BodyRole *br = body_roles.getptr(role);
	if (!br) {
		Object *bnode = ObjectDB::get_instance(bodies_id);
		if (!bnode) return;
		static const StringName prepare_sn("_prepare");
		bnode->call(prepare_sn, role);
		br = body_roles.getptr(role);
		if (!br) return;
	}
	const int cap = int(br->ring.size());
	if (cap <= 0) return;
	const int n = br->next;
	br->next = (n + 1) % cap;
	if (n + 1 > br->end) {
		br->end = n + 1;
		br->end_dirty = true;
		any_body_end_dirty = true;
	}
	StreetBody *body = br->ring[n].ptr();
	if (body->lies) {
		body->lies = false;
		body->set_meal(nullptr);
		--delta_lying;
		if (body_field.is_valid()) {
			body_field->stamp_pair(body->head_v, body->feet_v, -1.0);
		}
	}
	const Vector3 head = xf.xform(br->head_local);
	const Vector3 feet = xf.xform(br->feet_local);
	const double deep = body_field.is_valid() ? body_field->depth(head) : 0.0;
	double life = Math::lerp(90.0, 98.0, Math::fposmod(seed_value * 7.31, 1.0));
	double going = 2.6;
	if (deep > 2.4) {
		life = 2.5 + 2.0 * Math::fposmod(seed_value * 3.1, 1.0);
		going = 1.4;
	}
	body->place_native(xf, life, going, std::min(deep, 2.4) * 0.11, seed_value,
			Color(19.0f, 0.12f, float(seed_value), 0.0f), meal, head, feet);
	if (body_field.is_valid()) {
		body_field->stamp_pair(head, feet, 1.0);
	}
	++delta_lying;
	++delta_total_bodies;
	const Vector3 middle = (head + feet) * 0.5f;
	if (meal) {
		meal->set_position(Vector3(middle.x, 0.0f, middle.z));
	}
	if (stains_ring.is_valid()) {
		stains_ring->add(middle, seed_value, 1.15);
	}
	StreetBody *next_ahead = br->ring[(n + 18) % cap].ptr();
	if (next_ahead->lies && next_ahead->age < next_ahead->until) {
		next_ahead->until = next_ahead->age;
		next_ahead->going = 0.9;
	}

	if (gnaw) {
		++delta_gnaws_least;
		if (gnaws_dice.is_valid()) {
			const double angle = double(gnaws_dice->randf()) * Math_TAU;
			const Vector3 way = Vector3(1.0f, 0.0f, 0.0f).rotated(Vector3(0.0f, 1.0f, 0.0f), float(angle));
			const Vector3 pt(middle.x, middle.y + 0.3f, middle.z);
			if (!vfx_ready) ensure_vfx();
			if (strokes_motes.is_valid() && vfx_ground_y >= 0.0) {
				strokes_motes->emit_bite(pt, way, 0.6, false, vfx_cam_up, vfx_ground_y,
						vfx_bite_lift_alpha, 1.0, vfx_full);
			} else if (Object *g = ObjectDB::get_instance(gnaws_id)) {
				static const StringName play_fb("_play_bite_fallback");
				g->call(play_fb, pt, way, 0.6);
			}
		}
		if (!reduce_motion && (gnaws_clock - gnaws_jolt_at >= 0.35)) {
			gnaws_jolt_at = gnaws_clock;
			++delta_gnaws_jolts;
			if (Object *g = ObjectDB::get_instance(gnaws_id)) {
				static const StringName jolt_sn("_jolt");
				g->call(jolt_sn, 0.05);
			}
		}
	}
}

bool StreetDeathQueue::try_handle_infected(StreetWalker *p) {
	if (!active || !p || !p->crowd_watched || !p->director_watched || hud_news || director_has_stats_listeners) {
		return false;
	}
	++delta_pestilence;
	++delta_infected_add;
	return true;
}

bool StreetDeathQueue::try_handle_bitten(StreetWalker *p, InfectionCore *core, double gained) {
	if (!active || !p || !core || !p->crowd_watched || !p->director_watched || director_ended ||
			director_bites_per_spawn > 0 || !director_single_bite_listener) {
		return false;
	}
	++delta_director_bites;
	auto *arms = static_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));
	if (!arms || arms->cause.is_empty()) {
		lead_combat_flag = true;
	}
	if (bite_crown != 0.0 || bite_king != 0.0) {
		double bonus = bite_crown != 0.0 ? double(std::min<int64_t>(colony_adult_count, 200)) * 0.012 * bite_crown : 0.0;
		if (bite_king != 0.0) {
			if (auto *ld = static_cast<Node3D *>(ObjectDB::get_instance(lead_id))) {
				if (p->get_position().distance_squared_to(ld->get_position()) < 25.0f) {
					bonus += 1.0;
				}
			}
		}
		if (bonus != 0.0 && !core->_dead) {
			static const String elite_s("elite");
			const double extra = gained * bonus / std::max(0.01, core->gain_multiplier);
			if (arms && p->kind != elite_s && core->is_ordinary()) {
				arms->plague_walker(p, core, 0.0, extra, false);
			} else if (arms) {
				arms->plague(p, core, 0.0, extra, false);
			} else {
				static const StringName cp_sn("catch_plague");
				core->call(cp_sn, 0.0, extra);
			}
		}
	}
	if (arms_active && arms && arms->depth < 4) {
		arms->bites += 1;
		if (bite_lancet != 0.0 && arms->depth == 0) {
			sync_counters();
			static const StringName lb_sn("_lancet_bite_native");
			arms->call(lb_sn, p);
		}
		static const String jump_s("jump"), repeat_s("repeat");
		const bool do_jump = (bite_chain != 0.0) || (bite_shard != 0.0 && ((arms->bites % 4 == 0) || arms->cause == jump_s));
		const bool do_repeat = (bite_overbite != 0.0) && (arms->bites % 4 == 0) && (arms->cause != repeat_s);
		if (do_jump || do_repeat) {
			const Vector3 gp = p->get_position();
			const int64_t pid = int64_t(p->get_instance_id());
			auto enqueue_native = [&](const String &kind, double power) {
				const int64_t gen = arms->depth + 1;
				if (gen > 4) return;
				if (arms_jobs.size() >= 64 || arms->intake >= 64) {
					arms->dropped += 1;
					return;
				}
				arms->intake += 1;
				Dictionary job;
				job["kind"] = kind;
				job["pos"] = gp;
				job["power"] = power;
				job["depth"] = gen;
				job["victim"] = pid;
				arms_jobs.append(job);
				if (arms_jobs.size() > arms->peak_jobs) {
					arms->peak_jobs = arms_jobs.size();
				}
			};
			if (do_jump) {
				double factor = (bite_chain != 0.0) ? (0.35 * bite_chain) : 0.5;
				if (arms->depth > 0) factor = std::min(0.8, factor);
				enqueue_native(jump_s, gained * factor);
			}
			if (do_repeat) {
				enqueue_native(repeat_s, gained * std::pow(2.0, bite_overbite - 1.0));
			}
		}
	}
	if (bite_tide != 0.0) {
		++effects_bite_counter;
		effects_bite_counter_dirty = true;
		if (double(effects_bite_counter) >= 18.0 / bite_tide) {
			effects_bite_counter = 0;
			effects_bite_counter_dirty = false;
			sync_counters();
			if (Object *ef = ObjectDB::get_instance(effects_id)) {
				static const StringName bc_sn("bite_counter"), tide_sn("_on_tide_bite_native");
				ef->set(bc_sn, int64_t(0));
				ef->call(tide_sn, p->get_position());
			}
		}
	}
	return true;
}

bool StreetDeathQueue::try_handle_death(StreetWalker *p, InfectionCore *core, const StringName &source) {
	if (!active || !p || !core || !simple_area || director_ended || hud_news || director_has_stats_listeners) {
		return false;
	}
	static const StringName colony_sn("colony"), town_sn("town"), townsfolk_sn("townsfolk"), corpses_sn("corpses");
	static const String elite_s("elite"), deep_s("deep"), great_bubo_s("great_bubo");
	// The town's own deaths (StreetStrikes::crush) differ only where _death_events does.
	const bool from_colony = source == colony_sn;
	if (!from_colony && source != town_sn) return false;
	if (!p->crowd_watched || !p->director_watched || p->held || p->state == 0 || p->custom_death) return false;
	if (p->kind == elite_s || !p->band_ref.is_valid()) return false;
	if (p->band_ref->cordon_active && pressure_id == 0) return false;

	auto *arms = static_cast<StreetStrikes *>(ObjectDB::get_instance(strikes_id));

	// 1. Egg kill counter (only when Wyrm's Egg is active & unhatched, for the Colony's kills).
	if (from_colony && wyrm_egg_active) {
		sync_counters();
		if (Object *s = ObjectDB::get_instance(sources_id)) {
			static const StringName ck_sn("colony_kill");
			s->call(ck_sn);
		}
	}

	// 2. Crowd._fall_now
	p->fallen = true;
	const Vector3 at = p->get_position();
	const Vector3 world_pos = at;
	Vector3 toss;
	if (arms && arms->blast_force > 0.0 && crowd_dice.is_valid()) {
		Vector3 out = at - arms->blast_at;
		out.y = 0.0f;
		if (out.length_squared() > 0.01f) {
			out = out.normalized();
		} else {
			out = Vector3(1.0f, 0.0f, 0.0f).rotated(Vector3(0.0f, 1.0f, 0.0f), float(double(crowd_dice->randf()) * Math_TAU));
		}
		if (from_colony) {
			const double h = double(crowd_dice->randf_range(0.6f, 1.25f));
			const double v = double(crowd_dice->randf_range(0.7f, 1.15f));
			toss = out * float(arms->blast_force * h) + Vector3(0.0f, float(arms->blast_force * v), 0.0f);
		} else {
			// crowd.gd _fall_now in its own order: each Vector3 * float in turn, left to right.
			const float force = float(arms->blast_force);
			const float h = float(crowd_dice->randf_range(0.6f, 1.25f));
			const float v = float(crowd_dice->randf_range(0.7f, 1.15f));
			toss = out * force * h + Vector3(0.0f, 1.0f, 0.0f) * force * v;
		}
	}
	bool swollen = false;
	if (breeds_swell_active) {
		if (Object *br = ObjectDB::get_instance(breeds_id)) {
			static const StringName tf_sn("thrown_from"), tn_sn("thrown_near");
			if (toss != Vector3()) {
				swollen = bool(br->call(tf_sn, at, toss));
			} else {
				toss = br->call(tn_sn, at);
				swollen = (toss != Vector3());
			}
		}
	}
	p->band_ref->dead += 1;
	if (p->band_ref->cordon_active && pressure_id) {
		if (Object *pr = ObjectDB::get_instance(pressure_id)) {
			static const StringName cp_sn("on_cordon_person_died");
			pr->call(cp_sn, p);
		}
	}
	if (p->door_active) {
		static const StringName door_sn("door");
		p->set(door_sn, Variant());
	}

	// Retire (_send_off): update native fields immediately, compact people/_tickets in batch.
	p->state = 0; // AWAY
	p->may_fight = false;
	p->velocity = Vector3();
	p->blind_left = 0.0;
	if (!p->dropped_prop.is_empty()) p->dropped_prop = String();
	p->band_ref->living -= 1;
	if (p->band_ref->price > 0.0) pending_repay += p->band_ref->price;
	if (p->is_townsfolk) {
		p->remove_from_group(townsfolk_sn);
		p->is_townsfolk = false;
	}
	p->clear_flash();
	if (core->batch.is_valid()) core->batch->suspend(int(core->slot));
	else if (core->is_physics_processing()) core->set_physics_process(false);
	if (!p->pending_retire) {
		p->pending_retire = true;
		retire_queue.push_back(p);
	}

	// Allocate meal (_new_meal(at, 1, false)).
	const int slot = flung->next_meal(meal_tick);
	StreetMeal *meal = (slot >= 0 && slot < int(flung->meal_ptrs.size())) ? flung->meal_ptrs[slot] : nullptr;
	if (meal) {
		meal->generation += 1;
		meal->max_meals = 1;
		meal->max_gorge = false;
		meal->meals_left = 1;
		meal->eaten = false;
		meal->age = 0.0;
		meal->set_position(at);
		if (!meal->in_corpses_group) {
			meal->add_to_group(corpses_sn);
			meal->in_corpses_group = true;
		}
	}

	if (!has_figures) {
		if (Object *g = ObjectDB::get_instance(gnaws_id)) {
			static const StringName gnaw_sn("gnaw");
			g->call(gnaw_sn, at, 2, 0.42 * p->size, 0.12);
		}
	} else if (flung->size() >= flung->capacity()) {
		const Transform3D xf(Basis(Vector3(0.0f, 1.0f, 0.0f), float(p->yaw)).scaled(Vector3(1.0f, 1.0f, 1.0f) * float(p->size)), at);
		rest_native(p->role, xf, p->seed_value, meal, true);
	} else if (crowd_dice.is_valid()) {
		const double roll = (toss == Vector3())
				? double(crowd_dice->randf_range(0.14f, 0.26f))
				: double(crowd_dice->randf_range(-9.0f, 9.0f));
		flung->launch_native(p, at, toss, roll, swollen, meal);
	}

	// 3. RoundDirector._on_died + payouts.
	++delta_bones;
	++delta_dead;
	if (delta_infected_add > 0) --delta_infected_add;
	else ++delta_infected_sub;
	++known_dead;
	if (known_dead == 100 || known_dead == 1000) {
		sync_counters();
		if (Object *d = ObjectDB::get_instance(director_id)) {
			static const StringName toll_sn("_toll_marks");
			d->call(toll_sn);
		}
	}

	// 3a. Mote drop queued (private RNG; flushed in exact death order once per batch/tick).
	mote_queue.push_back({world_pos, 2.0});

	// 3b. Finds roll (private RNG; GDScript only on the <1% hit).
	if (!director_ended && director_elapsed >= finds_grace && finds_positions.size() < 12 &&
			world_pos.is_finite() && !finds_near(world_pos) && finds_dice.is_valid()) {
		const double minutes = director_elapsed / 60.0;
		const double odds = std::min(0.015, (1.0 / 500.0) * (1.0 + 0.08 * minutes) * (1.0 + finds_luck));
		if (double(finds_dice->randf()) < odds) {
			sync_counters();
			if (Object *f = ObjectDB::get_instance(finds_id)) {
				static const StringName hit_sn("_drop_death_hit");
				f->call(hit_sn, world_pos);
			}
		}
	}

	// 3c. LeadRat.fed_or_killed()
	if (lead_burst_bonus > 0.0) {
		lead_killed_flag = true;
	}

	// 3d. Chain.add()
	static constexpr int64_t CHAIN_TIERS[10] = {8, 20, 45, 90, 180, 350, 700, 1400, 2800, 5600};
	++chain_length;
	if (chain_length > chain_longest) chain_longest = chain_length;
	const double h = std::max(0.8, 3.4 - 0.29 * double(chain_tier)) + rosary;
	chain_left = std::min(h, chain_left + h / (1.0 + 0.85 * double(chain_tier)));
	chain_dirty = true;
	if (chain_tier < 10 && chain_length >= CHAIN_TIERS[chain_tier]) {
		sync_counters();
		if (Object *ch = ObjectDB::get_instance(chain_id)) {
			static const StringName tr_sn("_on_tier_reached_native");
			ch->call(tr_sn);
		}
	}

	// 3e. StreetArms.on_death(world_pos)
	if (arms_complex_on_death) {
		sync_counters();
		if (arms) {
			static const StringName od_sn("on_death");
			arms->call(od_sn, world_pos);
		}
	} else if (!titans.empty()) {
		static constexpr int64_t TITAN_STAGES[5] = {35, 140, 400, 900, 1800};
		for (auto &ts : titans) {
			if (ts.skip_growth) continue;
			++ts.kills;
			ts.dirty = true;
			any_titan_dirty = true;
			const bool need_evolve = (ts.stage < 5 && ts.kills >= TITAN_STAGES[ts.stage]);
			const int64_t next_stage = need_evolve ? ts.stage + 1 : ts.stage;
			const bool need_wheel = ts.is_wheel && (ts.kills % std::max<int64_t>(8, 24 - next_stage * 3) == 0);
			if (need_evolve || need_wheel) {
				sync_counters();
				if (Object *t = ObjectDB::get_instance(ts.id)) {
					static const StringName trigger_sn("_on_death_native");
					static const StringName stage_sn("stage");
					t->call(trigger_sn, need_evolve, need_wheel);
					ts.stage = int64_t(t->get(stage_sn));
				}
			}
		}
	}

	// 3f. Births
	human_births += 0.5;
	effects_dirty = true;
	int births_needed = 0;
	while (human_births >= 1.0) {
		human_births -= 1.0;
		++births_needed;
	}
	if (death_pups > 0) births_needed += int(death_pups);
	if (carrion_tide > 0) {
		++carrion_deaths;
		if (carrion_deaths >= 4 - carrion_tide) {
			carrion_deaths = 0;
			++births_needed;
		}
	}
	if (births_needed > 0 && colony_sim.is_valid() && colony_sim->rat_count() < colony_follower_cap) {
		sync_counters();
		if (Object *ef = ObjectDB::get_instance(effects_id)) {
			static const StringName birth_sn("birth");
			ef->call(birth_sn, births_needed, world_pos);
		}
	}

	// 3g. Bubo death burst (native area queue, zero Dictionary allocation)
	if (burst != 0.0 && bubo_active && town_targets.is_valid()) {
		const uint8_t flags = TownTargets::AREA_BURST | (orchard ? TownTargets::AREA_CLOUD : 0);
		town_targets->queue_area_native(
				world_pos, 2.0 + burst, burst_power,
				orchard ? 3 : 1, orchard ? 1.0 : 0.0,
				flags, great_bubo_s,
				arms ? arms->depth : 0, effects_clock, might, lasting);
	}

	// 3h. Rites._died (only if inside an active gallows/bonfire zone)
	if (!rites_sites.empty()) {
		for (const auto &sz : rites_sites) {
			if (sz.at.distance_squared_to(world_pos) <= sz.r2) {
				if (Object *rt = ObjectDB::get_instance(rites_id)) {
					static const StringName died_at_sn("_died_at");
					rt->call(died_at_sn, world_pos);
				}
				break;
			}
		}
	}

	// 3i. Probe._record_kill (only for deep kills when probe active)
	if (probe_active && arms && arms->cause == deep_s) {
		sync_counters();
		if (Object *pr = ObjectDB::get_instance(probe_id)) {
			static const StringName rk_sn("_record_kill_native");
			pr->call(rk_sn, 1);
		}
	}

	return true;
}

void StreetDeathQueue::flush_retires() {
	if (retire_queue.empty()) return;
	Object *crowd = ObjectDB::get_instance(crowd_id);
	if (!crowd) {
		for (StreetWalker *p : retire_queue) {
			if (p) p->pending_retire = false;
		}
		retire_queue.clear();
		return;
	}
	static const StringName tickets_sn("_tickets");
	PackedInt64Array tickets = crowd->get(tickets_sn);
	// Only the queued walkers carry pending_retire. Take each one out where it
	// stands (the engine finds it), so the rest keep their order and tickets,
	// as the one-pass compaction did, without reading every person back.
	const bool parallel = tickets.size() == crowd_people.size();
	bool removed = false;
	for (StreetWalker *p : retire_queue) {
		if (!p || !p->pending_retire) continue;
		const Variant who(p);
		for (int64_t i = crowd_people.find(who); i >= 0; i = crowd_people.find(who, i)) {
			crowd_people.remove_at(i);
			if (parallel) tickets.remove_at(i);
			removed = true;
		}
	}
	if (removed && parallel) {
		crowd->set(tickets_sn, tickets);
	}
	for (StreetWalker *p : retire_queue) {
		if (!p) continue;
		p->pending_retire = false;
		crowd_idle.append(p);
	}
	retire_queue.clear();
}

void StreetDeathQueue::flush_motes() {
	if (mote_queue.empty()) return;
	if (blight_field.is_valid() && motes_dice.is_valid()) {
		for (const auto &qm : mote_queue) {
			blight_field->drop_kill(qm.pos, qm.amount, nav_ops, motes_dice);
		}
	}
	mote_queue.clear();
}

void StreetDeathQueue::sync_counters() {
	if (delta_pestilence != 0 || delta_dead != 0 || delta_bones != 0 ||
			delta_infected_add != 0 || delta_infected_sub != 0 || delta_director_bites != 0) {
		const int64_t d_pest = delta_pestilence;
		const int64_t d_bones = delta_bones;
		const int64_t d_dead = delta_dead;
		const int64_t d_inf_add = delta_infected_add;
		const int64_t d_inf_sub = delta_infected_sub;
		const int64_t d_bites = delta_director_bites;
		delta_pestilence = delta_bones = delta_dead = delta_infected_add = delta_infected_sub = delta_director_bites = 0;
		if (Object *d = ObjectDB::get_instance(director_id)) {
			static const StringName pest_sn("pestilence"), bones_sn("bones"), dead_sn("dead_count"),
					inf_sn("infected_count"), bites_sn("bites");
			if (d_pest != 0) d->set(pest_sn, int64_t(d->get(pest_sn)) + d_pest);
			if (d_bones != 0) d->set(bones_sn, int64_t(d->get(bones_sn)) + d_bones);
			if (d_inf_sub != 0 || d_inf_add != 0) {
				d->set(inf_sn, std::max<int64_t>(0, int64_t(d->get(inf_sn)) - d_inf_sub) + d_inf_add);
			}
			if (d_bites != 0) d->set(bites_sn, int64_t(d->get(bites_sn)) + d_bites);
			if (d_dead != 0) {
				const int64_t new_dead = int64_t(d->get(dead_sn)) + d_dead;
				d->set(dead_sn, new_dead);
				known_dead = new_dead;
				if (Object *ef = ObjectDB::get_instance(effects_id)) {
					static const StringName ld_sn("last_dead");
					ef->set(ld_sn, new_dead);
				}
				if (Object *rt = ObjectDB::get_instance(rites_id)) {
					static const StringName rld_sn("_last_dead");
					rt->set(rld_sn, new_dead);
				}
				if (probe_active) {
					if (Object *pr = ObjectDB::get_instance(probe_id)) {
						static const StringName ad_sn("attributed_dead");
						pr->set(ad_sn, new_dead);
					}
				}
			}
		}
	}
	if (delta_arms_bites != 0) {
		const int64_t d_ab = delta_arms_bites;
		delta_arms_bites = 0;
		if (Object *ar = ObjectDB::get_instance(strikes_id)) {
			static const StringName bites_sn("bites");
			ar->set(bites_sn, int64_t(ar->get(bites_sn)) + d_ab);
		}
	}
	if (lead_combat_flag) {
		lead_combat_flag = false;
		if (Object *l = ObjectDB::get_instance(lead_id)) {
			static const StringName qt_sn("quiet_time");
			l->set(qt_sn, 0.0);
		}
	}
	if (pending_repay != 0.0) {
		const double amount = pending_repay;
		pending_repay = 0.0;
		if (Object *v = ObjectDB::get_instance(vigil_id)) {
			static const StringName repay_sn("repay");
			v->call(repay_sn, amount);
		}
	}
	if (lead_killed_flag) {
		lead_killed_flag = false;
		if (Object *l = ObjectDB::get_instance(lead_id)) {
			static const StringName bl_sn("burst_left");
			l->set(bl_sn, 1.5);
		}
	}
	if (chain_dirty) {
		chain_dirty = false;
		if (Object *ch = ObjectDB::get_instance(chain_id)) {
			static const StringName len_sn("length"), lng_sn("longest"), lft_sn("left");
			ch->set(len_sn, chain_length);
			ch->set(lng_sn, chain_longest);
			ch->set(lft_sn, chain_left);
		}
	}
	if (effects_dirty || effects_bite_counter_dirty) {
		const bool ed = effects_dirty;
		const bool ebc = effects_bite_counter_dirty;
		effects_dirty = false;
		effects_bite_counter_dirty = false;
		if (Object *ef = ObjectDB::get_instance(effects_id)) {
			if (ed) {
				static const StringName hb_sn("_human_births"), cd_sn("carrion_deaths");
				ef->set(hb_sn, human_births);
				ef->set(cd_sn, carrion_deaths);
			}
			if (ebc) {
				static const StringName bc_sn("bite_counter");
				ef->set(bc_sn, effects_bite_counter);
			}
		}
	}
	if (any_titan_dirty) {
		any_titan_dirty = false;
		for (auto &ts : titans) {
			if (!ts.dirty) continue;
			ts.dirty = false;
			if (Object *t = ObjectDB::get_instance(ts.id)) {
				static const StringName kills_sn("kills");
				t->set(kills_sn, ts.kills);
			}
		}
	}
	if (delta_lying != 0 || delta_total_bodies != 0) {
		const int64_t dl = delta_lying;
		const int64_t dt = delta_total_bodies;
		delta_lying = delta_total_bodies = 0;
		if (dl != 0) {
			if (Object *b = ObjectDB::get_instance(bodies_id)) {
				static const StringName lying_sn("lying");
				b->set(lying_sn, int64_t(b->get(lying_sn)) + dl);
			}
		}
		if (dt != 0) {
			if (Object *f = ObjectDB::get_instance(figures_id)) {
				static const StringName tb_sn("total_bodies");
				f->set(tb_sn, int64_t(f->get(tb_sn)) + dt);
			}
		}
	}
	if (any_body_end_dirty) {
		any_body_end_dirty = false;
		for (auto &kv : body_roles) {
			if (!kv.value.end_dirty) continue;
			kv.value.end_dirty = false;
			if (Object *b = ObjectDB::get_instance(bodies_id)) {
				static const StringName end_sn("_end");
				Dictionary d = b->get(end_sn);
				d[kv.key] = kv.value.end;
			}
		}
	}
	if (delta_gnaws_least != 0 || delta_gnaws_jolts != 0) {
		const int64_t dgl = delta_gnaws_least;
		const int64_t dgj = delta_gnaws_jolts;
		delta_gnaws_least = delta_gnaws_jolts = 0;
		if (Object *g = ObjectDB::get_instance(gnaws_id)) {
			if (dgl != 0) {
				static const StringName started_sn("started");
				Dictionary st = g->get(started_sn);
				st[2] = int64_t(st[2]) + dgl;
			}
			if (dgj != 0) {
				static const StringName jolts_sn("jolts"), jolt_at_sn("_jolt_at");
				g->set(jolts_sn, int64_t(g->get(jolts_sn)) + dgj);
				g->set(jolt_at_sn, gnaws_jolt_at);
			}
		}
	}
}

void StreetDeathQueue::flush_all() {
	if (!defer_retires) {
		flush_retires();
	}
	flush_motes();
	sync_counters();
}
