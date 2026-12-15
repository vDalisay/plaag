extends RefCounted
## The Glutton, cut as one block at his fattest: a black sack of a rat split open
## at the front. The lower jaw is a trap as wide as his shoulders that sticks out
## past the snout on every side, so that the maw is what the page sees whichever
## way he runs; a mane like flames frames it, the pelt hangs to the ground in
## strips, and what he swallowed pushes its face against the hide from inside.
## He is one rat and stands in the middle of the page, so he is cut once and bent
## by joints (king.gd poses them); the joints that carry nothing but fat and hair
## make him lean again.
## -Z is forward, the feet stand on zero, jaw to rump is about 2.0.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const BONE := Shrouds.BONE
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
## Turned on the Colony (Wrath): the enemy's ink, for its eyes and the lip of its gullet.
const FOE := preload("res://scripts/style/enemy_ink.gd").KEY
const TAIL := 9

## joint -> [parent, place]
const JOINTS := {
	"ground": ["", Vector3.ZERO],
	"root": ["ground", Vector3(0, 0.40, 0.10)],
	"hips": ["root", Vector3(0, 0.40, 0.38)],
	"chest": ["root", Vector3(0, 0.42, -0.14)],
	"neck": ["chest", Vector3(0, 0.46, -0.42)],
	"head": ["neck", Vector3(0, 0.48, -0.52)],
	"jaw": ["head", Vector3(0, 0.36, -0.50)],
	"tongue": ["jaw", Vector3(0, 0.26, -0.66)],
	"ear_l": ["head", Vector3(-0.25, 0.66, -0.56)],
	"ear_r": ["head", Vector3(0.25, 0.66, -0.56)],
	# Fat and hair: nothing hangs on these.
	"gut": ["root", Vector3(0, 0.36, 0.14)],
	"hump": ["chest", Vector3(0, 0.46, -0.10)],
	"rump": ["hips", Vector3(0, 0.40, 0.44)],
	"throat": ["neck", Vector3(0, 0.42, -0.46)],
	"mane": ["neck", Vector3(0, 0.46, -0.36)],
	"jowl_l": ["jaw", Vector3(-0.34, 0.34, -0.58)],
	"jowl_r": ["jaw", Vector3(0.34, 0.34, -0.58)],
	"kick_0": ["root", Vector3(0.50, 0.73, 0.16)],
	"kick_1": ["root", Vector3(-0.56, 0.66, -0.02)],
	"kick_2": ["root", Vector3(-0.34, 0.80, 0.42)],
	# Feet stand where they are put.
	"paw_l": ["ground", Vector3(-0.70, 0.06, -0.40)],
	"paw_r": ["ground", Vector3(0.70, 0.06, -0.40)],
	"foot_l": ["ground", Vector3(-0.68, 0.06, 0.32)],
	"foot_r": ["ground", Vector3(0.68, 0.06, 0.32)],
}

## Along the body: z, middle, half width, up, down. A rump, a gut and a hump.
const RINGS := [[0.76, 0.36, 0.09, 0.09, 0.09], [0.70, 0.37, 0.26, 0.21, 0.21], [0.59, 0.40, 0.48, 0.36, 0.32], [0.45, 0.42, 0.63, 0.47, 0.36], [0.28, 0.43, 0.71, 0.51, 0.38],
	[0.12, 0.43, 0.72, 0.50, 0.39], [-0.02, 0.44, 0.67, 0.49, 0.37], [-0.14, 0.46, 0.58, 0.51, 0.34], [-0.25, 0.47, 0.50, 0.51, 0.30], [-0.35, 0.48, 0.44, 0.45, 0.26], [-0.44, 0.48, 0.38, 0.37, 0.23], [-0.53, 0.47, 0.31, 0.28, 0.19]]
const SKULL := [[-0.40, 0.50, 0.20, 0.17, 0.12], [-0.48, 0.52, 0.28, 0.21, 0.14], [-0.58, 0.525, 0.315, 0.205, 0.14], [-0.68, 0.505, 0.295, 0.175, 0.12], [-0.78, 0.475, 0.235, 0.145, 0.10],
	[-0.88, 0.455, 0.185, 0.125, 0.08], [-0.97, 0.445, 0.160, 0.110, 0.07], [-1.03, 0.435, 0.125, 0.085, 0.05], [-1.07, 0.43, 0.06, 0.045, 0.03]]
const SIDES := 24


static func tail_at(k: int) -> Vector3:
	return [Vector3(0, 0.32, 0.68), Vector3(0, 0.22, 0.86), Vector3(0, 0.14, 1.03), Vector3(0, 0.10, 1.20), Vector3(0, 0.085, 1.37), Vector3(0, 0.075, 1.53), Vector3(0, 0.07, 1.68),
		Vector3(0, 0.06, 1.82), Vector3(0, 0.05, 1.95), Vector3(0, 0.045, 2.08)][k]


## A Block whose every corner knows the joints that carry it.
class Flesh extends Shrouds.Block:
	var names: Array[String] = []
	var joints := PackedInt32Array()
	var weights := PackedFloat32Array()
	var bind := Callable()              # place -> {joint: share}
	## His colours turned on the Colony (Wrath, arrays(true)): the same cut, `foe_ink`
	## where it is set and his own ink everywhere else.
	var foe_colors := PackedColorArray()
	var foe_ink: Variant = null

	func tri(a: Vector3, b: Vector3, c: Vector3, ink: Color, heart: Vector3) -> void:
		super(a, b, c, ink, heart)
		var turned: Color = ink if foe_ink == null else foe_ink
		for k in 3:
			foe_colors.append(turned)
		for p in points.slice(points.size() - 3):
			var shares: Dictionary = bind.call(p)
			var keys := shares.keys()
			keys.sort_custom(func(x: String, y: String) -> bool: return shares[x] > shares[y])
			keys = keys.slice(0, 4)
			var sum := 0.0
			for key: String in keys:
				sum += shares[key]
			for k in 4:
				joints.append(names.find(keys[k]) if k < keys.size() else 0)
				weights.append(shares[keys[k]] / sum if k < keys.size() else 0.0)

	func arrays(foe := false) -> Array:
		if _normals.is_empty():
			prepare()
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX] = points
		out[Mesh.ARRAY_NORMAL] = _normals
		out[Mesh.ARRAY_COLOR] = foe_colors if foe else colors
		out[Mesh.ARRAY_BONES] = joints
		out[Mesh.ARRAY_WEIGHTS] = weights
		return out

	func on(joint: String) -> void:
		bind = func(_p: Vector3) -> Dictionary: return {joint: 1.0}

	## Carried as a place on the trunk (shares) is: a lock moves with the fat at its root.
	func rooted(shares: Dictionary) -> void:
		bind = func(_p: Vector3) -> Dictionary: return shares


static func names() -> Array[String]:
	var out: Array[String] = []
	out.assign(JOINTS.keys())
	for k in TAIL:
		out.append("tail_%d" % k)
	return out


static func skeleton() -> Skeleton3D:
	var bones := Skeleton3D.new()
	for joint in names():
		var parent: String = JOINTS[joint][0] if JOINTS.has(joint) else ("hips" if joint == "tail_0" else "tail_%d" % (int(joint.get_slice("_", 1)) - 1))
		var place := place_of(joint)
		var id := bones.add_bone(joint)
		if parent != "":
			bones.set_bone_parent(id, bones.find_bone(parent))
			place -= place_of(parent)
		bones.set_bone_rest(id, Transform3D(Basis.IDENTITY, place))
		bones.set_bone_pose_position(id, place)
	return bones


static func place_of(joint: String) -> Vector3:
	return JOINTS[joint][1] if JOINTS.has(joint) else tail_at(int(joint.get_slice("_", 1)))


static func _bell(x: float, middle: float, wide: float) -> float:
	return exp(-pow((x - middle) / wide, 2.0))


## Which joints carry a place on the trunk.
static func _trunk(p: Vector3) -> Dictionary:
	var out := {}
	var line := [["hips", 0.46], ["root", 0.10], ["chest", -0.20], ["neck", -0.50]]
	if p.z >= 0.46:
		out["hips"] = 1.0
	elif p.z <= -0.50:
		out["neck"] = 1.0
	else:
		for k in 3:
			if p.z <= line[k][1] and p.z >= line[k + 1][1]:
				var t := inverse_lerp(line[k][1], line[k + 1][1], p.z)
				t = smoothstep(0.0, 1.0, t)
				out[line[k][0]] = 1.0 - t
				out[line[k + 1][0]] = t
	var up := clampf((p.y - 0.42) / 0.46, -1.0, 1.0)
	var gut := 0.90 * _bell(p.z, 0.14, 0.34) * lerpf(1.0, 0.34, smoothstep(0.15, 0.95, up))
	var rump := 0.75 * _bell(p.z, 0.54, 0.18)
	var hump := 0.80 * _bell(p.z, -0.16, 0.22) * smoothstep(0.10, 0.85, up)
	var throat := 0.9 * _bell(p.z, -0.49, 0.10)
	var first := maxf(maxf(gut, rump), maxf(hump, throat))
	for key: String in out:
		out[key] *= 1.0 - first
	out["gut" if first == gut else ("rump" if first == rump else ("hump" if first == hump else "throat"))] = first
	return out


static func _limb(root: String, foot: String, from: Vector3, to: Vector3) -> Callable:
	return func(p: Vector3) -> Dictionary: return _limb_share(p, root, foot, from, to)


static func _limb_share(p: Vector3, root: String, foot: String, from: Vector3, to: Vector3) -> Dictionary:
	var t := clampf((p - from).dot(to - from) / (to - from).length_squared(), 0.0, 1.0)
	t = smoothstep(0.15, 0.95, t)
	return {root: 1.0 - t, foot: t}


## A place on a ring, `a` round it: 0 the right flank, PI/2 the ridge.
static func _hide(row: Array, a: float, grow: float) -> Vector3:
	var s := sin(a)
	# The belly hangs: fullest a little under the middle.
	var sag := 1.0 + 0.07 * maxf(0.0, -s) * (1.0 - absf(s)) * 3.0
	return Vector3(cos(a) * (row[2] + grow) * sag, row[1] + s * ((row[3] if s > 0.0 else row[4]) + grow), row[0])


## A place on the trunk between its rings: `z`, and `a` round it.
static func _skin(z: float, a: float, grow: float, rows: Array) -> Vector3:
	for i in rows.size() - 1:
		if z <= rows[i][0] and z >= rows[i + 1][0]:
			return _hide(rows[i], a, grow).lerp(_hide(rows[i + 1], a, grow), inverse_lerp(rows[i][0], rows[i + 1][0], z))
	return _hide(rows[0] if z > rows[0][0] else rows[rows.size() - 1], a, grow)


static func _normal(z: float, a: float, rows: Array) -> Vector3:
	var along := _skin(z - 0.03, a, 0.0, rows) - _skin(z + 0.03, a, 0.0, rows)
	var across := _skin(z, a + 0.05, 0.0, rows) - _skin(z, a - 0.05, 0.0, rows)
	var n := across.cross(along).normalized()
	return n if n.dot(_skin(z, a, 0.2, rows) - _skin(z, a, 0.0, rows)) > 0.0 else -n


## `a` mirrored for the left.
static func _side(a: float, flank: float) -> float:
	return a if flank > 0.0 else PI - a


## A cut laid on the hide from one place to another: fat near its start, gone at
## both its ends. `bow` swings its middle round the body.
static func _sliver(b: Flesh, z0: float, a0: float, z1: float, a1: float, wide: float, ink: Color, bow: float, rows: Array, gap := 0.012) -> void:
	var steps := 6
	var left := []
	var right := []
	for i in steps + 1:
		var t := i / float(steps)
		var z := lerpf(z0, z1, t)
		var a := lerpf(a0, a1, t) + bow * sin(PI * t)
		var w := wide * sin(PI * pow(t, 0.72)) * (1.12 - 0.3 * t)
		var mid := _skin(z, a, gap, rows)
		var t2 := t + 0.02
		var way := _skin(lerpf(z0, z1, t2), lerpf(a0, a1, t2) + bow * sin(PI * t2), gap, rows) - mid
		var side := _normal(z, a, rows).cross(way).normalized() * w
		left.append(mid - side)
		right.append(mid + side)
	for i in steps:
		var heart: Vector3 = (left[i] + right[i + 1]) * 0.5 - _normal(lerpf(z0, z1, (i + 0.5) / steps), lerpf(a0, a1, (i + 0.5) / steps), rows)
		if i > 0:
			b.tri(left[i], right[i], right[i + 1], ink, heart)
		if i < steps - 1:
			b.tri(left[i], right[i + 1], left[i + 1], ink, heart)


## A lock of hair like a flame: black, hooked, with a pale cut along it or none.
static func _lock(fur: Flesh, root: Vector3, out: Vector3, hook: Vector3, long: float, thick: float, cut: float) -> void:
	var path := [root - out * long * 0.22, root + out * long * 0.30, root + out * long * 0.70 + hook * long * 0.16, root + out * long + hook * long * 0.46]
	fur.tube(path, [thick * 0.95, thick, thick * 0.55, 0.006], INK, 5)
	if cut > 0.0:
		var n := (Vector3.UP * 0.9 + out * 0.2).normalized()
		n = (n - out * n.dot(out)).normalized()
		var side := n.cross(out).normalized()
		var from: Vector3 = path[1] + n * (thick * 0.90) - out * long * 0.16
		var mid: Vector3 = path[1].lerp(path[2], 0.55) + n * (thick * 0.88)
		var tip: Vector3 = path[2].lerp(path[3], 0.45) + n * thick * 0.42
		fur.tri(from, mid + side * cut, mid - side * cut, BONE, mid - n)
		fur.tri(tip, mid + side * cut, mid - side * cut, BONE, mid - n)


## The fur and the bone of him, ready to be inked. Any thread may cut them.
## Each carries him turned on the Colony too (Wrath, Flesh.arrays(true)), the same
## cut: none of our red is left on him. His eyes and the lip of his gullet are the
## enemy's ink, the rest of the trap black with its ridges and the tongue's furrow cut
## in bone, and the seam up his belly a bone cut.
static func cut() -> Array:
	var fur := Flesh.new()
	var bone := Flesh.new()
	fur.names = names()
	bone.names = names()
	var rng := RandomNumberGenerator.new()
	rng.seed = 14
	_body(fur, rng)
	_pelt(fur, rng)
	_mane(fur, rng)
	_kicks(fur, bone)
	_head(fur, bone)
	_jaw(fur, bone)
	for flank: float in [-1.0, 1.0]:
		_ear(fur, flank)
		_legs(fur, bone, flank)
	_tail(bone)
	fur.prepare()
	bone.prepare()
	return [fur, bone]


static func _body(b: Flesh, rng: RandomNumberGenerator) -> void:
	b.bind = _trunk
	for i in RINGS.size() - 1:
		var heart := Vector3(0, (RINGS[i][1] + RINGS[i + 1][1]) * 0.5, (RINGS[i][0] + RINGS[i + 1][0]) * 0.5)
		for k in SIDES:
			var a0 := TAU * k / SIDES
			var a1 := TAU * (k + 1) / SIDES
			b.quad(_hide(RINGS[i], a0, 0.0), _hide(RINGS[i], a1, 0.0), _hide(RINGS[i + 1], a1, 0.0), _hide(RINGS[i + 1], a0, 0.0), INK, heart)
	for k in SIDES:
		b.tri(Vector3(0, 0.36, 0.79), _hide(RINGS[0], TAU * k / SIDES, 0.0), _hide(RINGS[0], TAU * (k + 1) / SIDES, 0.0), INK, Vector3(0, 0.4, 0.3))
	for flank: float in [-1.0, 1.0]:
		# The folds of the fat, where one mass rolls over the next. One is short on each side.
		for c: Array in [[0.46, 1.12, 0.56, 0.02, 0.034, 0.16], [-0.06, 1.02, 0.00, 0.10, 0.030, 0.10]]:
			_sliver(b, c[0], _side(c[1] + 0.08 * flank, flank), c[2], _side(c[3], flank), c[4], BONE, c[5] * flank * 0.5, RINGS)
		# The knife's light down the turn of the hump, the gut and the haunch: long
		# over the turn, dying into the black. The ridge is left alone.
		for c: Array in [[-0.36, 1.20, -0.12, 0.66, 0.026], [-0.32, 0.96, -0.12, 0.44, 0.034], [-0.27, 0.72, -0.12, 0.24, 0.022], [-0.22, 1.28, -0.08, 0.98, 0.016],
				[0.00, 0.80, 0.22, 0.42, 0.024], [0.06, 0.56, 0.36, 0.22, 0.036], [0.10, 0.28, 0.32, 0.04, 0.026], [0.10, 1.04, 0.26, 0.74, 0.018], [0.20, 0.96, 0.40, 0.62, 0.028],
				[0.50, 0.94, 0.68, 0.62, 0.026], [0.52, 0.66, 0.68, 0.34, 0.032], [0.54, 0.40, 0.66, 0.14, 0.020], [0.58, 1.22, 0.70, 0.98, 0.016]]:
			var off := rng.randf_range(-0.07, 0.07)
			_sliver(b, c[0] + 0.3 * off, _side(c[1] + off, flank), c[2] + rng.randf_range(-0.03, 0.03), _side(c[3] + off, flank), c[4] * rng.randf_range(0.8, 1.15), BONE, 0.06 * flank, RINGS)
		# Short fur between them.
		for k in 7:
			var z := rng.randf_range(-0.30, 0.58)
			var a := rng.randf_range(0.05, 1.18)
			var long := rng.randf_range(0.05, 0.10)
			_sliver(b, z, _side(a, flank), z + long, _side(a - rng.randf_range(0.02, 0.12), flank), rng.randf_range(0.008, 0.014), BONE, 0.0, RINGS, 0.008)
		# The belly, for when he lies on his back: skin stretched over what he ate.
		for k in 5:
			var z := -0.20 + 0.17 * k + 0.03 * (k % 2)
			_sliver(b, z, _side(-1.30 + 0.05 * (k % 3), flank), z + 0.05, _side(-0.30 - 0.12 * (k % 2), flank), 0.030 - 0.004 * (k % 3), BONE, 0.0, RINGS)
	# The seam his own teeth could not close: stitches up the belly.
	for k in 9:
		var z := -0.28 + 0.105 * k
		_sliver(b, z, -PI * 0.5 - 0.20 + 0.05 * (k % 3), z + 0.03, -PI * 0.5 + 0.18 - 0.04 * (k % 2), 0.016, BONE, 0.0, RINGS, 0.018)
	b.foe_ink = BONE
	_sliver(b, -0.36, -PI * 0.5, 0.64, -PI * 0.5 + 0.05, 0.030, RED, 0.06, RINGS, 0.010)
	b.foe_ink = null


## The hem of the hide: matted locks down both flanks to the dirt, a few of them
## long enough to drag, and bristles either side of the spine.
static func _pelt(b: Flesh, rng: RandomNumberGenerator) -> void:
	var longs := [0.20, 0.13, 0.30, 0.17, 0.11, 0.26, 0.15, 0.34, 0.14, 0.22]
	for flank: float in [-1.0, 1.0]:
		for k in 7:
			var z := lerpf(-0.22, 0.64, (k + rng.randf_range(0.2, 0.8)) / 7.0)
			var a := -0.20 + rng.randf_range(-0.16, 0.22)
			var root := _skin(z, _side(a, flank), -0.05, RINGS)
			var long: float = longs[(k * 3 + (4 if flank > 0.0 else 0)) % 10]
			b.rooted(_trunk(root))
			_lock(b, root, Vector3(flank * 0.86, -0.30, 0.46).normalized(), Vector3(0, -0.55, 0.7), long, 0.066 + 0.07 * long, 0.020 if k % 3 == 1 else 0.0)
		for k in 3:
			var z := lerpf(-0.10, 0.62, (k + rng.randf_range(0.1, 0.9)) / 3.0)
			var root := _skin(z, _side(rng.randf_range(1.02, 1.36), flank), -0.03, RINGS)
			b.rooted(_trunk(root))
			_lock(b, root, Vector3(flank * 0.30, 0.50, 0.82).normalized(), Vector3(0, -0.35, 0.6), rng.randf_range(0.09, 0.20), 0.040, 0.014 if k % 2 else 0.0)
		for k in 3:
			var root := _skin(0.66, _side(0.9 - 0.75 * k, flank), -0.03, RINGS)
			b.rooted(_trunk(root))
			_lock(b, root, Vector3(flank * (0.4 + 0.2 * k), 0.15 - 0.3 * k, 0.85).normalized(), Vector3(flank * 0.3, -0.5, 0.2), [0.14, 0.22, 0.17][k], 0.06, 0.0)


## Hair like flames round the head, longest at the cheeks, as the Hellmouth wears it.
static func _mane(b: Flesh, rng: RandomNumberGenerator) -> void:
	b.on("mane")
	for row in 2:
		var n := 11 - 5 * row
		for k in n:
			var t := (k + rng.randf_range(0.25, 0.75)) / n
			var a := lerpf(-0.42, PI + 0.42, t)
			if row == 1:
				a = lerpf(-0.4, 0.55, (k + 0.5) / n * 2.0) if k < n / 2 else PI - lerpf(-0.4, 0.55, (k - n / 2 + 0.5) / n * 2.0)
			var z := -0.34 + 0.12 * row
			var root := _skin(z, a, -0.06, RINGS)
			var out := Vector3(cos(a), 0.62 * sin(a) + 0.10, 0.42 + 0.35 * row).normalized()
			var long := (0.46 if k % 4 == 1 else (0.27 if k % 2 else 0.19)) * rng.randf_range(0.9, 1.15) * lerpf(1.0, 0.62, maxf(0.0, sin(a)))
			_lock(b, root, out, Vector3(0, -0.5 * maxf(0.0, sin(a)), 0.8), long, 0.065 + 0.11 * long, 0.028 if (k + row) % 2 == 0 else 0.0)


## What was swallowed is not done: a face against the hide, and its two hands.
static func _kicks(fur: Flesh, bone: Flesh) -> void:
	for k in 3:
		var joint := "kick_%d" % k
		fur.on(joint)
		bone.on(joint)
		var at: Vector3 = JOINTS[joint][1]
		var out := (at - Vector3(0, 0.40, 0.14)).normalized()
		var side := out.cross(Vector3.BACK).normalized()
		var up := side.cross(out)
		fur.tube([at - out * 0.18, at + out * 0.02, at + out * 0.12, at + out * 0.155], [0.23, 0.20, 0.13, 0.03], INK, 9)
		# Skin drawn tight over a skull: pale, with three holes torn in it.
		var rim := []
		for j in 11:
			var a := TAU * j / 11.0
			var r: float = [0.098, 0.088, 0.104, 0.092, 0.086, 0.100, 0.082, 0.074, 0.088, 0.102, 0.090][j]
			rim.append(at + out * 0.135 + side * cos(a) * r * 0.80 + up * sin(a) * r * 1.10)
		for j in 11:
			fur.tri(at + out * 0.172, rim[j], rim[(j + 1) % 11], BONE, at)
		for s: float in [-1.0, 1.0]:
			fur.gem(at + out * 0.150 + side * s * 0.036 + up * 0.026, out, 0.030, INK)
			for f in 3:
				var root := at + out * 0.06 + side * s * (0.150 + 0.028 * f) + up * (-0.06 + 0.045 * f)
				bone.tube([root - up * 0.02, root + out * 0.055 + up * 0.04, root + out * 0.05 + up * (0.085 + 0.02 * (f % 2))], [0.016, 0.018, 0.006], BONE, 4)
		fur.gem(at + out * 0.150 - up * 0.050, out, 0.046, INK)


static func _head(fur: Flesh, bone: Flesh) -> void:
	fur.on("head")
	bone.on("head")
	var n := 16
	for i in SKULL.size() - 1:
		var heart := Vector3(0, SKULL[i][1], (SKULL[i][0] + SKULL[i + 1][0]) * 0.5)
		for k in n:
			fur.quad(_hide(SKULL[i], TAU * k / n, 0.0), _hide(SKULL[i], TAU * (k + 1) / n, 0.0), _hide(SKULL[i + 1], TAU * (k + 1) / n, 0.0), _hide(SKULL[i + 1], TAU * k / n, 0.0), INK, heart)
	for k in n:
		fur.tri(Vector3(0, 0.43, -1.08), _hide(SKULL[8], TAU * k / n, 0.0), _hide(SKULL[8], TAU * (k + 1) / n, 0.0), INK, Vector3(0, 0.4, -0.9))
	# The roof of the mouth.
	for i in range(2, 7):
		for k in 5:
			var a0 := lerpf(-PI + 0.4, -0.4, k / 5.0)
			var a1 := lerpf(-PI + 0.4, -0.4, (k + 1) / 5.0)
			fur.foe_ink = INK
			fur.quad(_hide(SKULL[i], a0, 0.004), _hide(SKULL[i], a1, 0.004), _hide(SKULL[i + 1], a1, 0.004), _hide(SKULL[i + 1], a0, 0.004), INK if k % 2 else RED, Vector3(0, SKULL[i][1], SKULL[i][0]))
			fur.foe_ink = null
	# A blunt wet nose, split.
	fur.gem(Vector3(0, 0.470, -1.055), Vector3(0, 0.75, -0.7).normalized(), 0.085, INK)
	for flank: float in [-1.0, 1.0]:
		# The lip rolled up off the teeth, and the wrinkles it makes.
		fur.tube([_skin(-0.74, _side(-0.35, flank), 0.0, SKULL), _skin(-0.88, _side(-0.20, flank), 0.015, SKULL), _skin(-0.98, _side(-0.10, flank), 0.015, SKULL), _skin(-1.04, _side(-0.35, flank), 0.0, SKULL)],
			[0.02, 0.055, 0.060, 0.02], INK, 6)
		for c: Array in [[-1.00, 0.46, -0.91, 0.86, 0.016], [-0.95, 0.36, -0.84, 0.78, 0.019], [-0.88, 0.30, -0.79, 0.58, 0.014],
				[-0.80, 1.36, -0.60, 1.30, 0.016], [-0.64, 0.60, -0.50, 0.34, 0.024], [-0.62, 0.96, -0.50, 0.84, 0.018], [-0.72, 0.30, -0.58, 0.12, 0.020]]:
			_sliver(fur, c[0], _side(c[1], flank), c[2], _side(c[3] + 0.04 * flank, flank), c[4], BONE, 0.0, SKULL, 0.010)
		# Small greedy eyes a long way apart, in a pale crease, under a black lid.
		var up := _side(0.98, flank)
		var eye := _skin(-0.70, up, 0.010, SKULL)
		var look := (_normal(-0.70, up, SKULL) + Vector3(0, 0.35, -0.35)).normalized()
		var across := look.cross(Vector3.FORWARD).normalized() * flank
		fur.gem(eye - look * 0.004, look, 0.098, INK)
		fur.foe_ink = FOE
		fur.gem(eye + look * 0.040 + Vector3(0, 0, -0.012), look, 0.066, RED)
		fur.foe_ink = null
		fur.gem(eye + look * 0.084 + Vector3(-flank * 0.006, 0, -0.020), look, 0.022, INK)
		# Crow's feet, outside only.
		for j in 3:
			var from := eye + Vector3(flank * 0.085, -0.004, 0.02 - 0.035 * j)
			fur.tri(from + Vector3(0, 0.012, 0.012), from + Vector3(0, 0.012, -0.012), from + Vector3(flank * (0.085 + 0.02 * (j % 2)), -0.035, 0.05 - 0.05 * j), BONE, from + Vector3(0, -1, 0))
		# The brow comes down over the eye to the snout.
		fur.tube([eye + Vector3(flank * 0.17, -0.02, 0.10), eye + Vector3(flank * 0.07, 0.055, 0.085), eye + Vector3(-flank * 0.05, 0.065, 0.035), eye + Vector3(-flank * 0.115, 0.030, -0.085)],
			[0.015, 0.060, 0.058, 0.012], INK, 6)
		fur.tri(eye + Vector3(flank * 0.10, 0.100, 0.10), eye + Vector3(-flank * 0.02, 0.130, 0.050), eye + Vector3(-flank * 0.01, 0.112, 0.092), BONE, eye)
		fur.tri(eye + Vector3(-flank * 0.095, 0.085, -0.035), eye + Vector3(-flank * 0.02, 0.130, 0.050), eye + Vector3(-flank * 0.01, 0.112, 0.092), BONE, eye)
		# The two great ones in front, one of them broken off.
		var from := Vector3(flank * 0.066, 0.405, -0.99)
		var long := 0.34 if flank < 0.0 else 0.25
		bone.tube([from + Vector3(0, 0.02, 0.02), from + Vector3(flank * 0.004, -0.005, -0.10), from + Vector3(flank * 0.012, -long * 0.36, -0.175), from + Vector3(flank * 0.020, -long, -0.185)], [0.058, 0.066, 0.062, 0.030 if flank < 0.0 else 0.046], BONE, 5)
		# And a crooked few along the lip.
		for t: Array in [[-0.93, 0.13, 0.040], [-0.84, 0.17, 0.046], [-0.75, 0.10, 0.036]]:
			var root := _skin(t[0], _side(-0.42, flank), -0.01, SKULL)
			var long2: float = t[1] * (1.0 if flank > 0.0 else 0.8 + 0.5 * absf(t[0] + 0.84) * 4.0)
			bone.tube([root + Vector3(0, 0.03, 0), root + Vector3(flank * 0.05, -long2 * 0.3, -0.01), root + Vector3(flank * 0.075, -long2, -0.03)], [t[2], t[2] * 0.95, 0.006], BONE, 4)
		for k in 3:
			var whisker := _skin(-0.98, _side(0.25 + 0.2 * k, flank), 0.004, SKULL)
			fur.tri(whisker - Vector3(0, 0, 0.014), whisker + Vector3(0, 0, 0.014), whisker + Vector3(flank * (0.40 - 0.05 * k), 0.07 + 0.05 * k, -0.10 + 0.12 * k), BONE, whisker + Vector3.DOWN)


## Round the lower lip from the right corner, over the chin, to the left one.
static func _lip(t: float, r: float) -> Vector3:
	var a := PI * t
	var wide := signf(cos(a)) * pow(absf(cos(a)), 0.78)
	var far := pow(sin(a), 0.82)
	# Crooked: the left corner hangs lower and farther back than the right one.
	var lump := 1.0 + 0.035 * sin(a * 5.0 + 1.0)
	return Vector3(wide * 0.445 * r * lump, 0.335 + 0.10 * pow(absf(cos(a)), 2.0) - 0.02 * wide - 0.04 * far, -0.50 - far * (0.80 * r - 0.04 * wide))


## The trap: red and ridged down to a black hole, teeth of every length round it,
## two tusks at the corners.
static func _jaw(fur: Flesh, bone: Flesh) -> void:
	fur.on("jaw")
	bone.on("jaw")
	var n := 26
	var heart := Vector3(0, 0.22, -0.80)
	# The lip is a roll of fat; the chin and the keel under it.
	var rows := [[0.90, 0.015], [0.98, 0.045], [1.07, 0.030], [1.12, -0.035], [1.06, -0.12], [0.80, -0.22], [0.40, -0.26]]
	for i in rows.size() - 1:
		for k in n:
			var p := []
			for c: Array in [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]:
				p.append(_lip(c[1] / float(n), rows[c[0]][0]) + Vector3.UP * rows[c[0]][1])
			fur.quad(p[0], p[1], p[2], p[3], INK, heart)
	for s in 2:
		var edge := []
		for row: Array in rows:
			edge.append(_lip(float(s), row[0]) + Vector3.UP * row[1])
		for i in rows.size() - 1:
			fur.tri(edge[i], edge[i + 1], Vector3(0, 0.24, -0.46), INK, heart)
	# The gullet.
	var well := Vector3(0, 0.0, -0.80)
	var last := []
	for ring: Array in [[0.91, 0.34], [0.80, 0.275], [0.66, 0.235], [0.50, 0.205], [0.32, 0.185], [0.02, 0.17]]:
		var now := []
		for k in n + 1:
			var p := _lip(k / float(n), 1.0)
			p = well.lerp(Vector3(p.x, 0, p.z), ring[0])
			p.y = ring[1] + 0.05 * absf(p.x)
			now.append(p)
		if last.size() > 0:
			for k in n:
				var deep: float = ring[0]
				var ridge := k % 4 == 1 or (k % 4 == 2 and deep < 0.60) or (k % 8 == 5 and deep < 0.75)
				# Turned, only its lip is in the enemy's ink; down in the black the ridges are cut.
				fur.foe_ink = (INK if ridge else FOE) if deep > 0.70 else (BONE if k % 4 == 1 and deep > 0.40 else INK)
				fur.quad(last[k], last[k + 1], now[k + 1], now[k], INK if deep < 0.40 or ridge else RED, well + Vector3.DOWN * 3.0)
				fur.foe_ink = null
		last = now
	# The gum, a line the knife left, broken.
	for k in n:
		if k % 6 == 4 or k % 11 == 2:
			continue
		fur.quad(_lip(k / float(n), 0.955) + Vector3.UP * 0.048, _lip((k + 1) / float(n), 0.955) + Vector3.UP * 0.048, _lip((k + 1) / float(n), 0.995) + Vector3.UP * 0.056, _lip(k / float(n), 0.995) + Vector3.UP * 0.056, BONE, heart)
	# Teeth: where, length, width, how far out it leans.
	for t: Array in [[0.075, 0.13, 0.046, 0.2], [0.15, 0.19, 0.052, 0.5], [0.215, 0.12, 0.044, 0.1], [0.285, 0.23, 0.060, 0.2], [0.36, 0.14, 0.050, -0.1], [0.425, 0.17, 0.052, -0.3],
			[0.575, 0.13, 0.050, -0.2], [0.645, 0.25, 0.062, -0.3], [0.72, 0.12, 0.046, 0.1], [0.785, 0.17, 0.052, 0.4], [0.86, 0.22, 0.056, 0.2], [0.925, 0.12, 0.042, 0.3]]:
		var root := _lip(t[0], 0.95) + Vector3.UP * 0.02
		var out := _lip(t[0], 1.2) - _lip(t[0], 0.8)
		out.y = 0.0
		out = out.normalized()
		var way: Vector3 = (Vector3.UP + out * (t[3] + 0.5)).normalized()
		bone.tube([root - way * 0.05, root + way * t[1] * 0.25, root + way * t[1] * 0.62 - out * t[1] * 0.06, root + way * t[1] - out * t[1] * 0.20], [t[2] * 0.95, t[2], t[2] * 0.62, 0.006], BONE, 5)
	for flank: float in [-1.0, 1.0]:
		var big := 1.0 if flank > 0.0 else 0.80
		var root := _lip(0.13 if flank > 0.0 else 0.87, 1.06) + Vector3.UP * 0.0
		bone.tube([root + Vector3(-flank * 0.02, -0.05, 0.02), root + Vector3(flank * 0.08, 0.02, -0.01) * big, root + Vector3(flank * 0.15, 0.10, -0.05) * big, root + Vector3(flank * 0.175, 0.20, -0.13) * big, root + Vector3(flank * 0.15, 0.27, -0.23) * big], [0.066, 0.070, 0.058, 0.038, 0.004], BONE, 6)
		# Jowls: sacks at the corners.
		var jowl := "jowl_l" if flank < 0.0 else "jowl_r"
		fur.on(jowl)
		var at: Vector3 = JOINTS[jowl][1]
		fur.tube([at + Vector3(-flank * 0.02, 0.05, 0.24), at + Vector3(flank * 0.03, 0.03, 0.14), at + Vector3(flank * 0.07, -0.02, 0.02), at + Vector3(flank * 0.06, -0.06, -0.12), at + Vector3(0, -0.05, -0.22)], [0.03, 0.13, 0.15, 0.12, 0.02], INK, 9)
		for k in 3:
			var p := at + Vector3(flank * (0.165 - 0.010 * k), 0.085 - 0.02 * k, 0.12 - 0.085 * k)
			fur.tri(p + Vector3(-flank * 0.03, 0.035, 0.055), p + Vector3(flank * 0.018, 0.004, 0.0), p + Vector3(-flank * 0.004, -0.05, -0.07 + 0.02 * k), BONE, at)
		fur.on("jaw")
	# Slaver: two ropes of it over the chin.
	for c: Array in [[0.40, 0.15], [0.66, 0.21]]:
		var root := _lip(c[0], 1.10)
		bone.tube([root + Vector3(0, 0.03, 0.02), root + Vector3(0, -0.04, -0.03), root + Vector3(0.01, -0.04 - c[1] * 0.6, -0.04), root + Vector3(0.0, -0.04 - c[1], -0.03)], [0.022, 0.014, 0.020, 0.004], BONE, 4)
	# The chin's cuts.
	for c: Array in [[0.30, 0.026, 0.13], [0.44, 0.032, 0.17], [0.52, 0.022, 0.10], [0.70, 0.030, 0.15]]:
		var from := _lip(c[0], 1.085) + Vector3.UP * 0.004
		var tip: Vector3 = _lip(c[0] + 0.02, 1.105) + Vector3.DOWN * c[2]
		var along: Vector3 = (_lip(c[0] + 0.02, 1.1) - _lip(c[0] - 0.02, 1.1)).normalized() * c[1]
		var mid := from.lerp(tip, 0.35) + (from - heart).normalized() * 0.012
		fur.tri(from, mid + along, mid - along, BONE, heart)
		fur.tri(tip, mid + along, mid - along, BONE, heart)
	fur.on("tongue")
	var row_last := []
	for k in 7:
		var t := k / 6.0
		var w: float = [0.11, 0.14, 0.15, 0.145, 0.13, 0.09, 0.02][k]
		var hump := 0.05 * sin(t * PI)
		var z := -0.66 - 0.46 * t
		var row := [Vector3(-w, 0.235 + hump * 0.5, z), Vector3(-w * 0.12, 0.250 + hump, z - 0.01), Vector3(w * 0.12, 0.250 + hump, z - 0.01), Vector3(w, 0.235 + hump * 0.5, z)]
		if k > 0:
			for j in 3:
				# A furrow down the middle, and black at the root.
				fur.foe_ink = BONE if j == 1 and k > 1 and k < 6 else INK
				fur.quad(row_last[j], row[j], row[j + 1], row_last[j + 1], INK if (j == 1 and k < 6) or k == 1 else RED, Vector3(0, 0.0, -0.8))
				fur.foe_ink = null
		row_last = row


## An ear: a thick ragged dish, black, with the veins cut out of it; one is in rags.
static func _ear(fur: Flesh, flank: float) -> void:
	var joint := "ear_l" if flank < 0.0 else "ear_r"
	fur.on(joint)
	var root: Vector3 = JOINTS[joint][1]
	var face := Vector3(flank * 0.20, 0.80, -0.56).normalized()
	var out := Vector3(flank * 0.86, 0.34, 0.42)
	out = (out - face * out.dot(face)).normalized()
	var across := face.cross(out)
	var r := 0.190
	var ragged := [1.0, 0.94, 1.04, 0.90, 1.0, 0.86, 1.0, 0.96, 0.90, 1.02, 0.94, 1.04, 0.92] if flank < 0.0 else [1.0, 0.52, 0.94, 0.98, 1.04, 0.88, 1.0, 0.94, 1.0, 0.90, 0.62, 1.06, 0.60]
	var rim := []
	var mid := root + out * r * 0.86
	var n := 13
	for k in n:
		var a := TAU * k / n
		rim.append(mid + (out * (cos(a) + 0.18 * maxf(0.0, cos(a))) + across * sin(a) * 0.82) * r * ragged[k] + face * 0.012)
	for k in n:
		fur.tri(mid - face * 0.06, rim[k], rim[(k + 1) % n], INK, mid + face)
		fur.tri(mid + face * 0.004, rim[k], rim[(k + 1) % n], INK, mid - face)
	fur.tube([root - out * 0.06 - face * 0.03, mid - out * r * 0.5 - face * 0.03], [0.075, 0.065], INK, 6)
	var from := mid - out * r * 0.62 + face * 0.02
	for c: Array in [[-0.72, 1.02, 0.026], [-0.34, 1.30, 0.036], [0.04, 1.44, 0.044], [0.42, 1.16, 0.034], [0.80, 0.90, 0.024]]:
		var dir := out * cos(c[0]) + across * sin(c[0])
		var long: float = r * c[1] * (1.0 if flank < 0.0 else 0.78)
		var side: Vector3 = face.cross(dir) * c[2]
		var tip := from + dir * long + face * 0.018
		var belly := from + dir * long * 0.64 + face * 0.024
		fur.tri(from + dir * r * 0.2, belly + side, belly - side, BONE, belly - face)
		fur.tri(tip, belly + side, belly - side, BONE, belly - face)


static func _legs(fur: Flesh, bone: Flesh, flank: float) -> void:
	var paw := "paw_l" if flank < 0.0 else "paw_r"
	var foot := "foot_l" if flank < 0.0 else "foot_r"
	var shoulder := Vector3(flank * 0.36, 0.42, -0.22)
	var hand: Vector3 = JOINTS[paw][1]
	var elbow := shoulder.lerp(hand, 0.48) + Vector3(flank * 0.11, 0.06, 0.13)
	fur.bind = _limb("chest", paw, shoulder, hand)
	fur.tube([shoulder + Vector3(-flank * 0.10, 0.06, 0.0), shoulder + Vector3(flank * 0.03, 0.02, 0.02), elbow, shoulder.lerp(hand, 0.80) + Vector3(flank * 0.02, 0.02, 0.02), hand + Vector3(0, 0.01, 0)], [0.16, 0.19, 0.145, 0.10, 0.075], INK, 9)
	# Hair off the elbow, two cuts down the arm.
	_lock(fur, elbow, Vector3(flank * 0.7, -0.2, 0.7).normalized(), Vector3(0, -0.5, 0.4), 0.20, 0.07, 0.0)
	for c: Array in [[0.10, 0.34, 0.030], [0.36, 0.62, 0.024]]:
		var p0 := shoulder.lerp(elbow, c[0] * 1.5) + Vector3(flank * 0.11, 0.135, -0.02)
		var p1 := shoulder.lerp(elbow, c[1] * 1.5) + Vector3(flank * 0.11, 0.095, -0.02)
		var pm := p0.lerp(p1, 0.4) + Vector3(flank * 0.012, 0.016, 0)
		fur.tri(p0, pm + Vector3(0, 0, c[2]), pm - Vector3(0, 0, c[2]), BONE, pm - Vector3(flank * 0.4, 1, 0))
		fur.tri(p1, pm + Vector3(0, 0, c[2]), pm - Vector3(0, 0, c[2]), BONE, pm - Vector3(flank * 0.4, 1, 0))
	fur.on(paw)
	bone.on(paw)
	# Hands as big as faces: four black fingers spread to grab, a long claw on each.
	var palm := hand + Vector3(flank * 0.02, 0.02, -0.07)
	fur.tube([hand + Vector3(0, 0.02, 0.06), hand + Vector3(0, 0.02, 0.0), palm, palm + Vector3(0, 0, -0.07)], [0.05, 0.085, 0.115, 0.06], INK, 8)
	for digit in 4:
		var spread := (digit - 1.5) / 1.5
		var dir := Vector3(flank * (0.22 + 0.80 * spread), 0, -1.0).normalized()
		var long: float = [0.15, 0.21, 0.18, 0.13][digit]
		var root := palm + Vector3(flank * spread * 0.075, 0.0, -0.03)
		var knuckle := root + dir * long * 0.6 + Vector3.UP * 0.045
		var end := root + dir * long + Vector3.UP * 0.005
		fur.tube([root, knuckle, end], [0.042, 0.042, 0.032], INK, 5)
		bone.tube([end - dir * 0.02 + Vector3.UP * 0.012, end + dir * 0.06 + Vector3.UP * 0.02, end + dir * 0.15 + Vector3.DOWN * 0.035], [0.030, 0.034, 0.004], BONE, 4)

	var hip := Vector3(flank * 0.36, 0.36, 0.36)
	var heel: Vector3 = JOINTS[foot][1]
	fur.bind = _limb("hips", foot, hip, heel)
	fur.tube([hip + Vector3(-flank * 0.03, 0.06, 0.14), hip + Vector3(flank * 0.08, 0.02, 0.04), hip.lerp(heel, 0.55) + Vector3(flank * 0.08, 0.07, -0.08), heel + Vector3(0, 0.05, -0.02), heel], [0.10, 0.23, 0.20, 0.095, 0.05], INK, 9)
	# The great muscle of the haunch, three cuts round it.
	for c: Array in [[0.16, 0.13, 0.18, 0.026], [0.30, 0.04, 0.15, 0.032], [0.46, -0.05, 0.11, 0.022]]:
		var p0 := hip.lerp(heel, c[0]) + Vector3(flank * 0.17, 0.20 - 0.12 * c[0], c[1] + 0.07)
		var p1 := p0 + Vector3(flank * 0.07, -0.085, -c[2])
		var pm := p0.lerp(p1, 0.45) + Vector3(flank * 0.022, 0.030, 0)
		fur.tri(p0, pm + Vector3(flank * c[3], 0, c[3] * 0.6), pm - Vector3(flank * c[3], 0, c[3] * 0.6), BONE, pm - Vector3(flank * 0.6, 1, 0))
		fur.tri(p1, pm + Vector3(flank * c[3], 0, c[3] * 0.6), pm - Vector3(flank * c[3], 0, c[3] * 0.6), BONE, pm - Vector3(flank * 0.6, 1, 0))
	fur.on(foot)
	bone.on(foot)
	var ahead := Vector3(flank * 0.36, 0, -1.0).normalized()
	var ball := heel + ahead * 0.18
	fur.tube([heel - ahead * 0.05 + Vector3.UP * 0.02, heel, ball, ball + ahead * 0.06], [0.02, 0.075, 0.085, 0.045], INK, 6)
	for k in 4:
		var dir := ahead.rotated(Vector3.UP, lerpf(-0.7, 0.7, k / 3.0))
		var long: float = [0.11, 0.16, 0.14, 0.10][k]
		fur.tube([ball, ball + dir * long * 0.6 + Vector3.UP * 0.03, ball + dir * long], [0.038, 0.038, 0.028], INK, 5)
		bone.tube([ball + dir * (long - 0.02) + Vector3.UP * 0.012, ball + dir * (long + 0.05) + Vector3.UP * 0.012, ball + dir * (long + 0.12) + Vector3.DOWN * 0.03], [0.026, 0.028, 0.004], BONE, 4)


## Bare and ringed like any rat's tail, and as thick as an arm at the root.
static func _tail(bone: Flesh) -> void:
	bone.bind = _tail_share
	var path := []
	var widths := []
	for k in TAIL * 2 + 1:
		var i := mini(floori(k * 0.5), TAIL - 1)
		path.append(tail_at(i).lerp(tail_at(i + 1), (k - i * 2) * 0.5))
		widths.append(lerpf(0.112, 0.010, pow(k / float(TAIL * 2), 0.8)))
	path[0] -= Vector3(0, 0, 0.06)
	for k in path.size() - 1:
		var share: float = [0.36, 0.28, 0.44, 0.30, 0.34, 0.50, 0.26][k % 7]
		var cut: Vector3 = path[k].lerp(path[k + 1], share)
		bone.tube([path[k], cut], [widths[k] * 0.84, widths[k] * 0.88], INK, 8)
		bone.tube([cut, cut.lerp(path[k + 1], 0.5), path[k + 1]], [widths[k] * 1.02, widths[k] * 1.06, widths[k + 1] * 0.94], BONE, 8)


static func _tail_share(p: Vector3) -> Dictionary:
	for k in TAIL:
		if p.z <= tail_at(k + 1).z or k == TAIL - 1:
			var t := clampf(inverse_lerp(tail_at(k).z, tail_at(k + 1).z, p.z), 0.0, 1.0)
			# Bends at the joints, not between them.
			var near := maxf(0.0, t - 0.7) / 0.6
			if k < TAIL - 1 and near > 0.0:
				return {"tail_%d" % k: 1.0 - near, "tail_%d" % (k + 1): near}
			return {"tail_%d" % k: 1.0}
	return {"tail_0": 1.0}


# ------------------------------------------------------------------- what he brings up
## A rat that was down there for a while: a black head and shoulders, then bare
## ribs, and the tail still on.
static func half_eaten(figures: Node) -> ArrayMesh:
	var fur := Shrouds.Block.new()
	var bone := Shrouds.Block.new()
	fur.tube([Vector3(0, 0, -0.62), Vector3(0, 0.02, -0.46), Vector3(0, 0.04, -0.26), Vector3(0, 0.04, -0.06), Vector3(0, 0.02, 0.04)], [0.03, 0.13, 0.20, 0.19, 0.05], INK, 9)
	for s: float in [-1.0, 1.0]:
		fur.gem(Vector3(s * 0.11, 0.14, -0.40), Vector3(s * 0.6, 1, -0.2).normalized(), 0.055, RED)
		fur.tube([Vector3(s * 0.10, 0.14, -0.24), Vector3(s * 0.22, 0.22, -0.20), Vector3(s * 0.27, 0.22, -0.22)], [0.05, 0.10, 0.02], INK, 6)
		bone.tri(Vector3(s * 0.02, -0.02, -0.60), Vector3(s * 0.07, -0.02, -0.56), Vector3(s * 0.05, -0.16, -0.66), BONE, Vector3(0, 0.1, -0.4))
		for k in 4:
			var z := 0.04 + 0.12 * k
			bone.tube([Vector3(0, 0.12, z), Vector3(s * (0.19 - 0.02 * k), 0.08, z + 0.03), Vector3(s * (0.16 - 0.02 * k), -0.10, z + 0.02)], [0.032, 0.034, 0.018], BONE, 4)
	bone.tube([Vector3(0, 0.10, -0.04), Vector3(0, 0.12, 0.24), Vector3(0, 0.08, 0.50)], [0.045, 0.045, 0.035], BONE, 5)
	bone.tube([Vector3(0, 0.08, 0.50), Vector3(0.10, 0.06, 0.74), Vector3(-0.06, 0.04, 0.98), Vector3(0.04, 0.03, 1.15)], [0.035, 0.032, 0.026, 0.008], BONE, 4)
	fur.gem(Vector3(0, 0.06, 0.02), Vector3(0, 0.2, 1).normalized(), 0.16, RED)
	return Rats._bind(figures, fur, bone, 0.06, Rats.LIFT)


## The tail of what he is chewing.
static func slurp(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var path: Array[Vector3] = [Vector3.ZERO, Vector3(0.03, -0.02, -0.14), Vector3(-0.02, -0.10, -0.26), Vector3(0.05, -0.16, -0.38), Vector3(0.0, -0.16, -0.50)]
	b.tube(path, [0.034, 0.032, 0.027, 0.020, 0.005], BONE, 5)
	var mesh := ArrayMesh.new()
	var bone: ShaderMaterial = figures.ink(Color.WHITE, INK, 0.02)
	bone.set_shader_parameter("flat_tones", true)
	bone.set_shader_parameter("lift", Rats.LIFT)
	bone.set_shader_parameter("window_radius", 0.0)
	(bone.next_pass as ShaderMaterial).set_shader_parameter("lift", Rats.LIFT - 0.02)
	(bone.next_pass as ShaderMaterial).set_shader_parameter("window_radius", 0.0)
	b.commit(mesh, bone)
	return mesh


## A torn black spot: where he is, while he is in the air.
static func spot(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	for k in 21:
		var a := TAU * k / 21
		var c := TAU * (k + 1) / 21
		var r0: float = 1.0 + [0.04, -0.10, 0.07, -0.03, 0.11, -0.07, 0.02][k % 7]
		var r1: float = 1.0 + [0.04, -0.10, 0.07, -0.03, 0.11, -0.07, 0.02][(k + 1) % 7]
		b.tri(Vector3.ZERO, Vector3(cos(a) * r0 * 0.62, 0, sin(a) * r0), Vector3(cos(c) * r1 * 0.62, 0, sin(c) * r1), INK, Vector3.DOWN)
	var mesh := ArrayMesh.new()
	var plain: ShaderMaterial = figures.ink(Color.WHITE, INK, 0.0)
	plain.set_shader_parameter("flat_tones", true)
	b.commit(mesh, plain)
	return mesh
