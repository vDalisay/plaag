extends RefCounted
## The Net-Caster: a fisherman in black oilskins that shine wet, rolling on his sea
## legs under a sou'wester whose flap runs down his back, a beard like a wet mop. A
## cast-net heaped over his left shoulder hangs to his knee, lead on its rim; the haul
## rope is wound about his right arm. He throws the net over the swarm and hauls it in
## hand over hand, leaning back on the rope as on a mooring. Right is -X. Vectors are
## metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const FUR := Knife.FUR
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.12
## Strokes that go where their mark is; none is cut again for each quarter.
const AIMED := {"throw1": false, "payout": false, "snap": false, "haul0": false, "haul1": false, "haul2": false}
const SHOWN := ["walk0", "shake0", "measure0", "throw1", "haul0", "blown0", "ward0", "spent0"]

## bend: waist, chest, shoulders, neck, degrees forward; sway: to his left. rf, lf:
## his ankles. right, left: his hands. heap: the net over his shoulder; bundle: the
## net gathered in his hands; spread: held out before him by its top. rope: where
## the haul rope runs to out of his right hand. chin: degrees down. hat: the
## sou'wester knocked off by so much.
const POSES := {
	"walk0": {"bend": [12, 16, 22, 18], "sway": [-7, -4, 0, 0], "rf": Vector3(-0.62, 0.0, 0.45), "lf": Vector3(0.64, 0.0, -0.38), "right": Vector3(-1.02, 1.75, 0.55), "left": Vector3(0.62, 3.05, 0.78), "heap": true, "chin": -12},
	"walk1": {"bend": [14, 18, 24, 18], "bob": 0.08, "rf": Vector3(-0.60, 0.0, 0.02), "lf": Vector3(0.62, 0.26, 0.12), "right": Vector3(-1.04, 1.80, 0.30), "left": Vector3(0.62, 3.10, 0.76), "heap": true, "chin": -12},
	"walk2": {"bend": [12, 16, 22, 18], "sway": [7, 4, 0, 0], "rf": Vector3(-0.64, 0.0, -0.38), "lf": Vector3(0.62, 0.0, 0.45), "right": Vector3(-1.00, 1.85, 0.05), "left": Vector3(0.64, 3.00, 0.80), "heap": true, "chin": -12},
	"walk3": {"bend": [14, 18, 24, 18], "bob": 0.08, "rf": Vector3(-0.62, 0.26, 0.12), "lf": Vector3(0.60, 0.0, 0.02), "right": Vector3(-1.04, 1.78, 0.45), "left": Vector3(0.62, 3.10, 0.76), "heap": true, "chin": -12},
	# He comes in: a look at the crowd from under the brim, and the net shaken out.
	"glare0": {"bend": [22, 26, 28, 14], "sink": 0.22, "rf": Vector3(-0.85, 0.0, 0.35), "lf": Vector3(0.85, 0.0, -0.15), "right": Vector3(-1.15, 1.45, 1.00), "left": Vector3(0.65, 2.85, 0.85), "heap": true, "chin": -8},
	"glare1": {"bend": [20, 24, 26, 10], "sink": 0.18, "rf": Vector3(-0.85, 0.0, 0.35), "lf": Vector3(0.85, 0.0, -0.15), "right": Vector3(-1.15, 1.50, 1.00), "left": Vector3(0.65, 2.90, 0.85), "heap": true, "chin": -16},
	"shake0": {"bend": [6, 8, 12, 10], "rf": Vector3(-0.72, 0.0, 0.30), "lf": Vector3(0.72, 0.0, -0.20), "right": Vector3(-1.05, 2.85, 1.25), "left": Vector3(1.10, 2.65, 1.15), "spread": true},
	"shake1": {"bend": [4, 6, 10, 8], "bob": 0.06, "rf": Vector3(-0.72, 0.0, 0.30), "lf": Vector3(0.72, 0.0, -0.20), "right": Vector3(-1.20, 2.55, 1.05), "left": Vector3(1.00, 3.05, 1.30), "spread": true, "wave": 0.5},
	# The cast: the net gathered at his hip and swung back, then flung, the rope paying out.
	"measure0": {"bend": [12, 18, 24, 18], "twist": 34, "sink": 0.12, "rf": Vector3(-0.75, 0.0, 0.10), "lf": Vector3(0.75, 0.0, 0.25), "right": Vector3(-1.25, 2.15, -0.35), "left": Vector3(-0.55, 2.45, 0.30), "bundle": true},
	"measure1": {"bend": [14, 20, 26, 20], "twist": 46, "sink": 0.16, "rf": Vector3(-0.75, 0.0, 0.10), "lf": Vector3(0.75, 0.0, 0.25), "right": Vector3(-1.30, 2.25, -0.65), "left": Vector3(-0.75, 2.55, -0.05), "bundle": true},
	"throw0": {"bend": [16, 22, 24, 16], "twist": -18, "rf": Vector3(-0.75, 0.0, -0.20), "lf": Vector3(0.75, 0.0, 0.55), "right": Vector3(0.05, 2.95, 1.75), "left": Vector3(1.30, 2.90, 1.15), "open": 0.15, "rope": Vector3(0.6, 3.6, 3.6)},
	"throw1": {"bend": [24, 30, 30, 20], "rf": Vector3(-0.75, 0.0, -0.30), "lf": Vector3(0.70, 0.0, 0.70), "right": Vector3(-0.40, 2.45, 2.15), "left": Vector3(0.60, 2.45, 2.00), "open": 0.1, "rope": Vector3(-0.2, 2.6, 5.0)},
	"payout": {"bend": [18, 24, 24, 16], "rf": Vector3(-0.75, 0.0, -0.20), "lf": Vector3(0.70, 0.0, 0.60), "right": Vector3(-0.60, 2.30, 1.65), "left": Vector3(0.85, 2.05, 0.25), "rope": Vector3(-0.3, 1.6, 5.0)},
	"snap": {"bend": [-4, 0, 8, 10], "rf": Vector3(-0.65, 0.0, 0.55), "lf": Vector3(0.70, 0.0, -0.40), "right": Vector3(-0.40, 2.35, 1.40), "left": Vector3(0.30, 2.20, 0.95), "rope": Vector3(-0.2, 0.3, 4.5)},
	# The haul: back on the rope as on a mooring, hand over hand.
	"haul0": {"bend": [-18, -22, -14, -2], "sink": 0.25, "rf": Vector3(-0.58, 0.0, 0.95), "lf": Vector3(0.66, 0.0, -0.50), "right": Vector3(-0.20, 2.05, 1.60), "left": Vector3(0.28, 1.85, 0.45), "rope": Vector3(0.0, 0.25, 4.6), "chin": -10},
	"haul1": {"bend": [-16, -20, -12, 0], "sink": 0.22, "rf": Vector3(-0.58, 0.0, 0.95), "lf": Vector3(0.66, 0.0, -0.50), "right": Vector3(-0.25, 1.85, 0.50), "left": Vector3(0.25, 2.10, 1.55), "rope": Vector3(0.0, 0.25, 4.6), "chin": -6},
	"haul2": {"bend": [-22, -26, -18, -4], "sink": 0.30, "rf": Vector3(-0.58, 0.0, 1.05), "lf": Vector3(0.66, 0.0, -0.55), "right": Vector3(-0.22, 1.95, 1.10), "left": Vector3(0.22, 1.90, 0.70), "rope": Vector3(0.0, 0.25, 4.6), "chin": -14},
	# Blown: hands on his knees, the net still on him.
	"blown0": {"bend": [34, 40, 30, 16], "sink": 0.35, "rf": Vector3(-0.72, 0.0, 0.30), "lf": Vector3(0.72, 0.0, -0.10), "right": Vector3(-0.70, 1.00, 0.62), "left": Vector3(0.72, 1.05, 0.40), "heap": true, "jaw": 0.8, "chin": -14},
	"blown1": {"bend": [38, 44, 34, 20], "sink": 0.38, "rf": Vector3(-0.72, 0.0, 0.30), "lf": Vector3(0.72, 0.0, -0.10), "right": Vector3(-0.70, 0.98, 0.62), "left": Vector3(0.72, 1.02, 0.40), "heap": true, "jaw": 0.3, "chin": -8},
	# Warded: behind his net, held up before him like a wall.
	"ward0": {"bend": [4, 6, 10, 8], "rf": Vector3(-0.75, 0.0, 0.25), "lf": Vector3(0.75, 0.0, -0.15), "right": Vector3(-1.05, 3.45, 1.15), "left": Vector3(1.00, 3.35, 1.20), "spread": true, "wave": 0.0, "chin": -6},
	"ward1": {"bend": [5, 7, 11, 8], "bob": 0.04, "rf": Vector3(-0.75, 0.0, 0.25), "lf": Vector3(0.75, 0.0, -0.15), "right": Vector3(-1.08, 3.38, 1.18), "left": Vector3(1.04, 3.45, 1.14), "spread": true, "wave": 0.5, "chin": -6},
	# Spent: on his knees, the net in a heap beside him.
	"spent0": {"kneel": true, "bend": [30, 34, 30, 30], "rf": Vector3(-0.60, 0.0, -0.75), "lf": Vector3(0.62, 0.0, -0.70), "right": Vector3(-0.75, 0.95, 0.85), "left": Vector3(0.80, 0.90, 0.80), "pile": true, "jaw": 0.5, "chin": 16},
	"spent1": {"kneel": true, "bend": [34, 38, 34, 34], "rf": Vector3(-0.60, 0.0, -0.75), "lf": Vector3(0.62, 0.0, -0.70), "right": Vector3(-0.75, 0.90, 0.85), "left": Vector3(0.80, 0.85, 0.80), "pile": true, "jaw": 0.1, "chin": 22},
	"flinch": {"bend": [-14, -20, -18, -8], "twist": 14, "rf": Vector3(-0.70, 0.0, 0.45), "lf": Vector3(0.70, 0.0, -0.35), "right": Vector3(-1.75, 2.95, 0.30), "left": Vector3(1.45, 3.45, 0.50), "open": 0.1, "heap": true, "jaw": 0.8, "chin": -18, "hat": Vector3(0.05, 0.30, -0.20)},
	# He staggers, goes down on his knees, falls on his face, and the net comes down over him.
	"fall0": {"bend": [-22, -28, -24, -16], "sink": 0.2, "rf": Vector3(-0.70, 0.25, 0.85), "lf": Vector3(0.75, 0.0, 0.20), "right": Vector3(-1.75, 3.35, -0.20), "left": Vector3(1.70, 3.60, 0.00), "open": 0.0, "heap": true, "jaw": 1.0, "chin": -28, "hat": Vector3(0.0, 0.55, -0.70)},
	"fall1": {"kneel": true, "bend": [44, 52, 44, 30], "sink": 0.1, "rf": Vector3(-0.60, 0.0, -0.75), "lf": Vector3(0.62, 0.0, -0.70), "right": Vector3(-1.05, 0.25, 1.35), "left": Vector3(0.95, 0.25, 1.25), "open": 0.3, "jaw": 0.6, "chin": 10, "pile": true, "bare": true},
	"fall2": {"down": 0.0},
	"fall3": {"down": 1.0},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]
		"entrance":
			if t < 0.20:
				return ["glare0", 0.0, 0.5]
			if t < 0.72:
				return ["shake0" if beat % 4 < 2 else "shake1", 0.0, 0.4]
			return ["glare1" if t < 0.86 else "walk1", 0.0, 0.4]
		"cast_mark":
			# The net leaves his hands at 0.35 (net_caster.gd flies it from there).
			if t < 0.35:
				return ["measure0" if beat % 6 < 3 else "measure1", 0.0, 0.8]
			return ["throw0" if t < 0.52 else "throw1" if t < 0.78 else "payout", 0.0, 1.0]
		"cast_throw":
			return ["snap", 0.0, 1.0]
		"haul":
			return ["haul%d" % posmod(beat / 3, 3), 0.0, 1.0]
		"recover":
			return ["blown%d" % posmod(beat / 5, 2), 0.0, 0.5]
		"ward":
			return ["ward%d" % posmod(beat / 4, 2), 0.0, 0.4]
		"exhausted":
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.20 else "fall1" if t < 0.42 else "fall2" if t < 0.62 else "fall3", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	if p.has("down"):
		_fallen(k, float(p.down))
		return k
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (1.0 if kneel else 1.72) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.60, 0.60, 0.42, 0.20], p.bend, p.get("sway", []))
	_legs(k, hip, p, kneel)
	var hem := hip + Vector3(0, -0.50, 0.04)
	var h := Knife.Hide.new([hem] + pts, [Vector2(0.84, 0.78), Vector2(0.76, 0.68), Vector2(0.82, 0.74), Vector2(0.92, 0.70), Vector2(1.04, 0.64), Vector2(0.34, 0.32)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			# Oilskin stiff with wet: a few heavy creases low, the hump of a back that pulls.
			var low := clampf(1.0 - u / 1.8, 0.0, 1.0)
			var hump := smoothstep(3.2, 4.3, u) * (1.0 - smoothstep(4.6, 5.4, u)) * maxf(0.0, -cos(a)) * 0.18
			return 1.0 + low * (0.09 * cos(a * 5.0 + 0.4) + 0.05 * cos(a * 9.0 + 1.1)) + hump)
	k.skin(k.dark, h, 22, INK)
	k.rags(k.dark, h, 0.04, [[0.4, 0.22, 0.16], [1.3, 0.24, 0.26], [2.3, 0.22, 0.12], [3.2, 0.24, 0.30], [4.2, 0.22, 0.14], [5.2, 0.24, 0.22]], INK, 0.5)
	# The wet on it: long thin knives of light, longest where the smock turns, none alike.
	for c: Array in [[4.3, 0.85, 0.9, 0.62, 0.09], [4.15, 5.50, 2.6, 5.66, 0.06], [4.0, PI + 0.2, 1.4, PI + 0.32, 0.075]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_head(k, pts, h, p)
	var heap: bool = p.get("heap", false)
	if heap:
		_heap(k, h)
	if p.get("pile", false):
		_pile(k, Vector3(1.55, 0.0, 0.55), 1.0)
	_arms(k, h, p)
	return k


## Short thick legs set wide, in sea boots to the knee, their tops turned down.
static func _legs(k: Knife, hip: Vector3, p: Dictionary, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = (p.rf if s == 0 else p.lf) + Vector3(0, 0.14, 0)
		var from := hip + Vector3(side * 0.40, -0.10, 0.0)
		var bend := Vector3(side * 0.35, -0.6 if kneel else 0.0, 1.0)
		var knee := k.limb(k.dark, from, ankle, Vector2(0.92, 0.86), bend, [0.33, 0.31, 0.27, 0.25, 0.20], DARK, 7)
		var shin := (ankle - knee).normalized()
		# The boot: from the ankle to below the knee, its top folded over and lit.
		var top := knee.lerp(ankle, 0.14)
		k.dark.tube([ankle - shin * 0.04, ankle.lerp(top, 0.5), top], [0.24, 0.26, 0.29], INK, 8)
		k.dark.tube([top - shin * 0.02, top - shin * 0.14], [0.36, 0.33], INK, 9)
		var front := Vector3.BACK - shin * shin.z
		front = front.normalized() if front.length_squared() > 0.02 else Vector3.UP
		k.sliver(top - shin * 0.06 + front * 0.36 - Vector3(side * 0.12, 0, 0), top - shin * 0.08 + front * 0.30 + Vector3(side * 0.18, 0, 0), 0.06, front)
		k.sliver(ankle.lerp(top, 0.85) + front * 0.27, ankle.lerp(top, 0.25) + front * 0.25, 0.05, front)
		var toe := Vector3(side * 0.18, -0.9 if kneel else 0.0, -0.4 if kneel else 1.0).normalized()
		var sole := ankle - Vector3(0, 0.08, 0)
		k.dark.tube([sole - toe * 0.18, sole + toe * 0.10, sole + toe * 0.38], [0.20, 0.22, 0.15], INK, 7)


## The sou'wester and the face under it: a black hole with two eyes, a beard like a
## wet mop, and when he gasps a mouth.
static func _head(k: Knife, pts: Array, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.6)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3.BACK
	flat = flat.normalized()
	var left := Vector3.UP.cross(flat)
	var chin := deg_to_rad(float(p.get("chin", 0.0)))
	var face := flat * cos(chin) - Vector3.UP * sin(chin)
	var up := face.cross(left)
	var c := neck + up * 0.26 + face * 0.12
	var head := Knife.Hide.new([c - up * 0.24 + face * 0.02, c, c + up * 0.20, c + up * 0.30],
		[Vector2(0.28, 0.26), Vector2(0.33, 0.31), Vector2(0.30, 0.28), Vector2(0.14, 0.13)], 0.0, 2, Callable(), face)
	k.skin(k.dark, head, 12, INK)
	k.slits(c + face * 0.32 + up * 0.04, (face + up * 0.3).normalized(), left, 0.09, 0.12, BONE, 0.30)
	# The beard: a wet black mop down to his chest, a few strands lit.
	var beard := Knife.Hide.new([c - up * 0.06 + face * 0.22, c - up * 0.34 + face * 0.34, c - up * 0.66 + face * 0.36, c - up * 0.98 + face * 0.28],
		[Vector2(0.36, 0.22), Vector2(0.40, 0.26), Vector2(0.32, 0.20), Vector2(0.10, 0.07)], 0.0, 2,
		func(u: float, a: float) -> float: return 1.0 + 0.16 * cos(a * 4.0 + u * 1.7) * smoothstep(0.5, 2.0, u), face)
	k.skin(k.dark, beard, 10, INK)
	k.rags(k.dark, beard, 2.3, [[-0.7, 0.32, 0.30], [0.1, 0.30, 0.42], [0.9, 0.30, 0.26]], INK, 0.1)
	for c2: Array in [[0.4, 0.55, 2.4, 0.35, 0.055], [0.6, -0.45, 2.1, -0.30, 0.045]]:
		k.gouge(beard, Vector2(c2[0], c2[1]), Vector2(c2[2], c2[3]), c2[4], BONE, 0.0, 0.03)
	var jaw: float = p.get("jaw", 0.0)
	if jaw > 0.05:
		var m := c + face * 0.36 - up * 0.13
		k.marks.quad(m - left * 0.09, m + left * 0.08, m + left * 0.05 - up * (0.05 + 0.10 * jaw), m - left * 0.06 - up * (0.05 + 0.09 * jaw), RED, m - face)
	_hat(k, c + up * 0.14 + p.get("hat", Vector3.ZERO), up, face, left)


## A sou'wester: a low crown, the brim short before and long behind, its flap down
## his neck; wet light along the front of the brim.
static func _hat(k: Knife, at: Vector3, up: Vector3, face: Vector3, left: Vector3) -> void:
	var crown := Knife.Hide.new([at, at + up * 0.18, at + up * 0.30, at + up * 0.36], [0.37, 0.35, 0.26, 0.10], 0.0, 2, Callable(), face)
	k.skin(k.dark, crown, 14, INK)
	var n := 16
	var rim := []
	var base := []
	for i in n + 1:
		var a := TAU * i / float(n)
		var behind := pow(maxf(0.0, -cos(a)), 1.3)
		var way := face * cos(a) + left * sin(a)
		base.append(at + way * 0.36 + up * 0.02)
		var before := maxf(0.0, cos(a))
		rim.append(at + way * (0.56 - 0.14 * before + 0.46 * behind) + up * (0.22 * before * before - 0.42 * behind))
	for i in n:
		for d: float in [0.035, -0.035]:
			k.dark.quad(base[i] + up * d, rim[i] + up * d, rim[i + 1] + up * d, base[i + 1] + up * d, INK, at - up * (d * 20.0))
		k.dark.quad(rim[i] + up * 0.035, rim[i + 1] + up * 0.035, rim[i + 1] - up * 0.035, rim[i] - up * 0.035, INK, at)
	k.sliver(rim[14] + up * 0.06 + face * 0.03, rim[2] + up * 0.06 + face * 0.03, 0.075, (up + face).normalized(), BONE, face * 0.06)
	k.gouge(crown, Vector2(0.4, 0.9), Vector2(1.6, 1.3), 0.055, BONE, 0.0, 0.02)


## The net over his left shoulder: a heavy black heap, a few of its meshes cut in
## bone, and a fold of it hanging down his side to the knee with lead on its rim.
static func _heap(k: Knife, h: Knife.Hide) -> void:
	var path := [h.at(2.7, 0.75, 0.22), h.at(3.6, 0.95, 0.34), h.at(4.4, 1.45, 0.40), h.at(3.9, 2.15, 0.34), h.at(2.8, 2.55, 0.28), h.at(1.6, 2.45, 0.30)]
	var lump := Knife.Hide.new(path, [0.24, 0.34, 0.42, 0.40, 0.34, 0.26], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.16 * cos(a * 3.0 + u * 2.3) + 0.08 * cos(a * 7.0 + u))
	k.skin(k.dark, lump, 12, INK_FAR)
	for c: Array in [[0.8, 0.3, 2.2, 1.2, 0.07], [1.2, -0.6, 2.4, 0.5, 0.06], [2.0, 1.0, 3.0, 0.1, 0.065]]:
		k.gouge(lump, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.04)
	# The fold that hangs down his left side to the knee, its lead swinging.
	var top := [h.at(3.0, 0.55, 0.30), h.at(3.6, 1.05, 0.40), h.at(3.9, 1.50, 0.40), h.at(3.4, 1.95, 0.34)]
	var out := (h.out(2.0, PI * 0.42) + Vector3.BACK * 0.9).normalized()
	var low := []
	for i in 4:
		low.append((top[i] as Vector3) + Vector3(0.55 + 0.20 * i, -2.0 + 0.20 * i - 0.18 * (i % 2), 0.45 - 0.18 * i))
	_hang(k, top, low, out, 0.2)


## A sheet of net hanging from `top` to `low`: black, a few meshes cut, lead on its rim.
static func _hang(k: Knife, top: Array, low: Array, face: Vector3, wave: float) -> void:
	var cols := top.size() - 1
	var rows := 4
	var sheet := []
	for r in rows + 1:
		var line := []
		var y := r / float(rows)
		for c in cols + 1:
			var at: Vector3 = (top[c] as Vector3).lerp(low[c], y)
			at += face * sin(y * 3.0 + c * 1.7 + wave * TAU) * 0.10 * y
			line.append(at)
		sheet.append(line)
	for r in rows:
		for c in cols:
			var mid: Vector3 = (sheet[r][c] + sheet[r + 1][c + 1]) * 0.5
			for d: float in [0.04, -0.04]:
				k.dark.quad(sheet[r][c] + face * d, sheet[r][c + 1] + face * d, sheet[r + 1][c + 1] + face * d, sheet[r + 1][c] + face * d, INK_FAR, mid - face * d * 10.0)
	for c in cols:
		k.dark.quad(sheet[rows][c] + face * 0.04, sheet[rows][c + 1] + face * 0.04, sheet[rows][c + 1] - face * 0.04, sheet[rows][c] - face * 0.04, INK_FAR, sheet[rows - 1][c])
	for c in cols + 1:
		for r in rows:
			if r == 0 or c in [0, cols]:
				var a: Vector3 = sheet[r][c]
				var b: Vector3 = sheet[r + 1][c]
				k.dark.quad(a + face * 0.04, b + face * 0.04, b - face * 0.04, a - face * 0.04, INK_FAR, (a + b) * 0.5 - (sheet[rows][cols] - sheet[0][0]).normalized() * 0.5)
	# Its meshes: a few long cords, two ways, never evenly spaced.
	for c: Array in [[0.10, 0.0, 0.75, 1.0, 0.045], [0.45, 0.0, 1.0, 0.75, 0.04], [0.0, 0.40, 0.55, 1.0, 0.04], [0.85, 0.0, 0.25, 1.0, 0.045], [0.55, 0.0, 0.0, 0.70, 0.04], [1.0, 0.30, 0.62, 1.0, 0.04], [0.0, 0.78, 0.18, 1.0, 0.035]]:
		var a := _sheet_at(sheet, rows, cols, c[0], c[1]) + face * 0.07
		var b := _sheet_at(sheet, rows, cols, c[2], c[3]) + face * 0.07
		k.sliver(a, b, c[4], face, BONE)
	# Lead on the rim, each of its own size.
	var leads := [0.11, 0.08, 0.12, 0.07, 0.10, 0.09, 0.12]
	for i in leads.size():
		var x := (i + 0.3 + 0.25 * sin(i * 2.3)) / leads.size()
		var at := _sheet_at(sheet, rows, cols, x, 1.0) + face * 0.06
		var along := (_sheet_at(sheet, rows, cols, minf(1.0, x + 0.05), 1.0) - _sheet_at(sheet, rows, cols, maxf(0.0, x - 0.05), 1.0)).normalized()
		k.marks.tube([at - along * float(leads[i]), at, at + along * float(leads[i])], [0.06, 0.085, 0.06], TRIM, 6)


## A cord of the net lit along a sheet that is not flat: fat in its middle, gone at its ends.
static func _cord(k: Knife, sheet: Array, rows: int, cols: int, from: Vector2, to: Vector2, width: float) -> void:
	var n := 10
	var last := []
	for i in n + 1:
		var t := i / float(n)
		var at := _sheet_at(sheet, rows, cols, lerpf(from.x, to.x, t), lerpf(from.y, to.y, t)) + Vector3(0, 0.05, 0)
		var ahead := _sheet_at(sheet, rows, cols, lerpf(from.x, to.x, minf(1.0, t + 0.05)), lerpf(from.y, to.y, minf(1.0, t + 0.05))) - _sheet_at(sheet, rows, cols, lerpf(from.x, to.x, maxf(0.0, t - 0.05)), lerpf(from.y, to.y, maxf(0.0, t - 0.05)))
		var across := Vector3.UP.cross(ahead).normalized() * width * Knife.BOLD * sin(PI * pow(t, 0.7))
		var now := [at - across, at + across]
		if i:
			k.marks.quad(last[0], now[0], now[1], last[1], BONE, at - Vector3.UP)
		last = now


static func _sheet_at(sheet: Array, rows: int, cols: int, x: float, y: float) -> Vector3:
	var fx := clampf(x, 0.0, 1.0) * cols
	var fy := clampf(y, 0.0, 1.0) * rows
	var c := mini(int(fx), cols - 1)
	var r := mini(int(fy), rows - 1)
	var top: Vector3 = (sheet[r][c] as Vector3).lerp(sheet[r][c + 1], fx - c)
	var low: Vector3 = (sheet[r + 1][c] as Vector3).lerp(sheet[r + 1][c + 1], fx - c)
	return top.lerp(low, fy - r)


## The net in a heap on the stone: black, lead showing, a cord or two lit.
static func _pile(k: Knife, at: Vector3, size: float) -> void:
	var pile := Knife.Hide.new([at + Vector3(0, 0.04, 0), at + Vector3(0.05, 0.30 * size, 0.02), at + Vector3(0.08, 0.52 * size, 0.0)], [Vector2(0.95, 0.75) * size, Vector2(0.70, 0.55) * size, Vector2(0.22, 0.18) * size], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.18 * cos(a * 4.0 + u * 2.0) + 0.10 * cos(a * 9.0 + 0.6), Vector3.BACK)
	k.skin(k.dark, pile, 16, INK_FAR)
	for c: Array in [[0.4, 0.3, 1.5, 1.2, 0.06], [0.3, -0.8, 1.4, 0.1, 0.05], [0.5, 2.0, 1.6, 2.9, 0.05]]:
		k.gouge(pile, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.04)
	for c: Array in [[0.4, 0.10], [1.2, 0.08], [2.6, 0.12], [4.0, 0.09], [5.3, 0.11]]:
		var p := pile.at(0.15, c[0], 0.05)
		var o := pile.out(0.15, c[0])
		var along := Vector3.UP.cross(o).normalized()
		k.marks.tube([p - along * float(c[1]), p, p + along * float(c[1])], [0.06, 0.085, 0.06], TRIM, 6)


## His arms: big hands, oilskin sleeves lit along their tops, the haul rope wound
## about the right forearm. The left holds the net on his shoulder, or what he hauls.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(3.6)
	var elbows := []
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var from := h.at(4.0, side * PI * 0.5, -0.20)
		var to: Vector3 = p.right if s == 0 else p.left
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.3).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.0, 0.95), bend, [0.31, 0.27, 0.25, 0.28, 0.30], INK, 8)
		elbows.append(elbow)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		var lift := Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y
		lift = lift.normalized() if lift.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.2) + lift * 0.28, from.lerp(elbow, 0.9) + lift * 0.25, 0.06 if s else 0.07, lift)
		var grip: bool = p.has("rope") or p.get("spread", false) or p.get("bundle", false) or (s == 1 and p.get("heap", false))
		k.hand(k.dark, to + way * 0.06, way, up, 0.95, 0.85 if grip else float(p.get("open", 0.55)), INK, 0.3, side)
	var right: Vector3 = p.right
	var left: Vector3 = p.left
	_coil(k, elbows[0], right, not p.has("rope"))
	if p.has("rope"):
		# The haul rope runs out of his right fist to what he has caught.
		var end: Vector3 = p.rope
		var mid := right.lerp(end, 0.5) + Vector3(0, -0.12 - 0.05 * (end - right).length(), 0)
		k.pale.tube(Knife.curve([right, mid, end], 4), Knife.taper(0.06, 0.05, 9), LINEN, 5)
		if (left - right).length() > 0.3 and (end - left).length() < (end - right).length() + 0.4:
			k.pale.tube([left + (end - left).normalized() * -0.3, left, left.lerp(end, 0.2)], [0.055, 0.06, 0.06], LINEN, 5)
	if p.get("spread", false):
		var top := [right + Vector3(-0.10, 0.04, 0.12), right.lerp(left, 0.5) + Vector3(0, -0.22, 0.08), left + Vector3(0.10, 0.04, 0.12)]
		var low := [Vector3(right.x - 0.35, 0.55, right.z + 0.35), Vector3((right.x + left.x) * 0.5, 0.30, (right.z + left.z) * 0.5 + 0.55), Vector3(left.x + 0.35, 0.50, left.z + 0.35)]
		_hang(k, top, low, Vector3(0, 0.25, 1).normalized(), float(p.get("wave", 0.0)))
	if p.get("bundle", false):
		var at := right.lerp(left, 0.5) + Vector3(0, -0.25, 0.05)
		var bundle := Knife.Hide.new([at + Vector3(0, -0.85, 0), at + Vector3(0.05, -0.35, 0.05), at + Vector3(0, 0.15, 0.0), at + Vector3(0, 0.35, 0)], [0.22, 0.48, 0.40, 0.12], 0.0, 3,
			func(u: float, a: float) -> float: return 1.0 + 0.20 * cos(a * 3.0 + u * 2.5) + 0.07 * cos(a * 7.0))
		k.skin(k.dark, bundle, 12, INK_FAR)
		k.gouge(bundle, Vector2(0.5, 0.4), Vector2(2.2, 1.3), 0.06, BONE, 0.0, 0.04)
		k.gouge(bundle, Vector2(0.7, -0.7), Vector2(2.0, 0.2), 0.05, BONE, 0.0, 0.04)
		for c: Array in [[0.3, 0.6, 0.11], [0.15, 2.2, 0.08], [0.25, 3.9, 0.12], [0.2, 5.2, 0.09]]:
			var q := bundle.at(c[0], c[1], 0.04)
			var along := Vector3.UP.cross(bundle.out(c[0], c[1])).normalized()
			k.marks.tube([q - along * float(c[2]), q, q + along * float(c[2])], [0.06, 0.085, 0.06], TRIM, 6)


## The haul rope wound about his forearm, three turns, and a bight of it hanging.
static func _coil(k: Knife, elbow: Vector3, wrist: Vector3, bight: bool) -> void:
	var way := (wrist - elbow).normalized()
	var side := way.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.5:
		side = Vector3.RIGHT
	var up := side.cross(way)
	for i in 3:
		var at := elbow.lerp(wrist, 0.30 + 0.20 * i)
		var ring := []
		for j in 9:
			var a := TAU * j / 8.0
			ring.append(at + (side * cos(a) + up * sin(a)) * (0.33 - 0.02 * i) + way * 0.04 * sin(a + i))
		k.pale.tube(ring, Knife.taper(0.055, 0.055, 9), LINEN, 5)
	if bight:
		var a := elbow.lerp(wrist, 0.45) - up * 0.30
		var b := elbow.lerp(wrist, 0.75) - up * 0.30
		var low := (a + b) * 0.5 + Vector3(0, -0.85, 0) + side * 0.12
		k.pale.tube(Knife.curve([a, a.lerp(low, 0.6) - way * 0.12, low, b.lerp(low, 0.6) + way * 0.12, b], 3), Knife.taper(0.055, 0.055, 13), LINEN, 5)


## Face down on the stone, his arms out, the sou'wester rolled off; at the last his
## own net comes down over him.
static func _fallen(k: Knife, over: float) -> void:
	var body := Knife.Hide.new([Vector3(-1.30, 0.30, 0.05), Vector3(-0.95, 0.46, 0.0), Vector3(-0.30, 0.56, 0.0), Vector3(0.35, 0.50, 0.02), Vector3(0.85, 0.40, 0.0)],
		[Vector2(0.30, 0.24), Vector2(0.92, 0.44), Vector2(0.86, 0.52), Vector2(0.80, 0.46), Vector2(0.76, 0.36)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.05 * cos(a * 5.0 + u * 1.3), Vector3.UP)
	k.skin(k.dark, body, 18, INK)
	for c: Array in [[1.2, 0.5, 3.2, 0.35, 0.08], [1.6, -0.6, 3.4, -0.5, 0.06]]:
		k.gouge(body, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle := Vector3(2.15 + 0.15 * s, 0.32, side * 0.55)
		k.limb(k.dark, Vector3(0.85, 0.40, side * 0.34), ankle, Vector2(0.85, 0.80), Vector3(0, 1, 0), [0.30, 0.28, 0.26, 0.26, 0.24], DARK, 7)
		k.dark.tube([ankle + Vector3(-0.35, 0, 0), ankle, ankle + Vector3(0.08, -0.12, 0)], [0.27, 0.25, 0.22], INK, 8)
		k.dark.tube([ankle + Vector3(0.05, -0.10, 0), ankle + Vector3(0.08, -0.30, side * 0.05)], [0.20, 0.14], INK, 7)
		var to := Vector3(-1.55 + 0.25 * s, 0.16, side * 1.75)
		var elbow := k.limb(k.dark, Vector3(-0.95, 0.50, side * 0.80), to, Vector2(0.95, 0.90), Vector3(0, 1, 0), [0.29, 0.26, 0.24, 0.27, 0.29], INK, 8)
		k.hand(k.dark, to + (to - elbow).normalized() * 0.06, (to - elbow).normalized(), Vector3.UP, 0.92, 0.35, INK, 0.45, side)
		if s == 0:
			_coil(k, elbow, to, false)
	# The head turned on its cheek, the beard spread on the stone.
	var cheek := Vector3(-1.62, 0.34, 0.12)
	var head := Knife.Hide.new([cheek + Vector3(0.20, 0, 0), cheek, cheek + Vector3(-0.24, 0.0, 0.0)], [0.26, 0.32, 0.20], 0.0, 2, Callable(), Vector3.UP)
	k.skin(k.dark, head, 12, INK)
	k.plate(k.dark, [Vector2(-0.05, -0.35), Vector2(0.30, -0.42), Vector2(0.62, -0.20), Vector2(0.72, 0.10), Vector2(0.40, 0.30), Vector2(0.05, 0.25)], Transform3D(Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN), cheek + Vector3(-0.05, -0.20, 0.10)), 0.10, INK)
	k.slits(cheek + Vector3(0.0, 0.22, 0.26), Vector3(0, 0.8, 0.6).normalized(), Vector3.LEFT, 0.07, 0.10, BONE, 0.0)
	if over < 0.5:
		_pile(k, Vector3(1.05, 0.0, 1.55), 0.85)
		return
	# His net over him, its lead in a ring on the stone.
	var rows := 4
	var cols := 6
	var sheet := []
	for r in rows + 1:
		var line := []
		for c2 in cols + 1:
			var u := lerpf(-0.4, 4.6, r / float(rows))
			var a := lerpf(-1.75, 1.75, c2 / float(cols))
			var at := body.at(clampf(u, 0.0, 4.0), a, 0.10 + 0.06 * sin(c2 * 1.9 + r * 0.7))
			if u < 0.0 or u > 4.0:
				at.x += (u - clampf(u, 0.0, 4.0)) * 0.55
				at.y = 0.12 + 0.18 * (1.0 - absf(a) / 1.75)
			at.y = maxf(at.y, 0.06)
			line.append(at)
		sheet.append(line)
	for r in rows:
		for c2 in cols:
			var mid: Vector3 = (sheet[r][c2] + sheet[r + 1][c2 + 1]) * 0.5
			k.dark.quad(sheet[r][c2], sheet[r][c2 + 1], sheet[r + 1][c2 + 1], sheet[r + 1][c2], INK_FAR, mid - Vector3.UP)
	for c2: Array in [[0.05, 0.0, 0.8, 1.0, 0.06], [0.4, 0.0, 1.0, 0.6, 0.055], [0.0, 0.5, 0.6, 1.0, 0.05], [0.9, 0.0, 0.2, 1.0, 0.06], [0.62, 0.0, 0.0, 0.85, 0.05]]:
		_cord(k, sheet, rows, cols, Vector2(c2[0], c2[1]), Vector2(c2[2], c2[3]), c2[4])
	for i in 9:
		var t := (i + 0.5) / 9.0
		var x := 0.0 if i < 2 else 1.0 if i > 6 else (t - 0.2) / 0.6
		var y := t / 0.22 if i < 2 else (1.0 - (t - 0.78) / 0.22) if i > 6 else (0.0 if i % 2 == 0 else 1.0)
		var at := _sheet_at(sheet, rows, cols, x, clampf(y, 0.0, 1.0)) + Vector3(0, 0.04, 0)
		k.marks.tube([at - Vector3(0.09, 0, 0.03), at, at + Vector3(0.09, 0, 0.03)], [0.06, 0.085, 0.06], TRIM, 6)
