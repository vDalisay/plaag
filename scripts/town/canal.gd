## The riverside street's canal (chunk.gd _quay): its water as one mesh and the
## cut stone of its two ends, built once and shared by every street.
##
## The canal runs 28 m along X and 4 m across, between kerbs whose inner faces
## stand 1.89 m from its middle. Where the next street along carries it on, it
## runs to the street's edge. Where it ends, it ends at landing steps on the
## punt's side, and on the other side between banks that close in on the black
## mouth of a culvert under the next street. From the 62 degree camera an end
## wall is seen edge on, so the ends are told by their plan: the water's outline
## closes, its black middle tears off before the steps or is swallowed by the
## mouth, and the banks' black lip and foam run round the end.
##
## The water's vertex colour carries the ends to shaders/ink/ink_water.gdshader:
## COLOR.r is the metres to the nearest stone over FAR (1 where there is none),
## COLOR.g is 1 less how far the water is into a culvert's mouth. UV is a
## PlaneMesh's, so the rest of the shader reads the canal as it always has.
extends RefCounted

const Props := preload("res://scripts/town_props.gd")

enum End { RUNS, STEPS, CULVERT }

const HALF_LENGTH := 14.0
const HALF_WIDTH := 2.0           # the water, which runs under the kerbs
const KERB := Vector2(1.89, 2.31) # the kerbs' inner and outer faces from the middle
const KERB_TOP := 0.35            # above the street
const LIFT := 0.035               # the water above the street
## How far each end reaches in from the street's edge: the kerbs stop there.
const REACH := {End.RUNS: 0.0, End.STEPS: 2.6, End.CULVERT: 4.0}
## Where the water stops, hidden under the stone, from the street's edge.
const STOP := {End.RUNS: 0.0, End.STEPS: 1.12, End.CULVERT: 0.45}
## The culvert's banks: half width 0.70 at the throat, 1.89 where they open out.
const THROAT := Vector2(1.05, 0.70)
const SPLAY := Vector2(3.5, 1.89)
const FAR := 4.0                  # metres to a stone the water's colour can carry
const LIP := 0.10                 # the shader measures a bank 0.10 under its stone
const ROWS := 16
## Stone the water wets prints grey; the dry stone is the kerbs' own.
const WET := 0.62

## Landing steps, in metres from the street's edge (u) and from the canal's
## middle (v): [outline, top above the street, bevel, tone]. A head of four
## stones across the end, its face broken in and out and one corner gone; two
## steps of three and four stones down to the water, the lower one wet (one
## with its corner broken off); and the bank's coping on either side, jointed
## other than the far bank's. No two alike; the joints of one course never meet
## those of the next.
const STEPS := [
	[[Vector2(1.00, -2.31), Vector2(0.47, -1.91), Vector2(0.41, -1.04), Vector2(0.67, -1.02), Vector2(0.69, -1.89), Vector2(0.98, -1.89)], 0.370, 0.045, 1.0],
	[[Vector2(0.14, -1.03), Vector2(0.10, 0.21), Vector2(0.64, 0.25), Vector2(0.67, -1.02)], 0.355, 0.040, 1.0],
	[[Vector2(0.32, 0.23), Vector2(0.37, 1.29), Vector2(0.70, 1.33), Vector2(0.64, 0.25)], 0.376, 0.045, 1.0],
	[[Vector2(0.37, 1.29), Vector2(0.41, 1.97), Vector2(0.68, 2.31), Vector2(1.12, 2.31), Vector2(1.10, 1.89), Vector2(0.72, 1.89), Vector2(0.70, 1.33)], 0.362, 0.040, 1.0],
	[[Vector2(0.60, -1.89), Vector2(0.60, -0.58), Vector2(1.00, -0.56), Vector2(1.03, -1.89)], 0.250, 0.035, 1.0],
	[[Vector2(0.60, -0.58), Vector2(0.60, 0.86), Vector2(0.97, 0.88), Vector2(1.00, -0.56)], 0.238, 0.035, 1.0],
	[[Vector2(0.60, 0.86), Vector2(0.60, 1.89), Vector2(1.05, 1.89), Vector2(0.97, 0.88)], 0.256, 0.035, 1.0],
	[[Vector2(0.92, -1.89), Vector2(0.92, -1.17), Vector2(1.36, -1.15), Vector2(1.41, -1.89)], 0.146, 0.030, WET],
	[[Vector2(0.92, -1.17), Vector2(0.92, 0.10), Vector2(1.43, 0.12), Vector2(1.36, -1.15)], 0.134, 0.030, WET],
	[[Vector2(0.92, 0.10), Vector2(0.92, 1.05), Vector2(1.18, 1.07), Vector2(1.33, 0.82), Vector2(1.43, 0.12)], 0.152, 0.030, WET],
	[[Vector2(0.92, 1.05), Vector2(0.92, 1.89), Vector2(1.40, 1.89), Vector2(1.30, 1.07)], 0.140, 0.030, WET],
	[[Vector2(1.00, -2.31), Vector2(0.98, -1.89), Vector2(1.82, -1.89), Vector2(1.84, -2.31)], 0.356, 0.035, 1.0],
	[[Vector2(1.84, -2.31), Vector2(1.82, -1.89), Vector2(2.60, -1.89), Vector2(2.60, -2.31)], 0.346, 0.030, 1.0],
	[[Vector2(1.12, 2.31), Vector2(1.10, 1.89), Vector2(1.66, 1.89), Vector2(1.69, 2.31)], 0.361, 0.035, 1.0],
	[[Vector2(1.69, 2.31), Vector2(1.66, 1.89), Vector2(2.60, 1.89), Vector2(2.60, 2.31)], 0.350, 0.030, 1.0],
]

## Stone come loose at each end and lying in the street beside it: the corner
## stone that left the gap, askew, and a sett or two. They keep no water off.
const LOOSE := {
	End.STEPS: [
		[[Vector2(0.36, -2.42), Vector2(0.78, -2.66), Vector2(0.90, -2.45), Vector2(0.50, -2.24)], 0.120, 0.030, 1.0],
		[[Vector2(0.12, -1.80), Vector2(0.30, -1.86), Vector2(0.33, -1.68), Vector2(0.15, -1.63)], 0.060, 0.015, 1.0],
		[[Vector2(0.20, 2.40), Vector2(0.38, 2.36), Vector2(0.42, 2.55), Vector2(0.22, 2.60)], 0.070, 0.015, 1.0],
	],
	End.CULVERT: [
		[[Vector2(0.16, 2.24), Vector2(0.52, 2.44), Vector2(0.44, 2.66), Vector2(0.08, 2.46)], 0.110, 0.030, 1.0],
		[[Vector2(0.06, -1.70), Vector2(0.22, -1.76), Vector2(0.25, -1.58), Vector2(0.09, -1.54)], 0.060, 0.015, 1.0],
	],
}

static var _meshes := {}
static var _culvert_stones: Array = []
static var _stone_material: StandardMaterial3D


## The canal's water, its ends as given for the west (-X) and east (+X) sides.
static func water(west: End, east: End) -> ArrayMesh:
	var key := "water|%d|%d" % [west, east]
	if _meshes.has(key):
		return _meshes[key]
	var x0: float = -HALF_LENGTH + STOP[west]
	var x1: float = HALF_LENGTH - STOP[east]
	# Columns: a quarter metre near a closed end, a metre in the middle, and one
	# on every bend of a culvert's banks.
	var marks: Array[float] = [x0, x1]
	var x := x0
	while x < x1:
		marks.append(x)
		var near := (west != End.RUNS and x - x0 < 4.6) or (east != End.RUNS and x1 - x < 4.6)
		x += 0.25 if near else 1.0
	for u: float in [THROAT.x, SPLAY.x]:
		if west == End.CULVERT:
			marks.append(-HALF_LENGTH + u)
		if east == End.CULVERT:
			marks.append(HALF_LENGTH - u)
	marks.sort()
	var xs: Array[float] = []
	var last := -INF
	for m in marks:
		if m >= x0 and m <= x1 and m - last > 0.05:
			xs.append(m)
			last = m
	xs[xs.size() - 1] = x1
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colours := PackedColorArray()
	var west_stones := _stones(west)
	var east_stones := _stones(east)
	for column in xs:
		var from_west := column + HALF_LENGTH
		var from_east := HALF_LENGTH - column
		var half := minf(_half_width(from_west, west), _half_width(from_east, east))
		for j in ROWS + 1:
			var v := lerpf(-half, half, float(j) / ROWS)
			var to_stone := minf(_to_stone(Vector2(from_west, v), west_stones), _to_stone(Vector2(from_east, v), east_stones))
			var mouth := maxf(_mouth(from_west, west), _mouth(from_east, east))
			points.append(Vector3(column, 0.0, v))
			normals.append(Vector3.UP)
			uvs.append(Vector2((column + HALF_LENGTH) / (2.0 * HALF_LENGTH), (v + HALF_WIDTH) / (2.0 * HALF_WIDTH)))
			colours.append(Color(clampf((to_stone + LIP) / FAR, 0.0, 1.0), 1.0 - mouth, 1.0, 1.0))
	var indices := PackedInt32Array()
	for i in xs.size() - 1:
		for j in ROWS:
			var a := i * (ROWS + 1) + j
			var b := a + ROWS + 1
			indices.append_array(PackedInt32Array([a, b, a + 1, b, b + 1, a + 1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes[key] = mesh
	return mesh


## The cut stone of a closed end, in the water's own frame (y from its surface).
static func stone(kind: End, east: bool) -> ArrayMesh:
	var key := "stone|%d|%s" % [kind, east]
	if not _meshes.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var loose: Array = LOOSE.get(kind, [])
		for s: Array in _stones(kind) + loose:
			_cut(st, _placed(s[0], east), float(s[1]) - LIFT, s[2], s[3])
		_meshes[key] = st.commit()
	return _meshes[key]


## The kerbs' stone, darkened where the vertex colour says it is wet.
static func stone_material() -> StandardMaterial3D:
	if _stone_material == null:
		_stone_material = StandardMaterial3D.new()
		_stone_material.albedo_color = Props.STONE
		_stone_material.vertex_color_use_as_albedo = true
		_stone_material.vertex_color_is_srgb = true
		_stone_material.roughness = 1.0
	return _stone_material


## The kerbs' last stretch, for an end where the canal runs on.
static func run(kind: End, east: bool) -> ArrayMesh:
	var key := "run|%d|%s" % [kind, east]
	if not _meshes.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var reach: float = REACH[kind]
		for bank: float in [-1.0, 1.0]:
			var kerb := [Vector2(0.0, KERB.x * bank), Vector2(reach, KERB.x * bank), Vector2(reach, KERB.y * bank), Vector2(0.0, KERB.y * bank)]
			_cut(st, _placed(kerb, east), KERB_TOP - LIFT, 0.0, 1.0)
		_meshes[key] = st.commit()
	return _meshes[key]


static func _stones(kind: End) -> Array:
	match kind:
		End.STEPS:
			return STEPS
		End.CULVERT:
			return _culvert()
	return []


## The culvert: one long lintel over a throat 1.4 m wide, the highest stone of
## the end, its face over the water chipped; three stones behind it, the middle
## one standing out into the street; corner stones, one gone at its corner;
## banks that splay out from the throat in three wet stones each, of other
## lengths on either side; rubble slabs filling in behind them; and the bank's
## coping beyond.
static func _culvert() -> Array:
	if not _culvert_stones.is_empty():
		return _culvert_stones
	var stones: Array = [
		[[Vector2(0.54, -1.27), Vector2(0.52, 1.29), Vector2(1.08, 1.30), Vector2(1.17, 0.34), Vector2(1.24, -0.42), Vector2(1.10, -1.26)], 0.500, 0.060, 1.0],
		[[Vector2(0.30, -1.29), Vector2(0.28, -0.55), Vector2(0.53, -0.53), Vector2(0.54, -1.27)], 0.440, 0.040, 1.0],
		[[Vector2(0.10, -0.56), Vector2(0.07, 0.47), Vector2(0.52, 0.49), Vector2(0.53, -0.53)], 0.452, 0.045, 1.0],
		[[Vector2(0.24, 0.48), Vector2(0.29, 1.30), Vector2(0.52, 1.29), Vector2(0.52, 0.49)], 0.430, 0.040, 1.0],
		[[Vector2(0.46, -2.31), Vector2(0.31, -2.15), Vector2(0.30, -1.29), Vector2(1.10, -1.26), Vector2(1.18, -2.31)], 0.372, 0.040, 1.0],
		[[Vector2(0.29, 1.30), Vector2(0.36, 1.90), Vector2(0.82, 2.31), Vector2(1.15, 2.31), Vector2(1.08, 1.30)], 0.360, 0.040, 1.0],
	]
	for bank: float in [-1.0, 1.0]:
		var lengths: Array = [1.02, 0.95, 0.75] if bank < 0.0 else [0.88, 1.06, 0.78]
		var depths: Array = [0.40, 0.36, 0.43, 0.37] if bank < 0.0 else [0.38, 0.44, 0.35, 0.40]
		var tops: Array = [0.360, 0.373, 0.354] if bank < 0.0 else [0.367, 0.350, 0.372]
		var a := Vector2(THROAT.x, THROAT.y * bank)
		var b := Vector2(SPLAY.x, SPLAY.y * bank)
		var along := (b - a).normalized()
		var out := Vector2(-along.y, along.x)
		if out.y * bank < 0.0:
			out = -out
		var scale := a.distance_to(b) / (float(lengths[0]) + float(lengths[1]) + float(lengths[2]))
		var outer: Array[Vector2] = [a + out * float(depths[0])]
		var s := 0.0
		for k in 3:
			var p0 := a + along * s
			s += float(lengths[k]) * scale
			var p1 := a + along * s
			var p1_out := p1 + out * float(depths[k + 1])
			stones.append([[p0, p1, p1_out, p0 + out * float(depths[k])], tops[k], 0.035, WET])
			outer.append(p1_out)
		var edge := KERB.y * bank
		var corner := Vector2(1.10, -1.26) if bank < 0.0 else Vector2(1.08, 1.30)
		var corner_out := Vector2(1.18 if bank < 0.0 else 1.15, edge)
		var joint := Vector2(outer[1].x + 0.18, edge)
		stones.append([[outer[0], outer[1], joint, corner_out, corner], 0.330 if bank < 0.0 else 0.322, 0.030, 1.0])
		stones.append([[outer[1], outer[2], outer[3], Vector2(outer[3].x, edge), joint], 0.318 if bank < 0.0 else 0.334, 0.030, 1.0])
		stones.append([[b, Vector2(REACH[End.CULVERT], KERB.x * bank), Vector2(REACH[End.CULVERT], edge), Vector2(outer[3].x, edge), outer[3]], 0.350, 0.030, 1.0])
	_culvert_stones = stones
	return stones


static func _half_width(u: float, kind: End) -> float:
	if kind != End.CULVERT:
		return HALF_WIDTH
	var w := lerpf(THROAT.y, SPLAY.y, clampf((u - THROAT.x) / (SPLAY.x - THROAT.x), 0.0, 1.0))
	return minf(HALF_WIDTH, w + 0.12)


## How far into a culvert's dark: all of it under the lintel, none 0.8 m out.
static func _mouth(u: float, kind: End) -> float:
	return clampf((1.95 - u) / 0.8, 0.0, 1.0) if kind == End.CULVERT else 0.0


## Metres from `p` (u, v) to the nearest of `stones`, 0 under one.
static func _to_stone(p: Vector2, stones: Array) -> float:
	var best := FAR
	for s: Array in stones:
		var outline := PackedVector2Array(s[0])
		if Geometry2D.is_point_in_polygon(p, outline):
			return 0.0
		for i in outline.size():
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, outline[i], outline[(i + 1) % outline.size()])))
	return best


## (u, v) from the street's edge to the water's frame.
static func _placed(outline: Array, east: bool) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in outline:
		out.append(Vector2(HALF_LENGTH - p.x if east else p.x - HALF_LENGTH, p.y))
	return out


## One cut stone standing on the street: its outline (x, z), which may be
## notched, its top, its sides battered in by `bevel` so the page inks its
## edge, and its tone (1 dry, WET where the water reaches).
static func _cut(st: SurfaceTool, outline: PackedVector2Array, top: float, bevel: float, tone: float) -> void:
	var n := outline.size()
	var area := 0.0
	for i in n:
		area += outline[i].cross(outline[(i + 1) % n])
	var inset := PackedVector2Array()
	for i in n:
		var before := _inward(outline[(i - 1 + n) % n], outline[i], area)
		var after := _inward(outline[i], outline[(i + 1) % n], area)
		inset.append(outline[i] + (before + after) * bevel / maxf(1.0 + before.dot(after), 0.3))
	st.set_color(Color(tone, tone, tone))
	var base := -LIFT
	var top_faces := Geometry2D.triangulate_polygon(inset)
	for k in range(0, top_faces.size() - 2, 3):
		_face(st, Vector3(inset[top_faces[k]].x, top, inset[top_faces[k]].y), Vector3(inset[top_faces[k + 1]].x, top, inset[top_faces[k + 1]].y),
				Vector3(inset[top_faces[k + 2]].x, top, inset[top_faces[k + 2]].y), Vector3.UP)
	for i in n:
		var j := (i + 1) % n
		var out := -_inward(outline[i], outline[j], area)
		var facing := Vector3(out.x, 0.0, out.y)
		var a := Vector3(outline[i].x, base, outline[i].y)
		var b := Vector3(outline[j].x, base, outline[j].y)
		var c := Vector3(inset[j].x, top, inset[j].y)
		var d := Vector3(inset[i].x, top, inset[i].y)
		_face(st, a, b, c, facing)
		_face(st, a, c, d, facing)


## A face turned towards `toward` (Godot's front faces wind clockwise).
static func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, toward: Vector3) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.dot(toward) < 0.0:
		var swap := b
		b = c
		c = swap
		n = -n
	for p: Vector3 in [a, b, c]:
		st.set_normal(n)
		st.add_vertex(p)


static func _inward(a: Vector2, b: Vector2, area: float) -> Vector2:
	var along := (b - a).normalized()
	return Vector2(-along.y, along.x) if area > 0.0 else Vector2(along.y, -along.x)
