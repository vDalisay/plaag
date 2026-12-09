extends RefCounted
## The Bone-Burner: the street goes up in a wall of soot and fire. He rises out of it
## in the glare of his pyre, a slumped cowl with an iron cage set back in the dark of
## it, a fistful of thigh bones burning in the hunter's ink. He hurls one at us; where
## it strikes, the page catches and burns through, the burnt middle falls out and the
## rest goes after it.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
## His head in portraits.gd: the card's, where announcements are off.
const HEAD := "bone_burner"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## Where the glare comes from behind him, where he stands and how big; how far the
## hole the bone burns has gone when the page goes.
const GLARE := Vector2(40, 330)
const AT := Vector2(40, 318)
const SIZE := 0.62
const BURNT := 150.0
## Black kept clear round him, in his own units: about 60 px at 3440 wide.
const MARGIN := 50.0
## His shoulders hunched, and his cowl slumped over them: high at the back, its peak
## folded forward over his brow and slumping off to his left.
const SHOULDERS := "M-720 660 Q-680 390 -480 270 Q-380 214 -280 220 L-140 330 L120 330 L260 214 Q360 186 470 240 Q650 350 720 660Z"
const COWL := "M-262 268 Q-292 140 -306 0 Q-320 -150 -282 -262 Q-236 -372 -130 -432 Q-30 -486 90 -482 Q220 -468 310 -396 Q384 -330 404 -240 L420 -150 L384 -190 Q370 -170 360 -130 Q380 -20 354 70 Q340 150 316 206 Q288 264 220 298 Q130 326 30 322 L-120 300Z"
## His fist, four fingers stacked round the bones, the knuckles bumped down its side.
const FIST := "M-88 -30 Q-96 -66 -60 -80 L40 -84 Q86 -86 96 -62 Q108 -48 88 -34 Q112 -20 90 -4 Q114 12 90 26 Q112 42 92 58 Q84 84 40 88 L-50 88 Q-88 80 -94 40 Q-98 6 -88 -30Z"


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_comes(k, k.pose(t, 0.0, [0.42, 0.80, 1.14]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [-16.0, 10.0, -4.0, 0.0]), k.pose(t, STRIKE + 0.083, [18.0, -11.0, 5.0, 0.0]))
	k.push(jolt)
	if t >= 0.33:
		# The glare of it, up behind him.
		k.rays(GLARE, 330.0, k.pose(t, 0.33, [700.0, 1100.0, 1400.0, 1300.0]), 34, 6.0 + b % 2 * 0.02, Cutter.WHITE, -PI - 0.2, 0.2, 0.31)
	_flames(k, k.pose(t, 0.25, [0.3, 0.62, 0.9, 1.08, 1.0]), b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_him(k, AT + Vector2(0, up), t, b)
	if t >= STRIKE + 0.083:
		_ring(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ fire
## A tongue of flame standing at `root`, bent, coming to a point.
static func _tongue_line(k: Cutter, root: Vector2, tall: float, lean: float) -> Array:
	return k.through([root, root + Vector2(lean * 0.3 - tall * 0.05, -tall * 0.34), root + Vector2(-lean * 0.15 + tall * 0.04, -tall * 0.68), root + Vector2(lean, -tall)], 6)


## Tongues across `wide`, taller in the middle: their rims first, then them, then a
## heart in the tallest.
static func _fire(k: Cutter, at: Vector2, wide: float, tall: float, n: int, seed_value: float, ink: int, heart: int, rim: float, boil: int) -> void:
	var lines := []
	var widths := []
	var tallest := 0
	var most := 0.0
	for i in n:
		var u := (i + 0.5 + 0.4 * (k.roll(i, seed_value + 3.0) - 0.5)) / n
		var h := tall * (0.42 + 0.58 * k.roll(i, seed_value)) * (1.0 - 0.6 * absf(u - 0.5))
		var lean := tall * 0.30 * (k.roll(i + 9, seed_value + boil * 0.37) - 0.5)
		var w := wide / n * (1.5 + 0.6 * k.roll(i + 4, seed_value))
		lines.append(_tongue_line(k, at + Vector2((u - 0.5) * wide, 0), h, lean))
		widths.append([w, w * 0.84, w * 0.44, 0.0])
		if h > most:
			most = h
			tallest = i
	if rim > 0.0:
		for i in n:
			var w: Array = widths[i]
			k.band(lines[i], [w[0] + rim * 2.0, w[1] + rim * 2.0, w[2] + rim * 2.0, rim * 1.6], Cutter.INK)
	for i in n:
		k.band(lines[i], widths[i], ink)
	if heart >= 0:
		var line: Array = lines[tallest]
		var w2: Array = widths[tallest]
		k.band(k.through([line[0], k.along(line, 0.3), k.along(line, 0.58)], 5), [w2[0] * 0.5, w2[0] * 0.34, 0.0], heart)


## His pyre, low along the street behind him: short tongues hollowed to a lit edge,
## tallest out at the corners and kept down under the name, so the dark round him
## stays his.
static func _flames(k: Cutter, far: float, b: int) -> void:
	var n := ceili((k.half + 80.0) * 2.0 / 76.0)
	for i in n:
		var x := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.5 + 0.5 * (k.roll(i, 3.0) - 0.5)) / n)
		var out := smoothstep(400.0, 800.0, absf(x))
		var tall := lerpf(110.0, 310.0, out) * (0.72 + 0.28 * k.roll(i, 5.0)) * (1.0 if i % 2 else 0.8) * far
		var side := 1.0 if x >= 0.0 else -1.0
		var lean := side * 80.0 * out + 50.0 * (k.roll(i, 7.0 + b % 2) - 0.5)
		var sway := (20.0 + 18.0 * k.roll(i, 9.0)) * (1.0 if k.roll(i, 4.0 + b % 2) > 0.5 else -1.0)
		var root := Vector2(x, 790.0)
		var line := k.through([root, root + Vector2(lean * 0.2 + sway, -tall * 0.36), root + Vector2(lean * 0.55 - sway * 0.8, -tall * 0.7), root + Vector2(lean, -tall)], 6)
		var w := (66.0 + 30.0 * k.roll(i, 2.0)) * minf(far, 1.0)
		k.band(line, [w * 0.8, w, w * 0.92, w * 0.66, w * 0.34, 0.0], Cutter.WHITE, 6.0, Cutter.INK)
		# A black tongue inside, off to one side: only a lit edge is left of it.
		var aside := 0.07 if sway > 0.0 else -0.07
		var inner := []
		for j in 6:
			var v := j / 5.0 * 0.84
			inner.append(k.along(line, v) + k.way(line, v).orthogonal() * w * aside * (1.0 - v))
		k.band(inner, [w * 0.56, w * 0.69, w * 0.6, w * 0.39, w * 0.15, 0.0], Cutter.INK)


## It comes up from under the street: soot, its top edge fire.
static func _comes(k: Cutter, rise: float, f: int) -> void:
	var edge := 770.0 - 830.0 * rise
	var ring := [Vector2(k.half + 60, 820), Vector2(-k.half - 60, 820)]
	var n := 17
	var tips := []
	for i in n:
		var x0 := lerpf(-k.half - 60, k.half + 60, float(i) / n)
		var x1 := lerpf(-k.half - 60, k.half + 60, float(i + 1) / n)
		var h := 80.0 + 130.0 * k.roll(i, 4.0 + f % 2)
		var lean := 70.0 * (k.roll(i, 6.0 + f) - 0.5)
		ring.append(Vector2(x0, edge + 20.0 * k.roll(i, 2.0)))
		ring.append(Vector2(lerpf(x0, x1, 0.3) + lean * 0.2, edge - h * 0.45))
		ring.append(Vector2(lerpf(x0, x1, 0.5) + lean, edge - h))
		ring.append(Vector2(lerpf(x0, x1, 0.62) - lean * 0.1, edge - h * 0.4))
		tips.append(Vector2(lerpf(x0, x1, 0.5), edge))
	ring.append(Vector2(k.half + 60, edge))
	k.mass(ring, Cutter.INK, 6.0, Cutter.WHITE)
	for i in tips.size():
		var p: Vector2 = tips[i]
		k.cut(p + Vector2(-10, 70), p + Vector2(8 + 20.0 * k.roll(i, 9.0), -40.0 - 50.0 * k.roll(i, 3.0)), 12.0 + 8.0 * k.roll(i, 5.0), Cutter.WHITE, 8.0)


# ------------------------------------------------------------------ bone
## A thigh bone: the ball on its neck and the knob beside it at `a`, the two knuckles
## of the knee at `e`.
static func _bone(k: Cutter, a: Vector2, e: Vector2, wide: float, ink: int, rim: float, rim_ink: int) -> void:
	var d := (e - a).normalized()
	var n := d.orthogonal()
	var w := wide * 0.5
	k.mass([a + n * w * 0.8 + d * w * 3.0, e + n * w * 0.7 - d * w * 3.4, e + n * w * 1.6 - d * w * 1.2, e + n * w * 2.0 + d * w * 0.5, e + n * w * 0.9 + d * w * 1.3, e - n * w * 0.1 + d * w * 0.4, e - n * w * 1.2 + d * w * 1.2, e - n * w * 2.0 + d * w * 0.1, e - n * w * 1.4 - d * w * 1.7, e - n * w * 0.8 - d * w * 3.6, a - n * w * 0.8 + d * w * 3.0, a - n * w * 0.9 + d * w * 1.0, a - n * w * 1.8 + d * w * 0.4, a - n * w * 2.2 - d * w * 0.7, a - n * w * 1.6 - d * w * 1.6, a - n * w * 0.6 - d * w * 1.6, a - n * w * 0.2 - d * w * 0.6, a + n * w * 0.4 + d * w * 0.4, a + n * w * 1.3 - d * w * 0.2, a + n * w * 1.6 + d * w * 1.0], ink, rim, rim_ink)


## A skull with no jaw, lit from the left: its far side one black shape.
static func _skull(k: Cutter, at: Vector2, size: float, turn: float) -> void:
	k.push(at, turn, Vector2(size, size))
	k.path("M-60 -2 Q-70 -70 -6 -80 Q58 -80 64 -18 Q68 12 52 28 L48 50 L36 58 L-30 60 L-44 48 L-46 30 Q-62 20 -60 -2Z", Cutter.WHITE, 5.0, Cutter.INK)
	k.path("M28 -78 Q66 -62 64 -18 Q68 12 52 28 L48 50 L36 58 L30 40 Q52 0 28 -78Z", Cutter.INK)
	k.path("M-48 -14 Q-32 -24 -14 -12 Q-8 6 -22 14 Q-42 16 -48 -14Z M34 -14 Q20 -22 8 -10 Q4 6 16 12 Q30 10 34 -14Z M-4 18 L-14 36 L4 36Z", Cutter.INK)
	for i in 6:
		k.cut(Vector2(-34 + i * 12, 42), Vector2(-33 + i * 12, 60), 4.0, Cutter.INK)
	k.cut(Vector2(-54, -30), Vector2(-28, -66), 6.0, Cutter.INK, -3.0)
	k.pop()


# ------------------------------------------------------------------ him
static func _him(k: Cutter, at: Vector2, t: float, b: int) -> void:
	var lit := 0
	if t >= RISE + 0.33:
		lit = k.pose(t, RISE + 0.33, [1, 2])
	k.push(at, 0.0, Vector2(SIZE, SIZE))
	# The dark kept clear round him first, so the cowl and shoulders stand off the
	# glare as one shape.
	k.path(SHOULDERS, Cutter.INK, MARGIN, Cutter.INK)
	k.path(COWL, Cutter.INK, MARGIN, Cutter.INK)
	# And between the cowl and the pole of his rake, no stub of a ray left showing.
	k.mass([Vector2(340, -150), Vector2(600, -150), Vector2(640, 200), Vector2(340, 200)], Cutter.INK)
	_rake(k)
	_bust(k)
	_grate(k, lit)
	_mantle(k)
	if t >= CATCH:
		_arm(k, t, b)
	k.pop()


## The fire-rake in his other hand, up behind his shoulder: an iron hook on a pole.
static func _rake(k: Cutter) -> void:
	var h := Vector2(560, -210)
	var haft := k.through([Vector2(760, 700), Vector2(660, 200), Vector2(586, -60), h])
	var spike := k.through([Vector2.ZERO, Vector2(-6, -110), Vector2(-16, -210)], 5)
	var hook := k.through([Vector2(-6, -60), Vector2(40, -110), Vector2(100, -118), Vector2(136, -84), Vector2(130, -36), Vector2(98, -18)], 5)
	var barb := [Vector2(124, -56), Vector2(104, -62), Vector2(84, -60)]
	var hooked := [26.0, 23.0, 21.0, 17.0, 11.0, 0.0]
	# Dark kept round it too.
	k.band(haft, [44.0 + MARGIN * 2.0, 40.0 + MARGIN * 2.0, 36.0 + MARGIN * 2.0, 34.0 + MARGIN * 2.0], Cutter.INK)
	k.push(h, 0.0, Vector2(1.4, 1.4))
	k.band(spike, [28.0, 22.0, 0.0], Cutter.INK, MARGIN / 1.4, Cutter.INK)
	k.band(hook, hooked, Cutter.INK, MARGIN / 1.4, Cutter.INK)
	k.pop()
	k.band(haft, [44.0, 40.0, 36.0, 34.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.cut(Vector2(690, 240), h + Vector2(8, 40), 9.0, Cutter.WHITE, 10.0)
	# The iron: a collar, the spike, the hook off it with a barb inside, black in a
	# line of bone.
	k.push(h, 0.0, Vector2(1.4, 1.4))
	k.band(spike, [28.0, 22.0, 0.0], Cutter.WHITE, 4.0, Cutter.WHITE)
	k.band(hook, hooked, Cutter.WHITE, 4.0, Cutter.WHITE)
	k.band(barb, [14.0, 8.0, 0.0], Cutter.WHITE, 4.0, Cutter.WHITE)
	k.band(spike, [28.0, 22.0, 0.0], Cutter.INK)
	k.band(hook, hooked, Cutter.INK)
	k.band(barb, [14.0, 8.0, 0.0], Cutter.INK)
	k.band([Vector2(-4, 34), Vector2(-2, 0)], [50.0, 50.0], Cutter.INK, 4.0, Cutter.WHITE)
	k.cut(Vector2(-22, 24), Vector2(22, 20), 7.0, Cutter.WHITE)
	k.cut(Vector2(-14, -20), Vector2(-20, -184), 6.0, Cutter.WHITE, 3.0)
	k.band(k.through([Vector2(8, -92), Vector2(50, -128), Vector2(108, -132), Vector2(146, -94)], 5), [0.0, 6.0, 7.0, 0.0], Cutter.WHITE)
	k.pop()


## The cowl sunk between his shoulders and slumped forward: soot, lit along its crown
## from the fire behind, its peak folded over and hanging; the face a deep black hole
## in it, its lip one thick edge of bone, fullest where the light is.
static func _bust(k: Cutter) -> void:
	k.path(SHOULDERS, Cutter.INK)
	k.path(COWL, Cutter.INK)
	# Its outline lit from behind all the way round, up the back, over the crown and
	# out along the peak to its point; broken twice where it is burnt.
	k.band(k.through([Vector2(-300, 120), Vector2(-312, -20), Vector2(-306, -170), Vector2(-268, -290), Vector2(-196, -386)], 6), [0.0, 10.0, 14.0, 15.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-168, -410), Vector2(-80, -462), Vector2(30, -486), Vector2(140, -478), Vector2(226, -448)], 6), [0.0, 15.0, 15.0, 13.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(244, -440), Vector2(320, -386), Vector2(380, -310), Vector2(408, -230), Vector2(420, -150)], 6), [0.0, 12.0, 11.0, 9.0, 3.0], Cutter.WHITE)
	# The peak folded forward over his brow and hanging off to his left: its edge cut
	# clean where it lies over the cowl, down to the point.
	k.band(k.through([Vector2(-150, -380), Vector2(-40, -350), Vector2(110, -310), Vector2(260, -250), Vector2(366, -196), Vector2(418, -152)], 6), [0.0, 9.0, 12.0, 12.0, 8.0, 3.0], Cutter.WHITE)
	# Under the point the cowl goes on down his side, a little light on it.
	k.band(k.through([Vector2(370, -150), Vector2(366, -40), Vector2(372, 40), Vector2(356, 110)], 4), [0.0, 8.0, 7.0, 0.0], Cutter.WHITE)
	# Two short creases down the cheek turned from us.
	k.cut(Vector2(206, -170), Vector2(240, -50), 9.0, Cutter.WHITE, 8.0)
	k.cut(Vector2(226, 70), Vector2(250, 180), 6.0, Cutter.WHITE, 5.0)
	# The lip round the face: high on the near side, pressed lower and flatter on the
	# far side where the fold hangs over his brow, the near edge swelling with the
	# light on it; the two meet in a point at his throat, just above the chain.
	var far_lip := k.through([Vector2(-96, -254), Vector2(-40, -240), Vector2(18, -222), Vector2(64, -196), Vector2(88, -138), Vector2(94, -50), Vector2(86, 40), Vector2(66, 124), Vector2(24, 192), Vector2(-56, 242)], 3)
	k.band(far_lip, [4.0, 14.0, 18.0, 22.0, 24.0, 24.0, 22.0, 18.0, 12.0, 2.0], Cutter.WHITE, 6.0, Cutter.INK)
	var near_lip := k.through([Vector2(-96, -254), Vector2(-164, -214), Vector2(-226, -138), Vector2(-258, -44), Vector2(-264, 34), Vector2(-250, 116), Vector2(-206, 186), Vector2(-136, 230), Vector2(-56, 242)], 3)
	k.band(near_lip, [4.0, 30.0, 42.0, 50.0, 54.0, 50.0, 40.0, 24.0, 2.0], Cutter.WHITE, 6.0, Cutter.INK)
	# Shoulders: the soot on them lit in long knives from the fire behind.
	k.cut(Vector2(-660, 470), Vector2(-430, 262), 18.0, Cutter.WHITE, 18.0)
	k.cut(Vector2(-600, 560), Vector2(-420, 340), 9.0, Cutter.WHITE, 12.0)
	k.cut(Vector2(660, 470), Vector2(420, 236), 14.0, Cutter.WHITE, -16.0)
	k.cut(Vector2(600, 560), Vector2(430, 330), 8.0, Cutter.WHITE, -10.0)


## His face is a cage of iron straps set back in the dark of the cowl, lit from his
## left by what burns in his hand: the near straps take it, the far ones are lost, and
## every end stops short of the lip, so the dark goes in behind it.
static func _grate(k: Cutter, lit: int) -> void:
	if lit == 0:
		return
	# Uprights: [across, top, bottom, width], bowed out with the round of the face.
	var straps := [[-178.0, -100.0, 118.0, 17.0], [-116.0, -156.0, 168.0, 15.0], [-52.0, -188.0, 176.0, 11.0], [10.0, -168.0, 132.0, 6.0]]
	for i in (1 if lit == 1 else straps.size()):
		var g: Array = straps[i]
		var x: float = g[0]
		var top: float = g[1]
		var bottom: float = g[2]
		var w: float = g[3]
		var bow := (x + 70.0) * 0.14
		var line := k.through([Vector2(x, top), Vector2(x + bow * 0.8, lerpf(top, bottom, 0.3)), Vector2(x + bow, lerpf(top, bottom, 0.6)), Vector2(x + bow * 0.5, bottom)], 4)
		k.band(line, [w * 0.3, w, w, w * 0.8, w * 0.5, 0.0], Cutter.WHITE)
	if lit == 1:
		return
	# Across, curving round the face, dying out into the dark on his far side.
	for g: Array in [[-74.0, -184.0, 50.0, 15.0], [62.0, -196.0, 44.0, 13.0]]:
		var y: float = g[0]
		var a: float = g[1]
		var e: float = g[2]
		var w: float = g[3]
		var line := k.through([Vector2(a, y + 10.0), Vector2(lerpf(a, e, 0.35), y), Vector2(lerpf(a, e, 0.7), y + 2.0), Vector2(e, y + 14.0)], 4)
		k.band(line, [w * 0.4, w, w * 0.9, w * 0.6, w * 0.3, 0.0], Cutter.WHITE)
	# Rivets where they cross, on the lit side.
	for p: Vector2 in [Vector2(-181, -66), Vector2(-189, 70), Vector2(-121, -72)]:
		k.round(p, 10.0, Cutter.WHITE, 5.0, Cutter.INK, p.x, 1.0, 8)
	# What looks out through it.
	k.cut(Vector2(-166, -22), Vector2(-138, -26), 10.0, Cutter.WHITE, -2.0)
	k.cut(Vector2(-36, -24), Vector2(-12, -28), 6.0, Cutter.WHITE, -1.0)


## His mantle: a chain over his shoulders, and on it what he took from the pits.
static func _mantle(k: Cutter) -> void:
	var chain := k.through([Vector2(-600, 350), Vector2(-400, 244), Vector2(-210, 258), Vector2(-50, 300), Vector2(110, 292), Vector2(290, 240), Vector2(470, 244), Vector2(620, 336)], 8)
	# [where on the chain, how long, how wide, how it hangs]: long bones, and a skull.
	var hung := [[0.09, 170.0, 30.0, 0.42], [0.2, 140.0, 28.0, -0.3], [0.32, 160.0, 28.0, 0.2], [0.45, 0.0, 0.0, -0.04], [0.57, 170.0, 30.0, 0.36], [0.68, 130.0, 26.0, -0.2], [0.8, 160.0, 28.0, -0.4], [0.91, 140.0, 26.0, 0.3]]
	for g: Array in hung:
		var at := k.along(chain, g[0])
		var turn: float = g[3]
		var down := Vector2(sin(turn), cos(turn))
		var long: float = g[1]
		var wide: float = g[2]
		if long == 0.0:
			_skull(k, at + down * 58.0, 0.86, -turn)
		else:
			_bone(k, at + down * 36.0, at + down * long, wide, Cutter.WHITE, 4.0, Cutter.INK)
			k.cut(at + down * long * 0.36 + down.orthogonal() * wide * 0.2, at + down * long * 0.8 + down.orthogonal() * wide * 0.1, wide * 0.34, Cutter.INK)
			# Tied on by a twist of wire.
			k.cut(at, at + down * 40.0, 8.0, Cutter.WHITE)
	for i in 25:
		var u := (i + 0.5) / 25.0
		k.push(k.along(chain, u), k.way(chain, u).angle() + 0.12 * (k.roll(i, 5.0) - 0.5), Vector2(0.95, 0.95))
		if i % 2:
			k.band([Vector2(-24, 0), Vector2(-10, -1), Vector2(10, 1), Vector2(24, 0)], [6.0, 11.0, 10.0, 5.0], Cutter.WHITE, 4.0, Cutter.INK)
		else:
			k.push(Vector2.ZERO, 0.0, Vector2(1.0, 0.62))
			k.round(Vector2.ZERO, 25.0, Cutter.WHITE, 6.0, Cutter.INK, i, 1.0, 11)
			k.round(Vector2(1, 0), 13.0, Cutter.INK, 0.0, Cutter.INK, i + 3.0, 0.8, 8)
			k.pop()
		k.pop()


## Where his near fist is and how the bundle in it leans, by the clock.
static func _grip(t: float) -> Array:
	if t < CATCH + 0.25:
		var up: float = Cutter.pose(t, CATCH, [480.0, 200.0, -30.0, 0.0])
		return [Vector2(-600, 20 + up), 0.0, 3]
	if t < DRAW:
		return [Vector2(-600, 20), 0.0, 3]
	if t < HURL:
		var back: Array = Cutter.pose(t, DRAW, [[Vector2(-560, -40), 0.28], [Vector2(-500, -90), 0.5]])
		return [back[0], back[1], 3]
	return [Vector2(-700, 160), -0.6, 2]


## His near arm up, the fist shut on the bones, their ends burning.
static func _arm(k: Cutter, t: float, b: int) -> void:
	var g := _grip(t)
	var fist: Vector2 = g[0]
	var lean: float = g[1]
	var count: int = g[2]
	var catch_ := 2
	if t < CATCH + 0.25:
		catch_ = k.pose(t, CATCH, [0, 1, 2])
	var elbow := Vector2(-700, 500)
	var arm := k.through([Vector2(-430, 420), elbow, fist + Vector2(0, 70)], 8)
	var dirs := []
	for i in count:
		dirs.append(Vector2.from_angle(-PI * 0.5 + [-0.42, 0.0, 0.4][i]) * [270.0, 320.0, 250.0][i])
	var tall := 100.0 if catch_ == 1 else 250.0
	var wide := 126.0 if catch_ == 2 else 64.0
	# The dark kept clear round all of it first, so it stands off the glare.
	k.band(arm, [220.0, 180.0, 150.0, 130.0], Cutter.INK, MARGIN, Cutter.INK)
	k.push(fist, lean)
	k.path(FIST, Cutter.INK, MARGIN, Cutter.INK)
	for i in count:
		var e: Vector2 = dirs[i]
		_bone(k, e.normalized() * -24.0, e, 46.0, Cutter.INK, MARGIN * 0.6, Cutter.INK)
		if catch_ >= 1:
			_fire(k, e - e.normalized() * 6.0, wide, tall * [1.0, 1.2, 0.86][i], 4, 2.0 + i + b % 2 * 0.5, Cutter.INK, -1, MARGIN * 0.6, b % 2)
	k.pop()
	# The sleeve, lit up its inner side, burnt to rags hanging off its outer.
	k.cut(elbow + Vector2(110, -30), fist + Vector2(62, 130), 12.0, Cutter.WHITE, -10.0)
	k.comb(k.through([elbow + Vector2(-50, 10), elbow.lerp(fist, 0.5) + Vector2(-66, 0), fist + Vector2(-60, 150)]), 70.0, 22.0, 6, 4.0, Cutter.INK, -0.9, 0.1, 0.95)
	k.push(fist, lean)
	# The fire stands up off their heads, behind them.
	if catch_ >= 1:
		for i in count:
			var e: Vector2 = dirs[i]
			_fire(k, e - e.normalized() * 6.0, wide, tall * [1.0, 1.2, 0.86][i], 4, 2.0 + i + b % 2 * 0.5, Cutter.FOE, Cutter.WHITE if catch_ == 2 else -1, 7.0, b % 2)
	for i in count:
		var e: Vector2 = dirs[i]
		var dir := e.normalized()
		var side := dir.orthogonal()
		# Bone where he holds it; the char creeping down from the head, split on the glow.
		_bone(k, dir * -24.0, e, 46.0, Cutter.WHITE, 6.0, Cutter.INK)
		k.cut(dir * 40.0 + side * 9.0, e * 0.62 + side * 7.0, 9.0, Cutter.INK, 4.0)
		k.cut(e * 0.7 - side * 12.0, e - dir * 26.0 - side * 4.0, 14.0, Cutter.INK, 3.0)
		if catch_ >= 1:
			k.cut(e * 0.74 - side * 11.0, e - dir * 30.0 - side * 4.0, 5.0, Cutter.FOE, 3.0)
	# A wrap of rag round the wrist, below the fist.
	k.band(k.through([Vector2(-72, 96), Vector2(0, 106), Vector2(70, 96)], 4), [26.0, 30.0, 24.0], Cutter.WHITE, 5.0, Cutter.INK)
	for i in 4:
		var x := -54.0 + i * 36.0
		k.cut(Vector2(x - 8, 84), Vector2(x + 10, 118), 6.0, Cutter.INK)
	# The fist round them: four fingers stacked, notched apart in bone at the
	# knuckles, lit along the near side.
	k.path(FIST, Cutter.INK, 5.0, Cutter.INK)
	for y: float in [-34.0, -4.0, 26.0]:
		k.cut(Vector2(90, y), Vector2(-26, y + 3.0), 8.0, Cutter.WHITE, -3.0)
	for y: float in [-48.0, -19.0, 11.0, 42.0]:
		k.cut(Vector2(98, y - 9), Vector2(103, y + 7), 6.0, Cutter.WHITE, 3.0)
	k.cut(Vector2(-88, -18), Vector2(-82, 56), 8.0, Cutter.WHITE, -6.0)
	# The thumb wrapped up over the bones in front, its back lit, the nail at its end.
	var thumb := k.through([Vector2(-96, 0), Vector2(-84, -60), Vector2(-40, -106), Vector2(20, -122), Vector2(62, -112)], 5)
	k.band(thumb, [48.0, 44.0, 38.0, 30.0, 18.0], Cutter.INK, 6.0, Cutter.INK)
	k.band(k.through([Vector2(-102, -30), Vector2(-84, -84), Vector2(-40, -128), Vector2(18, -142), Vector2(44, -138)], 5), [0.0, 10.0, 11.0, 8.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(36, -128), Vector2(64, -112), 9.0, Cutter.WHITE, 2.0)
	k.cut(Vector2(-60, -64), Vector2(-20, -92), 5.0, Cutter.WHITE, -2.0)
	k.pop()


# ------------------------------------------------------------------ the bone and the hole
## One bone, turning over, coming at us.
static func _flying(k: Cutter, t: float, f: int) -> void:
	var from := Vector2(-230, 110)
	var at: Vector2 = k.pose(t, HURL, [from, from.lerp(_hit(k.half), 0.6)])
	var size: float = k.pose(t, HURL, [0.8, 1.6])
	var turn: float = k.pose(t, HURL, [0.7, 2.2])
	# Its burning end, the fire streaming up off it whichever way it turns.
	var end := Vector2(80, 0).rotated(turn) * size
	k.push(at + end, 0.0, Vector2(size, size))
	_fire(k, Vector2(0, 10), 110.0, 170.0, 4, 7.0 + f, Cutter.FOE, Cutter.WHITE, 7.0, f % 2)
	k.pop()
	k.push(at, turn, Vector2(size, size))
	_bone(k, Vector2(-90, 0), Vector2(90, 0), 40.0, Cutter.WHITE, 6.0, Cutter.INK)
	k.cut(Vector2(-60, 8), Vector2(40, 6), 8.0, Cutter.INK, 3.0)
	k.cut(Vector2(40, -10), Vector2(80, -6), 14.0, Cutter.INK, 3.0)
	k.pop()


## It strikes: one drawing the other way round.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 150.0, 1300.0, 41, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	k.push(hit, 2.9, Vector2(2.6, 2.6))
	_bone(k, Vector2(-90, 0), Vector2(90, 0), 32.0, Cutter.INK, 0.0, Cutter.INK)
	k.pop()


## Where it struck, the page catches and burns through: a hole eaten out from the
## blow, small at first, its edge charred and curling in bone, the hunter's fire only
## along the side it eats towards, the page round it scorched black.
static func _ring(k: Cutter, t: float, b: int) -> void:
	var hit := _hit(k.half)
	var r: float = k.pose(t, STRIKE + 0.083, [55.0, 105.0, 135.0, BURNT])
	var grow := r / BURNT
	var edge := []
	var lip := []
	var scorch := []
	for i in 32:
		var p := _rag(i, r, k.half)
		var out := (p - hit).normalized()
		edge.append(p)
		lip.append(p + out * (13.0 + 9.0 * k.roll(i, 9.0 + b % 2)))
		scorch.append(p + out * (38.0 + 18.0 * k.roll(i, 11.0)))
	k.mass(scorch, Cutter.INK)
	# The fire, up off the side it eats towards.
	var toward := Vector2(0.8, -0.6)
	var lines := []
	var widths := []
	for i in 32:
		var p: Vector2 = edge[i]
		var out := (p - hit).normalized()
		var lead := out.dot(toward)
		if lead < 0.2 or (i % 2 == 1 and lead < 0.6):
			continue
		var h := (44.0 + 70.0 * k.roll(i, 5.0 + b % 2)) * lead * (0.5 + 0.5 * grow)
		var up := (out + Vector2(0, -1.2)).normalized()
		var root := p + out * 12.0
		lines.append(k.through([root, root + up * h * 0.45 + up.orthogonal() * 14.0 * (k.roll(i, 8.0 + b % 2) - 0.5), root + up * h], 4))
		var w := (26.0 + 18.0 * k.roll(i, 3.0)) * (0.6 + 0.4 * grow)
		widths.append([w, w * 0.78, 0.0])
	for i in lines.size():
		var w: Array = widths[i]
		k.band(lines[i], [w[0] + 12.0, w[1] + 12.0, 10.0], Cutter.INK)
	for i in lines.size():
		k.band(lines[i], widths[i], Cutter.FOE)
	for i in lines.size():
		var line: Array = lines[i]
		var w: Array = widths[i]
		k.band(k.through([line[0], k.along(line, 0.4)], 3), [w[0] * 0.42, 0.0], Cutter.WHITE)
	# The charred edge, in bone, and the hole in it.
	k.mass(lip, Cutter.WHITE)
	k.mass(edge, Cutter.INK)
	for i in 32:
		var p: Vector2 = lip[i]
		var out := (p - hit).normalized()
		var curl := out.orthogonal() * (1.0 if i % 2 else -1.0)
		var luck := k.roll(i, 13.0 + b % 2)
		if luck > 0.62:
			# A curl of it lifting off.
			k.band(k.through([p - out * 4.0, p + out * 10.0 + curl * 6.0, p + out * 16.0 + curl * 18.0, p + out * 8.0 + curl * 26.0], 4), [10.0, 9.0, 7.0, 0.0], Cutter.WHITE)
		elif luck < 0.3:
			# Char bitten into it.
			k.cut(p - out * 22.0, p + out * 3.0, 7.0, Cutter.INK)


# ------------------------------------------------------------------ how it goes
## Where the bone strikes: off his shoulder, clear of his face and the rake's hook.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(500.0, half - 190.0), 370.0)


## The edge of the hole it burns, `r` across, ragged; the same edge cuts the page.
static func _rag(i: int, r: float, half: float) -> Vector2:
	var a := TAU * i / 32.0
	return _hit(half) + Vector2(cos(a), sin(a)) * r * (0.84 + 0.3 * Cutter.roll(i, 4.0))


## The hole that burnt through, and the rest of the page in eight around it.
static func pieces(half: float) -> Array:
	var hit := _hit(half)
	var disc := []
	for i in 32:
		disc.append(_rag(i, BURNT, half))
	var out := [disc]
	var far := half * 2.0 + 900.0
	for s in 8:
		var ring := []
		for q in 5:
			ring.append(_rag((s * 4 + q) % 32, BURNT, half))
		for q in 3:
			var a := TAU * (s * 4 + 4 - q * 2) / 32.0
			ring.append(hit + Vector2(cos(a), sin(a)) * far)
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## The burnt middle drops through first, gone in two drawings, and the street shows
## in the ring of fire; a drawing later the rest is thrown off it.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i == 0:
		return Transform2D(0.9 * u, Vector2.ONE * maxf(0.02, 1.0 - u * 1.8), 0.0, Vector2(0, 420.0 * u * u))
	var v := maxf(0.0, u - 0.2) / 0.8
	var a := TAU * ((i - 1) * 4 + 2) / 32.0
	return Transform2D((0.16 if i % 2 else -0.12) * v, Vector2(cos(a), sin(a)) * (half + 400.0) * v * v)
