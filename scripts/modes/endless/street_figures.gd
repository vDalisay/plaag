extends Node3D
## The street weapons and the Abominations, in bold flat tones inside a rim, the
## way the HUD's woodcut stamps are cut: black bodies rimmed in bone, bone bodies
## rimmed in ink. Shared meshes, one batch each. Poses step at twelve drawings a
## second, and whatever would hide the Lead Rat opens along the hatch.
const RAT := preload("res://Assets/characters/swarm_rat/swarm_rat.glb")
const BONES := preload("res://Assets/characters/skeleton/skeleton.glb")
const BODY := preload("res://shaders/ink/ink_titan.gdshader")
const RIM := preload("res://shaders/ink/ink_titan_rim.gdshader")
const BONE := Color("f4e6c3")
const OLD_BONE := Color("d9c69c")
const INK := Color("191512")
const FUR := Color("3a302a")
## key -> slots
const POOLS := {"rat": 640, "bones": 72, "dance_left": 96, "dance_right": 96, "bell": 12, "bier": 64, "hand": 8,
	"stitch": 24, "frame": 6, "arm": 6, "scythe": 4, "beam": 720, "link": 64, "bone_bar": 320, "bolt": 340}
var pools := {}
var counts := {}
var _beams := 0
var _inks: Array[ShaderMaterial] = []

func _ready() -> void:
	var skeleton := _stout(_mesh_of(BONES))
	for key: String in POOLS:
		var mesh: Mesh
		match key:
			"rat": mesh = _coat(_mesh_of(RAT), FUR, BONE, 0.15, true)
			"bones": mesh = _bones(skeleton)
			"dance_left": mesh = _bones(_dancer(skeleton, 1.0))
			"dance_right": mesh = _bones(_dancer(skeleton, -1.0))
			"bell": mesh = _bell()
			"bier": mesh = _bier()
			"hand": mesh = _clock_hand()
			"stitch": mesh = _box(Vector3(0.12, 0.09, 0.75), BONE, INK, 0.05)
			"frame": mesh = _frame()
			"arm": mesh = _arm()
			"scythe": mesh = _scythe()
			"beam": mesh = _box(Vector3(1, 1, 1), Color("4f4236"), BONE, 0.11)
			"bone_bar": mesh = _box(Vector3(0.22, 0.2, 1.0), BONE, INK, 0.06)
			"bolt": mesh = _bolt()
			"link": mesh = _box(Vector3(0.22, 0.2, 1.0), FUR, BONE, 0.05)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.use_colors = key == "rat"
		mm.instance_count = POOLS[key]
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 80, 2e5))
		if key == "rat":
			for i in mm.instance_count:
				mm.set_instance_color(i, [FUR, Color("2a231f"), Color("6a594a")][i % 3])
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if key in ["rat", "bell", "frame", "arm"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		pools[key] = mm
		counts[key] = 0

func _mesh_of(scene: PackedScene) -> Mesh:
	var model := scene.instantiate()
	var mesh: Mesh = (model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	model.free()
	return mesh

func ink(tint: Color, rim: Color, width: float, tones := true, running := false) -> ShaderMaterial:
	var body := ShaderMaterial.new()
	body.shader = BODY
	body.set_shader_parameter("tint", tint)
	body.set_shader_parameter("vertex_tones", tones)
	_inks.append(body)
	if width > 0.0:
		var edge := ShaderMaterial.new()
		edge.shader = RIM
		edge.set_shader_parameter("tint", rim)
		edge.set_shader_parameter("rim_width", width)
		body.next_pass = edge
		_inks.append(edge)
	if running:
		for m: ShaderMaterial in [body, body.next_pass]:
			m.set_shader_parameter("running", true)
			m.set_shader_parameter("run_offsets", Colony.RAT_VAT)
	return body

func _coat(source: Mesh, tint: Color, rim: Color, width: float, running := false) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface in source.get_surface_count():
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, source.surface_get_arrays(surface))
		result.surface_set_material(surface, ink(Color.WHITE if running else tint, rim, width, running, running))
	return result

## Bone with ink in the sockets: only the bone carries the rim.
func _bones(source: Mesh) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		arrays[Mesh.ARRAY_BONES] = null
		arrays[Mesh.ARRAY_WEIGHTS] = null
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var dark := source.surface_get_material(surface).resource_name.begins_with("Ink")
		result.surface_set_material(surface, ink(INK if dark else BONE, INK, 0.0 if dark else 0.04, false))
	return result

## One normal for every corner that stands in the same place, so a rim stays whole.
func _smooth(points: PackedVector3Array, normals: PackedVector3Array) -> void:
	var sums := {}
	for i in points.size():
		var key := (points[i] * 500.0).round()
		sums[key] = sums.get(key, Vector3.ZERO) + normals[i]
	for i in points.size():
		var sum: Vector3 = sums[(points[i] * 500.0).round()]
		if sum.length_squared() > 0.001:
			normals[i] = sum.normalized()

## The authored Skeleton cut for the block: thick bones under a great skull, so
## it still reads as a Skeleton from over the roofs.
func _stout(source: Mesh) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var dark := source.surface_get_material(surface).resource_name.begins_with("Ink")
		_smooth(points, normals)
		for i in points.size():
			var p := points[i] + (Vector3.ZERO if dark else normals[i] * 0.028)
			if p.y > 2.02:
				p = Vector3(p.x * 1.3, 2.02 + (p.y - 2.02) * 1.25, p.z * 1.3 - (0.06 if dark else 0.0))
			points[i] = p
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		result.surface_set_material(surface, source.surface_get_material(surface))
	return result

## Bake two kicks from the authored Skeleton at Round load. The lower legs
## cross the silhouette and the forearms rise out of the rib cage.
func _dancer(source: Mesh, step: float) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in points.size():
			var p := points[i]
			var side := signf(p.x)
			var pivot: Vector3
			var turn: Basis
			if absf(p.x) > 0.37 and p.y < 1.95:
				pivot = Vector3(side * 0.39, 1.88, 0)
				turn = Basis(Vector3.BACK, side * (0.95 + 0.45 * step * side))
			elif p.y < 1.17:
				pivot = Vector3(side * 0.18, 1.17, 0)
				turn = Basis(Vector3.RIGHT, 0.85 * step * side) * Basis(Vector3.BACK, side * 0.2)
			else:
				continue
			points[i] = pivot + turn * (p - pivot)
			normals[i] = turn * normals[i]
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_BONES] = null
		arrays[Mesh.ARRAY_WEIGHTS] = null
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		result.surface_set_material(surface, source.surface_get_material(surface))
	return result

func _box(size: Vector3, tint: Color, rim: Color, width: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_beam(st, size, Transform3D.IDENTITY)
	st.set_material(ink(tint, rim, width, false))
	return st.commit()

## A squared timber, its corners' normals bent outward so the rim stays whole.
func _beam(st: SurfaceTool, size: Vector3, at: Transform3D) -> void:
	for face: Array in [[0, 2, 3, 1], [5, 7, 6, 4], [4, 6, 2, 0], [1, 3, 7, 5], [2, 6, 7, 3], [4, 0, 1, 5]]:
		for k: int in [0, 1, 2, 0, 2, 3]:
			var c: int = face[k]
			var corner := Vector3(1.0 if c & 1 else -1.0, 1.0 if c & 2 else -1.0, -1.0 if c & 4 else 1.0)
			st.set_normal((at.basis * corner).normalized())
			st.add_vertex(at * (corner * size * 0.5))

func _timber(st: SurfaceTool, from: Vector3, to: Vector3, width: float) -> void:
	var along := to - from
	var up := Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.RIGHT
	_beam(st, Vector3(width, width, along.length()), Transform3D(Basis.looking_at(along, up), (from + to) * 0.5))

## A trebuchet's trestle, three metres tall at size one.
func _frame() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-0.85, 0.85]:
		_timber(st, Vector3(side * 1.25, 0, -1.6), Vector3(side, 3.0, 0), 0.26)
		_timber(st, Vector3(side * 1.25, 0, 1.6), Vector3(side, 3.0, 0), 0.26)
		_timber(st, Vector3(side * 1.25, 0.3, -1.7), Vector3(side * 1.25, 0.3, 1.7), 0.24)
		_timber(st, Vector3(side * 1.1, 1.4, -0.9), Vector3(side * 1.1, 1.4, 0.9), 0.18)
	for z: float in [-1.5, 1.5]:
		_timber(st, Vector3(-1.1, 0.3, z), Vector3(1.1, 0.3, z), 0.24)
	_timber(st, Vector3(-1.2, 3.0, 0), Vector3(1.2, 3.0, 0), 0.24)
	st.set_material(ink(FUR, BONE, 0.13, false))
	return st.commit()

## Its throwing arm, pivoting at the origin: long end along +Z, a cage of skulls
## for a counterweight on the short one.
func _arm() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_timber(st, Vector3(0, 0, -1.5), Vector3(0, 0, 4.4), 0.26)
	for x: float in [-0.5, 0.5]:
		_timber(st, Vector3(x, 0, -1.4), Vector3(x, -1.0, -1.4), 0.14)
	_beam(st, Vector3(1.3, 0.8, 0.95), Transform3D(Basis.IDENTITY, Vector3(0, -1.2, -1.4)))
	_timber(st, Vector3(0, 0, 4.3), Vector3(0, -0.8, 4.9), 0.1)
	st.set_material(ink(FUR, BONE, 0.13, false))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 7:
		var skull := SphereMesh.new()
		skull.radius = 0.3
		skull.height = 0.56
		skull.radial_segments = 7
		skull.rings = 4
		st.append_from(skull, 0, Transform3D(Basis.IDENTITY, Vector3((k % 3 - 1) * 0.42, -0.74 + 0.12 * (k / 3), -1.75 + 0.36 * (k / 3))))
	st.set_material(ink(BONE, INK, 0.05, false))
	st.commit(mesh)
	return mesh

## One long, point first along -z. Heavy enough to read from over the roofs.
func _bolt() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_beam(st, Vector3(0.13, 0.13, 1.0), Transform3D.IDENTITY)
	_beam(st, Vector3(0.5, 0.07, 0.26), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.38)))
	_beam(st, Vector3(0.07, 0.5, 0.26), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.38)))
	st.set_material(ink(BONE, INK, 0.045, false))
	return st.commit()

func _scythe() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_timber(st, Vector3(0, -1.2, 0), Vector3(0, 1.8, 0), 0.09)
	st.set_material(ink(FUR, BONE, 0.09, false))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last := Vector3(0, 1.8, 0)
	for i in 6:
		var t := (i + 1) / 6.0
		var next := Vector3(sin(t * 1.5) * 1.7, 1.8 - t * t * 0.95, 0)
		_timber(st, last, next, lerpf(0.30, 0.07, t))
		last = next
	st.set_material(ink(BONE, INK, 0.06, false))
	st.commit(mesh)
	return mesh

## A long, arrow-tipped hand of the clock. The open centre leaves the Lead Rat
## exposed; the rest of it is thigh bones laid end to end.
func _clock_hand() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := 2.4
	while z < 8.0:
		_timber(st, Vector3(0, 0, z), Vector3(0, 0, z + 1.5), 0.3)
		for end: float in [z + 0.05, z + 1.45]:
			for x: float in [-0.2, 0.2]:
				_beam(st, Vector3(0.36, 0.36, 0.36), Transform3D(Basis(Vector3.UP, 0.78), Vector3(x, 0, end)))
		z += 1.62
	st.set_material(ink(BONE, INK, 0.06, false))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A solid head, as on a church clock.
	for level in 2:
		var y := 0.18 if level else -0.18
		var head := [Vector3(0, y, 10.0), Vector3(1.25, y, 7.3), Vector3(0, y, 7.9), Vector3(-1.25, y, 7.3)]
		for k: int in ([0, 2, 1, 0, 3, 2] if level else [0, 1, 2, 0, 2, 3]):
			st.set_normal((head[k] - Vector3(0, 0, 8.2)).normalized())
			st.add_vertex(head[k])
	st.set_material(ink(INK, BONE, 0.2, false))
	st.commit(mesh)
	return mesh

## A stretcher taller than the passenger. Empty spaces between the timber
## rails keep the skull and rib cage silhouetted when the bier turns over.
func _bier() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for plank in [Vector4(-0.49, 1.15, 0.15, 3.3), Vector4(0.49, 1.15, 0.15, 3.3),
			Vector4(0, 0.22, 1.2, 0.22), Vector4(0, 1.1, 1.25, 0.24), Vector4(0, 1.85, 1.15, 0.24)]:
		_beam(st, Vector3(plank.z, plank.w, 0.17), Transform3D(Basis.IDENTITY, Vector3(plank.x, plank.y, -0.16)))
	st.set_material(ink(FUR, BONE, 0.10, false))
	return st.commit()

func _cast(st: SurfaceTool, profile: Array, colours: Array) -> void:
	for row in profile.size() - 1:
		for side in 18:
			for corner in [0, 1, 2, 2, 1, 3]:
				var p: Vector2 = profile[row + (corner >> 1)]
				var a: float = TAU * (side + (corner % 2)) / 18
				var slope: Vector2 = (profile[row + 1] - profile[row]).orthogonal().normalized()
				st.set_color(colours[row])
				st.set_normal(Vector3(cos(a) * slope.x, slope.y, sin(a) * slope.x))
				st.add_vertex(Vector3(cos(a) * p.x, p.y, sin(a) * p.x))

## The dark interior and bright flared lip stay visible as the swinging mouth
## faces the camera. The clapper protrudes and the crown has a cast collar.
func _bell() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var metal := Color("4a4038")
	_cast(st, [Vector2(0, 1.4), Vector2(0.11, 1.38), Vector2(0.12, 1.13), Vector2(0.36, 1.06), Vector2(0.5, 0.90),
			Vector2(0.52, 0.82), Vector2(0.48, 0.79), Vector2(0.60, 0.40), Vector2(0.64, 0.34), Vector2(0.70, 0.20),
			Vector2(0.87, 0.12), Vector2(0.86, 0)],
			[metal, metal, metal, metal, BONE, metal, metal, BONE, metal, metal, BONE])
	st.set_material(ink(Color.WHITE, BONE, 0.045))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cast(st, [Vector2(0.86, 0), Vector2(0.72, 0.05), Vector2(0.44, 0.60), Vector2(0, 0.72)], [BONE, INK, INK])
	_cast(st, [Vector2(0.08, 0.61), Vector2(0.12, -0.07), Vector2(0.21, -0.17), Vector2(0.17, -0.32), Vector2(0, -0.37)], [OLD_BONE, BONE, BONE, BONE])
	st.set_material(ink(Color.WHITE, BONE, 0.0))
	st.commit(mesh)
	return mesh

## A fallen house leaves its timbers in the street, until enough more have fallen.
func rubble(at: Vector3, yaw: float, span: Vector2) -> void:
	var mm: MultiMesh = pools["beam"]
	var turn := Basis(Vector3.UP, yaw)
	for k in 12:
		var out := Vector3(randf_range(-1.0, 1.0) * span.x, 0, randf_range(-1.0, 1.0) * span.y)
		var long := randf_range(1.4, 3.6)
		var width := randf_range(0.22, 0.42)
		var lie := turn * Basis.from_euler(Vector3(randf_range(-0.3, 0.3), randf() * TAU, 0))
		mm.set_instance_transform(_beams % POOLS["beam"], Transform3D(lie * Basis.from_scale(Vector3(width, width, long)), at + turn * out + Vector3.UP * randf_range(0.3, 1.5)))
		_beams += 1
	mm.visible_instance_count = mini(_beams, POOLS["beam"])

func begin(lead: Vector3) -> void:
	for key in counts:
		counts[key] = 0
	for m in _inks:
		m.set_shader_parameter("lead_at", lead)

func place(key: String, xf: Transform3D) -> void:
	var n: int = counts[key]
	if n < POOLS[key]:
		(pools[key] as MultiMesh).set_instance_transform(n, xf)
		counts[key] = n + 1

func draw_body(key: String, pos: Vector3, yaw: float, lean: float, size: float, pitch := 0.0) -> void:
	place(key, Transform3D(Basis.from_euler(Vector3(pitch, yaw, lean)).scaled(Vector3.ONE * size), pos))

## A Skeleton on its feet, thrown back so that its face looks up at the page.
func draw_dancer(pos: Vector3, turn: float, pose: float, size: float) -> void:
	var stand := Basis(Vector3.RIGHT, -0.55) * Basis(Vector3.UP, PI + turn) * Basis(Vector3.BACK, pose * 0.4)
	place("dance_left" if pose >= 0.0 else "dance_right", Transform3D(stand.scaled(Vector3.ONE * size), pos + Vector3.UP * absf(pose) * 0.42))

## A bar from one point to another.
func draw_bar(key: String, from: Vector3, to: Vector3, width: float) -> void:
	var along := to - from
	if along.length_squared() < 0.0001:
		return
	var up := Vector3.UP if absf(along.normalized().y) < 0.95 else Vector3.RIGHT
	place(key, Transform3D(Basis.looking_at(along, up) * Basis.from_scale(Vector3(width, width, along.length())), (from + to) * 0.5))

func finish() -> void:
	for key in pools:
		if key != "beam":
			(pools[key] as MultiMesh).visible_instance_count = counts[key]
