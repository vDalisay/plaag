extends RefCounted
## The Houndmaster: a long man hung backwards on his own leads, as a boatman hangs
## on a rope, with two black hounds at the other end of them. When they are loosed
## there is nothing to hold him up.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.105
const SHOWN := ["hold0", "loose", "walk0", "bare0"]
const BUILD := {"hip": 1.62, "lens": [0.62, 0.66, 0.52, 0.34], "skirt": 0.85, "clear": 0.4, "sides": 16, "folds": 1.0,
	"sizes": [Vector2(0.62, 0.56), Vector2(0.48, 0.44), Vector2(0.56, 0.46), Vector2(0.78, 0.56), Vector2(0.64, 0.48), Vector2(0.26, 0.26)],
	"leg": [0.28, 0.28, 0.22, 0.17, 1.5], "arm": [1.05, 1.08], "widths": [0.32, 0.26, 0.21, 0.24, 0.16], "shoulder": [3.95, 0.22], "hand": 0.76, "armcut": 0.06}

## dogs: [nose's place, heading, pitch, gait, jaw] of each; leads run to the fists.
const POSES := {
	"idle0": {"bend": [-6, -4, 8, 26], "step": 0.3, "right": Vector3(-0.85, 1.65, 1.05), "left": Vector3(0.85, 1.7, 1.0), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "dogs": [[Vector3(-1.75, 0.95, 2.55), -0.25, 0.1, 0, 0.0], [Vector3(1.75, 0.90, 2.35), 0.45, 0.0, 1, 0.3]]},
	"idle1": {"bend": [-8, -6, 6, 24], "step": 0.3, "bob": 0.05, "right": Vector3(-0.85, 1.72, 1.0), "left": Vector3(0.85, 1.75, 0.95), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "dogs": [[Vector3(-1.75, 1.0, 2.6), -0.15, 0.2, 1, 0.3], [Vector3(1.75, 0.86, 2.4), 0.55, -0.1, 0, 0.0]]},
	# They pull, he brakes.
	"walk0": {"bend": [-20, -16, -2, 34], "step": 0.75, "fore": -0.15, "sink": 0.14, "right": Vector3(-0.80, 1.75, 1.15), "left": Vector3(0.75, 1.9, 1.15), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "dogs": [[Vector3(-1.45, 1.0, 3.35), -0.10, 0.10, 0, 0.5], [Vector3(1.35, 0.95, 3.10), 0.22, 0.05, 2, 0.6]]},
	"walk1": {"bend": [-16, -12, 0, 34], "step": 0.15, "fore": -0.08, "bob": 0.08, "right": Vector3(-0.80, 1.85, 1.1), "left": Vector3(0.75, 2.0, 1.1), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "dogs": [[Vector3(-1.45, 1.1, 3.45), -0.06, 0.18, 1, 0.3], [Vector3(1.40, 1.0, 3.15), 0.24, 0.0, 3, 0.8]]},
	"walk2": {"bend": [-20, -16, -2, 34], "step": -0.75, "fore": -0.15, "sink": 0.14, "right": Vector3(-0.75, 1.9, 1.15), "left": Vector3(0.80, 1.75, 1.15), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "dogs": [[Vector3(-1.40, 0.95, 3.15), -0.14, 0.02, 2, 0.6], [Vector3(1.40, 1.02, 3.35), 0.18, 0.12, 0, 0.5]]},
	"walk3": {"bend": [-16, -12, 0, 34], "step": -0.15, "fore": -0.08, "bob": 0.08, "right": Vector3(-0.80, 1.95, 1.1), "left": Vector3(0.75, 1.9, 1.1), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "dogs": [[Vector3(-1.45, 1.0, 3.20), -0.10, 0.0, 3, 0.8], [Vector3(1.40, 1.1, 3.40), 0.2, 0.18, 1, 0.3]]},
	# He hauls them in until they stand up on the leads, and whistles.
	"gather": {"bend": [10, 18, 34, 40], "sink": 0.36, "step": 0.5, "wide": 0.15, "right": Vector3(-0.9, 1.3, 0.8), "left": Vector3(0.9, 1.35, 0.8), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "dogs": [[Vector3(-1.45, 1.25, 1.90), -0.2, 0.35, 1, 0.5], [Vector3(1.45, 1.2, 1.80), 0.3, 0.3, 0, 0.6]]},
	"hold0": {"bend": [-22, -22, -14, 2], "sink": 0.20, "step": 0.6, "fore": -0.25, "wide": 0.1, "right": Vector3(-0.75, 2.2, 0.55), "left": Vector3(0.40, 3.05, 1.0), "axis": Vector3(1, 0.1, 0.1), "both": true, "dogs": [[Vector3(-1.75, 2.55, 2.10), -0.35, 0.95, 4, 0.9], [Vector3(1.55, 2.35, 2.25), 0.42, 0.85, 5, 0.7]], "pipe": 1.0},
	"hold1": {"bend": [-26, -26, -18, 0], "sink": 0.24, "step": 0.6, "fore": -0.3, "wide": 0.1, "right": Vector3(-0.75, 2.3, 0.45), "left": Vector3(0.40, 3.1, 0.9), "axis": Vector3(1, 0.1, 0.1), "both": true, "dogs": [[Vector3(-1.70, 2.75, 2.00), -0.25, 1.05, 5, 0.6], [Vector3(1.60, 2.55, 2.10), 0.5, 0.95, 4, 1.0]], "pipe": 1.3},
	# Loose: he throws his arms after them.
	"loose": {"bend": [30, 40, 46, 4], "step": 1.0, "fore": 0.3, "sink": 0.22, "right": Vector3(-1.45, 2.2, 2.3), "left": Vector3(1.55, 2.35, 2.2), "open": 0.0, "dogs": [[Vector3(-1.35, 1.55, 4.9), -0.12, 0.25, 6, 1.0], [Vector3(1.50, 1.30, 4.5), 0.16, 0.10, 7, 1.0]], "flung": true},
	"point": {"bend": [22, 30, 34, 10], "step": 0.8, "fore": 0.2, "sink": 0.16, "right": Vector3(-1.1, 1.6, 1.4), "left": Vector3(1.0, 2.3, 2.4), "open": 0.8, "open2": 0.2, "lash": 0.6},
	"coil0": {"bend": [14, 24, 36, 44], "sink": 0.1, "step": 0.4, "right": Vector3(-0.7, 1.4, 1.1), "left": Vector3(0.7, 1.6, 1.1), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "lash": 0.3},
	"coil1": {"bend": [10, 18, 30, 44], "step": 0.4, "right": Vector3(-0.6, 1.6, 1.1), "left": Vector3(0.7, 1.4, 1.1), "axis": Vector3(1, 0.1, 0.1), "axis2": Vector3(1, 0.1, 0.1), "lash": 0.15},
	# Nothing to hold him back: he lopes.
	"bare0": {"bend": [14, 22, 30, 24], "sway": [-6, -4, 0, 0], "step": 0.75, "right": Vector3(-1.05, 1.45, 0.4), "left": Vector3(0.95, 1.5, 1.2), "axis": Vector3(1, 0.1, 0.1), "lash": 0.25},
	"bare1": {"bend": [8, 16, 24, 26], "step": 0.15, "bob": 0.14, "right": Vector3(-1.05, 1.6, 0.8), "left": Vector3(0.95, 1.6, 0.8), "axis": Vector3(1, 0.1, 0.1), "lash": 0.35},
	"bare2": {"bend": [14, 22, 30, 24], "sway": [6, 4, 0, 0], "step": -0.75, "right": Vector3(-0.95, 1.5, 1.2), "left": Vector3(1.05, 1.45, 0.3), "axis": Vector3(1, 0.1, 0.1), "lash": 0.2},
	"bare3": {"bend": [8, 16, 24, 26], "step": -0.15, "bob": 0.14, "right": Vector3(-1.05, 1.6, 0.8), "left": Vector3(0.95, 1.6, 0.8), "axis": Vector3(1, 0.1, 0.1), "lash": 0.35},
	"blow0": {"bend": [-12, -14, -8, 0], "step": 0.35, "right": Vector3(-0.95, 1.6, 0.7), "left": Vector3(0.42, 3.05, 1.0), "axis": Vector3(1, 0.1, 0.1), "lash": 0.2, "pipe": 0.8},
	"flinch": {"bend": [-18, -22, -10, 10], "twist": 20, "step": -0.5, "fore": -0.2, "right": Vector3(-1.5, 2.5, 0.4), "left": Vector3(1.5, 2.6, 0.3), "open": 0.2, "lash": 0.8},
	"fall0": {"bend": [-26, -32, -20, 0], "twist": 14, "step": -0.4, "fore": -0.3, "right": Vector3(-1.6, 3.2, -0.2), "left": Vector3(1.6, 3.3, -0.2), "open": 0.1, "lash": 0.9},
	"fall1": {"bend": [24, 44, 64, 60], "kneel": true, "right": Vector3(-1.2, 0.8, 1.0), "left": Vector3(1.2, 0.8, 1.0), "open": 0.3, "lash": 0.2},
	"fall2": {"bend": [76, 94, 98, 92], "kneel": true, "sink": 0.36, "right": Vector3(-1.2, 0.2, 1.9), "left": Vector3(1.2, 0.2, 2.0), "open": 0.1, "lash": 0.1},
	"fall3": {"bend": [86, 98, 100, 96], "kneel": true, "sink": 0.5, "right": Vector3(-1.25, 0.15, 2.0), "left": Vector3(1.25, 0.15, 2.1), "open": 0.0, "lash": 0.1},
}


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	Parts.legs(k, p, BUILD, body)
	k.rags(k.dark, h, 0.05, [[0.5, 0.26, 0.3], [1.4, 0.28, 0.5], [2.3, 0.26, 0.25], [3.2, 0.28, 0.6], [4.1, 0.26, 0.3], [5.0, 0.28, 0.45], [5.8, 0.24, 0.25]], INK, 0.35)
	for c: Array in [[0.1, 1.0, 1.5, 0.85, 0.09], [0.1, 5.3, 1.6, 5.5, 0.08], [0.1, 3.0, 1.2, 3.1, 0.09], [3.3, 0.7, 2.2, 0.4, 0.08], [2.9, -0.6, 2.0, -0.4, 0.065]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_mantle(k, body)
	_head(k, body, p)
	Parts.arms(k, p, BUILD, body)
	var left: Vector3 = p.left
	if p.has("dogs"):
		var i := 0
		for d: Array in p.dogs:
			var collar := hound(k, d[0], float(d[1]), float(d[2]), int(d[3]), float(d[4]))
			if not p.get("flung", false):
				var from: Vector3 = p.right if i == 0 or p.get("both", false) else left
				k.whip(k.pale, [from, from.lerp(collar, 0.5) + Vector3(0, -0.04, 0), collar], 0.075, 0.07, LINEN, 4)
			else:
				# The leads go out after them like thrown ropes.
				var from: Vector3 = p.right if i == 0 else left
				k.whip(k.pale, [from, from + Vector3(0.1, 0.5, 0.6), from.lerp(collar, 0.6) + Vector3(0.3, 0.7, 0), collar + Vector3(0, 0.1, -0.3)], 0.08, 0.04, LINEN, 4)
			i += 1
	if p.has("lash"):
		# Empty leads, swinging from his right fist.
		var l: float = p.lash
		var from: Vector3 = p.right
		for c: Array in [[-0.35, 1.3, 0.4], [0.15, 1.05, -0.5]]:
			var end := from + Vector3(float(c[0]) * (1.0 + 2.0 * l), -float(c[1]) * (1.0 - 0.8 * l), 0.5 * l + 0.2)
			end.y = maxf(end.y, 0.08)
			k.whip(k.pale, [from, from.lerp(end, 0.4) + Vector3(float(c[2]) * 0.5, 0.2 * l, 0.1), end, end + Vector3(float(c[2]) * 0.5, maxf(0.06 - end.y, -0.1), 0.2)], 0.075, 0.03, LINEN, 4)
	if p.has("pipe"):
		_horn(k, body, p)
	else:
		_hung(k, h)
	return k


## Wolf hide over the shoulders: strips of unequal length, the paws still on.
static func _mantle(k: Knife, body: Dictionary) -> void:
	var h: Knife.Hide = body["h"]
	k.rags(k.dark, h, 3.75, [[0.75, 0.30, 0.55], [1.35, 0.34, 1.0], [2.0, 0.34, 0.75], [2.65, 0.34, 1.25], [3.3, 0.34, 0.9], [3.95, 0.34, 1.35], [4.6, 0.34, 0.8], [5.2, 0.34, 1.05], [5.75, 0.28, 0.5]], INK, 0.55)
	for c: Array in [[3.75, 1.35, 3.0, 1.5, 0.10], [3.75, 4.95, 2.9, 4.85, 0.11], [3.75, 2.5, 2.9, 2.4, 0.09], [3.75, 3.8, 2.8, 3.9, 0.09]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.16)


## A wolf's scalp with its ears up; under it his jaw.
static func _head(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.22, 0.55)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	k.pale.tube([mid - up * 0.42 + face * 0.16, mid - up * 0.24 + face * 0.12, mid + face * 0.06], [0.14, 0.26, 0.30], BONE, 9)
	Parts.hole(k, mid - up * 0.20 + face * 0.40, face, up, 0.08 if not p.has("pipe") else 0.13, 0.05 if not p.has("pipe") else 0.10)
	var skull := Knife.Hide.new([mid - face * 0.42 + up * 0.06, mid - face * 0.10 + up * 0.12, mid + face * 0.30 + up * 0.16, mid + face * 0.62 + up * 0.14, mid + face * 0.82 + up * 0.10], [Vector2(0.34, 0.34), Vector2(0.48, 0.40), Vector2(0.40, 0.30), Vector2(0.22, 0.19), Vector2(0.10, 0.09)], 0.0, 2, Callable(), up)
	k.skin(k.dark, skull, 11, INK)
	for s: float in [-1.0, 1.0]:
		var root := mid + left * s * 0.28 + up * 0.36 - face * 0.10
		k.strap(k.dark, [root - up * 0.06, root + up * 0.22 + left * s * 0.10, root + up * (0.66 if s > 0.0 else 0.56) + left * s * 0.22], [0.24, 0.20, 0.02], 0.1, (face * 0.8 + up * 0.4).normalized(), INK)
		k.sliver(root + face * 0.08 + up * 0.0, root + face * 0.08 + up * 0.46 + left * s * 0.16, 0.06, face)
		# The wolf's own eyes are bone buttons.
		k.sliver(mid + face * 0.34 + left * s * 0.16 + up * 0.44, mid + face * 0.20 + left * s * 0.36 + up * 0.42, 0.06, (up + face * 0.4).normalized())
		k.marks.tri(mid + face * (0.44 + 0.02 * s) + left * s * 0.20 + up * 0.04, mid + face * 0.58 + left * s * 0.15 + up * 0.04, mid + face * 0.5 + left * s * 0.19 - up * 0.16, BONE, mid)
	k.sliver(mid + face * 0.10 + up * 0.52, mid + face * 0.76 + up * 0.22, 0.055, up)


## A hunting horn, at his lips or on his hip. Its mouth is his badge.
static func _horn(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.22, 0.55)
	var lips: Vector3 = (at[0] as Vector3) - (at[2] as Vector3) * 0.20 + (at[1] as Vector3) * 0.44
	var face: Vector3 = at[1]
	var out := (face * 0.8 + (at[3] as Vector3) * 0.4 + Vector3.UP * 0.5).normalized()
	_bent(k, lips, lips + out * 0.55 + Vector3.DOWN * 0.16, lips + out * 1.15 + Vector3.UP * 0.35)
	var loud: float = p.pipe
	var side := out.cross(Vector3(0, 0.59, 0.81)).normalized()
	for c: Array in [[-0.55, 0.45, 0.08], [0.0, 0.75, 0.10], [0.5, 0.55, 0.07]]:
		var from := lips + out * 1.35 + Vector3.UP * 0.5 + side * float(c[0]) * 0.8
		k.sliver(from, from + (out + side * float(c[0]) + Vector3.UP * 0.2).normalized() * float(c[1]) * loud, float(c[2]) * 1.2, Vector3(0, 0.59, 0.81), INK)


static func _hung(k: Knife, h: Knife.Hide) -> void:
	_bent(k, h.at(1.7, 1.0, 0.1), h.at(1.0, 1.2, 0.22), h.at(0.7, 1.75, 0.45))


static func _bent(k: Knife, a: Vector3, b: Vector3, c: Vector3) -> void:
	k.dark.tube(Knife.curve([a, b, c], 3), [0.06, 0.09, 0.12, 0.15, 0.19, 0.24, 0.30], INK, 8)
	var d := (c - b).normalized()
	k.marks.tube([c - d * 0.14, c + d * 0.02], [0.275, 0.33], TRIM, 8)


## A hound, by its nose: long black back, bone teeth, ribs. Gait 0-3 runs, 4-5
## stands up in the lead, 6-7 is in the air. Gives back where its collar is.
static func hound(k: Knife, nose: Vector3, heading: float, pitch: float, gait: int, jaw: float) -> Vector3:
	var b := Basis(Vector3.UP, heading) * Basis(Vector3.RIGHT, -pitch)
	var f := b.z
	var up := b.y
	var left := b.x
	var head := nose - f * 0.52
	var neck := head - f * 0.44 + up * 0.02
	var chest := neck - f * 0.42 - up * 0.26
	var loin := chest - f * 0.85 + up * 0.10
	var rump := loin - f * 0.48 - up * 0.04
	if gait >= 6:
		loin = chest - f * 1.0 + up * 0.06
		rump = loin - f * 0.6 + up * 0.04
	# On its hind legs the rump stays by the street.
	if rump.y < 0.62:
		rump.y = 0.62
	var h := Knife.Hide.new([rump - f * 0.16, rump, loin, chest, neck, head - f * 0.04], [Vector2(0.16, 0.18), Vector2(0.30, 0.34), Vector2(0.27, 0.30), Vector2(0.40, 0.46), Vector2(0.28, 0.32), Vector2(0.30, 0.28)], 0.0, 3, Callable(), up)
	k.skin(k.dark, h, 10, INK)
	# Jaws: the upper, the lower let down by `jaw`.
	k.dark.tube([head - f * 0.1 + up * 0.10, head + f * 0.18 + up * 0.10, nose - f * 0.06 + up * 0.06, nose + up * 0.02], [0.28, 0.24, 0.15, 0.06], INK, 8)
	var drop := up * (-0.16 - 0.34 * jaw)
	k.dark.tube([head - up * 0.12, head + f * 0.22 + drop * 0.7, nose - f * 0.18 + drop], [0.20, 0.14, 0.05], INK, 7)
	for s: float in [-1.0, 1.0]:
		for t: float in [0.12, 0.30]:
			k.pale.tube([nose - f * (t + 0.06) + left * s * 0.11 + up * 0.0, nose - f * t + left * s * 0.10 - up * 0.20], [0.055, 0.01], BONE, 4)
		var ear := head - f * 0.12 + left * s * 0.20 + up * 0.22
		k.strap(k.dark, [ear, ear - f * 0.22 + up * 0.20 + left * s * 0.08, ear - f * 0.52 + up * 0.06 + left * s * 0.16], [0.15, 0.15, 0.02], 0.07, up, INK)
		k.sliver(head + f * 0.02 + left * s * 0.16 + up * 0.28, head + f * 0.24 + left * s * 0.12 + up * 0.22, 0.05, (up + left * s * 0.4).normalized())
	# The collar, and the thing it is there for.
	var ring := neck + f * 0.02
	k.marks.tube([ring - f * 0.09, ring + f * 0.09], [0.345, 0.335], TRIM, 10)
	# Ribs and the long cut of the spine.
	for c: Array in [[3.0, 0.75, 2.2, 0.95, 0.065], [2.75, 1.15, 2.15, 1.35, 0.05], [3.0, -0.85, 2.2, -1.0, 0.06], [1.3, 0.8, 0.5, 1.1, 0.065], [1.3, -0.9, 0.6, -1.1, 0.06], [3.8, 0.12, 1.5, 0.05, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.04)
	# Legs: [fore left, fore right, hind left, hind right] swing, ahead of square.
	var swing: Array = [[0.5, -0.3, -0.5, 0.35], [0.15, -0.1, 0.4, -0.4], [-0.4, 0.5, 0.4, -0.45], [-0.1, 0.2, -0.35, 0.45], [0.9, 0.6, 0.15, -0.1], [0.6, 1.0, -0.1, 0.15], [1.2, 1.0, -1.1, -0.9], [0.9, 1.2, -0.8, -1.15]][gait]
	for q in 4:
		var s := -1.0 if q % 2 else 1.0
		var hind := q >= 2
		var top := (rump if hind else chest) + left * s * 0.22 - up * 0.12
		var dir := (Vector3.DOWN + f * float(swing[q])).normalized()
		if gait >= 4 and not hind or gait >= 6:
			dir = (Vector3.DOWN * 0.35 + f * float(swing[q])).normalized()
		var foot := top + dir * 0.95
		foot.y = 0.07 if hind and gait < 6 else maxf(foot.y, 0.07)
		var knee := Knife.joint(top, foot, 0.50, 0.50, f * (1.0 if hind else -0.6) + Vector3.UP * 0.1)
		if hind:
			knee = Knife.joint(top, foot, 0.50, 0.52, -f)
		k.dark.tube([top, knee, foot], [0.21, 0.12, 0.085], INK, 6)
		k.dark.tube([foot - f * 0.08, foot + f * 0.16], [0.10, 0.08], INK, 5)
	k.dark.tube([rump - f * 0.08, rump - f * 0.42 + up * 0.16, rump - f * 0.72 + up * 0.46], [0.13, 0.08, 0.02], INK, 5)
	return ring
