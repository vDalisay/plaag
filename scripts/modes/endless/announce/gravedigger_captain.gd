extends RefCounted
## The Gravedigger Captain: he rises from behind a grave mound, its cross leaning in its
## top, his face turned to his work. A morion in profile on his head: its brim a narrow
## crescent turned up into a thin horn fore and aft, its comb one solid roped half-moon
## growing out of a low skull; under it the hook of his nose, a handlebar moustache and a
## spade beard grown from the whole jaw; a gorget hung at his throat over his buff coat. In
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
const AT := Vector2(-110, 352)
const SIZE := 0.56
## Black kept clear round him, in his own units: about 60 px at 3440 wide.
const MARGIN := 48.0
## The black kept round the name, out from the middle and down from this high.
const NAME_TOP := 525.0
## How wide the trench gapes at the edge of the page when it has opened.
const GAPE := 70.0

## His shoulders, broad and square in a buff coat.
const SHOULDERS := "M-800 740 Q-790 430 -660 340 Q-540 286 -360 266 L-170 256 L210 256 L360 266 Q540 286 660 340 Q790 430 800 740Z"
## The morion in profile, as his face is: the brim seen edge on, a narrow boat hugging
## the skull and turned up sharp into a point before and behind him, the points nearly as
## high as the skull; the skull a low dome barely above the brim.
const MORION := "M-300 -396 Q-330 -200 -250 -156 Q0 -104 250 -148 Q382 -196 352 -390 Q330 -240 252 -178 Q236 -206 120 -212 Q0 -220 -120 -214 Q-232 -206 -246 -182 Q-290 -240 -300 -396Z"
## The comb growing straight out of the skull, one solid half-moon of steel nearly the
## skull's length and taller than it, its feet flared into the skull.
const COMB := "M-244 -188 Q-200 -200 -198 -290 Q-196 -470 -90 -566 Q0 -612 90 -566 Q196 -470 198 -290 Q200 -200 244 -186 Q130 -206 0 -210 Q-130 -208 -244 -188Z"
## Along the comb's outer edge from its back foot over to its front.
const COMB_EDGE := [Vector2(-244, -188), Vector2(-225, -199), Vector2(-210, -220), Vector2(-202, -250), Vector2(-198, -290), Vector2(-190, -375), Vector2(-170, -449), Vector2(-136, -513), Vector2(-90, -566), Vector2(-45, -583), Vector2(0, -589), Vector2(45, -583), Vector2(90, -566), Vector2(136, -513), Vector2(170, -449), Vector2(190, -375), Vector2(198, -290), Vector2(202, -250), Vector2(210, -219), Vector2(225, -198), Vector2(244, -186)]
## His face under the brim, turned to our right: the jut of the brow, the hook of the
## nose, the jaw.
const FACE := "M-214 -150 L232 -164 Q244 -112 240 -72 Q266 -30 300 16 Q310 42 280 52 L244 60 Q252 116 246 150 L254 270 Q200 250 150 230 Q40 240 -80 214 Q-180 180 -216 100Z"
## The moustache, swept out from under his nose and up at both ends, the near end
## across his cheek, the far end out past his face.
const MOUSTACHE := "M40 20 Q50 80 130 94 Q200 110 262 110 Q320 104 346 80 Q362 62 366 40 Q346 72 310 78 Q282 72 262 58 Q220 48 170 64 Q110 76 74 56 Q56 38 40 20Z"
## The spade beard in locks grown from the whole line of his jaw, ear to chin, the front
## ones longest, down to its point: [root, bend, tip, how broad at the root].
const LOCKS := [[Vector2(-150, -10), Vector2(-158, 80), Vector2(-120, 166), 28.0], [Vector2(-92, 56), Vector2(-40, 150), Vector2(40, 222), 32.0], [Vector2(-10, 90), Vector2(70, 170), Vector2(150, 252), 34.0], [Vector2(80, 104), Vector2(160, 172), Vector2(222, 272), 36.0], [Vector2(160, 106), Vector2(232, 170), Vector2(252, 288), 36.0], [Vector2(234, 112), Vector2(272, 160), Vector2(266, 236), 24.0]]
## The gorget, a steel crescent hung at his throat, and the lame under it.
const GORGET := "M-316 178 Q-180 250 0 258 Q170 250 304 170 Q256 282 0 306 Q-254 286 -316 178Z"
const LAME := "M-254 262 Q-130 310 0 316 Q130 310 254 254 Q204 322 0 334 Q-204 324 -254 262Z"
## The spade about the foot of its blade: the blade up, its edge across the top.
const BLADE := "M-66 0 Q-72 -64 -68 -140 Q-66 -174 -42 -180 L42 -180 Q66 -174 68 -140 Q72 -64 66 0 Q32 16 0 18 Q-32 16 -66 0Z"
## His fist, the fingers round the haft, their ends bumped down its side.
const FIST := "M-58 -74 Q-62 -92 -36 -94 L52 -94 Q86 -94 92 -76 Q100 -62 86 -52 Q104 -40 88 -24 Q106 -10 88 4 Q102 18 86 30 Q80 56 46 60 L-40 60 Q-66 54 -68 26 L-70 -20 Q-70 -52 -58 -74Z"
## The D of the spade's grip at the end of the haft, and the hole through it.
const GRIP := "M-14 -30 L14 -30 L20 0 Q56 18 54 52 Q52 70 34 72 L-34 72 Q-52 70 -54 52 Q-56 18 -20 0Z"
const GRIP_HOLE := "M-30 30 Q-26 16 -8 14 L8 14 Q26 16 30 30 Q32 44 22 46 L-22 46 Q-32 44 -30 30Z"
## A clod of earth.
const CLOD := "M-20 -8 Q-14 -22 2 -20 Q20 -18 22 -2 Q24 14 6 18 Q-14 20 -20 6Z"
## The grave mound on the left, its ridge from the edge of the page over the top and down
## its near flank: [in from the edge, down].
const MOUND := [Vector2(-60, 330), Vector2(20, 272), Vector2(110, 244), Vector2(200, 256), Vector2(280, 300),
	Vector2(340, 372), Vector2(380, 452), Vector2(400, 540), Vector2(410, 800)]
## How many of its ridge points are lit, the rest lost in the dark under the name.
const RIDGE := 7
## Clods tumbling off its flank: [in from the edge, down, how big].
const TUMBLE := [[326, 318, 1.7], [372, 392, 1.4], [424, 456, 1.15]]
## Stones in its face: [in from the edge, down, turn].
const STONES := [[90, 330, 0.4], [210, 380, 1.9], [60, 450, 2.6]]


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


## The grave behind him on the left: one broad mound of dug earth rising with the page,
## lit thick along its ridge and down its near flank until the dark under the name takes
## it, stones in its face, clods tumbling off it, the cross leaning in its top.
static func _earth(k: Cutter, up: float, b: int) -> void:
	var sink := (1.0 - up) * 420.0
	var reach := clampf((k.half - 400.0) / 460.0, 0.5, 1.0)
	var ridge := []
	for p: Vector2 in MOUND:
		ridge.append(Vector2(-k.half + p.x * reach, p.y + sink))
	var ring := ridge.duplicate()
	ring.append(Vector2(-k.half - 60.0, 800.0 + sink))
	k.mass(ring, Cutter.INK, MARGIN * 0.6, Cutter.INK)
	var lit := []
	for i in RIDGE:
		lit.append(ridge[i])
	k.band(k.through(lit, 4), [0.0, 44.0, 58.0, 60.0, 54.0, 42.0, 26.0, 0.0], Cutter.WHITE)
	# A second, broken light lower in its face where the spade cut it.
	k.band(k.through([ridge[0] + Vector2(10, 70), ridge[1] + Vector2(10, 92), ridge[2] + Vector2(0, 104), ridge[3] + Vector2(-20, 96)], 3), [0.0, 22.0, 24.0, 0.0], Cutter.WHITE)
	k.band(k.through([ridge[3] + Vector2(-10, 150), ridge[4] + Vector2(-50, 130), ridge[5] + Vector2(-70, 100)], 3), [0.0, 22.0, 0.0], Cutter.WHITE)
	k.band(k.through([ridge[0] + Vector2(0, 170), ridge[1] + Vector2(30, 196), ridge[2] + Vector2(30, 214)], 3), [0.0, 22.0, 0.0], Cutter.WHITE)
	for i in STONES.size():
		var q: Array = STONES[i]
		var c := Vector2(-k.half + float(q[0]) * reach, float(q[1]) + sink)
		if not _in_name(k.half, c, 40.0):
			k.push(c, float(q[2]), Vector2(1.3, 1.3))
			k.path("M-16 -6 L4 -14 L18 0 L6 12 L-12 8Z", Cutter.WHITE, 4.0, Cutter.INK)
			k.pop()
	for i in TUMBLE.size():
		var q: Array = TUMBLE[i]
		var c := Vector2(-k.half + float(q[0]) * reach, float(q[1]) + sink + (b % 2) * 4.0)
		if not _in_name(k.half, c, 50.0):
			_clod(k, c, float(q[2]), i)
	_cross(k, ridge[2] + Vector2(6, 12), b)

## A grave's cross, two rough staves lashed, leaning in the heap: lit down one side.
static func _cross(k: Cutter, foot: Vector2, b: int) -> void:
	k.push(foot, -0.16 + (0.01 if b % 2 else 0.0))
	k.band([Vector2(0, 30), Vector2(0, -196)], [24.0, 20.0], Cutter.INK, 8.0, Cutter.INK)
	k.band([Vector2(-64, -140), Vector2(68, -148)], [20.0, 18.0], Cutter.INK, 8.0, Cutter.INK)
	k.band([Vector2(0, 30), Vector2(0, -196)], [24.0, 20.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-64, -140), Vector2(68, -148)], [20.0, 18.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.band([Vector2(-6, 10), Vector2(-5, -186)], [10.0, 9.0], Cutter.WHITE)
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
	k.path(COMB, Cutter.INK, MARGIN, Cutter.INK)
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
	# Both shoulders lit along their tops, out from his neck and down until the name.
	k.band(k.through([Vector2(-660, 344), Vector2(-580, 308), Vector2(-470, 282), Vector2(-370, 266)], 5), [0.0, 32.0, 40.0, 28.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(370, 266), Vector2(480, 280), Vector2(580, 308), Vector2(660, 344)], 5), [0.0, 28.0, 38.0, 32.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(-540, 332), Vector2(-420, 304), 9.0, Cutter.WHITE, 4.0)
	# The gorget hung at his throat: a steel crescent rimmed in bone and lit along its
	# lower edge, and the lame under it.
	k.path(LAME, Cutter.INK, 6.0, Cutter.WHITE)
	k.path(GORGET, Cutter.INK, 7.0, Cutter.WHITE)
	k.band(k.through([Vector2(-286, 206), Vector2(-150, 270), Vector2(0, 290), Vector2(150, 268), Vector2(282, 196)], 6), [0.0, 14.0, 20.0, 14.0, 0.0], Cutter.WHITE)
	for x: float in [-262.0, 250.0]:
		k.round(Vector2(x, 198 + absf(x) * 0.02), 9.0, Cutter.WHITE, 0.0, Cutter.INK, x, 1.0, 8)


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
	# The beard, lock by lock from ear to chin, the grooves between them left black.
	for q: Array in LOCKS:
		var w: float = float(q[3]) * 1.45
		k.band(k.through([q[0], q[1], q[2]], 5), [w * 0.8, w, w * 1.05, w * 0.7, 0.0], Cutter.WHITE)
	# The moustache over it: its hairs cut along it, out to both ends.
	k.path(MOUSTACHE, Cutter.WHITE, 6.0, Cutter.INK)
	k.cut(Vector2(240, 84), Vector2(110, 82), 5.0, Cutter.INK, 6.0)
	k.cut(Vector2(288, 104), Vector2(350, 70), 5.0, Cutter.INK, -6.0)


## The morion in profile: the brim's rolled edge cut thick under him and up both points,
## the top of each point caught so it reads as a plate seen edge on; the comb one solid fin
## of steel in the light, roped along its outer edge, a shade cut down its back.
static func _morion(k: Cutter) -> void:
	k.path(MORION, Cutter.INK)
	k.band(k.through([Vector2(-302, -384), Vector2(-312, -260), Vector2(-282, -180), Vector2(-200, -150), Vector2(0, -134), Vector2(200, -146), Vector2(300, -170), Vector2(356, -250), Vector2(352, -378)], 5), [0.0, 22.0, 34.0, 46.0, 52.0, 46.0, 34.0, 22.0, 0.0], Cutter.WHITE, 6.0, Cutter.INK)
	k.band(k.through([Vector2(350, -384), Vector2(334, -270), Vector2(270, -190)], 4), [0.0, 12.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-298, -390), Vector2(-288, -272), Vector2(-254, -194)], 4), [0.0, 10.0, 0.0], Cutter.WHITE)
	# The comb: solid, its rolled edge a rope cut slantwise all along it, a shade down its back.
	k.path(COMB, Cutter.WHITE)
	var inner := []
	for i in 21:
		var u := 0.13 + 0.037 * i
		inner.append(Cutter.along(COMB_EDGE, u) - Cutter.way(COMB_EDGE, u).orthogonal() * 34.0)
	k.band(inner, [0.0, 7.0, 8.0, 8.0, 8.0, 8.0, 8.0, 8.0, 8.0, 7.0, 0.0], Cutter.INK)
	for i in 20:
		var u := 0.14 + 0.0379 * i
		var p := Cutter.along(COMB_EDGE, u)
		var d := Cutter.way(COMB_EDGE, u)
		var n := d.orthogonal()
		k.cut(p + n * 8.0 + d * 8.0, p - n * 34.0 - d * 8.0, 6.0, Cutter.INK)
	k.band(k.through([Vector2(-158, -280), Vector2(-166, -380), Vector2(-142, -456), Vector2(-96, -505)], 4), [0.0, 12.0, 10.0, 0.0], Cutter.INK)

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
	# The underside of the sleeve, a thinner light.
	k.band(k.through([Vector2(476, 356), elbow - n * 68.0, wrist - n * 54.0 - d * 30.0], 5), [0.0, 14.0, 12.0, 0.0], Cutter.WHITE)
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
