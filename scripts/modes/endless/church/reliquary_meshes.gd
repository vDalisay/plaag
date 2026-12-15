extends RefCounted
## The Reliquary's blaze as it is drawn: the bearers dip under the weight first (the gather),
## heave the shrine up over their heads, and hold it there shaking while its doors strain and
## bone shows in the doorways; on the blaze the doors are flung wide and the rays torn long, and
## as it shuts the shrine is slammed back down on to their shoulders and they sag. The keys are
## new: the sealed fight keeps works.gd's `shrine0-2` and people.gd's `bear`/`heave`.

const Works := preload("res://scripts/modes/endless/church/works.gd")
const People := preload("res://scripts/modes/endless/church/people.gd")
const ONE := Vector3.ONE
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.97, 1.03)
const HIT := Vector3(1.16, 0.84, 1.16)
## How far over their shoulders the bearers hold it up when it burns (world units).
const LIFT := 1.6
## Keys asked by the new attacks (church.md) before their own are cut.
const STAND_IN := {"shrine_cock": "shrine_strain", "shrine_fling": "shrine_burst"}

const POSES := {
	# Under the weight before the heave: knees given, a shoulder into the pole.
	"bearer_brace0": {"hood": "bald", "lean": 0.58, "kneel": 0.38, "left": Vector3(0.04, 0.26, 0.22), "right": Vector3(0.32, 0.14, 0.38), "bob": -0.22, "side": -0.12, "nod": 0.5, "wide": 1.08},
	"bearer_brace1": {"hood": "bald", "lean": 0.62, "kneel": 0.44, "left": Vector3(0.06, 0.22, 0.24), "right": Vector3(0.30, 0.10, 0.40), "bob": -0.26, "side": 0.06, "nod": 0.6, "wide": 1.08},
	# The shrine held up over their heads at arms' length, heads thrown back, legs braced apart.
	"bearer_lift0": {"hood": "bald", "lean": -0.14, "left": Vector3(0.04, 0.98, 0.08), "right": Vector3(0.28, 0.94, 0.12), "bob": 0.06, "step": 0.55, "side": -0.08, "nod": -0.45, "wide": 1.06},
	"bearer_lift1": {"hood": "bald", "lean": -0.08, "left": Vector3(0.08, 0.92, 0.10), "right": Vector3(0.26, 0.98, 0.12), "bob": 0.02, "step": -0.45, "side": 0.10, "nod": -0.35, "wide": 1.06},
	# It comes down on them: bent double under it, a knee nearly down.
	"bearer_sag": {"hood": "bald", "lean": 0.86, "kneel": 0.62, "left": Vector3(0.10, 0.12, 0.26), "right": Vector3(0.30, 0.02, 0.40), "bob": -0.30, "side": -0.16, "nod": 0.7, "wide": 1.10},
	# The Set Down's tell, heaved higher than the blaze: up on their toes, arms locked straight.
	"bearer_hoist": {"hood": "bald", "lean": -0.24, "left": Vector3(0.04, 1.16, 0.0), "right": Vector3(0.22, 1.20, 0.04), "bob": 0.18, "step": 0.7, "side": -0.06, "nod": -0.6, "wide": 1.04},
	# Set down: they let it go and are thrown to their knees by its landing, hands flung off the
	# poles, heads back.
	"bearer_drop": {"hood": "bald", "lean": -0.30, "kneel": 1.0, "left": Vector3(0.46, 0.44, 0.04), "right": Vector3(-0.40, 0.52, 0.10), "bob": -0.06, "side": 0.12, "nod": -0.55, "wide": 1.10},
	# And up again: crouched to the poles at their knees, gripping, a shoulder going under.
	"bearer_up": {"hood": "bald", "lean": 0.70, "kneel": 0.70, "left": Vector3(0.06, -0.22, 0.30), "right": Vector3(0.30, -0.30, 0.40), "bob": -0.28, "side": -0.10, "nod": 0.45, "wide": 1.10},
}


static func list() -> Dictionary:
	var sets := {"shrine_strain": Works.shrine(0.12), "shrine_burst": Works.shrine(1.5)}
	for key: String in POSES:
		sets[key] = People.person(POSES[key])
	return sets


static func slots(key: String, otherwise: int) -> int:
	if key.begins_with("shrine_"):
		return 2 if key in ["shrine_strain", "shrine_burst"] else otherwise
	if key in POSES:
		return 8
	return otherwise


## The blaze's tell, `t` 0..1: [shrine key, lift, squash, bearers' key]. It never shows the
## doors open: that is the blaze.
static func tell(t: float, clock: float) -> Array:
	var beat := floori(clock * 12.0)
	if t < 0.14:
		return ["shrine0", -0.28 * smoothstep(0.0, 0.07, t), JOLT if t < 0.07 else ONE, "bearer_brace%d" % (beat % 2)]
	if t < 0.42:
		var u := smoothstep(0.14, 0.42, t)
		return ["shrine0", lerpf(-0.28, LIFT, u), JOLT if t < 0.19 else ONE, "bearer_brace0" if u < 0.35 else "bearer_lift0"]
	# Held up shaking, and swelling with what is in it.
	var shake := beat % 2 == 0
	var swell := 1.0 + 0.12 * smoothstep(0.42, 1.0, t)
	return ["shrine_strain", LIFT + (0.08 if shake else 0.0), (SHAKE if shake else ONE) * swell, "bearer_lift%d" % (beat % 2)]


## The blaze, `since` seconds in: the doors flung wide, then burning held up high.
static func blaze(since: float, clock: float) -> Array:
	if since < 1.0 / 12.0:
		return ["shrine_burst", LIFT + 0.3, HIT, "bearer_lift0"]
	if since < 0.25:
		return ["shrine_burst", LIFT + 0.1, Vector3(1.06, 0.96, 1.06), "bearer_lift1"]
	return ["shrine2", LIFT, ONE, "bearer_lift%d" % posmod(floori(clock * 2.0), 2)]


## As it shuts, `since` seconds in: slammed back down on their shoulders.
static func shut(since: float) -> Array:
	if since < 1.0 / 12.0:
		return ["shrine1", LIFT * 0.5, ONE, "bearer_lift0"]
	if since < 1.0 / 6.0:
		return ["shrine0", -0.22, HIT, "bearer_sag"]
	return ["shrine0", -0.10, ONE, "bearer_sag"]
