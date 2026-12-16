extends RefCounted
## The Piper's Journeyman: a boy in a cloak too big for him, black, patched in his
## master's bone and the enemy's ink, who skips where his master dances and plays a
## tin whistle where his master plays the long pipe. A quill stub in his cap for the
## feather he has not got, and one rat that came along. Right is -X. Vectors are
## metres from his feet, +Z ahead. The director draws him at 0.8 of his master
## (vigilance_director.gd); his drawings fall on his master's beats
## (piper_meshes.gd).

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const TRIM := Knife.TRIM
const RIM := 0.10
## Notes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"play1": true, "play2": true, "play3": true}
const SHOWN := ["walk0", "play0", "play3", "walk2", "fall3", "toot", "bow1", "mock0"]

## bend and sway: loin, waist, chest, neck. rf, lf: his feet. pipe: where the
## whistle runs from his mouth; carry: he holds it in his right hand instead. fly:
## how far his cloak is thrown out behind him. thrown: the whistle is gone from him.
## Where your rats hang on him in the shrug: [along him, round him, size].
const RATS := [[2.2, 0.7, 0.46], [3.4, -1.3, 0.40], [4.0, 2.5, 0.48], [1.4, -2.3, 0.42]]
const POSES := {
	"walk0": {"hip": Vector3(0.08, 1.45, 0), "bend": [-10, -6, 18, 36], "sway": [-10, 8, 12, 4], "rf": Vector3(-0.42, 0.75, 0.70), "lf": Vector3(0.10, 0.06, -0.08), "pipe": Vector3(-0.85, -0.35, 0.42), "fly": 0.1},
	"walk1": {"hip": Vector3(0.0, 1.58, 0.08), "bend": [-14, -12, 8, 28], "sway": [5, -5, -6, 0], "rf": Vector3(-0.24, 0.24, 0.55), "lf": Vector3(0.20, 0.05, -0.50), "pipe": Vector3(-0.75, -0.40, 0.52), "fly": 0.6},
	"walk2": {"hip": Vector3(-0.08, 1.45, 0), "bend": [-10, -6, 18, 36], "sway": [10, -8, -12, -4], "rf": Vector3(-0.10, 0.06, -0.08), "lf": Vector3(0.42, 0.75, 0.70), "pipe": Vector3(0.85, -0.35, 0.42), "fly": 0.1},
	"walk3": {"hip": Vector3(0.0, 1.58, 0.08), "bend": [-14, -12, 8, 28], "sway": [-5, 5, 6, 0], "rf": Vector3(-0.20, 0.05, -0.50), "lf": Vector3(0.24, 0.24, 0.55), "pipe": Vector3(0.75, -0.40, 0.52), "fly": 0.6},
	# Back over, the whistle to the sky, where his master bows over backwards.
	"toot": {"hip": Vector3(0.0, 1.50, 0.35), "bend": [-24, -40, -44, -30], "sway": [0, 3, 6, 0], "rf": Vector3(-0.32, 0.06, -0.20), "lf": Vector3(0.34, 0.06, 0.42), "pipe": Vector3(0.15, 0.95, -0.25), "fly": 0.9},
	"skip0": {"hip": Vector3(0.04, 1.60, 0), "bend": [-4, -8, 4, 12], "sway": [10, -6, -14, -8], "twist": -50, "rf": Vector3(-0.04, 0.05, 0.0), "lf": Vector3(0.72, 0.95, -0.20), "pipe": Vector3(0.60, 0.20, 0.75), "fly": 1.0},
	"skip1": {"hip": Vector3(-0.04, 1.60, 0), "bend": [-4, -8, 4, 12], "sway": [-10, 6, 14, 8], "twist": 50, "rf": Vector3(-0.72, 0.95, -0.20), "lf": Vector3(0.04, 0.05, 0.0), "pipe": Vector3(-0.60, 0.20, 0.75), "fly": 1.0},
	# The warning: a breath that lifts him, the whistle up.
	"play0": {"hip": Vector3(0.10, 1.40, -0.20), "bend": [-24, -32, -20, 4], "sway": [-8, -10, -8, 0], "twist": -16, "rf": Vector3(-0.50, 0.06, 0.28), "lf": Vector3(0.42, 0.55, 0.58), "pipe": Vector3(-0.55, 0.75, 0.30), "fly": 0.7},
	# And the note, all of him bent down the whistle at it.
	"play1": {"hip": Vector3(-0.08, 1.25, 0.12), "bend": [10, 24, 42, 56], "sway": [12, 8, 3, 0], "twist": -34, "rf": Vector3(-0.56, 0.06, 0.50), "lf": Vector3(0.30, 0.06, -0.50), "pipe": Vector3(-0.75, -0.40, 0.55), "fly": 0.4},
	"play2": {"hip": Vector3(0.0, 1.22, 0.15), "bend": [14, 28, 46, 58], "sway": [0, 0, 0, 0], "rf": Vector3(-0.45, 0.06, 0.52), "lf": Vector3(0.38, 0.06, -0.45), "pipe": Vector3(-0.28, -0.50, 0.82), "fly": 0.5},
	"play3": {"hip": Vector3(0.08, 1.25, 0.12), "bend": [10, 24, 42, 56], "sway": [-12, -8, -3, 0], "twist": 34, "rf": Vector3(-0.34, 0.06, 0.60), "lf": Vector3(0.50, 0.06, -0.34), "pipe": Vector3(0.75, -0.40, 0.55), "fly": 0.6},
	# His bow, his cloak held out, which is where he can be had.
	"bow0": {"hip": Vector3(0.0, 1.18, -0.08), "bend": [18, 28, 38, 50], "sway": [0, 3, 3, 0], "rf": Vector3(-0.26, 0.06, 0.42), "lf": Vector3(0.22, 0.08, -0.72), "pipe": Vector3(-0.6, -0.1, -0.4), "carry": "right", "right": Vector3(-1.30, 1.60, -0.15), "left": Vector3(1.20, 1.50, -0.30), "fly": 0.4},
	"bow1": {"hip": Vector3(0.0, 0.88, -0.20), "bend": [40, 60, 78, 96], "sway": [0, 3, 5, 0], "rf": Vector3(-0.30, 0.06, 0.72), "lf": Vector3(0.30, 0.08, -0.84), "pipe": Vector3(-0.6, 0.3, -0.45), "carry": "right", "right": Vector3(-1.40, 1.45, -0.45), "left": Vector3(1.35, 1.45, -0.50), "fly": 0.5},
	"bow2": {"hip": Vector3(0.0, 0.82, -0.20), "bend": [46, 68, 86, 104], "sway": [0, 3, 5, 0], "rf": Vector3(-0.30, 0.06, 0.72), "lf": Vector3(0.30, 0.08, -0.84), "pipe": Vector3(-0.6, 0.2, -0.45), "carry": "right", "right": Vector3(-1.40, 1.30, -0.45), "left": Vector3(1.35, 1.30, -0.50), "fly": 0.3},
	# A thumb to his nose, the whistle waved.
	"mock0": {"hip": Vector3(0.0, 1.38, 0.0), "bend": [8, 18, 32, 50], "sway": [14, 18, 20, 26], "rf": Vector3(-0.42, 0.06, 0.24), "lf": Vector3(0.45, 0.42, 0.50), "pipe": Vector3(-0.3, 0.92, 0.1), "carry": "right", "right": Vector3(-1.30, 2.10, 0.30), "nose": true, "fly": 0.3},
	"mock1": {"hip": Vector3(0.0, 1.42, 0.0), "bend": [6, 14, 28, 44], "sway": [-14, -18, -20, -24], "rf": Vector3(-0.45, 0.42, 0.50), "lf": Vector3(0.42, 0.06, 0.24), "pipe": Vector3(-0.6, 0.75, 0.1), "carry": "right", "right": Vector3(-1.40, 2.30, 0.20), "nose": true, "fly": 0.6},
	# The shrug: sat in the road, his arms over his head against your rats, and up
	# on one foot, the whistle snatched up and the cloak flung, the rats thrown off.
	"shrug0": {"hip": Vector3(0.0, 0.42, -0.30), "bend": [26, 46, 70, 88], "sway": [0, -4, -8, -6], "rf": Vector3(-0.85, 0.12, 0.90), "lf": Vector3(0.75, 0.12, 1.05), "right": Vector3(-0.55, 1.55, 0.55), "left": Vector3(0.60, 1.60, 0.45), "thrown": 1.0, "fly": -0.4, "hem": Vector3(0, -0.28, 0.30), "gnawers": 0.12},
	"shrug1": {"hip": Vector3(0.0, 1.64, 0.0), "bend": [-10, -14, 0, 14], "sway": [10, -6, -12, -6], "twist": -30, "rf": Vector3(-0.05, 0.05, 0.0), "lf": Vector3(0.72, 0.92, -0.25), "pipe": Vector3(-0.6, 0.6, 0.3), "carry": "right", "right": Vector3(-1.40, 2.55, 0.20), "left": Vector3(1.45, 2.40, 0.10), "fly": 1.2, "gnawers": 1.0},
	"flinch": {"hip": Vector3(0.0, 1.48, 0.24), "bend": [-20, -36, -40, -24], "sway": [8, 12, 16, 16], "twist": 16, "rf": Vector3(-0.56, 0.62, 0.42), "lf": Vector3(0.22, 0.06, -0.12), "pipe": Vector3(-0.8, 0.5, 0.1), "carry": "right", "right": Vector3(-1.15, 2.40, 0.30), "left": Vector3(1.20, 2.50, 0.15), "fly": 1.1},
	# Beaten: the whistle out of his hands, down on his seat, and over on his face.
	"fall0": {"hip": Vector3(0.04, 1.66, 0.08), "bend": [-18, -34, -40, -30], "sway": [-10, -12, -10, 0], "twist": -40, "rf": Vector3(0.0, 0.06, 0.0), "lf": Vector3(0.75, 1.00, 0.30), "right": Vector3(-1.30, 3.00, 0.0), "left": Vector3(1.35, 2.70, 0.25), "thrown": 0.5, "fly": 1.2},
	"fall1": {"hip": Vector3(0.0, 0.40, -0.30), "bend": [6, 24, 48, 70], "sway": [0, 6, 10, 8], "rf": Vector3(-0.80, 0.12, 0.95), "lf": Vector3(0.80, 0.12, 1.00), "right": Vector3(-0.95, 0.14, 0.05), "left": Vector3(0.95, 0.14, -0.05), "thrown": 1.0, "fly": -0.3, "hem": Vector3(0, -0.28, 0.30)},
	# Spent, as his master: sat in the road, his head going down and up.
	"spent": {"hip": Vector3(0.0, 0.40, -0.30), "bend": [10, 32, 60, 88], "sway": [0, -4, -8, -6], "rf": Vector3(-0.85, 0.12, 0.90), "lf": Vector3(0.75, 0.12, 1.05), "right": Vector3(-0.90, 0.14, 0.15), "left": Vector3(1.0, 0.14, 0.0), "thrown": 1.0, "fly": -0.4, "hem": Vector3(0, -0.28, 0.30)},
	"fall2": {"hip": Vector3(0.0, 0.55, -0.40), "bend": [50, 80, 100, 115], "sway": [10, -10, -14, 14], "rf": Vector3(-0.90, 0.10, 0.20), "lf": Vector3(0.85, 0.10, -0.20), "right": Vector3(-1.20, 0.15, 1.30), "left": Vector3(1.20, 0.30, 0.80), "thrown": 1.4, "fly": 0.5, "hem": Vector3(0, -0.32, -0.55)},
	"fall3": {"hip": Vector3(0.0, 0.32, -0.55), "bend": [82, 90, 94, 94], "sway": [8, -14, -18, 24], "rf": Vector3(-0.95, 0.10, -1.25), "lf": Vector3(0.90, 0.10, -0.85), "right": Vector3(-1.30, 0.12, 1.00), "left": Vector3(1.25, 0.12, 1.35), "thrown": 1.5, "fly": -0.2, "hem": Vector3(0, -0.06, -0.90)},
	# Half eaten on his feast (feast.gd): face down as he fell, his back opened.
	"half_eaten": {"remains": "fall3"},
}


## His master's beats (piper_meshes.gd), each to the drawing of his own that stands
## for it. He has no Ward, so never wards nor is spent; those are drawn anyway, for
## safety.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return ["walk%d" % (posmod(beat / 5, 2) * 2), 0.0, 1.0]
			var n := posmod(beat / 2, 4)
			return ["walk%d" % n, 0.28 if n % 2 else 0.0, 1.0]
		"entrance":
			if t < 0.14:
				return ["walk1", 0.24, 1.0]
			if t < 0.46:
				return ["toot", 0.0, 0.4]
			if t < 0.68:
				return ["skip%d" % posmod(beat / 2, 2), 0.16, 0.4]
			return ["bow0" if t < 0.76 else "bow1", 0.0, 0.4]
		"note", "chord":
			# The loudest drawing on the dancers' capture (t 0.60), not after it.
			if t < 0.34:
				return ["play0", 0.0, 1.0]
			return ["play1" if t < 0.58 else "play2" if t < 0.80 else "play3", 0.0, 1.0, 0.0, 0.0, Vector3(0.96, 1.05, 0.96) if t >= 0.58 and t < 0.66 else Vector3.ONE]
		"shrug":
			return ["shrug0" if t < 0.45 else "shrug1" if t < 0.8 else "walk1", 0.0, 0.35]
		"curtsy", "chord_rest":
			return ["bow0" if t < 0.10 or t > 0.93 else "bow1" if beat % 8 < 4 else "bow2", 0.0, 0.8]
		"taunt":
			return ["mock%d" % posmod(beat / 3, 2), 0.0, 0.5]
		"rage":
			return ["toot" if t < 0.4 else "skip%d" % posmod(beat / 2, 2), 0.0, 0.5]
		"ward":
			return ["skip%d" % posmod(beat / 2, 2), 0.12 if beat % 4 < 2 else 0.0, 0.4]
		"exhausted":
			return ["fall1" if posmod(beat / 5, 2) == 0 else "spent", 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.28 else "fall1" if t < 0.46 else "fall2" if t < 0.66 else "fall3", 0.0, 0.5]
		"half_eaten":
			return ["half_eaten", 0.0, 0.5]
	return ["walk%d" % (posmod(beat / 5, 2) * 2), 0.0, 1.0]


## Where the Colony bit him, on the hide of his back as he lies: [u, a, half along,
## half round, depth] (knife.gd gnaw). The first opens the small of his back.
const BITES := [[1.0, PI, 0.6, 0.9, 0.42], [0.6, PI * 0.5 + 0.5, 0.35, 0.45, 0.5], [1.4, -PI * 0.5 - 0.5, 0.35, 0.45, 0.5]]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	if quarter == 2:
		# Up the page he blows over his own head, as his master does.
		p = p.merged({"bend": [-6, -8, 4, 16], "pipe": (p.pipe as Vector3) * Vector3(1, 0, 1) + Vector3.UP * 0.34}, true)
	var k := Knife.new()
	var hip: Vector3 = p.hip
	var fly: float = p.get("fly", 0.3)
	var lift := clampf(fly, 0.0, 1.2)
	var pts: Array = Knife.spine(hip, [0.40, 0.44, 0.40, 0.24], p.bend, p.sway)
	# The cloak: from his shoulders to his knees, thrown out behind when he skips.
	var hem: Vector3 = hip + (p.get("hem", Vector3(0, -clampf(hip.y - 0.35, 0.1, 0.72) * (1.0 - 0.2 * lift), -0.10 - 0.30 * lift)) as Vector3)
	var flare := 1.0 + 0.22 * lift
	var h := Knife.Hide.new([hem] + pts, [Vector2(0.80, 0.70) * flare, Vector2(0.50, 0.44), Vector2(0.40, 0.34), Vector2(0.50, 0.40), Vector2(0.52, 0.40), Vector2(0.18, 0.17)],
		deg_to_rad(float(p.get("twist", 0.0))), 3, func(u: float, a: float) -> float:
			var low := clampf(1.2 - u, 0.0, 1.0)
			return 1.0 + low * (0.10 * cos(a * 5.0 + 1.1) + 0.06 * cos(a * 3.0 + 0.4)))
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 16 if not gnawed else 20, INK)
	k.rags(k.dark, h, 0.0, [[0.2, 0.20, 0.30], [1.0, 0.18, 0.18], [1.8, 0.22, 0.36], [2.7, 0.20, 0.22], [3.5, 0.22, 0.40], [4.3, 0.18, 0.20], [5.2, 0.22, 0.32]], INK, 0.2 + 0.2 * lift)
	_patches(k, h, gnawed)
	if gnawed:
		k.wounds(h, BITES, 3, 0.045)
	_legs(k, h, p)
	var face: Array = _head(k, h, pts, p)
	_arms(k, h, p, face[0], face[1])
	_rat(k, h, p)
	if p.has("gnawers"):
		_gnawers(k, h, float(p.gnawers))
	return k


## His master's colours, sewn on where it tore: bone, and once the enemy's ink.
static func _patches(k: Knife, h: Knife.Hide, gnawed := false) -> void:
	for c: Array in [[1.35, -0.55, 0.45, 0.40], [0.45, 0.75, 0.26, 0.26], [2.4, 0.85, 0.24, 0.24], [0.85, -2.30, 0.34, 0.30], [2.2, 2.50, 0.30, 0.28]]:
		var u: float = c[0]
		var a: float = c[1]
		var du: float = c[2]
		var da: float = c[3]
		if gnawed and not Knife.clear_of(BITES, [u, a, u, a]):
			continue
		var q := [h.at(u - du * 0.8, a + 0.03, 0.04), h.at(u + 0.04, a + da, 0.04), h.at(u + du, a - 0.02, 0.04), h.at(u - 0.03, a - da * 0.85, 0.04)]
		k.marks.quad(q[0], q[1], q[2], q[3], TRIM if u == 2.4 else BONE, h.middle(u))
	# The knife's light down his front.
	for c: Array in [[3.7, 0.55, 1.7, 0.95, 0.055], [2.9, -0.35, 1.3, -0.20, 0.045]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.04)


static func _legs(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(1.0)
	for s: float in [-1.0, 1.0]:
		var to: Vector3 = p.rf if s < 0.0 else p.lf
		var top: Vector3 = h.middle(1.0) + f.x * s * 0.20 - f.y * 0.05
		var ankle := to + Vector3(0, 0.16, 0)
		var knee := Knife.joint(top, ankle, 0.72, 0.74, Vector3(s * 0.55, 0.15, 1.0))
		# His master's pale hose on the left leg, gartered in the enemy's ink.
		var pale := s > 0.0
		var b = k.pale if pale else k.dark
		var path := [top, top.lerp(knee, 0.4), knee, knee.lerp(ankle, 0.35), ankle]
		b.tube(path, [0.24, 0.21, 0.15, 0.17, 0.10], Knife.LINEN_FAR if pale else INK, 8)
		if pale:
			var along := (knee - top).normalized()
			var ring := top.lerp(knee, 0.78)
			k.pale.tube([ring - along * 0.08, ring + along * 0.08], [0.20, 0.18], TRIM, 8)
		else:
			k.sliver(knee.lerp(ankle, 0.12) + Vector3(0.02, 0.03, 0.15), knee.lerp(ankle, 0.72) + Vector3(0.02, 0, 0.11), 0.05, (Vector3.BACK + Vector3.UP * 0.3).normalized())
		# A plain pointed shoe: his toes do not curl yet.
		var ahead := Vector3(knee.x - top.x, 0, 1.0 if knee.z - top.z > -0.2 else 0.5).normalized()
		var point := ahead if to.y < 0.3 else (ahead * 0.7 + Vector3.DOWN * 0.7).normalized()
		k.dark.tube([ankle - point * 0.10, ankle + point * 0.10 + Vector3.DOWN * 0.06, ankle + point * 0.34 + Vector3.DOWN * 0.08, ankle + point * 0.46 + Vector3.DOWN * 0.04], [0.09, 0.12, 0.08, 0.02], INK, 7)


## A small head in the dark, a short bone nose, and a soft cap fallen over with a
## quill stub in it. Returns his mouth and the tip of his nose.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> Array:
	var f := h.turn(4.6)
	var neck: Vector3 = pts[-1]
	var face := (f.z * 0.9 + f.y * 0.35 + Vector3.UP * 0.25).normalized()
	if f.y.y < 0.35 and f.y.z > 0.0:
		face = (f.y * 0.6 + Vector3.BACK * 0.6 - Vector3.UP * 0.1).normalized()
	var up := (f.y + Vector3.UP * 0.25)
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + up * 0.20
	k.dark.tube([neck - up * 0.08, mid - up * 0.12, mid + up * 0.06, mid + up * 0.26], [0.13, 0.23, 0.26, 0.17], INK, 9)
	var nose := mid + up * 0.0 + face * 0.44
	k.pale.tube([mid + up * 0.06 + face * 0.19, mid + up * 0.01 + face * 0.34, nose], [0.08, 0.05, 0.01], BONE, 6)
	k.slits(mid + up * 0.10 + face * 0.25, face, left, 0.06, 0.13, BONE, 0.5)
	# The cap, its point fallen over to one side.
	var b := Basis(left, up, face) * Basis(Vector3.RIGHT, -0.40) * Basis(Vector3.BACK, 0.30)
	var at := mid + up * 0.20 - face * 0.06
	k.dark.tube([at - b.y * 0.04, at + b * Vector3(0, 0.18, 0.02), at + b * Vector3(0.10, 0.34, -0.12), at + b * Vector3(0.30, 0.32, -0.34), at + b * Vector3(0.42, 0.10, -0.42)], [0.30, 0.28, 0.20, 0.10, 0.02], INK, 8)
	# The quill stub, a hand long where his master's feather is longer than he is.
	var root := at + b * Vector3(-0.22, 0.14, 0.0)
	var back := (left * 0.35 + up * 0.85 - face * 0.40).normalized()
	var fly: float = clampf(float(p.get("fly", 0.3)), -0.3, 1.2)
	var quill := [root, root + back * 0.32, root + back * 0.66 - face * (0.04 + 0.06 * fly), root + back * 0.92 - face * (0.12 + 0.10 * fly)]
	var plane := face
	k.strap(k.pale, quill, [0.03, 0.08, 0.09, 0.01], 0.05, plane, BONE)
	k.sliver(quill[1] + plane * 0.05, quill[2] + plane * 0.05, 0.025, plane, INK)
	return [mid - up * 0.10 + face * 0.30, nose]


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, mouth: Vector3, nose: Vector3) -> void:
	var pipe: Vector3 = (p.get("pipe", Vector3.BACK) as Vector3).normalized()
	var carry: String = p.get("carry", "")
	var thrown := p.has("thrown")
	var from_mouth := carry == "" and not thrown
	var right: Vector3
	var left: Vector3
	if from_mouth:
		left = mouth + pipe * 0.42
		right = mouth + pipe * 0.82
		_whistle(k, mouth - pipe * 0.04, pipe)
	else:
		right = p.right
		left = p.get("left", Vector3.ZERO)
		if p.get("nose", false):
			# Thumb to the nose, fingers spread.
			left = nose + Vector3(0.06, -0.02, 0.10)
		if carry == "right":
			_whistle(k, right - pipe * 0.30, pipe)
	if thrown:
		var out: float = p.thrown
		var at := Vector3(1.0 * out, maxf(0.10, 2.6 * (1.5 - out)), 0.7 * out)
		var way := Vector3(0.4, 0.0, 1.0).normalized() if out >= 1.0 else Vector3(0.5, 0.7, 0.3).normalized()
		_whistle(k, at, way)
	var f := h.turn(3.8)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from := h.at(3.95, side * PI * 0.5, -0.12)
		var bend := (f.x * side * 1.2 + Vector3.DOWN * 0.5 - f.z * 0.2).normalized()
		if from_mouth or (s == 1 and p.get("nose", false)):
			bend = (f.x * side * 1.2 + Vector3.UP * 0.5).normalized()
		if s == 1 and p.get("gnawed", false) and not from_mouth:
			# His left arm, flung out, picked to the bone.
			k.picked(from, Knife.joint(from, to, 0.72, 0.72, bend), to, 0.2, 0.055, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, Vector2(0.72, 0.72), bend, [0.24, 0.19, 0.15, 0.17, 0.10], INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.15) + Vector3.UP * 0.18, elbow + Vector3.UP * 0.12, 0.05, Vector3.UP)
		# His cloak's sleeve, too long, in two rags at the wrist.
		var cuff := elbow.lerp(to, 0.72)
		for i in 2:
			var o: Vector3 = (Vector3.DOWN + f.x * side * [0.3, -0.4][i] - f.z * 0.3).normalized()
			var q := way * 0.12
			k.dark.tri(cuff - q, cuff + q, cuff + o * [0.34, 0.24][i], INK, cuff + Vector3.UP * 0.2)
			k.dark.tri(cuff - q + up * 0.05, cuff + q + up * 0.05, cuff + o * [0.34, 0.24][i], INK, cuff - Vector3.UP * 0.2 - o)
		var holds := from_mouth or (s == 0 and carry == "right")
		if holds:
			var over := pipe.cross(way)
			over = over.normalized() if over.length_squared() > 0.05 else Vector3.RIGHT
			k.hand(k.pale, to - over * 0.07, over, way, 0.44, 0.75, LINEN, 0.3, side)
		else:
			k.hand(k.pale, to, way, up, 0.50, 0.1 if s == 1 and p.get("nose", false) else 0.15, LINEN, 0.8 if p.get("nose", false) else 0.6, side)


## A tin whistle, an arm long: bone, three holes, and the enemy's ink round its end.
static func _whistle(k: Knife, at: Vector3, way: Vector3) -> void:
	var long := 1.2
	k.pale.tube([at, at + way * 0.08, at + way * long * 0.85, at + way * long], [0.06, 0.09, 0.095, 0.11], BONE, 8)
	var up := Vector3.UP - way * way.y
	up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
	for i in 3:
		k.marks.gem(at + way * long * (0.42 + 0.13 * i) + up * 0.09, up, 0.05, INK)
	var end := at + way * long
	k.pale.tube([end - way * 0.14, end + way * 0.02], [0.135, 0.15], TRIM, 9)


## The one that liked the tune: on his hem while he goes, by his hand when he is down.
static func _rat(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	if p.has("thrown"):
		var at := Vector3(1.05, 0.14, 0.75) if float(p.thrown) >= 1.0 else Vector3(0.9, 0.14, 0.4)
		k.rat(k.dark, at, Vector3(-0.5, 0.3, 0.8).normalized(), 0.24)
		k.tail(k.pale, at + Vector3(0.1, 0, -0.18), Vector3(0.4, 0.0, -0.9).normalized(), 0.55, 0.4, LINEN, 0.04, 0.3)
		return
	var hang := h.at(0.25, 2.05, 0.10)
	var climb := (h.out(0.25, 2.05) * 0.4 + Vector3.UP).normalized()
	k.rat(k.dark, hang + climb * 0.10, climb, 0.24)
	k.tail(k.pale, hang - climb * 0.16, (-climb + h.out(0.25, 2.05) * 0.4).normalized(), 0.5, 0.35, LINEN, 0.04, 0.3)

## Your rats on him while he is down, and flung off as he rises (`gnawers`: 0
## hanging on, 1 flung clear). Cut larger than his master's: he is drawn at 0.8.
static func _gnawers(k: Knife, h: Knife.Hide, far: float) -> void:
	var i := 0
	for c: Array in RATS:
		var out := h.out(c[0], c[1])
		var at := h.at(c[0], c[1], 0.12) + out * far * (1.2 + 0.45 * (i % 3)) + Vector3.UP * far * (0.6 + 0.4 * (i % 2))
		var head := (out * (0.3 + far) + Vector3.UP * (0.9 - far * 0.6)).normalized()
		k.rat(k.dark, at, head, float(c[2]))
		k.tail(k.pale, at - head * float(c[2]) * 0.8, -head, 0.75, 0.5 if i % 2 == 1 else -0.4, LINEN, 0.05, 0.3)
		i += 1
