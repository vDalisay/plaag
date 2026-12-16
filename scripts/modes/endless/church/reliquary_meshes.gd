extends RefCounted
## The Reliquary's blaze as it is drawn: the bearers dip under the weight first (the gather),
## heave the shrine up over their heads, and hold it there shaking while its doors strain and
## bone shows in the doorways; on the blaze the doors are flung wide and the rays torn long, and
## as it shuts the shrine is slammed back down on to their shoulders and they sag. The keys are
## new: the sealed fight keeps works.gd's `shrine0-2` and people.gd's `bear`/`heave`.

const Works := preload("res://scripts/modes/endless/church/works.gd")
const People := preload("res://scripts/modes/endless/church/people.gd")
const Knife := preload("res://scripts/modes/endless/church/knife.gd")
const Eaten := preload("res://scripts/modes/endless/church/eaten.gd")
const ONE := Vector3.ONE
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.97, 1.03)
const HIT := Vector3(1.16, 0.84, 1.16)
## How far over their shoulders the bearers hold it up when it burns (world units).
const LIFT := 1.6
## Keys asked before their own are cut are drawn on these. Every key the attacks ask is cut now.
const STAND_IN := {}
## The Saint's Hand: the shrine is cut without its arm, and the arm apart, so that it is turned to
## where it throws. ROOT: where the arm stands out of the roof, in the shrine's units (works.gd's
## arm root carried through the shrine's warp). ARMS: the arm drawn with each shrine key.
const ROOT := Vector3(0.208, 2.05, -0.046)
const ARMS := {"shrine_cock": "shrine_arm_cock", "shrine_fling": "shrine_arm_fling"}
## How much larger than works.gd's blessing arm the throwing arm is drawn (it is the attack).
const ARM_SIZE := 1.6
## The arm's drawings: the sleeve's bends, the hand's way, the relic held. Cocked: bent back
## over the roof with the bone in its fist. Flung: thrown out at the street, the hand open.
const THROWS := {
	"shrine_arm_cock": [[Vector3(0, -0.10, 0), Vector3(0, 0.36, -0.04), Vector3(0, 0.74, -0.30), Vector3(0, 0.86, -0.72)], Vector3(0, 0.34, -0.94), true],
	"shrine_arm_fling": [[Vector3(0, -0.10, 0), Vector3(0, 0.34, 0.08), Vector3(0, 0.58, 0.46), Vector3(0, 0.64, 0.96)], Vector3(0, 0.10, 0.99), false],
}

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
	var sets := {"shrine_strain": Works.shrine(0.12), "shrine_burst": Works.shrine(1.5), "shrine_cock": body(0.0), "shrine_fling": body(0.0), "shrine_half_eaten": half_eaten()}
	for key: String in THROWS:
		sets[key] = throw(key)
	for key: String in POSES:
		sets[key] = People.person(POSES[key])
	return sets


static func slots(key: String, otherwise: int) -> int:
	if key.begins_with("shrine_"):
		return 2 if key in ["shrine_strain", "shrine_burst", "shrine_cock", "shrine_fling", "shrine_arm_cock", "shrine_arm_fling", "shrine_half_eaten"] else otherwise
	if key in POSES:
		return 8
	return otherwise


## The shrine without the saint's arm (works.gd's `shrine`, its doors `open`).
static func body(open: float) -> Variant:
	var s := Works.Cut.new()
	Works._bier(s)
	Works._casket(s)
	Works._roof(s)
	for side in 4:
		Works._door(s, side, open, false)
	Works._warp(s, func(p: Vector3) -> Vector3:
		var up := maxf(0.0, p.y - 0.1)
		return (p + Vector3(0.085 * up + 0.012 * up * up, 0.05 * p.x * minf(up, 1.0), -0.04 * up)).rotated(Vector3.UP, 0.045 * minf(up, 2.0)))
	return s


## Half eaten (beta 4): the fallen shrine (works.gd `shrine1`, which it is drawn in place of, at the
## same transform) as the rats leave it. Its doors are dark and gaping; through both long walls,
## one of which is uppermost wherever it fell, the saint inside is opened on the red and its ribs;
## the arm out of the roof is gnawed to the bone, and bones of the saint lie on the bier.
static func half_eaten() -> Variant:
	var s := Works.Cut.new()
	Works._bier(s)
	Works._casket(s)
	Works._roof(s)
	for side in 4:
		Works._door(s, side, 0.5, true)
	for f: float in [-1.0, 1.0]:
		Eaten.wound(s, Vector3(f * 0.97, 0.86, 0.0), Vector3(f, -0.10, 0.0), Vector3.BACK, 1.85, 1.25, 5)
	var root := Vector3(0.0, 2.05, 0.05)
	var elbow := root + Vector3(0.45, 0.95, 0.10)
	s.dark.tube([root - Vector3(0, 0.1, 0), root + Vector3(0.10, 0.30, 0.02)], [0.52, 0.40], Works.INK, 10)
	Eaten.bone(s, root + Vector3(0.08, 0.25, 0.02), elbow, 0.11)
	Eaten.bone(s, elbow, elbow + Vector3(0.62, -0.30, 0.20), 0.09)
	Eaten.bone(s, Vector3(-0.55, 0.30, 1.45), Vector3(0.40, 0.30, 1.75), 0.10)
	Eaten.bone(s, Vector3(0.62, 0.30, -1.35), Vector3(0.10, 0.30, -1.95), 0.09)
	Works._warp(s, func(p: Vector3) -> Vector3:
		var up := maxf(0.0, p.y - 0.1)
		return (p + Vector3(0.085 * up + 0.012 * up * up, 0.05 * p.x * minf(up, 1.0), -0.04 * up)).rotated(Vector3.UP, 0.045 * minf(up, 2.0)))
	return s


static func throw(key: String) -> Variant:
	var how: Array = THROWS[key]
	return arm(how[0], how[1], how[2])


## The saint's arm as it throws, out of the roof at the origin (+Z where it throws, +Y up), cut as
## works.gd's `_arm`: the black sleeve through `bends`, the Church's ink at the cuff, and the hand
## along `hand`. `holding`: the fist shut on a relic, a thigh bone bound in the Church's ink;
## otherwise the hand flung open, fingers splayed, the wound in the palm.
static func arm(bends: Array, hand: Vector3, holding: bool) -> Variant:
	var s := Works.Cut.new()
	s.dark.tube(bends, [0.52, 0.44, 0.38, 0.42], Works.INK, 10)
	var wrist: Vector3 = bends[3]
	var up := (wrist - (bends[2] as Vector3)).normalized()
	var x := Vector3.RIGHT
	var z := x.cross(up).normalized()
	for c: Array in [[0, 0.7, 0.10, 0.85, 0.11], [1, 2.3, 0.20, 0.80, 0.07], [0, 4.4, 0.05, 0.75, 0.12], [2, 5.6, 0.25, 0.80, 0.07]]:
		var a: Vector3 = bends[c[0]]
		var b: Vector3 = bends[c[0] + 1]
		var along := (b - a).normalized()
		var d: Vector3 = (x * cos(c[1]) + along.cross(x).normalized() * sin(c[1]))
		Knife.nick(s.trim, a.lerp(b, c[2]) + d * 0.46, a.lerp(b, c[3]) + d * 0.40, d, c[4], Works.BONE)
	# The cuff, half gone.
	for k in 10:
		if k in [3, 4, 8]:
			continue
		var p := x * cos(TAU * k / 10) + z * sin(TAU * k / 10)
		var q := x * cos(TAU * (k + 1) / 10) + z * sin(TAU * (k + 1) / 10)
		s.trim.quad(wrist - up * 0.08 + p * 0.415, wrist - up * 0.08 + q * 0.415, wrist + up * 0.03 + q * 0.45, wrist + up * 0.03 + p * 0.45, Works.FOE, wrist)
	up = hand.normalized()
	z = x.cross(up).normalized()
	var palm := wrist + up * 0.46
	Knife.loft(s.pale, [[wrist - up * 0.05, x, z, 0.17, 0.14], [wrist + up * 0.14, x, z, 0.19, 0.14], [palm, x, z, 0.30, 0.15], [palm + up * 0.16, x, z, 0.27, 0.14]], Works.LINEN, 8)
	if holding:
		# The fist shut round the end of the bone, the bone's length out of one side of it, bound
		# near its far knob in the Church's ink. It lies across the arm, level, so that it is long
		# on the page whichever way he throws (held by its middle it read as a head).
		for k in 4:
			var knuckle := palm + up * 0.16 + x * (-0.21 + 0.14 * k)
			s.pale.tube([knuckle, knuckle + up * 0.16 + z * 0.10, knuckle + up * 0.04 + z * 0.26, knuckle - up * 0.10 + z * 0.22], [0.10, 0.10, 0.09, 0.07], Works.LINEN, 6)
		var grip := palm + up * 0.14 + z * 0.12
		var bone := (x * 0.8 + Vector3.FORWARD * 0.5 + up * 0.15).normalized()
		Works._bone(s, grip - bone * 0.34, grip + bone * 1.34, 0.16)
		s.dark.tube([grip + bone * 0.80, grip + bone * 1.04], [0.19, 0.21], Works.INK, 7)
		s.trim.tube([grip + bone * 0.94, grip + bone * 1.08], [0.215, 0.19], Works.FOE, 7)
	else:
		# Flung open, the fingers splayed as wide as they go.
		for k in 4:
			var a: float = [-0.62, -0.20, 0.18, 0.56][k]
			var long: float = [0.66, 0.84, 0.88, 0.74][k]
			var knuckle := palm + up * 0.13 + x * (-0.21 + 0.14 * k)
			var d := (up * cos(a) + x * sin(a)).normalized()
			s.pale.tube([knuckle, knuckle + d * long * 0.55 - z * 0.03, knuckle + d * long - z * 0.10], [0.10, 0.09, 0.045], Works.LINEN, 7)
			s.trim.tube([knuckle + d * long * 0.40, knuckle + d * long * 0.48], [0.105, 0.103], Works.INK, 6)
		s.pale.tube([palm - up * 0.12 - x * 0.24, palm + up * 0.02 - x * 0.50, palm + up * 0.16 - x * 0.70], [0.10, 0.09, 0.05], Works.LINEN, 6)
		for f: float in [-1.0, 1.0]:
			Knife.nick(s.trim, palm - up * 0.12 + z * 0.15 * f, palm + up * 0.10 + z * 0.165 * f, z * f, 0.13, Works.INK)
	for b in [s.dark, s.trim, s.pale]:
		for i in b.points.size():
			b.points[i] = b.points[i] * ARM_SIZE
	return s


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
