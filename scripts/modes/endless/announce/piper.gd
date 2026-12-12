extends RefCounted
## The Piper: his tune runs over the page in black and white staves, the rats get up
## and dance to it, and at the last note every head of them turns. The staves part.

const Print := preload("res://scripts/modes/endless/announce/piper_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 2.3
const TURN := 2.16
const STAVES := 5
## The first note catches the feet, the last turns all the faces at once.
const DANCERS := [[191.0, 0.92], [348.0, 1.12], [514.0, 0.96], [681.0, 1.05], [837.0, 0.88], [987.0, 1.14]]
const BEAT := [-0.13, -0.07, 0.02, 0.065, 0.04, -0.02]


static func draw(k: Cutter, t: float, f: int) -> void:
	if t < 0.34:
		_staves(k, t)
		return
	k.sheet(Cutter.INK)
	var beat := f % 6
	var up: float = k.pose(t, 0.42, [486.0, 276.0, 76.0, -31.0, -15.0, -19.0])
	var across := -minf(292, k.half * 0.45)
	var turn: float = BEAT[beat] - 0.105 if t < TURN else k.pose(t, TURN, [0.0, -0.35, -0.29, -0.31])
	# The ribbons start at the actual bell, even on the last drawing.
	var lip := Vector2(165, 157) + Vector2(86, 101).rotated(turn)
	var bell := Vector2(across, 750 + up) + (lip - Vector2(150, 287)) * Vector2(2.16, 2)
	if t >= 0.75:
		_tune(k, bell, t, f)
		_dance(k, t, beat)
	k.bust(up, across)
	k.impression(Print.BODY)
	k.impression(Print.QUILL, Vector2(178, 69), BEAT[(beat + 4) % 6] * 0.52)
	var hop: float = [0.0, -3.0, -8.0, -5.0, 0.0, 1.0][beat]
	k.impression(Print.RAT, Vector2(66, 182), -turn, Vector2(0, hop))
	k.impression(Print.PIPE, Vector2(165, 157), turn)
	# Cheek tightens and the eye closes at the top of each phrase.
	if beat == 0:
		k.cut(Vector2(148, 129), Vector2(168, 126), 8.0, Cutter.INK)
	k.cut(Vector2(145, 137), Vector2(151, 156 + hop), 1.5, Cutter.INK, 2.0)
	k.end_bust()
	if t >= 1.5:
		k.name_at(Vector2(0, 84), k.pose(t, 1.5, [120.0, 98.0, 104.0]))


static func _dance(k: Cutter, t: float, beat: int) -> void:
	var floor_line := [Vector2(80, 760), Vector2(102, 591)]
	for i in 19:
		var x := lerpf(155, k.half + 60, i / 18.0)
		floor_line.append(Vector2(x, 394.0 + 26.0 * sin(x * 0.008) - 22.0 * k.roll(i, 2.0)))
	floor_line.append(Vector2(k.half + 60, 760))
	k.mass(floor_line, Cutter.WHITE)
	for i in DANCERS.size():
		var d: Array = DANCERS[i]
		var start := 0.84 + i * 0.09
		if d[0] > k.half + 36 or t < start:
			continue
		var up: float = k.pose(t, start, [0.0, 0.45, 1.12, 1.0])
		var turned := 0
		if t >= TURN:
			turned = k.pose(t, TURN + 0.08 * (i % 3), [1, 2])
		var foot := Vector2(d[0], 632 + (1.0 - up) * 314.0)
		_dancer(k, foot, d[1], -1, (beat + i * 2) % 6 if turned == 0 else 0, turned, i)
		k.cut(foot + Vector2(-64, 18), foot + Vector2(84, 11), 9, Cutter.INK, 4.0)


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


## The tune rises above the dancing rats. Each wave starts narrow inside
## the bell, opens as the note takes hold and breaks at the last beat.
static func _tune(k: Cutter, bell: Vector2, t: float, f: int) -> void:
	var out: float = k.pose(t, 0.75, [0.15, 0.42, 0.72, 0.92, 1.0])
	for i in 6:
		var line := []
		for q in 23:
			var u := q / 22.0 * out
			var far := u * (k.half + 360.0)
			var wave := sin(13.0 * u - 0.75 * f + i * 0.49)
			var rise := (395 + i * 41.0) * (1.0 - pow(1.0 - u, 4.0))
			line.append(bell + Vector2(far, -rise + (6.0 + 38.0 * u) * wave))
		k.band(line, [2.0, 7.0 + 9.0 * k.roll(i, 2.0), 9.0 + 16.0 * k.roll(i, 5.0), 0.0], Cutter.FOE if i == 2 or i == 5 else Cutter.WHITE)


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
