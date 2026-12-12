extends RefCounted
## The town's stray dogs, cut with the Exterminators' knife (bosses/knife.gd): a
## lean black cur, its ribs, shoulder blades and hip bones showing through the
## coat in bone, the hackles up along its back, a long muzzle with the fangs out
## over the lip, one ear torn and its tail tucked under. It stands, gallops in two
## drawings, sinks to spring, goes at the rat with its jaws wide, and lies dead.
## +Z ahead, +X its left, metres; the street at Y 0. Nose to rump about 1.9.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const INK := Knife.INK
const RED := Knife.RED
const RIM := 0.06

## The drawings in the order the Prey place them.
const ORDER := ["stand", "bound0", "bound1", "crouch", "leap", "dead", "snarl", "land"]
const STAND := 0
const BOUND := 1
const CROUCH := 3
const LEAP := 4
const DEAD := 5
const SNARL := 6
const LAND := 7

## back: the middle of the body at the rump, the loin and the withers. head and
## look. fore and hind: [ahead, lift] of the left foot and the right. heel: where
## the hock is from the hind foot; stiff legs are straight. elbow: where the
## elbows go. ears: 0 pricked, 1 laid back. jaw: 0 shut, 1 wide. hackles: how
## high the ridge stands. tail: points from its root.
const POSES := {
	"stand": {"back": [Vector3(0, 0.74, -0.56), Vector3(0, 0.80, -0.14), Vector3(0, 0.78, 0.30)], "head": Vector3(0, 0.90, 0.80), "look": Vector3(0.06, -0.28, 1),
		"fore": [[0.34, 0.0], [0.27, 0.0]], "hind": [[-0.66, 0.0], [-0.60, 0.0]], "ears": 0.05, "jaw": 0.12, "hackles": 0.45,
		"tail": [Vector3(0, -0.09, -0.13), Vector3(0.03, -0.25, -0.21), Vector3(0.05, -0.41, -0.21), Vector3(0.04, -0.52, -0.13)]},
	# A gallop in two: gathered with every foot under it, then stretched out flat.
	"bound0": {"tall": 0.06, "back": [Vector3(0, 0.70, -0.42), Vector3(0, 0.90, -0.06), Vector3(0, 0.76, 0.30)], "head": Vector3(0, 0.80, 0.80), "look": Vector3(0, -0.42, 1),
		"fore": [[0.04, 0.16], [0.16, 0.04]], "hind": [[0.08, 0.02], [-0.04, 0.12]], "heel": Vector3(0, 0.17, -0.10), "elbow": Vector3(0, 0.6, -1.0),
		"ears": 0.35, "jaw": 0.2, "hackles": 0.4,
		"tail": [Vector3(0, -0.05, -0.14), Vector3(0.02, -0.14, -0.26), Vector3(0.04, -0.26, -0.32), Vector3(0.02, -0.36, -0.32)]},
	"bound1": {"tall": 0.10, "back": [Vector3(0, 0.78, -0.66), Vector3(0, 0.80, -0.20), Vector3(0, 0.84, 0.32)], "head": Vector3(0, 0.90, 0.94), "look": Vector3(0, -0.12, 1),
		"fore": [[0.98, 0.22], [0.82, 0.10]], "hind": [[-1.12, 0.24], [-0.98, 0.12]], "heel": Vector3(0, 0.10, 0.16), "elbow": Vector3(0, -0.2, -1.0),
		"ears": 0.45, "jaw": 0.3, "hackles": 0.3,
		"tail": [Vector3(0, 0.0, -0.16), Vector3(0.02, -0.04, -0.32), Vector3(0.04, -0.10, -0.46), Vector3(0.02, -0.12, -0.58)]},
	# The head goes high and the neck stiffens before it drops onto its elbows.
	"snarl": {"back": [Vector3(0, 0.72, -0.62), Vector3(0, 0.87, -0.15), Vector3(0, 0.93, 0.26)], "head": Vector3(0.055, 1.18, 0.67), "look": Vector3(-0.15, 0.45, 1),
		"fore": [[0.56, 0.0], [0.26, 0.0]], "hind": [[-0.60, 0.0], [-0.71, 0.0]], "ears": 0.32, "jaw": 1.0, "hackles": 1.28,
		"tail": [Vector3(0, 0.06, -0.12), Vector3(0.08, 0.14, -0.32), Vector3(0.10, 0.18, -0.43), Vector3(0.16, 0.28, -0.52)]},
	# Its feet brake and the jaws meet low on the street.
	"land": {"back": [Vector3(0, 0.78, -0.60), Vector3(0, 0.66, -0.19), Vector3(0, 0.46, 0.32)], "head": Vector3(0.01, 0.30, 0.87), "look": Vector3(0, -0.20, 1),
		"fore": [[0.74, 0.0], [0.65, 0.0]], "hind": [[-0.96, 0.0], [-0.76, 0.0]], "heel": Vector3(0, 0.08, 0.08), "elbow": Vector3(0, 0.8, -0.3),
		"ears": 0.9, "jaw": 0.1, "hackles": 0.6, "low": 0.16,
		"tail": [Vector3(0, 0.06, -0.16), Vector3(0.04, 0.16, -0.32), Vector3(0.07, 0.22, -0.43), Vector3(0.14, 0.31, -0.52)]},
	# The tell: down on its elbows, the rump up, the lips off the teeth.
	"crouch": {"back": [Vector3(0, 0.70, -0.48), Vector3(0, 0.60, -0.10), Vector3(0, 0.48, 0.28)], "head": Vector3(0, 0.42, 0.80), "look": Vector3(0, 0.0, 1),
		"fore": [[0.62, 0.0], [0.52, 0.0]], "hind": [[-0.30, 0.0], [-0.40, 0.0]], "heel": Vector3(0, 0.08, -0.20), "elbow": Vector3(0, 1.0, -0.4),
		"ears": 0.8, "jaw": 0.75, "hackles": 1.0, "low": 0.1,
		"tail": [Vector3(0, -0.02, -0.16), Vector3(0.02, -0.08, -0.32), Vector3(0.02, -0.14, -0.46), Vector3(0.0, -0.16, -0.56)]},
	# The spring: off the hind feet, the forelegs up and the jaws as wide as they go.
	"leap": {"back": [Vector3(0, 0.62, -0.62), Vector3(0, 0.80, -0.18), Vector3(0, 0.96, 0.24)], "head": Vector3(0, 1.06, 0.74), "look": Vector3(0, 0.22, 1),
		"fore": [[0.92, 0.70], [0.80, 0.58]], "hind": [[-1.14, 0.08], [-1.04, 0.0]], "heel": Vector3(0, 0.08, 0.16), "elbow": Vector3(0, -0.5, -1.0),
		"ears": 0.6, "jaw": 1.0, "hackles": 0.9,
		"tail": [Vector3(0, 0.0, -0.18), Vector3(0, 0.02, -0.36), Vector3(0.03, 0.05, -0.52), Vector3(0.02, 0.10, -0.64)]},
	# Lying as it fell: drawn about its middle on stiff legs; the Prey roll it.
	"dead": {"back": [Vector3(0, 0.0, -0.58), Vector3(0, 0.02, -0.16), Vector3(0, 0.0, 0.30)], "head": Vector3(0.02, -0.02, 0.82), "look": Vector3(0.2, -0.12, 1),
		"fore": [[0.88, 0.0], [0.72, 0.05]], "hind": [[-1.06, 0.0], [-0.92, 0.05]], "ground": -0.62, "stiff": true,
		"ears": 0.6, "jaw": 0.5, "hackles": 0.0, "dead": true,
		"tail": [Vector3(0, 0.0, -0.18), Vector3(0.05, 0.0, -0.38), Vector3(0.03, 0.0, -0.58), Vector3(-0.04, 0.0, -0.72)]},
}

## The head is drawn larger than life, so that it reads from the roofs; the ears
## larger still.
const HEAD := 1.42
const EARS := 1.15


static func _spine(p: Dictionary) -> Array:
	var tall: float = p.get("tall", 0.0)
	var out := []
	for v: Vector3 in p.back:
		out.append(v + Vector3.UP * tall)
	return out


## Deep at the brisket and tucked right up under the loin.
static func _wave(u: float, a: float) -> float:
	var under := maxf(0.0, -cos(a))
	return 1.0 + under * (0.5 * clampf(1.0 - absf(u - 3.05) * 1.2, 0.0, 1.0) - 0.42 * clampf(1.0 - absf(u - 1.85) * 1.1, 0.0, 1.0))


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var back := _spine(p)
	var rump: Vector3 = back[0]
	var withers: Vector3 = back[2]
	var tail_root: Vector3 = rump + (rump - back[1]).normalized() * 0.15 + Vector3(0, 0.02, 0)
	var chest: Vector3 = withers + (withers - back[1]).normalized() * 0.16 + Vector3(0, -0.04, 0)
	var h := Knife.Hide.new([tail_root, rump, back[1], withers, chest], [Vector2(0.06, 0.06), Vector2(0.14, 0.15), Vector2(0.10, 0.11), Vector2(0.186, 0.214), Vector2(0.141, 0.18)], 0.0, 3, _wave, Vector3.UP)
	k.skin(k.dark, h, 12, INK)
	_coat(k, h, p)
	_legs(k, h, p)
	_tail(k, tail_root, p)
	_head(k, withers, p)
	return k


## What the coat shows of a starved dog: the ribs, the blades, the hip bones and
## the haunch in bone; a ridge of hackles and a ragged belly in black.
static func _coat(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	k.gouge(h, Vector2(3.35, 0.14), Vector2(1.75, 0.06), 0.022, BONE, 0.05, 0.012)
	for s: float in [-1.0, 1.0]:
		# The shoulder blade: a long crescent down the front of the ribs.
		k.gouge(h, Vector2(3.42, s * 0.30), Vector2(2.98, s * 1.38), 0.026, BONE, s * 0.16, 0.012)
		# Every rib it has, long and thin, uneven, slanting back as they go down;
		# fewer on the right.
		var ribs: Array = [[2.92, 0.50, 2.62, 2.40, 0.023], [2.70, 0.62, 2.40, 2.30, 0.021], [2.50, 0.80, 2.24, 2.05, 0.019], [2.31, 1.02, 2.12, 1.70, 0.015]]
		for r in ribs.size():
			if s < 0.0 and r == 2:
				continue
			var rib: Array = ribs[r]
			k.gouge(h, Vector2(rib[0], s * rib[1]), Vector2(rib[2], s * rib[3]), rib[4], BONE, s * 0.10, 0.012)
		# The point of the hip, standing up out of the rump.
		k.gouge(h, Vector2(1.34, s * 0.30), Vector2(0.78, s * 0.62), 0.017, BONE, 0.0, 0.012)
	var low: float = p.get("low", 0.0)
	for row: Array in [[2.65, 0.10], [2.95, 0.13], [3.25, 0.08]]:
		var long: float = float(row[1]) * (1.0 - low * 4.0)
		if long > 0.02:
			k.rags(k.dark, h, row[0], [[PI + 0.40, 0.10, long], [PI - 0.32, 0.09, long * 0.75]], INK, 0.35)
	_hackles(k, h, [[1.55, 0.06, 0.15], [1.95, 0.08, -0.12], [2.35, 0.10, 0.10], [2.75, 0.12, -0.08], [3.15, 0.11, 0.12]], float(p.get("hackles", 0.0)))


## A ridge of black tufts along the spine, lying back, standing as it means it.
static func _hackles(k: Knife, h: Knife.Hide, rows: Array, amount: float) -> void:
	if amount <= 0.0:
		return
	for row: Array in rows:
		var u: float = row[0]
		var long: float = float(row[1]) * (0.35 + 0.65 * amount)
		var ahead := (h.middle(minf(u + 0.1, h.last)) - h.middle(maxf(u - 0.1, 0.0))).normalized()
		var lie := (h.out(u, float(row[2])) - ahead * (1.5 - 0.6 * amount)).normalized()
		k.rags(k.dark, h, u, [[float(row[2]), 0.20, long], [float(row[2]) * -3.0, 0.16, long * 0.7]], INK, 0.0, lie)


static func _legs(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var ground: float = p.get("ground", 0.0)
	var fore: Array = p.fore
	var hind: Array = p.hind
	var stiff: bool = p.get("stiff", false)
	var elbow: Vector3 = p.get("elbow", Vector3(0, 0.15, -1.0))
	var heel_at: Vector3 = p.get("heel", Vector3(0, 0.20, -0.07))
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		# Forelegs: long and thin, straight down from the blade, the elbow behind.
		var shoulder := h.at(3.0, s * 1.25, -0.05)
		var paw := Vector3(s * 0.10, ground + 0.035 + float(fore[i][1]), float(fore[i][0]))
		var reach := Vector2(0.40, 0.44)
		if stiff:
			reach = Vector2.ONE * shoulder.distance_to(paw) * 0.5
		k.limb(k.dark, shoulder, paw, reach, elbow, [0.085, 0.07, 0.05, 0.042, 0.037], INK, 6)
		_paw(k, paw, Vector3(s * 0.08, 0, 1).normalized())
		# Hind legs: a hard thigh, the stifle ahead, the hock high and behind.
		var hip := h.at(1.05, s * 1.2, -0.04)
		var foot := Vector3(s * 0.105, ground + 0.035 + float(hind[i][1]), float(hind[i][0]))
		var heel := foot + heel_at
		var thigh := Vector2(0.34, 0.33)
		if stiff:
			heel = hip.lerp(foot, 0.72)
			thigh = Vector2.ONE * hip.distance_to(heel) * 0.5
		k.limb(k.dark, hip, heel, thigh, Vector3(0, 0, 1), [0.11, 0.09, 0.055, 0.042, 0.038], INK, 6)
		k.dark.tube([heel, heel.lerp(foot, 0.5), foot], [0.04, 0.036, 0.034], INK, 5)
		_paw(k, foot, Vector3(s * 0.05, 0, 1).normalized())


static func _paw(k: Knife, at: Vector3, ahead: Vector3) -> void:
	k.dark.tube([at - ahead * 0.04, at + ahead * 0.035, at + ahead * 0.075], [0.056, 0.069, 0.045], INK, 5)


## Down and under, the end of it curling forward between the hocks; a few hairs
## hanging off it.
static func _tail(k: Knife, root: Vector3, p: Dictionary) -> void:
	var points := [root]
	for at: Vector3 in p.tail:
		points.append(root + at)
	k.whip(k.dark, points, 0.055, 0.02, INK, 6)
	var path := Knife.curve(points, 2)
	for c: int in [2, 4, 5]:
		if c + 1 >= path.size():
			continue
		var at: Vector3 = path[c]
		var along: Vector3 = ((path[c + 1] as Vector3) - (path[c - 1] as Vector3)).normalized()
		var under := along.cross(Vector3.RIGHT).normalized()
		if under.y > 0.0:
			under = -under
		var long: float = [0.0, 0.0, 0.09, 0.0, 0.12, 0.07][c]
		k.dark.tri(at - along * 0.04, at + along * 0.03, at + under * long - along * 0.06, INK, at - under)


static func _head(k: Knife, withers: Vector3, p: Dictionary) -> void:
	var tall: float = p.get("tall", 0.0)
	var at: Vector3 = (p.head as Vector3) + Vector3.UP * tall
	var look: Vector3 = (p.look as Vector3).normalized()
	var left := Vector3.UP.cross(look).normalized()
	var top := look.cross(left)
	var m := HEAD
	var dead: bool = p.get("dead", false)
	# The neck: thick and low, carrying the hackles on up to the skull.
	var nape := at - look * 0.09 * m + top * 0.02
	var neck := Knife.Hide.new([withers + Vector3(0, 0.04, -0.04), withers.lerp(nape, 0.5) + top * 0.03, nape], [Vector2(0.13, 0.16), Vector2(0.10, 0.11), Vector2(0.085, 0.085)], 0.0, 2, Callable(), Vector3.UP)
	k.skin(k.dark, neck, 9, INK)
	_hackles(k, neck, [[0.45, 0.10, 0.1], [1.0, 0.09, -0.14], [1.55, 0.07, 0.08]], float(p.get("hackles", 0.0)))
	# A torn pale collar. A strap dangles from the side that lost its buckle.
	var strap := withers.lerp(nape, 0.58) + top * 0.022
	var axis := (nape - withers).normalized()
	k.marks.tube([strap - axis * 0.058, strap, strap + axis * 0.052], [0.151, 0.162, 0.139], BONE, 10)
	k.marks.tube([strap - axis * 0.040, strap - axis * 0.015], [0.164, 0.166], INK, 10)
	var tag := strap + left * 0.13
	k.strap(k.dark, [tag, tag + left * 0.09 - top * 0.067, tag + left * 0.11 - top * 0.20 - axis * 0.12], [0.055, 0.064, 0.013], 0.015, axis, INK)
	# The skull: a wedge, wide between the ears, down a long muzzle that drops a
	# little at the nose.
	var hh := Knife.Hide.new([at - look * 0.11 * m, at + (look * 0.01 + top * 0.01) * m, at + (look * 0.13 - top * 0.008) * m, at + (look * 0.26 - top * 0.024) * m, at + (look * 0.38 - top * 0.034) * m],
		[Vector2(0.075, 0.07) * m, Vector2(0.131, 0.11) * m, Vector2(0.08, 0.073) * m, Vector2(0.052, 0.050) * m, Vector2(0.033, 0.035) * m], 0.0, 2, Callable(), top)
	k.skin(k.dark, hh, 10, INK)
	var nose := at + (look * 0.38 - top * 0.029) * m
	k.dark.tube([nose - look * 0.055, nose, nose + look * 0.041], [0.036, 0.074, 0.032], INK, 7)
	k.sliver(nose - left * 0.047 + top * 0.054, nose + left * 0.022 + top * 0.071, 0.014, top)
	k.gouge(hh, Vector2(0.45, 0.73), Vector2(1.48, 0.27), 0.022, BONE, -0.10, 0.011)
	# The lower jaw, hung open as far as it means it, and red inside.
	var jaw: float = p.get("jaw", 0.0)
	var low := (look - top * (0.16 + 1.1 * jaw)).normalized()
	var jaw_up := low.cross(left).normalized()
	if jaw_up.dot(top) < 0.0:
		jaw_up = -jaw_up
	var hinge := at + (look * 0.04 - top * 0.045) * m
	var chin := hinge + low * 0.30 * m
	k.dark.tube([hinge - look * 0.03 * m, hinge + low * 0.13 * m, chin], [0.042 * m, 0.032 * m, 0.017 * m], INK, 6)
	var lip := at + (look * 0.34 - top * 0.062) * m
	if jaw > 0.2:
		for s: float in [-1.0, 1.0]:
			k.marks.tri(hinge + left * s * 0.045 * m, lip + left * s * 0.02 * m, chin + left * s * 0.016 * m, RED, hinge - top * 0.3)
		k.marks.tri(hinge + left * 0.045 * m, hinge - left * 0.045 * m, chin, RED, hinge - top)
		k.marks.tri(hinge + left * 0.04 * m, hinge - left * 0.04 * m, lip, RED, hinge + top)
	if dead:
		# The tongue out of the side of its mouth.
		var out := hinge + low * 0.16 * m + left * 0.02 * m
		k.marks.tube([out, chin + (left * 0.06 + low * 0.02) * m, chin + (left * 0.11 - top * 0.05 + look * 0.03) * m], [0.032 * m, 0.028 * m, 0.012 * m], RED, 5)
	# The fangs: the top ones out over the lip even with its mouth shut.
	for s: float in [-1.0, 1.0]:
		var fang := at + (look * 0.30 - top * 0.066) * m + left * s * 0.028 * m
		k.pale.tube([fang, fang + (look * 0.012 - top * (0.085 if s > 0.0 else 0.072)) * m], [0.017 * m, 0.004], BONE, 4)
		if jaw > 0.3:
			var under := chin - low * 0.035 * m + left * s * 0.02 * m
			k.pale.tube([under, under + jaw_up * (0.062 if s < 0.0 else 0.05) * m], [0.015 * m, 0.004], BONE, 4)
			# A few of the side teeth, not all.
			for t: Array in ([[0.21, 0.036], [0.15, 0.026]] if s > 0.0 else [[0.18, 0.03]]):
				var tooth := at + (look * float(t[0]) - top * 0.062) * m + left * s * 0.04 * m
				k.pale.tube([tooth, tooth - top * float(t[1]) * m], [0.011 * m, 0.003], BONE, 4)
	# Ears: tall pricked triangles at the back of the skull, laid flat when it
	# means it; the left one torn.
	var laid: float = p.get("ears", 0.0)
	for s: float in [-1.0, 1.0]:
		var root := at + (top * 0.055 + left * s * 0.072 - look * 0.06) * m
		var up := (top * 0.92 + left * s * 0.24 + look * 0.06).normalized().lerp((top * 0.2 + left * s * 0.42 - look * 0.88).normalized(), laid).normalized()
		var face := (look - up * look.dot(up)).normalized()
		var outer := (left * s - up * (left * s).dot(up) - face * (left * s).dot(face)).normalized()
		var x := outer * m * EARS
		var y := up * m * EARS
		var z := face * m * EARS
		var inner := root - x * 0.045 + z * 0.01
		var rim := root + x * 0.07 + z * 0.01
		var behind := root + x * 0.012 - z * 0.06
		var tip := root + x * 0.02 + y * 0.203 - z * 0.015
		if s < 0.0:
			tip = root + x * 0.158 + y * 0.075 - z * 0.072
		var edge := [rim, tip]
		if s > 0.0:
			edge = [rim, rim.lerp(tip, 0.30), rim.lerp(tip, 0.42) - x * 0.04, rim.lerp(tip, 0.52), tip]
		var heart := (inner + rim + behind + tip) * 0.25
		for e in edge.size() - 1:
			k.dark.tri(inner, edge[e], edge[e + 1], INK, heart)
			k.dark.tri(behind, edge[e], edge[e + 1], INK, heart)
		k.dark.tri(behind, tip, inner, INK, heart)
		k.dark.tri(inner, rim, behind, INK, heart)
		var front := (inner + rim) * 0.5 + z * 0.01
		k.sliver(front + y * 0.03, front.lerp(tip, 0.77) + z * 0.012, 0.018 * m * EARS, face, BONE)
	# Eyes: two bone slits under the brow, shut when it is dead; a light down the
	# bridge of the muzzle.
	for s: float in [-1.0, 1.0]:
		if dead:
			k.gouge(hh, Vector2(1.85, s * 0.55), Vector2(1.55, s * 0.92), 0.008, BONE, 0.0, 0.01)
		else:
			k.gouge(hh, Vector2(1.92, s * 0.46), Vector2(1.50, s * 0.95), 0.022 * m, BONE, s * -0.10, 0.01)
	k.gouge(hh, Vector2(2.1, 0.30), Vector2(3.85, 0.18), 0.015 * m, BONE, 0.0, 0.008)
