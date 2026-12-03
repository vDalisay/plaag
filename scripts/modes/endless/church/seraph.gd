extends RefCounted
## The Archangel's pieces, flat to the page: X to the right, Y up the page, Z out of
## it. A black robe that hangs like a nail, one great calm mask, seven scythes of
## feathers to a wing, and the sword. Its halo is black: the light is what is left
## between the rays.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Knife := People.Knife
const Cut := People.Set
const INK := People.INK
const BONE := People.BONE
const FOE := People.FOE
const LINEN := People.LINEN
const DARK := People.DARK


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
## One feather, unit long up the page. 0 a great scythe, 1 one that falls (cut down
## its shaft), 2 a short broad one that lies over the roots, 3 a great one with the
## long cut. `way` -1 is the mirror of it.
static func feather(kind: int, way := 1.0) -> Cut:
	var s := Cut.new()
	s.throws = false
	var n := 9
	var half: float = [0.135, 0.15, 0.20, 0.145][kind]
	var bend: float = [0.22, 0.06, 0.10, 0.20][kind]
	var left := []
	var right := []
	var shaft := []
	for i in n + 1:
		var t := i / float(n)
		var x := bend * t * t
		var w := half * (0.45 + 0.75 * sin(PI * minf(1.0, 0.12 + t * 0.70))) * pow(maxf(0.0, 1.0 - t * t * t * t), 0.8)
		if i == n:
			w = 0.0
		# The vane is torn on its trailing side.
		var torn: float = [0.0, 0.0, 0.0, 0.10, 0.45, 0.0, 0.05, 0.42, 0.0, 0.0][i] if kind != 2 else [0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.0, 0.2, 0.0, 0.0][i]
		left.append(Vector2((x - w) * way, t))
		right.append(Vector2((x + w * (1.0 - torn)) * way, t - torn * 0.05))
		shaft.append(Vector2(x * way, t))
	_blade(s.dark, left, right, 0.05, INK)
	var path := []
	var outs := []
	match kind:
		1:
			for i in range(1, n):
				path.append(Vector3(shaft[i].x, shaft[i].y, 0.065))
				outs.append(Vector3.BACK)
			Knife.sliver(s.trim, path, outs, 0.085, BONE, 0.01)
		3:
			# Light where the knife would lift it: just inside the leading edge.
			for i in range(1, n):
				var p: Vector2 = shaft[i].lerp(left[i], 0.62)
				path.append(Vector3(p.x, p.y, 0.06))
				outs.append(Vector3.BACK)
			path.reverse()
			outs.reverse()
			Knife.sliver(s.trim, path, outs, 0.085, BONE, 0.01)
			_cut(s, shaft[6].lerp(right[6], 0.45), shaft[3].lerp(right[3], 0.35), 0.045, 0.06)
		2:
			_cut(s, shaft[7].lerp(left[7], 0.3), shaft[2].lerp(left[2], 0.5), 0.07, 0.06)
	return s


## A bone of the arm, unit long along X: thick at the joint, its upper edge lit
## (`way` -1: its lower one, for the left).
static func pinion(way := 1.0) -> Cut:
	var s := Cut.new()
	s.throws = false
	var top := [Vector2(-0.10, 0.30), Vector2(0.05, 0.80), Vector2(0.26, 0.92), Vector2(0.50, 0.62), Vector2(0.78, 0.52), Vector2(1.0, 0.72), Vector2(1.10, 0.30)]
	var low := [Vector2(-0.10, -0.30), Vector2(0.06, -0.72), Vector2(0.28, -1.0), Vector2(0.50, -0.80), Vector2(0.76, -0.94), Vector2(1.0, -0.66), Vector2(1.10, -0.28)]
	for k in top.size():
		top[k].y *= way
		low[k].y *= way
	_blade(s.dark, top, low, 0.06, INK)
	_cut(s, Vector2(0.06, 0.56 * way), Vector2(0.86, 0.36 * way), 0.26, 0.075, BONE, Vector2(0, 0.10 * way))
	return s


## The great eye at the wrist: shut, open, wide.
static func eye(open: int) -> Cut:
	var s := Cut.new()
	s.throws = false
	var tall: float = [0.10, 0.42, 0.56][open]
	var outer := []
	for k in 14:
		var a := TAU * k / 14
		var r: float = 1.0 + 0.12 * (k % 2) + 0.06 * sin(k * 2.3)
		outer.append(Vector2(cos(a) * 1.18 * r, sin(a) * (tall + 0.34) * r))
	_plate(s.dark, outer, Vector2.ZERO, 0.06, INK)
	if open == 0:
		# A lid, and its lashes.
		_cut(s, Vector2(-0.95, 0.06), Vector2(0.95, 0.0), 0.16, 0.09, BONE, Vector2(0, -0.22))
		for k in 3:
			var x: float = [-0.5, 0.05, 0.55][k]
			_cut(s, Vector2(x, -0.20), Vector2(x * 1.2, -0.46 - 0.06 * k), 0.07, 0.09)
		return s
	var top := []
	var low := []
	for k in 9:
		var t := k / 8.0
		var x := lerpf(-1.0, 1.0, t)
		top.append(Vector2(x, sin(PI * t) * tall * (1.0 + 0.10 * cos(t * 5.0)) - 0.04))
		low.append(Vector2(x, -sin(PI * t) * tall * 0.85 - 0.04))
	_blade(s.trim, top, low, 0.09, BONE)
	var iris: float = [0.0, 0.30, 0.44][open]
	for ring: Array in [[iris, FOE, 0.105], [iris * 0.46, INK, 0.12]]:
		var dots := []
		for k in 9:
			var a := TAU * k / 9
			dots.append(Vector2(cos(a), sin(a)) * ring[0] * (1.0 + 0.08 * (k % 2)) + Vector2(0.06, 0.02))
		_plate(s.trim, dots, Vector2(0.06, 0.02), 0.01, ring[1], ring[2])
	# The lid's weight lies on it.
	_cut(s, Vector2(-0.86, tall * 0.55), Vector2(0.80, tall * 0.62), 0.13, 0.135, INK, Vector2(0, tall * 0.42))
	return s


# ------------------------------------------------------------------ the halo
const RAYS := [1.22, 0.92, 1.05, 0.84, 1.34, 0.96, 1.12, 0.80, 0.0, 1.00, 1.28, 0.88, 1.08, 0.94, 1.40, 0.0, 0.90, 1.16, 0.86, 1.02]


## A black sun of uneven rays, two of them gone; what light there is, is cut in it.
static func halo(side := 0.0) -> Cut:
	var s := Cut.new()
	s.throws = false
	var n := RAYS.size()
	for k in n:
		var a := TAU * k / n + 0.07 * sin(k * 2.7)
		var d := Vector2(cos(a), sin(a))
		if side != 0.0 and d.x * side < -0.05:
			continue
		var e := Vector2(-d.y, d.x)
		# A stone of the ring.
		var w := 0.175
		var r0 := 0.56 + 0.03 * sin(k * 1.9)
		var r1 := 0.76
		_plate(s.dark, [d * r0 - e * w * 0.80, d * r1 - e * w * 1.18, d * r1 + e * w * 1.18, d * r0 + e * w * 0.80], d * 0.66, 0.04, INK)
		var long: float = RAYS[k]
		if long <= 0.0:
			continue
		_blade(s.dark, [d * 0.72 - e * 0.11, d * lerpf(0.72, long, 0.5) - e * 0.075, d * long], [d * 0.72 + e * 0.11, d * lerpf(0.72, long, 0.5) + e * 0.075, d * long], 0.03, INK)
		if k % 2 == 0:
			_cut(s, d * 0.62, d * (long * 0.90), 0.075, 0.06)
	return s


static func halo_half(side: float) -> Cut:
	return halo(side)


# ------------------------------------------------------------------ the sword
## A black leaf of a blade along Y from its grip, 9.5 long: the cutting edge runs in
## the Church's ink, a bone gouge lies behind it. Two drawings of its edge.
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
		var w := lerpf(0.46, 0.60, sin(t * PI * 0.9)) * pow(1.0 - pow(t, 5.0), 0.7)
		if i == n:
			w = 0.0
		var lick: float = [0.0, 0.10, 0.02, 0.16, 0.0, 0.07][(i + drawn * 2) % 6] if i < n else 0.0
		left.append(Vector2(-w * 0.86, y))
		right.append(Vector2(w, y))
		edge.append(Vector2(w + lick, y + lick * 2.0))
		behind.append(Vector2(w * 0.52, y))
		gouge.append(Vector3(w * 0.10 - 0.05, y, 0.13))
	_blade(s.dark, left, right, 0.10, INK)
	for i in n:
		s.trim.quad(Vector3(behind[i].x, behind[i].y, 0.11), Vector3(edge[i].x, edge[i].y, 0.11), Vector3(edge[i + 1].x, edge[i + 1].y, 0.11), Vector3(behind[i + 1].x, behind[i + 1].y, 0.11), FOE, Vector3(0, behind[i].y, -9))
	var outs := []
	for i in gouge.size():
		outs.append(Vector3.BACK)
	gouge.reverse()
	Knife.sliver(s.trim, gouge.slice(1, 12), outs.slice(1, 12), 0.22, BONE, 0.01)
	for c: Array in [[1.1, 2.3, 0.10], [2.8, 3.4, 0.07], [4.2, 6.0, 0.11], [6.6, 7.2, 0.06]]:
		_cut(s, Vector2(-0.32, c[1]), Vector2(-0.34, c[0]), c[2], 0.12)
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


const HANG := [[-1.9, 0.02], [-1.1, 0.22], [-0.2, 0.42], [0.8, 0.62], [1.9, 0.80], [3.0, 0.96], [4.0, 1.12], [4.7, 1.32], [5.2, 1.46], [5.55, 1.24], [5.85, 0.60]]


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
	# The light licks up the robe from its point: one family, five lengths.
	for c: Array in [[-1.0, 0.10, 3.9, -0.30, 0.30, 0.16], [0.4, 0.62, 3.0, 0.48, 0.19, 0.12], [1.4, -0.72, 3.2, -0.80, 0.13, 0.0]]:
		var path := []
		var outs := []
		for i in 9:
			var t := i / 8.0
			path.append(on.call(lerpf(c[0], c[2], t), lerpf(c[1], c[3], t) + c[5] * sin(t * PI), 0.07))
			outs.append(Vector3.BACK)
		Knife.sliver(s.trim, path, outs, c[4], BONE, 0.02)
	# A yoke of cloth over the shoulders, dagged.
	var chest := f.at(5.35)
	for side: float in [-1.0, 1.0]:
		var wing := [Vector2(0.0, 0.36), Vector2(side * 1.0, 0.42), Vector2(side * 1.68, -0.02), Vector2(side * 1.52, -0.80), Vector2(side * 1.06, -0.46), Vector2(side * 0.62, -1.30), Vector2(side * 0.34, -0.80), Vector2(0.0, -1.0)]
		var moved := []
		for p: Vector2 in wing:
			moved.append(p + Vector2(chest.x, chest.y))
		_plate(s.dark, moved, Vector2(chest.x + side * 0.6, chest.y - 0.1), 0.18, DARK, chest.z + 0.60)
		_cut(s, Vector2(chest.x + side * 0.5, chest.y + 0.30), Vector2(chest.x + side * 1.5, chest.y - 0.14), 0.20 if side < 0.0 else 0.12, chest.z + 0.82, BONE, Vector2(0, 0.14))
	for side: float in [-1.0, 1.0]:
		var shoulder := f.at(5.45) + Vector3(side * 1.05, 0.0, 0.1)
		_limb(s, shoulder, shoulder - Vector3(side * 0.17, -0.06, 0.05) + Vector3(pose["left" if side > 0.0 else "right"]), side)
	# The hood it wears behind the mask.
	var head := f.at(5.95) + Vector3(0, 0.55, 0.0)
	Knife.loft(s.dark, [[head + Vector3(0, -1.25, 0), Vector3.RIGHT, Vector3.BACK, 0.60, 0.40], [head + Vector3(0, -0.6, 0), Vector3.RIGHT, Vector3.BACK, 1.12, 0.5], [head + Vector3(0.02, 0.25, -0.05), Vector3.RIGHT, Vector3.BACK, 1.34, 0.5], [head + Vector3(0.05, 1.10, -0.1), Vector3.RIGHT, Vector3.BACK, 1.06, 0.45], [head + Vector3(0.16, 1.85, -0.1), Vector3.RIGHT, Vector3.BACK, 0.50, 0.3], [head + Vector3(0.50, 2.55, -0.1), Vector3.RIGHT, Vector3.BACK, 0.02, 0.02]], INK, 12)
	_cut(s, Vector2(head.x - 0.98, head.y + 0.95), Vector2(head.x + 0.28, head.y + 2.15), 0.20, head.z + 0.44, BONE, Vector2(-0.10, 0.10))
	return s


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
	# One strip hangs from the cuff.
	var strip := wrist + Vector3(side * 0.10, -0.45, 0.05)
	s.dark.tube([strip + Vector3(0, 0.4, 0), strip + Vector3(0, -0.2, 0), strip + Vector3(side * 0.16, -1.2, 0)], [0.30, 0.22, 0.02], INK, 6)
	Knife.nick(s.trim, from.lerp(elbow, 0.1) + Vector3(0, 0.28, 0.36), wrist + Vector3(0, 0.10, 0.44), Vector3.BACK, 0.16, BONE, Vector3(side * 0.12, 0.05, 0))
	var across := along.cross(Vector3.BACK).normalized()
	s.pale.tube([wrist - along * 0.1, wrist + along * 0.16, hand + along * 0.10], [0.14, 0.25, 0.20], BONE, 7)
	for k in 4:
		var f := -0.24 + 0.16 * k
		var root := hand + along * 0.08 + across * f
		var long: float = [0.34, 0.52, 0.46, 0.30][k]
		s.pale.tube([root, root + along * long * 0.6 + across * f * 0.3, root + along * long + across * f * 0.2], [0.10, 0.085, 0.03], BONE, 5)


## Where the mask hangs in a pose.
static func head_at(key: String) -> Vector3:
	var pose: Dictionary = POSES[key if POSES.has(key) else "hover0"]
	var f := Frame.new(pose)
	return f.at(5.95) + Vector3(0.0, 0.62, 0.72)


## The mask: 0 its lids are down, 1 it looks, 2 it has slipped and split, and there
## is nothing behind it.
static func mask(kind: int) -> Cut:
	var s := Cut.new()
	s.throws = false
	var outline := []
	for p: Array in [[0.0, 1.22], [0.40, 1.14], [0.70, 0.82], [0.80, 0.36], [0.74, -0.12], [0.60, -0.58], [0.36, -1.02], [0.06, -1.28], [-0.26, -1.10], [-0.54, -0.66], [-0.70, -0.16], [-0.76, 0.34], [-0.66, 0.84], [-0.36, 1.16]]:
		outline.append(Vector2(p[0], p[1]))
	if kind == 2:
		# A third of it is gone.
		outline = []
		for p: Array in [[-0.02, 1.20], [0.10, 0.92], [0.02, 0.70], [0.20, 0.42], [0.08, 0.20], [0.30, -0.06], [0.22, -0.34], [0.46, -0.50], [0.38, -0.98], [0.06, -1.28], [-0.26, -1.10], [-0.54, -0.66], [-0.70, -0.16], [-0.76, 0.34], [-0.66, 0.84], [-0.36, 1.16]]:
			outline.append(Vector2(p[0], p[1]))
	_plate(s.pale, outline, Vector2(-0.12 if kind == 2 else 0.0, 0.0), 0.28, BONE)
	var z := 0.31
	# Brows and nose are one cut; the mouth is shut.
	_cut(s, Vector2(0.06, 0.46), Vector2(-0.64, 0.40), 0.12, z, INK, Vector2(0, 0.22))
	_cut(s, Vector2(-0.03, 0.50), Vector2(0.10, -0.36), 0.13, z + 0.02, INK, Vector2(-0.05, 0))
	_cut(s, Vector2(-0.24, -0.72), Vector2(0.20, -0.70), 0.10, z, INK, Vector2(0, -0.06))
	if kind != 2:
		_cut(s, Vector2(0.10, 0.44), Vector2(0.64, 0.44), 0.10, z, INK, Vector2(0, 0.20))
	for side: float in [-1.0, 1.0]:
		if kind == 2 and side > 0.0:
			continue
		var c := Vector2(side * 0.37 - 0.02, 0.10)
		if kind == 1:
			var socket := []
			for k in 10:
				var a := TAU * k / 10
				socket.append(c + Vector2(cos(a) * 0.27, sin(a) * 0.20 - 0.04 * cos(a) * side))
			_plate(s.trim, socket, c, 0.0, INK, z)
			var iris := []
			for k in 7:
				var a := TAU * k / 7
				iris.append(c + Vector2(cos(a), sin(a)) * 0.135)
			_plate(s.trim, iris, c, 0.0, FOE, z + 0.03)
			_cut(s, c + Vector2(-0.02, -0.06), c + Vector2(0.02, 0.09), 0.08, z + 0.05, INK)
		else:
			# A lid, full and heavy, and what has run from under it.
			_cut(s, c + Vector2(-0.27, 0.06), c + Vector2(0.27, 0.06), 0.15, z, INK, Vector2(0, -0.16))
	# The shaded cheek, hatched by hand.
	if kind != 2:
		for c: Array in [[0.74, 0.22, 0.46, 0.02, 0.08], [0.72, 0.0, 0.34, -0.22, 0.10], [0.66, -0.24, 0.40, -0.42, 0.07], [0.60, -0.48, 0.26, -0.62, 0.09], [0.48, -0.74, 0.22, -0.88, 0.06]]:
			_cut(s, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], z - 0.10, INK)
		# It has cracked once already.
		_cut(s, Vector2(-0.30, 1.14), Vector2(-0.46, 0.62), 0.09, z - 0.02, INK, Vector2(0.08, 0))
	else:
		for c: Array in [[0.0, 0.70, -0.34, 0.92, 0.10], [0.08, 0.20, -0.22, -0.02, 0.10], [0.22, -0.34, -0.16, -0.40, 0.08]]:
			_cut(s, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], z - 0.04, INK)
		# In the hole: three small things that look.
		for e: Array in [[0.46, 0.36, 0.13], [0.62, 0.02, 0.09], [0.50, -0.22, 0.06]]:
			var dots := []
			for k in 7:
				var a := TAU * k / 7
				dots.append(Vector2(e[0] + cos(a) * e[2], e[1] + sin(a) * e[2] * 0.7))
			_plate(s.trim, dots, Vector2(e[0], e[1]), 0.0, FOE, 0.02)
	return s


# ------------------------------------------------------------------ its poses
const POSES := {
	"hover0": {"right": Vector3(0.45, -0.95, 0.75), "left": Vector3(-0.45, -0.95, 0.75), "flare": 0.10},
	"hover1": {"right": Vector3(0.45, -0.90, 0.75), "left": Vector3(-0.45, -0.90, 0.75), "flare": -0.10},
	"raise": {"right": Vector3(0.55, 1.50, 0.6), "left": Vector3(-0.95, 1.75, 0.6), "lean": 0.12, "flare": 0.5},
	"right": {"right": Vector3(-1.95, 0.25, 0.4), "left": Vector3(0.9, -0.95, 0.4), "lean": -0.34, "flare": -0.9},
	"left": {"right": Vector3(-0.9, -0.95, 0.4), "left": Vector3(1.95, 0.25, 0.4), "lean": 0.34, "flare": 0.9},
	"down": {"right": Vector3(0.45, -1.35, 0.95), "left": Vector3(-0.35, -1.25, 0.95), "bow": 0.36},
	"call": {"right": Vector3(-1.55, 1.15, 0.3), "left": Vector3(1.55, 1.15, 0.3), "flare": 0.0},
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
}


## Position of the grip in the baked drawing, in the same frame as the robe.
static func sword_hand(key: String) -> Vector3:
	var pose: Dictionary = POSES[key if POSES.has(key) else "hover0"]
	var side := 1.0 if key == "left" else -1.0
	var t := 5.45 / 5.8
	var chest := Vector3(float(pose.get("lean", 0.0)) * t * t * 2.2, 5.45 - float(pose.get("bow", 0.0)) * t * t * 0.9, 0.2)
	return chest + Vector3(side * 0.78, 0.12, 0.05) + Vector3(pose["left" if side > 0 else "right"])


static func list() -> Dictionary:
	var sets := {"pinion": pinion(), "pinionm": pinion(-1.0), "feather0": feather(0), "feather0m": feather(0, -1.0), "feather1": feather(1), "feather2": feather(2), "feather2m": feather(2, -1.0), "feather3": feather(3), "feather3m": feather(3, -1.0), "eye0": eye(0), "eye1": eye(1), "eye2": eye(2),
		"halo": halo(), "halo_l": halo_half(-1.0), "halo_r": halo_half(1.0), "sword0": sword(0), "sword1": sword(1), "mask0": mask(0), "mask1": mask(1), "mask2": mask(2)}
	for key: String in POSES:
		sets["angel_" + key] = body(POSES[key])
	return sets


const SLOTS := {"pinion": 10, "pinionm": 10, "feather0": 24, "feather0m": 24, "feather1": 40, "feather2": 12, "feather2m": 12, "feather3": 12, "feather3m": 12, "eye0": 4, "eye1": 4, "eye2": 4, "halo": 1, "halo_l": 1, "halo_r": 1, "sword0": 3, "sword1": 3, "mask0": 1, "mask1": 1, "mask2": 1}
