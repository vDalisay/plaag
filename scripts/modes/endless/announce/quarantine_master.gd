extends RefCounted
## The Quarantine Master: down comes his flag over the street, black, and the light of
## his proclamation breaks out behind it. He rises into it chest first: the great
## three-cornered hat with its brim laced in bone, over the rolled curls of a periwig
## and a face that looks down its nose; the bands at his throat and the chain of office
## on his chest. He holds up the harbour's lock, open, in the hunter's ink, and claps
## it shut on us. The page cracks out from it like a pane;
## the lock drops through and the shards fall after it.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
## His head in portraits.gd: the card's, where announcements are off.
const HEAD := "quarantine_master"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## Where the light breaks out behind him; where his throat is, and how big he is drawn
## about it.
const LIGHT := Vector2(10, 330)
const AT := Vector2(10, 432)
const SIZE := 0.82
## Black kept clear round him, in his own units: about 60 px at 3440 wide.
const MARGIN := 38.0
## How big the lock hangs in the page, and how many cracks run out of it.
const LOCKED := 1.3
const CRACKS := 8
## His coat on the broad shoulders of a big man, chest out.
const COAT := "M-660 340 Q-640 140 -520 60 Q-420 -4 -290 -24 Q-236 -32 -196 -14 L-120 24 L130 24 L206 -16 Q246 -34 300 -26 Q430 -4 532 60 Q652 140 672 340Z"
## The periwig, and the face in the dark of it.
const WIG := "M-266 -212 Q-284 -120 -268 -12 Q-256 26 -206 36 L-130 30 L130 28 L204 32 Q254 22 264 -14 Q282 -140 264 -300 L-40 -200Z"
## The hat, cocked: its near point low and out over his shoulder, the far one swept up
## and back, the front corner dipped over his brow; the round crown standing behind.
const HAT := "M-356 -232 L-300 -262 L-236 -292 L-176 -312 Q-170 -392 -70 -420 Q30 -436 110 -404 Q150 -384 158 -336 L240 -356 L300 -372 L356 -392 L338 -364 Q200 -244 -6 -160 Q-190 -190 -344 -218Z"
## His fist, the fingers stacked round the foot of the lock, their ends bumped down its
## side.
const FIST := "M-58 -74 Q-62 -92 -36 -94 L52 -94 Q86 -94 92 -76 Q100 -62 86 -52 Q104 -40 88 -24 Q106 -10 88 4 Q102 18 86 30 Q80 56 46 60 L-40 60 Q-66 54 -68 26 L-70 -20 Q-70 -52 -58 -74Z"
## The lock: its body and keyhole, about its middle.
const BODY := "M-60 -38 Q-60 -56 -42 -56 L42 -56 Q60 -56 60 -38 L60 38 Q60 56 42 56 L-42 56 Q-60 56 -60 38Z"
const KEYHOLE := "M-8 -12 Q-8 -24 0 -24 Q8 -24 8 -12 Q8 -6 4 -3 L7 22 L-7 22 L-4 -3 Q-8 -6 -8 -12Z"

static var _made := {}
static var _guard := Mutex.new()


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_drops(k, k.pose(t, 0.0, [0.3, 0.72, 1.1]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [14.0, -9.0, 4.0, 0.0]), k.pose(t, STRIKE + 0.083, [-16.0, 10.0, -4.0, 0.0]))
	k.push(jolt)
	_light(k, t, b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_him(k, AT + Vector2(0, up), t, b)
	if t >= STRIKE + 0.083:
		_cracks(k, t)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t)
	if t >= 1.5:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ the page
## His flag comes down over the street like a shutter, its hem flying.
static func _drops(k: Cutter, down: float, f: int) -> void:
	var hem := -60.0 + 860.0 * down
	var ring := [Vector2(-k.half - 60, -60), Vector2(k.half + 60, -60)]
	var n := 9
	var lows := []
	for i in n + 1:
		var x := lerpf(k.half + 60, -k.half - 60, float(i) / n)
		var y := hem + 54.0 * sin(i * 1.7 + f * 1.3) + 30.0 * (k.roll(i, 3.0 + f) - 0.5)
		ring.append(Vector2(x, y))
		lows.append(Vector2(x, y))
	k.mass(ring, Cutter.INK, 8.0, Cutter.WHITE)
	# Its folds, lit, running down out of the top into the hem.
	for i in range(1, n, 2):
		var p: Vector2 = lows[i]
		k.cut(p + Vector2(4, -26), Vector2(p.x + 30.0 * (k.roll(i, 5.0) - 0.5), -60), 14.0 + 6.0 * k.roll(i, 9.0), Cutter.WHITE, 20.0 * (k.roll(i, 2.0) - 0.5))


## The light of his proclamation, broken out behind him.
static func _light(k: Cutter, t: float, b: int) -> void:
	var far: float = k.pose(t, 0.25, [640.0, 1060.0, 1420.0, 1340.0])
	k.rays(LIGHT, 250.0, far, 36, 11.0 + b % 2 * 0.02, Cutter.WHITE, -PI - 0.2, 0.2, 0.52)


# ------------------------------------------------------------------ him
static func _him(k: Cutter, at: Vector2, t: float, b: int) -> void:
	k.push(at, 0.0, Vector2(SIZE, SIZE))
	# The dark kept clear round him first, so hat, wig and shoulders stand off the light
	# as one shape.
	k.path(COAT, Cutter.INK, MARGIN, Cutter.INK)
	k.path(WIG, Cutter.INK, MARGIN, Cutter.INK)
	k.path(HAT, Cutter.INK, MARGIN, Cutter.INK)
	k.path(COAT, Cutter.INK)
	_coat(k)
	_chain(k)
	k.path(WIG, Cutter.INK)
	_face(k)
	_curls(k)
	k.path(HAT, Cutter.INK)
	_hat(k)
	_bands(k)
	if t >= CATCH:
		_arm(k, t)
	k.pop()


## The coat: its shoulders lit along their tops from behind, in long knives.
static func _coat(k: Cutter) -> void:
	k.band(k.through([Vector2(-600, 120), Vector2(-520, 52), Vector2(-430, 4), Vector2(-320, -20), Vector2(-232, -26)], 6), [0.0, 12.0, 14.0, 10.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(214, -24), Vector2(290, -28), Vector2(380, -14)], 5), [0.0, 10.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(-610, 150), Vector2(-440, 26), 14.0, Cutter.WHITE, 14.0)
	k.cut(Vector2(-560, 150), Vector2(-420, 60), 8.0, Cutter.WHITE, 8.0)
	# The fold where the coat breaks over his chest.
	k.cut(Vector2(-150, 48), Vector2(-186, 120), 8.0, Cutter.WHITE, 6.0)


## His chain of office, sagging to his belly: plates and rings in bone.
static func _chain(k: Cutter) -> void:
	var chain := k.through([Vector2(-300, 10), Vector2(-196, 72), Vector2(-80, 110), Vector2(40, 116), Vector2(160, 88), Vector2(262, 34), Vector2(300, 8)], 8)
	for i in 15:
		var u := (i + 0.5) / 15.0
		k.push(k.along(chain, u), k.way(chain, u).angle() + 0.12 * (k.roll(i, 4.0) - 0.5))
		if i % 2:
			k.path("M-22 -14 L21 -16 L24 14 L-19 16Z", Cutter.WHITE, 5.0, Cutter.INK)
			k.cut(Vector2(-13, 1), Vector2(13, -1), 6.0, Cutter.INK)
		else:
			k.round(Vector2.ZERO, 15.0, Cutter.WHITE, 5.0, Cutter.INK, i, 0.8, 10)
			k.round(Vector2(1, 0), 7.0, Cutter.INK, 0.0, Cutter.INK, i + 3.0, 0.8, 7)
		k.pop()


## The face in the dark under the hat, looking down its nose: a heavy lid on each eye,
## the ridge of the nose, a mouth set hard, and the light along his near jowl.
static func _face(k: Cutter) -> void:
	k.cut(Vector2(-106, -121), Vector2(-40, -123), 15.0, Cutter.WHITE, 4.0)
	k.cut(Vector2(30, -125), Vector2(80, -122), 9.0, Cutter.WHITE, 3.0)
	k.cut(Vector2(-12, -112), Vector2(-28, -56), 15.0, Cutter.WHITE, 2.0)
	k.cut(Vector2(-42, -22), Vector2(24, -26), 10.0, Cutter.WHITE, 6.0)
	k.band(k.through([Vector2(-152, -112), Vector2(-150, -64), Vector2(-128, -16), Vector2(-90, 12), Vector2(-48, 20)], 5), [0.0, 10.0, 13.0, 9.0, 0.0], Cutter.WHITE)
	# The far cheek caught thinner, so the face closes on both sides under the hat.
	k.band(k.through([Vector2(120, -108), Vector2(118, -64), Vector2(100, -24), Vector2(70, -2)], 4), [0.0, 7.0, 8.0, 0.0], Cutter.WHITE)


## The curls of the wig, three rolls a side, close on each other; the near ones in the
## light, the far ones smaller.
static func _curls(k: Cutter) -> void:
	for i in 3:
		var out: float = [0.0, 9.0, 3.0][i]
		var c := Vector2(-212.0 - out, -158.0 + i * 56.0)
		k.round(c, 46.0, Cutter.WHITE, 6.0, Cutter.INK, i + 3.0, 0.62, 14)
		# The roll turns in at its outer end.
		k.band(k.through([c + Vector2(4, -17), c + Vector2(-24, -15), c + Vector2(-38, 0), c + Vector2(-24, 15), c + Vector2(-8, 7)], 3), [0.0, 9.0, 12.0, 9.0, 0.0], Cutter.INK)
	for i in 3:
		var out: float = [0.0, 6.0, 2.0][i]
		var c := Vector2(206.0 + out, -150.0 + i * 54.0)
		k.round(c, 40.0, Cutter.WHITE, 5.0, Cutter.INK, i + 7.0, 0.62, 14)
		k.band(k.through([c + Vector2(-4, -15), c + Vector2(20, -13), c + Vector2(32, 0), c + Vector2(20, 13), c + Vector2(6, 6)], 3), [0.0, 8.0, 11.0, 8.0, 0.0], Cutter.INK)
		k.cut(c + Vector2(-38, 8), c + Vector2(-4, 22), 9.0, Cutter.INK, 2.0)


## The hat lit along its back from behind, broken twice; the lace thick along the
## brim's front edges, broken at the corner; a fold down the far wing.
static func _hat(k: Cutter) -> void:
	k.band(k.through([Vector2(-352, -238), Vector2(-300, -267), Vector2(-236, -297), Vector2(-184, -316)], 4), [3.0, 12.0, 14.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-174, -336), Vector2(-150, -392), Vector2(-70, -425), Vector2(30, -439), Vector2(110, -409), Vector2(146, -376)], 6), [0.0, 17.0, 21.0, 18.0, 12.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(184, -346), Vector2(240, -361), Vector2(300, -377), Vector2(352, -395)], 4), [0.0, 13.0, 11.0, 3.0], Cutter.WHITE)
	k.band(k.through([Vector2(-26, -170), Vector2(-96, -184), Vector2(-182, -199), Vector2(-265, -212), Vector2(-342, -225)], 5), [0.0, 24.0, 28.0, 22.0, 4.0], Cutter.WHITE)
	k.band(k.through([Vector2(12, -174), Vector2(93, -217), Vector2(183, -265), Vector2(265, -317), Vector2(332, -362)], 5), [0.0, 24.0, 24.0, 18.0, 4.0], Cutter.WHITE)
	k.cut(Vector2(70, -250), Vector2(290, -364), 9.0, Cutter.WHITE, -6.0)
	k.cut(Vector2(-150, -334), Vector2(-96, -398), 8.0, Cutter.WHITE, 6.0)


## The bands at his throat, under the stock.
static func _bands(k: Cutter) -> void:
	k.band(k.through([Vector2(-58, 22), Vector2(0, 30), Vector2(56, 20)], 4), [8.0, 14.0, 8.0], Cutter.WHITE, 5.0, Cutter.INK)
	k.path("M-32 31 L-5 34 L-9 98 L-40 91Z M5 34 L31 31 L40 89 L8 97Z", Cutter.WHITE, 5.0, Cutter.INK)
	k.cut(Vector2(-20, 44), Vector2(-26, 88), 6.0, Cutter.INK)


## Where his far fist is and how it leans, by the clock; whether it has the lock.
static func _grip(t: float) -> Array:
	if t < CATCH + 0.25:
		var up: float = Cutter.pose(t, CATCH, [480.0, 200.0, -30.0, 0.0])
		return [Vector2(474, -170 + up), -0.14, true]
	if t < DRAW:
		return [Vector2(474, -170), -0.14, true]
	if t < HURL:
		var back: Array = Cutter.pose(t, DRAW, [[Vector2(500, -210), -0.3], [Vector2(520, -246), -0.46]])
		return [back[0], back[1], true]
	return [Vector2(430, -40), 0.35, false]


## His far arm up in its great cuffed sleeve, the lace at his wrist, the lock in his fist.
static func _arm(k: Cutter, t: float) -> void:
	var g := _grip(t)
	var fist: Vector2 = g[0]
	var lean: float = g[1]
	var holding: bool = g[2]
	var elbow := Vector2(566, 120)
	var wrist := fist + (elbow - fist).normalized() * 70.0
	var arm := k.through([Vector2(380, 20), elbow, wrist], 8)
	var d := (wrist - elbow).normalized()
	var n := d.orthogonal()
	var cuff := [wrist - d * 140.0, wrist - d * 40.0]
	k.band(arm, [200.0, 160.0, 130.0], Cutter.INK, MARGIN, Cutter.INK)
	k.band(cuff, [182.0, 196.0], Cutter.INK, MARGIN, Cutter.INK)
	k.push(fist, lean)
	k.path(FIST, Cutter.INK, MARGIN, Cutter.INK)
	if holding:
		_padlock(k, Vector2(6, -138), 1.0, 0.0, true, MARGIN)
	k.pop()
	k.band(arm, [200.0, 160.0, 130.0], Cutter.INK)
	# The sleeve lit along its top and down the outside of the forearm from behind.
	k.band(k.through([Vector2(380, -22), Vector2(470, -10), Vector2(540, 26), Vector2(580, 60)], 5), [0.0, 12.0, 13.0, 0.0], Cutter.WHITE)
	k.cut(elbow - n * 70.0 + d * 30.0, wrist - d * 150.0 - n * 62.0, 10.0, Cutter.WHITE, -3.0)
	# The cuff turned back big: its frilled hem in bone, its outer edge lit.
	k.band(cuff, [182.0, 196.0], Cutter.INK)
	var hem := k.through([wrist - d * 44.0 + n * 100.0, wrist - d * 38.0, wrist - d * 44.0 - n * 100.0], 10)
	k.band(hem, [4.0, 18.0, 10.0, 22.0, 12.0, 24.0, 12.0, 20.0, 9.0, 16.0, 3.0], Cutter.WHITE)
	k.cut(wrist - d * 128.0 - n * 90.0, wrist - d * 60.0 - n * 98.0, 9.0, Cutter.WHITE, -2.0)
	k.push(fist, lean)
	if holding:
		_padlock(k, Vector2(6, -138), 1.0, 0.0, true)
	# The fist round its foot: four fingers stacked, their ends bumped down the far side
	# and parted in bone, its near side lit.
	k.path(FIST, Cutter.INK, 6.0, Cutter.WHITE)
	for y: float in [-52.0, -24.0, 4.0]:
		k.cut(Vector2(94, y), Vector2(6, y + 5.0), 10.0, Cutter.WHITE, -3.0)
	for y: float in [-74.0, -46.0, -18.0, 12.0]:
		k.cut(Vector2(70, y - 6.0), Vector2(90, y + 2.0), 6.0, Cutter.WHITE, 2.0)
	k.cut(Vector2(-58, -50), Vector2(-56, 40), 9.0, Cutter.WHITE, -6.0)
	# The thumb over the front of the first finger, its back lit, its nail.
	var thumb := k.through([Vector2(-70, -4), Vector2(-62, -56), Vector2(-30, -86), Vector2(20, -96), Vector2(50, -92)], 5)
	k.band(thumb, [44.0, 40.0, 34.0, 26.0, 14.0], Cutter.INK, 6.0, Cutter.INK)
	k.band(k.through([Vector2(-92, -20), Vector2(-84, -66), Vector2(-46, -104), Vector2(6, -116)], 5), [0.0, 10.0, 11.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(26, -102), Vector2(52, -94), 9.0, Cutter.WHITE, 2.0)
	k.pop()

# ------------------------------------------------------------------ the lock
## The harbour's padlock with its body at `at`: the body in the hunter's ink (or `ink`),
## the shackle in bone, open or shut. With a margin, only the dark kept round it.
static func _padlock(k: Cutter, at: Vector2, size: float, turn: float, open: bool, margin := 0.0, ink := Cutter.FOE) -> void:
	k.push(at, turn, Vector2(size, size))
	var shackle: Array
	if open:
		shackle = k.through([Vector2(-38, -50), Vector2(-40, -108), Vector2(-16, -146), Vector2(24, -150), Vector2(46, -122), Vector2(50, -82)], 4)
	else:
		shackle = k.through([Vector2(-38, -50), Vector2(-40, -108), Vector2(-20, -146), Vector2(20, -148), Vector2(40, -110), Vector2(40, -50)], 4)
	if margin > 0.0:
		k.band(shackle, [22.0, 22.0], Cutter.INK, margin / size, Cutter.INK)
		k.path(BODY, Cutter.INK, margin / size, Cutter.INK)
		k.pop()
		return
	k.band(shackle, [22.0, 22.0, 20.0], Cutter.INK if ink == Cutter.INK else Cutter.WHITE, 5.0, Cutter.INK)
	k.path(BODY, ink, 5.0, Cutter.INK)
	if ink == Cutter.INK:
		k.path(KEYHOLE, Cutter.WHITE)
	else:
		# Its far side turned into the dark, two rivets and the keyhole.
		k.cut(Vector2(50, -46), Vector2(51, 46), 13.0, Cutter.INK, -2.0)
		k.round(Vector2(-40, -38), 5.0, Cutter.INK, 0.0, Cutter.INK, 2.0, 1.0, 7)
		k.round(Vector2(36, -38), 5.0, Cutter.INK, 0.0, Cutter.INK, 5.0, 1.0, 7)
		k.path(KEYHOLE, Cutter.INK)
	k.pop()


## The lock thrown, coming at us, snapping shut as it comes.
static func _flying(k: Cutter, t: float) -> void:
	var from := AT + (Vector2(520, -246) + Vector2(6, -138)) * SIZE
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.35), from.lerp(hit, 0.75)])
	var size: float = k.pose(t, HURL, [1.2, 1.7])
	var turn: float = k.pose(t, HURL, [-0.5, 0.2])
	var open: bool = k.pose(t, HURL, [true, false])
	var back := Vector2(0.5, -0.86)
	for i in 3:
		var side := back.orthogonal() * (i - 1) * 46.0 * size
		k.cut(at + back * 90.0 * size + side, at + back * (190.0 + 50.0 * i) * size + side * 1.2, 10.0, Cutter.WHITE)
	_padlock(k, at, size, turn, open)


## It strikes: one drawing the other way round.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 150.0, 1300.0, 41, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	_padlock(k, hit + Vector2(0, 50), 1.8, -0.1, false, 0.0, Cutter.INK)


## Where it struck, the lock hangs shut in the page and the page cracks out from it,
## longest where nothing is in the way, a ring of cracks joining them.
static func _cracks(k: Cutter, t: float) -> void:
	var g := _shape(k.half)
	var hit := _hit(k.half)
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var long: float = [90.0, 170.0, 250.0, 330.0][step]
	var reached := []
	for i in CRACKS:
		var line: Array = g.cracks[i]
		var d: Vector2 = (line[1] - line[0]).normalized()
		var reach := 1.0
		if d.y > 0.45:
			reach = 0.55
		elif d.x < -0.6:
			reach = 0.6
		reached.append(long * reach)
		var part := [hit.lerp(line[0], 0.72)]
		part.append_array(_upto(line, long * reach))
		k.band(part, [18.0, 15.0, 10.0, 5.0, 0.0], Cutter.WHITE, 5.0, Cutter.INK)
	if step >= 2:
		for i in CRACKS:
			var j := (i + 1) % CRACKS
			var a: Array = g.cracks[i]
			var e: Array = g.cracks[j]
			if reached[i] < _length(a, 2) or reached[j] < _length(e, 2) or k.roll(i, 6.0) < 0.3:
				continue
			k.band(k.through([a[2], g.mids[i], e[2]], 3), [0.0, 9.0, 11.0, 8.0, 0.0], Cutter.WHITE, 4.0, Cutter.INK)
	_padlock(k, hit, LOCKED, 0.0, false)


# ------------------------------------------------------------------ how it goes
## Where the lock strikes: by his far shoulder, clear of his face.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(440.0, half - 190.0), 250.0)


## How far along a line its point `i` is.
static func _length(line: Array, i: int) -> float:
	var long := 0.0
	for q in i:
		long += (line[q + 1] - line[q]).length()
	return long


## A line cut off `long` along it.
static func _upto(line: Array, long: float) -> Array:
	var out := [line[0]]
	var left := long
	for i in line.size() - 1:
		var a: Vector2 = line[i]
		var e: Vector2 = line[i + 1]
		var step := (e - a).length()
		if step >= left:
			out.append(a.lerp(e, left / maxf(step, 0.001)))
			return out
		out.append(e)
		left -= step
	return out


## The cracks out of the lock: where each starts, its jagged way out past the page, and
## the ring that joins them.
static func _shape(half: float) -> Dictionary:
	_guard.lock()
	if _made.has(half):
		var known: Dictionary = _made[half]
		_guard.unlock()
		return known
	var hit := _hit(half)
	var cracks := []
	for i in CRACKS:
		var a := TAU * (i + 0.3 * (Cutter.roll(i, 2.0) - 0.5)) / CRACKS - PI * 0.5
		var d := Vector2.from_angle(a)
		var r := (100.0 + 112.0 * maxf(0.0, -d.y)) * (0.9 + 0.2 * Cutter.roll(i, 3.0))
		var at := hit + d * r
		var line := [at]
		for s: float in [52.0, 60.0, 78.0, 100.0, 150.0]:
			at += d.rotated(0.36 * (Cutter.roll(i * 7 + line.size(), 5.0) - 0.5)) * s
			line.append(at)
		line.append(at + d * (half * 2.0 + 900.0))
		cracks.append(line)
	var mids := []
	for i in CRACKS:
		var p: Vector2 = cracks[i][2]
		var q: Vector2 = cracks[(i + 1) % CRACKS][2]
		var m := p.lerp(q, 0.5)
		mids.append(m + (m - hit).normalized() * 24.0 * (Cutter.roll(i, 8.0) - 0.4))
	var made := {"cracks": cracks, "mids": mids}
	_made[half] = made
	_guard.unlock()
	return made


## The middle with the lock in it, a ring of shards round it, and the rest of the page in
## shards beyond those.
static func pieces(half: float) -> Array:
	var g := _shape(half)
	var hit := _hit(half)
	var middle := []
	for i in CRACKS:
		middle.append(g.cracks[i][0])
	var out := [middle]
	for i in CRACKS:
		var j := (i + 1) % CRACKS
		var a: Array = g.cracks[i]
		var e: Array = g.cracks[j]
		out.append([a[0], a[1], a[2], g.mids[i], e[2], e[1], e[0]])
	for i in CRACKS:
		var j := (i + 1) % CRACKS
		var a: Array = g.cracks[i]
		var e: Array = g.cracks[j]
		var far: Vector2 = hit + (g.mids[i] - hit).normalized() * (half * 2.0 + 900.0) * 1.6
		out.append([a[2], a[3], a[4], a[5], a[6], far, e[6], e[5], e[4], e[3], e[2], g.mids[i]])
	return out


static func behind(_t: float) -> int:
	return -1


## The lock drops through first with the middle of the page; a drawing later the ring
## of shards falls, and then the rest, each turning as it goes.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i == 0:
		return Transform2D(0.3 * u, Vector2(0, 760.0 * u * u))
	var outer := i > CRACKS
	var wait := 0.36 if outer else 0.16
	var v := maxf(0.0, u - wait) / (1.0 - wait)
	var j := (i - 1) % CRACKS
	var g := _shape(half)
	var out: Vector2 = (g.mids[j] - _hit(half)).normalized()
	return Transform2D((0.5 if j % 2 else -0.4) * v, out * 160.0 * v + Vector2(0, 900.0 * v * v))
