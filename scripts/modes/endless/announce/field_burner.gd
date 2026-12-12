extends RefCounted
## The wind catches the fire over his straw brim. The torch turns, flies
## out across the fields and draws a broken line of fire over the page.

const Print := preload("res://scripts/modes/endless/announce/field_burner_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "field_burner"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
const SIZE := 0.6
const WIND := Vector2(0.97, -0.24)
const LEAN := 0.25
const GAP := Vector2(128.0, 206.0)
const BURNT := 60.0

const BASKET := "M-112 -92 L112 -92 Q104 6 44 92 L-44 92 Q-104 6 -112 -92Z"
const DROP := "M0 -22 Q12 0 8 12 Q0 20 -8 12 Q-12 0 0 -22Z"


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_sweeps(k, k.pose(t, 0.0, [0.3, 0.66, 1.06]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [-16.0, 10.0, -4.0, 0.0]), k.pose(t, STRIKE + 0.083, [16.0, -10.0, 4.0, 0.0]))
	k.push(jolt)
	_fields(k, k.pose(t, 0.25, [0.0, 0.5, 0.8, 1.04, 1.0]), b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_portrait(k, up, t, f)
	if t >= STRIKE + 0.083:
		_line(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


# ------------------------------------------------------------------ fire
## A tongue of flame standing at `root`, bent, its point `lean` across.
static func _tongue_line(k: Cutter, root: Vector2, tall: float, lean: float, sway: float) -> Array:
	return k.through([root, root + Vector2(lean * 0.22 + sway, -tall * 0.34), root + Vector2(lean * 0.6 - sway * 0.7, -tall * 0.7), root + Vector2(lean, -tall)], 6)


## Tongues across `wide`, taller in the middle, leaning down the wind: their rims
## first, then them, then a heart in the tallest.
static func _fire(k: Cutter, at: Vector2, wide: float, tall: float, n: int, seed_value: float, ink: int, heart: int, rim: float, boil: int, lean: float) -> void:
	var lines := []
	var widths := []
	var tallest := 0
	var most := 0.0
	for i in n:
		var u := (i + 0.5 + 0.4 * (k.roll(i, seed_value + 3.0) - 0.5)) / n
		var h := tall * (0.45 + 0.55 * k.roll(i, seed_value)) * (1.0 - 0.55 * absf(u - 0.5))
		var sway := tall * 0.12 * (k.roll(i + 9, seed_value + boil * 0.37) - 0.5)
		var w := wide / n * (1.5 + 0.6 * k.roll(i + 4, seed_value))
		lines.append(_tongue_line(k, at + Vector2((u - 0.5) * wide, 0), h, lean * h, sway))
		widths.append([w, w * 0.84, w * 0.44, 0.0])
		if h > most:
			most = h
			tallest = i
	if rim > 0.0:
		for i in n:
			var w: Array = widths[i]
			k.band(lines[i], [w[0] + rim * 2.0, w[1] + rim * 2.0, w[2] + rim * 2.0, rim * 1.6], Cutter.INK)
	for i in n:
		k.band(lines[i], widths[i], ink)
	if heart >= 0:
		var line: Array = lines[tallest]
		var w2: Array = widths[tallest]
		k.band(k.through([line[0], k.along(line, 0.3), k.along(line, 0.56)], 5), [w2[0] * 0.5, w2[0] * 0.34, 0.0], heart)


## One tongue of fire at `root`, `tall`, its point blown `lean` across: solid, ringed
## in black, its sides waving, split up from its foot on the lee side so it forks.
static func _tongue(k: Cutter, root: Vector2, tall: float, lean: float, w: float, sway: float, ink: int) -> void:
	var line := k.through([root, root + Vector2(lean * 0.12 + sway, -tall * 0.28), root + Vector2(lean * 0.46 - sway, -tall * 0.6), root + Vector2(lean * 0.8 + sway * 0.5, -tall * 0.86), root + Vector2(lean, -tall)], 7)
	k.band(line, [w, w * 1.02, w * 0.86, w * 0.62, w * 0.4, w * 0.18, 0.0], ink, 5.0, Cutter.INK)
	var notch := []
	for j in 4:
		var v := 0.0 + j / 3.0 * 0.5
		notch.append(k.along(line, v) + k.way(line, v).orthogonal() * -w * 0.2)
	k.band(notch, [w * 0.12, w * 0.2, w * 0.12, 0.0], Cutter.INK)


## The fields burning on the horizon behind him: one low line of fire along the far
## stubble, the tongues leaning down the wind off one burning edge, the stubble black
## against it. It stands behind his brim, high over the name.
static func _fields(k: Cutter, up: float, b: int) -> void:
	var foot := 430.0 + (1.0 - up) * 380.0
	var n := ceili((k.half + 80.0) * 2.0 / 84.0)
	# The burning edge the tongues stand off, broken here and there.
	for i in 7:
		var x0 := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.04) / 7.0)
		var x1 := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.94 - 0.12 * k.roll(i, 11.0)) / 7.0)
		k.band(k.through([Vector2(x0, foot + 2.0), Vector2(lerpf(x0, x1, 0.3), foot - 6.0), Vector2(lerpf(x0, x1, 0.7), foot - 3.0), Vector2(x1, foot + 2.0)], 4), [0.0, 22.0, 20.0, 0.0], Cutter.WHITE, 5.0, Cutter.INK)
	for i in n:
		var x := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.5 + 0.6 * (k.roll(i, 3.0) - 0.5)) / n)
		var out := smoothstep(300.0, 900.0, absf(x))
		var tall := (70.0 + 150.0 * k.roll(i, 5.0)) * (1.0 if i % 3 else 0.6) * lerpf(0.8, 1.3, out) * minf(1.0, up)
		var sway := tall * 0.1 * (k.roll(i, 9.0 + b % 2) - 0.5) + tall * 0.06
		_tongue(k, Vector2(x, foot + 2.0), tall, tall * (0.5 + 0.24 * k.roll(i, 7.0 + b % 2)), 46.0 + 22.0 * k.roll(i, 6.0), sway, Cutter.WHITE)
	# The stubble, in sheaves of black stalks standing against the fire.
	var m := ceili(n * 0.4)
	for i in m:
		var x := lerpf(-k.half - 40.0, k.half + 40.0, (i + 0.5 + 0.7 * (k.roll(i, 13.0) - 0.5)) / m)
		for j in 2:
			var at := Vector2(x + j * 14.0, foot + 16.0)
			var tip := at + Vector2(j * 10.0 - 2.0, -34.0 - 26.0 * k.roll(i * 3 + j, 15.0))
			k.band([at, tip], [12.0, 0.0], Cutter.INK)

## A line of fire runs across the street on the wind, the dark burnt behind it.
static func _sweeps(k: Cutter, came: float, f: int) -> void:
	var front := lerpf(-k.half - 200.0, k.half + 260.0, came)
	var ring := [Vector2(-k.half - 80, -60)]
	var roots := []
	for i in 11:
		var y := -40.0 + i * 80.0 + 20.0 * k.roll(i, 5.0)
		var x := front - 50.0 * k.roll(i, 2.0 + f % 2) - y * 0.1
		ring.append(Vector2(x - 10.0, y - 34.0))
		ring.append(Vector2(x + 20.0, y + 6.0))
		roots.append(Vector2(x + 6.0, y))
	ring.append(Vector2(front - 80.0, 790))
	ring.append(Vector2(-k.half - 80, 790))
	k.mass(ring, Cutter.INK)
	for i in roots.size():
		var tall := 90.0 + 170.0 * k.roll(i, 4.0 + f)
		_tongue(k, roots[i], tall, tall * 0.9, 40.0 + 22.0 * k.roll(i, 6.0), 16.0 * (k.roll(i, 8.0 + f) - 0.5), Cutter.WHITE)

static func _portrait(k: Cutter, up: float, t: float, f: int) -> void:
	var gust := sin(f * 0.69)
	k.bust(up, -65.0, sin(t * 5.3))
	k.impression(Print.BODY)
	k.impression(Print.HAT, Vector2(159, 107), gust * 0.019)
	if t < HURL:
		var turn: float = k.pose(t, DRAW, [0.0, -0.14, -0.21])
		var lift: float = k.pose(t, CATCH, [59.0, 23.0, -4.0, 0.0])
		k.push(Vector2(232, 183 + lift), turn)
		k.push(Vector2(-232, -183))
		k.impression(Print.TORCH)
		k.impression(Print.FIRE, Vector2(255, 88), gust * 0.045, Vector2.ZERO, Vector2(1.0 + 0.055 * gust, 1.0 - 0.06 * gust))
		# Tongues peel off the leading edge and tear west across the page.
		for i in 4:
			var age := fposmod(1.4 * t + 0.29 * i, 1.0)
			var tip := Vector2(138.0 - 176 * age, 31.0 + 14.0 * sin(7.0 * age + 2.0 * i))
			k.cut(tip, tip + Vector2(-72.0, gust * 12.0), 6.0 * (1.0 - age), Cutter.FOE, -7.0 + i * 4.0)
		k.pop()
		k.pop()
	else:
		k.path("M210 258L211 208 226 172 240 167 250 177 239 186 267 154 278 159 255 194 268 189 267 203 246 223 244 264Z", Cutter.INK, 2.0)
		k.cut(Vector2(225, 209), Vector2(246, 194), 5, Cutter.WHITE, -3.0)
	k.impression(Print.LINE, Vector2(146, 286), 0.0, Vector2.ZERO, Vector2(1.0, 1.0 + 0.26 * gust))
	k.end_bust()


static func _brand(k: Cutter, at: Vector2, turn: float, size: float, lit: int, b: int) -> void:
	k.push(at, turn, Vector2(size, size))
	if lit >= 1:
		var tall := 160.0 if lit == 1 else 300.0
		_fire(k, Vector2(0, -84), 220.0, tall, 5, 2.0 + b % 2 * 0.5, Cutter.FOE, Cutter.WHITE if lit == 2 else -1, 7.0, b % 2, 0.42)
	# The basket: the fire glowing through it over the black coals.
	k.path(BASKET, Cutter.FOE if lit >= 1 else Cutter.INK, 6.0, Cutter.INK)
	for c: Array in [[-50.0, -40.0, 46.0], [20.0, -30.0, 54.0], [64.0, -56.0, 34.0], [-8.0, 30.0, 36.0], [-70.0, -74.0, 28.0]]:
		k.round(Vector2(c[0], c[1]), c[2], Cutter.INK, 0.0, Cutter.INK, c[0] * 0.1, 0.8, 9)
	# The bars, bowed out from the socket to the hoop, the near ones lit down one side.
	for i in 5:
		var x := -100.0 + i * 50.0
		var line := k.through([Vector2(x * 0.36, 96), Vector2(x * 1.0, 10), Vector2(x * 1.12, -92)], 5)
		k.band(line, [12.0, 18.0, 20.0, 18.0, 16.0], Cutter.INK, 4.0, Cutter.INK)
		if i < 3:
			k.band(k.through([Vector2(x * 0.36 - 3.0, 80), Vector2(x * 1.0 - 5.0, 8), Vector2(x * 1.12 - 5.0, -80)], 4), [0.0, 6.0, 6.0, 0.0], Cutter.WHITE)
	# The hoop round its mouth, seen a little from below: its near edge thick and lit,
	# the far edge lost in the fire.
	k.band(k.through([Vector2(-122, -96), Vector2(-60, -84), Vector2(20, -82), Vector2(122, -96)], 5), [12.0, 24.0, 24.0, 20.0, 12.0], Cutter.INK, 4.0, Cutter.INK)
	k.band(k.through([Vector2(-116, -100), Vector2(-60, -90), Vector2(10, -88)], 4), [0.0, 9.0, 7.0, 0.0], Cutter.WHITE)
	# The pole's socket under it, a collar on it.
	k.band([Vector2(0, 88), Vector2(0, 136)], [40.0, 34.0], Cutter.INK, 4.0, Cutter.INK)
	k.cut(Vector2(-14, 100), Vector2(-12, 130), 7.0, Cutter.WHITE)
	# A drop of the pitch falling, burning.
	if lit == 2:
		k.push(Vector2(-44, 150 + (b % 3) * 20.0))
		k.path(DROP, Cutter.FOE, 4.0, Cutter.INK)
		k.pop()
	k.pop()


# ------------------------------------------------------------------ the brand and the line
## The brand thrown, turning over, coming at us, its fire streaming back off it.
static func _flying(k: Cutter, t: float, f: int) -> void:
	var from := Vector2(118, 335)
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.42), from.lerp(hit, 0.82)])
	var size: float = k.pose(t, HURL, [0.74, 1.1])
	var turn: float = k.pose(t, HURL, [0.9, 2.1])
	var up := Vector2(0, -1).rotated(turn)
	k.push(at, 0.0, Vector2(SIZE * size, SIZE * size))
	k.band([up * -420.0, up * 60.0], [40.0, 36.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.pop()
	_brand(k, at, turn, SIZE * size, 2, f / 3)


## It lands: one drawing the other way round.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 150.0, 1300.0, 41, 9.0, Cutter.INK, 0.0, TAU, 1.3)
	k.band(_spine(k.half, 40.0, 640.0), [0.0, 34.0, 40.0, 34.0, 0.0], Cutter.INK)
	k.push(hit, 2.3, Vector2(1.5, 1.5))
	k.path(BASKET, Cutter.INK, 10.0, Cutter.INK)
	k.band([Vector2(0, 92), Vector2(0, 280)], [40.0, 34.0], Cutter.INK)
	for i in 4:
		var x := -75.0 + i * 50.0
		k.band(k.through([Vector2(x * 0.4, 70), Vector2(x * 1.0, 6), Vector2(x * 1.1, -76)], 4), [0.0, 12.0, 14.0, 0.0], Cutter.WHITE)
	k.pop()


## Where it landed the page catches in a line across the wind, as the stubble does, a
## gap left in it; the fire runs out along the line from the brand both ways, burns
## the page through, and its tongues stand up off the line's lee edge, leaning down the
## wind. The burnt edges curl back in bone.
static func _line(k: Cutter, t: float, b: int) -> void:
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var low: float = [430.0, 570.0, 700.0, 780.0][step]
	var high: float = [246.0, 220.0, GAP.y, GAP.y][step]
	var top: float = [GAP.x, 60.0, -10.0, -60.0][step]
	var wide: float = [16.0, 32.0, 48.0, BURNT][step]
	var grow := 0.5 + 0.5 * float(step) / 3.0
	var runs := [[high, low, GAP.y, 6]]
	if step >= 1:
		runs.append([top, GAP.x, GAP.x, 3])
	for r: Array in runs:
		var a: float = r[0]
		var z: float = r[1]
		var end: float = r[2]
		var n: int = r[3]
		# Its fire, up off the lee edge: clumps of flame standing up off it, leaning a
		# little down the wind, the big ones with a heart of bone.
		var clumps := maxi(2, n - 2)
		for i in clumps:
			var y := lerpf(a, z, (i + 0.5 + 0.5 * (k.roll(i, 31.0 + a * 0.01) - 0.5)) / clumps)
			var p := _at(y, k.half) + _side(y, k.half) * (_width(y, wide, end) * 0.5 + 2.0)
			var h := (90.0 + 110.0 * k.roll(i, 5.0 + b % 2 + a * 0.01)) * grow * minf(1.0, absf(y - end) / 90.0 + 0.35)
			var w := (100.0 + 50.0 * k.roll(i, 3.0 + a * 0.01)) * grow
			_fire(k, p, w, h, 3 + i % 2, 11.0 + i * 1.7 + a * 0.01, Cutter.FOE, Cutter.WHITE if h > 110.0 else -1, 7.0, b % 2, 0.22)
		# The charred edges, each a broken lip of bone, the burnt-through middle black
		# between them, the char curling off.
		for s: float in [-1.0, 1.0]:
			for q in 3:
				var u0: float = [0.0, 0.36, 0.72][q] + 0.05 * k.roll(q, 41.0 + s)
				var u1: float = [0.3, 0.64, 1.0][q] - 0.05 * k.roll(q, 43.0 + s)
				var pts := []
				var ws := []
				for j in 9:
					var y := lerpf(a, z, lerpf(u0, u1, j / 8.0))
					var wd := _width(y, wide, end)
					pts.append(_at(y, k.half) + _side(y, k.half) * s * (wd * 0.5 + 7.0))
					ws.append(minf(20.0, 6.0 + wd * 0.3) * (0.6 + 0.4 * sin(PI * j / 8.0)) * (0.8 + 0.4 * k.roll(j + q * 9, 47.0 + s)))
				ws[0] = 0.0
				ws[8] = 0.0
				k.band(pts, ws, Cutter.WHITE)
		for q in n:
			if k.roll(q, 13.0 + b % 2 + a * 0.01) < 0.5:
				continue
			var y := lerpf(a, z, (q + 0.5) / n)
			var s := 1.0 if q % 2 else -1.0
			var side := _side(y, k.half) * s
			var p: Vector2 = _at(y, k.half) + side * (_width(y, wide, end) * 0.5 + 12.0)
			k.band(k.through([p - side * 4.0, p + side * 8.0 + Vector2(0, 6), p + side * 14.0 + Vector2(0, 18), p + side * 6.0 + Vector2(0, 26)], 4), [9.0, 8.0, 6.0, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ how it goes
## Where the brand lands: off his far shoulder, clear of his face.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(570.0, half - 150.0), 330.0)


## The line of fire at `y` down the page: through where the brand lands, across the
## wind, wavering a little.
static func _at(y: float, half: float) -> Vector2:
	var hit := _hit(half)
	return Vector2(hit.x + (y - hit.y) * LEAN + 12.0 * sin(y * 0.019 + 0.6), y)


## The way across the line, to its lee.
static func _side(y: float, half: float) -> Vector2:
	var d := (_at(y + 4.0, half) - _at(y - 4.0, half)).normalized()
	return Vector2(d.y, -d.x)


## How wide the line has burnt at `y`, coming to a point at the gap.
static func _width(y: float, wide: float, end: float) -> float:
	return wide * minf(1.0, absf(y - end) / 70.0)


## The middle of the line from `a` to `b` down the page, for the blow.
static func _spine(half: float, a: float, b: float) -> Array:
	var out := []
	for q in 6:
		out.append(_at(lerpf(a, b, q / 5.0), half))
	return out


## One edge of the burnt line (s 1 its lee, -1 the other) from the foot of the page up
## to the gap, the middle across the gap, and that edge again to the top.
static func _edge(s: float, half: float) -> Array:
	var out := []
	for q in 15:
		var y := lerpf(800.0, GAP.y, q / 14.0)
		out.append(_at(y, half) + _side(y, half) * s * _width(y, BURNT, GAP.y) * 0.5)
	for q in 15:
		var y := lerpf(GAP.x, -80.0, q / 14.0)
		out.append(_at(y, half) + _side(y, half) * s * _width(y, BURNT, GAP.x) * 0.5)
	return out


## The two burnt strips, the page to the lee of the line, and the rest in three.
static func pieces(half: float) -> Array:
	var lee := _edge(1.0, half)
	var ash := _edge(-1.0, half)
	var low := []
	var high := []
	for q in 15:
		low.append(lee[q])
	for q in range(14, -1, -1):
		low.append(ash[q])
	for q in range(15, 30):
		high.append(lee[q])
	for q in range(29, 14, -1):
		high.append(ash[q])
	var far := half + 900.0
	var right := lee.duplicate()
	right.append(Vector2(far, -400))
	right.append(Vector2(far, 1200))
	# The rest of the page, cut in three from the line out to the far side.
	var at_gap := _at((GAP.x + GAP.y) * 0.5, half)
	var top := [at_gap, Vector2(-far, -300), Vector2(-far, -900)]
	for q in range(29, 14, -1):
		top.append(ash[q])
	var mid := [Vector2(-far, 1100), Vector2(-far, -300), at_gap]
	var bottom := [Vector2(-far, 1100)]
	for q in range(14, -1, -1):
		var y: float = ash[q].y
		if y < 560.0:
			mid.append(ash[q])
	for q in 15:
		var y: float = ash[q].y
		if y >= 560.0:
			bottom.append(ash[q])
	mid.append(_at(560.0, half) - _side(560.0, half) * BURNT * 0.5)
	bottom.append(_at(560.0, half) - _side(560.0, half) * BURNT * 0.5)
	bottom.reverse()
	return [low, high, right, top, mid, bottom]


static func behind(_t: float) -> int:
	return -1


## The burnt line falls to ash first, gone in two drawings; a drawing later the page to
## its lee goes off on the wind, and the rest of it peels back the other way.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i <= 1:
		return Transform2D(0.0, Vector2.ONE * maxf(0.02, 1.0 - u * 1.9), 0.0, Vector2(0, 320.0 * u * u))
	if i == 2:
		var v := maxf(0.0, u - 0.14) / 0.86
		return Transform2D(0.4 * v, WIND * half * 2.2 * v * v)
	var j := i - 3
	var w := maxf(0.0, u - 0.2 - 0.08 * j) / (0.8 - 0.08 * j)
	return Transform2D(-0.22 * w * [1.0, 0.6, 0.9][j], Vector2(-half * 1.3 * w * w, [-160.0, 60.0, 260.0][j] * w))
