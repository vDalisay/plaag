extends RefCounted
## The Charnel Abbot (id bone_burner, his old name).
## A forsaken abbot who fled his abbey and made the plague pit his church: tall and gaunt
## in a rotted black habit that drags its tatters in the dirt, his ribs showing through a
## rent at his side; his face a hole in his cowl with two slits in it; on his head a mitre
## of bones (jaws and ribs bound with cord, their ends standing up past it like a crown).
## In his left hand his crozier, its crook a man's spine bent back over him, and hung from
## it the lantern: a cage of ribs round three skulls, burning inside with the enemy's fire
## (black, the enemy's ink up its tongues, a bone heart). He swings it round in a crescent,
## drives the crozier into the street to raise a wall of bones, and sows burning bones.
## Right is -X. Vectors are metres from his feet, +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const TRIM := Knife.TRIM
const RIM := 0.11
## Strokes that go where their mark is. The true are cut again for each quarter: what they
## put on the street ahead (the crozier's foot, the lantern's arc) is set down on it for the
## page that sees them from there (_ground).
const AIMED := {"lant0": false, "lant1": false, "lant2": false, "lant_hit": true, "lant_past": true, "wall0": false, "wall1": false, "wall2": false, "wall_hit": true, "wall_hold": true, "pluck": false, "lift": false, "cock": false, "cock1": false, "sow": false, "sow_past": false}
const SHOWN := ["walk0", "lant2", "lant_hit", "walk2", "spent0", "wall_hit", "raise1", "sow"]
## Timed from their own start (figure.gd), so each blow lands on its drawing; the old
## names (bone_burner.gd before the round-4 behaviour lands) are drawn too.
const BLOWS := ["lantern", "lantern_rest", "wall", "wall_rest", "bones", "bones_rest", "barrage", "ward_hurl",
	"draw_bone", "hurl_bone", "recover", "club", "club_rest", "skull", "skull_rest"]
## Each step of a held wind-up lands with a jolt, and the last is held shaking.
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIT := Vector3(1.08, 0.9, 1.08)
const HIP := 1.52
## The lantern's size on his crozier: the one huge thing.
const LAMP := 1.4
## His Ward's volleys are thrown on `ward_hurl` (bone_burner.gd): so far into it.
const WARD_THROW := 0.9 / 1.4
## The old Barrage's ring of fire lands 1.35 s in (barrage.gd).
const RING_LANDS := 1.35
## The old "Bowl the Skull": it leaves his hand at this share of the warning.
const BOWL_AT := 0.55
## Where the page sees him from, in his own frame before he is turned (figure.gd LEAN).
const EYE := Vector3(0, 0.583, 0.812)

## bend: loin, chest, shoulders, neck, degrees forward; sway: to his left; twist: the
## shoulders turned to his left. rf, lf: his ankles under the hem. left: the fist on the
## crozier; axis: up its staff; low, high: how much staff below and above the fist; both:
## his right fist on it too, so far up from the left. right: his right hand (bone_burner.gd
## throws from it); open, spread: how open. hold: burning bones in the right fist, so many;
## lamp: the lantern's fire; swing: the way it hangs from the crook (down when not given).
## chin: the cowl bowed so many degrees; look: turned to his left. strike: where the crozier's
## foot goes into the street (set down for the quarter, _ground); heave: the bones it raises.
const POSES := {
	# A long gliding stoop behind the crozier, the hem dragging; the staff goes down ahead
	# of the step and the free hand hangs clawed.
	"walk0": {"bend": [4, 10, 22, 40], "twist": -6, "rf": Vector3(-0.30, 0.10, 0.55), "lf": Vector3(0.30, 0.14, -0.35), "left": Vector3(1.05, 1.95, 0.85), "axis": Vector3(0.04, 1, 0.18), "low": 1.98, "high": 2.15, "right": Vector3(-0.92, 1.55, 0.45), "open": 0.45, "lamp": 0.85, "chin": 6},
	"walk1": {"bend": [5, 12, 24, 42], "twist": -2, "bob": 0.07, "rf": Vector3(-0.30, 0.24, 0.10), "lf": Vector3(0.30, 0.10, 0.10), "left": Vector3(1.05, 2.05, 0.55), "axis": Vector3(0.04, 1, 0.04), "low": 2.06, "high": 2.15, "right": Vector3(-0.95, 1.62, 0.30), "open": 0.5, "lamp": 1.0, "chin": 8, "swing": Vector3(0.0, -1, -0.25)},
	"walk2": {"bend": [4, 10, 22, 40], "twist": 6, "rf": Vector3(-0.30, 0.14, -0.35), "lf": Vector3(0.30, 0.10, 0.55), "left": Vector3(1.0, 1.95, 0.25), "axis": Vector3(0.04, 1, -0.14), "low": 1.98, "high": 2.15, "right": Vector3(-0.90, 1.58, 0.70), "open": 0.4, "lamp": 0.9, "chin": 6, "swing": Vector3(0.0, -1, -0.35)},
	"walk3": {"bend": [5, 12, 24, 42], "twist": 2, "bob": 0.07, "rf": Vector3(-0.30, 0.10, 0.10), "lf": Vector3(0.30, 0.24, 0.10), "left": Vector3(1.05, 2.05, 0.55), "axis": Vector3(0.04, 1, 0.04), "low": 2.06, "high": 2.15, "right": Vector3(-0.95, 1.62, 0.50), "open": 0.5, "lamp": 1.05, "chin": 8, "swing": Vector3(0.0, -1, 0.15)},
	"stand": {"bend": [2, 8, 18, 36], "rf": Vector3(-0.32, 0.10, 0.25), "lf": Vector3(0.32, 0.10, -0.05), "left": Vector3(1.05, 2.05, 0.60), "axis": Vector3(0.04, 1, 0.06), "low": 2.06, "high": 2.15, "right": Vector3(-0.92, 1.70, 0.55), "open": 0.4, "lamp": 0.95, "chin": 4},
	# Coming in, and his taunt: the crozier lifted high, the lantern blazing over the street,
	# the free hand clawed out at the swarm.
	"raise0": {"bend": [-2, 2, 10, 26], "twist": 10, "rf": Vector3(-0.34, 0.10, 0.30), "lf": Vector3(0.34, 0.10, -0.15), "left": Vector3(1.20, 3.55, 0.70), "axis": Vector3(0.10, 1, 0.22), "low": 2.2, "high": 2.0, "right": Vector3(-1.55, 2.55, 1.35), "open": 1.0, "spread": 1.0, "lamp": 1.35, "chin": -10},
	"raise1": {"bend": [-4, 0, 8, 22], "twist": 14, "bob": 0.05, "rf": Vector3(-0.34, 0.10, 0.30), "lf": Vector3(0.34, 0.10, -0.15), "left": Vector3(1.25, 3.75, 0.75), "axis": Vector3(0.14, 1, 0.26), "low": 2.2, "high": 2.0, "right": Vector3(-1.65, 2.40, 1.50), "open": 1.0, "spread": 1.0, "lamp": 1.6, "chin": -14, "swing": Vector3(0.3, -1, 0.3)},
	# "The Lantern": the crozier taken in both fists and swung far back round to his left,
	# the lantern low behind him; further, the whole long body wound up, held shaking...
	"lant0": {"bend": [6, 14, 24, 36], "twist": 34, "sink": 0.10, "rf": Vector3(-0.36, 0.10, 0.45), "lf": Vector3(0.36, 0.10, -0.40), "left": Vector3(1.05, 1.95, -0.65), "axis": Vector3(0.55, 0.35, -0.75), "low": 0.6, "high": 2.6, "both": 0.75, "right": Vector3(1.4, 2.2, -1.2), "lamp": 1.2, "chin": 4, "look": -20},
	"lant1": {"bend": [10, 18, 28, 38], "twist": 56, "sink": 0.20, "rf": Vector3(-0.40, 0.10, 0.65), "lf": Vector3(0.40, 0.10, -0.50), "left": Vector3(0.85, 1.80, -1.10), "axis": Vector3(0.62, 0.20, -0.76), "low": 0.6, "high": 2.9, "both": 0.75, "right": Vector3(1.3, 2.0, -1.6), "lamp": 1.45, "chin": 6, "look": -34},
	"lant2": {"bend": [12, 22, 32, 40], "twist": 68, "sink": 0.28, "bob": 0.05, "rf": Vector3(-0.42, 0.10, 0.70), "lf": Vector3(0.42, 0.14, -0.55), "left": Vector3(0.75, 1.70, -1.30), "axis": Vector3(0.58, 0.12, -0.81), "low": 0.6, "high": 3.1, "both": 0.75, "right": Vector3(1.2, 1.8, -1.85), "lamp": 1.7, "chin": 8, "look": -44},
	# ...swung round in front at full reach on the drawing the crescent burns, low over the
	# street, the smear of it behind; past it, round to his right; back up onto the staff.
	"lant_hit": {"bend": [24, 34, 42, 48], "twist": -40, "sink": 0.36, "fore": 0.15, "rf": Vector3(-0.45, 0.10, 0.80), "lf": Vector3(0.45, 0.18, -0.55), "left": Vector3(-0.30, 1.60, 1.40), "axis": Vector3(-0.80, -0.12, 0.58), "low": 0.6, "high": 3.3, "both": 0.75, "right": Vector3(-0.90, 1.51, 1.83), "lamp": 1.9, "swing": Vector3(0.6, -0.6, 0.2), "chin": 14, "smear": true},
	"lant_past": {"bend": [28, 38, 44, 48], "twist": -66, "sink": 0.38, "fore": 0.10, "rf": Vector3(-0.45, 0.14, 0.75), "lf": Vector3(0.45, 0.10, -0.60), "left": Vector3(-0.95, 1.55, 0.75), "axis": Vector3(-0.96, -0.10, -0.12), "low": 0.6, "high": 3.0, "both": 0.7, "right": Vector3(-1.62, 1.48, 0.67), "lamp": 1.2, "swing": Vector3(0.7, -0.6, 0.4), "chin": 16},
	"lant_back": {"bend": [14, 22, 30, 40], "twist": -18, "sink": 0.14, "rf": Vector3(-0.38, 0.10, 0.45), "lf": Vector3(0.38, 0.10, -0.25), "left": Vector3(0.15, 2.05, 1.10), "axis": Vector3(-0.15, 1, 0.12), "low": 2.0, "high": 2.1, "right": Vector3(-0.70, 2.05, 1.20), "open": 0.6, "lamp": 0.9, "chin": 10},
	# The cost: bowed on the crozier planted before him, both hands on it, heaving.
	"lean0": {"bend": [18, 30, 40, 50], "sink": 0.16, "rf": Vector3(-0.34, 0.10, 0.25), "lf": Vector3(0.34, 0.10, -0.05), "left": Vector3(0.20, 2.20, 1.10), "axis": Vector3(0.0, 1, 0.04), "low": 2.15, "high": 2.0, "both": 0.22, "right": Vector3(0.20, 2.42, 1.11), "lamp": 0.6, "chin": 24},
	"lean1": {"bend": [22, 34, 44, 56], "sink": 0.22, "rf": Vector3(-0.34, 0.10, 0.25), "lf": Vector3(0.34, 0.10, -0.05), "left": Vector3(0.20, 2.12, 1.10), "axis": Vector3(0.0, 1, 0.04), "low": 2.1, "high": 2.0, "both": 0.22, "right": Vector3(0.20, 2.34, 1.11), "lamp": 0.5, "chin": 30},
	# "The Wall": the crozier taken up over his head in both fists, its foot down; higher,
	# up on his toes, the sleeves fallen back, held shaking...
	"wall0": {"bend": [-2, 2, 10, 24], "twist": 8, "rf": Vector3(-0.36, 0.10, 0.30), "lf": Vector3(0.36, 0.10, -0.10), "left": Vector3(0.55, 3.30, 0.95), "axis": Vector3(0.05, 1, -0.22), "low": 2.6, "high": 1.0, "both": 0.42, "right": Vector3(0.57, 3.71, 0.86), "lamp": 1.1, "swing": Vector3(0.0, -1, -0.3), "chin": -14},
	"wall1": {"bend": [-12, -8, 0, 14], "twist": 12, "bob": 0.14, "rf": Vector3(-0.36, 0.26, 0.30), "lf": Vector3(0.36, 0.26, -0.10), "left": Vector3(0.50, 3.80, 0.70), "axis": Vector3(0.05, 1, -0.32), "low": 2.7, "high": 1.0, "both": 0.42, "right": Vector3(0.52, 4.20, 0.57), "lamp": 1.4, "swing": Vector3(0.0, -1, -0.5), "chin": -22},
	"wall2": {"bend": [-18, -14, -4, 10], "twist": 14, "bob": 0.20, "rf": Vector3(-0.36, 0.30, 0.30), "lf": Vector3(0.36, 0.30, -0.10), "left": Vector3(0.45, 4.05, 0.45), "axis": Vector3(0.05, 1, -0.42), "low": 2.8, "high": 1.0, "both": 0.42, "right": Vector3(0.47, 4.44, 0.29), "lamp": 1.6, "swing": Vector3(0.0, -1, -0.7), "chin": -26},
	# ...driven down into the street at full reach, bent double over it; the street cracked
	# round its foot and the first bones heaving up; then hung on it while they rise.
	"wall_hit": {"bend": [30, 44, 52, 56], "twist": -4, "sink": 0.40, "fore": 0.20, "rf": Vector3(-0.42, 0.10, 0.70), "lf": Vector3(0.42, 0.14, -0.55), "strike": Vector3(0.95, 0.0, 2.75), "axis": Vector3(0.0, 0.78, -0.62), "high": 1.1, "both": 0.55, "left": Vector3(0.95, 1.48, 1.57), "right": Vector3(0.95, 1.91, 1.23), "lamp": 1.3, "swing": Vector3(0.0, -1, 0.6), "chin": 18, "heave": 1.0},
	"wall_hold": {"bend": [22, 34, 42, 50], "twist": 4, "sink": 0.24, "fore": 0.10, "rf": Vector3(-0.40, 0.10, 0.60), "lf": Vector3(0.40, 0.10, -0.45), "strike": Vector3(0.95, 0.0, 2.75), "axis": Vector3(0.0, 0.84, -0.54), "high": 1.1, "both": 0.55, "left": Vector3(0.95, 1.60, 1.72), "right": Vector3(0.95, 2.06, 1.42), "lamp": 1.0, "chin": 20, "heave": 1.6},
	# "The Bones": down to his right to the burning heap, the right hand in it...
	"pluck": {"bend": [30, 46, 54, 56], "twist": -18, "sink": 0.30, "rf": Vector3(-0.42, 0.10, 0.55), "lf": Vector3(0.40, 0.10, -0.40), "left": Vector3(1.10, 1.55, 0.80), "axis": Vector3(0.10, 1, 0.20), "low": 1.55, "high": 2.3, "right": Vector3(-1.35, 0.35, 1.25), "hold": 3, "fire": 0.6, "lamp": 0.8, "chin": 26},
	# ...up out of it with an armful alight, then wound back low behind him, his long arm
	# out straight, held shaking with the fire growing...
	"lift": {"bend": [8, 16, 26, 36], "twist": -24, "rf": Vector3(-0.38, 0.10, 0.40), "lf": Vector3(0.38, 0.10, -0.30), "left": Vector3(1.10, 1.95, 0.70), "axis": Vector3(0.06, 1, 0.12), "low": 1.95, "high": 2.2, "right": Vector3(-1.25, 2.95, 1.05), "hold": 3, "fire": 1.0, "lamp": 1.0, "chin": 0},
	"cock": {"bend": [10, 18, 28, 36], "twist": -50, "sink": 0.12, "rf": Vector3(-0.42, 0.10, -0.30), "lf": Vector3(0.42, 0.10, 0.60), "left": Vector3(1.20, 1.90, 0.95), "axis": Vector3(0.10, 1, 0.20), "low": 1.9, "high": 2.2, "right": Vector3(-1.70, 1.45, -1.45), "hold": 3, "fire": 1.3, "lamp": 1.0, "chin": 4, "look": 24},
	"cock1": {"bend": [14, 22, 30, 38], "twist": -62, "sink": 0.20, "bob": 0.04, "rf": Vector3(-0.44, 0.10, -0.35), "lf": Vector3(0.44, 0.14, 0.70), "left": Vector3(1.20, 1.85, 1.05), "axis": Vector3(0.10, 1, 0.24), "low": 1.85, "high": 2.2, "right": Vector3(-1.75, 1.20, -1.80), "hold": 3, "fire": 1.6, "lamp": 1.05, "chin": 6, "look": 30},
	# Sown: flung round low and across at full reach, the hand empty and spread, the habit
	# thrown after it; past it over to his left.
	"sow": {"bend": [26, 38, 44, 46], "twist": 34, "sink": 0.30, "fore": 0.10, "rf": Vector3(-0.44, 0.14, -0.40), "lf": Vector3(0.44, 0.10, 0.80), "left": Vector3(1.40, 1.80, 0.30), "axis": Vector3(0.20, 1, -0.10), "low": 1.8, "high": 2.2, "right": Vector3(0.10, 1.25, 3.05), "open": 1.0, "spread": 1.0, "lamp": 1.1, "chin": 12, "sparks": Vector3(0.25, 0.1, 1.0)},
	"sow_past": {"bend": [32, 44, 50, 50], "twist": 52, "sink": 0.34, "fore": 0.05, "rf": Vector3(-0.44, 0.18, -0.50), "lf": Vector3(0.44, 0.10, 0.85), "left": Vector3(1.45, 1.75, 0.0), "axis": Vector3(0.24, 1, -0.16), "low": 1.75, "high": 2.2, "right": Vector3(1.05, 1.05, 2.15), "open": 0.8, "spread": 0.8, "lamp": 0.9, "chin": 16},
	"back": {"bend": [10, 18, 28, 40], "twist": 8, "rf": Vector3(-0.34, 0.10, 0.15), "lf": Vector3(0.34, 0.10, 0.10), "left": Vector3(1.05, 2.0, 0.55), "axis": Vector3(0.04, 1, 0.06), "low": 2.0, "high": 2.15, "right": Vector3(-0.85, 1.70, 0.80), "open": 0.5, "lamp": 0.9, "chin": 10},
	"stoop0": {"bend": [20, 32, 42, 54], "sink": 0.16, "rf": Vector3(-0.34, 0.10, 0.25), "lf": Vector3(0.34, 0.10, -0.05), "left": Vector3(1.00, 1.70, 0.75), "axis": Vector3(0.04, 1, 0.08), "low": 1.7, "high": 2.2, "right": Vector3(-0.70, 0.95, 1.10), "open": 0.4, "spread": 0.5, "lamp": 0.6, "chin": 28},
	"stoop1": {"bend": [24, 36, 46, 60], "sink": 0.22, "rf": Vector3(-0.34, 0.10, 0.25), "lf": Vector3(0.34, 0.10, -0.05), "left": Vector3(1.00, 1.62, 0.75), "axis": Vector3(0.04, 1, 0.08), "low": 1.62, "high": 2.2, "right": Vector3(-0.66, 0.82, 1.15), "open": 0.3, "spread": 0.5, "lamp": 0.5, "chin": 34},
	# The Barrage: both arms flung up, the crozier high, the sleeves fallen to the shoulder
	# and the bare bone arms out of them; the pyre bursts round him.
	"sky0": {"bend": [-10, -12, -6, 6], "bob": 0.10, "rf": Vector3(-0.40, 0.12, 0.20), "lf": Vector3(0.40, 0.12, -0.10), "left": Vector3(1.45, 4.15, 0.35), "axis": Vector3(0.22, 1, 0.10), "low": 2.4, "high": 1.9, "right": Vector3(-1.65, 4.25, 0.45), "open": 1.0, "spread": 1.0, "lamp": 1.9, "chin": -30, "bare": true},
	"sky1": {"bend": [-12, -16, -10, 2], "bob": 0.14, "rf": Vector3(-0.40, 0.12, 0.20), "lf": Vector3(0.40, 0.12, -0.10), "left": Vector3(1.60, 4.05, 0.25), "axis": Vector3(0.30, 1, 0.06), "low": 2.4, "high": 1.9, "right": Vector3(-1.85, 4.10, 0.35), "open": 1.0, "spread": 1.0, "lamp": 2.2, "chin": -34, "bare": true, "swing": Vector3(0.3, -1, 0.2)},
	# His Ward: tall over his pyres, the lantern held up burning, the free hand calling.
	"ward0": {"bend": [-2, 4, 12, 26], "twist": 8, "rf": Vector3(-0.36, 0.10, 0.20), "lf": Vector3(0.36, 0.10, -0.10), "left": Vector3(1.20, 3.25, 0.65), "axis": Vector3(0.06, 1, 0.16), "low": 2.4, "high": 2.0, "right": Vector3(-1.45, 2.55, 1.10), "open": 0.9, "spread": 0.8, "lamp": 1.4, "chin": -8, "look": 8},
	"ward1": {"bend": [-4, 2, 10, 22], "twist": 14, "bob": 0.05, "rf": Vector3(-0.36, 0.10, 0.20), "lf": Vector3(0.36, 0.10, -0.10), "left": Vector3(1.25, 3.40, 0.60), "axis": Vector3(0.10, 1, 0.12), "low": 2.4, "high": 2.0, "right": Vector3(-1.55, 2.80, 1.00), "open": 1.0, "spread": 1.0, "lamp": 1.6, "chin": -12, "look": 14, "swing": Vector3(0.2, -1, 0.2)},
	# Spent: on his knees, hung on the crozier, the lantern guttering on the street.
	"spent0": {"kneel": true, "bend": [16, 30, 44, 58], "rf": Vector3(-0.32, 0.08, -0.80), "lf": Vector3(0.36, 0.08, -0.75), "left": Vector3(0.65, 1.55, 0.95), "axis": Vector3(0.08, 1, 0.10), "low": 1.55, "high": 2.2, "both": 0.25, "right": Vector3(0.67, 1.80, 0.98), "lamp": 0.45, "chin": 34},
	"spent1": {"kneel": true, "bend": [20, 34, 50, 64], "rf": Vector3(-0.32, 0.08, -0.80), "lf": Vector3(0.36, 0.08, -0.75), "left": Vector3(0.65, 1.45, 0.95), "axis": Vector3(0.08, 1, 0.10), "low": 1.45, "high": 2.2, "both": 0.25, "right": Vector3(0.67, 1.70, 0.98), "lamp": 0.35, "chin": 40},
	"flinch": {"bend": [-12, -8, 0, 16], "twist": 20, "rf": Vector3(-0.36, 0.10, 0.40), "lf": Vector3(0.36, 0.16, -0.30), "left": Vector3(1.20, 2.40, 0.20), "axis": Vector3(0.30, 1, -0.20), "low": 1.8, "high": 2.2, "right": Vector3(-1.35, 3.05, 0.35), "open": 0.9, "spread": 1.0, "lamp": 0.8, "chin": -24, "swing": Vector3(0.4, -1, -0.4)},
	# He is struck back and the crozier goes; to his knees; over on his face. The crozier
	# lies where it fell and the lantern goes out.
	"fall0": {"bend": [-18, -14, -6, 8], "twist": 16, "rf": Vector3(-0.36, 0.10, 0.50), "lf": Vector3(0.36, 0.30, 0.20), "left": Vector3(1.40, 3.30, 0.0), "right": Vector3(-1.45, 3.30, 0.10), "open": 0.9, "spread": 1.0, "chin": -28, "dropped": 0.6},
	"kneel": {"kneel": true, "bend": [6, 16, 28, 40], "rf": Vector3(-0.32, 0.08, -0.80), "lf": Vector3(0.36, 0.08, -0.75), "left": Vector3(1.05, 1.25, 0.55), "right": Vector3(-1.05, 1.30, 0.55), "open": 0.6, "spread": 0.7, "chin": 20, "dropped": 0.4},
	"collapse": {"kneel": true, "bend": [50, 64, 72, 78], "sink": 0.26, "rf": Vector3(-0.32, 0.08, -0.80), "lf": Vector3(0.36, 0.08, -0.75), "left": Vector3(1.00, 0.22, 1.70), "right": Vector3(-1.00, 0.22, 1.75), "open": 0.5, "spread": 0.7, "chin": 30, "dropped": 0.25},
	"fallen": {"kneel": true, "lie": true, "bend": [86, 90, 94, 102], "rf": Vector3(-0.30, 0.08, -2.05), "lf": Vector3(0.34, 0.08, -1.95), "left": Vector3(1.25, 0.14, 1.75), "right": Vector3(-1.15, 0.14, 1.95), "open": 0.3, "spread": 0.8, "chin": 70, "dropped": 0.0, "mitre_at": Vector3(-1.45, 0.30, 2.55)},
	# The feast: as he fell, the habit torn off his back and the ribs bare and gnawed, the
	# right arm eaten to the bone, the mitre rolled off. Food, and who it was.
	"eaten": {"kneel": true, "lie": true, "bend": [86, 90, 94, 102], "rf": Vector3(-0.30, 0.08, -2.05), "lf": Vector3(0.34, 0.08, -1.95), "left": Vector3(1.25, 0.14, 1.75), "right": Vector3(-1.35, 0.14, 1.55), "open": 0.1, "spread": 1.0, "chin": 70, "dropped": 0.0, "mitre_at": Vector3(-1.45, 0.30, 2.55), "eaten": true, "bare": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in", "return_pyre":
			# Three drawings a step, the crozier down with a bump; standing, the passing one.
			var i := posmod(beat / 3, 4) if stride > 0.12 else 1
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 and stride > 0.12 else Vector3.ONE]
		"entrance":
			# He lifts the lantern over the street and it flares.
			if t < 0.12:
				return ["stand", 0.0, 0.6]
			if t < 0.3:
				return ["lant_back", 0.0, 0.6]
			if t < 0.36:
				return ["raise0", 0.0, 0.6, 0.0, 0.0, JOLT]
			if t < 0.9:
				return ["raise0" if beat % 6 < 3 else "raise1", 0.0, 0.5]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["raise0" if beat % 4 < 2 else "raise1", 0.0, 0.7, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
		"rage":
			if t < 0.25:
				return ["lant1", 0.0, 0.8, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			return ["lant2", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"lantern":
			return _lantern(t, since)
		"lantern_rest":
			return _lantern_rest(t, since)
		"wall", "club":
			return _wall(t, since)
		"wall_rest", "club_rest":
			return _wall_rest(t, since)
		"bones", "draw_bone":
			return _bones(t, since)
		"bones_rest":
			return _sown(t, since, true)
		"ward_hurl":
			return _throw(t, since, WARD_THROW)
		"skull":
			return _throw(t, since, BOWL_AT)
		"skull_rest":
			if n > 0 and _left(t, since) < 0.17:
				return ["back", 0.0, 0.6]
			return ["sow_past", 0.0, 1.0]
		"hurl_bone":
			if since + _left(t, since) > 1.5 and n > 0:
				return _sky(t, since, beat)
			return _sown(t, since, false)
		"barrage":
			return _sky(t, since, beat)
		"recover":
			return _sown(t, since, true)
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
		"half_eaten":
			return ["eaten", 0.0, 0.45]
	return ["walk%d" % posmod(beat / 3, 4), 0.0, 1.0]


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## A wind-up in steps that each land with a jolt, the last held shaking, and the blow on
## the last drawing (`steps`: [drawing, seconds before the end it begins]; the first at 0).
static func _steps(t: float, since: float, steps: Array, blow: String) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return [steps[0][0], 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var left := length - since
	if left < 0.125 and blow != "":
		return [blow, 0.0, 1.0, 0.0, 0.0, HIT if left < 0.042 else Vector3.ONE]
	var step := 0
	for i in range(1, steps.size()):
		if since >= length - float(steps[i][1]):
			step = i
	var first := ceili((length - float(steps[step][1])) * 12.0 - 0.5) if step > 0 else 0
	var last := step == steps.size() - 1 and step > 0
	return [steps[step][0], 0.0, 1.0, 0.0, 0.0, JOLT if n == first else (SHAKE if last and n % 2 == 0 else Vector3.ONE)]


## "The Lantern" (`lantern`): the crozier in both fists, swung back round to his left in
## three steps, the lantern and its fire growing, held shaking; round in front at full reach
## on the drawing the crescent burns, as the warning ends.
static func _lantern(t: float, since: float) -> Array:
	return _steps(t, since, [["lant0", 99.0], ["lant1", 0.85], ["lant2", 0.45]], "lant_hit")


## Its rest (`lantern_rest`): the swing on, past, back up onto the staff (a jolt), then
## bowed on it heaving; up for the walk.
static func _lantern_rest(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 1:
		return ["lant_hit", 0.0, 1.0, 0.0, 0.0, HIT]
	if n < 3:
		return ["lant_past", 0.0, 1.0]
	if n < 5:
		return ["lant_back", 0.0, 0.9, 0.0, 0.0, JOLT if n == 3 else Vector3.ONE]
	if _left(t, since) < 0.17:
		return ["back", 0.0, 0.6]
	return ["lean%d" % posmod((n - 5) / 4, 2), 0.0, 0.6, 0.0, 0.0, Vector3(1.04, 0.94, 1.04) if n == 5 else Vector3.ONE]


## "The Wall" (`wall`; the old Thighbone, `club`, too): the crozier up over him in both
## fists, higher, up on his toes, held shaking; driven into the street as the warning ends.
static func _wall(t: float, since: float) -> Array:
	return _steps(t, since, [["wall0", 99.0], ["wall1", 0.8], ["wall2", 0.4]], "wall_hit")


## Its rest (`wall_rest`): the crozier still in the street while the bones heave up round it,
## hung on it; then bowed on it heaving; up for the walk.
static func _wall_rest(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["wall_hit", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 6:
		return ["wall_hold", 0.0, 1.0, 0.0, 0.0, JOLT if n == 2 else Vector3.ONE]
	if _left(t, since) < 0.17:
		return ["back", 0.0, 0.6]
	return ["lean%d" % posmod((n - 6) / 4, 2), 0.0, 0.6]


## "The Bones" (`bones`; the old `draw_bone`): down into the burning heap, up with an armful,
## wound back low behind him in two steps, held shaking until they are sown.
static func _bones(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["pluck", 0.0, 1.0, 0.0, 0.0, JOLT]
	return _wind(n, _left(t, since))


## The wind-up's steps, by what is left of it.
static func _wind(n: int, left: float) -> Array:
	if left < 0.34:
		return ["cock1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.25 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if left < 0.5:
		return ["cock", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.42 else Vector3.ONE]
	if left < 0.62:
		return ["lift", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.54 else Vector3.ONE]
	return ["pluck", 0.0, 1.0]


## Sown (`bones_rest`; the old `hurl_bone` and `recover`): flung round low on the first
## drawing, past, back; in a rest, then bowed on the crozier heaving, up at the last.
static func _sown(t: float, since: float, rest: bool) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["sow", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 5:
		return ["sow_past", 0.0, 1.0]
	if not rest or n < 7 or _left(t, since) < 0.17:
		return ["back", 0.0, 0.8]
	return ["stoop%d" % posmod((n - 7) / 5, 2), 0.0, 0.5, 0.0, 0.0, Vector3(1.04, 0.94, 1.04) if n == 7 else Vector3.ONE]


## A whole throw on one blow (his Ward's volleys; the old skull): plucked, wound back, sown
## on the drawing it leaves his hand (`at` of the blow), past, back.
static func _throw(t: float, since: float, at: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["lift", 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var to := length * at - since
	if to > 0.042:
		return _wind(n, to)
	var past := -to
	if past < 0.125:
		return ["sow", 0.0, 1.0, 0.0, 0.0, HIT if past < 0.042 else Vector3.ONE]
	if past < 0.3:
		return ["sow_past", 0.0, 1.0]
	return ["back", 0.0, 0.8]


## The Barrage (`barrage`; the old long `hurl_bone`): both arms flung up as his pyre bursts,
## then held up by turns, a heave as the old ring lands.
static func _sky(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["sky0", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	var ring := absf(since - RING_LANDS) < 1.0 / 24.0
	return ["sky%d" % posmod(beat / 4, 2), 0.0, 0.8, 0.0, 0.0, JOLT if ring else Vector3.ONE]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var eye := _eye(quarter)
	var kneel: bool = p.get("kneel", false)
	var lie: bool = p.get("lie", false)
	var hip := Vector3(0, (0.86 if kneel else HIP) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	if lie:
		hip = Vector3(0, 0.36, -0.55)
	var pts: Array = Knife.spine(hip, [0.54, 0.60, 0.44, 0.28], p.bend, p.get("sway", []))
	var hem := Vector3(0, 0.04, hip.z - (1.35 if lie else (0.55 if kneel else 0.12)))
	var h := Knife.Hide.new([hem, hem.lerp(hip, 0.5) + Vector3(0, 0.14 if lie else 0.0, 0.06), pts[0], pts[1], pts[2], pts[3], pts[4]],
		[Vector2(0.88, 0.78) * (1.2 if kneel else 1.0), Vector2(0.54, 0.46), Vector2(0.43, 0.36), Vector2(0.39, 0.33), Vector2(0.47, 0.38), Vector2(0.60, 0.42), Vector2(0.21, 0.20)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float: return 1.0 + clampf(1.4 - u, 0.0, 1.0) * (0.10 * cos(a * 7.0 + 0.4) + 0.05 * cos(a * 4.0 + u * 2.0)) - 0.06 * smoothstep(4.6, 5.0, u) * maxf(0.0, cos(a)))
	k.skin(k.dark, h, 18, INK)
	# The tatters of the habit dragging round his feet, none alike.
	k.rags(k.dark, h, 0.45, [[0.15, 0.20, 0.30], [0.80, 0.16, 0.36], [1.35, 0.22, 0.26], [2.0, 0.15, 0.35], [2.6, 0.20, 0.30], [3.2, 0.16, 0.37], [3.8, 0.22, 0.28], [4.5, 0.15, 0.34], [5.1, 0.20, 0.27], [5.7, 0.16, 0.36]], INK, 0.2 if not kneel else 0.5)
	_feet(k, p, kneel)
	# The knife's light: the habit's folds lit up from the hem on his lit side, long and
	# uneven, dying into the black; fewer and shorter on his right; over the shoulders and
	# down the back a few.
	for c: Array in [[0.15, 0.30, 2.6, 0.24, 0.11, 0.04], [0.35, 0.62, 1.7, 0.66, 0.075, -0.05], [0.10, 0.92, 3.1, 0.98, 0.10, 0.06], [0.45, 1.22, 2.2, 1.30, 0.07, 0.0], [0.20, 1.52, 1.3, 1.50, 0.06, -0.04],
			[2.9, 0.55, 4.3, 0.62, 0.06, 0.03], [3.2, 1.05, 4.8, 1.10, 0.075, 0.0], [0.25, -0.30, 1.5, -0.34, 0.06, 0.03], [0.30, -0.78, 2.4, -0.82, 0.075, -0.04], [0.5, -1.22, 1.2, -1.20, 0.05, 0.0],
			[5.0, 1.45, 5.6, 0.9, 0.08, 0.05], [4.95, -1.30, 5.5, -0.85, 0.055, -0.05], [4.7, 2.5, 2.4, 2.62, 0.075, 0.06], [4.9, 3.35, 3.1, 3.45, 0.06, 0.0], [1.6, 2.1, 0.3, 2.2, 0.06, 0.0], [1.3, 4.1, 0.2, 4.0, 0.05, 0.0]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.05)
	if not p.get("eaten", false):
		_rent(k, h)
	_cincture(k, h, kneel)
	if p.get("eaten", false):
		_gnawed(k, h, pts)
	if p.has("mitre_at"):
		# Rolled off him, on its side in the street.
		var at: Vector3 = p.mitre_at
		_mitre(k, at, Vector3(-0.85, 0.35, 0.35).normalized(), Vector3.UP, Vector3(0.35, 0.2, 0.9).normalized())
		p = p.merged({"bald": true})
	_head(k, h, pts, p, quarter)
	# The crozier's staff: in his left fist, up `axis` to the crook; struck into the street,
	# its foot is there and the fist rides up the staff from it.
	var staff := p.has("axis")
	var fist: Vector3 = p.left
	var axis := Vector3.UP
	var right: Vector3 = p.right
	if staff:
		axis = (p.axis as Vector3).normalized()
		var low := float(p.get("low", 2.0))
		if p.has("strike"):
			axis = _ground(axis, quarter).normalized()
			var foot := _ground(p.strike, quarter)
			fist = foot + axis * 1.9
			low = 2.15
			_heave(k, foot, float(p.get("heave", 1.0)), quarter, eye)
		if p.has("both"):
			right = fist + axis * float(p.both)
		var bow := (Vector3(0.55, 0.0, -0.85) - axis * axis.dot(Vector3(0.55, 0.0, -0.85))).normalized()
		var hang := Vector3.DOWN
		if p.has("swing"):
			hang = (p.swing as Vector3).normalized()
		var high := float(p.get("high", 2.1))
		crozier(k, fist, axis, low, high, bow, float(p.get("lamp", 1.0)), hang, eye)
		if p.get("smear", false):
			_smear(k, fist + axis * high, eye)
	_arms(k, h, p, eye, fist, right, staff)
	if p.has("dropped"):
		# Where it fell: flat on the street at his left, the lantern out (or guttering).
		var glow := float(p.dropped)
		crozier(k, Vector3(1.9, 0.10, -1.4), Vector3(0.10, 0.0, 1.0).normalized(), 2.2, 2.3, Vector3(1, 0.4, 0).normalized(), glow, Vector3(0.6, -0.2, 0.5).normalized(), eye)
	if p.has("sparks"):
		# Sparks off the sown bones, flying on after them out of his hand.
		var way: Vector3 = (p.sparks as Vector3).normalized()
		var hand: Vector3 = p.right
		for c: Array in [[0.5, 0.25, 0.09], [1.0, -0.3, 0.07], [1.6, 0.15, 0.05], [0.8, 0.55, 0.05]]:
			var at := hand + way * float(c[0]) + Vector3.RIGHT * float(c[1])
			k.sliver(at - way * 0.3, at, float(c[2]), Vector3.UP, TRIM)
	return k


## Bare feet under the hem, long and black, the bones of the toes cut in.
static func _feet(k: Knife, p: Dictionary, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = p.get("rf" if s == 0 else "lf", Vector3(side * 0.32, 0.1, 0.0))
		if kneel:
			# The soles turned up behind him.
			k.dark.tube([ankle + Vector3(0, 0.04, 0.25), ankle, ankle + Vector3(side * 0.04, 0.08, -0.34)], [0.13, 0.12, 0.08], INK, 6)
			continue
		var fwd := Vector3(side * 0.12, 0.0, 1.0).normalized()
		var toe := Vector3(ankle.x, 0.05, ankle.z) + fwd * 0.42
		k.dark.tube([ankle + Vector3(0, 0.12, -0.04), ankle + fwd * 0.12, toe], [0.15, 0.13, 0.06], INK, 6)
		k.sliver(ankle + fwd * 0.16 + Vector3(side * 0.06, 0.06, 0), toe + Vector3(side * 0.02, 0.04, -0.04), 0.045, Vector3.UP, BONE)


## A rent in the habit at his right side, and his ribs in it.
static func _rent(k: Knife, h: Knife.Hide) -> void:
	for c: Array in [[3.95, 0.085, 0.30], [3.72, 0.075, 0.36], [3.50, 0.065, 0.28], [3.30, 0.05, 0.20]]:
		var u := float(c[0])
		var from := h.at(u, -1.05, 0.03)
		var to := h.at(u - 0.06, -1.05 - float(c[2]) * 2.2, 0.03)
		k.sliver(from, to, float(c[1]), h.out(u, -1.3), BONE, Vector3.UP * 0.04)


## The rope girdle, knotted, its end hung down the front; on it a string of finger bones and
## a little skull at the end of them.
static func _cincture(k: Knife, h: Knife.Hide, kneel: bool) -> void:
	var u := 2.55
	var ring := []
	for i in 13:
		ring.append(h.at(u + 0.08 * sin(i * 0.9), lerpf(-PI, PI, i / 12.0), 0.04))
	k.pale.tube(ring, Knife.taper(0.05, 0.05, 13), LINEN, 5)
	var knot := h.at(u, 0.45, 0.07)
	var down := Vector3(0.05, -1, 0.12).normalized()
	if kneel:
		down = Vector3(0.1, -0.6, 0.6).normalized()
	k.pale.tube([knot, knot + down * 0.35 + Vector3(0.04, 0, 0), knot + down * 0.75, knot + down * 1.05 + Vector3(-0.05, 0, 0.03)], [0.07, 0.05, 0.05, 0.03], LINEN, 5)
	for d: float in [0.36, 0.78]:
		k.pale.tube([knot + down * (d - 0.05), knot + down * (d + 0.06)], [0.085, 0.085], LINEN, 5)
	var beads := h.at(u, -1.05, 0.08)
	var last := beads
	for i in 4:
		var at := beads + down * (0.15 * (i + 1)) + Vector3(-0.04 * i, 0, 0.03 * sin(i * 2.0))
		k.pale.tube([last.lerp(at, 0.35), at], [0.045, 0.04], BONE, 4)
		last = at
	skull(k, last + down * 0.16, (EYE + Vector3(-0.4, 0, 0)).normalized(), 0.32, 0.0)


## The feast: the habit gone off his back, the ribs bare and gnawed through, a red bite.
static func _gnawed(k: Knife, h: Knife.Hide, pts: Array) -> void:
	# Where his back faces the eye.
	var best := 0.0
	var top := -99.0
	for i in 16:
		var a := TAU * i / 16.0
		var d: float = (h.at(3.8, a, 0.0) - h.middle(3.8)).normalized().dot(EYE)
		if d > top:
			top = d
			best = a
	var spine: Vector3 = h.at(3.6, best, 0.10)
	var along := (h.middle(4.6) - h.middle(3.0)).normalized()
	var up := (spine - h.middle(3.8)).normalized()
	var across := along.cross(up).normalized()
	# The habit torn open down his back, the wound red in it, ragged, off the middle.
	var rim := [[-0.85, 0.10], [-0.55, 0.48], [-0.20, 0.36], [0.10, 0.62], [0.45, 0.42], [0.75, 0.30], [0.95, -0.05], [0.60, -0.44], [0.25, -0.30], [-0.05, -0.58], [-0.40, -0.38], [-0.70, -0.30]]
	for i in rim.size():
		var a: Array = rim[i]
		var b: Array = rim[(i + 1) % rim.size()]
		k.marks.tri(spine + up * 0.04, spine + (along * float(a[0]) + across * float(a[1])) * 1.4 - up * 0.02, spine + (along * float(b[0]) + across * float(b[1])) * 1.4 - up * 0.02, Knife.RED, spine - up * 0.4)
	# The spine bared, and the ribs off it, two gone, the rest bowed down his sides.
	k.pale.tube([spine - along * 0.95 + up * 0.02, spine - along * 0.3 + up * 0.08, spine + along * 0.4 + up * 0.08, spine + along * 1.0 + up * 0.0], [0.07, 0.10, 0.10, 0.07], BONE, 5)
	for i in 6:
		var at := spine + along * (-0.62 + 0.25 * i) + up * 0.06
		var long: float = [0.62, 0.70, 0.52, 0.74, 0.46, 0.34][i]
		for s: float in [-1.0, 1.0]:
			if (i == 1 and s > 0) or (i == 4 and s < 0):
				continue
			var tip := at + across * s * long - up * 0.20 + along * 0.06
			k.pale.tube([at, at + across * s * long * 0.55 + up * 0.10, tip], [0.075, 0.065, 0.025], BONE, 4)
	# Gnawed bits thrown off beside him.
	for c: Array in [[1.3, -1.1, 0.5], [-0.4, 1.35, 2.2], [0.9, 1.2, 4.0]]:
		var at := spine + along * float(c[0]) + across * float(c[1])
		at.y = 0.08
		var dir := Vector3(cos(float(c[2])), 0.0, sin(float(c[2])))
		k.pale.tube([at - dir * 0.22, at + dir * 0.22], [0.07, 0.07], BONE, 4)
		k.marks.gem(at + dir * 0.3 + Vector3.UP * 0.02, Vector3.UP + dir * 0.4, 0.09, Knife.RED)

## The head: a deep cowl bowed out on the long neck, a hole for a face with two slits and a
## few teeth in it; the mitre of bones over it. Cut for a quarter, the cowl turns over his
## shoulder toward the page as far as a neck goes, so the face shows past him.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary, quarter := 0) -> void:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[4]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", 0.0))))
	if quarter != 0:
		var e := _eye(quarter)
		var page := Vector3(e.x, 0.0, e.z).normalized()
		var turn := atan2(flat.cross(page).y, flat.dot(page))
		flat = flat.rotated(Vector3.UP, clampf(turn * 0.6, -1.6, 1.6))
	var left := Vector3.UP.cross(flat).normalized()
	var tip := deg_to_rad(16.0 - float(p.get("chin", 0.0)))
	var face := (flat * cos(tip) + Vector3.UP * sin(tip)).normalized()
	var up := face.cross(left).normalized() * -1.0
	if up.y < 0.0:
		up = -up
	var mid := neck + flat * 0.22 + Vector3.UP * 0.30
	# The cowl: deep, its mouth forward and its back falling to the shoulders.
	var cowl := Knife.Hide.new([mid - face * 0.42 - up * 0.10, mid - face * 0.12 + up * 0.04, mid + face * 0.16 + up * 0.02, mid + face * 0.34 - up * 0.02], [Vector2(0.34, 0.36), Vector2(0.40, 0.44), Vector2(0.36, 0.40), Vector2(0.27, 0.32)], 0.0, 2, Callable(), up)
	k.skin(k.dark, cowl, 12, INK)
	k.dark.tube([mid - face * 0.30 - up * 0.06, neck - flat * 0.25 + Vector3.UP * 0.05, h.at(5.3, PI, 0.05)], [0.34, 0.40, 0.30], INK, 8)
	# The face: a hole, two slits looking out of it, a gaunt cheek and three teeth.
	var hole := mid + face * 0.38 - up * 0.02
	k.dark.gem(hole - face * 0.10, face, 0.24, INK)
	k.slits(hole + face * 0.06 + up * 0.03, (face + up * 0.25).normalized(), left, 0.05, 0.17, BONE, 0.7)
	k.sliver(hole + left * 0.15 - up * 0.03 + face * 0.04, hole + left * 0.07 - up * 0.20 + face * 0.05, 0.03, face, BONE)
	# A cut down the cowl's crown on its lit side, and one along its hem.
	k.sliver(mid + up * 0.42 - face * 0.20 + left * 0.18, mid + up * 0.22 + face * 0.30 + left * 0.30, 0.07, (up + left * 0.4).normalized(), BONE, left * 0.04)
	k.sliver(mid - face * 0.36 + left * 0.30 - up * 0.10, mid + face * 0.02 + left * 0.40 - up * 0.26, 0.05, (left + up * 0.2).normalized(), BONE)
	if not p.get("bald", false):
		_mitre(k, mid + up * 0.30 - face * 0.06, up, face, left)


## The mitre: two tall black horns, the one behind taller, bound of bones: a spine up the
## middle of the front horn from a jawbone across its band, ribs off the spine like a fish's
## bones, their ends standing out past its edges like a broken crown; cord round the band.
static func _mitre(k: Knife, base: Vector3, up: Vector3, face: Vector3, left: Vector3) -> void:
	var tilt := (up * 0.92 - face * 0.30).normalized()
	for b: Array in [[-0.16, 1.30, 0.10, 0.92], [0.06, 1.08, -0.03, 1.0]]:
		var at := base + face * float(b[0]) + left * float(b[2])
		var xf := Transform3D(Basis(left * 0.46 * float(b[3]), tilt * float(b[1]), face), at)
		k.plate(k.dark, [Vector2(-0.82, 0.0), Vector2(-0.90, 0.30), Vector2(-0.78, 0.56), Vector2(-0.50, 0.78), Vector2(-0.16, 0.95), Vector2(0.02, 1.0), Vector2(0.16, 0.90), Vector2(0.48, 0.72), Vector2(0.76, 0.48), Vector2(0.86, 0.20), Vector2(0.80, 0.0), Vector2(0.30, -0.08), Vector2(-0.30, -0.07)], xf, 0.12, INK)
	var front := base + face * 0.13
	# The jaw across the band, a mandible, its two rami up at the sides.
	var jaw := [front + left * 0.40 + tilt * 0.26, front + left * 0.38 + tilt * 0.08, front + left * 0.12 + tilt * 0.02 + face * 0.03, front - left * 0.14 + tilt * 0.02 + face * 0.03, front - left * 0.37 + tilt * 0.09, front - left * 0.36 + tilt * 0.30]
	k.pale.tube(jaw, [0.04, 0.06, 0.06, 0.06, 0.055, 0.035], BONE, 5)
	for c: Array in [[-0.24, 0.07], [-0.10, 0.09], [0.04, 0.06], [0.18, 0.08]]:
		var root := front + left * float(c[0]) + tilt * 0.05 + face * 0.04
		k.pale.tube([root, root + tilt * float(c[1])], [0.03, 0.008], BONE, 4)
	# The spine up the middle, knuckled, to the point.
	var spine := []
	for i in 7:
		spine.append(front + tilt * (0.16 + 0.15 * i) + left * (0.02 * sin(i * 1.7)) + face * 0.02)
	for i in 6:
		k.pale.tube([spine[i].lerp(spine[i + 1], 0.12), spine[i].lerp(spine[i + 1], 0.82)], [0.055 - 0.004 * i, 0.05 - 0.004 * i], BONE, 5)
	# Ribs off it, bowed down and out, longer below, their ends out past the edges.
	for c: Array in [[1, 1.0, 0.56, 0.05], [1, -1.0, 0.50, 0.045], [2, 1.0, 0.50, 0.045], [2, -1.0, 0.58, 0.05], [3, -1.0, 0.44, 0.04], [4, 1.0, 0.40, 0.04], [4, -1.0, 0.30, 0.035], [5, 1.0, 0.26, 0.03]]:
		var root: Vector3 = spine[int(c[0])]
		var s := float(c[1])
		var long := float(c[2])
		var tip := root + left * s * long - tilt * long * 0.30 + face * 0.02
		k.pale.tube([root, root.lerp(tip, 0.5) + tilt * long * 0.18, tip], [float(c[3]), float(c[3]) * 0.8, 0.008], BONE, 4)
	k.pale.tube([front + left * 0.44 + tilt * 0.14 - face * 0.05, front - left * 0.43 + tilt * 0.16 - face * 0.05], [0.03, 0.03], LINEN, 4)


## Long arms in wide ragged sleeves hanging off them like wings, and long bare bone hands.
## The left on the crozier; the right free, or holding burning bones, or on the staff too.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, eye: Vector3, fist: Vector3, right: Vector3, staff: bool) -> void:
	var f := h.turn(4.6)
	var bare: bool = p.get("bare", false)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = right if s == 0 else fist
		var from := h.at(5.0, side * PI * 0.5, -0.12)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.2 + f.z * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.0, 0.96), bend, [0.20, 0.17, 0.14, 0.12, 0.11], INK, 7)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = lit.normalized() if lit.length_squared() > 0.02 else Vector3.BACK
		# The sleeve: wide at the cuff and hung off the forearm, torn into points.
		var hang := Vector3.DOWN
		var cuff := elbow.lerp(to, 0.70)
		var reach := 0.75
		if bare:
			# Fallen back to the shoulder: the arm bare bone out of it.
			cuff = from.lerp(elbow, 0.55)
			reach = 0.45
			k.pale.tube([cuff, elbow, elbow.lerp(to, 0.9)], [0.07, 0.06, 0.05], BONE, 5)
		var mouth := cuff - hang * 0.05
		k.dark.tube([from.lerp(elbow, 0.4), elbow, mouth], [0.22, 0.26, 0.34], INK, 8)
		var drop := (hang * 0.85 - way * 0.15).normalized()
		for c: Array in [[-0.22, 0.95, 0.12], [0.0, 1.25, 0.10], [0.20, 0.80, 0.13], [0.34, 1.05, 0.08]]:
			var root := mouth + lit.cross(way).normalized() * float(c[0]) - lit * 0.08
			var tip := root + drop * float(c[1]) * reach
			k.dark.tri(root - way * float(c[2]), root + way * float(c[2]), tip, INK, root + lit * 0.4)
			k.dark.tri(root + way * float(c[2]), root - way * float(c[2]), tip, INK, root - lit * 0.4)
		k.sliver(from.lerp(elbow, 0.25) + lit * 0.20, elbow + lit * 0.24, 0.06, lit)
		k.sliver(elbow + lit * 0.26 + way * 0.05, mouth + lit * 0.32, 0.05, lit)
		var hand_at := to + way * 0.04
		if staff and (s == 1 or p.has("both")):
			k.hand(k.pale, hand_at, way, lit, 0.62, 0.95, BONE, 0.08, side)
		elif s == 0 and p.has("hold"):
			k.hand(k.pale, hand_at, way, lit, 0.62, 0.85, BONE, 0.2, side)
			_armful(k, to + way * 0.18, way, int(p.hold), float(p.get("fire", 0.8)), eye)
		else:
			k.hand(k.pale, hand_at, way, lit, 0.66, 1.0 - float(p.get("open", 0.5)), BONE, float(p.get("spread", 0.4)), side)


## Burning bones in his fist, splayed: so many, their far knuckles alight.
static func _armful(k: Knife, at: Vector3, way: Vector3, many: int, fire: float, eye: Vector3) -> void:
	var side := way.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	for i in many:
		var fan: Vector3 = (way + side * float([0.0, 0.42, -0.36][i % 3]) + Vector3.UP * float([0.25, 0.4, 0.1][i % 3])).normalized()
		var long: float = [0.95, 0.80, 0.72][i % 3]
		bone(k, at + fan * long * 0.35, fan, long)
		if fire > 0.0 and i < 2:
			flame(k, at + fan * long * 0.78, fire * [0.55, 0.42][i], fan * 0.15, float(i), eye)


## The crozier: a black staff bound with cord, and for its crook a man's spine bent back
## (`bow`) over him, vertebra on vertebra; from its end the lantern hangs (`hang`) on two
## links. `lamp` is its fire, nought out.
static func crozier(k: Knife, fist: Vector3, axis: Vector3, low: float, high: float, bow: Vector3, lamp: float, hang: Vector3, eye: Vector3) -> void:
	var top := fist + axis * high
	k.dark.tube([fist - axis * low, fist - axis * low * 0.5, fist, top], [0.06, 0.075, 0.085, 0.09], INK, 6)
	for c: Array in [[0.25, 0.10], [-0.32, 0.08], [high - 0.35, 0.12]]:
		var at := fist + axis * float(c[0])
		k.pale.tube([at, at + axis * float(c[1])], [0.10, 0.10], LINEN, 6)
	# The spine: up, over and down, its knuckles pale.
	var crook := [top, top + axis * 0.40 + bow * 0.12, top + axis * 0.72 + bow * 0.48, top + axis * 0.70 + bow * 0.92, top + axis * 0.40 + bow * 1.16, top + axis * 0.02 + bow * 1.12]
	var path := Knife.curve(crook, 2)
	k.dark.tube(path, Knife.taper(0.10, 0.07, path.size()), INK, 6)
	for i in range(1, path.size() - 1):
		var along: Vector3 = (path[i + 1] - path[i - 1]).normalized()
		var at: Vector3 = path[i]
		k.pale.tube([at - along * 0.045, at + along * 0.045], [0.13 - 0.004 * i, 0.13 - 0.004 * i], BONE, 6)
		# The spines of the vertebrae out along the outside of the bend.
		var out := (at - (top + axis * 0.45 + bow * 0.6)).normalized()
		k.pale.tube([at, at + out * 0.16], [0.04, 0.008], BONE, 4)
	var end: Vector3 = path[path.size() - 1]
	var link := end + hang * 0.22
	k.dark.tube([end, link], [0.04, 0.04], INK, 4)
	lantern(k, link + hang * 0.58, hang, LAMP, lamp, eye)


## The lantern: a black cap and foot, a cage of ribs between, three skulls inside it looking
## out, the enemy's fire in it climbing out of the cap; `lamp` nought is out. It hangs `hang`.
static func lantern(k: Knife, at: Vector3, hang: Vector3, size: float, lamp: float, eye: Vector3) -> void:
	var down := hang.normalized()
	var side := down.cross(Vector3(eye.x, 0.0, eye.z).normalized()).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	var front := side.cross(down).normalized() * -1.0
	if front.dot(eye) < 0.0:
		front = -front
	var cap := at - down * 0.44 * size
	var foot := at + down * 0.42 * size
	k.dark.tube([cap - down * 0.10 * size, cap, cap + down * 0.06 * size], [0.10 * size, 0.30 * size, 0.30 * size], INK, 8)
	k.dark.tube([foot - down * 0.05 * size, foot, foot + down * 0.14 * size], [0.30 * size, 0.27 * size, 0.06 * size], INK, 8)
	# Inside: the fire's black, and the enemy's ink of it seen between the skulls.
	k.dark.tube([foot, at, cap], [0.18 * size, 0.22 * size, 0.18 * size], INK, 6)
	if lamp > 0.0:
		k.marks.gem(at + front * 0.16 * size - side * 0.20 * size - down * 0.18 * size, front, 0.13 * size * minf(1.3, lamp), TRIM)
	skull(k, at + front * 0.30 * size + side * 0.02 * size + down * 0.04 * size, (front + side * 0.15).normalized(), 0.50 * size, 0.0)
	skull(k, at + side * 0.30 * size + front * 0.10 * size - down * 0.16 * size, (front + side * 1.2).normalized(), 0.40 * size, 0.0)
	skull(k, at - side * 0.32 * size + front * 0.06 * size + down * 0.16 * size, (front - side * 1.1).normalized(), 0.38 * size, 0.0)
	# The cage: ribs bowed from cap to foot, two of them broken short.
	for c: Array in [[0.15, 1.0], [1.15, 0.6], [2.2, 1.0], [3.3, 1.0], [4.4, 0.55], [5.4, 1.0]]:
		var a := float(c[0])
		var out := (side * cos(a) + front * sin(a)) * 0.46 * size
		var bar := [cap + out * 0.75, at + out * 1.05 - down * 0.15 * size, at + out * 1.0 + down * 0.20 * size, foot + out * 0.72]
		var keep := float(c[1])
		var path := Knife.curve(bar, 2)
		var n := maxi(2, int(path.size() * keep))
		var part := []
		for i in n:
			part.append(path[i])
		k.pale.tube(part, Knife.taper(0.04 * size, 0.03 * size, n), BONE, 4)
	if lamp > 0.0:
		flame(k, cap - down * 0.06 * size, 0.62 * lamp * size, -down * 0.0, lamp, eye)


## The lantern's crescent as he swings it: one black smear round behind it, two channels of
## bone light in it, narrowing to a hair back over his right shoulder.
static func _smear(k: Knife, top: Vector3, _eye_at: Vector3) -> void:
	var r := sqrt(top.x * top.x + top.z * top.z) + 0.4
	var a0 := atan2(top.x, top.z)
	var path := []
	var wide := []
	for i in 9:
		var u := i / 8.0
		var a := a0 + lerpf(0.15, 2.2, u)
		path.append(Vector3(sin(a) * r * (1.0 - 0.22 * u), lerpf(top.y - 0.5, top.y + 0.3, u), cos(a) * r * (1.0 - 0.22 * u)))
		wide.append(0.62 * (1.0 - u) * (1.0 - u) + 0.015)
	path.reverse()
	wide.reverse()
	k.strap(k.dark, path, wide, 0.08, Vector3.UP, INK)
	for c: Array in [[2, -0.35, 0.10], [3, 0.40, 0.06]]:
		var last := []
		var start := int(c[0])
		for i in range(start, path.size()):
			var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[i - 1]).normalized()
			var across := along.cross(Vector3.UP).normalized()
			var u := float(i - start) / (path.size() - 1 - start)
			var w := across * float(c[2]) * sin(PI * pow(u, 1.4))
			var at: Vector3 = path[i] + Vector3.UP * 0.06 + across * float(wide[i]) * float(c[1])
			if i > start:
				k.marks.quad(last[0], last[1], at + w, at - w, BONE, at - Vector3.UP)
			last = [at - w, at + w]


## Where the crozier goes into the street: the setts starred round its foot, broken bones
## shouldering up out of the cracks (`big` how far they have come), splinters thrown. Set
## down for the quarter the page sees him from (_ground).
static func _heave(k: Knife, foot: Vector3, big: float, q: int, eye: Vector3) -> void:
	var at := Vector3(foot.x, 0.03, foot.z)
	var ground := _ground(Vector3.DOWN, q)
	for c: Array in [[0.3, 1.3, 0.15], [1.2, 0.9, 0.11], [2.1, 1.5, 0.16], [3.0, 0.8, 0.11], [3.9, 1.2, 0.14], [4.8, 1.0, 0.12], [5.6, 1.4, 0.15]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var across := Vector3(-dir.z, 0.0, dir.x) * float(c[2])
		k.dark.tri(_ground(at + dir * 0.2 - across, q), _ground(at + dir * 0.2 + across, q), _ground(at + dir * float(c[1]) * minf(big, 1.3), q), INK, _ground(at, q) + ground)
	for c: Array in [[0.5, 0.55, 0.85, 0.9], [1.7, 0.7, 0.65, 0.75], [2.7, 0.45, 1.0, 0.95], [3.6, 0.65, 0.6, 0.7], [4.4, 0.5, 0.9, 0.85], [5.3, 0.6, 0.7, 0.8]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var root := at + dir * float(c[1])
		var tip := root + (Vector3.UP * float(c[2]) + dir * 0.3) * big * 0.55
		bone(k, _ground(root.lerp(tip, 0.5), q), (_ground(tip, q) - _ground(root, q)).normalized(), float(c[3]) * minf(1.0, big * 0.7))


## A thighbone: a shaft and a knuckle at either end, its length `size`, up `dir`. Not
## `whole`, it is snapped at its upper end: splintered, cracked down from the break.
static func bone(k: Knife, at: Vector3, dir: Vector3, size: float, whole := true) -> void:
	var along := dir * size
	var side := dir.cross(Vector3.BACK if absf(dir.z) < 0.9 else Vector3.UP).normalized()
	k.pale.tube([at - along * 0.48, at - along * 0.1, at + along * 0.22, at + along * 0.48], [0.11 * size, 0.08 * size, 0.08 * size, 0.12 * size if whole else 0.09 * size], BONE, 6)
	for s: float in [-1.0, 1.0]:
		var end := at + along * (0.5 * s)
		if s > 0.0 and not whole:
			for c: Array in [[-0.07, 0.10], [0.0, 0.2], [0.06, 0.07]]:
				var root := at + along * 0.46 + side * float(c[0]) * size
				k.pale.tube([root, root + along * float(c[1]) + side * float(c[0]) * 0.6 * size], [0.05 * size, 0.004], BONE, 4)
			k.sliver(at + along * 0.44 + side * 0.03 * size, at + along * 0.18, 0.035 * size, side.cross(dir), INK)
			continue
		k.pale.tube([end - side * 0.12 * size, end + along * 0.04 * s, end + side * 0.12 * size], [0.1 * size, 0.12 * size, 0.1 * size], BONE, 6)


## Black fire with the enemy's ink up the middle of its tongues and a bone heart at its
## root; never red, never orange. `wind` leans it; `size` scales it; the ink and the heart
## are cut on the side the page sees (`eye`).
static func flame(k: Knife, at: Vector3, size: float, wind: Vector3, flick: float, eye := Vector3(0, 0.59, 0.81)) -> void:
	var up := (Vector3.UP + wind).normalized()
	var side := up.cross(Vector3(eye.x, 0.0, eye.z).normalized()).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	for c: Array in [[0.0, 1.45, 0.24, 0.3], [-0.32, 0.95, 0.17, -0.6], [0.3, 1.12, 0.19, 0.9], [-0.1, 0.62, 0.14, 2.0]]:
		var toe := at + side * float(c[0]) * 0.5 * size
		var tip := toe + (up * float(c[1]) + side * float(c[0]) * 0.7) * size
		var bow := side * sin(float(c[3]) + flick * 3.0) * 0.16 * size
		var w := float(c[2]) * size
		k.dark.tube([toe, toe.lerp(tip, 0.3) + bow, toe.lerp(tip, 0.65) - bow * 0.6, tip + bow * 0.8], [w * 0.75, w, w * 0.6, 0.01], INK, 6)
		var lift := eye * w * 0.85
		k.marks.tube([toe + lift, toe.lerp(tip, 0.3) + bow + lift, toe.lerp(tip, 0.62) - bow * 0.6 + lift * 0.7, toe.lerp(tip, 0.86) + bow * 0.5 + lift * 0.4], [w * 0.16, w * 0.3, w * 0.16, 0.01], TRIM, 5)
	k.marks.gem(at + up * 0.12 * size + eye * 0.24 * size, eye, 0.12 * size, BONE)


## Where the page sees him from, for a drawing cut for the quarter `q` (AIMED).
static func _eye(q: int) -> Vector3:
	return EYE.rotated(Vector3.UP, -PI * 0.5 * q)


## A point (or a way) on or over the street before him, as the page sees it from the
## quarter `q`: he is drawn leaned back to the page (figure.gd LEAN), so what lies on the
## street ahead is set lower for a page before him and higher for one behind him.
static func _ground(g: Vector3, q: int) -> Vector3:
	var turn := PI * 0.5 * q
	return (Basis(Vector3.RIGHT, 0.46) * g.rotated(Vector3.UP, turn)).rotated(Vector3.UP, -turn)


## A skull (the lantern's, his beads', the token `skull`, flown at twice life): bone in its ink
## line, 0.65 across at `size` 1, glaring out of slanted sockets lit in the enemy's ink, a
## crack over its brow, its jaw clenched on its teeth; burning at the crown with his black
## fire (`fire` so much). It faces `face`.
static func skull(k: Knife, at: Vector3, face: Vector3, size: float, fire: float) -> void:
	var s := 0.65 * size
	face = face.normalized()
	var up := (Vector3.UP - face * face.y).normalized()
	var across := up.cross(face).normalized()
	var xf := Transform3D(Basis(across * s, up * s, face * s), at)
	k.plate(k.pale, [Vector2(-0.48, 0.08), Vector2(-0.46, 0.30), Vector2(-0.36, 0.48), Vector2(-0.20, 0.59), Vector2(0.0, 0.62), Vector2(0.21, 0.58), Vector2(0.37, 0.47), Vector2(0.47, 0.29), Vector2(0.49, 0.06), Vector2(0.44, -0.12),
		Vector2(0.36, -0.20), Vector2(0.28, -0.25), Vector2(0.24, -0.36), Vector2(0.20, -0.46), Vector2(0.0, -0.49), Vector2(-0.20, -0.46), Vector2(-0.24, -0.36), Vector2(-0.28, -0.25), Vector2(-0.36, -0.20), Vector2(-0.44, -0.12)], xf, 0.5, BONE)
	var jaw := Transform3D(xf.basis, xf * Vector3(0.0, 0.0, -0.06))
	k.plate(k.pale, [Vector2(-0.30, -0.30), Vector2(-0.27, -0.54), Vector2(-0.16, -0.70), Vector2(0.0, -0.75), Vector2(0.16, -0.70), Vector2(0.27, -0.54), Vector2(0.30, -0.30), Vector2(0.20, -0.32), Vector2(0.16, -0.50), Vector2(0.0, -0.55), Vector2(-0.16, -0.50), Vector2(-0.20, -0.32)], jaw, 0.36, BONE)
	var front := Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.26))
	for m: float in [-1.0, 1.0]:
		var hole := []
		for v: Vector2 in [Vector2(0.38, 0.08), Vector2(0.30, 0.17), Vector2(0.08, 0.06), Vector2(0.07, -0.04), Vector2(0.13, -0.13), Vector2(0.27, -0.15), Vector2(0.37, -0.07)]:
			hole.append(Vector2(v.x * m, v.y))
		k.plate(k.marks, hole, front, 0.04, INK, INK)
		if size > 0.42:
			k.marks.gem(xf * Vector3(0.21 * m, -0.02, 0.29), face, 0.06 * s, TRIM)
	k.plate(k.marks, [Vector2(-0.07, -0.16), Vector2(0.0, -0.13), Vector2(0.07, -0.16), Vector2(0.04, -0.27), Vector2(0.0, -0.30), Vector2(-0.04, -0.27)], front, 0.04, INK, INK)
	if size > 0.42:
		for x: float in [-0.15, -0.075, 0.0, 0.075, 0.15]:
			k.sliver(xf * Vector3(x, -0.35, 0.27), xf * Vector3(x * 1.05, -0.47, 0.27), 0.022 * s, face, INK)
			k.sliver(xf * Vector3(x * 0.95, -0.52, 0.14), xf * Vector3(x * 0.9, -0.62, 0.14), 0.02 * s, face, INK)
	k.sliver(xf * Vector3(-0.23, -0.49, 0.27), xf * Vector3(0.23, -0.49, 0.27), 0.03 * s, face, INK)
	# A crack down from the crown; the shade under the cheek on his unlit side, cut.
	k.sliver(xf * Vector3(0.06, 0.62, 0.26), xf * Vector3(0.17, 0.40, 0.27), 0.03 * s, face, INK)
	k.sliver(xf * Vector3(0.44, 0.30, 0.25), xf * Vector3(0.45, -0.06, 0.25), 0.05 * s, face, INK, xf.basis.x * 0.02)
	if fire > 0.0:
		flame(k, xf * Vector3(0.0, 0.5, -0.05), 0.45 * fire * size, Vector3.ZERO, size, face)


## His burning thighbone as it flies (the token `bone`, at 1.8 times: sown and in his Ward's
## volleys; in his Barrage's fire, barrage.gd): a thighbone a metre long, its far knuckle
## alight with his black fire. It faces +z (the page).
static func thrown_bone(k: Knife) -> void:
	var way := Vector3(0.94, 0.34, 0.0)
	bone(k, -way * 0.12, way, 1.0)
	flame(k, way * 0.36, 0.42, way * 0.2, 1.0, Vector3.BACK)


## ---- The things he leaves (tokens, token_meshes.gd; cut at life, ASKED 1.0) ----

## The bone wall (`bone_wall0`..`bone_wall4`, lean 0): 8 m along x about the origin, 0.8 m
## through, 1.6 m high standing; its face, +z, the ossuary's: rows of thighbones laid end
## on and a course of skulls, ribs and snapped bones ragged along its top. Yaw it along its
## line (Basis(UP, atan2(line.x, line.z) + PI / 2)), its face the side nearer the camera.
## 0-2 heave it up out of the setts (0.55, 1.1, 1.6 m of it showing, the setts thrown
## off its foot); 3-4 crumble it (1.0 m, broken, its bones spilled; then a heap).
static func bone_wall(k: Knife, stage: int) -> void:
	var full := 1.6
	var show: float = [0.55, 1.1, 1.6, 1.0, 0.36][stage]
	var down := full - show
	var broken := stage >= 3
	var tops := [0.80, 0.97, 0.88, 1.0, 0.83, 0.95, 1.04, 0.86, 0.99, 0.90, 0.76, 1.0, 0.93, 0.84, 1.03, 0.91, 0.79]
	var bites := [1.0, 0.7, 0.95, 0.55, 0.9, 1.0, 0.62, 0.85, 1.0, 0.5, 0.8, 0.95, 0.66, 1.0, 0.72, 0.9, 1.0]
	var n := tops.size()
	var high := []
	for i in n:
		var h: float = full * float(tops[i]) - down
		if broken:
			h = show * float(tops[i]) * float(bites[i])
		high.append(maxf(0.05, h))
	# The black of it: a ridge 0.84 through at its foot, 0.6 at its top.
	for i in n - 1:
		var x0 := -4.0 + 8.0 * i / (n - 1)
		var x1 := -4.0 + 8.0 * (i + 1) / (n - 1)
		var h0: float = high[i]
		var h1: float = high[i + 1]
		var heart := Vector3((x0 + x1) * 0.5, minf(h0, h1) * 0.4, 0.0)
		k.dark.quad(Vector3(x0, 0, 0.42), Vector3(x1, 0, 0.42), Vector3(x1, h1, 0.30), Vector3(x0, h0, 0.30), INK, heart)
		k.dark.quad(Vector3(x0, h0, 0.30), Vector3(x1, h1, 0.30), Vector3(x1, h1, -0.30), Vector3(x0, h0, -0.30), INK, heart)
		k.dark.quad(Vector3(x0, 0, -0.42), Vector3(x1, 0, -0.42), Vector3(x1, h1, -0.30), Vector3(x0, h0, -0.30), INK, heart)
	for e: int in [0, n - 1]:
		var x := -4.0 + 8.0 * e / (n - 1)
		var h: float = high[e]
		k.dark.quad(Vector3(x, 0, 0.42), Vector3(x, h, 0.30), Vector3(x, h, -0.30), Vector3(x, 0, -0.42), INK, Vector3(x * 0.9, h * 0.4, 0))
	# The face: two courses of thighbones laid along it end to end, off level, gaps where
	# some have fallen out; between them one course of skulls, no two alike or evenly set.
	# Each course only where the wall has come up (or not yet fallen) so far.
	for r: Array in [[0.30, -3.8, [0.86, 0.7, 0.92, 0.0, 0.8, 0.74, 0.9, 0.66, 0.0, 0.88, 0.78]], [1.08, -3.55, [0.74, 0.9, 0.0, 0.82, 0.7, 0.94, 0.8, 0.0, 0.72, 0.86, 0.9]]]:
		var y: float = float(r[0]) - down
		if broken:
			y = float(r[0]) * show / full * 1.2
		var x: float = r[1]
		var j := 0
		for long: float in r[2]:
			var size := maxf(long, 0.55)
			var mid := x + size * 0.5
			var i := clampi(int((mid + 4.0) / 8.0 * (n - 1)), 0, n - 2)
			var top: float = high[i]
			if long > 0.0 and y > 0.08 and y < top - 0.1 and mid < 3.75:
				var z := 0.43 - 0.12 * y / full + 0.04
				var tilt := 0.07 * sin(j * 2.7 + float(r[0]) * 5.0)
				bone(k, Vector3(mid, y, z), Vector3(1.0, tilt, 0.0).normalized(), long, j % 4 != 2)
			x += size + 0.04 + 0.05 * absf(sin(j * 1.9))
			j += 1
	var row := 0.70 - down
	if broken:
		row = 0.70 * show / full * 1.2
	for c: Array in [[-3.3, 0.52, 0.2], [-2.45, 0.60, -0.25], [-1.35, 0.50, 0.1], [-0.55, 0.0, 0.0], [0.35, 0.64, -0.15], [1.4, 0.54, 0.3], [2.2, 0.48, -0.35], [3.15, 0.58, 0.05]]:
		var i := clampi(int((float(c[0]) + 4.0) / 8.0 * (n - 1)), 0, n - 2)
		if float(c[1]) <= 0.0 or row < 0.12 or row > float(high[i]) - 0.2:
			continue
		var z := 0.43 - 0.12 * row / full + 0.06
		skull(k, Vector3(float(c[0]), row, z), Vector3(float(c[2]), 0.15, 1.0).normalized(), float(c[1]), 0.0)	# The top: ribs and snapped thighbones standing out of it, leaning every way.
	for c: Array in [[-3.5, 0.5, 0.2], [-2.3, 0.62, 0.35], [-1.2, 0.42, -0.4], [-0.2, 0.7, 0.5], [1.0, 0.56, 0.15], [2.0, 0.38, -0.3], [3.0, 0.64, 0.4]]:
		var i := clampi(int((float(c[0]) + 4.0) / 8.0 * (n - 1)), 0, n - 1)
		var top: float = high[i]
		if top < 0.12:
			continue
		var long := float(c[1]) * (0.6 if broken else 1.0)
		var root := Vector3(float(c[0]), top - 0.08, 0.05)
		var tip := root + Vector3(float(c[2]) * long * 0.6, long, 0.12)
		if int(c[0] * 10) % 3 == 0:
			k.pale.tube([root, root.lerp(tip, 0.5) + Vector3(0.12 * signf(float(c[2])), 0.0, 0.0), tip], [0.06, 0.05, 0.01], BONE, 4)
		else:
			bone(k, root.lerp(tip, 0.5), (tip - root).normalized(), long, false)
	# Its top, seen from above or along it, the ossuary's too: thighbones laid along it two
	# abreast, off line, some snapped, one or two across; the crowns of skulls set in among
	# them looking up. So it is bone end to end however it is seen, not a black slab.
	for c: Array in [[-3.55, 0.13, 0.74, 0.10], [-3.20, -0.14, 0.66, -0.08], [-2.75, 0.12, 0.70, -0.06], [-2.35, -0.12, 0.76, 0.14], [-1.85, 0.13, 0.62, 0.08],
			[-1.40, -0.13, 0.60, 0.02], [-0.55, 0.0, 0.54, 1.6], [0.05, 0.13, 0.72, -0.12], [0.45, -0.12, 0.68, 0.06], [0.95, 0.12, 0.66, 0.10],
			[1.45, -0.13, 0.74, 0.10], [1.95, 0.11, 0.62, -0.06], [2.55, -0.02, 0.52, -1.4], [3.10, 0.12, 0.68, 0.12], [3.45, -0.13, 0.60, -0.10]]:
		var x := float(c[0])
		var f := (x + 4.0) / 8.0 * (n - 1)
		var i := clampi(int(f), 0, n - 2)
		var top := lerpf(float(high[i]), float(high[i + 1]), f - i)
		if top < 0.2:
			continue
		var long := float(c[2]) * (0.7 if broken else 1.0)
		var lie := Vector3(1.0, 0.05 * sin(x * 3.0), float(c[3])).normalized()
		_top_bone(k, Vector3(x, top + 0.04, float(c[1])), lie, long, int(absf(x) * 10.0) % 3 != 0)
	for c: Array in [[-3.15, -0.04, 0.2], [-0.95, 0.06, -0.3], [2.25, -0.06, -0.2]]:
		var x := float(c[0])
		var f := (x + 4.0) / 8.0 * (n - 1)
		var i := clampi(int(f), 0, n - 2)
		var top := lerpf(float(high[i]), float(high[i + 1]), f - i)
		if top < 0.3 or (broken and x > 0.0):
			continue
		skull(k, Vector3(x, top + 0.10, float(c[1])), Vector3(float(c[2]), 1.0, 0.55), 0.40, 0.0)
	# The knife's light down its face: a few long cuts, the seams between its courses.
	for c: Array in [[-3.2, 0.33, -1.6, 0.36, 0.05], [-0.8, 0.60, 1.4, 0.56, 0.045], [0.6, 0.88, 3.0, 0.92, 0.05], [-3.0, 1.16, -1.2, 1.14, 0.04]]:
		var y0 := float(c[1]) - down
		if broken or y0 < 0.06:
			continue
		var a := Vector3(float(c[0]), y0, 0.43 - 0.12 * y0 / full + 0.03)
		var b := Vector3(float(c[2]), float(c[3]) - down, a.z)
		k.sliver(a, b, float(c[4]), Vector3.BACK, BONE, Vector3(0, 0.03, 0))
	# The street round its foot: heaved setts thrown off it as it comes up; its spill.
	if not broken:
		var lift: float = [0.5, 0.25, 0.0][stage]
		for c: Array in [[-3.7, 0.7, 0.5], [-2.6, -0.75, 1.3], [-1.5, 0.85, 2.2], [-0.4, -0.7, 0.9], [0.7, 0.8, 2.8], [1.9, -0.8, 1.6], [3.0, 0.75, 0.3], [3.8, -0.6, 2.4]]:
			var at := Vector3(float(c[0]), 0.08 + lift * (0.6 + 0.4 * sin(float(c[2]) * 3.0)), float(c[1]) * (1.0 + lift))
			var turn := Basis(Vector3(sin(float(c[2])), 0.4, cos(float(c[2]))).normalized(), float(c[2]) * (0.4 + lift))
			_sett(k, at, turn)
		for c: Array in [[-3.0, 0.45, 1.5], [-1.0, -0.45, 1.2], [0.5, 0.45, 1.7], [2.4, -0.45, 1.3]]:
			var root := Vector3(float(c[0]), 0.02, float(c[1]))
			var tip := root + Vector3(0.3, 0.0, float(c[2]) * signf(float(c[1])))
			k.sliver(root, tip, 0.09, Vector3.UP, INK, Vector3(0.12, 0, 0))
	else:
		for c: Array in [[-3.3, 0.8, 0.4], [-2.0, 1.1, 2.1], [-0.6, 0.9, 1.2], [0.8, 1.25, 2.7], [2.1, 0.85, 0.9], [3.2, 1.05, 2.0]]:
			var at := Vector3(float(c[0]), 0.08, float(c[1]))
			bone(k, at, Vector3(cos(float(c[2])), 0.05, sin(float(c[2]))).normalized(), 0.7, int(c[0]) % 2 == 0)
		for c: Array in [[-1.4, 1.3, 0.4], [1.5, 1.5, -0.3]] if stage == 4 else [[0.1, 1.2, 0.2]]:
			skull(k, Vector3(float(c[0]), 0.2, float(c[1])), Vector3(float(c[2]), 0.5, 1.0).normalized(), 0.5, 0.0)


## A thighbone laid along the wall's top, cut plainly (it is seen from above or along the
## wall, from a way off, fifteen of them): a shaft swelling to its knuckles; a snapped one
## splintered to a point.
static func _top_bone(k: Knife, at: Vector3, dir: Vector3, size: float, whole: bool) -> void:
	var along := dir * size
	k.pale.tube([at - along * 0.5, at - along * 0.38, at - along * 0.1, at + along * 0.22, at + along * 0.38, at + along * 0.5],
		[0.10 * size, 0.12 * size, 0.075 * size, 0.075 * size, 0.12 * size if whole else 0.07 * size, 0.09 * size if whole else 0.01], BONE, 4)


## A sett thrown off the street, `at` its middle, turned by `turn`.
static func _sett(k: Knife, at: Vector3, turn: Basis) -> void:
	var x := turn.x * 0.2
	var y := turn.y * 0.09
	var z := turn.z * 0.16
	k.dark.quad(at - x + y - z, at + x + y - z, at + x + y + z, at - x + y + z, Knife.GREY, at - y)
	k.dark.quad(at - x - y + z, at + x - y + z, at + x + y + z, at - x + y + z, INK, at - z)
	k.dark.quad(at + x - y - z, at + x - y + z, at + x + y + z, at + x + y - z, INK, at - x)


## A skull bowled along the street (`skull_roll0`..`skull_roll3`, lean 0.62 like `skull`, at
## twice life): his skull, burning, turned a quarter further each drawing about the way it
## rolls (+x); its fire stays up, blown back off it.
static func skull_roll(k: Knife, step: int) -> void:
	var a := -PI * 0.5 * step
	var face := Vector3(0.0, sin(a), cos(a)).normalized() if step != 2 else Vector3(0.0, 0.0, -1.0)
	face = (face + Vector3(0.18, 0.0, 0.0)).normalized()
	skull(k, Vector3.ZERO, face, 1.0, 0.0)
	flame(k, Vector3(-0.12, 0.26, -0.05), 0.5, Vector3(-0.7, 0.0, 0.0), float(step), Vector3.BACK)
	for c: Array in [[-0.55, 0.22, 0.12], [-0.85, 0.30, 0.08], [-1.1, 0.16, 0.06]]:
		k.marks.gem(Vector3(float(c[0]), float(c[1]) + 0.04 * step, 0.08), Vector3.BACK, float(c[2]), BONE)


## A burning bone of his row laid in the street (`bone_laid`, lean 0.5): a thighbone a metre
## long lying across the way it flew (+x), black fire up off its knuckles. Lay them along the
## row; the fire line that joins them is the street's own (FirePatch, `enemy_flame`).
static func bone_laid(k: Knife) -> void:
	bone(k, Vector3(0.0, 0.08, 0.0), Vector3(0.96, 0.0, 0.28).normalized(), 1.0)
	flame(k, Vector3(0.34, 0.1, 0.12), 0.48, Vector3(0.1, 0.0, 0.0), 0.0, Vector3.BACK)
	flame(k, Vector3(-0.30, 0.1, -0.06), 0.36, Vector3(-0.1, 0.0, 0.0), 2.0, Vector3.BACK)