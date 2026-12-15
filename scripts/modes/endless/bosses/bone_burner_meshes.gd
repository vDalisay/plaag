extends RefCounted
## The Bone-Burner, cut as his intro page's portrait: a great black hump of a hood bent
## over like a kiln, and for a face the kiln's barred grate; three bones racked across his
## shoulders; long arms and bare bone hands, and in the right a thighbone burning at its
## knuckle with black fire, the enemy's ink up its tongues and a bone heart. He plucks the
## burning bones out of his pyre and hurls them. Right is -X. Vectors are metres from
## his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const TRIM := Knife.TRIM
const RIM := 0.10
## Strokes that go where their mark is; all are cut again for each quarter, his hood turned
## over his shoulder to the page that sees him (the owner's eye, 2026-12-15: seen from
## behind, the page saw only the black dome of his hump and never his grate).
const AIMED := {"lift": true, "cock": true, "cock1": true, "hurl": true, "follow": true, "club0": true, "club1": true, "club2": true, "club_hit": true, "club_past": true, "club_back": true, "skull0": true, "skull1": true, "skull2": true, "bowl": true, "bowl_past": true, "bowl_back": true}
const SHOWN := ["walk0", "cock", "hurl", "walk2", "spent0", "ward1", "rake", "follow"]
## Timed from their own start (figure.gd), so the bone leaves his hand on the drawing it
## is thrown; the new moves (pits.md) too.
const BLOWS := ["draw_bone", "hurl_bone", "recover", "ward_hurl", "club", "club_rest", "skull", "skull_rest"]
## Each step of a held wind-up lands with a jolt, and the last is held shaking (as the
## Executioner's dash: executioner_meshes.gd).
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIP := 1.7
## His Ward's volleys are thrown on `ward_hurl` (bone_burner.gd): so far into it.
const WARD_THROW := 0.9 / 1.4
## The Barrage's ring of fire lands 1.35 s in, its heart at the end (2.5 s).
const RING_LANDS := 1.35
## "Bowl the Skull" (bone_burner.gd BOWL_AT): the skull leaves his hand at this share of
## the warning.
const BOWL_AT := 0.55
## Where the page sees him from, in his own frame before he is turned (figure.gd LEAN).
const EYE := Vector3(0, 0.583, 0.812)

## bend: loin, chest, shoulders, neck, degrees forward; twist: the shoulders turned to his
## left. rf, lf: his ankles. right, left: his hands; open: how open the left. bone: the
## burning bone in his right fist, its way up from the fist; size: its length; fire: its
## flame (none: out); snap: its far end broken off. lie: [where, way, fire] a bone lying
## loose. chin: the grate bowed so many degrees; look: turned (more than nought is to his
## left). The new moves' own (both, strike, smash, broken, skull) are told where they are
## first drawn.
const POSES := {
	# A heavy shuffle, bowed under his hump, the bone carried burning at his side.
	"walk0": {"bend": [14, 26, 36, 40], "twist": -8, "rf": Vector3(-0.34, 0.20, 0.50), "lf": Vector3(0.34, 0.30, -0.40), "right": Vector3(-1.05, 2.05, 1.00), "bone": Vector3(-0.15, 0.95, 0.20), "size": 1.0, "fire": 0.8, "left": Vector3(1.00, 1.70, -0.20), "open": 0.6, "chin": 0},
	"walk1": {"bend": [16, 28, 38, 42], "twist": -2, "bob": 0.08, "rf": Vector3(-0.34, 0.20, 0.06), "lf": Vector3(0.34, 0.50, 0.06), "right": Vector3(-1.05, 2.12, 0.85), "bone": Vector3(-0.12, 0.97, 0.12), "size": 1.0, "fire": 0.85, "left": Vector3(1.02, 1.75, 0.15), "open": 0.6, "chin": 4},
	"walk2": {"bend": [14, 26, 36, 40], "twist": 8, "rf": Vector3(-0.34, 0.30, -0.40), "lf": Vector3(0.34, 0.20, 0.50), "right": Vector3(-1.02, 2.00, 0.55), "bone": Vector3(-0.15, 0.95, 0.05), "size": 1.0, "fire": 0.8, "left": Vector3(0.95, 1.80, 0.65), "open": 0.6, "chin": 0},
	"walk3": {"bend": [16, 28, 38, 42], "twist": 2, "bob": 0.08, "rf": Vector3(-0.34, 0.50, 0.06), "lf": Vector3(0.34, 0.20, 0.06), "right": Vector3(-1.05, 2.12, 0.80), "bone": Vector3(-0.12, 0.97, 0.12), "size": 1.0, "fire": 0.9, "left": Vector3(1.02, 1.75, 0.15), "open": 0.6, "chin": 4},
	"stand": {"bend": [10, 22, 32, 36], "rf": Vector3(-0.40, 0.20, 0.15), "lf": Vector3(0.40, 0.20, -0.10), "right": Vector3(-1.00, 2.30, 1.05), "bone": Vector3(-0.1, 0.98, 0.1), "size": 1.0, "fire": 0.85, "left": Vector3(1.00, 1.80, 0.30), "open": 0.5, "chin": 0},
	# Coming in, and his taunt: the bone held up over his grate, blazing, the other hand
	# clawed out at the swarm.
	"raise0": {"bend": [0, 8, 16, 18], "rf": Vector3(-0.44, 0.20, 0.25), "lf": Vector3(0.44, 0.20, -0.15), "right": Vector3(-0.70, 4.20, 1.10), "bone": Vector3(0.05, 1.0, 0.1), "size": 1.15, "fire": 1.25, "left": Vector3(1.35, 2.90, 1.10), "open": 0.95, "chin": -12},
	"raise1": {"bend": [-2, 6, 12, 14], "bob": 0.05, "rf": Vector3(-0.44, 0.20, 0.25), "lf": Vector3(0.44, 0.20, -0.15), "right": Vector3(-0.62, 4.35, 1.05), "bone": Vector3(0.1, 1.0, 0.05), "size": 1.15, "fire": 1.45, "left": Vector3(1.45, 2.80, 1.20), "open": 1.0, "chin": -16},
	# The throw: down to the pyre at his right foot, the bone plucked out of it...
	"rake": {"bend": [34, 50, 58, 52], "twist": -16, "sink": 0.30, "rf": Vector3(-0.50, 0.20, 0.55), "lf": Vector3(0.44, 0.20, -0.45), "right": Vector3(-1.45, 0.55, 1.35), "bone": Vector3(-0.2, 0.9, 0.35), "size": 1.0, "fire": 0.55, "left": Vector3(0.75, 1.55, 0.95), "open": 0.4, "chin": 20},
	# ...up out of it, the fire caught...
	"lift": {"bend": [12, 22, 30, 30], "twist": -20, "rf": Vector3(-0.46, 0.20, 0.40), "lf": Vector3(0.44, 0.20, -0.40), "right": Vector3(-1.35, 3.10, 1.05), "bone": Vector3(-0.25, 0.9, 0.35), "size": 1.15, "fire": 1.05, "left": Vector3(1.05, 2.40, 1.20), "open": 0.8, "chin": 0},
	# ...wound back high over his right shoulder, his back turned into it, the bone longer
	# and the fire bigger; then further, held shaking, the free hand marking where it goes.
	"cock": {"bend": [-6, -2, 8, 14], "twist": -42, "bob": 0.06, "rf": Vector3(-0.50, 0.20, -0.20), "lf": Vector3(0.48, 0.24, 0.60), "right": Vector3(-1.30, 4.20, -1.05), "bone": Vector3(-0.3, 0.85, -0.45), "size": 1.4, "fire": 1.4, "left": Vector3(1.05, 3.20, 1.45), "open": 0.9, "chin": -10, "look": 18},
	"cock1": {"bend": [-12, -8, 4, 12], "twist": -50, "bob": 0.12, "rf": Vector3(-0.52, 0.20, -0.25), "lf": Vector3(0.50, 0.30, 0.65), "right": Vector3(-1.20, 4.45, -1.40), "bone": Vector3(-0.35, 0.8, -0.5), "size": 1.55, "fire": 1.6, "left": Vector3(1.05, 3.35, 1.55), "open": 1.0, "chin": -14, "look": 24},
	# Hurled: the arm whipped over and out at the mark, the hand empty and spread, the whole
	# hump thrown after it; past it, over to his left.
	"hurl": {"bend": [24, 36, 44, 36], "twist": 30, "sink": 0.10, "rf": Vector3(-0.50, 0.30, -0.45), "lf": Vector3(0.50, 0.20, 0.75), "right": Vector3(-0.55, 2.45, 3.05), "left": Vector3(1.30, 2.40, -0.85), "open": 0.7, "spread": 1.0, "chin": 6, "sparks": Vector3(0.0, 0.3, 1.0)},
	"follow": {"bend": [38, 50, 54, 44], "twist": 44, "sink": 0.24, "rf": Vector3(-0.50, 0.35, -0.55), "lf": Vector3(0.50, 0.20, 0.80), "right": Vector3(0.55, 1.35, 2.00), "left": Vector3(1.30, 2.20, -1.00), "open": 0.6, "spread": 0.8, "chin": 18},
	"back": {"bend": [18, 30, 38, 40], "twist": 10, "rf": Vector3(-0.42, 0.20, 0.10), "lf": Vector3(0.42, 0.20, 0.20), "right": Vector3(-0.85, 1.80, 1.00), "left": Vector3(1.00, 1.75, 0.10), "open": 0.5, "spread": 0.5, "chin": 8},
	# "The Thighbone": stooped, a giant femur dragged burning out of his pyre in both fists
	# (both: the left fist so far up it); swung up beside his hood, the bone and its fire
	# growing (1.5, 2.0, 2.4); further back, up on his toes and arched, the free hand
	# marking where it goes, held shaking...
	"club0": {"bend": [36, 52, 60, 54], "twist": -14, "sink": 0.32, "rf": Vector3(-0.55, 0.20, 0.55), "lf": Vector3(0.46, 0.20, -0.45), "right": Vector3(-0.6, 0.95, 1.65), "bone": Vector3(0.45, 0.25, 0.86), "both": 0.45, "size": 1.5, "fire": 0.8, "chin": 22},
	"club1": {"bend": [-4, 2, 8, 12], "twist": -10, "bob": 0.04, "rf": Vector3(-0.5, 0.20, 0.3), "lf": Vector3(0.5, 0.20, -0.2), "right": Vector3(-1.2, 4.3, 0.8), "bone": Vector3(-0.2, 0.9, -0.25), "size": 2.0, "fire": 1.2, "left": Vector3(1.3, 2.9, 1.2), "open": 0.95, "chin": -16},
	"club2": {"bend": [-14, -12, -4, 4], "twist": -18, "bob": 0.14, "rf": Vector3(-0.5, 0.36, 0.25), "lf": Vector3(0.5, 0.36, -0.15), "right": Vector3(-1.0, 4.45, 0.0), "bone": Vector3(-0.15, 0.62, -0.77), "size": 2.4, "fire": 1.4, "left": Vector3(1.1, 3.3, 1.5), "open": 1.0, "spread": 1.0, "chin": -24, "look": 10},
	# ...brought down on the street at full reach, bent double over it, the bone cracking,
	# splinters and coals thrown and his fire thrown up off it (strike: where its far end
	# breaks on the street, set down for the quarter the page sees him from; the bone's way
	# there; the fists where that leaves them; smash: the burst there, so big); past it,
	# lower, the stump in his fists and the far half broken off lying burning (broken:
	# where, which way, its fire, its length); up with the stump; then the stump on his
	# shoulder, smoking, his other hand shaken out.
	"club_hit": {"bend": [46, 60, 64, 54], "twist": -10, "sink": 0.40, "rf": Vector3(-0.55, 0.20, 0.85), "lf": Vector3(0.5, 0.20, -0.55), "right": Vector3(-0.25, 0.8, 1.45), "strike": Vector3(-0.15, 0.15, 3.0), "bone": Vector3(0.04, -0.45, 0.89), "both": 0.55, "size": 2.4, "fire": 1.3, "smash": [Vector3(-0.15, 0.0, 3.0), 1.0], "chin": 16},
	"club_past": {"bend": [54, 66, 70, 62], "twist": -10, "sink": 0.5, "rf": Vector3(-0.58, 0.20, 0.9), "lf": Vector3(0.52, 0.20, -0.6), "right": Vector3(-0.25, 0.7, 1.5), "strike": Vector3(-0.15, 0.2, 2.1), "bone": Vector3(0.06, -0.62, 0.78), "both": 0.5, "size": 1.25, "snap": true, "fire": 0.6, "smash": [Vector3(-0.15, 0.0, 3.0), 1.5], "broken": [Vector3(0.35, 0.16, 3.25), Vector3(0.85, 0.0, 0.5), 1.0, 1.2], "chin": 22},
	"club_back": {"bend": [24, 36, 44, 42], "twist": 8, "sink": 0.12, "rf": Vector3(-0.45, 0.20, 0.3), "lf": Vector3(0.45, 0.20, -0.2), "right": Vector3(-0.95, 2.1, 1.25), "bone": Vector3(-0.05, 0.92, 0.38), "size": 1.25, "snap": true, "fire": 0.5, "left": Vector3(1.15, 1.75, 0.9), "open": 1.0, "spread": 1.0, "broken": [Vector3(0.35, 0.16, 3.25), Vector3(0.85, 0.0, 0.5), 0.7, 1.2], "chin": 10},
	"club_rest0": {"bend": [16, 28, 38, 40], "rf": Vector3(-0.42, 0.20, 0.2), "lf": Vector3(0.42, 0.20, -0.1), "right": Vector3(-1.0, 3.25, 0.7), "bone": Vector3(-0.6, 0.62, -0.5), "size": 1.25, "snap": true, "fire": 0.5, "left": Vector3(1.25, 2.05, 0.95), "open": 1.0, "spread": 1.0, "chin": 6, "look": 10},
	"club_rest1": {"bend": [17, 29, 39, 42], "bob": 0.03, "rf": Vector3(-0.42, 0.20, 0.2), "lf": Vector3(0.42, 0.20, -0.1), "right": Vector3(-1.0, 3.2, 0.7), "bone": Vector3(-0.62, 0.6, -0.5), "size": 1.25, "snap": true, "fire": 0.6, "left": Vector3(1.05, 1.6, 0.6), "open": 0.7, "spread": 0.6, "chin": 10, "look": 4},
	# "Bowl the Skull": a skull plucked burning out of his pyre (skull: in the right hand, so
	# big); held up over his grate; swung back low like a bowler's, held shaking; bowled
	# along the street on the drawing it leaves his hand (bone_burner.gd flies it from his
	# hand there); down on one knee after it; a fist shaken up at each bounce.
	"skull0": {"bend": [34, 50, 58, 52], "twist": -16, "sink": 0.30, "rf": Vector3(-0.50, 0.20, 0.55), "lf": Vector3(0.44, 0.20, -0.45), "right": Vector3(-1.1, 0.8, 2.0), "skull": 1.2, "fire": 0.6, "left": Vector3(0.75, 1.55, 0.95), "open": 0.4, "chin": 20},
	"skull1": {"bend": [0, 8, 16, 18], "rf": Vector3(-0.44, 0.20, 0.25), "lf": Vector3(0.44, 0.20, -0.15), "right": Vector3(-0.85, 4.15, 1.15), "skull": 1.45, "fire": 1.0, "left": Vector3(1.35, 2.90, 1.10), "open": 0.95, "chin": -12},
	"skull2": {"bend": [28, 40, 48, 44], "twist": -38, "sink": 0.22, "rf": Vector3(-0.5, 0.26, -0.6), "lf": Vector3(0.5, 0.20, 0.95), "right": Vector3(-1.35, 1.25, -1.35), "skull": 1.6, "fire": 1.2, "left": Vector3(1.2, 2.3, 1.5), "open": 0.9, "spread": 0.9, "chin": 4, "look": 30},
	"bowl": {"bend": [40, 52, 58, 50], "twist": 22, "sink": 0.36, "rf": Vector3(-0.5, 0.36, -0.75), "lf": Vector3(0.5, 0.20, 1.1), "right": Vector3(-0.3, 0.7, 2.1), "left": Vector3(1.3, 2.0, -0.6), "open": 0.95, "spread": 1.0, "chin": 6, "sparks": Vector3(0.0, 0.08, 1.0)},
	"bowl_past": {"kneel": true, "bend": [18, 28, 36, 34], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.42, 0.22, 0.75), "right": Vector3(-0.55, 1.05, 1.9), "left": Vector3(0.75, 1.15, 0.85), "open": 0.8, "spread": 0.8, "chin": -6},
	"bowl_back": {"kneel": true, "bend": [10, 18, 26, 26], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.42, 0.22, 0.75), "right": Vector3(-0.95, 3.1, 1.15), "left": Vector3(0.75, 1.15, 0.85), "open": 0.1, "spread": 0.3, "chin": -10},
	# The cost: bent over with his hands hung down, heaving.
	"stoop0": {"bend": [34, 48, 56, 56], "sink": 0.22, "rf": Vector3(-0.44, 0.20, 0.30), "lf": Vector3(0.44, 0.20, -0.10), "right": Vector3(-0.80, 0.95, 1.30), "left": Vector3(0.80, 1.05, 1.20), "open": 0.4, "spread": 0.5, "chin": 24},
	"stoop1": {"bend": [38, 52, 60, 62], "sink": 0.28, "rf": Vector3(-0.44, 0.20, 0.30), "lf": Vector3(0.44, 0.20, -0.10), "right": Vector3(-0.78, 0.80, 1.35), "left": Vector3(0.78, 0.92, 1.25), "open": 0.3, "spread": 0.5, "chin": 30},
	# The Barrage: both arms flung up, the bones gone up into the sky to fall burning.
	"sky0": {"bend": [-12, -16, -8, -4], "bob": 0.10, "rf": Vector3(-0.50, 0.24, 0.20), "lf": Vector3(0.50, 0.24, -0.10), "right": Vector3(-1.75, 4.95, 0.45), "left": Vector3(1.75, 4.95, 0.45), "open": 1.0, "spread": 1.0, "chin": -28},
	"sky1": {"bend": [-14, -20, -12, -8], "bob": 0.14, "rf": Vector3(-0.50, 0.24, 0.20), "lf": Vector3(0.50, 0.24, -0.10), "right": Vector3(-1.95, 4.80, 0.35), "left": Vector3(1.95, 4.80, 0.35), "open": 1.0, "spread": 1.0, "chin": -32},
	# His Ward: tall over his pyres, the bone held up burning, the free hand calling.
	"ward0": {"bend": [2, 10, 18, 20], "twist": 8, "rf": Vector3(-0.46, 0.20, 0.20), "lf": Vector3(0.46, 0.20, -0.10), "right": Vector3(-0.85, 4.05, 0.85), "bone": Vector3(0.0, 1.0, 0.1), "size": 1.15, "fire": 1.3, "left": Vector3(1.40, 2.60, 0.90), "open": 0.9, "chin": -10, "look": 8},
	"ward1": {"bend": [0, 8, 14, 16], "twist": 14, "bob": 0.05, "rf": Vector3(-0.46, 0.20, 0.20), "lf": Vector3(0.46, 0.20, -0.10), "right": Vector3(-0.80, 4.20, 0.80), "bone": Vector3(0.05, 1.0, 0.05), "size": 1.15, "fire": 1.5, "left": Vector3(1.55, 2.45, 1.00), "open": 1.0, "chin": -14, "look": 14},
	# Spent: down on his knees, the bone dropped smouldering before him.
	"spent0": {"kneel": true, "bend": [26, 42, 54, 60], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-0.75, 0.30, 1.10), "left": Vector3(0.75, 0.32, 1.05), "open": 0.5, "spread": 0.6, "chin": 34, "lie": [Vector3(-0.30, 0.12, 1.70), Vector3(1.0, 0.05, 0.3), 0.45]},
	"spent1": {"kneel": true, "bend": [30, 46, 58, 66], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-0.75, 0.28, 1.12), "left": Vector3(0.75, 0.30, 1.08), "open": 0.5, "spread": 0.6, "chin": 40, "lie": [Vector3(-0.30, 0.12, 1.70), Vector3(1.0, 0.05, 0.3), 0.6]},
	"flinch": {"bend": [-12, -6, 4, 6], "twist": 20, "rf": Vector3(-0.42, 0.20, 0.40), "lf": Vector3(0.42, 0.30, -0.30), "right": Vector3(-1.40, 3.30, 0.30), "bone": Vector3(-0.4, 0.85, -0.2), "size": 1.0, "fire": 0.7, "left": Vector3(1.40, 3.20, 0.40), "open": 0.9, "chin": -24},
	# He is struck back and the bone goes; to his knees; over on his face, the hump flat.
	"fall0": {"bend": [-18, -12, -2, 0], "twist": 16, "rf": Vector3(-0.42, 0.20, 0.50), "lf": Vector3(0.42, 0.40, 0.20), "right": Vector3(-1.50, 3.60, 0.00), "left": Vector3(1.50, 3.50, 0.10), "open": 0.9, "spread": 1.0, "chin": -28, "lie": [Vector3(-2.20, 3.30, -0.60), Vector3(-0.5, 0.6, -0.6), 0.8]},
	"kneel": {"kneel": true, "bend": [8, 18, 28, 34], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.10, 1.30, 0.60), "left": Vector3(1.10, 1.40, 0.50), "open": 0.6, "spread": 0.7, "chin": 20, "lie": [Vector3(-2.40, 0.12, 0.60), Vector3(1.0, 0.0, 0.5), 0.5]},
	"collapse": {"kneel": true, "bend": [54, 68, 76, 80], "sink": 0.30, "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.10, 0.25, 1.80), "left": Vector3(1.05, 0.25, 1.90), "open": 0.5, "spread": 0.7, "chin": 30, "lie": [Vector3(-2.40, 0.12, 0.60), Vector3(1.0, 0.0, 0.5), 0.4]},
	"fallen": {"kneel": true, "bend": [80, 88, 90, 92], "sink": 0.58, "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.40, 0.12, -0.85), "right": Vector3(-1.25, 0.20, 2.10), "left": Vector3(1.20, 0.20, 2.20), "open": 0.3, "spread": 0.8, "chin": 12, "lie": [Vector3(-2.40, 0.12, 0.60), Vector3(1.0, 0.0, 0.5), 0.3]},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in", "return_pyre":
			# Three drawings a step, the heel down with a bump; standing, the passing one.
			var i := posmod(beat / 3, 4) if stride > 0.12 else 1
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 and stride > 0.12 else Vector3.ONE]
		"entrance":
			# He plucks a burning bone out of the grate and holds it up to the street.
			if t < 0.12:
				return ["stand", 0.0, 0.6]
			if t < 0.3:
				return ["rake", 0.0, 0.6]
			if t < 0.36:
				return ["lift", 0.0, 0.6, 0.0, 0.0, JOLT]
			if t < 0.9:
				return ["raise0" if beat % 6 < 3 else "raise1", 0.0, 0.5]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["raise0" if beat % 4 < 2 else "raise1", 0.0, 0.7, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
		"rage":
			if t < 0.25:
				return ["cock", 0.0, 0.8, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			return ["cock1", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"draw_bone":
			return _draw(t, since)
		"club":
			return _club(t, since)
		"skull":
			return _bowl(t, since)
		"ward_hurl":
			return _throw(t, since, WARD_THROW)
		"hurl_bone":
			if since + _left(t, since) > 1.5 and n > 0:
				return _sky(t, since, beat)
			return _hurled(t, since)
		"club_rest":
			# The bone still down as the rest begins; past it, the far half broken off; up
			# with the stump (a jolt); then the stump on his shoulder, smoking, his other hand
			# shaken out, by turns; up for the walk.
			if n < 1:
				return ["club_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if n < 3:
				return ["club_past", 0.0, 1.0]
			if n < 6:
				return ["club_back", 0.0, 1.0, 0.0, 0.0, JOLT if n == 3 else Vector3.ONE]
			if _left(t, since) < 0.17:
				return ["back", 0.0, 0.6]
			return ["club_rest%d" % posmod((n - 6) / 3, 2), 0.0, 0.6]
		"skull_rest":
			# On one knee watching it go, a fist shaken up as it bounces (bone_burner.gd
			# BOUNCE, 0.25 s); up at the last.
			if n > 0 and _left(t, since) < 0.17:
				return ["back", 0.0, 0.6]
			if (n >= 3 and n < 5) or (n >= 6 and n < 8):
				return ["bowl_back", 0.0, 1.0, 0.0, 0.0, JOLT if n == 3 or n == 6 else Vector3.ONE]
			return ["bowl_past", 0.0, 1.0]
		"recover":
			# The cost, open: past the throw, then bent over heaving; up again at the last.
			if n < 1:
				return ["follow", 0.0, 0.8, 0.0, 0.0, Vector3(1.05, 0.92, 1.05)]
			var left := _left(t, since)
			if n < 3 or left < 0.17:
				return ["back", 0.0, 0.6]
			return ["stoop%d" % posmod((n - 3) / 5, 2), 0.0, 0.5, 0.0, 0.0, Vector3(1.04, 0.94, 1.04) if n == 3 else Vector3.ONE]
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


## Drawing the bone (bone_burner.gd: `draw_bone`, 0.78 s; the bone is hurled as
## `hurl_bone` begins): down into the pyre, up out of it, wound back in two steps that
## each land with a jolt, the last held shaking.
static func _draw(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["rake", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.042:
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08)] if since + left > 1.2 else ["cock1", 0.0, 1.0, 0.0, 0.0, SHAKE]
	return _wind(n, left)


## The wind-up's steps, by what is left of it.
static func _wind(n: int, left: float) -> Array:
	if left < 0.34:
		var first := left > 0.25
		return ["cock1", 0.0, 1.0, 0.0, 0.0, JOLT if first else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if left < 0.5:
		return ["cock", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.42 else Vector3.ONE]
	if left < 0.62:
		return ["lift", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.54 else Vector3.ONE]
	return ["rake", 0.0, 1.0]


## A whole throw on one blow (his Ward's volleys on `ward_hurl`): plucked, wound back,
## hurled on the drawing it leaves his hand (`at` of the blow), past, back.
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
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if past < 0.042 else Vector3.ONE]
	if past < 0.3:
		return ["follow", 0.0, 1.0]
	return ["back", 0.0, 0.8]


## "The Thighbone" (bone_burner.gd: `club`, 1.4 s, the circle biting as it ends): a giant
## femur dragged burning out of his pyre in both fists, raised over his grate and then
## further, the bone and its fire growing at each step (each landing with a jolt), the last
## held shaking; brought down on the street on the drawing the circle bites.
static func _club(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["club0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var left := length - since
	if left < 0.125:
		return ["club_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08) if left < 0.042 else Vector3.ONE]
	var steps := [["club0", 0.0], ["club1", length - 0.85], ["club2", length - 0.45]]
	var step := 0
	for i in steps.size():
		if since >= float(steps[i][1]):
			step = i
	# The step's first drawing: the first whose middle (figure.gd) is past its start.
	var first := ceili(float(steps[step][1]) * 12.0 - 0.5)
	return [steps[step][0], 0.0, 1.0, 0.0, 0.0, JOLT if n == first else (SHAKE if step == 2 and n % 2 == 0 else Vector3.ONE)]


## "Bowl the Skull" (bone_burner.gd: `skull`, 1.4 s; the skull leaves his hand at BOWL_AT
## of it and lands as it ends): plucked burning out of his pyre, held up over his grate,
## swung back low like a bowler's and held shaking (each step with a jolt); bowled on the
## drawing it leaves his hand; down on one knee after it.
static func _bowl(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["skull0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var at := floori((since + _left(t, since)) * BOWL_AT * 12.0)
	if n < at - 6:
		return ["skull0", 0.0, 1.0]
	if n < at - 3:
		return ["skull1", 0.0, 1.0, 0.0, 0.0, JOLT if n == at - 6 else Vector3.ONE]
	if n < at:
		return ["skull2", 0.0, 1.0, 0.0, 0.0, JOLT if n == at - 3 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if n < at + 2:
		return ["bowl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if n == at else Vector3.ONE]
	return ["bowl_past", 0.0, 1.0]


## The bone hurled (bone_burner.gd: `hurl_bone`, 0.65 s, the bones away as it begins):
## whipped over on the first drawing, past it, and back.
static func _hurled(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if n == 0 else Vector3.ONE]
	if n < 5:
		return ["follow", 0.0, 1.0]
	return ["back", 0.0, 0.8]


## The Barrage (`hurl_bone` over 2.5 s): hurled up on the first drawing, then both arms
## flung up as the fire comes down, a heave as the ring lands and as its heart does.
static func _sky(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if n == 0 else Vector3.ONE]
	if n < 4:
		return ["follow", 0.0, 1.0]
	var left := _left(t, since)
	var ring := absf(since - RING_LANDS) < 1.0 / 24.0
	var heart := left < 0.042
	return ["sky%d" % posmod(beat / 4, 2), 0.0, 0.8, 0.0, 0.0, JOLT if n == 4 or ring or heart else Vector3.ONE]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (0.95 if kneel else HIP) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.55, 0.62, 0.52, 0.30], p.bend)
	_legs(k, p, hip, kneel)
	var foot := Vector3(0, 0.12 if kneel else 0.26, -0.08)
	var h := Knife.Hide.new([foot, foot.lerp(hip, 0.5)] + pts,
		[Vector2(1.05, 0.95), Vector2(0.90, 0.80), Vector2(0.86, 0.74), Vector2(0.98, 0.82), Vector2(1.12, 0.92), Vector2(1.16, 0.96), Vector2(0.60, 0.56)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float: return 1.0 + clampf(1.0 - u / 1.6, 0.0, 1.0) * (0.09 * cos(a * 6.0 + 0.4) + 0.05 * cos(a * 4.0 + u * 2.0)) + 0.22 * smoothstep(3.4, 4.6, u) * (1.0 - smoothstep(5.4, 6.0, u)) * maxf(0.0, -cos(a)))
	k.skin(k.dark, h, 18, INK)
	if not kneel:
		k.rags(k.dark, h, 0.05, [[0.2, 0.30, 0.12], [-0.6, 0.26, 0.18], [1.1, 0.34, 0.30], [-1.4, 0.30, 0.24], [2.2, 0.32, 0.40], [3.0, 0.26, 0.30], [3.7, 0.30, 0.44], [4.6, 0.34, 0.26], [5.4, 0.28, 0.36]], INK, 0.35)
	# The light: down his lit side, along the hump, behind; a burn down the front.
	for c: Array in [[3.9, 1.05, 1.1, 0.75, 0.11], [5.2, 0.7, 3.9, 1.5, 0.08], [3.5, -1.15, 1.4, -0.9, 0.07], [4.6, PI - 0.3, 2.6, PI - 0.1, 0.09], [1.8, 0.35, 0.2, 0.42, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_apron(k, h)
	_rack(k, h)
	_hood(k, h, pts, p, quarter)
	_arms(k, h, p, quarter)
	if p.has("sparks"):
		# Sparks off the thrown bone, flying on after it out of his hand.
		var way: Vector3 = p.sparks
		var hand: Vector3 = p.right
		for c: Array in [[0.5, 0.2, 0.09], [0.95, -0.25, 0.07], [1.45, 0.1, 0.05]]:
			var at := hand + way.normalized() * float(c[0]) + Vector3.RIGHT * float(c[1])
			k.sliver(at - way.normalized() * 0.28, at, float(c[2]), Vector3.UP, TRIM)
	if p.has("lie"):
		var lie: Array = p.lie
		var way: Vector3 = lie[1]
		bone(k, lie[0], way.normalized(), 1.0)
		if float(lie[2]) > 0.0:
			flame(k, lie[0] + way.normalized() * 0.9, float(lie[2]), Vector3.ZERO, 0.0)
	if p.has("smash"):
		var smash: Array = p.smash
		_smash(k, smash[0], float(smash[1]), quarter)
	if p.has("broken"):
		# "The Thighbone": its far half, broken off, lying burning on the street where the
		# page sees the street from this quarter (_ground), the break toward him.
		var gone: Array = p.broken
		var lies := _ground(gone[1], quarter).normalized()
		var long := float(gone[3])
		var at := _ground(gone[0], quarter)
		bone(k, at, -lies, long, false)
		if float(gone[2]) > 0.0:
			flame(k, at + lies * 0.4 * long, 0.6 * float(gone[2]), Vector3.ZERO, long, _eye(quarter))
	return k


## Boots wrapped in rags under the robe; a kneeling one has its shin flat behind him.
static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = p.get("rf" if s == 0 else "lf", Vector3(side * 0.36, 0.2, 0.0))
		var hj := hip + Vector3(side * 0.30, -0.08, 0.0)
		var bend := Vector3(0, (0.6 if kneel else -0.12), 1.0)
		var knee := k.limb(k.dark, hj, ankle, Vector2(0.92, 0.9), bend, [0.28, 0.25, 0.22, 0.2, 0.2], INK, 6)
		var fwd := Vector3(side * 0.1, 0.0, 1.0).normalized()
		var toe: Vector3
		if kneel and ankle.z < 0.0:
			toe = ankle + Vector3(0, -0.06, -0.34)
		elif ankle.y > 0.28:
			toe = ankle + fwd * 0.30 + Vector3.DOWN * minf(0.24, ankle.y - 0.06)
		else:
			toe = Vector3(ankle.x, 0.08, ankle.z) + fwd * 0.44
		k.dark.tube([ankle - fwd * 0.12 + Vector3.DOWN * 0.08, ankle + fwd * 0.08, toe], [0.16, 0.18, 0.11], INK, 6)
		# The wrappings, lit.
		k.sliver(knee.lerp(ankle, 0.55) + fwd * 0.2 + Vector3.LEFT * side * 0.05, knee.lerp(ankle, 0.75) + fwd * 0.2 + Vector3.RIGHT * side * 0.05, 0.05, fwd, BONE)


## The burner's leather apron down his front, scorched through.
static func _apron(k: Knife, h: Knife.Hide) -> void:
	var linen := [h.at(4.2, 0.05, 0.06), h.at(3.3, 0.0, 0.08), h.at(2.3, 0.0, 0.10), h.at(1.2, 0.02, 0.12), h.at(0.35, 0.04, 0.14)]
	k.strap(k.pale, linen, [0.28, 0.34, 0.38, 0.42, 0.40], 0.08, Vector3.BACK, LINEN)
	for c: Array in [[3.0, 0.12, 0.42], [2.0, -0.18, 0.34], [1.1, 0.16, 0.5]]:
		var from := h.at(float(c[0]), float(c[1]), 0.2)
		k.sliver(from, from + Vector3(0.1, -float(c[2]), 0.04), 0.09, Vector3.BACK, INK)


## Three bones racked upright across his shoulders on a strap.
static func _rack(k: Knife, h: Knife.Hide) -> void:
	var strap := []
	for i in 7:
		strap.append(h.at(4.95, lerpf(-1.25, 1.25, i / 6.0), 0.05))
	k.strap(k.pale, strap, Knife.taper(0.08, 0.1, 7), 0.05, Vector3.UP, LINEN)
	for c: Array in [[-0.85, 0.46, -0.2], [0.0, 0.52, 0.05], [0.85, 0.44, 0.25]]:
		var at := h.at(5.0, float(c[0]), 0.1)
		var way := (h.turn(5.0).y + h.out(5.0, float(c[0])) * 0.25 + Vector3.RIGHT * float(c[2])).normalized()
		bone(k, at + way * 0.2, way, float(c[1]))


## The hood: a great hump rising off his back and bent over like a kiln's dome, its lip
## low over the grate; the grate his face, four staves across two bent rails, the dark
## behind them, the light along the hump's crown. Cut for a quarter (AIMED), the hood is
## turned over his shoulder to the page that sees him, as far as a neck goes, so that the
## grate shows past the hump.
static func _hood(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary, quarter := 0) -> void:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", 0.0))))
	var body := flat
	# Seen from behind, the head is put out past the hump and up over it.
	var past := 0.0
	if quarter != 0:
		var e := _eye(quarter)
		var page := Vector3(e.x, 0.0, e.z).normalized()
		var turn := atan2(body.cross(page).y, body.dot(page))
		if absf(turn) > 2.6:
			# Seen from behind: over his left shoulder, his lit side.
			turn = absf(turn)
		flat = body.rotated(Vector3.UP, clampf(turn * 0.85, -2.5, 2.5))
		past = clampf(-body.dot(page), 0.0, 1.0)
	var left := Vector3.UP.cross(flat)
	var side := Vector3.UP.cross(body)
	var lean := f.y
	var back := h.middle(4.6) - body * 0.55
	var crown := neck + Vector3.UP * 0.66 + (body + flat).normalized() * 0.05 + lean * 0.12
	var brow := neck + Vector3.UP * (0.55 + 0.6 * past) + flat * (0.72 + 0.8 * past)
	k.dark.tube([back, back.lerp(crown, 0.55) - body * 0.25 + Vector3.UP * 0.15, crown, crown.lerp(brow, 0.6) + Vector3.UP * 0.12, brow, brow + flat * 0.12 - Vector3.UP * 0.35],
		[0.98, 1.05, 0.95, 0.74, 0.52, 0.22], INK, 12)
	# The light along the crown of the hump on his lit side, two cuts, not alike.
	k.sliver(back.lerp(crown, 0.35) + side * 0.62 + Vector3.UP * 0.86, crown + side * 0.42 + Vector3.UP * 0.92 + body * 0.15, 0.13, Vector3.UP, BONE, Vector3.UP * 0.1)
	k.sliver(crown + left * 0.3 + Vector3.UP * 0.9 + flat * 0.4, brow + left * 0.22 + Vector3.UP * 0.5 + flat * 0.1, 0.075, Vector3.UP, BONE, Vector3.UP * 0.06)
	k.sliver(back.lerp(crown, 0.3) - side * 0.75 + Vector3.UP * 0.75, back.lerp(crown, 0.7) - side * 0.6 + Vector3.UP * 0.86, 0.05, Vector3.UP, BONE)
	# The grate, looking up the page.
	var tip := deg_to_rad(38.0 + 25.0 * past - float(p.get("chin", 0.0)))
	var face := flat * cos(tip) + Vector3.UP * sin(tip)
	var up := left.cross(face).normalized() * -1.0
	var mid := neck + flat * (0.70 + 0.8 * past) + Vector3.UP * (0.12 + 0.6 * past)
	k.dark.tube([mid - face * 0.35, mid + face * 0.05], [0.74, 0.70], INK, 10)
	var front := mid + face * 0.12
	for c: Array in [[-0.52, 0.48], [-0.17, 0.64], [0.17, 0.62], [0.52, 0.46]]:
		var x := float(c[0])
		var y := float(c[1])
		var at := front + left * x - face * x * x * 0.5
		k.pale.tube([at - up * y + face * 0.02, at, at + up * y * 0.95 - face * 0.03], [0.055, 0.075, 0.05], LINEN, 5)
	for y: float in [-0.3, 0.24]:
		var rail := front + up * y + face * 0.04
		k.pale.tube([rail - left * 0.7 - face * 0.24, rail - left * 0.3, rail + left * 0.3, rail + left * 0.7 - face * 0.24], [0.05, 0.07, 0.07, 0.05], BONE, 5)
	# The hood's seams down over the hump, cut by hand.
	for c: Array in [[0.55, 0.06], [-0.35, 0.045]]:
		var s := float(c[0])
		var path := [brow + left * s * 0.55 + Vector3.UP * 0.55, crown + side * s * 0.75 + Vector3.UP * 0.88, back.lerp(crown, 0.5) + side * s * 0.9 + Vector3.UP * 0.82 - body * 0.3, back + side * s * 0.85 + Vector3.UP * 0.55 - body * 0.5]
		k.strap(k.marks, path, [0.005, float(c[1]), float(c[1]) * 0.8, 0.005], 0.02, Vector3.UP, BONE)
	# A glow down in the kiln, in the enemy's ink, between the staves.
	k.marks.gem(front - face * 0.02 - up * 0.36, face, 0.13, TRIM)


## Long arms in ragged black sleeves and bare bone hands; the bone in the right fist (both:
## the left fist on it too, so far up it), or a skull (skull: so big). strike: the bone
## brought down with its far end on the street there, set down for the quarter the page
## sees him from (_ground), its way `bone` on the street; the fists go where that leaves
## them.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, quarter := 0) -> void:
	var f := h.turn(4.6)
	var eye := _eye(quarter)
	var size: float = p.get("size", 1.0)
	var fist: Vector3 = p.right
	var axis := Vector3.UP
	if p.has("bone"):
		axis = (p.bone as Vector3).normalized()
	if p.has("strike"):
		axis = _ground(axis, quarter).normalized()
		fist = _ground(p.strike, quarter) - axis * (0.1 + 0.95 * size)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = fist
		if s == 1:
			to = fist + axis * float(p.both) if p.has("both") else p.left
		var from := h.at(5.0, side * PI * 0.5, -0.16)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.2 + f.z * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(0.98, 0.94), bend, [0.27, 0.24, 0.21, 0.19, 0.20], INK, 7)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = lit.normalized() if lit.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.2) + lit * 0.22, elbow + lit * 0.2, 0.06, lit)
		# The sleeve's ragged end.
		var cuff := elbow.lerp(to, 0.78)
		k.dark.tube([cuff - way * 0.05, cuff + way * 0.08], [0.25, 0.27], INK, 6)
		var holding := s == 0 and p.has("bone")
		if holding:
			k.hand(k.pale, to + way * 0.06, way, lit, 0.9, 0.9, BONE, 0.1, side)
			bone(k, to + axis * (0.1 + 0.45 * size), axis, size, not p.has("snap"))
			if float(p.get("fire", 0.0)) > 0.0:
				flame(k, to + axis * (0.1 + 0.95 * size), float(p.fire), axis * 0.25, size, eye)
		elif s == 1 and p.has("both"):
			k.hand(k.pale, to + way * 0.06, way, lit, 0.9, 0.9, BONE, 0.1, side)
		elif s == 0 and p.has("skull"):
			# Clawed round the back of it, held out to the page.
			var big := float(p.skull)
			k.hand(k.pale, to + way * 0.06, way, lit, 1.0, 0.55, BONE, 0.6, side)
			skull(k, to + way * 0.36 * big + eye * 0.12 * big, eye, big, float(p.get("fire", 0.0)))
		else:
			k.hand(k.pale, to + way * 0.06, way, lit, 1.0, 1.0 - float(p.get("open", 0.6)), BONE, float(p.get("spread", 0.35)), side)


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
## root; never red. `wind` leans it; `size` scales it; the ink and the heart are cut on
## the side the page sees (`eye`).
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


## "The Thighbone": where it broke on the street (`at`, on the street before him, `big` so
## much): the street starred round it, splinters of the bone flung up and out, coals in
## black and in the enemy's ink scattered, and his black fire thrown up off it. Set down
## for the quarter the page sees him from (_ground).
static func _smash(k: Knife, at: Vector3, big: float, q: int) -> void:
	var foot := Vector3(at.x, 0.04, at.z)
	var eye := _eye(q)
	for c: Array in [[0.3, 1.5, 0.17], [1.15, 0.95, 0.12], [2.0, 1.7, 0.19], [2.85, 0.9, 0.12], [3.7, 1.4, 0.16], [4.6, 1.05, 0.13], [5.45, 1.6, 0.18]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var across := Vector3(-dir.z, 0.0, dir.x) * float(c[2]) * big
		var root := foot + dir * 0.3 * big
		k.dark.tri(_ground(root - across, q), _ground(root + across, q), _ground(foot + dir * float(c[1]) * big, q), INK, _ground(foot + Vector3.DOWN, q))
	for c: Array in [[0.6, 0.9, 1.2, 0.075], [1.9, 1.2, 0.8, 0.06], [2.6, 0.6, 1.5, 0.085], [3.9, 1.1, 1.0, 0.065], [5.1, 0.8, 1.3, 0.07]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var from := foot + dir * 0.3 * big + Vector3.UP * 0.2
		var to := from + (dir * float(c[1]) + Vector3.UP * float(c[2])) * 0.75 * big
		k.pale.tube([_ground(from, q), _ground(from.lerp(to, 0.5), q), _ground(to, q)], [float(c[3]) * big, float(c[3]) * 0.8 * big, 0.004], BONE, 4)
	for c: Array in [[0.95, 1.35, 0.11], [2.3, 1.65, 0.09], [3.3, 1.15, 0.12], [4.35, 1.8, 0.08], [5.8, 1.25, 0.1]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		k.dark.gem(_ground(foot + dir * float(c[1]) * big + Vector3.UP * 0.1, q), eye, float(c[2]) * big, INK)
	for c: Array in [[0.4, 0.8, 0.08], [1.6, 1.9, 0.07], [3.0, 0.75, 0.09], [4.9, 1.5, 0.07]]:
		var dir := Vector3(cos(c[0]), 0.0, sin(c[0]))
		k.marks.gem(_ground(foot + dir * float(c[1]) * big + Vector3.UP * 0.12, q), eye, float(c[2]) * big, TRIM)
	flame(k, _ground(foot, q), 0.75 * big, Vector3.ZERO, big, eye)


## A skull out of his pyre ("Bowl the Skull"; the token `skull`, flown at twice life): bone
## in its ink line, 0.65 across at `size` 1, glaring out of slanted sockets lit in the
## enemy's ink, a crack over its brow, its jaw clenched on its teeth; burning at the crown
## with his black fire (`fire` so much). It faces `face`.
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
		k.marks.gem(xf * Vector3(0.21 * m, -0.02, 0.29), face, 0.06 * s, TRIM)
	k.plate(k.marks, [Vector2(-0.07, -0.16), Vector2(0.0, -0.13), Vector2(0.07, -0.16), Vector2(0.04, -0.27), Vector2(0.0, -0.30), Vector2(-0.04, -0.27)], front, 0.04, INK, INK)
	for x: float in [-0.15, -0.075, 0.0, 0.075, 0.15]:
		k.sliver(xf * Vector3(x, -0.35, 0.27), xf * Vector3(x * 1.05, -0.47, 0.27), 0.022 * s, face, INK)
		k.sliver(xf * Vector3(x * 0.95, -0.52, 0.14), xf * Vector3(x * 0.9, -0.62, 0.14), 0.02 * s, face, INK)
	k.sliver(xf * Vector3(-0.23, -0.49, 0.27), xf * Vector3(0.23, -0.49, 0.27), 0.03 * s, face, INK)
	# A crack down from the crown; the shade under the cheek on his unlit side, cut.
	k.sliver(xf * Vector3(0.06, 0.62, 0.26), xf * Vector3(0.17, 0.40, 0.27), 0.03 * s, face, INK)
	k.sliver(xf * Vector3(0.17, 0.40, 0.27), xf * Vector3(0.10, 0.26, 0.27), 0.025 * s, face, INK)
	k.sliver(xf * Vector3(0.44, 0.30, 0.25), xf * Vector3(0.45, -0.06, 0.25), 0.05 * s, face, INK, xf.basis.x * 0.02)
	k.sliver(xf * Vector3(0.40, -0.14, 0.26), xf * Vector3(0.24, -0.27, 0.26), 0.035 * s, face, INK)
	if fire > 0.0:
		flame(k, xf * Vector3(0.0, 0.5, -0.05), 0.45 * fire * size, Vector3.ZERO, size, face)


## His burning bone as it flies (the token `bone`, at 1.8 times: hurled and in his Ward's
## volleys, bone_burner.gd; in his Barrage's fire, barrage.gd): a thighbone a metre long,
## its far knuckle alight with his black fire. It faces +z (the page).
static func thrown_bone(k: Knife) -> void:
	var way := Vector3(0.94, 0.34, 0.0)
	bone(k, -way * 0.12, way, 1.0)
	flame(k, way * 0.36, 0.42, way * 0.2, 1.0, Vector3.BACK)
