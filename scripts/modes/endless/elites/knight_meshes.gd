extends RefCounted
## The Knight: a horned bucket behind a door. He swings once over the top of it,
## then plants it and it opens, two leaves, into a wall.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.11
const SHOWN := ["hold0", "strike", "wall0", "walk0"]
const BUILD := {"hip": 1.52, "lens": [0.58, 0.66, 0.54, 0.26], "skirt": 0.95, "clear": 0.4, "sides": 16, "folds": 0.9,
	"sizes": [Vector2(0.84, 0.76), Vector2(0.60, 0.56), Vector2(0.72, 0.60), Vector2(1.02, 0.78), Vector2(0.86, 0.66), Vector2(0.36, 0.34)],
	"leg": [0.34, 0.36, 0.28, 0.22, 1.42], "arm": [0.98, 0.98], "widths": [0.46, 0.34, 0.30, 0.33, 0.21], "shoulder": [3.9, 0.22], "hand": 0.78, "armcut": 0.07}

## door: where the shield's middle is; face: where it looks; leaves: how far its
## two wings are open (0 shut, 1 a wall).
const POSES := {
	"idle0": {"bend": [2, 4, 8, 10], "step": 0.2, "right": Vector3(-1.35, 1.75, 0.65), "axis": Vector3(-0.25, 0.95, -0.15), "edge": Vector3(-1, 0, 0), "left": Vector3(0.85, 1.55, 0.95), "door": Vector3(0.95, 1.5, 1.2), "face": Vector3(0.12, 0.10, 1), "leaves": 0.0},
	"idle1": {"bend": [4, 6, 10, 14], "step": 0.2, "bob": -0.05, "right": Vector3(-1.35, 1.70, 0.65), "axis": Vector3(-0.20, 0.96, -0.15), "edge": Vector3(-1, 0, 0), "left": Vector3(0.85, 1.5, 0.95), "door": Vector3(0.95, 1.46, 1.2), "face": Vector3(0.12, 0.10, 1), "leaves": 0.0},
	# He marches: the door goes first.
	"walk0": {"bend": [8, 10, 12, 8], "sway": [-5, -3, 0, 0], "step": 0.6, "right": Vector3(-1.4, 1.7, 0.35), "axis": Vector3(-0.45, 0.85, -0.3), "edge": Vector3(-1, 0, 0), "left": Vector3(0.8, 1.6, 1.15), "door": Vector3(0.85, 1.55, 1.4), "face": Vector3(0.06, 0.15, 1), "leaves": 0.0},
	"walk1": {"bend": [4, 6, 8, 8], "step": 0.1, "bob": 0.13, "right": Vector3(-1.4, 1.85, 0.5), "axis": Vector3(-0.35, 0.9, -0.2), "edge": Vector3(-1, 0, 0), "left": Vector3(0.8, 1.75, 1.0), "door": Vector3(0.9, 1.72, 1.25), "face": Vector3(0.10, 0.12, 1), "leaves": 0.0},
	"walk2": {"bend": [8, 10, 12, 8], "sway": [5, 3, 0, 0], "step": -0.6, "right": Vector3(-1.35, 1.7, 0.85), "axis": Vector3(-0.25, 0.95, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.9, 1.6, 0.8), "door": Vector3(1.0, 1.52, 1.05), "face": Vector3(0.16, 0.10, 1), "leaves": 0.0},
	"walk3": {"bend": [4, 6, 8, 8], "step": -0.1, "bob": 0.13, "right": Vector3(-1.4, 1.85, 0.6), "axis": Vector3(-0.35, 0.9, -0.2), "edge": Vector3(-1, 0, 0), "left": Vector3(0.8, 1.75, 1.0), "door": Vector3(0.9, 1.72, 1.25), "face": Vector3(0.10, 0.12, 1), "leaves": 0.0},
	# Brace: the shield drops in front of him, the sword goes back over his horns.
	"gather": {"bend": [16, 24, 30, 10], "twist": 20, "sink": 0.28, "step": 0.4, "right": Vector3(-1.2, 1.6, 0.9), "axis": Vector3(-0.7, 0.3, 0.6), "edge": Vector3(-0.6, 0.6, 0.4), "left": Vector3(0.45, 1.5, 1.35), "door": Vector3(0.4, 1.35, 1.6), "face": Vector3(0, 0.12, 1), "leaves": 0.0},
	"hold0": {"bend": [-6, -6, 0, 10], "twist": -34, "sink": 0.14, "step": 0.75, "fore": -0.1, "right": Vector3(-1.55, 3.35, -0.45), "axis": Vector3(-0.85, 0.42, -0.45), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(0.75, 1.6, 1.4), "door": Vector3(0.75, 1.45, 1.65), "face": Vector3(0.05, 0.20, 1), "leaves": 0.15},
	"hold1": {"bend": [-10, -10, -4, 8], "twist": -40, "sink": 0.18, "step": 0.75, "fore": -0.15, "right": Vector3(-1.55, 3.5, -0.6), "axis": Vector3(-0.88, 0.50, -0.35), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(0.75, 1.6, 1.4), "door": Vector3(0.75, 1.45, 1.65), "face": Vector3(0.05, 0.20, 1), "leaves": 0.22},
	# Once, flat, from one end of the arc to the other.
	"strike": {"bend": [26, 34, 40, 6], "twist": 46, "sink": 0.36, "step": 1.0, "fore": 0.3, "right": Vector3(0.85, 1.95, 2.35), "axis": Vector3(0.90, -0.12, 0.45), "edge": Vector3(0.6, -0.5, -0.5), "left": Vector3(1.35, 1.6, 0.3), "door": Vector3(1.75, 1.45, 0.3), "face": Vector3(0.9, 0.15, 0.5), "leaves": 0.0},
	"past": {"bend": [18, 26, 34, 8], "twist": 62, "sink": 0.28, "step": 0.9, "fore": 0.15, "right": Vector3(1.6, 1.85, 1.3), "axis": Vector3(0.92, 0.05, -0.4), "edge": Vector3(0.3, -0.4, -0.9), "left": Vector3(1.2, 1.6, 0.1), "door": Vector3(1.6, 1.45, 0.0), "face": Vector3(0.9, 0.15, 0.4), "leaves": 0.0},
	# The wall.
	"plant": {"bend": [24, 34, 40, 4], "sink": 0.48, "step": 0.6, "wide": 0.15, "right": Vector3(-0.75, 1.75, 1.35), "axis": Vector3(-0.25, 0.95, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.55, 1.6, 1.4), "door": Vector3(0, 1.42, 1.85), "face": Vector3(0, 0.22, 1), "leaves": 0.55, "thud": 1.0},
	"wall0": {"bend": [28, 38, 44, 2], "sink": 0.52, "step": 0.7, "wide": 0.15, "right": Vector3(-0.75, 1.75, 1.35), "axis": Vector3(-0.22, 0.96, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.55, 1.6, 1.4), "door": Vector3(0, 1.45, 1.85), "face": Vector3(0, 0.24, 1), "leaves": 1.0},
	"wall1": {"bend": [36, 46, 50, 0], "sink": 0.56, "step": 0.8, "fore": 0.15, "wide": 0.15, "right": Vector3(-0.75, 1.75, 1.5), "axis": Vector3(-0.22, 0.96, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.55, 1.6, 1.55), "door": Vector3(0, 1.5, 2.15), "face": Vector3(0, 0.34, 1), "leaves": 0.92},
	"lift": {"bend": [10, 14, 18, 12], "sink": 0.14, "step": 0.4, "right": Vector3(-1.2, 1.7, 0.8), "axis": Vector3(-0.35, 0.9, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.7, 1.75, 1.2), "door": Vector3(0.6, 1.7, 1.5), "face": Vector3(0.05, 0.1, 1), "leaves": 0.4},
	"flinch": {"bend": [-14, -18, -8, 6], "twist": 20, "step": -0.5, "fore": -0.2, "right": Vector3(-1.6, 2.2, 0.3), "axis": Vector3(-0.8, 0.55, -0.2), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(1.5, 2.1, 0.6), "door": Vector3(1.8, 1.95, 0.8), "face": Vector3(0.6, 0.3, 0.8), "leaves": 0.0},
	"fall0": {"bend": [-22, -28, -16, 0], "twist": 14, "step": -0.4, "fore": -0.2, "right": Vector3(-1.7, 3.0, -0.2), "left": Vector3(1.7, 3.1, -0.2), "open": 0.1, "door": Vector3(1.7, 1.55, 1.1), "face": Vector3(0.4, 0.3, 1), "leaves": 0.2, "dropped": Vector3(-2.0, 1.8, 0.5), "way": Vector3(-0.6, 0.75, 0.1)},
	"fall1": {"bend": [20, 34, 50, 40], "kneel": true, "right": Vector3(-1.3, 0.8, 1.0), "left": Vector3(1.3, 0.9, 1.0), "open": 0.4, "door": Vector3(1.9, 0.95, 1.4), "face": Vector3(0.3, 0.75, 0.8), "leaves": 0.5, "dropped": Vector3(-1.9, 0.5, 0.9), "way": Vector3(-0.9, 0.4, 0.1)},
	"fall2": {"bend": [76, 94, 98, 92], "kneel": true, "sink": 0.3, "right": Vector3(-1.4, 0.2, 1.9), "left": Vector3(1.3, 0.2, 1.9), "open": 0.1, "door": Vector3(2.1, 0.3, 1.5), "face": Vector3(0.05, 1, 0.2), "leaves": 0.8, "dropped": Vector3(-1.9, 0.15, 1.0), "way": Vector3(-1, 0.0, 0.2)},
	"fall3": {"bend": [86, 98, 100, 96], "kneel": true, "sink": 0.44, "right": Vector3(-1.45, 0.15, 2.0), "left": Vector3(1.35, 0.15, 2.0), "open": 0.0, "door": Vector3(2.1, 0.16, 1.55), "face": Vector3(0.0, 1, 0.1), "leaves": 1.0, "dropped": Vector3(-1.9, 0.12, 1.0), "way": Vector3(-1, 0.0, 0.2)},
}


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	Parts.legs(k, p, BUILD, body)
	# The breastplate's ridge and the ribs of it; the skirts of mail in strips.
	for c: Array in [[3.6, 0.10, 2.0, 0.04, 0.085, 0.0], [3.4, 0.75, 2.4, 1.0, 0.10, 0.10], [3.4, -0.75, 2.5, -1.0, 0.085, -0.08], [3.6, 2.3, 2.3, 2.0, 0.10, 0.06], [3.6, 4.0, 2.2, 4.25, 0.11, -0.06], [0.1, 1.1, 0.9, 1.0, 0.10, 0.0], [0.1, 5.2, 1.1, 5.35, 0.09, 0.0], [0.1, 2.4, 0.9, 2.3, 0.10, 0.0], [0.1, 4.0, 0.8, 4.0, 0.09, 0.0]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.05)
	var belt := []
	for i in 9:
		belt.append(h.at(1.45, -1.9 + 3.8 * i / 8.0, 0.07))
	k.pale.tube(belt, Knife.taper(0.08, 0.08, 9), LINEN, 5)
	# Shoulders like two pots.
	for s: float in [-1.0, 1.0]:
		var at := h.at(3.9, s * PI * 0.5, -0.02)
		var f := h.turn(3.9)
		k.dark.tube([at - f.x * s * 0.35 + f.y * 0.20, at + f.y * 0.16, at + f.x * s * 0.30 - f.y * 0.06, at + f.x * s * 0.40 - f.y * 0.34], [0.34, 0.50, 0.46, 0.30], INK, 9)
		k.sliver(at - f.x * s * 0.2 + f.y * 0.60 + f.z * 0.14, at + f.x * s * 0.52 + f.y * 0.18 + f.z * 0.30, 0.09, (f.y + f.z * 0.6).normalized(), BONE, f.y * 0.10)
	_helm(k, body)
	Parts.arms(k, p, BUILD, body, false)
	if p.has("dropped"):
		sword(k, p.dropped, p.way, Vector3(0, 0.3, 1))
	else:
		sword(k, p.right, p.axis, p.edge)
	_door(k, p)
	return k


## A bucket with a slot in it, and an ox's horns wider than his shoulders.
static func _helm(k: Knife, body: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.10, 0.22)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	k.dark.tube([mid - up * 0.34 + face * 0.04, mid - up * 0.10, mid + up * 0.44, mid + up * 0.66, mid + up * 0.72], [0.36, 0.52, 0.52, 0.46, 0.10], INK, 12)
	var front := mid + face * 0.53 + up * 0.16
	# The slot: one long cut, broken by the nasal; breaths on one cheek only.
	for s: float in [-1.0, 1.0]:
		k.sliver(front + left * s * 0.07 - face * 0.01, front + left * s * 0.44 - face * 0.16 + up * 0.02, 0.07, (face + left * s * 0.4).normalized())
	k.sliver(front + up * 0.40 - face * 0.06, front - up * 0.40 - face * 0.06, 0.055, face)
	for c: Array in [[0.16, -0.20], [0.28, -0.28], [0.15, -0.36]]:
		k.marks.gem(front + left * float(c[0]) + up * float(c[1]) - face * 0.10, (face + left * 0.3).normalized(), 0.055, BONE)
	k.sliver(mid + up * 0.60 - left * 0.36 + face * 0.18, mid + up * 0.64 + left * 0.30 + face * 0.26, 0.075, (up + face * 0.5).normalized(), BONE, face * 0.12)
	for s: float in [-1.0, 1.0]:
		var root := mid + up * 0.46 + left * s * 0.40
		var path := Knife.curve([root, root + left * s * 0.46 + up * 0.06, root + left * s * 0.86 + up * 0.36, root + left * s * (0.92 if s > 0.0 else 0.80) + up * (0.86 if s > 0.0 else 0.70), root + left * s * 0.70 + up * (1.10 if s > 0.0 else 0.86)], 2)
		k.dark.tube(path, [0.22, 0.23, 0.22, 0.20, 0.18, 0.15, 0.12, 0.07, 0.02], INK, 7)
		k.sliver((path[1] as Vector3) + up * 0.17 + face * 0.06, (path[5] as Vector3) + left * s * 0.02 + face * 0.15, 0.085, (face * 0.7 + up * 0.7).normalized(), BONE, left * s * 0.10)


static func sword(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3) -> void:
	axis = axis.normalized()
	edge = Parts.flat_to_page(axis, edge) if absf(axis.y) > 0.05 else axis.cross(Vector3.UP).normalized()
	var at := Knife.set_to(grip, axis, edge)
	k.dark.tube([grip - axis * 0.50, grip - axis * 0.40, grip + axis * 0.3], [0.17, 0.09, 0.10], INK, 6)
	k.dark.tube([grip + axis * 0.32 - edge * 0.50, grip + axis * 0.28, grip + axis * 0.32 + edge * 0.50], [0.12, 0.11, 0.12], INK, 6)
	var line: Array[Vector2] = [Vector2(-0.20, 0.30), Vector2(0.20, 0.30), Vector2(0.27, 1.3), Vector2(0.18, 1.42), Vector2(0.25, 1.55), Vector2(0.20, 2.75), Vector2(0.0, 3.25), Vector2(-0.19, 2.7), Vector2(-0.25, 1.4)]
	k.plate(k.dark, line, at, 0.12, INK)
	for side: float in [1.0, -1.0]:
		var z := 0.08 * side
		var face := at.basis.z.normalized() * side
		for run: Array in [[1, 2], [4, 5], [5, 6]]:
			var a: Vector2 = line[run[0]]
			var b: Vector2 = line[run[1]]
			k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(b.x - (0.17 if run[1] != 6 else 0.02), b.y - (0.0 if run[1] != 6 else 0.2), z), at * Vector3(a.x - 0.17, a.y, z), TRIM, at.origin - face * 9.0)
		k.sliver(at * Vector3(-0.10, 0.5, z), at * Vector3(-0.07, 2.4, z), 0.05, face)


## The door: three boards, the outer two on hinges. A cross cut off its middle,
## the badge where its arms meet.
static func _door(k: Knife, p: Dictionary) -> void:
	var look := (p.face as Vector3).normalized()
	var up := Vector3.UP if absf(look.y) < 0.9 else Vector3(0.2, 0, -1)
	up = (up - look * up.dot(look)).normalized()
	var left := up.cross(look)
	var mid: Vector3 = p.door
	var xf := Transform3D(Basis(left, up, look), mid)
	var line: Array[Vector2] = [Vector2(-0.74, 1.24), Vector2(-0.10, 1.36), Vector2(0.76, 1.22), Vector2(0.78, 0.2), Vector2(0.60, -0.75), Vector2(0.04, -1.42), Vector2(-0.56, -0.80), Vector2(-0.76, 0.1)]
	k.plate(k.dark, line, xf, 0.16, Knife.INK_FAR)
	for side: float in [1.0, -1.0]:
		var z := 0.10 * side
		var face := look * side
		k.sliver(xf * Vector3(-0.10, 1.12, z), xf * Vector3(0.02, -1.10, z), 0.10, face)
		k.sliver(xf * Vector3(-0.60, 0.46, z), xf * Vector3(0.62, 0.36, z), 0.10, face)
		k.sliver(xf * Vector3(0.62, 1.0, z), xf * Vector3(0.50, -0.45, z), 0.055, face)
		k.sliver(xf * Vector3(-0.56, 0.1, z), xf * Vector3(-0.36, -0.75, z), 0.06, face)
	k.marks.gem(xf * Vector3(-0.04, 0.40, 0.10), look, 0.32, TRIM)
	# The leaves, hung on the edges of it.
	var open: float = p.leaves
	if open > 0.05:
		for s: float in [-1.0, 1.0]:
			var turn := (2.75 - 2.35 * open) * s
			var hinge := xf * Vector3(s * 0.80, 0.0, 0.0)
			var b := xf.basis * Basis(Vector3.UP, turn)
			var leaf := Transform3D(b, hinge)
			var wing: Array[Vector2] = [Vector2(0.02 * s, 1.14), Vector2(0.86 * s, 0.98), Vector2(1.06 * s, 0.40), Vector2(0.98 * s, -0.40), Vector2(0.62 * s, -0.98), Vector2(0.02 * s, -0.74)]
			k.plate(k.dark, wing, leaf, 0.14, Knife.INK_FAR)
			for side: float in [1.0, -1.0]:
				var z := 0.09 * side
				var face := b.z * side
				k.sliver(leaf * Vector3(0.16 * s, 0.86, z), leaf * Vector3(0.40 * s, -0.62, z), 0.085, face)
				k.sliver(leaf * Vector3(0.50 * s, 0.82, z), leaf * Vector3(0.70 * s, -0.50, z), 0.075, face)
				k.sliver(leaf * Vector3(0.94 * s, 0.50, z), leaf * Vector3(0.84 * s, -0.36, z), 0.06, face, TRIM)
	if p.get("thud", 0.0) > 0.0:
		Parts.thrown(k, Vector3(mid.x, 0, mid.z + 0.2), 1.3, 0.2, [[0.1, 1.1, 0.13], [0.9, 0.8, 0.12], [1.7, 0.6, 0.1], [2.4, 1.0, 0.14], [3.1, 1.2, 0.12]])
