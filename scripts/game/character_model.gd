## Presentation for +Z-facing actors using the -Z-facing GLB rigs.
## The model is drawn with private ink materials (one set per actor), so its
## Infection can show as spreading ink blotches (set_plague), and a dead
## townsperson can turn into a Skeleton that keeps the tools of their trade.
extends RefCounted

var root: Node3D
var player: AnimationPlayer
var skeleton: Skeleton3D
var _mesh: MeshInstance3D
var _action: StringName
var _fallen := false
var _private: Array[ShaderMaterial] = []
var _plague_seed := randf() * 10.0


func _init(parent: Node3D, scene: PackedScene) -> void:
	root = scene.instantiate() as Node3D
	root.rotation.y = PI
	parent.add_child(root)
	player = root.find_children("*", "AnimationPlayer", true, false)[0]
	skeleton = root.find_children("*", "Skeleton3D", true, false)[0]
	_mesh = _body_mesh()
	_privatize()
	player.play(&"idle")


## The skinned body (the largest mesh under the skeleton that is not a tool).
func _body_mesh() -> MeshInstance3D:
	var best: MeshInstance3D = null
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if _is_tool(mi):
			continue
		if best == null or mi.mesh.get_surface_count() > best.mesh.get_surface_count():
			best = mi
	return best


## Gives every mesh of this actor its own copy of its ink materials.
func _privatize() -> void:
	Ink.apply(root)
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i)
			if m is ShaderMaterial:
				var local := (m as ShaderMaterial).duplicate() as ShaderMaterial
				local.set_shader_parameter("plague_seed", _plague_seed)
				mi.set_surface_override_material(i, local)
				_private.append(local)


func socket(bone: StringName) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.bone_name = bone
	skeleton.add_child(attachment)
	return attachment


## This actor's own material for a slot: an exact name ("Accent"), a surface
## prefix ("Cloth" finds "Cloth_BLUE") or a name part ("Eyes").
func private_material(slot: StringName) -> ShaderMaterial:
	var s := String(slot)
	for pass_i in 3:
		for i in _mesh.mesh.get_surface_count():
			var src := _mesh.mesh.surface_get_material(i)
			var nm := src.resource_name if src else ""
			var hit := (pass_i == 0 and nm == s) or (pass_i == 1 and nm.begins_with(s + "_")) \
					or (pass_i == 2 and nm.contains(s))
			if hit:
				return _mesh.get_surface_override_material(i) as ShaderMaterial
	return null


## True when the model has its own material for `slot` (see private_material).
func has_material(slot: StringName) -> bool:
	return private_material(slot) != null


## Infection shown as ink blotches over the whole actor (0 = clean, 1 = covered).
func set_plague(amount: float) -> void:
	for m in _private:
		m.set_shader_parameter("plague", amount)


## The tools of the trade (nodes named "Tool", "Tool2"...), if the model has them.
func tools() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for n in root.find_children("Tool*", "Node3D", true, false):
		if _is_tool(n):
			out.append(n as Node3D)
	return out


func has_tools() -> bool:
	return not tools().is_empty()


func gait(clip: StringName, pace := 1.0) -> void:
	if _fallen or (player.is_playing() and player.current_animation == _action):
		return
	if not is_equal_approx(player.speed_scale, pace):
		player.speed_scale = pace
	if player.current_animation != clip and player.has_animation(clip):
		player.play(clip, 0.08)


func action(clip: StringName, duration := 0.0) -> void:
	if _fallen or not player.has_animation(clip):
		return
	if clip == &"hurt" and player.is_playing() and player.current_animation == _action:
		return
	_action = clip
	player.speed_scale = 1.0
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


## Swaps the body for `skeleton_scene` lying in the same collapsed pose. The
## tools stay where they fell, beside the bones.
func become_skeleton(skeleton_scene: PackedScene) -> void:
	var parent := root.get_parent()
	var bones := skeleton_scene.instantiate() as Node3D
	bones.transform = root.transform
	parent.add_child(bones)
	for t in tools():
		t.reparent(bones, true)
	var old := root
	root = bones
	player = bones.find_children("*", "AnimationPlayer", true, false)[0]
	skeleton = bones.find_children("*", "Skeleton3D", true, false)[0]
	_mesh = _body_mesh()
	_private.clear()
	_privatize()
	var clip := &"lie" if player.has_animation(&"lie") else &"death"
	player.play(clip)
	player.seek(player.get_animation(clip).length, true)
	old.queue_free()


func _is_tool(n: Node) -> bool:
	var p := n
	while p != null and p != root:
		if String(p.name).begins_with("Tool"):
			return true
		p = p.get_parent()
	return false
