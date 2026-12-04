extends RefCounted
## The Executioner: a headsman bowed under his own axe, whose back goes over his
## hood like a hill; when he strikes he throws the whole of that back after it.
## Right is -X. Vectors are metres from his feet, +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.135
## The drawings a contact sheet stands beside the town.
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"hit": true, "past": true, "stuck0": true, "stuck1": true, "chop": true}
const SHOWN := ["hold", "walk0", "hit", "walk2", "spent0", "ward0", "plant", "chop"]

## bend: loin, chest, hump, neck, in degrees ahead. grip: his right hand on the
## haft; axis: up the haft; edge: where the cut looks; off: how far up the haft
## the left hand holds (none: `left` is where that hand is, a fist or open).
const POSES := {
	"walk0": {"bend": [10, 24, 54, 96], "twist": -10, "step": 0.62, "bob": 0.0, "grip": Vector3(-1.75, 1.85, -0.15), "axis": Vector3(-0.50, 0.62, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.75, 1.25, 1.35)},
	"walk1": {"bend": [6, 20, 50, 92], "twist": -4, "step": 0.12, "bob": 0.16, "grip": Vector3(-1.75, 2.0, -0.1), "axis": Vector3(-0.46, 0.66, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.85, 1.45, 0.5)},
	"walk2": {"bend": [12, 28, 56, 98], "twist": 10, "step": -0.62, "bob": 0.0, "grip": Vector3(-1.75, 1.85, 0.0), "axis": Vector3(-0.54, 0.58, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.80, 1.40, -0.2)},
	"walk3": {"bend": [6, 20, 50, 92], "twist": 4, "step": -0.12, "bob": 0.16, "grip": Vector3(-1.75, 2.0, -0.1), "axis": Vector3(-0.46, 0.66, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.85, 1.45, 0.4)},
	# He sets the axe beside him and lets it be looked at.
	"plant": {"bend": [2, 10, 34, 92], "twist": -8, "step": 0.2, "wide": 0.35, "grip": Vector3(-2.35, 2.45, 0.7), "axis": Vector3(-0.10, 1, -0.02), "edge": Vector3(-1, 0, 0.2), "left": Vector3(1.75, 1.55, 0.75), "butt": 2.5},
	"plant2": {"bend": [-6, 2, 22, 80], "twist": -8, "step": 0.2, "wide": 0.35, "grip": Vector3(-2.35, 2.60, 0.7), "axis": Vector3(-0.16, 1, -0.02), "edge": Vector3(-1, 0, 0.2), "left": Vector3(1.80, 1.65, 0.75), "butt": 2.6},
	"hoist": {"bend": [4, 14, 36, 84], "twist": -20, "step": 0.4, "grip": Vector3(-1.5, 2.6, 0.2), "axis": Vector3(-0.45, 0.8, -0.75), "edge": Vector3(-0.7, 0.2, 0.7), "left": Vector3(1.6, 1.5, 0.8)},
	# The arc: everything behind his heel, then everything past it.
	"gather": {"bend": [12, 26, 48, 96], "twist": -44, "step": -0.6, "sink": 0.28, "wide": 0.25, "grip": Vector3(-2.15, 1.9, -0.7), "axis": Vector3(-0.80, 0.10, -0.60), "edge": Vector3(-0.5, 0.2, 0.9), "off": 0.85},
	"raise": {"bend": [-14, -8, 12, 70], "twist": -52, "step": -0.55, "wide": 0.2, "grip": Vector3(-1.35, 3.1, -0.9), "axis": Vector3(-0.80, 0.50, -0.55), "edge": Vector3(-0.1, 0.7, 0.8), "off": 0.8},
	"hold": {"bend": [-18, -12, 8, 64], "twist": -60, "step": -0.55, "wide": 0.2, "grip": Vector3(-1.30, 3.2, -1.15), "axis": Vector3(-0.78, 0.60, -0.62), "edge": Vector3(-0.1, 0.7, 0.8), "off": 0.8},
	"hit": {"bend": [14, 26, 46, 96], "twist": 40, "step": 0.95, "sink": 0.42, "fore": 0.1, "wide": 0.45, "grip": Vector3(0.80, 1.30, 2.35), "axis": Vector3(0.42, -0.14, 0.90), "edge": Vector3(0.95, 0.0, -0.4), "off": -0.75, "lodged": true},
	"past": {"bend": [10, 22, 46, 94], "twist": 64, "step": 0.9, "sink": 0.36, "wide": 0.40, "grip": Vector3(2.25, 1.45, 1.45), "axis": Vector3(0.95, -0.16, 0.30), "edge": Vector3(0.15, 0.1, -1), "off": -0.75},
	"stuck0": {"bend": [-14, -14, 2, 60], "twist": 10, "step": 0.95, "sink": 0.30, "wide": 0.50, "fore": -0.45, "grip": Vector3(1.15, 1.55, 1.75), "axis": Vector3(0.62, -0.30, 0.72), "edge": Vector3(0.9, -0.3, -0.2), "off": -0.75, "lodged": true},
	"stuck1": {"bend": [14, 26, 44, 92], "twist": 30, "step": 0.85, "sink": 0.35, "wide": 0.45, "fore": -0.1, "grip": Vector3(1.0, 1.55, 2.0), "axis": Vector3(0.62, -0.30, 0.72), "edge": Vector3(0.9, -0.3, -0.2), "left": Vector3(2.55, 3.35, -0.9), "open": 0.2, "lodged": true},
	# The leap: down on his haunches, up with the axe over him, through the stone.
	"crouch": {"bend": [16, 30, 48, 92], "twist": -22, "step": 0.2, "sink": 0.72, "wide": 0.75, "grip": Vector3(-2.75, 1.75, -0.2), "axis": Vector3(-0.50, 0.80, -0.30), "edge": Vector3(-0.9, 0.2, 0.2), "left": Vector3(2.35, 0.30, 1.35), "open": 0.1},
	"leap": {"bend": [-18, -16, -2, 50], "twist": -14, "step": 0.75, "air": 1.0, "wide": 0.55, "grip": Vector3(-2.05, 4.75, -0.4), "axis": Vector3(-0.42, 0.88, -0.25), "edge": Vector3(0.6, 0.5, 0.3), "left": Vector3(2.95, 3.25, 0.5), "open": 0.1},
	"leap2": {"bend": [-6, 2, 18, 66], "twist": -10, "step": -0.6, "air": 1.0, "wide": 0.60, "grip": Vector3(-1.55, 5.1, 0.3), "axis": Vector3(0.10, 0.96, 0.15), "edge": Vector3(-0.9, 0.1, 0.4), "left": Vector3(2.85, 1.75, 0.8), "open": 0.1},
	"chop": {"bend": [22, 40, 60, 98], "twist": 14, "step": 0.75, "sink": 0.55, "fore": 0.1, "wide": 0.70, "grip": Vector3(-1.75, 1.10, 2.0), "axis": Vector3(-0.26, -0.12, 0.92), "edge": Vector3(-0.9, -0.3, -0.14), "left": Vector3(2.75, 2.65, -0.8), "open": 0.1, "lodged": true},
	# Wards: the axe is away round the square, and he turns with it, hands open.
	"cast": {"bend": [12, 26, 46, 92], "twist": 34, "step": 0.9, "sink": 0.35, "wide": 0.35, "right": Vector3(-0.35, 1.25, 3.15), "left": Vector3(2.75, 3.1, -0.6), "open": 0.0, "axe": false},
	"ward0": {"bend": [-4, 0, 16, 70], "twist": -24, "step": 0.2, "wide": 0.5, "sink": 0.15, "right": Vector3(-2.75, 2.75, 0.6), "left": Vector3(2.65, 3.15, 0.4), "open": 0.0, "axe": false},
	"ward1": {"bend": [-8, -4, 12, 66], "twist": 18, "step": 0.2, "wide": 0.5, "sink": 0.15, "right": Vector3(-2.65, 3.25, 0.3), "left": Vector3(2.75, 2.65, 0.7), "open": 0.0, "axe": false},
	# Spent: on his knees, hung on the haft like washing.
	"spent0": {"bend": [16, 38, 66, 130], "kneel": true, "twist": -14, "grip": Vector3(-2.15, 2.55, 0.75), "axis": Vector3(-0.16, 1, 0.02), "edge": Vector3(-1, 0, 0.1), "left": Vector3(2.10, 0.22, 1.35), "open": 0.1, "butt": 2.6},
	"spent1": {"bend": [24, 48, 76, 138], "kneel": true, "twist": -18, "grip": Vector3(-2.15, 2.25, 0.75), "axis": Vector3(-0.22, 1, 0.02), "edge": Vector3(-1, 0, 0.1), "left": Vector3(2.15, 0.22, 1.30), "open": 0.1, "butt": 2.3},
	"flinch": {"bend": [-16, -20, -6, 30], "twist": 26, "step": -0.6, "fore": -0.2, "grip": Vector3(-1.9, 2.1, 0.3), "axis": Vector3(-0.5, 0.3, -0.8), "edge": Vector3(-0.8, -0.2, 0.4), "left": Vector3(2.0, 2.9, -0.2), "open": 0.2},
	"roar": {"bend": [-16, -16, -2, 40], "twist": -10, "step": 0.3, "wide": 0.35, "grip": Vector3(-1.5, 4.0, -0.2), "axis": Vector3(-0.35, 0.92, -0.2), "edge": Vector3(0.9, 0.35, 0.3), "left": Vector3(2.2, 3.7, 0.3), "open": 0.3},
	"point": {"bend": [4, 16, 40, 88], "twist": -30, "step": 0.4, "grip": Vector3(-1.5, 2.6, 0.2), "axis": Vector3(-0.45, 0.8, -0.75), "edge": Vector3(-0.7, 0.2, 0.7), "left": Vector3(0.7, 2.6, 2.5), "open": 0.6},
	# He goes down before the axe does.
	"fall0": {"bend": [-26, -30, -18, 10], "twist": 16, "step": -0.4, "fore": -0.2, "right": Vector3(-2.1, 3.4, -0.4), "left": Vector3(2.1, 3.5, -0.3), "open": 0.2, "stood": true},
	"fall1": {"blind": true, "bend": [-8, -10, 20, 88], "kneel": true, "twist": 8, "right": Vector3(-2.0, 1.3, 0.2), "left": Vector3(2.0, 1.1, 0.3), "open": 0.3, "stood": true},
	"fall2": {"blind": true, "bend": [62, 84, 92, 100], "kneel": true, "twist": -8, "sink": 0.3, "right": Vector3(-1.9, 0.35, 2.3), "left": Vector3(1.6, 0.35, 2.5), "open": 0.1, "stood": true, "tip": 0.32},
	"fall3": {"blind": true, "bend": [80, 92, 96, 98], "kneel": true, "twist": -12, "sink": 0.55, "right": Vector3(-1.9, 0.22, 2.6), "left": Vector3(1.6, 0.22, 2.7), "open": 0.0, "stood": true, "tip": 1.46},
}


## Which drawing, how far off the ground, how much of his heading he keeps.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % (posmod(beat / 3, 4) if stride > 0.12 else 1), 0.0, 1.0]
		"entrance":
			var name := "walk1" if t < 0.10 else "hoist" if t < 0.24 else "roar" if t < 0.42 else "plant" if t < 0.52 or beat % 10 < 5 else "plant2"
			return [name, 0.0, 0.5 if t > 0.24 else 1.0]
		"taunt":
			return ["point" if t < 0.6 else "roar", 0.0, 0.9]
		"rage":
			return ["gather" if t < 0.2 else "roar" if beat % 4 < 2 else "hold", 0.0, 0.8]
		"arc":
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
			return ["leap" if u < 0.45 else "leap2", sin(PI * u) * 2.6, 1.0]
		"land":
			return ["chop" if since < 0.5 or posmod(beat, 9) < 4 else "stuck1", 0.0, 1.0]
		"ward":
			return ["cast" if since < 0.28 else "ward%d" % (posmod(beat / 4, 2)), 0.0, 0.5]
		"exhausted":
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.44 else "fall2" if t < 0.74 else "fall3", 0.0, 0.45]
	return ["walk1" if beat % 12 < 6 else "walk3", 0.0, 1.0]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var eye := Vector3(0, 0.59, 0.81).rotated(Vector3.UP, -PI * 0.5 * quarter)
	var k := Knife.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var kneel: bool = p.get("kneel", false)
	var air: float = p.get("air", 0.0)
	var sink: float = p.get("sink", 0.0)
	var wide: float = p.get("wide", 0.0)
	var hip := Vector3(0, (0.95 if kneel else 1.72) - sink + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, [0.78, 0.82, 0.66, 0.50], p.bend)
	var twist := deg_to_rad(float(p.get("twist", 0.0)))
	var hem := hip + Vector3(0, -minf(0.95, hip.y - 0.06), -0.10 if not kneel else -0.25)
	var h := Knife.Hide.new([hem] + pts, [Vector2(1.16, 1.04) * (1.1 if kneel else 1.0), Vector2(0.90, 0.80), Vector2(1.10, 0.96), Vector2(1.52, 1.10), Vector2(1.30, 0.98), Vector2(0.56, 0.50)],
		twist, 3, func(u: float, a: float) -> float:
			# Heavy folds low down, a split between the shoulders above.
			var low := clampf(1.2 - u, 0.0, 1.0)
			return 1.0 + low * (0.10 * cos(a * 7.0 + 0.6) + 0.06 * cos(a * 4.0 + 2.0)) - 0.10 * smoothstep(2.4, 3.4, u) * maxf(0.0, cos((a - PI) * 1.0)) * (1.0 if absf(a - PI) < 0.34 else 0.0))
	k.skin(k.dark, h, 22, INK)
	if not kneel:
		k.rags(k.dark, h, 0.0, [[0.2, 0.22, 0.34], [0.75, 0.2, 0.52], [1.3, 0.24, 0.22], [1.95, 0.2, 0.48], [2.5, 0.22, 0.30], [3.1, 0.2, 0.60], [3.7, 0.22, 0.26], [4.3, 0.2, 0.50], [4.95, 0.24, 0.30], [5.6, 0.22, 0.44]], INK, 0.2)
	_legs(k, p, hip, kneel, air, wide)
	# The knife's light: down the ridges of the back, longest at the turn.
	for c: Array in [[1.25, 2.72, 3.75, 2.66, 0.11, 0.10], [1.9, 2.30, 3.35, 2.18, 0.085, 0.14], [2.35, 1.96, 3.05, 1.80, 0.06, 0.10], [1.55, 3.50, 3.95, 3.60, 0.13, -0.10], [1.45, 3.92, 3.05, 4.10, 0.075, -0.12]]:
		k.gouge(h, Vector2(c[2], c[3]), Vector2(c[0], c[1]), c[4], BONE, c[5])
	for c: Array in [[0.05, 1.15, 0.95, 1.22, 0.10], [0.1, 2.35, 1.1, 2.30, 0.075], [0.05, 4.75, 0.75, 4.68, 0.11], [0.1, 5.35, 1.25, 5.3, 0.06], [0.1, 3.55, 0.85, 3.5, 0.085]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	for c: Array in [[4.15, 1.05, 3.25, 0.80, 0.075], [4.0, 1.45, 3.0, 1.30, 0.05], [4.2, -0.95, 3.35, -0.78, 0.09], [3.9, -1.4, 3.1, -1.25, 0.045], [2.9, 0.95, 2.1, 0.75, 0.06], [2.8, -1.0, 2.2, -0.82, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_apron(k, h, hip, kneel, pts)
	_hood(k, h, pts, p)
	# A scar sewn over the hump in the enemy's thread, no two stitches alike.
	for i in 4:
		var u := 2.30 + 0.30 * i
		k.gouge(h, Vector2(u, 3.02 - 0.05 * (i % 2)), Vector2(u + [0.10, -0.06, 0.12, 0.02][i], 3.36 + [0.04, 0.10, 0.0, 0.06][i]), 0.06, TRIM)
	_arms(k, h, p, eye)
	return k


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool, air: float, wide: float) -> void:
	var step: float = p.get("step", 0.15)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.46, -0.15, 0.0)
		if kneel:
			var knee := Vector3(s * 0.62, 0.34, hip.z + (0.75 if s > 0.0 else 0.55))
			k.dark.tube([top, top.lerp(knee, 0.5) + Vector3(s * 0.1, 0.1, 0), knee, knee + Vector3(0, -0.14, 0.05)], [0.46, 0.46, 0.36, 0.30], INK, 8)
			k.dark.tube([knee + Vector3(0, -0.06, -0.1), Vector3(s * 0.66, 0.22, hip.z - 0.75), Vector3(s * 0.70, 0.18, hip.z - 1.20)], [0.28, 0.24, 0.20], INK, 7)
			continue
		var foot := Vector3(s * (0.55 + wide), 0.16, hip.z * 0.5 + step * s * 0.95)
		if air > 0.0:
			foot = Vector3(s * (0.7 + wide), hip.y - 1.15 + (0.35 if s > 0.0 else 0.0), hip.z - 0.45 + 0.75 * s * step)
		var knee := Knife.joint(top, foot, 0.84, 0.84, Vector3(s * 0.25, 0, 1))
		k.dark.tube([top, top.lerp(knee, 0.5), knee, knee.lerp(foot, 0.4), foot], [0.48, 0.46, 0.34, 0.36, 0.25], INK, 8)
		k.dark.tube([foot + Vector3(0, 0.02, -0.26), foot + Vector3(0, 0.03, 0.02), foot + Vector3(s * 0.06, 0.0, 0.40), foot + Vector3(s * 0.10, -0.06, 0.66)], [0.20, 0.27, 0.23, 0.10], INK, 8)
		k.sliver(knee + Vector3(s * 0.14, 0.22, 0.34), knee + Vector3(s * 0.20, -0.55, 0.28), 0.06, Vector3(s * 0.5, 0.3, 0.8).normalized())
		k.pale.tube([foot + Vector3(0, 0.30, -0.22), foot + Vector3(0, 0.34, 0.24)], [0.05, 0.06], LINEN, 4)


## The apron: linen down his front, soaked from the hem; red is there once.
static func _apron(k: Knife, h: Knife.Hide, hip: Vector3, kneel: bool, _pts: Array) -> void:
	var top := h.at(2.55, 0.0, 0.07)
	var mid := h.at(1.75, 0.0, 0.10)
	var low := h.at(0.95, 0.0, 0.12)
	var end := low + Vector3(0, -(hip.y - 0.22 if not kneel else 0.75) * 0.92, 0.18)
	if end.y < 0.18:
		end.y = 0.18
	var path := Knife.curve([top, mid, low, end], 2)
	var ahead := h.turn(1.2).z
	k.strap(k.pale, path, [0.40, 0.46, 0.54, 0.60, 0.66, 0.72, 0.78], 0.07, ahead, LINEN)
	var left := ahead.cross(Vector3.UP).normalized() * -1.0
	var out := ahead * 0.05
	# The hem is torn, and never in the same place twice.
	var fell: Vector3 = (end - path[path.size() - 2]).normalized()
	fell.y = maxf(fell.y, -0.75)
	for c: Array in [[-0.62, 0.17, 0.30], [-0.24, 0.22, 0.14], [0.12, 0.15, 0.36], [0.40, 0.15, 0.10], [0.64, 0.13, 0.26]]:
		var at := end + left * float(c[0])
		var tooth := at + fell * float(c[2]) + left * 0.06
		tooth.y = maxf(tooth.y, 0.06)
		k.marks.tri(at - left * float(c[1]) + ahead * 0.05, at + left * float(c[1]) + ahead * 0.05, tooth, INK, at - ahead)
	# What soaked into it stands up it like flames, the tallest off the middle.
	for c: Array in [[-0.66, 0.50, 0.11], [-0.36, 0.95, 0.15], [-0.06, 0.42, 0.10], [0.24, 1.25, 0.17], [0.56, 0.62, 0.12]]:
		var foot := end + left * float(c[0]) + out * 1.2
		var tip := end.lerp(low, minf(1.0, float(c[1]))) + left * float(c[0]) * 0.72 + out * 1.2
		k.marks.tri(foot - left * float(c[2]), foot + left * float(c[2]), tip, INK, foot - ahead)
	var spot := end.lerp(low, 0.62) + left * -0.20 + out * 1.5
	k.marks.tri(spot + left * 0.16 + Vector3(0, -0.05, 0), spot - left * 0.13 + Vector3(0, 0.04, 0), spot + left * 0.03 + Vector3(0, -0.62, 0.06), RED, spot - ahead)
	# The strap over his neck, and the badge of his office on the belt.
	for s: float in [-1.0, 1.0]:
		k.whip(k.pale, [top + left * 0.34 * s, h.at(3.2, s * 0.62, 0.05), h.at(4.0, s * 1.1, 0.05)], 0.065, 0.05, LINEN, 4)
	k.marks.gem(h.at(1.1, -0.62, 0.10), h.out(1.1, -0.62), 0.24, TRIM)


## The hood: one black tooth of cloth sunk before the hump, with nothing in it
## but two cuts, on a torn collar of bone so that it does not drown in the back.
static func _hood(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var neck: Vector3 = pts[4]
	var f := h.turn(5.0)
	var along := f.y
	var ahead := f.z
	# Tip his face up to the page whatever his back does.
	var droop: float = 0.0 if p.get("kneel", false) else 1.0
	var face := (along * 0.75 - ahead * 0.10 + Vector3.UP * (0.50 * droop)).normalized()
	var up := (Vector3.UP * 1.0 - h.turn(4.0).z * 0.2)
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + face * 0.30 + up * 0.12
	# The collar.
	for c: Array in [[-2.5, 0.46, 0.20], [-1.95, 0.62, 0.22], [-1.35, 0.50, 0.20], [-0.75, 0.74, 0.21], [-0.2, 0.46, 0.18], [0.35, 0.60, 0.21], [0.95, 0.82, 0.22], [1.5, 0.48, 0.20], [2.1, 0.66, 0.22], [2.65, 0.40, 0.18]]:
		var a: float = c[0]
		var dir := (left * sin(a) + up * cos(a)).normalized()
		var across := dir.cross(face).normalized() * float(c[2])
		var root := mid - face * 0.20 + dir * 0.40
		var tip := mid - face * 0.30 + dir * (0.55 + float(c[1]))
		var heart := (root + tip) * 0.5 - face * 0.08
		k.pale.tri(root - across, root + across, tip, LINEN, heart)
		k.pale.tri(root - across, root - face * 0.14, tip, LINEN, heart)
		k.pale.tri(root - face * 0.14, root + across, tip, LINEN, heart)
	# The hood itself, its point thrown back and to one side.
	var head := Knife.Hide.new([mid - face * 0.40, mid - face * 0.05, mid + face * 0.22 + up * 0.02, mid + face * 0.34 + up * 0.06], [0.50, 0.70, 0.54, 0.22], 0.0, 2, Callable(), up)
	k.skin(k.dark, head, 12, INK)
	k.dark.tube([mid + up * 0.18 + face * 0.10, mid + up * 0.66 + face * 0.02, mid + up * 1.08 - face * 0.10 + left * 0.12, mid + up * 1.34 - face * 0.30 + left * 0.38], [0.60, 0.40, 0.20, 0.03], INK, 9)
	# The hem of its mouth, a bone line broken in two places, and what looks out.
	var hole := mid + face * 0.52 + up * 0.0
	var rim := [[0.35, 1.25], [1.45, 2.75], [4.05, 5.05], [5.25, 6.05]] if not p.get("blind", false) else []
	for c: Array in rim:
		var n := 4
		var last := Vector3.INF
		for i in n + 1:
			var a := lerpf(c[0], c[1], i / float(n))
			var r := 0.43 if i % 2 else 0.47
			var at := hole - face * 0.13 + left * sin(a) * r * 0.92 + up * cos(a) * r
			if last != Vector3.INF:
				k.marks.quad(last, at, at * 0.78 + (hole - face * 0.05) * 0.22, last * 0.78 + (hole - face * 0.05) * 0.22, BONE, hole - face)
			last = at
	k.dark.gem(hole - face * 0.20, face, 0.33, INK)
	if not p.get("blind", false):
		k.slits(hole + face * 0.10 + up * 0.06, (face + up * 0.3).normalized(), left, 0.09, 0.36)
	# One long cut on the crown, one stitch.
	k.sliver(mid + up * 1.0 - face * 0.14 + left * 0.10, mid + up * 0.50 + face * 0.34 - left * 0.10, 0.085, (up + face * 0.4).normalized(), BONE, left * 0.08)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, eye: Vector3) -> void:
	var frames := h.turn(3.0)
	var shoulders := [h.at(3.15, -PI * 0.5, -0.36), h.at(3.15, PI * 0.5, -0.36)]
	var lens := Vector2(1.42, 1.38)
	var widths := [0.60, 0.46, 0.36, 0.42, 0.27]
	var has_axe: bool = p.get("axe", true) and not p.get("stood", false) and p.has("grip")
	var right: Vector3 = p.get("grip", p.get("right", Vector3.ZERO))
	var left: Vector3 = p.get("left", Vector3.ZERO)
	var axis: Vector3 = (p.get("axis", Vector3.UP) as Vector3).normalized()
	var edge: Vector3 = p.get("edge", Vector3.RIGHT)
	if absf(edge.y) < 0.85:
		# The flat of it is turned to the page: that is the picture of him.
		var flat := axis.cross(eye).normalized()
		edge = flat * (1.0 if flat.dot(edge) >= 0.0 else -1.0)
		if p.get("lodged", false):
			edge += Vector3.DOWN * 0.5
	var both := p.has("off")
	if both:
		left = right + axis * float(p.off)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from: Vector3 = shoulders[s]
		var bend := (frames.x * side * 1.0 + Vector3.DOWN * 0.35 - frames.z * 0.5).normalized()
		if p.get("air", 0.0) > 0.0 or to.y > from.y + 0.4:
			bend = (frames.x * side * 1.2 + frames.z * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, lens, bend, widths, INK, 9)
		# Three cuts on the arm, the long one along the top of it.
		var up := (Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y).normalized()
		k.sliver(from.lerp(elbow, 0.12) + up * 0.56, from.lerp(elbow, 0.98) + up * 0.40, 0.09, up, BONE, (elbow - to).normalized() * 0.05)
		var low := (Vector3.UP - (to - elbow).normalized() * (to - elbow).normalized().y).normalized()
		k.sliver(elbow.lerp(to, 0.18) + low * 0.43, elbow.lerp(to, 0.82) + low * 0.30, 0.065, low)
		k.pale.tube([elbow.lerp(to, 0.84), elbow.lerp(to, 0.94)], [0.31, 0.31], LINEN, 9)
		var way := (to - elbow).normalized()
		if has_axe and (s == 0 or both):
			var fingers := axis.cross(way).normalized()
			k.hand(k.dark, to - fingers * 0.16 + way * 0.10, fingers if fingers.length_squared() > 0.1 else Vector3.RIGHT, way, 0.92, 1.0, INK, 0.05, side)
		else:
			k.hand(k.dark, to, way, up, 1.02, float(p.get("open", 0.75)), INK, 0.55, side)
	if has_axe:
		axe(k, right, axis, edge, float(p.get("butt", 0.75)), p.get("lodged", false), 1.42)
	elif p.get("stood", false):
		# Where he let go of it: on end in the stones, until it too falls.
		var tip: float = p.get("tip", 0.0)
		axe(k, Vector3(-2.2 - 1.1 * sin(tip), 1.8 * cos(tip) + 0.25, 0.9), Vector3(sin(tip) * 1.0, -cos(tip), 0.15), Vector3(0.9, 0.3, 0.1) if tip > 0.2 else Vector3(1, 0, 0), 1.2, false, 1.42)


## The axe: a haft and one crescent as tall as a man, notched by use.
## `grip` is 2.75 below the middle of the blade.
static func axe(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3, butt: float, lodged: bool, size := 1.0) -> void:
	axis = axis.normalized()
	var at := Knife.set_to(grip + axis * 2.55, axis, edge)
	at.basis = Basis(at.basis.x * size, at.basis.y * size, at.basis.z)
	k.dark.tube([grip - axis * butt, grip - axis * (butt - 0.12), grip, grip + axis * 1.5, grip + axis * 3.05], [0.17, 0.12, 0.115, 0.115, 0.125], INK, 7)
	k.dark.tube([grip + axis * 3.0, grip + axis * 3.22], [0.17, 0.09], INK, 6)
	# Cord on the haft, wound by hand.
	for i in 4:
		var u: float = [0.42, 0.62, 0.86, 1.04][i]
		k.pale.tube([grip + axis * u, grip + axis * (u + [0.09, 0.13, 0.08, 0.11][i])], [0.16, 0.16], TRIM if i % 2 else LINEN, 7)
	var line: Array[Vector2] = [Vector2(0.06, 0.42), Vector2(0.34, 0.60), Vector2(0.62, 1.02), Vector2(0.72, 1.46), Vector2(1.06, 1.12), Vector2(1.30, 0.72), Vector2(1.40, 0.44), Vector2(1.24, 0.33), Vector2(1.43, 0.20),
		Vector2(1.46, -0.18), Vector2(1.40, -0.48), Vector2(1.20, -0.50), Vector2(1.36, -0.66), Vector2(1.18, -1.06), Vector2(0.86, -1.50), Vector2(0.72, -1.12), Vector2(0.48, -0.72), Vector2(0.06, -0.46)]
	k.plate(k.dark, line, at, 0.15, INK)
	k.plate(k.dark, [Vector2(-0.06, 0.30), Vector2(-0.34, 0.34), Vector2(-0.74, 0.20), Vector2(-0.46, 0.02), Vector2(-0.50, -0.22), Vector2(-0.06, -0.28)], at, 0.15, INK)
	# The ground edge is the enemy's ink, broken where the notches are; from far off
	# the whole face of it is.
	k.plate(k.marks, [Vector2(0.16, 0.36), Vector2(0.42, 0.56), Vector2(0.70, 1.00), Vector2(0.78, 1.18), Vector2(0.98, 0.98), Vector2(1.20, 0.62), Vector2(1.26, 0.48), Vector2(0.98, 0.31), Vector2(1.32, 0.16),
		Vector2(1.35, -0.18), Vector2(1.29, -0.38), Vector2(0.96, -0.50), Vector2(1.24, -0.66), Vector2(1.10, -0.98), Vector2(0.88, -1.24), Vector2(0.78, -1.04), Vector2(0.56, -0.66), Vector2(0.16, -0.38)], at, 0.23, INK_FAR, INK_FAR)
	for side: float in [1.0, -1.0]:
		var z := 0.145 * side
		var face := at.basis.z.normalized() * side
		for run: Array in [[3, 7, 0.30], [8, 11, 0.28], [12, 14, 0.32]]:
			for i in range(run[0], run[1]):
				var a: Vector2 = line[i]
				var b: Vector2 = line[i + 1]
				var ina := a - Vector2(1.0, a.y * 0.10).normalized() * (0.06 if i == run[0] else float(run[2]))
				var inb := b - Vector2(1.0, b.y * 0.10).normalized() * (0.06 if i + 1 == run[1] else float(run[2]))
				k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(inb.x, inb.y, z), at * Vector3(ina.x, ina.y, z), TRIM, at.origin - face * 9.0)
		for c: Array in [[0.30, 0.30, 0.92, 0.62, 0.079], [0.22, 0.06, 1.02, 0.10, 0.055], [0.30, -0.22, 0.86, -0.72, 0.079], [-0.18, 0.12, -0.52, 0.17, 0.05]]:
			k.sliver(at * Vector3(c[0], c[1], z), at * Vector3(c[2], c[3], z), c[4], face)
	if lodged:
		# The stone it went into.
		var foot := at.origin
		foot.y = 0.0
		for c: Array in [[0.4, 0.95, 0.15], [1.7, 0.60, 0.12], [2.9, 1.15, 0.17], [4.1, 0.55, 0.11], [5.3, 0.85, 0.14]]:
			var dir := Vector3(cos(c[0]), 0, sin(c[0]))
			var across := Vector3(-dir.z, 0, dir.x) * float(c[2])
			k.marks.tri(foot + dir * 0.25 - across + Vector3.UP * 0.05, foot + dir * 0.25 + across + Vector3.UP * 0.05, foot + dir * (0.5 + float(c[1])) + Vector3.UP * 0.05, INK, foot + Vector3.DOWN)
