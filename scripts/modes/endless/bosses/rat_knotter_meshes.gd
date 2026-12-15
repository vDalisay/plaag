extends RefCounted
## The Rat-Knotter, cut as his intro page's portrait: a long, stooped rat-catcher in a flat cap
## with a sharp face under it, his catch hung from his belt by their tails. The cord of his
## living knot is wound round his left forearm to the fist; his right hand is a great grab of
## long fingers. He snatches flat out along the ground, and swings the knot from over his left
## shoulder across to his right. Right is -X. Vectors are metres from his feet, +Z ahead.
## The cord from the fist and the knot of rats are drawn by rat_knotter.gd from `knot_hand`.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const TRIM := Knife.TRIM
const RIM := 0.10
## Strokes that go where their mark is; none is cut again for a quarter.
const AIMED := {"crouch": false, "reach0": false, "reach1": false, "grab": false, "pull": false, "brace": false, "wind0": false, "wind1": false, "sweep": false, "drag": false, "whirl0": false, "whirl1": false, "flail_hit": false, "flail_past": false, "spin0": false, "spin1": false, "spin2": false, "spin3": false, "spin_hit0": false, "spin_hit1": false}
const SHOWN := ["walk0", "wind1", "sweep", "walk2", "spent0", "whirl1", "grab", "tie0"]
## Timed from their own start (figure.gd), so each blow lands on its drawing; the Ward's swings
## (rat_knotter.gd pose_action), his Barrage (barrage.gd TURNS) and the new moves too.
const BLOWS := ["mark_snatch", "tie", "miss", "mark_swing", "recover", "ward_swing", "ward_swung", "great_swing", "great_rest", "flail", "flail_rest", "whirl", "whirl_rest"]
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIT := Vector3(1.08, 0.9, 1.08)
const HIP := 1.90
## The Barrage's first swing lands this far in; the second as it ends (barrage.gd).
const SWING_LANDS := 1.35

## bend: loin, chest, shoulders, neck, degrees forward; twist: shoulders turned to his left;
## sink: hips dropped; rf, lf: ankles; right: the grabbing hand, open so much (`open`); left:
## the knot fist; chin: face lifted; look: turned to his left; rat: a dead rat held up by its
## tail in the right hand; lie: lying.
const POSES := {
	# A long lope, stooped, the knot fist at his chest, the grab hanging and twitching.
	"walk0": {"bend": [20, 26, 30, 14], "twist": -8, "rf": Vector3(-0.30, 0.20, 0.70), "lf": Vector3(0.30, 0.36, -0.60), "right": Vector3(-1.00, 1.55, 0.75), "open": 0.7, "left": Vector3(0.55, 2.85, 1.25), "chin": 12},
	"walk1": {"bend": [22, 28, 32, 16], "twist": -2, "bob": 0.09, "rf": Vector3(-0.30, 0.20, 0.12), "lf": Vector3(0.30, 0.56, 0.05), "right": Vector3(-1.00, 1.70, 0.50), "open": 0.5, "left": Vector3(0.55, 2.95, 1.15), "chin": 14},
	"walk2": {"bend": [20, 26, 30, 14], "twist": 8, "rf": Vector3(-0.30, 0.36, -0.60), "lf": Vector3(0.30, 0.20, 0.70), "right": Vector3(-1.05, 1.55, 0.20), "open": 0.7, "left": Vector3(0.60, 2.80, 1.30), "chin": 12},
	"walk3": {"bend": [22, 28, 32, 16], "twist": 2, "bob": 0.09, "rf": Vector3(-0.30, 0.56, 0.05), "lf": Vector3(0.30, 0.20, 0.12), "right": Vector3(-1.00, 1.70, 0.45), "open": 0.5, "left": Vector3(0.55, 2.95, 1.15), "chin": 14},
	"stand": {"bend": [16, 22, 26, 12], "rf": Vector3(-0.38, 0.20, 0.20), "lf": Vector3(0.38, 0.20, -0.10), "right": Vector3(-1.05, 1.60, 0.60), "open": 0.6, "left": Vector3(0.55, 2.85, 1.20), "chin": 12},
	# Coming in, and his taunt: a dead rat held up by its tail, shaken at the Lead Rat.
	"show0": {"bend": [6, 8, 10, 4], "twist": -14, "rf": Vector3(-0.40, 0.20, 0.30), "lf": Vector3(0.40, 0.20, -0.15), "right": Vector3(-1.10, 4.55, 1.10), "open": 0.0, "left": Vector3(0.70, 2.55, 0.95), "chin": 20, "look": -6, "rat": 1.0},
	"show1": {"bend": [4, 6, 8, 2], "twist": -18, "bob": 0.05, "rf": Vector3(-0.40, 0.20, 0.30), "lf": Vector3(0.40, 0.20, -0.15), "right": Vector3(-1.25, 4.70, 1.00), "open": 0.0, "left": Vector3(0.70, 2.60, 0.95), "chin": 24, "look": -10, "rat": -1.0},
	# The snatch: crouched to spring, the grab drawn back low...
	"crouch": {"bend": [34, 40, 42, 20], "twist": 22, "sink": 0.50, "rf": Vector3(-0.48, 0.20, -0.35), "lf": Vector3(0.44, 0.20, 0.55), "right": Vector3(-1.45, 1.25, -0.90), "open": 0.4, "left": Vector3(0.80, 1.90, 0.80), "chin": 22},
	# ...reaching for the spot, the fingers spreading; then further, on his toes, held shaking.
	"reach0": {"bend": [40, 48, 46, 22], "twist": -10, "sink": 0.35, "rf": Vector3(-0.48, 0.20, -0.40), "lf": Vector3(0.44, 0.24, 0.75), "right": Vector3(-0.85, 2.35, 2.55), "open": 0.8, "left": Vector3(0.95, 2.20, 0.30), "chin": 26},
	"reach1": {"bend": [48, 56, 52, 24], "twist": -18, "sink": 0.30, "bob": 0.08, "rf": Vector3(-0.48, 0.40, -0.55), "lf": Vector3(0.44, 0.24, 0.85), "right": Vector3(-0.60, 2.15, 3.25), "open": 1.0, "left": Vector3(1.10, 2.35, -0.05), "chin": 30},
	# Struck: thrown flat out along the ground, the hand slammed down on the spot.
	"grab": {"bend": [62, 72, 70, 36], "twist": -24, "sink": 0.70, "rf": Vector3(-0.48, 0.42, -0.95), "lf": Vector3(0.44, 0.20, 1.05), "right": Vector3(-0.35, 0.35, 4.10), "open": 0.15, "left": Vector3(1.30, 1.70, -0.40), "chin": 40},
	"pull": {"bend": [24, 30, 30, 14], "twist": 14, "sink": 0.30, "rf": Vector3(-0.48, 0.20, -0.30), "lf": Vector3(0.44, 0.20, 0.70), "right": Vector3(-0.70, 2.70, 1.10), "open": 0.0, "left": Vector3(0.90, 2.30, 0.95), "chin": 18},
	# Tying them in: hunched over the fist, both hands at the knot.
	"tie0": {"bend": [30, 40, 46, 30], "twist": 6, "sink": 0.20, "rf": Vector3(-0.42, 0.20, 0.20), "lf": Vector3(0.42, 0.20, -0.05), "right": Vector3(0.05, 2.05, 1.55), "open": 0.3, "left": Vector3(0.45, 2.15, 1.45), "chin": 4},
	"tie1": {"bend": [34, 44, 50, 34], "twist": -4, "sink": 0.24, "rf": Vector3(-0.42, 0.20, 0.20), "lf": Vector3(0.42, 0.20, -0.05), "right": Vector3(0.20, 1.90, 1.35), "open": 0.1, "left": Vector3(0.35, 2.05, 1.55), "chin": 0},
	# Missed: the grab held up empty, open, and him staring at it.
	"miss": {"bend": [18, 22, 26, 26], "twist": -6, "sink": 0.15, "rf": Vector3(-0.44, 0.20, 0.10), "lf": Vector3(0.44, 0.20, 0.30), "right": Vector3(-0.55, 2.95, 1.75), "open": 1.0, "left": Vector3(0.80, 2.05, 0.70), "chin": 0, "look": -8},
	# The swing: braced, the fist drawn back over his left shoulder; further, up on his toes,
	# the arm straight behind him, held shaking; then flung across him to his right.
	"brace": {"bend": [14, 18, 20, 10], "twist": 18, "sink": 0.30, "rf": Vector3(-0.50, 0.20, 0.55), "lf": Vector3(0.50, 0.20, -0.35), "right": Vector3(-1.20, 2.10, 0.90), "open": 0.6, "left": Vector3(1.35, 2.90, 0.10), "chin": 16},
	"wind0": {"bend": [4, 2, -2, 0], "twist": 44, "sink": 0.10, "rf": Vector3(-0.50, 0.20, 0.65), "lf": Vector3(0.50, 0.24, -0.45), "right": Vector3(-1.35, 2.85, 1.20), "open": 0.8, "left": Vector3(1.75, 4.20, -1.05), "chin": 20, "look": -24},
	"wind1": {"bend": [-4, -8, -10, -4], "twist": 60, "bob": 0.10, "rf": Vector3(-0.50, 0.36, 0.70), "lf": Vector3(0.50, 0.30, -0.55), "right": Vector3(-1.55, 3.20, 1.35), "open": 1.0, "left": Vector3(1.85, 4.55, -1.70), "chin": 24, "look": -34},
	"sweep": {"bend": [30, 40, 44, 22], "twist": -50, "sink": 0.40, "rf": Vector3(-0.55, 0.20, -0.30), "lf": Vector3(0.50, 0.20, 0.95), "right": Vector3(0.90, 2.10, -0.40), "open": 0.4, "left": Vector3(-2.45, 1.75, 2.10), "chin": 24, "look": 10},
	"drag": {"bend": [44, 54, 58, 30], "twist": -62, "sink": 0.48, "rf": Vector3(-0.55, 0.30, -0.35), "lf": Vector3(0.50, 0.20, 0.95), "right": Vector3(1.05, 1.60, -0.10), "open": 0.4, "left": Vector3(-2.40, 0.65, 1.40), "chin": 10, "look": 14},
	# The cost: hauling the knot back in, hand over hand, bent and blown.
	"haul0": {"bend": [32, 42, 46, 30], "twist": -16, "sink": 0.28, "rf": Vector3(-0.46, 0.20, 0.10), "lf": Vector3(0.46, 0.20, 0.35), "right": Vector3(-0.35, 1.30, 1.95), "open": 0.1, "left": Vector3(0.65, 2.00, 0.65), "chin": 2},
	"haul1": {"bend": [36, 46, 52, 34], "twist": -6, "sink": 0.32, "rf": Vector3(-0.46, 0.20, 0.10), "lf": Vector3(0.46, 0.20, 0.35), "right": Vector3(-0.85, 2.10, 0.70), "open": 0.1, "left": Vector3(0.25, 1.35, 1.90), "chin": -2},
	"back": {"bend": [20, 26, 30, 14], "twist": 0, "sink": 0.10, "rf": Vector3(-0.40, 0.20, 0.20), "lf": Vector3(0.40, 0.20, -0.05), "right": Vector3(-1.05, 1.80, 0.70), "open": 0.5, "left": Vector3(0.60, 2.70, 1.20), "chin": 10},
	# The Barrage and his Ward: the knot whirled round over his cap.
	"whirl0": {"bend": [0, -2, -4, 0], "twist": 20, "rf": Vector3(-0.48, 0.20, 0.35), "lf": Vector3(0.48, 0.20, -0.20), "right": Vector3(-1.40, 2.55, 0.95), "open": 0.9, "left": Vector3(0.95, 5.05, 0.40), "chin": 26, "look": -10},
	"whirl1": {"bend": [-4, -6, -8, -2], "twist": -10, "bob": 0.08, "rf": Vector3(-0.48, 0.26, 0.35), "lf": Vector3(0.48, 0.22, -0.20), "right": Vector3(-1.50, 2.75, 0.80), "open": 1.0, "left": Vector3(0.10, 5.25, -0.45), "chin": 30, "look": 6},
	# The Flail lands: brought down overhead before him on the drawing the circle bites, thrown
	# after it, the fist driven down the cord at the knot in the dirt, the grab on the cord
	# behind it; then leant back hauling it out of the dirt.
	"flail_hit": {"bend": [46, 56, 52, 26], "twist": -6, "sink": 0.60, "rf": Vector3(-0.48, 0.44, -0.90), "lf": Vector3(0.46, 0.20, 0.95), "right": Vector3(-0.35, 1.70, 2.20), "open": 0.1, "left": Vector3(0.30, 1.15, 3.05), "chin": 34},
	"flail_past": {"bend": [-8, -6, -2, 4], "twist": 22, "sink": 0.42, "rf": Vector3(-0.48, 0.20, 0.85), "lf": Vector3(0.46, 0.20, -0.40), "right": Vector3(-0.25, 2.05, 1.70), "open": 0.05, "left": Vector3(0.95, 1.85, -0.55), "chin": 8, "look": 6},
	# The Whirl: crouched low and turning, the knot swung round him at arm's length near the
	# ground, his fist after it; four drawings, one a quarter of the turn (the knot to his left,
	# ahead, to his right, behind; rat_knotter.gd turns it so), the grab flung out against it.
	"spin0": {"bend": [24, 30, 30, 14], "twist": 52, "sink": 0.48, "rf": Vector3(-0.55, 0.20, 0.45), "lf": Vector3(0.60, 0.20, -0.25), "right": Vector3(-1.65, 2.35, -0.45), "open": 1.0, "left": Vector3(2.45, 1.20, 0.35), "chin": 14, "look": 20},
	"spin1": {"bend": [32, 38, 36, 16], "twist": 4, "sink": 0.52, "rf": Vector3(-0.55, 0.20, -0.35), "lf": Vector3(0.55, 0.20, 0.55), "right": Vector3(-1.70, 2.45, -0.70), "open": 1.0, "left": Vector3(0.45, 1.15, 2.65), "chin": 18},
	"spin2": {"bend": [26, 32, 32, 16], "twist": -56, "sink": 0.48, "rf": Vector3(-0.60, 0.20, -0.25), "lf": Vector3(0.55, 0.20, 0.45), "right": Vector3(-1.10, 2.65, -1.40), "open": 1.0, "left": Vector3(-2.30, 1.20, 0.65), "chin": 14, "look": -20},
	"spin3": {"bend": [14, 20, 22, 10], "twist": 68, "sink": 0.42, "rf": Vector3(-0.55, 0.20, 0.55), "lf": Vector3(0.55, 0.20, -0.45), "right": Vector3(-1.75, 2.50, 0.65), "open": 1.0, "left": Vector3(1.35, 1.25, -2.10), "chin": 12, "look": 30},
	# The ring bites: flung out to his left at full stretch, leant out against the knot, the cap
	# knocked back; round behind him to his right; then dizzy, staggering, the fist trailing.
	"spin_hit0": {"bend": [16, 20, 22, 8], "twist": 40, "sink": 0.50, "bob": -0.04, "rf": Vector3(-0.62, 0.42, -0.30), "lf": Vector3(0.62, 0.20, 0.55), "right": Vector3(-2.05, 3.05, -1.05), "open": 1.0, "left": Vector3(2.55, 0.85, 1.60), "chin": 28, "look": 14},
	"spin_hit1": {"bend": [22, 28, 30, 16], "twist": -72, "sink": 0.42, "rf": Vector3(-0.60, 0.20, 0.45), "lf": Vector3(0.58, 0.44, -0.30), "right": Vector3(-0.55, 2.85, 1.85), "open": 1.0, "left": Vector3(-1.75, 1.05, -1.85), "chin": 16, "look": -24},
	"dizzy0": {"bend": [10, 4, -2, -10], "twist": 16, "sink": 0.22, "rf": Vector3(-0.20, 0.20, 0.40), "lf": Vector3(0.62, 0.42, -0.20), "right": Vector3(-1.95, 2.95, 0.25), "open": 1.0, "left": Vector3(0.95, 1.05, 0.65), "chin": -8, "look": 28},
	"dizzy1": {"bend": [14, 8, 4, -6], "twist": -14, "sink": 0.18, "bob": 0.04, "rf": Vector3(-0.62, 0.40, -0.15), "lf": Vector3(0.20, 0.20, 0.45), "right": Vector3(-0.85, 1.30, 0.75), "open": 0.6, "left": Vector3(2.00, 2.75, 0.20), "chin": -4, "look": -28},
	# Spent: down on his hunkers, the fist in the dirt.
	"spent0": {"kneel": true, "bend": [30, 42, 48, 36], "rf": Vector3(-0.38, 0.12, -0.85), "lf": Vector3(0.40, 0.55, 0.55), "right": Vector3(-0.90, 0.70, 1.20), "open": 0.6, "left": Vector3(0.75, 0.35, 1.30), "chin": 2},
	"spent1": {"kneel": true, "bend": [34, 46, 54, 42], "rf": Vector3(-0.38, 0.12, -0.85), "lf": Vector3(0.40, 0.55, 0.55), "right": Vector3(-0.92, 0.62, 1.22), "open": 0.4, "left": Vector3(0.75, 0.30, 1.32), "chin": -4},
	"flinch": {"bend": [-12, -8, -6, -10], "twist": 18, "rf": Vector3(-0.40, 0.20, 0.45), "lf": Vector3(0.40, 0.36, -0.30), "right": Vector3(-1.55, 3.20, 0.10), "open": 1.0, "left": Vector3(1.20, 3.00, 0.40), "chin": 26},
	"fall0": {"bend": [-18, -14, -10, -12], "twist": 16, "rf": Vector3(-0.40, 0.20, 0.55), "lf": Vector3(0.40, 0.42, 0.20), "right": Vector3(-1.75, 3.55, -0.20), "open": 1.0, "left": Vector3(1.55, 3.45, 0.00), "chin": 30},
	"kneel": {"kneel": true, "bend": [8, 18, 26, 20], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.05, 1.40, 0.60), "open": 0.6, "left": Vector3(1.00, 1.40, 0.55), "chin": 16},
	"collapse": {"kneel": true, "bend": [54, 66, 74, 70], "sink": 0.30, "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.10, 0.25, 1.85), "open": 0.5, "left": Vector3(1.05, 0.25, 1.95), "chin": 10},
	"fallen": {"kneel": true, "bend": [80, 88, 90, 88], "sink": 0.58, "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.40, 0.12, -0.85), "right": Vector3(-1.25, 0.20, 2.10), "open": 0.8, "left": Vector3(1.20, 0.20, 2.20), "chin": 0},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in":
			var i := posmod(beat / 3, 4) if stride > 0.12 else 1
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 and stride > 0.12 else Vector3.ONE]
		"entrance":
			if t < 0.14:
				return ["stand", 0.0, 0.6]
			if t < 0.86:
				return ["show%d" % posmod(beat / 3, 2), 0.0, 0.5, 0.0, 0.0, JOLT if t < 0.19 else Vector3.ONE]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["show%d" % posmod(beat / 2, 2), 0.0, 0.6, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
		"rage":
			return ["wind1", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"mark_snatch":
			return _reach(t, since)
		"tie":
			# Caught: struck flat on the landing, yanked up, then tying them in.
			if n < 2:
				return ["grab", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
			if n < 4:
				return ["pull", 0.0, 1.0]
			return ["tie%d" % posmod((n - 4) / 3, 2), 0.0, 0.6]
		"miss":
			# Missed: struck flat, up again, and the empty hand stared at.
			if n < 2:
				return ["grab", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
			if n < 4:
				return ["pull", 0.0, 1.0]
			if _left(t, since) < 0.17:
				return ["back", 0.0, 0.6]
			return ["miss", 0.0, 0.6, 0.0, 0.0, SHAKE if n % 4 == 0 else Vector3.ONE]
		"mark_swing", "ward_swing":
			# The swing's tell, and the Ward's.
			return _wind(t, since)
		"whirl":
			return _whirl(t, since)
		"whirl_rest":
			return _whirled(t, since)
		"flail":
			# Whirled over his cap, then wound, held shaking (the Barrage's), to its end.
			if n == 0:
				return ["brace", 0.0, 1.0, 0.0, 0.0, JOLT]
			if _left(t, since) > 0.42:
				return ["whirl%d" % posmod(beat / 2, 2), 0.0, 1.0, 0.0, 0.0, JOLT if n == 1 else Vector3.ONE]
			return ["wind1", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 2 == 0 else Vector3.ONE]
		"flail_rest":
			# Brought down before him on the drawing the circle bites, leant back hauling it
			# out of the dirt, and hauling the knot in.
			if n < 2:
				return ["flail_hit", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
			if n < 4:
				return ["flail_past", 0.0, 1.0, 0.0, 0.0, JOLT if n == 2 else Vector3.ONE]
			if _left(t, since) < 0.17:
				return ["back", 0.0, 0.6]
			return ["haul%d" % posmod((n - 4) / 3, 2), 0.0, 0.5]
		"recover", "great_rest":
			return _swung(t, since, true)
		"ward_swung":
			return _swung(t, since, false)
		"great_swing":
			return _great(t, since, beat)
		"ward":
			return ["whirl%d" % posmod(beat / 4, 2), 0.0, 0.5]
		"exhausted":
			if since < 1.0 / 12.0:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.07, 0.88, 1.07)]
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			if t < 0.2:
				return ["fall0", 0.0, 0.45]
			if t < 0.42:
				return ["kneel", 0.0, 0.45, 0.0, 0.0, Vector3(1.07, 0.86, 1.07) if t < 0.27 else Vector3.ONE]
			if t < 0.6:
				return ["collapse", 0.0, 0.45]
			return ["fallen", 0.0, 0.45, 0.0, 0.0, Vector3(1.08, 0.84, 1.08) if t < 0.66 else Vector3.ONE]
	return ["walk%d" % posmod(beat / 3, 4), 0.0, 1.0]


## What is left of a blow (BLOWS), read back from its exact phase and the drawing's middle.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The snatch's tell (0.95 s): crouched, then reaching for the spot, then further, fingers
## spread, held shaking until it lands (`tie` or `miss` strike). It opens on the crouch.
static func _reach(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["crouch", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.34:
		return ["reach1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.26 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if left < 0.6:
		return ["reach0", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.52 else Vector3.ONE]
	return ["crouch", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 3 == 0 else Vector3.ONE]


## The swing's tell (1.15 s and 0.02 s a rat; 1.30 s or 1.12 s in a Ward): braced, the fist
## back over his shoulder, then further, held shaking until the arc bites. Opens on the brace.
static func _wind(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["brace", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.42:
		return ["wind1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.34 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if left < 0.72:
		return ["wind0", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.64 else Vector3.ONE]
	return ["brace", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 3 == 0 else Vector3.ONE]


## The Whirl's tell (`whirl`, 1.5 s; the ring bites as it ends): crouched and turning, his
## fist after the knot as rat_knotter.gd swings it round him (from his left, 1.4 rad, back
## through ahead, two turns and gaining), so the drawing is the quarter the knot is in; held
## shaking the last 0.42 s. It opens on the knot out to his left, a crouch.
static func _whirl(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	var whole := since + (_left(t, since) if n > 0 else 1.5 - since)
	var at := since / maxf(whole, 0.001)
	var key := _spin(1.4 - TAU * (at + at * at))
	if n == 0:
		return [key, 0.0, 1.0, 0.0, 0.0, JOLT]
	return [key, 0.0, 1.0, 0.0, 0.0, SHAKE if whole - since < 0.42 and n % 2 == 0 else Vector3.ONE]


## Which of the four whirling drawings has the fist toward `turn` (rad about up, from ahead,
## to his left).
static func _spin(turn: float) -> String:
	var a := wrapf(turn, -PI, PI)
	if a > PI * 0.25 and a <= PI * 0.75:
		return "spin0"
	if absf(a) <= PI * 0.25:
		return "spin1"
	if a < -PI * 0.25 and a >= -PI * 0.75:
		return "spin2"
	return "spin3"


## Whirled (`whirl_rest`, 1.4 s; the ring has bitten as it begins, the knot runs on one more
## turn in 0.38 s): flung out at full stretch, round behind him, round again, then dizzy and
## staggering; up at the last.
static func _whirled(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["spin_hit0", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 4:
		return ["spin_hit1", 0.0, 1.0]
	if n < 5:
		return ["spin0", 0.0, 1.0]
	if _left(t, since) < 0.17:
		return ["back", 0.0, 0.6]
	var i := posmod((n - 5) / 3, 2)
	return ["dizzy%d" % i, 0.0, 0.5, 0.0, 0.22 if i == 0 else -0.22, Vector3(1.04, 0.94, 1.04) if (n - 5) % 3 == 0 else Vector3.ONE]


## Swung (`recover`, 1.45 s, open; and the Barrage's rest): flung across on the drawing the arc
## bites, dragged past, then hauling the knot back in, and up at the last.
static func _swung(t: float, since: float, rest: bool) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["sweep", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 4 or not rest:
		return ["drag", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.92, 1.05) if n == 2 else Vector3.ONE]
	if _left(t, since) < 0.17:
		return ["back", 0.0, 0.6]
	return ["haul%d" % posmod((n - 4) / 3, 2), 0.0, 0.5]


## His Barrage (`great_swing`, 2.55 s): the knot whirled over his cap, the first great swing on
## its landing (1.35 s), whirled again for the second as he turns (barrage.gd turns him at 1.2
## s), which lands as it ends (`great_rest` strikes).
static func _great(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["brace", 0.0, 1.0, 0.0, 0.0, JOLT]
	if since < SWING_LANDS - 0.4:
		return ["whirl%d" % posmod(beat / 2, 2), 0.0, 1.0, 0.0, 0.0, JOLT if n == 1 else Vector3.ONE]
	if since < SWING_LANDS:
		return ["wind1", 0.0, 1.0, 0.0, 0.0, JOLT if since < SWING_LANDS - 0.4 + 1.0 / 12.0 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if since < SWING_LANDS + 2.0 / 12.0:
		return ["sweep", 0.0, 1.0, 0.0, 0.0, HIT if since < SWING_LANDS + 1.0 / 12.0 else Vector3.ONE]
	var left := _left(t, since)
	if left > 0.4:
		return ["whirl%d" % posmod(beat / 2, 2), 0.0, 1.0]
	return ["wind1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.32 else (SHAKE if n % 2 == 0 else Vector3.ONE)]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (0.95 if kneel else HIP) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.52, 0.62, 0.48, 0.24], p.bend)
	_legs(k, p, hip, kneel)
	# A long coat, its skirts split behind, narrow at the waist.
	var hem := hip + Vector3(0, -1.05 if not kneel else -0.70, -0.10)
	var h := Knife.Hide.new([hem, hem.lerp(hip, 0.5)] + pts,
		[Vector2(0.84, 0.66), Vector2(0.66, 0.52), Vector2(0.56, 0.46), Vector2(0.54, 0.44), Vector2(0.70, 0.50), Vector2(0.80, 0.56), Vector2(0.34, 0.32)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float: return 1.0 + clampf(1.0 - u / 1.2, 0.0, 1.0) * (0.10 * cos(a * 4.0 + 0.4) + 0.06 * cos(a * 2.0 + 1.1)))
	k.skin(k.dark, h, 14, INK)
	k.rags(k.dark, h, 0.03, [[2.9, 0.34, 0.20], [3.4, 0.30, 0.34], [-2.8, 0.30, 0.26], [0.6, 0.22, 0.42], [-1.0, 0.24, 0.30], [1.9, 0.20, 0.50]], INK, 0.2)
	for c: Array in [[4.6, 1.0, 2.4, 0.75, 0.09], [5.3, 0.6, 4.3, 1.25, 0.065], [3.9, -1.10, 1.6, -0.85, 0.055], [1.4, 0.3, 0.2, 0.42, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_belt(k, h, p)
	_hank(k, h)
	_head(k, pts, p)
	_arms(k, h, p)
	return k


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = p.get("rf" if s == 0 else "lf", Vector3(side * 0.34, 0.2, 0.0))
		var hj := hip + Vector3(side * 0.22, -0.08, 0.0)
		var bend := Vector3(0, (0.6 if kneel else -0.12), 1.0)
		var knee := k.limb(k.dark, hj, ankle, Vector2(1.02, 0.98), bend, [0.22, 0.19, 0.16, 0.15, 0.14], INK, 6)
		var fwd := Vector3(side * 0.12, 0.0, 1.0).normalized()
		var toe: Vector3
		if kneel and ankle.z < 0.0:
			toe = ankle + Vector3(0, -0.06, -0.38)
		elif ankle.y > 0.28:
			toe = ankle + fwd * 0.38 + Vector3.DOWN * minf(0.24, ankle.y - 0.06)
		else:
			toe = Vector3(ankle.x, 0.08, ankle.z) + fwd * 0.56
		k.dark.tube([ankle - fwd * 0.14 + Vector3.DOWN * 0.08, ankle + fwd * 0.12, toe], [0.15, 0.17, 0.09], INK, 6)
		k.sliver(knee + fwd * 0.15, knee.lerp(ankle, 0.45) + fwd * 0.15, 0.045, fwd, BONE)


## A rope belt and his catch hung from it by their tails at his right hip.
static func _belt(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var rope := []
	for i in 13:
		rope.append(h.at(1.95 + 0.06 * sin(i * 1.3), TAU * i / 12.0, 0.04))
	k.pale.tube(rope, Knife.taper(0.055, 0.055, 13), LINEN, 5)
	var swing := float(p.get("bob", 0.0)) * 2.0 + deg_to_rad(float(p.get("twist", 0.0))) * 0.4
	for c: Array in [[-0.85, 0.50, 1.1], [-1.30, 0.78, 0.9], [-1.80, 0.42, 1.0]]:
		var at := h.at(1.95, float(c[0]), 0.06)
		var down := (Vector3.DOWN + Vector3(sin(swing + float(c[0])) * 0.25, 0, 0.15)).normalized()
		var nose := at + down * (float(c[1]) + 0.55 * float(c[2]))
		k.dark.tube([at, at + down * float(c[1])], [0.03, 0.035], INK, 4)
		_dead(k, at + down * float(c[1]), nose, 0.9 * float(c[2]))


## A dead rat hung head down: a black body, a lit back.
static func _dead(k: Knife, tail: Vector3, nose: Vector3, size: float) -> void:
	var way := (nose - tail).normalized()
	var mid := tail.lerp(nose, 0.45)
	k.dark.tube([tail, tail.lerp(nose, 0.2), mid, tail.lerp(nose, 0.82), nose], [0.05, 0.17 * size, 0.21 * size, 0.12 * size, 0.02], INK, 6)
	var side := way.cross(Vector3.BACK).normalized()
	k.sliver(tail.lerp(nose, 0.22) + Vector3.BACK * 0.14 * size, tail.lerp(nose, 0.7) + Vector3.BACK * 0.12 * size + side * 0.03, 0.05 * size, Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.dark.tube([tail.lerp(nose, 0.75) + side * s * 0.08, tail.lerp(nose, 0.66) + side * s * 0.2], [0.05 * size, 0.01], INK, 4)


## His sharp face out under the flat cap: a long nose lit along its ridge, two slits.
static func _head(k: Knife, pts: Array, p: Dictionary) -> void:
	var neck: Vector3 = pts[-1]
	var bend: Array = p.bend
	var b := Basis(Vector3.UP, deg_to_rad(float(p.get("twist", 0.0)) + float(p.get("look", 0.0)))) * Basis(Vector3.RIGHT, deg_to_rad(float(bend[3]) * 0.7 + float(bend[2]) * 0.3 - float(p.get("chin", 0.0))))
	var at := neck + b.y * 0.26 + b.z * 0.14
	k.dark.tube([at - b.y * 0.26, at + b.z * 0.06, at + b.y * 0.24], [0.26, 0.34, 0.28], INK, 10)
	# The long face pushed out from under the peak.
	var snout := at + b.z * 0.30 - b.y * 0.04
	k.dark.tube([snout - b.z * 0.1, snout + b.z * 0.25 - b.y * 0.06, snout + b.z * 0.50 - b.y * 0.12], [0.20, 0.12, 0.03], INK, 7)
	k.sliver(snout + b.y * 0.12, snout + b.z * 0.46 - b.y * 0.02, 0.05, b.y)
	k.slits(at + b.z * 0.30 + b.y * 0.12, b.z, b.x, 0.08, 0.13, BONE, 0.3)
	# Whiskers of a beard, uneven.
	for c: Array in [[-1.0, 0.30], [1.0, 0.22], [-0.4, 0.18]]:
		var root := snout + b.z * 0.18 - b.y * 0.10 + b.x * float(c[0]) * 0.08
		k.dark.tube([root, root + b.x * float(c[0]) * float(c[1]) - b.y * 0.12 + b.z * 0.05], [0.025, 0.005], INK, 3)
	_cap(k, at + b.y * 0.04, b)


## The flat cap: a slab crown and a peak pulled down over the eyes, its band in the enemy's ink.
static func _cap(k: Knife, at: Vector3, b: Basis) -> void:
	var crown := at + b.y * 0.22
	k.dark.tube([crown - b.y * 0.11, crown + b.z * 0.12, crown + b.y * 0.22, crown + b * Vector3(0.12, 0.30, -0.11)], [0.46, 0.64, 0.56, 0.36], INK, 10)
	var peak := crown + b.z * 0.36 - b.y * 0.04
	k.strap(k.dark, [peak - b.x * 0.46, peak + b.z * 0.24, peak + b.x * 0.40], [0.12, 0.40, 0.22], 0.10, b.y, INK)
	k.sliver(crown + b * Vector3(-0.44, 0.16, 0.42), crown + b * Vector3(0.40, 0.12, 0.48), 0.066, b.z, BONE, b.z * 0.2)
	k.sliver(crown + b * Vector3(-0.50, 0.22, -0.09), crown + b * Vector3(0.22, 0.34, -0.30), 0.05, b.y, BONE, b.y * 0.03)
	k.marks.tube([crown - b.y * 0.06, crown + b.y * 0.02], [0.47, 0.48], TRIM, 10)


## The arms: the grab (right), long, the hand great; the knot fist (left), the cord wound round
## the forearm to it and the knot's eye at the fist in the enemy's ink.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(5.6)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(5.1, side * PI * 0.5, -0.12)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.2 + f.z * 0.2).normalized()
		var reach := (to - from).length()
		var arm := maxf(1.25, reach * 0.54)
		var elbow := k.limb(k.dark, from, to, Vector2(arm, arm), bend, [0.22, 0.20, 0.17, 0.15, 0.15], INK, 7)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = lit.normalized() if lit.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.2) + lit * 0.18, elbow + lit * 0.16, 0.055, lit)
		if s == 0:
			k.hand(k.dark, to - way * 0.05, way, lit, 1.45, 1.0 - float(p.get("open", 0.5)), INK, 0.3 + 0.25 * float(p.get("open", 0.5)), side)
			k.sliver(to + lit * 0.14 - way * 0.1, to + lit * 0.14 + way * 0.38, 0.05, lit)
			if p.has("rat"):
				var hang := Vector3(0.18 * float(p.rat), -1.0, 0.1).normalized()
				k.dark.tube([to + way * 0.2, to + way * 0.2 + hang * 0.55], [0.035, 0.04], INK, 4)
				_dead(k, to + way * 0.2 + hang * 0.55, to + way * 0.2 + hang * 1.55, 1.25)
		else:
			# The cord round the forearm, three uneven turns, to the fist.
			var across := way.cross(lit).normalized()
			var coil := []
			for i in 16:
				var u := i / 15.0
				var a := u * TAU * 2.6
				coil.append(elbow.lerp(to, 0.12 + 0.78 * u) + (lit * cos(a) + across * sin(a)) * 0.17)
			k.pale.tube(coil, Knife.taper(0.045, 0.06, 16), LINEN, 4)
			k.hand(k.dark, to - way * 0.05, way, lit, 1.05, 0.95, INK, 0.1, side)
			var knot := to + way * 0.30 - lit * 0.05
			k.marks.tube([knot - way * 0.10, knot + way * 0.14], [0.20, 0.18], TRIM, 7)
			k.set_meta("knot_hand", knot + way * 0.18)

## The living knot (token_meshes.gd `knot`; rat_knotter.gd hangs it at the cord's end, grown
## with every rat tied in, the rats round it): a black fist of cord a metre across, cut to the
## page (+Z), its turns lit in bone where they cross over, the eye the cord runs into in the
## enemy's ink, its loose ends and the tied rats' tails hanging out under it.
static func knot(k: Knife) -> void:
	k.dark.tube([Vector3(0.0, -0.46, 0.0), Vector3(-0.04, -0.24, 0.06), Vector3(0.03, 0.14, 0.08), Vector3(0.0, 0.44, 0.0)], [0.20, 0.47, 0.50, 0.24], INK, 10)
	# The turns of cord round it, each a tilted loop proud of the mass, lit along its near half.
	for c: Array in [[0.0, 0.56, 0.30, 0.11], [1.05, 0.54, 0.27, 0.10], [2.15, 0.58, 0.29, 0.11], [0.55, 0.42, 0.46, 0.09], [2.65, 0.40, 0.44, 0.08]]:
		var tilt := Basis(Vector3.BACK, float(c[0]))
		var ring := []
		for i in 14:
			var a := TAU * i / 13.0
			ring.append(tilt * Vector3(cos(a) * float(c[1]), sin(a) * float(c[2]) * 0.55, sin(a) * float(c[2])))
		k.dark.tube(ring, Knife.taper(float(c[3]), float(c[3]), 14), INK, 5)
		var lit := tilt * Vector3(0.0, 0.25, 1.0).normalized()
		k.sliver(ring[1] + lit * float(c[3]) * 0.8, ring[5] + lit * float(c[3]) * 0.8, float(c[3]) * 0.6, lit, BONE, lit * 0.06)
	# The eye at its crown, where the cord from his fist runs in.
	k.marks.tube([Vector3(0.02, 0.36, 0.16), Vector3(0.0, 0.52, 0.14), Vector3(-0.03, 0.66, 0.08)], [0.15, 0.16, 0.12], TRIM, 7)
	# Loose ends of cord, and the tails of the tied, hanging out under it.
	for c: Array in [[-0.30, 0.62, -0.25, 0.07], [0.05, 0.80, 0.20, 0.05], [0.32, 0.70, 0.35, 0.05], [-0.12, 0.55, 0.40, 0.045]]:
		var root := Vector3(float(c[0]), -0.36, 0.10)
		var hang := float(c[1])
		k.whip(k.dark, [root, root + Vector3(float(c[2]) * 0.3, -hang * 0.4, 0.04), root + Vector3(-float(c[2]) * 0.2, -hang * 0.75, 0.06), root + Vector3(float(c[2]), -hang, 0.08)], float(c[3]), 0.015, INK)
	k.sliver(Vector3(-0.38, 0.30, 0.42), Vector3(-0.12, 0.44, 0.44), 0.06, Vector3(0.0, 0.4, 1.0).normalized())


## A hank of spare cord over his right shoulder, two uneven loops down to the hip.
static func _hank(k: Knife, h: Knife.Hide) -> void:
	var shoulder := h.at(5.05, -1.35, 0.14)
	for c: Array in [[0.0, 2.35, 0.36], [0.16, 2.65, 0.26]]:
		var top := shoulder + Vector3(float(c[0]), 0.30, 0.0)
		var lower := h.at(float(c[1]), -1.25, 0.40)
		k.pale.tube(Knife.curve([top, top + Vector3(-0.2, -0.3, float(c[2])), lower + Vector3(-0.1, 0.2, 0.36), lower, lower + Vector3(-0.1, 0.12, -0.36), top + Vector3(-0.14, -0.24, -0.36), top], 2), Knife.taper(0.085, 0.075, 13), LINEN, 5)
