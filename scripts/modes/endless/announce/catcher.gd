extends RefCounted
## The Rat-catcher: seen from inside his trap. The lanterns go out one after the
## other. The last rat writhes in his fist before the trap shuts. It is torn open again.

const Print := preload("res://scripts/modes/endless/announce/catcher_print.gd")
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
		if t < 1.08:
			_lanterns(k, t, f)
		elif t < SNAP:
			_him(k, t, f)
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
		gum = lerpf(296.0, -38.0, open)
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


## His cage rocks as he stoops. The last rat shows its teeth and the
## catch-pole snaps sideways on the drawing before the trap closes.
static func _him(k: Cutter, t: float, f: int) -> void:
	var rise: float = k.pose(t, 1.08, [360.0, 183.0, 74.0, -9.0, 3.0, 0.0])
	var heave := sin(t * 5.3)
	var pull: float = k.pose(t, SNAP - 0.33, [0.0, -0.07, -0.12, 0.44])
	for s: float in [-1, 1]:
		var place := Vector2(s * minf(440.0, k.half * 0.76), 267.0 + s * 35.0)
		_lantern(k, place, 0.83, t < 1.6 + s * 0.16, f, s * sin(t * 4.2) * 0.11)
	k.push(Vector2(0, 606 + rise), 0.0, Vector2(1.97, 1.76 + 0.045 * heave))
	k.push(Vector2(-150, -287))
	k.impression(Print.BODY)
	k.impression(Print.CAGE, Vector2(91, 107), heave * 0.053)
	k.impression(Print.POLE, Vector2(219, 233), pull + 0.045 * heave)
	var twist: float = [-0.08, 0.05, 0.12, -0.03, -0.12][f % 5]
	k.impression(Print.RAT, Vector2(135, 231), twist, Vector2(0, twist * 24))
	# A tail lashes across his sleeve.
	var tail := k.through([Vector2(122, 224), Vector2(95, 209), Vector2(66, 227 + twist * 75), Vector2(33, 217 - twist * 118)], 6)
	k.band(tail, [5.0, 3.0, 2.4, 0.0], Cutter.WHITE, 0.85, Cutter.INK)
	k.pop()
	k.pop()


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
