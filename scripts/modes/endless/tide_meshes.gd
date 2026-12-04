extends RefCounted
## The breaker, cut as a block like the Plague Ship's tide: one black wave of fur
## with three crests, hollow under a lip that curls. The lip is rats: one of them
## huge, two big, a few small; their tails are the foam. One mesh per drawing.
## -Z is the way it rolls, its crest stands over zero, one high and SPAN wide.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Block := Shrouds.Block
const BONE := Shrouds.BONE
const INK := Shrouds.INK
const RED := Shrouds.RED
const SPAN := 3.7

## From the foot of the back over the crest to the tip of the lip, and back under
## it down the hollow to the toe: how far forward, how high.
const SHAPES := {
	"swell": [[-1.00, 0.0], [-0.84, 0.08], [-0.62, 0.22], [-0.38, 0.38], [-0.14, 0.48], [0.06, 0.50], [0.22, 0.44], [0.34, 0.32], [0.30, 0.28], [0.28, 0.22], [0.28, 0.16], [0.30, 0.11], [0.34, 0.07], [0.42, 0.03], [0.50, 0.0]],
	"rise": [[-0.98, 0.0], [-0.82, 0.11], [-0.62, 0.36], [-0.42, 0.64], [-0.20, 0.84], [0.00, 0.89], [0.18, 0.80], [0.28, 0.62], [0.17, 0.62], [0.05, 0.60], [-0.03, 0.48], [-0.04, 0.32], [0.02, 0.16], [0.18, 0.05], [0.40, 0.0]],
	"rear": [[-0.96, 0.0], [-0.82, 0.12], [-0.64, 0.42], [-0.46, 0.78], [-0.22, 1.03], [0.04, 1.10], [0.28, 1.00], [0.42, 0.78], [0.28, 0.80], [0.10, 0.80], [-0.04, 0.66], [-0.08, 0.42], [-0.02, 0.18], [0.16, 0.05], [0.40, 0.0]],
	"roll0": [[-0.95, 0.0], [-0.80, 0.12], [-0.60, 0.40], [-0.38, 0.74], [-0.10, 0.98], [0.20, 1.03], [0.46, 0.90], [0.60, 0.66], [0.44, 0.72], [0.22, 0.76], [0.04, 0.64], [-0.04, 0.42], [0.00, 0.18], [0.18, 0.05], [0.44, 0.0]],
	"roll1": [[-0.95, 0.0], [-0.80, 0.12], [-0.58, 0.38], [-0.34, 0.72], [-0.02, 0.97], [0.32, 1.00], [0.62, 0.82], [0.76, 0.54], [0.58, 0.64], [0.34, 0.72], [0.12, 0.64], [0.00, 0.44], [0.02, 0.19], [0.18, 0.05], [0.46, 0.0]],
	"roll2": [[-0.95, 0.0], [-0.80, 0.12], [-0.56, 0.36], [-0.30, 0.68], [0.06, 0.93], [0.44, 0.94], [0.78, 0.72], [0.90, 0.40], [0.72, 0.54], [0.46, 0.66], [0.20, 0.63], [0.05, 0.45], [0.05, 0.20], [0.20, 0.05], [0.48, 0.0]],
	"fall": [[-0.94, 0.0], [-0.78, 0.11], [-0.52, 0.32], [-0.22, 0.58], [0.20, 0.80], [0.64, 0.76], [1.02, 0.50], [1.16, 0.14], [0.94, 0.34], [0.62, 0.52], [0.34, 0.54], [0.16, 0.42], [0.12, 0.20], [0.24, 0.06], [0.50, 0.0]],
	"crash": [[-0.90, 0.0], [-0.70, 0.09], [-0.40, 0.22], [-0.04, 0.36], [0.40, 0.46], [0.86, 0.42], [1.28, 0.28], [1.60, 0.06], [1.42, 0.04], [1.20, 0.03], [1.00, 0.02], [0.80, 0.02], [0.60, 0.01], [0.50, 0.01], [0.40, 0.0]],
	"lie": [[-0.84, 0.0], [-0.60, 0.06], [-0.26, 0.12], [0.16, 0.18], [0.62, 0.21], [1.08, 0.20], [1.48, 0.14], [1.80, 0.03], [1.60, 0.02], [1.40, 0.02], [1.20, 0.01], [1.00, 0.01], [0.80, 0.01], [0.60, 0.01], [0.40, 0.0]],
}
## The drawings: shape, and which way its fur and its rats are shaken.
const DRAWINGS := [["swell", 0], ["rise", 1], ["rear", 0], ["roll0", 0], ["roll0", 1], ["roll1", 0], ["roll1", 1], ["roll2", 0], ["roll2", 1], ["fall", 0], ["crash", 1], ["lie", 0], ["lie", 1]]
## The crests across it: where, how high, how wide.
const PEAKS := [[0.50, 1.0, 0.34], [-0.20, 0.74, 0.20], [-0.80, 0.56, 0.15]]


## The crest line: 0.45 in the troughs and at the ends, one at the great crest.
static func high(s: float) -> float:
	var h := 0.0
	for p: Array in PEAKS:
		# The great crest is at one end, and stays high to it: from the side it is
		# the hook of the wave that stands against the street.
		var wide: float = float(p[2]) * (4.0 if s > 0.50 else 1.0)
		h = maxf(h, float(p[1]) * exp(-pow((s - float(p[0])) / wide, 2.0)))
	return lerpf(0.50, 1.0, h) * (1.0 - 0.25 * pow(absf(s), 9.0) if s < 0.0 else 1.0 + 0.12 * pow(s, 3.0))


## A place on it: `s` across from -1 to 1, `u` along the shape from 0 to 14.
static func place(shape: Array, s: float, u: float, shake: float) -> Vector3:
	var i := clampi(floori(u), 0, 13)
	var t := u - i
	# A smooth line through the corners.
	var p := []
	for k in 4:
		p.append(shape[clampi(i - 1 + k, 0, 14)])
	var out := [0.0, 0.0]
	for axis in 2:
		var a: float = p[0][axis]
		var b: float = p[1][axis]
		var c: float = p[2][axis]
		var d: float = p[3][axis]
		if i == 7 or i == 6:
			out[axis] = lerpf(b, c, t)
		else:
			out[axis] = 0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t)
	var h := high(s)
	var y: float = out[1]
	var f: float = out[0]
	# A low place is also a thin one; the lip of a crest is thrown farther.
	f = lerpf(f, f * lerpf(0.66, 1.0, h), smoothstep(-0.4, 0.5, f)) + (0.16 * (h - 0.7) + 0.20 * smoothstep(0.4, 1.0, s)) * smoothstep(0.4, 0.9, y)
	y *= h
	# At the ends the back draws in, so that it lies on the street like a claw.
	f = lerpf(f, f * (1.0 - (0.62 if s < 0.0 else 0.30) * pow(absf(s), 3.0)), smoothstep(0.0, -0.4, f))
	# The fur heaves.
	if u > 1.0 and u < 8.0:
		y += 0.022 * sin(s * 23.0 + u * 1.7 + shake * 2.6) * smoothstep(0.1, 0.5, y)
		f += 0.03 * sin(s * 17.0 + shake * 3.1 + 1.0) * smoothstep(0.3, 0.9, y)
	# The whole front is bowed, and its crests lean out to the sides.
	return Vector3(s * SPAN * 0.5 + 0.10 * sin(s * 4.0) * smoothstep(0.5, 1.0, y), maxf(0.0, y), -(f - 0.13 * SPAN * s * s))


static func normal(shape: Array, s: float, u: float, shake: float) -> Vector3:
	var along := place(shape, s, minf(u + 0.15, 14.0), shake) - place(shape, s, maxf(u - 0.15, 0.0), shake)
	var across := place(shape, minf(s + 0.02, 1.0), u, shake) - place(shape, maxf(s - 0.02, -1.0), u, shake)
	return across.cross(along).normalized()


## The mass, the rats and the bone of one drawing. Any thread may cut them.
static func cut(drawing: int) -> Array:
	var row: Array = DRAWINGS[drawing]
	var kind: String = row[0]
	var shape: Array = SHAPES[kind]
	var shake := float(row[1])
	var mass := Block.new()
	var rats := Block.new()
	var bone := Block.new()
	_mass(mass, bone, shape, shake)
	_light(bone, shape, shake, kind)
	_backs(rats, bone, shape, shake)
	_lip(rats, bone, shape, shake, kind)
	_foam(bone, shape, shake, kind)
	return [mass, rats, bone]


## It and its mirror: the great crest at its right end, and at its left.
static func both(drawing: int) -> Array:
	var all := cut(drawing)
	for k in 3:
		all[k].prepare()
	for k in 3:
		all.append(_mirrored(all[k]))
	return all


static func _mirrored(of: Block) -> Block:
	var b := Block.new()
	b.colors = of.colors
	b.points.resize(of.points.size())
	b._normals.resize(of.points.size())
	for i in of.points.size():
		var from := i if i % 3 == 0 else i + (1 if i % 3 == 1 else -1)
		b.points[i] = of.points[from] * Vector3(-1, 1, 1)
		b._normals[i] = of._normals[from] * Vector3(-1, 1, 1)
	return b


static func _mass(b: Block, bone: Block, shape: Array, shake: float) -> void:
	var n := 44
	var m := 28
	var rows := []
	for i in n + 1:
		var s := lerpf(-1.0, 1.0, i / float(n))
		var ring := []
		for k in m + 1:
			ring.append(place(shape, s, k * 0.5, shake))
		# The lip's edge is fur: every other column hangs lower.
		var tuft: float = [0.0, 0.10, 0.03, 0.13, 0.0, 0.07, 0.16][i % 7]
		ring[14] += Vector3(0, -tuft * 0.7, -tuft * 0.5) * smoothstep(0.1, 0.5, (ring[14] as Vector3).y)
		# And its hem is claws and rags.
		var hem: float = [0.0, 0.01, 0.05, 0.12, 0.06, 0.0, 0.0, 0.03, 0.0, 0.0, 0.10, 0.22, 0.08, 0.02, 0.0, 0.0, 0.06][i % 17]
		ring[0] += Vector3(0.05 * s, 0, hem)
		ring[28] += Vector3(0, 0, -hem * 0.6)
		rows.append(ring)
	for i in n:
		for k in m:
			var a: Vector3 = rows[i][k]
			var c: Vector3 = rows[i + 1][k + 1]
			var s := lerpf(-1.0, 1.0, (i + 0.5) / n)
			b.quad(a, rows[i + 1][k], c, rows[i][k + 1], INK, (a + c) * 0.5 - normal(shape, s, k * 0.5 + 0.25, shake))
	# The ends are whole: the curl is seen from the side in them.
	for s: float in [-1.0, 1.0]:
		var ring: Array = rows[0] if s < 0.0 else rows[n]
		for k in 7:
			var heart := (ring[2 * k] as Vector3) - Vector3(s, 0, 0)
			b.quad(ring[2 * k], ring[2 * k + 2], ring[26 - 2 * k], ring[28 - 2 * k], INK, heart)
		if s > 0.0:
			# The hook is cut along its curl.
			for c: Array in [[2.0, 6.6, 0.16, 0.10], [3.6, 6.7, 0.40, 0.06], [1.2, 3.4, 0.46, 0.05]]:
				_curl(bone, shape, shake, s, c)
		for k in 6:
			var root: Vector3 = (ring[0] as Vector3).lerp(ring[28], (k + 0.3) / 6.0)
			var long: float = [0.32, 0.06, 0.17, 0.05, 0.25, 0.10][k]
			b.tube([root - Vector3(s * 0.12, -0.03, 0), root + Vector3(s * 0.02, 0.04, 0.02), root + Vector3(s * long, 0.005, 0.5 * long)], [0.06, 0.07, 0.004], INK, 5)


## A cut on the face of the hook: from one place of the curl to another, so deep
## between its back and its hollow, so wide.
static func _curl(b: Block, shape: Array, shake: float, s: float, c: Array) -> void:
	var out := []
	var within := []
	for i in 9:
		var t := i / 8.0
		var u := lerpf(c[0], c[1], t)
		var back := place(shape, s, u, shake)
		var hollow := place(shape, s, 14.0 - u, shake)
		var w: float = float(c[3]) * sin(PI * pow(t, 0.7))
		out.append(back.lerp(hollow, float(c[2]) - w) + Vector3(s * 0.03, 0, 0))
		within.append(back.lerp(hollow, float(c[2]) + w) + Vector3(s * 0.03, 0, 0))
	for i in 8:
		var heart: Vector3 = (out[i] + within[i + 1]) * 0.5 - Vector3(s, 0, 0)
		b.quad(out[i], out[i + 1], within[i + 1], within[i], BONE, heart)


## A cut laid along the shape: from one place to another, pointed at both ends.
static func _gouge(b: Block, shape: Array, shake: float, s0: float, u0: float, s1: float, u1: float, wide: float, ink: Color, bow := 0.0) -> void:
	var steps := 7
	var left := []
	var right := []
	var up := []
	for i in steps + 1:
		var t := i / float(steps)
		var s := clampf(lerpf(s0, s1, t) + bow * sin(PI * t), -0.99, 0.99)
		var u := lerpf(u0, u1, t)
		var n := normal(shape, s, u, shake)
		var at := place(shape, s, u, shake) + n * 0.014
		var way := place(shape, clampf(lerpf(s0, s1, t + 0.02) + bow * sin(PI * (t + 0.02)), -0.99, 0.99), lerpf(u0, u1, t + 0.02), shake) - at
		var side := n.cross(way).normalized() * wide * sin(PI * pow(t, 0.75))
		left.append(at - side)
		right.append(at + side)
		up.append(n)
	for i in steps:
		var heart: Vector3 = (left[i] + right[i + 1]) * 0.5 - up[i]
		if i > 0:
			b.tri(left[i], right[i], right[i + 1], ink, heart)
		if i < steps - 1:
			b.tri(left[i], right[i + 1], left[i + 1], ink, heart)


## The knife's light: up the back towards the crests and over them, and down the
## hollow where the water of it is drawn up. In families; the black between is left.
static func _light(b: Block, shape: Array, shake: float, kind: String) -> void:
	for p: Array in PEAKS:
		var at: float = p[0]
		var w: float = float(p[2]) * 0.95
		# One broad cut on the lit flank and its splinters; the other flank stays black.
		for c: Array in [[-0.95, 3.0, -0.42, 6.3, 0.046, 0.09], [-1.10, 1.4, -0.72, 4.0, 0.020, 0.05], [-0.50, 2.2, -0.26, 4.4, 0.013, 0.02], [0.52, 4.2, 0.24, 6.4, 0.024, -0.05], [0.95, 1.2, 0.80, 2.7, 0.014, 0.0]]:
			_gouge(b, shape, shake, at + w * float(c[0]), c[1], at + w * float(c[2]) + 0.01 * shake, float(c[3]) + 0.3 * shake, float(c[4]) * lerpf(0.55, 1.0, float(p[1])), BONE, float(c[5]) * w)
		if kind in ["crash", "lie"]:
			continue
		# The hollow: long cuts hanging from the lip, bowed as the curl is.
		for c: Array in [[-0.80, 8.5, -0.56, 11.8, 0.030], [-0.44, 8.2, -0.34, 12.8, 0.044], [-0.22, 9.2, -0.18, 11.4, 0.016], [0.40, 8.3, 0.32, 12.4, 0.038], [0.78, 8.8, 0.60, 11.4, 0.022]]:
			_gouge(b, shape, shake, at + w * float(c[0]) * 1.2, float(c[1]) + 0.2 * shake, at + w * float(c[2]) * 1.2, c[3], float(c[4]) * float(p[1]), BONE, 0.02)


## Those still climbing: backs half out of the fur, all the way up.
static func _backs(mass: Block, bone: Block, shape: Array, shake: float) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 93
	for k in 6:
		var s := lerpf(-0.92, 0.92, (k + dice.randf_range(0.1, 0.9)) / 6.0)
		var u := dice.randf_range(1.3, 3.9) + 0.35 * shake
		var size: float = [0.30, 0.46, 0.26, 0.52, 0.34, 0.28, 0.40][k % 7]
		var n := normal(shape, s, u, shake)
		var way := (place(shape, s, u + 0.5, shake) - place(shape, s, u - 0.5, shake)).normalized()
		_rat(mass, bone, place(shape, s, u, shake) + n * 0.02 * size, way, n, size * high(s), 0.25, 0.5 if k % 2 else -0.5, false)


## The lip. One huge, two big, and the small ones that fill it out; all of them
## coming down with their mouths open.
static func _lip(mass: Block, bone: Block, shape: Array, shake: float, kind: String) -> void:
	var gape: float = {"swell": 0.2, "rise": 0.4, "crash": 0.5, "lie": 0.2}.get(kind, 1.0)
	var out: float = {"swell": 0.3, "rise": 0.7, "lie": 0.5}.get(kind, 1.0)
	for c: Array in [[0.48, 1.30, 0.04], [-0.20, 0.82, -0.16], [-0.78, 0.62, -0.20], [0.14, 0.60, -0.14], [-0.50, 0.44, -0.18], [-0.95, 0.34, -0.28], [0.93, 0.50, 0.16], [0.28, 0.30, 0.1]]:
		var s: float = c[0]
		var size: float = c[1]
		# The small ones hang under the lip, the great ones break out of the top of it.
		var u := lerpf(7.0, 6.1, smoothstep(0.25, 1.0, size)) - 0.2 * absf(sin(shake * 2.0 + s * 9.0))
		var at := place(shape, s, u, shake)
		var n := normal(shape, s, u, shake)
		var way := (place(shape, s, u + 0.3, shake) - place(shape, s, u - 0.5, shake)).normalized()
		# Not straight down its own lip: thrown forward and out to the sides.
		way = (way + Vector3(float(c[2]) * 1.2, lerpf(0.10, 0.75, smoothstep(0.4, 1.0, size)), -0.55)).normalized()
		n = (n + Vector3.UP * 0.6).normalized()
		n = (n - way * n.dot(way)).normalized()
		# Each turns its cheek, so that its open mouth is seen from above too.
		n = n.rotated(way, -signf(float(c[2]) + 0.01) * lerpf(0.25, 0.62, smoothstep(0.4, 1.0, size)))
		_rat(mass, bone, at + way * size * (0.30 * out - 0.12 + 0.05 * shake), way, n, size * lerpf(0.7, 1.0, out), gape, signf(float(c[2]) + 0.01) * 0.6, size > 0.4)


## One of them from the loins to the nose, `way` ahead and `up` over its back, as
## long as `size`. `full` is the cut for the great ones.
static func _rat(fur: Block, bone: Block, at: Vector3, way: Vector3, up: Vector3, size: float, gape: float, curl: float, full: bool) -> void:
	var side := way.cross(up).normalized()
	var k := size
	var sides := 9 if full else 6
	var on := func(x: float, y: float, z: float) -> Vector3: return at + (side * x + up * y + way * z) * k
	# Back and shoulders, then the skull to the nose.
	fur.tube([on.call(0.10 * curl, -0.10, -0.62), on.call(0.05 * curl, 0.04, -0.42), on.call(0.0, 0.07, -0.18), on.call(0.0, 0.06, 0.04), on.call(0.0, 0.05, 0.20), on.call(0.0, 0.06, 0.34), on.call(0.0, 0.02, 0.50), on.call(0.0, -0.02, 0.62), on.call(0.0, -0.03, 0.67)],
		[0.05 * k, 0.19 * k, 0.23 * k, 0.21 * k, 0.17 * k, 0.165 * k, 0.11 * k, 0.07 * k, 0.02 * k], INK, sides)
	# The jaw, dropped, with the throat red behind it.
	var drop := 0.12 + 0.30 * gape
	fur.tube([on.call(0.0, -0.10, 0.18), on.call(0.0, -0.12 - 0.35 * drop, 0.32), on.call(0.0, -0.12 - 0.8 * drop, 0.46), on.call(0.0, -0.12 - drop, 0.54)], [0.11 * k, 0.095 * k, 0.07 * k, 0.02 * k], INK, sides - 2)
	if gape > 0.3:
		for flank: float in [-1.0, 1.0]:
			var hinge: Vector3 = on.call(flank * 0.115, -0.06, 0.24)
			var lip: Vector3 = on.call(flank * 0.085, -0.05, 0.52)
			var chin: Vector3 = on.call(flank * 0.055, -0.08 - drop, 0.52)
			fur.tri(hinge, lip, chin, RED, on.call(-flank, -0.1, 0.4))
		fur.tri(on.call(-0.085, -0.05, 0.52), on.call(0.085, -0.05, 0.52), on.call(0.0, -0.06 - drop, 0.50), RED, on.call(0.0, 0.0, -1.0))
	for flank: float in [-1.0, 1.0]:
		# Teeth: two above, two below.
		var long := (0.20 if flank < 0.0 else 0.16) * (1.0 if full else 1.2)
		bone.tube([on.call(flank * 0.042, -0.04, 0.60), on.call(flank * 0.046, -0.06 - long * 0.35, 0.68), on.call(flank * 0.052, -0.06 - long, 0.66)], [0.034 * k, 0.038 * k, 0.010 * k], BONE, 4)
		if gape > 0.3:
			bone.tube([on.call(flank * 0.036, -0.10 - drop, 0.50), on.call(flank * 0.040, -0.04 - drop, 0.57), on.call(flank * 0.036, 0.06 - drop, 0.57)], [0.026 * k, 0.026 * k, 0.006 * k], BONE, 4)
		# The eye, and a black ear with one pale hollow.
		fur.gem(on.call(flank * 0.105, 0.165, 0.36), (up + side * flank * 0.5 + way * 0.2).normalized(), (0.050 if full else 0.066) * k, RED)
		var mid: Vector3 = on.call(flank * 0.21, 0.22, 0.12)
		var face := (up * 0.75 + way * 0.55 + side * flank * 0.2).normalized()
		var off := (side * flank * 0.8 + up * 0.5 - way * 0.4).normalized()
		off = (off - face * off.dot(face)).normalized()
		var across := face.cross(off)
		for layer in 4:
			var r: float = [0.146, 0.140, 0.134, 0.052][layer] * k
			var lift: Vector3 = face * k * 0.016 * (layer - 1) + off * k * [0.0, 0.020, 0.0, -0.01][layer]
			var lean := 0.42 if layer == 3 else 0.85
			var reach := 1.5 if layer == 3 else 1.2
			for j in 8:
				var a := TAU * j / 8.0
				var c := TAU * (j + 1) / 8.0
				fur.tri(mid + lift, mid + lift + (off * cos(a) * reach + across * sin(a) * lean) * r, mid + lift + (off * cos(c) * reach + across * sin(c) * lean) * r, BONE if layer % 2 else INK, mid + face * k * 0.016 * (layer - 1.5) - face * (0.0 if layer == 0 else 1.0) + face * (1.0 if layer == 0 else 0.0))
		# A hand thrown out ahead, claws spread.
		var paw: Vector3 = on.call(flank * (0.34 + 0.06 * curl), -0.12, 0.34 + 0.10 * flank * curl)
		fur.tube([on.call(flank * 0.14, -0.02, 0.0), on.call(flank * 0.30, -0.04, 0.12), paw], [0.10 * k, 0.065 * k, 0.045 * k], INK, 5)
		for claw in 3:
			var spread := (claw - 1) * 0.5
			var tip := paw + (way * 0.17 + side * flank * (0.06 + 0.14 * spread) - up * 0.05) * k
			bone.tri(paw + (side * 0.03 - way * 0.03) * k, paw - (side * 0.03 + way * 0.03) * k, tip, BONE, paw - up)
	if full:
		# One cut from the ear down the lit side of the snout.
		var turn := 1.0 if curl > 0.0 else -1.0
		bone.tri(on.call(turn * 0.165, 0.13, 0.22), on.call(turn * 0.10, 0.115, 0.40), on.call(turn * 0.125, 0.09, 0.42), BONE, at)
		bone.tri(on.call(turn * 0.10, 0.115, 0.40), on.call(turn * 0.125, 0.09, 0.42), on.call(turn * 0.04, 0.05, 0.60), BONE, at)
	# Cuts in the fur: three down the near flank, one on the other.
	for c: Array in [[0.10, -0.30, 0.10, 0.020], [0.16, -0.14, 0.12, 0.026], [0.07, 0.02, 0.10, 0.016], [-0.14, -0.22, 0.11, 0.020]] if full else [[0.12, -0.16, 0.14, 0.030]]:
		var x: float = float(c[0]) * (1.0 if curl > 0.0 else -1.0)
		var y := 0.07 + 0.235 * sqrt(maxf(0.0, 1.0 - pow(x / 0.235, 2.0))) + 0.012
		var from: Vector3 = on.call(x * 0.9, y - 0.01, float(c[1]) + float(c[2]))
		var tip: Vector3 = on.call(x * 1.3, y - 0.05, float(c[1]) - float(c[2]) * 1.2)
		var belly: Vector3 = on.call(x * 1.05, y, float(c[1]))
		var w := side * float(c[3]) * k
		bone.tri(from, belly + w, belly - w, BONE, at)
		bone.tri(tip, belly + w, belly - w, BONE, at)


## Tails for foam: whips thrown off the crests, in handfuls, each its own length.
static func _foam(b: Block, shape: Array, shake: float, kind: String) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 41 + int(shake) * 7
	var much: float = {"swell": 0.45, "rise": 0.7}.get(kind, 1.0)
	var flat := kind in ["crash", "lie"]
	for p: Array in PEAKS:
		var n := 9 if float(p[1]) > 0.9 else 5
		for k in n:
			var s := clampf(float(p[0]) + float(p[2]) * lerpf(-1.25, 1.25, (k + dice.randf_range(0.1, 0.9)) / n), -0.97, 0.97)
			var u := dice.randf_range(5.2, 6.9)
			var root := place(shape, s, u, shake)
			var nrm := normal(shape, s, u, shake)
			var out := (Vector3(signf(s - float(p[0])) * dice.randf_range(0.0, 0.8), dice.randf_range(0.15, 0.9), -dice.randf_range(0.5, 1.1)) + nrm * 0.4).normalized()
			if flat:
				out = Vector3(out.x * 1.4, 0.12, -1.0).normalized()
			var long: float = [0.30, 0.52, 0.22, 0.40, 0.62, 0.26, 0.46][(k * 3 + n) % 7] * much * (0.75 + 0.35 * float(p[1]))
			var hook := (out.cross(Vector3.UP) * (1.0 if dice.randf() < 0.5 else -1.0) + Vector3.DOWN * (0.1 if flat else 0.9)).normalized()
			var path := []
			var widths := []
			for j in 8:
				var t := j / 7.0
				var a := 2.6 * t * t
				path.append(root + out * long * (-0.1 + 1.0 * (t if j < 2 else 0.14 + 0.8 * sin(a * 0.62) / sin(1.61))) + hook * long * 0.42 * (1.0 - cos(a)) * t)
				widths.append(lerpf(0.030, 0.004, pow(t, 1.3)))
			b.tube(path, widths, BONE, 4)
