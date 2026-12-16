extends RefCounted
## The Gravedigger Captain, cut as his intro page's portrait: a big barrel-chested man in a
## captain's greatcoat to the knee, a broad belt, a linen baldric across him and two rows
## of bone buttons, bone fringe on his shoulders; a ribbed helmet whose brim curls up at
## the sides; under it a black beard streaked with bone and a great hooked bone moustache.
## He carries a spade taller than he is at the slope on his right shoulder, its T-grip in
## his fist: its haft is pale wood, its blade black, edged in the enemy's ink, and the
## T-grip is his badge. He digs with his boot on the blade. Right is -X. Vectors are metres
## from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.12
## Strokes that go where their mark is; the true are cut again for each quarter (the blade
## turned to the page that sees it, or slapped flat where the page sees the street). The
## order is aimed at its trench only when he gives it as the trench falls in (`cave`), not
## in the taunt.
const AIMED := {"raise0": false, "raise1": false, "raise2": false, "drive": false, "drive_past": false, "lever": false, "lever1": false, "back": false, "tamp0": true, "tamp1": true, "tamp2": true, "tamp_hit": true, "tamp_past": true, "tamp_back": true, "load0": false, "load1": false, "load2": false, "heave_hit": true, "heave_past": false, "heave_back": false, "order0": false, "order1": false, "order_hit": false}
const SHOWN := ["walk0", "raise2", "drive", "walk2", "spent0", "ward1", "lever", "flinch"]
## Timed from their own start (figure.gd), so the blade goes in on the drawing the trench
## opens and each of the Barrage's circles bites on a heave; the new moves (pits.md) too.
const BLOWS := ["mark_dig", "recover", "ward_dig", "tamp", "tamp_rest", "spadeful", "spadeful_rest", "cave"]
## Each step of a held wind-up lands with a jolt, and the last is held shaking (as the
## Executioner's dash: executioner_meshes.gd).
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIP := 1.95
## The spade's haft from the T-grip to the blade's socket, and the blade below it.
const SHAFT := 2.6
const BLADE := 1.02
## The Barrage (barrage.gd): its first circle bites at 1.2 s, the rest 0.24 s apart.
const BARRAGE_FIRST := 1.2
const BARRAGE_EVERY := 0.24
## "The Spadeful" (gravedigger_captain.gd HEAVE_AT): the earth leaves the blade at this share
## of the warning.
const HEAVE_AT := 0.45
## Where the page sees him from, in his own frame before he is turned (figure.gd LEAN).
const EYE := Vector3(0, 0.583, 0.812)

## bend: loin, chest, shoulders, neck, degrees forward; twist: the shoulders turned to his
## left. rf, lf: his ankles (a raised one is a knee up or a boot on the blade). grip: the
## T-grip in his right fist; axis: down the haft from it to the blade; off: how far down
## the haft his left hand holds (none: `left` is where it is, `open` how open). blade: the
## blade's size, grown on a blow; flat: which way its face looks (none: to the page);
## earth: a load of earth on it; dug: it is in the earth, which is thrown up round it.
## spade: [grip, axis] when it is out of his hands; right: then his right hand. chin:
## degrees bowed; look: degrees turned (more than nought is to his left); hat: the helmet
## jumped off his head by so much; helmet_at: lying on the street.
const POSES := {
	# The march: the spade carried upright like a staff of office, the fist down its haft
	# under the T-grip, planted ahead on one stride and swung on past him, the free arm
	# swinging; the heel down at every other drawing and the passing foot lifted high.
	"walk0": {"bend": [6, 10, 14, 12], "twist": -8, "rf": Vector3(-0.36, 0.22, 0.58), "lf": Vector3(0.36, 0.34, -0.46), "grip": Vector3(-0.92, 3.52, 0.30), "axis": Vector3(-0.04, -0.95, 0.31), "hold": 0.45, "left": Vector3(1.05, 2.30, -0.55), "open": 0.6, "chin": 0, "look": -6},
	"walk1": {"bend": [9, 13, 17, 14], "twist": -2, "bob": 0.12, "rf": Vector3(-0.36, 0.22, 0.06), "lf": Vector3(0.36, 0.64, 0.08), "grip": Vector3(-0.92, 3.72, 0.55), "axis": Vector3(-0.03, -1.0, 0.02), "hold": 0.45, "left": Vector3(1.08, 2.36, 0.10), "open": 0.6, "chin": 6, "look": -2},
	"walk2": {"bend": [5, 9, 13, 12], "twist": 8, "rf": Vector3(-0.36, 0.34, -0.46), "lf": Vector3(0.36, 0.22, 0.58), "grip": Vector3(-0.92, 3.50, 0.80), "axis": Vector3(-0.03, -0.96, -0.27), "hold": 0.45, "left": Vector3(1.00, 2.45, 0.70), "open": 0.6, "chin": 0, "look": 4},
	"walk3": {"bend": [9, 13, 17, 14], "twist": 2, "bob": 0.12, "rf": Vector3(-0.36, 0.64, 0.08), "lf": Vector3(0.36, 0.22, 0.06), "grip": Vector3(-0.92, 3.95, 0.40), "axis": Vector3(-0.03, -0.97, 0.22), "hold": 0.45, "left": Vector3(1.08, 2.36, 0.10), "open": 0.6, "chin": 6, "look": 0},
	# He comes in: halts, stamps the spade down upright beside him, and salutes the street.
	"stand": {"bend": [2, 4, 6, 8], "rf": Vector3(-0.42, 0.22, 0.10), "lf": Vector3(0.42, 0.22, -0.05), "grip": Vector3(-1.0, 3.62, 0.55), "axis": Vector3(-0.03, -1.0, 0.04), "hold": 0.45, "left": Vector3(1.05, 2.20, 0.20), "open": 0.3, "chin": 0},
	"present": {"bend": [-6, -10, -6, 0], "rf": Vector3(-0.46, 0.22, 0.12), "lf": Vector3(0.46, 0.22, -0.05), "grip": Vector3(-1.18, 3.45, 0.55), "axis": Vector3(0.0, -1.0, 0.05), "dug": 0.5, "left": Vector3(0.95, 2.30, 0.40), "open": 0.0, "chin": -12},
	"salute0": {"bend": [-8, -12, -8, -2], "rf": Vector3(-0.46, 0.22, 0.12), "lf": Vector3(0.46, 0.22, -0.05), "grip": Vector3(-1.18, 3.45, 0.55), "axis": Vector3(0.0, -1.0, 0.05), "dug": 0.5, "left": Vector3(0.42, 4.42, 0.62), "open": 0.95, "chin": -16},
	"salute1": {"bend": [-9, -13, -9, -2], "bob": 0.04, "rf": Vector3(-0.46, 0.22, 0.12), "lf": Vector3(0.46, 0.22, -0.05), "grip": Vector3(-1.18, 3.45, 0.55), "axis": Vector3(0.0, -1.0, 0.05), "dug": 0.5, "left": Vector3(0.46, 4.48, 0.58), "open": 0.95, "chin": -20},
	# The taunt: the spade levelled at the swarm like a sword, the other fist on his hip.
	"order0": {"bend": [-4, -8, -4, 2], "twist": -10, "rf": Vector3(-0.44, 0.22, 0.42), "lf": Vector3(0.44, 0.22, -0.30), "grip": Vector3(-0.62, 3.55, 0.95), "axis": Vector3(0.0, -0.12, 1.0), "left": Vector3(0.92, 2.42, -0.12), "open": 0.0, "chin": -10, "look": -4},
	"order1": {"bend": [-6, -10, -6, 0], "twist": -14, "bob": 0.05, "rf": Vector3(-0.44, 0.22, 0.42), "lf": Vector3(0.44, 0.22, -0.30), "grip": Vector3(-0.60, 3.68, 0.98), "axis": Vector3(0.05, 0.04, 1.0), "blade": 1.15, "left": Vector3(0.92, 2.42, -0.12), "open": 0.0, "chin": -16, "look": -6},
	# The dig: the spade taken in both fists, blade low before him; swung up to his right
	# shoulder, his back turned into it; then right up over his head, the blade high
	# behind him and growing, up on his toes and arched back, held shaking...
	"raise0": {"bend": [14, 18, 16, 10], "sink": 0.12, "twist": -10, "rf": Vector3(-0.50, 0.22, 0.40), "lf": Vector3(0.50, 0.22, -0.30), "grip": Vector3(0.35, 2.85, 0.70), "axis": Vector3(-0.50, -0.50, 0.71), "off": 0.85, "blade": 1.1, "chin": 10},
	"raise1": {"bend": [-6, -10, -8, -4], "twist": -34, "bob": 0.04, "rf": Vector3(-0.52, 0.22, 0.20), "lf": Vector3(0.52, 0.30, -0.10), "grip": Vector3(-0.05, 3.35, 0.95), "axis": Vector3(-0.42, 0.55, -0.72), "off": 0.80, "blade": 1.3, "chin": -6, "look": -10},
	"raise2": {"bend": [-18, -26, -20, -12], "twist": -10, "bob": 0.16, "rf": Vector3(-0.54, 0.36, 0.30), "lf": Vector3(0.54, 0.40, -0.25), "grip": Vector3(-0.10, 4.50, 0.75), "axis": Vector3(-0.12, 0.85, -0.51), "off": 0.70, "blade": 1.6, "chin": -22, "hat": Vector3(0.0, 0.06, -0.08)},
	# ...and over and down into the street at his reach, the blade buried to its shoulders,
	# all his weight bent over the haft, the earth thrown up round it; past it, deeper.
	"drive": {"bend": [30, 40, 34, 22], "sink": 0.30, "rf": Vector3(-0.48, 0.22, 0.95), "lf": Vector3(0.48, 0.30, -0.60), "grip": Vector3(-0.10, 2.35, 1.35), "axis": Vector3(0.0, -0.60, 0.80), "off": 0.85, "blade": 1.6, "dug": 1.0, "chin": 6, "hat": Vector3(0.0, 0.12, 0.06)},
	"drive_past": {"bend": [38, 48, 42, 30], "sink": 0.42, "rf": Vector3(-0.48, 0.22, 1.05), "lf": Vector3(0.48, 0.30, -0.66), "grip": Vector3(-0.10, 1.98, 1.55), "axis": Vector3(0.0, -0.68, 0.73), "off": 0.85, "blade": 1.5, "dug": 1.1, "chin": 14, "hat": Vector3(0.0, -0.02, 0.10)},
	# The earth levered up on the blade, heaving back on the grip; further, shaking.
	"lever": {"bend": [-6, -10, -6, 0], "sink": 0.12, "rf": Vector3(-0.50, 0.22, 0.62), "lf": Vector3(0.46, 0.22, -0.56), "grip": Vector3(-0.20, 2.75, 0.45), "axis": Vector3(0.0, -0.42, 0.91), "off": 1.0, "blade": 1.4, "earth": 1.0, "dug": 0.6, "chin": -6},
	"lever1": {"bend": [-16, -22, -14, -4], "sink": 0.16, "rf": Vector3(-0.52, 0.22, 0.66), "lf": Vector3(0.48, 0.22, -0.62), "grip": Vector3(-0.22, 2.25, 0.05), "axis": Vector3(0.0, 0.06, 1.0), "off": 1.1, "blade": 1.4, "earth": 1.3, "dug": 0.4, "chin": -14},
	# Out of it and back: the spade carried across him, then winded on it, both fists on
	# the grip and the blade in the earth.
	"back": {"bend": [8, 10, 10, 8], "rf": Vector3(-0.46, 0.22, 0.36), "lf": Vector3(0.46, 0.22, -0.30), "grip": Vector3(-0.55, 3.00, 0.62), "axis": Vector3(0.38, -0.62, 0.68), "off": 0.95, "blade": 1.1, "chin": 2},
	"lean0": {"bend": [24, 30, 26, 20], "sink": 0.10, "rf": Vector3(-0.46, 0.22, 0.30), "lf": Vector3(0.46, 0.22, -0.20), "grip": Vector3(-0.10, 2.95, 1.30), "axis": Vector3(0.0, -1.0, 0.06), "dug": 0.4, "left": Vector3(0.14, 3.02, 1.27), "open": 0.85, "chin": 14},
	"lean1": {"bend": [27, 34, 30, 24], "sink": 0.14, "rf": Vector3(-0.46, 0.22, 0.30), "lf": Vector3(0.46, 0.22, -0.20), "grip": Vector3(-0.10, 2.91, 1.30), "axis": Vector3(0.0, -1.0, 0.06), "dug": 0.4, "left": Vector3(0.14, 2.98, 1.27), "open": 0.85, "chin": 20},
	# "Tamp It Down": the spade swung back low to his left in both fists; then aloft, its
	# blade out to his left like a door; then right up over his helmet, up on his toes and
	# arched back; the blade growing at each (1.4, 1.9, 2.4)...
	"tamp0": {"bend": [14, 18, 14, 8], "sink": 0.18, "twist": 10, "rf": Vector3(-0.56, 0.22, 0.45), "lf": Vector3(0.58, 0.22, -0.22), "grip": Vector3(-0.4, 3.1, 0.8), "axis": Vector3(0.404, -0.889, 0.253), "off": 0.9, "blade": 1.4, "chin": 8, "look": -10},
	"tamp1": {"bend": [-4, -8, -6, -6], "twist": 4, "bob": 0.06, "rf": Vector3(-0.5, 0.22, 0.2), "lf": Vector3(0.5, 0.30, -0.1), "grip": Vector3(-0.6, 4.2, 0.6), "axis": Vector3(0.464, 0.876, -0.103), "off": 0.6, "blade": 1.9, "chin": -14, "hat": Vector3(0.0, 0.03, -0.04)},
	"tamp2": {"bend": [-16, -24, -18, -10], "bob": 0.18, "rf": Vector3(-0.52, 0.40, 0.25), "lf": Vector3(0.52, 0.40, -0.15), "grip": Vector3(-0.15, 4.55, 0.3), "axis": Vector3(-0.2, 0.9, -0.38), "off": 0.6, "blade": 2.4, "chin": -22, "hat": Vector3(0.0, 0.06, -0.1)},
	# ...slapped flat on the earth before him, squatting into it, the earth spurting out from
	# under it and the helmet jumped off his head; past it, deeper, the helmet coming down;
	# up off it, the blade's print left in the earth; then leaning on the spade, wiping his
	# moustache with the back of his glove. socket: where the blade is bent flat on the
	# street, its own way `along`; splash: the earth thrown; tamped: the blade's print.
	"tamp_hit": {"bend": [20, 30, 26, 16], "sink": 0.5, "twist": -10, "rf": Vector3(-0.85, 0.22, 0.5), "lf": Vector3(0.85, 0.22, 0.0), "grip": Vector3(0.0, 2.35, 1.85), "socket": Vector3(-0.1, 0.3, 3.15), "off": 0.3, "blade": 2.4, "along": Vector3(0.0, -0.12, 0.99), "flat": Vector3.UP, "splash": 1.0, "chin": 12, "hat": Vector3(0.0, 0.38, 0.12)},
	"tamp_past": {"bend": [28, 38, 32, 22], "sink": 0.62, "twist": -8, "rf": Vector3(-0.88, 0.22, 0.5), "lf": Vector3(0.88, 0.22, 0.0), "grip": Vector3(0.0, 2.1, 1.95), "socket": Vector3(-0.1, 0.3, 3.15), "off": 0.3, "blade": 2.3, "along": Vector3(0.0, -0.12, 0.99), "flat": Vector3.UP, "splash": 1.5, "chin": 20, "hat": Vector3(0.0, 0.10, 0.16)},
	"tamp_back": {"bend": [10, 14, 12, 6], "sink": 0.22, "rf": Vector3(-0.6, 0.22, 0.4), "lf": Vector3(0.6, 0.22, -0.1), "grip": Vector3(-0.3, 2.85, 0.9), "axis": Vector3(0.0, -0.55, 0.835), "off": 0.85, "blade": 1.7, "flat": Vector3.UP, "tamped": Vector3(-0.1, 0.0, 3.15), "chin": 4},
	"tamp_rest0": {"bend": [20, 26, 22, 12], "sink": 0.08, "rf": Vector3(-0.46, 0.22, 0.30), "lf": Vector3(0.46, 0.22, -0.20), "grip": Vector3(-0.30, 2.95, 1.25), "axis": Vector3(0.0, -1.0, 0.06), "dug": 0.4, "left": Vector3(0.45, 3.85, 1.30), "open": 0.25, "chin": -6, "look": 12},
	"tamp_rest1": {"bend": [21, 27, 23, 13], "sink": 0.08, "bob": 0.03, "rf": Vector3(-0.46, 0.22, 0.30), "lf": Vector3(0.46, 0.22, -0.20), "grip": Vector3(-0.30, 2.95, 1.25), "axis": Vector3(0.0, -1.0, 0.06), "dug": 0.4, "left": Vector3(-0.25, 3.80, 1.40), "open": 0.25, "chin": -2, "look": -8},
	# "The Spadeful": the spade driven in, his boot on the blade; levered up with its load, the
	# heap growing; swung back over his right shoulder, a cartload on it, held shaking...
	"load0": {"bend": [12, 18, 14, 8], "sink": 0.05, "rf": Vector3(-0.42, 0.95, 1.30), "lf": Vector3(0.5, 0.22, -0.45), "grip": Vector3(-0.3, 3.2, 1.05), "axis": Vector3(0.0, -0.99, 0.15), "off": 0.6, "blade": 1.15, "dug": 0.9, "chin": 8},
	"load1": {"bend": [-10, -16, -10, -2], "sink": 0.18, "rf": Vector3(-0.5, 0.22, 0.75), "lf": Vector3(0.48, 0.22, -0.55), "grip": Vector3(-0.3, 2.55, 0.35), "axis": Vector3(0.0, -0.22, 0.975), "off": 1.05, "blade": 1.4, "earth": 1.5, "flat": Vector3.UP, "dug": 0.7, "chin": -8},
	"load2": {"bend": [-6, -12, -8, 0], "twist": -34, "bob": 0.04, "rf": Vector3(-0.55, 0.22, -0.35), "lf": Vector3(0.55, 0.32, 0.45), "grip": Vector3(-0.35, 3.85, 0.85), "axis": Vector3(-0.4, 0.38, -0.83), "off": 0.85, "blade": 1.6, "earth": 2.3, "flat": Vector3.UP, "chin": -4, "look": 18},
	# ...heaved: flung up and out over his left shoulder at the swarm, up on his toes, the
	# earth leaving the blade (gravedigger_captain.gd flies it from half a blade past the
	# socket); swung on through down to his left; then the spade planted, a glove shading
	# his eyes to watch it land.
	"heave_hit": {"bend": [6, 2, -8, -12], "twist": 30, "bob": 0.1, "rf": Vector3(-0.55, 0.30, 0.95), "lf": Vector3(0.5, 0.42, -0.6), "grip": Vector3(0.35, 4.1, 0.75), "axis": Vector3(0.45, 0.75, 0.48), "off": 0.35, "blade": 1.5, "shed": 1.0, "chin": -16, "look": -10},
	"heave_past": {"bend": [24, 32, 24, 10], "twist": 30, "sink": 0.1, "rf": Vector3(-0.55, 0.22, 1.0), "lf": Vector3(0.5, 0.30, -0.65), "grip": Vector3(0.2, 2.75, 1.5), "axis": Vector3(0.35, -0.45, 0.82), "off": 0.8, "blade": 1.3, "chin": 4, "look": -20},
	"heave_back": {"bend": [-4, -8, -6, -4], "rf": Vector3(-0.46, 0.22, 0.25), "lf": Vector3(0.46, 0.22, -0.10), "grip": Vector3(-0.95, 3.55, 0.6), "axis": Vector3(0.0, -1.0, 0.05), "hold": 0.45, "dug": 0.3, "left": Vector3(0.35, 4.55, 0.85), "open": 0.9, "chin": -18},
	# The cave-in given his order: the spade brought down pointing at the trench as it falls in.
	"order_hit": {"bend": [14, 20, 14, 6], "twist": -16, "sink": 0.1, "rf": Vector3(-0.5, 0.22, 0.8), "lf": Vector3(0.48, 0.22, -0.55), "grip": Vector3(-0.6, 3.2, 1.45), "axis": Vector3(0.02, -0.55, 0.835), "blade": 1.3, "left": Vector3(0.92, 2.42, -0.12), "open": 0.0, "chin": 6, "look": -6},
	# His Ward: the spade planted, the other fist thrown out at where they are to dig.
	"ward0": {"bend": [-6, -10, -6, 0], "twist": 10, "rf": Vector3(-0.50, 0.22, 0.20), "lf": Vector3(0.50, 0.22, -0.10), "grip": Vector3(-1.18, 3.45, 0.55), "axis": Vector3(0.0, -1.0, 0.05), "dug": 0.5, "left": Vector3(1.30, 4.15, 1.00), "open": 0.2, "chin": -14, "look": 10},
	"ward1": {"bend": [-8, -12, -8, -2], "twist": 18, "bob": 0.04, "rf": Vector3(-0.50, 0.22, 0.20), "lf": Vector3(0.50, 0.22, -0.10), "grip": Vector3(-1.18, 3.45, 0.55), "axis": Vector3(0.0, -1.0, 0.05), "dug": 0.5, "left": Vector3(1.55, 3.85, 1.25), "open": 0.1, "chin": -18, "look": 16},
	# Spent: down on a knee, a hand on the spade where it lies, the head hung.
	"spent0": {"kneel": true, "bend": [22, 36, 48, 54], "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.42, 0.22, 0.55), "spade": [Vector3(-1.55, 0.16, 1.05), Vector3(1.0, 0.02, 0.32)], "right": Vector3(-1.20, 0.30, 1.18), "left": Vector3(0.55, 1.20, 0.80), "open": 0.4, "chin": 40},
	"spent1": {"kneel": true, "bend": [26, 42, 54, 60], "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.42, 0.22, 0.55), "spade": [Vector3(-1.55, 0.16, 1.05), Vector3(1.0, 0.02, 0.32)], "right": Vector3(-1.18, 0.28, 1.20), "left": Vector3(0.55, 1.14, 0.84), "open": 0.4, "chin": 48},
	"flinch": {"bend": [-16, -22, -18, -10], "twist": 18, "rf": Vector3(-0.42, 0.22, 0.36), "lf": Vector3(0.42, 0.32, -0.32), "grip": Vector3(-0.75, 3.15, 0.45), "axis": Vector3(-0.25, 0.60, -0.76), "left": Vector3(1.50, 3.40, 0.30), "open": 0.7, "chin": -20, "hat": Vector3(0.0, 0.14, -0.08)},
	# He is struck back and the spade goes; to his knees; over on his face, the helmet off.
	"fall0": {"bend": [-20, -26, -24, -16], "twist": 14, "rf": Vector3(-0.42, 0.22, 0.50), "lf": Vector3(0.42, 0.42, 0.25), "spade": [Vector3(-1.75, 2.90, -0.40), Vector3(-0.40, -0.80, -0.45)], "right": Vector3(-1.45, 3.40, 0.10), "left": Vector3(1.55, 3.60, 0.00), "open": 0.8, "chin": -26, "hat": Vector3(0.0, 0.30, -0.25)},
	"fall1": {"kneel": true, "bend": [10, 16, 24, 30], "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.42, 0.12, -0.80), "spade": [Vector3(-2.20, 0.16, 0.40), Vector3(0.75, 0.02, 0.66)], "right": Vector3(-1.10, 1.30, 0.50), "left": Vector3(1.10, 1.30, 0.50), "open": 0.6, "chin": 24},
	"fall2": {"kneel": true, "bend": [56, 70, 76, 80], "sink": 0.30, "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.42, 0.12, -0.80), "spade": [Vector3(-2.20, 0.16, 0.40), Vector3(0.75, 0.02, 0.66)], "right": Vector3(-1.20, 0.30, 1.90), "left": Vector3(1.10, 0.30, 2.00), "open": 0.5, "chin": 30, "hat": Vector3(0.0, 0.20, 0.50)},
	"fallen": {"kneel": true, "bend": [82, 90, 92, 94], "sink": 0.62, "rf": Vector3(-0.36, 0.12, -0.95), "lf": Vector3(0.42, 0.12, -0.85), "spade": [Vector3(-2.20, 0.16, 0.40), Vector3(0.75, 0.02, 0.66)], "right": Vector3(-1.30, 0.22, 2.10), "left": Vector3(1.20, 0.22, 2.30), "open": 0.2, "chin": 10, "helmet_at": Vector3(1.55, 0.42, 2.70)},
	# Half eaten on his feast (feast.gd): bowed over his knees as he fell, his back opened.
	"half_eaten": {"remains": "fallen"},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in":
			# A march: three drawings a stride's half, the heel down with a bump; standing,
			# the passing drawing.
			var i := posmod(beat / 3, 4) if stride > 0.12 else 1
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 and stride > 0.12 else Vector3.ONE]
		"entrance":
			if t < 0.10:
				return ["stand", 0.0, 0.6]
			if t < 0.22:
				return ["present", 0.0, 0.5, 0.0, 0.0, JOLT if t < 0.15 else Vector3.ONE]
			if t < 0.85:
				return ["salute0" if beat % 8 < 4 else "salute1", 0.0, 0.4]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["order0" if beat % 6 < 3 else "order1", 0.0, 0.8, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
		"rage":
			if t < 0.25:
				return ["raise1", 0.0, 0.8, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			return ["raise2", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"mark_dig", "ward_dig":
			return _dig(t, since)
		"tamp":
			return _tamp(t, since)
		"spadeful":
			return _spadeful(t, since)
		"cave":
			return _order(t, since)
		"tamp_rest":
			# The blade still flat as the rest begins, past it, deeper; up off it (with a
			# jolt); then leaning on the spade wiping his moustache, by turns, and up for the
			# walk.
			if n < 1:
				return ["tamp_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if n < 3:
				return ["tamp_past", 0.0, 1.0]
			if n < 5:
				return ["tamp_back", 0.0, 1.0, 0.0, 0.0, JOLT if n == 3 else Vector3.ONE]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.6]
			return ["tamp_rest%d" % posmod((n - 5) / 3, 2), 0.0, 0.6]
		"spadeful_rest":
			# Watching the earth come down; then the spade wrenched out and carried back, and
			# winded on it.
			if n < 3:
				return ["heave_back", 0.0, 1.0]
			if n < 6 or _left(t, since) < 0.17:
				return ["back", 0.0, 0.8, 0.0, 0.0, JOLT if n == 3 else Vector3.ONE]
			return ["lean%d" % posmod((n - 6) / 5, 2), 0.0, 0.6]
		"recover":
			# Past the blow, the earth levered up (twice, each with a jolt), out of it,
			# then winded on the spade, open; up again for the last drawings.
			if n < 1:
				return ["drive", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if n < 3:
				return ["drive_past", 0.0, 1.0]
			if n < 7:
				return ["lever" if n < 5 else "lever1", 0.0, 1.0, 0.0, 0.0, JOLT if n == 3 or n == 5 else Vector3.ONE]
			var left := _left(t, since)
			if n < 9 or left < 0.17:
				return ["back", 0.0, 0.8]
			return ["lean%d" % posmod((n - 9) / 5, 2), 0.0, 0.6]
		"ward_dug":
			# Past one of his Ward's trenches (each dug on `ward_dig`, gravedigger_captain.gd
			# pose_action), and the earth heaved up out of it.
			if since < 0.25:
				return ["drive_past", 0.0, 0.6]
			return ["lever", 0.0, 0.6, 0.0, 0.0, JOLT if since < 1.0 / 3.0 else Vector3.ONE]
		"ward":
			# Between them, commanding the next.
			return ["ward%d" % posmod(beat / 5, 2), 0.0, 0.5]
		"exhausted":
			if since < 1.0 / 12.0:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.07, 0.88, 1.07)]
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			if t < 0.2:
				return ["fall0", 0.0, 0.45]
			if t < 0.42:
				return ["fall1", 0.0, 0.45, 0.0, 0.0, Vector3(1.06, 0.88, 1.06) if t < 0.26 else Vector3.ONE]
			if t < 0.6:
				return ["fall2", 0.0, 0.45]
			return ["fallen", 0.0, 0.45, 0.0, 0.0, Vector3(1.08, 0.84, 1.08) if t < 0.66 else Vector3.ONE]
		"half_eaten":
			return ["half_eaten", 0.0, 0.45]
	return ["walk%d" % posmod(beat / 3, 4), 0.0, 1.0]


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The dig (gravedigger_captain.gd: `mark_dig`, 1.05 s, the trench opening as it ends): off
## his shoulder, lifted in three steps that each land with a jolt (the blade bigger at
## each), the last held shaking; driven in on the drawing the trench opens. The Barrage
## (`mark_dig` over 2.4 s) is driven in as its first circle bites and heaved on as each of
## the others does.
static func _dig(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["raise0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var hit := length
	if length > 1.8:
		hit = BARRAGE_FIRST
	var left := hit - since
	if left < -0.045:
		# The Barrage's line running out from the blade: a heave as each circle bites.
		var k := floori((since - hit) / BARRAGE_EVERY + 0.5)
		var heave := posmod(k, 2) == 1
		var at := hit + k * BARRAGE_EVERY
		return ["lever1" if heave else "lever", 0.0, 1.0, 0.0, 0.0, JOLT if absf(since - at) < 1.0 / 24.0 else Vector3.ONE]
	if left < 0.125:
		return ["drive", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08) if left < 0.042 else Vector3.ONE]
	var steps := [["raise0", 0.0], ["raise1", hit - 0.75], ["raise2", hit - 0.42]]
	var step := 0
	for i in steps.size():
		if since >= float(steps[i][1]):
			step = i
	# The step's first drawing: the first whose middle (figure.gd) is past its start.
	var first := ceili(float(steps[step][1]) * 12.0 - 0.5)
	return [steps[step][0], 0.0, 1.0, 0.0, 0.0, JOLT if n == first else (SHAKE if step == 2 and n % 2 == 0 else Vector3.ONE)]


## "Tamp It Down" (gravedigger_captain.gd: `tamp`, 1.35 s, the circle biting as it ends):
## swung back low, aloft, then over his helmet, the blade growing at each step (each landing
## with a jolt), the last held shaking; slapped flat on the drawing the circle bites.
static func _tamp(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["tamp0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var left := length - since
	if left < 0.125:
		return ["tamp_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08) if left < 0.042 else Vector3.ONE]
	var steps := [["tamp0", 0.0], ["tamp1", length - 0.8], ["tamp2", length - 0.42]]
	var step := 0
	for i in steps.size():
		if since >= float(steps[i][1]):
			step = i
	# The step's first drawing: the first whose middle (figure.gd) is past its start.
	var first := ceili(float(steps[step][1]) * 12.0 - 0.5)
	return [steps[step][0], 0.0, 1.0, 0.0, 0.0, JOLT if n == first else (SHAKE if step == 2 and n % 2 == 0 else Vector3.ONE)]


## "The Spadeful" (gravedigger_captain.gd: `spadeful`, 1.4 s, the earth landing as it ends):
## driven in, levered up loaded, swung back over his shoulder held shaking (each landing with
## a jolt); heaved on the drawing the earth leaves the blade (HEAVE_AT); swung on through;
## then planted, watching it fly.
static func _spadeful(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 3:
		return ["load0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var at := floori((since + _left(t, since)) * HEAVE_AT * 12.0)
	if n < at - 2:
		return ["load1", 0.0, 1.0, 0.0, 0.0, JOLT if n == 3 else Vector3.ONE]
	if n < at:
		return ["load2", 0.0, 1.0, 0.0, 0.0, JOLT if n == at - 2 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if n == at:
		return ["heave_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.94, 1.05)]
	if n < at + 3:
		return ["heave_past", 0.0, 1.0]
	return ["heave_back", 0.0, 1.0]


## The cave-in's order (gravedigger_captain.gd: `cave`, as long as the trench's warning, on
## its clock): the spade levelled at the trench like a sword (a jolt), held, then shaking
## for the last half second; brought down pointing at it as it falls in.
static func _order(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if since < 0.25:
		return ["order0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	if left < 0.125:
		return ["order_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.06, 0.92, 1.06) if left < 0.042 else Vector3.ONE]
	if left < 0.5:
		return ["order1", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 2 == 0 else Vector3.ONE]
	return ["order1" if (n / 3) % 2 == 1 else "order0", 0.0, 1.0]


## Where the Colony bit him, on the hide of his bowed back: [u, a, half along, half
## round, depth] (knife.gd gnaw). The first opens his ribs; the others his flanks.
const BITES := [[3.8, PI, 0.85, 1.1, 0.42], [2.7, PI * 0.5 + 0.4, 0.45, 0.5, 0.55], [3.1, -PI * 0.5 - 0.4, 0.45, 0.5, 0.55]]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (1.05 if kneel else HIP) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.62, 0.66, 0.44, 0.24], p.bend)
	_legs(k, p, hip, kneel)
	var foot := Vector3(0, 0.16 if kneel else maxf(0.55, hip.y - 1.15), -0.06)
	var h := Knife.Hide.new([foot, foot.lerp(hip, 0.5)] + pts,
		[Vector2(1.00, 0.90), Vector2(0.86, 0.72), Vector2(0.78, 0.62), Vector2(0.80, 0.64), Vector2(1.00, 0.74), Vector2(1.06, 0.62), Vector2(0.40, 0.36)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float: return 1.0 + clampf(1.0 - u / 2.0, 0.0, 1.0) * (0.08 * cos(a * 5.0 + 0.9) + 0.05 * cos(a * 3.0 + u)) + 0.10 * smoothstep(3.0, 4.0, u) * (1.0 - smoothstep(4.4, 5.2, u)) * maxf(0.0, cos(a)))
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 20 if not gnawed else 24, INK)
	# The coat's tails, split behind and short before his knees.
	if not kneel:
		k.rags(k.dark, h, 0.05, [[0.3, 0.28, 0.10], [-0.4, 0.26, 0.12], [1.2, 0.30, 0.26], [-1.25, 0.30, 0.22], [2.05, 0.30, 0.36], [2.85, 0.24, 0.30], [3.45, 0.24, 0.42], [4.3, 0.30, 0.28], [5.1, 0.30, 0.34]], INK, 0.3)
	# The light: down his lit side, over the chest and the near shoulder, behind; the split
	# up the front of the skirts. Few, fat, no two alike.
	for c: Array in [[3.7, 1.0, 1.2, 0.72, 0.11], [4.9, 0.55, 4.2, 1.45, 0.09], [3.3, -1.05, 1.5, -0.86, 0.07], [4.4, PI + 0.2, 2.4, PI + 0.06, 0.08], [1.9, 0.1, 0.1, 0.18, 0.075], [1.6, 1.9, 0.2, 2.15, 0.06]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_belt(k, h)
	_baldric(k, h)
	if gnawed:
		k.wounds(h, BITES, 3, 0.075)
	_head(k, h, pts, p)
	_arms(k, h, p, quarter)
	return k


## Knee boots, the knees bent as drawn, a linen cuff turned down, a knife of light down
## each shin; a kneeling one has its shin flat on the street behind him.
static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = p.get("rf" if s == 0 else "lf", Vector3(side * 0.36, 0.22, 0.0))
		var hj := hip + Vector3(side * 0.32, -0.08, 0.0)
		var bend := Vector3(0, ((0.6 if ankle.z > 0.2 else -0.3) if kneel else -0.12), 1.0)
		var knee := k.limb(k.dark, hj, ankle, Vector2(1.0, 0.98), bend, [0.32, 0.29, 0.25, 0.22, 0.21], INK, 7)
		var dn := (ankle - knee).normalized()
		var fwd := Vector3(side * 0.12, 0.0, 1.0).normalized()
		var top := knee.lerp(ankle, 0.12)
		var face := (fwd - dn * fwd.dot(dn)).normalized()
		var across := dn.cross(face).normalized()
		k.pale.tube([top - dn * 0.02, top + dn * 0.10], [0.30, 0.29], LINEN, 8)
		k.sliver(top.lerp(ankle, 0.25) + face * 0.24 + across * 0.06, ankle + face * 0.19 + across * 0.02, 0.06, face, BONE)
		var toe: Vector3
		if kneel and ankle.z < 0.0:
			toe = ankle + Vector3(0, -0.08, -0.38)
		elif ankle.y > 0.3:
			toe = ankle + fwd * 0.34 + Vector3.DOWN * minf(0.28, ankle.y - 0.06)
		else:
			toe = Vector3(ankle.x, 0.08, ankle.z) + fwd * 0.50
		var heel := ankle - fwd * 0.15 + Vector3.DOWN * 0.1
		k.dark.tube([heel, ankle + Vector3.DOWN * 0.06 + fwd * 0.08, toe], [0.17, 0.19, 0.13], INK, 7)


## The broad belt and its square buckle, cut by hand.
static func _belt(k: Knife, h: Knife.Hide) -> void:
	k.gouge(h, Vector2(2.18, 1.55), Vector2(2.2, -1.5), 0.055, BONE, 0.0, 0.07)
	k.gouge(h, Vector2(1.9, 1.35), Vector2(1.92, -0.7), 0.04, BONE, 0.0, 0.07)
	var at := h.at(2.05, 0.1, 0.08)
	var out := h.out(2.05, 0.1)
	var x := h.turn(2.0).y.cross(out).normalized()
	var xf := Transform3D(Basis(x, out.cross(x), out), at)
	k.plate(k.pale, [Vector2(-0.19, -0.15), Vector2(0.18, -0.17), Vector2(0.20, 0.14), Vector2(-0.17, 0.16)], xf, 0.04, BONE)
	k.plate(k.marks, [Vector2(-0.10, -0.07), Vector2(0.10, -0.09), Vector2(0.11, 0.06), Vector2(-0.09, 0.08)], Transform3D(xf.basis, at + out * 0.03), 0.03, INK)


## The baldric from his right shoulder to his left hip, two rows of bone buttons, the bone
## fringe on his shoulders, and the high collar.
static func _baldric(k: Knife, h: Knife.Hide) -> void:
	var strap := []
	for i in 9:
		var u := i / 8.0
		strap.append(h.at(5.05 - 2.75 * u, -1.15 + 2.35 * u, 0.06))
	k.strap(k.pale, strap, Knife.taper(0.13, 0.17, 9), 0.06, Vector3.BACK, LINEN)
	for a: float in [-0.36, 0.40]:
		for u: float in [2.55, 3.2, 3.85, 4.45]:
			k.marks.gem(h.at(u, a, 0.05), h.out(u, a), 0.085, BONE)
	for s: float in [-1.0, 1.0]:
		for c: Array in [[1.35, 0.30], [1.55, 0.38], [1.75, 0.26], [1.95, 0.34]]:
			var a: float = s * float(c[0])
			var from := h.at(5.1, a, 0.04)
			k.sliver(from, from + Vector3.DOWN * float(c[1]) + h.out(5.1, a) * 0.08, 0.05, h.out(5.1, a), BONE)
	var neck := h.middle(5.7)
	var up := h.turn(5.7).y
	k.dark.tube([neck - up * 0.12, neck + up * 0.12, neck + up * 0.34], [0.50, 0.56, 0.60], INK, 10)
	k.sliver(neck + up * 0.30 + h.turn(5.7).z * 0.52 + h.turn(5.7).x * 0.2, neck + up * 0.22 + h.turn(5.7).x * 0.56, 0.06, h.turn(5.7).z, BONE)


## The head: a black face thrown up to the page under the helmet's brim, the beard down
## his chest, the moustache hooked out on either side of it.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", 0.0))))
	var left := Vector3.UP.cross(flat)
	var tip := deg_to_rad(float(p.get("chin", 0.0)))
	var face := flat * cos(tip) - Vector3.UP * sin(tip)
	var up := face.cross(left)
	var mid := neck + Vector3.UP * 0.28 + flat * 0.12
	k.dark.tube([mid - up * 0.30, mid - up * 0.06 + face * 0.04, mid + up * 0.18, mid + up * 0.34], [0.22, 0.38, 0.40, 0.30], INK, 10)
	# The nose, the eyes in the shadow of the brim, the beard and the moustache.
	k.dark.tube([mid + face * 0.30 + up * 0.02, mid + face * 0.50 - up * 0.08, mid + face * 0.46 - up * 0.18], [0.10, 0.11, 0.05], INK, 6)
	k.slits(mid + face * 0.36 + up * 0.10, (face + up * 0.2).normalized(), left, 0.10, 0.20)
	var chin := mid + face * 0.30 - up * 0.30
	k.dark.tube([chin - face * 0.12, chin + face * 0.02 - up * 0.34, chin - face * 0.04 - up * 0.66 + left * 0.04], [0.30, 0.24, 0.04], INK, 7)
	for c: Array in [[-0.12, 0.06], [0.06, 0.07], [0.16, 0.05]]:
		var at := chin + left * float(c[0]) + face * 0.14
		k.sliver(at - up * 0.06, at - up * 0.46 + left * float(c[0]) * 0.5, float(c[1]), face, BONE)
	var lip := mid + face * 0.46 - up * 0.16
	for s: float in [-1.0, 1.0]:
		var side := left * s
		k.pale.tube([lip, lip + side * 0.20 + face * 0.06, lip + side * 0.44 - up * 0.10, lip + side * 0.66 - up * 0.04, lip + side * 0.72 + up * (0.18 + 0.06 * s)], [0.07, 0.15, 0.12, 0.07, 0.01], BONE, 6)
	var hat: Vector3 = p.get("hat", Vector3.ZERO)
	if p.has("helmet_at"):
		var lie := Vector3(0.3, 0.2, 1.0).normalized()
		_helmet(k, p.helmet_at, lie.cross(Vector3.RIGHT).normalized() * -1.0, lie, Vector3.RIGHT)
		return
	_helmet(k, mid + up * 0.22 + face * 0.02 + hat, up, face, left)


## The helmet: a tall ribbed dome, its brim curling up at the sides; the light along
## the brim's top and down two of the ribs.
static func _helmet(k: Knife, at: Vector3, up: Vector3, face: Vector3, left: Vector3) -> void:
	var dome := Knife.Hide.new([at - up * 0.04, at + up * 0.24, at + up * 0.56, at + up * 0.78, at + up * 0.90, at + up * 0.95],
		[Vector2(0.50, 0.48), Vector2(0.50, 0.47), Vector2(0.48, 0.45), Vector2(0.38, 0.36), Vector2(0.20, 0.19), Vector2(0.03, 0.03)], 0.0, 2, Callable(), face)
	k.skin(k.dark, dome, 12, INK)
	for c: Array in [[0.55, 0.11, 0.08], [1.05, 0.08, 0.055], [-0.15, 0.06, 0.05]]:
		k.gouge(dome, Vector2(0.4, float(c[0])), Vector2(4.4, float(c[0]) * 0.4), float(c[1]), BONE, 0.0, 0.02)
	var brim := []
	var widths := []
	for i in 13:
		var a := lerpf(-PI, PI, i / 12.0)
		var curl := pow(absf(sin(a)), 2.0) * 0.30
		brim.append(at + left * sin(a) * (0.70 + 0.06 * absf(sin(a))) + face * cos(a) * 0.62 + up * curl)
		widths.append(0.13 + 0.05 * absf(sin(a)))
	k.strap(k.dark, brim, widths, 0.05, up, INK)
	var lit := []
	for i in 6:
		var a := lerpf(0.25, 1.75, i / 5.0)
		lit.append(at + left * sin(a) * 0.80 + face * cos(a) * 0.70 + up * (pow(absf(sin(a)), 2.0) * 0.30 + 0.04))
	k.strap(k.marks, lit, [0.01, 0.045, 0.06, 0.055, 0.035, 0.005], 0.02, up, BONE)


## Arms in greatcoat sleeves with linen cuffs, thick gloves. The right fist has the T-grip
## whenever he has the spade; the left holds down the haft (`off`) or is free.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, quarter := 0) -> void:
	var f := h.turn(4.0)
	var held: bool = p.has("grip")
	var grip: Vector3 = p.get("grip", Vector3.ZERO)
	var axis: Vector3 = (p.get("axis", Vector3.DOWN) as Vector3).normalized()
	var shaft := SHAFT
	var along: Vector3 = p.get("along", Vector3.ZERO)
	var flat: Vector3 = p.get("flat", Vector3.ZERO)
	if p.has("socket"):
		# Slapped flat: the haft runs from his fists to where the blade lies on the street,
		# which is set down for the quarter the page sees him from (_ground).
		var run: Vector3 = _ground(p.socket, quarter) - grip
		axis = run.normalized()
		shaft = run.length()
		along = _ground(along, quarter)
		flat = _ground(Vector3.UP, quarter)
	elif flat == Vector3.ZERO and quarter != 0:
		# Its face to the page that sees it.
		flat = EYE.rotated(Vector3.UP, -PI * 0.5 * quarter)
	var spade: Array = p.get("spade", [])
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3
		if s == 0:
			to = grip + axis * float(p.get("hold", 0.0)) if held else p.right
		else:
			to = grip + axis * float(p.off) if p.has("off") and held else p.left
		var from := h.at(5.0, side * PI * 0.5, -0.14)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.2 + f.z * 0.2).normalized()
		if s == 0 and p.get("gnawed", false) and not held:
			# His right arm, flung out before him, picked to the bone.
			k.picked(from, Knife.joint(from, to, 0.88, 0.86, bend), to, 0.3, 0.09, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, Vector2(0.88, 0.86), bend, [0.30, 0.27, 0.25, 0.27, 0.30], INK, 8)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = lit.normalized() if lit.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.15) + lit * 0.24, elbow + lit * 0.22, 0.065, lit)
		k.pale.tube([elbow.lerp(to, 0.70), elbow.lerp(to, 0.80)], [0.31, 0.30], LINEN, 8)
		var on := held and (s == 0 or p.has("off"))
		if on:
			var fingers := axis.cross(way).normalized()
			if fingers.length_squared() < 0.1:
				fingers = f.x
			k.hand(k.dark, to - fingers * 0.14 + way * 0.04, fingers, way, 0.86, 1.0, INK, 0.05, side)
		else:
			k.hand(k.dark, to, way, lit, 0.88, float(p.get("open", 0.6)), INK, 0.4, side)
	if held:
		var blade := float(p.get("blade", 1.0))
		spade_cut(k, grip, axis, blade, flat, float(p.get("earth", 0.0)), float(p.get("dug", 0.0)), along, shaft)
		var socket := grip + axis * shaft
		var way: Vector3 = axis if along == Vector3.ZERO else along.normalized()
		if p.has("splash"):
			var lie: Vector3 = p.along
			_splash(k, p.socket + lie.normalized() * BLADE * blade * 0.5, 0.36 * blade, float(p.splash), true, quarter)
		if p.has("shed"):
			_shed(k, socket + way * BLADE * blade * 0.8, (way + Vector3.UP * 0.3).normalized(), float(p.shed))
	elif spade.size() == 2:
		spade_cut(k, spade[0], spade[1], 1.0, Vector3.UP, 0.0, 0.0)
	if p.has("tamped"):
		_tamped(k, p.tamped, 2.4, quarter)


## The spade: a T-grip (his badge, in the enemy's ink), a pale haft, a black blade with a
## lit face, its cutting edge in the enemy's ink. `blade` grows it on a blow; `flat` is
## where its face looks (none: to the page); `earth` heaps a load on it; `dug` throws the
## earth up round where it went in. `along`: the blade bent flat at the socket and lying its
## own way ("Tamp It Down"); `shaft`: the haft's length to it.
static func spade_cut(k: Knife, grip: Vector3, axis: Vector3, blade: float, flat: Vector3, earth: float, dug: float, along := Vector3.ZERO, shaft := SHAFT) -> void:
	axis = axis.normalized()
	var socket := grip + axis * shaft
	var eye := Vector3(0, 0.59, 0.81)
	var face: Vector3 = eye if flat == Vector3.ZERO else flat
	var across := axis.cross(face).normalized()
	if across.length_squared() < 0.1:
		across = Vector3.RIGHT
	var way := axis if along == Vector3.ZERO else along.normalized()
	var wide := across if along == Vector3.ZERO else way.cross(face).normalized()
	var normal := wide.cross(way).normalized()
	# The T-grip.
	k.marks.tube([grip - across * 0.30, grip - across * 0.1, grip + across * 0.1, grip + across * 0.30], [0.075, 0.08, 0.08, 0.075], TRIM, 6)
	k.pale.tube([grip - axis * 0.02, grip + axis * 0.4, socket - axis * 0.2, socket], [0.09, 0.085, 0.08, 0.10], LINEN, 7)
	k.dark.tube([socket - axis * 0.28, socket, socket + way * 0.10], [0.11, 0.13, 0.15], INK, 7)
	var xf := Transform3D(Basis(wide * blade, way * blade, normal), socket)
	var shape := [Vector2(-0.34, 0.0), Vector2(0.30, -0.02), Vector2(0.38, 0.56), Vector2(0.30, 0.86), Vector2(0.02, BLADE), Vector2(-0.29, 0.88), Vector2(-0.37, 0.54)]
	k.plate(k.dark, shape, xf, 0.12, INK_FAR)
	# The worn edge in the enemy's ink, and the light down the blade's face.
	k.plate(k.marks, [Vector2(-0.37, 0.62), Vector2(-0.05, 0.86), Vector2(0.35, 0.66), Vector2(0.31, 0.86), Vector2(0.02, BLADE + 0.01), Vector2(-0.30, 0.88)], xf, 0.15, TRIM, TRIM)
	k.sliver(socket + (way * 0.12 - wide * 0.12) * blade + normal * 0.08, socket + (way * 0.62 - wide * 0.18) * blade + normal * 0.08, 0.09 * blade, normal, BONE)
	k.sliver(socket + (way * 0.2 + wide * 0.2) * blade + normal * 0.08, socket + (way * 0.42 + wide * 0.24) * blade + normal * 0.08, 0.04 * blade, normal, BONE)
	if earth > 0.0:
		# A heap of grave-earth on the blade, lit along its top, clods falling off it.
		var heap := socket + way * 0.5 * blade + normal * 0.30 * earth
		var lift := normal * 0.42 * earth
		k.dark.tube([heap - way * 0.42 * blade, heap + lift * 0.6, heap + way * 0.42 * blade], [0.30 * earth, 0.48 * earth, 0.26 * earth], INK, 9)
		if earth > 1.4:
			# A cartload ("The Spadeful"): lit along its crown, a thighbone out of it and
			# stones in it, as grave-earth is.
			var mid := heap + lift * 0.6
			var crown := mid + normal * 0.55 * earth
			# Heaped in clods, so that its edge is lumpy.
			for c: Array in [[-1.15, -0.15, 0.17], [-0.45, 0.25, 0.21], [0.35, -0.2, 0.19], [1.05, 0.15, 0.15], [0.0, -0.4, 0.14]]:
				var o := normal * cos(c[0]) + wide * sin(c[0])
				k.dark.gem(mid + o * 0.44 * earth + way * float(c[1]) * blade, o, float(c[2]) * earth, INK)
			k.sliver(crown - way * 0.34 * blade, crown + way * 0.22 * blade, 0.09 * earth, normal, BONE, normal * 0.08 * earth)
			var root := mid + (normal * 0.8 + wide * 0.6) * 0.46 * earth - way * 0.1 * blade
			var out := (normal * 0.6 + wide * 0.8 - way * 0.2).normalized()
			k.pale.tube([root - out * 0.12 * earth, root + out * 0.30 * earth, root + out * 0.36 * earth], [0.06 * earth, 0.045 * earth, 0.075 * earth], BONE, 5)
			for c: Array in [[-0.6, 0.05, 0.045], [0.3, 0.22, 0.035], [-0.2, -0.25, 0.04]]:
				var o := normal * cos(c[0]) + wide * sin(c[0])
				k.marks.gem(mid + o * 0.5 * earth + way * float(c[1]) * blade, o, float(c[2]) * earth, BONE)
		else:
			k.sliver(heap - way * 0.36 * blade + lift * 0.5, heap + way * 0.30 * blade + lift * 1.05, 0.07 * earth, normal, BONE, lift * 0.3)
		for c: Array in [[0.5, -0.5, 0.12], [-0.4, -0.9, 0.09], [0.1, -1.3, 0.07]]:
			k.dark.gem(heap + wide * float(c[0]) * blade + Vector3.UP * float(c[1]) * earth, Vector3.UP, float(c[2]) * (1.0 + earth), INK)
	if dug > 0.0:
		# The earth heaved up where the blade went in: clods thrown out, lit on top.
		var foot := socket + axis * (BLADE * blade * 0.5)
		if axis.y < -0.1:
			foot = socket + axis * clampf(socket.y / -axis.y, 0.0, BLADE * blade)
		foot.y = 0.0
		for c: Array in [[0.3, 0.9, 0.16], [1.5, 0.6, 0.12], [2.6, 1.15, 0.18], [3.7, 0.55, 0.11], [4.9, 0.95, 0.15]]:
			var dir := Vector3(cos(c[0]), 0, sin(c[0]))
			var side := Vector3(-dir.z, 0, dir.x) * float(c[2]) * (0.6 + 0.6 * dug)
			var reach := 0.25 + float(c[1]) * dug
			k.dark.tri(foot + dir * 0.2 - side + Vector3.UP * 0.05, foot + dir * 0.2 + side + Vector3.UP * 0.05, foot + dir * reach + Vector3.UP * (0.05 + 0.3 * dug * float(c[2])), INK, foot + Vector3.DOWN)
			k.sliver(foot + dir * 0.25 + Vector3.UP * 0.1, foot + dir * (reach - 0.1) + Vector3.UP * (0.1 + 0.3 * dug * float(c[2])), 0.04 * (0.5 + dug), Vector3.UP, BONE)


## "Tamp It Down": the earth spurting out from under the blade where it slapped down flat
## (`at` the middle of the blade on the street, `r` its half breadth): spurts along the
## street on every side, lit on top, by so much (`big`); with `air`, clods flung up over it.
## All of it is set down on the street for the quarter the page sees him from (_ground).
static func _splash(k: Knife, at: Vector3, r: float, big: float, air: bool, q: int) -> void:
	var foot := Vector3(at.x, 0.04, at.z)
	var up := _ground(Vector3.UP, q)
	for c: Array in [[0.15, 1.0, 0.20], [0.85, 0.7, 0.16], [1.6, 1.25, 0.24], [2.35, 0.8, 0.17], [3.15, 1.1, 0.2], [3.9, 0.7, 0.15], [4.7, 1.3, 0.24], [5.5, 0.85, 0.18]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var side := Vector3(-dir.z, 0.0, dir.x) * float(c[2]) * big
		var root := foot + Vector3(dir.x * r, 0.0, dir.z * r * 1.4)
		var tip := root + dir * float(c[1]) * big + Vector3.UP * 0.12 * big
		k.dark.tri(_ground(root - side, q), _ground(root + side, q), _ground(tip, q), INK, _ground(root + Vector3.DOWN, q))
		k.sliver(_ground(root + Vector3.UP * 0.06, q), _ground(tip.lerp(root, 0.25) + Vector3.UP * 0.06, q), 0.05 * big, up, BONE)
	if not air:
		return
	var eye := EYE.rotated(Vector3.UP, -PI * 0.5 * q)
	for c: Array in [[-1.1, 0.9, 0.7, 0.17], [1.0, 1.3, 0.3, 0.21], [0.2, 1.9, -0.4, 0.14], [-0.5, 0.7, -1.2, 0.13], [1.3, 0.6, 1.1, 0.15], [-1.4, 1.6, 0.0, 0.11]]:
		var lump := foot + Vector3(float(c[0]) * r, float(c[1]) * big, float(c[2]) * r)
		k.dark.gem(_ground(lump, q), eye, float(c[3]) * big, INK)


## A point (or a way) on or over the street before him, as the page sees it from the
## quarter `q`: he is drawn leaned back to the page (figure.gd LEAN), so what lies on the
## street ahead is set lower for a page before him and higher for one behind him.
static func _ground(g: Vector3, q: int) -> Vector3:
	var turn := PI * 0.5 * q
	return (Basis(Vector3.RIGHT, 0.46) * g.rotated(Vector3.UP, turn)).rotated(Vector3.UP, -turn)


## "The Spadeful": the last of the earth trailing off the blade as it leaves it, along `way`.
static func _shed(k: Knife, from: Vector3, way: Vector3, big: float) -> void:
	var side := way.cross(EYE).normalized()
	for c: Array in [[0.3, 0.0, 0.24], [0.95, 0.3, 0.18], [1.6, -0.25, 0.15], [2.3, 0.15, 0.11], [2.9, -0.1, 0.07]]:
		k.dark.gem(from + way * float(c[0]) * big + side * float(c[1]), EYE, float(c[2]) * big, INK)


## The blade's print on the street where it was slapped down (`at` where the socket lay,
## the blade lying on ahead), the earth round it spurted out and cracked.
static func _tamped(k: Knife, at: Vector3, blade: float, q: int) -> void:
	var xf := Transform3D(Basis(_ground(Vector3.LEFT, q) * blade, _ground(Vector3.BACK, q) * blade, _ground(Vector3.UP, q)), _ground(Vector3(at.x, 0.03, at.z), q))
	k.plate(k.marks, [Vector2(-0.36, 0.0), Vector2(0.32, -0.02), Vector2(0.40, 0.56), Vector2(0.32, 0.88), Vector2(0.02, BLADE + 0.02), Vector2(-0.31, 0.90), Vector2(-0.39, 0.54)], xf, 0.02, INK, INK)
	_splash(k, at + Vector3.BACK * BLADE * blade * 0.5, 0.36 * blade, 1.1, false, q)


## A clod of grave-earth off his spade ("The Spadeful"; the token `clod`, flown at twice
## life): a black lump 0.8 across at life, lit along its top, a stone or two and a
## finger-bone in it, a root out of it, crumbs falling off. It faces +z (the page).
static func clod(k: Knife, at: Vector3, size: float) -> void:
	var s := size
	var lump := []
	for v: Vector2 in [Vector2(-0.40, -0.06), Vector2(-0.30, -0.24), Vector2(-0.08, -0.29), Vector2(0.12, -0.22), Vector2(0.34, -0.27), Vector2(0.42, -0.06), Vector2(0.36, 0.13), Vector2(0.22, 0.24), Vector2(0.02, 0.31), Vector2(-0.16, 0.22), Vector2(-0.34, 0.18)]:
		lump.append(v * s)
	k.plate(k.dark, lump, Transform3D(Basis.IDENTITY, at), 0.30 * s, INK)
	k.sliver(at + Vector3(-0.30, 0.13, 0.17) * s, at + Vector3(0.02, 0.27, 0.17) * s, 0.06 * s, Vector3.BACK, BONE, Vector3(0.0, 0.04, 0.0) * s)
	k.sliver(at + Vector3(0.12, 0.21, 0.17) * s, at + Vector3(0.33, 0.10, 0.17) * s, 0.04 * s, Vector3.BACK, BONE)
	k.sliver(at + Vector3(-0.20, 0.06, 0.17) * s, at + Vector3(0.04, 0.12, 0.17) * s, 0.03 * s, Vector3.BACK, BONE, Vector3(0.0, 0.02, 0.0) * s)
	for c: Array in [[-0.14, -0.08, 0.06], [0.21, -0.13, 0.045], [-0.30, 0.0, 0.035]]:
		k.marks.gem(at + Vector3(c[0], c[1], 0.17) * s, Vector3.BACK, float(c[2]) * s, BONE)
	# A finger-bone out of it, knuckled; a root curled out under it.
	k.pale.tube([at + Vector3(0.16, 0.06, 0.16) * s, at + Vector3(0.34, 0.20, 0.18) * s, at + Vector3(0.50, 0.30, 0.18) * s], [0.055 * s, 0.035 * s, 0.05 * s], BONE, 5)
	k.dark.tube([at + Vector3(-0.28, -0.18, 0.1) * s, at + Vector3(-0.46, -0.30, 0.12) * s, at + Vector3(-0.52, -0.46, 0.12) * s, at + Vector3(-0.42, -0.58, 0.12) * s], [0.045 * s, 0.03 * s, 0.02 * s, 0.005 * s], INK, 4)
	for c: Array in [[0.06, -0.48, 0.07], [-0.16, -0.44, 0.05], [0.27, -0.42, 0.045]]:
		k.dark.gem(at + Vector3(c[0], c[1], 0.05) * s, Vector3.BACK, float(c[2]) * s, INK)

## Laid flat on the street: a drawing's x across, its y along +z, its thickness up.
static func _flat(y: float) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0.0, y, 0.0))


## A way out of the street toward the page, for a lump lying on it (a gem must not face
## straight up).
const UP_TO_PAGE := Vector3(0.0, 0.95, 0.31)
const GRAVE_LONG := 9.2
const GRAVE_HALF := 0.55


## His grave, open (token `grave_open`, lean 0, at life, laid along +z; open_trench in
## gravedigger_captain.gd): a pit 9.2 m long and 1.1 across cut square into the street,
## black, its lip lit where the spade cut it; the spoil beside it in one long lumpy bank of
## grave-earth, higher here and lower there, lit along its crest in long thin cuts, a
## thighbone out of it, clods and stones thrown on the street round it. A black thing
## nobody walks into, the earth that came out of it beside it.
static func grave(k: Knife) -> void:
	var half_long := GRAVE_LONG * 0.5
	var right := []
	var left := []
	var n := 14
	for i in n + 1:
		var z := lerpf(-half_long, half_long, i / float(n))
		# Cut square with a spade: straight, a bite out of it here and there.
		right.append(Vector2(GRAVE_HALF + 0.04 * sin(i * 2.7 + 0.4) + (0.08 if i % 5 == 2 else 0.0), z))
		left.append(Vector2(-GRAVE_HALF - 0.04 * sin(i * 1.9 + 1.3) - (0.07 if i % 4 == 1 else 0.0), z))
	left.reverse()
	k.plate(k.dark, right + left, _flat(0.03), 0.06, INK)
	# The spoil: one bank down its side, lumpy, its inner foot at the lip.
	var outer := []
	var inner := []
	var m := 18
	for i in m + 1:
		var u := i / float(m)
		var z := lerpf(-half_long + 0.2, half_long - 0.1, u)
		var high := 0.55 + 0.30 * sin(u * PI * 2.6 + 0.6) * sin(u * PI)
		outer.append(Vector2(0.72 + high + (0.10 if i % 3 == 1 else -0.04) + 0.05 * sin(i * 4.1), z))
		inner.append(Vector2(0.66 + 0.03 * sin(i * 2.2), z))
	inner.reverse()
	k.plate(k.dark, outer + inner, _flat(0.14), 0.24, INK)
	# Its lumps, standing out of its back so that its edge is broken.
	for c: Array in [[1.32, -3.9, 0.17], [1.48, -2.6, 0.21], [1.22, -1.1, 0.15], [1.56, 0.2, 0.22], [1.38, 1.6, 0.18], [1.18, 2.9, 0.14], [1.30, 3.9, 0.16]]:
		k.dark.gem(Vector3(c[0], 0.26, c[1]), Vector3(0.55, 0.8, 0.2).normalized(), c[2], INK)
	# Its form cut as a heap is cut: the light along its crest in three long cuts that
	# swell and die where it rises and falls, and a few broad cuts of it down the slope
	# away from the pit, unequal, none the length of its neighbour.
	for c: Array in [[-4.3, -1.7, 0.94, 0.16, 0.08], [-1.2, 1.6, 1.02, 0.18, -0.07], [2.0, 4.3, 0.96, 0.14, 0.06]]:
		k.sliver(Vector3(c[2], 0.30, c[0]), Vector3(float(c[2]) + 0.04, 0.30, c[1]), c[3], UP_TO_PAGE, BONE, Vector3(c[4], 0.0, 0.0))
	for c: Array in [[-3.0, 0.52, 0.16, 0.14], [-0.6, 0.66, -0.12, 0.16], [0.9, 0.40, 0.10, 0.12], [2.9, 0.58, -0.14, 0.15]]:
		var z0 := float(c[0])
		k.sliver(Vector3(1.10, 0.28, z0), Vector3(1.10 + float(c[1]), 0.22, z0 + float(c[2])), c[3], UP_TO_PAGE, BONE, Vector3(0.0, 0.0, float(c[2]) * 0.5))
	# A thighbone turned up with it, lying down the bank to the street.
	var bone_at := Vector3(1.40, 0.34, -0.6)
	var lie := Vector3(0.66, -0.36, 0.66).normalized()
	k.pale.tube([bone_at - lie * 0.12, bone_at + lie * 0.30, bone_at + lie * 0.62], [0.085, 0.05, 0.09], BONE, 5)
	# Clods and stones thrown out on the street round it, most beyond the bank.
	for c: Array in [[1.95, -3.3, 0.12], [2.10, -0.9, 0.09], [1.98, 1.0, 0.14], [2.05, 2.9, 0.10], [1.55, 4.6, 0.09], [0.6, 4.9, 0.11], [-0.82, 4.4, 0.09],
			[-0.84, -2.7, 0.08], [-0.96, 1.4, 0.10], [-0.76, -4.5, 0.07], [0.3, -4.95, 0.09]]:
		k.dark.gem(Vector3(c[0], 0.06, c[1]), UP_TO_PAGE, c[2], INK)
	for c: Array in [[2.2, -2.0, 0.06], [2.3, 1.9, 0.05], [-0.92, -0.4, 0.05]]:
		k.marks.gem(Vector3(c[0], 0.07, c[1]), UP_TO_PAGE, c[2], BONE)


const FILLED_LONG := 9.9
const FILLED_HALF := 2.05


## The grave fallen in (token `grave_filled`, lean 0, at life, laid along +z; the 9.9 by
## 4.1 m corridor of its cave-in, for the three seconds it lies before the street is the
## street again): where the black was, a bank of loose pale earth, its edge dagged, clods in
## it and cracks across it where it settles, its shadow down one side; the clods the fall
## threw out lying either side; the corridor's edges cracked along their length. Pale and
## broken: ground to walk on.
static func filled(k: Knife) -> void:
	var half_long := FILLED_LONG * 0.5
	var right := []
	var left := []
	var n := 20
	for i in n + 1:
		var u := i / float(n)
		var z := lerpf(-half_long + 0.25, half_long - 0.25, u)
		var swell := 0.22 * sin(PI * u)
		right.append(Vector2(0.66 + swell + [0.10, -0.06, 0.04, -0.09, 0.07][i % 5] + 0.04 * sin(i * 2.3), z))
		left.append(Vector2(-0.62 - swell - [0.05, 0.11, -0.07, 0.03, -0.04][i % 5] - 0.04 * sin(i * 1.7 + 0.5), z))
	left.reverse()
	# Its ends slumped out unevenly, not cut square.
	var far := half_long - 0.25
	var near := -far
	var ends := [Vector2(0.30, far + 0.20), Vector2(-0.08, far - 0.10), Vector2(-0.36, far + 0.14)]
	var starts := [Vector2(-0.28, near - 0.16), Vector2(0.06, near + 0.10), Vector2(0.36, near - 0.12)]
	k.plate(k.pale, right + ends + left + starts, _flat(0.06), 0.10, BONE)
	# Its shadow, down the one side.
	for c: Array in [[-4.5, -1.9, 0.13], [-1.4, 1.2, 0.11], [1.7, 4.4, 0.12]]:
		k.sliver(Vector3(-0.80, 0.12, c[0]), Vector3(-0.84, 0.12, c[1]), c[2], Vector3.UP, INK, Vector3(-0.06, 0.0, 0.0))
	# Clods in it, and cracks across it where it settles.
	for c: Array in [[0.25, -4.1, 0.11], [-0.30, -3.0, 0.09], [0.10, -1.6, 0.13], [-0.42, -0.4, 0.08], [0.38, 0.7, 0.10], [-0.15, 1.9, 0.12], [0.30, 3.2, 0.09], [-0.35, 4.2, 0.10]]:
		k.dark.gem(Vector3(c[0], 0.13, c[1]), UP_TO_PAGE, c[2], INK)
	# The cracks: across it unequal and aslant, and two down it, none like the next.
	for c: Array in [[-3.8, -0.50, 0.35, 0.40, 0.10, 0.12], [-2.1, -0.20, 0.62, -0.30, 0.08, -0.08], [-0.6, -0.58, 0.10, 0.25, 0.11, 0.10], [1.6, -0.35, 0.55, -0.45, 0.09, -0.12], [3.3, -0.10, 0.60, 0.30, 0.10, 0.06]]:
		var z0 := float(c[0])
		k.sliver(Vector3(c[1], 0.13, z0), Vector3(c[2], 0.13, z0 + float(c[3])), c[4], Vector3.UP, INK, Vector3(0.0, 0.0, c[5]))
	for c: Array in [[0.15, -4.2, -2.6, 0.09], [-0.12, 0.2, 2.6, 0.10]]:
		k.sliver(Vector3(c[0], 0.13, c[1]), Vector3(float(c[0]) + 0.10, 0.13, c[2]), c[3], Vector3.UP, INK, Vector3(0.10, 0.0, 0.0))
	# The clods the fall threw out, either side.
	for c: Array in [[1.20, -4.2, 0.12], [1.55, -2.9, 0.09], [1.10, -1.5, 0.14], [1.45, 0.2, 0.10], [1.25, 1.8, 0.13], [1.60, 3.3, 0.08], [1.15, 4.5, 0.11],
			[-1.25, -3.7, 0.13], [-1.50, -2.0, 0.09], [-1.15, -0.6, 0.11], [-1.40, 1.1, 0.14], [-1.20, 2.6, 0.09], [-1.55, 4.0, 0.12]]:
		k.dark.gem(Vector3(c[0], 0.06, c[1]), UP_TO_PAGE, c[2], INK)
	# Its edges cracked along their length, broken; and a crack or two out from them.
	for s: float in [-1.0, 1.0]:
		for c: Array in [[-4.7, -2.9, 0.12], [-2.4, -0.3, 0.10], [0.3, 2.2, 0.13], [2.8, 4.6, 0.11]]:
			var x0 := s * (FILLED_HALF - 0.12 + 0.06 * sin(float(c[0])))
			k.sliver(Vector3(x0, 0.05, c[0]), Vector3(x0 - s * 0.10, 0.05, c[1]), c[2], Vector3.UP, INK, Vector3(s * 0.08, 0.0, 0.0))
		for z0: float in [-3.4, 0.9, 3.6]:
			k.sliver(Vector3(s * 1.95, 0.05, z0 + s * 0.3), Vector3(s * 1.55, 0.05, z0 + s * 0.6), 0.08, Vector3.UP, INK)

## His quicklime, a load of it in the air (token `lime`, flown at life by the Spadeful,
## gravedigger_captain.gd fly): a metre across, a heap of it lumped like the earth it is
## thrown with, bone, its underside in black with lumps of earth in it, two cracks, lime
## falling off it. It faces +z (the page).
static func lime(k: Knife) -> void:
	var blob := []
	for i in 12:
		var a := TAU * i / 12.0
		var r := 0.40 + 0.06 * sin(i * 2.9 + 0.3) + (0.06 if i % 3 == 0 else 0.0)
		blob.append(Vector2(cos(a) * r * 1.15, sin(a) * r * 0.88))
	k.plate(k.pale, blob, Transform3D.IDENTITY, 0.32, BONE)
	k.sliver(Vector3(-0.44, -0.12, 0.18), Vector3(0.42, -0.16, 0.18), 0.11, Vector3.BACK, INK, Vector3(0.0, -0.13, 0.0))
	for c: Array in [[-0.24, -0.28, 0.10], [0.12, -0.31, 0.12], [0.36, -0.17, 0.08]]:
		k.dark.gem(Vector3(c[0], c[1], 0.15), Vector3.BACK, c[2], INK)
	k.sliver(Vector3(-0.12, 0.24, 0.18), Vector3(0.04, 0.02, 0.18), 0.08, Vector3.BACK, INK)
	k.sliver(Vector3(0.18, 0.20, 0.18), Vector3(0.30, 0.04, 0.18), 0.06, Vector3.BACK, INK)
	for c: Array in [[-0.30, -0.62, 0.07], [0.04, -0.76, 0.06], [0.32, -0.60, 0.08], [-0.54, -0.42, 0.05], [0.58, -0.40, 0.05]]:
		k.pale.gem(Vector3(c[0], c[1], 0.05), Vector3.BACK, c[2], BONE)


## Where a load of it came down (token `lime_burn`, lean 0, at life; the six seconds it
## burns, 1.8 m out): the lime splashed out the way it flew (+z), a pale crust slumped and
## cracked black where it boils, three lumps of it not yet slaked standing out of it each
## with its shadow; the street burnt black under its edge and out in four tongues where it
## splashed, short of the mark's ring.
static func lime_burn(k: Knife) -> void:
	var crust := []
	var n := 13
	var jag := [0.08, -0.10, 0.14, -0.04, 0.06, -0.12, 0.10, -0.06, 0.02, 0.12, -0.09, 0.05, -0.03]
	for i in n:
		var a := TAU * i / n + 0.2
		var r := 0.88 + 0.34 * maxf(0.0, sin(a)) + float(jag[i])
		crust.append(Vector2(cos(a) * r, sin(a) * r - 0.12))
	# The burnt street under its edge: the crust's own shape a little larger, black.
	var under := []
	for p: Vector2 in crust:
		under.append(p * 1.14 + Vector2(0.0, 0.02))
	k.plate(k.dark, under, _flat(0.02), 0.03, INK)
	# Its tongues, out where it splashed, unequal.
	for c: Array in [[0.55, 1.10, 1.62, 0.20], [1.20, 1.20, 1.72, 0.26], [1.85, 1.12, 1.50, 0.16], [2.55, 0.95, 1.38, 0.14]]:
		var a := float(c[0])
		var d := Vector2(cos(a), sin(a))
		var side := d.orthogonal() * float(c[3])
		var root := d * float(c[1]) - Vector2(0.0, 0.10)
		var tip := d * float(c[2]) + d.orthogonal() * 0.12 - Vector2(0.0, 0.10)
		k.plate(k.dark, [root - side, root + side, root.lerp(tip, 0.55) + side * 0.45, tip], _flat(0.025), 0.03, INK)
	k.plate(k.pale, crust, _flat(0.05), 0.05, BONE)
	for c: Array in [[0.5, 0.20, 0.95, 0.11, 0.10], [2.4, 0.25, 0.86, 0.09, -0.12], [4.3, 0.15, 0.80, 0.12, 0.08]]:
		var d := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var side := Vector3(-d.z, 0.0, d.x)
		k.sliver(d * float(c[1]) + Vector3.UP * 0.09, d * float(c[2]) + side * float(c[4]) + Vector3.UP * 0.09, c[3], Vector3.UP, INK, side * float(c[4]))
	# The lumps, each with its shadow thrown away from the page along the crust.
	for c: Array in [[1.2, 0.46, 0.15], [3.3, 0.52, 0.12], [5.4, 0.40, 0.17]]:
		var at := Vector3(cos(c[0]) * float(c[1]), 0.12, sin(c[0]) * float(c[1]))
		var s := float(c[2])
		k.pale.gem(at, UP_TO_PAGE, s, BONE)
		k.sliver(at + Vector3(-s * 1.1, -0.02, -s * 0.6), at + Vector3(s * 1.1, -0.02, -s * 0.9), s * 0.55, Vector3.UP, INK, Vector3(0.0, 0.0, -s * 0.5))
