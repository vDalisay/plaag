extends RefCounted
## The Net-Caster: the sea comes up over the street, black, and breaks at the corners of
## the page. He rises out of it shoulders first: the sou'wester with its brim lit along
## its edge, two glints of eye under it and the great beard; a coil of line over his
## near shoulder. He holds up his net gathered, its leads in the hunter's ink, swings
## it back and casts it over us. It falls open across
## the page, and the page tears along its mesh: he hauls the meshes in, and the rest
## of the page falls after them.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
## His head in portraits.gd: the card's, where announcements are off.
const HEAD := "net_caster"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## Where his eyes are, and how big he is drawn about them.
const AT := Vector2(-20, 250)
const SIZE := 0.9
## Black kept clear round him, in his own units: about 60 px at 3440 wide.
const MARGIN := 34.0
## The net cast on the page: how wide it falls, its mesh and the way the mesh lies.
const R := 190.0
const SPAN := 42.0
const MESH := PI * 0.25

## His oilskin smock on hunched shoulders.
const COAT := "M-580 560 Q-570 380 -500 290 Q-440 210 -320 160 L-150 120 L160 120 L230 160 Q340 190 430 290 Q510 390 530 560Z"
## The sou'wester, its brim sloping all round, long down the back of his neck and
## short and dipped in front.
const HAT := "M-330 170 Q-346 60 -300 -30 Q-262 -96 -200 -116 Q-196 -196 -110 -222 Q-10 -246 76 -214 Q130 -192 136 -130 Q186 -118 214 -86 Q232 -62 222 -40 Q150 -64 60 -70 Q-120 -66 -220 -10 Q-282 50 -300 168Z"
## His face in the shadow of the brim, the nose standing out of it.
const FACE := "M-160 -66 L130 -70 Q154 -30 156 12 L178 44 L150 58 L150 120 L-150 120 Q-170 40 -160 -66Z"
## The beard, from under the brim down over his chest, ending in uneven locks.
const BEARD := "M-172 -44 Q-184 40 -176 130 L-198 172 L-158 182 L-172 252 L-120 262 L-112 322 L-62 300 L-32 340 L0 314 L40 336 L70 300 L112 318 L130 262 L172 250 L160 190 L198 152 L178 92 Q170 70 150 58 Q120 50 100 54 Q60 60 0 50 Q-60 40 -108 18 Q-140 -12 -148 -46Z"
## His fist round the gathered net, the fingers stacked, their ends bumped down its side.
const FIST := "M-58 -74 Q-62 -92 -36 -94 L52 -94 Q86 -94 92 -76 Q100 -62 86 -52 Q104 -40 88 -24 Q106 -10 88 4 Q102 18 86 30 Q80 56 46 60 L-40 60 Q-66 54 -68 26 L-70 -20 Q-70 -52 -58 -74Z"
## The net hanging gathered from his fist, its hem hung with leads; about the fist.
const BAG := "M-22 30 L22 30 Q50 110 100 190 Q150 270 150 330 Q120 356 86 340 Q56 364 22 346 Q-12 366 -46 344 Q-80 360 -106 330 Q-110 260 -70 180 Q-36 110 -22 30Z"
const HEM := [Vector2(-106, 330), Vector2(-46, 344), Vector2(22, 346), Vector2(86, 340), Vector2(150, 330)]
## A lead.
const LEAD := "M-14 -9 Q-14 -12 -10 -12 L10 -12 Q14 -12 14 -8 L14 8 Q14 12 10 12 L-10 12 Q-14 12 -14 8Z"
## The big wave at a corner and the small one before it, x in from the edge and y up
## from the foot of the page: the crest over to its lip, then the hollow under the lip
## and the face down to the foot.
const CRESTS := [[Vector2(-40, -570), Vector2(40, -604), Vector2(130, -582), Vector2(210, -550), Vector2(250, -490), Vector2(258, -458), Vector2(236, -436)],
		[Vector2(-40, -300), Vector2(30, -326), Vector2(100, -310), Vector2(160, -290), Vector2(186, -244), Vector2(190, -222), Vector2(172, -210)]]
const FACES := [[Vector2(236, -436), Vector2(216, -466), Vector2(180, -470), Vector2(146, -452), Vector2(140, -420), Vector2(146, -340), Vector2(220, -270), Vector2(320, -180), Vector2(400, -40), Vector2(420, 40)],
		[Vector2(172, -210), Vector2(158, -234), Vector2(128, -230), Vector2(104, -224), Vector2(112, -180), Vector2(130, -100), Vector2(200, -20), Vector2(210, 40)]]

static var _made := {}
static var _guard := Mutex.new()


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_rises(k, k.pose(t, 0.0, [0.3, 0.72, 1.1]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [-12.0, 8.0, -3.0, 0.0]), k.pose(t, STRIKE + 0.083, [-14.0, 9.0, -3.0, 0.0]))
	k.push(jolt)
	_sea(k, t, b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_him(k, AT + Vector2(0, up), t, b)
	if t >= STRIKE + 0.083:
		_lying(k, t)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t)
	if t >= 1.5:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ the sea
## The sea comes up over the street, black, its crests curling over in bone.
static func _rises(k: Cutter, up: float, f: int) -> void:
	var crest := 780.0 - 840.0 * up
	var ring := [Vector2(k.half + 60, 800), Vector2(-k.half - 60, 800)]
	var n := 10
	for i in n + 1:
		var x := lerpf(-k.half - 60, k.half + 60, float(i) / n)
		ring.append(Vector2(x, crest + 50.0 * sin(i * 2.1 + f * 1.4) + 30.0 * (k.roll(i, 3.0 + f) - 0.5)))
	k.mass(ring, Cutter.INK, 8.0, Cutter.WHITE)
	# The foam thrown over at the top of each crest.
	for i in range(1, n, 2):
		var p: Vector2 = ring[i + 2]
		k.cut(p + Vector2(-36, 4), p + Vector2(30, 34), 14.0, Cutter.WHITE, 18.0)
		k.cut(p + Vector2(-10, -2), p + Vector2(44, 12), 8.0, Cutter.WHITE, 10.0)


## The sea breaking at the corners of the page behind him: a big wave curling over at
## his near side, a smaller one at his far side, lower.
static func _sea(k: Cutter, t: float, b: int) -> void:
	var lift: float = k.pose(t, 0.25, [300.0, 120.0, 30.0, 0.0])
	var room := clampf((k.half - 420.0) / 440.0, 0.5, 1.0)
	k.push(Vector2(-k.half, 720.0 + lift), 0.0, Vector2(room, room * 1.25))
	_waves(k, b)
	k.pop()
	k.push(Vector2(k.half, 740.0 + lift * 1.3), 0.0, Vector2(-0.8 * room, 0.9 * room))
	_waves(k, b + 1)
	k.pop()


static func _waves(k: Cutter, b: int) -> void:
	var sway := 5.0 if b % 2 else -5.0
	for w in 2:
		var crest: Array = CRESTS[w]
		var face: Array = FACES[w]
		var ring := [Vector2(-40, 40)]
		ring.append_array(crest)
		ring.append_array(face.slice(1))
		k.mass(ring, Cutter.INK)
		var big := 1.0 if w == 0 else 0.75
		k.band(k.through(crest, 4), [3.0, 13.0 * big, 20.0 * big, 26.0 * big, 23.0 * big, 15.0 * big, 4.0], Cutter.WHITE)
		k.band(k.through(face, 3), [3.0, 9.0, 13.0, 11.0, 15.0, 11.0, 8.0, 5.0, 2.0], Cutter.WHITE)
	# The lip of the big one thrown over in claws of foam, the water lines in its face.
	var lip := [Vector2(150, -578), Vector2(214, -546), Vector2(250, -500), Vector2(258, -462)]
	for i in 4:
		var p: Vector2 = lip[i]
		k.cut(p, p + Vector2(10 + sway - i * 4.0, 34 + i * 6.0), 12.0 - i, Cutter.WHITE, 8.0)
	k.cut(Vector2(150, -400), Vector2(300, -230), 10.0, Cutter.WHITE, -26.0)
	k.cut(Vector2(186, -440), Vector2(258, -350), 6.0, Cutter.WHITE, -10.0)
	# And the small one's.
	k.cut(Vector2(160, -300), Vector2(196 + sway, -262), 9.0, Cutter.WHITE, 6.0)
	k.cut(Vector2(120, -150), Vector2(210, -88), 7.0, Cutter.WHITE, -10.0)

# ------------------------------------------------------------------ him
static func _him(k: Cutter, at: Vector2, t: float, b: int) -> void:
	k.push(at, 0.0, Vector2(SIZE, SIZE))
	# The dark kept clear round him first, so he stands off the sea as one shape.
	k.path(COAT, Cutter.INK, MARGIN, Cutter.INK)
	k.path(HAT, Cutter.INK, MARGIN, Cutter.INK)
	k.path(BEARD, Cutter.INK, MARGIN, Cutter.INK)
	k.path(COAT, Cutter.INK)
	_coat(k)
	k.path(FACE, Cutter.INK)
	_face(k)
	_beard(k)
	k.path(HAT, Cutter.INK)
	_hat(k)
	if t >= CATCH:
		_arm(k, t, b)
	k.pop()


## The smock wet along its shoulders; the line coiled over his near shoulder.
static func _coat(k: Cutter) -> void:
	k.band(k.through([Vector2(-560, 330), Vector2(-500, 262), Vector2(-420, 214), Vector2(-340, 176)], 5), [0.0, 12.0, 14.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(232, 164), Vector2(330, 196), Vector2(410, 262)], 5), [0.0, 11.0, 0.0], Cutter.WHITE)
	var peg := Vector2(-330, 168)
	for i in 3:
		var tilt := -0.55 + 0.26 * i
		var tall := 150.0 + 10.0 * i
		var wide := 44.0 + 6.0 * i
		var loop := []
		for j in 15:
			var a := lerpf(-PI * 0.5 + 0.5, PI * 1.5 - 0.3, j / 14.0)
			loop.append(peg + (Vector2(cos(a) * wide, (sin(a) + 1.0) * tall * 0.5)).rotated(tilt))
		k.band(loop, [6.0, 15.0, 16.0, 15.0, 6.0], Cutter.WHITE, 4.0, Cutter.INK)
		for j in range(2, 14, 2):
			var p: Vector2 = loop[j]
			var q: Vector2 = loop[j + 1]
			var along := (q - p).normalized()
			k.cut(p - along.orthogonal() * 9.0 - along * 4.0, p + along.orthogonal() * 9.0 + along * 6.0, 4.0, Cutter.INK)
	# Its end hanging out of the coil, frayed.
	var tail := k.through([peg + Vector2(-30, 120), peg + Vector2(-96, 150), peg + Vector2(-150, 140)], 4)
	k.band(tail, [14.0, 14.0, 12.0, 6.0], Cutter.WHITE, 4.0, Cutter.INK)
	for i in 3:
		var end: Vector2 = tail[tail.size() - 1]
		k.cut(end, end + Vector2(-26, -12 + i * 12), 5.0, Cutter.WHITE)

## The face in the shadow of the brim: a glint of each eye, the ridge of the nose.
static func _face(k: Cutter) -> void:
	k.cut(Vector2(-64, 0), Vector2(-28, 6), 10.0, Cutter.WHITE, -3.0)
	k.cut(Vector2(40, -2), Vector2(66, 2), 8.0, Cutter.WHITE, -2.0)
	k.cut(Vector2(100, -26), Vector2(160, 40), 13.0, Cutter.WHITE, -5.0)


## The beard in bone round the dark of his face, the moustache parted from it, the
## locks parted where they end.
static func _beard(k: Cutter) -> void:
	k.path(BEARD, Cutter.WHITE, 5.0, Cutter.INK)
	k.cut(Vector2(104, 72), Vector2(-40, 92), 9.0, Cutter.INK, -8.0)
	k.cut(Vector2(118, 74), Vector2(160, 104), 6.0, Cutter.INK, -3.0)
	var ends := [[Vector2(-140, 262), Vector2(-126, 166), 11.0], [Vector2(-86, 314), Vector2(-74, 212), 13.0],
			[Vector2(-14, 334), Vector2(-4, 220), 14.0], [Vector2(56, 322), Vector2(62, 206), 12.0],
			[Vector2(120, 286), Vector2(112, 184), 11.0], [Vector2(168, 212), Vector2(150, 132), 9.0],
			[Vector2(-178, 168), Vector2(-150, 100), 9.0]]
	for i in ends.size():
		var e: Array = ends[i]
		k.cut(e[0], e[1], e[2], Cutter.INK, 6.0 * (k.roll(i, 4.0) - 0.5))
	# The run of the hair down from the moustache, a few long grooves, none alike.
	var runs := [[Vector2(-124, 70), Vector2(-132, 140), Vector2(-112, 214)], [Vector2(-66, 108), Vector2(-58, 176), Vector2(-74, 250)],
			[Vector2(8, 112), Vector2(22, 184), Vector2(2, 262)], [Vector2(84, 104), Vector2(100, 160), Vector2(86, 226)],
			[Vector2(150, 110), Vector2(160, 160), Vector2(146, 196)]]
	for i in runs.size():
		var run: Array = runs[i]
		var wide := 6.0 + 2.0 * k.roll(i, 9.0)
		k.band(k.through(run, 4), [0.0, wide, wide * 0.8, 0.0], Cutter.INK)

## The brim lit along its edge from the back of his neck round to the front; the
## crown lit along its back.
static func _hat(k: Cutter) -> void:
	k.band(k.through([Vector2(-304, 164), Vector2(-292, 60), Vector2(-236, -6), Vector2(-150, -50), Vector2(0, -66), Vector2(120, -62), Vector2(200, -46), Vector2(224, -40)], 6), [6.0, 18.0, 22.0, 24.0, 22.0, 18.0, 12.0, 4.0], Cutter.WHITE)
	k.band(k.through([Vector2(-196, -124), Vector2(-178, -186), Vector2(-120, -218), Vector2(-40, -236)], 5), [0.0, 17.0, 19.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-338, 140), Vector2(-344, 50), Vector2(-304, -34)], 4), [0.0, 10.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(-16, -246), Vector2(74, -220), Vector2(128, -170)], 4), [0.0, 13.0, 9.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(142, -128), Vector2(196, -104), Vector2(222, -60)], 4), [0.0, 10.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(-260, 20), Vector2(-226, -60), 7.0, Cutter.WHITE, 4.0)


## Where his far fist is and how it leans, by the clock; whether it has the net.
static func _grip(t: float) -> Array:
	if t < CATCH + 0.25:
		var up: float = Cutter.pose(t, CATCH, [480.0, 200.0, -30.0, 0.0])
		return [Vector2(440, -110 + up), 0.25, true]
	if t < DRAW:
		return [Vector2(440, -110), 0.25, true]
	if t < HURL:
		var back: Array = Cutter.pose(t, DRAW, [[Vector2(500, -140), 0.45], [Vector2(540, -170), 0.65]])
		return [back[0], back[1], true]
	return [Vector2(330, 170), -0.4, false]


## His far arm up, the elbow in, the net hanging gathered from his fist, its leads
## swinging.
static func _arm(k: Cutter, t: float, b: int) -> void:
	var g := _grip(t)
	var fist: Vector2 = g[0]
	var lean: float = g[1]
	var holding: bool = g[2]
	var elbow := fist + Vector2(-110, 150).rotated(lean - 0.25)
	var wrist := fist + (elbow - fist).normalized() * 50.0
	var arm := k.through([Vector2(250, 200), elbow, wrist], 8)
	var d := (wrist - elbow).normalized()
	var n := d.orthogonal()
	k.band(arm, [150.0, 124.0, 100.0], Cutter.INK, MARGIN, Cutter.INK)
	k.band(arm, [150.0, 124.0, 100.0], Cutter.INK)
	# The sleeve wet down its inside from the shoulder, and up the forearm to the wrist.
	k.band(k.through([Vector2(196, 210), elbow + Vector2(-70, 30), elbow + Vector2(-60, -10)], 4), [0.0, 12.0, 0.0], Cutter.WHITE)
	k.cut(elbow + n * 52.0 + d * 20.0, wrist - d * 30.0 + n * 44.0, 10.0, Cutter.WHITE, 3.0)
	k.band([wrist - d * 22.0 + n * 52.0, wrist - d * 22.0 - n * 52.0], [10.0, 12.0], Cutter.WHITE)
	var hang := fist + Vector2(0, 26)
	if holding:
		k.push(hang)
		k.path(BAG, Cutter.INK, MARGIN, Cutter.INK)
		k.pop()
	k.push(fist, lean, Vector2(0.8, 0.8))
	k.path(FIST, Cutter.INK, MARGIN / 0.8, Cutter.INK)
	k.pop()
	if holding:
		_bag(k, hang, b)
	k.push(fist, lean, Vector2(0.8, 0.8))
	# The fist: four fingers stacked, their ends bumped down the far side and parted in
	# bone, its near side lit; the thumb over the front, its nail.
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


## The gathered net hanging: its mesh drawn long, its leads on the hem in the
## hunter's ink.
static func _bag(k: Cutter, hang: Vector2, b: int) -> void:
	var swing := 0.04 if b % 2 else -0.04
	k.push(hang, swing)
	k.path(BAG, Cutter.INK)
	var loops: Array = k._loops(BAG)
	var bag := PackedVector2Array(loops[0])
	for side: float in [-1.0, 1.0]:
		var a := Vector2(side * 0.42, 1.0).normalized()
		var o := a.orthogonal()
		for i in range(-8, 9):
			var mid := Vector2(10, 190) + o * (i * 32.0 + side * 9.0)
			for part: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([mid - a * 280.0, mid + a * 280.0]), bag):
				k.band([part[0], part[part.size() - 1]], [5.0, 5.0], Cutter.WHITE, 3.0, Cutter.INK)
	for i in HEM.size():
		var low: Vector2 = HEM[i]
		k.push(low, 0.2 * (k.roll(i, 3.0) - 0.5))
		k.path(LEAD, Cutter.FOE, 4.0, Cutter.INK)
		k.pop()
	k.pop()

# ------------------------------------------------------------------ the net
## The net's rim: its lead line sagging between the leads.
static func _outline(r: float) -> Array:
	var out := []
	for j in 48:
		var a := TAU * j / 48.0
		var sag := 0.93 + 0.07 * cos(a * 12.0)
		out.append(Vector2.from_angle(a) * r * sag * (0.985 + 0.03 * Cutter.roll(j, 4.0)))
	return out


## A cast net, open, at `at`: its mesh, its lead line and its leads.
static func _net(k: Cutter, at: Vector2, r: float, turn: float, squash: float, ink: int, wide: float, leads: int) -> void:
	k.push(at, 0.0, Vector2(1.0, squash))
	var span := SPAN * r / R
	var m := int(r / span) + 1
	for side in 2:
		var a := Vector2.from_angle(MESH + turn + side * PI * 0.5)
		var o := a.orthogonal()
		for i in range(-m, m + 1):
			var off := i * span
			var inside := r * 0.94
			if absf(off) >= inside - 4.0:
				continue
			var half := sqrt(inside * inside - off * off)
			if ink == Cutter.WHITE:
				k.band([o * off - a * half, o * off + a * half], [wide, wide], ink, 3.0, Cutter.INK)
			else:
				k.band([o * off - a * half, o * off + a * half], [wide, wide], ink)
	var rim := []
	for p: Vector2 in _outline(r):
		rim.append(p.rotated(turn))
	rim.append(rim[0])
	k.band(rim, [wide * 1.6, wide * 1.6], ink if ink == Cutter.INK else Cutter.WHITE, 3.0 if ink == Cutter.WHITE else 0.0, Cutter.INK)
	for j in 12:
		var a := TAU * j / 12.0 + turn
		k.push(Vector2.from_angle(a) * r, a + PI * 0.5)
		k.path(LEAD, leads, 4.0, Cutter.INK)
		k.pop()
	k.pop()


## The net cast, flying open at us.
static func _flying(k: Cutter, t: float) -> void:
	var from := AT + Vector2(540, -170) * SIZE
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.55), from.lerp(hit, 0.85)])
	var r: float = k.pose(t, HURL, [0.75 * R, 1.0 * R])
	var squash: float = k.pose(t, HURL, [0.62, 0.86])
	var turn: float = k.pose(t, HURL, [0.5, 0.2])
	for i in 3:
		var side := Vector2(-0.7, 0.7) * (i - 1) * 40.0
		k.cut(at + Vector2(-0.7, -0.7) * r * 0.9 + side, at + Vector2(-0.7, -0.7) * (r + 90.0 + 30.0 * i) + side, 9.0, Cutter.WHITE)
	_net(k, at, r, turn, squash, Cutter.WHITE, 6.0, Cutter.FOE)


## It falls on us: one drawing the other way round.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, R * 1.1, 1300.0, 36, 9.0, Cutter.INK, 0.0, TAU, 0.8)
	_net(k, hit, R * 1.06, 0.0, 1.0, Cutter.INK, 10.0, Cutter.INK)


## The net lies over the page, the line from it back to his fist; the page starts to
## part along its mesh.
static func _lying(k: Cutter, t: float) -> void:
	var hit := _hit(k.half)
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var wide: float = [5.0, 7.0, 8.0, 9.0][step]
	k.band([_hauled(), hit], [12.0, 8.0], Cutter.WHITE, 4.0, Cutter.INK)
	_net(k, hit, R, 0.0, 1.0, Cutter.WHITE, wide, Cutter.FOE)
	if step >= 2:
		# The knots, where the page gives first.
		var e1 := Vector2.from_angle(MESH)
		var e2 := e1.orthogonal()
		var m := int(R / SPAN) + 1
		for i in range(-m, m + 1):
			for j in range(-m, m + 1):
				var p := e1 * i * SPAN + e2 * j * SPAN
				if p.length() < R * 0.86:
					k.round(hit + p, wide * 0.9, Cutter.WHITE, 0.0, Cutter.INK, i * 7.0 + j, 1.0, 6)


# ------------------------------------------------------------------ how it goes
## Where the net falls: off his face, over his far side.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(470.0, half - 200.0), 290.0)


## Where his fist is when the net has gone: the meshes are hauled to it.
static func _hauled() -> Vector2:
	return AT + Vector2(330, 170) * SIZE


## The meshes of the net cut out of the page, the middle of each, and the rest of the
## page in pieces round the net.
static func _shape(half: float) -> Dictionary:
	_guard.lock()
	if _made.has(half):
		var known: Dictionary = _made[half]
		_guard.unlock()
		return known
	var hit := _hit(half)
	var ring := PackedVector2Array()
	for p: Vector2 in _outline(R):
		ring.append(hit + p)
	var e1 := Vector2.from_angle(MESH)
	var e2 := e1.orthogonal()
	var m := int(R / SPAN) + 1
	var cells := []
	var middles := []
	for i in range(-m, m):
		for j in range(-m, m):
			var o := hit + e1 * i * SPAN + e2 * j * SPAN
			var quad := PackedVector2Array([o, o + e1 * SPAN, o + (e1 + e2) * SPAN, o + e2 * SPAN])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(quad, ring):
				if part.size() < 3:
					continue
				var middle := Vector2.ZERO
				for p in part:
					middle += p
				cells.append(Array(part))
				middles.append(middle / part.size())
	var far := (half * 2.0 + 900.0) * 1.6
	var rest := []
	for s in 8:
		var piece := []
		for j in 7:
			piece.append(ring[(s * 6 + j) % 48])
		piece.append(hit + Vector2.from_angle(TAU * (s * 6 + 6) / 48.0) * far)
		piece.append(hit + Vector2.from_angle(TAU * (s * 6) / 48.0) * far)
		rest.append(piece)
	var made := {"cells": cells, "middles": middles, "rest": rest}
	_made[half] = made
	_guard.unlock()
	return made


static func pieces(half: float) -> Array:
	var g := _shape(half)
	var out: Array = g.cells.duplicate()
	out.append_array(g.rest)
	return out


static func behind(_t: float) -> int:
	return -1


## The meshes go first, hauled in to his fist, the middle of the net before its edge,
## drawing in small as they come; a drawing later the rest of the page falls away.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	var g := _shape(half)
	var cells: int = g.cells.size()
	if i < cells:
		var middle: Vector2 = g.middles[i]
		var wait := 0.14 * (middle - _hit(half)).length() / R
		var v := clampf((u - wait) / (1.0 - wait), 0.0, 1.0)
		var s := 1.0 - 0.72 * v
		return Transform2D((0.5 if i % 2 else -0.4) * v, Vector2(s, s), 0.0, (_hauled() - middle) * v)
	var j := i - cells
	var v := maxf(0.0, u - 0.3) / 0.7
	var out := Vector2.from_angle(TAU * (j * 6 + 3) / 48.0)
	return Transform2D((0.4 if j % 2 else -0.35) * v, out * 150.0 * v + Vector2(0, 900.0 * v * v))
