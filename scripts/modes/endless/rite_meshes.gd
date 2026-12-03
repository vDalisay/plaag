extends RefCounted
## What stands in the yards of a run, each cut as one black block inside a bone
## rim: a Landmark for each family, the Rat Altar, the Plague Bonfire and its fire.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Block := Shrouds.Block
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Enemy := preload("res://scripts/style/enemy_ink.gd")
const BONE := Color("f4e6c3")
const LINEN := Color("d9c69c")
const GREY := Color("6b6157")
const COAL := Color("2a231e")
const INK := Color("191512")
const RED := Color(0.80, 0.11, 0.07)
const YELLOW := Color(0.92, 0.68, 0.16)
const FAMILIES := ["Brood", "Carrion", "Contagion", "Frenzy", "Glutton"]


static func bind(figures: Node, dark: Block, pale: Block, red: Block, width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	dark.commit(mesh, figures.ink(Color.WHITE, BONE, width))
	if pale:
		pale.commit(mesh, figures.ink(Color.WHITE, INK, width * 0.5))
	if red:
		red.commit(mesh, figures.flat(Color.WHITE))
	return mesh


## Torn rings heaped on each other.
static func _heap(b: Block, at: Vector3, rows: Array, ink: Color, sides: int, rng: RandomNumberGenerator, ragged := 0.16) -> void:
	var last: Array[Vector3] = []
	for i in rows.size():
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * (k + 0.5 * (i % 2)) / sides
			var r: float = rows[i][0] * (1.0 + rng.randf_range(-ragged, ragged))
			ring.append(at + Vector3(cos(a) * r, maxf(0.0, rows[i][1] + rng.randf_range(-0.1, 0.1) * float(i > 0)), sin(a) * r * 0.86))
		for k in (sides if i else 0):
			b.quad(last[k], ring[k], ring[(k + 1) % sides], last[(k + 1) % sides], ink if (k + i) % 4 else COAL, at)
		last = ring
	var top := Vector3.ZERO
	for p in last:
		top += p / sides
	for k in sides:
		b.tri(last[k], last[(k + 1) % sides], top + Vector3.UP * 0.12, ink, at)


## A flat disc tipped towards the page.
static func _disc(b: Block, at: Vector3, out: Vector3, r: float, ink: Color, sides := 9, squash := 1.0) -> void:
	var side := out.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	var up := side.cross(out).normalized()
	for k in sides:
		var a := TAU * k / sides
		var c := TAU * (k + 1) / sides
		b.tri(at, at + side * cos(a) * r + up * sin(a) * r * squash, at + side * cos(c) * r + up * sin(c) * r * squash, ink, at - out)


static func _skull(pale: Block, dark: Block, at: Vector3, yaw: float, s: float) -> void:
	var turn := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.42)
	var ring: Array = [[-0.30, 0.10], [-0.16, 0.22], [0.04, 0.42], [0.26, 0.46], [0.46, 0.34], [0.56, 0.10]]
	var path := []
	var wide := []
	for r: Array in ring:
		path.append(at + turn * Vector3(0, (r[0] + 0.3) * s, 0))
		wide.append(r[1] * s)
	pale.tube(path, wide, BONE, 7)
	_disc(pale, path[-1], turn * Vector3.UP, 0.12 * s, BONE, 7)
	for e: float in [-1.0, 1.0]:
		_disc(dark, at + turn * Vector3(e * 0.19, 0.52, 0.43) * s, turn * Vector3(e * 0.2, 0, 1).normalized(), 0.14 * s, INK, 6)
	dark.tri(at + turn * Vector3(0, 0.40, 0.42) * s, at + turn * Vector3(-0.07, 0.28, 0.40) * s, at + turn * Vector3(0.07, 0.28, 0.40) * s, INK, at)
	for k in 4:
		dark.box(at + turn * Vector3((k - 1.5) * 0.10, 0.10, 0.22) * s, Vector3(0.03, 0.16, 0.05) * s, turn, INK)


static func _timber(b: Block, from: Vector3, to: Vector3, wide: float, ink := COAL) -> void:
	var along := to - from
	b.box((from + to) * 0.5, Vector3(wide, wide, along.length()), Basis.looking_at(along, Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.BACK), ink)


static func landmark(figures: Node, family: String) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(family)
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	match family:
		"Brood":
			# A warren: three mouths, and something in each.
			_heap(dark, Vector3.ZERO, [[2.1, 0.0], [1.95, 0.5], [1.6, 1.1], [1.05, 1.7], [0.5, 2.1]], INK, 13, rng)
			for m: Array in [[0.0, 0.9, 0.62], [-0.85, 1.25, 0.42], [0.95, 0.78, 0.46]]:
				var out := Vector3(m[0] * 0.5, 0.62, 1.0).normalized()
				var at := Vector3(m[0] * 1.15, m[1], 1.42 - m[1] * 0.42) + out * 0.32
				_disc(pale, at, out, m[2] * 1.3, LINEN, 10, 0.9)
				_disc(dark, at + out * 0.03, out, m[2], INK, 10, 0.9)
				Shrouds._snout(pale, at + out * 0.06, (out + Vector3(0.1, -0.1, 0)).normalized(), 0.34 * m[2] / 0.5)
			# One lifted cellar leaf breaks the mound's outline. Misaligned planks
			# lead the eye down to the black mouth, where two pups look back.
			for k in 4:
				var x := -1.65 + k * 0.40
				var toe := Vector3(x, 0.38, 1.48)
				var head := Vector3(x - 0.30, 2.18 - k * 0.08, -0.75)
				var along := head - toe
				dark.box((toe + head) * 0.5, Vector3(0.38, 0.16, along.length()), Basis.looking_at(along), COAL if k % 2 else GREY)
			_timber(pale, Vector3(-1.83, 1.82, -0.38), Vector3(-0.25, 1.65, -0.38), 0.14, LINEN)
			var mouth := Vector3(0.50, 0.85, 1.53)
			var face := Vector3(0, 0.77, 0.72).normalized()
			_disc(pale, mouth, face, 0.94, LINEN, 11, 0.74)
			_disc(dark, mouth + face * 0.04, face, 0.80, INK, 11, 0.78)
			for pup: float in [-0.29, 0.31]:
				var snout := mouth + Vector3(pup, 0.02, 0.14) + face * 0.09
				Shrouds._snout(pale, snout, (face + Vector3(pup * 0.45, -0.15, 0)).normalized(), 0.31)
				for eye: float in [-0.085, 0.085]:
					_disc(red, snout + Vector3(eye, 0.14, 0.18), face, 0.05, RED, 5)
			for k in 9:
				var a := rng.randf() * TAU
				var foot := Vector3(cos(a) * 1.67, 0.48, sin(a) * 1.53)
				var tip := foot + Vector3(-0.18, rng.randf_range(0.38, 0.64), 0.36)
				pale.tri(foot - Vector3(0.08, 0, 0), foot + Vector3(0.08, 0, 0), tip, LINEN, foot - Vector3.BACK)
		"Carrion":
			# The charnel heap, with the crosses that were to keep it down.
			_heap(dark, Vector3.ZERO, [[2.2, 0.0], [2.0, 0.35], [1.5, 0.8], [0.9, 1.1]], INK, 12, rng)
			for s: Array in [[-1.2, 0.18, 1.15, 0.3], [0.0, 0.3, 1.35, 0.0], [1.25, 0.2, 1.1, -0.35], [-0.65, 0.75, 0.72, 0.2], [0.65, 0.8, 0.7, -0.2], [0.0, 1.25, 0.3, 0.0]]:
				_skull(pale, dark, Vector3(s[0], s[1], s[2]), s[3], 1.0)
			for c: Array in [[-1.5, -0.6, 2.5, 0.22], [1.45, -0.5, 2.2, -0.28], [0.1, -0.9, 3.3, -0.05]]:
				var foot := Vector3(c[0], 0.1, c[1])
				var head := foot + Vector3(sin(c[3]) * c[2], c[2], 0)
				_timber(dark, foot, head, 0.26)
				var arm := foot.lerp(head, 0.74)
				_timber(dark, arm - Vector3(0.62, -0.62 * sin(c[3]), 0), arm + Vector3(0.62, -0.62 * sin(c[3]), 0), 0.24)
		"Contagion":
			# A pest well: what comes over its lip has sores.
			for k in 11:
				var a := TAU * k / 11
				var h := 1.0 + 0.14 * (k * 7 % 3)
				dark.box(Vector3(cos(a) * 1.65, h * 0.5, sin(a) * 1.45), Vector3(0.86, h, 0.5), Basis(Vector3.UP, -a + PI / 2), INK if k % 3 else COAL)
				pale.box(Vector3(cos(a) * 1.65, h + 0.02, sin(a) * 1.45), Vector3(0.62, 0.05, 0.28), Basis(Vector3.UP, -a + PI / 2), GREY)
			_disc(dark, Vector3(0, 0.85, 0), Vector3(0, 1, 0.001), 1.5, INK, 14)
			for k in 4:
				var x := -1.2 + k * 0.8
				dark.tube([Vector3(x, 1.0, 1.15), Vector3(x * 1.06, 0.9, 1.75), Vector3(x * 1.1, 0.25, 2.0), Vector3(x * 1.15, 0.05, 2.5)], [0.28, 0.24, 0.20, 0.30], INK, 6)
			for g: Array in [[0.0, 1.15, 0.1, 0.62], [-0.8, 1.0, 0.3, 0.42], [0.75, 1.05, -0.1, 0.48], [-0.2, 1.05, -0.8, 0.40], [1.25, 0.15, 2.2, 0.26], [-1.3, 0.18, 2.2, 0.30]]:
				_heap(dark, Vector3(g[0], g[1] - 0.2, g[2]), [[g[3], 0.0], [g[3] * 1.05, g[3] * 0.5], [g[3] * 0.6, g[3] * 0.95]], INK, 8, rng, 0.05)
				_disc(pale, Vector3(g[0], g[1] - 0.16 + g[3] * 0.95, g[2] + 0.06), Vector3(0, 0.9, 0.4).normalized(), g[3] * 0.42, BONE, 7)
				_disc(red, Vector3(g[0], g[1] - 0.10 + g[3] * 0.98, g[2] + 0.10), Vector3(0, 0.9, 0.4).normalized(), g[3] * 0.22, RED, 6)
			for s: float in [-1.0, 1.0]:
				_timber(dark, Vector3(s * 1.55, 0.2, -0.5), Vector3(s * 1.35, 3.1, -0.5), 0.26)
			_timber(dark, Vector3(-1.7, 3.0, -0.5), Vector3(1.7, 3.0, -0.5), 0.28)
		"Frenzy":
			# Two incisors as tall as a door, set in a butcher's block they have gnawed.
			dark.box(Vector3(0, 0.45, 0), Vector3(3.2, 0.9, 1.9), Basis.IDENTITY, INK)
			for k in 6:
				var x := -1.4 + k * 0.56
				pale.tri(Vector3(x, 0.92, 0.97), Vector3(x + 0.36, 0.92, 0.97), Vector3(x + 0.2, 0.2 + 0.2 * (k % 2), 0.99), LINEN, Vector3(x, 0.5, 0))
			for s: float in [-1.0, 1.0]:
				pale.tube([Vector3(s * 0.52, 0.8, 0.1), Vector3(s * 0.56, 1.7, 0.2), Vector3(s * 0.54, 2.6, 0.02), Vector3(s * 0.46, 3.2, -0.3), Vector3(s * 0.40, 3.5, -0.5)], [0.46, 0.48, 0.44, 0.30, 0.04], BONE, 6)
				for k in 3:
					dark.tri(Vector3(s * 0.54 - 0.3, 1.1 + k * 0.45, 0.66), Vector3(s * 0.54 + 0.18, 1.16 + k * 0.45, 0.7), Vector3(s * 0.54 - 0.28, 1.2 + k * 0.45, 0.66), GREY, Vector3(s * 0.54, 1.2, 0))
				_timber(dark, Vector3(s * 1.45, 0.4, -0.6), Vector3(s * 1.9, 2.3, -0.7), 0.24)
				pale.tube([Vector3(s * 1.9, 2.3, -0.6), Vector3(s * 1.95, 1.7, -0.3), Vector3(s * 1.7, 1.45, -0.1), Vector3(s * 1.55, 1.7, -0.1)], [0.07, 0.08, 0.07, 0.02], LINEN, 5)
			red.tri(Vector3(-0.9, 0.93, 0.6), Vector3(0.9, 0.93, 0.5), Vector3(0.2, 0.3, 1.0), RED, Vector3.ZERO)
			red.tri(Vector3(-0.5, 0.93, 0.75), Vector3(-0.1, 0.93, 0.75), Vector3(-0.35, 0.05, 1.02), RED, Vector3.ZERO)
		_:
			# An oven with its mouth open.
			_heap(dark, Vector3.ZERO, [[2.1, 0.0], [2.15, 0.8], [1.9, 1.6], [1.2, 2.3], [0.5, 2.6]], INK, 14, rng, 0.07)
			var out := Vector3(0, 0.45, 1.0).normalized()
			_disc(pale, Vector3(0, 1.05, 2.0), out, 1.25, LINEN, 14, 0.72)
			_disc(dark, Vector3(0, 1.06, 2.04), out, 1.06, INK, 14, 0.72)
			_disc(red, Vector3(0, 0.84, 2.16), out, 0.55, RED, 10, 0.5)
			for k in 7:
				var x := -0.9 + k * 0.3
				var y := 0.75 * sqrt(maxf(0.0, 1.0 - x * x / 1.3))
				pale.tri(Vector3(x - 0.13, 1.1 + y, 1.82), Vector3(x + 0.13, 1.1 + y, 1.82), Vector3(x, 1.1 + y * 0.3, 2.2), BONE, Vector3(x, 1.2, 0))
				pale.tri(Vector3(x - 0.13, 1.0 - y, 2.36), Vector3(x + 0.13, 1.0 - y, 2.36), Vector3(x, 1.0 - y * 0.3, 2.3), BONE, Vector3(x, 1.0, 0))
			for s: float in [-1.0, 1.0]:
				dark.tube([Vector3(s * 2.1, 0, 0.8), Vector3(s * 2.1, 0.2, 0.8), Vector3(s * 2.1, 0.9, 0.8), Vector3(s * 2.1, 1.1, 0.8)], [0.42, 0.55, 0.55, 0.40], COAL, 8)
				_disc(pale, Vector3(s * 2.1, 1.12, 0.8), Vector3(0, 1, 0.01).normalized(), 0.34, LINEN, 8)
	return bind(figures, dark, pale, red if red.points.size() else null, 0.10)


static func altar(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	for s: float in [-1.0, 1.0]:
		dark.box(Vector3(s * 0.95, 0.42, 0), Vector3(0.75, 0.84, 1.2), Basis(Vector3.UP, 0.06 * s), INK)
	dark.box(Vector3(0, 0.98, 0), Vector3(3.2, 0.34, 1.8), Basis(Vector3.BACK, 0.02), COAL)
	pale.box(Vector3(0, 1.16, 0), Vector3(2.9, 0.05, 1.5), Basis(Vector3.BACK, 0.02), GREY)
	# A channel cut in the slab, and what has run down it.
	dark.box(Vector3(0, 1.19, 0.2), Vector3(0.3, 0.04, 1.1), Basis.IDENTITY, INK)
	red.box(Vector3(0, 1.21, 0.3), Vector3(0.16, 0.02, 1.0), Basis.IDENTITY, RED)
	red.tri(Vector3(-0.12, 1.16, 0.92), Vector3(0.12, 1.16, 0.92), Vector3(0.02, 0.35, 0.96), RED, Vector3.ZERO)
	# A pall draped over the front edge. The gutter cuts it in two.
	for side: float in [-1, 1]:
		var x := side * 0.76
		red.quad(Vector3(x - 0.28, 1.18, 0.38), Vector3(x + 0.3, 1.18, 0.38), Vector3(x + 0.32, 1.17, 0.96), Vector3(x - 0.24, 1.17, 0.96), RED, Vector3.ZERO)
		red.tri(Vector3(x - 0.24, 1.18, 0.96), Vector3(x + 0.32, 1.18, 0.96), Vector3(x + 0.08, 0.22, 1.05), RED, Vector3.ZERO)
	# A rat reliquary. Hollow ears, long nasal bridge and a pair of curved chisels.
	var neck := Vector3(0, 1.78, -0.75)
	pale.tube([neck, Vector3(0, 2.0, -0.47), Vector3(0, 1.89, 0.08), Vector3(0, 1.57, 0.65), Vector3(0, 1.45, 0.98)], [0.53, 0.72, 0.52, 0.30, 0.18], BONE, 9)
	for e: float in [-1, 1]:
		var normal := Vector3(e * 0.25, 0.85, 0.6).normalized()
		var ear := neck + Vector3(e * 0.73, 0.68, -0.32)
		var tip := ear + Vector3(e * 0.34, 0.29, -0.38)
		var jaw := ear + Vector3(-e * 0.22, -0.24, 0.25)
		var outer := ear + Vector3(e * 0.38, 0.03, 0.08)
		var inner := ear + Vector3(-e * 0.26, 0.23, -0.16)
		pale.quad(tip, outer, jaw, inner, BONE, neck)
		dark.tri(ear.lerp(tip, 0.76) + normal * 0.06, ear.lerp(outer, 0.66) + normal * 0.06, ear.lerp(jaw, 0.72) + normal * 0.06, INK, neck)
		var orbit := Vector3(e * 0.39, 2.48, 0.10)
		_disc(dark, orbit + normal * 0.04, normal, 0.24, INK, 7, 1.28)
		# The arch of the cheek stands clear of the socket and the tapering snout.
		pale.tube([neck + Vector3(e * 0.52, 0.25, 0.35), Vector3(e * 0.81, 1.92, 0.22), Vector3(e * 0.68, 1.67, 0.63), Vector3(e * 0.23, 1.55, 0.78)], [0.14, 0.15, 0.095, 0.07], BONE, 5)
		var muzzle := Vector3(e * 0.11, 1.71, 0.86)
		_disc(dark, muzzle, normal, 0.082, INK, 5, 1.45)
		pale.tube([Vector3(e * 0.14, 1.51, 0.93), Vector3(e * 0.16, 1.25, 1.19), Vector3(e * 0.14, 0.89, 1.15), Vector3(e * 0.10, 0.8, 1.01)], [0.13, 0.13, 0.1, 0.03], BONE, 5)
		for k in 2:
			var at := Vector3(e * (1.15 + 0.28 * k), 1.18, -0.45 + 0.75 * k)
			pale.tube([at, at + Vector3(0, 0.42 - 0.12 * k, 0)], [0.12, 0.11], BONE, 6)
	dark.tri(Vector3(-0.09, 2.47, 0.04), Vector3(0.06, 2.39, 0.21), Vector3(-0.02, 1.77, 0.81), INK, neck)
	return bind(figures, dark, pale, red, 0.08)


## The four candles of an Altar, in the order they are lit.
const CANDLES := [Vector3(-1.15, 1.62, -0.45), Vector3(1.15, 1.62, -0.45), Vector3(-1.43, 1.5, 0.3), Vector3(1.43, 1.5, 0.3)]


static func candle(figures: Node, drawing: int) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var b := Block.new()
	var lean := 0.07 if drawing else -0.06
	b.tube([Vector3(0, 0, 0), Vector3(0, 0.16, 0), Vector3(lean, 0.5, 0)], [0.06, 0.15, 0.01], YELLOW, 5)
	# Over the finished page, which has no yellow of its own.
	var over: StandardMaterial3D = figures.flat(Color.WHITE)
	over.no_depth_test = true
	over.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	over.render_priority = Layers.SIGN
	b.commit(mesh, over)
	return mesh


static func pyre(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	for k in 9:
		var a := TAU * k / 9 + 0.2
		var foot := Vector3(cos(a) * 1.35, 0.05, sin(a) * 1.2)
		_timber(dark, foot, Vector3(cos(a + 2.6) * 0.28, 2.0 + 0.25 * (k % 3), sin(a + 2.6) * 0.25), 0.26, COAL if k % 2 else INK)
		_disc(pale, foot.lerp(Vector3(0, 2.1, 0), 0.97) + Vector3(0, 0.12, 0.05), Vector3(0, 0.9, 0.4).normalized(), 0.12, LINEN, 6)
	for k in 5:
		var a := TAU * k / 5
		_timber(dark, Vector3(cos(a) * 1.8, 0.16, sin(a) * 1.6), Vector3(cos(a + 1.2) * 1.8, 0.16, sin(a + 1.2) * 1.6), 0.28, INK)
	_timber(dark, Vector3(0, 0, -0.1), Vector3(0, 3.5, -0.1), 0.26)
	return bind(figures, dark, pale, null, 0.08)


## A limp townsperson, laid from heel to head along +Y. A dropped wrist and
## the bone face break the outline even when three bodies lie across each other.
static func dead(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var rags := Block.new()
	dark.tube([Vector3(0, 0.65, 0), Vector3(-0.06, 0.94, 0), Vector3(0, 1.22, 0), Vector3(0.13, 1.53, 0.06), Vector3(0.17, 1.65, 0.05)], [0.36, 0.27, 0.28, 0.39, 0.20], GREY, 7)
	for side: float in [-1, 1]:
		var knee := Vector3(side * 0.20, 0.43, 0.14 if side < 0 else -0.16)
		var heel := Vector3(side * 0.34, 0.04, 0.05)
		dark.tube([Vector3(side * 0.17, 0.85, 0), knee, heel, heel + Vector3(side * 0.06, -0.06, 0.23)], [0.17, 0.14, 0.10, 0.14], INK, 6)
		var shoulder := Vector3(0.12 + side * 0.26, 1.51, 0.03)
		var elbow := shoulder + Vector3(side * 0.47, -0.17, 0.05)
		var hand := elbow + Vector3(side * 0.20, -0.4 if side > 0 else 0.04, 0.19)
		dark.tube([shoulder, elbow, hand], [0.19, 0.14, 0.08], COAL, 6)
		pale.tube([hand, hand + Vector3(side * 0.07, -0.06, 0.01), hand + Vector3(side * 0.17, -0.14, 0.06)], [0.075, 0.12, 0.035], LINEN, 5)
	var chin := Vector3(0.18, 1.66, 0.09)
	pale.tube([chin, chin + Vector3(0.05, 0.22, 0.04), chin + Vector3(0.11, 0.44, 0.0), chin + Vector3(0.10, 0.53, -0.02)], [0.11, 0.24, 0.22, 0.11], BONE, 7)
	dark.tube([chin + Vector3(0.11, 0.36, -0.07), chin + Vector3(0.10, 0.49, -0.04), chin + Vector3(0.08, 0.55, -0.05)], [0.23, 0.22, 0.06], INK, 7)
	for e: float in [-1, 1]:
		_disc(dark, chin + Vector3(0.08 + e * 0.1, 0.27, 0.23), Vector3.BACK, 0.056, INK, 5, 0.68)
	rags.tri(Vector3(-0.22, 1.47, 0.26), Vector3(0.23, 1.53, 0.36), Vector3(-0.09, 0.75, 0.29), LINEN, Vector3.ZERO)
	return bind(figures, dark, pale, rags, 0.065)


## A keeper's stake with the enemy's cloth on it.
static func stake(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var cloth := Block.new()
	_timber(dark, Vector3(0, 0, 0), Vector3(0.06, 2.2, 0), 0.12)
	var a := Vector3(0.1, 2.1, 0.02)
	# The ink lane's key where there is one: the page prints it in the player's choice.
	var ink: Color = (Enemy as GDScript).get_script_constant_map().get("KEY", Enemy.solid())
	cloth.tri(a, a + Vector3(1.05, -0.32, 0), a + Vector3(0, -0.72, 0), ink, a - Vector3.BACK)
	cloth.tri(a + Vector3(0.5, -0.16, 0.01), a + Vector3(0.95, -0.62, 0), a + Vector3(0, -0.72, 0), ink, a - Vector3.BACK)
	return bind(figures, dark, null, cloth, 0.06)


static func pole(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	dark.box(Vector3.ZERO, Vector3.ONE, Basis.IDENTITY, INK)
	return bind(figures, dark, null, null, 0.04)


## The actual yard board in two splinters, face up in the mud. The two
## halves share the same crooked crack and print, but settle at different angles.
static func broken_board(figures: Node, print_: Texture2D) -> ArrayMesh:
	var ink: StandardMaterial3D = figures.flat(Color.WHITE)
	ink.albedo_texture = print_
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	ink.alpha_scissor_threshold = 0.46
	var wood := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	wood.set_material(ink)
	var seam := [0.51, 0.43, 0.55, 0.46, 0.53, 0.45]
	for side in 2:
		var hand := -1.0 if side == 0 else 1.0
		var twist := Basis(Vector3.UP, 0.14 * hand) * Basis(Vector3.RIGHT, -0.13 if side == 0 else 0.28)
		for k in range(seam.size() - 1):
			var top := k / 5.0
			var foot := (k + 1) / 5.0
			var quad := [Vector2(side, top), Vector2(seam[k], top), Vector2(seam[k + 1], foot), Vector2(side, foot)]
			for index in [0, 1, 2, 0, 2, 3]:
				var uv: Vector2 = quad[index]
				var p := Vector3((uv.x - 0.5) * 2.45, 0, (uv.y - 0.5) * 2.65)
				wood.set_uv(uv)
				wood.set_normal(twist * Vector3.UP)
				wood.add_vertex(twist * p + Vector3(hand * 0.12, 0.62, side * 0.13))
	return wood.commit()


## What is left of a Landmark, an Altar or a Bonfire: a low broken heap.
static func ruin(figures: Node) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var dark := Block.new()
	var pale := Block.new()
	_heap(dark, Vector3.ZERO, [[1.9, 0.0], [1.5, 0.3], [0.8, 0.5]], INK, 11, rng, 0.25)
	for k in 9:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.6, 2.1)
		var at := Vector3(cos(a) * r, 0.35, sin(a) * r * 0.86)
		_timber(dark, at, at + Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(0.1, 0.6), rng.randf_range(-0.5, 0.5)), 0.2, COAL)
	_skull(pale, dark, Vector3(0.4, 0.35, 0.7), -0.4, 0.7)
	return bind(figures, dark, pale, null, 0.08)