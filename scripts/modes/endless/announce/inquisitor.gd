extends RefCounted
## The Inquisitor: a burning cross is dropped on the page and chained down at its four
## corners, and he stands up in front of it. The chains quarter the page.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 2.3
const SLAM := 0.58
const STAND := 1.5
const CROSS := Vector2(0, 236)
const TILT := 0.07
## When each chain goes taut, and the corner it comes from.
const CHAINS := [[0.92, -1.0, -1.0], [1.06, 1.0, -1.0], [1.22, 1.0, 1.0], [1.34, -1.0, 1.0]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_fall(k, k.pose(t, 0.0, [-560.0, -210.0, 0.0]))
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= SLAM:
		jolt = Vector2(0, k.pose(t, SLAM, [20.0, -12.0, 5.0, 0.0]))
	for c: Array in CHAINS:
		if t >= c[0] and t < c[0] + 0.17:
			jolt = Vector2(c[1], c[2]) * 12.0
		elif t >= c[0] + 0.17 and t < c[0] + 0.25:
			jolt = Vector2(c[1], c[2]) * -5.0
	var drop := 0.0
	if t < SLAM:
		drop = k.pose(t, 0.25, [-900.0, -700.0, -460.0, -190.0])
		for i in 34:
			var x := lerpf(-560.0, 560.0, (i + 0.8 * k.roll(i, f + 2.0)) / 34.0)
			var y := 620.0 * k.roll(i, f + 5.0)
			k.cut(Vector2(x, y - 240.0), Vector2(x - 8.0, y + 120.0), 4.0 + 8.0 * k.roll(i, 4.0))
	else:
		k.rays(CROSS, 150.0, k.pose(t, SLAM, [400.0, 760.0, 1250.0]), 58, 4.0 + b % 2 * 0.02, Cutter.WHITE, 0.0, TAU, 0.72)
	k.push(jolt)
	k.push(Vector2(0, drop), drop * 0.0004)
	_cross(k, t, f)
	k.pop()
	if t >= SLAM:
		_ground(k, t)
	if t < STAND:
		for i in 4:
			_chain_to(k, t, i, _anchor(i))
	else:
		for i in [0, 1]:
			_chain_to(k, t, i, _anchor(i))
		var up: float = k.pose(t, STAND, [420.0, 170.0, -26.0, 10.0, 0.0])
		k.push(Vector2(0, up))
		_him(k, t, b)
		k.pop()
		for i in [2, 3]:
			_chain_to(k, t, i, _fist(i) + Vector2(0, up))
			_grip(k, _fist(i) + Vector2(0, up), -1.0 if i == 3 else 1.0)
	k.pop()
	if t >= 1.62:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.62, [136.0, 104.0, 110.0]), 0.0)


## It comes down like a portcullis.
static func _fall(k: Cutter, down: float) -> void:
	var ring := [Vector2(k.half + 60, -900), Vector2(-k.half - 60, -900)]
	for i in 33:
		var x := lerpf(-k.half - 60, k.half + 60, i / 32.0)
		ring.append(Vector2(x, (790.0 if i % 2 else 716.0) + 60.0 * k.roll(i, 3.0)))
	k.push(Vector2(0, down))
	for i in 5:
		_chain(k, Vector2(lerpf(-k.half * 0.86, k.half * 0.86, i / 4.0), 500), Vector2(lerpf(-k.half * 0.9, k.half * 0.82, i / 4.0), 880.0 + 120.0 * k.roll(i, 2.0)), 1.1, i)
	k.mass(ring, Cutter.INK, 5.0, Cutter.FOE)
	var line := []
	for i in 9:
		line.append(Vector2(lerpf(-k.half, k.half, i / 8.0), 690))
	k.comb(line, 190.0, 13.0, 40, 5.0, Cutter.WHITE, 0.05)
	k.pop()


static func _chain(k: Cutter, a: Vector2, e: Vector2, size: float, seed_value: float) -> void:
	var d := e - a
	var n := maxi(1, floori(d.length() / (30.0 * size)))
	for i in n:
		var at := a.lerp(e, (i + 0.5) / n)
		k.push(at, d.angle() + 0.10 * (k.roll(i, seed_value) - 0.5), Vector2(size, size))
		if i % 2:
			k.band([Vector2(-22, 0), Vector2(-10, 0), Vector2(10, 0), Vector2(22, 0)], [6.0, 11.0, 11.0, 6.0], Cutter.WHITE, 4.0, Cutter.INK)
		else:
			k.mass([Vector2(-24, -5), Vector2(-14, -14), Vector2(13, -15), Vector2(25, -5), Vector2(24, 7), Vector2(12, 14), Vector2(-15, 15), Vector2(-25, 6)], Cutter.WHITE, 4.0, Cutter.INK)
			k.mass([Vector2(-14, -2), Vector2(-8, -6), Vector2(10, -7), Vector2(15, -1), Vector2(13, 4), Vector2(-9, 6)], Cutter.INK)
			k.cut(Vector2(-18, 10), Vector2(16, 9), 5.0, Cutter.INK)
		k.pop()


static func _anchor(i: int) -> Vector2:
	return [Vector2(-392, 206), Vector2(398, 262), Vector2(50, 560), Vector2(-46, 552)][i]


static func _fist(i: int) -> Vector2:
	return Vector2(236, 470) if i == 2 else Vector2(-242, 458)


static func _chain_to(k: Cutter, t: float, i: int, to: Vector2) -> void:
	var c: Array = CHAINS[i]
	if t < c[0] - 0.17:
		return
	var corner := Vector2(c[1] * (k.half + 40.0), 360.0 + c[2] * 400.0)
	var out: float = k.pose(t, c[0] - 0.17, [0.4, 0.8, 1.0])
	var end := corner.lerp(to, out)
	if out < 1.0:
		# Still flying: slack, its hook first.
		var mid := corner.lerp(end, 0.5) + (end - corner).orthogonal() * 0.12
		_chain(k, corner, mid, 1.25, i)
		_chain(k, mid, end, 1.25, i + 5.0)
	else:
		_chain(k, corner, end, 1.25, i)
	if t < STAND or i < 2:
		var d := (end - corner).normalized()
		k.push(end, d.angle())
		k.path("M-10 -8 L20 -10 Q56 -12 58 22 Q50 50 22 44 L26 30 Q42 32 42 16 Q36 4 14 8 L-10 8Z", Cutter.WHITE, 5.0, Cutter.INK)
		k.pop()
	if t >= c[0] and t < c[0] + 0.2:
		k.rays(end, 34.0, 130.0, 13, i + 2.0, Cutter.WHITE, 0.0, TAU, 1.0)


## Two beams in white fire.
static func _cross(k: Cutter, t: float, f: int) -> void:
	k.push(CROSS, TILT)
	var heat := f % 3
	# Behind it the flames, in his colour, higher where the beams meet.
	for i in 15:
		var x := lerpf(-408, 408, (i + 0.5 * k.roll(i, 9.0)) / 14.0)
		var tall := 96.0 + 120.0 * k.roll(i, 2.0 + heat)
		var lean := 40.0 * (k.roll(i, 7.0 + heat) - 0.5)
		k.push(Vector2(x, -36), lean * 0.004, Vector2(1.0 if i % 2 else -1.0, 1))
		k.path("M-34 20 Q-52 -%d -6 -%d Q-30 -%d %d -%d Q%d -%d 22 -%d Q20 -%d 40 -%d Q48 -%d 34 20Z" % [int(tall * 0.3), int(tall * 0.52), int(tall * 0.74), int(lean), int(tall), int(lean + 8), int(tall * 0.7), int(tall * 0.46), int(tall * 0.3), int(tall * 0.56), int(tall * 0.2)], Cutter.FOE, 5.0, Cutter.INK)
		k.path("M-14 20 Q-24 -%d 4 -%d Q2 -%d 18 -%d Q24 -%d 16 20Z" % [int(tall * 0.16), int(tall * 0.42), int(tall * 0.24), int(tall * 0.16), int(tall * 0.06)], Cutter.WHITE)
		k.pop()
	k.path("M-58 -330 L52 -322 L62 -60 L428 -70 L436 48 L60 56 L74 520 L-72 520 L-62 60 L-430 50 L-424 -64 L-60 -58Z", Cutter.WHITE, 9.0, Cutter.INK)
	k.path("M-424 -64 L-60 -58 L-58 -330 L-40 -328 L-44 -38 L-428 -44Z", Cutter.FOE)
	k.path("M428 -70 L62 -60 L61 -42 L429 -52Z", Cutter.FOE)
	# Split oak: the grain, long and black, and the iron.
	for c: Array in [[-400, 0, -120, 10, 9.0], [-360, 28, -200, 34, 6.0], [-300, -22, -90, -18, 5.0], [110, 4, 400, -8, 9.0], [150, 34, 330, 30, 6.0], [200, -30, 390, -38, 5.0], [-14, -310, -4, -110, 9.0], [26, -280, 30, -90, 6.0], [10, 90, 16, 480, 10.0], [-30, 110, -24, 400, 6.0], [44, 130, 50, 360, 5.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK, 8.0)
	for p: Array in [[-380, -4], [386, -14], [0, -296]]:
		k.round(Vector2(p[0], p[1]), 17.0, Cutter.INK, 0.0, Cutter.INK, p[0] + 3.0, 1.0, 9)
		k.cut(Vector2(p[0] - 8, p[1] - 5), Vector2(p[0] + 6, p[1] - 8), 5.0)
	for i in 9:
		var side := -1.0 if i % 2 else 1.0
		var x := side * (70.0 + 340.0 * k.roll(i, 5.0))
		var lick := 50.0 + 40.0 * k.roll(i, 3.0 + heat)
		k.path("M%d 60 Q%d %d %d %d Q%d %d %d 60Z" % [int(x - 14), int(x - 16), int(60 - lick * 0.5), int(x + 6), int(60 - lick), int(x + 4), int(60 - lick * 0.4), int(x + 14)], Cutter.INK)
	k.pop()


## Where it was driven in.
static func _ground(k: Cutter, t: float) -> void:
	var ring := [Vector2(-k.half - 60, 800)]
	for i in 31:
		var x := lerpf(-k.half - 60, k.half + 60, i / 30.0)
		ring.append(Vector2(x, 586.0 - 46.0 * exp(-x * x / 22000.0) + 16.0 * k.roll(i, 3.0)))
	ring.append(Vector2(k.half + 60, 800))
	k.mass(ring, Cutter.INK, 4.0)
	var far: float = k.pose(t, SLAM, [1.5, 1.15, 1.0])
	if t < STAND:
		for i in 18:
			var a := lerpf(-PI + 0.1, -0.1, (i + 0.6 * k.roll(i, 2.0)) / 18.0)
			var d := Vector2(cos(a) * 1.7, sin(a))
			k.wedge(Vector2(0, 580) + d * 60.0, Vector2(0, 580) + d * (120.0 + 150.0 * k.roll(i, 5.0)) * far, 15.0 + 12.0 * k.roll(i, 7.0))


## A hood as tall as a steeple, and two slits in it.
static func _him(k: Cutter, t: float, b: int) -> void:
	# Robe and shoulders: one black block against the burning wood.
	k.path("M-40 250 Q-150 360 -236 404 Q-330 450 -356 560 L-400 800 L396 800 L350 568 Q320 452 238 412 Q150 366 74 250Z", Cutter.INK, 5.0, Cutter.INK)
	for c: Array in [[-250, 430, -330, 580, 18.0], [-200, 430, -250, 590, 10.0], [-130, 440, -150, 580, 8.0], [250, 440, 324, 590, 14.0], [196, 440, 226, 570, 8.0], [130, 450, 140, 560, 9.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, 12.0)
	# The hood itself: a steeple bent at the tip like a thorn, its hem torn.
	k.path("M-150 440 Q-128 380 -122 300 Q-70 120 18 -24 Q44 -60 104 -62 Q66 -20 72 60 Q88 190 136 300 Q146 380 176 436 L140 428 L128 470 L96 446 L70 500 L36 462 L8 520 L-20 466 L-52 496 L-78 448 L-112 472 L-120 432Z", Cutter.INK, 5.0, Cutter.INK)
	for c: Array in [[-128, 420, -56, 130, 26.0], [-54, 110, 34, -26, 14.0], [-90, 430, -56, 250, 9.0], [-40, 190, 10, 60, 7.0], [146, 410, 108, 270, 16.0], [92, 240, 64, 90, 10.0], [104, 430, 96, 340, 6.0], [40, 130, 46, 40, 6.0], [-52, 490, -66, 400, 8.0], [8, 512, 0, 420, 8.0], [70, 494, 64, 420, 7.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, 10.0)
	# Four chain teeth meet at the throat as the hood rises.
	for side: float in [-1, 1]:
		k.push(Vector2(0, 476), 0, Vector2(side, 1))
		for link in 5:
			var point := Vector2(28 + link*35, -6 - link*14)
			k.push(point, -0.4)
			k.path("M-22 -8L10 -12 21 -3 18 9 -14 12 -23 4Z", Cutter.INK, 3)
			k.cut(Vector2(-12,1), Vector2(16,-2), 5, Cutter.FOE if t > 2.0 + 0.08*link else Cutter.WHITE)
			k.pop()
		k.pop()
	k.path("M-9 440L9 440 8 458 28 458 24 472 7 471 2 512 -9 490 -10 471 -28 471 -28 459 -11 459Z", Cutter.FOE, 4)
	# The slits. What is behind them does not blink.
	var wide: float = 1.0 if t >= STAND + 0.5 else 0.35
	if t >= STAND + 0.25:
		k.push(Vector2(0, 318), 0.0, Vector2(1, wide))
		k.path("M-90 -30 Q-44 -20 -14 14 Q-52 24 -76 6Z M30 14 Q60 -18 106 -32 Q104 0 80 18 Q52 24 30 14Z", Cutter.WHITE)
		k.path("M-70 -18 Q-40 -10 -22 12 Q-44 17 -58 6Z M40 12 Q58 -8 86 -20 Q80 4 66 13 Q52 17 40 12Z", Cutter.FOE)
		k.pop()
	for c: Array in [[-6, 350, 2, 440, 7.0], [10, 344, 14, 410, 5.0], [-30, 360, -24, 430, 5.0], [36, 362, 34, 430, 5.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])


## A gauntlet shut on the chain.
static func _grip(k: Cutter, at: Vector2, side: float) -> void:
	k.push(at, 0.12 * side, Vector2(side, 1))
	k.path("M-96 170 Q-70 60 -34 20 L30 40 Q20 110 6 180Z", Cutter.INK, 4.0)
	for c: Array in [[-70, 150, -36, 40, 10.0], [-40, 160, -14, 60, 7.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	k.path("M-48 24 L-38 -36 L-8 -54 L34 -44 L52 -6 L42 36 L-4 48Z", Cutter.INK, 5.0)
	for i in 4:
		k.path("M%d %d l20 -9 10 8 -4 24 -18 6 -10 -10Z" % [-38 + i * 21, -20 + i * 4], Cutter.WHITE, 4.0, Cutter.INK)
		k.cut(Vector2(-30 + i * 21, -8 + i * 4), Vector2(-20 + i * 21, 6 + i * 4), 4.0, Cutter.INK)
	k.pop()


# ------------------------------------------------------------------ how it goes
static func _rip(a: Vector2, e: Vector2, seed_value: float, n: int) -> Array:
	var out := []
	var side := (e - a).orthogonal().normalized()
	for i in n + 1:
		var bend := 0.0 if i == 0 or i == n else 26.0 * (Cutter.roll(i, seed_value) - 0.5)
		out.append(a.lerp(e, float(i) / n) + side * bend)
	return out


static func pieces(half: float) -> Array:
	var c := Vector2(6, 250)
	var up := _rip(c, Vector2(-12, -70), 2.0, 7)
	var right := _rip(c, Vector2(half + 70, 300), 3.0, 14)
	var down := _rip(c, Vector2(40, 790), 4.0, 11)
	var left := _rip(c, Vector2(-half - 70, 205), 5.0, 14)
	var out := []
	for q: Array in [[left, up, Vector2(-half - 70, -70)], [up, right, Vector2(half + 70, -70)], [right, down, Vector2(half + 70, 790)], [down, left, Vector2(-half - 70, 790)]]:
		var ring: Array = q[0].duplicate()
		ring.append(q[2])
		var back: Array = q[1].duplicate()
		back.reverse()
		back.pop_back()
		ring.append_array(back)
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	# A short hard pull, held, and then the rest.
	var go: float = [0.05, 0.06, 0.34, 0.75, 1.1][clampi(floori(u * 4.0 + 0.01), 0, 4)]
	var d: Vector2 = [Vector2(-1, -0.62), Vector2(1, -0.62), Vector2(1, 0.62), Vector2(-1, 0.62)][i]
	return Transform2D([-0.10, 0.12, -0.08, 0.1][i] * go, d * (half + 240.0) * go)
