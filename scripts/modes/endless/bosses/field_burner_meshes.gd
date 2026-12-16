extends RefCounted
## The Burning Rider (id field_burner, his old name).
## A farmer in a sack hood with the eye-holes hacked out, on a great black plough horse in a
## hames collar and blinkers; in his right fist a hayfork whose tines are wadded with straw
## burning in the enemy's black fire; behind him two or three bales of straw on chains, alight,
## drag in the street. Never pale, never bones: the horse is a heavy black work-horse, its only
## light the feathering at its fetlocks and the knife along its back. Right is -X; metres from
## the hooves, +Z ahead. The horse is cut level and then sheared down ahead (LEANED), so that
## leaned back to the page like every figure (figure.gd LEAN) its hooves stay on the street; an
## aimed drawing is sheared for its own quarter.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const DARK := Knife.DARK
const WOOD := Knife.WOOD
const TRIM := Knife.TRIM
const RED := Knife.RED
const RIM := 0.10
## How far a point ahead is set down, per metre, against the page's lean (figure.gd LEAN lifts
## it 0.44; he is seen at most a radian round, so not all of it).
const LEANED := 0.32
## How far round from his heading he is drawn when he comes at the page or goes up it.
const ROUND := 0.55
const EYE := Vector3(0.0, 0.583, 0.812)
## Each step of a held wind-up lands with a jolt, and the last is held shaking.
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIT := Vector3(1.08, 0.9, 1.08)
## The Barrage's first row lands this far in; the second at its end (barrage.gd).
const ROW_LANDS := 1.5
## Drawings that face their mark; true: cut again for each quarter (the shear goes with it).
const AIMED := {"stand": true, "walk0": true, "walk1": true, "walk2": true, "walk3": true, "gal0": true, "gal1": true, "gal2": true, "gal3": true, "turn0": true, "turn1": true, "ring0": true, "ring1": true, "ring2": true, "ring3": true, "charge0": true, "charge1": true, "charge2": true, "charge3": true, "skid0": true, "skid1": true, "blow0": true, "blow1": true, "bale0": true, "bale1": true, "bale2": true, "bale2b": true, "fling": true, "fling_past": true, "bale_back": true, "rear0": true, "rear1": true, "rear2": true, "paw0": true, "paw1": true, "spent0": true, "spent1": true, "flinch": true}
const SHOWN := ["walk0", "gal0", "rear1", "gal2", "spent0", "fling", "ring1", "charge1"]
## Timed from their own start (figure.gd): the new moves and the old ones they answer.
const BLOWS := ["turn", "bale", "bale_rest", "rear", "charge_rest", "mark_line", "ignite", "recover", "ward_line", "ward_lit", "brands", "brands_rest", "sheaf", "sheaf_rest", "round", "round_rest"]

## The legs: each hoof [x, y, z, tuck] on the street (tuck 0 planted, 1 folded up under).
const STAND := [[0.32, 0.0, 0.92, 0.0], [-0.30, 0.0, 0.80, 0.0], [0.33, 0.0, -1.22, 0.0], [-0.31, 0.0, -1.30, 0.0]]
const W0 := [[0.32, 0.0, 1.30, 0.0], [-0.30, 0.28, 0.72, 1.0], [0.33, 0.24, -1.05, 0.9], [-0.31, 0.0, -1.62, 0.0]]
const W1 := [[0.32, 0.0, 1.0, 0.0], [-0.30, 0.10, 1.10, 0.3], [0.33, 0.0, -1.32, 0.0], [-0.31, 0.12, -1.20, 0.5]]
const W2 := [[0.32, 0.28, 0.75, 1.0], [-0.30, 0.0, 1.28, 0.0], [0.33, 0.0, -1.62, 0.0], [-0.31, 0.24, -1.05, 0.9]]
const W3 := [[0.32, 0.10, 1.10, 0.3], [-0.30, 0.0, 1.0, 0.0], [0.33, 0.12, -1.20, 0.5], [-0.31, 0.0, -1.32, 0.0]]
## The gallop, a rocking horse: stretched out fore and aft; the forefeet down; gathered under
## him; the hind feet driving and the forefeet up.
const G0 := [[0.34, 0.42, 2.05, 0.2], [-0.30, 0.30, 1.85, 0.1], [0.36, 0.40, -2.30, 0.3], [-0.32, 0.30, -2.10, 0.2]]
const G1 := [[0.34, 0.0, 1.45, 0.0], [-0.30, 0.0, 1.20, 0.0], [0.36, 0.55, -1.70, 0.7], [-0.32, 0.48, -1.55, 0.8]]
const G2 := [[0.34, 0.55, 0.30, 1.0], [-0.30, 0.48, 0.40, 1.0], [0.36, 0.0, -0.55, 0.0], [-0.32, 0.0, -0.75, 0.0]]
const G3 := [[0.34, 0.85, 1.25, 1.0], [-0.30, 0.70, 1.05, 1.0], [0.36, 0.0, -1.35, 0.0], [-0.32, 0.0, -1.60, 0.0]]
## Up on his hind legs: the forefeet pawing high.
const R0 := [[0.36, 1.10, 1.25, 1.0], [-0.30, 0.85, 1.35, 0.8], [0.40, 0.0, -0.95, 0.0], [-0.34, 0.0, -1.10, 0.0]]
const R1 := [[0.36, 2.15, 1.05, 1.0], [-0.30, 1.75, 1.40, 0.6], [0.42, 0.0, -0.80, 0.0], [-0.36, 0.0, -1.00, 0.0]]
const R2 := [[0.36, 1.85, 1.45, 0.6], [-0.30, 2.10, 1.10, 1.0], [0.42, 0.0, -0.80, 0.0], [-0.36, 0.0, -1.00, 0.0]]
## Sliding to a stop on his haunches, the forelegs braced out ahead.
const SKID := [[0.34, 0.0, 1.75, 0.0], [-0.32, 0.0, 1.60, 0.0], [0.38, 0.0, -0.70, 0.0], [-0.34, 0.0, -0.55, 0.0]]
## Down: the forelegs folded under him, then lying on his side, legs out stiff.
const KNEEL := [[0.34, 0.0, 0.62, 1.0], [-0.30, 0.0, 0.70, 1.0], [0.33, 0.0, -1.20, 0.0], [-0.31, 0.0, -1.35, 0.0]]
const LAID := [[1.45, 0.22, 1.95, 0.3], [1.80, 0.15, 1.15, 0.7], [1.65, 0.20, -2.15, 0.2], [1.95, 0.18, -1.25, 0.6]]
## The bales on their chains, [x, y, z, turned degrees], dragged behind.
const DRAGGED := [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.55, -12.0]]

## pitch: the horse's body nose up (degrees) about `pivot` (z along him); bob: lifted; roll:
## banked to his left. neck: raised (degrees from level ahead), head: its face down from level.
## The rider: bend (loin, chest, shoulders, neck, ahead), twist, chin; right: the fork fist,
## torch: up the fork to its tines (field_burner.gd reads both: the fire's root), fire: the
## straw on them, how big; left: the rein or chain fist, fork: to the bale he swings (or
## along the reins). bales: those dragged; held: one swung on its chain; dust: [x, z, size].
const POSES := {
	"stand": {"legs": STAND, "pitch": 0, "neck": 62, "head": 56, "bend": [4, 6, 8, 16], "right": Vector3(-0.78, 2.70, 0.55), "torch": Vector3(-0.12, 1.0, 0.10), "fire": 1.0, "left": Vector3(0.42, 2.45, 0.70), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	# The plod: three drawings a step, his head nodding with it, the rider rolling.
	"walk0": {"legs": W0, "pitch": -1, "neck": 58, "head": 58, "bend": [6, 8, 10, 16], "sway": [3, 0, -2, 0], "right": Vector3(-0.80, 2.66, 0.62), "torch": Vector3(-0.10, 1.0, 0.18), "fire": 1.0, "left": Vector3(0.42, 2.42, 0.72), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"walk1": {"legs": W1, "pitch": 1, "bob": 0.06, "neck": 64, "head": 54, "bend": [4, 6, 8, 14], "right": Vector3(-0.80, 2.74, 0.52), "torch": Vector3(-0.14, 1.0, 0.08), "fire": 1.1, "left": Vector3(0.42, 2.48, 0.66), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"walk2": {"legs": W2, "pitch": -1, "neck": 58, "head": 58, "bend": [6, 8, 10, 16], "sway": [-3, 0, 2, 0], "right": Vector3(-0.78, 2.64, 0.66), "torch": Vector3(-0.08, 1.0, 0.20), "fire": 1.0, "left": Vector3(0.44, 2.40, 0.74), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"walk3": {"legs": W3, "pitch": 1, "bob": 0.06, "neck": 64, "head": 54, "bend": [4, 6, 8, 14], "right": Vector3(-0.80, 2.74, 0.52), "torch": Vector3(-0.14, 1.0, 0.08), "fire": 1.1, "left": Vector3(0.42, 2.48, 0.66), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	# The gallop: four drawings, two frames each, rocking hard nose-down and nose-up.
	"gal0": {"legs": G0, "pitch": 2, "bob": 0.18, "neck": 40, "head": 42, "tail": 0.6, "bend": [18, 22, 20, 10], "right": Vector3(-0.85, 2.62, 1.05), "torch": Vector3(-0.15, 0.55, 1.0), "fire": 1.3, "left": Vector3(0.40, 2.38, 1.05), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.55, -2.95, 18.0], [0.52, 0.30, -3.55, -12.0]], "dust": [[0.4, -2.5, 0.55], [-0.4, -2.2, 0.42]]},
	"gal1": {"legs": G1, "pitch": -10, "bob": -0.04, "neck": 36, "head": 46, "tail": 0.4, "bend": [24, 26, 22, 10], "right": Vector3(-0.85, 2.48, 1.20), "torch": Vector3(-0.15, 0.45, 1.0), "fire": 1.4, "left": Vector3(0.40, 2.25, 1.15), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.32, -2.95, 10.0], [0.52, 0.50, -3.55, -20.0]], "dust": [[0.35, 1.5, 0.4], [-0.35, 1.25, 0.32], [0.0, -2.9, 0.6]]},
	"gal2": {"legs": G2, "pitch": 4, "bob": 0.12, "neck": 50, "head": 50, "tail": 0.2, "bend": [14, 16, 16, 10], "right": Vector3(-0.85, 2.72, 0.95), "torch": Vector3(-0.15, 0.6, 1.0), "fire": 1.2, "left": Vector3(0.40, 2.50, 0.95), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.36, -2.95, 2.0], [0.52, 0.34, -3.55, -6.0]], "dust": [[0.3, -0.5, 0.42], [-0.3, -0.75, 0.38]]},
	"gal3": {"legs": G3, "pitch": 12, "bob": 0.10, "neck": 56, "head": 46, "tail": 0.5, "bend": [12, 14, 14, 10], "right": Vector3(-0.85, 2.80, 0.85), "torch": Vector3(-0.15, 0.7, 1.0), "fire": 1.3, "left": Vector3(0.40, 2.58, 0.90), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.44, -2.95, 12.0], [0.52, 0.32, -3.55, -16.0]], "dust": [[0.4, -1.4, 0.55], [-0.35, -1.7, 0.5]]},
	# Rearing round at a line's end: up, then up on his hocks and turned, the fork swung out.
	"turn0": {"legs": R0, "pitch": 22, "pivot": -1.1, "neck": 68, "head": 44, "tail": -0.2, "bend": [26, 24, 18, 10], "twist": -12, "right": Vector3(-1.00, 3.00, 0.90), "torch": Vector3(-0.6, 0.9, 0.4), "fire": 1.3, "left": Vector3(0.40, 2.75, 1.00), "fork": Vector3(0.0, -0.5, 1.0), "bales": DRAGGED, "dust": [[0.3, -1.0, 0.5], [-0.3, -1.2, 0.45]]},
	"turn1": {"legs": R1, "pitch": 40, "pivot": -1.1, "roll": 6, "neck": 74, "head": 36, "tail": -0.4, "bend": [34, 30, 20, 8], "twist": -24, "right": Vector3(-1.40, 3.30, 0.70), "torch": Vector3(-1.0, 0.7, 0.3), "fire": 1.6, "left": Vector3(0.40, 3.10, 1.10), "fork": Vector3(0.0, -0.5, 1.0), "bales": DRAGGED, "dust": [[0.45, -0.9, 0.6], [-0.4, -1.1, 0.55], [0.0, -1.5, 0.4]]},
	# Circling: banked in to his left, the fork's burning tines out on his right.
	"ring0": {"legs": G0, "pitch": 2, "bob": 0.16, "roll": 12, "neck": 44, "head": 44, "tail": 0.5, "bend": [16, 18, 16, 10], "sway": [-8, -6, 0, 0], "right": Vector3(-1.25, 2.30, 0.80), "torch": Vector3(-1.0, -0.15, 0.35), "fire": 1.4, "left": Vector3(0.45, 2.40, 1.00), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-1.25, 0.40, -2.70, 30.0], [-0.70, 0.32, -3.45, 20.0]], "dust": [[0.4, -2.4, 0.5]]},
	"ring1": {"legs": G1, "pitch": -9, "bob": -0.02, "roll": 14, "neck": 38, "head": 46, "tail": 0.4, "bend": [20, 22, 18, 10], "sway": [-10, -6, 0, 0], "right": Vector3(-1.30, 2.18, 0.90), "torch": Vector3(-1.0, -0.2, 0.30), "fire": 1.5, "left": Vector3(0.45, 2.30, 1.10), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-1.25, 0.32, -2.70, 24.0], [-0.70, 0.48, -3.45, 12.0]], "dust": [[0.3, 1.5, 0.38], [-0.2, -2.9, 0.55]]},
	"ring2": {"legs": G2, "pitch": 4, "bob": 0.10, "roll": 12, "neck": 48, "head": 50, "tail": 0.2, "bend": [14, 16, 14, 10], "sway": [-8, -6, 0, 0], "right": Vector3(-1.25, 2.34, 0.75), "torch": Vector3(-1.0, -0.1, 0.40), "fire": 1.3, "left": Vector3(0.45, 2.48, 0.95), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-1.25, 0.36, -2.70, 18.0], [-0.70, 0.34, -3.45, 26.0]], "dust": [[0.3, -0.5, 0.4]]},
	"ring3": {"legs": G3, "pitch": 11, "bob": 0.08, "roll": 10, "neck": 54, "head": 46, "tail": 0.5, "bend": [12, 14, 14, 10], "sway": [-8, -6, 0, 0], "right": Vector3(-1.22, 2.42, 0.70), "torch": Vector3(-1.0, -0.05, 0.40), "fire": 1.4, "left": Vector3(0.45, 2.56, 0.90), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-1.25, 0.44, -2.70, 36.0], [-0.70, 0.32, -3.45, 16.0]], "dust": [[0.4, -1.4, 0.5]]},
	# The charge: the head down, the fork couched like a lance, its tines ahead of the horse.
	"charge0": {"legs": G0, "pitch": 0, "bob": 0.16, "neck": 28, "head": 34, "tail": 0.7, "bend": [30, 32, 22, 6], "right": Vector3(-0.70, 2.40, 0.55), "torch": Vector3(-0.02, 0.05, 1.0), "fire": 1.5, "left": Vector3(0.40, 2.25, 1.20), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.55, -3.05, 18.0], [0.52, 0.30, -3.65, -12.0]], "dust": [[0.4, -2.6, 0.6], [-0.4, -2.3, 0.5]]},
	"charge1": {"legs": G1, "pitch": -11, "bob": -0.06, "neck": 24, "head": 38, "tail": 0.5, "bend": [34, 34, 24, 6], "right": Vector3(-0.70, 2.28, 0.70), "torch": Vector3(-0.02, -0.02, 1.0), "fire": 1.6, "left": Vector3(0.40, 2.12, 1.30), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.32, -3.05, 10.0], [0.52, 0.50, -3.65, -20.0]], "dust": [[0.35, 1.5, 0.45], [-0.35, 1.25, 0.38], [0.0, -3.0, 0.65]]},
	"charge2": {"legs": G2, "pitch": 3, "bob": 0.10, "neck": 32, "head": 40, "tail": 0.3, "bend": [28, 30, 22, 6], "right": Vector3(-0.70, 2.50, 0.48), "torch": Vector3(-0.02, 0.08, 1.0), "fire": 1.4, "left": Vector3(0.40, 2.36, 1.10), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.36, -3.05, 2.0], [0.52, 0.34, -3.65, -6.0]], "dust": [[0.3, -0.5, 0.45], [-0.3, -0.75, 0.4]]},
	"charge3": {"legs": G3, "pitch": 10, "bob": 0.08, "neck": 36, "head": 36, "tail": 0.6, "bend": [26, 28, 22, 6], "right": Vector3(-0.70, 2.58, 0.42), "torch": Vector3(-0.02, 0.12, 1.0), "fire": 1.5, "left": Vector3(0.40, 2.44, 1.05), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.58, 0.44, -3.05, 12.0], [0.52, 0.32, -3.65, -16.0]], "dust": [[0.4, -1.4, 0.6], [-0.35, -1.7, 0.55]]},
	# Pulled up: sat down on his haunches sliding, the dust thrown up ahead; then blowing.
	"skid0": {"legs": SKID, "pitch": 16, "pivot": -0.8, "bob": -0.42, "neck": 72, "head": 32, "tail": -0.3, "bend": [-6, -4, 4, 12], "right": Vector3(-0.85, 3.00, 0.20), "torch": Vector3(-0.3, 1.0, -0.2), "fire": 1.4, "left": Vector3(0.40, 2.85, 0.60), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.40, 0.32, -2.35, 26.0], [0.45, 0.45, -2.85, -30.0]], "dust": [[0.4, 1.9, 0.75], [-0.4, 1.7, 0.65], [0.0, 2.3, 0.5], [0.5, -0.7, 0.5]]},
	"skid1": {"legs": SKID, "pitch": 10, "pivot": -0.8, "bob": -0.30, "neck": 66, "head": 40, "tail": -0.2, "bend": [2, 4, 8, 14], "right": Vector3(-0.85, 2.90, 0.35), "torch": Vector3(-0.2, 1.0, -0.1), "fire": 1.2, "left": Vector3(0.40, 2.70, 0.65), "fork": Vector3(0.0, -0.3, 1.0), "bales": [[-0.40, 0.32, -2.45, 18.0], [0.45, 0.32, -2.95, -22.0]], "dust": [[0.4, 2.1, 0.55], [-0.4, 1.9, 0.5]]},
	"blow0": {"legs": STAND, "pitch": -3, "neck": 34, "head": 72, "bend": [14, 16, 18, 22], "right": Vector3(-0.78, 2.40, 0.55), "torch": Vector3(-0.3, 1.0, 0.3), "fire": 0.7, "left": Vector3(0.40, 2.30, 0.55), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"blow1": {"legs": STAND, "pitch": -2, "bob": 0.04, "neck": 40, "head": 68, "bend": [12, 14, 16, 20], "right": Vector3(-0.78, 2.46, 0.52), "torch": Vector3(-0.3, 1.0, 0.3), "fire": 0.8, "left": Vector3(0.40, 2.36, 0.52), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	# The bale cut loose: his left fist takes its chain behind him, swings it round over his
	# head on the chain (wound up and held shaking), flings it ahead, follows it through.
	"bale0": {"legs": STAND, "pitch": -2, "neck": 60, "head": 56, "bend": [-4, -6, 2, 12], "twist": 34, "right": Vector3(-0.85, 2.60, 0.80), "torch": Vector3(-0.2, 1.0, 0.25), "fire": 1.0, "left": Vector3(0.70, 2.30, -0.80), "fork": Vector3(0.25, -0.55, -1.0), "bales": [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.35, -12.0]], "held": Vector3(1.05, 1.15, -2.45)},
	"bale1": {"legs": STAND, "pitch": 2, "neck": 64, "head": 52, "bend": [-2, -2, 4, 10], "twist": 20, "right": Vector3(-0.85, 2.64, 0.80), "torch": Vector3(-0.2, 1.0, 0.25), "fire": 1.1, "left": Vector3(0.85, 3.35, -0.30), "fork": Vector3(0.55, 0.30, -1.0), "bales": [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.35, -12.0]], "held": Vector3(1.85, 3.80, -1.95)},
	"bale2": {"legs": R0, "pitch": 10, "pivot": -1.1, "neck": 68, "head": 44, "bend": [-8, -6, 2, 8], "twist": 6, "right": Vector3(-0.85, 2.80, 0.80), "torch": Vector3(-0.2, 1.0, 0.25), "fire": 1.2, "left": Vector3(0.40, 3.85, -0.15), "fork": Vector3(-0.50, 0.45, -1.0), "bales": [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.35, -12.0]], "held": Vector3(-0.60, 4.70, -1.80)},
	"bale2b": {"legs": R0, "pitch": 11, "pivot": -1.1, "neck": 70, "head": 42, "bend": [-8, -6, 2, 8], "twist": 2, "right": Vector3(-0.85, 2.82, 0.80), "torch": Vector3(-0.2, 1.0, 0.25), "fire": 1.3, "left": Vector3(0.36, 3.90, -0.10), "fork": Vector3(-0.85, 0.30, -0.70), "bales": [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.35, -12.0]], "held": Vector3(-1.40, 4.50, -1.25)},
	"fling": {"legs": STAND, "pitch": -6, "neck": 50, "head": 50, "bend": [24, 30, 24, 10], "twist": -22, "right": Vector3(-0.85, 2.50, 0.75), "torch": Vector3(-0.3, 1.0, 0.1), "fire": 1.2, "left": Vector3(0.20, 2.95, 1.75), "fork": Vector3(0.05, 0.25, 1.0), "bales": [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.35, -12.0]], "smear": true},
	"fling_past": {"legs": STAND, "pitch": -4, "neck": 54, "head": 52, "bend": [28, 32, 26, 10], "twist": -30, "right": Vector3(-0.85, 2.46, 0.70), "torch": Vector3(-0.3, 1.0, 0.1), "fire": 1.1, "left": Vector3(-0.30, 2.30, 1.75), "fork": Vector3(-0.1, -0.3, 1.0), "bales": [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.35, -12.0]]},
	"bale_back": {"legs": STAND, "pitch": 0, "neck": 60, "head": 56, "bend": [8, 10, 10, 16], "twist": -8, "right": Vector3(-0.80, 2.62, 0.62), "torch": Vector3(-0.15, 1.0, 0.15), "fire": 1.0, "left": Vector3(0.42, 2.42, 0.72), "fork": Vector3(0.0, -0.4, 1.0), "bales": [[-0.58, 0.32, -2.75, 8.0], [0.52, 0.32, -3.35, -12.0]]},
	# Rearing high: the Barrage's warning and his rage; the fork up, its fire streaming.
	"rear0": {"legs": R0, "pitch": 24, "pivot": -1.1, "neck": 70, "head": 42, "tail": -0.3, "bend": [24, 20, 12, 6], "right": Vector3(-0.80, 3.55, 0.85), "torch": Vector3(-0.15, 1.0, 0.25), "fire": 1.5, "left": Vector3(0.40, 2.85, 1.05), "fork": Vector3(0.0, -0.5, 1.0), "bales": DRAGGED, "dust": [[0.3, -1.0, 0.45]]},
	"rear1": {"legs": R1, "pitch": 44, "pivot": -1.1, "neck": 76, "head": 34, "tail": -0.5, "bend": [36, 28, 16, 2], "chin": 16, "right": Vector3(-0.75, 4.75, 0.75), "torch": Vector3(-0.1, 1.0, -0.15), "fire": 2.0, "left": Vector3(0.40, 3.35, 1.25), "fork": Vector3(0.0, -0.5, 1.0), "bales": DRAGGED, "dust": [[0.4, -0.9, 0.6], [-0.4, -1.1, 0.55]]},
	"rear2": {"legs": R2, "pitch": 42, "pivot": -1.1, "neck": 72, "head": 38, "tail": -0.5, "bend": [34, 28, 18, 4], "chin": 12, "right": Vector3(-0.85, 4.65, 0.85), "torch": Vector3(-0.15, 1.0, -0.05), "fire": 1.9, "left": Vector3(0.42, 3.28, 1.20), "fork": Vector3(0.0, -0.5, 1.0), "bales": DRAGGED, "dust": [[0.45, -0.8, 0.5], [-0.35, -1.2, 0.6]]},
	# Pawing at the street (a taunt), the fork shaken.
	"paw0": {"legs": [[0.34, 0.55, 1.20, 0.9], [-0.30, 0.0, 0.80, 0.0], [0.33, 0.0, -1.22, 0.0], [-0.31, 0.0, -1.30, 0.0]], "pitch": 4, "pivot": -1.1, "neck": 54, "head": 64, "bend": [6, 8, 8, 14], "right": Vector3(-0.85, 3.20, 0.55), "torch": Vector3(-0.2, 1.0, 0.0), "fire": 1.4, "left": Vector3(0.42, 2.48, 0.70), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"paw1": {"legs": [[0.34, 0.0, 1.42, 0.0], [-0.30, 0.0, 0.80, 0.0], [0.33, 0.0, -1.22, 0.0], [-0.31, 0.0, -1.30, 0.0]], "pitch": 1, "pivot": -1.1, "neck": 50, "head": 66, "bend": [8, 10, 10, 16], "right": Vector3(-0.90, 3.05, 0.70), "torch": Vector3(-0.3, 1.0, 0.2), "fire": 1.3, "left": Vector3(0.42, 2.44, 0.72), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED, "dust": [[0.4, 1.5, 0.45]]},
	"spent0": {"legs": STAND, "pitch": -5, "bob": -0.06, "neck": 22, "head": 76, "bend": [22, 26, 28, 30], "right": Vector3(-0.60, 2.30, 0.35), "torch": Vector3(-0.5, 0.6, 0.5), "fire": 0.5, "left": Vector3(0.40, 2.25, 0.45), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"spent1": {"legs": STAND, "pitch": -4, "bob": -0.02, "neck": 26, "head": 74, "bend": [20, 24, 26, 26], "right": Vector3(-0.62, 2.34, 0.38), "torch": Vector3(-0.5, 0.6, 0.5), "fire": 0.6, "left": Vector3(0.40, 2.28, 0.48), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"flinch": {"legs": STAND, "pitch": 6, "pivot": -1.1, "neck": 76, "head": 40, "bend": [-10, -8, 0, 6], "twist": 10, "chin": 10, "right": Vector3(-0.95, 2.95, 0.30), "torch": Vector3(-0.4, 1.0, -0.2), "fire": 1.0, "left": Vector3(0.55, 2.75, 0.30), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	# Down: the forelegs buckle, he goes down on his knees, rolls over on his side, lies.
	"fall0": {"legs": [[0.34, 0.30, 0.95, 0.8], [-0.30, 0.0, 1.15, 0.0], [0.33, 0.0, -1.22, 0.0], [-0.31, 0.0, -1.30, 0.0]], "pitch": -10, "bob": -0.12, "neck": 30, "head": 64, "bend": [30, 34, 30, 20], "twist": 14, "right": Vector3(-1.15, 2.60, 0.95), "torch": Vector3(-0.7, 0.4, 0.6), "fire": 0.8, "left": Vector3(0.60, 2.80, 0.80), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"kneel": {"legs": KNEEL, "pitch": -20, "pivot": -1.2, "bob": -0.15, "neck": 14, "head": 74, "bend": [40, 44, 38, 24], "twist": 20, "right": Vector3(-1.30, 1.95, 1.25), "torch": Vector3(-0.9, -0.2, 0.6), "fire": 0.6, "left": Vector3(0.75, 2.20, 1.25), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"collapse": {"legs": LAID, "pitch": -4, "roll": -62, "bob": -0.55, "neck": 20, "head": 64, "bend": [70, 60, 40, 20], "sway": [30, 20, 0, 0], "rider_at": Vector3(-1.55, 0.55, 0.65), "right": Vector3(-2.40, 0.55, 1.40), "torch": Vector3(-0.5, -0.1, 1.0), "fire": 0.5, "left": Vector3(-0.85, 0.45, 1.55), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED},
	"fallen": {"legs": LAID, "pitch": -2, "roll": -84, "bob": -0.85, "neck": -2, "head": 20, "tail": -0.6, "lie": true, "bend": [88, 92, 94, 98], "sway": [20, 10, 0, 0], "rider_at": Vector3(-2.15, 0.30, 0.95), "right": Vector3(-3.10, 0.20, 1.70), "torch": Vector3(-0.3, 0.9, 0.3), "fire": 0.3, "left": Vector3(-1.30, 0.20, 2.10), "fork": Vector3(0.0, -0.4, 1.0), "bales": DRAGGED, "stuck": true},
	"eaten": {"legs": LAID, "pitch": -2, "roll": -84, "bob": -0.85, "neck": -2, "head": 20, "tail": -0.6, "lie": true, "bend": [88, 92, 94, 98], "sway": [20, 10, 0, 0], "rider_at": Vector3(-2.15, 0.30, 0.95), "right": Vector3(-3.10, 0.20, 1.70), "torch": Vector3(-0.3, 0.9, 0.3), "fire": 0.0, "left": Vector3(-1.30, 0.20, 2.10), "fork": Vector3(0.0, -0.4, 1.0), "bales": [[-0.58, 0.32, -2.75, 8.0]], "stuck": true, "eaten": true},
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
		"gallop", "ignite", "ward_lit":
			return _gallop("gal", beat)
		"ring_ride", "round", "ward":
			return _gallop("ring", beat)
		"charge":
			return _gallop("charge", beat)
		"turn", "mark_line", "ward_line":
			return _turn(t, since)
		"bale", "sheaf":
			return _bale(t, since)
		"bale_rest", "sheaf_rest":
			if n < 3:
				return ["bale_back", 0.0, 0.8]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.6]
			return ["blow%d" % posmod(floori(n / 5.0), 2), 0.0, 0.6]
		"charge_rest", "round_rest", "recover", "brands_rest":
			if n < 2:
				return ["skid0", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
			if n < 4:
				return ["skid1", 0.0, 0.9]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.6]
			return ["blow%d" % posmod(floori((n - 4) / 5.0), 2), 0.0, 0.6, 0.0, 0.0, JOLT if n == 4 else Vector3.ONE]
		"rear", "brands":
			return _rear(t, since, beat)
		"entrance":
			if t < 0.14:
				return ["stand", 0.0, 0.6]
			if t < 0.3:
				return ["rear0", 0.0, 0.6, 0.0, 0.0, JOLT if t < 0.18 else Vector3.ONE]
			if t < 0.8:
				return ["rear1" if beat % 6 < 3 else "rear2", 0.0, 0.5, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
			if t < 0.9:
				return ["rear0", 0.0, 0.5]
			return ["stand", 0.0, 0.5, 0.0, 0.0, HIT if t < 0.92 else Vector3.ONE]
		"taunt":
			return ["paw%d" % posmod(floori(beat / 3.0), 2), 0.0, 0.7, 0.0, 0.0, JOLT if beat % 6 == 3 else Vector3.ONE]
		"rage":
			if t < 0.25:
				return ["rear0", 0.0, 0.8, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			return ["rear1" if beat % 4 < 2 else "rear2", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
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


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## A ride: four drawings, two frames each; each forefoot down lands with a bump.
static func _gallop(which: String, beat: int) -> Array:
	var i := posmod(floori(beat / 2.0), 4)
	return ["%s%d" % [which, i], 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.94, 1.04) if i == 1 and beat % 2 == 0 else Vector3.ONE]


## Rearing round at a line's end (`turn`; the old line's tell, `mark_line`): up on the first
## drawing with a jolt, up on his hocks and turned for the last 0.42 s, held shaking.
static func _turn(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["turn0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.42:
		return ["turn1", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.34 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	return ["turn0", 0.0, 1.0, 0.0, 0.0, SHAKE if n % 3 == 0 else Vector3.ONE]


## The bale (`bale`; the old `sheaf`, 1.6 s; it leaves his fist at half of it, the drawing on
## then carrying `left` and `fork` to it for the hunter's release): the chain taken up behind,
## swung round, wound up over his head and held shaking, flung, followed through, back.
static func _bale(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["bale0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var whole := since + _left(t, since)
	var thrown := floori(whole * 6.0 + 0.0001)
	if n >= thrown:
		var after := n - thrown
		if after < 2:
			return ["fling", 0.0, 1.0, 0.0, 0.0, HIT if after == 0 else Vector3.ONE]
		if after < 5:
			return ["fling_past", 0.0, 1.0]
		return ["bale_back", 0.0, 0.8]
	if n * 3 < thrown:
		return ["bale0", 0.0, 1.0]
	if n * 3 < thrown * 2:
		return ["bale1", 0.0, 1.0, 0.0, 0.0, JOLT if (n - 1) * 3 < thrown else Vector3.ONE]
	var first := (n - 1) * 3 < thrown * 2
	return ["bale2" if n % 2 == 0 or first else "bale2b", 0.0, 1.0, 0.0, 0.0, JOLT if first else (SHAKE if n % 2 == 1 else Vector3.ONE)]


## The rear (`rear`, the Barrage's warning; the old `brands`, 2.45 s): up on the first
## drawings, then high and pawing, a jolt as each row lands.
static func _rear(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["rear0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	var row := absf(since - ROW_LANDS) < 1.0 / 24.0 or left < 0.042
	return ["rear1" if posmod(floori(beat / 3.0), 2) == 0 else "rear2", 0.0, 0.8, 0.0, 0.0, JOLT if row else (SHAKE if n % 2 == 0 else Vector3.ONE)]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var xf := _frame(p)
	var horse := Knife.new()
	_horse(horse, p)
	_merge(k, horse, xf)
	_legs(k, p, xf)
	_rider(k, p, xf)
	_dragged(k, p, xf)
	for d: Array in p.get("dust", []):
		dust(k, Vector3(float(d[0]), 0.0, float(d[1])), float(d[2]))
	if p.get("eaten", false):
		_gnawed(k, xf)
	_shear(k, quarter)
	return k


## The horse's body, `pitch` nose up about `pivot`, `bob` lifted, `roll` banked to his left.
static func _frame(p: Dictionary) -> Transform3D:
	var pivot := Vector3(0.0, 1.55, float(p.get("pivot", 0.0)))
	var b := Basis(Vector3.BACK, -deg_to_rad(float(p.get("roll", 0.0)))) * Basis(Vector3.RIGHT, -deg_to_rad(float(p.get("pitch", 0.0))))
	return Transform3D(b, pivot + Vector3.UP * float(p.get("bob", 0.0)) - b * pivot)


## Set down ahead against the page's lean, ahead being where the page is for the quarter.
## Coming at the page or going up it he is drawn a third of the way round, so that the horse
## shows its length and never stands as a post.
static func _shear(k: Knife, quarter: int) -> void:
	var toward := Vector3.BACK.rotated(Vector3.UP, -PI * 0.5 * quarter)
	var b := Basis(Vector3.RIGHT + Vector3.DOWN * LEANED * toward.x, Vector3.UP, Vector3.BACK + Vector3.DOWN * LEANED * toward.z)
	if quarter % 2 == 0:
		b = b * Basis(Vector3.UP, ROUND if quarter == 0 else -ROUND)
	var all := Knife.new()
	_merge(all, k, Transform3D(b, Vector3.ZERO))
	k.dark = all.dark
	k.pale = all.pale
	k.marks = all.marks
	k.flag = all.flag
	if k.has_meta("eye"):
		k.set_meta("eye", b * (k.get_meta("eye") as Vector3))


## Everything cut into `part`, moved by `xf`, added to `k`.
static func _merge(k: Knife, part: Knife, xf: Transform3D) -> void:
	for pair: Array in [[k.dark, part.dark], [k.pale, part.pale], [k.marks, part.marks], [k.flag, part.flag]]:
		var into: Knife.Block = pair[0]
		var start: Knife.Block = pair[1]
		for i in start.points.size():
			into.points.append(xf * start.points[i])
		into.colors.append_array(start.colors)


## The horse, level, in his own frame: the barrel, the neck in its hames collar, the long head
## in its blinkers, the mane, the tail.
static func _horse(k: Knife, p: Dictionary) -> void:
	var h := Knife.Hide.new([Vector3(0, 1.86, -1.70), Vector3(0, 1.74, -1.32), Vector3(0, 1.64, -0.64), Vector3(0, 1.60, 0.06), Vector3(0, 1.70, 0.62), Vector3(0, 1.56, 1.00)],
		[Vector2(0.20, 0.22), Vector2(0.56, 0.50), Vector2(0.58, 0.50), Vector2(0.60, 0.58), Vector2(0.52, 0.62), Vector2(0.36, 0.44)], 0.0, 3, Callable(), Vector3.UP)
	k.skin(k.dark, h, 14, INK)
	# The knife's light: along his back and over the croup, longest at the turn; the ribs
	# showing under the hide on both flanks, few; the line of the haunch and the shoulder.
	for c: Array in [[0.2, 0.30, 2.4, 0.18, 0.10, 0.03], [2.6, 0.16, 4.6, 0.36, 0.08, -0.04], [0.6, -0.40, 2.0, -0.22, 0.07, 0.0],
			[2.2, 1.05, 2.3, 1.85, 0.06, 0.05], [2.6, 1.0, 2.7, 1.95, 0.07, 0.04], [3.0, 1.10, 3.05, 1.80, 0.05, 0.03],
			[2.25, -1.05, 2.3, -1.80, 0.05, -0.05], [2.7, -1.0, 2.75, -1.95, 0.065, -0.04],
			[0.7, 0.95, 1.6, 1.75, 0.08, 0.10], [0.7, -0.95, 1.5, -1.70, 0.07, -0.10], [4.0, 0.80, 4.5, 1.90, 0.08, -0.08], [4.0, -0.85, 4.4, -1.85, 0.06, 0.08],
			[1.4, 2.35, 3.8, 2.45, 0.05, 0.0], [1.6, -2.35, 3.6, -2.40, 0.045, 0.0]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.04)
	var neck := deg_to_rad(float(p.get("neck", 50.0)))
	var base := Vector3(0.0, 1.78, 0.78)
	var dir := Vector3(0.0, sin(neck), cos(neck))
	var poll := base + dir * 1.15 + Vector3(0.0, 0.10, 0.0)
	var n := Knife.Hide.new([base - dir * 0.25, base + dir * 0.32, base + dir * 0.68, poll], [Vector2(0.36, 0.52), Vector2(0.30, 0.44), Vector2(0.24, 0.32), Vector2(0.18, 0.21)], 0.0, 3, Callable(), Vector3.BACK)
	k.skin(k.dark, n, 10, INK)
	k.gouge(n, Vector2(0.4, 0.5), Vector2(2.7, 0.30), 0.07, BONE, 0.04, 0.03)
	k.gouge(n, Vector2(0.6, -0.6), Vector2(2.4, -0.4), 0.05, BONE, -0.03, 0.03)
	# The mane down the crest of the neck, ragged, thrown to his left; a forelock.
	for i in 7:
		var u := 0.3 + i * 0.38
		var root := n.at(u, PI, 0.0)
		var long: float = [0.42, 0.55, 0.36, 0.60, 0.40, 0.50, 0.30][i]
		var tip := root + Vector3(0.30, -0.42, -0.30).normalized() * long
		var w := 0.10
		k.dark.tri(root + dir * w, root - dir * w, tip, INK, n.middle(u))
		k.dark.tri(root - dir * w, root + dir * w, tip + Vector3(0.05, 0.0, 0.0), INK, n.middle(u) + Vector3(0.3, 0, 0))
	# The hames collar round the foot of the neck, and its hames: two iron horns up over it.
	var ring := []
	var widths := []
	for i in 11:
		ring.append(n.at(0.35, TAU * i / 10.0, 0.10))
		widths.append(0.11)
	k.dark.tube(ring, widths, DARK, 6)
	for s: float in [-1.0, 1.0]:
		var foot := n.at(0.35, PI * 0.5 * s, 0.20)
		var top := foot + Vector3(0.10 * -s, 0.95, -0.36)
		k.dark.tube([foot, foot.lerp(top, 0.5) + Vector3(0.10 * -s, 0.0, 0.06), top], [0.065, 0.055, 0.03], GREY, 5)
		k.pale.tube([top - Vector3(0, 0.05, 0), top + Vector3(0, 0.10, -0.04)], [0.09, 0.06], BONE, 5)
		k.sliver(foot.lerp(top, 0.15) + Vector3(0, 0, 0.06), foot.lerp(top, 0.8) + Vector3(0, 0, 0.06), 0.03, Vector3.BACK, BONE)
	# The head: long and heavy, the face down, blinkered; ears back.
	var drop := deg_to_rad(float(p.get("head", 60.0)))
	var way := Vector3(0.0, -sin(drop), cos(drop))
	var muzzle := poll + way * 1.12
	var hd := Knife.Hide.new([poll - way * 0.10, poll + way * 0.45, muzzle], [Vector2(0.22, 0.26), Vector2(0.19, 0.21), Vector2(0.16, 0.17)], 0.0, 3, Callable(), Vector3.UP)
	k.skin(k.dark, hd, 9, INK)
	k.gouge(hd, Vector2(0.15, 0.0), Vector2(1.9, 0.1), 0.05, BONE, 0.0, 0.03)
	k.gouge(hd, Vector2(0.9, 1.4), Vector2(1.8, 1.5), 0.04, BONE, 0.0, 0.03)
	for s: float in [-1.0, 1.0]:
		var ear := poll + Vector3(0.11 * s, 0.10, -0.05)
		k.dark.tri(ear + Vector3(0.05 * s, 0, 0.05), ear - Vector3(0.05 * s, 0, -0.04), ear + Vector3(0.04 * s, 0.24, -0.16), INK, poll)
		# The blinker: a black leather cup off the side of his head, its edge stitched in bone.
		var eye := hd.at(0.40, -PI * 0.5 * s, 0.03)
		var face := Vector3(s, 0.0, 0.35).normalized()
		var up := (way.cross(face)).normalized() * s
		if up.y < 0.0:
			up = -up
		var xf := Transform3D(Basis(way * 0.13, up * 0.12, face), eye + way * 0.05)
		k.plate(k.dark, [Vector2(-0.9, -0.7), Vector2(1.0, -0.8), Vector2(1.1, 0.6), Vector2(0.2, 1.0), Vector2(-0.8, 0.8)], xf, 0.04, INK)
		k.sliver(xf * Vector3(-0.7, 0.75, 0.05), xf * Vector3(1.0, 0.55, 0.05), 0.025, face, BONE)
	# The bit, and a bone glint off the nose; the nostril.
	k.dark.tube([muzzle + Vector3(-0.17, -0.04, -0.05), muzzle + Vector3(0.17, -0.04, -0.05)], [0.03, 0.03], GREY, 4)
	k.sliver(muzzle + Vector3(0.10, 0.05, 0.10), muzzle + Vector3(0.06, -0.06, 0.13), 0.035, way, INK)
	# The tail: three hanks streaming back off the croup.
	var lift := float(p.get("tail", 0.0))
	for c: Array in [[0.0, 1.1, 0.10], [0.12, 0.95, 0.07], [-0.10, 0.85, 0.06]]:
		var root := Vector3(float(c[0]) * 0.5, 1.88, -1.70)
		var out := Vector3(float(c[0]), -0.55 + lift, -0.8).normalized()
		k.tail(k.dark, root, out, float(c[1]), 0.08, INK, float(c[2]), 0.6 - lift * 0.4)


## The legs, set from his body (as it is turned by `xf`) down to the hooves on the street:
## heavy, the fore knee and the hind hock as they are, black to the feathering at the fetlock.
static func _legs(k: Knife, p: Dictionary, xf: Transform3D) -> void:
	var legs: Array = p.legs
	for i in 4:
		var l: Array = legs[i]
		var front := i < 2
		var hoof := Vector3(float(l[0]), float(l[1]), float(l[2]))
		var tuck := float(l[3])
		var root := xf * Vector3(float(l[0]) * 0.85, 1.42 if front else 1.55, 0.72 if front else -1.22)
		var fold := Vector3(0.0, 0.14, 0.22) if front else Vector3(0.0, 0.16, -0.20)
		var fet := hoof + Vector3(0.0, 0.26, -0.05).lerp(fold, tuck)
		var bend := (Vector3(0.0, 0.0, 1.0) if front else Vector3(0.0, 0.0, -1.0))
		if p.get("lie", false) or float(p.get("roll", 0.0)) < -40.0:
			bend = Vector3(0.0, -1.0, 0.5 if front else -0.5)
		var lens := Vector2(0.70, 0.62) if front else Vector2(0.78, 0.76)
		var joint := k.limb(k.dark, root, fet, lens, bend, [0.40, 0.30, 0.21, 0.16, 0.15] if front else [0.50, 0.38, 0.24, 0.17, 0.15], INK, 7)
		var down := (hoof - fet).normalized()
		k.dark.tube([fet, fet.lerp(hoof, 0.6), hoof + down * 0.02], [0.15, 0.17, 0.20], INK, 6)
		# The feathering: long hair off the fetlock over the hoof, cut in bone, uneven.
		var side := Vector3(1.0 if l[0] > 0.0 else -1.0, 0.0, 0.0)
		for c: Array in [[-0.09, 0.12, 0.06], [0.0, 0.20, 0.07], [0.10, 0.10, 0.055], [0.05, 0.16, 0.05]]:
			var start := fet + side * float(c[0]) + Vector3(0.0, 0.08, 0.06)
			var to := hoof + side * (float(c[0]) * 1.6) + Vector3(0.0, 0.0, float(c[1])) + down * 0.03
			k.sliver(start, to, float(c[2]), (EYE + side * 0.3).normalized(), BONE, Vector3(0.0, 0.0, 0.04))
		k.sliver(joint + Vector3(0.0, 0.10, 0.1), joint.lerp(root, 0.55) + Vector3(0.0, 0.0, 0.12), 0.05, EYE, BONE)


## The rider in the saddle (`rider_at` when thrown): legs down the horse's sides to the
## stirrups, a smock, the sack hood, the hayfork and the rein or the chain in his fists.
static func _rider(k: Knife, p: Dictionary, xf: Transform3D) -> void:
	var thrown := p.has("rider_at")
	var hip: Vector3 = p.rider_at if thrown else xf * Vector3(0.0, 2.20, -0.36)
	if not thrown:
		for s: float in [-1.0, 1.0]:
			var knee := xf * Vector3(0.54 * s, 1.95, 0.10)
			var foot := xf * Vector3(0.60 * s, 1.30, -0.10)
			k.limb(k.dark, hip + Vector3(0.16 * s, 0.0, 0.0), knee, Vector2(0.50, 0.44), Vector3(0, 0, 1), [0.20, 0.19, 0.16, 0.13, 0.12], DARK, 6)
			k.dark.tube([knee, knee.lerp(foot, 0.5), foot, foot + Vector3(0, -0.04, 0.22)], [0.13, 0.12, 0.13, 0.08], INK, 6)
			k.dark.tube([foot + Vector3(-0.1, -0.08, 0.04), foot + Vector3(0.1, -0.08, 0.04)], [0.03, 0.03], GREY, 4)
	else:
		for s: float in [-1.0, 1.0]:
			k.limb(k.dark, hip + Vector3(0.16 * s, 0.0, 0.0), hip + Vector3(0.45 * s - 0.2, -0.20, -1.0), Vector2(0.55, 0.55), Vector3(0, 1, 0), [0.20, 0.19, 0.16, 0.13, 0.12], DARK, 6)
	var lean := float(p.get("pitch", 0.0)) * 0.3 if not thrown else 0.0
	var bend: Array = []
	for b in p.bend:
		bend.append(float(b) + lean)
	var pts: Array = Knife.spine(hip, [0.30, 0.34, 0.26, 0.14], bend, p.get("sway", []))
	var hem := hip + Vector3(0, -0.12, -0.08)
	var h := Knife.Hide.new([hem, hip, pts[1], pts[2], pts[3], pts[4]], [Vector2(0.46, 0.42), Vector2(0.40, 0.34), Vector2(0.37, 0.28), Vector2(0.42, 0.30), Vector2(0.46, 0.30), Vector2(0.16, 0.15)], deg_to_rad(float(p.get("twist", 0.0))))
	k.skin(k.dark, h, 12, INK)
	k.rags(k.dark, h, 0.0, [[0.4, 0.24, 0.30], [1.4, 0.22, 0.38], [2.5, 0.26, 0.26], [3.4, 0.22, 0.40], [4.5, 0.26, 0.30], [5.5, 0.2, 0.34]], INK, 0.5)
	# The knife's light on the smock: over the shoulders, down his lit side, folds at the waist.
	for c: Array in [[3.6, 0.9, 4.4, -0.2, 0.07, 0.04], [1.2, 0.95, 3.4, 1.05, 0.06, -0.04], [0.6, 0.6, 1.8, 0.55, 0.05, 0.03], [2.2, -1.2, 3.6, -1.0, 0.05, 0.0], [3.9, 1.6, 4.3, 2.6, 0.06, 0.0]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, c[5], 0.04)
	var belt := []
	for i in 9:
		belt.append(h.at(1.0, TAU * i / 8.0 + 0.3, 0.03) + Vector3(0, 0.03 * sin(i * 2.1), 0))
	k.pale.tube(belt, [0.04, 0.04, 0.04, 0.04, 0.04, 0.04, 0.04, 0.04, 0.04], LINEN, 4)
	_sack(k, h, pts, p)
	_arms(k, h, p)


## The sack over his head: burlap bone-pale in its ink line, tied at the neck with cord, its
## two corners standing up off the crown; the eye-holes hacked out black and uneven, a seam
## stitched where a mouth would be; the shade under it on his right cut in black.
static func _sack(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var neck: Vector3 = pts[4]
	var f := h.turn(4.6)
	var up := (f.y * 0.6 + Vector3.UP * 0.4).normalized()
	var chin := deg_to_rad(float(p.get("chin", 0.0)) - 12.0)
	var face := (Vector3(f.z.x, 0.0, f.z.z).normalized() * cos(chin) + Vector3.UP * sin(chin)).normalized()
	if face.length_squared() < 0.5:
		face = Vector3.BACK
	var left := up.cross(face).normalized()
	var s := Knife.Hide.new([neck - up * 0.04, neck + up * 0.16 + face * 0.04, neck + up * 0.38 + face * 0.05, neck + up * 0.56], [Vector2(0.16, 0.16), Vector2(0.27, 0.25), Vector2(0.29, 0.26), Vector2(0.20, 0.17)], 0.0, 3, Callable(), face)
	k.skin(k.pale, s, 10, LINEN)
	# The corners of the sack, up off his crown like ears.
	for c: float in [-1.0, 1.0]:
		var root := s.at(2.4, PI * 0.5 * c, 0.0)
		var tip := root + up * 0.24 + left * (-c) * 0.16 - face * 0.05
		var w := face * 0.08
		k.pale.tri(root - w, root + w, tip, LINEN, s.middle(2.4))
		k.pale.tri(root + w, root - w + up * 0.04, tip, LINEN, s.middle(2.4) - face * 0.2)
	# The shade: the underside and his right of it cut away in black.
	k.gouge(s, Vector2(0.3, 1.3), Vector2(2.3, 1.8), 0.26, INK, 0.0, 0.02)
	k.gouge(s, Vector2(0.25, 2.4), Vector2(1.5, 3.8), 0.24, INK, 0.0, 0.02)
	k.gouge(s, Vector2(0.2, -0.6), Vector2(1.1, 0.5), 0.16, INK, 0.0, 0.02)
	# The weave, a few threads, on the lit side.
	for c: Array in [[1.9, -1.2, 2.2, -0.1, 0.018], [1.5, -1.4, 1.6, -0.5, 0.015], [2.6, -0.9, 2.7, 0.2, 0.016]]:
		k.gouge(s, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], INK, 0.0, 0.02)
	# The eye-holes, hacked: the left larger, ragged; the dark in them.
	var eyes := neck + up * 0.33 + face * 0.335
	for e: Array in [[-1.0, 0.085, [Vector2(-1.0, 0.1), Vector2(-0.4, 0.8), Vector2(0.6, 0.7), Vector2(1.0, -0.1), Vector2(0.3, -0.8), Vector2(-0.6, -0.6)]], [1.0, 0.10, [Vector2(-1.0, 0.3), Vector2(-0.2, 1.0), Vector2(0.9, 0.5), Vector2(1.0, -0.4), Vector2(0.0, -0.9), Vector2(-0.8, -0.5)]]]:
		var at := eyes + left * float(e[0]) * 0.10
		var size := float(e[1])
		k.plate(k.marks, e[2], Transform3D(Basis(left * size, up * size * 0.85, face), at), 0.02, INK, INK)
	k.set_meta("eye", eyes + face * 0.04)
	# The stitched seam.
	var mouth := neck + up * 0.17 + face * 0.32
	k.sliver(mouth - left * 0.10 + up * 0.01, mouth + left * 0.09 - up * 0.02, 0.022, face, INK)
	for i in 4:
		var at := mouth + left * (-0.07 + 0.05 * i) - up * 0.005 * i
		k.sliver(at + up * 0.035, at - up * 0.035, 0.012, face, INK)
	# The cord at the neck, its end hanging.
	var cord := []
	for i in 9:
		cord.append(s.at(0.25, TAU * i / 8.0, 0.02))
	k.pale.tube(cord, [0.035, 0.035, 0.035, 0.035, 0.035, 0.035, 0.035, 0.035, 0.035], LINEN, 4)
	var knot := s.at(0.25, 0.6, 0.03)
	k.pale.tube([knot, knot + Vector3(0.04, -0.18, 0.04), knot + Vector3(0.0, -0.32, 0.06)], [0.03, 0.025, 0.01], LINEN, 4)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.2)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var start: Vector3 = h.middle(4.0) + f.x * side * 0.40 + Vector3.UP * 0.02
		var elbow := Knife.joint(start, to, 0.56, 0.54, Vector3(side * 0.6, -0.5, -0.4))
		var path := [start, start.lerp(elbow, 0.5), elbow, elbow.lerp(to, 0.5), to]
		k.dark.tube(path, [0.17, 0.16, 0.15, 0.15, 0.12], INK, 7)
		k.sliver(start + Vector3(0, 0.12, 0.05), elbow + Vector3(0, 0.08, 0.06), 0.045, EYE, BONE)
		k.dark.tube([elbow.lerp(to, 0.72), elbow.lerp(to, 0.86)], [0.17, 0.16], INK, 6)
		var way := (to - elbow).normalized()
		k.hand(k.dark, to - way * 0.05, way, Vector3.UP + Vector3(0, 0, 0.3), 0.40, 0.95, INK, 0.08, side)
		k.sliver(to + Vector3(0, 0.07, 0.04) - way * 0.02, to + Vector3(0, 0.07, 0.04) + way * 0.12 + Vector3(0.04 * side, 0, 0), 0.03, EYE, BONE)
	var fist: Vector3 = p.right
	var along: Vector3 = (p.torch as Vector3).normalized()
	if p.get("stuck", false):
		# Thrown, the fork stands in the street where it fell, the fire on it out.
		fork(k, Vector3(-2.6, 0.0, 2.4) + Vector3(0.0, 1.2, 0.0), Vector3(0.25, 1.0, -0.2).normalized(), 0.0, true)
	else:
		fork(k, fist, along, float(p.get("fire", 1.0)), false)
	# The rein (or the chain) from his left fist.
	var left: Vector3 = p.left
	if p.has("held"):
		var bale_at: Vector3 = p.held
		chain(k, left, bale_at, 0.15)
		bale(k, bale_at, (bale_at - left).normalized(), 1.0, 1.2, 0.0)
	elif p.get("smear", false):
		# The bale gone off the chain's end: the arc it went in, smeared.
		var path := []
		var wide := []
		for i in 7:
			var u := i / 6.0
			path.append(left + Vector3(lerpf(-1.4, 0.0, u), lerpf(1.5, 0.1, u) + sin(u * PI) * 0.5, lerpf(-1.4, 0.8, u)))
			wide.append(0.01 + 0.22 * u * u)
		k.dark.tube(path, wide, INK, 5)
		for i in 6:
			k.sliver(path[i] + Vector3(0, 0.06, 0.08), path[i + 1] + Vector3(0, 0.05, 0.08), 0.03 + 0.04 * i / 6.0, EYE, BONE)
	elif not p.has("rider_at"):
		var bit := Vector3(0.0, 1.92, 1.95)
		k.dark.tube([left, left.lerp(bit, 0.5) + Vector3(0, -0.25, 0), bit], [0.025, 0.025, 0.025], INK, 4)


## The hayfork: a long ash shaft from his fist (`way` up it), three iron tines bent up at its
## head, their points in the enemy's ink, wadded with straw burning black (`fire` so much).
## `stuck`: stood in the street, cold.
static func fork(k: Knife, fist: Vector3, way: Vector3, fire: float, stuck: bool) -> void:
	way = way.normalized()
	var side := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.BACK).normalized()
	var up := side.cross(way).normalized()
	if up.y < 0.0:
		up = -up
	var butt := fist - way * (0.7 if not stuck else 1.2)
	var head := fist + way * (1.85 if not stuck else 0.9)
	k.dark.tube([butt, fist, head], [0.06, 0.06, 0.055], WOOD, 5)
	k.sliver(butt.lerp(head, 0.1) + up * 0.05, butt.lerp(head, 0.9) + up * 0.05, 0.025, up, BONE)
	k.dark.tube([head - side * 0.22, head, head + side * 0.22], [0.045, 0.05, 0.045], GREY, 4)
	for c: Array in [[-0.22, 0.86, -0.10], [0.0, 0.94, 0.0], [0.22, 0.82, 0.12]]:
		var root := head + side * float(c[0])
		var tip := root + way * float(c[1]) + up * 0.16 + side * float(c[2])
		var mid := root.lerp(tip, 0.5) - up * 0.08
		k.dark.tube([root, mid, tip.lerp(mid, 0.3)], [0.04, 0.035, 0.03], GREY, 4)
		k.marks.tube([tip.lerp(mid, 0.32), tip], [0.035, 0.008], TRIM, 4)
	if fire > 0.0:
		var wad := head + way * 0.26
		for c: Array in [[0.2, 0.7, -0.2], [-0.25, 0.6, 0.3], [0.05, 0.8, 0.5], [-0.1, 0.5, -0.5]]:
			var a := wad + side * float(c[0]) * 0.3
			k.dark.tri(a - way * 0.18, a + way * 0.22 + up * 0.08, a + side * float(c[2]) * 0.3 + up * float(c[1]) * 0.35, DARK, wad - up * 0.2)
		k.sliver(wad - way * 0.15 + up * 0.10, wad + way * 0.20 + up * 0.14, 0.03, up, BONE)
		flame(k, wad + up * 0.10, 0.62 * fire, -way * 0.35 + Vector3(0, 0, -0.4), fire)


## A bale of straw (`along` its length), bound twice with cord, the straw's ends cut in bone,
## burning on its top with the enemy's fire (`fire` so much), turned `spin` radians.
static func bale(k: Knife, at: Vector3, along: Vector3, size: float, fire: float, spin: float) -> void:
	along = along.normalized()
	var up := Vector3.UP.rotated(along, spin)
	var side := along.cross(up).normalized()
	up = side.cross(along).normalized()
	var turn := Basis(side, up, along)
	k.dark.box(at, Vector3(0.62, 0.52, 1.05) * size, turn, DARK)
	for c: Array in [[-0.3, 0.26, -0.48, 0.44, 0.03], [-0.08, 0.27, -0.5, 0.2, 0.025], [0.18, 0.26, -0.40, 0.48, 0.035], [0.30, 0.20, -0.30, 0.10, 0.02], [-0.32, -0.05, -0.5, 0.36, 0.025], [0.32, 0.08, -0.45, 0.40, 0.03]]:
		var face := up if absf(float(c[1])) > 0.25 else side * signf(float(c[0]))
		var a := at + turn * (Vector3(float(c[0]), float(c[1]), float(c[2])) * size)
		var b := at + turn * (Vector3(float(c[0]) * 0.9, float(c[1]), float(c[3])) * size)
		k.sliver(a + face * 0.02, b + face * 0.02, float(c[4]) * size, face, BONE)
	for z: float in [-0.26, 0.28]:
		var band := []
		for corner: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			band.append(at + turn * (Vector3(corner.x * 0.32, corner.y * 0.27, z) * size))
		k.pale.tube(band, [0.025, 0.025, 0.025, 0.025, 0.025], LINEN, 4)
	# The straw ends at its two faces, ragged.
	for e: float in [-1.0, 1.0]:
		for c: Array in [[-0.2, 0.15], [0.05, -0.1], [0.22, 0.12], [-0.1, -0.2]]:
			var root := at + turn * (Vector3(float(c[0]), float(c[1]), 0.52 * e) * size)
			k.sliver(root, root + along * e * 0.10 * size + side * 0.03, 0.03 * size, along * e, BONE)
	if fire > 0.0:
		flame(k, at + up * 0.24 * size + along * 0.05 * size, 0.62 * fire * size, Vector3(0, 0.0, -0.3), spin)


## A chain from `from` to `to`, sagging `sag`: links in old iron, one in every two turned to
## the page.
static func chain(k: Knife, start: Vector3, to: Vector3, sag: float) -> void:
	var d := start.distance_to(to)
	var n := clampi(int(d / 0.26), 3, 24)
	var last := start
	for i in range(1, n + 1):
		var u := float(i) / n
		var at := start.lerp(to, u) + Vector3.DOWN * sag * 4.0 * u * (1.0 - u) * d * 0.3
		var mid := last.lerp(at, 0.5)
		if i % 2 == 0:
			k.dark.tube([last.lerp(at, 0.1), last.lerp(at, 0.9)], [0.05, 0.05], GREY, 4)
		else:
			var across := (at - last).cross(EYE).normalized() * 0.045
			k.dark.tube([mid - across - (at - last) * 0.42, mid + across * 0.4, mid + across + (at - last) * 0.42], [0.025, 0.03, 0.025], INK, 3)
		last = at


## The bales dragged on their chains behind him, from the trace rings at his flanks.
static func _dragged(k: Knife, p: Dictionary, xf: Transform3D) -> void:
	var bales: Array = p.get("bales", [])
	for i in bales.size():
		var b: Array = bales[i]
		var at := Vector3(float(b[0]), float(b[1]), float(b[2]))
		var hook := xf * Vector3(0.40 if i % 2 == 1 else -0.40, 1.55, -1.25)
		if p.get("lie", false):
			hook = xf * Vector3(0.0, 1.30, -1.4)
		chain(k, hook, at + Vector3(0, 0.12, 0.55), 0.3)
		bale(k, at, Vector3(0.12 * (1.0 if i % 2 else -1.0), 0.0, 1.0), 1.0, 0.0 if p.get("eaten", false) else 1.0, deg_to_rad(float(b[3])))


## Dust kicked up off the street: a few round clods of it, grey, cut once each.
static func dust(k: Knife, at: Vector3, size: float) -> void:
	var face := EYE
	var side := face.cross(Vector3.UP).normalized()
	var up := side.cross(face).normalized() * -1.0
	if up.y < 0.0:
		up = -up
	for c: Array in [[0.0, 0.25, 1.0], [0.55, 0.12, 0.7], [-0.5, 0.15, 0.6], [0.2, 0.55, 0.55]]:
		var mid := at + side * float(c[0]) * size + Vector3.UP * float(c[1]) * size * 1.4 + Vector3.UP * 0.05
		var r := float(c[2]) * size * 0.45
		var ring := []
		for i in 7:
			var a := TAU * i / 7.0
			ring.append(Vector2(cos(a) * (1.0 + 0.18 * sin(a * 3.0 + c[0])), sin(a) * 0.8))
		k.plate(k.dark, ring, Transform3D(Basis(side * r, up * r, face), mid), 0.05, GREY)
		k.sliver(mid + up * r * 0.5 - side * r * 0.5 + face * 0.04, mid + up * r * 0.7 + side * r * 0.3 + face * 0.04, 0.03 + 0.02 * size, face, BONE, up * 0.04)


## The enemy's fire: black tongues with his ink up their middles and a bone heart at the root;
## never red, never orange. `wind` leans it; `size` scales it; `flick` stirs it. (vfx.gd cuts
## its ground fire from this: four arguments.)
static func flame(k: Knife, at: Vector3, size: float, wind: Vector3, flick := 0.0) -> void:
	var up := (Vector3.UP + wind).normalized()
	var side := up.cross(Vector3(EYE.x, 0.0, EYE.z).normalized()).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	for c: Array in [[0.0, 1.40, 0.24, 0.3], [-0.34, 0.92, 0.17, -0.6], [0.32, 1.08, 0.19, 0.9], [-0.1, 0.60, 0.14, 2.0]]:
		var toe := at + side * float(c[0]) * 0.5 * size
		var tip := toe + (up * float(c[1]) + side * float(c[0]) * 0.7) * size
		var bow := side * sin(float(c[3]) + flick * 3.0) * 0.16 * size
		var w := float(c[2]) * size
		k.dark.tube([toe, toe.lerp(tip, 0.3) + bow, toe.lerp(tip, 0.65) - bow * 0.6, tip + bow * 0.8], [w * 0.75, w, w * 0.6, 0.01], INK, 6)
		var lift := EYE * w * 0.85
		k.marks.tube([toe + lift, toe.lerp(tip, 0.3) + bow + lift, toe.lerp(tip, 0.62) - bow * 0.6 + lift * 0.7, toe.lerp(tip, 0.86) + bow * 0.5 + lift * 0.4], [w * 0.16, w * 0.3, w * 0.16, 0.01], TRIM, 5)
	k.marks.gem(at + up * 0.12 * size + EYE * 0.24 * size, EYE, 0.12 * size, BONE)


## The bale as it flies (the token `sheaf`, `bale`; at twice life): burning, a metre long.
static func thrown_sheaf(k: Knife) -> void:
	bale(k, Vector3.ZERO, Vector3(1.0, 0.15, 0.2), 0.9, 1.0, 0.3)


## The bale rolling (tokens `bale_roll0`..`bale_roll3`, lean 0.5, at life): turned a quarter
## further about its length (+x, the way it rolls is +z) each drawing; its fire stays up.
static func bale_roll(k: Knife, step: int) -> void:
	var spin := PI * 0.5 * step + 0.2
	bale(k, Vector3(0.0, 0.32, 0.0), Vector3(1.0, 0.0, 0.0), 1.0, 0.0, spin)
	flame(k, Vector3(0.1, 0.55, 0.0), 0.8, Vector3(0.0, 0.0, -0.5), float(step))
	flame(k, Vector3(-0.35, 0.5, 0.05), 0.5, Vector3(0.1, 0.0, -0.5), float(step) + 1.5)


## The bale burst (token `bale_burst`, lean 0.5, at life; 2.4 m across): the cords gone, the
## straw flung out in a star round where it fell, burning, the black of it at the heart.
static func bale_burst(k: Knife) -> void:
	for c: Array in [[0.0, 1.15, 0.12], [0.75, 0.95, 0.10], [1.5, 1.25, 0.13], [2.3, 0.85, 0.09], [3.0, 1.2, 0.12], [3.8, 0.9, 0.10], [4.6, 1.3, 0.12], [5.4, 1.0, 0.11]]:
		var dir := Vector3(cos(float(c[0])), 0.0, sin(float(c[0])))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var root := dir * 0.25 + Vector3.UP * 0.05
		var tip := dir * float(c[1]) + Vector3.UP * 0.02
		k.dark.tri(root - side * float(c[2]) * 2.0, root + side * float(c[2]) * 2.0, tip, DARK, Vector3.DOWN * 0.3)
		k.sliver(root + Vector3.UP * 0.05, tip.lerp(root, 0.2) + Vector3.UP * 0.04, 0.035, Vector3.UP, BONE, side * 0.05)
	k.dark.box(Vector3(0.0, 0.12, 0.0), Vector3(0.7, 0.22, 0.6), Basis(Vector3.UP, 0.4), DARK)
	k.pale.tube([Vector3(-0.5, 0.06, 0.3), Vector3(-0.1, 0.12, 0.42), Vector3(0.2, 0.05, 0.62)], [0.025, 0.025, 0.02], LINEN, 4)
	flame(k, Vector3(0.0, 0.2, 0.0), 1.0, Vector3.ZERO, 0.0)
	flame(k, Vector3(0.65, 0.05, 0.25), 0.55, Vector3(0.2, 0.0, 0.0), 1.0)
	flame(k, Vector3(-0.6, 0.05, -0.2), 0.6, Vector3(-0.2, 0.0, 0.0), 2.0)


## Half eaten (`eaten`): the horse's belly opened where he lies, the ribs bared out of it red.
static func _gnawed(k: Knife, xf: Transform3D) -> void:
	var mid := xf * Vector3(0.0, 1.62, -0.3)
	var up := xf.basis * Vector3(0.58, 0.0, 0.0)
	var along := (xf.basis * Vector3.BACK).normalized()
	var top := mid + up * 1.05
	if top.y < mid.y:
		top = mid - up * 1.05
		up = -up
	var out := (top - mid).normalized()
	var across := along.cross(out).normalized()
	var rim := [[-0.95, 0.0], [-0.6, 0.42], [-0.1, 0.36], [0.35, 0.50], [0.85, 0.30], [1.05, -0.05], [0.7, -0.40], [0.2, -0.30], [-0.3, -0.52], [-0.75, -0.32]]
	for i in rim.size():
		var a: Array = rim[i]
		var b: Array = rim[(i + 1) % rim.size()]
		k.marks.tri(top + out * 0.03, top + (along * float(a[0]) + across * float(a[1])) * 1.3 - out * 0.02, top + (along * float(b[0]) + across * float(b[1])) * 1.3 - out * 0.02, RED, mid)
	for i in 7:
		var at := top + along * (-0.75 + 0.25 * i) + out * 0.04
		var long: float = [0.55, 0.62, 0.70, 0.0, 0.66, 0.58, 0.44][i]
		if long <= 0.0:
			continue
		for s: float in [-1.0, 1.0]:
			var tip := at + across * s * long - out * 0.16
			k.pale.tube([at, at + across * s * long * 0.55 + out * 0.10, tip], [0.065, 0.055, 0.02], BONE, 4)
	for c: Array in [[1.4, 1.0], [-1.0, 1.3]]:
		var at := top + along * float(c[0]) + across * float(c[1]) * 0.6
		k.marks.gem(at, out, 0.10, RED)