extends RefCounted
## A great shawl filled with eyes. The cat on her shoulder arches first, then the hem flies up.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Work := preload("res://scripts/modes/endless/bosses/work_clothes.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const TRIM := Knife.TRIM
const RIM := 0.10
const AIMED := {"spring": false}
const SHOWN := ["walk0", "arch", "spring", "walk2", "spent0", "ward1", "bow", "fallen"]

## Height of shoulders, flare of skirt, step. The shawl twists around her,
## crossing the body twice. The opened hem clears the cats at 1.65 metres.
const POSES := {
	"walk0": Vector3(3.43, 0.02, 0.35), "walk1": Vector3(3.56, 0.04, 0.11),
	"walk2": Vector3(3.41, 0.01, -0.37), "walk3": Vector3(3.53, 0.06, -0.07),
	"gather": Vector3(2.97, -0.14, 0.26), "arch": Vector3(3.78, 0.34, 0.24),
	"spring": Vector3(3.37, 1.0, 0.24), "settle": Vector3(2.68, 0.56, 0.26),
	"bow": Vector3(2.81, 0.03, 0.23), "ward0": Vector3(3.61, 0.45, 0.34),
	"ward1": Vector3(3.48, 0.59, 0.34), "spent0": Vector3(2.12, 0.12, 0.43),
	"spent1": Vector3(1.95, 0.16, 0.43), "flinch": Vector3(3.65, 0.12, -0.23),
	"kneel": Vector3(2.02, 0.15, 0.21), "collapse": Vector3(1.39, 0.23, -0.32),
	"fallen": Vector3(0.61, 0.33, -0.42),
}


static func drawing(action: String, t: float, _since: float, clock: float, stride: float) -> Array:
	match action:
		"mark_pour":
			return ["gather" if t < 0.28 else "arch", 0.0, 0.5]
		"recover":
			return ["spring" if t < 0.15 else "settle" if t < 0.38 else "bow", 0.0, 0.5]
		"rest":
			return ["bow", 0.0, 0.5]
	return Work.rest(action, t, clock, stride)


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Vector3 = POSES[name]
	var high := p.x
	var flare := p.y
	var stoop := clampf((3.57 - high) * 0.59, -0.23, 1.20)
	var hem := maxf(0.11, 0.16 + 0.85 * flare * minf(1.0, high / 2.0))
	var h := Knife.Hide.new([Vector3(0, hem, 0), Vector3(0, high * 0.48, -0.12), Vector3(-p.z * 0.12, high * 0.74, 0.08),
		Vector3(p.z * 0.29, high * 0.91, stoop * 0.56), Vector3(0.26, high, stoop * 0.93)],
		[Vector2(1.39 + 0.99 * flare, 1.13 + 0.81 * flare), Vector2(1.48 + 0.27 * flare, 1.16), Vector2(1.38, 1.02), Vector2(1.21, 0.83), Vector2(0.65, 0.58)], p.z * 0.36, 4)
	k.skin(k.dark, h, 19, INK)
	# Two feet walking very fast beneath the nearly still shawl.
	for s: float in [-1, 1]:
		var toe := Vector3(0.47 * s, 0.15, 0.48 + s * p.z)
		k.dark.tube([toe + Vector3.UP * 1.12, toe, toe + Vector3.BACK * 0.48], [0.24, 0.25, 0.13], INK, 8)
	_band(k, h, 0.02, 0.17, 0.063)
	_band(k, h, 0.59, 2.43, 0.19)
	_band(k, h, 3.42, 2.07, 0.14)
	for c: Array in [[0.06, 1.04, 1.15, 1.41, 0.067], [3.91, -0.75, 2.30, -1.26, 0.089], [3.37, 3.41, 1.93, 2.25, 0.09], [3.39, 3.82, 2.78, 3.07, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.14)
	_hood(k, h.middle(4.0) + Vector3(0.19, 0.18, 0.44), stoop)
	if name != "fallen":
		_cat(k, h.at(3.32, -1.91), p, name in ["arch", "ward0", "flinch"])
		for c: Array in [[2.28, -0.49], [1.21, 0.83], [1.75, 3.51]]:
			var at := h.at(c[0], c[1], 0.07)
			var out := h.out(c[0], c[1])
			k.slits(at, out, Vector3.UP.cross(out).normalized(), 0.09, 0.23 + 0.06 * flare, TRIM, 0.45)
	return k


static func _band(k: Knife, h: Knife.Hide, start: float, end: float, wide: float) -> void:
	var last := []
	for i in 33:
		var a := TAU * i / 32.0 - 1.74
		var u := lerpf(start, end, 0.5 - 0.5 * cos(a + 1.74))
		var v := wide * (0.78 + 0.21 * sin(a * 3.0))
		var ring := [h.at(u, a, 0.05), h.at(u + v, a, 0.05)]
		if i:
			k.marks.quad(last[0], last[1], ring[1], ring[0], BONE, h.middle(u))
		last = ring


static func _hood(k: Knife, at: Vector3, stoop: float) -> void:
	var b := Basis(Vector3.RIGHT, -0.55 + stoop * 0.68) * Basis(Vector3.BACK, -0.21)
	k.dark.tube([at - b.y * 0.55, at, at + b.y * 0.48, at + b * Vector3(-0.02, 0.82, -0.16), at + b * Vector3(-0.19, 1.0, -0.31)], [0.66, 0.75, 0.66, 0.38, 0.06], INK, 12)
	var edge := []
	for v: Vector3 in [Vector3(-0.65, -0.17, 0.36), Vector3(-0.50, 0.25, 0.55), Vector3(-0.15, 0.63, 0.58), Vector3(0.24, 0.62, 0.54), Vector3(0.53, 0.31, 0.51), Vector3(0.69, -0.29, 0.28)]:
		edge.append(at + b * v)
	k.strap(k.pale, edge, [0.035, 0.13, 0.18, 0.16, 0.08, 0.02], 0.12, b.z, BONE)
	var mid := at + b.z * 0.77
	k.sliver(mid + b.y * 0.11, mid + b * Vector3(0.33, 0.26, -0.10), 0.056, b.z)
	k.pale.tube([mid, mid - b.y * 0.21 + b.z * 0.18, mid - b.y * 0.38 + b.z * 0.03], [0.06, 0.11, 0.01], Knife.LINEN, 6)


## His tail curves behind the hump. His ears break the silhouette even
## viewed over his head. At the spring he sinks his claws into the hood.
static func _cat(k: Knife, root: Vector3, p: Vector3, arch: bool) -> void:
	var up := Vector3.UP * (1.51 if arch else 1.03 + 0.38 * p.z)
	var back := root + up * 0.66 + Vector3.FORWARD * 0.21
	var at := root + up + Vector3(0.10, 0.13, 0.51)
	k.dark.tube([root - up * 0.34, root, back, at], [0.36, 0.51, 0.52, 0.30], INK, 10)
	k.sliver(root - Vector3.RIGHT * 0.49, back - Vector3.RIGHT * 0.50, 0.087, Vector3.LEFT, BONE, Vector3.LEFT * 0.055)
	k.whip(k.dark, [root, root + Vector3(-0.66, 0.16, -0.79), back + Vector3(-1.06, 0.56, -0.82), back + Vector3(-1.29, 0.98, -0.45), back + Vector3(-1.68, 0.69, -0.33)], 0.13, 0.056, INK)
	var b := Basis(Vector3.RIGHT, -0.64 if arch else -0.40) * Basis(Vector3.BACK, -0.13)
	k.dark.tube([at - b.y * 0.31, at + b.z * 0.10, at + b.y * 0.31], [0.20, 0.51, 0.34], INK, 9)
	for s: float in [-1, 1]:
		var ear := at + b * Vector3(0.30 * s, 0.16, 0.05)
		k.dark.tube([ear, ear + b * Vector3(0.10 * s, 0.20, -0.07), ear + b * Vector3(0.23 * s, 0.73 + s * 0.09, -0.20)], [0.24, 0.18, 0.008], Knife.INK_FAR, 6)
		var paw := at + b * Vector3(0.25 * s, -0.72, 0.32)
		k.dark.tube([back, paw, paw + b.z * 0.18], [0.19, 0.14, 0.12], INK, 7)
		k.sliver(paw + b.y * 0.12, paw + b.z * 0.23, 0.052, b.z)
	k.slits(at + b.z * 0.59, b.z, b.x, 0.095, 0.30, TRIM, 0.55)
