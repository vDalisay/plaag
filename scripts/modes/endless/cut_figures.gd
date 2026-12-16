extends Node3D
## Pools of figures cut as one block each: black inside a bone rim, or bone
## inside an ink one, one mesh and one batch per pose. For the enemies of the
## street (archers, engines); the Colony has its own in street_figures.gd.

const BODY := preload("res://shaders/ink/ink_titan.gdshader")
const RIM := preload("res://shaders/ink/ink_titan_rim.gdshader")
const BONE := Color("f4e6c3")
const INK := Color("191512")

var _instances: Dictionary[String, MultiMeshInstance3D] = {}
var _pools := {}                # key -> MultiMesh
var _counts := {}
var _slots := {}
var _drawn := {}                # transforms last sent to each batch slot
## How a struck pool prints (ink_titan's `flash`): 1 in paper inside an ink line, 2 the
## same drawing the other way round, bone for ink (the Church, cast.gd).
var struck_print := 1.0


func ink(tint: Color, rim_tint: Color, width: float, tones := true) -> ShaderMaterial:
	var body := ShaderMaterial.new()
	body.shader = BODY
	body.set_shader_parameter("tint", tint)
	body.set_shader_parameter("vertex_tones", tones)
	if width > 0.0:
		body.next_pass = rim(rim_tint, width)
	return body


func rim(tint: Color, width: float) -> ShaderMaterial:
	var edge := ShaderMaterial.new()
	edge.shader = RIM
	edge.set_shader_parameter("tint", tint)
	edge.set_shader_parameter("rim_width", width)
	return edge


## Ink that keeps its colour where the page darkens.
func flat(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = tint
	return m


func pool(key: String, mesh: Mesh, slots: int, shadow := false) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = slots
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 80, 2e5))
	mm.custom_aabb = node.custom_aabb
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.hide()
	add_child(node)
	_instances[key] = node
	_pools[key] = mm
	_counts[key] = 0
	_slots[key] = slots
	var poses: Array[Transform3D] = []
	_drawn[key] = poses


## The one pool starts again before the next drawing of the page.
func restart(key: String) -> void:
	_counts[key] = 0


func holds(key: String) -> bool:
	return _pools.has(key)


func begin() -> void:
	for key: String in _counts:
		_counts[key] = 0


## `flash`: struck, printed in paper inside an ink line this drawing (ink_titan's
## `flash`, InfectionComponent.flashing): the same block from a pool of its own.
func place(key: String, xf: Transform3D, flash := false) -> void:
	if flash:
		key = _white(key)
	var n: int = _counts[key]
	if n < int(_slots[key]):
		var last: Array[Transform3D] = _drawn[key]
		if n >= last.size():
			last.append(xf)
			(_pools[key] as MultiMesh).set_instance_transform(n, xf)
		elif xf != last[n]:
			last[n] = xf
			(_pools[key] as MultiMesh).set_instance_transform(n, xf)
		_counts[key] = n + 1


func _white(key: String) -> String:
	var white := key + "/white"
	if not _pools.has(white) and _pools.has(key):
		var mm: MultiMesh = _pools[key]
		pool(white, mm.mesh, int(_slots[key]), _instances[key].cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		_instances[white].set_instance_shader_parameter(&"flash", struck_print)
	return white if _pools.has(white) else key


## A bar of unit length from one point to another.
func bar(key: String, from: Vector3, to: Vector3, width: float) -> void:
	var along := to - from
	if along.length_squared() < 0.0001:
		return
	place(key, bar_pose(from, to, width))


static func bar_pose(from: Vector3, to: Vector3, width: float) -> Transform3D:
	var along := to - from
	var length := along.length()
	var up := Vector3.UP if absf(along.y) < length * 0.95 else Vector3.RIGHT
	return Transform3D(Basis.looking_at(along, up) * Basis.from_scale(Vector3(width, width, length)), (from + to) * 0.5)


func finish() -> void:
	for key: String in _pools:
		var mm: MultiMesh = _pools[key]
		if mm.visible_instance_count != _counts[key]:
			mm.visible_instance_count = _counts[key]
			_instances[key].visible = mm.visible_instance_count > 0
