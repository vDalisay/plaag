extends RefCounted
## The Forsworn (GLOSSARY): the Hanged King's champion, about 9 m tall, a knight
## bowed under his own greatsword and dragging it. One mass of black plate, the
## shoulders in stepped lames twice as broad as his hips, a bucket helm with no face
## sunk between them and a broken ring of meat-hooks standing round it; his king's
## rope still knotted at his neck; the torn linen of the King's tabard at his belt;
## three oath seals on his breastplate. In Ward III the plate splits from within and
## the helm tears open on one eye.
## Cut with the Exterminators' knife (bosses/knife.gd) so preview.py can print it, and
## played in the Church's cast (church/forsworn_cast.gd): the body in its poses
## (BODY), and his kit: the sword, the seals, the hooks and chain of his seal, the
## stakes, ropes, nooses and crows of the tree, what is inside him, the eye, his fire.
## +Z is ahead, +X his left, Y 0 the street.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const WOOD := Knife.WOOD
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.075
## The greatsword, grip to point, as cut (sword() hangs it from the grip along -Y).
const SWORD_LONG := 7.0
## loin, chest, shoulders, neck.
const LENS := [1.15, 1.25, 1.05, 0.5]
## Where the page is from a figure leaned back as the cast leans him (encounter.gd
## LEAN), and from the street: a long blade is turned flat to it.
const EYE := Vector3(0.0, 0.59, 0.81)
const EYE_WORLD := Vector3(0.0, 0.883, 0.469)
## The oath seals on his breastplate: across, and up from the chest's middle (off the
## split down its middle).
const SEALS := [Vector2(-1.0, 0.52), Vector2(1.02, 0.8), Vector2(-1.04, -0.4)]
## The King's tabard, torn to strips at his belt: [round the body, half width,
## length, which way it swings].
const TABARD := [[-0.55, 0.22, 2.2, 1.0], [-0.02, 0.27, 2.85, -0.7], [0.5, 0.21, 1.85, 0.8], [PI - 0.4, 0.24, 2.55, 0.6], [PI + 0.36, 0.21, 2.0, -0.5]]
## The ring of hooks behind his helm: [where round it, how long]; one broken short,
## and a gap where one is gone.
const HOOKS := [[0.62, 1.25], [1.4, 1.65], [2.12, 0.95], [2.9, 1.45], [3.68, 0.5], [4.4, 1.55], [5.22, 1.05]]

## The drawings the cast cuts (the rest of POSES is the contact sheet).
const BODY := ["stand0", "stand1", "walk0", "walk1", "climb", "set0", "set1", "drag", "drag1", "lift", "heave", "heave2", "chop", "cut", "cut2", "wrench", "raise0", "raise1", "plant", "kneel", "hang0", "hang1", "burst", "split", "glare0", "glare1", "gaze", "clench0", "clench1", "reach", "haul", "round0", "round1", "round_hit", "hooks0", "hooks1", "hooks_hit", "bow", "spent0", "spent1", "fall0", "fall1", "fall2", "fall3", "half_eaten"]
## The new attacks' drawings (church.md, the Astra lane), shown on drawings already cut
## until Opus cuts their own.
const FALLBACK := {}

## hip: its height; fore: its way ahead; bend: loin, chest, shoulders and neck,
## degrees ahead; sway: the same to his left; step: a stride; kneel: 1 on one knee,
## 2 on both; hang: on the rope; right, left: the fists (right holds the sword);
## look: how far the helm is lifted to the page; open: the plate split and the helm
## torn open; limbs: what comes out of him; dead: the eye put out; seals: on his
## breastplate (only the contact sheet asks). show is only for the contact sheet.
const POSES := {
	"stand0": {"hip": 3.28, "bend": [8, 16, 26, 34], "step": 0.2, "right": Vector3(-2.45, 2.35, -0.1), "left": Vector3(1.85, 2.95, 1.35), "seals": true},
	"stand1": {"hip": 3.2, "bend": [9, 18, 28, 38], "step": 0.2, "right": Vector3(-2.45, 2.28, -0.12), "left": Vector3(1.85, 2.85, 1.3), "seals": true},
	"walk0": {"hip": 3.32, "bend": [12, 18, 26, 32], "step": 0.85, "sway": [3, -2, -3, 0], "right": Vector3(-2.4, 2.3, -0.45), "left": Vector3(1.9, 3.0, 1.45), "seals": true},
	"walk1": {"hip": 3.18, "bend": [12, 17, 25, 32], "step": -0.85, "sway": [-3, 2, 3, 0], "right": Vector3(-2.45, 2.4, 0.1), "left": Vector3(2.0, 2.55, -0.35), "seals": true},
	# He climbs out of the roots, a fist on the stones ahead, the sword trailing.
	"climb": {"hip": 1.55, "kneel": 2, "bend": [36, 46, 50, 24], "right": Vector3(-2.1, 1.1, -0.5), "left": Vector3(1.75, 0.25, 2.5), "look": 0.75, "seals": true},
	# The drag's wind-up: turned to the lane, the point dug into the stones behind him,
	# leaning into it like an ox at the yoke; held, lower, further.
	"set0": {"hip": 3.1, "fore": 0.2, "bend": [18, 26, 30, 22], "step": 0.9, "sway": [4, -2, -3, 0], "right": Vector3(-2.3, 1.7, -1.4), "left": Vector3(2.1, 3.2, 1.7), "look": 0.6, "seals": true},
	"set1": {"hip": 2.92, "fore": 0.32, "bend": [25, 33, 37, 26], "step": 1.08, "sway": [5, -2, -4, 0], "right": Vector3(-2.38, 1.42, -1.72), "left": Vector3(2.22, 3.02, 1.98), "look": 0.7, "seals": true},
	# The drag: bowed into the walk, the sword arm hauling the blade behind him.
	"drag": {"hip": 2.95, "fore": 0.25, "bend": [22, 30, 34, 24], "step": 0.95, "right": Vector3(-2.2, 1.95, -1.05), "left": Vector3(2.05, 3.05, 1.45), "look": 0.72, "seals": true},
	"drag1": {"hip": 3.1, "fore": 0.3, "bend": [20, 28, 32, 22], "step": -0.95, "sway": [-3, 2, 3, 0], "right": Vector3(-2.25, 2.05, -0.9), "left": Vector3(1.95, 2.7, 0.2), "look": 0.7, "seals": true},
	# The cut: the blade swung up onto his shoulder; then over his helm, both fists,
	# back arched, the blade out over his right shoulder; held further back; the
	# downswing; landed, thrown down after it, both fists at the stones ahead; past it,
	# the blade bitten in and his helm down at it; and wrenched out.
	"lift": {"hip": 3.35, "bend": [2, -2, -6, 4], "step": 0.4, "right": Vector3(-1.2, 6.2, -0.4), "left": Vector3(-0.6, 5.9, 0.2), "look": 0.4, "seals": true, "blade": Vector3(-0.35, 0.72, -0.6)},
	"heave": {"hip": 3.45, "bend": [-8, -15, -20, -6], "step": 0.55, "right": Vector3(-0.55, 8.7, -0.95), "left": Vector3(0.2, 8.45, -0.75), "look": 0.3, "seals": true, "blade": Vector3(-0.55, 0.6, -0.58)},
	"heave2": {"hip": 3.55, "bend": [-13, -21, -27, -10], "step": 0.65, "right": Vector3(-0.6, 8.95, -1.5), "left": Vector3(0.22, 8.7, -1.3), "look": 0.22, "seals": true, "blade": Vector3(-0.5, 0.35, -0.8)},
	"chop": {"hip": 3.2, "fore": 0.3, "bend": [16, 24, 28, 18], "step": 0.9, "right": Vector3(-0.4, 6.6, 2.6), "left": Vector3(0.3, 6.4, 2.4), "look": 0.7, "seals": true},
	"cut": {"hip": 2.4, "fore": 0.6, "bend": [38, 52, 58, 28], "step": 1.25, "right": Vector3(-0.45, 1.0, 3.6), "left": Vector3(0.3, 1.15, 3.35), "look": 0.95, "seals": true},
	"cut2": {"hip": 2.1, "fore": 0.8, "bend": [46, 60, 66, 42], "step": 1.38, "right": Vector3(-0.4, 0.62, 3.8), "left": Vector3(0.35, 0.75, 3.55), "look": 1.05, "seals": true},
	"wrench": {"hip": 2.75, "fore": 0.3, "bend": [8, 2, -4, 8], "step": 1.1, "right": Vector3(-0.5, 2.2, 3.0), "left": Vector3(0.35, 2.4, 2.8), "look": 0.6, "seals": true},
	# The plant's wind-up: the sword lifted high before him point down, both fists on
	# its grip over his helm; held higher, up on it.
	"raise0": {"hip": 3.4, "bend": [-2, -4, -8, 4], "step": 0.3, "right": Vector3(-0.35, 9.0, 2.0), "left": Vector3(0.38, 9.2, 1.95), "look": 0.35, "seals": true, "hilt": Vector3(0.0, 9.1, 2.0), "tip": Vector3(0.0, 2.3, 2.7)},
	"raise1": {"hip": 3.56, "bend": [-6, -10, -14, 0], "step": 0.3, "right": Vector3(-0.33, 9.6, 1.8), "left": Vector3(0.36, 9.8, 1.75), "look": 0.25, "seals": true, "hilt": Vector3(0.0, 9.7, 1.8), "tip": Vector3(0.0, 2.9, 2.5)},
	# The sword driven into the street as a cross before him, his fists on its grip.
	"plant": {"hip": 3.3, "bend": [12, 18, 22, 28], "step": 0.4, "right": Vector3(-0.32, 6.1, 2.3), "left": Vector3(0.36, 6.3, 2.25), "seals": true},
	# On one knee at it as at his oath, his fists on its guard, his helm bowed.
	"kneel": {"hip": 1.75, "kneel": 1, "bend": [12, 20, 26, 50], "right": Vector3(-0.38, 5.55, 2.25), "left": Vector3(0.38, 5.65, 2.3), "look": 0.2, "seals": true},
	# Hoisted on the tree's rope by the neck, as his king was: hanging, swinging.
	"hang0": {"hip": 4.0, "hang": 1.0, "bend": [2, 3, 5, 26], "sway": [-3, -5, -7, -26], "right": Vector3(-1.7, 1.7, 0.3), "left": Vector3(1.55, 1.95, 0.1), "look": 0.55},
	"hang1": {"hip": 4.0, "hang": 1.0, "bend": [3, 4, 6, 22], "sway": [3, 4, 5, -18], "right": Vector3(-1.6, 1.8, 0.1), "left": Vector3(1.65, 1.85, 0.3), "look": 0.6},
	# Ward III: doubled over as it tears in him; then the plate bursts from within and
	# the helm tears open on the eye.
	"burst": {"hip": 2.9, "bend": [30, 44, 52, 40], "step": 0.3, "right": Vector3(-1.2, 3.6, 1.5), "left": Vector3(1.2, 3.7, 1.4), "look": 0.5, "open": 0.45, "limbs": 1},
	"split": {"hip": 3.3, "open": 1.0, "limbs": 2, "bend": [-4, -6, -8, 10], "step": 0.3, "right": Vector3(-2.65, 3.6, 0.6), "left": Vector3(2.6, 3.75, 0.7), "look": 0.6},
	# The gaze: hunched, the shoulders up, the helm lowered at the lane; held lower.
	"glare0": {"hip": 3.0, "open": 1.0, "limbs": 2, "bend": [22, 34, 44, 52], "step": 0.7, "right": Vector3(-2.4, 2.4, 0.4), "left": Vector3(2.4, 2.7, 0.9), "look": 1.1},
	"glare1": {"hip": 2.88, "open": 1.0, "limbs": 2, "bend": [27, 39, 49, 58], "step": 0.82, "right": Vector3(-2.5, 2.2, 0.2), "left": Vector3(2.5, 2.5, 0.7), "look": 1.2},
	"gaze": {"hip": 3.1, "open": 1.0, "limbs": 2, "bend": [16, 28, 36, 40], "step": 0.6, "right": Vector3(-2.3, 2.6, 0.8), "left": Vector3(2.3, 2.9, 1.2), "look": 0.95},
	# The reach: the arms locked across his breast, hunched over what is in him; held
	# tighter; then flung wide as it goes; and hauling it back.
	"clench0": {"hip": 3.1, "open": 1.0, "limbs": 2, "bend": [14, 24, 30, 30], "step": 0.3, "right": Vector3(0.9, 4.4, 1.4), "left": Vector3(-0.9, 4.5, 1.5), "look": 0.7},
	"clench1": {"hip": 2.95, "open": 1.0, "limbs": 3, "bend": [20, 30, 38, 36], "step": 0.3, "right": Vector3(1.0, 4.2, 1.2), "left": Vector3(-1.0, 4.3, 1.3), "look": 0.8},
	"reach": {"hip": 3.3, "open": 1.0, "limbs": 3, "bend": [-10, -16, -20, -6], "step": 0.5, "right": Vector3(-2.85, 4.0, -0.4), "left": Vector3(2.8, 4.2, -0.3), "look": 0.5},
	"haul": {"hip": 3.2, "open": 1.0, "limbs": 3, "bend": [-14, -20, -22, -8], "step": -0.6, "right": Vector3(-1.0, 4.6, 0.9), "left": Vector3(1.0, 4.7, 1.0), "look": 0.5},
	# The Round: turned from the Lead Rat, coiled down on his right, both fists on the
	# grip low behind his hip and the blade laid out back along the street; held lower,
	# wound further. Then round at its whole length, both arms out after it, leaning
	# back against it as he turns.
	"round0": {"hip": 2.72, "fore": -0.2, "bend": [26, 34, 36, 20], "sway": [-8, -12, -9, 0], "step": 1.05, "right": Vector3(-2.35, 2.5, -0.85), "left": Vector3(-1.25, 2.9, -0.35), "look": 0.6, "seals": true, "blade": Vector3(-0.62, -0.1, -0.78)},
	"round1": {"hip": 2.45, "fore": -0.3, "bend": [34, 44, 46, 24], "sway": [-12, -16, -12, 0], "step": 1.2, "right": Vector3(-2.45, 2.2, -1.2), "left": Vector3(-1.45, 2.65, -0.65), "look": 0.7, "seals": true, "blade": Vector3(-0.52, -0.08, -0.85)},
	"round_hit": {"hip": 2.95, "fore": 0.1, "bend": [-6, -10, -13, 0], "sway": [5, 7, 5, 0], "step": 1.35, "right": Vector3(-0.32, 3.2, 3.55), "left": Vector3(0.32, 3.3, 3.3), "look": 0.75, "seals": true, "blade": Vector3(0.0, -0.06, 1.0)},
	# The Hooks: both fists up behind his helm on the ring, gripping its hooks; then torn
	# out of it, a fistful in each, drawn back behind his shoulders, the ring left in stubs;
	# then flung out wide before him after them, lunging, the chains run out from his fists.
	"hooks0": {"hip": 3.15, "open": 1.0, "limbs": 2, "bend": [12, 20, 24, 30], "step": 0.4, "right": Vector3(-1.25, 8.0, -0.85), "left": Vector3(1.2, 8.1, -0.8), "look": 0.75},
	"hooks1": {"hip": 3.3, "open": 1.0, "limbs": 2, "bend": [-6, -12, -16, -2], "step": -0.5, "right": Vector3(-3.0, 7.0, -0.95), "left": Vector3(2.95, 7.1, -0.85), "look": 0.45, "torn": true, "fistful": true},
	"hooks_hit": {"hip": 2.95, "fore": 0.35, "open": 1.0, "limbs": 2, "bend": [18, 28, 32, 26], "step": 1.25, "right": Vector3(-3.25, 4.3, 2.75), "left": Vector3(3.2, 4.45, 2.55), "look": 0.85, "torn": true},
	# The eye set down before him to be bitten, on its stalk out of his helm.
	"bow": {"hip": 1.6, "kneel": 2, "open": 1.0, "limbs": 4, "bend": [40, 62, 74, 56], "right": Vector3(-1.75, 0.28, 2.2), "left": Vector3(1.7, 0.28, 2.45), "look": 0.25},
	# Spent: on his knees, the sword let fall beside him.
	"spent0": {"hip": 1.6, "kneel": 2, "bend": [24, 36, 44, 52], "right": Vector3(-1.95, 0.32, 0.9), "left": Vector3(1.75, 1.55, 1.3), "look": 0.3},
	"spent1": {"hip": 1.55, "kneel": 2, "bend": [26, 38, 47, 58], "right": Vector3(-1.95, 0.32, 0.95), "left": Vector3(1.75, 1.42, 1.35), "look": 0.28},
	# The fall: on his knees, then forward over the sword; what is inside goes slack;
	# the ring of hooks rolls off him last.
	"fall0": {"hip": 1.72, "kneel": 2, "open": 1.0, "dead": true, "limbs": 5, "bend": [16, 24, 28, 40], "right": Vector3(-1.95, 0.35, 1.0), "left": Vector3(1.8, 1.85, 0.8), "look": 0.4},
	"fall1": {"hip": 1.6, "kneel": 2, "open": 1.0, "dead": true, "limbs": 5, "bend": [34, 48, 58, 60], "right": Vector3(-1.85, 0.3, 1.65), "left": Vector3(1.75, 0.6, 1.95), "look": 0.3},
	"fall2": {"hip": 1.35, "kneel": 2, "open": 1.0, "dead": true, "limbs": 5, "bend": [52, 70, 82, 70], "right": Vector3(-2.05, 0.26, 2.45), "left": Vector3(1.95, 0.26, 2.65), "look": 0.12},
	"fall3": {"hip": 1.0, "kneel": 2, "open": 1.0, "dead": true, "limbs": 5, "halo_off": true, "bend": [70, 86, 92, 80], "right": Vector3(-2.35, 0.2, 2.95), "left": Vector3(2.25, 0.2, 3.15), "look": 0.0},
	# Half eaten (beta 4): as he fell (fall3), his backplate torn off his back and the red under it gnawed.
	"half_eaten": {"hip": 1.0, "kneel": 2, "open": 1.0, "dead": true, "limbs": 5, "halo_off": true, "bend": [70, 86, 92, 80], "right": Vector3(-2.35, 0.2, 2.95), "left": Vector3(2.25, 0.2, 3.15), "look": 0.0, "eaten": true},
	# The contact sheet's kit.
	"sheet_sword": {"show": "sword"},
	"sheet_seal": {"show": "seal"},
	"sheet_ring": {"show": "ring"},
	"sheet_tree": {"show": "tree"},
	"sheet_hanged": {"show": "hanged"},
	"sheet_signet": {"show": "signet"},
	"sheet_crow": {"show": "crow"},
	"sheet_inside": {"show": "inside"},
	"sheet_fire": {"show": "fire"},
}


## Which drawing, and how it is squashed, `since` seconds into `action` (`t` of it
## gone; church/forsworn_sealed.gd `_drawn_action` names it). Every blow opens on its
## gather and holds it, shaking; the strike drawing comes as the blow lands, jolted,
## never before it; the cut's downswing is only its last drawing.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var f := maxi(0, floori(since * 12.0 + 0.0001))
	var still := UiKit.reduce_motion()
	var shiver := Vector3.ONE if still or f % 2 == 0 else Vector3(1.02, 0.98, 1.02)
	var jolt := Vector3.ONE if still else Vector3(1.1, 0.9, 1.1)
	var left := since / maxf(t, 0.001) - since
	match action:
		"walk":
			return _shown("walk%d" % posmod(floori(stride * 0.6), 2))
		"climb":
			return _shown("climb")
		"set":
			return _shown("set0") if f < 3 else _shown("set1", shiver)
		"drag":
			if f < 2:
				return _shown("drag", jolt if f == 0 else Vector3.ONE)
			return _shown("drag" if posmod(floori(stride * 0.5), 2) == 0 else "drag1")
		"cut_warn":
			if left < 1.0 / 12.0 and t > 0.0:
				return _shown("chop")
			if f < 3:
				return _shown("lift")
			return _shown("heave") if t < 0.5 else _shown("heave2", shiver)
		"cut":
			if f < 1:
				return _shown("cut", jolt)
			if f < 3:
				return _shown("cut2")
			return _shown("wrench", shiver)
		"raise":
			return _shown("raise0") if f < 3 else _shown("raise1", shiver)
		"plant":
			return _shown("plant", jolt if f == 0 else Vector3.ONE)
		"kneel":
			return _shown("kneel")
		"split":
			if f < 4:
				return _shown("burst", Vector3.ONE if f < 3 else shiver)
			return _shown("split", jolt if f == 4 else Vector3.ONE)
		"torn":
			return _shown("split")
		"glare":
			return _shown("glare0") if f < 3 else _shown("glare1", shiver)
		"gaze":
			return _shown("gaze", jolt if f == 0 else Vector3.ONE)
		"clench":
			return _shown("clench0") if f < 3 else _shown("clench1", shiver)
		"reach":
			return _shown("reach", jolt if f == 0 else Vector3.ONE)
		"haul":
			return _shown("haul", jolt if f == 0 else Vector3.ONE)
		"lowered":
			return _shown("bow")
		"spent":
			return _shown("spent%d" % posmod(floori(clock * 2.0), 2))
		"fall":
			return _shown("fall%d" % clampi(int(since / 0.55), 0, 3))
		"half_eaten":
			# The feast's swap (beta 4): drawn where and as fall3 was.
			return _shown("half_eaten")
		"round_warn":
			return _shown("round0") if f < 3 else _shown("round1", shiver)
		"round":
			# Round at full length the whole turn; past it, the blade bitten into the
			# stones and his helm down at it; then wrenched out.
			if f < 4:
				return _shown("round_hit", jolt if f == 0 else Vector3.ONE)
			return _shown("cut2" if f < 7 else "wrench")
		"hooks_warn":
			# At the ring; then torn out of it and drawn back, shaking.
			return _shown("hooks0") if f < 4 else _shown("hooks1", shiver)
		"hooks":
			# Flung; then held, the chains run out, straining at them.
			if f < 2:
				return _shown("hooks_hit", jolt if f == 0 else Vector3(1.04, 0.96, 1.04))
			return _shown("hooks_hit", shiver if f > 5 else Vector3.ONE)
	return _shown("stand%d" % posmod(floori(clock * 2.0), 2))


## A drawing by name, or the one it falls back to until it is cut.
static func _shown(name: String, squash := Vector3.ONE) -> Array:
	return [name if POSES.has(name) else String(FALLBACK.get(name, "stand0")), squash]
## His kit: the blade, what the oath and the rope are made of, the hooks of his
## seal, what is inside him, the crows that know him and his fire.
const KIT := ["sword", "seal", "hook", "chain", "stake", "rope", "noose", "crow", "limb", "claw", "eye", "flame0", "flame1", "flame2",
	"gaze_lid", "gaze_open", "gaze_dead", "iris"]
const THROWS := ["sword", "hook", "stake", "crow", "limb", "claw", "eye"]


static func spine_of(p: Dictionary) -> Array:
	return Knife.spine(Vector3(0.0, float(p.get("hip", 3.3)), float(p.get("fore", 0.0))), LENS, p.get("bend", [6, 12, 20, 30]), p.get("sway", []))


static func _fwd(d: Vector3) -> Vector3:
	var f := Vector3.BACK - d * d.z
	if f.length_squared() < 0.01:
		f = Vector3.UP - d * d.y
	return f.normalized()


## The body's own frame at the chest: x his left, y up the body, z ahead of it.
static func _torso(pts: Array) -> Basis:
	var low: Vector3 = pts[1]
	var high: Vector3 = pts[3]
	var up := (high - low).normalized()
	var f := _fwd(up)
	return Basis(up.cross(f), up, f)


## The helm's frame: its middle, y up through its crown, z out of where a face would be.
static func helm_of(p: Dictionary, pts: Array) -> Transform3D:
	var sh: Vector3 = pts[3]
	var top: Vector3 = pts[4]
	var d := (top - sh).normalized()
	var f := _fwd(d)
	var b := Basis(d.cross(f), d, f) * Basis(Vector3.RIGHT, -float(p.get("look", 0.5)))
	return Transform3D(b, top + d * 0.25 + b.y * 0.66)


## The knot of the rope at his neck: what he is hoisted by.
static func _knot_of(pts: Array) -> Vector3:
	var sh: Vector3 = pts[3]
	var top: Vector3 = pts[4]
	var d := (top - sh).normalized()
	var f := _fwd(d)
	return top + d.cross(f) * 1.02 - d * 0.12 - f * 0.02


## The fist that holds the sword, in his own frame.
static func hand(pose: String) -> Vector3:
	var p: Dictionary = POSES.get(pose, POSES["stand0"])
	return p.get("right", Vector3(-2.05, 2.5, 0.35))


## Where the hoisting rope leaves the knot at his neck, in his own frame.
static func neck_at(pose: String) -> Vector3:
	return _knot_of(spine_of(POSES.get(pose, POSES["stand0"])))


## The eye, in his own frame, where it looks out of the torn helm.
static func eye_at(pose: String) -> Vector3:
	var p: Dictionary = POSES.get(pose, POSES["stand0"])
	var hx := helm_of(p, spine_of(p))
	return hx * Vector3(0.0, -0.05, 0.85)


## A seal on his breastplate, in his own frame: its face out of the plate.
static func seal_xf(pose: String, k: int) -> Transform3D:
	var p: Dictionary = POSES.get(pose, POSES["stand0"])
	var pts: Array = spine_of(p)
	var tf := _torso(pts)
	var s: Vector2 = SEALS[k]
	var mid: Vector3 = pts[2]
	# The plate's front at that height and that far across (the body's hide).
	var deep := lerpf(1.0, 0.86, clampf(-s.y, 0.0, 1.0))
	var wide := lerpf(1.5, 1.6, clampf(s.y, 0.0, 1.0))
	var front := deep * sqrt(maxf(0.05, 1.0 - (s.x / wide) * (s.x / wide)))
	var at := mid + tf.y * s.y + tf.x * s.x + tf.z * (front + 0.04)
	var out := (tf.z + tf.x * (s.x / wide) * 0.5).normalized()
	var up := (tf.y - out * tf.y.dot(out)).normalized()
	return Transform3D(Basis(up.cross(out), up, out), at)


static func seal_at(pose: String, k: int) -> Vector3:
	return seal_xf(pose, k).origin


## Where the eye (gaze) is set over his helm for a body placed at `body` (encounter.gd
## stand: leaned to the page, as large as he is drawn), in the world: on the helm's
## face side, out before it and turned square to the page, whichever way he looks.
static func gaze_xf(body: Transform3D, pose: String) -> Transform3D:
	var p: Dictionary = POSES.get(pose, POSES["stand0"])
	var hx := helm_of(p, spine_of(p))
	var size := body.basis.y.length()
	var face := (body.basis * hx.basis.z).normalized()
	var at := body * (hx.origin - hx.basis.y * 0.1) + face * 0.4 * size + EYE_WORLD * size
	return Transform3D(Basis(Vector3.RIGHT, -1.08) * Basis.from_scale(Vector3.ONE * size * GAZE_SIZE), at)


## The sword laid from its grip to its point, its flat turned to `eye`.
static func sword_xf(hilt: Vector3, tip: Vector3, eye := EYE_WORLD) -> Transform3D:
	var y := (hilt - tip).normalized()
	var z := eye - y * eye.dot(y)
	if z.length_squared() < 0.01:
		z = Vector3.BACK - y * y.z
	z = z.normalized()
	return Transform3D(Basis(y.cross(z), y, z), hilt)


# ------------------------------------------------------------------ the body
static func body(pose: String) -> Knife:
	var k := Knife.new()
	_body(k, POSES[pose])
	return k


static func _body(k: Knife, p: Dictionary) -> void:
	var pts: Array = spine_of(p)
	var hip: Vector3 = pts[0]
	var sh: Vector3 = pts[3]
	var top: Vector3 = pts[4]
	var tf := _torso(pts)
	var open := float(p.get("open", 0.0))
	var hem := hip + Vector3(0.0, -0.62, -0.05)
	# One mass of plate, hunched: the back swells behind the shoulders.
	var h := Knife.Hide.new([hem, hip, pts[1], pts[2], sh, top], [Vector2(1.02, 0.82), Vector2(0.94, 0.76), Vector2(0.98, 0.8), Vector2(1.5, 1.0), Vector2(1.62, 1.02), Vector2(0.66, 0.62)], 0.0, 3, func(u: float, a: float) -> float: return 1.0 + 0.48 * maxf(0.0, 1.0 - absf(u - 3.5) * 0.8) * maxf(0.0, -cos(a)))
	k.skin(k.dark, h, 16, INK)
	# The light on the breastplate's turn, on the side the light comes from, dying down it.
	k.gouge(h, Vector2(3.75, -0.82), Vector2(2.25, -0.55), 0.15, BONE, 0.1)
	k.gouge(h, Vector2(3.4, 0.98), Vector2(2.8, 0.88), 0.09, BONE)
	k.gouge(h, Vector2(1.55, -0.7), Vector2(0.75, -0.62), 0.08, BONE)
	_rift(k, h, tf, open)
	if open >= 0.5:
		_split(k, h, tf)
	_legs(k, p, hip)
	_tabard(k, p, h)
	_arms(k, p, sh, tf)
	_pauldrons(k, sh, tf)
	_gorget(k, p, pts)
	var hx := helm_of(p, pts)
	_helm(k, p, hx)
	if p.get("halo_off", false):
		# Fallen: the ring rolled off him, lying on the stones at his side.
		_halo(k, Vector3(-3.3, 0.35, 1.2), Vector3(1.0, 0.0, 0.0), Vector3(0.0, 0.12, -1.0).normalized(), Vector3.UP, top, false)
	else:
		# Laid back half way to a crown, so it opens to the page however he turns.
		var b := hx.basis
		var tilt := Basis(b.x, -0.75) * Basis(b.z, 0.22)
		_halo(k, hx.origin - b.z * 0.5 + b.y * 0.62, tilt * b.x, tilt * b.y, tilt * b.z, top, true, p.get("torn", false))
	if p.get("fistful", false):
		_fistful(k, p.get("right", Vector3.ZERO), -1.0, tf)
		_fistful(k, p.get("left", Vector3.ZERO), 1.0, tf)
	if int(p.get("limbs", 0)) > 0:
		_inside(k, p, h, tf, hx)
	if float(p.get("hang", 0.0)) > 0.5:
		# The crows ride him while he hangs.
		_crow(k, Transform3D(Basis(Vector3.UP, 0.7), sh + tf * Vector3(-1.75, 0.95, 0.1)), true)
		_crow(k, Transform3D(Basis(Vector3.UP, -2.2), sh + tf * Vector3(1.55, 0.85, -0.2)), true)
	if p.get("eaten", false):
		# His back, uppermost as he lies, opened beside the split down his spine, and his hip;
		# bones of him dragged out on to the stones.
		_bitten(k, h, 1.5, 3.8, PI + 0.42, 0.62, 5)
		_bitten(k, h, 0.4, 1.3, PI - 0.7, 0.42, 2, 5)
		_gnawed_bone(k, Vector3(2.9, 0.2, 1.6), Vector3(3.8, 0.2, 0.2), 0.2)
		_gnawed_bone(k, Vector3(-2.5, 0.16, -0.5), Vector3(-1.8, 0.16, -1.4), 0.15)


## Half eaten (beta 4): the Cherub's cut (cherub_meshes.gd `bitten`), here too so that preview.py
## prints him alone. The black opened on a raw bed of red, the ribs across it in bone, the lip
## bitten black all round.
static func _bitten(k: Knife, h: Knife.Hide, u0: float, u1: float, a: float, half: float, ribs := 4, lips := 9) -> void:
	k.crest(h, u0, u1, a - 0.03, a + 0.03, half, RED, 0.05, k.pale)
	for j in ribs:
		var t := (j + 0.7) / (ribs + 0.6)
		var u := lerpf(u0, u1, t)
		var w := half * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t) * 0.85
		_rib(k, h, u, a, w, 0.05 * signf(u1 - u0))
	for j in lips:
		var t := (j + 0.5) / float(lips)
		var u := lerpf(u0, u1, t)
		var w := half * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t)
		for s: float in [-1.0, 1.0]:
			if (j + (1 if s > 0.0 else 0)) % 3 == 0:
				continue
			k.sliver(h.at(u, a + s * (w + 0.10), 0.075), h.at(u + 0.03, a + s * maxf(0.0, w - 0.18 - 0.08 * (j % 2)), 0.075), 0.06, h.out(u, a + s * w), INK)


## A rib across a wound, bowed up out of the red: a flat bar of bone, thick in its middle
## (eight triangles, where a tube was forty-eight; the Forsworn half eaten sat over the
## 6000 triangle budget).
static func _rib(k: Knife, h: Knife.Hide, u: float, a: float, w: float, lean: float) -> void:
	var last := []
	for q in 5:
		var s := q / 4.0
		var at := u + lean * s
		var across := a + w * (2.0 * s - 1.0)
		var grow := 0.07 + 0.09 * sin(PI * s)
		var thick: float = [0.05, 0.085, 0.10, 0.085, 0.05][q]
		var now := [h.at(at - thick, across, grow), h.at(at + thick, across, grow)]
		if q:
			k.pale.quad(last[0], last[1], now[1], now[0], BONE, h.middle(at))
		last = now


## His sign with the eye: the plate split from his gorget to his belt and stood open
## on what is inside, a long pale wound with its ribs across it in black; burst wide
## in Ward III, a hollow down its middle where his limbs come out. His backplate is
## split down his spine too, its knuckles black, so he is known from behind.
const RIFT_TOP := 4.3
const RIFT_LOW := 1.6


static func _rift_half(u: float, half: float) -> float:
	var t := clampf((RIFT_TOP - u) / (RIFT_TOP - RIFT_LOW), 0.0, 1.0)
	return half * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t)


static func _rift(k: Knife, h: Knife.Hide, tf: Basis, open: float) -> void:
	var half := 0.62 if open >= 0.5 else 0.42
	k.crest(h, RIFT_TOP, RIFT_LOW, -0.04, 0.03, half, BONE, 0.05, k.pale)
	if open >= 0.5:
		# The hollow down its middle (the ribs across it are _split's).
		k.crest(h, RIFT_TOP - 0.3, RIFT_LOW + 0.45, 0.02, -0.03, 0.24, INK, 0.075, k.pale)
	else:
		# The gaps between its ribs, bowed down at their middles.
		for u: float in [3.62, 3.05, 2.5]:
			var w := _rift_half(u, half) * 0.84
			k.sliver(h.at(u, -w, 0.085), h.at(u + 0.06, w, 0.085), 0.048, h.out(u, 0.0), INK, -tf.y * 0.13, k.pale)
	k.crest(h, 4.05, 2.05, PI + 0.03, PI - 0.02, 0.19, BONE, 0.05, k.pale)
	for j in 3:
		var u := 3.55 - 0.42 * float(j)
		var w := 0.1
		k.sliver(h.at(u, PI - w, 0.085), h.at(u - 0.04, PI + w, 0.085), 0.05, h.out(u, PI), INK, Vector3.ZERO, k.pale)


## The plate burst from within: its two halves pried apart, the quilted linen under
## it torn, ribs of something in the dark between.
static func _split(k: Knife, h: Knife.Hide, tf: Basis) -> void:
	var torn := [0.14, 0.24, 0.11, 0.28, 0.16, 0.22, 0.06]
	for s: float in [-1.0, 1.0]:
		# A shard of breastplate bent out on its hinge.
		var root := h.at(3.0, s * 0.78, 0.02)
		var out := (h.out(3.0, s * 0.78) + tf.x * s * 0.9).normalized()
		var xf := Knife.set_to(root, tf.y, out)
		k.plate(k.dark, [Vector2(-0.05, -1.25), Vector2(0.55, -1.0), Vector2(0.78, -0.2), Vector2(0.62, 0.55), Vector2(0.7, 0.95), Vector2(0.2, 1.3), Vector2(-0.05, 1.1)], xf, 0.12, INK)
		k.sliver(xf * Vector3(0.12, 1.05, 0.08), xf * Vector3(0.66, -0.15, 0.08), 0.1, xf.basis.z)
		# The padding torn along the split's edge.
		var edge := []
		var widths := []
		for i in 7:
			var u := 4.2 - 2.55 * float(i) / 6.0
			edge.append(h.at(u, s * (_rift_half(u, 0.62) + 0.06 + 0.06 * sin(float(i) * 2.3 + s)), 0.06))
			widths.append(torn[i])
		k.strap(k.pale, edge, widths, 0.06, h.out(3.0, 0.0), LINEN)
	# What is inside: ribs of bone across the hollow.
	for j in 3:
		var u := 2.45 + 0.55 * float(j)
		k.sliver(h.at(u, -0.3, 0.11), h.at(u + 0.1, 0.31, 0.11), 0.11 - 0.012 * float(j), h.out(u, 0.0), BONE, tf.y * -0.12)


static func _legs(k: Knife, p: Dictionary, hip: Vector3) -> void:
	var kneel := int(p.get("kneel", 0))
	var hang := float(p.get("hang", 0.0))
	var step := float(p.get("step", 0.0))
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.58, -0.22, 0.0)
		if kneel == 2 or (kneel == 1 and s < 0.0):
			# On his knee: the knee on the stones ahead, the shin flat behind it.
			var knee := Vector3(s * 0.82, 0.34, hip.z + 1.05)
			var heel := Vector3(s * 0.88, 0.24, hip.z - 1.6)
			k.dark.tube([top, top.lerp(knee, 0.5) + Vector3(0.0, 0.1, 0.0), knee], [0.74, 0.66, 0.5], INK, 9)
			k.dark.tube([knee, knee.lerp(heel, 0.5) + Vector3(0.0, 0.06, 0.0), heel], [0.46, 0.42, 0.3], INK, 8)
			_poleyn(k, knee, Vector3(0.0, 0.45, 1.0).normalized())
			_sabaton(k, heel, Vector3(0.0, 0.3, -1.0).normalized())
			k.sliver(knee + Vector3(-0.32, 0.38, -0.3), heel + Vector3(-0.28, 0.32, 0.4), 0.09, Vector3(-0.4, 1.0, 0.0).normalized())
			continue
		var foot := Vector3(s * 0.8, 0.0, hip.z * 0.5 + step * s * 0.85)
		var ahead := Vector3.BACK
		if kneel == 1:
			# The other foot planted before him, its knee up.
			foot = Vector3(s * 0.95, 0.0, hip.z + 1.75)
		if hang > 0.5:
			# Slack: straight down from the hip, a little apart, the toes dropped.
			foot = top + Vector3(s * 0.22, -3.42, 0.12 - 0.22 * s)
			ahead = Vector3(0.04 * s, -0.92, 0.38).normalized()
		var knee := k.limb(k.dark, top, foot + Vector3(0.0, 0.26, 0.0), Vector2(1.8, 1.7), Vector3.BACK, [0.74, 0.66, 0.52, 0.5, 0.37], INK, 9)
		_poleyn(k, knee, (Vector3.BACK + Vector3.UP * 0.3).normalized())
		_sabaton(k, foot, ahead)
		# The light down the greave's front.
		k.sliver(knee + Vector3(-0.3, -0.2, 0.3), foot + Vector3(-0.26, 0.7, 0.22), 0.1, Vector3(-0.5, 0.3, 1.0).normalized())


static func _poleyn(k: Knife, knee: Vector3, out: Vector3) -> void:
	k.dark.gem(knee + out * 0.3, out, 0.42, INK)
	k.sliver(knee + out * 0.42 + Vector3(-0.3, 0.12, 0.0), knee + out * 0.5 + Vector3(0.12, 0.3, 0.0), 0.08, out)


static func _sabaton(k: Knife, at: Vector3, ahead: Vector3) -> void:
	k.dark.tube([at + Vector3(0.0, 0.24, 0.0) - ahead * 0.32, at + Vector3(0.0, 0.14, 0.0) + ahead * 0.25, at + Vector3(0.0, 0.05, 0.0) + ahead * 0.78], [0.35, 0.3, 0.09], INK, 7)


## The King's tabard, torn to strips at his belt, the hems burnt black.
static func _tabard(k: Knife, p: Dictionary, h: Knife.Hide) -> void:
	var step := float(p.get("step", 0.0))
	var hang := float(p.get("hang", 0.0))
	for r: Array in TABARD:
		var a: float = r[0]
		var w: float = r[1]
		var long: float = r[2]
		var swing: float = r[3]
		var root := h.at(1.15, a, 0.1)
		var out := h.out(1.15, a)
		var flat_out := Vector3(out.x, 0.0, out.z).normalized()
		var path := []
		for i in 5:
			var t := float(i) / 4.0
			var at := root + Vector3.DOWN * long * t + flat_out * (0.3 + 0.4 * t) * t + Vector3(0.0, 0.0, -0.3 * step * swing * (1.0 - hang)) * t * t
			if at.y < 0.07:
				# What reaches the stones lies on them.
				at = Vector3(at.x, 0.07, at.z) + flat_out * (0.07 - at.y) * 0.8
			path.append(at)
		var widths := [w, w * 1.06, w * 1.0, w * 0.84, w * 0.42]
		k.strap(k.pale, path, widths, 0.05, out, LINEN)
		if absf(a) < 0.2:
			_gallows(k, path[0], path[1], out)
		# The burnt hem: a black band over its last stretch.
		var tip: Vector3 = path[4]
		var near: Vector3 = path[3]
		k.strap(k.pale, [near.lerp(tip, 0.25) + out * 0.03, near.lerp(tip, 0.75) + out * 0.03, tip + out * 0.03], [w * 0.86, w * 0.66, w * 0.44], 0.05, out, INK)


## The Hanged King's device on his champion's tabard: a gallows, black on the linen.
static func _gallows(k: Knife, from: Vector3, to: Vector3, out: Vector3) -> void:
	var down := (to - from).normalized()
	var across := down.cross(out).normalized()
	var o := out * 0.05
	var foot := from + down * 1.0 + o
	var head := from + down * 0.12 + o
	k.sliver(foot - across * 0.06, head - across * 0.1, 0.11, out, INK, Vector3.ZERO, k.pale)
	k.sliver(head - across * 0.2, head + across * 0.36 + down * 0.04, 0.09, out, INK, Vector3.ZERO, k.pale)
	k.sliver(head + across * 0.28, head + across * 0.24 + down * 0.42, 0.06, out, INK, Vector3.ZERO, k.pale)
	k.pale.tube([head + across * 0.24 + down * 0.5, head + across * 0.36 + down * 0.6, head + across * 0.24 + down * 0.72, head + across * 0.12 + down * 0.6, head + across * 0.24 + down * 0.5], [0.035, 0.035, 0.035, 0.035, 0.035], INK, 4)


static func _arms(k: Knife, p: Dictionary, sh: Vector3, tf: Basis) -> void:
	var hang := float(p.get("hang", 0.0))
	for s: float in [-1.0, 1.0]:
		var from_at := sh + tf * Vector3(s * 1.5, -0.4, 0.0)
		var to: Vector3 = p.get("left" if s > 0.0 else "right", Vector3(s * 2.0, 2.6, 0.4))
		var bend := (tf * Vector3(s * 0.75, -0.2, -0.65)).normalized()
		var elbow := k.limb(k.dark, from_at, to, Vector2(1.75, 1.65), bend, [0.56, 0.5, 0.45, 0.43, 0.37], INK, 9)
		# The couter, and the light along the top of the forearm.
		var away := (elbow - from_at.lerp(to, 0.5)).normalized()
		k.dark.gem(elbow + away * 0.22, away, 0.36, INK)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = (lit.normalized() if lit.length_squared() > 0.01 else Vector3.BACK) + Vector3(-0.35, 0.0, 0.0)
		k.sliver(elbow.lerp(to, 0.12) + lit * 0.38, elbow.lerp(to, 0.85) + lit * 0.3, 0.1, lit.normalized())
		var back := (tf.z * -1.0 + tf.x * s * 0.4) if hang < 0.5 else tf.z * -1.0
		k.hand(k.dark, to - way * 0.15, way, back, 1.3, 0.95 if s < 0.0 or hang < 0.5 else 0.5, INK, 0.2, s)


## The shoulders: three lames a side, stepped down his arm, the right the greater.
static func _pauldrons(k: Knife, sh: Vector3, tf: Basis) -> void:
	var lit_w := [0.15, 0.12, 0.1]
	for s: float in [-1.0, 1.0]:
		var big := 1.12 if s < 0.0 else 1.0
		for j in 3:
			var drop := 0.33 * float(j)
			var g := big * (1.0 - 0.08 * float(j))
			var out := 0.12 * float(j)
			var torn := s > 0.0 and j == 2
			if torn:
				# The left's lowest lame torn from its rivets, hanging askew by a strap.
				out += 0.25
				drop += 0.3
			var line := [sh + tf * Vector3(s * 0.55, 0.5 - drop, 0.0), sh + tf * Vector3(s * (1.25 + out), 0.64 - drop, 0.02), sh + tf * Vector3(s * (1.85 + out) * big, 0.26 - drop * 1.1, 0.0), sh + tf * Vector3(s * (2.12 + out) * big, -0.4 - drop * 1.2 - (0.3 if torn else 0.0), -0.05)]
			var sizes := [Vector2(0.2, 0.86) * g, Vector2(0.27, 1.1) * g, Vector2(0.25, 1.04) * g, Vector2(0.12, 0.92) * g]
			var lame := Knife.Hide.new(line, sizes, 0.0, 3, Callable(), tf.z)
			k.skin(k.dark, lame, 10, INK)
			# The light along the lame's upper edge, longest at the turn of the shoulder.
			var lit := -s * (1.0 - 0.06 * float(j))
			k.gouge(lame, Vector2(0.35 + 0.15 * float(j), lit), Vector2(2.55, lit * 0.92), float(lit_w[j]) * (1.0 if s < 0.0 else 0.85), BONE, 0.0, 0.03)


## The gorget, and the King's rope still about his neck: its loop hanging loose
## down his breastplate to its knot, the cut end to his belt. Hoisted, it is drawn
## tight under his left ear and runs up from the knot.
static func _gorget(k: Knife, p: Dictionary, pts: Array) -> void:
	var sh: Vector3 = pts[3]
	var top: Vector3 = pts[4]
	var d := (top - sh).normalized()
	var f := _fwd(d)
	var x := d.cross(f)
	k.dark.tube([sh + d * 0.05, top, top + d * 0.32], [0.98, 0.8, 0.7], INK, 10)
	if float(p.get("hang", 0.0)) > 0.5:
		var ring := []
		var widths := []
		for i in 14:
			var a := TAU * float(i) / 13.0
			var r := 0.86 + 0.04 * sin(a * 3.0 + 0.4)
			ring.append(top + d * 0.12 + (x * cos(a) + f * sin(a)) * r)
			widths.append(0.17)
		k.pale.tube(ring, widths, LINEN, 6)
		var knot := _knot_of(pts)
		_coils(k, knot, d, x, f)
		k.pale.tube([knot + d * 0.35, knot + Vector3(0.0, 1.4, 0.0)], [0.16, 0.15], LINEN, 6)
		return
	var tf := _torso(pts)
	var chest: Vector3 = pts[2]
	# The knot hangs to his left, off the split down his plate.
	var knot := chest + tf.y * 0.12 + tf.x * 0.96 + tf.z * 0.86
	var back := top - d * 0.05 - f * 0.78
	var left := top - d * 0.22 + x * 1.0 + f * 0.12
	var right := top - d * 0.22 - x * 1.0 + f * 0.12
	var path := Knife.curve([back, left, left.lerp(knot, 0.5) + tf.z * 0.3 + tf.x * 0.12, knot, right.lerp(knot, 0.5) + tf.z * 0.3 - tf.x * 0.12, right, back], 3)
	var widths := []
	for i in path.size():
		widths.append(0.22 + 0.02 * sin(float(i) * 1.7))
	k.pale.tube(path, widths, LINEN, 6)
	_coils(k, knot, tf.y, tf.x, tf.z)
	# Its cut end down to his belt, frayed.
	var tail := [knot - tf.y * 0.42, knot - tf.y * 0.95 - tf.z * 0.04 - tf.x * 0.1, knot - tf.y * 1.55 - tf.z * 0.12 - tf.x * 0.22, knot - tf.y * 2.1 - tf.z * 0.2 - tf.x * 0.28]
	k.whip(k.pale, tail, 0.2, 0.14, LINEN, 6)
	var end: Vector3 = tail[3]
	var frays := [0.32, 0.42, 0.26]
	for j in 3:
		var way := (-tf.y + tf.x * (float(j) - 1.0) * 0.45 + tf.z * 0.15).normalized()
		k.sliver(end, end + way * float(frays[j]), 0.06, tf.z, BONE)


## A hangman's knot along `up`: coils, a black line between each.
static func _coils(k: Knife, knot: Vector3, up: Vector3, x: Vector3, f: Vector3) -> void:
	k.pale.tube([knot - up * 0.42, knot - up * 0.22, knot, knot + up * 0.22, knot + up * 0.4], [0.27, 0.32, 0.31, 0.32, 0.24], LINEN, 7)
	for j in 3:
		var c := knot + up * (-0.27 + 0.22 * float(j))
		k.sliver(c - x * 0.24 + f * 0.1, c + x * 0.2 + f * 0.2, 0.045, f, INK, Vector3.ZERO, k.pale)

## The bucket helm, with no face: what looks out of it is the eye, cut apart (gaze)
## and set over it turned to the page. In Ward III its plate is torn open round the
## eye, its lips curled out.
static func _helm(k: Knife, p: Dictionary, hx: Transform3D) -> void:
	var b := hx.basis
	var c := hx.origin
	var h := Knife.Hide.new([c - b.y * 0.98, c - b.y * 0.3, c + b.y * 0.55, c + b.y * 0.94], [Vector2(0.82, 0.84), Vector2(0.88, 0.9), Vector2(0.84, 0.86), Vector2(0.8, 0.82)], 0.0, 3, Callable(), b.z)
	k.skin(k.dark, h, 12, INK)
	# The light round its crown, long where it turns to the page.
	k.gouge(h, Vector2(2.9, -1.5), Vector2(2.95, 0.6), 0.14, BONE, 0.0, 0.03)
	if float(p.get("open", 0.0)) < 0.5:
		return
	# Torn open: its lips curl out round a ragged hole about the eye.
	var face := c + b.z * 0.82 - b.y * 0.05
	var shards := [0.22, 0.36, 0.16, 0.3, 0.2, 0.38, 0.14, 0.28, 0.24]
	for i in 9:
		var a := TAU * float(i) / 9.0 + 0.3
		var r0 := 0.62 + 0.06 * sin(float(i) * 2.3)
		var dir := b.x * cos(a) * 1.25 + b.y * sin(a) * 0.95
		k.sliver(face + dir * r0, face + dir * (r0 + float(shards[i])) + b.z * 0.14, 0.09 + 0.03 * float(i % 3), b.z)


## The eye in his helm, his sign (church/forsworn_sealed.gd sets it over the helm,
## turned to the page whichever way he looks): the helm's sight torn wide and a great
## eye filling it, bone, its heart ours. lid: Wards I and II, the brow of plate down
## over it; open: Ward III, its heart cut apart (iris) so it can follow; dead: put
## out, ash. In `xf`: across x, up y, out toward the page +z; a metre is his metre.
const GAZE := {"lid": [0.8, 0.42, 0.3], "open": [0.82, 0.6, 0.48], "dead": [0.8, 0.22, 0.18]}
## The outer corner raised.
const GAZE_TILT := 0.07
## Vast: set over the helm larger than the helm is cut, its torn lips past its sides.
const GAZE_SIZE := 1.2


static func _lid(x: float, half: float, high: float) -> float:
	var t := clampf((x + half) / (2.0 * half), 0.0, 1.0)
	return high * pow(sin(PI * t), 0.75)


static func gaze(k: Knife, state: String, xf: Transform3D) -> void:
	var g: Array = GAZE[state]
	var hw: float = g[0]
	var up: float = g[1]
	var dn: float = g[2]
	var n := 14
	var white := []
	var frame := []
	var ragged := [0.2, 0.3, 0.17, 0.27, 0.34, 0.2, 0.29, 0.22, 0.36, 0.18, 0.28, 0.24, 0.33, 0.19, 0.26]
	for i in n + 1:
		var x := lerpf(-hw, hw, float(i) / float(n))
		var y := _lid(x, hw, up) + GAZE_TILT * x / hw
		white.append(Vector2(x, y))
		frame.append(Vector2(x * (1.0 + float(ragged[i]) * 0.32), y + float(ragged[i]) * (0.6 + 0.4 * _lid(x, hw, 1.0))))
	for i in range(n - 1, 0, -1):
		var x := lerpf(-hw, hw, float(i) / float(n))
		var y := -_lid(x, hw, dn) + GAZE_TILT * x / hw
		white.append(Vector2(x, y))
		frame.append(Vector2(x * (1.0 + float(ragged[n - i]) * 0.2), y - float(ragged[n - i]) * (0.5 + 0.5 * _lid(x, hw, 1.0))))
	# The sight's lips, black and torn ragged round it: they run into the helm's black.
	k.plate(k.marks, frame, Transform3D(xf.basis, xf * Vector3(0.0, 0.0, -0.05)), 0.02, INK, INK)
	k.plate(k.pale, white, xf, 0.06, GREY if state == "dead" else BONE)
	var front := Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.04))
	if state == "dead":
		# Put out: three cuts across the ash.
		for j in 3:
			var x := -0.4 + 0.4 * float(j)
			k.sliver(xf * Vector3(x - 0.13, 0.18, 0.05), xf * Vector3(x + 0.15, -0.15, 0.05), 0.06, xf.basis.z, INK, Vector3.ZERO, k.pale)
		return
	if state == "lid":
		# Its heart under the brow, looking down at what is before him.
		iris(k, Transform3D(xf.basis, xf * Vector3(0.0, 0.01, 0.0)), 0.86)
		# The brow: the plate pressed down over the top of it, its lower edge torn.
		var brow := []
		for i in n + 1:
			var x := lerpf(-hw, hw, float(i) / float(n))
			brow.append(Vector2(x * 1.04, _lid(x, hw, up) + GAZE_TILT * x / hw + 0.06))
		for i in range(n, -1, -1):
			var x := lerpf(-hw, hw, float(i) / float(n)) * 0.98
			var torn := 0.05 * float(i % 2) + (0.04 if i % 3 == 0 else 0.0)
			var low := minf(0.25 - torn, _lid(x, hw, up) - 0.02)
			brow.append(Vector2(x, low + GAZE_TILT * x / hw))
		k.plate(k.marks, brow, Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.085)), 0.01, INK, INK)
		# The light along the brow's fold, from the upper left.
		k.sliver(xf * Vector3(-0.68, 0.17, 0.1), xf * Vector3(-0.12, 0.43, 0.1), 0.085, xf.basis.z)
		return
	# Open: teeth of torn plate along both lips, the light on the upper's.
	for t: Array in [[-0.55, 0.12], [-0.22, 0.16], [0.12, 0.11], [0.45, 0.15]]:
		var x: float = t[0]
		var y := _lid(x, hw, up) + GAZE_TILT * x / hw
		k.plate(k.marks, [Vector2(x - 0.08, y + 0.06), Vector2(x + 0.07, y + 0.06), Vector2(x + 0.015, y - float(t[1]))], front, 0.01, INK, INK)
	for t: Array in [[-0.36, 0.1], [0.02, 0.13], [0.38, 0.09]]:
		var x: float = t[0]
		var y := -_lid(x, hw, dn) + GAZE_TILT * x / hw
		k.plate(k.marks, [Vector2(x - 0.07, y - 0.06), Vector2(x + 0.015, y + float(t[1])), Vector2(x + 0.075, y - 0.06)], front, 0.01, INK, INK)
	k.sliver(xf * Vector3(-0.78, up * 0.55 + 0.12, 0.06), xf * Vector3(-0.1, up + 0.14, 0.06), 0.09, xf.basis.z)


## The eye's heart: a disc of our red in a ring of black, its pupil a black slot, a
## fleck of the light on it; `size` of the open eye's.
static func iris(k: Knife, xf: Transform3D, size := 1.0) -> void:
	var ring := []
	var red := []
	var pupil := []
	for i in 16:
		var a := TAU * float(i) / 16.0
		ring.append(Vector2(cos(a), sin(a)) * 0.35 * size)
		red.append(Vector2(cos(a), sin(a)) * 0.29 * size)
		pupil.append(Vector2(cos(a) * 0.075, sin(a) * 0.17) * size)
	k.plate(k.marks, ring, Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.045)), 0.01, INK, INK)
	k.plate(k.marks, red, Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.055)), 0.01, RED, RED)
	k.plate(k.marks, pupil, Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.065)), 0.01, INK, INK)
	k.marks.gem(xf * (Vector3(-0.12, 0.13, 0.075) * size), xf.basis.z, 0.05 * size, BONE)


## An eye: a ball of bone, its heart ours, a slit of black down it. Put out, ash.
static func _eye(k: Knife, c: Vector3, out: Vector3, up: Vector3, r: float, dead: bool) -> void:
	var ball := Knife.Hide.new([c - out * r * 0.6, c, c + out * r * 0.55, c + out * r * 0.86], [r * 0.4, r, r * 0.86, r * 0.3], 0.0, 2, Callable(), up)
	k.skin(k.pale, ball, 12, GREY if dead else BONE)
	if dead:
		for j in 3:
			var a := 0.6 + 2.1 * float(j)
			var way := up * cos(a) + out.cross(up) * sin(a)
			k.sliver(c + out * r * 0.9, c + out * r * 0.55 + way * r * 0.85, 0.06, out, INK, Vector3.ZERO, k.pale)
		return
	k.marks.gem(c + out * r * 0.9, out, r * 0.5, RED)
	k.sliver(c + out * r * 1.02 + up * r * 0.42, c + out * r * 1.02 - up * r * 0.42, r * 0.1, out, INK)


## The ring of hooks: an iron ring, broken, the hooks of three sizes on it all
## curling the one way; `cx`, `cy` its plane, `face` toward the page.
static func _halo(k: Knife, rc: Vector3, cx: Vector3, cy: Vector3, face: Vector3, neck: Vector3, worn: bool, torn := false) -> void:
	var rr := 1.42
	var ring := []
	var widths := []
	for i in 16:
		var a := 0.3 + (TAU - 0.95) * float(i) / 15.0
		ring.append(rc + (cx * cos(a) + cy * sin(a)) * rr * (1.0 + 0.03 * sin(a * 3.0)))
		widths.append(0.14)
	k.dark.tube(ring, widths, INK, 6)
	# The light all along its outer edge, broken where the hooks stand on it.
	var arc := []
	for i in 13:
		var a := 0.42 + (TAU - 1.2) * float(i) / 12.0
		arc.append(rc + (cx * cos(a) + cy * sin(a)) * (rr + 0.06) + face * 0.1)
	for i in 6:
		var a0: Vector3 = arc[i * 2]
		var a1: Vector3 = arc[i * 2 + 2]
		k.sliver(a0, a1, 0.1 if i % 2 == 0 else 0.085, face, BONE, (a0 + a1 - rc * 2.0).normalized() * 0.07)
	for row: Array in HOOKS:
		var a: float = row[0]
		var long: float = row[1]
		var o := cx * cos(a) + cy * sin(a)
		var t := cy * cos(a) - cx * sin(a)
		var at := rc + o * rr
		k.dark.gem(at, face, 0.2, INK)
		if torn:
			# Torn out of it: a bent stub where each stood, the iron bright at the tear.
			k.dark.tube([at, at + o * 0.34 + t * 0.12], [0.19, 0.13], INK, 6)
			k.marks.gem(at + o * 0.34 + t * 0.12 + face * 0.08, face, 0.1, BONE)
			continue
		if long < 0.7:
			# One snapped at the shank, its break pale.
			k.dark.tube([at, at + o * long + t * 0.05], [0.19, 0.12], INK, 6)
			k.marks.gem(at + o * long + t * 0.05 + face * 0.08, face, 0.11, BONE)
			continue
		var hook := [at - o * 0.08, at + o * long * 0.55, at + o * long * 0.95 + t * long * 0.1, at + o * long * 0.98 + t * long * 0.42, at + o * long * 0.74 + t * long * 0.56, at + o * long * 0.6 + t * long * 0.46]
		k.dark.tube(hook, [0.19, 0.16, 0.14, 0.11, 0.07, 0.02], INK, 6)
		# The light down its shank and round the outside of its crook to the point.
		var p1: Vector3 = hook[1]
		var p2: Vector3 = hook[2]
		var p3: Vector3 = hook[3]
		var p4: Vector3 = hook[4]
		k.sliver(at + o * 0.15 - t * 0.12 + face * 0.1, p2 - t * 0.1 + face * 0.1, 0.1, face)
		k.sliver(p2 + o * 0.08 + face * 0.1, p4 + o * 0.06 + face * 0.08, 0.085, face, BONE, (p3 - p1.lerp(p4, 0.5)).normalized() * 0.08)
	if worn:
		# It stands on a post from his back.
		k.dark.tube([rc - cy * rr * 0.92, neck - face * 0.55], [0.15, 0.2], INK, 6)


## The hooks torn from his ring, a fistful: three shanks fanned out of the fist at `at`
## (s: his left 1, right -1), their crooks curled out, points and barbs the enemy's, the
## ends of their chains hanging from it.
static func _fistful(k: Knife, at: Vector3, s: float, tf: Basis) -> void:
	for j in 3:
		var fan := (float(j) - 1.0) * 0.5
		var up := (tf.y * cos(fan) + tf.x * s * sin(fan) * 1.2 + tf.x * s * 0.45).normalized()
		var out := (tf.x * s - up * up.dot(tf.x * s)).normalized()
		var xf := Transform3D(Basis(up.cross(out), up, out) * Basis.from_scale(Vector3.ONE * (0.92 + 0.12 * float(j % 2))), at + up * 0.25)
		# The kit's hook (hook()) without the ring its chain runs through, which the fist hides.
		k.dark.tube([xf * Vector3(0.0, -0.3, 0.0), xf * Vector3(0.03, 0.9, 0.0), xf * Vector3(0.0, 2.0, 0.0)], [0.13, 0.12, 0.11], INK, 5)
		k.pale.tube([xf * Vector3(0.0, 1.98, 0.0), xf * Vector3(0.0, 2.42, 0.18), xf * Vector3(0.0, 2.34, 0.58), xf * Vector3(0.0, 1.98, 0.72), xf * Vector3(0.0, 1.62, 0.55)], [0.11, 0.1, 0.09, 0.065, 0.02], TRIM, 5)
		k.sliver(xf * Vector3(-0.1, 0.15, 0.08), xf * Vector3(-0.08, 1.85, 0.07), 0.07, (xf.basis * Vector3(-0.5, 0.2, 1.0)).normalized())
	# The chains' ends, swinging down out of the fist.
	var hang := at - tf.y * 0.2
	k.pale.tube([hang, hang + Vector3(0.12 * s, -0.7, -0.1), hang + Vector3(0.05 * s, -1.35, 0.05)], [0.085, 0.07, 0.05], TRIM, 5)


## What is inside him, come out through the split: black limbs of several joints,
## hooked; a stalk to the eye where he has set it down.
static func _inside(k: Knife, p: Dictionary, h: Knife.Hide, tf: Basis, hx: Transform3D) -> void:
	var n := int(p.get("limbs", 0))
	var to := []
	if n == 2:
		# They grip the edges of the split and pry it open.
		to = [h.at(3.3, -0.95, 0.25) + tf.z * 0.5, h.at(2.6, 0.95, 0.25) + tf.z * 0.45]
	elif n == 3:
		to = [Vector3(-3.0, 0.35, 3.2), Vector3(0.35, 0.35, 4.3), Vector3(3.1, 0.35, 2.9)]
	elif n == 4:
		to = [Vector3(-2.7, 0.2, 1.8), Vector3(2.6, 0.2, 2.1)]
	else:
		# Slack: hanging out of him to the stones.
		to = [Vector3(-1.1, 0.12, 2.3), Vector3(0.9, 0.12, 2.6)]
	for j in to.size():
		if p.get("eaten", false) and j == 1:
			# Eaten: one of them gnawed off (its bone lies on the stones, `_gnawed_bone`).
			continue
		var root := h.at(2.75 + 0.5 * float(j % 2), (float(j) - 0.5) * 0.35, 0.0)
		var end: Vector3 = to[j]
		var reach := (end - root).length() if n != 2 else 1.4
		var arch := Vector3.UP * (0.25 + 0.18 * reach)
		var path := Knife.curve([root, root.lerp(end, 0.36) + arch, root.lerp(end, 0.7) + arch * 0.55, end], 3)
		var widths := []
		for i in path.size():
			var t := float(i) / float(path.size() - 1)
			widths.append(lerpf(0.34, 0.07, t) + (0.06 if i == 3 or i == 6 else 0.0))
		k.dark.tube(path, widths, INK, 7)
		var last: Vector3 = path[path.size() - 2]
		var way := (end - last).normalized()
		var side := way.cross(Vector3.UP).normalized()
		k.dark.tube([end, end + way * 0.35 + Vector3.UP * 0.32, end + way * 0.55 + Vector3.UP * 0.06, end + way * 0.42 - Vector3.UP * 0.14 + side * 0.04], [0.12, 0.1, 0.06, 0.02], INK, 5)
		var a: Vector3 = path[1]
		var b: Vector3 = path[path.size() - 3]
		k.sliver(a + Vector3.UP * 0.28, b + Vector3.UP * 0.12, 0.09, Vector3.UP)
	if n == 4:
		# The stalk down to the eye set on the stones before him.
		var from_at := hx * Vector3(0.0, -0.05, 0.6)
		var eye_at := Vector3(0.0, 0.5, 2.4)
		var stalk := Knife.curve([from_at, from_at.lerp(eye_at, 0.5) + Vector3.UP * 0.4, eye_at], 3)
		k.dark.tube(stalk, Knife.taper(0.32, 0.22, stalk.size(), 0.06), INK, 8)


# ------------------------------------------------------------------ the kit
static func kit(k: Knife, what: String) -> void:
	if what == "sword":
		sword(k, Transform3D.IDENTITY)
	elif what == "seal":
		seal(k, Transform3D.IDENTITY)
	elif what == "hook":
		hook(k, Transform3D.IDENTITY)
	elif what == "chain":
		chain(k, Vector3.ZERO, Vector3(1.0, 0.0, 0.0))
	elif what == "stake":
		stake(k, Vector3.ZERO)
	elif what == "rope":
		rope(k)
	elif what == "noose":
		noose(k, Vector3.ZERO)
	elif what == "crow":
		_crow(k, Transform3D.IDENTITY, false)
	elif what == "limb":
		limb(k, Vector3.ZERO, 1.0, 1.0)
	elif what == "claw":
		claw(k, Vector3.ZERO)
	elif what == "eye":
		eye(k, Vector3.ZERO)
	elif what.begins_with("gaze_"):
		gaze(k, what.trim_prefix("gaze_"), Transform3D.IDENTITY)
	elif what == "iris":
		iris(k, Transform3D.IDENTITY)
	else:
		flame(k, int(what.trim_prefix("flame")), Transform3D.IDENTITY)


## The greatsword, its grip at `xf`, the blade down its -y, its flat in its x: black,
## a fuller of bone down it, its edges the enemy's, chipped; the guard drooping.
static func sword(k: Knife, xf: Transform3D) -> void:
	# A wheel of a pommel, the grip, the guard.
	k.dark.tube([xf * Vector3(0.0, 0.62, -0.1), xf * Vector3(0.0, 0.62, 0.1)], [0.27, 0.27], INK, 9)
	k.dark.tube([xf * Vector3(0.0, 0.42, 0.0), xf * Vector3(0.0, -0.45, 0.0)], [0.1, 0.12], DARK, 6)
	k.dark.tube([xf * Vector3(-1.0, -0.78, 0.0), xf * Vector3(-0.55, -0.56, 0.0), xf * Vector3(0.0, -0.5, 0.0), xf * Vector3(0.55, -0.55, 0.0), xf * Vector3(1.02, -0.8, 0.0)], [0.07, 0.12, 0.16, 0.12, 0.08], INK, 6)
	k.sliver(xf * Vector3(-0.85, -0.66, 0.1), xf * Vector3(-0.1, -0.44, 0.1), 0.06, xf.basis.z)
	var blade := [Vector2(-0.31, -0.55), Vector2(0.31, -0.55), Vector2(0.3, -2.05), Vector2(0.2, -2.3), Vector2(0.27, -2.5), Vector2(0.25, -4.6), Vector2(0.17, -6.05), Vector2(0.0, -SWORD_LONG), Vector2(-0.16, -6.1), Vector2(-0.22, -4.95), Vector2(-0.15, -4.75), Vector2(-0.23, -4.5), Vector2(-0.28, -2.6)]
	k.plate(k.dark, blade, xf, 0.1, INK)
	for z: float in [0.062, -0.062]:
		var side := Transform3D(xf.basis, xf * Vector3(0.0, 0.0, z))
		# The fuller, fat below the guard and gone two-thirds down.
		k.plate(k.marks, [Vector2(-0.085, -0.82), Vector2(0.085, -0.82), Vector2(0.075, -3.4), Vector2(0.0, -5.0), Vector2(-0.065, -3.4)], side, 0.01, BONE, BONE)
		# His edge: bone, whetted bright its whole length, notched where it bit.
		k.plate(k.marks, [Vector2(0.16, -0.75), Vector2(0.3, -0.75), Vector2(0.29, -2.0), Vector2(0.15, -2.02)], side, 0.01, BONE, BONE)
		k.plate(k.marks, [Vector2(0.13, -2.62), Vector2(0.27, -2.55), Vector2(0.25, -4.6), Vector2(0.17, -6.05), Vector2(0.0, -SWORD_LONG + 0.05), Vector2(0.07, -5.95), Vector2(0.11, -4.55)], side, 0.01, BONE, BONE)
		# The other, the enemy's ink, broken where it is chipped.
		k.plate(k.marks, [Vector2(-0.28, -0.75), Vector2(-0.2, -0.75), Vector2(-0.19, -4.45), Vector2(-0.27, -4.4)], side, 0.01, TRIM, TRIM)
		k.plate(k.marks, [Vector2(-0.21, -4.98), Vector2(-0.15, -5.0), Vector2(-0.1, -6.0), Vector2(0.0, -SWORD_LONG + 0.05), Vector2(-0.16, -6.08)], side, 0.01, TRIM, TRIM)


## An oath seal: a cake of wax in the enemy's ink with the King's mark pressed in it,
## and two tails of parchment. Its face along +z.
static func seal(k: Knife, xf: Transform3D) -> void:
	var disc := []
	for i in 11:
		var a := TAU * float(i) / 11.0
		var r := 0.36 * (1.0 + 0.09 * sin(a * 3.0 + 0.6) + 0.05 * sin(a * 7.0))
		disc.append(Vector2(cos(a) * r, sin(a) * r + 0.04))
	k.plate(k.pale, disc, Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.06)), 0.1, TRIM)
	# The mark: a gallows, in black.
	var mark := Transform3D(xf.basis, xf * Vector3(0.0, 0.0, 0.12))
	k.plate(k.marks, [Vector2(-0.14, -0.16), Vector2(-0.06, -0.16), Vector2(-0.06, 0.1), Vector2(0.14, 0.1), Vector2(0.14, 0.17), Vector2(-0.14, 0.17)], mark, 0.01, INK, INK)
	k.plate(k.marks, [Vector2(0.09, 0.1), Vector2(0.13, 0.1), Vector2(0.13, -0.02), Vector2(0.09, -0.02)], mark, 0.01, INK, INK)
	for s: float in [-1.0, 1.0]:
		var path := [xf * Vector3(s * 0.08, -0.22, 0.02), xf * Vector3(s * 0.19, -0.58, 0.03), xf * Vector3(s * 0.25, -0.98, 0.02)]
		k.strap(k.pale, path, [0.09, 0.1, 0.08], 0.03, xf.basis.z, LINEN)
		var tip: Vector3 = path[2]
		k.sliver(tip + xf.basis.y * 0.05, tip - xf.basis.y * 0.12 + xf.basis.x * s * 0.06, 0.05, xf.basis.z, INK, Vector3.ZERO, k.pale)


## An iron meat-hook driven into the street: its shank black, its point and barb the
## enemy's, the ring its chain runs through.
static func hook(k: Knife, xf: Transform3D) -> void:
	k.dark.tube([xf * Vector3(0.0, -0.3, 0.0), xf * Vector3(0.03, 0.9, 0.0), xf * Vector3(0.0, 2.0, 0.0)], [0.13, 0.12, 0.11], INK, 6)
	k.pale.tube([xf * Vector3(0.0, 1.98, 0.0), xf * Vector3(0.0, 2.42, 0.18), xf * Vector3(0.0, 2.34, 0.58), xf * Vector3(0.0, 1.98, 0.72), xf * Vector3(0.0, 1.62, 0.55)], [0.11, 0.1, 0.09, 0.065, 0.02], TRIM, 6)
	k.pale.tube([xf * Vector3(0.0, 1.66, 0.6), xf * Vector3(0.0, 1.84, 0.4)], [0.05, 0.012], TRIM, 4)
	k.dark.tube([xf * Vector3(-0.18, 1.3, 0.0), xf * Vector3(0.0, 1.42, 0.18), xf * Vector3(0.18, 1.3, 0.0), xf * Vector3(0.0, 1.2, -0.17), xf * Vector3(-0.18, 1.3, 0.0)], [0.05, 0.05, 0.05, 0.05, 0.05], INK, 4)
	k.sliver(xf * Vector3(-0.1, 0.15, 0.08), xf * Vector3(-0.08, 1.85, 0.07), 0.07, xf.basis * Vector3(-0.5, 0.2, 1.0).normalized())


## A length of chain from `a` to `b` (the kit's is 0 to 1 along +x, stretched between
## two hooks), sagging: its links in the enemy's ink.
static func chain(k: Knife, a: Vector3, b: Vector3) -> void:
	var path := []
	var widths := []
	for i in 15:
		var t := float(i) / 14.0
		path.append(a.lerp(b, t) + Vector3(0.0, -0.42 * sin(t * PI), 0.0))
		widths.append(0.085 if i % 2 == 0 else 0.05)
	k.pale.tube(path, widths, TRIM, 5)


## A stake driven into the street, split at its head, a rope's turns round it.
static func stake(k: Knife, at: Vector3) -> void:
	k.dark.tube([at + Vector3(0.0, -0.25, 0.0), at + Vector3(0.03, 0.6, 0.02), at + Vector3(0.07, 1.45, 0.0), at + Vector3(0.08, 1.66, -0.01)], [0.21, 0.2, 0.18, 0.12], WOOD, 7)
	k.sliver(at + Vector3(-0.08, 1.62, 0.1), at + Vector3(-0.1, 0.9, 0.14), 0.07, Vector3(-0.5, 0.3, 1.0).normalized())
	k.sliver(at + Vector3(0.02, 1.68, 0.06), at + Vector3(0.12, 1.42, 0.16), 0.05, Vector3(0.2, 0.6, 1.0).normalized())
	for j in 2:
		var y := 1.1 + 0.17 * float(j)
		var turn := []
		var widths := []
		for i in 9:
			var a := TAU * float(i) / 8.0
			turn.append(at + Vector3(0.06 + cos(a) * 0.24, y + 0.05 * sin(a + float(j)), sin(a) * 0.24))
			widths.append(0.075)
		k.pale.tube(turn, widths, LINEN, 5)
	# The clods it was driven through.
	var clods := [0.16, 0.11, 0.14, 0.09]
	for j in 4:
		var a := 1.3 * float(j) + 0.4
		k.dark.gem(at + Vector3(cos(a) * 0.42, 0.06, sin(a) * 0.38), Vector3(cos(a) * 0.4, 1.0, sin(a) * 0.4).normalized(), float(clods[j]), DARK)


## The Hanged King's tree (church/hanged_tree.gd), in its own frame: the trunk at the
## origin, the great bough out along +x over the ropes' place (hanged_tree.gd BOUGH_OUT,
## BOUGH_Y). Dead and black; the light only down its sun side (-x, the page's upper
## left) and in the King's old rope, still tied off round the trunk, run up over the
## bough and cut short: trunk, bough and rope stand as a gallows.
const GREAT_BOUGH := [Vector3(0.25, 10.4, 0.0), Vector3(1.35, 12.15, 0.12), Vector3(3.0, 13.5, 0.06), Vector3(4.8, 14.14, 0.0), Vector3(6.35, 14.0, -0.12)]
const ROPE_TIE := 2.7


static func tree(k: Knife) -> void:
	var trunk := Knife.Hide.new([Vector3(0.0, -0.4, 0.0), Vector3(0.05, 1.1, 0.05), Vector3(-0.32, 4.2, 0.18), Vector3(0.05, 7.6, 0.04), Vector3(-0.12, 10.8, -0.12), Vector3(0.22, 13.5, -0.1), Vector3(0.34, 15.7, -0.2)],
		[Vector2(1.46, 1.32), Vector2(1.02, 0.94), Vector2(0.88, 0.8), Vector2(0.8, 0.74), Vector2(0.62, 0.58), Vector2(0.36, 0.34), Vector2(0.08, 0.08)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.12 * sin(a * 5.0 + u * 1.6) + 0.06 * sin(a * 3.0 - u * 2.3))
	k.skin(k.dark, trunk, 12, INK)
	# The sun side: long splits in the bark up its fluting, of no even length, dying out.
	var bark := [[0.12, -0.98, 2.15, -0.64, 0.18], [0.75, -1.34, 1.55, -1.16, 0.1], [1.95, -0.72, 3.65, -0.5, 0.15], [2.45, -1.22, 3.05, -1.04, 0.08],
		[3.35, -0.92, 4.75, -0.66, 0.13], [4.55, -1.18, 5.3, -0.94, 0.09], [5.05, -0.62, 5.75, -0.46, 0.07]]
	for g: Array in bark:
		k.gouge(trunk, Vector2(float(g[0]), float(g[1])), Vector2(float(g[2]), float(g[3])), float(g[4]), BONE, 0.06)
	# Its head split three ways: the trunk's own spike, one up to the bough's side, one broken.
	k.whip(k.dark, [Vector3(0.18, 13.6, -0.08), Vector3(0.85, 15.3, 0.08), Vector3(1.25, 16.7, 0.14), Vector3(1.2, 17.3, 0.1)], 0.3, 0.04, INK, 7)
	k.whip(k.dark, [Vector3(0.0, 14.3, -0.12), Vector3(-0.7, 15.1, -0.3), Vector3(-1.0, 15.5, -0.36)], 0.24, 0.14, INK, 7)
	k.marks.gem(Vector3(-1.02, 15.56, -0.3), Vector3(-0.6, 0.8, 0.1).normalized(), 0.13, BONE)
	# The great bough, crooked up from the trunk and out level over the ropes' place.
	var bough := Knife.curve(GREAT_BOUGH, 4)
	k.dark.tube(bough, Knife.taper(0.68, 0.15, bough.size(), 0.05), INK, 9)
	var top := Vector3(-0.25, 0.92, 0.3).normalized()
	k.sliver(bough[1] + top * 0.6, bough[7] + top * 0.46, 0.13, top)
	k.sliver(bough[9] + top * 0.4, bough[13] + top * 0.32, 0.09, top)
	k.whip(k.dark, [Vector3(2.2, 13.0, 0.02), Vector3(2.45, 14.2, -0.18), Vector3(2.25, 15.1, -0.3)], 0.13, 0.03, INK, 5)
	k.whip(k.dark, [Vector3(5.7, 14.1, -0.08), Vector3(5.95, 14.75, -0.02), Vector3(6.3, 15.2, 0.04)], 0.09, 0.02, INK, 5)
	# The lesser dead limbs: one reaching up on the sun side, one behind, one broken short
	# towards the page (its end pale), one under the bough.
	var reach := [Vector3(-0.3, 6.9, 0.1), Vector3(-1.6, 8.35, 0.6), Vector3(-3.0, 10.2, 1.2), Vector3(-3.5, 12.0, 1.3), Vector3(-3.25, 13.2, 1.2)]
	k.whip(k.dark, reach, 0.46, 0.06, INK, 8)
	var lit := Vector3(-0.45, 0.85, 0.3).normalized()
	k.sliver(reach[0] + lit * 0.42, reach[2] + lit * 0.27, 0.1, lit)
	k.whip(k.dark, [Vector3(-3.0, 10.2, 1.2), Vector3(-4.25, 10.95, 1.5), Vector3(-4.85, 11.85, 1.6)], 0.13, 0.03, INK, 5)
	k.whip(k.dark, [Vector3(-0.1, 11.0, -0.1), Vector3(-0.8, 12.4, -1.0), Vector3(-1.2, 13.4, -1.8), Vector3(-1.35, 15.0, -2.3)], 0.34, 0.05, INK, 7)
	var stub := [Vector3(0.2, 5.4, 0.3), Vector3(1.1, 6.5, 1.5), Vector3(1.8, 7.6, 2.6), Vector3(2.1, 8.0, 2.95)]
	k.whip(k.dark, stub, 0.38, 0.21, INK, 8)
	k.marks.gem(Vector3(2.16, 8.08, 3.02), Vector3(0.4, 0.5, 0.75).normalized(), 0.2, BONE)
	k.whip(k.dark, [Vector3(0.3, 8.6, -0.1), Vector3(1.6, 9.4, -0.6), Vector3(2.6, 10.6, -0.9)], 0.26, 0.04, INK, 6)
	# The roots, gripping the lea; the sun along the backs of those on its side.
	var long := [2.8, 2.2, 3.2, 2.0, 2.6]
	for j in 5:
		var a := TAU * float(j) / 5.0 + 0.4
		var out := Vector3(cos(a), 0.0, sin(a))
		var side := Vector3(-out.z, 0.0, out.x) * (0.35 if j % 2 == 0 else -0.25)
		var l := float(long[j])
		var root := [out * 0.6 + Vector3.UP * 0.85, out * 1.3 + side * 0.2 + Vector3.UP * 0.42, out * l * 0.66 + side * 0.55 + Vector3.UP * 0.2, out * l + side + Vector3.DOWN * 0.2]
		k.whip(k.dark, root, 0.62, 0.17, INK, 7)
		if out.x < 0.35:
			var face := (Vector3.UP * 0.9 - Vector3(0.4, 0.0, 0.0) + out * 0.2).normalized()
			k.sliver(root[1] + face * 0.36, root[2] + face * 0.2, 0.08 + 0.03 * float(j % 2), face)
	# The King's rope: turns round the trunk, up over the bough, down a man's height, cut.
	for j in 3:
		var y := ROPE_TIE + 0.2 * float(j)
		var turn := []
		var widths := []
		for i in 13:
			var a := TAU * float(i) / 12.0
			var r := 1.17 + 0.04 * sin(a * 5.0 + 2.4)
			turn.append(Vector3(cos(a) * r, y + 0.07 * sin(a + float(j)), sin(a) * r * 0.92))
			widths.append(0.115)
		k.pale.tube(turn, widths, LINEN, 5)
	var over := GREAT_BOUGH[3] as Vector3 + Vector3(0.0, 0.36, 0.0)
	var cord := [Vector3(1.05, ROPE_TIE + 0.3, 0.12), over + Vector3(-0.32, -0.02, 0.06), over + Vector3(0.0, 0.05, 0.08), over + Vector3(0.3, -0.1, 0.08), over + Vector3(0.38, -0.6, 0.08), over + Vector3(0.42, -4.1, 0.1)]
	k.pale.tube(cord, [0.115, 0.115, 0.115, 0.115, 0.115, 0.115], LINEN, 6)
	var lay := [0.1, 0.23, 0.31, 0.47, 0.6, 0.74, 0.86]
	for t: float in lay:
		var at: Vector3 = (cord[0] as Vector3).lerp(cord[1], t)
		var d: Vector3 = ((cord[1] as Vector3) - (cord[0] as Vector3)).normalized()
		k.pale.tube([at, at + d * 0.03], [0.124, 0.124], INK, 6)
	var end: Vector3 = cord[5]
	for t: float in [0.3, 0.62]:
		var at: Vector3 = (cord[4] as Vector3).lerp(end, t)
		k.pale.tube([at, at + Vector3(0.0, -0.03, 0.0)], [0.124, 0.124], INK, 6)
	for j in 3:
		var s := float(j) - 1.0
		k.whip(k.pale, [end, end + Vector3(s * 0.12, -0.3, 0.03 * s), end + Vector3(s * 0.22, -0.55 - 0.12 * absf(s), 0.05)], 0.08, 0.02, LINEN, 4)


## The King's signet as it lies in the street (church/signet.gd), larger than life so
## it reads among the swarm: a heavy black ring in its own plane (x, y), facing +z,
## its bezel up at +y with the gallows cut in it, the sun along its upper left.
static func signet(k: Knife) -> void:
	var band := []
	var widths := []
	for i in 19:
		var a := PI * 0.5 + TAU * float(i) / 18.0
		var r := 0.5 + 0.03 * sin(a * 3.0)
		band.append(Vector3(cos(a) * r, sin(a) * r - 0.06, 0.0))
		widths.append(0.13 - 0.04 * maxf(0.0, -sin(a)))
	k.dark.tube(band, widths, INK, 7)
	var lit := Vector3(-0.3, 0.3, 0.9).normalized()
	for arc: Vector2 in [Vector2(3.6, 2.9), Vector2(2.8, 2.25)]:
		k.sliver(Vector3(cos(arc.x) * 0.52, sin(arc.x) * 0.52 - 0.06, 0.12), Vector3(cos(arc.y) * 0.52, sin(arc.y) * 0.52 - 0.06, 0.12), 0.07, lit)
	var bezel := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.56, 0.0))
	k.plate(k.dark, [Vector2(-0.3, -0.2), Vector2(-0.26, 0.2), Vector2(-0.14, 0.3), Vector2(0.18, 0.31), Vector2(0.31, 0.18), Vector2(0.31, -0.18), Vector2(0.17, -0.27), Vector2(-0.16, -0.28)], bezel, 0.16, INK)
	var face := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.56, 0.085))
	k.plate(k.pale, [Vector2(-0.22, -0.16), Vector2(-0.2, 0.15), Vector2(-0.11, 0.23), Vector2(0.14, 0.23), Vector2(0.23, 0.13), Vector2(0.23, -0.14), Vector2(0.13, -0.2), Vector2(-0.12, -0.21)], face, 0.02, BONE)
	# The gallows on it, and its drop.
	var mark := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.56, 0.1))
	k.plate(k.marks, [Vector2(-0.12, -0.15), Vector2(-0.12, 0.15), Vector2(-0.06, 0.15), Vector2(-0.06, -0.15)], mark, 0.01, INK)
	k.plate(k.marks, [Vector2(-0.06, 0.09), Vector2(-0.06, 0.15), Vector2(0.13, 0.15), Vector2(0.13, 0.09)], mark, 0.01, INK)
	k.plate(k.marks, [Vector2(0.08, 0.1), Vector2(0.11, 0.1), Vector2(0.11, -0.02), Vector2(0.08, -0.02)], mark, 0.01, INK)
	k.marks.gem(Vector3(0.095, 0.51, 0.105), Vector3.BACK, 0.045, INK)


## A rope from 0 to (0, 1, 0), stretched to its length: heavy linen, its lay in black.
static func rope(k: Knife) -> void:
	k.pale.tube([Vector3.ZERO, Vector3(0.0, 1.0, 0.0)], [0.12, 0.12], LINEN, 6)
	for t: float in [0.08, 0.19, 0.3, 0.41, 0.52, 0.63, 0.74, 0.85, 0.94]:
		k.pale.tube([Vector3(0.0, t, 0.0), Vector3(0.0, t + 0.007, 0.0)], [0.128, 0.128], INK, 6)


## A noose let down from the bough: its loop round (1 across, stretched to its size)
## and the coils of its knot, the rope going up.
static func noose(k: Knife, at: Vector3) -> void:
	var ring := []
	var widths := []
	for i in 17:
		var a := TAU * float(i) / 16.0
		var r := 1.0 - 0.14 * pow(maxf(0.0, cos(a)), 3.0)
		ring.append(at + Vector3(cos(a) * r, 0.05 * sin(a * 2.0), sin(a) * r))
		widths.append(0.08)
	k.pale.tube(ring, widths, LINEN, 5)
	k.pale.tube([at + Vector3(0.88, -0.05, 0.0), at + Vector3(0.88, 0.25, 0.0), at + Vector3(0.88, 0.5, 0.0), at + Vector3(0.88, 0.72, 0.0)], [0.11, 0.13, 0.13, 0.1], LINEN, 6)
	for j in 3:
		k.pale.tube([at + Vector3(0.88, 0.12 + 0.2 * float(j), 0.0), at + Vector3(0.88, 0.13 + 0.2 * float(j), 0.0)], [0.135, 0.135], INK, 6)
	k.pale.tube([at + Vector3(0.88, 0.72, 0.0), at + Vector3(0.86, 3.0, 0.0), at + Vector3(0.84, 6.0, 0.0)], [0.075, 0.075, 0.075], LINEN, 5)


## A crow: black, its beak the enemy's; stooping with its wings thrown back, or
## perched with them folded. +z where it goes.
static func _crow(k: Knife, xf: Transform3D, perched: bool) -> void:
	var b := xf.basis
	k.dark.tube([xf * Vector3(0.0, 0.0, -0.42), xf * Vector3(0.0, 0.05, -0.1), xf * Vector3(0.0, 0.08, 0.18), xf * Vector3(0.0, 0.12, 0.36)], [0.1, 0.18, 0.16, 0.1], INK, 7)
	k.dark.tube([xf * Vector3(0.0, 0.12, 0.34), xf * Vector3(0.0, 0.16, 0.5)], [0.12, 0.1], INK, 6)
	k.pale.tube([xf * Vector3(0.0, 0.15, 0.55), xf * Vector3(0.0, 0.1, 0.82)], [0.055, 0.012], TRIM, 5)
	for s: float in [-1.0, 1.0]:
		k.marks.gem(xf * Vector3(s * 0.08, 0.21, 0.52), b * Vector3(s * 0.6, 0.8, 0.3).normalized(), 0.03, BONE)
	var tail := Transform3D(b * Basis(Vector3.RIGHT, PI * 0.5 - 0.25), xf * Vector3(0.0, 0.02, -0.38))
	k.plate(k.dark, [Vector2(-0.05, 0.0), Vector2(0.05, 0.0), Vector2(0.17, -0.38), Vector2(0.06, -0.33), Vector2(0.0, -0.42), Vector2(-0.07, -0.34), Vector2(-0.16, -0.36)], tail, 0.03, INK)
	if perched:
		for s: float in [-1.0, 1.0]:
			k.strap(k.dark, [xf * Vector3(s * 0.14, 0.14, 0.22), xf * Vector3(s * 0.16, 0.1, -0.1), xf * Vector3(s * 0.08, 0.06, -0.48)], [0.12, 0.13, 0.05], 0.05, b * Vector3(s, 0.5, 0.0).normalized(), INK)
			k.dark.tube([xf * Vector3(s * 0.06, -0.08, 0.05), xf * Vector3(s * 0.07, -0.3, 0.08)], [0.03, 0.025], INK, 4)
		k.sliver(xf * Vector3(-0.15, 0.2, 0.22), xf * Vector3(-0.16, 0.14, -0.2), 0.04, b * Vector3(-0.6, 0.8, 0.0).normalized())
		return
	var wing := [Vector2(0.0, 0.12), Vector2(0.35, 0.17), Vector2(0.7, 0.13), Vector2(0.95, 0.06), Vector2(1.16, 0.02), Vector2(1.26, -0.1), Vector2(1.1, -0.08), Vector2(1.18, -0.25), Vector2(1.02, -0.2), Vector2(1.04, -0.37), Vector2(0.9, -0.3), Vector2(0.86, -0.45), Vector2(0.72, -0.36), Vector2(0.5, -0.4), Vector2(0.3, -0.35), Vector2(0.12, -0.3), Vector2(0.0, -0.22)]
	for s: float in [-1.0, 1.0]:
		var span := (b * Vector3(s * 0.94, 0.24, -0.24)).normalized()
		var chord := b.z - span * b.z.dot(span)
		chord = chord.normalized()
		var wx := Transform3D(Basis(span, chord, span.cross(chord)), xf * Vector3(s * 0.08, 0.1, 0.12))
		k.plate(k.dark, wing, wx, 0.03, INK)
		k.sliver(wx * Vector3(0.1, 0.1, 0.03), wx * Vector3(0.9, 0.06, 0.03), 0.05, wx.basis.z * signf(wx.basis.z.y + 0.001))


## What reaches across the arena, along +z from `at` for `long` (the kit's is one
## metre, stretched down its lane): a black limb of three joints, the light along
## its back; `fat` its girth.
static func limb(k: Knife, at: Vector3, long: float, fat: float) -> void:
	var path := []
	var ys := [0.0, 0.12, 0.17, 0.14, 0.1, 0.05, 0.0]
	var zs := [0.0, 0.17, 0.34, 0.5, 0.67, 0.84, 1.0]
	var ws := [0.42, 0.35, 0.41, 0.3, 0.33, 0.22, 0.15]
	var widths := []
	for i in 7:
		path.append(at + Vector3(0.0, float(ys[i]) * fat, float(zs[i]) * long))
		widths.append(float(ws[i]) * fat)
	k.dark.tube(path, widths, INK, 8)
	k.sliver(at + Vector3(-0.15, 0.5, 0.04 * long) * Vector3(fat, fat, 1.0), at + Vector3(-0.13 * fat, 0.42 * fat, 0.62 * long), 0.09, Vector3(-0.45, 1.0, 0.0).normalized())


## Its end: three hooked talons, their points the enemy's.
static func claw(k: Knife, at: Vector3) -> void:
	k.dark.tube([at + Vector3(0.0, 0.0, -0.12), at + Vector3(0.0, 0.1, 0.25)], [0.3, 0.34], INK, 7)
	for j in 3:
		var a := (float(j) - 1.0) * 0.5
		var dir := Vector3(sin(a), 0.0, cos(a))
		var r := at + Vector3(0.0, 0.1, 0.25) + dir * 0.12
		var bend := [r, r + dir * 0.58 + Vector3.UP * 0.36, r + dir * 0.95 + Vector3.UP * 0.14, r + dir * 0.86 - Vector3.UP * 0.24]
		k.dark.tube(bend, [0.14, 0.11, 0.07, 0.03], INK, 6)
		var p1: Vector3 = bend[1]
		var p2: Vector3 = bend[2]
		var p3: Vector3 = bend[3]
		k.pale.tube([p2, p3 + dir * 0.02, p3 - Vector3.UP * 0.1 - dir * 0.04], [0.065, 0.035, 0.01], TRIM, 5)
		k.sliver(r + Vector3.UP * 0.1, p1 + Vector3.UP * 0.1, 0.05, Vector3.UP)


## The eye set down on the stones before him to be put out: bone, its heart ours,
## lidded in torn black, its stalk back to him (-z).
static func eye(k: Knife, at: Vector3) -> void:
	var c := at + Vector3(0.0, 0.62, 0.0)
	var lids := [0.95, 0.6, 1.2, 0.75, 1.05, 0.55, 1.15, 0.7, 0.9, 0.65]
	for i in 10:
		var a := TAU * float(i) / 10.0 + 0.2
		var way := Vector3(cos(a), 0.0, sin(a))
		var root := c + way * 0.62 - Vector3.UP * 0.25
		var tip := at + way * (0.75 + float(lids[i])) + Vector3.UP * 0.06
		k.dark.tube([root, root.lerp(tip, 0.5) + Vector3.UP * 0.12, tip], [0.24, 0.17, 0.03], INK, 6)
	k.dark.tube([c - Vector3(0.0, 0.3, 0.45), at + Vector3(0.25, 0.45, -1.4), at + Vector3(-0.1, 0.65, -2.3)], [0.5, 0.38, 0.32], INK, 8)
	k.sliver(at + Vector3(-0.2, 0.75, -0.6), at + Vector3(0.0, 1.0, -2.0), 0.08, Vector3(-0.3, 1.0, 0.0).normalized())
	_eye(k, c, Vector3(0.0, 0.85, 0.53).normalized(), Vector3(0.0, -0.53, 0.85).normalized(), 0.8, false)
	# Its heart turned up to the page, the helm's own (iris).
	var up := Vector3(0.0, 0.85, 0.53).normalized()
	var across := Vector3(0.0, -0.53, 0.85).normalized()
	iris(k, Transform3D(Basis(across.cross(up), across, up), c + up * 0.74), 1.15)


## A tongue of his fire: the enemy's ink, a bone heart, a black line round it.
static func _tongue(k: Knife, root: Vector3, along: Vector3, toward: Vector3, length: float, width: float, bend: float) -> void:
	var xf := Knife.set_to(root, along, toward)
	k.plate(k.pale, [Vector2(-width, 0.0), Vector2(width, 0.0), Vector2(width * 0.8 + bend * 0.2, length * 0.35), Vector2(width * 0.3 + bend * 0.6, length * 0.7), Vector2(bend, length), Vector2(-width * 0.2 + bend * 0.4, length * 0.6), Vector2(-width * 0.7 + bend * 0.1, length * 0.3)], xf, 0.05, TRIM)
	for z: float in [0.04, -0.04]:
		var heart := Knife.set_to(root + xf.basis.z * z, along, toward)
		k.plate(k.marks, [Vector2(-width * 0.38, length * 0.06), Vector2(width * 0.34, length * 0.06), Vector2(width * 0.14 + bend * 0.3, length * 0.38), Vector2(bend * 0.45, length * 0.56), Vector2(-width * 0.24 + bend * 0.15, length * 0.3)], heart, 0.02, BONE)


## Three tongues of it on a black root, never the same twice (`frame`), hooked at
## their tips the one way.
static func flame(k: Knife, frame: int, xf: Transform3D) -> void:
	var leans := [0.0, 0.14, -0.1]
	var talls := [[0.95, 1.4, 0.8], [1.2, 1.1, 0.95], [0.8, 1.3, 1.12]]
	var lean: float = leans[frame % 3]
	var tall: Array = talls[frame % 3]
	for i in 3:
		var x := (float(i) - 1.0) * 0.32
		var h: float = tall[i]
		_tongue(k, xf * Vector3(x, 0.0, 0.0), (xf.basis * Vector3(x * 0.25 + lean, 1.0, 0.0)).normalized(), xf.basis * Vector3.RIGHT, h, 0.2 - 0.04 * absf(float(i) - 1.0), (0.16 if i == 1 else -0.1) + lean * 0.5)
	k.dark.tube([xf * Vector3(-0.55, 0.05, 0.0), xf * Vector3(0.0, 0.1, 0.05), xf * Vector3(0.55, 0.05, 0.0)], [0.1, 0.16, 0.1], INK, 5)


# ------------------------------------------------------------------ the contact sheet
## The whole figure in a pose with his sword where the fight lays it and his seals
## on him, or a sheet of his kit, for preview.py.
static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Dictionary = POSES[name]
	var show: String = p.get("show", "")
	if show == "sword":
		sword(k, sword_xf(Vector3(-1.4, 7.4, 0.0), Vector3(-1.4, 0.0, 0.0), EYE))
		sword(k, sword_xf(Vector3(2.4, 1.0, 1.5), Vector3(2.0, 0.0, -5.4), EYE))
		return k
	if show == "seal":
		for i in 3:
			seal(k, Transform3D(Basis.IDENTITY, Vector3(-1.6 + 1.6 * float(i), 1.6, 0.0)))
		seal(k, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.1, 1.6)))
		return k
	if show == "ring":
		for i in 3:
			hook(k, Transform3D(Basis(Vector3.UP, 0.4 * float(i) - 0.4), Vector3(-3.2 + 3.2 * float(i), 0.0, 0.0)))
		chain(k, Vector3(-3.2, 1.3, 0.0), Vector3(0.0, 1.3, 0.0))
		chain(k, Vector3(0.0, 1.3, 0.0), Vector3(3.2, 1.3, 0.0))
		return k
	if show == "hanged":
		tree(k)
		return k
	if show == "signet":
		signet(k)
		return k
	if show == "tree":
		stake(k, Vector3(-2.6, 0.0, 0.0))
		noose(k, Vector3(1.6, 0.3, 0.0))
		k.pale.tube([Vector3(-2.55, 1.2, 0.0), Vector3(-1.0, 5.5, -1.0)], [0.075, 0.075], LINEN, 5)
		return k
	if show == "crow":
		_crow(k, Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.35), Vector3(-1.4, 1.6, 0.0)), false)
		_crow(k, Transform3D(Basis(Vector3.UP, -2.4), Vector3(1.6, 0.5, 0.0)), true)
		return k
	if show == "inside":
		limb(k, Vector3(-3.2, 0.6, -2.0), 6.0, 1.4)
		claw(k, Vector3(-3.2, 0.6, 4.0))
		eye(k, Vector3(2.6, 0.0, 0.5))
		return k
	if show == "fire":
		for i in 3:
			flame(k, i, Transform3D(Basis.IDENTITY, Vector3(-2.0 + 2.0 * float(i), 0.0, 0.0)))
		return k
	_body(k, p)
	if name != "bow":
		# The eye as the fight sets it over his helm, seen from straight before him.
		var hx := helm_of(p, spine_of(p))
		var state := "dead" if p.get("dead", false) else ("open" if float(p.get("open", 0.0)) > 0.5 else "lid")
		var gx := Transform3D(Basis(Vector3.RIGHT, -0.66) * Basis(Vector3.RIGHT * GAZE_SIZE, Vector3.UP * GAZE_SIZE, Vector3.BACK * GAZE_SIZE), hx.origin - hx.basis.y * 0.1 + hx.basis.z * 0.4 + EYE)
		gaze(k, state, gx)
		if state == "open":
			iris(k, Transform3D(gx.basis, gx * Vector3(0.0, -0.08, 0.06)))
	var hand_at: Vector3 = p.get("right", Vector3(-2.0, 2.5, 0.3))
	var flat := Vector3(hand_at.x, 0.0, hand_at.z)
	var tip := flat + Vector3(-3.0, 0.1, -4.6)
	var hilt := hand_at
	if name == "heave":
		tip = hand_at + Vector3(0.0, 5.5, -3.2)
	elif name == "cut":
		tip = flat + Vector3(0.0, 0.0, 6.8)
	elif name == "plant" or name == "kneel":
		hilt = Vector3(0.0, 6.2, 2.4)
		tip = Vector3(0.0, -0.6, 2.4)
	elif float(p.get("hang", 0.0)) > 0.5:
		tip = hand_at + Vector3(0.0, -6.8, 0.0)
	elif int(p.get("kneel", 0)) == 2 and int(p.get("limbs", 0)) != 4 and name != "climb":
		hilt = flat + Vector3(0.0, 0.3, 0.0)
		tip = flat + Vector3(0.36, 0.0, 0.93) * 6.5
	sword(k, sword_xf(hilt, tip, EYE))
	if p.get("seals", false):
		for i in 3:
			seal(k, seal_xf(name, i))
	if name == "bow":
		eye(k, Vector3(0.0, 0.0, 2.4))
	return k

## A bone dragged out on to the stones: a long shaft knobbed at both ends, `thick` across.
static func _gnawed_bone(k: Knife, from: Vector3, to: Vector3, thick: float) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP).normalized()
	k.pale.tube([from, from.lerp(to, 0.18), from.lerp(to, 0.5), from.lerp(to, 0.82), to], [thick * 1.1, thick * 0.7, thick * 0.55, thick * 0.7, thick * 1.1], BONE, 4)
	for end: Vector3 in [from, to]:
		for f: float in [-1.0, 1.0]:
			k.pale.gem(end + side * f * thick * 0.7, (end - from.lerp(to, 0.5)).normalized(), thick * 0.85, BONE)
