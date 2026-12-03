extends RefCounted
## What the Church carries: the shrine, the bell and its cart, and the small
## things that fly off them. Cut as people.gd cuts its people.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Cut := People.Set
const INK := People.INK
const BONE := People.BONE
const WHITE := People.WHITE
const FOE := People.FOE
const LIT := People.LIT
const GREY := People.GREY
const LINEN := People.LINEN
const DARK := People.DARK


# ------------------------------------------------------------------ the shrine
## A house of bones two men tall on two poles: gabled, pinnacled, a casket with
## doors that open on bare light. `open` 0..1. Its poles run along Z.
static func shrine(open: float) -> Cut:
	var s := Cut.new()
	for f: float in [-1.0, 1.0]:
		s.dark.tube([Vector3(f * 0.82, 0, -2.75), Vector3(f * 0.82, 0, 2.75)], [0.085, 0.085], DARK, 6)
		for z: float in [-2.75, 2.75]:
			s.pale.gem(Vector3(f * 0.82, 0, z), Vector3(0, 0, signf(z)), 0.13, BONE)
	# The bier with its fringed cloth.
	s.dark.box(Vector3(0, 0.08, 0), Vector3(1.95, 0.22, 2.5), Basis.IDENTITY, INK)
	for f: float in [-1.0, 1.0]:
		for k in 9:
			var z := -1.2 + 0.3 * k
			s.pale.tri(Vector3(f * 1.0, 0.0, z - 0.13), Vector3(f * 1.0, 0.0, z + 0.13), Vector3(f * 1.06, -0.38, z), BONE if k % 2 else FOE, Vector3.ZERO)
		for k in 7:
			var x := -0.84 + 0.28 * k
			s.pale.tri(Vector3(x - 0.12, 0.0, f * 1.27), Vector3(x + 0.12, 0.0, f * 1.27), Vector3(x, -0.38, f * 1.33), BONE if k % 2 else FOE, Vector3.ZERO)
	# The casket, its corners buttressed and pinnacled.
	s.dark.box(Vector3(0, 0.86, 0), Vector3(1.5, 1.4, 2.0), Basis.IDENTITY, INK)
	for x: float in [-0.78, 0.78]:
		for z: float in [-1.02, 1.02]:
			s.pale.box(Vector3(x, 0.86, z), Vector3(0.20, 1.5, 0.20), Basis.IDENTITY, BONE)
			s.pale.tube([Vector3(x, 1.6, z), Vector3(x, 1.75, z), Vector3(x, 1.8, z), Vector3(x, 2.45, z)], [0.10, 0.16, 0.10, 0.01], BONE, 5)
			s.pale.gem(Vector3(x, 2.5, z), Vector3.BACK, 0.07, LIT)
	# The roof, in scales.
	var ridge := 2.45
	for f: float in [-1.0, 1.0]:
		s.dark.quad(Vector3(f * 0.98, 1.46, -1.16), Vector3(0, ridge, -1.16), Vector3(0, ridge, 1.16), Vector3(f * 0.98, 1.46, 1.16), INK, Vector3(0, 0.5, 0))
		var out := Vector3(f * 0.92, 0.9, 0).normalized()
		for row in 4:
			for k in 7:
				var z := -0.98 + 0.31 * k + (0.155 if row % 2 else 0.0)
				var u := (row + 0.25) / 4.2
				var low := Vector3(f * lerpf(0.98, 0.0, u), lerpf(1.46, ridge, u), z) + out * 0.03
				var high := Vector3(f * lerpf(0.98, 0.0, u + 0.16), lerpf(1.46, ridge, u + 0.16), z) + out * 0.03
				s.pale.tri(low, high - Vector3(0, 0, 0.11), high + Vector3(0, 0, 0.11), BONE if (row + k) % 2 else FOE, Vector3(0, 0.5, 0))
	s.pale.tube([Vector3(0, ridge + 0.02, -1.2), Vector3(0, ridge + 0.02, 1.2)], [0.07, 0.07], BONE, 5)
	for f: float in [-1.0, 1.0]:
		# The gable ends: a rose window.
		s.dark.tri(Vector3(-0.86, 1.5, f * 1.06), Vector3(0.86, 1.5, f * 1.06), Vector3(0, ridge, f * 1.06), INK, Vector3.ZERO)
		var c := Vector3(0, 1.80, f * 1.1)
		for k in 8:
			var a := TAU * k / 8
			s.pale.tri(c + Vector3(cos(a - 0.3), sin(a - 0.3), 0) * 0.07, c + Vector3(cos(a), sin(a), 0) * 0.28, c + Vector3(cos(a + 0.3), sin(a + 0.3), 0) * 0.07, LIT if k % 2 else WHITE, Vector3.ZERO)
	# The spire over the middle, with the cross.
	s.dark.tube([Vector3(0, ridge - 0.2, 0), Vector3(0, ridge + 0.35, 0), Vector3(0, ridge + 0.4, 0), Vector3(0, ridge + 1.5, 0)], [0.30, 0.26, 0.34, 0.02], INK, 8)
	for k in 8:
		var a := TAU * k / 8
		var out := Vector3(cos(a), 0, sin(a))
		var w := Vector3(-sin(a), 0, cos(a)) * 0.06
		s.pale.tri(Vector3(0, ridge + 0.45, 0) + out * 0.36 - w, Vector3(0, ridge + 0.45, 0) + out * 0.36 + w, Vector3(0, ridge + 1.25, 0) + out * 0.11, BONE, Vector3(0, ridge, 0))
	s.pale.box(Vector3(0, ridge + 1.75, 0), Vector3(0.12, 0.74, 0.12), Basis.IDENTITY, WHITE)
	s.pale.box(Vector3(0, ridge + 1.86, 0), Vector3(0.52, 0.13, 0.12), Basis.IDENTITY, WHITE)
	# Four doors; behind them it burns.
	for side in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * side)
		var half := 0.5 if side % 2 == 0 else 0.68
		var deep := 1.03 if side % 2 == 0 else 0.78
		var arch := []
		for k in 9:
			var a := PI * k / 8
			arch.append(Vector3(cos(a) * half, 1.02 + sin(a) * 0.38, deep))
		arch.append(Vector3(-half, 0.22, deep))
		arch.append(Vector3(half, 0.22, deep))
		var c := Vector3(0, 0.8, deep)
		for k in arch.size():
			s.pale.tri(turn * c, turn * arch[k], turn * arch[(k + 1) % arch.size()], WHITE if open > 0.0 else BONE, Vector3.ZERO)
		if open > 0.0:
			_skull(s, turn * (c + Vector3(0, 0.12, 0.04)), turn * Vector3.BACK, 0.32)
			for k in 10:
				var a := TAU * k / 10
				var d := Vector3(cos(a), sin(a) * 0.9, 0)
				var w := Vector3(-sin(a), cos(a), 0) * 0.05
				s.pale.tri(turn * (c + d * 0.30 - w + Vector3(0, 0.1, 0.02)), turn * (c + d * 0.30 + w + Vector3(0, 0.1, 0.02)), turn * (c + d * 0.55 + Vector3(0, 0.1, 0.02)), LIT, Vector3.ZERO)
		else:
			for k in 4:
				var x := lerpf(-half * 0.75, half * 0.75, k / 3.0)
				s.dark.quad(turn * Vector3(x - 0.06, 0.3, deep + 0.03), turn * Vector3(x + 0.06, 0.3, deep + 0.03), turn * Vector3(x + 0.05, 1.12, deep + 0.03), turn * Vector3(x - 0.05, 1.12, deep + 0.03), INK, Vector3.ZERO)
		if open > 0.0:
			for f: float in [-1.0, 1.0]:
				# A door leaf.
				var hinge := Vector3(f * half, 0.22, deep + 0.04)
				var leaf := Vector3(-f * half, 0, 0).rotated(Vector3.UP, f * open * 2.0)
				var high := Vector3(0, 0.92, 0)
				s.dark.quad(turn * hinge, turn * (hinge + leaf), turn * (hinge + leaf + high * 1.25), turn * (hinge + high), INK, turn * (hinge + Vector3(0, 0, -2)))
				s.pale.tri(turn * (hinge + leaf * 0.25 + high * 0.25 + Vector3(0, 0, 0.03)), turn * (hinge + leaf * 0.8 + high * 0.3 + Vector3(0, 0, 0.03)), turn * (hinge + leaf * 0.5 + high + Vector3(0, 0, 0.03)), BONE, turn * (hinge + Vector3(0, 0, -2)))
	return s


static func _skull(s: Cut, at: Vector3, out: Vector3, r: float) -> void:
	var side := Vector3.UP.cross(out).normalized()
	s.pale.tube([at + Vector3(0, r * 0.9, 0), at + Vector3(0, r * 0.4, 0), at - Vector3(0, r * 0.3, 0), at - Vector3(0, r * 0.9, 0)], [r * 0.4, r * 0.95, r * 0.75, r * 0.42], LINEN, 8)
	for f: float in [-1.0, 1.0]:
		s.dark.gem(at + side * f * r * 0.36 + out * r * 0.8, out, r * 0.27, INK)
	s.dark.gem(at - Vector3(0, r * 0.4, 0) + out * r * 0.72, out, r * 0.12, INK)


# ------------------------------------------------------------------ the bell
## The bell of Saint Roch: a waist band of cut letters, a plague cross, a heavy
## lip. Hung from its crown at the origin.
static func bell(split := false) -> Cut:
	var s := Cut.new()
	var profile := [[-0.25, 0.22], [-0.42, 0.62], [-0.75, 0.80], [-1.25, 0.92], [-1.75, 1.08], [-2.1, 1.36], [-2.25, 1.56], [-2.42, 1.58]]
	var rings := []
	for row: Array in profile:
		var ring := []
		for k in 20:
			var a := TAU * k / 20
			ring.append(Vector3(cos(a) * row[1], row[0], sin(a) * row[1]))
		rings.append(ring)
	for i in rings.size() - 1:
		for k in 20:
			var n := (k + 1) % 20
			s.dark.quad(rings[i][k], rings[i + 1][k], rings[i + 1][n], rings[i][n], BONE if k == 8 and i < 6 else FOE if i == 6 or k in [6, 7] else INK, Vector3(0, profile[i][0], 0))
	for h: Array in [[-0.80, 0.83], [-1.72, 1.09], [-2.12, 1.39]]:
		s.pale.tube(People._ring(Vector3(0, h[0], 0), h[1], 20), People._same(0.05, 21), LIT if h[0] > -1.0 else BONE, 4)
	for k in 20:
		# The letters round its waist are only notches: it speaks otherwise.
		if k % 5 == 4:
			continue
		var a := TAU * k / 20 + 0.1
		var out := Vector3(cos(a), 0, sin(a))
		var w := Vector3(-sin(a), 0, cos(a)) * (0.06 + 0.04 * (k % 3))
		s.pale.quad(out * 1.03 + Vector3(0, -1.38, 0) - w, out * 1.03 + Vector3(0, -1.38, 0) + w, out * 1.08 + Vector3(0, -1.6, 0) + w, out * 1.08 + Vector3(0, -1.6, 0) - w, BONE, Vector3(0, -1.4, 0))
	for side in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * side + PI * 0.25)
		s.pale.quad(turn * Vector3(-0.07, -0.88, 0.89), turn * Vector3(0.07, -0.88, 0.89), turn * Vector3(0.07, -1.30, 0.99), turn * Vector3(-0.07, -1.30, 0.99), LIT, Vector3(0, -1, 0))
		s.pale.quad(turn * Vector3(-0.22, -0.98, 0.91), turn * Vector3(0.22, -0.98, 0.91), turn * Vector3(0.22, -1.1, 0.95), turn * Vector3(-0.22, -1.1, 0.95), LIT, Vector3(0, -1, 0))
	s.dark.tube([Vector3(0, 0.12, 0), Vector3(0, -0.3, 0)], [0.16, 0.2], INK, 6)
	if split:
		var last := Vector3(0.1, -0.6, 0.86)
		for k in 6:
			var t := (k + 1) / 6.0
			var next := Vector3(0.1 + (0.22 if k % 2 else -0.12) * (0.5 + t), -0.6 - 1.8 * t, lerpf(0.88, 1.68, t * t))
			s.pale.quad(last - Vector3(0.07, 0, -0.04), last + Vector3(0.07, 0, 0.04), next + Vector3(0.14, 0, 0.04), next - Vector3(0.14, 0, -0.04), WHITE, Vector3(0, -1.5, 0))
			last = next
	else:
		s.pale.tube([Vector3(0, -2.0, 0), Vector3(0, -2.5, 0), Vector3(0, -2.72, 0)], [0.10, 0.34, 0.05], BONE, 7)
	return s


## Its cart: a bed on four wheels, two trestles and the beam. The bell hangs at
## BELL_AT; the wheels and the bell are placed apart from it. It rolls to +Z.
const BELL_AT := Vector3(0, 4.55, 0.2)
const WHEELS := [Vector3(1.55, 0.78, 1.5), Vector3(-1.55, 0.78, 1.5), Vector3(1.55, 0.78, -1.5), Vector3(-1.55, 0.78, -1.5)]
const TEAM_AT := 4.2


static func cart() -> Cut:
	var s := Cut.new()
	for f: float in [-1.0, 1.0]:
		_timber(s, Vector3(f * 1.15, 0.95, -2.3), Vector3(f * 1.15, 0.95, 2.4), 0.30)
		_timber(s, Vector3(f * 1.85, 0.95, -1.0), Vector3(f * 1.55, 4.6, 0.2), 0.28)
		_timber(s, Vector3(f * 1.85, 0.95, 1.4), Vector3(f * 1.55, 4.6, 0.2), 0.28)
		_timber(s, Vector3(f * 1.7, 2.6, -0.4), Vector3(f * 1.7, 2.6, 0.8), 0.2)
		s.pale.box(Vector3(f * 1.55, 4.6, 0.2), Vector3(0.4, 0.14, 0.5), Basis.IDENTITY, BONE)
		for z: float in [1.5, -1.5]:
			s.dark.tube([Vector3(f * 1.8, 0.78, z), Vector3(f * 1.0, 0.78, z)], [0.1, 0.1], INK, 6)
	for k in 8:
		var z := -2.2 + 0.6 * k
		s.dark.box(Vector3(0, 1.14, z), Vector3(2.7, 0.10, 0.5), Basis.IDENTITY, DARK if k % 2 else INK)
		s.pale.box(Vector3(0.2 * (k % 3) - 0.2, 1.2, z + 0.2), Vector3(1.6, 0.03, 0.04), Basis.IDENTITY, LINEN)
	_timber(s, Vector3(-1.9, 4.75, 0.2), Vector3(1.9, 4.75, 0.2), 0.34)
	# A little roof with a cross over the beam.
	for f: float in [-1.0, 1.0]:
		s.dark.quad(Vector3(-2.0, 4.96, 0.2 + f * 0.42), Vector3(2.0, 4.96, 0.2 + f * 0.42), Vector3(1.7, 5.5, 0.2), Vector3(-1.7, 5.5, 0.2), INK, Vector3(0, 4.4, 0.2))
		for k in 9:
			var x := -1.7 + 0.425 * k
			s.pale.tri(Vector3(x - 0.14, 5.03, 0.2 + f * 0.41), Vector3(x + 0.14, 5.03, 0.2 + f * 0.41), Vector3(x * 0.9, 5.42, 0.2 + f * 0.2), BONE if k % 2 else FOE, Vector3(0, 4.4, 0.2))
	s.pale.box(Vector3(0, 5.95, 0.2), Vector3(0.14, 0.95, 0.14), Basis.IDENTITY, WHITE)
	s.pale.box(Vector3(0, 6.10, 0.2), Vector3(0.68, 0.15, 0.14), Basis.IDENTITY, WHITE)
	# The shafts they draw it by.
	for f: float in [-1.0, 1.0]:
		_timber(s, Vector3(f * 0.55, 0.95, 2.3), Vector3(f * 0.45, 1.05, TEAM_AT), 0.16)
		for z: float in [-2.2, 2.3]:
			s.pale.tube([Vector3(f * 1.3, 1.2, z), Vector3(f * 1.3, 1.9, z)], [0.09, 0.08], WHITE, 6)
			s.pale.tube([Vector3(f * 1.3, 1.9, z), Vector3(f * 1.3, 2.04, z), Vector3(f * 1.3, 2.3, z)], [0.03, 0.09, 0.005], LIT, 6)
	_timber(s, Vector3(-1.5, 1.05, TEAM_AT), Vector3(1.5, 1.05, TEAM_AT), 0.16)
	return s


static func wheel() -> Cut:
	var s := Cut.new()
	for k in 18:
		var a := TAU * k / 18
		var b := TAU * (k + 1) / 18
		for x: float in [-0.10, 0.10]:
			s.dark.quad(Vector3(x, sin(a) * 0.78, cos(a) * 0.78), Vector3(x, sin(b) * 0.78, cos(b) * 0.78), Vector3(x, sin(b) * 0.58, cos(b) * 0.58), Vector3(x, sin(a) * 0.58, cos(a) * 0.58), INK, Vector3(-x * 5.0, 0, 0))
		s.dark.quad(Vector3(-0.1, sin(a) * 0.78, cos(a) * 0.78), Vector3(-0.1, sin(b) * 0.78, cos(b) * 0.78), Vector3(0.1, sin(b) * 0.78, cos(b) * 0.78), Vector3(0.1, sin(a) * 0.78, cos(a) * 0.78), DARK, Vector3.ZERO)
	for k in 8:
		var a := TAU * k / 8
		s.dark.tube([Vector3.ZERO, Vector3(0, sin(a), cos(a)) * 0.62], [0.06, 0.05], INK, 4)
		s.pale.gem(Vector3(0.11, sin(a) * 0.68, cos(a) * 0.68), Vector3.RIGHT, 0.06, BONE)
	for f: float in [-1.0, 1.0]:
		s.pale.gem(Vector3(f * 0.14, 0, 0), Vector3(f, 0, 0), 0.17, BONE)
	return s


static func _timber(s: Cut, from: Vector3, to: Vector3, wide: float) -> void:
	var along := to - from
	var up := Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.BACK
	var turn := Basis.looking_at(along, up)
	s.dark.box((from + to) * 0.5, Vector3(wide, wide, along.length()), turn, INK)
	var n := maxi(2, int(along.length() / 0.5))
	for k in n:
		var at := from.lerp(to, (k + 0.5) / n) + turn.y * (wide * 0.51) + turn.x * wide * (0.18 if k % 2 else -0.15)
		s.pale.tri(at - turn.x * wide * 0.14, at + turn.x * wide * 0.14, at + turn.z * 0.32, LINEN, at - turn.y)


# ------------------------------------------------------------------ small things
static func link() -> Cut:
	var s := Cut.new()
	var path := []
	for k in 9:
		var a := TAU * k / 8
		path.append(Vector3(cos(a) * 0.17, 0, sin(a) * 0.30))
	s.pale.tube(path, People._same(0.075, 9), BONE, 5)
	return s


## Unit long, unit thick.
static func bar(ink: Color) -> Cut:
	var s := Cut.new()
	(s.dark if ink == DARK else s.pale).tube([Vector3(0, 0, -0.5), Vector3(0, 0, 0.5)], [0.5, 0.5], ink, 5)
	return s


## A cut puff of incense, or of dust off a fallen bell.
static func puff(n: int) -> Cut:
	var s := Cut.new()
	var ring := []
	for k in 14:
		var a := TAU * k / 14
		var lobe := 0.36 + 0.14 * absf(sin(a * 2.5 + n))
		ring.append(Vector3(cos(a) * lobe, 0.0, -sin(a) * lobe))
	for k in 14:
		s.pale.tri(Vector3.ZERO, ring[k], ring[(k + 1) % 14], WHITE if n < 2 else BONE, Vector3(0, -1, 0))
	for k in 3:
		var a := 0.7 + k * 1.9 + n
		s.dark.tri(Vector3(cos(a) * 0.12, 0.02, -sin(a) * 0.12), Vector3(cos(a + 0.5) * 0.3, 0.02, -sin(a + 0.5) * 0.3), Vector3(cos(a + 0.9) * 0.2, 0.02, -sin(a + 0.9) * 0.2), FOE, Vector3(0, -1, 0))
	return s


## A shard of what was whole: stone, wood or bronze.
static func shard() -> Cut:
	var s := Cut.new()
	s.dark.tube([Vector3(0, 0, -0.5), Vector3(0.1, 0.05, 0.0), Vector3(0, 0, 0.55)], [0.04, 0.26, 0.02], INK, 4)
	s.pale.tri(Vector3(-0.1, 0.2, -0.1), Vector3(0.14, 0.24, 0.0), Vector3(0.0, 0.2, 0.3), BONE, Vector3(0, -1, 0))
	return s


## A spear of light: what breaks out of holy things when they break.
static func spear() -> Cut:
	var s := Cut.new()
	s.pale.tri(Vector3(-0.10, 0, 0), Vector3(0.10, 0, 0), Vector3(0, 0, 1.0), WHITE, Vector3(0, -1, 0))
	s.pale.tri(Vector3(-0.03, 0.02, 0.05), Vector3(0.03, 0.02, 0.05), Vector3(0, 0.02, 0.7), LIT, Vector3(0, -1, 0))
	return s


static func list() -> Dictionary:
	var sets := {"shrine0": shrine(0.0), "shrine1": shrine(0.5), "shrine2": shrine(1.0), "bell": bell(), "bell_split": bell(true), "cart": cart(), "wheel": wheel(),
		"link": link(), "rope": bar(LINEN), "pole": bar(DARK), "shard": shard(), "spear": spear(), "feather": preload("res://scripts/modes/endless/church/seraph.gd").feather(1)}
	for k in 4:
		sets["puff%d" % k] = puff(k)
	var staff := Cut.new()
	People.cross_staff(staff, Vector3.ZERO, Vector3(0, 2.7, 0))
	sets["staff"] = staff
	return sets


const SLOTS := {"link": 90, "rope": 24, "shard": 60, "spear": 60, "feather": 110, "wheel": 8, "puff0": 60, "puff1": 60, "puff2": 60, "puff3": 60, "pole": 8, "shrine0": 2, "shrine1": 2, "shrine2": 2, "bell": 2, "bell_split": 2, "cart": 2}
