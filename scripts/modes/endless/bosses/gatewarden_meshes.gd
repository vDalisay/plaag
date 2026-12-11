extends RefCounted
## The Gatewarden: the Town's man at its gate on the First Night. A long wet
## watch-cloak to his boots, a kettle hat with its brim pulled down over his face
## and two slots cut in it to see by, the gate's keys at his hip and a lantern in
## his other hand; the halberd taller than he is. The lantern lights him from
## below on his left, so the light is cut up his folds from the hem.
## Right is -X. Vectors are metres from his feet, +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const FUR := Knife.FUR
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.135
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"lift": false, "hold": false, "chop": true, "gather": false, "swept": true, "draw": false, "lunge": true, "smash": true,
	"smite": true, "tug": true, "sweeping": true, "lunge2": true, "plunged": true}
const SHOWN := ["walk0", "cock", "smite", "chop", "spent2", "crouch", "drop", "plunged"]
## How far up the haft from his right hand the halberd's head sits.
const HEAD := 2.35
## His drop: how high he is first seen, and from how far through it.
const DROP_HIGH := 10.0
const DROP_SEEN := 0.68

## bend: loin, chest, shoulders, neck, in degrees ahead. grip: his right hand on
## the haft; axis: up the haft; edge: where the blade looks; off: how far up the
## haft the left hand holds (none: `left` is where that hand is). lamp: "hand"
## (the left hand carries it) or "belt".
const POSES := {
	"walk0": {"bend": [12, 22, 34, 52], "twist": -8, "step": 0.55, "grip": Vector3(-1.55, 2.35, 0.55), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.1, "lamp": "hand", "left": Vector3(1.55, 1.30, 0.95), "open": 0.1},
	"walk1": {"bend": [10, 20, 32, 50], "twist": -3, "step": 0.1, "bob": 0.14, "grip": Vector3(-1.55, 2.5, 0.5), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.25, "lamp": "hand", "left": Vector3(1.60, 1.40, 0.45), "open": 0.1},
	"walk2": {"bend": [13, 23, 36, 54], "twist": 8, "step": -0.55, "grip": Vector3(-1.55, 2.35, 0.40), "axis": Vector3(-0.06, 1, 0.12), "edge": Vector3(-1, 0, 0), "butt": 2.1, "lamp": "hand", "left": Vector3(1.55, 1.32, -0.10), "open": 0.1},
	"walk3": {"bend": [10, 20, 32, 50], "twist": 3, "step": -0.1, "bob": 0.14, "grip": Vector3(-1.55, 2.5, 0.45), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.25, "lamp": "hand", "left": Vector3(1.60, 1.40, 0.30), "open": 0.1},
	# Between blows: the point of it on you, the lantern at his belt.
	"guard": {"bend": [8, 18, 30, 50], "twist": -22, "step": 0.5, "wide": 0.25, "sink": 0.12, "grip": Vector3(-1.30, 1.95, 0.0), "axis": Vector3(0.22, 0.40, 0.89), "edge": Vector3(0, 1, 0), "off": 0.95, "butt": 0.9},
	# He breathes in his guard: the shoulders up, the point dips and comes back.
	"guard2": {"bend": [10, 21, 34, 54], "twist": -20, "step": 0.5, "wide": 0.25, "sink": 0.19, "grip": Vector3(-1.30, 1.86, 0.05), "axis": Vector3(0.22, 0.30, 0.93), "edge": Vector3(0, 1, 0), "off": 0.95, "butt": 0.9},
	# The chop: up over his back, then down through whatever is under the mark.
	# He dips before he lifts: the knees go and the haft comes back over his shoulder.
	"cock": {"bend": [4, 12, 26, 48], "twist": -18, "step": -0.15, "wide": 0.28, "sink": 0.34, "grip": Vector3(-1.05, 2.75, -0.10), "axis": Vector3(0.16, 0.72, -0.68), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7},
	"lift": {"bend": [-10, -4, 10, 34], "twist": -14, "step": -0.45, "wide": 0.2, "grip": Vector3(-0.80, 4.05, -0.45), "axis": Vector3(0.12, 0.42, -0.90), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7},
	"hold": {"bend": [-18, -12, 4, 26], "twist": -20, "step": -0.6, "wide": 0.2, "grip": Vector3(-0.70, 4.35, -0.65), "axis": Vector3(0.10, 0.62, -0.78), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7},
	# The blow, on one drawing: the haft level ahead of him and still coming.
	"smite": {"bend": [16, 30, 46, 64], "twist": 4, "step": 0.75, "sink": 0.36, "fore": 0.05, "wide": 0.5, "grip": Vector3(-0.62, 2.30, 1.35), "axis": Vector3(0.04, 0.10, 1.0), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8},
	"chop": {"bend": [22, 38, 54, 72], "twist": 8, "step": 0.85, "sink": 0.5, "fore": 0.1, "wide": 0.6, "grip": Vector3(-0.55, 1.55, 1.55), "axis": Vector3(0.04, -0.36, 0.93), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true},
	# He pulls it out of the ground, leaning back on it, and comes up into his guard.
	"tug": {"bend": [6, 16, 32, 56], "twist": 2, "step": 0.7, "sink": 0.32, "wide": 0.5, "grip": Vector3(-0.72, 1.90, 1.05), "axis": Vector3(0.04, -0.22, 0.97), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true},
	"free": {"bend": [8, 18, 30, 50], "twist": -12, "step": 0.5, "sink": 0.18, "wide": 0.3, "grip": Vector3(-1.15, 2.15, 0.45), "axis": Vector3(0.16, 0.45, 0.88), "edge": Vector3(0, 1, 0), "off": 0.95, "butt": 0.9},
	# The sweep: round to his right, low, then through to his left.
	"wind": {"bend": [8, 20, 32, 50], "twist": -34, "step": -0.15, "sink": 0.2, "wide": 0.3, "grip": Vector3(-1.70, 2.05, -0.15), "axis": Vector3(-0.80, 0.42, 0.42), "edge": Vector3(-0.6, 0, 0.8), "off": -0.8, "butt": 0.8},
	"gather": {"bend": [10, 22, 34, 50], "twist": -50, "step": -0.5, "sink": 0.25, "wide": 0.35, "grip": Vector3(-1.90, 1.90, -0.50), "axis": Vector3(-0.62, 0.10, -0.78), "edge": Vector3(-0.6, 0, 0.8), "off": -0.8, "butt": 0.8},
	"sweeping": {"bend": [14, 26, 38, 52], "twist": 10, "step": 0.7, "sink": 0.38, "wide": 0.45, "grip": Vector3(-0.30, 1.65, 1.30), "axis": Vector3(0.10, -0.06, 1.0), "edge": Vector3(0.9, 0, 0.1), "off": -0.8, "butt": 0.8},
	"swept": {"bend": [14, 26, 38, 52], "twist": 55, "step": 0.8, "sink": 0.35, "wide": 0.45, "grip": Vector3(1.25, 1.75, 1.35), "axis": Vector3(0.88, -0.12, 0.45), "edge": Vector3(0.4, 0, -0.9), "off": -0.8, "butt": 0.8},
	"unwind": {"bend": [10, 20, 32, 50], "twist": 26, "step": 0.55, "sink": 0.22, "wide": 0.35, "grip": Vector3(0.35, 2.00, 0.90), "axis": Vector3(0.62, 0.30, 0.72), "edge": Vector3(0.4, 0, -0.9), "off": -0.8, "butt": 0.8},
	# Spent: he leans on it, both hands up the haft and his hat over them.
	"spent0": {"bend": [18, 34, 52, 88], "twist": -6, "step": 0.35, "sink": 0.2, "wide": 0.3, "grip": Vector3(-0.35, 2.75, 1.45), "axis": Vector3(0.03, 1, 0.04), "edge": Vector3(-1, 0, 0), "off": 0.32, "butt": 2.75},
	"spent1": {"bend": [22, 40, 58, 98], "twist": -8, "step": 0.35, "sink": 0.27, "wide": 0.3, "grip": Vector3(-0.35, 2.60, 1.45), "axis": Vector3(0.03, 1, 0.04), "edge": Vector3(-1, 0, 0), "off": 0.32, "butt": 2.6},
	# The breath in: shoulders and hat heave up off his hands.
	"spent2": {"bend": [14, 28, 44, 76], "twist": -4, "step": 0.35, "sink": 0.12, "wide": 0.3, "grip": Vector3(-0.35, 2.85, 1.40), "axis": Vector3(0.03, 1, 0.04), "edge": Vector3(-1, 0, 0), "off": 0.34, "butt": 2.85},
	# The thrust: drawn back level at the hip, then the spike as far as he can lean.
	"draw": {"bend": [6, 14, 26, 44], "twist": -36, "step": -0.55, "sink": 0.3, "wide": 0.4, "grip": Vector3(-1.20, 2.0, -1.20), "axis": Vector3(0.08, 0.04, 1), "edge": Vector3(0, 1, 0), "off": 1.2, "butt": 0.8},
	"coil": {"bend": [4, 12, 24, 42], "twist": -44, "step": -0.7, "sink": 0.38, "wide": 0.42, "grip": Vector3(-1.25, 1.95, -1.55), "axis": Vector3(0.08, 0.04, 1), "edge": Vector3(0, 1, 0), "off": 1.2, "butt": 0.8},
	"lunge": {"bend": [18, 30, 40, 54], "twist": 12, "step": 1.15, "sink": 0.55, "fore": 0.4, "wide": 0.5, "grip": Vector3(-0.55, 1.95, 1.6), "axis": Vector3(0.04, -0.04, 1), "edge": Vector3(0, 1, 0), "off": 1.1, "butt": 0.8},
	# Past where it struck, all his weight on his front foot; then he draws it back.
	"lunge2": {"bend": [24, 36, 46, 58], "twist": 16, "step": 1.25, "sink": 0.66, "fore": 0.55, "wide": 0.55, "grip": Vector3(-0.50, 1.85, 1.90), "axis": Vector3(0.04, -0.06, 1), "edge": Vector3(0, 1, 0), "off": 1.1, "butt": 0.8},
	"recoil": {"bend": [10, 20, 30, 48], "twist": -12, "step": 0.6, "sink": 0.3, "wide": 0.4, "grip": Vector3(-0.95, 2.0, 0.45), "axis": Vector3(0.10, 0.12, 1), "edge": Vector3(0, 1, 0), "off": 1.0, "butt": 0.8},
	# The lantern: held up to look, run with, broken on the ground.
	"hoist": {"bend": [-6, 0, 12, 30], "twist": 10, "step": 0.2, "grip": Vector3(-1.55, 2.5, 0.45), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.25, "lamp": "hand", "left": Vector3(1.35, 4.45, 1.0), "open": 0.1},
	# He draws it back to run: the lantern swung behind him.
	"hoist2": {"bend": [4, 10, 20, 40], "twist": -16, "step": -0.4, "sink": 0.25, "grip": Vector3(-1.55, 2.4, 0.45), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.15, "lamp": "hand", "left": Vector3(1.75, 3.55, -0.95), "open": 0.1},
	"dash": {"bend": [22, 34, 44, 58], "twist": 24, "step": 1.0, "sink": 0.25, "fore": 0.3, "grip": Vector3(-1.60, 2.05, -0.30), "axis": Vector3(-0.15, 0.35, -0.92), "edge": Vector3(0, 1, 0), "butt": 0.7, "lamp": "hand", "left": Vector3(1.60, 2.95, -1.15), "open": 0.1},
	"smash": {"bend": [30, 48, 62, 84], "twist": -10, "step": 0.9, "sink": 0.7, "wide": 0.6, "grip": Vector3(-1.70, 2.05, 0.20), "axis": Vector3(-0.10, 1, 0.12), "edge": Vector3(-1, 0, 0), "butt": 1.95, "lamp": "hand", "left": Vector3(0.70, 0.95, 2.40), "open": 0.1},
	"rise1": {"bend": [16, 30, 44, 64], "twist": -6, "step": 0.6, "sink": 0.38, "wide": 0.45, "grip": Vector3(-1.65, 2.15, 0.25), "axis": Vector3(-0.10, 1, 0.12), "edge": Vector3(-1, 0, 0), "butt": 2.0, "lamp": "hand", "left": Vector3(1.25, 1.55, 1.30), "open": 0.1},
	"roar": {"bend": [-16, -12, 0, 24], "twist": -6, "step": 0.35, "wide": 0.35, "grip": Vector3(-1.60, 3.6, 0.1), "axis": Vector3(-0.2, 0.96, 0.1), "edge": Vector3(-1, 0, 0), "butt": 1.6, "lamp": "hand", "left": Vector3(1.50, 4.30, 0.70), "open": 0.1},
	"roar2": {"bend": [-20, -15, -2, 20], "twist": -2, "step": 0.35, "wide": 0.4, "grip": Vector3(-1.65, 3.85, 0.0), "axis": Vector3(-0.24, 0.95, 0.05), "edge": Vector3(-1, 0, 0), "butt": 1.5, "lamp": "hand", "left": Vector3(1.55, 4.55, 0.55), "open": 0.1},
	"flinch": {"bend": [-14, -18, -6, 16], "twist": 22, "step": -0.55, "fore": -0.2, "grip": Vector3(-1.70, 2.2, 0.3), "axis": Vector3(-0.4, 0.6, -0.7), "edge": Vector3(0, 1, 0), "butt": 0.8, "left": Vector3(1.90, 2.8, -0.2), "open": 0.3},
	# He goes up off the yard and over the wall: down on his heels, then gone.
	"crouch": {"bend": [22, 38, 54, 72], "twist": -10, "step": 0.25, "sink": 0.74, "wide": 0.62, "grip": Vector3(-1.65, 1.55, 0.35), "axis": Vector3(-0.12, 1, 0.2), "edge": Vector3(-1, 0, 0), "butt": 1.25, "lamp": "hand", "left": Vector3(1.65, 0.95, -0.65), "open": 0.1},
	"leap": {"bend": [-14, -10, 2, 28], "twist": -6, "step": 0.6, "air": 1.0, "wide": 0.4, "grip": Vector3(-1.55, 3.05, 0.2), "axis": Vector3(-0.10, 1, 0.1), "edge": Vector3(-1, 0, 0), "butt": 2.0, "lamp": "hand", "left": Vector3(1.55, 1.75, -0.45), "open": 0.1},
	# And comes down on you out of the dark, the spike first.
	"drop": {"bend": [12, 24, 40, 66], "twist": 0, "step": 0.3, "air": 1.0, "wide": 0.3, "grip": Vector3(-0.50, 2.55, 0.75), "axis": Vector3(0.02, -1, 0.18), "edge": Vector3(0, 0, 1), "off": -0.9, "butt": 0.7},
	"plunged": {"kneel": true, "bend": [26, 42, 58, 80], "twist": 6, "step": 0.4, "wide": 0.4, "grip": Vector3(-0.55, 1.45, 1.25), "axis": Vector3(0.03, -0.55, 0.84), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true},
	"rise0": {"bend": [20, 34, 48, 66], "twist": -8, "step": 0.45, "sink": 0.55, "wide": 0.55, "grip": Vector3(-1.25, 1.75, 0.6), "axis": Vector3(-0.05, 1, 0.25), "edge": Vector3(-1, 0, 0), "butt": 1.4},
	# He goes down; the halberd stands a moment longer.
	"fall0": {"bend": [-24, -28, -14, 6], "twist": 16, "step": -0.4, "fore": -0.2, "right": Vector3(-2.0, 3.3, -0.4), "left": Vector3(2.0, 3.4, -0.3), "open": 0.2, "stood": true},
	"fall1": {"blind": true, "bend": [-6, -8, 22, 60], "kneel": true, "twist": 8, "right": Vector3(-1.9, 1.3, 0.2), "left": Vector3(1.9, 1.1, 0.3), "open": 0.3, "stood": true},
	"fall2": {"blind": true, "bend": [60, 80, 88, 96], "kneel": true, "twist": -8, "sink": 0.3, "right": Vector3(-1.9, 0.35, 2.3), "left": Vector3(1.6, 0.35, 2.5), "open": 0.1, "stood": true, "tip": 0.32},
	"fall3": {"blind": true, "bend": [80, 90, 94, 96], "kneel": true, "twist": -12, "sink": 0.55, "right": Vector3(-1.9, 0.22, 2.6), "left": Vector3(1.6, 0.22, 2.7), "open": 0.0, "stood": true, "tip": 1.46},
}


## Which drawing, how far off the ground, how much of his heading he keeps.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			if stride > 0.12:
				return ["walk%d" % posmod(beat / 3, 4), 0.0, 1.0]
			return ["guard2" if posmod(beat, 14) >= 9 else "guard", 0.0, 1.0]
		"entrance":
			return ["hoist" if t < 0.55 else "guard", 0.0, 0.6 if t < 0.55 else 1.0]
		"chop":
			# Gather, dip, up, and held at the top until it falls.
			return ["guard" if since < 0.09 else "cock" if since < 0.25 else "lift" if t < 0.62 else "hold", 0.0, 1.0]
		"delayed":
			# Held up there, shaking, longer than you can wait.
			if since < 0.25:
				return ["guard" if since < 0.09 else "cock", 0.0, 1.0]
			return ["lift" if t < 0.3 else ("hold" if beat % 3 else "lift"), 0.0, 1.0]
		"stuck":
			# The blow on one drawing, past it into the ground, then out again.
			return ["smite" if since < 0.09 else "chop" if t < 0.58 else "tug" if t < 0.8 else "free", 0.0, 1.0]
		"sweep":
			return ["guard" if since < 0.09 else "wind" if since < 0.26 else "gather", 0.0, 1.0]
		"swept":
			return ["sweeping" if since < 0.09 else "swept" if t < 0.62 else "unwind", 0.0, 1.0]
		"thrust":
			if since < 0.09:
				return ["guard", 0.0, 1.0]
			return ["draw" if t < 0.66 else ("coil" if beat % 3 else "draw"), 0.0, 1.0]
		"lunged":
			return ["lunge" if since < 0.09 else "lunge2" if since < 0.26 else "lunge" if t < 0.62 else "recoil", 0.0, 1.0]
		"lantern":
			return ["hoist" if t < 0.6 else "hoist2", 0.0, 0.8]
		"dash":
			return ["dash", 0.0, 1.0]
		"smashed":
			return ["smash" if t < 0.62 else "rise1", 0.0, 1.0]
		"roar":
			if since < 0.17:
				return ["crouch", 0.0, 0.7]
			return ["roar2" if beat % 4 < 2 else "roar", 0.0, 0.7]
		"spent":
			# Breathing: out on his hands, then the heave.
			return ["spent%d" % [1, 1, 0, 2, 2, 0][posmod(beat / 4, 6)], 0.0, 0.35]
		"crouch":
			return ["crouch" if since > 0.09 else "guard", 0.0, 1.0]
		"leap":
			# Up off the stones, faster as he goes, and out of the picture.
			return ["leap", 18.0 * t * t, 1.0]
		"drop":
			# Out of the dark onto his mark, the spike first.
			var u := clampf((t - DROP_SEEN) / (1.0 - DROP_SEEN), 0.0, 1.0)
			return ["drop", DROP_HIGH * (1.0 - u * u), 1.0]
		"landed":
			return ["plunged" if t < 0.72 else "rise0", 0.0, 1.0]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.44 else "fall2" if t < 0.74 else "fall3", 0.0, 0.45]
	return ["guard", 0.0, 1.0]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var eye := Vector3(0, 0.59, 0.81).rotated(Vector3.UP, -PI * 0.5 * quarter)
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var sink: float = p.get("sink", 0.0)
	var wide: float = p.get("wide", 0.0)
	var hip := Vector3(0, (0.95 if kneel else 1.78) - sink + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, [0.74, 0.80, 0.70, 0.46], p.bend)
	var twist := deg_to_rad(float(p.get("twist", 0.0)))
	# The watch-cloak, to his boots: deep folds low, and the short cape that
	# stands off his shoulders.
	var hem := hip + Vector3(0, -minf(1.42, hip.y - 0.30), -0.08 if not kneel else -0.30)
	var h := Knife.Hide.new([hem] + pts, [Vector2(1.30, 1.10) * (1.12 if kneel else 1.0), Vector2(0.88, 0.74), Vector2(0.84, 0.70), Vector2(1.06, 0.84), Vector2(1.34, 0.94), Vector2(0.46, 0.42)],
		twist, 3, func(u: float, a: float) -> float:
			var low := clampf(1.3 - u, 0.0, 1.0)
			var cape := smoothstep(3.35, 3.85, u) * (1.0 - smoothstep(4.25, 4.7, u))
			return 1.0 + low * (0.13 * cos(a * 9.0 + 0.4) + 0.05 * cos(a * 5.0 + 1.3)) + cape * (0.09 + 0.05 * cos(a * 6.0 + 2.2)))
	k.skin(k.dark, h, 22, INK)
	# The hem is wet and drags behind him, torn.
	var drag := Vector3(0, -1, -0.45).normalized()
	k.rags(k.dark, h, 0.0, [[0.15, 0.20, 0.22], [0.70, 0.22, 0.12], [1.25, 0.20, 0.30], [1.85, 0.24, 0.16], [2.45, 0.20, 0.34], [3.05, 0.24, 0.42], [3.65, 0.20, 0.26], [4.25, 0.22, 0.38], [4.90, 0.20, 0.18], [5.55, 0.22, 0.28]], INK, 0.12, drag)
	# The cape's edge, in tongues over his arms and down his back.
	k.rags(k.dark, h, 3.9, [[1.05, 0.20, 0.55], [1.55, 0.22, 0.72], [2.15, 0.20, 0.50], [2.75, 0.24, 0.88], [3.30, 0.22, 0.62], [3.85, 0.24, 0.80], [4.45, 0.20, 0.48], [5.05, 0.22, 0.66]], INK, 0.14)
	_legs(k, p, hip, kneel, wide)
	# His own lantern's light, cut up the folds of his left side from the hem,
	# longest where the cloak turns from it.
	for c: Array in [[0.10, 1.05, 1.60, 0.92, 0.10, 0.07], [0.12, 0.60, 1.12, 0.52, 0.075, -0.05], [0.16, 1.45, 1.28, 1.32, 0.065, 0.04], [0.22, 0.22, 0.74, 0.20, 0.05, 0.0], [0.42, 1.80, 1.02, 1.68, 0.05, 0.0], [1.30, 1.10, 2.05, 1.02, 0.045, 0.03], [0.30, 0.86, 0.80, 0.78, 0.04, 0.02], [0.18, 1.24, 0.62, 1.16, 0.035, 0.0], [0.55, 0.40, 1.40, 0.34, 0.05, -0.04], [0.26, 2.05, 0.66, 1.98, 0.04, 0.0], [1.55, 0.70, 2.30, 0.62, 0.05, 0.02], [2.10, 1.30, 2.75, 1.18, 0.06, 0.0]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5])
	# On the side away from it, a fold or two and no more.
	for c: Array in [[0.12, -0.85, 0.62, -0.80, 0.06], [0.16, -1.32, 0.44, -1.26, 0.045]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE)
	# The knife's light along the tops of the shoulders and the cape.
	for c: Array in [[3.55, 0.62, 4.28, 0.24, 0.085, 0.10], [3.72, -0.72, 4.30, -0.34, 0.075, -0.10], [3.30, 1.38, 3.96, 1.06, 0.06, 0.0], [3.05, -1.50, 3.62, -1.22, 0.05, 0.0]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5])
	# Down his back, the rain on the cape.
	for c: Array in [[4.15, 2.75, 3.20, 2.85, 0.07], [4.05, 3.55, 3.05, 3.40, 0.055], [4.20, 3.15, 3.55, 3.12, 0.045]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_keys(k, h, eye)
	_badge(k, h)
	_hat(k, h, pts, p, eye)
	_arms(k, h, p, eye)
	if p.get("lamp", "belt") == "belt" and not p.get("stood", false):
		lantern(k, h.at(1.30, 1.45, 0.10), eye)
	return k


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool, wide: float) -> void:
	var step: float = p.get("step", 0.15)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.42, -0.15, 0.0)
		if kneel:
			var knee := Vector3(s * 0.60, 0.34, hip.z + (0.75 if s > 0.0 else 0.55))
			k.dark.tube([top, top.lerp(knee, 0.5) + Vector3(s * 0.1, 0.1, 0), knee, knee + Vector3(0, -0.14, 0.05)], [0.44, 0.44, 0.34, 0.30], INK, 8)
			k.dark.tube([knee + Vector3(0, -0.06, -0.1), Vector3(s * 0.64, 0.22, hip.z - 0.75), Vector3(s * 0.68, 0.18, hip.z - 1.20)], [0.28, 0.24, 0.20], INK, 7)
			continue
		var foot := Vector3(s * (0.50 + wide), 0.16, hip.z * 0.5 + step * s * 0.95)
		if float(p.get("air", 0.0)) > 0.0:
			# Off the ground: the legs drawn up under the cloak, one before the other.
			foot = Vector3(s * (0.62 + wide), hip.y - 1.10 + (0.35 if s > 0.0 else 0.0), hip.z - 0.40 + 0.75 * s * step)
		var knee := Knife.joint(top, foot, 0.88, 0.88, Vector3(s * 0.2, 0, 1))
		k.dark.tube([top, top.lerp(knee, 0.5), knee, knee.lerp(foot, 0.4), foot], [0.44, 0.42, 0.32, 0.33, 0.24], INK, 8)
		# A boot with a turned-down top.
		k.dark.tube([foot + Vector3(0, 0.02, -0.28), foot + Vector3(0, 0.03, 0.02), foot + Vector3(s * 0.05, 0.0, 0.42), foot + Vector3(s * 0.08, -0.06, 0.70)], [0.21, 0.28, 0.24, 0.10], INK, 8)
		k.dark.tube([foot + Vector3(0, 0.52, -0.06), foot + Vector3(0, 0.66, 0.0)], [0.30, 0.27], FUR, 7)
		k.sliver(knee + Vector3(s * 0.12, 0.20, 0.32), knee + Vector3(s * 0.18, -0.50, 0.27), 0.055, Vector3(s * 0.5, 0.3, 0.8).normalized())


## The gate's keys on a ring at his right hip, old iron, longer than a hand.
static func _keys(k: Knife, h: Knife.Hide, eye: Vector3) -> void:
	var ring := h.at(1.38, -1.30, 0.10)
	var out := h.out(1.38, -1.30)
	k.dark.tube([ring + Vector3(0.10, 0.08, 0), ring + Vector3(-0.06, 0.14, 0.04), ring + Vector3(-0.16, 0.0, 0.06), ring + Vector3(-0.04, -0.12, 0.04), ring + Vector3(0.10, -0.02, 0)], [0.05, 0.05, 0.05, 0.05, 0.05], GREY, 5)
	var face := (eye + out).normalized()
	var side := face.cross(Vector3.UP).normalized()
	for i in 3:
		var hang: Vector3 = ring + side * float([-0.10, 0.04, 0.16][i]) + Vector3(0, -0.10, 0) + out * 0.05 * i
		var lean: Vector3 = (Vector3.DOWN + side * float([-0.22, 0.05, 0.30][i]) + out * 0.08).normalized()
		var long: float = [0.58, 0.70, 0.50][i]
		var end: Vector3 = hang + lean * long
		k.dark.gem(hang + lean * 0.06, face, 0.085, GREY)
		k.dark.tube([hang + lean * 0.12, end], [0.045, 0.04], GREY, 5)
		var bit := side * (0.12 if i % 2 else -0.12)
		k.dark.tri(end, end - lean * 0.16, end - lean * 0.08 + bit, GREY, end - face * 0.2)
		if i == 1:
			k.sliver(hang + lean * 0.16 + face * 0.04, end - lean * 0.06 + face * 0.04, 0.03, face)


## His office: the Town's key, once, in the enemy's ink on his breast.
static func _badge(k: Knife, h: Knife.Hide) -> void:
	var at := h.at(3.05, -0.42, 0.06)
	var out := h.out(3.05, -0.42)
	var down := (h.at(2.55, -0.38, 0.06) - at).normalized()
	var side := out.cross(down).normalized()
	k.marks.gem(at, out, 0.15, TRIM)
	k.marks.gem(at + out * 0.02, out, 0.06, INK)
	k.sliver(at + down * 0.12, at + down * 0.62, 0.05, out, TRIM)
	k.marks.tri(at + down * 0.50 + out * 0.03, at + down * 0.62 + out * 0.03, at + down * 0.56 + side * 0.16 + out * 0.03, TRIM, at - out)


## The kettle hat: an iron bowl with a brim as wide as his shoulders, pulled down
## over his face, two slots cut in the front of it. Under it, mail to his
## shoulders, and nothing else to see of him.
static func _hat(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary, eye: Vector3) -> void:
	var neck: Vector3 = pts[4]
	var f := h.turn(5.0)
	var along := f.y
	var look := Vector3(f.z.x, 0.0, f.z.z)
	look = (look.normalized() if look.length_squared() > 0.01 else Vector3.BACK)
	look = (look + Vector3.BACK * 0.6).normalized()
	var bow := clampf((float(p.bend[3]) - 30.0) / 60.0, -0.4, 1.2)
	var up := (Vector3.UP + look * (0.10 + 0.40 * bow)).normalized()
	var ahead := (look - up * look.dot(up)).normalized()
	var left := up.cross(ahead).normalized()
	var head := neck + along * 0.28 + Vector3.UP * 0.10
	# What there is of him: a dark head in a mail hood falling to the shoulders.
	var skull := Knife.Hide.new([head - up * 0.42, head - up * 0.12, head + up * 0.18, head + up * 0.30], [0.40, 0.46, 0.40, 0.20], 0.0, 2, Callable(), ahead)
	k.skin(k.dark, skull, 10, INK)
	k.rags(k.dark, skull, 0.0, [[1.25, 0.32, 0.50], [1.95, 0.30, 0.62], [2.70, 0.34, 0.70], [3.40, 0.30, 0.66], [4.15, 0.34, 0.58], [4.90, 0.30, 0.46]], FUR, 0.30)
	for c: Array in [[1.35, 0.32], [2.05, 0.44], [4.25, 0.38], [4.95, 0.26]]:
		var a: float = c[0]
		var o := (left * sin(a) + ahead * cos(a)).normalized()
		var from := head - up * 0.30 + o * 0.52
		k.sliver(from, from - up * float(c[1]) + o * 0.10, 0.045, (o + eye).normalized(), GREY)
	# The bowl, and its comb from back to front.
	var brim := head + up * 0.20
	var bowl := Knife.Hide.new([brim - up * 0.02, brim + up * 0.22, brim + up * 0.44, brim + up * 0.56], [0.52, 0.48, 0.36, 0.08], 0.0, 2, Callable(), ahead)
	k.skin(k.dark, bowl, 12, INK)
	k.dark.tube([brim + up * 0.36 - ahead * 0.46, brim + up * 0.58 - ahead * 0.10, brim + up * 0.60 + ahead * 0.08, brim + up * 0.40 + ahead * 0.44], [0.05, 0.08, 0.08, 0.04], INK, 5)
	var lit := (eye - up * eye.dot(up)).normalized()
	k.sliver(brim + up * 0.50 + lit * 0.10 - ahead * 0.30, brim + up * 0.20 + lit * 0.44 + ahead * 0.22, 0.075, (eye + up).normalized(), BONE, lit * 0.06)
	k.sliver(brim + up * 0.30 - lit * 0.30 - ahead * 0.34, brim + up * 0.12 - lit * 0.42 + ahead * 0.02, 0.045, (eye + up).normalized())
	# The brim: dented, wider ahead, the front of it pulled down over his eyes.
	var at := Knife.set_to(brim, ahead, left)
	var line: Array[Vector2] = []
	var reach := [0.80, 0.84, 0.78, 0.74, 0.76, 0.72, 0.82, 0.76, 0.84, 0.70, 0.80, 0.78, 0.86, 0.80, 0.88, 0.82]
	for i in reach.size():
		var a := TAU * i / reach.size()
		line.append(Vector2(cos(a), sin(a)) * float(reach[i]))
	var flat := Transform3D(at.basis.rotated(left, 0.06 + 0.08 * bow), at.origin)
	k.plate(k.dark, line, flat, 0.08, INK)
	# Its rim catches the light along the front, broken where it was struck.
	var top := flat.basis.z.normalized()
	if top.dot(eye) < 0.0:
		top = -top
	for run: Array in [[1, 3, 0.15], [4, 6, 0.12], [7, 8, 0.09]]:
		for i in range(run[0], run[1]):
			var a: Vector2 = line[i % line.size()]
			var b: Vector2 = line[(i + 1) % line.size()]
			var ina := a * (1.0 - float(run[2]) / float(reach[i % line.size()]) * (0.4 if i == run[0] else 1.0))
			var inb := b * (1.0 - float(run[2]) / float(reach[(i + 1) % line.size()]) * (0.4 if i + 1 == run[1] else 1.0))
			var z := top * 0.05
			k.marks.quad(flat * Vector3(a.x, a.y, 0) + z, flat * Vector3(b.x, b.y, 0) + z, flat * Vector3(inb.x, inb.y, 0) + z, flat * Vector3(ina.x, ina.y, 0) + z, BONE, flat.origin - top)
	if not p.get("blind", false):
		# Under the front of it, two cuts of eyes and no more of a face.
		var eyes := head + ahead * 0.52 - up * 0.10
		k.slits(eyes, (ahead + eye * 0.6).normalized(), left, 0.09, 0.24, BONE, 0.3)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, eye: Vector3) -> void:
	var frames := h.turn(3.0)
	var shoulders := [h.at(3.25, -PI * 0.5, -0.34), h.at(3.25, PI * 0.5, -0.34)]
	var lens := Vector2(1.38, 1.34)
	var widths := [0.56, 0.44, 0.34, 0.40, 0.26]
	var stood: bool = p.get("stood", false)
	var has_pole: bool = not stood and p.has("grip")
	var right: Vector3 = p.get("grip", p.get("right", Vector3.ZERO))
	var left: Vector3 = p.get("left", Vector3.ZERO)
	var axis: Vector3 = (p.get("axis", Vector3.UP) as Vector3).normalized()
	var edge: Vector3 = p.get("edge", Vector3.RIGHT)
	if absf(edge.y) < 0.85:
		# The flat of the blade is turned to the page.
		var flat := axis.cross(eye).normalized()
		edge = flat * (1.0 if flat.dot(edge) >= 0.0 else -1.0)
	var both := p.has("off")
	if both:
		left = right + axis * float(p.off)
	var lamp: bool = p.get("lamp", "belt") == "hand"
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from: Vector3 = shoulders[s]
		var bend := (frames.x * side * 1.0 + Vector3.DOWN * 0.35 - frames.z * 0.5).normalized()
		if float(p.get("air", 0.0)) > 0.0 or to.y > from.y + 0.4:
			bend = (frames.x * side * 1.2 + frames.z * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, lens, bend, widths, INK, 9)
		var up := (Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y).normalized()
		k.sliver(from.lerp(elbow, 0.14) + up * 0.52, from.lerp(elbow, 0.96) + up * 0.38, 0.085, up, BONE, (elbow - to).normalized() * 0.05)
		var low := (Vector3.UP - (to - elbow).normalized() * (to - elbow).normalized().y).normalized()
		k.sliver(elbow.lerp(to, 0.20) + low * 0.40, elbow.lerp(to, 0.78) + low * 0.28, 0.06, low)
		# A leather cuff, darker than the sleeve.
		k.dark.tube([elbow.lerp(to, 0.70), elbow.lerp(to, 0.90)], [0.36, 0.33], FUR, 9)
		var way := (to - elbow).normalized()
		if has_pole and (s == 0 or both):
			var fingers := axis.cross(way).normalized()
			k.hand(k.dark, to - fingers * 0.16 + way * 0.10, fingers if fingers.length_squared() > 0.1 else Vector3.RIGHT, way, 0.90, 1.0, INK, 0.05, side)
		else:
			k.hand(k.dark, to, way, up, 0.98, float(p.get("open", 0.75)), INK, 0.55, side)
			if s == 1 and lamp:
				lantern(k, to + Vector3.DOWN * 0.14, eye)
	if has_pole:
		halberd(k, right, axis, edge, float(p.get("butt", 0.9)), p.get("lodged", false))
	elif stood:
		# Where he let go of it: on its butt in the mud, until it too goes over.
		var tip: float = p.get("tip", 0.0)
		halberd(k, Vector3(-2.2 - 1.1 * sin(tip), 1.8 * cos(tip) + 0.25, 0.9), Vector3(sin(tip) * 1.0, -cos(tip), 0.15) * -1.0, Vector3(-1, 0, 0.2), 1.9, false)


## The halberd: an ash haft longer than he is tall, an axe on one side of its
## head and a hook on the other and a spike on its end. Its edge is the enemy's.
static func halberd(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3, butt: float, lodged: bool) -> void:
	axis = axis.normalized()
	var head := grip + axis * HEAD
	var at := Knife.set_to(head, axis, edge)
	k.dark.tube([grip - axis * butt, grip - axis * (butt - 0.10), grip, grip + axis * 1.3, head + axis * 0.55], [0.13, 0.10, 0.10, 0.10, 0.11], INK, 7)
	# The iron straps down the haft from the head.
	k.dark.tube([head - axis * 0.80, head - axis * 0.10, head + axis * 0.10], [0.12, 0.13, 0.15], INK, 6)
	k.dark.tube([head + axis * 0.50, head + axis * 0.95, head + axis * 1.45], [0.13, 0.08, 0.0], INK, 6)
	# A rag tied under the head, as a watchman ties one.
	k.dark.tube([head - axis * 0.62, head - axis * 0.48], [0.17, 0.17], FUR, 6)
	k.dark.tri(head - axis * 0.55, head - axis * 0.52 + at.basis.x * -0.10, head - axis * 1.15 + at.basis.x * -0.30, FUR, head + at.basis.z)
	var line: Array[Vector2] = [Vector2(0.06, 0.46), Vector2(0.40, 0.56), Vector2(0.78, 0.76), Vector2(0.98, 0.62), Vector2(1.04, 0.22), Vector2(1.02, -0.22),
		Vector2(0.96, -0.62), Vector2(0.80, -1.00), Vector2(0.66, -0.74), Vector2(0.44, -0.38), Vector2(0.20, -0.24), Vector2(0.06, -0.18)]
	k.plate(k.dark, line, at, 0.12, INK)
	k.plate(k.dark, [Vector2(-0.06, 0.26), Vector2(-0.34, 0.30), Vector2(-0.70, 0.46), Vector2(-0.94, 0.66), Vector2(-0.72, 0.22), Vector2(-0.40, 0.02), Vector2(-0.06, -0.06)], at, 0.11, INK)
	# From far off the whole face of the blade is the enemy's.
	k.plate(k.marks, [Vector2(0.18, 0.42), Vector2(0.44, 0.52), Vector2(0.76, 0.68), Vector2(0.92, 0.56), Vector2(0.96, 0.20), Vector2(0.94, -0.22), Vector2(0.88, -0.58), Vector2(0.76, -0.86), Vector2(0.62, -0.66), Vector2(0.42, -0.34), Vector2(0.18, -0.20)], at, 0.20, INK_FAR, INK_FAR)
	for side: float in [1.0, -1.0]:
		var z := 0.125 * side
		var face := at.basis.z.normalized() * side
		for run: Array in [[2, 4, 0.18], [5, 7, 0.20]]:
			for i in range(run[0], run[1]):
				var a: Vector2 = line[i]
				var b: Vector2 = line[i + 1]
				var ina := a - Vector2(1.0, a.y * 0.10).normalized() * (0.05 if i == run[0] else float(run[2]))
				var inb := b - Vector2(1.0, b.y * 0.10).normalized() * (0.05 if i + 1 == run[1] else float(run[2]))
				k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(inb.x, inb.y, z), at * Vector3(ina.x, ina.y, z), TRIM, at.origin - face * 9.0)
		for c: Array in [[0.24, 0.30, 0.78, 0.58, 0.07], [0.20, 0.02, 0.86, 0.06, 0.05], [0.26, -0.20, 0.70, -0.70, 0.075], [-0.16, 0.14, -0.62, 0.40, 0.05]]:
			k.sliver(at * Vector3(c[0], c[1], z), at * Vector3(c[2], c[3], z), c[4], face)
	if lodged:
		var foot := at * Vector3(0.9, 0.0, 0.0)
		foot.y = 0.0
		for c: Array in [[0.4, 0.95, 0.15], [1.7, 0.60, 0.12], [2.9, 1.15, 0.17], [4.1, 0.55, 0.11], [5.3, 0.85, 0.14]]:
			var dir := Vector3(cos(c[0]), 0, sin(c[0]))
			var across := Vector3(-dir.z, 0, dir.x) * float(c[2])
			k.marks.tri(foot + dir * 0.25 - across + Vector3.UP * 0.05, foot + dir * 0.25 + across + Vector3.UP * 0.05, foot + dir * (0.5 + float(c[1])) + Vector3.UP * 0.05, INK, foot + Vector3.DOWN)


## A watchman's lantern hung from `hang`: an iron cage, a roof, and a flame in
## it that is red with a heart of bone.
static func lantern(k: Knife, hang: Vector3, eye: Vector3) -> void:
	var c := hang + Vector3.DOWN * 0.80
	var side := eye.cross(Vector3.UP).normalized()
	var out := Vector3(eye.x, 0.0, eye.z).normalized()
	k.dark.tube([hang + side * 0.12, hang + Vector3.UP * 0.08, hang - side * 0.12, c + Vector3.UP * 0.62], [0.045, 0.045, 0.045, 0.05], INK, 4)
	k.dark.tube([c + Vector3.UP * 0.64, c + Vector3.UP * 0.46, c + Vector3.UP * 0.32], [0.06, 0.34, 0.44], INK, 6)
	k.dark.tube([c + Vector3.DOWN * 0.34, c + Vector3.DOWN * 0.46], [0.42, 0.32], INK, 6)
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var o := Vector3(cos(a), 0.0, sin(a)) * 0.36
		k.dark.tube([c + o + Vector3.DOWN * 0.34, c + o * 0.92 + Vector3.UP * 0.32], [0.06, 0.05], INK, 4)
	# Through the bars toward the page, so it is never shut in its own cage.
	var heart := c + out * 0.38
	k.marks.tri(heart + side * 0.24 + Vector3.DOWN * 0.30, heart - side * 0.22 + Vector3.DOWN * 0.30, heart + Vector3.UP * 0.34 + side * 0.04, RED, heart - out)
	k.marks.tri(heart + side * 0.14 + Vector3.DOWN * 0.14, heart - side * 0.03 + Vector3.DOWN * 0.24, heart + Vector3.UP * 0.18 - side * 0.17, RED, heart - out)
	k.marks.tri(heart + out * 0.02 + side * 0.09 + Vector3.DOWN * 0.22, heart + out * 0.02 - side * 0.10 + Vector3.DOWN * 0.22, heart + out * 0.02 + Vector3.UP * 0.06 + side * 0.01, BONE, heart - out)
	# The bars before it, black over the flame.
	for x: float in [-0.13, 0.11]:
		k.marks.quad(heart + out * 0.03 + side * x + Vector3.DOWN * 0.34, heart + out * 0.03 + side * (x + 0.05) + Vector3.DOWN * 0.34, heart + out * 0.03 + side * (x + 0.05) + Vector3.UP * 0.32, heart + out * 0.03 + side * x + Vector3.UP * 0.32, INK, heart - out)
