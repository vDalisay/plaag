extends RefCounted
## The Butcher: a barrel in a pig's face who runs after his own cleaver. All of
## him is round but the blade, which is a door.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.105
const SHOWN := ["hold0", "charge0", "through", "walk0"]
const BUILD := {"hip": 1.22, "lens": [0.50, 0.66, 0.62, 0.34], "skirt": 0.42, "clear": 0.4, "sides": 20, "folds": 0.5,
	"sizes": [Vector2(0.98, 0.94), Vector2(1.10, 1.08), Vector2(1.36, 1.34), Vector2(1.28, 1.10), Vector2(0.98, 0.84), Vector2(0.5, 0.46)],
	"leg": [0.52, 0.44, 0.34, 0.25, 1.15], "arm": [1.0, 0.98], "widths": [0.50, 0.46, 0.34, 0.45, 0.25], "shoulder": [4.0, 0.42], "hand": 0.86, "armcut": 0.085}

const POSES := {
	"idle0": {"bend": [2, 4, 14, 40], "step": 0.2, "right": Vector3(-1.75, 1.75, 0.55), "axis": Vector3(-0.35, 0.92, -0.1), "edge": Vector3(-1, 0, 0.3), "left": Vector3(1.5, 1.35, 0.85)},
	"idle1": {"bend": [0, 2, 10, 36], "step": 0.2, "bob": 0.07, "right": Vector3(-1.75, 1.86, 0.55), "axis": Vector3(-0.28, 0.95, -0.1), "edge": Vector3(-1, 0, 0.3), "left": Vector3(1.55, 1.45, 0.8)},
	"walk0": {"bend": [6, 10, 20, 46], "sway": [-9, -5, 4, 0], "step": 0.55, "right": Vector3(-1.8, 1.8, 0.2), "axis": Vector3(-0.5, 0.85, -0.2), "edge": Vector3(-1, 0, 0.3), "left": Vector3(1.6, 1.3, 1.0)},
	"walk1": {"bend": [3, 6, 16, 42], "step": 0.1, "bob": 0.14, "right": Vector3(-1.8, 1.95, 0.4), "axis": Vector3(-0.38, 0.92, -0.2), "edge": Vector3(-1, 0, 0.3), "left": Vector3(1.6, 1.4, 0.6)},
	"walk2": {"bend": [6, 10, 20, 46], "sway": [9, 5, -4, 0], "step": -0.55, "right": Vector3(-1.75, 1.8, 0.75), "axis": Vector3(-0.3, 0.94, -0.1), "edge": Vector3(-1, 0, 0.3), "left": Vector3(1.6, 1.3, 0.1)},
	"walk3": {"bend": [3, 6, 16, 42], "step": -0.1, "bob": 0.14, "right": Vector3(-1.8, 1.95, 0.55), "axis": Vector3(-0.38, 0.92, -0.2), "edge": Vector3(-1, 0, 0.3), "left": Vector3(1.6, 1.4, 0.6)},
	# He pulls it behind him until he is wound like a spring, and paws the stones.
	"gather": {"bend": [14, 24, 34, 30], "twist": -26, "sink": 0.18, "step": -0.45, "right": Vector3(-1.7, 1.5, -0.75), "axis": Vector3(-0.75, 0.25, -0.75), "edge": Vector3(-0.5, 0.2, 0.8), "left": Vector3(1.1, 1.4, 1.65)},
	# Two steps of it, each a pair that boils: the blade grows and he winds further.
	"hold0": {"bend": [-14, -8, 2, 30], "twist": -46, "sink": 0.24, "step": -0.75, "fore": -0.3, "wide": 0.15, "right": Vector3(-1.75, 2.75, -1.05), "axis": Vector3(-0.72, 0.72, -0.5), "edge": Vector3(-0.2, 0.7, 0.8), "left": Vector3(0.95, 2.1, 1.75), "open2": 0.15, "blade": 1.25, "paw": 0.3},
	"hold1": {"bend": [-17, -11, -1, 27], "twist": -50, "sink": 0.28, "step": -0.75, "fore": -0.34, "wide": 0.15, "right": Vector3(-1.72, 2.84, -1.12), "axis": Vector3(-0.68, 0.77, -0.5), "edge": Vector3(-0.2, 0.7, 0.8), "left": Vector3(1.0, 2.2, 1.7), "open2": 0.1, "blade": 1.3, "paw": 0.45},
	"hold2": {"bend": [-22, -16, -6, 22], "twist": -62, "sink": 0.36, "step": -0.85, "fore": -0.44, "wide": 0.22, "right": Vector3(-1.55, 3.3, -1.4), "axis": Vector3(-0.58, 0.84, -0.45), "edge": Vector3(-0.2, 0.7, 0.8), "left": Vector3(0.9, 1.9, 2.0), "open2": 0.05, "blade": 1.55, "paw": 0.8},
	"hold3": {"bend": [-25, -18, -7, 20], "twist": -66, "sink": 0.39, "step": -0.85, "fore": -0.47, "wide": 0.22, "right": Vector3(-1.5, 3.4, -1.48), "axis": Vector3(-0.55, 0.86, -0.42), "edge": Vector3(-0.2, 0.7, 0.8), "left": Vector3(0.95, 2.0, 1.95), "open2": 0.0, "blade": 1.62, "paw": 1.0},
	"spring": {"bend": [32, 46, 50, 24], "twist": -34, "sink": 0.42, "step": 0.75, "fore": 0.25, "right": Vector3(-1.85, 1.75, -0.85), "axis": Vector3(-0.85, 0.28, -0.6), "edge": Vector3(-0.4, 0.5, 0.8), "left": Vector3(1.0, 1.2, 1.9), "open2": 0.2, "blade": 1.6, "paw": 1.0},
	# The run: the blade is out before him and he is behind it, off the ground.
	# The blow is the first of them: he is all stretched out behind the blade, the
	# stones torn up where he left.
	"charge0": {"bend": [56, 72, 76, 8], "twist": 26, "air": 0.16, "step": 1.25, "fore": 0.7, "right": Vector3(-0.5, 2.05, 3.55), "axis": Vector3(-0.42, 0.04, 0.9), "edge": Vector3(0.8, -0.3, 0.3), "left": Vector3(1.8, 2.2, -1.05), "blade": 2.0, "run": 1.0},
	"charge1": {"bend": [44, 60, 66, 14], "twist": 14, "air": 0.24, "step": -0.9, "fore": 0.45, "right": Vector3(-0.85, 2.4, 3.0), "axis": Vector3(-0.66, 0.22, 0.72), "edge": Vector3(0.8, -0.3, 0.3), "left": Vector3(1.8, 1.95, -0.8), "blade": 1.8, "run": 0.8},
	"charge2": {"bend": [50, 66, 70, 10], "twist": 34, "sink": 0.2, "step": -1.0, "fore": 0.5, "right": Vector3(-0.35, 1.5, 3.0), "axis": Vector3(-0.2, -0.25, 0.95), "edge": Vector3(0.9, -0.3, 0.3), "left": Vector3(1.75, 1.5, -0.8), "blade": 1.7, "run": 0.6},
	# And through: everything is past where he stopped.
	"through": {"bend": [48, 70, 80, 20], "twist": 62, "sink": 0.48, "step": 1.0, "fore": 0.35, "wide": 0.2, "right": Vector3(1.35, 0.95, 2.1), "axis": Vector3(0.80, -0.22, 0.60), "edge": Vector3(0.6, -0.6, -0.5), "left": Vector3(1.0, 2.1, -1.2), "struck": true, "blade": 1.6, "bite": 1.0},
	"past": {"bend": [34, 54, 66, 24], "twist": 78, "sink": 0.4, "step": 0.9, "fore": 0.2, "wide": 0.2, "right": Vector3(1.9, 1.15, 0.9), "axis": Vector3(0.98, -0.10, -0.1), "edge": Vector3(0.1, -0.4, -0.9), "left": Vector3(0.2, 2.2, -1.5), "blade": 1.35, "bite": 0.6},
	"haul0": {"bend": [40, 60, 74, 42], "twist": 14, "sink": 0.35, "step": 0.7, "wide": 0.1, "right": Vector3(0.15, 1.2, 1.75), "axis": Vector3(0.42, -0.45, 0.78), "edge": Vector3(0.8, -0.3, 0.2), "left": Vector3(1.5, 0.95, 1.1), "blade": 1.2, "drag": 1.0},
	"haul1": {"bend": [18, 30, 46, 50], "twist": -4, "sink": 0.16, "step": 0.5, "right": Vector3(-1.2, 1.35, 1.15), "axis": Vector3(-0.55, 0.45, 0.65), "edge": Vector3(-0.8, -0.3, 0.2), "left": Vector3(1.5, 1.2, 1.0), "blade": 1.12},
	# Blown: a hand on his knee, the blade stood on its point, his back heaving.
	"blown0": {"bend": [34, 50, 62, 54], "twist": 8, "sink": 0.3, "step": 0.35, "wide": 0.12, "right": Vector3(-1.45, 1.75, 1.0), "axis": Vector3(-0.12, -0.96, 0.22), "edge": Vector3(-0.2, 0, 1), "left": Vector3(0.85, 0.95, 0.75), "open2": 0.6},
	"blown1": {"bend": [26, 42, 56, 50], "twist": 4, "sink": 0.2, "bob": 0.08, "step": 0.35, "wide": 0.12, "right": Vector3(-1.45, 1.9, 1.0), "axis": Vector3(-0.10, -0.97, 0.2), "edge": Vector3(-0.2, 0, 1), "left": Vector3(0.9, 1.05, 0.8), "open2": 0.6},
# The chop, for a Lead Rat too near to run at: up over his head in both hands,
	# down into the stones in front of him, stuck there, wrenched out.
	"chop_raise": {"bend": [-8, -4, 4, 22], "twist": -20, "sink": 0.12, "step": 0.45, "fore": -0.1, "right": Vector3(-1.0, 3.3, -0.2), "axis": Vector3(-0.35, 0.9, -0.25), "edge": Vector3(-0.2, -0.2, 1), "left": Vector3(0.1, 3.0, 0.25), "open2": 0.2, "blade": 1.3},
	"chop_hold0": {"bend": [-20, -14, -4, 16], "twist": -6, "sink": 0.2, "step": 0.6, "fore": -0.22, "wide": 0.18, "right": Vector3(-0.4, 4.15, -0.5), "axis": Vector3(-0.12, 0.8, -0.58), "edge": Vector3(0, 0.58, 0.8), "left": Vector3(0.2, 3.95, -0.35), "open2": 0.1, "blade": 1.42, "paw": 0.3},
	"chop_hold1": {"bend": [-23, -17, -6, 14], "twist": -8, "sink": 0.24, "step": 0.6, "fore": -0.26, "wide": 0.18, "right": Vector3(-0.38, 4.28, -0.6), "axis": Vector3(-0.1, 0.74, -0.66), "edge": Vector3(0, 0.66, 0.74), "left": Vector3(0.22, 4.06, -0.45), "open2": 0.0, "blade": 1.55, "paw": 0.5},
	"chop": {"bend": [46, 62, 68, 24], "twist": 4, "sink": 0.48, "step": 1.05, "fore": 0.5, "wide": 0.22, "right": Vector3(-0.15, 2.0, 1.2), "axis": Vector3(0.0, -0.7, 0.71), "edge": Vector3(0, -0.71, -0.7), "left": Vector3(0.2, 2.21, 0.99), "open2": 0.3, "blade": 1.5, "bite": 1.3},
	"chop_stuck": {"bend": [34, 48, 56, 30], "twist": 0, "sink": 0.36, "step": 0.95, "fore": 0.35, "wide": 0.2, "right": Vector3(-0.15, 1.94, 1.14), "axis": Vector3(0.0, -0.68, 0.73), "edge": Vector3(0, -0.73, -0.68), "left": Vector3(0.2, 2.14, 0.92), "open2": 0.5, "blade": 1.5, "bite": 0.9},
	# One foot up against it, hauling back; then in over it again.
	"chop_wrench0": {"bend": [-6, 2, 14, 34], "twist": -12, "sink": 0.32, "step": 1.1, "fore": 0.05, "wide": 0.25, "right": Vector3(-0.15, 1.71, 0.94), "axis": Vector3(0.0, -0.6, 0.8), "edge": Vector3(0, -0.8, -0.6), "left": Vector3(0.2, 1.89, 0.7), "open2": 0.6, "blade": 1.5, "bite": 0.7},
	"chop_wrench1": {"bend": [28, 42, 50, 32], "twist": 10, "sink": 0.38, "step": 0.85, "fore": 0.3, "wide": 0.2, "right": Vector3(-0.15, 2.22, 1.42), "axis": Vector3(0.0, -0.78, 0.63), "edge": Vector3(0, -0.63, -0.78), "left": Vector3(0.2, 2.45, 1.23), "open2": 0.4, "blade": 1.5, "bite": 0.7},
	"flinch": {"bend": [-16, -22, -10, 10], "twist": 24, "step": -0.5, "fore": -0.2, "right": Vector3(-1.95, 2.3, 0.1), "axis": Vector3(-0.75, 0.55, -0.4), "edge": Vector3(-0.6, 0.2, 0.8), "left": Vector3(1.8, 2.9, 0.2), "open2": 0.2},
	"fall0": {"bend": [-24, -32, -24, -6], "twist": 20, "step": -0.4, "fore": -0.25, "right": Vector3(-1.9, 2.9, -0.4), "left": Vector3(1.9, 3.1, -0.2), "open": 0.1, "dropped": Vector3(-2.3, 2.4, 0.5), "way": Vector3(-0.5, 0.8, -0.3)},
	"fall1": {"bend": [10, 20, 40, 60], "kneel": true, "twist": 8, "right": Vector3(-1.7, 1.2, 0.5), "left": Vector3(1.8, 1.0, 0.5), "open": 0.3, "dropped": Vector3(-2.1, 0.9, 0.7), "way": Vector3(-0.2, 0.9, 0.3)},
	"fall2": {"bend": [60, 84, 92, 80], "kneel": true, "twist": -10, "sink": 0.1, "right": Vector3(-1.7, 0.3, 1.9), "left": Vector3(1.5, 0.3, 2.1), "open": 0.1, "dropped": Vector3(-2.2, 0.35, 0.8), "way": Vector3(-0.95, 0.35, 0.1)},
	"fall3": {"bend": [80, 92, 94, 86], "kneel": true, "twist": -14, "sink": 0.22, "right": Vector3(-1.75, 0.2, 2.1), "left": Vector3(1.55, 0.2, 2.2), "open": 0.0, "dropped": Vector3(-2.1, 0.12, 0.7), "way": Vector3(-0.98, 0.0, 0.2), "flat": true},
}


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	Parts.legs(k, p, BUILD, body)
	# The barrel: hoops of light over the shoulders and down the side of the belly.
	for c: Array in [[3.7, 2.5, 2.4, 2.1, 0.11, 0.10], [3.6, 3.8, 2.1, 4.1, 0.12, -0.10], [2.9, 3.2, 1.6, 3.1, 0.075, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5])
	for c: Array in [[3.3, 1.30, 1.75, 1.50, 0.12, 0.12], [2.6, 1.02, 1.9, 1.04, 0.06, 0.05], [3.2, -1.36, 1.9, -1.55, 0.095, -0.10]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.05)
	_apron(k, h, body)
	_head(k, body, p)
	Parts.arms(k, p, BUILD, body)
	if p.has("dropped"):
		cleaver(k, p.dropped, p.way, Vector3(0.4, 0.2, 1), 1.1, p.get("flat", false))
	else:
		cleaver(k, p.right, p.axis, p.edge, float(p.get("blade", 1.1)), false)
	if p.get("struck", false):
		Parts.thrown(k, Vector3(2.6, 0, 2.6), 1.2, 0.25, [[0.2, 1.2, 0.14], [1.1, 0.7, 0.12], [1.9, 1.5, 0.17], [3.0, 0.6, 0.1], [4.3, 0.9, 0.13], [5.4, 0.7, 0.11]])
	_street(k, p)
	return k


## What he does to the street: the stones pawed back behind his foot, the run torn
## up at his heels, the blade's bite where it came down past him, and its drag.
static func _street(k: Knife, p: Dictionary) -> void:
	var paw: float = p.get("paw", 0.0)
	if paw > 0.0:
		var back := Vector3(1.55 + 0.35 * paw, 0, -0.35 - 0.45 * paw)
		Parts.smear(k, [Vector3(0.75, 0, 1.3), Vector3(0.92, 0, 0.85), Vector3(1.1, 0, 0.4), back.lerp(Vector3(1.1, 0, 0.4), 0.5) + Vector3(0.04, 0, 0.03), back], 0.2 + 0.22 * paw)
		Parts.thrown(k, back, 0.6 + 0.5 * paw, 0.25, [[5.5, 1.2, 0.12], [5.95, 0.8, 0.1], [0.3, 1.0, 0.13]])
	# The run: the stones he tore up leaving, flung out at his heels. (A print behind
	# him would stand up over his head on the leaned page; the street has its own.)
	var run: float = p.get("run", 0.0)
	if run > 0.0:
		Parts.thrown(k, Vector3(0, 0, -0.4), 1.1 * run, 0.45, [[2.9, 1.2, 0.13], [3.6, 1.5, 0.16], [4.3, 1.8, 0.17], [5.0, 1.3, 0.13], [5.8, 1.0, 0.11], [0.4, 0.8, 0.1]])
	var bite: float = p.get("bite", 0.0)
	if bite > 0.0:
		var way := (p.axis as Vector3).normalized()
		var tip: Vector3 = (p.right as Vector3) + way * 1.9 * float(p.get("blade", 1.1))
		Parts.heave(k, Vector3(tip.x, 0, tip.z), 0.7 * bite, 0.55 * bite, 0.6 + 0.4 * bite)
	if p.get("drag", 0.0) > 0.0:
		var way := (p.axis as Vector3).normalized()
		var tip: Vector3 = (p.right as Vector3) + way * 1.9 * float(p.get("blade", 1.1))
		var back := Vector3(tip.x, 0, tip.z) + Vector3(1.6, 0, 1.2)
		Parts.smear(k, [back, back.lerp(Vector3(tip.x, 0, tip.z), 0.3) + Vector3(0.1, 0, -0.05), back.lerp(Vector3(tip.x, 0, tip.z), 0.6), back.lerp(Vector3(tip.x, 0, tip.z), 0.85) + Vector3(-0.05, 0, 0.06), Vector3(tip.x, 0, tip.z)], 0.3)


## Half an apron under the belly, soaked; red is there once.
static func _apron(k: Knife, h: Knife.Hide, body: Dictionary) -> void:
	var ahead := h.turn(1.4).z
	var left := h.turn(1.4).x
	var top := h.at(2.45, 0.0, 0.06)
	var low := h.at(0.75, 0.0, 0.10)
	var end := low + Vector3(0, -0.42, 0.05)
	end.y = maxf(end.y, 0.2)
	k.strap(k.pale, [top, h.at(2.0, 0.0, 0.08), h.at(1.4, 0.0, 0.09), low, end], [0.62, 0.86, 0.95, 0.90, 0.86], 0.07, ahead, LINEN)
	for c: Array in [[-0.74, 0.55, 0.12, 0.14], [-0.42, 0.92, 0.17, 0.24], [-0.08, 0.40, 0.12, 0.10], [0.30, 1.15, 0.18, 0.28], [0.70, 0.60, 0.12, 0.12]]:
		var foot := end + left * float(c[0]) + ahead * 0.06
		k.marks.tri(foot - left * float(c[2]), foot + left * float(c[2]), end.lerp(top, float(c[1]) * 0.55) + left * float(c[0]) * 0.9 + ahead * 0.09, INK, foot - ahead)
		k.marks.tri(foot - left * float(c[2]) * 0.8, foot + left * float(c[2]) * 0.9, foot + Vector3(0, -float(c[3]), 0.02) + left * 0.04, INK, foot - ahead)
	var spot := h.at(1.75, 0.16, 0.15)
	k.marks.tri(spot + left * 0.16, spot - left * 0.13 + Vector3(0, 0.06, 0), spot + left * 0.02 + Vector3(0, -0.58, 0), RED, spot - ahead)
	# The steel on his belt.
	k.pale.tube([h.at(1.5, -1.15, 0.12), h.at(0.9, -1.25, 0.16), h.at(0.35, -1.2, 0.22)], [0.10, 0.085, 0.02], BONE, 5)


## The pig's face, tied on: snout, two ears that hang, and his own eyes under it.
static func _head(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.22, 0.42)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	var skull := Knife.Hide.new([mid - face * 0.46, mid - face * 0.18 + up * 0.05, mid + face * 0.22 + up * 0.02, mid + face * 0.62 - up * 0.10, mid + face * 0.88 - up * 0.14],
		[Vector2(0.40, 0.40), Vector2(0.68, 0.62), Vector2(0.62, 0.56), Vector2(0.40, 0.36), Vector2(0.36, 0.33)], 0.0, 2, Callable(), up)
	k.skin(k.dark, skull, 14, INK)
	# The snout's plate, the palest thing on him, and the two holes in it.
	var end := mid + face * 0.94 - up * 0.14
	k.pale.tube([end - face * 0.10, end + face * 0.04], [0.40, 0.36], BONE, 10)
	for s: float in [-1.0, 1.0]:
		Parts.hole(k, end + face * 0.07 + left * s * 0.15 + up * 0.01, face, up, 0.085, 0.14)
		# Ears as broad as hands, folded over at the tip.
		var root := mid + left * s * 0.44 + up * 0.36 - face * 0.02
		var fold := root + left * s * 0.52 + up * 0.30 + face * 0.18
		var tip := root + left * s * 0.88 - up * (0.20 if s > 0.0 else 0.04) + face * 0.46
		k.strap(k.dark, [root - left * s * 0.08, root.lerp(fold, 0.6), fold, tip], [0.28, 0.36, 0.30, 0.03], 0.12, (face * 0.7 + up * 0.8).normalized(), INK)
		k.sliver(root.lerp(fold, 0.2) + face * 0.10 + up * 0.04, fold.lerp(tip, 0.55) + face * 0.08 + up * 0.06, 0.085, (face * 0.7 + up * 0.8).normalized())
		# The cheek, sewn.
		k.sliver(mid + face * 0.34 + left * s * 0.56 - up * 0.04, mid + face * 0.72 + left * s * 0.36 - up * 0.16, 0.055, (left * s + up * 0.4).normalized())
	k.slits(mid + face * 0.42 + up * 0.50, (face * 0.6 + up).normalized(), left, 0.13, 0.30)
	k.sliver(mid - face * 0.05 + up * 0.66 + left * 0.05, mid + face * 0.74 + up * 0.20, 0.06, up)
	# The tag in its ear is his badge.
	var tag := mid + left * 0.98 + up * 0.46 + face * 0.30
	k.marks.gem(tag, (face * 0.6 + up * 0.8).normalized(), 0.17, TRIM)


## A door of a blade: straight back, bellied edge, a hole to hang it by.
static func cleaver(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3, size: float, lies: bool) -> void:
	axis = axis.normalized()
	if not lies:
		edge = Parts.flat_to_page(axis, edge)
	var at := Knife.set_to(grip, axis, edge)
	at.basis = Basis(at.basis.x * size, at.basis.y * size, at.basis.z)
	if lies:
		at = Transform3D(Basis(Vector3(0, 0, 1) * size, axis * size, axis.cross(Vector3(0, 0, 1)).normalized()), grip)
	k.dark.tube([grip - axis * 0.42, grip - axis * 0.34, grip + axis * 0.75], [0.15, 0.11, 0.12], INK, 7)
	var line: Array[Vector2] = [Vector2(-0.34, 0.66), Vector2(0.30, 0.60), Vector2(0.98, 0.72), Vector2(1.10, 1.14), Vector2(0.96, 1.24), Vector2(1.13, 1.38), Vector2(1.10, 1.92), Vector2(0.98, 2.42), Vector2(-0.22, 2.58), Vector2(-0.40, 2.30), Vector2(-0.36, 1.40)]
	k.plate(k.dark, line, at, 0.15, Knife.INK_FAR)
	for side: float in [1.0, -1.0]:
		var z := 0.095 * side
		var face := at.basis.z.normalized() * side
		for run: Array in [[2, 4, 0.30], [5, 7, 0.32]]:
			for i in range(run[0], run[1]):
				var a: Vector2 = line[i]
				var b: Vector2 = line[i + 1]
				var ina := a - Vector2(0.05 if i == run[0] else float(run[2]), 0.0)
				var inb := b - Vector2(0.05 if i + 1 == run[1] else float(run[2]), 0.0)
				k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(inb.x, inb.y, z), at * Vector3(ina.x, ina.y, z), TRIM, at.origin - face * 9.0)
		Parts.hole(k, at * Vector3(-0.10, 2.24, z), face, at.basis.y.normalized(), 0.15, 0.17, BONE)
		k.sliver(at * Vector3(-0.22, 0.80, z), at * Vector3(-0.20, 1.95, z), 0.07, face)
		k.sliver(at * Vector3(0.10, 0.82, z), at * Vector3(0.62, 1.70, z), 0.085, face)
		k.sliver(at * Vector3(0.40, 2.36, z), at * Vector3(0.60, 1.82, z), 0.055, face)
