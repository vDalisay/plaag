extends RefCounted
## The Plague Doctor: his cape shuts over the street from both sides, the light in
## it dwindles behind his hood to the glint on his glasses, and that goes out; his
## beak lets one drop fall. The cape opens again.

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
			_head(k, Vector2(50, 250), 0.74, t, b)
	else:
		_shut(k, t, b)
		_head(k, Vector2(80, 232 + lean * 70.0), 0.88 * (1.0 + lean), t, b)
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


## The hood sunk between his shoulders, lit from behind, turned to our left; one
## glass glinting in the dark of it and a little of the other; the beak sweeping
## out and down like a hooked knife, stained from the tip.
static func _head(k: Cutter, at: Vector2, size: float, t: float, b: int) -> void:
	var dim: int = k.pose(t, 2.5, [2, 1, 0]) if t >= 2.5 else 3
	var nod := 0.04 if t < 2.0 else 0.07
	k.push(at, nod, Vector2(size, size))
	# Shoulders, hunched up round the hood, the wax on them lit in long knives.
	k.path("M-430 440 Q-392 236 -262 150 Q-206 118 -154 132 L-70 226 L84 232 L172 148 Q236 104 300 136 Q408 206 448 440Z", Cutter.INK)
	k.cut(Vector2(-392, 340), Vector2(-236, 164), 17.0, Cutter.WHITE, 16.0)
	k.cut(Vector2(-344, 396), Vector2(-214, 236), 9.0, Cutter.WHITE, 10.0)
	k.cut(Vector2(-262, 420), Vector2(-150, 286), 6.0, Cutter.WHITE, 6.0)
	k.cut(Vector2(410, 330), Vector2(262, 160), 12.0, Cutter.WHITE, -14.0)
	k.cut(Vector2(356, 410), Vector2(236, 262), 7.0, Cutter.WHITE, -8.0)
	k.comb(k.through([Vector2(176, 150), Vector2(280, 150), Vector2(380, 250)]), -46.0, 7.0, 6, 3.0, Cutter.GREY, -0.4)
	# The hood: one black mass, its brow standing out over the face, its peak
	# slumped back and the point of it hanging off behind.
	k.path("M-170 150 Q-196 70 -190 -10 Q-206 -60 -236 -110 Q-196 -170 -120 -226 Q-40 -288 40 -300 Q120 -282 200 -214 Q262 -150 290 -40 Q318 40 362 126 L290 100 Q262 170 210 210 Q160 236 100 240 L-20 200 L-110 180Z", Cutter.INK)
	# Lit from behind along the crown, less down the back.
	k.band(k.through([Vector2(-232, -108), Vector2(-190, -170), Vector2(-120, -226), Vector2(-30, -284), Vector2(40, -298), Vector2(130, -276), Vector2(210, -206), Vector2(262, -130)]), [0.0, 12.0, 16.0, 14.0, 10.0, 7.0, 4.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(272, -96), Vector2(300, -10), Vector2(354, 118)]), [0.0, 8.0, 0.0], Cutter.WHITE)
	k.comb(k.through([Vector2(-180, -176), Vector2(-100, -240), Vector2(0, -290), Vector2(110, -276), Vector2(200, -210)]), -50.0, 8.0, 8, 5.0, Cutter.WHITE, 0.35, 0.05, 0.95)
	# The cheek of the cowl, turned from us, in two folds.
	k.cut(Vector2(130, -200), Vector2(176, 150), 12.0, Cutter.WHITE, 24.0)
	k.cut(Vector2(60, -170), Vector2(86, 92), 6.0, Cutter.GREY, 14.0)
	# The hem of the brow: lit along its edge, broken once.
	k.band(k.through([Vector2(-232, -104), Vector2(-180, -112), Vector2(-128, -118)]), [0.0, 12.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-102, -118), Vector2(-50, -104), Vector2(-18, -62)]), [0.0, 10.0, 0.0], Cutter.WHITE)
	# Black glass: the light lies along the near one in a cut, a sliver on the far.
	if dim == 3:
		k.cut(Vector2(-178, -58), Vector2(-104, -76), 12.0, Cutter.WHITE, -3.0)
		k.cut(Vector2(-64, -82), Vector2(-30, -74), 6.0, Cutter.WHITE, -1.0)
	elif dim == 2:
		k.cut(Vector2(-168, -60), Vector2(-116, -72), 6.0, Cutter.WHITE, -2.0)
		k.cut(Vector2(-58, -80), Vector2(-36, -76), 3.0, Cutter.WHITE)
	elif dim == 1:
		k.cut(Vector2(-164, -62), Vector2(-122, -72), 6.0, Cutter.FOE, -2.0)
	# The beak: a hooked knife of waxed leather in the hunter's ink, light along its
	# ridge, its underside turned into the dark, stitched down the seam, and run
	# black near the tip with what it has been in.
	k.path("M-20 -22 Q-220 -42 -340 80 Q-400 150 -418 290 Q-370 190 -300 150 Q-180 104 -24 92Z", Cutter.FOE)
	k.path("M-418 290 Q-370 190 -300 150 Q-180 104 -24 92 L-26 68 Q-184 84 -306 134 Q-386 180 -418 290Z", Cutter.INK)
	k.cut(Vector2(-60, -14), Vector2(-376, 150), 16.0, Cutter.WHITE, -30.0)
	k.cut(Vector2(-366, 160), Vector2(-410, 270), 6.0, Cutter.WHITE, -4.0)
	k.cut(Vector2(-96, 6), Vector2(-118, 14), 7.0, Cutter.INK)
	for c: Array in [[-150, 40, -144, 64, 5.0], [-196, 52, -188, 76, 4.0], [-240, 70, -230, 94, 5.0], [-278, 94, -268, 114, 4.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK)
	for c: Array in [[-318, 128, -356, 172, 7.0], [-344, 122, -372, 156, 4.0], [-384, 196, -398, 240, 5.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK)
	# The cowl's lip wraps the root of it.
	k.band(k.through([Vector2(-8, -54), Vector2(-36, 24), Vector2(-18, 116)]), [8.0, 32.0, 8.0], Cutter.INK)
	k.cut(Vector2(-30, -20), Vector2(-46, 50), 6.0, Cutter.WHITE, -4.0)
	k.pop()
	# One drop off the beak.
	if t >= 2.25:
		var drop: float = k.pose(t, 2.25, [0.0, 26.0, 80.0, 190.0, 330.0, 900.0])
		var d := at + Vector2(-418, 290).rotated(nod) * size + Vector2(0, drop)
		k.path("M%d %d Q%d %d %d %d Q%d %d %d %dZ" % [d.x, d.y - 34, d.x + 24, d.y + 16, d.x, d.y + 24, d.x - 24, d.y + 16, d.x, d.y - 34], Cutter.FOE)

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
