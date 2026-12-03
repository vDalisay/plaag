extends RefCounted
## The Executioner: a mountain of back comes up with the axe, it falls, and the page
## is in two with his ink standing in the split. Then the halves go.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.12
const TEAR := 2.76
const STILL := 2.3
const HIT := 1.34
const SPLIT := [-74.0, -40.0, -96.0, -52.0, -88.0, -30.0, -70.0, -22.0, -64.0, -38.0, -80.0, -46.0]


## [haft's turn in degrees, axe's head, near hand, far hand, sink of the shoulders]
const RAISE := [
	[-64.0, -150.0, 600.0, 96.0],
	[-96.0, -330.0, 470.0, 70.0],
	[20.0, -392.0, 250.0, 34.0],
	[34.0, -250.0, 96.0, 4.0],
	[46.0, -176.0, 62.0, -14.0],
	[42.0, -190.0, 70.0, -9.0],
	[43.0, -186.0, 68.0, -10.0],
	[42.0, -190.0, 70.0, -9.0],
	[44.0, -182.0, 66.0, -12.0],
	[48.0, -160.0, 58.0, -18.0],
	[56.0, -120.0, 46.0, -26.0],
	[60.0, -104.0, 42.0, -30.0],
	[24.0, -210.0, 120.0, -8.0],
]


static func draw(k: Cutter, t: float, f: int) -> void:
	_fall(k, t)
	if t < 0.2:
		return
	if t >= HIT and t < HIT + 0.083:
		_blow(k)
		return
	var b := f / 3
	if t < HIT:
		_standing(k, k.pose(t, 0.25, RAISE), b, t)
		return
	var jolt: float = k.pose(t, HIT + 0.083, [18.0, -10.0, 5.0, -2.0, 0.0])
	k.push(Vector2(0, jolt))
	_struck(k, b, t)
	k.pop()
	if t >= HIT + 0.25:
		k.name_at(Vector2(0, 640), k.pose(t, HIT + 0.25, [146.0, 116.0, 122.0]), -0.03)

## The page comes down like a blade.
static func _fall(k: Cutter, t: float) -> void:
	var down: float = k.pose(t, 0.0, [0.34, 0.80, 1.0, 1.0])
	if down >= 1.0:
		k.sheet(Cutter.INK)
		return
	var edge := 760.0 * down
	var ring := [Vector2(-k.half - 40, -60), Vector2(k.half + 40, -60)]
	for i in 25:
		ring.append(Vector2(lerpf(k.half + 40, -k.half - 40, i / 24.0), edge + 26.0 * k.roll(i, 2.0) - 60.0 * absf(i / 24.0 - 0.5)))
	k.mass(ring, Cutter.INK, 5.0, Cutter.FOE)


## `turn` degrees of the haft out of the axe's head; the edge looks along +y.
static func _axe(k: Cutter, at: Vector2, turn: float, size: float, broken := false) -> void:
	k.push(at, deg_to_rad(turn), Vector2(size, size))
	k.band([Vector2(-34, 0), Vector2(200, -6), Vector2(420, 2), Vector2(660, -4)], [30.0, 33.0, 28.0, 36.0], Cutter.INK, 4.0)
	for c: Array in [[90, -7, 260, -11, 5.0], [130, 6, 190, 5, 3.0], [300, -4, 420, -2, 4.6], [470, 5, 620, 1, 6.0], [330, 7, 372, 8, 2.6]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	k.path("M-46 -30 L-34 -66 L-8 -128 L8 -84 L34 -62 L42 -30 L46 26 Q66 112 206 176 Q176 212 128 240 L118 222 L106 248 Q60 268 2 270 Q-54 268 -108 246 L-128 232 L-130 218 L-152 222 Q-196 196 -222 164 Q-86 106 -52 26Z", Cutter.INK, 5.0)
	k.path("M206 176 Q176 212 128 240 L118 222 L106 248 Q60 268 2 270 Q-54 268 -108 246 L-128 232 L-130 218 L-152 222 Q-196 196 -222 164 L-176 166 Q-140 192 -112 204 L-96 200 L-70 222 Q-30 232 4 232 Q50 232 84 216 L96 198 L112 202 Q146 188 166 168Z", Cutter.FOE)
	# The light runs up the face from the edge and dies at the socket.
	for c: Array in [[-168, 152, -58, 60, 13.0], [-118, 182, -44, 70, 5.0], [-84, 196, -34, 90, 9.0], [-40, 212, -22, 110, 4.0], [4, 214, 0, 92, 7.0], [62, 206, 26, 118, 4.0], [140, 168, 62, 92, 10.0], [104, 180, 44, 96, 3.6]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	k.cut(Vector2(-10, -118), Vector2(-28, -44), 7.0)
	k.path("M-40 -22 L36 -24 L38 -14 L-42 -10Z M-44 12 L40 14 L42 22 L-46 24Z", Cutter.WHITE)
	k.pop()


static func _hood(k: Cutter, at: Vector2, turn: float, size: float, wide: float) -> void:
	k.push(at, turn, Vector2(size, size))
	k.path("M-66 92 Q-88 22 -58 -34 Q-34 -84 34 -150 Q34 -96 60 -40 Q88 24 64 96 L40 84 L24 118 L2 92 L-20 124 L-38 88 Z", Cutter.INK, 3.0)
	k.comb(k.through([Vector2(-68, 60), Vector2(-72, 8), Vector2(-54, -40), Vector2(-20, -90), Vector2(28, -140)]), -58.0, 9.0, 9, 4.0, Cutter.WHITE, 0.9)
	k.cut(Vector2(38, -108), Vector2(66, 40), 8.0, Cutter.WHITE, -9.0)
	k.cut(Vector2(-58, 6), Vector2(-8, 24), wide * 1.1, Cutter.WHITE, -4.0)
	k.cut(Vector2(58, 8), Vector2(12, 24), wide, Cutter.WHITE, 4.0)
	for i in 5:
		k.cut(Vector2(-7 + 4.0 * k.roll(i, 2.0), 48 + i * 11), Vector2(9 - i, 45 + i * 11), 4.0)
	k.pop()


static func _hand(k: Cutter, at: Vector2, turn: float, size := 1.0) -> void:
	k.push(at, turn, Vector2(size, size))
	for i in 4:
		k.path("M%d -34 Q%d -42 %d -34 L%d 30 Q%d 40 %d 30Z" % [-44 + i * 22, -33 + i * 22, -23 + i * 22, -24 + i * 22, -34 + i * 22, -43 + i * 22], Cutter.INK, 3.0)
		k.cut(Vector2(-38 + i * 22, -30), Vector2(-37 + i * 22, 18), 9.0)
	k.pop()


## Where an elbow is, between a shoulder and a hand, on the side `out`.
static func _elbow(a: Vector2, c: Vector2, upper: float, lower: float, out: float) -> Vector2:
	var d := clampf((c - a).length(), 20.0, upper + lower - 2.0)
	var x := (upper * upper - lower * lower + d * d) / (2.0 * d)
	var h := sqrt(maxf(0.0, upper * upper - x * x))
	var dir := (c - a).normalized()
	return a + dir * x + dir.orthogonal() * h * out


static func _arm(k: Cutter, shoulder: Vector2, hand: Vector2, out: float, seed_value: float, upper := 210.0, lower := 190.0) -> void:
	var e := _elbow(shoulder, hand, upper, lower, out)
	var wide := [190.0, 150.0, 108.0, 92.0, 62.0]
	var bent := k.through([shoulder, shoulder.lerp(e, 0.55) + (e - shoulder).orthogonal().normalized() * 16.0 * out, e, e.lerp(hand, 0.5) + (hand - e).orthogonal().normalized() * 14.0 * out, hand])
	k.band(bent, wide, Cutter.INK)
	# Light on the outside of it, the muscle's line on the inside.
	k.comb(_beside(bent, wide, 0.5 * out), -74.0 * out, 12.0, 9, seed_value, Cutter.WHITE, 0.7, 0.10, 0.96)
	k.cut(shoulder.lerp(e, 0.15), e, 10.0, Cutter.WHITE, 22.0 * out)
	k.cut(e.lerp(hand, 0.1), e.lerp(hand, 0.8), 8.0, Cutter.WHITE, -12.0 * out)


static func _beside(line: Array, wide: Array, part: float) -> Array:
	var out := []
	for i in line.size():
		var d: Vector2 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var g := float(i) / (line.size() - 1) * (wide.size() - 1)
		var j := mini(floori(g), wide.size() - 2)
		out.append(line[i] + d.orthogonal() * lerpf(wide[j], wide[j + 1], g - j) * part)
	return out


## He stands against the light with it over his head.
static func _standing(k: Cutter, up: Array, b: int, t: float) -> void:
	var open: float = k.pose(t, 0.25, [0.45, 0.62, 0.8, 1.0, 1.1, 1.04, 1.0])
	k.rays(Vector2(0, 430), 210.0, 1000.0 * open, 58, 7.0 + b % 2 * 0.02, Cutter.WHITE, 0.0, TAU, 1.15)
	var sink: float = up[3]
	var head := Vector2(up[1], up[2])
	var dir := Vector2.from_angle(deg_to_rad(up[0]))
	var near := head + dir * 330.0
	var far := head + dir * 225.0
	var left := Vector2(-196, 516 + sink)
	var right := Vector2(206, 508 + sink)
	_arm(k, right, near, -1.0, 5.0)
	_axe(k, head, up[0], 1.0)
	k.push(Vector2(0, sink + 46.0))
	k.path("M-470 800 L-400 620 Q-350 470 -270 420 Q-170 366 -70 352 L80 350 Q190 364 290 420 Q366 470 410 620 L490 800Z", Cutter.INK)
	k.comb(k.through([Vector2(-470, 800), Vector2(-400, 620), Vector2(-340, 480), Vector2(-266, 420)]), -130.0, 17.0, 8, 6.0, Cutter.WHITE, 0.5)
	k.comb(k.through([Vector2(286, 418), Vector2(360, 480), Vector2(410, 620), Vector2(490, 800)]), -150.0, 18.0, 8, 8.0, Cutter.WHITE, -0.5)
	for c: Array in [[-214, 440, -150, 560, 13.0], [220, 440, 150, 570, 13.0], [-160, 560, -96, 590, 9.0], [160, 572, 104, 596, 8.0], [-250, 500, -210, 640, 8.0], [262, 500, 226, 640, 9.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, 10.0)
	# The apron, in strips, with what is on it.
	k.path("M-104 590 L-30 560 L50 562 L112 594 L170 800 L-160 800Z", Cutter.WHITE)
	for c: Array in [[-110, 810, -70, 600, 30.0], [-50, 810, -34, 590, 22.0], [10, 820, 4, 570, 36.0], [66, 810, 50, 610, 20.0], [120, 810, 90, 600, 28.0], [-84, 650, -60, 580, 10.0], [34, 640, 28, 570, 10.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK)
	k.pop()
	_hood(k, Vector2(6, 424 + sink * 1.5), -0.06, 1.3, 13.0)
	_arm(k, left, far, 1.0, 2.0)
	_hand(k, far, deg_to_rad(up[0]), 1.0)
	_hand(k, near, deg_to_rad(up[0]), 1.0)

## One drawing, the other way round: the axe is all there is.
static func _blow(k: Cutter) -> void:
	k.sheet(Cutter.WHITE)
	k.rays(Vector2(-60, 470), 150, 1300, 44, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	_axe(k, Vector2(-40, 190), -8.0, 1.75)
	k.wedge(Vector2(-60, 560), Vector2(-90, 800), 70.0, Cutter.FOE)


static func _struck(k: Cutter, b: int, t: float) -> void:
	k.rays(Vector2(60, 400), 240.0, 1050.0, 64, 9.0 + b % 2 * 0.02, Cutter.WHITE, 0.0, TAU, 1.1)
	# A back higher than his hood.
	k.path("M-470 800 L-420 620 Q-390 420 -270 300 Q-140 150 70 128 Q290 130 420 270 Q530 400 560 600 L600 800Z", Cutter.INK)
	k.comb(k.through([Vector2(-420, 620), Vector2(-380, 430), Vector2(-270, 300), Vector2(-120, 178), Vector2(70, 128)]), -150.0, 19.0, 11, 6.0, Cutter.WHITE, 0.55)
	k.comb(k.through([Vector2(70, 128), Vector2(260, 150), Vector2(420, 270), Vector2(520, 420), Vector2(570, 640)]), -180.0, 22.0, 11, 8.0, Cutter.WHITE, -0.4)
	for c: Array in [[90, 150, 130, 300, 18.0], [170, 170, 230, 330, 10.0], [300, 220, 360, 420, 16.0], [-20, 170, -20, 270, 9.0], [400, 330, 430, 520, 10.0], [-230, 320, -250, 460, 12.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, -14.0)
	_arm(k, Vector2(390, 420), Vector2(400, 250), -1.0, 5.0, 190.0, 180.0)
	_hood(k, Vector2(170, 424), 0.10, 1.35, 12.0)
	_axe(k, Vector2(-112, 290), -8.0, 1.12)
	_arm(k, Vector2(-150, 400), Vector2(214, 240), 1.0, 2.0, 230.0, 220.0)
	_hand(k, Vector2(232, 246), deg_to_rad(-8.0), 1.1)
	_hand(k, Vector2(404, 224), deg_to_rad(-8.0), 1.1)
	# What flew off the block.
	var fly: float = k.pose(t, HIT + 0.083, [0.62, 0.82, 0.92, 0.97, 1.0])
	for i in 11:
		var a := lerpf(0.1, 3.0, (i + 0.4 * k.roll(i, 3.0)) / 10.0)
		var d := Vector2.from_angle(a)
		var r := fly * lerpf(200.0, 420.0, k.roll(i, 8.0))
		k.wedge(Vector2(-60, 560) + d * r, Vector2(-60, 560) + d * (r + 50.0 + 90.0 * k.roll(i, 5.0)), 20.0 + 22.0 * k.roll(i, 9.0), Cutter.INK if i % 3 else Cutter.FOE)

# ------------------------------------------------------------------ how it goes
## The page is in two from the blow on; what shows between is his ink.
static func pieces(half: float) -> Array:
	var left := [Vector2(-half - 60, -60)]
	var right := [Vector2(half + 60, 780), Vector2(half + 60, -60)]
	for i in SPLIT.size():
		left.append(Vector2(SPLIT[i], lerpf(-60.0, 780.0, i / float(SPLIT.size() - 1))))
	left.append(Vector2(-half - 60, 780))
	for i in SPLIT.size():
		right.append(left[1 + i])
	return [left, right]


static func behind(t: float) -> int:
	return Cutter.FOE if t >= HIT + 0.083 and t < TEAR else -1


static func away(i: int, t: float, half: float) -> Transform2D:
	var side := -1.0 if i == 0 else 1.0
	if t < HIT + 0.083:
		return Transform2D.IDENTITY
	if t < TEAR:
		var gap: float = Cutter.pose(t, HIT + 0.083, [20.0, 8.0, 13.0, 11.0])
		return Transform2D(side * 0.010, Vector2(side * gap, 9.0 * side))
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(side * (0.010 + 0.34 * u * u), Vector2(side * (14.0 + half * 1.15 * u * u), 9.0 * side + 260.0 * u * u))
