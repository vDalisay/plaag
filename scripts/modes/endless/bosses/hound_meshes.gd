extends RefCounted
## The Rat-catcher's terriers: rough bone coats in an ink line, a square bearded
## head and his collar on it. +Z ahead, metres.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.06
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {}
const SHOWN := ["run0", "lunge", "stand", "crouch"]

## back: rump, loin, withers. feet: fore then hind, how far ahead of their joints.
const POSES := {
	"stand": {"back": [Vector3(0, 0.66, -0.52), Vector3(0, 0.70, -0.05), Vector3(0, 0.74, 0.42)], "fore": [0.05, 0.10], "hind": [-0.05, 0.05], "head": Vector3(0, 1.02, 0.74), "look": Vector3(0.1, 0.05, 1)},
	"run0": {"back": [Vector3(0, 0.78, -0.62), Vector3(0, 0.70, -0.08), Vector3(0, 0.74, 0.46)], "fore": [0.55, 0.40], "hind": [-0.60, -0.45], "head": Vector3(0, 0.92, 0.92), "look": Vector3(0, -0.1, 1)},
	"run1": {"back": [Vector3(0, 0.62, -0.40), Vector3(0, 0.88, -0.02), Vector3(0, 0.72, 0.36)], "fore": [-0.35, -0.20], "hind": [0.45, 0.30], "head": Vector3(0, 0.90, 0.70), "look": Vector3(0, -0.2, 1), "lift": 0.10},
	"crouch": {"back": [Vector3(0, 0.80, -0.50), Vector3(0, 0.62, -0.02), Vector3(0, 0.46, 0.40)], "fore": [0.40, 0.45], "hind": [-0.10, 0.0], "head": Vector3(0, 0.46, 0.80), "look": Vector3(0, 0.05, 1), "jaw": 0.4},
	"lunge": {"back": [Vector3(0, 0.62, -0.60), Vector3(0, 0.78, -0.05), Vector3(0, 0.92, 0.50)], "fore": [0.62, 0.50], "hind": [-0.65, -0.55], "head": Vector3(0, 1.06, 0.98), "look": Vector3(0, 0.0, 1), "jaw": 1.0, "lift": 0.25},
	"dead": {"back": [Vector3(0, 0.22, -0.52), Vector3(0.1, 0.24, 0.0), Vector3(0, 0.22, 0.46)], "flat": true, "head": Vector3(-0.15, 0.18, 0.86), "look": Vector3(-0.5, 0, 1), "jaw": 0.8},
}


static func drawing(_action: String, _t: float, _since: float, _clock: float, _stride: float) -> Array:
	return ["stand", 0.0, 1.0]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var b: Array = p.back
	var up := Vector3.UP * float(p.get("lift", 0.0))
	b = b.map(func(v): return v + up)
	var flat: bool = p.get("flat", false)
	var h := Knife.Hide.new([b[0] + Vector3(0, -0.04, -0.14)] + b + [b[2] + Vector3(0, -0.02, 0.18)], [Vector2(0.10, 0.10), Vector2(0.25, 0.23), Vector2(0.21, 0.20), Vector2(0.27, 0.29), Vector2(0.18, 0.18)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.07 * cos(a * 5.0 + u * 3.0), Vector3.UP)
	k.skin(k.pale, h, 12, func(u: float, a: float) -> Color:
		# A saddle of black, with a torn edge.
		var down := absf(wrapf(a, -PI, PI))
		return INK if u > 0.9 and u < 2.6 + 0.3 * cos(a * 4.0) and down < 1.15 + 0.35 * cos(u * 5.0) else BONE)
	# The rough of it.
	for c: Array in [[1.2, 2.3], [1.8, 2.0], [2.5, 2.4], [1.4, -2.1], [2.0, -2.4], [2.7, -2.0], [3.2, 2.6], [3.2, -2.6]]:
		var at := h.at(c[0], c[1], -0.02)
		var o := h.out(c[0], c[1])
		k.pale.tri(at - Vector3(0, 0, 0.10), at + Vector3(0, 0, 0.10), at + o * 0.12 + Vector3(0, -0.14, -0.10), BONE, h.middle(c[0]))
	for c: Array in [[1.1, 1.5, 1.9, 1.7], [2.9, 1.2, 3.4, 1.6], [2.9, -1.2, 3.5, -1.5], [1.2, -1.6, 2.0, -1.8], [3.0, 0.2, 3.7, 0.5]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), 0.032, INK, 0.0, 0.02)
	for s: float in [-1.0, 1.0]:
		var i := 0 if s < 0.0 else 1
		for end: Array in [[b[2], "fore", 0.16], [b[0], "hind", 0.18]]:
			var top: Vector3 = end[0] + Vector3(s * float(end[2]), -0.10, 0.0)
			var foot: Vector3
			if flat:
				foot = top + Vector3(s * (0.30 + 0.2 * i), -0.08, 0.35 if end[1] == "fore" else -0.40)
				foot.y = 0.06
			else:
				foot = Vector3(top.x * 1.1, 0.06 + up.y * 1.2, top.z + float(p[end[1]][i]))
			var knee := top.lerp(foot, 0.5) + Vector3(0, 0, -0.10 if end[1] == "fore" else 0.14)
			k.pale.tube([top, knee, foot], [0.13, 0.085, 0.06], BONE, 6)
			k.pale.tube([foot + Vector3(0, 0, -0.04), foot + Vector3(0, 0, 0.13)], [0.075, 0.07], LINEN, 6)
	# A short tail, up like a thumb.
	var root := h.at(0.3, 0.0, -0.02)
	k.pale.tube([root, root + Vector3(0, 0.20 if not flat else 0.02, -0.10), root + Vector3(0.02, 0.34 if not flat else 0.04, -0.12 if not flat else -0.35)], [0.075, 0.06, 0.02], BONE, 5)
	# The head: a brick with a beard.
	var at: Vector3 = p.head + up
	var look: Vector3 = (p.look as Vector3).normalized()
	var left := Vector3.UP.cross(look).normalized()
	var top := look.cross(left)
	k.pale.tube([b[2] + Vector3(0, 0.02, 0.10), at - look * 0.12], [0.20, 0.19], BONE, 8)
	k.pale.tube([b[2].lerp(at, 0.45) - look * 0.02, b[2].lerp(at, 0.45) + look * 0.11], [0.225, 0.225], TRIM, 9)
	k.pale.tube([at - look * 0.18, at - look * 0.02, at + look * 0.16, at + look * 0.40, at + look * 0.46], [0.16, 0.24, 0.20, 0.14, 0.10], BONE, 8)
	k.dark.gem(at + look * 0.46 + top * 0.05, look, 0.085, INK)
	var jaw: float = p.get("jaw", 0.0)
	var low := (look - top * (0.25 + 0.55 * jaw)).normalized()
	k.pale.tube([at + look * 0.05 - top * 0.14, at + low * 0.34 - top * 0.08], [0.13, 0.07], LINEN, 6)
	if jaw > 0.2:
		k.marks.tri(at + look * 0.12 - top * 0.05 + left * 0.10, at + look * 0.12 - top * 0.05 - left * 0.10, at + (look + low).normalized() * 0.42 - top * 0.02, RED, at + top)
	for i in 4:
		var x := (i - 1.5) * 0.075
		var r := at + low * 0.28 - top * 0.10 + left * x
		k.pale.tri(r - left * 0.05, r + left * 0.05, r + look * 0.05 - top * [0.15, 0.24, 0.19, 0.13][i], BONE, r - look * 0.2)
	for s: float in [-1.0, 1.0]:
		# One ear up, one down; the eye a black patch on one side.
		var ear := at + top * 0.18 + left * s * 0.16 - look * 0.04
		var tip := ear + (top * 0.24 + left * s * 0.05 if s > 0.0 else left * s * 0.16 - top * 0.02 + look * 0.10)
		k.dark.tube([ear, ear.lerp(tip, 0.6), tip], [0.10, 0.075, 0.015], INK, 5)
		k.marks.gem(at + top * 0.16 + left * s * 0.12 + look * 0.15, (top * 0.6 + look * 0.6 + left * s * 0.3).normalized(), 0.055 if s > 0.0 else 0.09, INK)
	return k
