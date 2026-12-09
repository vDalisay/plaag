extends RefCounted
## The Gravedigger Captain: the street is heaped over with dug earth. He rises out of it,
## his face turned to his work: a morion on his head, its comb high and its brim swept up
## fore and aft, under it the hook of his nose and a moustache hanging past his jaw. In
## his far fist he holds his spade up like a halberd, its iron edge in the hunter's ink.
## He heaves it up over his shoulder and drives it down into the page; the page splits
## where it bites, a trench opens out of it to the edge, and the page caves in, the
## trench first, the rest tipping into it after.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
## His head in portraits.gd: the card's, where announcements are off.
const HEAD := "gravedigger_captain"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## Where the middle of his face is, and how big he is drawn about it.
const AT := Vector2(-120, 372)
const SIZE := 0.6
## Black kept clear round him, in his own units: about 60 px at 3440 wide.
const MARGIN := 48.0
## The black kept round the name, out from the middle and down from this high.
const NAME_TOP := 525.0
## How wide the trench gapes at the edge of the page when it has opened.
const GAPE := 70.0

## His shoulders, broad in a buff coat.
const SHOULDERS := "M-800 740 Q-780 460 -620 366 Q-500 306 -340 286 L-170 256 L210 256 L340 276 Q490 296 610 366 Q770 460 800 740Z"
## The morion: the brim swept up to a point fore and aft, the dome, the comb high on it.
const MORION := "M-430 -410 Q-376 -270 -250 -196 Q-110 -112 60 -112 Q240 -130 360 -260 Q416 -320 440 -420 Q396 -350 330 -296 Q290 -262 250 -250 Q262 -320 210 -352 Q180 -366 150 -368 Q170 -500 70 -572 Q-10 -620 -90 -572 Q-190 -500 -180 -366 Q-230 -350 -254 -300 Q-268 -270 -264 -240 Q-330 -286 -376 -334 Q-410 -370 -430 -410Z"
## His face under the brim, turned to our right: the jut of the brow, the hook of the
## nose, the jaw.
const FACE := "M-214 -150 L232 -164 Q244 -112 240 -72 Q266 -30 300 16 Q310 42 280 52 L244 60 Q252 116 246 150 L254 270 Q200 250 150 230 Q40 240 -80 214 Q-180 180 -216 100Z"
## The moustache, swept out from under his nose and up at both ends, the near end
## across his cheek, the far end out past his face; the beard to a point under his lip.
const MOUSTACHE := "M40 20 Q50 80 130 94 Q200 110 262 110 Q320 104 346 80 Q362 62 366 40 Q346 72 310 78 Q282 72 262 58 Q220 48 170 64 Q110 76 74 56 Q56 38 40 20Z"
const BEARD := "M186 114 Q232 100 272 116 Q284 170 274 214 Q268 250 258 286 Q232 238 212 198 Q188 158 186 114Z"
const GORGET := "M-262 206 Q-60 256 250 250 L332 258 Q120 306 -150 290 Q-252 272 -300 232Z"
## The spade about the foot of its blade: the blade up, its edge across the top.
const BLADE := "M-66 0 Q-72 -64 -68 -140 Q-66 -174 -42 -180 L42 -180 Q66 -174 68 -140 Q72 -64 66 0 Q32 16 0 18 Q-32 16 -66 0Z"
## His fist, the fingers round the haft, their ends bumped down its side.
const FIST := "M-58 -74 Q-62 -92 -36 -94 L52 -94 Q86 -94 92 -76 Q100 -62 86 -52 Q104 -40 88 -24 Q106 -10 88 4 Q102 18 86 30 Q80 56 46 60 L-40 60 Q-66 54 -68 26 L-70 -20 Q-70 -52 -58 -74Z"
## The D of the spade's grip at the end of the haft, and the hole through it.
const GRIP := "M-14 -30 L14 -30 L20 0 Q56 18 54 52 Q52 70 34 72 L-34 72 Q-52 70 -54 52 Q-56 18 -20 0Z"
const GRIP_HOLE := "M-30 30 Q-26 16 -8 14 L8 14 Q26 16 30 30 Q32 44 22 46 L-22 46 Q-32 44 -30 30Z"
## A clod of earth.
const CLOD := "M-20 -8 Q-14 -22 2 -20 Q20 -18 22 -2 Q24 14 6 18 Q-14 20 -20 6Z"
## The earth heaped at the sides, sod on sod, from the top of the heap down: [in from the
## edge, down, half as wide].
const LEFT_HEAP := [[150, 236, 74], [60, 286, 80], [246, 300, 70], [0, 362, 90], [150, 360, 92], [300, 396, 66],
	[70, 450, 100], [220, 450, 92], [10, 540, 96], [150, 536, 90], [290, 500, 60]]
const RIGHT_HEAP := [[120, 420, 76], [30, 456, 84], [210, 476, 70], [100, 520, 96], [250, 540, 64], [10, 570, 90]]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_heaped(k, k.pose(t, 0.0, [0.3, 0.68, 1.1]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [12.0, -8.0, 3.0, 0.0]), k.pose(t, STRIKE + 0.083, [22.0, -12.0, 5.0, 0.0]))
	k.push(jolt)
	var up := 0.0
	_earth(k, k.pose(t, 0.25, [0.4, 0.75, 1.0]), b)
	if t >= RISE:
		up = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_him(k, AT + Vector2(0, up), t, b)
	if t >= CATCH and t < STRIKE:
		_spade_held(k, t, up, b)
	if t >= STRIKE + 0.083:
		_trench(k, t, b)
	k.pop()
	if t >= 1.5:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ earth
## The earth comes down over the street from above, shovelful on shovelful.
static func _heaped(k: Cutter, came: float, f: int) -> void:
	var foot := lerpf(-80.0, 800.0, came)
	var top := []
	var n := 14
	for i in n + 1:
		var x := lerpf(-k.half - 40.0, k.half + 40.0, float(i) / n)
		top.append(Vector2(x, foot - 40.0 * k.roll(i, 3.0 + f) - 30.0 * sin(i * 1.7)))
	var ring := [Vector2(-k.half - 40, -60), Vector2(k.half + 40, -60)]
	for i in range(n, -1, -1):
		ring.append(top[i])
	k.mass(ring, Cutter.INK)
	_lip(k, top, 22.0, f)
	for i in 9:
		var c := Vector2(lerpf(-k.half, k.half, k.roll(i, 5.0)), foot + 20.0 + 60.0 * k.roll(i, 6.0 + f))
		_clod(k, c, 1.0 + 0.6 * k.roll(i, 7.0), i)


## A lit edge of dug earth along `top`, broken where the lumps are.
static func _lip(k: Cutter, top: Array, w: float, seed_value: int) -> void:
	for i in top.size() - 1:
		if Cutter.roll(i, 13.0 + seed_value) < 0.18:
			continue
		var a: Vector2 = top[i]
		var z: Vector2 = top[i + 1]
		var lump := (z - a).orthogonal().normalized() * -14.0 * Cutter.roll(i, 17.0)
		var wide := w * (0.7 + 0.5 * Cutter.roll(i, 19.0))
		k.band([a + (z - a) * 0.06, a.lerp(z, 0.4) + lump, z - (z - a) * 0.06], [0.0, wide, 0.0], Cutter.WHITE)


## A clod: a black lump lit along its top.
static func _clod(k: Cutter, c: Vector2, size: float, i: int) -> void:
	k.push(c, 0.7 * Cutter.roll(i, 23.0), Vector2(size, size))
	k.path(CLOD, Cutter.INK, 5.0, Cutter.INK)
	k.band(k.through([Vector2(-16, -8), Vector2(0, -18), Vector2(18, -6)], 3), [0.0, 7.0, 0.0], Cutter.WHITE)
	k.pop()


## The dug earth heaped up at the sides behind him, sod on sod, kept clear of the name: each
## sod lit thick along its top and down its near side; on the left heap a grave's cross,
## leaning.
static func _earth(k: Cutter, up: float, b: int) -> void:
	var sink := (1.0 - up) * 420.0
	var reach := clampf((k.half - 400.0) / 460.0, 0.5, 1.0)
	for s: float in [-1.0, 1.0]:
		var heap: Array = LEFT_HEAP if s < 0.0 else RIGHT_HEAP
		if s < 0.0:
			var top: Array = heap[0]
			_cross(k, Vector2(s * (k.half - float(top[0]) * reach) + 10.0, float(top[1]) - 20.0 + sink), b)
		for i in heap.size():
			var q: Array = heap[i]
			var c := Vector2(s * (k.half - float(q[0]) * reach), float(q[1]) + sink)
			var w := float(q[2]) * (0.8 + 0.2 * reach)
			if _in_name(k.half, c, w + 20.0):
				continue
			_sod(k, c, w, s, i + (3 if s > 0.0 else 0))


## A point of a sod, shaken a little off true.
static func _jit(c: Vector2, w: float, h: float, s: float, i: int, x: float, y: float, n: int) -> Vector2:
	return c + Vector2(s * w * (x + 0.12 * (Cutter.roll(i * 7 + n, 51.0) - 0.5)), h * (y + 0.14 * (Cutter.roll(i * 7 + n, 53.0) - 0.5)))


## A sod of turned earth: a rough black lump, lit thick along its top and down the side
## toward the middle of the page, a stone or a crack in it.
static func _sod(k: Cutter, c: Vector2, w: float, s: float, i: int) -> void:
	var h := w * 0.62
	var ring := [_jit(c, w, h, s, i, -1.0, 0.1, 0), _jit(c, w, h, s, i, -0.7, -0.8, 1), _jit(c, w, h, s, i, 0.1, -1.0, 2), _jit(c, w, h, s, i, 0.8, -0.62, 3), _jit(c, w, h, s, i, 1.0, 0.3, 4), _jit(c, w, h, s, i, 0.3, 1.0, 5), _jit(c, w, h, s, i, -0.6, 0.8, 6)]
	k.mass(ring, Cutter.INK, 9.0, Cutter.INK)
	var lit := 20.0 + 0.24 * w
	k.band(k.through([ring[0].lerp(ring[1], 0.3), ring[1], ring[2], ring[3]], 3), [0.0, lit, lit * 1.1, 0.0], Cutter.WHITE)
	k.band([ring[3].lerp(ring[2], 0.2), ring[3].lerp(ring[4], 0.6)], [lit * 0.7, 0.0], Cutter.WHITE)
	if Cutter.roll(i, 57.0) > 0.45:
		var st: Vector2 = _jit(c, w, h, s, i, -0.1, 0.2, 7)
		k.push(st, Cutter.roll(i, 59.0) * 2.0, Vector2(0.8, 0.8))
		k.path("M-16 -6 L4 -14 L18 0 L6 12 L-12 8Z", Cutter.WHITE, 4.0, Cutter.INK)
		k.pop()
	else:
		k.cut(_jit(c, w, h, s, i, -0.5, -0.1, 8), _jit(c, w, h, s, i, 0.2, 0.3, 9), 7.0, Cutter.WHITE, 4.0 * s)


## A grave's cross, two rough staves lashed, leaning in the heap: lit down one side.
static func _cross(k: Cutter, foot: Vector2, b: int) -> void:
	k.push(foot, -0.16 + (0.01 if b % 2 else 0.0))
	k.band([Vector2(0, 30), Vector2(0, -196)], [24.0, 20.0], Cutter.INK, 8.0, Cutter.INK)
	k.band([Vector2(-64, -140), Vector2(68, -148)], [20.0, 18.0], Cutter.INK, 8.0, Cutter.INK)
	k.band([Vector2(0, 30), Vector2(0, -196)], [24.0, 20.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-64, -140), Vector2(68, -148)], [20.0, 18.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-6, 10), Vector2(-5, -186)], [7.0, 6.0], Cutter.WHITE)
	# The lashing where they cross.
	k.cut(Vector2(-16, -158), Vector2(16, -132), 7.0, Cutter.WHITE)
	k.cut(Vector2(-16, -132), Vector2(16, -158), 7.0, Cutter.WHITE)
	k.pop()


## Half the width of the black kept round the name.
static func _name_half(half: float) -> float:
	return minf(650.0, half * 0.9 + 30.0)


## Whether a thing at `c` this big would come within the black kept round the name.
static func _in_name(half: float, c: Vector2, r: float) -> bool:
	var w := _name_half(half)
	var near := Vector2(clampf(c.x, -w, w), clampf(c.y, NAME_TOP, 760.0))
	return c.distance_to(near) < r


# ------------------------------------------------------------------ him
static func _him(k: Cutter, at: Vector2, t: float, b: int) -> void:
	k.push(at, 0.0, Vector2(SIZE, SIZE))
	k.path(SHOULDERS, Cutter.INK, MARGIN, Cutter.INK)
	k.path(MORION, Cutter.INK, MARGIN, Cutter.INK)
	k.path(FACE, Cutter.INK, MARGIN, Cutter.INK)
	_coat(k)
	_face(k)
	_morion(k)
	if t >= CATCH:
		_arm(k, t)
	k.pop()


## The buff coat: its shoulders lit in long knives, the high collar round his neck.
static func _coat(k: Cutter) -> void:
	k.path(SHOULDERS, Cutter.INK)
	k.cut(Vector2(-520, 318), Vector2(-250, 270), 20.0, Cutter.WHITE, 12.0)
	k.cut(Vector2(250, 270), Vector2(480, 312), 14.0, Cutter.WHITE, -8.0)
	# The gorget at his throat: a steel crescent rimmed in bone, lit along its lower edge,
	# three rivets in it.
	k.path(GORGET, Cutter.INK, 7.0, Cutter.WHITE)
	var gorget := k.through([Vector2(-250, 252), Vector2(-120, 280), Vector2(40, 290), Vector2(200, 278), Vector2(300, 264)], 6)
	k.band(gorget, [0.0, 18.0, 24.0, 20.0, 0.0], Cutter.WHITE)
	for i in 3:
		k.round(Vector2(-110 + 130 * i, 252 + 4 * i), 8.0, Cutter.WHITE, 0.0, Cutter.INK, i + 2.0, 1.0, 8)


## His face in the shade of the brim: the light down the line of his brow and nose, the
## eye a glint under the brow, the cheek; the moustache and the beard, the hairs cut in
## them.
static func _face(k: Cutter) -> void:
	k.path(FACE, Cutter.INK)
	k.band(k.through([Vector2(234, -122), Vector2(242, -76), Vector2(272, -26), Vector2(300, 14), Vector2(284, 46)], 4), [0.0, 12.0, 18.0, 16.0, 0.0], Cutter.WHITE)
	# The brow, heavy over the eye; the eye; the line under it.
	k.band(k.through([Vector2(60, -92), Vector2(130, -84), Vector2(206, -62)], 3), [0.0, 16.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(130, -50), Vector2(190, -40), 13.0, Cutter.WHITE, 2.0)
	k.cut(Vector2(124, -14), Vector2(176, 0), 6.0, Cutter.WHITE, -4.0)
	# The cheek over the moustache, the jaw under it.
	k.band(k.through([Vector2(-80, -14), Vector2(10, -34), Vector2(84, -18)], 3), [0.0, 14.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-200, 40), Vector2(-196, 110), Vector2(-150, 170)], 3), [0.0, 10.0, 0.0], Cutter.WHITE)
	# The moustache: its hairs cut along it, out to both ends.
	k.path(MOUSTACHE, Cutter.WHITE, 6.0, Cutter.INK)
	k.cut(Vector2(240, 84), Vector2(110, 82), 5.0, Cutter.INK, 6.0)
	k.cut(Vector2(288, 104), Vector2(350, 70), 5.0, Cutter.INK, -6.0)
	# The beard, broad under the moustache and down to its point, its hairs cut in it.
	k.path(BEARD, Cutter.WHITE, 6.0, Cutter.INK)
	k.cut(Vector2(214, 132), Vector2(250, 250), 5.0, Cutter.INK, -3.0)
	k.cut(Vector2(248, 126), Vector2(260, 238), 5.0, Cutter.INK, 2.0)


## The morion: the brim's edge cut thick all along and up to both points, the dome lit
## where it turns, the comb standing up out of it, its edge lit and roped, a band of
## rivets where it meets the dome.
static func _morion(k: Cutter) -> void:
	k.path(MORION, Cutter.INK)
	# The brim, its rolled edge thick under him and thinning out to both points.
	k.band(k.through([Vector2(-426, -402), Vector2(-366, -276), Vector2(-240, -184), Vector2(-90, -120), Vector2(70, -120), Vector2(236, -140), Vector2(352, -256), Vector2(436, -412)], 5), [0.0, 26.0, 38.0, 44.0, 44.0, 38.0, 26.0, 0.0], Cutter.WHITE, 6.0, Cutter.INK)
	# The top of the brim catching the light, up into both points.
	k.band(k.through([Vector2(-404, -380), Vector2(-344, -320), Vector2(-266, -268), Vector2(-150, -232), Vector2(-60, -222)], 5), [0.0, 28.0, 36.0, 26.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(100, -226), Vector2(240, -252), Vector2(344, -304), Vector2(414, -390)], 5), [0.0, 34.0, 32.0, 0.0], Cutter.WHITE)
	# Where the brim turns up into the dome.
	k.band(k.through([Vector2(-250, -276), Vector2(-120, -256), Vector2(40, -252), Vector2(180, -262), Vector2(250, -280)], 5), [0.0, 9.0, 10.0, 9.0, 0.0], Cutter.WHITE)
	# The rivets round the foot of the skull.
	for i in 5:
		k.round(Vector2(-180 + 88 * i, -300 + absf(i - 2.0) * 4.0), 8.0, Cutter.WHITE, 0.0, Cutter.INK, i + 1.0, 1.0, 8)
	# The skull and the comb are one piece of steel: one lit edge from the back of the
	# skull up over the comb and down the front, roped along the comb.
	var ridge := k.through([Vector2(-262, -262), Vector2(-244, -326), Vector2(-186, -372), Vector2(-176, -470), Vector2(-90, -566), Vector2(-10, -604), Vector2(70, -566), Vector2(152, -480), Vector2(168, -380), Vector2(226, -338), Vector2(252, -270)], 8)
	k.band(ridge, [0.0, 12.0, 18.0, 24.0, 28.0, 30.0, 28.0, 24.0, 22.0, 20.0, 0.0], Cutter.WHITE, 6.0, Cutter.INK)
	for i in 11:
		var u := 0.2 + 0.06 * i
		var p := Cutter.along(ridge, u)
		var n := Cutter.way(ridge, u).orthogonal()
		k.cut(p - n * 16.0, p + n * 4.0, 7.0, Cutter.INK)
	# The shine down the face of the comb and on into the skull.
	k.band(k.through([Vector2(-50, -546), Vector2(30, -544), Vector2(90, -488), Vector2(112, -404), Vector2(176, -334)], 5), [0.0, 40.0, 42.0, 28.0, 0.0], Cutter.WHITE)


## Where his fist is on the haft, by the clock.
static func _fist(t: float) -> Vector2:
	if t < CATCH + 0.25:
		return Vector2(1120, -40 + float(Cutter.pose(t, CATCH, [460.0, 200.0, -30.0, 0.0])))
	if t < DRAW:
		return Vector2(1120, -40)
	if t < HURL:
		return Cutter.pose(t, DRAW, [Vector2(1120, -150), Vector2(1140, -300)])
	if t < STRIKE:
		return Cutter.pose(t, HURL, [Vector2(1170, -300), Vector2(1150, -170)])
	return Vector2(900, 170)


## His far arm out to the spade in its buff sleeve, the gauntlet's cuff flared; his fist
## round the haft.
static func _arm(k: Cutter, t: float) -> void:
	var fist := _fist(t)
	var elbow := Vector2(700, 300).lerp(fist, 0.25) + Vector2(40, 60)
	var d := (fist - elbow).normalized()
	var n := d.orthogonal()
	var wrist := fist - d * 80.0
	var arm := k.through([Vector2(420, 300), elbow, wrist], 8)
	var widths := [200.0, 160.0, 130.0]
	k.band(arm, widths, Cutter.INK, MARGIN, Cutter.INK)
	k.push(fist)
	k.path(FIST, Cutter.INK, MARGIN, Cutter.INK)
	k.pop()
	k.band(arm, widths, Cutter.INK)
	k.band(k.through([Vector2(480, 222), elbow + n * 66.0, wrist + n * 52.0 - d * 40.0], 5), [0.0, 18.0, 16.0, 0.0], Cutter.WHITE)
	k.cut(elbow + n * 40.0 - d * 20.0, elbow - n * 10.0 + d * 30.0, 8.0, Cutter.WHITE, -3.0)
	# Folds across the forearm, lit on their upper lips.
	for i in 2:
		var c := elbow.lerp(wrist, 0.35 + 0.3 * i)
		k.cut(c + n * 54.0, c - n * 30.0 + d * 26.0, 9.0, Cutter.WHITE, 6.0)
	# The gauntlet's cuff, flared and turned back.
	var cuff := [wrist - d * 20.0 + n * 80.0, wrist + d * 30.0 + n * 62.0, wrist + d * 30.0 - n * 62.0, wrist - d * 20.0 - n * 80.0]
	k.mass(cuff, Cutter.INK, 6.0, Cutter.INK)
	k.band([cuff[1], cuff[2]], [12.0, 12.0], Cutter.WHITE)
	k.band([cuff[0], cuff[1]], [10.0, 6.0], Cutter.WHITE)
	k.push(fist)
	k.path(FIST, Cutter.INK, 6.0, Cutter.WHITE)
	for y: float in [-52.0, -24.0, 4.0]:
		k.cut(Vector2(94, y), Vector2(6, y + 5.0), 10.0, Cutter.WHITE, -3.0)
	for y: float in [-74.0, -46.0, -18.0, 12.0]:
		k.cut(Vector2(70, y - 6.0), Vector2(90, y + 2.0), 6.0, Cutter.WHITE, 2.0)
	k.cut(Vector2(-58, -50), Vector2(-56, 40), 9.0, Cutter.WHITE, -6.0)
	var thumb := k.through([Vector2(-70, -4), Vector2(-62, -56), Vector2(-30, -86), Vector2(20, -96), Vector2(50, -92)], 5)
	k.band(thumb, [44.0, 40.0, 34.0, 26.0, 14.0], Cutter.INK, 6.0, Cutter.INK)
	k.band(k.through([Vector2(-92, -20), Vector2(-84, -66), Vector2(-46, -104), Vector2(6, -116)], 5), [0.0, 10.0, 11.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(26, -102), Vector2(52, -94), 9.0, Cutter.WHITE, 2.0)
	k.pop()


# ------------------------------------------------------------------ the spade
## How the spade lies, by the clock: where the foot of its blade is, which way the blade
## points, how big (it grows as he drives it at us).
static func _grip(t: float, up: float) -> Array:
	var fist := AT + Vector2(0, up) + _fist(t) * SIZE
	if t < DRAW:
		return [fist, -0.6, 1.0]
	if t < HURL:
		return [fist, Cutter.pose(t, DRAW, [-0.62, -0.5]), 1.0]
	return [fist, Cutter.pose(t, HURL, [1.95, 2.45]), Cutter.pose(t, HURL, [1.1, 1.3])]


## The spade in his fist: the haft through it, the blade up beyond it.
static func _spade_held(k: Cutter, t: float, up: float, b: int) -> void:
	var g := _grip(t, up)
	var fist: Vector2 = g[0]
	var turn: float = g[1]
	var size: float = g[2]
	var foot := fist + Vector2(0, -150.0 * size).rotated(turn)
	_spade(k, foot, turn, size, HAFT, b)
	# His fist over the haft again, so the haft goes through it.
	k.push(AT + Vector2(0, up), 0.0, Vector2(SIZE, SIZE))
	k.push(_fist(t))
	k.path(FIST, Cutter.INK, 6.0, Cutter.WHITE)
	for y: float in [-52.0, -24.0, 4.0]:
		k.cut(Vector2(94, y), Vector2(6, y + 5.0), 10.0, Cutter.WHITE, -3.0)
	k.cut(Vector2(-58, -50), Vector2(-56, 40), 9.0, Cutter.WHITE, -6.0)
	var thumb := k.through([Vector2(-70, -4), Vector2(-62, -56), Vector2(-30, -86), Vector2(20, -96), Vector2(50, -92)], 5)
	k.band(thumb, [44.0, 40.0, 34.0, 26.0, 14.0], Cutter.INK, 6.0, Cutter.INK)
	k.band(k.through([Vector2(-92, -20), Vector2(-84, -66), Vector2(-46, -104), Vector2(6, -116)], 5), [0.0, 10.0, 11.0, 0.0], Cutter.WHITE)
	k.pop()
	k.pop()


## How long the haft is behind the blade, to the grip.
const HAFT := 460.0


## A spade, the foot of its blade at `foot`, the blade toward `turn`, `haft` of haft
## behind it to the D of its grip: the blade rimmed thick, its iron edge in the hunter's
## ink, a rib up it, the haft lit down one side.
static func _spade(k: Cutter, foot: Vector2, turn: float, size: float, haft: float, _b: int) -> void:
	k.push(foot, turn, Vector2(size, size))
	k.band([Vector2(0, 10), Vector2(0, haft)], [30.0, 26.0], Cutter.INK, MARGIN * 0.6, Cutter.INK)
	k.path(BLADE, Cutter.INK, MARGIN * 0.6, Cutter.INK)
	k.push(Vector2(0, haft))
	k.path(GRIP, Cutter.INK, MARGIN * 0.6, Cutter.INK)
	k.path(GRIP, Cutter.INK, 5.0, Cutter.WHITE)
	k.path(GRIP_HOLE, Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-34, 56), Vector2(30, 56)], [7.0, 6.0], Cutter.WHITE)
	k.pop()
	k.band([Vector2(0, 10), Vector2(0, haft)], [30.0, 26.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-8, 30), Vector2(-6, haft - 30.0)], [10.0, 8.0], Cutter.WHITE)
	k.path(BLADE, Cutter.INK, 12.0, Cutter.WHITE)
	k.mass([Vector2(-58, -178), Vector2(58, -178), Vector2(66, -148), Vector2(-66, -148)], Cutter.FOE, 4.0, Cutter.INK)
	k.band(k.through([Vector2(0, 0), Vector2(2, -70), Vector2(0, -136)], 3), [18.0, 12.0, 0.0], Cutter.WHITE)
	k.mass([Vector2(-50, -14), Vector2(-54, -80), Vector2(-50, -138), Vector2(-14, -142), Vector2(-12, -76), Vector2(-14, -10)], Cutter.WHITE)
	# The socket where blade meets haft.
	k.band([Vector2(-22, 6), Vector2(22, 6)], [16.0, 16.0], Cutter.WHITE, 4.0, Cutter.INK)
	k.pop()


## It bites: one drawing the other way round, the blade in the page.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 160.0, 1400.0, 41, 9.0, Cutter.INK, 0.0, TAU, 1.3)
	k.push(hit - Vector2(0, -170.0 * 1.6).rotated(PI + 0.3), PI + 0.3, Vector2(1.6, 1.6))
	k.path(BLADE, Cutter.INK)
	k.band([Vector2(0, 10), Vector2(0, HAFT)], [30.0, 26.0], Cutter.INK)
	k.pop()


## Where it bit the spade stands in the page by itself; the trench gapes out of the bite
## to the edge, its lips lit and broken, clods tumbling into it; short cracks run out of
## the bite the other ways.
static func _trench(k: Cutter, t: float, b: int) -> void:
	var open: float = k.pose(t, STRIKE + 0.083, [0.35, 0.65, 0.88, 1.0])
	var hit := _hit(k.half)
	var lips := _lips(hit, k.half, open)
	var upper: Array = lips[0]
	var lower: Array = lips[1]
	var ring := upper.duplicate()
	for i in range(lower.size() - 1, 0, -1):
		ring.append(lower[i])
	k.mass(ring, Cutter.INK, 10.0, Cutter.INK)
	# The lips: the far one lit thick along its broken edge, the near one thinner.
	k.band(upper, _lip_widths(upper.size(), 20.0 + 16.0 * open, 1), Cutter.WHITE)
	k.band(lower, _lip_widths(lower.size(), 8.0 + 6.0 * open, 2), Cutter.WHITE)
	for i in 5:
		var u := 0.2 + 0.16 * i
		var p := Cutter.along(upper, u).lerp(Cutter.along(lower, u), 0.3 + 0.4 * k.roll(i, 3.0 + b % 2))
		_clod(k, p + Vector2(0, 10.0 * (b % 2)), 0.6 + 0.5 * k.roll(i, 4.0), i)
	# Cracks out of the bite the other ways, from under the blade.
	for a: float in CRACKS:
		var line := _crack(hit, a, 270.0 * open)
		k.band(line, [16.0, 13.0, 10.0, 6.0, 0.0], Cutter.WHITE, 4.0, Cutter.INK)
	var turn := PI + 0.3
	_spade(k, hit - Vector2(0, -170.0 * 1.1).rotated(turn), turn, 1.1, HAFT, b)


## How broad a lip's light is, point by point: none at its ends, pinched once.
static func _lip_widths(n: int, w: float, seed_value: int) -> Array:
	var out := []
	for i in n:
		var pinch := i == 0 or i == n - 1 or i == n / 2 + seed_value - 1
		out.append(0.0 if pinch else w * (0.7 + 0.5 * Cutter.roll(i, 61.0 + seed_value)))
	return out


## The ways the cracks run out from the bite (besides the trench), and on out as the cuts
## the page comes apart along.
const CRACKS := [0.65, 3.0, -2.45, -0.85]


## A crack from `hit` toward `a`, this long, wavering.
static func _crack(hit: Vector2, a: float, long: float) -> Array:
	var line := []
	for q in 5:
		var r := long * q / 4.0
		line.append(hit + Vector2.from_angle(a + 0.14 * sin(q * 2.1 + a * 3.0)) * r)
	return line


## The two lips of the trench, from the bite to past the edge, gaping `open`.
static func _lips(hit: Vector2, half: float, open: float) -> Array:
	var upper := []
	var lower := []
	var n := 8
	var far := half + 60.0
	for i in n + 1:
		var u := float(i) / n
		var x := lerpf(hit.x, far, u)
		var mid := hit.y - 70.0 * u + 10.0 * sin(i * 2.7)
		var gape := GAPE * open * pow(u, 0.7) * (0.8 + 0.4 * Cutter.roll(i, 31.0))
		if i == 0:
			upper.append(hit)
			lower.append(hit)
			continue
		upper.append(Vector2(x, mid - gape * 0.5 - 6.0 * Cutter.roll(i, 33.0)))
		lower.append(Vector2(x, mid + gape * 0.5 + 6.0 * Cutter.roll(i, 35.0)))
	return [upper, lower]


# ------------------------------------------------------------------ how it goes
## Where the spade bites: out past his far shoulder, clear of his face.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(470.0, half - 170.0), 360.0)


## The trench, and the rest of the page in five around the bite, cut along the cracks.
static func pieces(half: float) -> Array:
	var hit := _hit(half)
	var lips := _lips(hit, half, 1.0)
	var upper: Array = lips[0]
	var lower: Array = lips[1]
	var far := half * 2.0 + 900.0
	upper.append(Vector2(far, upper[upper.size() - 1].y))
	lower.append(Vector2(far, lower[lower.size() - 1].y))
	var ditch := upper.duplicate()
	for i in range(lower.size() - 1, 0, -1):
		ditch.append(lower[i])
	var out := [ditch]
	var lines := [lower]
	for a: float in CRACKS:
		var line := _crack(hit, a, 270.0)
		var last: Vector2 = line[line.size() - 1]
		line.append(hit + (last - hit).normalized() * far)
		lines.append(line)
	lines.append(upper)
	for s in lines.size() - 1:
		var a: Array = lines[s]
		var z: Array = lines[s + 1]
		var ring := [hit]
		for q in range(1, a.size()):
			ring.append(a[q])
		# Round from the end of the one to the end of the other, far out.
		var a_end: Vector2 = a[a.size() - 1]
		var z_end: Vector2 = z[z.size() - 1]
		var from := (a_end - hit).angle()
		var to := (z_end - hit).angle()
		while to < from:
			to += TAU
		var n := int((to - from) / 0.3) + 1
		for q in range(1, n):
			ring.append(hit + Vector2.from_angle(lerpf(from, to, float(q) / n)) * far * 1.5)
		for q in range(z.size() - 1, 0, -1):
			ring.append(z[q])
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## The trench goes first, dropping into the dark; then the rest tips into it after,
## those nearest it first, each turning down about the bite as it falls.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	var hit := _hit(half)
	if i == 0:
		var s := 1.0 - 0.35 * u
		return Transform2D(0.0, Vector2(s, s), 0.0, hit * (1.0 - s) + Vector2(0, 700.0 * u * u))
	var wait: float = [0.0, 0.1, 0.3, 0.42, 0.22, 0.08][i]
	var v := maxf(0.0, u - wait) / (1.0 - wait)
	var turn: float = [0.0, -0.35, -0.25, 0.3, 0.4, 0.5][i] * v
	var fall := Vector2(0, half * 1.6 * v * v)
	return Transform2D(turn, hit - hit.rotated(turn) + fall)
