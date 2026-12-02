extends Node

const InkEffects := preload("res://scripts/vfx/vfx.gd")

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
var surge := false
var areas: Array[Dictionary] = []
var bite_counter := 0
var chain_cells := {}
var chain_refresh := 0.0
const CHAIN_REACH := 4.0
var wave_cooldown := 0.0
const AREA_CAP := 48

func setup(scene: Node, c: Colony, rat: Node3D, d: RoundDirector) -> void:
	round_node = scene
	colony = c
	lead = rat
	director = d
	d.bite_landed.connect(_bite)
	d.payout.connect(_payout)
	d.house_fallen.connect(_house)
	colony.connect("corpse_finished", _meal)
	colony.connect("fourth_pup_born", _litter)
	apply({"lead_health": 2 * scene.rank_of("health"), "bite_cooldown":-0.08 * scene.rank_of("bite"), "rat_speed": 0.25 * scene.rank_of("speed")})

func deepen_miasma(stack: int) -> void:
	if stack > 1:
		apply({"miasma_radius": 0.5, "miasma_strength": 2, "miasma_interval":-0.10})

func amount(key: String) -> float:
	return float(totals.get(key, 0))

func apply(changes: Dictionary) -> void:
	for key in changes:
		var n := float(changes[key])
		totals[key] = amount(key) + n
		match key:
			"pups_now": birth(int(n))
			"adults_now":
				for i in int(n):
					colony.spawn_adult_at(lead.position)
			"fragile": lead.incoming_damage_scale = 1.0 + amount(key)
			"rat_speed": lead.max_speed += n
			"lead_health":
				lead.max_health += n
				lead.health += n
			"rat_health", "pup_health":
				colony.set(key, colony.get(key) + n)
				var sim: ColonySim = colony.sim
				for id in sim.rat_ids():
					if sim.rat_is_pup(id) == (key == "pup_health"):
						sim.set_rat_hp(id, sim.rat_hp(id) + n)
			"miasma_unlocked", "feed_on_touch": lead.set(key, true)
			"miasma_radius", "miasma_strength": lead.set(key, lead.get(key) + n)
			"miasma_interval": lead.miasma_interval = maxf(0.35, lead.miasma_interval + n)
			"pup_maturity":
				var old_duration := colony.pup_maturity
				colony.pup_maturity += n
				var sim: ColonySim = colony.sim
				for id in sim.rat_ids():
					if sim.rat_is_pup(id):
						sim.set_rat_maturity(id, sim.rat_maturity(id) * colony.pup_maturity / old_duration)
			"surge_radius", "extra_pups_per_feed", "feed_time": colony.set(key, colony.get(key) + n)
			"colony_feed": colony.colony_feed = true
			"pup_shelter": colony.pup_shelter = true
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
			"scrap_radius":
				for item in get_tree().get_nodes_in_group("scraps"):
					item.pickup_radius += n
	colony.set_bite_stats(1.6 + amount("bite_range"), maxf(0.25, 1.2 + amount("bite_cooldown")), 15 + amount("bite_chunk"), 0.5 + amount("breaker") * 0.6)

func birth(count: int, pos := Vector3.INF) -> void:
	for i in count:
		colony.spawn_pup(pos if pos.is_finite() else lead.position)

func _bite(target: Node3D, chunk: float) -> void:
	var infection := target.get_node("Infection") as InfectionComponent
	var bonus := mini(colony.adult_count, 200) * 0.012 * amount("crown")
	if amount("king") and target.position.distance_to(lead.position) < 5:
		bonus += 1
	if bonus:
		infection.catch_plague(0, chunk * bonus / maxf(0.01, infection.gain_multiplier))
	if amount("chain"):
		_chain_bite(target, chunk * 0.35 * amount("chain"))
	if amount("tide"):
		bite_counter += 1
		if bite_counter >= 18 / amount("tide"):
			bite_counter = 0
			if colony.spawn_adult_at(target.position) >= 0 and amount("jaw"):
				_queue_area({"pos": target.position, "radius": 7, "power": 80, "life": 1, "ring": true})

# Streamed chunks can retire between grid updates. Recheck life and distance on use.
func _chain_bite(target: Node3D, power: float) -> void:
	var cell := Vector2i((Vector2(target.position.x, target.position.z) / CHAIN_REACH).floor())
	for x in range(cell.x - 1, cell.x + 2):
		for z in range(cell.y - 1, cell.y + 2):
			for other in chain_cells.get(Vector2i(x, z), []):
				if not is_instance_valid(other) or other == target or target.position.distance_squared_to(other.position) > CHAIN_REACH * CHAIN_REACH:
					continue
				var infection := other.get_node_or_null("Infection") as InfectionComponent
				if infection and not infection.is_dead():
					infection.catch_plague(0, power)
					return

func _index_chain_targets() -> void:
	chain_cells.clear()
	for person: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		var cell := Vector2i((Vector2(person.position.x, person.position.z) / CHAIN_REACH).floor())
		if not chain_cells.has(cell):
			chain_cells[cell] = []
		chain_cells[cell].append(person)

func _queue_area(area: Dictionary) -> void:
	if areas.size() < AREA_CAP:
		areas.append(area)

func _payout(_kind: String, _n: int, pos: Vector3) -> void:
	if director.dead_count == last_dead:
		return
	last_dead = director.dead_count
	birth(int(amount("death_pups")), pos)
	if amount("carrion_tide"):
		carrion_deaths += 1
		if carrion_deaths >= 4 - int(amount("carrion_tide")):
			carrion_deaths = 0
			birth(1, pos)
	if amount("burst"):
		# Queue bursts so neighbouring deaths cannot recurse inside a Bite.
		var orchard := amount("orchard") > 0
		_queue_area({"pos": pos, "radius": 2.0 + amount("burst"), "power": amount("burst_power"),
			"burst": true, "life": 3 if orchard else 1, "spread": 1 if orchard else 0, "cloud": orchard})

func _house(house: Node3D) -> void:
	if amount("cloud"):
		_queue_area({"pos": house.door_position, "radius": 6, "power": 10 * amount("cloud"), "life": 12, "cloud": true})

func _litter(pos: Vector3) -> void:
	if amount("firstborn"):
		colony.spawn_adult_at(pos)
	if amount("litter_pulse") > 0:
		_queue_area({"pos": pos, "radius": 4.0, "power": 18 * amount("litter_pulse"), "life": 1, "litter": true})

func _meal(pos: Vector3) -> void:
	if amount("marrow"):
		lead.health = minf(lead.max_health, lead.health + 2.0)
		birth(4, pos)
	if amount("burrow"):
		for i in 3:
			colony.spawn_adult_at(pos)
	if amount("corpse"):
		InkEffects.play(get_tree(), &"bubo_burst", pos, Vector3.ZERO, 3.0)
		pulse(pos, 4 + amount("corpse"), 32 * amount("corpse"))
	colony.frenzy_left = maxf(colony.frenzy_left, 3 * amount("frenzy"))

func pulse(pos: Vector3, radius: float, power: float, rate := 0.0) -> bool:
	var reached := false
	for p in get_tree().get_nodes_in_group("townsfolk"):
		if p.position.distance_squared_to(pos) <= radius * radius:
			var infection := p.get_node_or_null("Infection") as InfectionComponent
			if infection and not infection.is_dead():
				reached = true
				infection.catch_plague(rate, power)
	return reached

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
					inf.bite(3.0 * amount("milk"), 0.0)
					break

func _physics_process(delta: float) -> void:
	if amount("chain"):
		chain_refresh -= delta
		if chain_refresh <= 0.0:
			_index_chain_targets()
			chain_refresh = 0.25
	wave_cooldown = maxf(0.0, wave_cooldown - delta)
	if lead.surging and amount("wave") and wave_cooldown <= 0.0:
		if not surge or amount("drum"):
			wave_cooldown = 1.5 if amount("drum") else 3.0
			var radius := 6 + amount("wave") + 3 * amount("drum")
			InkEffects.play(get_tree(), &"endless_wave", lead.position, Vector3.ZERO, radius)
			pulse(lead.position, radius, 24 * amount("wave"))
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
	if amount("echo") and ticks % 2 == 0:
		_queue_area({"pos": lead.position, "radius": 5, "power": 28, "life": 3, "cloud": true, "mend": true})
	lead.health = minf(lead.max_health, lead.health + 0.14 * amount("regen"))
	if amount("brood") and ticks % 2 == 0:
		birth(int(amount("brood")))
	if amount("black") and ticks % 10 == 0:
		InkEffects.play(get_tree(), &"miasma_pulse", lead.position, Vector3.ZERO, 15, 0.65)
		pulse(lead.position, 15, 40 * amount("black"))
	if amount("wisp"):
		InkEffects.play(get_tree(), &"house_miasma", lead.position + Vector3.UP * 0.4)
		pulse(lead.position, 3.5, 2, amount("wisp"))
	if amount("milk") and colony.pup_count:
		_pup_bites()
	if amount("trail"):
		for pos in colony.sample_adult_positions(4):
			InkEffects.mark(get_tree(), &"blot", pos, 0, 0.7, 3)
			_queue_area({"pos": pos, "radius": 1.8, "power": 3 * amount("trail"), "life": 3})
	if surge and amount("wake"):
		InkEffects.mark(get_tree(), &"blot", lead.position, 0, 1.2, 4)
		_queue_area({"pos": lead.position, "radius": 2.0, "power": 10 * amount("wake"), "life": 4, "spread": 1.5})
	for i in range(areas.size() - 1, -1, -1):
		var area := areas[i]
		if area.erase("burst"):
			InkEffects.play(get_tree(), &"endless_rupture", area.pos)
		if area.get("litter", false):
			InkEffects.play(get_tree(), &"endless_litter", area.pos)
		if area.get("ring", false):
			InkEffects.play(get_tree(), &"endless_wave", area.pos, Vector3.ZERO, area.radius)
		if area.get("cloud", false):
			InkEffects.play(get_tree(), &"house_miasma", area.pos)
		var reached := pulse(area.pos, area.radius, area.power)
		if reached and area.erase("mend") and not lead.is_dead:
			lead.health = minf(lead.max_health, lead.health + 1.0)
		area.radius += float(area.get("spread", 0))
		area.life -= 1
		if area.life <= 0:
			areas.remove_at(i)
