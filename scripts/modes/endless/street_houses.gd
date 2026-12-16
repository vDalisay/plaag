extends Node
## Houses belong to the street. Every Manifest Abomination and the town's
## own blows share one collapse budget and one record of fallen houses.
var arms: Node
var scene: Node
const COLLAPSES := 2            # houses coming down in the same instant
var _collapses := 0.0
var _houses: Array[Node3D] = []
var _pending_lies: Array[Node3D] = []
var _lie_wait := 0


func setup(owner_arms: Node) -> void:
	arms = owner_arms
	scene = arms.scene
	_blows.seed = randi()   # the common dice: random in play, a pinned check's own seed
	scene.chunk_loaded.connect(_rebuilt)
	set_process(false)


const Impact := preload("res://scripts/game/impact.gd")
const Fallen := preload("res://scripts/modes/endless/fallen_house.gd")
const BATTERED := 6.0           # seconds until the same house is battered again
const FALLING := 24             # waiting to come down

var felled := 0
var battered := 0
var _down := {}                 # houses that lie, by street: they stay down when it is put away
var _blows := RandomNumberGenerator.new()


## Gnawed Foundations. Nothing else of ours brings a house down.
func fells() -> bool:
	return arms.effects.amount("foundations") > 0


func can_fell(house: House) -> bool:
	if not fells() or not (house.is_dead_house() or house.residents.is_empty()) or not house.living_occupants().is_empty():
		return false
	# Members of the Crowd keep a separate roster while sheltering indoors.
	for guest in scene.crowd.minds.doors.inside:
		if guest.door == house:
			return false
	return true


## The enemy's stone can fell an inhabited house. Our blows batter it until its
## people are dead, even with Gnawed Foundations.
func break_house(house: Node3D, always := false) -> bool:
	if house.has_meta("broken") or not (always or not arms.forms.is_empty()):
		return false
	if can_fell(house):
		fell(house)
		return true
	batter(house)
	return false


## It stands: the shutters fly, the roof is holed, and those inside sicken.
func batter(house: Node3D) -> void:
	var now: float = scene.director.elapsed if scene.director else 0.0
	if house.has_meta("broken") or now - float(house.get_meta("battered", -100.0)) < BATTERED:
		return
	house.set_meta("battered", now)
	battered += 1
	for person in house.living_occupants():
		person.get_node("Infection").catch_plague(4.0, 40.0 * arms.scale_damage())
	if not arms.figures or house.visual == null or not house.visual.visible:
		return
	house.shudder()
	Fallen.breach(house, _blows)
	var out: Vector3 = house.door_position
	arms.InkEffects.play(get_tree(), &"endless_collapse", house.visual.global_position.lerp(out, 0.6) + Vector3.UP * 1.5, Vector3.ZERO, 2.2)


## For good, and for anybody: the enemy's stones come here too.
func fell(house: Node3D, source := &"colony") -> void:
	if house.has_meta("broken"):
		return
	house.set_meta("fell_by", source)
	house.set_meta("broken", true)
	house.set_meta("rammed", true)
	felled += 1
	for person in house.living_occupants():
		person.get_node("Infection").bite(1000.0, 0.0, source)
	_remember(house)
	if source == &"town":
		Fallen.open_ground(scene, house, true)
	if arms.figures and house.visual != null and house.visual.visible and _houses.size() < FALLING:
		_houses.append(house)
		set_process(true)
	elif arms.figures:
		_pending_lies.append(house)
		set_process(true)
	else:
		_lie(house)


## The Drowned God takes it down himself; what is left is drawn when it has gone under.
func drown(house: Node3D) -> void:
	if house.has_meta("broken"):
		return
	house.set_meta("broken", true)
	house.set_meta("rammed", true)
	felled += 1
	for person in house.living_occupants():
		person.get_node("Infection").bite(1000.0, 0.0)
	_remember(house)
	Fallen.open_ground(scene, house)


func _remember(house: Node3D) -> void:
	var chunk := house.get_parent()
	if "coordinate" in chunk:
		for slot in chunk._houses.size():
			if chunk._houses[slot].get("house") == house:
				_down.get_or_add(chunk.coordinate, {})[slot] = true


## A street that is built again keeps its gaps.
func _rebuilt(cell: Vector2i, chunk: Node) -> void:
	for slot: int in _down.get(cell, {}):
		var house: Node3D = chunk._houses[slot].house
		house.set_meta("broken", true)
		house.set_meta("rammed", true)
		_lie(house)


func was_felled(chunk: Node, house: House) -> bool:
	for slot: int in _down.get(chunk.coordinate, {}):
		if chunk._houses[slot].house == house:
			return true
	return false


func _lie(house: Node3D) -> void:
	Fallen.open_ground(scene, house)
	if house.visual != null:
		Fallen.lay(house)


## Stones can land before the Colony owns any street weapon.
func _process(delta: float) -> void:
	_collapses = maxf(0.0, _collapses - delta * 3.0)
	if not _houses.is_empty() and _collapses < COLLAPSES:
		_collapses += 1.0
		var next = _houses.pop_front()
		if is_instance_valid(next):
			_collapse(next)
	if not _pending_lies.is_empty():
		if scene.light_frame or _lie_wait >= 2:
			_lie_wait = 0
			var fallen_house: Node3D = _pending_lies.pop_front()
			if is_instance_valid(fallen_house):
				_lie(fallen_house)
		else:
			_lie_wait += 1
	if _houses.is_empty() and _pending_lies.is_empty() and _collapses <= 0.0:
		set_process(false)


func _collapse(house: Node3D) -> void:
	if not is_instance_valid(house) or house.visual == null:
		return
	if house.visual.get_node_or_null("FallenShell") == null:
		house._settle_house()
	var shell := house.visual.get_node_or_null("FallenShell") as Node3D
	var fall := signf(shell.rotation.z) if absf(shell.rotation.z) > 0.001 else 1.0
	var tw := shell.create_tween()
	tw.tween_interval(0.24)
	# Five drawings down: it holds, buckles, folds, and is flat.
	for step: Array in [[0.93, 0.13], [0.70, 0.19], [0.42, 0.25], [0.24, 0.21], [0.10, 0.12]]:
		tw.tween_callback(_buckle.bind(shell, step[0], step[1] * fall, house))
		tw.tween_interval(1.0 / 12.0)
	tw.tween_callback(_settle.bind(house))


func _buckle(shell: Node3D, height: float, lean: float, house: Node3D) -> void:
	if not is_instance_valid(house):
		return
	# Seen from over the roofs: it loses its height and slews off its footing.
	shell.scale = Vector3(lerpf(0.82, 1.0, height), height * 0.6, lerpf(0.72, 1.0, height))
	shell.rotation.z = lean
	shell.rotation.y += lean * 0.35
	var middle: Vector3 = house.visual.global_position
	arms.InkEffects.play(get_tree(), &"endless_collapse", middle, Vector3.ZERO, 3.4)


func _settle(house: Node3D) -> void:
	if not is_instance_valid(house):
		return
	_lie(house)
	Impact.shake(scene._rat, house.visual.global_position, 0.22)
	Impact.jolt(scene._rat, house.visual.global_position, 0.44)
