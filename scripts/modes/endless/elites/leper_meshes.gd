extends RefCounted
## The Leper: a bundle of rags on a crutch that winds itself shut and then throws
## itself open like a flower. Bound in pale bands, a pale face with three holes.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.105
const SHOWN := ["hold0", "release", "cloud0", "walk0"]
const BUILD := {"hip": 1.35, "lens": [0.62, 0.62, 0.52, 0.34], "skirt": 1.3, "sides": 18, "folds": 1.4,
	"sizes": [Vector2(1.00, 0.92), Vector2(0.62, 0.56), Vector2(0.60, 0.52), Vector2(0.74, 0.60), Vector2(0.60, 0.50), Vector2(0.30, 0.30)],
	"leg": [0.30, 0.26, 0.2, 0.16, 1.2], "arm": [0.85, 0.95], "widths": [0.30, 0.25, 0.21, 0.23, 0.15], "shoulder": [3.9, 0.22], "hand": 0.66, "armcut": 0.06}

## fly: how far the rags are thrown (0 hang, 1 stand out). crutch: its foot on the
## stones, held in the left hand.
const POSES := {
	"idle0": {"bend": [10, 24, 44, 60], "sway": [-12, -10, -4, 0], "right": Vector3(-0.85, 1.65, 1.05), "left": Vector3(1.35, 2.35, 0.55), "crutch": Vector3(1.55, 0, 0.75), "bell": 0.1, "fly": 0.0},
	"idle1": {"bend": [12, 28, 48, 66], "sway": [-14, -12, -4, 0], "right": Vector3(-0.85, 1.55, 1.1), "left": Vector3(1.35, 2.28, 0.55), "crutch": Vector3(1.55, 0, 0.75), "bell": -0.25, "fly": 0.06},
	# A hop, a drag, and the bell that says keep away.
	"walk0": {"bend": [18, 34, 54, 56], "sway": [-18, -14, -8, 0], "right": Vector3(-0.95, 1.5, 1.1), "left": Vector3(1.35, 2.3, 1.05), "crutch": Vector3(1.65, 0, 1.7), "bell": 0.5, "fly": 0.16, "hemz": -0.45},
	"walk1": {"bend": [8, 22, 42, 60], "sway": [-4, -6, -2, 0], "bob": 0.16, "right": Vector3(-0.9, 1.8, 1.0), "left": Vector3(1.35, 2.6, 0.75), "crutch": Vector3(1.6, 0, 1.0), "bell": 0.0, "fly": 0.22, "hemz": -0.2},
	"walk2": {"bend": [4, 16, 38, 64], "sway": [14, 10, 4, 0], "right": Vector3(-0.95, 1.65, 0.95), "left": Vector3(1.35, 2.4, 0.2), "crutch": Vector3(1.5, 0, 0.1), "bell": -0.5, "fly": 0.1, "hemz": 0.25},
	"walk3": {"bend": [10, 24, 46, 60], "sway": [4, 2, 0, 0], "bob": 0.10, "right": Vector3(-0.9, 1.7, 1.0), "left": Vector3(1.35, 2.5, 0.7), "crutch": Vector3(1.65, 0.35, 0.9), "bell": 0.2, "fly": 0.14},
	# He winds it all in, until there is nothing but a knot with a stick in it.
	"gather": {"bend": [22, 44, 66, 70], "sway": [0, 0, 0, 0], "twist": -30, "sink": 0.25, "right": Vector3(0.45, 1.9, 1.35), "left": Vector3(-0.35, 1.6, 1.35), "crutch": Vector3(1.7, 0, 0.2), "let": true, "tipped": 1.42, "fly": -0.5, "open": 1.0},
	"hold0": {"bend": [34, 66, 90, 84], "twist": -70, "sink": 0.48, "right": Vector3(0.55, 1.45, 1.35), "left": Vector3(-0.50, 1.25, 1.35), "crutch": Vector3(1.75, 0, 0.1), "let": true, "tipped": 1.42, "fly": -1.0, "open": 1.0},
	"hold1": {"bend": [38, 70, 94, 86], "twist": -84, "sink": 0.56, "right": Vector3(0.55, 1.35, 1.35), "left": Vector3(-0.50, 1.15, 1.35), "crutch": Vector3(1.75, 0, 0.1), "let": true, "tipped": 1.42, "fly": -0.86, "open": 1.0},
	# Tighter, lower, and the hole in his face open: he is drawing the breath in.
	"hold2": {"bend": [42, 74, 98, 88], "twist": -94, "sink": 0.62, "right": Vector3(0.55, 1.25, 1.3), "left": Vector3(-0.50, 1.1, 1.3), "crutch": Vector3(1.75, 0, 0.1), "let": true, "tipped": 1.42, "fly": -1.15, "open": 1.0, "shout": 0.45},
	"hold3": {"bend": [45, 77, 101, 89], "twist": -102, "sink": 0.66, "right": Vector3(0.52, 1.2, 1.32), "left": Vector3(-0.48, 1.04, 1.3), "crutch": Vector3(1.75, 0, 0.1), "let": true, "tipped": 1.42, "fly": -1.25, "open": 1.0, "shout": 0.6},
	"tense": {"bend": [44, 78, 100, 90], "twist": -100, "sink": 0.66, "right": Vector3(0.55, 1.2, 1.3), "left": Vector3(-0.50, 1.05, 1.3), "crutch": Vector3(1.75, 0, 0.1), "let": true, "tipped": 1.42, "fly": -1.0, "open": 1.0},
	# Open: every rag at its full length, and the hole he breathes out of.
	"release": {"bend": [-14, -22, -18, 6], "twist": 10, "bob": 0.30, "right": Vector3(-2.15, 3.3, 0.5), "left": Vector3(2.2, 3.5, 0.3), "crutch": Vector3(2.3, 0.3, -0.5), "let": true, "tipped": 1.42, "fly": 1.25, "open": 0.0, "shout": 1.5, "wide": 1.18, "breath": 1.0},
	"cloud0": {"bend": [-8, -14, -10, 14], "twist": 0, "bob": 0.12, "right": Vector3(-2.0, 2.6, 0.75), "left": Vector3(2.05, 2.8, 0.65), "crutch": Vector3(2.1, 0, -0.3), "let": true, "tipped": 1.42, "fly": 0.92, "open": 0.1, "shout": 1.15, "breath": 0.86},
	"cloud1": {"bend": [-6, -10, -6, 20], "twist": 12, "bob": 0.04, "right": Vector3(-2.05, 2.8, 0.6), "left": Vector3(2.0, 2.5, 0.8), "crutch": Vector3(2.1, 0, -0.3), "let": true, "tipped": 1.42, "fly": 0.74, "open": 0.1, "shout": 0.9, "roll": 0.5, "breath": 0.74},
	"cloud2": {"bend": [-10, -16, -12, 12], "twist": -12, "bob": 0.08, "right": Vector3(-1.95, 2.35, 0.9), "left": Vector3(2.1, 3.0, 0.5), "crutch": Vector3(2.1, 0, -0.3), "let": true, "tipped": 1.42, "fly": 1.02, "open": 0.1, "shout": 1.25, "roll": -0.4, "breath": 0.92},
	# Spent: bent double over the crutch he has snatched back, coughing up the last of it.
	"sag0": {"bend": [34, 62, 86, 74], "sway": [-8, -10, -2, 0], "sink": 0.32, "right": Vector3(-0.95, 0.85, 1.45), "left": Vector3(1.25, 1.75, 1.0), "crutch": Vector3(1.75, 0, 1.2), "bell": 0.9, "fly": 0.3, "open": 0.4, "shout": 0.5, "breath": 0.22},
	"sag1": {"bend": [28, 54, 78, 72], "sway": [-12, -12, -4, 0], "sink": 0.24, "right": Vector3(-1.0, 1.0, 1.35), "left": Vector3(1.3, 1.9, 0.9), "crutch": Vector3(1.7, 0, 1.1), "bell": 0.4, "fly": 0.18, "open": 0.5, "shout": 0.3},
# The embrace, for a Lead Rat that comes near: the crutch let go, the arms flung
	# wide; thrown across at it; face down with the arms shut; up on the crutch again.
	"lurch_gather": {"bend": [30, 50, 64, 54], "twist": -14, "sink": 0.42, "right": Vector3(-1.4, 1.7, 0.7), "left": Vector3(1.45, 1.8, 0.6), "crutch": Vector3(1.9, 0, -0.7), "let": true, "tipped": 1.42, "fly": -0.3, "open": 0.6, "shout": 0.3},
	"lurch_hold0": {"bend": [12, 18, 26, 34], "sway": [-8, -6, -2, 0], "sink": 0.22, "fore": 0.15, "right": Vector3(-2.3, 2.7, 1.0), "left": Vector3(2.25, 2.95, 0.85), "crutch": Vector3(1.9, 0, -0.7), "let": true, "tipped": 1.42, "fly": 0.6, "open": 0.0, "shout": 0.85, "wide": 1.1},
	"lurch_hold1": {"bend": [16, 22, 30, 36], "sway": [8, 6, 2, 0], "sink": 0.28, "fore": 0.2, "right": Vector3(-2.4, 2.9, 0.9), "left": Vector3(2.35, 2.75, 1.0), "crutch": Vector3(1.9, 0, -0.7), "let": true, "tipped": 1.42, "fly": 0.78, "open": 0.0, "shout": 1.05, "wide": 1.15},
	"lurch_air": {"bend": [62, 78, 84, 62], "air": 0.7, "fore": 0.9, "right": Vector3(-2.0, 2.3, 2.6), "left": Vector3(1.95, 2.4, 2.5), "crutch": Vector3(1.6, 0, -2.2), "let": true, "tipped": 1.5, "fly": 1.25, "open": 0.0, "shout": 1.3, "wide": 1.18},
	"lurch_land": {"bend": [84, 96, 98, 94], "sink": 1.1, "fore": 0.5, "right": Vector3(-0.75, 0.3, 2.3), "left": Vector3(0.7, 0.3, 2.35), "crutch": Vector3(1.2, 0, -2.6), "let": true, "tipped": 1.5, "fly": 0.55, "open": 0.0, "shout": 0.4, "flat": true},
	"lurch_up0": {"bend": [52, 78, 92, 82], "sink": 0.78, "fore": 0.3, "right": Vector3(-1.1, 0.4, 1.7), "left": Vector3(1.35, 1.2, 1.3), "crutch": Vector3(1.65, 0, 1.45), "fly": 0.32, "open": 0.3, "shout": 0.3},
	"lurch_up1": {"bend": [42, 68, 90, 78], "sway": [-6, -8, -2, 0], "sink": 0.5, "fore": 0.2, "right": Vector3(-1.0, 0.7, 1.55), "left": Vector3(1.3, 1.55, 1.15), "crutch": Vector3(1.7, 0, 1.25), "fly": 0.24, "open": 0.4, "shout": 0.5, "breath": 0.15},
	"flinch": {"bend": [-14, -18, -6, 22], "sway": [12, 10, 0, 0], "right": Vector3(-1.5, 2.7, 0.6), "left": Vector3(1.6, 2.6, 0.2), "crutch": Vector3(1.9, 0, 0.5), "bell": 0.9, "fly": 0.5},
	"fall0": {"bend": [-22, -30, -20, 0], "sway": [14, 10, 4, 0], "right": Vector3(-1.5, 3.1, -0.2), "left": Vector3(1.5, 3.0, -0.2), "crutch": Vector3(2.2, 0, 0.6), "let": true, "tipped": 1.42, "fly": 0.6, "open": 0.2, "shout": 0.9},
	"fall1": {"bend": [16, 40, 70, 84], "sink": 0.55, "sway": [-10, -10, 0, 0], "right": Vector3(-1.2, 0.8, 1.1), "left": Vector3(1.2, 0.8, 1.0), "let": true, "crutch": Vector3(1.9, 0, 0.6), "tipped": 0.7, "fly": 0.3, "open": 0.3},
	"fall2": {"bend": [66, 92, 98, 96], "sink": 0.95, "right": Vector3(-1.35, 0.2, 1.5), "left": Vector3(1.3, 0.2, 1.7), "let": true, "crutch": Vector3(1.9, 0, 0.6), "tipped": 1.25, "fly": 0.35, "open": 0.1, "flat": true},
	"fall3": {"bend": [84, 96, 98, 96], "sink": 1.12, "right": Vector3(-1.4, 0.15, 1.6), "left": Vector3(1.35, 0.15, 1.8), "let": true, "crutch": Vector3(1.9, 0, 0.6), "tipped": 1.5, "fly": 0.28, "open": 0.0, "flat": true},
}
## The rags: [u, a, length, lean, width].
const RAGS := [[3.9, 1.15, 1.75, 0.35, 0.21], [3.7, 2.2, 2.2, -0.3, 0.24], [3.9, 3.3, 1.5, 0.4, 0.2], [3.7, 4.25, 2.35, 0.3, 0.24], [3.9, 5.2, 1.6, -0.35, 0.2],
	[2.5, 1.75, 1.25, -0.4, 0.2], [2.4, 4.6, 1.35, 0.45, 0.2]]


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	# Two black legs, one of them short, and what he stands on instead.
	var hip: Vector3 = body["hip"]
	if not p.get("flat", false):
		k.dark.tube([Vector3(hip.x * 0.5 - 0.32, 0.5, 0.2), Vector3(hip.x * 0.5 - 0.36, 0.16, 0.45), Vector3(hip.x * 0.5 - 0.40, 0.10, 0.95)], [0.2, 0.22, 0.1], INK, 7)
		k.dark.tube([Vector3(0.35, 0.6, 0.1), Vector3(0.40, 0.05, 0.25)], [0.15, 0.10], INK, 6)
	_bands(k, h, p)
	var fly: float = p.fly
	for i in RAGS.size():
		_rag(k, h, i, fly, float(i % 3 - 1) * (0.3 + float(p.get("roll", 0.0))))
	_hood(k, body, p)
	_arms(k, p, body)
	_crutch(k, p)
	if p.has("breath"):
		_breath(k, body, float(p.breath), float(p.get("roll", 0.0)))
	return k


## What he breathes on you: rolls of it out of the hole in his face, down onto the
## street as far as the cloud he throws, a bone line in each, as smoke is cut.
static func _breath(k: Knife, body: Dictionary, far: float, roll := 0.0) -> void:
	var at: Array = body["head"]
	var mouth: Vector3 = (at[0] as Vector3) + (at[1] as Vector3) * 0.62 - (at[2] as Vector3) * 0.2
	var land := Vector3(mouth.x * 0.3, 0.3, mouth.z + 5.6 * far)
	var side := Vector3.RIGHT
	for c: Array in [[0.08, 0.42, 0.0, 1.0], [0.3, 0.75, 0.3, -1.0], [0.52, 0.95, -0.34, 1.0], [0.78, 1.35, 0.2, -1.0], [0.96, 1.1, -0.5, 1.0]]:
		var u: float = c[0]
		if u > far + 0.25:
			break
		var s: float = float(c[1]) * (0.3 + 0.7 * far)
		var root := mouth.lerp(land, u) + Vector3.UP * sin(u * PI * 0.8) * 1.7 * far + side * (float(c[2]) * (0.5 + u * 2.6) + roll * u * 1.4) * far
		var turn: float = c[3]
		var line := [root, root + side * turn * s * 0.55 + Vector3.UP * s * 0.15, root + side * turn * s * 1.05 + Vector3.UP * s * 0.7, root + side * turn * s * 0.78 + Vector3.UP * s * 1.25, root + side * turn * s * 0.22 + Vector3.UP * s * 1.1, root + side * turn * s * 0.34 + Vector3.UP * s * 0.68]
		k.dark.tube(Knife.curve(line, 2), [0.03, 0.14 * s, 0.24 * s, 0.32 * s, 0.34 * s, 0.30 * s, 0.25 * s, 0.18 * s, 0.12 * s, 0.07 * s, 0.02], INK, 6)
		k.sliver(root + side * turn * s * 1.14 + Vector3(0, s * 0.4, s * 0.2), root + side * turn * s * 0.9 + Vector3(0, s * 1.3, s * 0.2), 0.1 * s, Vector3(0, 0.4, 0.9), BONE, side * turn * s * 0.2)
	# Where it comes down, the street is wet with it.
	if far > 0.5:
		Parts.smear(k, [land + Vector3(-1.6 * far, 0, -0.6), land + Vector3(-0.8 * far, 0, -0.2), land + Vector3(0.1, 0, 0.1), land + Vector3(0.9 * far, 0, -0.1), land + Vector3(1.7 * far, 0, -0.5)], 0.32 * far)


## Bands wound round him, lap over lap.
static func _bands(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var turn: float = deg_to_rad(float(p.get("twist", 0.0))) * 0.4
	for c: Array in [[3.5, 0.95, 2.95, 2.35, 0.11], [3.05, -0.75, 2.6, 1.05, 0.13], [2.5, -1.0, 2.05, 0.55, 0.11], [3.5, -0.5, 2.8, -1.8, 0.10], [2.25, 0.85, 2.5, 1.75, 0.08], [3.6, 3.4, 2.9, 4.6, 0.11], [2.8, 2.4, 2.4, 3.9, 0.12], [1.85, -1.5, 1.55, 0.1, 0.08]]:
		k.gouge(h, Vector2(c[0], float(c[1]) + turn), Vector2(c[2], float(c[3]) + turn), c[4], LINEN, 0.0, 0.05)
	# The folds of what hangs below them.
	for c: Array in [[0.05, 1.15, 1.2, 1.0, 0.10], [0.1, 5.5, 1.5, 5.75, 0.09], [0.05, 4.4, 0.9, 4.5, 0.11], [0.1, 2.5, 1.1, 2.4, 0.09], [0.15, 0.3, 0.9, 0.35, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	# Sores: one of them is fresh.
	Parts.hole(k, h.at(2.72, 0.15, 0.10), h.out(2.72, 0.15), Vector3.UP, 0.13, 0.17, RED)


## One rag. Wound in, hanging, or thrown. Two black for every pale one.
static func _rag(k: Knife, h: Knife.Hide, i: int, fly: float, curl: float) -> void:
	var c: Array = RAGS[i]
	var pale := i % 3 == 2
	var a: float = c[1]
	var root := h.at(c[0], a, 0.02)
	var out := h.out(c[0], a)
	out.y = out.y * 0.4
	out = out.normalized()
	var side := out.cross(Vector3.UP).normalized()
	var long: float = c[2]
	var path := []
	var n := 7
	if fly < 0.0:
		# Round and round him.
		for j in n:
			var t := j / float(n - 1)
			path.append(h.at(maxf(0.6, float(c[0]) - 1.1 * t * absf(fly)), a + 2.4 * t * (0.5 - fly), 0.09 + 0.05 * sin(j * 2.0)))
	else:
		for j in n:
			var t := j / float(n - 1)
			var hang := Vector3.DOWN * long * t + out * 0.34 * sin(t * PI * 0.6) + side * float(c[3]) * t * t
			var flung := out * long * t * (1.45 - 0.2 * t) + Vector3.UP * (0.75 * sin(t * 2.2) * long * 0.5) + side * (float(c[3]) * sin(t * PI) + curl * t * t)
			var at := root + hang.lerp(flung, minf(fly, 1.0)) * (1.0 + maxf(0.0, fly - 1.0))
			at.y = maxf(at.y, 0.07 + 0.03 * j)
			path.append(at)
	var w: float = float(c[4]) * 1.1
	var face := (out * 0.5 + Vector3(0, 0.7, 0.6)).normalized()
	k.strap(k.pale if pale else k.dark, path, [w * 0.7, w, w * 1.15, w * 1.1, w, w * 0.8, w * 0.3], 0.06, face, LINEN if pale else Knife.INK_FAR)
	var page := Vector3(0, 0.6, 0.8)
	k.sliver(path[1] + page * 0.07, (path[4] as Vector3) + page * 0.07, w * 0.36, page, INK if pale else TRIM if float(c[3]) > 0.0 else BONE)


static func _hood(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.20, 0.75)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	var shout: float = p.get("shout", 0.0)
	var head := Knife.Hide.new([mid - face * 0.46, mid - face * 0.06, mid + face * 0.28, mid + face * 0.42], [0.38, 0.70, 0.62, 0.50], 0.0, 2, Callable(), up)
	k.skin(k.dark, head, 12, INK)
	# The point of it hangs forward like a wilted leaf, or is thrown back.
	var droop := 0.0 if shout > 0.0 else 0.25
	k.dark.tube([mid + up * 0.30 - face * 0.05, mid + up * 0.76 - face * 0.06, mid + up * 1.08 - face * 0.10 + left * 0.22, mid + up * (1.12 - droop) - face * 0.16 + left * 0.62, mid + up * (0.80 - droop * 2.0) - face * 0.10 + left * 0.98], [0.56, 0.42, 0.27, 0.15, 0.03], INK, 8)
	k.sliver(mid + up * 0.52 + face * 0.34 - left * 0.34, mid + up * 1.06 + left * 0.12, 0.085, (up + face).normalized())
	k.sliver(mid - face * 0.2 + up * 0.52 + left * 0.40, mid + up * 0.98 + left * 0.16, 0.07, (up + left * 0.5 + face * 0.4).normalized())
	# A face bound up, and three holes left in it.
	var hole := mid + face * 0.45
	k.pale.tube([hole - face * 0.14, hole - face * 0.02, hole + face * 0.06], [0.44, 0.42 + 0.03 * shout, 0.30], LINEN, 10)
	var over := hole + face * 0.10
	Parts.hole(k, over + left * 0.16 + up * 0.10, face, up, 0.13, 0.17)
	Parts.hole(k, over - left * 0.17 + up * 0.05, face, up, 0.09, 0.08)
	if shout > 0.0:
		Parts.hole(k, over - up * 0.18 + left * 0.02, face, up, 0.07 + 0.06 * shout, 0.06 + 0.14 * shout)
	else:
		k.sliver(over - up * 0.14 + left * 0.10, over - up * 0.26 - left * 0.10, 0.045, face, INK)
	k.sliver(over + left * 0.36 + up * 0.30, over - left * 0.30 + up * 0.22, 0.03, face, INK)


static func _arms(k: Knife, p: Dictionary, body: Dictionary) -> void:
	var h: Knife.Hide = body["h"]
	var f := h.turn(3.9)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(3.9, side * PI * 0.5, -0.22)
		var bend := (f.x * side + Vector3.DOWN * 0.5 - f.z * 0.3).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.2 + f.z * 0.2).normalized()
		# A sleeve like a bell with a bone lip; the arm in it is bound.
		var elbow := Knife.joint(from, to, 0.85, 0.95, bend)
		k.dark.tube([from, from.lerp(elbow, 0.5), elbow, elbow.lerp(to, 0.4), elbow.lerp(to, 0.62)], [0.34, 0.30, 0.31, 0.38, 0.45], INK, 9)
		k.pale.tube([elbow.lerp(to, 0.58), elbow.lerp(to, 0.86), to], [0.22, 0.19, 0.18], LINEN, 8)
		var way := (to - elbow).normalized()
		var up := Parts.over(to - elbow)
		k.sliver(from.lerp(elbow, 0.1) + up * 0.33, elbow.lerp(to, 0.45) + up * 0.42, 0.08, up)
		k.pale.tube([elbow.lerp(to, 0.74), elbow.lerp(to, 0.80)], [0.215, 0.205], INK, 8)
		# Fewer fingers than he had.
		for c: Array in [[-0.12, 0.38], [0.06, 0.44], [0.18, 0.20]]:
			var root := to + way.cross(up) * float(c[0])
			var open: float = p.get("open", 0.6)
			k.dark.tube([root - way * 0.1, root + way * float(c[1]) * 0.6, root + (way * (1.0 - open) - up * open).normalized() * float(c[1]) * 1.1], [0.11, 0.10, 0.04], INK, 5)
		if s == 0 and p.has("bell"):
			_bell(k, to + way * 0.10, p.bell)


## What he must ring: the one thing on him with any colour.
static func _bell(k: Knife, at: Vector3, swing: float) -> void:
	var down := Vector3(sin(swing), -cos(swing), 0.25).normalized()
	k.dark.tube([at + down * 0.02, at + down * 0.16, at + down * 0.42, at + down * 0.62, at + down * 0.70], [0.06, 0.20, 0.27, 0.40, 0.45], Knife.INK_FAR, 9)
	k.marks.tube([at + down * 0.56, at + down * 0.71], [0.40, 0.47], TRIM, 9)
	k.dark.tube([at + down * 0.6, at + down * 0.92], [0.05, 0.12], INK, 6)

static func _crutch(k: Knife, p: Dictionary) -> void:
	var foot: Vector3 = p.get("crutch", Vector3(1.6, 0, 0.6))
	var top: Vector3 = (p.left as Vector3) + Vector3(-0.05, 0.75, -0.2)
	if p.get("let", false):
		# It stands where he left it, leaning on nothing, or lies.
		var tip: float = p.get("tipped", 0.0)
		top = foot + Vector3(0.25 + sin(tip) * 2.9, 3.2 * cos(tip) + 0.12, -0.2 + 0.3 * sin(tip))
		foot.y += 0.12
	var along := (top - foot).normalized()
	k.dark.tube([foot, foot.lerp(top, 0.5), top], [0.10, 0.12, 0.13], INK, 6)
	var across := along.cross(Vector3(0, 0.59, 0.81)).normalized()
	k.dark.tube([top - across * 0.42 + along * 0.06, top, top + across * 0.46 + along * 0.02], [0.10, 0.15, 0.10], INK, 6)
	k.pale.tube([top - across * 0.30 + along * 0.05, top + across * 0.30 + along * 0.05], [0.18, 0.18], LINEN, 7)
