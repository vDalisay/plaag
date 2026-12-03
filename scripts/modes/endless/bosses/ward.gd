extends Node3D
## The Infection threshold closes once. Only finishing the boss's rule
## reopens it. All damage routes go through the same Infection component.
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Lantern := preload("res://Assets/Fantasy Props MegaKit[Standard]/Exports/glTF/Lantern_Wall.gltf")
const THRESHOLDS: Array[float] = [40.0, 75.0]
const STEPS := {"catcher": 4, "doctor": 3, "executioner": 1, "piper": 3, "bell": 2, "inquisitor": 2, "reliquary": 2, "archangel": 2}
var game: Node
var foe: Node3D
var kind: String
var meter: InfectionComponent
var phase := 0
var active := false
var exhausted := 0.0
var ward_seconds := 0.0
var checks := 0
var reachable_checks := 0
var max_walk := 0.0
var steps := 0
var bleed := 0.0
var cast: Cast
var ring: Light.Patch
var targets: Array[Node3D] = []
var glyphs := {}
var pace := 2.15
var resistance := 9.0
var cleared := 0


static func show_bar(tree: SceneTree, marks: Control) -> bool:
	var closest: Node = null
	var best := INF
	for ward: Node in tree.get_nodes_in_group("raid_boss"):
		if ward.meter.is_dead():
			continue
		var distance: float = ward.foe.global_position.distance_squared_to(ward.game._rat.position)
		if ward.active:
			distance -= 1000000.0
		if distance < best:
			best = distance
			closest = ward
	marks.ward_caption = ""
	if not closest:
		return false
	marks.boss_kind = "bell_1" if closest.kind == "bell" else closest.kind
	marks.boss_value = closest.meter.value
	marks.boss_net = 0.0
	marks.boss_pressure = 0.0
	marks.boss_open = closest.exhausted > 0.0
	if closest.active:
		var words := {"catcher": "Gnaw bait", "doctor": "Save patients", "executioner": "Axe", "piper": "Silent lanes", "bell": "Tolls", "inquisitor": "Crosses", "reliquary": "Bearers", "archangel": "Choir" if closest.cast == null else "Great casts"}
		var progress: int = closest.steps
		var goal: int = STEPS[closest.kind]
		if closest.kind == "archangel" and closest.cast == null:
			goal = 3
			progress = 3 - closest.targets.size()
		marks.ward_caption = "%s  %d/%d" % [words[closest.kind], progress, goal]
	return true


func setup(scene: Node, actor: Node3D, id: String, infection: InfectionComponent, hunt: int) -> void:
	game = scene
	foe = actor
	kind = id
	meter = infection
	name = "Ward"
	foe.add_child(self)
	add_to_group("raid_boss")
	meter.ward_at = THRESHOLDS.duplicate()
	meter.ward_time = INF
	meter.warded.connect(begin)
	meter.cleanse_rate = 0.0
	# Later hunts expect a riper Colony. Never sample this player's actual
	# damage to scale it away: two builds at the same hunt face the same boss.
	resistance = (8.0 + 8.0 * maxi(0, hunt - 1)) * (1.0 + 0.18 * game.church.pilgrimages)
	if kind == "archangel":
		pace = 3.0
		resistance *= 3.0
	tune()


func tune(open := false) -> void:
	meter.gain_half = resistance
	meter.gain_cap = pace * (2.0 if exhausted > 0 else (1.18 if open else 1.0))


func start_at(n: int) -> void:
	if active or n not in [1, 2]:
		return
	meter._phase = n
	meter._set_value(THRESHOLDS[n - 1])
	meter.ward_left = INF
	begin(n)


func begin(n: int) -> void:
	phase = n
	steps = 0
	active = true
	exhausted = 0.0
	meter._raw = 0.0
	meter._pending = 0.0
	foe.raid_pose(true)
	ring = game.church.light.open(Light.RING, foe.global_position, Vector3.RIGHT, Vector2(2.8, 0.24), 3)
	ring.gaps(0, [])
	ring.warn(1.0)
	match kind:
		"catcher", "doctor", "reliquary":
			var count: int = 6 if kind == "catcher" else STEPS[kind]
			for i in count:
				_target(i, count)
			bleed = 7.0
		_:
			_next_cast()


func _target(i: int, count: int) -> void:
	var target: Node3D
	var hp: InfectionComponent
	var at: Vector3 = game._rat.position
	if kind == "reliquary":
		# Two people actually carrying the shrine step out from its poles.
		var bearers: Array = foe.living("bearer").filter(func(s): return not targets.has(s))
		if bearers.is_empty():
			return
		target = bearers[0]
		hp = target.get_node("Infection")
		hp.shared_meter = null
		hp.gain_cap = 0.0
	else:
		target = Node3D.new()
		hp = InfectionComponent.new()
		hp.name = "Infection"
		target.add_child(hp)
		add_child(target)
		target.top_level = true
		target.add_to_group("townsfolk")
		if kind != "catcher" and not is_in_group("raid_people"):
			add_to_group("raid_people")
	hp.gain_multiplier = 9.0
	var length := 9.0 + 3.0 * (i % 2) if kind == "catcher" else 4.0 + i % 3
	target.global_position = Cast.reachable(game, at, i * TAU / count + phase * 0.7, length)
	_record_walk(at, target.global_position)
	targets.append(target)
	hp.died.connect(_gnawed.bind(target), CONNECT_ONE_SHOT)
	var patch: Light.Patch = game.church.light.open(Light.RING, target.global_position, Vector3.RIGHT, Vector2(1.25, 0.20))
	patch.gaps(0, [])
	patch.warn(1.0)
	glyphs[target] = patch
	if kind == "catcher" and DisplayServer.get_name() != "headless":
		var lamp := Lantern.instantiate() as Node3D
		target.add_child(lamp)
		lamp.scale = Vector3.ONE * 2.5
		lamp.position.y = 1.2


func draw_people() -> void:
	if kind == "catcher":
		return
	var pose := "kneel" if kind == "doctor" else ("bear0" if kind == "reliquary" else "candle0")
	for t in targets:
		game.church.cast.place(pose, Transform3D(Basis(Vector3.RIGHT, -0.42).scaled_local(Vector3.ONE * 1.65), t.global_position))


func _gnawed(target: Node3D) -> void:
	if not active or not targets.has(target):
		return
	_remove(target)
	steps += 1
	if targets.is_empty() or kind == "catcher" and steps == 4:
		_break_ward()


func _remove(target: Node3D) -> void:
	if target.is_in_group("townsfolk"):
		target.remove_from_group("townsfolk")
	glyphs[target].close()
	glyphs.erase(target)
	targets.erase(target)
	if kind != "reliquary":
		target.queue_free()


func _record_walk(from: Vector3, to: Vector3) -> void:
	checks += 1
	var standing := from.distance_squared_to(to) < 0.04
	reachable_checks += int(standing or Cast.clear_walk(game, from, to))
	max_walk = maxf(max_walk, from.distance_to(to))


func _next_cast() -> void:
	cast = Cast.new()
	var rule := kind
	if kind == "archangel":
		rule = "wheel" if steps == 0 else "judgement"
	cast.begin(game, rule, foe, steps + phase)
	if kind == "archangel":
		foe.body = "curse" if steps == 0 else "call"
		foe.want_wide = "spread" if steps == 0 else "high"
		foe.strokes += 1
	_record_walk(game._rat.position, cast.safe)
	if cast.contains(cast.safe):
		reachable_checks -= 1
	if kind == "piper":
		foe.sound(false, true)
		var sim: ColonySim = game._colony.sim
		foe.dancers.append_array(sim.lure_adults(game._rat.position, foe.position, 5.0, 4))


func bait() -> Vector3:
	if cast:
		return cast.safe
	var best: Vector3 = foe.global_position
	var nearest := INF
	for target in targets:
		var dist := target.global_position.distance_squared_to(game._rat.position)
		if dist < nearest:
			nearest = dist
			best = target.global_position
	return best


## True while the normal attack clock and locomotion are suspended.
func tick(delta: float) -> bool:
	if exhausted > 0.0:
		exhausted = maxf(0.0, exhausted - delta)
		if exhausted == 0.0:
			foe.raid_resume()
			tune()
		return true
	if not active:
		return false
	ward_seconds += delta
	if cast:
		if cast.tick(delta):
			var silent := not cast.contains(game._rat.position)
			cast.close()
			cast = null
			if kind != "piper" or silent:
				steps += 1
				if kind == "piper":
					foe.release()
			if steps < STEPS[kind]:
				_next_cast()
			elif kind == "archangel":
				for i in 3:
					_target(i, 3)
			else:
				_break_ward()
	elif kind == "doctor":
		bleed -= delta
		if bleed <= 0.0 and not targets.is_empty():
			# A patient he bleeds buys time. A fresh patient takes the place.
			var victim := targets[0]
			_remove(victim)
			foe.bled += 1
			_target(foe.bled % 3, 3)
			bleed = 7.0
	return true


func _break_ward() -> void:
	active = false
	if is_in_group("raid_people"):
		remove_from_group("raid_people")
	cleared += 1
	for t in targets.duplicate():
		_remove(t)
	ring.close()
	ring = null
	meter.ward_left = 0.0
	meter._pending = 0.0
	meter._raw = 0.0
	meter.bonus_rate = 0.0
	exhausted = 4.0
	tune()
	foe.raid_pose(false)


func _exit_tree() -> void:
	if cast:
		cast.close()
	if ring:
		ring.close()
	for p: Light.Patch in glyphs.values():
		p.close()
