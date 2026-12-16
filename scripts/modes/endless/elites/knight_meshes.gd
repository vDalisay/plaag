extends RefCounted
## The Knight: a crusader. A great helm with a cross cut in its face, a black
## surcoat with one bone cross pattée on its breast, a kite shield bearing the same
## cross, and a long sword. He swings once, flat, past the edge of his shield, then
## drives its point into the street and braces behind it: the wall.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const INK := Knife.INK
const TRIM := Knife.TRIM
const RIM := 0.11
const SHOWN := ["hold0", "strike", "wall0", "walk0"]
const BUILD := {"hip": 1.52, "lens": [0.58, 0.66, 0.54, 0.26], "skirt": 0.98, "clear": 0.4, "sides": 16, "folds": 1.0,
	"sizes": [Vector2(0.98, 0.82), Vector2(0.64, 0.58), Vector2(0.68, 0.58), Vector2(0.98, 0.76), Vector2(0.92, 0.68), Vector2(0.40, 0.36)],
	"leg": [0.34, 0.36, 0.28, 0.22, 1.42], "arm": [0.98, 0.98], "widths": [0.44, 0.34, 0.30, 0.32, 0.21], "shoulder": [3.9, 0.22], "hand": 0.78, "armcut": 0.07}
## The kite shield, its middle at the origin: round shoulders, a long point. Not
## quite even side to side.
const KITE: Array[Vector2] = [Vector2(-0.66, 0.78), Vector2(-0.50, 1.02), Vector2(-0.18, 1.13), Vector2(0.20, 1.12), Vector2(0.52, 1.00), Vector2(0.69, 0.75),
	Vector2(0.65, 0.30), Vector2(0.50, -0.26), Vector2(0.30, -0.74), Vector2(0.11, -1.12), Vector2(0.0, -1.30), Vector2(-0.12, -1.09), Vector2(-0.33, -0.70),
	Vector2(-0.53, -0.24), Vector2(-0.67, 0.30)]
## The blade from the guard to the point, across and along.
const BLADE: Array[Vector2] = [Vector2(-0.13, 0.30), Vector2(0.13, 0.30), Vector2(0.125, 1.30), Vector2(0.11, 2.20), Vector2(0.0, 2.72), Vector2(-0.10, 2.22), Vector2(-0.12, 1.30)]

## shield: where the shield's middle is; face: where its front looks; roll: how it
## hangs off upright.
const POSES := {
	"idle0": {"bend": [2, 4, 8, 10], "step": 0.2, "right": Vector3(-1.35, 1.75, 0.65), "axis": Vector3(-0.25, 0.95, -0.15), "edge": Vector3(-1, 0, 0), "left": Vector3(0.95, 1.6, 0.95), "shield": Vector3(1.05, 1.62, 1.15), "face": Vector3(0.22, 0.10, 1), "roll": 0.10},
	"idle1": {"bend": [4, 6, 10, 14], "step": 0.2, "bob": -0.05, "right": Vector3(-1.35, 1.70, 0.65), "axis": Vector3(-0.20, 0.96, -0.15), "edge": Vector3(-1, 0, 0), "left": Vector3(0.95, 1.55, 0.95), "shield": Vector3(1.05, 1.58, 1.15), "face": Vector3(0.22, 0.10, 1), "roll": 0.10},
	# He marches: the shield goes first.
	"walk0": {"bend": [8, 10, 12, 8], "sway": [-5, -3, 0, 0], "step": 0.6, "right": Vector3(-1.4, 1.7, 0.35), "axis": Vector3(-0.45, 0.85, -0.3), "edge": Vector3(-1, 0, 0), "left": Vector3(0.85, 1.65, 1.15), "shield": Vector3(0.95, 1.68, 1.4), "face": Vector3(0.16, 0.15, 1), "roll": 0.16},
	"walk1": {"bend": [4, 6, 8, 8], "step": 0.1, "bob": 0.13, "right": Vector3(-1.4, 1.85, 0.5), "axis": Vector3(-0.35, 0.9, -0.2), "edge": Vector3(-1, 0, 0), "left": Vector3(0.85, 1.8, 1.0), "shield": Vector3(1.0, 1.84, 1.25), "face": Vector3(0.20, 0.12, 1), "roll": 0.10},
	"walk2": {"bend": [8, 10, 12, 8], "sway": [5, 3, 0, 0], "step": -0.6, "right": Vector3(-1.35, 1.7, 0.85), "axis": Vector3(-0.25, 0.95, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.95, 1.65, 0.8), "shield": Vector3(1.1, 1.64, 1.05), "face": Vector3(0.26, 0.10, 1), "roll": 0.04},
	"walk3": {"bend": [4, 6, 8, 8], "step": -0.1, "bob": 0.13, "right": Vector3(-1.4, 1.85, 0.6), "axis": Vector3(-0.35, 0.9, -0.2), "edge": Vector3(-1, 0, 0), "left": Vector3(0.85, 1.8, 1.0), "shield": Vector3(1.0, 1.84, 1.25), "face": Vector3(0.20, 0.12, 1), "roll": 0.10},
	# Brace: the shield across in front of him, the sword back over the helm.
	"gather": {"bend": [16, 24, 30, 10], "twist": 20, "sink": 0.28, "step": 0.4, "right": Vector3(-1.2, 1.6, 0.9), "axis": Vector3(-0.7, 0.3, 0.6), "edge": Vector3(-0.6, 0.6, 0.4), "left": Vector3(0.45, 1.5, 1.35), "shield": Vector3(0.4, 1.4, 1.6), "face": Vector3(0, 0.12, 1), "roll": -0.10},
	"hold0": {"bend": [-6, -6, 0, 10], "twist": -34, "sink": 0.14, "step": 0.75, "fore": -0.1, "right": Vector3(-1.55, 3.35, -0.45), "axis": Vector3(-0.85, 0.42, -0.45), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(0.75, 1.6, 1.4), "shield": Vector3(0.75, 1.55, 1.65), "face": Vector3(0.05, 0.20, 1), "roll": 0.06, "blade": 1.04},
	"hold1": {"bend": [-10, -10, -4, 8], "twist": -40, "sink": 0.18, "step": 0.75, "fore": -0.15, "right": Vector3(-1.55, 3.5, -0.6), "axis": Vector3(-0.88, 0.50, -0.35), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(0.75, 1.6, 1.4), "shield": Vector3(0.75, 1.52, 1.68), "face": Vector3(0.05, 0.22, 1), "roll": 0.09, "blade": 1.08},
	# Further back each time, the blade longer, the shield lower: the arc is his.
	"hold2": {"bend": [-14, -14, -8, 6], "twist": -50, "sink": 0.24, "step": 0.85, "fore": -0.2, "right": Vector3(-1.45, 3.65, -0.85), "axis": Vector3(-0.86, 0.46, -0.25), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(0.8, 1.5, 1.45), "shield": Vector3(0.8, 1.42, 1.72), "face": Vector3(0.08, 0.20, 1), "roll": 0.12, "blade": 1.25},
	"hold3": {"bend": [-17, -17, -10, 5], "twist": -55, "sink": 0.27, "step": 0.85, "fore": -0.24, "right": Vector3(-1.4, 3.75, -0.98), "axis": Vector3(-0.84, 0.52, -0.2), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(0.8, 1.46, 1.48), "shield": Vector3(0.8, 1.38, 1.74), "face": Vector3(0.08, 0.20, 1), "roll": 0.14, "blade": 1.32},
	# Once, flat, from one end of the arc to the other.
	"strike": {"bend": [26, 34, 40, 6], "twist": 46, "sink": 0.36, "step": 1.0, "fore": 0.3, "right": Vector3(0.85, 1.95, 2.35), "axis": Vector3(0.90, -0.12, 0.45), "edge": Vector3(0.6, -0.5, -0.5), "left": Vector3(1.35, 1.6, 0.3), "shield": Vector3(1.75, 1.5, 0.3), "face": Vector3(0.9, 0.15, 0.5), "roll": 0.30, "blade": 1.55, "swept": [-1.03, 0.85]},
	"past": {"bend": [18, 26, 34, 8], "twist": 62, "sink": 0.28, "step": 0.9, "fore": 0.15, "right": Vector3(1.6, 1.85, 1.3), "axis": Vector3(0.92, 0.05, -0.4), "edge": Vector3(0.3, -0.4, -0.9), "left": Vector3(1.2, 1.6, 0.1), "shield": Vector3(1.6, 1.5, 0.0), "face": Vector3(0.9, 0.15, 0.4), "roll": 0.24, "blade": 1.3, "swept": [-1.03, 1.03]},
	# The wall: the point into the street, his shoulder to it.
	"plant": {"bend": [24, 34, 40, 4], "sink": 0.48, "step": 0.6, "wide": 0.15, "right": Vector3(-0.75, 1.75, 1.35), "axis": Vector3(-0.25, 0.95, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.45, 1.5, 1.45), "shield": Vector3(0, 1.24, 1.85), "face": Vector3(0, 0.22, 1), "thud": 1.0},
	"wall0": {"bend": [28, 38, 44, 2], "sink": 0.52, "step": 0.7, "wide": 0.15, "right": Vector3(-0.75, 1.75, 1.35), "axis": Vector3(-0.22, 0.96, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.45, 1.5, 1.45), "shield": Vector3(0, 1.26, 1.85), "face": Vector3(0, 0.24, 1), "thud": 0.3},
	"wall1": {"bend": [40, 50, 54, 0], "twist": 8, "sink": 0.62, "step": 0.9, "fore": 0.22, "wide": 0.18, "right": Vector3(-0.75, 1.75, 1.5), "axis": Vector3(-0.22, 0.96, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.45, 1.45, 1.7), "shield": Vector3(0.08, 1.28, 2.25), "face": Vector3(0.05, 0.36, 1), "roll": -0.1, "thud": 0.45},
	"lift": {"bend": [10, 14, 18, 12], "sink": 0.14, "step": 0.4, "right": Vector3(-1.2, 1.7, 0.8), "axis": Vector3(-0.35, 0.9, -0.1), "edge": Vector3(-1, 0, 0), "left": Vector3(0.7, 1.75, 1.2), "shield": Vector3(0.6, 1.75, 1.5), "face": Vector3(0.05, 0.1, 1), "roll": 0.12},
# The thrust, every other turn: the sword drawn back level at his hip behind the
	# shield; lunged down the street on the point; overreached; back behind the shield.
	"thrust_couch": {"bend": [12, 16, 20, 8], "twist": -20, "sink": 0.24, "step": 0.8, "right": Vector3(-1.4, 1.9, -0.6), "axis": Vector3(0.1, 0.02, 1), "edge": Vector3(0, 1, 0), "left": Vector3(0.55, 1.6, 1.35), "shield": Vector3(0.55, 1.6, 1.55), "face": Vector3(0, 0.15, 1), "roll": 0.02, "blade": 1.05},
	"thrust_hold0": {"bend": [18, 22, 26, 8], "twist": -30, "sink": 0.32, "step": 0.95, "fore": -0.1, "right": Vector3(-1.45, 2.0, -1.0), "axis": Vector3(0.12, 0.0, 1), "edge": Vector3(0, 1, 0), "left": Vector3(0.6, 1.5, 1.4), "shield": Vector3(0.6, 1.5, 1.6), "face": Vector3(0, 0.16, 1), "roll": 0.0, "blade": 1.2},
	"thrust_hold1": {"bend": [21, 25, 28, 8], "twist": -34, "sink": 0.36, "step": 0.95, "fore": -0.14, "right": Vector3(-1.45, 2.0, -1.15), "axis": Vector3(0.13, -0.01, 1), "edge": Vector3(0, 1, 0), "left": Vector3(0.62, 1.46, 1.45), "shield": Vector3(0.62, 1.45, 1.66), "face": Vector3(0, 0.18, 1), "roll": -0.03, "blade": 1.3},
	# Two lunges, each thrown down the street on the point, the front knee deep, the
	# blade level and half again as long as it is; between them the blade pulled
	# back and the weight left on the front foot. The streak is where the point went.
	"thrust": {"bend": [40, 46, 50, 12], "twist": 16, "sink": 0.62, "step": 1.95, "fore": 0.95, "right": Vector3(-0.22, 1.72, 2.55), "axis": Vector3(0.03, -0.05, 1), "edge": Vector3(0, 1, 0), "left": Vector3(1.25, 1.95, -0.75), "shield": Vector3(1.45, 1.75, -0.6), "face": Vector3(0.75, 0.1, -0.5), "roll": 0.32, "blade": 1.75,
		"lunge": [Vector3(-0.62, 1.98, -1.10), Vector3(-0.44, 1.84, 0.70), Vector3(-0.26, 1.74, 2.30)]},
	"thrust_recoil": {"bend": [30, 36, 40, 10], "twist": 4, "sink": 0.50, "step": 1.75, "fore": 0.72, "right": Vector3(-0.85, 1.95, 0.55), "axis": Vector3(0.08, 0.02, 1), "edge": Vector3(0, 1, 0), "left": Vector3(1.0, 1.85, 0.1), "shield": Vector3(1.15, 1.7, 0.3), "face": Vector3(0.5, 0.1, 0.4), "roll": 0.22, "blade": 1.3},
	"thrust2": {"bend": [44, 50, 54, 14], "twist": 22, "sink": 0.68, "step": 2.1, "fore": 1.05, "right": Vector3(-0.10, 1.62, 2.75), "axis": Vector3(0.0, -0.10, 1), "edge": Vector3(0, 1, 0), "left": Vector3(1.3, 2.0, -0.85), "shield": Vector3(1.5, 1.8, -0.7), "face": Vector3(0.8, 0.1, -0.55), "roll": 0.36, "blade": 1.85,
		"lunge": [Vector3(-0.70, 2.04, -1.30), Vector3(-0.40, 1.80, 0.80), Vector3(-0.12, 1.64, 2.50)]},
	"thrust_over": {"bend": [42, 50, 54, 14], "twist": 8, "sink": 0.42, "step": 1.5, "fore": 0.7, "right": Vector3(-0.3, 1.5, 2.1), "axis": Vector3(0.05, -0.22, 0.97), "edge": Vector3(0, 1, 0), "left": Vector3(1.3, 1.7, -0.2), "shield": Vector3(1.35, 1.6, -0.15), "face": Vector3(0.8, 0.1, -0.3), "roll": 0.26, "blade": 1.45},
	"thrust_back": {"bend": [8, 12, 16, 10], "twist": -8, "sink": 0.16, "step": 0.55, "right": Vector3(-1.2, 2.0, 0.2), "axis": Vector3(-0.3, 0.9, -0.2), "edge": Vector3(-1, 0, 0), "left": Vector3(0.6, 1.7, 1.3), "shield": Vector3(0.55, 1.6, 1.6), "face": Vector3(0, 0.12, 1), "roll": 0.08, "blade": 1.1},
	"flinch": {"bend": [-14, -18, -8, 6], "twist": 20, "step": -0.5, "fore": -0.2, "right": Vector3(-1.6, 2.2, 0.3), "axis": Vector3(-0.8, 0.55, -0.2), "edge": Vector3(-0.2, 0.9, 0.3), "left": Vector3(1.5, 2.1, 0.6), "shield": Vector3(1.8, 1.95, 0.8), "face": Vector3(0.6, 0.3, 0.8), "roll": 0.35},
	"fall0": {"bend": [-22, -28, -16, 0], "twist": 14, "step": -0.4, "fore": -0.2, "right": Vector3(-1.7, 3.0, -0.2), "left": Vector3(1.7, 3.1, -0.2), "open": 0.1, "shield": Vector3(1.7, 1.55, 1.1), "face": Vector3(0.4, 0.3, 1), "roll": 0.5, "dropped": Vector3(-2.0, 1.8, 0.5), "way": Vector3(-0.6, 0.75, 0.1)},
	"fall1": {"bend": [20, 34, 50, 40], "kneel": true, "right": Vector3(-1.3, 0.8, 1.0), "left": Vector3(1.3, 0.9, 1.0), "open": 0.4, "shield": Vector3(1.9, 0.95, 1.4), "face": Vector3(0.3, 0.75, 0.8), "roll": 0.7, "dropped": Vector3(-1.9, 0.5, 0.9), "way": Vector3(-0.9, 0.4, 0.1)},
	"fall2": {"bend": [76, 94, 98, 92], "kneel": true, "sink": 0.3, "right": Vector3(-1.4, 0.2, 1.9), "left": Vector3(1.3, 0.2, 1.9), "open": 0.1, "shield": Vector3(2.1, 0.3, 1.5), "face": Vector3(0.05, 1, 0.2), "roll": 0.4, "dropped": Vector3(-1.9, 0.15, 1.0), "way": Vector3(-1, 0.0, 0.2)},
	"fall3": {"bend": [86, 98, 100, 96], "kneel": true, "sink": 0.44, "right": Vector3(-1.45, 0.15, 2.0), "left": Vector3(1.35, 0.15, 2.0), "open": 0.0, "shield": Vector3(2.1, 0.16, 1.55), "face": Vector3(0.0, 1, 0.1), "roll": 0.3, "dropped": Vector3(-1.9, 0.12, 1.0), "way": Vector3(-1, 0.0, 0.2)},
}


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	Parts.legs(k, p, BUILD, body)
	_surcoat(k, h)
	_helm(k, body)
	Parts.arms(k, p, BUILD, body, false)
	if p.has("dropped"):
		sword(k, p.dropped, p.way, Vector3(0, 0.3, 1))
	else:
		sword(k, p.right, p.axis, p.edge, float(p.get("blade", 1.0)))
	_shield(k, p)
	if p.has("swept"):
		_swept(k, p.swept)
	if p.has("lunge"):
		_lunge(k, p.lunge)
	return k


## Where the lunge went: a black streak along behind the hilt, nothing at its tail
## and fat at the hand, a bone tear along its top.
static func _lunge(k: Knife, path: Array) -> void:
	var pts := Knife.curve(path, 3)
	var n := pts.size()
	var widths := []
	for i in n:
		widths.append(0.01 + 0.22 * pow(i / float(n - 1), 1.8))
	k.strap(k.dark, pts, widths, 0.06, Parts.EYE, INK)
	k.sliver((pts[2] as Vector3) + Vector3.UP * 0.08, (pts[n - 2] as Vector3) + Vector3.UP * 0.20, 0.05, Parts.EYE)
	k.strap(k.marks, [(pts[1] as Vector3) + Vector3(0.30, -0.36, 0), (pts[int(n * 0.5)] as Vector3) + Vector3(0.26, -0.30, 0), (pts[n - 2] as Vector3) + Vector3(0.18, -0.24, 0)], [0.0, 0.05, 0.08], 0.04, Parts.EYE, INK)


## The arc the blade went round, cut into the street out at its reach: nothing
## where it began, broad where it went fastest, a kink here and there.
static func _swept(k: Knife, span: Array) -> void:
	var path := []
	for i in 9:
		var u := i / 8.0
		var a := lerpf(float(span[0]), float(span[1]), u)
		var r := 3.9 + 0.3 * sin(u * 2.6) + float([0.0, 0.08, -0.05, 0.1, -0.02, 0.06, -0.08, 0.04, 0.0][i])
		path.append(Vector3(sin(a) * r, 0, cos(a) * r - 0.4))
	Parts.smear(k, path, 0.55)


## The surcoat: a hem in strips, a few long folds, the light along the shoulders,
## and the cross pattée on the breast, cut across by the sword belt.
static func _surcoat(k: Knife, h: Knife.Hide) -> void:
	k.rags(k.dark, h, 0.04, [[0.35, 0.24, 0.18], [1.25, 0.26, 0.34], [2.05, 0.22, 0.12], [2.95, 0.25, 0.28], [3.85, 0.26, 0.16], [4.65, 0.24, 0.40], [5.55, 0.22, 0.14]], INK, 0.3)
	for c: Array in [[0.12, 0.62, 1.05, 0.52, 0.09, 0.06], [0.10, -0.42, 0.85, -0.34, 0.075, -0.05], [0.18, 1.30, 1.15, 1.18, 0.10, 0.0], [0.14, -1.25, 0.80, -1.12, 0.07, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5])
	for c: Array in [[4.35, 0.95, 3.75, 1.40, 0.10, 0.08], [4.30, -0.92, 3.80, -1.32, 0.085, -0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.05)
	# The cross: its arms narrow where they meet and broad at their ends, the foot longest.
	var heart := Vector2(3.15, 0.0)
	_bar(k, h, heart, Vector2(4.32, 0.02), [0.075, 0.09, 0.13, 0.17], BONE)
	_bar(k, h, heart, Vector2(1.28, -0.02), [0.075, 0.10, 0.15, 0.20], BONE)
	_bar(k, h, heart, Vector2(3.18, 0.95), [0.075, 0.09, 0.13, 0.17], BONE)
	_bar(k, h, heart, Vector2(3.12, -0.92), [0.075, 0.085, 0.12, 0.16], BONE)
	# The same on his back, smaller, so he is known going away.
	var back := Vector2(3.2, PI)
	_bar(k, h, back, Vector2(4.15, PI + 0.02), [0.065, 0.08, 0.11, 0.14], BONE)
	_bar(k, h, back, Vector2(1.95, PI - 0.03), [0.065, 0.085, 0.12, 0.15], BONE)
	_bar(k, h, back, Vector2(3.24, PI + 0.78), [0.065, 0.08, 0.11, 0.14], BONE)
	_bar(k, h, back, Vector2(3.16, PI - 0.74), [0.065, 0.075, 0.10, 0.13], BONE)
	# The sword belt, slung low across the hip.
	k.pale.tube([h.at(2.0, 1.25, 0.08), h.at(1.85, 0.6, 0.09), h.at(1.72, 0.0, 0.09), h.at(1.58, -0.6, 0.09), h.at(1.45, -1.25, 0.08)], [0.065, 0.07, 0.07, 0.07, 0.065], INK, 5)


## A bar lying on the hide from one place to another (u, a), its half width in
## metres along it: an arm of the cross, not a cut, so it does not taper away.
static func _bar(k: Knife, h: Knife.Hide, from: Vector2, to: Vector2, wide: Array, ink: Color, grow := 0.045) -> void:
	var n := 6
	var last: Array[Vector3] = []
	for i in n + 1:
		var t := i / float(n)
		var at := from.lerp(to, t)
		var ahead := from.lerp(to, minf(1.0, t + 0.08))
		var behind := from.lerp(to, maxf(0.0, t - 0.08))
		var p := h.at(at.x, at.y, grow)
		var along := h.at(ahead.x, ahead.y, grow) - h.at(behind.x, behind.y, grow)
		var out := h.out(at.x, at.y)
		var across := out.cross(along).normalized()
		var v := t * (wide.size() - 1)
		var j := mini(int(v), wide.size() - 2)
		var w := lerpf(float(wide[j]), float(wide[j + 1]), v - j)
		var now: Array[Vector3] = [p - across * w, p + across * w]
		if i:
			k.marks.quad(last[0], now[0], now[1], last[1], ink, p - out)
		last = now


## A great helm: a black pot, its top only just rounded, a cross of straps on its
## face with the sight the black under the arms, breaths on one cheek and the light
## down one side.
static func _helm(k: Knife, body: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.06, 0.34)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	_pot(k.dark, mid, up, face, left, [[-0.42, 0.46, 0.02], [-0.20, 0.55, 0.05], [0.22, 0.55, 0.05], [0.50, 0.54, 0.03], [0.60, 0.49, 0.01], [0.665, 0.36, 0.0]], 12)
	# The strap round the brow and the one down the face: a cross, the sight the
	# black under its arms. Not level, not quite in the middle. It stops short of the
	# helm's edges on either side, or from above it cuts the crown off like a lid.
	var brow: Array[Vector3] = []
	var low: Array[Vector3] = []
	for i in 9:
		var t := i / 8.0
		var turn := lerpf(-0.70, 0.78, t)
		var r := 0.62 + 0.01 * sin(t * 9.0)
		var y := 0.20 + 0.03 * t
		var half := 0.06 * (1.0 - 0.72 * pow(absf(t * 2.0 - 1.0), 2.5))
		var ring := face * (0.05 + r * cos(turn)) + left * (r * sin(turn))
		brow.append(mid + ring + up * (y + half))
		low.append(mid + ring + up * (y - half))
	for i in 8:
		k.marks.quad(brow[i], low[i], low[i + 1], brow[i + 1], BONE, mid)
	var down: Array = [[0.22, 0.625, 0.062], [0.02, 0.625, 0.060], [-0.18, 0.62, 0.056], [-0.34, 0.54, 0.042]]
	for i in down.size() - 1:
		var a: Array = down[i]
		var b: Array = down[i + 1]
		var p := mid + up * float(a[0]) + face * float(a[1]) + left * 0.02
		var q := mid + up * float(b[0]) + face * float(b[1]) + left * 0.02
		k.marks.quad(p - left * float(a[2]), q - left * float(b[2]), q + left * float(b[2]), p + left * float(a[2]), BONE, mid)
	# The breaths, on one cheek.
	for c: Array in [[-0.24, -0.02], [-0.34, -0.11], [-0.23, -0.18]]:
		var turn := float(c[0]) / 0.6
		k.marks.gem(mid + face * (0.05 + 0.61 * cos(turn)) + left * (0.61 * sin(turn)) + up * float(c[1]), (face * cos(turn) + left * sin(turn)).normalized(), 0.05, BONE)
	# The light down the turn of the pot on one side, dying before the neck.
	k.sliver(mid + up * 0.50 + left * 0.46 + face * 0.40, mid - up * 0.22 + left * 0.47 + face * 0.43, 0.085, (left + face).normalized(), BONE, (left + face).normalized() * 0.03)


## The helm's pot, shut at both ends: rings of [height, radius, how far forward]
## round the head's own axes. Not a tube: a near-upright tube takes each ring's
## turn from whichever of up or right lies further from its run, so a pot that
## leans a little has rings turned against each other, and where their faces fold
## the bone rim showed through as a lid.
static func _pot(b: Knife.Block, mid: Vector3, up: Vector3, face: Vector3, left: Vector3, rings: Array, sides: int) -> void:
	var last: Array[Vector3] = []
	var centres: Array[Vector3] = []
	for i in rings.size():
		var at: Array = rings[i]
		var centre: Vector3 = mid + up * float(at[0]) + face * float(at[2])
		var ring: Array[Vector3] = []
		for s in sides:
			var a := TAU * s / sides
			ring.append(centre + (face * cos(a) + left * sin(a)) * float(at[1]))
		if i > 0:
			for s in sides:
				b.quad(last[s], ring[s], ring[(s + 1) % sides], last[(s + 1) % sides], INK, (centre + centres[i - 1]) * 0.5)
		if i == 0 or i == rings.size() - 1:
			var inside: Vector3 = mid + up * (float(rings[1][0]) if i == 0 else float(rings[i - 1][0]))
			for s in sides:
				b.tri(centre, ring[s], ring[(s + 1) % sides], INK, inside)
		centres.append(centre)
		last = ring


## A long sword: a wheel of a pommel, a straight guard, a blade with both its
## edges in the enemy's ink and a fuller down the middle.
static func sword(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3, size := 1.0) -> void:
	axis = axis.normalized()
	edge = Parts.flat_to_page(axis, edge) if absf(axis.y) > 0.05 else axis.cross(Vector3.UP).normalized()
	var at := Knife.set_to(grip, axis, edge)
	var hilt := at
	at.basis = Basis(at.basis.x * minf(size, 1.15), at.basis.y * size, at.basis.z)
	k.dark.tube([grip - axis * 0.40, grip + axis * 0.30], [0.085, 0.085], INK, 6)
	k.dark.tube([grip - axis * 0.53, grip - axis * 0.40], [0.15, 0.15], INK, 8)
	k.dark.tube([grip + axis * 0.32 - edge * 0.50, grip + axis * 0.30, grip + axis * 0.32 + edge * 0.47], [0.09, 0.07, 0.085], INK, 6)
	# The blade grows from the guard, not from the hand.
	at.origin = hilt * Vector3(0, 0.30 * (1.0 - size), 0)
	k.plate(k.dark, BLADE, at, 0.08, INK)
	for side: float in [1.0, -1.0]:
		var z := 0.05 * side
		var face := at.basis.z.normalized() * side
		for s: float in [1.0, -1.0]:
			var a := Vector2(s * 0.126, 0.55)
			var b := Vector2(s * 0.112, 2.16)
			var c := Vector2(s * 0.05, 2.30)
			var d := Vector2(s * 0.058, 0.55)
			k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(c.x, c.y, z), at * Vector3(d.x, d.y, z), TRIM, at.origin - face * 9.0)
		k.sliver(at * Vector3(0.0, 0.50, z), at * Vector3(0.0, 1.95, z), 0.04, face)


## A strip lying flat on a plate (`xf`) from one point to another, its half width
## at each of the points `wide` gives along it, bowed a little.
static func _strip(k: Knife, xf: Transform3D, from: Vector2, to: Vector2, wide: Array, bow: float, z: float, face: Vector3, ink: Color) -> void:
	var along := (to - from).normalized()
	var across := Vector2(-along.y, along.x)
	var last: Array[Vector3] = []
	for i in wide.size():
		var t := i / float(wide.size() - 1)
		var at := from.lerp(to, t) + across * bow * sin(t * PI)
		var w: float = wide[i]
		var now: Array[Vector3] = [xf * Vector3(at.x + across.x * w, at.y + across.y * w, z), xf * Vector3(at.x - across.x * w, at.y - across.y * w, z)]
		if i:
			k.marks.quad(last[0], last[1], now[1], now[0], ink, xf.origin - face * 9.0)
		last = now


## The kite shield: black, the light along its upper edge, the cross throughout on
## its face and the boss where the arms meet. Planted, its point is in the street.
static func _shield(k: Knife, p: Dictionary) -> void:
	var look := (p.face as Vector3).normalized()
	var up := Vector3.UP if absf(look.y) < 0.9 else Vector3(0.2, 0, -1)
	up = (up - look * up.dot(look)).normalized().rotated(look, float(p.get("roll", 0.0)))
	var left := up.cross(look)
	var mid: Vector3 = p.shield
	var xf := Transform3D(Basis(left, up, look), mid)
	k.plate(k.dark, KITE, xf, 0.16, Knife.INK_FAR)
	var z := 0.095
	_strip(k, xf, Vector2(0.01, 1.05), Vector2(-0.01, -1.14), [0.088, 0.080, 0.084, 0.07, 0.035], 0.012, z, look, BONE)
	_strip(k, xf, Vector2(-0.61, 0.40), Vector2(0.63, 0.45), [0.086, 0.078, 0.080, 0.088], -0.01, z, look, BONE)
	k.marks.gem(xf * Vector3(0.0, 0.43, z + 0.03), look, 0.17, TRIM)
	k.sliver(xf * Vector3(-0.60, 0.80, z + 0.01), xf * Vector3(-0.22, 1.08, z + 0.01), 0.06, look)
	# The back: the strap he holds it by.
	k.sliver(xf * Vector3(-0.42, 0.62, -z), xf * Vector3(0.40, 0.18, -z), 0.07, -look)
	if p.get("thud", 0.0) > 0.0:
		var tip := xf * Vector3(0.0, -1.30, 0.0)
		Parts.thrown(k, Vector3(tip.x, 0, tip.z + 0.1), 1.3, 0.2, [[0.1, 1.1, 0.13], [0.9, 0.8, 0.12], [1.7, 0.6, 0.1], [2.4, 1.0, 0.14], [3.1, 1.2, 0.12]])
