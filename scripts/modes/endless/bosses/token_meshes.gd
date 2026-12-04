extends RefCounted
## What the Exterminators throw, set down and play: one block each, in metres.
## Those that fly or drift face the page; those that lie are the things they are.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.075
const POSES := {"trap": {}, "snapped": {}, "bottle": {}, "fume": {}, "note": {}, "block": {}, "axe": {}, "splinter": {}, "lantern": {}, "gnawed": {}}
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {}
const SHOWN := ["trap", "bottle", "fume", "note", "block", "axe", "lantern", "gnawed"]
## The scale a hunter asks for that means: as large as it was cut.
const ASKED := {"trap": 0.062, "bottle": 0.085, "fume": 0.041, "note": 0.054, "block": 0.07, "axe": 0.10, "splinter": 0.05, "lantern": 1.0, "gnawed": 1.0, "snapped": 0.062}
## How far each leans back to the page.
const LEANS := {"bottle": 0.9, "fume": 1.05, "note": 1.0, "splinter": 0.9, "lantern": 0.46, "gnawed": 0.46, "block": 0.3, "trap": 0.12}


static func drawing(_action: String, _t: float, _since: float, _clock: float, _stride: float) -> Array:
	return ["trap", 0.0, 1.0]


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	match name:
		"trap": _trap(k, 0.16)
		"snapped": _trap(k, 1.30)
		"bottle": bottle(k, Vector3(0, -0.45, 0), Vector3(0.18, 1, 0), 1.0)
		"fume": _fume(k)
		"note": _note(k)
		"block": _block(k)
		"axe": preload("res://scripts/modes/endless/bosses/executioner_meshes.gd").axe(k, Vector3(-1.3, 0, 0), Vector3.RIGHT, Vector3(0, 0, 1), 1.1, false)
		"splinter":
			k.dark.tube([Vector3(-0.4, -0.1, 0), Vector3(0.1, 0, 0), Vector3(0.34, 0.16, 0)], [0.10, 0.12, 0.01], INK, 5)
			k.sliver(Vector3(-0.3, -0.02, 0.1), Vector3(0.2, 0.08, 0.1), 0.05, Vector3.BACK)
		"lantern": _lantern(k, false)
		"gnawed": _lantern(k, true)
	return k


## Two jaws of iron on a plate, and what is on the plate.
static func _trap(k: Knife, shut: float) -> void:
	k.dark.tube([Vector3(0, 0.02, 0), Vector3(0, 0.12, 0)], [0.34, 0.28], INK, 9)
	var teeth := [0.20, 0.34, 0.26, 0.46, 0.30, 0.40, 0.22]
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.RIGHT, -s * shut)
		var path := []
		for i in 10:
			var a := PI * i / 9.0
			path.append(turn * (Vector3(cos(a) * 0.92, 0, sin(a) * 0.80 * s)) + Vector3.UP * 0.08)
		k.dark.tube(path, Knife.taper(0.09, 0.09, 10, 0.03), INK, 5)
		for i in 7:
			var a := PI * (i + 0.9 + 0.12 * sin(i * 2.3)) / 8.6
			var root := turn * Vector3(cos(a) * 0.92, 0, sin(a) * 0.80 * s)
			var up := turn * Vector3(-cos(a) * 0.35, 0.9, -sin(a) * 0.5 * s).normalized()
			var tip: Vector3 = root + up * float(teeth[i]) + Vector3.UP * 0.08
			k.pale.tube([root + Vector3.UP * 0.06, root + up * float(teeth[i]) * 0.5 + Vector3.UP * 0.08, tip], [0.085, 0.07, 0.008], TRIM if i % 2 else BONE, 4)
	# A heel of cheese, gnawed.
	if shut < 0.8:
		k.plate(k.pale, [Vector2(-0.26, -0.02), Vector2(0.30, 0.0), Vector2(0.24, 0.20), Vector2(0.02, 0.36), Vector2(-0.10, 0.27), Vector2(-0.20, 0.30)], Transform3D(Basis(Vector3.RIGHT, -0.4), Vector3(0, 0.12, 0.05)), 0.26, LINEN, BONE)
		for c: Array in [[0.10, 0.10, 0.06], [-0.10, 0.14, 0.045]]:
			k.marks.gem(Vector3(c[0], 0.13 + float(c[1]), 0.18), Vector3(0, 0.5, 0.86), c[2], INK)
	for i in 4:
		var a := 2.2 + 0.25 * i
		k.dark.tube([Vector3(0.9 + 0.24 * i, 0.06, 0.16 * sin(a)), Vector3(1.06 + 0.24 * i, 0.06, 0.16 * sin(a + 1.0))], [0.07, 0.05], INK, 4)


## A flask: a black belly with the enemy's ink standing in it, a bone throat.
static func bottle(k: Knife, at: Vector3, up: Vector3, size: float) -> void:
	up = up.normalized()
	var side := up.cross(Vector3.BACK).normalized()
	var out := side.cross(up)
	k.dark.tube([at, at + up * 0.06 * size, at + up * 0.30 * size, at + up * 0.52 * size, at + up * 0.68 * size, at + up * 0.74 * size], [0.16 * size, 0.30 * size, 0.42 * size, 0.32 * size, 0.12 * size, 0.11 * size], INK_FAR, 10)
	k.pale.tube([at + up * 0.72 * size, at + up * 0.96 * size, at + up * 1.0 * size], [0.11 * size, 0.10 * size, 0.16 * size], BONE, 7)
	k.dark.tube([at + up * 0.98 * size, at + up * 1.14 * size], [0.09 * size, 0.11 * size], INK, 6)
	var face := at + out * 0.43 * size
	var pts := [Vector2(-0.30, 0.34), Vector2(-0.12, 0.45), Vector2(0.06, 0.37), Vector2(0.30, 0.50), Vector2(0.28, 0.14), Vector2(0.08, 0.02), Vector2(-0.16, 0.04)]
	for i in pts.size() - 2:
		var tri := [pts[0], pts[i + 1], pts[i + 2]]
		var v: Array[Vector3] = []
		for p: Vector2 in tri:
			v.append(face + side * p.x * size + up * p.y * size - out * (p.length_squared() * 0.5) * size)
		k.marks.tri(v[0], v[1], v[2], TRIM, at - out)
	k.sliver(at + up * 0.62 * size - side * 0.16 * size + out * 0.30 * size, at + up * 0.32 * size - side * 0.34 * size + out * 0.30 * size, 0.06 * size, out - side * 0.4)


static func _fume(k: Knife) -> void:
	var body := [Vector2(-0.62, -0.28), Vector2(-0.30, -0.46), Vector2(0.06, -0.36), Vector2(0.40, -0.50), Vector2(0.72, -0.22), Vector2(0.62, 0.04), Vector2(0.84, 0.30), Vector2(0.52, 0.56), Vector2(0.24, 0.46),
		Vector2(0.10, 0.74), Vector2(-0.26, 0.70), Vector2(-0.34, 0.40), Vector2(-0.66, 0.44), Vector2(-0.86, 0.12)]
	k.plate(k.dark, body, Transform3D.IDENTITY, 0.16, INK)
	k.sliver(Vector3(-0.60, 0.10, 0.10), Vector3(0.02, 0.50, 0.10), 0.11, Vector3.BACK, BONE, Vector3(-0.10, 0.16, 0))
	k.sliver(Vector3(0.34, -0.26, 0.10), Vector3(0.56, 0.20, 0.10), 0.07, Vector3.BACK, BONE, Vector3(0.10, 0, 0))


## A note: a head like a black seed, a stem that leans, a tail for its flag.
static func _note(k: Knife) -> void:
	k.plate(k.dark, [Vector2(-0.36, -0.46), Vector2(-0.20, -0.62), Vector2(0.06, -0.60), Vector2(0.20, -0.42), Vector2(0.12, -0.24), Vector2(-0.14, -0.20), Vector2(-0.34, -0.30)], Transform3D.IDENTITY, 0.14, INK)
	k.plate(k.dark, [Vector2(0.06, -0.40), Vector2(0.18, -0.42), Vector2(0.28, 0.62), Vector2(0.14, 0.66)], Transform3D.IDENTITY, 0.14, INK)
	k.plate(k.dark, [Vector2(0.14, 0.68), Vector2(0.30, 0.60), Vector2(0.66, 0.36), Vector2(0.60, 0.02), Vector2(0.52, 0.26), Vector2(0.25, 0.36)], Transform3D.IDENTITY, 0.14, INK)
	k.sliver(Vector3(-0.26, -0.40, 0.09), Vector3(0.10, -0.40, 0.09), 0.09, Vector3.BACK, TRIM, Vector3(0, 0.05, 0))
	k.sliver(Vector3(0.30, 0.52, 0.09), Vector3(0.58, 0.22, 0.09), 0.05, Vector3.BACK)


## The block he brings with him: a stump, hollowed for a chin.
static func _block(k: Knife) -> void:
	var h := Knife.Hide.new([Vector3(0, 0.0, 0), Vector3(0, 0.25, 0), Vector3(0.03, 0.75, 0)], [0.86, 0.72, 0.70], 0.0, 2, func(_u: float, a: float) -> float: return 1.0 + 0.07 * cos(a * 5.0) + 0.05 * cos(a * 8.0 + 1.0))
	k.skin(k.dark, h, 16, INK)
	for c: Array in [[0.2, 0.3, 1.5, 0.09], [0.1, 0.9, 1.2, 0.06], [0.3, -0.5, 1.7, 0.08], [0.1, -1.1, 0.9, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[1]), c[3])
	var ring: Array = []
	for i in 14:
		var a := TAU * i / 14
		var r := 0.60 * (1.0 + 0.10 * sin(i * 2.4))
		ring.append(Vector2(cos(a) * r, sin(a) * r * (0.72 if sin(a) < 0.0 else 1.0)))
	k.plate(k.pale, ring, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.03, 0.80, 0)), 0.08, LINEN)
	for c: Array in [[-0.42, 0.10, 0.36, 0.18, 0.07], [-0.30, -0.14, 0.44, -0.10, 0.05], [-0.10, 0.36, 0.16, 0.02, 0.08]]:
		k.sliver(Vector3(c[0], 0.86, c[1]), Vector3(c[2], 0.86, c[3]), c[4], Vector3.UP, INK)
	k.sliver(Vector3(0.26, 0.87, 0.40), Vector3(0.02, 0.87, -0.16), 0.10, Vector3.UP, RED)


## A bait lantern on a crook: the flame is red with a bone heart, the cheese
## hangs under it. Gnawed, the crook is down and the flame is out.
static func _lantern(k: Knife, down: bool) -> void:
	var turn := Basis(Vector3.BACK, 1.35) if down else Basis.IDENTITY
	var at := Vector3(0, 0.12 if down else 0.0, 0)
	var put := func(v: Vector3) -> Vector3: return at + turn * v
	k.whip(k.dark, [put.call(Vector3(0, 0, 0)), put.call(Vector3(0.05, 1.1, 0)), put.call(Vector3(-0.06, 2.1, 0)), put.call(Vector3(0.18, 2.75, 0)), put.call(Vector3(0.66, 2.72, 0)), put.call(Vector3(0.74, 2.40, 0))], 0.13, 0.06, INK, 6)
	var lamp: Vector3 = put.call(Vector3(0.74, 1.72, 0)) if not down else Vector3(-2.35, 0.36, 0.5)
	k.dark.tube([lamp + Vector3.UP * 0.62, lamp + Vector3.UP * 0.46, lamp + Vector3.UP * 0.36], [0.05, 0.30, 0.40], INK, 7)
	k.dark.tube([lamp + Vector3.DOWN * 0.40, lamp + Vector3.DOWN * 0.28], [0.36, 0.38], INK, 7)
	for i in 5:
		var a := TAU * (i + 0.4) / 5.0
		k.dark.tube([lamp + Vector3(cos(a) * 0.33, -0.32, sin(a) * 0.33), lamp + Vector3(cos(a) * 0.33, 0.40, sin(a) * 0.33)], [0.05, 0.05], INK, 4)
	if down:
		return
	k.pale.tube([lamp + Vector3.DOWN * 0.28, lamp + Vector3.DOWN * 0.10, lamp + Vector3.UP * 0.12, lamp + Vector3(0.04, 0.40, 0)], [0.10, 0.24, 0.16, 0.01], RED, 6)
	k.sliver(lamp + Vector3(0, -0.22, 0.25), lamp + Vector3(0.02, 0.18, 0.20), 0.10, Vector3.BACK)
	# The bait, on a string.
	var bait := lamp + Vector3.DOWN * 0.86
	k.dark.tube([lamp + Vector3.DOWN * 0.36, bait], [0.03, 0.03], INK, 4)
	k.plate(k.pale, [Vector2(-0.24, -0.16), Vector2(0.28, -0.12), Vector2(0.22, 0.08), Vector2(0.0, 0.22), Vector2(-0.16, 0.14)], Transform3D(Basis.IDENTITY, bait), 0.24, LINEN, BONE)
	k.marks.gem(bait + Vector3(0.06, 0.0, 0.13), Vector3.BACK, 0.06, INK)
