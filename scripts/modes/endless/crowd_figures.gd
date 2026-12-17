extends Node3D
## Draws the Crowd: each role's poses are baked once from its rig into two
## textures, so a whole market day costs one batch per role and never evaluates
## a live skeleton. The dead stay in a second batch: a ring that forgets the
## oldest body first. Poses step at the sheets' rate.

const SHADER := preload("res://shaders/ink/ink_crowd.gdshader")
const Look := preload("res://scripts/style/look.gd")
const WASH := preload("res://Assets/ink/textures/wash.png")
const ROLES := ["baker", "water_carrier", "washerwoman", "market_seller", "sweeper", "carpenter", "lantern_watchman", "town_guard"]
const ENEMIES := ["lantern_watchman", "town_guard", "unplated"]
## Roles in one sackcloth, for a Procession: [model, cloth]. Their hands are
## free for a cross or a scourge.
const ROBED := {"pilgrim": ["water_carrier", Color("5e4a3a")], "flagellant": ["washerwoman", Color("efe3c8")], "archer": ["carpenter", Color("2b241e")], "unplated": ["town_guard", Color("e8dbbb")]}
## [clip, frames, first share, last share]: consecutive poses.
const CLIPS := [["walk", 6, 0.0, 0.8334], ["run", 6, 0.0, 0.8334], ["attack", 4, 0.0, 0.75], ["death", 4, 0.25, 1.0], ["idle", 1, 0.0, 0.0]]
const WALK := 0
const RUN := 6
const ATTACK := 12
const DEATH := 16
const LYING := 19
const IDLE := 20
const POSES := 21
const WIDTH := 512
const LIVE := 112               # drawn at once, per role
const BODIES := 112             # remembered, per role
const PROPS := 64
const SICK := 160               # people who show their buboes at once
const BLOOD := Color(0.95, 0.05, 0.04)
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const AbbeyMeshes := preload("res://scripts/modes/endless/abbey_meshes.gd")

## Cached across Runs in one session: posed standing arrays, LOD index tables,
## pose textures, drawing texture, fallen-pose samples and custom AABB per role,
## plus the immutable prop meshes. Each Run still builds its own ArrayMesh and
## live ShaderMaterial so Drowned God's wet() next_pass mutation never leaks.
static var _role_cache := {}      # role -> Dictionary
static var _robes: Dictionary[String, PoseSheet] = {}
static var _prop_cache := {}      # prop name -> ArrayMesh

var cache_hit := false
var abbey := false
var total_bodies := 0
var _instances: Dictionary[MultiMesh, MultiMeshInstance3D] = {}
var _batches := {}              # role -> MultiMesh
## Drowned God's wet() takes all the materials at once, even unseen roles.
var _live: Dictionary:
	get:
		for role: String in ROBED:
			ensure_role(role)
		return _batches
var _bodies := {}               # role -> MultiMesh
var _buffers: Dictionary[String, StreetPoseBuffer] = {}
var _buf_list: Array[StreetPoseBuffer] = []
var _mm_list: Array[MultiMesh] = []
var _mmi_list: Array[MultiMeshInstance3D] = []
var _key_list: Array[String] = []
var _mesh_ready := PackedByteArray()
var _key_index: Dictionary[String, int] = {}
var _next := {}
var lying_points := {}          # samples for the two halves of each trade's fallen pose
var pose_lods := {}             # role -> index buffers, shared with the bled bodies


static func clear_cache() -> void:
	_role_cache.clear()
	for robe: PoseSheet in _robes.values():
		robe.join()
	_robes.clear()
	_prop_cache.clear()


func _ready() -> void:
	var all_cached := true
	for role: String in ROLES:
		if not _bake(role):
			all_cached = false
	# StreetWalk takes its buffer references once. Reserve even the rare
	# roles now, then fill the hidden batches before their first reveal.
	for role: String in ROBED:
		_batches[role] = _batch(null, LIVE, true, true)
		_bodies[role] = _batch(null, BODIES, false, true)
	if abbey:
		for role: String in AbbeyMeshes.ROLES:
			if not _role_cache.has(role):
				_cut_habit(role)
				all_cached = false
			_bind_role(role)
	cache_hit = all_cached
	for prop: Array in _props():
		var key: String = prop[0]
		var prop_mesh: ArrayMesh = prop[1]
		_batches[key] = _batch(prop_mesh, SICK if key == "buboes" else PROPS, key != "buboes", false)
	for key: String in _batches:
		var mm: MultiMesh = _batches[key]
		var buffer := StreetPoseBuffer.new()
		buffer.setup(mm)
		_buffers[key] = buffer
		_key_index[key] = _buf_list.size()
		_buf_list.append(buffer)
		_mm_list.append(mm)
		_mmi_list.append(_instances[mm])
		_key_list.append(key)
		_mesh_ready.append(1 if mm.mesh != null else 0)


func _props() -> Array:
	var out: Array = []
	var specs: Array = [
		["cross", _cross], ["torch", _torch], ["fork", _fork],
		["hunter", func() -> ArrayMesh: return _pole(3.3, 1.05, 0.85)],
		["standard", func() -> ArrayMesh: return _pole(4.4, 1.5, 2.2)],
		["stick", _stick], ["shout", _shout], ["buboes", _buboes],
	]
	if abbey:
		specs.append(["chapel_bell", _chapel_bell])
	for spec: Array in specs:
		var key: String = spec[0]
		if not _prop_cache.has(key):
			var make: Callable = spec[1]
			_prop_cache[key] = make.call() as ArrayMesh
		out.append([key, _prop_cache[key] as ArrayMesh])
	return out


## The base rig and its robed role share a skeleton. Keep only the robed
## surfaces, in their original order, and copy all 21 rows on a worker.
## Only the main thread touches the rig, scene tree and GPU resources.
class PoseSheet:
	var task := -1
	var spans: Array[Vector2i] = []
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var drawing: Texture2D
	var rows := 0
	var at := PackedVector3Array()
	var facing := PackedVector3Array()
	var mesh: ImporterMesh

	func join() -> void:
		if task >= 0:
			WorkerThreadPool.wait_for_task_completion(task)
			task = -1


static func _dress(robe: PoseSheet, source_at: PackedVector3Array, source_facing: PackedVector3Array, stride: int) -> void:
	var count := 0
	for span in robe.spans:
		count += span.y - span.x
	robe.rows = ceili(count / float(WIDTH))
	for pose in POSES:
		var offset := pose * stride
		for span in robe.spans:
			robe.at.append_array(source_at.slice(offset + span.x, offset + span.y))
			robe.facing.append_array(source_facing.slice(offset + span.x, offset + span.y))
		robe.at.resize((pose + 1) * robe.rows * WIDTH)
		robe.facing.resize((pose + 1) * robe.rows * WIDTH)
	robe.mesh = _reduce(robe.at, robe.facing, robe.uvs, robe.colors, robe.indices)


func _exit_tree() -> void:
	for robe: PoseSheet in _robes.values():
		robe.join()


func ensure_role(role: String) -> void:
	if _next.has(role):
		return
	if not _role_cache.has(role):
		var robe := _robes[role]
		robe.join()
		_store(role, robe.mesh, robe.rows, robe.at, robe.facing, robe.drawing)
		_robes.erase(role)
	_bind_role(role)


func _bake(role: String) -> bool:
	if _role_cache.has(role):
		LoadingScreen.pump()
		_bind_role(role)
		return true
	var rig := (load("res://Assets/characters/%s/%s.glb" % [role, role]) as PackedScene).instantiate() as Node3D
	rig.rotation.y = PI         # the rigs face -Z
	add_child(rig)
	var player := rig.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var skeleton := rig.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var parts: Array[MeshInstance3D] = []
	var variant := ""
	var robe: PoseSheet
	for other: String in ROBED:
		if ROBED[other][0] == role:
			variant = other
			robe = PoseSheet.new()
			_robes[other] = robe
			break
	var base := PoseSheet.new()
	for part: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
		if role == "town_guard" and part.name == "Tool2":
			continue # his shield is the Plate's and goes with it
		parts.append(part)
		for surface in part.mesh.get_surface_count():
			var arrays := part.mesh.surface_get_arrays(surface)
			var source := part.mesh.surface_get_material(surface) as BaseMaterial3D
			var start := base.colors.size()
			_add_surface(base, role, arrays, source, Color.TRANSPARENT)
			if robe and (not part.name.begins_with("Tool") or variant == "unplated" and part.name == "Tool") and not _shed(variant, part, surface):
				robe.spans.append(Vector2i(start, base.colors.size()))
				_add_surface(robe, variant, arrays, source, ROBED[variant][1])
	var rows := ceili(base.colors.size() / float(WIDTH))
	var at := PackedVector3Array()
	var facing := PackedVector3Array()
	for clip: Array in CLIPS:
		var length := player.get_animation(clip[0]).length
		for frame: int in clip[1]:
			player.play(clip[0])
			player.seek(minf(length * lerpf(clip[2], clip[3], frame / maxf(1.0, clip[1] - 1.0)), length - 0.001), true)
			# The skin follows the skeleton one notification late; bring it along now.
			skeleton.notification(Skeleton3D.NOTIFICATION_UPDATE_SKELETON)
			var posed := PackedVector3Array()
			var turned := PackedVector3Array()
			for part in parts:
				var shape: Mesh = part.mesh
				if part.skin != null:
					shape = part.bake_mesh_from_current_skeleton_pose()
				var xf := _place(part, skeleton, rig)
				var turn := Transform3D(xf.basis.orthonormalized())
				for surface in shape.get_surface_count():
					var arrays := shape.surface_get_arrays(surface)
					posed.append_array(xf * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
					turned.append_array(turn * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array))
			posed.resize(rows * WIDTH)
			turned.resize(rows * WIDTH)
			at.append_array(posed)
			facing.append_array(turned)
			LoadingScreen.pump()   # the loading screen's ring, while a run sets itself up
	rig.free()
	if robe:
		robe.task = WorkerThreadPool.add_task(_dress.bind(robe, at, facing, rows * WIDTH), false, "Crowd " + variant)
	_store(role, _reduce(at, facing, base.uvs, base.colors, base.indices), rows, at, facing, base.drawing)
	_bind_role(role)
	return false


static func _add_surface(sheet: PoseSheet, role: String, arrays: Array, source: BaseMaterial3D, cloth: Color) -> void:
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var base := sheet.colors.size()
	var ink := source.albedo_color
	var slot := source.resource_name
	if cloth.a > 0.0 and slot.begins_with("Cloth"):
		ink = cloth
	elif role in ENEMIES and slot.ends_with("RED"):
		ink = EnemyInk.KEY
	elif cloth.a > 0.0 and not (slot.begins_with("Skin") or slot.begins_with("Ink")):
		ink = cloth.darkened(0.2)
	ink.a = 1.0 if source.albedo_texture != null else 0.0
	if source.albedo_texture != null:
		sheet.drawing = source.albedo_texture
	if arrays[Mesh.ARRAY_TEX_UV] != null:
		sheet.uvs.append_array(arrays[Mesh.ARRAY_TEX_UV])
	sheet.uvs.resize(base + points.size())
	var tone := PackedColorArray()
	tone.resize(points.size())
	tone.fill(ink)
	sheet.colors.append_array(tone)
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		sheet.indices.append(base + index)


## Reduce indices only. The shader finds each limb by its original vertex ID.
static func _reduce(at: PackedVector3Array, facing: PackedVector3Array, uvs: PackedVector2Array, colors: PackedColorArray, indices: PackedInt32Array) -> ImporterMesh:
	var flat := []
	flat.resize(Mesh.ARRAY_MAX)
	flat[Mesh.ARRAY_VERTEX] = at.slice(0, colors.size())
	flat[Mesh.ARRAY_NORMAL] = facing.slice(0, colors.size())
	flat[Mesh.ARRAY_TEX_UV] = uvs
	flat[Mesh.ARRAY_COLOR] = colors
	flat[Mesh.ARRAY_INDEX] = indices
	var mesh := ImporterMesh.new()
	mesh.add_surface(Mesh.PRIMITIVE_TRIANGLES, flat)
	mesh.generate_lods(45.0, 0.0, [])
	return mesh


func _store(role: String, mesh: ImporterMesh, rows: int, at: PackedVector3Array, facing: PackedVector3Array, drawing: Texture2D) -> void:
	var lods := {}
	for level in mesh.get_surface_lod_count(0):
		lods[mesh.get_surface_lod_size(0, level)] = mesh.get_surface_lod_indices(0, level)
	_cache_poses(role, mesh.get_mesh().surface_get_arrays(0), rows, at, facing, lods, drawing)


## Cut the Abbey's small figures directly into the same pose sheets. No
## rig, texture overlay or reduction of their hand-cut folds is needed.
func _cut_habit(role: String) -> void:
	var flat := []
	flat.resize(Mesh.ARRAY_MAX)
	var at := PackedVector3Array()
	var facing := PackedVector3Array()
	var rows := 0
	for pose in POSES:
		var cut := AbbeyMeshes.cut(role, pose)
		cut.prepare()
		if pose == WALK:
			var tones := cut.colors
			for i in tones.size():
				tones[i].a = 0.0
			flat[Mesh.ARRAY_VERTEX] = cut.points
			flat[Mesh.ARRAY_NORMAL] = cut._normals
			flat[Mesh.ARRAY_COLOR] = tones
			rows = ceili(cut.points.size() / float(WIDTH))
		at.append_array(cut.points)
		facing.append_array(cut._normals)
		at.resize((pose + 1) * rows * WIDTH)
		facing.resize((pose + 1) * rows * WIDTH)
		LoadingScreen.pump()
	_cache_poses(role, flat, rows, at, facing, {}, null)


func _cache_poses(role: String, arrays: Array, rows: int, at: PackedVector3Array, facing: PackedVector3Array, lods: Dictionary, drawing: Texture2D) -> void:
	var fallen := PackedVector2Array()
	var offset := LYING * rows * WIDTH
	for id in range(0, arrays[Mesh.ARRAY_VERTEX].size(), 7):
		var point := at[offset + id]
		fallen.append(Vector2(point.x, point.z))
	_role_cache[role] = {
		"arrays": arrays,
		"lods": lods,
		"pose_points": _texture(at, rows),
		"pose_normals": _texture(facing, rows),
		"pose_rows": rows,
		"drawing": drawing,
		"lying_points": fallen,
		"aabb": AABB(Vector3(-3, -1, -3), Vector3(6, 5, 6)),
	}


func _bind_role(role: String) -> void:
	var entry: Dictionary = _role_cache[role]
	lying_points[role] = entry["lying_points"] as PackedVector2Array
	pose_lods[role] = entry["lods"] as Dictionary
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, entry["arrays"] as Array, [], entry["lods"] as Dictionary)
	mesh.custom_aabb = entry["aabb"] as AABB
	mesh.surface_set_material(0, _material(entry))
	if role in ROBED:
		_batches[role].mesh = mesh
		_bodies[role].mesh = mesh
	else:
		_batches[role] = _batch(mesh, LIVE, true, true)
		_bodies[role] = _batch(mesh, BODIES, false, true)
	if _key_index.has(role):
		_mesh_ready[_key_index[role]] = 1
	_next[role] = 0


func _chapel_bell() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var tone := _flat(Color.WHITE)
	tone.vertex_color_use_as_albedo = true
	tone.vertex_color_is_srgb = true
	AbbeyMeshes.bell().commit(mesh, tone)
	return mesh


func _material(entry: Dictionary) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	for setting: Array in [["pose_points", entry["pose_points"]], ["pose_normals", entry["pose_normals"]], ["pose_rows", entry["pose_rows"]],
			["use_vertex_color", true], ["albedo_color", Color.WHITE], ["hatch_local", true], ["shade_tone", 0.92],
			["street_dust", false], ["wash_texture", WASH]]:
		material.set_shader_parameter(setting[0] as String, setting[1])
	var drawing: Texture2D = entry["drawing"] as Texture2D
	if drawing != null:
		material.set_shader_parameter("albedo_texture", drawing)
		material.set_shader_parameter("line_ink", Ink.LINE_INK)
	return material


## The Watch without its iron: no hat, no plates, only what it strikes with.
func _shed(role: String, part: MeshInstance3D, surface: int) -> bool:
	return role == "unplated" and part.name != "Tool" and part.mesh.surface_get_material(surface).resource_name.begins_with("Metal")


## A part's place in the role's own frame, +Z forward. Tools hang on a bone.
func _place(part: Node3D, skeleton: Skeleton3D, rig: Node3D) -> Transform3D:
	var local := Transform3D.IDENTITY
	var node: Node = part
	while node != rig:
		if node is BoneAttachment3D:
			return _place(skeleton, skeleton, rig) * skeleton.get_bone_global_pose((node as BoneAttachment3D).bone_idx) * local
		local = (node as Node3D).transform * local
		node = node.get_parent()
	return Transform3D(rig.basis) * local


func _texture(points: PackedVector3Array, rows: int) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(WIDTH, rows * POSES, false, Image.FORMAT_RGBF, points.to_byte_array()))


func _batch(mesh: Mesh, slots: int, shadow: bool, posed: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = posed
	mm.mesh = mesh
	mm.instance_count = slots
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 60, 2e5))
	mm.custom_aabb = node.custom_aabb
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if posed:
		# The levels are cut from one standing pose and eat hats, hands and hems:
		# a third of a pixel is the most they may move.
		node.lod_bias = 3.0 if shadow else 1.5
	node.hide()
	add_child(node)
	_instances[mm] = node
	return mm


func _cross() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bar: Array in [[Vector3(0.14, 3.3, 0.14), 1.9], [Vector3(1.1, 0.15, 0.15), 3.0]]:
		var box := BoxMesh.new()
		box.size = bar[0]
		st.append_from(box, 0, Transform3D(Basis.IDENTITY, Vector3(0.0, bar[1], 0.42)))
	st.set_material(Ink.material(Ink.BROWN_DARK, &"Wood"))
	return st.commit()


func _torch() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pole := BoxMesh.new()
	pole.size = Vector3(0.09, 1.5, 0.09)
	var lean := Transform3D(Basis.from_euler(Vector3(0.3, 0, 0)), Vector3(0.36, 1.75, 0.45))
	st.append_from(pole, 0, lean)
	st.set_material(Ink.material(Ink.BROWN_DARK, &"Wood"))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flame := CylinderMesh.new()
	flame.top_radius = 0.0
	flame.bottom_radius = 0.2
	flame.height = 0.62
	flame.radial_segments = 5
	flame.rings = 1
	st.append_from(flame, 0, lean * Transform3D(Basis.IDENTITY, Vector3(0, 0.98, 0)))
	var fire := StandardMaterial3D.new()
	fire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.albedo_color = EnemyInk.KEY
	# A mob's torch is no warning: bone in the trial looks (look.gd).
	Look.street_flat(fire, Color("ece0c4"))
	st.set_material(fire)
	st.commit(mesh)
	return mesh


## A pitchfork held out in front, three tines of bone.
func _fork() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var lean := Transform3D(Basis.from_euler(Vector3(0.95, 0, 0)), Vector3(0.34, 1.25, 0.55))
	_boxes(mesh, [[Vector3(0.1, 2.0, 0.1), lean]], Ink.material(Ink.BROWN_DARK, &"Wood"))
	var tines := [[Vector3(0.56, 0.11, 0.1), lean * Transform3D(Basis.IDENTITY, Vector3(0, 1.0, 0))]]
	for x: float in [-0.23, 0.0, 0.23]:
		tines.append([Vector3(0.1, 0.62, 0.09), lean * Transform3D(Basis.IDENTITY, Vector3(x, 1.3, 0))])
	_boxes(mesh, tines, _flat(Woodcut.BONE_COLOR))
	return mesh


## The ratter's: a short black cudgel, knotted at the end, its one ring the enemy's.
func _stick() -> ArrayMesh:
	var k := preload("res://scripts/modes/endless/bosses/knife.gd").new()
	var grip := Vector3(0.40, 1.05, 0.42)
	var way := Vector3(0.10, 0.62, 0.78)
	k.dark.tube([grip - way * 0.22, grip + way * 0.30, grip + way * 0.62, grip + way * 0.80, grip + way * 0.98, grip + way * 1.06], [0.06, 0.075, 0.10, 0.16, 0.15, 0.04], k.INK, 7)
	k.dark.tube([grip + way * 0.72, grip + way * 0.80 + Vector3(0.22, 0.05, 0)], [0.08, 0.02], k.INK, 5)
	k.marks.tube([grip + way * 0.40, grip + way * 0.50], [0.105, 0.11], EnemyInk.KEY, 7)
	k.sliver(grip + way * 0.94 + Vector3(0, 0.15, 0.06), grip + way * 0.60 + Vector3(0, 0.09, 0.04), 0.05, Vector3(0, 0.8, 0.6))
	var figures := preload("res://scripts/modes/endless/cut_figures.gd").new()
	var mats := [figures.ink(Color.WHITE, figures.BONE, 0.05), figures.ink(Color.WHITE, figures.INK, 0.025), _flat(Color.WHITE)]
	figures.free()
	(mats[2] as StandardMaterial3D).vertex_color_use_as_albedo = true
	(mats[2] as StandardMaterial3D).vertex_color_is_srgb = true
	# Its ring is no warning: grey in the trial looks (look.gd).
	Look.street_flat(mats[2] as StandardMaterial3D, Color("8a8175"))
	return k.commit(mats)


## A pole with a cut cloth in the enemy's ink on it: the small one on those who hunt the Lead
## Rat, the great one round an Exterminator.
func _pole(tall: float, wide: float, drop: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	_boxes(mesh, [[Vector3(0.12, tall, 0.12), Transform3D(Basis.IDENTITY, Vector3(0.38, 0.4 + tall * 0.5, 0.3))]], Ink.material(Ink.BROWN_DARK, &"Wood"))
	var top := 0.4 + tall
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Seen from over the roofs, so the cloth hangs back off the pole and lies half flat.
	var rim: Array[Vector2] = [Vector2(0, 0), Vector2(wide, 0.06), Vector2(wide * 0.86, drop * 0.55), Vector2(wide, drop), Vector2(wide * 0.5, drop * 0.72), Vector2(0, drop)]
	st.set_normal(Vector3.UP)
	for i in range(1, rim.size() - 1):
		for k: int in [0, i, i + 1]:
			st.add_vertex(Vector3(0.38 + rim[k].x, top - rim[k].y * 0.72, 0.3 + rim[k].y * 0.7))
	var cloth := _flat(EnemyInk.KEY)
	# A pole's cloth is no warning: grey in the trial looks (look.gd).
	Look.street_flat(cloth, Color("8a8175"))
	st.set_material(cloth)
	st.commit(mesh)
	return mesh


## The bitten, seen from over the roofs: ragged red on the crown of the head and
## the shoulders, with a black core.
func _buboes() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for ink: Array in [[1.0, BLOOD, 0.0], [0.45, Color("1a1410"), 0.03]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.UP)
		for blot: Array in [[Vector3(0.05, 2.16, 0.02), 0.27], [Vector3(-0.36, 1.66, 0.12), 0.24], [Vector3(0.38, 1.62, -0.06), 0.21], [Vector3(-0.05, 1.45, 0.40), 0.26]]:
			var middle: Vector3 = blot[0] + Vector3(0, ink[2], ink[2] * 0.6)
			for k in 9:
				var rim := []
				for j: int in [k, k + 1]:
					var wide: float = blot[1] * ink[0] * (1.0 if j % 9 % 2 == 0 else 0.62)
					rim.append(middle + Vector3(cos(j * TAU / 9.0) * wide, -absf(sin(j * TAU / 9.0)) * wide * 0.25, sin(j * TAU / 9.0) * wide))
				st.add_vertex(middle)
				st.add_vertex(rim[0])
				st.add_vertex(rim[1])
		st.set_material(_flat(ink[1]))
		st.commit(mesh)
	return mesh


## Three cut strokes over a head: they have seen it.
func _shout() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var strokes := []
	for k: int in [-1, 0, 1]:
		strokes.append([Vector3(0.13, 0.62, 0.13), Transform3D(Basis.from_euler(Vector3(-0.5, 0, -0.55 * k)), Vector3(0.36 * k, 2.95 - 0.1 * absi(k), -0.1))])
	_boxes(mesh, strokes, _flat(EnemyInk.KEY))
	return mesh


func _boxes(mesh: ArrayMesh, parts: Array, material: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in parts:
		var box := BoxMesh.new()
		box.size = part[0]
		st.append_from(box, 0, part[1])
	st.set_material(material)
	st.commit(mesh)


func _flat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = color
	return m


func begin() -> void:
	for i in _buf_list.size():
		_buf_list[i].begin()


## `flash`: printed in paper this drawing, struck (ink_crowd's INSTANCE_CUSTOM.w).
func draw(role: String, xf: Transform3D, pose: int, plague: float, seed_value: float, flash := false) -> bool:
	return _buffers[role].put(xf, Color(pose, plague, seed_value, 1.0 if flash else 0.0))


func draw_prop(kind: String, xf: Transform3D) -> void:
	_buffers[kind].put(xf)


func finish() -> void:
	for i in _buf_list.size():
		var count := _buf_list[i].flush()
		if count > 0 and _mesh_ready[i] == 0:
			ensure_role(_key_list[i])
		var mm := _mm_list[i]
		if mm.visible_instance_count != count:
			mm.visible_instance_count = count
			_mmi_list[i].visible = count > 0

func show_count(mm: MultiMesh, count: int) -> void:
	if mm.visible_instance_count != count:
		mm.visible_instance_count = count
		_instances[mm].visible = count > 0


## A breathing person owns a single instance of the living drawing. The
## corpse renderer compacts and recolours its own visible slots every tick.
func sleeper(role: String, seed_value: float) -> MultiMeshInstance3D:
	ensure_role(role)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = (_batches[role] as MultiMesh).mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_custom_data(0, Color(LYING, 0.0, seed_value, 0.0))
	var man := MultiMeshInstance3D.new()
	man.name = "Sleeper"
	man.multimesh = mm
	man.lod_bias = 3.0
	return man


## Leaves a body in the street until BODIES more of the same trade have fallen.
func lay(role: String, xf: Transform3D, seed_value: float) -> void:
	ensure_role(role)
	var mm: MultiMesh = _bodies[role]
	var n: int = _next[role]
	mm.set_instance_transform(n, xf)
	mm.set_instance_custom_data(n, Color(LYING, 0.4, seed_value, 0.0))
	show_count(mm, maxi(mm.visible_instance_count, n + 1))
	_next[role] = (n + 1) % BODIES
	total_bodies += 1
