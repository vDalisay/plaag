extends RefCounted
## The grate tips towards the pyre. He plucks out a burning bone and casts it
## through the light, leaving a burnt hole that opens the page.

const Print := preload("res://scripts/modes/endless/announce/bone_burner_print.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const HEAD := "bone_burner"
const END := 3.2
const TEAR := 2.84
const STILL := 1.9
const RISE := 0.42
const CATCH := 0.92
const DRAW := 2.17
const HURL := 2.33
const STRIKE := 2.5
const GLARE := Vector2(40, 330)
const BURNT := 150.0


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
		k.rays(GLARE, 330.0, k.pose(t, 0.33, [700.0, 1100.0, 1400.0, 1300.0]), 34, 6.0 + b % 2 * 0.02, Cutter.WHITE, -PI - 0.2, 0.2, 0.31)
	_flames(k, k.pose(t, 0.25, [0.3, 0.62, 0.9, 1.08, 1.0]), b)
	if t >= RISE:
		var up: float = k.pose(t, RISE, [520.0, 330.0, 150.0, 40.0, -16.0, 6.0, 0.0])
		_portrait(k, up, t, f)
	if t >= STRIKE + 0.083:
		_ring(k, t, b)
	k.pop()
	if t >= HURL and t < STRIKE:
		_flying(k, t, f)
	if t >= 1.5:
		k.name_at(Vector2(0, 114) + jolt * 0.28, k.pose(t, 1.5, [120.0, 98.0, 104.0]))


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


## His pyre, low along the street behind him: short tongues hollowed to a lit edge,
## tallest out at the corners and kept down under the name, so the dark round him
## stays his.
static func _flames(k: Cutter, far: float, b: int) -> void:
	var n := ceili((k.half + 80.0) * 2.0 / 76.0)
	for i in n:
		var x := lerpf(-k.half - 80.0, k.half + 80.0, (i + 0.5 + 0.5 * (k.roll(i, 3.0) - 0.5)) / n)
		var out := smoothstep(400.0, 800.0, absf(x))
		var tall := lerpf(110.0, 310.0, out) * (0.72 + 0.28 * k.roll(i, 5.0)) * (1.0 if i % 2 else 0.8) * far
		var side := 1.0 if x >= 0.0 else -1.0
		var lean := side * 80.0 * out + 50.0 * (k.roll(i, 7.0 + b % 2) - 0.5)
		var sway := (20.0 + 18.0 * k.roll(i, 9.0)) * (1.0 if k.roll(i, 4.0 + b % 2) > 0.5 else -1.0)
		var root := Vector2(x, 790.0)
		var line := k.through([root, root + Vector2(lean * 0.2 + sway, -tall * 0.36), root + Vector2(lean * 0.55 - sway * 0.8, -tall * 0.7), root + Vector2(lean, -tall)], 6)
		var w := (66.0 + 30.0 * k.roll(i, 2.0)) * minf(far, 1.0)
		k.band(line, [w * 0.8, w, w * 0.92, w * 0.66, w * 0.34, 0.0], Cutter.WHITE, 6.0, Cutter.INK)
		# A black tongue inside, off to one side: only a lit edge is left of it.
		var aside := 0.07 if sway > 0.0 else -0.07
		var inner := []
		for j in 6:
			var v := j / 5.0 * 0.84
			inner.append(k.along(line, v) + k.way(line, v).orthogonal() * w * aside * (1.0 - v))
		k.band(inner, [w * 0.56, w * 0.69, w * 0.6, w * 0.39, w * 0.15, 0.0], Cutter.INK)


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


static func _portrait(k: Cutter, up: float, t: float, f: int) -> void:
	var breath := sin(t * 5.1)
	k.bust(up, 40.0, breath)
	k.impression(Print.BODY)
	k.impression(Print.GRATE, Vector2(126, 118), 0.03 * breath, Vector2(0, 2.0 * breath))
	# A live coal shines through the slats when the fire surges.
	if f % 7 in [1, 2]:
		k.cut(Vector2(131, 121), Vector2(142, 113), 3.8, Cutter.FOE)
	if t < HURL:
		var turn: float = k.pose(t, DRAW, [0.0, 0.16, 0.31])
		var raised: float = k.pose(t, CATCH, [86.0, 34.0, -6.0, 0.0])
		k.push(Vector2(43, 205 + raised), turn)
		k.push(Vector2(-43, -205))
		k.impression(Print.BONE)
		var heat: float = [0.93, 1.03, 0.96, 1.06, 0.99][f % 5]
		k.impression(Print.FIRE, Vector2(44, 91), sin(f * 1.47) * 0.09, Vector2.ZERO, Vector2(1.0, heat))
		for i in 5:
			var u := fposmod(t * 1.91 + 0.19 * i, 1.0)
			var toe := Vector2(36.0 + 29.0 * sin(i * 3.7 + 4.0 * u), 73.0 - 92.0 * u)
			k.cut(toe, toe + Vector2(8.0, -9.0) * (1.0 - u), 2.8 * (1.0 - u), Cutter.FOE, 1.5)
		k.pop()
		k.pop()
	else:
		# The hand opens after the cast.
		k.path("M20 285L16 229 4 200 11 187 26 203 32 156 39 159 43 199 58 154 63 160 55 210 68 193 71 202 54 246 58 292Z", Cutter.INK, 2.0)
		k.cut(Vector2(42, 220), Vector2(33, 241), 4.0, Cutter.WHITE, 2.0)
	k.end_bust()


static func _flying(k: Cutter, t: float, f: int) -> void:
	var from := Vector2(-126, 342)
	var at: Vector2 = k.pose(t, HURL, [from, from.lerp(_hit(k.half), 0.6)])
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
	var hit := _hit(k.half)
	k.sheet(Cutter.WHITE)
	k.rays(hit, 150.0, 1300.0, 41, 7.0, Cutter.INK, 0.0, TAU, 1.3)
	k.push(hit, 2.9, Vector2(2.6, 2.6))
	_bone(k, Vector2(-90, 0), Vector2(90, 0), 32.0, Cutter.INK, 0.0, Cutter.INK)
	k.pop()


## Where it struck, the page catches and burns through: a hole eaten out from the
## blow, small at first, its edge charred and curling in bone, the hunter's fire only
## along the side it eats towards, the page round it scorched black.
static func _ring(k: Cutter, t: float, b: int) -> void:
	var hit := _hit(k.half)
	var r: float = k.pose(t, STRIKE + 0.083, [55.0, 105.0, 135.0, BURNT])
	var grow := r / BURNT
	var edge := []
	var lip := []
	var scorch := []
	for i in 32:
		var p := _rag(i, r, k.half)
		var out := (p - hit).normalized()
		edge.append(p)
		lip.append(p + out * (13.0 + 9.0 * k.roll(i, 9.0 + b % 2)))
		scorch.append(p + out * (38.0 + 18.0 * k.roll(i, 11.0)))
	k.mass(scorch, Cutter.INK)
	# The fire, up off the side it eats towards.
	var toward := Vector2(0.8, -0.6)
	var lines := []
	var widths := []
	for i in 32:
		var p: Vector2 = edge[i]
		var out := (p - hit).normalized()
		var lead := out.dot(toward)
		if lead < 0.2 or (i % 2 == 1 and lead < 0.6):
			continue
		var h := (44.0 + 70.0 * k.roll(i, 5.0 + b % 2)) * lead * (0.5 + 0.5 * grow)
		var up := (out + Vector2(0, -1.2)).normalized()
		var root := p + out * 12.0
		lines.append(k.through([root, root + up * h * 0.45 + up.orthogonal() * 14.0 * (k.roll(i, 8.0 + b % 2) - 0.5), root + up * h], 4))
		var w := (26.0 + 18.0 * k.roll(i, 3.0)) * (0.6 + 0.4 * grow)
		widths.append([w, w * 0.78, 0.0])
	for i in lines.size():
		var w: Array = widths[i]
		k.band(lines[i], [w[0] + 12.0, w[1] + 12.0, 10.0], Cutter.INK)
	for i in lines.size():
		k.band(lines[i], widths[i], Cutter.FOE)
	for i in lines.size():
		var line: Array = lines[i]
		var w: Array = widths[i]
		k.band(k.through([line[0], k.along(line, 0.4)], 3), [w[0] * 0.42, 0.0], Cutter.WHITE)
	# The charred edge, in bone, and the hole in it.
	k.mass(lip, Cutter.WHITE)
	k.mass(edge, Cutter.INK)
	for i in 32:
		var p: Vector2 = lip[i]
		var out := (p - hit).normalized()
		var curl := out.orthogonal() * (1.0 if i % 2 else -1.0)
		var luck := k.roll(i, 13.0 + b % 2)
		if luck > 0.62:
			# A curl of it lifting off.
			k.band(k.through([p - out * 4.0, p + out * 10.0 + curl * 6.0, p + out * 16.0 + curl * 18.0, p + out * 8.0 + curl * 26.0], 4), [10.0, 9.0, 7.0, 0.0], Cutter.WHITE)
		elif luck < 0.3:
			# Char bitten into it.
			k.cut(p - out * 22.0, p + out * 3.0, 7.0, Cutter.INK)


# ------------------------------------------------------------------ how it goes
## Where the bone strikes: off his shoulder, clear of his face and the rake's hook.
static func _hit(half: float) -> Vector2:
	return Vector2(minf(500.0, half - 190.0), 370.0)


## The edge of the hole it burns, `r` across, ragged; the same edge cuts the page.
static func _rag(i: int, r: float, half: float) -> Vector2:
	var a := TAU * i / 32.0
	return _hit(half) + Vector2(cos(a), sin(a)) * r * (0.84 + 0.3 * Cutter.roll(i, 4.0))


## The hole that burnt through, and the rest of the page in eight around it.
static func pieces(half: float) -> Array:
	var hit := _hit(half)
	var disc := []
	for i in 32:
		disc.append(_rag(i, BURNT, half))
	var out := [disc]
	var far := half * 2.0 + 900.0
	for s in 8:
		var ring := []
		for q in 5:
			ring.append(_rag((s * 4 + q) % 32, BURNT, half))
		for q in 3:
			var a := TAU * (s * 4 + 4 - q * 2) / 32.0
			ring.append(hit + Vector2(cos(a), sin(a)) * far)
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
