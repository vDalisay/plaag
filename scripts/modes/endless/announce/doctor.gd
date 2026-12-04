extends RefCounted
## The Plague Doctor: his cape shuts over the street from both sides, the light in
## it dwindles to the two glasses of his mask, and they go out. The cape opens again.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const LIGHT := Vector2(0, 250)


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	# How far each half of the cape has still to come, of half the page.
	var apart: float = k.pose(t, 0.0, [0.86, 0.66, 0.50, 0.46, 0.40, 0.27, 0.22, 0.20, 0.12, 0.04, 0.0])
	if t >= 0.2:
		_light(k, t, b)
	var lean: float = k.pose(t, 2.0, [0.0, -0.05, 0.08, 0.24, 0.31, 0.29, 0.30, 0.29, 0.30, 0.29])
	if t < 1.0:
		_wing(k, -1.0, apart, t, b)
		_wing(k, 1.0, apart, t, b)
		if t >= 0.75:
			_head(k, Vector2(0, 250), 0.9, t, b)
	else:
		_shut(k, t, b)
		_head(k, Vector2(0, 258 + lean * 70.0), 1.28 * (1.0 + lean), t, b)
	if t >= 1.5:
		k.name_at(Vector2(0, 656), k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


## What there was of the day.
static func _light(k: Cutter, t: float, b: int) -> void:
	k.sheet(Cutter.WHITE)
	k.rays(LIGHT, 96.0, 1200.0, 52, 4.0 + b % 2 * 0.02, Cutter.INK, 0.0, TAU, 0.9)
	k.round(LIGHT, 92.0, Cutter.WHITE, 12.0, Cutter.INK, 3.0)
	for i in 9:
		var a := TAU * (i + 0.3 * k.roll(i, 6.0)) / 9.0
		k.cut(LIGHT + Vector2.from_angle(a) * 40.0, LIGHT + Vector2.from_angle(a) * 84.0, 6.0, Cutter.INK)


## One half of the cape: a sail of feathers whose ends reach in, five long, the hand
## on the uppermost.
static func _wing(k: Cutter, side: float, apart: float, t: float, b: int) -> void:
	k.push(Vector2.ZERO, 0.0, Vector2(side, 1))
	var x := apart * k.half
	var ring := [Vector2(k.half + 60, -60), Vector2(x + 190, -60), Vector2(x + 120, 40)]
	var tips := []
	var reach := [0.0, -26.0, 34.0, -8.0, 60.0, 22.0, 96.0]
	for i in 7:
		var y := 92.0 + i * 100.0
		var tip := Vector2(x + reach[i] * (0.4 + apart), y + 14.0 * k.roll(i, side + 3.0))
		tips.append(tip)
		ring.append(tip)
		ring.append(Vector2(x + 96.0 + 40.0 * k.roll(i, side + 5.0), y + 46.0))
	ring.append(Vector2(x + 200, 790))
	ring.append(Vector2(k.half + 60, 790))
	k.mass(ring, Cutter.INK)
	# Each feather has a lit spine running back to the shoulder out of the page.
	for i in 7:
		var root := Vector2(k.half + 220, lerpf(-160.0, 560.0, i / 6.0))
		var line := k.through([tips[i] + Vector2(14, 0), tips[i].lerp(root, 0.45) + Vector2(0, -18 - 5 * i), root], 8)
		k.band(line, [0.0, 10.0, 6.0, 0.0], Cutter.WHITE)
		k.comb(line, 72.0, 11.0, 16, 2.0 + i + side, Cutter.WHITE, -1.5, 0.04, 0.6)
		k.comb(line, -44.0, 7.0, 8, 9.0 + i + side, Cutter.GREY, -1.9, 0.05, 0.4)
	k.pop()


## Shut: the feathers have crossed, and they thin out as the light in it goes.
static func _shut(k: Cutter, t: float, b: int) -> void:
	k.sheet(Cutter.INK)
	# What is left of the day, behind him, less at every drawing.
	if t < 2.5:
		var far: float = k.pose(t, 1.0, [720.0, 700.0, 690.0, 660.0, 640.0, 620.0, 600.0, 580.0, 560.0, 530.0, 500.0, 470.0, 430.0, 390.0, 350.0, 310.0, 280.0, 260.0])
		k.rays(Vector2(0, 232), 150.0, far, 34, 4.0 + b % 2 * 0.02, Cutter.WHITE, -2.9, -0.24, 1.25)
	var left: float = k.pose(t, 1.0, [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 0.8, 0.6, 0.4])
	for s: float in [-1.0, 1.0]:
		for i in 8:
			var root := Vector2(s * (k.half + 240.0), lerpf(-330.0, 600.0, i / 7.0))
			var tip := Vector2(s * (96.0 + 50.0 * k.roll(i, 4.0 + s)), 250.0 + i * 62.0)
			var line := k.through([tip, tip.lerp(root, 0.42) + Vector2(0, -14 - 6 * i), root], 8)
			if k.roll(i, 8.0 + s) > left:
				continue
			k.band(line, [0.0, 74.0, 96.0, 90.0], Cutter.INK)
			k.band(line, [0.0, 13.0 * left, 8.0 * left, 0.0], Cutter.WHITE)
			k.comb(line, 64.0 * s, 10.0, floori(15 * left), 2.0 + i + s, Cutter.WHITE, -1.5, 0.05, 0.62)
			k.comb(line, -40.0 * s, 7.0, floori(8 * left), 9.0 + i + s, Cutter.GREY, -1.9, 0.05, 0.4)


## The hat, the two glasses in its shadow, and a beak that hangs like a knife.
static func _head(k: Cutter, at: Vector2, size: float, t: float, b: int) -> void:
	var dim: int = k.pose(t, 2.5, [2, 1, 0]) if t >= 2.5 else 3
	var nod := 0.07 if t < 2.0 else 0.11
	k.push(at, nod, Vector2(size, size))
	# Collar, standing: black, and the light on its two edges.
	k.path("M-150 180 L-220 20 L-128 70 L-84 60 L-50 150 L-20 230 L24 226 L52 150 L88 62 L140 74 L214 4 L168 172 L96 320 L-84 320Z", Cutter.INK)
	k.cut(Vector2(-218, 22), Vector2(-40, 250), 15.0, Cutter.WHITE, 16.0)
	k.cut(Vector2(212, 8), Vector2(60, 250), 12.0, Cutter.WHITE, -18.0)
	k.comb(k.through([Vector2(-206, 40), Vector2(-150, 150), Vector2(-60, 240)]), -60.0, 9.0, 7, 4.0, Cutter.WHITE, 0.7)
	k.comb(k.through([Vector2(60, 240), Vector2(150, 140), Vector2(206, 24)]), -54.0, 9.0, 7, 6.0, Cutter.WHITE, -0.7)
	# The mask: leather over bone, a cheek lit each side.
	k.path("M-104 -60 Q-120 16 -86 66 Q-64 90 -50 118 L30 122 Q46 100 70 74 Q116 24 100 -58Z", Cutter.INK)
	k.path("M-100 4 Q-96 48 -70 74 Q-54 92 -46 116 L-34 96 Q-52 70 -74 52 Q-92 34 -100 4Z M98 8 Q92 44 66 70 Q50 88 40 112 L26 98 Q44 72 66 52 Q86 36 98 8Z M-18 -30 Q0 -40 20 -28 L12 12 L-10 14Z", Cutter.WHITE)
	k.cut(Vector2(-86, 40), Vector2(-52, 84), 5.0, Cutter.INK)
	k.cut(Vector2(82, 44), Vector2(50, 84), 5.0, Cutter.INK)
	k.cut(Vector2(-4, -30), Vector2(0, 10), 5.0, Cutter.INK)
	# The beak.
	k.path("M-46 70 Q-30 24 2 12 Q36 22 50 70 Q52 130 34 190 Q10 270 -52 340 Q-40 270 -44 200 Q-52 130 -46 70Z", Cutter.FOE, 4.0)
	k.path("M8 22 Q36 30 50 70 Q52 130 34 190 Q10 270 -52 340 Q-16 262 2 190 Q16 110 8 22Z", Cutter.INK)
	k.cut(Vector2(46, 84), Vector2(-20, 290), 9.0, Cutter.FOE, 24.0)
	k.cut(Vector2(-30, 74), Vector2(-44, 250), 8.0, Cutter.WHITE, 10.0)
	k.path("M-32 108 Q-22 96 -10 104 Q-14 118 -28 120Z", Cutter.INK)
	for i in 7:
		var y := 136.0 + i * 24.0
		k.cut(Vector2(-42 - i * 0.6, y), Vector2(-16 - i * 4, y - 5 + 4.0 * k.roll(i, 2.0)), 5.0, Cutter.INK)
	# Two glasses in iron rings.
	for s: float in [-1.0, 1.0]:
		var e := Vector2(s * 56, 0)
		k.round(e, 47.0, Cutter.INK, 3.0, Cutter.WHITE, 2.0 + s)
		for i in 6:
			k.round(e + Vector2.from_angle(0.4 + i * 1.05) * 40.0, 3.6, Cutter.WHITE, 0.0, Cutter.INK, 2.0, 1.0, 7)
		if dim == 3:
			k.round(e, 33.0, Cutter.WHITE, 0.0, Cutter.INK, 5.0 + s)
			# The brim stands in them, and a window.
			k.path("M%d -40 L%d -40 L%d 2 Q%d -14 %d -4Z" % [int(e.x - 40), int(e.x + 40), int(e.x + 36), int(e.x), int(e.x - 36)], Cutter.INK)
			k.band([e + Vector2(-30, 14), e + Vector2(30, 6)], [4.0, 5.0], Cutter.INK)
			k.band([e + Vector2(4 * s, -8), e + Vector2(-3 * s, 34)], [4.0, 5.0], Cutter.INK)
		elif dim == 2:
			k.path("M%d 2 L%d -2 L%d 22 L%d 26Z" % [int(e.x - 22), int(e.x + 20), int(e.x + 14), int(e.x - 16)], Cutter.WHITE)
			k.band([e + Vector2(-1, -4), e + Vector2(-2, 28)], [4.0, 5.0], Cutter.INK)
		elif dim == 1:
			k.cut(e + Vector2(-16, 12), e + Vector2(14, 8), 9.0, Cutter.FOE)
	# The hat: a brim wider than his shoulders, low over the glasses.
	k.path("M-236 -50 Q-160 -116 -100 -118 L-116 -214 Q-60 -240 4 -238 Q70 -238 112 -220 L102 -116 Q176 -108 244 -34 Q160 -44 100 -30 Q50 -14 0 -20 Q-50 -16 -98 -30 Q-166 -36 -236 -50Z", Cutter.INK, 2.4)
	k.path("M-104 -134 Q0 -160 106 -132 L103 -112 Q0 -140 -101 -114Z", Cutter.WHITE)
	k.path("M60 -144 L86 -138 L84 -114 L56 -120Z", Cutter.FOE)
	k.comb(k.through([Vector2(-114, -212), Vector2(-60, -236), Vector2(4, -236), Vector2(70, -234), Vector2(110, -218)]), -64.0, 10.0, 9, 3.0, Cutter.WHITE, 0.15)
	k.cut(Vector2(-226, -52), Vector2(-84, -70), 17.0, Cutter.WHITE, -16.0)
	k.cut(Vector2(232, -38), Vector2(96, -74), 12.0, Cutter.WHITE, 15.0)
	for c: Array in [[-168, -60, -120, -92, 6.0], [-124, -44, -80, -60, 5.0], [150, -56, 120, -90, 5.0], [-40, -30, -60, -84, 6.0], [20, -32, 26, -96, 7.0], [60, -30, 84, -84, 5.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	k.pop()
	# One drop off the beak.
	if t >= 2.25:
		var drop: float = k.pose(t, 2.25, [0.0, 26.0, 80.0, 190.0, 330.0, 900.0])
		var d := at + Vector2(-52, 340).rotated(nod) * size + Vector2(0, drop)
		k.path("M%d %d Q%d %d %d %d Q%d %d %d %dZ" % [d.x, d.y - 34, d.x + 24, d.y + 16, d.x, d.y + 24, d.x - 24, d.y + 16, d.x, d.y - 34], Cutter.FOE, 4.0)


# ------------------------------------------------------------------ how it goes
## The cape opens: two halves with the feathers' edge between them.
static func pieces(half: float) -> Array:
	var left := [Vector2(-half - 60, -60), Vector2(-20, -60)]
	var right := [Vector2(half + 60, 780), Vector2(half + 60, -60), Vector2(-20, -60)]
	var seam := []
	for i in 8:
		seam.append(Vector2(-70 + 10.0 * Cutter.roll(i, 2.0), 20 + i * 100))
		seam.append(Vector2(64 - 20.0 * Cutter.roll(i, 5.0), 66 + i * 100))
	left.append_array(seam)
	left.append(Vector2(-half - 60, 780))
	right.append_array(seam)
	return [left, right]


static func behind(_t: float) -> int:
	return -1


static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var side := -1.0 if i == 0 else 1.0
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(side * -0.10 * u, Vector2(side * half * 1.2 * u * u, -120.0 * u))
