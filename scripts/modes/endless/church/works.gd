extends RefCounted
## What the Church carries: the shrine, the bell and its cart, and the small
## things that fly off them. Cut as people.gd cuts its people, then pulled out of
## the square: nothing that is carried through a plague stands straight.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Knife := People.Knife
const Cut := People.Set
const INK := People.INK
const BONE := People.BONE
const FOE := People.FOE
const GREY := People.GREY
const LINEN := People.LINEN
const DARK := People.DARK


# ------------------------------------------------------------------ the shrine
## A black house of bones on two poles, its ridge a backbone, and out of the roof
## the saint's own arm with two fingers up. `open` 0..1: its doors. Its poles run
## along Z. `bound`: chained shut. `spent`: gaping, dark, the hand hanging.
static func shrine(open: float, bound := false, spent := false) -> Cut:
	var s := Cut.new()
	_bier(s)
	_casket(s)
	_roof(s)
	for side in 4:
		_door(s, side, open, spent)
	_arm(s, Vector3(0.0, 2.05, 0.05), spent, 1.45)
	if bound:
		for f: float in [-1.0, 1.0]:
			_chain(s, Vector3(-1.02 * f, 0.15, 1.2), Vector3(1.0 * f, 1.5, 1.28), Vector3(0, -0.12, 0.12))
			_chain(s, Vector3(1.10, 0.15, -1.0 * f), Vector3(1.12, 1.5, 0.95 * f), Vector3(0.14, -0.1, 0))
			_chain(s, Vector3(-1.10, 0.15, -1.0 * f), Vector3(-1.12, 1.5, 0.95 * f), Vector3(-0.14, -0.1, 0))
	_warp(s, func(p: Vector3) -> Vector3:
		var up := maxf(0.0, p.y - 0.1)
		return (p + Vector3(0.085 * up + 0.012 * up * up, 0.05 * p.x * minf(up, 1.0), -0.04 * up)).rotated(Vector3.UP, 0.045 * minf(up, 2.0)))
	return s


static func _bier(s: Cut) -> void:
	for f: float in [-1.0, 1.0]:
		s.dark.tube([Vector3(f * 0.82, 0, -2.75), Vector3(f * 0.82, 0.03, 0), Vector3(f * 0.82, 0, 2.75)], [0.11, 0.10, 0.11], DARK, 6)
		for z: float in [-2.2, 2.0]:
			Knife.nick(s.trim, Vector3(f * 0.82, 0.10, z - 0.35), Vector3(f * 0.82, 0.10, z + 0.45), Vector3.UP, 0.07, BONE)
	s.dark.box(Vector3(0, 0.06, 0), Vector3(2.0, 0.24, 2.5), Basis.IDENTITY, INK)
	# The cloth over it hangs in dags; five of them carry the Church's ink.
	for f: float in [-1.0, 1.0]:
		var z := -1.22
		for k in 7:
			var wide: float = [0.34, 0.42, 0.28, 0.40, 0.36, 0.30, 0.34][k]
			var long: float = [0.40, 0.62, 0.30, 0.72, 0.46, 0.34, 0.56][(k + (2 if f > 0.0 else 0)) % 7]
			s.dark.tri(Vector3(f * 1.01, 0.16, z), Vector3(f * 1.01, 0.16, z + wide), Vector3(f * 1.12, -long, z + wide * 0.4), INK, Vector3.ZERO)
			if k != 2 and k != 5:
				s.trim.tri(Vector3(f * 1.05, 0.12, z + wide * 0.06), Vector3(f * 1.05, 0.12, z + wide * 0.94), Vector3(f * 1.16, -long * 0.96, z + wide * 0.41), FOE, Vector3.ZERO)
			z += wide
		var x := -1.0
		for k in 5:
			var wide: float = [0.42, 0.34, 0.46, 0.36, 0.42][k]
			var long: float = [0.36, 0.66, 0.42, 0.30, 0.54][k]
			s.dark.tri(Vector3(x, 0.16, f * 1.26), Vector3(x + wide, 0.16, f * 1.26), Vector3(x + wide * 0.5, -long, f * 1.36), INK, Vector3.ZERO)
			if k != 3:
				s.trim.tri(Vector3(x + wide * 0.06, 0.12, f * 1.30), Vector3(x + wide * 0.94, 0.12, f * 1.30), Vector3(x + wide * 0.5, -long * 0.96, f * 1.40), FOE, Vector3.ZERO)
			x += wide


static func _casket(s: Cut) -> void:
	# Wider at the eaves than at the foot, like a coffin on end.
	var low := [Vector3(-0.74, 0.16, -1.0), Vector3(0.74, 0.16, -1.0), Vector3(0.74, 0.16, 1.0), Vector3(-0.74, 0.16, 1.0)]
	var high := [Vector3(-0.90, 1.56, -1.14), Vector3(0.90, 1.56, -1.14), Vector3(0.90, 1.56, 1.14), Vector3(-0.90, 1.56, 1.14)]
	for k in 4:
		var n := (k + 1) % 4
		s.dark.quad(low[k], high[k], high[n], low[n], INK, Vector3(0, 0.8, 0))
		# A thigh bone lashed at each corner, no two alike.
		var out := Vector3(signf(low[k].x), 0, signf(low[k].z)) * 0.07
		var foot: Vector3 = low[k] + out - Vector3(0, 0.02, 0)
		var top: Vector3 = high[k].lerp(low[k], [0.06, 0.22, 0.0, 0.14][k]) + out
		_bone(s, foot, top, 0.17)
		for t: float in [0.34, 0.66]:
			s.dark.tube(Knife.ring(foot.lerp(top, t), 0.18, 6), Knife.same(0.05, 7), INK, 4)


## A long bone, knobbed at both ends.
static func _bone(s: Cut, from: Vector3, to: Vector3, thick: float) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.BACK if absf(along.z) < 0.8 else Vector3.RIGHT).normalized()
	s.pale.tube([from, from.lerp(to, 0.16), from.lerp(to, 0.5), from.lerp(to, 0.84), to], [thick * 1.3, thick * 0.8, thick * 0.65, thick * 0.8, thick * 1.3], LINEN, 6)
	for end: Vector3 in [from, to]:
		for f: float in [-1.0, 1.0]:
			s.pale.gem(end + side * f * thick * 0.8, (end - from.lerp(to, 0.5)).normalized(), thick * 0.95, LINEN)


static func _roof(s: Cut) -> void:
	# The ridge sags between its ends.
	var spine := []
	for k in 7:
		var t := k / 6.0
		spine.append(Vector3(0, 2.62 - 0.30 * sin(t * PI) + 0.10 * t, lerpf(-1.34, 1.34, t)))
	for f: float in [-1.0, 1.0]:
		for k in 6:
			var z0: float = spine[k].z
			var z1: float = spine[k + 1].z
			var e0 := Vector3(f * 1.16, 1.36 - 0.10 * absf(sin(k * 1.7)), z0)
			var e1 := Vector3(f * 1.16, 1.36 - 0.10 * absf(sin((k + 1) * 1.7)), z1)
			s.dark.quad(e0, spine[k], spine[k + 1], e1, INK, Vector3(0, 0.5, 0))
			s.dark.quad(e0, e1, Vector3(f * 0.7, 1.46, z1), Vector3(f * 0.7, 1.46, z0), INK, Vector3(0, 4, 0))
		# Boards: four cuts down the slope, of very unequal length.
		var out := Vector3(f * 0.80, 0.80, 0).normalized()
		for c: Array in [[-1.02, 0.95, 0.30, 0.13], [-0.52, 0.50, 0.12, 0.09], [0.12, 0.90, 0.48, 0.12], [0.80, 0.98, 0.20, 0.15], [1.10, 0.60, 0.34, 0.07]]:
			var ridge := Vector3(0, 2.40, c[0])
			var eave := Vector3(f * 1.16, 1.34, c[0] + 0.06)
			Knife.nick(s.trim, ridge.lerp(eave, c[1]), ridge.lerp(eave, c[2]), out, c[3], BONE)
	for k in [0, 6]:
		var f := -1.0 if k == 0 else 1.0
		s.dark.tri(Vector3(-0.96, 1.42, f * 1.22), Vector3(0.96, 1.42, f * 1.22), spine[k] - Vector3(0, 0, f * 0.08), INK, Vector3.ZERO)
		# Out of the gable looks a skull.
		skull(s, Vector3(0.04 * f, 1.92, f * 1.26), Vector3(0, 0.45, f).normalized(), 0.54)
	# The ridge is a backbone.
	for k in 9:
		if k in [3, 4, 5]:
			continue
		var t := (k + 0.5) / 9.0
		var at := Vector3(0, 2.66 - 0.30 * sin(t * PI) + 0.10 * t, lerpf(-1.34, 1.34, t))
		var big: float = [0.24, 0.30, 0.25, 0.30, 0.3, 0.28, 0.32, 0.26, 0.28][k]
		s.pale.box(at, Vector3(big * 1.2, big, 0.15), Basis(Vector3.UP, 0.2 * sin(k * 2.3)), LINEN)
		for f: float in [-1.0, 1.0]:
			s.pale.tube([at, at + Vector3(f * big * 2.4, 0.02 - big * 1.6, 0.02)], [0.11, 0.02], LINEN, 4)
		s.pale.tube([at, at + Vector3(0, big * 1.3, -0.07)], [0.10, 0.015], LINEN, 4)


## A skull that looks along `out`: great sockets, few teeth, the jaw gone.
static func skull(s: Cut, at: Vector3, out: Vector3, r: float) -> void:
	var side := Vector3.UP.cross(out).normalized()
	var up := out.cross(side)
	Knife.loft(s.pale, [[at - up * r * 0.95 + out * r * 0.15, side, out, r * 0.42, r * 0.30], [at - up * r * 0.35 + out * r * 0.10, side, out, r * 0.66, r * 0.62], [at + up * r * 0.25, side, out, r * 0.98, r * 0.95], [at + up * r * 0.75, side, out, r * 0.80, r * 0.80], [at + up * r * 1.0, side, out, r * 0.25, r * 0.25]], LINEN, 9)
	for f: float in [-1.0, 1.0]:
		s.trim.gem(at + side * f * r * 0.40 + out * r * 0.76 + up * r * (0.02 + 0.05 * f), (out + side * f * 0.3).normalized(), r * (0.32 + 0.04 * f), INK)
	s.trim.tri(at + out * r * 0.80 - up * r * 0.22, at + out * r * 0.74 - up * r * 0.50 + side * r * 0.16, at + out * r * 0.74 - up * r * 0.50 - side * r * 0.12, INK, at)
	for k in 3:
		var x: float = [-0.24, 0.02, 0.22][k] * r
		s.trim.quad(at + side * x + out * r * 0.50 - up * r * 0.62, at + side * (x + 0.07 * r) + out * r * 0.50 - up * r * 0.62, at + side * (x + 0.05 * r) + out * r * 0.47 - up * r * 0.97, at + side * x + out * r * 0.47 - up * r * 0.97, INK, at)


static func _door(s: Cut, side: int, open: float, spent: bool) -> void:
	var turn := Basis(Vector3.UP, PI * 0.5 * side)
	var half := 0.46 if side % 2 == 0 else 0.60
	var deep := 1.10 if side % 2 == 0 else 0.86
	var put := func(x: float, y: float, z := 0.0) -> Vector3:
		return turn * Vector3(x, y, deep + z - 0.08 * (1.0 - y / 1.5))
	var arch := []
	for k in 8:
		var a := PI * k / 7
		arch.append(put.call(cos(a) * half * (1.0 if k % 2 else 0.90), 0.94 + sin(a) * 0.42, 0.03))
	arch.append(put.call(-half, 0.24, 0.05))
	arch.append(put.call(half, 0.24, 0.05))
	var c: Vector3 = put.call(0.0, 0.75, 0.05)
	if open > 0.0 and not spent:
		# It burns: the doorway is bare, and the light tears outwards over the wall.
		for k in arch.size():
			s.trim.tri(c, arch[k], arch[(k + 1) % arch.size()], BONE, Vector3.ZERO)
		for k in 7:
			var a := lerpf(-0.15, PI + 0.15, k / 6.0)
			var long: float = [0.22, 0.40, 0.18, 0.52, 0.26, 0.44, 0.16][k] * (0.5 + 0.7 * open)
			var d := Vector3(cos(a), sin(a), 0)
			var root: Vector3 = put.call(d.x * half * 0.86, 0.94 + d.y * 0.36, 0.06)
			var tip: Vector3 = put.call(d.x * (half + long), 0.94 + d.y * (0.42 + long * 0.7), 0.07)
			var w: Vector3 = turn * Vector3(-d.y, d.x, 0) * 0.07
			s.trim.tri(root - w, root + w, tip, BONE if k != 3 else FOE, Vector3.ZERO)
		skull(s, turn * Vector3(0.02, 0.72, deep + 0.06), turn * Vector3.BACK, 0.34)
	else:
		for k in arch.size():
			s.dark.tri(c, arch[k], arch[(k + 1) % arch.size()], INK, Vector3.ZERO)
		if spent:
			skull(s, turn * Vector3(-0.04, 0.50, deep + 0.02), turn * Vector3(0.3, -0.5, 1.0).normalized(), 0.30)
		else:
			for k in arch.size():
				# The frame is of ink, with two bites out of it.
				if k in [2, 8]:
					continue
				var n := (k + 1) % arch.size()
				var away := turn * Vector3(0, 0, 0.03)
				s.trim.quad(arch[k] + away, arch[n] + away, c + (arch[n] - c) * 1.34 + away, c + (arch[k] - c) * (1.26 if k % 3 else 1.40) + away, FOE, turn * Vector3(0, 0.7, 0))
			for b: Array in [[-0.62, 0.30, 0.86, 0.10], [0.64, 0.34, 0.80, 0.08], [0.02, 0.24, 0.62, 0.07]]:
				Knife.nick(s.trim, put.call(half * b[0], b[1], 0.07), put.call(half * b[0] + 0.03, b[2], 0.05), turn * Vector3.BACK, b[3], BONE)
			skull(s, put.call(0.03, 0.98, 0.10), turn * Vector3(0, 0.35, 1.0).normalized(), 0.30)
	if open > 0.0:
		for f: float in [-1.0, 1.0]:
			# A leaf, the one hanging lower than the other.
			var drop := 0.10 if f > 0.0 and spent else 0.0
			var hinge: Vector3 = Vector3(f * half, 0.22 - drop, deep + 0.05)
			var leaf := Vector3(-f * half * 0.96, -drop, 0).rotated(Vector3.UP, f * open * (2.0 if f > 0.0 else 1.7))
			var high := Vector3(0, 0.92, -0.02)
			s.dark.quad(turn * hinge, turn * (hinge + leaf), turn * (hinge + leaf + high * 1.3), turn * (hinge + high), INK, turn * (hinge + Vector3(0, 0, -2)))
			s.dark.quad(turn * hinge, turn * (hinge + leaf), turn * (hinge + leaf + high * 1.3), turn * (hinge + high), INK, turn * (hinge + Vector3(0, 0, 2)))
			Knife.nick(s.trim, turn * (hinge + leaf * 0.7 + high * 0.15), turn * (hinge + leaf * 0.8 + high * 1.15), turn * Vector3(0, 0.1, 1.0), 0.09, BONE)


## The saint's arm: a black sleeve out of the roof, and the hand, two fingers up.
static func _arm(s: Cut, root: Vector3, spent: bool, size := 1.0) -> void:
	var marks := [s.dark.points.size(), s.trim.points.size(), s.pale.points.size()]
	var tilt := Vector3(-0.21, 1.0, 0.04) if not spent else Vector3(0.72, 0.69, 0.26)
	var up := tilt.normalized()
	var x := (Vector3.RIGHT - up * up.x).normalized()
	var z := x.cross(up)
	s.dark.tube([root - up * 0.1, root + up * 0.35, root + up * 0.80, root + up * 0.95], [0.52, 0.42, 0.36, 0.42], INK, 10)
	for c: Array in [[0.7, 0.10, 0.80, 0.11], [2.3, 0.35, 0.82, 0.07], [4.4, 0.05, 0.75, 0.12], [5.6, 0.3, 0.8, 0.07]]:
		var d: Vector3 = x * cos(c[0]) + z * sin(c[0])
		Knife.nick(s.trim, root + up * c[1] + d * 0.50, root + up * c[2] + d * 0.38, d, c[3], BONE)
	# A cuff of the Church's ink, half gone.
	for k in 10:
		if k in [3, 4, 8]:
			continue
		var a := TAU * k / 10
		var b := TAU * (k + 1) / 10
		var p := x * cos(a) + z * sin(a)
		var q := x * cos(b) + z * sin(b)
		s.trim.quad(root + up * 0.86 + p * 0.415, root + up * 0.86 + q * 0.415, root + up * 0.97 + q * 0.45, root + up * 0.97 + p * 0.45, FOE, root + up * 0.9)
	var wrist := root + up * 0.92
	var palm := wrist + up * 0.46
	if spent:
		up = (up * 0.15 + x * 0.88 - Vector3(0, 0.72, 0) + z * 0.29).normalized()
		palm = wrist + up * 0.45 + Vector3(0, 0.12, 0)
		z = x.cross(up).normalized()
		x = up.cross(z).normalized()
	Knife.loft(s.pale, [[wrist - up * 0.05, x, z, 0.17, 0.14], [wrist + up * 0.14, x, z, 0.19, 0.14], [palm, x, z, 0.30, 0.15], [palm + up * 0.16, x, z, 0.27, 0.14]], LINEN, 8)
	for k in 4:
		var f := -0.21 + 0.14 * k
		var knuckle := palm + up * 0.13 + x * f
		if k < 2:
			var long: float = [0.72, 0.91][k] * (0.77 if spent else 1.0)
			# Two fingers clear of one another even in the far print. When the
			# bearers fail the joints give and the blessing curls up.
			var apart := x * (-0.22 if k == 0 else 0.13)
			var hinge := knuckle + up * long * 0.52 + apart * 0.62
			var tip := knuckle + up * long + apart
			if spent:
				tip = hinge + up * 0.08 + z * 0.33 + apart * 0.21
			s.pale.tube([knuckle, hinge, tip - up * 0.09, tip], [0.10, 0.098, 0.072, 0.042], LINEN, 7)
			s.trim.tube([hinge.lerp(knuckle, 0.32), hinge.lerp(knuckle, 0.16)], [0.107, 0.105], INK, 6)
		else:
			s.pale.tube([knuckle, knuckle + up * 0.14 + z * 0.12, knuckle - up * 0.06 + z * 0.22], [0.085, 0.085, 0.05], LINEN, 6)
	s.pale.tube([palm - up * 0.14 + x * 0.22, palm + up * 0.06 + x * 0.36 + z * 0.06, palm + up * 0.14 + x * 0.22 + z * 0.22], [0.10, 0.09, 0.05], LINEN, 6)
	# The wound in the palm.
	for f: float in [-1.0, 1.0]:
		Knife.nick(s.trim, palm - up * 0.12 + z * 0.15 * f, palm + up * 0.10 + z * 0.165 * f, z * f, 0.13, INK)
	# Larger than he was: it is what is seen over the heads.
	for k in 3:
		var b: Variant = [s.dark, s.trim, s.pale][k]
		for i in range(marks[k], b.points.size()):
			b.points[i] = root + (b.points[i] - root) * size


## The saint's bones in the second Ward. One for each turning arm of
## light. The bone comes first, its black binding catches fire when the light strikes.
static func relic(lit: bool) -> Cut:
	var s := Cut.new()
	var root := Vector3(0, -0.46, 0.0)
	var end := Vector3(0, 0.73, 1.02)
	_bone(s, root, end, 0.22)
	var axis := (end - root).normalized()
	var wrap := root.lerp(end, 0.44)
	s.dark.tube([wrap - axis * 0.17, wrap + axis * 0.08], [0.19, 0.22], INK, 7)
	s.trim.tube([wrap, wrap + axis * 0.16], [0.22, 0.19], FOE, 7)
	if lit:
		for i in 3:
			var side := float(i - 1)
			var base := wrap + Vector3(side * 0.17, 0, -0.1)
			var lip := base + Vector3(side * 0.21, 0.48, 0.13)
			var tip := end + Vector3(side * 0.51, 0.96 - 0.24 * absf(side) + 0.11 * side, 0.13)
			s.trim.tube([base, lip, lip.lerp(tip, 0.61) - Vector3(0.11, 0, 0.03), tip], [0.10, 0.19, 0.11, 0.007], FOE, 5)
	return s


static func _chain(s: Cut, from: Vector3, to: Vector3, sag: Vector3) -> void:
	var n := 7
	var along := (to - from).normalized()
	for k in n:
		var t := (k + 0.5) / n
		var at := from.lerp(to, t) + sag * sin(t * PI)
		var side := along.cross(Vector3.UP if k % 2 else Vector3.BACK).normalized()
		s.pale.box(at, Vector3(0.10, 0.13, 0.23), Basis(side, side.cross(-along), -along).orthonormalized(), BONE)
		s.trim.box(at, Vector3(0.115, 0.05, 0.10), Basis(side, side.cross(-along), -along).orthonormalized(), INK)


static func _warp(s: Cut, how: Callable) -> void:
	for b in [s.dark, s.trim, s.pale]:
		for i in b.points.size():
			b.points[i] = how.call(b.points[i])


# ------------------------------------------------------------------ the bell
## The bell of Saint Roch: a black weight with a tongue in it. One long cut down
## its turn, a crude cross in its side, the Church's ink on the lip it strikes with.
## Lit by its own light, as the Church's five are (beta 4, the owner: it was black and
## teal): down the left of each face a broad plane of bone torn into teeth towards the
## cross, black cut back into it, and the shoulder lit. Hung from its crown at the origin.
static func bell(split := false, spent := false) -> Cut:
	var s := Cut.new()
	var profile := [[-0.16, 0.20], [-0.28, 0.56], [-0.52, 0.86], [-0.95, 1.02], [-1.45, 1.10], [-1.85, 1.24], [-2.06, 1.42], [-2.34, 1.78], [-2.56, 1.84], [-2.60, 1.62]]
	var sides := 22
	var rings := []
	for row: Array in profile:
		var ring := []
		for k in sides:
			var a := TAU * k / sides
			var dent := 1.0 - 0.05 * maxf(0.0, cos(a - 2.2)) * smoothstep(-0.4, -2.0, row[0])
			ring.append(Vector3(cos(a) * row[1] * dent, row[0] - (0.05 if k % 7 == 3 and row[0] < -2.3 else 0.0), sin(a) * row[1] * dent))
		rings.append(ring)
	if split:
		# Two pieces of the mouth shear down. The missing bite through the
		# band is visible from behind, where the long crack is hidden.
		for index in [5, 16]:
			for row in range(6, 10):
				rings[row][index] += Vector3(0.06, -0.13, 0.02) * (row - 5)
				rings[row][index + 1] += Vector3(-0.02, 0.06, 0) * (row - 5)
	for i in rings.size() - 1:
		for k in sides:
			var n := (k + 1) % sides
			# The struck lip: a band that is bitten through twice.
			var struck: bool = not spent and i == 7 and not k in [3, 10, 11, 17]
			if split and k in [5, 16] and i >= 7:
				continue
			s.dark.quad(rings[i][k], rings[i + 1][k], rings[i + 1][n], rings[i][n], FOE if struck else INK, Vector3(0, profile[i][0] + (0.3 if i == 8 else 0.0), 0))
	for k in sides:
		s.dark.tri(Vector3(0, -1.9, 0), rings[9][k], rings[9][(k + 1) % sides], INK, Vector3(0, 0, 0))
	# The light down its turns, on the dark side of each cross: a long cut under its arm, a short one over it.
	for q in 3:
		var base := TAU * q / 3 + 0.5
		for c: Array in [[1.47, 1.32, 2.12, 0.34, 0.06], [1.70, 0.36, 0.80, 0.16, 0.04]]:
			var path := []
			var outs := []
			for i in 9:
				var h := lerpf(c[1], c[2], i / 8.0)
				var a: float = base + c[0] + c[4] * sin(i / 8.0 * PI)
				path.append(Vector3(cos(a), 0, sin(a)) * _at(profile, -h) + Vector3(0, -h, 0))
				outs.append(Vector3(cos(a), 0.45, sin(a)).normalized())
			path.reverse()
			outs.reverse()
			Knife.sliver(s.trim, path, outs, c[3], BONE, 0.03)
		# Each face bears the same sign.
		var mid := base + 1.15
		_lit_face(s, profile, mid)
		var at := func(a: float, h: float) -> Vector3:
			return Vector3(cos(mid + a), 0, sin(mid + a)) * (_at(profile, -h) + 0.03) + Vector3(0, -h, 0)
		var out := Vector3(cos(mid), 0.2, sin(mid)).normalized()
		# A crooked cross cut deep through the black. Lay each stave flush
		# against the turning wall so the edges survive a side view.
		var stave := [[0.48, 0.20], [0.64, 0.13], [0.99, 0.12], [1.32, 0.095], [1.87, 0.16], [1.97, 0.035]]
		for j in stave.size() - 1:
			var a: Array = stave[j]
			var b: Array = stave[j + 1]
			var shift := 0.04 * (j - 2)
			s.trim.quad(at.call(shift - a[1], a[0]), at.call(shift + a[1], a[0]), at.call(shift + 0.04 + b[1], b[0]), at.call(shift + 0.04 - b[1], b[0]), BONE, Vector3.ZERO)
		for f: float in [-1, 1]:
			var h := 1.0 - 0.05 * f
			s.trim.quad(at.call(0.04 * f, 0.90), at.call(f * 0.28, h - 0.09), at.call(f * 0.28, h + 0.12), at.call(0.04 * f, 1.12), BONE, Vector3.ZERO)
			s.trim.quad(at.call(f * 0.28, h - 0.09), at.call(f * 0.57, h - 0.16), at.call(f * 0.55, h + 0.19), at.call(f * 0.28, h + 0.12), BONE, Vector3.ZERO)
		if spent:
			Knife.nick(s.trim, at.call(-0.22, 1.85), at.call(0.23, 1.36), out, 0.17, INK)
		elif split and q != 0:
			# The cart turns during the toll. The fracture continues round
			# both rear quarters, with a shorter fork on the dark side.
			var crack := [[0.38, 0.79], [0.26, 1.32], [0.44, 1.59], [0.08, 1.91], [0.29, 2.14], [0.13, 2.56]]
			var first := 0 if q == 1 else 2
			var way := -1.0 if q == 1 else 1.0
			for i in range(first, crack.size() - 1):
				var point: Array = crack[i]
				var other: Array = crack[i + 1]
				var width := 0.041 + 0.017 * i
				var x0: float = point[0] * way
				var x1: float = other[0] * way
				s.trim.quad(at.call(x0 - width, point[1]), at.call(x0 + width, point[1]), at.call(x1 + width + 0.017, other[1]), at.call(x1 - width - 0.017, other[1]), BONE, Vector3.ZERO)
	# What it hangs by.
	for f: float in [-1.0, 1.0]:
		s.dark.tube([Vector3(f * 0.10, 0.16, 0), Vector3(f * 0.34, 0.02, 0), Vector3(f * 0.32, -0.3, 0)], [0.10, 0.11, 0.12], INK, 6)
	s.dark.tube([Vector3(0, 0.16, 0), Vector3(0, -0.3, 0)], [0.18, 0.26], INK, 7)
	if split:
		var last := Vector3(-0.17, -0.45, 0.90)
		for k in 6:
			var t := (k + 1) / 6.0
			var h := 0.45 + 2.05 * t
			var x := -0.12 + (0.19 if k % 2 else -0.13) * (0.5 + t)
			var r := _at(profile, -h) + 0.04
			var next := Vector3(x, -h, sqrt(maxf(0.1, r * r - x * x)))
			var w := 0.067 + 0.24 * t
			s.trim.quad(last - Vector3(w * 0.6, 0, 0), last + Vector3(w * 0.6, 0, 0), next + Vector3(w, 0, 0), next - Vector3(w, 0, 0), BONE, Vector3(0, -1.5, 0))
			last = next
	elif spent:
		# The tongue has swung out on a slack strap. No enemy band on
		# the rim until the ringers return.
		s.dark.tube([Vector3(0, -2.0, 0), Vector3(-0.26, -2.86, 1.25), Vector3(-0.27, -3.06, 2.26)], [0.18, 0.15, 0.23], INK, 7)
		s.pale.tube([Vector3(-0.27, -3.01, 2.22), Vector3(-0.32, -3.14, 2.64), Vector3(-0.29, -3.48, 2.78), Vector3(-0.41, -3.73, 2.82)], [0.32, 0.58, 0.48, 0.17], BONE, 8)
	else:
		# The tongue hangs out.
		s.pale.tube([Vector3(0, -1.6, 0), Vector3(0.05, -2.55, 0), Vector3(0.06, -2.80, 0), Vector3(0.07, -3.05, 0), Vector3(0.07, -3.40, 0)], [0.14, 0.24, 0.52, 0.60, 0.16], BONE, 9)
		Knife.nick(s.trim, Vector3(-0.36, -3.10, 0.48), Vector3(-0.22, -2.72, 0.44), Vector3(-0.4, 0, 1).normalized(), 0.14, INK)
		Knife.nick(s.trim, Vector3(0.30, -3.20, 0.42), Vector3(0.40, -2.95, 0.40), Vector3(0.6, 0, 1).normalized(), 0.10, INK)
	return s


## The light down one face of the bell, left of its cross at `mid`: a plane of bone from the
## shoulder to the lip, wide clear of the cross's arms and close in under them, its edge
## towards the cross cut in teeth; two black cuts back into it; a crescent over the shoulder.
static func _lit_face(s: Cut, profile: Array, mid: float) -> void:
	var on := func(a: float, h: float, lift: float) -> Vector3:
		return Vector3(cos(a), 0, sin(a)) * (_at(profile, -h) + lift) + Vector3(0, -h, 0)
	# Cut across in narrow columns, each flat piece close to the curve: one quad from edge
	# to edge was a chord sunk inside the black, so that only its teeth showed.
	# 17 December: at the widest view the old teeth (twelve rows, every other one stepped) and two
	# cuts ran together into grey, and its bone fell from 38 % of it close to 25 % far off. Fewer,
	# bigger teeth, the plane carried in under the arms to the stave, one cut back into it: the
	# light holds as a plane at 55 m. Its far edge stays clear of the face's edge, so that the bell
	# is outlined black on either side however it swings.
	var rows := 8
	var columns := 7
	var last := []
	for i in rows + 1:
		var h := lerpf(0.50, 2.32, i / float(rows))
		var from := mid - (1.42 if h > 0.78 and h < 1.34 else 1.59) + 0.05 * sin(h * 3.1)
		var to := mid - (0.76 if h < 1.30 else 0.30) + (0.20 if i % 2 and i < rows else 0.0)
		var row := []
		for j in columns + 1:
			row.append(on.call(lerpf(from, to, j / float(columns)), h, 0.026))
		if i:
			for j in columns:
				s.trim.quad(last[j], row[j], row[j + 1], last[j + 1], BONE, Vector3(0, -h, 0))
		last = row
	for c: Array in [[-1.20, 0.80, -1.02, 2.05, 0.10]]:
		var a: Vector3 = on.call(mid + c[0], c[1], 0.05)
		var b: Vector3 = on.call(mid + c[2], c[3], 0.05)
		Knife.nick(s.trim, a, b, Vector3(cos(mid + c[0]), 0.2, sin(mid + c[0])).normalized(), c[4], INK)
	var path := []
	var outs := []
	for i in 9:
		var a := lerpf(mid - 1.55, mid + 0.55, i / 8.0)
		var h := 0.40 + 0.06 * sin(i * 1.3)
		path.append(on.call(a, h, 0.0))
		outs.append(Vector3(cos(a), 0.9, sin(a)).normalized())
	Knife.sliver(s.trim, path, outs, 0.30, BONE, 0.03)


static func _at(profile: Array, h: float) -> float:
	for i in profile.size() - 1:
		if h >= profile[i + 1][0]:
			return lerpf(profile[i][1], profile[i + 1][1], clampf(inverse_lerp(profile[i][0], profile[i + 1][0], h), 0.0, 1.0))
	return profile[-2][1]


## Its cart: a sagging bed on four solid wheels, two trestles that lean, and the
## beam. The bell hangs at BELL_AT; the wheels and the bell are placed apart from
## it. It rolls to +Z.
const BELL_AT := Vector3(0.16, 4.62, 0.2)
const WHEELS := [Vector3(1.62, 0.78, 1.55), Vector3(-1.60, 0.78, 1.35), Vector3(1.58, 0.78, -1.45), Vector3(-1.66, 0.78, -1.6)]
const TEAM_AT := 4.2


static func cart() -> Cut:
	var s := Cut.new()
	for f: float in [-1.0, 1.0]:
		_timber(s, Vector3(f * 1.18, 1.02, -2.5 - 0.15 * f), Vector3(f * 1.12, 1.0, 2.5 + 0.2 * f), 0.36)
		_timber(s, Vector3(f * 1.98, 0.95, -1.35), Vector3(f * 1.50, 4.75, 0.35), 0.36)
		_timber(s, Vector3(f * 1.92, 0.95, 1.75), Vector3(f * 1.62, 4.95, -0.05), 0.40)
		for z: float in [1.5, -1.5]:
			s.dark.tube([Vector3(f * 1.8, 0.78, z), Vector3(f * 0.9, 0.80, z)], [0.14, 0.14], INK, 6)
	_timber(s, Vector3(1.82, 2.25, -0.9), Vector3(1.70, 2.75, 1.2), 0.24)
	_timber(s, Vector3(-1.75, 3.1, -0.5), Vector3(-1.86, 2.2, 1.35), 0.22)
	# Planks, none as long as the next.
	var z := -2.35
	for k in 6:
		var wide: float = [0.86, 0.70, 0.94, 0.66, 0.90, 0.60][k]
		var reach: float = [1.42, 1.30, 1.62, 1.36, 1.50, 1.28][k]
		# Every other one scrubbed pale by the feet on it, a black split along it.
		var pale := k % 2 == 1
		(s.pale if pale else s.dark).box(Vector3(0.07 * sin(k * 2.0), 1.22 - 0.05 * (k % 2), z + wide * 0.5), Vector3(reach * 2.0, 0.14, wide - 0.06), Basis(Vector3.UP, 0.05 * sin(k * 3.1)) * Basis(Vector3.BACK, 0.03 * cos(k * 2.2)), LINEN if pale else INK)
		if k != 2:
			Knife.nick(s.trim, Vector3(-reach * 0.85 + 0.3 * (k % 3), 1.31, z + wide * 0.3), Vector3(reach * (0.25 if k % 2 else 0.8), 1.31, z + wide * 0.42), Vector3.UP, 0.10 if pale else 0.16, INK if pale else BONE)
		z += wide
	# The beam, thick as a man, pressed down in the middle.
	_timber(s, Vector3(-2.25, 5.05, 0.1), Vector3(0.16, 4.86, 0.2), 0.52)
	_timber(s, Vector3(0.16, 4.86, 0.2), Vector3(2.15, 4.98, 0.3), 0.50)
	for x: float in [-0.10, 0.02, 0.15, 0.27, 0.40]:
		s.pale.tube([Vector3(x, 5.14, 0.45), Vector3(x + 0.04, 4.56, 0.50), Vector3(x + 0.05, 4.54, -0.10), Vector3(x, 5.14, -0.07), Vector3(x, 5.14, 0.45)], [0.06, 0.06, 0.06, 0.06, 0.06], LINEN, 4)
	# Props that were nailed on when it began to go.
	_timber(s, Vector3(2.3, 1.3, 2.1), Vector3(1.66, 3.6, 0.6), 0.20)
	_timber(s, Vector3(-2.05, 1.25, -2.2), Vector3(-1.62, 3.9, -0.1), 0.22)
	# The shafts they draw it by.
	for f: float in [-1.0, 1.0]:
		_timber(s, Vector3(f * 0.60, 0.98, 2.3), Vector3(f * 0.45, 1.05, TEAM_AT), 0.22)
	_timber(s, Vector3(-1.6, 1.08, TEAM_AT - 0.05), Vector3(1.55, 1.02, TEAM_AT + 0.05), 0.22)
	_warp(s, func(p: Vector3) -> Vector3:
		var up := maxf(0.0, p.y - 1.1)
		var bed := clampf(1.0 - absf(p.z) / 2.6, 0.0, 1.0)
		return p + Vector3(0.035 * up, -0.16 * bed * (1.0 - clampf(absf(p.x) / 1.6, 0.0, 1.0)) * clampf(2.0 - p.y, 0.0, 1.0), 0.02 * up * p.x))
	return s


## A wheel of planks, its edge chipped, one of them split.
static func wheel() -> Cut:
	var s := Cut.new()
	var n := 14
	var edge := func(k: int) -> Vector3:
		var a := TAU * (k % n) / n
		var r: float = 0.86 if (k % n) % 5 != 3 else 0.76
		return Vector3(0, sin(a) * r, cos(a) * r)
	for k in n:
		for x: float in [-0.15, 0.15]:
			# Its faces lit but for the split plank, below the hub on its back side.
			var lit := not (k in [8, 9, 10] and x < 0.0) and k != 9
			(s.pale if lit else s.dark).tri(Vector3(x, 0, 0), edge.call(k) + Vector3(x, 0, 0), edge.call(k + 1) + Vector3(x, 0, 0), LINEN if lit else INK, Vector3(-x * 5.0, 0, 0))
		s.dark.quad(edge.call(k) + Vector3(-0.15, 0, 0), edge.call(k + 1) + Vector3(-0.15, 0, 0), edge.call(k + 1) + Vector3(0.15, 0, 0), edge.call(k) + Vector3(0.15, 0, 0), DARK, Vector3.ZERO)
	for f: float in [-1.0, 1.0]:
		var out := Vector3(f, 0, 0)
		# The joints of its planks, cut black across the pale.
		Knife.nick(s.trim, Vector3(f * 0.17, -0.74, 0.26), Vector3(f * 0.17, 0.76, 0.30), out, 0.09, INK)
		Knife.nick(s.trim, Vector3(f * 0.17, 0.70, -0.32), Vector3(f * 0.17, -0.40, -0.28), out, 0.07, INK)
		s.dark.tube([Vector3(f * 0.10, 0, 0), Vector3(f * 0.32, 0, 0)], [0.24, 0.17], INK, 7)
		s.pale.gem(Vector3(f * 0.30, 0, 0), out, 0.13, BONE)
	for k in 4:
		# Nails in the tread, so that it is seen to turn.
		var a := TAU * k / 4 + 0.3 * (k % 2)
		s.trim.box(Vector3(0.0, sin(a) * 0.84, cos(a) * 0.84), Vector3(0.18, 0.12, 0.12), Basis(Vector3.RIGHT, -a), BONE)
	return s


## A squared trunk, black, with the faces that look up lit.
static func _timber(s: Cut, from: Vector3, to: Vector3, wide: float) -> void:
	var along := to - from
	var up := Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.BACK
	var turn := Basis.looking_at(along, up)
	var rings := []
	for k in 4:
		var t := k / 3.0
		var w: float = wide * 0.5 * [1.06, 0.92, 1.0, 0.86][k]
		rings.append([from.lerp(to, t) + turn.x * wide * 0.10 * sin(t * 5.0), (turn.x + turn.y).normalized(), (turn.y - turn.x).normalized(), w * 1.35, w * 1.35])
	var skin := Knife.loft(s.dark, rings, INK, 4)
	# The faces turned up to the light are bone (beta 4: the bell was black), kept in
	# from the black arrises, ragged at the ends and split once along the grain.
	for k in 4:
		var n := (k + 1) % 4
		var middle: Vector3 = (skin[1][k] + skin[1][n] + skin[2][k] + skin[2][n]) * 0.25
		var heart: Vector3 = (rings[1][0] + rings[2][0]) * 0.5
		var out := (middle - heart).normalized()
		if out.y < 0.05:
			continue
		var last := []
		for i in 4:
			var a: Vector3 = skin[i][k]
			var b: Vector3 = skin[i][n]
			var keep := 0.14 + (0.10 if i == 0 or i == 3 else 0.0) * (1.0 if k % 2 else -0.4)
			var row := [a.lerp(b, keep) + out * 0.02, a.lerp(b, 1.0 - keep * 0.8) + out * 0.02]
			if i == 0:
				row = [row[0].lerp(skin[1][k], 0.10) + out * 0.02, row[1].lerp(skin[1][n], 0.04) + out * 0.02]
			if i:
				s.trim.quad(last[0], row[0], row[1], last[1], BONE, (rings[i][0] + rings[i - 1][0]) * 0.5)
			last = row
		var grain := 0.42 + 0.14 * (k % 2)
		var a0: Vector3 = (skin[0][k] as Vector3).lerp(skin[0][n], grain).lerp((skin[1][k] as Vector3).lerp(skin[1][n], grain), 0.5)
		var b0: Vector3 = (skin[3][k] as Vector3).lerp(skin[3][n], grain - 0.08).lerp((skin[2][k] as Vector3).lerp(skin[2][n], grain - 0.08), 0.15)
		Knife.nick(s.trim, a0 + out * 0.04, b0 + out * 0.04, out, clampf(wide * 0.16, 0.05, 0.09), INK)


# ------------------------------------------------------------------ small things
static func link() -> Cut:
	var s := Cut.new()
	var path := []
	for k in 9:
		var a := TAU * k / 8
		path.append(Vector3(cos(a) * 0.17, 0, sin(a) * 0.31))
	s.pale.tube(path, [0.085, 0.07, 0.10, 0.07, 0.085, 0.07, 0.10, 0.07, 0.085], BONE, 5)
	return s


## Unit long, unit thick.
static func bar(ink: Color) -> Cut:
	var s := Cut.new()
	(s.dark if ink == DARK else s.pale).tube([Vector3(0, 0, -0.5), Vector3(0, 0, 0.5)], [0.5, 0.5], ink, 5)
	return s


## A cut puff of incense, or of dust off a fallen bell: bone curls, black between.
static func puff(n: int) -> Cut:
	var s := Cut.new()
	var ring := []
	for k in 15:
		var a := TAU * k / 15
		var lobe := 0.30 + 0.20 * absf(sin(a * 2.5 + n * 0.8)) * (1.0 + 0.4 * sin(a + n * 1.7))
		ring.append(Vector3(cos(a) * lobe, 0.0, -sin(a) * lobe))
	for k in 15:
		s.pale.tri(Vector3.ZERO, ring[k], ring[(k + 1) % 15], BONE, Vector3(0, -1, 0))
	for k in 3:
		var a := 0.7 + k * 2.0 + n
		var r: float = [0.30, 0.20, 0.36][k]
		Knife.nick(s.trim, Vector3(cos(a) * r * 0.2, 0.02, -sin(a) * r * 0.2), Vector3(cos(a + 1.1) * r, 0.02, -sin(a + 1.1) * r), Vector3.UP, 0.10, INK, Vector3(cos(a), 0, -sin(a)) * 0.09)
	return s


## A shard of what was whole: stone, wood or bronze.
static func shard() -> Cut:
	var s := Cut.new()
	s.dark.tube([Vector3(0, 0, -0.5), Vector3(0.1, 0.05, 0.0), Vector3(0, 0, 0.55)], [0.04, 0.26, 0.02], INK, 4)
	Knife.nick(s.trim, Vector3(-0.06, 0.16, -0.25), Vector3(0.06, 0.18, 0.34), Vector3.UP, 0.12, BONE)
	return s


## What breaks out of holy things when they break: a gouge of white, the Church's ink
## down one side of it and a black bite down the other.
static func spear() -> Cut:
	var s := Cut.new()
	s.trim.tri(Vector3(-0.15, 0, 0.08), Vector3(0.10, 0, 0.0), Vector3(-0.02, 0, 1.0), INK, Vector3(0, -1, 0))
	s.trim.tri(Vector3(-0.11, 0.02, 0.05), Vector3(0.14, 0.02, 0.03), Vector3(0, 0.02, 0.96), FOE, Vector3(0, -1, 0))
	s.trim.tri(Vector3(-0.10, 0.04, 0.06), Vector3(0.07, 0.04, 0.05), Vector3(-0.01, 0.04, 0.84), BONE, Vector3(0, -1, 0))
	return s


## One of the Archangel's seal (archangel.gd): a great flight feather driven into the
## street, 2.6 m of it standing. A black blade, its section a flat diamond so it reads
## from every side; the Church's ink only down its cutting edge; one bone cut along
## its ridge. Its broad side is X, its edge +X; a little of it is under the stones.
static func quill() -> Cut:
	var s := Cut.new()
	var n := 9
	var rings := []
	for i in n + 1:
		var t := i / float(n)
		var w := 0.32 * (0.55 + 0.6 * sin(PI * minf(1.0, 0.1 + t * 0.75))) * pow(maxf(0.0, 1.0 - pow(t, 4.0)), 0.7)
		if i == n:
			w = 0.004
		rings.append([Vector3(0.46 * t * t, -0.3 + 2.9 * t, 0.0), Vector3.RIGHT, Vector3.BACK, w, w * 0.36 + 0.012])
	var out := Knife.loft(s.dark, rings, INK, 4)
	# The edge: a band of the Church's ink on both faces, broad at the belly.
	for i in n:
		for f: int in [1, 3]:
			var lift := Vector3(0.008, 0.0, 0.014 * (1.0 if f == 1 else -1.0))
			var part := 0.30 + 0.10 * sin(PI * i / float(n))
			var a: Vector3 = out[i][0] + lift
			var b: Vector3 = out[i + 1][0] + lift
			var c: Vector3 = (out[i + 1][0] as Vector3).lerp(out[i + 1][f], part) + lift
			var d: Vector3 = (out[i][0] as Vector3).lerp(out[i][f], part) + lift
			var mid: Vector3 = rings[i][0]
			s.trim.quad(a, b, c, d, FOE, Vector3(mid.x, mid.y, -9.0 if f == 1 else 9.0))
	# One cut down the ridge of the face, dying out towards the tip.
	var path := []
	var outs := []
	for i in range(1, 8):
		var r: Array = rings[i]
		path.append((r[0] as Vector3) + Vector3(-float(r[3]) * 0.18, 0.0, float(r[4]) + 0.016))
		outs.append(Vector3.BACK)
	Knife.sliver(s.trim, path, outs, 0.10, BONE, 0.004)
	return s


## The Seven Seals' pillar (beta 4): a spike of the Archangel's light as tall as three men,
## point down, driven into each seal as it strikes. Black, lit from within down its near
## half, two black bands round it, and a black seal on its head with a bone cross. Flat to
## the page (X right, Y up, Z out); its point is the origin.
static func pillar() -> Cut:
	var s := Cut.new()
	s.throws = false
	var left := []
	var right := []
	var n := 10
	for i in n + 1:
		var t := i / float(n)
		var y := 7.2 * t
		var w := 0.85 * sin(PI * minf(1.0, 0.05 + t * 3.2) * 0.5) * (1.0 - 0.22 * t)
		left.append(Vector2(-w, y))
		right.append(Vector2(w, y))
	for i in n:
		var mid := Vector3(0.0, 7.2 * (i + 0.5) / float(n), 0.0)
		for f: float in [-1.0, 1.0]:
			s.dark.quad(Vector3(left[i].x, left[i].y, 0.12 * f), Vector3(left[i + 1].x, left[i + 1].y, 0.12 * f), Vector3(right[i + 1].x, right[i + 1].y, 0.12 * f), Vector3(right[i].x, right[i].y, 0.12 * f), INK, mid - Vector3(0, 0, 9.0 * f))
		s.dark.quad(Vector3(left[i].x, left[i].y, 0.12), Vector3(left[i + 1].x, left[i + 1].y, 0.12), Vector3(left[i + 1].x, left[i + 1].y, -0.12), Vector3(left[i].x, left[i].y, -0.12), INK, mid)
		s.dark.quad(Vector3(right[i].x, right[i].y, 0.12), Vector3(right[i + 1].x, right[i + 1].y, 0.12), Vector3(right[i + 1].x, right[i + 1].y, -0.12), Vector3(right[i].x, right[i].y, -0.12), INK, mid)
		# Its light: one plane down all but its far edge, inside the black, torn at the top
		# into two rays that die in the black under the seal.
		if i >= n - 1:
			continue
		var a: Vector2 = left[i].lerp(right[i], 0.14)
		var b: Vector2 = left[i + 1].lerp(right[i + 1], 0.14 if i < n - 2 else 0.30)
		var c: Vector2 = left[i + 1].lerp(right[i + 1], (0.70 + (0.06 if i % 2 else -0.04)) if i < n - 2 else 0.40)
		var d: Vector2 = left[i].lerp(right[i], 0.70 + (0.06 if (i + 1) % 2 else -0.04))
		s.trim.quad(Vector3(a.x, a.y, 0.14), Vector3(b.x, b.y, 0.14), Vector3(c.x, c.y, 0.14), Vector3(d.x, d.y, 0.14), BONE, mid - Vector3(0, 0, 9))
	# Two black bands bound round it, and the shadow down its far side.
	for y: float in [2.3, 4.8]:
		Knife.nick(s.trim, Vector3(-0.9, y - 0.08, 0.16), Vector3(0.9, y + 0.10, 0.16), Vector3.BACK, 0.16, INK)
	Knife.nick(s.trim, Vector3(0.10, 0.8, 0.16), Vector3(0.22, 6.0, 0.16), Vector3.BACK, 0.10, INK)
	# The seal on its head: a black disc, lit across its near half, and a cross cut in it.
	var head := Vector3(0.0, 7.75, 0.0)
	var ring := []
	for k in 14:
		var a := TAU * k / 14.0
		ring.append(Vector2(head.x, head.y) + Vector2(cos(a), sin(a)) * (1.10 + 0.08 * float(k % 2)))
	for k in 14:
		var p: Vector2 = ring[k]
		var q: Vector2 = ring[(k + 1) % 14]
		for f: float in [-1.0, 1.0]:
			s.dark.tri(head + Vector3(0, 0, 0.12 * f), Vector3(p.x, p.y, 0.10 * f), Vector3(q.x, q.y, 0.10 * f), INK, head - Vector3(0, 0, 9.0 * f))
	for k in 7:
		var p: Vector2 = Vector2(head.x, head.y) + (ring[k + 4] - Vector2(head.x, head.y)) * 0.78
		var q: Vector2 = Vector2(head.x, head.y) + (ring[k + 5] - Vector2(head.x, head.y)) * 0.78
		s.trim.tri(head + Vector3(-0.06, -0.04, 0.14), Vector3(p.x, p.y, 0.14), Vector3(q.x, q.y, 0.14), BONE, head - Vector3(0, 0, 9.0))
	Knife.nick(s.trim, head + Vector3(0.0, -0.80, 0.17), head + Vector3(0.0, 0.80, 0.17), Vector3.BACK, 0.20, INK)
	Knife.nick(s.trim, head + Vector3(-0.66, 0.14, 0.17), head + Vector3(0.66, 0.14, 0.17), Vector3.BACK, 0.20, INK)
	return s

static func list() -> Dictionary:
	var sets := {"shrine0": shrine(0.0), "shrine1": shrine(0.5), "shrine2": shrine(1.0), "shrine_ward": shrine(0.0, true), "shrine_exhausted": shrine(0.8, false, true), "bell": bell(), "bell_spent": bell(false, true), "bell_split": bell(true), "cart": cart(), "wheel": wheel(),
		"relic": relic(false), "relic_lit": relic(true), "link": link(), "rope": bar(LINEN), "pole": bar(DARK), "shard": shard(), "spear": spear(), "feather": preload("res://scripts/modes/endless/church/seraph.gd").feather(8), "quill": quill(), "seal_pillar": pillar()}
	for k in 4:
		sets["puff%d" % k] = puff(k)
	var staff := Cut.new()
	People.cross_staff(staff, Vector3.ZERO, Vector3(0, 2.7, 0))
	sets["staff"] = staff
	return sets


const SLOTS := {"relic": 5, "relic_lit": 5, "link": 90, "rope": 24, "shard": 60, "spear": 60, "feather": 110, "quill": 330, "wheel": 8, "puff0": 60, "puff1": 60, "puff2": 60, "puff3": 60, "pole": 48, "staff": 80, "shrine0": 2, "shrine1": 2, "shrine2": 2, "shrine_ward": 2, "shrine_exhausted": 2, "bell": 2, "bell_spent": 2, "bell_split": 2, "cart": 2, "seal_pillar": 7}
