extends RefCounted
## The Bell of Saint Roch: it tolls once far off, once near, and the third time it has
## swung round to the page and the clapper breaks it.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 2.1
const FIRST := 0.92
const SECOND := 1.58
const TURN := 1.75
const CRACK := 2.25
const SHARDS := 6
const BLOW := Vector2(20, 306)


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.34:
		_grow(k, t)
		return
	k.sheet(Cutter.INK)
	if t < TURN:
		_swings(k, t, b)
	else:
		_mouth(k, t, f)
	if t >= SECOND:
		k.name_at(Vector2(0, 656), k.pose(t, SECOND, [128.0, 96.0, 102.0]), 0.0)


## Sound: a ring broken into strokes, uneven in length, weight and distance.
static func _ring(k: Cutter, c: Vector2, r: float, wide: float, n: int, seed_value: float, ink: int, squash := 1.0) -> void:
	for i in n:
		var a := TAU * (i + 0.4 * k.roll(i, seed_value)) / n
		var long := TAU / n * lerpf(0.55, 1.1, k.roll(i + 20, seed_value))
		var far := r * lerpf(0.95, 1.05, k.roll(i + 50, seed_value))
		var line := []
		for q in 13:
			var e := a + long * q / 12.0
			line.append(c + Vector2(cos(e), sin(e) * squash) * far)
		var w := wide * lerpf(0.5, 1.0, k.roll(i + 90, seed_value))
		k.band(line, [0.0, w * 0.8, w, w * 0.9, 0.0], ink)


## The page comes outward from a point, as the first sound of it does.
static func _grow(k: Cutter, t: float) -> void:
	var r: float = k.pose(t, 0.0, [130.0, 330.0, 640.0, 1200.0])
	var ring := []
	for i in 44:
		var a := TAU * (i + 0.5 * k.roll(i, 3.0)) / 44.0
		ring.append(Vector2(0, 340) + Vector2(cos(a) * 1.2, sin(a)) * r * (0.92 + 0.16 * k.roll(i, 5.0)))
	for j in 3:
		_ring(k, Vector2(0, 340), r * (1.22 + 0.2 * j), 26.0 - 6.0 * j, 7, j + 2.0, Cutter.INK, 0.86)
	k.mass(ring, Cutter.INK, 5.0)
	for j in 3:
		_ring(k, Vector2(0, 340), r * (0.3 + 0.22 * j), 14.0 + 6.0 * j, 6 + j, j + 6.0, Cutter.WHITE if j != 1 else Cutter.FOE, 0.86)


static func _swings(k: Cutter, t: float, b: int) -> void:
	var turn: float = k.pose(t, 0.34, [0.16, 0.42, 0.60, 0.55, 0.22, -0.24, -0.58])
	var size := 0.78
	if t >= FIRST:
		turn = k.pose(t, FIRST, [-0.66, -0.60, -0.62, -0.46, -0.10, 0.28, 0.54, 0.70])
		size = k.pose(t, FIRST, [0.84, 0.82, 0.82, 0.88, 1.0, 1.14, 1.26, 1.32])
	var struck := t >= FIRST and t < FIRST + 0.34 or t >= SECOND
	var from := SECOND if t >= SECOND else FIRST
	if t >= SECOND:
		turn = k.pose(t, SECOND, [0.74, 0.68, 0.7])
		size = k.pose(t, SECOND, [1.42, 1.36, 1.38])
	# One white drawing at the second blow.
	var flash := t >= SECOND and t < SECOND + 0.083
	var pivot := Vector2(-40.0, 20.0) if t < FIRST + 0.2 else (Vector2(-60.0, -6.0) if t < FIRST + 0.4 else Vector2(-90.0, -40.0))
	var lip := pivot + Vector2(0, 470.0 * size).rotated(turn)
	if flash:
		k.sheet(Cutter.WHITE)
		k.rays(lip, 120.0, 1200.0, 60, 9.0, Cutter.INK, 0.0, TAU, 0.8)
	else:
		k.rays(pivot + Vector2(0, 300.0 * size).rotated(turn), 176.0 * size, 1250.0, 60, 4.0 + b % 2 * 0.02, Cutter.WHITE, 0.0, TAU, 0.62 if not struck else 0.95)
	if struck:
		var far: float = k.pose(t, from, [170.0, 300.0, 430.0, 560.0])
		for j in 3:
			_ring(k, lip, (far + j * 130.0) * size, 52.0 - 6.0 * j, 5 + j, 3.0 + j, Cutter.INK, 1.0)
			if j == 1 and not flash:
				_ring(k, lip, (far + 130.0) * size, 26.0, 6, 4.0, Cutter.FOE, 1.0)
	# The beam it hangs from.
	k.mass([Vector2(-k.half - 60, -60), Vector2(k.half + 60, -60), Vector2(k.half + 60, 16), Vector2(160, 30), Vector2(-140, 22), Vector2(-k.half - 60, 34)], Cutter.INK, 5.0)
	var line := []
	for i in 9:
		line.append(Vector2(lerpf(-k.half, k.half, i / 8.0), 10))
	k.comb(line, 34.0, 7.0, 30, 4.0, Cutter.WHITE, 2.4)
	var clap := -turn * 0.9
	if struck:
		clap = signf(turn) * 0.16
	k.push(pivot, turn, Vector2(size, size))
	_bell(k, clap, flash)
	k.pop()


## From the side. Hung at (0, 0), its lip 470 below.
static func _bell(k: Cutter, clap: float, _flash: bool) -> void:
	k.push(Vector2(0, 250), clap)
	k.band([Vector2(0, 0), Vector2(0, 200)], [20.0, 26.0], Cutter.INK, 5.0)
	k.path("M-40 196 Q-56 236 -34 270 Q0 296 36 268 Q54 236 38 198 Q0 180 -40 196Z", Cutter.INK, 6.0)
	k.cut(Vector2(-32, 214), Vector2(-20, 262), 11.0, Cutter.FOE, -5.0)
	k.pop()
	# Headstock, straps of his colour.
	k.path("M-128 30 L-116 -34 L-40 -52 L44 -50 L120 -30 L130 34 L60 66 L-58 64Z", Cutter.INK, 5.0)
	for c: Array in [[-100, 20, -30, 8, 9.0], [-96, -14, -40, -28, 6.0], [20, 18, 100, 6, 8.0], [30, -24, 92, -16, 5.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	for x: float in [-52.0, 50.0]:
		k.band([Vector2(x, -54), Vector2(x * 0.9, 96)], [18.0, 14.0], Cutter.FOE, 4.0, Cutter.INK)
	# The bell: crown, waist, a lip a man could sleep in, chipped.
	k.path("M-76 92 Q-30 72 0 74 Q40 72 80 92 Q124 110 130 190 Q138 300 178 366 Q206 404 244 436 L240 462 L210 458 L196 474 L150 462 L60 478 L-40 474 L-150 468 L-176 450 L-196 470 L-246 460 L-250 434 Q-204 398 -178 356 Q-140 300 -132 190 Q-126 112 -76 92Z", Cutter.INK, 3.0)
	for c: Array in [[-96, 112, -116, 230, 26.0], [-112, 240, -164, 366, 22.0], [-80, 130, -90, 250, 10.0], [-84, 260, -110, 350, 9.0], [-60, 120, -64, 190, 7.0], [104, 126, 112, 230, 10.0], [112, 250, 150, 350, 8.0], [60, 110, 70, 170, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, 10.0 * signf(c[0]))
	var lip := k.through([Vector2(-226, 432), Vector2(-120, 416), Vector2(0, 424), Vector2(120, 412), Vector2(226, 430)])
	k.band(lip, [0.0, 16.0, 20.0, 12.0, 0.0], Cutter.WHITE)
	k.comb(lip, -34.0, 9.0, 24, 4.0, Cutter.WHITE, 0.0)
	var band := k.through([Vector2(-146, 318), Vector2(0, 300), Vector2(142, 312)])
	k.band(band, [0.0, 9.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-128, 214), Vector2(0, 198), Vector2(128, 210)]), [0.0, 7.0, 0.0], Cutter.FOE)
	k.band(k.through([Vector2(-134, 232), Vector2(0, 217), Vector2(132, 228)]), [0.0, 5.0, 0.0], Cutter.WHITE)
	for c: Array in [[-34, 100, -36, 180, 6.0], [-20, 246, -24, 292, 6.0], [44, 246, 50, 284, 5.0], [-30, 336, -44, 400, 8.0], [66, 330, 92, 390, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# The crown cross survives the first toll. The second peels a sliver
	# of bronze off the lip along the same fracture as the street figure.
	k.path("M-12 104L10 100 9 136 48 133 50 151 8 157 2 202 -8 181 -12 157 -51 154 -54 136 -12 139Z", Cutter.WHITE)
	k.path("M2 102L6 152 -1 191 -6 151Z", Cutter.FOE)
	if _flash:
		k.path("M100 462L78 407 104 374 86 319 120 375 94 412 121 470Z", Cutter.FOE)
	# The crack it was rung with.
	k.path("M92 472 L84 430 L98 396 L86 360 L96 340 L94 366 L108 396 L96 430 L106 470Z", Cutter.WHITE)


## It has come round: the mouth of it, and what is in it coming out.
static func _mouth(k: Cutter, t: float, f: int) -> void:
	var size: float = k.pose(t, TURN, [0.62, 0.80, 0.96, 1.0, 1.04, 1.10])
	var open: float = k.pose(t, TURN, [0.45, 0.78, 0.98, 1.0, 1.0, 1.0])
	var swing: float = k.pose(t, TURN, [-1.0, -0.6, -0.1, 0.5, 0.2, -0.5])
	var hit := t >= CRACK
	if hit:
		size = k.pose(t, CRACK, [1.28, 1.22, 1.24])
		swing = 0.0
	var c := Vector2(0, 300)
	k.rays(c, 330.0 * size, 1300.0, 64, 4.0 + f % 4 * 0.02, Cutter.WHITE, 0.0, TAU, 1.0)
	if hit:
		for j in 3:
			_ring(k, c, (440.0 + j * 150.0) * float(k.pose(t, CRACK, [0.8, 1.0, 1.1, 1.14])), 44.0, 6 + j, j + 2.0, Cutter.FOE if j != 1 else Cutter.INK, 0.8)
	k.push(c, 0.06, Vector2(size, size * open))
	k.round(Vector2.ZERO, 338.0, Cutter.INK, 6.0, Cutter.INK, 3.0, 1.0, 34)
	k.round(Vector2.ZERO, 322.0, Cutter.WHITE, 0.0, Cutter.INK, 4.0, 1.0, 38)
	# Chips out of the lip and the turning of it.
	for i in 46:
		var a := TAU * (i + 0.6 * k.roll(i, 3.0)) / 46.0
		var d := Vector2(cos(a), sin(a))
		k.cut(d * (270.0 + 10.0 * k.roll(i, 5.0)), d.rotated(0.05) * (292.0 + 30.0 * k.roll(i, 7.0)), 7.0, Cutter.INK)
	for a: float in [0.5, 2.2, 3.9, 5.2]:
		k.push(Vector2(cos(a), sin(a)) * 322.0, a)
		k.path("M14 -26 L-22 -8 L-8 2 L-26 14 L14 30Z", Cutter.INK)
		k.pop()
	k.round(Vector2(8, 6), 270.0, Cutter.FOE, 0.0, Cutter.INK, 5.0, 1.0, 34)
	k.round(Vector2(12, 10), 252.0, Cutter.INK, 0.0, Cutter.INK, 6.0, 1.0, 34)
	# Down into it: the light ends by the second ring.
	k.rays(Vector2(12, 10), 150.0, 248.0, 40, 8.0, Cutter.WHITE, 2.3, 4.6, 0.8)
	_ring(k, Vector2(16, 14), 206.0, 12.0, 7, 4.0, Cutter.WHITE, 1.0)
	_ring(k, Vector2(18, 16), 158.0, 9.0, 6, 6.0, Cutter.WHITE, 1.0)
	k.pop()
	# The clapper.
	var at := c + Vector2(swing * 150.0 * size, (40.0 + 26.0 * absf(swing)) * size * open)
	var ball: float = [0.62, 0.7, 0.8, 0.9, 1.0, 1.15][clampi(floori((t - TURN) * 12.0 + 0.01), 0, 5)]
	if hit:
		ball = k.pose(t, CRACK, [2.2, 1.96, 2.0])
		at = BLOW
	k.band([c + Vector2(6, -10), c.lerp(at, 0.5) + Vector2(0, -8), at], [26.0, 34.0 * ball, 60.0 * ball], Cutter.INK, 5.0)
	k.push(at, swing * -0.2, Vector2(ball, ball))
	k.round(Vector2.ZERO, 92.0, Cutter.INK, 6.0, Cutter.WHITE, 7.0, 1.0, 24)
	_iron(k)
	k.pop()
	if hit:
		for i in 26:
			var a := TAU * (i + 0.7 * k.roll(i, 2.0)) / 26.0
			var d := Vector2(cos(a), sin(a))
			k.wedge(BLOW + d * 196.0, BLOW + d * (270.0 + 230.0 * k.roll(i, 5.0)), 16.0 + 20.0 * k.roll(i, 8.0), Cutter.WHITE)


## The end of the clapper: iron, beaten flat and bright where it strikes.
static func _iron(k: Cutter) -> void:
	k.path("M-70 -44 Q-30 -82 26 -74 Q-30 -56 -52 -8 Q-62 34 -40 66 Q-92 24 -70 -44Z", Cutter.WHITE)
	k.path("M-30 -10 L-4 -36 L30 -32 L50 -2 L40 30 L2 44 L-26 24Z", Cutter.WHITE)
	for c: Array in [[-20, -8, 30, 20, 6.0], [0, -32, -8, 30, 5.0], [36, -20, -10, 2, 5.0], [10, 40, 18, 6, 5.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK, 4.0)
	k.path("M60 -62 Q90 -20 70 36 Q78 -10 52 -54Z", Cutter.FOE)
	for q: Array in [[60, -56, 82, -8, 7.0], [78, 10, 60, 60, 7.0], [40, 78, -10, 84, 7.0], [60, -20, 66, 24, 5.0], [-30, 70, 20, 72, 5.0], [-84, 0, -66, 46, 5.0]]:
		k.cut(Vector2(q[0], q[1]), Vector2(q[2], q[3]), q[4], Cutter.WHITE, -6.0)
	for c: Array in [[-60, -34, -20, -62, 5.0], [-66, -6, -50, -30, 4.0], [-64, 20, -56, 0, 4.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK)


# ------------------------------------------------------------------ how it goes
static func _spoke(i: int, far: float, at: float) -> Vector2:
	var a := TAU * (i + 0.36 * Cutter.roll(i % SHARDS, 3.0)) / SHARDS + 0.3
	return BLOW + Vector2(cos(a), sin(a)).rotated(0.09 * sin(at * 11.0 + i % SHARDS)) * far * at


## Six shards round the blow, and the six beyond them.
static func pieces(half: float) -> Array:
	var out := []
	var far := half + 620.0
	for j in 2:
		for i in SHARDS:
			var ring := []
			var near := [0.0, 0.08, 0.15, 0.22]
			if j == 1:
				near = [0.22, 0.32, 0.45, 0.6, 0.8, 1.0]
			for u: float in near:
				ring.append(_spoke(i, far, u))
			if j == 1:
				ring.append(BLOW + (_spoke(i, far, 1.0) + _spoke(i + 1, far, 1.0) - BLOW * 2.0) * 0.9)
			else:
				ring.append(BLOW + (_spoke(i, far, 0.22) + _spoke(i + 1, far, 0.22) - BLOW * 2.0) * 0.56)
			near.reverse()
			for u: float in near:
				if u > 0.0:
					ring.append(_spoke(i + 1, far, u))
			if j == 1:
				ring.append(BLOW + (_spoke(i, far, 0.22) + _spoke(i + 1, far, 0.22) - BLOW * 2.0) * 0.56)
			out.append(ring)
	return out


static func behind(t: float) -> int:
	return Cutter.WHITE if t >= CRACK else -1


static func away(i: int, t: float, half: float) -> Transform2D:
	if t < CRACK:
		return Transform2D.IDENTITY
	var s := i % SHARDS
	var d: Vector2 = (_spoke(s, 1.0, 1.0) + _spoke(s + 1, 1.0, 1.0) - BLOW * 2.0).normalized()
	var out := 1.0 if i >= SHARDS else 0.55
	if t < TEAR:
		# Cracked, held together by the weight of it.
		var far: float = Cutter.pose(t, CRACK, [14.0, 9.0, 11.0])
		return Transform2D((Cutter.roll(i, 4.0) - 0.5) * 0.02, d * far * out)
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D((Cutter.roll(i, 4.0) - 0.5) * 1.1 * u, d * (14.0 + 240.0 * u) * out + Vector2(0, (900.0 + 500.0 * Cutter.roll(i, 6.0)) * u * u))
