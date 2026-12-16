extends RefCounted
## The Plague Doctor, cut after the user's own drawing (docs/reference/woodcut/
## plague_doctor_by_the_user.webp): a mound of cape over a long waxed coat, a wide
## brim pulled down over a beak that hooks like a bird's, one narrow eye of the
## enemy's ink under it, a plain staff in one glove and a corked flask of the
## enemy's ink hanging from the other. He does not walk, he is carried by his hem
## and goes on his staff; the coat opens like a mouth and the lining of it is bone.
## Right is -X. Vectors are metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const DARK := Knife.DARK
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.13
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"throw": false, "after": false, "settle0": false, "settle1": false, "reach": false, "lancet": false, "lancet1": false, "lancet2": false, "gape0": false, "gape0b": false, "gape1": false, "gape1b": false, "gape2": false, "gape2b": false, "gape_shut": false, "lance_cock0": false, "lance_cock0b": false, "lance_cock1": false, "lance_cock1b": false, "lance_lunge": false, "lance_back0": false, "lance_back1": false}
## The drawings in which his eye glints, once as the blow begins (figure.gd).
const GLINT := ["wide", "wide1", "aloft1", "seep2", "draw", "lancet1", "lance_cock1", "gape2"]
## Eight, as the gallery's places beside the townsfolk are eight (gallery.gd `_beside`).
const SHOWN := ["burst", "walk0", "aloft1", "throw", "gape2", "spent0", "lance_lunge", "lancet"]
## Actions whose first drawing is a contact (figure.gd, once the Town's behaviour
## reads it), and those a bite cannot shake.
const BLOWS := ["vapour_rest", "gape_rest", "lance", "lance_rest", "dose"]
const BRACED := ["gape", "lance"]

## bend: waist, chest, shoulder, neck. hem: how wide the coat stands. wing: he
## holds it out by the hands. beak: degrees down; jaw: how far it is open; look:
## degrees the head is turned to his right. staff: the way the staff runs up from
## its foot. bare: the flask has left his hand; fsize: how big the flask is drawn.
## seep: how far his smoke has spilled from the hem, 1 at the vapour's edge.
const POSES := {
	# He goes on his staff: it is planted ahead, he swings up past it, it is left
	# behind, and it is swung on.
	"walk0": {"bend": [4, 14, 32, 54], "twist": -8, "hem": 1.24, "trail": -0.38, "bob": -0.04, "right": Vector3(-0.72, 2.45, 0.80), "left": Vector3(0.95, 2.55, 1.35), "beak": 28, "staff": Vector3(0.10, 1.0, -0.38), "swing": 0.30},
	"walk1": {"bend": [12, 24, 40, 62], "twist": -2, "hem": 1.12, "trail": -0.50, "bob": 0.15, "right": Vector3(-0.70, 2.60, 0.90), "left": Vector3(0.95, 2.35, 0.70), "beak": 24, "staff": Vector3(0.12, 1.0, 0.06), "swing": 0.08, "look": -18},
	"walk2": {"bend": [16, 28, 44, 64], "twist": 8, "hem": 1.26, "trail": -0.22, "bob": -0.06, "right": Vector3(-0.72, 2.25, 0.95), "left": Vector3(0.95, 2.20, 0.35), "beak": 34, "staff": Vector3(0.14, 1.0, 0.42), "swing": -0.28},
	"walk3": {"bend": [8, 18, 36, 58], "twist": 3, "hem": 1.15, "trail": -0.42, "bob": 0.08, "right": Vector3(-0.70, 2.40, 0.85), "left": Vector3(0.95, 2.60, 0.95), "beak": 28, "staff": Vector3(0.12, 1.0, -0.10), "swing": -0.06, "look": -8},
	# Stood on his staff, the beak turning from one of you to the next.
	"stand0": {"bend": [6, 14, 30, 50], "twist": -6, "hem": 1.2, "trail": -0.25, "right": Vector3(-0.72, 2.3, 0.8), "left": Vector3(0.85, 2.9, 0.9), "beak": 34, "staff": Vector3(0.05, 1.0, -0.10), "look": -36},
	"stand1": {"bend": [10, 20, 38, 62], "twist": 4, "hem": 1.22, "trail": -0.25, "sink": 0.05, "right": Vector3(-0.75, 2.25, 0.85), "left": Vector3(0.85, 2.85, 0.95), "beak": 48, "jaw": 10, "staff": Vector3(0.05, 1.0, -0.12), "look": 8},
	# The curtain: shut to the beak, thrown open, and down he goes to the house.
	"bud": {"bend": [-2, 2, 14, 34], "hem": 1.05, "bud": true, "right": Vector3(-0.35, 3.0, 1.0), "left": Vector3(0.40, 2.8, 1.05), "beak": 46, "staff": Vector3(-0.06, 1.0, 0.05), "swing": 0.0},
	# The vapour: shut and sinking, the coat cracked open in three steps with his
	# smoke spilling further at each, and flung wide as the ring it fills.
	"bud1": {"bend": [8, 14, 26, 46], "hem": 1.0, "bud": true, "sink": 0.28, "right": Vector3(-0.30, 2.75, 1.0), "left": Vector3(0.35, 2.55, 1.05), "beak": 58, "staff": Vector3(-0.06, 1.0, 0.05)},
	"seep0": {"bend": [-2, 0, 10, 28], "hem": 0.9, "wing": true, "sink": 0.18, "right": Vector3(-1.3, 3.2, 0.75), "left": Vector3(1.2, 3.0, 0.85), "beak": 40, "jaw": 10, "staff": Vector3(0.2, 1.0, 0.05), "seep": 0.15},
	"seep1": {"bend": [-6, -6, 4, 20], "hem": 0.84, "wing": true, "sink": 0.1, "right": Vector3(-2.1, 3.6, 0.5), "left": Vector3(2.0, 3.4, 0.6), "beak": 24, "jaw": 20, "look": -14, "staff": Vector3(0.35, 1.0, 0.05), "seep": 0.4},
	"seep2": {"bend": [-10, -12, -4, 10], "hem": 0.8, "wing": true, "right": Vector3(-2.8, 4.1, 0.3), "left": Vector3(2.7, 3.8, 0.35), "beak": 8, "jaw": 32, "look": -20, "staff": Vector3(0.5, 1.0, 0.05), "seep": 0.7},
	"burst": {"bend": [-14, -18, -10, 4], "hem": 0.75, "wing": true, "bob": 0.12, "right": Vector3(-4.7, 3.6, 0.7), "left": Vector3(4.5, 3.3, 0.8), "beak": -16, "jaw": 60, "look": -6, "staff": Vector3(0.7, 1.0, 0.0), "seep": 1.0},
	"wide": {"bend": [-8, -10, -2, 12], "hem": 0.78, "wing": true, "right": Vector3(-3.3, 4.55, 0.15), "left": Vector3(3.15, 3.65, 0.25), "beak": -4, "jaw": 34, "look": -20, "staff": Vector3(0.55, 1.0, 0.05), "swing": 0.5},
	"wide1": {"bend": [-12, -14, -6, 8], "hem": 0.78, "wing": true, "right": Vector3(-3.5, 4.15, 0.0), "left": Vector3(3.0, 4.0, 0.1), "beak": -12, "jaw": 50, "look": -10, "staff": Vector3(0.62, 1.0, 0.0), "swing": 0.2},
	"bow0": {"bend": [26, 44, 62, 80], "hem": 0.95, "wing": true, "right": Vector3(-2.6, 2.6, -1.0), "left": Vector3(1.0, 1.6, 1.9), "beak": 60, "staff": Vector3(0.05, 1.0, 0.25), "swing": 0.0},
	"bow1": {"bend": [52, 78, 94, 104], "hem": 1.0, "wing": true, "sink": 0.25, "right": Vector3(-3.0, 2.9, -1.1), "left": Vector3(1.3, 0.75, 2.35), "beak": 92, "staff": Vector3(0.1, 1.0, -0.3), "swing": 0.1},
	"bow2": {"bend": [58, 86, 102, 112], "hem": 1.0, "wing": true, "sink": 0.35, "right": Vector3(-3.1, 2.6, -1.0), "left": Vector3(1.4, 0.6, 2.3), "beak": 98, "staff": Vector3(0.1, 1.0, -0.36), "swing": -0.1},
	# The flask.
	"pour": {"bend": [10, 24, 38, 54], "twist": -30, "hem": 1.15, "right": Vector3(-1.2, 1.7, 0.4), "left": Vector3(0.95, 2.6, 1.1), "beak": 44, "flask": true, "staff": Vector3(0.2, 1.0, 0.2), "swing": 0.15},
	# Held up and back, the flask bigger the longer he holds it.
	"aloft": {"bend": [-16, -22, -12, 6], "twist": -38, "hem": 1.05, "trail": -0.2, "right": Vector3(-1.75, 4.25, -0.45), "left": Vector3(1.75, 3.0, 1.35), "beak": 0, "jaw": 20, "fsize": 1.55, "look": -26, "staff": Vector3(0.45, 1.0, 0.35), "swing": 0.45},
	"aloft1": {"bend": [-22, -28, -18, 2], "twist": -46, "hem": 1.0, "trail": -0.25, "bob": 0.05, "right": Vector3(-1.9, 4.6, -0.8), "left": Vector3(1.9, 3.1, 1.5), "beak": -6, "jaw": 26, "fsize": 1.9, "look": -30, "staff": Vector3(0.5, 1.0, 0.4)},
	"throw": {"bare": true, "bend": [24, 46, 66, 78], "twist": 42, "hem": 1.15, "trail": 0.3, "right": Vector3(0.35, 2.1, 2.75), "left": Vector3(1.9, 2.5, -1.2), "beak": 50, "jaw": 24, "staff": Vector3(0.3, 1.0, -0.5), "swing": -0.6},
	"after": {"bare": true, "bend": [30, 54, 72, 84], "twist": 56, "hem": 1.15, "trail": 0.25, "right": Vector3(1.35, 1.35, 2.1), "left": Vector3(1.9, 2.9, -1.2), "beak": 56, "staff": Vector3(0.3, 1.0, -0.45), "swing": -0.2},
	# Two drawings back to his feet: the throw is not undone in one.
	"settle0": {"bare": true, "bend": [24, 44, 62, 76], "twist": 34, "hem": 1.15, "trail": 0.1, "right": Vector3(0.9, 1.7, 1.6), "left": Vector3(1.7, 2.7, -0.6), "beak": 48, "staff": Vector3(0.25, 1.0, -0.25)},
	"settle1": {"bare": true, "bend": [14, 28, 44, 64], "twist": 12, "hem": 1.18, "trail": -0.1, "bob": 0.04, "right": Vector3(-0.4, 2.0, 1.1), "left": Vector3(1.2, 2.6, 0.4), "beak": 38, "staff": Vector3(0.15, 1.0, 0.0)},
	# The lancet, reaching further than an arm does: drawn, raised, the cut, the
	# drain held in two drawings, and the blood taken.
	"reach": {"bend": [12, 26, 44, 60], "twist": 10, "hem": 1.12, "trail": 0.2, "right": Vector3(-0.45, 2.9, 2.2), "left": Vector3(1.7, 3.2, -0.4), "beak": 36, "jaw": 12, "blade": Vector3(0.0, 0.75, 0.65), "staff": Vector3(0.3, 1.0, -0.3), "look": -10},
	"lancet": {"bend": [30, 52, 70, 78], "twist": 22, "hem": 1.1, "trail": 0.35, "right": Vector3(-0.35, 2.1, 3.0), "left": Vector3(1.9, 3.4, -0.6), "beak": 44, "jaw": 30, "blade": Vector3(0.05, -0.28, 1), "staff": Vector3(0.35, 1.0, -0.4), "swing": -0.5},
	"lancet1": {"bend": [22, 40, 58, 70], "twist": 12, "hem": 1.1, "trail": 0.2, "right": Vector3(-0.55, 2.4, 2.55), "left": Vector3(1.8, 3.7, -0.5), "beak": 36, "jaw": 44, "blade": Vector3(0.10, 0.05, 1), "staff": Vector3(0.3, 1.0, -0.3), "swing": 0.3},
	"lancet2": {"bend": [24, 44, 62, 72], "twist": 16, "hem": 1.12, "trail": 0.25, "right": Vector3(-0.5, 2.25, 2.7), "left": Vector3(1.4, 3.9, 0.3), "beak": 42, "jaw": 52, "blade": Vector3(0.08, -0.1, 1), "staff": Vector3(0.32, 1.0, -0.35), "look": -4},
	"swell": {"bend": [-14, -20, -10, 8], "twist": -4, "hem": 1.3, "bob": 0.12, "trail": -0.2, "right": Vector3(-1.2, 2.6, 0.9), "left": Vector3(1.3, 3.2, 0.6), "beak": 6, "jaw": 36, "blade": Vector3(-0.3, 0.95, 0.1), "staff": Vector3(0.1, 1.0, 0.1), "look": -20},
	"draw": {"bend": [-8, -6, 8, 28], "twist": -26, "hem": 1.1, "right": Vector3(-1.0, 3.5, -0.4), "left": Vector3(0.95, 2.9, 1.3), "beak": 24, "blade": Vector3(-0.35, 0.9, 0.2), "look": -22, "staff": Vector3(0.05, 1.0, 0.25), "swing": 0.0},
	# The coat's bite: the coat opened like jaws in three steps, the beak raised as
	# the upper one, the skirts thrown out further at each until their hem is on the
	# arc's edge; slammed shut across it, bent into it; tangled in it, wriggling;
	# shaken loose.
	"gape0": {"bend": [-4, -6, 2, 16], "hem": 0.9, "wing": true, "sink": 0.1, "right": Vector3(-1.7, 3.1, 1.6), "left": Vector3(1.6, 3.0, 1.7), "skirt": 1.2, "beak": 12, "jaw": 30, "look": -8, "staff": Vector3(0.3, 1.0, 0.1)},
	"gape0b": {"bend": [-6, -8, 0, 14], "hem": 0.9, "wing": true, "sink": 0.12, "right": Vector3(-1.75, 3.15, 1.55), "left": Vector3(1.62, 3.05, 1.68), "skirt": 1.3, "beak": 8, "jaw": 34, "look": -10, "staff": Vector3(0.32, 1.0, 0.1)},
	"gape1": {"bend": [-8, -12, -4, 10], "hem": 0.86, "wing": true, "sink": 0.16, "right": Vector3(-2.4, 2.9, 2.5), "left": Vector3(2.3, 2.8, 2.6), "skirt": 2.2, "beak": 0, "jaw": 46, "look": -6, "staff": Vector3(0.4, 1.0, 0.15)},
	"gape1b": {"bend": [-10, -14, -6, 8], "hem": 0.86, "wing": true, "sink": 0.18, "right": Vector3(-2.45, 2.95, 2.45), "left": Vector3(2.32, 2.85, 2.58), "skirt": 2.3, "beak": -4, "jaw": 50, "look": -8, "staff": Vector3(0.42, 1.0, 0.15)},
	"gape2": {"bend": [-12, -18, -10, 4], "hem": 0.82, "wing": true, "sink": 0.22, "right": Vector3(-3.0, 2.7, 3.4), "left": Vector3(2.9, 2.6, 3.5), "skirt": 3.2, "beak": -12, "jaw": 60, "look": -4, "staff": Vector3(0.5, 1.0, 0.2)},
	"gape2b": {"bend": [-14, -20, -12, 2], "hem": 0.82, "wing": true, "sink": 0.24, "right": Vector3(-3.05, 2.75, 3.35), "left": Vector3(2.92, 2.62, 3.48), "skirt": 3.3, "beak": -16, "jaw": 64, "look": -6, "staff": Vector3(0.52, 1.0, 0.2)},
	"gape_shut": {"bend": [40, 60, 74, 84], "hem": 0.9, "wing": true, "sink": 0.3, "right": Vector3(0.55, 1.3, 4.3), "left": Vector3(-0.5, 1.2, 4.45), "skirt": 3.6, "beak": 74, "jaw": 0, "look": 0, "staff": Vector3(-0.4, 1.0, 0.6)},
	"tangle0": {"bend": [18, 32, 50, 72], "twist": 34, "hem": 1.1, "bud": true, "sink": 0.24, "right": Vector3(0.4, 2.4, 1.1), "left": Vector3(-0.2, 2.6, 1.2), "beak": 70, "jaw": 20, "look": 30, "staff": Vector3(0.6, 1.0, 0.3), "swing": 0.4},
	"tangle1": {"bend": [-8, -4, 10, 30], "twist": -28, "hem": 1.15, "bud": true, "sink": 0.1, "right": Vector3(-0.6, 3.3, 0.9), "left": Vector3(0.5, 2.3, 1.2), "beak": 18, "jaw": 40, "look": -44, "staff": Vector3(-0.3, 1.0, 0.2), "swing": -0.4},
	"shake": {"bend": [6, 14, 26, 44], "twist": 22, "hem": 1.0, "wing": true, "bob": 0.12, "right": Vector3(-2.7, 3.5, 0.4), "left": Vector3(1.0, 2.2, 1.3), "beak": 30, "jaw": 20, "look": 20, "staff": Vector3(0.2, 1.0, 0.1), "swing": 0.6},
	# The lancet's lunge, as a fencer's: on guard with his weight on his heel and the
	# blade grown in two steps, the glint again; lunged out to the lane's end with the
	# coat flung behind; hauled back out of it in two; wiped down his sleeve.
	"lance_cock0": {"bend": [-10, -14, -4, 14], "twist": -20, "hem": 1.08, "trail": -0.5, "sink": 0.12, "right": Vector3(-0.65, 3.2, 1.45), "left": Vector3(1.6, 3.6, -0.8), "beak": 20, "jaw": 10, "look": -10, "blade": Vector3(0.05, 0.3, 1), "blade_size": 1.8, "staff": Vector3(0.3, 1.0, -0.4)},
	"lance_cock0b": {"bend": [-12, -16, -6, 12], "twist": -22, "hem": 1.08, "trail": -0.52, "sink": 0.14, "right": Vector3(-0.68, 3.22, 1.4), "left": Vector3(1.62, 3.62, -0.84), "beak": 18, "jaw": 12, "look": -12, "blade": Vector3(0.05, 0.32, 1), "blade_size": 1.85, "staff": Vector3(0.32, 1.0, -0.42)},
	"lance_cock1": {"bend": [-16, -22, -12, 6], "twist": -30, "hem": 1.05, "trail": -0.62, "sink": 0.24, "right": Vector3(-0.8, 3.3, 1.0), "left": Vector3(1.8, 3.9, -1.0), "beak": 10, "jaw": 14, "look": -14, "blade": Vector3(0.05, 0.42, 1), "blade_size": 2.6, "staff": Vector3(0.4, 1.0, -0.5)},
	"lance_cock1b": {"bend": [-18, -24, -14, 4], "twist": -32, "hem": 1.05, "trail": -0.64, "sink": 0.26, "right": Vector3(-0.82, 3.32, 0.96), "left": Vector3(1.82, 3.92, -1.04), "beak": 8, "jaw": 16, "look": -16, "blade": Vector3(0.05, 0.44, 1), "blade_size": 2.65, "staff": Vector3(0.42, 1.0, -0.52)},
	"lance_lunge": {"bend": [40, 56, 66, 72], "twist": 18, "hem": 1.2, "trail": -0.9, "sink": 0.3, "right": Vector3(-0.2, 2.1, 3.6), "left": Vector3(1.9, 3.3, -1.5), "beak": 40, "jaw": 30, "look": 4, "blade": Vector3(0, 0, 1), "blade_to": Vector3(0.0, 0.8, 6.5), "staff": Vector3(0.5, 1.0, -0.7), "swing": -0.6},
	"lance_back0": {"bend": [24, 40, 56, 66], "twist": 12, "hem": 1.15, "trail": -0.5, "sink": 0.2, "right": Vector3(-0.4, 2.4, 2.6), "left": Vector3(1.7, 3.2, -1.0), "beak": 46, "jaw": 20, "blade": Vector3(0.05, -0.2, 1), "blade_size": 1.4, "staff": Vector3(0.4, 1.0, -0.5)},
	"lance_back1": {"bend": [10, 22, 40, 56], "twist": 4, "hem": 1.15, "trail": -0.25, "sink": 0.08, "right": Vector3(-0.65, 2.6, 1.6), "left": Vector3(1.3, 3.0, -0.3), "beak": 40, "jaw": 12, "blade": Vector3(-0.2, 0.6, 0.8), "blade_size": 1.1, "staff": Vector3(0.25, 1.0, -0.25)},
	"wipe": {"bend": [6, 18, 34, 52], "twist": -18, "hem": 1.15, "trail": -0.2, "right": Vector3(0.45, 3.0, 1.05), "left": Vector3(1.25, 2.9, 0.6), "beak": 34, "jaw": 8, "look": 20, "blade": Vector3(-0.95, -0.25, 0.2), "staff": Vector3(0.2, 1.0, 0.1)},
	# The four bottles: into the coat for one, held up and back, thrown; the next
	# from the side; and spent, his gloves hanging.
	"dose_reach": {"bare": true, "bend": [18, 34, 50, 64], "twist": 24, "hem": 1.15, "right": Vector3(0.45, 2.1, 0.95), "left": Vector3(1.1, 2.8, 0.7), "beak": 52, "look": 20, "staff": Vector3(0.2, 1.0, 0.1)},
	"dose_aloft": {"bend": [-14, -20, -10, 8], "twist": -34, "hem": 1.05, "trail": -0.2, "right": Vector3(-1.7, 4.15, -0.4), "left": Vector3(1.7, 3.0, 1.3), "beak": 2, "jaw": 18, "fsize": 1.6, "look": -24, "staff": Vector3(0.45, 1.0, 0.35), "swing": 0.4},
	"dose_throw": {"bare": true, "bend": [22, 44, 64, 76], "twist": 40, "hem": 1.15, "trail": 0.3, "right": Vector3(0.3, 2.2, 2.7), "left": Vector3(1.9, 2.6, -1.1), "beak": 48, "jaw": 24, "staff": Vector3(0.3, 1.0, -0.5), "swing": -0.6},
	"dose_throw1": {"bare": true, "bend": [12, 28, 46, 62], "twist": 52, "hem": 1.2, "trail": 0.2, "right": Vector3(-2.3, 2.4, 1.7), "left": Vector3(1.7, 2.9, -0.9), "beak": 40, "jaw": 30, "look": -30, "staff": Vector3(0.3, 1.0, -0.4), "swing": 0.5},
	"dose_rest": {"bare": true, "bend": [30, 52, 74, 96], "hem": 1.25, "sink": 0.22, "right": Vector3(-0.9, 1.3, 0.8), "left": Vector3(0.9, 2.4, 0.6), "beak": 78, "jaw": 30, "open": 0.2, "staff": Vector3(0.05, 1.0, 0.1)},
	# Up off his knees on the staff with your rats on him, and the coat flung open
	# to throw them off.
	"shrug0": {"bend": [20, 40, 66, 96], "kneel": true, "sink": -0.3, "hem": 1.55, "right": Vector3(-1.4, 1.0, 1.4), "left": Vector3(1.25, 1.7, 1.1), "beak": 60, "jaw": 30, "open": 0.2, "staff": Vector3(0.1, 1.0, 0.15), "gnawers": 0.0},
	"shrug1": {"bend": [-12, -16, -8, 8], "hem": 0.85, "wing": true, "bob": 0.12, "right": Vector3(-2.9, 3.7, 0.5), "left": Vector3(2.8, 3.5, 0.6), "beak": -10, "jaw": 50, "look": 10, "staff": Vector3(0.6, 1.0, 0.0), "gnawers": 1.0},
	# Wards: shut up tight in his own weather, and it turns.
	"ward0": {"bend": [-2, 2, 12, 30], "hem": 1.15, "bud": true, "smoke": 0.0, "right": Vector3(-0.30, 3.1, 1.0), "left": Vector3(0.36, 2.9, 1.05), "beak": 34, "staff": Vector3(-0.04, 1.0, 0.04), "swing": 0.0},
	"ward1": {"bend": [2, 6, 16, 34], "hem": 1.22, "bud": true, "smoke": 0.9, "right": Vector3(-0.34, 3.0, 1.0), "left": Vector3(0.36, 3.0, 1.05), "beak": 38, "staff": Vector3(-0.04, 1.0, 0.04), "swing": 0.12},
	"ward2": {"bend": [0, 4, 14, 32], "hem": 1.18, "bud": true, "smoke": 1.8, "sink": 0.04, "right": Vector3(-0.32, 3.05, 1.0), "left": Vector3(0.36, 2.95, 1.05), "beak": 42, "staff": Vector3(-0.04, 1.0, 0.04)},
	# Spent: the coat has fallen in, the staff lies, the beak hangs.
	"spent0": {"bend": [24, 48, 78, 112], "kneel": true, "hem": 1.75, "right": Vector3(-1.45, 0.25, 1.6), "left": Vector3(1.35, 0.25, 1.75), "beak": 62, "jaw": 40, "open": 0.1, "staff": Vector3(0.55, 0.04, 1.0)},
	"spent1": {"bend": [30, 54, 84, 120], "kneel": true, "hem": 1.75, "right": Vector3(-1.50, 0.25, 1.6), "left": Vector3(1.40, 0.25, 1.75), "beak": 72, "jaw": 54, "open": 0.1, "staff": Vector3(0.55, 0.04, 1.0)},
	"flinch": {"bend": [-14, -24, -24, -12], "twist": 22, "hem": 1.25, "trail": 0.4, "right": Vector3(-1.9, 3.6, 0.6), "left": Vector3(2.0, 3.4, 0.4), "beak": -22, "jaw": 40, "open": 0.1, "look": 14, "staff": Vector3(0.6, 1.0, -0.2), "swing": 0.7},
	# The coat comes down by itself. There was not much in it.
	"fall0": {"bend": [-18, -30, -34, -30], "twist": 14, "hem": 0.95, "wing": true, "right": Vector3(-2.6, 4.7, -0.5), "left": Vector3(2.8, 4.9, -0.4), "beak": -50, "jaw": 66, "open": 0.0, "staff": Vector3(1.0, 0.5, -0.3), "swing": 1.0},
	"fall1": {"heap": 2.7, "spread": 1.35, "beak": 16, "jaw": 30},
	"fall2": {"heap": 1.35, "spread": 1.75, "beak": 64, "jaw": 10},
	"fall3": {"heap": 0.52, "spread": 2.15, "beak": 90, "jaw": 0, "shed": true},
	# Half eaten on his feast (feast.gd): the heap of his coat opened, him in it.
	"half_eaten": {"remains": "fall3"},
}


## Where the Colony bit into the heap of him: [u, a, half along, half round, depth]
## (knife.gd gnaw), up the mound and round it. The first opens his chest.
const BITES := [[1.95, 0.1, 0.62, 1.0, 0.42], [1.05, -1.0, 0.42, 0.45, 0.6], [1.0, 1.7, 0.38, 0.42, 0.55]]


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return ["stand0" if posmod(beat, 20) < 12 else "stand1", 0.0, 1.0]
			return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]
		"entrance":
			if t < 0.18:
				return ["bud", 0.0, 0.5]
			if t < 0.48:
				return ["wide" if beat % 6 < 3 else "wide1", 0.0, 0.4]
			return ["bow0" if t < 0.56 else "bow1" if t < 0.86 else "walk1", 0.0, 0.4]
		"flask":
			# Poured, held up and back while it grows, thrown, and two drawings
			# back to his feet.
			return [_flask_at(t), 0.0, 1.0]
		"dose":
			# Four bottles, one shown each 0.46 s and thrown as it is shown: the throw
			# (overhand, then from the side, by turns), into the coat for the next, held
			# up and back; after the fourth, two drawings back to his feet.
			if since >= 1.84:
				return ["after" if since < 2.0 else "settle0" if since < 2.2 else "settle1", 0.0, 1.0]
			var w := fmod(since, 0.46) / 0.46
			if w < 0.3:
				return ["dose_throw" if posmod(int(since / 0.46), 2) == 0 else "dose_throw1", 0.0, 1.0]
			return ["dose_reach" if w < 0.62 else "dose_aloft", 0.0, 1.0]
		"dose_rest":
			return ["dose_rest" if t < 0.55 else _bowed(t, beat), 0.0, 0.5]
		"gape":
			# Shut and sinking; the coat opened like jaws in three steps, the skirts
			# further out at each; the bite opens `gape_rest`.
			if t < 0.21:
				return ["bud" if t < 0.1 else "bud1", 0.0, 0.5]
			var b := "b" if posmod(beat / 2, 2) == 1 else ""
			return [("gape0" if t < 0.48 else "gape1" if t < 0.74 else "gape2") + b, 0.0, 1.0, 0.0, 0.0, Vector3(0.97, 1.04, 0.97) if t >= 0.74 else Vector3.ONE]
		"gape_rest":
			# Slammed shut across the arc; tangled in it; shaken loose; up again.
			if t < 0.15:
				return ["gape_shut", 0.0, 1.0, -0.21, 0.0, Vector3(1.05, 0.94, 1.05)]
			if t < 0.75:
				return ["tangle0" if t < 0.35 else "tangle1" if t < 0.55 else "shake", 0.0, 0.6]
			return ["bow0", 0.0, 0.5]
		"lance":
			# Drawn by the beak, then on guard with his weight back and the blade grown
			# in two steps; the lunge opens `lance_rest`.
			if t < 0.24:
				return ["draw", 0.0, 1.0]
			var b2 := "b" if posmod(beat / 2, 2) == 1 else ""
			return [("lance_cock0" if t < 0.62 else "lance_cock1") + b2, 0.0, 1.0]
		"lance_rest":
			# Lunged to the lane's end; hauled back out of it; the blade wiped.
			if t < 0.14:
				return ["lance_lunge", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04)]
			return ["lance_back0" if t < 0.40 else "lance_back1" if t < 0.62 else "wipe" if t < 0.90 else "walk1", 0.0, 1.0]
		"vapour":
			# Shut and sinking, the coat opened in three steps, his smoke further
			# out at each, and flung as wide as the ring on its last frames.
			if t < 0.30:
				return ["bud" if t < 0.15 else "bud1", 0.0, 0.5]
			return ["seep0" if t < 0.50 else "seep1" if t < 0.70 else "seep2" if t < 0.92 else "burst", 0.0, 0.5, 0.0, 0.0, Vector3(1.06, 0.95, 1.06) if t >= 0.92 else Vector3.ONE]
		"vapour_rest":
			if t < 0.42:
				return ["burst" if t < 0.12 else "seep1" if t < 0.28 else "bud", 0.0, 0.5]
			return [_bowed(t, beat), 0.0, 0.5]
		"bleed":
			# Drawn by the beak, raised, the cut, the drain held, and the blood taken.
			if t < 0.34:
				return ["draw" if t < 0.12 else "reach" if t < 0.24 else "lancet", 0.0, 1.0]
			return ["lancet%d" % (1 + posmod(beat / 3, 2)) if t < 0.86 else "swell", 0.0, 1.0]
		"bow", "flask_rest", "bleed_rest":
			return [_bowed(t, beat), 0.0, 0.5]
		"rage":
			return ["bud" if t < 0.2 else "wide" if beat % 4 < 2 else "wide1", 0.0, 0.5]
		"taunt":
			return ["draw" if t < 0.25 else "wide" if t < 0.55 else "bow0" if t < 0.65 else "bow1", 0.0, 0.5]
		"shrug":
			# Up on the staff with your rats on him, then the coat flung open on them.
			return ["shrug0" if t < 0.45 else "shrug1" if t < 0.8 else "stand0", 0.0, 0.35]
		"ward":
			return [["ward0", "ward1", "ward2", "ward1"][posmod(beat / 4, 4)], 0.0, 0.4]
		"exhausted":
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.40 else "fall2" if t < 0.62 else "fall3", 0.0, 0.4]
		"half_eaten":
			return ["half_eaten", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


static func _flask_at(t: float) -> String:
	if t < 0.38:
		return "pour" if t < 0.16 else "aloft" if t < 0.27 else "aloft1"
	return "throw" if t < 0.52 else "after" if t < 0.70 else "settle0" if t < 0.85 else "settle1"


## The bow: down, held there breathing, and half up again before he walks.
static func _bowed(t: float, beat: int) -> String:
	return "bow0" if t < 0.12 or t > 0.88 else "bow1" if beat % 10 < 5 else "bow2"


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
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
		[Vector2(hem * 1.05, hem), Vector2(lerpf(hem, waist, 0.55), lerpf(hem, waist, 0.6)), Vector2(waist, waist * 0.9), Vector2(0.76, 0.66) * (1.12 if bud else 1.0), Vector2(1.08, 0.80), Vector2(0.66, 0.54), Vector2(0.30, 0.28)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			# Heavy folds low, and the hump of his back where the shoulders rise.
			var low := clampf(1.0 - u / 2.6, 0.0, 1.0)
			var hump := smoothstep(3.6, 4.6, u) * (1.0 - smoothstep(5.0, 5.8, u)) * maxf(0.0, -cos(a)) * 0.34
			return 1.0 + low * (0.10 * cos(a * 7.0 + 0.4) + 0.07 * cos(a * 4.0 + 1.3 + u)) + hump)
	k.skin(k.dark, h, 24, INK)
	k.rags(k.dark, h, 0.06, [[0.3, 0.2, 0.18], [0.95, 0.18, 0.42], [1.5, 0.2, 0.22], [2.1, 0.2, 0.55], [2.65, 0.2, 0.34], [3.2, 0.22, 0.62], [3.85, 0.2, 0.28], [4.45, 0.2, 0.50], [5.05, 0.2, 0.24], [5.65, 0.18, 0.40]], INK, 0.9, Vector3(0, -0.05, 0))
	# The wax: a few long knives of light down the coat, longest at its turn, none even.
	if not wing:
		# Seen from far off it stands open on its lining.
		k.gouge(h, Vector2(2.5, 0.12), Vector2(0.06, 0.24), 0.30, Knife.DARK_TO_BONE, 0.0, 0.03)
		for c: Array in [[3.5, 0.95, 0.30, 1.22, 0.12], [2.6, 0.55, 0.9, 0.70, 0.085], [3.6, 5.70, 1.1, 5.88, 0.10], [2.2, 5.30, 0.4, 5.12, 0.08], [3.2, 1.55, 1.4, 1.70, 0.075], [1.6, 2.0, 0.2, 2.12, 0.09]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
		# As drawn: two long knives from the shoulders down the front, the cape's fall.
		for c: Array in [[4.8, 0.55, 2.0, 0.85, 0.11], [4.7, 5.75, 1.7, 5.45, 0.095]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	else:
		for c: Array in [[2.4, 3.3, 0.3, 3.45, 0.11], [1.6, 0.4, 0.2, 0.5, 0.08]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	# The cape over the shoulders, higher behind, hanging in strips.
	# A mound of it, as drawn: it stands off the shoulders and falls far.
	k.rags(k.dark, h, 4.75, [[0.55, 0.36, 0.70], [1.25, 0.40, 1.15], [1.95, 0.40, 0.85], [2.7, 0.42, 1.55], [3.35, 0.42, 1.25], [4.0, 0.40, 1.60], [4.7, 0.40, 0.95], [5.45, 0.36, 0.75]], INK, 0.64)
	for c: Array in [[4.5, 1.15, 3.7, 0.95, 0.075], [4.45, 4.85, 3.85, 5.05, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.26)
	if wing:
		_wing(k, h, p.right, -1.0, p)
		_wing(k, h, p.left, 1.0, p)
	_head(k, h, pts, p)
	_arms(k, h, p)
	if p.has("staff"):
		_staff(k, p.left, p)
	if p.has("smoke"):
		_smoke(k, float(p.smoke))
	if p.has("seep"):
		_seep(k, float(p.seep))
	if p.has("gnawers"):
		_gnawers(k, h, float(p.gnawers))
	return k


## Your rats on him while he is down, and shaken off as he rises (`gnawers`: 0
## hanging on, 1 flung clear).
static func _gnawers(k: Knife, h: Knife.Hide, far: float) -> void:
	var i := 0
	for c: Array in [[1.6, 0.8, 0.44], [3.4, -1.2, 0.40], [4.4, 2.6, 0.46], [1.0, -2.2, 0.40], [3.0, 1.9, 0.38]]:
		var out := h.out(c[0], c[1])
		var at := h.at(c[0], c[1], 0.12) + out * far * (1.4 + 0.4 * (i % 3)) + Vector3.UP * far * (0.6 + 0.4 * (i % 2))
		var head := (out * (0.3 + far) + Vector3.UP * (0.9 - far * 0.6)).normalized()
		k.rat(k.dark, at, head, float(c[2]))
		k.tail(k.pale, at - head * float(c[2]) * 0.8, -head, 0.7, 0.5 if i % 2 == 1 else -0.4, LINEN, 0.05, 0.3)
		i += 1


## His smoke let out of the coat: rolls along the ground, further and more of
## them as it spills, until they lie on the edge of the vapour's ring.
static func _seep(k: Knife, far: float) -> void:
	var cloud := [Vector2(-0.95, -0.40), Vector2(-0.40, -0.55), Vector2(0.10, -0.44), Vector2(0.62, -0.58), Vector2(1.05, -0.30), Vector2(0.86, 0.02), Vector2(1.10, 0.40), Vector2(0.70, 0.66), Vector2(0.42, 0.50),
		Vector2(0.30, 0.95), Vector2(-0.10, 1.35), Vector2(0.02, 0.86), Vector2(-0.36, 0.60), Vector2(-0.74, 0.72), Vector2(-1.08, 0.36), Vector2(-0.80, 0.06)]
	var n := 3 + int(far * 6.0 + 0.5)
	for i in n:
		var a := TAU * (i + 0.37 * float(i % 3)) / n + 0.4
		var d := 1.3 + 3.4 * far * (0.88 + 0.12 * float((i * 7) % 3))
		var r := (0.55 + 0.55 * far) * (0.85 + 0.15 * float(i % 2))
		var flip := -1.0 if i % 2 else 1.0
		var at := Vector3(cos(a) * d, 0.22 + 0.25 * r, sin(a) * d)
		var b := Basis(Vector3.UP, -a + PI * 0.5) * Basis(Vector3.RIGHT, -1.1)
		b = Basis(b.x * r * flip, b.y * r, b.z)
		k.plate(k.dark, cloud, Transform3D(b, at), 0.2, INK)
		var out := b.z.normalized() * 0.12
		k.sliver(at + b * Vector3(0.62, -0.18, 0) + out, at + b * Vector3(-0.30, 0.36, 0) + out, 0.11 * r, out.normalized(), BONE, b * Vector3(0.28, 0.34, 0))


## The coat held out: black without, a few wedges of bone within, no two alike.
static func _wing(k: Knife, h: Knife.Hide, hand: Vector3, s: float, p: Dictionary) -> void:
	var root := h.at(4.3, s * 1.0, 0.0) + Vector3(0, 0.05, -0.18)
	var low := h.at(0.25, s * 1.5, 0.15) + Vector3(s * 0.35, 0.0, -0.25)
	# The skirts thrown out ahead like a lower jaw (the coat's bite).
	low += Vector3(s * 0.45, 0.0, 1.0) * float(p.get("skirt", 0.0))
	var mid :=Vector3(lerpf(hand.x, low.x, 0.35) + s * 0.75, lerpf(hand.y, low.y, 0.62), lerpf(hand.z, low.z, 0.5) - 0.15)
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
	var bup := left.cross(bow) * -1.0
	_hat(k, mid, bow, bup, left, true)
	# Where the eye glints (figure.gd): under the brim's front lip, beside the beak.
	var c := mid + bup * 0.30 + bow * 0.04
	k.set_meta("eye", c + left.cross(bup).normalized() * 0.95 - bup * 0.16 + left * 0.30)
	_beak(k, mid + bow * 0.30 - up * 0.10, face, up, left, float(p.get("jaw", 0.0)), 1.25)


## The hat, as drawn: a black head under a wide brim pulled down to the beak, a
## low crown, and one long swoosh of light along the brim's front edge, none at
## the back. Under it the one narrow eye of the enemy's ink.
static func _hat(k: Knife, mid: Vector3, face: Vector3, up: Vector3, left: Vector3, eye: bool) -> void:
	k.dark.tube([mid - face * 0.30, mid + face * 0.02, mid + face * 0.26], [0.36, 0.44, 0.34], INK, 9)
	var c := mid + up * 0.30 + face * 0.04
	var fwd := left.cross(up).normalized()
	var rim := []
	# Wider than his shoulders, longer ahead than behind, bent in at two places.
	var dent := [0.0, 0.04, -0.06, 0.02, 0.05, -0.03, 0.0, 0.03, -0.08, 0.02, 0.06, 0.0, -0.04, 0.03]
	for i in 14:
		var a := TAU * i / 14.0
		var r := 1.0 + float(dent[i])
		rim.append(Vector2(cos(a) * 1.02 * r, sin(a) * (0.92 if sin(a) > 0.0 else 0.74) * r + 0.06))
	k.plate(k.dark, rim, Transform3D(Basis(left, fwd, up), c), 0.08, INK)
	# The crown in the flat block, domed: no second rim inside the brim's, no lid.
	k.marks.tube([c, c + up * 0.12, c + up * 0.24 - fwd * 0.03, c + up * 0.32 - fwd * 0.05, c + up * 0.36 - fwd * 0.06], [0.50, 0.47, 0.38, 0.22, 0.04], INK, 12)
	# The swoosh: fat at his left, thinning round the front, gone at his right.
	var top := up * 0.06
	k.sliver(c + left * 0.86 + fwd * 0.28 + top, c - left * 0.50 + fwd * 0.80 + top, 0.12, up, BONE, fwd * 0.22 + left * 0.10)
	k.sliver(c + left * 0.40 + fwd * 0.20 + up * 0.16, c + left * 0.12 + fwd * 0.12 + up * 0.42, 0.065, (fwd + left).normalized(), BONE)
	if eye:
		var at := mid + face * 0.34 + up * 0.08 + left * 0.10
		var out := (face + up * 0.5).normalized()
		k.sliver(at - left * 0.16 - up * 0.03, at + left * 0.12 + up * 0.04, 0.075, out, TRIM)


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
		top.append(at + (face * (t * 1.6) + up * (0.18 * sin(t * PI) - 0.22 * t * t - 0.62 * t * t * t + sin(gape * 0.35) * t) - left * 0.08 * t * t) * size)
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
		k.marks.tri(at + face * 0.3 * size, top[3] - up * 0.12 * size, low[3] + up * 0.06 * size, BONE, at - face)
	# The seam, stitched in bone as drawn, down his left side only.
	var side := (left * 0.9 + up * 0.4).normalized()
	k.sliver(at + (face * 0.20 + up * 0.08 + left * 0.20) * size, at + (face * 1.0 - up * 0.16 + left * 0.13) * size, 0.05 * size, side, BONE)
	for i in 3:
		var u: float = [0.34, 0.55, 0.80][i]
		var c := at + (face * u + up * (0.07 - 0.16 * u) + left * (0.20 - 0.07 * u)) * size
		k.sliver(c + (up * 0.07 - face * 0.02) * size, c - (up * 0.08 + face * [0.0, 0.03, -0.02][i]) * size, 0.04 * size, side, BONE)


## The staff, as drawn: a plain length of black wood gripped high, a knob over
## the glove, one knife of light down its lit side.
static func _staff(k: Knife, hand: Vector3, p: Dictionary) -> void:
	var d := (p["staff"] as Vector3).normalized()
	var below := 1.25
	if d.y > 0.3:
		below = clampf(hand.y / d.y, 0.9, 3.3)
	var foot := hand - d * below
	var top := hand + d * 0.50
	var seen := Vector3(0, 0.59, 0.81)
	var face := (seen - d * seen.dot(d)).normalized()
	var across := d.cross(face).normalized()
	# Not quite straight: the wood has knots.
	k.dark.tube([foot, foot.lerp(top, 0.36) + across * 0.05, foot.lerp(top, 0.71) - across * 0.04, top], [0.075, 0.09, 0.095, 0.10], INK, 6)
	k.dark.tube([top, top + d * 0.10, top + d * 0.24], [0.13, 0.16, 0.06], INK, 7)
	k.sliver(foot.lerp(top, 0.70) + face * 0.07 + across * 0.03, foot.lerp(top, 0.12) + face * 0.07, 0.065, face, BONE)


## The flask, as drawn: a round black bottle held by its neck, a bone cork, and
## the enemy's ink in its lower half; one glint of bone on the glass. `at` is its
## foot, `up` toward the neck.
static func _flask(k: Knife, at: Vector3, up: Vector3, size: float) -> void:
	up = up.normalized()
	var seen := Vector3(0, 0.59, 0.81)
	var out := (seen - up * seen.dot(up)).normalized()
	var side := up.cross(out).normalized()
	k.dark.tube([at, at + up * 0.06 * size, at + up * 0.26 * size, at + up * 0.50 * size, at + up * 0.66 * size, at + up * 0.78 * size], [0.22 * size, 0.38 * size, 0.44 * size, 0.34 * size, 0.12 * size, 0.11 * size], INK, 10)
	k.pale.tube([at + up * 0.76 * size, at + up * 0.92 * size, at + up * 0.98 * size], [0.12 * size, 0.11 * size, 0.15 * size], BONE, 7)
	var pts := [Vector2(-0.36, 0.33), Vector2(-0.12, 0.36), Vector2(0.14, 0.32), Vector2(0.37, 0.35), Vector2(0.33, 0.17), Vector2(0.18, 0.07), Vector2(0.0, 0.05), Vector2(-0.18, 0.07), Vector2(-0.33, 0.17)]
	var lift := at + out * 0.45 * size
	for i in pts.size() - 2:
		var v: Array[Vector3] = []
		for q: Vector2 in [pts[0], pts[i + 1], pts[i + 2]]:
			v.append(lift + side * q.x * size + up * q.y * size - out * (q.x * q.x * 0.6) * size)
		k.marks.tri(v[0], v[1], v[2], TRIM, at - out)
	k.sliver(at + up * 0.62 * size + side * 0.20 * size + out * 0.36 * size, at + up * 0.44 * size + side * 0.36 * size + out * 0.34 * size, 0.05 * size, out + side * 0.4)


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
		# The flask hangs from his right glove whenever it has nothing else to do.
		var carry: bool = s == 0 and not (p.has("blade") or p.get("wing", false) or p.get("bare", false) or p.get("kneel", false))
		var fist: bool = carry or (s == 0 and p.has("blade")) or (s == 1 and p.has("staff") and (p["staff"] as Vector3).y > 0.3)
		k.hand(k.dark, to + way * 0.24, way, up, 0.86, 0.85 if fist else maxf(0.5, float(p.get("open", 0.5))), INK, 0.22, side)
		if fist:
			# The glove's knuckles, as drawn: three bars of bone across its back.
			var across2 := way.cross(up).normalized()
			for i in 3:
				var c := to + way * (0.30 + 0.15 * i) + up * 0.20
				k.sliver(c - across2 * [0.17, 0.19, 0.15][i], c + across2 * [0.15, 0.13, 0.17][i], 0.05, up, BONE)
		if carry:
			var fsize: float = p.get("fsize", 1.25)
			_flask(k, to + way * 0.36 + Vector3.DOWN * 1.10 * fsize / 1.25, Vector3.UP, fsize)
		if s == 0 and p.has("blade"):
			var e := (p.blade as Vector3).normalized()
			var grip := to + way * 0.55
			# Grown on the lunge's tell (`blade_size`), or as long as its lane (`blade_to`).
			var sz: float = p.get("blade_size", 1.0)
			if p.has("blade_to"):
				var run: Vector3 = p.blade_to - grip
				e = run.normalized()
				sz = (run.length() - 0.3) / 1.75
			var w := sqrt(sz)
			k.dark.tube([grip - e * 0.5, grip + e * 0.35], [0.08, 0.10 * w], INK, 6)
			var broad := e.cross(Vector3.UP).normalized()
			k.plate(k.pale, [Vector2(-0.10 * w, 0.0), Vector2(0.13 * w, 0.0), Vector2(0.20 * w, 0.7 * sz), Vector2(0.16 * w, 1.2 * sz), Vector2(0.0, 1.75 * sz), Vector2(-0.08 * w, 0.9 * sz)], Transform3D(Basis(broad, e, broad.cross(e)), grip + e * 0.3), 0.08, BONE)
			k.sliver(grip + e * (0.3 + 0.45 * sz) + broad * 0.14 * w + Vector3.UP * 0.07, grip + e * (0.3 + 1.7 * sz) + Vector3.UP * 0.07, 0.07 * w, Vector3.UP, TRIM)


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
	var eaten: bool = p.get("gnawed", false)
	if eaten:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 24, INK)
	k.rags(k.dark, h, 0.1, [[0.3, 0.2, 0.5], [1.1, 0.2, 0.3], [1.9, 0.22, 0.7], [2.9, 0.2, 0.4], [3.8, 0.2, 0.75], [4.6, 0.2, 0.35], [5.5, 0.2, 0.6]], INK, 1.0, Vector3.ZERO)
	for c: Array in [[2.5, 0.3, 0.4, 0.6, 0.12], [2.2, 1.3, 0.5, 1.0, 0.09], [2.3, 5.6, 0.6, 5.2, 0.10], [2.0, 4.2, 0.4, 4.0, 0.10]]:
		if not eaten or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.2, 0.05)
	if eaten:
		k.wounds(h, BITES, 3, 0.06)
	var hands := [Vector3(-r * 0.75, 0.12, r * 0.75), Vector3(r * 0.9, 0.12, r * 0.35)]
	if tall < 2.0:
		for i in 2:
			if eaten and i == 0:
				# His right hand out of the coat, picked to the bone.
				var out: Vector3 = (hands[0] as Vector3) * Vector3(1, 0, 1)
				k.picked(out * 0.5 + Vector3.UP * 0.32, out * 0.78 + Vector3.UP * 0.2, hands[0], 0.3, 0.08, Vector3.UP)
				continue
			k.hand(k.dark, hands[i], (hands[i] as Vector3) * Vector3(1, 0, 1), Vector3.UP, 0.80, 0.15, INK, 0.5, -1.0 if i == 0 else 1.0)
	# The staff goes down with him and lies across the heap.
	_staff(k, Vector3(r * 0.95, 0.12, r * 0.2), {"staff": Vector3(-0.35, 0.03, 1.0)})
	var tip := deg_to_rad(float(p.beak))
	if p.get("shed", false):
		# The beak falls last, and lies; the hood is empty.
		_beak(k, Vector3(0.55, 0.22, 2.0), Vector3(0.75, -0.02, 0.65).normalized(), Vector3.UP, Vector3(0.65, 0, -0.75).normalized(), 0.0, 1.0)
		k.dark.tube([top + Vector3(0, -0.1, 0), top + Vector3(-0.1, 0.12, -0.25), top + Vector3(-0.3, 0.04, -0.7), top + Vector3(-0.5, -0.12, -0.95)], [0.40, 0.30, 0.14, 0.02], INK, 9)
		if not eaten:
			k.marks.gem(Vector3(-0.1, tall * 0.62, r * 0.55), Vector3(0, 0.8, 0.6).normalized(), 0.15, TRIM)
		return
	var face := Vector3(0, -sin(tip), cos(tip))
	var up := Vector3.RIGHT.cross(face) * -1.0
	_hat(k, top + Vector3(0, 0.10, 0.05), face, up, Vector3.RIGHT, false)
	_beak(k, top + Vector3(0, 0.05, 0.40), face, up, Vector3.RIGHT, float(p.jaw), 1.0)
