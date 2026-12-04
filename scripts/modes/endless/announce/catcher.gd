extends RefCounted
## The Rat-catcher: seen from inside his trap. The lanterns go out one after the
## other, the last is in his hand, and the trap shuts. It is torn open again.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 2.0
const SNAP := 2.42
const OUT := [0.50, 0.86, 9.0, 1.02, 0.68]
const TEETH := 15


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	# The trap has been sprung over the street, and lies open for the next one.
	var open: float = k.pose(t, 0.0, [0.62, 0.0, 0.0, 0.42, 1.1, 1.0])
	if t >= SNAP - 0.17:
		open = k.pose(t, SNAP - 0.17, [1.06, 1.12, 0.0, 0.05, 0.0])
	if t >= 0.2:
		k.sheet(Cutter.INK)
		if t < 1.3:
			_lanterns(k, t, f)
		elif t < SNAP:
			_him(k, t, b)
	var jolt := 0.0
	if t >= SNAP:
		jolt = k.pose(t, SNAP, [16.0, -10.0, 6.0, -2.0, 0.0])
	k.push(Vector2(0, jolt))
	_jaw(k, open, true, b)
	_jaw(k, open, false, b)
	k.pop()
	if t >= SNAP:
		# The blow runs out through both bars.
		var far: float = k.pose(t, SNAP, [1.5, 1.0, 0.82, 0.8])
		for i in 34:
			var x := lerpf(-k.half * 0.96, k.half * 0.96, (i + 0.2 + 0.6 * k.roll(i, 4.0)) / 34.0)
			var up := -1.0 if i % 2 else 1.0
			var root := Vector2(x, 360.0 + up * 92.0)
			var long := (90.0 + 250.0 * pow(k.roll(i, 7.0), 1.4)) * far
			k.wedge(root, root + Vector2(x * 0.0011 * long, up * long), 9.0 + 24.0 * k.roll(i, 2.0))
	if t >= 1.5:
		k.name_at(Vector2(0, 648 + jolt), k.pose(t, 1.5, [136.0, 104.0, 110.0]), 0.0)


static func _tip(k_half: float, i: int, upper: bool) -> Array:
	var n := TEETH + (1 if upper else 0)
	var x := lerpf(-k_half - 30.0, k_half + 30.0, (i + (0.5 if not upper else 0.0)) / float(n - (1 if upper else 0)))
	var long: float = 92.0 + 58.0 * Cutter.roll(i, 3.0 if upper else 6.0)
	return [x + 16.0 * (Cutter.roll(i, 9.0) - 0.5), long]


## One iron jaw, `open` 1 at the page's edge, 0 meeting the other in the middle.
static func _jaw(k: Cutter, open: float, upper: bool, b: int) -> void:
	var gum := lerpf(432.0, 590.0, open)
	if upper:
		gum = lerpf(296.0, 8.0, open)
	var dir := 1.0 if upper else -1.0
	var gap := (k.half * 2.0 + 60.0) / TEETH
	var ring := [Vector2(-k.half - 80, 360 - 560 * dir), Vector2(-k.half - 80, gum)]
	var teeth := []
	for i in TEETH + (1 if upper else 0):
		var tip := _tip(k.half, i, upper)
		ring.append(Vector2(tip[0] - gap * 0.40, gum + 9.0 * k.roll(i, 2.0)))
		ring.append(Vector2(tip[0] + gap * 0.40, gum - 9.0 * k.roll(i, 4.0)))
		teeth.append(tip)
	ring.append(Vector2(k.half + 80, gum))
	ring.append(Vector2(k.half + 80, 360 - 560 * dir))
	for i in teeth.size():
		var x: float = teeth[i][0]
		var e := Vector2(x + 12.0 * (k.roll(i, 8.0) - 0.5), gum + dir * teeth[i][1])
		k.mass([Vector2(x - gap * 0.34, gum - dir * 14), e + Vector2(-4, -8 * dir), e, Vector2(x + gap * 0.34, gum - dir * 14)], Cutter.WHITE, 4.0, Cutter.INK)
		# The ground edge of every tooth is his colour.
		k.mass([Vector2(x + gap * 0.04, gum - dir * 14), e + Vector2(-2, -30 * dir), e, Vector2(x + gap * 0.34, gum - dir * 14)], Cutter.INK)
		if i % 2:
			k.mass([Vector2(x + gap * 0.22, gum - dir * 14), e + Vector2(-1, -20 * dir), e, Vector2(x + gap * 0.34, gum - dir * 14)], Cutter.FOE)
		k.cut(Vector2(x - gap * 0.20, gum + dir * 6), Vector2(x - gap * 0.04, gum + dir * teeth[i][1] * 0.6), 4.0, Cutter.INK)
	k.mass(ring, Cutter.INK, 4.0)
	# Beaten iron: rivets and the light on the bar's edge.
	for i in 11:
		var x := lerpf(-k.half, k.half, (i + 0.5) / 11.0)
		k.round(Vector2(x + 8.0 * k.roll(i, 5.0), gum - dir * 34), 8.0, Cutter.INK, 3.0, Cutter.WHITE, i + 2.0, 1.0, 9)
	var edge := []
	for i in 21:
		edge.append(Vector2(lerpf(-k.half - 20, k.half + 20, i / 20.0), gum - dir * 62))
	k.comb(edge, -70.0 * dir, 9.0, 34, 5.0 if upper else 7.0, Cutter.WHITE, 0.7)


static func _lantern(k: Cutter, at: Vector2, size: float, lit: bool, f: int, swing: float) -> void:
	k.push(at, swing, Vector2(size, size))
	k.band([Vector2(0, -420), Vector2(2, -200), Vector2(0, -96)], [6.0, 5.0, 6.0], Cutter.WHITE if lit else Cutter.GREY)
	if lit:
		k.rays(Vector2(0, 6), 92.0, 205.0, 30, 5.0 + f % 4 * 0.02, Cutter.WHITE, 0.0, TAU, 0.9)
	k.path("M-52 -52 L-30 -86 L-10 -92 L-12 -104 Q0 -114 12 -104 L10 -92 L32 -84 L54 -50Z", Cutter.INK, 4.0)
	k.path("M-46 -50 L46 -48 L56 64 L-54 66Z", Cutter.WHITE if lit else Cutter.INK, 4.0, Cutter.WHITE if not lit else Cutter.INK)
	k.path("M-62 62 L64 60 L54 84 L-50 86Z", Cutter.INK, 4.0)
	if lit:
		var lick: Array = [[0, -30], [-8, -26], [7, -34], [-3, -22]][f % 4]
		k.path("M-22 58 Q-30 24 -8 2 Q%d -8 %d %d Q10 -4 16 12 Q30 34 20 58Z" % [lick[0] - 4, lick[0], lick[1]], Cutter.FOE, 4.0, Cutter.INK)
		k.path("M-8 58 Q-14 36 0 18 Q14 36 8 58Z", Cutter.WHITE)
	for x: float in [-28.0, 26.0]:
		k.band([Vector2(x * 0.86, -50), Vector2(x * 1.1, 64)], [7.0, 8.0], Cutter.INK if lit else Cutter.GREY)
	k.cut(Vector2(-26, -58), Vector2(-14, -84), 6.0)
	k.cut(Vector2(-44, 72), Vector2(20, 70), 6.0)
	k.pop()


## A rat on its haunches, black in the light, nose up to it.
static func _sitting(k: Cutter, at: Vector2, size: float, side: float, gone: bool) -> void:
	k.push(at, 0.0, Vector2(size * side, size))
	if gone:
		k.path("M8 -70 L22 -74 L18 -64Z M30 -66 L42 -72 L38 -61Z", Cutter.FOE)
		k.pop()
		return
	k.band(k.through([Vector2(-30, -6), Vector2(-70, -2), Vector2(-96, -16), Vector2(-128, -8)]), [11.0, 8.0, 5.0, 0.0], Cutter.INK, 2.4)
	k.path("M-34 2 Q-52 -24 -34 -56 Q-18 -84 4 -92 L0 -108 Q10 -118 20 -104 L34 -100 Q52 -92 62 -84 Q60 -74 42 -72 Q30 -68 28 -52 L40 -50 L46 -42 L38 -38 L24 -38 Q26 -18 18 -6 L34 -4 L34 4Z", Cutter.INK, 2.6)
	for c: Array in [[-30, -20, -14, -60, 6.0], [-18, -14, -4, -44, 4.0], [-8, -70, 8, -88, 5.0], [22, -92, 44, -88, 4.0], [4, -12, 14, -30, 4.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	k.round(Vector2(30, -88), 4.6, Cutter.WHITE, 0.0, Cutter.INK, 1.0, 1.0, 7)
	k.pop()


static func _lanterns(k: Cutter, t: float, f: int) -> void:
	for i in 5:
		var x := lerpf(-k.half * 0.80, k.half * 0.80, i / 4.0)
		var lit: bool = t < OUT[i]
		var swing := 0.10 * sin(i * 2.1 + floorf(t * 6.0) * 0.9)
		_lantern(k, Vector2(x + [0.0, 24.0, 0.0, -20.0, 0.0][i], [250.0, 220.0, 262.0, 214.0, 244.0][i]), [0.92, 0.80, 1.06, 0.84, 0.9][i], lit, f + i, swing)
		_sitting(k, Vector2(x + [40.0, -30.0, -60.0, 44.0, -40.0][i], 512), [1.0, 0.8, 1.15, 0.86, 1.0][i], [-1.0, 1.0, 1.0, -1.0, 1.0][i], not lit)
		if not lit:
			# What is left of the flame.
			var up: float = (t - OUT[i]) * 90.0
			var line := k.through([Vector2(x, 170 - up * 0.3), Vector2(x + 18, 130 - up), Vector2(x - 12, 90 - up), Vector2(x + 16, 46 - up * 1.4)])
			if t - OUT[i] < 0.42:
				k.band(line, [0.0, 12.0, 8.0, 0.0], Cutter.WHITE)


## He leans in over the edge of it with the last light.
static func _him(k: Cutter, t: float, b: int) -> void:
	var near: float = k.pose(t, 1.3, [0.86, 1.06, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.02, 1.04, 1.07])
	k.rays(Vector2(-306, 250), 120.0, 1250.0, 62, 6.0 + b % 2 * 0.02, Cutter.WHITE, 0.0, TAU, 0.95)
	k.push(Vector2(90, 392), 0.0, Vector2(near, near))
	k.push(Vector2(-90, -360))
	# The cage on his back, and what is in it.
	k.path("M140 -10 L430 24 L470 420 L180 440Z", Cutter.INK)
	k.path("M166 20 L408 48 L440 390 L204 410Z", Cutter.INK)
	for i in 6:
		k.band([Vector2(190 + i * 40, 18 + i * 5), Vector2(222 + i * 42, 412 - i * 4)], [9.0, 7.0, 10.0], Cutter.FOE, 3.0, Cutter.INK)
	for e: Array in [[262, 120], [352, 96], [306, 214], [394, 190], [380, 300]]:
		k.path("M%d %d l14 -5 -4 11Z M%d %d l14 -7 -3 12Z" % [e[0] - 18, e[1], e[0] + 8, e[1] - 1], Cutter.WHITE)
	# Shoulders, coat, strap.
	k.path("M-270 800 L-236 600 Q-210 480 -110 430 L230 420 Q350 460 390 600 L430 800Z", Cutter.INK)
	k.comb(k.through([Vector2(-256, 720), Vector2(-236, 600), Vector2(-190, 486), Vector2(-110, 432)]), -130.0, 17.0, 11, 3.0, Cutter.WHITE, 0.5)
	k.path("M-130 440 L-84 428 L190 800 L130 800Z", Cutter.WHITE)
	for i in 6:
		k.cut(Vector2(-92 + i * 42, 474 + i * 56), Vector2(-64 + i * 42, 452 + i * 56), 8.0, Cutter.INK)
	k.comb(k.through([Vector2(230, 424), Vector2(330, 470), Vector2(380, 600)]), -80.0, 12.0, 8, 5.0, Cutter.WHITE, -0.4)
	# Head: a black hole under the brim; the light has found a cheek, a hooked nose,
	# one eye and what is left of his teeth.
	k.path("M-92 210 Q-106 330 -60 420 Q20 500 120 426 Q178 340 170 200Z", Cutter.INK)
	k.path("M-88 246 Q-60 250 -44 280 Q-62 300 -56 336 Q-50 378 -22 410 Q-92 372 -88 246Z", Cutter.WHITE)
	for c: Array in [[-84, 268, -56, 286, 4.0], [-82, 300, -58, 312, 4.0], [-74, 340, -50, 346, 4.0], [-60, 372, -40, 376, 4.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK)
	k.path("M8 236 L28 240 L20 290 Q-4 318 -30 338 Q-28 324 -8 300 Q4 270 8 236Z", Cutter.WHITE)
	k.cut(Vector2(-52, 256), Vector2(6, 274), 15.0, Cutter.FOE, -9.0)
	k.cut(Vector2(-26, 258), Vector2(-20, 276), 6.0, Cutter.INK)
	k.cut(Vector2(112, 264), Vector2(52, 276), 8.0, Cutter.FOE, 6.0)
	for i in 17:
		var u := i / 16.0
		k.cut(Vector2(lerpf(-34, 112, u), 412 + 26 * sin(u * PI) + 8.0 * k.roll(i, 3.0)), Vector2(lerpf(-40, 104, u), 440 + 30 * sin(u * PI) + 12.0 * k.roll(i, 5.0)), 4.6)
	for c: Array in [[60, 300, 34, 350, 4.0], [84, 296, 56, 348, 5.0], [120, 300, 96, 380, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# The hat, and the tails he has taken, hung round it.
	k.path("M-290 190 Q-190 110 -110 112 L-92 -20 Q-20 -62 60 -60 Q140 -56 176 -14 L190 112 Q280 120 372 200 Q260 262 150 244 Q40 214 -80 246 Q-200 254 -290 190Z", Cutter.INK, 4.0)
	k.comb(k.through([Vector2(-272, 190), Vector2(-190, 130), Vector2(-110, 118)]), -40.0, 10.0, 8, 4.0, Cutter.WHITE, 1.0)
	k.cut(Vector2(-278, 196), Vector2(-80, 226), 14.0, Cutter.WHITE, -18.0)
	k.cut(Vector2(-84, -10), Vector2(-96, 106), 12.0, Cutter.WHITE, 4.0)
	for c: Array in [[-60, 0, -70, 90, 6.0], [40, -50, 20, 40, 7.0], [120, -40, 110, 60, 8.0], [250, 160, 330, 196, 8.0], [160, 140, 270, 220, 7.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	for d: Array in [[-104, 96, -196, 150, -224, 262, -206, 356, 26.0], [-60, 92, -124, 200, -150, 286, -186, 330, 20.0], [150, 92, 230, 150, 262, 270, 236, 372, 24.0], [186, 96, 310, 140, 356, 240, 352, 330, 28.0], [110, 88, 170, 170, 184, 226, 214, 262, 18.0]]:
		var tail := k.through([Vector2(d[0], d[1]), Vector2(d[2], d[3]), Vector2(d[4], d[5]), Vector2(d[6], d[7])])
		k.band(tail, [d[8], d[8] * 0.8, d[8] * 0.45, 0.0], Cutter.WHITE, 4.0, Cutter.INK)
		for i in 9:
			var at := k.along(tail, 0.08 + i * 0.085)
			var across: Vector2 = k.way(tail, 0.08 + i * 0.085).orthogonal() * d[8] * (0.5 - 0.036 * i)
			k.cut(at - across, at + across, 3.4, Cutter.INK)
	k.path("M-104 70 Q40 36 188 72 L190 112 Q40 76 -106 110Z", Cutter.WHITE, 4.0, Cutter.INK)
	for i in 7:
		k.cut(Vector2(-84 + i * 40, 98 - 12 * sin(i * 0.5)), Vector2(-66 + i * 40, 68 - 12 * sin(i * 0.5)), 6.0, Cutter.INK)
	k.pop()
	k.pop()
	# His fist, out of the sleeve, and the lantern in it.
	k.band(k.through([Vector2(-190, 640), Vector2(-360, 470), Vector2(-320, 250), Vector2(-306, 152)]), [180.0, 130.0, 96.0, 70.0], Cutter.INK)
	k.comb(k.through([Vector2(-300, 560), Vector2(-408, 450), Vector2(-368, 260)]), -70.0, 12.0, 9, 7.0, Cutter.WHITE, 0.6)
	_lantern(k, Vector2(-306, 262), 1.25, true, floori(t * 12.0), 0.06 * sin(floorf(t * 6.0)))
	for i in 4:
		k.path("M%d 104 Q%d 92 %d 104 L%d 146 Q%d 158 %d 146Z" % [-352 + i * 24, -340 + i * 24, -330 + i * 24, -328 + i * 24, -340 + i * 24, -350 + i * 24], Cutter.INK, 3.0)
		k.cut(Vector2(-346 + i * 24, 108), Vector2(-344 + i * 24, 140), 7.0)


# ------------------------------------------------------------------ how it goes
static func _seam(half: float) -> Array:
	var out := []
	for i in TEETH * 2 + 1:
		out.append(Vector2(lerpf(-half - 60, half + 60, i / float(TEETH * 2)), 364 + (38 if i % 2 else -34) + 22.0 * (Cutter.roll(i, 5.0) - 0.5)))
	return out


static func pieces(half: float) -> Array:
	var up := [Vector2(half + 60, -60), Vector2(-half - 60, -60)]
	var down := [Vector2(half + 60, 780), Vector2(-half - 60, 780)]
	up.append_array(_seam(half))
	down.append_array(_seam(half))
	return [up, down]


static func behind(_t: float) -> int:
	return -1


static func away(i: int, t: float, _half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var side := -1.0 if i == 0 else 1.0
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(side * 0.06 * u, Vector2(0, side * 470.0 * u * u))
