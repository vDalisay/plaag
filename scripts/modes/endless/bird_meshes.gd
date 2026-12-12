extends RefCounted
## Birds cut as blocks like the Shrouds (shroud_meshes.gd): pigeons, crows, hens and
## roosters. A wing is two slabs, an arm and a hand whose feathers stand apart like
## fingers; the hand turns at the wrist and its tips bend away from where the stroke is
## going, so no drawing of it is a cross. +Z is forward.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED

## The drawings of a pigeon or a crow.
enum {STAND, PECK, LOOK, CROUCH, UP, LEVEL, DOWN, FOLD, GLIDE, FLARE}
## Those of a hen or a rooster.
enum {H_STAND, H_PECK, H_UP, H_DOWN, H_PUFFED, H_LEVEL, H_FOLD, H_DEAD, H_KICK}
## One beat, in the order of the drawings. The body rises on the way down.
const BEAT := [4, 5, 6, 7]
const RISE := [-0.10, 0.04, 0.16, 0.06]
const HEN_BEAT := [2, 5, 3, 6]

## [arm up, arm back, hand up, hand back, tips up, how far the hand is open]
const WINGS := {
	3: [0.80, 0.55, 0.30, 1.20, 0.10, 0.45],
	4: [0.85, 0.10, 1.35, 0.30, 1.05, 0.80],
	5: [0.18, -0.20, 0.30, -0.10, 0.80, 1.00],
	6: [-0.55, -0.30, -0.40, -0.35, 0.15, 1.00],
	7: [0.42, 0.25, -0.30, 1.15, -0.75, 0.50],
	8: [0.20, -0.10, 0.08, 0.10, 0.42, 0.95],
	9: [0.45, -0.45, 0.75, -0.55, 1.05, 1.10],
}
## The Murder's crows from over the roofs: the wrist thrown forward and the hand
## swept back, so a crow seen from above is a bent bow and never a cross.
const MURDER_WINGS := {
	5: [0.22, -0.34, 0.22, 0.50, 0.60, 0.90],
	6: [-0.45, -0.38, -0.35, 0.36, 0.10, 0.95],
	8: [0.12, -0.32, 0.06, 0.62, 0.30, 0.80],
}
const HEN_WINGS := {
	H_KICK: [0.35, -0.24, 0.62, 0.07, 0.10, 1.10],
	2: [0.75, 0.20, 1.20, 0.45, 0.95, 0.90],
	3: [-0.40, 0.00, -0.35, 0.00, 0.10, 1.00],
	4: [0.45, -0.15, 0.15, 0.20, -0.35, 1.15],
	5: [0.20, 0.00, 0.30, 0.10, 0.75, 1.00],
	6: [0.35, 0.40, -0.35, 1.20, -0.60, 0.55],
}


## A thin slab over a run of points round `middle`: what is above, what is below.
static func _slab(b: RefCounted, middle: Vector3, edge: Array, up: Vector3, top: Array, below: Color) -> void:
	var h := up * 0.022
	var deep := middle - up
	var high := middle + up
	var n := edge.size()
	for k in n - 1:
		b.tri(middle + h, (edge[k] as Vector3) + h, (edge[k + 1] as Vector3) + h, top[k], deep)
		b.tri(middle - h, (edge[k] as Vector3) - h, (edge[k + 1] as Vector3) - h, below, high)
		b.quad((edge[k] as Vector3) + h, (edge[k + 1] as Vector3) + h, (edge[k + 1] as Vector3) - h, (edge[k] as Vector3) - h, INK, middle)


static func _way(side: float, up: float, back: float) -> Vector3:
	return Vector3(side * cos(up) * cos(back), sin(up), -sin(back) * cos(up))


## One open wing from its shoulder. `turn` is how the body lies.
static func _wing(b: RefCounted, trim: RefCounted, at: Vector3, turn: Basis, side: float, pose: Array, arm: float, hand: float, chord: float, coat: Color, tips: Color, bar: Color, under := INK) -> void:
	var first := turn * _way(side, pose[0], pose[1])
	var wrist := at + first * arm
	var back := turn * Vector3(side * 0.10, -0.06, -1.0)
	var root_back := at + back * chord * 0.86 + turn * Vector3(side * 0.02, -0.02, 0.0)
	var open: float = pose[5]
	var lie: float = pose[3]
	# The last of the hand's feathers and the first of the arm's share a point.
	var inner := wrist + turn * _way(side, float(pose[2]) * 0.4, lie + 1.35 * open) * chord
	var up := first.cross(back) * side
	up = up.normalized() if up.length() > 0.05 else turn * Vector3.UP
	if up.dot(turn * Vector3.UP) < 0.0 and float(pose[0]) < 1.2:
		up = -up
	var elbow := at.lerp(wrist, 0.5) + back * (chord * 1.02)
	_slab(b, at.lerp(wrist, 0.5), [at, wrist, inner, elbow, root_back, at], up, [coat, coat, coat, coat, coat], under)
	# Two bars across the arm.
	var mid := at.lerp(wrist, 0.55)
	var over := up * 0.036
	trim.quad(root_back.lerp(elbow, 0.1).lerp(at, 0.12) + over, root_back.lerp(elbow, 0.5).lerp(mid, 0.10) + over, elbow.lerp(mid, 0.26) + over, root_back.lerp(at, 0.22) + over, bar, mid - up)
	trim.tri(inner.lerp(wrist, 0.45) + over, inner.lerp(wrist, 0.62) + over, elbow.lerp(mid, 0.50) + over, bar, mid - up)
	# The hand: three fingers and the gaps between them.
	var points := [wrist]
	var tones := []
	var bent := hand * 0.52
	for k in 3:
		var a := lie + 1.15 * open * k / 2.7
		var long: float = hand * [1.0, 0.96, 0.78][k]
		points.append(wrist + turn * _way(side, pose[2], a) * bent + turn * _way(side, pose[4], a + 0.10) * (long - bent))
		tones.append(tips)
		if k < 2:
			var gap := lie + 1.15 * open * (k + 0.60) / 2.7
			points.append(wrist + turn * _way(side, lerpf(pose[2], pose[4], 0.2), gap) * hand * [0.62, 0.54][k])
			tones.append(tips if k < 1 else coat)
	points.append(inner)
	tones.append(coat)
	var lift := (turn * _way(side, float(pose[2]) + PI * 0.5, 0.0)).normalized()
	_slab(b, wrist + turn * _way(side, pose[2], lie + 0.45 * open) * hand * 0.22, points, lift, tones, under if under != INK and float(pose[2]) > 0.0 else INK)


## A folded wing: a blade laid along the side, its tip over the root of the tail.
static func _folded(b: RefCounted, trim: RefCounted, body: Vector3, turn: Basis, side: float, fat: float, long: float, coat: Color, tip: Color, bar: Color) -> void:
	var spots := [Vector3(side * fat * 0.62, 0.10, 0.24), Vector3(side * fat * 0.98, 0.05, 0.10), Vector3(side * fat * 1.02, 0.02, -0.14), Vector3(side * fat * 0.60, 0.05, -0.40), Vector3(side * 0.04, 0.09, -0.40 - long)]
	var path := []
	for p: Vector3 in spots:
		path.append(body + turn * p)
	b.tube(path, [0.04, 0.125, 0.135, 0.085, 0.012], coat, 5)
	var out := turn * Vector3(side * 0.75, 0.66, 0.0)
	# Bars, then the dark of the long feathers.
	for k in 2:
		var at := body + turn * Vector3(side * fat * (1.10 - 0.10 * k), 0.12, -0.06 - 0.16 * k) + out * 0.045
		trim.quad(at + turn * Vector3(-side * 0.09, 0.07, 0.05), at + turn * Vector3(-side * 0.08, 0.06, -0.02), at + turn * Vector3(side * 0.05, -0.10, -0.06), at + turn * Vector3(side * 0.04, -0.10, -0.02), bar, at - out)
	if coat == GREY:
		# A pigeon's shoulder is the palest of it: one wedge along the blade.
		trim.quad(body + turn * Vector3(side * fat * 0.78, 0.20, 0.22), body + turn * Vector3(side * fat * 1.16, 0.13, 0.06), body + turn * Vector3(side * fat * 1.10, 0.12, -0.12), body + turn * Vector3(side * fat * 0.86, 0.20, -0.02), LINEN, body)
	trim.tri(body + turn * Vector3(side * fat * 0.72, 0.15, -0.34), body + turn * Vector3(side * fat * 0.60, 0.02, -0.36), body + turn * Vector3(side * 0.03, 0.14, -0.44 - long), tip, body)


static func _tail(b: RefCounted, body: Vector3, turn: Basis, from: float, long: float, spread: float, coat: Color, tip: Color, down := 0.0) -> void:
	var at := body + turn * Vector3(0, 0.05, from)
	var points := [at + turn * Vector3(-0.07, 0, 0)]
	var tones := []
	for k in 5:
		var a := (k - 2) * 0.5 * spread
		var reach: float = long * [0.88, 0.97, 1.0, 0.96, 0.90][k]
		points.append(at + turn * Vector3(sin(a) * reach, -down * reach - 0.02 * absf(k - 2.0), -cos(a) * reach))
		tones.append(tip)
	points.append(at + turn * Vector3(0.07, 0, 0))
	tones.append(coat)
	tones[0] = coat
	_slab(b, at + turn * Vector3(0, -down * 0.1, -0.12), points, turn * Vector3.UP, tones, INK)


## A pigeon or a crow. A crow of the Murder has a heavier beak and one red
## speck of the Starstone on its crown in place of its two eyes.
static func small(pose: int, crow: bool, murder := false) -> Array:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var coat := INK if crow else GREY
	var neck_ink := INK
	var flying := pose >= UP
	var pitch: float = [-0.15, 0.50, -0.24, 0.06, -0.22, -0.04, 0.10, -0.10, 0.0, -0.85][pose]
	var turn := Basis(Vector3.RIGHT, pitch)
	var h: float = [0.40, 0.38, 0.41, 0.26, 0.36, 0.36, 0.36, 0.36, 0.36, 0.42][pose]
	var fat := 0.21 if crow else 0.255
	var body := Vector3(0, h, 0)
	var spine := []
	for p: Vector3 in [Vector3(0, 0.05, -0.52), Vector3(0, 0.04, -0.32), Vector3(0, 0.0, -0.04), Vector3(0, 0.01, 0.20), Vector3(0, 0.06, 0.34)]:
		spine.append(body + turn * p)
	b.tube(spine, [0.06, 0.15, fat, fat * 0.92, 0.11], coat, 7)
	# The neck goes its own way: up, down to the street, or stretched out in flight.
	var head: Vector3 = [Vector3(0, 0.74, 0.40), Vector3(0, 0.13, 0.62), Vector3(-0.12, 0.80, 0.36), Vector3(0, 0.44, 0.52), Vector3(0, 0.52, 0.56), Vector3(0, 0.45, 0.62), Vector3(0, 0.40, 0.62), Vector3(0, 0.46, 0.60), Vector3(0, 0.40, 0.60), Vector3(0, 0.94, 0.30)][pose]
	var breast := body + turn * Vector3(0, 0.02, 0.22)
	b.tube([breast, breast.lerp(head, 0.55) + turn * Vector3(0, 0, 0.05), head], [fat * 0.80, 0.135, 0.11], neck_ink, 6)
	var look := Basis(Vector3.UP, -0.8 if pose == LOOK else 0.0) * Basis(Vector3.RIGHT, 0.95 if pose == PECK else (0.35 if pose == FLARE else 0.12))
	b.tube([head + look * Vector3(0, 0.01, -0.13), head + look * Vector3(0, 0.02, 0.0), head + look * Vector3(0, -0.01, 0.13)], [0.05, 0.15 if crow else 0.185, 0.07], INK, 7)
	if murder:
		trim.tube([head + look * Vector3(0, 0.0, 0.08), head + look * Vector3(0, -0.01, 0.22), head + look * Vector3(0, -0.06, 0.38), head + look * Vector3(0, -0.13, 0.43)], [0.095, 0.075, 0.035, 0.006], INK, 5)
		trim.quad(head + look * Vector3(-0.025, 0.085, 0.10), head + look * Vector3(0.025, 0.085, 0.10), head + look * Vector3(0.012, 0.045, 0.34), head + look * Vector3(-0.004, 0.04, 0.36), GREY, head)
		trim.gem(head + look * Vector3(0.06, 0.12, 0.02), (look * Vector3(0.35, 1.0, 0.15)).normalized(), 0.062, RED)
	else:
		trim.tube([head + look * Vector3(0, -0.01, 0.10), head + look * Vector3(0, -0.02, 0.20), head + look * Vector3(0, -0.08, 0.32)], [0.07, 0.055, 0.01], GREY if crow else BONE, 4)
		if crow:
			for s: float in [-1.0, 1.0]:
				trim.gem(head + look * Vector3(s * 0.105, 0.05, 0.05), (look * Vector3(s, 0.6, 0.1)).normalized(), 0.042, RED)
	if crow:
		# The light on its back: one cut, and one on the neck.
		for line: Array in [[-0.05, 0.20, 0.10, -0.13, 0.14, -0.30, 0.030], [0.06, 0.16, 0.16, 0.10, 0.17, -0.06, 0.022]]:
			var from := body + turn * Vector3(line[0], float(line[1]) + 0.03, line[2])
			var to := body + turn * Vector3(line[3], float(line[4]) + 0.02, line[5])
			trim.tri(from + Vector3(float(line[6]), 0, 0), from - Vector3(float(line[6]), 0, 0), to, BONE, body)
	else:
		# A pale half-collar and a short waxy cere over the bill.
		var throat := head.lerp(breast, 0.34)
		trim.tube([throat.lerp(breast, 0.16), throat, throat.lerp(head, 0.38)], [0.145, 0.165, 0.116], LINEN, 8)
		trim.gem(head + look * Vector3(0, 0.048, 0.153), look * Vector3.BACK, 0.073, BONE)
		for s: float in [-1, 1]:
			var eye := head + look * Vector3(s * 0.122, 0.101, 0.035)
			trim.gem(eye, look * Vector3(s * 0.75, 0.58, 0.32).normalized(), 0.047, BONE)
		# The rump, the bright place on the back.
		trim.quad(body + turn * Vector3(-0.10, 0.185, -0.26), body + turn * Vector3(0.11, 0.185, -0.22), body + turn * Vector3(0.06, 0.13, -0.50), body + turn * Vector3(-0.07, 0.13, -0.47), BONE, body)
		var ring := breast.lerp(head, 0.45) + turn * Vector3(0, 0, 0.10)
		trim.quad(ring + Vector3(-0.15, 0.0, -0.02), ring + Vector3(-0.02, 0.0, 0.10), ring + Vector3(0.13, 0.03, 0.0), ring + Vector3(0.0, -0.07, 0.09), BONE, breast - turn * Vector3(0, 0, 0.2))
	var fan: float = {GLIDE: 0.62, FLARE: 1.15, DOWN: 0.5, LEVEL: 0.42, UP: 0.34}.get(pose, 0.22)
	_tail(b, body, turn, -0.44, 0.44 if not crow else 0.50, fan, coat, INK, 0.45 if pose == FLARE else 0.05)
	for s: float in [-1.0, 1.0]:
		if pose == CROUCH or flying:
			var shoulder := body + turn * Vector3(s * 0.14, 0.11, 0.12)
			_wing(b, trim, shoulder, turn, s, MURDER_WINGS.get(pose, WINGS[pose]) if murder else WINGS[pose], 0.42, 0.74 if crow else 0.68, 0.44, coat, INK, GREY if crow else INK, INK if crow else LINEN)
			if not crow:
				# The same pale wedge, on the open arm.
				var out := turn * _way(s, WINGS[pose][0], WINGS[pose][1])
				var back := turn * Vector3(s * 0.10, -0.06, -1.0)
				var lie := out.cross(back) * s
				lie = lie.normalized() * (0.045 if lie.dot(turn * Vector3.UP) >= 0.0 else -0.045)
				trim.quad(shoulder + out * 0.05 + lie, shoulder + out * 0.40 + lie, shoulder + out * 0.33 + back * 0.25 + lie, shoulder + out * 0.06 + back * 0.17 + lie, LINEN, shoulder - lie)
		else:
			_folded(b, trim, body, turn, s, fat, 0.30 if not crow else 0.36, coat, INK, BONE if crow else INK)
	# Legs: straight under it, bent to spring, or reaching for the street.
	var limb := INK if crow else RED
	for s: float in [-1.0, 1.0]:
		if pose == FLARE:
			trim.tube([body + turn * Vector3(s * 0.09, -0.14, -0.02), body + Vector3(s * 0.12, -0.34, 0.16)], [0.035, 0.028], limb, 4)
			trim.box(body + Vector3(s * 0.12, -0.36, 0.22), Vector3(0.14, 0.04, 0.16), Basis(Vector3.RIGHT, -0.5), limb)
		elif not flying:
			trim.tube([Vector3(s * 0.09, h - 0.14, 0.0), Vector3(s * 0.11, (h - 0.14) * 0.5, -0.05 if pose != CROUCH else -0.10), Vector3(s * 0.10, 0.02, 0.05)], [0.036, 0.028, 0.028], limb, 4)
			trim.box(Vector3(s * 0.10, 0.03, 0.10), Vector3(0.15, 0.04, 0.17), Basis.IDENTITY, limb)
		elif pose == UP:
			# Just off the ground, still trailing.
			trim.tube([body + turn * Vector3(s * 0.08, -0.15, -0.10), body + turn * Vector3(s * 0.08, -0.24, -0.36)], [0.032, 0.02], limb, 4)
	return [b, trim]


## A hen; a rooster is a black one with a tail, a comb and spurs.
static func hen(pose: int, cock: bool) -> Array:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var puffed := pose == H_PUFFED
	var kick := pose == H_KICK
	var running := pose in [H_UP, H_DOWN, H_LEVEL, H_FOLD, H_KICK]
	var coat := INK if cock else BONE
	var fat := 0.43 if puffed else 0.33
	var low := -0.06 if pose == H_PECK else 0.0
	# Running it leans into it, and its back comes up with the wings going down.
	var h: float = 0.48 + {H_UP: -0.03, H_DOWN: 0.06}.get(pose, 0.0)
	var turn := Basis(Vector3.RIGHT, -0.35 if kick else (0.16 if running else 0.0))
	var body := Vector3(0, h, 0)
	var spine := []
	for p: Vector3 in [Vector3(0, 0.38 - low, -0.60), Vector3(0, 0.10 - low, -0.36), Vector3(0, 0.0, 0.0), Vector3(0, 0.06 + low, 0.26), Vector3(0, 0.10 + low * 2.0, 0.36)]:
		spine.append(body + turn * p)
	b.tube(spine, [0.05, 0.19, fat, fat * 0.8, 0.10], coat, 8)
	# The tail is a fan of cut strips.
	for i in 5:
		var root := body + turn * Vector3((i - 2) * 0.041, 0.20 - low, -0.44)
		var point := root + turn * Vector3((i - 2) * 0.115, float([0.24, 0.37, 0.42, 0.32, 0.23][i]), -0.39)
		trim.tube([root, root.lerp(point, 0.67), point], [0.04, 0.084, 0.008], INK if i != 1 else FUR, 5)
	var neck := body + Vector3(0, 0.34, 0.40)
	if pose == H_PECK:
		neck = Vector3(0, 0.22, 0.66)
	elif puffed:
		neck = body + Vector3(0, 0.20, 0.56)
	elif running:
		# Stretched out, and thrown about by the beat.
		neck = body + Vector3(0, 0.20 if pose in [H_DOWN, H_LEVEL] else 0.28, 0.56)
	b.tube([body + Vector3(0, 0.08 + low, 0.26), (body + Vector3(0, 0.10, 0.3) + neck) * 0.5 + Vector3(0, 0.02, 0.06), neck], [fat * 0.72, 0.14, 0.12], coat, 7)
	if puffed or cock:
		# The ruff stands out all round the neck.
		for k in 9:
			var a := TAU * k / 9.0
			var out := Vector3(cos(a), sin(a), 0.0)
			var from := neck.lerp(body + Vector3(0, 0.10, 0.28), 0.35) + out * 0.10
			var wide := 0.30 if puffed else 0.17
			var tone := LINEN if k % 2 == 0 else BONE
			if cock:
				tone = INK if k in [0, 1, 4, 6, 8] else BONE
			b.tri(from + Vector3(-out.y, out.x, 0) * 0.09, from - Vector3(-out.y, out.x, 0) * 0.09, from + out * wide + Vector3(0, 0, -0.24), tone, neck)
	var head := neck + Vector3(0, 0.04, 0.06)
	b.tube([head + Vector3(0, 0, -0.14), head, head + Vector3(0, -0.01, 0.13)], [0.066, 0.198 if cock else 0.177, 0.073], coat, 8)
	var dip := Vector3(0, -0.12 if pose == H_PECK else -0.04, 0.37 if cock else 0.33)
	trim.tube([head + Vector3(0, -0.02, 0.10), head + dip], [0.09, 0.006], BONE if cock else INK, 5)
	for s: float in [-1.0, 1.0]:
		trim.gem(head + Vector3(s * 0.14, 0.09, 0.05), Vector3(s, 0.6, 0.1).normalized(), 0.055, BONE if cock else INK)
		# Broadest cut on the shoulder, two barbs beneath.
		for i in 3:
			var start := body + turn * Vector3(s * fat * (0.46 + 0.22 * i), fat * (1.0 - 0.17 * i), 0.115 - i * 0.06)
			var tip := start + turn * Vector3(0.046 * s, -0.045 - 0.035 * i, -float([0.42, 0.26, 0.18][i]))
			trim.tri(start - Vector3.RIGHT * 0.056, start + Vector3.RIGHT * 0.056, tip, BONE if cock else FUR, body)
	if cock:
		# Long black sickles, falling to different heights. A blade of
		# light runs over the bend and dies away before each feather tip.
		for i in 5:
			var bend := (i - 2) * 0.167
			var root := body + Vector3(bend * 0.27, 0.18, -0.40)
			var high := body + Vector3(bend * 0.89, float([0.49, 0.84, 0.96, 0.71, 0.43][i]), -0.695)
			var arc := high + Vector3(bend * 0.63, -0.046, -0.295)
			var tip := body + Vector3(bend * 1.88, 0.44 - absf(bend), -1.34 + 0.67 * absf(bend))
			b.tube([root, root.lerp(high, 0.48), high, arc, arc.lerp(tip, 0.42) + Vector3.FORWARD * 0.09, tip], [0.07, 0.115, 0.10, 0.072, 0.051, 0.004], INK, 6)
			if i in [1, 2, 4]:
				trim.tri(high + Vector3(-0.055, 0.095, 0.06), high + Vector3(0.033, 0.11, -0.035), arc + Vector3(0, 0.08, -0.04), BONE, body)
	# The comb is a single low ridge with uneven, backward hooked lobes.
	var crest := 1.0 if cock else 0.56
	for i in 4:
		var base := head + Vector3(0, 0.115, 0.10 - i * 0.075)
		var point := base + Vector3((i % 2 - 0.5) * 0.084, float([0.16, 0.31, 0.355, 0.245][i]), -0.04 - 0.09 * i) * crest
		trim.tube([base, base.lerp(point, 0.42), point], [0.08 * crest, 0.106 * crest, 0.006], RED, 6)
	var wattle := head + Vector3(0.04, -0.12, 0.115)
	trim.tube([wattle, wattle + Vector3(0.01, -0.075, 0.056) * crest, wattle + Vector3(0, -0.205, 0.07) * crest], [0.042, 0.102 * crest, 0.014], RED, 6)
	for s: float in [-1.0, 1.0]:
		if running or puffed:
			var shoulder := body + turn * Vector3(s * fat * 0.62, 0.14, 0.14)
			_wing(b, trim, shoulder, turn, s, HEN_WINGS[pose], 0.34, 0.52, 0.42, coat, INK, INK)
		else:
			_folded(b, trim, body, turn, s, fat, 0.14, coat if cock else LINEN, INK, BONE if cock else INK)
		if kick:
			var heel := body + Vector3(s * 0.28, 0.03, 0.44)
			var claw := heel + Vector3(s * 0.21, 0.11, 0.43)
			b.tube([body + Vector3(s * 0.13, -0.12, 0.03), heel, claw], [0.12, 0.065, 0.046], FUR, 6)
			for j in 3:
				trim.tube([claw, claw + Vector3((j - 1) * 0.12, 0.075, 0.145), claw + Vector3((j - 1) * 0.18, -0.07, 0.22)], [0.039, 0.03, 0.004], BONE, 4)
			continue
		var stride: float = {H_UP: 0.20, H_LEVEL: 0.06, H_DOWN: -0.20, H_FOLD: -0.06}.get(pose, 0.0) * s
		trim.tube([Vector3(s * 0.10, h - 0.14, 0.02), Vector3(s * 0.11, 0.02 + maxf(0.0, stride) * 0.4, 0.04 + stride)], [0.035, 0.03], FUR, 4)
		var toe := Vector3(s * 0.11, 0.03 + maxf(0.0, stride) * 0.4, 0.04 + stride)
		for j in 3:
			trim.tube([toe, toe + Vector3(0.10 * (j - 1), -0.022, 0.18 if j == 1 else 0.12)], [0.031, 0.006], FUR, 4)
		if cock:
			trim.tube([toe + Vector3.UP * 0.12, toe + Vector3(s * 0.055, 0.18, -0.19)], [0.06, 0.005], BONE, 4)
	return [b, trim]


# ------ into the engine
static func mesh(ink: Node, blocks: Array, width: float, pale := true) -> ArrayMesh:
	var out := ArrayMesh.new()
	var coat: ShaderMaterial = ink.ink(Color.WHITE, INK if pale else BONE, width)
	if pale:
		(coat.next_pass as ShaderMaterial).next_pass = ink.rim(BONE, width * 2.4)
	blocks[0].commit(out, coat)
	blocks[1].commit(out, ink.ink(Color.WHITE, INK, 0.0))
	return out
