extends RefCounted
## The Hellmouth, cut as blocks: the beast's face of a painted doom, lying on its
## back in the street with its jaws to the sky. One mesh per pose of the jaws, an
## eye that rolls on its own, and the great teeth of the street that is a jaw.
## North of the mouth (-Z) is the upper lip, the snout, the eyes and the horns.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED

## How far the jaws stand open in each pose, shut first.
const OPEN := [0.0, 0.34, 0.70, 1.0]
const EYES := Vector3(1.18, 1.62, -2.12)    # the right one; the left is its mirror
const EYE := 0.62
const THROAT := Vector3(0, 0.35, 0.25)
const SIDES := 52


## The edge of the mouth. `a` runs from the right corner over the upper lip.
static func _lip(a: float, open: float) -> Vector3:
	var up := sin(a) >= 0.0
	var deep := lerpf(0.10, 1.42 if up else 2.35, open)
	return Vector3(cos(a) * lerpf(2.02, 2.16, open), 0.0, 0.30 + 0.14 * open - sin(a) * deep - 0.42 * cos(a) * cos(a) * lerpf(1.0, 0.35, open))


static func _edge(a: float, open: float) -> Vector3:
	var lump := 1.0 + 0.05 * sin(a * 5.0 + 1.0) + 0.03 * sin(a * 9.0)
	return Vector3(cos(a) * lerpf(2.75, 2.95, open) * lump, 0.0, -sin(a) * (3.15 if sin(a) >= 0.0 else lerpf(2.5, 3.55, open)) * lump)


static func _bump(p: Vector3, x: float, z: float, wide: float, deep: float) -> float:
	var dx := (p.x - x) / wide
	var dz := (p.z - z) / deep
	return exp(-(dx * dx + dz * dz))


## A place on the face: `u` 0 at the lip, 1 at the ground.
static func _face(a: float, u: float, open: float) -> Vector3:
	var p := _lip(a, open).lerp(_edge(a, open), u)
	var h := 0.92 + 0.42 * sin(minf(1.0, u / 0.16) * PI * 0.5)
	h -= 1.34 * smoothstep(0.34, 1.0, u)
	var snout := _lip(PI * 0.5, open).z - 0.42
	h += 0.72 * _bump(p, 0.0, snout, 0.72, 0.55)
	h += 0.30 * _bump(p, 0.50, snout + 0.06, 0.30, 0.34) + 0.30 * _bump(p, -0.50, snout + 0.06, 0.30, 0.34)
	for side: float in [-1.0, 1.0]:
		h += 0.46 * _bump(p, side * EYES.x, EYES.z, 0.75, 0.62)
		h += 0.34 * _bump(p, side * 2.05, 0.1, 0.5, 0.8)
	p.y = h
	return p


## A cut on the face: a sliver along `u`, wide in the middle or at its start.
static func _cut(b: RefCounted, a: float, from: float, to: float, width: float, open: float, ink: Color, bend := 0.0) -> void:
	var steps := 5
	var last: Array[Vector3] = []
	for i in steps + 1:
		var t := i / float(steps)
		var w := width * sin(PI * (0.12 + 0.86 * t)) * (1.15 - 0.5 * t)
		var u := lerpf(from, to, t)
		var at := a + bend * t * t
		var mid := _face(at, u, open)
		var across := (_face(at + 0.03, u, open) - _face(at - 0.03, u, open)).normalized()
		var row: Array[Vector3] = [mid - across * w + Vector3.UP * 0.05, mid + across * w + Vector3.UP * 0.05]
		if i:
			b.quad(last[0], row[0], row[1], last[1], ink, mid + Vector3.DOWN * 4.0)
		last = row


static func _tooth(b: RefCounted, root: Vector3, way: Vector3, hook: Vector3, size: float, wide: float) -> void:
	b.tube([root - way * size * 0.18, root + way * size * 0.18, root + way * size * 0.6 + hook * size * 0.10, root + way * size + hook * size * 0.34],
		[wide * 0.9, wide, wide * 0.58, 0.012], BONE, 5)


## The face with its jaws so far `open`.
static func maw(figures: Node, open: float) -> ArrayMesh:
	var flesh := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var teeth := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	# The head.
	var rows := [0.0, 0.06, 0.16, 0.28, 0.42, 0.56, 0.70, 0.84, 1.0]
	for k in SIDES:
		var a0 := TAU * k / SIDES
		var a1 := TAU * (k + 1) / SIDES
		for i in rows.size() - 1:
			var p := [_face(a0, rows[i], open), _face(a1, rows[i], open), _face(a1, rows[i + 1], open), _face(a0, rows[i + 1], open)]
			flesh.quad(p[0], p[1], p[2], p[3], INK if i != 2 or k % 4 else FUR, Vector3(0, -3.0, 0))
		var low0 := _face(a0, 1.0, open)
		var low1 := _face(a1, 1.0, open)
		flesh.quad(low0, low1, low1 + Vector3.DOWN * 1.4, low0 + Vector3.DOWN * 1.4, INK, Vector3.ZERO)
	# The gullet: red and ridged, then nothing.
	var well := _lip(PI * 0.5, open).lerp(_lip(PI * 1.5, open), 0.52)
	var last: Array[Vector3] = []
	for ring: Array in [[1.0, 0.92], [0.90, 0.74], [0.76, 0.62], [0.56, 0.54], [0.34, 0.50], [0.02, 0.48]]:
		var now: Array[Vector3] = []
		for k in SIDES:
			var p := well.lerp(_lip(TAU * k / SIDES, open), ring[0])
			p.y = ring[1]
			now.append(p)
		if last.size():
			for k in SIDES:
				var next := (k + 1) % SIDES
				var deep: float = ring[0]
				var ridge := k % 4 == 0 or (k % 4 == 1 and deep < 0.5)
				var ink := INK if deep < 0.34 or ridge else RED
				trim.quad(last[k], last[next], now[next], now[k], ink, well + Vector3.DOWN * 5.0)
		last = now
	# The gum, a bone line the knife left round the mouth.
	for k in SIDES:
		if k % 7 == 3:
			continue
		var a0 := TAU * k / SIDES
		var a1 := TAU * (k + 1) / SIDES
		trim.quad(_face(a0, 0.03, open) + Vector3.UP * 0.03, _face(a1, 0.03, open) + Vector3.UP * 0.03, _face(a1, 0.075, open) + Vector3.UP * 0.04, _face(a0, 0.075, open) + Vector3.UP * 0.04, BONE, Vector3(0, -5, 0))
	# Teeth: two fangs and a crooked row above, tusks and spikes below.
	var middle := Vector3(0, 0.95, well.z)
	for t: Array in [[14, 0.55, 0.15], [28, 0.72, 0.18], [46, 1.35, 0.27], [60, 0.62, 0.17], [73, 0.80, 0.20], [84, 0.95, 0.23],
			[97, 0.90, 0.22], [108, 0.74, 0.19], [121, 0.66, 0.17], [134, 1.42, 0.27], [152, 0.76, 0.18], [166, 0.50, 0.15]]:
		var a := deg_to_rad(t[0])
		var root := _lip(a, open) + Vector3.UP * 1.0
		var way := (middle - root)
		way.y = 0.0
		way.x *= 0.45
		_tooth(teeth, root - way.normalized() * 0.1, (way.normalized() + Vector3.UP * 0.34).normalized(), Vector3(0, -0.4, 0.5), t[1], t[2])
	for t: Array in [[196, 0.62, 0.17], [211, 0.90, 0.20], [226, 0.60, 0.16], [240, 0.78, 0.19], [254, 0.55, 0.16], [268, 0.70, 0.18], [283, 0.58, 0.16], [298, 0.84, 0.19], [314, 0.62, 0.17], [330, 0.95, 0.20], [345, 0.60, 0.16]]:
		var a := deg_to_rad(t[0])
		var root := _lip(a, open) + Vector3.UP * 0.98
		var way := (middle - root)
		way.y = 0.0
		way.x *= 0.35
		_tooth(teeth, root - way.normalized() * 0.1, (way.normalized() * 0.75 + Vector3.UP * 0.62).normalized(), Vector3(0, 0.3, -0.2), t[1], t[2])
	for side: float in [-1.0, 1.0]:
		var corner := _face(0.22 if side > 0.0 else PI - 0.22, 0.2, open)
		teeth.tube([corner + Vector3(0, -0.2, 0.2), corner + Vector3(side * 0.42, 0.45, 0.16), corner + Vector3(side * 0.62, 1.1, -0.35), corner + Vector3(side * 0.46, 1.7, -0.95)], [0.30, 0.33, 0.22, 0.015], BONE, 6)
		# Horns, ringed.
		var base := Vector3(side * 1.75, 1.05, -2.55)
		var horn := [base, base + Vector3(side * 0.62, 0.55, -0.30), base + Vector3(side * 1.25, 1.15, -0.25), base + Vector3(side * 1.60, 1.85, 0.25), base + Vector3(side * 1.45, 2.45, 0.85)]
		teeth.tube(horn, [0.46, 0.43, 0.34, 0.22, 0.015], LINEN, 7)
		for i in 6:
			var t := 0.25 + i * 0.5
			var s := int(t)
			var at: Vector3 = (horn[s] as Vector3).lerp(horn[s + 1], t - s)
			var along: Vector3 = ((horn[s + 1] as Vector3) - (horn[s] as Vector3)).normalized()
			var wide := lerpf(0.46, 0.20, t / 3.4) * 1.03
			trim.tube([at - along * 0.04, at + along * 0.04], [wide, wide], INK, 7)
		# Nostrils.
		var snout := Vector3(side * 0.46, 0, _lip(PI * 0.5, open).z - 0.34)
		snout.y = 0.92 + 0.42 + 0.72 * 0.75 + 0.30
		trim.gem(snout + Vector3(0, 0.02, 0.05), Vector3(side * 0.25, 0.75, 0.6).normalized(), 0.27, BONE)
		trim.gem(snout + Vector3(0, 0.10, 0.10), Vector3(side * 0.25, 0.75, 0.6).normalized(), 0.21, RED)
		trim.gem(snout + Vector3(side * 0.02, 0.16, 0.14), Vector3(side * 0.25, 0.75, 0.6).normalized(), 0.15, INK)
		# The socket the eye rolls in, and the brow that comes down over it.
		var eye := Vector3(side * EYES.x, EYES.y, EYES.z)
		flesh.tube([eye + Vector3(-side * 0.95, 0.10, 0.50), eye + Vector3(-side * 0.50, 0.52, 0.02), eye + Vector3(side * 0.10, 0.66, -0.36), eye + Vector3(side * 0.85, 0.50, -0.52), eye + Vector3(side * 1.45, 0.05, -0.30)],
			[0.10, 0.34, 0.36, 0.30, 0.06], INK, 6)
		for i in 5:
			var t := i / 4.0
			var from := eye + Vector3(lerpf(-0.45, 0.95, t) * side, 0.84 - 0.2 * t, lerpf(0.0, -0.55, t))
			trim.tube([from, from + Vector3(side * 0.16, 0.10, -0.42 - 0.1 * t)], [0.065, 0.012], BONE, 3)
		# Crow's feet and the fold of the cheek.
		for i in 3:
			var a := (0.30 + 0.16 * i) if side > 0.0 else PI - 0.30 - 0.16 * i
			_cut(trim, a, 0.46, 0.92 - 0.06 * i, 0.07, open, BONE, 0.10 * side)
	# Wrinkles out from the lips: the knife's light.
	for k in 34:
		var a := TAU * (k + 0.5) / 34.0 + rng.randf_range(-0.05, 0.05)
		var north := sin(a) > 0.35
		if north and absf(cos(a)) < 0.35 and k % 2:
			continue
		_cut(trim, a, 0.14 + rng.randf_range(0.0, 0.06), rng.randf_range(0.30, 0.52), rng.randf_range(0.035, 0.065), open, BONE, rng.randf_range(-0.08, 0.08))
	# The ridges of the snout.
	for i in 4:
		var z := _lip(PI * 0.5, open).z - 0.95 - 0.24 * i
		var y := _face(PI * 0.5, clampf(inverse_lerp(_lip(PI * 0.5, open).z, _edge(PI * 0.5, open).z, z), 0.0, 1.0), open).y + 0.06
		trim.tube([Vector3(-0.42 + 0.05 * i, y - 0.10, z + 0.12), Vector3(0, y + 0.02, z), Vector3(0.42 - 0.05 * i, y - 0.10, z + 0.12)], [0.015, 0.06, 0.015], BONE, 4)
	_mane(flesh, trim, rng, open)
	var mesh := ArrayMesh.new()
	flesh.commit(mesh, figures.ink(Color.WHITE, BONE, 0.085))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	teeth.commit(mesh, figures.ink(Color.WHITE, INK, 0.055))
	return mesh


## Hair like flames, all the way round, longest behind the brows.
static func _mane(flesh: RefCounted, trim: RefCounted, rng: RandomNumberGenerator, open: float) -> void:
	var locks := 30
	for k in locks:
		var a := TAU * (k + rng.randf_range(0.2, 0.8)) / locks
		var out := _edge(a, open)
		var dir := out.normalized()
		var side := Vector3(-dir.z, 0, dir.x) * (1.0 if cos(a) > 0.0 else -1.0)
		var north := maxf(0.0, sin(a))
		var long := (0.75 + 0.75 * north) * rng.randf_range(0.7, 1.3)
		if sin(a) < -0.5:
			long *= 0.8
		var lift := 0.15 + 0.85 * north
		var root := out * 0.84 + Vector3.UP * (0.42 + 0.15 * north)
		var path := [root, root + dir * long * 0.5 + side * long * 0.10 + Vector3.UP * lift * 0.28, root + dir * long * 0.95 + side * long * 0.38 + Vector3.UP * lift * 0.25, root + dir * long * 1.2 + side * long * 0.85 + Vector3.UP * lift * 0.05]
		flesh.tube(path, [0.40, 0.33, 0.18, 0.012], INK, 5)
		if k % 2 == 0:
			var cut := []
			for p: Vector3 in path:
				cut.append(p + Vector3.UP * 0.24 * (1.0 - cut.size() * 0.26))
			trim.tube([cut[0], cut[1], cut[2]], [0.02, 0.07, 0.015], BONE, 4)


## An eye, looking along +Y.
static func eye(figures: Node) -> ArrayMesh:
	var ball := Shrouds.Block.new()
	var iris := Shrouds.Block.new()
	_cap(ball, EYE, 0.0, PI, 14, BONE, Vector3.ZERO)
	# Bone with the blood standing in it.
	for k in 7:
		var a := TAU * k / 7.0 + 0.3
		var t0 := 1.75 + 0.2 * (k % 2)
		iris.tri(_on(EYE * 1.02, 0.78, a), _on(EYE * 1.02, t0, a + 0.10), _on(EYE * 1.02, t0, a - 0.10), RED, Vector3.ZERO)
	_cap(iris, EYE * 1.05, 0.0, 0.66, 12, RED, Vector3.ZERO)
	_cap(iris, EYE * 1.12, 0.0, 0.30, 9, INK, Vector3.ZERO)
	var mesh := ArrayMesh.new()
	ball.commit(mesh, figures.ink(Color.WHITE, INK, 0.07))
	iris.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


static func _on(r: float, down: float, a: float) -> Vector3:
	return Vector3(sin(down) * cos(a), cos(down), sin(down) * sin(a)) * r


static func _cap(b: RefCounted, r: float, from: float, to: float, sides: int, ink: Color, heart: Vector3) -> void:
	var rows := maxi(2, int((to - from) / 0.45))
	for i in rows:
		for k in sides:
			var t0 := lerpf(from, to, i / float(rows))
			var t1 := lerpf(from, to, (i + 1) / float(rows))
			var a0 := TAU * k / sides
			var a1 := TAU * (k + 1) / sides
			b.quad(_on(r, t0, a0), _on(r, t0, a1), _on(r, t1, a1), _on(r, t1, a0), ink, heart)


## A tooth of the street: taller than a door, hooked along -Z, in its gum.
static func fang(figures: Node) -> ArrayMesh:
	var tooth := Shrouds.Block.new()
	var gum := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	# A hooked fang like the face's own: no shoulder, one long curve to the point.
	var spine: Array[Vector3] = []
	var girth: Array[float] = []
	for i in 10:
		var t := i / 9.0
		spine.append(Vector3(0.55 * t * t, -0.3 + 5.2 * t - 0.5 * t * t, 0.50 * sin(PI * t) - 1.1 * t * t))
		girth.append(0.80 * pow(1.0 - t, 0.72) + 0.005)
	for i in 9:
		for k in 12:
			var a0 := TAU * k / 12.0
			var a1 := TAU * (k + 1) / 12.0
			var out0 := Vector3(sin(a0), 0, cos(a0))
			var out1 := Vector3(sin(a1), 0, cos(a1))
			tooth.quad(spine[i] + out0 * girth[i], spine[i] + out1 * girth[i], spine[i + 1] + out1 * girth[i + 1], spine[i + 1] + out0 * girth[i + 1], BONE, spine[i])
	# Cut lines up from the root, the long ones on its shaded side.
	for c: Array in [[0.95, 0.10, 0.92, 0.17], [0.60, 0.10, 0.62, 0.11], [0.25, 0.10, 0.40, 0.08], [-0.15, 0.10, 0.30, 0.06], [-0.6, 0.10, 0.44, 0.07]]:
		var last: Array[Vector3] = []
		for i in 7:
			var u := i / 6.0
			var t: float = lerpf(c[1], c[2], u)
			var at := t * 9.0
			var k := mini(8, int(at))
			var on := spine[k].lerp(spine[k + 1], at - k)
			var r := lerpf(girth[k], girth[k + 1], at - k) * 1.03
			var half: float = c[3] * (1.0 - u)
			var row: Array[Vector3] = []
			for d: float in [-half, half]:
				var ang: float = c[0] + d / maxf(0.25, r)
				row.append(on + Vector3(sin(ang) * r, 0, cos(ang) * r))
			if i:
				trim.quad(last[0], row[0], row[1], last[1], INK, on - Vector3.BACK * 3.0)
			last = row
	gum.tube([Vector3(0, -1.0, 0.0), Vector3(0, -0.2, 0.05), Vector3(0, 0.35, 0.08), Vector3(0, 0.62, 0.08)], [1.30, 1.34, 1.16, 0.80], INK, 12)
	# The gum, pulled up raw on the root.
	for k in 9:
		var a := TAU * (k + 0.3 * sin(k * 2.3)) / 9.0
		var out := Vector3(sin(a), 0, cos(a))
		var across := Vector3(out.z, 0, -out.x)
		var foot := out * 1.20 + Vector3(0, 0.42, 0.08)
		var top := out * 0.82 + Vector3(0, 1.10 + 0.22 * sin(k * 1.7), 0.16)
		trim.tri(foot - across * 0.30, foot + across * 0.30, top, RED, Vector3(0, -2, 0))
	var mesh := ArrayMesh.new()
	tooth.commit(mesh, figures.ink(Color.WHITE, INK, 0.10))
	gum.commit(mesh, figures.ink(Color.WHITE, BONE, 0.10))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


## One link of a tongue, a metre long down +Z: red meat with a black furrow in it.
static func lick(figures: Node) -> ArrayMesh:
	var meat := Shrouds.Block.new()
	for k in 10:
		var a0 := TAU * k / 10.0
		var a1 := TAU * (k + 1) / 10.0
		var out0 := Vector3(sin(a0), cos(a0) * 0.6, 0)
		var out1 := Vector3(sin(a1), cos(a1) * 0.6, 0)
		meat.quad(out0, out1, out1 + Vector3.BACK * 1.12, out0 + Vector3.BACK * 1.12, RED, Vector3(0, 0, 0.5))
	for side: float in [-1.0, 1.0]:
		meat.tri(Vector3(0.10 * side, 0.64, 0.1), Vector3(0.34 * side, 0.60, 0.16), Vector3(0.16 * side, 0.64, 0.85), INK, Vector3(0, -2, 0.5))
	var mesh := ArrayMesh.new()
	meat.commit(mesh, figures.ink(Color.WHITE, INK, 0.14))
	return mesh


## The street it came up through: cobbles prised out round the face, lying flat.
static func stones(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var dark := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for ring in 2:
		for k in 62:
			var a := TAU * (k + rng.randf_range(0.0, 0.8)) / 62.0
			var far := 1.0 + 0.16 * ring + rng.randf_range(-0.04, 0.08)
			var at := Vector3(cos(a) * 3.05 * far, 0, -sin(a) * (3.3 if sin(a) > 0.0 else 2.75) * far)
			var size := Vector3(rng.randf_range(0.34, 0.62), rng.randf_range(0.26, 0.42), rng.randf_range(0.32, 0.54)) * (0.74 - 0.16 * ring)
			var turn := Basis(Vector3.UP, a) * Basis(Vector3.BACK, rng.randf_range(0.3, 0.9) * (1.0 - 0.6 * ring)) * Basis(Vector3.UP, rng.randf_range(-0.7, 0.7))
			b.box(at + Vector3.UP * (0.34 - 0.22 * ring), size, turn, [LINEN, GREY, BONE, GREY][(k + ring) % 4])
	for k in 14:
		var a := TAU * (k + rng.randf_range(0.0, 0.9)) / 14.0
		var out := Vector3(cos(a), 0, -sin(a))
		var across := Vector3(-out.z, 0, out.x)
		var root := Vector3(cos(a) * 3.1, 0.05, -sin(a) * (3.3 if sin(a) > 0.0 else 2.85))
		var long := rng.randf_range(1.2, 2.4)
		var mid := root + out * long * 0.55 + across * rng.randf_range(-0.3, 0.3)
		dark.quad(root - across * 0.34, root + across * 0.34, mid + across * 0.16, mid - across * 0.16, INK, Vector3(0, -9, 0))
		dark.tri(mid - across * 0.16, mid + across * 0.16, root + out * long + across * rng.randf_range(-0.4, 0.4), INK, Vector3(0, -9, 0))
	var mesh := ArrayMesh.new()
	b.commit(mesh, figures.ink(Color.WHITE, INK, 0.06))
	dark.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


static var _cache := {}


static func clear_cache() -> void:
	_cache.clear()


static func pools(figures: Node) -> void:
	for i in OPEN.size():
		var key := "maw%d" % i
		if not _cache.has(key):
			_cache[key] = maw(figures, OPEN[i])
		figures.add_pool(key, _cache[key] as ArrayMesh, 9)
	if not _cache.has("maw_eye"):
		_cache["maw_eye"] = eye(figures)
	figures.add_pool("maw_eye", _cache["maw_eye"] as ArrayMesh, 18)
	if not _cache.has("maw_stone"):
		_cache["maw_stone"] = stones(figures)
	figures.add_pool("maw_stone", _cache["maw_stone"] as ArrayMesh, 9)
	if not _cache.has("lick"):
		_cache["lick"] = lick(figures)
	figures.add_pool("lick", _cache["lick"] as ArrayMesh, 100)
	if not _cache.has("fang"):
		_cache["fang"] = fang(figures)
	figures.add_pool("fang", _cache["fang"] as ArrayMesh, 36)
