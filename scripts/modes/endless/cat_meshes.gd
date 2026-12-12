extends RefCounted
## The town's cats, cut with the Exterminators' knife (bosses/knife.gd): a lean
## alley tom, black, its ribs and shoulder blades showing through the coat in bone,
## big ears (one torn), a ragged belly and a long tail that tells what it means.
## It slinks, sinks, works its haunches, and throws its whole length at the rat.
## +Z ahead, +X its left, metres; the street at Y 0. Nose to rump about 1.4.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const INK := Knife.INK
const RED := Knife.RED
const RIM := 0.055

## The drawings in the order the Prey place them.
const ORDER := ["sit0", "sit1", "walk0", "walk1", "walk2", "walk3", "stalk0", "stalk1", "stalk2", "stalk3",
	"run0", "run1", "run2", "run3", "sink", "wiggle0", "wiggle1", "coil", "leap", "reach", "pin", "arch", "dead"]

## back: rump, loin, withers. head and look. fore and hind: [ahead, lift] for the
## left foot and the right, or a gait (0..1 round the walk) with its stride.
## hock: 0 up on the toes, 1 flat on the ground. ears: 0 pricked, 1 laid flat.
## elbow: where the elbows go. tail: points from its root.
const POSES := {
	"sit0": {"tall": 0.03, "back": [Vector3(0, 0.22, -0.22), Vector3(0, 0.46, -0.10), Vector3(0, 0.70, 0.08)], "up": Vector3(0, 0.45, -1.0), "head": Vector3(0, 0.98, 0.24), "look": Vector3(0.12, 0.02, 1),
		"fore": [[0.22, 0.0], [0.20, 0.0]], "hind": [[0.02, 0.0], [-0.02, 0.0]], "hock": [1.0, 1.0], "ears": 0.1,
		"tail": [Vector3(0.10, -0.15, -0.06), Vector3(0.30, -0.19, 0.14), Vector3(0.26, -0.19, 0.38), Vector3(0.08, -0.17, 0.46)]},
	"sit1": {"tall": 0.03, "back": [Vector3(0, 0.22, -0.22), Vector3(0, 0.46, -0.10), Vector3(0, 0.70, 0.08)], "up": Vector3(0, 0.45, -1.0), "head": Vector3(0.02, 0.97, 0.24), "look": Vector3(-0.45, 0.0, 1),
		"fore": [[0.22, 0.0], [0.20, 0.0]], "hind": [[0.02, 0.0], [-0.02, 0.0]], "hock": [1.0, 1.0], "ears": 0.35,
		"tail": [Vector3(0.10, -0.15, -0.06), Vector3(0.30, -0.19, 0.14), Vector3(0.30, -0.12, 0.36), Vector3(0.20, 0.02, 0.44)]},
	"walk0": {"tall": 0.06, "back": [Vector3(0, 0.55, -0.46), Vector3(0, 0.57, -0.04), Vector3(0, 0.62, 0.36)], "head": Vector3(0, 0.70, 0.74), "look": Vector3(0, -0.22, 1), "gait": 0.0, "stride": 0.20, "ears": 0.15,
		"tail": [Vector3(0, -0.06, -0.26), Vector3(0.06, -0.02, -0.52), Vector3(0.10, 0.16, -0.70), Vector3(0.02, 0.30, -0.66)]},
	"walk1": {"tall": 0.06, "back": [Vector3(0, 0.58, -0.46), Vector3(0, 0.60, -0.04), Vector3(0, 0.64, 0.36)], "head": Vector3(0.02, 0.72, 0.74), "look": Vector3(0.05, -0.2, 1), "gait": 0.25, "stride": 0.20, "ears": 0.15,
		"tail": [Vector3(0.02, -0.05, -0.26), Vector3(0.10, 0.0, -0.52), Vector3(0.16, 0.18, -0.68), Vector3(0.10, 0.32, -0.62)]},
	"walk2": {"tall": 0.06, "back": [Vector3(0, 0.55, -0.46), Vector3(0, 0.57, -0.04), Vector3(0, 0.62, 0.36)], "head": Vector3(0, 0.70, 0.74), "look": Vector3(0, -0.22, 1), "gait": 0.5, "stride": 0.20, "ears": 0.15,
		"tail": [Vector3(0, -0.06, -0.26), Vector3(-0.04, -0.02, -0.52), Vector3(-0.06, 0.16, -0.70), Vector3(0.02, 0.30, -0.68)]},
	"walk3": {"tall": 0.06, "back": [Vector3(0, 0.58, -0.46), Vector3(0, 0.60, -0.04), Vector3(0, 0.64, 0.36)], "head": Vector3(-0.02, 0.72, 0.74), "look": Vector3(-0.05, -0.2, 1), "gait": 0.75, "stride": 0.20, "ears": 0.15,
		"tail": [Vector3(-0.02, -0.05, -0.26), Vector3(-0.06, 0.0, -0.52), Vector3(-0.04, 0.18, -0.70), Vector3(0.04, 0.32, -0.64)]},
	"stalk0": {"tall": 0.03, "back": [Vector3(0, 0.46, -0.44), Vector3(0, 0.42, -0.04), Vector3(0, 0.50, 0.32)], "head": Vector3(0, 0.54, 0.72), "look": Vector3(0, -0.08, 1), "gait": 0.0, "stride": 0.15, "step": 0.06,
		"hock": [0.35, 0.35], "elbow": Vector3(0, 1.0, -0.5), "blades": 0.11, "ears": 0.0, "low": 0.08,
		"tail": [Vector3(0, -0.10, -0.28), Vector3(0, -0.20, -0.56), Vector3(0.04, -0.22, -0.84), Vector3(0.10, -0.12, -0.98)]},
	"stalk1": {"tall": 0.03, "back": [Vector3(0, 0.46, -0.44), Vector3(0, 0.41, -0.04), Vector3(0, 0.49, 0.32)], "head": Vector3(0, 0.53, 0.73), "look": Vector3(0, -0.08, 1), "gait": 0.25, "stride": 0.15, "step": 0.06,
		"hock": [0.35, 0.35], "elbow": Vector3(0, 1.0, -0.5), "blades": 0.12, "ears": 0.0, "low": 0.08,
		"tail": [Vector3(0, -0.10, -0.28), Vector3(0, -0.20, -0.56), Vector3(0.06, -0.22, -0.84), Vector3(0.16, -0.16, -0.94)]},
	"stalk2": {"tall": 0.03, "back": [Vector3(0, 0.46, -0.44), Vector3(0, 0.42, -0.04), Vector3(0, 0.50, 0.32)], "head": Vector3(0, 0.54, 0.72), "look": Vector3(0, -0.08, 1), "gait": 0.5, "stride": 0.15, "step": 0.06,
		"hock": [0.35, 0.35], "elbow": Vector3(0, 1.0, -0.5), "blades": 0.11, "ears": 0.0, "low": 0.08,
		"tail": [Vector3(0, -0.10, -0.28), Vector3(0, -0.20, -0.56), Vector3(0.02, -0.22, -0.84), Vector3(0.0, -0.10, -1.0)]},
	"stalk3": {"tall": 0.03, "back": [Vector3(0, 0.46, -0.44), Vector3(0, 0.41, -0.04), Vector3(0, 0.49, 0.32)], "head": Vector3(0, 0.53, 0.73), "look": Vector3(0, -0.08, 1), "gait": 0.75, "stride": 0.15, "step": 0.06,
		"hock": [0.35, 0.35], "elbow": Vector3(0, 1.0, -0.5), "blades": 0.12, "ears": 0.0, "low": 0.08,
		"tail": [Vector3(0, -0.10, -0.28), Vector3(0, -0.20, -0.56), Vector3(-0.02, -0.22, -0.84), Vector3(-0.10, -0.15, -0.96)]},
	# A gallop: gathered, pushing off, stretched in the air, landing.
	"run0": {"tall": 0.06, "back": [Vector3(0, 0.54, -0.32), Vector3(0, 0.72, 0.0), Vector3(0, 0.56, 0.30)], "head": Vector3(0, 0.56, 0.70), "look": Vector3(0, -0.35, 1), "ears": 0.4,
		"fore": [[0.06, 0.06], [0.14, 0.0]], "hind": [[0.14, 0.0], [0.04, 0.04]], "hock": [0.2, 0.2], "elbow": Vector3(0, 0.3, -1.0),
		"tail": [Vector3(0, -0.04, -0.28), Vector3(0.04, -0.08, -0.56), Vector3(0.08, 0.02, -0.82), Vector3(0.06, 0.14, -0.96)]},
	"run1": {"tall": 0.06, "back": [Vector3(0, 0.50, -0.52), Vector3(0, 0.62, -0.06), Vector3(0, 0.68, 0.38)], "head": Vector3(0, 0.76, 0.80), "look": Vector3(0, -0.1, 1), "ears": 0.45,
		"fore": [[0.70, 0.18], [0.56, 0.10]], "hind": [[-0.66, 0.0], [-0.52, 0.03]], "hock": [0.0, 0.0],
		"tail": [Vector3(0, 0.0, -0.30), Vector3(0.02, 0.0, -0.60), Vector3(0.04, 0.06, -0.88), Vector3(0.0, 0.14, -1.04)]},
	"run2": {"tall": 0.06, "back": [Vector3(0, 0.70, -0.62), Vector3(0, 0.70, -0.08), Vector3(0, 0.72, 0.44)], "head": Vector3(0, 0.78, 0.92), "look": Vector3(0, -0.08, 1), "ears": 0.5,
		"fore": [[0.86, 0.22], [0.76, 0.16]], "hind": [[-0.92, 0.24], [-0.82, 0.30]], "hock": [0.0, 0.0],
		"tail": [Vector3(0, 0.02, -0.30), Vector3(0, 0.04, -0.62), Vector3(-0.02, 0.10, -0.92), Vector3(-0.08, 0.20, -1.06)]},
	"run3": {"tall": 0.06, "back": [Vector3(0, 0.62, -0.50), Vector3(0, 0.58, -0.06), Vector3(0, 0.52, 0.34)], "head": Vector3(0, 0.58, 0.74), "look": Vector3(0, -0.25, 1), "ears": 0.45,
		"fore": [[0.50, 0.0], [0.38, 0.06]], "hind": [[-0.30, 0.20], [-0.40, 0.14]], "hock": [0.1, 0.1], "elbow": Vector3(0, 0.2, -1.0),
		"tail": [Vector3(0, -0.02, -0.28), Vector3(0.02, -0.06, -0.58), Vector3(0.06, 0.0, -0.86), Vector3(0.12, 0.12, -0.98)]},
	# The tell: it sinks, works its haunches from side to side, and coils.
	"sink": {"back": [Vector3(0, 0.34, -0.34), Vector3(0, 0.28, 0.0), Vector3(0, 0.32, 0.34)], "head": Vector3(0, 0.32, 0.76), "look": Vector3(0, -0.02, 1), "ears": 0.55,
		"fore": [[0.54, 0.0], [0.48, 0.0]], "hind": [[-0.04, 0.0], [-0.08, 0.0]], "hock": [1.0, 1.0], "elbow": Vector3(0, 1.0, -0.4), "blades": 0.14, "low": 0.12,
		"tail": [Vector3(0, -0.22, -0.24), Vector3(0, -0.30, -0.54), Vector3(0.04, -0.30, -0.84), Vector3(0.10, -0.29, -1.04)]},
	"wiggle0": {"back": [Vector3(0.14, 0.54, -0.33), Vector3(0.04, 0.32, 0.0), Vector3(0, 0.32, 0.34)], "head": Vector3(0, 0.31, 0.77), "look": Vector3(0, -0.02, 1), "ears": 0.55,
		"fore": [[0.54, 0.0], [0.48, 0.0]], "hind": [[-0.02, 0.05], [-0.08, 0.0]], "hock": [0.7, 0.9], "elbow": Vector3(0, 1.0, -0.4), "blades": 0.15, "low": 0.12,
		"tail": [Vector3(0.02, -0.24, -0.24), Vector3(0.08, -0.32, -0.52), Vector3(0.30, -0.34, -0.72), Vector3(0.60, -0.30, -0.70)]},
	"wiggle1": {"back": [Vector3(-0.14, 0.55, -0.33), Vector3(-0.04, 0.32, 0.0), Vector3(0, 0.32, 0.34)], "head": Vector3(0, 0.31, 0.77), "look": Vector3(0, -0.02, 1), "ears": 0.55,
		"fore": [[0.54, 0.0], [0.48, 0.0]], "hind": [[-0.04, 0.0], [-0.06, 0.05]], "hock": [0.9, 0.7], "elbow": Vector3(0, 1.0, -0.4), "blades": 0.15, "low": 0.12,
		"tail": [Vector3(-0.02, -0.24, -0.24), Vector3(-0.08, -0.32, -0.52), Vector3(-0.30, -0.34, -0.72), Vector3(-0.60, -0.28, -0.68)]},
	"coil": {"back": [Vector3(0, 0.62, -0.28), Vector3(0, 0.40, 0.0), Vector3(0, 0.30, 0.36)], "head": Vector3(0, 0.30, 0.80), "look": Vector3(0, 0.05, 1), "ears": 0.7,
		"fore": [[0.52, 0.0], [0.50, 0.0]], "hind": [[0.04, 0.0], [0.0, 0.0]], "hock": [0.8, 0.8], "elbow": Vector3(0, 1.0, -0.3), "blades": 0.16, "low": 0.12,
		"tail": [Vector3(0, -0.12, -0.26), Vector3(0, -0.16, -0.56), Vector3(0.06, -0.06, -0.80), Vector3(0.0, 0.08, -0.88)]},
	# The spring: off the hind feet with the forepaws up, then the whole length of it.
	"leap": {"back": [Vector3(0, 0.40, -0.62), Vector3(0, 0.58, -0.18), Vector3(0, 0.80, 0.24)], "head": Vector3(0, 0.94, 0.58), "look": Vector3(0, 0.38, 1), "ears": 0.75, "jaw": 0.55, "claws": true,
		"fore": [[0.84, 0.80], [0.72, 0.70]], "hind": [[-1.02, 0.0], [-0.94, 0.03]], "hock": [0.0, 0.0], "elbow": Vector3(0, -0.4, -1.0), "spread": 0.05,
		"tail": [Vector3(0, -0.06, -0.30), Vector3(0, -0.12, -0.62), Vector3(0.04, -0.10, -0.92), Vector3(0.0, -0.02, -1.10)]},
	"reach": {"back": [Vector3(0, 0.62, -0.70), Vector3(0, 0.67, -0.18), Vector3(0, 0.72, 0.32)], "head": Vector3(0, 0.78, 0.78), "look": Vector3(0, 0.12, 1), "ears": 0.9, "jaw": 1.0, "claws": true,
		"fore": [[0.98, 0.46], [0.90, 0.38]], "hind": [[-1.16, 0.40], [-1.06, 0.48]], "hock": [0.0, 0.0], "elbow": Vector3(0, -0.2, -1.0), "spread": 0.12,
		"tail": [Vector3(0, 0.02, -0.34), Vector3(0.04, 0.05, -0.70), Vector3(0.02, 0.12, -1.02), Vector3(-0.06, 0.22, -1.16)]},
	"pin": {"back": [Vector3(0, 0.62, -0.42), Vector3(0, 0.48, -0.02), Vector3(0, 0.36, 0.34)], "head": Vector3(0, 0.28, 0.70), "look": Vector3(0, -0.55, 1), "ears": 0.8, "jaw": 0.6, "claws": true,
		"fore": [[0.80, 0.0], [0.72, 0.0]], "hind": [[-0.30, 0.0], [-0.38, 0.0]], "hock": [0.4, 0.4], "elbow": Vector3(0, 1.0, -0.2), "spread": 0.16, "blades": 0.1,
		"tail": [Vector3(0, 0.22, -0.18), Vector3(0.10, 0.46, -0.32), Vector3(0.26, 0.58, -0.28), Vector3(0.36, 0.52, -0.14)]},
	# Struck: up on stiff legs, back humped, every hair on end, spitting.
	"arch": {"back": [Vector3(0, 0.66, -0.34), Vector3(0, 0.98, -0.02), Vector3(0, 0.72, 0.30)], "head": Vector3(0.06, 0.62, 0.62), "look": Vector3(0.62, 0.05, 0.8), "ears": 1.0, "jaw": 1.0, "hackles": true,
		"fore": [[0.26, 0.0], [0.20, 0.0]], "hind": [[-0.26, 0.0], [-0.20, 0.0]], "hock": [0.0, 0.0], "elbow": Vector3(0, -0.2, -1.0),
		"tail": [Vector3(0, 0.30, -0.06), Vector3(0.02, 0.62, -0.04), Vector3(0.06, 0.86, 0.06), Vector3(0.14, 0.94, 0.18)], "brush": true},
	# Lying as it fell: drawn standing on nothing, its legs stiff; the Prey roll it.
	"dead": {"back": [Vector3(0, 0.0, -0.48), Vector3(0, 0.02, -0.04), Vector3(0, 0.0, 0.36)], "head": Vector3(0, 0.08, 0.76), "look": Vector3(0, 0.45, 1), "ears": 0.5, "jaw": 0.35, "dead": true,
		"fore": [[0.62, 0.0], [0.46, 0.05]], "hind": [[-0.66, 0.0], [-0.52, 0.04]], "hock": [0.0, 0.0], "ground": -0.56, "elbow": Vector3(0, 0, -1.0),
		"tail": [Vector3(0, 0.0, -0.30), Vector3(0.06, 0.01, -0.62), Vector3(0.02, 0.0, -0.92), Vector3(-0.06, 0.0, -1.08)]},
}


## Shorter than drawn in POSES, and up on its legs when it goes.
const LONG := 0.86


static func _spine(p: Dictionary) -> Array:
	var tall: float = p.get("tall", 0.0)
	var out := []
	for v: Vector3 in p.back:
		out.append(Vector3(v.x, v.y + tall, v.z * LONG))
	return out


## The hide is deeper at the chest and tucked up under the loin.
static func _wave(u: float, a: float) -> float:
	var under := maxf(0.0, -cos(a))
	return 1.0 + under * (0.26 * clampf(1.0 - absf(u - 3.2) * 1.3, 0.0, 1.0) - 0.24 * clampf(1.0 - absf(u - 2.0) * 0.9, 0.0, 1.0))


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var back := _spine(p)
	var rump: Vector3 = back[0]
	var withers: Vector3 = back[2]
	var tail_root: Vector3 = rump + (rump - back[1]).normalized() * 0.13 + Vector3(0, -0.02, 0)
	var chest: Vector3 = withers + (withers - back[1]).normalized() * 0.15 + Vector3(0, -0.03, 0)
	var dead: bool = p.get("dead", false)
	var h := Knife.Hide.new([tail_root, rump, back[1], withers, chest], [Vector2(0.065, 0.065), Vector2(0.15, 0.155), Vector2(0.105, 0.12), Vector2(0.13, 0.18), Vector2(0.085, 0.10)], 0.0, 3, _wave, p.get("up", Vector3.UP))
	k.skin(k.dark, h, 12, INK)
	_coat(k, h, p)
	_legs(k, h, p)
	_tail(k, tail_root, p)
	_head(k, withers, p, dead, back)
	return k


## What the coat shows: the ridge of the spine, the blades, the ribs, the haunch,
## and a ragged belly.
static func _coat(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	k.gouge(h, Vector2(3.3, 0.10), Vector2(2.1, 0.04), 0.020, BONE, 0.04, 0.012)
	k.gouge(h, Vector2(1.9, 0.02), Vector2(0.9, 0.20), 0.017, BONE, -0.04, 0.012)
	for s: float in [-1.0, 1.0]:
		# The shoulder blade: a long crescent that turns down the flank.
		k.gouge(h, Vector2(3.45, s * 0.36), Vector2(2.85, s * 1.45), 0.021, BONE, s * 0.16, 0.012)
		# Ragged tabby bands curl down from the backbone, broadest at the hip.
		for band: Array in [[1.23, 0.29, 1.32, 0.036], [1.71, 0.16, 0.94, 0.023], [2.26, 0.32, 0.75, 0.031]]:
			var u: float = band[0] + (0.11 if s < 0 else 0.0)
			k.gouge(h, Vector2(u, s * float(band[1])), Vector2(u - 0.31, s * float(band[2])), band[3], BONE, s * 0.16, 0.016)
		# Ribs, uneven and not all of them.
		var ribs: Array = [[2.74, 0.95, 2.50, 2.10, 0.016], [2.48, 1.00, 2.28, 1.95, 0.014], [2.22, 1.10, 2.08, 1.75, 0.012]]
		for r in ribs.size():
			if s > 0.0 and r == 1:
				continue
			var rib: Array = ribs[r]
			k.gouge(h, Vector2(rib[0], s * rib[1]), Vector2(rib[2], s * rib[3]), rib[4], BONE, s * 0.05, 0.012)
		# The haunch: the long muscle from the hip down the thigh.
		k.gouge(h, Vector2(1.75, s * 0.45), Vector2(0.75, s * 1.62), 0.021, BONE, s * -0.22, 0.012)
	# Hair hangs under the belly, and stands up along the back when it is struck.
	var low: float = p.get("low", 0.0)
	for row: Array in [[2.2, 0.10], [2.55, 0.14], [2.9, 0.09], [3.25, 0.12]]:
		var long: float = row[1] * (1.0 - low * 3.0)
		k.rags(k.dark, h, row[0], [[PI + 0.42, 0.06, long], [PI - 0.30, 0.05, long * 0.8]], INK, 0.35)
	if p.get("hackles", false):
		for row: Array in [[1.2, 0.12], [1.6, 0.17], [2.0, 0.20], [2.4, 0.16], [2.8, 0.14], [3.2, 0.10]]:
			k.rags(k.dark, h, row[0], [[0.30, 0.06, row[1]], [-0.25, 0.05, row[1] * 0.85]], INK, 0.9, h.out(row[0], 0.0))
	var blades: float = p.get("blades", 0.0)
	if blades > 0.0:
		for s: float in [-1.0, 1.0]:
			k.dark.tube([h.at(2.75, s * 0.55, -0.05), h.at(3.05, s * 0.45, 0.0), h.at(3.15, s * 0.40, blades)], [0.065, 0.06, 0.02], INK, 5)


static func _legs(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var back := _spine(p)
	var ground: float = p.get("ground", 0.0)
	var fore: Array = p.get("fore", [])
	var hind: Array = p.get("hind", [])
	if p.has("gait"):
		fore = []
		hind = []
		var high: float = p.get("step", 0.09)
		for i in 2:
			for end in 2:
				var phase: float = (float(p.gait) - (0.0 if (i == 0) == (end == 0) else 0.5) - 0.08 * end) * TAU
				var at: float = (back[2].z + 0.04 if end == 0 else back[0].z + 0.10) + float(p.stride) * cos(phase)
				var leg := [at, maxf(0.0, -sin(phase)) * high]
				if end == 0:
					fore.append(leg)
				else:
					hind.append(leg)
	var hock: Array = p.get("hock", [0.0, 0.0])
	var spread: float = p.get("spread", 0.0)
	var elbow: Vector3 = p.get("elbow", Vector3(0, 0.15, -1.0))
	var claws: bool = p.get("claws", false)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		# Forelegs: thin and straight, the elbow behind.
		var shoulder := h.at(3.0, s * 1.2, -0.05)
		var paw := Vector3(s * (0.085 + spread), ground + 0.035 + float(fore[i][1]), float(fore[i][0]) * (1.0 if p.has("gait") else LONG))
		k.limb(k.dark, shoulder, paw, Vector2(0.28, 0.30), elbow, [0.095, 0.075, 0.058, 0.048, 0.044], INK, 6)
		_paw(k, paw, Vector3(s * 0.10, 0, 1).normalized(), claws)
		# Hind legs: a heavy thigh, the knee ahead, the hock high off the ground.
		var hip := h.at(1.05, s * 1.2, -0.04)
		var foot := Vector3(s * (0.095 + spread * 0.5), ground + 0.035 + float(hind[i][1]), float(hind[i][0]) * (1.0 if p.has("gait") else LONG))
		var flat: float = hock[i]
		var heel := foot + Vector3(0, lerpf(0.17, 0.035, flat), lerpf(-0.06, -0.17, flat))
		k.limb(k.dark, hip, heel, Vector2(0.26, 0.25), Vector3(0, 0, 1), [0.13, 0.11, 0.072, 0.05, 0.045], INK, 6)
		k.dark.tube([heel, heel.lerp(foot, 0.5), foot], [0.045, 0.04, 0.036], INK, 5)
		_paw(k, foot, Vector3(s * 0.05, 0, 1).normalized(), false)


static func _paw(k: Knife, at: Vector3, ahead: Vector3, claws: bool) -> void:
	k.dark.tube([at - ahead * 0.03, at + ahead * 0.03, at + ahead * 0.07], [0.053, 0.067, 0.035], INK, 5)
	if claws:
		var side := ahead.cross(Vector3.UP).normalized()
		var lengths := [0.144, 0.21, 0.186, 0.119]
		for c in 4:
			var spread := (c - 1.5) * 0.042
			var from := at + ahead * 0.06 + side * spread
			var to := from + (ahead + side * spread * 4.0).normalized() * float(lengths[c]) + Vector3.DOWN * 0.03
			k.sliver(from, to, 0.021, Vector3.UP, BONE, Vector3(0, 0.025, 0))


static func _tail(k: Knife, root: Vector3, p: Dictionary) -> void:
	var points := [root]
	for at: Vector3 in p.tail:
		points.append(root + at)
	var brush: bool = p.get("brush", false)
	k.whip(k.dark, points, 0.10 if brush else 0.061, 0.05 if brush else 0.042, INK, 6)
	# A broken pale tip carries the wag of the tail through the dark.
	if not brush:
		var tip: Vector3 = points[-1]
		var bend: Vector3 = points[-2]
		k.marks.tube([bend.lerp(tip, 0.45), bend.lerp(tip, 0.84), tip], [0.054, 0.051, 0.042], BONE, 6)
	if brush:
		# Bottle-brushed: hair standing off it all round.
		var path := Knife.curve(points, 2)
		for c in path.size() - 2:
			var at: Vector3 = path[c + 1]
			var along: Vector3 = (path[c + 2] - path[c]).normalized()
			var out := along.cross(Vector3.BACK if c % 2 else Vector3.RIGHT).normalized() * (1.0 if c % 3 else -1.0)
			var long: float = [0.12, 0.16, 0.10, 0.15, 0.13, 0.09, 0.11][c % 7]
			k.dark.tri(at - along * 0.05, at + along * 0.05, at + out * long - along * 0.04, INK, at - out)


## The head is drawn larger than life, so that it reads from the roofs.
const HEAD := 1.37
## And the ears larger still: from over the roofs they are what says cat.
const EARS := 1.22


static func _head(k: Knife, withers: Vector3, p: Dictionary, dead: bool, back: Array) -> void:
	var at: Vector3 = p.head
	at = Vector3(at.x, at.y + float(p.get("tall", 0.0)), at.z * LONG + 0.04)
	var look: Vector3 = p.look.normalized()
	var left := Vector3.UP.cross(look).normalized()
	var top := look.cross(left)
	var m := HEAD
	k.dark.tube([withers + Vector3(0, 0.02, 0.06), withers.lerp(at, 0.5) + top * 0.03, at - look * 0.09 * m], [0.12, 0.095, 0.092], INK, 7)
	var hh := Knife.Hide.new([at - look * 0.12 * m, at - look * 0.02 * m, at + look * 0.08 * m, at + look * 0.145 * m], [Vector2(0.09, 0.085) * m, Vector2(0.135, 0.11) * m, Vector2(0.105, 0.088) * m, Vector2(0.058, 0.05) * m], 0.0, 2, Callable(), top)
	k.skin(k.dark, hh, 10, INK)
	# A ruff at the cheeks.
	for s: float in [-1.0, 1.0]:
		for r: Array in [[0.0, 0.11, 0.05], [-0.06, 0.08, -0.02]]:
			var root := at - look * (0.03 - float(r[0])) * m + left * s * 0.11 * m
			k.dark.tri(root - look * 0.04 * m, root + look * 0.04 * m - top * 0.02 * m, root + (left * s * float(r[1]) - look * 0.07 + top * float(r[2])) * m, INK, at)
	var jaw: float = p.get("jaw", 0.0)
	if jaw > 0.1:
		var low := (look - top * (0.35 + 1.1 * jaw)).normalized()
		var hinge := at + (look * 0.02 - top * 0.05) * m
		var chin := hinge + low * 0.15 * m
		k.dark.tube([hinge - look * 0.03 * m, hinge + low * 0.07 * m, chin], [0.065 * m, 0.055 * m, 0.03 * m], INK, 6)
		var lip := at + (look * 0.13 - top * 0.035) * m
		for s: float in [-1.0, 1.0]:
			k.marks.tri(hinge + (left * s * 0.055 + look * 0.03) * m, lip + left * s * 0.02 * m, chin + left * s * 0.012 * m, RED, hinge - top * 0.3)
			k.pale.tube([lip + left * s * 0.03 * m, lip + (left * s * 0.03 - top * 0.075 + look * 0.01) * m], [0.018, 0.004], BONE, 4)
			k.pale.tube([chin + (left * s * 0.02 - low * 0.01) * m, chin + (left * s * 0.02 + top * 0.05) * m], [0.014, 0.003], BONE, 4)
		k.marks.tri(hinge + (left * 0.05 + look * 0.03) * m, hinge + (look * 0.03 - left * 0.05) * m, chin, RED, hinge - top)
	# Ears: tall and wide at the root, a pyramid open to the front; the left one torn.
	var laid: float = p.get("ears", 0.0)
	for s: float in [-1.0, 1.0]:
		var root := at + (top * 0.07 + left * s * 0.065 - look * 0.04) * m
		var up := (top * 0.92 + left * s * 0.30 + look * 0.12).normalized().lerp((top * 0.22 + left * s * 0.72 - look * 0.62).normalized(), laid).normalized()
		var face := (look - up * look.dot(up)).normalized()
		var outer := (left * s - up * (left * s).dot(up) - face * (left * s).dot(face)).normalized()
		var x := outer * m * EARS
		var y := up * m * EARS
		var z := face * m * EARS
		var inner := root - x * 0.06 + z * 0.012
		var rim := root + x * 0.09 + z * 0.012
		var behind := root + x * 0.012 - z * 0.075
		var tip := root + x * 0.032 + y * 0.215 - z * 0.012
		var edge := [rim, tip]
		if s > 0.0:
			edge = [rim, rim.lerp(tip, 0.36), rim.lerp(tip, 0.44) - x * 0.036, rim.lerp(tip, 0.55), tip]
		var heart := (inner + rim + behind + tip) * 0.25
		for e in edge.size() - 1:
			k.dark.tri(inner, edge[e], edge[e + 1], INK, heart)
			k.dark.tri(behind, edge[e], edge[e + 1], INK, heart)
		k.dark.tri(behind, tip, inner, INK, heart)
		k.dark.tri(inner, rim, behind, INK, heart)
		var front := (inner + rim) * 0.5 + z * 0.012
		k.sliver(front + y * 0.025 + x * 0.004, front + y * 0.165 + x * 0.008, 0.020 * m * EARS, face, BONE)
	# Eyes: two pale slits, slanted up and out. Shut when it is dead.
	for s: float in [-1.0, 1.0]:
		if dead:
			k.gouge(hh, Vector2(1.7, s * 0.55), Vector2(1.45, s * 0.95), 0.008, BONE, 0.0, 0.01)
		else:
			k.gouge(hh, Vector2(1.76, s * 0.44), Vector2(1.40, s * 0.98), 0.024 * m, BONE, s * -0.10, 0.01)
		# Pale angled cheek bars, reaching from the eyes to the neck.
		k.gouge(hh, Vector2(1.90, s * 1.08), Vector2(0.82, s * 1.41), 0.021 * m, BONE, -s * 0.12, 0.014)
		# Two whiskers.
		for w in 2:
			var from := hh.at(2.55, s * (1.15 + 0.2 * w), 0.0)
			k.sliver(from, from + (left * s * (0.30 - 0.05 * w) + look * (0.05 - 0.08 * w) - top * 0.03 * w) * m, 0.010, top, BONE)
