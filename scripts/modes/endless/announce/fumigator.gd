extends RefCounted
## The Fumigator as the redesign pack drew him (traced in fumigator_print.gd): a tall
## hood drooping back off his crown, one round lens in a sealed black mask, a canister
## snout whose hose loops over his shoulder to the tank on his back, and a lidded pot
## hanging from his glove. All he lets out is green, the enemy's ink: the smoke rolling
## over the street and heaped in its corners, the smoke off the pot, the gas in its vents
## and at the tank's clamp, his breath.
##
## What moves is drawn again each drawing, not the print pushed about. All the smoke is
## billows, as the user's own fires smoke: the pot lets go a puff a drawing from its knob,
## and every puff rises, drifts on the wind, swells and boils from where it was let go,
## so the column bends after the pot when it moves; its head breaks up and is gone.
## The pot swings on its handle, the gas boils in its vents, the lid jumps and spits. He
## draws on the tank: a swell runs up the hose into his mask and he breathes it out of the
## snout's three holes. The smoke rolls in, heaps in the corners and boils there, wisps
## peeling off its tops; he rises out of it with his pot swinging and his lens lights. He
## lifts the pot and hurls it at us; it bursts, the smoke boils over the page with only
## his lens through it, and the page comes apart in the smoke and goes off on the wind.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const Print := preload("res://scripts/modes/endless/announce/fumigator_print.gd")
## His head in portraits.gd: the card's, where announcements are off.
const HEAD := "fumigator"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
## How far below his place he is as he rises, a drawing each from RISE.
const UP := [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0]
## The lid jumps on the pot at these times, two drawings each, and spits out at both ends.
const RATTLES := [1.17, 1.67, 1.92]
## He lifts the pot about his wrist to his mask: (turn, lift) a drawing, from a drawing
## before DRAW. Then, from HURL, the empty hand thrown forward after it.
const LIFT := [Vector2.ZERO, Vector2(-0.22, -14.0), Vector2(-0.5, -30.0)]
const AFTER := [0.26, 0.1, 0.0]
## He draws on the tank at these times: a swell takes SWELL to run up the hose to his
## mask, then he breathes out for EXHALE.
const PULLS := [1.0, 1.75]
const SWELL := 0.42
const EXHALE := 0.33
## Measured on the portrait, about the base line: the hose from the snout to the clamp on
## the tank, the snout's three holes and the way it faces.
const HOSE := [Vector2(-60.5, -232.3), Vector2(-44.6, -205.0), Vector2(-12.5, -185.8), Vector2(35.5, -177.1), Vector2(90.7, -185.3), Vector2(141.1, -209.8), Vector2(177.1, -241.9), Vector2(197.3, -275.5), Vector2(205.0, -306.7)]
const HOLES := [Vector2(-117.1, -285.1), Vector2(-96.5, -274.6), Vector2(-112.3, -265.0)]
const SNOUT := Vector2(-0.64, 0.77)
## Where the smoke leaves the lid, about its knob; the two ends of the lid's rim, about the grip.
const SPOUT := Vector2(8.6, -13.4)
const LIP := [Vector2(-45.6, 55.2), Vector2(100.8, 55.2)]
## The pot smokes from when he is nearly up.
const FIRST := 0.7
## The way the wind blows (to our left, as the smoke in the drawing goes), and how far
## the smoke of the burst pot has boiled when the page goes.
const WIND := Vector2(-0.97, -0.24)
const CLOUD := 262.0
## The billows of the burst about its heart, in the size of it: [where, how big].
const BURST := [[Vector2(0.55, -0.2), 0.42], [Vector2(0.3, -0.56), 0.4], [Vector2(-0.26, -0.58), 0.38], [Vector2(-0.6, -0.14), 0.4], [Vector2(-0.5, 0.4), 0.36], [Vector2(0.04, 0.6), 0.38], [Vector2(0.56, 0.36), 0.4], [Vector2(0.0, 0.0), 0.5]]
## A shard of the pot, curved as its belly was.
const SHARD := "M-34 -10 Q0 -30 38 -16 L20 4 Q-4 -6 -26 14Z"
## The top of the handle, hidden under his fingers until the pot leaves them: from the
## grip, through its crown.
const HANDLE := [Vector2(-28.8, -1.0), Vector2(-14.0, -26.0), Vector2(10.0, -46.0), Vector2(36.0, -52.0), Vector2(46.0, -48.0)]


static func draw(k: Cutter, t: float, f: int) -> void:
	var b := f / 3
	if t < 0.25:
		_rolls(k, k.pose(t, 0.0, [0.28, 0.66, 1.08]), f)
		return
	if t >= STRIKE and t < STRIKE + 0.083:
		_blow(k)
		return
	k.sheet(Cutter.INK)
	var jolt := Vector2.ZERO
	if t >= STRIKE + 0.083:
		jolt = Vector2(k.pose(t, STRIKE + 0.083, [14.0, -9.0, 4.0, 0.0]), k.pose(t, STRIKE + 0.083, [16.0, -10.0, 4.0, 0.0]))
	elif t >= CATCH and t < CATCH + 0.34:
		jolt = Vector2(0.0, k.pose(t, CATCH, [9.0, -5.0, 2.0, 0.0]))
	k.push(jolt)
	_bank(k, t)
	if t >= RISE:
		_him(k, t, f)
	if t >= STRIKE + 0.083:
		_burst(k, t, b)
		# Out of all that smoke, only his lens.
		_lens(k, Print.FOOT + Print.LENS_AT, 1.0, true, true)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t)
	if t >= 1.5:
		# His name over him, at the head of the page: his bust runs off its foot. It comes
		# in a little smaller than at the foot of other pages, clear of the skip box.
		k.name_at(Vector2(0, 84) + jolt, k.pose(t, 1.5, [120.0, 98.0, 104.0]), 0.0)


# ------------------------------------------------------------------ where things are
## A list of drawings read between them too, for what is let go between drawings.
static func _between(t: float, from: float, list: Array) -> Variant:
	var d := floorf(t * 12.0 - 0.02)
	var t0 := (d + 0.02) / 12.0
	return lerp(Cutter.pose(t0, from, list), Cutter.pose(t0 + 1.0 / 12.0, from, list), t * 12.0 - 0.02 - d)


## His base line on the page: far below it until he rises.
static func _at(t: float) -> Vector2:
	if t < RISE:
		return Print.FOOT + Vector2(0, 520.0 + (RISE - t) * 600.0)
	return Print.FOOT + Vector2(0, float(_between(t, RISE, UP)))


## How far he has drawn breath: his chest up to 1.2 % taller.
static func _breath(t: float) -> float:
	var most := 0.0
	for p: float in PULLS:
		var s := t - p
		if s >= 0.0 and s < SWELL:
			most = maxf(most, 0.012 * floorf(s * 12.0 + 1.01) / 5.0)
		elif s >= SWELL and s < SWELL + EXHALE + 0.17:
			most = maxf(most, 0.012 * (1.0 - (s - SWELL) / (EXHALE + 0.17)))
	return minf(most, 0.012)


## The hand: (turn about the wrist, lift).
static func _held(t: float) -> Vector2:
	if t < HURL:
		return _between(t, DRAW - 1.0 / 12.0, LIFT)
	return Vector2(float(Cutter.pose(t, HURL, AFTER)), 0.0)


## How the pot swings from his grip: a slow swing it was set going as he rose, a kick
## each time the lid jumps; it hangs on when he turns his hand.
static func _swing(t: float) -> float:
	var s := 0.05 * sin(TAU * t / 1.5 + 0.5)
	if t > RISE:
		s += 0.15 * exp(-(t - RISE) * 1.8) * sin(TAU * (t - RISE) / 0.8)
	for at: float in RATTLES:
		if t > at:
			s += 0.05 * exp(-(t - at) * 5.0) * sin(TAU * (t - at) / 0.5)
	return s - _held(t).x * 0.55


## The lid: [how it has jumped, its tip].
static func _lid(t: float) -> Array:
	for at: float in RATTLES:
		if t >= at and t < at + 0.17:
			return [Vector2(-2.0, Cutter.pose(t, at, [-11.0, -6.0])), Cutter.pose(t, at, [-0.09, 0.05])]
	return [Vector2.ZERO, 0.0]


## The pot's own frame, about its grip, on the page.
static func _pot_frame(t: float) -> Transform2D:
	var h := _held(t)
	return Transform2D(0.0, _at(t)) * Transform2D(h.x, Print.WRIST + Vector2(0, h.y)) * Transform2D(_swing(t), Print.GRIP - Print.WRIST)


## Where the smoke leaves the pot, on the page.
static func _spout(t: float) -> Vector2:
	var l := _lid(t)
	return _pot_frame(t) * (Print.KNOB - Print.GRIP + (l[0] as Vector2) + SPOUT.rotated(float(l[1])))


# ------------------------------------------------------------------ him
## Him about the middle of his base line, breathing; the lens dark until he has risen;
## the pot in his hand until he throws it. The smoke off it rises behind his hand.
static func _him(k: Cutter, t: float, f: int) -> void:
	var at := _at(t)
	var size := Vector2(1.0, 1.0 + _breath(t))
	k.push(at, 0.0, size)
	for row: Array in Print.BODY:
		k.path(row[1], row[0])
	for row: Array in Print.CLAMP:
		k.path(row[1], row[0])
	_swell(k, t)
	if t >= CATCH:
		_catch(k, t, f)
	k.pop()
	_cut_puffs(k, _pot_puffs(t) + _breath_puffs(t), 4.0)
	k.push(at, 0.0, size)
	_hold(k, t, f)
	k.pop()
	_cut_puffs(k, _spurt_puffs(t), 4.0)


## The lens lights: a drawing of bone, then the enemy's ink, a few cuts of light flung
## off its rim and drawing back in. It glints again when he lifts the pot.
static func _catch(k: Cutter, t: float, f: int) -> void:
	var at := Print.LENS_AT
	_lens(k, at, 1.0, t >= CATCH + 0.083)
	var u := Cutter.go(t, CATCH, CATCH + 0.42)
	if u < 1.0:
		for i in 7:
			var d := Vector2.from_angle(TAU * (i + 0.4 * Cutter.roll(i, 5.0)) / 7.0 - 0.3)
			var far := Print.LENS_R * (1.7 + (1.4 + 1.6 * Cutter.roll(i, 6.0)) * (1.0 - u))
			k.cut(at + d * Print.LENS_R * 1.62, at + d * far, lerpf(9.0, 3.0, u) * lerpf(0.7, 1.2, Cutter.roll(i, 7.0)))
	for from: float in [1.4, DRAW]:
		if t >= from and t < from + 0.34:
			_glint(k, at + Vector2(-0.62, -0.66) * Print.LENS_R, k.pose(t, from, [0.55, 1.0, 0.7, 0.3]))


## The glass: its bone ring is the drawing's; the glass is bone as it catches, then ink.
static func _lens(k: Cutter, at: Vector2, size: float, lit: bool, ring := false) -> void:
	if ring:
		k.round(at, Print.LENS_R * 1.5 * size, Cutter.WHITE, 0.0, Cutter.WHITE, 3.0, 1.0, 26)
		k.round(at, Print.LENS_R * 1.12 * size, Cutter.INK, 0.0, Cutter.INK, 4.0, 1.0, 26)
	k.push(at, 0.0, Vector2(size, size))
	if lit:
		for row: Array in Print.LENS:
			k.path(row[1], row[0])
	else:
		k.round(Vector2.ZERO, Print.LENS_R * 1.04, Cutter.WHITE, 0.0, Cutter.WHITE, 2.0, 1.0, 24)
	k.pop()


## A glint: four cuts out of one point, the long pair across the short.
static func _glint(k: Cutter, at: Vector2, size: float) -> void:
	var long := [34.0, 20.0, 27.0, 17.0]
	for i in 4:
		var d := Vector2.from_angle(0.2 + PI * 0.5 * i)
		k.cut(at - d * 3.0, at + d * float(long[i]) * size, 7.0 * size)


## He draws on the tank: a swell runs up the hose from the clamp to his mask, a drawing
## a stretch, black in a line of bone, lit along its top.
static func _swell(k: Cutter, t: float) -> void:
	for p: float in PULLS:
		if t < p or t >= p + SWELL:
			continue
		var u := lerpf(0.9, 0.08, floorf((t - p) * 12.0 + 0.01) / 4.0)
		var line := Cutter.through(HOSE, 5)
		var pts := []
		for j in 7:
			pts.append(Cutter.along(line, u + (j - 3) * 0.028))
		k.band(pts, [15.0, 21.0, 27.0, 30.0, 27.0, 21.0, 15.0], Cutter.INK, 3.5, Cutter.WHITE)
		var up := Cutter.way(line, u).orthogonal()
		if up.y > 0.0:
			up = -up
		var lit := []
		for j in range(1, 6):
			var p2: Vector2 = pts[j]
			lit.append(p2 + up * (float([0.0, 7.0, 9.0, 7.0, 0.0][j - 1]) + 1.5))
		k.band(lit, [0.0, 3.5, 4.5, 3.0, 0.0], Cutter.WHITE)


## The hand, the pot swinging from it, the gas in its vents and its lid jumping; then the
## hand alone, flung forward after the pot.
static func _hold(k: Cutter, t: float, f: int) -> void:
	var h := _held(t)
	k.push(Print.WRIST + Vector2(0, h.y), h.x)
	if t < HURL:
		k.push(Print.GRIP - Print.WRIST, _swing(t))
		for row: Array in Print.POT:
			k.path(row[1], row[0])
		_vents(k, f)
		var l := _lid(t)
		k.push(Print.KNOB - Print.GRIP + (l[0] as Vector2), float(l[1]))
		for row: Array in Print.LID:
			k.path(row[1], row[0])
		k.pop()
		k.pop()
	# The black of his fist first, so the smoke rising behind his hand stays behind it.
	var fist := []
	for i in range(0, Print.FIST.size(), 2):
		fist.append(Vector2(Print.FIST[i], Print.FIST[i + 1]))
	k.mass(fist, Cutter.INK)
	for row: Array in Print.HAND:
		k.path(row[1], row[0])
	k.pop()


## The gas in the pot's vents, boiling: it stands higher and lower drawing by drawing.
## `f` below 0 fills them.
static func _vents(k: Cutter, f: int) -> void:
	for i in Print.VENTS.size():
		var flat: Array = Print.VENTS[i]
		var ring := PackedVector2Array()
		var top := 1e9
		var low := -1e9
		for j in range(0, flat.size(), 2):
			var p := Vector2(flat[j], flat[j + 1])
			ring.append(p)
			top = minf(top, p.y)
			low = maxf(low, p.y)
		var level := 1.0 if f < 0 else float([1.0, 0.7, 0.88, 0.58, 0.95, 0.76][(f / 2 + i * 3) % 6])
		var cut := low - (low - top) * level
		var under := PackedVector2Array([Vector2(-999, cut), Vector2(999, cut), Vector2(999, 999), Vector2(-999, 999)])
		for part: PackedVector2Array in Geometry2D.intersect_polygons(ring, under):
			k.mass(Array(part), Cutter.FOE)


# ------------------------------------------------------------------ smoke
## All his smoke is billows, as smoke billows off the fires in the user's concept of the
## Shire (docs/reference/woodcut/shire_fires_by_the_user.png), but green: puffs let go
## a drawing apart from where they rise, each then rising and drifting on the wind,
## swelling and boiling as it goes, its head breaking up into smaller puffs that draw
## apart and are gone. Gathered, they are cut as one thing: black under them all a little
## larger, so a line of black parts the smoke from what is behind it; then billow over
## billow, the older over the younger, each parted from those under it by a crescent of
## black along its underside, as the light curls part the billows of the user's smoke;
## a curl cut turning into the greatest of them, and a fleck of bone on a few tops.

## A puff `a` old of a life `life`, at `c`, `r` big, into `out` as [middle, size, seed,
## roll]. In its last 0.42 s it is two puffs drawing apart and dwindling.
static func _add(out: Array, c: Vector2, r: float, seed: float, a: float, life: float) -> void:
	if a < 0.0 or a >= life or r < 1.5:
		return
	var roll := seed * 6.0 + a * 2.4
	var brk := (a - (life - 0.42)) / 0.42
	if brk <= 0.0:
		out.append([c, r, seed, roll])
		return
	for i in 2:
		var d := Vector2.from_angle(seed * 5.0 + PI * i)
		out.append([c + d * r * (0.25 + 0.45 * brk), r * (0.74 - 0.4 * brk) * (1.0 - 0.18 * i), fposmod(seed + i * 0.37, 1.0), roll + i])


## The smoke off the pot: a puff every other drawing from the knob, each a little to the
## other side of the last, coming in pulses, a gout each time the lid jumps. Each rises from where the pot was when it was let go, so the
## column bends after the pot as it swings or is lifted. When the pot is thrown the wind
## takes what is left and it breaks up.
static func _pot_puffs(t: float) -> Array:
	var out := []
	var stop := minf(t, HURL)
	for n in range(floori((stop - FIRST) * 6.0 + 0.01), -1, -1):
		var te := FIRST + n / 6.0
		var a := t - te
		var seed := Cutter.roll(n, 17.0)
		var life := 1.55 + 0.4 * seed
		var p := _spout(te) + Vector2(0, -(120.0 * a + 15.0 * a * a)) + WIND * (35.0 * a + 95.0 * a * a)
		p += Vector2(1.0, -0.2) * 30.0 * sin(TAU * te / 1.4) * smoothstep(0.0, 0.7, a)
		if t > HURL:
			var g := t - HURL
			p += WIND * 380.0 * g * g + Vector2(0, -90.0 * g)
			life = minf(life, HURL - te + 0.5 + 0.3 * seed)
		var beat := 1.0 + 0.25 * sin(TAU * te / 0.75)
		for at: float in RATTLES:
			if te >= at and te < at + 0.17:
				beat += 0.4
		var r := (10.0 + 36.0 * minf(a, 1.6)) * beat * (0.85 + 0.3 * seed)
		p += Vector2(0.96, -0.28) * r * 0.26 * (1.0 if n % 2 == 0 else -1.0) * smoothstep(0.0, 0.4, a)
		_add(out, p, r, seed, a, life)
	return out


## His breath out of the snout's holes, a puff a drawing from each in turn, for the
## drawings he breathes out.
static func _breath_puffs(t: float) -> Array:
	var out := []
	for p: float in PULLS:
		var from: float = p + SWELL
		for n in floori(EXHALE * 12.0) + 1:
			var te := from + n / 12.0
			var a := t - te
			if a < 0.0:
				continue
			var hole: Vector2 = HOLES[n % 3]
			var seed := Cutter.roll(n, 23.0 + p)
			var at := _at(te) + hole * Vector2(1.0, 1.0 + _breath(te))
			var c := at + SNOUT * 46.0 * (1.0 - exp(-a * 5.0)) + Vector2(0, -(30.0 * a + 60.0 * a * a)) + WIND * (35.0 * a + 80.0 * a * a)
			_add(out, c, (12.0 + 22.0 * minf(a, 1.0)) * (0.8 + 0.4 * seed), seed, a, 0.85 + 0.2 * seed)
	return out


## A gout of smoke out from under each end of the lid when it jumps.
static func _spurt_puffs(t: float) -> Array:
	var out := []
	for at: float in RATTLES:
		var a: float = t - at
		if a < 0.0 or a > 0.95:
			continue
		for i in 2:
			var lip: Vector2 = LIP[i]
			var seed := Cutter.roll(i, at * 7.0)
			var way := Vector2(-1.0 if i == 0 else 1.0, -0.35).normalized()
			var c := _pot_frame(at) * lip + way * 52.0 * (1.0 - exp(-a * 7.0)) + Vector2(0, -(80.0 * a + 70.0 * a * a)) + WIND * (50.0 * a + 90.0 * a * a)
			_add(out, c, (11.0 + 26.0 * minf(a, 0.8)) * (0.8 + 0.4 * seed), seed, a, 0.8 + 0.15 * seed)
	return out


## The puffs cut as one, in the order given, the last on top: black under them all, a
## little larger; then each its crescent of black, its green, and in the greatest a curl
## or the light lifted along its top.
## The crescent is the billow itself moved `shade`-ward, so it is broadest under it and
## tapers away up its sides, and shows only where it lies over the smoke before it.
static func _cut_puffs(k: Cutter, puffs: Array, rim: float, shade := Vector2(0.36, 0.93)) -> void:
	for p: Array in puffs:
		k.mass(_lump(p[0], float(p[1]) + rim, p[2], p[3]), Cutter.INK)
	for p: Array in puffs:
		var c: Vector2 = p[0]
		var r: float = p[1]
		var seed: float = p[2]
		if r > 14.0:
			k.mass(_lump(c + shade * minf(r * 0.13, 7.5), r, seed, p[3]), Cutter.INK)
		k.mass(_lump(c, r, seed, p[3]), Cutter.FOE)
		if r > 30.0 and seed < 0.3:
			_whorl(k, c, r, seed, p[3])
		elif r > 28.0 and seed > 0.62:
			_lit(k, c, r, seed, p[3])


## One billow's outline: five to seven bumps with a nick between each, as the user's
## billows have, rolling round it as it ages; finer the greater it is.
static func _lump(c: Vector2, r: float, seed: float, roll: float) -> Array:
	var out := []
	var m := 5 + int(seed * 2.99)
	var n := clampi(int(r * 0.8), 30, 84)
	for j in n:
		var a := TAU * j / n
		var f := 0.88 + 0.17 * absf(sin(a * m * 0.5 + seed * 7.0 + roll * 0.5)) + 0.04 * sin(a * 3.0 - roll)
		out.append(c + Vector2(cos(a), sin(a) * 0.9) * r * f)
	return out


## A curl cut in a billow, as in the user's smoke: in from its lower edge on the side the
## wind takes it, up that side and over under its top, winding in on itself; broad where
## it comes in and tapering away. On a few, a fleck of bone along the top.
static func _whorl(k: Cutter, c: Vector2, r: float, seed: float, roll: float) -> void:
	var pts := []
	var from := PI * 0.82 + 0.18 * sin(roll * 0.7)
	for j in 9:
		var u := j / 8.0
		var a := from + u * PI * 1.3
		pts.append(c + Vector2(cos(a), sin(a) * 0.9) * r * lerpf(0.9, 0.3, u))
	var w := minf(r * (0.13 + 0.04 * seed), 9.0)
	k.band(pts, [w, w * 1.05, w, w * 0.9, w * 0.75, w * 0.58, w * 0.4, w * 0.2, 0.0], Cutter.INK)
	if seed < 0.09 and r > 40.0:
		k.cut(c + Vector2.from_angle(-PI * 0.18) * r * 0.82, c + Vector2.from_angle(-PI * 0.48) * r * 0.82, minf(r * 0.09, 7.0), Cutter.WHITE, -r * 0.06)


## The light lifted along a billow's top, toward the light: a sliver of bone hugging its
## rim inside, longest at the crown and dying away down either side.
static func _lit(k: Cutter, c: Vector2, r: float, seed: float, roll: float) -> void:
	var pts := []
	var from := -PI * (0.92 - 0.12 * seed) + 0.1 * sin(roll * 0.6)
	for j in 7:
		var a := from + j / 6.0 * PI * 0.55
		pts.append(c + Vector2(cos(a), sin(a) * 0.9) * r * 0.8)
	var w := minf(r * 0.075, 6.0)
	k.band(pts, [0.0, w * 0.7, w, w, w * 0.8, w * 0.45, 0.0], Cutter.WHITE)


## It rolls in over the street on the wind, from our right: a black bank, its front a
## wall of billows.
static func _rolls(k: Cutter, came: float, f: int) -> void:
	var front := lerpf(k.half + 200.0, -k.half - 260.0, came)
	k.mass([Vector2(k.half + 80, -60), Vector2(front, -60), Vector2(front, 780), Vector2(k.half + 80, 780)], Cutter.INK)
	var puffs := []
	for i in 9:
		var y := -40.0 + i * 100.0 + 30.0 * (k.roll(i, 3.0 + f) - 0.5)
		var r := 80.0 + 50.0 * k.roll(i, 5.0)
		puffs.append([Vector2(front - r * 0.3 + 50.0 * k.roll(i, 7.0 + f), y), r, k.roll(i, 9.0), f * 0.9 + i])
	_cut_puffs(k, puffs, 8.0)


## The smoke banked in the corners of the street behind him: puffs welling up out of
## the foot of the page one a drawing, each rising, swelling and drifting downwind, those
## by the edge longest, so it heaps there; its top breaking up. The left is the smaller.
## It rises into place behind the smoke that rolled in, and behind him.
static func _bank(k: Cutter, t: float) -> void:
	var squeeze := clampf((k.half - 400.0) / 460.0, 0.6, 1.0)
	var up: float = _between(t, 0.25, [0.4, 0.75, 1.0]) if t >= 0.25 else 0.4
	for s: float in [-1.0, 1.0]:
		var wide := (300.0 if s > 0.0 else 230.0) * squeeze
		var size := 1.0 if s > 0.0 else 0.82
		var puffs := []
		for n in range(floori((t + 3.0) * 6.0), -1, -1):
			var te := n / 6.0 - 3.0
			var a := t - te
			var seed := Cutter.roll(n, 51.0 + s)
			var inward := Cutter.roll(n, 52.0 + s)
			var c := Vector2(s * (k.half + 30.0 - wide * inward), 800.0 + (1.0 - up) * 320.0 - (90.0 * a + 10.0 * a * a)) + WIND * (14.0 * a + 16.0 * a * a)
			c.x += 14.0 * sin(TAU * te / 1.7 + seed * 5.0)
			var r := (36.0 + 26.0 * minf(a, 2.4)) * size * (0.8 + 0.4 * seed) * lerpf(1.2, 0.72, inward)
			_add(puffs, c, r, seed, a, (1.5 + 1.4 * (1.0 - inward)) * (0.85 + 0.3 * seed))
		_cut_puffs(k, puffs, 6.0)


# ------------------------------------------------------------------ the pot thrown
## Where the pot's belly is as it leaves his hand, lifted to his mask.
static func _released() -> Vector2:
	var p: Vector2 = LIFT[LIFT.size() - 1]
	var grip := (Print.GRIP - Print.WRIST + Print.POT_MID).rotated(p.x)
	return Print.FOOT + Print.WRIST + Vector2(0, p.y) + grip


## The pot drawn whole about its belly, the gas full in its vents, its lid on and the top
## of its handle showing.
static func _pot(k: Cutter, at: Vector2, turn: float, size: float) -> void:
	k.push(at, turn, Vector2(size, size))
	k.push(-Print.POT_MID)
	for row: Array in Print.POT:
		k.path(row[1], row[0])
	_vents(k, -1)
	k.band(k.through(HANDLE, 4), [9.0, 9.0, 9.5, 9.0, 8.5], Cutter.WHITE)
	k.push(Print.KNOB - Print.GRIP)
	for row: Array in Print.LID:
		k.path(row[1], row[0])
	k.pop()
	k.pop()
	k.pop()


## The pot coming at us, turning over, its smoke streaming back the way it came in
## billows, swelling the further back they are.
static func _flying(k: Cutter, t: float) -> void:
	var from := _released()
	var hit := _hit(k.half)
	var at: Vector2 = k.pose(t, HURL, [from.lerp(hit, 0.4), from.lerp(hit, 0.8)])
	var size: float = k.pose(t, HURL, [1.45, 2.5])
	var turn: float = k.pose(t, HURL, [-0.7, 0.55])
	var back := (from - at).normalized()
	var long := (from - at).length() + 90.0
	var puffs := []
	for i in 6:
		var s := (i + 1) / 6.0
		var c := at + back * long * s * 0.9 + back.orthogonal() * sin(s * 5.0 + turn * 3.0) * 26.0 * size * s
		puffs.append([c, (10.0 + 26.0 * s) * size * 0.7 * (1.0 - 0.5 * s * s), Cutter.roll(i, 41.0), turn * 4.0 + i])
	_cut_puffs(k, puffs, 5.0)
	_pot(k, at, turn, size)


## It strikes: one drawing in green, the pot bursting on us.
static func _blow(k: Cutter) -> void:
	var hit := _hit(k.half)
	k.sheet(Cutter.FOE)
	k.rays(hit, 150.0, 1300.0, 41, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	k.push(hit, 0.3, Vector2(3.4, 3.4))
	k.push(-Print.POT_MID)
	k.path(Print.POT[0][1], Cutter.INK)
	k.pop()
	k.pop()
	for i in 6:
		var a := TAU * (i + 0.4 * k.roll(i, 3.0)) / 6.0
		k.push(hit + Vector2.from_angle(a) * 300.0, a, Vector2(1.4, 1.4))
		k.path(SHARD, Cutter.INK)
		k.pop()


## Where it burst the smoke boils out over the page, billow on billow, rolling as they
## swell, gouts flung out of it; the pieces of the pot thrown out of it.
static func _burst(k: Cutter, t: float, b: int) -> void:
	var r: float = CLOUD * float(k.pose(t, STRIKE + 0.083, [0.36, 0.6, 0.82, 1.0]))
	var grow := r / CLOUD
	var since := t - STRIKE - 0.083
	var c := _hit(k.half) + WIND * 40.0 * grow
	var puffs := []
	for i in 7:
		var d := Vector2.from_angle(TAU * (i + 0.6 * k.roll(i, 11.0)) / 7.0)
		var seed := k.roll(i, 12.0)
		_add(puffs, c + d * (r * (0.95 + 0.25 * seed) + 230.0 * since), r * (0.16 + 0.06 * seed) + 40.0 * since, seed, since, 0.9)
	for i in BURST.size():
		var p: Array = BURST[i]
		var o: Vector2 = p[0]
		puffs.append([c + o * r, float(p[1]) * r * (1.0 + 0.06 * sin(i * 2.3 + since * 9.0)), k.roll(i, 5.0), since * 3.0 + i])
	_cut_puffs(k, puffs, 10.0)
	for i in 7:
		var a := TAU * (i + 0.5 * k.roll(i, 7.0)) / 7.0
		k.push(c + Vector2.from_angle(a) * r * (1.04 + 0.22 * k.roll(i, 9.0)), a + 0.8 * k.roll(i, 4.0) + 0.3 * (b % 2), Vector2(1.1, 1.1) * (0.6 + 0.4 * grow))
		k.path(SHARD, Cutter.WHITE, 5.0, Cutter.INK)
		k.pop()


## The edge of the burst at `c` this big: the farthest of its billows round about.
static func _outline(c: Vector2, r: float) -> Array:
	var out := []
	for i in 56:
		var u := Vector2.from_angle(TAU * i / 56.0)
		var far := 0.0
		for p: Array in BURST:
			var d: Vector2 = p[0] * r
			var big: float = float(p[1]) * r
			var along := d.dot(u)
			var room := along * along - (d.dot(d) - big * big)
			if room >= 0.0:
				far = maxf(far, along + sqrt(room))
		out.append(c + u * far)
	return out


# ------------------------------------------------------------------ how it goes
## Where the pot strikes: off on his near side, downwind, over the smoke he drew in.
static func _hit(half: float) -> Vector2:
	return Vector2(-clampf(half - 300.0, 330.0, 520.0), 300.0)


## The smoke that boiled through, and the rest of the page in eight around it, cut on
## wavering lines out from it.
static func pieces(half: float) -> Array:
	var c := _hit(half) + WIND * 40.0
	var out := [_outline(c, CLOUD)]
	var far := half * 2.0 + 900.0
	var cuts := []
	for s in 8:
		var a := TAU * (s + 0.3 * (Cutter.roll(s, 2.0) - 0.5)) / 8.0
		var line := []
		for q in 6:
			var r := lerpf(CLOUD * 0.9, far, pow(q / 5.0, 1.6))
			line.append(c + Vector2.from_angle(a + 0.16 * sin(q * 1.9 + s)) * r)
		cuts.append(line)
	for s in 8:
		var a: Array = cuts[s]
		var z: Array = cuts[(s + 1) % 8]
		var ring := []
		ring.append_array(a)
		for q in range(5, -1, -1):
			ring.append(z[q])
		out.append(ring)
	return out


static func behind(_t: float) -> int:
	return -1


## The smoke goes first, off on the wind; a drawing later the rest goes after it, piece
## by piece, those downwind first, each turning over as the wind takes it.
static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	if i == 0:
		return Transform2D(-0.4 * u, Vector2.ONE * (1.0 + 0.6 * u), 0.0, WIND * 900.0 * u * u)
	var a := TAU * (i - 1 + 0.5) / 8.0
	var lee := 0.5 + 0.5 * Vector2.from_angle(a).dot(WIND)
	var wait := 0.12 + 0.3 * (1.0 - lee)
	var v := maxf(0.0, u - wait) / (1.0 - wait)
	return Transform2D((-0.5 if i % 2 else 0.4) * v, WIND * (half * 2.4) * v * v + Vector2(0, -140.0 * v))
