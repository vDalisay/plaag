extends RefCounted
## The Piper: one long bent line from his toe to the bell of his pipe, half of him
## black and half of him bone, with a feather that is longer than he is. He never
## has two feet on the street. Right is -X. Vectors are metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const BONE_FAR := Knife.BONE_FAR
const LINEN_FAR := Knife.LINEN_FAR
const RIM := 0.10
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"note1": true, "note2": true, "note3": true}
const SHOWN := ["walk0", "note0", "note3", "walk2", "spent0", "ward0", "curtsy1", "arch"]

## bend and sway: loin, waist, chest, neck. rf, lf: his feet. pipe: where it runs
## from his mouth; carry: he holds it in this hand instead, along `pipe`.
const POSES := {
	"walk0": {"hip": Vector3(0.10, 1.95, 0), "bend": [-14, -10, 22, 44], "sway": [-12, 10, 16, 6], "rf": Vector3(-0.55, 1.05, 0.95), "lf": Vector3(0.12, 0.06, -0.10), "pipe": Vector3(-0.58, -0.62, 0.55), "fly": 0.1},
	"walk1": {"hip": Vector3(0.0, 2.10, 0.1), "bend": [-18, -18, 10, 36], "sway": [6, -6, -8, 0], "rf": Vector3(-0.30, 0.30, 0.75), "lf": Vector3(0.25, 0.05, -0.65), "pipe": Vector3(-0.30, -0.66, 0.65), "fly": 0.6},
	"walk2": {"hip": Vector3(-0.10, 1.95, 0), "bend": [-14, -10, 22, 44], "sway": [12, -10, -16, -6], "rf": Vector3(-0.12, 0.06, -0.10), "lf": Vector3(0.55, 1.05, 0.95), "pipe": Vector3(0.58, -0.62, 0.55), "fly": 0.1},
	"walk3": {"hip": Vector3(0.0, 2.10, 0.1), "bend": [-18, -18, 10, 36], "sway": [-6, 6, 8, 0], "rf": Vector3(-0.25, 0.05, -0.65), "lf": Vector3(0.30, 0.30, 0.75), "pipe": Vector3(0.30, -0.66, 0.65), "fly": 0.6},
	# A bow over backwards, the pipe straight up, the feather on the stones.
	"arch": {"hip": Vector3(0.0, 2.05, 0.55), "bend": [-36, -62, -70, -52], "sway": [0, 4, 8, 0], "rf": Vector3(-0.42, 0.08, -0.25), "lf": Vector3(0.45, 0.06, 0.55), "pipe": Vector3(0.25, 0.92, -0.35), "fly": 0.9},
	"spin0": {"hip": Vector3(0.05, 2.15, 0), "bend": [-6, -10, 4, 16], "sway": [14, -8, -18, -10], "twist": -60, "rf": Vector3(-0.05, 0.05, 0.0), "lf": Vector3(0.95, 1.25, -0.25), "pipe": Vector3(0.80, 0.30, 0.5), "fly": 1.0},
	"spin1": {"hip": Vector3(-0.05, 2.15, 0), "bend": [-6, -10, 4, 16], "sway": [-14, 8, 18, 10], "twist": 60, "rf": Vector3(-0.95, 1.25, -0.25), "lf": Vector3(0.05, 0.05, 0.0), "pipe": Vector3(-0.80, 0.30, 0.5), "fly": 1.0},
	# The note: the whole of him is swung round behind the bell of it.
	"note0": {"hip": Vector3(0.15, 1.85, -0.25), "bend": [-30, -40, -24, 4], "sway": [-10, -14, -10, 0], "twist": -20, "rf": Vector3(-0.65, 0.06, 0.35), "lf": Vector3(0.55, 0.70, 0.75), "pipe": Vector3(-0.75, 0.62, 0.15), "fly": 0.7, "fat": 0.2},
	"note1": {"hip": Vector3(-0.10, 1.65, 0.15), "bend": [12, 28, 50, 66], "sway": [16, 10, 4, 0], "twist": -38, "rf": Vector3(-0.75, 0.06, 0.65), "lf": Vector3(0.40, 0.06, -0.65), "pipe": Vector3(-0.82, -0.46, 0.45), "fly": 0.4, "fat": 0.45},
	"note2": {"hip": Vector3(0.0, 1.60, 0.20), "bend": [16, 32, 54, 68], "sway": [0, 0, 0, 0], "twist": 0, "rf": Vector3(-0.60, 0.06, 0.70), "lf": Vector3(0.50, 0.06, -0.60), "pipe": Vector3(-0.05, -0.62, 0.78), "fly": 0.5, "fat": 0.45},
	"note3": {"hip": Vector3(0.10, 1.65, 0.15), "bend": [12, 28, 50, 66], "sway": [-16, -10, -4, 0], "twist": 38, "rf": Vector3(-0.45, 0.06, 0.80), "lf": Vector3(0.65, 0.06, -0.45), "pipe": Vector3(0.82, -0.46, 0.45), "fly": 0.6, "fat": 0.45},
	# The curtsy, which is where he can be had.
	"curtsy0": {"hip": Vector3(0.0, 1.55, -0.10), "bend": [22, 34, 46, 60], "sway": [0, 4, 4, 0], "rf": Vector3(-0.35, 0.06, 0.55), "lf": Vector3(0.30, 0.10, -0.95), "pipe": Vector3(-0.75, -0.1, -0.45), "carry": "right", "right": Vector3(-1.9, 2.2, -0.2), "left": Vector3(1.7, 2.1, -0.4), "fly": 0.4},
	"curtsy1": {"hip": Vector3(0.0, 1.10, -0.25), "bend": [46, 68, 88, 108], "sway": [0, 4, 6, 0], "rf": Vector3(-0.40, 0.06, 0.95), "lf": Vector3(0.40, 0.10, -1.10), "pipe": Vector3(-0.75, 0.35, -0.55), "carry": "right", "right": Vector3(-2.0, 2.0, -0.6), "left": Vector3(1.9, 2.0, -0.7), "fly": 0.5},
	"curtsy2": {"hip": Vector3(0.0, 1.02, -0.25), "bend": [52, 76, 96, 116], "sway": [0, 4, 6, 0], "rf": Vector3(-0.40, 0.06, 0.95), "lf": Vector3(0.40, 0.10, -1.10), "pipe": Vector3(-0.75, 0.25, -0.55), "carry": "right", "right": Vector3(-2.0, 1.8, -0.6), "left": Vector3(1.9, 1.8, -0.7), "fly": 0.3},
	# Wards: the long song, on one toe, the pipe to heaven.
	"ward0": {"hip": Vector3(0.0, 2.20, 0.1), "bend": [-14, -24, -18, -14], "sway": [10, 8, -10, -6], "twist": -34, "rf": Vector3(0.0, 0.05, 0.05), "lf": Vector3(0.75, 1.75, 0.40), "pipe": Vector3(-0.62, 0.78, -0.20), "fly": 1.2, "fat": 0.3},
	"ward1": {"hip": Vector3(0.0, 2.28, 0.1), "bend": [-18, -30, -24, -20], "sway": [-4, -8, 6, 4], "twist": 0, "rf": Vector3(0.0, 0.05, 0.05), "lf": Vector3(0.55, 1.85, 0.75), "pipe": Vector3(-0.15, 0.92, -0.35), "fly": 1.2, "fat": 0.3},
	"ward2": {"hip": Vector3(0.0, 2.20, 0.1), "bend": [-14, -24, -18, -14], "sway": [-10, -8, 10, 6], "twist": 34, "rf": Vector3(-0.75, 1.75, 0.40), "lf": Vector3(0.0, 0.05, 0.05), "pipe": Vector3(0.62, 0.78, -0.20), "fly": 1.2, "fat": 0.3},
	"ward3": {"hip": Vector3(0.0, 2.28, 0.1), "bend": [-18, -30, -24, -20], "sway": [4, 8, -6, -4], "twist": 0, "rf": Vector3(-0.55, 1.85, 0.75), "lf": Vector3(0.0, 0.05, 0.05), "pipe": Vector3(0.15, 0.92, -0.35), "fly": 1.2, "fat": 0.3},
	# Spent: sat in the road with no breath, legs anyhow.
	"spent0": {"hip": Vector3(0.0, 0.42, -0.55), "bend": [8, 34, 66, 104], "sway": [0, 6, 14, 10], "rf": Vector3(-1.15, 0.14, 1.25), "lf": Vector3(1.05, 0.14, 1.35), "pipe": Vector3(1.0, 0.04, 0.15), "carry": "lap", "right": Vector3(-0.95, 0.75, 0.75), "left": Vector3(1.25, 0.22, 0.55), "fly": -0.6},
	"spent1": {"hip": Vector3(0.0, 0.42, -0.55), "bend": [4, 26, 56, 92], "sway": [0, 6, 14, 10], "rf": Vector3(-1.15, 0.14, 1.25), "lf": Vector3(1.05, 0.14, 1.35), "pipe": Vector3(1.0, 0.04, 0.15), "carry": "lap", "right": Vector3(-0.95, 0.75, 0.75), "left": Vector3(1.25, 0.22, 0.55), "fly": -0.6},
	"flinch": {"hip": Vector3(0.0, 1.95, 0.30), "bend": [-26, -46, -50, -30], "sway": [10, 16, 20, 20], "twist": 20, "rf": Vector3(-0.75, 0.85, 0.55), "lf": Vector3(0.30, 0.06, -0.15), "pipe": Vector3(-0.8, 0.5, 0.1), "carry": "right", "right": Vector3(-1.5, 3.1, 0.4), "left": Vector3(1.6, 3.3, 0.2), "fly": 1.1},
	"mock": {"hip": Vector3(0.0, 1.80, 0.0), "bend": [10, 22, 40, 62], "sway": [18, 22, 26, 34], "rf": Vector3(-0.55, 0.06, 0.30), "lf": Vector3(0.60, 0.55, 0.65), "pipe": Vector3(-0.35, 0.92, 0.1), "carry": "right", "right": Vector3(-1.75, 2.6, 0.4), "left": Vector3(1.35, 3.45, 1.0), "fly": 0.3},
	"mock1": {"hip": Vector3(0.0, 1.85, 0.0), "bend": [6, 14, 30, 50], "sway": [-18, -22, -24, -30], "rf": Vector3(-0.60, 0.55, 0.65), "lf": Vector3(0.55, 0.06, 0.30), "pipe": Vector3(-0.65, 0.75, 0.1), "carry": "right", "right": Vector3(-1.85, 2.9, 0.3), "left": Vector3(1.15, 3.2, 1.1), "fly": 0.6},
	# The pipe bursts and the strings are cut.
	"fall0": {"hip": Vector3(0.05, 2.25, 0.1), "bend": [-24, -44, -52, -40], "sway": [-12, -16, -12, 0], "twist": -50, "rf": Vector3(0.0, 0.06, 0.0), "lf": Vector3(1.0, 1.3, 0.4), "right": Vector3(-1.7, 4.0, 0.0), "left": Vector3(1.8, 3.6, 0.3), "burst": 0.5, "fly": 1.2},
	"fall1": {"hip": Vector3(-0.1, 1.25, 0.0), "bend": [10, -10, 46, 120], "sway": [26, -30, -20, 20], "twist": 40, "rf": Vector3(-0.85, 0.08, -0.35), "lf": Vector3(0.75, 0.08, 0.65), "right": Vector3(-1.7, 1.2, 0.3), "left": Vector3(1.4, 2.9, 0.0), "burst": 1.0, "fly": 0.8},
	"fall2": {"hip": Vector3(0.0, 0.62, -0.5), "bend": [56, 92, 112, 130], "sway": [16, -16, -20, 20], "rf": Vector3(-1.20, 0.10, 0.30), "lf": Vector3(1.15, 0.10, -0.20), "right": Vector3(-1.5, 0.15, 1.6), "left": Vector3(1.6, 0.4, 0.9), "burst": 1.4, "fly": 0.5},
	"fall3": {"hip": Vector3(0.0, 0.34, -0.7), "bend": [84, 92, 96, 96], "sway": [10, -18, -22, 30], "rf": Vector3(-1.25, 0.10, -1.6), "lf": Vector3(1.20, 0.10, -1.1), "right": Vector3(-1.7, 0.12, 1.2), "left": Vector3(1.6, 0.12, 1.7), "burst": 1.5, "fly": -0.2, "eaten": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return ["walk%d" % (posmod(beat / 5, 2) * 2), 0.0, 1.0]
			var n := posmod(beat / 2, 4)
			return ["walk%d" % n, 0.35 if n % 2 else 0.0, 1.0]
		"entrance":
			if t < 0.14:
				return ["walk1", 0.3, 1.0]
			if t < 0.46:
				return ["arch", 0.0, 0.4]
			if t < 0.68:
				return ["spin%d" % posmod(beat / 2, 2), 0.2, 0.4]
			return ["curtsy0" if t < 0.76 else "curtsy1", 0.0, 0.4]
		"note":
			if t < 0.34:
				return ["note0", 0.0, 1.0]
			return ["note%d" % clampi(1 + floori((t - 0.34) / 0.66 * 3.0), 1, 3), 0.0, 1.0]
		"curtsy":
			return ["curtsy0" if t < 0.10 or t > 0.93 else "curtsy1" if beat % 8 < 4 else "curtsy2", 0.0, 0.8]
		"taunt":
			return ["mock%d" % posmod(beat / 3, 2) if posmod(beat / 3, 2) else "mock", 0.0, 0.5]
		"rage":
			return ["arch" if t < 0.4 else "spin%d" % posmod(beat / 2, 2), 0.0, 0.5]
		"ward":
			return ["ward%d" % posmod(beat / 2, 4), 0.15 if beat % 4 < 2 else 0.0, 0.4]
		"exhausted":
			return ["spent%d" % posmod(beat / 4, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.28 else "fall1" if t < 0.46 else "fall2" if t < 0.66 else "fall3", 0.0, 0.5]
	return ["walk%d" % (posmod(beat / 5, 2) * 2), 0.0, 1.0]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	if quarter == 2:
		# Up the page he blows over his own head.
		p = p.merged({"bend": [-8, -10, 6, 20], "pipe": (p.pipe as Vector3) * Vector3(1, 0, 1) + Vector3.UP * 0.34}, true)
	var k := Knife.new()
	var pts: Array = Knife.spine(p.hip, [0.48, 0.56, 0.50, 0.30], p.bend, p.sway)
	var h := Knife.Hide.new(pts, [Vector2(0.44, 0.38), Vector2(0.35, 0.31), Vector2(0.50, 0.40), Vector2(0.40, 0.32), Vector2(0.17, 0.17)], deg_to_rad(float(p.get("twist", 0.0))), 4)
	k.skin(k.dark, h, 16, INK)
	_pied(k, h)
	_legs(k, h, p)
	_tails(k, h, p)
	var mouth := _head(k, h, pts, p)
	_arms(k, h, p, mouth)
	# The ones that liked the tune.
	if not p.get("eaten", false):
		k.rat(k.dark, h.at(2.9, 1.9, 0.12) + Vector3(0, 0.08, 0), (h.out(2.9, 1.2) + Vector3.UP * 0.6).normalized(), 0.27)
		k.tail(k.pale, h.at(2.9, 2.6, 0.12), (h.out(2.9, 3.0) + Vector3.DOWN * 0.3).normalized(), 0.7, 0.3, LINEN, 0.045, 0.5)
	else:
		for c: Array in [[1.0, 3.2, 0.34], [2.4, 2.8, 0.40], [3.2, 3.6, 0.30]]:
			var at := h.at(c[0], c[1], 0.18) + Vector3.UP * 0.12
			k.rat(k.dark, at, Vector3(sin(c[1] * 5.0), 0.1, cos(c[1] * 5.0)).normalized(), c[2])
			k.tail(k.pale, at, Vector3(-sin(c[1] * 5.0), 0.1, -cos(c[1] * 5.0)).normalized(), 0.8, 0.4, LINEN, 0.05, 0.3)
	return k


## Half bone, half black: lozenges cut out of the dark side, uneven and torn.
static func _pied(k: Knife, h: Knife.Hide) -> void:
	for c: Array in [[0.35, 0.45, 0.30, 0.24], [0.95, 1.0, 0.34, 0.26], [1.0, 0.25, 0.24, 0.16], [1.6, 0.55, 0.36, 0.30], [2.2, 1.15, 0.34, 0.30], [2.3, 0.35, 0.28, 0.20], [2.9, 0.75, 0.30, 0.28], [0.45, 1.5, 0.28, 0.26], [1.6, 1.7, 0.30, 0.28],
		[0.6, 4.4, 0.34, 0.24], [1.4, 3.8, 0.36, 0.26], [2.2, 4.3, 0.30, 0.28], [1.3, 5.0, 0.20, 0.16]]:
		var u: float = c[0]
		var a: float = c[1]
		var du: float = c[2]
		var da: float = c[3]
		var q := [h.at(u - du * 0.8, a + 0.03, 0.04), h.at(u + 0.04, a + da, 0.04), h.at(u + du, a - 0.02, 0.04), h.at(u - 0.03, a - da * 0.85, 0.04)]
		k.marks.quad(q[0], q[1], q[2], q[3], TRIM if u in [0.95, 2.9, 1.4] else BONE, h.middle(u))
	for c: Array in [[2.6, 5.9, 1.4, 5.7, 0.05], [2.4, 5.2, 0.6, 5.35, 0.045], [1.0, 5.9, 0.1, 5.8, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.04)


static func _legs(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(0.0)
	for s: float in [-1.0, 1.0]:
		var to: Vector3 = p.rf if s < 0.0 else p.lf
		var top: Vector3 = h.middle(0.0) + f.x * s * 0.24 - f.y * 0.05
		var pale := s > 0.0
		var b = k.pale if pale else k.dark
		var ink := LINEN_FAR if pale else INK
		var ankle := to + Vector3(0, 0.20, 0)
		var knee := Knife.joint(top, ankle, 1.0, 1.02, Vector3(s * 0.55, 0.15, 1.0))
		var path := [top, top.lerp(knee, 0.4), knee, knee.lerp(ankle, 0.35), ankle]
		b.tube(path, [0.31, 0.27, 0.19, 0.22, 0.12], ink, 8)
		# Torn breeches at the knee.
		for i in 4:
			var a := TAU * i / 4.0 + 0.4
			var along := (ankle - knee).normalized()
			var o := along.cross(Vector3.RIGHT).normalized().rotated(along, a)
			var q := o.cross(along) * 0.12
			var r := knee + o * 0.15
			k.dark.tri(r - q, r + q, r + along * [0.36, 0.22, 0.44, 0.28][i] + o * 0.14, INK, knee)
		# Lozenges down the dark leg, rings on the pale one.
		if pale:
			for c: Array in [[top, knee, 0.45], [knee, ankle, 0.35], [knee, ankle, 0.62]]:
				var at: Vector3 = (c[0] as Vector3).lerp(c[1], c[2])
				var along: Vector3 = ((c[1] as Vector3) - c[0]).normalized()
				k.pale.tube([at - along * 0.11, at + along * 0.11], [0.29 if c[0] == top else 0.22, 0.27 if c[0] == top else 0.19], TRIM, 8)
		else:
			k.sliver(top.lerp(knee, 0.35) + Vector3(-0.05, 0.10, 0.24), knee + Vector3(-0.02, 0.04, 0.18), 0.075, (Vector3.BACK + Vector3.UP * 0.4).normalized())
			k.sliver(knee.lerp(ankle, 0.15) + Vector3(0.03, 0.04, 0.20), knee.lerp(ankle, 0.75) + Vector3(0.02, 0, 0.15), 0.06, (Vector3.BACK + Vector3.UP * 0.3).normalized())
		# A shoe with a toe that curls over.
		var ahead := Vector3(knee.x - top.x, 0, 1.0 if knee.z - top.z > -0.2 else 0.5).normalized()
		var point := ahead if to.y < 0.3 else (ahead * 0.7 + Vector3.DOWN * 0.7).normalized()
		if absf(to.y - 0.05) < 0.02:
			point = (ahead * 0.5 + Vector3.DOWN * 0.28).normalized()
		k.dark.tube([ankle - point * 0.14, ankle + point * 0.12 + Vector3.DOWN * 0.08, ankle + point * 0.42 + Vector3.DOWN * 0.10, ankle + point * 0.70 + Vector3(0, 0.10, 0), ankle + point * 0.62 + Vector3(0, 0.30, 0)], [0.11, 0.15, 0.11, 0.06, 0.02], INK, 7)


## Coat tails and ribbons: they arrive after he does.
static func _tails(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var fly: float = p.get("fly", 0.3)
	var lift := clampf(fly, -0.2, 1.0)
	for c: Array in [[2.2, 1.25, 0.24], [2.75, 1.6, 0.28], [3.35, 1.35, 0.26], [3.95, 1.75, 0.24], [1.55, 0.8, 0.20], [4.6, 0.9, 0.20]]:
		var root := h.at(0.25, c[0], -0.04)
		var o := h.out(0.25, c[0])
		var long: float = c[1]
		var pts := [root + Vector3.UP * 0.12, root + o * 0.28 - Vector3.UP * long * 0.25 * (1.0 - lift * 0.6), root + o * (0.34 + 0.4 * lift) * long * 0.8 - Vector3.UP * long * (0.62 - 0.5 * lift), root + o * (0.42 + 0.55 * lift) * long - Vector3.UP * long * (0.95 - 0.85 * lift)]
		for i in 4:
			pts[i].y = maxf(pts[i].y, 0.06)
		k.strap(k.dark, pts, [0.16, c[2], float(c[2]) * 0.8, 0.02], 0.10, o, INK)
		k.sliver(pts[1] + o * 0.08, pts[2] + o * 0.10, 0.05, o)
		if c[0] == 2.2 or c[0] == 3.95:
			# It has hold of him by the coat.
			var hang: Vector3 = pts[3] + Vector3(0, -0.05, 0)
			var up := (pts[2] - pts[3] as Vector3).normalized()
			k.rat(k.dark, hang - up * 0.16, up, 0.26)
			k.tail(k.pale, hang - up * 0.38, -up, 0.6, 0.35, LINEN, 0.045, 0.3)


static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> Vector3:
	var f := h.turn(3.6)
	var neck: Vector3 = pts[-1]
	var face := (f.z * 0.9 + f.y * 0.35 + Vector3.UP * 0.25).normalized()
	if f.y.y < 0.35 and f.y.z > 0.0:
		face = (f.y * 0.6 + Vector3.BACK * 0.6 - Vector3.UP * 0.1).normalized()
	var up := (f.y + Vector3.UP * 0.25)
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + up * 0.24
	k.dark.tube([neck - up * 0.10, mid - up * 0.14, mid + up * 0.08, mid + up * 0.32], [0.16, 0.27, 0.31, 0.20], INK, 9)
	# A long jaw, a nose like a thorn and a cut for a smile.
	k.pale.tube([mid - up * 0.02 + face * 0.18, mid - up * 0.20 + face * 0.30, mid - up * 0.36 + face * 0.34, mid - up * 0.44 + face * 0.44], [0.20, 0.19, 0.11, 0.03], BONE, 8)
	k.pale.tube([mid + up * 0.08 + face * 0.22, mid + up * 0.02 + face * 0.46, mid - up * 0.06 + face * 0.62], [0.11, 0.07, 0.01], BONE, 6)
	k.slits(mid + up * 0.12 + face * 0.315, face, left, 0.07, 0.17, BONE, 0.5)
	k.sliver(mid - up * 0.20 + face * 0.50 - left * 0.16, mid - up * 0.14 + face * 0.46 + left * 0.20, 0.035, face, INK, -up * 0.07)
	# The cap: brim like a blade, the point of it thrown over, and the feather.
	var b := Basis(left, up, face) * Basis(Vector3.RIGHT, -0.52) * Basis(Vector3.BACK, 0.22)
	var at := mid + up * 0.28 - face * 0.10
	var n := 14
	var rim: Array[Vector3] = []
	for i in n:
		var a := TAU * i / n
		var r := 0.46 + 0.10 * cos(a) + 0.08 * cos(a * 2.0)
		rim.append(at + b * Vector3(sin(a) * r * 0.9, 0.05 + 0.10 * cos(a * 2.0 + PI), cos(a) * r))
	for i in n:
		var m := (i + 1) % n
		k.dark.tri(at + b.y * 0.14, rim[i], rim[m], INK, at - b.y)
		k.dark.tri(at - b.y * 0.02, rim[i] - b.y * 0.09, rim[m] - b.y * 0.09, INK, at + b.y)
		k.dark.quad(rim[i], rim[m], rim[m] - b.y * 0.09, rim[i] - b.y * 0.09, INK, at)
	k.dark.tube([at, at + b * Vector3(0, 0.26, -0.06), at + b * Vector3(0.10, 0.48, -0.30), at + b * Vector3(0.22, 0.46, -0.66), at + b * Vector3(0.30, 0.22, -0.86)], [0.36, 0.33, 0.24, 0.13, 0.02], INK, 8)
	k.sliver(at + b * Vector3(-0.12, 0.33, 0.14), at + b * Vector3(0.0, 0.56, -0.38), 0.05, (b.y + b.z * 0.3).normalized())
	k.marks.gem(at + b * Vector3(-0.26, 0.20, 0.22), (b * Vector3(-0.6, 0.5, 0.6)).normalized(), 0.17, TRIM)
	_feather(k, at + b * Vector3(-0.30, 0.18, 0.05), b, float(p.get("fly", 0.3)))
	return mid - up * 0.18 + face * 0.42


## Longer than he is: bone, with its barbs notched by the knife.
static func _feather(k: Knife, at: Vector3, b: Basis, fly: float) -> void:
	var back := (b * Vector3(-0.32, 0, -1.0))
	back = Vector3(back.x, back.y * 0.4, back.z).normalized()
	var pts := []
	var long := 2.9
	for i in 10:
		var t := i / 9.0
		var y := sin(t * PI * 0.72) * lerpf(0.75, 1.15, clampf(fly, 0.0, 1.0)) - t * t * lerpf(1.25, 0.25, clampf(fly, -0.6, 1.0))
		var v: Vector3 = at + back * long * t * (1.0 - 0.12 * t) + Vector3.UP * y + back.cross(Vector3.UP) * 0.24 * sin(t * 4.0)
		v.y = maxf(v.y, 0.12)
		pts.append(v)
	var face := (Vector3.UP + back.cross(Vector3.UP) * 0.35).normalized()
	var widths := [0.03, 0.09, 0.19, 0.26, 0.31, 0.32, 0.29, 0.24, 0.15, 0.02]
	k.strap(k.pale, pts, widths, 0.07, face, BONE)
	for i in range(0, 9):
		k.sliver((pts[i] as Vector3) + face * 0.06, (pts[i + 1] as Vector3) + face * 0.06, 0.028, face, INK)
	for c: Array in [[2, 1.0], [3, -1.0], [4, 1.0], [5, -1.0], [6, 1.0], [7, -1.0]]:
		var i: int = c[0]
		var along: Vector3 = (pts[i + 1] - pts[i]).normalized()
		var across := along.cross(face).normalized() * float(c[1])
		k.sliver((pts[i] as Vector3) + across * float(widths[i]) * 1.12 + face * 0.06 + along * 0.22, (pts[i] as Vector3) + across * 0.06 + face * 0.06, 0.055, face, TRIM if i in [3, 6] else INK)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, mouth: Vector3) -> void:
	var pipe: Vector3 = (p.get("pipe", Vector3.BACK) as Vector3).normalized()
	var carry: String = p.get("carry", "")
	var burst := p.has("burst")
	var right: Vector3
	var left: Vector3
	var from_mouth := carry == "" and not burst
	if from_mouth:
		left = mouth + pipe * 0.50
		right = mouth + pipe * 1.02
		_pipe(k, mouth - pipe * 0.08, pipe, float(p.get("fat", 0.0)))
	else:
		right = p.right
		left = p.left
		if carry == "right":
			_pipe(k, right - pipe * 0.8, pipe, 0.0)
		elif carry == "lap":
			_pipe(k, Vector3(-1.15, 0.62, 0.55), pipe, 0.0)
	if burst:
		_shards(k, float(p.burst))
	var f := h.turn(2.8)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from := h.at(3.0, side * PI * 0.5, -0.12)
		var bend := (f.x * side * 1.2 + Vector3.DOWN * 0.5 - f.z * 0.2).normalized()
		if s == 0 and from_mouth:
			bend = (f.x * side * 1.2 + Vector3.UP * 0.6).normalized()
		var pale := s == 0
		var b = k.pale if pale else k.dark
		var elbow := k.limb(b, from, to, Vector2(0.92, 0.92), bend, [0.21, 0.17, 0.14, 0.17, 0.10], LINEN if pale else INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		if pale:
			for u: float in [0.35, 0.78]:
				var at := from.lerp(elbow, u)
				var al := (elbow - from).normalized() * 0.11
				k.pale.tube([at - al, at + al], [0.20, 0.19], INK, 8)
		else:
			k.sliver(from.lerp(elbow, 0.15) + Vector3.UP * 0.2, elbow + Vector3.UP * 0.14, 0.06, Vector3.UP)
		# A sleeve in three rags at the elbow.
		for i in 3:
			var o: Vector3 = (Vector3.DOWN + f.x * side * [0.2, -0.3, 0.6][i] - f.z * 0.3).normalized()
			var q := way * 0.15
			k.dark.tri(elbow - q, elbow + q, elbow + o * [0.62, 0.42, 0.78][i], INK, elbow + Vector3.UP * 0.2)
			k.dark.tri(elbow - q + up * 0.06, elbow + q + up * 0.06, elbow + o * [0.62, 0.42, 0.78][i], INK, elbow - Vector3.UP * 0.2 - o)
		var holds := from_mouth or (s == 0 and carry == "right")
		if holds:
			var over := pipe.cross(way)
			over = over.normalized() if over.length_squared() > 0.05 else Vector3.RIGHT
			k.hand(k.pale, to - over * 0.10, over, way, 0.58, 0.75, BONE, 0.3, side)
		else:
			k.hand(k.pale, to, way, up, 0.66, 0.15, BONE, 0.7, side)


## Bone, as long as a man, with a bell at the end of it and the ink on its lip.
static func _pipe(k: Knife, at: Vector3, way: Vector3, fat: float) -> void:
	var long := 2.35
	var ts := [0.0, 0.08, 0.5, 0.74, 0.88, 1.0]
	var pts := ts.map(func(t): return at + way * long * t)
	k.pale.tube(pts, [0.06, 0.085, 0.10, 0.14, 0.26 + fat * 0.2, 0.48 + fat * 0.4], BONE, 9)
	# From far off the bell is the enemy's ink from the throat of it out.
	k.pale.tube([pts[3], pts[4], pts[5]], [0.17, 0.30 + fat * 0.2, 0.52 + fat * 0.4], BONE_FAR, 9)
	var up := Vector3.UP - way * way.y
	up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
	for i in 5:
		k.marks.gem(at + way * long * (0.28 + 0.09 * i + 0.02 * (i % 2)) + up * 0.095, up, 0.055, INK)
	var lip := at + way * long
	var r := 0.48 + fat * 0.4
	k.pale.tube([lip - way * 0.15, lip + way * 0.05], [r * 1.06, r * 1.14], TRIM, 11)
	k.marks.tube([lip + way * 0.06, lip + way * 0.065], [r * 0.90, r * 0.90], INK, 11)


static func _shards(k: Knife, out: float) -> void:
	for c: Array in [[0.4, 3.6, 0.8, 0.5], [2.1, 3.9, 0.5, 0.42], [3.6, 3.4, 0.9, 0.36], [5.2, 3.8, 0.7, 0.45]]:
		var dir := Vector3(sin(c[0]), 0, cos(c[0]))
		var at := dir * out * (1.0 + float(c[2])) + Vector3.UP * maxf(0.12, float(c[1]) * (1.5 - out))
		var along := (dir.rotated(Vector3.UP, 1.2) + Vector3.UP * (0.6 if out < 1.3 else 0.0)).normalized()
		k.pale.tube([at - along * float(c[3]), at + along * float(c[3]) * 0.3, at + along * float(c[3])], [0.11, 0.10, 0.02], BONE, 6)
	# The bell of it, rolling.
	var bell := Vector3(1.3 * out, maxf(0.40, 3.2 * (1.5 - out)), 0.9 * out)
	k.pale.tube([bell, bell + Vector3(0.2, 0.0, 0.45)], [0.13, 0.46], BONE, 9)
	k.pale.tube([bell + Vector3(0.2, 0, 0.45), bell + Vector3(0.22, 0, 0.53)], [0.46, 0.48], TRIM, 11)
	k.marks.tube([bell + Vector3(0.224, 0, 0.54), bell + Vector3(0.225, 0, 0.545)], [0.40, 0.40], INK, 11)
