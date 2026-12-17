extends Node

const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")

var round_node: Node
var colony: Colony
var lead: Node3D
var director: RoundDirector
var totals := {}
var contagion: Contagion
var fleas: Node
var second := 0.0
var ticks := 0
var last_dead := 0
var carrion_deaths := 0
var _human_births := 0.0
var _death_pups := 0
var _carrion_tide := 0
var _burst := 0.0
var _burst_power := 0.0
var _orchard := false
var _crown := 0.0
var _king := 0.0
var _tide := 0.0
var _chain := 0.0
var _shard := 0.0
var _overbite := 0.0
var _lancet := 0.0
var _flung := 0.0
var _rosary := 0.0
var _runner_evolved := 0.0
var _pox := 0.0
var surge := false
var areas: Array[Dictionary] = []
var bite_counter := 0
var arms := preload("res://scripts/modes/endless/street_arms.gd").new()
## The Colony's Breeds (breeds.gd): their shares of births and what they do.
var breeds := preload("res://scripts/modes/endless/breeds.gd").new()
var wave_cooldown := 0.0
## The Champion's Sword (the Forsworn's Perk, "greatsword"): Surge drags a cut
## down the street the Lead Rat faces. Each cut: {"from", "to", "t", "bit", "next"}.
const SWORD_REACH := 16.0
const SWORD_HALF := 1.2
const SWORD_DRAG := 0.4
const SWORD_BURN := 3.0
const SWORD_BITE := 90.0
const SWORD_FIRE := 12.0
const SWORD_FIRE_EVERY := 0.35
const SWORD_EVERY := 4.0
var sword_cooldown := 0.0
var sword_cuts: Array[Dictionary] = []
var clock := 0.0
var flung_left := 0.0
const AREA_CAP := 64
## Areas that take effect in one physics frame; the rest wait for the next.
const AREA_STEP := 6
## High-reward kills: each person pays more Blight and births than Prey.
const HUMAN_BLIGHT := 2.0
const HUMAN_BIRTH := 0.5
## The Nest's boosts for this Run (nest_upgrades.gd), each exactly neutral at rank 0:
## damage and Infection, weapon and Miasma radii, weapon cooldowns, how long what the
## weapons leave lasts, and one more of each counted thing.
var might := 1.0
var widen := 1.0
var cool := 1.0
var lasting := 1.0
var more := 0
## Seconds between the wounds Recovery heals (0: none), and the time towards the next.
var recovery := 0.0
var recovered := 0.0
var death_queue: StreetDeathQueue


func sync_death_queue() -> void:
	if death_queue == null:
		return
	death_queue.set_effects_state(_human_births, _death_pups, _carrion_tide, carrion_deaths,
		_burst, _burst_power, _orchard, round_node.sources.active("bubo") if round_node and round_node.sources else false,
		_rosary, _runner_evolved, might, lasting, lead.burst_bonus if lead else 0.0)
	death_queue.set_effects_bite_simple(_crown == 0.0 and _king == 0.0 and _tide == 0.0
		and _lancet == 0.0 and _chain == 0.0 and _shard == 0.0 and _overbite == 0.0)
	death_queue.set_effects_bite_params(_crown, _king, _tide, _lancet, _chain, _shard, _overbite, bite_counter)
	if colony:
		death_queue.set_colony_adult_count(colony.adult_count)

func setup(scene: Node, c: Colony, rat: Node3D, d: RoundDirector) -> void:
	round_node = scene
	colony = c
	lead = rat
	director = d
	might = 1.0 + Nest.boost("might")
	widen = 1.0 + Nest.boost("area")
	cool = 1.0 - Nest.boost("cooldown")
	lasting = 1.0 + Nest.boost("duration")
	more = int(Nest.boost("amount"))
	recovery = Nest.recovery_every()
	add_child(arms)
	arms.setup(self)
	add_child(breeds)
	breeds.setup(self, colony, scene.get("crowd"))
	colony.connect("overflow_birth", arms.overflow)
	colony.adult_fell.connect(arms.wyrm.fell)
	d.bite_landed.connect(_bite)
	d.payout.connect(_payout)
	d.house_fallen.connect(_house)
	colony.connect("corpse_finished", _meal)
	colony.connect("fourth_pup_born", _litter)
	colony.changed.connect(_on_colony_changed)
	# The Lead Rat's body from the Nest: whole wounds, a share of its speed, Miasma.
	apply({"lead_health": Nest.boost("max_health")})
	lead.max_speed *= 1.0 + Nest.boost("move_speed")
	lead.armour = Nest.boost("armour")
	lead.miasma_might = might
	lead.miasma_widen = widen
	# Head start and Running Feed from the Nest: neutral at rank 0.
	apply_nest_start()


## Applies the Nest's Starting Brood, Early Hand and Running Feed (neutral at rank 0).
func apply_nest_start() -> void:
	var extra_adults := int(Nest.boost("start_rats"))
	if extra_adults > 0:
		colony.start_adults += extra_adults
	var early_hand := Nest.boost("first_hand")
	if early_hand > 0.0:
		round_node.next_hand = maxf(5.0, float(round_node.FIRST_HAND) - early_hand)
	if Nest.rank("running_feed") > 0:
		lead.feed_on_touch = true

func deepen_miasma(stack: int, change := 1.0) -> void:
	if stack > 1:
		apply({"miasma_radius": 0.5 * change, "miasma_strength": 2 * change, "miasma_interval": -0.10 * change})

func amount(key: String) -> float:
	return float(totals.get(key, 0))

func apply(changes: Dictionary) -> void:
	for key in changes:
		var n := float(changes[key])
		totals[key] = amount(key) + n
		if n > 0.0:
			arms.gain(key)
		match key:
			"death_pups": _death_pups = int(amount(key))
			"carrion_tide": _carrion_tide = int(amount(key))
			"burst": _burst = amount(key)
			"burst_power": _burst_power = amount(key)
			"orchard": _orchard = amount(key) > 0.0
			"crown": _crown = amount(key)
			"king": _king = amount(key)
			"tide": _tide = amount(key)
			"chain": _chain = amount(key)
			"shard": _shard = amount(key)
			"overbite": _overbite = amount(key)
			"lancet": _lancet = amount(key)
			"flung": _flung = amount(key)
			"rosary": _rosary = amount(key)
			"runner_evolved": _runner_evolved = amount(key)
			"pox": _pox = amount(key)
			"glass":
				lead.health = minf(1, lead.health)
				lead.max_health = 1
			"pups_now": birth(int(n))
			"adults_now":
				for i in int(n):
					colony.spawn_adult_at(lead.position)
			"fragile": lead.incoming_damage_scale = 1.0 + amount(key)
			"rat_speed": lead.max_speed += n
			"stride", "quiet_bonus", "burst_bonus": lead.set(key, amount(key))
			"lead_health":
				if not amount("glass"):
					lead.max_health += n
					lead.health += n
			"rat_health", "pup_health":
				colony.set(key, colony.get(key) + n)
				var sim: ColonySim = colony.sim
				for id in sim.rat_ids():
					if sim.rat_is_pup(id) == (key == "pup_health"):
						sim.set_rat_hp(id, sim.rat_hp(id) + n)
			"miasma_unlocked": lead.miasma_unlocked = amount(key) > 0
			"feed_on_touch": lead.feed_on_touch = true
			"miasma_radius", "miasma_strength": lead.set(key, lead.get(key) + n)
			"miasma_interval": lead.miasma_interval = maxf(0.35, lead.miasma_interval + n)
			"pup_maturity":
				var old_duration := colony.pup_maturity
				colony.pup_maturity = maxf(1.0, 7.5 + amount(key))
				var sim: ColonySim = colony.sim
				for id in sim.rat_ids():
					if sim.rat_is_pup(id):
						sim.set_rat_maturity(id, sim.rat_maturity(id) * colony.pup_maturity / old_duration)
			"pups_feed": colony.set("pups_feed", amount(key) > 0)
			"breed_cooldown": colony.breed_cooldown = 0.5 + amount(key)
			"feed_time": colony.feed_time = maxf(0.15, 0.75 + amount(key))
			"surge_radius", "extra_pups_per_feed": colony.set(key, colony.get(key) + n)
			"colony_feed": colony.colony_feed = true
			"pup_shelter": colony.pup_shelter = true
			"breed_bloater", "breed_bearer", "breed_brute", "breed_runner": breeds.take_stacks()
			"swollen", "black_fog", "kings", "lightning": breeds.awaken(key)
			"contagion":
				if not contagion:
					contagion = Contagion.new()
					contagion.forced = true
					add_child(contagion)
				contagion.chance = minf(0.9, 0.18 * amount(key))
				contagion.radius = 2.5
				contagion.interval = 1.0
			"fleas":
				fleas = preload("res://scripts/game/fleas.gd").new()
				fleas.colony = colony
				add_child(fleas)
			"flea_radius": fleas.radius += n
			"flea_chance": fleas.chance += n
			"piper": round_node.crowd.thickness += n
			"scrap_radius":
				for item in get_tree().get_nodes_in_group("scraps"):
					item.pickup_radius += n
	colony.set_bite_stats(1.6 + amount("bite_range"), maxf(0.25, 1.2 + amount("bite_cooldown")), (round_node.bite_chunk() + amount("bite_chunk")) * might, 0.5 + amount("breaker") * 0.6)
	sync_death_queue()
	if arms:
		arms.sync_death_queue()

func birth(count: int, pos := Vector3.INF) -> void:
	var measured_at := Time.get_ticks_usec() if PerfCounters.on else 0
	for i in count:
		colony.spawn_pup(pos if pos.is_finite() else lead.position)
	if PerfCounters.on:
		PerfCounters.add(&"birth_us", Time.get_ticks_usec() - measured_at)
		PerfCounters.add(&"birth_calls", 1000)

func _on_colony_changed() -> void:
	if death_queue:
		death_queue.set_colony_adult_count(colony.adult_count)

func _on_tide_bite_native(pos: Vector3) -> void:
	if colony.spawn_adult_at(pos) >= 0 and amount("jaw"):
		_queue_area({"pos": pos, "radius": 7, "power": 80, "life": 1, "ring": true, "form": "rat_wheel"})

func _bite(target: Node3D, chunk: float) -> void:
	if arms.cause.is_empty():
		lead.combat()
	var bonus := mini(colony.adult_count, 200) * 0.012 * _crown if _crown != 0.0 else 0.0
	if _king != 0.0 and target.position.distance_squared_to(lead.position) < 25.0:
		bonus += 1.0
	if bonus != 0.0:
		var infection := arms.infection_of(target)
		infection.catch_plague(0, chunk * bonus / maxf(0.01, infection.gain_multiplier))
	arms.on_bite(target, chunk)
	if _tide != 0.0:
		bite_counter += 1
		if bite_counter >= 18 / _tide:
			bite_counter = 0
			if colony.spawn_adult_at(target.position) >= 0 and amount("jaw"):
				_queue_area({"pos": target.position, "radius": 7, "power": 80, "life": 1, "ring": true, "form": "rat_wheel"})
		if death_queue:
			death_queue.set_effects_bite_counter(bite_counter)

func _queue_area(area: Dictionary) -> void:
	arms.targets.queue_area_dict(area, int(arms.depth), clock, might, lasting)

func _payout(_kind: String, _n: int, pos: Vector3) -> void:
	var measured_at := Time.get_ticks_usec() if PerfCounters.on else 0
	_payout_now(_kind, _n, pos)
	if PerfCounters.on:
		PerfCounters.add(&"payout_us", Time.get_ticks_usec() - measured_at)
		PerfCounters.add(&"payout_calls", 1000)

func _payout_now(_kind: String, _n: int, pos: Vector3) -> void:
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	if director.dead_count == last_dead:
		return
	var delta_dead := director.dead_count - last_dead
	last_dead = director.dead_count
	round_node.motes.drop(pos, float(delta_dead) * HUMAN_BLIGHT)
	round_node.finds.on_death(pos, delta_dead)
	lead.fed_or_killed()
	round_node.chain.add()
	arms.on_death(pos)
	_human_births += float(delta_dead) * HUMAN_BIRTH
	while _human_births >= 1.0:
		_human_births -= 1.0
		birth(1, pos)
	if _death_pups > 0:
		birth(_death_pups, pos)
	if _carrion_tide > 0:
		carrion_deaths += 1
		if carrion_deaths >= 4 - _carrion_tide:
			carrion_deaths = 0
			birth(1, pos)
	# Funeral Bell can strengthen the burst, never start one on its own
	# (including while the Great Bubo sleeps or after renouncing it).
	if _burst != 0.0 and round_node.sources.active("bubo"):
		# Queue bursts so neighbouring deaths cannot recurse inside a Bite.
		_queue_area({"pos": pos, "radius": 2.0 + _burst, "power": _burst_power,
			"burst": true, "life": 3 if _orchard else 1, "spread": 1 if _orchard else 0, "cloud": _orchard, "form": "great_bubo"})
	sync_death_queue()

## A Chain of deaths reached a tier: births, and the weapons keep a little of it.
func chain_tier(tier: int, first: bool) -> void:
	birth(3 * tier)
	arms.fury += 2 if first else 0
	if amount("tally"):
		for i in 2 + tier:
			if i % 2 == 0:
				arms.graves.dig(lead.position, 16.0, 60 * tier * arms.scale_damage(), 1)
			else:
				arms._launch("pup", lead.position, 60 * tier * arms.scale_damage(), 1)
		pulse(lead.position, 6 + tier, 12 * tier * might)
		InkEffects.play(get_tree(), &"endless_wave", lead.position, Vector3.ZERO, 6 + tier)

## A body thrown by a blow lands on somebody.
func flung(pos: Vector3) -> void:
	if flung_left > 0.0:
		return
	flung_left = 0.02
	arms.depth = 2
	arms._sweep(pos, 1.8 + 0.4 * amount("flung"), 55 * amount("flung") * arms.scale_damage(), "flung", 2, 4.0)
	arms.depth = 0

func _house(house: Node3D) -> void:
	if arms.houses.can_fell(house) and not house.has_meta("wrapped"):
		arms.houses.fell(house)
	if amount("cloud"):
		_queue_area({"pos": house.door_position, "radius": 6, "power": 10 * amount("cloud"), "life": 12, "cloud": true})

func _litter(pos: Vector3) -> void:
	if amount("fuse"):
		arms.enqueue("pup", pos, 36 * arms.scale_damage(), arms.depth + 1)
	if amount("firstborn"):
		colony.spawn_adult_at(pos)
	if amount("litter_pulse") > 0:
		_queue_area({"pos": pos, "radius": 4.0, "power": 18 * amount("litter_pulse"), "life": 1, "litter": true})

func _meal(pos: Vector3) -> void:
	lead.fed_or_killed()
	if amount("marrow"):
		lead.health = minf(lead.max_health, lead.health + 2.0)
		birth(4, pos)
	if amount("burrow"):
		for i in 3:
			colony.spawn_adult_at(pos)
	if amount("corpse"):
		InkEffects.play(get_tree(), &"bubo_burst", pos, Vector3.ZERO, 4 + amount("corpse"))
		pulse(pos, 4 + amount("corpse"), 32 * amount("corpse") * might)
	colony.frenzy_left = maxf(colony.frenzy_left, 3 * amount("frenzy"))

func pulse(pos: Vector3, radius: float, power: float, rate := 0.0) -> bool:
	var measured_at := Time.get_ticks_usec() if PerfCounters.on else 0
	var reached: bool = arms.targets.pulse(pos, radius, power, rate)
	if PerfCounters.on:
		PerfCounters.add(&"pulse_us", Time.get_ticks_usec() - measured_at)
		PerfCounters.add(&"pulse_calls", 1000)
		PerfCounters.add(&"pulse_hits", arms.targets.pulse_hits() * 1000)
	return reached

## The Champion's Sword: a greatsword cut dragged from the Lead Rat down the street
## it faces, stopped by a wall or hedge; returns the cut.
func drag_sword() -> Dictionary:
	var way := colony.surge_heading()
	way.y = 0.0
	way = way.normalized() if way.length_squared() > 0.01 else Vector3.FORWARD
	var from := lead.position + way * 0.8
	from.y = 0.0
	var reach := 0.0
	var nav: NavField = colony.nav
	while reach < SWORD_REACH:
		var p := from + way * (reach + 0.5)
		if nav != null and nav.is_blocked_xy(p.x, p.z):
			break
		reach += 0.5
	var cut := {"from": from, "to": from + way * reach, "way": way, "t": 0.0, "bit": {}, "next": SWORD_DRAG}
	sword_cuts.append(cut)
	InkEffects.play(get_tree(), &"stomp", from)
	GameFeel.shake_camera(get_tree(), 0.22)
	return cut


## Whether `p` lies on the cut as far as it has been dragged.
static func on_sword_cut(cut: Dictionary, p: Vector3, head := 1.0, half_width := SWORD_HALF) -> bool:
	var a: Vector3 = cut["from"]
	var b: Vector3 = (cut["from"] as Vector3).lerp(cut["to"], clampf(head, 0.0, 1.0))
	var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z))
	return q.distance_to(Vector2(p.x, p.z)) <= half_width


## The Sword's burning line, also used by hellfire. Sweeping lines share the
## same record of whom they hit, so the overlapping parts burn only once.
func burn_line(cut: Dictionary, power: float, half_width := SWORD_HALF, hit := {}) -> void:
	var a: Vector3 = cut.from
	var b: Vector3 = cut.to
	for p in arms.around((a + b) * 0.5, a.distance_to(b) * 0.5 + half_width + 0.5):
		if not is_instance_valid(p) or not p.is_in_group("townsfolk") or hit.has(p):
			continue
		if on_sword_cut(cut, p.position, 1.0, half_width):
			var infection := arms.infection_of(p)
			if infection and not infection.is_dead():
				hit[p] = true
				infection.catch_plague(0.0, power * might)


func _step_sword_cuts(delta: float) -> void:
	for i in range(sword_cuts.size() - 1, -1, -1):
		var cut := sword_cuts[i]
		var t: float = float(cut["t"]) + delta
		cut["t"] = t
		var a: Vector3 = cut["from"]
		var b: Vector3 = cut["to"]
		var mid := (a + b) * 0.5
		var r := a.distance_to(b) * 0.5 + SWORD_HALF + 0.5
		if t <= SWORD_DRAG + delta:
			# Dragged: everyone the blade passes is bitten hard, once.
			var head := t / SWORD_DRAG
			var bit: Dictionary = cut["bit"]
			for p in arms.around(mid, r):
				if not is_instance_valid(p) or not p.is_in_group("townsfolk") or bit.has(p.get_instance_id()):
					continue
				if on_sword_cut(cut, p.position, head):
					bit[p.get_instance_id()] = true
					var infection := arms.infection_of(p)
					if infection and not infection.is_dead():
						infection.catch_plague(0.0, SWORD_BITE * might)
			if DisplayServer.get_name() != "headless":
				InkEffects.play(get_tree(), &"flame", a.lerp(b, clampf(head, 0.0, 1.0)) + Vector3.UP * 0.3, cut["way"], 1.0)
		elif t >= float(cut["next"]):
			# Then the line burns, biting again whoever stands in it.
			cut["next"] = t + SWORD_FIRE_EVERY
			burn_line(cut, SWORD_FIRE)
		if t > SWORD_DRAG + SWORD_BURN:
			sword_cuts.remove_at(i)


# Index each person into the cells from which a Pup could reach them.
# An individual Pup only needs one lookup even when the Colony fills the street.
func _pup_bites() -> void:
	const REACH := 1.5
	var prey := {}
	for person: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		var point := Vector2(person.position.x, person.position.z)
		var low := Vector2i(((point - Vector2.ONE * REACH) / REACH).floor())
		var high := Vector2i(((point + Vector2.ONE * REACH) / REACH).floor())
		for x in range(low.x, high.x + 1):
			for y in range(low.y, high.y + 1):
				var cell := Vector2i(x, y)
				if not prey.has(cell):
					prey[cell] = []
				prey[cell].append(person)
	for pup: Vector3 in colony.sim.rat_positions(true):
		var point := Vector2(pup.x, pup.z)
		var cell := Vector2i((point / REACH).floor())
		if prey.has(cell):
			for person: Node3D in prey[cell]:
				var inf := person.get_node_or_null("Infection") as InfectionComponent
				if inf and not inf.is_dead() and point.distance_squared_to(Vector2(person.position.x, person.position.z)) <= REACH * REACH:
					inf.bite(3.0 * amount("milk") * might, 0.0)
					break

func _physics_process(delta: float) -> void:
	wave_cooldown = maxf(0.0, wave_cooldown - delta)
	flung_left -= delta
	clock += delta
	if death_queue:
		death_queue.set_effects_clock(clock)
	_tick_areas()
	if lead.surging and amount("wave") and wave_cooldown <= 0.0:
		if not surge or amount("drum"):
			wave_cooldown = (1.5 if amount("drum") else 3.0) * cool
			var radius := 6 + amount("wave") + 3 * amount("drum")
			InkEffects.play(get_tree(), &"endless_wave", lead.position, Vector3.ZERO, radius)
			pulse(lead.position, radius, 24 * amount("wave") * might)
	sword_cooldown = maxf(0.0, sword_cooldown - delta)
	if lead.surging and not surge and amount("greatsword") and sword_cooldown <= 0.0:
		sword_cooldown = SWORD_EVERY * cool
		drag_sword()
	if not sword_cuts.is_empty():
		_step_sword_cuts(delta)
	if amount("wyrm"):
		arms.wyrm.tick(delta)
	if amount("rider"):
		arms.rider.tick(delta, lead.surging and not surge)
	surge = lead.surging
	second += delta
	if second < 1.0:
		return
	second -= 1.0
	# A hunter left outside the streamed neighbourhood re-enters at a street opening.
	for hunter in get_tree().get_nodes_in_group("exterminator"):
		if not hunter.get_node("Infection").is_dead() and hunter.position.distance_to(lead.position) > 65:
			var ahead: Vector3 = lead.position + colony.heading * 36
			var entry: Vector3 = round_node._spawner.farthest_gate()
			for gate: Vector3 in round_node._spawner.gates():
				if gate.distance_to(lead.position) > 26 and gate.distance_squared_to(ahead) < entry.distance_squared_to(ahead):
					entry = gate
			hunter.position = entry
	ticks += 1
	if director.elapsed < round_node.RIPE_SECONDS + 1.0:
		apply({})
	if amount("echo") and ticks % 2 == 0:
		_queue_area({"pos": lead.position, "radius": 5, "power": 28, "life": 3, "cloud": true, "mend": true, "form": "drowned"})
	lead.health = minf(lead.max_health, lead.health + 0.14 * amount("regen"))
	# The Nest's Recovery: a whole wound closes after its seconds spent wounded.
	if recovery > 0.0:
		recovered = recovered + 1.0 if lead.health < lead.max_health and not lead.is_dead else 0.0
		if recovered >= recovery:
			recovered = 0.0
			lead.health = minf(lead.max_health, lead.health + 1.0)
	if amount("brood") and ticks % 2 == 0:
		birth(int(amount("brood")))
	if amount("black") and ticks % 10 == 0:
		InkEffects.play(get_tree(), &"miasma_pulse", lead.position, Vector3.ZERO, 15, 0.65)
		pulse(lead.position, 15, 40 * amount("black") * might)
	if amount("wisp"):
		InkEffects.play(get_tree(), &"house_miasma", lead.position, Vector3.ZERO, 3.5)
		pulse(lead.position, 3.5, 2 * might, amount("wisp") * might)
	if amount("milk") and colony.pup_count:
		_pup_bites()
	if amount("trail"):
		for pos in colony.sample_adult_positions(4):
			InkEffects.play(get_tree(), &"endless_seep", pos, Vector3.ZERO, 1.8, 3)
			_queue_area({"pos": pos, "radius": 1.8, "power": 3 * amount("trail"), "life": 3})
	if surge and amount("wake"):
		InkEffects.play(get_tree(), &"endless_seep", lead.position, Vector3.ZERO, 2.0, 4)
		_queue_area({"pos": lead.position, "radius": 2.0, "power": 10 * amount("wake"), "life": 4, "spread": 1.5})

func _tick_areas() -> void:
	if arms.targets.areas_count() == 0:
		return
	var totals := arms.targets.tick_areas_native(self, lead, clock, AREA_STEP, PerfCounters.on)
	if PerfCounters.on:
		PerfCounters.add(&"pulse_us", totals[0])
		PerfCounters.add(&"pulse_calls", totals[1] * 1000)
		PerfCounters.add(&"pulse_hits", totals[2] * 1000)


func _area_marks_native(pos: Vector3, radius: float, flags: int) -> void:
	if flags & 1:
		InkEffects.play(get_tree(), &"endless_rupture", pos, Vector3.ZERO, radius)
	if flags & 2:
		InkEffects.play(get_tree(), &"endless_litter", pos, Vector3.ZERO, radius)
	if flags & 4:
		InkEffects.play(get_tree(), &"endless_wave", pos, Vector3.ZERO, radius)
	if flags & 8:
		InkEffects.play(get_tree(), &"house_miasma", pos, Vector3.ZERO, radius)


# Printed immediately before the pulse, including the first burst only once.
func _area_marks(area: Dictionary) -> void:
	if area.erase("burst"):
		InkEffects.play(get_tree(), &"endless_rupture", area.pos, Vector3.ZERO, area.radius)
	if area.get("litter", false):
		InkEffects.play(get_tree(), &"endless_litter", area.pos, Vector3.ZERO, area.radius)
	if area.get("ring", false):
		InkEffects.play(get_tree(), &"endless_wave", area.pos, Vector3.ZERO, area.radius)
	if area.get("cloud", false):
		InkEffects.play(get_tree(), &"house_miasma", area.pos, Vector3.ZERO, area.radius)
