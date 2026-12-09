extends RefCounted
## The Mother of Cats: the dark comes up the page as a tide of cats' heads, and their
## eyes open all round her in it. She is a broad farm-wife, heavy-jowled, her head in a
## kerchief knotted under her chin, a big cat lying across her shoulders like a stole,
## its head on her shoulder and its tail down her front. Its eyes catch in the hunter's
## ink; it gathers and leaps at us, claws out, and rakes the page: three gashes torn
## down it, their lips frayed. The strips between them drop out and the page falls
## apart along them.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
## Her head in portraits.gd: the card's, where announcements are off.
const HEAD := "mother_of_cats"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## Where she stands and how big she is drawn.
const AT := Vector2(-170, 330)
const SIZE := 0.62
## Black kept clear round her, in her own units: about 60 px at 3440 wide.
const MARGIN := 50.0
## The gashes: how far apart, how they lean for every unit down, how wide each has
## torn when the page goes, and where each runs from and to down the page.
const SPREAD := 74.0
const LEAN := 0.16
const TORN := 30.0
const RUNS := [Vector2(60, 470), Vector2(20, 540), Vector2(90, 500)]

## Her shoulders and body under the shawl, broad and sloping.
const BODY := "M-780 760 Q-770 440 -600 280 Q-470 170 -300 130 L-190 70 L210 80 L300 130 Q470 170 610 290 Q770 440 790 760Z"
## The kerchief: round over her head, its point hanging at the back, tied under her
## chin.
const KERCHIEF := "M-200 60 Q-252 -50 -234 -170 Q-208 -300 -80 -356 Q50 -386 160 -322 Q244 -260 264 -150 L304 44 L232 6 Q212 72 150 112 L80 142 L-40 142 Q-150 122 -200 60Z"
## The knot under her chin, and its two ends.
const KNOT := "M-6 122 Q36 106 74 126 Q88 156 56 180 Q20 188 -4 164Z"
const ENDS := "M6 164 L-74 260 L-30 258 L36 180Z M58 172 L96 270 L126 246 L84 160Z"
## The cat lying across her shoulders: its long body from her far shoulder to the
## near one, its head up on it, ears pricked.
const STOLE := "M-620 300 Q-580 196 -430 176 Q-260 168 -110 206 Q50 236 190 170 L260 116 L350 150 Q350 200 310 226 Q262 256 160 292 Q20 334 -140 304 Q-300 274 -444 294 Q-548 312 -620 300Z"
## Its head, broad, the ears up, looking at us; where it sits on her shoulder and how
## big.
const CAT_HEAD := "M-104 40 Q-114 -10 -84 -42 L-96 -118 L-40 -70 Q0 -80 42 -72 L90 -122 L88 -42 Q114 -6 104 40 Q86 92 0 102 Q-82 98 -104 40Z"
const CAT_AT := Vector2(352, 70)
const CAT_SIZE := 1.35
## A cat in the air, flung at us, forelegs out.
const LEAPER := "M-224 -14 Q-164 -72 -40 -62 Q60 -58 126 -82 L144 -128 L170 -88 L200 -118 L202 -72 Q246 -50 240 -8 Q232 24 198 32 L150 34 Q120 44 100 64 L60 44 Q0 34 -80 44 L-140 72 L-204 62 Q-234 30 -224 -14Z"
## A cat's eye: an almond with a slit in it.
const EYE := "M-30 0 Q-2 -17 30 -2 Q2 15 -30 0Z"
const SLIT := "M2 -13 Q7 0 2 13 Q-3 0 2 -13Z"


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_tide(k, k.pose(t, 0.0, [0.34, 0.7, 1.08]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [14.0, -9.0, 4.0, 0.0]), k.pose(t, STRIKE + 0.083, [18.0, -11.0, 5.0, 0.0]))
	k.push(jolt)
	_eyes(k, t, b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_her(k, AT + Vector2(0, up), t, b)
	if t >= STRIKE + 0.083:
		_gashes(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_leaping(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ the dark
## The dark comes up the page as a tide of cats' heads, their ears up against the
## street, eyes already in some of them.
static func _tide(k: Cutter, rise: float, f: int) -> void:
	var edge := 770.0 - 850.0 * rise
	var ring := [Vector2(k.half + 60, 820), Vector2(-k.half - 60, 820)]
	var n := 9
	var heads := []
	for i in n:
		var x0 := lerpf(-k.half - 60, k.half + 60, float(i) / n)
		var x1 := lerpf(-k.half - 60, k.half + 60, float(i + 1) / n)
		var w := x1 - x0
		var y := edge + 60.0 * (k.roll(i, 2.0) - 0.5)
		var ear := 46.0 + 30.0 * k.roll(i, 4.0)
		var tip := 14.0 * (k.roll(i, 6.0 + f % 2) - 0.5)
		ring.append(Vector2(x0, y + 60.0))
		ring.append(Vector2(x0 + w * 0.08, y + 10.0))
		ring.append(Vector2(x0 + w * 0.14, y - 20.0))
		ring.append(Vector2(x0 + w * 0.2 + tip, y - 20.0 - ear))
		ring.append(Vector2(x0 + w * 0.34, y - 34.0))
		ring.append(Vector2(x0 + w * 0.5, y - 40.0))
		ring.append(Vector2(x0 + w * 0.66, y - 34.0))
		ring.append(Vector2(x0 + w * 0.8 - tip, y - 20.0 - ear * 0.9))
		ring.append(Vector2(x0 + w * 0.86, y - 20.0))
		ring.append(Vector2(x0 + w * 0.92, y + 10.0))
		heads.append(Vector2(x0 + w * 0.5, y + 6.0))
	ring.append(Vector2(k.half + 60, edge + 50.0))
	k.mass(ring, Cutter.INK, 6.0, Cutter.WHITE)
	for i in heads.size():
		if k.roll(i, 9.0) < 0.45:
			continue
		var p: Vector2 = heads[i]
		for s: float in [-1.0, 1.0]:
			k.push(p + Vector2(s * 34.0, 0), 0.1 * s, Vector2(1.0, 1.0))
			k.path(EYE, Cutter.WHITE)
			k.path(SLIT, Cutter.INK)
			k.pop()


## Eyes open in the dark round her, pair by pair: [where, size, tilt, when, lid]. Few
## and uneven: a big pair near, small ones far, some heavy-lidded, a lone one where
## the other is hid; grouped, not strewn.
const PAIRS := [
	[Vector2(-0.9, 150), 1.55, 0.1, 0.3, 1.0], [Vector2(-0.66, 96), 0.5, -0.2, 0.5, 0.55], [Vector2(-0.78, 330), 0.8, 0.22, 0.42, 0.5],
	[Vector2(-0.95, 560), 1.05, -0.12, 0.66, 1.0], [Vector2(-0.7, 470), 0.38, 0.0, 0.8, 1.0],
	[Vector2(0.9, 110), 1.35, -0.16, 0.34, 0.6], [Vector2(0.62, 60), 0.42, 0.18, 0.56, 1.0], [Vector2(0.78, 300), 0.7, 0.3, 0.46, 1.0],
	[Vector2(0.94, 470), 1.6, 0.06, 0.6, 0.45], [Vector2(0.56, 400), 0.36, -0.1, 0.74, 1.0], [Vector2(0.72, 600), 0.6, -0.26, 0.86, 1.0],
	[Vector2(-0.52, 210), 0.34, 0.12, 0.9, 1.0]]


static func _eyes(k: Cutter, t: float, b: int) -> void:
	for i in PAIRS.size():
		var g: Array = PAIRS[i]
		var when: float = g[3]
		if t < when:
			continue
		var p: Vector2 = g[0]
		var at := Vector2(p.x * (k.half - 40.0), p.y)
		var size: float = g[1]
		var tilt: float = g[2]
		var open: float = k.pose(t, when, [0.25, 0.7, 1.0]) * float(g[4])
		# One pair or another blinks now and then.
		if (b + i * 3) % 11 == 0:
			open = 0.2
		# The one with i % 5 == 3 shows only one eye; the other is behind something.
		for s: float in ([1.0] if i % 5 == 3 else [-1.0, 1.0]):
			k.push(at + Vector2(s * 54.0 * size, s * tilt * 40.0 * size), tilt + s * (0.12 + 0.06 * (i % 3)), Vector2(size * 1.75, size * 1.75 * open))
			k.path(EYE, Cutter.WHITE)
			if open > 0.35:
				k.path(SLIT, Cutter.INK)
			k.pop()


# ------------------------------------------------------------------ her
static func _her(k: Cutter, at: Vector2, t: float, b: int) -> void:
	var held := t < HURL
	k.push(at, 0.0, Vector2(SIZE, SIZE))
	# The dark kept clear round her first, so the shawl, the kerchief and the cat stand
	# off the eyes as one shape.
	k.path(BODY, Cutter.INK, MARGIN, Cutter.INK)
	k.path(KERCHIEF, Cutter.INK, MARGIN, Cutter.INK)
	if held:
		k.path(STOLE, Cutter.INK, MARGIN, Cutter.INK)
		k.push(CAT_AT, -0.08, Vector2(CAT_SIZE, CAT_SIZE))
		k.path(CAT_HEAD, Cutter.INK, MARGIN / CAT_SIZE, Cutter.INK)
		k.pop()
	_shawl(k)
	_head(k)
	if held:
		_stole(k, t, b)
	else:
		# Where it lay, only the hairs it left on her.
		k.cut(Vector2(-300, 196), Vector2(-120, 214), 8.0, Cutter.WHITE, -6.0)
	k.pop()


## The shawl over her shoulders, lit along the top in long knives, a fold down its
## front, its fringe along the far edge.
static func _shawl(k: Cutter) -> void:
	k.path(BODY, Cutter.INK)
	k.band(k.through([Vector2(-776, 680), Vector2(-744, 460), Vector2(-650, 310), Vector2(-510, 206), Vector2(-350, 144), Vector2(-220, 104)], 6), [0.0, 30.0, 44.0, 40.0, 22.0, 0.0], Cutter.WHITE)
	# The near shoulder of the shawl, the light lying broad over the top of it, its
	# lower edge torn where the wool falls in folds; two folds cut back into it.
	k.path("M-762 600 Q-748 430 -650 318 Q-540 210 -380 156 L-250 116 Q-300 170 -380 196 L-400 236 L-450 226 Q-520 268 -560 312 L-560 360 L-610 362 Q-660 430 -690 520 L-712 600Z", Cutter.WHITE)
	k.cut(Vector2(-640, 330), Vector2(-700, 470), 14.0, Cutter.INK, -8.0)
	k.cut(Vector2(-470, 214), Vector2(-560, 262), 12.0, Cutter.INK, -6.0)
	k.band(k.through([Vector2(320, 150), Vector2(460, 196), Vector2(580, 280)], 4), [0.0, 14.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(-700, 720), Vector2(-640, 520), 12.0, Cutter.WHITE, 16.0)
	k.cut(Vector2(-190, 400), Vector2(-150, 250), 10.0, Cutter.WHITE, -10.0)
	k.cut(Vector2(470, 420), Vector2(420, 300), 9.0, Cutter.WHITE, 10.0)
	# Its fringe, hanging off the edge down her far side.
	var edge := k.through([Vector2(560, 300), Vector2(660, 420), Vector2(720, 560), Vector2(746, 700)], 5)
	k.band(edge, [0.0, 10.0, 12.0, 10.0, 0.0], Cutter.WHITE)
	k.comb(edge, -60.0, 12.0, 7, 4.0, Cutter.WHITE, 0.3, 0.1, 0.95)


## Her head in its kerchief, turned a little to our left and lit from that side: the
## kerchief lit broad down its near side, its folds drawn in to the knot under her
## chin; her face one lit plane on the near side, from the brow down the nose to the
## chin and round the heavy jowl, the eye a hole in it under a heavy lid; the far
## side of her face lost in the dark.
static func _head(k: Cutter) -> void:
	k.path(KERCHIEF, Cutter.INK)
	# The near side of the kerchief, lit broad from the crown down to the knot.
	k.path("M-200 60 Q-252 -50 -234 -170 Q-208 -300 -80 -356 Q-10 -372 50 -366 Q-60 -340 -130 -280 Q-190 -200 -196 -90 Q-196 0 -150 60 Q-100 104 -20 126 L-40 142 Q-150 122 -200 60Z", Cutter.WHITE)
	# Its folds, drawn in to the knot.
	for g: Array in [[Vector2(-226, -120), Vector2(-150, 40), 16.0], [Vector2(-200, -250), Vector2(-176, -60), 12.0], [Vector2(-120, -330), Vector2(-196, -210), 10.0]]:
		k.cut(g[0], g[1], g[2], Cutter.INK, -6.0)
	# A little light over the crown on the far side, and down the point behind.
	k.band(k.through([Vector2(120, -340), Vector2(210, -290), Vector2(252, -200)], 4), [0.0, 10.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(256, -110), Vector2(294, 28), 9.0, Cutter.WHITE, 4.0)
	# The fold turned back over her brow, only where the light takes it.
	k.band(k.through([Vector2(-176, -214), Vector2(-120, -240), Vector2(-50, -252)], 4), [0.0, 18.0, 12.0, 0.0], Cutter.WHITE)
	# The face: the lit plane of its near side.
	k.path("M-170 -196 Q-100 -214 -24 -200 L-14 -150 Q-22 -100 -36 -64 Q-12 -50 -10 -34 Q-30 -22 -44 -20 L-30 6 Q-10 16 -12 40 Q-20 86 -70 100 Q-130 104 -166 60 Q-190 10 -186 -70 Q-184 -150 -170 -196Z", Cutter.WHITE)
	# Cut into it: the socket under the brow, the heavy lid over the eye in it, the
	# fold under the eye.
	k.path("M-156 -158 Q-110 -170 -48 -156 Q-70 -134 -110 -132 Q-146 -136 -156 -158Z", Cutter.INK)
	k.band(k.through([Vector2(-140, -146), Vector2(-104, -154), Vector2(-62, -146)], 4), [0.0, 9.0, 6.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(-150, -104), Vector2(-80, -96), 7.0, Cutter.INK, 6.0)
	# The nostril, the fold from it down past the mouth, the mouth set hard.
	k.path("M-62 -42 Q-44 -50 -30 -40 Q-44 -34 -62 -42Z", Cutter.INK)
	k.band(k.through([Vector2(-80, -44), Vector2(-104, -10), Vector2(-110, 30)], 4), [0.0, 9.0, 7.0, 0.0], Cutter.INK)
	k.band(k.through([Vector2(-92, 8), Vector2(-60, 4), Vector2(-20, 10)], 4), [8.0, 10.0, 7.0, 0.0], Cutter.INK)
	# The jowl's fold, and the chin doubled under it.
	k.band(k.through([Vector2(-180, 0), Vector2(-160, 50), Vector2(-110, 80)], 4), [0.0, 8.0, 0.0], Cutter.INK)
	k.band(k.through([Vector2(-130, 104), Vector2(-70, 118), Vector2(-10, 112)], 4), [0.0, 12.0, 0.0], Cutter.WHITE)
	# The far side: the brow over the far eye, a glint of it, the cheek's edge.
	k.band(k.through([Vector2(20, -196), Vector2(70, -198), Vector2(110, -184)], 4), [0.0, 9.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(40, -150), Vector2(70, -152), 6.0, Cutter.WHITE)
	k.band(k.through([Vector2(120, -120), Vector2(130, -40), Vector2(110, 40)], 4), [0.0, 7.0, 0.0], Cutter.WHITE)
	# The knot under her chin, its ends: lit on the near side only.
	k.path(ENDS, Cutter.INK)
	k.path(KNOT, Cutter.INK)
	k.band(k.through([Vector2(-4, 160), Vector2(-4, 130), Vector2(30, 112)], 3), [8.0, 12.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(30, 176), Vector2(-20, 220), Vector2(-70, 256)], 4), [0.0, 12.0, 8.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(62, 176), Vector2(84, 220), Vector2(100, 262)], 4), [0.0, 7.0, 0.0], Cutter.WHITE)


## The cat across her shoulders, black on her black, lit only along its back and the
## top of its head, fur licked back off it; its head up on her near shoulder, the ears
## lit inside; its tail hung down her front, a paw over her breast. Its eyes catch in
## the hunter's ink once it wakes; it gathers to spring.
static func _stole(k: Cutter, t: float, b: int) -> void:
	var lift := 0.0
	if t >= DRAW:
		lift = k.pose(t, DRAW, [12.0, 24.0])
	k.push(Vector2(0, -lift))
	# The tail, down her front to a hook, lit down its outer side.
	var tail := k.through([Vector2(-596, 296), Vector2(-640, 400), Vector2(-620, 520), Vector2(-560, 590), Vector2(-500, 576)], 5)
	k.band(tail, [74.0, 66.0, 56.0, 42.0, 20.0], Cutter.INK, MARGIN * 0.5, Cutter.INK)
	var outer := []
	for i in tail.size():
		var u := float(i) / (tail.size() - 1)
		outer.append((tail[i] as Vector2) + k.way(tail, u).orthogonal() * -(30.0 - 18.0 * u))
	k.band(outer, [0.0, 10.0, 12.0, 9.0, 0.0], Cutter.WHITE)
	k.path(STOLE, Cutter.INK)
	# Its back, lit, the fur licked back off it in a few short tufts.
	var back := k.through([Vector2(-596, 266), Vector2(-540, 206), Vector2(-430, 182), Vector2(-260, 176), Vector2(-110, 212), Vector2(60, 236), Vector2(190, 182)], 6)
	k.band(back, [0.0, 26.0, 34.0, 28.0, 30.0, 18.0, 0.0], Cutter.WHITE)
	k.comb(back, 34.0, 10.0, 7, 2.0, Cutter.WHITE, -1.6, 0.06, 0.94)
	# Its flank turning down into the dark, a crease where the hind leg folds.
	k.cut(Vector2(-470, 230), Vector2(-280, 222), 10.0, Cutter.WHITE, 10.0)
	k.cut(Vector2(-90, 250), Vector2(80, 262), 8.0, Cutter.WHITE, 8.0)
	# Its head, black on her shoulder: lit over the top from the near ear to the far,
	# the ears lit inside, the near cheek and the muzzle; three whiskers off the near
	# side; its eyes.
	var woke := t >= CATCH
	k.push(CAT_AT, -0.08, Vector2(CAT_SIZE, CAT_SIZE))
	k.path(CAT_HEAD, Cutter.INK)
	k.band(k.through([Vector2(-106, 20), Vector2(-96, -30), Vector2(-60, -66), Vector2(0, -78), Vector2(40, -74)], 5), [0.0, 12.0, 12.0, 9.0, 0.0], Cutter.WHITE)
	k.path("M-90 -108 L-48 -70 L-78 -56Z", Cutter.WHITE)
	k.path("M84 -110 L82 -50 L56 -64Z", Cutter.WHITE)
	k.band(k.through([Vector2(-100, 50), Vector2(-74, 84), Vector2(-24, 100)], 4), [0.0, 12.0, 6.0, 0.0], Cutter.WHITE)
	for e: Vector2 in [Vector2(-40, 0), Vector2(40, -4)]:
		k.push(e, 0.1, Vector2(1.0, 1.0 if woke else 0.22))
		k.path(EYE, Cutter.FOE if woke else Cutter.WHITE)
		if woke:
			k.path(SLIT, Cutter.INK)
		k.pop()
	k.path("M-12 30 L14 28 L2 46Z", Cutter.WHITE)
	k.cut(Vector2(2, 48), Vector2(-4, 70), 5.0, Cutter.WHITE)
	for i in 3:
		var y := 50.0 + i * 11.0
		k.cut(Vector2(-40, y), Vector2(-150 - i * 8.0, y - 18.0 + i * 16.0), 4.0 + (1 - i) * 1.0, Cutter.WHITE, 3.0)
	k.pop()
	if woke and b % 4 == 0:
		# A twitch of the near ear.
		k.push(CAT_AT, -0.08, Vector2(CAT_SIZE, CAT_SIZE))
		k.cut(Vector2(-94, -114), Vector2(-112, -134), 8.0, Cutter.WHITE)
		k.pop()
	k.pop()


# ------------------------------------------------------------------ the leap and the gashes
## A cat in the air at `at`, `size` big, flung at us, claws spread: cut the other way
## round, a bone shape on the dark, its fur and folds cut back into it.
static func _cat(k: Cutter, at: Vector2, size: float, turn: float, ink: int) -> void:
	var cut := Cutter.INK if ink == Cutter.WHITE else Cutter.WHITE
	var rim := 6.0 / size
	k.push(at, turn, Vector2(size, size))
	var legs := [
		[k.through([Vector2(-160, 50), Vector2(-240, 84), Vector2(-304, 100)], 4), [46.0, 30.0, 18.0]],
		[k.through([Vector2(-190, 30), Vector2(-262, 18), Vector2(-326, 26)], 4), [40.0, 28.0, 16.0]],
		[k.through([Vector2(-214, -10), Vector2(-280, -70), Vector2(-320, -140), Vector2(-296, -186)], 5), [30.0, 26.0, 20.0, 10.0]],
		[k.through([Vector2(110, 30), Vector2(190, 46), Vector2(262, 30)], 4), [44.0, 34.0, 30.0]],
		[k.through([Vector2(90, 46), Vector2(156, 100), Vector2(226, 136)], 4), [44.0, 34.0, 30.0]]]
	var claws := []
	for g: Array in legs.slice(3):
		var leg: Array = g[0]
		var p: Vector2 = leg[leg.size() - 1]
		var q: Vector2 = leg[leg.size() - 3]
		var d := (p - q).normalized()
		for j in 4:
			var a := d.rotated(-0.8 + j * 0.5)
			var root := p + a * 8.0
			claws.append(k.through([root, root + a * 28.0, root + a * 40.0 + a.orthogonal() * 14.0], 3))
	# Its rim of dark first, all of it at once, then the bone.
	for g: Array in legs:
		k.band(g[0], g[1], Cutter.INK, rim, Cutter.INK)
	k.path(LEAPER, Cutter.INK, rim, Cutter.INK)
	for c: Array in claws:
		k.band(c, [10.0, 8.0, 0.0], Cutter.INK, rim * 0.6, Cutter.INK)
	for g: Array in legs:
		k.band(g[0], g[1], ink)
	k.path(LEAPER, ink)
	for c: Array in claws:
		k.band(c, [10.0, 8.0, 0.0], ink)
	# Cut back into it: the belly's shadow, the far legs' joins, fur off its back.
	k.band(k.through([Vector2(-200, 40), Vector2(-80, 30), Vector2(40, 30), Vector2(110, 50)], 5), [0.0, 22.0, 26.0, 14.0, 0.0], cut)
	k.cut(Vector2(-180, 50), Vector2(-260, 92), 8.0, cut)
	k.cut(Vector2(100, 60), Vector2(170, 104), 8.0, cut)
	var back := k.through([Vector2(-200, -40), Vector2(-120, -58), Vector2(0, -52), Vector2(100, -70)], 5)
	k.comb(back, -26.0, 8.0, 6, 7.0, cut, 0.8, 0.05, 0.9)
	for e: Vector2 in [Vector2(176, -44), Vector2(218, -40)]:
		k.push(e, 0.0, Vector2(0.62, 0.62))
		k.path(EYE, Cutter.INK)
		k.path("M-22 0 Q0 -10 22 -1 Q0 9 -22 0Z", Cutter.FOE)
		k.path(SLIT, Cutter.INK)
		k.pop()
	# The mouth open, its teeth.
	k.path("M190 6 L240 0 L224 34Z", Cutter.INK)
	k.cut(Vector2(200, 8), Vector2(204, 22), 5.0, Cutter.WHITE)
	k.cut(Vector2(228, 4), Vector2(226, 18), 5.0, Cutter.WHITE)
	k.pop()


## The cat flung off her shoulder at us, turning, growing.
static func _leaping(k: Cutter, t: float, _f: int) -> void:
	var from := AT + Vector2(360, 80) * SIZE
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.35), from.lerp(hit, 0.78)])
	var size: float = k.pose(t, HURL, [0.9, 1.5])
	var turn: float = k.pose(t, HURL, [-0.5, -0.2])
	_cat(k, at, size, turn, Cutter.WHITE)


## It strikes: one drawing the other way round, the claws across it.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 90.0, 1300.0, 37, 5.0, Cutter.INK, 0.0, TAU, 1.2)
	for i in 3:
		var a := _at(i, 30.0, k.half)
		var e := _at(i, 560.0, k.half)
		k.cut(a, e, 40.0 - i * 4.0, Cutter.INK, 20.0)


## The three gashes the claws tore, each down the page, wider in the middle; their
## lips frayed back in bone, fibres standing off them; a line of the hunter's ink down
## the deep side of each.
static func _gashes(k: Cutter, t: float, b: int) -> void:
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var grow: float = [0.35, 0.65, 0.88, 1.0][step]
	var reach: float = [0.45, 0.75, 0.95, 1.0][step]
	for i in 3:
		var run: Vector2 = RUNS[i]
		var a := run.x
		var z := lerpf(run.x, run.y, reach)
		for s: float in [-1.0, 1.0]:
			var pts := []
			var ws := []
			for j in 14:
				var y := lerpf(a, z, j / 13.0)
				var w := _width(i, y) * grow
				pts.append(_at(i, y, k.half) + Vector2(s * (w * 0.5 + 6.0), 0))
				ws.append((6.0 + w * 0.3) * (0.7 + 0.5 * k.roll(j + i * 20, 5.0 + s)) * sin(PI * j / 13.0))
			k.band(pts, ws, Cutter.WHITE)
			if s > 0.0:
				var deep := []
				for p: Vector2 in pts:
					deep.append(p + Vector2(-10.0, 0))
				k.band(deep, [0.0, 4.0, 6.0, 6.0, 5.0, 3.0, 0.0], Cutter.FOE)
		# Fibres standing off the lips, a few, uneven.
		for q in 6:
			if k.roll(q + i * 10, 13.0 + b % 2) < 0.4:
				continue
			var y := lerpf(a, z, (q + 0.5) / 6.0)
			var s := 1.0 if q % 2 else -1.0
			var p := _at(i, y, k.half) + Vector2(s * (_width(i, y) * grow * 0.5 + 14.0), 0)
			k.band(k.through([p, p + Vector2(s * 16.0, -10.0), p + Vector2(s * 26.0, -24.0)], 3), [8.0, 6.0, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ how it goes
## Where it strikes: off her shoulder, clear of her face, high on the far side.
static func _hit(half: float) -> Vector2:
	return Vector2(_x0(half) + SPREAD, 240.0)


static func _x0(half: float) -> float:
	return minf(470.0, half - 236.0)


## The middle of gash `i` at `y` down the page.
static func _at(i: int, y: float, half: float) -> Vector2:
	return Vector2(_x0(half) + i * SPREAD + (y - 40.0) * LEAN + 10.0 * sin(y * 0.013 + i), y)


## How wide gash `i` has torn at `y`: nothing above and below its run.
static func _width(i: int, y: float) -> float:
	var run: Vector2 = RUNS[i]
	var u := clampf((y - run.x) / (run.y - run.x), 0.0, 1.0)
	var most: float = [1.0, 1.2, 0.85][i]
	return TORN * most * pow(sin(PI * pow(u, 0.8)), 0.7)


## One edge of gash `i` (s -1 its left, 1 its right) down the whole page.
static func _edge(i: int, s: float, half: float) -> Array:
	var out := []
	for q in 30:
		var y := lerpf(-120.0, 840.0, q / 29.0)
		out.append(_at(i, y, half) + Vector2(s * _width(i, y) * 0.5, 0))
	return out


## The three gashes, and the page between and either side of them.
static func pieces(half: float) -> Array:
	var far := half + 900.0
	var out := []
	var lefts := []
	var rights := []
	for i in 3:
		var l := _edge(i, -1.0, half)
		var r := _edge(i, 1.0, half)
		lefts.append(l)
		rights.append(r)
		var strip: Array = l.duplicate()
		var back: Array = r.duplicate()
		back.reverse()
		strip.append_array(back)
		out.append(strip)
	var first := [Vector2(-far, -120)]
	first.append_array(lefts[0])
	first.append(Vector2(-far, 840))
	out.append(first)
	for i in 2:
		var ring: Array = (rights[i] as Array).duplicate()
		var back: Array = (lefts[i + 1] as Array).duplicate()
		back.reverse()
		ring.append_array(back)
		out.append(ring)
	var last: Array = (rights[2] as Array).duplicate()
	last.append(Vector2(far, 840))
	last.append(Vector2(far, -120))
	out.append(last)
	return out


static func behind(_t: float) -> int:
	return -1


## The torn strips drop out first, gone in two drawings; a drawing later the page
## falls away from the gashes: her side slumps off to the left, the slivers between
## the gashes fall, the far side is flung off.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i <= 2:
		return Transform2D(0.0, Vector2.ONE * maxf(0.02, 1.0 - u * 1.9), 0.0, Vector2(0, 360.0 * u * u))
	var v := maxf(0.0, u - 0.16) / 0.84
	if i == 3:
		return Transform2D(-0.3 * v, Vector2(-half * 1.4 * v * v, 120.0 * v * v))
	if i == 6:
		return Transform2D(0.36 * v, Vector2(half * 1.6 * v * v, -80.0 * v))
	return Transform2D((0.2 if i == 4 else -0.16) * v, Vector2((i - 5) * 60.0 * v, 900.0 * v * v))
