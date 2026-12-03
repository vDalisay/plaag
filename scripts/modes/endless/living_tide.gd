extends RefCounted
## The Living Tide. The whole Colony rears into one breaking wave: width, height
## and reach come from how many rats there are, and every one of them is in it. It
## gathers before the Lead Rat, rolls down the street with the Crowd on its face,
## breaks, and runs back into the swarm. Surge throws it: at once, farther and the
## way the Lead Rat is heading.

const Figures := preload("res://scripts/modes/endless/tide_figures.gd")
const CRESTS := [1, 1, 2, 2, 3, 3]
const SHARES := [Vector2(1, 1), Vector2(0.62, 1), Vector2(0.5, 0.78)]     # of the rats
const SIZES := [[1.0], [1.0, 0.72], [1.0, 0.76, 0.6]]
const FOLLOWS := 0.62           # seconds between two crests
const GATHER := 0.85
const BREAK := 0.46
const LIES := 0.22
const BACK := 0.95
const CLEAR := 3.2              # paper kept before the Lead Rat
const CARRIED := 90             # people on its face at once
const BROKEN := 320             # it can break over at once
const CUT := 24                 # points of the outline (tide_figures.gd)
const SLICE := 260              # rats sent where they broke, in one frame
const GREAT := 1.28

var titan: Node
var arms: Node
var scene: Node
var lead: Node3D
var page: Figures
var t := -1.0                   # seconds into this one, or none
var wait := 0.4
var thrown := false             # by Surge
var tides := 0
var gather := GATHER
var at := Vector3.ZERO          # the Lead Rat as it set off
var heading := Vector3.FORWARD
var width := 0.0
var height := 0.0
var reach := 0.0
var speed := 0.0
var crests: Array[Dictionary] = []
var flow := 0.0
var _held := false
var _drawn := -1
var _carried := {}
var _crushed: Array = []        # [person, power]
var _homing: Array = []         # rats still to be sent where they broke
var _bite_left := 0.0
var _house_left := 0.0
var _spray: Array[Dictionary] = []
var _rumble := 0.0
var _leap := 0.0
var _share := Vector2.ONE


func _init(owner: Node) -> void:
	titan = owner
	arms = titan.arms
	scene = titan.scene
	lead = titan.lead
	if arms.figures:
		page = Figures.new()
		arms.figures.add_child(page)
		page.setup(arms.figures)
	lead.connect("died", _put_away)


func mass() -> float:
	return scene._colony.adult_count + 0.6 * scene._colony.pup_count


func power() -> float:
	return 30.0 * arms.effects.amount("press") * arms.scale_damage() * (1.0 + 0.0022 * mass()) * (1.0 + 0.12 * titan.stage)


## Six metres wide with the first thirty rats and as wide as any street with all.
func _measure() -> void:
	var n := maxf(8.0, mass())
	var swell: float = (1.0 + 0.05 * titan.stage) * lerpf(1.0, arms.reach(), 0.5)
	var great: bool = titan.stage >= 2 and tides % (4 if titan.stage < 4 else 3) == 0
	width = 0.90 * sqrt(n) * swell * (1.12 if great else 1.0)
	height = 0.58 * pow(n, 0.335) * swell * (GREAT if great else 1.0)
	reach = (5.0 + 0.46 * sqrt(n)) * swell * (1.25 if thrown else 0.85)
	speed = 10.5 + 0.22 * reach + (5.0 if thrown else 0.0)


func rearing() -> bool:
	return t >= 0.0


func tick(delta: float, _strike: bool) -> void:
	var pressed: bool = lead.surging and not _held
	_held = lead.surging
	wait -= delta
	if t < 0.0:
		if pressed or wait <= 0.0:
			_rear(pressed)
	elif pressed and not thrown and crests[0].phase != "back":
		_throw()
	elif pressed and crests[0].phase == "back" and wait < 2.0:
		_rear(true)
	if t >= 0.0:
		_roll_on(delta)
	_settle(delta)
	_crush()
	_send_home()
	if page:
		_draw(delta)


func _rear(by_surge: bool) -> void:
	tides += 1
	t = 0.0
	thrown = by_surge
	gather = 0.42 if by_surge else GATHER
	at = lead.position
	heading = scene._colony.heading if by_surge else _thickest()
	_measure()
	var sizes: Array = SIZES[CRESTS[titan.stage] - 1]
	_share = SHARES[sizes.size() - 1]
	crests.clear()
	for k in sizes.size():
		crests.append({"size": sizes[k], "wait": FOLLOWS * k, "front": 0.0, "phase": "gather", "t": 0.0, "up": 0.0, "curl": 0.0, "flat": 0.0, "m": 0.0, "hit": {}})
	wait = maxf(1.6, 4.6 * arms.haste() - 0.25 * titan.stage)
	_homing.clear()
	if page:
		page.street(at, _boxes())


## Surge takes over one that had set off by itself.
func _throw() -> void:
	thrown = true
	var lead_crest := crests[0]
	if lead_crest.phase == "gather":
		heading = scene._colony.heading
		gather = minf(gather, float(lead_crest.t) + 0.2)
	_measure()


## Where the Crowd is thickest, the way the Lead Rat is heading for choice.
func _thickest() -> Vector3:
	var ahead: Vector3 = scene._colony.heading
	ahead.y = 0.0
	ahead = ahead.normalized() if ahead.length_squared() > 0.01 else Vector3.FORWARD
	var score := PackedFloat32Array()
	score.resize(8)
	for p in arms.prey:
		if is_instance_valid(p):
			var off: Vector3 = p.global_position - lead.position
			if off.length_squared() < 26.0 * 26.0:
				score[posmod(roundi((atan2(-off.x, -off.z) - atan2(-ahead.x, -ahead.z)) / (TAU / 8.0)), 8)] += 1.0
	var best := 0
	var most := -1.0
	for k in 8:
		var worth := (score[k] + 0.5 * (score[posmod(k - 1, 8)] + score[(k + 1) % 8])) * (1.0 + 0.45 * cos(TAU * k / 8.0)) + 0.01 * cos(TAU * k / 8.0)
		if worth > most:
			most = worth
			best = k
	return ahead.rotated(Vector3.UP, TAU * best / 8.0)


func side() -> Vector3:
	return Vector3(-heading.z, 0, heading.x)


func _tall(c: Dictionary) -> float:
	return height * float(c.size)


func _wide(c: Dictionary) -> float:
	return width * lerpf(1.0, float(c.size), 0.6)


## The foot of its back: how far behind the crest it begins.
func _back(c: Dictionary) -> float:
	return 1.25 * _tall(c) + 0.6


func _roll_on(delta: float) -> void:
	t += delta
	flow += delta * 1.15
	var over := true
	for k in crests.size():
		var c := crests[k]
		if t < float(c.wait):
			over = false
			continue
		c.t += delta
		var start := CLEAR + _back(c)
		match c.phase:
			"gather":
				var q := minf(1.0, float(c.t) / gather)
				if k == 0:
					at = lead.position
				c.front = start
				c.m = smoothstep(0.0, 0.75, q)
				c.up = smoothstep(0.25, 1.0, q) * (1.0 + 0.12 * sin(PI * q))
				c.curl = lerpf(0.0, 0.42, smoothstep(0.5, 1.0, q))
				if q >= 1.0:
					c.phase = "roll"
					c.t = 0.0
					if page:
						GameFeel.shake_camera(scene.get_tree(), 0.10 + 0.02 * height)
			"roll":
				c.front += speed * delta
				c.up = 1.0
				c.curl = lerpf(0.42, 0.84, smoothstep(0.0, reach, float(c.front) - start))
				_wash(c, delta)
				if float(c.front) - start >= reach:
					c.phase = "break"
					c.t = 0.0
			"break":
				var q := minf(1.0, float(c.t) / BREAK)
				c.front += speed * delta * (1.0 - q) * 0.8
				c.curl = lerpf(0.84, 1.0, minf(1.0, q * 3.0))
				var was: float = c.flat
				c.flat = pow(clampf((q - 0.22) / 0.62, 0.0, 1.0), 2.2)
				if was < 0.5 and c.flat >= 0.5:
					_break_over(c, k)
				if q >= 1.0:
					c.phase = "lie"
					c.t = 0.0
			"lie":
				if c.t >= LIES:
					c.phase = "back"
					c.t = 0.0
			"back":
				c.m = maxf(0.0, 1.0 - float(c.t) / BACK)
				c.up = maxf(0.2, 1.0 - float(c.t) / BACK)
		over = over and c.phase == "back" and float(c.m) <= 0.0
	if over:
		_put_away()


func _put_away() -> void:
	t = -1.0
	if page:
		page.hide()
		scene._colony._adult_mmi.show()
		scene._colony._pup_mmi.show()


## Where somebody stands to crest `c`: across it, and ahead of its front there.
func _stand(c: Dictionary, p: Vector3) -> Vector2:
	var off := p - at
	var across := off.dot(side())
	var a := 2.0 * across / _wide(c)
	return Vector2(across, off.dot(heading) - float(c.front) + a * a * 0.13 * _wide(c))


## Whoever it reaches rides its face, and against a wall it heaps them up.
func _wash(c: Dictionary, delta: float) -> void:
	var tall := _tall(c)
	var wide := _wide(c)
	var front := at + heading * float(c.front)
	var taken := 0
	_bite_left -= delta
	var bites := _bite_left <= 0.0
	if bites:
		_bite_left = 0.16
	arms.blast_at = front - heading * 3.0
	arms.blast_force = 6.0
	var p0 := power()
	for p in arms.around(front, wide * 0.5 + 1.5 + tall * 0.5):
		if taken >= CARRIED or not is_instance_valid(p):
			continue
		var s := _stand(c, p.position)
		if absf(s.x) > wide * 0.5 or s.y < -1.8 or s.y > 0.8 + 1.1 * tall:
			continue
		var fresh: bool = not c.hit.has(p.get_instance_id())
		if fresh:
			c.hit[p.get_instance_id()] = true
			arms._hit(p, p0 * 0.9, "tide", 0)
			if not is_instance_valid(p):
				continue
		if not (p.is_in_group("crowd") or p.is_in_group("prey")) or p.get("held"):
			continue
		taken += 1
		var id: int = p.get_instance_id()
		var luck := fposmod(id * 0.618034, 1.0)
		var goal: Vector3 = p.position + heading * speed * delta * (1.0 if s.y > 0.2 + luck * 1.1 * tall else 1.6)
		goal += side() * sin(arms.clock * 5.0 + luck * TAU) * delta * 1.4
		var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(goal.x, goal.z))
		var pinned := Vector2(goal.x, goal.z).distance_squared_to(flat) > 0.02
		p.position.x = flat.x
		p.position.z = flat.y
		var top := 0.4 + luck * (1.9 if pinned else 0.95 * tall)
		p.position.y = move_toward(p.position.y, top, delta * (5.0 + tall))
		_carried[id] = arms.clock
		if pinned and bites:
			arms._hit(p, p0 * 0.5, "tide", 0)
	arms.blast_force = 0.0
	_house_left -= delta
	if _house_left <= 0.0:
		_house_left = 0.12
		_houses(c)
	if page and _spray.size() < 40:
		_leap -= delta
		if _leap <= 0.0:
			_leap = 0.9 / wide
			var u := randf_range(0.06, 0.94)
			var lip := front + side() * (u - 0.5) * wide + heading * tall * 0.9 + Vector3.UP * tall * _env(u, c, 0)
			_spray.append({"from": lip, "go": heading * (speed + randf_range(2.0, 5.0)) + side() * randf_range(-2.0, 2.0), "t": 0.0, "fall": lip.y, "up": randf_range(0.2, 0.6) * tall, "size": randf_range(1.5, 2.2), "kind": "rat"})
	_rumble -= delta
	if page and _rumble <= 0.0:
		_rumble = 0.14
		GameFeel.shake_camera(scene.get_tree(), 0.03 + 0.012 * tall)
		# What it drags along at the foot.
		var off := randf_range(-0.45, 0.45) * wide
		arms.InkEffects.run_dust_at(scene.get_tree(), front + side() * off + heading * 1.2, -heading, 1.4)


func _houses(c: Dictionary) -> void:
	var front := at + heading * float(c.front)
	var cell: Vector2i = scene.coordinate_at(front)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house == null or not is_instance_valid(house):
					continue
				var s := _stand(c, (lot.root as Node3D).global_position)
				if absf(s.x) < _wide(c) * 0.5 - 1.0 and absf(s.y) < 2.0:
					titan.break_house(house, true)


## It comes down.
func _break_over(c: Dictionary, k: int) -> void:
	var tall := _tall(c)
	var wide := _wide(c)
	var front := at + heading * float(c.front)
	var p0 := power() * 2.2 * (1.3 if thrown else 1.0)
	arms.blast_at = front - heading * 2.0
	for p in arms.around(front + heading * tall * 0.6, wide * 0.5 + tall):
		if _crushed.size() >= BROKEN:
			break
		if is_instance_valid(p):
			var s := _stand(c, p.position)
			if absf(s.x) < wide * 0.52 and s.y > -1.2 * tall and s.y < 2.0 * tall + 0.8:
				_crushed.append([p, p0])
	for n in maxi(1, roundi(wide / 9.0)):
		var spot := front + heading * tall * 0.9 + side() * ((n + 0.5) / maxi(1, roundi(wide / 9.0)) - 0.5) * wide
		scene.crowd.siege.struck(spot, 4.5 + tall * 0.4, p0)
	# Every rat that was in it is now where it broke.
	if k == 0:
		_homing = Array(scene._colony.sim.rat_ids())
		_homing.reverse()
	if not page:
		return
	GameFeel.hitstop(scene.get_tree(), 0.03 + 0.005 * tall, 0.2, 1)
	GameFeel.shake_camera(scene.get_tree(), minf(0.55, 0.16 + 0.06 * tall))
	var marks := clampi(roundi(wide / 6.0), 1, 5)
	for n in marks:
		var spot := front + heading * tall * 1.3 + side() * ((n + 0.5) / marks - 0.5) * wide * 0.9
		arms.InkEffects.play(scene.get_tree(), &"endless_crater", spot, Vector3.ZERO, 2.4 + tall * 0.5)
		if n % 2 == 0:
			arms.InkEffects.mark(scene.get_tree(), &"crack", spot, randf() * TAU, 1.2 + tall * 0.3, 2.6)
	for n in clampi(roundi(wide * 1.1), 6, 34):
		var off := randf_range(-0.5, 0.5) * wide
		_spray.append({"from": front + heading * tall * 1.3 + side() * off, "go": (heading * randf_range(0.5, 1.4) + side() * randf_range(-0.6, 0.6)) * (2.0 + tall), "t": 0.0,
			"up": randf_range(0.5, 1.2) * (0.8 + 0.45 * tall), "size": randf_range(1.5, 2.3), "kind": "claw" if n % 3 == 0 else "rat"})


func _crush() -> void:
	arms.blast_force = 9.0 + height
	while _crushed.size() and arms.hits < arms.HIT_BUDGET:
		var row: Array = _crushed.pop_back()
		if is_instance_valid(row[0]):
			arms._hit(row[0], row[1], "tide", 0)
	arms.blast_force = 0.0


## The rats that broke there run home from there.
func _send_home() -> void:
	if _homing.is_empty() or crests.is_empty():
		return
	var sim: ColonySim = scene._colony.sim
	var total := _homing.size()
	for n in mini(SLICE, total):
		var i := sim.rat_count() - _homing.size()
		var id: int = _homing.pop_back()
		if not sim.has_rat(id):
			continue
		var u := fposmod(0.5 + i * 0.8191725134, 1.0)
		var v := fposmod(0.5 + i * 0.6710436067, 1.0)
		var w := fposmod(0.5 + i * 0.5497004779, 1.0)
		var c := crests[0 if w < _share.x else (1 if w < _share.y else 2)]
		var a := absf(2.0 * u - 1.0)
		var spot := at + heading * (float(c.front) - a * a * 0.13 * _wide(c) + lerpf(-_back(c), 1.6 * _tall(c), v)) + side() * (u - 0.5) * _wide(c)
		var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(spot.x, spot.z))
		sim.set_rat_position(id, Vector3(flat.x, 0.0, flat.y))


## Those it has let go of come down.
func _settle(delta: float) -> void:
	for id: int in _carried.keys():
		if arms.clock - float(_carried[id]) < 0.08:
			continue
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		if p == null or p.position.y <= 0.02:
			if p != null:
				p.position.y = 0.0
			_carried.erase(id)
			continue
		p.position.y = maxf(0.0, p.position.y - delta * 8.0)


## What stands in the street before it, as [into it, plan, height].
func _boxes() -> Array:
	var out := []
	var cell: Vector2i = scene.coordinate_at(at)
	for x in range(-2, 3):
		for z in range(-2, 3):
			var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house == null or not is_instance_valid(house) or house.fallen:
					continue
				var tall: float = house._roof_base.y + house._roof_rise * 0.72
				out.append([(lot.root as Node3D).global_transform.orthonormalized().affine_inverse(), lot.size, tall if tall > 1.0 else 5.0])
	return out


# ------------------------------------------------------------------ the drawing
## Its outline: up its back, over the crest, and round to the lip.
func _outline(c: Dictionary) -> PackedVector2Array:
	var tall := _tall(c) * float(c.up)
	var back := _back(c)
	var pts := PackedVector2Array()
	for i in 14:
		var q := i / 13.0
		pts.append(Vector2(-back * (1.0 - q), 0.15 + tall * pow(q, 1.6) + 0.05 * tall * sin(q * 10.0 - arms.clock * 9.0) * q * (1.0 - q) * 2.0))
	var way := atan2(1.6 * tall, back)
	# Out over the street, then down: what hangs over is what the page sees.
	var step := 1.75 * _tall(c) * lerpf(0.35, 1.0, float(c.up)) / 10.0
	for i in 10:
		way -= float(c.curl) * 2.75 * (0.55 + 0.09 * i) / 10.0
		pts.append(pts[-1] + Vector2(cos(way), sin(way)) * step)
	var flat: float = c.flat
	if flat > 0.0:
		for i in CUT:
			var v := i / float(CUT - 1)
			var lie := Vector2(lerpf(-back, 2.0 * _tall(c), v), 0.22 + 0.16 * _tall(c) * float(c.up) * sin(PI * pow(v, 1.8)))
			pts[i] = pts[i].lerp(lie, flat)
	for i in CUT:
		pts[i].y = maxf(0.12, pts[i].y)
	return pts


func _env(u: float, c: Dictionary, k: int) -> float:
	var a := absf(2.0 * u - 1.0)
	return pow(maxf(0.0, 1.0 - a * a * a), 0.6) * (0.9 + 0.1 * sin(u * _wide(c) * 0.55 + k * 2.1 + floorf(arms.clock * 12.0) / 12.0 * 1.9))


## Where (u, v) of crest `k` is: the place, the way it runs there, and out of it.
func _point(u: float, v: float, c: Dictionary, k: int, pts: PackedVector2Array) -> Array:
	var f := v * (CUT - 1)
	var i := mini(CUT - 2, int(f))
	var s := pts[i].lerp(pts[i + 1], f - i)
	var run := (pts[i + 1] - pts[i]).normalized()
	var e := _env(u, c, k)
	var a := absf(2.0 * u - 1.0)
	var kx := 0.35 + 0.65 * e
	var base := at + side() * (u - 0.5) * _wide(c) + heading * (float(c.front) - a * a * 0.13 * _wide(c))
	var p := base + heading * s.x * kx
	p.y = s.y * e + page.roof(base + heading * minf(s.x, 0.4) * kx)
	return [p, (heading * run.x + Vector3.UP * run.y).normalized(), (Vector3.UP * run.x - heading * run.y).normalized()]


func _draw(delta: float) -> void:
	for i in range(_spray.size() - 1, -1, -1):
		var s := _spray[i]
		s.t += delta / 0.62
		if s.t >= 1.0:
			_spray.remove_at(i)
			continue
		var q := floorf(float(s.t) * 7.0) / 7.0
		var go: Vector3 = s.go
		var p: Vector3 = s.from + go * q * 0.62 + Vector3.UP * (float(s.up) * 4.0 * q * (1.0 - q) + 0.1 - float(s.get("fall", 0.0)) * q * q)
		arms.figures.draw_body(s.kind, p, atan2(-go.x, -go.z), 0.0, s.size, 0.9 - 1.8 * q if s.kind == "rat" else 0.4 - q)
	if t < 0.0:
		return
	var colony: Node = scene._colony
	var fresh := not page.visible
	if fresh:
		page.show()
		colony._adult_mmi.hide()
		colony._pup_mmi.hide()
	var drawing := floori(arms.clock * 12.0)
	var lines: Array[PackedVector2Array] = []
	var moving := fresh
	for k in crests.size():
		var c := crests[k]
		lines.append(_outline(c))
		page.outline(k, lines[k])
		page.crest(k, c.front, _wide(c), c.m, _tall(c))
		moving = moving or (float(c.m) < 1.0)
	for k in range(crests.size(), Figures.CRESTS):
		page.crest(k, 0.0, 0.1, 0.0, 0.0)
	if moving or drawing != _drawn:
		page.rats(colony.sim.rat_positions(false), colony.sim.rat_positions(true))
	_drawn = drawing
	var clock := drawing / 12.0
	page.draw(at, heading, lead.position, clock, floorf(flow * 12.0) / 12.0, _share, -1.0 if crests[0].phase == "back" else 1.0, 1.5)
	for k in crests.size():
		_trim(crests[k], k, lines[k], drawing)


## The great ones along the lip, and the tails for foam.
func _trim(c: Dictionary, k: int, pts: PackedVector2Array, drawing: int) -> void:
	if float(c.m) < 0.95 or float(c.up) < 0.5 or c.phase == "back":
		return
	var tall := _tall(c)
	var wide := _wide(c)
	var heads := clampi(roundi(wide / (2.0 + 0.62 * tall)), 1, 8)
	for n in heads:
		var u := (n + 0.5 + 0.22 * sin(n * 5.1 + k)) / heads
		var e := _env(u, c, k)
		var v := 0.74 + 0.05 * sin(n * 2.7 + drawing / 3) if c.phase != "break" else 0.84
		var where := _point(u, v, c, k, pts)
		var z: Vector3 = -(where[1] as Vector3).rotated(side(), 0.25)
		var size := (1.7 + 0.50 * tall) * (0.65 + 0.4 * e) * (0.85 + 0.3 * fposmod(n * 0.618, 1.0))
		var b := Basis(z.cross(where[2] as Vector3).normalized() * -1.0, (where[2] as Vector3).rotated(side(), 0.25), z).orthonormalized()
		arms.figures.place("crest%d" % ((n + drawing / 2) % 3), Transform3D(b.scaled(Vector3.ONE * size), where[0]))
	var claws := clampi(roundi(wide * 1.3), 5, 48)
	for n in claws:
		var u := (n + 0.5 + 0.3 * sin(n * 7.7)) / claws
		var e := _env(u, c, k)
		if e < 0.25:
			continue
		var tip := _point(u, 0.99 - 0.05 * (n % 3), c, k, pts)
		var fan := sin(n * 3.3 + drawing * 1.7) * 0.35
		var run := (tip[1] as Vector3).rotated(Vector3.UP, fan)
		var y: Vector3 = tip[2]
		var z := -run
		var b := Basis(y.cross(z), y, z).orthonormalized()
		arms.figures.place("claw", Transform3D(b.scaled(Vector3.ONE * (1.0 + 0.34 * tall) * (0.75 + 0.3 * sin(n * 1.9 + drawing * 0.9))), tip[0]))