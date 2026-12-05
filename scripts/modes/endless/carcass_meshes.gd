extends RefCounted
## The Prey dead: what is left of a pig, a chick, a pigeon, a hen and a rooster,
## each cut in the blocks of the living ones (prey_figures.gd, bird_meshes.gd) and
## drawn about its middle as it lies. A carcass is built standing, stiff, and then
## laid over; what hangs from it (a head, a wing, a tongue) is put where it falls,
## on the street, by `_fall`. The cat and the dog are cut with the knife instead.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED


## Turns a drawing over: its middle to the origin, then rolled as it lies.
static func _lay(blocks: Array, middle: Vector3, turn: Basis) -> Array:
	for b: Shrouds.Block in blocks:
		var points := b.points
		for i in points.size():
			points[i] = turn * (points[i] - middle)
		b.points = points
	return blocks


## Where to put, on the standing drawing, what will lie at `lying` from the middle
## once it is laid over.
static func _fall(middle: Vector3, turn: Basis, lying: Vector3) -> Vector3:
	return middle + turn.inverse() * lying


## Toes clenched at the end of a stiff leg: three short hooks.
static func _claws(trim: Shrouds.Block, foot: Vector3, along: Vector3, across: Vector3, long: float, ink: Color) -> void:
	for k in 3:
		var spread := (k - 1) * 0.55 + 0.12
		var out := (along * cos(spread) + across * sin(spread)).normalized()
		var hook: Vector3 = foot + out * long * float([0.8, 1.0, 0.7][k])
		trim.tube([foot, hook, hook - along * long * 0.45 + out * long * 0.12], [0.026, 0.02, 0.006], ink, 3)


## A pig rolled on its flank, its four trotters stiff in the air and its tongue
## out of the side of its mouth: four meals, and it looks it.
static func pig() -> Array:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var middle := Vector3(0, 0.86, -0.10)
	var turn := Basis(Vector3.BACK, 1.98)
	b.tube([Vector3(0, 0.92, -1.12), Vector3(0, 0.90, -0.95), Vector3(0, 0.88, -0.35), Vector3(0, 0.84, 0.35), Vector3(0, 0.86, 0.75), Vector3(0, 0.84, 0.86)], [0.16, 0.52, 0.64, 0.61, 0.46, 0.30], BONE, 10)
	var head := Vector3(0.0, 0.82, 1.10)
	b.tube([Vector3(0, 0.90, 0.70), head, head + Vector3(0.02, -0.14, 0.42), head + Vector3(0.03, -0.17, 0.58)], [0.44, 0.40, 0.23, 0.20], BONE, 8)
	var nose := head + Vector3(0.03, -0.17, 0.58)
	trim.tube([nose, nose + Vector3(0, -0.01, 0.07)], [0.22, 0.20], LINEN, 8)
	var down := turn.inverse() * Vector3.DOWN
	for s: float in [-1.0, 1.0]:
		trim.box(nose + Vector3(s * 0.08, 0.02, 0.07), Vector3(0.07, 0.10, 0.04), Basis.IDENTITY, INK)
		# Shut: a slit where the eye was.
		trim.box(head + Vector3(s * 0.30, 0.17, 0.22), Vector3(0.04, 0.03, 0.17), Basis(Vector3.UP, s * 0.35) * Basis(Vector3.BACK, s * 0.4), INK)
		# The ears gone slack along the skull.
		var ear := head + Vector3(s * 0.30, 0.26, -0.04)
		b.tri(ear + Vector3(-0.14, 0, 0.02), ear + Vector3(0.14, 0, -0.02), ear + Vector3(s * 0.26, -0.20, 0.30), INK, head)
		b.tri(ear + Vector3(-0.12, 0.04, 0.02), ear + Vector3(0.12, 0.04, -0.02), ear + Vector3(s * 0.25, -0.12, 0.27), LINEN, head)
	# The mouth fallen open and the tongue out of it along the street.
	var mouth := nose + Vector3(0.0, -0.15, -0.04)
	trim.tri(mouth + Vector3(-0.10, 0.03, -0.14), mouth + Vector3(0.10, 0.03, -0.14), mouth + Vector3(0.0, -0.05, 0.06), RED, head)
	trim.tube([mouth, mouth + down * 0.10 + Vector3(0.02, 0, 0.12), mouth + down * 0.15 + Vector3(0.06, 0, 0.27)], [0.08, 0.07, 0.035], RED, 5)
	# Blots on the flank that is turned up and over the back, a bristled spine, a
	# tail gone straight.
	for blot: Array in [[-0.55, 1.15, 0.30, 0.46, 0.0], [0.18, 1.95, 0.22, 0.40, 2.0], [0.52, 0.95, 0.14, 0.30, 5.0], [-0.20, 0.15, 0.13, 0.26, 3.0]]:
		_blot(trim, blot[0], blot[1], blot[2], blot[3], blot[4])
	for k in 7:
		trim.box(Vector3(0, 1.50 - 0.008 * k * k, -0.75 + k * 0.22), Vector3(0.06, 0.10, 0.13), Basis(Vector3.RIGHT, 0.4), FUR)
	trim.tube([Vector3(0, 1.0, -1.10), Vector3(0.04, 0.96, -1.30), Vector3(0.10, 0.90, -1.46)], [0.06, 0.05, 0.02], LINEN, 4)
	# Stiff as table legs, the upper pair kicked out, the lower pair bent under.
	for leg: Array in [[0.30, 0.50, 0.30, 1.30], [-0.30, 0.50, 0.12, 1.05], [0.30, -0.62, -0.34, 1.30], [-0.30, -0.62, -0.18, 1.0]]:
		var root := Vector3(leg[0], 0.52, leg[1])
		var foot := Vector3(float(leg[0]) * float(leg[3]), -0.04, float(leg[1]) + float(leg[2]))
		var along := (foot - root).normalized()
		b.tube([root + Vector3.UP * 0.10, root.lerp(foot, 0.5), foot], [0.18, 0.12, 0.10], BONE, 5)
		trim.tube([foot - along * 0.05, foot + along * 0.10], [0.12, 0.10], INK, 5)
		trim.tri(foot + along * 0.11 + Vector3(0.0, 0.0, 0.05), foot + along * 0.11 - Vector3(0.0, 0.0, 0.05), foot + along * 0.02, BONE, foot - along)
	return _lay([b, trim], middle, turn)


## How far the pig's hide stands off its spine, along it.
static func _girth(z: float) -> float:
	var at := [-1.12, -0.95, -0.35, 0.35, 0.75, 0.86]
	var wide := [0.16, 0.52, 0.64, 0.61, 0.46, 0.30]
	for i in at.size() - 1:
		if z <= float(at[i + 1]):
			return lerpf(wide[i], wide[i + 1], clampf((z - float(at[i])) / (float(at[i + 1]) - float(at[i])), 0.0, 1.0))
	return wide[wide.size() - 1]


## A ragged blot laid on the pig's round hide: along it, round it from the top of
## the back (radians), how long, how wide.
static func _blot(trim: Shrouds.Block, z: float, a: float, long: float, wide: float, seed: float) -> void:
	var n := 11
	var edge: Array[Vector3] = []
	for i in n:
		var t := TAU * i / n
		var reach := 1.0 + 0.22 * sin(t * 3.0 + seed) + (0.38 if (i + int(seed)) % 4 == 0 else 0.0)
		var along := z + cos(t) * long * reach
		var round_a := a + sin(t) * wide * reach
		var r := _girth(along) + 0.014
		edge.append(Vector3(sin(round_a) * r, 0.87 + cos(round_a) * r, along))
	var r0 := _girth(z) + 0.014
	var mid := Vector3(sin(a) * r0, 0.87 + cos(a) * r0, z)
	for i in n:
		trim.tri(mid, edge[i], edge[(i + 1) % n], INK, Vector3(0, 0.87, z))


## A chick crumpled on its side: a fluff ball, the beak a little open, the legs stiff.
static func chick() -> Array:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var middle := Vector3(0, 0.30, -0.06)
	var turn := Basis(Vector3.BACK, 1.80)
	b.tube([Vector3(0, 0.29, -0.30), Vector3(0, 0.31, -0.18), Vector3(0, 0.30, 0.04), Vector3(0, 0.33, 0.16)], [0.03, 0.21, 0.26, 0.15], BONE, 7)
	var head := _fall(middle, turn, Vector3(0.10, -0.08, 0.36))
	var breast := Vector3(0, 0.34, 0.18)
	b.tube([breast, breast.lerp(head, 0.5) + turn.inverse() * Vector3(0, -0.04, 0), head], [0.13, 0.11, 0.17], BONE, 7)
	var look := (turn.inverse() * Vector3(0.45, -0.12, 0.88)).normalized()
	var up := (turn.inverse() * Vector3(-0.5, 0.86, 0.0)).normalized()
	trim.tube([head + look * 0.12 + up * 0.015, head + look * 0.27 + up * 0.03], [0.05, 0.008], RED, 4)
	trim.tube([head + look * 0.12 - up * 0.03, head + look * 0.24 - up * 0.07], [0.04, 0.006], RED, 4)
	var across := look.cross(up).normalized()
	trim.box(head + up * 0.12 + look * 0.05 + across * 0.04, Vector3(0.11, 0.025, 0.03), Basis(across, look.cross(across), look), INK)
	# One stub of a wing flung out, the other under it.
	trim.box(Vector3(0.24, 0.40, -0.02), Vector3(0.12, 0.06, 0.26), Basis(Vector3.BACK, 0.9), INK)
	trim.box(Vector3(-0.21, 0.30, -0.04), Vector3(0.10, 0.06, 0.22), Basis(Vector3.BACK, 0.3), INK)
	for s: float in [-1.0, 1.0]:
		var hip := Vector3(s * 0.08, 0.14, 0.0)
		var foot := Vector3(s * 0.11, -0.06, 0.04 + 0.05 * s)
		trim.tube([hip, foot], [0.032, 0.028], FUR, 4)
		_claws(trim, foot, (foot - hip).normalized(), Vector3(0, 0, 1), 0.07, FUR)
	return _lay([b, trim], middle, turn)


## A pigeon flat on its back: one wing splayed half open on the street, the feet
## curled up, the neck gone limp and the head lolled off to the other side.
static func pigeon() -> Array:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var body := Vector3(0, 0.40, 0)
	var middle := body + Vector3(0, 0, -0.05)
	var turn := Basis(Vector3.BACK, 2.62)
	var flat := turn.inverse()
	var fat := 0.22
	var spine := []
	for p: Vector3 in [Vector3(0, 0.05, -0.52), Vector3(0, 0.04, -0.32), Vector3(0, 0.0, -0.04), Vector3(0, 0.01, 0.20), Vector3(0, 0.06, 0.34)]:
		spine.append(body + p)
	b.tube(spine, [0.06, 0.15, fat, fat * 0.92, 0.11], GREY, 7)
	Birds._tail(b, body, Basis(Vector3.UP, 0.18), -0.44, 0.44, 0.62, GREY, INK, 0.05)
	# The wing under it is lost under it; the one on top is thrown out over the street.
	var shoulder := body + Vector3(0.14, 0.11, 0.12)
	Birds._wing(b, trim, shoulder, flat, -1.0, [-0.20, 0.22, -0.16, 0.62, 0.0, 0.70], 0.42, 0.68, 0.44, GREY, INK, INK, LINEN)
	# The neck and the head, lolled to the street on the far side.
	var head := _fall(middle, turn, Vector3(0.30, -0.08, 0.40))
	var breast := body + Vector3(0, 0.02, 0.22)
	b.tube([breast, breast.lerp(head, 0.55) + flat * Vector3(0, -0.05, 0.02), head], [fat * 0.80, 0.12, 0.10], INK, 6)
	var look := (flat * Vector3(0.62, -0.10, 0.78)).normalized()
	var up := (flat * Vector3(-0.30, 0.95, 0.0)).normalized()
	b.tube([head - look * 0.13, head, head + look * 0.13], [0.05, 0.15, 0.07], INK, 6)
	trim.tube([head + look * 0.10 + up * 0.01, head + look * 0.20 + up * 0.012, head + look * 0.31 - up * 0.02], [0.065, 0.05, 0.01], BONE, 4)
	trim.tube([head + look * 0.10 - up * 0.04, head + look * 0.24 - up * 0.09], [0.04, 0.008], BONE, 4)
	var across := look.cross(up).normalized()
	trim.tri(head + up * 0.135 - look * 0.02, head + up * 0.13 + look * 0.09 + across * 0.016, head + up * 0.13 + look * 0.09 - across * 0.016, BONE, head)
	# The collar, still the brightest of it.
	var ring := breast.lerp(head, 0.40)
	trim.quad(ring + up * 0.12 - across * 0.10, ring + up * 0.13 + look * 0.06, ring + up * 0.10 + across * 0.11, ring + up * 0.05 - look * 0.05, BONE, ring - up)
	# The feet in the air, curled up.
	for s: float in [-1.0, 1.0]:
		var hip := body + Vector3(s * 0.09, -0.14, 0.0)
		var foot := body + Vector3(s * 0.12, -0.38, 0.03 + 0.04 * s)
		trim.tube([hip, foot], [0.036, 0.028], RED, 4)
		_claws(trim, foot, (foot - hip).normalized(), Vector3(0, 0, 1), 0.08, RED)
	return _lay([b, trim], middle, turn)


## A hen spilled on its side: one wing out, ruffled, the legs kicked stiff and the
## head lolled. A rooster the same, black, its sickles splayed over the street and
## its comb gone limp.
static func hen(cock: bool) -> Array:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var coat := FUR if cock else BONE
	var fat := 0.31
	var body := Vector3(0, 0.48, 0)
	var middle := body + Vector3(0, 0.04, -0.05)
	var turn := Basis(Vector3.BACK, 1.88)
	var flat := turn.inverse()
	var spine := []
	for p: Vector3 in [Vector3(0, 0.34, -0.60), Vector3(0, 0.10, -0.36), Vector3(0, 0.0, 0.0), Vector3(0, 0.06, 0.26), Vector3(0, 0.10, 0.36)]:
		spine.append(body + p)
	b.tube(spine, [0.05, 0.19, fat, fat * 0.8, 0.10], coat, 8)
	# The tail fanned out on the street wider than it ever held it.
	for k in 3:
		var fan := (k - 1) * 0.45 + 0.1
		trim.box(_fall(middle, turn, Vector3(sin(fan) * 0.30, -0.16, -0.50 - cos(fan) * 0.22)), Vector3(0.11, 0.05, 0.36), flat * Basis(Vector3.UP, -fan) * Basis(Vector3.RIGHT, 0.25), INK)
	if cock:
		for k in 5:
			var bend := (k - 2) * 0.27 + 0.05
			var spread := (k - 2) * 0.34 + 0.12
			var arc := _fall(middle, turn, Vector3(sin(spread) * 0.42, 0.12 - 0.05 * absf(k - 2.0), -0.62 - cos(spread) * 0.34))
			var tip := _fall(middle, turn, Vector3(sin(spread) * 0.86, -0.25, -0.70 - cos(spread) * 0.70 - 0.05 * (k % 2)))
			trim.tube([body + Vector3(bend * 0.4, 0.20, -0.52), arc, tip], [0.09, 0.08, 0.015], [INK, RED, INK, LINEN, INK][k], 4)
	# The neck and the head, lolled out on the street.
	var head := _fall(middle, turn, Vector3(0.20, -0.16, 0.56))
	var root := body + Vector3(0, 0.08, 0.26)
	var neck := root.lerp(head, 0.5) + flat * Vector3(0, -0.06, 0.0)
	b.tube([root, neck, head - (head - neck).normalized() * 0.08], [fat * 0.72, 0.14, 0.12], coat, 7)
	var look := (flat * Vector3(0.55, -0.12, 0.83)).normalized()
	var up := (flat * Vector3(-0.85, 0.52, 0.0)).normalized()
	up = (up - look * up.dot(look)).normalized()
	var across := look.cross(up).normalized()
	b.tube([head - look * 0.14, head, head + look * 0.13], [0.05, 0.16, 0.06], coat, 7)
	if cock:
		# The ruff, still standing out round the neck.
		var ruff := root.lerp(neck, 0.65)
		var along := (neck - root).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var over := side.cross(along)
		for k in 8:
			var a := TAU * k / 8.0 + 0.3
			var out := side * cos(a) + over * sin(a)
			b.tri(ruff + out * 0.10 + out.cross(along) * 0.09, ruff + out * 0.10 - out.cross(along) * 0.09, ruff + out * (0.19 + 0.04 * (k % 3)) - along * 0.22, RED if k % 2 else LINEN, neck)
	# The beak agape, the comb and the wattle slack.
	trim.tube([head + look * 0.10 + up * 0.01, head + look * 0.29 - up * 0.01], [0.07, 0.01], RED, 4)
	trim.tube([head + look * 0.10 - up * 0.04, head + look * 0.25 - up * 0.10], [0.05, 0.008], RED, 4)
	var face := Basis(across, up, look)
	for k in 3:
		var droop := face * Basis(Vector3.BACK, 0.85 + 0.15 * k)
		trim.box(head + up * (0.13 - 0.03 * k) + look * (0.06 - 0.11 * k) - across * 0.07, Vector3(0.10, 0.34 if cock else 0.22, 0.13), droop * Basis(Vector3.RIGHT, -0.3 * k), RED)
	trim.box(head - up * 0.15 + look * 0.12 + across * 0.04, Vector3(0.12, 0.20, 0.09) * (1.35 if cock else 1.0), face * Basis(Vector3.BACK, 0.4), RED)
	trim.box(head + across * 0.12 + up * 0.05 + look * 0.04, Vector3(0.025, 0.03, 0.12), face, BONE if cock else INK)
	# The wing on the street side is under it; the other thrown out and ruffled.
	var shoulder := body + Vector3(fat * 0.62, 0.14, 0.14)
	Birds._wing(b, trim, shoulder, flat, -1.0, [0.10, -0.15, -0.28, 0.35, -0.35, 1.15], 0.34, 0.52, 0.42, coat, INK, INK)
	for k in 4:
		var at := shoulder + flat * Vector3(-0.30 - 0.11 * k, -0.02, 0.10 - 0.13 * k)
		trim.tri(at, at + flat * Vector3(-0.16, 0.06, -0.04 - 0.03 * k), at + flat * Vector3(-0.06, 0.05, -0.14), INK if k % 2 else coat, at - flat * Vector3.UP)
	# The legs kicked out stiff, the toes clenched.
	for s: float in [-1.0, 1.0]:
		var hip := body + Vector3(s * 0.10, -0.20, 0.02)
		var foot := body + Vector3(s * 0.16, -0.58, 0.04 + (0.12 if s > 0.0 else -0.07))
		var along := (foot - hip).normalized()
		trim.tube([hip, foot], [0.04, 0.03], FUR, 4)
		_claws(trim, foot, along, Vector3(0, 0, 1), 0.10, FUR)
		if cock:
			var spur := hip.lerp(foot, 0.7)
			trim.tube([spur, spur + Vector3(s * 0.02, 0.04, -0.14)], [0.04, 0.004], BONE, 4)
	return _lay([b, trim], middle, turn)
