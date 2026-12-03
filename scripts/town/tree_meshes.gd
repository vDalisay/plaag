extends RefCounted
## Trees and shrubs as a woodcut draws them: a black ragged mass, clumps of leaves
## cut over it, pale where the sun comes from (-X), and the trunk in view because
## the crown leans back to the page. One leaf surface each, which the wind moves,
## and a trunk that batches with the street. Built once and shared.
## Endless cuts them calmer (_calm_lobe): few large clumps and hardly a leaf.

const DARK := Color("191512")
const SHADE := Color("55604a")
const LEAF := Color("7d8764")
const PALE := Color("efe3c2")
const SUN := Vector3(-0.82, 0.0, -0.57)
## name -> [height of the crown's middle, its lean to the back, lobes as [x, z, y, radius], seed]
const CROWNS := {
	"tree_a": [[[-0.12, -0.75, 3.9, 1.42]], 5],
	"tree_b": [[[-0.86, -0.62, 3.40, 0.92], [0.84, -0.60, 3.50, 0.98], [0.02, -1.10, 4.15, 1.12]], 17],
	"shrub": [[[-0.34, 0.0, 0.42, 0.62], [0.46, -0.16, 0.34, 0.56]], 23],
}

## How wide the trunk stands in the street.
const TRUNK := 0.62

static var _made := {}


class Leaves extends RefCounted:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()

	## Facing up, with the light of the clump it belongs to rather than its own.
	func tri(a: Vector3, b: Vector3, c: Vector3, ink: Color, normal: Vector3) -> void:
		var up := (c - a).cross(b - a).y >= 0.0
		for p: Vector3 in ([a, b, c] if up else [a, c, b]):
			points.append(p)
			normals.append(normal)
			colors.append(ink)

	## Pointed, widest before its middle, hanging at the tip.
	func leaf(from: Vector3, out: Vector3, long: float, wide: float, droop: float, ink: Color, normal: Vector3) -> void:
		var side := Vector3(-out.z, 0, out.x) * wide
		var belly := from + out * long * 0.42 + Vector3.DOWN * droop * 0.20
		var tip := from + out * long + Vector3.DOWN * droop
		tri(from, belly + side, belly - side, ink, normal)
		tri(tip, belly + side, belly - side, ink, normal)

	## A cut down the leaf.
	func nick(from: Vector3, out: Vector3, long: float, droop: float, ink: Color, normal: Vector3) -> void:
		var side := Vector3(-out.z, 0, out.x) * long * 0.11
		var lift := Vector3.UP * 0.02
		var a := from + out * long * 0.18 + lift
		var mid := from + out * long * 0.45 + Vector3.DOWN * droop * 0.20 + lift
		var tip := from + out * long * 0.84 + Vector3.DOWN * droop * 0.70 + lift
		tri(a, mid + side, mid - side, ink, normal)
		tri(tip, mid + side, mid - side, ink, normal)

	func arrays() -> Array:
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX] = points
		out[Mesh.ARRAY_NORMAL] = normals
		out[Mesh.ARRAY_COLOR] = colors
		return out


static func has(prop: String) -> bool:
	return CROWNS.has(prop)


static func mesh(prop: String) -> ArrayMesh:
	var calm := Run.mode == "endless"
	var key := prop + ("_calm" if calm else "")
	if not _made.has(key):
		_made[key] = _build(prop, calm)
	return _made[key]


## Redraws a kit tree. Its crown leans to the back of the page, so it is not turned.
static func plant(piece: Node3D, prop: String) -> void:
	if prop != "shrub":
		piece.rotation.y = 0.0
	for mi: MeshInstance3D in piece.find_children("*", "MeshInstance3D", true, false):
		mi.mesh = mesh(prop)
		mi.transform = Transform3D.IDENTITY


static func _build(prop: String, calm: bool) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = CROWNS[prop][1]
	var leaves := Leaves.new()
	for lobe: Array in CROWNS[prop][0]:
		if calm:
			_calm_lobe(leaves, rng, Vector3(lobe[0], lobe[2], lobe[1]), lobe[3], prop == "shrub")
		else:
			_lobe(leaves, rng, Vector3(lobe[0], lobe[2], lobe[1]), lobe[3], prop == "shrub")
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, leaves.arrays())
	var foliage := StandardMaterial3D.new()
	foliage.resource_name = "Leaf_CUT"
	foliage.vertex_color_use_as_albedo = true
	foliage.vertex_color_is_srgb = true
	foliage.roughness = 1.0
	out.surface_set_material(0, foliage)
	if prop != "shrub":
		_trunk(out, rng, CROWNS[prop][0])
	return out


## One round of the crown: the black mass, the ragged edge, the clumps on top.
static func _lobe(b: Leaves, rng: RandomNumberGenerator, at: Vector3, r: float, low: bool) -> void:
	var deep := 0.30 if low else 0.62
	var edge: Array[Vector3] = []
	var n := 22 if not low else 14
	for k in n:
		var a := TAU * k / n
		var far := r * rng.randf_range(0.80, 1.00)
		edge.append(at + Vector3(cos(a) * far, -deep * r * 0.55, sin(a) * far))
	var top := at + Vector3.UP * r * deep * 0.5
	for k in n:
		b.tri(top, edge[k], edge[(k + 1) % n], DARK, Vector3.UP)
	# The edge: leaves standing off it, long and short, black.
	for k in n + 8:
		var a := TAU * (k + rng.randf_range(-0.35, 0.35)) / (n + 8)
		var out := Vector3(cos(a), 0, sin(a))
		var from := at + out * r * rng.randf_range(0.72, 0.86) + Vector3.DOWN * r * deep * 0.45
		b.leaf(from, out, rng.randf_range(0.26, 0.52) * (1.0 if not low else 0.75), rng.randf_range(0.10, 0.16), 0.22, DARK, Vector3.UP)
	# The clumps, from the rim inward and up.
	var clumps := 22 if not low else 9
	for c in clumps:
		var t := sqrt((clumps - c - 0.4) / clumps)
		var a := c * 2.39996 + rng.randf_range(-0.25, 0.25)
		var dir := Vector3(cos(a), 0, sin(a))
		var mid := at + dir * r * t * 0.78 + Vector3.UP * r * (deep * 1.15 * sqrt(maxf(0.0, 1.0 - t * t)) - 0.10 + 0.016 * c)
		var normal := (Vector3.UP * 1.3 + dir * t * 0.7).normalized()
		var sunny := dir.dot(SUN) * t + rng.randf_range(-0.18, 0.18)
		_clump(b, rng, mid, r * rng.randf_range(0.30, 0.40), sunny, normal, low)


## One round of the crown in few cuts: a black mass with a scalloped rim, a
## handful of broad clumps in one tone, pale only where the sun lies on them.
static func _calm_lobe(b: Leaves, rng: RandomNumberGenerator, at: Vector3, r: float, low: bool) -> void:
	var deep := 0.30 if low else 0.62
	_blob(b, at + Vector3.DOWN * r * deep * 0.5, r * 1.06, 11 if not low else 8, rng.randf() * TAU, 0.13, r * deep, DARK, Vector3.UP)
	# From the rim inward and up, so that each lies over the last.
	var rim := 6 if not low else 4
	for c in rim + (3 if not low else 1):
		var inner := c >= rim
		var a := TAU * (c + rng.randf_range(-0.12, 0.12)) / rim if not inner else TAU * (c - rim) / 3.0 + 0.5
		var t := 0.56 if not inner else (0.20 if not low else 0.0)
		var dir := Vector3(cos(a), 0, sin(a))
		var mid := at + dir * r * t + Vector3.UP * r * (deep * (0.55 if not inner else 1.05) + 0.02 * c)
		var wide := r * (rng.randf_range(0.36, 0.42) if not inner else 0.40)
		var normal := (Vector3.UP * 1.3 + dir * t * 0.6).normalized()
		var sunny := dir.dot(SUN) * t
		var turn := rng.randf() * TAU
		_blob(b, mid, wide * 1.10, 7, turn, 0.15, wide * 0.5, DARK, normal)
		_blob(b, mid + Vector3.UP * 0.02 + SUN * wide * 0.05, wide * 0.94, 7, turn, 0.15, wide * 0.42, LEAF if sunny > -0.30 else SHADE, normal)
		if sunny > 0.05:
			_blob(b, mid + Vector3.UP * 0.05 + SUN * wide * 0.24, wide * 0.52, 5, turn + 0.4, 0.18, wide * 0.18, PALE, normal)
		# Two cuts on the side away from the sun.
		for cut in 2:
			var away := (-SUN).rotated(Vector3.UP, (cut - 0.5) * 1.0)
			b.nick(mid + Vector3.UP * 0.05 + away * wide * 0.20, away, wide * 0.55, wide * 0.22, DARK, normal)


## A rounded clump with scalloped edges, domed by `droop`.
static func _blob(b: Leaves, at: Vector3, r: float, scallops: int, turn: float, bite: float, droop: float, ink: Color, normal: Vector3) -> void:
	var n := scallops * 4
	var rim: Array[Vector3] = []
	for k in n:
		var a := turn + TAU * k / n
		var far := r * (1.0 - bite + bite * absf(sin(PI * k / 4.0)) * (0.85 + 0.15 * sin(k * 1.7)))
		rim.append(at + Vector3(cos(a) * far, -droop, sin(a) * far))
	var inner: Array[Vector3] = []
	for k in n:
		inner.append(at + (rim[k] - at) * Vector3(0.6, 0.22, 0.6))
	for k in n:
		var l := (k + 1) % n
		b.tri(at, inner[k], inner[l], ink, normal)
		b.tri(inner[k], rim[k], rim[l], ink, normal)
		b.tri(inner[k], rim[l], inner[l], ink, normal)


static func _clump(b: Leaves, rng: RandomNumberGenerator, at: Vector3, r: float, sunny: float, normal: Vector3, low: bool) -> void:
	var n := rng.randi_range(5, 7)
	var start := rng.randf() * TAU
	for k in n:
		var a := start + TAU * (k + rng.randf_range(-0.22, 0.22)) / n
		var out := Vector3(cos(a), 0, sin(a))
		var long := r * rng.randf_range(0.80, 1.18)
		var wide := long * rng.randf_range(0.20, 0.27)
		var light := sunny * 0.8 + out.dot(SUN) * 0.55
		var ink := LEAF if light > -0.12 else (SHADE if light > -0.62 else DARK)
		var from := at + out * r * 0.06 + Vector3.UP * rng.randf_range(0.0, 0.05)
		b.leaf(from, out, long, wide, r * 0.34, ink, normal)
		if light > 0.22:
			b.leaf(from + out * long * 0.30 + Vector3.UP * 0.015, out, long * 0.70, wide * 0.80, r * 0.20, PALE, normal)
		elif light > -0.25 and k % 2 == 0:
			b.nick(from, out, long, r * 0.34, PALE if light > -0.10 else DARK, normal)
		elif ink != DARK:
			b.nick(from, out, long, r * 0.34, DARK, normal)


## Roots on the ground, a crooked stem up into the crown, bark cut in pale.
static func _trunk(into: ArrayMesh, rng: RandomNumberGenerator, lobes: Array) -> void:
	var wood := SurfaceTool.new()
	var bark := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	bark.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fork := Vector3(0.10, 2.0, -0.12)
	_limb(wood, [Vector3(0, -0.04, 0.02), Vector3(0.03, 0.5, 0.0), Vector3(-0.05, 1.2, -0.04), fork], [0.40, 0.27, 0.22, 0.20], 8)
	for lobe: Array in lobes:
		var to := Vector3(lobe[0], lobe[2], lobe[1])
		_limb(wood, [fork + Vector3.DOWN * 0.1, fork.lerp(to, 0.5) + Vector3(0, -0.1, 0.12), to], [0.20, 0.15, 0.08], 6)
		for side: float in [-1.0, 1.0]:
			_limb(wood, [fork.lerp(to, 0.25), fork.lerp(to, 0.7) + Vector3(side * 0.5, -0.2, 0.25), to + Vector3(side * 0.8, -0.2, 0.2)], [0.11, 0.08, 0.04], 5)
	for k in 5:
		var a := TAU * (k + 0.2 + rng.randf_range(-0.4, 0.4)) / 5
		var out := Vector3(cos(a), 0, sin(a))
		var bent := out.rotated(Vector3.UP, rng.randf_range(0.5, 1.1) * (1.0 if k % 2 else -1.0))
		var long := rng.randf_range(0.16, 0.44)
		_limb(wood, [out * 0.10 + Vector3.UP * 0.40, out * 0.34 + Vector3.UP * 0.08, out * 0.42 + bent * long + Vector3.DOWN * 0.04], [0.16, 0.12, 0.04], 5)
	# The bark, on the side that faces the page.
	for k in 10:
		var h := 0.10 + 1.75 * k / 10.0
		var x := -0.62 + 1.1 * fposmod(k * 0.618, 1.0)
		var r := lerpf(0.30, 0.21, h / 1.9) * 1.03
		var long := rng.randf_range(0.34, 0.66)
		var z := sqrt(1.0 - x * x) * r
		for s: float in [0.0, 1.0]:
			for v: Vector3 in [Vector3(x * r, h + long * s, z + 0.05), Vector3(x * r + 0.05, h + long * 0.5, z + 0.07), Vector3(x * r - 0.05, h + long * 0.5, z + 0.07)] if s > 0.5 else [Vector3(x * r, h, z + 0.05), Vector3(x * r - 0.05, h + long * 0.5, z + 0.07), Vector3(x * r + 0.05, h + long * 0.5, z + 0.07)]:
				bark.set_normal(Vector3(x * 0.4, 0.4, 0.8).normalized())
				bark.add_vertex(v)
	for part: Array in [[wood, "Wood_TREE", Color("33261c")], [bark, "Ink_TREE", PALE]]:
		(part[0] as SurfaceTool).commit(into)
		var mat := StandardMaterial3D.new()
		mat.resource_name = part[1]
		mat.albedo_color = part[2]
		mat.roughness = 1.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		into.surface_set_material(into.get_surface_count() - 1, mat)


static func _limb(st: SurfaceTool, path: Array, widths: Array, sides: int) -> void:
	var rings := []
	for i in path.size():
		var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.BACK if absf(along.z) < 0.9 else Vector3.UP).normalized()
		var up := side.cross(along)
		var ring := []
		for k in sides:
			var a := TAU * k / sides
			ring.append([path[i] + (side * cos(a) + up * sin(a)) * widths[i], side * cos(a) + up * sin(a)])
		rings.append(ring)
	for i in path.size() - 1:
		for k in sides:
			var n := (k + 1) % sides
			var quad := [rings[i][k], rings[i][n], rings[i + 1][n], rings[i + 1][k]]
			for c: int in _facing(quad):
				st.set_normal(quad[c][1])
				st.add_vertex(quad[c][0])


## The corners of a quad's two triangles, wound to face along its normals.
static func _facing(quad: Array) -> Array:
	var a: Vector3 = quad[0][0]
	var out := (quad[2][0] - a as Vector3).cross(quad[1][0] - a as Vector3).dot(quad[0][1] + quad[2][1]) >= 0.0
	return [0, 1, 2, 0, 2, 3] if out else [0, 2, 1, 0, 3, 2]
