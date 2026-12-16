extends RefCounted
## The Quarantine Master: the harbour's officer of health, a big man made bigger by
## his coat, strutting chest first with his knees high. What tells him from every other
## hunter is pale and big: a powdered face framed by the great curls of a periwig, white
## bands at his throat, a heavy pale chain of office slung to his belly with the padlock
## of the harbour for its jewel, a ring of gaoler's keys, white stockings; over it all a
## black three-cornered hat as wide as his shoulders, its three points edged in bone. He
## goes on a staff of office taller than he is, and at its head flies the yellow flag that
## shuts a quay. Right is -X. Vectors are metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const RED := Knife.RED
const TRIM := Knife.TRIM
const FLAG := Knife.FLAG
const INK_FAR := Knife.INK_FAR
const BONE_FAR := Knife.BONE_FAR
const RIM := 0.13
## His pale is printed flat, lit or not (foundry.gd): in lantern's dark a shaded bone
## sinks to black, and his pale is what he is known by.
const FLAT_PALE := true
## The staff, from its iron foot to its knob: long enough that the flag flies above
## his hat, never across his face when he turns.
const STAFF := 6.5
## Strokes that go where their mark is; none is cut again for each quarter.
const AIMED := {"hurl": false, "after": false, "follow": false, "cordon_hit": false, "cordon_past": false, "cordon_haul0": false, "cordon_haul1": false}
const SHOWN := ["walk0", "proclaim1", "raise4", "thump", "hurl", "stoop0", "ward1", "spent0"]
## Each step of a held wind-up lands with a jolt, and the last is held shaking (as the
## Executioner's dash: executioner_meshes.gd).
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
## Timed from their own start (figure.gd), so the staff is on the stone and the brand
## leaves his hand on the drawings their marks close in: "Order!" and "The Cordon" too,
## their staff and their chain on the stone as the ring and the strip bite.
const BLOWS := ["mark_pen", "mark_boat", "recover", "boat_rest", "gavel", "cordon", "gavel_rest", "cordon_rest"]

## bend: waist, belly, chest, neck, degrees forward (back is less than nothing); sway:
## to his left; twist: the shoulders turned to his left. rf, lf: his ankles' places on
## the ground (a raised one is a knee thrown up in his strut). right: the hand on the
## staff; foot: the staff's foot, so that it runs through his fist. left: the other hand,
## unless it is on his hip (akimbo) or on the staff too (both). scroll: the order he
## reads, unrolled from his left fist. fly: the way the flag streams; wave: where its
## ripple is; limp: how far it hangs. chin: degrees down (a proud man's is up); jaw: how
## far he shouts. keys: their swing. swing: the skirts' hem, pushed by his knees.
const POSES := {
	# The strut: chest out, the staff planted at every other step, a knee thrown high.
	"walk0": {"bend": [-10, -16, -8, 2], "sway": [-5, -3, 0, 0], "twist": -8, "rf": Vector3(-0.38, 0.0, 0.72), "lf": Vector3(0.40, 0.12, -0.55), "right": Vector3(-1.46, 2.95, 0.00), "foot": Vector3(-1.62, 0.00, 0.30), "akimbo": true, "fly": Vector3(-1.0, 0.05, -0.35), "wave": 0.0, "keys": 0.35, "swing": Vector3(0.06, 0.0, 0.22), "chin": -16},
	"walk1": {"bend": [-14, -20, -10, 0], "sway": [6, 4, 0, 0], "twist": -2, "bob": 0.14, "rf": Vector3(-0.36, 0.0, 0.05), "lf": Vector3(0.40, 0.78, 0.66), "right": Vector3(-1.48, 3.10, -0.27), "foot": Vector3(-1.64, 0.34, -0.15), "akimbo": true, "fly": Vector3(-1.0, 0.0, -0.45), "wave": 0.25, "keys": 0.0, "swing": Vector3(0.0, 0.0, 0.30), "chin": -20},
	"walk2": {"bend": [-10, -16, -8, 2], "sway": [5, 3, 0, 0], "twist": 8, "rf": Vector3(-0.40, 0.12, -0.55), "lf": Vector3(0.38, 0.0, 0.72), "right": Vector3(-1.50, 2.88, -0.40), "foot": Vector3(-1.64, 0.00, -0.67), "akimbo": true, "fly": Vector3(-1.0, 0.05, -0.40), "wave": 0.5, "keys": -0.35, "swing": Vector3(-0.06, 0.0, 0.22), "chin": -16},
	"walk3": {"bend": [-14, -20, -10, 0], "sway": [-6, -4, 0, 0], "twist": 2, "bob": 0.14, "rf": Vector3(-0.40, 0.78, 0.66), "lf": Vector3(0.36, 0.0, 0.05), "right": Vector3(-1.44, 3.12, -0.12), "foot": Vector3(-1.60, 0.40, 0.01), "akimbo": true, "fly": Vector3(-1.0, 0.0, -0.50), "wave": 0.75, "keys": 0.0, "swing": Vector3(0.0, 0.0, 0.30), "chin": -20},
	# He comes in: the staff struck down, a hand up for the street to stop, and the order read.
	"halt": {"bend": [-10, -14, -6, 2], "rf": Vector3(-0.44, 0.0, 0.30), "lf": Vector3(0.44, 0.0, -0.10), "right": Vector3(-1.44, 3.00, 0.10), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.00, 4.35, 1.05), "open": 0.05, "fly": Vector3(-1.0, 0.10, -0.20), "wave": 0.1, "chin": -18, "keys": 0.45},
	"proclaim0": {"bend": [-12, -16, -8, -2], "rf": Vector3(-0.44, 0.0, 0.30), "lf": Vector3(0.44, 0.0, -0.10), "right": Vector3(-1.44, 3.00, 0.10), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.05, 4.15, 1.25), "scroll": true, "jaw": 0.7, "chin": -20, "fly": Vector3(-1.0, 0.15, -0.25), "wave": 0.4, "keys": 0.1},
	"proclaim1": {"bend": [-10, -14, -6, 0], "rf": Vector3(-0.44, 0.0, 0.30), "lf": Vector3(0.44, 0.0, -0.10), "right": Vector3(-1.44, 3.00, 0.10), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.20, 4.30, 1.10), "scroll": true, "jaw": 1.0, "chin": -16, "fly": Vector3(-1.0, 0.10, -0.30), "wave": 0.9, "keys": -0.1},
	# A pen: the staff gathered up in both hands, raised over the crowd with the flag
	# streaming, and driven down on the stone where the pen is to be.
	"gather": {"bend": [6, 10, 12, 10], "sink": 0.12, "rf": Vector3(-0.46, 0.0, 0.25), "lf": Vector3(0.46, 0.0, -0.20), "right": Vector3(-0.75, 2.55, 0.85), "foot": Vector3(-0.85, 0.55, 0.95), "both": true, "fly": Vector3(-1.0, -0.2, -0.3), "limp": 0.45, "wave": 0.2, "chin": 0},
	"raise0": {"bend": [-12, -16, -10, -8], "rf": Vector3(-0.48, 0.0, 0.20), "lf": Vector3(0.48, 0.0, -0.15), "right": Vector3(-0.58, 3.70, 0.55), "foot": Vector3(-0.66, 1.50, 0.72), "both": true, "fly": Vector3(-1.0, 0.2, -0.2), "wave": 0.0, "jaw": 0.6, "chin": -22, "keys": 0.2},
	"raise1": {"bend": [-13, -17, -11, -8], "bob": 0.06, "rf": Vector3(-0.48, 0.0, 0.20), "lf": Vector3(0.48, 0.0, -0.15), "right": Vector3(-0.58, 3.78, 0.55), "foot": Vector3(-0.66, 1.58, 0.72), "both": true, "fly": Vector3(-1.0, 0.25, -0.1), "wave": 0.5, "jaw": 1.0, "chin": -24, "keys": -0.2},
	# Higher at every step of the hold, the staff drawn out and the flag spread wider.
	"raise2": {"bend": [-16, -21, -14, -10], "bob": 0.02, "rf": Vector3(-0.50, 0.0, 0.22), "lf": Vector3(0.50, 0.0, -0.18), "right": Vector3(-0.56, 4.05, 0.45), "foot": Vector3(-0.62, 1.85, 0.60), "both": true, "long": 1.08, "big": 1.2, "fly": Vector3(-1.0, 0.3, -0.15), "wave": 0.25, "jaw": 1.0, "chin": -26, "keys": 0.25},
	"raise3": {"bend": [-17, -22, -15, -10], "bob": 0.06, "rf": Vector3(-0.50, 0.0, 0.22), "lf": Vector3(0.50, 0.0, -0.18), "right": Vector3(-0.56, 4.08, 0.42), "foot": Vector3(-0.62, 1.88, 0.58), "both": true, "long": 1.08, "big": 1.2, "fly": Vector3(-1.0, 0.36, -0.05), "wave": 0.7, "jaw": 0.6, "chin": -24, "keys": -0.2},
	"raise4": {"bend": [-20, -25, -17, -12], "rf": Vector3(-0.52, 0.0, 0.25), "lf": Vector3(0.52, 0.0, -0.20), "right": Vector3(-0.52, 4.35, 0.32), "foot": Vector3(-0.56, 2.15, 0.45), "both": true, "long": 1.16, "big": 1.4, "fly": Vector3(-1.0, 0.35, -0.05), "wave": 0.75, "jaw": 1.0, "chin": -30, "keys": -0.25},
	"raise5": {"bend": [-21, -26, -18, -12], "bob": 0.05, "rf": Vector3(-0.52, 0.0, 0.25), "lf": Vector3(0.52, 0.0, -0.20), "right": Vector3(-0.52, 4.40, 0.28), "foot": Vector3(-0.56, 2.20, 0.42), "both": true, "long": 1.16, "big": 1.4, "fly": Vector3(-1.0, 0.25, -0.2), "wave": 0.2, "jaw": 0.7, "chin": -28, "keys": 0.3},
	# Coming down: the hips first, the staff's foot halfway to the stone, the flag left behind.
	"slam": {"bend": [8, 12, 10, 6], "sink": 0.06, "rf": Vector3(-0.50, 0.0, 0.55), "lf": Vector3(0.50, 0.0, -0.35), "right": Vector3(-0.50, 3.05, 1.35), "foot": Vector3(-0.45, 1.05, 2.05), "both": true, "long": 1.22, "big": 1.35, "fly": Vector3(-0.6, 0.65, -0.75), "wave": 0.9, "jaw": 1.0, "chin": -14, "keys": 0.4, "swing": Vector3(0.0, 0.0, 0.1)},
	# The blow: the foot on the stone before him, the staff as long as the pen is wide.
	"thump": {"bend": [20, 26, 22, 16], "sink": 0.22, "rf": Vector3(-0.50, 0.0, 0.75), "lf": Vector3(0.50, 0.0, -0.45), "right": Vector3(-0.48, 2.05, 1.60), "foot": Vector3(-0.45, 0.0, 2.20), "both": true, "long": 1.25, "big": 1.35, "fly": Vector3(-0.7, 0.3, 0.7), "wave": 0.3, "jaw": 0.9, "keys": 0.6, "swing": Vector3(0.0, 0.0, 0.25), "chin": -6},
	# Past it: down over the staff, the hat pitched forward; then the first rise back.
	"drive": {"bend": [30, 36, 30, 24], "sink": 0.34, "rf": Vector3(-0.50, 0.0, 0.75), "lf": Vector3(0.50, 0.0, -0.45), "right": Vector3(-0.47, 1.70, 1.85), "foot": Vector3(-0.45, 0.0, 2.20), "both": true, "long": 1.25, "big": 1.3, "fly": Vector3(-0.45, -0.1, 1.0), "wave": 0.55, "jaw": 0.6, "keys": 0.95, "swing": Vector3(0.0, 0.0, 0.42), "chin": 4, "hat": Vector3(0.0, -0.04, 0.22), "tilt": 6},
	"jar": {"bend": [16, 21, 17, 12], "sink": 0.16, "rf": Vector3(-0.50, 0.0, 0.75), "lf": Vector3(0.50, 0.0, -0.45), "right": Vector3(-0.48, 2.20, 1.50), "foot": Vector3(-0.45, 0.0, 2.20), "both": true, "long": 1.15, "big": 1.15, "fly": Vector3(-0.85, 0.1, 0.45), "wave": 0.8, "jaw": 0.4, "keys": 0.3, "swing": Vector3(0.0, 0.0, 0.18), "chin": -4, "hat": Vector3(0.0, 0.0, 0.10)},
	# A boat: a brand from his belt, lit and catching, swung back further, and thrown.
	"brand": {"bend": [-2, -4, 0, 6], "twist": 10, "rf": Vector3(-0.42, 0.0, 0.40), "lf": Vector3(0.42, 0.0, -0.25), "right": Vector3(-1.44, 2.80, -0.20), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(1.05, 2.45, 0.85), "brand": Vector3(0.25, 1.0, 0.35), "fly": Vector3(-1.0, 0.05, -0.35), "wave": 0.2, "chin": -4, "look": 20},
	"brand1": {"bend": [-4, -6, -2, 4], "twist": 14, "rf": Vector3(-0.42, 0.0, 0.40), "lf": Vector3(0.42, 0.0, -0.25), "right": Vector3(-1.44, 2.82, -0.18), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(1.00, 2.62, 0.92), "brand": Vector3(0.2, 1.0, 0.25), "blaze": 1.35, "fly": Vector3(-1.0, 0.08, -0.32), "wave": 0.45, "jaw": 0.3, "chin": -8, "look": 14},
	"aloft": {"bend": [-10, -14, -6, 0], "twist": 30, "rf": Vector3(-0.46, 0.0, 0.55), "lf": Vector3(0.46, 0.0, -0.45), "right": Vector3(-1.44, 2.85, -0.10), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(1.55, 4.05, -0.85), "brand": Vector3(-0.1, 0.75, 0.9), "blaze": 1.5, "fly": Vector3(-1.0, 0.1, -0.3), "wave": 0.6, "jaw": 0.4, "chin": -14},
	"aloft1": {"bend": [-14, -18, -10, -2], "twist": 40, "rf": Vector3(-0.48, 0.0, 0.62), "lf": Vector3(0.48, 0.0, -0.52), "right": Vector3(-1.44, 2.85, -0.10), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(1.80, 4.20, -1.30), "brand": Vector3(-0.2, 0.6, 1.0), "blaze": 1.9, "fly": Vector3(-1.0, 0.15, -0.3), "wave": 0.85, "jaw": 0.8, "chin": -18},
	"hurl": {"bend": [16, 22, 16, 10], "twist": -28, "rf": Vector3(-0.46, 0.0, -0.40), "lf": Vector3(0.46, 0.0, 0.75), "right": Vector3(-1.46, 2.70, -0.35), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(0.50, 3.00, 2.05), "open": 0.25, "fly": Vector3(-0.9, 0.1, 0.4), "wave": 0.1, "jaw": 0.8, "keys": 0.5, "swing": Vector3(0.08, 0.0, 0.22), "chin": -8},
	"after": {"bend": [22, 28, 20, 14], "twist": -40, "sink": 0.1, "rf": Vector3(-0.46, 0.0, -0.40), "lf": Vector3(0.46, 0.0, 0.75), "right": Vector3(-1.46, 2.60, -0.40), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(-0.35, 1.95, 1.75), "open": 0.35, "fly": Vector3(-0.9, 0.0, 0.5), "wave": 0.4, "jaw": 0.3, "keys": 0.7, "swing": Vector3(0.0, 0.0, 0.25), "chin": -4},
	# Back up off the throw, the arm still out after it; then he points the fire home and calls it.
	"follow": {"bend": [8, 12, 8, 4], "twist": -22, "sink": 0.05, "rf": Vector3(-0.46, 0.0, -0.40), "lf": Vector3(0.46, 0.0, 0.75), "right": Vector3(-1.46, 2.75, -0.25), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(0.75, 2.90, 1.85), "open": 0.1, "fly": Vector3(-0.95, 0.05, 0.3), "wave": 0.6, "jaw": 0.2, "keys": 0.35, "swing": Vector3(0.05, 0.0, 0.15), "chin": -10},
	"watch0": {"bend": [-8, -12, -6, 0], "twist": -14, "rf": Vector3(-0.46, 0.0, -0.30), "lf": Vector3(0.46, 0.0, 0.62), "right": Vector3(-1.46, 2.90, -0.15), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(0.95, 3.55, 1.85), "open": 0.0, "fly": Vector3(-1.0, 0.1, 0.0), "wave": 0.1, "jaw": 0.9, "chin": -22, "keys": 0.1},
	"watch1": {"bend": [-9, -13, -7, 0], "twist": -14, "bob": 0.03, "rf": Vector3(-0.46, 0.0, -0.30), "lf": Vector3(0.46, 0.0, 0.62), "right": Vector3(-1.46, 2.92, -0.15), "foot": Vector3(-1.62, 0.00, 0.05), "left": Vector3(1.00, 3.62, 1.80), "open": 0.0, "fly": Vector3(-1.0, 0.12, 0.05), "wave": 0.55, "jaw": 0.3, "chin": -24, "keys": -0.1},
	# "Order!": the staff heaved up before him in both fists, three heaves, up on his toes
	# and arched back, the knob swelling to a mace's head and the flag spread over him...
	"gavel0": {"bend": [-8, -12, -8, -6], "sink": 0.04, "rf": Vector3(-0.50, 0.0, 0.22), "lf": Vector3(0.50, 0.0, -0.12), "right": Vector3(-0.42, 3.55, 0.70), "foot": Vector3(-0.46, 1.05, 0.78), "both": true, "long": 1.04, "big": 1.25, "knob": 1.35, "fly": Vector3(-1.0, 0.25, -0.15), "wave": 0.3, "jaw": 0.5, "chin": -22, "keys": 0.2},
	"gavel1": {"bend": [-16, -22, -16, -12], "bob": 0.08, "rf": Vector3(-0.52, 0.06, 0.22), "lf": Vector3(0.52, 0.06, -0.12), "right": Vector3(-0.32, 4.45, 0.36), "foot": Vector3(-0.28, 2.02, 0.50), "both": true, "long": 1.08, "big": 1.5, "knob": 1.7, "fly": Vector3(-1.0, 0.35, -0.10), "wave": 0.6, "jaw": 0.8, "chin": -30, "keys": -0.25, "swing": Vector3(0.0, 0.0, -0.10)},
	"gavel2": {"bend": [-28, -34, -26, -18], "bob": 0.16, "rf": Vector3(-0.54, 0.12, 0.20), "lf": Vector3(0.54, 0.12, -0.10), "right": Vector3(-0.22, 4.62, 0.10), "foot": Vector3(-0.14, 2.10, 0.36), "both": true, "long": 1.08, "big": 1.8, "knob": 2.1, "fly": Vector3(-1.0, 0.45, 0.0), "wave": 0.9, "jaw": 1.0, "chin": -36, "keys": 0.35, "swing": Vector3(0.0, 0.0, -0.18), "hat": Vector3(0.0, 0.04, -0.10), "tilt": -6},
	# ...and down, the staff's iron foot on the stone before his toes, squatting into it, his
	# hat jumped off his wig and the flag left up behind; past it, the hat pitched forward.
	"gavel_hit": {"bend": [28, 34, 30, 22], "sink": 0.56, "rf": Vector3(-0.86, 0.0, 0.40), "lf": Vector3(0.86, 0.0, 0.0), "right": Vector3(-0.42, 2.00, 1.05), "foot": Vector3(-0.42, 0.0, 1.05), "both": true, "long": 1.12, "big": 1.6, "knob": 2.2, "fly": Vector3(-1.0, 0.0, 0.25), "limp": -0.5, "wave": 0.15, "jaw": 1.0, "chin": -8, "keys": 1.0, "swing": Vector3(0.0, 0.0, 0.35), "hat": Vector3(0.0, 0.36, 0.06), "tilt": -10, "struck": 1.0},
	"gavel_past": {"bend": [36, 42, 36, 30], "sink": 0.64, "rf": Vector3(-0.86, 0.0, 0.40), "lf": Vector3(0.86, 0.0, 0.0), "right": Vector3(-0.42, 1.66, 1.10), "foot": Vector3(-0.42, 0.0, 1.05), "both": true, "long": 1.12, "big": 1.45, "knob": 1.9, "fly": Vector3(-0.6, -0.4, 0.7), "limp": 0.35, "wave": 0.5, "jaw": 0.6, "chin": 6, "keys": 0.8, "swing": Vector3(0.0, 0.0, 0.45), "hat": Vector3(0.0, -0.05, 0.30), "tilt": 10, "struck": 0.8},
	# Back up off it, the left hand coming away stung; then he leans on the staff where it
	# struck and shakes the sting out of that hand, the knob and the flag gone back.
	"gavel_back": {"bend": [16, 20, 16, 10], "sink": 0.30, "rf": Vector3(-0.80, 0.0, 0.42), "lf": Vector3(0.80, 0.0, 0.02), "right": Vector3(-0.44, 2.35, 1.00), "foot": Vector3(-0.42, 0.0, 1.05), "left": Vector3(0.95, 2.55, 0.95), "struck": 0.6, "open": 0.15, "long": 1.08, "big": 1.25, "knob": 1.5, "fly": Vector3(-0.9, 0.0, 0.4), "wave": 0.8, "jaw": 0.35, "chin": -4, "keys": 0.3, "hat": Vector3(0.0, 0.02, 0.12), "tilt": 4},
	"gavel_shake0": {"bend": [14, 20, 16, 8], "sway": [-4, -2, 0, 0], "twist": -10, "sink": 0.22, "rf": Vector3(-0.70, 0.0, 0.40), "lf": Vector3(0.70, 0.0, 0.0), "right": Vector3(-0.46, 2.45, 0.98), "foot": Vector3(-0.42, 0.0, 1.05), "struck": 0.55, "left": Vector3(1.70, 3.05, 0.45), "open": 0.0, "long": 1.02, "big": 1.1, "knob": 1.2, "fly": Vector3(-1.0, -0.2, -0.2), "limp": 0.55, "wave": 0.2, "jaw": 0.6, "chin": -10, "keys": 0.1, "look": 28, "tilt": 8},
	"gavel_shake1": {"bend": [16, 22, 18, 10], "sway": [-2, -1, 0, 0], "twist": -4, "sink": 0.24, "rf": Vector3(-0.70, 0.0, 0.40), "lf": Vector3(0.70, 0.0, 0.0), "right": Vector3(-0.46, 2.42, 0.98), "foot": Vector3(-0.42, 0.0, 1.05), "struck": 0.55, "left": Vector3(1.30, 2.20, 0.95), "open": 0.35, "long": 1.02, "big": 1.1, "knob": 1.2, "fly": Vector3(-1.0, -0.2, -0.3), "limp": 0.6, "wave": 0.6, "jaw": 0.15, "chin": -4, "keys": -0.1, "look": 22, "tilt": 10},
	# "The Cordon": the chain of office pulled off over his head in his left fist (the staff
	# planted in his right), whirled in a loop beside him and then in a bigger one up over
	# him, its links and its lock growing (each loop two drawings, swung round); lashed
	# down along the quay, past, hauled home over the stones hand over fist and put back
	# on over his head. `links` run from his left fist.
	"cordon0": {"bend": [-6, -10, -6, 2], "sway": [4, 2, 0, 0], "rf": Vector3(-0.46, 0.0, 0.30), "lf": Vector3(0.46, 0.0, -0.10), "right": Vector3(-1.44, 3.00, 0.12), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(0.40, 5.30, 0.50), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(-0.42, -0.55, 0.10), Vector3(-0.78, -1.20, 0.30), Vector3(-0.52, -1.72, 0.70), Vector3(0.05, -1.92, 0.82), Vector3(0.62, -1.62, 0.62), Vector3(0.66, -0.95, 0.32), Vector3(0.22, -0.30, 0.08), Vector3(0.0, 0.0, 0.0)], "lock_at": 0.5, "lock": 1.1, "heavy": 1.0, "fly": Vector3(-1.0, 0.10, -0.25), "wave": 0.35, "jaw": 0.5, "chin": 8, "keys": 0.3, "look": 10},
	"cordon1": {"bend": [-4, -6, -2, 2], "sway": [-8, -5, 0, 0], "twist": 14, "rf": Vector3(-0.48, 0.0, 0.30), "lf": Vector3(0.50, 0.0, -0.12), "right": Vector3(-1.44, 2.95, 0.10), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.60, 3.65, 0.30), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(0.55, -0.62, 0.22), Vector3(1.35, -0.62, 0.20), Vector3(1.95, -0.05, 0.0), Vector3(1.85, 0.80, -0.20), Vector3(1.15, 1.10, -0.20), Vector3(0.45, 0.62, -0.08), Vector3(0.0, 0.0, 0.0)], "lock_at": 0.45, "lock": 1.35, "heavy": 1.2, "fly": Vector3(-1.0, 0.12, -0.30), "wave": 0.6, "jaw": 0.4, "chin": -12, "keys": -0.4, "look": 24},
	"cordon1b": {"bend": [-5, -7, -3, 2], "sway": [-7, -4, 0, 0], "twist": 8, "rf": Vector3(-0.48, 0.0, 0.30), "lf": Vector3(0.50, 0.0, -0.12), "right": Vector3(-1.44, 2.95, 0.10), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.55, 3.80, 0.45), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(0.30, 0.55, 0.30), Vector3(0.62, 1.40, 0.55), Vector3(1.30, 1.75, 0.70), Vector3(1.85, 1.25, 0.55), Vector3(1.70, 0.40, 0.30), Vector3(0.80, -0.05, 0.10), Vector3(0.0, 0.0, 0.0)], "lock_at": 0.5, "lock": 1.35, "heavy": 1.2, "fly": Vector3(-1.0, 0.14, -0.25), "wave": 0.2, "jaw": 0.7, "chin": -14, "keys": 0.2, "look": 26},
	"cordon2": {"bend": [-12, -16, -10, -4], "sway": [-10, -6, 0, 0], "twist": 34, "bob": 0.04, "rf": Vector3(-0.50, 0.0, 0.42), "lf": Vector3(0.52, 0.0, -0.30), "right": Vector3(-1.44, 2.95, 0.10), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.25, 4.75, -0.65), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(0.75, 0.55, -0.45), Vector3(1.60, 1.55, -0.95), Vector3(1.55, 2.75, -1.25), Vector3(0.55, 3.15, -1.10), Vector3(-0.35, 2.35, -0.70), Vector3(-0.40, 1.15, -0.30), Vector3(0.0, 0.0, 0.0)], "lock_at": 0.42, "lock": 1.8, "heavy": 1.45, "fly": Vector3(-1.0, 0.18, -0.40), "wave": 0.9, "jaw": 1.0, "chin": -26, "keys": 0.5, "look": 30, "swing": Vector3(0.0, 0.0, -0.12)},
	"cordon2b": {"bend": [-14, -18, -12, -6], "sway": [-12, -7, 0, 0], "twist": 26, "bob": 0.07, "rf": Vector3(-0.50, 0.0, 0.42), "lf": Vector3(0.52, 0.0, -0.30), "right": Vector3(-1.44, 2.95, 0.10), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.10, 4.95, -0.40), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(0.95, 0.20, 0.10), Vector3(2.10, 0.65, 0.20), Vector3(2.95, 1.55, 0.10), Vector3(2.75, 2.60, -0.20), Vector3(1.70, 2.75, -0.40), Vector3(0.65, 1.70, -0.35), Vector3(0.0, 0.0, 0.0)], "lock_at": 0.45, "lock": 1.8, "heavy": 1.45, "fly": Vector3(-1.0, 0.22, -0.35), "wave": 0.35, "jaw": 0.8, "chin": -28, "keys": -0.3, "look": 32, "swing": Vector3(0.0, 0.0, -0.16)},
	# Lashed down: thrown along the quay ahead of him, and lying (the rest of it is a token
	# on the stone, quarantine_master.gd), the body unwound past the line of it.
	"cordon_hit": {"bend": [28, 34, 28, 20], "sway": [6, 4, 0, 0], "twist": -24, "sink": 0.30, "rf": Vector3(-0.50, 0.0, -0.30), "lf": Vector3(0.56, 0.0, 0.95), "right": Vector3(-1.40, 2.70, 0.30), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(0.32, 1.45, 1.75), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(-0.05, -0.70, 0.30), Vector3(-0.10, -1.30, 0.80), Vector3(-0.12, -1.38, 1.40)], "lock": 0.0, "heavy": 1.5, "fly": Vector3(-0.9, 0.2, 0.45), "wave": 0.1, "jaw": 1.0, "chin": -6, "keys": 0.9, "swing": Vector3(0.0, 0.0, 0.32), "hat": Vector3(0.0, 0.16, 0.12), "tilt": -6},
	"cordon_past": {"bend": [36, 42, 34, 26], "sway": [8, 5, 0, 0], "twist": -36, "sink": 0.38, "rf": Vector3(-0.50, 0.0, -0.30), "lf": Vector3(0.56, 0.0, 0.95), "right": Vector3(-1.38, 2.55, 0.38), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(-0.18, 1.05, 1.50), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(0.16, -0.45, 0.40), Vector3(0.30, -0.95, 0.95), Vector3(0.42, -0.98, 1.55)], "lock": 0.0, "heavy": 1.5, "fly": Vector3(-0.7, -0.2, 0.7), "wave": 0.4, "jaw": 0.6, "chin": 4, "keys": 0.7, "swing": Vector3(0.0, 0.0, 0.42), "hat": Vector3(0.0, -0.02, 0.24), "tilt": 8},
	# Hauled home hand over fist: the fist back at his hip, the chain running from it to the stone.
	"cordon_haul0": {"bend": [-8, -12, -6, 0], "sway": [-4, -2, 0, 0], "twist": 14, "sink": 0.12, "rf": Vector3(-0.50, 0.0, 0.55), "lf": Vector3(0.52, 0.0, -0.40), "right": Vector3(-1.44, 2.90, 0.15), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(1.05, 2.35, -0.20), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(-0.10, -0.65, 0.60), Vector3(-0.30, -1.70, 1.50), Vector3(-0.40, -2.25, 2.35)], "lock": 0.0, "heavy": 1.3, "fly": Vector3(-1.0, 0.05, -0.30), "wave": 0.7, "jaw": 0.7, "chin": -14, "keys": -0.3, "look": 10},
	"cordon_haul1": {"bend": [4, 6, 4, 2], "sway": [-2, -1, 0, 0], "twist": 2, "sink": 0.18, "rf": Vector3(-0.50, 0.0, 0.55), "lf": Vector3(0.52, 0.0, -0.40), "right": Vector3(-1.44, 2.86, 0.18), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(0.70, 2.05, 1.30), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(-0.15, -0.95, 0.35), Vector3(-0.20, -1.85, 0.80), Vector3(-0.25, -1.95, 1.50)], "lock": 0.0, "heavy": 1.3, "fly": Vector3(-1.0, 0.0, -0.25), "wave": 0.2, "jaw": 0.3, "chin": -6, "keys": 0.3, "look": 6},
	# Put back on: the loop held up over his hat, the lock swinging under it, the chest bare.
	"cordon_back": {"bend": [-4, -8, -4, 4], "sway": [3, 1, 0, 0], "rf": Vector3(-0.46, 0.0, 0.30), "lf": Vector3(0.46, 0.0, -0.10), "right": Vector3(-1.44, 3.00, 0.12), "foot": Vector3(-1.56, 0.00, 0.30), "left": Vector3(0.25, 5.45, 0.45), "open": 0.9, "links": [Vector3(0, 0, 0), Vector3(-0.50, -0.40, 0.05), Vector3(-0.90, -1.05, 0.25), Vector3(-0.68, -1.60, 0.62), Vector3(-0.05, -1.80, 0.78), Vector3(0.58, -1.45, 0.58), Vector3(0.60, -0.80, 0.30), Vector3(0.20, -0.25, 0.06), Vector3(0.0, 0.0, 0.0)], "lock_at": 0.55, "lock": 1.0, "heavy": 1.0, "fly": Vector3(-1.0, 0.05, -0.25), "wave": 0.55, "jaw": 0.2, "chin": 14, "keys": 0.4, "look": 4, "tilt": 6},
	# Winded: both hands on the staff where it struck, the belly hanging, the hat over one ear.
	"stoop0": {"bend": [24, 30, 24, 16], "sink": 0.22, "rf": Vector3(-0.50, 0.0, 0.55), "lf": Vector3(0.50, 0.0, -0.25), "right": Vector3(-0.50, 2.40, 1.30), "foot": Vector3(-0.45, 0.0, 2.20), "both": true, "fly": Vector3(-1.0, -0.2, -0.3), "limp": 0.85, "wave": 0.2, "jaw": 0.7, "chin": -2, "tilt": 16, "keys": 0.1},
	"stoop1": {"bend": [27, 33, 27, 20], "sink": 0.26, "rf": Vector3(-0.50, 0.0, 0.55), "lf": Vector3(0.50, 0.0, -0.25), "right": Vector3(-0.50, 2.35, 1.32), "foot": Vector3(-0.45, 0.0, 2.20), "both": true, "fly": Vector3(-1.0, -0.2, -0.3), "limp": 0.9, "wave": 0.4, "jaw": 0.25, "chin": 4, "tilt": 16, "keys": 0.0},
	# Warded: planted, the chest out, the flag standing out from the staff.
	"ward0": {"bend": [-12, -17, -7, 2], "rf": Vector3(-0.50, 0.0, 0.22), "lf": Vector3(0.50, 0.0, -0.10), "right": Vector3(-1.46, 2.95, -0.20), "foot": Vector3(-1.61, 0.00, -0.13), "akimbo": true, "fly": Vector3(-1.0, 0.1, -0.30), "wave": 0.0, "chin": -22},
	"ward1": {"bend": [-13, -18, -8, 1], "bob": 0.03, "rf": Vector3(-0.50, 0.0, 0.22), "lf": Vector3(0.50, 0.0, -0.10), "right": Vector3(-1.46, 2.97, -0.20), "foot": Vector3(-1.61, 0.00, -0.13), "akimbo": true, "fly": Vector3(-1.0, 0.15, -0.20), "wave": 0.5, "chin": -24},
	# Spent: down on the stone with his legs out, the staff fallen, the flag in the dirt.
	"spent0": {"seat": true, "bend": [24, 22, 18, 20], "rf": Vector3(-0.58, 0.0, 1.80), "lf": Vector3(0.62, 0.0, 1.55), "right": Vector3(-0.62, 1.05, 1.05), "left": Vector3(1.25, 0.20, 0.45), "open": 0.3, "foot": Vector3(-2.2, 0.08, 1.9), "lie": Vector3(0.12, 0.0, -1.0), "fly": Vector3(-1.0, 0.0, 0.0), "wave": 0.1, "jaw": 0.6, "chin": 6, "tilt": -14},
	"spent1": {"seat": true, "bend": [28, 26, 22, 24], "rf": Vector3(-0.58, 0.0, 1.80), "lf": Vector3(0.62, 0.0, 1.55), "right": Vector3(-0.62, 1.00, 1.05), "left": Vector3(1.25, 0.20, 0.45), "open": 0.3, "foot": Vector3(-2.2, 0.08, 1.9), "lie": Vector3(0.12, 0.0, -1.0), "fly": Vector3(-1.0, 0.0, 0.0), "wave": 0.1, "jaw": 0.15, "chin": 12, "tilt": -14},
	"flinch": {"bend": [-16, -24, -22, -12], "twist": 16, "rf": Vector3(-0.45, 0.0, 0.40), "lf": Vector3(0.50, 0.0, -0.30), "right": Vector3(-1.40, 3.10, 0.20), "foot": Vector3(-1.95, 0.0, 0.45), "left": Vector3(1.90, 3.70, 0.60), "open": 0.1, "jaw": 0.8, "chin": -20, "hat": Vector3(0.10, 0.32, -0.15), "tilt": -18, "fly": Vector3(-1.0, 0.3, 0.1), "wave": 0.6, "keys": 0.7},
	# He goes over backwards like a felled tree, and his flag comes down on him.
	"fall0": {"bend": [-28, -34, -30, -24], "sink": 0.25, "rf": Vector3(-0.45, 0.30, 0.95), "lf": Vector3(0.50, 0.0, 0.50), "right": Vector3(-1.70, 3.00, -0.60), "foot": Vector3(-2.30, 0.40, 0.90), "left": Vector3(1.90, 3.50, -0.30), "open": 0.0, "jaw": 1.0, "chin": -30, "hat": Vector3(0.0, 0.55, -0.60), "tilt": -40, "fly": Vector3(-1.0, 0.2, 0.2), "limp": 0.3, "wave": 0.3, "keys": 0.9},
	# Halfway over, a foot off the stone, the staff going the other way.
	"topple": {"bend": [-62, -68, -60, -46], "sink": 1.05, "rf": Vector3(-0.45, 0.75, 1.35), "lf": Vector3(0.50, 0.35, 1.05), "right": Vector3(-2.0, 1.90, -1.20), "foot": Vector3(-3.10, 1.20, 0.90), "left": Vector3(2.20, 2.00, -1.00), "open": 0.0, "jaw": 1.0, "chin": -40, "hat": Vector3(0.0, 0.95, -1.05), "tilt": -55, "fly": Vector3(-1.0, 0.3, 0.4), "limp": 0.5, "wave": 0.5, "keys": 1.1},
	"fall1": {"down": 0.0, "jaw": 0.8},
	"fall2": {"down": 0.6, "jaw": 0.3},
	"fall3": {"down": 1.0, "jaw": 0.0, "drape": true},
	# Half eaten on his feast (feast.gd): under his flag still, eaten through it.
	"half_eaten": {"down": 1.0, "jaw": 0.0, "drape": true, "gnawed": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]
		"entrance":
			if t < 0.16:
				return ["halt", 0.0, 0.5]
			if t < 0.80:
				return ["proclaim0" if beat % 6 < 3 else "proclaim1", 0.0, 0.4]
			return ["walk1", 0.0, 0.4]
		"mark_pen":
			# The chain closes (the Barrage's posts land) as the mark ends: the staff is
			# on the stone for the last drawing and the first of the recovery.
			return _staff_blow(t, since)
		"gavel":
			return _order(t, since)
		"gavel_rest":
			# Squatting over the staff where it struck, deeper past it, up off it with the
			# left hand stung, then leaning on the staff, shaking the sting out of it.
			var n := floori(since * 12.0)
			if n < 1:
				return ["gavel_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if n < 3:
				return ["gavel_past", 0.0, 1.0]
			if n < 4:
				return ["gavel_back", 0.0, 0.8]
			return ["gavel_shake%d" % posmod((n - 4) / 2, 2), 0.0, 0.6]
		"cordon":
			return _cordon(t, since)
		"cordon_rest":
			# Lashed and past it; hauled home hand over fist as the chain on the stone
			# shortens (quarantine_master.gd), put back on over his hat, then winded.
			var n := floori(since * 12.0)
			if n < 1:
				return ["cordon_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if n < 3:
				return ["cordon_past", 0.0, 1.0]
			if n < 11:
				return ["cordon_haul%d" % posmod((n - 3) / 2, 2), 0.0, 1.0, 0.0, 0.0, JOLT if n % 2 == 1 else Vector3.ONE]
			if n < 15:
				return ["cordon_back", 0.0, 0.5]
			return ["stoop%d" % posmod((n - 15) / 5, 2), 0.0, 0.5]
		"recover":
			# Past the blow, two returns, then winded on the staff, open.
			var n := floori(since * 12.0)
			if n < 1:
				return ["thump", 0.0, 0.5, 0.0, 0.0, Vector3(1.05, 0.93, 1.05)]
			if n < 3:
				return ["drive", 0.0, 0.5]
			if n < 4:
				return ["jar", 0.0, 0.5]
			return ["stoop%d" % posmod((n - 4) / 5, 2), 0.0, 0.5]
		"mark_boat":
			return _brand_throw(t, since)
		"boat_rest":
			# The boat goes up as the mark ends: his arm thrown up after it, then he
			# stands crowing at his fire, open, and turns back to his strut.
			var n := floori(since * 12.0)
			var left := _left(t, since)
			if n < 1:
				return ["watch1", 0.0, 0.6, 0.0, 0.0, Vector3(0.97, 1.05, 0.97)]
			if left < 0.22:
				return ["halt", 0.0, 0.6]
			return ["watch%d" % posmod((n - 1) / 4, 2), 0.0, 0.6]
		"ward":
			# His Ward's pens are marked as it begins and close 1.05 s on (quarantine_master.gd
			# PEN_WARD_MARK_TIME): the same blow, then he stands over them.
			if since < 1.45:
				return _staff_blow(1.0, since, 1.05)
			return ["ward%d" % posmod(beat / 4, 2), 0.0, 0.4]
		"exhausted":
			# Down on the stone with a bump, then the boil.
			if since < 1.0 / 12.0:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.07, 0.88, 1.07)]
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			if t < 0.18:
				return ["fall0", 0.0, 0.4]
			if t < 0.30:
				return ["topple", 0.0, 0.4]
			if t < 0.40:
				# Flat on his back with a thud.
				return ["fall1", 0.0, 0.4, 0.0, 0.0, Vector3(1.06, 0.82, 1.06) if t < 0.36 else Vector3.ONE]
			return ["fall2" if t < 0.62 else "fall3", 0.0, 0.4]
		"half_eaten":
			return ["half_eaten", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The staff: gathered, lifted in three steps that grow (staff, knob and flag), each
## boiling, brought down, and on the stone for the drawing the blow lands in. `at`, if
## given, is when it lands (the Ward's pens); otherwise at the action's end.
static func _staff_blow(t: float, since: float, at := -1.0) -> Array:
	var n := floori(since * 12.0)
	if n == 0 and at <= 0.0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["gather", 0.0, 0.6]
	var left := (at - since) if at > 0.0 else _left(t, since)
	# `left` is from the drawing's middle: the drawing the blow lands in has it within
	# half a drawing (1/24 s) either way.
	if left < -0.21:
		return ["jar", 0.0, 0.6]
	if left < -0.045:
		return ["drive", 0.0, 0.6]
	if left < 0.125:
		return ["thump", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.93, 1.05) if left < 0.042 else Vector3.ONE]
	if left < 0.21:
		return ["slam", 0.0, 0.8]
	if since < 0.25:
		return ["gather", 0.0, 0.6]
	var boil := n % 4 < 2
	if left > 0.75:
		return ["raise0" if boil else "raise1", 0.0, 0.6]
	if left > 0.45:
		return ["raise2" if boil else "raise3", 0.0, 0.6]
	return ["raise4" if boil else "raise5", 0.0, 0.6]


## "Order!" (quarantine_master.gd: 1.45 s, his ring struck as it ends): the staff
## gathered, heaved up in three steps that each land with a jolt (higher, the knob and
## the flag bigger), the last held shaking up on his toes; then straight down, its foot
## on the stone on the drawing the ring bites in. No drawing between: the hold is the
## wind-up, the blow is one drawing.
static func _order(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	# Gathered first (and `_left` cannot be read on the first drawing: its phase is next to nothing).
	if since < 0.25:
		return ["gather", 0.0, 0.6, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	if left < 0.125:
		return ["gavel_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08) if left < 0.042 else Vector3.ONE]
	# Each heave from the drawing it starts in.
	var steps := [["gavel0", 0.25], ["gavel1", since + left - 0.87], ["gavel2", since + left - 0.53]]
	var step := 0
	for i in steps.size():
		if since >= float(steps[i][1]):
			step = i
	var first := floori(float(steps[step][1]) * 12.0)
	var squash := JOLT if n == first else (SHAKE if step == 2 and n % 2 == 0 else Vector3.ONE)
	return [steps[step][0], 0.0, 0.8, 0.0, 0.0, squash]


## "The Cordon" (quarantine_master.gd: 1.5 s, his strip struck as it ends): the chain
## lifted off over his head, whirled in a loop beside him and then a bigger one over
## him (each loop two drawings swung round, landing with a jolt), lashed down the strip
## on the drawing it bites in.
static func _cordon(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if since < 0.25:
		return ["cordon0", 0.0, 0.6, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	if left < 0.125:
		return ["cordon_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08) if left < 0.042 else Vector3.ONE]
	var big := left < 0.75
	var first := floori((since + left - 0.75) * 12.0) if big else 3
	var key := ("cordon2" if big else "cordon1") + ("b" if posmod((n - first) / 2, 2) == 1 else "")
	return [key, 0.0, 0.8, 0.0, 0.0, JOLT if n == first else (SHAKE if big and n % 2 == 0 else Vector3.ONE)]


## The brand: lit and catching, swung back as its fire grows, thrown on the drawing it
## leaves his hand (quarantine_master.gd flies it from 0.35 of the mark), past, back, and
## he points his fire on its way.
static func _brand_throw(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	var left := _left(t, since)
	var throw := 0.35 * (since + left)
	var at := floori(throw * 12.0)
	if n < at - 3:
		return ["brand" if n < at - 4 else "brand1", 0.0, 1.0]
	if n < at - 1:
		return ["aloft" if n < at - 2 else "aloft1", 0.0, 1.0]
	if n < at + 1:
		return ["hurl", 0.0, 1.0]
	if n < at + 3:
		return ["after", 0.0, 1.0]
	if n < at + 4:
		return ["follow", 0.0, 1.0]
	return ["watch%d" % posmod((n - at - 4) / 3, 2), 0.0, 1.0]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	if p.has("down"):
		_fallen(k, p)
		return k
	var seat: bool = p.get("seat", false)
	var hip := Vector3(0, (0.80 if seat else 2.05) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.62, 0.66, 0.46, 0.22], p.bend, p.get("sway", []))
	_legs(k, hip, p, seat)
	var waist := hip + Vector3(0, -0.14, 0.02)
	var h := Knife.Hide.new([waist] + pts, [Vector2(0.70, 0.64), Vector2(0.76, 0.72), Vector2(0.86, 0.84), Vector2(0.88, 0.72), Vector2(1.02, 0.62), Vector2(0.32, 0.30)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			# The belly, out before him; the chest thrown out over it; the hang of good cloth.
			var belly := smoothstep(0.6, 1.8, u) * (1.0 - smoothstep(2.0, 3.2, u)) * pow(maxf(0.0, cos(a)), 1.4) * 0.20
			var chest := smoothstep(2.6, 3.3, u) * (1.0 - smoothstep(3.6, 4.4, u)) * pow(maxf(0.0, cos(a)), 2.0) * 0.12
			return 1.0 + belly + chest + 0.03 * cos(a * 5.0 + 0.6 + u))
	k.skin(k.dark, h, 22, INK)
	_skirt(k, waist, p, seat)
	# The light on the coat: one long knife down the lit side of the belly, one over the
	# near shoulder, one behind; few, fat, no two alike.
	for c: Array in [[2.70, 0.80, 1.05, 0.62, 0.12], [4.25, 0.35, 3.55, 1.45, 0.11], [3.30, -0.95, 1.60, -0.80, 0.075], [4.2, PI + 0.10, 2.3, PI + 0.04, 0.09]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_bands(k, h)
	if p.has("links"):
		# "The Cordon": the chain is off his shoulders and in his left fist.
		var fist: Vector3 = p.left
		var path := []
		for v: Vector3 in p.links:
			path.append(fist + v)
		swung_chain(k, path, float(p.get("heavy", 1.0)), float(p.get("lock", 1.0)), float(p.get("lock_at", 1.0)))
	else:
		_chain(k, h)
	# The keys hang from his hip outside the skirts, where the street can see them.
	var swing: float = p.get("keys", 0.0)
	var out := Vector3(sin(1.30), 0.25, cos(1.30)).normalized()
	_key_ring(k, _skirt_at(waist, 0.16, 1.30, p.get("swing", Vector3.ZERO), seat) + out * 0.10, out, Vector3.UP.cross(out).normalized(), swing)
	_head(k, pts, h, p)
	var staff := _staff(k, p)
	_arms(k, h, p, staff)
	if p.has("struck"):
		# Where the iron foot bit: the stones heaved round it and grit thrown low.
		var bit: Vector3 = p.foot
		var hard: float = p.struck
		Parts.heave(k, Vector3(bit.x, 0.0, bit.z), 0.50 * hard, 0.42 * hard, 0.85 * hard)
		Parts.thrown(k, Vector3(bit.x, 0.0, bit.z), hard, 0.55, [[0.25, 0.95, 0.10], [1.35, 0.55, 0.07], [2.55, 1.15, 0.12], [3.65, 0.70, 0.08], [4.75, 1.05, 0.11], [5.75, 0.45, 0.06]])
	return k


## Stout legs: black breeches to the knee, then the white stockings of a man who never
## walks in the dirt, the calves fat; buckled shoes turned out.
static func _legs(k: Knife, hip: Vector3, p: Dictionary, seat: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = (p.rf if s == 0 else p.lf) + Vector3(0, 0.14, 0)
		var from := hip + Vector3(side * 0.36, -0.08, 0.0)
		var bend := Vector3(side * 0.15, 1.0 if seat else 0.0, 1.0)
		var knee := Knife.joint(from, ankle, 1.02, 0.98, bend)
		var thigh := (knee - from).normalized()
		k.dark.tube([from, from.lerp(knee, 0.5), knee + thigh * 0.08], [0.34, 0.32, 0.25], INK, 8)
		var shin := (ankle - knee).normalized()
		# The garter, black on the white, where the breeches end.
		k.pale.tube([knee - shin * 0.02, knee + shin * 0.12], [0.235, 0.225], INK, 7)
		k.pale.tube([knee + shin * 0.12, knee.lerp(ankle, 0.40), knee.lerp(ankle, 0.78), ankle + shin * 0.02], [0.205, 0.235, 0.16, 0.125], BONE, 8)
		var toe := Vector3(side * 0.28, 0.85 if seat else 0.0, 0.55 if seat else 1.0).normalized()
		if ankle.y > 0.4 and not seat:
			# The foot of a knee thrown high: the toe pointed at the ground.
			toe = (Vector3(side * 0.20, -0.75, 0.85)).normalized()
		var sole := ankle - Vector3(0, 0.10, 0) if not seat else ankle
		k.dark.tube([sole - toe * 0.15, sole + toe * 0.12 + Vector3(0, 0.02, 0), sole + toe * 0.42], [0.16, 0.18, 0.11], INK, 7)
		# The buckle, a square of bone on the black shoe.
		var over := toe.cross(Vector3.UP if absf(toe.y) < 0.7 else Vector3.BACK).normalized()
		var up := over.cross(toe).normalized()
		if up.y < 0.0:
			up = -up
		k.pale.box(sole + toe * 0.16 + up * 0.15, Vector3(0.22, 0.05, 0.16), Basis(over, up, toe), BONE)


static func _skirt_at(waist: Vector3, t: float, a: float, swing: Vector3, seat: bool) -> Vector3:
	var fold := 1.0 + t * (0.07 * cos(a * 6.0 + 0.5) + 0.04 * cos(a * 11.0 + 1.3))
	var rx := lerpf(0.72, 1.55 if seat else 1.24, t) * fold
	var rz := lerpf(0.66, 1.40 if seat else 1.04, t) * fold
	# Longer behind, as a coat of office is; cut away before, over the knee.
	var low := 0.05 if seat else 0.98 - 0.34 * (1.0 - cos(a)) * 0.5 + 0.06 * cos(a * 7.0 + 0.8) * cos(a * 3.0)
	return Vector3(waist.x + sin(a) * rx, lerpf(waist.y, low, t), waist.z + cos(a) * rz) + swing * t * t


## The skirts of the coat: open before, falling in a few heavy folds to his knees,
## longer behind. Both faces of the cloth, and its edges.
static func _skirt(k: Knife, waist: Vector3, p: Dictionary, seat: bool) -> void:
	var swing: Vector3 = p.get("swing", Vector3.ZERO)
	var rows := 5
	var cols := 18
	var gap := 0.52
	var outer := []
	var inner := []
	for r in rows + 1:
		var t := r / float(rows)
		var o_row := []
		var i_row := []
		for c in cols + 1:
			var a := lerpf(gap, TAU - gap, c / float(cols))
			var at := _skirt_at(waist, t, a, swing, seat)
			o_row.append(at)
			i_row.append(at - Vector3(sin(a), 0.0, cos(a)) * 0.07)
		outer.append(o_row)
		inner.append(i_row)
	for r in rows:
		var axis := Vector3(waist.x, lerpf(waist.y, 0.5, (r + 0.5) / rows), waist.z)
		for c in cols:
			k.dark.quad(outer[r][c], outer[r][c + 1], outer[r + 1][c + 1], outer[r + 1][c], INK, axis)
			var mid: Vector3 = (inner[r][c] + inner[r + 1][c + 1]) * 0.5
			k.dark.quad(inner[r][c], inner[r][c + 1], inner[r + 1][c + 1], inner[r + 1][c], INK, mid * 2.0 - axis)
		for c: int in [0, cols]:
			k.dark.quad(outer[r][c], outer[r + 1][c], inner[r + 1][c], inner[r][c], INK, Vector3(waist.x, waist.y, waist.z - 1.0))
	for c in cols:
		var above: Vector3 = (outer[rows][c] + inner[rows][c + 1]) * 0.5 + Vector3.UP
		k.dark.quad(outer[rows][c], outer[rows][c + 1], inner[rows][c + 1], inner[rows][c], INK, above)
	# Knives of light down two folds and the near edge of the opening, all different.
	for c: Array in [[0.98, 0.12, 0.94, 0.12], [5.10, 0.40, 0.82, 0.08], [3.10, 0.05, 0.96, 0.09]]:
		var a: float = c[0]
		var from := _skirt_at(waist, c[1], a, swing, seat)
		var to := _skirt_at(waist, c[2], a + 0.04, swing, seat)
		var face := Vector3(sin(a), 0.35, cos(a)).normalized()
		k.sliver(from + face * 0.04, to + face * 0.04, c[3], face)


## The bands of a man of law: two white tabs from his throat over the coat, splayed.
static func _bands(k: Knife, h: Knife.Hide) -> void:
	for s: float in [-1.0, 1.0]:
		var face := h.out(4.3, s * 0.12)
		k.strap(k.pale, [h.at(4.92, s * 0.05, 0.06), h.at(4.55, s * 0.13, 0.10), h.at(4.05, s * 0.22, 0.12), h.at(3.72, s * 0.27, 0.10)], [0.10, 0.15, 0.17, 0.16], 0.05, face, BONE)
		k.sliver(h.at(4.50, s * 0.10, 0.14), h.at(3.85, s * 0.20, 0.14), 0.022, face, INK, Vector3.ZERO, k.pale)


## The harbour's chain of office: great pale links over both shoulders, hanging low and
## off true over the belly, and for its jewel a padlock in the enemy's ink. From far off
## the chain is the enemy's too: it is what he pens with.
static func _chain(k: Knife, h: Knife.Hide) -> void:
	var n := 10
	for i in n:
		var t := (i + 0.5) / float(n)
		var u := _chain_u(t)
		var a := lerpf(1.22, -1.28, t)
		var link := h.at(u, a, 0.10)
		var along := (h.at(_chain_u(t + 0.02), lerpf(1.22, -1.28, t + 0.02), 0.10) - link).normalized()
		var out := h.out(u, a)
		var across := out.cross(along).normalized()
		var ring := []
		# Face-on and edge-on by turns, each a little different.
		var long := 0.25 + 0.025 * sin(i * 2.7)
		var wide := 0.155 if i % 2 == 0 else 0.08
		for j in 10:
			var th := TAU * j / 9.0
			ring.append(link + along * cos(th) * long + (across if i % 2 == 0 else out) * sin(th) * wide)
		k.pale.tube(ring, Knife.taper(0.072, 0.072, 10), BONE_FAR, 5)
	var lock := h.at(2.05, -0.20, 0.34)
	var lock_out := h.out(2.05, -0.20)
	var lock_up := (Vector3.UP - lock_out * lock_out.y).normalized()
	var lock_across := lock_up.cross(lock_out).normalized()
	k.pale.tube([lock + lock_up * 0.14 - lock_across * 0.14, lock + lock_up * 0.42 - lock_across * 0.12, lock + lock_up * 0.47 + lock_across * 0.06, lock + lock_up * 0.15 + lock_across * 0.14], [0.055, 0.06, 0.06, 0.055], BONE_FAR, 5)
	k.plate(k.marks, [Vector2(-0.38, -0.31), Vector2(0.34, -0.34), Vector2(0.37, 0.01), Vector2(0.31, 0.26), Vector2(-0.32, 0.28), Vector2(-0.35, 0.04)], Transform3D(Basis(lock_across, lock_up, lock_out), lock), 0.14, TRIM)
	k.sliver(lock + lock_out * 0.09 + lock_up * 0.06 - lock_across * 0.02, lock + lock_out * 0.09 - lock_up * 0.21, 0.072, lock_out, INK)
	k.marks.gem(lock + lock_out * 0.088 + lock_up * 0.07, lock_out, 0.115, INK)


## The chain of office off his neck: its pale links along `points` (through them), each
## `heavy` times as big as it is worn, face-on and edge-on by turns and no two alike,
## their iron `bar` thick (or as heavy as they are); the padlock in the enemy's ink
## `lock` times as big, `lock_at` of the way along it (0 for none). Also the token of
## it laid on the stone (token_meshes.gd).
static func swung_chain(k: Knife, points: Array, heavy: float, lock: float, lock_at := 1.0, bar := 0.0) -> void:
	var path := Knife.curve(points, 6)
	var lens := [0.0]
	for i in range(1, path.size()):
		lens.append(float(lens[-1]) + ((path[i] as Vector3) - (path[i - 1] as Vector3)).length())
	var total: float = lens[-1]
	var n := maxi(2, int(total / (0.46 * heavy)))
	var eye := Vector3(0.0, 0.59, 0.81)
	for i in n:
		var s := (i + 0.5) * total / n
		var link := _along(path, lens, s)
		var along := (_along(path, lens, s + 0.06) - _along(path, lens, s - 0.06)).normalized()
		var across := along.cross(eye).normalized()
		if across.length_squared() < 0.5:
			across = along.cross(Vector3.UP).normalized()
		var out := along.cross(across).normalized()
		var long := (0.25 + 0.025 * sin(i * 2.7)) * heavy
		var wide := (0.155 if i % 2 == 0 else 0.08) * heavy
		var ring := []
		for j in 10:
			var th := TAU * j / 9.0
			ring.append(link + along * cos(th) * long + (out if i % 2 == 0 else across) * sin(th) * wide)
		var thick := bar if bar > 0.0 else 0.072 * heavy
		k.pale.tube(ring, Knife.taper(thick, thick, 10), BONE_FAR, 5)
	if lock <= 0.0:
		return
	var at := _along(path, lens, total * lock_at)
	var way := (_along(path, lens, total * lock_at + 0.06) - _along(path, lens, total * lock_at - 0.06)).normalized()
	# Its face to the page; at the chain's end it hangs on along it, in a loop it hangs down.
	var lock_out := eye.normalized()
	var lock_up := -way if lock_at >= 0.95 else Vector3.UP
	lock_up = lock_up - lock_out * lock_up.dot(lock_out)
	lock_up = lock_up.normalized() if lock_up.length_squared() > 0.01 else Vector3.UP
	var lock_across := lock_up.cross(lock_out).normalized()
	var lk := at - lock_up * 0.30 * lock
	k.pale.tube([lk + lock_up * 0.14 * lock - lock_across * 0.14 * lock, lk + lock_up * 0.42 * lock - lock_across * 0.12 * lock, lk + lock_up * 0.47 * lock + lock_across * 0.06 * lock, lk + lock_up * 0.15 * lock + lock_across * 0.14 * lock], [0.055 * lock, 0.06 * lock, 0.06 * lock, 0.055 * lock], BONE_FAR, 5)
	k.plate(k.marks, [Vector2(-0.38, -0.31), Vector2(0.34, -0.34), Vector2(0.37, 0.01), Vector2(0.31, 0.26), Vector2(-0.32, 0.28), Vector2(-0.35, 0.04)], Transform3D(Basis(lock_across * lock, lock_up * lock, lock_out), lk), 0.14, TRIM)
	k.sliver(lk + lock_out * 0.09 + lock_up * 0.06 * lock - lock_across * 0.02 * lock, lk + lock_out * 0.09 - lock_up * 0.21 * lock, 0.072 * minf(lock, 1.6), lock_out, INK)
	k.marks.gem(lk + lock_out * 0.088 + lock_up * 0.07 * lock, lock_out, 0.115 * minf(lock, 1.6), INK)


## The point `s` metres along a path whose running lengths are `lens`.
static func _along(path: Array, lens: Array, s: float) -> Vector3:
	s = clampf(s, 0.0, float(lens[-1]))
	for i in range(1, path.size()):
		if float(lens[i]) >= s:
			var span := maxf(float(lens[i]) - float(lens[i - 1]), 0.0001)
			return (path[i - 1] as Vector3).lerp(path[i], (s - float(lens[i - 1])) / span)
	return path[-1]


static func _chain_u(t: float) -> float:
	return 4.40 - 2.15 * pow(sin(PI * clampf(t * 1.08 - 0.04, 0.0, 1.0)), 0.7)


## A ring of keys, big as a gaoler's, swinging as he goes; four, no two alike, pale as
## old iron in the sun.
static func _key_ring(k: Knife, hang: Vector3, out: Vector3, across: Vector3, swing: float) -> void:
	var down := (Vector3.DOWN * cos(swing) + across * sin(swing) + out * 0.15).normalized()
	var centre := hang + down * 0.22
	var ring := []
	for j in 11:
		var th := TAU * j / 10.0
		ring.append(centre + across * cos(th) * 0.22 + down * sin(th) * 0.22)
	k.pale.tube(ring, Knife.taper(0.05, 0.05, 11), BONE, 5)
	for c: Array in [[-0.9, 0.70, 0.13], [-0.2, 0.56, 0.11], [0.45, 0.82, 0.14], [1.0, 0.50, 0.10]]:
		var th: float = PI * 0.5 + float(c[0]) * 0.55
		var root := centre + across * cos(th) * 0.22 + down * sin(th) * 0.22
		var way := (down + across * float(c[0]) * 0.30).normalized()
		var bow := root + way * (float(c[2]) + 0.02)
		var loop := []
		for j in 8:
			var b := TAU * j / 7.0
			loop.append(bow + across * cos(b) * float(c[2]) + way * sin(b) * float(c[2]))
		k.pale.tube(loop, Knife.taper(0.05, 0.05, 8), BONE, 5)
		var end := bow + way * float(c[1])
		k.pale.tube([bow + way * float(c[2]), end], [0.055, 0.05], BONE, 5)
		k.pale.box(end - way * 0.08 + across * 0.09, Vector3(0.18, 0.16, 0.06), Basis(across, way, out), BONE)


## One eye and a hard cut along the cheek, under the shadow of the hat.
static func _skull(k: Knife, c: Vector3, face: Vector3, up: Vector3, left: Vector3, jaw: float) -> void:
	var head := Knife.Hide.new([c - up * 0.45 + face * 0.06, c - up * 0.18 + face * 0.05, c + up * 0.10, c + up * 0.27],
		[Vector2(0.30, 0.28), Vector2(0.43, 0.36), Vector2(0.36, 0.31), Vector2(0.18, 0.16)], 0.0, 3, Callable(), face)
	k.skin(k.dark, head, 12, INK)
	k.gouge(head, Vector2(1.64, -0.15), Vector2(1.91, -0.80), 0.054)
	k.gouge(head, Vector2(1.38, 0.59), Vector2(0.24, 0.82), 0.062, BONE, -0.05)
	k.sliver(head.at(1.71, 0.06, 0.04), head.at(1.02, -0.24, 0.04), 0.042, face, BONE, face * 0.04)
	if jaw > 0.05:
		var at := head.at(0.68, 0.0, 0.06)
		k.sliver(at - left * 0.14, at + left * 0.13, 0.025 + 0.049 * jaw, face, RED, -up * 0.045)


static func _head(k: Knife, pts: Array, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.6)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3.BACK
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", 0.0))))
	var left := Vector3.UP.cross(flat)
	var chin := deg_to_rad(float(p.get("chin", 0.0)))
	var face := flat * cos(chin) - Vector3.UP * sin(chin)
	var up := face.cross(left)
	var c := neck + up * 0.32 + face * 0.04
	_skull(k, c, face, up, left, float(p.get("jaw", 0.0)))
	_wig(k, c, face, up, left)
	# Set high on the wig, whatever his chin does, so that the page looks down into its
	# three corners; cocked down over his left brow and up off his right, as a man wears it
	# who is never told no. Turned away, that lifted brim and the big curls keep his face
	# a pale mass beside the staff.
	var body_up := h.turn(4.0).y
	var hat_at: Vector3 = c + body_up * 0.37 - flat * 0.01 + p.get("hat", Vector3.ZERO)
	var hat_up := body_up.lerp(Vector3.UP, 0.5).normalized().rotated(left, 0.10).rotated(flat, deg_to_rad(float(p.get("tilt", 0.0)) - 10.0))
	_hat(k, hat_at, hat_up, flat.rotated(Vector3.UP, 0.06))


## A full-bottomed periwig, powdered: four great curls a side from under the brim to his
## shoulders, standing off the face so the dark shows between; a mass behind.
static func _wig(k: Knife, c: Vector3, face: Vector3, up: Vector3, left: Vector3) -> void:
	for s: float in [-1.0, 1.0]:
		var curls := [[0.10, 0.50, -0.02, 0.19], [-0.20, 0.62, 0.03, 0.22], [-0.52, 0.68, 0.10, 0.23], [-0.82, 0.62, 0.16, 0.19]]
		for i in curls.size():
			var r: Array = curls[i]
			var at: Vector3 = c + up * float(r[0]) + left * s * float(r[1]) + face * float(r[2])
			var big: float = float(r[3]) * (0.82 + 0.21 * sin(i * 2.71 + s))
			var out := (left * s * 0.8 + face * 0.6).normalized()
			k.pale.tube([at - face * 0.24 - left * s * 0.03, at - face * 0.12, at + face * 0.06 + left * s * 0.02, at + face * 0.16], [big * 0.55, big, big * 1.02, big * 0.62], BONE, 8)
			# The curl's turn, cut in ink on its end.
			k.sliver(at + face * 0.15 + out * big * 0.55 + up * big * 0.35, at + face * 0.12 + out * big * 0.10 - up * big * 0.55, 0.024 + 0.004 * i, out, INK, -up * big * 0.15 * s, k.pale)
		# The tail of curls behind.
		k.pale.tube([c + up * 0.12 - face * 0.30 + left * s * 0.22, c - up * 0.30 - face * 0.38 + left * s * 0.30, c - up * 0.70 - face * 0.34 + left * s * 0.30], [0.18, 0.22, 0.16], BONE, 7)


## Where the three-cornered hat's brim turns, on the plan of the hat (ahead, left): the
## point over his nose, the two behind; its sides fall in a little between them.
const CORNERS := [Vector2(0.89, -0.11), Vector2(-0.54, 1.43), Vector2(-0.65, -1.30)]
## How high each corner is cocked.
const COCKED := [0.20, 0.32, 0.15]


## The three-cornered hat: a low crown, the brim cocked up into three walls that meet in
## three points, as wide as his shoulders; bone lace on its edge, fattest at the points
## and broken behind, so that its three corners read from above at any distance.
static func _hat(k: Knife, at: Vector3, up: Vector3, face: Vector3) -> void:
	var ahead := (face - up * face.dot(up)).normalized()
	var left := up.cross(ahead).normalized()
	var crown := Knife.Hide.new([at, at + up * 0.20, at + up * 0.32, at + up * 0.38], [0.40, 0.38, 0.28, 0.10], 0.0, 2, Callable(), ahead)
	k.skin(k.dark, crown, 14, INK)
	var steps := 7
	for side in 3:
		var c0: Vector2 = CORNERS[side]
		var c1: Vector2 = CORNERS[(side + 1) % 3]
		var edge := []
		var base := []
		var outs := []
		var lace := []
		var widths := []
		for j in steps + 1:
			var s := j / float(steps)
			var q := c0.lerp(c1, s) * (1.0 - 0.09 * sin(PI * s))
			var rise := lerpf(float(COCKED[side]), float(COCKED[(side + 1) % 3]), s) + 0.27 * pow(sin(PI * s), 0.8)
			var e := at + ahead * q.x + left * q.y + up * rise
			var d := (ahead * q.x + left * q.y).normalized()
			edge.append(e)
			base.append(at + d * 0.40 + up * 0.02)
			outs.append(d)
		for j in steps + 1:
			var e: Vector3 = edge[j]
			var b: Vector3 = base[j]
			var along: Vector3 = edge[mini(j + 1, steps)] - edge[maxi(j - 1, 0)]
			var m := along.cross(e - b).normalized()
			if m.dot(outs[j]) + m.dot(up) * 0.3 < 0.0:
				m = -m
			outs[j] = m
		for j in steps:
			var mid: Vector3 = ((edge[j] as Vector3) + edge[j + 1] + base[j] + base[j + 1]) * 0.25
			for d: float in [0.035, -0.035]:
				var o0: Vector3 = outs[j] * d
				var o1: Vector3 = outs[j + 1] * d
				k.dark.quad(base[j] + o0, edge[j] + o0, edge[j + 1] + o1, base[j + 1] + o1, INK, mid - ((outs[j] as Vector3) + outs[j + 1]) * d * 6.0)
			k.dark.quad(edge[j] + outs[j] * 0.035, edge[j + 1] + outs[j + 1] * 0.035, edge[j + 1] - outs[j + 1] * 0.035, edge[j] - outs[j] * 0.035, INK, mid)
		# The lace: fat at the corners, thin along the walls; the back wall's is worn through.
		for j in steps + 1:
			var s := j / float(steps)
			if side == 1 and s > 0.30 and s < 0.70:
				if lace.size() > 1:
					k.pale.tube(lace, widths, BONE, 5)
				lace = []
				widths = []
				continue
			lace.append((edge[j] as Vector3) + (outs[j] as Vector3) * 0.03 + up * 0.03)
			widths.append(0.060 + 0.060 * pow(1.0 - sin(PI * s), 2.0))
		if lace.size() > 1:
			k.pale.tube(lace, widths, BONE, 5)
	# The crown lit once where the brim's front wall leaves it.
	k.gouge(crown, Vector2(0.5, 0.45), Vector2(1.5, 1.25), 0.05, BONE, 0.0, 0.02)


## The staff of office: black, straight, shod in iron, a bone knob at its head and the
## flag under it. Gives back its foot, its head and the way it runs.
static func _staff(k: Knife, p: Dictionary) -> Array:
	var foot: Vector3 = p["foot"]
	var d: Vector3 = ((p["lie"] as Vector3) if "lie" in p else (p["right"] as Vector3) - foot).normalized()
	# Drawn out as the threat grows (the pen's hold), as big as its reach at the blow.
	var long := float(p.get("long", 1.0))
	var top := foot + d * STAFF * long
	var side := d.cross(Vector3.BACK).normalized()
	if side.length_squared() < 0.5:
		side = Vector3.RIGHT
	var face := side.cross(d).normalized()
	if face.z < 0.0:
		face = -face
	# Thick as a mace: a thinner staff is all rim and reads as a white stick from far off.
	k.dark.tube([foot, foot.lerp(top, 0.5) + side * 0.02, top], [0.105, 0.115, 0.10], INK, 6)
	k.dark.tube([foot - d * 0.02, foot + d * 0.34], [0.115, 0.125], GREY, 6)
	# The knob, pale as the chain: what he is from the top of the street. "Order!" swells
	# it to a mace's head as he heaves the staff up (`knob`).
	var knob := sqrt(long) * float(p.get("knob", 1.0))
	k.pale.tube([top - d * 0.04, top + d * 0.08 * knob, top + d * 0.24 * knob, top + d * 0.40 * knob, top + d * 0.46 * knob], [0.10, 0.20 * knob, 0.23 * knob, 0.15 * knob, 0.04], BONE, 8)
	var swell := float(p.get("knob", 1.0))
	k.sliver(top + d * 0.22 * knob + face * 0.24 * knob - side * 0.05, top + d * 0.10 * knob + face * 0.19 * knob + side * 0.10, 0.03 * swell, face, INK, Vector3.ZERO, k.pale)
	if swell > 1.3:
		# Swollen, it is a mace's head: a collar cut round its neck, a crack in its crown.
		k.sliver(top + d * 0.09 * knob + face * 0.17 * knob + side * 0.17 * knob, top + d * 0.07 * knob + face * 0.20 * knob - side * 0.13 * knob, 0.026 * swell, face, INK, face * 0.03 * knob, k.pale)
		k.sliver(top + d * 0.40 * knob + face * 0.08 * knob - side * 0.10 * knob, top + d * 0.30 * knob + face * 0.18 * knob + side * 0.02 * knob, 0.02 * swell, face, INK, Vector3.ZERO, k.pale)
	if not p.get("bare", false):
		_flag(k, top - d * 0.06, d, p.get("fly", Vector3(-1.0, 0.0, -0.3)), float(p.get("wave", 0.0)), float(p.get("limp", 0.0)), float(p.get("big", 1.0)))
	return [foot, top, d]


## The flag: a sick yellow, the only colour on him, flying from the staff's head; a
## few folds cut into it in ink, its fly torn.
static func _flag(k: Knife, top: Vector3, d: Vector3, fly: Vector3, wave: float, limp: float, big := 1.0) -> void:
	var out := (fly - d * fly.dot(d)).normalized()
	var face := out.cross(d).normalized()
	if face.z + face.y * 0.4 < 0.0:
		face = -face
	# Limp, it falls toward the staff.
	var bend := limp * 1.25
	var way := out * cos(bend) - d * sin(bend)
	var hoist := 0.66 * big
	var reach := 1.0 * big
	var cols := 6
	var rows := 2
	var front := []
	var back := []
	for r in rows + 1:
		var y := r / float(rows)
		var f_row := []
		var b_row := []
		for c in cols + 1:
			var x := c / float(cols)
			# Torn at the fly: a bite out of its middle, a tail at its foot.
			var long := reach * (0.86 if c == cols and r == 1 else 1.04 if c == cols and r == 2 else 1.0)
			var at := top - d * (y * hoist * (1.0 - 0.10 * x)) + way * x * long
			at += face * sin(x * 5.0 - wave * TAU + y * 0.7) * 0.12 * x * (1.0 - limp * 0.6)
			f_row.append(at + face * 0.022)
			b_row.append(at - face * 0.022)
		front.append(f_row)
		back.append(b_row)
	for r in rows:
		for c in cols:
			var mid: Vector3 = (front[r][c] + back[r + 1][c + 1]) * 0.5
			k.flag.quad(front[r][c], front[r][c + 1], front[r + 1][c + 1], front[r + 1][c], FLAG, mid - face)
			k.flag.quad(back[r][c], back[r][c + 1], back[r + 1][c + 1], back[r + 1][c], FLAG, mid + face)
	for c in cols:
		for r: int in [0, rows]:
			var mid: Vector3 = (front[r][c] + back[r][c + 1]) * 0.5
			k.flag.quad(front[r][c], front[r][c + 1], back[r][c + 1], back[r][c], FLAG, mid + d * (1.0 if r else -1.0))
	for r in rows:
		var mid: Vector3 = (front[r][cols] + back[r + 1][cols]) * 0.5
		k.flag.quad(front[r][cols], front[r + 1][cols], back[r + 1][cols], back[r][cols], FLAG, mid - way)
	# Its folds, in ink, where the ripple turns away.
	for n: int in [-2, -1, 0, 1, 2]:
		var x := (4.71 + wave * TAU - 0.35 + TAU * n) / 5.0
		if x < 0.18 or x > 0.92:
			continue
		var a := top + way * x * reach + face * (0.05 - 0.12 * x * (1.0 - limp * 0.6))
		k.sliver(a - d * 0.02, a - d * hoist * (0.55 + 0.2 * x) + way * 0.05, 0.03 + 0.012 * x, face, INK, Vector3.ZERO, k.flag)


## His arms: the right on the staff, the left on his hip, up, or on the staff too.
## Broad cuffs turned back, lit along their tops; big black-gloved hands.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, staff: Array) -> void:
	var f := h.turn(3.6)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var from := h.at(3.85, side * PI * 0.5, -0.20)
		var to: Vector3 = p.right if s == 0 else p.get("left", Vector3.ZERO)
		var bend := (f.x * side + Vector3.DOWN * 0.7 - f.z * 0.3).normalized()
		var curl := 0.9
		if s == 1 and p.get("both", false):
			# The left above the right on the staff.
			to = (staff[0] as Vector3) + (staff[2] as Vector3) * (((p.right as Vector3) - (staff[0] as Vector3)).length() + 0.62)
		elif s == 1 and p.get("akimbo", false):
			to = h.at(1.0, PI * 0.42, 0.12)
			bend = (f.x + Vector3.UP * 0.2 - f.z * 0.7).normalized()
		elif s == 1:
			curl = float(p.get("open", 0.6))
		var elbow := k.limb(k.dark, from, to, Vector2(1.02, 0.98), bend, [0.31, 0.26, 0.24, 0.29, 0.33], INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		var lift := Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y
		lift = lift.normalized() if lift.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.15) + lift * 0.27, from.lerp(elbow, 0.85) + lift * 0.23, 0.075 if s else 0.06, lift)
		# The cuff, turned back and broad as a bucket, its top lit.
		k.dark.tube([to - way * 0.50, to - way * 0.44, to - way * 0.06], [0.30, 0.42, 0.39], INK, 9)
		k.sliver(to - way * 0.46 + up * 0.40, to - way * 0.10 + up * 0.38, 0.08, up)
		k.hand(k.dark, to + way * 0.04, way, up, 0.82, curl, INK, 0.3, side)
		if s == 1 and p.has("brand"):
			_brand(k, to + way * 0.30, (p.brand as Vector3).normalized(), float(p.get("blaze", 1.0)))
		if s == 1 and p.get("scroll", false):
			_scroll(k, to + way * 0.30 + up * 0.10, way)


## The order he reads: a sheet unrolled from his fist to below his elbow, its foot
## curled, written over in uneven lines.
static func _scroll(k: Knife, at: Vector3, way: Vector3) -> void:
	var across := way.cross(Vector3.UP).normalized()
	if across.length_squared() < 0.5:
		across = Vector3.RIGHT
	var face := Vector3(0.0, 0.45, 1.0).normalized()
	var down := Vector3.DOWN + face * 0.08
	k.pale.tube([at - across * 0.36, at + across * 0.38], [0.085, 0.09], BONE, 7)
	var path := [at + face * 0.02, at + down * 0.40 + face * 0.08, at + down * 0.80 + face * 0.05, at + down * 1.05 + face * 0.14, at + down * 1.12 + face * 0.26]
	k.strap(k.pale, path, [0.33, 0.34, 0.32, 0.33, 0.31], 0.035, face, BONE)
	for c: Array in [[0.22, -0.24, 0.20, 0.022], [0.38, -0.26, 0.10, 0.02], [0.54, -0.22, 0.22, 0.022], [0.70, -0.25, -0.02, 0.02], [0.84, -0.20, 0.16, 0.018]]:
		var y := at + down * float(c[0]) + face * 0.10
		k.sliver(y + across * float(c[1]), y + across * float(c[2]), c[3], face, INK, Vector3.ZERO, k.pale)


## A firebrand: a stick bound in pitch, and the fire on it red with a bone heart; the
## fire bigger (`blaze`) as he swings it back to throw.
static func _brand(k: Knife, at: Vector3, d: Vector3, blaze := 1.0) -> void:
	k.dark.tube([at - d * 0.40, at + d * 0.40], [0.06, 0.07], INK, 6)
	k.dark.tube([at + d * 0.34, at + d * 0.48, at + d * 0.62], [0.10, 0.12, 0.08], INK, 7)
	_flame(k, at + d * 0.58, d, blaze)


## Fire: tongues of red in an ink line, a bone heart, never white.
static func _flame(k: Knife, at: Vector3, up: Vector3, size: float) -> void:
	var face := Vector3(0.0, 0.5, 1.0) - up * Vector3(0.0, 0.5, 1.0).dot(up)
	face = face.normalized() if face.length_squared() > 0.02 else Vector3.BACK
	var across := up.cross(face).normalized()
	var turn := Basis(across * size, up * size, face * size)
	k.plate(k.pale, [Vector2(-0.22, 0.0), Vector2(-0.05, -0.07), Vector2(0.19, 0.0), Vector2(0.24, 0.24), Vector2(0.11, 0.44), Vector2(0.16, 0.66), Vector2(0.03, 0.52), Vector2(-0.06, 0.82), Vector2(-0.13, 0.46), Vector2(-0.26, 0.30)], Transform3D(turn, at), 0.07, RED, RED)
	k.plate(k.marks, [Vector2(-0.08, 0.05), Vector2(0.08, 0.04), Vector2(0.06, 0.22), Vector2(-0.01, 0.38), Vector2(-0.07, 0.21)], Transform3D(turn, at + face * 0.06 * size), 0.02, BONE, BONE)


## On his back in the street: the belly up, the hat gone, the staff down and its flag
## where it fell; at the last the flag lies over him.
## Where the Colony bit him, on the hide of his body as it lies (`a` 0 is up):
## [u, a, half along, half round, depth] (knife.gd gnaw). The first opens his
## chest through the flag.
const BITES := [[2.3, 0.15, 0.6, 0.7, 0.45], [3.55, 1.0, 0.4, 0.55, 0.55], [0.8, -0.95, 0.4, 0.5, 0.55]]


static func _fallen(k: Knife, p: Dictionary) -> void:
	var down: float = p.down
	var gnawed: bool = p.get("gnawed", false)
	var flat := 1.0 - 0.22 * down
	var body := Knife.Hide.new([Vector3(-1.50, 0.36, 0.10), Vector3(-1.15, 0.52 * flat, 0.05), Vector3(-0.45, 0.68 * flat, 0.0), Vector3(0.25, 0.84 * flat, -0.02), Vector3(0.95, 0.58 * flat, 0.0)],
		[Vector2(0.30, 0.26), Vector2(0.95, 0.46 * flat), Vector2(0.86, 0.60 * flat), Vector2(0.84, 0.76 * flat), Vector2(0.90, 0.52 * flat)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.04 * cos(a * 5.0 + u), Vector3.UP)
	if gnawed:
		k.gnaw(body, BITES)
	k.skin(k.dark, body, 20 if not gnawed else 24, INK)
	# The skirts spread on the stone under his legs.
	k.plate(k.dark, [Vector2(0.55, -1.05), Vector2(1.30, -1.30), Vector2(1.80, -1.10), Vector2(2.10, -1.35), Vector2(2.25, -0.55), Vector2(1.95, 0.10), Vector2(2.30, 0.70), Vector2(2.05, 1.30), Vector2(1.40, 1.15), Vector2(0.95, 1.40), Vector2(0.55, 1.05)],
		Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0, 0.07, 0)), 0.10, INK)
	for c: Array in [[1.75, 0.02, 0.58], [1.35, 0.9, 0.48], [0.62, 0.62, -0.42]]:
		if not gnawed or Knife.clear_of(BITES, [c[0], c[1], c[0] + c[2], c[1] * 1.1]):
			k.gouge(body, Vector2(c[0], c[1]), Vector2(c[0] + c[2], c[1] * 1.1), 0.10, BONE, 0.0, 0.05)
	if gnawed:
		k.wounds(body, BITES, 3, 0.065)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle := Vector3(2.65 - 0.12 * s, 0.24, side * 0.55)
		var from := Vector3(1.0, 0.45, side * 0.32)
		var knee := Knife.joint(from, ankle, 0.85, 0.85, Vector3(0, 1, 0))
		k.dark.tube([from, from.lerp(knee, 0.5), knee], [0.30, 0.28, 0.24], INK, 7)
		k.pale.tube([knee - (knee - from).normalized() * 0.02, knee + (ankle - knee).normalized() * 0.12], [0.225, 0.215], INK, 7)
		k.pale.tube([knee + (ankle - knee).normalized() * 0.12, knee.lerp(ankle, 0.45), ankle], [0.20, 0.23, 0.13], BONE, 8)
		var toe := Vector3(0.25, 1.0, side * 0.25).normalized()
		k.dark.tube([ankle - toe * 0.12, ankle + toe * 0.14, ankle + toe * 0.38], [0.15, 0.17, 0.11], INK, 7)
		k.pale.box(ankle + toe * 0.18 + Vector3(0.14, 0.0, 0.0), Vector3(0.05, 0.20, 0.16), Basis.IDENTITY, BONE)
	# Arms flung wide, hands open.
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var from := Vector3(-1.05, 0.55 * flat, side * 0.80)
		var to := Vector3(-0.95 + 0.6 * s, 0.18, side * 1.95)
		if gnawed and s == 1:
			# His left arm, flung wide, picked to the bone.
			k.picked(from, Knife.joint(from, to, 0.85, 0.80, Vector3(0, 1, 0)), to, 0.3, 0.085, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, Vector2(0.85, 0.80), Vector3(0, 1, 0), [0.29, 0.25, 0.23, 0.28, 0.32], INK, 8)
		var way := (to - elbow).normalized()
		k.dark.tube([to - way * 0.42, to - way * 0.36, to - way * 0.04], [0.28, 0.37, 0.34], INK, 9)
		k.sliver(to - way * 0.40 + Vector3(0, 0.34, 0), to - way * 0.10 + Vector3(0, 0.33, 0), 0.07, Vector3.UP)
		k.hand(k.dark, to + way * 0.04, way, Vector3.UP, 0.78, 0.2, INK, 0.45, side)
	# The bands, and the chain still across him.
	for s: float in [-1.0, 1.0]:
		k.strap(k.pale, [Vector3(-1.36, 0.66 * flat + 0.12, s * 0.05), Vector3(-1.02, 0.86 * flat + 0.04, s * 0.14), Vector3(-0.70, 0.96 * flat + 0.02, s * 0.20)], [0.10, 0.16, 0.15], 0.05, Vector3.UP, BONE)
	for i in 9:
		var t := (i + 0.5) / 9.0
		var link := body.at(lerpf(0.9, 3.5, t), lerpf(0.85, -0.75, t), 0.07)
		var along := (body.at(lerpf(0.9, 3.5, t + 0.02), lerpf(0.85, -0.75, t + 0.02), 0.07) - link).normalized()
		var out := body.out(lerpf(0.9, 3.5, t), lerpf(0.85, -0.75, t))
		var across := out.cross(along).normalized()
		var ring := []
		for j in 10:
			var th := TAU * j / 9.0
			ring.append(link + along * cos(th) * 0.20 + (across if i % 2 == 0 else out) * sin(th) * (0.12 if i % 2 == 0 else 0.07))
		k.pale.tube(ring, Knife.taper(0.058, 0.058, 10), BONE_FAR, 5)
	k.plate(k.marks, [Vector2(-0.25, -0.22), Vector2(0.22, -0.24), Vector2(0.28, 0.01), Vector2(0.22, 0.19), Vector2(-0.21, 0.20), Vector2(-0.28, 0.03)], Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0.62, 0.10, -1.05)), 0.12, TRIM)
	_key_ring(k, Vector3(0.75, 0.10, 1.15), Vector3.UP, Vector3.RIGHT, 1.3)
	# The head, face to the sky, the wig spread under it, and the hat rolled off.
	var crown := Vector3(-1.85, 0.40, 0.10)
	var face := Vector3(-0.35, 0.94, 0.0).normalized()
	var up := face.cross(Vector3.BACK).normalized() * -1.0
	_skull(k, crown, face, up, Vector3.BACK, float(p.get("jaw", 0.0)))
	_wig(k, crown, face, up, Vector3.BACK)
	_hat(k, Vector3(-2.55, 0.16, 1.10), Vector3(0.55, 0.80, 0.25).normalized(), Vector3(0.6, -0.3, 0.75).normalized())
	if down < 0.3:
		# Still coming down: the staff falls after him.
		_staff(k, {"foot": Vector3(-0.6, 0.0, -1.45), "lie": Vector3(-0.62, 0.48, -0.62), "fly": Vector3(-0.4, -0.2, 1.0), "limp": 0.5, "wave": 0.3})
	elif not p.get("drape", false):
		_staff(k, {"foot": Vector3(2.3, 0.08, -1.30), "lie": Vector3(-1.0, 0.0, -0.08), "fly": Vector3(0.0, 0.0, 1.0), "wave": 0.15})
	else:
		# The flag is off the staff and over his belly: one yellow, not two; the face and
		# the wig still show above it.
		_staff(k, {"foot": Vector3(2.6, 0.08, -0.95), "lie": Vector3(-1.0, 0.0, -0.10), "bare": true})
		_shroud(k, body, gnawed)


## His flag, laid over his chest and belly.
static func _shroud(k: Knife, body: Knife.Hide, gnawed := false) -> void:
	var rows := 4
	var cols := 5
	var sheet := []
	for r in rows + 1:
		var line := []
		for c in cols + 1:
			var u := lerpf(1.0, 3.2, r / float(rows))
			var a := lerpf(-1.55, 1.55, c / float(cols))
			var at := body.at(u, a, 0.14 + 0.05 * sin(c * 2.1 + r))
			at.y = maxf(at.y, 0.06)
			line.append(at)
		sheet.append(line)
	for r in rows:
		for c in cols:
			var uc := lerpf(1.0, 3.2, (r + 0.5) / rows)
			var ac := lerpf(-1.55, 1.55, (c + 0.5) / cols)
			if gnawed and not Knife.clear_of(BITES, [uc, ac, uc, ac]):
				# Eaten through where they ate him.
				continue
			k.flag.quad(sheet[r][c], sheet[r][c + 1], sheet[r + 1][c + 1], sheet[r + 1][c], FLAG, body.middle(lerpf(1.0, 3.2, (r + 0.5) / rows)))
	for c: Array in [[1.4, -0.9, 2.9, -0.75, 0.06], [1.2, 0.55, 2.7, 0.8, 0.05]]:
		if gnawed and not Knife.clear_of(BITES, c):
			continue
		k.sliver(body.at(c[0], c[1], 0.21), body.at(c[2], c[3], 0.21), c[4], Vector3.UP, INK, Vector3.ZERO, k.flag)
