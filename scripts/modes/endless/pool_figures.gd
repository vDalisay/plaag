extends Node3D
## Batches of shared meshes that are placed anew every frame, as street_figures.gd
## does, for things that bring their own meshes.

var _instances: Dictionary[String, MultiMeshInstance3D] = {}
var pools := {}
var counts := {}


func add(key: String, mesh: Mesh, slots: int, shadow := false, custom := false) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = custom
	mm.mesh = mesh
	mm.instance_count = slots
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 90, 2e5))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.hide()
	add_child(node)
	_instances[key] = node
	pools[key] = mm
	counts[key] = 0


func begin() -> void:
	for key: String in counts:
		counts[key] = 0


func place(key: String, xf: Transform3D, custom := Color(0, 0, 0, 0)) -> void:
	var n: int = counts[key]
	var mm: MultiMesh = pools[key]
	if n >= mm.instance_count:
		return
	mm.set_instance_transform(n, xf)
	if mm.use_custom_data:
		mm.set_instance_custom_data(n, custom)
	counts[key] = n + 1


func finish() -> void:
	for key: String in pools:
		var mm: MultiMesh = pools[key]
		if mm.visible_instance_count != counts[key]:
			mm.visible_instance_count = counts[key]
			_instances[key].visible = mm.visible_instance_count > 0
