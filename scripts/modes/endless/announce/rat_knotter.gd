extends RefCounted
## The Gaoler (id rat_knotter, his old name). A weight drops down the page and the dark comes
## after it; he rises in it, a hooded giant filling the page, bare-chested, his keys in one fist
## and a studded ball on a chain shackled to the other, swinging. He winds it back over his
## shoulder and brings it down on us: the page caves in round the ball and falls in shards.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "rat_knotter"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.33
const WIND := 2.17
const HIT := 2.5
## His hood's middle at rest; from there, the fist with the shackle, and the ball at rest.
const HOOD := Vector2(-20, 392)
const FIST := Vector2(400, 250)
const BALL := Vector2(476, -80)
const BALL_R := 108.0
## Where the ball lands on the page, and how many shards the page breaks in round it.
const BLOW := Vector2(90, 566)
const SHARDS := 7
## The ball wound back over his shoulder, a drawing at a time.
const WOUND := [Vector2(476, -80), Vector2(560, -170), Vector2(500, -260), Vector2(360, -300)]

const HOOD_PATH := "M-150 150 Q-172 40 -152 -60 Q-138 -140 -84 -176 Q-82 -206 -120 -224 Q-40 -232 8 -196 Q50 -192 92 -170 Q164 -132 172 -30 Q180 70 152 150 L140 204 L118 172 L96 186 L60 176 L30 220 L4 180 L-40 188 L-74 174 L-96 212 L-122 170Z"
## The hood's lit side, and the light on its crown.
const HOOD_LIT := "M34 -186 Q124 -170 164 -90 Q186 0 164 120 L150 160 L126 150 Q112 110 116 60 Q120 0 104 -40 Q84 -96 50 -130 Q36 -150 34 -186Z"
const CROWN_LIT := "M-112 -220 Q-44 -226 4 -194 Q-30 -186 -62 -196 Q-80 -212 -112 -220Z"
const BODY := "M-150 110 Q-300 140 -450 196 Q-590 256 -660 380 L-660 600 L660 600 L660 380 Q590 256 450 196 Q300 140 150 110Z"
## The lit top of his left shoulder (our right), across the trapezius to the deltoid.
const SHOULDER_LIT := "M168 132 Q320 158 462 212 Q566 262 616 356 Q556 304 452 272 Q330 230 186 194Z"
const FIST_PATH := "M-50 -30 Q-30 -58 10 -56 Q50 -52 58 -18 Q62 22 40 46 Q0 62 -40 48 Q-62 22 -50 -30Z"
## The light on a fist's knuckles, the gaps between its fingers cut back into it.
const KNUCKLES := "M-46 -30 Q-28 -54 10 -52 Q46 -48 54 -20 L40 -14 Q30 -34 8 -36 Q-22 -36 -36 -20Z"
## The light cut on him, by a lantern off our right: [from, to, width, bow].
const LIGHT := [[200, 210, 430, 290, 8.0, -10.0], [250, 240, 400, 300, 5.0, -6.0], [470, 280, 600, 420, 10.0, -8.0], [500, 330, 590, 470, 5.0, -5.0],
		[-180, 140, -420, 222, 6.0, 10.0], [-440, 230, -580, 380, 4.0, 6.0], [-260, 190, -380, 240, 3.0, 4.0], [150, 160, 180, 196, 4.0, 0.0]]
## His bare chest: the pecs' undersides, the breastbone, ribs, a branded scar: [from, to, width, bow].
const CHEST := [[30, 318, 250, 296, 12.0, 28.0], [-230, 300, -40, 320, 5.0, 24.0], [6, 250, 12, 380, 4.0, 2.0],
		[250, 360, 300, 400, 7.0, -6.0], [240, 404, 292, 434, 5.0, -5.0], [230, 444, 270, 468, 4.0, -4.0], [-262, 370, -220, 400, 3.0, 5.0],
		[-150, 240, 120, 360, 7.0, -12.0], [60, 230, 200, 250, 6.0, -6.0], [120, 330, 200, 330, 4.0, 8.0]]
## The punched stitches round the eye-holes: [from, to].
const STITCHES := [[-94, -24, -100, -34], [-70, -24, -70, -36], [-46, -14, -40, -26], [-30, 22, -26, 32], [-60, 20, -60, 30], [-86, 8, -94, 16],
		[110, -28, 116, -38], [84, -30, 84, -42], [58, -16, 52, -28], [46, 24, 42, 34], [76, 20, 78, 32], [102, 6, 112, 12]]
## The leather's seams and creases down the hood: [from, to, width, bow].
const SEAMS := [[-90, -150, -128, 40, 5.0, 8.0], [-132, -20, -140, 120, 4.0, 4.0], [100, 60, 132, 140, 4.0, -3.0],
		[-110, 60, -80, 140, 3.0, -4.0], [-84, -176, -40, -160, 4.0, 4.0], [-20, 100, 20, 150, 3.0, 3.0]]

static func draw(k: Cutter, t: float, f: int) -> void:
	var b := floori(f / 3.0)
	if t < 0.25:
		_comes(k, k.pose(t, 0.0, [0.34, 0.72, 1.06]), b)
		return
	if t >= HIT and t < HIT + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= HIT + 0.083:
		jolt = Vector2(k.pose(t, HIT + 0.083, [-10.0, 8.0, -3.0, 0.0]), k.pose(t, HIT + 0.083, [26.0, -14.0, 6.0, 0.0]))
	k.push(jolt)
	var up: float = k.pose(t, RISE, [520.0, 340.0, 170.0, 54.0, -18.0, 6.0, 0.0])
	var ball: Vector2 = BALL + Vector2(30.0 * sin(t * 3.0), 16.0 * cos(t * 6.0))
	var size := 1.0
	if t >= WIND:
		ball = k.pose(t, WIND, WOUND)
	if t >= HIT:
		ball = BLOW - HOOD - Vector2(0, up)
		size = 1.4
	k.rays(Vector2(HOOD.x, HOOD.y + 20.0 + up), 340.0, 1080.0, 33, 7.0 + b % 2 * 0.02, Cutter.WHITE, -0.30, PI + 0.24, 0.62)
	k.push(HOOD + Vector2(0, up))
	gaoler(k, ball, size, b)
	k.pop()
	if t >= HIT + 0.083:
		_cracks(k, t, b)
	k.pop()
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


## A weight drops down the page on its chain, and the dark pours down after it.
static func _comes(k: Cutter, down: float, b: int) -> void:
	var edge := -60.0 + 840.0 * down
	var ring := [Vector2(-k.half - 40, -60), Vector2(k.half + 40, -60)]
	for i in 23:
		var x := lerpf(k.half + 40, -k.half - 40, i / 22.0)
		ring.append(Vector2(x, edge - 60.0 * k.roll(i, 3.0 + b % 2) - 30.0 * sin(i * 1.9)))
	k.mass(ring, Cutter.INK, 6.0, Cutter.WHITE)
	var at := Vector2(BLOW.x, edge + 30.0)
	k.band([Vector2(at.x, -60), at], [12.0, 12.0], Cutter.INK, 3.0, Cutter.WHITE)
	ball(k, at, 70.0, b)


# ------------------------------------------------------------------ him
## The Gaoler about his hood's middle, the ball at `at` (from there) drawn `size` times.
## The HUD head is cut from this (portraits.gd).
static func gaoler(k: Cutter, at: Vector2, size: float, b: int) -> void:
	k.path(BODY, Cutter.INK, 3.0, Cutter.WHITE)
	k.path(SHOULDER_LIT, Cutter.WHITE)
	for c: Array in [[230, 170, 420, 230, 5.0, -4.0], [300, 186, 520, 268, 4.0, -6.0], [470, 236, 590, 330, 4.0, -4.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK, c[5])
	for c: Array in LIGHT:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, c[5])
	# The hair of his chest, thick on the lit side, along the breastbone and under the pecs.
	for i in 18:
		var y := 236.0 + i * 11.0 + 6.0 * k.roll(i, 2.0)
		var x := 10.0 + (k.roll(i, 5.0) - 0.3) * (80.0 + i * 8.0)
		k.cut(Vector2(x, y), Vector2(x + 8.0 - 16.0 * k.roll(i, 7.0), y + 14.0 + 14.0 * k.roll(i, 3.0)), 3.0 + 2.0 * k.roll(i, 9.0), Cutter.WHITE, 2.0)
	for c: Array in CHEST:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, c[5])
	# The scar's stitches.
	for i in 6:
		var on := Vector2(-150, 240).lerp(Vector2(120, 360), (i + 0.5) / 6.0)
		k.cut(on + Vector2(-6, 12), on + Vector2(8, -10), 4.0, Cutter.WHITE)
	_keys(k, b)
	k.path(HOOD_PATH, Cutter.INK)
	# Its rim lit over the crown and down the lit side only; the dark side goes into the dark.
	k.band(k.through([Vector2(-152, -40), Vector2(-140, -136), Vector2(-90, -180), Vector2(-116, -222), Vector2(-40, -230), Vector2(8, -198), Vector2(92, -172), Vector2(164, -110), Vector2(178, -10), Vector2(166, 100), Vector2(150, 152)], 3), [0.0, 3.0, 3.0, 4.0, 4.0, 4.0, 4.0, 4.0, 4.0, 3.0, 0.0], Cutter.WHITE)
	_hood(k)
	_arm(k, at, size, b)


## His hood: leather, its lit side a plane of bone crossed by its seams, laced down the front;
## the eye-holes dark, their stitched rims caught by the light, one eye catching it.
static func _hood(k: Cutter) -> void:
	k.path(HOOD_LIT, Cutter.WHITE)
	k.path(CROWN_LIT, Cutter.WHITE)
	for c: Array in [[60, -150, 150, -60, 6.0, -6.0], [120, -60, 150, 60, 8.0, -4.0], [90, -120, 118, -10, 4.0, -3.0], [140, 70, 140, 140, 5.0, 2.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK, c[5])
	for c: Array in SEAMS:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.WHITE, c[5])
	# The lacing down the front from the crown, its crossings off true, gone at the brow.
	for i in 6:
		var y := -176.0 + i * 25.0 + 4.0 * k.roll(i, 2.0)
		var w := 9.0 + 6.0 * k.roll(i, 3.0)
		k.cut(Vector2(18 - w, y), Vector2(18 + w, y + 16.0), 4.0, Cutter.WHITE)
	k.cut(Vector2(18, -184), Vector2(22, -40), 3.0, Cutter.WHITE, -2.0)
	# The eye-holes: cut ragged, slanting down to the middle, their stitched rims of bone
	# broken where the leather folds over; black in them, one eye catching the light.
	k.path("M-98 -22 L-74 -24 L-46 -12 L-22 6 L-34 20 L-62 18 L-88 6Z", Cutter.WHITE)
	k.path("M-90 -14 L-72 -16 L-48 -4 L-32 8 L-40 13 L-62 11 L-84 2Z", Cutter.INK)
	k.path("M110 -26 L84 -28 L56 -14 L32 6 L46 22 L76 18 L102 4Z", Cutter.WHITE)
	k.path("M102 -18 L84 -20 L58 -6 L42 7 L50 15 L76 12 L96 0Z", Cutter.INK)
	k.mass([Vector2(-98, -22), Vector2(-74, -24), Vector2(-80, -17), Vector2(-92, -14)], Cutter.INK)
	for c: Array in STITCHES:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), 3.0, Cutter.INK)
	k.round(Vector2(64, 4), 4.0, Cutter.WHITE, 0.0, Cutter.WHITE, 1.0, 0.7, 7)


## A fist at `at`, turned `turn`: black, its knuckles lit.
static func fist(k: Cutter, at: Vector2, turn: float, size: float) -> void:
	k.push(at, turn, Vector2(size, size))
	k.path(FIST_PATH, Cutter.INK, 3.0, Cutter.WHITE)
	k.path(KNUCKLES, Cutter.WHITE)
	for c: Array in [[-22, -50, -18, -26], [0, -54, 2, -30], [24, -50, 22, -28]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), 6.0, Cutter.INK)
	for c: Array in [[-30, -6, 30, -2], [-20, 18, 26, 24]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), 3.0, Cutter.WHITE, 3.0)
	k.pop()


## His right fist (our left) low at the page's foot, the ring of keys hanging out of it.
static func _keys(k: Cutter, b: int) -> void:
	var at := Vector2(-390, 300)
	k.band(k.through([Vector2(-560, 600), Vector2(-470, 420), at + Vector2(0, 30)], 3), [130.0, 110.0, 80.0], Cutter.INK)
	k.cut(Vector2(-440, 520), Vector2(-400, 360), 8.0, Cutter.WHITE, -6.0)
	k.cut(Vector2(-410, 470), Vector2(-380, 380), 4.0, Cutter.WHITE, -4.0)
	fist(k, at, -0.3, 0.95)
	var ring := at + Vector2(22, 74)
	k.round(ring, 34.0, Cutter.GREY, 0.0, Cutter.GREY, 2.0, 1.0, 14)
	k.round(ring, 27.0, Cutter.INK, 0.0, Cutter.INK, 2.0, 1.0, 12)
	var swing := 0.12 * sin(b * 1.3)
	for i in 5:
		var a := PI * 0.5 + (i - 2.0) * 0.36 + swing
		var root := ring + Vector2.from_angle(a) * 30.0
		var long: float = [70.0, 54.0, 82.0, 60.0, 46.0][i]
		var tip := root + Vector2.from_angle(a) * long
		k.band([root, tip], [9.0, 7.0], Cutter.WHITE, 2.5, Cutter.INK)
		k.round(root, 9.0, Cutter.WHITE, 2.5, Cutter.INK, float(i), 1.0, 7)
		var side := Vector2.from_angle(a).orthogonal() * (1.0 if i % 2 == 0 else -1.0)
		k.mass([tip, tip - Vector2.from_angle(a) * 20.0, tip - Vector2.from_angle(a) * 16.0 + side * 16.0, tip + side * 14.0], Cutter.WHITE, 2.5, Cutter.INK)


## His left arm (our right), the shackle on its wrist, the chain out of it to the ball.
static func _arm(k: Cutter, at: Vector2, size: float, b: int) -> void:
	var elbow := Vector2(540, 470)
	k.band(k.through([Vector2(480, 250), Vector2(560, 360), elbow], 3), [150.0, 130.0, 110.0], Cutter.INK)
	k.band(k.through([elbow, Vector2(470, 360), FIST], 3), [110.0, 90.0, 74.0], Cutter.INK)
	k.cut(Vector2(590, 330), Vector2(600, 460), 9.0, Cutter.WHITE, -8.0)
	k.cut(Vector2(560, 440), Vector2(470, 320), 10.0, Cutter.WHITE, 8.0)
	k.cut(Vector2(520, 420), Vector2(450, 320), 4.0, Cutter.WHITE, 5.0)
	# The shackle: a band of grey iron, its rivets.
	var along := (Vector2(470, 360) - FIST).normalized()
	var across := along.orthogonal()
	var cuff := FIST + along * 62.0
	k.band([cuff - across * 46.0, cuff + across * 44.0], [34.0, 34.0], Cutter.GREY, 3.0, Cutter.INK)
	k.cut(cuff - across * 40.0 - along * 10.0, cuff + across * 36.0 - along * 10.0, 4.0, Cutter.WHITE)
	for i in 4:
		k.round(cuff + across * (-30.0 + i * 20.0) + along * 6.0, 4.0, Cutter.INK, 0.0, Cutter.INK, float(i), 1.0, 6)
	fist(k, FIST, 0.5, 1.0)
	chain(k, cuff + across * 40.0, at, 0.10 + 0.05 * float(size > 1.0))
	ball(k, at, BALL_R * size, b)

## A chain from `from` to `to`, its links turned alternately, sagging `sag` of its length.
static func chain(k: Cutter, from: Vector2, to: Vector2, sag: float) -> void:
	var d := from.distance_to(to)
	var mid := from.lerp(to, 0.5) + Vector2(0, d * sag)
	var line := k.through([from, mid, to], 6)
	var n := clampi(int(d / 26.0), 3, 40)
	for i in n:
		var u := (i + 0.5) / n
		var at := k.along(line, u)
		var way := k.way(line, u)
		if i % 2 == 0:
			k.band([at - way * 17.0, at + way * 17.0], [18.0, 18.0], Cutter.INK, 3.0, Cutter.WHITE)
			k.cut(at - way * 9.0, at + way * 9.0, 5.0, Cutter.INK)
		else:
			k.band([at - way * 15.0, at + way * 15.0], [7.0, 7.0], Cutter.INK, 2.5, Cutter.GREY)


## The ball: black iron, studded; the light on it a family of bone slivers round its upper
## right; its studs' points the enemy's.
static func ball(k: Cutter, at: Vector2, r: float, b: int) -> void:
	for i in 9:
		var a := TAU * (i + 0.34 * k.roll(i, 3.0)) / 9.0 + 0.2
		var root := at + Vector2.from_angle(a) * r * 0.86
		var tip := at + Vector2.from_angle(a) * r * (1.34 + 0.12 * k.roll(i, 5.0))
		var side := Vector2.from_angle(a).orthogonal() * r * 0.2
		k.mass([root - side, tip, root + side], Cutter.INK, 3.0, Cutter.WHITE)
		k.mass([tip.lerp(root - side, 0.24), tip, tip.lerp(root + side, 0.24)], Cutter.FOE)
		k.mass([root, tip.lerp(root, 0.2), root + side * 0.8], Cutter.WHITE)
	k.round(at, r, Cutter.INK, 3.0, Cutter.WHITE, 3.0, 1.0, 18)
	for i in 4:
		var a0 := -PI * 0.62 + i * 0.08
		var a1 := PI * 0.12 - i * 0.16
		var rr := r * (0.86 - i * 0.12)
		k.cut(at + Vector2.from_angle(a0) * rr, at + Vector2.from_angle(a1) * rr, r * (0.13 - i * 0.025), Cutter.WHITE, rr * 0.36)
	# The squat studs on its face, a facet of each lit.
	for s: Array in [[-0.46, -0.30], [0.08, -0.52], [0.40, 0.10], [-0.22, 0.36], [-0.62, 0.30]]:
		var c := at + Vector2(s[0], s[1]) * r
		var h := r * 0.11
		k.mass([c + Vector2(0, -h), c + Vector2(h, 0), c + Vector2(0, h) * 0.4, c], Cutter.WHITE)

# ------------------------------------------------------------------ the blow
## The ball on us: the page white, the ball black and huge in it, black rays out of it.
static func _blow(k: Cutter) -> void:
	k.sheet(Cutter.WHITE)
	k.rays(BLOW, 200.0, 1500.0, 44, 9.0, Cutter.INK, 0.0, TAU, 1.3)
	var r := BALL_R * 3.0
	for i in 11:
		var a := TAU * (i + 0.3 * k.roll(i, 3.0)) / 11.0 + 0.2
		var side := Vector2.from_angle(a).orthogonal() * r * 0.16
		k.mass([BLOW + Vector2.from_angle(a) * r * 0.9 - side, BLOW + Vector2.from_angle(a) * r * 1.36, BLOW + Vector2.from_angle(a) * r * 0.9 + side], Cutter.INK)
	k.round(BLOW, r, Cutter.INK, 0.0, Cutter.INK, 3.0, 1.0, 20)


## The page caved in round the ball: cracks out to the shards' edges, lit on one lip.
static func _cracks(k: Cutter, t: float, b: int) -> void:
	var grow: float = k.pose(t, HIT + 0.083, [0.5, 0.8, 0.95, 1.0])
	var r := BALL_R * 1.4 * 1.2
	for i in SHARDS:
		var line := []
		var ws := []
		for j in 8:
			var u := j / 7.0
			line.append(_spoke(i, r + (k.half + 400.0) * u * grow, b))
			ws.append(28.0 * (1.0 - u * 0.8) * sin(PI * minf(1.0, u * 3.0 + 0.2)))
		k.band(line, ws, Cutter.WHITE)
		var dark := []
		var thin := []
		for j in line.size():
			var p: Vector2 = line[j]
			dark.append(p + (p - BLOW).normalized().orthogonal() * 12.0)
			thin.append(float(ws[j]) * 0.6)
		k.band(dark, thin, Cutter.INK)
	# The ring of the crater's lip round the ball.
	for i in 13:
		var a := TAU * i / 13.0
		var at := BLOW + Vector2.from_angle(a) * r * (1.04 + 0.08 * k.roll(i, 2.0))
		k.cut(at, at + Vector2.from_angle(a + 0.5) * 40.0, 8.0, Cutter.WHITE, 6.0)


# ------------------------------------------------------------------ how it goes
## A point along shard `i`'s edge, `far` out from the blow, a little crooked.
static func _spoke(i: int, far: float, b: int) -> Vector2:
	var a := TAU * (i + 0.3 * Cutter.roll(i % SHARDS, 3.0)) / SHARDS + 0.4
	return BLOW + Vector2.from_angle(a + 0.06 * sin(far * 0.02 + i + b * 0.0)) * far


static func pieces(half: float) -> Array:
	var out := []
	var far := half + 700.0
	for i in SHARDS:
		var ring := [BLOW]
		for j in 6:
			ring.append(_spoke(i, far * j / 5.0, 0))
		for j in 6:
			ring.append(_spoke(i + 1, far * (5 - j) / 5.0, 0))
		out.append(ring)
	return out


static func behind(t: float) -> int:
	return Cutter.FOE if t >= HIT + 0.083 and t < TEAR else -1


static func away(i: int, t: float, half: float) -> Transform2D:
	if t < HIT + 0.083:
		return Transform2D.IDENTITY
	var d: Vector2 = (_spoke(i, 100.0, 0) + _spoke(i + 1, 100.0, 0) - BLOW * 2.0).normalized()
	if t < TEAR:
		var far: float = Cutter.pose(t, HIT + 0.083, [18.0, 9.0, 12.0, 10.0])
		return Transform2D((Cutter.roll(i, 4.0) - 0.5) * 0.03, d * far)
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D((Cutter.roll(i, 4.0) - 0.5) * 0.9 * u, d * (12.0 + half * 0.5 * u) + Vector2(0, (700.0 + 400.0 * Cutter.roll(i, 6.0)) * u * u))
