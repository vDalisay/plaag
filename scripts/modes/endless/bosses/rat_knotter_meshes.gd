extends RefCounted
## The Gaoler (id rat_knotter, his old name).
## A hooded giant, broader than the headsman: a tight leather hood laced over the crown with
## two eye-holes rimmed in bone, his head sunk between his shoulders; a bare barrel of a chest
## and arms like hams, cut in the knife's light; a gaoler's leather apron to the knees and a
## ring of great keys at his right hip. On his left wrist an iron shackle, and from it a long
## chain to a prisoner's iron ball, studded, near a metre through: the one huge thing. Not a
## knight: no armour, no helm. Right is -X; metres from his feet, +Z ahead. The ball is cut into
## the drawing while it is near him (meta `ball`, its middle); out of his reach (thrown,
## dragged back) the hunter carries it as tokens (`ball`, `gaol_chain`). `knot_hand` and
## `chain_hand` are the shackle, where the chain leaves him.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const DARK := Knife.DARK
const TRIM := Knife.TRIM
const RED := Knife.RED
const RIM := 0.10
const EYE := Vector3(0.0, 0.583, 0.812)
## The ball's radius, cut (about 0.9 m through, a little more for the page).
const BALL := 0.6
## Drawings that face their mark; true: cut again for each quarter (the ball in the street).
const AIMED := {"brace": false, "wind0": false, "wind1": false, "swing_hit": false, "swing_past": false, "slam0": false, "slam1": false, "slam_hit": true, "slam_hold": true, "throw0": false, "throw1": false, "spun": false}
const SHOWN := ["walk0", "wind1", "swing_hit", "walk2", "spent0", "slam1", "slam_hit", "spin5"]
## Timed from their own start (figure.gd): the new moves and the old ones they answer.
const BLOWS := ["swing", "swing_rest", "slam", "slam_rest", "throw", "spin_rest", "ward_swing", "mark_snatch", "tie", "miss", "mark_swing", "recover", "ward_swung", "great_swing", "great_rest", "flail", "flail_rest", "whirl", "whirl_rest", "whirling"]
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIT := Vector3(1.08, 0.9, 1.08)
const HIP := 1.62
## The Barrage's first swing lands this far in; the second as it ends (barrage.gd).
const SWING_LANDS := 1.35
## The spin's reach in its first half and its second, metres from him to the ball.
const SPIN_NEAR := 2.8
const SPIN_FAR := 4.2

## bend: loin, chest, shoulders, neck, ahead; sway: to his left; twist: shoulders to his left;
## sink: hips dropped; rf, lf: his ankles; right: the free fist (or on the chain, `both`);
## left: the shackled fist; ball: the ball's middle (none: out of his reach); sag: the chain's;
## arc: a smear [from, to (radians about up from ahead, to his left), reach, height]; chin,
## look: the hood lifted, turned; heave: the street broken under the ball so much.
const POSES := {
	"stand": {"bend": [6, 10, 14, 18], "rf": Vector3(-0.55, 0.0, 0.15), "lf": Vector3(0.55, 0.0, -0.10), "right": Vector3(-1.05, 1.45, 0.45), "left": Vector3(1.10, 1.40, 0.30), "ball": Vector3(1.55, BALL, 0.55), "sag": 0.5},
	# Walking, the ball dragged behind him on its chain, ploughing the street.
	"walk0": {"bend": [10, 12, 16, 18], "sway": [3, 0, -2, 0], "twist": 8, "rf": Vector3(-0.50, 0.12, 0.70), "lf": Vector3(0.50, 0.30, -0.55), "right": Vector3(-1.05, 1.50, -0.10), "left": Vector3(1.05, 1.35, 0.55), "ball": Vector3(0.90, BALL, -2.6), "sag": 0.3},
	"walk1": {"bend": [10, 12, 16, 18], "bob": 0.10, "rf": Vector3(-0.50, 0.0, 0.15), "lf": Vector3(0.50, 0.40, 0.10), "right": Vector3(-1.05, 1.55, 0.20), "left": Vector3(1.05, 1.40, 0.25), "ball": Vector3(0.85, BALL, -2.5), "sag": 0.3},
	"walk2": {"bend": [10, 12, 16, 18], "sway": [-3, 0, 2, 0], "twist": -8, "rf": Vector3(-0.50, 0.30, -0.55), "lf": Vector3(0.50, 0.12, 0.70), "right": Vector3(-1.05, 1.40, 0.55), "left": Vector3(1.05, 1.45, -0.15), "ball": Vector3(0.80, BALL, -2.7), "sag": 0.3},
	"walk3": {"bend": [10, 12, 16, 18], "bob": 0.10, "rf": Vector3(-0.50, 0.40, 0.10), "lf": Vector3(0.50, 0.0, 0.15), "right": Vector3(-1.05, 1.55, 0.25), "left": Vector3(1.05, 1.40, 0.20), "ball": Vector3(0.85, BALL, -2.6), "sag": 0.3},
	# The swing: braced, the ball hefted low at his left; swung back up over his left shoulder;
	# further, the chain taut behind him, held shaking. Flung across at full reach; past; hauled.
	"brace": {"bend": [16, 18, 16, 14], "sink": 0.30, "twist": 14, "rf": Vector3(-0.75, 0.0, 0.40), "lf": Vector3(0.70, 0.0, -0.35), "right": Vector3(0.40, 1.45, 0.60), "left": Vector3(0.85, 1.30, 0.30), "both": true, "ball": Vector3(1.45, 0.75, -0.55), "sag": 0.4},
	"wind0": {"bend": [-4, -2, 6, 10], "sink": 0.20, "twist": 34, "sway": [-6, -4, 0, 0], "rf": Vector3(-0.75, 0.0, 0.45), "lf": Vector3(0.70, 0.0, -0.35), "right": Vector3(0.55, 2.85, -0.10), "left": Vector3(0.90, 2.95, -0.25), "both": true, "ball": Vector3(1.35, 3.85, -2.10), "sag": 0.05},
	"wind1": {"bend": [-10, -8, 2, 8], "sink": 0.24, "twist": 46, "sway": [-8, -6, 0, 0], "rf": Vector3(-0.80, 0.0, 0.55), "lf": Vector3(0.72, 0.0, -0.40), "right": Vector3(0.65, 3.05, -0.35), "left": Vector3(1.00, 3.10, -0.50), "both": true, "ball": Vector3(1.10, 4.55, -2.90), "sag": 0.0},
	"swing_hit": {"bend": [26, 34, 30, 18], "sink": 0.36, "fore": 0.25, "twist": -40, "sway": [6, 4, 0, 0], "rf": Vector3(-0.80, 0.0, 0.60), "lf": Vector3(0.80, 0.10, -0.45), "right": Vector3(-0.85, 2.05, 1.35), "left": Vector3(-0.45, 2.15, 1.55), "both": true, "ball": Vector3(-2.65, 1.45, 4.05), "sag": 0.0, "arc": [1.6, -0.62, 4.4, 1.7]},
	"swing_past": {"bend": [30, 36, 30, 18], "sink": 0.34, "fore": 0.15, "twist": -62, "rf": Vector3(-0.80, 0.0, 0.55), "lf": Vector3(0.80, 0.20, -0.45), "right": Vector3(-1.50, 1.85, 0.75), "left": Vector3(-1.15, 1.95, 1.10), "both": true, "ball": Vector3(-4.05, 1.0, 1.25), "sag": 0.05, "arc": [0.2, -1.25, 4.1, 1.2]},
	"haul0": {"bend": [-14, -10, 2, 14], "sink": 0.36, "twist": -14, "rf": Vector3(-0.60, 0.0, 0.85), "lf": Vector3(0.60, 0.0, -0.30), "right": Vector3(-0.10, 1.75, 1.10), "left": Vector3(0.45, 1.45, 0.45), "both": false, "ball": Vector3(-1.40, BALL, 3.10), "sag": 0.05},
	"haul1": {"bend": [-18, -14, 0, 12], "sink": 0.40, "twist": -6, "rf": Vector3(-0.60, 0.0, 0.95), "lf": Vector3(0.60, 0.0, -0.25), "right": Vector3(-0.25, 1.30, 0.55), "left": Vector3(0.40, 1.85, 1.05), "both": false, "ball": Vector3(-1.00, BALL, 2.55), "sag": 0.05},
	"back": {"bend": [6, 10, 14, 18], "rf": Vector3(-0.55, 0.0, 0.25), "lf": Vector3(0.55, 0.0, -0.10), "right": Vector3(-1.05, 1.45, 0.45), "left": Vector3(1.00, 1.40, 0.45), "ball": Vector3(1.10, BALL, 1.35), "sag": 0.5},
	# The slam: the ball heaved up behind him on the chain in both fists, then whirled up over
	# his head, held there shaking; brought down into the street ahead at full reach (cut for
	# its quarter, the setts starred); held in the hole.
	"slam0": {"bend": [-14, -12, -6, 6], "sink": 0.22, "rf": Vector3(-0.70, 0.0, 0.40), "lf": Vector3(0.70, 0.0, -0.30), "right": Vector3(-0.20, 3.20, -0.05), "left": Vector3(0.25, 3.25, -0.10), "both": true, "ball": Vector3(0.30, 2.35, -2.70), "sag": 0.0, "chin": 12},
	"slam1": {"bend": [-22, -20, -12, 4], "sink": 0.18, "rf": Vector3(-0.75, 0.0, 0.45), "lf": Vector3(0.75, 0.0, -0.35), "right": Vector3(-0.15, 3.65, -0.30), "left": Vector3(0.20, 3.70, -0.35), "both": true, "ball": Vector3(0.40, 6.30, -1.70), "sag": 0.0, "chin": 18},
	"slam_hit": {"bend": [38, 52, 56, 40], "sink": 0.55, "fore": 0.35, "rf": Vector3(-0.80, 0.0, 0.70), "lf": Vector3(0.80, 0.14, -0.55), "right": Vector3(-0.10, 1.25, 1.75), "left": Vector3(0.25, 1.20, 1.85), "both": true, "ball": Vector3(0.15, BALL * 0.55, 4.15), "sag": 0.0, "heave": 1.0, "arc": [0.0, 0.0, 0.0, 0.0]},
	"slam_hold": {"bend": [30, 42, 46, 36], "sink": 0.45, "fore": 0.25, "rf": Vector3(-0.80, 0.0, 0.70), "lf": Vector3(0.80, 0.10, -0.55), "right": Vector3(-0.10, 1.45, 1.55), "left": Vector3(0.25, 1.40, 1.65), "both": true, "ball": Vector3(0.15, BALL * 0.55, 4.15), "sag": 0.1, "heave": 0.6},
	# The throw: wound back low behind him, the ball swinging; cast ahead and up out of his
	# fist (the ball and the whole of its chain are the hunter's from here, the chain one
	# straight pull from the shackle: a run of links cut here met it at an angle).
	"throw0": {"bend": [24, 26, 20, 14], "sink": 0.42, "twist": 40, "rf": Vector3(-0.80, 0.0, 0.70), "lf": Vector3(0.75, 0.0, -0.45), "right": Vector3(-0.85, 1.75, 0.60), "left": Vector3(1.05, 1.05, -0.85), "ball": Vector3(1.75, 1.30, -2.60), "sag": 0.0, "arc": [2.0, 2.9, 2.6, 1.1]},
	"throw1": {"bend": [20, 26, 24, 12], "sink": 0.30, "fore": 0.30, "twist": -20, "rf": Vector3(-0.75, 0.0, 0.85), "lf": Vector3(0.75, 0.25, -0.60), "right": Vector3(-1.05, 1.80, -0.15), "left": Vector3(0.45, 2.85, 1.85)},
	# Dragging it back along the line, hand over hand, leaning back on it.
	"drag0": {"bend": [-20, -16, -4, 12], "sink": 0.40, "twist": -10, "rf": Vector3(-0.60, 0.0, 0.95), "lf": Vector3(0.60, 0.0, -0.35), "right": Vector3(-0.05, 1.65, 1.15), "left": Vector3(0.40, 1.25, 0.25), "both": false},
	"drag1": {"bend": [-24, -20, -6, 10], "sink": 0.44, "twist": 6, "rf": Vector3(-0.60, 0.0, 1.00), "lf": Vector3(0.60, 0.0, -0.30), "right": Vector3(-0.30, 1.20, 0.35), "left": Vector3(0.30, 1.70, 1.10), "both": false},
	# The spin: turning, leaning back against the ball's pull, both fists on the chain, the ball
	# round him at arm's length and chain's; near in its first half, far in its second.
	"spin0": {"bend": [-6, -4, 4, 10], "sink": 0.30, "sway": [-12, -8, 0, 0], "twist": 30, "rf": Vector3(-0.75, 0.0, 0.30), "lf": Vector3(0.75, 0.0, -0.30), "spin": [1.57, SPIN_NEAR, 1.5]},
	"spin1": {"bend": [-14, -10, 0, 10], "sink": 0.30, "twist": 0, "rf": Vector3(-0.75, 0.0, 0.40), "lf": Vector3(0.75, 0.0, -0.20), "spin": [0.0, SPIN_NEAR, 1.5]},
	"spin2": {"bend": [-6, -4, 4, 10], "sink": 0.30, "sway": [12, 8, 0, 0], "twist": -30, "rf": Vector3(-0.75, 0.0, 0.20), "lf": Vector3(0.75, 0.0, -0.40), "spin": [-1.57, SPIN_NEAR, 1.5]},
	"spin3": {"bend": [14, 12, 6, 10], "sink": 0.30, "twist": 0, "rf": Vector3(-0.75, 0.0, 0.20), "lf": Vector3(0.75, 0.0, -0.40), "spin": [3.14, SPIN_NEAR, 1.5]},
	"spin4": {"bend": [-10, -6, 2, 10], "sink": 0.36, "sway": [-16, -10, 0, 0], "twist": 34, "rf": Vector3(-0.85, 0.0, 0.30), "lf": Vector3(0.85, 0.0, -0.30), "spin": [1.57, SPIN_FAR, 1.6]},
	"spin5": {"bend": [-18, -14, -2, 10], "sink": 0.36, "twist": 0, "rf": Vector3(-0.85, 0.0, 0.40), "lf": Vector3(0.85, 0.0, -0.20), "spin": [0.0, SPIN_FAR, 1.6]},
	"spin6": {"bend": [-10, -6, 2, 10], "sink": 0.36, "sway": [16, 10, 0, 0], "twist": -34, "rf": Vector3(-0.85, 0.0, 0.20), "lf": Vector3(0.85, 0.0, -0.40), "spin": [-1.57, SPIN_FAR, 1.6]},
	"spin7": {"bend": [18, 16, 8, 10], "sink": 0.36, "twist": 0, "rf": Vector3(-0.85, 0.0, 0.20), "lf": Vector3(0.85, 0.0, -0.40), "spin": [3.14, SPIN_FAR, 1.6]},
	# Spinning (`whirling`): the same lean back on the chain, both fists on it toward the ball,
	# the ball and the chain the hunter's (rat_knotter.gd fly), out on the arc's true reach as
	# it grows from 3 m to 7; he turns with the arc. Two drawings, his weight rocking.
	"spinning0": {"bend": [-18, -14, -2, 10], "sink": 0.36, "twist": 0, "rf": Vector3(-0.85, 0.0, 0.40), "lf": Vector3(0.85, 0.0, -0.20), "spin": [0.0, SPIN_FAR, 1.6], "free": true},
	"spinning1": {"bend": [-24, -18, -4, 10], "sink": 0.42, "sway": [-6, -4, 0, 0], "twist": 8, "rf": Vector3(-0.90, 0.0, 0.46), "lf": Vector3(0.85, 0.0, -0.26), "spin": [0.0, SPIN_FAR, 1.4], "free": true},
	# Spun out: flung at full stretch, then dizzy, staggering, the ball dropped by him.
	"spun": {"bend": [-20, -16, -4, 10], "sink": 0.40, "sway": [-14, -8, 0, 0], "twist": 20, "rf": Vector3(-0.90, 0.0, 0.40), "lf": Vector3(0.85, 0.0, -0.20), "spin": [0.9, SPIN_FAR + 0.5, 1.5]},
	"dizzy0": {"bend": [16, 20, 24, 30], "sink": 0.20, "sway": [10, 8, 6, 10], "twist": 14, "rf": Vector3(-0.70, 0.0, 0.10), "lf": Vector3(0.40, 0.20, 0.30), "right": Vector3(-0.45, 2.75, 0.70), "left": Vector3(1.05, 1.25, 0.35), "ball": Vector3(1.60, BALL, 0.90), "sag": 0.6, "look": 18},
	"dizzy1": {"bend": [14, 18, 22, 28], "sink": 0.24, "sway": [-10, -8, -6, -10], "twist": -10, "rf": Vector3(-0.40, 0.25, 0.20), "lf": Vector3(0.70, 0.0, -0.10), "right": Vector3(-1.10, 1.35, 0.40), "left": Vector3(0.75, 2.65, 0.75), "ball": Vector3(1.60, BALL, 0.90), "sag": 0.6, "look": -18},
	# Showing it: the ball hefted up before his chest in his left fist, the right slapping it.
	"show0": {"bend": [4, 2, 6, 10], "rf": Vector3(-0.60, 0.0, 0.25), "lf": Vector3(0.60, 0.0, -0.10), "right": Vector3(-0.45, 2.55, 0.95), "left": Vector3(0.65, 2.20, 0.95), "ball": Vector3(0.40, 2.55, 1.35), "sag": 0.2, "chin": 6},
	"show1": {"bend": [8, 6, 10, 14], "rf": Vector3(-0.60, 0.0, 0.25), "lf": Vector3(0.60, 0.0, -0.10), "right": Vector3(-0.25, 2.95, 1.40), "left": Vector3(0.70, 2.10, 0.85), "ball": Vector3(0.45, 2.45, 1.30), "sag": 0.2, "chin": 2},
	"spent0": {"bend": [34, 40, 34, 26], "sink": 0.40, "rf": Vector3(-0.60, 0.0, 0.20), "lf": Vector3(0.60, 0.0, -0.10), "right": Vector3(-0.55, 1.00, 0.75), "left": Vector3(0.55, 1.00, 0.70), "ball": Vector3(1.10, BALL, 1.30), "sag": 0.6},
	"spent1": {"bend": [30, 36, 32, 24], "sink": 0.36, "rf": Vector3(-0.60, 0.0, 0.20), "lf": Vector3(0.60, 0.0, -0.10), "right": Vector3(-0.55, 1.05, 0.72), "left": Vector3(0.55, 1.05, 0.68), "ball": Vector3(1.10, BALL, 1.30), "sag": 0.6},
	"flinch": {"bend": [-12, -10, -2, 4], "sink": 0.10, "twist": 12, "rf": Vector3(-0.55, 0.0, 0.40), "lf": Vector3(0.55, 0.0, -0.30), "right": Vector3(-1.10, 2.35, 0.30), "left": Vector3(1.10, 1.70, 0.10), "ball": Vector3(1.45, BALL, -0.9), "sag": 0.5, "chin": 14},
	# Down: back on his heels, the ball dropped; to his knees; forward on his face; lying.
	"fall0": {"bend": [-16, -14, -6, 4], "rf": Vector3(-0.55, 0.0, 0.55), "lf": Vector3(0.55, 0.22, 0.10), "right": Vector3(-1.40, 2.45, 0.10), "left": Vector3(1.40, 2.10, 0.20), "ball": Vector3(1.60, BALL, 1.10), "sag": 0.6, "chin": 20},
	"kneel": {"kneel": true, "bend": [10, 16, 20, 24], "rf": Vector3(-0.50, 0.06, -0.80), "lf": Vector3(0.55, 0.06, -0.75), "right": Vector3(-1.05, 0.90, 0.60), "left": Vector3(1.05, 0.95, 0.60), "ball": Vector3(1.60, BALL, 1.10), "sag": 0.6},
	"collapse": {"kneel": true, "bend": [50, 60, 62, 50], "sink": 0.20, "rf": Vector3(-0.50, 0.06, -0.85), "lf": Vector3(0.55, 0.06, -0.80), "right": Vector3(-1.10, 0.20, 1.55), "left": Vector3(1.10, 0.20, 1.50), "ball": Vector3(1.60, BALL, 1.10), "sag": 0.6},
	"fallen": {"lie": true, "bend": [86, 90, 94, 100], "rf": Vector3(-0.40, 0.10, -2.10), "lf": Vector3(0.45, 0.10, -2.00), "right": Vector3(-1.30, 0.12, 1.75), "left": Vector3(1.35, 0.12, 1.60), "ball": Vector3(2.10, BALL, 1.80), "sag": 0.8, "chin": 70},
	"eaten": {"lie": true, "bend": [86, 90, 94, 100], "rf": Vector3(-0.40, 0.10, -2.10), "lf": Vector3(0.45, 0.10, -2.00), "right": Vector3(-1.50, 0.12, 1.45), "left": Vector3(1.35, 0.12, 1.60), "ball": Vector3(2.10, BALL, 1.80), "sag": 0.8, "chin": 70, "eaten": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return ["stand", 0.0, 1.0]
			var i := posmod(floori(beat / 3.0), 4)
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 else Vector3.ONE]
		"entrance":
			if t < 0.14:
				return ["stand", 0.0, 0.6]
			if t < 0.86:
				return ["show%d" % posmod(floori(beat / 3.0), 2), 0.0, 0.5, 0.0, 0.0, JOLT if t < 0.19 else Vector3.ONE]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["show%d" % posmod(floori(beat / 2.0), 2), 0.0, 0.6, 0.0, 0.0, JOLT if beat % 4 == 2 else Vector3.ONE]
		"rage":
			return ["wind1", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"swing", "mark_swing", "ward_swing":
			return _wind(t, since)
		"swing_rest", "recover", "great_rest":
			return _swung(t, since, true)
		"ward_swung":
			return _swung(t, since, false)
		"slam", "mark_snatch", "flail":
			return _lift(t, since)
		"slam_rest", "tie", "miss", "flail_rest":
			return _slammed(t, since)
		"throw":
			if n == 0:
				return ["throw0", 0.0, 1.0, 0.0, 0.0, JOLT]
			if _left(t, since) > 0.25:
				return ["throw0", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 2 == 0 else Vector3.ONE]
			return ["throw1", 0.0, 1.0, 0.0, 0.0, HIT if _left(t, since) > 0.17 else Vector3.ONE]
		"drag":
			return ["drag%d" % posmod(floori(beat / 3.0), 2), 0.0, 1.0, 0.0, 0.0, JOLT if beat % 3 == 0 else Vector3.ONE]
		"spin", "whirl":
			return _spin(t, since, beat)
		"whirling":
			return ["spinning%d" % posmod(floori(beat / 2.0), 2), 0.0, 1.0, 0.0, 0.0, JOLT if n == 0 else (SHAKE if beat % 4 == 1 else Vector3.ONE)]
		"spin_rest", "whirl_rest":
			if n < 2:
				return ["spun", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
			if _left(t, since) < 0.17:
				return ["back", 0.0, 0.6]
			var i := posmod(floori((n - 2) / 3.0), 2)
			return ["dizzy%d" % i, 0.0, 0.5, 0.0, 0.22 if i == 0 else -0.22, Vector3(1.04, 0.94, 1.04) if (n - 2) % 3 == 0 else Vector3.ONE]
		"great_swing":
			return _great(t, since, beat)
		"ward":
			return ["spin%d" % posmod(floori(beat / 2.0), 4), 0.0, 0.5]
		"exhausted":
			if since < 1.0 / 12.0:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.07, 0.88, 1.07)]
			return ["spent%d" % posmod(floori(beat / 6.0), 2), 0.0, 0.35]
		"death":
			if t < 0.2:
				return ["fall0", 0.0, 0.45]
			if t < 0.42:
				return ["kneel", 0.0, 0.45, 0.0, 0.0, Vector3(1.07, 0.86, 1.07) if t < 0.27 else Vector3.ONE]
			if t < 0.6:
				return ["collapse", 0.0, 0.45]
			return ["fallen", 0.0, 0.45, 0.0, 0.0, Vector3(1.08, 0.84, 1.08) if t < 0.66 else Vector3.ONE]
		"half_eaten":
			return ["eaten", 0.0, 0.45]
	return ["walk%d" % posmod(floori(beat / 3.0), 4), 0.0, 1.0]


## What is left of a blow (BLOWS), read back from its exact phase and the drawing's middle.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The swing's tell (`swing`; the old `mark_swing`): braced, the ball swung back up over his
## left shoulder, then further, held shaking until the arc bites (`swing_rest`).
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


## Swung (`swing_rest`; the old `recover`): flung across on the drawing the arc bites, past,
## then hauling the ball back in, up at the last.
static func _swung(t: float, since: float, rest: bool) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["swing_hit", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 4 or not rest:
		return ["swing_past", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.92, 1.05) if n == 2 else Vector3.ONE]
	if _left(t, since) < 0.17:
		return ["back", 0.0, 0.6]
	return ["haul%d" % posmod(floori((n - 4) / 3.0), 2), 0.0, 0.5]


## The slam's tell (`slam`; the old `mark_snatch` and `flail`): the ball heaved up behind him,
## then whirled up over his head and held there shaking until it comes down (`slam_rest`).
static func _lift(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["slam0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.5:
		return ["slam1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.42 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	return ["slam0", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 3 == 0 else Vector3.ONE]


## Slammed (`slam_rest`): the ball in the street on the drawing it lands, held in its hole,
## then hauled out of it, up at the last.
static func _slammed(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["slam_hit", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 5:
		return ["slam_hold", 0.0, 1.0, 0.0, 0.0, JOLT if n == 2 else Vector3.ONE]
	if _left(t, since) < 0.17:
		return ["back", 0.0, 0.6]
	return ["haul%d" % posmod(floori((n - 5) / 3.0), 2), 0.0, 0.5, 0.0, 0.0, JOLT if (n - 5) % 3 == 0 else Vector3.ONE]


## The spin (`spin`, looping; the old `whirl`): two frames a quarter, the ball round him near
## in its first half and far in its second, held shaking at the last.
static func _spin(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	var far := 4 if t >= 0.5 else 0
	var i := posmod(floori(beat / 2.0), 4)
	return ["spin%d" % (far + i), 0.0, 1.0, 0.0, 0.0, JOLT if n == 0 else (SHAKE if i == 1 and beat % 2 == 0 else Vector3.ONE)]


## His Barrage (`great_swing`, 2.55 s): wound, the first great swing on its landing (1.35 s),
## wound again for the second, which lands as it ends (`great_rest`).
static func _great(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["brace", 0.0, 1.0, 0.0, 0.0, JOLT]
	if since < SWING_LANDS - 0.4:
		return ["wind0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 1 else Vector3.ONE]
	if since < SWING_LANDS:
		return ["wind1", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 2 == 0 else Vector3.ONE]
	if since < SWING_LANDS + 2.0 / 12.0:
		return ["swing_hit", 0.0, 1.0, 0.0, 0.0, HIT if since < SWING_LANDS + 1.0 / 12.0 else Vector3.ONE]
	var left := _left(t, since)
	if left > 0.4:
		return ["wind0", 0.0, 1.0]
	return ["wind1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.32 else (SHAKE if n % 2 == 0 else Vector3.ONE)]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var lie: bool = p.get("lie", false)
	var hip := Vector3(0.0, (0.95 if kneel else HIP) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	if lie:
		hip = Vector3(0.0, 0.62, -0.75)
	var pts: Array = Knife.spine(hip, [0.46, 0.54, 0.40, 0.20], p.bend, p.get("sway", []))
	_legs(k, p, hip, kneel, lie)
	var crotch := hip + Vector3(0.0, -0.22, 0.02)
	var h := Knife.Hide.new([crotch, hip, pts[1], pts[2], pts[3], pts[4]], [Vector2(0.56, 0.42), Vector2(0.66, 0.52), Vector2(0.84, 0.66), Vector2(0.98, 0.70), Vector2(0.92, 0.58), Vector2(0.30, 0.28)], deg_to_rad(float(p.get("twist", 0.0))))
	k.skin(k.dark, h, 16, INK)
	_chest(k, h)
	_apron(k, h, p)
	_keys(k, h, p)
	_hood(k, h, pts, p)
	var fists := _arms(k, h, p)
	_ball(k, p, fists, quarter)
	if p.get("eaten", false):
		_gnawed(k, h)
	return k


## The knife's light on his bare barrel: the top of each shoulder, the swell of the chest in
## two arcs, the belly under it, the ribs on his lit side, long and few.
static func _chest(k: Knife, h: Knife.Hide) -> void:
	# [from u, a, to u, a, width, bend]: the shoulders' tops, the lit pec's underline and the
	# other's, the breastbone, the belly's swell, ribs on the lit side, the back's top.
	for c: Array in [[4.25, -0.85, 4.55, -1.75, 0.12, 0.05], [4.3, 0.95, 4.5, 1.6, 0.07, -0.04],
			[3.30, -0.10, 3.60, -0.95, 0.10, -0.06], [3.32, 0.12, 3.55, 0.75, 0.05, 0.05],
			[3.55, -0.02, 3.95, 0.02, 0.035, 0.0], [2.05, -0.85, 2.35, 0.25, 0.08, -0.07],
			[2.95, -0.95, 3.05, -1.35, 0.05, 0.0], [2.72, -1.0, 2.80, -1.42, 0.045, 0.0], [2.48, -1.05, 2.55, -1.38, 0.035, 0.0],
			[4.15, 2.55, 4.45, 3.55, 0.08, 0.04], [3.6, -1.6, 4.0, -1.95, 0.05, 0.0]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.05)
	# Scars: two short ones across the chest, one long down the belly.
	k.gouge(h, Vector2(3.0, -0.3), Vector2(3.15, 0.25), 0.04, BONE, 0.0, 0.05)
	k.gouge(h, Vector2(2.4, 0.6), Vector2(2.6, 0.95), 0.035, BONE, 0.0, 0.05)
	k.gouge(h, Vector2(1.9, 0.35), Vector2(2.7, 0.5), 0.03, BONE, 0.02, 0.05)

## The gaoler's apron: heavy leather off his belly to his knees, a little crooked, stitched
## down its edges in bone, hung from a strap with an iron buckle.
static func _apron(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var top := h.at(1.15, 0.0, 0.06)
	var f := h.turn(1.0)
	var down := (Vector3.DOWN * 0.8 + f.z * 0.2).normalized()
	if p.get("lie", false):
		down = (h.middle(0.0) - h.middle(2.0)).normalized()
	var left := f.x
	var out := f.z
	var hang := 1.25
	var corners := [top - left * 0.52, top + left * 0.50, top + left * 0.60 + down * hang + out * 0.10, top + left * 0.10 + down * (hang + 0.08) + out * 0.14, top - left * 0.35 + down * (hang - 0.04) + out * 0.12, top - left * 0.62 + down * (hang - 0.12) + out * 0.08]
	var heart := top + down * 0.6 - out * 0.3
	for i in range(1, corners.size() - 1):
		k.dark.tri(corners[0], corners[i], corners[i + 1], DARK, heart)
	# Stitches down its sides, a stain cut across, its hem.
	for s: int in 2:
		var a: Vector3 = corners[0] if s == 0 else corners[1]
		var b: Vector3 = corners[5] if s == 0 else corners[2]
		for u: float in ([0.1, 0.27, 0.36, 0.58, 0.81] if s == 0 else [0.16, 0.3, 0.52, 0.66, 0.9]):
			var at := a.lerp(b, u) + out * 0.03 + left * (0.06 if s == 0 else -0.06)
			k.sliver(at - down * 0.04, at + down * 0.04, 0.022, out, BONE)
	k.sliver(corners[3] - down * 0.10 + left * 0.30 + out * 0.03, corners[4] - down * 0.06 + out * 0.03, 0.04, out, BONE)
	# Its folds: two long ink hatches from the strap, one cut of light where it rounds the belly.
	k.sliver(top + left * 0.18 + out * 0.05 + down * 0.1, top + left * 0.30 + down * 1.05 + out * 0.13, 0.07, out, INK, left * 0.04)
	k.sliver(top - left * 0.22 + out * 0.05 + down * 0.2, top - left * 0.30 + down * 0.95 + out * 0.12, 0.05, out, INK)
	k.sliver(top - left * 0.45 + out * 0.06 + down * 0.08, top - left * 0.10 + out * 0.07 + down * 0.16, 0.06, out, BONE)
	k.sliver(top + down * 0.45 - left * 0.25 + out * 0.04, top + down * 0.62 + left * 0.12 + out * 0.05, 0.05, out, BONE, down * 0.05)
	var strap := []
	for i in 9:
		strap.append(h.at(1.15, TAU * i / 8.0, 0.05))
	k.dark.tube(strap, [0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05], DARK, 4)
	k.dark.box(top + out * 0.03, Vector3(0.16, 0.13, 0.05), Basis(left, -down, out), GREY)


## The ring of keys at his right hip: an iron ring, five great keys off it, bone, each its own.
static func _keys(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var at := h.at(1.05, -PI * 0.42, 0.08)
	var f := h.turn(1.0)
	var down := Vector3.DOWN
	if p.get("lie", false):
		down = Vector3(-0.4, -0.2, 0.9).normalized()
	var ring := []
	for i in 9:
		var a := TAU * i / 8.0
		ring.append(at + down * 0.14 + (f.z * cos(a) + down * sin(a)) * 0.13)
	k.dark.tube(ring, [0.025, 0.025, 0.025, 0.025, 0.025, 0.025, 0.025, 0.025, 0.025], GREY, 4)
	for c: Array in [[-0.5, 0.52], [-0.2, 0.62], [0.1, 0.48], [0.35, 0.58], [0.6, 0.44]]:
		var root := at + down * 0.20 + f.z * float(c[0]) * 0.14
		var way := (down + f.z * float(c[0]) * 0.5 - f.x * 0.25).normalized()
		var tip := root + way * float(c[1])
		k.pale.tube([root, root.lerp(tip, 0.5), tip], [0.035, 0.03, 0.03], BONE, 4)
		var bow := root + way * 0.08
		k.pale.tube([bow - f.z * 0.06, bow + way * 0.06, bow + f.z * 0.06], [0.03, 0.03, 0.03], BONE, 4)
		k.pale.box(tip - way * 0.06 + f.z * 0.06, Vector3(0.12, 0.10, 0.03), Basis(f.z, way, f.x), BONE)


## The hood: tight black leather, round, sunk between his shoulders; laced up over the crown;
## two eye-holes ringed in bone with the dark in them; a laced slit for a mouth.
static func _hood(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var neck: Vector3 = pts[4]
	var f := h.turn(5.0)
	var up := (f.y * 0.7 + Vector3.UP * 0.3).normalized()
	var chin := deg_to_rad(float(p.get("chin", 0.0)) - 6.0)
	var face := (Vector3(f.z.x, 0.0, f.z.z).normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", 0.0)))) * cos(chin) + Vector3.UP * sin(chin)).normalized()
	if p.get("lie", false):
		up = (pts[4] - pts[3]).normalized()
		face = Vector3.DOWN.lerp(Vector3.BACK, 0.4).normalized()
	var left := up.cross(face).normalized()
	face = left.cross(up).normalized()
	var s := Knife.Hide.new([neck - up * 0.10, neck + up * 0.14, neck + up * 0.36, neck + up * 0.52], [Vector2(0.34, 0.32), Vector2(0.34, 0.33), Vector2(0.31, 0.31), Vector2(0.16, 0.15)], 0.0, 3, Callable(), face)
	k.skin(k.dark, s, 12, DARK)
	# The light on it: its crown and its lit cheek.
	k.gouge(s, Vector2(1.2, 0.9), Vector2(2.7, 0.4), 0.07, BONE, 0.05, 0.03)
	k.gouge(s, Vector2(0.5, -1.2), Vector2(1.8, -0.9), 0.05, BONE, 0.0, 0.03)
	# The lacing up the back of it, over the crown.
	for i in 6:
		var u := 0.9 + i * 0.36
		var a := s.at(minf(u, 2.85), PI, 0.03)
		var across := left * (0.08 if i % 2 == 0 else -0.08)
		k.sliver(a - across, a + across + up * 0.03, 0.026, (a - s.middle(minf(u, 2.85))).normalized(), BONE)
	# The cowl: leather off the hood over his shoulders, its hem cut ragged.
	var cowl := Knife.Hide.new([neck - up * 0.28, neck - up * 0.08, neck + up * 0.10], [Vector2(0.70, 0.52), Vector2(0.52, 0.44), Vector2(0.37, 0.35)], 0.0, 3, Callable(), face)
	k.skin(k.dark, cowl, 10, DARK, false)
	k.rags(k.dark, cowl, 0.0, [[0.3, 0.22, 0.24], [1.15, 0.2, 0.34], [2.0, 0.25, 0.2], [2.9, 0.22, 0.3], [3.75, 0.22, 0.22], [4.6, 0.2, 0.32], [5.5, 0.24, 0.24]], DARK, 0.3)
	k.gouge(cowl, Vector2(0.3, -0.75), Vector2(1.7, -0.35), 0.06, BONE, 0.0, 0.03)
	k.gouge(cowl, Vector2(0.2, -1.6), Vector2(1.2, -1.2), 0.05, BONE, 0.03, 0.03)
	k.gouge(cowl, Vector2(0.4, 0.9), Vector2(1.3, 0.55), 0.04, BONE, 0.0, 0.03)
	# The eye-holes, uneven, ringed.
	var eyes := neck + up * 0.24 + face * 0.32
	for e: Array in [[-1.0, 0.085], [1.0, 0.11]]:
		var at := eyes + left * float(e[0]) * 0.13 + up * (0.01 * float(e[0]))
		var r := float(e[1])
		var ring := []
		var w := []
		for i in 9:
			var a := TAU * i / 8.0
			ring.append(at + (left * cos(a) + up * sin(a) * 0.8) * r + face * 0.02)
			w.append(0.018 + 0.012 * sin(a * 2.0 + float(e[0])))
		k.pale.tube(ring, w, BONE, 4)
		k.marks.gem(at + face * 0.01, face, r * 0.85, INK)
	k.set_meta("eye", eyes + face * 0.05)
	var mouth := neck + up * 0.04 + face * 0.31
	k.sliver(mouth - left * 0.10, mouth + left * 0.10 + up * 0.01, 0.025, face, INK)
	for i in 3:
		var at := mouth + left * (-0.06 + 0.06 * i)
		k.sliver(at + up * 0.04 - left * 0.02, at - up * 0.04 + left * 0.02, 0.014, face, BONE)


## The legs: thick, in leather breeches, booted, planted wide.
static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool, lie: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var foot: Vector3 = p.rf if s == 0 else p.lf
		var root := hip + Vector3(side * 0.34, -0.08, 0.0)
		var bend := Vector3(side * 0.3, 0.0, 1.0)
		if kneel:
			bend = Vector3(0.0, -1.0, 1.0)
		if lie:
			bend = Vector3(0.0, -1.0, 0.0)
		var knee := k.limb(k.dark, root, foot + Vector3(0.0, 0.30, 0.0) if not lie else foot, Vector2(0.80, 0.74), bend, [0.36, 0.33, 0.27, 0.24, 0.24], DARK, 8)
		var shin := (foot - knee).normalized()
		k.dark.tube([knee.lerp(foot, 0.45), foot + Vector3(0, 0.30, 0) if not lie else foot, foot + Vector3(0, 0.08, 0.06), foot + Vector3(0, 0.06, 0.34) if not lie else foot + Vector3(0, 0.06, -0.3)], [0.24, 0.20, 0.20, 0.12], INK, 7)
		k.sliver(knee + Vector3(0, 0.12, 0.12), knee.lerp(root, 0.6) + Vector3(0, 0, 0.16), 0.06, EYE, BONE)
		k.sliver(knee + shin * 0.25 + Vector3(0, 0, 0.14), knee + shin * 0.55 + Vector3(0, 0, 0.14), 0.04, EYE, BONE)


## The arms: bare, great, cut in the knife's light at the shoulder and the bicep; leather
## bracers; the iron shackle on the left wrist. Gives back the two fists.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> Array:
	var f := h.turn(4.4)
	var both: bool = p.get("both", false)
	var fists := []
	var spin: Array = p.get("spin", [])
	var left_at: Vector3 = p.get("left", Vector3.ZERO)
	var right_at: Vector3 = p.get("right", Vector3.ZERO)
	if spin.size() > 0:
		# Both fists on the chain before his chest, turned toward the ball.
		var a := float(spin[0])
		var way := Vector3(sin(a), 0.0, cos(a))
		left_at = h.middle(4.0) + way * 0.85 + Vector3(0.0, -0.25, 0.0) + Vector3(-way.z, 0, way.x) * 0.10
		right_at = left_at - way * 0.20 - Vector3(-way.z, 0, way.x) * 0.20
		both = true
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = right_at if s == 0 else left_at
		var start: Vector3 = h.middle(4.2) + f.x * side * 0.86 + Vector3.UP * 0.06
		var elbow := Knife.joint(start, to, 0.78, 0.74, Vector3(side * 0.8, -0.6, -0.3))
		k.dark.tube([start, start.lerp(elbow, 0.45), elbow, elbow.lerp(to, 0.4), to], [0.32, 0.30, 0.22, 0.24, 0.18], INK, 8)
		k.sliver(start + Vector3(0, 0.22, 0.10), start.lerp(elbow, 0.7) + Vector3(0, 0.12, 0.14), 0.08, EYE, BONE, Vector3(0, 0.05, 0))
		k.sliver(elbow.lerp(to, 0.15) + Vector3(0, 0.1, 0.1), elbow.lerp(to, 0.45) + Vector3(0, 0.08, 0.12), 0.05, EYE, BONE)
		k.dark.tube([elbow.lerp(to, 0.45), elbow.lerp(to, 0.85)], [0.25, 0.22], DARK, 7)
		var way := (to - elbow).normalized()
		k.hand(k.dark, to - way * 0.06, way, Vector3.UP + Vector3(0, 0, 0.3), 0.55, 0.9 if (s == 1 or both) else 0.6, INK, 0.12, side)
		k.sliver(to + Vector3(0, 0.08, 0.05), to + way * 0.16 + Vector3(0, 0.08, 0.05), 0.04, EYE, BONE)
		if s == 1:
			# The shackle: a thick iron band, its hinge and its bolt.
			var ring := []
			var w := []
			var across := way.cross(Vector3.UP).normalized()
			if across.length_squared() < 0.1:
				across = Vector3.RIGHT
			var up := across.cross(way).normalized()
			var at := to - way * 0.22
			for i in 9:
				var a := TAU * i / 8.0
				ring.append(at + (across * cos(a) + up * sin(a)) * 0.17)
				w.append(0.065)
			k.dark.tube(ring, w, GREY, 5)
			k.pale.tube([at + up * 0.17 - way * 0.05, at + up * 0.20 + way * 0.05], [0.04, 0.04], BONE, 4)
			k.set_meta("knot_hand", to)
			k.set_meta("chain_hand", to)
		fists.append(to)
	return fists


## The ball and its chain from the shackle: in his fist, swung, in the street, round him.
## Thrown, dragged back or spun out to the arc (`free`), ball and chain are the hunter's.
static func _ball(k: Knife, p: Dictionary, fists: Array, quarter: int) -> void:
	var shackle: Vector3 = fists[1]
	var spin: Array = p.get("spin", [])
	if p.get("free", false):
		return
	if spin.size() > 0:
		var a := float(spin[0])
		var at := Vector3(sin(a) * float(spin[1]), float(spin[2]), cos(a) * float(spin[1]))
		chain(k, shackle, at, 0.0, 0.07)
		ball(k, at, (at - shackle).normalized(), 1.0)
		k.set_meta("ball", at)
		_whirl(k, a, float(spin[1]), float(spin[2]))
		return
	if not p.has("ball"):
		return
	var at: Vector3 = p.ball
	if p.has("heave"):
		at = _ground(at, quarter)
		_heave(k, at, float(p.heave), quarter)
	chain(k, shackle, at, float(p.get("sag", 0.3)), 0.07)
	ball(k, at, (at - shackle).normalized(), 1.0)
	k.set_meta("ball", at)
	var arc: Array = p.get("arc", [])
	if arc.size() > 0 and float(arc[2]) > 0.0:
		_streak(k, float(arc[0]), float(arc[1]), float(arc[2]), float(arc[3]))


## The ball: black iron near a metre through, its studs iron with their points in the enemy's
## ink; the light caught round its top on the page's side; the eye the chain is made fast to
## turned toward `toward`. `size` 1 is as he carries it.
static func ball(k: Knife, at: Vector3, toward: Vector3, size: float) -> void:
	var r := BALL * size
	var up := Vector3.UP
	var ring := [at - up * r, at - up * r * 0.72, at - up * r * 0.25, at + up * r * 0.25, at + up * r * 0.72, at + up * r]
	k.dark.tube(ring, [0.02 * size, r * 0.69, r * 0.97, r * 0.97, r * 0.69, 0.02 * size], INK, 12)
	# The light: a crescent round its top on the page's side, a short cut under it.
	var lit := (EYE + Vector3(-0.35, 0.4, 0.0)).normalized()
	var side := lit.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	var arc := []
	var w := []
	for i in 7:
		var a := lerpf(-1.1, 1.1, i / 6.0)
		var d := (lit * cos(a) + side * sin(a)).normalized()
		arc.append(at + (d * 0.9 + Vector3.UP * 0.45).normalized() * r * 1.01)
		w.append(0.012 + 0.045 * size * sin(PI * i / 6.0))
	k.pale.tube(arc, w, BONE, 4)
	k.sliver(at + (lit * 0.6 - side * 0.5 + Vector3.UP * 0.2).normalized() * r * 1.02, at + (lit * 0.8 - side * 0.1 - Vector3.UP * 0.1).normalized() * r * 1.02, 0.03 * size, lit, BONE)
	# The studs: uneven, round its middle and over its crown.
	for c: Array in [[0.3, 0.1], [1.25, -0.25], [2.1, 0.2], [2.95, -0.1], [3.9, 0.15], [4.8, -0.2], [5.6, 0.05], [0.9, 0.75], [3.3, 0.7], [5.0, 0.65], [2.2, -0.75], [4.4, -0.7]]:
		var a := float(c[0])
		var e := float(c[1])
		var out := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
		var root := at + out * r * 0.95
		var tip := at + out * r * 1.28
		k.dark.tube([root, root.lerp(tip, 0.6)], [0.075 * size, 0.05 * size], GREY, 4)
		k.marks.tube([root.lerp(tip, 0.55), tip], [0.045 * size, 0.006], TRIM, 4)
	var eye := at - toward.normalized() * r * 0.98
	var e1 := toward.cross(Vector3.UP).normalized()
	if e1.length_squared() < 0.1:
		e1 = Vector3.RIGHT
	k.dark.tube([eye - e1 * 0.08 - toward * 0.04, eye - toward * 0.14, eye + e1 * 0.08 - toward * 0.04], [0.04, 0.045, 0.04], GREY, 4)


## A chain of great links from `start` to `end`, sagging `sag`, its links `thick`: every other
## link turned to the page as a ring, the rest edge on.
static func chain(k: Knife, start: Vector3, end: Vector3, sag: float, thick: float) -> void:
	var d := start.distance_to(end)
	var n := clampi(int(d / 0.30), 2, 28)
	var last := start
	for i in range(1, n + 1):
		var u := float(i) / n
		var at := start.lerp(end, u) + Vector3.DOWN * sag * 4.0 * u * (1.0 - u) * d * 0.25
		var along := at - last
		var mid := last.lerp(at, 0.5)
		if i % 2 == 0:
			k.dark.tube([mid - along * 0.55, mid + along * 0.55], [thick * 0.8, thick * 0.8], GREY, 4)
			k.sliver(mid - along * 0.4 + Vector3.UP * thick * 0.7, mid + along * 0.4 + Vector3.UP * thick * 0.7, thick * 0.35, EYE, BONE)
		else:
			var across := along.cross(EYE).normalized() * thick * 1.4
			k.dark.tube([mid - along * 0.5, mid - across * 0.9, mid + along * 0.5, mid + across * 0.9, mid - along * 0.5], [thick * 0.5, thick * 0.5, thick * 0.5, thick * 0.5, thick * 0.5], INK, 4)
		last = at


## The swing's smear: the way the ball came, a black sweep round him at its reach, fat behind
## the ball and gone where it began, two cuts of light along it.
static func _streak(k: Knife, a0: float, a1: float, reach: float, y: float) -> void:
	var path := []
	var wide := []
	for i in 10:
		var u := i / 9.0
		var a := lerpf(a0, a1, u)
		path.append(Vector3(sin(a) * reach * lerpf(0.8, 1.0, u), y + 0.6 * sin(PI * u) * (1.0 - u), cos(a) * reach * lerpf(0.8, 1.0, u)))
		wide.append(0.01 + 0.40 * u * u)
	k.dark.tube(path, wide, INK, 5)
	for c: Array in [[3, 8, 0.45, 0.03], [5, 9, -0.35, 0.025]]:
		for i in range(int(c[0]), int(c[1])):
			var off := Vector3.UP * float(wide[i]) * float(c[2]) + EYE * float(wide[i]) * 0.8
			var off2 := Vector3.UP * float(wide[i + 1]) * float(c[2]) + EYE * float(wide[i + 1]) * 0.8
			k.sliver(path[i] + off, path[i + 1] + off2, float(c[3]) + float(wide[i]) * 0.08, EYE, BONE)


## The spin's smear: a quarter and more of a ring behind the ball at its reach.
static func _whirl(k: Knife, a: float, reach: float, y: float) -> void:
	_streak(k, a - 2.0, a - 0.12, reach, y)


## The street broken where the ball comes down: setts starred round it and thrown, cracks run
## out (the crater the hunter lays after is the token `gaol_crater`). Set down for the
## quarter the page sees him from (_ground).
static func _heave(k: Knife, at: Vector3, big: float, q: int) -> void:
	var foot := Vector3(at.x, 0.03, at.z)
	var ground := _ground(Vector3.DOWN, q)
	for c: Array in [[0.3, 1.6, 0.17], [1.2, 1.1, 0.12], [2.1, 1.8, 0.18], [3.0, 1.0, 0.12], [3.9, 1.5, 0.16], [4.8, 1.2, 0.13], [5.6, 1.7, 0.17]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var across := Vector3(-dir.z, 0.0, dir.x) * float(c[2])
		k.dark.tri(_ground(foot + dir * 0.4 - across, q), _ground(foot + dir * 0.4 + across, q), _ground(foot + dir * float(c[1]) * minf(big, 1.3) * 1.2, q), INK, _ground(foot, q) + ground)
	for c: Array in [[0.6, 0.9, 0.7, 0.30], [1.9, 1.1, 1.1, 0.24], [2.9, 0.8, 0.8, 0.28], [4.1, 1.0, 1.3, 0.22], [5.2, 0.85, 0.9, 0.26]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var mid := foot + dir * float(c[1]) * (0.8 + 0.4 * big) + Vector3.UP * float(c[2]) * big * 0.8
		_sett(k, _ground(mid, q), Basis(Vector3(dir.z, 0.3, -dir.x).normalized(), float(c[0]) * big), float(c[3]))


## Where the page sees him from, for a drawing cut for the quarter `q` (AIMED); and a point
## on the street ahead set down against his lean for that quarter (figure.gd LEAN).
static func _ground(g: Vector3, q: int) -> Vector3:
	var turn := PI * 0.5 * q
	return (Basis(Vector3.RIGHT, 0.46) * g.rotated(Vector3.UP, turn)).rotated(Vector3.UP, -turn)


## A sett, `at` its middle, turned by `turn`: its top bone, its sides ink.
static func _sett(k: Knife, at: Vector3, turn: Basis, size: float) -> void:
	var x := turn.x * size * 0.5
	var y := turn.y * size * 0.2
	var z := turn.z * size * 0.4
	k.pale.quad(at - x + y - z, at + x + y - z, at + x + y + z, at - x + y + z, BONE, at - y)
	k.dark.quad(at - x - y + z, at + x - y + z, at + x + y + z, at - x + y + z, INK, at - z)
	k.dark.quad(at + x - y - z, at + x - y + z, at + x + y + z, at + x + y - z, INK, at - x)
	k.dark.quad(at - x - y - z, at - x - y + z, at - x + y + z, at - x + y - z, INK, at + x)


## Half eaten (`eaten`): his back opened where he lies on his face, the ribs bared red.
static func _gnawed(k: Knife, h: Knife.Hide) -> void:
	var best := 0.0
	var top := -99.0
	for i in 16:
		var a := TAU * i / 16.0
		var d: float = (h.at(3.0, a, 0.0) - h.middle(3.0)).normalized().dot(EYE)
		if d > top:
			top = d
			best = a
	var spine: Vector3 = h.at(3.0, best, 0.10)
	var along := (h.middle(4.2) - h.middle(2.0)).normalized()
	var up := (spine - h.middle(3.0)).normalized()
	var across := along.cross(up).normalized()
	var rim := [[-0.85, 0.10], [-0.55, 0.52], [-0.20, 0.40], [0.10, 0.66], [0.45, 0.46], [0.75, 0.32], [0.95, -0.05], [0.60, -0.48], [0.25, -0.34], [-0.05, -0.62], [-0.40, -0.42], [-0.70, -0.34]]
	for i in rim.size():
		var a: Array = rim[i]
		var b: Array = rim[(i + 1) % rim.size()]
		k.marks.tri(spine + up * 0.04, spine + (along * float(a[0]) + across * float(a[1])) * 1.4 - up * 0.02, spine + (along * float(b[0]) + across * float(b[1])) * 1.4 - up * 0.02, RED, spine - up * 0.4)
	k.pale.tube([spine - along * 1.0 + up * 0.02, spine - along * 0.3 + up * 0.08, spine + along * 0.4 + up * 0.08, spine + along * 1.05], [0.07, 0.10, 0.10, 0.07], BONE, 5)
	for i in 6:
		var at := spine + along * (-0.62 + 0.25 * i) + up * 0.06
		var long: float = [0.66, 0.74, 0.56, 0.78, 0.50, 0.36][i]
		for s: float in [-1.0, 1.0]:
			if (i == 2 and s > 0) or (i == 4 and s < 0):
				continue
			var tip := at + across * s * long - up * 0.22 + along * 0.06
			k.pale.tube([at, at + across * s * long * 0.55 + up * 0.10, tip], [0.075, 0.065, 0.025], BONE, 4)


## The ball alone (tokens `ball` and `knot`; thrown and dragged, at life): turned to the page,
## its chain's eye toward -z (the way back to him).
static func knot(k: Knife) -> void:
	ball(k, Vector3(0.0, BALL, 0.0), Vector3(0.0, -0.3, 1.0).normalized(), 1.0)


## The chain laid in the street behind the ball as he drags it back (token `gaol_chain`, lean 0,
## laid along +z from the origin, 6 m; turned and stretched along its line as
## quarantine_master.gd lays its chain: Basis(UP, atan2(way.x, way.z)), scaled in z).
static func laid_chain(k: Knife) -> void:
	chain(k, Vector3(0.0, 0.08, 0.0), Vector3(0.0, 0.08, 6.0), 0.0, 0.07)


## The slam's crater (token `gaol_crater`, lean 0, at life; 2.4 m in radius to the end of its
## cracks): as the siege stone's (trebuchet_meshes.gd crater) a third the size: the setts
## broken into a hole, ink, light caught along its lip; setts heaved round it, cracks out.
static func crater(k: Knife) -> void:
	var below := Vector3.DOWN * 5.0
	var n := 18
	var hole := []
	for i in n:
		var a := TAU * i / n
		var r: float = 1.10 + 0.09 * sin(a * 3.0 + 0.7) + [0.07, -0.03, 0.03][i % 3]
		hole.append(Vector3(cos(a) * r, 0.05, sin(a) * r))
	for i in n:
		k.dark.tri(Vector3(0, 0.05, 0), hole[i], hole[(i + 1) % n], INK, below)
	for s: Array in [[1.02, 0.35, 2.55, 0.07], [0.92, 0.85, 2.05, 0.045], [1.05, 3.75, 5.55, 0.055]]:
		var last := []
		for i in 13:
			var u := i / 12.0
			var a := lerpf(float(s[1]), float(s[2]), u)
			var half := float(s[3]) * sin(PI * u) + 0.004
			var out := Vector3(cos(a), 0.0, sin(a))
			var pair := [out * (float(s[0]) - half) + Vector3.UP * 0.06, out * (float(s[0]) + half) + Vector3.UP * 0.06]
			if i > 0:
				k.pale.quad(last[0], last[1], pair[1], pair[0], BONE, out * float(s[0]) + below)
			last = pair
	for c: Array in [[0.10, 1.30, 0.30, 0.55], [0.55, 1.40, 0.22, 0.80], [1.30, 1.32, 0.30, 0.65], [1.65, 1.48, 0.20, 0.95], [2.85, 1.30, 0.28, 0.60],
			[3.25, 1.45, 0.24, 0.85], [3.95, 1.36, 0.26, 0.70], [4.95, 1.30, 0.30, 0.55], [5.35, 1.46, 0.22, 0.90], [6.0, 1.36, 0.24, 0.70]]:
		var a := float(c[0])
		var out := Vector3(cos(a), 0.0, sin(a))
		var side := out.cross(Vector3.UP).normalized()
		_sett(k, out * float(c[1]) + Vector3.UP * 0.08, Basis(side, -float(c[3])) * Basis(Vector3(side.z, 0.0, -side.x), 0.0) * Basis(side, out.cross(side).normalized(), out), float(c[2]))
	for c: Array in [[0.4, 1.0, 0.14], [1.2, 0.7, -0.12], [1.9, 1.1, 0.10], [2.8, 0.8, -0.14], [3.6, 1.0, 0.13], [4.4, 0.65, -0.10], [5.1, 0.9, 0.12], [5.8, 0.7, -0.13]]:
		var out := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var side := out.cross(Vector3.UP)
		var start: Vector3 = out * 1.35 + Vector3.UP * 0.05
		var kink: Vector3 = start + out * float(c[1]) * 0.55 + side * float(c[2])
		var end: Vector3 = kink + (out * 0.9 - side * float(c[2]) * 1.4).normalized() * float(c[1]) * 0.5
		k.dark.quad(start + side * 0.05, start - side * 0.05, kink - side * 0.025, kink + side * 0.025, INK, start + below)
		k.dark.tri(kink + side * 0.025, kink - side * 0.025, end, INK, kink + below)
