extends RefCounted
## Shrouds: the dead sewn into winding sheets for the Dead Carts, and the sheet a
## tipped cart leaves lying. A sheet is a ring swept up a leaning middle line: its
## folds are faces printed black, its seam a slit with bone stitches over it.
## The block, the inks and the sheet's joints here are shared by most figures.

const BONE := Color("f4e6c3")
const LINEN := Color("d9c69c")
const GREY := Color("6b6157")
const FUR := Color("3a302a")
const INK := Color("191512")
const RED := Color(0.80, 0.11, 0.07)

## Sheet radius and length from the feet to the tied crown, for one of the dead sewn in.
const TRUSS := [[-0.30, 0.05], [-0.18, 0.16], [-0.06, 0.14], [0.02, 0.07], [0.10, 0.16], [0.28, 0.24], [0.50, 0.24], [0.56, 0.17], [0.62, 0.25], [0.95, 0.33],
	[1.02, 0.24], [1.09, 0.34], [1.42, 0.42], [1.50, 0.31], [1.58, 0.42], [1.74, 0.37], [1.82, 0.18], [1.94, 0.33], [2.12, 0.38], [2.32, 0.29],
	[2.44, 0.12], [2.50, 0.065], [2.60, 0.12], [2.74, 0.12], [2.98, 0.01]]


class Block extends RefCounted:
	## Triangles with a flat tone each and one normal per place, so a rim stays whole.
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var _normals := PackedVector3Array()

	## Wound to face away from `heart`.
	func tri(a: Vector3, b: Vector3, c: Vector3, ink: Color, heart: Vector3) -> void:
		var away := (c - a).cross(b - a).dot((a + b + c) / 3.0 - heart) >= 0.0
		for p: Vector3 in ([a, b, c] if away else [a, c, b]):
			points.append(p)
			colors.append(ink)

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ink: Color, heart: Vector3) -> void:
		tri(a, b, c, ink, heart)
		tri(a, c, d, ink, heart)

	## A tube through `path`, `widths` wide at each point.
	func tube(path: Array, widths: Array, ink: Color, sides := 5) -> void:
		var last: Array[Vector3] = []
		for i in path.size():
			var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
			var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
			var up := side.cross(along)
			var ring: Array[Vector3] = []
			for k in sides:
				var a := TAU * k / sides
				ring.append(path[i] + (side * cos(a) + up * sin(a)) * widths[i])
			for k in (sides if i else 0):
				quad(last[k], ring[k], ring[(k + 1) % sides], last[(k + 1) % sides], ink, (path[i] + path[i - 1]) * 0.5)
			last = ring

	func box(middle: Vector3, size: Vector3, turn: Basis, ink: Color) -> void:
		var c: Array[Vector3] = []
		for k in 8:
			c.append(middle + turn * (Vector3(1.0 if k & 1 else -1.0, 1.0 if k & 2 else -1.0, 1.0 if k & 4 else -1.0) * size * 0.5))
		for f: Array in [[4, 5, 7, 6], [1, 0, 2, 3], [5, 1, 3, 7], [0, 4, 6, 2], [6, 7, 3, 2], [0, 1, 5, 4]]:
			quad(c[f[0]], c[f[1]], c[f[2]], c[f[3]], ink, middle)

	## A cut gem: an eye.
	func gem(at: Vector3, out: Vector3, size: float, ink: Color) -> void:
		var side := out.cross(Vector3.UP).normalized()
		var up := side.cross(out)
		var rim: Array[Vector3] = []
		for k in 6:
			rim.append(at + side * cos(TAU * k / 6) * size + up * sin(TAU * k / 6) * size * 0.8)
		for k in 6:
			tri(at + out * size * 0.7, rim[k], rim[(k + 1) % 6], ink, at - out * size)

	## The slow half of commit(), which any thread may do beforehand.
	func prepare() -> void:
		var sums := {}
		for i in range(0, points.size(), 3):
			var n := (points[i + 2] - points[i]).cross(points[i + 1] - points[i])
			for k in 3:
				var key := (points[i + k] * 400.0).round()
				sums[key] = sums.get(key, Vector3.ZERO) + n
		for p in points:
			_normals.append((sums[(p * 400.0).round()] as Vector3).normalized())

	func commit(into: ArrayMesh, material: Material) -> void:
		if points.is_empty():
			return
		if _normals.is_empty():
			prepare()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = _normals
		arrays[Mesh.ARRAY_COLOR] = colors
		into.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		into.surface_set_material(into.get_surface_count() - 1, material)


## The middle line leans and bends: `sway` sideways, `bow` forward, `twist` turns
## the folds. `flare` opens the hem as it spins.
static func _middle(h: float, pose: Dictionary) -> Vector3:
	# The tied end of the sheet hangs over.
	var droop := maxf(0.0, h - 2.86) * float(pose.get("droop", 0.0))
	h -= absf(droop) * 0.75
	var t := clampf(h / 2.6, -0.1, 1.2)
	var sway: float = pose.get("sway", 0.0)
	var bow: float = pose.get("bow", 0.0)
	return Vector3(sway * sin(t * 2.6) * 0.5 + sway * t * t * 0.35 + droop, h - absf(bow) * t * t * 0.28, bow * t * t)


static func _tilt(h: float, pose: Dictionary) -> Basis:
	var along := (_middle(h + 0.05, pose) - _middle(h - 0.05, pose)).normalized()
	var side := along.cross(Vector3.BACK).normalized()
	return Basis(side, along, side.cross(along))


static func _sheet(b: Block, profile: Array, pose: Dictionary, cloth: Color, cut: Color, fold: float, sides := 36, soak := 0.0, least := 0.62) -> void:
	var twist: float = pose.get("twist", 0.0)
	var flare: float = pose.get("flare", 1.0)
	var foot: float = profile[0][0]
	var rows := []
	profile = _finer(profile)
	for row: Array in profile:
		var h: float = row[0]
		var low := smoothstep(1.3, 0.0, h)
		var middle := _middle(h, pose)
		var turn := _tilt(h, pose)
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * k / sides + twist * low
			var wave := cos(a * 5.0 + 0.7) + 0.5 * cos(a * 9.0 + h * 1.4 + 1.9)
			var r: float = row[1] * (1.0 + (fold * low * 0.20 + 0.04) * wave) * lerpf(1.0, flare, low)
			var y := 0.0
			if h <= foot + 0.001 and foot >= 0.0:
				# The hem is torn into strips that drag.
				var strip := 1.0 if k % 6 == 2 else (0.5 if k % 3 == 0 else 0.0)
				r *= 1.0 + 0.34 * strip
				y = 0.10 * (1.0 - strip)
			ring.append(middle + turn * Vector3(cos(a) * r, y, sin(a) * r * 0.92))
		rows.append(ring)
	for i in rows.size() - 1:
		var h: float = profile[i][0]
		var low := smoothstep(1.7, 0.0, h)
		var heart := _middle(h + 0.03, pose)
		for k in sides:
			var a := TAU * (k + 0.5) / sides + twist * low
			var wave := cos(a * 5.0 + 0.7) + 0.5 * cos(a * 9.0 + h * 1.4 + 1.9)
			var next := (k + 1) % sides
			# A fold is cut as a wedge: wide at the hem, gone under the rope. What
			# the grave soaked stands in it like flames.
			var bar := lerpf(1.42, least, low) if soak <= 0.0 else lerpf(1.30, -1.5 * soak, smoothstep(1.55, 0.05, h))
			var one := cut if wave < -bar else cloth
			var two := cut if wave < -bar - 0.16 else cloth
			b.tri(rows[i][k], rows[i + 1][k], rows[i + 1][next], one, heart)
			b.tri(rows[i][k], rows[i + 1][next], rows[i][next], two, heart)
	var under := _middle(foot, pose) + Vector3.UP * 0.12
	for k in sides:
		b.tri(under, rows[0][k], rows[0][(k + 1) % sides], INK, under + Vector3.UP)


## Rings close enough together for a cut to taper along them.
static func _finer(profile: Array) -> Array:
	var out := [profile[0]]
	for i in range(1, profile.size()):
		var a: Array = profile[i - 1]
		var b: Array = profile[i]
		var n := maxi(1, int((b[0] - a[0]) / 0.11))
		for k in n:
			var t := (k + 1.0) / n
			out.append([lerpf(a[0], b[0], t), lerpf(a[1], b[1], t)])
	return out


static func _rope(b: Block, h: float, r: float, pose: Dictionary, ink: Color, thick := 0.05) -> void:
	var middle := _middle(h, pose)
	var turn := _tilt(h, pose)
	var path := []
	var widths := []
	for k in 13:
		var a := TAU * k / 12
		path.append(middle + turn * Vector3(cos(a) * r, 0.03 * sin(a * 2.0), sin(a) * r * 0.92))
		widths.append(thick)
	b.tube(path, widths, ink, 4)


## The slit down the front, what looks out of it, and the thread that holds it.
static func _seam(b: Block, pose: Dictionary, profile: Array, from: float, to: float, stitches: int, thread: Color, eyes: Array) -> void:
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	var steps := 10
	for i in steps + 1:
		var t := i / float(steps)
		var h := lerpf(from, to, t)
		var r := _radius(profile, h) * 1.02
		var middle := _middle(h, pose)
		var turn := _tilt(h, pose)
		var gap := 0.028 + 0.085 * absf(sin(t * PI * 2.5 + 0.3)) * sin(t * PI)
		left.append(middle + turn * Vector3(-gap, 0, r * 0.97 + 0.02))
		right.append(middle + turn * Vector3(gap, 0, r * 0.97 + 0.02))
	for i in steps:
		b.quad(left[i], left[i + 1], right[i + 1], right[i], INK, (left[i] + right[i]) * 0.5 - Vector3.BACK)
	for i in stitches:
		var t := (i + 0.5) / stitches
		var k := mini(int(t * steps), steps - 1)
		var at := (left[k] + right[k] + left[k + 1] + right[k + 1]) * 0.25 + Vector3(0, 0, 0.03)
		b.box(at, Vector3(0.23, 0.04, 0.035), Basis(Vector3.BACK, 0.35 if i % 2 else -0.35), thread)
	for h: float in eyes:
		var middle := _middle(h, pose)
		var turn := _tilt(h, pose)
		var r := _radius(profile, h)
		for s: float in [-1.0, 1.0]:
			b.gem(middle + turn * Vector3(s * 0.055, 0.0, r + 0.03), (turn.z + Vector3.UP * 0.5).normalized(), 0.042, RED)


static func _radius(profile: Array, h: float) -> float:
	for i in profile.size() - 1:
		if h <= profile[i + 1][0]:
			return lerpf(profile[i][1], profile[i + 1][1], clampf(inverse_lerp(profile[i][0], profile[i + 1][0], h), 0.0, 1.0))
	return profile[-1][1]


## The line round it, and a paler one round that, so it stands out of the swarm.
static func _bind(figures: Node, sheet: Block, holes: Block, rim: Color, rim_width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var body: ShaderMaterial = figures.ink(Color.WHITE, rim, rim_width)
	if rim == INK:
		(body.next_pass as ShaderMaterial).next_pass = figures.rim(BONE, rim_width * 2.0)
	sheet.commit(mesh, body)
	holes.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


## One of the dead sewn into a sheet for the cart: no arms, five ropes, both ends
## tied off, the seam stitched up over the head.
static func bundle(figures: Node, cloth: Color, cut: Color, rope: Color, rim: Color, rim_width: float) -> ArrayMesh:
	var sheet := Block.new()
	var holes := Block.new()
	var pose := {"sway": 0.06, "twist": 0.0}
	_sheet(sheet, TRUSS, pose, cloth, cut, 0.7)
	for turn: Array in [[0.02, 0.11], [0.56, 0.21], [1.02, 0.28], [1.50, 0.36], [1.82, 0.23], [2.48, 0.11]]:
		_rope(holes, turn[0], turn[1], pose, rope, 0.055)
	# The ropes cross over the chest.
	for s: float in [-1.0, 1.0]:
		holes.tube([Vector3(-s * 0.30, 1.04, 0.16), Vector3(0, 1.27, 0.40), Vector3(s * 0.36, 1.50, 0.16)], [0.05, 0.05, 0.05], rope, 4)
	_seam(holes, pose, TRUSS, 0.2, 2.3, 7, cloth, [])
	return _bind(figures, sheet, holes, rim, rim_width)



## One of Caffa's plague dead (the Siege of Caffa): sewn up as the cart's dead
## are, but the plague comes through the linen in three red stains, and one hand
## hangs out of the wrap at the hip, black to the wrist. Lies along +Y from the
## feet to the tied crown, the seam and the hand on +Z, as the bundle does.
static func plague_dead(figures: Node) -> ArrayMesh:
	var sheet := Block.new()
	var holes := Block.new()
	var pose := {"sway": 0.08, "twist": 0.0}
	# Weeks in the siege camp: the plague has soaked it black from the feet up.
	_sheet(sheet, TRUSS, pose, BONE, INK, 0.7, 36, 0.55)
	for turn: Array in [[0.02, 0.11], [0.56, 0.21], [1.50, 0.36], [1.82, 0.23], [2.48, 0.11]]:
		_rope(holes, turn[0], turn[1], pose, INK, 0.075)
	_seam(holes, pose, TRUSS, 1.62, 2.3, 4, BONE, [])
	# Where the sores broke under the sheet: [height, round from the seam, size].
	for stain: Array in [[1.24, 0.9, 0.2], [1.98, -0.6, 0.15], [0.76, 2.3, 0.12]]:
		var h: float = stain[0]
		var a: float = PI * 0.5 + float(stain[1])
		var r := _radius(TRUSS, h) * 1.04
		var turn := _tilt(h, pose)
		var out := turn * Vector3(cos(a), 0.0, sin(a) * 0.92)
		holes.gem(_middle(h, pose) + out * r, out, stain[2], RED)
	# The hand out at the hip: the forearm down the thigh, fingers hooked.
	var turn := _tilt(1.2, pose)
	var from := _middle(1.24, pose) + turn * Vector3(0.30, 0.0, 0.18)
	var wrist := from + turn * Vector3(0.24, -0.30, 0.10)
	holes.tube([from, from.lerp(wrist, 0.5) + turn * Vector3(0.03, 0.0, 0.02), wrist], [0.085, 0.07, 0.06], INK, 5)
	for f: Array in [[-0.05, 0.20, 0.06], [0.0, 0.24, 0.03], [0.05, 0.22, -0.02], [0.09, 0.17, -0.06]]:
		var root := wrist + turn * Vector3(float(f[0]), -0.04, 0.02)
		var knuckle := root + turn * Vector3(float(f[2]) * 0.5, -float(f[1]) * 0.6, 0.04)
		var tip := knuckle + turn * Vector3(float(f[2]), -float(f[1]) * 0.35, -0.06)
		holes.tube([root, knuckle, tip], [0.034, 0.028, 0.012], INK, 4)
	holes.tube([wrist + turn * Vector3(-0.06, 0.02, 0.0), wrist + turn * Vector3(-0.13, -0.05, 0.05)], [0.03, 0.012], INK, 4)
	return _bind(figures, sheet, holes, INK, 0.05)

## What is left when the rats are out: the sheet, flat in the street.
static func rag(figures: Node, cloth: Color, cut: Color, rim: Color, rim_width: float) -> ArrayMesh:
	var b := Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var rim_points: Array[Vector3] = []
	for k in 22:
		var a := TAU * k / 22
		var r := rng.randf_range(0.62, 1.05) if k % 2 else rng.randf_range(0.40, 0.62)
		rim_points.append(Vector3(cos(a) * r * 1.35, 0.03, sin(a) * r * 0.8))
	for k in 22:
		var mid := (rim_points[k] + rim_points[(k + 1) % 22]) * 0.25 + Vector3.UP * rng.randf_range(0.06, 0.16)
		b.tri(Vector3(0, 0.12, 0), rim_points[k], mid, cloth, Vector3.DOWN)
		b.tri(Vector3(0, 0.12, 0), mid, rim_points[(k + 1) % 22], cut if k % 3 == 0 else cloth, Vector3.DOWN)
		b.tri(rim_points[k], rim_points[(k + 1) % 22], mid, cloth, Vector3.DOWN)
	var mesh := ArrayMesh.new()
	b.commit(mesh, figures.ink(Color.WHITE, rim, rim_width))
	return mesh
