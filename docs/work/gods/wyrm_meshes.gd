extends RefCounted
## The Bone Wyrm (ADR 0016): a dragon's skull dragging its own charred spine
## through the gutter, its jaw a trap wider than the skull, hellfire in its
## throat and, once it has ribs, in the cage of its chest where the sacrificed
## burn. The bones are black, lit along their tops in bone; the fire is red with
## a bone heart. It grows by joints: ribs, then legs, then wings.
## +Z ahead, +X its left, Y 0 the street. Opus, 2026-12-13.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const DARK := Knife.DARK
const BONE := Knife.BONE
const RED := Knife.RED

## Stages: the skull and spine, ribs, legs, wings.
const SKULL := 0
const RIBS := 1
const LEGS := 2
const WINGS := 3
## The spine from the skull's back to the tail's tip, metres at size one.
const LENGTH := 6.2
const BONES := 19
## Its drawings: crawl 0-3, the breath (gather, gape, roar), the flight 0-3.
const POSES := {
	"crawl0": {"phase": 0.0}, "crawl1": {"phase": 0.25}, "crawl2": {"phase": 0.5}, "crawl3": {"phase": 0.75},
	"gather": {"phase": 0.1, "jaw": 0.15, "head": -0.25, "reel": 0.35},
	"gape": {"phase": 0.15, "jaw": 1.05, "head": 0.30, "reel": -0.30},
	"roar": {"phase": 0.2, "jaw": 0.85, "head": 0.22, "reel": -0.20},
	"fly0": {"phase": 0.0, "fly": 0.0}, "fly1": {"phase": 0.3, "fly": 0.33}, "fly2": {"phase": 0.55, "fly": 0.66}, "fly3": {"phase": 0.8, "fly": 1.0},
}


static func key(stage: int, pose: String) -> String:
	return "wyrm%d_%s" % [stage, pose]


## One drawing of the Wyrm at a stage.
static func wyrm(figures: Node, stage: int, pose: Dictionary) -> ArrayMesh:
	var k := Knife.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 1347
	var flying := pose.has("fly")
	var spine := _spine(pose, flying)
	_vertebrae(k, spine, dice)
	_skull(k, spine, pose, dice)
	if stage >= RIBS:
		_ribs(k, spine, dice)
	if stage >= LEGS:
		_legs(k, spine, pose, flying)
	if stage >= WINGS or flying:
		_wings(k, spine, pose, flying)
	return k.commit([figures.ink(Color.WHITE, BONE, 0.11), figures.ink(Color.WHITE, INK, 0.05), figures.flat(Color.WHITE)])


## The middle line from the skull's back (0) to the tail (BONES): a wave runs down
## it toward the tail, wider behind. Flying, it hangs in an S under the wings.
static func _spine(pose: Dictionary, flying: bool) -> Array[Vector3]:
	var phase: float = pose.get("phase", 0.0)
	var reel: float = pose.get("reel", 0.0)
	var pts: Array[Vector3] = []
	for i in BONES + 1:
		var t := i / float(BONES)
		var z := -t * LENGTH + reel * (1.0 - t) * 0.8
		var wide := 0.18 + 0.95 * t * t
		var x := sin(TAU * (t * 1.15 - phase)) * wide
		var y := 0.62 - 0.34 * t + 0.28 * (1.0 - t) * (1.0 - t)
		if flying:
			y = 3.2 + sin(TAU * (t * 0.8 - phase)) * 0.45 * t - 1.1 * t * t
			x = sin(TAU * (t * 0.9 - phase)) * (0.15 + 0.6 * t)
		pts.append(Vector3(x, y, z))
	return pts


## Each bone of the spine: a short thick body, a blade standing up and back over
## it, two side spikes. The blades are tallest over the shoulders; the tail's
## last bone is a bone spike.
static func _vertebrae(k: Knife, spine: Array[Vector3], dice: RandomNumberGenerator) -> void:
	for i in BONES:
		var a: Vector3 = spine[i]
		var b: Vector3 = spine[i + 1]
		var t := i / float(BONES)
		var along := (b - a).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var thick := lerpf(0.17, 0.035, pow(t, 0.8))
		# A gap between bones so the chain reads as bones.
		var p0 := a.lerp(b, 0.10)
		var p1 := a.lerp(b, 0.86)
		if i == BONES - 1:
			k.pale.tube([p0, p0.lerp(b, 0.5) + Vector3.UP * 0.03, b + along * 0.35], [thick * 0.9, thick * 0.6, 0.0], BONE, 5)
			continue
		k.dark.tube([p0, p0.lerp(p1, 0.5), p1], [thick * 0.85, thick, thick * 0.85], INK, 7)
		# The blade: tallest at the shoulders, leaning back, each a little unlike.
		var tall := (0.22 + 0.46 * sin(PI * clampf(t * 1.9 + 0.08, 0.0, 1.0))) * (0.82 + 0.3 * dice.randf())
		if t > 0.55:
			tall *= lerpf(1.0, 0.25, (t - 0.55) / 0.45)
		var root := a.lerp(b, 0.48) + Vector3.UP * thick * 0.7
		var tip := root + (Vector3.UP * 0.9 - along * 0.55).normalized() * tall + side * (dice.randf() - 0.5) * 0.06
		k.dark.tube([root - along * thick * 0.6, root.lerp(tip, 0.45), tip], [thick * 0.75, thick * 0.42, 0.0], INK, 5)
		# Its lit front edge.
		if tall > 0.16:
			k.sliver(root + Vector3.UP * 0.03 + along * 0.02, tip - (tip - root) * 0.18, 0.024 + 0.02 * tall, (Vector3.UP + along).normalized(), BONE)
		# Side spikes, the near one longer.
		if t < 0.75:
			for s: float in [-1.0, 1.0]:
				var out := side * s
				var long := (0.20 + 0.10 * dice.randf()) * (1.0 - t)
				k.dark.tube([a.lerp(b, 0.5) + out * thick * 0.6, a.lerp(b, 0.55) + out * (thick + long) - Vector3.UP * 0.04], [thick * 0.35, 0.0], INK, 4)


## The skull: long, horned, the snout a black tongue lying in a lower jaw wider
## than itself; holes for eyes with a red coal in each, uneven bone teeth.
static func _skull(k: Knife, spine: Array[Vector3], pose: Dictionary, dice: RandomNumberGenerator) -> void:
	var neck: Vector3 = spine[0]
	var head_up: float = pose.get("head", 0.0)
	var jaw: float = pose.get("jaw", 0.08)
	var ahead := (spine[0] - spine[2]).normalized()
	ahead = (ahead * Vector3(1, 0, 1)).normalized()
	var side := Vector3.UP.cross(ahead).normalized()
	var up := ahead.cross(side).normalized() * -1.0
	if up.y < 0.0:
		up = -up
	# Pitched up by `head`: the snout lifts, the jaw drops toward the page.
	var fwd := (ahead * cos(head_up) + up * sin(head_up)).normalized()
	var top := (up * cos(head_up) - ahead * sin(head_up)).normalized()
	var back := neck + ahead * 0.10 + Vector3.UP * 0.18
	var at := func(f: float, s: float, u: float) -> Vector3: return back + fwd * f + side * s + top * u
	# The neck: two thick bones up into the skull's back.
	k.dark.tube([spine[1], neck, at.call(0.05, 0.0, -0.05)], [0.15, 0.17, 0.15], INK, 7)
	# The cranium and snout: a hide from the back of the skull to the snout's tip.
	var h := Knife.Hide.new([at.call(-0.05, 0.0, 0.02), at.call(0.30, 0.0, 0.08), at.call(0.70, 0.0, 0.03), at.call(1.10, 0.0, -0.04), at.call(1.48, 0.0, -0.10)],
		[Vector2(0.30, 0.22), Vector2(0.42, 0.26), Vector2(0.30, 0.17), Vector2(0.20, 0.12), Vector2(0.08, 0.06)], 0.0, 3, Callable(), top)
	k.skin(k.dark, h, 10, INK)
	# The brow over each eye, lit; the eye a hole with a coal in it.
	for s: float in [-1.0, 1.0]:
		var eye: Vector3 = at.call(0.46, s * 0.27, 0.13)
		k.dark.gem(eye + top * 0.02, (top * 0.8 + side * s * 0.6).normalized(), 0.12, DARK)
		k.marks.gem(eye + top * 0.06 + side * s * 0.02, (top + side * s * 0.4).normalized(), 0.06 if s > 0.0 else 0.052, RED)
		k.sliver(at.call(0.26, s * 0.30, 0.22), at.call(0.66, s * 0.22, 0.17), 0.045, top, BONE, side * s * 0.05)
		# Horns swept back off the skull, the right one snapped short.
		var root: Vector3 = at.call(0.06, s * 0.24, 0.16)
		var long := 1.25 if s > 0.0 else 0.72
		var h0 := root + (-fwd * 0.8 + side * s * 0.45 + top * 0.35).normalized() * long * 0.45
		var h1 := h0 + (-fwd * 0.9 + side * s * 0.25 - top * 0.05).normalized() * long * 0.55
		k.dark.tube([root, h0, h1], [0.11, 0.075, 0.012 if s > 0.0 else 0.05], INK, 6)
		k.sliver(root + top * 0.05, h0.lerp(h1, 0.6) + top * 0.03, 0.03, top, BONE)
		# The snout's long cuts.
		k.sliver(at.call(0.72, s * 0.10, 0.13), at.call(1.36, s * 0.035, 0.05), 0.032 + 0.008 * s, top, BONE)
	# Nostrils: two torn holes at the tip, uneven.
	k.marks.gem(at.call(1.36, 0.045, 0.05), top, 0.035, DARK)
	k.marks.gem(at.call(1.34, -0.05, 0.05), top, 0.028, DARK)
	# Upper teeth along the snout's edge.
	var lengths := [0.10, 0.16, 0.09, 0.22, 0.12, 0.08, 0.14, 0.18, 0.07]
	for s: float in [-1.0, 1.0]:
		for i in lengths.size():
			var f := 0.42 + 0.115 * i
			var w := lerpf(0.27, 0.07, f / 1.48)
			var root: Vector3 = at.call(f, s * w, -0.06)
			var long: float = lengths[(i + (2 if s > 0.0 else 0)) % lengths.size()]
			k.pale.tube([root, root - top * long * 0.6 + side * s * 0.02, root - top * long + fwd * 0.03], [0.035, 0.022, 0.0], BONE, 4)
	# The lower jaw: a trap wider than the skull, hinged under its back, dropped by `jaw`.
	var hinge: Vector3 = at.call(0.10, 0.0, -0.14)
	var jaw_fwd := (fwd * cos(jaw) - top * sin(jaw)).normalized()
	var jaw_top := (top * cos(jaw) + fwd * sin(jaw)).normalized()
	var jat := func(f: float, s: float, u: float) -> Vector3: return hinge + jaw_fwd * f + side * s + jaw_top * u
	var mouth := []
	for s: float in [-1.0, 1.0]:
		var path := [jat.call(0.0, s * 0.30, 0.0), jat.call(0.45, s * 0.38, 0.01), jat.call(0.95, s * 0.26, 0.0), jat.call(1.38, s * 0.07, -0.02)]
		k.dark.tube(path, [0.09, 0.085, 0.06, 0.04], INK, 6)
		k.sliver(path[0] + jaw_top * 0.06, path[2] + jaw_top * 0.04, 0.03, jaw_top, BONE)
		mouth.append(path)
		var low := [0.13, 0.08, 0.19, 0.10, 0.15, 0.07, 0.12]
		for i in low.size():
			var f := 0.30 + 0.15 * i
			var root := (jat.call(f, s * lerpf(0.38, 0.09, f / 1.38), 0.03) as Vector3)
			var long: float = low[(i + (0 if s > 0.0 else 3)) % low.size()]
			# Leaning out of the trap so a crescent shows from above.
			k.pale.tube([root, root + (jaw_top * 0.8 + side * s * 0.45).normalized() * long], [0.032, 0.0], BONE, 4)
	k.dark.tube([jat.call(1.30, 0.07, -0.02), jat.call(1.40, 0.0, -0.03), jat.call(1.30, -0.07, -0.02)], [0.04, 0.05, 0.04], INK, 5)
	# The throat's fire between the jaws: red with a bone heart, open as the jaw drops.
	var gape := clampf(jaw / 1.0, 0.12, 1.0)
	var l: Array = mouth[0]
	var r: Array = mouth[1]
	for i in 3:
		var a: Vector3 = l[i].lerp(r[i], 0.12)
		var b: Vector3 = l[i + 1].lerp(r[i + 1], 0.12)
		var c: Vector3 = r[i + 1].lerp(l[i + 1], 0.12)
		var d: Vector3 = r[i].lerp(l[i], 0.12)
		var lift := jaw_top * 0.05
		k.marks.quad(a + lift, b + lift, c + lift, d + lift, RED, (a + c) * 0.5 - jaw_top)
	var heart: Vector3 = (l[1] + r[1]) * 0.5 + jaw_top * 0.08
	k.marks.gem(heart, jaw_top, 0.10 * gape + 0.04, BONE)


## Ribs: hoops out of the chest's bones, arching out and down to the street and
## curling under, longest behind the shoulders. Inside them the fire.
static func _ribs(k: Knife, spine: Array[Vector3], dice: RandomNumberGenerator) -> void:
	var first := 2
	var last := 8
	for i in range(first, last + 1):
		var a: Vector3 = spine[i]
		var b: Vector3 = spine[i + 1]
		var along := (b - a).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var t := (i - first) / float(last - first)
		var reach := (0.62 + 0.42 * sin(PI * (0.2 + 0.75 * t))) * (0.92 + 0.14 * dice.randf())
		for s: float in [-1.0, 1.0]:
			var root := a.lerp(b, 0.5) + side * s * 0.10
			var out := root + side * s * reach * 0.75 + Vector3.UP * 0.12 - along * 0.15
			var low := root + side * s * reach + Vector3.DOWN * (root.y - 0.10) - along * 0.30
			var curl := low - side * s * reach * 0.30 - along * 0.05 + Vector3.UP * 0.02
			k.dark.tube(Knife.curve([root, out, low, curl], 3), Knife.taper(0.065, 0.02, 10, 0.012), INK, 5)
			k.sliver(root + Vector3.UP * 0.07, out + Vector3.UP * 0.05, 0.022, Vector3.UP, BONE)
	# The fire in the cage: tongues on the street between the ribs, a bone heart.
	var mid: Vector3 = spine[5] * Vector3(1, 0, 1) + Vector3.UP * 0.05
	var long := spine[3].distance_to(spine[7])
	var along := (spine[3] - spine[7]).normalized()
	var side := along.cross(Vector3.UP).normalized()
	var tongues := [[-0.40, 0.55, 0.30], [-0.15, 0.80, 0.42], [0.10, 0.62, 0.36], [0.32, 0.90, 0.28], [0.52, 0.48, 0.22], [-0.62, 0.40, 0.20]]
	for tg: Array in tongues:
		var foot := mid + along * float(tg[0]) * long * 0.55 + side * (float(tg[0]) * 0.4)
		var tip := foot + Vector3.UP * float(tg[1]) - along * 0.12 + side * 0.08 * signf(float(tg[0]))
		var w: float = tg[2]
		k.marks.tri(foot - side * w * 0.5, foot + side * w * 0.5, tip, RED, foot + Vector3.DOWN)
		k.marks.tri(foot + side * w * 0.5, foot - side * w * 0.5, tip, RED, foot + Vector3.UP)
	k.marks.gem(mid + Vector3.UP * 0.22, Vector3.UP, 0.16, BONE)
	k.marks.gem(mid + Vector3.UP * 0.18 - along * 0.5, Vector3.UP, 0.09, BONE)


## Four legs, elbows out like a lizard's, three-toed with bone claws; the wave of
## the spine carries their step.
static func _legs(k: Knife, spine: Array[Vector3], pose: Dictionary, flying: bool) -> void:
	var phase: float = pose.get("phase", 0.0)
	for pair: Array in [[3, 0.0, 0.95], [11, 0.5, 0.85]]:
		var i: int = pair[0]
		var a: Vector3 = spine[i]
		var along := (spine[i - 1] - spine[i + 1]).normalized()
		var side := along.cross(Vector3.UP).normalized()
		for s: float in [-1.0, 1.0]:
			var step := sin(TAU * (phase + float(pair[1])) + (0.0 if s > 0.0 else PI))
			var size: float = pair[2]
			var hip := a + side * s * 0.14
			var foot := hip + side * s * 0.95 * size + along * step * 0.55 * size
			foot.y = 0.02
			if flying:
				foot = hip + side * s * 0.45 * size - along * 0.75 * size + Vector3.DOWN * 0.7 * size
			var elbow := k.limb(k.dark, hip, foot, Vector2(0.62, 0.70) * size, side * s + Vector3.UP * 0.9, [0.10, 0.085, 0.07, 0.065, 0.05], INK, 6)
			k.sliver(hip + Vector3.UP * 0.07, elbow + Vector3.UP * 0.06, 0.022, Vector3.UP, BONE)
			for toe in 3:
				var way := (along * cos((toe - 1) * 0.55) + side * s * sin((toe - 1) * 0.55 + 0.3)).normalized()
				var t1 := foot + way * (0.30 + 0.06 * toe) * size
				k.dark.tube([foot, t1], [0.045, 0.03], INK, 4)
				k.pale.tube([t1, t1 + way * 0.14 * size + Vector3.DOWN * 0.04], [0.028, 0.0], BONE, 4)


## Wings off the shoulders: an arm, a forearm and four long finger bones, the
## skin between them black and torn through. Folded along its back as it crawls,
## spread and beating as it flies.
static func _wings(k: Knife, spine: Array[Vector3], pose: Dictionary, flying: bool) -> void:
	var beat: float = pose.get("fly", -1.0)
	var root_bone: Vector3 = spine[3]
	var along := (spine[2] - spine[4]).normalized()
	var side := along.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		var root := root_bone + side * s * 0.18 + Vector3.UP * 0.12
		var elbow: Vector3
		var wrist: Vector3
		var fingers: Array[Vector3] = []
		if flying:
			# Up and down the beat; the span is twice the body's length.
			var lift := sin(TAU * beat) * 0.9
			elbow = root + side * s * 1.5 + Vector3.UP * (0.6 + lift * 0.5) + along * 0.3
			wrist = elbow + side * s * 1.9 + Vector3.UP * lift - along * 0.2
			for f in 4:
				var fan := -0.25 + 0.42 * f
				var long := [3.2, 3.6, 3.0, 2.3][f]
				fingers.append(wrist + (side * s * cos(fan) - along * sin(fan) * 1.2 + Vector3.UP * lift * 0.25).normalized() * long)
		else:
			# Folded: the arm up and back, the fingers lying along the spine.
			elbow = root + side * s * 0.45 + Vector3.UP * 0.75 - along * 0.35
			wrist = elbow - along * 1.25 + Vector3.UP * 0.12 + side * s * 0.12
			for f in 4:
				fingers.append(wrist - along * (2.0 - 0.32 * f) + side * s * (0.30 + 0.16 * f) + Vector3.DOWN * (0.45 + 0.08 * f))
		k.dark.tube([root, root.lerp(elbow, 0.5), elbow], [0.09, 0.075, 0.07], INK, 6)
		k.dark.tube([elbow, elbow.lerp(wrist, 0.5), wrist], [0.07, 0.055, 0.06], INK, 6)
		k.sliver(root + Vector3.UP * 0.06, wrist + Vector3.UP * 0.05, 0.026, Vector3.UP, BONE)
		var tips: Array[Vector3] = []
		for f in fingers.size():
			var tip: Vector3 = fingers[f]
			k.dark.tube([wrist, wrist.lerp(tip, 0.5) + Vector3.UP * 0.08, tip], [0.05, 0.035, 0.0], INK, 5)
			tips.append(tip)
		# The skin: from the body to each finger, torn, a hole in the second.
		var body: Array[Vector3] = [spine[3] + side * s * 0.1, spine[6] + side * s * 0.1, spine[9] + side * s * 0.12]
		var sheet: Array[Array] = [[root, elbow, tips[3], body[2]], [elbow, wrist, tips[3], tips[3]], [wrist, tips[2], tips[3], tips[3]],
			[wrist, tips[1], tips[2], tips[2]], [wrist, tips[0], tips[1], tips[1]]]
		for j in sheet.size():
			var q: Array = sheet[j]
			# Each panel sags between its bones and is torn short at its edge.
			var torn_short := 0.78 if j == 2 else 0.9
			var c: Vector3 = (q[0] as Vector3).lerp(q[2], torn_short)
			var d: Vector3 = (q[0] as Vector3).lerp(q[3], torn_short)
			var sag := Vector3.DOWN * (0.12 if flying else 0.04)
			var mid := ((q[0] as Vector3) + (q[1] as Vector3) + c + d) * 0.25 + sag
			if j == 3:
				# A hole through the third panel.
				var hole := ((q[1] as Vector3) + c) * 0.5 + sag
				k.dark.tri(q[0], q[1], hole, INK, mid + Vector3.DOWN)
				k.dark.tri(q[0], hole, c, INK, mid + Vector3.DOWN)
				continue
			k.dark.tri(q[0], q[1], mid, INK, mid + Vector3.DOWN * 2.0)
			k.dark.tri(q[1], c, mid, INK, mid + Vector3.DOWN * 2.0)
			k.dark.tri(c, d, mid, INK, mid + Vector3.DOWN * 2.0)
			k.dark.tri(d, q[0], mid, INK, mid + Vector3.DOWN * 2.0)
