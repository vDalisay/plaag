extends RefCounted
## The Siege Cow, cut with the Exterminators' knife (bosses/knife.gd): a dead
## milch cow, a barrel slung between hip bones and shoulders that stand up out of
## the hide, black patches cut ragged into the bone of it, a heavy horned head
## with its tongue out, an udder, a rope of a tail with a black switch, black
## hooves. Two drawings: thrown, legs every way, turning end over end about the
## middle of her (cows.gd spins her); and lying in her crater on her back, legs
## stiff in the air. +Z ahead, metres; cows.gd draws her 1.9 times larger.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const CUTS := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const RED := Knife.RED
const RIM := 0.06

## The middle line of her, rump to brisket, about the middle of her barrel, and
## how wide and deep she is at each place.
const SPINE := [Vector3(0, 0.30, -1.32), Vector3(0, 0.24, -1.14), Vector3(0, 0.18, -0.74), Vector3(0, 0.0, -0.12), Vector3(0, 0.04, 0.46), Vector3(0, 0.14, 0.86), Vector3(0, 0.06, 1.10)]
const GIRTH := [Vector2(0.10, 0.10), Vector2(0.34, 0.36), Vector2(0.54, 0.52), Vector2(0.66, 0.64), Vector2(0.58, 0.62), Vector2(0.42, 0.54), Vector2(0.28, 0.36)]
## Black on her: [u along her, a round her (0 her back, PI her belly), half long,
## half wide]. The belly is left bone, so that she reads lying on her back.
const PATCHES := [[2.2, 0.9, 1.25, 1.05], [3.4, 4.5, 1.05, 0.85], [0.9, 5.9, 0.7, 0.75], [4.9, 1.4, 0.65, 0.7], [5.3, 5.5, 0.55, 0.7], [3.0, 2.35, 0.95, 0.55], [1.7, 3.6, 0.6, 0.45]]

## Each drawing: `roll` and `lift` set her down (on her back, for lying);
## hooves by side (+X fore, -X fore, +X hind, -X hind) as [out, height, ahead]
## in the drawing; the head's place, look and top; the tail from its root.
const POSES := {
	"fall": {"roll": 0.0, "lift": 0.0, "hooves": [Vector3(0.96, -0.70, 1.20), Vector3(0.66, -1.06, 1.00), Vector3(0.88, -0.94, -1.12), Vector3(1.04, -0.58, -1.00)],
		"head": Vector3(0.05, 0.50, 1.50), "look": Vector3(0.2, 0.55, 1.0), "top": Vector3(-0.1, 1.0, -0.4),
		"tail": [Vector3(0.05, 0.22, -0.32), Vector3(0.12, 0.50, -0.55), Vector3(0.06, 0.78, -0.70), Vector3(-0.04, 0.94, -0.74)]},
	"lying": {"roll": PI + 0.15, "lift": 0.58, "hooves": [Vector3(0.92, 1.62, 1.55), Vector3(0.50, 1.50, 1.30), Vector3(0.95, 1.58, -1.50), Vector3(0.58, 1.40, -1.75)],
		"head": Vector3(0.62, 0.26, 1.52), "look": Vector3(0.45, -0.08, 1.0), "top": Vector3(1.0, 0.15, -0.25),
		"tail": [Vector3(0.12, -0.10, -0.30), Vector3(0.30, -0.22, -0.52), Vector3(0.50, -0.26, -0.70), Vector3(0.70, -0.27, -0.84)]},
}


## Her drawing, inked: the hide in bone and black inside an ink line and a bone
## hull, hooves and switch black in a bone line, the cuts flat.
static func mesh(ink: Node, name: String) -> ArrayMesh:
	var k := cut(name)
	var hide: ShaderMaterial = ink.ink(Color.WHITE, INK, RIM)
	(hide.next_pass as ShaderMaterial).next_pass = ink.rim(BONE, RIM * 2.4)
	var black: ShaderMaterial = ink.ink(Color(0.5, 0.5, 0.5), BONE, RIM)
	black.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = CUTS
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([black, hide, cuts])


## The barrel sags under her, and her back is flat.
static func _wave(u: float, a: float) -> float:
	var under := maxf(0.0, -cos(a))
	return (1.0 - 0.08 * maxf(0.0, cos(a))) + under * 0.2 * clampf(1.0 - absf(u - 2.7) * 0.7, 0.0, 1.0)


## A black patch lying on a hide about (u, a), r wide each way: a ragged blot
## with tongues torn out of its edge, printed flat over the bone; a sliver of
## bone cut back into the bigger ones.
static func _patch(k: Knife, h: Knife.Hide, c: Vector2, r: Vector2, seed: float) -> void:
	var n := 20
	var edge: Array[Vector2] = []
	for i in n:
		var t := TAU * i / n
		var reach := 1.0 + 0.2 * sin(t * 3.0 + seed) + 0.12 * sin(t * 7.0 + seed * 2.3)
		if (i + int(seed * 3.0)) % 7 == 0:
			reach += 0.42 + 0.1 * sin(seed + i)
		edge.append(c + Vector2(cos(t) * r.x, sin(t) * r.y) * reach)
	var heart := h.middle(clampf(c.x, 0.0, h.last))
	var mid := h.at(c.x, c.y, 0.016)
	for i in n:
		var j := (i + 1) % n
		var a0 := c.lerp(edge[i], 0.5)
		var a1 := c.lerp(edge[j], 0.5)
		k.marks.tri(mid, h.at(a0.x, a0.y, 0.016), h.at(a1.x, a1.y, 0.016), INK, heart)
		k.marks.quad(h.at(a0.x, a0.y, 0.016), h.at(a1.x, a1.y, 0.016), h.at(edge[j].x, edge[j].y, 0.016), h.at(edge[i].x, edge[i].y, 0.016), INK, heart)
	if r.x * r.y > 0.4:
		var into := Vector2(cos(1.7 + seed), sin(1.7 + seed))
		k.gouge(h, c + into * r * 1.1, c + into * r * 0.35, 0.04, BONE, 0.1, 0.03)

static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body := Transform3D(Basis(Vector3.BACK, float(p.roll)), Vector3.UP * float(p.lift))
	var line := []
	for v: Vector3 in SPINE:
		line.append(body * v)
	var h := Knife.Hide.new(line, GIRTH, 0.0, 4, _wave, body.basis * Vector3.UP)
	k.skin(k.pale, h, 16, BONE)
	for i in PATCHES.size():
		var patch: Array = PATCHES[i]
		_patch(k, h, Vector2(patch[0], patch[1]), Vector2(patch[2], patch[3]), i * 1.37)
	_marks(k, h, body)
	_legs(k, h, p, body)
	_tail(k, h.at(0.0, 0.0), p)
	_head(k, line[6], p, body)
	return k


## Hip bones and pins standing out of the hide; her ribs and the shadow under
## her barrel cut in black; the udder.
static func _marks(k: Knife, h: Knife.Hide, body: Transform3D) -> void:
	for s: float in [-1.0, 1.0]:
		for bone: Array in [[2.0, 0.95, 0.15, 0.10], [1.0, 0.5, 0.10, 0.07]]:
			var at := h.at(bone[0], s * float(bone[1]), -0.04)
			k.pale.tube([at, at + h.out(bone[0], s * float(bone[1])) * float(bone[2])], [bone[3], float(bone[3]) * 0.7], BONE, 6)
		for rib: Array in [[3.95, 1.25, 3.62, 2.0, 0.028], [3.6, 1.32, 3.3, 2.12, 0.026], [3.22, 1.48, 3.02, 1.92, 0.02]]:
			k.gouge(h, Vector2(rib[0], s * rib[1]), Vector2(rib[2], s * rib[3]), rib[4], INK, s * 0.08, 0.012)
		for stroke: Array in [[2.2, 2.38, 1.9, 2.8, 0.022], [2.62, 2.34, 2.36, 2.74, 0.02], [3.1, 2.42, 2.9, 2.70, 0.016]]:
			k.gouge(h, Vector2(stroke[0], s * stroke[1]), Vector2(stroke[2], s * stroke[3]), stroke[4], INK, 0.0, 0.012)
	var down := body.basis * Vector3.DOWN
	var ahead := body.basis * Vector3.BACK
	var side := body.basis * Vector3.RIGHT
	# The udder: a slack bag, heavier to one side, its teats every way.
	var bag := body * Vector3(0.03, -0.62, -0.66)
	k.pale.tube([bag - ahead * 0.26, bag - ahead * 0.10 + down * 0.06 + side * 0.03, bag + ahead * 0.08 + down * 0.08, bag + ahead * 0.22 + down * 0.02], [0.10, 0.20, 0.21, 0.11], LINEN, 9)
	# The teats lie back along the belly, every one its own way, so that from
	# above they are strokes and never a face.
	var teats := [[0.10, -0.10, 0.20, 0.35], [-0.09, -0.06, 0.15, -0.30], [0.11, 0.10, 0.13, 0.55], [-0.08, 0.13, 0.18, -0.50]]
	for teat: Array in teats:
		var root := bag + side * float(teat[0]) + ahead * float(teat[1]) + down * 0.19
		var way := (down * 0.45 - ahead * 0.85 + side * float(teat[3])).normalized()
		k.pale.tube([root, root + way * float(teat[2]) * 0.6 + down * 0.02, root + way * float(teat[2])], [0.045, 0.035, 0.02], LINEN, 5)


static func _legs(k: Knife, h: Knife.Hide, p: Dictionary, body: Transform3D) -> void:
	var hooves: Array = p.hooves
	var ahead := body.basis * Vector3.BACK
	for end in 2:
		for s: float in [-1.0, 1.0]:
			var joint := h.at(4.55 if end == 0 else 1.85, s * (PI - (0.70 if end == 0 else 0.75)), -0.15)
			var side := 1.0 if joint.x >= 0.0 else -1.0
			var spot: Vector3 = hooves[end * 2 + (0 if side > 0.0 else 1)]
			var hoof := Vector3(side * spot.x, spot.y, spot.z)
			var reach := joint.distance_to(hoof) * 0.52
			var knee := k.limb(k.pale, joint, hoof, Vector2(reach, reach), ahead * (1.0 if end == 0 else -1.0), [0.15, 0.12, 0.085, 0.075, 0.07], BONE, 7)
			var dir := (hoof - knee).normalized()
			# Black socks on two of them, then the cloven hoof.
			if (end == 0) == (side > 0.0):
				k.dark.tube([hoof - dir * 0.26, hoof - dir * 0.10, hoof], [0.078, 0.076, 0.075], INK, 6)
			var across := dir.cross(ahead).normalized()
			if across.length_squared() < 0.5:
				across = dir.cross(Vector3.UP).normalized()
			k.dark.tube([hoof - dir * 0.03, hoof + dir * 0.06, hoof + dir * 0.13], [0.088, 0.092, 0.06], INK, 6)
			k.sliver(hoof + dir * 0.02, hoof + dir * 0.15, 0.018, across.cross(dir).normalized(), BONE)


## A rope of a tail and the black switch at the end of it.
static func _tail(k: Knife, root: Vector3, p: Dictionary) -> void:
	var points := [root]
	for at: Vector3 in p.tail:
		points.append(root + at)
	k.whip(k.pale, points, 0.07, 0.035, BONE, 6)
	var end: Vector3 = points[-1]
	var dir: Vector3 = (end - (points[-2] as Vector3)).normalized()
	k.dark.tube([end - dir * 0.06, end + dir * 0.10, end + dir * 0.26], [0.06, 0.10, 0.015], INK, 6)
	var across := dir.cross(Vector3.UP).normalized()
	if across.length_squared() < 0.5:
		across = Vector3.RIGHT
	for t: Array in [[0.10, 0.22], [-0.12, 0.18], [0.04, 0.26]]:
		var from := end + dir * 0.06
		k.dark.tri(from - across * 0.05, from + across * 0.05, from + dir * float(t[1]) + across * float(t[0]), INK, end - dir)


static func _head(k: Knife, brisket: Vector3, p: Dictionary, body: Transform3D) -> void:
	var at: Vector3 = p.head
	var look: Vector3 = (p.look as Vector3).normalized()
	var left := (p.top as Vector3).cross(look).normalized()
	var top := look.cross(left).normalized()
	# A thick neck and the dewlap under it.
	var nape := at - look * 0.10 + top * 0.02
	var neck := Knife.Hide.new([brisket - (body.basis * Vector3.BACK) * 0.08, brisket.lerp(nape, 0.5) + top * 0.04, nape], [Vector2(0.30, 0.36), Vector2(0.25, 0.28), Vector2(0.20, 0.21)], 0.0, 2, Callable(), body.basis * Vector3.UP)
	k.skin(k.pale, neck, 10, BONE)
	_patch(k, neck, Vector2(1.15, 0.7), Vector2(0.55, 0.9), 2.0)
	k.rags(k.pale, neck, 0.8, [[PI, 0.55, 0.16], [PI + 0.4, 0.3, 0.11]], BONE, 0.1, body.basis * Vector3.DOWN)
	# The skull, long and heavy, a black patch over the right eye.
	var hh := Knife.Hide.new([at - look * 0.10, at + look * 0.05 + top * 0.03, at + look * 0.27 - top * 0.03, at + look * 0.46 - top * 0.09, at + look * 0.58 - top * 0.13],
		[Vector2(0.23, 0.20), Vector2(0.30, 0.24), Vector2(0.23, 0.19), Vector2(0.19, 0.15), Vector2(0.17, 0.13)], 0.0, 2, Callable(), top)
	k.skin(k.pale, hh, 10, BONE)
	_patch(k, hh, Vector2(1.35, -1.25), Vector2(0.75, 0.75), 4.0)
	var nose := at + look * 0.60 - top * 0.13
	k.pale.tube([nose - look * 0.05, nose + look * 0.04 - top * 0.01, nose + look * 0.10 - top * 0.03], [0.17, 0.18, 0.12], LINEN, 9)
	for s: float in [-1.0, 1.0]:
		var hole := nose + look * 0.11 + left * s * 0.07
		k.sliver(hole + top * 0.03, hole - top * 0.04 + left * s * 0.03, 0.022, look, INK)
	# The slack jaw and her tongue out of the side of it.
	var hinge := at + look * 0.14 - top * 0.13
	var chin := at + look * 0.56 - top * 0.27
	k.pale.tube([hinge, hinge.lerp(chin, 0.5), chin], [0.12, 0.095, 0.08], BONE, 7)
	var mouth := at + look * 0.50 - top * 0.20 + left * 0.08
	k.marks.tube([mouth, mouth + left * 0.12 - top * 0.07 + look * 0.04, mouth + left * 0.20 - top * 0.19 + look * 0.03], [0.06, 0.055, 0.024], RED, 6)
	# Dead eyes: a slit of black in the bone, and of bone in the black.
	k.gouge(hh, Vector2(1.45, 1.05), Vector2(1.15, 1.45), 0.03, INK, 0.0, 0.01)
	k.gouge(hh, Vector2(1.45, -1.05), Vector2(1.15, -1.45), 0.024, BONE, 0.0, 0.01)
	# Horns out and up, grey, black at the points; the left one broken off short.
	for s: float in [-1.0, 1.0]:
		var root := at + top * 0.16 + left * s * 0.20 - look * 0.03
		var horn := [root, root + left * s * 0.26 + top * 0.02 + look * 0.02, root + left * s * 0.48 + top * 0.14 + look * 0.12, root + left * s * 0.54 + top * 0.36 + look * 0.28]
		if s > 0.0:
			horn = [root, root + left * s * 0.26 + top * 0.02 + look * 0.02, root + left * s * 0.40 + top * 0.10 + look * 0.09]
		k.whip(k.pale, horn, 0.095, 0.04 if s > 0.0 else 0.03, GREY, 6)
		var last: Vector3 = horn[-1]
		var from: Vector3 = horn[-2]
		k.pale.tube([last.lerp(from, 0.35), last, last + (last - from).normalized() * (0.02 if s > 0.0 else 0.09)], [0.04, 0.03, 0.006], INK, 5)
		# The ears, flat out under the horns.
		var ear := at + left * s * 0.24 - look * 0.06 + top * 0.02
		var out := (left * s * 0.85 - top * 0.35 - look * 0.3).normalized()
		k.strap(k.pale, [ear, ear + out * 0.16, ear + out * 0.32], [0.06, 0.09, 0.015], 0.04, top, BONE)
		k.sliver(ear + out * 0.07 + top * 0.03, ear + out * 0.27 + top * 0.025, 0.02, top, INK)
