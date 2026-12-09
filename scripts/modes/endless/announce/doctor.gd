extends RefCounted
## The Plague Doctor, half-length on the black page: hooded, his long black beak
## and its glass eye turned on us out of the dark of the hood, a flask of his teal
## cure raised under the beak in one glove and his crook in the other, and low
## behind him the town he has been through, cut in fine lines, smoking.
## (ADR 0010: the enemy's black page, cut as densely as the Perk cards.)

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const HORIZON := 470.0
## The flask's middle and the glove round its neck.
const FLASK := Vector2(-468, 462)
const FIST := Vector2(-430, 352)
## The beak, as two bows over and two under (each start, pull, end).
const BEAK_TOP := [Vector2(-50, 176), Vector2(-180, 190), Vector2(-276, 252), Vector2(-324, 286), Vector2(-340, 332)]
const BEAK_UNDER := [Vector2(-340, 332), Vector2(-320, 302), Vector2(-292, 290), Vector2(-176, 266), Vector2(-40, 248)]
const EYE := Vector2(-6, 160)


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	k.sheet(Cutter.INK)
	_sky(k)
	_town(k, b)
	_coat(k)
	_hood(k)
	_mask(k)
	_beak(k)
	_staff(k)
	_far_hand(k)
	_arm(k)
	_flask(k, b)
	_fist(k)
	if t >= 1.5:
		k.name_at(Vector2(0, 656), k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ behind him
## The evening laid in long level strokes over the town, closer and broader as
## they come down to it; the height of the sky left black.
static func _sky(k: Cutter) -> void:
	for i in 18:
		var u := i / 17.0
		var y := HORIZON - 12.0 - pow(u, 1.7) * 220.0
		var n := 2 + int((1.0 - u) * 6.0)
		for j in n:
			var r := i * 17.0 + j
			if Cutter.roll(r, 3.0) < 0.12:
				continue
			var x := lerpf(-k.half - 80.0, k.half + 80.0, (j + Cutter.roll(r, 4.0)) / n)
			var l := lerpf(80.0, 380.0, Cutter.roll(r, 6.0)) * lerpf(1.0, 0.45, u)
			var w := lerpf(4.8, 1.4, u) * lerpf(0.5, 1.0, Cutter.roll(r, 8.0))
			k.cut(Vector2(x - l * 0.5, y + 4.0 * (Cutter.roll(r, 9.0) - 0.5)), Vector2(x + l * 0.5, y + 4.0 * (Cutter.roll(r, 10.0) - 0.5)), w, Cutter.WHITE, 3.0 * (Cutter.roll(r, 11.0) - 0.5))


## The town: gables, a spire, a dome and a round tower behind a wall, cut in fine
## lines with the light on their left, and the smoke of what they burn going up.
static func _town(k: Cutter, b: int) -> void:
	var x := -k.half - 30.0
	var i := 0
	while x < k.half + 30.0:
		var w := lerpf(30.0, 84.0, Cutter.roll(i, 21.0))
		var wall := lerpf(14.0, 52.0, pow(Cutter.roll(i, 22.0), 1.3))
		var roof := lerpf(12.0, 46.0, Cutter.roll(i, 23.0))
		var base := HORIZON + 4.0 + 6.0 * Cutter.roll(i, 24.0)
		_house(k, x, w, wall, roof, 10.0 * (Cutter.roll(i, 25.0) - 0.5), base, i)
		x += w * lerpf(0.7, 1.05, Cutter.roll(i, 26.0))
		i += 1
	# The church on the right: tower, spire, a cross.
	var c := Vector2(minf(600.0, k.half - 50.0), HORIZON + 6.0)
	k.mass([c + Vector2(-26, 0), c + Vector2(-26, -132), c + Vector2(0, -228), c + Vector2(26, -132), c + Vector2(26, 0)], Cutter.INK)
	k.cut(c + Vector2(-24, 2), c + Vector2(-24, -130), 3.4)
	k.cut(c + Vector2(24, 2), c + Vector2(24, -128), 1.8)
	k.cut(c + Vector2(-28, -128), c + Vector2(1, -226), 3.6)
	k.cut(c + Vector2(0, -226), c + Vector2(28, -128), 2.0)
	for q in 4:
		var y := -150.0 - q * 18.0
		var s := 26.0 * (1.0 - (-y - 132.0) / 96.0)
		k.cut(c + Vector2(-s + 3, y), c + Vector2(s * 0.3, y + 2), 1.6)
	k.cut(c + Vector2(-12, -96), c + Vector2(-12, -74), 5.0)
	k.cut(c + Vector2(10, -96), c + Vector2(10, -76), 3.0)
	k.cut(c + Vector2(0, -226), c + Vector2(0, -252), 2.6)
	k.cut(c + Vector2(-8, -242), c + Vector2(8, -241), 2.4)
	# The dome on the left, and a round tower nearer the middle.
	var d := Vector2(maxf(-720.0, -k.half + 70.0), HORIZON + 4.0)
	k.mass([d + Vector2(-48, 0), d + Vector2(-48, -50), d + Vector2(-38, -82), d + Vector2(0, -102), d + Vector2(38, -82), d + Vector2(48, -50), d + Vector2(48, 0)], Cutter.INK)
	var arc := []
	for q in 9:
		arc.append(d + Vector2(0, -52) + Vector2.from_angle(PI + q * PI / 8.0) * Vector2(46, 48))
	k.band(arc, [1.0, 4.0, 4.2, 3.6, 3.0, 2.2, 1.6, 1.0, 0.0], Cutter.WHITE)
	for q in 5:
		var a := PI + (q + 0.6) * PI / 6.0
		k.cut(d + Vector2(0, -52) + Vector2.from_angle(a) * Vector2(44, 46), d + Vector2(0, -60) + Vector2.from_angle(a) * Vector2(14, 22), 1.7)
	k.cut(d + Vector2(-46, -50), d + Vector2(-46, 2), 3.0)
	k.cut(d + Vector2(46, -50), d + Vector2(46, 2), 1.6)
	k.cut(d + Vector2(0, -100), d + Vector2(0, -126), 3.0)
	k.round(d + Vector2(0, -128), 4.0, Cutter.WHITE, 0.0, Cutter.WHITE, 3.0, 1.0, 8)
	var tw := Vector2(maxf(-540.0, -k.half + 200.0), HORIZON + 4.0)
	k.mass([tw + Vector2(-22, 0), tw + Vector2(-22, -86), tw + Vector2(-28, -88), tw + Vector2(0, -142), tw + Vector2(28, -88), tw + Vector2(22, -86), tw + Vector2(22, 0)], Cutter.INK)
	k.cut(tw + Vector2(-20, 2), tw + Vector2(-20, -84), 3.0)
	k.cut(tw + Vector2(-30, -86), tw + Vector2(0, -142), 3.4)
	k.cut(tw + Vector2(0, -142), tw + Vector2(30, -86), 1.8)
	k.cut(tw + Vector2(-6, -60), tw + Vector2(-6, -46), 4.0)
	# The wall in front of them, its battlements broken.
	k.band(k.through([Vector2(-k.half - 40, HORIZON + 20), Vector2(-300, HORIZON + 16), Vector2(200, HORIZON + 22), Vector2(k.half + 40, HORIZON + 18)], 10), [3.0, 3.6, 2.4, 3.0, 2.0], Cutter.WHITE)
	var bx := -k.half - 30.0
	var q2 := 0
	while bx < k.half + 30.0:
		if Cutter.roll(q2, 31.0) > 0.18:
			k.cut(Vector2(bx, HORIZON + 18), Vector2(bx, HORIZON + 8), 4.0)
		bx += lerpf(12.0, 20.0, Cutter.roll(q2, 32.0))
		q2 += 1
	# The smoke of the pyres, rising and leaning off with the wind.
	_smoke(k, Vector2(maxf(-780.0, -k.half + 40.0), HORIZON - 10.0), 1.0, b)
	_smoke(k, Vector2(minf(720.0, k.half - 130.0), HORIZON - 14.0), 2.0, b)
	# The field between: furrows, longer as they come nearer.
	for r in 9:
		var y := HORIZON + 34.0 + pow(r / 8.0, 1.4) * 96.0
		for j in 4:
			var at := lerpf(-k.half, k.half, (j + Cutter.roll(r * 5 + j, 41.0)) / 4.0)
			var l := lerpf(40.0, 160.0, Cutter.roll(r * 5 + j, 42.0)) * lerpf(0.6, 1.4, r / 8.0)
			k.cut(Vector2(at - l * 0.5, y), Vector2(at + l * 0.5, y + 4.0 * (Cutter.roll(r + j, 43.0) - 0.5)), lerpf(1.6, 3.4, r / 8.0), Cutter.WHITE)


## One house: a gable turned to us, or a long roof with its ridge level.
static func _house(k: Cutter, x: float, w: float, wall: float, roof: float, lean: float, base: float, i: int) -> void:
	var y := base - wall
	if Cutter.roll(i, 33.0) < 0.55:
		var ridge := Vector2(x + w * 0.5 + lean, y - roof)
		var left := Vector2(x - 4.0, y + 2.0)
		var right := Vector2(x + w + 4.0, y + 2.0)
		k.mass([Vector2(x, base), left, ridge, right, Vector2(x + w, base)], Cutter.INK)
		k.cut(left, ridge, 3.4)
		k.cut(ridge, right, 1.8)
		for q in 3:
			var from := ridge.lerp(left, 0.25 + q * 0.24)
			k.cut(from, from + (right - ridge) * lerpf(0.4, 0.75, Cutter.roll(i * 3 + q, 27.0)), 1.4)
	else:
		var top := y - roof * 0.6
		k.mass([Vector2(x, base), Vector2(x - 3.0, y + 2.0), Vector2(x + roof * 0.5, top), Vector2(x + w - roof * 0.3, top), Vector2(x + w + 3.0, y + 2.0), Vector2(x + w, base)], Cutter.INK)
		k.cut(Vector2(x - 3.0, y + 2.0), Vector2(x + roof * 0.5, top), 3.2)
		k.cut(Vector2(x + roof * 0.5, top), Vector2(x + w - roof * 0.3, top - 1.0), 2.6)
		k.cut(Vector2(x + w - roof * 0.3, top), Vector2(x + w + 3.0, y + 2.0), 1.6)
		for q in 4:
			var tx := lerpf(x + roof * 0.6, x + w - roof * 0.3, (q + 0.5) / 4.0)
			k.cut(Vector2(tx, top + 3.0), Vector2(tx + 2.0, y), 1.3)
	k.cut(Vector2(x + 1.0, y + 4.0), Vector2(x + 1.0, base), 2.0)
	if Cutter.roll(i, 28.0) > 0.35:
		var wx := x + w * lerpf(0.25, 0.7, Cutter.roll(i, 29.0))
		k.cut(Vector2(wx, base - wall * 0.7), Vector2(wx, base - wall * 0.35), 4.2)
	if Cutter.roll(i, 30.0) > 0.6:
		var cx := x + w * 0.72
		k.mass([Vector2(cx - 4, y - roof * 0.2), Vector2(cx - 4, y - roof - 10.0), Vector2(cx + 5, y - roof - 10.0), Vector2(cx + 5, y - roof * 0.3)], Cutter.INK)
		k.cut(Vector2(cx - 3, y - roof * 0.3), Vector2(cx - 3, y - roof - 9.0), 2.4)


## Smoke as heaped puffs, each lit along its upper left, growing as it rises.
static func _smoke(k: Cutter, at: Vector2, seed_value: float, b: int) -> void:
	var boil := (b % 2) * 3.0
	for i in 10:
		var u := i / 9.0
		var c := at + Vector2(90.0 * u * u + 18.0 * sin(u * 7.0 + seed_value), -240.0 * u)
		var r := lerpf(9.0, 40.0, u)
		var arc := []
		for q in 7:
			var a := PI * (0.78 + 0.9 * q / 6.0) + 0.2 * (Cutter.roll(i, seed_value) - 0.5)
			arc.append(c + Vector2.from_angle(a) * (r + boil * (Cutter.roll(q + i, seed_value + 1.0) - 0.5)))
		var w := lerpf(3.6, 2.2, u)
		k.band(arc, [0.0, w, w * 1.1, w, 0.0], Cutter.WHITE)
		if i % 2 == 1:
			k.cut(c + Vector2(-r * 0.4, -r * 0.1), c + Vector2(r * 0.15, -r * 0.45), 1.8, Cutter.WHITE, -r * 0.2)


# ------------------------------------------------------------------ the coat
## The waxed coat down past the page in heavy folds, each cut in long lines lit
## along its crest and dark in its valley, the light thinning towards his far side
## and into the dark before the name.
static func _coat(k: Cutter) -> void:
	k.mass([Vector2(-70, 316), Vector2(-150, 330), Vector2(-186, 372), Vector2(-206, 450), Vector2(-224, 600), Vector2(-240, 770), Vector2(444, 770), Vector2(414, 600), Vector2(380, 440), Vector2(350, 352), Vector2(300, 322), Vector2(250, 312)], Cutter.INK)
	var crests := [-196.0, -120.0, -40.0, 50.0, 140.0, 230.0, 310.0]
	for i in crests.size():
		var x: float = crests[i]
		var lit := lerpf(1.0, 0.25, i / 6.0)
		var spread := 0.08 * (x - 60.0)
		var a := [Vector2(x, 366), Vector2(x + spread * 0.5 - 4.0, 520), Vector2(x + spread, 700)]
		var e := [Vector2(x + 54, 368), Vector2(x + 58 + spread * 0.5, 520), Vector2(x + 64 + spread, 700)]
		k.flow(a, e, 7, 7.0 * lit, 1.4 * lit, 150.0, 8.0, 11.0 + i, Cutter.WHITE, 0.0, lerpf(0.78, 0.42, i / 6.0))
	for i in 8:
		var y := 384.0 + i * 28.0
		k.cut(Vector2(-126, y), Vector2(-102, y + 4.0), 3.8)
	k.band(k.through([Vector2(-150, 332), Vector2(-186, 372), Vector2(-206, 450), Vector2(-222, 560), Vector2(-236, 660)]), [0.0, 6.0, 5.0, 4.0, 2.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(300, 322), Vector2(350, 352), Vector2(380, 440)]), [0.0, 3.0, 2.0, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ the head
## The hood: one black mass, its brow out over the face, its point slumped behind,
## its mantle lying on his shoulders; lit over the crown and down the side towards
## us in long lines, dark down its back; its near lip rolled round the black where
## the face is.
static func _hood(k: Cutter) -> void:
	k.mass([Vector2(-60, 332), Vector2(-68, 254), Vector2(-74, 186), Vector2(-80, 128), Vector2(-92, 104), Vector2(-60, 74), Vector2(0, 50), Vector2(70, 40), Vector2(132, 50), Vector2(186, 80), Vector2(222, 116), Vector2(248, 152), Vector2(226, 160), Vector2(216, 204), Vector2(230, 260), Vector2(272, 320), Vector2(200, 350), Vector2(100, 366), Vector2(0, 358)], Cutter.INK)
	k.flow([Vector2(14, 70), Vector2(54, 104), Vector2(70, 162), Vector2(66, 240), Vector2(40, 350)], [Vector2(96, 46), Vector2(136, 92), Vector2(150, 170), Vector2(150, 260), Vector2(150, 360)], 12, 6.8, 2.8, 120.0, 6.0, 33.0, Cutter.WHITE, 0.0, 0.98)
	k.flow([Vector2(140, 56), Vector2(170, 100), Vector2(178, 180), Vector2(186, 340)], [Vector2(196, 92), Vector2(214, 150), Vector2(216, 214), Vector2(256, 318)], 6, 2.6, 1.2, 80.0, 14.0, 34.0, Cutter.WHITE, 0.0, 0.9)
	k.flow([Vector2(-88, 104), Vector2(-50, 80), Vector2(-6, 62), Vector2(40, 52)], [Vector2(-80, 110), Vector2(-44, 92), Vector2(-4, 78), Vector2(30, 72)], 3, 5.0, 3.0, 60.0, 6.0, 36.0)
	var crown := k.through([Vector2(-90, 106), Vector2(-60, 76), Vector2(0, 52), Vector2(70, 42), Vector2(132, 52), Vector2(186, 82), Vector2(222, 118), Vector2(246, 150)])
	k.band(crown, [2.0, 9.0, 11.0, 10.0, 8.0, 5.0, 3.0, 0.0], Cutter.WHITE)
	k.comb(crown, -22.0, 3.4, 14, 31.0, Cutter.WHITE, 0.2, 0.55, 0.95)
	k.band(k.through([Vector2(224, 162), Vector2(216, 204), Vector2(230, 260), Vector2(270, 318)]), [0.0, 3.0, 2.4, 0.0], Cutter.WHITE)
	# The mantle's edge on his chest and shoulders.
	var hem := k.through([Vector2(-62, 332), Vector2(0, 358), Vector2(100, 366), Vector2(200, 350), Vector2(272, 320)])
	k.band(hem, [5.0, 8.0, 4.0, 6.0, 3.0, 0.0], Cutter.WHITE)
	for u: float in [0.22, 0.47, 0.66]:
		var at := Cutter.along(hem, u)
		k.cut(at + Vector2(-4, -10), at + Vector2(4, 10), 5.0, Cutter.INK)
	k.comb(hem, 26.0, 3.4, 16, 37.0, Cutter.WHITE, 0.05, 0.0, 0.7)
	var lip := k.through([Vector2(-26, 96), Vector2(16, 112), Vector2(38, 160), Vector2(34, 222), Vector2(10, 300), Vector2(-40, 340)])
	k.band(lip, [0.0, 14.0, 22.0, 22.0, 18.0, 10.0, 0.0], Cutter.INK)
	k.band(lip, [3.0, 10.0, 15.0, 11.0, 13.0, 6.0, 0.0], Cutter.WHITE)
	# Nicked where the cloth folds over it.
	for u: float in [0.31, 0.58, 0.8]:
		var at := Cutter.along(lip, u)
		var cross := Cutter.way(lip, u).orthogonal()
		k.cut(at - cross * 12.0, at + cross * 12.0, 4.0, Cutter.INK)
	k.band(k.through([Vector2(-76, 150), Vector2(-74, 200), Vector2(-68, 256), Vector2(-60, 320)]), [0.0, 3.6, 4.0, 2.0], Cutter.WHITE)


## The mask in the dark of the hood: one great glass eye ringed and riveted.
static func _mask(k: Cutter) -> void:
	k.band(k.through([EYE + Vector2(-30, -22), EYE + Vector2(-6, -34), EYE + Vector2(20, -28)]), [0.0, 5.0, 4.0, 0.0], Cutter.WHITE)
	k.round(EYE, 26.0, Cutter.WHITE, 0.0, Cutter.WHITE, 3.0)
	k.round(EYE, 19.0, Cutter.INK, 0.0, Cutter.WHITE, 4.0)
	for i in 6:
		var a := TAU * i / 6.0 + 0.4
		k.round(EYE + Vector2.from_angle(a) * 22.5, 2.0, Cutter.INK, 0.0, Cutter.WHITE, 5.0 + i, 1.0, 8)
	k.cut(EYE + Vector2(-12, -4), EYE + Vector2(0, -13), 5.4, Cutter.WHITE, -2.5)
	k.round(EYE + Vector2(7, 8), 2.6, Cutter.WHITE, 0.0, Cutter.WHITE, 6.0, 1.0, 8)
	k.flow([Vector2(-50, 214), Vector2(-20, 226), Vector2(10, 222)], [Vector2(-46, 246), Vector2(-14, 258), Vector2(14, 252)], 2, 2.8, 2.0, 14.0, 7.0, 41.0)


static func _qb(a: Vector2, c: Vector2, e: Vector2, u: float) -> Vector2:
	return a.lerp(c, u).lerp(c.lerp(e, u), u)


## The beak: a long hooked wedge of black waxed leather out of the dark of the
## hood, its top lit so close it is pale, its underside dark; sewn in three lengths
## with black seams riveted in bone, a stitched seam down its side.
static func _beak(k: Cutter) -> void:
	var top: Array = BEAK_TOP
	var under: Array = BEAK_UNDER
	var ring := []
	for q in 12:
		ring.append(_qb(top[0], top[1], top[2], q / 12.0))
	for q in 8:
		ring.append(_qb(top[2], top[3], top[4], q / 8.0))
	for q in 6:
		ring.append(_qb(under[0], under[1], under[2], q / 6.0))
	for q in 13:
		ring.append(_qb(under[2], under[3], under[4], q / 12.0))
	k.mass(ring, Cutter.INK)
	var ridge := []
	var side := []
	for q in 10:
		var p := _qb(top[0], top[1], top[2], q / 10.0)
		ridge.append(p + Vector2(-2, 6))
		side.append(p + Vector2(-2, 6).lerp(Vector2(4, 34), 1.0 - q / 14.0))
	for q in 7:
		var p := _qb(top[2], top[3], top[4], q / 7.0)
		ridge.append(p + Vector2(3, 5.0 * (1.0 - q / 6.0)))
		side.append(p + Vector2(3, 5.0 * (1.0 - q / 6.0)).lerp(Vector2(10, 18), 1.0 - q / 6.0))
	k.band(ridge, [3.0, 8.0, 10.0, 10.0, 9.0, 7.0, 5.0, 2.0, 0.0], Cutter.WHITE)
	k.flow(ridge, side, 5, 6.0, 2.0, 46.0, 7.0, 45.0, Cutter.WHITE, 0.02, 0.92)
	k.round(Vector2(-84, 189), 3.6, Cutter.INK, 0.0, Cutter.WHITE, 7.0, 0.55, 10)
	k.round(Vector2(-106, 193), 3.2, Cutter.INK, 0.0, Cutter.WHITE, 8.0, 0.55, 10)
	for s: Array in [[Vector2(-160, 196), Vector2(-162, 262)], [Vector2(-236, 228), Vector2(-238, 275)]]:
		var a: Vector2 = s[0]
		var e: Vector2 = s[1]
		k.cut(a + Vector2(0, -6), a.lerp(e, 0.55), 6.0, Cutter.INK, 2.0)
		k.cut(a.lerp(e, 0.5), e, 3.6, Cutter.WHITE, 2.0)
		for q in 3:
			k.round(a.lerp(e, 0.2 + q * 0.3) + Vector2(8, 0), 2.8, Cutter.WHITE if q == 2 else Cutter.INK, 0.0, Cutter.WHITE, 9.0 + q, 1.0, 8)
	var seam := k.through([Vector2(-56, 230), Vector2(-150, 240), Vector2(-236, 262), Vector2(-296, 286), Vector2(-324, 304)])
	k.flow(seam, seam, 1, 2.4, 2.4, 14.0, 7.0, 44.0)
	var low := []
	for q in 9:
		low.append(_qb(under[4], under[3], under[2], q / 12.0) + Vector2(0, -5))
	k.band(low, [0.0, 2.4, 3.0, 2.6, 2.0, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ the hands
## The crook, held at his far side, its hook over his shoulder.
static func _staff(k: Cutter) -> void:
	k.band(k.through([Vector2(372, 110), Vector2(356, 300), Vector2(340, 520), Vector2(320, 770)]), [15.0, 15.0, 16.0, 16.0], Cutter.INK)
	k.band(k.through([Vector2(366, 122), Vector2(350, 300), Vector2(334, 520), Vector2(318, 690)]), [0.0, 4.0, 4.0, 3.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(370, 190), Vector2(364, 260), 2.0)
	k.cut(Vector2(352, 330), Vector2(346, 400), 2.0)
	k.band(k.through([Vector2(372, 114), Vector2(379, 74), Vector2(366, 40), Vector2(336, 32), Vector2(318, 50), Vector2(324, 72)]), [15.0, 15.0, 14.0, 13.0, 12.0, 9.0], Cutter.INK)
	k.band(k.through([Vector2(380, 106), Vector2(386, 72), Vector2(372, 34), Vector2(336, 23), Vector2(312, 42)]), [0.0, 4.0, 5.0, 4.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(360, 134), Vector2(384, 138), 4.6)
	k.cut(Vector2(360, 148), Vector2(383, 151), 3.0)


static func _far_hand(k: Cutter) -> void:
	var h := Vector2(344, 432)
	k.mass([h + Vector2(-26, -20), h + Vector2(0, -30), h + Vector2(26, -18), h + Vector2(28, 18), h + Vector2(8, 36), h + Vector2(-20, 32), h + Vector2(-30, 8)], Cutter.INK)
	k.cut(h + Vector2(-24, -6), h + Vector2(2, -2), 4.6, Cutter.WHITE, -4.0)
	k.cut(h + Vector2(-22, 12), h + Vector2(0, 16), 3.6, Cutter.WHITE, -4.0)
	k.cut(h + Vector2(22, -22), h + Vector2(-20, -24), 5.0, Cutter.WHITE, -5.0)


## The near arm held out with the flask: the upper arm lit along its top, the
## forearm in a bell sleeve whose drape hangs in long folds, lit round its mouth.
static func _arm(k: Cutter) -> void:
	var s := Vector2(-140, 352)
	var e := Vector2(-268, 432)
	k.band(k.through([s, Vector2(-206, 396), e]), [88.0, 82.0, 74.0], Cutter.INK)
	var d := (e - s).normalized()
	var up := Vector2(-d.y, d.x)
	if up.y > 0.0:
		up = -up
	k.flow([s + up * 40.0, e + up * 33.0], [s + up * -4.0, e + up * -4.0], 7, 6.6, 2.0, 70.0, 7.0, 53.0, Cutter.WHITE, 0.02, 0.96)
	k.band(k.through([s + up * 42.0, Vector2(-206, 396) + up * 39.0, e + up * 35.0]), [0.0, 7.0, 6.0, 2.0], Cutter.WHITE)
	# The sleeve: along the forearm to the wrist, its bell hanging below.
	var sleeve := [Vector2(-262, 392), Vector2(-330, 360), Vector2(-398, 322), Vector2(-414, 352), Vector2(-422, 420), Vector2(-416, 480), Vector2(-360, 502), Vector2(-300, 496), Vector2(-252, 470)]
	k.mass(sleeve, Cutter.INK)
	k.flow([Vector2(-268, 404), Vector2(-266, 440), Vector2(-262, 468)], [Vector2(-404, 336), Vector2(-414, 410), Vector2(-412, 474)], 11, 2.4, 7.0, 120.0, 6.0, 55.0, Cutter.WHITE, 0.0, 0.97)
	k.band(k.through([Vector2(-262, 392), Vector2(-330, 360), Vector2(-398, 322)]), [2.0, 8.0, 8.0, 4.0], Cutter.WHITE)
	var hem := k.through([Vector2(-416, 480), Vector2(-360, 502), Vector2(-300, 496), Vector2(-252, 470)])
	k.band(hem, [6.0, 6.0, 4.0, 2.0, 0.0], Cutter.WHITE)
	k.comb(hem, -24.0, 3.4, 12, 56.0, Cutter.WHITE, 0.05)
	# The mouth of the sleeve, the dark inside it.
	k.mass([Vector2(-400, 326), Vector2(-414, 354), Vector2(-420, 420), Vector2(-414, 476), Vector2(-404, 470), Vector2(-402, 400)], Cutter.INK)
	k.band(k.through([Vector2(-398, 320), Vector2(-416, 352), Vector2(-424, 420), Vector2(-418, 480)]), [3.0, 7.0, 6.0, 3.0], Cutter.WHITE)
	for q in 3:
		var c := e + Vector2(-2.0 + q * 10.0, 10.0 + q * 10.0)
		k.cut(c + Vector2(-20, -30), c + Vector2(12, 18), 5.0 - q, Cutter.INK, -6.0)


## The flask of his cure, held by the neck: glass ringed in bone, the teal in it,
## a breath of it curling off the cork.
static func _flask(k: Cutter, b: int) -> void:
	var up := (FIST - FLASK).normalized()
	var neck := [FLASK + up * 50.0, FLASK + up * 90.0, FIST + up * 40.0]
	k.band(neck, [34.0, 24.0, 22.0], Cutter.WHITE)
	k.round(FLASK, 64.0, Cutter.WHITE, 0.0, Cutter.WHITE, 12.0, 1.0, 26)
	k.round(FLASK, 57.0, Cutter.INK, 0.0, Cutter.WHITE, 13.0, 1.0, 26)
	k.band(neck, [24.0, 15.0, 13.0], Cutter.INK)
	var level := []
	for q in 17:
		var a := lerpf(-0.16, PI + 0.16, q / 16.0)
		level.append(FLASK + Vector2.from_angle(a) * 54.0)
	k.mass(level, Cutter.FOE)
	k.cut(level[0] + Vector2(2, 0), level[16] + Vector2(-2, 0), 3.0)
	for q in 3:
		k.round(FLASK + Vector2(-20 + q * 17, 24 - q * 8), 4.4 - q, Cutter.WHITE, 0.0, Cutter.WHITE, 14.0 + q, 1.0, 8)
	k.cut(FLASK + Vector2(28, 26), FLASK + Vector2(2, 46), 5.0, Cutter.INK, 4.0)
	k.cut(FLASK + Vector2(40, 8), FLASK + Vector2(30, 30), 4.0, Cutter.INK, 3.0)
	k.cut(FLASK + Vector2(-44, -16), FLASK + Vector2(-20, -44), 7.0, Cutter.WHITE, 5.0)
	k.cut(FLASK + Vector2(-48, 2), FLASK + Vector2(-46, -8), 4.0, Cutter.WHITE)
	var cork := FIST + up * 48.0
	k.cut(cork - up * 10.0, cork + up * 13.0, 18.0, Cutter.WHITE)
	k.cut(cork + Vector2(-8, -1), cork + Vector2(8, -3), 2.4, Cutter.INK)
	# A breath of it off the cork, curling up past his beak.
	var sway := (b % 2) * 3.0 - 1.5
	var wisp := k.through([cork + up * 12.0, cork + Vector2(14 + sway, -30), cork + Vector2(-6, -58), cork + Vector2(10 - sway, -88), cork + Vector2(30, -104)])
	k.band(wisp, [3.0, 6.0, 7.0, 6.0, 4.0, 2.0, 0.0], Cutter.FOE)
	k.band(k.through([cork + Vector2(6, -40), cork + Vector2(-12, -54), cork + Vector2(-8, -74)]), [0.0, 4.0, 2.0, 0.0], Cutter.FOE)


## The glove round the flask's neck, out of the sleeve: three fingers curled round
## its front, each lit along its knuckle, the thumb laid over them.
static func _fist(k: Cutter) -> void:
	k.band([FIST + Vector2(34, -4), FIST + Vector2(18, 0)], [42.0, 50.0], Cutter.INK)
	k.band(k.through([FIST + Vector2(30, -24), FIST + Vector2(36, 0), FIST + Vector2(30, 24)]), [0.0, 5.0, 4.0, 0.0], Cutter.WHITE)
	k.mass([FIST + Vector2(-34, -24), FIST + Vector2(-10, -36), FIST + Vector2(22, -32), FIST + Vector2(30, -8), FIST + Vector2(26, 24), FIST + Vector2(10, 40), FIST + Vector2(-16, 42), FIST + Vector2(-36, 22)], Cutter.INK)
	for q in 3:
		var c := FIST + Vector2(-20.0 + q * 2.0, -10.0 + q * 17.0)
		var arc := []
		for m in 6:
			arc.append(c + Vector2.from_angle(PI * (1.0 + 0.6 * m / 5.0)) * Vector2(16.0, 10.0))
		k.band(arc, [0.0, 6.0, 6.4, 4.0, 2.0, 0.0], Cutter.WHITE)
	k.band(k.through([FIST + Vector2(26, -20), FIST + Vector2(6, -32), FIST + Vector2(-22, -30)]), [2.0, 7.0, 6.0, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ how it goes
## The page parts in two down a ragged seam through his coat.
static func pieces(half: float) -> Array:
	var left := [Vector2(-half - 60, -60), Vector2(-20, -60)]
	var right := [Vector2(half + 60, 780), Vector2(half + 60, -60), Vector2(-20, -60)]
	var seam := []
	for i in 8:
		seam.append(Vector2(-70 + 10.0 * Cutter.roll(i, 2.0), 20 + i * 100))
		seam.append(Vector2(64 - 20.0 * Cutter.roll(i, 5.0), 66 + i * 100))
	left.append_array(seam)
	left.append(Vector2(-half - 60, 780))
	right.append_array(seam)
	return [left, right]


static func behind(_t: float) -> int:
	return -1


static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var side := -1.0 if i == 0 else 1.0
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(side * -0.10 * u, Vector2(side * half * 1.2 * u * u, -120.0 * u))
