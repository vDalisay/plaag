extends RefCounted
## Saint Vitus' Dance. One of the Crowd begins to dance and cannot stop. Whoever
## they brush takes hold of the one before and is dancing too, over the rats and
## round the houses, until their hearts give out, the first of them first.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Meshes := preload("res://scripts/modes/endless/calamity_meshes.gd")
const Grabs := preload("res://scripts/modes/endless/grabs.gd")
const EVERY := 21.0
const GAP := 1.30               # between two of them
const PACE := 5.2
const HEART := 9.0              # seconds the first of them lasts
const BEAT := 4                 # drawings to a step

## Towards whoever looks.
const OVER := Vector3(0.0, 0.883, 0.469) * 1.2

var all: Node
var them: RefCounted
var left := 3.0
var line: Array[Dictionary] = []
var danced := 0
var longest := 0
var _trail: Array[Vector3] = []
var _head := Vector3.ZERO
var _dir := Vector3.RIGHT
var _goal := Vector3.ZERO
var _look := 0.0
var _give := 0.0
var _clock := 0.0
var _turn := 0
var _hand := 1.0


func _init(owner: RefCounted) -> void:
	them = owner
	all = owner.arms


func cut(ink: Node) -> void:
	for k in 2:
		var mesh: ArrayMesh = Meshes.cached("dancer%d" % k, func() -> ArrayMesh: return Meshes.dancer(ink, k))
		them.figures.add("dancer%d" % k, mesh, 48)
		them.figures.add("dancer%d" % (k + 2), Meshes.cached("dancer%d" % (k + 2), func() -> ArrayMesh: return Meshes.mirrored(mesh)), 48)
	them.figures.add("clasp", Meshes.cached("clasp", func() -> ArrayMesh: return Meshes.clasp(ink)), 48)


func room(stacks: int) -> int:
	return 10 + 14 * stacks


func tick(delta: float, stacks: int) -> void:
	_clock += delta
	left -= delta
	for i in range(line.size() - 1, -1, -1):
		if not line[i].who.held or line[i].who.state == Person.AWAY:
			line.remove_at(i)
	if line.is_empty():
		if left <= 0.0:
			_begin(stacks)
		return
	_lead_on(delta)
	_join(stacks)
	_hearts(delta, stacks)
	_dance(delta)


func _begin(stacks: int) -> void:
	var p: Node3D = all.any(all.lead.position, 12.0)
	if p == null or not p.is_in_group("crowd") or not Grabs.can_lift(p as Person):
		left = 0.5
		return
	left = EVERY / (0.6 + 0.4 * stacks)
	_head = p.global_position
	_trail.assign([_head])
	_goal = _head
	_look = 0.0
	_give = HEART
	_dir = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
	_hand = 1.0 if randf() < 0.5 else -1.0
	_take(p as Person)
	if all.figures:
		all.InkEffects.play(all.get_tree(), &"endless_wave", _head, Vector3.ZERO, 3.5)


func _take(p: Person) -> void:
	Grabs.seize(p)
	p.held_pose = -1
	line.append({"who": p, "t": 0.0, "from": p.position})
	danced += 1
	longest = maxi(longest, line.size())
	if all.figures and line.size() > 1:
		all.InkEffects.play(all.get_tree(), &"endless_seep", p.position, Vector3.ZERO, 1.6)


## Never straight for long: from one knot of people to the next, in a long weave.
func _lead_on(delta: float) -> void:
	_look -= delta
	var to := _goal - _head
	to.y = 0.0
	if _look <= 0.0 or to.length() < 1.5:
		_look = 2.2
		var p: Node3D = all.any(all.lead.position, 12.0)
		_goal = p.global_position if p else all.lead.position + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 7.0
		to = _goal - _head
		to.y = 0.0
	var want := to.normalized().rotated(Vector3.UP, 0.75 * sin(_clock * 2.3) * _hand)
	if want.length_squared() > 0.1:
		var turn := clampf(_dir.signed_angle_to(want, Vector3.UP), -3.4 * delta, 3.4 * delta)
		_dir = _dir.rotated(Vector3.UP, turn)
	var before := _head
	var flat: Vector2 = all.scene._colony.nav.resolve_xy(Vector2(_head.x + _dir.x * PACE * delta, _head.z + _dir.z * PACE * delta))
	_head = Vector3(flat.x, 0.0, flat.y)
	if _head.distance_to(before) < PACE * delta * 0.4:
		# Against a wall: along it, the other way.
		_dir = _dir.rotated(Vector3.UP, 2.4 * _hand * delta * 4.0)
	if _trail[0].distance_to(_head) > 0.35:
		_trail.push_front(_head)
		var most := int((line.size() + 2) * GAP / 0.35) + 6
		if _trail.size() > most:
			_trail.resize(most)


func place(i: int) -> Vector3:
	var x := i * GAP / 0.35
	var k := int(x)
	if k + 1 < _trail.size():
		return _trail[k].lerp(_trail[k + 1], x - k)
	return _trail[-1]


func _join(stacks: int) -> void:
	for n in mini(6, line.size()):
		if line.size() >= room(stacks):
			return
		_turn = (_turn + 1) % line.size()
		var at: Vector3 = line[_turn].who.position
		for p in all.around(at, 1.7):
			if not is_instance_valid(p) or not p.is_in_group("crowd") or not Grabs.can_lift(p as Person):
				continue
			if at.distance_squared_to(p.global_position) < 1.7 * 1.7:
				_take(p as Person)
				# Whoever joins gives it a little longer.
				_give = minf(_give + 0.12, HEART)
				break


func _hearts(delta: float, stacks: int) -> void:
	_give -= delta
	if _give > 0.0:
		return
	_give = 0.16
	var d: Dictionary = line.pop_front()
	var p: Person = d.who
	var at: Vector3 = p.position
	# The line closes up: the next of them is the first.
	for k in mini(_trail.size() - 2, int(GAP / 0.35)):
		_trail.pop_front()
	_head = _trail[0]
	p.held = false
	p.infection.gain_multiplier = 1.0
	all.cause = "vitus"
	all.blast_at = at - _dir
	all.blast_force = 5.0
	p.infection.bite(1000.0, 0.0)
	all.blast_force = 0.0
	all.cause = ""
	all._sweep(at, 2.6 * all.reach(), 34.0 * stacks * all.scale_damage(), "vitus", 0, 4.0)
	if all.figures:
		all.InkEffects.play(all.get_tree(), &"endless_rupture", at, Vector3.ZERO, 1.6)


## Every one on the same step: a kick to the left, a hop, a kick to the right, and
## all of it hand in hand. They are drawn by the dance, over whoever is not in it.
func _dance(delta: float) -> void:
	var drawing := int(_clock * 12.0)
	var since := drawing % BEAT
	var step := (drawing / BEAT) % 2
	var last := Vector3.ZERO
	for i in line.size():
		var d := line[i]
		var p: Person = d.who
		d.t += delta
		# They run to their place in it.
		var u := clampf(float(d.t) / 0.5, 0.0, 1.0)
		var at := (d.from as Vector3).lerp(place(i), u * u * (3.0 - 2.0 * u))
		p.position = Vector3(at.x, 0.0, at.z)
		if them.figures == null:
			continue
		var hop: float = [0.0, 0.30, 0.38, 0.14][since]
		var other := (step + i) % 2
		var show := (1 if since in [1, 2] else 0) + 2 * other
		var lean: float = [0.04, 0.16, 0.20, 0.10][since] * (1.0 if other else -1.0)
		var size := p.size * 1.08
		# Nearer whoever looks, so that the line is never lost in the crowd it goes through.
		var foot := p.position + OVER + Meshes.on_page(0.0, hop)
		them.figures.place("dancer%d" % show, Transform3D((Basis(Vector3.RIGHT, 0.35) * Meshes.facing(lean)).scaled_local(Vector3.ONE * size), foot))
		if i:
			var hand := Meshes.on_page(0.0, 1.92 * size) * 0.94
			var way := signf(last.x - foot.x) if absf(last.x - foot.x) > 0.2 else 1.0
			var a := foot + hand + Vector3.RIGHT * 0.62 * way
			var b := last + hand - Vector3.RIGHT * 0.62 * way
			var off := b - a
			# Its length and turn on the page.
			var flat := Vector2(off.x, off.y * cos(Meshes.PITCH) - off.z * sin(Meshes.PITCH))
			if flat.length() > 0.12 and flat.length() < 1.5:
				them.figures.place("clasp", Transform3D(Meshes.facing(flat.angle()).scaled_local(Vector3(flat.length(), 1, 1)), a + OVER * 0.25))
		last = foot
