extends RefCounted
## The Glutton, cut as one block at his fattest: a sack of a rat on four short
## legs, a lower jaw that sticks out past his snout so that the grin shows from
## above, a gut, and a tail as thick as an arm. He is one rat and stands in the
## middle of the page, so he is cut once and bent by joints (king.gd poses them),
## and the joints that carry nothing but fat make him lean again.
## -Z is forward, the feet stand on zero, nose to rump is about 1.7.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const BONE := Shrouds.BONE
const GREY := Shrouds.GREY
const INK := Shrouds.INK
const RED := Shrouds.RED
const TAIL := 9

## joint -> [parent, place]
const JOINTS := {
	"ground": ["", Vector3.ZERO],
	"root": ["ground", Vector3(0, 0.40, 0.10)],
	"hips": ["root", Vector3(0, 0.38, 0.36)],
	"chest": ["root", Vector3(0, 0.40, -0.16)],
	"neck": ["chest", Vector3(0, 0.43, -0.44)],
	"head": ["neck", Vector3(0, 0.45, -0.56)],
	"jaw": ["head", Vector3(0, 0.35, -0.64)],
	"tongue": ["jaw", Vector3(0, 0.30, -0.74)],
	"ear_l": ["head", Vector3(-0.20, 0.60, -0.60)],
	"ear_r": ["head", Vector3(0.20, 0.60, -0.60)],
	# Fat: nothing hangs on these.
	"gut": ["root", Vector3(0, 0.36, 0.12)],
	"hump": ["chest", Vector3(0, 0.42, -0.06)],
	"rump": ["hips", Vector3(0, 0.38, 0.40)],
	"throat": ["neck", Vector3(0, 0.40, -0.46)],
	"jowl_l": ["head", Vector3(-0.20, 0.42, -0.70)],
	"jowl_r": ["head", Vector3(0.20, 0.42, -0.70)],
	"kick_0": ["root", Vector3(0.40, 0.52, 0.16)],
	"kick_1": ["root", Vector3(-0.42, 0.50, 0.02)],
	"kick_2": ["root", Vector3(-0.10, 0.72, 0.26)],
	# Feet stand where they are put.
	"paw_l": ["ground", Vector3(-0.46, 0.06, -0.44)],
	"paw_r": ["ground", Vector3(0.46, 0.06, -0.44)],
	"foot_l": ["ground", Vector3(-0.56, 0.06, 0.30)],
	"foot_r": ["ground", Vector3(0.56, 0.06, 0.30)],
}

## Along the body: z, middle, half width, up, down.
const RINGS := [[0.68, 0.35, 0.08, 0.08, 0.08], [0.62, 0.36, 0.24, 0.20, 0.19], [0.50, 0.38, 0.40, 0.31, 0.30], [0.36, 0.40, 0.51, 0.39, 0.36], [0.22, 0.42, 0.57, 0.43, 0.39],
	[0.08, 0.43, 0.58, 0.45, 0.40], [-0.06, 0.43, 0.54, 0.45, 0.38], [-0.18, 0.43, 0.47, 0.42, 0.34], [-0.30, 0.43, 0.39, 0.37, 0.28], [-0.41, 0.44, 0.31, 0.31, 0.23], [-0.50, 0.45, 0.26, 0.25, 0.19], [-0.58, 0.46, 0.23, 0.21, 0.16]]
const SKULL := [[-0.48, 0.45, 0.13, 0.13, 0.10], [-0.56, 0.46, 0.20, 0.19, 0.13], [-0.65, 0.47, 0.245, 0.20, 0.13], [-0.74, 0.465, 0.25, 0.185, 0.12], [-0.83, 0.445, 0.205, 0.150, 0.10],
	[-0.92, 0.42, 0.160, 0.118, 0.08], [-1.00, 0.405, 0.125, 0.092, 0.06], [-1.06, 0.395, 0.085, 0.064, 0.045], [-1.09, 0.39, 0.04, 0.03, 0.03]]
const SIDES := 22


static func tail_at(k: int) -> Vector3:
	return [Vector3(0, 0.30, 0.62), Vector3(0, 0.20, 0.80), Vector3(0, 0.12, 0.97), Vector3(0, 0.085, 1.14), Vector3(0, 0.07, 1.31), Vector3(0, 0.06, 1.47), Vector3(0, 0.055, 1.62),
		Vector3(0, 0.05, 1.76), Vector3(0, 0.045, 1.89), Vector3(0, 0.04, 2.00)][k]


## A Block whose every corner knows the joints that carry it.
class Flesh extends Shrouds.Block:
	var names: Array[String] = []
	var joints := PackedInt32Array()
	var weights := PackedFloat32Array()
	var bind := Callable()              # place -> {joint: share}

	func tri(a: Vector3, b: Vector3, c: Vector3, ink: Color, heart: Vector3) -> void:
		super(a, b, c, ink, heart)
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

	func arrays() -> Array:
		if _normals.is_empty():
			prepare()
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX] = points
		out[Mesh.ARRAY_NORMAL] = _normals
		out[Mesh.ARRAY_COLOR] = colors
		out[Mesh.ARRAY_BONES] = joints
		out[Mesh.ARRAY_WEIGHTS] = weights
		return out

	func on(joint: String) -> void:
		bind = func(_p: Vector3) -> Dictionary: return {joint: 1.0}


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
	var line := [["hips", 0.44], ["root", 0.10], ["chest", -0.22], ["neck", -0.50]]
	if p.z >= 0.44:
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
	var up := clampf((p.y - 0.42) / 0.44, -1.0, 1.0)
	var fat := {"gut": 0.90 * _bell(p.z, 0.12, 0.34) * lerpf(1.0, 0.34, smoothstep(0.15, 0.95, up)), "rump": 0.75 * _bell(p.z, 0.50, 0.17),
		"hump": 0.80 * _bell(p.z, -0.10, 0.24) * smoothstep(0.10, 0.85, up), "throat": 0.9 * _bell(p.z, -0.49, 0.10)}
	var best := fat.keys()
	best.sort_custom(func(a: String, b: String) -> bool: return fat[a] > fat[b])
	var first: float = fat[best[0]]
	var second: float = minf(fat[best[1]], 1.0 - first)
	for key: String in out:
		out[key] *= 1.0 - first - second
	out[best[0]] = first
	out[best[1]] = second
	return out


static func _limb(root: String, foot: String, from: Vector3, to: Vector3) -> Callable:
	return func(p: Vector3) -> Dictionary:
		var t := clampf((p - from).dot(to - from) / (to - from).length_squared(), 0.0, 1.0)
		t = smoothstep(0.15, 0.95, t)
		return {root: 1.0 - t, foot: t}


static func _ring(row: Array, k: int, sides: int, grow := 0.0) -> Vector3:
	var a := TAU * k / sides
	return _hide(row, a, grow)


static func _hide(row: Array, a: float, grow: float) -> Vector3:
	var s := sin(a)
	# The belly hangs: fullest a little under the middle.
	var sag := 1.0 + 0.07 * maxf(0.0, -s) * (1.0 - absf(s)) * 3.0
	return Vector3(cos(a) * (float(row[2]) + grow) * sag, float(row[1]) + s * ((float(row[3]) if s > 0.0 else float(row[4])) + grow), row[0])


## A place on the trunk between its rings: `z`, and `a` round it.
static func _skin(z: float, a: float, grow: float, rows: Array = RINGS) -> Vector3:
	for i in rows.size() - 1:
		if z <= rows[i][0] and z >= rows[i + 1][0]:
			return _hide(rows[i], a, grow).lerp(_hide(rows[i + 1], a, grow), inverse_lerp(rows[i][0], rows[i + 1][0], z))
	return _hide(rows[0] if z > rows[0][0] else rows[-1], a, grow)


static func _out(a: float) -> Vector3:
	return Vector3(cos(a), sin(a), 0.0)


## The fur and the bone of him, ready to be inked. Any thread may cut them.
static func cut() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var fur := Flesh.new()
	var bone := Flesh.new()
	for b: Flesh in [fur, bone]:
		b.names = names()
	_body(fur, rng)
	_kicks(fur, bone)
	_head(fur, bone, rng)
	_jaw(fur, bone)
	for flank: float in [-1.0, 1.0]:
		_ear(fur, bone, flank)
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
			b.quad(_ring(RINGS[i], k, SIDES), _ring(RINGS[i], k + 1, SIDES), _ring(RINGS[i + 1], k + 1, SIDES), _ring(RINGS[i + 1], k, SIDES), INK, heart)
	for k in SIDES:
		b.tri(Vector3(0, 0.35, 0.71), _ring(RINGS[0], k, SIDES), _ring(RINGS[0], k + 1, SIDES), INK, Vector3(0, 0.4, 0.3))
	# The belly has outgrown its fur: bare grey skin low on both flanks, its upper
	# edge torn into the coat, with pale marks where it stretched.
	for flank: float in [-1.0, 1.0]:
		var steps := 13
		for k in steps:
			var z0 := lerpf(0.46, -0.24, k / float(steps))
			var z1 := lerpf(0.46, -0.24, (k + 1.0) / steps)
			var arch := sin(PI * (k + 0.5) / steps)
			var top := -0.10 + 0.74 * arch + (0.15 if k % 3 == 1 else 0.0)
			var low := -0.95
			var mid := lerpf(top, low, 0.5)
			var g := 0.012
			for pair: Array in [[top, mid], [mid, low]]:
				b.quad(_skin(z0, _side(pair[0], flank), g), _skin(z1, _side(pair[0] - 0.05, flank), g), _skin(z1, _side(pair[1], flank), g), _skin(z0, _side(pair[1], flank), g), GREY, Vector3(0, 0.4, z0))
			if k % 2 == 0 and k > 1 and k < steps - 2:
				_leaf(b, z0, _side(top - 0.12, flank), z0 + rng.randf_range(-0.05, 0.05), _side(top - rng.randf_range(0.55, 0.85), flank), rng.randf_range(0.016, 0.026), BONE, 0.024)
	_tufts(b, rng)
	# The coat: rows of leaf cuts, longest over the hump, none on the ridge.
	for row in 9:
		var z := lerpf(0.52, -0.42, (row + rng.randf_range(0.2, 0.8)) / 9.0)
		for flank: float in [-1.0, 1.0]:
			for f in 3:
				if rng.randf() > 0.72:
					continue
				var t := (f + rng.randf_range(0.1, 0.9)) / 3.0
				var a := _side(PI * 0.5 - lerpf(0.12, 0.92, t), flank)
				_leaf(b, z, a, minf(0.66, z + rng.randf_range(0.12, 0.22)), a - flank * rng.randf_range(0.0, 0.08), rng.randf_range(0.018, 0.030), BONE, 0.014)
	# A bald scar over the loins.
	for k in 3:
		_leaf(b, 0.30 - 0.07 * k, 1.98, 0.34 - 0.07 * k, 1.60, 0.013, RED, 0.016)


static func _side(a: float, flank: float) -> float:
	return a if flank > 0.0 else PI - a


static func _leaf(b: Flesh, z0: float, a0: float, z1: float, a1: float, wide: float, ink: Color, gap: float, rows: Array = RINGS) -> void:
	var from := _skin(z0, a0, gap, rows)
	var tip := _skin(z1, a1, gap, rows)
	var mid := _skin(lerpf(z0, z1, 0.42), lerpf(a0, a1, 0.42), gap + 0.004, rows)
	var n := _out(lerpf(a0, a1, 0.42))
	var side := n.cross(tip - from).normalized() * wide
	b.tri(from, mid + side, mid - side, ink, mid - n)
	b.tri(tip, mid + side, mid - side, ink, mid - n)


## Locks standing off the flanks, the rump and the hump: his edge.
static func _tufts(b: Flesh, rng: RandomNumberGenerator) -> void:
	for row in 15:
		var z := lerpf(0.60, -0.46, (row + rng.randf_range(0.2, 0.8)) / 15.0)
		for a: float in ([0.02, PI - 0.02] if row % 2 else [0.30, PI - 0.30]):
			a += rng.randf_range(-0.12, 0.12)
			var long := rng.randf_range(0.12, 0.20)
			var wide := rng.randf_range(0.045, 0.065)
			var from := _skin(z, a, -0.014)
			var n := _out(a)
			var back := Vector3(0, 0, 1)
			var side := n.cross(back).normalized()
			var tip := from + back * long + n * long * rng.randf_range(0.30, 0.60)
			var foot := from + back * long * 0.2
			b.tri(foot + side * wide, tip, from - back * wide * 1.4, INK, from - n)
			b.tri(foot - side * wide, tip, from - back * wide * 1.4, INK, from - n)
			b.tri(foot + side * wide, foot - side * wide, tip, INK, from + n * 0.2)


## What was swallowed is not done: a small hand against the skin from inside.
static func _kicks(fur: Flesh, bone: Flesh) -> void:
	for k in 3:
		var joint := "kick_%d" % k
		fur.on(joint)
		bone.on(joint)
		var at := place_of(joint)
		var out := (at - Vector3(0, 0.40, 0.12)).normalized()
		var side := out.cross(Vector3.BACK).normalized()
		var up := side.cross(out)
		fur.tube([at - out * 0.16, at + out * 0.06, at + out * 0.17, at + out * 0.20], [0.17, 0.13, 0.08, 0.02], INK, 8)
		for f in 4:
			var a := lerpf(-1.1, 1.1, f / 3.0)
			var toe := at + out * 0.165 + (up * cos(a) + side * sin(a)) * 0.075
			bone.gem(toe, (out + (up * cos(a) + side * sin(a)) * 0.5).normalized(), 0.028, BONE)
		bone.gem(at + out * 0.185, out, 0.036, BONE)


static func _head(fur: Flesh, bone: Flesh, rng: RandomNumberGenerator) -> void:
	fur.on("head")
	bone.on("head")
	for i in SKULL.size() - 1:
		var heart := Vector3(0, SKULL[i][1], (SKULL[i][0] + SKULL[i + 1][0]) * 0.5)
		for k in 14:
			fur.quad(_ring(SKULL[i], k, 14), _ring(SKULL[i], k + 1, 14), _ring(SKULL[i + 1], k + 1, 14), _ring(SKULL[i + 1], k, 14), INK, heart)
	for k in 14:
		fur.tri(Vector3(0, 0.39, -1.10), _ring(SKULL[-1], k, 14), _ring(SKULL[-1], k + 1, 14), INK, Vector3(0, 0.4, -0.9))
	for i in range(2, SKULL.size() - 2):
		for k in 5:
			var a0 := lerpf(-PI + 0.5, -0.5, k / 5.0)
			var a1 := lerpf(-PI + 0.5, -0.5, (k + 1) / 5.0)
			fur.quad(_hide(SKULL[i], a0, 0.004), _hide(SKULL[i], a1, 0.004), _hide(SKULL[i + 1], a1, 0.004), _hide(SKULL[i + 1], a0, 0.004), RED, Vector3(0, SKULL[i][1], SKULL[i][0]))
	# A drinker's nose.
	fur.gem(Vector3(0, 0.425, -1.085), Vector3(0, 0.45, -1).normalized(), 0.085, RED)
	for flank: float in [-1.0, 1.0]:
		# Small greedy eyes under a black lid.
		var up := _side(PI * 0.5 - 0.70, flank)
		var eye := _skin(-0.80, up, 0.004, SKULL)
		var look := (_out(up) + Vector3(0, 0.25, -0.35)).normalized()
		bone.gem(eye, look, 0.112, BONE)
		fur.gem(eye + look * 0.046 + Vector3(-flank * 0.02, 0, -0.026), look, 0.056, RED)
		var brow := eye + look * 0.098 + Vector3(0, 0, 0.035)
		fur.tri(brow + Vector3(flank * 0.10, 0.02, 0.05), brow + Vector3(-flank * 0.05, 0.0, 0.07), brow + Vector3(-flank * 0.055, 0.0, -0.055), INK, brow - look)
		fur.tri(brow + Vector3(flank * 0.10, 0.02, 0.05), brow + Vector3(-flank * 0.055, 0.0, -0.055), brow + Vector3(flank * 0.02, 0.015, -0.012), INK, brow - look)
		# Cuts down the snout and over the cheek.
		for cut: Array in [[-0.70, 0.30, -0.60, 0.36, 0.016], [-0.90, 0.34, -0.76, 0.22, 0.016], [-0.98, 0.62, -0.87, 0.46, 0.013], [-0.72, 1.08, -0.60, 1.00, 0.020], [-0.66, 0.72, -0.56, 0.70, 0.018]]:
			_leaf(fur, cut[0], _side(PI * 0.5 - float(cut[1]), flank), cut[2], _side(PI * 0.5 - float(cut[3]), flank), cut[4], BONE, 0.010, SKULL)
		# Upper teeth, over the lip and out to the side.
		for k in 3:
			var z := lerpf(-0.72, -0.96, k / 2.0)
			var root := _skin(z, _side(-0.35, flank), -0.01, SKULL)
			var long: float = [0.15, 0.10, 0.15][k]
			bone.tube([root, root + Vector3(flank * long * 0.55, -long * 0.5, -0.01), root + Vector3(flank * long * 0.62, -long * 1.15, -0.015)], [0.046, 0.038, 0.005], BONE, 5)
		# The two great ones in front.
		var from := Vector3(flank * 0.056, 0.365, -1.03)
		var long := 0.24 if flank < 0.0 else 0.20
		bone.tube([from, from + Vector3(flank * 0.008, -0.01, -0.11), from + Vector3(flank * 0.012, -long * 0.5, -0.17), from + Vector3(flank * 0.02, -long, -0.165)], [0.052, 0.056, 0.054, 0.026], BONE, 5)
		for k in 4:
			var whisker := _skin(-0.99, _side(0.25 + 0.2 * k, flank), 0.004, SKULL)
			bone.tri(whisker - Vector3(0, 0, 0.010), whisker + Vector3(0, 0, 0.010), whisker + Vector3(flank * (0.34 - 0.03 * k), 0.08 + 0.05 * k, -0.10 + 0.09 * k), BONE, whisker + Vector3.DOWN)
		# Jowls.
		var jowl := "jowl_l" if flank < 0.0 else "jowl_r"
		fur.on(jowl)
		var at := place_of(jowl)
		fur.tube([at + Vector3(0, 0.0, 0.17), at + Vector3(flank * 0.02, -0.01, 0.10), at + Vector3(flank * 0.045, -0.03, 0.0), at + Vector3(flank * 0.02, -0.03, -0.10), at + Vector3(0, -0.01, -0.17)], [0.02, 0.10, 0.125, 0.09, 0.02], INK, 9)
		for k in 3:
			var p := at + Vector3(flank * (0.150 - 0.012 * k), 0.06 - 0.035 * k, 0.05 - 0.055 * k)
			fur.tri(p + Vector3(0, 0.012, 0.075), p + Vector3(flank * 0.012, 0.020, -0.01), p + Vector3(flank * 0.012, -0.018, -0.01), BONE, at)
		fur.on("head")
	for k in 7:
		# A crest of locks between the ears.
		var a := PI * 0.5 + rng.randf_range(-0.7, 0.7)
		var from := _skin(-0.58 + 0.05 * (k % 3), a, -0.01, SKULL)
		var n := _out(a)
		var tip := from + Vector3(0, 0, 0.17) + n * 0.09
		var side := n.cross(Vector3.BACK).normalized() * 0.045
		fur.tri(from + side, from - side, tip, INK, from - n)


## A trough of teeth, wider and longer than the snout over it.
static func _jaw(fur: Flesh, bone: Flesh) -> void:
	fur.on("jaw")
	bone.on("jaw")
	var lip: Array[Vector3] = []
	var gum: Array[Vector3] = []
	var keel: Array[Vector3] = []
	var n := 18
	for k in n + 1:
		var a := PI * k / n
		# Squarer than round, and higher at the corners: it smiles.
		var wide := signf(cos(a)) * pow(absf(cos(a)), 0.72)
		var far := pow(sin(a), 0.80)
		var y := 0.315 + 0.075 * pow(absf(cos(a)), 2.0) - 0.02 * far
		lip.append(Vector3(wide * 0.335, y, -0.58 - far * 0.66))
		gum.append(Vector3(wide * 0.270, y - 0.005, -0.58 - far * 0.575))
		keel.append(Vector3(wide * 0.23, 0.185, -0.58 - far * 0.50))
	var heart := Vector3(0, 0.28, -0.80)
	for k in n:
		fur.quad(lip[k], lip[k + 1], keel[k + 1], keel[k], INK, heart)
		fur.tri(keel[k], keel[k + 1], Vector3(0, 0.18, -0.64), INK, heart)
		fur.quad(lip[k], lip[k + 1], gum[k + 1], gum[k], RED, heart + Vector3.DOWN)
		fur.tri(gum[k], gum[k + 1], Vector3(0, 0.25, -0.70), INK, heart + Vector3.DOWN)
	fur.tri(lip[0], keel[0], Vector3(0, 0.22, -0.56), INK, heart)
	fur.tri(lip[n], keel[n], Vector3(0, 0.22, -0.56), INK, heart)
	# Teeth: leaning outward, so that from above they ring the snout.
	var high := [0.12, 0.20, 0.15, 0.27, 0.17, 0.0, 0.0, 0.16, 0.25, 0.14, 0.22, 0.12]
	for k in high.size():
		var t := 1.2 + k * (n - 2.4) / (high.size() - 1.0)
		var i := int(t)
		var root := lip[i].lerp(lip[i + 1], t - i).lerp(gum[i].lerp(gum[i + 1], t - i), 0.4)
		var out := Vector3(root.x * 1.25, 0.0, (root.z + 0.66) * 0.9).normalized()
		var long: float = high[k]
		if long == 0.0:
			continue                # the great teeth of the upper jaw stand here
		bone.tube([root + Vector3.DOWN * 0.03, root + out * long * 0.50 + Vector3.UP * long * 0.40, root + out * long * 0.62 + Vector3.UP * long * 1.05], [0.060, 0.048, 0.006], BONE, 5)
	for k in 3:
		# The chin's three cuts.
		var p := keel[6 + k * 3].lerp(lip[6 + k * 3], 0.45) + Vector3(0, 0, -0.012)
		fur.tri(p + Vector3(0.012, 0.03, 0), p + Vector3(-0.012, 0.03, 0), p + Vector3(0, -0.06, 0.02), BONE, heart)
	# Beard tufts under it.
	for k in 5:
		var root := keel[4 + k * 2 + int(k > 2)]
		var out := Vector3(root.x, -0.12, root.z + 0.70).normalized()
		fur.tri(root + Vector3(0.05, 0.01, 0.02), root + Vector3(-0.05, 0.01, 0.0), root + out * 0.13, INK, heart)
	fur.on("tongue")
	var last: Array[Vector3] = []
	for k in 5:
		var t := k / 4.0
		var w := [0.10, 0.125, 0.125, 0.10, 0.03][k] as float
		var row: Array[Vector3] = [Vector3(-w, 0.275, -0.70 - 0.40 * t), Vector3(0, 0.300 + 0.02 * sin(t * PI), -0.70 - 0.42 * t), Vector3(w, 0.275, -0.70 - 0.40 * t)]
		for j in (2 if k else 0):
			fur.quad(last[j], row[j], row[j + 1], last[j + 1], RED, Vector3(0, 0.0, -0.8))
		last = row
	fur.tri(Vector3(-0.010, 0.318, -0.76), Vector3(0.010, 0.318, -0.76), Vector3(0, 0.322, -1.02), INK, Vector3(0, 0.0, -0.8))


static func _ear(fur: Flesh, bone: Flesh, flank: float) -> void:
	var joint := "ear_l" if flank < 0.0 else "ear_r"
	fur.on(joint)
	bone.on(joint)
	var root := place_of(joint)
	var face := Vector3(flank * 0.22, 0.85, -0.50).normalized()
	var out := Vector3(flank * 0.88, 0.36, 0.40)
	out = (out - face * out.dot(face)).normalized()
	var across := face.cross(out)
	var r := 0.165
	var torn := flank > 0.0
	var rim: Array[Vector3] = []
	var mid := root + out * r * 0.86
	var n := 13
	for k in n:
		var a := TAU * k / n
		var ragged := 1.0 - 0.10 * float(k * 7 % 5 == 1) - (0.42 if torn and k in [1, 2] else 0.0)
		rim.append(mid + (out * (cos(a) + 0.18 * maxf(0.0, cos(a))) + across * sin(a) * 0.82) * r * ragged + face * 0.012)
	for k in n:
		var m := (k + 1) % n
		fur.tri(mid - face * 0.06, rim[k], rim[m], INK, mid + face)
		fur.tri(mid + face * 0.004, rim[k], rim[m], INK, mid - face)
	fur.tube([root - out * 0.06 - face * 0.03, mid - out * r * 0.5 - face * 0.03], [0.07, 0.06], INK, 6)
	var from := mid - out * r * 0.62 + face * 0.02
	for k in 5:
		var a := lerpf(-0.80, 0.80, k / 4.0)
		var long := r * (1.40 - 0.50 * absf(a)) * (0.94 if k % 2 else 1.0)
		var dir := out * cos(a) + across * sin(a)
		var side := face.cross(dir) * 0.033
		var tip := from + dir * long + face * 0.016
		var belly := from + dir * long * 0.66 + face * 0.022
		fur.tri(from + dir * r * 0.22, belly + side, belly - side, BONE, belly - face)
		fur.tri(tip, belly + side, belly - side, BONE, belly - face)


static func _legs(fur: Flesh, bone: Flesh, flank: float) -> void:
	var paw := "paw_l" if flank < 0.0 else "paw_r"
	var foot := "foot_l" if flank < 0.0 else "foot_r"
	var shoulder := Vector3(flank * 0.26, 0.34, -0.28)
	var hand := place_of(paw)
	fur.bind = _limb("chest", paw, shoulder, hand)
	fur.tube([shoulder + Vector3(-flank * 0.04, 0.02, 0), shoulder + Vector3(flank * 0.08, -0.04, 0.01), shoulder.lerp(hand, 0.62) + Vector3(flank * 0.05, 0.03, 0.05), hand + Vector3(0, 0.02, 0.03), hand], [0.14, 0.15, 0.115, 0.075, 0.06], INK, 8)
	for k in 3:
		var p := shoulder.lerp(hand, 0.42 + 0.16 * k) + Vector3(flank * 0.11, 0.06 - 0.01 * k, 0.0)
		fur.tri(p + Vector3(0, 0.02, -0.03), p + Vector3(0, 0.0, 0.03), p + Vector3(flank * 0.035, -0.075, 0.0), BONE, p - Vector3(flank, 0.5, 0))
	fur.on(paw)
	bone.on(paw)
	Rats._foot(fur, bone, {"fur": INK}, hand, Vector3(flank * 0.34, 0, -1.0).normalized(), 0.20, true, 0.0)
	var hip := Vector3(flank * 0.32, 0.34, 0.34)
	var heel := place_of(foot)
	fur.bind = _limb("hips", foot, hip, heel)
	fur.tube([hip + Vector3(-flank * 0.03, 0.04, 0.12), hip + Vector3(flank * 0.06, 0.0, 0.04), hip.lerp(heel, 0.55) + Vector3(flank * 0.07, 0.05, -0.06), heel + Vector3(0, 0.05, -0.02), heel], [0.10, 0.20, 0.175, 0.085, 0.05], INK, 9)
	for k in 4:
		var p := hip.lerp(heel, 0.30 + 0.12 * k) + Vector3(flank * 0.16, 0.10 - 0.015 * k, 0.04)
		fur.tri(p + Vector3(0, 0.02, -0.05), p + Vector3(0, -0.005, -0.01), p + Vector3(flank * 0.02, -0.04, 0.10), BONE, p - Vector3(flank, 0.5, 0))
	fur.on(foot)
	bone.on(foot)
	var ahead := Vector3(flank * 0.30, 0, -1.0).normalized()
	var ball := heel + ahead * 0.18
	fur.tube([heel - ahead * 0.05 + Vector3.UP * 0.02, heel, ball, ball + ahead * 0.05], [0.02, 0.065, 0.070, 0.04], INK, 6)
	Rats._foot(fur, bone, {"fur": INK}, ball, ahead, 0.20, true, 0.0)


static func _tail(bone: Flesh) -> void:
	bone.bind = func(p: Vector3) -> Dictionary:
		for k in TAIL:
			if p.z <= tail_at(k + 1).z or k == TAIL - 1:
				var t := clampf(inverse_lerp(tail_at(k).z, tail_at(k + 1).z, p.z), 0.0, 1.0)
				# Bends at the joints, not between them.
				var near := maxf(0.0, t - 0.7) / 0.6
				if k < TAIL - 1 and near > 0.0:
					return {"tail_%d" % k: 1.0 - near, "tail_%d" % (k + 1): near}
				return {"tail_%d" % k: 1.0}
		return {"tail_0": 1.0}
	var path: Array[Vector3] = []
	for k in TAIL * 2 + 1:
		var i := mini(k / 2, TAIL - 1)
		path.append(tail_at(i).lerp(tail_at(i + 1), (k - i * 2) * 0.5))
	path[0] -= Vector3(0, 0, 0.05)
	Rats.ringed(bone, path, 0.098, 0.020, true)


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
