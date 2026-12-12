extends RefCounted
## Her shawl wakes one pair of eyes at a time. The cat on her shoulder
## crouches first, springs across her face and tears the page with three claws.

const Print := preload("res://scripts/modes/endless/announce/mother_of_cats_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "mother_of_cats"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
const SPREAD := 74.0
const LEAN := 0.16
const TORN := 30.0
const RUNS := [Vector2(60, 470), Vector2(20, 540), Vector2(90, 500)]

const LEAPER := "M-224 -14 Q-164 -72 -40 -62 Q60 -58 126 -82 L144 -128 L170 -88 L200 -118 L202 -72 Q246 -50 240 -8 Q232 24 198 32 L150 34 Q120 44 100 64 L60 44 Q0 34 -80 44 L-140 72 L-204 62 Q-234 30 -224 -14Z"
const EYE := "M-30 0 Q-2 -17 30 -2 Q2 15 -30 0Z"
const SLIT := "M2 -13 Q7 0 2 13 Q-3 0 2 -13Z"


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_tide(k, k.pose(t, 0.0, [0.34, 0.7, 1.08]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [14.0, -9.0, 4.0, 0.0]), k.pose(t, STRIKE + 0.083, [18.0, -11.0, 5.0, 0.0]))
	k.push(jolt)
	_eyes(k, t, b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_portrait(k, up, t, f)
	if t >= STRIKE + 0.083:
		_gashes(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_leaping(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


# ------------------------------------------------------------------ the dark
## The dark comes up the page as a tide of cats' heads, their ears up against the
## street, eyes already in some of them.
static func _tide(k: Cutter, rise: float, f: int) -> void:
	var edge := 770.0 - 850.0 * rise
	var ring := [Vector2(k.half + 60, 820), Vector2(-k.half - 60, 820)]
	var n := 9
	var heads := []
	for i in n:
		var x0 := lerpf(-k.half - 60, k.half + 60, float(i) / n)
		var x1 := lerpf(-k.half - 60, k.half + 60, float(i + 1) / n)
		var w := x1 - x0
		var y := edge + 60.0 * (k.roll(i, 2.0) - 0.5)
		var ear := 46.0 + 30.0 * k.roll(i, 4.0)
		var tip := 14.0 * (k.roll(i, 6.0 + f % 2) - 0.5)
		ring.append(Vector2(x0, y + 60.0))
		ring.append(Vector2(x0 + w * 0.08, y + 10.0))
		ring.append(Vector2(x0 + w * 0.14, y - 20.0))
		ring.append(Vector2(x0 + w * 0.2 + tip, y - 20.0 - ear))
		ring.append(Vector2(x0 + w * 0.34, y - 34.0))
		ring.append(Vector2(x0 + w * 0.5, y - 40.0))
		ring.append(Vector2(x0 + w * 0.66, y - 34.0))
		ring.append(Vector2(x0 + w * 0.8 - tip, y - 20.0 - ear * 0.9))
		ring.append(Vector2(x0 + w * 0.86, y - 20.0))
		ring.append(Vector2(x0 + w * 0.92, y + 10.0))
		heads.append(Vector2(x0 + w * 0.5, y + 6.0))
	ring.append(Vector2(k.half + 60, edge + 50.0))
	k.mass(ring, Cutter.INK, 6.0, Cutter.WHITE)
	for i in heads.size():
		if k.roll(i, 9.0) < 0.45:
			continue
		var p: Vector2 = heads[i]
		for s: float in [-1.0, 1.0]:
			k.push(p + Vector2(s * 34.0, 0), 0.1 * s, Vector2(1.0, 1.0))
			k.path(EYE, Cutter.WHITE)
			k.path(SLIT, Cutter.INK)
			k.pop()


## Eyes open in the dark round her, pair by pair: [where, size, tilt, when, lid]. Few
## and uneven: a big pair near, small ones far, some heavy-lidded, a lone one where
## the other is hid; grouped, not strewn.
const PAIRS := [
	[Vector2(-0.9, 150), 1.55, 0.1, 0.3, 1.0], [Vector2(-0.66, 96), 0.5, -0.2, 0.5, 0.55], [Vector2(-0.78, 330), 0.8, 0.22, 0.42, 0.5],
	[Vector2(-0.95, 560), 1.05, -0.12, 0.66, 1.0], [Vector2(-0.7, 470), 0.38, 0.0, 0.8, 1.0],
	[Vector2(0.9, 110), 1.35, -0.16, 0.34, 0.6], [Vector2(0.62, 60), 0.42, 0.18, 0.56, 1.0], [Vector2(0.78, 300), 0.7, 0.3, 0.46, 1.0],
	[Vector2(0.94, 470), 1.6, 0.06, 0.6, 0.45], [Vector2(0.56, 400), 0.36, -0.1, 0.74, 1.0], [Vector2(0.72, 600), 0.6, -0.26, 0.86, 1.0],
	[Vector2(-0.52, 210), 0.34, 0.12, 0.9, 1.0]]


static func _eyes(k: Cutter, t: float, b: int) -> void:
	for i in PAIRS.size():
		var g: Array = PAIRS[i]
		var when: float = g[3]
		if t < when:
			continue
		var p: Vector2 = g[0]
		var at := Vector2(p.x * (k.half - 40.0), p.y)
		var size: float = g[1]
		var tilt: float = g[2]
		var open: float = k.pose(t, when, [0.25, 0.7, 1.0]) * float(g[4])
		# One pair or another blinks now and then.
		if (b + i * 3) % 11 == 0:
			open = 0.2
		# The one with i % 5 == 3 shows only one eye; the other is behind something.
		for s: float in ([1.0] if i % 5 == 3 else [-1.0, 1.0]):
			k.push(at + Vector2(s * 54.0 * size, s * tilt * 40.0 * size), tilt + s * (0.12 + 0.06 * (i % 3)), Vector2(size * 1.75, size * 1.75 * open))
			k.path(EYE, Cutter.WHITE)
			if open > 0.35:
				k.path(SLIT, Cutter.INK)
			k.pop()


static func _portrait(k: Cutter, up: float, t: float, f: int) -> void:
	var breath := sin(t * 4.3)
	k.bust(up, -42.0, breath)
	k.impression(Print.BODY)
	k.impression(Print.HOOD, Vector2(183, 166), 0.034 * breath, Vector2(0, 2.4 * breath))
	var lid: float = [1.0, 0.45, 0.10, 0.74, 1.0][mini(4, f % 13)]
	k.impression(Print.EYES, Vector2(103, 191), 0.0, Vector2.ZERO, Vector2(1.0, lid))
	if t < HURL:
		var crouch: float = k.pose(t, DRAW, [0.0, 0.14, 0.34])
		var root := Vector2(81, 145)
		k.impression(Print.CAT, root, -0.035 * breath + crouch * 0.27, Vector2.ZERO, Vector2(1.0 + crouch * 0.20, 1.0 - crouch))
		if f % 12 == 2:
			k.cut(Vector2(109, 72), Vector2(146, 78), 12, Cutter.INK)
		# Three claws hook into the edge of the shawl.
		for i in 3:
			var at := Vector2(76 + i * 5, 135 + i * 1.4)
			k.cut(at, at + Vector2(1, 10.0 - i * 1.75 + 18.0 * crouch), 1.7, Cutter.WHITE, 1.1)
	else:
		# The shawl falls back into place after the leap.
		k.path("M19 196 Q49 113 105 145 L135 169 Q103 154 86 154 Q54 151 19 196Z", Cutter.WHITE)
		k.cut(Vector2(44, 184), Vector2(86, 158), 3.0, Cutter.WHITE, 7.0)
	k.end_bust()


static func _cat(k: Cutter, at: Vector2, size: float, turn: float, ink: int) -> void:
	var cut := Cutter.INK if ink == Cutter.WHITE else Cutter.WHITE
	var rim := 6.0 / size
	k.push(at, turn, Vector2(size, size))
	var legs := [
		[k.through([Vector2(-160, 50), Vector2(-240, 84), Vector2(-304, 100)], 4), [46.0, 30.0, 18.0]],
		[k.through([Vector2(-190, 30), Vector2(-262, 18), Vector2(-326, 26)], 4), [40.0, 28.0, 16.0]],
		[k.through([Vector2(-214, -10), Vector2(-280, -70), Vector2(-320, -140), Vector2(-296, -186)], 5), [30.0, 26.0, 20.0, 10.0]],
		[k.through([Vector2(110, 30), Vector2(190, 46), Vector2(262, 30)], 4), [44.0, 34.0, 30.0]],
		[k.through([Vector2(90, 46), Vector2(156, 100), Vector2(226, 136)], 4), [44.0, 34.0, 30.0]]]
	var claws := []
	for g: Array in legs.slice(3):
		var leg: Array = g[0]
		var p: Vector2 = leg[leg.size() - 1]
		var q: Vector2 = leg[leg.size() - 3]
		var d := (p - q).normalized()
		for j in 4:
			var a := d.rotated(-0.8 + j * 0.5)
			var root := p + a * 8.0
			claws.append(k.through([root, root + a * 28.0, root + a * 40.0 + a.orthogonal() * 14.0], 3))
	# Its rim of dark first, all of it at once, then the bone.
	for g: Array in legs:
		k.band(g[0], g[1], Cutter.INK, rim, Cutter.INK)
	k.path(LEAPER, Cutter.INK, rim, Cutter.INK)
	for c: Array in claws:
		k.band(c, [10.0, 8.0, 0.0], Cutter.INK, rim * 0.6, Cutter.INK)
	for g: Array in legs:
		k.band(g[0], g[1], ink)
	k.path(LEAPER, ink)
	for c: Array in claws:
		k.band(c, [10.0, 8.0, 0.0], ink)
	# Cut back into it: the belly's shadow, the far legs' joins, fur off its back.
	k.band(k.through([Vector2(-200, 40), Vector2(-80, 30), Vector2(40, 30), Vector2(110, 50)], 5), [0.0, 22.0, 26.0, 14.0, 0.0], cut)
	k.cut(Vector2(-180, 50), Vector2(-260, 92), 8.0, cut)
	k.cut(Vector2(100, 60), Vector2(170, 104), 8.0, cut)
	var back := k.through([Vector2(-200, -40), Vector2(-120, -58), Vector2(0, -52), Vector2(100, -70)], 5)
	k.comb(back, -26.0, 8.0, 6, 7.0, cut, 0.8, 0.05, 0.9)
	for e: Vector2 in [Vector2(176, -44), Vector2(218, -40)]:
		k.push(e, 0.0, Vector2(0.62, 0.62))
		k.path(EYE, Cutter.INK)
		k.path("M-22 0 Q0 -10 22 -1 Q0 9 -22 0Z", Cutter.FOE)
		k.path(SLIT, Cutter.INK)
		k.pop()
	# The mouth open, its teeth.
	k.path("M190 6 L240 0 L224 34Z", Cutter.INK)
	k.cut(Vector2(200, 8), Vector2(204, 22), 5.0, Cutter.WHITE)
	k.cut(Vector2(228, 4), Vector2(226, 18), 5.0, Cutter.WHITE)
	k.pop()


## The cat flung off her shoulder at us, turning, growing.
static func _leaping(k: Cutter, t: float, _f: int) -> void:
	var from := Vector2(-103, 378)
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.35), from.lerp(hit, 0.78)])
	var size: float = k.pose(t, HURL, [0.9, 1.5])
	var turn: float = k.pose(t, HURL, [-0.5, -0.2])
	_cat(k, at, size, turn, Cutter.WHITE)


## It strikes: one drawing the other way round, the claws across it.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 90.0, 1300.0, 37, 5.0, Cutter.INK, 0.0, TAU, 1.2)
	for i in 3:
		var a := _at(i, 30.0, k.half)
		var e := _at(i, 560.0, k.half)
		k.cut(a, e, 40.0 - i * 4.0, Cutter.INK, 20.0)


## The three gashes the claws tore, each down the page, wider in the middle; their
## lips frayed back in bone, fibres standing off them; a line of the hunter's ink down
## the deep side of each.
static func _gashes(k: Cutter, t: float, b: int) -> void:
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var grow: float = [0.35, 0.65, 0.88, 1.0][step]
	var reach: float = [0.45, 0.75, 0.95, 1.0][step]
	for i in 3:
		var run: Vector2 = RUNS[i]
		var a := run.x
		var z := lerpf(run.x, run.y, reach)
		for s: float in [-1.0, 1.0]:
			var pts := []
			var ws := []
			for j in 14:
				var y := lerpf(a, z, j / 13.0)
				var w := _width(i, y) * grow
				pts.append(_at(i, y, k.half) + Vector2(s * (w * 0.5 + 6.0), 0))
				ws.append((6.0 + w * 0.3) * (0.7 + 0.5 * k.roll(j + i * 20, 5.0 + s)) * sin(PI * j / 13.0))
			k.band(pts, ws, Cutter.WHITE)
			if s > 0.0:
				var deep := []
				for p: Vector2 in pts:
					deep.append(p + Vector2(-10.0, 0))
				k.band(deep, [0.0, 4.0, 6.0, 6.0, 5.0, 3.0, 0.0], Cutter.FOE)
		# Fibres standing off the lips, a few, uneven.
		for q in 6:
			if k.roll(q + i * 10, 13.0 + b % 2) < 0.4:
				continue
			var y := lerpf(a, z, (q + 0.5) / 6.0)
			var s := 1.0 if q % 2 else -1.0
			var p := _at(i, y, k.half) + Vector2(s * (_width(i, y) * grow * 0.5 + 14.0), 0)
			k.band(k.through([p, p + Vector2(s * 16.0, -10.0), p + Vector2(s * 26.0, -24.0)], 3), [8.0, 6.0, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ how it goes
## Where it strikes: off her shoulder, clear of her face, high on the far side.
static func _hit(half: float) -> Vector2:
	return Vector2(_x0(half) + SPREAD, 240.0)


static func _x0(half: float) -> float:
	return minf(470.0, half - 236.0)


## The middle of gash `i` at `y` down the page.
static func _at(i: int, y: float, half: float) -> Vector2:
	return Vector2(_x0(half) + i * SPREAD + (y - 40.0) * LEAN + 10.0 * sin(y * 0.013 + i), y)


## How wide gash `i` has torn at `y`: nothing above and below its run.
static func _width(i: int, y: float) -> float:
	var run: Vector2 = RUNS[i]
	var u := clampf((y - run.x) / (run.y - run.x), 0.0, 1.0)
	var most: float = [1.0, 1.2, 0.85][i]
	return TORN * most * pow(sin(PI * pow(u, 0.8)), 0.7)


## One edge of gash `i` (s -1 its left, 1 its right) down the whole page.
static func _edge(i: int, s: float, half: float) -> Array:
	var out := []
	for q in 30:
		var y := lerpf(-120.0, 840.0, q / 29.0)
		out.append(_at(i, y, half) + Vector2(s * _width(i, y) * 0.5, 0))
	return out


## The three gashes, and the page between and either side of them.
static func pieces(half: float) -> Array:
	var far := half + 900.0
	var out := []
	var lefts := []
	var rights := []
	for i in 3:
		var l := _edge(i, -1.0, half)
		var r := _edge(i, 1.0, half)
		lefts.append(l)
		rights.append(r)
		var strip: Array = l.duplicate()
		var back: Array = r.duplicate()
		back.reverse()
		strip.append_array(back)
		out.append(strip)
	var first := [Vector2(-far, -120)]
	first.append_array(lefts[0])
	first.append(Vector2(-far, 840))
	out.append(first)
	for i in 2:
		var ring: Array = (rights[i] as Array).duplicate()
		var back: Array = (lefts[i + 1] as Array).duplicate()
		back.reverse()
		ring.append_array(back)
		out.append(ring)
	var last: Array = (rights[2] as Array).duplicate()
	last.append(Vector2(far, 840))
	last.append(Vector2(far, -120))
	out.append(last)
	return out


static func behind(_t: float) -> int:
	return -1


## The torn strips drop out first, gone in two drawings; a drawing later the page
## falls away from the gashes: her side slumps off to the left, the slivers between
## the gashes fall, the far side is flung off.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i <= 2:
		return Transform2D(0.0, Vector2.ONE * maxf(0.02, 1.0 - u * 1.9), 0.0, Vector2(0, 360.0 * u * u))
	var v := maxf(0.0, u - 0.16) / 0.84
	if i == 3:
		return Transform2D(-0.3 * v, Vector2(-half * 1.4 * v * v, 120.0 * v * v))
	if i == 6:
		return Transform2D(0.36 * v, Vector2(half * 1.6 * v * v, -80.0 * v))
	return Transform2D((0.2 if i == 4 else -0.16) * v, Vector2((i - 5) * 60.0 * v, 900.0 * v * v))
