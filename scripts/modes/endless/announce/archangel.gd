extends RefCounted
## The Archangel: wings folded over something. They unfold a pair at a time, every eye
## on them opens, the one in the middle last; and the page opens as an eye does.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.25
const TEAR := 2.9
const STILL := 2.6
const GAZE := 2.3
const MIDDLE := Vector2(0, 306)
const SLATS := 14
## Each pair: when it goes, the folded fan, the open fan (degrees), how long, where from.
const WINGS := [
	[1.10, 70.0, 92.0, 38.0, 80.0, 300.0, Vector2(24, 350)],
	[0.84, 64.0, 100.0, -30.0, 22.0, 560.0, Vector2(46, 300)],
	[0.58, -100.0, -70.0, -84.0, -40.0, 372.0, Vector2(26, 262)],
]
## The eyes: wing, side, how far out, how far round the fan, size.
const EYES := [[1, 1, 0.42, 0.30, 1.1], [2, -1, 0.50, 0.55, 0.9], [1, -1, 0.66, 0.62, 1.2], [0, 1, 0.52, 0.45, 0.8], [2, 1, 0.44, 0.40, 1.0], [1, 1, 0.74, 0.70, 1.0], [0, -1, 0.56, 0.50, 1.0], [1, -1, 0.36, 0.24, 0.9], [2, 1, 0.74, 0.66, 0.7], [1, 1, 0.58, 0.14, 0.8], [0, 1, 0.82, 0.70, 0.7], [1, -1, 0.86, 0.30, 0.9], [2, -1, 0.78, 0.24, 0.8], [1, 1, 0.92, 0.46, 0.8], [1, -1, 0.52, 0.94, 0.7], [0, -1, 0.80, 0.24, 0.7]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.34:
		_lids(k, k.pose(t, 0.0, [0.55, 0.14, 0.0, 0.0]))
		return
	k.sheet(Cutter.INK)
	var out := k.go(t, 0.6, 1.5)
	if t >= 0.6:
		k.rays(MIDDLE, 150.0 + 40.0 * out, 300.0 + 1000.0 * out, 72, 4.0 + b % 2 * 0.02, Cutter.WHITE if t < GAZE or t > GAZE + 0.083 else Cutter.FOE, 0.0, TAU, 0.34 + 0.2 * out)
	if t >= GAZE:
		k.rays(MIDDLE, 140.0, float(k.pose(t, GAZE, [700.0, 1250.0])), 44, 12.0 + b % 2 * 0.02, Cutter.WHITE, 0.0, TAU, 0.9)
	if t < 1.1:
		_great(k, t, f)
	for i in [0, 2, 1]:
		for side: int in [-1, 1]:
			_wing(k, t, i, side, f)
	for i in EYES.size():
		# Slowly at first.
		var at := 1.25 + 0.95 * sqrt(float(i) / EYES.size())
		_eye(k, _eye_at(k, t, i), EYES[i][4], k.pose(t, at, [0.3, 0.8, 1.12, 1.0]) if t >= at else 0.0, i, t)
	if t >= GAZE:
		_great(k, t, f)
	if t >= 1.1:
		_mask(k, t)
	if t >= 1.5:
		k.name_at(Vector2(0, 654), k.pose(t, 1.5, [136.0, 104.0, 110.0]), 0.0)


## Two lids shut over the street.
static func _lids(k: Cutter, open: float) -> void:
	for up: float in [-1.0, 1.0]:
		var edge := []
		for i in 25:
			var x := lerpf(-k.half - 60, k.half + 60, i / 24.0)
			var u := clampf(absf(x) / (k.half + 60), 0.0, 1.0)
			edge.append(Vector2(x, 330.0 + up * (640.0 * open * (1.0 - u * u) - 14.0) + 6.0 * k.roll(i, 3.0)))
		for i in 19:
			var at: Vector2 = edge[3 + i]
			k.wedge(at, at + Vector2((at.x * 0.12), -up * (40.0 + 60.0 * k.roll(i, 5.0 + up)) * (0.3 + open)), 17.0, Cutter.INK)
		var ring := edge.duplicate()
		ring.append(Vector2(k.half + 60, 330 + up * 1200))
		ring.append(Vector2(-k.half - 60, 330 + up * 1200))
		k.mass(ring, Cutter.INK, 4.0, Cutter.WHITE if up < 0.0 else Cutter.FOE)
		var line := []
		for i in 25:
			line.append(edge[i] + Vector2(0, up * 46))
		k.comb(line, -150.0 * up, 13.0, 44, 4.0 + up, Cutter.WHITE, 0.3)


static func _open(t: float, i: int) -> float:
	var from: float = WINGS[i][0]
	if t < from:
		return 0.02 * (floori(t * 12.0) % 2)
	return Cutter.pose(t, from, [0.12, 0.4, 0.8, 1.14, 1.06, 1.0])


## [angle of the first feather, of the last, length] of a wing as it stands.
static func _fan(k: Cutter, t: float, i: int, side: int) -> Array:
	var w: Array = WINGS[i]
	var o := _open(t, i)
	var beat := 0.0
	if t > 1.6:
		beat = [0.0, 1.2, 2.2, 1.2][floori(t * 6.0) % 4]
	var tilt := 4.0 * side + beat * (1.0 if i != 0 else -1.0)
	var long: float = w[5] * (1.0 + (0.06 if side > 0 else 0.0))
	if i == 1:
		long *= lerpf(0.62, k.half / 640.0, minf(o, 1.0))
	return [lerpf(w[1], w[3], o) - tilt, lerpf(w[2], w[4], o) - tilt, long * lerpf(0.86, 1.0, minf(o, 1.0))]


static func _point(k: Cutter, t: float, i: int, side: int, far: float, round_: float) -> Vector2:
	var fan := _fan(k, t, i, side)
	var a := deg_to_rad(lerpf(fan[0], fan[1], round_))
	var root: Vector2 = WINGS[i][6]
	var d: Vector2 = Vector2(cos(a), sin(a)) * fan[2] * far
	return Vector2((root.x + d.x) * side, root.y + d.y)


static func _wing(k: Cutter, t: float, i: int, side: int, f: int) -> void:
	var n := 11 if i == 1 else 9
	# The long feathers.
	for j in n:
		var u := j / float(n - 1)
		if i == 2:
			u = 1.0 - u
		var long := lerpf(0.80, 1.0, sin(u * PI * 0.9 + 0.3)) * lerpf(0.9, 1.04, k.roll(j, 3.0 + i + side))
		var a := _point(k, t, i, side, 0.14, u)
		var m := _point(k, t, i, side, 0.60 * long, u + 0.02)
		var e := _point(k, t, i, side, long, u + 0.09)
		var line := k.through([a, m, e], 6)
		var wide := (46.0 if i != 1 else 54.0) * lerpf(0.8, 1.1, k.roll(j, 8.0 + side))
		k.band(line, [wide * 0.4, wide * 0.9, wide, wide * 0.94, wide * 0.6, 0.0], Cutter.WHITE, 4.0, Cutter.INK)
		k.band([line[3], line[7], line[11]], [4.0, 5.0, 0.0], Cutter.INK)
		k.comb(line, wide * 0.44 * (1.0 if j % 2 else -1.0), 5.0, 6, 4.0 + j, Cutter.INK, 1.5, 0.5, 0.96)
		if j % 3 == 1:
			k.band([line[8], line[10], line[12]], [0.0, wide * 0.36, 0.0], Cutter.FOE)
	# Over them the dark ones, half as long, edged.
	for j in n - 1:
		var u := (j + 0.5) / float(n - 1)
		if i == 2:
			u = 1.0 - u
		var long := lerpf(0.46, 0.60, k.roll(j, 5.0 + i * 2 + side))
		var line := k.through([_point(k, t, i, side, 0.08, u), _point(k, t, i, side, 0.32, u + 0.02), _point(k, t, i, side, long, u + 0.08)], 5)
		k.band(line, [16.0, 34.0, 44.0, 34.0, 0.0], Cutter.INK, 2.6)
		k.cut(line[2], line[8], 8.0, Cutter.WHITE, 3.0)
	# Down at the root.
	for j in 7:
		var u := (j + 0.3) / 7.0
		var line := k.through([_point(k, t, i, side, 0.04, u), _point(k, t, i, side, 0.18, u), _point(k, t, i, side, lerpf(0.24, 0.32, k.roll(j, 2.0 + side)), u + 0.06)], 4)
		k.band(line, [14.0, 26.0, 28.0, 0.0], Cutter.WHITE, 4.0, Cutter.INK)


static func _eye_at(k: Cutter, t: float, i: int) -> Vector2:
	var e: Array = EYES[i]
	return _point(k, t, e[0], e[1], e[2], e[3])


## An eye among the feathers. They all look at the same place: here.
static func _eye(k: Cutter, at: Vector2, size: float, open: float, i: int, t: float) -> void:
	if t < 1.2:
		return
	var turn := (k.roll(i, 5.0) - 0.5) * 0.9
	k.push(at, turn, Vector2(size, size))
	if open <= 0.0:
		k.band([Vector2(-34, -2), Vector2(-12, 8), Vector2(12, 8), Vector2(34, -4)], [0.0, 9.0, 9.0, 0.0], Cutter.INK, 4.0)
	else:
		k.push(Vector2.ZERO, 0.0, Vector2(1, open))
		k.path("M-46 2 Q-18 -32 8 -31 Q32 -28 48 -2 Q22 28 -6 28 Q-30 26 -46 2Z", Cutter.WHITE, 6.0, Cutter.INK)
		k.round(Vector2(1, -1), 22.0, Cutter.FOE, 3.0, Cutter.INK, i + 2.0, 1.0, 15)
		k.path("M0 -18 Q8 0 1 17 Q-7 0 0 -18Z", Cutter.INK)
		k.path("M-50 4 Q-20 -36 8 -35 Q34 -31 52 -4 Q32 -16 8 -19 Q-18 -18 -50 4Z", Cutter.INK)
		k.pop()
		for q in 5:
			var a := lerpf(-2.5, -0.7, q / 4.0)
			var d := Vector2(cos(a) * 1.3, sin(a))
			k.cut(d * 33.0, d * (48.0 + 10.0 * k.roll(q, i)), 7.0, Cutter.INK)
	k.pop()


## What the wings were folded over.
## A serene ivory mask before the split. The eye is already moving behind
## it. Both shards separate from the brow and carry the closed lashes away.
static func _mask(k: Cutter, t: float) -> void:
	var split: float = k.pose(t, GAZE - 0.083, [0.0, 0.09, 0.52, 0.94, 1.0])
	var lowered: float = k.pose(t, 1.17, [23, 16, 8, 3, 0])
	k.push(MIDDLE + Vector2(0, lowered), -0.05)
	for side: float in [-1, 1]:
		k.push(Vector2(side * 218 * split, -21 * split), side * split * 0.30, Vector2(side,1))
		# Fractured nimbus and the votive spikes set into its outer rim.
		var arc := []
		for i in 17:
			var a := lerpf(-1.51, 0.94, i / 16.0)
			arc.append(Vector2.from_angle(a) * (189.0 + k.roll(i, 2.0) * 3.0))
		k.band(arc, [8, 23, 20, 7], Cutter.INK, 5, Cutter.WHITE)
		for i in range(1,16,2):
			var ray: Vector2 = arc[i].normalized()
			k.wedge(ray * 182, ray * (208 + 19 * k.roll(i,7)), 14, Cutter.FOE)
		k.path("M-3 -156Q96 -162 127 -91L152 -30 136 62 91 127 48 164 0 188 -10 110 12 61 -12 23 14 -64Z", Cutter.INK, 8)
		k.path("M-3 -137Q112 -138 122 -33L106 47 69 122 -3 173 -5 116 19 63 -6 21 20 -64Z", Cutter.WHITE)
		if t < 1.75:
			k.path("M-1 -124L22 -51 5 -10 14 35 0 49 -6 21 6 -51Z", Cutter.WHITE)
		k.path("M23 -19Q59 -54 105 -34L71 -33Z M17 0Q48 35 103 -1Q80 39 36 24Z M93 31L65 108 90 62Z M-1 35L11 75 -4 73Z M-1 96L47 100 19 109 1 105Z", Cutter.INK)
		k.path("M29 -75L8 -108 11 -52Z M52 27L63 27 47 86Z", Cutter.FOE)
		for j in 5:
			k.wedge(Vector2(50+j*10,18), Vector2(56+j*12,32-j*4),5,Cutter.INK)
		k.pop()
	if t >= 1.75 and t < GAZE:
		var fracture: float = k.pose(t,1.75,[0.0,0.28,0.33,0.54,0.84,1.0])
		k.band([Vector2(0,-153), Vector2(9,-62), Vector2(-4,3), Vector2(8,41), Vector2(-5,94), Vector2(0,174)], [1,6,9,7,5,0], Cutter.FOE)
		k.wedge(Vector2(0,-64), Vector2(-80 * fracture,-106), 5, Cutter.INK)
		k.wedge(Vector2(0,36), Vector2(75 * fracture,73), 4, Cutter.INK)
	if split > 0.4:
		for i in 12:
			var tooth := Vector2.from_angle(TAU * i / 12.0)
			var tip := Vector2(tooth.x * 213, tooth.y * 135)
			k.wedge(tip, tip * (0.90 - k.roll(i, 8) * 0.14), 14, Cutter.WHITE)
	k.pop()


static func _great(k: Cutter, t: float, f: int) -> void:
	var open := 0.0
	if t >= GAZE:
		open = k.pose(t, GAZE, [0.35, 0.85, 1.12, 1.0])
	var size: float = 1.0 if t < GAZE else k.pose(t, GAZE, [1.0, 1.16, 1.3, 1.22])
	k.push(MIDDLE, -0.05, Vector2(size, size))
	k.path("M-176 6 Q-120 -100 -6 -108 Q116 -102 180 -4 Q120 96 8 104 Q-112 100 -176 6Z", Cutter.INK, 6.0)
	# Lashes, all the way round.
	for i in 30:
		var a := TAU * (i + 0.5 * k.roll(i, 3.0)) / 30.0
		var d := Vector2(cos(a) * 1.64, sin(a))
		k.wedge(d * 100.0, d * (116.0 + 26.0 * k.roll(i, 6.0)), 11.0, Cutter.WHITE)
	if open <= 0.0:
		k.band(k.through([Vector2(-150, 4), Vector2(-60, 34), Vector2(60, 34), Vector2(152, -2)]), [0.0, 9.0, 11.0, 9.0, 0.0], Cutter.WHITE)
		k.comb(k.through([Vector2(-140, 10), Vector2(-60, 40), Vector2(60, 40), Vector2(142, 4)]), -50.0, 9.0, 17, 5.0, Cutter.WHITE, 0.1)
		k.comb(k.through([Vector2(-130, -30), Vector2(0, -80), Vector2(130, -34)]), -40.0, 7.0, 15, 8.0, Cutter.WHITE, 0.2)
	else:
		k.push(Vector2.ZERO, 0.0, Vector2(1, open))
		k.path("M-150 4 Q-100 -76 -4 -84 Q98 -78 152 -2 Q100 72 6 80 Q-96 76 -150 4Z", Cutter.WHITE)
		k.round(Vector2.ZERO, 76.0, Cutter.INK, 0.0, Cutter.INK, 3.0, 1.0, 26)
		k.round(Vector2.ZERO, 66.0, Cutter.FOE, 0.0, Cutter.INK, 4.0, 1.0, 26)
		k.rays(Vector2.ZERO, 26.0, 66.0, 24, 5.0 + f % 4, Cutter.INK, 0.0, TAU, 1.1)
		k.round(Vector2(1, 0), 33.0, Cutter.INK, 0.0, Cutter.INK, 6.0, 1.0, 17)
		for i in 12:
			var side := -1.0 if i % 2 else 1.0
			var y := -44.0 + 8.0 * i
			k.cut(Vector2(side * (140.0 - absf(y) * 1.1), y * 0.5), Vector2(side * 84.0, y * 0.7), 5.0, Cutter.FOE if i % 3 == 0 else Cutter.INK, 4.0)
		k.pop()
		# It weeps, as she does.
		for q: Array in [[-92.0, 60.0, 0.17, 120.0], [-46.0, 78.0, 0.25, 70.0], [64.0, 74.0, 0.20, 150.0], [104.0, 52.0, 0.33, 60.0]]:
			if t < GAZE + q[2]:
				continue
			var run: float = q[3] * float(k.pose(t, GAZE + q[2], [0.2, 0.5, 0.75, 0.9, 1.0]))
			k.band([Vector2(q[0], q[1] - 10.0), Vector2(q[0] + 2.0, q[1] + run * 0.6), Vector2(q[0] - 1.0, q[1] + run), Vector2(q[0], q[1] + run + 22.0)], [0.0, 9.0, 17.0, 0.0], Cutter.FOE, 4.0, Cutter.INK)
	k.pop()


# ------------------------------------------------------------------ how it goes
static func _seam(half: float, u: float) -> Vector2:
	var x := lerpf(-half - 60, half + 60, u)
	return Vector2(x, 306.0 + 26.0 * (Cutter.roll(u * 24.0, 3.0) - 0.5))


static func pieces(half: float) -> Array:
	var out := []
	for up: float in [-1.0, 1.0]:
		for i in SLATS:
			var a := i / float(SLATS)
			var e := (i + 1) / float(SLATS)
			var ring := []
			for q in 4:
				ring.append(_seam(half, lerpf(a, e, q / 3.0)))
			ring.append(Vector2(lerpf(-half - 60, half + 60, e) * 1.25, 306.0 + up * 470.0))
			ring.append(Vector2(lerpf(-half - 60, half + 60, a) * 1.25, 306.0 + up * 470.0))
			out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## The middle of each lid first, its corners last: the gap is an eye.
static func away(i: int, t: float, _half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	var up := -1.0 if i < SLATS else 1.0
	var off := absf((i % SLATS) + 0.5 - SLATS * 0.5) / (SLATS * 0.5)
	return Transform2D(0.0, Vector2(0, up * 560.0 * maxf(0.0, u * 1.5 - off * off * 0.7)))
