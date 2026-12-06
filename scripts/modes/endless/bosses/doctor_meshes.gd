extends RefCounted
## The Plague Doctor: a long waxed coat stooped over a beak that is longer than
## his head, the hood sunk between his shoulders, a crooked staff with a censer
## swinging from it. He does not walk, he is carried by his hem and goes on his
## staff; the coat opens like a mouth and the lining of it is bone. Right is -X.
## Vectors are metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Token := preload("res://scripts/modes/endless/bosses/token_meshes.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const DARK := Knife.DARK
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.13
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"throw": false, "after": false, "lancet": false, "lancet1": false}
const SHOWN := ["wide", "walk0", "throw", "walk2", "spent0", "ward0", "bow1", "lancet"]

## bend: waist, chest, shoulder, neck. hem: how wide the coat stands. wing: he
## holds it out by the hands. beak: degrees down; jaw: how far it is open; look:
## degrees the head is turned to his right. staff: the way the staff runs up from
## its foot; swing: the censer, radians off the plumb.
const POSES := {
	"walk0": {"bend": [8, 18, 36, 58], "twist": -8, "hem": 1.24, "trail": -0.30, "right": Vector3(-0.72, 2.45, 0.85), "left": Vector3(0.95, 2.35, 0.95), "beak": 30, "staff": Vector3(0.10, 1.0, 0.34), "swing": 0.30},
	"walk1": {"bend": [10, 20, 38, 60], "twist": -3, "hem": 1.15, "trail": -0.45, "bob": 0.10, "right": Vector3(-0.70, 2.55, 0.85), "left": Vector3(0.95, 2.45, 0.70), "beak": 26, "staff": Vector3(0.12, 1.0, 0.10), "swing": 0.08, "look": -18},
	"walk2": {"bend": [8, 18, 36, 58], "twist": 8, "hem": 1.24, "trail": -0.30, "right": Vector3(-0.72, 2.30, 0.85), "left": Vector3(0.95, 2.50, 0.55), "beak": 32, "staff": Vector3(0.14, 1.0, -0.12), "swing": -0.28},
	"walk3": {"bend": [10, 20, 38, 60], "twist": 3, "hem": 1.15, "trail": -0.45, "bob": 0.10, "right": Vector3(-0.70, 2.40, 0.85), "left": Vector3(0.95, 2.40, 0.80), "beak": 28, "staff": Vector3(0.12, 1.0, 0.16), "swing": -0.06, "look": -8},
	# The curtain: shut to the beak, thrown open, and down he goes to the house.
	"bud": {"bend": [-2, 2, 14, 34], "hem": 1.05, "bud": true, "right": Vector3(-0.35, 3.0, 1.0), "left": Vector3(0.40, 2.8, 1.05), "beak": 46, "staff": Vector3(-0.06, 1.0, 0.05), "swing": 0.0},
	"wide": {"bend": [-8, -10, -2, 12], "hem": 0.78, "wing": true, "right": Vector3(-3.3, 4.55, 0.15), "left": Vector3(3.15, 3.65, 0.25), "beak": -4, "jaw": 34, "look": -20, "staff": Vector3(0.55, 1.0, 0.05), "swing": 0.5},
	"wide1": {"bend": [-12, -14, -6, 8], "hem": 0.78, "wing": true, "right": Vector3(-3.5, 4.15, 0.0), "left": Vector3(3.0, 4.0, 0.1), "beak": -12, "jaw": 50, "look": -10, "staff": Vector3(0.62, 1.0, 0.0), "swing": 0.2},
	"bow0": {"bend": [26, 44, 62, 80], "hem": 0.95, "wing": true, "right": Vector3(-2.6, 2.6, -1.0), "left": Vector3(1.0, 1.6, 1.9), "beak": 60, "staff": Vector3(0.05, 1.0, 0.25), "swing": 0.0},
	"bow1": {"bend": [52, 78, 94, 104], "hem": 1.0, "wing": true, "sink": 0.25, "right": Vector3(-3.0, 2.9, -1.1), "left": Vector3(1.3, 0.75, 2.35), "beak": 92, "staff": Vector3(0.1, 1.0, -0.3), "swing": 0.1},
	"bow2": {"bend": [58, 86, 102, 112], "hem": 1.0, "wing": true, "sink": 0.35, "right": Vector3(-3.1, 2.6, -1.0), "left": Vector3(1.4, 0.6, 2.3), "beak": 98, "staff": Vector3(0.1, 1.0, -0.36), "swing": -0.1},
	# The flask.
	"pour": {"bend": [10, 24, 38, 54], "twist": -30, "hem": 1.15, "right": Vector3(-1.2, 1.7, 0.4), "left": Vector3(0.95, 2.6, 1.1), "beak": 44, "flask": true, "staff": Vector3(0.2, 1.0, 0.2), "swing": 0.15},
	"aloft": {"bend": [-16, -22, -12, 6], "twist": -38, "hem": 1.05, "trail": -0.2, "right": Vector3(-1.75, 4.25, -0.45), "left": Vector3(1.75, 3.0, 1.35), "beak": 0, "jaw": 20, "flask": true, "look": -26, "staff": Vector3(0.45, 1.0, 0.35), "swing": 0.45},
	"throw": {"bend": [24, 46, 66, 78], "twist": 42, "hem": 1.15, "trail": 0.3, "right": Vector3(0.35, 2.1, 2.75), "left": Vector3(1.9, 2.5, -1.2), "beak": 50, "jaw": 24, "staff": Vector3(0.3, 1.0, -0.5), "swing": -0.6},
	"after": {"bend": [30, 54, 72, 84], "twist": 56, "hem": 1.15, "trail": 0.25, "right": Vector3(1.35, 1.35, 2.1), "left": Vector3(1.9, 2.9, -1.2), "beak": 56, "staff": Vector3(0.3, 1.0, -0.45), "swing": -0.2},
	# The lancet, reaching further than an arm does.
	"lancet": {"bend": [30, 52, 70, 78], "twist": 22, "hem": 1.1, "trail": 0.35, "right": Vector3(-0.35, 2.1, 3.0), "left": Vector3(1.9, 3.4, -0.6), "beak": 44, "jaw": 30, "blade": Vector3(0.05, -0.28, 1), "staff": Vector3(0.35, 1.0, -0.4), "swing": -0.5},
	"lancet1": {"bend": [22, 40, 58, 70], "twist": 12, "hem": 1.1, "trail": 0.2, "right": Vector3(-0.55, 2.4, 2.55), "left": Vector3(1.8, 3.7, -0.5), "beak": 36, "jaw": 44, "blade": Vector3(0.10, 0.05, 1), "staff": Vector3(0.3, 1.0, -0.3), "swing": 0.3},
	"draw": {"bend": [-8, -6, 8, 28], "twist": -26, "hem": 1.1, "right": Vector3(-1.0, 3.5, -0.4), "left": Vector3(0.95, 2.9, 1.3), "beak": 24, "blade": Vector3(-0.35, 0.9, 0.2), "look": -22, "staff": Vector3(0.05, 1.0, 0.25), "swing": 0.0},
	# Wards: shut up tight in his own weather.
	"ward0": {"bend": [-2, 2, 12, 30], "hem": 1.15, "bud": true, "smoke": 0.0, "right": Vector3(-0.30, 3.1, 1.0), "left": Vector3(0.36, 2.9, 1.05), "beak": 34, "staff": Vector3(-0.04, 1.0, 0.04), "swing": 0.0},
	"ward1": {"bend": [2, 6, 16, 34], "hem": 1.22, "bud": true, "smoke": 0.9, "right": Vector3(-0.34, 3.0, 1.0), "left": Vector3(0.36, 3.0, 1.05), "beak": 38, "staff": Vector3(-0.04, 1.0, 0.04), "swing": 0.12},
	# Spent: the coat has fallen in, the staff lies, the beak hangs.
	"spent0": {"bend": [24, 48, 78, 112], "kneel": true, "hem": 1.75, "right": Vector3(-1.45, 0.25, 1.6), "left": Vector3(1.35, 0.25, 1.75), "beak": 62, "jaw": 40, "open": 0.1, "staff": Vector3(0.55, 0.04, 1.0)},
	"spent1": {"bend": [30, 54, 84, 120], "kneel": true, "hem": 1.75, "right": Vector3(-1.50, 0.25, 1.6), "left": Vector3(1.40, 0.25, 1.75), "beak": 72, "jaw": 54, "open": 0.1, "staff": Vector3(0.55, 0.04, 1.0)},
	"flinch": {"bend": [-14, -24, -24, -12], "twist": 22, "hem": 1.25, "trail": 0.4, "right": Vector3(-1.9, 3.6, 0.6), "left": Vector3(2.0, 3.4, 0.4), "beak": -22, "jaw": 40, "open": 0.1, "look": 14, "staff": Vector3(0.6, 1.0, -0.2), "swing": 0.7},
	# The coat comes down by itself. There was not much in it.
	"fall0": {"bend": [-18, -30, -34, -30], "twist": 14, "hem": 0.95, "wing": true, "right": Vector3(-2.6, 4.7, -0.5), "left": Vector3(2.8, 4.9, -0.4), "beak": -50, "jaw": 66, "open": 0.0, "staff": Vector3(1.0, 0.5, -0.3), "swing": 1.0},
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
	# A short neck: the head hangs before the shoulders, not over them.
	var pts: Array = Knife.spine(hip, [0.80, 0.74, 0.46, 0.26], p.bend)
	var foot := Vector3(0, 0.05, float(p.get("trail", 0.0)))
	var hem: float = p.hem
	var bud: bool = p.get("bud", false)
	var wing: bool = p.get("wing", false)
	var waist := lerpf(hem, 0.70, 0.66)
	var h := Knife.Hide.new([foot, foot.lerp(hip, 0.5) + Vector3(0, 0, -0.05)] + pts,
		[Vector2(hem * 1.05, hem), Vector2(lerpf(hem, waist, 0.55), lerpf(hem, waist, 0.6)), Vector2(waist, waist * 0.9), Vector2(0.72, 0.62) * (1.12 if bud else 1.0), Vector2(0.96, 0.70), Vector2(0.62, 0.50), Vector2(0.30, 0.28)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			# Heavy folds low, and the hump of his back where the shoulders rise.
			var low := clampf(1.0 - u / 2.6, 0.0, 1.0)
			var hump := smoothstep(3.6, 4.6, u) * (1.0 - smoothstep(5.0, 5.8, u)) * maxf(0.0, -cos(a)) * 0.22
			return 1.0 + low * (0.10 * cos(a * 7.0 + 0.4) + 0.07 * cos(a * 4.0 + 1.3 + u)) + hump)
	k.skin(k.dark, h, 24, INK)
	k.rags(k.dark, h, 0.06, [[0.3, 0.2, 0.18], [0.95, 0.18, 0.42], [1.5, 0.2, 0.22], [2.1, 0.2, 0.55], [2.65, 0.2, 0.34], [3.2, 0.22, 0.62], [3.85, 0.2, 0.28], [4.45, 0.2, 0.50], [5.05, 0.2, 0.24], [5.65, 0.18, 0.40]], INK, 0.9, Vector3(0, -0.05, 0))
	# The wax: a few long knives of light down the coat, longest at its turn, none even.
	if not wing:
		# Seen from far off it stands open on its lining.
		k.gouge(h, Vector2(2.5, 0.12), Vector2(0.06, 0.24), 0.30, Knife.DARK_TO_BONE, 0.0, 0.03)
		for c: Array in [[3.5, 0.95, 0.30, 1.22, 0.12], [2.6, 0.55, 0.9, 0.70, 0.085], [3.6, 5.70, 1.1, 5.88, 0.10], [2.2, 5.30, 0.4, 5.12, 0.08], [3.2, 1.55, 1.4, 1.70, 0.075], [1.6, 2.0, 0.2, 2.12, 0.09]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	else:
		for c: Array in [[2.4, 3.3, 0.3, 3.45, 0.11], [1.6, 0.4, 0.2, 0.5, 0.08]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	# The cape over the shoulders, higher behind, hanging in strips.
	k.rags(k.dark, h, 4.7, [[0.55, 0.32, 0.55], [1.25, 0.36, 0.95], [1.95, 0.36, 0.70], [2.7, 0.38, 1.30], [3.35, 0.38, 1.05], [4.0, 0.36, 1.35], [4.7, 0.36, 0.80], [5.45, 0.32, 0.60]], INK, 0.48)
	for c: Array in [[4.5, 1.15, 3.7, 0.95, 0.075], [4.45, 4.85, 3.85, 5.05, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.26)
	if wing:
		_wing(k, h, p.right, -1.0, p)
		_wing(k, h, p.left, 1.0, p)
	_belt(k, h, bud)
	_head(k, h, pts, p)
	_arms(k, h, p)
	if p.has("staff"):
		_staff(k, p.left, p)
	if p.has("smoke"):
		_smoke(k, float(p.smoke))
	return k


## The coat held out: black without, a few wedges of bone within, no two alike.
static func _wing(k: Knife, h: Knife.Hide, hand: Vector3, s: float, p: Dictionary) -> void:
	var root := h.at(4.3, s * 1.0, 0.0) + Vector3(0, 0.05, -0.18)
	var low := h.at(0.25, s * 1.5, 0.15) + Vector3(s * 0.35, 0.0, -0.25)
	var mid := Vector3(lerpf(hand.x, low.x, 0.35) + s * 0.75, lerpf(hand.y, low.y, 0.62), lerpf(hand.z, low.z, 0.5) - 0.15)
	var normal := (hand - root).cross(low - root).normalized() * s * -1.0
	if normal.z < 0.0:
		normal = -normal
	var n := 14
	var edge: Array[Vector3] = []
	# Torn, and torn differently on each side.
	var bite := [0.20, 0.08, 0.30, 0.12, 0.26, 0.06, 0.22] if s > 0.0 else [0.12, 0.26, 0.10, 0.32, 0.08, 0.20, 0.16]
	for i in n + 1:
		var t := i / float(n)
		var e := hand.bezier_interpolate(hand.lerp(mid, 0.8), mid.lerp(low, 0.2), low, t)
		if i % 2 == 1:
			e = e.lerp(root.lerp(low, t * 0.8), bite[i / 2])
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
	# The lining: three or four wedges, not a fan of them.
	var face := normal * 0.16
	var which := [0, 4, 6, 10] if s > 0.0 else [2, 6, 12]
	for i: int in which:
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


## Two flasks on a cord at his side, and the clasp at his throat.
static func _belt(k: Knife, h: Knife.Hide, bud: bool) -> void:
	k.marks.gem(h.at(4.4, -0.35, 0.16), (h.out(4.4, -0.35) + Vector3.UP * 0.3).normalized(), 0.16, TRIM)
	if bud:
		return
	var cord := []
	for i in 9:
		cord.append(h.at(2.65 - 0.16 * sin(i / 8.0 * PI), -1.4 + 2.5 * i / 8.0, 0.06))
	k.dark.tube(cord, Knife.taper(0.05, 0.05, 9), INK, 4)
	for c: Array in [[2.30, 1.35, 0.70], [2.15, -1.55, 0.56]]:
		Token.bottle(k, h.at(c[0], c[1], 0.20), (Vector3.UP + h.out(c[0], c[1]) * 0.25).normalized(), c[2])


## The hood: a black cowl sunk between the shoulders, its long point thrown back
## and off to one side; light only on the upper hem of its mouth; out of the dark
## a beak.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", -30.0))))
	var left := Vector3.UP.cross(flat)
	var tip := deg_to_rad(float(p.beak))
	var face := flat * cos(tip) - Vector3.UP * sin(tip)
	var up := left.cross(face) * -1.0
	# The cowl follows the beak down only by half.
	var bow := flat * cos(tip * 0.5) - Vector3.UP * sin(tip * 0.5)
	var mid := neck + Vector3.UP * 0.16 + flat * 0.10
	_hood(k, mid, bow, left.cross(bow) * -1.0, left, true)
	_beak(k, mid + bow * 0.34 - up * 0.08, face, up, left, float(p.get("jaw", 0.0)), 1.25)


static func _hood(k: Knife, mid: Vector3, face: Vector3, up: Vector3, left: Vector3, glass: bool) -> void:
	var cowl := Knife.Hide.new([mid - face * 0.46 - up * 0.04, mid - face * 0.12 + up * 0.02, mid + face * 0.20 + up * 0.04, mid + face * 0.34 + up * 0.02],
		[Vector2(0.44, 0.40), Vector2(0.60, 0.56), Vector2(0.54, 0.50), Vector2(0.46, 0.42)], 0.0, 2,
		func(u: float, a: float) -> float: return 1.0 + 0.06 * cos(a * 3.0 + 0.9 + u) + 0.04 * cos(a * 5.0), up)
	k.skin(k.dark, cowl, 12, INK)
	# Its point: a short hook back off the crown, then hanging off to his left.
	k.dark.tube([mid + up * 0.20 - face * 0.14, mid + up * 0.40 - face * 0.40 + left * 0.08, mid + up * 0.44 - face * 0.62 + left * 0.24, mid + up * 0.28 - face * 0.74 + left * 0.50, mid + up * 0.02 - face * 0.74 + left * 0.76, mid - up * 0.24 - face * 0.66 + left * 0.92],
		[0.44, 0.30, 0.20, 0.13, 0.07, 0.02], INK, 9)
	# The hem of its mouth, lit above only, broken twice.
	var hole := mid + face * 0.36
	for c: Array in [[-1.25, -0.40, 0.08], [-0.18, 0.62, 0.11], [0.95, 1.35, 0.06]]:
		var n := 4
		var was: Array[Vector3] = []
		for i in n + 1:
			var a := lerpf(c[0], c[1], i / float(n))
			var r := 0.46 + (0.03 if i % 2 else 0.0)
			var w := float(c[2]) * Knife.BOLD * sin(PI * pow(i / float(n), 0.7))
			var ring := left * sin(a) * 0.95 + up * cos(a) * 0.92
			var now: Array[Vector3] = [hole + ring * r + face * 0.03, hole + ring * (r - w) + face * 0.03]
			if was:
				k.marks.quad(was[0], now[0], now[1], was[1], BONE, hole - face)
			was = now
	# Out of the black of it: two glasses, narrow with the light on them, uneven.
	k.dark.gem(hole - face * 0.10 - up * 0.04, face, 0.34, INK)
	if glass:
		var out := (face + up * 0.55).normalized()
		k.slits(hole + face * 0.12 + up * 0.10, out, left, 0.12, 0.17, BONE, 0.22)


## A beak longer than his head, waxed leather, black near and the enemy's ink from
## far off, one broad knife of light down its ridge out of the dark of the hood, a
## seam stitched down one side, and the tip stained with what it has been in.
static func _beak(k: Knife, at: Vector3, face: Vector3, up: Vector3, left: Vector3, jaw: float, size: float) -> void:
	var gape := deg_to_rad(jaw)
	var top := []
	var rs := [0.31, 0.25, 0.18, 0.12, 0.065, 0.02]
	var sizes := []
	for i in 6:
		var t := i / 5.0
		top.append(at + (face * (t * 1.6) + up * (0.12 * sin(t * PI) - 0.42 * t * t + sin(gape * 0.35) * t) - left * 0.08 * t * t) * size)
		sizes.append(Vector2(0.94, 1.0) * float(rs[i]) * size)
	# Round it a = 0 is the ridge, and a > 0 his right.
	var h := Knife.Hide.new(top, sizes, 0.0, 2, Callable(), up)
	k.skin(k.dark, h, 9, INK_FAR)
	# The one large cut: wide where the beak leaves the hood, wrapped over the ridge
	# and toward his right, gone before the bend. Seen beyond the lantern it is the
	# palest thing on him; from far off the whole beak is the enemy's ink.
	k.crest(h, 0.30, 3.85, 0.22, 0.04, 0.95, Knife.BONE_FAR)
	if gape > 0.05:
		var low := []
		var way := face * cos(gape * 0.75) - up * sin(gape * 0.75)
		for i in 5:
			low.append(at + (way * (i / 4.0 * 1.15 + 0.1) - up * 0.14 + up * 0.08 * sin(i / 4.0 * PI)) * size)
		k.dark.tube(low, [0.16 * size, 0.14 * size, 0.11 * size, 0.07 * size, 0.02 * size], INK, 7)
		k.marks.tri(at + face * 0.3 * size, top[3] - up * 0.12 * size, low[3] + up * 0.06 * size, RED, at - face)
	# The seam, in the enemy's thread, down his left side only.
	var side := (left * 0.9 + up * 0.4).normalized()
	k.sliver(at + (face * 0.20 + up * 0.08 + left * 0.20) * size, at + (face * 1.0 - up * 0.10 + left * 0.13) * size, 0.05 * size, side, TRIM)
	for i in 3:
		var u: float = [0.34, 0.55, 0.80][i]
		var c := at + (face * u + up * (0.07 - 0.16 * u) + left * (0.20 - 0.07 * u)) * size
		k.sliver(c + (up * 0.07 - face * 0.02) * size, c - (up * 0.08 + face * [0.0, 0.03, -0.02][i]) * size, 0.035 * size, side, TRIM)
	# What it has been in: a stain at the tip, running back underneath.
	var end: Vector3 = top[4]
	var under := -up
	k.marks.tri(end + left * 0.11 * size + under * 0.02 * size, end - left * 0.09 * size + under * 0.03 * size, (top[5] as Vector3) + under * 0.03 * size, RED, end - under)
	k.marks.tri(end + left * 0.10 * size + under * 0.04 * size, end.lerp(top[3], 0.75) + under * 0.12 * size, end - left * 0.06 * size + under * 0.06 * size, RED, end - under)


## The staff: a crooked length of black wood, the crook over his head bound in old
## copper gone to the enemy's green, a censer swinging from it on a chain.
static func _staff(k: Knife, hand: Vector3, p: Dictionary) -> void:
	var d := (p["staff"] as Vector3).normalized()
	var below := 1.25
	if d.y > 0.3:
		below = clampf(hand.y / d.y, 0.9, 3.3)
	var foot := hand - d * below
	var top := hand + d * 1.55
	var side := signf(hand.x + 0.001)
	var hook := Vector3(side * 0.85, 0.0, 0.52)
	hook = (hook - d * hook.dot(d)).normalized()
	var across := d.cross(hook).normalized()
	# Not quite straight: the wood has knots.
	var shaft := [foot, foot.lerp(top, 0.36) + across * 0.05, foot.lerp(top, 0.71) - across * 0.04, top]
	k.dark.tube(shaft, [0.07, 0.085, 0.09, 0.09], INK, 6)
	# The crook, larger than a shepherd's, so that it is known over the crowd.
	var crook := [top, top + d * 0.32 + hook * 0.05, top + d * 0.50 + hook * 0.36, top + d * 0.38 + hook * 0.72, top + d * 0.06 + hook * 0.84]
	var bent := Knife.Hide.new(crook, [0.09, 0.10, 0.095, 0.09, 0.075], 0.0, 3, Callable(), -hook)
	k.skin(k.dark, bent, 7, INK)
	# The copper: a collar at its neck, and a strip down the back of the bend that
	# starts after it, fattest over the top, worn away before the end.
	k.marks.tube([top - d * 0.15, top - d * 0.02, top + d * 0.05], [0.125, 0.135, 0.12], TRIM, 7)
	k.crest(bent, 0.75, 3.65, 0.0, 0.25, 0.95, TRIM)
	k.sliver(foot.lerp(top, 0.80) + hook * 0.06, foot.lerp(top, 0.30) + hook * 0.06 + across * 0.02, 0.06, hook, BONE)
	# The censer hangs plumb from the crook, or swings.
	var hang: Vector3 = crook[4]
	if d.y < 0.3:
		# Lying: the censer is down in the dirt beside it.
		_censer(k, hang + Vector3(0.25, 0.10, 0.25), Vector3(0.7, 0.4, 0.3).normalized())
		return
	var sw: float = p.get("swing", 0.0)
	var down := Vector3(sin(sw), -cos(sw), sin(sw) * 0.3).normalized()
	var pot := hang + down * 0.78
	k.dark.tube([hang, hang.lerp(pot, 0.5) + across * 0.02, pot], [0.035, 0.035, 0.035], INK, 4)
	_censer(k, pot, -down)


## A pierced pot: a black belly, a peaked lid, holes the enemy's ink shows in.
static func _censer(k: Knife, at: Vector3, up: Vector3) -> void:
	var side := up.cross(Vector3.BACK).normalized()
	if side.length_squared() < 0.5:
		side = Vector3.RIGHT
	var out := side.cross(up).normalized()
	k.dark.tube([at, at - up * 0.10, at - up * 0.24, at - up * 0.42, at - up * 0.54, at - up * 0.60], [0.05, 0.16, 0.20, 0.27, 0.18, 0.06], INK_FAR, 9)
	var face := (out + Vector3.UP * 0.6 + Vector3.BACK * 0.6).normalized()
	for c: Array in [[-0.20, 0.06, -0.30, 0.05], [-0.36, -0.10, -0.44, 0.06], [-0.42, 0.11, -0.47, 0.045]]:
		var a := at + up * float(c[0]) + side * float(c[1]) + face * 0.21
		var b := at + up * float(c[2]) + side * (float(c[1]) * 0.6) + face * 0.23
		k.sliver(a, b, float(c[3]), face, TRIM)
	k.sliver(at - up * 0.16 + side * 0.10 + face * 0.16, at - up * 0.30 + side * 0.20 + face * 0.18, 0.045, face, BONE)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.0)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(4.35, side * PI * 0.5, -0.22)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.30, 1.35), bend, [0.36, 0.29, 0.27, 0.38, 0.42], INK, 8)
		var way := (to - elbow).normalized()
		var up := (Vector3.UP - way * way.y)
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		# A sleeve that hangs, then a long black glove.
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
			k.sliver(elbow.lerp(to, 0.25) + up * 0.38, to - way * 0.12 + up * 0.40, 0.07, up)
		k.dark.tube([to - way * 0.14, to + way * 0.20], [0.24, 0.16], INK, 7)
		var fist := (s == 0 and (p.has("flask") or p.has("blade"))) or (s == 1 and p.has("staff") and (p["staff"] as Vector3).y > 0.3)
		k.hand(k.dark, to + way * 0.24, way, up, 0.86, 0.85 if fist else maxf(0.5, float(p.get("open", 0.5))), INK, 0.22, side)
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


## The coat without him.
static func _heap(k: Knife, p: Dictionary) -> void:
	var tall: float = p.heap
	var r: float = p.spread
	var top := Vector3(0.12, tall, 0.10)
	var h := Knife.Hide.new([Vector3(0, 0.04, 0), Vector3(0.03, tall * 0.30, 0), Vector3(0.10, tall * 0.68, 0.04), top], [Vector2(r, r * 0.92), Vector2(r * 0.86, r * 0.78), Vector2(r * 0.52, r * 0.46), Vector2(0.36, 0.34)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + (0.13 * cos(a * 6.0 + u * 2.0) + 0.09 * cos(a * 3.0 + 1.0)) * clampf(1.0 - u / 3.0, 0.15, 1.0))
	k.skin(k.dark, h, 24, INK)
	k.rags(k.dark, h, 0.1, [[0.3, 0.2, 0.5], [1.1, 0.2, 0.3], [1.9, 0.22, 0.7], [2.9, 0.2, 0.4], [3.8, 0.2, 0.75], [4.6, 0.2, 0.35], [5.5, 0.2, 0.6]], INK, 1.0, Vector3.ZERO)
	for c: Array in [[2.5, 0.3, 0.4, 0.6, 0.12], [2.2, 1.3, 0.5, 1.0, 0.09], [2.3, 5.6, 0.6, 5.2, 0.10], [2.0, 4.2, 0.4, 4.0, 0.10]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.2, 0.05)
	var hands := [Vector3(-r * 0.75, 0.12, r * 0.75), Vector3(r * 0.9, 0.12, r * 0.35)]
	if tall < 2.0:
		for i in 2:
			k.hand(k.dark, hands[i], (hands[i] as Vector3) * Vector3(1, 0, 1), Vector3.UP, 0.80, 0.15, INK, 0.5, -1.0 if i == 0 else 1.0)
	# The staff goes down with him and lies across the heap.
	_staff(k, Vector3(r * 0.95, 0.12, r * 0.2), {"staff": Vector3(-0.35, 0.03, 1.0)})
	var tip := deg_to_rad(float(p.beak))
	if p.get("shed", false):
		# The beak falls last, and lies; the hood is empty.
		_beak(k, Vector3(0.55, 0.22, 2.0), Vector3(0.75, -0.02, 0.65).normalized(), Vector3.UP, Vector3(0.65, 0, -0.75).normalized(), 0.0, 1.0)
		k.dark.tube([top + Vector3(0, -0.1, 0), top + Vector3(-0.1, 0.12, -0.25), top + Vector3(-0.3, 0.04, -0.7), top + Vector3(-0.5, -0.12, -0.95)], [0.40, 0.30, 0.14, 0.02], INK, 9)
		k.marks.gem(Vector3(-0.1, tall * 0.62, r * 0.55), Vector3(0, 0.8, 0.6).normalized(), 0.15, TRIM)
		return
	var face := Vector3(0, -sin(tip), cos(tip))
	var up := Vector3.RIGHT.cross(face) * -1.0
	_hood(k, top + Vector3(0, 0.10, 0.05), face, up, Vector3.RIGHT, false)
	_beak(k, top + Vector3(0, 0.05, 0.40), face, up, Vector3.RIGHT, float(p.jaw), 1.0)
