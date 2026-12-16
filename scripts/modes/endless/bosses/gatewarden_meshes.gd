extends RefCounted
## The Gatewarden: the Town's man at its gate on the First Night. A long wet
## watch-cloak to his boots, a kettle hat with its brim pulled down over his face
## and two slots cut in it to see by, the gate's keys at his hip and a lantern in
## his other hand; the halberd taller than he is. The lantern lights him from
## below on his left, so the light is cut up his folds from the hem.
## Every blow is as long as its mark (docs/work/gods/anim/gatewarden.md): the
## halberd grows through the hold and its head lies at the mark's end on the
## drawing it lands. His fire is his own, never red: black tongues, the enemy's
## ink up their middles, a bone heart.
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
## How far figure.gd leans him back to the page (its LEAN).
const LEAN := 0.46
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"cock": false, "lift": false, "hold": false, "hold1": false, "hold2": false, "feint": true, "over0": false, "over1": false, "smite": true, "bury": true, "chop": true, "tug": true, "tug2": true, "wind": true, "gather": true, "gather2": true, "gather3": true, "swept": true, "swept2": true, "draw": false, "coil": false, "coil2": false, "coil3": false, "lunge": true, "lunge2": true, "recoil": false, "hoist2": false, "hoist3": false, "spring": true, "fly": true, "fly2": true, "smash": true, "smash2": true, "plunged": true, "plunged2": true, "plunged3": true, "hook0": true, "hook1": true, "hook2": true, "hooked": true, "hooked2": true, "haul": true}
## His actions drawn from their own start (figure.gd), so that every blow opens on
## its gather and lands on the tick it lands.
const BLOWS := ["entrance", "chop", "delayed", "stuck", "sweep", "swept", "thrust", "lunged", "lantern", "dash", "smashed", "roar", "spent", "crouch", "leap", "drop", "landed", "death", "hook", "hooked", "knock", "knock_rest"]
## Bitten in the stones he still heaves at it: no flinch.
const BRACED := ["stuck"]
const SHOWN := ["walk0", "hold2", "smite", "swept", "lunge", "fly", "smash", "plunged"]
## How far up the haft from his right hand the halberd's head sits.
const HEAD := 2.35
## His drop: how high he is first seen, and from how far through it (seen as the
## ring stops following the Lead Rat, gatewarden.gd DROP_TRACK).
const DROP_HIGH := 14.0
const DROP_SEEN := 0.5
## The Knock's three blows (gatewarden.md), seconds into it: gatewarden.gd lands its
## rings and starts each knock's drawing on these; change both together.
const KNOCKS := [0.95, 1.55, 2.15]
## How far off the stones he is on the third knock; its butt reaches down so far under him.
const AIRBORNE := 0.9
## A landing's jolt through him: the squash of the drawing a blow lands on.
const JOLT := Vector3(1.1, 0.9, 1.1)
## His fire's tongues: across, how tall, how wide, how they bow (field_burner_meshes.gd `flame`).
const TONGUES := [[0.0, 1.45, 0.24, 0.3], [-0.34, 1.0, 0.17, -0.6], [0.32, 1.15, 0.19, 0.9], [-0.12, 0.6, 0.14, 2.0], [0.42, 0.7, 0.12, 1.4]]
## A held drawing's shake, every other drawing.
const SHAKE := Vector3(1.025, 0.975, 1.025)
## The chop's and the thrust's iron where it bit and after, laid back by his lean as the
## Hook's is (`_ground`), so that from ahead it meets its mark; with the lean each drawing
## is shown at besides LEAN (drawing() gives figure.gd these), for the lean it undoes.
const LAID := {"smite": -0.22, "bury": -0.16, "chop": -0.08, "tug2": 0.0, "tug": 0.0, "lunge": -0.18, "lunge2": -0.12}
## From ahead the thrust's iron is driven down nearer the stones (its head this high), so
## that its spike ends on the end of its mark there and not above it, short on the page.
const LOW := {"lunge": 0.6, "lunge2": 0.6}

## bend: loin, chest, shoulders, neck, in degrees ahead. grip: his right hand on
## the haft; axis: up the haft; edge: where the blade looks; off: how far up the
## haft the left hand holds (none: `left` is where that hand is). lamp: "hand"
## (the left hand carries it), "belt" or "ground" (dropped at `lamp_at`, lying over
## by `lie`). blow: the halberd's iron grown by; long: its haft drawn out by.
## fire: the lantern's flame (1 fills the cage); spill: its oil burning on the stones.
## streak: the print the blow leaves ("chop", "sweep").
const POSES := {
	"walk0": {"bend": [12, 22, 34, 52], "twist": -8, "step": 0.55, "grip": Vector3(-1.55, 2.35, 0.55), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.1, "lamp": "hand", "left": Vector3(1.55, 1.30, 0.95), "open": 0.1},
	"walk1": {"bend": [10, 20, 32, 50], "twist": -3, "step": 0.1, "bob": 0.14, "grip": Vector3(-1.55, 2.5, 0.5), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.25, "lamp": "hand", "left": Vector3(1.60, 1.40, 0.45), "open": 0.1},
	"walk2": {"bend": [13, 23, 36, 54], "twist": 8, "step": -0.55, "grip": Vector3(-1.55, 2.35, 0.40), "axis": Vector3(-0.06, 1, 0.12), "edge": Vector3(-1, 0, 0), "butt": 2.1, "lamp": "hand", "left": Vector3(1.55, 1.32, -0.10), "open": 0.1},
	"walk3": {"bend": [10, 20, 32, 50], "twist": 3, "step": -0.1, "bob": 0.14, "grip": Vector3(-1.55, 2.5, 0.45), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.25, "lamp": "hand", "left": Vector3(1.60, 1.40, 0.30), "open": 0.1},
	# Between blows: the point of it on you, the lantern at his belt.
	"guard": {"bend": [8, 18, 30, 50], "twist": -22, "step": 0.5, "wide": 0.25, "sink": 0.12, "grip": Vector3(-1.30, 1.95, 0.0), "axis": Vector3(0.22, 0.40, 0.89), "edge": Vector3(0, 1, 0), "off": 0.95, "butt": 0.9},
	# He breathes in his guard: the shoulders up, the point dips and comes back.
	"guard2": {"bend": [10, 21, 34, 54], "twist": -20, "step": 0.5, "wide": 0.25, "sink": 0.19, "grip": Vector3(-1.30, 1.86, 0.05), "axis": Vector3(0.22, 0.30, 0.93), "edge": Vector3(0, 1, 0), "off": 0.95, "butt": 0.9},
	# The chop: down on his knees first, then up over his back, held there while the
	# iron grows to the length of its mark.
	"cock": {"bend": [4, 12, 26, 48], "twist": -18, "step": -0.15, "wide": 0.28, "sink": 0.34, "grip": Vector3(-1.05, 2.75, -0.10), "axis": Vector3(0.16, 0.72, -0.68), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7},
	"lift": {"bend": [-10, -4, 10, 34], "twist": -14, "step": -0.45, "wide": 0.2, "grip": Vector3(-0.80, 4.05, -0.45), "axis": Vector3(0.12, 0.42, -0.90), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7, "blow": 1.1, "long": 1.08},
	"hold": {"bend": [-18, -12, 4, 26], "twist": -20, "step": -0.6, "wide": 0.2, "grip": Vector3(-0.70, 4.35, -0.65), "axis": Vector3(0.10, 0.62, -0.78), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7, "blow": 1.25, "long": 1.18},
	"hold1": {"bend": [-24, -17, 0, 22], "twist": -24, "step": -0.65, "wide": 0.22, "sink": 0.04, "grip": Vector3(-0.64, 4.45, -0.82), "axis": Vector3(0.08, 0.52, -0.85), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7, "blow": 1.4, "long": 1.3},
	"hold2": {"bend": [-27, -20, -3, 19], "twist": -27, "step": -0.68, "wide": 0.24, "sink": 0.08, "grip": Vector3(-0.60, 4.38, -0.95), "axis": Vector3(0.07, 0.46, -0.88), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7, "blow": 1.55, "long": 1.4},
	# The delayed chop's feint: thrown forward as if it fell, and it does not.
	"feint": {"bend": [12, 24, 38, 58], "twist": -8, "step": 0.55, "sink": 0.34, "fore": 0.12, "wide": 0.4, "grip": Vector3(-0.72, 3.80, 0.45), "axis": Vector3(0.08, 0.88, 0.47), "edge": Vector3(0, 0, 1), "off": -0.75, "butt": 0.7, "blow": 1.35, "long": 1.28},
	# Then back past where any chop goes, the iron laid out behind his hat like a
	# maul, his whole back bent after it, shaking.
	"over0": {"bend": [-30, -26, -8, 16], "twist": -30, "step": -0.78, "wide": 0.3, "sink": 0.12, "fore": -0.15, "grip": Vector3(-0.56, 4.30, -1.20), "axis": Vector3(0.06, 0.16, -0.98), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7, "blow": 1.62, "long": 1.48},
	"over1": {"bend": [-33, -28, -10, 13], "twist": -33, "step": -0.8, "wide": 0.32, "sink": 0.16, "fore": -0.18, "grip": Vector3(-0.52, 4.18, -1.32), "axis": Vector3(0.05, 0.08, -0.99), "edge": Vector3(0, 1, 0), "off": -0.75, "butt": 0.7, "blow": 1.78, "long": 1.56},
	# The blow, on one drawing: already in the stones at the end of its mark, his
	# whole weight over it, the print of its fall over his head.
	"smite": {"bend": [28, 46, 62, 82], "twist": 10, "step": 0.95, "sink": 0.6, "fore": 0.2, "wide": 0.62, "grip": Vector3(-0.50, 1.50, 1.78), "axis": Vector3(0.03, -0.13, 0.99), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true, "blow": 1.7, "long": 1.75, "streak": "chop"},
	"bury": {"bend": [34, 54, 70, 90], "twist": 12, "step": 1.0, "sink": 0.72, "fore": 0.3, "wide": 0.66, "grip": Vector3(-0.48, 1.36, 1.88), "axis": Vector3(0.03, -0.11, 0.99), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true, "blow": 1.62, "long": 1.72},
	"chop": {"bend": [22, 38, 54, 72], "twist": 8, "step": 0.85, "sink": 0.5, "fore": 0.1, "wide": 0.6, "grip": Vector3(-0.55, 1.62, 1.55), "axis": Vector3(0.03, -0.16, 0.99), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true, "blow": 1.5, "long": 1.85},
	# He hauls it out of the stones leaning back on it; the iron stays where it bit.
	"tug": {"bend": [-8, 2, 22, 50], "twist": 2, "step": 0.75, "sink": 0.36, "fore": -0.35, "wide": 0.55, "grip": Vector3(-0.70, 1.85, 1.25), "axis": Vector3(0.03, -0.20, 0.98), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true, "blow": 1.4, "long": 2.0},
	"tug2": {"bend": [-18, -8, 12, 44], "twist": -2, "step": 0.8, "sink": 0.44, "fore": -0.5, "wide": 0.62, "grip": Vector3(-0.70, 1.92, 1.02), "axis": Vector3(0.03, -0.21, 0.98), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true, "blow": 1.36, "long": 2.1},
	"free": {"bend": [8, 18, 30, 50], "twist": -12, "step": 0.5, "sink": 0.18, "wide": 0.3, "grip": Vector3(-1.15, 2.15, 0.45), "axis": Vector3(0.16, 0.45, 0.88), "edge": Vector3(0, 1, 0), "off": 0.95, "butt": 0.9, "blow": 1.12, "long": 1.1},
	# The sweep: round to his right, low and far out, then through to his left.
	"wind": {"bend": [8, 20, 32, 50], "twist": -34, "step": -0.15, "sink": 0.2, "wide": 0.3, "grip": Vector3(-1.70, 2.05, -0.15), "axis": Vector3(-0.80, 0.42, 0.42), "edge": Vector3(-0.6, 0, 0.8), "off": -0.8, "butt": 0.8, "blow": 1.1, "long": 1.05},
	"gather": {"bend": [10, 22, 34, 50], "twist": -50, "step": -0.5, "sink": 0.25, "wide": 0.35, "grip": Vector3(-1.90, 1.90, -0.50), "axis": Vector3(-0.62, 0.10, -0.78), "edge": Vector3(-0.6, 0, 0.8), "off": -0.8, "butt": 0.8, "blow": 1.25, "long": 1.2},
	"gather2": {"bend": [14, 26, 38, 54], "twist": -62, "step": -0.62, "sink": 0.38, "wide": 0.45, "grip": Vector3(-2.0, 1.55, -0.72), "axis": Vector3(-0.56, -0.04, -0.83), "edge": Vector3(-0.6, 0, 0.8), "off": -0.8, "butt": 0.8, "blow": 1.42, "long": 1.35},
	"gather3": {"bend": [16, 28, 40, 56], "twist": -66, "step": -0.64, "sink": 0.42, "wide": 0.47, "grip": Vector3(-2.02, 1.50, -0.80), "axis": Vector3(-0.52, -0.05, -0.85), "edge": Vector3(-0.6, 0, 0.8), "off": -0.8, "butt": 0.8, "blow": 1.48, "long": 1.38},
	# The blow, on one drawing: past the arc's far end, the groove it cut behind it.
	"swept": {"bend": [16, 30, 42, 56], "twist": 62, "step": 0.85, "sink": 0.42, "fore": 0.1, "wide": 0.5, "grip": Vector3(1.35, 1.62, 0.95), "axis": Vector3(0.99, -0.12, 0.04), "edge": Vector3(0.4, 0, -0.9), "off": -0.8, "butt": 0.8, "blow": 1.55, "long": 1.35, "streak": "sweep"},
	"swept2": {"bend": [18, 32, 44, 58], "twist": 72, "step": 0.9, "sink": 0.45, "fore": 0.05, "wide": 0.52, "grip": Vector3(1.3, 1.62, 0.55), "axis": Vector3(0.95, -0.12, -0.28), "edge": Vector3(0.2, 0, -1.0), "off": -0.8, "butt": 0.8, "blow": 1.42, "long": 1.3},
	"unwind": {"bend": [10, 20, 32, 50], "twist": 26, "step": 0.55, "sink": 0.22, "wide": 0.35, "grip": Vector3(0.35, 2.00, 0.90), "axis": Vector3(0.62, 0.30, 0.72), "edge": Vector3(0.4, 0, -0.9), "off": -0.8, "butt": 0.8, "blow": 1.15, "long": 1.1},
	# Spent: he leans on it, both hands up the haft and his hat over them.
	"spent0": {"bend": [18, 34, 52, 88], "twist": -6, "step": 0.35, "sink": 0.2, "wide": 0.3, "grip": Vector3(-0.35, 2.75, 1.45), "axis": Vector3(0.03, 1, 0.04), "edge": Vector3(-1, 0, 0), "off": 0.32, "butt": 2.75},
	"spent1": {"bend": [22, 40, 58, 98], "twist": -8, "step": 0.35, "sink": 0.27, "wide": 0.3, "grip": Vector3(-0.35, 2.60, 1.45), "axis": Vector3(0.03, 1, 0.04), "edge": Vector3(-1, 0, 0), "off": 0.32, "butt": 2.6},
	# The breath in: shoulders and hat heave up off his hands.
	"spent2": {"bend": [14, 28, 44, 76], "twist": -4, "step": 0.35, "sink": 0.12, "wide": 0.3, "grip": Vector3(-0.35, 2.85, 1.40), "axis": Vector3(0.03, 1, 0.04), "edge": Vector3(-1, 0, 0), "off": 0.34, "butt": 2.85},
	# The thrust: drawn back over his right shoulder, the butt climbing behind his
	# hat and the spike low before him (seen from ahead it is a long slant, not a
	# dot), further and further, then out to the end of its mark, nine metres.
	"draw": {"bend": [6, 14, 26, 44], "twist": -36, "step": -0.55, "sink": 0.3, "wide": 0.4, "grip": Vector3(-1.45, 3.25, -1.0), "axis": Vector3(-0.17, -0.59, 0.79), "edge": Vector3(0, 1, 0), "off": 1.15, "butt": 0.9, "blow": 1.1, "long": 1.1},
	"coil": {"bend": [4, 12, 24, 42], "twist": -44, "step": -0.7, "sink": 0.38, "wide": 0.42, "grip": Vector3(-1.50, 3.60, -1.35), "axis": Vector3(-0.20, -0.62, 0.76), "edge": Vector3(0, 1, 0), "off": 1.15, "butt": 1.0, "blow": 1.22, "long": 1.2},
	"coil2": {"bend": [2, 10, 22, 40], "twist": -52, "step": -0.82, "sink": 0.44, "wide": 0.46, "grip": Vector3(-1.55, 3.90, -1.65), "axis": Vector3(-0.22, -0.62, 0.75), "edge": Vector3(0, 1, 0), "off": 1.15, "butt": 1.1, "blow": 1.36, "long": 1.32},
	"coil3": {"bend": [1, 8, 20, 38], "twist": -55, "step": -0.84, "sink": 0.47, "wide": 0.48, "grip": Vector3(-1.57, 4.00, -1.75), "axis": Vector3(-0.23, -0.62, 0.75), "edge": Vector3(0, 1, 0), "off": 1.15, "butt": 1.15, "blow": 1.4, "long": 1.36},
	"lunge": {"bend": [20, 32, 42, 56], "twist": 14, "step": 1.2, "sink": 0.6, "fore": 0.45, "wide": 0.52, "grip": Vector3(-0.55, 1.95, 1.65), "axis": Vector3(0.04, -0.05, 1), "edge": Vector3(0, 1, 0), "off": 1.1, "butt": 0.8, "blow": 1.5, "long": 2.0},
	# Past where it struck, all his weight on his front foot; then he draws it back.
	"lunge2": {"bend": [26, 38, 48, 60], "twist": 18, "step": 1.3, "sink": 0.7, "fore": 0.6, "wide": 0.56, "grip": Vector3(-0.50, 1.85, 1.95), "axis": Vector3(0.04, -0.07, 1), "edge": Vector3(0, 1, 0), "off": 1.1, "butt": 0.8, "blow": 1.45, "long": 2.05},
	"recoil": {"bend": [10, 20, 30, 48], "twist": -12, "step": 0.6, "sink": 0.3, "wide": 0.4, "grip": Vector3(-0.95, 2.0, 0.45), "axis": Vector3(0.10, 0.12, 1), "edge": Vector3(0, 1, 0), "off": 1.0, "butt": 0.8, "blow": 1.2, "long": 1.4},
	"recoil2": {"bend": [8, 18, 30, 50], "twist": -14, "step": 0.55, "sink": 0.22, "wide": 0.35, "grip": Vector3(-1.10, 2.0, 0.25), "axis": Vector3(0.16, 0.30, 0.94), "edge": Vector3(0, 1, 0), "off": 1.0, "butt": 0.85, "blow": 1.05, "long": 1.1},
	# The Hook: the halberd thrown out flat along the stones past you, the hook turned
	# in toward him, run out further each beat and his whole body after it ...
	"hook0": {"bend": [18, 32, 44, 60], "twist": -12, "step": 0.75, "sink": 0.42, "fore": 0.2, "wide": 0.42, "grip": Vector3(-0.75, 1.30, 1.45), "far": Vector3(-0.45, 0.2, 5.6), "edge": Vector3(1, 0, 0), "flat": true, "off": 0.95, "butt": 1.0, "blow": 1.2, "fluke": 0.95},
	"hook1": {"bend": [24, 40, 54, 70], "twist": -8, "step": 0.95, "sink": 0.55, "fore": 0.35, "wide": 0.5, "grip": Vector3(-0.70, 1.05, 1.75), "far": Vector3(-0.5, 0.17, 7.2), "edge": Vector3(1, 0, 0), "flat": true, "off": 1.0, "butt": 1.05, "blow": 1.32, "fluke": 1.0},
	"hook2": {"bend": [28, 46, 60, 78], "twist": -6, "step": 1.1, "sink": 0.62, "fore": 0.45, "wide": 0.55, "grip": Vector3(-0.66, 0.90, 1.95), "far": Vector3(-0.55, 0.15, 8.3), "edge": Vector3(1, 0, 0), "flat": true, "off": 1.05, "butt": 1.1, "blow": 1.42, "fluke": 1.05},
	# ... then the yank, on one drawing: thrown back on his heels, the haft run back
	# through his hands, the hook at his knees and its groove in the stones behind it.
	"hooked": {"bend": [-34, -26, -10, 14], "twist": 10, "step": 0.8, "sink": 0.36, "fore": -0.6, "wide": 0.55, "grip": Vector3(-0.85, 2.45, -0.55), "far": Vector3(-0.35, 0.55, 1.55), "edge": Vector3(1, 0.8, 0), "off": 0.95, "butt": 1.9, "blow": 1.38, "fluke": 1.12, "streak": "drag"},
	"hooked2": {"bend": [-40, -32, -14, 10], "twist": 14, "step": 0.9, "sink": 0.44, "fore": -0.75, "wide": 0.6, "grip": Vector3(-0.95, 2.60, -0.95), "far": Vector3(-0.42, 0.5, 1.05), "edge": Vector3(1, 0.8, 0), "off": 0.9, "butt": 2.1, "blow": 1.3, "fluke": 1.06},
	# Hauling the iron up off the stones, his weight still back.
	"haul": {"bend": [-10, -2, 14, 36], "twist": 6, "step": 0.65, "sink": 0.34, "fore": -0.3, "wide": 0.5, "grip": Vector3(-1.0, 2.35, -0.35), "far": Vector3(-0.38, 0.85, 1.6), "edge": Vector3(1, 0.8, 0), "off": 0.95, "butt": 1.5, "blow": 1.2, "fluke": 1.0},
	# The Knock, calling the hour: the halberd upended and raised in both hands, the
	# lantern at his belt, then the butt rammed down on the stones three times, each
	# harder than the last, the third with both his feet off them.
	"knock_lift0": {"bend": [16, 28, 42, 60], "twist": -20, "step": 0.3, "sink": 0.45, "wide": 0.5, "grip": Vector3(-1.30, 1.95, 1.15), "axis": Vector3(-0.06, 1, 0.02), "edge": Vector3(-1, 0, 0), "off": 1.0, "butt": 1.65, "shoe": 1.25},
	"knock_lift1": {"bend": [-16, -10, 2, 24], "twist": -24, "step": 0.2, "sink": -0.16, "wide": 0.32, "grip": Vector3(-1.40, 4.15, 1.05), "axis": Vector3(-0.08, 1, 0.03), "edge": Vector3(-1, 0, 0), "off": 1.05, "butt": 2.35, "shoe": 1.4},
	"knock1": {"bend": [20, 34, 48, 66], "twist": -14, "step": 0.35, "sink": 0.48, "wide": 0.5, "grip": Vector3(-0.98, 1.62, 1.80), "axis": Vector3(-0.12, 1, -0.30), "edge": Vector3(-1, 0, 0), "off": 0.92, "butt": 1.72, "long": 1.2, "shoe": 1.4, "shards": 1.0},
	"knock2": {"bend": [26, 42, 58, 78], "twist": -16, "step": 0.42, "sink": 0.66, "wide": 0.6, "grip": Vector3(-0.98, 1.36, 1.90), "axis": Vector3(-0.12, 1, -0.30), "edge": Vector3(-1, 0, 0), "off": 0.88, "butt": 1.45, "long": 1.3, "shoe": 1.5, "shards": 1.3},
	"knock3": {"bend": [12, 24, 38, 60], "twist": -18, "step": 0.45, "sink": -0.2, "air": 1.0, "tuck": true, "wide": 0.5, "grip": Vector3(-0.95, 2.40, 1.85), "axis": Vector3(-0.08, 1, -0.20), "edge": Vector3(-1, 0, 0), "off": 0.62, "butt": 3.38, "long": 1.4, "shoe": 1.65, "shards": 1.65},
	# Then he leans on it over the broken stones, and breathes.
	"knock_rest0": {"bend": [22, 40, 58, 90], "twist": -16, "step": 0.4, "sink": 0.4, "wide": 0.52, "grip": Vector3(-0.98, 2.25, 1.72), "axis": Vector3(-0.10, 1, -0.22), "edge": Vector3(-1, 0, 0), "off": 0.3, "butt": 2.31, "shoe": 1.65, "shards": 1.65, "broken": true},
	"knock_rest1": {"bend": [14, 30, 46, 74], "twist": -14, "step": 0.4, "sink": 0.26, "wide": 0.52, "grip": Vector3(-0.98, 2.42, 1.70), "axis": Vector3(-0.10, 1, -0.22), "edge": Vector3(-1, 0, 0), "off": 0.32, "butt": 2.49, "shoe": 1.65, "shards": 1.65, "broken": true},
	# The lantern: held up to see you by, the fire climbing out of its cage; up over
	# his hat as he coils to run; leapt with; broken on the stones where you stood.
	"hoist": {"bend": [-6, 0, 12, 30], "twist": 10, "step": 0.2, "grip": Vector3(-1.55, 2.5, 0.45), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.25, "lamp": "hand", "left": Vector3(1.95, 5.75, 1.05), "open": 0.1, "fire": 1.8},
	"hoist1": {"bend": [-10, -5, 8, 26], "twist": 14, "step": 0.25, "grip": Vector3(-1.55, 2.55, 0.45), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.3, "lamp": "hand", "left": Vector3(1.85, 6.25, 1.25), "open": 0.1, "fire": 2.3},
	"hoist2": {"bend": [10, 16, 24, 40], "twist": -16, "step": -0.4, "sink": 0.25, "grip": Vector3(-1.55, 2.4, 0.45), "axis": Vector3(-0.06, 1, 0.10), "edge": Vector3(-1, 0, 0), "butt": 2.15, "lamp": "hand", "left": Vector3(2.3, 6.5, 0.4), "open": 0.1, "fire": 2.7},
	"hoist3": {"bend": [14, 20, 28, 44], "twist": -22, "step": -0.55, "sink": 0.38, "wide": 0.3, "grip": Vector3(-1.55, 2.25, 0.6), "axis": Vector3(-0.08, 1, 0.18), "edge": Vector3(-1, 0, 0), "butt": 2.0, "lamp": "hand", "left": Vector3(2.5, 6.8, 0.0), "open": 0.1, "fire": 3.0},
	# The dash is a leap: off his front foot, up with the lantern over his hat, down on it.
	"spring": {"bend": [26, 38, 48, 62], "twist": -12, "step": 0.95, "sink": 0.5, "fore": 0.35, "wide": 0.35, "grip": Vector3(-1.6, 1.85, -0.4), "axis": Vector3(-0.15, 0.35, -0.92), "edge": Vector3(0, 1, 0), "butt": 0.7, "lamp": "hand", "left": Vector3(1.75, 2.3, -1.7), "open": 0.1, "fire": 2.6},
	"fly": {"bend": [-8, -2, 12, 34], "twist": 8, "step": 0.7, "air": 1.0, "wide": 0.35, "grip": Vector3(-1.55, 2.6, -0.5), "axis": Vector3(-0.12, 0.40, -0.9), "edge": Vector3(0, 1, 0), "butt": 0.7, "lamp": "hand", "left": Vector3(0.85, 6.9, 0.35), "open": 0.1, "fire": 2.8},
	"fly2": {"bend": [16, 30, 44, 62], "twist": -6, "step": 0.8, "air": 1.0, "wide": 0.4, "grip": Vector3(-1.6, 2.4, -0.3), "axis": Vector3(-0.15, 0.35, -0.92), "edge": Vector3(0, 1, 0), "butt": 0.7, "lamp": "hand", "left": Vector3(1.2, 5.0, 2.3), "open": 0.1, "fire": 2.9},
	"smash": {"bend": [30, 48, 62, 84], "twist": -10, "step": 0.9, "sink": 0.7, "wide": 0.6, "grip": Vector3(-1.70, 2.05, 0.20), "axis": Vector3(-0.10, 1, 0.12), "edge": Vector3(-1, 0, 0), "butt": 1.95, "lamp": "hand", "left": Vector3(0.70, 1.45, 2.40), "open": 0.1, "fire": 1.9, "spill": 2.6},
	"smash2": {"bend": [36, 54, 68, 90], "twist": -12, "step": 0.95, "sink": 0.82, "wide": 0.65, "grip": Vector3(-1.72, 1.95, 0.25), "axis": Vector3(-0.10, 1, 0.12), "edge": Vector3(-1, 0, 0), "butt": 1.85, "lamp": "hand", "left": Vector3(0.65, 1.42, 2.55), "open": 0.1, "fire": 1.5, "spill": 2.2},
	"rise1": {"bend": [16, 30, 44, 64], "twist": -6, "step": 0.6, "sink": 0.38, "wide": 0.45, "grip": Vector3(-1.65, 2.15, 0.25), "axis": Vector3(-0.10, 1, 0.12), "edge": Vector3(-1, 0, 0), "butt": 2.0, "lamp": "hand", "left": Vector3(1.25, 1.55, 1.30), "open": 0.1, "fire": 1.2},
	"roar": {"bend": [-16, -12, 0, 24], "twist": -6, "step": 0.35, "wide": 0.35, "grip": Vector3(-1.60, 3.6, 0.1), "axis": Vector3(-0.2, 0.96, 0.1), "edge": Vector3(-1, 0, 0), "butt": 1.6, "lamp": "hand", "left": Vector3(2.55, 6.0, -0.35), "open": 0.1, "fire": 2.2},
	"roar2": {"bend": [-20, -15, -2, 20], "twist": -2, "step": 0.35, "wide": 0.4, "grip": Vector3(-1.65, 3.85, 0.0), "axis": Vector3(-0.24, 0.95, 0.05), "edge": Vector3(-1, 0, 0), "butt": 1.5, "lamp": "hand", "left": Vector3(2.7, 6.35, -0.55), "open": 0.1, "fire": 2.6},
	# Who goes there: the butt of it rammed down on the stones, the lantern still up.
	"plant": {"bend": [-4, 4, 18, 40], "twist": -4, "step": 0.3, "wide": 0.35, "sink": 0.18, "grip": Vector3(-1.6, 3.05, 0.6), "axis": Vector3(-0.05, 1, 0.08), "edge": Vector3(-1, 0, 0), "butt": 2.85, "lamp": "hand", "left": Vector3(1.85, 5.3, 1.2), "open": 0.1, "fire": 1.6},
	"flinch": {"bend": [-14, -18, -6, 16], "twist": 22, "step": -0.55, "fore": -0.2, "grip": Vector3(-1.70, 2.2, 0.3), "axis": Vector3(-0.4, 0.6, -0.7), "edge": Vector3(0, 1, 0), "butt": 0.8, "left": Vector3(1.90, 2.8, -0.2), "open": 0.3},
	# He goes up off the yard and over the wall: down on his heels, deeper, then gone.
	"crouch": {"bend": [22, 38, 54, 72], "twist": -10, "step": 0.25, "sink": 0.74, "wide": 0.62, "grip": Vector3(-1.65, 1.55, 0.35), "axis": Vector3(-0.12, 1, 0.2), "edge": Vector3(-1, 0, 0), "butt": 1.25, "lamp": "hand", "left": Vector3(1.65, 0.95, -0.65), "open": 0.1},
	"crouch2": {"bend": [28, 46, 62, 82], "twist": -12, "step": 0.25, "sink": 0.95, "wide": 0.72, "grip": Vector3(-1.7, 1.30, 0.4), "axis": Vector3(-0.14, 1, 0.22), "edge": Vector3(-1, 0, 0), "butt": 1.0, "lamp": "hand", "left": Vector3(1.7, 0.75, -0.7), "open": 0.1},
	"leap": {"bend": [-14, -10, 2, 28], "twist": -6, "step": 0.6, "air": 1.0, "wide": 0.4, "grip": Vector3(-1.55, 3.05, 0.2), "axis": Vector3(-0.10, 1, 0.1), "edge": Vector3(-1, 0, 0), "butt": 2.0, "lamp": "hand", "left": Vector3(1.55, 1.75, -0.45), "open": 0.1},
	"leap2": {"bend": [6, 14, 26, 46], "twist": -4, "step": 0.5, "air": 1.0, "wide": 0.45, "grip": Vector3(-1.45, 3.6, 0.3), "axis": Vector3(-0.05, 1, 0.05), "edge": Vector3(-1, 0, 0), "butt": 2.2, "lamp": "hand", "left": Vector3(1.5, 2.6, 0.3), "open": 0.1},
	# And comes down on you out of the dark: hung at the top of it, then the spike first.
	"drop_hang": {"bend": [-6, 2, 16, 40], "twist": 0, "step": 0.4, "air": 1.0, "wide": 0.45, "grip": Vector3(-0.45, 4.9, -0.1), "axis": Vector3(0.02, -1, 0.10), "edge": Vector3(0, 0, 1), "off": -0.9, "butt": 0.7},
	"drop": {"bend": [12, 24, 40, 66], "twist": 0, "step": 0.3, "air": 1.0, "wide": 0.3, "grip": Vector3(-0.50, 2.55, 0.75), "axis": Vector3(0.02, -1, 0.18), "edge": Vector3(0, 0, 1), "off": -0.9, "butt": 0.7},
	"plunged": {"kneel": true, "bend": [26, 42, 58, 80], "twist": 6, "step": 0.4, "wide": 0.4, "grip": Vector3(-0.55, 1.45, 1.25), "axis": Vector3(0.03, -0.55, 0.84), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true},
	"plunged2": {"kneel": true, "bend": [34, 52, 68, 92], "twist": 8, "step": 0.4, "sink": 0.1, "wide": 0.45, "grip": Vector3(-0.52, 1.30, 1.35), "axis": Vector3(0.03, -0.55, 0.84), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true},
	# Knelt over it, breathing: the hat heaves off his hands.
	"plunged3": {"kneel": true, "bend": [20, 36, 50, 72], "twist": 4, "step": 0.4, "wide": 0.4, "grip": Vector3(-0.57, 1.55, 1.2), "axis": Vector3(0.03, -0.58, 0.82), "edge": Vector3(0, -1, 0), "off": -0.85, "butt": 0.8, "lodged": true},
	"rise0": {"bend": [20, 34, 48, 66], "twist": -8, "step": 0.45, "sink": 0.55, "wide": 0.55, "grip": Vector3(-1.25, 1.75, 0.6), "axis": Vector3(-0.05, 1, 0.25), "edge": Vector3(-1, 0, 0), "butt": 1.4},
	# He goes down; the halberd stands a moment longer, and his lantern goes out last.
	"fall0": {"bend": [-24, -28, -14, 6], "twist": 16, "step": -0.4, "fore": -0.2, "right": Vector3(-2.0, 3.3, -0.4), "left": Vector3(2.0, 3.4, -0.3), "open": 0.2, "stood": true, "lamp": "ground", "lamp_at": Vector3(2.3, 0.0, -0.1), "fire": 1.1},
	"fall1": {"blind": true, "bend": [-6, -8, 22, 60], "kneel": true, "twist": 8, "right": Vector3(-1.9, 1.3, 0.2), "left": Vector3(1.9, 1.1, 0.3), "open": 0.3, "stood": true, "lamp": "ground", "lamp_at": Vector3(2.3, 0.0, -0.1), "fire": 0.9},
	"fall2": {"blind": true, "bend": [60, 80, 88, 96], "kneel": true, "twist": -8, "sink": 0.3, "right": Vector3(-1.9, 0.35, 2.3), "left": Vector3(1.6, 0.35, 2.5), "open": 0.1, "stood": true, "tip": 0.32, "lamp": "ground", "lamp_at": Vector3(2.4, 0.0, -0.2), "lie": 0.8, "fire": 0.5},
	"fall3": {"blind": true, "bend": [80, 90, 94, 96], "kneel": true, "twist": -12, "sink": 0.55, "right": Vector3(-1.9, 0.22, 2.6), "left": Vector3(1.6, 0.22, 2.7), "open": 0.0, "stood": true, "tip": 1.46, "lamp": "ground", "lamp_at": Vector3(2.5, 0.0, -0.3), "lie": 1.45, "fire": 0.0},
	# Half eaten on his feast (first_night/gatewarden.gd): bowed over his knees as he
	# fell, the cloak of his back opened.
	"half_eaten": {"remains": "fall3"},
}


## Which drawing, how far off the ground, how much of his heading he keeps, and
## (as figure.gd reads them) a lean, a turn and a squash. His blows are counted
## from their own start (BLOWS): `f` is the drawing of the action.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var f := maxi(0, floori(since * 12.0))
	var shake := SHAKE if f % 2 else Vector3.ONE
	match action:
		"walk", "walk_in":
			if stride > 0.12:
				var n := posmod(beat / 3, 4)
				# His heel comes down on walk0 and walk2, and the butt of the halberd with it.
				return ["walk%d" % n, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.97, 1.03) if n % 2 == 0 and posmod(beat, 3) == 0 else Vector3.ONE]
			return ["guard2" if posmod(beat, 14) >= 9 else "guard", 0.0, 1.0]
		"entrance":
			# Who goes there: the lantern held up and swung to see you by, then the
			# butt rammed down on the stones, and his guard.
			if f < 2:
				return ["walk1", 0.0, 1.0]
			if f < 14:
				return ["hoist" if (f / 3) % 2 == 0 else "hoist1", 0.0, 0.6]
			if f < 18:
				return ["plant", 0.0, 0.8, 0.0, 0.0, JOLT if f == 14 else Vector3.ONE]
			return ["guard2" if posmod(beat, 14) >= 9 else "guard", 0.0, 1.0]
		"chop":
			# Down on his knees (the gather), up over his back, and held there growing.
			if f < 2:
				return ["cock", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if f == 0 else Vector3.ONE]
			if f < 4:
				return ["lift", 0.0, 1.0]
			if f < 7:
				return ["hold", 0.0, 1.0]
			if f < 10:
				return ["hold1", 0.0, 1.0]
			return ["hold2", 0.0, 1.0, 0.0, 0.0, shake]
		"delayed":
			# The chop's silhouette until the chop would fall; there he throws himself
			# forward as if it fell (the feint), and it does not: back past any chop,
			# the iron laid out behind his hat, held shaking until it falls.
			if f < 2:
				return ["cock", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if f == 0 else Vector3.ONE]
			if f < 4:
				return ["lift", 0.0, 1.0]
			if f < 7:
				return ["hold", 0.0, 1.0]
			if f < 10:
				return ["hold1", 0.0, 1.0]
			if f < 12:
				return ["hold2", 0.0, 1.0, 0.0, 0.0, shake]
			if f < 14:
				return ["feint", 0.0, 1.0, -0.1, 0.0, Vector3(1.05, 0.94, 1.05) if f == 12 else Vector3.ONE]
			if f < 16:
				return ["hold1", 0.0, 1.0]
			if f < 18:
				return ["over0", 0.0, 1.0]
			return ["over1", 0.0, 1.0, 0.0, 0.0, shake]
		"stuck":
			# The blow on one drawing, in the stones at the end of its mark; over it;
			# back; then the heave out, the iron where it bit.
			if f < 1:
				return ["smite", 0.0, 1.0, LAID.smite, 0.0, JOLT]
			if f < 2:
				return ["bury", 0.0, 1.0, LAID.bury]
			if f < 3:
				return ["chop", 0.0, 1.0, LAID.chop]
			if f < 4:
				return ["tug2", 0.0, 1.0]
			if f < 5:
				return ["tug", 0.0, 1.0]
			return ["free", 0.0, 1.0]
		"sweep":
			# Wound round to his right, then lower and further, the iron grown, shaking.
			if f < 2:
				return ["wind", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if f == 0 else Vector3.ONE]
			if f < 5:
				return ["gather", 0.0, 1.0]
			if f < 8:
				return ["gather2", 0.0, 1.0]
			return ["gather3", 0.0, 1.0, 0.0, 0.0, shake]
		"swept":
			if f < 1:
				return ["swept", 0.0, 1.0, -0.2, 0.0, JOLT]
			if f < 2:
				return ["swept2", 0.0, 1.0, -0.1]
			if f < 4:
				return ["unwind", 0.0, 1.0]
			return ["guard", 0.0, 1.0]
		"thrust":
			# Drawn back level at his hip, further at each beat, held shaking.
			if f < 2:
				return ["draw", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if f == 0 else Vector3.ONE]
			if f < 5:
				return ["coil", 0.0, 1.0]
			if f < 7:
				return ["coil2", 0.0, 1.0]
			return ["coil3", 0.0, 1.0, 0.0, 0.0, shake]
		"lunged":
			if f < 1:
				return ["lunge", 0.0, 1.0, LAID.lunge, 0.0, JOLT]
			if f < 3:
				return ["lunge2", 0.0, 1.0, LAID.lunge2]
			if f < 4:
				# Shown at the lean it was laid for, or its iron lifts off the mark.
				return ["lunge", 0.0, 1.0, LAID.lunge]
			if f < 5:
				return ["recoil", 0.0, 1.0]
			return ["recoil2", 0.0, 1.0]
		"lantern":
			# Held up to see you by, the fire climbing out of the cage, then up over his
			# hat as he coils to run, held, the fire bigger at every beat.
			if f < 4:
				return ["hoist", 0.0, 0.8, 0.0, 0.0, Vector3(1.03, 0.97, 1.03) if f == 0 else Vector3.ONE]
			if f < 7:
				return ["hoist1", 0.0, 0.8]
			if f < 10:
				return ["hoist2", 0.0, 0.8]
			return ["hoist3", 0.0, 0.8, 0.0, 0.0, shake]
		"dash":
			# Not a slide: a leap off his front foot over the 0.42 s, the lantern swung up
			# over his hat and coming down as his feet do (gatewarden.gd moves him).
			const ARC := [0.35, 1.1, 1.55, 1.3, 0.55]
			var n := mini(f, 4)
			if n == 0:
				return ["spring", ARC[0], 1.0, 0.06, 0.0, Vector3(0.94, 1.1, 0.94)]
			return ["fly" if n < 3 else "fly2", ARC[n], 1.0]
		"smashed":
			# Broken on the stones: the oil bursts out round it, over, back, up.
			if f < 1:
				return ["smash", 0.0, 1.0, -0.2, 0.0, Vector3(1.14, 0.86, 1.14)]
			if f < 3:
				return ["smash2", 0.0, 1.0, -0.12]
			if f < 4:
				return ["smash", 0.0, 1.0]
			if f < 7:
				return ["rise1", 0.0, 1.0]
			return ["guard", 0.0, 1.0]
		"roar":
			# Down under the rats on him, thrown up out of them, and the lantern taken up.
			if f < 2:
				return ["crouch", 0.0, 0.7, 0.0, 0.0, Vector3(1.05, 0.94, 1.05) if f == 0 else Vector3.ONE]
			if f < 3:
				return ["roar", 0.0, 0.7, 0.0, 0.0, Vector3(0.94, 1.08, 0.94)]
			return ["roar2" if (f / 2) % 2 == 0 else "roar", 0.0, 0.7]
		"spent":
			# He comes down on the haft (a jolt), then breathes: out on his hands, the heave.
			if f < 2:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.06, 0.92, 1.06) if f == 0 else Vector3.ONE]
			return ["spent%d" % [1, 1, 0, 2, 2, 0][posmod((f - 2) / 4, 6)], 0.0, 0.35]
		"crouch":
			if f < 3:
				return ["crouch", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if f == 0 else Vector3.ONE]
			return ["crouch2", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if f % 2 else Vector3(1.07, 0.92, 1.07)]
		"leap":
			# Up off the stones, faster as he goes, and out of the picture.
			if f < 1:
				return ["leap", 18.0 * t * t, 1.0, 0.0, 0.0, Vector3(0.9, 1.14, 0.9)]
			return ["leap" if f < 3 else "leap2", 18.0 * t * t, 1.0]
		"drop":
			# Seen as the ring stops following: hung at the top, then the spike first.
			var u := clampf((t - DROP_SEEN) / (1.0 - DROP_SEEN), 0.0, 1.0)
			return ["drop_hang" if u < 0.3 else "drop", DROP_HIGH * (1.0 - u * u), 1.0]
		"landed":
			# Down on his knee with the spike in the stones (a jolt), over it, knelt
			# breathing for the opening, then up.
			if f < 1:
				return ["plunged", 0.0, 1.0, -0.2, 0.0, Vector3(1.15, 0.84, 1.15)]
			if f < 3:
				return ["plunged2", 0.0, 1.0, -0.12]
			if t < 0.72:
				return ["plunged3" if (f / 5) % 2 else "plunged", 0.0, 1.0]
			if t < 0.88:
				return ["rise0", 0.0, 1.0]
			return ["guard", 0.0, 1.0]
		"death":
			# Each fall lands: knees, face, and the halberd and the lantern last.
			if f < 4:
				return ["fall0", 0.0, 0.45]
			if f < 8:
				return ["fall1", 0.0, 0.45, 0.0, 0.0, JOLT if f == 4 else Vector3.ONE]
			if f < 14:
				return ["fall2", 0.0, 0.45, 0.0, 0.0, JOLT if f == 8 else Vector3.ONE]
			return ["fall3", 0.0, 0.45, 0.0, 0.0, Vector3(1.08, 0.92, 1.08) if f == 14 else Vector3.ONE]
		"half_eaten":
			return ["half_eaten", 0.0, 0.45]
		"hook":
			# Thrown out flat along the stones past you, the hook turned in, run out
			# further at each beat with all of him after it, held shaking.
			if f < 4:
				return ["hook0", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if f == 0 else Vector3.ONE]
			if f < 8:
				return ["hook1", 0.0, 1.0]
			return ["hook2", 0.0, 1.0, 0.04, 0.0, shake]
		"hooked":
			# The yank on one drawing, back on his heels with the hook at his knees; over
			# it; then the iron hauled up off the stones, heavily.
			if f < 1:
				return ["hooked", 0.0, 1.0, -0.18, 0.0, JOLT]
			if f < 3:
				return ["hooked2", 0.0, 1.0, -0.1]
			return ["haul", 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if f == 5 or f == 8 else Vector3.ONE]
		"knock":
			# Up in both hands, and down: three times, each harder, the third off his feet.
			# figure.gd's clock starts each knock's drawing on its contact (gatewarden.gd
			# knock_clock), so `since` is never inside a knock early.
			var n := 0
			for at: float in KNOCKS:
				if since >= at:
					n += 1
			if n > 0 and since < KNOCKS[n - 1] + 0.17:
				var first: bool = since < KNOCKS[n - 1] + 0.084
				# The third lands off his feet: he is drawn up off the stones, the butt down on them.
				return [["knock1", "knock2", "knock3"][n - 1], AIRBORNE if n == 3 else 0.0, 1.0, -0.1 - 0.04 * n if first else -0.06, 0.0,
					[Vector3(1.1, 0.9, 1.1), Vector3(1.14, 0.86, 1.14), Vector3(0.95, 1.06, 0.95)][n - 1] if first else Vector3.ONE]
			# Drawings since the last knock (or the start), to the next.
			var g := floori((since - (KNOCKS[n - 1] + 0.17 if n > 0 else 0.0)) * 12.0)
			match n:
				0:
					if g < 3:
						return ["knock_lift0", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.95, 1.04) if g == 0 else Vector3.ONE]
					return ["knock_lift1", 0.0, 1.0, 0.0, 0.0, shake if g >= 7 else Vector3.ONE]
				1:
					# Higher the second time.
					if g < 1:
						return ["knock_lift0", 0.0, 1.0]
					return ["knock_lift1", 0.0, 1.0, 0.0, 0.0, Vector3(0.95, 1.07, 0.95) * (shake if g >= 3 else Vector3.ONE)]
			# The third: down for the spring, then up off the stones with it.
			if g < 1:
				return ["knock_lift0", 0.0, 1.0, 0.0, 0.0, Vector3(1.07, 0.9, 1.07)]
			return ["knock_lift1", [0.45, 0.8, 1.05, 1.15][mini(g - 1, 3)], 1.0, 0.0, 0.0, Vector3(0.94, 1.08, 0.94)]
		"knock_rest":
			# Down off it on his feet (a jolt), leaning on the haft over the broken stones, breathing.
			if f < 1:
				return ["knock_rest0", 0.0, 1.0, 0.0, 0.0, Vector3(1.06, 0.92, 1.06)]
			return ["knock_rest1" if (f - 1) % 6 >= 3 else "knock_rest0", 0.0, 1.0]
	return ["guard", 0.0, 1.0]


## A place on the stones (x across, y up, z ahead along his mark) as the drawing must
## put it in this quarter: figure.gd leans him back LEAN to the page, which lifts what
## lies ahead of him and prints it at two thirds of its reach when his mark runs up
## or down the page. Laid back down by the lean, it reaches its mark from every side.
static func _ground(v: Vector3, quarter: int, lean := LEAN) -> Vector3:
	var s: float = [1.0, 0.0, -1.0, 0.0][posmod(quarter, 4)]
	if s == 0.0:
		return v
	return Vector3(v.x, cos(lean) * v.y - s * sin(lean) * v.z, s * sin(lean) * v.y + cos(lean) * v.z)


## Where the Colony bit him, on the hide of his bowed back: [u, a, half along, half
## round, depth] (knife.gd gnaw). The first opens his ribs; the others his flanks.
const BITES := [[3.0, PI, 0.85, 1.05, 0.42], [1.7, PI * 0.5 + 0.6, 0.45, 0.5, 0.55], [2.1, -PI * 0.5 - 0.6, 0.45, 0.5, 0.55]]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	if p.has("far"):
		# The halberd laid on the stones: its head where it lies, whichever way he faces.
		p = p.duplicate()
		var head := _ground(p.far, quarter)
		p.axis = head - (p.grip as Vector3)
		p.long = (p.axis as Vector3).length() / HEAD
	elif name in LAID and posmod(quarter, 2) == 0:
		# The chop's and the thrust's iron laid back by the lean this drawing is shown at:
		# where it bit, at the end of its mark, from ahead as from the side. His hands stay.
		p = p.duplicate()
		var lean: float = LEAN + float(LAID[name])
		var head := (p.grip as Vector3) + (p.axis as Vector3).normalized() * HEAD * float(p.get("long", 1.0))
		head.y = float(LOW.get(name, head.y))
		head = _ground(head, quarter, lean)
		p.axis = head - (p.grip as Vector3)
		p.long = (p.axis as Vector3).length() / HEAD
		p.edge = _ground(p.edge, quarter, lean)
		p.ground = _ground(Vector3.UP, quarter, lean)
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
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 22 if not gnawed else 26, INK)
	# The hem is wet and drags behind him, torn.
	var drag := Vector3(0, -1, -0.45).normalized()
	k.rags(k.dark, h, 0.0, [[0.15, 0.20, 0.22], [0.70, 0.22, 0.12], [1.25, 0.20, 0.30], [1.85, 0.24, 0.16], [2.45, 0.20, 0.34], [3.05, 0.24, 0.42], [3.65, 0.20, 0.26], [4.25, 0.22, 0.38], [4.90, 0.20, 0.18], [5.55, 0.22, 0.28]], INK, 0.12, drag)
	# The cape's edge, in tongues over his arms and down his back.
	k.rags(k.dark, h, 3.9, [[1.05, 0.20, 0.55], [1.55, 0.22, 0.72], [2.15, 0.20, 0.50], [2.75, 0.24, 0.88], [3.30, 0.22, 0.62], [3.85, 0.24, 0.80], [4.45, 0.20, 0.48], [5.05, 0.22, 0.66]], INK, 0.14)
	_legs(k, p, hip, kneel, wide)
	# His own lantern's light, cut up the folds of his left side from the hem,
	# longest where the cloak turns from it.
	for c: Array in [[0.10, 1.05, 1.60, 0.92, 0.10, 0.07], [0.12, 0.60, 1.12, 0.52, 0.075, -0.05], [0.16, 1.45, 1.28, 1.32, 0.065, 0.04], [0.22, 0.22, 0.74, 0.20, 0.05, 0.0], [0.42, 1.80, 1.02, 1.68, 0.05, 0.0], [1.30, 1.10, 2.05, 1.02, 0.045, 0.03], [0.30, 0.86, 0.80, 0.78, 0.04, 0.02], [0.18, 1.24, 0.62, 1.16, 0.035, 0.0], [0.55, 0.40, 1.40, 0.34, 0.05, -0.04], [0.26, 2.05, 0.66, 1.98, 0.04, 0.0], [1.55, 0.70, 2.30, 0.62, 0.05, 0.02], [2.10, 1.30, 2.75, 1.18, 0.06, 0.0]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5])
	# On the side away from it, a fold or two and no more.
	for c: Array in [[0.12, -0.85, 0.62, -0.80, 0.06], [0.16, -1.32, 0.44, -1.26, 0.045]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE)
	# The knife's light along the tops of the shoulders and the cape.
	for c: Array in [[3.55, 0.62, 4.28, 0.24, 0.085, 0.10], [3.72, -0.72, 4.30, -0.34, 0.075, -0.10], [3.30, 1.38, 3.96, 1.06, 0.06, 0.0], [3.05, -1.50, 3.62, -1.22, 0.05, 0.0]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5])
	# Down his back, the rain on the cape.
	for c: Array in [[4.15, 2.75, 3.20, 2.85, 0.07], [4.05, 3.55, 3.05, 3.40, 0.055], [4.20, 3.15, 3.55, 3.12, 0.045]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	if gnawed:
		k.wounds(h, BITES, 3, 0.09)
	_keys(k, h, eye)
	_badge(k, h)
	_hat(k, h, pts, p, eye)
	_arms(k, h, p, eye)
	var lamp: String = p.get("lamp", "belt")
	var fire: float = p.get("fire", 1.0)
	if lamp == "belt" and not p.get("stood", false):
		lantern(k, h.at(1.30, 1.45, 0.10), eye, fire)
	elif lamp == "ground":
		# Dropped where he fell, over on its side, guttering.
		var lie: float = p.get("lie", 0.0)
		var up := Vector3(sin(lie), cos(lie), 0.0)
		var at: Vector3 = p.lamp_at
		lantern(k, at + Vector3.UP * (0.46 * cos(lie) + 0.4 * sin(lie)) + up * 0.80, eye, fire, up)
	if p.has("spill"):
		_spill(k, Vector3((p.left as Vector3).x, 0.0, (p.left as Vector3).z + 0.2), float(p.spill), eye)
	if p.has("streak"):
		_streak(k, p, eye, quarter)
	if p.has("shards"):
		var axis := (p.axis as Vector3).normalized()
		_shards(k, (p.grip as Vector3) - axis * float(p.butt), float(p.shards), p.get("broken", false), eye)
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
			if p.get("tuck", false):
				# Both boots up off the stones before him, the soles to be seen.
				foot = Vector3(s * (0.55 + wide), hip.y - 1.55 + (0.14 if s > 0.0 else 0.0), hip.z + 0.62 + 0.12 * s)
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
	if absf(edge.y) < 0.85 and not p.get("flat", false):
		# The flat of the blade is turned to the page (laid on the stones, it lies flat).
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
		if s == 0 and p.get("gnawed", false) and not has_pole:
			# His right arm, flung out before him, picked to the bone.
			k.picked(from, Knife.joint(from, to, lens.x, lens.y, bend), to, 0.5, 0.11, Vector3.UP)
			continue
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
				lantern(k, to + Vector3.DOWN * 0.14, eye, float(p.get("fire", 1.0)))
	if has_pole:
		halberd(k, right, axis, edge, float(p.get("butt", 0.9)), p.get("lodged", false), float(p.get("blow", 1.0)), float(p.get("long", 1.0)), eye, float(p.get("fluke", 0.0)), float(p.get("shoe", 0.0)), p.get("ground", Vector3.UP))
	elif stood:
		# Where he let go of it: on its butt in the mud, until it too goes over.
		var tip: float = p.get("tip", 0.0)
		halberd(k, Vector3(-2.2 - 1.1 * sin(tip), 1.8 * cos(tip) + 0.25, 0.9), Vector3(sin(tip) * 1.0, -cos(tip), 0.15) * -1.0, Vector3(-1, 0, 0.2), 1.9, false)


## The halberd: an ash haft longer than he is tall, an axe on one side of its
## head and a hook on the other and a spike on its end. Its edge is the enemy's.
## On a blow the iron grows (`blow`) and the haft is drawn out (`long`) to the
## length of the blow's mark; his grip stays put. `fluke` above 0 turns the hook on
## its back in toward him, that much larger, its inside the enemy's (the Hook);
## `shoe` above 0 is the iron shod on its butt, that much larger (the Knock).
## `up` is the stones' up in his drawing: laid back by his lean (cut, LAID) it is tilted.
static func halberd(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3, butt: float, lodged: bool, blow := 1.0, long := 1.0, eye := Vector3(0, 0.59, 0.81), fluke := 0.0, shoe := 0.0, up := Vector3.UP) -> void:
	axis = axis.normalized()
	var head := grip + axis * HEAD * long
	var at := Knife.set_to(head, axis, edge)
	at.basis = Basis(at.basis.x * blow, at.basis.y * blow, at.basis.z)
	var g := sqrt(blow)
	# A haft drawn out long thickens a little, or it is a hair across the yard.
	var stout := 1.0 + 0.16 * maxf(0.0, long - 1.4)
	k.dark.tube([grip - axis * butt, grip - axis * (butt - 0.10), grip, grip + axis * 1.3 * long, head + axis * 0.55 * blow], [0.13, 0.10, 0.10 * stout, 0.10 * g * stout, 0.11 * g], INK, 7)
	if shoe > 0.0:
		_shoe(k, grip - axis * butt, axis, shoe, eye)
	# The iron straps down the haft from the head, and the spike.
	k.dark.tube([head - axis * 0.80 * blow, head - axis * 0.10 * blow, head + axis * 0.10 * blow], [0.12 * g, 0.13 * g, 0.15 * g], INK, 6)
	k.dark.tube([head + axis * 0.50 * blow, head + axis * 0.95 * blow, head + axis * 1.45 * blow], [0.13 * g, 0.08 * g, 0.0], INK, 6)
	# The spike's point is the enemy's too, along its lit side.
	var lit := (eye - axis * eye.dot(axis)).normalized()
	k.sliver(head + axis * 0.62 * blow + lit * 0.07 * g, head + axis * 1.38 * blow + lit * 0.01, 0.035 * g, lit, TRIM)
	# A rag tied under the head, as a watchman ties one.
	k.dark.tube([head - axis * 0.62 * blow, head - axis * 0.48 * blow], [0.17 * g, 0.17 * g], FUR, 6)
	k.dark.tri(head - axis * 0.55 * blow, head - axis * 0.52 * blow + at.basis.x * -0.10, head - axis * 1.15 * blow + at.basis.x * -0.30, FUR, head + at.basis.z)
	var line: Array[Vector2] = [Vector2(0.06, 0.46), Vector2(0.40, 0.56), Vector2(0.78, 0.76), Vector2(0.98, 0.62), Vector2(1.04, 0.22), Vector2(1.02, -0.22),
		Vector2(0.96, -0.62), Vector2(0.80, -1.00), Vector2(0.66, -0.74), Vector2(0.44, -0.38), Vector2(0.20, -0.24), Vector2(0.06, -0.18)]
	k.plate(k.dark, line, at, 0.12, INK)
	if fluke > 0.0:
		_fluke(k, at, fluke)
	else:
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
			k.sliver(at * Vector3(c[0], c[1], z), at * Vector3(c[2], c[3], z), c[4] * g, face)
	if lodged:
		# The stones it went into, thrown up round it.
		var foot := at * Vector3(0.9, 0.0, 0.0)
		foot -= up * foot.dot(up)
		var ahead := Vector3.RIGHT.cross(up)
		for c: Array in [[0.4, 0.95, 0.15], [1.7, 0.60, 0.12], [2.9, 1.15, 0.17], [4.1, 0.55, 0.11], [5.3, 0.85, 0.14]]:
			var dir := Vector3.RIGHT * cos(c[0]) + ahead * sin(c[0])
			var across := dir.cross(up) * float(c[2]) * g
			k.marks.tri(foot + dir * 0.25 - across + up * 0.05, foot + dir * 0.25 + across + up * 0.05, foot + dir * (0.5 + float(c[1])) * g + up * 0.05, INK, foot - up)


## The hook on the halberd's back turned in toward him, to catch and haul: thick at
## its root, round, its point back down the haft. Its inside is the enemy's.
static func _fluke(k: Knife, at: Transform3D, size: float) -> void:
	var outer: Array[Vector2] = [Vector2(-0.05, 0.34), Vector2(-0.46, 0.37), Vector2(-0.86, 0.22), Vector2(-1.10, -0.08), Vector2(-1.16, -0.46), Vector2(-1.03, -0.90)]
	var inner: Array[Vector2] = [Vector2(-0.90, -0.52), Vector2(-0.80, -0.22), Vector2(-0.58, -0.04), Vector2(-0.28, 0.0), Vector2(-0.05, -0.10)]
	var line: Array[Vector2] = []
	for v: Vector2 in outer:
		line.append(v * size)
	for v: Vector2 in inner:
		line.append(v * size)
	k.plate(k.dark, line, at, 0.13, INK)
	# Its inside, from the point back to the haft, fattest round the bend.
	var edge: Array[Vector2] = [outer[-1]]
	for v: Vector2 in inner:
		edge.append(v)
	for side: float in [1.0, -1.0]:
		var z := 0.13 * side
		var face := at.basis.z.normalized() * side
		for i in edge.size() - 1:
			var a: Vector2 = edge[i] * size
			var b: Vector2 = edge[i + 1] * size
			var na := (edge[mini(i + 1, edge.size() - 1)] - edge[maxi(i - 1, 0)]).orthogonal().normalized() * -1.0
			var nb := (edge[mini(i + 2, edge.size() - 1)] - edge[i]).orthogonal().normalized() * -1.0
			var wa: float = [0.0, 0.13, 0.17, 0.12, 0.07, 0.0][i] * size
			var wb: float = [0.0, 0.13, 0.17, 0.12, 0.07, 0.0][i + 1] * size
			k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(b.x + nb.x * wb, b.y + nb.y * wb, z), at * Vector3(a.x + na.x * wa, a.y + na.y * wa, z), TRIM, at.origin - face * 9.0)
		# The knife's light round the back of it.
		k.sliver(at * Vector3(-0.40 * size, 0.30 * size, z), at * Vector3(-1.08 * size, -0.30 * size, z), 0.07 * size, face, BONE, at.basis.y * 0.12 * size)


## The iron shod on the halberd's butt, for the Knock: as big as the blow it rings.
static func _shoe(k: Knife, foot: Vector3, axis: Vector3, size: float, eye: Vector3) -> void:
	k.dark.tube([foot + axis * 0.70 * size, foot + axis * 0.52 * size, foot + axis * 0.16 * size, foot], [0.11, 0.17 * size, 0.20 * size, 0.13 * size], INK, 7)
	var lit := (eye - axis * eye.dot(axis)).normalized()
	k.sliver(foot + axis * 0.08 * size + lit * 0.19 * size, foot + axis * 0.60 * size + lit * 0.15 * size, 0.045 * size, lit, TRIM)
	k.sliver(foot + axis * 0.58 * size + lit * 0.17 * size, foot + axis * 0.20 * size + lit * 0.21 * size, 0.04 * size, (lit + Vector3.UP * 0.3).normalized(), BONE, lit.cross(axis).normalized() * 0.05)


## Where the butt went into the stones: stones thrown up and out round it, as big as
## the knock; after the third they lie broken round it, cracks run out from it.
static func _shards(k: Knife, at: Vector3, size: float, broken: bool, eye: Vector3) -> void:
	at.y = minf(at.y, 0.0)
	var spin := 0.35 * size
	for c: Array in [[0.30, 0.95, 0.16], [1.15, 0.50, 0.11], [1.95, 1.25, 0.21], [2.85, 0.68, 0.13], [3.70, 1.05, 0.18], [4.55, 0.46, 0.10], [5.45, 0.88, 0.15]]:
		var a: float = c[0] + spin
		var dir := Vector3(cos(a), 0.0, sin(a))
		var across := Vector3(-dir.z, 0.0, dir.x) * float(c[2]) * size * 1.5
		var long: float = c[1] * size * (0.5 if broken else 0.8)
		var root := at + dir * (0.30 + 0.06 * size)
		var tip := root + dir * long * (1.05 if broken else 0.6) + Vector3.UP * (0.05 if broken else long * 0.6)
		k.marks.tri(root - across + Vector3.UP * 0.04, root + across + Vector3.UP * 0.04, tip, INK, root + Vector3.DOWN - dir * 0.5)
	if broken:
		# The cracks it left, out to the first ring, uneven.
		for c: Array in [[0.70, 2.4, 0.15], [1.80, 1.5, 0.11], [2.55, 2.9, 0.17], [3.40, 1.8, 0.12], [4.35, 2.6, 0.16], [5.25, 1.3, 0.10], [6.00, 2.1, 0.13]]:
			var a: float = c[0]
			var dir := Vector3(cos(a), 0.0, sin(a))
			var side := Vector3(-dir.z, 0.0, dir.x)
			var pts := [at + dir * 0.35, at + dir * float(c[1]) * 0.4 + side * 0.18, at + dir * float(c[1]) * 0.75 - side * 0.12, at + dir * float(c[1])]
			var last := []
			for i in pts.size():
				var w := float(c[2]) * (1.0 - i / float(pts.size() - 1)) + 0.004
				var p: Vector3 = pts[i] + Vector3.UP * 0.03
				var now := [p - side * w, p + side * w]
				if i:
					k.marks.quad(last[0], now[0], now[1], last[1], INK, p + Vector3.DOWN)
				last = now
		return
	# Chips of the stone in the air, lit.
	if size > 1.2:
		for c: Array in [[0.9, 1.3, 0.85], [3.3, 1.7, 1.1], [5.0, 1.0, 0.7]]:
			var a: float = c[0] + spin
			var dir := Vector3(cos(a), 0.0, sin(a))
			var from: Vector3 = at + dir * float(c[1]) * size * 0.55 + Vector3.UP * float(c[2]) * size
			k.sliver(from, from + (dir + Vector3.UP * 0.6).normalized() * 0.32 * size, 0.07 * size, eye, BONE)


## A watchman's lantern hung from `hang`: an iron cage, a roof, and in it his fire,
## cut as the enemy's fire is (`_fire`). `fire` 1 fills the cage; more climbs out
## of its roof. `up` stands it (a dropped one lies over).
static func lantern(k: Knife, hang: Vector3, eye: Vector3, fire := 1.0, up := Vector3.UP) -> void:
	var c := hang - up * 0.80
	var side := eye.cross(up).normalized()
	var fore := side.cross(up).normalized()
	var out := (eye - up * eye.dot(up)).normalized()
	k.dark.tube([hang + side * 0.12, hang + up * 0.08, hang - side * 0.12, c + up * 0.62], [0.045, 0.045, 0.045, 0.05], INK, 4)
	k.dark.tube([c + up * 0.64, c + up * 0.46, c + up * 0.32], [0.06, 0.34, 0.44], INK, 6)
	k.dark.tube([c - up * 0.34, c - up * 0.46], [0.42, 0.32], INK, 6)
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var o := (side * cos(a) + fore * sin(a)) * 0.36
		k.dark.tube([c + o - up * 0.34, c + o * 0.92 + up * 0.32], [0.06, 0.05], INK, 4)
	if fire <= 0.0:
		return
	# Through the bars toward the page, so it is never shut in its own cage.
	_fire(k, c - up * 0.28 + out * 0.30, 0.42 * fire, up, eye, 1.4, 1.35)
	# The bars before it, black over the flame.
	var heart := c + out * 0.38
	for x: float in [-0.13, 0.11]:
		k.marks.quad(heart + out * 0.05 + side * x - up * 0.34, heart + out * 0.05 + side * (x + 0.05) - up * 0.34, heart + out * 0.05 + side * (x + 0.05) + up * 0.32, heart + out * 0.05 + side * x + up * 0.32, INK, heart - out)


## His fire, as the enemy's fire is cut (field_burner_meshes.gd `flame`): black
## tongues with the enemy's ink up their middles and a heart of bone; never red.
## A lantern's fans out of its cage (`fan`) and shows more of its ink (`ink`); the
## burning oil has fewer tongues (`count`), to cut light.
static func _fire(k: Knife, at: Vector3, size: float, up: Vector3, eye: Vector3, fan := 0.6, ink := 1.0, count := 5) -> void:
	var side := up.cross(eye).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	for i in count:
		var c: Array = TONGUES[i]
		var toe := at + side * float(c[0]) * 0.5 * size
		var tip := toe + (up * float(c[1]) + side * float(c[0]) * fan) * size
		var bow := side * sin(float(c[3])) * 0.18 * size
		var w := float(c[2]) * size
		k.dark.tube([toe, toe.lerp(tip, 0.3) + bow, toe.lerp(tip, 0.65) - bow * 0.6, tip + bow * 0.8], [w * 0.75, w, w * 0.6, 0.01], INK, 6)
		var lift := eye * w * 0.85
		k.marks.tube([toe + lift, toe.lerp(tip, 0.3) + bow + lift, toe.lerp(tip, 0.62) - bow * 0.6 + lift * 0.7, toe.lerp(tip, 0.86) + bow * 0.5 + lift * 0.4], [w * 0.16 * ink, w * 0.3 * ink, w * 0.16 * ink, 0.01], TRIM, 5)
	k.marks.gem(at + up * 0.12 * size + eye * 0.24 * size, eye, 0.12 * size + 0.05, BONE)


## The lantern broken on the stones where he came down: its oil thrown out round
## it in black splashes, burning.
static func _spill(k: Knife, at: Vector3, size: float, eye: Vector3) -> void:
	for i in 4:
		var a := 0.5 + TAU * i / 4.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var reach := size * (0.95 if i % 2 else 0.7)
		var across := Vector3(-dir.z, 0.0, dir.x)
		k.marks.tri(at + across * 0.32 + Vector3.UP * 0.04, at - across * 0.32 + Vector3.UP * 0.04, at + dir * reach + Vector3.UP * 0.04, INK, at + Vector3.DOWN)
		_fire(k, at + dir * reach * 0.55, size * (0.4 if i % 2 else 0.52), (Vector3.UP + dir * 0.45).normalized(), eye, 0.6, 1.0, 3)


## The print a blow leaves behind it, as the Executioner's does: a black stroke
## from where the blow began to its iron, two bone channels cut along it.
static func _streak(k: Knife, p: Dictionary, eye: Vector3, quarter := 0) -> void:
	var axis := (p.axis as Vector3).normalized()
	var head: Vector3 = (p.grip as Vector3) + axis * HEAD * float(p.get("long", 1.0))
	var pts := []
	var face := eye
	var most := 0.92
	if p.streak == "chop":
		# Down from behind his back, over his hat, into the stones at the end of its
		# mark: kept to his right and narrow, so that seen from ahead it is not over him.
		pts = [Vector3(-1.3, 5.2, -2.9), Vector3(-1.25, 7.0, -0.2), Vector3(-1.05, 6.2, 3.0), Vector3(-0.75, 3.8, 5.1), head + Vector3(0, 0.7, -0.25)]
		most = 0.58
	elif p.streak == "drag":
		# The groove the hook cut in the stones, from the end of its mark to his feet,
		# freshest where the hook is now.
		for g: Vector3 in [Vector3(-0.30, 0.05, 9.3), Vector3(-0.12, 0.05, 7.4), Vector3(-0.46, 0.05, 5.4), Vector3(-0.36, 0.05, 3.6), Vector3(-0.55, 0.05, 2.3)]:
			pts.append(_ground(g, quarter))
		most = 0.62
		face = _ground(Vector3.UP, quarter).normalized()
	else:
		# Round from behind his right side, low, to past his left.
		var c := Vector3(0.0, head.y + 0.1, 0.3)
		var r := Vector2(head.x - c.x, head.z - c.z).length()
		for a: float in [-120.0, -85.0, -50.0, -15.0, 20.0, 52.0]:
			var d := deg_to_rad(a)
			pts.append(c + Vector3(sin(d), 0.0, cos(d)) * r + Vector3.UP * (0.25 * (a + 120.0) / 172.0 - 0.3))
		pts.append(head + Vector3(-0.45, 0.15, 0.35))
		face = Vector3.UP
	var path := Knife.curve(pts, 2)
	var widths := []
	for i in path.size():
		var u := i / float(path.size() - 1)
		# A groove is cut all along; a blow's print grows out of nothing.
		widths.append(0.08 + (most - 0.08) * pow(u, 1.1) if p.streak == "drag" else 0.01 + most * pow(u, 1.3))
	widths[-1] = most * 0.55
	k.strap(k.dark, path, widths, 0.09, face, INK)
	for cut: Array in [[1, -0.41, 0.129, 1], [3, 0.48, 0.078, 0]]:
		var last := []
		var end := path.size() - int(cut[3])
		for i in range(cut[0], end):
			var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[i - 1]).normalized()
			var across := along.cross(face).normalized()
			var top := across.cross(along).normalized()
			var u := float(i - int(cut[0])) / (end - 1 - int(cut[0]))
			var w := across * float(cut[2]) * sin(PI * pow(u, 1.45))
			var at: Vector3 = path[i] + top * 0.077 + across * float(widths[i]) * float(cut[1])
			if i > cut[0]:
				k.marks.quad(last[0], last[1], at + w, at - w, BONE, at - top)
			last = [at - w, at + w]
