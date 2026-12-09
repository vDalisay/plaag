extends RefCounted
## The Field-Burner: a line of fire runs across the street on the wind, and the fields
## burn low along the dark behind it. He rises out of it under a great straw hat seen
## from a little above, its brim wide and drooping, plaited round and round, frayed and
## burnt at the edge; of his face only the gaunt jaw shows under it, a straw in his
## mouth, lit from the side by the fire-cage he holds up on its pole, the pitch in it
## burning in the hunter's ink. He hurls it at us; where it lands the page catches in a
## line, as his stubble does, a gap left in it, and the fire creeps along it downwind.
## The burnt line drops out and the page parts along it.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
## His head in portraits.gd: the card's, where announcements are off.
const HEAD := "field_burner"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## Where the middle of his face is, and how big he is drawn about it.
const AT := Vector2(-110, 330)
const SIZE := 0.6
## Black kept clear round him, in his own units: about 60 px at 3440 wide.
const MARGIN := 50.0
## The way the wind blows.
const WIND := Vector2(0.97, -0.24)
## The line of fire on the page: how far it leans for every unit down, where its gap
## is (from, to, down the page), and how wide it has burnt when the page goes.
const LEAN := 0.25
const GAP := Vector2(128.0, 206.0)
const BURNT := 60.0

## His shoulders, narrow and sloping, in a harvest smock.
const SHOULDERS := "M-720 760 Q-710 470 -580 340 Q-440 236 -262 226 L-130 210 L170 210 L320 226 Q470 250 580 330 Q712 460 730 760Z"
## Under the hat: the face, gaunt, turned a little to our left, the long nose out past
## the cheek; the ear; the neck.
const HEAD_MASS := "M-184 20 Q-200 130 -186 200 Q-170 270 -120 304 Q-60 322 -10 320 Q100 306 158 236 Q178 200 196 194 Q246 180 244 136 Q240 96 204 100 L204 20Z M-120 250 L-130 370 L196 370 L172 200Z"
## The hat: the brim wide and drooping at both ends, its far edge going behind the low
## crown; the near edge sags over his face down to the nose.
const HAT := "M-628 -36 Q-630 -150 -540 -222 L-560 -256 L-508 -246 Q-390 -304 -232 -312 Q-250 -430 -170 -494 Q-80 -548 40 -536 L96 -530 L120 -500 L150 -514 L176 -482 L206 -500 Q276 -450 290 -380 Q300 -340 302 -308 Q440 -300 548 -244 L588 -262 L578 -222 Q672 -150 664 -28 Q658 30 610 54 Q440 104 210 120 Q0 126 -210 108 Q-420 84 -566 34 Q-624 12 -628 -36Z"
## His fist, the fingers stacked round the pole, their ends bumped down its side.
const FIST := "M-58 -74 Q-62 -92 -36 -94 L52 -94 Q86 -94 92 -76 Q100 -62 86 -52 Q104 -40 88 -24 Q106 -10 88 4 Q102 18 86 30 Q80 56 46 60 L-40 60 Q-66 54 -68 26 L-70 -20 Q-70 -52 -58 -74Z"
## The fire-cage about its middle: a basket of iron bars between two hoops.
const BASKET := "M-112 -92 L112 -92 Q104 6 44 92 L-44 92 Q-104 6 -112 -92Z"
## A drop of the burning pitch.
const DROP := "M0 -22 Q12 0 8 12 Q0 20 -8 12 Q-12 0 0 -22Z"


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_sweeps(k, k.pose(t, 0.0, [0.3, 0.66, 1.06]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [-16.0, 10.0, -4.0, 0.0]), k.pose(t, STRIKE + 0.083, [16.0, -10.0, 4.0, 0.0]))
	k.push(jolt)
	_fields(k, k.pose(t, 0.25, [0.0, 0.5, 0.8, 1.04, 1.0]), b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_him(k, AT + Vector2(0, up), t, b)
	if t >= STRIKE + 0.083:
		_line(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 652) + jolt, k.pose(t, 1.5, [132.0, 100.0, 106.0]), 0.0)


# ------------------------------------------------------------------ fire
## A tongue of flame standing at `root`, bent, its point `lean` across.
static func _tongue_line(k: Cutter, root: Vector2, tall: float, lean: float, sway: float) -> Array:
	return k.through([root, root + Vector2(lean * 0.22 + sway, -tall * 0.34), root + Vector2(lean * 0.6 - sway * 0.7, -tall * 0.7), root + Vector2(lean, -tall)], 6)


## Tongues across `wide`, taller in the middle, leaning down the wind: their rims
## first, then them, then a heart in the tallest.
static func _fire(k: Cutter, at: Vector2, wide: float, tall: float, n: int, seed_value: float, ink: int, heart: int, rim: float, boil: int, lean: float) -> void:
	var lines := []
	var widths := []
	var tallest := 0
	var most := 0.0
	for i in n:
		var u := (i + 0.5 + 0.4 * (k.roll(i, seed_value + 3.0) - 0.5)) / n
		var h := tall * (0.45 + 0.55 * k.roll(i, seed_value)) * (1.0 - 0.55 * absf(u - 0.5))
		var sway := tall * 0.12 * (k.roll(i + 9, seed_value + boil * 0.37) - 0.5)
		var w := wide / n * (1.5 + 0.6 * k.roll(i + 4, seed_value))
		lines.append(_tongue_line(k, at + Vector2((u - 0.5) * wide, 0), h, lean * h, sway))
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
		k.band(k.through([line[0], k.along(line, 0.3), k.along(line, 0.56)], 5), [w2[0] * 0.5, w2[0] * 0.34, 0.0], heart)


## One tongue of fire at `root`, `tall`, its point blown `lean` across: solid, ringed
## in black, its sides waving, split up from its foot on the lee side so it forks.
static func _tongue(k: Cutter, root: Vector2, tall: float, lean: float, w: float, sway: float, ink: int) -> void:
	var line := k.through([root, root + Vector2(lean * 0.12 + sway, -tall * 0.28), root + Vector2(lean * 0.46 - sway, -tall * 0.6), root + Vector2(lean * 0.8 + sway * 0.5, -tall * 0.86), root + Vector2(lean, -tall)], 7)
	k.band(line, [w, w * 1.02, w * 0.86, w * 0.62, w * 0.4, w * 0.18, 0.0], ink, 5.0, Cutter.INK)
	var notch := []
	for j in 4:
		var v := 0.0 + j / 3.0 * 0.5
		notch.append(k.along(line, v) + k.way(line, v).orthogonal() * -w * 0.2)
	k.band(notch, [w * 0.12, w * 0.2, w * 0.12, 0.0], Cutter.INK)


## The fields burning on the horizon behind him: one low line of fire along the far
## stubble, the tongues leaning down the wind off one burning edge, the stubble black
## against it. It stands behind his brim, high over the name.
static func _fields(k: Cutter, up: float, b: int) -> void:
	var foot := 430.0 + (1.0 - up) * 380.0
	var n := ceili((k.half + 80.0) * 2.0 / 84.0)
	# The burning edge the tongues stand off, broken here and there.
	for i in 7:
		var x0 := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.04) / 7.0)
		var x1 := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.94 - 0.12 * k.roll(i, 11.0)) / 7.0)
		k.band(k.through([Vector2(x0, foot + 2.0), Vector2(lerpf(x0, x1, 0.3), foot - 6.0), Vector2(lerpf(x0, x1, 0.7), foot - 3.0), Vector2(x1, foot + 2.0)], 4), [0.0, 22.0, 20.0, 0.0], Cutter.WHITE, 5.0, Cutter.INK)
	for i in n:
		var x := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.5 + 0.6 * (k.roll(i, 3.0) - 0.5)) / n)
		var out := smoothstep(300.0, 900.0, absf(x))
		var tall := (70.0 + 150.0 * k.roll(i, 5.0)) * (1.0 if i % 3 else 0.6) * lerpf(0.8, 1.3, out) * minf(1.0, up)
		var sway := tall * 0.1 * (k.roll(i, 9.0 + b % 2) - 0.5) + tall * 0.06
		_tongue(k, Vector2(x, foot + 2.0), tall, tall * (0.5 + 0.24 * k.roll(i, 7.0 + b % 2)), 46.0 + 22.0 * k.roll(i, 6.0), sway, Cutter.WHITE)
	# The stubble, in sheaves of black stalks standing against the fire.
	var m := ceili(n * 0.4)
	for i in m:
		var x := lerpf(-k.half - 40.0, k.half + 40.0, (i + 0.5 + 0.7 * (k.roll(i, 13.0) - 0.5)) / m)
		for j in 2:
			var at := Vector2(x + j * 14.0, foot + 16.0)
			var tip := at + Vector2(j * 10.0 - 2.0, -34.0 - 26.0 * k.roll(i * 3 + j, 15.0))
			k.band([at, tip], [12.0, 0.0], Cutter.INK)

## A line of fire runs across the street on the wind, the dark burnt behind it.
static func _sweeps(k: Cutter, came: float, f: int) -> void:
	var front := lerpf(-k.half - 200.0, k.half + 260.0, came)
	var ring := [Vector2(-k.half - 80, -60)]
	var roots := []
	for i in 11:
		var y := -40.0 + i * 80.0 + 20.0 * k.roll(i, 5.0)
		var x := front - 50.0 * k.roll(i, 2.0 + f % 2) - y * 0.1
		ring.append(Vector2(x - 10.0, y - 34.0))
		ring.append(Vector2(x + 20.0, y + 6.0))
		roots.append(Vector2(x + 6.0, y))
	ring.append(Vector2(front - 80.0, 790))
	ring.append(Vector2(-k.half - 80, 790))
	k.mass(ring, Cutter.INK)
	for i in roots.size():
		var tall := 90.0 + 170.0 * k.roll(i, 4.0 + f)
		_tongue(k, roots[i], tall, tall * 0.9, 40.0 + 22.0 * k.roll(i, 6.0), 16.0 * (k.roll(i, 8.0 + f) - 0.5), Cutter.WHITE)

# ------------------------------------------------------------------ him
static func _him(k: Cutter, at: Vector2, t: float, b: int) -> void:
	k.push(at, 0.0, Vector2(SIZE, SIZE))
	# The dark kept clear round him first, so the hat, jaw and shoulders stand off the
	# fire as one shape.
	k.path(SHOULDERS, Cutter.INK, MARGIN, Cutter.INK)
	k.path(HEAD_MASS, Cutter.INK, MARGIN, Cutter.INK)
	k.path(HAT, Cutter.INK, MARGIN, Cutter.INK)
	# The dark under the brim, down into his shoulders: no fire shows between them.
	k.mass([Vector2(-560, 0), Vector2(600, 0), Vector2(700, 320), Vector2(-680, 320)], Cutter.INK, MARGIN, Cutter.INK)
	_smock(k)
	_face(k, t)
	_hat(k, b)
	if t >= CATCH:
		_arm(k, t, b)
	k.pop()


## The smock over his shoulders, their tops lit in long rims by the fields behind; its
## collar open at his throat, a fold or two.
static func _smock(k: Cutter) -> void:
	k.path(SHOULDERS, Cutter.INK)
	k.band(k.through([Vector2(-714, 640), Vector2(-670, 450), Vector2(-570, 336), Vector2(-420, 254), Vector2(-270, 232), Vector2(-170, 220)], 6), [0.0, 22.0, 28.0, 24.0, 14.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(220, 222), Vector2(330, 234), Vector2(440, 262)], 4), [0.0, 14.0, 0.0], Cutter.WHITE)
	k.cut(Vector2(-660, 720), Vector2(-610, 540), 11.0, Cutter.WHITE, 14.0)
	# The collar: turned back from the throat, its far edge lit by the cage.
	k.band(k.through([Vector2(204, 318), Vector2(176, 366), Vector2(120, 396)], 4), [0.0, 22.0, 14.0, 0.0], Cutter.WHITE)


## His face, gaunt, lit from his near side by the cage under the brim's shadow: the lit
## side from the nose's ridge round to the ear and down to the chin, the far cheek only
## a sliver past the nose; the eyes deep in black sockets, the hollow of the cheek and
## the fold to the mouth cut into it, the mouth a gash; the ear.
static func _face(k: Cutter, t: float) -> void:
	k.path(HEAD_MASS, Cutter.INK)
	var w := 0.6 if t < CATCH + 0.17 else 1.0
	if w < 1.0:
		# Before the cage burns, only the edges of him catch the fields behind.
		k.band(k.through([Vector2(-58, 160), Vector2(-100, 206), Vector2(-128, 238)], 4), [4.0, 10.0, 6.0], Cutter.WHITE)
		k.band(k.through([Vector2(198, 196), Vector2(150, 270), Vector2(40, 312), Vector2(-40, 310)], 4), [0.0, 14.0, 10.0, 0.0], Cutter.WHITE)
	else:
		# The lit side: from the brow down the nose's ridge, under its tip, down past the
		# mouth to the chin, along the jaw and up to the ear.
		k.path("M-56 140 L196 132 L200 196 Q190 226 174 244 Q130 294 40 312 Q-10 318 -54 306 Q-74 290 -80 270 Q-110 264 -112 252 Q-134 252 -136 236 Q-106 196 -82 160 Q-70 146 -56 140Z", Cutter.WHITE)
		# The brim's shadow over the brow, and the brow knit down to the nose.
		k.band(k.through([Vector2(-80, 140), Vector2(-20, 150), Vector2(40, 144), Vector2(100, 152), Vector2(160, 140), Vector2(204, 138)], 6), [18.0, 26.0, 18.0, 24.0, 16.0, 18.0], Cutter.INK)
		k.band(k.through([Vector2(120, 146), Vector2(50, 156), Vector2(-20, 168), Vector2(-60, 178)], 4), [10.0, 18.0, 16.0, 8.0], Cutter.INK)
		# The eyes deep in their sockets, a slit of light in the near one.
		k.push(Vector2(44, 178), -0.18, Vector2(1.0, 1.0))
		k.path("M-48 0 Q-10 -20 46 -10 L44 6 Q0 18 -48 0Z", Cutter.INK)
		k.path("M-20 0 Q0 -6 22 -2 Q0 5 -20 0Z", Cutter.WHITE)
		k.pop()
		k.cut(Vector2(96, 186), Vector2(120, 200), 6.0, Cutter.INK)
		k.cut(Vector2(94, 198), Vector2(116, 216), 5.0, Cutter.INK)
		k.push(Vector2(-76, 180), 0.3, Vector2(0.6, 0.9))
		k.path("M-48 0 Q-10 -20 46 -10 L44 6 Q0 18 -48 0Z", Cutter.INK)
		k.pop()
		# The hollow under the cheekbone: a black wedge from the ear in toward the mouth,
		# the jaw lit below it.
		k.path("M198 212 Q120 214 30 246 Q110 238 186 262 Z", Cutter.INK)
		# The nostril, the fold from it down past the mouth.
		k.band(k.through([Vector2(-110, 244), Vector2(-92, 252), Vector2(-74, 250)], 3), [10.0, 8.0, 0.0], Cutter.INK)
		k.band(k.through([Vector2(-64, 246), Vector2(-46, 262), Vector2(-40, 276)], 3), [0.0, 10.0, 0.0], Cutter.INK)
		# The stubble shading the jaw, short slivers along its edge.
		for i in 5:
			var at := Vector2(160 - i * 34, 268 + i * 9 + i * i * 0.6)
			k.band([at + Vector2(-8, 18), at + Vector2(2, 2)], [6.0, 0.0], Cutter.INK)
		# The mouth, a gash turned down at its ends; the shadow under the lip.
		k.band(k.through([Vector2(-90, 292), Vector2(-62, 282), Vector2(-26, 282), Vector2(-6, 294)], 4), [12.0, 11.0, 9.0, 0.0], Cutter.INK)
		k.band(k.through([Vector2(-58, 302), Vector2(-38, 304), Vector2(-18, 302)], 3), [0.0, 6.0, 0.0], Cutter.INK)	# The ear: its rim lit, the hole dark.
	k.path("M200 110 Q240 104 248 138 Q252 176 220 196 Q200 196 200 176Z", Cutter.WHITE, 4.0, Cutter.INK)
	k.path("M216 134 Q230 144 228 160 Q224 168 218 168Z", Cutter.INK)
	# The straw from the corner of his mouth, out to its ear of grain.
	var stalk := k.through([Vector2(-84, 290), Vector2(-170, 306), Vector2(-260, 320), Vector2(-320, 324)], 4)
	k.band(stalk, [14.0, 13.0, 11.0, 10.0], Cutter.WHITE, 5.0, Cutter.INK)
	var ear := k.along(stalk, 1.0)
	for i in 6:
		var s := 1.0 if i % 2 else -1.0
		k.push(ear + Vector2(-18.0 * i - 12.0, -2.0 * i), PI + s * 0.5, Vector2(1.2, 1.2))
		k.path("M0 0 Q14 -12 34 -3 Q16 9 0 0Z", Cutter.WHITE, 4.0, Cutter.INK)
		k.pop()
	for a: Vector2 in [Vector2(-180, -30), Vector2(-176, 14), Vector2(-140, -40)]:
		k.band([ear + Vector2(-100, -10), ear + a], [5.0, 0.0], Cutter.WHITE)

## The hat: its far edge frayed against the fire behind, lit in a few long straws; the
## crown pinched in at the top, each lobe lit over from behind; its foot lit where it
## rises off the brim; one run of the plait catching the cage on his far side; the near
## edge one thick lip, fullest where it sags over his face, burnt through at one place,
## a straw or two hanging off its drooping ends.
static func _hat(k: Cutter, _b: int) -> void:
	k.path(HAT, Cutter.INK)
	# The far edge of the brim, lit from behind, broken where the straws stand off it.
	k.band(k.through([Vector2(-600, -90), Vector2(-570, -190), Vector2(-470, -262), Vector2(-330, -300)], 5), [0.0, 14.0, 12.0, 8.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(310, -296), Vector2(440, -284), Vector2(540, -230)], 4), [0.0, 10.0, 7.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(592, -196), Vector2(640, -120), Vector2(654, -40)], 4), [0.0, 12.0, 9.0, 0.0], Cutter.WHITE)
	# The crown, lit over its back from the fields behind, dying before the burnt bite;
	# the bite's own ragged edge lit by the cage, and a line down its far side.
	k.band(k.through([Vector2(-244, -350), Vector2(-240, -440), Vector2(-170, -510), Vector2(-60, -548), Vector2(56, -540)], 5), [0.0, 18.0, 24.0, 18.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(112, -500), Vector2(150, -498), Vector2(180, -470), Vector2(214, -484)], 4), [0.0, 9.0, 8.0, 0.0], Cutter.WHITE)
	k.band(k.through([Vector2(254, -436), Vector2(286, -380), Vector2(292, -322)], 4), [0.0, 12.0, 0.0], Cutter.WHITE)
	# Its foot, where it rises off the brim, lit on the cage's side.
	k.band(k.through([Vector2(-120, -230), Vector2(20, -210), Vector2(160, -216), Vector2(286, -254)], 5), [0.0, 8.0, 16.0, 18.0, 0.0], Cutter.WHITE)
	# The near edge: one thick lip, fullest where it sags over his face; burnt through
	# on his far side, the char curling back up onto the brim.
	var lip := k.through([Vector2(-568, -10), Vector2(-500, 34), Vector2(-360, 70), Vector2(-180, 92), Vector2(0, 98), Vector2(200, 94), Vector2(380, 74), Vector2(520, 40), Vector2(590, -14)], 6)
	for r: Array in [[0.03, 0.64, 44.0], [0.75, 0.97, 30.0]]:
		var run := []
		for q in 14:
			run.append(k.along(lip, lerpf(r[0], r[1], q / 13.0)) + Vector2(0, -14))
		var full: float = r[2]
		k.band(run, [0.0, full * 0.4, full * 0.7, full * 0.9, full, full, full * 0.96, full * 0.9, full, full * 0.92, full * 0.8, full * 0.6, full * 0.36, 0.0], Cutter.WHITE)
	# The char at the burnt place, curling up off the lip.
	var hole := k.along(lip, 0.7) + Vector2(0, -10)
	k.band(k.through([hole + Vector2(-30, 6), hole + Vector2(-20, -24), hole + Vector2(4, -36), hole + Vector2(20, -20)], 4), [8.0, 10.0, 7.0, 0.0], Cutter.WHITE)
	# A straw hanging off each drooping end, one long, one short.
	for g: Array in [[0.02, Vector2(-30, 96), Vector2(-14, 46)], [0.985, Vector2(26, 70), Vector2(8, 40)]]:
		var root := k.along(lip, g[0]) + Vector2(0, -12)
		var tip: Vector2 = root + g[1]
		k.band(k.through([root, root + g[2], tip], 4), [11.0, 9.0, 6.0, 0.0], Cutter.WHITE, 5.0, Cutter.INK)


## Where his far fist is, how the pole leans in it (0 upright) and whether the cage is
## on it, by the clock.
static func _grip(t: float) -> Array:
	if t < CATCH + 0.25:
		var up: float = Cutter.pose(t, CATCH, [480.0, 200.0, -30.0, 0.0])
		return [Vector2(850, 40 + up), 0.1, true]
	if t < DRAW:
		return [Vector2(850, 40), 0.08, true]
	if t < HURL:
		var back: Array = Cutter.pose(t, DRAW, [[Vector2(880, -10), 0.32], [Vector2(900, -60), 0.56]])
		return [back[0], back[1], true]
	return [Vector2(760, 170), 0.0, false]


## His far arm raised in its smock sleeve, the elbow out, the cuff ragged, the fist
## round the pole; the fire-cage up on it.
static func _arm(k: Cutter, t: float, b: int) -> void:
	var g := _grip(t)
	var fist: Vector2 = g[0]
	var lean: float = g[1]
	var holding: bool = g[2]
	var shoulder := Vector2(400, 300)
	var elbow := Vector2(800, 290) if holding else Vector2(600, 360)
	var wrist := fist + Vector2(0, 76)
	var lit := 2
	if t < CATCH + 0.25:
		lit = k.pose(t, CATCH, [0, 1, 2])
	var up := Vector2(0, -1).rotated(lean)
	var cage := fist + up * 250.0
	for m: float in [MARGIN, 0.0]:
		k.band([shoulder, elbow], [190.0, 150.0], Cutter.INK, m, Cutter.INK)
		k.round(elbow, 75.0, Cutter.INK, m, Cutter.INK, 1.0, 1.0, 12)
		k.band([elbow, wrist], [150.0, 120.0], Cutter.INK, m, Cutter.INK)
		if m > 0.0:
			k.push(fist)
			k.path(FIST, Cutter.INK, MARGIN, Cutter.INK)
			k.pop()
			if holding:
				k.band([fist - up * 130.0, cage], [44.0, 40.0], Cutter.INK, MARGIN, Cutter.INK)
				k.push(cage, lean, Vector2.ONE)
				k.path(BASKET, Cutter.INK, MARGIN, Cutter.INK)
				k.pop()
		elif holding:
			# The pole, lit down the side away from him.
			k.band([fist - up * 130.0, cage + up * 92.0], [40.0, 36.0], Cutter.INK, 5.0, Cutter.WHITE)
			k.cut(cage + up * 70.0 + up.orthogonal() * -9.0, fist - up * 120.0 + up.orthogonal() * -9.0, 9.0, Cutter.WHITE, 3.0)
			_brand(k, cage, lean, 1.0, lit, b)
			k.band([elbow, wrist], [150.0, 120.0], Cutter.INK)
	var du := (elbow - shoulder).normalized()
	var nu := du.orthogonal()
	var d := (wrist - elbow).normalized()
	var n := d.orthogonal()
	# The sleeve: the fields behind light the top of the upper arm in a short knife that
	# dies before the elbow; the cage above lights the forearm down both its sides, the
	# outer fuller, the inner a sliver; a crease in the crook.
	k.band(k.through([shoulder + nu * 80.0 + du * 120.0, shoulder.lerp(elbow, 0.6) + nu * 82.0, elbow + nu * 70.0 - du * 70.0], 4), [0.0, 14.0, 10.0, 0.0], Cutter.WHITE)
	k.band(k.through([elbow + (du - nu * 0.4).normalized() * 74.0, elbow - n * 66.0 + d * 30.0, wrist - n * 60.0 - d * 40.0], 4), [0.0, 18.0, 16.0, 0.0], Cutter.WHITE)
	k.band(k.through([elbow + n * 60.0 + d * 90.0, wrist + n * 56.0 - d * 50.0], 3), [0.0, 8.0, 0.0], Cutter.WHITE)
	k.cut(elbow + n * 30.0 + d * 10.0, elbow + n * 4.0 - du * 40.0, 8.0, Cutter.WHITE, 3.0)
	# The cuff, rolled back and ragged where the sleeve meets the fist, two tears in it.
	k.band(k.through([wrist + n * 74.0 + d * 6.0, wrist + n * 10.0 - d * 6.0, wrist - n * 70.0 + d * 4.0], 4), [26.0, 38.0, 34.0, 22.0], Cutter.WHITE, 5.0, Cutter.INK)
	k.cut(wrist + n * 40.0 - d * 20.0, wrist + n * 44.0 + d * 8.0, 9.0, Cutter.INK)
	k.cut(wrist - n * 30.0 - d * 22.0, wrist - n * 24.0 + d * 2.0, 7.0, Cutter.INK)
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


## The fire-cage at `at`, turned `turn`, `size` big: a basket of iron bars bowed out
## from its socket to an open hoop, the coals of pitch in it; the fire pours up out of
## it and leans off on the wind. `lit` 0 is cold, 1 catching, 2 burning.
static func _brand(k: Cutter, at: Vector2, turn: float, size: float, lit: int, b: int) -> void:
	k.push(at, turn, Vector2(size, size))
	if lit >= 1:
		var tall := 160.0 if lit == 1 else 300.0
		_fire(k, Vector2(0, -84), 220.0, tall, 5, 2.0 + b % 2 * 0.5, Cutter.FOE, Cutter.WHITE if lit == 2 else -1, 7.0, b % 2, 0.42)
	# The basket: the fire glowing through it over the black coals.
	k.path(BASKET, Cutter.FOE if lit >= 1 else Cutter.INK, 6.0, Cutter.INK)
	for c: Array in [[-50.0, -40.0, 46.0], [20.0, -30.0, 54.0], [64.0, -56.0, 34.0], [-8.0, 30.0, 36.0], [-70.0, -74.0, 28.0]]:
		k.round(Vector2(c[0], c[1]), c[2], Cutter.INK, 0.0, Cutter.INK, c[0] * 0.1, 0.8, 9)
	# The bars, bowed out from the socket to the hoop, the near ones lit down one side.
	for i in 5:
		var x := -100.0 + i * 50.0
		var line := k.through([Vector2(x * 0.36, 96), Vector2(x * 1.0, 10), Vector2(x * 1.12, -92)], 5)
		k.band(line, [12.0, 18.0, 20.0, 18.0, 16.0], Cutter.INK, 4.0, Cutter.INK)
		if i < 3:
			k.band(k.through([Vector2(x * 0.36 - 3.0, 80), Vector2(x * 1.0 - 5.0, 8), Vector2(x * 1.12 - 5.0, -80)], 4), [0.0, 6.0, 6.0, 0.0], Cutter.WHITE)
	# The hoop round its mouth, seen a little from below: its near edge thick and lit,
	# the far edge lost in the fire.
	k.band(k.through([Vector2(-122, -96), Vector2(-60, -84), Vector2(20, -82), Vector2(122, -96)], 5), [12.0, 24.0, 24.0, 20.0, 12.0], Cutter.INK, 4.0, Cutter.INK)
	k.band(k.through([Vector2(-116, -100), Vector2(-60, -90), Vector2(10, -88)], 4), [0.0, 9.0, 7.0, 0.0], Cutter.WHITE)
	# The pole's socket under it, a collar on it.
	k.band([Vector2(0, 88), Vector2(0, 136)], [40.0, 34.0], Cutter.INK, 4.0, Cutter.INK)
	k.cut(Vector2(-14, 100), Vector2(-12, 130), 7.0, Cutter.WHITE)
	# A drop of the pitch falling, burning.
	if lit == 2:
		k.push(Vector2(-44, 150 + (b % 3) * 20.0))
		k.path(DROP, Cutter.FOE, 4.0, Cutter.INK)
		k.pop()
	k.pop()


# ------------------------------------------------------------------ the brand and the line
## The brand thrown, turning over, coming at us, its fire streaming back off it.
static func _flying(k: Cutter, t: float, f: int) -> void:
	var from := AT + Vector2(860, -220) * SIZE
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.42), from.lerp(hit, 0.82)])
	var size: float = k.pose(t, HURL, [0.74, 1.1])
	var turn: float = k.pose(t, HURL, [0.9, 2.1])
	var up := Vector2(0, -1).rotated(turn)
	k.push(at, 0.0, Vector2(SIZE * size, SIZE * size))
	k.band([up * -420.0, up * 60.0], [40.0, 36.0], Cutter.INK, 5.0, Cutter.WHITE)
	k.pop()
	_brand(k, at, turn, SIZE * size, 2, f / 3)


## It lands: one drawing the other way round.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 150.0, 1300.0, 41, 9.0, Cutter.INK, 0.0, TAU, 1.3)
	k.band(_spine(k.half, 40.0, 640.0), [0.0, 34.0, 40.0, 34.0, 0.0], Cutter.INK)
	k.push(hit, 2.3, Vector2(1.5, 1.5))
	k.path(BASKET, Cutter.INK, 10.0, Cutter.INK)
	k.band([Vector2(0, 92), Vector2(0, 280)], [40.0, 34.0], Cutter.INK)
	for i in 4:
		var x := -75.0 + i * 50.0
		k.band(k.through([Vector2(x * 0.4, 70), Vector2(x * 1.0, 6), Vector2(x * 1.1, -76)], 4), [0.0, 12.0, 14.0, 0.0], Cutter.WHITE)
	k.pop()


## Where it landed the page catches in a line across the wind, as the stubble does, a
## gap left in it; the fire runs out along the line from the brand both ways, burns
## the page through, and its tongues stand up off the line's lee edge, leaning down the
## wind. The burnt edges curl back in bone.
static func _line(k: Cutter, t: float, b: int) -> void:
	var step: int = k.pose(t, STRIKE + 0.083, [0, 1, 2, 3])
	var low: float = [430.0, 570.0, 700.0, 780.0][step]
	var high: float = [246.0, 220.0, GAP.y, GAP.y][step]
	var top: float = [GAP.x, 60.0, -10.0, -60.0][step]
	var wide: float = [16.0, 32.0, 48.0, BURNT][step]
	var grow := 0.5 + 0.5 * float(step) / 3.0
	var runs := [[high, low, GAP.y, 6]]
	if step >= 1:
		runs.append([top, GAP.x, GAP.x, 3])
	for r: Array in runs:
		var a: float = r[0]
		var z: float = r[1]
		var end: float = r[2]
		var n: int = r[3]
		# Its fire, up off the lee edge: clumps of flame standing up off it, leaning a
		# little down the wind, the big ones with a heart of bone.
		var clumps := maxi(2, n - 2)
		for i in clumps:
			var y := lerpf(a, z, (i + 0.5 + 0.5 * (k.roll(i, 31.0 + a * 0.01) - 0.5)) / clumps)
			var p := _at(y, k.half) + _side(y, k.half) * (_width(y, wide, end) * 0.5 + 2.0)
			var h := (90.0 + 110.0 * k.roll(i, 5.0 + b % 2 + a * 0.01)) * grow * minf(1.0, absf(y - end) / 90.0 + 0.35)
			var w := (100.0 + 50.0 * k.roll(i, 3.0 + a * 0.01)) * grow
			_fire(k, p, w, h, 3 + i % 2, 11.0 + i * 1.7 + a * 0.01, Cutter.FOE, Cutter.WHITE if h > 110.0 else -1, 7.0, b % 2, 0.22)
		# The charred edges, each a broken lip of bone, the burnt-through middle black
		# between them, the char curling off.
		for s: float in [-1.0, 1.0]:
			for q in 3:
				var u0: float = [0.0, 0.36, 0.72][q] + 0.05 * k.roll(q, 41.0 + s)
				var u1: float = [0.3, 0.64, 1.0][q] - 0.05 * k.roll(q, 43.0 + s)
				var pts := []
				var ws := []
				for j in 9:
					var y := lerpf(a, z, lerpf(u0, u1, j / 8.0))
					var wd := _width(y, wide, end)
					pts.append(_at(y, k.half) + _side(y, k.half) * s * (wd * 0.5 + 7.0))
					ws.append(minf(20.0, 6.0 + wd * 0.3) * (0.6 + 0.4 * sin(PI * j / 8.0)) * (0.8 + 0.4 * k.roll(j + q * 9, 47.0 + s)))
				ws[0] = 0.0
				ws[8] = 0.0
				k.band(pts, ws, Cutter.WHITE)
		for q in n:
			if k.roll(q, 13.0 + b % 2 + a * 0.01) < 0.5:
				continue
			var y := lerpf(a, z, (q + 0.5) / n)
			var s := 1.0 if q % 2 else -1.0
			var side := _side(y, k.half) * s
			var p: Vector2 = _at(y, k.half) + side * (_width(y, wide, end) * 0.5 + 12.0)
			k.band(k.through([p - side * 4.0, p + side * 8.0 + Vector2(0, 6), p + side * 14.0 + Vector2(0, 18), p + side * 6.0 + Vector2(0, 26)], 4), [9.0, 8.0, 6.0, 0.0], Cutter.WHITE)


# ------------------------------------------------------------------ how it goes
## Where the brand lands: off his far shoulder, clear of his face.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(570.0, half - 150.0), 330.0)


## The line of fire at `y` down the page: through where the brand lands, across the
## wind, wavering a little.
static func _at(y: float, half: float) -> Vector2:
	var hit := _hit(half)
	return Vector2(hit.x + (y - hit.y) * LEAN + 12.0 * sin(y * 0.019 + 0.6), y)


## The way across the line, to its lee.
static func _side(y: float, half: float) -> Vector2:
	var d := (_at(y + 4.0, half) - _at(y - 4.0, half)).normalized()
	return Vector2(d.y, -d.x)


## How wide the line has burnt at `y`, coming to a point at the gap.
static func _width(y: float, wide: float, end: float) -> float:
	return wide * minf(1.0, absf(y - end) / 70.0)


## The middle of the line from `a` to `b` down the page, for the blow.
static func _spine(half: float, a: float, b: float) -> Array:
	var out := []
	for q in 6:
		out.append(_at(lerpf(a, b, q / 5.0), half))
	return out


## One edge of the burnt line (s 1 its lee, -1 the other) from the foot of the page up
## to the gap, the middle across the gap, and that edge again to the top.
static func _edge(s: float, half: float) -> Array:
	var out := []
	for q in 15:
		var y := lerpf(800.0, GAP.y, q / 14.0)
		out.append(_at(y, half) + _side(y, half) * s * _width(y, BURNT, GAP.y) * 0.5)
	for q in 15:
		var y := lerpf(GAP.x, -80.0, q / 14.0)
		out.append(_at(y, half) + _side(y, half) * s * _width(y, BURNT, GAP.x) * 0.5)
	return out


## The two burnt strips, the page to the lee of the line, and the rest in three.
static func pieces(half: float) -> Array:
	var lee := _edge(1.0, half)
	var ash := _edge(-1.0, half)
	var low := []
	var high := []
	for q in 15:
		low.append(lee[q])
	for q in range(14, -1, -1):
		low.append(ash[q])
	for q in range(15, 30):
		high.append(lee[q])
	for q in range(29, 14, -1):
		high.append(ash[q])
	var far := half + 900.0
	var right := lee.duplicate()
	right.append(Vector2(far, -400))
	right.append(Vector2(far, 1200))
	# The rest of the page, cut in three from the line out to the far side.
	var at_gap := _at((GAP.x + GAP.y) * 0.5, half)
	var top := [at_gap, Vector2(-far, -300), Vector2(-far, -900)]
	for q in range(29, 14, -1):
		top.append(ash[q])
	var mid := [Vector2(-far, 1100), Vector2(-far, -300), at_gap]
	var bottom := [Vector2(-far, 1100)]
	for q in range(14, -1, -1):
		var y: float = ash[q].y
		if y < 560.0:
			mid.append(ash[q])
	for q in 15:
		var y: float = ash[q].y
		if y >= 560.0:
			bottom.append(ash[q])
	mid.append(_at(560.0, half) - _side(560.0, half) * BURNT * 0.5)
	bottom.append(_at(560.0, half) - _side(560.0, half) * BURNT * 0.5)
	bottom.reverse()
	return [low, high, right, top, mid, bottom]


static func behind(_t: float) -> int:
	return -1


## The burnt line falls to ash first, gone in two drawings; a drawing later the page to
## its lee goes off on the wind, and the rest of it peels back the other way.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i <= 1:
		return Transform2D(0.0, Vector2.ONE * maxf(0.02, 1.0 - u * 1.9), 0.0, Vector2(0, 320.0 * u * u))
	if i == 2:
		var v := maxf(0.0, u - 0.14) / 0.86
		return Transform2D(0.4 * v, WIND * half * 2.2 * v * v)
	var j := i - 3
	var w := maxf(0.0, u - 0.2 - 0.08 * j) / (0.8 - 0.08 * j)
	return Transform2D(-0.22 * w * [1.0, 0.6, 0.9][j], Vector2(-half * 1.3 * w * w, [-160.0, 60.0, 260.0][j] * w))
