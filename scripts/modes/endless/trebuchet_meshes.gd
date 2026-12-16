extends RefCounted
## The trebuchet in parts, cut from squared timber: trestle, wheels, winch, the
## arm in two pieces, the box of stones that swings it and what it throws. Seen
## side on: it throws to +X.

const Block := preload("res://scripts/modes/endless/shroud_meshes.gd").Block
const BONE := Color("f4e6c3")
const LINEN := Color("d9c69c")
const GREY := Color("6b6157")
const WOOD := Color("4a3f35")
const INK := Color("191512")
const TRIM := preload("res://scripts/style/enemy_ink.gd").KEY
const PIVOT := 4.7
const LONG := 6.4
const SHORT := 1.75


## A squared timber with its upper face cut paler and nicks along it.
static func _timber(b: Block, from: Vector3, to: Vector3, wide: float, ink := WOOD) -> void:
	var along := to - from
	var up := Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.BACK
	var turn := Basis.looking_at(along, up)
	b.box((from + to) * 0.5, Vector3(wide, wide, along.length()), turn, ink)


## Cuts across a timber, on the side that faces the page.
static func _nicks(b: Block, from: Vector3, to: Vector3, wide: float, count: int, ink := BONE) -> void:
	var along := (to - from).normalized()
	var across := along.cross(Vector3.BACK).normalized()
	for k in count:
		var at := from.lerp(to, (k + 0.6) / count) + Vector3(0, 0, wide * 0.5 + 0.02)
		var long := wide * (0.5 + 0.25 * ((k * 5) % 3))
		b.tri(at - across * wide * 0.45, at + across * long * 0.3 + along * 0.06, at + across * long * 0.3 + along * 0.22, ink, at - Vector3(0, 0, 1))


static func frame(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var trim := Block.new()
	for s: float in [-1.0, 1.0]:
		var z := s * 1.15
		_timber(dark, Vector3(-3.7, 0.62, z * 1.1), Vector3(3.2, 0.62, z * 1.1), 0.40)
		_timber(dark, Vector3(-2.2, 0.7, z * 1.1), Vector3(-0.05, PIVOT + 0.25, z * 0.8), 0.42)
		_timber(dark, Vector3(2.2, 0.7, z * 1.1), Vector3(0.05, PIVOT + 0.25, z * 0.8), 0.42)
		_timber(dark, Vector3(0, 0.7, z * 1.08), Vector3(0, PIVOT, z * 0.82), 0.26)
		_timber(dark, Vector3(-1.45, 2.25, z), Vector3(1.45, 2.25, z), 0.28)
		_timber(dark, Vector3(-0.85, 3.5, z * 0.9), Vector3(0.85, 3.5, z * 0.9), 0.24)
		_timber(dark, Vector3(-3.4, 0.7, z * 1.1), Vector3(-2.4, 1.5, z), 0.26)
		_nicks(pale, Vector3(-3.6, 0.62, z * 1.1), Vector3(3.1, 0.62, z * 1.1), 0.40, 9)
		_nicks(pale, Vector3(-2.1, 0.9, z * 1.1), Vector3(-0.1, PIVOT, z * 0.8), 0.42, 7)
		_nicks(pale, Vector3(2.1, 0.9, z * 1.1), Vector3(0.1, PIVOT, z * 0.8), 0.42, 7)
		# The cap that holds the axle, and a painted band on every leg.
		trim.box(Vector3(0, PIVOT + 0.24, z * 0.82), Vector3(0.72, 0.18, 0.56), Basis.IDENTITY, TRIM)
		for x: float in [-1.0, 1.0]:
			_timber(trim, Vector3(x * 1.75, 1.45, z * 1.02), Vector3(x * 1.40, 2.10, z * 0.97), 0.47, TRIM)
	for x: float in [-3.5, -1.4, 1.4, 3.0]:
		_timber(dark, Vector3(x, 0.55, -1.3), Vector3(x, 0.55, 1.3), 0.34)
	_timber(dark, Vector3(0, PIVOT, -1.25), Vector3(0, PIVOT, 1.25), 0.34, INK)
	# The trough the shot lies in.
	dark.box(Vector3(-0.6, 0.86, 0), Vector3(5.4, 0.10, 0.9), Basis.IDENTITY, GREY)
	for k in 6:
		pale.box(Vector3(-2.9 + k * 0.9, 0.93, 0), Vector3(0.06, 0.04, 0.86), Basis.IDENTITY, LINEN)
	return _bind(figures, dark, pale, trim, 0.10)


## A ladder-backed spoked wheel, face to the page.
static func wheel(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var rim := []
	for k in 13:
		rim.append(Vector3(cos(TAU * k / 12) * 0.82, sin(TAU * k / 12) * 0.82, 0))
	dark.tube(rim, _same(0.15, 13), INK, 5)
	for k in 4:
		var out := Vector3(cos(PI * k / 4), sin(PI * k / 4), 0)
		pale.tube([out * -0.72, out * 0.72], [0.075, 0.075], BONE, 4)
	dark.tube([Vector3(0, 0, -0.2), Vector3(0, 0, 0.28)], [0.22, 0.17], INK, 8)
	return _bind(figures, dark, pale, null, 0.08)


## The winch: a drum along Z with handspikes.
static func drum(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	dark.tube([Vector3(0, 0, -1.1), Vector3(0, 0, 1.1)], [0.34, 0.34], WOOD, 8)
	for z: float in [-0.3, -0.1, 0.1, 0.3]:
		var ring := []
		for k in 9:
			ring.append(Vector3(cos(TAU * k / 8) * 0.40, sin(TAU * k / 8) * 0.40, z))
		pale.tube(ring, _same(0.07, 9), LINEN, 4)
	for side: float in [-1.0, 1.0]:
		for k in 4:
			var out := Vector3(cos(PI * k / 2 + 0.4 * side), sin(PI * k / 2 + 0.4 * side), 0)
			pale.tube([Vector3(0, 0, side * 1.25), Vector3(0, 0, side * 1.25) + out * 1.05], [0.08, 0.06], BONE, 4)
	return _bind(figures, dark, pale, null, 0.08)


## The arm's long end (towards -X) or its short one, jagged where it will break.
static func arm(figures: Node, long: bool) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	if long:
		dark.tube([Vector3(-0.9, 0, 0), Vector3(-LONG * 0.5, 0, 0), Vector3(-LONG, 0, 0), Vector3(-LONG - 0.35, 0.18, 0)], [0.34, 0.25, 0.15, 0.04], WOOD, 4)
		for k in 5:
			pale.tube([Vector3(-1.5 - k * 1.05, 0, 0), Vector3(-1.68 - k * 1.05, 0, 0)], [0.35 - 0.04 * k, 0.35 - 0.04 * k], BONE, 4)
		_nicks(pale, Vector3(-1.2, 0.0, 0.0), Vector3(-LONG + 0.2, 0.0, 0.0), 0.46, 9, LINEN)
	else:
		dark.tube([Vector3(-0.95, 0.05, 0), Vector3(0, 0, 0), Vector3(SHORT, 0, 0), Vector3(SHORT + 0.3, 0, 0)], [0.33, 0.42, 0.40, 0.30], WOOD, 4)
		pale.tube([Vector3(-0.3, 0, 0), Vector3(-0.12, 0, 0)], [0.46, 0.46], BONE, 4)
		pale.tube([Vector3(0.75, 0, 0), Vector3(0.95, 0, 0)], [0.45, 0.45], BONE, 4)
		# The long splinters of the break.
		for k in 4:
			pale.tri(Vector3(-0.8, 0.2 - 0.13 * k, 0.1), Vector3(-0.8, 0.1 - 0.13 * k, 0.1), Vector3(-1.2 - 0.2 * (k % 2), 0.16 - 0.14 * k, 0.1), LINEN, Vector3(-0.8, 0, -1))
	return _bind(figures, dark, pale, null, 0.10)


## A box of stones hung by its straps from the origin.
static func weight(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var trim := Block.new()
	for z: float in [-0.5, 0.5]:
		_timber(dark, Vector3(0, 0.1, z), Vector3(0, -1.0, z), 0.22, INK)
	dark.box(Vector3(0, -1.75, 0), Vector3(2.1, 1.55, 1.7), Basis.IDENTITY, WOOD)
	for x: float in [-1.0, 1.0]:
		trim.box(Vector3(x, -1.75, 0.88), Vector3(0.2, 1.6, 0.08), Basis.IDENTITY, TRIM)
	for y: float in [-1.35, -1.85, -2.3]:
		dark.box(Vector3(0, y, 0.88), Vector3(1.8, 0.07, 0.04), Basis.IDENTITY, INK)
	# A painted cross.
	trim.box(Vector3(0, -1.75, 0.89), Vector3(1.75, 0.2, 0.06), Basis(Vector3.BACK, 0.62), TRIM)
	trim.box(Vector3(0, -1.75, 0.89), Vector3(1.75, 0.2, 0.06), Basis(Vector3.BACK, -0.62), TRIM)
	for k in 9:
		var at := Vector3(-0.75 + 0.75 * (k % 3), -0.92 + 0.10 * (k % 2), -0.5 + 0.5 * (k / 3))
		_rock(dark if k % 3 == 1 else pale, at, 0.36, GREY if k % 2 else LINEN, k)
	return _bind(figures, dark, pale, trim, 0.10)


static func _rock(b: Block, at: Vector3, r: float, ink: Color, seed: int) -> void:
	var rings := []
	for i in 4:
		var y := lerpf(-0.75, 0.75, i / 3.0)
		var w := r * sqrt(1.0 - y * y)
		var ring: Array[Vector3] = []
		for k in 6:
			var a := TAU * k / 6 + i * 0.5
			var rough := 1.0 + 0.16 * sin(seed * 2.3 + k * 1.9 + i * 2.7)
			ring.append(at + Vector3(cos(a) * w * rough, y * r, sin(a) * w * rough))
		rings.append(ring)
	for i in 3:
		for k in 6:
			b.quad(rings[i][k], rings[i][(k + 1) % 6], rings[i + 1][(k + 1) % 6], rings[i + 1][k], ink, at)
	for k in 6:
		b.tri(at + Vector3(0, r, 0), rings[3][k], rings[3][(k + 1) % 6], ink, at)
		b.tri(at - Vector3(0, r, 0), rings[0][k], rings[0][(k + 1) % 6], ink, at)


## What it throws, about a metre across.
static func boulder(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var trim := Block.new()
	_rock(dark, Vector3.ZERO, 0.85, GREY, 3)
	# Bound in the enemy's ink, so that it is his from far off.
	for turn: Basis in [Basis(Vector3.RIGHT, 0.5), Basis(Vector3.BACK, 1.25)]:
		for k in 14:
			var from := Vector3(cos(TAU * k / 14), 0, sin(TAU * k / 14)) * 0.93
			var to := Vector3(cos(TAU * (k + 1) / 14), 0, sin(TAU * (k + 1) / 14)) * 0.93
			trim.quad(turn * (from - Vector3(0, 0.13, 0)), turn * (to - Vector3(0, 0.13, 0)), turn * (to + Vector3(0, 0.13, 0)), turn * (from + Vector3(0, 0.13, 0)), TRIM, Vector3.ZERO)
	for k in 5:
		var a := TAU * k / 5
		var out := Vector3(cos(a), 0.5 * sin(k * 2.1), sin(a)).normalized() * 0.86
		var side := out.cross(Vector3.UP).normalized() * 0.22
		pale.tri(out * 1.02 - side, out * 1.02 + side, out * 1.05 + Vector3(0, 0.34, 0), BONE if k % 2 else INK, Vector3.ZERO)
	return _bind(figures, dark, pale, trim, 0.12)


## Where a stone came down and lies (siege_engine.gd draw; the owner's point 23 of
## 16 December): the setts broken into a hole about four metres across, ink, with
## the light caught along its lip; setts heaved up round it and tipped out, their
## tops bone; cracks run out from it to four metres, a kink in each; a few setts
## thrown. Laid flat on the street, its middle at the stone's.
static func crater(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var below := Vector3.DOWN * 5.0
	var n := 22
	var hole: Array[Vector3] = []
	for k in n:
		var a := TAU * k / n
		var r: float = 1.95 + 0.14 * sin(a * 3.0 + 0.7) + [0.12, -0.05, 0.05][k % 3]
		hole.append(Vector3(cos(a) * r, 0.05, sin(a) * r))
	for k in n:
		dark.tri(Vector3(0, 0.05, 0), hole[k], hole[(k + 1) % n], INK, below)
	# The lip on the near side, lit, and a shorter stroke under it; one on the far lip.
	for s: Array in [[1.80, 0.35, 2.55, 0.10], [1.62, 0.85, 2.05, 0.06], [1.86, 3.75, 5.55, 0.08]]:
		_arc(pale, float(s[0]), float(s[1]), float(s[2]), float(s[3]), 0.06, BONE)
	# Heaved, unevenly, two gaps where the street went down whole: [round it, how far
	# out, size, how far tipped].
	for h: Array in [[0.10, 2.15, 0.44, 0.55], [0.48, 2.30, 0.30, 0.80], [0.80, 2.12, 0.40, 0.45], [1.30, 2.20, 0.46, 0.65],
			[1.62, 2.42, 0.28, 0.95], [1.95, 2.14, 0.38, 0.50], [2.85, 2.18, 0.42, 0.60], [3.20, 2.36, 0.32, 0.85],
			[3.55, 2.10, 0.40, 0.50], [3.95, 2.25, 0.36, 0.70], [4.95, 2.16, 0.44, 0.55], [5.30, 2.40, 0.30, 0.90],
			[5.65, 2.12, 0.38, 0.45], [6.00, 2.26, 0.34, 0.70]]:
		var a: float = h[0]
		var out := Vector3(cos(a), 0.0, sin(a))
		_sett(dark, pale, out * float(h[1]), out, float(h[2]), float(h[3]), 0.25 * sin(a * 5.0))
	# Cracks: [round it, length, which way the kink].
	for c: Array in [[0.4, 1.4, 0.22], [1.2, 1.0, -0.18], [1.9, 1.6, 0.16], [2.8, 1.1, -0.22], [3.6, 1.5, 0.20], [4.4, 0.9, -0.16], [5.1, 1.3, 0.18], [5.8, 1.0, -0.20]]:
		var out := Vector3(cos(c[0]), 0.0, sin(c[0]))
		var side := out.cross(Vector3.UP)
		var from: Vector3 = out * 2.25 + Vector3.UP * 0.05
		var kink: Vector3 = from + out * float(c[1]) * 0.55 + side * float(c[2])
		var to: Vector3 = kink + (out * 0.9 - side * float(c[2]) * 1.4).normalized() * float(c[1]) * 0.5
		dark.quad(from + side * 0.07, from - side * 0.07, kink - side * 0.035, kink + side * 0.035, INK, from + below)
		dark.tri(kink + side * 0.035, kink - side * 0.035, to, INK, kink + below)
	# Thrown: [round it, how far out, size, turned].
	for t: Array in [[0.9, 2.9, 0.26, 0.5], [2.3, 3.3, 0.22, 1.7], [3.2, 2.8, 0.30, 2.6], [4.7, 3.1, 0.24, 0.9], [5.6, 3.5, 0.20, 2.1]]:
		var out := Vector3(cos(t[0]), 0.0, sin(t[0]))
		_sett(dark, pale, out * float(t[1]), out.rotated(Vector3.UP, float(t[3])), float(t[2]), 0.08, 0.0)
	return _bind(figures, dark, pale, null, 0.06)


## A stroke along a circle of radius `r` from angle `a0` to `a1` (about +Y from +X),
## `w` wide at its middle and running out at both ends, laid at height `y`.
static func _arc(b: Block, r: float, a0: float, a1: float, w: float, y: float, ink: Color) -> void:
	var steps := 12
	var last: Array[Vector3] = []
	for i in steps + 1:
		var t := float(i) / steps
		var a := lerpf(a0, a1, t)
		var half := w * sin(PI * t) + 0.004
		var out := Vector3(cos(a), 0.0, sin(a))
		var pair: Array[Vector3] = [out * (r - half) + Vector3.UP * y, out * (r + half) + Vector3.UP * y]
		if i:
			b.quad(last[0], last[1], pair[1], pair[0], ink, out * r + Vector3.DOWN * 5.0)
		last = pair


## A sett at `at`, tipped `tip` out over `out` and rolled `roll` about it: its top
## bone, its sides ink.
static func _sett(dark: Block, pale: Block, at: Vector3, out: Vector3, size: float, tip: float, roll: float) -> void:
	var side := out.cross(Vector3.UP).normalized()
	var turn := Basis(side, -tip) * Basis(out, roll)
	var c: Array[Vector3] = []
	for y: float in [0.0, size * 0.36]:
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			c.append(at + turn * (side * corner.x * size * 0.5 + out * corner.y * size * 0.38 + Vector3.UP * y))
	var heart := at + turn * (Vector3.UP * size * 0.18)
	pale.quad(c[4], c[5], c[6], c[7], BONE, heart)
	for i in 4:
		var j := (i + 1) % 4
		dark.quad(c[i], c[j], c[j + 4], c[i + 4], INK, heart)


static func barrel(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	dark.tube([Vector3(0, -0.92, 0), Vector3(0, -0.9, 0), Vector3(0, 0, 0), Vector3(0, 0.9, 0), Vector3(0, 0.92, 0)], [0.02, 0.50, 0.66, 0.50, 0.02], WOOD, 10)
	for y: float in [-0.62, -0.22, 0.22, 0.62]:
		var ring := []
		for k in 11:
			var r := 0.69 - 0.16 * y * y
			ring.append(Vector3(cos(TAU * k / 10) * r, y, sin(TAU * k / 10) * r))
		pale.tube(ring, _same(0.055, 11), BONE, 4)
	# Burning at both ends, and dragging it behind.
	for k in 8:
		var a := TAU * k / 8
		var out := Vector3(cos(a), 0, sin(a)) * 0.5
		var side := Vector3(-sin(a), 0, cos(a)) * 0.24
		for s: float in [-1.0, 1.0]:
			red.tri(out - side + Vector3(0, s * 0.75, 0), out + side + Vector3(0, s * 0.75, 0), out * 1.5 + Vector3(0, s * (1.9 if k % 2 else 1.4), 0), TRIM, Vector3.ZERO)
	return _bind(figures, dark, pale, red, 0.10)


## A straw skep, coiled, with its black door.
static func hive(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var trim := Block.new()
	var radii := [0.78, 0.82, 0.76, 0.62, 0.40]
	for i in 5:
		var ring := []
		for k in 13:
			ring.append(Vector3(cos(TAU * k / 12) * radii[i], -0.6 + 0.30 * i, sin(TAU * k / 12) * radii[i]))
		(trim if i % 2 else pale).tube(ring, _same(0.17, 13), TRIM if i % 2 else BONE, 5)
	dark.tube([Vector3(0, -0.6, 0), Vector3(0, 0, 0), Vector3(0, 0.6, 0), Vector3(0, 0.86, 0)], [0.74, 0.74, 0.40, 0.03], INK, 10)
	for k in 3:
		var a := TAU * k / 3 + 0.6
		dark.gem(Vector3(cos(a) * 0.92, -0.35, sin(a) * 0.92), Vector3(cos(a), 0, sin(a)), 0.26, INK)
	return _bind(figures, dark, pale, trim, 0.07)


static func bee(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	dark.tube([Vector3(0, 0, -0.26), Vector3(0, 0, -0.05), Vector3(0, 0, 0.16), Vector3(0, 0, 0.30)], [0.02, 0.15, 0.13, 0.02], INK, 6)
	var trim := Block.new()
	trim.tube([Vector3(0, 0, -0.09), Vector3(0, 0, 0.03)], [0.19, 0.19], TRIM, 6)
	for s: float in [-1.0, 1.0]:
		pale.tri(Vector3(s * 0.06, 0.12, 0.04), Vector3(s * 0.48, 0.26, 0.10), Vector3(s * 0.40, 0.22, -0.20), BONE, Vector3(0, -1, 0))
	return _bind(figures, dark, pale, trim, 0.05)


## The shadow under what is in the air: a ragged blot in the enemy's ink.
static func blot(figures: Node) -> ArrayMesh:
	var b := Block.new()
	for k in 14:
		var r := 1.0 if k % 2 else 0.80
		var q := 0.80 if k % 2 else 1.0
		b.tri(Vector3.ZERO, Vector3(cos(TAU * k / 14) * r, 0, sin(TAU * k / 14) * r), Vector3(cos(TAU * (k + 1) / 14) * q, 0, sin(TAU * (k + 1) / 14) * q), TRIM, Vector3(0, -1, 0))
	var mesh := ArrayMesh.new()
	b.commit(mesh, figures.flat(Color.WHITE))
	return mesh


static func rope(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	dark.box(Vector3.ZERO, Vector3(0.12, 0.12, 1.0), Basis.IDENTITY, LINEN)
	var mesh := ArrayMesh.new()
	dark.commit(mesh, figures.ink(Color.WHITE, INK, 0.05))
	return mesh


static func _same(w: float, n: int) -> Array:
	var out := []
	for k in n:
		out.append(w)
	return out


static func _bind(figures: Node, dark: Block, pale: Block, red: Block, width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	dark.commit(mesh, figures.ink(Color.WHITE, BONE, width))
	pale.commit(mesh, figures.ink(Color.WHITE, INK, width * 0.5))
	if red:
		red.commit(mesh, figures.flat(Color.WHITE))
	return mesh
