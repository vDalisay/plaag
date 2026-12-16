extends RefCounted
## The street's Inquisitor, cut as his own: the bent black steeple of a hood that crooks over
## like a snuffer, the train, big bone hands, and the stole of the Church's ink down his front,
## his one badge (no cuffs of it, the hood's brim cut in bone). His cross is cut apart
## (`inq_cross`) and put in his hand every frame (`cross_at`), its face turned to the page
## whichever way he faces, so that it is a cross and not a stick; it grows as he raises it.
## Its timber is black with a bone line round it; the enemy's ink only down the edge it
## strikes with. +Z is where he faces, +X his left; the cross's shaft runs up +Y from its foot.
## Each pose is people.gd's (`People.person`'s parts); the keys are new, so the sealed fight,
## the Archangel's shades and the stage film keep people.gd's `inq_*`.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Knife := People.Knife
const Set := People.Set
const Robe := People.Robe
const Eaten := preload("res://scripts/modes/endless/church/eaten.gd")
const INK := People.INK
const BONE := People.BONE
const FOE := People.FOE
const LINEN := People.LINEN
const DARK := People.DARK
## Shaft long, and the head's size, as people.gd's staff.
const SHAFT := 2.75
const HEAD := 1.22
## Where the page is seen from, as `encounter.gd stand()` leans a figure to it.
const PAGE := Vector3(0.0, 0.41, 0.91)
const ONE := Vector3.ONE
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.97, 1.03)
const HIT := Vector3(1.09, 0.89, 1.09)
const BREATH := Vector3(1.02, 0.98, 1.02)
## Keys asked before their own are cut are drawn on these. Every key the attacks ask is cut now.
const STAND_IN := {}
## How high on the page the top of a held cross may stand, in his own heights above his feet
## (figure units): the great cross's hold went off the top of the framed view (church.md).
const ROOF := 4.6
## The page's up on the street (the camera's 62 degrees) and the cross's top above its foot.
const PAGE_UP := Vector3(0.0, 0.4695, -0.8829)
const TOP := 3.09
## How far the upright stands over the beam, in heads: short, a Latin cross.
const HEAD_OVER := 0.30
## A cross held aloft (a pose's `aslant`: the side of him, in his own frame, it leans out to)
## is not drawn smaller under ROOF but leaned out across the page from his fists, flat to it,
## as far as it must (and `tilt` at least), never further than MOST; only past that is it
## drawn smaller. Upright on the page it would stand over his head as tall as it is, and at
## its full size there is no room for that under ROOF unless its foot is on the street.
const MOST := 0.5
## Where his side passes across the line of sight the lean goes over to the page's other
## side: it eases to upright, and back out, inside this share of a turn of him.
const FADE := 0.15
## Where a cross driven into the street stands, from his feet: before his boots, its foot sunk.
const DRIVEN := Vector3(-0.04, -0.55, 1.0)

const FOLDS := [[0.04, 1.0, 1.02, 1.28, 0.15], [0.10, 2.35, 0.66, 2.1, 0.09], [0.06, 0.1, 0.80, 0.35, 0.11], [0.03, 3.5, 0.9, 3.25, 0.13], [0.03, 4.3, 1.06, 4.6, 0.16], [0.04, 5.0, 0.62, 4.98, 0.10], [0.06, 5.7, 0.9, 5.4, 0.10]]
const HIM := {"wide": 1.06, "train": 0.55, "cape": 1.06, "lean": 0.16}
const WALK := [{"step": 0.9, "lean": 0.16, "bob": 0.0}, {"step": 0.2, "lean": 0.10, "bob": 0.08}, {"step": -0.9, "lean": 0.16, "bob": 0.0}, {"step": -0.2, "lean": 0.10, "bob": 0.08}]

## right, left: the hands from the shoulders (people.gd). aim: the cross's shaft; grip: how far
## up it the right hand holds it; both: the left hand that far further up the shaft. No aim: no
## cross in his hands. book: the Ward's book in the left. aslant, tilt: held aloft (MOST).
const POSES := {
	"inq_bide": {"right": Vector3(-0.30, 0.06, 0.40), "left": Vector3(0.10, -0.36, 0.28), "aim": Vector3(-0.05, 1.0, 0.10), "grip": 1.15},
	# The cross's tell: down low, gathered across him; up to the shoulder; over the steeple,
	# both fists together, leaned out over his right shoulder (`aslant`); further, on his toes,
	# the hood thrown back, held shaking at its whole size.
	"inq_gather": {"right": Vector3(-0.06, -0.34, 0.52), "aim": Vector3(0.62, 0.42, -0.66), "both": 0.42, "grip": 1.0, "kneel": 0.34, "lean": 0.60, "bob": -0.10, "step": 0.5, "bend": Vector3(0.0, -0.12, 0.32), "droop": 1.25, "nod": 0.1},
	"inq_lift": {"right": Vector3(-0.16, 0.46, 0.22), "aim": Vector3(-0.24, 1.0, -0.22), "both": 0.46, "grip": 0.92, "lean": -0.06, "bob": 0.04, "bend": Vector3(0.0, 0.0, -0.12), "droop": 0.6},
	"inq_high": {"right": Vector3(-0.02, 0.92, 0.02), "aim": Vector3(-0.5, 1.0, -0.5), "aslant": Vector3(-1.0, 0.0, -1.0), "tilt": 0.3, "both": 0.12, "grip": 0.76, "lean": -0.32, "bob": 0.12, "step": -0.4, "bend": Vector3(0.0, 0.05, -0.40), "droop": 0.3, "nod": 0.7},
	"inq_hold": {"right": Vector3(0.04, 1.00, -0.12), "aim": Vector3(-0.5, 1.0, -0.5), "aslant": Vector3(-1.0, 0.0, -1.0), "tilt": 0.45, "both": 0.12, "grip": 0.70, "lean": -0.46, "bob": 0.17, "step": -0.6, "wide": 1.10, "bend": Vector3(0.0, 0.06, -0.56), "droop": 0.2, "nod": 0.8},
	# Struck: lunged into it, the head of the cross slammed into the street before him; past
	# it, on one knee; up; planted; and leaning on it, his hood hung.
	"inq_brand": {"right": Vector3(0.0, -0.04, 0.82), "aim": Vector3(0.0, -0.22, 1.0), "both": 0.40, "grip": 0.86, "lean": 0.80, "step": 1.0, "bob": -0.12, "kneel": 0.16, "bend": Vector3(0.0, -0.16, 0.56), "droop": 0.6, "nod": 0.2},
	"inq_brand_past": {"right": Vector3(0.0, -0.30, 0.78), "aim": Vector3(0.0, -0.46, 1.0), "both": 0.40, "grip": 0.86, "lean": 1.00, "step": 1.0, "bob": -0.18, "kneel": 0.38, "bend": Vector3(0.05, -0.26, 0.66), "droop": 0.95, "nod": 0.0},
	"inq_rise": {"right": Vector3(-0.06, 0.06, 0.64), "aim": Vector3(-0.05, 0.48, 1.0), "both": 0.40, "grip": 0.95, "lean": 0.48, "step": 0.7, "bob": -0.04, "bend": Vector3(0.0, -0.06, 0.30), "droop": 0.7},
	"inq_planted": {"right": Vector3(0.20, 0.12, 0.56), "aim": Vector3(0.0, 1.0, 0.08), "both": 0.26, "grip": 1.36, "lean": 0.22, "step": 0.3, "droop": 0.8},
	"inq_lean": {"right": Vector3(0.22, 0.02, 0.54), "aim": Vector3(0.0, 1.0, 0.18), "both": 0.18, "grip": 1.50, "lean": 0.54, "kneel": 0.14, "bob": -0.06, "bend": Vector3(0.0, -0.20, 0.30), "droop": 1.25, "nod": 0.1},
	# The chain: coiled in his left fist, low behind him; whirled over his hood; wound back as
	# the aim locks, held shaking; flung at the Lead Rat, the cross swung back in his right.
	"inq_coil": {"right": Vector3(-0.42, -0.05, 0.12), "aim": Vector3(-0.45, 1.0, -0.18), "grip": 1.15, "left": Vector3(0.46, -0.26, -0.32), "lean": 0.42, "kneel": 0.22, "side": 0.10, "bob": -0.06, "droop": 0.9},
	"inq_whirl0": {"right": Vector3(-0.42, -0.05, 0.16), "aim": Vector3(-0.45, 1.0, -0.14), "grip": 1.10, "left": Vector3(0.26, 0.86, 0.22), "lean": -0.10, "side": 0.14, "bob": 0.05, "droop": 0.4, "nod": 0.6},
	"inq_whirl1": {"right": Vector3(-0.42, -0.07, 0.14), "aim": Vector3(-0.47, 1.0, -0.16), "grip": 1.10, "left": Vector3(-0.04, 0.92, -0.12), "lean": -0.16, "side": 0.06, "bob": 0.08, "droop": 0.4, "nod": 0.6},
	"inq_wound": {"right": Vector3(-0.46, -0.10, 0.06), "aim": Vector3(-0.50, 1.0, -0.30), "grip": 1.10, "left": Vector3(0.52, 0.56, -0.62), "lean": -0.34, "side": 0.22, "step": -0.7, "bob": 0.04, "bend": Vector3(0.10, 0.0, -0.36), "droop": 0.3, "turn": -0.2},
	"inq_fling": {"right": Vector3(-0.48, -0.12, -0.22), "aim": Vector3(-0.55, 1.0, -0.55), "grip": 1.05, "left": Vector3(-0.10, 0.16, 1.02), "lean": 0.68, "step": 1.0, "bob": -0.05, "bend": Vector3(-0.10, -0.12, 0.36), "droop": 0.6},
	"inq_fling_past": {"right": Vector3(-0.50, -0.16, -0.26), "aim": Vector3(-0.62, 1.0, -0.50), "grip": 1.05, "left": Vector3(-0.26, -0.22, 0.96), "lean": 0.90, "step": 1.0, "kneel": 0.26, "side": -0.12, "bob": -0.10, "bend": Vector3(-0.12, -0.18, 0.46), "droop": 0.9},
	# Missed: the weight of it has turned him round, looking back along it.
	"inq_turned": {"right": Vector3(-0.40, 0.00, 0.30), "aim": Vector3(-0.30, 1.0, 0.20), "grip": 1.10, "left": Vector3(-0.62, 0.10, 0.30), "lean": 0.22, "side": -0.30, "step": -0.5, "bend": Vector3(-0.30, 0.0, 0.10), "droop": 0.7, "turn": -0.6},
	# The haul, both fists on the chain: heaved back, heels in; reaching on for a new grip.
	"inq_heave": {"right": Vector3(0.10, -0.12, 0.30), "left": Vector3(-0.12, -0.04, 0.55), "lean": -0.64, "step": 0.9, "bob": -0.14, "kneel": 0.16, "bend": Vector3(0.0, -0.10, -0.42), "droop": 0.5},
	"inq_reach": {"right": Vector3(0.14, -0.06, 0.74), "left": Vector3(-0.12, 0.04, 0.48), "lean": 0.24, "step": 0.8, "droop": 0.6},
	# The pyre takes: both arms flung up.
	"inq_hail": {"right": Vector3(-0.44, 0.84, 0.20), "left": Vector3(0.44, 0.86, 0.14), "lean": -0.34, "bob": 0.12, "bend": Vector3(0.0, 0.05, -0.42), "droop": 0.2, "nod": 0.8},
	# The chain snapped: thrown back, then on his knees (open).
	"inq_thrown": {"right": Vector3(-0.60, 0.40, -0.20), "left": Vector3(0.58, 0.50, 0.0), "lean": -0.58, "side": 0.24, "step": -0.9, "bend": Vector3(0.35, -0.10, -0.50), "droop": 0.2},
	"inq_knees0": {"right": Vector3(-0.34, -0.50, 0.50), "left": Vector3(0.30, -0.54, 0.46), "kneel": 1.0, "lean": 0.72, "bend": Vector3(-0.12, -0.30, 0.18), "droop": 1.5},
	"inq_knees1": {"right": Vector3(-0.28, -0.50, 0.52), "left": Vector3(0.05, 0.10, 0.56), "kneel": 1.0, "lean": 0.60, "side": -0.12, "bend": Vector3(0.16, -0.24, 0.12), "droop": 1.4},
	# The great cross burns: on his knees at it, both hands high on the shaft.
	"inq_vigil": {"right": Vector3(0.18, 0.24, 0.52), "aim": Vector3(0.0, 1.0, 0.12), "both": 0.24, "grip": 1.56, "kneel": 0.85, "lean": 0.36, "bend": Vector3(0.0, -0.20, 0.26), "droop": 1.1, "nod": 0.1},
	# His Ward: the book; drawn up behind the planted cross; spent, hanging off it.
	"inq_book0": {"book": true, "right": Vector3(0.0, 0.50, 0.22), "left": Vector3(-0.20, -0.10, 0.46), "lean": 0.10},
	"inq_book1": {"book": true, "right": Vector3(-0.20, 0.66, 0.06), "left": Vector3(-0.20, -0.08, 0.46), "lean": -0.10, "bend": Vector3(0.0, 0.0, -0.15)},
	"inq_warded0": {"right": Vector3(0.30, 0.16, 0.46), "aim": Vector3(0.0, 1.0, 0.04), "both": 0.06, "grip": 1.45, "lean": 0.22, "wide": 1.16, "droop": 0.8},
	"inq_warded1": {"right": Vector3(0.30, 0.22, 0.46), "aim": Vector3(0.0, 1.0, 0.04), "both": 0.06, "grip": 1.45, "lean": 0.10, "wide": 1.16, "bob": 0.05, "bend": Vector3(0.0, 0.06, -0.06), "droop": 0.8},
	"inq_spent0": {"right": Vector3(-0.44, -0.09, 0.43), "left": Vector3(0.24, -0.58, 0.46), "aim": Vector3(-0.86, 0.16, 0.54), "grip": 1.18, "kneel": 0.9, "lean": 0.66, "side": -0.20, "bend": Vector3(-0.20, -0.34, 0.10), "droop": 1.7},
	"inq_spent1": {"right": Vector3(-0.44, -0.10, 0.43), "left": Vector3(0.24, -0.60, 0.46), "aim": Vector3(-0.86, 0.22, 0.54), "grip": 1.18, "kneel": 0.9, "lean": 0.74, "side": -0.25, "bend": Vector3(-0.20, -0.38, 0.10), "droop": 1.7},
	# Struck down: thrown back, the cross flung; on his knees; bowed to the street; on his face.
	"inq_reel": {"right": Vector3(-0.56, 0.56, -0.10), "left": Vector3(0.56, 0.62, 0.04), "lean": -0.66, "step": -0.9, "side": -0.20, "bob": 0.08, "bend": Vector3(0.30, -0.10, -0.50), "droop": 0.3},
	"inq_collapse": {"right": Vector3(-0.26, -0.62, 0.62), "left": Vector3(0.26, -0.62, 0.66), "kneel": 1.0, "lean": 1.05, "bob": -0.10, "bend": Vector3(0.0, -0.35, 0.30), "droop": 1.8},
	"inq_fallen": {"right": Vector3(-0.30, -0.74, 0.92), "left": Vector3(0.32, -0.78, 0.96), "kneel": 1.0, "lean": 1.36, "bob": -0.26, "bend": Vector3(0.20, -0.40, 0.20), "droop": 2.0},
	# Half eaten (beta 4): as he fell, his back opened on the red and his left arm gnawed to the bone.
	"inq_half_eaten": {"right": Vector3(-0.30, -0.74, 0.92), "left": Vector3(0.32, -0.78, 0.96), "kneel": 1.0, "lean": 1.36, "bob": -0.26, "bend": Vector3(0.20, -0.40, 0.20), "droop": 2.0, "eaten": true},
	# The Brand: the cross stood upright before him, both fists low on the shaft, crouched to
	# lift it; hoisted to his chin; heaved up over the steeple foot first, both fists together on
	# its foot, leaned out over his shoulder (`aslant`), on his toes, held shaking.
	"inq_drive0": {"right": Vector3(-0.02, -0.36, 0.52), "aim": Vector3(0.0, 1.0, 0.06), "both": 0.30, "grip": 0.40, "kneel": 0.34, "lean": 0.62, "bob": -0.12, "step": 0.5, "wide": 1.10, "bend": Vector3(0.0, -0.14, 0.34), "droop": 1.3, "nod": 0.0},
	"inq_drive1": {"right": Vector3(-0.02, 0.44, 0.40), "aim": Vector3(0.0, 1.0, 0.0), "aslant": Vector3(-1.0, 0.0, -1.0), "both": 0.30, "grip": 0.36, "lean": -0.10, "bob": 0.06, "step": -0.2, "bend": Vector3(0.0, 0.02, -0.24), "droop": 0.6, "nod": 0.5},
	"inq_drive_hold": {"right": Vector3(0.02, 1.04, 0.26), "aim": Vector3(-0.5, 1.0, -0.5), "aslant": Vector3(-1.0, 0.0, -1.0), "tilt": 0.3, "both": 0.12, "grip": 0.30, "lean": -0.44, "bob": 0.20, "step": -0.6, "wide": 1.12, "bend": Vector3(0.0, 0.06, -0.56), "droop": 0.15, "nod": 0.9},
	# Driven: its foot rammed into the street before his boots (DRIVEN), crouched over it, the
	# hood whipped down along the shaft; past it, down on one knee hugging it; up off the knee;
	# leaning his weight on it, the hood hung (the cost).
	"inq_driven": {"right": Vector3(0.31, -0.30, 0.29), "foot": DRIVEN, "both": 0.34, "kneel": 0.40, "lean": 0.74, "bob": -0.16, "step": 0.7, "wide": 1.12, "bend": Vector3(0.0, -0.34, 0.70), "droop": 1.6, "nod": 0.0},
	"inq_driven_past": {"right": Vector3(0.27, -0.24, 0.18), "foot": DRIVEN, "both": 0.30, "kneel": 0.74, "lean": 0.86, "bob": -0.22, "step": 0.8, "wide": 1.14, "side": 0.06, "bend": Vector3(0.06, -0.38, 0.62), "droop": 1.8, "nod": 0.0},
	"inq_driven_rise": {"right": Vector3(0.29, -0.13, 0.44), "foot": DRIVEN, "both": 0.30, "kneel": 0.30, "lean": 0.50, "bob": -0.06, "step": 0.6, "bend": Vector3(0.0, -0.18, 0.40), "droop": 1.1, "nod": 0.1},
	"inq_driven_lean": {"right": Vector3(0.29, -0.02, 0.49), "foot": DRIVEN, "both": 0.16, "kneel": 0.14, "lean": 0.46, "bob": -0.04, "step": 0.4, "bend": Vector3(0.10, -0.22, 0.30), "droop": 1.4, "nod": 0.1},
	# The Sentence: the book open on his left hand, the cross held up in his right, his hood bowed
	# to the page; a leaf turned with each cross marked; the book thrust out at the Lead Rat and the
	# cross high, held; slammed shut, flung down at the street; held to his chest after.
	"inq_read0": {"tome": "open", "right": Vector3(-0.42, 0.74, 0.14), "aim": Vector3(-0.10, 1.0, 0.02), "grip": 0.95, "left": Vector3(0.04, 0.02, 0.50), "lean": 0.30, "step": 0.3, "bend": Vector3(0.0, -0.12, 0.30), "droop": 1.1, "nod": 0.2},
	"inq_read1": {"tome": "turn", "right": Vector3(-0.42, 0.78, 0.12), "aim": Vector3(-0.12, 1.0, 0.0), "grip": 0.95, "left": Vector3(0.06, 0.06, 0.48), "lean": 0.24, "step": 0.3, "bob": 0.03, "bend": Vector3(0.05, -0.10, 0.26), "droop": 1.0, "nod": 0.25},
	"inq_read_hold": {"tome": "open", "right": Vector3(-0.30, 1.06, 0.04), "aim": Vector3(-0.06, 1.0, -0.12), "aslant": Vector3(-1.0, 0.0, -1.0), "grip": 0.85, "left": Vector3(0.04, 0.20, 0.84), "lean": 0.12, "step": 0.8, "bob": 0.10, "wide": 1.10, "bend": Vector3(0.0, 0.02, -0.10), "droop": 0.5, "nod": 0.7},
	"inq_sentence": {"tome": "shut", "right": Vector3(-0.34, 0.94, 0.22), "aim": Vector3(-0.08, 1.0, 0.30), "grip": 0.85, "left": Vector3(0.10, -0.28, 0.86), "lean": 0.78, "step": 1.0, "kneel": 0.14, "bob": -0.10, "wide": 1.12, "bend": Vector3(0.0, -0.26, 0.64), "droop": 1.5, "nod": 0.0},
	"inq_clasp": {"tome": "chest", "right": Vector3(-0.34, 0.04, 0.40), "aim": Vector3(-0.08, 1.0, 0.10), "grip": 1.30, "left": Vector3(-0.30, 0.06, 0.32), "lean": 0.30, "bob": -0.02, "bend": Vector3(0.0, -0.14, 0.24), "droop": 1.2, "nod": 0.1},
}


## Every pose, its hands and cross worked out (`both`), on his base.
static func pose(key: String) -> Dictionary:
	var p: Dictionary
	if key.begins_with("inq_go"):
		var k := int(key.right(1))
		p = HIM.duplicate()
		p.merge(WALK[k], true)
		p.merge({"right": Vector3(-0.26, 0.04, 0.42), "aim": Vector3(-0.10, 1.0, 0.02 if k % 2 else 0.26), "grip": 1.15, "left": Vector3(-0.10, -0.36, 0.34), "lean": 0.30 if k % 2 == 0 else 0.22, "bend": Vector3(0.0, 0.0, 0.10 if k % 2 == 0 else -0.04)}, true)
	else:
		p = HIM.duplicate()
		p.merge(POSES.get(STAND_IN.get(key, key), POSES["inq_bide"]), true)
	if p.has("foot"):
		# Driven in: the shaft runs from where it stands up through his right fist.
		p["aim"] = (hand(p, -1.0) - (p["foot"] as Vector3)).normalized()
		p["grip"] = 0.0
	if p.has("both"):
		var aim: Vector3 = (p["aim"] as Vector3).normalized()
		p["left"] = (p["right"] as Vector3) + (aim * float(p["both"]) - Vector3(0.66 * float(p["wide"]), 0.0, 0.0)) / 1.08
	return p


static func keys() -> Array:
	var out := ["inq_go0", "inq_go1", "inq_go2", "inq_go3"]
	out.append_array(POSES.keys())
	return out


## key -> what to cut.
static func list() -> Dictionary:
	var sets := {}
	for key: String in keys():
		sets[key] = figure(pose(key))
	var c := Set.new()
	cross(c)
	sets["inq_cross"] = c
	for how: String in ["open", "turn", "shut"]:
		var b := Set.new()
		book(b, how)
		sets[TOMES[how]] = b
	for f in STAKE_FIRE.size() + 1:
		var s := Set.new()
		stake(s, f)
		sets["inq_stake%d" % f] = s
	return sets


static func slots(key: String, otherwise: int) -> int:
	if key == "inq_cross":
		return 3
	if key.begins_with("inq_stake"):
		return 10
	return 2 if key in POSES or key.begins_with("inq_go") or key.begins_with("inq_tome_") else otherwise


## The hand `f` (1 his left, -1 his right) of a pose, from his feet (people.gd's `person`).
static func hand(p: Dictionary, f: float) -> Vector3:
	var robe := Robe.new(p)
	var from := robe.middle(1.36) + Vector3(f * 0.33 * robe.wide, 0.02, 0.02)
	return from + (p.get("left" if f > 0.0 else "right", Vector3(-0.14 * f, -0.36, 0.34)) as Vector3) * 1.08


## Where his cross is in `key` drawn at `xf` (his `stand()`), `grown` times its size, turned to
## the page: the transform of `inq_cross`, or none when it is not in his hands.
static func cross_at(key: String, xf: Transform3D, size: float, grown: float) -> Variant:
	var p := pose(key)
	if not p.has("aim"):
		return null
	var aim: Vector3 = (p["aim"] as Vector3).normalized()
	var grip := hand(p, -1.0)
	var foot := xf * (grip - aim * float(p["grip"]) * grown)
	if p.has("foot"):
		foot = xf * (p["foot"] as Vector3)
	var up := (xf.basis * aim).normalized()
	var big := size * grown
	if p.has("aslant"):
		var fist := xf * grip
		up = _aslant(p, xf, fist, size, grown)
		foot = fist - up * (xf.basis * aim).length() * float(p["grip"]) * grown
	# Kept on the page: a cross whose top would stand higher than ROOF of his heights above his
	# feet is drawn smaller about its foot, so that it stays in his fists.
	var rise := up.dot(PAGE_UP)
	var over := (foot + up * TOP * big - xf.origin).dot(PAGE_UP) - ROOF * size
	if over > 0.0 and rise > 0.05 and not p.has("foot"):
		big = maxf(big * 0.6, big - over / (TOP * rise))
	var face := PAGE - up * up.dot(PAGE)
	if face.length() < 0.25:
		face = Vector3.UP - up * up.y
	face = face.normalized()
	return Transform3D(Basis(up.cross(face), up, face) * Basis.from_scale(Vector3.ONE * big), foot)


## The way up a held-aloft cross stands (`aslant`): upright on the page, leaned out across it
## to the side of him his pose names, just so far that its top keeps under ROOF.
static func _aslant(p: Dictionary, xf: Transform3D, fist: Vector3, size: float, grown: float) -> Vector3:
	var stood := (xf.basis * Vector3.UP).normalized()
	var to := xf.basis * (p["aslant"] as Vector3)
	var side := clampf(to.x / maxf(FADE * to.length(), 0.001), -1.0, 1.0)
	var room := ROOF * size - (fist - xf.origin).dot(PAGE_UP)
	var tall := size * grown * (TOP - float(p["grip"])) * stood.dot(PAGE_UP)
	var lean := MOST
	if room >= tall:
		lean = 0.0
	elif room > 0.0:
		lean = minf(acos(room / tall), MOST)
	lean = maxf(lean, float(p.get("tilt", 0.0))) * absf(side)
	return (stood * cos(lean) + Vector3.RIGHT * signf(side) * sin(lean)).normalized()


static func figure(pose: Dictionary) -> Set:
	var s := Set.new()
	var robe := Robe.new(pose)
	People._cloth(s, robe, INK)
	People._mantle(s, robe, DARK, pose.get("cape", 1.06), 0.10)
	for c: Array in FOLDS:
		Knife.fold(s.trim, robe, c[0], c[1], c[2], c[3], c[4], BONE)
	for c: Array in People.CAPE:
		Knife.fold(s.trim, robe, c[0], c[1], c[2], c[3], c[4], BONE, 0.11)
	lit(s, robe, pose.get("cape", 1.06))
	for f: float in [-1.0, 1.0]:
		var ahead := 0.20 + robe.step * f * 0.30
		if robe.kneel > 0.5:
			ahead = -0.62
		if ahead > 0.1 or robe.kneel > 0.5:
			var foot := Vector3(f * 0.20 * robe.wide, 0.07, ahead + 0.16)
			s.pale.tube([foot - Vector3(0, 0, 0.16), foot + Vector3(f * 0.02, 0.02, 0.10), foot + Vector3(f * 0.05, -0.02, 0.28)], [0.07, 0.10, 0.05], LINEN, 6)
	var neck := robe.middle(1.5) + Vector3(0, 0.02, 0.03)
	var head := neck + Vector3(robe.side * 0.10, 0.17, 0.12 + robe.lean * 0.16)
	steeple(s, neck, head, pose)
	People._stole(s, robe)
	var hands := {}
	for f: float in [-1.0, 1.0]:
		var from := robe.middle(1.36) + Vector3(f * 0.33 * robe.wide, 0.02, 0.02)
		hands[f] = hand(pose, f)
		if f > 0.0 and pose.get("eaten", false):
			# Gnawed to the bone: the arm bones and the hand's, the sleeve's rag at the shoulder.
			var elbow := from.lerp(hands[f], 0.5) + Vector3(f * 0.06, -0.05, 0.0)
			Eaten.bone(s, from.lerp(elbow, 0.2), elbow, 0.035)
			Eaten.bone(s, elbow, hands[f], 0.03)
			for k in 3:
				s.pale.tube([hands[f], hands[f] + Vector3(f * 0.03 * (k - 1), -0.02, 0.10 + 0.02 * k)], [0.016, 0.01], BONE, 4)
			s.dark.tube([from, from.lerp(elbow, 0.22) + Vector3(0, -0.06, 0)], [0.13, 0.02], INK, 6)
			continue
		# His sleeves are black to the hand: the bone edge of the cuff, no ink.
		People._sleeve(s, from, hands[f], Vector3(f * 0.14, -0.12, -0.04), INK, false)
	if pose.get("book", false):
		People._prop(s, {"prop": "book"}, hands)
	if pose.get("eaten", false):
		# His back, which is uppermost as he lies, opened from the shoulders to the girdle;
		# a bone of him dragged out beside him.
		var along := robe.middle(1.42) - robe.middle(0.86)
		Eaten.wound(s, robe.skin(1.14, -PI * 0.5, 0.03), robe.out(1.14, -PI * 0.5), along, 0.92, 0.78, 5)
		Eaten.wound(s, robe.skin(0.72, -PI * 0.62, 0.03), robe.out(0.72, -PI * 0.62), along, 0.46, 0.40, 2)
		Eaten.bone(s, Vector3(-0.62, 0.05, 0.38), Vector3(-0.98, 0.05, 0.02), 0.045)
	return s


## His own light (beta 4: the Church's five lit from within, as the Cherub and the Archangel are):
## one great plane of bone down the front of his robe on his left, broad under the mantle and
## narrowing to the hem, where it ends torn into five tongues of unequal length; three black folds
## cut back into it; and the front of the mantle lit over his breast. Its edges stay inside the
## black, so that he is still one black shape. In `s.trim` (no line), just off the cloth.
## [round the robe (PI/2 his front), its half width, how low the tongue runs] for each tongue.
const LIGHT := [[1.02, 0.14, 0.34], [1.24, 0.12, 0.14], [1.44, 0.12, 0.46], [1.64, 0.11, 0.22], [1.84, 0.10, 0.60]]
const LIGHT_FOLDS := [[1.00, 1.10, 0.36, 1.22, 0.075], [0.86, 1.58, 0.30, 1.50, 0.06], [0.98, 1.92, 0.62, 1.86, 0.055]]


static func lit(s: Set, robe: Robe, cape: float) -> void:
	var top := cape - 0.02
	for tongue: Array in LIGHT:
		var mid: float = tongue[0]
		var half: float = tongue[1]
		var low: float = tongue[2]
		var last := []
		for i in 7:
			var t := i / 6.0
			var h := lerpf(top, low, t)
			# Broad under the mantle, narrowing; each tongue's own point at its foot.
			var w := half * (1.0 - 0.45 * t) * (1.0 if i < 6 else 0.15)
			var row := [robe.skin(h, mid - w, 0.03), robe.skin(h, mid + w, 0.03)]
			if i:
				s.trim.quad(last[0], row[0], row[1], last[1], BONE, robe.middle(h))
			last = row
	for c: Array in LIGHT_FOLDS:
		Knife.fold(s.trim, robe, c[0], c[1], c[2], c[3], c[4], INK, 0.045)
	# The mantle's front over his breast, lit to its dags.
	var rows := []
	for i in 4:
		var h := lerpf(1.50, cape + 0.04, i / 3.0)
		var row := []
		for k in 6:
			row.append(robe.skin(h, lerpf(0.86, 1.92, k / 5.0), 0.135))
		rows.append(row)
	for i in 3:
		for k in 5:
			s.trim.quad(rows[i][k], rows[i + 1][k], rows[i + 1][k + 1], rows[i][k + 1], BONE, robe.middle(1.3))
	Knife.fold(s.trim, robe, 1.46, 1.30, cape + 0.06, 1.22, 0.06, INK, 0.15)


## The Sentence's book, cut apart like the cross and held up on his left hand turned to the page
## (`book_at`), so that it reads whichever way he faces. +Z is to the page, +Y up it, +X across.
## "open": its leaves spread, the sentence cut across them in ink; "turn": a leaf lifted off the
## left board and over; "shut": slammed, a black block, its pages' edges a bone band, a crude
## cross cut through its cover.
const TOMES := {"open": "inq_tome_open", "turn": "inq_tome_turn", "shut": "inq_tome_shut", "chest": "inq_tome_shut"}
## How each pose holds it: turned in the page (radians) and how far before his fist.
const TILT := {"open": 0.10, "turn": 0.10, "shut": -0.55, "chest": 0.06}


static func book(s: Set, how: String) -> void:
	var n := Vector3.BACK
	var a := Vector3.UP
	var w := Vector3.RIGHT
	if how in ["open", "turn"]:
		for f: float in [-1.0, 1.0]:
			var r := w * f
			# The board, black and a little wider than its leaf, falling away at the outer edge.
			for d: float in [-1.0, 1.0]:
				s.dark.quad(-a * 0.33, a * 0.33, a * 0.35 + r * 0.56 - n * 0.10, -a * 0.35 + r * 0.56 - n * 0.10, INK, -n * d)
			# The leaf, bowed up from the gutter, the sentence across it in ink.
			var g := n * 0.04
			var m := g + r * 0.22 + n * 0.04
			var e := g + r * 0.48 - n * 0.06
			if how == "turn" and f > 0.0:
				# The right leaf lies under the turning one: only its outer half shows.
				m = g + r * 0.24 + n * 0.02
			s.trim.quad(g - a * 0.29, g + a * 0.29, m + a * 0.29, m - a * 0.29, BONE, -n)
			s.trim.quad(m - a * 0.29, m + a * 0.29, e + a * 0.27, e - a * 0.27, BONE, -n)
			if how == "turn" and f < 0.0:
				continue
			for k in 5:
				var along := -0.21 + 0.105 * k
				var long: float = [0.38, 0.30, 0.40, 0.24, 0.34][(k + (2 if f > 0.0 else 0)) % 5]
				var lift := n * (0.09 - 0.13 * long)
				Knife.nick(s.trim, g + r * 0.06 + a * along + n * 0.05, g + r * (0.06 + long) + a * (along + 0.012) + lift, n, 0.055, INK)
		# The gutter, a black crease down the middle.
		Knife.nick(s.trim, -a * 0.30 + n * 0.09, a * 0.31 + n * 0.09, n, 0.05, INK)
		if how == "turn":
			# The leaf in the air: up off the left board, curling over the right, its edge black.
			var path := [n * 0.06, -w * 0.04 + n * 0.30, w * 0.16 + n * 0.40, w * 0.38 + n * 0.30]
			var last := []
			for i in path.size():
				var bow := a * (0.02 * i)
				var row: Array = [(path[i] as Vector3) - a * 0.28 + bow, (path[i] as Vector3) + a * 0.28 + bow]
				if i:
					s.pale.quad(last[0], last[1], row[1], row[0], BONE, -n * 2.0)
					s.pale.quad(last[0], row[0], row[1], last[1], BONE, n * 4.0)
				last = row
			Knife.nick(s.trim, w * 0.30 + n * 0.37 - a * 0.20, w * 0.33 + n * 0.36 + a * 0.18, n, 0.04, INK)
			Knife.nick(s.trim, w * 0.45 - a * 0.25 + n * 0.06, w * 0.47 + a * 0.24 + n * 0.06, n, 0.06, INK)
		return
	# Shut.
	s.dark.box(Vector3.ZERO, Vector3(0.56, 0.68, 0.20), Basis.IDENTITY, INK)
	for edge: Array in [[w, a, 0.28, 0.34], [a, w, 0.34, 0.28], [-a, w, 0.34, 0.28]]:
		var out: Vector3 = edge[0]
		var side: Vector3 = edge[1]
		var mid: Vector3 = out * (float(edge[2]) + 0.006)
		var half: float = edge[3] - 0.035
		s.trim.quad(mid - side * half - n * 0.055, mid + side * half - n * 0.055, mid + side * half + n * 0.055, mid - side * half + n * 0.055, BONE, Vector3.ZERO)
	# The page band seen down its face: a bone line just inside the fore-edge.
	Knife.nick(s.trim, w * 0.24 - a * 0.27 + n * 0.105, w * 0.25 + a * 0.29 + n * 0.105, n, 0.035, BONE)
	var cover := n * 0.105
	Knife.nick(s.trim, cover - a * 0.24 - w * 0.03, cover + a * 0.25 - w * 0.05, n, 0.08, BONE)
	Knife.nick(s.trim, cover + a * 0.09 - w * 0.19, cover + a * 0.06 + w * 0.14, n, 0.07, BONE)


## The book in `key` drawn at `xf` (his `stand()`), `size` his: [key of the book, its transform],
## or [] when he has none. It is held on his left fist, a little before it, flat to the page.
static func book_at(key: String, xf: Transform3D, size: float) -> Array:
	var p := pose(key)
	if not p.has("tome"):
		return []
	var how: String = p["tome"]
	var face := Vector3(0.0, 0.8829, 0.4695)
	var turn := Basis(Vector3.RIGHT, PAGE_UP, face) * Basis(Vector3.BACK, float(TILT[how]))
	var at := xf * hand(p, 1.0) + face * 0.30 * size + turn * Vector3(0.0, 0.18, 0.0) * size
	return [TOMES[how], Transform3D(turn * Basis.from_scale(Vector3.ONE * size), at)]


## His hood: a steeple of black cloth that crooks over to one side like a snuffer, clear of the
## face (people.gd's `_hook`), its edge cut in bone, not the Church's ink.
static func steeple(s: Set, neck: Vector3, head: Vector3, pose: Dictionary) -> void:
	var bend: Vector3 = pose.get("bend", Vector3.ZERO)
	var nods: float = pose.get("droop", 1.0)
	var path := [neck + Vector3(0, -0.10, 0.02), head + Vector3(0, -0.02, -0.01), head + Vector3(0, 0.28, -0.05), head + Vector3(0.0, 0.60, -0.10) + bend * 0.3, head + Vector3(0.05, 0.92, -0.14) + bend * 0.6,
		head + Vector3(0.22, 1.12, -0.15) + bend * 0.8, head + Vector3(0.48, 1.08 - 0.10 * nods, -0.13) + bend * 0.95, head + Vector3(0.66, 0.92 - 0.26 * nods, -0.08) + bend, head + Vector3(0.70, 0.74 - 0.34 * nods, -0.04) + bend]
	var fallen := nods >= 1.4
	for i in range(4, path.size()):
		var along := (i - 3) / 5.0
		path[i] += Vector3(0.35 if fallen else 0.22, -0.34 if fallen else 0.16, 0.18 if fallen else -0.03) * along
	var widths := [0.40, 0.34, 0.30, 0.27, 0.23, 0.19, 0.13, 0.082, 0.015]
	s.dark.tube(path, widths, INK, 12)
	var ridge := []
	var outs := []
	for i in range(1, 8):
		var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
		var away := (Vector3.BACK.cross(along) + Vector3.BACK * 0.8).normalized()
		away = (away - along * away.dot(along)).normalized()
		ridge.append(path[i] + away * float(widths[i]) + Vector3(-0.02, 0, 0))
		outs.append(away)
	Knife.sliver(s.trim, ridge, outs, 0.19 if fallen else 0.26, BONE)
	Knife.nick(s.trim, head + Vector3(-0.24, 0.14, 0.14), head + Vector3(-0.17, 0.70, 0.06) + bend * 0.3, Vector3(-0.85, 0.1, 0.5).normalized(), 0.10, BONE)
	Knife.nick(s.trim, head + Vector3(0.28, 0.10, 0.10), head + Vector3(0.23, 0.46, 0.04) + bend * 0.3, Vector3(0.9, 0.1, 0.4).normalized(), 0.06, BONE)
	for f: float in [-1.0, 1.0]:
		var c := head + Vector3(f * 0.15, 0.10 + 0.02 * f, 0.29)
		Knife.nick(s.trim, c + Vector3(-f * 0.11, -0.07, 0.05), c + Vector3(f * 0.13, 0.07, -0.03), Vector3(f * 0.25, 0.35, 1.0).normalized(), 0.18 + 0.02 * f, BONE)
	# His collar: a stiff bone crescent, broken at one side.
	var c := neck + Vector3(0, -0.06, 0.0)
	for k in 6:
		var a := lerpf(-0.25, PI + 0.25, k / 6.0) + PI
		var b := lerpf(-0.25, PI + 0.25, (k + 1) / 6.0) + PI
		var r1: float = [0.50, 0.64, 0.70, 0.72, 0.66, 0.54][k]
		var r2: float = [0.64, 0.70, 0.72, 0.66, 0.54, 0.46][k]
		s.trim.quad(c + Vector3(cos(a) * 0.43, 0, sin(a) * 0.43), c + Vector3(cos(b) * 0.43, 0, sin(b) * 0.43), c + Vector3(cos(b) * r2, 0.06, sin(b) * r2), c + Vector3(cos(a) * r1, 0.06, sin(a) * r1), BONE, c - Vector3(0, 1, 0))


## His cross alone: rough black timber, the arms of unequal length and one hanging, splintered
## ends, a bone line round it and bone in the grain; the Church's ink only down the edge each
## limb strikes with (its upper edge; the upright's left), broad at the root and gone at the
## splinters, and on the upright's end, which meets the street first.
## The Auto-da-fé's stakes (beta 4): a black post as tall as a man and a half, the faggots
## stacked round its foot, and holy fire up it, bone flame rimmed black. Three drawings of the
## fire that flicker (`inq_stake0..2`) and one cold, planted while it is warned (`inq_stake3`).
## Each tongue: across from the post, how high, how far it leans, how broad at its root.
const STAKE_FIRE := [
	[[-0.34, 1.55, -0.30, 0.30], [0.0, 2.55, 0.12, 0.40], [0.34, 1.95, 0.34, 0.30], [-0.16, 1.05, -0.46, 0.22], [0.22, 1.20, 0.50, 0.20]],
	[[-0.30, 2.05, -0.20, 0.32], [0.04, 2.25, -0.10, 0.38], [0.36, 1.45, 0.42, 0.28], [-0.20, 1.30, -0.52, 0.22], [0.18, 1.00, 0.36, 0.20]],
	[[-0.36, 1.35, -0.42, 0.28], [-0.02, 2.75, 0.22, 0.40], [0.32, 2.15, 0.18, 0.30], [-0.12, 0.95, -0.30, 0.22], [0.24, 1.40, 0.56, 0.20]],
]
const STAKE_POST := 3.3


static func stake(s: Set, frame: int) -> void:
	# The post, a little crooked, and the iron band a body is chained by.
	s.dark.tube([Vector3(0.0, -0.1, 0.0), Vector3(0.03, STAKE_POST * 0.5, 0.0), Vector3(-0.02, STAKE_POST, 0.0)], [0.15, 0.13, 0.11], INK, 6)
	s.dark.tube([Vector3(0.0, STAKE_POST * 0.88, 0.0), Vector3(0.10, STAKE_POST * 0.97, 0.0)], [0.05, 0.12], INK, 5)
	Knife.nick(s.trim, Vector3(-0.16, 2.15, 0.15), Vector3(0.17, 2.24, 0.15), Vector3.BACK, 0.07, BONE)
	Knife.nick(s.trim, Vector3(0.05, 0.9, 0.14), Vector3(0.06, 1.8, 0.14), Vector3.BACK, 0.05, BONE)
	# The faggots: sticks stood up round its foot, leaning in on it, none as long as the next.
	for k in 9:
		var a := TAU * k / 9.0 + 0.3 * sin(k * 2.3)
		var foot := Vector3(cos(a) * 0.66, 0.02, sin(a) * 0.40)
		var head := Vector3(cos(a) * 0.16, 0.62 + 0.22 * float((k * 5) % 3), sin(a) * 0.10)
		s.dark.tube([foot, head], [0.075, 0.06], INK, 5)
	if frame >= STAKE_FIRE.size():
		return
	# The fire: bone tongues up the post from the faggots, each with a black lick in it.
	for tongue: Array in STAKE_FIRE[frame]:
		var x: float = tongue[0]
		var tall: float = tongue[1]
		var lean: float = tongue[2]
		var root: float = tongue[3]
		var last := []
		for i in 9:
			var t := i / 8.0
			var mid := Vector3(x + lean * t * t + 0.10 * sin(t * PI * 1.6 + x * 9.0) * t, 0.30 + tall * t, 0.22)
			var w := root * pow(1.0 - t, 0.75) * (1.0 + 0.25 * sin(t * PI))
			var row := [mid - Vector3(w, 0, 0), mid + Vector3(w, 0, 0)]
			if i:
				s.pale.quad(last[0], row[0], row[1], last[1], BONE, mid - Vector3(0, 0, 9))
			last = row
		var lick := Vector3(x + lean * 0.12, 0.40 + tall * 0.15, 0.27)
		Knife.nick(s.trim, lick, lick + Vector3(lean * 0.35 + 0.04, tall * 0.42, 0.0), Vector3.BACK, root * 0.42, INK, Vector3(-0.05 * signf(lean), 0, 0))


static func cross(s: Set, size := HEAD) -> void:
	var up := Vector3.UP
	var high := up * SHAFT
	s.dark.tube([Vector3.ZERO, Vector3(0.04, SHAFT * 0.5, 0.0), high - up * 0.7 * size], [0.075 * size, 0.07 * size, 0.085 * size], INK, 7)
	for f: float in [-1.0, 1.0]:
		Knife.nick(s.trim, Vector3(0.0, 0.5, 0.07 * f), Vector3(0.01, SHAFT * 0.62, 0.08 * f), Vector3(0, 0, f), 0.06 * size, BONE)
	var hub := high - up * 0.18 * size
	# A Latin cross (beta 3, the owner: it read as an X): the head over the beam short, so that
	# leaned or lying it is still a cross and its long foot shows which way is down.
	for limb: Array in [[Vector3(0, -0.66, 0), Vector3(0.02, HEAD_OVER, 0), 0.17, 0.19], [Vector3(-0.06, 0.03, 0.03), Vector3(0.80, 0.12, 0.05), 0.16, 0.20], [Vector3(0.06, 0.04, 0.03), Vector3(-0.66, -0.10, 0.05), 0.16, 0.18]]:
		var a: Vector3 = hub + (limb[0] as Vector3) * size
		var b: Vector3 = hub + (limb[1] as Vector3) * size
		var along := (b - a).normalized()
		var across := along.cross(Vector3.BACK).normalized()
		var deep := Vector3.BACK * 0.07 * size
		var w0: float = limb[2] * size
		var w1: float = limb[3] * size
		# The striking edge: the arms' upper edges, the upright's +X one.
		var edge := signf(across.x) if absf(along.y) > 0.9 else signf(across.y)
		for f: float in [-1.0, 1.0]:
			var d := deep * f
			s.dark.quad(a - across * w0 + d, a + across * w0 + d, b + across * w1 + d, b - across * w1 + d, INK, (a + b) * 0.5 - d)
			for k in 3:
				var c := lerpf(-1.0, 1.0, (k + 0.5) / 3.0) * w1
				s.dark.tri(b + across * (c - w1 * 0.33) + d, b + across * (c + w1 * 0.33) + d, b + across * (c + 0.02) + along * [0.10, 0.22, 0.06][k] * size + d, INK, a - d * 4.0)
			s.dark.quad(a + across * w0 * f - deep, a + across * w0 * f + deep, b + across * w1 * f + deep, b + across * w1 * f - deep, INK, (a + b) * 0.5)
			var lift := d * 1.15
			var path := []
			var outs := []
			for i in 7:
				var t := i / 6.0
				path.append(a.lerp(b, 0.04 + 0.90 * t) + across * edge * lerpf(w0, w1, t) * 0.66 + lift)
				outs.append(Vector3.BACK * f)
			Knife.sliver(s.trim, path, outs, w0 * 0.78, FOE, 0.0)
			# The grain: two bone cuts, one long, one short, not at the same place.
			Knife.nick(s.trim, a.lerp(b, 0.16) + lift - across * edge * w0 * 0.22, a.lerp(b, 0.84) + lift - across * edge * w1 * 0.36, Vector3.BACK * f, 0.075 * size, BONE)
			Knife.nick(s.trim, a.lerp(b, 0.58) + lift - across * edge * w1 * 0.66, a.lerp(b, 0.90) + lift - across * edge * w1 * 0.58, Vector3.BACK * f, 0.05 * size, BONE)
	# The upright's end, which meets the street first: a cap of the Church's ink.
	var top := hub + Vector3(0.02, HEAD_OVER, 0) * size
	for f: float in [-1.0, 1.0]:
		s.trim.tri(top + Vector3(-0.19, -0.10, 0.08 * f) * size, top + Vector3(0.19, -0.10, 0.08 * f) * size, top + Vector3(0.02, 0.16, 0.08 * f) * size, FOE, top - Vector3(0, 0, f))
	# Rope round the middle.
	for k in 3:
		s.trim.tube([hub - Vector3(0.17, 0.10 - 0.09 * k, -0.10) * size, hub + Vector3(0.16 - 0.04 * k, 0.12 - 0.11 * k, 0.12) * size], [0.035 * size, 0.035 * size], INK, 4)


## [key, cross grown, squash] for what he does: `action` `since` seconds into it, of `length`;
## `clock` for boils; `struck` seconds since the last cross lit (the brand's pounds), `more`
## true while another of his crosses is still to light; `stride` metres walked.
static func drawing(action: String, since: float, length: float, clock: float, struck := INF, more := false, stride := 0.0) -> Array:
	var n := floori(since * 12.0)
	var beat := floori(clock * 12.0)
	var shake := SHAKE if beat % 2 == 0 else ONE
	match action:
		"walk":
			# A drawing every 1.33 m (encounter.gd `frame(_strides, 0.75)`).
			if stride <= 0.0:
				return ["inq_bide", 1.0, ONE]
			var i := posmod(floori(stride * 0.75), 4)
			# The heel comes down on the long steps.
			var landing := i % 2 == 0 and fmod(stride * 0.75, 1.0) < 0.34
			return ["inq_go%d" % i, 1.0, Vector3(1.03, 0.96, 1.03) if landing else ONE]
		"raise", "great":
			return _tell(since, length, beat, 1.15 if action == "great" else 1.0)
		"drive":
			# The Brand's tell (1.4 s): stood up before him and gathered low (a jolt), hoisted to
			# his chin, heaved up over the steeple foot first and held shaking, growing as it goes.
			return _steps(since, length, beat, [[0.0, "inq_drive0", 1.0], [0.22, "inq_drive1", 1.3], [0.46, "inq_drive_hold", 1.6]])
		"driven":
			# Its foot rammed into the street before his boots on the tick it lights; down on one
			# knee past it (a landing), up off the knee, and his weight on it, the hood hung, until
			# he walks. It stands where it was driven; only its size comes back.
			var t := struck
			if t < 1.0 / 12.0:
				return ["inq_driven", 1.6, HIT]
			if t < 1.0 / 6.0:
				return ["inq_driven", 1.55, ONE]
			if t < 1.0 / 3.0:
				return ["inq_driven_past", 1.5, JOLT if t < 0.25 else ONE]
			if t < 0.5:
				return ["inq_driven_rise", 1.35, ONE]
			if length - since < 1.0 / 6.0:
				return ["inq_bide", 1.0, ONE]
			if t < 2.0 / 3.0:
				return ["inq_driven_lean", 1.2, JOLT if t < 0.5 + 1.0 / 12.0 else ONE]
			return ["inq_driven_lean", 1.1, BREATH if beat % 10 < 5 else ONE]
		"read":
			# The Sentence's tell (1.4 s): the book opened on his hand (a jolt), a leaf turned with
			# each of the three crosses, then thrust out at the Lead Rat, the cross high, shaking.
			var u := since / maxf(length, 0.001)
			if u >= 0.72:
				return ["inq_read_hold", 1.15, (JOLT if since - 0.72 * length < 1.0 / 12.0 else SHAKE if beat % 2 == 0 else ONE)]
			var turning := (u >= 0.14 and u < 0.26) or (u >= 0.36 and u < 0.48) or (u >= 0.58 and u < 0.70)
			return ["inq_read1" if turning else "inq_read0", 1.0, JOLT if n == 0 else ONE]
		"sentence":
			# Slammed shut on the tick the first cross lights, a jolt as each of the others does,
			# held flung down while they light; then the book to his chest until he walks.
			if struck < 1.0 / 12.0:
				return ["inq_sentence", 1.15, HIT if since < 0.1 else JOLT]
			if struck < 1.0 / 3.0 or more:
				return ["inq_sentence", 1.1, ONE]
			if length - since < 1.0 / 6.0:
				return ["inq_bide", 1.0, ONE]
			return ["inq_clasp", 1.0, JOLT if struck < 1.0 / 3.0 + 1.0 / 12.0 else (BREATH if beat % 10 < 5 else ONE)]
		"brand", "great_strike":
			# Slammed down on the tick it lights, past it, a pound for each cross still to light,
			# up, planted, and leaning on it until he walks.
			var big := 1.25 if action == "great_strike" else 1.0
			var t := struck
			if t < 1.0 / 12.0:
				return ["inq_brand", 1.7 * big, HIT]
			if t < 1.0 / 6.0:
				return ["inq_brand", 1.65 * big, ONE]
			if t < 1.0 / 3.0 or more:
				return ["inq_brand_past", 1.5 * big, Vector3(1.04, 0.95, 1.04) if t < 0.25 else (shake if more else ONE)]
			var r := t - 1.0 / 3.0
			if r < 1.0 / 6.0:
				return ["inq_rise", 1.3 * big, ONE]
			if r < 1.0 / 3.0:
				return ["inq_planted", 1.1 * big, JOLT if r < 1.0 / 4.0 else ONE]
			if action == "great_strike":
				return ["inq_vigil", 1.1 * big, BREATH if beat % 12 < 6 else ONE]
			if length - since < 1.0 / 6.0:
				return ["inq_bide", 1.0, ONE]
			return ["inq_lean", 1.0, BREATH if beat % 10 < 5 else ONE]
		"vigil":
			# After the great cross: up off his knees at the last.
			if length - since < 1.0 / 3.0:
				return ["inq_planted", 1.1, ONE]
			return ["inq_vigil", 1.2, BREATH if beat % 12 < 6 else ONE]
		"cast":
			# Coiled (a jolt), whirled over his hood, wound back as the aim locks, held shaking.
			var left := length - since
			if n == 0:
				return ["inq_coil", 1.0, JOLT]
			if left <= 0.42 * length / 1.17:
				return ["inq_wound", 1.0, JOLT if left > 0.42 * length / 1.17 - 1.0 / 12.0 else shake]
			if since < 0.2:
				return ["inq_coil", 1.0, ONE]
			return ["inq_whirl%d" % posmod(beat / 2, 2), 1.0, ONE]
		"haul":
			# Flung on the tick it is thrown; then hand over hand in step with the drag: heaved
			# back while it drags (0.5 s of 0.75), reaching on for a new grip.
			if since < 1.0 / 12.0:
				return ["inq_fling", 1.0, HIT]
			if since < 0.25:
				return ["inq_fling_past", 1.0, ONE]
			var p := fmod(since, 0.75)
			if p < 0.5:
				return ["inq_heave", 1.0, JOLT if p < 1.0 / 12.0 else ONE]
			return ["inq_reach", 1.0, ONE]
		"miss":
			# Flung, overbalanced, turned round by its weight, up, and on.
			if since < 1.0 / 12.0:
				return ["inq_fling", 1.0, JOLT]
			if since < 0.42:
				return ["inq_fling_past", 1.0, ONE]
			if since < 1.25:
				return ["inq_turned", 1.0, JOLT if since < 0.5 else ONE]
			if length - since > 0.5:
				return ["inq_planted", 1.0, BREATH if beat % 10 < 5 else ONE]
			return ["inq_bide", 1.0, ONE]
		"pyre":
			if since < 0.75:
				return ["inq_hail", 1.0, JOLT if since < 1.0 / 12.0 else ONE]
			return ["inq_reach", 1.0, ONE] if length - since > 0.5 else ["inq_bide", 1.0, ONE]
		"open":
			# Thrown back as it snaps; down on his knees with a landing; rocking there.
			if since < 0.35:
				return ["inq_thrown", 1.0, JOLT if n == 0 else ONE]
			if since < 0.35 + 1.0 / 12.0:
				return ["inq_knees0", 1.0, HIT]
			return ["inq_knees%d" % posmod(floori(clock * 2.5), 2), 1.0, ONE]
		"pray":
			return ["inq_book%d" % posmod(floori(clock * 2.0), 2), 1.0, ONE]
		"ward":
			return ["inq_warded%d" % posmod(floori(clock * 2.0), 2), 1.0, ONE]
		"exhausted":
			return ["inq_spent%d" % posmod(floori(clock * 2.0), 2), 1.0, ONE]
		"half_eaten":
			# The feast's swap (beta 4): drawn where and as `inq_fallen` was.
			return ["inq_half_eaten", 1.0, ONE]
		"death":
			if since < 0.3:
				return ["inq_reel", 1.0, JOLT if n == 0 else ONE]
			if since < 0.55:
				return ["inq_knees0", 1.0, HIT if since < 0.3 + 1.0 / 12.0 else ONE]
			if since < 1.25:
				return ["inq_collapse", 1.0, shake]
			return ["inq_fallen", 1.0, Vector3(1.06, 0.9, 1.06) if since < 1.25 + 1.0 / 12.0 else ONE]
	return ["inq_bide", 1.0, ONE]


## A tell of `steps` [from, key, grown] (from 0..1 of it): each step lands with a jolt, the last
## held shaking to its end.
static func _steps(since: float, length: float, beat: int, steps: Array) -> Array:
	var u := since / maxf(length, 0.001)
	var k := 0
	for i in steps.size():
		if u >= float(steps[i][0]):
			k = i
	var into := since - float(steps[k][0]) * length
	var squash := JOLT if into < 1.0 / 12.0 else ONE
	if k == steps.size() - 1 and into >= 1.0 / 12.0:
		squash = SHAKE if beat % 2 == 0 else ONE
	return [steps[k][1], float(steps[k][2]), squash]


## The cross's tell (1.25 s, the great's 2.2 s): gathered low across him (a jolt), lifted to the
## shoulder, raised over the steeple, further and held shaking to its end, the cross growing
## 1.0, 1.25, 1.5, 1.7 times (the great's 1.15 more), each step landing with a jolt. It never
## shows the blow: that is the brand's first drawing, on the tick the cross lights.
static func _tell(since: float, length: float, beat: int, big: float) -> Array:
	var u := since / maxf(length, 0.001)
	var steps := [[0.0, "inq_gather", 1.0], [0.2, "inq_lift", 1.25], [0.45, "inq_high", 1.5], [0.7, "inq_hold", 1.7]]
	var k := 0
	for i in steps.size():
		if u >= float(steps[i][0]):
			k = i
	var into := since - float(steps[k][0]) * length
	var squash := JOLT if into < 1.0 / 12.0 else ONE
	if k == 3 and into >= 1.0 / 12.0:
		squash = SHAKE if beat % 2 == 0 else ONE
	return [steps[k][1], float(steps[k][2]) * big, squash]
