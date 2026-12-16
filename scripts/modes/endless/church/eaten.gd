extends RefCounted
## Half eaten (beta 4): what the rats leave of a fallen Church figure, cut the same way on every
## one of them, so that the street knows at a glance who lies there and that there is food. Where
## they have been at it the black is opened on a raw bed of red, the bones across it in bone and
## its lip bitten black all round; what they dragged out of it lies on the stones beside. The red
## is the rats': it is the only red on a Church figure.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Knife := People.Knife
const Set := People.Set
const INK := People.INK
const BONE := People.BONE
const RED := preload("res://scripts/modes/endless/shroud_meshes.gd").RED


## A wound laid on a surface at `at`, facing `out`: `long` along `along`, `wide` across it, with
## `ribs` bones over it. Its rim is ragged, no two bites alike.
static func wound(s: Set, at: Vector3, out: Vector3, along: Vector3, long: float, wide: float, ribs := 4) -> void:
	out = out.normalized()
	along = (along - out * along.dot(out)).normalized()
	var across := out.cross(along).normalized()
	var n := 18
	var rim := []
	for k in n:
		var a := TAU * k / n
		var r := 1.0 - 0.26 * float((k * 7) % 5) / 4.0
		rim.append(at + along * cos(a) * long * 0.5 * r + across * sin(a) * wide * 0.5 * r)
	for k in n:
		s.pale.tri(at + out * 0.01, rim[k], rim[(k + 1) % n], RED, at - out * 9.0)
	# The bones in it, bowed up out of the red, none as long as the next.
	for j in ribs:
		var u := lerpf(-0.36, 0.36, (j + 0.5) / float(ribs)) * long
		var half := wide * 0.5 * sqrt(maxf(0.0, 1.0 - pow(2.0 * u / long, 2.0))) * (0.92 - 0.14 * float(j % 2))
		Knife.nick(s.trim, at + along * u - across * half + out * 0.03, at + along * (u + 0.04 * long) + across * half + out * 0.03, out, minf(long, wide) * 0.13, BONE, out * minf(long, wide) * 0.08)
	# Bites round its lip: black teeth into the red, of three sizes.
	for k in n:
		if k % 3 == 1:
			continue
		var p: Vector3 = rim[k]
		var q: Vector3 = rim[(k + 1) % n]
		var deep: float = [0.22, 0.34, 0.16][k % 3]
		s.trim.tri(p + out * 0.025, q + out * 0.025, p.lerp(q, 0.5).lerp(at, deep) + out * 0.025, INK, at - out * 9.0)


## A long bone dragged out on to the stones, knobbed at both ends, `thick` across.
static func bone(s: Set, from: Vector3, to: Vector3, thick: float) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP if absf(along.y) < 0.8 else Vector3.RIGHT).normalized()
	s.pale.tube([from, from.lerp(to, 0.18), from.lerp(to, 0.5), from.lerp(to, 0.82), to], [thick * 1.2, thick * 0.75, thick * 0.6, thick * 0.75, thick * 1.2], BONE, 6)
	for end: Vector3 in [from, to]:
		for f: float in [-1.0, 1.0]:
			s.pale.gem(end + side * f * thick * 0.75, (end - from.lerp(to, 0.5)).normalized(), thick * 0.9, BONE)


## A rib cage picked clean, lying on its side on the stones: its spine along `along`.
static func ribs(s: Set, at: Vector3, along: Vector3, size: float) -> void:
	along = along.normalized()
	var side := along.cross(Vector3.UP).normalized()
	s.pale.tube([at - along * size * 0.5, at, at + along * size * 0.5], [size * 0.08, size * 0.09, size * 0.07], BONE, 6)
	for j in 5:
		var root := at + along * size * lerpf(-0.36, 0.40, j / 4.0)
		var long: float = size * float([0.42, 0.52, 0.56, 0.50, 0.38][j])
		for f: float in [-1.0, 1.0]:
			if f > 0.0 and j == 2:
				continue
			s.pale.tube([root, root + side * f * long * 0.55 + Vector3.UP * long * 0.35, root + side * f * long * 0.95 + Vector3.UP * long * 0.05 - along * size * 0.05], [size * 0.045, size * 0.04, size * 0.02], BONE, 5)