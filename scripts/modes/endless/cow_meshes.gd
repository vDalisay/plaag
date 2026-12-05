extends RefCounted
## The Siege Cow, cut after the Urus of Herberstein's woodcut (1556): a heavy
## ox, deep in the chest and the shoulder, the back running long to square hips,
## a dewlap hanging under the neck, long horns sweeping out, up and forward and
## ringed with cuts, curls on the brow, the ear out under the horn, a long face
## and a broad muzzle, a tail ending in a fringe, sturdy legs on cloven hooves.
## The hide is bone carried by line: the ribs hatched down the flank and closer
## on the barrel below them, contour strokes round the shoulder and the haunch,
## the belly line left pale. Two drawings: thrown, legs every way, turning end
## over end about the middle of her (cows.gd spins her); and dead on her back in
## her crater, legs stiff in the air, her head on its cheek, tongue out. +Z
## ahead, metres; cows.gd draws her 1.9 times larger.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const CUTS := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const INK := Knife.INK
const RED := Knife.RED
const RIM := 0.05
## How far a stroke lies off the hide.
const LIFT := 0.012

## The middle line of her, rump to brisket, and how wide and deep she is there.
const SPINE := [Vector3(0, 0.26, -1.36), Vector3(0, 0.20, -1.20), Vector3(0, 0.10, -0.78), Vector3(0, 0.03, -0.18), Vector3(0, 0.05, 0.40), Vector3(0, 0.13, 0.84), Vector3(0, 0.12, 1.10)]
const GIRTH := [Vector2(0.26, 0.30), Vector2(0.48, 0.54), Vector2(0.55, 0.60), Vector2(0.60, 0.66), Vector2(0.60, 0.70), Vector2(0.50, 0.66), Vector2(0.28, 0.44)]

## The knife on her hide, each [u from, a from, u to, a to, wide, bend in u]; `u`
## runs rump (0) to brisket (6), `a` round her from the spine (0) to the belly
## line (PI). The ribs hang down the flank from under the spine, sloping back;
## below them the barrel is cut close and short to the belly, which stays pale.
const RIBS := [[4.16, 0.70, 4.02, 1.62, 0.062, -0.04], [3.94, 0.58, 3.72, 1.98, 0.074, -0.07], [3.70, 0.78, 3.50, 1.76, 0.060, -0.05], [3.46, 0.62, 3.20, 2.20, 0.076, -0.08],
	[3.22, 0.84, 3.00, 1.84, 0.060, -0.06], [2.98, 0.60, 2.72, 2.24, 0.072, -0.08], [2.75, 0.80, 2.56, 1.70, 0.058, -0.05], [2.52, 0.66, 2.30, 2.04, 0.068, -0.07],
	[2.30, 0.86, 2.14, 1.58, 0.054, -0.04], [2.08, 0.74, 1.98, 1.30, 0.048, -0.03]]
const LOWER := [[4.24, 1.98, 4.14, 2.62, 0.054, 0.0], [4.06, 2.20, 3.97, 2.72, 0.046, 0.0], [3.86, 2.00, 3.75, 2.70, 0.060, 0.0], [3.68, 2.26, 3.60, 2.78, 0.046, 0.0],
	[3.50, 1.92, 3.38, 2.66, 0.062, 0.0], [3.33, 2.30, 3.26, 2.80, 0.044, 0.0], [3.14, 2.02, 3.03, 2.76, 0.058, 0.0], [2.96, 2.32, 2.88, 2.80, 0.046, 0.0],
	[2.78, 1.98, 2.67, 2.70, 0.058, 0.0], [2.60, 2.24, 2.52, 2.74, 0.046, 0.0], [2.42, 1.90, 2.31, 2.62, 0.056, 0.0], [2.24, 2.16, 2.16, 2.66, 0.044, 0.0],
	[2.07, 1.70, 1.98, 2.50, 0.052, 0.0], [1.91, 1.96, 1.85, 2.46, 0.042, 0.0]]
## Short strokes on the back where it turns, few: the top of her stays pale.
const BACK := [[4.86, 0.22, 4.80, 0.60, 0.046, 0.0], [3.84, 0.26, 3.79, 0.56, 0.042, 0.0], [2.90, 0.20, 2.86, 0.52, 0.044, 0.0], [1.86, 0.24, 1.84, 0.58, 0.044, 0.0], [1.10, 0.20, 1.09, 0.50, 0.040, 0.0]]
## The shoulder: a contour down its back edge, strokes close inside it, and the
## point of the shoulder and the brisket in front cut down to the chest.
const SHOULDER := [[4.30, 0.32, 4.46, 2.50, 0.078, -0.24], [4.36, 0.86, 4.64, 1.16, 0.052, 0.0], [4.39, 1.14, 4.70, 1.46, 0.056, 0.0], [4.42, 1.44, 4.74, 1.76, 0.052, 0.0],
	[4.44, 1.74, 4.76, 2.06, 0.050, 0.0], [4.46, 2.04, 4.72, 2.32, 0.044, 0.0], [5.22, 0.62, 5.38, 1.62, 0.052, 0.05], [5.02, 1.10, 5.14, 2.10, 0.048, 0.0],
	[5.42, 1.24, 5.56, 2.12, 0.044, 0.0], [5.20, 2.20, 5.06, 2.86, 0.054, 0.0], [5.56, 2.24, 5.44, 2.90, 0.048, 0.0], [4.92, 2.40, 4.84, 2.92, 0.044, 0.0]]
## The haunch: a contour round its front, strokes under the hip down the thigh.
const HAUNCH := [[1.52, 0.28, 1.90, 2.40, 0.078, 0.28], [1.30, 0.74, 1.38, 1.98, 0.060, 0.0], [1.08, 0.84, 1.14, 2.12, 0.056, 0.0], [0.86, 0.94, 0.92, 2.20, 0.058, 0.0],
	[0.63, 1.04, 0.70, 2.04, 0.052, 0.0], [0.40, 1.14, 0.46, 1.86, 0.046, 0.0], [1.40, 2.20, 1.62, 2.80, 0.050, 0.0]]
## The folds of the dewlap down the neck: [u from, a from, u to, a to, wide].
const FOLDS := [[0.30, 1.00, 0.56, 2.85, 0.056], [0.60, 1.25, 0.86, 2.98, 0.060], [0.90, 1.10, 1.10, 2.80, 0.052], [1.18, 1.30, 1.36, 2.92, 0.056],
	[1.46, 1.05, 1.60, 2.50, 0.048], [1.72, 1.20, 1.82, 2.20, 0.042]]
## Each drawing: `roll` and `lift` set her down (on her back, for lying); the
## hooves by leg (+X fore, -X fore, +X hind, -X hind), where they are or, lying,
## which way the leg stands; the poll of her head, where her face looks and the
## top of her skull; the bend of her neck; the tail from its root; which way
## the tongue falls.
const POSES := {
	"fall": {"roll": 0.0, "lift": 0.0,
		"hooves": [Vector3(0.58, 0.22, 1.88), Vector3(-0.46, -1.00, 0.18), Vector3(0.42, 0.78, -1.72), Vector3(-0.72, -1.10, -0.40)],
		"poll": Vector3(0.06, 0.92, 1.42), "look": Vector3(0.16, 0.52, 0.84), "top": Vector3(-0.10, 0.80, -0.50), "neck": Vector3(0.02, 0.18, 0.0),
		"tail": [Vector3(0.05, 0.30, -0.25), Vector3(0.20, 0.70, -0.30), Vector3(0.15, 1.05, -0.15), Vector3(-0.05, 1.25, 0.05)],
		"tongue": Vector3(-0.55, -0.65, 0.25)},
	"lying": {"roll": PI + 0.25, "lift": 0.70,
		"hooves": [Vector3(0.08, 1.0, 0.09), Vector3(-0.11, 1.0, 0.05), Vector3(0.06, 1.0, -0.09), Vector3(-0.04, 1.0, -0.12)],
		"poll": Vector3(0.40, 0.42, 1.56), "look": Vector3(0.30, -0.12, 0.95), "top": Vector3(-0.23, 0.95, 0.19), "neck": Vector3(0.14, -0.04, 0.0),
		"tail": [Vector3(0.14, -0.10, -0.30), Vector3(0.36, -0.15, -0.56), Vector3(0.62, -0.17, -0.70), Vector3(0.90, -0.17, -0.74)],
		"tongue": Vector3(-0.65, -0.69, 0.18)},
}


## Her drawing, inked: the hide and horns bone in an ink line and a bone hull,
## flat, so that the knife alone gives her tone; hooves and the fringe of her tail
## black in a bone line; the cuts flat.
static func mesh(ink: Node, name: String) -> ArrayMesh:
	var k := cut(name)
	var hide: ShaderMaterial = ink.ink(Color.WHITE, INK, RIM)
	hide.set_shader_parameter("flat_tones", true)
	(hide.next_pass as ShaderMaterial).next_pass = ink.rim(BONE, RIM * 2.4)
	var black: ShaderMaterial = ink.ink(Color(0.5, 0.5, 0.5), BONE, RIM)
	black.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = CUTS
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([black, hide, cuts])


## A broad flat back, a hump of muscle over the shoulder, the barrel sagging
## behind the girth, square at the hips.
static func _wave(u: float, a: float) -> float:
	var up := maxf(0.0, cos(a))
	var down := maxf(0.0, -cos(a))
	var hump := 0.13 * up * up * up * clampf(1.0 - absf(u - 4.7) * 1.1, 0.0, 1.0)
	var sag := 0.10 * down * clampf(1.0 - absf(u - 3.0) * 0.6, 0.0, 1.0)
	var square := 0.08 * absf(sin(2.0 * a)) * clampf(1.6 - u, 0.0, 1.0)
	return 1.0 - 0.07 * up + hump + sag + square


## The neck: thick, with the dewlap hanging under it as a keel.
static func _dewlap(u: float, a: float) -> float:
	var down := maxf(0.0, -cos(a))
	return 1.0 + 0.42 * down * down * clampf(1.5 - absf(u - 1.0), 0.0, 1.0)


## A knife stroke lying on a hide from (u, a) to (u, a): blunt where it springs,
## fattest a third of the way along, gone at its end; `wide` across at its
## fattest; `bend` pushes its middle along the hide, `curl` round it.
static func _stroke(k: Knife, h: Knife.Hide, from: Vector2, to: Vector2, wide: float, bend := 0.0, curl := 0.0, ink := INK) -> void:
	var n := 4 if h.at(from.x, from.y).distance_to(h.at(to.x, to.y)) > 0.34 else 3
	var pts: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for i in n + 1:
		var t := i / float(n)
		var p := from.lerp(to, t)
		p.x += bend * sin(t * PI)
		p.y += curl * sin(t * PI)
		pts.append(h.at(p.x, p.y, LIFT))
		outs.append(h.out(p.x, p.y))
	_ribbon(k, pts, outs, wide, ink)


## A stroke through points, each with the way out of the surface under it.
static func _ribbon(k: Knife, pts: Array[Vector3], outs: Array[Vector3], wide: float, ink: Color) -> void:
	var n := pts.size() - 1
	var last: Array[Vector3] = []
	for i in n + 1:
		var t := i / float(n)
		var along := pts[mini(i + 1, n)] - pts[maxi(i - 1, 0)]
		var across := outs[i].cross(along).normalized()
		var w := wide * 0.5 * sin(PI * (0.18 + 0.82 * t)) * (1.2 - 0.6 * t)
		if i == n:
			k.marks.tri(last[0], last[1], pts[i], ink, pts[i] - outs[i])
			break
		var now: Array[Vector3] = [pts[i] - across * w, pts[i] + across * w]
		if i:
			k.marks.quad(last[0], now[0], now[1], last[1], ink, pts[i] - outs[i])
		last = now


## A stroke on a curve in the air or on a surface that faces `face`.
static func _slash(k: Knife, points: Array, wide: float, face: Vector3, ink := INK) -> void:
	var pts: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for p: Vector3 in points:
		pts.append(p)
		outs.append(face)
	_ribbon(k, pts, outs, wide, ink)


## A tube that changes ink between rings: `inks[i]` from ring i to ring i + 1.
static func _ringed(b: Knife.Block, path: Array[Vector3], widths: Array[float], inks: Array[Color], sides: int) -> void:
	var last: Array[Vector3] = []
	for i in path.size():
		var along := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
		var up := side.cross(along)
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * k / sides
			ring.append(path[i] + (side * cos(a) + up * sin(a)) * widths[i])
		if i:
			for k in sides:
				b.quad(last[k], ring[k], ring[(k + 1) % sides], last[(k + 1) % sides], inks[i - 1], (path[i] + path[i - 1]) * 0.5)
		last = ring


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body := Transform3D(Basis(Vector3.BACK, float(p.roll)), Vector3.UP * float(p.lift))
	var line := []
	for v: Vector3 in SPINE:
		line.append(body * v)
	var h := Knife.Hide.new(line, GIRTH, 0.0, 2, _wave, body.basis * Vector3.UP)
	k.skin(k.pale, h, 14, BONE)
	_hatch(k, h)
	_legs(k, h, p, body)
	_tail(k, h.at(0.12, 0.18), p)
	_head(k, p, body)
	return k


## Ribs, barrel, shoulder and haunch on both flanks, the far one cut a little
## differently from the near one.
static func _hatch(k: Knife, h: Knife.Hide) -> void:
	for s: float in [1.0, -1.0]:
		var du := 0.0 if s > 0.0 else 0.07
		var stretch := 1.0 if s > 0.0 else 0.92
		for list: Array in [RIBS, LOWER, BACK]:
			for r: Array in list:
				var a0 := float(r[1])
				_stroke(k, h, Vector2(float(r[0]) + du, s * a0), Vector2(float(r[2]) + du, s * (a0 + (float(r[3]) - a0) * stretch)), float(r[4]), float(r[5]))
		for list: Array in [SHOULDER, HAUNCH]:
			for r: Array in list:
				_stroke(k, h, Vector2(float(r[0]) + du * 0.5, s * float(r[1])), Vector2(float(r[2]) + du * 0.5, s * float(r[3])), float(r[4]), float(r[5]))


## Sturdy legs, stiff: forearm, knee, cannon, the fetlock and its dewclaws, and
## a cloven hoof.
static func _legs(k: Knife, h: Knife.Hide, p: Dictionary, body: Transform3D) -> void:
	var hooves: Array = p.hooves
	var ahead := body.basis * Vector3.BACK
	var lying := float(p.lift) > 0.0
	for end in 2:
		for s: float in [-1.0, 1.0]:
			var joint := h.at(4.50 if end == 0 else 1.55, s * (PI - (0.60 if end == 0 else 0.72)), -0.14)
			var side := 1.0 if joint.x >= 0.0 else -1.0
			var spot: Vector3 = hooves[end * 2 + (0 if side > 0.0 else 1)]
			var hoof := joint + spot.normalized() * 1.02 if lying else spot
			var reach := joint.distance_to(hoof)
			# The knee a little forward on a foreleg; the hock well back on a hind leg.
			var bone := 0.52 if end == 0 else 0.555
			var knee := Knife.joint(joint, hoof, reach * bone, reach * bone, ahead * (1.0 if end == 0 else -1.0) + Vector3.UP * 0.01)
			var dir := (hoof - knee).normalized()
			var lock := hoof - dir * 0.16
			k.pale.tube([joint, joint.lerp(knee, 0.5), knee, knee.lerp(lock, 0.5), lock, hoof - dir * 0.02], [0.16, 0.12, 0.092, 0.072, 0.084, 0.07], BONE, 6)
			var across := dir.cross(ahead).normalized()
			if across.length_squared() < 0.5:
				across = dir.cross(Vector3.UP).normalized()
			var front := across.cross(dir).normalized()
			# The sinew down the back of the leg, and the back of the forearm or gaskin.
			var upper := (knee - joint).normalized()
			var behind := (-front - upper * (-front).dot(upper)).normalized()
			_slash(k, [knee + dir * 0.06 - front * 0.088, knee.lerp(lock, 0.5) - front * 0.084, lock - dir * 0.03 - front * 0.094], 0.05, -front)
			_slash(k, [joint.lerp(knee, 0.22) + behind * 0.15, joint.lerp(knee, 0.55) + behind * 0.13, knee - upper * 0.04 + behind * 0.10], 0.054, behind)
			_hoof(k, hoof, dir, front, across)
			for c: float in [-1.0, 1.0]:
				var claw := lock - front * 0.07 + across * c * 0.04
				k.dark.tube([claw, claw - front * 0.05 + dir * 0.03], [0.024, 0.006], INK, 3)


## A cloven hoof: a black wall from a round crown to a sole in two claws, the
## cleft open at the toe; the sole bone, the cleft cut through it.
static func _hoof(k: Knife, hoof: Vector3, dir: Vector3, front: Vector3, across: Vector3) -> void:
	var crown := hoof - dir * 0.03
	var sole := hoof + dir * 0.12
	var claws: Array[Vector2] = [Vector2(0.03, 0.0), Vector2(0.112, 0.034), Vector2(0.05, 0.088), Vector2(-0.045, 0.074), Vector2(-0.062, 0.0), Vector2(-0.045, -0.074), Vector2(0.05, -0.088), Vector2(0.112, -0.034)]
	var top: Array[Vector3] = []
	var low: Array[Vector3] = []
	for i in claws.size():
		var a := TAU * i / claws.size()
		top.append(crown + (front * cos(a) + across * sin(a)) * 0.074)
		low.append(sole + front * claws[i].x + across * claws[i].y)
	var heart := sole - dir * 0.3 - front * 0.005
	for i in claws.size():
		var n := (i + 1) % claws.size()
		var edge := claws[n] - claws[i]
		var out := front * edge.y - across * edge.x
		k.dark.quad(top[i], low[i], low[n], top[n], INK, (low[i] + low[n] + top[i] + top[n]) * 0.25 - out * 0.4)
		k.pale.tri(sole - front * 0.005, low[i], low[n], BONE, heart)
	_slash(k, [sole + front * 0.04 + dir * 0.004, sole - front * 0.005 + dir * 0.005, sole - front * 0.056 + dir * 0.004], 0.03, dir)


## A long tail and the black fringe at the end of it.
static func _tail(k: Knife, root: Vector3, p: Dictionary) -> void:
	var points := [root]
	for at: Vector3 in p.tail:
		points.append(root + at)
	var path := Knife.curve(points, 2)
	k.pale.tube(path, Knife.taper(0.062, 0.028, path.size()), BONE, 5)
	var end: Vector3 = points[-1]
	var dir: Vector3 = (end - (points[-2] as Vector3)).normalized()
	var across := dir.cross(Vector3.UP).normalized()
	if across.length_squared() < 0.5:
		across = Vector3.RIGHT
	var up := across.cross(dir)
	# Strands of unequal length, fanned, two of them crossing.
	k.dark.tube([end - dir * 0.08, end + dir * 0.04, end + dir * 0.14], [0.034, 0.06, 0.05], INK, 5)
	for f: Array in [[0.0, 0.0, 0.42], [0.05, 0.03, 0.30], [-0.06, 0.02, 0.36], [0.10, -0.04, 0.24], [-0.04, -0.05, 0.44], [0.03, 0.06, 0.20], [-0.11, 0.0, 0.27]]:
		var from := end + dir * 0.06 + across * float(f[0]) * 0.3
		var tip := end + dir * float(f[2]) + across * float(f[0]) * 1.8 + up * float(f[1]) * 2.0
		k.dark.tube([from, from.lerp(tip, 0.5) + across * float(f[1]) * 0.8, tip], [0.036, 0.024, 0.005], INK, 3)


static func _head(k: Knife, p: Dictionary, body: Transform3D) -> void:
	var poll: Vector3 = p.poll
	var look: Vector3 = (p.look as Vector3).normalized()
	var left := (p.top as Vector3).cross(look).normalized()
	var top := look.cross(left).normalized()
	# The neck, short and thick out of the chest, the dewlap a keel under it with
	# its folds cut across it.
	var root := body * Vector3(0, 0.16, 0.80)
	var nape := poll - look * 0.10 - top * 0.10
	var bend: Vector3 = p.neck
	var neck := Knife.Hide.new([root, root.lerp(nape, 0.5) + bend, nape], [Vector2(0.36, 0.42), Vector2(0.27, 0.32), Vector2(0.19, 0.21)], 0.0, 3, _dewlap, body.basis * Vector3.UP)
	k.skin(k.pale, neck, 12, BONE)
	for s: float in [1.0, -1.0]:
		for f: Array in FOLDS:
			_stroke(k, neck, Vector2(float(f[0]), s * float(f[1])), Vector2(float(f[2]), s * float(f[3])), float(f[4]), -0.08)
	# The skull: long, deep in the cheek and the jaw, broad at the muzzle.
	var skull := Knife.Hide.new([poll - look * 0.08 - top * 0.02, poll + look * 0.10 - top * 0.07, poll + look * 0.30 - top * 0.07, poll + look * 0.48 - top * 0.05, poll + look * 0.62 - top * 0.04, poll + look * 0.71 - top * 0.05],
		[Vector2(0.20, 0.14), Vector2(0.24, 0.22), Vector2(0.19, 0.24), Vector2(0.15, 0.18), Vector2(0.16, 0.17), Vector2(0.12, 0.12)], 0.0, 2, Callable(), top)
	k.skin(k.pale, skull, 10, BONE)
	# Cut on the skull by place: `u` from the poll (0) by the eyes (1) to the end
	# of the nose (5), `a` round from the face (0) to the jaw (PI).
	for s: float in [1.0, -1.0]:
		var side := left * s
		# The heavy brow, and the eye shut black under it.
		_stroke(k, skull, Vector2(0.80, s * 0.70), Vector2(1.52, s * 0.78), 0.060, 0.0, s * -0.16)
		_stroke(k, skull, Vector2(0.96, s * 0.92), Vector2(1.42, s * 0.96), 0.082, 0.0, s * 0.05)
		# Lines down the long face to the muzzle, the cheek, the jaw and the shade under it.
		_stroke(k, skull, Vector2(1.60, s * 0.52), Vector2(3.20, s * 0.44), 0.044, 0.0, s * 0.10)
		_stroke(k, skull, Vector2(0.65, s * 1.95), Vector2(2.70, s * 1.80), 0.052, 0.0, s * -0.12)
		for j: Array in [[1.15, 2.12, 1.32, 2.68, 0.050], [1.62, 2.22, 1.76, 2.74, 0.046], [2.10, 2.10, 2.22, 2.56, 0.040]]:
			_stroke(k, skull, Vector2(float(j[0]), s * float(j[1])), Vector2(float(j[2]), s * float(j[3])), float(j[4]))
		# The open nostril, and the mouth round the end of the muzzle.
		_stroke(k, skull, Vector2(4.40, s * 0.30), Vector2(4.92, s * 0.76), 0.066, 0.0, s * 0.18)
		_stroke(k, skull, Vector2(4.98, s * 2.30), Vector2(3.65, s * 1.95), 0.048, 0.0, s * -0.10)
		# Horns out, up and forward, ringed from the root, black at the point.
		var base := poll - look * 0.04 + top * 0.09 + side * 0.13
		var horn := Knife.curve([base, base + side * 0.20 - look * 0.06, base + side * 0.38 + top * 0.05 - look * 0.03, base + side * 0.50 + top * 0.17 + look * 0.06, base + side * 0.50 + top * 0.33 + look * 0.14, base + side * 0.42 + top * 0.46 + look * 0.21], 3)
		_horn(k, horn)
		# The ear, out sideways under the horn.
		var ear := poll - look * 0.02 - top * 0.05 + side * 0.17
		var out := (side * 0.85 - look * 0.30 - top * 0.25).normalized()
		k.strap(k.pale, [ear, ear + out * 0.13, ear + out * 0.27], [0.05, 0.085, 0.02], 0.035, top, BONE)
		_slash(k, [ear + out * 0.05 + top * 0.022, ear + out * 0.14 + top * 0.024, ear + out * 0.23 + top * 0.02], 0.03, top)
	# The curly forelock between the horns: hooks every way, close together.
	for c: Array in [[0.10, 0.05, 0.42, 0.30, 0.24], [0.25, -0.30, 0.56, -0.05, -0.22], [0.05, -0.62, 0.36, -0.40, 0.20], [0.46, 0.36, 0.80, 0.58, -0.24],
			[0.55, -0.64, 0.88, -0.42, 0.22], [0.70, -0.05, 1.04, 0.18, 0.26], [0.02, 0.60, 0.32, 0.86, -0.20], [0.36, 0.70, 0.62, 0.98, 0.20]]:
		_stroke(k, skull, Vector2(float(c[0]), float(c[1])), Vector2(float(c[2]), float(c[3])), 0.052, 0.0, float(c[4]))
	# The tongue out of the corner of her mouth, red, falling.
	var mouth := poll + look * 0.58 - top * 0.15 - left * 0.08
	var loll: Vector3 = p.tongue
	var ground := 0.03 if float(p.lift) > 0.0 else -9.0
	var lick: Array[Vector3] = []
	for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var at := mouth + look * 0.07 * sin(t * PI) + loll * 0.40 * t
		at.y = maxf(at.y, ground)
		lick.append(at)
	k.marks.tube(lick, [0.05, 0.066, 0.062, 0.05, 0.022], RED, 5)


## A horn along a curve, thick to a point: rings cut round it from the root,
## closer together towards the point, the point itself black.
static func _horn(k: Knife, curve: Array) -> void:
	var lengths: Array[float] = [0.0]
	for i in range(1, curve.size()):
		lengths.append(lengths[-1] + (curve[i] as Vector3).distance_to(curve[i - 1]))
	var whole: float = lengths[-1]
	# Places along it as shares of its length; bands between each pair are ink.
	var stations: Array[float] = [0.0, 0.10, 0.14, 0.20, 0.24, 0.30, 0.335, 0.40, 0.432, 0.49, 0.52, 0.57, 0.595, 0.66, 0.80, 0.90, 1.0]
	var inks: Array[Color] = []
	var path: Array[Vector3] = []
	var widths: Array[float] = []
	for i in stations.size():
		var d := stations[i] * whole
		var j := 1
		while j < lengths.size() - 1 and lengths[j] < d:
			j += 1
		var t := clampf((d - lengths[j - 1]) / maxf(0.0001, lengths[j] - lengths[j - 1]), 0.0, 1.0)
		path.append((curve[j - 1] as Vector3).lerp(curve[j], t))
		widths.append(lerpf(0.078, 0.010, pow(stations[i], 1.2)))
		if i:
			var mid := (stations[i] + stations[i - 1]) * 0.5
			var band := i in [2, 4, 6, 8, 10, 12]
			inks.append(INK if band or mid > 0.80 else BONE)
	_ringed(k.pale, path, widths, inks, 5)
