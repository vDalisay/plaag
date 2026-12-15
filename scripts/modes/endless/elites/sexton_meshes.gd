extends RefCounted
## The Sexton: a long man bent under his own coffin, who puts all of it on the
## spade and then flings the street up over his head.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.105
const SHOWN := ["hold0", "raise", "dig0", "walk0"]
const BUILD := {"hip": 1.55, "lens": [0.66, 0.70, 0.58, 0.42], "skirt": 1.5, "sides": 18, "folds": 1.5,
	"sizes": [Vector2(0.92, 0.86), Vector2(0.60, 0.54), Vector2(0.64, 0.52), Vector2(0.82, 0.62), Vector2(0.70, 0.52), Vector2(0.24, 0.24)],
	"leg": [0.30, 0.28, 0.22, 0.17, 1.4], "arm": [1.12, 1.16], "widths": [0.33, 0.27, 0.22, 0.25, 0.16], "shoulder": [4.0, 0.26], "hand": 0.78, "armcut": 0.06}

const POSES := {
	"idle0": {"bend": [10, 22, 40, 58], "step": 0.15, "right": Vector3(-1.15, 1.75, 0.95), "axis": Vector3(-0.12, 1, 0.05), "left": Vector3(1.0, 1.35, 0.85), "butt": 1.7},
	"idle1": {"bend": [12, 26, 44, 64], "step": 0.15, "right": Vector3(-1.15, 1.68, 0.95), "axis": Vector3(-0.08, 1, 0.05), "left": Vector3(1.0, 1.25, 0.9), "butt": 1.62},
	# The box swings on his back; he walks as if behind somebody.
	"walk0": {"bend": [18, 32, 48, 50], "sway": [-8, -6, 0, 0], "step": 0.55, "right": Vector3(-1.1, 1.75, 0.8), "axis": Vector3(-0.50, 0.80, -0.35), "left": Vector3(1.0, 1.4, 1.1), "butt": 1.0, "box": 0.30},
	"walk1": {"bend": [14, 28, 44, 52], "step": 0.1, "bob": 0.12, "right": Vector3(-1.1, 1.85, 0.8), "axis": Vector3(-0.46, 0.82, -0.35), "left": Vector3(1.0, 1.5, 0.8), "butt": 1.0, "box": 0.14},
	"walk2": {"bend": [18, 32, 48, 50], "sway": [8, 6, 0, 0], "step": -0.55, "right": Vector3(-1.1, 1.75, 0.8), "axis": Vector3(-0.42, 0.84, -0.35), "left": Vector3(1.0, 1.4, 0.4), "butt": 1.0, "box": -0.04},
	"walk3": {"bend": [14, 28, 44, 52], "step": -0.1, "bob": 0.12, "right": Vector3(-1.1, 1.85, 0.8), "axis": Vector3(-0.46, 0.82, -0.35), "left": Vector3(1.0, 1.5, 0.8), "butt": 1.0, "box": 0.14},
	# Up on his toes with the spade over him, point down.
	"gather": {"bend": [2, 6, 18, 60], "twist": -10, "step": 0.2, "right": Vector3(-0.35, 2.75, 1.15), "axis": Vector3(0.10, -0.95, 0.30), "off": -0.75, "left": Vector3(-0.42, 3.45, 0.95), "butt": 0.95},
	"hold0": {"bend": [-12, -12, -2, 56], "step": 0.25, "bob": 0.18, "wide": 0.1, "right": Vector3(-1.25, 3.2, 0.75), "axis": Vector3(0.12, -0.97, 0.22), "off": -0.75, "left": Vector3(-1.34, 3.93, 0.6), "butt": 0.95, "box": -0.1},
	"hold1": {"bend": [-16, -16, -6, 52], "step": 0.25, "bob": 0.22, "wide": 0.1, "right": Vector3(-1.25, 3.35, 0.7), "axis": Vector3(0.04, -0.97, 0.22), "off": -0.75, "left": Vector3(-1.28, 4.08, 0.55), "butt": 0.95, "box": -0.14},
	# Higher on his toes each time, the box swung further over: he means to bring all of it.
	"hold2": {"bend": [-18, -18, -8, 50], "step": 0.25, "bob": 0.30, "wide": 0.1, "right": Vector3(-1.2, 3.55, 0.6), "axis": Vector3(0.0, -0.97, 0.24), "off": -0.75, "left": Vector3(-1.22, 4.3, 0.45), "butt": 0.95, "box": -0.22},
	"hold3": {"bend": [-21, -21, -10, 48], "step": 0.25, "bob": 0.34, "wide": 0.1, "right": Vector3(-1.18, 3.65, 0.55), "axis": Vector3(-0.05, -0.97, 0.22), "off": -0.75, "left": Vector3(-1.18, 4.42, 0.4), "butt": 0.95, "box": -0.28},
	"plant": {"bend": [30, 52, 72, 66], "sink": 0.35, "step": 0.5, "right": Vector3(0.05, 1.45, 1.75), "axis": Vector3(0.10, -0.97, 0.15), "off": -0.7, "left": Vector3(-0.02, 2.12, 1.65), "butt": 0.9, "box": 0.2, "lodged": 0.7},
	# Dig: his whole back goes down on it, twice.
	"dig0": {"bend": [40, 66, 88, 60], "sink": 0.55, "step": 0.7, "fore": 0.1, "right": Vector3(0.0, 1.05, 1.9), "axis": Vector3(0.18, -0.80, 0.55), "off": -0.75, "left": Vector3(-0.15, 1.7, 1.55), "butt": 0.95, "box": 0.28, "lodged": 1.0},
	"dig1": {"bend": [30, 52, 74, 64], "sink": 0.35, "step": 0.7, "right": Vector3(-0.1, 1.2, 1.85), "axis": Vector3(0.22, -0.72, 0.62), "off": -0.75, "left": Vector3(-0.28, 1.8, 1.45), "butt": 0.95, "box": 0.18, "lodged": 1.1},
	# Raise: spade over the shoulder, and what was under the stones with it.
	"raise": {"bend": [-24, -32, -20, 14], "twist": -22, "step": 0.6, "bob": 0.22, "fore": -0.25, "right": Vector3(-1.35, 3.1, 0.1), "axis": Vector3(-0.62, 0.78, -0.2), "left": Vector3(1.75, 4.1, 0.7), "open2": 0.0, "butt": 1.0, "box": -0.34, "clods": 1.0, "agape": true, "pit": 1.0},
	"raise1": {"bend": [-18, -26, -14, 18], "twist": -14, "step": 0.6, "fore": -0.2, "right": Vector3(-1.4, 2.9, 0.2), "axis": Vector3(-0.70, 0.70, -0.1), "left": Vector3(1.75, 3.7, 0.9), "open2": 0.1, "butt": 1.0, "box": -0.24, "clods": 0.55, "agape": true, "pit": 1.0},
	"beckon": {"bend": [6, 16, 34, 56], "twist": 6, "step": 0.4, "right": Vector3(-1.2, 1.9, 0.7), "axis": Vector3(-0.35, 0.9, -0.1), "left": Vector3(1.3, 2.2, 1.6), "open2": 0.2, "butt": 1.2, "box": 0.0, "pit": 0.8},
	# Leaning on the spade, the box pulling him over, his breath gone into the hole.
	"lean0": {"bend": [26, 44, 62, 64], "sink": 0.2, "step": 0.45, "right": Vector3(-0.55, 2.2, 1.35), "axis": Vector3(0.12, -0.97, 0.18), "off": -0.7, "left": Vector3(-0.42, 2.55, 1.3), "butt": 0.9, "box": 0.24, "pit": 0.8},
	"lean1": {"bend": [22, 40, 58, 60], "sink": 0.14, "bob": 0.05, "step": 0.45, "right": Vector3(-0.55, 2.3, 1.35), "axis": Vector3(0.10, -0.97, 0.2), "off": -0.7, "left": Vector3(-0.44, 2.66, 1.28), "butt": 0.9, "box": 0.16, "pit": 0.8},
# The coffin, for a Lead Rat that crowds him: swung off his back and up over his
	# head end-on, brought down flat on the stones ahead, the lid jumped; heaved up again.
	"box_shrug": {"bend": [-6, -4, 6, 40], "step": 0.3, "bob": 0.1, "right": Vector3(-0.6, 3.6, -0.5), "left": Vector3(0.6, 3.5, -0.5), "dropped": Vector3(-1.6, 2.5, 0.5), "way": Vector3(-0.05, -0.99, 0.1), "boxat": Vector3(0, 4.0, -0.75), "boxup": Vector3(0, 0.7, -0.71), "boxface": Vector3(0, 0.71, 0.7)},
	"box_hold0": {"bend": [-14, -12, -4, 30], "step": 0.4, "bob": 0.22, "wide": 0.15, "right": Vector3(-0.55, 4.35, -0.35), "left": Vector3(0.55, 4.3, -0.35), "dropped": Vector3(-1.6, 2.5, 0.5), "way": Vector3(-0.05, -0.99, 0.1), "boxat": Vector3(0, 5.8, -0.6), "boxup": Vector3(0, 0.96, -0.28), "boxface": Vector3(0, 0.28, 0.96)},
	"box_hold1": {"bend": [-18, -16, -6, 28], "step": 0.4, "bob": 0.28, "wide": 0.15, "right": Vector3(-0.55, 4.45, -0.45), "left": Vector3(0.55, 4.4, -0.45), "dropped": Vector3(-1.6, 2.5, 0.5), "way": Vector3(-0.05, -0.99, 0.1), "boxat": Vector3(0, 5.85, -0.85), "boxup": Vector3(0, 0.92, -0.4), "boxface": Vector3(0, 0.4, 0.92)},
	"box_slam": {"bend": [52, 74, 88, 62], "sink": 0.42, "step": 0.8, "fore": 0.3, "right": Vector3(-0.6, 0.85, 1.15), "left": Vector3(0.6, 0.85, 1.15), "dropped": Vector3(-1.6, 2.5, 0.5), "way": Vector3(-0.05, -0.99, 0.1), "boxat": Vector3(0, 0.34, 2.75), "boxup": Vector3(0, 0, -1), "boxface": Vector3(0, 1, 0), "lid": 1.0, "slam": 1.0, "agape": true},
	"box_lid": {"bend": [44, 66, 80, 62], "sink": 0.36, "step": 0.75, "fore": 0.25, "right": Vector3(-0.6, 0.95, 1.2), "left": Vector3(0.6, 0.95, 1.2), "dropped": Vector3(-1.6, 2.5, 0.5), "way": Vector3(-0.05, -0.99, 0.1), "boxat": Vector3(0, 0.34, 2.75), "boxup": Vector3(0, 0, -1), "boxface": Vector3(0, 1, 0), "lid": 0.2, "slam": 0.5},
	"box_hoist0": {"bend": [40, 60, 74, 58], "sink": 0.3, "step": 0.7, "fore": 0.2, "right": Vector3(-0.55, 1.9, 0.75), "left": Vector3(0.55, 1.9, 0.75), "dropped": Vector3(-1.6, 2.5, 0.5), "way": Vector3(-0.05, -0.99, 0.1), "boxat": Vector3(0, 1.3, 2.05), "boxup": Vector3(0, 0.6, -0.8), "boxface": Vector3(0, 0.8, 0.6), "slam": 0.3},
	"box_hoist1": {"bend": [14, 28, 44, 54], "step": 0.55, "bob": 0.08, "right": Vector3(-0.55, 3.1, 0.35), "left": Vector3(0.55, 3.1, 0.35), "dropped": Vector3(-1.6, 2.5, 0.5), "way": Vector3(-0.05, -0.99, 0.1), "boxat": Vector3(0, 2.15, 1.15), "boxup": Vector3(0, 0.85, -0.53), "boxface": Vector3(0, 0.53, 0.85), "slam": 0.3},
	"flinch": {"bend": [-16, -20, -8, 20], "twist": 20, "step": -0.4, "fore": -0.2, "right": Vector3(-1.5, 2.2, 0.6), "axis": Vector3(-0.6, 0.75, -0.1), "left": Vector3(1.6, 2.8, 0.3), "open2": 0.2, "butt": 1.0, "box": -0.3},
	"fall0": {"bend": [-26, -32, -20, 0], "twist": 14, "step": -0.4, "fore": -0.2, "right": Vector3(-1.6, 3.1, -0.2), "left": Vector3(1.7, 3.2, -0.2), "open": 0.1, "box": -0.4, "dropped": Vector3(-2.0, 2.2, 0.5), "way": Vector3(-0.5, 0.8, 0.1)},
	"fall1": {"bend": [30, 56, 80, 70], "kneel": true, "right": Vector3(-1.3, 0.6, 1.1), "left": Vector3(1.2, 0.7, 1.2), "open": 0.3, "box": 0.35, "dropped": Vector3(-1.9, 1.0, 0.7), "way": Vector3(-0.55, 0.75, 0.2)},
	"fall2": {"bend": [78, 98, 102, 96], "kneel": true, "sink": 0.28, "right": Vector3(-1.3, 0.2, 2.0), "left": Vector3(1.2, 0.2, 2.1), "open": 0.1, "box": 0.25, "dropped": Vector3(-1.8, 0.4, 0.9), "way": Vector3(-0.9, 0.35, 0.3)},
	# The box comes down on him and is shut.
	"fall3": {"bend": [86, 100, 102, 98], "kneel": true, "sink": 0.42, "right": Vector3(-1.35, 0.15, 2.1), "left": Vector3(1.25, 0.15, 2.2), "open": 0.0, "box": 0.5, "drop": 0.35, "dropped": Vector3(-1.8, 0.14, 0.9), "way": Vector3(-0.95, 0.0, 0.4)},
}


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	if body["kneel"]:
		Parts.legs(k, p, BUILD, body)
	else:
		k.rags(k.dark, h, 0.04, [[0.4, 0.2, 0.22], [1.2, 0.22, 0.34], [2.0, 0.2, 0.18], [2.9, 0.22, 0.4], [3.7, 0.2, 0.2], [4.5, 0.22, 0.36], [5.3, 0.2, 0.24], [5.95, 0.18, 0.14]], INK, 0.3)
		for s: float in [-1.0, 1.0]:
			var foot := Vector3(s * (0.36 + float(p.get("wide", 0.0))), 0.14, float(p.get("step", 0.0)) * s * 0.8 + 0.25)
			k.dark.tube([foot + Vector3(0, 0.1, -0.3), foot, foot + Vector3(s * 0.08, -0.02, 0.45), foot + Vector3(s * 0.12, -0.06, 0.66)], [0.16, 0.2, 0.17, 0.06], INK, 7)
	# The long folds of the coat, and the light on his shoulder blades.
	for c: Array in [[0.05, 1.05, 1.6, 0.9, 0.11], [0.1, 5.35, 1.8, 5.6, 0.10], [0.1, 1.9, 1.1, 1.85, 0.08], [0.05, 4.35, 1.3, 4.45, 0.09], [0.1, 0.25, 0.8, 0.2, 0.06], [3.5, 0.85, 2.3, 0.5, 0.075], [3.5, -0.9, 2.6, -0.55, 0.065], [3.8, 2.3, 2.4, 2.0, 0.09], [3.8, 4.0, 2.5, 4.3, 0.08]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_coffin(k, body, p)
	_head(k, body, p)
	Parts.arms(k, p, BUILD, body)
	if p.has("dropped"):
		spade(k, p.dropped, p.way, 0.9, false)
	else:
		spade(k, p.right, p.axis, float(p.butt), true)
	if p.has("lodged"):
		Parts.thrown(k, Vector3(0.2, 0, 2.3), float(p.lodged), 0.35, [[0.4, 0.8, 0.16], [1.5, 1.1, 0.2], [2.7, 0.6, 0.13], [3.9, 0.9, 0.18], [5.2, 0.7, 0.14]])
	if p.has("clods"):
		_clods(k, float(p.clods))
	if p.has("pit"):
		_pit(k, float(p.pit))
	var slam: float = p.get("slam", 0.0)
	if slam > 0.0:
		# Where it came down: the setts heaved out from under it, the dirt jumped.
		Parts.heave(k, Vector3(0, 0, 2.75), 1.25 * slam, 1.9 * slam, 0.6 + 0.4 * slam)
		if slam >= 1.0:
			Parts.thrown(k, Vector3(0, 0, 2.75), 1.0, 0.35, [[0.5, 1.4, 0.15], [1.6, 1.1, 0.17], [2.5, 1.6, 0.13], [3.6, 1.2, 0.16], [4.6, 1.5, 0.14], [5.6, 0.9, 0.12]])
	return k


## The hole he took it out of: torn black in the stones ahead of him, the setts
## round it heaved.
static func _pit(k: Knife, size: float) -> void:
	var at := Vector3(0.25, 0.07, 2.5)
	Parts.hole(k, at, Vector3.UP, Vector3.BACK, 0.95 * size, 0.62 * size)
	Parts.heave(k, Vector3(at.x, 0, at.z), 1.05 * size, 0.72 * size, 0.7)


## Six boards and a cross. `box` is how far it has swung on his back; off it, `boxat`
## is its middle, `boxup` its length (head end) and `boxface` the way its lid looks.
## `lid`: how far the lid has jumped off it.
static func _coffin(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var h: Knife.Hide = body["h"]
	var f := h.turn(2.6)
	var b := f * Basis(Vector3.BACK, float(p.get("box", 0.1)) + 0.16) * Basis(Vector3.RIGHT, -0.10)
	var mid := h.at(2.6, PI, 0.0) - f.z * 0.34 + f.y * 0.48 + Vector3.DOWN * float(p.get("drop", 0.0))
	var off_back := p.has("boxat")
	if off_back:
		var up: Vector3 = (p.boxup as Vector3).normalized()
		var face: Vector3 = (p.boxface as Vector3).normalized()
		b = Basis(up.cross(face).normalized(), up, face)
		mid = p.boxat
	var xf := Transform3D(b, mid)
	var line: Array[Vector2] = [Vector2(-0.44, -1.62), Vector2(0.40, -1.66), Vector2(0.66, -0.2), Vector2(0.86, 0.78), Vector2(0.50, 1.66), Vector2(-0.42, 1.70), Vector2(-0.84, 0.82), Vector2(-0.66, -0.2)]
	k.plate(k.dark, line, xf, 0.62, Knife.INK_FAR)
	# The lid's lip stands proud, and its boards do not meet.
	for side: float in [1.0, -1.0]:
		var z := 0.34 * side
		var face := b.z * side
		for c: Array in [[-0.40, -1.35, -0.56, 0.55, 0.075], [0.06, -1.45, 0.02, 0.30, 0.055], [0.44, -1.1, 0.60, 0.65, 0.085], [-0.02, 0.72, -0.04, 1.5, 0.10], [-0.36, 1.12, 0.34, 1.10, 0.085]]:
			k.sliver(xf * Vector3(c[0], c[1], z), xf * Vector3(c[2], c[3], z), c[4], face, TRIM if float(c[0]) == 0.44 else BONE)
	for s: float in [-1.0, 1.0]:
		k.sliver(xf * Vector3(s * 0.88, 0.70, -0.16), xf * Vector3(s * 0.66, -0.9, 0.04), 0.06, b.x * s)
	k.sliver(xf * Vector3(-0.34, 1.72, 0.0), xf * Vector3(0.36, 1.69, 0.04), 0.08, b.y)
	var lid: float = p.get("lid", 0.0)
	if lid > 0.0:
		# The lid jumped: one end up off the box, the dark of it showing.
		var lb := b * Basis(Vector3.RIGHT, -0.22 * lid)
		var lxf := Transform3D(lb, mid + b.z * (0.36 + 0.3 * lid) + b.y * 0.12 * lid)
		k.plate(k.dark, [Vector2(-0.46, -1.6), Vector2(0.42, -1.64), Vector2(0.88, 0.8), Vector2(0.52, 1.7), Vector2(-0.44, 1.72), Vector2(-0.86, 0.84)], lxf, 0.1, INK)
		k.sliver(lxf * Vector3(-0.6, -1.0, 0.06), lxf * Vector3(-0.3, 1.3, 0.06), 0.07, lb.z, BONE, Vector3(0.12, 0, 0))
	# Ropes over the shoulders, the pale thing on his chest.
	if not body["kneel"] and not off_back:
		for s: float in [-1.0, 1.0]:
			k.whip(k.pale, [mid + b * Vector3(s * 0.4, 0.5, 0.3), h.at(4.05, s * 0.85, 0.09), h.at(3.2, s * 0.55, 0.09), h.at(2.4, s * 0.35 + 0.1, 0.07)], 0.085, 0.06, LINEN, 4)


## Bald as what he buries, with a fringe of wet hair.
static func _head(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.24, 0.95)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	var gape: float = 0.22 if p.get("agape", false) else 0.0
	k.pale.tube([mid - up * (0.46 + gape), mid - up * 0.24 + face * 0.06, mid + up * 0.04 + face * 0.04, mid + up * 0.30, mid + up * 0.47 - face * 0.05, mid + up * 0.52 - face * 0.06], [0.14, 0.27, 0.36, 0.38, 0.22, 0.03], BONE, 11)
	var front := mid + face * 0.37
	Parts.hole(k, front + left * 0.15 + up * 0.04 + face * 0.02, face, up, 0.12, 0.15)
	Parts.hole(k, front - left * 0.16 + up * 0.02 + face * 0.02, face, up, 0.11, 0.12)
	k.marks.tri(front + left * 0.05 - up * 0.10 + face * 0.02, front - left * 0.06 - up * 0.10 + face * 0.02, front - up * 0.24, INK, mid)
	if gape > 0.0:
		Parts.hole(k, mid - up * 0.40 + face * 0.30, (face - up * 0.2).normalized(), up, 0.12, 0.2)
	else:
		k.sliver(mid - up * 0.32 + face * 0.28 + left * 0.17, mid - up * 0.36 + face * 0.27 - left * 0.16, 0.035, face, INK)
	# The hair hangs from ear to ear round the back.
	for c: Array in [[1.25, 0.62, 0.17], [1.75, 0.80, 0.2], [2.4, 0.70, 0.22], [3.1, 0.86, 0.24], [3.8, 0.72, 0.22], [4.4, 0.84, 0.2], [4.95, 0.56, 0.17]]:
		var dir := face * cos(c[0]) + left * sin(c[0])
		var root := mid + dir * 0.36 + up * 0.14
		k.strap(k.dark, [root, root + dir * 0.14 - up * 0.2, root + dir * 0.16 - up * float(c[1])], [0.16, float(c[2]), 0.03], 0.1, dir, INK)
	k.sliver(mid + up * 0.42 + face * 0.1 + left * 0.12, mid + up * 0.16 + face * 0.34 + left * 0.24, 0.03, (up + face).normalized(), INK)


static func spade(k: Knife, grip: Vector3, axis: Vector3, butt: float, held: bool) -> void:
	axis = axis.normalized()
	var edge := Parts.flat_to_page(axis, Vector3(1, 0, 0.3))
	if not held and axis.y < 0.1:
		edge = axis.cross(Vector3.UP).normalized()
	var foot := grip + axis * 1.15
	k.dark.tube([grip - axis * butt, grip, foot + axis * 0.3], [0.11, 0.105, 0.12], INK, 6)
	var top := grip - axis * butt
	k.dark.tube([top - edge * 0.30, top + edge * 0.30], [0.12, 0.12], INK, 6)
	var at := Knife.set_to(foot, axis, edge)
	var line: Array[Vector2] = [Vector2(-0.14, -0.06), Vector2(0.14, -0.06), Vector2(0.54, 0.06), Vector2(0.58, 0.72), Vector2(0.36, 1.16), Vector2(0.04, 1.36), Vector2(-0.34, 1.14), Vector2(-0.56, 0.74), Vector2(-0.52, 0.04)]
	k.plate(k.dark, line, at, 0.14, INK)
	for side: float in [1.0, -1.0]:
		var z := 0.09 * side
		var face := at.basis.z * side
		for i in [3, 4, 5, 6]:
			var a: Vector2 = line[i]
			var b: Vector2 = line[i + 1]
			var mid := Vector2(0.0, 0.42)
			k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(lerpf(b.x, mid.x, 0.27), lerpf(b.y, mid.y, 0.27), z), at * Vector3(lerpf(a.x, mid.x, 0.27), lerpf(a.y, mid.y, 0.27), z), TRIM, at.origin - face * 9.0)
		k.sliver(at * Vector3(-0.30, 0.14, z), at * Vector3(-0.24, 0.80, z), 0.075, face)
		k.sliver(at * Vector3(0.04, 0.08, z), at * Vector3(0.02, 0.66, z), 0.055, face)


## The street, over his shoulder, with something in it.
static func _clods(k: Knife, size: float) -> void:
	# Torn lumps, none of them round, each with the dirt it sheds behind it.
	for c: Array in [[-2.5, 3.4, 1.4, 0.62, 0.4], [0.85, 2.6, 2.9, 0.78, -0.7], [2.5, 1.7, 2.2, 0.44, 1.1], [-1.1, 1.2, 3.2, 0.40, -1.4], [2.9, 3.8, 0.9, 0.30, 2.0], [-0.4, 4.3, 1.7, 0.22, 0.2]]:
		var mid := Vector3(float(c[0]) * (0.75 + 0.25 * size), float(c[1]) * (0.5 + 0.5 * size), c[2])
		var r: float = float(c[3]) * (0.7 + 0.3 * size)
		var d := Vector3(cos(c[4]), sin(c[4]) * 0.6, 0.3).normalized()
		var n := d.cross(Vector3(0, 0.59, 0.81)).normalized()
		k.dark.tube([mid - d * r * 0.95 + n * r * 0.1, mid - d * r * 0.3 + n * r * 0.25, mid + d * r * 0.35 - n * r * 0.1, mid + d * r * 0.9 + n * r * 0.15], [r * 0.3, r * 0.92, r * 0.62, r * 0.18], INK, 5)
		k.sliver(mid + Vector3(-r * 0.5, r * 0.75, r * 0.5), mid + Vector3(r * 0.35, r * 0.95, r * 0.2), r * 0.12, Vector3(0, 0.8, 0.6))
		var fall := Vector3(-mid.x * 0.08, -1.0, -0.15).normalized()
		k.marks.tri(mid + n * r * 0.4, mid - n * r * 0.4, mid - fall * r * (1.6 + 1.2 * (1.0 - size)), INK, mid + Vector3(0, 0, -1))
	# A thighbone went up with it.
	var bone := Vector3(0.9, 3.5 * (0.6 + 0.4 * size), 1.6)
	k.pale.tube([bone - Vector3(0.36, 0.16, 0), bone - Vector3(0.2, 0.1, 0), bone + Vector3(0.2, 0.1, 0), bone + Vector3(0.36, 0.18, 0)], [0.14, 0.07, 0.07, 0.15], BONE, 6)
