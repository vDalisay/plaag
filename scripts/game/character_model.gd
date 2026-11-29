## Presentation for +Z-facing actors using the -Z-facing GLB rigs.
extends RefCounted

var root: Node3D
var player: AnimationPlayer
var skeleton: Skeleton3D
var _mesh: MeshInstance3D
var _action: StringName
var _fallen := false


func _init(parent: Node3D, scene: PackedScene) -> void:
	root = scene.instantiate() as Node3D
	root.rotation.y = PI
	parent.add_child(root)
	player = root.find_children("*", "AnimationPlayer", true, false)[0]
	skeleton = root.find_children("*", "Skeleton3D", true, false)[0]
	_mesh = root.find_children("*", "MeshInstance3D", true, false)[0]
	player.play(&"idle")


func socket(bone: StringName) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.bone_name = bone
	skeleton.add_child(attachment)
	return attachment


func private_material(slot: StringName) -> StandardMaterial3D:
	for i in _mesh.mesh.get_surface_count():
		var shared := _mesh.mesh.surface_get_material(i) as StandardMaterial3D
		if shared.resource_name == slot:
			var local := shared.duplicate() as StandardMaterial3D
			_mesh.set_surface_override_material(i, local)
			return local
	assert(false, "Missing character material " + slot)
	return null


func gait(clip: StringName) -> void:
	if _fallen or (player.is_playing() and player.current_animation == _action):
		return
	if player.current_animation != clip:
		player.play(clip, 0.08)


func action(clip: StringName, duration := 0.0) -> void:
	if _fallen:
		return
	if clip == &"hurt" and player.is_playing() and player.current_animation == _action:
		return
	_action = clip
	var rate := player.get_animation(clip).length / duration if duration > 0.0 else 1.0
	player.stop(true)
	player.play(clip, 0.04, rate)


func cancel_action(clip: StringName) -> void:
	if not _fallen and player.current_animation == clip:
		player.stop(true)
		_action = &""


func die(duration: float, during_pause := false) -> void:
	if during_pause:
		player.process_mode = Node.PROCESS_MODE_ALWAYS
	action(&"death", duration)
	_fallen = true

