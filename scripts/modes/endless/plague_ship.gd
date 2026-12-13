extends RefCounted
## The Plague Ship. The Lead Rat stands at the helm of a galley that sails the
## streets on a tide of rats: the ram batters houses, and with Gnawed Foundations
## goes through them. Without, she keeps to the fairway between them. Tails for oars sweep both
## sides, the crow's nest rains rats and the Black Mother's cauls, and the tide under the
## bow carries the Crowd along and piles it up against the walls. It grows from a
## cog to a galley, and then a fleet follows in its wake. Surge is full ahead;
## letting go of it drops the anchor.

const Meshes := preload("res://scripts/modes/endless/ship_meshes.gd")
const TURN := 2.6               # radians a second the bow comes round at
const AHEAD := 3.2              # speed Surge adds
const ANCHOR_GAP := 2.2
const ANCHOR_FLIGHT := 0.36
const ANCHOR_HOLD := 1.0
const VEER := [0.0, 0.25, 0.5, 0.8, 1.1, 1.5]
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
var trim := 1.0                # less of her where the street is short
var _room := 1.0
var _veer := 0.0
var rowed := 0.0
var _last := Vector3.ZERO
var _bonus := 0.0
var _carried := {}
var formation := 0.0
var _fleet: Array[Dictionary] = []


func _init(owner: Node) -> void:
	titan = owner
	arms = titan.arms
	scene = titan.scene
	lead = titan.lead
	_last = lead.position
	yaw = _yaw_of(scene._colony.heading)
	formation = yaw
	lead.connect("died", func() -> void: lead._visual.position.y = 0.0)


static func _yaw_of(h: Vector3) -> float:
	return atan2(-h.x, -h.z)


func size() -> float:
	return clampf(0.82 * pow(titan.girth(), 0.40), 0.8, 1.45) * trim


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
	var want := _yaw_of(scene._colony.surge_heading())
	if not titan.fells():
		want += _veer
	trim = move_toward(trim, _room, delta * 0.5)
	var turn := clampf(angle_difference(yaw, want), -TURN * delta, TURN * delta)
	yaw = wrapf(yaw + turn, -PI, PI)
	lean = lerpf(lean, clampf(turn / maxf(delta, 0.0001) * 0.09, -0.2, 0.2), 1.0 - exp(-5.0 * delta))
	_surge(delta, s)
	_wash(delta, s)
	ram_left -= delta
	if ram_left <= 0.0:
		ram_left = 0.1
		_fairway(s)
		_ram(s)
	_sail_fleet(delta, s)
	if strike:
		_strike(s)
	nest_left -= delta
	if nest_left <= 0.0:
		nest_left = maxf(0.4, (1.5 - 0.15 * titan.stage) * arms.haste())
		var nest: Vector3 = lead.position + forward() * 3.4 * s + Vector3.UP * 5.6 * s
		for k in 2 + titan.stage + arms.tier() / 2:
			shots += 1
			arms._launch("shell" if shots % 3 == 0 else "pup", nest, power() * (1.1 if shots % 3 == 0 else 0.8), 0)
	if arms.figures:
		_draw(delta, s)


func _strike(s: float) -> void:
	var f := forward()
	var side := Vector3(-f.z, 0, f.x)
	var p := power()
	arms._sweep(bow() + f * 1.6 * s, (2.5 + 0.6 * full) * s * arms.reach(), p * (2.6 + 2.6 * full), "ram", 0, 10.0 + 5.0 * full)
	for k in 2:
		arms._sweep(lead.position + f * (1.0 + 3.0 * k) * s, 2.2 * s, p * 0.9, "ram", 0, 7.0)
	for k in 2:
		for flank: float in [-1.0, 1.0]:
			arms._sweep(lead.position + f * (0.6 + 3.2 * k) * s + side * flank * 3.5 * s * arms.reach(), 1.9 * s * arms.reach(), p * 0.72, "oar", 0, 6.0)
	for boat in _fleet:
		arms._sweep(boat.pos + (boat.f as Vector3) * 2.0 * boat.size, 3.2 * boat.size, p * 1.1, "ram", 0, 8.0)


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
		if titan.signature() and "pairs" in scene and scene.pairs:
			scene.pairs.draw_wake(bow(), forward(), s)
		if arms.figures:
			arms.InkEffects.mark(scene.get_tree(), &"crack", anchor_at, yaw, wide * 0.5, 4.0)
			arms.InkEffects.play(scene.get_tree(), &"endless_crater", anchor_at, Vector3.ZERO, wide)
			arms.InkEffects.play(scene.get_tree(), &"endless_wave", anchor_at, Vector3.ZERO, wide * 1.5)
			GameFeel.shake_camera(scene.get_tree(), 0.3 + 0.004 * struck)
			GameFeel.hitstop(scene.get_tree(), 0.05, 0.2, 1)
	if anchor > ANCHOR_FLIGHT + ANCHOR_HOLD + 0.4:
		anchor = -1.0


# ------------------------------------------------------------------ the ram
## Where houses stand she bears away from them, to the side that has the more
## water, and where no side has enough of it she draws in her bow.
func _fairway(s: float) -> void:
	_room = 1.0
	if titan.fells():
		_veer = 0.0
		return
	var base := _yaw_of(scene._colony.surge_heading())
	var need := 8.6 * s / trim
	var best := -INF
	var most := 0.0
	var veer := 0.0
	for off: float in VEER:
		for way: float in ([1.0] if off == 0.0 else [signf(_veer + 0.001), -signf(_veer + 0.001)]):
			var turned := base + off * way
			var f := Vector3(-sin(turned), 0, -cos(turned))
			var far := 1.5
			while far < need:
				var at := lead.position + f * far
				if scene._colony.nav.is_blocked_xy(at.x, at.z):
					break
				far += 0.8
			var score := minf(far, need) - off * 2.6
			if score > best + 0.2:
				best = score
				most = minf(far, need)
				veer = off * way
	_veer = veer
	_room = clampf(most / need, 0.58, 1.0)

## A house before the bow is battered, or comes down with everyone in it and is sailed over.
func _ram(s: float) -> void:
	if speed < 0.8 and full <= 0.0:
		return
	var f := forward()
	var tips: Array[Vector3] = []
	for ahead: float in [2.0, 5.2, 8.6]:
		tips.append(lead.position + f * ahead * s)
	for boat in _fleet:
		tips.append(boat.pos + (boat.f as Vector3) * 5.0 * boat.size)
	for tip in tips:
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
	if scene.director.elapsed - float(house.get_meta("battered", -100.0)) < titan.BATTERED:
		return
	rammed += 1
	titan.break_house(house, true)
	arms._sweep(root.global_position, 5.0, power() * 1.6, "ram", 0, 13.0)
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
				arms._hit(p, power() * 0.48, "ram", 0)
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
## The fleet keeps station on both flanks and astern, clear of the flagship's oars
## and of one another. When she comes about they change sides by the shorter way.
const STATIONS := [Vector2(7.8, 2.8), Vector2(-7.8, 2.8), Vector2(4.8, 12.6), Vector2(-4.8, 12.6), Vector2(0.0, 19.0)]   # across, astern

func _sail_fleet(delta: float, s: float) -> void:
	var count := consorts()
	formation = lerp_angle(formation, yaw, 1.0 - exp(-1.3 * delta))
	var f := Vector3.FORWARD.rotated(Vector3.UP, formation)
	var side := Vector3(-f.z, 0, f.x)
	var goals: Array[Vector3] = []
	for i in count:
		# Between houses they keep line astern, in water that she has already sailed.
		goals.append(lead.position + (side * STATIONS[i].x - f * STATIONS[i].y) * s if titan.fells() else arms.along_trail((9.5 + 7.0 * i) * s))
	while _fleet.size() < count:
		_fleet.append({"pos": goals[_fleet.size()], "f": f, "size": 0.12})
	for i: int in [0, 2]:
		if i + 1 < count and titan.fells():
			var a: Vector3 = _fleet[i].pos
			var b: Vector3 = _fleet[i + 1].pos
			if a.distance_to(goals[i + 1]) + b.distance_to(goals[i]) + 3.0 * s < a.distance_to(goals[i]) + b.distance_to(goals[i + 1]):
				var other := _fleet[i]
				_fleet[i] = _fleet[i + 1]
				_fleet[i + 1] = other
	for i in count:
		var boat := _fleet[i]
		var pos: Vector3 = (boat.pos as Vector3).lerp(goals[i], 1.0 - exp(-1.9 * delta))
		if pos.distance_to(goals[i]) > 40.0:
			pos = goals[i]
		if titan.fells():
			pos = _clear(pos, s, i)
		pos.y = 0.0
		var way: Vector3 = (pos - (boat.pos as Vector3)) / maxf(delta, 0.0001)
		boat.pos = pos
		# Along its own way while it is making any, else as she lies.
		var along := f * 5.0 + Vector3(way.x, 0, way.z)
		boat.f = Vector3.FORWARD.rotated(Vector3.UP, lerp_angle(_yaw_of(boat.f), _yaw_of(along), 1.0 - exp(-3.0 * delta)))
		boat.size = move_toward(boat.size, s * (0.46 if i % 2 == 0 else 0.40), delta * 0.4)


## Out of the flagship's water, and out of the other boats'.
func _clear(pos: Vector3, s: float, me: int) -> Vector3:
	var f := forward()
	var near := lead.position + f * clampf((pos - lead.position).dot(f), -3.4 * s, 9.5 * s)
	var off := pos - near
	off.y = 0.0
	if off.length() < 7.2 * s:
		pos = near + (off.normalized() if off.length() > 0.1 else Vector3(-f.z, 0, f.x)) * 7.2 * s
	for k in mini(_fleet.size(), consorts()):
		if k == me:
			continue
		var gap: Vector3 = pos - (_fleet[k].pos as Vector3)
		gap.y = 0.0
		var want := 5.2 * s
		if gap.length() < want:
			pos += (gap.normalized() if gap.length() > 0.1 else f) * (want - gap.length()) * (0.5 if k > me else 1.0)
	return pos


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
	arms.figures.place("wave%d" % drawing, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(swollen, swollen * (0.7 + 0.05 * minf(speed, 8.0) + 0.4 * full), swollen)), lead.position + f * 1.0 * s))
	_wake(lead.position, f, s, 5, drawing, 1.0)
	for i in mini(consorts(), _fleet.size()):
		var boat := _fleet[i]
		var bf: Vector3 = boat.f
		var bs: float = boat.size
		var rock := t + i * 1.7
		var basis := Basis(Vector3.UP, _yaw_of(bf)) * Basis(Vector3.RIGHT, 0.06 * sin(rock * 3.3)) * Basis(Vector3.BACK, 0.08 * sin(rock * 2.3))
		_hull(boat.pos + Vector3.UP * 0.15 * bs * sin(rock * 4.1), basis, bs, 0, rock)
		arms.figures.place("wave%d" % posmod(drawing + i, 3), Transform3D(Basis(Vector3.UP, _yaw_of(bf)).scaled(Vector3.ONE * bs * 1.05), boat.pos + bf * 1.0 * bs))
	if anchor >= 0.0:
		_draw_anchor(s)


## One ship of any size: hull, crew, oars, masts, and a castle when it has one.
func _hull(at: Vector3, body: Basis, s: float, form: int, t: float) -> void:
	var figures: Node = arms.figures
	var flagship := form > 0 or s >= 0.79 and at.distance_squared_to(lead.position) < 1.0
	var scaled := body.scaled(Vector3.ONE * s)
	figures.place("hull", Transform3D(scaled, at))
	if form >= 1:
		figures.place("castle", Transform3D(scaled, at + scaled * Vector3(0, Meshes.DECK - 0.1, Meshes.STERN - 0.95)))
	# The mast is leaned to the page, so that the sail's face is seen over the bow.
	# The small sail is set over the stern, its back to the helm.
	var page := Basis(Vector3.RIGHT, -0.12)
	var up := (page * body).scaled(Vector3.ONE * s)
	var step := at + scaled * Vector3(0, 0.2, -3.3)
	figures.place("mast", Transform3D(up, step))
	if form >= 2:
		figures.place("main", Transform3D((page * body * Basis(Vector3.UP, PI)).scaled(Vector3.ONE * s * 0.44), at + scaled * Vector3(0, 0.9, Meshes.STERN + 0.1)))
	# Tails for oars: a long stroke back through the crowd, a quick one forward.
	var oars := (3 if not flagship else [3, 4, 5, 5, 6, 6][form]) as int
	var beat := fmod(rowed * 0.9 + t * 0.2, 1.0)
	beat = floorf(beat * 10.0) / 10.0
	var pull := smoothstep(0.0, 0.62, beat) if beat < 0.62 else 1.0 - smoothstep(0.62, 1.0, beat)
	var lift := 0.0 if beat < 0.62 else sin((beat - 0.62) / 0.38 * PI)
	for flank: float in [-1.0, 1.0]:
		for k in oars:
			var z := lerpf(1.9, -3.4, (k + 0.5) / oars)
			var sec: Vector3 = Meshes._section(z)
			var swing := lerpf(-0.55, 0.55, pull) + 0.08 * sin(k * 2.0)
			var out := (Vector3(flank * cos(swing), -0.20 + 0.42 * lift, sin(swing)) * 1.0).normalized()
			var long := 3.4 * s * (0.75 if not flagship else 1.0)
			var dir := (body * out).normalized()
			var turned := Basis.looking_at(dir, Vector3.UP)
			figures.place("oar", Transform3D(turned * Basis.from_scale(Vector3(long * 0.62, long * 0.62, long)), at + scaled * Vector3(flank * (sec.x + 0.22), sec.y - 0.3, z)))
	if not flagship:
		_tide(at, body, s, 4, t)
		return
	# A small crew on the helm's two sides, and a lookout or three in the nest.
	for k in 2 + form / 2:
		var flank := float(k % 2 * 2 - 1)
		var z := -0.4 - 0.9 * k
		var hop := absf(sin(t * 6.0 + k * 1.3)) * 0.22
		figures.draw_body("rat", at + scaled * Vector3(flank * Meshes._section(z).x * 0.6, Meshes.DECK + 0.1 + hop, z), atan2(body.z.x, body.z.z) + flank * 0.5, 0.0, 1.15 + 0.12 * s)
	var nest := step + up * Vector3(0, 5.95, 0.12)
	for k in 3:
		var a := TAU * k / 3 + floorf(t * 4.0) * 0.4
		figures.draw_body("rat", nest + Vector3(cos(a) * 0.45, 0.25 * absf(sin(t * 7.0 + k)), sin(a) * 0.45) * s, -a - PI / 2, 0.0, 1.0 + 0.2 * s)
	_tide(at, body, s, 9 + 2 * form, t)


## The rats that follow in its water.
func _tide(at: Vector3, body: Basis, s: float, count: int, t: float) -> void:
	var face := atan2(body.z.x, body.z.z)
	# Three abreast, every other row in the gaps: noses over rumps, like shingles.
	var rows := ceili(count / 3.0)
	for k in count:
		var row := k / 3
		var u := fmod((row + arms.clock * 0.22 * rows) / rows, 1.0)
		var x := (k % 3 - 0.75 - 0.5 * (row % 2)) * lerpf(0.95, 1.7, u)
		var spot := at + Basis(Vector3.UP, face) * Vector3(x, 0, lerpf(Meshes.STERN + 0.6, Meshes.STERN + 5.6, u)) * s
		spot.y = 0.14 * absf(sin(t * 8.0 + k))
		arms.figures.draw_body("rat", spot, face - 0.1 * x, 0.0, 1.5 + 0.34 * s, 0.42)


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
