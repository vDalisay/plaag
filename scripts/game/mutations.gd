## The Evolve / Strain Mutation catalog & draft roller (Astro Prospector-inspired
## between-Round power-up shop). Mutations are Outbreak-scoped (active for the
## next Round; cleared when the Round finishes unless locked via the Chronic Strain
## Keystone), allowing wildly impactful, rule-bending effects without breaking the
## permanent Upgrade Tree economy.
class_name Mutations
extends RefCounted

const MAX_ACTIVE := 3
const OFFER_COUNT := 3
const BASE_REROLL_P := 3
const REROLL_STEP_P := 2

const TIER_COLORS := {
	"common": Color(0.24, 0.20, 0.16),
	"virulent": Color(0.68, 0.14, 0.10),
	"eldritch": Color(0.76, 0.50, 0.12),
}

const CATALOG: Array[Dictionary] = [
	# ---- Timer Mutations ----
	{
		"id": "blood_clock",
		"title": "Blood Clock",
		"tier": "common",
		"category": "timer",
		"icon": "hourglass",
		"cost_p": 4,
		"cost_b": 1,
		"short": "+1.5s to the Bell on every death (max +40s).",
		"effects": {"death_time_bonus": 1.5, "death_time_cap": 40.0},
	},
	{
		"id": "st_vitus",
		"title": "Feast of St. Vitus",
		"tier": "virulent",
		"category": "timer",
		"icon": "skull",
		"cost_p": 7,
		"cost_b": 3,
		"short": "Bell ticks at 35% speed while Gorging on corpses.",
		"effects": {"gorge_timer_scale": 0.35},
	},
	{
		"id": "toll_breaker",
		"title": "Toll Breaker",
		"tier": "virulent",
		"category": "timer",
		"icon": "house",
		"cost_p": 8,
		"cost_b": 4,
		"short": "Fallen Houses add +6s and heal 1 Lead Rat hit.",
		"effects": {"house_time_bonus": 6.0, "house_heal": 1.0},
	},
	{
		"id": "dread_silence",
		"title": "Dread Silence",
		"tier": "eldritch",
		"category": "timer",
		"icon": "hourglass",
		"cost_p": 12,
		"cost_b": 6,
		"short": "Breaking a Boss's Cleanse freezes the Bell for 10s.",
		"effects": {"cleanse_break_freeze": 10.0},
	},
	# ---- Swarm Mutations ----
	{
		"id": "bursting_womb",
		"title": "Bursting Womb",
		"tier": "common",
		"category": "swarm",
		"icon": "pup",
		"cost_p": 5,
		"cost_b": 1,
		"short": "+2 extra Pups erupt from every corpse Feed.",
		"effects": {"extra_pups_per_feed": 2.0},
	},
	{
		"id": "feral_sprint",
		"title": "Feral Sprint",
		"tier": "common",
		"category": "swarm",
		"icon": "rat",
		"cost_p": 5,
		"cost_b": 2,
		"short": "Pups mature 50% faster; Colony moves +20% faster.",
		"effects": {"pup_maturity_mult": 0.5, "speed_mult": 1.2},
	},
	{
		"id": "tide_of_teeth",
		"title": "Tide of Teeth",
		"tier": "virulent",
		"category": "swarm",
		"icon": "rat",
		"cost_p": 9,
		"cost_b": 4,
		"short": "Every 10th Colony Bite spawns a fresh Adult rat.",
		"effects": {"bites_per_spawn": 10.0},
	},
	{
		"id": "rat_kings_crown",
		"title": "Rat King's Crown",
		"tier": "eldritch",
		"category": "swarm",
		"icon": "rat",
		"cost_p": 14,
		"cost_b": 7,
		"short": "Bite power scales +1% per 10 living rats.",
		"effects": {"swarm_bite_scale": 0.001},
	},
	# ---- Plague Mutations ----
	{
		"id": "miasma_trail",
		"title": "Miasma Trail",
		"tier": "common",
		"category": "plague",
		"icon": "pestilence",
		"cost_p": 5,
		"cost_b": 2,
		"short": "Lead Rat trails crimson miasma tainting nearby folk.",
		"effects": {"miasma_radius": 2.8},
	},
	{
		"id": "black_boils",
		"title": "Black Boils",
		"tier": "virulent",
		"category": "plague",
		"icon": "pestilence",
		"cost_p": 8,
		"cost_b": 4,
		"short": "Dying victims violently splash +35% Infection in 4u.",
		"effects": {"boil_burst_radius": 4.0, "boil_burst_amount": 35.0},
	},
	{
		"id": "cursed_fleas",
		"title": "Cursed Fleas",
		"tier": "virulent",
		"category": "plague",
		"icon": "pestilence",
		"cost_p": 8,
		"cost_b": 3,
		"short": "Fleas deal 2x Infection and spread much wider.",
		"effects": {"flea_mult": 2.0, "flea_radius_bonus": 1.2},
	},
	{
		"id": "crimson_harvest",
		"title": "Crimson Harvest",
		"tier": "eldritch",
		"category": "plague",
		"icon": "bones",
		"cost_p": 10,
		"cost_b": 5,
		"short": "+50% Pestilence & Bones; Vigilance rises 30% faster.",
		"effects": {"payout_mult": 1.5, "vigilance_mult": 1.3},
	},
	# ---- Combat Mutations ----
	{
		"id": "iron_pelt",
		"title": "Iron Pelt",
		"tier": "common",
		"category": "combat",
		"icon": "shield",
		"cost_p": 4,
		"cost_b": 2,
		"short": "Lead Rat gains +2 max hits & longer grace frames.",
		"effects": {"bonus_hits": 2.0, "bonus_invuln": 0.4},
	},
	{
		"id": "vampiric_gnaw",
		"title": "Vampiric Gnaw",
		"tier": "virulent",
		"category": "combat",
		"icon": "pestilence",
		"cost_p": 9,
		"cost_b": 4,
		"short": "Lead Bite cleaves +2 targets; heals 1 hit per 15 deaths.",
		"effects": {"lead_cleave": 2.0, "deaths_per_heal": 15.0},
	},
	{
		"id": "ravenous_frenzy",
		"title": "Ravenous Frenzy",
		"tier": "virulent",
		"category": "combat",
		"icon": "bones",
		"cost_p": 8,
		"cost_b": 3,
		"short": "Devouring a corpse gives +40% speed & Bite rate for 5s.",
		"effects": {"frenzy_duration": 5.0, "frenzy_mult": 1.4},
	},
	{
		"id": "cleanse_breaker",
		"title": "Cleanse Breaker",
		"tier": "eldritch",
		"category": "combat",
		"icon": "skull",
		"cost_p": 12,
		"cost_b": 6,
		"short": "Colony Bites apply 2x Cleanse pressure vs Exterminators.",
		"effects": {"cleanse_pressure_mult": 2.0},
	},
]


static func get_def(id: String) -> Dictionary:
	for d in CATALOG:
		if str(d["id"]) == id:
			return d
	return {}


static func all_ids() -> Array[String]:
	var out: Array[String] = []
	for d in CATALOG:
		out.append(str(d["id"]))
	return out


## Rolls `count` unique mutation ids weighted by tier and progression.
static func roll_offers(count: int, exclude: Array[String], rounds_played: int, rng: RandomNumberGenerator) -> Array[String]:
	var pool: Array[Dictionary] = []
	for d in CATALOG:
		if not exclude.has(str(d["id"])):
			pool.append(d)
	var out: Array[String] = []
	var n := mini(count, pool.size())
	var vir_w := lerpf(0.75, 1.35, clampf(float(rounds_played) / 6.0, 0.0, 1.0))
	var eld_w := lerpf(0.25, 0.95, clampf(float(rounds_played) / 8.0, 0.0, 1.0))
	for _k in n:
		var total := 0.0
		var weights: Array[float] = []
		for d in pool:
			var w := 1.0
			match str(d["tier"]):
				"virulent":
					w = vir_w
				"eldritch":
					w = eld_w
			weights.append(w)
			total += w
		var pick := rng.randf() * total
		var chosen := pool.size() - 1
		for i in pool.size():
			pick -= weights[i]
			if pick <= 0.0:
				chosen = i
				break
		out.append(str(pool[chosen]["id"]))
		pool.remove_at(chosen)
	return out
