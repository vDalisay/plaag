extends RefCounted
## The Plague Doctor: a tall cone of cloak with one beak coming out of the dark.
## He does not walk, he is carried by his hem; the cloak opens like a mouth and
## the lining of it is bone. Right is -X. Vectors are metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Token := preload("res://scripts/modes/endless/bosses/token_meshes.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const BONE_FAR := Knife.BONE_FAR
const RIM := 0.13
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"throw": false, "after": false, "lancet": false, "lancet1": false}
const SHOWN := ["wide", "walk0", "throw", "walk2", "spent0", "ward0", "bow1", "lancet"]

## bend: waist, chest, shoulder, neck. hem: how wide the cloak stands. wing: he
## holds it out by the hands. beak: degrees down; jaw: how far it is open.
const POSES := {
	"walk0": {"bend": [4, 8, 14, 22], "twist": -8, "hem": 1.28, "trail": -0.30, "right": Vector3(-0.72, 2.5, 0.85), "left": Vector3(0.80, 2.2, 0.75), "beak": 22},
	"walk1": {"bend": [6, 10, 14, 20], "twist": -3, "hem": 1.18, "trail": -0.45, "bob": 0.10, "right": Vector3(-0.70, 2.6, 0.85), "left": Vector3(0.80, 2.3, 0.75), "beak": 18},
	"walk2": {"bend": [4, 8, 14, 22], "twist": 8, "hem": 1.28, "trail": -0.30, "right": Vector3(-0.72, 2.3, 0.85), "left": Vector3(0.80, 2.4, 0.80), "beak": 24},
	"walk3": {"bend": [6, 10, 14, 20], "twist": 3, "hem": 1.18, "trail": -0.45, "bob": 0.10, "right": Vector3(-0.70, 2.4, 0.85), "left": Vector3(0.80, 2.5, 0.80), "beak": 20},
	# The curtain: shut to the beak, thrown open, and down he goes to the house.
	"bud": {"bend": [-2, 0, 6, 16], "hem": 1.05, "bud": true, "right": Vector3(-0.35, 3.1, 1.0), "left": Vector3(0.40, 2.9, 1.05), "beak": 46},
	"wide": {"bend": [-8, -10, -4, 4], "hem": 0.78, "wing": true, "right": Vector3(-3.3, 4.55, 0.15), "left": Vector3(3.45, 4.15, 0.25), "beak": -14, "jaw": 34},
	"wide1": {"bend": [-12, -14, -8, 0], "hem": 0.78, "wing": true, "right": Vector3(-3.5, 4.15, 0.0), "left": Vector3(3.3, 4.6, 0.1), "beak": -22, "jaw": 46},
	"bow0": {"bend": [26, 44, 62, 78], "hem": 0.95, "wing": true, "right": Vector3(-2.6, 2.6, -1.0), "left": Vector3(1.0, 1.6, 1.9), "beak": 60},
	"bow1": {"bend": [52, 78, 94, 104], "hem": 1.0, "wing": true, "sink": 0.25, "right": Vector3(-3.0, 2.9, -1.1), "left": Vector3(1.3, 0.75, 2.35), "beak": 92},
	"bow2": {"bend": [58, 86, 102, 112], "hem": 1.0, "wing": true, "sink": 0.35, "right": Vector3(-3.1, 2.6, -1.0), "left": Vector3(1.4, 0.6, 2.3), "beak": 98},
	# The flask.
	"pour": {"bend": [10, 22, 30, 40], "twist": -30, "hem": 1.15, "right": Vector3(-1.2, 1.7, 0.4), "left": Vector3(0.8, 2.6, 1.1), "beak": 40, "flask": true},
	"aloft": {"bend": [-16, -22, -16, -6], "twist": -38, "hem": 1.05, "trail": -0.2, "right": Vector3(-1.75, 4.25, -0.45), "left": Vector3(1.75, 3.0, 1.35), "beak": -10, "jaw": 20, "flask": true},
	"throw": {"bend": [24, 46, 62, 66], "twist": 42, "hem": 1.15, "trail": 0.3, "right": Vector3(0.35, 2.1, 2.75), "left": Vector3(1.9, 2.5, -1.2), "beak": 50, "jaw": 24},
	"after": {"bend": [30, 54, 70, 72], "twist": 56, "hem": 1.15, "trail": 0.25, "right": Vector3(1.35, 1.35, 2.1), "left": Vector3(1.9, 2.9, -1.2), "beak": 54},
	# The lancet, reaching further than an arm does.
	"lancet": {"bend": [30, 52, 68, 70], "twist": 22, "hem": 1.1, "trail": 0.35, "right": Vector3(-0.35, 2.1, 3.0), "left": Vector3(1.9, 3.4, -0.6), "beak": 44, "jaw": 30, "blade": Vector3(0.05, -0.28, 1)},
	"lancet1": {"bend": [22, 40, 56, 62], "twist": 12, "hem": 1.1, "trail": 0.2, "right": Vector3(-0.55, 2.4, 2.55), "left": Vector3(1.8, 3.7, -0.5), "beak": 36, "jaw": 44, "blade": Vector3(0.10, 0.05, 1)},
	"draw": {"bend": [-8, -8, 2, 14], "twist": -26, "hem": 1.1, "right": Vector3(-1.0, 3.5, -0.4), "left": Vector3(0.9, 3.0, 1.3), "beak": 20, "blade": Vector3(-0.35, 0.9, 0.2)},
	# Wards: shut up tight in his own weather.
	"ward0": {"bend": [-2, 0, 4, 10], "hem": 1.15, "bud": true, "smoke": 0.0, "right": Vector3(-0.30, 3.2, 1.0), "left": Vector3(0.36, 3.0, 1.05), "beak": 30},
	"ward1": {"bend": [2, 4, 8, 12], "hem": 1.22, "bud": true, "smoke": 0.9, "right": Vector3(-0.34, 3.1, 1.0), "left": Vector3(0.36, 3.1, 1.05), "beak": 34},
	# Spent: the cone has fallen in; the beak hangs by its strap.
	"spent0": {"bend": [24, 48, 78, 112], "kneel": true, "hem": 1.75, "right": Vector3(-1.45, 0.25, 1.6), "left": Vector3(1.35, 0.25, 1.75), "beak": 62, "jaw": 40, "bare": true, "open": 0.1},
	"spent1": {"bend": [30, 54, 84, 120], "kneel": true, "hem": 1.75, "right": Vector3(-1.50, 0.25, 1.6), "left": Vector3(1.40, 0.25, 1.75), "beak": 72, "jaw": 54, "bare": true, "open": 0.1},
	"flinch": {"bend": [-14, -24, -26, -20], "twist": 22, "hem": 1.25, "trail": 0.4, "right": Vector3(-1.9, 3.6, 0.6), "left": Vector3(2.0, 3.4, 0.4), "beak": -30, "jaw": 40, "open": 0.1},
	# The cloak comes down by itself. There was not much in it.
	"fall0": {"bend": [-18, -30, -34, -30], "twist": 14, "hem": 0.95, "wing": true, "right": Vector3(-2.6, 4.7, -0.5), "left": Vector3(2.8, 4.9, -0.4), "beak": -60, "jaw": 66, "open": 0.0},
	"fall1": {"heap": 2.7, "spread": 1.35, "beak": 16, "jaw": 30},
	"fall2": {"heap": 1.35, "spread": 1.75, "beak": 64, "jaw": 10},
	"fall3": {"heap": 0.52, "spread": 2.15, "beak": 90, "jaw": 0, "shed": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]
		"entrance":
			if t < 0.18:
				return ["bud", 0.0, 0.5]
			if t < 0.48:
				return ["wide" if beat % 6 < 3 else "wide1", 0.0, 0.4]
			return ["bow0" if t < 0.56 else "bow1" if t < 0.86 else "walk1", 0.0, 0.4]
		"flask":
			return ["pour" if t < 0.16 else "aloft" if t < 0.38 else "throw" if t < 0.52 else "after" if t < 0.78 else "walk1", 0.0, 1.0]
		"vapour":
			return ["bud" if t < 0.30 else "wide" if beat % 4 < 2 else "wide1", 0.0, 0.5]
		"bleed":
			return ["draw" if t < 0.24 else "lancet" if beat % 6 < 3 else "lancet1", 0.0, 1.0]
		"bow":
			return ["bow0" if t < 0.12 else "bow1" if beat % 10 < 5 else "bow2", 0.0, 0.5]
		"rage":
			return ["bud" if t < 0.2 else "wide" if beat % 4 < 2 else "wide1", 0.0, 0.5]
		"taunt":
			return ["draw" if t < 0.25 else "wide" if t < 0.55 else "bow0" if t < 0.65 else "bow1", 0.0, 0.5]
		"ward":
			return ["ward%d" % posmod(beat / 4, 2), 0.0, 0.4]
		"exhausted":
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.40 else "fall2" if t < 0.62 else "fall3", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	if p.has("heap"):
		_heap(k, p)
		return k
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (1.05 if kneel else 2.0) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.78, 0.72, 0.42, 0.34], p.bend)
	var foot := Vector3(0, 0.05, float(p.get("trail", 0.0)))
	var hem: float = p.hem
	var bud: bool = p.get("bud", false)
	var wing: bool = p.get("wing", false)
	var waist := lerpf(hem, 0.74, 0.62)
	var h := Knife.Hide.new([foot, foot.lerp(hip, 0.5) + Vector3(0, 0, -0.05)] + pts,
		[Vector2(hem * 1.05, hem), Vector2(lerpf(hem, waist, 0.55), lerpf(hem, waist, 0.6)), Vector2(waist, waist * 0.9), Vector2(0.70, 0.62) * (1.12 if bud else 1.0), Vector2(0.74, 0.58), Vector2(0.52, 0.42), Vector2(0.28, 0.27)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			var low := clampf(1.0 - u / 2.6, 0.0, 1.0)
			return 1.0 + low * (0.10 * cos(a * 7.0 + 0.4) + 0.07 * cos(a * 4.0 + 1.3 + u)))
	k.skin(k.dark, h, 24, INK)
	k.rags(k.dark, h, 0.06, [[0.3, 0.2, 0.18], [0.95, 0.18, 0.42], [1.5, 0.2, 0.22], [2.1, 0.2, 0.55], [2.65, 0.2, 0.34], [3.2, 0.22, 0.62], [3.85, 0.2, 0.28], [4.45, 0.2, 0.50], [5.05, 0.2, 0.24], [5.65, 0.18, 0.40]], INK, 0.9, Vector3(0, -0.05, 0))
	# The folds: long knives of light from the shoulder to the hem, none even.
	if not wing:
		# Seen from far off it stands open on its lining.
		k.gouge(h, Vector2(2.5, 0.12), Vector2(0.06, 0.24), 0.34, Knife.DARK_TO_BONE, 0.0, 0.03)
		for c: Array in [[3.3, 0.16, 0.25, 0.34, 0.115], [2.4, 0.62, 0.15, 0.86, 0.085], [3.4, 5.95, 1.1, 5.82, 0.075], [1.7, 5.45, 0.10, 5.25, 0.11], [2.9, 1.35, 0.8, 1.52, 0.07], [2.6, 4.75, 1.3, 4.6, 0.06], [1.2, 1.9, 0.1, 2.05, 0.09], [2.8, 3.3, 0.3, 3.45, 0.11], [1.5, 2.75, 0.1, 2.6, 0.08], [1.9, 4.1, 0.15, 4.0, 0.07]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	else:
		for c: Array in [[2.4, 3.3, 0.3, 3.45, 0.11], [1.5, 2.75, 0.1, 2.6, 0.08], [1.9, 4.1, 0.15, 4.0, 0.07], [1.6, 0.4, 0.2, 0.5, 0.07]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	# The mantle over the shoulders.
	k.rags(k.dark, h, 4.45, [[0.45, 0.3, 0.62], [1.15, 0.36, 0.95], [1.85, 0.36, 0.80], [2.6, 0.36, 1.15], [3.3, 0.36, 0.9], [4.0, 0.36, 1.2], [4.7, 0.36, 0.85], [5.4, 0.34, 0.75]], INK, 0.42)
	for c: Array in [[4.1, 1.2, 3.6, 1.0, 0.06], [4.15, 4.7, 3.55, 4.95, 0.07], [4.1, 2.6, 3.4, 2.75, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.22)
	if wing:
		_wing(k, h, p.right, -1.0, p)
		_wing(k, h, p.left, 1.0, p)
	_belt(k, h, bud)
	_head(k, h, pts, p)
	_arms(k, h, p)
	if p.has("smoke"):
		_smoke(k, float(p.smoke))
	return k


## The cloak held out: black without, wedges of bone within, no two alike.
static func _wing(k: Knife, h: Knife.Hide, hand: Vector3, s: float, p: Dictionary) -> void:
	var root := h.at(4.3, s * 1.0, 0.0) + Vector3(0, 0.05, -0.18)
	var low := h.at(0.25, s * 1.5, 0.15) + Vector3(s * 0.35, 0.0, -0.25)
	var mid := Vector3(lerpf(hand.x, low.x, 0.35) + s * 0.75, lerpf(hand.y, low.y, 0.62), lerpf(hand.z, low.z, 0.5) - 0.15)
	var deep := Vector3(0, 0, -0.10)
	var heart := (root + hand + low) / 3.0
	var normal := (hand - root).cross(low - root).normalized() * s * -1.0
	if normal.z < 0.0:
		normal = -normal
	var n := 14
	var edge: Array[Vector3] = []
	for i in n + 1:
		var t := i / float(n)
		var e := hand.bezier_interpolate(hand.lerp(mid, 0.8), mid.lerp(low, 0.2), low, t)
		if i % 2 == 1:
			e = e.lerp(root.lerp(low, t * 0.8), [0.20, 0.13, 0.24, 0.16, 0.22, 0.12, 0.18][i / 2])
		edge.append(e)
	var rail: Array[Vector3] = []
	for i in n + 1:
		rail.append(root.lerp(h.at(0.9, s * 1.3, 0.0), i / float(n)))
	for i in n:
		for d: float in [0.5, -0.5]:
			var o := normal * 0.12 * d
			k.dark.quad(rail[i] + o, edge[i] + o, edge[i + 1] + o, rail[i + 1] + o, INK, (rail[i] + edge[i + 1]) * 0.5 - o * 4.0)
		k.dark.quad(edge[i] + normal * 0.06, edge[i + 1] + normal * 0.06, edge[i + 1] - normal * 0.06, edge[i] - normal * 0.06, INK, rail[i])
	k.dark.quad(rail[0] + normal * 0.06, edge[0] + normal * 0.06, edge[0] - normal * 0.06, rail[0] - normal * 0.06, INK, low)
	# The lining.
	var face := normal * 0.16
	for i in range(0, n, 2):
		var near: float = [0.30, 0.16, 0.36, 0.20, 0.30, 0.22, 0.42][i / 2]
		var far: float = [0.93, 0.95, 0.90, 0.94, 0.92, 0.95, 0.90][i / 2]
		var share: float = [0.86, 0.94, 0.72, 0.98, 0.80, 0.92, 0.78][i / 2]
		var tip := (rail[i] + rail[i + 1]) * 0.5
		var a := rail[i].lerp(edge[i], far)
		var m := rail[i + 1].lerp(edge[i + 1], far)
		var c := a.lerp(m, share)
		tip = tip.lerp((a + c) * 0.5, near)
		var belly := tip.lerp(a, 0.55) + (a - c) * 0.03
		k.marks.tri(tip + face, belly + face, c + face, BONE, tip - normal)
		k.marks.tri(belly + face, a.lerp(belly, 0.06) + face, c + face, BONE, tip - normal)


## Flasks on a cord at his middle and the clasp at his throat.
static func _belt(k: Knife, h: Knife.Hide, bud: bool) -> void:
	k.marks.gem(h.at(4.15, 0.06, 0.16), (h.out(4.15, 0.06) + Vector3.UP * 0.3).normalized(), 0.27, TRIM)
	if bud:
		return
	var list := [[2.25, 0.72, 0.88], [2.10, 5.62, 1.02], [2.35, 1.30, 0.66]]
	var cord := []
	for i in 9:
		cord.append(h.at(2.65 - 0.18 * sin(i / 8.0 * PI), -1.3 + 2.6 * i / 8.0, 0.06))
	k.pale.tube(cord, Knife.taper(0.05, 0.05, 9), LINEN, 4)
	for c: Array in list:
		Token.bottle(k, h.at(c[0], c[1], 0.20), (Vector3.UP + h.out(c[0], c[1]) * 0.25).normalized(), c[2])


static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if f.y.y < 0.35:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized()
	var left := Vector3.UP.cross(flat)
	var tip := deg_to_rad(float(p.beak))
	var face := flat * cos(tip) - Vector3.UP * sin(tip)
	var up := left.cross(face) * -1.0
	var tilt := clampf(tip * 0.55, -0.6, 1.0)
	var hood_up := (Vector3.UP * cos(tilt) + flat * sin(tilt)).normalized()
	var mid := neck + hood_up * 0.26
	k.dark.tube([neck - hood_up * 0.15, mid - hood_up * 0.10, mid + hood_up * 0.16, mid + hood_up * 0.36], [0.34, 0.44, 0.42, 0.22], INK, 10)
	_beak(k, mid + face * 0.22, face, up, left, float(p.get("jaw", 0.0)), 1.15)
	if p.get("bare", false):
		# Somebody quite old, with a few hairs.
		k.pale.tube([mid + hood_up * 0.10, mid + hood_up * 0.34, mid + hood_up * 0.47], [0.40, 0.32, 0.05], BONE, 9)
		k.sliver(mid + hood_up * 0.42 + left * 0.2, mid + hood_up * 0.36 - left * 0.28, 0.05, (hood_up + flat * 0.4).normalized(), INK)
		_hat(k, Vector3(-1.75, 0.16, 1.05), Basis(Vector3.UP, 0.4) * Basis(Vector3.BACK, 0.12))
	else:
		var back := clampf(0.55 - tip * 0.75, -0.75, 0.75)
		_hat(k, mid + hood_up * 0.30 - flat * 0.10, Basis(left, Vector3.UP, flat) * Basis(Vector3.RIGHT, -back) * Basis(Vector3.BACK, 0.09))


## A beak longer than his face is, bone with the enemy's ink run along it (and
## all of it, from far off), with two round glasses at the root.
static func _beak(k: Knife, at: Vector3, face: Vector3, up: Vector3, left: Vector3, jaw: float, size: float) -> void:
	var gape := deg_to_rad(jaw)
	var top := []
	var rs := [0.31, 0.30, 0.25, 0.18, 0.10, 0.02]
	for i in 6:
		var t := i / 5.0
		top.append(at + (face * (t * 1.55) + up * (0.16 * sin(t * PI) - 0.34 * t * t + sin(gape * 0.35) * t)) * size)
	k.pale.tube(top, rs.map(func(r): return r * size), BONE_FAR, 8)
	if gape > 0.05:
		var low := []
		var way := face * cos(gape * 0.75) - up * sin(gape * 0.75)
		for i in 5:
			low.append(at + (way * (i / 4.0 * 1.15 + 0.1) - up * 0.16 + up * 0.10 * sin(i / 4.0 * PI)) * size)
		k.pale.tube(low, [0.20 * size, 0.18 * size, 0.14 * size, 0.08 * size, 0.02 * size], LINEN, 7)
		k.marks.tri(at + face * 0.3 * size, top[3] - up * 0.15 * size, low[3] + up * 0.08 * size, RED, at - face)
	# Cut with ink along the ridge, and stitched.
	k.sliver(at + (face * 0.55 + up * 0.36 - left * 0.05) * size, at + (face * 1.36 + up * 0.0 - left * 0.02) * size, 0.055 * size, (up + face * 0.15).normalized(), INK)
	k.sliver(at + (face * 0.42 + up * 0.22 + left * 0.20) * size, at + (face * 1.05 + up * 0.10 + left * 0.14) * size, 0.07 * size, (up * 0.7 + left).normalized(), TRIM)
	k.sliver(at + (face * 0.35 + up * 0.20 - left * 0.22) * size, at + (face * 0.80 + up * 0.16 - left * 0.18) * size, 0.07 * size, (up * 0.7 - left).normalized(), TRIM)
	for s: float in [-1.0, 1.0]:
		var g := at + (face * 0.12 + up * 0.22 + left * s * 0.33) * size
		var out := (face * 0.8 + up * 0.45 + left * s * 0.55).normalized()
		k.pale.tube([g - out * 0.08 * size, g + out * 0.10 * size], [0.22 * size, 0.19 * size], TRIM, 9)
		k.marks.gem(g + out * 0.115 * size, out, 0.11 * size, INK)


static func _hat(k: Knife, at: Vector3, b: Basis) -> void:
	var h := Knife.Hide.new([at - b.y * 0.05, at, at + b.y * 0.07, at + b.y * 0.10, at + b.y * 0.38, at + b.y * 0.44], [Vector2(0.92, 0.80), Vector2(1.06, 0.92), Vector2(1.0, 0.86), Vector2(0.50, 0.48), Vector2(0.46, 0.43), Vector2(0.2, 0.2)], 0.0, 1,
		func(_u: float, a: float) -> float: return 1.0 + 0.05 * cos(a * 3.0 + 0.8) + 0.04 * cos(a * 5.0), b.z)
	k.skin(k.dark, h, 18, INK)
	var band := Knife.Hide.new([at + b.y * 0.11, at + b.y * 0.21], [Vector2(0.53, 0.51), Vector2(0.51, 0.49)], 0.0, 1, Callable(), b.z)
	k.skin(k.pale, band, 12, TRIM, false)
	for c: Array in [[0.5, 0.80, 1.0, 0.07], [5.4, 0.78, 0.8, 0.06], [2.6, 0.80, 0.9, 0.08]]:
		var a0: float = c[0]
		var p0 := at + b * Vector3(sin(a0) * 0.92, 0.10, cos(a0) * 0.78)
		var p1 := at + b * Vector3(sin(a0 + c[2]) * 0.92, 0.10, cos(a0 + c[2]) * 0.78)
		var out := b * Vector3(sin(a0 + c[2] * 0.5), 0, cos(a0 + c[2] * 0.5))
		k.sliver(p0, p1, c[3], b.y, BONE, out * 0.10)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.0)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(4.35, side * PI * 0.5, -0.22)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.30, 1.35), bend, [0.34, 0.27, 0.25, 0.36, 0.40], INK, 8)
		var way := (to - elbow).normalized()
		var up := (Vector3.UP - way * way.y)
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		# A sleeve that hangs, then a long thin glove.
		if not p.get("wing", false):
			var across := way.cross(up).normalized()
			var low := to - way * 0.18 - up * 0.2
			for c: Array in [[-0.22, 0.75], [0.10, 1.05]]:
				var a := low + across * (float(c[0]) - 0.2)
				var m := low + across * (float(c[0]) + 0.22)
				var t := low + Vector3.DOWN * float(c[1]) * (0.45 if p.get("kneel", false) and to.y < 1.0 else 1.0) - way * 0.25
				t.y = maxf(t.y, 0.05)
				var inner := low - way * 0.5
				var heart := (a + m + t + inner) * 0.25
				k.dark.tri(a, m, t, INK, heart)
				k.dark.tri(m, inner, t, INK, heart)
				k.dark.tri(inner, a, t, INK, heart)
			k.sliver(elbow.lerp(to, 0.25) + up * 0.36, to - way * 0.10 + up * 0.38, 0.07, up)
		k.pale.tube([to - way * 0.10, to + way * 0.22], [0.17, 0.13], LINEN, 7)
		var fist := s == 0 and (p.has("flask") or p.has("blade"))
		k.hand(k.pale, to + way * 0.26, way, up, 0.82, 0.85 if fist else float(p.get("open", 0.32)), BONE, 0.45, side)
		if s == 0 and p.has("flask"):
			Token.bottle(k, to + way * 0.75 + Vector3.UP * 0.1, (Vector3.UP + way * 0.4).normalized(), 1.15)
		if s == 0 and p.has("blade"):
			var e := (p.blade as Vector3).normalized()
			var grip := to + way * 0.55
			k.dark.tube([grip - e * 0.5, grip + e * 0.35], [0.08, 0.10], INK, 6)
			var broad := e.cross(Vector3.UP).normalized()
			k.plate(k.pale, [Vector2(-0.10, 0.0), Vector2(0.13, 0.0), Vector2(0.20, 0.7), Vector2(0.16, 1.2), Vector2(0.0, 1.75), Vector2(-0.08, 0.9)], Transform3D(Basis(broad, e, broad.cross(e)), grip + e * 0.3), 0.08, BONE)
			k.sliver(grip + e * 0.75 + broad * 0.14 + Vector3.UP * 0.07, grip + e * 2.0 + Vector3.UP * 0.07, 0.07, Vector3.UP, TRIM)


## His own weather: rolls of soot cut flat to the page, a curl of bone in each.
static func _smoke(k: Knife, turn: float) -> void:
	var cloud := [Vector2(-0.95, -0.40), Vector2(-0.40, -0.55), Vector2(0.10, -0.44), Vector2(0.62, -0.58), Vector2(1.05, -0.30), Vector2(0.86, 0.02), Vector2(1.10, 0.40), Vector2(0.70, 0.66), Vector2(0.42, 0.50),
		Vector2(0.30, 0.95), Vector2(-0.10, 1.35), Vector2(0.02, 0.86), Vector2(-0.36, 0.60), Vector2(-0.74, 0.72), Vector2(-1.08, 0.36), Vector2(-0.80, 0.06)]
	for c: Array in [[0.3, 1.75, 0.45, 0.80], [1.15, 1.95, 0.70, 1.0], [1.95, 1.9, 0.40, 0.86], [2.8, 1.75, 0.85, 0.95], [3.9, 1.7, 0.9, 1.05], [4.75, 1.6, 1.2, 0.9], [5.6, 1.75, 0.8, 1.0]]:
		var a: float = c[0] + turn * 0.30
		var r: float = c[3] * (1.0 + 0.12 * sin(turn * 3.0 + c[0] * 2.0))
		var flip := -1.0 if cos(a) > 0.0 else 1.0
		var at := Vector3(cos(a) * c[1], float(c[2]) + 0.12 * sin(turn * 2.0 + c[0]), sin(a) * c[1] * 0.8)
		var b := Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.BACK, 0.25 * sin(c[0] * 3.0))
		b = Basis(b.x * r * flip, b.y * r, b.z * flip)
		k.plate(k.dark, cloud, Transform3D(b, at), 0.22, INK)
		var out := (Basis(Vector3.RIGHT, -0.5) * Vector3.BACK) * 0.14
		k.sliver(at + b * Vector3(0.62, -0.18, 0) + out, at + b * Vector3(-0.30, 0.36, 0) + out, 0.12 * r, out.normalized(), BONE, b * Vector3(0.28, 0.34, 0))
		k.sliver(at + b * Vector3(-0.66, -0.24, 0) + out, at + b * Vector3(-0.20, 0.02, 0) + out, 0.07 * r, out.normalized(), BONE, b * Vector3(-0.16, 0.16, 0))


## The cloak without him.
static func _heap(k: Knife, p: Dictionary) -> void:
	var tall: float = p.heap
	var r: float = p.spread
	var top := Vector3(0.12, tall, 0.10)
	var h := Knife.Hide.new([Vector3(0, 0.04, 0), Vector3(0.03, tall * 0.30, 0), Vector3(0.10, tall * 0.68, 0.04), top], [Vector2(r, r * 0.92), Vector2(r * 0.86, r * 0.78), Vector2(r * 0.52, r * 0.46), Vector2(0.36, 0.34)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + (0.13 * cos(a * 6.0 + u * 2.0) + 0.09 * cos(a * 3.0 + 1.0)) * clampf(1.0 - u / 3.0, 0.15, 1.0))
	k.skin(k.dark, h, 24, INK)
	k.rags(k.dark, h, 0.1, [[0.3, 0.2, 0.5], [1.1, 0.2, 0.3], [1.9, 0.22, 0.7], [2.9, 0.2, 0.4], [3.8, 0.2, 0.75], [4.6, 0.2, 0.35], [5.5, 0.2, 0.6]], INK, 1.0, Vector3.ZERO)
	for c: Array in [[2.5, 0.3, 0.4, 0.6, 0.12], [2.2, 1.3, 0.5, 1.0, 0.09], [2.3, 5.6, 0.6, 5.2, 0.10], [1.8, 2.4, 0.4, 2.7, 0.08], [2.0, 4.2, 0.4, 4.0, 0.10]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.2, 0.05)
	var hands := [Vector3(-r * 0.75, 0.12, r * 0.75), Vector3(r * 0.9, 0.12, r * 0.35)]
	if tall < 2.0:
		for i in 2:
			k.hand(k.pale, hands[i], (hands[i] as Vector3) * Vector3(1, 0, 1), Vector3.UP, 0.75, 0.1, BONE, 0.5, -1.0 if i == 0 else 1.0)
	var tip := deg_to_rad(float(p.beak))
	if p.get("shed", false):
		# The beak falls last, and lies.
		_beak(k, Vector3(0.55, 0.26, 2.0), Vector3(0.75, -0.02, 0.65).normalized(), Vector3.UP, Vector3(0.65, 0, -0.75).normalized(), 0.0, 1.0)
		_hat(k, top + Vector3(0, 0.02, 0), Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.06))
		k.marks.gem(Vector3(-0.1, tall * 0.62, r * 0.55), Vector3(0, 0.8, 0.6).normalized(), 0.15, TRIM)
		return
	var face := Vector3(0, -sin(tip), cos(tip))
	_beak(k, top + Vector3(0, 0.05, 0.25), face, Vector3.RIGHT.cross(face) * -1.0, Vector3.RIGHT, float(p.jaw), 1.0)
	_hat(k, top + Vector3(0, 0.30, -0.05), Basis(Vector3.RIGHT, 0.25) * Basis(Vector3.BACK, 0.22))
