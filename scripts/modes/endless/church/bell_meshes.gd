extends RefCounted
## The Bell of Saint Roch's ringer, cut as his own (people.gd's figure, the penitent's cone
## grown tall and crooked, so that he is told on the cart from far up), and how the bell and he
## are drawn through a toll: the bell rocked the other way first, hauled back past its old
## reach and held shaking, swung through on the toll and shuddering as it rings; the ringer
## reaching up the rope, hauling, held down at full haul, thrown to his knees as it tolls, then
## lifted off his feet by the rope (his bite window). The keys are new: the sealed fight keeps
## people.gd's `ring0-3`. +Z is where he faces (the cart's way), +X his left.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Robe := People.Robe
const Eaten := preload("res://scripts/modes/endless/church/eaten.gd")
const ONE := Vector3.ONE
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.97, 1.03)
const HIT := Vector3(1.09, 0.89, 1.09)
## How much larger than the Church's people he is drawn on the cart.
const BIGGER := 1.35
## The bell as it tolls: struck (squashed), then ringing (shuddering).
const STRUCK := Vector3(1.14, 0.88, 1.14)
const RINGING := [Vector3(1.05, 0.96, 1.05), Vector3(0.97, 1.03, 0.97)]
## Keys asked before their own are cut are drawn on these. Every key the attacks ask is cut now.
const STAND_IN := {}
## Where he stands on the bed while he hauls a tell and is thrown down by the toll, from his post
## (cart units, +X the cart's left): out at the rail beside the bell on the side the page is seen
## from, turned to face the bell and leaning back off it on the rope, so that he is not hidden
## behind it (church.md, the owner's eye). OUT: the drawings he is drawn there in.
const OUT_AT := Vector3(1.62, 0.0, 0.40)
## How far out he is in each (he walks out as he reaches, and is thrown back in by the toll).
const OUT := {"ringer_reach": 0.6, "ringer_haul": 0.85, "ringer_down": 1.0, "ringer_drop": 0.45, "ringer_over": 0.75, "ringer_over_heave": 1.0, "ringer_over_hold": 1.0}
## Turned to the rope from out there (he faces across the bed, his back to the street).
const OUT_TURN := -1.43

## They serve a lit thing and wear it lit (beta 4, the owner: the Bell was black and teal): the
## short cape linen, not the Church's ink, and a plane of bone down the front and the back (`_lit`).
const RINGER := {"hood": "cone", "tall": 1.45, "prop": "rope", "cape_ink": People.LINEN}
const POSES := {
	# On the cart as it rolls: the rope in both fists, swaying with it.
	"ringer_wait0": {"left": Vector3(-0.16, 0.62, 0.16), "right": Vector3(0.16, 0.70, 0.16), "lean": -0.10, "bob": 0.10, "bend": Vector3(0.10, 0.0, -0.10)},
	"ringer_wait1": {"left": Vector3(-0.16, 0.40, 0.24), "right": Vector3(0.16, 0.48, 0.24), "lean": 0.10, "bend": Vector3(-0.08, 0.0, 0.0)},
	# The toll's tell: up on his toes, both fists high up the rope; hauling it down; then held at
	# full haul, his knees given and his weight thrown back off the rail, shaking.
	"ringer_reach": {"left": Vector3(-0.10, 0.98, 0.08), "right": Vector3(0.10, 1.05, 0.08), "lean": -0.24, "bob": 0.24, "step": 0.5, "bend": Vector3(0.0, 0.05, -0.28)},
	"ringer_haul": {"left": Vector3(-0.14, 0.22, 0.38), "right": Vector3(0.14, 0.32, 0.38), "lean": 0.38, "bob": -0.04, "kneel": 0.22, "bend": Vector3(0.0, -0.10, 0.30)},
	"ringer_down": {"left": Vector3(-0.12, 0.36, 0.48), "right": Vector3(0.12, 0.46, 0.48), "lean": -0.58, "kneel": 0.30, "bob": -0.04, "step": 0.9, "side": 0.10, "bend": Vector3(0.0, -0.02, -0.42)},
	# Tolled: thrown down to the boards with it, the cone flat out before him.
	"ringer_drop": {"left": Vector3(-0.20, -0.42, 0.42), "right": Vector3(0.20, -0.32, 0.42), "lean": 0.98, "kneel": 1.0, "bob": -0.06, "bend": Vector3(0.10, -0.32, 0.58)},
	# And up off his feet on the rope as it swings back: hanging by both fists, kicking.
	"ringer_hang0": {"left": Vector3(-0.12, 0.98, 0.04), "right": Vector3(0.12, 1.02, 0.04), "lean": -0.30, "step": 0.7, "side": 0.16, "bend": Vector3(0.22, -0.10, -0.36)},
	"ringer_hang1": {"left": Vector3(-0.12, 1.00, 0.06), "right": Vector3(0.12, 0.96, 0.06), "lean": -0.22, "step": -0.7, "side": -0.16, "bend": Vector3(-0.22, -0.10, -0.30)},
	# The Knell: stretched up the rope as far as he reaches, on his toes; heaving it down with his
	# knees given and his weight thrown back; then hanging off it all but sitting on the air, the
	# bell held over the top of its beam, shaking.
	"ringer_over": {"left": Vector3(-0.08, 1.14, -0.04), "right": Vector3(0.10, 1.20, -0.02), "lean": -0.34, "bob": 0.30, "step": 0.8, "side": 0.08, "bend": Vector3(0.0, 0.08, -0.40)},
	"ringer_over_heave": {"left": Vector3(-0.12, 0.62, 0.40), "right": Vector3(0.12, 0.70, 0.40), "lean": -0.66, "kneel": 0.34, "bob": -0.04, "step": 0.9, "bend": Vector3(0.0, -0.04, -0.46)},
	"ringer_over_hold": {"left": Vector3(-0.12, 0.66, 0.62), "right": Vector3(0.12, 0.74, 0.62), "lean": -0.96, "kneel": 0.62, "bob": -0.12, "step": 1.0, "wide": 1.06, "bend": Vector3(0.0, -0.06, -0.52)},
	# Dead (beta 4): thrown out of the bell's mouth where it came to rest, on his face, the rope
	# still in his fists (bell.gd `_draw_fallen`); and as the rats leave him, his back opened on the red.
	"ringer_fallen": {"left": Vector3(-0.30, -0.70, 0.90), "right": Vector3(0.34, -0.62, 0.86), "lean": 1.36, "kneel": 1.0, "bob": -0.26, "bend": Vector3(0.20, -0.40, 0.20)},
	"ringer_half_eaten": {"left": Vector3(-0.30, -0.70, 0.90), "right": Vector3(0.34, -0.62, 0.86), "lean": 1.36, "kneel": 1.0, "bob": -0.26, "bend": Vector3(0.20, -0.40, 0.20), "eaten": true},
}

## The cart's team, on the ropes to its shafts (people.gd's `pull%d` beside them), the cone hood
## of the Church's penitents. +Z is the cart's way, which they face. Each one a bone cone on a
## black back (17 December: in linen, lit like the ringer, four men ran together into one pale
## heap, and in the Church's teal cape each was a teal coat): the cone tells one man from the
## next however close they haul, the enemy's ink in the points round its foot and on its point,
## dipped (people.gd `_dipped`, 18 December), and the ringer, lit, is the one on the cart. Each
## hauls in a bone strap across his back (people.gd `_strap`), taut on the rope, slack when it is
## let go: where the black backs bend together in the block, the band tells one man from the next.
const TEAM_BASE := {"hood": "cone", "cape_ink": People.INK, "strap": 0.0, "dipped": true}
const TEAM := {
	# The Cart Runs' tell: crouched to the ropes, a shoulder in; then heaving, backs bent flat
	# along the ground, one leg and then the other driving.
	"pull_brace": {"lean": 0.96, "kneel": 0.52, "bob": -0.20, "step": 0.6, "wide": 1.06, "left": Vector3(-0.08, -0.26, 0.26), "right": Vector3(0.10, -0.20, 0.28), "prop": "rope", "bend": Vector3(0.0, -0.24, 0.52)},
	"pull_heave0": {"lean": 1.34, "kneel": 0.30, "bob": -0.30, "step": 1.0, "side": 0.06, "wide": 1.08, "left": Vector3(-0.06, -0.06, 0.16), "right": Vector3(0.10, 0.0, 0.20), "prop": "rope", "bend": Vector3(0.06, -0.30, 0.62)},
	"pull_heave1": {"lean": 1.28, "kneel": 0.34, "bob": -0.32, "step": -1.0, "side": -0.06, "wide": 1.08, "left": Vector3(-0.10, 0.0, 0.18), "right": Vector3(0.06, -0.06, 0.16), "prop": "rope", "bend": Vector3(-0.06, -0.30, 0.62)},
	# Running with it: long strides, the rope over the shoulder in one fist, the other arm thrown back.
	"pull_run0": {"lean": 0.74, "bob": 0.08, "step": 1.0, "side": 0.08, "wide": 1.04, "left": Vector3(-0.04, 0.10, 0.22), "right": Vector3(0.18, -0.34, -0.46), "bend": Vector3(0.08, -0.12, 0.44)},
	"pull_run1": {"lean": 0.70, "bob": 0.0, "step": -1.0, "side": -0.08, "wide": 1.04, "left": Vector3(-0.20, -0.34, -0.44), "right": Vector3(0.04, 0.12, 0.22), "bend": Vector3(-0.08, -0.12, 0.44)},
	# Blown: down on their knees, hands on their thighs, the hood hanging, the rope let go.
	"pull_spent": {"strap": 1.0, "lean": 0.92, "kneel": 1.0, "bob": -0.04, "side": 0.08, "left": Vector3(0.18, -0.60, 0.40), "right": Vector3(-0.16, -0.56, 0.36), "bend": Vector3(0.14, -0.42, 0.62)},
}


static func pose(key: String) -> Dictionary:
	if key in TEAM:
		var t := TEAM_BASE.duplicate()
		t.merge(TEAM[key], true)
		return t
	var p := RINGER.duplicate()
	p.merge(POSES.get(STAND_IN.get(key, key), POSES["ringer_wait0"]), true)
	return p


static func keys() -> Array:
	return POSES.keys() + TEAM.keys()


static func list() -> Dictionary:
	var sets := {}
	for key: String in keys():
		sets[key] = People.person(pose(key))
		if key in POSES:
			_lit(sets[key], Robe.new(pose(key)))
	# Half eaten: his back, uppermost as he lies, opened from the shoulders to the girdle and at
	# the hip, and a bone of him dragged out beside him (church/eaten.gd).
	var eaten: Variant = sets["ringer_half_eaten"]
	var robe := Robe.new(pose("ringer_half_eaten"))
	var along := robe.middle(1.42) - robe.middle(0.86)
	Eaten.wound(eaten, robe.skin(1.14, -PI * 0.5, 0.03), robe.out(1.14, -PI * 0.5), along, 0.92, 0.78, 5)
	Eaten.wound(eaten, robe.skin(0.70, -PI * 0.40, 0.03), robe.out(0.70, -PI * 0.40), along, 0.46, 0.40, 2)
	Eaten.bone(eaten, Vector3(0.62, 0.05, 0.42), Vector3(0.96, 0.05, 0.02), 0.045)
	return sets


## [round the robe from his front, its half width, how low the tongue runs], as the
## Inquisitor's own light (inquisitor_meshes.gd `lit`), here on his front and on his back.
const LIGHT := [[-0.52, 0.14, 0.36], [-0.30, 0.12, 0.16], [-0.10, 0.12, 0.48], [0.10, 0.11, 0.24]]


static func _lit(s: People.Set, robe: Robe) -> void:
	for side: float in [PI * 0.5, PI * 1.5]:
		for tongue: Array in LIGHT:
			var mid: float = side + float(tongue[0])
			var half: float = tongue[1]
			var last := []
			for i in 6:
				var t := i / 5.0
				var h := lerpf(1.06, float(tongue[2]), t)
				var w := half * (1.0 - 0.45 * t) * (1.0 if i < 5 else 0.15)
				var row := [robe.skin(h, mid - w, 0.03), robe.skin(h, mid + w, 0.03)]
				if i:
					s.trim.quad(last[0], row[0], row[1], last[1], People.BONE, robe.middle(h))
				last = row
		People.Knife.fold(s.trim, robe, 0.98, side - 0.40, 0.40, side - 0.26, 0.06, People.INK, 0.045)


static func slots(key: String, otherwise: int) -> int:
	if key in TEAM:
		return 8
	return 2 if key in POSES else otherwise


## The Knell's tell, `t` 0..1 of it: the ringer's drawing and squash. Stretched up the rope as the
## bell is rocked and starts back (a jolt), heaving it up past level, then hanging off it shaking
## while it is held over the top. The bell's swing is the toll's, deeper (`tell(t, clock, 2.4)`).
static func knell(t: float, clock: float) -> Array:
	var beat := floori(clock * 12.0)
	if t < 0.22:
		return ["ringer_over", JOLT if t < 0.05 else ONE]
	if t < 0.5:
		return ["ringer_over_heave", JOLT if t < 0.27 else ONE]
	return ["ringer_over_hold", (JOLT if t < 0.55 else SHAKE if beat % 2 == 0 else ONE)]


## Where he is drawn in `key` from his post on the bed (cart units), `side` the side of the cart
## toward the page (+1 its left): out at the rail and turned to the rope, so far as he is out.
static func out_at(key: String, side: float) -> Transform3D:
	var f: float = OUT.get(key, 0.0)
	if f <= 0.0:
		return Transform3D.IDENTITY
	return Transform3D(Basis(Vector3.UP, OUT_TURN * side * f), Vector3(OUT_AT.x * side, OUT_AT.y, OUT_AT.z) * f)


## Between his fists, where the rope is held, from his feet (people.gd's `person`).
static func grip(key: String) -> Vector3:
	var p := pose(key)
	var robe := Robe.new(p)
	var at := Vector3.ZERO
	for f: float in [-1.0, 1.0]:
		at += robe.middle(1.36) + Vector3(f * 0.33 * robe.wide, 0.02, 0.02) + (p.get("left" if f > 0.0 else "right", Vector3.ZERO) as Vector3) * 1.08
	return at * 0.5


## The toll's tell, `t` 0..1 of it: the bell's swing (minus is hauled back) and the ringer's
## drawing and squash. Rocked forward first (the gather), hauled back in two steps past its old
## reach (-0.82), held shaking at the back to the end; it never shows the toll itself.
static func tell(t: float, clock: float, deep := 1.05) -> Array:
	var beat := floori(clock * 12.0)
	if t < 0.1:
		return [0.26 * smoothstep(0.0, 0.1, t), "ringer_reach", JOLT if t < 0.05 else ONE]
	if t < 0.36:
		return [lerpf(0.26, -0.62 * deep, smoothstep(0.1, 0.36, t)), "ringer_haul", JOLT if t < 0.15 else ONE]
	if t < 0.6:
		return [lerpf(-0.62 * deep, -deep, smoothstep(0.36, 0.6, t)), "ringer_down", JOLT if t < 0.41 else ONE]
	return [-deep - (0.05 if beat % 2 == 0 else 0.0), "ringer_down", SHAKE if beat % 2 == 0 else ONE]


## After the toll, `since` seconds of `length`: the bell swung through (it starts at its fore
## reach on the toll and swings down), its squash; and the ringer's drawing, how high the rope
## has him off the boards, and his squash.
static func tolled(since: float, length: float, clock: float, reach := 1.05) -> Array:
	var swing := reach * cos(since * 5.0) * exp(-maxf(since, 0.0) * 0.82)
	var bell: Vector3 = STRUCK if since < 1.0 / 12.0 else (RINGING[floori(clock * 12.0) % 2] if since < 0.7 else ONE)
	if since < 1.0 / 12.0:
		return [swing, bell, "ringer_drop", 0.0, HIT]
	if since < 0.3:
		return [swing, bell, "ringer_drop", 0.0, ONE]
	if length - since < 0.3:
		return [swing, bell, "ringer_wait1", 0.0, ONE]
	# Not so high that the bite is drawn far from where it is taken.
	var lift := 0.4 * exp(-(since - 0.3) * 0.9) + 0.12
	return [swing, bell, "ringer_hang%d" % posmod(floori(clock * 2.0), 2), lift, JOLT if since < 0.3 + 1.0 / 12.0 else ONE]
