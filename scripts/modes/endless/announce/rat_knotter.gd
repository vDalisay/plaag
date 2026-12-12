extends RefCounted
## The rats swing from his hand. As the knot tightens, the cord goes
## straight and the knot sweeps a strip out of the page.

const Print := preload("res://scripts/modes/endless/announce/rat_knotter_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "rat_knotter"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
const SWING := Vector2(700, -380)
const INNER := 760.0
const OUTER := 830.0
const FROM := 0.70
const TO := 3.05
const KNOT_AT := Vector2(72, 526)

const RAT := "M-82 12 Q-88 -30 -44 -48 Q6 -60 44 -38 L54 -54 Q70 -58 74 -40 Q98 -22 124 0 Q104 12 74 16 Q44 32 0 34 Q-52 36 -82 12Z"


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_comes(k, k.pose(t, 0.0, [0.34, 0.7, 1.08]))
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [-14.0, 9.0, -4.0, 0.0]), k.pose(t, STRIKE + 0.083, [18.0, -11.0, 5.0, 0.0]))
	k.push(jolt)
	var knot := _knot_at(t, k.half)
	if t >= CATCH and t < HURL:
		_whirl(k, knot, t, b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_portrait(k, up, t, f)
	if t >= STRIKE + 0.083:
		_sweep(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_coming(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


# ------------------------------------------------------------------ the swing
static func _arc(r: float, a: float) -> Vector2:
	return SWING + Vector2(cos(a), sin(a)) * r


## The dark comes over the page in one swing about the knot's turn, its edge a lit
## cord with the knot riding on it.
static func _comes(k: Cutter, swept: float) -> void:
	var to := lerpf(TO + 0.1, FROM - 0.1, minf(swept, 1.0))
	var ring := [SWING]
	for q in 17:
		ring.append(_arc(3000.0, lerpf(TO + 0.1, to, q / 16.0)))
	k.mass(ring, Cutter.INK)
	var d := Vector2(cos(to), sin(to))
	var line := [SWING + d * 300.0, SWING + d * 2600.0]
	k.band(line, [10.0, 18.0], Cutter.FOE)
	var at := SWING + d * 820.0
	_knot(k, at, 1.1, to * 3.0, 0)


## Its strokes round the knot as it whirls: curved, lit, tapering off behind it, a few
## and uneven.
static func _whirl(k: Cutter, at: Vector2, t: float, b: int) -> void:
	var far: float = k.pose(t, CATCH, [0.5, 0.8, 1.0])
	# Five strokes of the swing, each a short spiral that opens as it goes, of
	# uneven weight and reach, so they read as speed and not as rings.
	for i in 5:
		var r := (190.0 + 62.0 * i + 50.0 * k.roll(i, 3.0)) * far
		var a0 := -2.2 + 1.6 * k.roll(i, 5.0) + b * 0.25
		var long := 0.9 + 1.0 * k.roll(i, 7.0)
		var pts := []
		for q in 9:
			var a := a0 + long * q / 8.0
			pts.append(at + Vector2(cos(a), sin(a) * 0.86) * r * (1.0 + 0.22 * q / 8.0))
		var w := (10.0 + 16.0 * k.roll(i, 9.0)) * (1.0 - i * 0.08)
		var ws := [0.0, w * 0.5, w, w, w * 0.8, w * 0.6, w * 0.4, w * 0.2, 0.0]
		# A stroke stops short of the name.
		var keep := 0
		while keep < pts.size() and (pts[keep] as Vector2).y > 161.0:
			keep += 1
		if keep < 3:
			continue
		ws = ws.slice(0, keep)
		ws[keep - 1] = 0.0
		k.band(pts.slice(0, keep), ws, Cutter.WHITE)


## Where the knot is: whirling over his head, then drawn back, then gone at us.
static func _knot_at(t: float, half: float) -> Vector2:
	var at := Vector2(minf(KNOT_AT.x, half - 300.0), KNOT_AT.y)
	if t < CATCH + 0.25:
		var up: float = Cutter.pose(t, CATCH, [420.0, 180.0, -20.0, 0.0])
		return at + Vector2(0, up)
	if t < DRAW:
		var spin := t * 7.0
		return at + Vector2(cos(spin) * 24.0, sin(spin) * 14.0)
	return at + Cutter.pose(t, DRAW, [Vector2(-40, -40), Vector2(-90, -80)])


# ------------------------------------------------------------------ the knot
## The living knot at `at`: rats tied by their tails, their heads out, kicking, their
## eyes ours; the tails wound into one knot in the middle, the cord's twine round it.
static func _knot(k: Cutter, at: Vector2, size: float, turn: float, b: int) -> void:
	k.push(at, turn, Vector2(size, size))
	var n := 6
	var rats := []
	var spread := [0.0, 0.9, 2.1, 2.9, 4.1, 5.3]
	for i in n:
		var a: float = spread[i] + 0.35 * k.roll(i, 2.0)
		var long: float = 0.78 + 0.5 * k.roll(i, 4.0)
		# Some lie across the swing, some hang head down off it; they writhe.
		var wriggle: float = (0.9 if i % 3 == 1 else -0.5 if i % 3 == 2 else 0.2) + 0.5 * (k.roll(i, 6.0 + b % 3) - 0.5)
		rats.append([a, long, wriggle])
	# The dark round all of it, then the rats, each with its back lit.
	for g: Array in rats:
		k.push(Vector2.from_angle(g[0]) * 170.0 * float(g[1]), float(g[0]) + float(g[2]), Vector2(float(g[1]), float(g[1])))
		k.path(RAT, Cutter.INK, 20.0, Cutter.INK)
		k.pop()
	for i in rats.size():
		var g: Array = rats[i]
		var a: float = g[0]
		var long: float = g[1]
		var body := Vector2.from_angle(a) * 170.0 * long
		var lie: float = a + float(g[2])
		# Its tail, from its rump into the knot, kinked.
		var rump := body + Vector2.from_angle(lie) * -80.0 * long
		var side := Vector2.from_angle(a).orthogonal() * (34.0 if i % 2 else -30.0)
		k.band(k.through([rump, rump.lerp(Vector2.ZERO, 0.4) + side, rump.lerp(Vector2.ZERO, 0.75) - side * 0.6, Vector2.ZERO], 4), [12.0, 10.0, 8.0, 7.0], Cutter.WHITE, 4.0, Cutter.INK)
		k.push(body, lie, Vector2(long, long))
		# Its legs kicking out from under it, then it, cut in bone, the shadow of its
		# belly, its ear, its eye ours.
		k.band(k.through([Vector2(-14, 20), Vector2(-28 + 16.0 * k.roll(i, 8.0 + b % 2), 50), Vector2(-40, 62)], 3), [12.0, 8.0, 4.0], Cutter.WHITE, 4.0, Cutter.INK)
		k.band(k.through([Vector2(34, 18), Vector2(46, 44), Vector2(60, 52)], 3), [11.0, 7.0, 4.0], Cutter.WHITE, 4.0, Cutter.INK)
		k.path(RAT, Cutter.WHITE, 5.0, Cutter.INK)
		k.band(k.through([Vector2(-76, 14), Vector2(-30, 26), Vector2(30, 24), Vector2(80, 12)], 4), [0.0, 14.0, 12.0, 0.0], Cutter.INK)
		k.cut(Vector2(108, 2), Vector2(96, 12), 5.0, Cutter.INK)
		k.path("M52 -40 L62 -54 L70 -36Z", Cutter.INK)
		k.round(Vector2(84, -12), 7.0, Cutter.RED, 3.0, Cutter.INK, float(i), 1.0, 7)
		k.cut(Vector2(-50, -20), Vector2(10, -30), 6.0, Cutter.INK, -3.0)
		k.pop()
	# The knot of their tails, and the twine bound round it.
	k.round(Vector2.ZERO, 40.0, Cutter.INK, 6.0, Cutter.WHITE, 3.0, 0.9, 10)
	for i in 4:
		var a := 0.6 + i * 0.8
		k.cut(Vector2.from_angle(a) * 32.0, Vector2.from_angle(a + 1.6) * 30.0, 9.0, Cutter.FOE, 6.0)
	k.pop()


static func _portrait(k: Cutter, up: float, t: float, f: int) -> void:
	var pull: float = k.pose(t, DRAW, [0.0, 0.36, 0.94, -0.55, -0.64])
	var swing := sin(t * 6.75)
	k.bust(up, -172.0, sin(t * 5.28))
	k.impression(Print.BODY)
	k.impression(Print.CAP, Vector2(127, 79), 0.041 * swing + 0.093 * pull)
	var grip := Vector2(221, 110)
	var shift := Vector2(4 * swing + 28 * pull, -36 * pull)
	k.impression(Print.FIST, grip, pull * 0.16, shift)
	if t < HURL:
		k.impression(Print.KNOT, grip, 0.49 * swing - pull * 0.81, shift)
		# A tail slips out of the knot as it comes round.
		var loose := grip + shift
		var curl := k.through([loose, loose + Vector2(21, 33), loose + Vector2(36, 39 + 11 * swing), loose + Vector2(59, 29 + 23 * swing)], 4)
		k.band(curl, [2.4, 2.7, 1.5, 0.0], Cutter.WHITE)
	if f % 12 == 6:
		k.cut(Vector2(98, 91), Vector2(121, 84), 10.0, Cutter.INK)
	k.end_bust()


static func _coming(k: Cutter, t: float, f: int) -> void:
	var hit := _hit(k.half)
	var from := Vector2(212, 431)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.4), from.lerp(hit, 0.82)])
	var size: float = k.pose(t, HURL, [1.1, 1.7])
	var hand := Vector2(-53, 441)
	k.band(k.through([hand, hand.lerp(at, 0.5) + Vector2(30, -40), at], 5), [12.0, 12.0, 14.0], Cutter.FOE, 4.0, Cutter.INK)
	_knot(k, at, size, t * 9.0, f / 3)


## It strikes: one drawing the other way round, the knot black in the middle of it.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 110.0, 1300.0, 39, 8.0, Cutter.INK, 0.0, TAU, 1.2)
	var pts := []
	for q in 9:
		pts.append(_arc((INNER + OUTER) * 0.5, lerpf(1.1, 2.5, q / 8.0)))
	k.band(pts, [0.0, 30.0, 50.0, 60.0, 60.0, 50.0, 40.0, 20.0, 0.0], Cutter.INK)
	k.push(hit, 0.4, Vector2(2.0, 2.0))
	k.round(Vector2.ZERO, 120.0, Cutter.INK, 0.0, Cutter.INK, 2.0, 0.9, 12)
	for i in 7:
		var a := TAU * i / 7.0 + 0.2
		k.push(Vector2.from_angle(a) * 130.0, a, Vector2.ONE)
		k.path(RAT, Cutter.INK)
		k.pop()
	k.pop()


## Where the swing tore the page: a curved strip, its lips frayed back in bone, long
## strokes of the swing along it, the hunter's ink down its inner edge, the claws of
## the rats scratched across its lips.
static func _sweep(k: Cutter, t: float, b: int) -> void:
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var grow: float = [0.4, 0.7, 0.9, 1.0][step]
	var a0: float = lerpf(2.0, 1.0, grow)
	var a1: float = lerpf(2.2, 2.75, grow)
	var mid := (INNER + OUTER) * 0.5
	var wide := (OUTER - INNER) * grow
	for s: float in [-1.0, 1.0]:
		var pts := []
		var ws := []
		for q in 18:
			var a := lerpf(a0, a1, q / 17.0)
			var u := sin(PI * q / 17.0)
			pts.append(_arc(mid + s * (wide * 0.5 * u + 8.0), a))
			ws.append((8.0 + 10.0 * u) * (0.7 + 0.5 * k.roll(q, 3.0 + s + b % 2)) * u)
		k.band(pts, ws, Cutter.WHITE)
		if s < 0.0:
			var deep := []
			for q in 18:
				var a := lerpf(a0, a1, q / 17.0)
				deep.append(_arc(mid - wide * 0.5 * sin(PI * q / 17.0) + 12.0, a))
			k.band(deep, [0.0, 5.0, 7.0, 7.0, 6.0, 4.0, 0.0], Cutter.FOE)
	# The swing's strokes running on past the tear, outside it.
	for i in 4:
		var r := OUTER + 40.0 + i * 36.0 + 14.0 * k.roll(i, 5.0)
		var e := a1 - 0.2 - 0.12 * i
		var pts := []
		for q in 8:
			pts.append(_arc(r, lerpf(e - 0.5 - 0.2 * k.roll(i, 7.0), e, q / 7.0)))
		k.band(pts, [0.0, 5.0, 8.0, 10.0, 9.0, 6.0, 3.0, 0.0], Cutter.WHITE)
	# The rats' claws, scratched across the lips.
	for q in 9:
		if k.roll(q, 11.0 + b % 2) < 0.45:
			continue
		var a := lerpf(a0, a1, (q + 0.5) / 9.0)
		var r := mid + (wide * 0.5 + 10.0) * (1.0 if q % 2 else -1.0)
		var p := _arc(r, a)
		var out := (p - SWING).normalized() * (1.0 if q % 2 else -1.0)
		for j in 3:
			var o := out.orthogonal() * (j - 1) * 12.0
			k.cut(p + o - out * 6.0, p + o + out * (22.0 + 8.0 * j), 6.0, Cutter.WHITE)


# ------------------------------------------------------------------ how it goes
## Where it strikes: on the swing, high on the far side, clear of his face.
static func _hit(_half: float) -> Vector2:
	return _arc((INNER + OUTER) * 0.5, 1.85)


## One edge of the torn strip (`r` from the swing's middle) along the whole turn,
## pinched to nothing at its ends so the page is torn only where the knot struck.
static func _edge(s: float) -> Array:
	var out := []
	var mid := (INNER + OUTER) * 0.5
	for q in 33:
		var a := lerpf(FROM, TO, q / 32.0)
		var u := clampf((a - 1.0) / 1.75, 0.0, 1.0)
		var w := (OUTER - INNER) * 0.5 * sin(PI * u)
		out.append(_arc(mid + s * w, a))
	return out


## The strip torn out, the page inside the swing, and the page outside it.
static func pieces(_half: float) -> Array:
	var inner := _edge(-1.0)
	var outer := _edge(1.0)
	var strip: Array = inner.duplicate()
	var back: Array = outer.duplicate()
	back.reverse()
	strip.append_array(back)
	var inside := [SWING]
	inside.append_array(inner)
	var outside: Array = outer.duplicate()
	for q in 9:
		outside.append(SWING + Vector2.from_angle(lerpf(TO, FROM + TAU, q / 8.0)) * 4000.0)
	return [strip, inside, outside]


static func behind(_t: float) -> int:
	return -1


## The strip drops out first, gone in two drawings; a drawing later the page inside the
## swing is flung off up and away with it, and the rest falls the other way.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i == 0:
		return Transform2D(0.0, Vector2.ONE * maxf(0.02, 1.0 - u * 1.9), 0.0, Vector2(0, 300.0 * u * u))
	var v := maxf(0.0, u - 0.16) / 0.84
	if i == 1:
		return Transform2D(0.4 * v, Vector2(half * 1.3 * v * v, -500.0 * v * v))
	return Transform2D(-0.18 * v, Vector2(-half * 0.6 * v * v, 700.0 * v * v))
