extends RefCounted
## The four faces of the Cherub. The beast heads part, the human face
## looks up and its sword lays open the four corners of the page.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.25
const TEAR := 2.84
const STILL := 2.5
const HEART := Vector2(-32, 312)
const INK := Cutter.INK
const BONE := Cutter.WHITE
const FIRE := Cutter.FOE


static func draw(k: Cutter, t: float, f: int) -> void:
	k.sheet(INK)
	var spread: float = k.pose(t, 0.25, [0.0, 0.04, 0.19, 0.56, 0.88, 1.07, 1.03, 1.0])
	var reveal: float = k.pose(t, 0.83, [0.0, 0.1, 0.43, 0.84, 1.04, 1.0])
	var lift: float = k.pose(t, 1.50, [0.0, 0.06, 0.32, 0.84, 1.08, 1.0])
	var beat := f / 3
	var breath := 3.0 * sin(beat * 1.23)
	var centre := HEART + Vector2(0, 52.0 * (1.0 - spread) + breath)
	if spread > 0.0:
		k.rays(centre, 159.0, 210.0 + 830.0 * spread, 33, 9.0, BONE, 0, TAU, 0.42)
	for side: float in [-1, 1]:
		_wing(k, centre, side, spread, true, beat)
		_wing(k, centre, side, spread, false, beat)
	if spread > 0.55:
		k.round(centre, 182.0, INK, 10.0, BONE, 7.0)
		k.rays(centre, 148, 176, 44, 5, FIRE)
	k.push(centre)
	_eagle(k, reveal)
	_lion(k, reveal)
	_ox(k, reveal)
	_face(k, reveal, t >= 1.5)
	k.pop()
	if t >= 1.33:
		_sword(k, centre + Vector2(250, 198), lift, beat)
	if t >= 1.83:
		k.name_at(Vector2(0, 646), k.pose(t, 1.83, [126.0, 99.0, 106.0]))


static func _wing(k: Cutter, c: Vector2, side: float, opened: float, high: bool, beat: int) -> void:
	var direction := -1.0 if high else 1.0
	var root := c + Vector2(54 * side, 12 * direction)
	k.push(root, direction * side * (1.38 - opened * (1.15 if high else 1.26)), Vector2(side, direction))
	# Three split tips, then the narrow primaries. Their sockets stay put.
	for i in range(7, -1, -1):
		var length := (510.0 if high else 437.0) - 25.0 * i
		var sway := k.roll(i, 2.0 + beat % 3) * 9.0
		k.push(Vector2(36, 8), 0.42 - 0.143 * i + 0.04 * opened)
		var tip := Vector2(length, -31.0 - sway)
		k.mass([Vector2(-58,-26), Vector2(length * 0.48,-55), tip,
				tip + Vector2(-85,22), tip + Vector2(-58,27), Vector2(length * 0.55,24), Vector2(26,52)], INK, 4)
		k.cut(Vector2(22,4), tip - Vector2(30,0), 9 + i, BONE, -20)
		k.wedge(Vector2(length * 0.6, -10), tip - Vector2(12, -1), 13, FIRE)
		for j in 4:
			var x := length * (0.32 + j * 0.08)
			k.wedge(Vector2(x,-18), Vector2(x + 43,-40), 6, BONE)
		k.pop()
	k.pop()


static func _eagle(k: Cutter, out: float) -> void:
	k.push(Vector2(6, -76 - 94 * out), -0.07)
	k.path("M-91 70L-76 6 -105 14 -64 -34 -80 -36Q-5 -104 57 -50L84 -27 65 47 94 76 8 51 -43 80 -24 45Z", INK, 6)
	k.path("M-80 -16Q-35 -70 41 -52L66 -35 7 -39 -37 -14 -18 -34Z M-51 -4L-74 55 -41 19 -46 37 -17 -16Z", BONE)
	k.path("M17 -26Q115 -36 84 27L68 6 22 17 -8 6Z", BONE, 5, INK)
	k.path("M16 -18L50 -23 31 -12Z M-28 -29L6 -24 -8 -7Z", FIRE)
	k.round(Vector2(-9,-20), 4, INK)
	k.pop()


static func _lion(k: Cutter, out: float) -> void:
	k.push(Vector2(-34 - 105 * out, 16), -0.16 * out)
	k.path("M83 112L39 98 18 153 -4 114 -60 164 -45 97 -108 109 -82 65 -122 77 -91 0 -130 -69 -78 -64 -95 -111 -41 -88 0 -128 41 -91 76 -96 94 -41Z", INK, 7)
	k.path("M-94 -54L-52 -47 -68 -85 -27 -50 24 -90 6 -37 32 1 4 51 -42 80 -65 41 -102 26 -68 -14Z", BONE)
	k.path("M-98 5L-67 -3 -79 23Z M-73 -30L-25 -35 -42 -9Z M-74 33Q-47 41 -28 15L-41 64Z", INK)
	k.path("M-62 -28L-41 -27 -51 -18Z M-122 65L-80 51 -94 71Z", FIRE)
	k.path("M-62 38L-54 42 -52 63Z M-40 32L-34 25 -40 52Z M-31 86L4 69 -46 137Z M-71 85L-90 98 -66 66Z", BONE)
	for i in 5:
		k.cut(Vector2(-54,14 + i*4), Vector2(-125-i*4,11+i*8), 2.8, INK if i % 2 else BONE)
	k.pop()


static func _ox(k: Cutter, out: float) -> void:
	k.push(Vector2(24 + 118 * out, 18), 0.14 * out)
	k.path("M-88 -61L33 -80 62 -47 57 -7 92 44 91 77 63 94 -22 77 -58 131 -85 71Z", INK, 6)
	k.path("M-4 -46Q94 -62 92 -165Q145 -53 9 -21Z M-40 -41Q-90 -99 -53 -137Q-64 -88 -13 -61Z", BONE, 7, INK)
	k.path("M-2 -17L55 -20 43 -5 4 7Z M-17 20L40 52 -21 44Z M44 44Q98 31 84 72L50 81 20 57Z M-29 65L-56 105 -63 48Z", BONE)
	k.path("M56 59L67 47 76 51 77 63 70 56Z M-8 -14L26 -11 8 -1Z", INK)
	k.round(Vector2(17,-9), 6, FIRE)
	k.band(k.through([Vector2(45,63),Vector2(33,94),Vector2(54,116),Vector2(77,102),Vector2(78,74)]), [8,12,9], FIRE, 3, INK)
	k.pop()


static func _face(k: Cutter, out: float, awake: bool) -> void:
	k.push(Vector2(0, 84 - 57 * out))
	k.path("M-88 -31C-87 -141 84 -148 92 -29L77 46Q54 114 0 124Q-51 108 -77 54Z", BONE, 10, INK)
	k.path("M-94 -6Q-116 -130 0 -133Q126 -119 93 -10L70 -47 66 -32 38 -71 10 -59 -22 -74 -55 -36 -55 -58Z", INK, 5)
	for side: float in [-1,1]:
		k.push(Vector2.ZERO, 0, Vector2(side,1))
		k.path("M6 -12L36 -28 64 -21 37 -18Z M62 12L47 77 67 34Z", INK)
		if awake:
			k.path("M9 2Q35 -14 59 -4Q32 26 9 2Z", INK)
			k.round(Vector2(32,3), 8, FIRE)
			k.wedge(Vector2(34,12), Vector2(39,77), 7, FIRE)
		else:
			k.path("M10 1Q37 17 64 -3Q37 28 10 1Z", INK)
		k.pop()
	k.path("M-6 7L-10 48 10 49 1 42Z M-29 73Q-4 60 24 74L-7 77Z M-14 80L16 81 -6 86Z", INK)
	k.pop()


static func _sword(k: Cutter, grip: Vector2, swing: float, beat: int) -> void:
	k.push(grip, -1.64 + 2.1 * swing)
	k.path("M-12 63L-16 -31 -66 -39 -68 -57 -10 -54 -18 -367 0 -465 23 -359 11 -55 67 -60 71 -42 13 -34 12 60Z", BONE, 8, INK)
	k.path("M0 -433L11 -362 3 -60 -4 -70Z", INK)
	for side: float in [-1,1]:
		for i in 6:
			var a := Vector2(17 * side,-67 - 51 * i)
			var b := a + Vector2(side * (26 + k.roll(i, beat) * 29),-45)
			k.mass([a,b,a + Vector2(14 * side,-42),a + Vector2(27 * side,-91),a - Vector2(0,57)], FIRE, 3, INK)
	k.path("M-37 25L-48 -16 -37 -32 12 -23 26 -14 18 20 0 34Z", INK, 4)
	for i in 3:
		k.cut(Vector2(-38,-17+i*12),Vector2(7,-9+i*12),4)
	k.pop()


static func pieces(half: float) -> Array:
	var x := half + 32
	var c := HEART
	var a := Vector2(-x,-30)
	var b := Vector2(x,-30)
	var d := Vector2(x,750)
	var e := Vector2(-x,750)
	return [[c,a,b],[c,b,d],[c,d,e],[c,e,a]]


static func behind(_t: float) -> int:
	return -1


static func away(i: int, t: float, half: float) -> Transform2D:
	var spread := pow(Cutter.go(t, TEAR, END), 1.4)
	var d: Vector2 = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT][i]
	return Transform2D(0.0, d * spread * maxf(750, half + 180))
