extends Node3D
## Opaque shared meshes. The Skeleton bind pose faces the camera as the dancers
## kick from foot to foot. Poses step at twelve drawings per second.
const RAT := preload("res://Assets/characters/swarm_rat/swarm_rat.glb")
const BONES := preload("res://Assets/characters/skeleton/skeleton.glb")
const SLOTS := 48
var pools := {}
var counts := {}

func _ready() -> void:
	var skeleton_mesh: Mesh
	for key in ["rat", "bones", "dance_left", "dance_right", "bell", "bier", "hand", "stitch"]:
		var mesh: Mesh
		if key == "bell":
			mesh = _bell()
		elif key == "hand":
			mesh = _clock_hand()
		elif key == "bier":
			mesh = _bier()
		elif key == "stitch":
			var mark := BoxMesh.new()
			mark.size = Vector3(0.10, 0.07, 0.75)
			var ink := StandardMaterial3D.new()
			ink.albedo_color = Color("28221d")
			mark.material = ink
			mesh = mark
		elif key.begins_with("dance_"):
			mesh = _dancer(skeleton_mesh, 1.0 if key == "dance_left" else -1.0)
		else:
			var model := (RAT if key == "rat" else BONES).instantiate()
			mesh = (model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
			model.free()
			if key == "bones":
				skeleton_mesh = mesh
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.use_colors = key == "rat"
		mm.instance_count = SLOTS
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		if key == "rat":
			var fur := ShaderMaterial.new()
			fur.shader = Colony.RAT_SHADER
			fur.set_shader_parameter("run_offsets", Colony.RAT_VAT)
			fur.set_shader_parameter("albedo_texture", load(Colony.RAT_FUR))
			node.material_override = fur
			for i in SLOTS:
				mm.set_instance_color(i, Color("544840") if i % 3 else Color("c4b598"))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		pools[key] = mm
		counts[key] = 0

## Bake two kicks from the authored Skeleton at Round load. The lower legs
## cross the silhouette and the forearms rise out of the rib cage. Afterwards
## the whole procession takes just two batches and never evaluates a live rig.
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

## A long, arrow-tipped iron hand. A parchment inlay keeps the shaft legible
## against either paving or dust. The open centre leaves the Lead Rat exposed.
func _clock_hand() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := [Vector2(1.45, 0.10), Vector2(5.35, 0.17), Vector2(5.85, 0.42),
		Vector2(6.45, 0.14), Vector2(7.25, 0.47), Vector2(8.35, 0)]
	for row in rows.size() - 1:
		for corner in [0, 1, 2, 2, 1, 3]:
			var p: Vector2 = rows[row + (corner >> 1)]
			st.set_color(Color("322922"))
			st.add_vertex(Vector3(p.y * (-1 if corner % 2 == 0 else 1), 0.0, p.x))
	for point in [Vector3(-0.035, 0.025, 1.7), Vector3(0.055, 0.025, 1.7), Vector3(0, 0.025, 7.7)]:
		st.set_color(Color("ded0ad"))
		st.add_vertex(point)
	st.generate_normals()
	var iron := StandardMaterial3D.new()
	iron.vertex_color_use_as_albedo = true
	iron.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(iron)
	return st.commit()

## A stretcher taller than the passenger. Empty spaces between the timber
## rails keep the skull and rib cage silhouetted when the bier turns over.
func _bier() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for plank in [Vector4(-0.49, 1.15, 0.15, 3.3), Vector4(0.49, 1.15, 0.15, 3.3),
			Vector4(0, 0.22, 1.2, 0.22), Vector4(0, 1.1, 1.25, 0.24), Vector4(0, 1.85, 1.15, 0.24)]:
		var timber := BoxMesh.new()
		timber.size = Vector3(plank.z, plank.w, 0.17)
		st.append_from(timber, 0, Transform3D(Basis.IDENTITY, Vector3(plank.x, plank.y, 0.14)))
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("372c26")
	st.set_material(wood)
	return st.commit()

func _cast(st: SurfaceTool, profile: Array, colours: Array) -> void:
	for row in profile.size() - 1:
		st.set_color(colours[row])
		for side in 12:
			for corner in [0, 1, 2, 2, 1, 3]:
				var p: Vector2 = profile[row + (corner >> 1)]
				var a: float = TAU * (side + (corner % 2)) / 12
				st.add_vertex(Vector3(cos(a) * p.x, p.y, sin(a) * p.x))

## The dark interior and bright flared lip stay visible as the swinging mouth
## faces the camera. The clapper protrudes and the crown has a cast collar.
func _bell() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var metal := Color("796c5b")
	var edge := Color("c1ae91")
	var dark := Color("302922")
	_cast(st, [Vector2(0, 0.68), Vector2(0.72, 0.05), Vector2(0.86, 0),
			Vector2(0.87, 0.14), Vector2(0.68, 0.22), Vector2(0.48, 0.79),
			Vector2(0.52, 0.82), Vector2(0.5, 0.90), Vector2(0.36, 1.06),
			Vector2(0.12, 1.13), Vector2(0.11, 1.38), Vector2(0, 1.4)],
			[dark, edge, metal, edge, metal, edge, edge, metal, metal, dark, edge])
	_cast(st, [Vector2(0, -0.37), Vector2(0.17, -0.32), Vector2(0.21, -0.17),
			Vector2(0.12, -0.07), Vector2(0.08, 0.61)], [edge, metal, edge, dark])
	st.generate_normals()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(material)
	return st.commit()

func begin() -> void:
	for key in counts:
		counts[key] = 0

func draw_body(key: String, pos: Vector3, yaw: float, lean: float, size: float, pitch := 0.0) -> void:
	var n: int = counts[key]
	if n >= SLOTS:
		return
	var basis := Basis.from_euler(Vector3(pitch, yaw, lean)).scaled(Vector3.ONE * size)
	(pools[key] as MultiMesh).set_instance_transform(n, Transform3D(basis, pos))
	counts[key] = n + 1

func finish() -> void:
	for key in pools:
		(pools[key] as MultiMesh).visible_instance_count = counts[key]
