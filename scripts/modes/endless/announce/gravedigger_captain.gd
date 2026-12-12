extends RefCounted
## The Captain shrugs his spade off his shoulder. A few clods come free
## before he splits the street down the middle.

const Print := preload("res://scripts/modes/endless/announce/gravedigger_captain_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "gravedigger_captain"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
const MARGIN := 48.0
const HAFT := 460.0
const GAPE := 70.0

const BLADE := "M-66 0 Q-72 -64 -68 -140 Q-66 -174 -42 -180 L42 -180 Q66 -174 68 -140 Q72 -64 66 0 Q32 16 0 18 Q-32 16 -66 0Z"
const GRIP := "M-14 -30 L14 -30 L20 0 Q56 18 54 52 Q52 70 34 72 L-34 72 Q-52 70 -54 52 Q-56 18 -20 0Z"
const GRIP_HOLE := "M-30 30 Q-26 16 -8 14 L8 14 Q26 16 30 30 Q32 44 22 46 L-22 46 Q-32 44 -30 30Z"
const CLOD := "M-20 -8 Q-14 -22 2 -20 Q20 -18 22 -2 Q24 14 6 18 Q-14 20 -20 6Z"
const MOUND := [Vector2(-60, 330), Vector2(20, 272), Vector2(110, 244), Vector2(200, 256), Vector2(280, 300),
	Vector2(340, 372), Vector2(380, 452), Vector2(400, 540), Vector2(410, 800)]
const RIDGE := 7
const TUMBLE := [[326, 318, 1.7], [372, 392, 1.4], [424, 456, 1.15]]
const STONES := [[90, 330, 0.4], [210, 380, 1.9], [60, 450, 2.6]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_heaped(k, k.pose(t, 0.0, [0.3, 0.68, 1.1]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [12.0, -8.0, 3.0, 0.0]), k.pose(t, STRIKE + 0.083, [22.0, -12.0, 5.0, 0.0]))
	k.push(jolt)
	var up := 0.0
	_earth(k, k.pose(t, 0.25, [0.4, 0.75, 1.0]), b)
	if t >= RISE:
		up = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_portrait(k, up, t, f)
	if t >= STRIKE + 0.083:
		_trench(k, t, b)
	k.pop()
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [92.0, 79.0, 85.0]))


# ------------------------------------------------------------------ earth
## The earth comes down over the street from above, shovelful on shovelful.
static func _heaped(k: Cutter, came: float, f: int) -> void:
	var foot := lerpf(-80.0, 800.0, came)
	var top := []
	var n := 14
	for i in n + 1:
		var x := lerpf(-k.half - 40.0, k.half + 40.0, float(i) / n)
		top.append(Vector2(x, foot - 40.0 * k.roll(i, 3.0 + f) - 30.0 * sin(i * 1.7)))
	var ring := [Vector2(-k.half - 40, -60), Vector2(k.half + 40, -60)]
	for i in range(n, -1, -1):
		ring.append(top[i])
	k.mass(ring, Cutter.INK)
	_lip(k, top, 22.0, f)
	for i in 9:
		var c := Vector2(lerpf(-k.half, k.half, k.roll(i, 5.0)), foot + 20.0 + 60.0 * k.roll(i, 6.0 + f))
		_clod(k, c, 1.0 + 0.6 * k.roll(i, 7.0), i)


## A lit edge of dug earth along `top`, broken where the lumps are.
static func _lip(k: Cutter, top: Array, w: float, seed_value: int) -> void:
	for i in top.size() - 1:
		if Cutter.roll(i, 13.0 + seed_value) < 0.18:
			continue
		var a: Vector2 = top[i]
		var z: Vector2 = top[i + 1]
		var lump := (z - a).orthogonal().normalized() * -14.0 * Cutter.roll(i, 17.0)
		var wide := w * (0.7 + 0.5 * Cutter.roll(i, 19.0))
		k.band([a + (z - a) * 0.06, a.lerp(z, 0.4) + lump, z - (z - a) * 0.06], [0.0, wide, 0.0], Cutter.WHITE)


## A clod: a black lump lit along its top.
static func _clod(k: Cutter, c: Vector2, size: float, i: int) -> void:
	k.push(c, 0.7 * Cutter.roll(i, 23.0), Vector2(size, size))
	k.path(CLOD, Cutter.INK, 5.0, Cutter.INK)
	k.band(k.through([Vector2(-16, -8), Vector2(0, -18), Vector2(18, -6)], 3), [0.0, 7.0, 0.0], Cutter.WHITE)
	k.pop()


## The grave behind him on the left: one broad mound of dug earth rising with the page,
## lit thick along its ridge and down its near flank until the dark under the name takes
## it, stones in its face, clods tumbling off it, the cross leaning in its top.
static func _earth(k: Cutter, up: float, b: int) -> void:
	var sink := (1.0 - up) * 420.0
	var reach := clampf((k.half - 400.0) / 460.0, 0.5, 1.0)
	var ridge := []
	for p: Vector2 in MOUND:
		ridge.append(Vector2(-k.half + p.x * reach, p.y + sink))
	var ring := ridge.duplicate()
	ring.append(Vector2(-k.half - 60.0, 800.0 + sink))
	k.mass(ring, Cutter.INK, MARGIN * 0.6, Cutter.INK)
	var lit := []
	for i in RIDGE:
		lit.append(ridge[i])
	k.band(k.through(lit, 4), [0.0, 44.0, 58.0, 60.0, 54.0, 42.0, 26.0, 0.0], Cutter.WHITE)
	# A second, broken light lower in its face where the spade cut it.
	k.band(k.through([ridge[0] + Vector2(10, 70), ridge[1] + Vector2(10, 92), ridge[2] + Vector2(0, 104), ridge[3] + Vector2(-20, 96)], 3), [0.0, 22.0, 24.0, 0.0], Cutter.WHITE)
	k.band(k.through([ridge[3] + Vector2(-10, 150), ridge[4] + Vector2(-50, 130), ridge[5] + Vector2(-70, 100)], 3), [0.0, 22.0, 0.0], Cutter.WHITE)
	k.band(k.through([ridge[0] + Vector2(0, 170), ridge[1] + Vector2(30, 196), ridge[2] + Vector2(30, 214)], 3), [0.0, 22.0, 0.0], Cutter.WHITE)
	for i in STONES.size():
		var q: Array = STONES[i]
		var c := Vector2(-k.half + float(q[0]) * reach, float(q[1]) + sink)
		if not _in_name(k.half, c, 40.0):
			k.push(c, float(q[2]), Vector2(1.3, 1.3))
			k.path("M-16 -6 L4 -14 L18 0 L6 12 L-12 8Z", Cutter.WHITE, 4.0, Cutter.INK)
			k.pop()
	for i in TUMBLE.size():
		var q: Array = TUMBLE[i]
		var c := Vector2(-k.half + float(q[0]) * reach, float(q[1]) + sink + (b % 2) * 4.0)
		if not _in_name(k.half, c, 50.0):
			_clod(k, c, float(q[2]), i)
	_cross(k, ridge[2] + Vector2(6, 12), b)

## A grave's cross, two rough staves lashed, leaning in the heap: lit down one side.
static func _cross(k: Cutter, foot: Vector2, b: int) -> void:
	k.push(foot, -0.16 + (0.01 if b % 2 else 0.0))
	k.band([Vector2(0, 30), Vector2(0, -196)], [24.0, 20.0], Cutter.INK, 8.0, Cutter.INK)
	k.band([Vector2(-64, -140), Vector2(68, -148)], [20.0, 18.0], Cutter.INK, 8.0, Cutter.INK)
	k.band([Vector2(0, 30), Vector2(0, -196)], [24.0, 20.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-64, -140), Vector2(68, -148)], [20.0, 18.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-6, 10), Vector2(-5, -186)], [10.0, 9.0], Cutter.WHITE)
	# The lashing where they cross.
	k.cut(Vector2(-16, -158), Vector2(16, -132), 7.0, Cutter.WHITE)
	k.cut(Vector2(-16, -132), Vector2(16, -158), 7.0, Cutter.WHITE)
	k.pop()


## Half the width of the black kept round the name.
static func _name_half(half: float) -> float:
	return minf(650.0, half * 0.9 + 30.0)


## Whether a thing at `c` this big would come within the black kept round the name.
static func _in_name(half: float, c: Vector2, r: float) -> bool:
	var w := _name_half(half)
	var near := Vector2(clampf(c.x, -w, w), clampf(c.y, 0.0, 150.0))
	return c.distance_to(near) < r


static func _portrait(k: Cutter, up: float, t: float, f: int) -> void:
	var breath := sin(5.2 * t)
	k.bust(up, -96.0, breath)
	k.impression(Print.BODY)
	k.impression(Print.BEARD, Vector2(122, 122), breath * 0.031, Vector2(0, breath * 1.7))
	if t < HURL:
		var turn: float = k.pose(t, DRAW, [0.0, 0.07, 0.20])
		k.impression(Print.SPADE, Vector2(208, 112), turn + 0.022 * breath)
		var u := fposmod(t * 1.14, 1.0)
		k.impression(Print.CLAY, Vector2(260, 145), u * 0.57, Vector2(u * 35, u * u * 139), Vector2.ONE * (1.0 - u * 0.63))
		if f % 5 < 3:
			_clod(k, Vector2(248, 133 + 19 * (f % 5)), 0.26, f)
	k.end_bust()
	if t >= HURL and t < STRIKE:
		var at: Vector2 = k.pose(t, HURL, [Vector2(190, 248), Vector2(339, 218)])
		var turn: float = k.pose(t, HURL, [1.32, 2.74])
		_spade(k, at, turn, 0.96 if t < HURL + 0.08 else 1.18, HAFT, f / 3)


static func _spade(k: Cutter, foot: Vector2, turn: float, size: float, haft: float, _b: int) -> void:
	k.push(foot, turn, Vector2(size, size))
	k.band([Vector2(0, 10), Vector2(0, haft)], [30.0, 26.0], Cutter.INK, MARGIN * 0.6, Cutter.INK)
	k.path(BLADE, Cutter.INK, MARGIN * 0.6, Cutter.INK)
	k.push(Vector2(0, haft))
	k.path(GRIP, Cutter.INK, MARGIN * 0.6, Cutter.INK)
	k.path(GRIP, Cutter.INK, 5.0, Cutter.WHITE)
	k.path(GRIP_HOLE, Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-34, 56), Vector2(30, 56)], [7.0, 6.0], Cutter.WHITE)
	k.pop()
	k.band([Vector2(0, 10), Vector2(0, haft)], [30.0, 26.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-8, 30), Vector2(-6, haft - 30.0)], [10.0, 8.0], Cutter.WHITE)
	k.path(BLADE, Cutter.INK, 12.0, Cutter.WHITE)
	k.mass([Vector2(-58, -178), Vector2(58, -178), Vector2(66, -148), Vector2(-66, -148)], Cutter.FOE, 4.0, Cutter.INK)
	k.band(k.through([Vector2(0, 0), Vector2(2, -70), Vector2(0, -136)], 3), [18.0, 12.0, 0.0], Cutter.WHITE)
	k.mass([Vector2(-50, -14), Vector2(-54, -80), Vector2(-50, -138), Vector2(-14, -142), Vector2(-12, -76), Vector2(-14, -10)], Cutter.WHITE)
	# The socket where blade meets haft.
	k.band([Vector2(-22, 6), Vector2(22, 6)], [16.0, 16.0], Cutter.WHITE, 4.0, Cutter.INK)
	k.pop()


## It bites: one drawing the other way round, the blade in the page.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 160.0, 1400.0, 41, 9.0, Cutter.INK, 0.0, TAU, 1.3)
	k.push(hit - Vector2(0, -170.0 * 1.6).rotated(PI + 0.3), PI + 0.3, Vector2(1.6, 1.6))
	k.path(BLADE, Cutter.INK)
	k.band([Vector2(0, 10), Vector2(0, HAFT)], [30.0, 26.0], Cutter.INK)
	k.pop()


## Where it bit the spade stands in the page by itself; the trench gapes out of the bite
## to the edge, its lips lit and broken, clods tumbling into it; short cracks run out of
## the bite the other ways.
static func _trench(k: Cutter, t: float, b: int) -> void:
	var open: float = k.pose(t, STRIKE + 0.083, [0.35, 0.65, 0.88, 1.0])
	var hit := _hit(k.half)
	var lips := _lips(hit, k.half, open)
	var upper: Array = lips[0]
	var lower: Array = lips[1]
	var ring := upper.duplicate()
	for i in range(lower.size() - 1, 0, -1):
		ring.append(lower[i])
	k.mass(ring, Cutter.INK, 10.0, Cutter.INK)
	# The lips: the far one lit thick along its broken edge, the near one thinner.
	k.band(upper, _lip_widths(upper.size(), 20.0 + 16.0 * open, 1), Cutter.WHITE)
	k.band(lower, _lip_widths(lower.size(), 8.0 + 6.0 * open, 2), Cutter.WHITE)
	for i in 5:
		var u := 0.2 + 0.16 * i
		var p := Cutter.along(upper, u).lerp(Cutter.along(lower, u), 0.3 + 0.4 * k.roll(i, 3.0 + b % 2))
		_clod(k, p + Vector2(0, 10.0 * (b % 2)), 0.6 + 0.5 * k.roll(i, 4.0), i)
	# Cracks out of the bite the other ways, from under the blade.
	for a: float in CRACKS:
		var line := _crack(hit, a, 270.0 * open)
		k.band(line, [16.0, 13.0, 10.0, 6.0, 0.0], Cutter.WHITE, 4.0, Cutter.INK)
	var turn := PI + 0.3
	_spade(k, hit - Vector2(0, -170.0 * 1.1).rotated(turn), turn, 1.1, HAFT, b)


## How broad a lip's light is, point by point: none at its ends, pinched once.
static func _lip_widths(n: int, w: float, seed_value: int) -> Array:
	var out := []
	for i in n:
		var pinch := i == 0 or i == n - 1 or i == n / 2 + seed_value - 1
		out.append(0.0 if pinch else w * (0.7 + 0.5 * Cutter.roll(i, 61.0 + seed_value)))
	return out


## The ways the cracks run out from the bite (besides the trench), and on out as the cuts
## the page comes apart along.
const CRACKS := [0.65, 3.0, -2.45, -0.85]


## A crack from `hit` toward `a`, this long, wavering.
static func _crack(hit: Vector2, a: float, long: float) -> Array:
	var line := []
	for q in 5:
		var r := long * q / 4.0
		line.append(hit + Vector2.from_angle(a + 0.14 * sin(q * 2.1 + a * 3.0)) * r)
	return line


## The two lips of the trench, from the bite to past the edge, gaping `open`.
static func _lips(hit: Vector2, half: float, open: float) -> Array:
	var upper := []
	var lower := []
	var n := 8
	var far := half + 60.0
	for i in n + 1:
		var u := float(i) / n
		var x := lerpf(hit.x, far, u)
		var mid := hit.y - 70.0 * u + 10.0 * sin(i * 2.7)
		var gape := GAPE * open * pow(u, 0.7) * (0.8 + 0.4 * Cutter.roll(i, 31.0))
		if i == 0:
			upper.append(hit)
			lower.append(hit)
			continue
		upper.append(Vector2(x, mid - gape * 0.5 - 6.0 * Cutter.roll(i, 33.0)))
		lower.append(Vector2(x, mid + gape * 0.5 + 6.0 * Cutter.roll(i, 35.0)))
	return [upper, lower]


# ------------------------------------------------------------------ how it goes
## Where the spade bites: out past his far shoulder, clear of his face.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(470.0, half - 170.0), 360.0)


## The trench, and the rest of the page in five around the bite, cut along the cracks.
static func pieces(half: float) -> Array:
	var hit := _hit(half)
	var lips := _lips(hit, half, 1.0)
	var upper: Array = lips[0]
	var lower: Array = lips[1]
	var far := half * 2.0 + 900.0
	upper.append(Vector2(far, upper[upper.size() - 1].y))
	lower.append(Vector2(far, lower[lower.size() - 1].y))
	var ditch := upper.duplicate()
	for i in range(lower.size() - 1, 0, -1):
		ditch.append(lower[i])
	var out := [ditch]
	var lines := [lower]
	for a: float in CRACKS:
		var line := _crack(hit, a, 270.0)
		var last: Vector2 = line[line.size() - 1]
		line.append(hit + (last - hit).normalized() * far)
		lines.append(line)
	lines.append(upper)
	for s in lines.size() - 1:
		var a: Array = lines[s]
		var z: Array = lines[s + 1]
		var ring := [hit]
		for q in range(1, a.size()):
			ring.append(a[q])
		# Round from the end of the one to the end of the other, far out.
		var a_end: Vector2 = a[a.size() - 1]
		var z_end: Vector2 = z[z.size() - 1]
		var from := (a_end - hit).angle()
		var to := (z_end - hit).angle()
		while to < from:
			to += TAU
		var n := int((to - from) / 0.3) + 1
		for q in range(1, n):
			ring.append(hit + Vector2.from_angle(lerpf(from, to, float(q) / n)) * far * 1.5)
		for q in range(z.size() - 1, 0, -1):
			ring.append(z[q])
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## The trench goes first, dropping into the dark; then the rest tips into it after,
## those nearest it first, each turning down about the bite as it falls.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	var hit := _hit(half)
	if i == 0:
		var s := 1.0 - 0.35 * u
		return Transform2D(0.0, Vector2(s, s), 0.0, hit * (1.0 - s) + Vector2(0, 700.0 * u * u))
	var wait: float = [0.0, 0.1, 0.3, 0.42, 0.22, 0.08][i]
	var v := maxf(0.0, u - wait) / (1.0 - wait)
	var turn: float = [0.0, -0.35, -0.25, 0.3, 0.4, 0.5][i] * v
	var fall := Vector2(0, half * 1.6 * v * v)
	return Transform2D(turn, hit - hit.rotated(turn) + fall)
