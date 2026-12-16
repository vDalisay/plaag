extends RefCounted
## The Archangel's pieces, flat to the page: X to the right, Y up the page, Z out of
## it. Black: wings of a few broad dagged blades on black arms, three cuts in all, a black
## robe with one strip of bone down it, a black wheel behind its head with the Church's
## ink round the inside. Bone: a calm fair mask, the claws, the sword's leaf. What is
## wrong with it is in the count: eyes where there should be none, limbs too long,
## claws, and a mouth under the mask.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Knife := People.Knife
const Cut := People.Set
const INK := People.INK
const BONE := People.BONE
const FOE := People.FOE
const LINEN := People.LINEN
const DARK := People.DARK
const Eaten := preload("res://scripts/modes/endless/church/eaten.gd")


## A flat piece with some body: `left` and `right` run along it from root to tip.
static func _blade(b: RefCounted, left: Array, right: Array, deep: float, ink: Color, z := 0.0) -> void:
	for i in left.size() - 1:
		var a: Vector2 = left[i]
		var c: Vector2 = left[i + 1]
		var d: Vector2 = right[i]
		var e: Vector2 = right[i + 1]
		var m := (a + d) * 0.5
		var n := (c + e) * 0.5
		for f: float in [-1.0, 1.0]:
			var up := Vector3(m.x, m.y, z + deep * f)
			var on := Vector3(n.x, n.y, z + deep * f * (0.0 if i == left.size() - 2 else 1.0))
			var heart := Vector3(m.x, m.y, z - 9.0 * f)
			b.quad(Vector3(a.x, a.y, z), Vector3(c.x, c.y, z), on, up, ink, heart)
			b.quad(up, on, Vector3(e.x, e.y, z), Vector3(d.x, d.y, z), ink, heart)
	for side: Array in [[left[0], right[0]]]:
		b.tri(Vector3(side[0].x, side[0].y, z), Vector3(side[1].x, side[1].y, z), Vector3((side[0].x + side[1].x) * 0.5, (side[0].y + side[1].y) * 0.5, z + deep), ink, Vector3(0, 99, 0))


## A polygon with some body, round `middle`.
static func _plate(b: RefCounted, points: Array, middle: Vector2, deep: float, ink: Color, z := 0.0) -> void:
	for k in points.size():
		var p: Vector2 = points[k]
		var q: Vector2 = points[(k + 1) % points.size()]
		for f: float in [-1.0, 1.0]:
			b.tri(Vector3(middle.x, middle.y, z + deep * f), Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), ink, Vector3(middle.x, middle.y, z - 9.0 * f))


## A cut on the flat, at `z` over it.
static func _cut(s: Cut, from: Vector2, to: Vector2, width: float, z: float, ink := BONE, bend := Vector2.ZERO) -> void:
	Knife.nick(s.trim, Vector3(from.x, from.y, z), Vector3(to.x, to.y, z), Vector3.BACK, width, ink, Vector3(bend.x, bend.y, 0))


# ------------------------------------------------------------------ the wings
## One feather, unit long up the page. 0 a great scythe, its trailing half black; 1 one
## that falls: bone, an ink edge; 2 a covert, broad and round; 3 a great one cut down
## its shaft; 4 a flight feather, barbs torn out of it; 5 a black scythe; 6 a great
## black blade of a wing, dagged, no cut in it; 7 the black mass over a wing's roots;
## 8 one shed from the black wings: black, dagged, one bone cut down its shaft; 9 the
## great blade (6) that carries one of the wings' three cuts, down its shaft.
## `way` -1 is the mirror of it.
static func feather(kind: int, way := 1.0) -> Cut:
	var s := Cut.new()
	s.throws = false
	var n := 9
	var half: float = [0.135, 0.15, 0.23, 0.145, 0.16, 0.135, 0.13, 0.22, 0.17, 0.13][kind]
	var bend: float = [0.22, 0.06, 0.06, 0.20, 0.12, 0.22, 0.16, 0.04, 0.14, 0.16][kind]
	var tear: Array = [[0.0, 0.0, 0.0, 0.10, 0.45, 0.0, 0.05, 0.42, 0.0, 0.0], [0.0, 0.0, 0.0, 0.10, 0.45, 0.0, 0.05, 0.42, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.18, 0.0, 0.0, 0.0],
		[0.0, 0.0, 0.12, 0.0, 0.0, 0.40, 0.0, 0.10, 0.45, 0.0], [0.0, 0.0, 0.0, 0.38, 0.0, 0.0, 0.44, 0.0, 0.2, 0.0], [0.0, 0.0, 0.0, 0.10, 0.45, 0.0, 0.05, 0.42, 0.0, 0.0],
		[0.0, 0.0, 0.16, 0.0, 0.52, 0.0, 0.12, 0.58, 0.0, 0.0], [0.0, 0.0, 0.30, 0.0, 0.42, 0.0, 0.0, 0.0, 0.36, 0.0],
		[0.0, 0.0, 0.0, 0.22, 0.0, 0.55, 0.0, 0.18, 0.62, 0.0], [0.0, 0.0, 0.16, 0.0, 0.52, 0.0, 0.12, 0.58, 0.0, 0.0]][kind]
	var left := []
	var right := []
	var shaft := []
	for i in n + 1:
		var t := i / float(n)
		var x := bend * t * t
		var w := half * (0.45 + 0.75 * sin(PI * minf(1.0, 0.12 + t * 0.70))) * pow(maxf(0.0, 1.0 - t * t * t * t), 0.8 if kind != 2 else 0.62)
		if i == n:
			w = 0.0
		left.append(Vector2((x - w) * way, t))
		right.append(Vector2((x + w * (1.0 - float(tear[i]))) * way, t - float(tear[i]) * 0.05))
		shaft.append(Vector2(x * way, t))
	# Lit by its own light (beta 4): the great blades and the coverts over their roots are
	# lit nearly whole inside a black edge, parted by black folds (BLADE_RIBBON, MASS_RIBBON).
	var pale := kind < 5
	_blade(s.pale if pale else s.dark, left, right, 0.05, BONE if pale else INK)
	var z := 0.066
	if kind == 6 or kind == 9:
		_lit_ribbon(s, left, right, shaft, way, z, BLADE_RIBBON, BLADE_RAYS, BLADE_FOLDS, true)
	elif kind == 5:
		_lit_blade(s, left, right, shaft, way, z - 0.006, SHADE_LIGHT)
	elif kind == 7:
		_lit_ribbon(s, left, right, shaft, way, z - 0.006, MASS_RIBBON, MASS_RAYS, MASS_FOLDS, false)
	match kind:
		0:
			# The knife has left the trailing half black but for its very edge.
			for i in range(1, n):
				s.trim.quad(_at(shaft[i].lerp(left[i], 0.04 + 0.16 * (i % 2)), z), _at(shaft[i + 1].lerp(left[i + 1], 0.04 + 0.16 * ((i + 1) % 2)), z), _at(right[i + 1], z), _at(right[i], z), INK, Vector3(0, 0.5, -9))
			_cut(s, shaft[5].lerp(right[5], 0.55), shaft[2].lerp(right[2], 0.7), 0.05, z + 0.01)
		1:
			for i in range(0, n):
				s.trim.quad(_at(right[i].lerp(shaft[i], 0.45), z), _at(right[i + 1].lerp(shaft[i + 1], 0.30), z), _at(right[i + 1], z), _at(right[i], z), INK, Vector3(0, 0.5, -9))
			_cut(s, shaft[8], shaft[0], 0.05, z, INK)
		2:
			# The root lies in the dark of the row over it; one long cut, one bitten barb.
			_cut(s, shaft[0], shaft[7], 0.085, z, INK)
			_cut(s, right[6], shaft[4].lerp(right[4], 0.2), 0.10, z, INK)
		3:
			_cut(s, shaft[0], shaft[8], 0.07, z, INK)
			for c: Array in [[7, 6, 0.10], [5, 3, 0.13], [3, 2, 0.08]]:
				_cut(s, right[c[0]].lerp(shaft[c[0]], 0.02), shaft[c[1]].lerp(right[c[1]], 0.12), c[2], z, INK)
			_cut(s, left[8], left[5].lerp(shaft[5], 0.4), 0.07, z, INK)
		4:
			_cut(s, shaft[0], shaft[8], 0.075, z, INK)
			for c: Array in [[8, 6, 0.07], [6, 4, 0.11], [3, 2, 0.12]]:
				_cut(s, right[c[0]], shaft[c[1]].lerp(right[c[1]], 0.10), c[2], z, INK)
		5:
			_cut(s, shaft[8].lerp(left[8], 0.4), shaft[2].lerp(left[2], 0.6), 0.10, z)
		8:
			# The light along its shaft, fat near the root, gone before the tip; one
			# short one on the leading edge's turn.
			_cut(s, shaft[1].lerp(left[1], 0.25), shaft[8].lerp(left[8], 0.1), 0.15, z, BONE, Vector2(-0.03 * way, 0.0))
			_cut(s, left[3].lerp(shaft[3], 0.2), left[5].lerp(shaft[5], 0.3), 0.08, z)
		9:
			# The wings' third cut: one long black stroke down the light along the leading
			# side of the shaft, fat near the root, gone before the tip.
			_cut(s, shaft[1].lerp(left[1], 0.3), shaft[8].lerp(left[8], 0.2), 0.05, z + 0.012, INK, Vector2(-0.025 * way, 0.0))
	return s


static func _at(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)


## The light on a shade feather (beta 4: lit by its own light), as [across it, -1 its left
## edge .. 1 its right; which row]: one plane of bone from the root, torn at its far end
## into rays that die in its black, inside a black edge.
const SHADE_LIGHT := [[-0.42, 0], [-0.76, 1], [-0.80, 3], [-0.72, 5], [-0.56, 6], [-0.34, 8], [-0.14, 6], [0.08, 7], [0.32, 6], [0.58, 5], [0.74, 3], [0.74, 1], [0.42, 0]]


## The light on a great blade and on the mass over the roots (beta 4, second pass: the
## light where the blade is seen). One ribbon of bone up the blade, as [how far up it, in
## its rows; across it at its leading edge, -1 the edge; across at its trailing edge],
## inside a black edge all round, bitten in at the deep notch of its trailing edge; past
## the turn it tears into three rays of unequal length and dies into the black tip. Two
## folds run in black from the notches toward the shaft, so that a blade reads as a few
## great planes and not as one flat leaf. Rays and folds: [from row, across, to row,
## across, how broad].
const BLADE_RIBBON := [[0.7, -0.56, 0.56], [1.3, -0.84, 0.80], [2.2, -0.86, 0.84], [3.2, -0.86, 0.84], [4.0, -0.82, 0.66], [4.8, -0.80, 0.78], [5.8, -0.74, 0.72], [6.6, -0.66, 0.60], [7.0, -0.60, 0.48], [7.5, -0.52, 0.42]]
const BLADE_RAYS := [[7.3, -0.40, 8.75, -0.24, 0.085], [7.3, -0.08, 8.45, 0.0, 0.065], [7.2, 0.22, 8.05, 0.28, 0.05]]
const BLADE_FOLDS := [[4.0, 0.92, 2.5, 0.10, 0.05], [7.0, 0.95, 5.6, 0.20, 0.045]]
## The coverts: lit almost to their dagged lower edge; a narrow shadow of the arm left
## along their root; three folds up from the notches part them into four great groups.
const MASS_RIBBON := [[0.6, -0.30, 0.46], [1.2, -0.60, 0.76], [2.0, -0.68, 0.70], [3.0, -0.70, 0.84], [4.0, -0.72, 0.66], [5.0, -0.72, 0.84], [6.0, -0.70, 0.82], [7.0, -0.64, 0.74], [7.6, -0.54, 0.56]]
const MASS_RAYS := [[7.4, -0.30, 8.6, -0.18, 0.10], [7.4, 0.10, 8.5, 0.12, 0.08], [7.3, 0.42, 8.3, 0.36, 0.07]]
const MASS_FOLDS := [[8.0, 0.9, 5.6, 0.30, 0.07], [4.0, 0.92, 2.2, 0.36, 0.06], [6.0, 0.96, 4.6, 0.25, 0.045]]


## A place on a feather `row` rows up it (between rows), `across` from its shaft toward an
## edge (-1 the leading, 1 the trailing).
static func _on(left: Array, right: Array, shaft: Array, row: float, across: float) -> Vector2:
	var i := mini(floori(row), shaft.size() - 2)
	var f := row - i
	var middle: Vector2 = (shaft[i] as Vector2).lerp(shaft[i + 1], f)
	var side: Array = left if across < 0.0 else right
	return middle.lerp((side[i] as Vector2).lerp(side[i + 1], f), absf(across))


static func _lit_ribbon(s: Cut, left: Array, right: Array, shaft: Array, way: float, z: float, ribbon: Array, rays: Array, folds: Array, shadow: bool) -> void:
	for j in ribbon.size() - 1:
		var a: Array = ribbon[j]
		var b: Array = ribbon[j + 1]
		var p0 := _on(left, right, shaft, a[0], a[1])
		var p1 := _on(left, right, shaft, b[0], b[1])
		var p2 := _on(left, right, shaft, b[0], b[2])
		var p3 := _on(left, right, shaft, a[0], a[2])
		s.trim.quad(_at(p0, z), _at(p1, z), _at(p2, z), _at(p3, z), BONE, Vector3(p0.x, p0.y, z - 9.0))
	for r: Array in rays:
		_cut(s, _on(left, right, shaft, r[0], r[1]), _on(left, right, shaft, r[2], r[3]), r[4], z)
	for r: Array in folds:
		_cut(s, _on(left, right, shaft, r[0], r[1]), _on(left, right, shaft, r[2], r[3]), r[4], z + 0.01, INK)
	if shadow:
		# The shaft's shadow, one black stroke up the middle of the light.
		_cut(s, shaft[1], shaft[4].lerp(left[4], 0.05), 0.04, z + 0.01, INK, Vector2(0.02 * way, 0.0))


static func _lit_blade(s: Cut, left: Array, right: Array, shaft: Array, way: float, z: float, light: Array) -> void:
	var lit := []
	for p: Array in light:
		var u: float = p[0]
		var i: int = p[1]
		var edge: Vector2 = left[i] if u < 0.0 else right[i]
		lit.append(shaft[i].lerp(edge, absf(u)))
	var middle: Vector2 = shaft[2].lerp(shaft[3], 0.5)
	_plate(s.trim, lit, middle, 0.0, BONE, z)
	# The shaft's shadow, one black stroke up the middle of the light.
	_cut(s, shaft[1], shaft[4].lerp(left[4], 0.05), 0.045, z + 0.01, INK, Vector2(0.02 * way, 0.0))


## A bone of the arm, unit long along X: thick at the joint, its upper edge lit
## (`way` -1: its lower one, for the left); unlit, black (`lit` false), on the bones
## that do not carry one of the wings' three cuts.
static func pinion(way := 1.0, lit := true) -> Cut:
	var s := Cut.new()
	s.throws = false
	var top := [Vector2(-0.10, 0.30), Vector2(0.05, 0.80), Vector2(0.26, 0.92), Vector2(0.50, 0.62), Vector2(0.78, 0.52), Vector2(1.0, 0.72), Vector2(1.10, 0.30)]
	var low := [Vector2(-0.10, -0.30), Vector2(0.06, -0.72), Vector2(0.28, -1.0), Vector2(0.50, -0.80), Vector2(0.76, -0.94), Vector2(1.0, -0.66), Vector2(1.10, -0.28)]
	for k in top.size():
		top[k].y *= way
		low[k].y *= way
	_blade(s.dark, top, low, 0.06, INK)
	if not lit:
		return s
	# Wide enough to hold at 1080p in the widest view (a bone is ~27-44 px thick there),
	# and inside the black, so the page's edge does not pare it to a hair.
	_cut(s, Vector2(0.04, 0.44 * way), Vector2(0.90, 0.10 * way), 1.0, 0.075, BONE, Vector2(0, -0.04 * way))
	return s


## An eye among the feathers: shut, open, wide. What it looks with lies on it.
static func eye(open: int) -> Cut:
	var s := Cut.new()
	s.throws = false
	var tall: float = [0.10, 0.46, 0.62][open]
	if open == 0:
		# A heavy lid, and its lashes.
		_cut(s, Vector2(-1.0, 0.10), Vector2(1.0, 0.04), 0.26, 0.09, INK, Vector2(0, -0.34))
		for k in 4:
			var x: float = [-0.62, -0.2, 0.28, 0.66][k]
			_cut(s, Vector2(x, -0.16), Vector2(x * 1.35, -0.52 - 0.07 * (k % 2)), 0.10, 0.09, INK)
		return s
	var outer := []
	for k in 18:
		var a := TAU * k / 18
		# Lashes: long below and at the corners.
		var r: float = 1.0 + (0.22 if k % 2 else 0.0) * (0.5 + 0.5 * absf(sin(k * 1.7)))
		outer.append(Vector2(cos(a) * 1.10 * r, sin(a) * (tall + 0.15) * r))
	_plate(s.dark, outer, Vector2.ZERO, 0.06, INK)
	var top := []
	var low := []
	for k in 9:
		var t := k / 8.0
		var x := lerpf(-1.0, 1.0, t)
		top.append(Vector2(x, sin(PI * t) * tall * (1.0 + 0.10 * cos(t * 5.0)) - 0.03))
		low.append(Vector2(x, -sin(PI * t) * tall * 0.85 - 0.03))
	_blade(s.trim, top, low, 0.09, BONE)
	return s


## The Church's ink round a slit, unit wide: it lies on an open eye, where it looks.
static func iris() -> Cut:
	var s := Cut.new()
	s.throws = false
	for ring: Array in [[1.16, 1.16, INK, 0.0], [1.0, 1.0, BONE, 0.02], [0.30, 0.74, INK, 0.04]]:
		var dots := []
		for k in 12:
			var a := TAU * k / 12
			dots.append(Vector2(cos(a) * float(ring[0]), sin(a) * float(ring[1])) * (1.0 + 0.04 * (k % 2)))
		_plate(s.trim, dots, Vector2.ZERO, 0.01, ring[2], ring[3])
	_cut(s, Vector2(-0.62, 0.30), Vector2(-0.22, 0.68), 0.30, 0.06)
	return s


# ------------------------------------------------------------------ the halo
const RAYS := [1.34, 1.16, 1.26, 1.14, 1.46, 1.18, 1.30, 1.12, 0.0, 1.22, 1.42, 1.15, 1.28, 1.17, 1.52, 0.0, 1.16, 1.34, 1.14, 1.24]


## A wheel: a broad black rim, a few bone nicks in it, the Church's ink round the inside
## of it, and black flames off it, two of them gone. The eyes on it are their own.
static func halo(side := 0.0) -> Cut:
	var s := Cut.new()
	s.throws = false
	var n := RAYS.size()
	for k in n:
		var a := TAU * k / n + 0.05 * sin(k * 2.7)
		var d := Vector2.from_angle(a)
		if side != 0.0 and d.x * side < -0.05:
			continue
		var e := Vector2(-d.y, d.x)
		for step in 2:
			# A stone of the rim, in two halves so that it is round.
			var a0 := TAU * (k - 0.5 + 0.5 * step) / n
			var a1 := a0 + TAU * 0.5 / n
			var d0 := Vector2.from_angle(a0)
			var d1 := Vector2.from_angle(a1)
			s.dark.quad(_at(d0 * 0.74, 0.05), _at(d0 * 1.0, 0.05), _at(d1 * 1.0, 0.05), _at(d1 * 0.74, 0.05), INK, Vector3(0, 0, -9))
			s.trim.quad(_at(d0 * (0.64 + 0.02 * (k % 2)), 0.06), _at(d0 * 0.75, 0.06), _at(d1 * 0.75, 0.06), _at(d1 * 0.65, 0.06), FOE, Vector3(0, 0, -9))
		if k % 5 == 1:
			_cut(s, d * 1.0, d * (0.80 + 0.04 * (k % 3)), 0.07, 0.075, BONE, e * 0.02)
		var long: float = RAYS[k]
		if long <= 0.0:
			continue
		# Its rays are bone (beta 4: haloes are cut as bone rays), struck out from the
		# black rim, none as long as the next, two gone.
		var bow := e * 0.08 * (1.0 if k % 3 else -1.0)
		var reach := 1.0 + (long - 1.0) * 1.45
		var fat := 0.15 if k % 2 == 0 else 0.11
		_blade(s.pale, [d * 0.97 - e * fat, d * lerpf(1.0, reach, 0.5) - e * fat * 0.55 + bow, d * reach + bow * 2.0], [d * 0.97 + e * fat, d * lerpf(1.0, reach, 0.5) + e * fat * 0.55 + bow, d * reach + bow * 2.0], 0.03, BONE)
	return s


static func halo_half(side: float) -> Cut:
	return halo(side)


## The other wheel, that turns through the first: a thin rim with thorns.
static func hoop() -> Cut:
	var s := Cut.new()
	s.throws = false
	for k in 40:
		var d0 := Vector2.from_angle(TAU * k / 40)
		var d1 := Vector2.from_angle(TAU * (k + 1) / 40)
		var thin := 0.90 - 0.04 * float(k % 3)
		s.dark.quad(_at(d0 * thin, 0.0), _at(d0, 0.0), _at(d1, 0.0), _at(d1 * thin, 0.0), INK, Vector3(0, 0, -9))
		if k % 5 == 2:
			_plate(s.dark, [d0 * 0.98, d0.lerp(d1, 0.5) * (1.10 + 0.03 * (k % 3)), d1 * 0.98], d0.lerp(d1, 0.5) * 1.0, 0.02, INK)
	return s


# ------------------------------------------------------------------ the sword
## A white leaf of a blade along Y from its grip, 9.5 long: the cutting edge runs in
## the Church's ink, a black gouge lies behind it. Two drawings of its edge.
static func sword(drawn: int) -> Cut:
	var s := Cut.new()
	s.throws = false
	var left := []
	var right := []
	var edge := []
	var behind := []
	var gouge := []
	var n := 13
	for i in n + 1:
		var t := i / float(n)
		var y := 0.7 + 8.8 * t
		var w := lerpf(0.50, 0.66, sin(t * PI * 0.9)) * pow(1.0 - pow(t, 5.0), 0.7)
		if i == n:
			w = 0.0
		var lick: float = [0.0, 0.14, 0.02, 0.22, 0.0, 0.10][(i + drawn * 2) % 6] if i < n else 0.0
		left.append(Vector2(-w * 0.90, y))
		right.append(Vector2(w, y))
		edge.append(Vector2(w + lick, y + lick * 2.0))
		behind.append(Vector2(w * 0.30, y))
		gouge.append(Vector3(-w * 0.14, y, 0.13))
	_blade(s.pale, left, right, 0.10, BONE)
	for i in n:
		s.trim.quad(Vector3(behind[i].x, behind[i].y, 0.11), Vector3(edge[i].x, edge[i].y, 0.11), Vector3(edge[i + 1].x, edge[i + 1].y, 0.11), Vector3(behind[i + 1].x, behind[i + 1].y, 0.11), FOE, Vector3(0, behind[i].y, -9))
	var outs := []
	for i in gouge.size():
		outs.append(Vector3.BACK)
	gouge.reverse()
	Knife.sliver(s.trim, gouge.slice(1, 12), outs.slice(1, 12), 0.15, INK, 0.01)
	for c: Array in [[1.1, 2.3, 0.10], [2.8, 3.4, 0.07], [4.2, 6.0, 0.11], [6.6, 7.2, 0.06]]:
		_cut(s, Vector2(-0.40, c[1]), Vector2(-0.34, c[0]), c[2], 0.12, INK)
	# Quillons: two thorns, one broken short.
	_blade(s.dark, [Vector2(0, 0.95), Vector2(-0.8, 0.86), Vector2(-1.75, 1.35)], [Vector2(0, 0.45), Vector2(-0.8, 0.50), Vector2(-1.75, 1.35)], 0.14, INK, 0.05)
	_blade(s.dark, [Vector2(0, 0.45), Vector2(0.7, 0.48), Vector2(1.25, 1.0)], [Vector2(0, 0.95), Vector2(0.7, 0.90), Vector2(1.15, 1.2)], 0.14, INK, 0.05)
	_cut(s, Vector2(-0.2, 0.78), Vector2(-1.45, 1.08), 0.13, 0.22, BONE, Vector2(0, -0.08))
	s.dark.tube([Vector3(0, 0.6, 0.05), Vector3(0, -0.55, 0.05)], [0.15, 0.14], DARK, 6)
	s.pale.gem(Vector3(0, -0.70, 0.05), Vector3.BACK, 0.26, BONE)
	for k in 3:
		_cut(s, Vector2(-0.15, 0.30 - 0.32 * k), Vector2(0.17, 0.40 - 0.30 * k), 0.07, 0.21)
	return s


# ------------------------------------------------------------------ the robe
class Frame extends RefCounted:
	var lean := 0.0
	var bow := 0.0
	var kneel := 0.0
	var flare := 0.0

	func _init(pose: Dictionary) -> void:
		lean = pose.get("lean", 0.0)
		bow = pose.get("bow", 0.0)
		kneel = pose.get("kneel", 0.0)
		flare = pose.get("flare", 0.0)

	## The middle of the robe at a height; the point of it trails.
	func at(h: float) -> Vector3:
		var t := clampf(h / 5.8, 0.0, 1.0)
		var low := 1.0 - smoothstep(-1.2, 3.6, h)
		var y := h * (1.0 - 0.36 * kneel) - bow * t * t * 0.9
		return Vector3(lean * t * t * 2.2 - flare * low * low * 1.9 + 0.16 * sin(h * 0.9) * low, y, 0.2 + bow * t * t * 1.6)


const HANG := [[-1.9, 0.03], [-1.2, 0.34], [-0.3, 0.86], [0.8, 1.22], [1.9, 1.32], [3.0, 1.24], [4.0, 1.28], [4.7, 1.36], [5.2, 1.46], [5.55, 1.24], [5.85, 0.60]]


static func _width(h: float) -> float:
	for i in HANG.size() - 1:
		if h <= HANG[i + 1][0]:
			return lerpf(HANG[i][1], HANG[i + 1][1], clampf(inverse_lerp(HANG[i][0], HANG[i + 1][0], h), 0.0, 1.0))
	return HANG[-1][1]


## pose: right, left (hands from the shoulder), lean, bow, kneel, flare.
static func body(pose: Dictionary) -> Cut:
	var s := Cut.new()
	s.throws = false
	var f := Frame.new(pose)
	var kneel: float = f.kneel
	var rings := []
	for row: Array in HANG:
		var h: float = maxf(row[0], -0.6 if kneel > 0.5 else -9.0)
		var r: float = row[1] + 0.95 * kneel * (1.0 - smoothstep(-0.5, 3.2, h))
		rings.append([f.at(h), Vector3.RIGHT, Vector3.BACK, r, minf(r, 0.62)])
	Knife.loft(s.dark, rings, INK, 14)
	var on := func(h: float, u: float, lift := 0.06) -> Vector3:
		var r := _width(h) + 0.95 * kneel * (1.0 - smoothstep(-0.5, 3.2, h))
		return f.at(h) + Vector3(u * r, 0, sqrt(maxf(0.0, 1.0 - u * u)) * minf(r, 0.62) + lift)
	# Torn tails beside the point.
	for c: Array in [[1.3, -0.80, -1.3, -0.9, 0.24], [2.2, 0.85, -0.3, 1.25, 0.22], [0.9, 0.60, -1.9, 0.55, 0.16], [3.0, -0.92, 0.9, -1.5, 0.20]]:
		var root: Vector3 = on.call(c[0], c[1] * 0.8, -0.2)
		var tip: Vector3 = f.at(c[2]) + Vector3(c[3] - f.flare * 0.7, 0.0, 0.0)
		var mid := root.lerp(tip, 0.5) + Vector3(0.12 * signf(c[1]), 0.1, 0)
		s.dark.tube([root + Vector3(0, 0.5, 0), root, mid, tip], [0.10, c[4], c[4] * 0.7, 0.02], INK, 6)
	if kneel > 0.5:
		# Where it lies in the street it is torn.
		for c: Array in [[-0.95, -0.55, 0.34], [-0.45, -1.15, 0.42], [0.05, -0.6, 0.30], [0.50, -1.35, 0.46], [0.95, -0.75, 0.30]]:
			var hem: Vector3 = on.call(-0.35, c[0], -0.1)
			s.dark.tube([hem + Vector3(0, 0.6, 0), hem, f.at(-0.6) + Vector3(c[0] * 1.45, c[1], 0.2)], [c[2], c[2], 0.02], INK, 6)
	# The white gown over it, torn at the hem; the black is left down both sides.
	var gown := []
	var low := 0.1 if kneel > 0.5 else -0.4
	for k in 11:
		# Lit by its own light (beta 4): the gown is the robe's great plane of bone, the
		# black left down both sides of it where the cloth turns away.
		var u := lerpf(-0.60, 0.46, k / 10.0)
		var hem: float = low + [0.9, 0.2, 1.1, -0.5, 0.5, -1.0, 0.3, 1.2, -0.2, 0.7, 1.5][k] * (0.45 if kneel > 0.5 else 1.0)
		var column := []
		for i in 9:
			column.append(on.call(lerpf(5.15, hem, i / 8.0), u * (1.0 - 0.10 * sin(i / 8.0 * PI)), 0.05))
		gown.append(column)
	for k in 10:
		for i in 8:
			s.trim.quad(gown[k][i], gown[k + 1][i], gown[k + 1][i + 1], gown[k][i + 1], BONE, f.at(3.0) - Vector3(0, 0, 9))
	# Its folds, up from the hem: one family, no two as long; and a girdle.
	for c: Array in [[-0.6, 0.04, 3.2, -0.08, 0.13, 0.04], [0.2, -0.42, 4.4, -0.36, 0.17, -0.05], [-0.2, 0.32, 2.3, 0.30, 0.10, 0.03], [3.4, -0.50, 4.9, -0.12, 0.09, 0.02]]:
		var path := []
		var outs := []
		for i in 9:
			var t := i / 8.0
			path.append(on.call(lerpf(c[0], c[2], t), lerpf(c[1], c[3], t) + c[5] * sin(t * PI), 0.08))
			outs.append(Vector3.BACK)
		Knife.sliver(s.trim, path, outs, c[4], INK, 0.02)

	# Legs too long for it, and claws, hang out of the hem or reach before it.
	for side: float in [-1.0, 1.0]:
		var hip: Vector3 = f.at(0.9) + Vector3(side * 0.30, 0, 0.1)
		var knee := f.at(-0.9) + Vector3(side * (0.62 if side > 0.0 else 0.46), 0.0, 0.35)
		var foot := f.at(-3.4 if side > 0.0 else -2.9) + Vector3(side * 0.22, 0.0, 0.1)
		if kneel > 0.5:
			knee = f.at(0.0) + Vector3(side * 1.9, 0.5, 0.5)
			foot = f.at(0.0) + Vector3(side * 2.9, -1.1, 0.6)
		s.dark.tube([hip, knee, foot.lerp(knee, 0.12), foot], [0.22, 0.24, 0.12, 0.15], INK, 6)
		s.trim.tri(knee + Vector3(-0.10, -0.1, 0.30), knee + Vector3(0.12, 0.12, 0.30), foot.lerp(knee, 0.2) + Vector3(0, 0, 0.22), BONE, knee - Vector3(0, 0, 9))
		for k in 4:
			var way := Vector3([-0.48, -0.10, 0.26, 0.55][k] * side, [-0.62, -0.86, -0.78, -0.48][k], 0.12)
			s.pale.tube([foot + Vector3(0, 0.05, 0), foot + way * 0.55 + Vector3(0, 0.10, 0.12), foot + way * 1.05], [0.15, 0.13, 0.015], BONE, 5)
	# A cape over the shoulders, under the mask: three black dagged shapes, none as long
	# as the next.
	var chest := f.at(5.35)
	for k in 3:
		var a: float = [-2.55, -1.62, -0.62][k]
		var d := Vector2.from_angle(a)
		var e := Vector2(-d.y, d.x)
		var at := Vector2(chest.x, chest.y + 0.35) + d * 0.4
		var long: float = [1.9, 1.35, 2.25][k]
		var wide: float = [0.62, 0.78, 0.55][k]
		_blade(s.dark, [at - e * wide, at - e * wide * 1.1 + d * long * 0.45, at - e * wide * 0.3 + d * long * 0.8, at + d * long], [at + e * wide, at + e * wide * 0.9 + d * long * 0.5, at + e * wide * 0.15 + d * long * 0.7, at + d * long], 0.08, INK, chest.z + 0.55 + 0.05 * k)
	for side: float in [-1.0, 1.0]:
		var shoulder := f.at(5.45) + Vector3(side * 1.05, 0.0, 0.1)
		_limb(s, shoulder, shoulder - Vector3(side * 0.17, -0.06, 0.05) + Vector3(pose["left" if side > 0.0 else "right"]) * ARM, side)
	# The hood it wears behind the mask.
	var head := f.at(5.95) + Vector3(0, 0.55, 0.0)
	Knife.loft(s.dark, [[head + Vector3(0, -1.25, 0), Vector3.RIGHT, Vector3.BACK, 0.60, 0.40], [head + Vector3(0, -0.6, 0), Vector3.RIGHT, Vector3.BACK, 1.12, 0.5], [head + Vector3(0.02, 0.25, -0.05), Vector3.RIGHT, Vector3.BACK, 1.34, 0.5], [head + Vector3(0.05, 1.10, -0.1), Vector3.RIGHT, Vector3.BACK, 1.06, 0.45], [head + Vector3(0.16, 1.85, -0.1), Vector3.RIGHT, Vector3.BACK, 0.50, 0.3], [head + Vector3(0.50, 2.55, -0.1), Vector3.RIGHT, Vector3.BACK, 0.02, 0.02]], INK, 12)
	_cut(s, Vector2(head.x - 0.98, head.y + 0.95), Vector2(head.x + 0.28, head.y + 2.15), 0.20, head.z + 0.44, BONE, Vector2(-0.10, 0.10))
	return s


## Its arms are longer than an arm is.
const ARM := 1.24


## A sleeve like a bell of cloth, torn at the end, and the hand.
static func _limb(s: Cut, from: Vector3, hand: Vector3, side: float) -> void:
	var elbow := (from + hand) * 0.5 + Vector3(side * 0.28, -0.22, 0.0)
	var along := (hand - elbow).normalized()
	var wrist := hand - along * 0.28
	var path := [from, elbow, elbow.lerp(wrist, 0.6), wrist]
	var rings := []
	for i in 4:
		var way: Vector3 = (path[mini(i + 1, 3)] - path[maxi(i - 1, 0)]).normalized()
		var x := way.cross(Vector3.BACK).normalized()
		var w: float = [0.34, 0.36, 0.44, 0.52][i]
		var hang: float = [0.0, 0.10, 0.28, 0.46][i]
		rings.append([path[i] + Vector3.DOWN * hang, x, Vector3.BACK, w + hang * 0.4, 0.34])
	Knife.loft(s.dark, rings, INK, 10)
	# The sleeve is white where the light is; its mouth is black.
	var last := []
	for i in 4:
		var x: Vector3 = rings[i][1]
		var row := [rings[i][0] + x * rings[i][3] * 0.70 + Vector3(0, 0, 0.30), rings[i][0] - x * rings[i][3] * [0.5, 0.62, 0.30, 0.66][i] + Vector3(0, 0, 0.30)]
		if i:
			s.trim.quad(last[0], row[0], row[1], last[1], BONE, path[i] - Vector3(0, 0, 9))
		last = row
	# One strip hangs from the cuff.
	var strip := wrist + Vector3(side * 0.10, -0.45, 0.05)
	s.dark.tube([strip + Vector3(0, 0.4, 0), strip + Vector3(0, -0.2, 0), strip + Vector3(side * 0.16, -1.2, 0)], [0.30, 0.22, 0.02], INK, 6)
	Knife.nick(s.trim, wrist + Vector3(0, -0.22, 0.40), from.lerp(elbow, 0.5) + Vector3(0, 0.0, 0.40), Vector3.BACK, 0.17, INK, Vector3(side * 0.10, 0.05, 0))
	var across := along.cross(Vector3.BACK).normalized()
	s.pale.tube([wrist - along * 0.1, wrist + along * 0.16, hand + along * 0.10], [0.14, 0.25, 0.20], BONE, 7)
	for k in 4:
		var f := -0.24 + 0.16 * k
		var root := hand + along * 0.08 + across * f
		var long: float = [0.62, 0.95, 0.86, 0.56][k]
		var joint := root + along * long * 0.55 + across * f * 0.9
		s.pale.tube([root, joint, root + along * long * 0.8 + across * f * 0.8], [0.10, 0.10, 0.07], BONE, 5)
		s.dark.tube([root + along * long * 0.78 + across * f * 0.8, root + along * (long + 0.34) + across * f * 0.2], [0.08, 0.005], INK, 5)


## Where the mask hangs in a pose.
static func head_at(key: String) -> Vector3:
	var pose: Dictionary = POSES[key if POSES.has(key) else "hover0"]
	var f := Frame.new(pose)
	return f.at(5.95) + Vector3(0.0, 0.62, 0.72)


const FACE := [[0.0, 1.22], [0.36, 1.16], [0.64, 0.90], [0.74, 0.46], [0.71, 0.0], [0.60, -0.44], [0.40, -0.86], [0.16, -1.16], [0.0, -1.22], [-0.16, -1.16], [-0.40, -0.86], [-0.60, -0.44], [-0.71, 0.0], [-0.74, 0.46], [-0.64, 0.90], [-0.36, 1.16]]
const SPLIT := [[-0.02, 1.20], [0.10, 0.92], [0.02, 0.70], [0.20, 0.42], [0.08, 0.20], [0.30, -0.06], [0.22, -0.34], [0.46, -0.50], [0.38, -0.88], [0.0, -1.22], [-0.16, -1.16], [-0.40, -0.86], [-0.60, -0.44], [-0.71, 0.0], [-0.74, 0.46], [-0.64, 0.90], [-0.36, 1.16]]


## A fair grave face of bone, its hair black. 0 the lids are down, 1 it looks, 2 it has
## slipped and split, and there is nothing behind it but more eyes.
static func mask(kind: int) -> Cut:
	var s := Cut.new()
	s.throws = false
	# Hair, parted, falling in locks on both sides.
	for side: float in [-1.0, 1.0]:
		var lock := [Vector2(0, 1.46), Vector2(side * 0.52, 1.44), Vector2(side * 0.90, 1.10), Vector2(side * 1.08, 0.56), Vector2(side * 0.94, 0.20), Vector2(side * 1.16, -0.22), Vector2(side * 0.98, -0.66), Vector2(side * 1.16, -1.16), Vector2(side * 0.84, -1.50), Vector2(side * 0.62, -1.0), Vector2(side * 0.50, 0.0), Vector2(0, 1.0)]
		_plate(s.dark, lock, Vector2(side * 0.66, 0.3), 0.14, INK, -0.04)
		for c: Array in [[0.10, 1.34, 0.84, 0.62, 0.09, 0.16], [0.90, 0.40, 0.98, -0.28, 0.08, -0.10], [0.84, -0.5, 0.98, -1.18, 0.09, -0.10], [0.36, 1.36, 0.94, 0.86, 0.06, 0.10]]:
			_cut(s, Vector2(side * c[0], c[1]), Vector2(side * c[2], c[3]), c[4] * (1.0 if side < 0.0 else 0.8), 0.13, BONE, Vector2(side * c[5], 0.05))
	var outline := []
	for p: Array in (SPLIT if kind == 2 else FACE):
		outline.append(Vector2(p[0], p[1]))
	_plate(s.pale, outline, Vector2(-0.12 if kind == 2 else 0.0, 0.0), 0.28, BONE)
	var z := 0.31
	# Her circlet, the King's daughter's: a fine band high on the brow, a glint where it
	# crosses the black hair, two small uneven points and a little setting in the middle
	# with the eye that stands open in it. Not a crown; seen on a second look.
	var whole := kind != 2
	_cut(s, Vector2(-0.70, 0.84), Vector2(0.70 if whole else 0.04, 0.84), 0.055, z, INK, Vector2(0, 0.10))
	for side: float in [-1.0, 1.0]:
		if whole or side < 0.0:
			_cut(s, Vector2(side * 0.73, 0.87), Vector2(side * 1.05, 0.68), 0.065 if side < 0.0 else 0.05, 0.16, BONE, Vector2(0, 0.03))
	_plate(s.trim, [Vector2(-0.30, 0.915), Vector2(-0.262, 1.05), Vector2(-0.21, 0.925)], Vector2(-0.257, 0.95), 0.0, INK, z + 0.02)
	if whole:
		_plate(s.trim, [Vector2(0.19, 0.93), Vector2(0.232, 1.02), Vector2(0.27, 0.92)], Vector2(0.23, 0.95), 0.0, INK, z + 0.02)
		_plate(s.trim, [Vector2(0, 1.13), Vector2(0.085, 1.01), Vector2(0, 0.89), Vector2(-0.085, 1.01)], Vector2(0, 1.01), 0.0, INK, z + 0.02)
		_plate(s.trim, [Vector2(0, 1.075), Vector2(0.045, 1.01), Vector2(0, 0.945), Vector2(-0.045, 1.01)], Vector2(0, 1.01), 0.0, BONE, z + 0.04)
	for side: float in [-1.0, 1.0]:
		if kind == 2 and side > 0.0:
			continue
		var c := Vector2(side * 0.34, 0.14)
		# The brow runs down into the nose: one bow on each side.
		_cut(s, Vector2(side * 0.10, 0.36), Vector2(side * 0.64, 0.36), 0.075, z, INK, Vector2(0, 0.15))
		if kind == 1:
			var lens := []
			for k in 12:
				var a := TAU * k / 12
				lens.append(c + Vector2(cos(a) * 0.24, sin(a) * 0.125 * (1.0 if sin(a) > 0.0 else 0.7)))
			_plate(s.trim, lens, c, 0.0, INK, z)
			var iris_dots := []
			for k in 8:
				var a := TAU * k / 8
				iris_dots.append(c + Vector2(cos(a) * 0.115, sin(a) * 0.11))
			_plate(s.trim, iris_dots, c, 0.0, BONE, z + 0.03)
			_cut(s, c + Vector2(0.0, -0.09), c + Vector2(0.0, 0.10), 0.07, z + 0.05, INK)
			_cut(s, c + Vector2(-0.28, 0.06), c + Vector2(0.28, 0.06), 0.08, z + 0.05, INK, Vector2(0, 0.13))
		else:
			# A full lid let down, its lash black.
			_cut(s, c + Vector2(-0.26, 0.04), c + Vector2(0.26, 0.04), 0.10, z, INK, Vector2(0, -0.14))
			_cut(s, c + Vector2(-0.20, 0.12), c + Vector2(0.20, 0.12), 0.045, z, INK, Vector2(0, 0.08))
		# What it has wept since it was made.
		_cut(s, c + Vector2(side * 0.02, -0.12), c + Vector2(side * 0.05, -0.72 + 0.16 * side), 0.075 if side < 0.0 else 0.06, z - 0.02, INK, Vector2(side * 0.03, 0))
	# No nose and no mouth are drawn on it: the face is bone and the dark of its eyes.
	if whole:
		# The cheek turned from the light, hatched by hand.
		for c: Array in [[0.70, 0.02, 0.50, -0.06, 0.06], [0.67, -0.18, 0.40, -0.28, 0.075], [0.61, -0.38, 0.34, -0.48, 0.06], [0.54, -0.58, 0.36, -0.66, 0.065], [0.44, -0.78, 0.22, -0.88, 0.05]]:
			_cut(s, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], z - 0.10, INK)
		_cut(s, Vector2(-0.30, 1.16), Vector2(-0.50, 0.60), 0.06, z - 0.02, INK, Vector2(0.08, 0))
	else:
		for c: Array in [[0.0, 0.70, -0.34, 0.92, 0.09], [0.08, 0.20, -0.10, 0.06, 0.08], [0.22, -0.34, -0.10, -0.46, 0.08]]:
			_cut(s, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], z - 0.04, INK)
		# In the hole: things that look.
		for e: Array in [[0.44, 0.60, 0.15], [0.60, 0.22, 0.19], [0.50, -0.14, 0.12], [0.68, -0.40, 0.14]]:
			for ring: Array in [[1.0, BONE, 0.14], [0.62, INK, 0.16], [0.26, BONE, 0.18]]:
				var dots := []
				for k in 9:
					var a := TAU * k / 9
					dots.append(Vector2(e[0] + cos(a) * e[2] * ring[0], e[1] + sin(a) * e[2] * ring[0] * (0.66 if ring[0] > 0.9 else 1.0)))
				_plate(s.trim, dots, Vector2(e[0], e[1]), 0.0, ring[1], ring[2])
	return s


## The mouth under the mask: too wide, two rows, and an eye far back in it.
static func maw(wide: int) -> Cut:
	var s := Cut.new()
	s.throws = false
	var drop: float = [0.95, 1.35][wide]
	var rim := []
	for k in 16:
		var a := TAU * k / 16
		rim.append(Vector2(cos(a) * (0.98 + 0.06 * (k % 2)), -0.25 * drop + sin(a) * drop * (0.75 if sin(a) < 0.0 else 0.40)))
	_plate(s.dark, rim, Vector2(0, -0.2), 0.12, INK)
	for row: float in [1.0, -1.0]:
		for k in 8:
			var u := lerpf(-0.84, 0.84, k / 7.0)
			var edge := -0.25 * drop + row * sqrt(1.0 - u * u) * drop * (0.72 if row < 0.0 else 0.36)
			var long: float = [0.36, 0.52, 0.40, 0.60, 0.44, 0.62, 0.38, 0.46][(k + (3 if row < 0.0 else 0)) % 8] * (0.75 + 0.35 * wide)
			s.pale.tri(Vector3(u - 0.11, edge, 0.14), Vector3(u + 0.11, edge + 0.03, 0.14), Vector3(u * 0.86 + 0.02, edge - row * long, 0.20), BONE, Vector3(u, edge, -9))
	for ring: Array in [[0.30, BONE, 0.15], [0.20, INK, 0.17], [0.08, BONE, 0.19]]:
		var dots := []
		for k in 10:
			var a := TAU * k / 10
			dots.append(Vector2(cos(a) * ring[0] * 1.2, -0.42 * drop + sin(a) * ring[0] * 0.85))
		_plate(s.trim, dots, Vector2(0, -0.42 * drop), 0.0, ring[1], ring[2])
	return s


# ------------------------------------------------------------------ fallen
## Fallen (beta 4): the Archangel brought down, lying on its face along the street among its relics
## (archangel.gd `_draw_relics`: the sword it struck there, half its wheel), 10 m of it. Flat to the
## page like the rest of it, as a body lying on the stones is seen from above: the robe one long
## black mass along the ground with its bone down the lit side, the hood at the right and the mask
## fallen out of it face up, one arm flung out up the street, the feet's claws at the left; one great
## wing spread on the stones behind it, five broad blades lit as they were in the fight, two eyes
## shut in it, and the other crumpled under it in front. `eaten`: as the rats leave it (the feast's
## half_eaten, drawn in its place): its back opened on the red and its ribs, the flung arm gnawed
## to the bone, two blades of the far wing gnawed to their quills, bones of it on the stones.
static func fallen(eaten: bool) -> Cut:
	var s := Cut.new()
	s.throws = false
	# The far wing, spread flat on the stones behind it: up the page it is foreshortened.
	var far := [[100.0, 5.0], [117.0, 5.8], [134.0, 5.6], [151.0, 5.0], [168.0, 4.2]]
	for i in far.size():
		var a := deg_to_rad(float(far[i][0]))
		var d := Vector2(cos(a), sin(a) * 0.62).normalized()
		var gone := eaten and i in [1, 3]
		_laid_blade(s, Vector2(1.0 - 0.25 * i, 1.75 + 0.05 * i), d, float(far[i][1]) * (0.66 if gone else 1.0), 0.62, -0.30 + 0.02 * i, gone)
		if i in [2, 4] and not gone:
			# An eye in it, shut.
			var c := Vector2(1.0 - 0.25 * i, 1.75) + d * float(far[i][1]) * 0.42
			var e := Vector2(-d.y, d.x)
			var lens := []
			for k in 10:
				var q := TAU * k / 10.0
				lens.append(c + d * cos(q) * 0.34 + e * sin(q) * 0.17)
			_plate(s.pale, lens, c, 0.04, BONE, -0.10 + 0.02 * i)
			_cut(s, c - d * 0.32, c + d * 0.32, 0.12, -0.04 + 0.02 * i, INK, e * -0.06)
	# The robe along the stones, feet at the left, shoulders at the right: its far edge high on the
	# page, its near edge on the street; the bone down its lit side, torn along its lower edge.
	var top := [Vector2(-5.5, 1.00), Vector2(-4.6, 1.55), Vector2(-3.4, 1.85), Vector2(-2.0, 2.05), Vector2(-0.6, 2.15), Vector2(0.8, 2.25), Vector2(1.8, 2.30), Vector2(2.4, 2.00)]
	var low := [Vector2(-5.4, 0.55), Vector2(-4.6, 0.35), Vector2(-3.4, 0.20), Vector2(-2.0, 0.12), Vector2(-0.4, 0.10), Vector2(1.0, 0.15), Vector2(1.9, 0.40), Vector2(2.4, 0.60)]
	_blade(s.dark, top, low, 0.35, INK, 0.0)
	for c: Array in [[-6.2, 1.15, 0.30], [-6.4, 0.80, 0.26], [-6.0, 0.45, 0.22]]:
		# Its hem dragged out past its feet in black dags.
		s.dark.tube([Vector3(-5.2, float(c[1]) * 0.9 + 0.1, 0.1), Vector3(float(c[0]), float(c[1]), 0.1)], [c[2], 0.02], INK, 6)
	var gtop := [Vector2(-4.4, 1.40), Vector2(-3.4, 1.68), Vector2(-2.0, 1.88), Vector2(-0.6, 1.98), Vector2(0.8, 2.06), Vector2(1.6, 2.06)]
	var glow := [Vector2(-4.3, 1.10), Vector2(-3.4, 0.98), Vector2(-2.0, 1.22), Vector2(-0.6, 0.92), Vector2(0.8, 1.30), Vector2(1.6, 1.36)]
	_blade(s.trim, gtop, glow, 0.0, BONE, 0.37)
	for c: Array in [[-3.9, 1.55, -3.2, 1.05, 0.10], [-2.5, 1.85, -1.7, 1.20, 0.12], [-1.0, 1.95, -0.5, 1.05, 0.09], [0.4, 2.02, 1.1, 1.35, 0.11]]:
		_cut(s, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], 0.39, INK, Vector2(0.05, 0.0))
	# Its feet: long legs out of the hem, the claws in bone.
	for f: float in [-1.0, 1.0]:
		var knee := Vector3(-5.6, 0.75 + 0.35 * f, 0.15)
		var foot := Vector3(-6.7, 0.75 + 0.55 * f, 0.15)
		s.dark.tube([Vector3(-5.0, 0.8 + 0.2 * f, 0.15), knee, foot], [0.22, 0.20, 0.14], INK, 6)
		for k in 3:
			var way := Vector3(-0.55, [0.45, 0.0, -0.45][k] + 0.2 * f, 0.1)
			s.pale.tube([foot, foot + way * 0.6, foot + way * 1.05 + Vector3(0, -0.15, 0)], [0.13, 0.10, 0.015], BONE, 5)
	# The hood at the head's end, black, lit along its crown.
	_plate(s.dark, [Vector2(2.2, 2.35), Vector2(2.9, 2.55), Vector2(3.6, 2.15), Vector2(4.2, 1.45), Vector2(3.7, 0.85), Vector2(3.0, 0.50), Vector2(2.3, 0.60)], Vector2(3.0, 1.5), 0.40, INK, 0.05)
	_cut(s, Vector2(2.5, 2.25), Vector2(3.8, 1.55), 0.22, 0.48, BONE, Vector2(0.05, 0.12))
	# The mask, fallen out of it face up: the lids down, what it wept.
	var mask := Vector2(4.95, 0.95)
	var face := []
	for k in 14:
		var q := TAU * k / 14.0
		face.append(mask + Vector2(cos(q) * 0.62, sin(q) * 0.82).rotated(-1.15))
	_plate(s.dark, [mask + Vector2(-0.95, 0.10), mask + Vector2(-0.55, 0.85), mask + Vector2(0.10, 0.95), mask + Vector2(-0.20, 0.30)], mask, 0.08, INK, 0.30)
	_plate(s.pale, face, mask, 0.12, BONE, 0.36)
	for f: float in [-1.0, 1.0]:
		var eye := mask + Vector2(0.30 * f, 0.0).rotated(-1.15) + Vector2(0.1, 0.0)
		_cut(s, eye + Vector2(-0.16, 0.10), eye + Vector2(0.16, -0.10), 0.10, 0.52, INK, Vector2(0.0, -0.05))
		_cut(s, eye + Vector2(0.02, -0.08), eye + Vector2(0.30, -0.42), 0.06, 0.52, INK)
	# The other wing, crumpled under it in front: three short blades out along the stones.
	for i in 3:
		var a := deg_to_rad([196.0, 206.0, 218.0][i])
		_laid_blade(s, Vector2(0.4 + 0.5 * i, 1.10 - 0.05 * i), Vector2(cos(a), sin(a) * 0.62).normalized(), [3.2, 2.9, 2.5][i], 0.46, 0.44 + 0.02 * i, false)
	# One arm flung out up the street past its head, the claws open.
	var shoulder := Vector3(1.6, 2.0, 0.25)
	var elbow := Vector3(2.5, 2.95, 0.25)
	var wrist := Vector3(3.3, 3.65, 0.25)
	if eaten:
		Eaten.bone(s, shoulder + Vector3(0.2, 0.15, 0.1), elbow, 0.13)
		Eaten.bone(s, elbow, wrist, 0.11)
		s.dark.tube([shoulder, shoulder.lerp(elbow, 0.28)], [0.46, 0.06], INK, 8)
	else:
		s.dark.tube([shoulder, elbow, wrist], [0.46, 0.42, 0.52], INK, 8)
		Knife.nick(s.trim, shoulder + Vector3(0.0, 0.32, 0.45), wrist + Vector3(-0.25, 0.10, 0.45), Vector3.BACK, 0.20, BONE, Vector3(-0.08, 0.10, 0))
	for k in 4:
		var way := Vector2.from_angle(deg_to_rad([25.0, 55.0, 85.0, 115.0][k]))
		var long: float = [0.62, 0.95, 0.86, 0.56][k]
		var root := wrist + Vector3(way.x, way.y, 0) * 0.18
		s.pale.tube([root, root + Vector3(way.x, way.y, 0) * long * 0.6, root + Vector3(way.x * 0.8 + 0.15, way.y * 0.8, 0) * long], [0.10, 0.09, 0.02], BONE, 5)
	if eaten:
		# Its back opened from the girdle to the shoulders, and the legs; its bones on the stones.
		Eaten.wound(s, Vector3(-1.1, 1.35, 0.42), Vector3.BACK, Vector3.RIGHT, 3.8, 1.35, 6)
		Eaten.wound(s, Vector3(-4.1, 1.0, 0.42), Vector3.BACK, Vector3.RIGHT, 1.3, 0.75, 2)
		Eaten.bone(s, Vector3(-1.6, 0.22, 0.9), Vector3(0.1, 0.42, 0.9), 0.17)
		Eaten.bone(s, Vector3(-3.7, 0.30, 0.9), Vector3(-2.7, 0.12, 0.9), 0.13)
		Eaten.bone(s, Vector3(5.6, 2.2, 0.3), Vector3(6.4, 1.5, 0.3), 0.12)
	return s


## One of its great blades laid on the stones, from `root` along `d` (a page direction), `long` of it
## and `half` wide at its widest: the dagged black blade lit as in the fight (BLADE_RIBBON); or,
## `gone`, gnawed to its quill: the shaft in bone, a stump of black left at its root.
static func _laid_blade(s: Cut, root: Vector2, d: Vector2, long: float, half: float, z: float, gone: bool) -> void:
	var e := Vector2(-d.y, d.x)
	if gone:
		_blade(s.pale, [root - e * 0.08, root + d * long * 0.5 - e * 0.06, root + d * long], [root + e * 0.08, root + d * long * 0.5 + e * 0.06, root + d * long], 0.04, BONE, z)
		_blade(s.dark, [root - e * half * 0.8, root + d * long * 0.20 - e * half * 0.55, root + d * long * 0.32], [root + e * half * 0.7, root + d * long * 0.16 + e * half * 0.45, root + d * long * 0.26], 0.05, INK, z - 0.02)
		return
	var n := 9
	var tear := [0.0, 0.0, 0.16, 0.0, 0.52, 0.0, 0.12, 0.58, 0.0, 0.0]
	var left := []
	var right := []
	var shaft := []
	for i in n + 1:
		var t := i / float(n)
		var w := half * (0.45 + 0.75 * sin(PI * minf(1.0, 0.12 + t * 0.70))) * pow(maxf(0.0, 1.0 - t * t * t * t), 0.8)
		if i == n:
			w = 0.0
		var c := root + d * long * t
		left.append(c - e * w)
		right.append(c + e * w * (1.0 - float(tear[i])) - d * float(tear[i]) * 0.05 * long)
		shaft.append(c)
	_blade(s.dark, left, right, 0.05, INK, z)
	_lit_ribbon(s, left, right, shaft, 1.0, z + 0.066, BLADE_RIBBON, BLADE_RAYS, BLADE_FOLDS, true)

# ------------------------------------------------------------------ its poses
const POSES := {
	"hover0": {"right": Vector3(0.45, -0.95, 0.75), "left": Vector3(-0.45, -0.95, 0.75), "flare": 0.10},
	"hover1": {"right": Vector3(0.45, -0.90, 0.75), "left": Vector3(-0.45, -0.90, 0.75), "flare": -0.10},
	"raise": {"right": Vector3(0.55, 1.50, 0.6), "left": Vector3(-0.95, 1.75, 0.6), "lean": 0.12, "flare": 0.5},
	# The sword arm thrown out and down to its side, under the line of its wings, so it
	# reads against the street and not against them.
	"right": {"right": Vector3(-1.95, -0.45, 0.4), "left": Vector3(0.9, -0.95, 0.4), "lean": -0.34, "flare": -0.9},
	"left": {"right": Vector3(-0.9, -0.95, 0.4), "left": Vector3(1.95, -0.45, 0.4), "lean": 0.34, "flare": 0.9},
	"down": {"right": Vector3(0.45, -1.35, 0.95), "left": Vector3(-0.35, -1.25, 0.95), "bow": 0.36},
	# Calling down: both arms thrown up over its head, the claws open either side of the
	# sword that hangs there, leaning back into it; above the line of its wings, so it
	# reads against the page and not as a hover.
	"call": {"right": Vector3(-0.6, 3.15, 0.2), "left": Vector3(0.65, 3.1, 0.2), "bow": -0.3, "flare": 0.05},
	"curse": {"right": Vector3(-1.2, -0.2, 0.9), "left": Vector3(0.5, 1.75, 0.3), "lean": 0.16, "flare": 0.4},
	"kneel0": {"right": Vector3(0.40, -0.75, 1.0), "left": Vector3(-0.40, -0.70, 1.0), "kneel": 1.0, "bow": 0.55},
	"kneel1": {"right": Vector3(0.40, -0.80, 1.0), "left": Vector3(-0.40, -0.75, 1.0), "kneel": 1.0, "bow": 0.68, "lean": 0.05},
	"struck0": {"right": Vector3(-1.5, 0.75, 0.2), "left": Vector3(1.35, 1.2, 0.2), "lean": -0.26, "bow": -0.12, "flare": 1.0},
	"struck1": {"right": Vector3(-1.25, 1.2, 0.2), "left": Vector3(1.5, 0.7, 0.2), "lean": 0.26, "bow": -0.12, "flare": -1.0},
	"die": {"right": Vector3(-1.75, 0.95, 0.1), "left": Vector3(1.75, 0.95, 0.1), "bow": -0.2, "flare": 0.0},
	# Warded: the sleeves crossed over the breast, the wings closed before it.
	"ward": {"right": Vector3(1.15, -0.15, 1.1), "left": Vector3(-1.15, -0.05, 1.15), "bow": 0.10, "flare": 0.0},
	# Spent: on its knees, one hand in the street.
	"exhausted": {"right": Vector3(-0.75, -1.75, 0.8), "left": Vector3(0.45, -1.35, 0.9), "kneel": 1.0, "bow": 0.95, "lean": -0.20},
	# Every cast gathers (`_g`), holds its own drawing, and strikes on one of these.
	# The sword arm drawn up across its breast, the hand at the far shoulder, bowed
	# into it; thrown out to its side to hold (`right`, `left`); swung right across
	# and down after the blade, the other arm flung back.
	"right_g": {"right": Vector3(1.25, 1.05, 1.1), "left": Vector3(0.85, -1.0, 0.5), "lean": 0.2, "bow": 0.22, "flare": 0.7},
	"left_g": {"right": Vector3(-0.85, -1.0, 0.5), "left": Vector3(-1.25, 1.05, 1.1), "lean": -0.2, "bow": 0.22, "flare": -0.7},
	"swing_r": {"right": Vector3(2.1, -0.65, 0.9), "left": Vector3(1.5, 1.1, 0.1), "lean": 0.42, "bow": 0.12, "flare": 1.15},
	"swing_l": {"right": Vector3(-1.5, 1.1, 0.1), "left": Vector3(-2.1, -0.65, 0.9), "lean": -0.42, "bow": 0.12, "flare": -1.15},
	# Hunched over its fists before it lifts them (`raise`); then both flung down at
	# the street.
	"raise_g": {"right": Vector3(0.7, -0.75, 1.15), "left": Vector3(-0.7, -0.7, 1.15), "bow": 0.5, "flare": 0.15},
	"down_hit": {"right": Vector3(-1.0, -1.7, 1.0), "left": Vector3(1.0, -1.65, 1.0), "bow": 0.7, "flare": 0.0},
	# Its hands drawn in to its breast before they go up (`call`); then flung down and
	# wide as what it called comes, bowed over it, the arms under its wings' line.
	"call_g": {"right": Vector3(0.8, 0.45, 1.15), "left": Vector3(-0.8, 0.5, 1.15), "bow": 0.32, "flare": -0.2},
	"call_hit": {"right": Vector3(-2.35, -0.35, 0.5), "left": Vector3(2.4, -0.25, 0.5), "bow": 0.34, "flare": 0.3},
	# The raised hand drawn down across it before it curses (`curse`); then thrust out
	# at the street, the other arm flung back.
	"curse_g": {"right": Vector3(-0.85, -0.95, 0.5), "left": Vector3(-0.65, 0.35, 1.1), "lean": -0.14, "bow": 0.28, "flare": -0.35},
	"curse_hit": {"right": Vector3(-1.6, -0.55, 0.3), "left": Vector3(2.0, 0.95, 1.0), "lean": 0.32, "bow": -0.06, "flare": 0.65},
}


## Each cast's gather, the drawing it holds (its own name, unless here) and its
## strike. `close` and `cleave` are the new attacks (church.md), drawn on these.
const GATHER := {"right": "right_g", "left": "left_g", "raise": "raise_g", "call": "call_g", "curse": "curse_g", "close": "call_g", "cleave": "raise_g"}
const HELD := {"close": "call", "cleave": "raise"}
const HIT := {"right": "swing_r", "left": "swing_l", "raise": "down_hit", "call": "call_hit", "curse": "curse_hit", "close": "down_hit", "cleave": "down_hit"}
## How long a strike drawing is held before the cast's own comes back.
const HIT_HELD := 11


## Which drawing, and how far the whole page of it is thrown (X, Y on the page),
## `since` seconds into `action` (`t` of it gone; archangel.gd `_drawn` names it):
## `<cast>_warn` gathers for three drawings, then holds the cast's drawing, shaking
## harder as the strike comes; `<cast>_hit` strikes on its own drawing, thrown down
## on the first, and holds it; `<cast>_back` is a blow back the way it came (the
## second sweep), on the cast's own drawing.
static func drawing(action: String, t: float, since: float, clock: float, _stride: float) -> Array:
	var f := maxi(0, floori(since * 12.0 + 0.0001))
	var still := UiKit.reduce_motion()
	var jolt := Vector2.ZERO if still or f > 0 else Vector2(0.0, -0.45)
	for end: String in ["_warn", "_hit", "_back"]:
		if not action.ends_with(end):
			continue
		var cast := action.trim_suffix(end)
		var held := String(HELD.get(cast, cast if POSES.has(cast) else "hover0"))
		match end:
			"_warn":
				if f < 3:
					return [String(GATHER.get(cast, held)), Vector2.ZERO]
				var shake := 0.0 if still or f % 2 == 0 else 0.08 + 0.2 * clampf(t, 0.0, 1.0)
				return [held, Vector2(shake, 0.0)]
			"_hit":
				return [String(HIT.get(cast, held)) if f < HIT_HELD else held, jolt]
			"_back":
				return [held, jolt]
	return ["hover0" if posmod(floori(clock * 2.0), 2) == 0 else "hover1", Vector2.ZERO]


## Position of the grip in the baked drawing, in the same frame as the robe.
static func sword_hand(key: String) -> Vector3:
	var pose: Dictionary = POSES[key if POSES.has(key) else "hover0"]
	# Which hand holds it: the left in a left-handed cast.
	var side := 1.0 if key in ["left", "left_g", "swing_l"] else -1.0
	var t := 5.45 / 5.8
	var chest := Vector3(float(pose.get("lean", 0.0)) * t * t * 2.2, 5.45 - float(pose.get("bow", 0.0)) * t * t * 0.9, 0.2)
	return chest + Vector3(side * 0.78, 0.12, 0.05) + Vector3(pose["left" if side > 0 else "right"]) * ARM


static func list() -> Dictionary:
	var sets := {"pinion": pinion(), "pinionm": pinion(-1.0), "pinion_dark": pinion(1.0, false), "pinion_darkm": pinion(-1.0, false),
		"feather9": feather(9), "iris": iris(), "hoop": hoop(), "maw0": maw(0), "maw1": maw(1),
		"halo": halo(), "halo_l": halo_half(-1.0), "halo_r": halo_half(1.0), "sword0": sword(0), "sword1": sword(1)}
	for k in 3:
		sets["eye%d" % k] = eye(k)
		sets["mask%d" % k] = mask(k)
	for k in 8:
		sets["feather%d" % k] = feather(k)
		sets["feather%dm" % k] = feather(k, -1.0)
	for key: String in POSES:
		sets["angel_" + key] = body(POSES[key])
	sets["angel_fallen"] = fallen(false)
	sets["angel_half_eaten"] = fallen(true)
	return sets


## What lies flat to the page, and has no shade on it.
const FLAT := ["pinion", "feather", "eye", "iris", "halo", "hoop", "sword", "mask", "maw"]
const SLOTS := {"pinion": 14, "pinionm": 14, "pinion_dark": 4, "pinion_darkm": 4, "feather9": 2, "feather0": 14, "feather0m": 14, "feather1": 40, "feather1m": 1, "feather2": 48, "feather2m": 48, "feather3": 14, "feather3m": 14, "feather4": 34, "feather4m": 34, "feather5": 12, "feather5m": 12, "feather6": 12, "feather6m": 12, "feather7": 2, "feather7m": 2, "eye0": 40, "eye1": 40, "eye2": 40, "iris": 40, "hoop": 2, "maw0": 1, "maw1": 1, "halo": 1, "halo_l": 1, "halo_r": 1, "sword0": 3, "sword1": 3, "mask0": 1, "mask1": 1, "mask2": 1}
