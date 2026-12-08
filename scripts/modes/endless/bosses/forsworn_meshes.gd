extends RefCounted
## The Forsworn's blocks. STAND-INS (FORSWORN.md, "to be drawn"): plain boxes and
## tubes in his sizes and poses, so the fight can be built and played before he is
## cut. They are not the art and are replaced when he is. +Z is ahead, +X his left,
## Y 0 the street; about 9 m tall standing, the greatsword 7 m.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")

const INK := Knife.INK
const BONE := Knife.BONE
const TRIM := Knife.TRIM
## The greatsword, hilt to point, as cut (sword() hangs it from the hilt along -Y).
const SWORD_LONG := 7.0
## Where the three oath seals sit on his breastplate, in the torso's frame.
const SEALS := [Vector3(-0.55, 2.35, 0.82), Vector3(0.5, 2.65, 0.82), Vector3(0.0, 1.55, 0.84)]

## Every pose: kneel (0 standing, 1 on his knees), bow (radians forward at the
## hips), arm (radians the sword arm is lifted forward), open (0 shut, 1 the plate
## split and the helm open on the eye), hang (1 on the ropes), step (a stride).
const POSES := {
	"stand0": {}, "stand1": {"bob": -0.08},
	"walk0": {"step": 0.45}, "walk1": {"step": -0.45},
	"climb": {"kneel": 0.7, "bow": 0.55, "arm": -0.3},
	"heave": {"arm": 2.7, "bow": -0.12},
	"drag": {"arm": -0.55, "bow": 0.38, "step": 0.45},
	"cut": {"arm": 0.55, "bow": 0.55, "step": 0.3},
	"plant": {"arm": 1.1, "bow": 0.35},
	"kneel": {"kneel": 1.0, "bow": 0.75, "arm": 0.9},
	"hang0": {"hang": 1.0, "bow": 0.12}, "hang1": {"hang": 1.0, "bow": 0.05},
	"split": {"open": 1.0, "bow": 0.1},
	"gaze": {"open": 1.0, "bow": 0.28},
	"reach": {"open": 1.0, "bow": 0.3, "step": 0.3},
	"bow": {"open": 1.0, "kneel": 0.6, "bow": 1.0},
	"spent0": {"kneel": 1.0, "bow": 0.45}, "spent1": {"kneel": 1.0, "bow": 0.55},
	"fall0": {"kneel": 1.0, "bow": 0.7}, "fall1": {"kneel": 1.0, "bow": 1.05},
	"fall2": {"kneel": 1.0, "bow": 1.35}, "fall3": {"kneel": 1.0, "bow": 1.55},
}
## His kit: the blade, what the oath and the rope are made of, the hooks of his
## seal, what is inside him, the crows that know him and his fire.
const KIT := ["sword", "seal", "hook", "chain", "stake", "rope", "noose", "crow", "limb", "claw", "eye", "flame0", "flame1", "flame2"]
const THROWS := ["sword", "hook", "stake", "crow", "limb", "claw", "eye"]


## The frame of a pose: where the hips, chest, helm and hands are, and how the
## torso is turned, for the body and for what he holds.
static func frame(pose: String) -> Dictionary:
	var p: Dictionary = POSES.get(pose, {})
	var kneel := float(p.get("kneel", 0.0))
	var hang := float(p.get("hang", 0.0))
	var bow := float(p.get("bow", 0.0))
	var hip_y := lerpf(3.6, 1.6, kneel) + float(p.get("bob", 0.0))
	var hips := Vector3(0.0, hip_y, -0.1 * kneel)
	var torso := Basis(Vector3.RIGHT, bow)
	var arm := float(p.get("arm", 0.0))
	var shoulder_r := hips + torso * Vector3(-1.75, 3.05, 0.0)
	var shoulder_l := hips + torso * Vector3(1.75, 3.05, 0.0)
	var hand_r := shoulder_r + Basis(Vector3.RIGHT, -arm) * Vector3(-0.25, -2.7, 0.3)
	var hand_l := shoulder_l + Vector3(0.3, -2.6, 0.35) if hang < 0.5 else shoulder_l + Vector3(0.45, -2.7, 0.1)
	if hang > 0.5:
		hand_r = shoulder_r + Vector3(-0.45, -2.7, 0.1)
	return {
		"hips": hips, "torso": torso, "kneel": kneel, "hang": hang, "open": float(p.get("open", 0.0)),
		"step": float(p.get("step", 0.0)), "chest": hips + torso * Vector3(0.0, 2.2, 0.75),
		"neck": hips + torso * Vector3(0.0, 3.55, 0.2), "helm": hips + torso * Vector3(0.0, 4.45, 0.45),
		"shoulder_r": shoulder_r, "shoulder_l": shoulder_l, "hand_r": hand_r, "hand_l": hand_l,
	}


## The hand that holds the sword, in his own frame.
static func hand(pose: String) -> Vector3:
	return frame(pose)["hand_r"]


## A seal's place on his breastplate, in his own frame.
static func seal_at(pose: String, k: int) -> Vector3:
	var f := frame(pose)
	return (f["hips"] as Vector3) + (f["torso"] as Basis) * (SEALS[k] as Vector3)


## The eye, in his own frame, where it looks out of the helm.
static func eye_at(pose: String) -> Vector3:
	var f := frame(pose)
	return (f["helm"] as Vector3) + (f["torso"] as Basis) * Vector3(0.0, 0.0, 0.75)


static func body(pose: String) -> Knife:
	var k := Knife.new()
	var f := frame(pose)
	var hips: Vector3 = f["hips"]
	var torso: Basis = f["torso"]
	var kneel: float = f["kneel"]
	var hang: float = f["hang"]
	var open: float = f["open"]
	var step: float = f["step"]
	# Legs: plate tubes, the knees on the street when he kneels, hanging when hoisted.
	for side: float in [-1.0, 1.0]:
		var hip := hips + Vector3(0.7 * side, 0.0, 0.0)
		var foot := Vector3(0.75 * side, 0.0, 0.45 * step * side)
		var knee := Vector3(0.8 * side, lerpf(1.85, 0.4, kneel), lerpf(0.15, 0.95, kneel))
		if kneel > 0.5:
			foot = Vector3(0.7 * side, 0.15, -1.3)
		if hang > 0.5:
			knee = hip + Vector3(0.05 * side, -1.8, 0.1)
			foot = knee + Vector3(0.0, -1.8, -0.15)
		k.dark.tube([foot, knee, hip], [0.4, 0.45, 0.55], INK)
	# The trunk of plate, much broader at the shoulders, hunched.
	k.dark.box(hips + torso * Vector3(0.0, 1.45, 0.0), Vector3(2.5, 2.9, 1.55), torso, INK)
	k.dark.box(hips + torso * Vector3(0.0, 3.05, -0.2), Vector3(4.0, 0.95, 1.7), torso, INK)
	# The split down the front: a bone line shut, the dark inside opened with ribs of bone.
	var split := lerpf(0.14, 0.9, open)
	k.pale.box(hips + torso * Vector3(0.0, 1.8, 0.8), Vector3(split, 2.7, 0.05), torso, BONE)
	if open > 0.5:
		k.dark.box(hips + torso * Vector3(0.0, 1.8, 0.83), Vector3(split * 0.7, 2.5, 0.05), torso, INK)
		for r in 3:
			k.pale.box(hips + torso * Vector3(0.0, 1.1 + 0.6 * r, 0.86), Vector3(split * 0.8, 0.09, 0.04), torso, BONE)
	# The helm, no slit; a crack of bone across it, or the eye where it is torn open.
	var helm: Vector3 = f["helm"]
	k.dark.box(helm, Vector3(1.35, 1.65, 1.35), torso, INK)
	if open > 0.5:
		k.pale.gem(helm + torso * Vector3(0.0, 0.0, 0.7), torso * Vector3.BACK, 0.5, BONE)
		k.marks.gem(helm + torso * Vector3(0.0, 0.0, 0.92), torso * Vector3.BACK, 0.2, TRIM)
	else:
		k.pale.box(helm + torso * Vector3(0.0, 0.05, 0.69), Vector3(0.95, 0.09, 0.04), torso, BONE)
	# The halo: black meat-hooks of three sizes on a broken ring behind the helm, one missing.
	for i in 8:
		if i == 5:
			continue
		var a := TAU * float(i) / 8.0 + 0.2
		var out := torso * Vector3(cos(a), sin(a), 0.0)
		var at := helm + torso * Vector3(0.0, 0.25, -0.75) + out * 1.45
		var long: float = [0.85, 1.15, 0.6][i % 3]
		var tip := at + out * long
		k.dark.tube([at, tip, tip + torso * Vector3(0.0, 0.0, 0.35) - out * 0.3], [0.08, 0.07, 0.03], INK)
	# Arms: the sword arm and the other, plate tubes with fists.
	for pair: Array in [[f["shoulder_r"], f["hand_r"], -1.0], [f["shoulder_l"], f["hand_l"], 1.0]]:
		var s: Vector3 = pair[0]
		var h: Vector3 = pair[1]
		var elbow := (s + h) * 0.5 + Vector3(0.25 * float(pair[2]), 0.0, -0.2)
		k.dark.tube([s, elbow, h], [0.48, 0.4, 0.33], INK)
		k.dark.box(h, Vector3(0.6, 0.6, 0.6), torso, INK)
	# What is inside: when the plate is split, black limbs come out of it.
	if open > 0.5:
		var chest: Vector3 = f["chest"]
		for j in 3:
			var a := -0.7 + 0.7 * j
			var out := torso * Vector3(sin(a) * 0.8, 0.3 - 0.25 * j, 1.0).normalized()
			k.dark.tube([chest, chest + out * 1.4, chest + out * 2.2 + Vector3.DOWN * 0.5], [0.22, 0.16, 0.06], INK)
	return k


static func kit(k: Knife, what: String) -> void:
	match what:
		"sword":
			# Hilt at the origin, the blade along -Y: black with a bone fuller and its
			# edges in the enemy's ink.
			k.dark.box(Vector3(0.0, -SWORD_LONG * 0.5 - 0.5, 0.0), Vector3(0.6, SWORD_LONG - 1.0, 0.14), Basis.IDENTITY, INK)
			k.pale.box(Vector3(0.0, -SWORD_LONG * 0.45 - 0.5, 0.08), Vector3(0.14, SWORD_LONG * 0.8, 0.02), Basis.IDENTITY, BONE)
			for side: float in [-1.0, 1.0]:
				k.marks.box(Vector3(0.33 * side, -SWORD_LONG * 0.5 - 0.5, 0.0), Vector3(0.07, SWORD_LONG - 1.2, 0.16), Basis.IDENTITY, TRIM)
			k.dark.box(Vector3(0.0, -0.5, 0.0), Vector3(1.6, 0.22, 0.22), Basis.IDENTITY, INK)
			k.dark.tube([Vector3(0.0, -0.4, 0.0), Vector3(0.0, 0.6, 0.0)], [0.12, 0.12], INK)
			k.dark.box(Vector3(0.0, 0.7, 0.0), Vector3(0.3, 0.3, 0.3), Basis.IDENTITY, INK)
		"seal":
			k.marks.gem(Vector3(0.0, 0.0, 0.0), Vector3.BACK, 0.42, TRIM)
			k.dark.box(Vector3(0.0, -0.5, -0.05), Vector3(0.12, 0.6, 0.03), Basis(Vector3.BACK, 0.2), INK)
			k.dark.box(Vector3(0.12, -0.45, -0.05), Vector3(0.12, 0.5, 0.03), Basis(Vector3.BACK, -0.25), INK)
		"hook":
			# An iron meat-hook driven into the street, in the enemy's ink.
			k.marks.tube([Vector3(0.0, -0.2, 0.0), Vector3(0.0, 1.6, 0.0), Vector3(0.0, 2.1, 0.25), Vector3(0.0, 1.8, 0.55), Vector3(0.0, 1.45, 0.4)], [0.09, 0.09, 0.08, 0.06, 0.03], TRIM)
		"chain":
			k.marks.tube([Vector3.ZERO, Vector3(1.0, 0.0, 0.0)], [0.05, 0.05], TRIM, 4)
		"stake":
			k.dark.box(Vector3(0.0, 0.7, 0.0), Vector3(0.32, 1.6, 0.32), Basis.IDENTITY, INK)
			k.pale.box(Vector3(0.0, 1.2, 0.0), Vector3(0.4, 0.12, 0.4), Basis.IDENTITY, BONE)
		"rope":
			k.pale.tube([Vector3.ZERO, Vector3(0.0, 1.0, 0.0)], [0.08, 0.08], BONE, 4)
		"noose":
			var path := []
			var widths := []
			for i in 17:
				var a := TAU * float(i) / 16.0
				path.append(Vector3(cos(a), 0.0, sin(a)))
				widths.append(0.08)
			k.pale.tube(path, widths, BONE, 4)
			k.pale.tube([Vector3(1.0, 0.0, 0.0), Vector3(1.0, 1.6, 0.0)], [0.08, 0.08], BONE, 4)
		"crow":
			k.dark.box(Vector3(0.0, 0.0, 0.0), Vector3(0.28, 0.22, 0.65), Basis.IDENTITY, INK)
			for side: float in [-1.0, 1.0]:
				k.dark.box(Vector3(0.45 * side, 0.05, -0.05), Vector3(0.7, 0.05, 0.35), Basis(Vector3.BACK, 0.35 * side), INK)
			k.pale.box(Vector3(0.0, 0.0, 0.42), Vector3(0.07, 0.07, 0.2), Basis.IDENTITY, BONE)
		"limb":
			# Along +Z, one metre: it is stretched along its lane when placed.
			k.dark.tube([Vector3.ZERO, Vector3(0.0, 0.1, 0.5), Vector3(0.0, 0.0, 1.0)], [0.4, 0.3, 0.14], INK)
			k.pale.box(Vector3(0.0, 0.32, 0.5), Vector3(0.06, 0.04, 0.9), Basis.IDENTITY, BONE)
		"claw":
			k.dark.tube([Vector3.ZERO, Vector3(0.0, 0.4, 0.6), Vector3(0.0, 0.1, 1.1), Vector3(0.0, -0.3, 0.9)], [0.18, 0.14, 0.08, 0.02], INK)
		"eye":
			k.dark.box(Vector3(0.0, 0.25, 0.0), Vector3(2.0, 0.5, 1.6), Basis.IDENTITY, INK)
			k.pale.gem(Vector3(0.0, 0.55, 0.0), Vector3.UP, 0.75, BONE)
			k.marks.gem(Vector3(0.0, 0.85, 0.0), Vector3.UP, 0.3, TRIM)
		_:
			# Flames in the enemy's ink, three cuts of the same tongue.
			var f := int(what.trim_prefix("flame"))
			var lean := 0.18 * float(f - 1)
			var h := 1.0 + 0.2 * float(f)
			k.marks.tri(Vector3(-0.4, 0.0, 0.0), Vector3(0.4, 0.0, 0.0), Vector3(lean, h, 0.0), TRIM, Vector3(0.0, 0.3, -0.5))
			k.marks.tri(Vector3(-0.25, 0.0, 0.05), Vector3(0.15, 0.0, 0.05), Vector3(-0.3 + lean, h * 0.7, 0.05), TRIM, Vector3(0.0, 0.3, -0.5))
