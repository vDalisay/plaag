extends RefCounted
## The Church's people, cut as one block per pose. +Z is where a figure faces.
## Black masses in mantles, heads sunk between the shoulders, big pale hands; the
## light is a few slivers along the top of a fold. Each has one great shape that
## is still told in the middle of a black Colony, seen from far up: the bearers a
## bone cloth over the shoulder, the cowls a bone mask, the penitents their cone, the
## Inquisitor his cross; and the enemy's ink is in cuffs, blades and the one badge.

const Knife := preload("res://scripts/modes/endless/church/knife.gd")
const Cast := preload("res://scripts/modes/endless/church/cast.gd")
const Block := Knife.Block
const Set := Knife.Set
const Robe := Knife.Robe
const INK := Cast.K_INK
const BONE := Cast.K_BONE
const WHITE := Cast.K_WHITE
const FOE := Cast.K_FOE
const LIT := Cast.K_LIT
const GREY := Cast.K_GREY
const LINEN := Cast.K_LINEN
const DARK := Cast.K_DARK


static func _cloth(s: Set, robe: Robe, cloth: Color) -> void:
	var sides := 30
	var heights := []
	for i in Robe.ROWS.size() - 1:
		heights.append(Robe.ROWS[i][0])
		heights.append((Robe.ROWS[i][0] + Robe.ROWS[i + 1][0]) * 0.5)
	heights.append(Robe.ROWS[-1][0])
	var rows := []
	for i in heights.size():
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * k / sides
			var p := robe.skin(heights[i], a)
			if i == 0:
				# The hem is torn into strips that drag.
				var strip: float = [0.0, 0.2, 1.0, 0.1, 0.0, 0.55, 0.0, 0.0, 0.8, 0.2, 0.0, 0.35, 0.0][k % 13]
				p += Vector3(cos(a), 0, sin(a)) * 0.22 * strip
				p.y = 0.11 * (1.0 - strip)
			ring.append(p)
		rows.append(ring)
	for i in rows.size() - 1:
		var heart := robe.middle((heights[i] + heights[i + 1]) * 0.5)
		for k in sides:
			s.dark.quad(rows[i][k], rows[i + 1][k], rows[i + 1][(k + 1) % sides], rows[i][(k + 1) % sides], cloth, heart)
	var under := robe.middle(0.0) + Vector3.UP * 0.12
	for k in sides:
		s.dark.tri(under, rows[0][k], rows[0][(k + 1) % sides], INK, under + Vector3.UP)


## The short cape over the shoulders, dagged.
static func _mantle(s: Set, robe: Robe, ink: Color, low: float, grow: float) -> void:
	var sides := 26
	var rows := []
	for i in 4:
		var ring: Array[Vector3] = []
		var h := lerpf(1.60, low, [0.0, 0.3, 0.66, 1.0][i])
		for k in sides:
			var a := TAU * k / sides
			var at := h
			if i == 3:
				at -= [0.0, 0.13, 0.03, 0.18, 0.05, 0.10, 0.0, 0.16][k % 8]
			ring.append(robe.skin(at, a, grow * [0.15, 0.8, 1.0, 1.25][i]))
		rows.append(ring)
	for i in 3:
		for k in sides:
			(s.trim if ink == FOE else s.dark).quad(rows[i][k], rows[i + 1][k], rows[i + 1][(k + 1) % sides], rows[i][(k + 1) % sides], ink, robe.middle(1.2))
	for k in sides:
		s.dark.tri(robe.middle(low), rows[3][k], rows[3][(k + 1) % sides], INK, robe.middle(1.8))


const FOLDS := [[0.06, 1.05, 0.86, 1.30, 0.13], [0.04, 2.15, 0.58, 1.95, 0.10], [0.10, 0.25, 0.66, 0.45, 0.09], [0.05, 3.30, 0.74, 3.0, 0.11], [0.04, 4.40, 0.95, 4.62, 0.12], [0.08, 5.30, 0.52, 5.15, 0.08]]
const CAPE := [[1.10, 2.75, 1.50, 2.5, 0.10], [1.14, 2.10, 1.40, 2.0, 0.06], [1.12, 0.35, 1.46, 0.6, 0.08], [1.12, 3.75, 1.48, 4.05, 0.09], [1.16, 5.6, 1.44, 5.4, 0.06]]


## pose: step (-1..1), lean, bob, hood ("cowl", "cone", "bald", "hook"), left and right
## (hands, from the shoulder), prop, kneel (0..1), side, wide, train, nod, turn.
static func person(pose: Dictionary) -> Set:
	var s := Set.new()
	var robe := Robe.new(pose)
	_cloth(s, robe, INK)
	# The priests' short cape is the Church's ink, gouged black: it is what is seen of
	# them in a swarm from far off. The bearers have their yoke, and he has his hood.
	var caped: bool = pose.get("hood", "cowl") in ["cowl", "cone"]
	# Those who serve a lit thing wear it lit (`cape_ink`; the Bell's ringer and team).
	var hem: float = pose.get("cape", 1.16) - (0.08 if caped else 0.0)
	_mantle(s, robe, pose.get("cape_ink", FOE if caped else DARK), hem, 0.13 if caped else 0.10)
	# The Bell's team haul in a strap (`strap`, how slack it hangs).
	if pose.has("strap"):
		_strap(s, robe, pose.get("strap", 0.0), hem, 0.13 if caped else 0.10)
	# Few cuts, in two families: up from the hem, and off the shoulders.
	for c: Array in pose.get("folds", FOLDS):
		Knife.fold(s.trim, robe, c[0], c[1], c[2], c[3], c[4], BONE)
	for c: Array in CAPE:
		Knife.fold(s.trim, robe, c[0], c[1], c[2], c[3], c[4] * (1.7 if caped else 1.0), INK if caped else BONE, 0.17 if caped else 0.11)
	if pose.get("hood", "cowl") == "bald":
		_yoke(s, robe)
	for f: float in [-1.0, 1.0]:
		# Bare feet out of the dirt, one before the other.
		var ahead := 0.20 + robe.step * f * 0.30
		if robe.kneel > 0.5:
			ahead = -0.62
		if ahead > 0.1 or robe.kneel > 0.5:
			var foot := Vector3(f * 0.20 * robe.wide, 0.07, ahead + 0.16)
			s.pale.tube([foot - Vector3(0, 0, 0.16), foot + Vector3(f * 0.02, 0.02, 0.10), foot + Vector3(f * 0.05, -0.02, 0.28)], [0.07, 0.10, 0.05], LINEN, 6)
	var shoulders := robe.middle(1.36)
	var neck := robe.middle(1.5) + Vector3(0, 0.02, 0.03)
	var head := neck + Vector3(robe.side * 0.10, 0.17, 0.12 + robe.lean * 0.16)
	_head(s, neck, head, pose)
	if pose.get("stole", false):
		_stole(s, robe)
	var hands := {}
	for f: float in [-1.0, 1.0]:
		var to: Vector3 = pose.get("left" if f > 0.0 else "right", Vector3(-0.14 * f, -0.36, 0.34))
		var from := shoulders + Vector3(f * 0.33 * robe.wide, 0.02, 0.02)
		var hand := from + to * 1.08
		_sleeve(s, from, hand, Vector3(f * 0.14, -0.12, -0.04), INK, pose.get("hood", "cowl") != "bald")
		hands[f] = hand
	_prop(s, pose, hands)
	return s


## A bearer's yoke cloth: undyed linen over both shoulders, longer on the one the
## pole lies on, with three black tears in it.
static func _yoke(s: Set, robe: Robe) -> void:
	var sides := 22
	var last := []
	for i in 4:
		var row := []
		for k in sides:
			var a := TAU * k / sides
			var long: float = 0.36 + 0.26 * maxf(0.0, cos(a + 0.4)) + [0.0, 0.09, 0.02, 0.13, 0.05][k % 5]
			row.append(robe.skin(lerpf(1.60, 1.56 - long, i / 3.0), a, [0.05, 0.16, 0.20, 0.24][i]) + Vector3(0, 0.015, 0))
		if i:
			for k in sides:
				# Open at the throat.
				if k in [5, 6] and i < 3:
					continue
				s.pale.quad(last[k], row[k], row[(k + 1) % sides], last[(k + 1) % sides], LINEN, robe.middle(1.3))
		last = row
	for c: Array in [[1.06, 2.6, 1.46, 2.2, 0.09], [1.10, 0.3, 1.42, 0.75, 0.08], [1.04, 5.3, 1.48, 4.9, 0.10], [1.10, 3.9, 1.44, 4.1, 0.07]]:
		Knife.fold(s.trim, robe, c[0], c[1], c[2], c[3], c[4], INK, 0.25)


## The hauling strap of the Bell's team: a broad bone band from the left shoulder, over the
## cape and down across the back to where the rope is made fast at the right hip. Black
## backs bent together in the two-by-two block run into one mass; each man's band parts him
## from the next (18 December). Each band: [height, round the robe (PI/2 the front), width].
const STRAP := [
	[[1.52, 0.80, 0.24], [1.50, 0.30, 0.35], [1.40, -0.30, 0.34], [1.20, -0.95, 0.31], [0.98, -1.40, 0.28], [0.78, -1.80, 0.25], [0.62, -2.15, 0.10]],
]

## `slack`: 0 taut on the rope, 1 let go and hanging; `hem` and `grow` are the cape's (`_mantle`).
static func _strap(s: Set, robe: Robe, slack: float, hem: float, grow: float) -> void:
	var n := 24
	for band: Array in STRAP:
		var path := []
		var outs := []
		var widths := []
		for i in n + 1:
			var u := float(i) / n * (band.size() - 1)
			var j := mini(int(u), band.size() - 2)
			var f := u - j
			var h: float = lerpf(band[j][0], band[j + 1][0], f) - slack * 0.22 * sin(PI * i / n)
			var a: float = lerpf(band[j][1], band[j + 1][1], f)
			# Laid close on the cape: lifted any further, the page inks its edges and eats it.
			path.append(robe.skin(h, a, _over_cape(h, hem, grow) + 0.012))
			outs.append(robe.out(h, a))
			widths.append(lerpf(band[j][2], band[j + 1][2], f))
		for i in n:
			var along: Vector3 = (path[i + 1] - path[i]).normalized()
			var x0: Vector3 = along.cross(outs[i]).normalized() * widths[i] * 0.5
			var x1: Vector3 = along.cross(outs[i + 1]).normalized() * widths[i + 1] * 0.5
			s.trim.quad(path[i] - x0, path[i + 1] - x1, path[i + 1] + x1, path[i] + x0, BONE, path[i] - outs[i])


## How far out the cape lies at `h` (its four rings in `_mantle`), and below its hem the
## strap bridging down onto the robe.
static func _over_cape(h: float, hem: float, grow: float) -> float:
	var t := clampf((1.60 - h) / (1.60 - hem), 0.0, 1.0)
	var g := lerpf(0.15, 0.8, t / 0.3) if t < 0.3 else lerpf(0.8, 1.0, (t - 0.3) / 0.36) if t < 0.66 else lerpf(1.0, 1.25, (t - 0.66) / 0.34)
	return grow * g * smoothstep(hem - 0.34, hem - 0.20, h)

## A narrow band from the neck down the front: the one badge, its end torn.
static func _stole(s: Set, robe: Robe) -> void:
	var last := []
	for i in 6:
		var t := i / 5.0
		var h := lerpf(1.40, 0.62, t)
		var a := PI * 0.5 + 0.30 - 0.10 * t
		var w := lerpf(0.17, 0.28, t)
		var out := 0.14 * (1.0 - t)
		var row := [robe.skin(h, a - w, out) + Vector3(0, 0, 0.04), robe.skin(h, a + w, out) + Vector3(0, 0, 0.04)]
		if i and i != 2:
			s.trim.quad(last[0], row[0], row[1], last[1], FOE, robe.middle(1.0))
		last = row
	for k in 2:
		var low: Vector3 = last[k].lerp(last[1 - k], 0.18)
		s.trim.tri(last[0].lerp(last[1], 0.5 * k), last[0].lerp(last[1], 0.5 + 0.5 * k), low + Vector3(0, -0.10 - 0.07 * k, 0.02), FOE, robe.middle(1.0))


static func _head(s: Set, neck: Vector3, head: Vector3, pose: Dictionary) -> void:
	# It looks up out of the shoulders.
	var out := Vector3(float(pose.get("turn", 0.0)), float(pose.get("nod", 0.42)), 1.0).normalized()
	var across := Vector3.UP.cross(out).normalized()
	var up := out.cross(across)
	match String(pose.get("hood", "cowl")):
		"cowl":
			_cowl(s, head, out, across, up)
		"bald":
			_monk(s, neck, head, out, across, up)
		"cone":
			_penitent(s, neck, head, pose)
		"hook":
			_hook(s, neck, head, pose)


## A deep hood that comes to a point and falls back, and a hole for a face.
static func _cowl(s: Set, head: Vector3, out: Vector3, across: Vector3, up: Vector3) -> void:
	var rings := []
	for r: Array in [[-0.02, -0.34, 0.31, 0.27], [0.0, -0.14, 0.36, 0.33], [0.02, 0.04, 0.345, 0.335], [0.02, 0.20, 0.27, 0.28], [-0.03, 0.36, 0.17, 0.19], [-0.15, 0.50, 0.08, 0.09], [-0.33, 0.54, 0.012, 0.012]]:
		rings.append([head + out * r[0] + up * r[1] + across * 0.05 * maxf(0.0, r[1]), across, out, r[2], r[3]])
	Knife.loft(s.dark, rings, INK, 12, false)
	# The hole: a wide hem of the Church's ink, gone under the chin.
	var hole := func(k: int, grow: float) -> Vector3:
		var a := TAU * k / 14
		var y := sin(a)
		return head + across * cos(a) * 0.205 * grow + up * (y * 0.225 * grow - 0.03 + 0.05 * maxf(0.0, y) * (1.0 - absf(cos(a)))) + out * (0.40 - 0.10 * absf(cos(a)) * grow - 0.06 * maxf(0.0, y))
	var deep := head + out * 0.395 - up * 0.02
	for k in 14:
		var n := (k + 1) % 14
		s.trim.tri(deep, hole.call(k, 1.0), hole.call(n, 1.0), INK, head)
		if k in [10, 11, 12] or k == 2:
			continue
		var thick: float = 0.62 if k < 8 else 0.34
		s.trim.quad(hole.call(k, 1.0), hole.call(n, 1.0), hole.call(n, 1.0 + thick * (1.0 if k != 1 else 0.3)), hole.call(k, 1.0 + thick), FOE, head)
	# In it a mask of bone, long and blank, with black slits and a crack.
	var face := []
	for p: Array in [[0.0, 0.20], [0.12, 0.17], [0.185, 0.06], [0.175, -0.07], [0.12, -0.20], [0.02, -0.31], [-0.09, -0.22], [-0.165, -0.09], [-0.185, 0.05], [-0.11, 0.18]]:
		face.append(head + across * p[0] * 1.34 + up * (p[1] * 1.32 - 0.02) + out * (0.45 - 0.5 * p[0] * p[0]))
	var mid := head + out * 0.50 - up * 0.02
	for k in face.size():
		s.trim.tri(mid, face[k], face[(k + 1) % face.size()], BONE, head)
	for f: float in [-1.0, 1.0]:
		var e := mid + across * f * 0.095 + up * (0.04 + 0.015 * f)
		Knife.nick(s.trim, e - across * f * 0.075 - up * 0.03, e + across * f * 0.08 + up * 0.035, out, 0.085, INK)
	Knife.nick(s.trim, mid + up * 0.20 + across * 0.05, mid - up * 0.02 + across * 0.012, out, 0.035, INK)
	Knife.nick(s.trim, mid - up * 0.17 - across * 0.07, mid - up * 0.165 + across * 0.06, out, 0.035, INK)
	# One cut up the side of the point.
	Knife.nick(s.trim, head + across * 0.28 + up * 0.10 + out * 0.14, head + across * 0.07 + up * 0.46 - out * 0.10, (across + up * 0.5 + out * 0.4).normalized(), 0.075, BONE, (across + up) * 0.04)


## Eyes in the dark: two slits, one lower than the other.
static func _slits(s: Set, at: Vector3, out: Vector3, across: Vector3, up: Vector3) -> void:
	for f: float in [-1.0, 1.0]:
		var c := at + across * f * 0.085 + up * (0.02 + 0.015 * f)
		Knife.nick(s.trim, c - across * f * 0.07 - up * 0.035, c + across * f * 0.07 + up * 0.03, out, 0.065, BONE)


static func _monk(s: Set, neck: Vector3, head: Vector3, out: Vector3, across: Vector3, up: Vector3) -> void:
	# The thrown back cowl is a roll of cloth under the jaw.
	var roll := []
	for k in 9:
		var a := TAU * k / 8
		roll.append(neck + Vector3(cos(a) * 0.27, 0.02 + 0.05 * sin(a + 3.6), sin(a) * 0.25))
	s.dark.tube(roll, Knife.same(0.12, 9), INK, 6)
	var c := head + up * 0.02
	Knife.loft(s.pale, [[c - up * 0.24 + out * 0.10, across, out, 0.10, 0.10], [c - up * 0.10 + out * 0.03, across, out, 0.18, 0.20], [c + up * 0.06, across, out, 0.205, 0.235], [c + up * 0.19 - out * 0.03, across, out, 0.14, 0.16], [c + up * 0.24 - out * 0.03, across, out, 0.02, 0.02]], LINEN, 10)
	# Hair in a broken ring round the crown.
	for k in 11:
		if k == 4:
			continue
		var a := TAU * k / 11 + 0.15
		var d := across * cos(a) + out * sin(a)
		var long: float = [0.16, 0.22, 0.13, 0.19][k % 4] * (0.7 if sin(a) > 0.4 else 1.1)
		var root := c + up * 0.15 - out * 0.02 + d * 0.135
		var w := (across * -sin(a) + out * cos(a)) * 0.085
		s.trim.tri(root - w + d * 0.05, root + w + d * 0.05, c + up * (0.12 - long) + d * 0.235, INK, c)
		s.trim.tri(root - w + d * 0.05, root + w + d * 0.05, root + up * 0.05 - d * 0.035, INK, c)
	for f: float in [-1.0, 1.0]:
		# Sockets and a gaping mouth: he is at the end of his strength.
		s.trim.gem(c + out * 0.19 + across * f * 0.088 + up * 0.015, (out + across * f * 0.3).normalized(), 0.062, INK)
		s.pale.gem(c + across * f * 0.215 - up * 0.02, (across * f).normalized(), 0.055, LINEN)
	var mouth := c + out * 0.205 - up * 0.12
	s.trim.tri(mouth - across * 0.07 + up * 0.01, mouth + across * 0.07 + up * 0.02, mouth - up * 0.12 - out * 0.01 + across * 0.01, INK, c)


## The penitent's hood: a tall crooked point of bone cloth with two black holes.
static func _penitent(s: Set, neck: Vector3, head: Vector3, pose: Dictionary) -> void:
	var tall: float = pose.get("tall", 1.0)
	var bend: Vector3 = pose.get("bend", Vector3(0.10, 0, -0.16))
	var tip := head + Vector3(0, tall, 0) + bend
	var kink := head + Vector3(0, tall * 0.62, 0) + bend * 0.45 + Vector3(-0.05, 0, 0.02)
	var x := Vector3.RIGHT
	var z := Vector3.BACK
	var rings := [[neck + Vector3(0, -0.20, 0.06), x, z, 0.42, 0.41], [neck + Vector3(0, -0.02, 0.04), x, z, 0.36, 0.35], [head + Vector3(0, 0.04, 0), x, z, 0.33, 0.33],
		[head + Vector3(0, 0.24, 0) + bend * 0.1, x, z, 0.27, 0.27], [kink, x, z, 0.16, 0.16], [tip, x, z, 0.03, 0.03]]
	Knife.loft(s.pale, rings, LINEN, 10)
	if pose.get("dipped", false):
		_dipped(s, rings)
	for f: float in [-1.0, 1.0]:
		var eye := head + Vector3(f * 0.13, 0.10 + 0.02 * f, 0.315)
		s.trim.gem(eye, Vector3(f * 0.3, 0.3, 1.0).normalized(), 0.095, INK)
		s.trim.tri(eye + Vector3(-0.045, -0.03, 0.02), eye + Vector3(0.045, -0.03, 0.02), eye + Vector3(f * 0.03, -0.24, 0.03), INK, head)
	# The shaded side is hatched, the cloth's edge is notched.
	for k in 4:
		var t: float = [0.02, 0.20, 0.34, 0.60][k]
		var r := lerpf(0.335, 0.16, t)
		var at := head + Vector3(0, tall * t, 0) + bend * t * 0.6
		Knife.nick(s.trim, at + Vector3(-r * 0.98, 0.10, -r * 0.1), at + Vector3(-r * 0.45, -0.02, r * 0.88), Vector3(-0.8, 0.2, 0.5).normalized(), [0.07, 0.05, 0.075, 0.05][k], INK)
	for k in 8:
		if k % 3 == 1:
			continue
		var a := TAU * k / 8 + 0.2
		var low := neck + Vector3(cos(a) * 0.44, -0.22, 0.06 + sin(a) * 0.43)
		s.trim.tri(low + Vector3(-sin(a), 0, cos(a)) * 0.12, low - Vector3(-sin(a), 0, cos(a)) * 0.12, low + Vector3(0, 0.18, 0), FOE, neck)


## The Bell team's points are dipped in the enemy's ink (18 December, the owner: some green on
## the thing that points out): the last of the point all round, the dip's edge torn and run back
## down the hood in three tongues, so that one shows whichever way the cart runs (his left when
## it runs left on the page, his back when it runs up it, his right when it runs right). Each tongue:
## [round the hood from his left (+X; PI/2 the front), how far back it runs in rings, half its width].
const DIP := [[0.10, 1.30, 0.62], [-1.62, 0.95, 0.46], [3.70, 1.12, 0.46]]
## Where the dip's edge lies (rings of the hood: 4 the kink, 5 the tip), and how it is torn.
## From 55 m the page's contour eats the narrow point, so the dip comes down to the kink and
## its tongues past it, where the hood is broad enough to keep its colour (18 December, filmed).
const DIP_FROM := 3.88
const DIP_TORN := [0.0, 0.07, -0.03, 0.10, 0.02, -0.05, 0.08, 0.0, -0.02, 0.06, 0.11, -0.04]


## `rings`: the hood's (`_penitent`). The dip lies 0.016 over the cloth, its faces the cloth's own way.
static func _dipped(s: Set, rings: Array) -> void:
	var last := rings.size() - 1
	# Closed past the cloth's own tip, so that no bone shows at the very point.
	var apex: Vector3 = rings[last][0] + ((rings[last][0] as Vector3) - rings[last - 1][0]).normalized() * 0.04
	var on := func(u: float, a: float, grow: float) -> Vector3:
		var i := mini(int(u), last - 1)
		var f := u - i
		var lo: Array = rings[i]
		var hi: Array = rings[i + 1]
		var mid := (lo[0] as Vector3).lerp(hi[0], f)
		if grow < 0.0:
			return mid
		if u >= last:
			return apex
		return mid + Vector3.RIGHT * cos(a) * (lerpf(lo[3], hi[3], f) + grow) + Vector3.BACK * sin(a) * (lerpf(lo[4], hi[4], f) + grow)
	var n := 20
	var rows := 6
	var cols := []
	for k in n + 1:
		var a := TAU * k / n
		var deepest := 0.0
		for t: Array in DIP:
			var off := absf(wrapf(a - float(t[0]), -PI, PI)) / float(t[2])
			deepest = maxf(deepest, float(t[1]) * pow(maxf(0.0, 1.0 - off), 1.5))
		var low: float = DIP_FROM + float(DIP_TORN[(k % n) % DIP_TORN.size()]) - deepest
		var col := []
		for j in rows + 1:
			col.append(lerpf(low, last, float(j) / rows))
		cols.append(col)
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		for j in rows:
			var heart: Vector3 = on.call((cols[k][j] + cols[k + 1][j + 1]) * 0.5, 0.0, -1.0)
			if j == rows - 1:
				s.trim.tri(on.call(cols[k][j], a0, 0.016), on.call(cols[k + 1][j], a1, 0.016), apex, FOE, heart)
			else:
				s.trim.quad(on.call(cols[k][j], a0, 0.016), on.call(cols[k + 1][j], a1, 0.016), on.call(cols[k + 1][j + 1], a1, 0.016), on.call(cols[k][j + 1], a0, 0.016), FOE, heart)


## The Inquisitor's: a steeple of black cloth that crooks over to one
## side like a snuffer, clear of the face.
static func _hook(s: Set, neck: Vector3, head: Vector3, pose: Dictionary) -> void:
	var bend: Vector3 = pose.get("bend", Vector3.ZERO)
	var nods: float = pose.get("droop", 1.0)
	var path := [neck + Vector3(0, -0.10, 0.02), head + Vector3(0, -0.02, -0.01), head + Vector3(0, 0.26, -0.05), head + Vector3(0.0, 0.56, -0.10) + bend * 0.3, head + Vector3(0.05, 0.86, -0.14) + bend * 0.6,
		head + Vector3(0.22, 1.05, -0.15) + bend * 0.8, head + Vector3(0.46, 1.02 - 0.10 * nods, -0.13) + bend * 0.95, head + Vector3(0.64, 0.88 - 0.26 * nods, -0.08) + bend, head + Vector3(0.68, 0.72 - 0.34 * nods, -0.04) + bend]
	# When the cross comes up the crook pulls clear of it. When he
	# crumples the tip falls across the shoulder and loses its colour.
	var fallen := nods >= 1.4
	for i in range(4, path.size()):
		var along := (i - 3) / 5.0
		path[i] += Vector3(0.35 if fallen else 0.22, -0.34 if fallen else 0.16, 0.18 if fallen else -0.03) * along
	var widths := [0.40, 0.34, 0.30, 0.27, 0.23, 0.19, 0.13, 0.082, 0.015]
	s.dark.tube(path, widths, INK, 12)
	# The cut runs up its side and over the crook.
	var ridge := []
	var outs := []
	for i in range(1, 8):
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
		var away := (Vector3.BACK.cross(along) + Vector3.BACK * 0.8).normalized()
		away = (away - along * away.dot(along)).normalized()
		ridge.append(path[i] + away * float(widths[i]))
		outs.append(away)
	# The hood's edge is of the Church's ink from the brow to the tip of the crook,
	# with one bone cut beside it.
	var brim := []
	for i in ridge.size():
		brim.append(ridge[i] + Vector3(-0.02, 0, 0.0))
	Knife.sliver(s.trim, brim, outs, 0.19 if fallen else 0.34, BONE if fallen else FOE)
	Knife.nick(s.trim, head + Vector3(-0.24, 0.14, 0.14), head + Vector3(-0.17, 0.66, 0.06) + bend * 0.3, Vector3(-0.85, 0.1, 0.5).normalized(), 0.10, BONE)
	Knife.nick(s.trim, head + Vector3(0.28, 0.10, 0.10), head + Vector3(0.23, 0.60, 0.04) + bend * 0.3, Vector3(0.9, 0.1, 0.4).normalized(), 0.07, BONE)
	# Two slits, long and unequal.
	for f: float in [-1.0, 1.0]:
		var c := head + Vector3(f * 0.15, 0.10 + 0.02 * f, 0.29)
		Knife.nick(s.trim, c + Vector3(-f * 0.11, -0.07, 0.05), c + Vector3(f * 0.13, 0.07, -0.03), Vector3(f * 0.25, 0.35, 1.0).normalized(), 0.18 + 0.02 * f, BONE)
	# His collar: a stiff bone crescent, broken at one side.
	var c := neck + Vector3(0, -0.06, 0.0)
	for k in 7:
		if k == 6:
			continue
		var a := lerpf(-0.25, PI + 0.25, k / 6.0) + PI
		var b := lerpf(-0.25, PI + 0.25, (k + 1) / 6.0) + PI
		var r1: float = [0.50, 0.64, 0.70, 0.72, 0.66, 0.54][k]
		var r2: float = [0.64, 0.70, 0.72, 0.66, 0.54, 0.46][k]
		s.trim.quad(c + Vector3(cos(a) * 0.43, 0, sin(a) * 0.43), c + Vector3(cos(b) * 0.43, 0, sin(b) * 0.43), c + Vector3(cos(b) * r2, 0.06, sin(b) * r2), c + Vector3(cos(a) * r1, 0.06, sin(a) * r1), BONE, c - Vector3(0, 1, 0))


## A sleeve hangs open from the arm, and the hand is as big as a face.
static func _sleeve(s: Set, from: Vector3, hand: Vector3, bend: Vector3, cloth: Color, cuffed := false) -> void:
	var elbow := (from + hand) * 0.5 + bend
	var along := (hand - elbow).normalized()
	var wrist := hand - along * 0.10
	var path := [from + Vector3(0, 0.06, 0) - (elbow - from).normalized() * 0.08, elbow, elbow.lerp(wrist, 0.6), wrist]
	var rings := []
	for i in 4:
		var way: Vector3 = (path[mini(i + 1, 3)] - path[maxi(i - 1, 0)]).normalized()
		var side := way.cross(Vector3.UP if absf(way.y) < 0.95 else Vector3.BACK).normalized()
		var w: float = [0.20, 0.17, 0.18, 0.21][i]
		var hang: float = [0.0, 0.05, 0.12, 0.20][i]
		rings.append([path[i] + Vector3.DOWN * hang, side, side.cross(way), w, w + hang])
	var skin := Knife.loft(s.dark, rings, cloth, 9, false)
	if cuffed:
		# The cuff is of the Church's ink, its upper edge torn, its underside gone.
		for k in 9:
			var n := (k + 1) % 9
			if k in [5, 6]:
				continue
			var tear: float = [0.16, 0.44, 0.05, 0.36, 0.10, 0.0, 0.0, 0.40, 0.22][k]
			var grow := func(p: Vector3, i: int) -> Vector3:
				return (rings[i][0] as Vector3) + (p - (rings[i][0] as Vector3)) * 1.10
			s.trim.quad(grow.call(skin[2][k], 2).lerp(grow.call(skin[3][k], 3), tear), grow.call(skin[3][k], 3), grow.call(skin[3][n], 3), grow.call(skin[2][n], 2).lerp(grow.call(skin[3][n], 3), tear * 0.5), FOE, path[2])
	var mouth := wrist + Vector3.DOWN * 0.16
	for k in 9:
		var p: Vector3 = skin[3][k]
		var q: Vector3 = skin[3][(k + 1) % 9]
		s.dark.tri(mouth - along * 0.12, p, q, INK, mouth - along)
		# A bone edge on the upper half of the cuff.
		if (p + q).y * 0.5 > mouth.y + 0.05:
			s.trim.quad(p + along * 0.012, q + along * 0.012, q.lerp(mouth, 0.16) + along * 0.03, p.lerp(mouth, 0.16) + along * 0.03, BONE, mouth - along)
	var sideways := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.BACK).normalized()
	s.pale.tube([wrist - along * 0.08, wrist + along * 0.05, hand + along * 0.05], [0.07, 0.115, 0.09], LINEN, 6)
	for k in 3:
		var root := hand + along * 0.03 + sideways * (0.075 * (k - 1))
		s.pale.tube([root, root + along * 0.12 + sideways * 0.02 * (k - 1), root + along * (0.16 + 0.03 * (k % 2)) + Vector3.DOWN * 0.10], [0.045, 0.045, 0.018], LINEN, 4)


static func _prop(s: Set, pose: Dictionary, hands: Dictionary) -> void:
	var left: Vector3 = hands[1.0]
	var right: Vector3 = hands[-1.0]
	match String(pose.get("prop", "")):
		"censer":
			var pot := right + (pose.get("swing", Vector3(0, -0.8, 0.2)) as Vector3)
			for f: float in [-1.0, 1.0]:
				s.pale.tube([right, right.lerp(pot, 0.5) + Vector3(f * 0.07, -0.02, 0), pot + Vector3(f * 0.14, 0.16, 0)], [0.026, 0.026, 0.03], BONE, 4)
			s.dark.tube([pot + Vector3(0, 0.34, 0), pot + Vector3(0, 0.20, 0), pot + Vector3(0, 0.02, 0), pot + Vector3(0, -0.17, 0), pot + Vector3(0, -0.28, 0)], [0.03, 0.20, 0.27, 0.20, 0.05], INK, 8)
			for k in 5:
				# It glows through the cuts in it.
				var a := TAU * k / 5 + 0.4
				var d := Vector3(cos(a), 0, sin(a))
				Knife.nick(s.trim, pot + d * 0.25 + Vector3(0, -0.10, 0), pot + d * 0.20 + Vector3(0, 0.22, 0), (d + Vector3.UP * 0.3).normalized(), [0.13, 0.08, 0.12, 0.10, 0.07][k], FOE)
		"candle":
			var foot := right + Vector3(0, -0.34, 0.02)
			var mid := right + Vector3(0.05, 0.20, 0.0)
			var top := right + Vector3(-0.02, 0.64, 0.04)
			s.pale.tube([foot, mid, top], [0.10, 0.085, 0.095], BONE, 7)
			for k in 3:
				var a := 0.6 + k * 2.1
				s.pale.tube([top + Vector3(cos(a) * 0.08, 0.0, sin(a) * 0.08), top + Vector3(cos(a) * 0.12, -0.16 - 0.10 * k, sin(a) * 0.12)], [0.05, 0.02], BONE, 4)
			var sway := 0.10 * float(pose.get("flick", 1.0))
			s.pale.tube([top, top + Vector3(0, 0.12, 0), top + Vector3(sway, 0.30, 0), top + Vector3(sway * 2.0, 0.54, 0)], [0.05, 0.17, 0.12, 0.005], BONE, 6)
			Knife.nick(s.trim, top + Vector3(0, 0.08, 0.14), top + Vector3(sway, 0.36, 0.09), Vector3(0, 0.3, 1).normalized(), 0.08, FOE)
		"halberd":
			_halberd(s, right, (pose.get("aim", Vector3(0.05, 1, 0.1)) as Vector3).normalized())
		"staff":
			var up: Vector3 = (pose.get("aim", Vector3(0.0, 1, 0.1)) as Vector3).normalized()
			var base := right - up * float(pose.get("grip", 1.15))
			cross_staff(s, base, base + up * 2.75, 1.22)
		"rope":
			s.pale.tube([right, left], [0.055, 0.055], LINEN, 4)
		"book":
			var at := left + Vector3(-0.06, 0.06, 0.1)
			for f: float in [-1.0, 1.0]:
				s.dark.quad(at + Vector3(0, -0.03, -0.05), at + Vector3(0, -0.08, 0.48), at + Vector3(f * 0.46, 0.05, 0.50), at + Vector3(f * 0.46, 0.07, -0.05), INK, at + Vector3(0, 1, 0))
				s.trim.quad(at + Vector3(0, 0.01, 0.02), at + Vector3(0, -0.03, 0.42), at + Vector3(f * 0.36, 0.10, 0.43), at + Vector3(f * 0.36, 0.12, 0.02), BONE, at - Vector3(0, 1, 0))
				for k in 3:
					var z := 0.10 + 0.11 * k
					Knife.nick(s.trim, at + Vector3(f * 0.07, 0.05, z), at + Vector3(f * (0.32 - 0.07 * k), 0.12, z), Vector3.UP, 0.045, INK)


static func _halberd(s: Set, grip: Vector3, up: Vector3) -> void:
	var tip := grip + up * 1.30
	s.dark.tube([grip - up * 0.95, grip, tip + up * 0.30], [0.06, 0.055, 0.05], DARK, 5)
	var flat := up.cross(Vector3.BACK).normalized() if absf(up.z) < 0.8 else Vector3.RIGHT
	var out := up.cross(flat)
	s.pale.tube([tip + up * 0.22, tip + up * 0.36, tip + up * 0.80], [0.05, 0.10, 0.005], BONE, 4)
	# A cleaver of a blade: black, its edge in the enemy's ink.
	var heel := [tip - up * 0.34 + flat * 0.04, tip - up * 0.46 + flat * 0.40, tip - up * 0.10 + flat * 0.62, tip + up * 0.30 + flat * 0.50, tip + up * 0.14 + flat * 0.04]
	var inner := [tip - up * 0.34 + flat * 0.16, tip - up * 0.08 + flat * 0.22, tip + up * 0.17 + flat * 0.20]
	for f: float in [-1.0, 1.0]:
		var d := out * 0.035 * f
		for k in range(1, 4):
			s.dark.tri(heel[0] + d, heel[k] + d, heel[k + 1] + d, INK, tip - out * f)
		for k in 2:
			s.trim.quad(heel[k + 1] + d * 1.6, heel[k + 2] + d * 1.6, inner[k + 1] + d * 1.6, inner[k] + d * 1.6, FOE, tip - out * f)
		s.dark.tri(tip + up * 0.04, tip - flat * 0.42 - up * 0.16, tip - up * 0.20, INK, tip - out * f)
	for k in 4:
		s.dark.quad(heel[k] - out * 0.035, heel[k] + out * 0.035, heel[k + 1] + out * 0.035, heel[k + 1] - out * 0.035, INK, tip + flat * 0.2)


## His cross: rough timber, the arms of unequal length, one hanging; bone on the
## face that meets the light, the enemy's ink along the edge it strikes with.
static func cross_staff(s: Set, low: Vector3, high: Vector3, size := 1.0) -> void:
	var up := (high - low).normalized()
	# Keep the cross perpendicular to the shaft when the pose dips it.
	var side := up.cross(Vector3.BACK if absf(up.z) < 0.96 else Vector3.UP).normalized()
	var turn := Basis(side, up, side.cross(up))
	s.dark.tube([low, low.lerp(high, 0.5) + turn.x * 0.04, high - up * 0.7 * size], [0.075 * size, 0.07 * size, 0.085 * size], INK, 7)
	Knife.nick(s.trim, low + up * 0.5 + turn.z * 0.07, low.lerp(high, 0.62) + turn.z * 0.08, turn.z, 0.06 * size, BONE)
	var hub := high - up * 0.18 * size
	# Each limb: root, end, half widths. The ends are splintered.
	for limb: Array in [[Vector3(0, -0.66, 0), Vector3(0.02, 0.56, 0), 0.17, 0.19], [Vector3(-0.06, 0.03, 0.03), Vector3(0.80, 0.12, 0.05), 0.16, 0.20], [Vector3(0.06, 0.04, 0.03), Vector3(-0.66, -0.10, 0.05), 0.16, 0.18]]:
		var a: Vector3 = hub + turn * (limb[0] * size)
		var b: Vector3 = hub + turn * (limb[1] * size)
		var along := (b - a).normalized()
		var across := along.cross(turn.z).normalized()
		var deep := turn.z * 0.07 * size
		var w0: float = limb[2] * size
		var w1: float = limb[3] * size
		for f: float in [-1.0, 1.0]:
			var d := deep * f
			s.dark.quad(a - across * w0 + d, a + across * w0 + d, b + across * w1 + d, b - across * w1 + d, INK, (a + b) * 0.5 - d)
			for k in 3:
				var c := lerpf(-1.0, 1.0, (k + 0.5) / 3.0) * w1
				s.dark.tri(b + across * (c - w1 * 0.33) + d, b + across * (c + w1 * 0.33) + d, b + across * (c + 0.02) + along * [0.10, 0.22, 0.06][k] * size + d, INK, a - d * 4.0)
			s.dark.quad(a + across * w0 * f - deep, a + across * w0 * f + deep, b + across * w1 * f + deep, b + across * w1 * f - deep, INK, (a + b) * 0.5)
			# The whole face is of the Church's ink, left black along one edge; bone in
			# the grain.
			s.trim.quad(a - across * w0 * 0.62 + d * 1.12, a + across * w0 * 0.92 + d * 1.12, b + across * w1 * 0.92 + d * 1.12, b - across * w1 * 0.74 + d * 1.12, FOE, a - d * 4.0)
			for k in 2:
				var c := lerpf(-0.6, 0.6, float(k)) * w1
				s.trim.tri(b + across * (c - w1 * 0.26) + d * 1.12, b + across * (c + w1 * 0.26) + d * 1.12, b + across * c + along * [0.07, 0.04][k] * size + d * 1.12, FOE, a - d * 4.0)
			Knife.nick(s.trim, a.lerp(b, 0.30) + d * 1.35 + across * w0 * 0.10, a.lerp(b, 0.98) + d * 1.35 + across * w1 * 0.24, turn.z * f, 0.07 * size, BONE)
			Knife.nick(s.trim, a.lerp(b, 0.96) + d * 1.35 - across * w1 * 0.40, a.lerp(b, 0.50) + d * 1.35 - across * w1 * 0.30, turn.z * f, 0.06 * size, INK)
	# Rope round the middle.
	for k in 3:
		s.trim.tube([hub - turn * Vector3(0.17, 0.10 - 0.09 * k, -0.10) * size, hub + turn * Vector3(0.16 - 0.04 * k, 0.12 - 0.11 * k, 0.12) * size], [0.035 * size, 0.035 * size], INK, 4)


# ------------------------------------------------------------------ who there is
const WALK := [{"step": 0.9, "lean": 0.16, "bob": 0.0}, {"step": 0.2, "lean": 0.10, "bob": 0.08}, {"step": -0.9, "lean": 0.16, "bob": 0.0}, {"step": -0.2, "lean": 0.10, "bob": 0.08}]
## The Inquisitor: a bent black steeple with a train, and his cross.
const HIM := {"hood": "hook", "stole": true, "wide": 1.06, "train": 0.55, "cape": 1.06, "lean": 0.16,
	"folds": [[0.04, 1.0, 1.02, 1.28, 0.15], [0.10, 2.35, 0.66, 2.1, 0.09], [0.06, 0.1, 0.80, 0.35, 0.11], [0.03, 3.5, 0.9, 3.25, 0.13], [0.03, 4.3, 1.06, 4.6, 0.16], [0.04, 5.0, 0.62, 4.98, 0.10], [0.06, 5.7, 0.9, 5.4, 0.10]]}


static func _with(base: Dictionary, more: Dictionary) -> Dictionary:
	var out := base.duplicate()
	out.merge(more, true)
	return out


## key -> what to cut. Each is one pose.
static func list() -> Dictionary:
	var all := {}
	for k in 4:
		var w: Dictionary = WALK[k]
		var bob: float = w.bob
		# Bearers: one shoulder under the pole, the head pushed aside by it, both hands up.
		all["bear%d" % k] = _with(w, {"hood": "bald", "lean": 0.34, "left": Vector3(0.04, 0.36, 0.20), "right": Vector3(0.34, 0.22, 0.36), "bob": bob * 0.6 - 0.06, "side": -0.10, "nod": 0.1, "wide": 1.06})
		all["heave%d" % k] = _with(w, {"hood": "bald", "lean": 0.62, "left": Vector3(0.0, 0.34, 0.2), "right": Vector3(0.3, 0.16, 0.42), "bob": -0.16 + bob, "side": 0.06 if k < 2 else -0.20, "nod": 0.6, "wide": 1.08, "turn": 0.2 if k < 2 else -0.2})
		var swing: Vector3 = [Vector3(-0.72, -0.50, 0.25), Vector3(0.0, -0.86, 0.34), Vector3(0.72, -0.50, 0.34), Vector3(0.0, -0.86, 0.25)][k]
		all["censer%d" % k] = _with(w, {"hood": "cowl", "prop": "censer", "right": Vector3(-0.26, 0.14, 0.42), "swing": swing, "left": Vector3(-0.16, -0.3, 0.32), "side": [0.08, 0.0, -0.08, 0.0][k]})
		all["candle%d" % k] = _with(w, {"hood": "cowl", "prop": "candle", "right": Vector3(0.20, -0.10, 0.46), "left": Vector3(-0.22, -0.20, 0.46), "flick": 1.0 if k % 2 else -1.0, "lean": 0.22, "nod": 0.3})
		all["pike%d" % k] = _with(w, {"hood": "cone", "prop": "halberd", "right": Vector3(-0.10, -0.18, 0.38), "left": Vector3(-0.30, -0.02, 0.44), "aim": Vector3(-0.22, 1, 0.10)})
		all["pull%d" % k] = _with(w, {"hood": "cone", "cape_ink": INK, "strap": 0.0, "dipped": true, "lean": 0.86, "bob": -0.14 + bob, "left": Vector3(-0.08, -0.42, 0.18), "right": Vector3(0.08, -0.42, 0.18), "prop": "rope", "bend": Vector3(0.08 if k < 2 else -0.08, -0.12, 0.42)})
		# The censer thrown round the head: what the escort fights with.
		var a := TAU * k / 4
		all["whirl%d" % k] = {"hood": "cowl", "prop": "censer", "right": Vector3(0.1, 0.48, 0.1), "swing": Vector3(cos(a) * 1.35, 0.14, sin(a) * 1.35), "left": Vector3(0.38, 0.06, 0.2), "lean": -0.06 - 0.2 * sin(a), "side": cos(a) * -0.26, "step": 0.5 * cos(a)}
	all["pike_up"] = {"hood": "cone", "prop": "halberd", "right": Vector3(-0.1, 0.45, -0.15), "left": Vector3(-0.3, 0.3, 0.2), "aim": Vector3(-0.4, 1, -0.9), "lean": -0.28, "step": 0.8, "bend": Vector3(0, 0, -0.45)}
	all["pike_cut"] = {"hood": "cone", "prop": "halberd", "right": Vector3(0.05, -0.1, 0.6), "left": Vector3(-0.15, -0.3, 0.6), "aim": Vector3(0.25, 0.05, 1.0), "lean": 0.62, "step": 1.0, "bend": Vector3(0.1, -0.1, 0.4)}
	all["kneel"] = {"hood": "bald", "kneel": 1.0, "lean": 0.50, "left": Vector3(-0.22, 0.05, 0.50), "right": Vector3(0.22, 0.05, 0.50), "nod": -0.1}
	# Spent: down on the knees, hands in the dirt, the head hanging.
	all["tired_bald"] = {"hood": "bald", "kneel": 1.0, "lean": 0.92, "left": Vector3(0.18, -0.66, 0.36), "right": Vector3(-0.12, -0.62, 0.44), "nod": -0.35, "side": 0.12}
	all["tired_cowl"] = {"hood": "cowl", "kneel": 1.0, "lean": 0.80, "left": Vector3(0.14, -0.62, 0.40), "right": Vector3(-0.2, -0.60, 0.40), "nod": -0.2, "side": -0.12}
	all["tired_cone"] = {"hood": "cone", "kneel": 1.0, "lean": 0.86, "left": Vector3(0.16, -0.64, 0.40), "right": Vector3(-0.16, -0.60, 0.36), "bend": Vector3(0.16, -0.40, 0.60), "side": 0.1}
	for hood: String in ["bald", "cowl", "cone"]:
		all["fall_" + hood] = {"hood": hood, "lean": -0.62, "left": Vector3(0.55, 0.40, 0.1), "right": Vector3(-0.5, 0.52, 0.0), "step": 0.9, "bend": Vector3(0.3, -0.1, -0.5), "nod": 0.9}
	# The ringer: reaches up, hauls, hangs with his whole weight.
	all["ring0"] = {"hood": "cone", "left": Vector3(-0.16, 0.66, 0.16), "right": Vector3(0.16, 0.74, 0.16), "prop": "rope", "lean": -0.16, "bob": 0.16}
	all["ring1"] = {"hood": "cone", "left": Vector3(-0.18, 0.10, 0.36), "right": Vector3(0.18, 0.22, 0.36), "prop": "rope", "lean": 0.30, "bob": -0.05}
	all["ring2"] = {"hood": "cone", "kneel": 0.8, "left": Vector3(-0.18, -0.15, 0.36), "right": Vector3(0.18, 0.0, 0.36), "prop": "rope", "lean": 0.74, "bend": Vector3(0, -0.2, 0.4)}
	all["ring3"] = {"hood": "cone", "kneel": 0.4, "left": Vector3(-0.18, 0.45, 0.22), "right": Vector3(0.18, 0.55, 0.22), "prop": "rope", "lean": -0.36, "side": 0.2, "bend": Vector3(0.2, -0.1, -0.35)}
	_inquisitor(all)
	var sets := {}
	for key: String in all:
		sets[key] = person(all[key])
	return sets


static func _inquisitor(all: Dictionary) -> void:
	for k in 4:
		all["inq_walk%d" % k] = _with(_with(HIM, WALK[k]), {"prop": "staff", "right": Vector3(-0.26, 0.04, 0.42), "aim": Vector3(-0.10, 1, 0.02 if k % 2 else 0.26), "left": Vector3(-0.10, -0.36, 0.34), "lean": 0.30 if k % 2 == 0 else 0.22, "bend": Vector3(0.0, 0.0, 0.10 if k % 2 == 0 else -0.04)})
	all["inq_stand"] = _with(HIM, {"prop": "staff", "right": Vector3(-0.30, 0.06, 0.40), "left": Vector3(0.10, -0.36, 0.28)})
	all["inq_raise0"] = _with(HIM, {"prop": "staff", "right": Vector3(-0.30, 0.46, 0.06), "aim": Vector3(-0.30, 1, -0.2), "left": Vector3(0.48, 0.18, 0.18), "lean": -0.14, "grip": 1.0, "bend": Vector3(0, 0, -0.2)})
	all["inq_raise1"] = _with(HIM, {"prop": "staff", "right": Vector3(-0.29, 0.65, -0.03), "aim": Vector3(-0.36, 1, -0.21), "left": Vector3(0.62, 0.46, 0.0), "lean": -0.36, "grip": 0.8, "bob": 0.10, "bend": Vector3(0, 0.05, -0.45), "droop": 0.3})
	all["inq_strike"] = _with(HIM, {"prop": "staff", "right": Vector3(0.05, -0.10, 0.60), "aim": Vector3(0.1, 0.55, 1.0), "left": Vector3(-0.28, 0.0, 0.56), "lean": 0.66, "step": 0.9, "grip": 0.9, "bend": Vector3(0, -0.12, 0.3)})
	all["inq_cast0"] = _with(HIM, {"prop": "staff", "right": Vector3(-0.42, -0.05, 0.1), "aim": Vector3(-0.45, 1, -0.2), "left": Vector3(0.40, 0.52, -0.45), "lean": -0.32, "side": 0.18, "step": -0.6, "bend": Vector3(0.1, 0, -0.3)})
	all["inq_cast1"] = _with(HIM, {"prop": "staff", "right": Vector3(-0.46, -0.1, -0.16), "aim": Vector3(-0.5, 1, -0.5), "left": Vector3(-0.05, 0.16, 0.86), "lean": 0.58, "step": 0.9, "bend": Vector3(-0.1, -0.1, 0.25)})
	all["inq_pull0"] = _with(HIM, {"right": Vector3(0.12, -0.10, 0.66), "left": Vector3(-0.14, 0.02, 0.50), "lean": -0.14, "step": 0.8})
	all["inq_pull1"] = _with(HIM, {"right": Vector3(0.10, -0.14, 0.34), "left": Vector3(-0.14, -0.02, 0.62), "lean": -0.58, "step": 0.9, "bob": -0.12, "bend": Vector3(0, -0.1, -0.35)})
	all["inq_stagger0"] = _with(HIM, {"right": Vector3(-0.60, 0.40, -0.2), "left": Vector3(0.58, 0.50, 0.0), "lean": -0.58, "side": 0.24, "step": -0.9, "bend": Vector3(0.35, -0.1, -0.5), "droop": 0.2})
	all["inq_stagger1"] = _with(HIM, {"right": Vector3(-0.34, -0.50, 0.50), "left": Vector3(0.30, -0.54, 0.46), "kneel": 1.0, "lean": 0.72, "bend": Vector3(-0.12, -0.30, 0.18), "droop": 1.5})
	all["inq_stagger2"] = _with(HIM, {"right": Vector3(-0.28, -0.50, 0.52), "left": Vector3(0.05, 0.10, 0.56), "kneel": 1.0, "lean": 0.60, "side": -0.12, "bend": Vector3(0.16, -0.24, 0.12), "droop": 1.4})
	all["inq_pray0"] = _with(HIM, {"prop": "book", "right": Vector3(0.0, 0.50, 0.22), "left": Vector3(-0.20, -0.10, 0.46), "lean": 0.10})
	all["inq_pray1"] = _with(HIM, {"prop": "book", "right": Vector3(-0.20, 0.66, 0.06), "left": Vector3(-0.20, -0.08, 0.46), "lean": -0.10, "bend": Vector3(0, 0, -0.15)})
	for k in 2:
		# Warded: he has drawn himself up behind the planted cross, sleeves closed over it.
		all["inq_ward%d" % k] = _with(HIM, {"prop": "staff", "right": Vector3(0.30, 0.16 + 0.06 * k, 0.46), "left": Vector3(-0.30, 0.02 + 0.06 * k, 0.50), "aim": Vector3(0.0, 1, 0.04), "grip": 1.45, "lean": 0.22 - 0.12 * k, "wide": 1.16, "bob": 0.05 * k, "bend": Vector3(0, 0.06 * k, -0.06 * k), "droop": 0.8})
		# Spent: he hangs off it.
		all["inq_exhausted%d" % k] = _with(HIM, {"prop": "staff", "right": Vector3(-0.44, -0.09, 0.43), "left": Vector3(0.24, -0.58, 0.46), "aim": Vector3(-0.86, 0.16 + 0.06 * k, 0.54), "grip": 1.18, "kneel": 0.9, "lean": 0.66 + 0.08 * k, "side": -0.20 - 0.05 * k, "bend": Vector3(-0.20, -0.34 - 0.04 * k, 0.10), "droop": 1.7})
