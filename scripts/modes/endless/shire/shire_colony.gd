extends "res://scripts/modes/endless/colony.gd"
## The Colony on the Shire: Endless's own (its sim, its looks), with nobody to hunt.
##
## Its rats go in a conga line behind the Lead Rat (the user's ask of 2026-12-10),
## never more than LINE_MOST: each is lured (the sim's lure, as the Piper's dancers
## are) to its own place on the path the Lead Rat has walked, GAP metres behind the
## one before it, so the line bends where the Lead Rat turned and stands in line when
## it stops. While the Lead Rat gnaws a threshold the line breaks: the Surge has one
## target, the thing being gnawed (`gnaw_at`, a marker at its foot), and the rats
## pack round it as they pack round a person; when it stops they run back into line.

## The most rats the line holds (shire.gd spawns no more).
const LINE_MOST := 10
## Metres between one rat and the next along the path: a rat and its tail, and a
## little paper between them, so each reads on its own.
const GAP := 1.5
## The path is kept as a point every TRAIL_STEP metres the Lead Rat walks.
const TRAIL_STEP := 0.2
## A jump this far between two frames (the Lead Rat set down elsewhere) starts the
## path anew, laid out straight behind it.
const JUMP := 4.0

## The marker the Surge goes for, or null.
var gnaw_at: Node3D = null

## The path the Lead Rat walked, newest first.
var _trail: Array[Vector3] = []
## The rats in the line, the one nearest the Lead Rat first.
var _line: Array[int] = []


func _refresh_surge_targets() -> void:
	if gnaw_at == null or not is_instance_valid(gnaw_at):
		surge_targets.clear()
		sim.refresh_surge_targets(PackedInt64Array())
		return
	surge_targets.clear()
	surge_targets.append(gnaw_at)
	sim.refresh_surge_targets(PackedInt64Array([gnaw_at.get_instance_id()]))


func _physics_process(delta: float) -> void:
	super(delta)
	if sim == null or not is_instance_valid(lead):
		return
	_walk_trail()
	if gnaw_at != null and is_instance_valid(gnaw_at):
		_break_line()
	else:
		_keep_line()


## The rats in the line now, the one nearest the Lead Rat first.
func line() -> Array[int]:
	return _line


## Where the `i`th rat of the line belongs: (i + 1) GAPs back along the path.
func place_of(i: int) -> Vector3:
	var left := (i + 1) * GAP
	var prev := _flat(lead.global_position)
	for p: Vector3 in _trail:
		var seg := prev.distance_to(p)
		if left <= seg and seg > 0.0001:
			return prev.lerp(p, left / seg)
		left -= seg
		prev = p
	# Past the path's end, straight on the way it was going.
	var back := _back()
	if _trail.size() >= 2:
		back = (_trail[_trail.size() - 1] - _trail[_trail.size() - 2]).normalized()
	return prev + back * left


func _walk_trail() -> void:
	var at := _flat(lead.global_position)
	if _trail.is_empty() or at.distance_to(_trail[0]) > JUMP:
		_lay_trail(at)
		return
	if at.distance_to(_trail[0]) >= TRAIL_STEP:
		_trail.push_front(at)
		var most := int((LINE_MOST + 2) * GAP / TRAIL_STEP) + 8
		while _trail.size() > most:
			_trail.pop_back()


## The path laid out straight behind the Lead Rat, as if it had walked here.
func _lay_trail(at: Vector3) -> void:
	_trail.clear()
	var back := _back()
	for i in int((LINE_MOST + 2) * GAP / TRAIL_STEP) + 1:
		_trail.append(at + back * TRAIL_STEP * (i + 1))


## Behind the Lead Rat, on the ground.
func _back() -> Vector3:
	var b := lead.global_transform.basis.z
	b.y = 0.0
	return b.normalized() if b.length_squared() > 0.0001 else Vector3(0, 0, -1)


func _keep_line() -> void:
	for i in range(_line.size() - 1, -1, -1):
		if not sim.has_rat(_line[i]):
			_line.remove_at(i)
	var want := mini(LINE_MOST, sim.adult_count())
	if _line.size() < want:
		var at := _flat(lead.global_position)
		var got := sim.lure_adults(at, at, 1.0e4, want - _line.size())
		if not got.is_empty():
			for id: int in got:
				_line.append(id)
			# Whoever is nearest the Lead Rat goes first, so nobody runs past the others.
			_line.sort_custom(func(a: int, b: int) -> bool:
				return sim.rat_position(a).distance_squared_to(at) < sim.rat_position(b).distance_squared_to(at))
	for i in _line.size():
		sim.lure_goal(_line[i], place_of(i))


func _break_line() -> void:
	for id: int in _line:
		if sim.has_rat(id):
			sim.release_lure(id)
	_line.clear()
