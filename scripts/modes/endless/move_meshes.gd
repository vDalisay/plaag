extends RefCounted
## What the Lead Rat's moves leave in the street, and the poses they are made in.
## Ahead is -Z, as for every rat; the prints of the ground lie flat on it.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const RIM := 0.14

## Poses of the Lead Rat, after those it already has (rat_meshes.gd, RUN has the
## meaning of the numbers): gather, dash, skid, reach, hang, dive, land, burst.
const LEAD_POSES := [
	{"bend": [64, 24, -66, -24, -12], "fore": [[0.30, 0.0], [0.26, 0.0]], "hind": [[-0.40, 0.0], [-0.34, 0.0]], "lift": 0.06, "jaw": 4, "tail": [0.42, 0.34]},
	{"bend": [0, 0, -2, 2, -2], "fore": [[-0.52, 0.10], [-0.44, 0.06]], "hind": [[0.62, 0.10], [0.56, 0.05]], "lift": 0.04, "jaw": 30, "tail": [0.03, 0.02]},
	{"bend": [40, 10, -44, -8, 16], "turn": [26, 12, -10, -18, -22], "fore": [[-0.36, 0.0], [-0.22, 0.0]], "hind": [[-0.30, 0.0], [-0.12, 0.0]], "lift": -0.02, "jaw": 48, "tail": [-0.62, 0.42]},
	{"bend": [52, 48, 36, 30, 24], "fore": [[-0.46, 0.80], [-0.38, 0.66]], "hind": [[0.30, 0.0], [0.38, 0.0]], "lift": 0.06, "jaw": 34, "tail": [0.06, 0.02]},
	{"bend": [18, -16, -18, 14, 26], "fore": [[-0.40, 0.46], [-0.40, 0.46]], "hind": [[0.50, 0.40], [0.50, 0.40]], "lift": 0.24, "jaw": 60, "tail": [0.10, 0.60]},
	{"bend": [-26, -30, -34, -24, -10], "fore": [[-0.46, 0.16], [-0.40, 0.10]], "hind": [[0.46, 0.52], [0.52, 0.46]], "lift": 0.46, "jaw": 44, "tail": [0.08, 0.62]},
	{"bend": [10, 2, -18, -6, 18], "fore": [[-0.34, 0.0], [-0.34, 0.0]], "hind": [[0.26, 0.0], [0.26, 0.0]], "lift": -0.13, "jaw": 66, "tail": [0.50, 0.30]},
	{"bend": [70, 76, 66, 40, 16], "fore": [[-0.34, 0.86], [-0.24, 0.98]], "hind": [[-0.10, 0.0], [-0.02, 0.0]], "lift": -0.06, "jaw": 70, "tail": [0.55, 0.06]},
]
## Where the crown sits in each.
const HEADS := [Vector3(0, 0.40, -0.40), Vector3(0, 0.38, -0.74), Vector3(0.12, 0.50, -0.52), Vector3(0, 0.86, -0.52), Vector3(0, 0.62, -0.62), Vector3(0, 0.22, -0.66), Vector3(0, 0.36, -0.62), Vector3(0, 1.12, -0.20)]
## And of the rank that leaps with it: gathered, stretched, coming down.
const PACK_POSES := [
	{"bend": [50, 18, -52, -18, -10], "fore": [[0.14, 0.0], [0.10, 0.0]], "hind": [[-0.24, 0.0], [-0.18, 0.0]], "lift": 0.04, "tail": [0.2, 0.24]},
	{"bend": [0, -4, -6, 2, 6], "fore": [[-0.46, 0.14], [-0.38, 0.22]], "hind": [[0.50, 0.14], [0.56, 0.06]], "lift": 0.16, "jaw": 40, "tail": [0.04, 0.10]},
	{"bend": [-18, -26, -28, -16, -4], "fore": [[-0.40, 0.06], [-0.34, 0.02]], "hind": [[0.36, 0.40], [0.42, 0.34]], "lift": 0.30, "jaw": 52, "tail": [-0.08, 0.46]},
]
const GATHER := 0
const DASH := 1
const SKID := 2
const REACH := 3
const HANG := 4
const DIVE := 5
const LAND := 6
const BURST := 7

const POSES := {
	"after0": {}, "after1": {}, "after2": {},
	"streak0": {}, "streak1": {}, "streak2": {}, "rake0": {}, "rake1": {}, "rake2": {},
	"kick0": {}, "kick1": {}, "kick2": {},
	"hole0": {}, "hole1": {}, "hole2": {},
	"dive0": {}, "dive1": {},
	"heave0": {}, "heave1": {}, "heave2": {}, "heave3": {},
	"burst0": {}, "burst1": {}, "burst2": {}, "burst3": {},
	"tile0": {}, "tile1": {}, "tile2": {},
	"shade0": {}, "shade1": {},
	"link": {}, "coil": {}, "coilm": {}, "coilw": {},
	"lash0": {}, "lash1": {}, "lash2": {}, "lashm0": {}, "lashm1": {}, "lashm2": {}, "lashw0": {}, "lashw1": {}, "lashw2": {},
	"rip0": {}, "rip1": {}, "rip2": {}, "rip3": {},
	"slam0": {}, "slam1": {}, "slam2": {}, "slam3": {},
}


static func cut(name: String) -> Knife:
	var k := Knife.new()
	var f := int(name.right(1)) if name.right(1).is_valid_int() else 0
	if name.begins_with("after"):
		_after(k, f)
	elif name.begins_with("streak"):
		_streak(k, f)
	elif name.begins_with("rake"):
		_rake(k, f)
	elif name.begins_with("kick"):
		_kick(k, f, 0.36)
	elif name.begins_with("tile"):
		_kick(k, f, 0.14)
	elif name.begins_with("hole"):
		_hole(k, f)
	elif name.begins_with("dive"):
		_dive(k, f)
	elif name.begins_with("heave"):
		_heave(k, f)
	elif name.begins_with("burst"):
		_burst(k, f)
	elif name.begins_with("shade"):
		_shade(k, f)
	elif name == "link":
		_link(k)
	elif name.begins_with("coil"):
		_coil(k, tail_tier(name))
	elif name.begins_with("lash"):
		_lash(k, f, tail_tier(name))
	elif name.begins_with("rip"):
		_rip(k, f)
	else:
		_slam(k, f)
	return k


static func _flat(y: float) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, y, 0))


## The print of a rat gone past too fast: whole, then in strips.
static func _after(k: Knife, f: int) -> void:
	if f == 0:
		k.plate(k.dark, [Vector2(0, 1.35), Vector2(0.14, 1.15), Vector2(0.26, 0.95), Vector2(0.30, 0.62), Vector2(0.72, 0.92), Vector2(0.40, 0.45), Vector2(0.36, 0.0), Vector2(0.44, -0.5), Vector2(0.86, -1.25), Vector2(0.34, -0.85), Vector2(0.16, -1.1), Vector2(0.05, -2.6), Vector2(-0.10, -1.1), Vector2(-0.36, -0.8), Vector2(-0.78, -1.45), Vector2(-0.42, -0.45), Vector2(-0.36, 0.0), Vector2(-0.38, 0.45), Vector2(-0.66, 1.05), Vector2(-0.28, 0.65), Vector2(-0.24, 0.95), Vector2(-0.12, 1.18)], _flat(0.30), 0.10, INK)
		for c: Array in [[0.16, 0.5, 0.22, -1.0, 0.06], [-0.18, 0.6, -0.12, -0.5, 0.08], [0.0, -0.4, 0.02, -2.0, 0.05]]:
			k.sliver(Vector3(c[0], 0.37, -c[1]), Vector3(c[2], 0.37, -c[3]), c[4], Vector3.UP)
		return
	for c: Array in ([[-0.42, 0.7, -0.36, -1.7, 0.10], [-0.14, 1.2, -0.10, -1.1, 0.12], [0.14, 0.9, 0.06, -2.5, 0.13], [0.38, 0.5, 0.44, -1.4, 0.09]] if f == 1 else [[-0.36, 0.1, -0.30, -1.6, 0.06], [0.06, 0.2, 0.04, -2.4, 0.075], [0.40, -0.2, 0.42, -1.2, 0.05]]):
		k.strap(k.dark, [Vector3(c[0], 0.26, -c[1]), Vector3(lerpf(c[0], c[2], 0.4), 0.26, -lerpf(c[1], c[3], 0.35)), Vector3(c[2], 0.26, -c[3])], [0.01, c[4], 0.0], 0.06, Vector3.UP, INK)


## The whole of a dash, one long along +Z behind the rat: torn out of the street in
## one drawing, broken in the next, splinters in the last.
static func _streak(k: Knife, f: int) -> void:
	var rows := [[-0.62, 0.10, 0.78, 0.15, INK], [-0.34, 0.03, 0.97, 0.24, INK], [-0.06, 0.16, 0.86, 0.12, INK], [0.16, 0.02, 1.02, 0.27, INK], [0.48, 0.08, 0.90, 0.17, INK], [0.74, 0.24, 0.70, 0.09, INK]]
	for i in 6:
		var r: Array = rows[i]
		var x: float = r[0]
		var w: float = float(r[3]) * [1.0, 0.8, 0.55][f]
		var from: float = r[1]
		var to: float = r[2]
		if f == 0:
			k.strap(k.dark, [Vector3(x * 0.55, 0.16, from), Vector3(x * 0.9, 0.14, lerpf(from, to, 0.22)), Vector3(x * 1.0, 0.10, lerpf(from, to, 0.6)), Vector3(x * 1.15, 0.07, to)], [0.0, w, w * 0.75, 0.0], 0.06, Vector3.UP, INK)
			if i == 1 or i == 3:
				k.sliver(Vector3(x * 0.8, 0.23, lerpf(from, to, 0.10)), Vector3(x * 1.05, 0.18, lerpf(from, to, 0.62)), w * 0.36, Vector3.UP, BONE if i == 1 else RED)
			continue
		for part in 3:
			if f == 2 and (part + i) % 2:
				continue
			var a := lerpf(from, to, part / 3.0 + 0.05 + 0.06 * sin(i * 2.0 + part))
			var b := lerpf(from, to, (part + 1) / 3.0 - (0.06 if f == 1 else 0.14))
			k.strap(k.dark, [Vector3(x, 0.10, a), Vector3(x * 1.05, 0.10, lerpf(a, b, 0.4)), Vector3(x * 1.1, 0.07, b)], [0.0, w, 0.0], 0.05, Vector3.UP, INK)


## Four claws raked through the cobbles.
static func _rake(k: Knife, f: int) -> void:
	var worn: float = [1.0, 0.75, 0.45][f]
	for c: Array in [[-0.42, 0.5, 1.6, 0.11], [-0.14, 0.95, 2.3, 0.15], [0.16, 0.80, 2.0, 0.14], [0.44, 0.35, 1.4, 0.10]]:
		var a := Vector3(c[0], 0.05, -float(c[1]) * worn)
		var b := Vector3(float(c[0]) * 1.08 + 0.04, 0.05, float(c[2]) * (0.5 + 0.5 * worn))
		k.strap(k.dark, [a, a.lerp(b, 0.28), a.lerp(b, 0.6), b], [0.02, float(c[3]) * worn, float(c[3]) * 0.7 * worn, 0.0], 0.05, Vector3.UP, INK)
		if f < 2:
			k.sliver(a.lerp(b, 0.10) + Vector3.UP * 0.06, a.lerp(b, 0.62) + Vector3.UP * 0.06, float(c[3]) * 0.30, Vector3.UP, RED)


## Stones, or tiles, kicked out behind.
static func _kick(k: Knife, f: int, thick: float) -> void:
	for i in 7:
		var a := -1.05 + 0.35 * i + 0.12 * sin(i * 3.1)
		var far: float = [0.7, 1.6, 2.3][f] * (0.75 + 0.3 * absf(sin(i * 2.3)))
		var up: float = [0.35, 1.0, 0.25][f] * (0.7 + 0.5 * absf(sin(i * 1.7)))
		var size: float = (0.24 + 0.16 * absf(sin(i * 4.7))) * [1.0, 1.0, 0.75][f]
		var at := Vector3(sin(a) * far, up, cos(a) * far)
		k.dark.box(at, Vector3(size * 1.5, thick, size * 1.2), Basis.from_euler(Vector3(0.6 * sin(i * 2.0 + f), a + f, 0.7 * cos(i * 3.0 + f))), INK)
		if i % 2 == 0 and f < 2:
			k.sliver(at + Vector3(-size * 0.5, thick * 0.6 + 0.12, 0.05), at + Vector3(size * 0.5, thick * 0.6 + 0.10, -0.05), 0.05, Vector3(0, 1, 0.3))
	if f < 2:
		for i in 3:
			var a := -0.6 + 0.6 * i
			k.sliver(Vector3(sin(a) * 0.4, 0.06, cos(a) * 0.4), Vector3(sin(a) * (1.4 + f), 0.06, cos(a) * (1.4 + f)), 0.13, Vector3.UP, INK)


static func _hole(k: Knife, f: int) -> void:
	var r: float = [0.95, 1.15, 0.75][f]
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		var ra := r * (1.0 + 0.14 * sin(i * 2.7))
		var rb := r * (1.0 + 0.14 * sin((i + 1) * 2.7 if i < 13 else 0.0))
		k.marks.tri(Vector3(0, 0.06, 0), Vector3(cos(a) * ra, 0.06, sin(a) * ra * 0.9), Vector3(cos(b) * rb, 0.06, sin(b) * rb * 0.9), INK, Vector3(0, -1, 0))
	for i in 10:
		var a := TAU * i / 10.0 + 0.25 * sin(i * 3.3)
		var out: float = r * [1.05, 1.25, 1.15][f]
		var at := Vector3(sin(a) * out, [0.42, 0.22, 0.12][f], cos(a) * out * 0.9)
		var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, [-1.15, -0.7, -0.3][f] + 0.2 * sin(i * 2.1))
		k.dark.box(at, Vector3(0.52 + 0.14 * sin(i * 1.9), 0.22, 0.52), turn, INK)
		if i % 3 != 2:
			var up := turn * Vector3.UP
			k.sliver(at + up * 0.13 + turn * Vector3(-0.18, 0, 0.02), at + up * 0.13 + turn * Vector3(0.18, 0, -0.04), 0.055, up)
	if f == 0:
		_kick(k, 1, 0.3)


## What is last seen of it: hocks, rump, tail; then the tail.
static func _dive(k: Knife, f: int) -> void:
	if f == 0:
		var h := Knife.Hide.new([Vector3(0, -0.2, -0.35), Vector3(0, 0.55, -0.22), Vector3(0, 1.15, 0.0), Vector3(0, 1.55, 0.25), Vector3(0, 1.68, 0.42)], [Vector2(0.50, 0.46), Vector2(0.62, 0.56), Vector2(0.62, 0.55), Vector2(0.36, 0.32), Vector2(0.10, 0.10)], 0.0, 2)
		k.skin(k.dark, h, 12, INK)
		k.rags(k.dark, h, 1.6, [[0.9, 0.2, 0.30], [2.2, 0.2, 0.36], [3.1, 0.2, 0.30], [4.3, 0.2, 0.36], [5.4, 0.2, 0.3]], INK, 0.8)
		for c: Array in [[0.7, 0.5, 2.6, 0.35, 0.08], [0.9, -0.4, 2.2, -0.5, 0.10], [1.2, 1.3, 2.4, 1.1, 0.07]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
		for s: float in [-1.0, 1.0]:
			k.dark.tube([Vector3(s * 0.45, 1.0, 0.05), Vector3(s * 0.95, 1.25, 0.25), Vector3(s * 1.05, 0.85 + 0.25 * s, 0.45), Vector3(s * 1.45, 0.95 + 0.35 * s, 0.5)], [0.34, 0.26, 0.13, 0.11], INK, 6)
			for c in 3:
				var at := Vector3(s * 1.45, 0.95 + 0.35 * s, 0.5)
				k.pale.tube([at, at + Vector3(s * 0.34, 0.16 * (c - 1) + 0.1, 0.05)], [0.07, 0.015], BONE, 4)
		_ringed(k, [Vector3(0, 1.6, 0.4), Vector3(0.1, 2.3, 0.5), Vector3(0.55, 2.85, 0.5), Vector3(1.05, 2.75, 0.5), Vector3(1.2, 2.3, 0.5)], 0.16, 0.04)
		return
	_ringed(k, [Vector3(0, 0.0, 0), Vector3(-0.05, 0.6, 0.1), Vector3(0.3, 1.15, 0.2), Vector3(0.8, 1.2, 0.2), Vector3(1.0, 0.8, 0.2)], 0.14, 0.04)


static func _ringed(k: Knife, points: Array, a: float, z: float) -> void:
	var path := Knife.curve(points, 4)
	k.pale.tube(path, Knife.taper(a, z, path.size()), BONE, 6)
	for i in range(1, path.size() - 2):
		var t := i / float(path.size())
		var w := lerpf(a, z, t) * 1.12
		var along: Vector3 = (path[i + 1] - path[i]).normalized()
		k.marks.tube([path[i] - along * 0.035, path[i] + along * 0.035], [w, w], INK, 6)


## Street lifted by something running under it: the head of it, then what is left.
static func _heave(k: Knife, f: int) -> void:
	var up: float = [0.85, 0.60, 0.26, 0.10][f]
	var lean: float = [0.95, 0.75, 0.35, 0.12][f]
	for q: Array in [[-0.62, -0.35, 1.0, 1.0], [0.58, -0.20, -1.0, 0.95], [-0.52, 0.45, 1.0, 0.85], [0.62, 0.55, -1.0, 1.05], [0.02, 0.05, 0.3, 0.75]]:
		var away := 1.0 + 0.12 * f
		var at := Vector3(float(q[0]) * away, up * float(q[3]) * 0.55, q[1])
		var turn := Basis(Vector3.UP, 0.35 * sin(float(q[1]) * 9.0)) * Basis(Vector3.BACK, float(q[2]) * lean)
		k.dark.box(at, Vector3(0.80 * float(q[3]), 0.30, 0.70), turn, INK)
		var n := turn * Vector3.UP
		# The earth side of each stone is pale.
		if f < 3 or float(q[3]) > 0.9:
			k.sliver(at + n * 0.17 + turn * Vector3(-0.30, 0, 0.14), at + n * 0.17 + turn * Vector3(0.28, 0, -0.12), 0.11, n)
		if f < 2:
			k.sliver(at + n * 0.17 + turn * Vector3(-0.18, 0, 0.26), at + n * 0.17 + turn * Vector3(0.30, 0, 0.16), 0.05, n)
	if f < 2:
		# A seam of dark, and two eyes' worth of red in it.
		k.sliver(Vector3(-0.05, up * 0.5 + 0.25, 0.75), Vector3(0.05, up * 0.5 + 0.25, -0.75), 0.20, Vector3.UP, INK)
		for s: float in [-1.0, 1.0]:
			k.sliver(Vector3(s * 0.03, up * 0.5 + 0.32, -0.36), Vector3(s * 0.22, up * 0.5 + 0.32, -0.08 + 0.08 * s), 0.09, Vector3.UP, RED)


## Up through it.
static func _burst(k: Knife, f: int) -> void:
	if f < 3:
		for i in 9:
			var a := TAU * i / 9.0 + 0.3 * sin(i * 2.9)
			var far: float = [1.3, 2.6, 3.1][f] * (0.75 + 0.35 * absf(sin(i * 1.9)))
			var near: float = [0.1, 0.5, 1.5][f]
			var w: float = [0.26, 0.40, 0.24][f]
			k.strap(k.dark, [Vector3(sin(a) * near, 0.08, cos(a) * near), Vector3(sin(a) * far * 0.45, 0.08, cos(a) * far * 0.45), Vector3(sin(a) * far, 0.06, cos(a) * far)], [w * 0.7, w, 0.0], 0.06, Vector3.UP, INK)
			if f == 1:
				k.sliver(Vector3(sin(a) * 0.5, 0.13, cos(a) * 0.5), Vector3(sin(a) * far * 0.7, 0.13, cos(a) * far * 0.7), 0.10, Vector3.UP, RED)
	var up: float = [1.1, 2.6, 2.2, 0.0][f]
	if f == 1 or f == 2:
		# Earth thrown straight up, in thorns.
		for i in 7:
			var a := TAU * i / 7.0
			var foot := Vector3(sin(a) * 1.1, 0, cos(a) * 0.9)
			var tip := foot * 1.8 + Vector3.UP * up * (0.6 + 0.5 * absf(sin(i * 2.2)))
			if f == 2:
				foot = foot.lerp(tip, 0.45)
			k.dark.tube([foot, foot.lerp(tip, 0.4), tip], [0.30 if f == 1 else 0.10, 0.22, 0.01], INK, 5)
			if f == 1 and cos(a) > -0.3:
				k.sliver(foot.lerp(tip, 0.1) + Vector3(0, 0, 0.26), foot.lerp(tip, 0.75) + Vector3(0, 0, 0.16), 0.07, Vector3(0, 0.5, 1))
	for i in 12:
		var a := TAU * i / 12.0 + 0.4 * sin(i * 4.1)
		var far: float = [0.9, 1.7, 2.7, 3.0][f] * (0.7 + 0.4 * absf(sin(i * 2.7)))
		var high: float = [0.3, 1.5, 2.0, 0.12][f] * (0.5 + 0.8 * absf(sin(i * 1.3)))
		var size := 0.42 + 0.22 * absf(sin(i * 5.3))
		var turn := Basis.from_euler(Vector3(sin(i * 2.0) * 0.9 * minf(1.0, f + 0.4), a, cos(i * 3.0) * 0.9)) if f < 3 else Basis(Vector3.UP, a * 2.0)
		var at := Vector3(sin(a) * far, high, cos(a) * far)
		k.dark.box(at, Vector3(size * 1.35, 0.26, size), turn, INK)
		var n := turn * Vector3.UP
		if i % 3 == 0:
			k.sliver(at + n * 0.15 + turn * Vector3(-size * 0.45, 0, 0), at + n * 0.15 + turn * Vector3(size * 0.45, 0, 0.05), 0.07, n)


## The shadow of something above, hatched.
static func _shade(k: Knife, f: int) -> void:
	for i in 6:
		var t := (i - 2.5 + 0.25 * f) / 3.0
		var half := 0.95 * sqrt(maxf(0.05, 1.0 - t * t)) * (0.9 + 0.2 * sin(i * 3.0 + f))
		k.sliver(Vector3(-half + 0.22 * t, 0.05, t * 0.80 + 0.12), Vector3(half + 0.22 * t, 0.05, t * 0.80 - 0.12), 0.085, Vector3.UP, INK)


## The swung tail's thickness by its tier (movement_art.gd TAIL_TIERS): "" as thick
## as the Lead Rat's own tail, "m" and "w" as Tail Swing is taken further.
static func tail_tier(name: String) -> int:
	return 1 if name.contains("m") else 2 if name.contains("w") else 0


## A joint of the tail, one long along Z: 0.52 of its width across at the most.
static func _link(k: Knife) -> void:
	k.pale.tube([Vector3(0, 0, 0.5), Vector3(0, 0, 0.2), Vector3(0, 0, -0.42)], [0.46, 0.52, 0.46], BONE, 6)
	k.marks.tube([Vector3(0, 0, -0.42), Vector3(0, 0, -0.54)], [0.52, 0.52], INK, 6)


## Twice round whatever it caught, and the tip of it: the thin end of the tail,
## as thick as the links that reach it (placed at 1.25 the Lead Rat's size).
static func _coil(k: Knife, tier: int) -> void:
	var path := []
	for i in 25:
		var a := TAU * i / 11.0
		path.append(Vector3(cos(a) * 0.62, 0.55 - i * 0.05, sin(a) * 0.62))
	path.append(Vector3(1.05, -0.75, 0.35))
	path.append(Vector3(1.25, -0.40, 0.45))
	var w := Knife.taper([0.055, 0.085, 0.12][tier], [0.026, 0.034, 0.045][tier], path.size())
	k.pale.tube(path, w, BONE, 6)
	for i in range(2, 24, 2):
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i]).normalized()
		k.marks.tube([path[i] - along * 0.05, path[i] + along * 0.05], [float(w[i]) * 1.12, float(w[i]) * 1.12], INK, 6)


## The tail let go: a whip with nothing on its end, as thick as the Lead Rat's own
## tail at the first tier (rat_meshes.gd cuts that 0.062-0.07 at the root).
static func _lash(k: Knife, f: int, tier: int) -> void:
	var root: float = [0.075, 0.11, 0.16][tier]
	var tip: float = [0.03, 0.04, 0.05][tier]
	if f == 0:
		_ringed(k, [Vector3(0, 0.4, 0.4), Vector3(0.4, 1.0, 1.6), Vector3(-0.5, 1.5, 2.6), Vector3(0.5, 2.1, 3.3), Vector3(1.4, 2.0, 3.0), Vector3(1.3, 1.4, 2.7)], root, tip)
	elif f == 1:
		_ringed(k, [Vector3(0, 0.4, 0.4), Vector3(-0.6, 0.8, 1.3), Vector3(0.3, 1.0, 2.2), Vector3(1.2, 1.5, 2.1), Vector3(1.2, 2.0, 1.5), Vector3(0.6, 1.9, 1.3)], root, tip)
	else:
		_ringed(k, [Vector3(0, 0.35, 0.4), Vector3(0.4, 0.6, 1.1), Vector3(-0.2, 0.6, 1.9), Vector3(-0.8, 0.9, 1.9), Vector3(-0.8, 1.1, 1.5)], root * 0.94, tip)
	if f < 2:
		for i in 3:
			var a := 0.5 * i
			k.sliver(Vector3(1.5 + 0.35 * cos(a), 1.6 + 0.4 * i, 2.8 - f), Vector3(2.2 + 0.4 * cos(a), 1.75 + 0.55 * i, 2.8 - f), 0.07, Vector3(0, 0.5, 1), INK)


## Torn out of one place: black first, then the edges of the tear, then nothing.
static func _rip(k: Knife, f: int) -> void:
	var n := 13
	var out := []
	for i in n * 2:
		var a := TAU * i / (n * 2.0)
		var spike := (1.0 if i % 2 == 0 else 0.55) * (0.8 + 0.35 * absf(sin(i * 2.6)))
		out.append(Vector2(cos(a) * 1.75 * spike, sin(a) * 1.55 * spike + 1.0))
	if f == 0:
		k.plate(k.dark, out, Transform3D.IDENTITY, 0.12, INK)
		# Two eyes and the teeth, in the moment it is nowhere.
		for s: float in [-1.0, 1.0]:
			k.sliver(Vector3(s * 0.16, 0.98, 0.10), Vector3(s * 0.66, 1.28 + 0.06 * s, 0.10), 0.15, Vector3.BACK, RED)
			k.sliver(Vector3(s * 0.13, 0.66, 0.10), Vector3(s * 0.11, 0.16 + 0.08 * s, 0.10), 0.10, Vector3.BACK)
			for i in 2:
				k.sliver(Vector3(s * 0.30, 0.74 - 0.12 * i, 0.10), Vector3(s * 0.98, 0.80 - 0.34 * i, 0.10), 0.035, Vector3.BACK)
		return
	for i in n:
		var a := TAU * i / n + 0.2 * sin(i * 3.0)
		var near: float = [0.0, 0.75, 1.35, 1.9][f] * (0.85 + 0.2 * sin(i * 2.0))
		var far: float = [0.0, 2.3, 2.4, 2.35][f] * (0.75 + 0.35 * absf(sin(i * 1.7)))
		if far < near + 0.15 or (f == 3 and i % 2):
			continue
		var w: float = [0.0, 0.26, 0.17, 0.10][f]
		var d := Vector3(cos(a), sin(a), 0)
		var c := Vector3(0, 1.0, 0)
		k.strap(k.dark, [c + d * near, c + d * lerpf(near, far, 0.4), c + d * far], [w * 0.4, w, 0.0], 0.10, Vector3.BACK, INK)
		if f == 1 and i % 2 == 0:
			k.sliver(c + d * near + Vector3(0, 0, 0.1), c + d * lerpf(near, far, 0.8) + Vector3(0, 0, 0.1), 0.06, Vector3.BACK, RED)


## Come down on it: the street gouged outwards by as many claws.
static func _slam(k: Knife, f: int) -> void:
	for i in 11:
		var a := TAU * i / 11.0 + 0.25 * sin(i * 3.7)
		var h := 0.7 + 0.4 * absf(sin(i * 2.1))
		var near: float = [0.5, 0.95, 1.55, 1.95][f]
		var far: float = [1.7, 2.5, 2.6, 2.5][f] * h
		if far < near + 0.15:
			continue
		var w: float = [0.22, 0.24, 0.15, 0.09][f] * h
		var d := Vector3(sin(a), 0, cos(a))
		var bend := Vector3(d.z, 0, -d.x) * 0.22 * (far - near)
		k.strap(k.dark, [d * near + Vector3.UP * 0.07, d * lerpf(near, far, 0.35) + bend * 0.7 + Vector3.UP * 0.07, d * far + Vector3.UP * 0.06], [w * 0.6, w, 0.0], 0.05, Vector3.UP, INK)
		if f < 2 and i % 2 == 0:
			k.sliver(d * near + Vector3.UP * 0.12, d * lerpf(near, far, 0.7) + bend * 0.5 + Vector3.UP * 0.12, w * 0.32, Vector3.UP, RED if i % 4 == 0 else BONE)
