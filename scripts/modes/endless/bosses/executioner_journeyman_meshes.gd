extends RefCounted
## The Executioner's Journeyman: the headsman's boy, hooded as his master is but
## not yet bowed into a hill, who carries the block on his left shoulder and a
## short axe in his right hand, and wears a short apron nothing has soaked into
## yet. When he is beaten he goes down on his own block. Right is -X. Vectors are
## metres from his feet, +Z ahead. The director draws him at 0.8 of his master
## (vigilance_director.gd); his drawings fall on his master's beats
## (executioner_meshes.gd).

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const WOOD := Knife.WOOD
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.12
## His master's strokes, drawn again: the true are cut again for each quarter, so
## the flat of the axe is turned to the page.
const AIMED := {"hit": true, "past": true, "stuck0": true, "stuck1": true, "chop": true}
const SHOWN := ["hold", "walk0", "hit", "walk2", "fall3", "rest0", "show", "chop"]

## bend: loin, chest, shoulder, neck, in degrees ahead. grip: his right hand on
## the haft; axis: up the haft; edge: where the cut looks. left: his left hand
## (none: it steadies the block on his shoulder). block: where the block lies when
## it is off his shoulder; flung: it is in the air.
const POSES := {
	"walk0": {"bend": [8, 18, 34, 60], "twist": -8, "step": 0.5, "grip": Vector3(-0.62, 1.95, 0.50), "axis": Vector3(-0.25, 0.72, -0.62), "edge": Vector3(-1, -0.2, 0)},
	"walk1": {"bend": [6, 16, 32, 58], "twist": -3, "step": 0.1, "bob": 0.12, "grip": Vector3(-0.62, 2.05, 0.45), "axis": Vector3(-0.24, 0.74, -0.62), "edge": Vector3(-1, -0.2, 0)},
	"walk2": {"bend": [10, 20, 36, 62], "twist": 8, "step": -0.5, "grip": Vector3(-0.62, 1.92, 0.42), "axis": Vector3(-0.27, 0.70, -0.63), "edge": Vector3(-1, -0.2, 0)},
	"walk3": {"bend": [6, 16, 32, 58], "twist": 3, "step": -0.1, "bob": 0.12, "grip": Vector3(-0.62, 2.05, 0.45), "axis": Vector3(-0.24, 0.74, -0.62), "edge": Vector3(-1, -0.2, 0)},
	# The axe up to be seen; then he leans on it, head down in the stones.
	"show": {"bend": [-14, -12, 0, 40], "step": 0.3, "wide": 0.25, "grip": Vector3(-1.15, 3.35, 0.0), "axis": Vector3(-0.30, 0.92, -0.20), "edge": Vector3(0.9, 0.35, 0.3)},
	"rest0": {"bend": [2, 10, 28, 64], "twist": -8, "step": 0.2, "wide": 0.25, "grip": Vector3(-1.20, 1.30, 0.55), "axis": Vector3(0.0, -1.0, 0.05), "edge": Vector3(-1, 0, 0.2)},
	"rest1": {"bend": [-6, 2, 20, 56], "twist": -8, "step": 0.2, "wide": 0.25, "grip": Vector3(-1.20, 1.36, 0.55), "axis": Vector3(-0.05, -1.0, 0.05), "edge": Vector3(-1, 0, 0.2)},
	"point": {"bend": [4, 16, 34, 70], "twist": -30, "step": 0.4, "grip": Vector3(-1.10, 2.30, 1.40), "axis": Vector3(-0.20, 0.25, 0.95), "edge": Vector3(-0.7, 0.2, 0.7)},
	# The arc: behind his heel, up over him, held.
	"gather": {"bend": [10, 22, 40, 70], "twist": -44, "step": -0.55, "sink": 0.2, "wide": 0.2, "grip": Vector3(-1.35, 1.75, -0.65), "axis": Vector3(-0.75, 0.20, -0.62), "edge": Vector3(-0.5, 0.2, 0.9)},
	"raise": {"bend": [-14, -8, 8, 50], "twist": -52, "step": -0.5, "wide": 0.2, "grip": Vector3(-0.95, 3.10, -0.80), "axis": Vector3(-0.70, 0.55, -0.50), "edge": Vector3(-0.1, 0.7, 0.8)},
	"hold": {"bend": [-18, -12, 4, 46], "twist": -60, "step": -0.5, "wide": 0.2, "grip": Vector3(-0.90, 3.20, -1.00), "axis": Vector3(-0.68, 0.62, -0.55), "edge": Vector3(-0.1, 0.7, 0.8)},
	# And down, into the stone.
	"hit": {"bend": [14, 26, 42, 74], "twist": 40, "step": 0.9, "sink": 0.35, "fore": 0.1, "wide": 0.4, "grip": Vector3(0.55, 1.15, 1.85), "axis": Vector3(0.42, -0.24, 0.88), "edge": Vector3(0.95, 0.0, -0.4), "lodged": true},
	"past": {"bend": [10, 22, 40, 72], "twist": 60, "step": 0.85, "sink": 0.3, "wide": 0.35, "grip": Vector3(1.60, 1.25, 1.10), "axis": Vector3(0.92, -0.20, 0.30), "edge": Vector3(0.15, 0.1, -1)},
	"stuck0": {"bend": [-12, -12, 2, 46], "twist": 10, "step": 0.9, "sink": 0.25, "wide": 0.45, "fore": -0.35, "grip": Vector3(0.85, 1.25, 1.40), "axis": Vector3(0.60, -0.40, 0.70), "edge": Vector3(0.9, -0.3, -0.2), "lodged": true},
	"stuck1": {"bend": [14, 26, 40, 72], "twist": 28, "step": 0.8, "sink": 0.3, "wide": 0.4, "fore": -0.1, "grip": Vector3(0.75, 1.20, 1.55), "axis": Vector3(0.60, -0.40, 0.70), "edge": Vector3(0.9, -0.3, -0.2), "lodged": true},
	# His leap, the block and all.
	"crouch": {"bend": [16, 30, 46, 74], "twist": -22, "step": 0.2, "sink": 0.55, "wide": 0.6, "grip": Vector3(-1.60, 1.50, -0.20), "axis": Vector3(-0.50, 0.80, -0.30), "edge": Vector3(-0.9, 0.2, 0.2)},
	"leap": {"bend": [-18, -16, -2, 40], "twist": -14, "step": 0.7, "air": 1.0, "wide": 0.45, "grip": Vector3(-1.40, 3.80, -0.30), "axis": Vector3(-0.42, 0.88, -0.25), "edge": Vector3(0.6, 0.5, 0.3)},
	"chop": {"bend": [22, 40, 56, 80], "twist": 14, "step": 0.7, "sink": 0.45, "fore": 0.1, "wide": 0.55, "grip": Vector3(-1.10, 0.95, 1.60), "axis": Vector3(-0.26, -0.20, 0.92), "edge": Vector3(-0.9, -0.3, -0.14), "lodged": true},
	"flinch": {"bend": [-16, -20, -6, 24], "twist": 26, "step": -0.55, "fore": -0.2, "grip": Vector3(-1.40, 2.00, 0.30), "axis": Vector3(-0.5, 0.3, -0.8), "edge": Vector3(-0.8, -0.2, 0.4)},
	# Beaten: the block off his shoulder, and his own neck on it.
	"fall0": {"bend": [-26, -30, -18, 6], "twist": 16, "step": -0.4, "fore": -0.2, "right": Vector3(-1.60, 3.00, -0.40), "left": Vector3(1.60, 3.10, -0.30), "open": 0.3, "flung": true},
	"fall1": {"bend": [-8, -10, 16, 64], "kneel": true, "twist": 8, "right": Vector3(-1.50, 1.20, 0.20), "left": Vector3(1.50, 1.00, 0.30), "open": 0.3, "block": Vector3(0.1, 0.27, 1.55)},
	"fall2": {"bend": [58, 80, 88, 94], "kneel": true, "twist": -8, "sink": 0.25, "right": Vector3(-1.40, 0.30, 1.90), "left": Vector3(1.20, 0.30, 2.00), "open": 0.1, "bowed": true},
	"fall3": {"bend": [72, 88, 92, 96], "kneel": true, "twist": -12, "sink": 0.42, "right": Vector3(-1.50, 0.20, 2.10), "left": Vector3(1.30, 0.20, 2.20), "open": 0.0, "bowed": true, "laid": true},
	# Half eaten on his feast (feast.gd): bowed as he fell, his back opened.
	"half_eaten": {"remains": "fall3"},
}


## His master's beats (executioner_meshes.gd), each to the drawing of his own that
## stands for it. He has no Ward, so never wards nor is spent; those are drawn
## anyway, for safety.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % (posmod(beat / 3, 4) if stride > 0.12 else 1), 0.0, 1.0]
		"entrance":
			var name := "walk1" if t < 0.10 else "show" if t < 0.42 else "rest0" if t < 0.52 or beat % 10 < 5 else "rest1"
			return [name, 0.0, 0.5 if t > 0.24 else 1.0]
		"taunt":
			return ["point" if t < 0.6 else "show", 0.0, 0.9]
		"rage":
			return ["gather" if t < 0.2 else "show" if beat % 4 < 2 else "hold", 0.0, 0.8]
		"arc", "dash":
			return ["gather" if t < 0.34 else "raise" if t < 0.46 else ("hold" if beat % 3 else "raise"), 0.0, 1.0]
		"stuck":
			if since < 0.10:
				return ["hit", 0.0, 1.0]
			if since < 0.22:
				return ["past", 0.0, 1.0]
			return ["stuck1" if posmod(beat, 7) < 3 else "stuck0", 0.0, 1.0]
		"block":
			if t < 0.47:
				return ["crouch", 0.0, 1.0]
			var u := clampf((t - 0.47) / 0.53, 0.0, 1.0)
			return ["leap", sin(PI * u) * 2.6, 1.0]
		"land":
			return ["chop" if since < 0.5 or posmod(beat, 9) < 4 else "stuck1", 0.0, 1.0]
		"ward":
			return ["rest%d" % posmod(beat / 4, 2), 0.0, 0.5]
		"exhausted":
			return ["fall1", 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.44 else "fall2" if t < 0.74 else "fall3", 0.0, 0.45]
		"half_eaten":
			return ["half_eaten", 0.0, 0.45]
	return ["walk1" if beat % 12 < 6 else "walk3", 0.0, 1.0]


## Where the Colony bit him, on the hide of his bowed back: [u, a, half along, half
## round, depth] (knife.gd gnaw). The first opens his ribs; the others his flanks.
const BITES := [[3.0, PI, 0.75, 1.0, 0.42], [2.0, PI * 0.5 + 0.5, 0.4, 0.5, 0.55], [2.4, -PI * 0.5 - 0.5, 0.4, 0.5, 0.55]]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	var eye := Vector3(0, 0.59, 0.81).rotated(Vector3.UP, -PI * 0.5 * quarter)
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var air: float = p.get("air", 0.0)
	var sink: float = p.get("sink", 0.0)
	var wide: float = p.get("wide", 0.0)
	var hip := Vector3(0, (0.80 if kneel else 1.35) - sink + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, [0.62, 0.62, 0.42, 0.30], p.bend)
	var twist := deg_to_rad(float(p.get("twist", 0.0)))
	var hem := hip + Vector3(0, -minf(0.70, hip.y - 0.06), -0.08 if not kneel else -0.2)
	var h := Knife.Hide.new([hem] + pts, [Vector2(0.86, 0.78) * (1.1 if kneel else 1.0), Vector2(0.62, 0.56), Vector2(0.74, 0.62), Vector2(0.84, 0.64), Vector2(0.66, 0.54), Vector2(0.34, 0.30)],
		twist, 3, func(u: float, a: float) -> float:
			var low := clampf(1.2 - u, 0.0, 1.0)
			return 1.0 + low * (0.09 * cos(a * 6.0 + 0.6) + 0.05 * cos(a * 4.0 + 2.0)))
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 18 if not gnawed else 22, INK)
	if not kneel:
		k.rags(k.dark, h, 0.0, [[0.3, 0.22, 0.26], [1.1, 0.2, 0.40], [1.9, 0.22, 0.20], [2.8, 0.2, 0.36], [3.6, 0.22, 0.22], [4.4, 0.2, 0.40], [5.3, 0.22, 0.26]], INK, 0.2)
	_legs(k, p, hip, kneel, air, wide)
	# The knife's light down his back, and a little on his front.
	for c: Array in [[1.4, 2.9, 3.5, 2.8, 0.10, 0.10], [1.9, 3.6, 3.7, 3.7, 0.08, -0.10]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[2], c[3]), Vector2(c[0], c[1]), c[4], BONE, c[5])
	for c: Array in [[0.05, 1.2, 0.9, 1.26, 0.09], [0.1, 5.2, 1.0, 5.15, 0.07], [3.9, -1.0, 3.1, -0.8, 0.075]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	if gnawed:
		k.wounds(h, BITES, 3, 0.06)
	_apron(k, h, hip, kneel)
	_hood(k, h, pts, p)
	var held := _block_at(h, pts, p)
	_arms(k, h, p, eye, held)
	_block(k, held)
	return k


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool, air: float, wide: float) -> void:
	var step: float = p.get("step", 0.15)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.32, -0.12, 0.0)
		if kneel:
			var knee := Vector3(s * 0.46, 0.27, hip.z + (0.58 if s > 0.0 else 0.44))
			k.dark.tube([top, knee, knee + Vector3(0, -0.10, 0.04)], [0.32, 0.27, 0.22], INK, 8)
			k.dark.tube([knee + Vector3(0, -0.05, -0.08), Vector3(s * 0.50, 0.18, hip.z - 0.58), Vector3(s * 0.52, 0.14, hip.z - 0.92)], [0.21, 0.18, 0.15], INK, 7)
			continue
		var foot := Vector3(s * (0.40 + wide), 0.13, hip.z * 0.5 + step * s * 0.9)
		if air > 0.0:
			foot = Vector3(s * (0.5 + wide), hip.y - 0.95 + (0.28 if s > 0.0 else 0.0), hip.z - 0.35 + 0.6 * s * step)
		var knee := Knife.joint(top, foot, 0.68, 0.68, Vector3(s * 0.25, 0, 1))
		k.dark.tube([top, knee, knee.lerp(foot, 0.4), foot], [0.32, 0.25, 0.25, 0.18], INK, 8)
		k.dark.tube([foot + Vector3(0, 0.02, -0.20), foot + Vector3(0, 0.03, 0.02), foot + Vector3(s * 0.05, 0.0, 0.32), foot + Vector3(s * 0.08, -0.04, 0.50)], [0.15, 0.20, 0.17, 0.07], INK, 7)
		k.pale.tube([foot + Vector3(0, 0.24, -0.17), foot + Vector3(0, 0.27, 0.19)], [0.04, 0.045], LINEN, 4)


## A short apron of linen, the hem torn, nothing on it yet; his master's badge on
## the belt.
static func _apron(k: Knife, h: Knife.Hide, hip: Vector3, kneel: bool) -> void:
	var top := h.at(1.95, 0.05, 0.08)
	var mid := h.at(1.4, 0.05, 0.10)
	var low := h.at(0.85, 0.05, 0.12)
	var end := low + Vector3(0, -(hip.y - 0.55 if not kneel else 0.4) * 0.6, 0.12)
	end.y = maxf(end.y, 0.22)
	var path := Knife.curve([top, mid, low, end], 2)
	var ahead := h.turn(1.0).z
	k.strap(k.pale, path, [0.15, 0.17, 0.19, 0.21, 0.23, 0.24, 0.25], 0.06, ahead, LINEN)
	var left := ahead.cross(Vector3.UP).normalized() * -1.0
	# One fold down it, cut in black.
	k.sliver(path[2] + left * 0.05 + ahead * 0.05, end + left * 0.09 + ahead * 0.05, 0.05, ahead, INK)
	var fell: Vector3 = (end - path[path.size() - 2]).normalized()
	fell.y = maxf(fell.y, -0.75)
	for c: Array in [[-0.20, 0.08, 0.28], [0.03, 0.06, 0.12], [0.19, 0.08, 0.20]]:
		var at := end + left * float(c[0])
		var tooth := at + fell * float(c[2]) + left * 0.04
		tooth.y = maxf(tooth.y, 0.06)
		k.marks.tri(at - left * float(c[1]) + ahead * 0.05, at + left * float(c[1]) + ahead * 0.05, tooth, INK, at - ahead)
	k.marks.gem(h.at(1.95, -0.62, 0.09), h.out(1.95, -0.62), 0.15, TRIM)


## His master's hood, smaller in the point, on a collar of linen teeth.
static func _hood(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var neck: Vector3 = pts[4]
	var f := h.turn(5.0)
	var along := f.y
	var ahead := f.z
	var droop: float = 0.0 if p.get("kneel", false) else 1.0
	var face := (along * 0.75 - ahead * 0.10 + Vector3.UP * (0.50 * droop)).normalized()
	var up := (Vector3.UP * 1.0 - h.turn(4.0).z * 0.2)
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + face * 0.22 + up * 0.10
	for c: Array in [[-2.3, 0.36, 0.17], [-1.4, 0.48, 0.18], [-0.5, 0.40, 0.17], [0.45, 0.52, 0.18], [1.4, 0.38, 0.17], [2.3, 0.46, 0.18]]:
		var a: float = c[0]
		var dir := (left * sin(a) + up * cos(a)).normalized()
		var across := dir.cross(face).normalized() * float(c[2])
		var root := mid - face * 0.16 + dir * 0.30
		var tip := mid - face * 0.24 + dir * (0.42 + float(c[1]))
		var heart := (root + tip) * 0.5 - face * 0.06
		k.pale.tri(root - across, root + across, tip, LINEN, heart)
		k.pale.tri(root - across, root - face * 0.11, tip, LINEN, heart)
		k.pale.tri(root - face * 0.11, root + across, tip, LINEN, heart)
	var head := Knife.Hide.new([mid - face * 0.30, mid - face * 0.04, mid + face * 0.17 + up * 0.02, mid + face * 0.26 + up * 0.05], [0.38, 0.53, 0.41, 0.17], 0.0, 2, Callable(), up)
	k.skin(k.dark, head, 12, INK)
	k.dark.tube([mid + up * 0.14 + face * 0.08, mid + up * 0.46 + face * 0.0, mid + up * 0.72 - face * 0.10 + left * 0.10, mid + up * 0.86 - face * 0.24 + left * 0.28], [0.44, 0.28, 0.14, 0.02], INK, 9)
	var hole := mid + face * 0.40
	if not p.get("bowed", false):
		for c: Array in [[0.4, 1.3], [4.1, 5.0]]:
			var last := Vector3.INF
			for i in 5:
				var a := lerpf(c[0], c[1], i / 4.0)
				var r := 0.33 if i % 2 else 0.36
				var at := hole - face * 0.10 + left * sin(a) * r * 0.92 + up * cos(a) * r
				if last != Vector3.INF:
					k.marks.quad(last, at, at * 0.78 + (hole - face * 0.04) * 0.22, last * 0.78 + (hole - face * 0.04) * 0.22, BONE, hole - face)
				last = at
	k.dark.gem(hole - face * 0.15, face, 0.25, INK)
	if not p.get("bowed", false):
		k.slits(hole + face * 0.08 + up * 0.05, (face + up * 0.3).normalized(), left, 0.07, 0.28)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, eye: Vector3, held: Transform3D) -> void:
	var frames := h.turn(3.0)
	var shoulders := [h.at(3.15, -PI * 0.5, -0.24), h.at(3.15, PI * 0.5, -0.24)]
	var has_axe: bool = p.has("grip")
	var right: Vector3 = p.get("grip", p.get("right", Vector3.ZERO))
	# His left hand under the block's outer corner, holding it on his shoulder.
	var left: Vector3 = p.get("left", held * Vector3(0.40, -0.24, 0.16))
	var axis: Vector3 = (p.get("axis", Vector3.UP) as Vector3).normalized()
	var edge: Vector3 = p.get("edge", Vector3.RIGHT)
	if absf(edge.y) < 0.85:
		# The flat of it is turned to the page.
		var flat := axis.cross(eye).normalized()
		edge = flat * (1.0 if flat.dot(edge) >= 0.0 else -1.0)
		if p.get("lodged", false):
			edge += Vector3.DOWN * 0.5
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from: Vector3 = shoulders[s]
		var bend := (frames.x * side + Vector3.DOWN * 0.35 - frames.z * 0.5).normalized()
		if p.get("air", 0.0) > 0.0 or to.y > from.y + 0.3:
			bend = (frames.x * side * 1.2 + frames.z * 0.2).normalized()
		if s == 0 and p.get("gnawed", false) and not has_axe:
			# His right arm, out before him, picked to the bone.
			k.picked(from, Knife.joint(from, to, 1.0, 1.0, bend), to, 0.36, 0.07, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, Vector2(1.0, 1.0), bend, [0.40, 0.31, 0.25, 0.29, 0.19], INK, 8)
		var up := (Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y).normalized()
		k.sliver(from.lerp(elbow, 0.15) + up * 0.37, from.lerp(elbow, 0.95) + up * 0.27, 0.075, up, BONE, (elbow - to).normalized() * 0.04)
		k.pale.tube([elbow.lerp(to, 0.84), elbow.lerp(to, 0.94)], [0.22, 0.22], LINEN, 8)
		var way := (to - elbow).normalized()
		if has_axe and s == 0:
			var fingers := axis.cross(way).normalized()
			k.hand(k.dark, to - fingers * 0.11 + way * 0.07, fingers if fingers.length_squared() > 0.1 else Vector3.RIGHT, way, 0.66, 1.0, INK, 0.05, side)
		else:
			k.hand(k.dark, to, way, up, 0.72, float(p.get("open", 0.6)) if s == 0 or p.has("left") else 0.8, INK, 0.5, side)
	if has_axe:
		_axe(k, right, axis, edge, p.get("lodged", false))
	elif p.get("bowed", false) or p.has("block"):
		# Let go of: it lies by him.
		var lies := Vector3(-1.55, 0.10, 0.85) if p.get("laid", false) else Vector3(-1.45, 0.10, 1.25)
		_axe(k, lies, Vector3(0.25, 0.0, 1.0).normalized(), Vector3(-1, 0.25, 0).normalized(), false)
	else:
		_axe(k, Vector3(-1.3, 3.6, -0.7), Vector3(-0.5, 0.6, -0.6).normalized(), Vector3(0.2, 0.9, 0.1).normalized(), false)


## The short axe: a haft as long as his arm and a small head, bearded, its edge in
## the enemy's ink.
static func _axe(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3, lodged: bool) -> void:
	axis = axis.normalized()
	var at := Knife.set_to(grip + axis * 0.95, axis, edge)
	k.dark.tube([grip - axis * 0.30, grip - axis * 0.20, grip, grip + axis * 0.70, grip + axis * 1.12], [0.10, 0.075, 0.07, 0.075, 0.08], INK, 6)
	k.pale.tube([grip - axis * 0.10, grip + axis * 0.02], [0.095, 0.095], LINEN, 6)
	var line := [Vector2(0.04, 0.20), Vector2(0.20, 0.27), Vector2(0.33, 0.45), Vector2(0.42, 0.60), Vector2(0.56, 0.44), Vector2(0.65, 0.22), Vector2(0.68, 0.02),
		Vector2(0.64, -0.22), Vector2(0.56, -0.42), Vector2(0.44, -0.62), Vector2(0.34, -0.40), Vector2(0.20, -0.26), Vector2(0.04, -0.20)]
	k.plate(k.dark, line, at, 0.10, INK)
	k.plate(k.dark, [Vector2(-0.04, 0.16), Vector2(-0.22, 0.12), Vector2(-0.30, 0.0), Vector2(-0.22, -0.12), Vector2(-0.04, -0.16)], at, 0.10, INK)
	k.plate(k.marks, [Vector2(0.48, 0.44), Vector2(0.58, 0.30), Vector2(0.63, 0.06), Vector2(0.60, -0.18), Vector2(0.52, -0.38), Vector2(0.44, -0.50), Vector2(0.40, -0.20), Vector2(0.46, 0.10)], at, 0.13, INK_FAR, INK_FAR)
	for side: float in [1.0, -1.0]:
		var z := 0.07 * side
		var face := at.basis.z.normalized() * side
		k.sliver(at * Vector3(0.60, 0.38, z), at * Vector3(0.63, -0.30, z), 0.07, face, TRIM)
		k.sliver(at * Vector3(0.14, 0.12, z), at * Vector3(0.44, 0.30, z), 0.05, face)
	if lodged:
		var foot := at.origin
		foot.y = 0.0
		for c: Array in [[0.4, 0.6, 0.11], [1.9, 0.4, 0.09], [3.2, 0.7, 0.12], [4.7, 0.45, 0.10]]:
			var dir := Vector3(cos(c[0]), 0, sin(c[0]))
			var across := Vector3(-dir.z, 0, dir.x) * float(c[2])
			k.marks.tri(foot + dir * 0.18 - across + Vector3.UP * 0.05, foot + dir * 0.18 + across + Vector3.UP * 0.05, foot + dir * (0.35 + float(c[1])) + Vector3.UP * 0.05, INK, foot + Vector3.DOWN)


## Where the block is: on his left shoulder, tipped out a little; in the air when
## he is struck down; on the stones before him after.
static func _block_at(h: Knife.Hide, pts: Array, p: Dictionary) -> Transform3D:
	if p.get("flung", false):
		return Transform3D(Basis(Vector3(0.3, 0.2, 1.0).normalized(), 1.1), Vector3(1.5, 3.7, -0.8))
	if p.has("block"):
		return Transform3D(Basis(Vector3.UP, 0.25), p.block)
	if p.get("bowed", false):
		var neck: Vector3 = pts[4]
		return Transform3D(Basis(Vector3.UP, 0.12), Vector3(neck.x, 0.27, neck.z + 0.22))
	var f := h.turn(3.15)
	var ahead := Vector3(f.z.x, 0.0, f.z.z).normalized()
	var across := Vector3.UP.cross(ahead).normalized()
	var on := h.at(3.15, PI * 0.5, 0.0) + across * 0.16 + Vector3.UP * 0.44
	return Transform3D(Basis(across, Vector3.UP, ahead) * Basis(Vector3.BACK, -0.16), on)


## The block: black wood with the hollow cut in its top for a neck, seen end on so
## that hollow is the shape of it, and in the hollow the one stain.
static func _block(k: Knife, xf: Transform3D) -> void:
	var line := [Vector2(-0.40, -0.26), Vector2(0.41, -0.25), Vector2(0.43, 0.19), Vector2(0.37, 0.27), Vector2(0.17, 0.26), Vector2(0.12, 0.15),
		Vector2(0.0, 0.09), Vector2(-0.12, 0.14), Vector2(-0.17, 0.27), Vector2(-0.36, 0.28), Vector2(-0.43, 0.20)]
	k.plate(k.dark, line, xf, 0.60, WOOD, INK)
	var b := xf.basis
	# Its rings, cut on the end that faces the page: broken, and dying out.
	var end := 0.31
	k.sliver(xf * Vector3(-0.30, -0.15, end), xf * Vector3(0.30, -0.13, end), 0.055, b.z)
	k.sliver(xf * Vector3(0.31, -0.08, end), xf * Vector3(0.29, 0.19, end), 0.045, b.z)
	k.sliver(xf * Vector3(-0.30, 0.20, end), xf * Vector3(-0.31, -0.02, end), 0.04, b.z)
	# Down the top where the light falls, and the stain in the hollow.
	k.sliver(xf * Vector3(0.29, 0.285, -0.26), xf * Vector3(0.27, 0.285, 0.26), 0.05, b.y)
	k.marks.tri(xf * Vector3(-0.05, 0.115, 0.30), xf * Vector3(0.06, 0.12, 0.18), xf * Vector3(0.0, 0.105, -0.05), RED, xf.origin)