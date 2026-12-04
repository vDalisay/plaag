extends RefCounted
## The Piper: his tune runs over the page in black and white staves, the rats get up
## and dance to it, and at the last note every head of them turns. The staves part.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 2.3
const TURN := 2.16
const STAVES := 5
## Where each rat dances: [x, y, size, way it faces].
const DANCERS := [[-560.0, 548.0, 0.92, 1.0], [-404.0, 566.0, 1.16, 1.0], [-236.0, 552.0, 0.98, 1.0], [-70.0, 570.0, 1.16, -1.0], [104.0, 560.0, 0.9, -1.0], [560.0, 566.0, 1.06, -1.0],
	[-730.0, 560.0, 1.1, 1.0], [732.0, 552.0, 1.0, -1.0]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.34:
		_staves(k, t)
		return
	k.sheet(Cutter.INK)
	# Beats of the tune: three drawings each, the second one lower.
	var beat := f % 6
	_tune(k, t, f)
	_field(k, b)
	_him(k, t, beat)
	for i in DANCERS.size():
		if absf(DANCERS[i][0]) > k.half + 60.0:
			continue
		var up: float = k.pose(t, 0.42 + 0.05 * k.roll(i, 2.0) * 10.0, [0.0, 0.45, 1.12, 1.0])
		if t < 0.42:
			up = 0.0
		if up <= 0.0:
			continue
		var d: Array = DANCERS[i]
		var turned := 0
		if t >= TURN:
			turned = k.pose(t, TURN + 0.08 * (i % 3), [1, 2])
		_dancer(k, Vector2(d[0], d[1] + (1.0 - up) * 160.0), d[2] * 1.12, d[3], (beat + i * 2) % 6 if turned == 0 else 0, turned, i)
	k.mass(_ground(k.half), Cutter.INK, 4.0)
	k.comb(k.through([Vector2(-k.half, 576), Vector2(-200, 584), Vector2(200, 578), Vector2(k.half, 586)], 12), -40.0, 8.0, 40, 5.0, Cutter.WHITE, 1.2)
	if t >= 1.5:
		k.name_at(Vector2(0, 652), k.pose(t, 1.5, [140.0, 106.0, 112.0]), 0.0)


static func _ground(half: float) -> Array:
	var ring := [Vector2(-half - 60, 780)]
	for i in 25:
		ring.append(Vector2(lerpf(-half - 60, half + 60, i / 24.0), 574 + 12.0 * Cutter.roll(i, 3.0)))
	ring.append(Vector2(half + 60, 780))
	return ring


static func _edge(half: float, i: int, part := 0.0) -> Array:
	var out := []
	for q in 29:
		var x := lerpf(-half - 60, half + 60, q / 28.0)
		out.append(Vector2(x, i * 144.0 + 34.0 * sin(x * 0.0062 + i * 0.9) + 9.0 * (Cutter.roll(q, i + 4.0) - 0.5) + part))
	return out


## They come over the street from both sides by turns.
static func _staves(k: Cutter, t: float) -> void:
	for i in STAVES:
		var late := 0.03 * (i % 3)
		var gone: float = k.pose(t, late, [0.9, 0.42, 0.10, 0.0])
		if t < late:
			gone = 1.0
		var side := -1.0 if i % 2 else 1.0
		k.push(Vector2(side * gone * (k.half * 2.0 + 160.0), 0))
		var top := _edge(k.half, i)
		var low := _edge(k.half, i + 1)
		if i == 0:
			top = [Vector2(-k.half - 60, -60), Vector2(k.half + 60, -60)]
		if i == STAVES - 1:
			low = [Vector2(-k.half - 60, 780), Vector2(k.half + 60, 780)]
		low.reverse()
		var ring := top.duplicate()
		ring.append(Vector2(k.half + 330, i * 144.0 + 84.0))
		ring.append_array(low)
		ring.append(Vector2(-k.half - 330, i * 144.0 + 60.0))
		k.mass(ring, Cutter.INK, 5.0, Cutter.WHITE if i % 2 else Cutter.FOE)
		k.pop()


## What comes out of the horn: ribbons that swell, wave, and break into notes.
static func _tune(k: Cutter, t: float, f: int) -> void:
	var out: float = k.pose(t, 0.5, [0.15, 0.4, 0.7, 0.9, 1.0])
	if t < 0.5:
		return
	var bell := Vector2(-110, 236)
	for i in 9:
		var spread := (i - 4.0) * 0.115
		var line := []
		for q in 15:
			var u := q / 14.0 * out
			var far := u * (k.half + 560.0)
			var at := bell + Vector2(-far * cos(spread), far * sin(spread) + (16.0 + 60.0 * u) * sin(u * 8.0 + i * 0.5 - f * 0.9))
			line.append(at)
		k.band(line, [8.0, 20.0 + 14.0 * k.roll(i, 2.0), 34.0 + 18.0 * k.roll(i, 5.0), 0.0], Cutter.WHITE if i % 4 != 1 else Cutter.FOE, 0.0)
	# The other way: the light round him.
	k.rays(Vector2(300, 236), 150.0, 1250.0, 46, 8.0 + (f / 3) % 2 * 0.02, Cutter.WHITE, -2.5, 0.9, 1.0)


## The bright field they dance on: everything on it is black.
static func _field(k: Cutter, b: int) -> void:
	var ring := [Vector2(-k.half - 60, 780)]
	for i in 41:
		var x := lerpf(-k.half - 60, k.half + 60, i / 40.0)
		ring.append(Vector2(x, 400.0 + 22.0 * sin(x * 0.004 + 1.0) + (34.0 * k.roll(i, 2.0) if i % 2 else -10.0 * k.roll(i, 6.0))))
	ring.append(Vector2(k.half + 60, 780))
	k.mass(ring, Cutter.WHITE, 9.0, Cutter.INK)
	for i in 44:
		var x := lerpf(-k.half, k.half, k.roll(i, 3.0))
		var y := 430.0 + 110.0 * k.roll(i, 5.0)
		k.cut(Vector2(x, y), Vector2(x + 50.0 + 90.0 * k.roll(i, 7.0), y + 6.0), 3.0 + 3.0 * k.roll(i, 8.0), Cutter.INK, 3.0)


## One long bent line from the toe to the horn; the feather is longer than he is.
static func _him(k: Cutter, t: float, beat: int) -> void:
	var low: float = [0.0, -6.0, 8.0, 14.0, 8.0, -6.0][beat]
	if t >= TURN:
		low = -14.0
	k.push(Vector2(0, low))
	var quill := k.through([Vector2(330, 60), Vector2(400, -20), Vector2(520, -10 + low), Vector2(612, 90), Vector2(640, 250 - low)])
	k.band(quill, [0.0, 60.0, 96.0, 66.0, 0.0], Cutter.WHITE, 5.0, Cutter.INK)
	k.band(quill, [9.0, 8.0, 5.0, 0.0], Cutter.INK)
	k.comb(quill, 46.0, 7.0, 15, 3.0, Cutter.INK, 1.4, 0.2, 0.95)
	k.comb(quill, -46.0, 7.0, 15, 5.0, Cutter.INK, 1.4, 0.2, 0.95)
	# Legs: the one he stands on, the one he kicks, long shoes curling up.
	k.band(k.through([Vector2(330, 400), Vector2(344, 490), Vector2(296, 560), Vector2(300, 640 - low)]), [96.0, 66.0, 42.0, 34.0], Cutter.INK)
	k.path("M316 570 Q280 556 216 582 Q190 590 176 566 Q170 600 210 606 L324 600Z", Cutter.INK)
	k.band(k.through([Vector2(360, 400), Vector2(470, 440), Vector2(510, 500 - low), Vector2(590, 470 - low * 2.0)]), [96.0, 78.0, 44.0, 30.0], Cutter.FOE, 5.0, Cutter.INK)
	k.path("M574 492 Q630 488 652 424 Q668 420 664 448 Q656 506 590 516Z", Cutter.INK, 3.0)
	for c: Array in [[390, 420, 476, 462, 11.0], [490, 452, 506, 500, 8.0], [420, 440, 460, 478, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK, 6.0)
	# Coat: one sweep from the neck, thrown out behind in four points.
	k.path("M262 206 Q196 280 232 380 Q238 420 190 500 L276 452 L290 534 L330 460 L420 548 L408 452 L540 476 L448 384 Q440 300 392 230 Q330 160 262 206Z", Cutter.INK, 3.0)
	for c: Array in [[246, 246, 250, 380, 15.0], [252, 400, 214, 474, 9.0], [290, 440, 292, 514, 9.0], [352, 440, 410, 526, 12.0], [420, 420, 520, 466, 11.0], [400, 260, 432, 372, 12.0], [372, 250, 400, 350, 6.0], [270, 300, 276, 400, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, 8.0)
	for i in 3:
		for j in 2:
			k.path("M%d %d l16 -26 16 26 -16 28Z" % [296 + j * 42 + i * 5, 300 + i * 52 + j * 22], Cutter.WHITE)
	# Head thrown back: a cheek full of wind, a long nose, a black hollow for the eye.
	k.path("M222 226 Q196 150 236 94 Q300 60 360 110 Q396 180 350 250 Q280 280 222 226Z", Cutter.INK)
	k.path("M214 138 Q206 160 176 182 Q170 196 196 196 L194 212 Q200 220 190 226 Q206 252 246 246 Q276 224 262 190 Q240 172 250 140Z", Cutter.WHITE)
	k.path("M214 150 Q236 142 250 152 Q240 172 218 168Z", Cutter.INK)
	k.cut(Vector2(220, 160), Vector2(238, 157), 5.0, Cutter.FOE)
	for c: Array in [[258, 200, 236, 214, 5.0], [262, 216, 236, 230, 5.0], [248, 178, 224, 186, 4.0], [250, 234, 228, 240, 4.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK)
	for c: Array in [[300, 150, 330, 210, 8.0], [280, 150, 296, 220, 7.0], [330, 130, 360, 190, 8.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, 8.0)
	k.path("M160 132 Q240 96 250 60 Q320 10 400 44 Q430 90 500 104 Q430 150 330 138 Q240 120 160 132Z", Cutter.INK, 4.0)
	k.cut(Vector2(186, 126), Vector2(330, 118), 9.0, Cutter.WHITE, 8.0)
	k.cut(Vector2(268, 64), Vector2(300, 100), 9.0, Cutter.WHITE, 6.0)
	k.cut(Vector2(340, 40), Vector2(390, 96), 8.0, Cutter.WHITE, -8.0)
	k.path("M248 78 Q330 50 410 70 L420 92 Q330 72 246 100Z", Cutter.FOE, 3.0, Cutter.INK)
	# The pipe, long as an arm, and the mouth of it.
	var pipe := [Vector2(202, 214), Vector2(90, 216), Vector2(-16, 236)]
	k.band(pipe, [17.0, 26.0, 46.0], Cutter.WHITE, 6.0, Cutter.INK)
	for x: float in [60.0, 30.0, 4.0]:
		k.round(Vector2(x, 222), 5.0, Cutter.INK, 0.0, Cutter.INK, x, 1.0, 9)
	k.path("M14 204 Q-30 190 -84 120 L-108 356 Q-40 300 10 264Z", Cutter.INK, 5.0)
	k.path("M-84 120 Q-116 236 -108 356 L-138 338 Q-152 236 -110 130Z", Cutter.FOE, 4.0, Cutter.INK)
	k.comb(k.through([Vector2(-92, 150), Vector2(-104, 240), Vector2(-102, 330)]), 92.0, 11.0, 10, 4.0, Cutter.WHITE, 0.0)
	# Two thin arms, elbows out; fingers going on the stops.
	for h: Array in [[300, 270, 250, 356, 160, 330, 112, 244, 0.0, 128], [280, 250, 224, 300, 190, 286, 176, 236, 1.0, 190]]:
		var arm := k.through([Vector2(h[0], h[1]), Vector2(h[2], h[3]), Vector2(h[4], h[5]), Vector2(h[6], h[7])])
		k.band(arm, [80.0, 62.0, 42.0, 22.0], Cutter.INK, 4.0)
		k.cut(Vector2(h[2] - 4, h[3] + 8), Vector2(h[6] + 12, h[7] + 24), 9.0, Cutter.WHITE, 12.0)
		k.path("M%d 262 L%d 232 L%d 226 L%d 268Z" % [h[9] - 10, h[9] - 46, h[9] + 2, h[9] + 8], Cutter.INK, 3.0)
		for i in 4:
			var up := 0.0
			if t < TURN and (beat + i * 2 + i) % 3 == 0:
				up = 12.0
			k.band([Vector2(h[9] - i * 14, 246), Vector2(h[9] - 4 - i * 14, 222 - up), Vector2(h[9] - 10 - i * 14, 206 - up)], [13.0, 11.0, 0.0], Cutter.INK, 2.4)
	k.pop()


## A rat on its hind legs, all black. `step` 0-5; `turned` 0 its side, 1 half round, 2 its face.
static func _dancer(k: Cutter, at: Vector2, size: float, side: float, step: int, turned: int, i: int) -> void:
	var hop: float = [0.0, -18.0, -28.0, -12.0, 0.0, 6.0][step]
	var sway: float = [-0.22, -0.06, 0.14, 0.26, 0.10, -0.12][step]
	k.push(at + Vector2(0, hop), sway * side, Vector2(size * side, size))
	var tail := k.through([Vector2(-18, -20), Vector2(-64, -2 - hop), Vector2(-104, -40), Vector2(-92, -96 + hop), Vector2(-112, -124)])
	k.band(tail, [15.0, 11.0, 8.0, 5.0, 0.0], Cutter.INK)
	var kick: float = [0.0, 12.0, 30.0, 18.0, 4.0, 0.0][step]
	k.band(k.through([Vector2(-8, -40), Vector2(-34, -20), Vector2(-14, 0 - hop), Vector2(22, 4 - hop)]), [40.0, 24.0, 11.0, 5.0], Cutter.INK)
	k.band(k.through([Vector2(6, -40), Vector2(44 + kick, -36 - kick), Vector2(36 + kick, 0 - kick), Vector2(70 + kick, -8 - kick)]), [40.0, 22.0, 11.0, 4.0], Cutter.INK)
	# Fur down the back in points, a hollow belly.
	k.path("M-22 -8 L-34 -14 L-32 -24 L-46 -34 L-38 -46 L-48 -62 L-36 -70 L-42 -88 L-28 -94 L-30 -110 Q-12 -136 10 -130 Q30 -122 22 -96 Q36 -62 20 -28 Q2 -2 -22 -8Z", Cutter.INK)
	for c: Array in [[14, -104, 18, -52, 8.0], [-30, -40, -14, -70, 5.0], [-28, -66, -14, -100, 5.0], [-18, -26, -4, -48, 4.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, -3.0)
	var reach: float = [0.0, 10.0, 24.0, 16.0, -6.0, -12.0][step]
	for p: Array in [[10, -108, 44, -96 - reach * 0.4, 60, -132 - reach], [-2, -100, 36, -78 + reach * 0.5, 70, -90 + reach]]:
		k.band(k.through([Vector2(p[0], p[1]), Vector2(p[2], p[3]), Vector2(p[4], p[5])]), [24.0, 13.0, 8.0], Cutter.INK, 1.6)
		for q in 4:
			k.cut(Vector2(p[4] - 4, p[5]), Vector2(p[4] + 4 + q * 6, p[5] - 22 + q * 9), 6.0, Cutter.INK)
	if turned == 0:
		k.push(Vector2(2, -126), -0.62 + 0.24 * sin(step * 1.1))
		k.path("M-30 14 L-36 2 L-28 -4 L-32 -18 L-22 -22 Q-26 -40 -14 -44 Q0 -42 -2 -28 Q30 -24 74 6 L78 12 L70 16 Q60 14 52 18 L56 26 L44 22 Q26 30 8 24 Q-14 34 -30 14Z", Cutter.INK, 1.6)
		k.cut(Vector2(18, -10), Vector2(34, -3), 7.0)
		k.cut(Vector2(-14, -40), Vector2(-10, -26), 5.0)
		k.cut(Vector2(-22, 10), Vector2(4, 16), 5.0)
		k.path("M54 18 L58 18 L58 30 L55 29Z", Cutter.WHITE)
		for q in 3:
			k.cut(Vector2(60, 12), Vector2(92, -4 + q * 14), 2.8, Cutter.INK if i % 2 else Cutter.WHITE)
		k.pop()
	else:
		# It looks at you.
		var lean: float = [0.2, -0.16, 0.26, -0.1, 0.14][i % 5]
		k.push(Vector2(2, -136), lean - sway, Vector2(1.2 if turned == 2 else 0.86, 1.2))
		k.path("M-30 0 L-38 -8 L-30 -16 L-36 -26 L-26 -30 Q-44 -30 -42 -46 Q-28 -54 -16 -38 Q0 -44 16 -38 Q28 -54 42 -46 Q44 -30 26 -30 L36 -26 L30 -16 L38 -8 L30 0 L32 10 L22 14 Q18 32 10 46 Q0 54 -10 46 Q-18 32 -22 14 L-32 10Z", Cutter.INK, 2.4)
		if turned == 2:
			k.path("M-29 -14 Q-14 -18 -5 4 Q-22 4 -29 -14Z M29 -16 Q14 -18 5 4 Q22 4 29 -16Z", Cutter.FOE)
			k.cut(Vector2(-18, -14), Vector2(-14, 4), 4.0, Cutter.INK)
			k.cut(Vector2(18, -14), Vector2(14, 4), 4.0, Cutter.INK)
		for c: Array in [[0, -36, 0, 6, 5.0], [-10, 14, -5, 38, 5.0], [10, 14, 5, 38, 4.0], [-36, -42, -24, -34, 5.0], [36, -42, 24, -34, 5.0], [-13, -34, -11, -20, 3.4], [13, -34, 11, -20, 3.4]]:
			k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
		k.path("M-5 40 L5 40 L0 47Z M-5 50 L-1 50 L-1 66 L-4 62Z M1 50 L5 50 L4 68 L1 64Z", Cutter.WHITE)
		k.pop()
	k.pop()

# ------------------------------------------------------------------ how it goes
static func pieces(half: float) -> Array:
	var out := []
	for i in STAVES:
		var top := _edge(half, i)
		var low := _edge(half, i + 1)
		if i == 0:
			top = [Vector2(-half - 60, -60), Vector2(half + 60, -60)]
		if i == STAVES - 1:
			low = [Vector2(-half - 60, 780), Vector2(half + 60, 780)]
		low.reverse()
		top.append_array(low)
		out.append(top)
	return out


static func behind(_t: float) -> int:
	return -1


static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var side := -1.0 if i % 2 else 1.0
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(0.0, Vector2(side * half * 2.3 * u * u, 10.0 * sin(u * 9.0 + i)))
