extends RefCounted
## The Bone-Burner: the street goes up in a wall of soot and fire. He rises out of it
## against his pyre, his face a grate of iron, a fistful of thigh bones burning in the
## hunter's ink. He hurls one at us; where it strikes, the page burns through in a ring,
## the ring falls out and the rest goes after it.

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
## The heart of the fire behind him, where he stands and how big, where the bone strikes.
const BURN := Vector2(30, 500)
const GLARE := Vector2(40, 330)
const AT := Vector2(40, 318)
const SIZE := 0.62
const HIT := Vector2(340, 300)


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
		k.rays(GLARE, 330.0, k.pose(t, 0.33, [700.0, 1100.0, 1400.0, 1300.0]), 34, 6.0 + b % 2 * 0.02, Cutter.WHITE, -PI - 0.2, 0.2, 0.22)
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


## His pyre burning behind him: tongues going up, tallest behind his head, leaning
## out from it, each cut off its neighbours by black, a black lick low in it and a
## spark gone off its end. The outermost first, so the middle stands in front.
static func _flames(k: Cutter, far: float, b: int) -> void:
	var n := ceili((k.half + 80.0) * 2.0 / 66.0)
	var xs := []
	for i in n:
		xs.append(lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.5 + 0.5 * (k.roll(i, 3.0) - 0.5)) / n))
	var order := []
	var lo := 0
	var hi := n - 1
	while lo <= hi:
		if absf(xs[lo] - BURN.x) > absf(xs[hi] - BURN.x):
			order.append(lo)
			lo += 1
		else:
			order.append(hi)
			hi -= 1
	for i: int in order:
		var x: float = xs[i]
		var c := minf(absf(x - BURN.x) / 820.0, 1.0)
		var tall := lerpf(1060.0, 330.0, pow(c, 0.7)) * (0.74 + 0.26 * k.roll(i, 5.0)) * (1.0 if i % 2 else 0.74) * far
		var lean := signf(x - BURN.x) * 190.0 * c + 60.0 * (k.roll(i, 7.0 + b % 2) - 0.5)
		var sway := (34.0 + 30.0 * k.roll(i, 9.0)) * (1.0 if k.roll(i, 4.0 + b % 2) > 0.5 else -1.0)
		var root := Vector2(x, 800.0)
		if absf(x - BURN.x) < 300.0:
			# Behind his head they go up off the page: no points to stand on him like horns.
			tall = maxf(tall, (770.0 + 160.0 * k.roll(i, 12.0)) * far)
		var line := k.through([root, root + Vector2(lean * 0.2 + sway, -tall * 0.36), root + Vector2(lean * 0.55 - sway * 0.8, -tall * 0.7), root + Vector2(lean, -tall)], 6)
		var w := (104.0 + 50.0 * k.roll(i, 2.0)) * minf(far, 1.0) * lerpf(1.0, 0.62, c)
		var widths := [w * 0.8, w, w * 0.92, w * 0.66, w * 0.34, 0.0]
		k.band(line, widths, Cutter.WHITE, 8.0, Cutter.INK)
		k.comb(line, 56.0 * (1.0 if k.roll(i, 11.0) > 0.5 else -1.0), 16.0, 2, 4.0 + i + b % 2, Cutter.WHITE, 1.3, 0.46, 0.74)
		# A black tongue inside it, off to one side: out from his head it hollows them
		# to a lit edge, so the fire is cut in lines and the dark keeps the page.
		var hollow := smoothstep(0.08, 0.34, c)
		var reach := lerpf(0.56, 0.84, hollow)
		var aside := lerpf(0.2, 0.07, hollow)
		var h := lerpf(0.5, 0.7, hollow)
		var inner := []
		for j in 6:
			var v := j / 5.0 * reach
			inner.append(k.along(line, v) + k.way(line, v).orthogonal() * w * (aside if sway > 0.0 else -aside) * (1.0 - v))
		k.band(inner, [w * 0.8 * h, w * 0.98 * h, w * 0.86 * h, w * 0.56 * h, w * 0.22 * h, 0.0], Cutter.INK)
		# Now and then a spark gone off the end of it.
		if k.roll(i, 6.0) > 0.55:
			var tip: Vector2 = line[line.size() - 1]
			var up := k.way(line, 1.0)
			var off := 40.0 + 60.0 * k.roll(i, 6.0 + b % 2)
			k.cut(tip + up * off, tip + up * (off + 20.0 + 14.0 * k.roll(i, 8.0)) + up.orthogonal() * 8.0, 8.0, Cutter.WHITE, 3.0)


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
	_rake(k)
	_bust(k)
	_grate(k, lit)
	_mantle(k)
	if t >= CATCH:
		_arm(k, t, b)
	k.pop()


## The fire-rake in his other hand, up behind his shoulder: an iron hook on a pole.
static func _rake(k: Cutter) -> void:
	var h := Vector2(450, -150)
	k.band(k.through([Vector2(720, 700), Vector2(570, 200), Vector2(480, -40), h]), [44.0, 40.0, 36.0, 34.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.cut(Vector2(600, 240), h + Vector2(6, 40), 9.0, Cutter.WHITE, 10.0)
	# The iron: a collar, the spike, the hook off it with a barb inside.
	k.push(h, 0.0, Vector2(1.4, 1.4))
	var spike := k.through([Vector2.ZERO, Vector2(-6, -110), Vector2(-16, -210)], 5)
	var hook := k.through([Vector2(-6, -60), Vector2(40, -110), Vector2(100, -118), Vector2(136, -84), Vector2(130, -36), Vector2(98, -18)], 5)
	var barb := [Vector2(124, -56), Vector2(104, -62), Vector2(84, -60)]
	k.band(spike, [28.0, 22.0, 0.0], Cutter.WHITE, 4.0, Cutter.WHITE)
	k.band(hook, [26.0, 23.0, 21.0, 17.0, 11.0, 0.0], Cutter.WHITE, 4.0, Cutter.WHITE)
	k.band(barb, [14.0, 8.0, 0.0], Cutter.WHITE, 4.0, Cutter.WHITE)
	k.band(spike, [28.0, 22.0, 0.0], Cutter.INK)
	k.band(hook, [26.0, 23.0, 21.0, 17.0, 11.0, 0.0], Cutter.INK)
	k.band(barb, [14.0, 8.0, 0.0], Cutter.INK)
	k.band([Vector2(-4, 34), Vector2(-2, 0)], [50.0, 50.0], Cutter.INK, 4.0, Cutter.WHITE)
	k.cut(Vector2(-22, 24), Vector2(22, 20), 7.0, Cutter.WHITE)
	k.cut(Vector2(-14, -20), Vector2(-20, -184), 6.0, Cutter.WHITE, 3.0)
	k.band(k.through([Vector2(8, -92), Vector2(50, -128), Vector2(108, -132), Vector2(146, -94)], 5), [0.0, 6.0, 7.0, 0.0], Cutter.WHITE)
	k.pop()


## The cowl sunk between his shoulders and slumped forward over the face: soot, burnt
## through where the fire behind shows, lit along its crown.
static func _bust(k: Cutter) -> void:
	k.path("M-720 660 Q-680 390 -480 270 Q-380 214 -280 220 L-140 330 L120 330 L260 214 Q360 186 470 240 Q650 350 720 660Z", Cutter.INK)
	k.path("M-250 262 Q-268 150 -280 40 Q-288 -50 -300 -140 Q-320 -236 -262 -290 L-240 -312 L-226 -292 L-206 -322 Q-90 -380 40 -368 L58 -352 L70 -372 Q200 -346 270 -244 Q330 -150 338 -30 L348 90 L372 140 L352 148 L388 200 L356 192 L362 220 L322 206 Q290 252 220 286 Q140 318 60 318 L-80 292 L-170 272Z", Cutter.INK)
	# Lit from behind along the crown, broken where it is burnt, less down the back.
	k.band(k.through([Vector2(-304, -128), Vector2(-306, -226), Vector2(-250, -296)]), [0.0, 13.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-200, -318), Vector2(-80, -370), Vector2(36, -362)]), [0.0, 16.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(74, -364), Vector2(190, -340), Vector2(268, -250), Vector2(318, -150)]), [0.0, 11.0, 7.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(326, -110), Vector2(342, 0), Vector2(352, 100)]), [0.0, 8.0, 0.0], Cutter.WHITE)
	k.comb(k.through([Vector2(-290, -230), Vector2(-160, -340), Vector2(0, -366), Vector2(150, -344), Vector2(250, -264)]), -70.0, 8.0, 4, 5.0, Cutter.WHITE, 0.3, 0.1, 0.7)
	# Folds of it, turned from the light.
	k.cut(Vector2(170, -270), Vector2(228, 200), 13.0, Cutter.WHITE, 30.0)
	k.cut(Vector2(110, -290), Vector2(130, 120), 7.0, Cutter.GREY, 22.0)
	k.cut(Vector2(250, -180), Vector2(300, 90), 6.0, Cutter.GREY, 16.0)
	# Shoulders: the soot on them lit in long knives from the fire behind.
	k.cut(Vector2(-660, 470), Vector2(-430, 262), 18.0, Cutter.WHITE, 18.0)
	k.cut(Vector2(-600, 560), Vector2(-420, 340), 9.0, Cutter.WHITE, 12.0)
	k.cut(Vector2(660, 470), Vector2(420, 236), 14.0, Cutter.WHITE, -16.0)
	k.cut(Vector2(600, 560), Vector2(430, 330), 8.0, Cutter.WHITE, -10.0)
	k.comb(k.through([Vector2(270, 214), Vector2(400, 220), Vector2(560, 330)]), -50.0, 7.0, 6, 3.0, Cutter.GREY, -0.4)


## His face is a grate of iron wire, deep in the cowl. The light comes up through it:
## the bars low and to the left take it, those high and to the right are lost.
static func _grate(k: Cutter, lit: int) -> void:
	# The hem round the face, one arch from chin to chin, burnt through in places:
	# lit up the near side and over the brow, broader down the far cheek.
	var hem := k.through([Vector2(-268, 230), Vector2(-288, 60), Vector2(-296, -90), Vector2(-250, -196), Vector2(-130, -236), Vector2(-20, -208), Vector2(50, -120), Vector2(72, 0), Vector2(64, 130), Vector2(30, 250)], 6)
	for run: Array in [[0.24, 0.4, 16.0], [0.43, 0.56, 11.0], [0.62, 0.9, 20.0]]:
		var part := []
		for j in 7:
			part.append(k.along(hem, lerpf(run[0], run[1], j / 6.0)))
		var w: float = run[2]
		k.band(part, [0.0, w * 0.8, w, w, w * 0.8, w * 0.5, 0.0], Cutter.WHITE)
	if lit == 0:
		return
	# The grate is shaped to a face: a rim of iron round it, bars bowed over it.
	# The grate is shaped to a face: a rim of iron round it, straps across it, lit
	# from his left by what burns in his hand and lost in the dark to his right.
	var full := lit >= 2
	if full:
		# Uprights, bowed a little to his left, thinner the further from the light.
		var ups := [[-0.56, 18.0, 1.0], [0.0, 13.0, 0.8], [0.52, 8.0, 0.5]]
		for g: Array in ups:
			var u: float = g[0]
			var line := []
			var deep := sqrt(1.0 - u * u)
			for j in 9:
				var v := lerpf(-deep, deep, j / 8.0)
				line.append(_on_mask(u - 0.08 * (1.0 - v * v), v))
			var w: float = g[1]
			var keep: float = g[2]
			var part := []
			for j in line.size():
				if j <= ceili(keep * 8.0):
					part.append(line[j])
			k.band(k.through(part, 4), [w, w * 0.94, w * 0.8, w * 0.5], Cutter.WHITE)
		# Across, sagging with the round of the face, dying out to the right.
		for v: float in [-0.3, 0.36]:
			var line := []
			var wide := sqrt(1.0 - v * v)
			for j in 9:
				var u := lerpf(-wide, wide * 0.7, j / 8.0)
				line.append(_on_mask(u, v + 0.1 * (1.0 - u * u / maxf(wide * wide, 0.01))))
			k.band(k.through(line, 4), [17.0, 15.0, 10.0, 5.0, 0.0], Cutter.WHITE)
		# Rivets where they cross, on the lit side.
		for p: Vector2 in [_on_mask(-0.58, -0.2), _on_mask(-0.58, 0.44), _on_mask(-0.04, -0.2)]:
			k.round(p, 10.0, Cutter.WHITE, 5.0, Cutter.INK, p.x, 1.0, 8)
	elif lit == 1:
		k.cut(_on_mask(-0.6, -0.6), _on_mask(-0.6, 0.6), 10.0, Cutter.WHITE)
	# The rim, black iron, lit down its near side.
	var rim := []
	for i in 29:
		var a := TAU * i / 28.0
		rim.append(_on_mask(cos(a), sin(a)))
	k.band(rim, [26.0, 26.0], Cutter.INK)
	var lit_rim := []
	for i in 12:
		var a := lerpf(PI * 0.62, PI * 1.42, i / 11.0)
		lit_rim.append(_on_mask(cos(a) * 1.04, sin(a) * 1.03))
	k.band(lit_rim, [0.0, 12.0, 16.0, 14.0, 9.0, 0.0], Cutter.WHITE)
	if full:
		# What looks out through it.
		k.cut(Vector2(-184, -40), Vector2(-148, -48), 11.0, Cutter.WHITE, -2.0)
		k.cut(Vector2(-70, -54), Vector2(-50, -56), 6.0, Cutter.WHITE, -1.0)


## A place on his grate: (-1..1, -1..1) across and down it, round at the brow,
## narrowing to the chin.
static func _on_mask(u: float, v: float) -> Vector2:
	var down := 214.0 if v > 0.0 else 186.0
	return Vector2(-116.0 + u * 160.0 * (1.0 - 0.2 * maxf(v, 0.0)), 30.0 + v * down)


## His mantle: a chain over his shoulders, and on it what he took from the pits.
static func _mantle(k: Cutter) -> void:
	var chain := k.through([Vector2(-600, 360), Vector2(-400, 250), Vector2(-210, 280), Vector2(-50, 340), Vector2(110, 330), Vector2(290, 250), Vector2(470, 250), Vector2(620, 340)], 8)
	# [where on the chain, how long, how wide, how it hangs]: long bones, jaws, a skull.
	var hung := [[0.09, 190.0, 30.0, 0.42], [0.2, 160.0, 28.0, -0.3], [0.32, 180.0, 28.0, 0.2], [0.45, 0.0, 0.0, -0.04], [0.57, 200.0, 30.0, 0.36], [0.68, 150.0, 26.0, -0.2], [0.8, 180.0, 28.0, -0.4], [0.91, 150.0, 26.0, 0.3]]
	for g: Array in hung:
		var at := k.along(chain, g[0])
		var turn: float = g[3]
		var down := Vector2(sin(turn), cos(turn))
		var long: float = g[1]
		var wide: float = g[2]
		if long == 0.0 and wide == 0.0:
			_skull(k, at + down * 70.0, 0.86, -turn)
		elif long == 0.0:
			# A jaw, hung by its hinge.
			k.push(at + down * 40.0, -turn, Vector2(1.1, 1.1))
			k.path("M-44 -34 L-30 -36 L-26 4 Q0 30 26 4 L30 -36 L44 -34 L40 10 Q0 62 -40 10Z", Cutter.WHITE, 4.0, Cutter.INK)
			k.path("M30 -36 L44 -34 L40 10 Q20 40 0 44 Q24 24 30 -36Z", Cutter.INK)
			for i in 5:
				k.cut(Vector2(-22 + i * 11, 4 + absf(i - 2) * -3.0), Vector2(-20 + i * 11, 18 - absf(i - 2) * 4.0), 5.0, Cutter.INK)
			k.pop()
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
	k.band(arm, [220.0, 180.0, 150.0, 130.0], Cutter.INK)
	# The sleeve, lit up its inner side, burnt to rags hanging off its outer.
	k.cut(elbow + Vector2(110, -30), fist + Vector2(62, 120), 12.0, Cutter.WHITE, -10.0)
	k.comb(k.through([elbow + Vector2(-50, 10), elbow.lerp(fist, 0.5) + Vector2(-66, 0), fist + Vector2(-60, 150)]), 70.0, 22.0, 6, 4.0, Cutter.INK, -0.9, 0.1, 0.95)
	k.push(fist, lean)
	var dirs := []
	for i in count:
		dirs.append(Vector2.from_angle(-PI * 0.5 + [-0.42, 0.0, 0.4][i]) * [270.0, 320.0, 250.0][i])
	# The fire stands up off their heads, behind them.
	if catch_ >= 1:
		var tall := 100.0 if catch_ == 1 else 250.0
		for i in count:
			var e: Vector2 = dirs[i]
			_fire(k, e - e.normalized() * 6.0, 126.0 if catch_ == 2 else 64.0, tall * [1.0, 1.2, 0.86][i], 4, 2.0 + i + b % 2 * 0.5, Cutter.FOE, Cutter.WHITE if catch_ == 2 else -1, 7.0, b % 2)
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
	# The fist round them: four fingers over, the thumb across, lit along their tops.
	k.path("M-86 -4 Q-90 -44 -72 -62 Q-62 -74 -46 -68 L-38 -62 Q-28 -80 -6 -76 L2 -66 Q14 -82 36 -76 L42 -64 Q54 -74 70 -64 Q90 -50 90 -10 L84 46 Q44 82 -36 80 Q-80 70 -86 -4Z", Cutter.INK, 5.0, Cutter.INK)
	var tops := [Vector2(-58, -70), Vector2(-18, -77), Vector2(22, -78), Vector2(58, -67)]
	for i in 4:
		var top: Vector2 = tops[i]
		k.cut(top + Vector2(-13, 9), top + Vector2(11, 7), 8.0, Cutter.WHITE, -3.0)
		if i > 0:
			k.cut(Vector2(top.x - 20, -58), Vector2(top.x - 22, -22), 5.0, Cutter.GREY)
	k.cut(Vector2(-80, -36), Vector2(-72, 44), 9.0, Cutter.WHITE, -6.0)
	k.cut(Vector2(-78, -12), Vector2(-4, -2), 8.0, Cutter.WHITE, -4.0)
	k.pop()


# ------------------------------------------------------------------ the bone and the ring
## One bone, turning over, coming at us.
static func _flying(k: Cutter, t: float, f: int) -> void:
	var at: Vector2 = k.pose(t, HURL, [Vector2(-230, 110), Vector2(110, 190)])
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
	k.sheet(Cutter.WHITE)
	k.rays(HIT, 150.0, 1300.0, 41, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	k.push(HIT, 2.9, Vector2(2.6, 2.6))
	_bone(k, Vector2(-90, 0), Vector2(90, 0), 32.0, Cutter.INK, 0.0, Cutter.INK)
	k.pop()


## Where it struck, the page burns in a ring.
static func _ring(k: Cutter, t: float, b: int) -> void:
	var r: float = k.pose(t, STRIKE + 0.083, [170.0, 236.0, 252.0, 248.0])
	var n := 15
	var lines := []
	var widths := []
	for i in n:
		var a := TAU * (i + 0.3 * k.roll(i, 2.0)) / n
		var at := HIT + Vector2(cos(a), sin(a)) * r
		var h := (60.0 + 80.0 * k.roll(i, 5.0 + b % 2)) * (1.2 - 0.4 * absf(sin(a)))
		lines.append(_tongue_line(k, at, h, 40.0 * (k.roll(i, 8.0 + b % 2) - 0.5) + cos(a) * 30.0))
		var w := 52.0 + 24.0 * k.roll(i, 3.0)
		widths.append([w, w * 0.84, w * 0.44, 0.0])
	k.round(HIT, r + 20.0, Cutter.INK, 0.0, Cutter.INK, 4.0, 1.0, 26)
	k.round(HIT, r - 16.0, Cutter.WHITE, 0.0, Cutter.INK, 5.0, 1.0, 26)
	k.round(HIT, r - 34.0, Cutter.INK, 0.0, Cutter.INK, 6.0, 1.0, 26)
	for i in n:
		var w: Array = widths[i]
		k.band(lines[i], [w[0] + 10.0, w[1] + 10.0, w[2] + 10.0, 8.0], Cutter.INK)
	for i in n:
		k.band(lines[i], widths[i], Cutter.FOE)
	for i in n:
		var line: Array = lines[i]
		var w3: Array = widths[i]
		k.band(k.through([line[0], k.along(line, 0.28), k.along(line, 0.5)], 4), [w3[0] * 0.44, w3[0] * 0.3, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ how it goes
## The ring that burnt through, and the rest of the page in eight around it.
static func _edge(i: int) -> Vector2:
	var a := TAU * i / 32.0
	return HIT + Vector2(cos(a), sin(a)) * (226.0 + 24.0 * (Cutter.roll(i, 4.0) - 0.5))


static func pieces(half: float) -> Array:
	var disc := []
	for i in 32:
		disc.append(_edge(i))
	var out := [disc]
	var far := half * 2.0 + 900.0
	for s in 8:
		var ring := []
		for q in 5:
			ring.append(_edge((s * 4 + q) % 32))
		for q in 3:
			var a := TAU * (s * 4 + 4 - q * 2) / 32.0
			ring.append(HIT + Vector2(cos(a), sin(a)) * far)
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
