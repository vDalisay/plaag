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
const DANCERS := [[-560.0, 548.0, 0.92, 1.0], [-404.0, 566.0, 1.16, 1.0], [-236.0, 552.0, 0.98, 1.0], [-60.0, 570.0, 1.22, -1.0], [118.0, 552.0, 0.94, -1.0], [262.0, 566.0, 1.12, -1.0], [420.0, 552.0, 1.0, -1.0], [566.0, 566.0, 1.18, -1.0],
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
	_him(k, t, beat, b)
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
		ring.append_array(low)
		k.mass(ring, Cutter.INK, 5.0, Cutter.WHITE if i % 2 else Cutter.FOE)
		k.pop()


## What comes out of the horn: ribbons that swell, wave, and break into notes.
static func _tune(k: Cutter, t: float, f: int) -> void:
	var out: float = k.pose(t, 0.5, [0.15, 0.4, 0.7, 0.9, 1.0])
	if t < 0.5:
		return
	var bell := Vector2(-26, 236)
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
	k.rays(Vector2(190, 260), 130.0, 1150.0, 40, 8.0 + (f / 3) % 2 * 0.02, Cutter.WHITE, -1.5, 1.35, 1.0)
	k.rays(Vector2(190, 260), 170.0, 620.0, 15, 3.0, Cutter.WHITE, -2.75, -1.55, 0.9)


## One long bent line from the toe to the horn; the feather is longer than he is.
static func _him(k: Cutter, t: float, beat: int, b: int) -> void:
	var low: float = [0.0, -6.0, 8.0, 14.0, 8.0, -6.0][beat]
	if t >= TURN:
		low = -10.0
	k.push(Vector2(0, low))
	# Legs: the one he stands on, the one he kicks.
	k.band(k.through([Vector2(240, 430), Vector2(262, 520), Vector2(216, 610), Vector2(238, 700 - low)]), [84.0, 62.0, 44.0, 40.0], Cutter.INK)
	k.band(k.through([Vector2(270, 430), Vector2(400, 480), Vector2(430, 560 - low), Vector2(520, 520 - low * 2.0)]), [92.0, 76.0, 46.0, 30.0], Cutter.FOE, 4.0, Cutter.INK)
	k.path("M500 544 Q560 536 596 470 Q612 462 606 490 Q596 548 520 566Z", Cutter.INK, 3.0)
	for c: Array in [[300, 440, 400, 496, 10.0], [410, 500, 424, 556, 7.0], [330, 470, 380, 500, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK, 6.0)
	# Coat: thrown out behind in four tails.
	k.path("M150 250 Q120 340 170 440 L120 530 L206 486 L236 560 L270 480 L350 566 L344 468 L450 500 L372 410 Q370 300 300 230 Q220 190 150 250Z", Cutter.INK)
	for c: Array in [[150, 300, 180, 430, 10.0], [186, 470, 140, 520, 8.0], [236, 470, 238, 540, 9.0], [300, 460, 340, 540, 11.0], [350, 430, 430, 488, 9.0], [330, 260, 366, 400, 13.0], [300, 270, 330, 380, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, 8.0)
	for i in 3:
		for j in 2:
			k.path("M%d %d l18 -26 18 26 -18 28Z" % [196 + j * 44 + i * 4, 320 + i * 50 + j * 20], Cutter.WHITE)
	# Head thrown back, the long nose on the pipe; hood with a point, feather.
	k.path("M140 236 Q100 190 118 130 Q150 70 230 74 Q300 92 300 170 Q290 240 220 262Z", Cutter.INK)
	k.path("M128 176 Q112 190 96 208 Q112 214 130 210 L124 226 L146 236 Q156 206 150 176Z", Cutter.WHITE)
	k.cut(Vector2(124, 172), Vector2(160, 160), 6.0)
	k.cut(Vector2(134, 188), Vector2(150, 184), 6.0, Cutter.INK)
	k.path("M116 140 Q170 40 290 60 Q400 70 470 20 Q436 120 330 136 Q230 120 116 140Z", Cutter.INK, 3.0)
	k.cut(Vector2(150, 120), Vector2(300, 80), 12.0, Cutter.WHITE, 14.0)
	k.cut(Vector2(320, 110), Vector2(440, 56), 8.0, Cutter.WHITE, 10.0)
	var quill := k.through([Vector2(236, 84), Vector2(300, -10), Vector2(440, -20 + low), Vector2(560, 60), Vector2(610, 190 - low)])
	k.band(quill, [0.0, 64.0, 92.0, 60.0, 0.0], Cutter.WHITE, 4.0, Cutter.INK)
	k.band(quill, [8.0, 7.0, 5.0, 0.0], Cutter.INK)
	k.comb(quill, 44.0, 7.0, 15, 3.0, Cutter.INK, 1.4, 0.2, 0.95)
	k.comb(quill, -44.0, 7.0, 15, 5.0, Cutter.INK, 1.4, 0.2, 0.95)
	# The horn, the two hands on it.
	var pipe := k.through([Vector2(136, 210), Vector2(60, 218), Vector2(0, 236)])
	k.band(pipe, [26.0, 30.0, 44.0], Cutter.WHITE, 5.0, Cutter.INK)
	k.path("M20 208 Q-20 190 -76 132 L-96 344 Q-30 296 16 264Z", Cutter.INK, 5.0)
	k.path("M-76 132 Q-104 236 -96 344 L-122 330 Q-134 236 -98 140Z", Cutter.FOE, 4.0, Cutter.INK)
	k.comb(k.through([Vector2(-82, 160), Vector2(-92, 240), Vector2(-92, 320)]), 84.0, 11.0, 9, 4.0, Cutter.WHITE, 0.0)
	for c: Array in [[112, 190, 112, 236], [88, 194, 88, 238], [62, 198, 62, 242]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), 6.0, Cutter.INK)
	for h: Array in [[[250, 270], [190, 330], [120, 300], [98, 232], 0.0], [[230, 260], [140, 296], [80, 290], [50, 240], 1.0]]:
		var arm := k.through([Vector2(h[0][0], h[0][1]), Vector2(h[1][0], h[1][1]), Vector2(h[2][0], h[2][1]), Vector2(h[3][0], h[3][1])])
		k.band(arm, [72.0, 56.0, 40.0, 30.0], Cutter.INK, 3.0)
		k.comb(arm, -26.0, 7.0, 8, 4.0 + h[4], Cutter.WHITE, 0.8)
		for i in 4:
			var lift := 10.0 if (beat + i) % 3 == 0 and t < TURN else 0.0
			k.band([Vector2(h[3][0] + 20 - i * 13, h[3][1] + 10), Vector2(h[3][0] + 16 - i * 13, h[3][1] - 24 - lift)], [13.0, 9.0], Cutter.WHITE, 3.0, Cutter.INK)
	k.pop()


## A rat on its hind legs. `step` 0-5; `turned` 0 its side, 1 half round, 2 its face.
static func _dancer(k: Cutter, at: Vector2, size: float, side: float, step: int, turned: int, i: int) -> void:
	var hop: float = [0.0, -16.0, -24.0, -10.0, 0.0, 6.0][step]
	var sway: float = [-0.16, -0.04, 0.10, 0.18, 0.06, -0.08][step]
	k.push(at + Vector2(0, hop), sway * side, Vector2(size * side, size))
	var tail := k.through([Vector2(-22, -16), Vector2(-70, -10 - hop), Vector2(-92, -60), Vector2(-66, -104 + hop)])
	k.band(tail, [12.0, 9.0, 6.0, 0.0], Cutter.INK, 2.6)
	var kick: float = [0.0, 10.0, 22.0, 14.0, 4.0, 0.0][step]
	k.band(k.through([Vector2(-8, -34), Vector2(-20, -12), Vector2(-12, 2 - hop), Vector2(14, 4 - hop)]), [30.0, 20.0, 12.0, 8.0], Cutter.INK, 2.6)
	k.band(k.through([Vector2(12, -32), Vector2(34 + kick, -22 - kick), Vector2(34 + kick, 0 - kick), Vector2(58 + kick, -4 - kick)]), [28.0, 18.0, 12.0, 8.0], Cutter.INK, 2.6)
	k.path("M-30 -24 Q-44 -70 -22 -112 Q-8 -134 12 -130 Q30 -120 30 -84 Q34 -48 18 -24 Q-6 -12 -30 -24Z", Cutter.INK, 3.0)
	k.path("M8 -108 Q24 -96 22 -66 Q24 -44 10 -32 Q16 -70 8 -108Z", Cutter.WHITE)
	k.comb(k.through([Vector2(-30, -28), Vector2(-38, -70), Vector2(-20, -112)]), 26.0, 6.0, 10, 3.0 + i, Cutter.WHITE, -0.5)
	var reach: float = [0.0, 8.0, 18.0, 12.0, -4.0, -8.0][step]
	k.band(k.through([Vector2(16, -104), Vector2(44, -100 - reach), Vector2(56, -128 - reach)]), [20.0, 13.0, 8.0], Cutter.INK, 2.6)
	k.band(k.through([Vector2(-6, -100), Vector2(38, -78 + reach), Vector2(62, -88 + reach)]), [20.0, 13.0, 8.0], Cutter.INK, 2.6)
	for p: Array in [[56, -128 - reach], [62, -88 + reach]]:
		for q in 3:
			k.cut(Vector2(p[0], p[1]), Vector2(p[0] + 10 + q * 3, p[1] - 14 + q * 9), 5.0)
	if turned == 0:
		k.push(Vector2(4, -128), -0.5 + 0.2 * sin(step * 1.1))
		k.path("M-24 10 Q-32 -16 -14 -30 Q-18 -52 -2 -54 Q16 -54 16 -32 Q40 -24 64 2 L60 12 Q34 14 14 22 Q-10 26 -24 10Z", Cutter.INK, 3.0)
		k.path("M-10 -34 Q-8 -48 2 -46 Q10 -42 6 -30Z", Cutter.WHITE)
		k.round(Vector2(26, -12), 5.4, Cutter.WHITE, 0.0, Cutter.INK, 2.0, 1.0, 8)
		k.comb(k.through([Vector2(-22, 8), Vector2(-24, -14), Vector2(-12, -28)]), 18.0, 5.0, 5, 3.0, Cutter.WHITE, -0.4)
		for q in 3:
			k.cut(Vector2(54, 6), Vector2(80, -8 + q * 12), 2.6)
		k.pop()
	else:
		# It looks at you.
		k.push(Vector2(4, -138), -sway * 1.2, Vector2(1.16 if turned == 2 else 0.9, 1.16))
		k.path("M-28 4 Q-32 -14 -26 -24 Q-48 -32 -42 -52 Q-28 -66 -14 -40 L14 -40 Q28 -66 42 -52 Q48 -32 26 -24 Q32 -14 28 4 Q20 26 8 44 Q0 50 -8 44 Q-20 26 -28 4Z", Cutter.INK, 3.4)
		k.path("M-36 -46 Q-28 -54 -20 -38 L-26 -30 Q-38 -34 -36 -46Z M36 -46 Q28 -54 20 -38 L26 -30 Q38 -34 36 -46Z", Cutter.WHITE)
		if turned == 2:
			k.path("M-24 -10 Q-14 -20 -5 -2 Q-18 4 -24 -10Z M24 -10 Q14 -20 5 -2 Q18 4 24 -10Z", Cutter.FOE, 2.0, Cutter.WHITE)
		k.path("M-6 34 L6 34 L0 42Z M-5 48 L-1 48 L-1 64 L-4 62Z M1 48 L5 48 L4 62 L1 64Z", Cutter.WHITE)
		for q in 3:
			k.cut(Vector2(-8, 34), Vector2(-36, 24 + q * 10), 2.8)
			k.cut(Vector2(8, 34), Vector2(36, 24 + q * 10), 2.8)
		k.cut(Vector2(0, -34), Vector2(0, 14), 4.0)
		k.cut(Vector2(-12, -32), Vector2(-9, -16), 3.0)
		k.cut(Vector2(12, -32), Vector2(9, -16), 3.0)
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
