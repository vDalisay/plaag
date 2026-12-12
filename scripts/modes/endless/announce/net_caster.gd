extends RefCounted
## The swell runs through the beard and the weighted hem together. He
## lifts the net and casts it over the page, then hauls the mesh back in.

const Print := preload("res://scripts/modes/endless/announce/net_caster_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "net_caster"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
const R := 190.0
const SPAN := 42.0
const MESH := PI * 0.25

const LEAD := "M-14 -9 Q-14 -12 -10 -12 L10 -12 Q14 -12 14 -8 L14 8 Q14 12 10 12 L-10 12 Q-14 12 -14 8Z"
const WAVE := [Vector2(-40, 40), Vector2(-40, -430), Vector2(0, -500), Vector2(80, -544), Vector2(180, -542), Vector2(260, -502), Vector2(300, -442), Vector2(296, -392), Vector2(270, -370), Vector2(250, -350), Vector2(262, -300), Vector2(300, -220), Vector2(360, -130), Vector2(410, -40), Vector2(430, 40)]
const CREST := [Vector2(-40, -430), Vector2(0, -500), Vector2(80, -544), Vector2(180, -542), Vector2(260, -502), Vector2(300, -442), Vector2(296, -392), Vector2(270, -370), Vector2(242, -380), Vector2(234, -404)]
const INNER := [[Vector2(-40, -350), Vector2(30, -420), Vector2(110, -458), Vector2(180, -452), Vector2(224, -420), Vector2(232, -384)],
		[Vector2(-40, -270), Vector2(40, -340), Vector2(120, -372), Vector2(180, -360), Vector2(206, -322)],
		[Vector2(-40, -190), Vector2(50, -250), Vector2(130, -272), Vector2(178, -252)]]

static var _made := {}
static var _guard := Mutex.new()


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_rises(k, k.pose(t, 0.0, [0.3, 0.72, 1.1]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [-12.0, 8.0, -3.0, 0.0]), k.pose(t, STRIKE + 0.083, [-14.0, 9.0, -3.0, 0.0]))
	k.push(jolt)
	_sea(k, t, b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_portrait(k, up, t, f)
	if t >= STRIKE + 0.083:
		_lying(k, t)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t)
	if t >= 1.5:
		k.name_at(Vector2(0, 84) + jolt, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


# ------------------------------------------------------------------ the sea
## The sea comes up over the street, black, its crests curling over in bone.
static func _rises(k: Cutter, up: float, f: int) -> void:
	var crest := 780.0 - 840.0 * up
	var ring := [Vector2(k.half + 60, 800), Vector2(-k.half - 60, 800)]
	var n := 10
	for i in n + 1:
		var x := lerpf(-k.half - 60, k.half + 60, float(i) / n)
		ring.append(Vector2(x, crest + 50.0 * sin(i * 2.1 + f * 1.4) + 30.0 * (k.roll(i, 3.0 + f) - 0.5)))
	k.mass(ring, Cutter.INK, 8.0, Cutter.WHITE)
	# The foam thrown over at the top of each crest.
	for i in range(1, n, 2):
		var p: Vector2 = ring[i + 2]
		k.cut(p + Vector2(-36, 4), p + Vector2(30, 34), 14.0, Cutter.WHITE, 18.0)
		k.cut(p + Vector2(-10, -2), p + Vector2(44, 12), 8.0, Cutter.WHITE, 10.0)


## The sea breaking at the corners of the page behind him: a big wave curling over at
## his near side, a smaller one at his far side, lower.
static func _sea(k: Cutter, t: float, b: int) -> void:
	var lift: float = k.pose(t, 0.25, [300.0, 120.0, 30.0, 0.0])
	var room := clampf((k.half - 420.0) / 440.0, 0.5, 1.0)
	# The swell low along the page, running from one wave to the other behind him.
	var swell := []
	for i in 15:
		var x := lerpf(-k.half - 40.0, k.half + 40.0, i / 14.0)
		swell.append(Vector2(x, 558.0 + lift * 0.6 + 14.0 * sin(i * 1.9 + b * 0.5)))
	k.band(k.through(swell, 3), [3.0, 10.0, 12.0, 9.0, 12.0, 10.0, 12.0, 9.0, 12.0, 10.0, 3.0], Cutter.WHITE)
	for i in range(1, 14, 2):
		var p: Vector2 = swell[i]
		k.cut(p + Vector2(-6, 2), p + Vector2(30, -14), 7.0, Cutter.WHITE, 6.0)
	k.push(Vector2(-k.half, 720.0 + lift), 0.0, Vector2(room, room * 1.25))
	_waves(k, b)
	k.pop()
	k.push(Vector2(k.half, 740.0 + lift * 1.3), 0.0, Vector2(-0.8 * room, 0.9 * room))
	_waves(k, b + 1)
	k.pop()


## The big wave at the corner, and a small one breaking lower in front of it.
static func _waves(k: Cutter, b: int) -> void:
	_wave(k, b)
	k.push(Vector2(-20, 0), 0.0, Vector2(0.55, 0.55))
	_wave(k, b + 1)
	k.pop()


## A wave: black water, its crest lit broad over to the curl with the spray breaking
## off it, the lines of the water inside following the curl in, its face lit in two.
static func _wave(k: Cutter, b: int) -> void:
	var sway := 4.0 if b % 2 else -4.0
	k.mass(WAVE, Cutter.INK)
	var thick := [[2.0, 10.0, 13.0, 12.0, 8.0, 2.0], [2.0, 8.0, 10.0, 7.0, 2.0], [2.0, 6.0, 7.0, 2.0]]
	for i in INNER.size():
		k.band(k.through(INNER[i], 4), thick[i], Cutter.WHITE)
	k.band(k.through([Vector2(254, -336), Vector2(280, -270), Vector2(320, -196), Vector2(360, -140)], 4), [2.0, 10.0, 12.0, 4.0], Cutter.WHITE)
	k.band(k.through([Vector2(374, -112), Vector2(404, -50), Vector2(424, 16)], 4), [2.0, 8.0, 2.0], Cutter.WHITE)
	var crest := k.through(CREST, 4)
	k.band(crest, [4.0, 22.0, 36.0, 42.0, 40.0, 34.0, 26.0, 16.0, 8.0, 2.0], Cutter.WHITE)
	# The spray: a row of notches breaking off the crest, and drops flung beyond them.
	for i in 7:
		var u := 0.16 + 0.07 * i
		var p: Vector2 = k.along(crest, u)
		var way: Vector2 = k.way(crest, u)
		var out := way.orthogonal()
		k.cut(p + out * 8.0, p + out * (30.0 + 16.0 * k.roll(i, 5.0)) + way * (14.0 + sway), 11.0 - i * 0.6, Cutter.WHITE, 4.0)
	for i in 4:
		var u := 0.22 + 0.1 * i
		var p: Vector2 = k.along(crest, u)
		var way: Vector2 = k.way(crest, u)
		k.round(p + way.orthogonal() * (64.0 + 14.0 * k.roll(i, 8.0)) + way * (26.0 + sway), 7.0 - i * 0.8, Cutter.WHITE, 0.0, Cutter.INK, i + 2.0, 1.0, 7)

static func _portrait(k: Cutter, up: float, t: float, f: int) -> void:
	var swell := sin(4.6 * t)
	k.bust(up, -126.0, swell)
	k.impression(Print.BODY)
	k.impression(Print.BEARD, Vector2(159, 108), -0.042 * swell)
	# Finer locks beside the long wedges swing with a beat of delay.
	var breeze := sin(t * 4.6 - 0.72)
	k.cut(Vector2(151, 129), Vector2(142 + 4 * breeze, 188), 1.6, Cutter.WHITE, 2.0)
	k.cut(Vector2(165, 121), Vector2(164 + 6 * breeze, 167), 1.1, Cutter.WHITE, 2.0)
	if t < HURL:
		var turn: float = k.pose(t, DRAW, [0.0, 0.28, 0.47])
		var lift: float = k.pose(t, CATCH, [77.0, 34.0, -6.0, 0.0])
		k.impression(Print.NET, Vector2(236, 145), turn + swell * 0.086, Vector2(0, lift - turn * 75.0))
		for i in 6:
			var age := fposmod(f * 0.096 + i * 0.41, 1.0)
			var at := Vector2(201 + 14 * i + swell * 7.0, 188 + age * 120)
			k.cut(at, at + Vector2(-2, 12.0 * (1.0 - age)), 2.3, Cutter.WHITE)
	else:
		k.path("M188 287L204 187 214 139 227 131 231 153 261 117 268 124 250 152 269 139 273 146 248 168 224 254 220 296Z", Cutter.INK, 2.1)
		k.cut(Vector2(218, 180), Vector2(242, 165), 4.0, Cutter.WHITE)
	k.end_bust()


static func _outline(r: float) -> Array:
	var out := []
	for j in 48:
		var a := TAU * j / 48.0
		var sag := 0.93 + 0.07 * cos(a * 12.0)
		out.append(Vector2.from_angle(a) * r * sag * (0.985 + 0.03 * Cutter.roll(j, 4.0)))
	return out


## A cast net, open, at `at`: its mesh, its lead line and its leads.
static func _net(k: Cutter, at: Vector2, r: float, turn: float, squash: float, ink: int, wide: float, leads: int) -> void:
	k.push(at, 0.0, Vector2(1.0, squash))
	var span := SPAN * r / R
	var m := int(r / span) + 1
	for side in 2:
		var a := Vector2.from_angle(MESH + turn + side * PI * 0.5)
		var o := a.orthogonal()
		for i in range(-m, m + 1):
			var off := i * span
			var inside := r * 0.94
			if absf(off) >= inside - 4.0:
				continue
			var half := sqrt(inside * inside - off * off)
			if ink == Cutter.WHITE:
				k.band([o * off - a * half, o * off + a * half], [wide, wide], ink, 3.0, Cutter.INK)
			else:
				k.band([o * off - a * half, o * off + a * half], [wide, wide], ink)
	var rim := []
	for p: Vector2 in _outline(r):
		rim.append(p.rotated(turn))
	rim.append(rim[0])
	k.band(rim, [wide * 1.6, wide * 1.6], ink if ink == Cutter.INK else Cutter.WHITE, 3.0 if ink == Cutter.WHITE else 0.0, Cutter.INK)
	for j in 12:
		var a := TAU * j / 12.0 + turn
		k.push(Vector2.from_angle(a) * r, a + PI * 0.5)
		k.path(LEAD, leads, 4.0, Cutter.INK)
		k.pop()
	k.pop()


## The net cast, flying open at us.
static func _flying(k: Cutter, t: float) -> void:
	var from := Vector2(-8, 494)
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.55), from.lerp(hit, 0.85)])
	var r: float = k.pose(t, HURL, [0.75 * R, 1.0 * R])
	var squash: float = k.pose(t, HURL, [0.62, 0.86])
	var turn: float = k.pose(t, HURL, [0.5, 0.2])
	# Streaks back up the way it came, from where he swung it.
	var back := Vector2(0.2, -1.0).normalized()
	for i in 3:
		var side := back.orthogonal() * (i - 1) * 40.0
		k.cut(at + back * r * squash * 0.9 + side, at + back * (r * squash + 90.0 + 30.0 * i) + side, 9.0, Cutter.WHITE)
	_net(k, at, r, turn, squash, Cutter.WHITE, 6.0, Cutter.FOE)


## It falls on us: one drawing the other way round.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, R * 1.1, 1300.0, 36, 9.0, Cutter.INK, 0.0, TAU, 0.8)
	_net(k, hit, R * 1.06, 0.0, 1.0, Cutter.INK, 10.0, Cutter.INK)


## The net lies over the page, the line from it back to his fist; the page starts to
## part along its mesh.
static func _lying(k: Cutter, t: float) -> void:
	var hit := _hit(k.half)
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var wide: float = [5.0, 7.0, 8.0, 9.0][step]
	k.band([_hauled(), hit], [12.0, 8.0], Cutter.WHITE, 4.0, Cutter.INK)
	_net(k, hit, R, 0.0, 1.0, Cutter.WHITE, wide, Cutter.FOE)
	if step >= 2:
		# The knots, where the page gives first.
		var e1 := Vector2.from_angle(MESH)
		var e2 := e1.orthogonal()
		var m := int(R / SPAN) + 1
		for i in range(-m, m + 1):
			for j in range(-m, m + 1):
				var p := e1 * i * SPAN + e2 * j * SPAN
				if p.length() < R * 0.86:
					k.round(hit + p, wide * 0.9, Cutter.WHITE, 0.0, Cutter.INK, i * 7.0 + j, 1.0, 6)


# ------------------------------------------------------------------ how it goes
## Where the net falls: off his face, over his far side.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(500.0, half - 180.0), 300.0)


## Where his fist is when the net has gone: the meshes are hauled to it.
static func _hauled() -> Vector2:
	return Vector2(62, 474)


## The meshes of the net cut out of the page, the middle of each, and the rest of the
## page in pieces round the net.
static func _shape(half: float) -> Dictionary:
	_guard.lock()
	if _made.has(half):
		var known: Dictionary = _made[half]
		_guard.unlock()
		return known
	var hit := _hit(half)
	var ring := PackedVector2Array()
	for p: Vector2 in _outline(R):
		ring.append(hit + p)
	var e1 := Vector2.from_angle(MESH)
	var e2 := e1.orthogonal()
	var m := int(R / SPAN) + 1
	var cells := []
	var middles := []
	for i in range(-m, m):
		for j in range(-m, m):
			var o := hit + e1 * i * SPAN + e2 * j * SPAN
			var quad := PackedVector2Array([o, o + e1 * SPAN, o + (e1 + e2) * SPAN, o + e2 * SPAN])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(quad, ring):
				if part.size() < 3:
					continue
				var middle := Vector2.ZERO
				for p in part:
					middle += p
				cells.append(Array(part))
				middles.append(middle / part.size())
	var far := (half * 2.0 + 900.0) * 1.6
	var rest := []
	for s in 8:
		var piece := []
		for j in 7:
			piece.append(ring[(s * 6 + j) % 48])
		piece.append(hit + Vector2.from_angle(TAU * (s * 6 + 6) / 48.0) * far)
		piece.append(hit + Vector2.from_angle(TAU * (s * 6) / 48.0) * far)
		rest.append(piece)
	var made := {"cells": cells, "middles": middles, "rest": rest}
	_made[half] = made
	_guard.unlock()
	return made


static func pieces(half: float) -> Array:
	var g := _shape(half)
	var out: Array = g.cells.duplicate()
	out.append_array(g.rest)
	return out


static func behind(_t: float) -> int:
	return -1


## The meshes go first, hauled in to his fist, the middle of the net before its edge,
## drawing in small as they come; a drawing later the rest of the page falls away.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	var g := _shape(half)
	var cells: int = g.cells.size()
	if i < cells:
		var middle: Vector2 = g.middles[i]
		var wait := 0.14 * (middle - _hit(half)).length() / R
		var v := clampf((u - wait) / (1.0 - wait), 0.0, 1.0)
		var s := 1.0 - 0.72 * v
		return Transform2D((0.5 if i % 2 else -0.4) * v, Vector2(s, s), 0.0, (_hauled() - middle) * v)
	var j := i - cells
	var v := maxf(0.0, u - 0.3) / 0.7
	var out := Vector2.from_angle(TAU * (j * 6 + 3) / 48.0)
	return Transform2D((0.4 if j % 2 else -0.35) * v, out * 150.0 * v + Vector2(0, 900.0 * v * v))
