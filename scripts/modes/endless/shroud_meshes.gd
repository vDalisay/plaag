extends RefCounted
## The Shrouds: winding sheets sewn shut and stuffed with rats, cut as one block
## each. A sheet is a ring swept up a leaning middle line: its folds are faces
## printed black, its seam is a slit with bone stitches over it, and rat tails
## and red eyes come out of every opening. One mesh per pose; the poses are what
## the page steps through, twelve drawings a second.

const BONE := Color("f4e6c3")
const LINEN := Color("d9c69c")
const GREY := Color("6b6157")
const FUR := Color("3a302a")
const INK := Color("191512")
const RED := Color(0.80, 0.11, 0.07)

## Sheet radius and height from the hem to the tied crown, for a Shroud on its feet.
const STAND := [[0.00, 0.64], [0.14, 0.60], [0.40, 0.50], [0.70, 0.41], [1.00, 0.33], [1.28, 0.27], [1.36, 0.22], [1.44, 0.29], [1.66, 0.36],
	[1.90, 0.37], [2.02, 0.26], [2.09, 0.18], [2.16, 0.27], [2.30, 0.37], [2.48, 0.40], [2.66, 0.34], [2.80, 0.21], [2.90, 0.09], [2.95, 0.075],
	[3.02, 0.11], [3.14, 0.12], [3.34, 0.07], [3.58, 0.01]]
## The same for a body trussed from head to foot, to be thrown.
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


## A tail, curling down and out from `at`.
static func _tail(b: Block, at: Vector3, out: Vector3, length: float, curl: float, ink: Color, width := 0.055) -> void:
	var path := []
	var widths := []
	var side := out.cross(Vector3.UP).normalized()
	for k in 7:
		var t := k / 6.0
		path.append(at + out * length * t * (1.0 - 0.25 * t) + side * sin(t * PI * 1.3) * curl * length + Vector3.DOWN * length * t * t * 0.55 + Vector3.UP * sin(t * PI) * 0.06)
		widths.append(lerpf(width, 0.012, t))
	b.tube(path, widths, ink, 5)


## A rat's head looking out of a hole in the sheet.
static func _snout(b: Block, at: Vector3, out: Vector3, size: float) -> void:
	b.tube([at - out * size * 0.5, at + out * size * 0.15, at + out * size * 0.75, at + out * size * 1.15], [size * 0.42, size * 0.46, size * 0.24, size * 0.05], FUR, 6)
	var side := out.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		b.gem(at + out * size * 0.42 + side * s * size * 0.26 + Vector3.UP * size * 0.28, (Vector3.UP * 0.8 + out * 0.4 + side * s * 0.4).normalized(), size * 0.16, RED)
		b.gem(at - out * size * 0.05 + side * s * size * 0.40 + Vector3.UP * size * 0.30, (out + Vector3.UP * 0.3).normalized(), size * 0.24, GREY)


## An arm under the sheet: the cloth hangs from it, and rats come out of the cuff.
static func _sleeve(b: Block, holes: Block, shoulder: Vector3, elbow: Vector3, wrist: Vector3, cloth: Color, cut: Color, drop := 0.5, heads := true) -> void:
	var sides := 12
	var path := [shoulder, shoulder.lerp(elbow, 0.55), elbow, elbow.lerp(wrist, 0.55), wrist]
	var widths := [0.20, 0.17, 0.15, 0.15, 0.17]
	var hang := [0.10, 0.22, 0.38, 0.52, drop]
	var last: Array[Vector3] = []
	for i in path.size():
		var along: Vector3 = (path[mini(i + 1, 4)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.UP)
		side = (side if side.length() > 0.1 else Vector3.RIGHT).normalized()
		var up := side.cross(along).normalized()
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * k / sides + PI * 0.5
			var low := maxf(0.0, -sin(a))
			var p: Vector3 = path[i] + (side * cos(a) * widths[i] * lerpf(1.0, 0.35, low) + up * maxf(sin(a), -0.4) * widths[i])
			ring.append(p + Vector3.DOWN * hang[i] * low * (1.0 if k % 2 else 0.60))
		for k in (sides if i else 0):
			var face := cut if (k == 4 or k == 7 or (i == 4 and k % 2 == 0 and k > 2 and k < 9)) and i > 1 else cloth
			b.quad(last[k], last[(k + 1) % sides], ring[(k + 1) % sides], ring[k], face, (path[i] + path[i - 1]) * 0.5 + Vector3.DOWN * hang[i] * 0.3)
		last = ring
	var out: Vector3 = (wrist - elbow).normalized()
	for k in sides:
		b.tri(wrist - out * 0.10 + Vector3.DOWN * drop * 0.2, last[k], last[(k + 1) % sides], INK, elbow)
	if heads:
		_snout(holes, wrist + out * 0.10, (out + Vector3.UP * 0.1).normalized(), 0.30)
		_tail(holes, wrist + Vector3.DOWN * drop * 0.6, (out * 0.5 + Vector3.DOWN).normalized(), 0.6, 0.22, FUR, 0.05)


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


## The face: a black hole torn in the hood with two eyes in it, and the thread
## that was meant to keep it shut.
static func _face(b: Block, pose: Dictionary, profile: Array, h: float, thread: Color, size := 1.0) -> void:
	var middle := _middle(h, pose)
	var turn := _tilt(h, pose)
	var r := _radius(profile, h) * 0.92
	var rim: Array[Vector3] = []
	for k in 12:
		var a := TAU * k / 12
		var ragged := 1.0 if k % 2 else 0.84
		var x := cos(a) * 0.24 * size * ragged
		var y := (sin(a) * 0.33 - 0.05) * size * ragged
		rim.append(middle + turn * Vector3(x, y, sqrt(maxf(0.01, r * r - x * x * 0.8)) * lerpf(1.0, 0.86, absf(y) * 2.0) + 0.05))
	var heart := middle + turn * Vector3(0, 0, r + 0.06)
	for k in 12:
		b.tri(heart, rim[(k + 1) % 12], rim[k], INK, middle)
	for s: float in [-1.0, 1.0]:
		b.gem(middle + turn * Vector3(s * 0.135 * size, 0.07 * size, r + 0.07), (turn.z + Vector3.UP * 0.5).normalized(), 0.105 * size, RED)
	for k in 3:
		b.box(middle + turn * Vector3(0.0, (-0.13 - 0.085 * k) * size, r + 0.07 - 0.02 * k), Vector3(0.40 - 0.07 * k, 0.035, 0.03) * size, turn * Basis(Vector3.BACK, 0.4 if k % 2 else -0.4), thread)


## A Shroud on its feet. `left` and `right` are its hands, from the shoulder.
static func dancer(figures: Node, pose: Dictionary, cloth: Color, cut: Color, rope: Color, rim: Color, rim_width: float) -> ArrayMesh:
	var sheet := Block.new()
	var holes := Block.new()
	pose = pose.duplicate()
	pose.droop = 1.0 if float(pose.sway) <= 0.0 else -1.0
	_sheet(sheet, STAND, pose, cloth, cut, 1.0, 36, 1.0)
	for side: float in [-1.0, 1.0]:
		var hand: Vector3 = pose["left"] if side < 0.0 else pose["right"]
		var shoulder := _middle(1.84, pose) + _tilt(1.84, pose) * Vector3(side * 0.24, 0, 0)
		var wrist := shoulder + hand
		var elbow := shoulder + hand * 0.5 + Vector3(side * 0.06, -0.16, 0.05)
		_sleeve(sheet, holes, shoulder, elbow, wrist, cloth, cut, 0.72, pose.get("heads", true))
		if pose.has("bell") and side > 0.0:
			_handbell(holes, wrist + hand.normalized() * 0.2, hand.normalized())
	_rope(holes, 1.36, 0.27, pose, rope, 0.055)
	_rope(holes, 2.09, 0.22, pose, rope, 0.055)
	_rope(holes, 2.94, 0.12, pose, rope, 0.05)
	_face(holes, pose, STAND, 2.46, cloth)
	_seam(holes, pose, STAND, 0.95, 1.95, 5, cloth, [1.66])
	# What will not stay sewn in.
	for k in 6:
		var a := TAU * k / 6 + 0.5 + float(pose.get("twist", 0.0))
		var out := Vector3(cos(a), 0, sin(a))
		_tail(holes, _middle(0.05, pose) + out * 0.5 + Vector3.UP * 0.08, out, 0.5 + 0.12 * (k % 3), 0.25 * (1.0 if k % 2 else -1.0), FUR)
	_tail(holes, _middle(1.6, pose) + Vector3(0.10, 0, 0.34), Vector3(0.6, 0.1, 0.7).normalized(), 0.6, 0.3, FUR, 0.045)
	_tail(holes, _middle(1.1, pose) + Vector3(-0.1, 0, 0.30), Vector3(-0.5, 0.0, 0.8).normalized(), 0.55, -0.3, FUR, 0.045)
	return _bind(figures, sheet, holes, rim, rim_width)


## The line round it, and a paler one round that, so it stands out of the swarm.
static func _bind(figures: Node, sheet: Block, holes: Block, rim: Color, rim_width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var body: ShaderMaterial = figures.ink(Color.WHITE, rim, rim_width)
	if rim == INK:
		(body.next_pass as ShaderMaterial).next_pass = figures.rim(BONE, rim_width * 2.0)
	sheet.commit(mesh, body)
	holes.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


static func _handbell(b: Block, at: Vector3, out: Vector3) -> void:
	b.tube([at - out * 0.25, at, at + out * 0.1, at + out * 0.42, at + out * 0.52], [0.04, 0.05, 0.17, 0.25, 0.34], BONE, 8)
	b.tube([at + out * 0.50, at + out * 0.66], [0.07, 0.09], INK, 5)


## A body trussed for the sling: no arms, five ropes, both ends tied off.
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
	_face(holes, pose, TRUSS, 2.12, cloth)
	_seam(holes, pose, TRUSS, 0.2, 0.95, 4, cloth, [0.75])
	for k in 5:
		var a := TAU * k / 5
		var out := Vector3(cos(a), 0, sin(a))
		_tail(holes, out * 0.30 + Vector3.UP * (0.35 + 0.42 * (k % 3)), (out + Vector3.UP * 0.3).normalized(), 0.6, 0.3, FUR)
	_snout(holes, Vector3(0.30, 1.28, 0.22), Vector3(0.8, 0.2, 0.55).normalized(), 0.24)
	return _bind(figures, sheet, holes, rim, rim_width)


## The great Shroud: a hood with nothing in it but eyes over a rat's long jaw,
## and a robe torn into a train of strips.
static func great(figures: Node, cloth: Color, cut: Color, rope: Color, rim: Color, rim_width: float) -> ArrayMesh:
	var sheet := Block.new()
	var holes := Block.new()
	var pose := {"sway": 0.10, "bow": 0.16, "flare": 1.25, "twist": 0.3}
	var profile := [[0.00, 0.86], [0.14, 0.78], [0.45, 0.60], [0.85, 0.48], [1.22, 0.42], [1.55, 0.50], [1.72, 0.50], [1.84, 0.34],
		[1.92, 0.34], [2.08, 0.43], [2.26, 0.45], [2.44, 0.38], [2.62, 0.24], [2.80, 0.12], [2.98, 0.03]]
	_sheet(sheet, profile, pose, cloth, cut, 1.2, 64, 0.0, 0.95)
	var shoulder := _middle(1.62, pose)
	_sleeve(sheet, holes, shoulder + Vector3(0.36, 0, 0), shoulder + Vector3(0.74, -0.16, 0.26), shoulder + Vector3(0.84, 0.04, 0.52), cloth, cloth, 0.8)
	_sleeve(sheet, holes, shoulder + Vector3(-0.36, 0, 0), shoulder + Vector3(-0.66, -0.22, 0.34), shoulder + Vector3(0.28, -0.30, 0.66), cloth, cloth, 0.7)
	var h := 2.22
	var middle := _middle(h, pose)
	var turn := _tilt(h, pose)
	# The hood's mouth, deep and black, with a bone hem.
	var rim_in: Array[Vector3] = []
	var rim_out: Array[Vector3] = []
	for k in 12:
		var a := TAU * k / 12
		var at := Vector3(cos(a) * 0.30, sin(a) * 0.34 - 0.04, 0.40 - 0.10 * absf(cos(a)))
		rim_in.append(middle + turn * at)
		rim_out.append(middle + turn * (at * Vector3(1.26, 1.22, 1.0) + Vector3(0, 0.02, -0.01)))
	var deep := middle + turn * Vector3(0, 0, 0.46)
	for k in 12:
		holes.tri(deep, rim_in[(k + 1) % 12], rim_in[k], INK, middle)
		holes.quad(rim_in[k], rim_in[(k + 1) % 12], rim_out[(k + 1) % 12], rim_out[k], rope, middle)
	# Nothing in it but eyes, and thread where a mouth would be.
	for s: float in [-1.0, 1.0]:
		holes.gem(middle + turn * Vector3(s * 0.14, 0.07, 0.47), (turn.z + Vector3.UP * 0.6).normalized(), 0.12, RED)
	for k in 3:
		holes.box(middle + turn * Vector3(0, -0.15 - 0.10 * k, 0.48 - 0.015 * k), Vector3(0.44 - 0.09 * k, 0.04, 0.04), turn * Basis(Vector3.BACK, 0.35 if k % 2 else -0.35), rope)
	# Tears in the robe, and what lives behind them.
	for tear: Array in [[0.50, 0.9, 0.14], [-0.62, 1.2, 0.15], [0.05, 0.58, 0.18], [-0.7, 0.5, 0.15], [0.85, 0.45, 0.15]]:
		var up: float = tear[1]
		var r := _radius(profile, up) * 1.06
		var out := Vector3(sin(tear[0]), 0.0, cos(tear[0]))
		var at := _middle(up, pose) + _tilt(up, pose) * (out * r)
		var across := out.cross(Vector3.UP)
		holes.gem(at, out, tear[2] * 1.5, INK)
		for s: float in [-1.0, 1.0]:
			holes.gem(at + out * tear[2] * 0.8 + across * s * tear[2] * 0.6, (out + Vector3.UP * 0.6).normalized(), tear[2] * 0.42, RED)
	_rope(holes, 1.28, 0.43, pose, rope, 0.05)
	for k in 10:
		var a := TAU * k / 10
		var out := Vector3(cos(a), 0, sin(a))
		_tail(holes, out * 0.7 + Vector3.UP * 0.08, out, 0.7 + 0.2 * (k % 3), 0.28 * (1.0 if k % 2 else -1.0), FUR, 0.06)
	return _bind(figures, sheet, holes, rim, rim_width)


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


## The drawings of the dance, in order, and the two of the bell-ringer.
static func poses() -> Array:
	return [
		{"sway": 0.62, "bow": 0.05, "twist": 0.25, "flare": 1.0, "left": Vector3(-0.62, 0.62, 0.12), "right": Vector3(0.80, -0.06, 0.20)},
		{"sway": 0.20, "bow": -0.12, "twist": 0.75, "flare": 1.25, "left": Vector3(-0.52, 0.86, 0.05), "right": Vector3(0.52, 0.86, 0.05)},
		{"sway": -0.62, "bow": 0.05, "twist": -0.25, "flare": 1.0, "left": Vector3(-0.80, -0.06, 0.20), "right": Vector3(0.62, 0.62, 0.12)},
		{"sway": -0.16, "bow": 0.55, "twist": -0.7, "flare": 1.12, "left": Vector3(-0.78, 0.10, 0.40), "right": Vector3(0.78, 0.10, 0.40)},
	]


static func ringers() -> Array:
	return [
		{"sway": 0.30, "bow": -0.20, "twist": 0.3, "flare": 1.1, "left": Vector3(-0.62, 0.40, 0.2), "right": Vector3(0.34, 1.02, 0.1), "bell": true, "heads": false},
		{"sway": -0.35, "bow": 0.40, "twist": -0.3, "flare": 1.0, "left": Vector3(-0.72, 0.10, 0.2), "right": Vector3(0.55, -0.12, 0.72), "bell": true, "heads": false},
	]
