extends RefCounted
## The Field-Burner, cut as his intro page's portrait: a long scarecrow of a farmhand under a
## great torn straw brim, leaning into the wind; in his right fist a torch of bound straw whose
## fire streams down the wind, black with the enemy's ink up its tongues and a bone heart; in
## his left the hayfork he walks with. When he strikes he lays the fire along the stubble at the
## end of his reach as a scythe lays the corn. Right is -X. Vectors are metres from his feet,
## +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const TRIM := Knife.TRIM
const RIM := 0.10
## Strokes that go where their mark is; none is cut again for a quarter.
const AIMED := {"gather": false, "raise0": false, "raise1": false, "sweep": false, "past": false, "fling": false, "pitch": false, "pitch_past": false}
const SHOWN := ["walk0", "raise1", "sweep", "walk2", "spent0", "ward1", "cough0", "fling"]
## Timed from their own start (figure.gd), so the fire is laid on the drawing the line catches;
## the Ward's lines (field_burner.gd pose_action), his Barrage (barrage.gd TURNS) and the new
## moves (countryside.md) too.
const BLOWS := ["mark_line", "ignite", "recover", "ward_line", "ward_lit", "brands", "brands_rest", "sheaf", "sheaf_rest", "round", "round_rest"]
## Each step of a held wind-up lands with a jolt, and the last is held shaking.
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIT := Vector3(1.08, 0.9, 1.08)
const HIP := 1.95
## The Barrage's first row of brands lands this far in; the second at its end (barrage.gd).
const ROW_LANDS := 1.5

## bend: loin, chest, shoulders, neck, degrees forward; twist: the shoulders turned to his
## left. rf, lf: his ankles. right: the torch fist; torch: up the torch from it; fire: its
## flame (none: out); wind: how the flame streams. left: the fork fist; fork: toward the tines
## (none: `left` is an empty hand, `open` how open). brim: the straw brim tipped back so many
## degrees; chin: the face thrown up to the page; look: turned (more than nought to his left).
const POSES := {
	# A long stride into the wind, the torch at his shoulder streaming back, the fork a staff.
	"walk0": {"bend": [10, 14, 18, 10], "twist": -8, "rf": Vector3(-0.30, 0.20, 0.62), "lf": Vector3(0.30, 0.34, -0.52), "right": Vector3(-0.95, 2.95, 0.55), "torch": Vector3(-0.1, 0.9, -0.4), "fire": 1.2, "wind": Vector3(0.2, 0.1, -1.0), "left": Vector3(0.95, 2.40, 0.85), "fork": Vector3(0.05, 1.0, 0.1), "brim": 0, "chin": 8},
	"walk1": {"bend": [12, 16, 20, 12], "twist": -2, "bob": 0.09, "rf": Vector3(-0.30, 0.20, 0.10), "lf": Vector3(0.30, 0.52, 0.06), "right": Vector3(-0.95, 3.02, 0.45), "torch": Vector3(-0.1, 0.9, -0.45), "fire": 1.3, "wind": Vector3(0.3, 0.1, -1.0), "left": Vector3(0.95, 2.48, 0.55), "fork": Vector3(0.05, 1.0, 0.0), "brim": 4, "chin": 10},
	"walk2": {"bend": [10, 14, 18, 10], "twist": 8, "rf": Vector3(-0.30, 0.34, -0.52), "lf": Vector3(0.30, 0.20, 0.62), "right": Vector3(-0.92, 2.90, 0.70), "torch": Vector3(-0.15, 0.9, -0.35), "fire": 1.2, "wind": Vector3(0.1, 0.1, -1.0), "left": Vector3(0.95, 2.35, 0.25), "fork": Vector3(0.05, 1.0, -0.1), "brim": 0, "chin": 8},
	"walk3": {"bend": [12, 16, 20, 12], "twist": 2, "bob": 0.09, "rf": Vector3(-0.30, 0.52, 0.06), "lf": Vector3(0.30, 0.20, 0.10), "right": Vector3(-0.95, 3.02, 0.55), "torch": Vector3(-0.1, 0.9, -0.45), "fire": 1.35, "wind": Vector3(0.3, 0.15, -1.0), "left": Vector3(0.95, 2.48, 0.55), "fork": Vector3(0.05, 1.0, 0.0), "brim": 4, "chin": 10},
	"stand": {"bend": [6, 10, 14, 8], "rf": Vector3(-0.36, 0.20, 0.15), "lf": Vector3(0.36, 0.20, -0.10), "right": Vector3(-1.00, 2.75, 0.70), "torch": Vector3(-0.15, 0.95, -0.2), "fire": 0.9, "wind": Vector3(0.6, 0.1, -0.6), "left": Vector3(1.00, 2.30, 0.70), "fork": Vector3(0.05, 1.0, 0.0), "brim": 0, "chin": 10},
	# Coming in, and his taunt: the torch held up into the wind and the wind taking the fire.
	"hold0": {"bend": [0, 2, 4, 0], "twist": -10, "rf": Vector3(-0.40, 0.20, 0.25), "lf": Vector3(0.40, 0.20, -0.15), "right": Vector3(-1.10, 4.65, 0.55), "torch": Vector3(-0.2, 1.0, 0.0), "fire": 1.45, "wind": Vector3(1.4, 0.2, -0.3), "left": Vector3(1.00, 2.40, 0.75), "fork": Vector3(0.05, 1.0, 0.05), "brim": 8, "chin": 18, "look": -10},
	"hold1": {"bend": [-2, 0, 2, -2], "twist": -14, "bob": 0.05, "rf": Vector3(-0.40, 0.20, 0.25), "lf": Vector3(0.40, 0.20, -0.15), "right": Vector3(-1.05, 4.80, 0.50), "torch": Vector3(-0.25, 1.0, 0.05), "fire": 1.7, "wind": Vector3(1.7, 0.3, -0.2), "left": Vector3(1.00, 2.45, 0.75), "fork": Vector3(0.05, 1.0, 0.05), "brim": 12, "chin": 22, "look": -16},
	# The line: the torch drawn back low behind his right hip, the body turned away from it...
	"gather": {"bend": [16, 24, 30, 18], "twist": -34, "sink": 0.18, "rf": Vector3(-0.46, 0.20, -0.30), "lf": Vector3(0.40, 0.20, 0.60), "right": Vector3(-1.45, 1.05, -1.10), "torch": Vector3(-0.5, 0.2, -0.85), "fire": 1.0, "wind": Vector3(-0.6, 0.6, -0.6), "left": Vector3(0.90, 2.00, 1.15), "fork": Vector3(0.1, 1.0, 0.25), "brim": -4, "chin": 6, "look": -14},
	# ...swung out and back to his right at the end of his arm, the fire bigger, turned away from
	# the line as a mower is from the corn; then further, on his toes, the fire as big as he is,
	# held shaking. Out to his side, not overhead: from over him a raised torch is lost.
	"raise0": {"bend": [-4, -6, -6, -2], "twist": -34, "rf": Vector3(-0.46, 0.20, -0.25), "lf": Vector3(0.42, 0.26, 0.60), "right": Vector3(-2.00, 3.35, -0.75), "torch": Vector3(-0.65, 0.6, -0.45), "fire": 1.5, "wind": Vector3(-0.4, 0.5, -0.6), "left": Vector3(1.10, 2.75, 1.25), "fork": Vector3(0.15, 1.0, 0.3), "brim": 8, "chin": 16, "look": -10},
	"raise1": {"bend": [-10, -12, -12, -6], "twist": -48, "bob": 0.14, "rf": Vector3(-0.48, 0.36, -0.30), "lf": Vector3(0.44, 0.34, 0.66), "right": Vector3(-2.35, 3.70, -1.30), "torch": Vector3(-0.7, 0.55, -0.55), "fire": 2.1, "wind": Vector3(-0.5, 0.6, -0.7), "left": Vector3(1.20, 2.95, 1.30), "fork": Vector3(0.15, 1.0, 0.3), "brim": 14, "chin": 22, "look": -16},
	# Laid: the whole of him thrown over after the torch, swept along the stubble at the end of
	# his reach, the fire flat along the ground before him as long as he is tall; the brim flies.
	"sweep": {"bend": [30, 44, 50, 34], "twist": 30, "sink": 0.30, "rf": Vector3(-0.48, 0.30, -0.70), "lf": Vector3(0.46, 0.20, 0.95), "right": Vector3(0.15, 0.85, 3.05), "torch": Vector3(0.75, -0.05, 0.65), "fire": 2.3, "wind": Vector3(1.6, -0.6, 0.9), "left": Vector3(1.25, 2.10, 0.10), "open": 0.9, "brim": 34, "chin": 12, "look": 10},
	"past": {"bend": [36, 48, 52, 38], "twist": 46, "sink": 0.34, "rf": Vector3(-0.48, 0.40, -0.75), "lf": Vector3(0.46, 0.20, 0.95), "right": Vector3(1.35, 0.95, 2.20), "torch": Vector3(0.9, 0.05, 0.1), "fire": 1.6, "wind": Vector3(1.2, 0.2, 0.6), "left": Vector3(1.35, 2.00, -0.30), "open": 0.8, "brim": 22, "chin": 16, "look": 14},
	"back": {"bend": [16, 24, 28, 16], "twist": 12, "sink": 0.10, "rf": Vector3(-0.40, 0.20, -0.20), "lf": Vector3(0.40, 0.20, 0.40), "right": Vector3(-0.30, 1.75, 1.60), "torch": Vector3(0.4, 0.6, 0.4), "fire": 1.15, "wind": Vector3(0.8, 0.4, -0.4), "left": Vector3(1.05, 2.20, 0.70), "fork": Vector3(0.05, 1.0, 0.05), "brim": 6, "chin": 10, "look": 4},
	# The cost: bent over the planted fork, coughing in his own smoke, the torch hung low.
	# The cough: doubled over the fork, the hat knocked off his head by it and hanging down his
	# back on its cord, so that from over him the stooped man shows, straw out of his crown and
	# his smoke coughed out to the side (the owner's eye: it read as a rocking hat).
	"cough0": {"bend": [30, 44, 52, 46], "sink": 0.22, "rf": Vector3(-0.38, 0.20, 0.30), "lf": Vector3(0.38, 0.20, -0.10), "right": Vector3(-0.95, 1.05, 1.10), "torch": Vector3(-0.3, -0.2, 0.9), "fire": 0.6, "wind": Vector3(0.4, 0.6, -0.2), "left": Vector3(0.70, 2.05, 1.55), "fork": Vector3(0.0, 1.0, 0.15), "brim": -6, "chin": 2, "roll": 22, "slide": Vector3(0.0, -0.55, -0.75), "tip": -75, "cough": 0.0},
	"cough1": {"bend": [36, 52, 60, 54], "sink": 0.28, "rf": Vector3(-0.38, 0.20, 0.30), "lf": Vector3(0.38, 0.20, -0.10), "right": Vector3(-0.92, 0.90, 1.20), "torch": Vector3(-0.3, -0.25, 0.9), "fire": 0.5, "wind": Vector3(0.3, 0.6, -0.2), "left": Vector3(0.68, 1.95, 1.60), "fork": Vector3(0.0, 1.0, 0.15), "brim": -10, "chin": -4, "roll": -14, "slide": Vector3(0.15, -0.65, -0.70), "tip": -85, "cough": 1.0},
	# The Barrage: the torch thrust straight up and the brands flung off it into the wind; then
	# held high, watching them fall.
	"fling": {"bend": [-16, -22, -20, -14], "twist": -8, "bob": 0.14, "rf": Vector3(-0.46, 0.30, 0.10), "lf": Vector3(0.44, 0.22, -0.05), "right": Vector3(-0.55, 5.35, 0.45), "torch": Vector3(0.0, 1.0, 0.15), "fire": 1.3, "wind": Vector3(0.5, 1.2, 0.2), "left": Vector3(1.35, 3.30, 0.90), "open": 1.0, "brim": 24, "chin": 30, "sparks": Vector3(0.3, 1.0, 0.2)},
	"watch0": {"bend": [-6, -10, -10, -12], "twist": -10, "rf": Vector3(-0.42, 0.20, 0.20), "lf": Vector3(0.42, 0.20, -0.10), "right": Vector3(-1.05, 4.55, 0.35), "torch": Vector3(-0.15, 1.0, 0.0), "fire": 1.2, "wind": Vector3(1.2, 0.3, -0.4), "left": Vector3(1.00, 2.40, 0.80), "fork": Vector3(0.05, 1.0, 0.05), "brim": 14, "chin": 26},
	"watch1": {"bend": [-8, -12, -12, -14], "twist": -14, "bob": 0.05, "rf": Vector3(-0.42, 0.20, 0.20), "lf": Vector3(0.42, 0.20, -0.10), "right": Vector3(-1.00, 4.65, 0.30), "torch": Vector3(-0.2, 1.0, 0.05), "fire": 1.35, "wind": Vector3(1.4, 0.4, -0.3), "left": Vector3(1.00, 2.45, 0.80), "fork": Vector3(0.05, 1.0, 0.05), "brim": 18, "chin": 30},
	# Pitch the Sheaf: stooped, a sheaf speared on the tines off the stubble and his torch put
	# to it; the fork swung back low to his left, the sheaf 1.6 times and burning; then up and
	# out over his brim on his toes, 2.0 and blazing, held shaking (two drawings boil).
	"sheaf0": {"bend": [26, 36, 40, 24], "twist": 12, "sink": 0.28, "rf": Vector3(-0.46, 0.20, -0.25), "lf": Vector3(0.44, 0.20, 0.60), "right": Vector3(-0.15, 1.55, 1.75), "torch": Vector3(0.65, -0.25, 0.7), "fire": 1.0, "wind": Vector3(0.2, 0.7, -0.2), "left": Vector3(0.95, 1.50, 1.30), "fork": Vector3(0.12, -0.30, 1.0), "sheaf": 1.2, "sfire": 0.6, "brim": 0, "chin": 8, "look": -8},
	"sheaf1": {"bend": [6, 10, 12, 6], "twist": 44, "sink": 0.16, "rf": Vector3(-0.46, 0.20, 0.60), "lf": Vector3(0.46, 0.20, -0.40), "right": Vector3(-1.55, 2.55, 1.10), "torch": Vector3(-0.45, 0.8, 0.5), "fire": 1.2, "wind": Vector3(0.4, 0.4, -0.6), "left": Vector3(1.55, 1.30, -0.70), "fork": Vector3(0.45, 0.30, -1.0), "sheaf": 1.6, "sfire": 1.3, "swind": Vector3(0.6, 0.5, 0.4), "brim": 6, "chin": 14, "look": -34},
	"sheaf2": {"bend": [-12, -16, -14, -6], "twist": 34, "bob": 0.12, "rf": Vector3(-0.48, 0.34, 0.65), "lf": Vector3(0.46, 0.30, -0.45), "right": Vector3(-1.85, 2.35, 1.45), "torch": Vector3(-0.35, 0.65, 0.65), "fire": 1.0, "wind": Vector3(0.4, 0.4, -0.6), "left": Vector3(1.65, 3.45, -0.45), "fork": Vector3(0.65, 0.62, -0.45), "sheaf": 2.0, "sfire": 2.0, "swind": Vector3(0.7, 0.5, 0.5), "brim": 18, "chin": 22, "look": -26},
	"sheaf2b": {"bend": [-14, -18, -16, -8], "twist": 38, "bob": 0.15, "rf": Vector3(-0.48, 0.38, 0.65), "lf": Vector3(0.46, 0.32, -0.45), "right": Vector3(-1.90, 2.30, 1.50), "torch": Vector3(-0.35, 0.65, 0.65), "fire": 1.1, "wind": Vector3(0.5, 0.4, -0.5), "left": Vector3(1.75, 3.55, -0.55), "fork": Vector3(0.65, 0.60, -0.50), "sheaf": 2.05, "sfire": 2.25, "swind": Vector3(0.9, 0.4, 0.3), "brim": 20, "chin": 24, "look": -28},
	# Pitched: thrown over after it, the fork flung out at the line with the tines up, the
	# sheaf gone off them (the token) and its sparks after it; past, the tines in the stubble;
	# back, the fork planted, watching it fall.
	"pitch": {"bend": [30, 42, 46, 26], "twist": -30, "sink": 0.26, "rf": Vector3(-0.46, 0.44, -0.75), "lf": Vector3(0.46, 0.20, 1.00), "right": Vector3(-1.70, 2.55, -1.35), "torch": Vector3(-0.45, 0.5, -0.7), "fire": 1.4, "wind": Vector3(0.3, 0.3, -0.7), "left": Vector3(0.85, 2.65, 2.35), "fork": Vector3(0.0, 0.45, 1.0), "embers": Vector3(0.0, 0.45, 1.0), "brim": 30, "chin": 16},
	"pitch_past": {"bend": [38, 50, 54, 34], "twist": -44, "sink": 0.34, "rf": Vector3(-0.46, 0.48, -0.85), "lf": Vector3(0.46, 0.20, 1.05), "right": Vector3(-1.55, 2.20, -1.05), "torch": Vector3(-0.45, 0.6, -0.5), "fire": 1.2, "wind": Vector3(0.3, 0.4, -0.6), "left": Vector3(0.35, 1.25, 2.45), "fork": Vector3(-0.25, -0.32, 1.0), "brim": 22, "chin": 20},
	"pitch_back": {"bend": [12, 18, 22, 8], "twist": -10, "sink": 0.10, "rf": Vector3(-0.42, 0.20, -0.15), "lf": Vector3(0.42, 0.20, 0.55), "right": Vector3(-1.05, 2.60, 0.65), "torch": Vector3(-0.15, 0.9, -0.3), "fire": 1.0, "wind": Vector3(0.6, 0.3, -0.5), "left": Vector3(0.90, 2.25, 1.35), "fork": Vector3(0.05, 1.0, 0.1), "brim": 12, "chin": 26},
	# The Burning Round: crouched, the torch drawn back low across his body to his left hip,
	# the fork planted out to his left to swing round; further, lower, the fire 2.1, shaking...
	"round0": {"bend": [26, 34, 36, 20], "twist": 40, "sink": 0.38, "rf": Vector3(-0.54, 0.20, 0.50), "lf": Vector3(0.52, 0.20, -0.25), "right": Vector3(1.20, 1.10, -0.40), "torch": Vector3(0.6, 0.15, -0.8), "fire": 1.6, "wind": Vector3(0.3, 0.5, -0.5), "left": Vector3(1.45, 2.00, 0.95), "fork": Vector3(0.15, 1.0, 0.15), "brim": 0, "chin": 10, "look": -34},
	"round1": {"bend": [30, 38, 40, 22], "twist": 54, "sink": 0.48, "rf": Vector3(-0.56, 0.20, 0.55), "lf": Vector3(0.54, 0.20, -0.35), "right": Vector3(1.55, 0.85, -0.95), "torch": Vector3(0.5, 0.1, -0.9), "fire": 2.1, "wind": Vector3(0.3, 0.6, -0.4), "left": Vector3(1.50, 1.90, 1.00), "fork": Vector3(0.15, 1.0, 0.15), "brim": -2, "chin": 12, "look": -46},
	"round1b": {"bend": [32, 40, 42, 24], "twist": 56, "sink": 0.50, "rf": Vector3(-0.56, 0.20, 0.55), "lf": Vector3(0.54, 0.20, -0.35), "right": Vector3(1.60, 0.82, -1.00), "torch": Vector3(0.5, 0.1, -0.9), "fire": 2.25, "wind": Vector3(0.1, 0.7, -0.5), "left": Vector3(1.50, 1.88, 1.00), "fork": Vector3(0.15, 1.0, 0.15), "brim": -4, "chin": 12, "look": -48},
	# ...swung round at arm's length on the drawing the ring bites, the fire laid flat along it
	# and the brim flying; round behind him, the other foot off; unwinding.
	"round_hit": {"bend": [20, 26, 28, 14], "twist": -46, "sway": [-6, -8, -6, 0], "sink": 0.26, "rf": Vector3(-0.50, 0.46, -0.30), "lf": Vector3(0.50, 0.20, 0.30), "right": Vector3(-2.65, 1.00, 0.95), "torch": Vector3(-0.85, -0.12, 0.5), "fire": 2.4, "wind": Vector3(0.9, -0.55, 1.4), "left": Vector3(1.60, 2.60, -0.60), "fork": Vector3(0.6, 0.6, -0.5), "brim": 28, "chin": 12, "look": -16},
	"round_past": {"bend": [22, 28, 30, 16], "twist": -76, "sink": 0.30, "rf": Vector3(-0.50, 0.20, -0.30), "lf": Vector3(0.50, 0.44, 0.35), "right": Vector3(-2.20, 1.10, -1.90), "torch": Vector3(-0.55, -0.1, -0.85), "fire": 1.9, "wind": Vector3(-1.2, -0.5, 0.7), "left": Vector3(1.25, 2.85, 1.20), "fork": Vector3(0.4, 0.7, 0.6), "brim": 18, "chin": 10, "look": 40},
	"round_back": {"bend": [16, 22, 26, 14], "twist": -20, "sink": 0.15, "rf": Vector3(-0.42, 0.20, 0.10), "lf": Vector3(0.42, 0.20, 0.30), "right": Vector3(-1.30, 1.90, 0.45), "torch": Vector3(-0.4, 0.6, 0.6), "fire": 1.1, "wind": Vector3(0.6, 0.4, -0.4), "left": Vector3(0.95, 2.20, 0.90), "fork": Vector3(0.05, 1.0, 0.1), "brim": 8, "chin": 10, "look": 6},
	# The cost: his torch sleeve caught; the fork stood in the stubble, the torch held off at
	# arm's length, the free hand raised and slapping the sleeve out, the hat knocked down his
	# back as in the cough so that the man shows.
	"beat0": {"bend": [18, 26, 30, 22], "twist": -22, "sink": 0.15, "rf": Vector3(-0.42, 0.20, 0.25), "lf": Vector3(0.42, 0.20, -0.10), "right": Vector3(-1.55, 1.55, 1.10), "torch": Vector3(-0.6, -0.25, 0.7), "fire": 0.6, "wind": Vector3(0.3, 0.6, -0.2), "left": Vector3(-0.65, 2.95, 1.35), "open": 1.0, "planted": [Vector3(1.15, 2.0, 0.55), Vector3(0.12, 1.0, 0.05)], "smoulder": true, "puff": 0.0, "brim": -2, "chin": -4, "look": -28, "roll": 18, "slide": Vector3(0.1, -0.55, -0.75), "tip": -75},
	"beat1": {"bend": [26, 36, 42, 30], "twist": -28, "sink": 0.24, "rf": Vector3(-0.42, 0.20, 0.25), "lf": Vector3(0.42, 0.20, -0.10), "right": Vector3(-1.45, 1.40, 1.20), "torch": Vector3(-0.6, -0.25, 0.7), "fire": 0.5, "wind": Vector3(0.3, 0.6, -0.2), "left": Vector3(-1.05, 1.75, 1.30), "open": 0.9, "planted": [Vector3(1.15, 2.0, 0.55), Vector3(0.12, 1.0, 0.05)], "smoulder": true, "puff": 1.0, "brim": -6, "chin": -10, "look": -32, "roll": -10, "slide": Vector3(0.15, -0.6, -0.7), "tip": -82},
	# His Ward: by his stacks, the fork driven in, the torch held out over the stubble.
	"ward0": {"bend": [4, 8, 10, 4], "twist": -16, "rf": Vector3(-0.44, 0.20, 0.25), "lf": Vector3(0.44, 0.20, -0.10), "right": Vector3(-1.75, 3.55, 0.90), "torch": Vector3(-0.8, 0.55, 0.2), "fire": 1.25, "wind": Vector3(1.2, 0.3, -0.4), "left": Vector3(0.95, 2.20, 0.80), "fork": Vector3(0.0, 1.0, 0.05), "brim": 6, "chin": 14, "look": -12},
	"ward1": {"bend": [2, 6, 8, 2], "twist": -20, "bob": 0.05, "rf": Vector3(-0.44, 0.20, 0.25), "lf": Vector3(0.44, 0.20, -0.10), "right": Vector3(-1.85, 3.70, 0.80), "torch": Vector3(-0.85, 0.55, 0.15), "fire": 1.45, "wind": Vector3(1.5, 0.4, -0.3), "left": Vector3(0.95, 2.25, 0.80), "fork": Vector3(0.0, 1.0, 0.05), "brim": 8, "chin": 16, "look": -16},
	# Spent: on one knee, the torch guttering on the stubble, the fork across his knee.
	"spent0": {"kneel": true, "bend": [24, 36, 44, 40], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.55, 0.55), "right": Vector3(-1.05, 0.55, 1.20), "torch": Vector3(-0.4, -0.3, 0.85), "fire": 0.45, "wind": Vector3(0.3, 0.6, 0.0), "left": Vector3(0.80, 1.05, 1.10), "fork": Vector3(-1.0, 0.1, 0.2), "brim": -8, "chin": 4, "roll": 16},
	"spent1": {"kneel": true, "bend": [28, 40, 50, 46], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.55, 0.55), "right": Vector3(-1.05, 0.50, 1.22), "torch": Vector3(-0.4, -0.3, 0.85), "fire": 0.35, "wind": Vector3(0.2, 0.6, 0.0), "left": Vector3(0.80, 1.00, 1.12), "fork": Vector3(-1.0, 0.1, 0.2), "brim": -12, "chin": 0, "roll": 24},
	"flinch": {"bend": [-14, -10, -6, -10], "twist": 18, "rf": Vector3(-0.40, 0.20, 0.40), "lf": Vector3(0.40, 0.34, -0.30), "right": Vector3(-1.45, 3.60, -0.10), "torch": Vector3(-0.5, 0.8, -0.3), "fire": 0.8, "wind": Vector3(0.6, 0.5, -0.5), "left": Vector3(1.30, 3.20, 0.30), "fork": Vector3(0.2, 1.0, -0.2), "brim": 22, "chin": 24},
	# He is struck back, the torch and the brim fly; to his knees; on his face, the brim rolled off.
	"fall0": {"bend": [-20, -14, -8, -12], "twist": 16, "rf": Vector3(-0.40, 0.20, 0.50), "lf": Vector3(0.40, 0.42, 0.20), "right": Vector3(-1.60, 3.80, -0.20), "left": Vector3(1.55, 3.60, 0.10), "open": 1.0, "brim": 40, "chin": 28, "lie": [Vector3(-2.30, 1.20, -0.60), Vector3(-0.6, 0.5, -0.6), 0.6]},
	"kneel": {"kneel": true, "bend": [6, 16, 24, 20], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.05, 1.40, 0.60), "left": Vector3(1.05, 1.45, 0.50), "open": 0.6, "brim": 18, "chin": 16, "lie": [Vector3(-2.40, 0.12, 0.30), Vector3(1.0, 0.0, 0.4), 0.45]},
	"collapse": {"kneel": true, "bend": [54, 66, 74, 70], "sink": 0.30, "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.10, 0.25, 1.85), "left": Vector3(1.05, 0.25, 1.95), "open": 0.5, "brim": 0, "chin": 10, "lie": [Vector3(-2.40, 0.12, 0.30), Vector3(1.0, 0.0, 0.4), 0.3], "hat": [Vector3(1.70, 0.10, 1.40), 0.4]},
	"fallen": {"kneel": true, "bend": [80, 88, 90, 88], "sink": 0.58, "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.40, 0.12, -0.85), "right": Vector3(-1.25, 0.20, 2.10), "left": Vector3(1.20, 0.20, 2.20), "open": 0.3, "brim": 0, "chin": 0, "lie": [Vector3(-2.40, 0.12, 0.30), Vector3(1.0, 0.0, 0.4), 0.0], "hat": [Vector3(2.10, 0.08, 1.10), 0.2]},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in":
			# Three drawings a step, the heel down with a bump; standing, the passing one.
			var i := posmod(beat / 3, 4) if stride > 0.12 else 1
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 and stride > 0.12 else Vector3.ONE]
		"entrance":
			# He holds the torch up and the wind takes the fire, as on his page.
			if t < 0.14:
				return ["stand", 0.0, 0.6]
			if t < 0.3:
				return ["gather", 0.0, 0.6]
			if t < 0.36:
				return ["raise0", 0.0, 0.6, 0.0, 0.0, JOLT]
			if t < 0.9:
				return ["hold0" if beat % 6 < 3 else "hold1", 0.0, 0.5]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["hold0" if beat % 4 < 2 else "hold1", 0.0, 0.7, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
		"rage":
			if t < 0.25:
				return ["raise0", 0.0, 0.8, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			return ["raise1", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"brands":
			return _fling(t, since, beat)
		"mark_line", "ward_line":
			return _wind(t, since)
		"sheaf":
			return _sheaf(t, since)
		"round":
			return _round(t, since)
		"round_rest":
			return _round_rest(t, since)
		"ignite", "ward_lit":
			return _laid(since)
		"sheaf_rest":
			# He watches it burn down his line on the fork, then the cost takes him.
			if n < 4:
				return ["pitch_back", 0.0, 0.8]
			if _left(t, since) < 0.17:
				return ["back", 0.0, 0.6]
			return ["cough%d" % posmod(n / 5, 2), 0.0, 0.5, 0.0, 0.0, Vector3(1.04, 0.94, 1.04) if n == 4 else Vector3.ONE]
		"recover", "brands_rest":
			# The cost, open: winded on the fork in his own smoke; up again at the last.
			if n < 1:
				return ["back", 0.0, 0.8]
			var left := _left(t, since)
			if left < 0.17:
				return ["back", 0.0, 0.6]
			return ["cough%d" % posmod((n - 1) / 5, 2), 0.0, 0.5, 0.0, 0.0, Vector3(1.04, 0.94, 1.04) if n == 1 else Vector3.ONE]
		"ward":
			return ["ward%d" % posmod(beat / 5, 2), 0.0, 0.5]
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


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The line's tell (`mark_line`, 1.10 s; 0.90 s in a Ward): the torch drawn back low, then up
## into the wind in two steps that each land with a jolt, the fire growing, the last held
## shaking until the line catches. It opens on the gather (its first drawing reads no `_left`).
static func _wind(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["gather", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.42:
		return ["raise1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.34 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if left < 0.66:
		return ["raise0", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.58 else Vector3.ONE]
	return ["gather", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 3 == 0 else Vector3.ONE]


## Pitch the Sheaf (`sheaf`, 1.6 s; the sheaf leaves the tines at half of it, the drawing on
## then carrying `left` and `fork` for field_burner.gd's release): speared and lit, swung back
## low to his left, raised up and out blazing and held shaking, then pitched, the tines driven
## past into the stubble, and back up on the fork to watch it land.
static func _sheaf(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["sheaf0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var whole := since + _left(t, since)
	var thrown := floori(whole * 6.0 + 0.0001)
	if n >= thrown:
		var after := n - thrown
		if after < 2:
			return ["pitch", 0.0, 1.0, 0.0, 0.0, HIT if after == 0 else Vector3.ONE]
		if after < 5:
			return ["pitch_past", 0.0, 1.0]
		return ["pitch_back", 0.0, 0.8]
	if n * 3 < thrown:
		return ["sheaf0", 0.0, 1.0]
	if n * 3 < thrown * 2:
		return ["sheaf1", 0.0, 1.0, 0.0, 0.0, JOLT if (n - 1) * 3 < thrown else Vector3.ONE]
	var first := (n - 1) * 3 < thrown * 2
	return ["sheaf2" if n % 2 == 0 or first else "sheaf2b", 0.0, 1.0, 0.0, 0.0, JOLT if first else (SHAKE if n % 2 == 1 else Vector3.ONE)]


## The Burning Round's tell (`round`, 1.5 s; the ring bites as it ends): crouched, the torch
## drawn back low across him to his left hip, then further and lower, the fire growing, held
## shaking for the last 0.42 s.
static func _round(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["round0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left >= 0.75:
		return ["round0", 0.0, 1.0]
	if left >= 0.42:
		return ["round1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.67 else Vector3.ONE]
	return ["round1b" if n % 2 == 0 else "round1", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 2 == 0 else Vector3.ONE]


## The Round's cost (`round_rest`, 1.3 s; the ring has bitten as it begins): swung round at
## arm's length on the first drawing, round behind him, unwinding, then the sleeve that caught
## beaten out against the fork stood in the stubble; up again at the last.
static func _round_rest(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["round_hit", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 4:
		return ["round_past", 0.0, 1.0]
	if n < 6:
		return ["round_back", 0.0, 0.8]
	if _left(t, since) < 0.17:
		return ["back", 0.0, 0.6]
	return ["beat%d" % posmod((n - 6) / 2, 2), 0.0, 0.6, 0.0, 0.0, SHAKE if n % 2 == 0 else Vector3.ONE]


## The fire laid (`ignite`, 0.45 s; the line catches as it begins): swept along the stubble on
## the first drawing, past it, and back.
static func _laid(since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["sweep", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 4:
		return ["past", 0.0, 1.0]
	return ["back", 0.0, 0.8]


## The Barrage (`brands`, 2.45 s): the brands are in the sky from its start (barrage.gd),
## so the torch is up and flinging on the second drawing; the second row is flung as it is
## shown (0.95 s); between, held high watching them fall, a jolt as each row lands.
static func _fling(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	if n == 1:
		return ["raise1", 0.0, 1.0, 0.0, 0.0, JOLT]
	if n < 4:
		return ["fling", 0.0, 1.0, 0.0, 0.0, HIT if n == 2 else Vector3.ONE]
	if since > 0.95 and since < 0.95 + 2.0 / 12.0:
		return ["fling", 0.0, 1.0, 0.0, 0.0, HIT if since < 0.95 + 1.0 / 12.0 else Vector3.ONE]
	var left := _left(t, since)
	var row := absf(since - ROW_LANDS) < 1.0 / 24.0 or left < 0.042
	return ["watch%d" % posmod(beat / 4, 2), 0.0, 0.8, 0.0, 0.0, JOLT if row else Vector3.ONE]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (1.0 if kneel else HIP) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.50, 0.66, 0.50, 0.26], p.bend, p.get("sway", []))
	_legs(k, p, hip, kneel)
	var hem := hip + Vector3(0, -0.78 if not kneel else -0.62, -0.06)
	var h := Knife.Hide.new([hem, hem.lerp(hip, 0.5)] + pts,
		[Vector2(0.88, 0.70), Vector2(0.70, 0.56), Vector2(0.60, 0.50), Vector2(0.66, 0.52), Vector2(0.80, 0.56), Vector2(0.90, 0.60), Vector2(0.36, 0.34)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float: return 1.0 + clampf(1.0 - u / 1.4, 0.0, 1.0) * (0.10 * cos(a * 5.0 + 0.7) + 0.05 * cos(a * 3.0 + u * 2.0)))
	k.skin(k.dark, h, 14, INK)
	# The smock's skirts in long torn strips, blown back and down the wind.
	var blow := Vector3(0.25, -1.0, -0.55).normalized()
	k.rags(k.dark, h, 0.04, [[0.1, 0.26, 0.30], [-0.7, 0.22, 0.52], [0.9, 0.30, 0.22], [-1.5, 0.26, 0.40], [1.8, 0.24, 0.62], [2.6, 0.30, 0.75], [3.3, 0.22, 0.95], [4.0, 0.28, 0.58], [4.8, 0.24, 0.70], [5.5, 0.30, 0.44]], INK, 0.3, blow)
	# The light: down his lit side and along his shoulder; a seam down the back.
	for c: Array in [[4.3, 0.95, 2.2, 0.7, 0.10], [5.2, 0.55, 4.2, 1.3, 0.07], [3.7, -1.05, 2.0, -0.85, 0.06], [4.5, PI - 0.2, 2.6, PI - 0.05, 0.08], [1.6, 0.4, 0.3, 0.5, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_belt(k, h)
	_head(k, h, pts, p)
	_arms(k, h, p)
	if p.has("sparks"):
		# Brands flung off the torch, flying on up into the wind.
		var way: Vector3 = (p.sparks as Vector3).normalized()
		var top: Vector3 = (p.right as Vector3) + (p.torch as Vector3).normalized() * 1.6
		for c: Array in [[0.6, 0.25, 0.13], [1.2, -0.35, 0.10], [1.9, 0.1, 0.08], [2.5, 0.55, 0.06]]:
			var at := top + way * float(c[0]) + Vector3.RIGHT * float(c[1])
			k.sliver(at - way * 0.42, at, float(c[2]), Vector3.BACK, TRIM)
	if p.has("embers"):
		# Sparks thrown on off the tines after the sheaf that left them.
		var way: Vector3 = (p.embers as Vector3).normalized()
		var tines: Vector3 = (p.left as Vector3) + (p.fork as Vector3).normalized() * 2.1
		for c: Array in [[0.5, 0.3, 0.12], [1.1, -0.25, 0.10], [1.7, 0.45, 0.08], [2.3, -0.1, 0.06]]:
			var at := tines + way * float(c[0]) + Vector3.UP * float(c[1])
			k.sliver(at - way * 0.46, at, float(c[2]), Vector3(0, 0.59, 0.81), TRIM)
	if p.has("planted"):
		# The fork stood in the stubble, his hand off it.
		var planted: Array = p.planted
		fork(k, planted[0], (planted[1] as Vector3).normalized())
	if p.has("smoulder"):
		# His torch arm's sleeve caught: a lick of his fire at the cuff and its smoke going up.
		var cuff: Vector3 = (p.right as Vector3).lerp(h.at(5.0, -PI * 0.5), 0.3)
		flame(k, cuff + Vector3.UP * 0.08, 0.62, Vector3(0.3, 0.4, -0.3))
		smoke(k, cuff + Vector3(0.1, 0.75, -0.1), 0.9, float(p.get("puff", 0.0)))
	if p.has("lie"):
		# The torch flung down, still burning a little.
		var lie: Array = p.lie
		var way: Vector3 = (lie[1] as Vector3).normalized()
		torch(k, lie[0], way, float(lie[2]), Vector3(0.4, 0.6, 0.0))
	if p.has("hat"):
		var hat: Array = p.hat
		_brim(k, hat[0], Basis(Vector3.RIGHT, float(hat[1])), 0.0)
	return k


## Long legs in black breeches and wrapped boots; a kneeling shin lies flat behind him.
static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = p.get("rf" if s == 0 else "lf", Vector3(side * 0.34, 0.2, 0.0))
		var hj := hip + Vector3(side * 0.24, -0.08, 0.0)
		var bend := Vector3(0, (0.6 if kneel else -0.12), 1.0)
		var knee := k.limb(k.dark, hj, ankle, Vector2(1.04, 1.0), bend, [0.24, 0.21, 0.18, 0.17, 0.16], INK, 6)
		var fwd := Vector3(side * 0.12, 0.0, 1.0).normalized()
		var toe: Vector3
		if kneel and ankle.z < 0.0:
			toe = ankle + Vector3(0, -0.06, -0.36)
		elif ankle.y > 0.28:
			toe = ankle + fwd * 0.34 + Vector3.DOWN * minf(0.24, ankle.y - 0.06)
		else:
			toe = Vector3(ankle.x, 0.08, ankle.z) + fwd * 0.50
		k.dark.tube([ankle - fwd * 0.12 + Vector3.DOWN * 0.08, ankle + fwd * 0.10, toe], [0.15, 0.17, 0.10], INK, 6)
		# The wrappings round the shin, lit.
		k.sliver(knee.lerp(ankle, 0.5) + fwd * 0.17 + Vector3.LEFT * side * 0.06, knee.lerp(ankle, 0.72) + fwd * 0.17 + Vector3.RIGHT * side * 0.04, 0.05, fwd, BONE)


## A rope for a belt, knotted at his left hip with its ends hanging.
static func _belt(k: Knife, h: Knife.Hide) -> void:
	var rope := []
	for i in 13:
		rope.append(h.at(1.02 + 0.08 * sin(i * 0.9), TAU * i / 12.0, 0.04))
	k.pale.tube(rope, Knife.taper(0.06, 0.06, 13), LINEN, 5)
	var knot := h.at(1.05, 0.9, 0.08)
	k.pale.tube([knot - Vector3.UP * 0.04, knot + Vector3.UP * 0.06], [0.10, 0.09], LINEN, 6)
	k.tail(k.pale, knot, Vector3(0.35, -0.7, 0.35), 0.62, 0.25, LINEN, 0.05)
	k.tail(k.pale, knot + Vector3(0.05, 0, 0), Vector3(0.15, -0.8, 0.55), 0.48, -0.2, LINEN, 0.045)


## His head sunk under the great brim, a rag over his mouth against the smoke, two slits.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var neck: Vector3 = pts[-1]
	var bend: Array = p.bend
	var b := Basis(Vector3.UP, deg_to_rad(float(p.get("twist", 0.0)) + float(p.get("look", 0.0)))) * Basis(Vector3.RIGHT, deg_to_rad(float(bend[3]) * 0.7 + float(bend[2]) * 0.3 - float(p.get("chin", 0.0))))
	var at := neck + b.y * 0.30 + b.z * 0.10
	k.dark.tube([at - b.y * 0.30, at + b.z * 0.05, at + b.y * 0.26], [0.30, 0.40, 0.33], INK, 10)
	# The rag over his mouth and nose, tied behind, pale.
	var rag := [at - b.x * 0.36 - b.y * 0.08 + b.z * 0.10, at - b.x * 0.18 - b.y * 0.16 + b.z * 0.34, at + b.x * 0.10 - b.y * 0.18 + b.z * 0.38, at + b.x * 0.34 - b.y * 0.10 + b.z * 0.16]
	k.strap(k.pale, rag, [0.06, 0.13, 0.12, 0.05], 0.06, b.z, LINEN)
	k.tail(k.pale, at + b.x * 0.30 - b.z * 0.22, -b.z * 0.6 + Vector3(0.2, -0.3, 0), 0.42, 0.3, LINEN, 0.045)
	# Two slits looking out between the brim and the rag.
	k.slits(at + b.z * 0.36 + b.y * 0.04, b.z, b.x, 0.08, 0.15, BONE, 0.3)
	if p.has("cough"):
		# His own smoke coughed out through the rag.
		smoke(k, at + b.z * 0.55 - b.y * 0.05, 0.8, float(p.cough))
	# The brim is the picture from over his head: it keeps its face to the page whatever his
	# chin does, tipped a little down before him; in a blow its front lifts in the wind.
	var hat := Basis(Vector3.UP, deg_to_rad(float(p.get("twist", 0.0)) + float(p.get("look", 0.0)))) * Basis(Vector3.RIGHT, deg_to_rad(10.0 + float(bend[3]) * 0.8)) * Basis(Vector3.BACK, deg_to_rad(float(p.get("roll", 0.0))))
	# Knocked off his head (`slide`, in the head's own frame) and hanging by its cord, tipped
	# (`tip`, degrees) so that from over him the man shows and not only his hat.
	var slide: Vector3 = p.get("slide", Vector3.ZERO)
	if p.has("tip"):
		hat = hat * Basis(Vector3.RIGHT, deg_to_rad(float(p.tip)))
	_brim(k, at + b.y * 0.24 + b * slide, hat, deg_to_rad(float(p.get("brim", 0.0))))
	if slide.length_squared() > 0.01:
		# The cord it hangs by, from his throat to the crown.
		var crown := at + b.y * 0.24 + b * slide
		k.dark.tube([at - b.y * 0.12 + b.z * 0.2, (at - b.y * 0.12 + b.z * 0.2).lerp(crown, 0.5) - Vector3.UP * 0.15, crown], [0.03, 0.03, 0.03], INK, 4)
		# Bare-headed, the stuffing of him shows: straw out of his crown.
		for c: Array in [[-0.9, 0.42, 0.07], [-0.3, 0.55, 0.06], [0.35, 0.48, 0.07], [0.95, 0.36, 0.055], [2.6, 0.40, 0.06]]:
			var out := (b.y * 0.8 + b.x * sin(float(c[0])) * 0.7 - b.z * cos(float(c[0])) * 0.35).normalized()
			k.sliver(at + b.y * 0.16 + out * 0.08, at + b.y * 0.16 + out * float(c[1]), float(c[2]), b.z + b.y * 0.5)


## The great straw brim, torn by the wind, wider than his shoulders: a black disc with a bitten
## edge, the straw standing out of it in a few bone strands, and its band in the enemy's ink.
static func _brim(k: Knife, at: Vector3, b: Basis, lift: float) -> void:
	var radii := [1.10, 1.02, 1.14, 0.96, 1.29, 0.95, 1.23, 1.31, 1.02, 1.16, 1.04, 1.13, 0.97, 1.12, 1.26, 1.04, 1.28, 0.94, 1.26, 1.32, 1.01, 1.12]
	var rim := []
	for i in radii.size():
		var a := TAU * i / radii.size()
		# The front of the brim lifts in the wind as he strikes.
		var up := 0.11 * sin(3.0 * a) - 0.12 + lift * 0.9 * maxf(0.0, cos(a))
		rim.append(at + b * Vector3(sin(a) * float(radii[i]) * 1.30, up, cos(a) * float(radii[i]) * 1.12))
	var crown := at + b.y * 0.36
	for i in rim.size():
		var j := (i + 1) % rim.size()
		var v: Vector3 = rim[i]
		var w: Vector3 = rim[j]
		k.dark.tri(crown, v, w, INK, at)
		k.dark.tri(at, v - b.y * 0.08, w - b.y * 0.08, INK, crown)
		k.dark.quad(v, w, w - b.y * 0.08, v - b.y * 0.08, INK, at)
		# Straw at the torn corners, never all round.
		if i in [2, 4, 7, 13, 14, 17, 18, 21]:
			k.sliver(v + b.y * 0.03, v.lerp(crown, 0.40 if i % 2 else 0.64) + b.y * 0.03, 0.066 if i % 3 else 0.10, b.y)
	# Strands blown out past the edge on the wind's side.
	for c: Array in [[4, 0.34, 0.07], [7, 0.46, 0.05], [18, 0.30, 0.06]]:
		var v: Vector3 = rim[int(c[0])]
		var out := (v - at).normalized()
		k.sliver(v - out * 0.05, v + out * float(c[1]) + b.y * 0.06, float(c[2]), b.y)
	# The weave of the straw: a few long strands lit on its top, never all round.
	for c: Array in [[0.5, 0.98, 0.04], [1.3, 0.66, 0.03], [2.2, 0.86, 0.035], [3.5, 0.60, 0.03], [4.3, 0.94, 0.04], [5.6, 0.74, 0.03]]:
		var a := float(c[0])
		var out := b * Vector3(sin(a) * 1.25, 0.0, cos(a) * 1.08)
		var from := at.lerp(crown, 0.5) + out * 0.46
		k.sliver(from, at + out * float(c[1]) + b.y * (0.04 - 0.1 * float(c[1])), float(c[2]), b.y)
	k.dark.tube([at, crown + b.y * 0.08, crown + b * Vector3(-0.14, 0.30, -0.06)], [0.62, 0.46, 0.34], INK, 9)
	k.marks.tube([at + b.y * 0.05, at + b.y * 0.17], [0.635, 0.60], TRIM, 9)


## Long arms in black sleeves, black gloved fists; the torch in the right, the fork in the left.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.6)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(5.0, side * PI * 0.5, -0.12)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.2 + f.z * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.02, 0.98), bend, [0.23, 0.21, 0.18, 0.17, 0.18], INK, 7)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = lit.normalized() if lit.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.2) + lit * 0.19, elbow + lit * 0.17, 0.06, lit)
		var cuff := elbow.lerp(to, 0.74)
		k.pale.tube([cuff - way * 0.05, cuff + way * 0.06], [0.21, 0.22], LINEN, 7)
		if s == 0 and p.has("torch"):
			k.hand(k.dark, to - way * 0.06, way, lit, 0.95, 0.9, INK, 0.1, side)
			torch(k, to, (p.torch as Vector3).normalized(), float(p.get("fire", 1.0)), p.get("wind", Vector3.UP))
		elif s == 1 and p.has("fork"):
			k.hand(k.dark, to - way * 0.06, way, lit, 0.95, 0.9, INK, 0.1, side)
			var tines := (p.fork as Vector3).normalized()
			fork(k, to, tines)
			if float(p.get("sheaf", 0.0)) > 0.0:
				# A sheaf speared on the tines, lying across them, its ears up.
				var across := tines.cross(Vector3.BACK if absf(tines.z) < 0.8 else Vector3.UP).normalized()
				var axis := (across + Vector3.UP * 0.6).normalized()
				if axis.y < 0.0:
					axis = (-across + Vector3.UP * 0.6).normalized()
				sheaf(k, to + tines * (1.55 + 0.2 * float(p.sheaf)), axis, float(p.sheaf), float(p.get("sfire", 0.0)), p.get("swind", Vector3(0.3, 0.5, -0.4)))
		else:
			k.hand(k.dark, to - way * 0.06, way, lit, 1.0, 1.0 - float(p.get("open", 0.6)), INK, 0.4, side)
		k.sliver(to + lit * 0.13 - way * 0.12, to + lit * 0.13 + way * 0.24, 0.06, lit)


## The torch: a pole, a bundle of straw bound on its end, and the fire off it.
static func torch(k: Knife, fist: Vector3, way: Vector3, fire: float, wind: Vector3) -> void:
	var head := fist + way * 1.05
	k.pale.tube([fist - way * 0.45, fist, head], [0.07, 0.08, 0.09], LINEN, 6)
	k.dark.tube([head - way * 0.08, head + way * 0.22, head + way * 0.50], [0.17, 0.27, 0.20], INK, 8)
	k.pale.tube([head + way * 0.02, head + way * 0.10], [0.20, 0.21], LINEN, 7)
	if fire > 0.0:
		flame(k, head + way * 0.40, fire, wind)


## The hayfork: an ash pole and three black tines; planted, its butt in the stubble.
static func fork(k: Knife, fist: Vector3, way: Vector3) -> void:
	var down := 1.7
	if way.y > 0.25:
		down = minf(2.6, (fist.y - 0.05) / way.y)
	var head := fist + way * 1.35
	k.pale.tube([fist - way * down, fist, head], [0.08, 0.085, 0.07], LINEN, 6)
	var across := way.cross(Vector3.BACK if absf(way.z) < 0.8 else Vector3.UP).normalized()
	for c: Array in [[-1.0, 0.74], [0.0, 0.86], [1.0, 0.70]]:
		var root := head + across * float(c[0]) * 0.30
		k.dark.tube([head - way * 0.10, root + way * 0.10, root + way * 0.40, root + way * float(c[1]) + across * float(c[0]) * 0.06], [0.09, 0.08, 0.06, 0.01], INK, 5)


## His fire: black tongues streaming down the wind with the enemy's ink up their middles and a
## bone heart at the root; never red. `size` 1 is a torch's, 2.3 a field's.
static func flame(k: Knife, at: Vector3, size: float, wind: Vector3) -> void:
	var up := (Vector3.UP + wind).normalized()
	var side := up.cross(Vector3(0, 0.59, 0.81)).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	var eye := Vector3(0, 0.59, 0.81)
	for c: Array in [[0.0, 1.45, 0.24, 0.3], [-0.34, 1.0, 0.17, -0.6], [0.32, 1.15, 0.19, 0.9], [-0.12, 0.6, 0.14, 2.0], [0.42, 0.7, 0.12, 1.4]]:
		var toe := at + side * float(c[0]) * 0.5 * size
		var tip := toe + (up * float(c[1]) + side * float(c[0]) * 0.6) * size
		var bow := side * sin(float(c[3])) * 0.18 * size
		var w := float(c[2]) * size
		k.dark.tube([toe, toe.lerp(tip, 0.3) + bow, toe.lerp(tip, 0.65) - bow * 0.6, tip + bow * 0.8], [w * 0.75, w, w * 0.6, 0.01], INK, 6)
		var lift := eye * w * 0.85
		k.marks.tube([toe + lift, toe.lerp(tip, 0.3) + bow + lift, toe.lerp(tip, 0.62) - bow * 0.6 + lift * 0.7, toe.lerp(tip, 0.86) + bow * 0.5 + lift * 0.4], [w * 0.16, w * 0.3, w * 0.16, 0.01], TRIM, 5)
	k.marks.gem(at + up * 0.12 * size + eye * 0.24 * size, eye, 0.12 * size, BONE)


## A sheaf of the stubble's straw bound at its waist with a black twist: a pale bundle of
## stalks with the dark between them cut along it, its heavy ears splayed black at one end and
## its cut butts at the other, his fire off the ears. `size` 1 is life, a metre long; `fire` 0
## is unlit.
static func sheaf(k: Knife, at: Vector3, along: Vector3, size: float, fire: float, wind: Vector3) -> void:
	along = along.normalized()
	var eye := Vector3(0, 0.59, 0.81)
	var side := along.cross(eye).normalized()
	if side.length_squared() < 0.1:
		side = along.cross(Vector3.UP).normalized()
	var face := side.cross(along).normalized()
	if face.dot(eye) < 0.0:
		face = -face
	var s := size * 1.3
	k.pale.tube([at - along * 0.50 * s, at - along * 0.30 * s, at - along * 0.02 * s, at + along * 0.24 * s, at + along * 0.44 * s], [0.24 * s, 0.20 * s, 0.13 * s, 0.23 * s, 0.28 * s], LINEN, 8)
	# The dark between the stalks, cut along them, uneven and stopping short.
	for c: Array in [[-0.46, -0.55, -0.10, -0.35, 0.040], [-0.30, 0.15, 0.36, 0.30, 0.045], [0.06, -0.62, 0.40, -0.80, 0.035], [-0.44, 0.70, -0.16, 0.45, 0.035]]:
		k.sliver(at + along * float(c[0]) * s + side * float(c[1]) * 0.15 * s + face * 0.21 * s, at + along * float(c[2]) * s + side * float(c[3]) * 0.15 * s + face * 0.22 * s, float(c[4]) * s, face, INK)
	# The ears: a fan of heavy black heads off the top, uneven, one drooping.
	for c: Array in [[-1.0, 0.34, 0.08, 0.2], [-0.45, 0.52, 0.09, 0.0], [0.1, 0.46, 0.085, -0.1], [0.65, 0.54, 0.09, 0.1], [1.1, 0.32, 0.07, -0.5]]:
		var root := at + along * 0.40 * s + side * float(c[0]) * 0.15 * s
		var tip := root + (along + side * float(c[0]) * 0.55 + face * float(c[3])).normalized() * float(c[1]) * s
		k.dark.tube([root, root.lerp(tip, 0.55) + face * 0.03 * s, tip], [float(c[2]) * s, float(c[2]) * 1.3 * s, 0.01], INK, 5)
	# The butts, ragged, pale.
	for c: Array in [[-0.9, 0.18], [-0.3, 0.26], [0.35, 0.16], [0.9, 0.12]]:
		var root := at - along * 0.44 * s + side * float(c[0]) * 0.14 * s
		k.pale.tube([root, root - (along - side * float(c[0]) * 0.4).normalized() * float(c[1]) * s], [0.065 * s, 0.012], LINEN, 4)
	# The band, a black twist.
	k.dark.tube([at - side * 0.17 * s + face * 0.02 * s, at + face * 0.15 * s, at + side * 0.17 * s + face * 0.02 * s], [0.06 * s, 0.075 * s, 0.055 * s], INK, 5)
	if fire > 0.0:
		flame(k, at + along * 0.50 * s + face * 0.05 * s, fire * 0.8, wind)


## The sheaf pitched, as it flies (token_meshes.gd `sheaf`, thrown at twice life): burning, its
## ears up and its fire streaming back off them.
static func thrown_sheaf(k: Knife) -> void:
	sheaf(k, Vector3.ZERO, Vector3(0.35, 1.0, 0.0), 1.0, 1.1, Vector3(-0.6, 0.2, 0.0))


## Smoke as the page cuts it: three pale curls rising off him, a black cut in the first;
## `puff` turns them. Pale so that it shows over his black.
static func smoke(k: Knife, at: Vector3, size: float, puff: float) -> void:
	var eye := Vector3(0, 0.59, 0.81)
	var side := Vector3.RIGHT
	for i in 3:
		var swing := sin(puff * 2.1 + i * 2.4)
		var base := at + Vector3.UP * (0.38 * i * size) + side * (0.16 * swing * size) + eye * 0.25
		var curl := 1.0 if (i + int(puff)) % 2 == 0 else -1.0
		var w := (0.15 - 0.03 * i) * size
		k.pale.tube([base, base + (Vector3.UP * 0.22 + side * 0.16 * curl) * size, base + (Vector3.UP * 0.40 - side * 0.02 * curl) * size, base + (Vector3.UP * 0.36 - side * 0.20 * curl) * size],
			[w * 0.6, w, w * 0.75, 0.01], LINEN, 6)
		if i == 0:
			k.sliver(base + (Vector3.UP * 0.12 + side * 0.10 * curl) * size + eye * w, base + (Vector3.UP * 0.34 - side * 0.02 * curl) * size + eye * w, 0.035 * size, eye, INK)
