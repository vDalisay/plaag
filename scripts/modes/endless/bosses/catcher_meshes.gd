extends RefCounted
## The Rat-catcher: a man lost under a heap of tails, stooped beneath a cage that
## is fuller than he is, who walks with his nose to the ground as his dogs do.
## Right is -X. Vectors are metres from his feet, +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.085
const SHOWN := ["taunt0", "walk0", "slam", "walk2", "spent0", "ward0", "whistle0", "bait"]

## bend: loin, chest, neck. right and left: his hands. pole: where it runs from
## the right hand (out to the jaws); off: the left hand holds it too. hat: how far
## it is thrown back. flare: how far the tails on it fly.
const POSES := {
	"walk0": {"bend": [34, 62, 96], "step": 0.50, "bob": 0.0, "right": Vector3(-1.25, 1.35, 0.85), "pole": Vector3(0.10, -0.55, 0.85), "left": Vector3(1.05, 0.75, 0.7), "twist": -8},
	"walk1": {"bend": [28, 54, 90], "step": 0.10, "bob": 0.12, "right": Vector3(-1.30, 1.50, 0.75), "pole": Vector3(0.08, -0.45, 0.9), "left": Vector3(1.10, 0.85, 0.4), "twist": -2, "flare": 0.25},
	"walk2": {"bend": [36, 66, 98], "step": -0.50, "bob": 0.0, "right": Vector3(-1.20, 1.30, 0.95), "pole": Vector3(0.10, -0.55, 0.85), "left": Vector3(1.10, 0.85, 0.0), "twist": 8},
	"walk3": {"bend": [28, 54, 90], "step": -0.10, "bob": 0.12, "right": Vector3(-1.30, 1.50, 0.75), "pole": Vector3(0.08, -0.45, 0.9), "left": Vector3(1.10, 0.85, 0.4), "twist": 2, "flare": 0.25},
	# The hat goes up, and there is somebody under it.
	"lift0": {"bend": [40, 72, 104], "step": 0.15, "right": Vector3(-1.2, 1.5, 0.8), "pole": Vector3(0.05, 1, 0.1), "left": Vector3(0.75, 2.05, 1.35), "hat": -0.25},
	"lift1": {"bend": [4, 10, 24], "step": 0.2, "wide": 0.15, "right": Vector3(-1.75, 2.1, 0.5), "pole": Vector3(-0.35, 1, 0.1), "left": Vector3(0.95, 3.2, 0.75), "hat": 0.55, "flare": 0.7, "jaw": true},
	"whistle0": {"bend": [-12, -8, 6], "step": 0.3, "right": Vector3(-2.0, 2.6, -0.1), "pole": Vector3(-0.55, 0.85, -0.2), "left": Vector3(0.22, 2.62, 1.0), "hat": 0.5, "flare": 0.55},
	"whistle1": {"bend": [-18, -16, -4], "step": 0.3, "bob": 0.06, "right": Vector3(-2.1, 2.9, -0.2), "pole": Vector3(-0.7, 0.75, -0.2), "left": Vector3(0.22, 2.66, 0.85), "hat": 0.7, "flare": 1.0},
	"bait": {"bend": [62, 88, 104], "step": 0.75, "sink": 0.55, "right": Vector3(-1.45, 1.0, -0.2), "pole": Vector3(-0.35, 0.35, -0.9), "left": Vector3(0.55, 0.22, 2.35), "reach": true},
	"bait1": {"bend": [52, 78, 100], "step": 0.75, "sink": 0.45, "right": Vector3(-1.45, 1.1, -0.2), "pole": Vector3(-0.35, 0.35, -0.9), "left": Vector3(0.50, 0.45, 2.05), "reach": true},
	# One of yours, by the tail.
	"taunt0": {"bend": [-10, -10, 4], "step": 0.3, "wide": 0.15, "right": Vector3(-1.5, 1.7, 0.4), "pole": Vector3(-0.2, 1, -0.15), "left": Vector3(1.65, 3.55, 0.75), "hat": 0.5, "flare": 0.5, "catch": 0.25, "jaw": true},
	"taunt1": {"bend": [2, 6, 18], "step": 0.3, "wide": 0.15, "bob": -0.08, "right": Vector3(-1.5, 1.6, 0.5), "pole": Vector3(-0.2, 1, -0.10), "left": Vector3(1.85, 3.25, 0.95), "hat": 0.35, "flare": 0.2, "catch": -0.35, "jaw": true},
	# The pole comes round with its jaws.
	"gather": {"bend": [20, 34, 60], "step": -0.55, "sink": 0.15, "twist": -48, "right": Vector3(-1.5, 2.0, -0.8), "pole": Vector3(-0.75, 0.35, -0.75), "off": -0.75},
	"hold": {"bend": [-16, -18, 4], "step": -0.6, "twist": -58, "right": Vector3(-1.25, 2.9, -1.0), "pole": Vector3(-0.72, 0.60, -0.62), "off": -0.7, "hat": 0.35, "flare": 0.6},
	"hold1": {"bend": [-20, -22, 0], "step": -0.6, "twist": -62, "right": Vector3(-1.20, 3.0, -1.1), "pole": Vector3(-0.68, 0.66, -0.64), "off": -0.7, "hat": 0.45, "flare": 0.8},
	"slam": {"bend": [52, 76, 98], "step": 0.7, "sink": 0.35, "fore": 0.25, "twist": 40, "right": Vector3(0.35, 1.0, 1.75), "pole": Vector3(0.35, -0.16, 0.95), "off": -0.8, "flare": 1.0, "shut": true},
	"slam1": {"bend": [40, 64, 92], "step": 0.65, "sink": 0.28, "fore": 0.15, "twist": 58, "right": Vector3(0.75, 1.1, 1.3), "pole": Vector3(0.95, -0.14, 0.35), "off": -0.8, "flare": 0.6, "shut": true},
	# Wards: the cage set down, the pole stood with a lantern on it.
	"ward0": {"bend": [4, 10, 30], "step": 0.1, "wide": 0.3, "sink": 0.1, "right": Vector3(-2.0, 2.7, 0.75), "pole": Vector3(-0.26, 1, 0.02), "lantern": true, "left": Vector3(2.1, 2.5, 0.8), "hat": 0.25, "flare": 0.8, "open": 0.1},
	"ward1": {"bend": [0, 4, 22], "step": 0.1, "wide": 0.3, "right": Vector3(-2.0, 2.9, 0.70), "pole": Vector3(-0.34, 1, 0.02), "lantern": true, "left": Vector3(2.0, 2.9, 0.6), "hat": 0.35, "flare": 1.1, "open": 0.1},
	# Spent: down, the hat off a bald skull, the cage gaping over him.
	"spent0": {"bend": [38, 66, 104], "kneel": true, "right": Vector3(-1.15, 0.22, 1.35), "left": Vector3(1.15, 0.22, 1.25), "bare": true, "gape": 0.9, "open": 0.15, "dropped": true},
	"spent1": {"bend": [46, 74, 112], "kneel": true, "right": Vector3(-1.20, 0.22, 1.35), "left": Vector3(1.20, 0.22, 1.25), "bare": true, "gape": 0.7, "open": 0.1, "dropped": true},
	"flinch": {"bend": [-14, -24, -10], "step": -0.45, "fore": -0.2, "twist": 22, "right": Vector3(-1.9, 2.3, 0.3), "pole": Vector3(-0.6, 0.6, 0.2), "left": Vector3(1.7, 2.6, 0.3), "hat": 0.7, "flare": 1.0, "open": 0.1},
	# The cage has him in the end.
	"fall0": {"bend": [-22, -30, -20], "step": -0.3, "right": Vector3(-1.9, 2.9, -0.2), "left": Vector3(1.9, 2.9, -0.1), "bare": true, "flyhat": Vector3(0.5, 4.3, -0.6), "open": 0.1, "gape": 0.4, "flare": 1.0},
	"fall1": {"bend": [-58, -74, -70], "kneel": true, "sink": -0.1, "right": Vector3(-1.9, 1.3, -0.4), "left": Vector3(1.9, 1.5, -0.2), "bare": true, "flyhat": Vector3(1.4, 3.4, 0.6), "open": 0.1, "gape": 1.3, "flare": 0.6},
	"fall2": {"bend": [-84, -88, -84], "kneel": true, "sink": 0.35, "right": Vector3(-1.9, 0.22, 0.1), "left": Vector3(2.0, 0.25, -0.1), "bare": true, "flyhat": Vector3(1.9, 1.1, 1.4), "open": 0.0, "burst": true, "loose": 0.5},
	"fall3": {"bend": [-86, -90, -86], "kneel": true, "sink": 0.42, "right": Vector3(-1.9, 0.18, 0.1), "left": Vector3(2.0, 0.18, -0.1), "bare": true, "flyhat": Vector3(1.7, 0.10, 1.7), "open": 0.0, "burst": true, "loose": 1.0},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return ["walk1" if beat % 14 < 8 else "walk3", 0.0, 1.0]
			return ["walk%d" % posmod(beat / 2, 4), 0.0, 1.0]
		"entrance":
			return ["walk1" if t < 0.12 else "lift0" if t < 0.36 else "lift1" if t < 0.72 else "taunt%d" % posmod(beat / 2, 2), 0.0, 0.55 if t > 0.12 else 1.0]
		"whistle":
			return ["whistle0" if t < 0.25 or beat % 4 == 3 else "whistle1", 0.0, 0.8]
		"bait":
			return ["bait1" if t < 0.25 or t > 0.85 else "bait", 0.0, 1.0]
		"taunt":
			return ["taunt%d" % posmod(beat / 2, 2), 0.0, 0.55]
		"rage":
			if t > 0.86:
				return ["slam" if t < 0.95 else "slam1", 0.0, 1.0]
			return ["gather" if t < 0.30 else "hold" if beat % 4 < 2 else "hold1", 0.0, 1.0]
		"ward":
			return ["ward%d" % posmod(beat / 4, 2), 0.0, 0.35]
		"exhausted":
			return ["spent%d" % posmod(beat / 5, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.42 else "fall2" if t < 0.68 else "fall3", 0.0, 0.4]
	return ["walk1" if beat % 14 < 8 else "walk3", 0.0, 1.0]


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (0.72 if kneel else 1.28) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, [0.72, 0.74, 0.46], p.bend)
	var hem := hip + Vector3(0, -minf(0.82 if kneel else 0.62, hip.y - 0.06), -0.12)
	var h := Knife.Hide.new([hem] + pts, [Vector2(1.10, 1.0), Vector2(0.74, 0.70), Vector2(1.06, 0.88), Vector2(1.02, 0.80), Vector2(0.36, 0.34)], deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			var low := clampf(1.4 - u, 0.0, 1.0)
			return 1.0 + low * (0.12 * cos(a * 6.0 + 0.3) + 0.07 * cos(a * 9.0 + 1.0)) + 0.03 * cos(a * 3.0 + u * 2.0))
	k.skin(k.dark, h, 20, INK)
	var down := Vector3.DOWN if not kneel else Vector3(0, -0.2, 0)
	k.rags(k.dark, h, 0.06, [[0.35, 0.2, 0.28], [0.9, 0.18, 0.50], [1.45, 0.22, 0.20], [2.05, 0.2, 0.44], [2.65, 0.2, 0.62], [3.2, 0.2, 0.30], [3.85, 0.2, 0.52], [4.4, 0.22, 0.24], [5.0, 0.2, 0.46], [5.6, 0.2, 0.30]], INK, 0.3, down)
	# Pelts of the catch, hung by the tail along the hem.
	for c: Array in [[0.55, 1.0, 0.62], [1.9, 1.15, 0.5], [4.2, 1.05, 0.66], [5.5, 0.95, 0.45], [3.0, 1.2, 0.55]]:
		_pelt(k, h, c[0], c[1], c[2])
	for c: Array in [[0.15, 1.2, 1.05, 1.28, 0.10], [0.2, 2.4, 1.3, 2.3, 0.075], [0.12, 4.8, 0.9, 4.9, 0.11], [0.2, 5.9, 1.5, 5.95, 0.06], [0.1, 3.6, 1.0, 3.5, 0.08], [1.5, 1.9, 2.5, 1.75, 0.07], [1.7, 4.2, 2.6, 4.35, 0.09], [2.7, 0.62, 1.4, 0.40, 0.09], [2.4, 5.75, 1.3, 5.95, 0.065], [1.9, 0.02, 1.25, 0.10, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	k.rags(k.dark, h, 2.95, [[0.5, 0.26, 0.40], [1.1, 0.3, 0.62], [1.75, 0.32, 0.5], [2.4, 0.3, 0.7], [3.9, 0.3, 0.66], [4.5, 0.32, 0.5], [5.2, 0.3, 0.6], [5.8, 0.26, 0.42]], INK, 0.75)
	for c: Array in [[2.9, 0.75, 2.35, 0.95, 0.08], [2.9, 5.5, 2.3, 5.3, 0.07], [2.95, 1.45, 2.4, 1.6, 0.06], [2.95, 4.85, 2.4, 4.7, 0.07]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.22)
	# A rope for a belt, knotted; the iron he sets hung on it.
	var rope := []
	for i in 13:
		rope.append(h.at(1.02 + 0.05 * sin(i * 1.7), -2.2 + 4.4 * i / 12.0, 0.06))
	k.pale.tube(rope, Knife.taper(0.07, 0.07, 13, 0.02), LINEN, 5)
	k.whip(k.pale, [h.at(1.0, 0.3, 0.12), h.at(0.6, 0.36, 0.22), h.at(0.2, 0.28, 0.26)], 0.07, 0.04, LINEN, 4)
	_legs(k, p, hip, kneel)
	_cage(k, h, p)
	_head(k, h, pts, p)
	_arms(k, h, p)
	return k


static func _pelt(k: Knife, h: Knife.Hide, a: float, u: float, long: float) -> void:
	var top := h.at(u, a, 0.06)
	var out := h.out(u, a)
	var low := top + Vector3.DOWN * long + out * 0.16
	var across := out.cross(Vector3.UP).normalized()
	k.pale.tube([top, top + Vector3.DOWN * 0.22 + out * 0.08], [0.03, 0.03], LINEN, 4)
	var at := top + Vector3.DOWN * 0.2 + out * 0.10
	k.strap(k.dark, [at, at.lerp(low, 0.35), at.lerp(low, 0.75), low], [0.06, 0.18, 0.15, 0.03], 0.10, out, INK)
	for s: float in [-1.0, 1.0]:
		k.dark.tube([at.lerp(low, 0.3) + across * s * 0.14, at.lerp(low, 0.3) + across * s * 0.34 + Vector3.DOWN * 0.10], [0.05, 0.02], INK, 4)
	k.sliver(at.lerp(low, 0.15) + out * 0.08 - across * 0.06, at.lerp(low, 0.85) + out * 0.08 - across * 0.02, 0.045, out)


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	var step: float = p.get("step", 0.15)
	var wide: float = p.get("wide", 0.0)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.40, -0.25, 0.0)
		if kneel:
			var knee := Vector3(s * 0.62, 0.26, hip.z + 0.55)
			k.dark.tube([top, knee, knee + Vector3(0, -0.06, -0.3), Vector3(s * 0.66, 0.16, hip.z - 0.75)], [0.34, 0.30, 0.24, 0.15], INK, 7)
			continue
		var foot := Vector3(s * (0.48 + wide), 0.13, hip.z * 0.5 + step * s * 0.95)
		var knee := Knife.joint(top, foot, 0.62, 0.62, Vector3(s * 0.4, 0, 1))
		k.dark.tube([top, knee, knee.lerp(foot, 0.5), foot], [0.34, 0.25, 0.24, 0.17], INK, 7)
		# Boots too large for him, the toes turned up.
		k.dark.tube([foot + Vector3(0, 0.0, -0.22), foot + Vector3(0, 0.03, 0.05), foot + Vector3(s * 0.10, 0.0, 0.40), foot + Vector3(s * 0.14, 0.14, 0.62)], [0.16, 0.22, 0.19, 0.05], INK, 7)
		k.sliver(foot + Vector3(s * 0.05, 0.22, 0.0), foot + Vector3(s * 0.12, 0.20, 0.48), 0.05, Vector3.UP)


## The cage on his back: bars of bone on the dark, and what looks out of it is
## still yours.
static func _cage(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(2.4)
	var mid := h.at(2.5, PI, 0.0) - f.z * 0.42 + f.y * 0.28
	var b := Basis(f.x, f.y, f.z) * Basis(Vector3.BACK, 0.13) * Basis(Vector3.RIGHT, -0.10)
	if p.get("burst", false):
		# Laid open under him.
		mid = Vector3(0.1, 0.45, -1.55)
		b = Basis(Vector3.UP, 0.2) * Basis(Vector3.RIGHT, -1.45)
	var half := Vector3(0.94, 0.74, 0.60)
	k.dark.box(mid, half * 1.86, b, INK)
	# Posts and rails, not one of them square.
	var corner := func(x: float, y: float, z: float) -> Vector3: return mid + b * (Vector3(x, y, z) * half + Vector3(0.05 * y, 0.04 * z, 0.05 * x))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.dark.tube([corner.call(x, -1.1, z), corner.call(x, 1.16 + 0.1 * x * z, z)], [0.11, 0.10], INK, 5)
		for y: float in [-1.0, 1.0]:
			k.dark.tube([corner.call(x, y, -1.08), corner.call(x, y, 1.08)], [0.10, 0.10], INK, 5)
	for z: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			k.dark.tube([corner.call(-1.08, y, z), corner.call(1.08, y, z)], [0.11, 0.10], INK, 5)
	# The bars: five a side, one bent, one gone.
	var rows := [-0.68, -0.34, 0.02, 0.32, 0.70]
	for face: Array in [[Vector3(0, 1.04, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], [Vector3(0, 0, -1.04), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(1.04, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(-1.04, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(0, 0, 1.04), Vector3(1, 0, 0), Vector3(0, 1, 0)]]:
		for i in 5:
			if (face[0] as Vector3).y > 0.5 and i == 3 or (face[0] as Vector3).x < -0.5 and i == 1:
				continue
			var o: Vector3 = face[0] + face[1] * rows[i]
			var up: Vector3 = face[2]
			var wob: Vector3 = face[1] * [0.0, 0.05, -0.04, 0.09, 0.0][i] + face[0] * 0.06
			k.pale.tube([mid + b * ((o - up * 0.94) * half), mid + b * ((o + wob) * half), mid + b * ((o + up * 0.94) * half)], [0.085, 0.092, 0.08], BONE, 5)
	# Eyes between them, where you would look in.
	for e: Array in [[-0.50, 1.02, 0.35], [0.18, 1.02, -0.28], [0.52, 1.02, 0.42], [-0.16, -0.2, -1.02]]:
		var at := mid + b * (Vector3(e[0], e[1], e[2]) * half)
		var out: Vector3 = (b.y if absf(e[1]) > 1.0 else -b.z)
		for s: float in [-0.10, 0.10]:
			k.marks.gem(at + b.x * s + out * 0.02, (out + Vector3.UP * 0.2).normalized(), 0.055, RED)
	# Tails hang through the floor of it.
	for c: Array in [[-0.6, 0.9, 0.25], [0.1, 1.25, -0.2], [0.55, 0.75, 0.3]]:
		k.tail(k.pale, mid + b * (Vector3(c[0], -1.0, -0.7) * half), (-b.z * 0.6 + Vector3.DOWN * 0.8).normalized(), c[1], c[2], LINEN, 0.07, 0.4)
	var gape: float = p.get("gape", 0.0) + (1.6 if p.get("burst", false) else 0.0)
	if gape > 0.0:
		# The lid, hanging open.
		var hinge := mid + b * (Vector3(0, 1.0, -1.0) * half)
		var lid := b * Basis(Vector3.RIGHT, gape)
		for i in 5:
			k.pale.tube([hinge + lid * Vector3(rows[i] * half.x, 0, 0), hinge + lid * Vector3(rows[i] * half.x, 0, half.z * 2.0)], [0.055, 0.05], BONE, 5)
		for z: float in [0.0, 1.0]:
			k.dark.tube([hinge + lid * Vector3(-half.x, 0, z * half.z * 2.0), hinge + lid * Vector3(half.x, 0, z * half.z * 2.0)], [0.09, 0.09], INK, 5)
	# The straps that bend him.
	if not p.get("burst", false):
		for s: float in [-1.0, 1.0]:
			k.whip(k.pale, [mid + b * (Vector3(s * 0.6, 0.7, 1.0) * half), h.at(3.0, s * 0.75, 0.10), h.at(2.2, s * 0.62, 0.10), h.at(1.5, s * 0.95, 0.06)], 0.075, 0.06, LINEN, 4)
	if p.has("loose"):
		# They are out.
		var far: float = p.loose
		for c: Array in [[2.4, 1.4, 0.5], [3.5, 1.9, 0.46], [0.7, 1.7, 0.42], [5.2, 1.3, 0.5]]:
			var out := Vector3(cos(c[0]), 0.0, sin(c[0]))
			var at := mid * Vector3(1, 0, 1) + out * float(c[1]) * (0.6 + far) + Vector3.UP * 0.22
			k.rat(k.dark, at, out, c[2])
			k.tail(k.pale, at - out * 0.4, -out, 0.6, 0.4, LINEN, 0.05, 0.2)


## The hat: a roof of felt with a heap of tails on it; under it two cuts for
## eyes, or a skull when it is gone.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var f := h.turn(4.0)
	var neck: Vector3 = pts[3]
	var bare: bool = p.get("bare", false)
	# Whatever the neck does the face is tipped a third of the way to the page.
	var face := (f.z * 0.75 + f.y * 0.5 + Vector3.UP * 0.15).normalized()
	if f.y.y > 0.8:
		face = (f.z + Vector3.UP * 0.25).normalized()
	var up := (f.y * 0.9 + Vector3.UP * 0.5 - f.z * 0.2)
	if f.y.y < 0.3 and f.y.z > 0.0:
		up = (Vector3.UP * 0.9 + f.y * 0.25)
		face = (f.y * 0.8 + Vector3.DOWN * 0.15 + Vector3.UP * 0.2).normalized()
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + up * 0.26 + face * 0.10
	k.dark.tube([neck - up * 0.12, mid - up * 0.10, mid + up * 0.16, mid + up * 0.38, mid + up * 0.46], [0.26, 0.36, 0.40, 0.28, 0.08], INK, 10)
	# A long nose, the one pale thing, and a jaw of stubs.
	k.pale.tube([mid + face * 0.28 + up * 0.10, mid + face * 0.52 - up * 0.02, mid + face * 0.74 - up * 0.16], [0.10, 0.09, 0.03], LINEN, 6)
	k.slits(mid + face * 0.42 + up * 0.18, (face + up * 0.4).normalized(), left, 0.10, 0.36)
	if p.get("jaw", false):
		for i in 5:
			var x := (i - 2) * 0.09
			k.pale.tube([mid + face * 0.34 - up * 0.16 + left * x, mid + face * (0.42 - absf(x) * 0.5) - up * (0.22 + [0.08, 0.16, 0.05, 0.13, 0.07][i]) + left * x], [0.045, 0.015], BONE, 4)
	if bare:
		# Bald as bone, with the ring the hat left.
		k.pale.tube([mid + up * 0.12 - face * 0.05, mid + up * 0.30 - face * 0.05, mid + up * 0.46 - face * 0.06, mid + up * 0.52 - face * 0.06], [0.40, 0.38, 0.22, 0.03], BONE, 10)
		for c: Array in [[-0.22, 0.42, 0.1, 0.48], [0.10, 0.36, 0.30, 0.30]]:
			k.sliver(mid + left * float(c[0]) + up * float(c[1]) + face * 0.26, mid + left * float(c[2]) + up * float(c[3]) - face * 0.1, 0.045, (up + face * 0.5).normalized(), INK)
	var tip: float = p.get("hat", 0.0)
	var hat_at := mid + up * 0.30 - face * 0.55 * maxf(0.0, tip)
	tip *= 1.35
	var b := Basis(left, up, face) * Basis(Vector3.RIGHT, -tip)
	if bare:
		if p.has("flyhat"):
			hat_at = p.flyhat
			b = Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, 0.9 - 0.8 * float(hat_at.y < 0.5)) * Basis(Vector3.BACK, 0.5 if hat_at.y > 0.5 else 0.0)
		else:
			hat_at = Vector3(1.55, 0.14, 0.75)
			b = Basis(Vector3.UP, 0.5)
	_hat(k, hat_at, b, float(p.get("flare", 0.0)))


static func _hat(k: Knife, at: Vector3, b: Basis, flare: float) -> void:
	# A brim with a bite out of it, sagging before and behind.
	var n := 20
	var rim: Array[Vector3] = []
	var low: Array[Vector3] = []
	for i in n:
		var a := TAU * i / n
		var r: float = 1.36 + 0.09 * sin(a * 3.0 + 0.5) + 0.05 * sin(a * 7.0)
		if i == 4:
			r = 1.02
		var y := 0.10 * cos(a * 2.0 + 0.3) - 0.10
		rim.append(at + b * Vector3(sin(a) * r, y, cos(a) * r * 1.04))
		low.append(at + b * Vector3(sin(a) * r * 0.96, y - 0.10, cos(a) * r))
	var top := at + b * Vector3(0, 0.12, 0)
	var under := at + b * Vector3(0, -0.04, 0)
	var heart := at + b * Vector3(0, -0.02, 0)
	for i in n:
		var m := (i + 1) % n
		k.dark.tri(top, rim[i], rim[m], INK, heart - b.y * 0.4)
		k.dark.tri(under, low[i], low[m], INK, heart + b.y * 0.4)
		k.dark.quad(rim[i], rim[m], low[m], low[i], INK, heart)
	# The crown, knocked in.
	var crown := Knife.Hide.new([at + b * Vector3(0, 0.02, 0), at + b * Vector3(0, 0.24, 0), at + b * Vector3(0.05, 0.52, -0.05), at + b * Vector3(0.12, 0.60, -0.08)], [0.66, 0.62, 0.56, 0.18], 0.0, 2, Callable(), b.z)
	k.skin(k.dark, crown, 12, INK)
	# The tails, heaped on the crown and hung off one side of the brim more than
	# the other: [round, reach, drop, sway, thick].
	var heap := [[0.95, 1.45, 1.05, 0.30, 0.15], [1.45, 1.60, 1.55, -0.20, 0.17], [1.95, 1.50, 1.20, 0.25, 0.14], [2.6, 1.60, 1.4, -0.3, 0.16], [3.5, 1.50, 1.1, 0.3, 0.15], [4.25, 1.55, 0.9, -0.25, 0.15], [4.8, 1.62, 1.35, 0.2, 0.17], [0.15, 0.95, 0.30, 0.55, 0.13]]
	for i in heap.size():
		var c: Array = heap[i]
		var out := b * Vector3(sin(c[0]), 0.0, cos(c[0]))
		var side := out.cross(b.y)
		var root := at + out * 0.16 + b.y * (0.62 + 0.06 * (i % 3))
		var edge := at + out * float(c[1]) * 0.80 + side * float(c[3]) * 0.6 + b.y * (0.16 + 0.35 * flare)
		var fall := at + out * float(c[1]) + side * float(c[3]) + b.y * (0.02 + 0.5 * flare) + Vector3.DOWN * float(c[2]) * lerpf(0.45, 0.05, minf(1.0, flare))
		var end := at + out * (float(c[1]) + 0.12 + 0.5 * flare) + side * float(c[3]) * 0.4 + Vector3.DOWN * float(c[2]) * lerpf(1.0, -0.35, minf(1.0, flare))
		if at.y < 0.6:
			fall.y = maxf(fall.y, 0.10)
			end.y = maxf(end.y, 0.06)
		k.whip(k.pale, [root, root.lerp(edge, 0.5) + b.y * 0.16, edge, fall, end], float(c[4]) * 1.3, 0.035, LINEN if i % 3 else BONE, 6)
		for j in 3:
			var u := edge.lerp(fall, 0.05 + 0.42 * j)
			var r: float = float(c[4]) * [0.90, 0.74, 0.56][j]
			k.pale.tube([u - (fall - edge) * 0.06, u + (fall - edge) * 0.06], [r, r], INK, 6)
	# One of them still has its rat on.
	k.rat(k.dark, at + b * Vector3(-0.26, 0.72, 0.20), (b * Vector3(-0.4, 0.25, 0.9)).normalized(), 0.30)
	# The badge of his guild, on the brim.
	k.marks.gem(at + b * Vector3(0.34, 0.30, 0.48), (b * Vector3(0.4, 0.6, 0.8)).normalized(), 0.20, TRIM)
	for c: Array in [[0.35, 0.85, 1.26, 0.09], [0.75, 0.75, 1.25, 0.06], [5.7, 0.80, 1.28, 0.10], [5.2, 0.86, 1.26, 0.065], [3.0, 0.8, 1.2, 0.07], [6.1, 0.95, 1.28, 0.05]]:
		var dir := Vector3(sin(c[0]), 0, cos(c[0]))
		k.sliver(at + b * (dir * float(c[1]) + Vector3(0, 0.10, 0)), at + b * (dir.rotated(Vector3.UP, 0.22) * float(c[2]) + Vector3(0, 0.02, 0)), c[3], b.y)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(2.6)
	var pole: Vector3 = (p.get("pole", Vector3.UP) as Vector3).normalized()
	var has := p.has("pole")
	var right: Vector3 = p.right
	var left: Vector3 = p.get("left", Vector3.ZERO)
	if p.has("off"):
		left = right + pole * float(p.off)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from := h.at(2.75, side * PI * 0.5, -0.20)
		var bend := (f.x * side + Vector3.DOWN * 0.4 - f.z * 0.6).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.3 + Vector3.DOWN * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.06, 1.06), bend, [0.34, 0.25, 0.20, 0.27, 0.24], INK, 8)
		var way := (to - elbow).normalized()
		var up := (Vector3.UP - way * way.y).normalized()
		k.sliver(from.lerp(elbow, 0.1) + Vector3.UP * 0.30, elbow + Vector3.UP * 0.18, 0.075, Vector3.UP)
		# A cuff in rags.
		for i in 5:
			var a := TAU * (i + 0.3 * (i % 2)) / 5.0
			var o := way.cross(up) * cos(a) + up * sin(a)
			var root := to - way * 0.10 + o * 0.20
			var across := o.cross(way) * 0.12
			k.dark.tri(root - across, root + across, root + way * [0.26, 0.14, 0.34, 0.18, 0.28][i] + o * 0.12 + Vector3.DOWN * 0.10, INK, to)
		if has and (s == 0 or p.has("off")):
			var fingers := pole.cross(way)
			k.hand(k.pale, to - fingers.normalized() * 0.10 + way * 0.08, fingers if fingers.length_squared() > 0.1 else Vector3.RIGHT, way, 0.62, 1.0, LINEN, 0.05, side)
		else:
			var whistles: bool = absf(to.x) < 0.4 and to.y > 2.0
			k.hand(k.pale, to, way if not whistles else Vector3(-0.2, 0.75, -0.4), up, 0.74, 0.95 if p.has("catch") or whistles else float(p.get("open", 0.5)), LINEN, 0.5, side)
	if p.has("catch"):
		# One of yours, held up by the tail, kicking.
		var swing: float = p.catch
		var at := left + Vector3(swing * 0.5, -1.05, 0.15)
		k.whip(k.pale, [left + Vector3(0, 0.25, 0), left + Vector3(0.02, -0.3, 0.08), at + Vector3(0, 0.42, 0)], 0.05, 0.07, BONE, 5)
		k.dark.tube([at + Vector3(0, 0.46, 0), at + Vector3(0, 0.25, 0.02), at + Vector3(swing * 0.2, -0.10, 0.05)], [0.07, 0.24, 0.20], INK, 8)
		k.rat(k.dark, at + Vector3(swing * 0.25, -0.26, 0.10), Vector3(swing, -0.55, 0.75).normalized(), 0.40)
		for c: Array in [[-0.25, 0.1], [0.25, 0.2], [-0.2, -0.15], [0.22, -0.1]]:
			k.dark.tube([at + Vector3(float(c[0]) * 0.5, c[1], 0.1), at + Vector3(float(c[0]) * 1.5 + swing * 0.2, float(c[1]) - 0.18, 0.24)], [0.07, 0.03], INK, 4)
	if has:
		_pole(k, right, pole, p)
	elif p.get("dropped", false):
		_pole(k, Vector3(-1.7, 0.14, 0.2), Vector3(-0.45, 0.02, 0.9).normalized(), p)


## The catching pole: as long as two of him, with iron jaws at the end of it.
static func _pole(k: Knife, at: Vector3, way: Vector3, p: Dictionary) -> void:
	var lantern: bool = p.get("lantern", false)
	var butt := at - way * (2.0 if lantern else 1.0)
	if lantern:
		butt.y = maxf(0.0, butt.y)
	var tip := at + way * (1.5 if lantern else 1.95)
	k.dark.tube([butt, butt.lerp(tip, 0.4) + Vector3(0.03, 0.02, 0), tip], [0.085, 0.10, 0.08], INK, 6)
	for u: float in [0.30, 0.36, 0.66]:
		k.pale.tube([butt.lerp(tip, u), butt.lerp(tip, u + 0.025)], [0.13, 0.13], LINEN, 6)
	if lantern:
		# Held over the square: red in the dark, with a heart of bone.
		var lamp := tip + Vector3(-0.30, -0.35, 0.25)
		k.whip(k.dark, [tip - way * 0.1, tip + way * 0.28 + Vector3(-0.15, 0, 0.1), lamp + Vector3.UP * 0.55], 0.08, 0.04, INK, 5)
		k.dark.tube([lamp + Vector3.UP * 0.66, lamp + Vector3.UP * 0.46, lamp + Vector3.UP * 0.36], [0.04, 0.30, 0.42], INK, 7)
		k.dark.tube([lamp + Vector3.DOWN * 0.44, lamp + Vector3.DOWN * 0.30], [0.40, 0.40], INK, 7)
		for i in 5:
			var a := TAU * (i + 0.4) / 5.0
			k.dark.tube([lamp + Vector3(cos(a) * 0.35, -0.34, sin(a) * 0.35), lamp + Vector3(cos(a) * 0.35, 0.42, sin(a) * 0.35)], [0.05, 0.05], INK, 4)
		k.pale.tube([lamp + Vector3.DOWN * 0.30, lamp + Vector3.DOWN * 0.10, lamp + Vector3.UP * 0.14, lamp + Vector3(0.05, 0.42, 0)], [0.10, 0.26, 0.17, 0.01], RED, 6)
		k.sliver(lamp + Vector3(0, -0.24, 0.28), lamp + Vector3(0.02, 0.18, 0.22), 0.11, Vector3.BACK)
		return
	var side := way.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	var gape := 0.12 if p.get("shut", false) else 0.75
	for s: float in [-1.0, 1.0]:
		var path := []
		for i in 6:
			var u := i / 5.0
			path.append(tip + way * (0.10 + 0.95 * u) + side * s * (sin(u * PI * 0.8) * 0.36 + gape * u * 0.55))
		k.dark.tube(path, [0.11, 0.12, 0.11, 0.10, 0.08, 0.03], INK, 6)
		for i in 4:
			var root: Vector3 = path[i + 1]
			k.pale.tube([root - side * s * 0.04, root - side * s * [0.42, 0.28, 0.48, 0.34][i] + way * 0.08], [0.13, 0.015], TRIM, 4)
	k.dark.tube([tip - way * 0.05, tip + way * 0.16], [0.16, 0.18], INK, 7)
