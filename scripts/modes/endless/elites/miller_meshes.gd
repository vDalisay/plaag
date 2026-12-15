extends RefCounted
## The Miller: an ox under a sack bigger than himself, who lifts it until he is
## nothing but arms and then comes down with it. His head is a hat's width.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.11
const SHOWN := ["hold0", "slam", "walk0", "slam1"]
const BUILD := {"hip": 1.30, "lens": [0.52, 0.62, 0.56, 0.30], "skirt": 0.72, "clear": 0.35, "sides": 18, "folds": 0.8,
	"sizes": [Vector2(0.86, 0.80), Vector2(0.74, 0.68), Vector2(0.92, 0.76), Vector2(1.18, 0.86), Vector2(0.96, 0.74), Vector2(0.44, 0.42)],
	"leg": [0.42, 0.40, 0.32, 0.24, 1.2], "arm": [1.05, 1.02], "widths": [0.50, 0.42, 0.31, 0.39, 0.23], "shoulder": [3.9, 0.36], "hand": 0.86, "armcut": 0.08}

## sack: its middle. lie: [roll, pitch] of it. flat: how far it is beaten flat.
const POSES := {
	"idle0": {"bend": [10, 18, 30, 40], "sway": [10, 8, 4, 0], "step": 0.2, "sack": Vector3(-0.55, 3.35, -0.45), "lie": [1.15, 0.15], "right": Vector3(-1.35, 3.0, 0.55), "left": Vector3(1.45, 1.4, 0.8)},
	"idle1": {"bend": [12, 22, 34, 44], "sway": [12, 10, 4, 0], "step": 0.2, "sack": Vector3(-0.55, 3.24, -0.42), "lie": [1.2, 0.15], "right": Vector3(-1.35, 2.9, 0.6), "left": Vector3(1.45, 1.3, 0.85)},
	"walk0": {"bend": [22, 34, 44, 28], "sway": [-4, -4, 0, 0], "step": 0.6, "sack": Vector3(-0.35, 3.15, -0.05), "lie": [1.30, 0.25], "right": Vector3(-1.4, 2.7, 0.9), "left": Vector3(1.5, 1.2, 1.0)},
	"walk1": {"bend": [16, 28, 38, 30], "step": 0.1, "bob": 0.14, "sack": Vector3(-0.40, 3.42, -0.15), "lie": [1.18, 0.2], "right": Vector3(-1.4, 2.95, 0.75), "left": Vector3(1.5, 1.35, 0.7)},
	"walk2": {"bend": [22, 34, 44, 28], "sway": [8, 6, 0, 0], "step": -0.6, "sack": Vector3(-0.62, 3.12, -0.10), "lie": [1.05, 0.25], "right": Vector3(-1.5, 2.7, 0.8), "left": Vector3(1.4, 1.25, 0.3)},
	"walk3": {"bend": [16, 28, 38, 30], "step": -0.1, "bob": 0.14, "sack": Vector3(-0.45, 3.42, -0.15), "lie": [1.18, 0.2], "right": Vector3(-1.4, 2.95, 0.75), "left": Vector3(1.5, 1.35, 0.7)},
	# Down between his knees with it, then all the way up.
	"gather": {"bend": [34, 56, 72, 50], "sink": 0.42, "wide": 0.25, "step": 0.1, "sack": Vector3(0, 1.15, 1.55), "lie": [0.1, 0.5], "right": Vector3(-1.10, 1.0, 1.45), "left": Vector3(1.10, 1.0, 1.45), "open": 0.3},
	"lift": {"bend": [4, 4, 8, 20], "sink": 0.12, "wide": 0.22, "step": 0.1, "sack": Vector3(0, 2.75, 1.15), "lie": [0.15, -0.2], "right": Vector3(-1.10, 2.55, 1.05), "left": Vector3(1.10, 2.55, 1.05), "open": 0.3},
	"hold0": {"bend": [-14, -16, -10, 4], "bob": 0.12, "wide": 0.25, "step": 0.35, "sack": Vector3(0.05, 5.0, -0.75), "lie": [1.50, -0.2], "right": Vector3(-1.12, 4.45, -0.25), "left": Vector3(1.15, 4.50, -0.3), "open": 0.2},
	"hold1": {"bend": [-18, -20, -14, 0], "bob": 0.18, "wide": 0.25, "step": 0.35, "sack": Vector3(-0.05, 5.15, -0.95), "lie": [1.62, -0.3], "right": Vector3(-1.15, 4.55, -0.45), "left": Vector3(1.10, 4.60, -0.5), "open": 0.2},
	# The second time it goes higher and he goes with it, up on his toes.
	"hold2": {"bend": [-22, -24, -16, -2], "bob": 0.26, "wide": 0.2, "step": 0.4, "sack": Vector3(0.0, 5.5, -1.05), "lie": [1.62, -0.35], "right": Vector3(-1.1, 4.9, -0.55), "left": Vector3(1.08, 4.95, -0.6), "open": 0.2, "grow": 1.15},
	"hold3": {"bend": [-25, -27, -18, -3], "bob": 0.3, "wide": 0.2, "step": 0.4, "sack": Vector3(-0.06, 5.62, -1.18), "lie": [1.7, -0.4], "right": Vector3(-1.12, 5.0, -0.65), "left": Vector3(1.06, 5.05, -0.7), "open": 0.2, "grow": 1.2},
	# The first time it comes down: the ring of it round him, and up again with it.
	"thump": {"bend": [46, 70, 84, 58], "sink": 0.3, "wide": 0.25, "step": 0.45, "fore": 0.1, "sack": Vector3(0, 0.75, 2.1), "lie": [1.57, 0.0], "flat": 0.45, "right": Vector3(-1.05, 1.0, 1.95), "left": Vector3(1.05, 1.0, 1.95), "open": 0.0, "flour": 0.8, "heave": 0.8},
	"thump1": {"bend": [30, 50, 66, 58], "sink": 0.24, "wide": 0.25, "step": 0.4, "sack": Vector3(0, 1.35, 1.75), "lie": [1.2, 0.2], "flat": 0.2, "right": Vector3(-1.1, 1.5, 1.6), "left": Vector3(1.1, 1.5, 1.6), "open": 0.2, "flour": 1.0},
	"hoist": {"bend": [0, 2, 6, 18], "sink": 0.08, "wide": 0.22, "step": 0.2, "sack": Vector3(0, 3.6, 0.5), "lie": [0.7, -0.3], "right": Vector3(-1.1, 3.3, 0.6), "left": Vector3(1.1, 3.3, 0.6), "open": 0.3, "heave": 0.6},
	# Everything he is goes after it.
	"slam": {"bend": [54, 80, 94, 64], "sink": 0.10, "air": 0.10, "step": 0.55, "fore": 0.2, "sack": Vector3(0, 0.72, 2.35), "lie": [1.57, 0.0], "flat": 0.55, "right": Vector3(-1.05, 0.95, 2.2), "left": Vector3(1.05, 0.95, 2.2), "open": 0.0, "flour": 1.3, "grow": 1.3, "heave": 1.2},
	"slam1": {"bend": [58, 86, 98, 70], "sink": 0.52, "wide": 0.25, "step": 0.55, "fore": 0.1, "sack": Vector3(0, 0.60, 2.2), "lie": [1.57, 0.0], "flat": 0.70, "right": Vector3(-1.15, 0.7, 2.05), "left": Vector3(1.15, 0.7, 2.05), "open": 0.1, "flour": 1.55, "grow": 1.2},
	"over0": {"bend": [44, 66, 82, 78], "sink": 0.45, "wide": 0.2, "step": 0.45, "sack": Vector3(0, 0.72, 1.95), "lie": [1.4, 0.1], "flat": 0.45, "right": Vector3(-1.05, 0.9, 1.75), "left": Vector3(1.05, 0.9, 1.75), "open": 0.2, "flour": 0.7},
	"over1": {"bend": [20, 34, 50, 56], "sink": 0.2, "step": 0.35, "sack": Vector3(-0.6, 1.75, 1.25), "lie": [0.7, 0.3], "right": Vector3(-1.35, 1.7, 1.1), "left": Vector3(0.6, 1.4, 1.5), "open": 0.4},
	"flinch": {"bend": [-12, -16, -6, 12], "sway": [12, 10, 0, 0], "step": -0.4, "sack": Vector3(-1.0, 3.5, -0.4), "lie": [1.7, 0.2], "right": Vector3(-1.75, 3.0, 0.4), "left": Vector3(1.8, 2.7, 0.3), "open": 0.2},
# The bowl, every other turn: swung back between his legs, let go down the street
	# like a millstone (the sack rolls on without him), hauled back on its rope.
	"bowl_back": {"bend": [40, 62, 74, 42], "sink": 0.4, "wide": 0.3, "step": 0.3, "sack": Vector3(0, 1.0, 0.5), "lie": [0.1, 0.4], "right": Vector3(-0.65, 1.1, 0.7), "left": Vector3(0.65, 1.1, 0.7), "open": 0.3},
	"bowl_hold0": {"bend": [50, 70, 80, 40], "sink": 0.48, "wide": 0.32, "step": 0.6, "sack": Vector3(0, 1.55, -1.45), "lie": [0.2, 0.9], "right": Vector3(-0.55, 1.45, -0.85), "left": Vector3(0.55, 1.45, -0.85), "open": 0.2, "grow": 1.1},
	"bowl_hold1": {"bend": [56, 76, 84, 38], "sink": 0.52, "wide": 0.32, "step": 0.6, "sack": Vector3(0, 2.05, -1.75), "lie": [0.25, 1.1], "right": Vector3(-0.55, 1.85, -1.15), "left": Vector3(0.55, 1.85, -1.15), "open": 0.1, "grow": 1.18},
	"bowl": {"bend": [60, 80, 90, 42], "sink": 0.3, "wide": 0.25, "step": 1.05, "fore": 0.6, "sack": Vector3(0, 0.6, 2.4), "gone": true, "rope": Vector3(0.1, 0.12, 6.2), "right": Vector3(-0.5, 1.25, 2.25), "left": Vector3(0.5, 1.3, 2.15), "open": 0.0, "flour": 0.6},
	"bowl_haul0": {"bend": [-10, -6, 4, 30], "wide": 0.3, "step": 0.95, "fore": -0.2, "sack": Vector3(0, 0.75, 4.4), "lie": [1.57, 0.3], "rope": Vector3(0, 0.9, 3.6), "right": Vector3(-0.3, 1.95, 1.3), "left": Vector3(0.35, 1.75, 1.85), "open": 0.3},
	"bowl_haul1": {"bend": [10, 18, 28, 32], "wide": 0.28, "step": 0.8, "sack": Vector3(0, 0.75, 3.1), "lie": [1.2, 0.6], "rope": Vector3(0, 0.9, 2.35), "right": Vector3(-0.35, 1.6, 1.95), "left": Vector3(0.3, 2.05, 1.2), "open": 0.4},
	# It gets him in the end.
	"fall0": {"bend": [-18, -24, -16, 0], "step": -0.3, "fore": -0.2, "sack": Vector3(-0.15, 4.5, -0.9), "lie": [1.9, -0.5], "right": Vector3(-1.7, 3.6, -0.3), "left": Vector3(1.8, 3.7, -0.3), "open": 0.0},
	"fall1": {"bend": [36, 60, 80, 70], "kneel": true, "sack": Vector3(0, 2.25, 0.35), "lie": [1.4, 0.5], "right": Vector3(-1.6, 0.7, 1.2), "left": Vector3(1.6, 0.7, 1.2), "open": 0.1},
	"fall2": {"bend": [76, 94, 100, 92], "kneel": true, "sink": 0.32, "sack": Vector3(0.1, 1.25, 0.65), "lie": [1.5, 0.2], "flat": 0.35, "right": Vector3(-1.7, 0.22, 1.9), "left": Vector3(1.7, 0.22, 2.0), "open": 0.0, "flour": 0.8},
	"fall3": {"bend": [84, 98, 102, 96], "kneel": true, "sink": 0.46, "sack": Vector3(0.15, 1.0, 0.7), "lie": [1.57, 0.2], "flat": 0.5, "right": Vector3(-1.75, 0.16, 2.0), "left": Vector3(1.75, 0.16, 2.1), "open": 0.0, "spilt": true},
}


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	Parts.legs(k, p, BUILD, body)
	for c: Array in [[3.5, 2.3, 2.2, 2.0, 0.10, 0.08], [3.5, 4.0, 2.2, 4.3, 0.11, -0.08], [2.6, 3.1, 1.5, 3.2, 0.08, 0.05], [3.3, 0.95, 2.4, 0.6, 0.09, 0.06], [3.3, -0.95, 2.5, -0.65, 0.08, -0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.05)
	_apron(k, h, body)
	_head(k, body)
	Parts.arms(k, p, BUILD, body)
	if not p.get("gone", false):
		_sack(k, p)
	if p.has("rope"):
		# The sack's rope, out of his fists and along the stones to it.
		var hand: Vector3 = (p.right as Vector3).lerp(p.left, 0.5)
		var end: Vector3 = p.rope
		var sag := Vector3(0, -0.55 * hand.y, 0)
		k.whip(k.pale, [hand, hand.lerp(end, 0.3) + sag * 0.7 + Vector3(0.08, 0, 0), hand.lerp(end, 0.62) + sag * 0.95 + Vector3(-0.06, 0, 0), end], 0.09, 0.07, LINEN, 4)
	if p.has("heave"):
		var foot := (p.sack as Vector3) * Vector3(1, 0, 1)
		Parts.heave(k, foot, 1.5 * float(p.heave), 1.2 * float(p.heave), 0.6 + 0.35 * float(p.heave))
	if p.has("flour"):
		_flour(k, (p.sack as Vector3) * Vector3(1, 0, 1), float(p.flour))
	if p.get("spilt", false):
		k.pale.tube([Vector3(1.2, 0.08, 1.2), Vector3(1.7, 0.16, 1.7), Vector3(2.4, 0.14, 1.9), Vector3(3.0, 0.03, 2.3)], [0.15, 0.42, 0.34, 0.04], BONE, 7)
	return k


static func _apron(k: Knife, h: Knife.Hide, body: Dictionary) -> void:
	var ahead := h.turn(1.2).z
	var left := h.turn(1.2).x
	var end := h.at(0.3, 0.0, 0.10) + Vector3(0, -0.28, 0.08)
	k.strap(k.pale, [h.at(1.55, 0.0, 0.08), h.at(0.9, 0.0, 0.10), end], [0.34, 0.40, 0.46], 0.07, ahead, LINEN)
	for c: Array in [[-0.36, 0.75, 0.12, 0.18], [-0.08, 1.25, 0.13, 0.10], [0.16, 0.6, 0.12, 0.26], [0.36, 0.95, 0.1, 0.12]]:
		var foot := end + left * float(c[0]) + ahead * 0.06
		k.marks.tri(foot - left * float(c[2]), foot + left * float(c[2]), foot + Vector3(0, float(c[1]), 0), INK, foot - ahead)
		k.marks.tri(foot - left * float(c[2]) * 0.8, foot + left * float(c[2]) * 0.8, foot + Vector3(0.03, -float(c[3]), 0), INK, foot - ahead)
	var rope := []
	for i in 9:
		rope.append(h.at(1.5 + 0.04 * sin(i * 2.0), -1.7 + 3.4 * i / 8.0, 0.08))
	k.pale.tube(rope, Knife.taper(0.085, 0.085, 9), BONE, 5)


## A flat cap like a loaf, a beard like a spade full of flour.
static func _head(k: Knife, body: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.20, 0.85)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	k.dark.tube([mid - up * 0.30, mid - up * 0.08 + face * 0.04, mid + up * 0.2, mid + up * 0.36], [0.30, 0.40, 0.40, 0.26], INK, 10)
	# The beard, in locks.
	for c: Array in [[-0.95, 0.46, 0.17], [-0.45, 0.66, 0.2], [0.05, 0.82, 0.22], [0.5, 0.60, 0.2], [1.0, 0.42, 0.17]]:
		var dir := (face * cos(c[0]) + left * sin(c[0])).normalized()
		var root := mid + dir * 0.34 - up * 0.04
		k.strap(k.pale, [root, root + dir * 0.16 - up * 0.2, root + dir * 0.12 - up * float(c[1])], [float(c[2]) * 0.9, c[2], 0.03], 0.1, dir, BONE)
	k.slits(mid + face * 0.42 + up * 0.22, (face + up * 0.5).normalized(), left, 0.11, 0.24)
	# Ears, as a bull has them, and a nose of two cuts.
	for s: float in [-1.0, 1.0]:
		k.dark.tube([mid + left * s * 0.36 + up * 0.14, mid + left * s * 0.56 + up * 0.16, mid + left * s * 0.66 + up * 0.04], [0.14, 0.13, 0.03], INK, 6)
		k.sliver(mid + left * s * 0.05 + face * 0.44 + up * 0.16, mid + left * s * 0.10 + face * 0.46 - up * 0.02, 0.035, face)
	var cap := Knife.Hide.new([mid + up * 0.20 - face * 0.16, mid + up * 0.36 - face * 0.16, mid + up * 0.52 - face * 0.20, mid + up * 0.60 - face * 0.24], [0.36, 0.48, 0.40, 0.10], 0.0, 2, Callable(), face)
	k.skin(k.dark, cap, 11, INK)
	k.sliver(mid + up * 0.46 + left * 0.40 + face * 0.02, mid + up * 0.48 - left * 0.28 + face * 0.22, 0.07, (up + face * 0.6).normalized(), BONE, face * 0.12)


## The sack: a black belly with two ears tied off, sewn down one side, the
## mill's stamp on it. `flat` is how far the blow has spread it.
static func _sack(k: Knife, p: Dictionary) -> void:
	var lie: Array = p.lie
	var flat: float = p.get("flat", 0.0)
	var grow: float = p.get("grow", 1.0)
	var b := Basis(Vector3.BACK, float(lie[0])) * Basis(Vector3.RIGHT, float(lie[1]))
	var mid: Vector3 = p.sack
	var wide := 1.06 * (1.0 + 0.36 * flat) * grow
	var long := 1.15 * (1.0 + 0.22 * flat) * grow
	var pts := []
	for c: float in [-0.95, -0.78, -0.1, 0.60, 0.92, 1.02]:
		pts.append(mid + b.y * float(c) * long + Vector3.DOWN * 0.10 * (1.0 - float(c) * float(c)) * (1.0 - flat))
	var tall := wide * (1.0 - 0.55 * flat)
	var h := Knife.Hide.new(pts, [Vector2(tall * 0.35, wide * 0.35), Vector2(tall * 0.94, wide * 0.94), Vector2(tall * 1.06, wide * 1.08), Vector2(tall * 0.92, wide * 0.94), Vector2(tall * 0.46, wide * 0.46), Vector2(0.18, 0.2)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.05 * cos(a * 5.0 + u * 2.0) + 0.04 * cos(a * 3.0 - u * 3.0), Vector3.BACK)
	k.skin(k.dark, h, 16, func(u: float, _a: float) -> Color: return Knife.INK_FAR if u > 1.3 and u < 3.4 else INK)
	# The ears the corners make, and the neck they are tied by.
	var up := b.y
	for s: float in [-1.0, 1.0]:
		var side := b.z * s
		k.dark.tube([pts[1] + side * wide * 0.55 - up * 0.15, pts[0] + side * wide * 0.80 - up * 0.10, pts[0] + side * wide * 0.92 - up * 0.22], [0.26, 0.22, 0.10], INK, 6)
	k.dark.tube([pts[5], pts[5] + up * 0.16, pts[5] + up * 0.30], [0.17, 0.24, 0.12], INK, 8)
	k.pale.tube([pts[5] - up * 0.06, pts[5] + up * 0.10], [0.23, 0.21], LINEN, 8)
	# Light over its belly, always on the side the page sees.
	var eye := Vector3(0, 0.59, 0.81)
	var f := h.turn(2.0)
	var a0 := atan2(f.x.dot(eye), f.z.dot(eye))
	for c: Array in [[3.6, -0.70, 1.3, -0.95, 0.13, -0.18], [3.2, 0.80, 1.7, 1.05, 0.10, 0.14], [1.3, 0.45, 0.8, -0.2, 0.08, 0.05], [3.9, 0.10, 3.2, 0.18, 0.07, 0.0]]:
		k.gouge(h, Vector2(c[0], a0 + float(c[1])), Vector2(c[2], a0 + float(c[3])), c[4], BONE, c[5], 0.04)
	# The stamp: a millstone's cross. It is what will land.
	var at := h.at(2.35, a0 - 0.02, 0.06)
	var out := h.out(2.35, a0)
	var side := out.cross(f.y).normalized()
	var top := side.cross(out).normalized()
	for c: Array in [[0.0, 0.58, 0.15], [1.65, 0.50, 0.13], [3.2, 0.55, 0.16], [4.7, 0.48, 0.13]]:
		var dir := side * sin(c[0]) + top * cos(c[0])
		var across := out.cross(dir) * float(c[2])
		k.marks.quad(at + dir * 0.10 - across * 0.5, at + dir * 0.10 + across * 0.5, at + dir * float(c[1]) + across * 1.5, at + dir * float(c[1]) - across * 1.5, TRIM, at - out)


## Flour goes up in curls, as a cutter cuts smoke: black rolls, one bone line each.
static func _flour(k: Knife, at: Vector3, size: float) -> void:
	for c: Array in [[0.30, 1.55, 0.62, 1.0], [1.15, 1.75, 0.50, -1.0], [2.0, 1.60, 0.66, -1.0], [2.85, 1.70, 0.54, -1.0], [5.0, 1.45, 0.44, 1.0], [5.75, 1.70, 0.56, 1.0]]:
		var dir := Vector3(cos(c[0]), 0, sin(c[0]))
		var s: float = float(c[2]) * minf(1.15, size) * 1.15
		var side: float = c[3]
		var root := at + dir * (float(c[1]) - 0.35) * size + Vector3.UP * 0.06
		var out := Vector3(signf(dir.x) if absf(dir.x) > 0.2 else side, 0, 0)
		var line := [root, root + out * s * 0.55 + Vector3.UP * s * 0.15, root + out * s * 1.10 + Vector3.UP * s * 0.75, root + out * s * 0.80 + Vector3.UP * s * 1.35, root + out * s * 0.25 + Vector3.UP * s * 1.20, root + out * s * 0.38 + Vector3.UP * s * 0.75]
		k.dark.tube(Knife.curve(line, 2), [0.03, 0.14 * s, 0.24 * s, 0.32 * s, 0.34 * s, 0.30 * s, 0.25 * s, 0.18 * s, 0.12 * s, 0.07 * s, 0.02], INK, 6)
		k.sliver(root + out * s * 1.22 + Vector3(0, s * 0.45, s * 0.22), root + out * s * 0.95 + Vector3(0, s * 1.40, s * 0.22), 0.10 * s, Vector3(0, 0.4, 0.9), BONE, out * s * 0.20)
	Parts.thrown(k, at, 1.0 * size, 0.1, [[0.8, 1.2, 0.14], [1.7, 0.7, 0.1], [3.4, 1.3, 0.16], [4.3, 0.8, 0.12], [5.4, 1.1, 0.13]])