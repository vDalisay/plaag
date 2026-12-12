extends RefCounted
## The Executioner: a mountain of back comes up with the axe, it falls, and the page
## is in two with his ink standing in the split. Then the halves go.

const Print := preload("res://scripts/modes/endless/announce/executioner_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const HIT := 2.5
const SPLIT := [-74.0, -40.0, -96.0, -52.0, -88.0, -30.0, -70.0, -22.0, -64.0, -38.0, -80.0, -46.0]


static func draw(k: Cutter, t: float, f: int) -> void:
	_fall(k, t)
	if t < 0.25:
		return
	if t >= HIT and t < HIT + 0.083:
		_blow(k)
		return
	var up: float = k.pose(t, 0.33, [489.0, 334.0, 167.0, 51.0, -16.0, 5.0, 0.0])
	var breath := sin(t * 4.6)
	var heave: float = k.pose(t, 2.0, [0.0, 0.11, 0.37, 0.68, 0.96, 1.0, -0.46])
	var sink := -heave * 19.0 if t < HIT else 122.0
	k.rays(Vector2(0, 470), 364.0, 1080.0, 37, 9.0 + (f / 3) % 2 * 0.02, Cutter.WHITE, -0.36, PI + 0.24, 0.66)
	k.bust(up + sink, 36.0, breath)
	k.impression(Print.BODY)
	k.impression(Print.HOOD, Vector2(144, 200), 0.042 * breath - heave * 0.16, Vector2(0, breath * 3.0 + heave * 9.0))
	if t < HIT:
		k.impression(Print.AXE, Vector2(60, 222), 0.018 * breath - heave * 0.25, Vector2(-heave * 24.0, -heave * 31.0))
		# The edge glints as he takes the weight.
		if t > 2.17:
			k.cut(Vector2(-25, 52), Vector2(-46, 109), 3.6, Cutter.WHITE, -8.0)
	k.end_bust()
	if t >= HIT:
		_axe(k, Vector2(-66, 282), -8.0, 1.29)
		var fly: float = k.pose(t, HIT + 0.083, [0.48, 0.78, 0.95, 1.0])
		for i in 12:
			var dir := Vector2.from_angle(lerpf(-3.3, 0.22, (i + 0.61 * k.roll(i, 5.0)) / 12))
			var at := Vector2(-60, 601) + dir * fly * (234 + 231 * k.roll(i, 4))
			k.wedge(at, at + dir * (50 + 86 * k.roll(i, 9)), 9 + 12 * k.roll(i, 7))
	if t >= 1.5:
		k.name_at(Vector2(0, 114), k.pose(t, 1.5, [120.0, 98.0, 104.0]))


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
static func _axe(k: Cutter, at: Vector2, turn: float, size: float) -> void:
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


static func _blow(k: Cutter) -> void:
	k.sheet(Cutter.WHITE)
	k.rays(Vector2(-60, 470), 150, 1300, 44, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	_axe(k, Vector2(-40, 190), -8.0, 1.75)
	k.wedge(Vector2(-60, 560), Vector2(-90, 800), 70.0, Cutter.FOE)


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
