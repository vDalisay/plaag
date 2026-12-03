extends RefCounted
## The Plague Ship. The Lead Rat stands at the helm of a galley that sails the
## streets on a tide of rats: the ram breaks houses, tails for oars sweep both
## sides, the crow's nest rains rats and Shrouds, and the black wave under the
## bow carries the Crowd along and piles it up against the walls. It grows from a
## cog to a galley, and then a fleet follows in its wake. Surge is full ahead;
## letting go of it drops the anchor.

const Meshes := preload("res://scripts/modes/endless/ship_meshes.gd")
const TURN := 2.6               # radians a second the bow comes round at
const AHEAD := 3.2              # speed Surge adds
const ANCHOR_GAP := 2.2
const ANCHOR_FLIGHT := 0.36
const ANCHOR_HOLD := 1.0
const CARRIED := 90             # people on the wave at once

var titan: Node
var arms: Node
var scene: Node
var lead: Node3D
var yaw := 0.0
var lean := 0.0
var full := 0.0                 # 0..1, Surge's full ahead
var surged := 0.0               # how long this Surge has been held
var anchor := -1.0              # seconds into its drop, or none
var anchor_at := Vector3.ZERO
var anchor_wait := 0.0
var nest_left := 0.0
var shots := 0
var ram_left := 0.0
var rammed := 0
var speed := 0.0
var rowed := 0.0
var _last := Vector3.ZERO
var _bonus := 0.0
var _carried := {}
var _fleet: Array[Dictionary] = []


func _init(owner: Node) -> void:
	titan = owner
	arms = titan.arms
	scene = titan.scene
	lead = titan.lead
	_last = lead.position
	yaw = _yaw_of(scene._colony.heading)
	lead.connect("died", func() -> void: lead._visual.position.y = 0.0)


static func _yaw_of(h: Vector3) -> float:
	return atan2(-h.x, -h.z)


func size() -> float:
	return clampf(0.82 * pow(titan.girth(), 0.40), 0.8, 1.75)


func consorts() -> int:
	return [0, 0, 0, 1, 3, 5][titan.stage]


func forward() -> Vector3:
	return Vector3(-sin(yaw), 0, -cos(yaw))


func bow() -> Vector3:
	return lead.position + forward() * -Meshes.BOW * size()


func power() -> float:
	return 26.0 * (arms.effects.amount("march") + arms.effects.amount("mortar")) * arms.scale_damage() * (1.0 + 0.1 * titan.stage)


func tick(delta: float, strike: bool) -> void:
	var s := size()
	var moved: Vector3 = lead.position - _last
	_last = lead.position
	speed = lerpf(speed, minf(14.0, moved.length() / maxf(delta, 0.0001)), 1.0 - exp(-6.0 * delta))
	rowed += delta * (0.5 + speed * 0.16 + full * 0.8)
	var want := _yaw_of(scene._colony.heading)
	var turn := clampf(angle_difference(yaw, want), -TURN * delta, TURN * delta)
	yaw = wrapf(yaw + turn, -PI, PI)
	lean = lerpf(lean, clampf(turn / maxf(delta, 0.0001) * 0.09, -0.2, 0.2), 1.0 - exp(-5.0 * delta))
	_surge(delta, s)
	_wash(delta, s)
	ram_left -= delta
	if ram_left <= 0.0:
		ram_left = 0.1
		_ram(s)
	_sail_fleet(delta, s)
	if strike:
		_strike(s)
	nest_left -= delta
	if nest_left <= 0.0:
		nest_left = maxf(0.4, (1.5 - 0.15 * titan.stage) * arms.haste())
		var nest: Vector3 = lead.position + forward() * 2.7 * s + Vector3.UP * 7.0 * s
		for k in 2 + titan.stage + arms.tier() / 2:
			shots += 1
			arms._launch("shell" if shots % 3 == 0 else "pup", nest, power() * (1.1 if shots % 3 == 0 else 0.8), 0)
	if arms.figures:
		_draw(delta, s)


func _strike(s: float) -> void:
	var f := forward()
	var side := Vector3(-f.z, 0, f.x)
	var p := power()
	arms._sweep(bow() + f * 1.6 * s, (2.5 + 0.6 * full) * s * arms.reach(), p * (3.0 + 3.0 * full), "ram", 0, 10.0 + 5.0 * full)
	for k in 2:
		arms._sweep(lead.position + f * (1.0 + 3.0 * k) * s, 2.2 * s, p, "ram", 0, 7.0)
	for k in 2:
		for flank: float in [-1.0, 1.0]:
			arms._sweep(lead.position + f * (0.6 + 3.2 * k) * s + side * flank * 3.5 * s * arms.reach(), 1.9 * s * arms.reach(), p * 0.8, "oar", 0, 6.0)
	for boat in _fleet:
		arms._sweep(boat.pos + (boat.f as Vector3) * 2.0 * boat.size, 3.2 * boat.size, p * 1.4, "ram", 0, 8.0)


## Full ahead while Surge is held. When it is let go the anchor flies out over
## the bow, and comes down.
func _surge(delta: float, s: float) -> void:
	anchor_wait = maxf(0.0, anchor_wait - delta)
	var held: bool = lead.surging and not lead.is_dead
	surged = surged + delta if held else surged
	full = move_toward(full, 1.0 if held else 0.0, delta * (3.0 if held else 1.6))
	var bonus := AHEAD * full
	lead.max_speed += bonus - _bonus
	_bonus = bonus
	if not held:
		if surged > 0.35 and anchor_wait <= 0.0:
			anchor = 0.0
			anchor_wait = ANCHOR_GAP
			anchor_at = bow() + forward() * 4.6 * s
			anchor_at.y = 0.0
		surged = 0.0
	if anchor < 0.0:
		return
	var before := anchor
	anchor += delta
	if before < ANCHOR_FLIGHT and anchor >= ANCHOR_FLIGHT:
		var wide: float = (3.6 + 1.6 * s) * arms.reach()
		var struck: int = arms._sweep(anchor_at, wide, power() * 7.0, "anchor", 0, 15.0)
		if arms.figures:
			arms.InkEffects.mark(scene.get_tree(), &"crack", anchor_at, yaw, wide * 0.5, 4.0)
			arms.InkEffects.play(scene.get_tree(), &"endless_crater", anchor_at, Vector3.ZERO, wide)
			arms.InkEffects.play(scene.get_tree(), &"endless_wave", anchor_at, Vector3.ZERO, wide * 1.5)
			GameFeel.shake_camera(scene.get_tree(), 0.3 + 0.004 * struck)
			GameFeel.hitstop(scene.get_tree(), 0.05, 0.2, 1)
	if anchor > ANCHOR_FLIGHT + ANCHOR_HOLD + 0.4:
		anchor = -1.0


# ------------------------------------------------------------------ the ram
## A house before the bow comes down with everyone in it, and is sailed over.
func _ram(s: float) -> void:
	if speed < 0.8 and full <= 0.0:
		return
	var f := forward()
	for ahead: float in [2.0, 5.2, 8.6]:
		var tip: Vector3 = lead.position + f * ahead * s
		var cell: Vector2i = scene.coordinate_at(tip)
		for x in range(-1, 2):
			for z in range(-1, 2):
				var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
				if chunk == null:
					continue
				for lot: Dictionary in chunk._houses:
					_ram_house(lot, tip, s)


func _ram_house(lot: Dictionary, tip: Vector3, s: float) -> void:
	var house: Variant = lot.get("house")
	if house == null or not is_instance_valid(house) or (house as Node).has_meta("rammed"):
		return
	var root: Node3D = lot.root
	var off := tip - root.global_position
	off.y = 0.0
	var local := root.global_transform.basis.orthonormalized().inverse() * off
	var half: Vector2 = lot.size * 0.5
	if absf(local.x) > half.x + 0.7 * s or absf(local.z) > half.y + 0.7 * s:
		return
	(house as Node).set_meta("rammed", true)
	rammed += 1
	(house as CollisionObject3D).set_deferred("collision_layer", 0)
	for person in house.living_occupants():
		person.get_node("Infection").bite(1000.0, 0.0)
	titan.break_house(house, true)
	arms._sweep(root.global_position, 5.0, power() * 2.0, "ram", 0, 13.0)
	if arms.figures:
		arms.InkEffects.play(scene.get_tree(), &"endless_crater", tip, Vector3.ZERO, 4.5)
		GameFeel.shake_camera(scene.get_tree(), 0.25)
		GameFeel.hitstop(scene.get_tree(), 0.035, 0.3, 1)


# ------------------------------------------------------------------ the wave
## Whoever the bow wave reaches rides it. It carries them on, off to the sides,
## and against a wall it heaps them on one another.
func _wash(delta: float, s: float) -> void:
	if speed > 1.2:
		var f := forward()
		var side := Vector3(-f.z, 0, f.x)
		var front := bow()
		var taken := 0
		for p in arms.around(front, 5.5 * s):
			if taken >= CARRIED or not is_instance_valid(p) or not (p.is_in_group("crowd") or p.is_in_group("prey")):
				continue
			var off: Vector3 = p.position - front
			var along := off.dot(f) / s
			var across := off.dot(side) / s
			var ridge := 3.4 - 0.22 * across * across
			if absf(across) > 5.0 or along > ridge or along < ridge - 3.6:
				continue
			taken += 1
			var push: Vector3 = f * (speed * 1.25 + 1.5) + side * signf(across + 0.001) * (1.0 + absf(across) * 0.9)
			var goal: Vector3 = p.position + push * delta
			var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(goal.x, goal.z))
			var pinned := Vector2(goal.x, goal.z).distance_squared_to(flat) > 0.02
			p.position.x = flat.x
			p.position.z = flat.y
			var top := (0.5 + 1.5 * absf(sin(p.get_index() * 2.4))) if pinned else 0.55 + 0.3 * sin(arms.clock * 9.0 + p.get_index())
			p.position.y = move_toward(p.position.y, top * minf(1.3, s), delta * 7.0)
			_carried[p.get_instance_id()] = arms.clock
			if pinned and arms.beat_left > 0.2:
				arms._hit(p, power() * 0.6, "ram", 0)
	for id: int in _carried.keys():
		if arms.clock - float(_carried[id]) < 0.08:
			continue
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		if p == null or p.position.y <= 0.02:
			if p != null:
				p.position.y = 0.0
			_carried.erase(id)
			continue
		p.position.y = maxf(0.0, p.position.y - delta * 6.0)


# ------------------------------------------------------------------ the fleet
func _sail_fleet(delta: float, s: float) -> void:
	var count := consorts()
	while _fleet.size() < count:
		_fleet.append({"pos": lead.position, "f": forward(), "size": 0.2})
	for i in count:
		var boat := _fleet[i]
		var small := s * (0.62 if i % 2 == 0 else 0.5)
		var row := (i + 1) / 2
		var back := (6.5 + 6.0 * row) * s
		var goal: Vector3 = arms.along_trail(back)
		var on: Vector3 = arms.along_trail(maxf(0.0, back - 1.5)) - goal
		on.y = 0.0
		if on.length_squared() > 0.01:
			boat.f = Vector3.FORWARD.rotated(Vector3.UP, lerp_angle(_yaw_of(boat.f), _yaw_of(on), 1.0 - exp(-3.0 * delta)))
		var f: Vector3 = boat.f
		if row:
			goal += Vector3(-f.z, 0, f.x) * (4.0 * s if i % 2 else -4.0 * s)
		boat.pos = (boat.pos as Vector3).lerp(goal, 1.0 - exp(-2.6 * delta))
		if (boat.pos as Vector3).distance_to(goal) > 34.0:
			boat.pos = goal
		boat.size = move_toward(boat.size, small, delta * 0.5)


# ------------------------------------------------------------------ as drawn
func _draw(_delta: float, s: float) -> void:
	var t := floorf(arms.clock * 12.0) / 12.0
	var f := forward()
	var heave := 0.12 * s * sin(t * 4.1)
	var body := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.045 * sin(t * 3.3) + 0.05 * full) * Basis(Vector3.BACK, 0.05 * sin(t * 2.3) + lean)
	var at := lead.position + Vector3.UP * heave
	_hull(at, body, s, titan.stage, t)
	lead._visual.position.y = Meshes.DECK * s + heave
	# The wave under the bow, one of three drawings, and the swells it leaves.
	var drawing := posmod(floori(arms.clock * 12.0 / 2.0), 3)
	var swollen := s * (0.80 + 0.03 * minf(speed, 8.0) + 0.22 * full)
	arms.figures.place("wave%d" % drawing, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(swollen, swollen * (0.7 + 0.05 * minf(speed, 8.0) + 0.4 * full), swollen)), lead.position + f * 1.3 * s))
	_wake(lead.position, f, s, 5, drawing, 1.0)
	for i in mini(consorts(), _fleet.size()):
		var boat := _fleet[i]
		var bf: Vector3 = boat.f
		var bs: float = boat.size
		var rock := t + i * 1.7
		var basis := Basis(Vector3.UP, _yaw_of(bf)) * Basis(Vector3.RIGHT, 0.06 * sin(rock * 3.3)) * Basis(Vector3.BACK, 0.08 * sin(rock * 2.3))
		_hull(boat.pos + Vector3.UP * 0.15 * bs * sin(rock * 4.1), basis, bs, 0, rock)
		arms.figures.place("wave%d" % posmod(drawing + i, 3), Transform3D(Basis(Vector3.UP, _yaw_of(bf)).scaled(Vector3.ONE * bs * 0.95), boat.pos + bf * 1.3 * bs))
	if anchor >= 0.0:
		_draw_anchor(s)


## One ship of any size: hull, crew, oars, masts, and a castle when it has one.
func _hull(at: Vector3, body: Basis, s: float, form: int, t: float) -> void:
	var figures: Node = arms.figures
	var flagship := form > 0 or s >= 0.79 and at.distance_squared_to(lead.position) < 1.0
	var scaled := body.scaled(Vector3.ONE * s)
	figures.place("hull", Transform3D(scaled, at))
	if form >= 1:
		figures.place("castle", Transform3D(scaled, at + scaled * Vector3(0, 0.7, Meshes.BOW + 2.1)))
	# Masts are leaned to the page, so that the sail's face is seen over the bow.
	var page := Basis(Vector3.RIGHT, -0.12)
	var masts := [[-2.7, 1.0]] if form < 2 else [[-1.5, 1.0], [-4.9, 0.86]]
	for m: Array in masts:
		figures.place("main" if masts.size() > 1 and m == masts[0] else "mast", Transform3D((page * body).scaled(Vector3.ONE * s * m[1]), at + scaled * Vector3(0, 0.2, m[0])))
	# Tails for oars: a long stroke back through the crowd, a quick one forward.
	var oars := (3 if not flagship else [4, 5, 6, 7, 8, 8][form]) as int
	var beat := fmod(rowed * 0.9 + t * 0.2, 1.0)
	beat = floorf(beat * 10.0) / 10.0
	var pull := smoothstep(0.0, 0.62, beat) if beat < 0.62 else 1.0 - smoothstep(0.62, 1.0, beat)
	var lift := 0.0 if beat < 0.62 else sin((beat - 0.62) / 0.38 * PI)
	for flank: float in [-1.0, 1.0]:
		for k in oars:
			var z := lerpf(1.2, -4.9, (k + 0.5) / oars)
			var sec: Vector3 = Meshes._section(z)
			var swing := lerpf(-0.55, 0.55, pull) + 0.08 * sin(k * 2.0)
			var out := (Vector3(flank * cos(swing), -0.20 + 0.42 * lift, sin(swing)) * 1.0).normalized()
			var long := 4.0 * s * (0.75 if not flagship else 1.0)
			var dir := (body * out).normalized()
			var turned := Basis.looking_at(dir, Vector3.UP)
			figures.place("oar", Transform3D(turned * Basis.from_scale(Vector3(long * 0.62, long * 0.62, long)), at + scaled * Vector3(flank * sec.x * 0.96, sec.y - 0.25, z)))
	if not flagship:
		for k in 5:
			figures.draw_body("rat", at + scaled * Vector3(0.5 * float(k % 2 * 2 - 1), Meshes.DECK, 0.6 - k * 1.1), atan2(body.z.x, body.z.z), 0.0, 1.1)
		_tide(at, body, s, 18, t)
		return
	# The crew: along the rails, up in the nest, one in the bows.
	var crew: int = 6 + 2 * form
	for k in crew:
		var flank := float(k % 2 * 2 - 1)
		var z := lerpf(0.4, -5.2, (k / 2 + 0.5) / (crew / 2.0))
		var sec: Vector3 = Meshes._section(z)
		var hop := absf(sin(t * 6.0 + k * 1.3)) * 0.22
		figures.draw_body("rat", at + scaled * Vector3(flank * sec.x * 0.62, Meshes.DECK + 0.1 + hop, z), atan2(body.z.x, body.z.z) + flank * 0.5, 0.0, 1.15 + 0.12 * s)
	var mast: Array = masts[0]
	var up := (page * body).scaled(Vector3.ONE * s * float(mast[1]))
	var nest := at + scaled * Vector3(0, 0.2, mast[0]) + up * Vector3(0, 7.2, 0.12)
	for k in 4:
		var a := TAU * k / 4 + floorf(t * 4.0) * 0.4
		figures.draw_body("rat", nest + Vector3(cos(a) * 0.5, 0.25 * absf(sin(t * 7.0 + k)), sin(a) * 0.5) * s, -a - PI / 2, 0.0, 1.0 + 0.2 * s)
	if form >= 1:
		for k in 2:
			figures.draw_body("rat", at + scaled * Vector3(k * 1.2 - 0.6, 3.5, Meshes.BOW + 2.0), atan2(body.z.x, body.z.z) + (k - 0.5) * 0.8, 0.0, 1.2 + 0.15 * s)
	_tide(at, body, s, 46 + 10 * form, t)


## What carries it: rats running under the keel and out on both sides.
func _tide(at: Vector3, body: Basis, s: float, count: int, t: float) -> void:
	var face := atan2(body.z.x, body.z.z)
	for k in count:
		var u := fmod(k * 0.618034 + arms.clock * 0.22, 1.0)
		var flank := float(k % 2 * 2 - 1)
		var z := lerpf(Meshes.BOW - 0.6, Meshes.STERN + 2.4, u)
		var sec: Vector3 = Meshes._section(clampf(z, Meshes.BOW + 0.4, Meshes.STERN))
		var x := flank * (sec.x * 0.8 + 0.15 + 1.1 * fmod(k * 0.381, 1.0))
		var spot := at + Basis(Vector3.UP, face) * Vector3(x, 0, z) * s
		spot.y = 0.14 * absf(sin(t * 8.0 + k))
		arms.figures.draw_body("rat", spot, face + flank * -0.12, 0.0, 1.15 + 0.25 * s)


func _wake(at: Vector3, f: Vector3, s: float, count: int, drawing: int, strength: float) -> void:
	var side := Vector3(-f.z, 0, f.x)
	var going := smoothstep(0.6, 4.0, speed) * strength
	if going <= 0.02:
		return
	for k in count:
		var slide := fmod(arms.clock * 0.9, 1.0)
		var far := (k + slide) / count
		for flank: float in [-1.0, 1.0]:
			var spot: Vector3 = at - f * (1.0 + 8.0 * far) * s + side * flank * (1.6 + 4.2 * far) * s
			var grow: float = s * going * (0.75 - 0.55 * far)
			arms.figures.place("swell%d" % posmod(drawing + k, 3), Transform3D(Basis(Vector3.UP, yaw - flank * 0.55).scaled(Vector3.ONE * grow), spot))


func _draw_anchor(s: float) -> void:
	var from := bow() + Vector3.UP * 2.6 * s
	var spot := anchor_at
	var turn := 0.0
	var sunk := -0.35 * s
	if anchor < ANCHOR_FLIGHT:
		var u := floorf(anchor / ANCHOR_FLIGHT * 5.0) / 5.0
		spot = from.lerp(anchor_at, u) + Vector3.UP * sin(u * PI) * 5.0 * s
		turn = (1.0 - u) * 2.4
		sunk = 0.0
	elif anchor > ANCHOR_FLIGHT + ANCHOR_HOLD:
		var u := clampf((anchor - ANCHOR_FLIGHT - ANCHOR_HOLD) / 0.4, 0.0, 1.0)
		spot = anchor_at.lerp(from, u * u)
		turn = -u * 1.6
	arms.figures.place("anchor", Transform3D((Basis(Vector3.RIGHT, -0.55) * Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, turn)).scaled(Vector3.ONE * s * 1.25), spot + Vector3.UP * sunk))
	var eye := spot + Vector3.UP * 4.0 * s
	var links := 9
	for k in links:
		var u := (k + 0.5) / links
		var sag := sin(u * PI) * -0.8 * s
		arms.figures.draw_body("rat", from.lerp(eye, u) + Vector3.UP * sag, yaw, 0.3 * (k % 2), 1.3 + 0.2 * s)
