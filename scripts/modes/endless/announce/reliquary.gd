extends RefCounted
## The Reliquary: a house of bones comes up through the page. Its ribs are shut; then
## there are fingers between them, and it opens. The page opens the same way.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 2.3
const OPEN := 1.5
const PETALS := 9
const MIDDLE := Vector2(0, 342)


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.34:
		_rising(k, k.pose(t, 0.0, [560.0, 360.0, 130.0, 0.0]))
		return
	k.sheet(Cutter.INK)
	# Shut and shaken, then a crack, then all of it.
	var o: float = k.pose(t, 1.0, [0.0, 0.05, 0.03, 0.07, 0.05, 0.10])
	if t < 1.0:
		o = 0.0
	if t >= OPEN:
		o = k.pose(t, OPEN, [0.34, 0.80, 1.18, 1.06, 1.12, 1.1])
	var shake := Vector2.ZERO
	if t >= 0.34 and t < OPEN:
		shake = Vector2([0.0, 7.0, -5.0, 0.0, 4.0, -8.0][f % 6], [0.0, -3.0, 4.0, 0.0, -2.0, 2.0][f % 6]) * (0.4 + 0.9 * k.go(t, 0.4, OPEN))
	if t >= 0.84:
		var out: float = lerpf(0.0, 1.0, k.go(t, 0.84, 1.4))
		k.rays(MIDDLE, 120.0 + 120.0 * minf(o, 1.0), 240.0 + 420.0 * out + 700.0 * minf(o, 1.0), 64, 3.0 + b % 2 * 0.02, Cutter.WHITE, 0.0, TAU, 0.8)
	k.push(shake)
	_house(k, o)
	if o > 0.2:
		_saint(k, t, o, b)
	else:
		k.mass([Vector2(-320, 188), Vector2(320, 188), Vector2(300, 590), Vector2(-300, 590)], Cutter.INK)
		if t >= 0.84:
			k.path("M-%d 196 L%d 196 L%d 360 L%d 578 L-%d 578 L-%d 380Z" % [4 + o * 300, 3 + o * 260, 8 + o * 420, 3 + o * 200, 5 + o * 260, 7 + o * 380], Cutter.WHITE)
	_door(k, -1.0, o, f)
	_door(k, 1.0, o * 0.94, f)
	if t >= 1.16:
		_fingers(k, -1.0, o, t, 0.0)
	if t >= 1.32:
		_fingers(k, 1.0, o * 0.94, t, 1.0)
	_roof(k, o)
	# The two fingers on the shrine rise first. They sink as the saint
	# makes its grab through the doors.
	if t < OPEN + 0.45:
		var height: float = k.pose(t, 0.42, [114, 88, 52, 28, 16, 10])
		if t > OPEN:
			height += k.pose(t, OPEN, [0, 14, 38, 70, 99, 130])
		k.push(Vector2(0, height), -0.06)
		k.path("M-30 123L-28 97 -48 60 -34 55 -22 75 -24 14 -8 8 -4 68 10 0 25 4 17 70 36 58 45 74 28 102 26 124Z", Cutter.WHITE, 7, Cutter.INK)
		k.path("M-30 66L-7 92 8 116 -18 98Z M4 76Q41 58 27 83L8 92Z M10 22L20 21 11 25Z", Cutter.INK)
		k.path("M-32 103L28 100 24 117 8 114 2 129 -4 111 -29 122Z", Cutter.FOE)
		k.pop()
	if t >= OPEN + 0.3:
		_hand(k, k.pose(t, OPEN + 0.3, [0.4, 0.8, 1.1, 1.0, 1.0, 1.0, 1.0, 1.02, 1.05, 1.08, 1.12]), b)
	k.pop()
	if t < OPEN:
		_heap(k, 0.0)
	else:
		_heap(k, k.pose(t, OPEN, [10.0, 40.0, 56.0, 50.0]))
	if t >= 1.5:
		k.name_at(Vector2(0, 652), k.pose(t, 1.5, [136.0, 104.0, 110.0]), 0.0)


## A long bone from a to b, its two ends knuckled.
static func _bone(k: Cutter, a: Vector2, e: Vector2, wide: float, ink: int, rim: float, rim_ink: int) -> void:
	var d := (e - a).normalized()
	var n := d.orthogonal()
	var w := wide * 0.5
	k.mass([a + n * w * 1.9 - d * w * 0.6, a + n * w * 1.5 + d * w * 1.4, a + n * w * 0.8 + d * w * 3.4, e + n * w * 0.7 - d * w * 3.4, e + n * w * 1.6 - d * w * 1.2, e + n * w * 2.0 + d * w * 0.5, e + n * w * 0.9 + d * w * 1.3, e - n * w * 0.1 + d * w * 0.4, e - n * w * 1.2 + d * w * 1.2, e - n * w * 2.0 + d * w * 0.1, e - n * w * 1.4 - d * w * 1.7, e - n * w * 0.8 - d * w * 3.6, a - n * w * 0.7 + d * w * 3.2, a - n * w * 1.6 + d * w * 1.2, a - n * w * 1.9 - d * w * 0.4, a - n * w * 0.9 - d * w * 1.2, a - d * w * 0.3, a + n * w * 1.0 - d * w * 1.2], ink, rim, rim_ink)


static func _crag(half: float) -> Array:
	var ring := [Vector2(half + 80, 1400), Vector2(-half - 80, 1400)]
	for i in 25:
		var x := lerpf(-half - 80, half + 80, i / 24.0)
		ring.append(Vector2(x, -30.0 + 70.0 * Cutter.roll(i, 2.0) + absf(x) * 0.16 * (1.0 if i % 2 else 0.4)))
	return ring


## The black earth, with everything that is buried in it going first.
static func _rising(k: Cutter, down: float) -> void:
	k.push(Vector2(0, down))
	for i in 17:
		var x := lerpf(-k.half * 1.02, k.half * 1.02, (i + 0.5 * k.roll(i, 5.0)) / 16.0)
		var lean := (k.roll(i, 7.0) - 0.5) * 150.0
		_bone(k, Vector2(x, 120), Vector2(x + lean, -150.0 - 130.0 * k.roll(i, 3.0)), 24.0 + 14.0 * k.roll(i, 8.0), Cutter.WHITE if i % 3 != 1 else Cutter.INK, 5.0, Cutter.INK if i % 3 != 1 else Cutter.FOE)
	k.mass(_crag(k.half), Cutter.INK, 5.0)
	var top := []
	for i in 13:
		var x := lerpf(-k.half, k.half, i / 12.0)
		top.append(Vector2(x, 70.0 + absf(x) * 0.12))
	k.comb(k.through(top), -130.0, 12.0, 46, 4.0, Cutter.WHITE, 0.2)
	k.pop()


## What lies at its foot: skulls and long bones, pushed apart when it opens.
static func _heap(k: Cutter, spread: float) -> void:
	var ring := [Vector2(-k.half - 60, 800)]
	for i in 27:
		ring.append(Vector2(lerpf(-k.half - 60, k.half + 60, i / 26.0), 584.0 + 18.0 * k.roll(i, 3.0)))
	ring.append(Vector2(k.half + 60, 800))
	k.mass(ring, Cutter.INK, 3.0)
	for i in 14:
		var side := -1.0 if i % 2 else 1.0
		var x := side * (330.0 + spread + 92.0 * (i / 2) * 1.02)
		if absf(x) > k.half + 80.0:
			continue
		if i % 4 < 2:
			var lean := (k.roll(i, 2.0) - 0.5) * 90.0
			_bone(k, Vector2(x - 66, 590 + lean * 0.3), Vector2(x + 58, 572 - lean * 0.4), 17.0, Cutter.WHITE, 5.0, Cutter.INK)
		else:
			k.push(Vector2(x, 566), side * 0.3 * k.roll(i, 5.0), Vector2(0.36, 0.36))
			_skull(k, 0.0, 0)
			k.pop()


## Light from the left: the other side of it is gone.
static func _skull(k: Cutter, jaw: float, lit: int) -> void:
	k.path("M-56 %d L-64 %d Q-44 %d -6 %d Q40 %d 58 %d L58 %d Q30 70 -56 %dZ" % [52 + jaw * 0.6, 92 + jaw, 140 + jaw, 144 + jaw, 138 + jaw, 92 + jaw, 54 + jaw * 0.6, 56 + jaw * 0.6], Cutter.WHITE, 6.0, Cutter.INK)
	k.path("M30 %d L58 %d L58 %d Q34 %d -4 %d Q30 %d 30 %dZ" % [66 + jaw * 0.6, 54 + jaw * 0.6, 92 + jaw, 140 + jaw, 145 + jaw, 120 + jaw, 66 + jaw * 0.6], Cutter.INK)
	if jaw > 4.0:
		k.path("M-46 60 L48 58 L48 %d Q0 %d -50 %dZ" % [80 + jaw, 104 + jaw, 82 + jaw], Cutter.INK)
		for i in 7:
			var x := -44.0 + i * 13.0
			k.mass([Vector2(x, 92.0 + jaw + 6.0 * sin(i * 0.5)), Vector2(x + 10, 92.0 + jaw + 6.0 * sin(i * 0.5)), Vector2(x + 6, 66.0 + jaw - 16.0 * k.roll(i, 3.0))], Cutter.WHITE)
	k.path("M-98 -6 Q-124 -110 -22 -142 Q96 -140 106 -30 Q110 12 86 30 L72 60 L62 88 L54 66 L44 92 L36 70 L26 100 L14 74 L2 102 L-10 76 L-22 100 L-32 74 L-44 92 L-54 66 L-70 60 L-76 34 Q-102 22 -98 -6Z", Cutter.WHITE, 6.0, Cutter.INK)
	# The far side: one black shape with the light let back in by cuts.
	k.path("M40 -138 Q108 -120 106 -30 Q110 12 86 30 L72 60 L62 88 L50 50 Q92 10 66 -60 Q58 -104 40 -138Z", Cutter.INK)
	for c: Array in [[64, -116, 96, -50, 6.0], [78, -70, 98, -14, 5.0], [84, 6, 62, 62, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# Sockets that run up under the brow, cheek hollows, a torn nose.
	k.path("M-92 -44 L-28 -26 Q-8 -14 -16 6 Q-28 30 -52 28 Q-84 24 -84 -8Z M92 -46 L34 -28 Q14 -16 22 4 Q32 26 54 24 Q78 18 84 -10Z", Cutter.INK)
	k.path("M6 4 L-14 50 L-2 44 L6 54 L12 42 L24 46Z", Cutter.INK)
	k.path("M-84 34 Q-58 50 -54 84 L-70 60Z", Cutter.INK)
	for c: Array in [[-94, -50, -60, -116, 10.0], [-70, -56, -34, -126, 6.0], [-40, -50, -14, -100, 5.0], [4, -140, 18, -60, 6.0], [18, -60, 34, -44, 4.0], [-6, -44, 4, -8, 6.0], [-20, -46, -12, -16, 4.0], [26, -50, 14, -10, 4.0], [-88, -2, -70, 32, 6.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], Cutter.INK)
	for i in 7:
		k.cut(Vector2(-48 + i * 15, 56 + 6.0 * k.roll(i, 2.0)), Vector2(-47 + i * 15, 92), 5.0, Cutter.INK)
	if lit > 0:
		k.path("M-80 -26 L-30 -12 Q-36 4 -52 6 Q-70 2 -80 -26Z M78 -28 L36 -14 Q42 2 54 2 Q68 -2 78 -28Z", Cutter.FOE)
		k.cut(Vector2(-52, -22), Vector2(-48, 8), 7.0, Cutter.INK)
		k.cut(Vector2(54, -24), Vector2(52, 6), 7.0, Cutter.INK)

## The frame: two piled posts, neither straight.
static func _house(k: Cutter, o: float) -> void:
	if o > 0.2:
		# What comes out of it: a burst the doors stand black against.
		var out := []
		var far := 0.55 + 0.45 * minf(o, 1.0)
		for i in 60:
			var a := TAU * (i + 0.4 * k.roll(i, 7.0)) / 60.0
			var r: float = (720.0 + 320.0 * k.roll(i, 3.0)) if i % 2 else (430.0 + 90.0 * k.roll(i, 5.0))
			out.append(MIDDLE + Vector2(cos(a) * r, sin(a) * r * 0.66) * far)
		k.mass(out, Cutter.WHITE)
		k.round(MIDDLE, 226.0, Cutter.INK, 0.0, Cutter.INK, 5.0, 1.04, 30)
		k.rays(MIDDLE, 200.0, 420.0, 44, 8.0, Cutter.INK, 0.0, TAU, 1.5)
	for side: float in [-1.0, 1.0]:
		var lean := 14.0 * side + 8.0
		k.mass([Vector2(side * 296 + lean, 170), Vector2(side * 362 + lean, 160), Vector2(side * 384, 640), Vector2(side * 292, 640)], Cutter.INK)
		for i in 9:
			var y := 206.0 + i * 45.0 + 8.0 * side
			var turn := (k.roll(i, 4.0 + side) - 0.5) * 26.0
			_bone(k, Vector2(side * 302 + lean * (1.0 - i / 9.0), y + turn), Vector2(side * (362 + 12.0 * k.roll(i, 3.0)) + lean * (1.0 - i / 9.0), y - turn), 12.0 + 5.0 * k.roll(i, 6.0), Cutter.WHITE, 0.0, Cutter.INK)


## A door of six ribs on its breastbone, hinged at the post.
static func _door(k: Cutter, side: float, o: float, f: int) -> void:
	var near := sin(minf(o, 1.2) * 2.5)
	var free := lerpf(5.0, 540.0, o)
	var shut := o < 0.3
	var ink := Cutter.WHITE if shut else Cutter.INK
	var rim := Cutter.INK if shut else Cutter.WHITE
	var edge := []
	for i in 7:
		edge.append(Vector2(side * (free + 9.0 * k.roll(i, 4.0 + side)), 390.0 + (206.0 + i * 64.0 - 390.0) * (1.0 + 0.34 * near)))
	for i in 6:
		var y := 250.0 + i * 64.0 - 16.0 * k.roll(i, 3.0 + side)
		var e: Vector2 = edge[i].lerp(edge[i + 1], 0.35 + 0.3 * k.roll(i, 2.0))
		var hinge := Vector2(side * 308.0, y - 30.0)
		var up := 26.0 + 14.0 * k.roll(i, 9.0) + 34.0 * near
		var rib := k.through([hinge, hinge.lerp(e, 0.24) + Vector2(side * 26.0 * near, -up), hinge.lerp(e, 0.62) + Vector2(0, -up * 0.62), hinge.lerp(e, 0.9) + Vector2(0, 4), e + Vector2(0, 6)])
		var wide := 24.0 + 10.0 * k.roll(i, 8.0 + side) + 10.0 * near
		if i == 4 and side > 0.0:
			# One is broken short.
			rib = rib.slice(0, 18)
		k.band(rib, [wide * 0.7, wide * 1.1, wide, wide * 0.8, wide * 0.45], ink, 4.0, rim)
		k.cut(rib[2] + Vector2(0, 5), rib[15] + Vector2(0, 7), wide * 0.36, rim, -14.0 * side)
	var out := edge.duplicate()
	for i in 7:
		var p: Vector2 = edge[6 - i]
		out.append(p + Vector2(side * (22.0 + 16.0 * k.roll(i, 6.0)) * (1.0 + 0.4 * near), 0))
	k.mass(out, ink, 4.0, rim)
	for i in 6:
		k.cut(edge[i] + Vector2(side * 10, 8), edge[i] + Vector2(side * 18, 50), 8.0, Cutter.FOE if i % 3 == 1 else rim)

static func _fingers(k: Cutter, side: float, o: float, t: float, late: float) -> void:
	var grip: float = k.pose(t, 1.16 + late * 0.16, [0.4, 0.8, 1.0])
	var free := lerpf(5.0, 540.0, o)
	var big := 1.0 + 0.4 * sin(minf(o, 1.2) * 2.5)
	k.push(Vector2(side * (free - 6.0), 356.0 + 60.0 * late), 0.0, Vector2(side * big, big))
	for i in 4:
		var y := -54.0 + i * 34.0 - 4.0 * k.roll(i, 2.0)
		var long: float = [70.0, 92.0, 86.0, 60.0][i] * grip
		for j in 3:
			var a := Vector2(long * j / 3.0, y - 8.0 * sin(j * 1.2))
			var e := Vector2(long * (j + 0.9) / 3.0, y - 8.0 * sin((j + 0.9) * 1.2) + j * 5.0)
			k.band([a, a.lerp(e, 0.5), e], [19.0 - j * 3, 13.0 - j * 3, 17.0 - j * 5], Cutter.WHITE, 4.0, Cutter.INK)
		k.cut(Vector2(long * 0.94, y + 6), Vector2(long * 1.22, y + 14), 8.0, Cutter.FOE)
	k.pop()


## The gable: two thigh bones longer than a man, crossed at the top; it jumps when the
## doors go.
static func _roof(k: Cutter, o: float) -> void:
	k.push(Vector2(6, 194), 0.02 - 0.07 * minf(o, 1.0))
	k.push(Vector2(0, -22.0 * minf(o, 1.0)))
	k.mass([Vector2(-330, 34), Vector2(-300, -6), Vector2(0, -128), Vector2(310, -10), Vector2(326, 34), Vector2(0, 16)], Cutter.INK)
	for g: Array in [[408, 52, -110, -214, 1.0], [-420, 44, 96, -206, -1.0]]:
		var a := Vector2(g[0], g[1])
		var e := Vector2(g[2], g[3])
		_bone(k, a, e, 42.0, Cutter.WHITE, 7.0, Cutter.INK)
		var d := (e - a).normalized()
		var n: Vector2 = d.orthogonal() * g[4]
		k.band([a + d * 70 + n * 8, a.lerp(e, 0.5) + n * 11, e - d * 60 + n * 8], [0.0, 11.0, 0.0], Cutter.FOE)
		for i in 9:
			var at := a.lerp(e, 0.13 + i * 0.087 + 0.02 * k.roll(i, 3.0))
			k.cut(at - n * 19, at - n * 2 + d * (26.0 + 20.0 * k.roll(i, 5.0)), 6.0, Cutter.INK)
	k.push(Vector2(-4, -24), -0.12, Vector2(0.42, 0.42))
	_skull(k, 0.0, 0)
	k.pop()
	_bone(k, Vector2(-70, 4), Vector2(-206, 14), 14.0, Cutter.WHITE, 0.0, Cutter.INK)
	_bone(k, Vector2(62, -6), Vector2(190, 16), 14.0, Cutter.WHITE, 0.0, Cutter.INK)
	k.pop()
	k.pop()

## Who lives there.
static func _saint(k: Cutter, t: float, o: float, b: int) -> void:
	var jaw: float = k.pose(t, OPEN + 0.16, [0.0, 10.0, 34.0, 58.0, 52.0, 56.0])
	var size: float = k.pose(t, OPEN, [0.7, 0.86, 1.1, 1.02, 1.04, 1.02])
	k.push(Vector2(8, 346), 0.07 - 0.03 * (b % 2), Vector2(size, size))
	# Neck and shoulders in the dark of the house.
	for i in 4:
		k.path("M-22 %d L24 %d L30 %d L-28 %dZ" % [128 + i * 26, 124 + i * 26, 144 + i * 26, 148 + i * 26], Cutter.WHITE)
	_skull(k, jaw, 1)
	k.pop()


## Its hand, out of the page at whoever is looking.
static func _hand(k: Cutter, out: float, b: int) -> void:
	k.push(Vector2(-168, 520), -0.10, Vector2(out * 1.16, out * 1.16))
	k.band(k.through([Vector2(150, 130), Vector2(90, 84), Vector2(34, 44)]), [34.0, 22.0, 34.0], Cutter.WHITE, 7.0, Cutter.INK)
	k.band(k.through([Vector2(110, 150), Vector2(60, 100), Vector2(14, 56)]), [24.0, 14.0, 24.0], Cutter.WHITE, 7.0, Cutter.INK)
	k.path("M62 -14 L4 -42 L-56 -22 L-72 24 L-30 58 L40 64 L68 30Z", Cutter.INK, 5.0)
	var tips := [[-60, -26, -150, -70, -214, -36, -250, 14], [-30, -36, -90, -130, -160, -150, -216, -116], [6, -40, -10, -150, -54, -208, -104, -206], [44, -24, 70, -120, 60, -180, 26, -218], [30, 50, -30, 90, -100, 86, -150, 56]]
	for i in 5:
		var p: Array = tips[i]
		for j in 3:
			var a := Vector2(p[j * 2], p[j * 2 + 1])
			var e := Vector2(p[j * 2 + 2], p[j * 2 + 3])
			e = a.lerp(e, 0.92)
			k.band([a, a.lerp(e, 0.2), a.lerp(e, 0.55), a.lerp(e, 0.85), e], [24.0 - j * 4, 26.0 - j * 4, 14.0 - j * 2, 22.0 - j * 5, 10.0], Cutter.WHITE, 5.0, Cutter.INK)
		var d := Vector2(p[6] - p[4], p[7] - p[5]).normalized()
		k.wedge(Vector2(p[6], p[7]) - d * 6, Vector2(p[6], p[7]) + d * 36, 17.0, Cutter.FOE)
	for c: Array in [[-40, -10, -20, 40, 8.0], [-8, -24, 4, 40, 8.0], [26, -14, 30, 40, 7.0]]:
		k.cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	k.pop()


# ------------------------------------------------------------------ how it goes
static func pieces(half: float) -> Array:
	var out := []
	var far := half + 500.0
	for i in PETALS:
		var a := TAU * (i + 0.3) / PETALS
		var e := TAU * (i + 1.3) / PETALS
		var ring := [MIDDLE]
		for q in 5:
			ring.append(MIDDLE + Vector2(cos(a), sin(a)).rotated((Cutter.roll(q, i + 2.0) - 0.5) * 0.06) * far * (q + 1) / 5.0)
		ring.append(MIDDLE + Vector2(cos(lerpf(a, e, 0.5)), sin(lerpf(a, e, 0.5))) * far * 1.3)
		for q in 5:
			ring.append(MIDDLE + Vector2(cos(e), sin(e)).rotated((Cutter.roll(4 - q, (i + 1) % PETALS + 2.0) - 0.5) * 0.06) * far * (5 - q) / 5.0)
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## Each petal is folded back over the page's edge.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	var a := TAU * (i + 0.8) / PETALS
	return Transform2D(0.10 * u * (1.0 if i % 2 else -1.0), Vector2(cos(a), sin(a)) * (half + 300.0) * u * u)
