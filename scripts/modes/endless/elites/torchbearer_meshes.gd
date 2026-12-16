extends RefCounted
## The Torchbearer: a penitent bristling with his own firewood, who sweeps a
## burning basket along the stones as a man scythes. The sticks are his outline.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.085
const SHOWN := ["hold0", "sweep", "run0", "walk0"]
const BUILD := {"hip": 1.42, "lens": [0.60, 0.62, 0.50, 0.36], "skirt": 1.36, "sides": 18, "folds": 1.5,
	"sizes": [Vector2(1.04, 0.96), Vector2(0.64, 0.58), Vector2(0.62, 0.52), Vector2(0.80, 0.62), Vector2(0.66, 0.52), Vector2(0.28, 0.28)],
	"leg": [0.3, 0.28, 0.22, 0.17, 1.3], "arm": [1.02, 1.08], "widths": [0.36, 0.30, 0.24, 0.28, 0.17], "shoulder": [3.9, 0.25], "hand": 0.78, "armcut": 0.065}

## axis: from his right hand to the fire. fire: [size, drawing 0-2].
const POSES := {
	"idle0": {"bend": [10, 20, 34, 44], "right": Vector3(-1.25, 2.45, 0.7), "axis": Vector3(-0.34, 0.94, 0.0), "left": Vector3(0.95, 1.5, 0.9), "fire": [1.0, 0]},
	"idle1": {"bend": [12, 24, 38, 48], "right": Vector3(-1.25, 2.38, 0.7), "axis": Vector3(-0.30, 0.95, 0.0), "left": Vector3(0.95, 1.42, 0.95), "fire": [1.05, 1]},
	"walk0": {"bend": [20, 32, 44, 34], "sway": [-8, -5, 0, 0], "hemz": -0.3, "right": Vector3(-1.25, 2.55, 0.75), "axis": Vector3(-0.42, 0.90, 0.0), "left": Vector3(0.9, 1.4, 1.0), "fire": [1.0, 0], "step": 0.5},
	"walk1": {"bend": [14, 26, 38, 36], "bob": 0.12, "right": Vector3(-1.25, 2.75, 0.6), "axis": Vector3(-0.32, 0.94, 0.0), "left": Vector3(0.9, 1.5, 0.8), "fire": [1.05, 1], "step": 0.1},
	"walk2": {"bend": [20, 32, 44, 34], "sway": [8, 5, 0, 0], "hemz": 0.15, "right": Vector3(-1.2, 2.55, 0.75), "axis": Vector3(-0.24, 0.96, 0.0), "left": Vector3(0.95, 1.4, 0.5), "fire": [0.95, 2], "step": -0.5},
	"walk3": {"bend": [14, 26, 38, 36], "bob": 0.12, "right": Vector3(-1.25, 2.75, 0.6), "axis": Vector3(-0.32, 0.94, 0.0), "left": Vector3(0.9, 1.5, 0.8), "fire": [1.05, 1], "step": -0.1},
	# The fire goes down behind him until he is bent double over nothing.
	"gather": {"bend": [10, 12, 18, 30], "twist": -30, "step": 0.3, "right": Vector3(-1.45, 2.1, 0.1), "axis": Vector3(-0.85, 0.45, -0.3), "off": 0.7, "left": Vector3(-0.85, 1.8, 0.35), "fire": [1.0, 2]},
	"hold0": {"bend": [30, 48, 62, 30], "twist": -58, "sink": 0.30, "step": 0.7, "fore": 0.1, "right": Vector3(-1.75, 1.15, -0.2), "axis": Vector3(-0.95, -0.20, -0.22), "off": -0.8, "left": Vector3(-0.95, 1.3, 0.1), "fire": [1.15, 0]},
	"hold1": {"bend": [34, 52, 66, 28], "twist": -66, "sink": 0.36, "step": 0.7, "fore": 0.1, "right": Vector3(-1.8, 1.05, -0.35), "axis": Vector3(-0.94, -0.18, -0.30), "off": -0.8, "left": Vector3(-1.0, 1.22, 0.0), "fire": [1.25, 1]},
	# Lower and further round, and the fire feeding on the wait.
	"hold2": {"bend": [38, 56, 70, 26], "twist": -74, "sink": 0.42, "step": 0.8, "fore": 0.12, "right": Vector3(-1.85, 0.95, -0.55), "axis": Vector3(-0.92, -0.16, -0.36), "off": -0.8, "left": Vector3(-1.05, 1.15, -0.1), "fire": [1.45, 2]},
	"hold3": {"bend": [41, 59, 72, 25], "twist": -80, "sink": 0.46, "step": 0.8, "fore": 0.12, "right": Vector3(-1.82, 0.9, -0.68), "axis": Vector3(-0.9, -0.15, -0.42), "off": -0.8, "left": Vector3(-1.08, 1.1, -0.18), "fire": [1.6, 0]},
	# And the whole of it round, flat along the paving.
	"sweep": {"bend": [54, 72, 82, 8], "twist": 50, "sink": 0.44, "step": 1.1, "fore": 0.45, "right": Vector3(1.3, 0.95, 2.45), "axis": Vector3(0.9, -0.14, 0.42), "off": -0.8, "left": Vector3(0.45, 1.1, 2.05), "fire": [2.0, 2], "wake": 1.3, "swept": 1.0},
	"run0": {"bend": [46, 60, 66, 12], "twist": 24, "sink": 0.26, "step": 0.9, "fore": 0.3, "right": Vector3(0.15, 1.15, 2.45), "axis": Vector3(0.30, -0.22, 0.92), "off": -0.8, "left": Vector3(-0.1, 1.35, 1.75), "fire": [1.4, 0], "wake": 0.9, "swept": 0.7},
	"run1": {"bend": [42, 56, 62, 16], "twist": -14, "sink": 0.14, "bob": 0.1, "step": -0.9, "fore": 0.25, "right": Vector3(-0.85, 1.2, 2.2), "axis": Vector3(-0.62, -0.20, 0.75), "off": -0.8, "left": Vector3(-0.35, 1.38, 1.65), "fire": [1.35, 1], "wake": 0.8, "swept": 0.7},
	"stoke0": {"bend": [-8, -10, -2, 14], "step": 0.4, "right": Vector3(-1.15, 3.2, 0.6), "axis": Vector3(-0.30, 0.95, 0.0), "left": Vector3(1.6, 2.9, 0.8), "open2": 0.1, "fire": [1.45, 0]},
	"stoke1": {"bend": [-4, -4, 2, 18], "step": 0.4, "right": Vector3(-1.1, 3.0, 0.7), "axis": Vector3(-0.18, 0.98, 0.0), "left": Vector3(1.6, 2.6, 0.95), "open2": 0.2, "fire": [1.3, 2]},
	"sag0": {"bend": [22, 36, 52, 52], "sink": 0.14, "right": Vector3(-1.0, 1.35, 1.25), "axis": Vector3(-0.55, 0.65, 0.5), "left": Vector3(0.95, 1.15, 1.15), "fire": [0.65, 1]},
	"sag1": {"bend": [16, 28, 44, 50], "sink": 0.06, "right": Vector3(-1.1, 1.6, 1.05), "axis": Vector3(-0.38, 0.88, 0.2), "left": Vector3(0.95, 1.3, 1.0), "fire": [0.8, 2]},
# The hurl, at a Lead Rat that keeps off: a stick pulled out of his bundle, lit at
	# the basket, drawn back burning over his head, thrown; he watches it land.
	"throw_pull": {"bend": [2, 6, 12, 30], "twist": 24, "step": 0.3, "right": Vector3(-1.2, 2.2, 0.7), "axis": Vector3(-0.3, 0.95, 0.05), "left": Vector3(0.55, 3.75, -0.55), "fire": [1.0, 1], "stick": [Vector3(0.1, 0.9, -0.4), 0.0, 0]},
	"throw_light": {"bend": [14, 20, 26, 26], "twist": -10, "step": 0.45, "right": Vector3(-1.1, 1.9, 0.9), "axis": Vector3(0.15, 0.95, 0.25), "left": Vector3(0.1, 2.9, 1.0), "fire": [1.2, 2], "stick": [Vector3(-0.66, 0.66, 0.36), 0.45, 1]},
	"throw_hold0": {"bend": [-14, -18, -10, 10], "twist": 40, "step": 0.75, "fore": -0.15, "right": Vector3(-1.3, 1.7, 1.0), "axis": Vector3(-0.2, 0.95, 0.15), "left": Vector3(1.2, 3.6, -1.0), "open2": 0.1, "fire": [1.0, 0], "stick": [Vector3(0.25, 0.75, -0.6), 0.8, 0]},
	"throw_hold1": {"bend": [-18, -22, -12, 8], "twist": 46, "step": 0.75, "fore": -0.2, "right": Vector3(-1.3, 1.65, 1.05), "axis": Vector3(-0.2, 0.95, 0.15), "left": Vector3(1.25, 3.5, -1.2), "open2": 0.0, "fire": [1.0, 1], "stick": [Vector3(0.3, 0.6, -0.74), 0.95, 2]},
	"throw": {"bend": [32, 42, 48, 20], "twist": -30, "step": 1.05, "fore": 0.35, "right": Vector3(-1.4, 1.5, 0.4), "axis": Vector3(-0.35, 0.92, -0.1), "left": Vector3(-0.2, 2.5, 1.75), "open2": 0.2, "fire": [1.0, 2]},
	"throw_after": {"bend": [10, 16, 24, 32], "twist": -8, "step": 0.7, "fore": 0.1, "right": Vector3(-1.25, 2.1, 0.7), "axis": Vector3(-0.3, 0.95, 0.0), "left": Vector3(0.75, 1.85, 1.35), "open2": 0.3, "fire": [0.9, 0]},
	"flinch": {"bend": [-14, -20, -8, 12], "twist": 22, "step": -0.4, "fore": -0.2, "right": Vector3(-1.5, 2.4, 0.4), "axis": Vector3(-0.75, 0.65, 0.0), "left": Vector3(1.6, 2.8, 0.2), "open2": 0.2, "fire": [0.9, 1]},
	"fall0": {"bend": [-24, -30, -18, 0], "twist": 14, "step": -0.4, "fore": -0.2, "right": Vector3(-1.6, 3.1, -0.2), "left": Vector3(1.6, 3.2, -0.2), "open": 0.1, "dropped": Vector3(-1.9, 1.9, 0.5), "way": Vector3(-0.5, 0.8, 0.1), "fire": [0.8, 0]},
	# The torch goes over, and he is what it was waiting for.
	"fall1": {"bend": [24, 46, 68, 60], "sink": 0.5, "right": Vector3(-1.2, 0.8, 1.0), "left": Vector3(1.2, 0.8, 1.0), "open": 0.3, "dropped": Vector3(-1.7, 0.5, 0.9), "way": Vector3(0.85, 0.3, 0.25), "fire": [0.9, 1], "alight": 0.6},
	"fall2": {"bend": [72, 94, 98, 94], "sink": 0.92, "right": Vector3(-1.25, 0.2, 1.8), "left": Vector3(1.2, 0.2, 1.9), "open": 0.1, "dropped": Vector3(-1.7, 0.2, 0.9), "way": Vector3(0.96, 0.0, 0.2), "fire": [0.0, 1], "alight": 1.1},
	"fall3": {"bend": [84, 98, 100, 96], "sink": 1.06, "right": Vector3(-1.3, 0.15, 1.9), "left": Vector3(1.25, 0.15, 2.0), "open": 0.0, "dropped": Vector3(-1.7, 0.14, 0.9), "way": Vector3(0.96, 0.0, 0.2), "fire": [0.0, 1], "alight": 0.45},
}


static func cut(name: String) -> Knife:
	if name.begins_with("brand_roll"):
		return brand_roll(int(name.right(1)))
	if name.begins_with("fireline"):
		return fireline(int(name.right(1)))
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	k.rags(k.dark, h, 0.04, [[0.4, 0.24, 0.22], [1.3, 0.26, 0.4], [2.2, 0.24, 0.2], [3.1, 0.26, 0.45], [4.0, 0.24, 0.22], [4.9, 0.26, 0.38], [5.7, 0.24, 0.2]], INK, 0.4)
	if float(p.get("sink", 0.0)) < 0.45:
		var step: float = p.get("step", 0.2)
		for s: float in [-1.0, 1.0]:
			var foot := Vector3(s * 0.36, 0.13, step * s * 0.85 + float(p.get("fore", 0.0)) * 0.5 + 0.25)
			k.dark.tube([foot + Vector3(0, 0.1, -0.3), foot, foot + Vector3(s * 0.08, -0.02, 0.42), foot + Vector3(s * 0.12, -0.06, 0.6)], [0.16, 0.19, 0.16, 0.06], INK, 7)
	for c: Array in [[0.05, 1.05, 1.5, 0.9, 0.09], [0.1, 5.35, 1.7, 5.6, 0.085], [0.1, 1.9, 0.8, 1.85, 0.07], [0.05, 4.35, 0.9, 4.45, 0.07], [0.1, 0.2, 0.9, 0.15, 0.06], [3.4, 0.8, 2.3, 0.5, 0.08], [3.4, -0.85, 2.5, -0.5, 0.07]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_faggot(k, body, p)
	_hood(k, body)
	Parts.arms(k, p, BUILD, body)
	var f: Array = p.fire
	if p.has("dropped"):
		torch(k, p.dropped, p.way, 0.9, f)
	else:
		torch(k, p.right, p.axis, 1.2, f)
	if p.has("stick"):
		# A stick out of his own bundle in his left hand, hewn pale at the end; lit, it
		# is the brand he throws.
		var st: Array = p.stick
		var hand: Vector3 = p.left
		var way: Vector3 = (st[0] as Vector3).normalized()
		k.dark.tube([hand - way * 0.35, hand, hand + way * 1.25], [0.09, 0.11, 0.08], INK, 5)
		k.marks.gem(hand - way * 0.36, -way, 0.09, BONE)
		if float(st[1]) > 0.0:
			flame(k, hand + way * 1.3, (way * 0.4 + Vector3.UP * 0.8).normalized(), float(st[1]), int(st[2]))
	if p.has("wake"):
		_wake(k, p)
	if p.has("swept"):
		# The basket's road along the stones, ahead of him, burnt black.
		var s: float = p.swept
		var path := []
		for i in 7:
			var u := i / 6.0
			path.append(Vector3(lerpf(-2.6, 2.4, u) * (0.6 + 0.4 * s), 0, 2.6 + 1.1 * sin(u * PI) * s + 0.12 * sin(u * 9.0)))
		Parts.smear(k, path, 0.5 * s)
	if p.has("alight"):
		var at := h.at(2.6, PI, 0.2)
		flame(k, at, Vector3(0.1, 1, 0.1), float(p.alight), 1)
	return k


## His wood: eleven sticks, no two a length, splayed round a rope.
static func _faggot(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var h: Knife.Hide = body["h"]
	var f := h.turn(2.8)
	var mid := h.at(2.8, PI, 0.0) - f.z * 0.40 + f.y * 0.20
	var b := f * Basis(Vector3.BACK, 0.22)
	for c: Array in [[-0.50, 0.02, 1.50, 1.0, -0.42], [-0.30, 0.22, 1.85, 0.8, -0.22], [-0.10, -0.1, 1.45, 1.15, -0.06], [0.12, 0.2, 2.05, 0.9, 0.10], [0.32, -0.05, 1.55, 1.1, 0.28], [0.52, 0.12, 1.80, 0.75, 0.46], [0.22, -0.30, 1.40, 1.2, 0.18]]:
		var at := mid + b * Vector3(c[0], 0.0, c[1])
		var way := (b * Vector3(float(c[4]), 1.0, float(c[1]) * 0.5)).normalized()
		k.dark.tube([at - way * float(c[3]), at, at + way * float(c[2])], [0.12, 0.15, 0.085], INK, 5)
		# The end of it is pale where it was hewn.
		k.marks.gem(at + way * float(c[2]), way, 0.10, BONE)
	for s: float in [-0.35, 0.30]:
		var ring := []
		for i in 9:
			var a := TAU * i / 8.0
			ring.append(mid + b * Vector3(sin(a) * 0.72, s, cos(a) * 0.46))
		k.pale.tube(ring, Knife.taper(0.07, 0.07, 9), LINEN, 4)
	for s: float in [-1.0, 1.0]:
		k.whip(k.pale, [mid + b * Vector3(s * 0.45, 0.35, 0.3), h.at(3.95, s * 0.85, 0.09), h.at(3.1, s * 0.55, 0.09), h.at(2.4, s * 0.8, 0.07)], 0.075, 0.06, LINEN, 4)


## A hood sewn shut but for one slot, pointed and bent by the heat.
static func _hood(k: Knife, body: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.20, 0.5)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	k.dark.tube([mid - up * 0.46, mid - up * 0.16 + face * 0.04, mid + up * 0.16, mid + up * 0.62 - face * 0.10, mid + up * 1.02 - face * 0.14 - left * 0.14, mid + up * 1.22 - face * 0.10 - left * 0.46], [0.40, 0.48, 0.45, 0.27, 0.14, 0.02], INK, 10)
	k.slits(mid + face * 0.46 + up * 0.08, face, left, 0.08, 0.28)
	k.sliver(mid + up * 0.92 - face * 0.02 - left * 0.06, mid + up * 0.26 + face * 0.38 + left * 0.16, 0.07, (face + up * 0.4).normalized())
	for c: Array in [[-0.24, -0.16], [-0.06, -0.22], [0.12, -0.18], [0.26, -0.10]]:
		k.sliver(mid + face * 0.46 + left * float(c[0]) + up * (float(c[1]) + 0.07), mid + face * 0.44 + left * (float(c[0]) + 0.03) + up * (float(c[1]) - 0.08), 0.032, face)
	# The mantle's edge lies on his shoulders in four tongues.
	var h: Knife.Hide = body["h"]
	k.rags(k.dark, h, 3.95, [[0.6, 0.36, 0.5], [5.7, 0.36, 0.6], [1.5, 0.4, 0.42], [4.8, 0.4, 0.46]], Knife.INK_FAR, 0.6)


## The pole and the iron basket on it.
static func torch(k: Knife, grip: Vector3, axis: Vector3, butt: float, f: Array) -> void:
	axis = axis.normalized()
	var top := grip + axis * 1.75
	k.dark.tube([grip - axis * butt, grip, top], [0.10, 0.12, 0.13], INK, 6)
	k.pale.tube([grip + axis * 0.55, grip + axis * 0.70], [0.16, 0.16], LINEN, 6)
	var side := axis.cross(Vector3(0, 0.59, 0.81)).normalized()
	var out := side.cross(axis)
	k.dark.tube([top - axis * 0.08, top + axis * 0.12, top + axis * 0.36], [0.16, 0.30, 0.34], INK, 8)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		var d := side * cos(a) + out * sin(a)
		k.dark.tube([top + axis * 0.2 + d * 0.28, top + axis * 0.62 + d * 0.44, top + axis * (0.86 + 0.12 * (i % 2)) + d * 0.36], [0.08, 0.07, 0.03], INK, 5)
	if float(f[0]) > 0.05:
		# Fire climbs whichever way the pole points.
		flame(k, top + axis * 0.42, (axis * 0.45 + Vector3.UP * 0.75).normalized(), float(f[0]), int(f[1]))


## A fire: black tongues, the enemy's ink in them, a bone heart. `edge`: how much of
## each tongue's width its enemy's ink takes.
static func flame(k: Knife, at: Vector3, way: Vector3, size: float, beat: int, edge := 0.30) -> void:
	var eye := Vector3(0, 0.59, 0.81)
	var side := way.cross(eye).normalized()
	for c: Array in [[-0.50, 0.95, 0.26, -0.35], [-0.18, 1.45, 0.32, 0.22], [0.14, 1.90, 0.36, -0.20], [0.44, 1.15, 0.28, 0.35], [0.0, 0.8, 0.30, 0.1]]:
		var flick: float = [0.0, 0.28, -0.24][(beat + int(float(c[1]) * 10.0)) % 3]
		var tall := float(c[1]) * size * (1.0 + 0.5 * flick)
		var root := at + side * float(c[0]) * 0.62 * size
		var bend := side * (float(c[3]) + flick) * 0.6 * size
		var w := float(c[2]) * size
		k.dark.tube([root - way * 0.1, root + way * tall * 0.28, root + way * tall * 0.60 + bend * 0.7, root + way * tall + bend * 0.2], [w * 0.8, w, w * 0.55, 0.02], Knife.INK_FAR, 7)
		k.sliver(root + eye * w * 1.02 - way * 0.06, root + way * tall * 0.86 + bend * 0.45 + eye * w * 0.7, w * edge, eye, TRIM, bend * 0.35)
	k.sliver(at + eye * 0.46 * size - way * 0.14, at + way * 0.85 * size + eye * 0.46 * size + side * 0.05, 0.13 * size, eye, BONE, side * 0.08 * size)


## The brand on the stones once it has landed, rolling on: a stick out of his
## bundle as long as a man's leg, lying along x and rolling toward +z, the hewn end
## pale, a snapped twig and a split in the bark going round with it a quarter turn
## a drawing (four, a loop), its fire laid back off the lit end along the stones
## and a few sparks left behind. About its own middle on the ground.
static func brand_roll(n: int) -> Knife:
	var k := Knife.new()
	var turn := TAU * n / 4.0 + 0.4
	var r := 0.13
	var lit := Vector3(0.78, r, 0.0)
	var butt := Vector3(-0.86, r, 0.0)
	# Not quite straight: it bows a little, and the bow goes round as it rolls.
	var bow := Vector3(0, cos(turn), -sin(turn)) * 0.05
	k.dark.tube([butt, butt.lerp(lit, 0.35) + bow, butt.lerp(lit, 0.7) + bow * 0.6, lit], [r * 0.85, r, r * 1.05, r * 0.95], INK, 7)
	k.marks.gem(butt - Vector3(0.02, 0, 0), Vector3(-1, 0.3, 0).normalized(), r * 0.9, BONE)
	# The twig and the split, where the turn has them now.
	var round_ := func(a: float, out: float) -> Vector3: return Vector3(0, cos(a), -sin(a)) * out
	var stub_at := butt.lerp(lit, 0.42) + bow
	var stub := (round_.call(turn, 1.0) as Vector3) + Vector3(0.35, 0, 0)
	k.dark.tube([stub_at, stub_at + stub.normalized() * 0.22, stub_at + stub.normalized() * 0.36 + Vector3(0.06, 0, 0)], [0.07, 0.05, 0.02], INK, 5)
	for c: Array in [[0.10, 0.34, 0.9, 0.05], [0.52, 0.80, 2.2, 0.04], [0.22, 0.48, 3.6, 0.035]]:
		var a := turn + float(c[2])
		var face := round_.call(a, 1.0) as Vector3
		# Only the bark facing up and to the page shows the knife.
		if face.dot(Vector3(0, 0.59, 0.81)) < 0.15:
			continue
		k.sliver(butt.lerp(lit, float(c[0])) + bow * 0.5 + face * r * 1.02, butt.lerp(lit, float(c[1])) + bow * 0.5 + face * r * 1.02, float(c[3]), face)
	# The fire lies back the way it has come, low and long.
	flame(k, lit + Vector3(0.10, 0.0, 0.02), Vector3(0.25, 0.52, -0.82).normalized(), 0.66, n % 3, 0.16)
	flame(k, butt.lerp(lit, 0.72) + Vector3(0, r * 0.6, -0.04), Vector3(0.0, 0.48, -0.88), 0.34, (n + 1) % 3, 0.16)
	# Sparks off it, left behind on the stones.
	for c: Array in [[0.55, -0.70, 0.30, 0.09], [0.95, -1.20, 0.12, 0.07], [0.20, -1.55, 0.20, 0.06], [-0.30, -0.95, 0.06, 0.06]]:
		var at := Vector3(float(c[0]) + 0.08 * float(n % 2), float(c[2]), float(c[1]) - 0.10 * float(n % 3))
		k.marks.gem(at, Vector3(0, 0.6, 0.8), float(c[3]), TRIM if int(float(c[0]) * 10.0) % 2 == 0 else BONE)
	return k


## A run of the fire the brand lays as it rolls, one patch of it: the stones burnt
## black in a torn patch 0.95 m across and 0.75 deep about its own middle, the
## enemy's ink thin and broken round its edge, two low black tongues standing in it
## with bone hearts, a cinder or two. Laid every 0.62 m along the brand's road they
## are the line (0.9 m wide), never turned (the tongues lean off the page as the
## blaze's do) but every other one mirrored; three drawings that boil, laid a beat
## apart so no two side by side match.
static func fireline(n: int) -> Knife:
	var k := Knife.new()
	var rim: Array[Vector3] = []
	var torn := [1.0, 0.86, 1.04, 0.92, 0.78, 1.0, 0.95, 0.84, 1.06, 0.90, 0.97, 0.82]
	for i in 12:
		var a := TAU * i / 12.0 + 0.2 * n
		var r := float(torn[(i + n * 5) % 12])
		rim.append(Vector3(cos(a) * 0.48 * r, 0.03, sin(a) * 0.38 * r))
	for i in 12:
		k.marks.tri(Vector3(0, 0.03, 0), rim[i], rim[(i + 1) % 12], INK, Vector3(0, -1, 0))
	# Its edge in the enemy's ink, broken: three short runs, not round all of it.
	for c: Array in [[1, 3, 0.045], [5, 6, 0.04], [8, 10, 0.05]]:
		var i0 := (int(c[0]) + n * 3) % 12
		var i1 := (int(c[1]) + n * 3) % 12
		var out0: Vector3 = rim[i0] * 1.04
		var out1: Vector3 = rim[i1] * 1.04
		k.sliver(Vector3(out0.x, 0.05, out0.z), Vector3(out1.x, 0.05, out1.z), float(c[2]), Vector3.UP, TRIM)
	for c: Array in [[-0.22, 0.16, 0.06], [0.26, -0.12, 0.05]]:
		k.marks.gem(Vector3(float(c[0]) * (1.0 if n % 2 else -1.0), 0.06, float(c[1])), Vector3.UP, float(c[2]), BONE)
	# The tongues stand up off the stones and lean off the page, as the blaze's do.
	var lay: Array = [[[-0.14, 0.06, 0.46], [0.20, -0.10, 0.32]], [[0.10, 0.10, 0.40], [-0.20, -0.08, 0.36]], [[-0.04, -0.06, 0.50], [0.24, 0.12, 0.28]]][n % 3]
	for i in lay.size():
		var c: Array = lay[i]
		flame(k, Vector3(c[0], 0.06, c[1]), Vector3(0.08 * (1.0 if i % 2 else -1.0), 0.88, -0.46).normalized(), float(c[2]), (n + i) % 3, 0.18)
	return k

## The rolling brand and the run of fire, pooled with the Exterminators' knife
## (as street_meshes.gd pools the blaze): "brand_roll0".."brand_roll3",
## "fireline0".."fireline2".
static var _mesh_cache := {}


static func clear_cache() -> void:
	_mesh_cache.clear()


static func pools(into: Figures) -> void:
	if not _mesh_cache.has("fireline0"):
		var flat_mat := ShaderMaterial.new()
		flat_mat.shader = FLAT
		flat_mat.set_shader_parameter("tint", Color.WHITE)
		var mats: Array = [into.ink(Color.WHITE, Figures.BONE, RIM), into.ink(Color.WHITE, Figures.INK, RIM * 0.5), flat_mat]
		# Fire and the brand stay whole by the Lead Rat: the window the ink keeps over him
		# hatched the near tongues of the line out where they burn him.
		for m: ShaderMaterial in [mats[0], mats[0].next_pass, mats[1], mats[1].next_pass, flat_mat]:
			m.set_shader_parameter("window_radius", 0.0)
		for n in 4:
			_mesh_cache["brand_roll%d" % n] = brand_roll(n).commit(mats)
		for n in 3:
			_mesh_cache["fireline%d" % n] = fireline(n).commit(mats)
	for n in 4:
		into.pool("brand_roll%d" % n, _mesh_cache["brand_roll%d" % n] as ArrayMesh, 4)
	for n in 3:
		into.pool("fireline%d" % n, _mesh_cache["fireline%d" % n] as ArrayMesh, 32)


## Sparks and a torn black line on the stones behind the basket.
static func _wake(k: Knife, p: Dictionary) -> void:
	var tip: Vector3 = (p.right as Vector3) + (p.axis as Vector3).normalized() * 2.1
	tip.y = 0.06
	var from: Vector3 = p.right
	from.y = 0.06
	var back := Vector3(-(tip.z - from.z), 0, tip.x - from.x).normalized() * -1.0
	for c: Array in [[0.0, 2.2, 0.20], [-0.5, 1.5, 0.14], [0.4, 1.2, 0.12]]:
		var root := tip + (tip - from).normalized() * float(c[0])
		k.sliver(root, root + back * float(c[1]) - (tip - from).normalized() * 0.3, float(c[2]), Vector3.UP, INK)
	for c: Array in [[0.6, 0.5, 0.3], [1.2, 0.9, -0.2], [1.8, 0.45, 0.4], [0.3, 1.3, -0.4]]:
		var at := tip + back * float(c[0]) + Vector3(float(c[2]), c[1], 0)
		k.marks.gem(at, Vector3(0, 0.6, 0.8), 0.09, TRIM)
