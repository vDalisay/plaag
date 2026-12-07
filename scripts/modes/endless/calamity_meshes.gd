extends RefCounted
## The calamities, cut as blocks: a star with its hair on fire, locusts and the
## roofs they leave, hounds and riders in profile. What is flat is cut to be held
## up to the page: X runs along it, Y up it, Z at whoever looks.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
## The camera looks down at this much; a flat thing leans back to face it.
const PITCH := deg_to_rad(62.0)

static var _cache := {}


static func clear_cache() -> void:
	_cache.clear()


static func cached(key: String, make: Callable) -> ArrayMesh:
	if not _cache.has(key):
		_cache[key] = make.call() as ArrayMesh
	return _cache[key] as ArrayMesh


## A frame that holds a flat thing up to the page, turned `turn` in its own plane.
static func facing(turn := 0.0) -> Basis:
	return Basis(Vector3.RIGHT, -PITCH) * Basis(Vector3.BACK, turn)


## Where the page's own right and up lie.
static func on_page(right: float, up: float) -> Vector3:
	return Vector3(right, up * cos(PITCH), -up * sin(PITCH))


# ------------------------------------------------------------------ cutting
## A shape of the page's plane, `deep` thick.
static func plate(b: RefCounted, shape: PackedVector2Array, deep: float, ink: Color, z := 0.0) -> void:
	var cuts := Geometry2D.triangulate_polygon(shape)
	if cuts.is_empty():
		return
	var front := z + deep * 0.5
	var back := z - deep * 0.5
	for i in range(0, cuts.size(), 3):
		var p := [shape[cuts[i]], shape[cuts[i + 1]], shape[cuts[i + 2]]]
		b.tri(Vector3(p[0].x, p[0].y, front), Vector3(p[1].x, p[1].y, front), Vector3(p[2].x, p[2].y, front), ink, Vector3(p[0].x, p[0].y, z - 99.0))
		b.tri(Vector3(p[0].x, p[0].y, back), Vector3(p[1].x, p[1].y, back), Vector3(p[2].x, p[2].y, back), ink, Vector3(p[0].x, p[0].y, z + 99.0))
	var clockwise := Geometry2D.is_polygon_clockwise(shape)
	for i in shape.size():
		var p := shape[i]
		var q := shape[(i + 1) % shape.size()]
		var out := (q - p).orthogonal().normalized() * (-1.0 if clockwise else 1.0)
		# Away from inside, whichever way the shape was drawn.
		if Geometry2D.is_point_in_polygon((p + q) * 0.5 + out * 0.01, shape):
			out = -out
		var m := (p + q) * 0.5 - out * 5.0
		b.quad(Vector3(p.x, p.y, front), Vector3(q.x, q.y, front), Vector3(q.x, q.y, back), Vector3(p.x, p.y, back), ink, Vector3(m.x, m.y, z))


## A stroke of the brush through `path`, as wide as it says at each point.
static func stroke(path: Array, widths: Array) -> PackedVector2Array:
	var fine: Array[Vector2] = []
	var wide: Array[float] = []
	for i in path.size() - 1:
		var a: Vector2 = path[maxi(i - 1, 0)]
		var d: Vector2 = path[mini(i + 2, path.size() - 1)]
		for j in 4:
			fine.append((path[i] as Vector2).cubic_interpolate(path[i + 1], a, d, j / 4.0))
			wide.append(lerpf(widths[i], widths[i + 1], j / 4.0))
	fine.append(path[-1])
	wide.append(widths[-1])
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in fine.size():
		var along := (fine[mini(i + 1, fine.size() - 1)] - fine[maxi(i - 1, 0)]).normalized()
		var side := along.orthogonal() * wide[i] * 0.5
		left.append(fine[i] + side)
		right.append(fine[i] - side)
	right.reverse()
	left.append_array(right)
	return left


static func _lay(b: RefCounted, path: Array, widths: Array, deep: float, ink: Color, z := 0.0) -> void:
	# A stroke that bends on itself is laid in pieces, so that it can always be cut.
	var shape := stroke(path, widths)
	if Geometry2D.triangulate_polygon(shape).size():
		plate(b, shape, deep, ink, z)
		return
	for i in path.size() - 1:
		plate(b, stroke([path[i], (path[i] + path[i + 1]) * 0.5, path[i + 1]], [widths[i], (widths[i] + widths[i + 1]) * 0.5, widths[i + 1]]), deep, ink, z)


## A black stroke on a wider white one, so that each lies on the one behind it.
static func _cut_out(b: RefCounted, path: Array, widths: Array, deep: float, z := 0.0, rim := 0.11) -> void:
	var shape := stroke(path, widths)
	if Geometry2D.triangulate_polygon(shape).is_empty():
		_lay(b, path, widths, deep, INK, z)
		return
	plate(b, shape, deep, INK, z)
	for ring in Geometry2D.offset_polygon(shape, rim, Geometry2D.JOIN_MITER):
		if not Geometry2D.is_polygon_clockwise(ring):
			plate(b, ring, 0.03, BONE, z + deep * 0.5 - 0.035)


## The same block turned over, for what goes the other way.
static func mirrored(mesh: ArrayMesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var points: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for k in points.size():
			points[k].x = -points[k].x
			normals[k].x = -normals[k].x
		a[Mesh.ARRAY_VERTEX] = points
		a[Mesh.ARRAY_NORMAL] = normals
		var index: Variant = a[Mesh.ARRAY_INDEX]
		if index is PackedInt32Array and not (index as PackedInt32Array).is_empty():
			var turned: PackedInt32Array = index
			for k in range(0, turned.size(), 3):
				var keep := turned[k]
				turned[k] = turned[k + 1]
				turned[k + 1] = keep
			a[Mesh.ARRAY_INDEX] = turned
		else:
			for which: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR]:
				var row: Variant = a[which]
				for k in range(0, points.size(), 3):
					var keep: Variant = row[k]
					row[k] = row[k + 1]
					row[k + 1] = keep
				a[which] = row
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(s, mesh.surface_get_material(s))
	return out


static func _bind(figures: Node, parts: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for row: Array in parts:
		row[0].commit(mesh, figures.ink(Color.WHITE, row[1], row[2]))
	return mesh


# ------------------------------------------------------------------ The Blazing Star
## The star itself, flying along +X with its hair behind it. One of three drawings.
static func comet(figures: Node, drawing: int) -> ArrayMesh:
	var hair := Shrouds.Block.new()
	var lick := Shrouds.Block.new()
	var rays := Shrouds.Block.new()
	var heart := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 71 + drawing
	# Hair: long tongues, the outer ones shorter, every one bent its own way.
	for k in 13:
		var u := k / 12.0 * 2.0 - 1.0
		var long := lerpf(15.0, 7.0, absf(u)) * rng.randf_range(0.8, 1.15)
		var spread := u * 1.5
		var wave := 0.55 * (1.0 if (k + drawing) % 2 else -1.0)
		var path := [Vector2(0.1, spread * 0.75), Vector2(-long * 0.25, spread * 1.25 + wave * 0.35), Vector2(-long * 0.55, spread * 1.35 - wave), Vector2(-long * 0.8, spread * 1.6 + wave * 0.7), Vector2(-long, spread * 2.0)]
		_lay(hair, path, [1.0, 0.95, 0.62, 0.32, 0.03], 0.30, INK, -0.2 - 0.05 * (k % 3))
		if k % 2 == 0:
			var tint := RED if k % 4 == 0 else BONE
			_lay(lick, path.slice(0, 4), [0.42, 0.40, 0.24, 0.03], 0.16, tint, 0.14)
	# Sparks thrown off it.
	for k in 14:
		var at := Vector2(-rng.randf_range(2.0, 13.0), rng.randf_range(-3.4, 3.4))
		var s := rng.randf_range(0.14, 0.34)
		plate(lick, PackedVector2Array([at + Vector2(s * 1.8, 0), at + Vector2(0, s * 0.6), at + Vector2(-s * 1.2, 0), at + Vector2(0, -s * 0.6)]), 0.12, RED if k % 3 else INK, 0.1)
	# The star: rays by turns straight and burning.
	for k in 16:
		var a := TAU * (k + 0.5 * (drawing % 2)) / 16.0
		var out := Vector2(cos(a), sin(a))
		var side := out.orthogonal()
		var long := (3.1 if k % 2 == 0 else 2.2) * rng.randf_range(0.92, 1.08)
		if k % 2 == 0:
			plate(rays, PackedVector2Array([out * 0.9 + side * 0.40, out * long, out * 0.9 - side * 0.40]), 0.42, BONE, 0.2)
		else:
			_lay(rays, [out * 0.9, out * (long * 0.55) + side * 0.22, out * (long * 0.8) - side * 0.16, out * long + side * 0.1], [0.62, 0.42, 0.26, 0.02], 0.36, RED, 0.16)
	var disc := PackedVector2Array()
	for k in 22:
		disc.append(Vector2.from_angle(TAU * k / 22) * 1.28 * rng.randf_range(0.97, 1.03))
	plate(heart, disc, 0.6, INK, 0.35)
	# Cracks of fire across its face, and the ones that look like one.
	for row: Array in [[Vector2(-0.85, 0.25), Vector2(-0.3, 0.42), Vector2(-0.12, 0.2), Vector2(0.3, 0.5), Vector2(0.9, 0.35)], [Vector2(-0.6, -0.55), Vector2(-0.2, -0.3), Vector2(0.15, -0.6), Vector2(0.7, -0.35)], [Vector2(0.0, 0.2), Vector2(0.12, -0.1), Vector2(-0.05, -0.3)]]:
		var w := []
		for k in row.size():
			w.append(0.04 if k in [0, row.size() - 1] else 0.17)
		_lay(heart, row, w, 0.1, RED, 0.68)
	for k in 5:
		var a := 2.2 + 0.34 * k
		_lay(heart, [Vector2.from_angle(a) * 1.16, Vector2.from_angle(a) * 0.98 + Vector2(0.05, 0), Vector2.from_angle(a) * 0.72], [0.14, 0.10, 0.01], 0.1, BONE, 0.68)
	return _bind(figures, [[hair, BONE, 0.10], [lick, INK, 0.0], [rays, INK, 0.10], [heart, BONE, 0.10]])


## What lies in the hole it made: a black stone, split, still burning inside.
static func fallen_star(figures: Node) -> ArrayMesh:
	var stone := Shrouds.Block.new()
	var fire := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var rings: Array = []
	for row: Array in [[-0.5, 1.5], [0.25, 1.72], [0.9, 1.5], [1.5, 0.98], [1.85, 0.35]]:
		var ring: Array[Vector3] = []
		for k in 11:
			var a := TAU * (k + rng.randf_range(-0.2, 0.2)) / 11
			var r: float = row[1] * rng.randf_range(0.84, 1.14)
			ring.append(Vector3(cos(a) * r, row[0] + rng.randf_range(-0.1, 0.1), sin(a) * r))
		rings.append(ring)
	for i in rings.size() - 1:
		for k in 11:
			var lit := k in [5, 6, 7] and i >= 1
			stone.quad(rings[i][k], rings[i][(k + 1) % 11], rings[i + 1][(k + 1) % 11], rings[i + 1][k], FUR if lit and k == 6 else INK, Vector3(0, 0.5, 0))
	for k in 11:
		stone.tri(rings[-1][k], rings[-1][(k + 1) % 11], Vector3(0, 1.95, 0), INK, Vector3.ZERO)
	# Splits down its sides, red.
	for k in [0, 2, 3, 5, 7, 9]:
		for i in 3:
			var a: Vector3 = rings[i][k] * 1.02
			var c: Vector3 = rings[i + 1][(k + (1 if i % 2 else 0)) % 11] * 1.02
			var side: Vector3 = (c - a).cross(a - Vector3(0, 0.5, 0)).normalized() * [0.20, 0.15, 0.09, 0.02][i]
			fire.quad(a + side, a - side, c - side * 0.6, c + side * 0.6, RED, Vector3(0, 0.4, 0))
	return _bind(figures, [[stone, BONE, 0.09], [fire, INK, 0.0]])


## A flame of three tongues that stands up the page, one of three drawings.
static func flame(figures: Node, drawing: int) -> ArrayMesh:
	var out := Shrouds.Block.new()
	var inner := Shrouds.Block.new()
	for k in 3:
		var x: float = [-0.42, 0.0, 0.45][k]
		var tall: float = [1.05, 1.8, 1.25][(k + drawing) % 3]
		var w: float = [0.32, -0.28, 0.2][(k + drawing) % 3]
		var path := [Vector2(x * 0.7, -0.15), Vector2(x - w * 0.35, tall * 0.3), Vector2(x + w * 0.6, tall * 0.65), Vector2(x - w * 0.2, tall)]
		_lay(out, path, [0.42, 0.66, 0.34, 0.02], 0.24, RED, 0.03 * k)
		_lay(inner, path.slice(0, 3), [0.16, 0.26, 0.02], 0.1, BONE, 0.16 + 0.03 * k)
	return _bind(figures, [[out, INK, 0.07], [inner, INK, 0.0]])


## A shadow on the ground, all hatching, one across. Along X it is torn.
static func shade(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var rows := 17
	for k in rows:
		var y := (k + 0.5) / rows * 2.0 - 1.0
		var half := sqrt(maxf(0.0, 1.0 - y * y))
		var x0 := -half * rng.randf_range(0.86, 1.06)
		var x1 := half * rng.randf_range(0.86, 1.06)
		var w := 0.046 * (1.0 - 0.35 * absf(y)) * rng.randf_range(0.8, 1.15)
		# Cut slantwise, as a knife holds it.
		var slant := 0.18
		b.quad(Vector3(x0, 0, y - slant * x0), Vector3(x0 * 0.6, 0, y - w - slant * x0 * 0.6), Vector3(x0 * 0.6, 0, y + w - slant * x0 * 0.6), Vector3(x0, 0, y + 0.004 - slant * x0), INK, Vector3(0, -9, 0))
		b.quad(Vector3(x0 * 0.6, 0, y - w - slant * x0 * 0.6), Vector3(x1 * 0.6, 0, y - w - slant * x1 * 0.6), Vector3(x1 * 0.6, 0, y + w - slant * x1 * 0.6), Vector3(x0 * 0.6, 0, y + w - slant * x0 * 0.6), INK, Vector3(0, -9, 0))
		b.quad(Vector3(x1 * 0.6, 0, y - w - slant * x1 * 0.6), Vector3(x1, 0, y - slant * x1), Vector3(x1, 0, y + 0.004 - slant * x1), Vector3(x1 * 0.6, 0, y + w - slant * x1 * 0.6), INK, Vector3(0, -9, 0))
	return _bind(figures, [[b, INK, 0.0]])


# ------------------------------------------------------------------ Locusts
## Seen from above, flying along +X, on the page's plane: a black body between pale
## wings, spread, or swept back along it.
static func locust(figures: Node, drawing: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var wing := Shrouds.Block.new()
	var cuts := Shrouds.Block.new()
	var fore: Array = [Vector2(0.22, 0.06), Vector2(0.34, 0.30), Vector2(0.20, 0.92), Vector2(0.02, 1.02), Vector2(-0.06, 0.86), Vector2(0.02, 0.08)]
	var hind: Array = [Vector2(0.06, 0.06), Vector2(0.02, 0.52), Vector2(-0.22, 0.86), Vector2(-0.46, 0.84), Vector2(-0.52, 0.58), Vector2(-0.26, 0.08)]
	if drawing == 1:
		fore = [Vector2(0.22, 0.06), Vector2(0.16, 0.26), Vector2(-0.44, 0.66), Vector2(-0.66, 0.66), Vector2(-0.66, 0.54), Vector2(-0.10, 0.10)]
		hind = [Vector2(-0.02, 0.06), Vector2(-0.26, 0.26), Vector2(-0.74, 0.40), Vector2(-0.92, 0.28), Vector2(-0.84, 0.16), Vector2(-0.30, 0.06)]
	for side: float in [-1.0, 1.0]:
		for row: Array in [[hind, -0.06], [fore, 0.0]]:
			var shape := PackedVector2Array()
			for p: Vector2 in row[0]:
				shape.append(Vector2(p.x, p.y * side))
			plate(wing, shape, 0.04, BONE, row[1])
			for k: int in [2, 4]:
				var root := (shape[0] + shape[5]) * 0.5
				_lay(cuts, [root, root.lerp(shape[k], 0.5), root.lerp(shape[k], 0.86)], [0.05, 0.045, 0.01], 0.02, INK, float(row[1]) + 0.03)
		# The jumping leg, cocked.
		_lay(b, [Vector2(-0.16, 0.10 * side), Vector2(-0.52, 0.26 * side), Vector2(-0.96, 0.10 * side)], [0.10, 0.10, 0.03], 0.06, INK, 0.06)
		_lay(b, [Vector2(0.46, 0.04 * side), Vector2(0.70, 0.20 * side), Vector2(1.0, 0.24 * side)], [0.05, 0.04, 0.02], 0.05, INK, 0.04)
	_lay(b, [Vector2(-0.84, 0), Vector2(-0.3, 0), Vector2(0.2, 0), Vector2(0.56, 0)], [0.05, 0.22, 0.28, 0.22], 0.14, INK, 0.08)
	for k in 3:
		var x := -0.50 + 0.20 * k
		_lay(cuts, [Vector2(x, -0.08), Vector2(x + 0.03, 0.0), Vector2(x, 0.08)], [0.01, 0.06, 0.01], 0.02, BONE, 0.17)
	return _bind(figures, [[wing, INK, 0.055], [b, INK, 0.0], [cuts, INK, 0.0]])


## A roof without its thatch, in a box two wide, two deep and one high: a black
## hole under rafters, with a rag of straw left along the ridge and the eaves.
static func bare_roof(figures: Node) -> ArrayMesh:
	var dark := Shrouds.Block.new()
	var wood := Shrouds.Block.new()
	var straw := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for side: float in [-1.0, 1.0]:
		var at := func(x: float, u: float, lift := 0.0) -> Vector3:
			return Vector3(x, u + lift, side * (1.0 - u) + lift * side * 0.6)
		var edge: Array[Vector2] = []
		for k in 13:
			edge.append(Vector2(lerpf(-0.95, 0.95, k / 12.0), 0.06 + rng.randf_range(0.0, 0.10)))
		var top: Array[Vector2] = []
		for k in 13:
			top.append(Vector2(lerpf(-0.95, 0.95, k / 12.0), 0.97 - rng.randf_range(0.0, 0.10)))
		for k in 12:
			dark.quad(at.call(edge[k].x, edge[k].y), at.call(edge[k + 1].x, edge[k + 1].y), at.call(top[k + 1].x, top[k + 1].y), at.call(top[k].x, top[k].y), INK, Vector3(0, -9, -side * 9))
			# What straw is left hangs off it in tufts.
			if rng.randf() < 0.6:
				var x := edge[k].x
				straw.tri(at.call(x, edge[k].y + rng.randf_range(0.05, 0.16), 0.02), at.call(x + 0.05, -0.06, 0.03), at.call(x + 0.13, edge[k].y, 0.02), LINEN, Vector3(0, -9, -side * 9))
			if rng.randf() < 0.6:
				var x := top[k].x
				straw.tri(at.call(x, 1.02, 0.03), at.call(x + 0.06, top[k].y - rng.randf_range(0.06, 0.2), 0.02), at.call(x + 0.14, 1.02, 0.03), LINEN, Vector3(0, -9, -side * 9))
		for k in 8:
			var x := lerpf(-0.86, 0.86, k / 7.0)
			var bent := rng.randf_range(-0.04, 0.04)
			var low := 0.0 if k % 3 else rng.randf_range(0.2, 0.45)
			var w := 0.026
			wood.quad(at.call(x - w, low, 0.02), at.call(x + w, low, 0.02), at.call(x + bent + w, 1.02, 0.02), at.call(x + bent - w, 1.02, 0.02), BONE, Vector3(0, -9, -side * 9))
		for u: float in [0.30, 0.64]:
			wood.quad(at.call(-0.88, u - 0.022, 0.035), at.call(0.88, u + rng.randf_range(-0.03, 0.03) - 0.022, 0.035), at.call(0.88, u + 0.022, 0.035), at.call(-0.88, u + 0.022, 0.035), LINEN, Vector3(0, -9, -side * 9))
	return _bind(figures, [[dark, BONE, 0.0], [wood, INK, 0.0], [straw, INK, 0.0]])


# ------------------------------------------------------------------ Saint Vitus' Dance
## One who cannot stop, facing the page: hands up, one knee across, in a black
## shirt. One of two drawings, the second of them in the air.
static func dancer(figures: Node, drawing: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var cuts := Shrouds.Block.new()
	var up := 0.16 * drawing
	# The leg they stand on, or come down on.
	_cut_out(b, [Vector2(-0.10, 0.72 + up), Vector2(-0.20 - 0.05 * drawing, 0.36 + up * 0.6), Vector2(-0.10 - 0.14 * drawing, 0.02 + up * 0.3), Vector2(-0.28 - 0.14 * drawing, -0.05 + up * 0.2)], [0.30, 0.21, 0.15, 0.07], 0.10, -0.06, 0.075)
	# The one that kicks.
	_cut_out(b, [Vector2(0.12, 0.74 + up), Vector2(0.52, 0.72 + up * 2.2), Vector2(0.50 + 0.22 * drawing, 0.30 + up * 2.4), Vector2(0.70 + 0.24 * drawing, 0.22 + up * 2.8)], [0.30, 0.23, 0.15, 0.07], 0.10, 0.10, 0.075)
	# Arms thrown up, the hands loose.
	for side: float in [-1.0, 1.0]:
		var high := 0.14 * (drawing if side > 0.0 else 1 - drawing)
		_cut_out(b, [Vector2(0.18 * side, 1.40 + up), Vector2(0.50 * side, 1.50 + up + high), Vector2(0.62 * side, 1.86 + up + high), Vector2(0.76 * side, 2.10 + up + high)], [0.30, 0.24, 0.16, 0.07], 0.10, 0.02, 0.075)
	# The shirt, its hem torn and flying.
	var hem := 0.16 * (1.0 - 2.0 * drawing)
	var shirt := PackedVector2Array([Vector2(-0.30, 1.52 + up), Vector2(0.30, 1.52 + up), Vector2(0.27, 1.12 + up), Vector2(0.46 + hem, 0.62 + up), Vector2(0.26 + hem, 0.70 + up), Vector2(0.16 + hem, 0.50 + up),
		Vector2(0.00 + hem, 0.68 + up), Vector2(-0.16 + hem, 0.46 + up), Vector2(-0.26 + hem, 0.66 + up), Vector2(-0.46 + hem, 0.56 + up), Vector2(-0.26, 1.12 + up)])
	plate(b, shirt, 0.16, INK, 0.04)
	for ring in Geometry2D.offset_polygon(shirt, 0.075, Geometry2D.JOIN_MITER):
		plate(b, ring, 0.03, BONE, 0.04 + 0.05)
	for row: Array in [[-0.16, -0.24], [0.0, 0.02], [0.16, 0.26]]:
		_lay(cuts, [Vector2(row[0], 1.32 + up), Vector2(row[0] * 1.1 + hem * 0.2, 1.0 + up), Vector2(row[1] + hem * 0.8, 0.74 + up)], [0.01, 0.065, 0.01], 0.02, BONE, 0.14)
	# A head thrown back: all face, and the face is a mouth.
	var head := PackedVector2Array()
	for k in 14:
		head.append(Vector2(0.05 - 0.10 * drawing, 1.80 + up) + Vector2.from_angle(TAU * k / 14) * Vector2(0.25, 0.29))
	plate(b, head, 0.18, BONE, 0.14)
	for ring in Geometry2D.offset_polygon(head, 0.05):
		plate(b, ring, 0.10, INK, 0.14)
	var mid := Vector2(0.05 - 0.10 * drawing, 1.80 + up)
	for side: float in [-1.0, 1.0]:
		_lay(cuts, [mid + Vector2(0.05 * side, 0.09), mid + Vector2(0.10 * side, 0.07), mid + Vector2(0.16 * side, 0.09)], [0.03, 0.10, 0.03], 0.02, INK, 0.25)
	_lay(cuts, [mid + Vector2(-0.07, -0.11), mid + Vector2(0.0, -0.13), mid + Vector2(0.07, -0.11)], [0.06, 0.15, 0.06], 0.02, INK, 0.25)
	return _bind(figures, [[b, INK, 0.0], [cuts, INK, 0.0]])


## Two arms with hold of one another, one long.
static func clasp(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	_cut_out(b, [Vector2(-0.06, 0.0), Vector2(0.5, -0.03), Vector2(1.06, 0.0)], [0.13, 0.17, 0.13], 0.06, 0.0, 0.065)
	return _bind(figures, [[b, INK, 0.0]])


# ------------------------------------------------------------------ The Wild Hunt
## hind, hind, fore, fore: hip to knee to foot, for each of four drawings.
const GALLOP := [
	[[Vector2(-0.35, -0.42), Vector2(-0.95, -0.72)], [Vector2(-0.20, -0.45), Vector2(-0.70, -0.85)], [Vector2(0.42, -0.30), Vector2(0.98, -0.48)], [Vector2(0.30, -0.40), Vector2(0.80, -0.70)]],
	[[Vector2(-0.05, -0.45), Vector2(-0.35, -0.92)], [Vector2(-0.25, -0.45), Vector2(-0.55, -0.80)], [Vector2(0.22, -0.45), Vector2(0.18, -0.95)], [Vector2(0.35, -0.38), Vector2(0.50, -0.85)]],
	[[Vector2(0.28, -0.35), Vector2(0.42, -0.72)], [Vector2(0.15, -0.42), Vector2(0.22, -0.85)], [Vector2(-0.10, -0.42), Vector2(-0.48, -0.62)], [Vector2(0.02, -0.45), Vector2(-0.30, -0.80)]],
	[[Vector2(0.18, -0.42), Vector2(0.30, -0.95)], [Vector2(0.02, -0.46), Vector2(-0.05, -0.95)], [Vector2(0.30, -0.22), Vector2(0.30, -0.60)], [Vector2(0.40, -0.18), Vector2(0.55, -0.48)]],
]
const ARCH := [-0.04, 0.02, 0.14, 0.04]


static func _beast(b: RefCounted, cuts: RefCounted, drawing: int, size: float, off: Vector2, hound: bool) -> void:
	var arch: float = ARCH[drawing] * size
	var long := 1.0 if hound else 1.12
	var put := func(x: float, y: float) -> Vector2:
		return off + Vector2(x * long, y) * size
	var legs: Array = GALLOP[drawing]
	for k in 4:
		var hip := Vector2(-0.72, 0.98) if k < 2 else Vector2(0.62, 0.92)
		var thick := (0.36 if hound else 0.42) if k < 2 else (0.28 if hound else 0.34)
		var knee: Vector2 = hip + legs[k][0]
		var foot: Vector2 = hip + legs[k][1]
		_lay(b, [put.call(hip.x, hip.y), put.call(knee.x, knee.y), put.call(foot.x, foot.y), put.call(foot.x + 0.13, foot.y - 0.02)], [thick * size, 0.15 * size, 0.09 * size, 0.06 * size], 0.16, BONE, 0.10 if k % 2 else -0.10)
	_lay(b, [put.call(-0.92, 1.06), put.call(-0.35, 1.04) + Vector2(0, arch), put.call(0.15, 0.98) + Vector2(0, arch * 0.8), put.call(0.62, 1.0), put.call(0.86, 1.06)], [0.30 * size, 0.36 * size, 0.46 * size, 0.60 * size, 0.34 * size], 0.30, BONE)
	if hound:
		_lay(b, [put.call(0.66, 1.08), put.call(1.02, 1.30), put.call(1.36, 1.34), put.call(1.66, 1.24), put.call(1.98, 1.14)], [0.44 * size, 0.30 * size, 0.30 * size, 0.18 * size, 0.07 * size], 0.26, BONE)
		_lay(b, [put.call(1.34, 1.20), put.call(1.58, 1.02), put.call(1.82, 0.92)], [0.14 * size, 0.10 * size, 0.02 * size], 0.2, BONE)
		_lay(b, [put.call(1.24, 1.44), put.call(1.02, 1.62), put.call(0.78, 1.60)], [0.16 * size, 0.16 * size, 0.02 * size], 0.3, BONE)
		_lay(b, [put.call(-0.86, 1.10), put.call(-1.2, 1.34), put.call(-1.52, 1.36), put.call(-1.80, 1.62)], [0.14 * size, 0.11 * size, 0.08 * size, 0.01 * size], 0.14, BONE)
		_lay(cuts, [put.call(1.42, 1.35), put.call(1.52, 1.36)], [0.11 * size, 0.09 * size], 0.1, RED, 0.16)
		_lay(cuts, [put.call(1.44, 1.16), put.call(1.66, 1.10), put.call(1.90, 1.09)], [0.04 * size, 0.07 * size, 0.01 * size], 0.1, RED, 0.15)
	else:
		_lay(b, [put.call(0.60, 1.10), put.call(0.92, 1.50), put.call(1.18, 1.74), put.call(1.46, 1.60), put.call(1.72, 1.36)], [0.56 * size, 0.40 * size, 0.34 * size, 0.26 * size, 0.16 * size], 0.26, BONE)
		_lay(b, [put.call(1.16, 1.84), put.call(1.14, 2.06)], [0.12 * size, 0.01], 0.2, BONE)
		_lay(b, [put.call(-0.90, 1.16), put.call(-1.28, 1.20), put.call(-1.66, 0.98), put.call(-2.05, 1.06)], [0.20 * size, 0.30 * size, 0.22 * size, 0.02 * size], 0.2, BONE)
		_lay(cuts, [put.call(1.28, 1.64), put.call(1.40, 1.62)], [0.11 * size, 0.07 * size], 0.1, RED, 0.16)
		# The mane flies.
		for k in 5:
			var u := k / 4.0
			var x := lerpf(0.66, 1.12, u)
			var y := lerpf(1.42, 1.94, u)
			_lay(cuts, [put.call(x, y), put.call(x - 0.28, y + 0.10 + 0.05 * ((k + drawing) % 2)), put.call(x - 0.58, y + 0.02 + 0.12 * ((k + drawing) % 2))], [0.16 * size, 0.12 * size, 0.01], 0.2, INK, 0.05)
	# Shade, cut on the belly and the haunch.
	for k in 7:
		var x := -0.75 + 0.22 * k
		var y := 0.80 + 0.03 * absf(k - 3) + arch * 0.6
		_lay(cuts, [put.call(x, y), put.call(x + 0.05, y + 0.12), put.call(x + 0.15, y + 0.22 + 0.05 * (k % 2))], [0.07 * size, 0.055 * size, 0.005], 0.08, INK, 0.16)


## Rags of itself that it runs out of.
static func _wake(b: RefCounted, size: float, off: Vector2, drawing: int, from: float) -> void:
	for k in 3:
		var y := 0.55 + 0.42 * k
		var x := from + 0.16 * ((k * 2) % 3)
		var long := 1.0 + 0.4 * ((k + drawing) % 3)
		var w := 0.12 if (k + drawing) % 2 else -0.12
		_lay(b, [off + Vector2(x, y) * size, off + Vector2(x - long * 0.4, y + w) * size, off + Vector2(x - long * 0.75, y - w) * size, off + Vector2(x - long, y + w * 0.5) * size], [0.02, 0.13 * size, 0.09 * size, 0.005], 0.08, BONE, -0.2)


static func hound(figures: Node, drawing: int) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var cuts := Shrouds.Block.new()
	_beast(b, cuts, drawing, 1.0, Vector2.ZERO, true)
	_wake(b, 1.0, Vector2.ZERO, drawing, -1.5)
	return _bind(figures, [[b, INK, 0.075], [cuts, INK, 0.0]])


## A hooded rider on a pale horse. The first of them is horned, and blows a horn.
static func rider(figures: Node, drawing: int, horned: bool) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var man := Shrouds.Block.new()
	var cuts := Shrouds.Block.new()
	var s := 1.55
	_beast(b, cuts, drawing, s, Vector2.ZERO, false)
	var lift: float = [0.0, 0.08, 0.16, 0.06][drawing]
	var seat := Vector2(0.0, 1.9 + lift)
	# A cloak that goes back in three torn tongues.
	for k in 3:
		var w := 0.16 * (1.0 if (k + drawing) % 2 else -1.0)
		_cut_out(man, [seat + Vector2(0.28, 1.25 - 0.25 * k), seat + Vector2(-0.5, 1.15 - 0.36 * k + w), seat + Vector2(-1.25, 1.1 - 0.42 * k - w), seat + Vector2(-2.1 - 0.25 * ((k + drawing) % 3), 1.0 - 0.45 * k + w * 1.5)], [0.6, 0.7, 0.5, 0.03], 0.16, -0.16 - 0.04 * k)
		for j in 2:
			var y := 1.15 - 0.36 * k + 0.12 - 0.22 * j
			_lay(cuts, [seat + Vector2(-0.25, y + 0.05), seat + Vector2(-0.8, y - 0.06 + w * 0.6), seat + Vector2(-1.4 - 0.2 * j, y - 0.10 - w)], [0.01, 0.075, 0.005], 0.02, BONE, -0.07 - 0.04 * k)
	_cut_out(man, [seat + Vector2(-0.12, -0.25), seat + Vector2(0.0, 0.45), seat + Vector2(0.26, 1.1), seat + Vector2(0.42, 1.45)], [0.85, 0.72, 0.62, 0.34], 0.34)
	_cut_out(man, [seat + Vector2(0.0, 0.1), seat + Vector2(0.40, -0.35), seat + Vector2(0.30, -0.95), seat + Vector2(0.52, -1.06)], [0.46, 0.34, 0.20, 0.12], 0.3, 0.16)
	# The hood, bent over what it hunts.
	_cut_out(man, [seat + Vector2(0.12, 1.35), seat + Vector2(0.42, 1.78), seat + Vector2(0.82, 1.74), seat + Vector2(1.02, 1.50)], [0.30, 0.62, 0.46, 0.06], 0.36)
	_cut_out(man, [seat + Vector2(0.30, 1.95), seat + Vector2(-0.05, 2.12), seat + Vector2(-0.42, 2.02)], [0.30, 0.18, 0.01], 0.2)
	_lay(cuts, [seat + Vector2(0.70, 1.66), seat + Vector2(0.86, 1.58)], [0.13, 0.05], 0.1, RED, 0.22)
	for k in 4:
		_lay(cuts, [seat + Vector2(-0.18 + 0.16 * k, 0.1 + 0.18 * k), seat + Vector2(-0.12 + 0.16 * k, 0.5 + 0.18 * k), seat + Vector2(0.02 + 0.15 * k, 0.85 + 0.16 * k)], [0.01, 0.07, 0.01], 0.08, BONE, 0.2)
	if horned:
		for side: float in [0.0, 1.0]:
			var base := seat + Vector2(0.42 - 0.18 * side, 2.0)
			_lay(man, [base, base + Vector2(-0.12 - 0.2 * side, 0.6), base + Vector2(0.10 - 0.5 * side, 1.15), base + Vector2(0.36 - 0.85 * side, 1.75)], [0.17, 0.15, 0.12, 0.02], 0.16, BONE, 0.1 - 0.2 * side)
			for k in 3:
				var at := base + Vector2(-0.10 - 0.16 * side + 0.12 * k * (1.0 - 1.7 * side), 0.5 + 0.38 * k)
				_lay(man, [at, at + Vector2(0.30 - 0.62 * side, 0.18), at + Vector2(0.46 - 0.94 * side, 0.50)], [0.12, 0.09, 0.01], 0.14, BONE, 0.1 - 0.2 * side)
		# The horn at its mouth.
		_lay(man, [seat + Vector2(0.98, 1.50), seat + Vector2(1.45, 1.36), seat + Vector2(1.80, 1.56), seat + Vector2(2.02, 1.98)], [0.07, 0.15, 0.26, 0.46], 0.2, BONE, 0.2)
		_cut_out(man, [seat + Vector2(0.36, 1.12), seat + Vector2(0.95, 0.92), seat + Vector2(1.38, 1.26)], [0.34, 0.26, 0.15], 0.24, 0.2)
	else:
		# A spear, level.
		_lay(man, [seat + Vector2(-1.5, 0.95), seat + Vector2(0.6, 0.82), seat + Vector2(2.7, 0.64)], [0.09, 0.10, 0.10], 0.12, BONE, 0.24)
		plate(man, PackedVector2Array([seat + Vector2(2.6, 0.86), seat + Vector2(3.6, 0.56), seat + Vector2(2.6, 0.44), seat + Vector2(2.8, 0.64)]), 0.14, BONE, 0.24)
		_cut_out(man, [seat + Vector2(0.30, 1.10), seat + Vector2(0.50, 0.62), seat + Vector2(0.92, 0.80)], [0.34, 0.26, 0.16], 0.24, 0.26)
	return _bind(figures, [[b, INK, 0.085], [man, INK, 0.0], [cuts, INK, 0.0]])


# ------------------------------------------------------------------ warnings
const PRINT := preload("res://shaders/ink/ink_print.gdshader")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
## As the printed marks have them.
const WARN_RED := Color(0.60, 0.16, 0.12)
## The rim of a warning of ours that hurts us too: red, in our yellow. The enemy's are in his ink.
const WARN_EDGE := Color("e0a92c")
static var _print: ShaderMaterial


## Shapes of the ground, X along and Y down the page, one over the other.
static func laid(layers: Array) -> ArrayMesh:
	if _print == null:
		_print = ShaderMaterial.new()
		_print.shader = PRINT
		_print.render_priority = Layers.TELEGRAPH
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row: Array in layers:
		var shape: PackedVector2Array = row[0]
		for i in Geometry2D.triangulate_polygon(shape):
			st.set_color(row[1])
			st.add_vertex(Vector3(shape[i].x, 0, shape[i].y))
	st.set_material(_print)
	return st.commit()


## A red cut with a bone edge to it.
static func _warned(bones: Array, reds: Array, path: Array, widths: Array, edge := 0.085) -> void:
	var shape := stroke(path, widths)
	for ring in Geometry2D.offset_polygon(shape, edge, Geometry2D.JOIN_MITER):
		if not Geometry2D.is_polygon_clockwise(ring):
			bones.append([ring, WARN_EDGE])
	reds.append([shape, WARN_RED])


## A length of the lane's edge, the lane below it: one long cut of the knife that
## never runs quite straight, and a few short ones in from it.
static func lane_edge(drawing: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 300 + drawing
	var bones := []
	var reds := []
	var path := []
	var widths := []
	for k in 6:
		var u := k / 5.0
		path.append(Vector2(lerpf(-1.62, 1.62, u) + rng.randf_range(-0.1, 0.1), rng.randf_range(-0.13, 0.13)))
		widths.append(0.02 if k in [0, 5] else rng.randf_range(0.16, 0.40))
	_warned(bones, reds, path, widths)
	for k: int in int([2, 0, 3, 1][drawing]):
		var x := -1.2 + 0.8 * k + rng.randf_range(-0.35, 0.35)
		var long := rng.randf_range(0.4, 1.25)
		_warned(bones, reds, [Vector2(x, 0.22), Vector2(x + long * 0.36, 0.22 + long * 0.55), Vector2(x + long * 0.62, 0.22 + long)], [0.15, 0.10, 0.01], 0.06)
	return laid(bones + reds)


## One hoof, going along X.
static func hoof(drawing: int) -> ArrayMesh:
	var bones := []
	var reds := []
	var w := 0.02 * drawing
	_warned(bones, reds, [Vector2(-0.30, -0.17 - w), Vector2(-0.02, -0.25), Vector2(0.24, -0.15), Vector2(0.31, 0.01 + w), Vector2(0.23, 0.17), Vector2(-0.04, 0.25), Vector2(-0.27, 0.16 + w)], [0.07, 0.13, 0.16, 0.17, 0.16, 0.13, 0.07], 0.06)
	return laid(bones + reds)


## A length of a torn rim round `radius`, its middle at X = radius.
static func rim_cut(radius: float, drawing: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 400 + drawing
	var bones := []
	var reds := []
	var span := 1.15 / radius
	var path := []
	var widths := []
	for k in 6:
		var a := lerpf(-span, span, k / 5.0)
		path.append(Vector2.from_angle(a) * (radius + rng.randf_range(-0.14, 0.14) + 0.55 * (k / 5.0 - 0.5) * (1.0 if drawing % 2 else -1.0)))
		widths.append(0.02 if k in [0, 5] else rng.randf_range(0.14, 0.32))
	_warned(bones, reds, path, widths)
	for k in 1 + drawing % 2:
		var a := rng.randf_range(-span, span) * 0.7
		var long := rng.randf_range(0.5, 0.95)
		var foot := Vector2.from_angle(a) * (radius - 0.26)
		_warned(bones, reds, [foot, Vector2.from_angle(a + 0.04) * (radius - 0.26 - long * 0.5), Vector2.from_angle(a + 0.02) * (radius - 0.26 - long)], [0.15, 0.10, 0.01], 0.06)
	return laid(bones + reds)


## A single cut of hatching, one across.
static func hatch(drawing: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 500 + drawing
	return laid([[stroke([Vector2(-0.5, 0.0), Vector2(-0.15, rng.randf_range(-0.05, 0.05)), Vector2(0.2, rng.randf_range(-0.05, 0.05)), Vector2(0.5, 0.0)], [0.01, 0.10, 0.12, 0.01]), WARN_RED]])
