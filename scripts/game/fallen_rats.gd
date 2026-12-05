extends Node3D
## The Colony's dead that a blow leaves in the street: they fly off their feet,
## come down on their backs and lie a while; those an arrow found stay under it.
## One batch, a ring that forgets the oldest. Drawn with the swarm's own rat.

const ColonyCut := preload("res://scripts/modes/endless/colony_cut.gd")
const CAP := 180
const LIE := 7.0
const FPS := 12.0

var _mm := MultiMesh.new()
var _rats: Array[Dictionary] = []


func setup(colony: Node) -> void:
	top_level = true
	var like: MultiMeshInstance3D = colony.get_node_or_null("SwarmAdults")
	if like == null or DisplayServer.get_name() == "headless":
		set_process(false)
		return
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = like.multimesh.mesh
	_mm.instance_count = CAP
	_mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	# The dead have their own lying pose, including at Reduced motion.
	node.material_override = like.material_override.duplicate()
	(node.material_override as ShaderMaterial).set_shader_parameter("ground_throws", false)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 40, 2e5))
	add_child(node)


## Where they died, thrown out from `at`: at most 40 of them are drawn.
func scatter(at: Vector3, dead: PackedVector3Array, strength: float) -> void:
	var step := maxi(1, ceili(dead.size() / (40.0 if Settings.effects_level else 20.0)))
	for k in range(0, dead.size(), step):
		bleed(dead[k], 0.9)
		var out := dead[k] - at
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		out = out.rotated(Vector3.UP, randf_range(-0.5, 0.5))
		var far := strength * randf_range(0.10, 0.75)
		_add({"from": dead[k], "to": dead[k] + out * far, "t": 0.0, "fly": 0.30 + 0.07 * far, "high": 0.3 + 0.22 * far, "keep": LIE * randf_range(0.8, 1.2),
			"yaw": randf() * TAU, "turns": randi_range(1, 2) + 0.5, "pin": false, "down": false, "size": randf_range(0.85, 1.0)})


## In the street's own record, which goes on spreading where more is spilt.
func bleed(at: Vector3, size: float) -> void:
	var crowd: Variant = get_tree().current_scene.get("crowd")
	if crowd != null:
		crowd.stains.add(at, randf(), size)


func pin(at: Vector3, keep: float) -> void:
	_add({"from": at, "to": at, "t": 0.0, "fly": 0.0, "high": 0.0, "keep": keep, "yaw": randf() * TAU, "turns": 0.25, "pin": true, "down": false, "size": randf_range(0.9, 1.0)})


func _add(rat: Dictionary) -> void:
	if not is_processing():
		return
	if rat.pin:
		bleed(rat.to, 0.35)
	if _rats.size() >= (CAP if Settings.effects_level else CAP / 2):
		_rats.pop_front()
	rat.settled_slot = -1
	# A coat of its own, so the dead keep the swarm's many marks (colony_cut.gd).
	rat.coat = randf_range(0.2, 1.0)
	_rats.append(rat)


func _process(delta: float) -> void:
	for i in range(_rats.size() - 1, -1, -1):
		_rats[i].t += delta
		if float(_rats[i].t) > float(_rats[i].keep):
			_rats.remove_at(i)
	if _rats.is_empty() and _mm.visible_instance_count == 0:
		return
	for i in _rats.size():
		var r := _rats[i]
		# A grounded body keeps its last drawing until it sinks or the ring
		# moves it to another slot. Flying/struggling rats still move each frame.
		var left := float(r.keep) - float(r.t)
		if r.settled_slot == i and left >= 0.4:
			continue
		var fly: float = 0.0 if Settings.reduce_motion else r.fly
		# The body is where it is; how it lies is drawn anew twelve times a second.
		var u := clampf(float(r.t) / fly, 0.0, 1.0) if fly > 0.0 else 1.0
		if u >= 1.0 and not r.down and not r.pin:
			r.down = true
			if i % 2 == 0:
				bleed(r.to, 0.4)
		var posed := clampf(floorf(float(r.t) * FPS) / FPS / fly, 0.0, 1.0) if fly > 0.0 else 1.0
		var at := (r.from as Vector3).lerp(r.to, u)
		at.y = 0.12 + 4.0 * float(r.high) * u * (1.0 - u)
		var basis: Basis
		if r.pin:
			# On its side under the shaft, and it kicks at first.
			var kick := 0.0 if Settings.reduce_motion else 0.25 * sin(floorf(float(r.t) * FPS) * 2.1) * clampf(1.0 - float(r.t) / 0.9, 0.0, 1.0)
			basis = Basis(Vector3.UP, float(r.yaw) + kick) * Basis(Vector3.BACK, 1.35 + kick)
			at.y = 0.2
		else:
			basis = Basis(Vector3.UP, r.yaw) * Basis(Vector3.RIGHT, TAU * float(r.turns) * posed)
			if u >= 1.0:
				basis = Basis(Vector3.UP, r.yaw) * Basis(Vector3.BACK, PI)
				at.y = 0.36
		if float(r.t) >= maxf(float(r.fly), 0.9 if r.pin else 0.0):
			r.settled_slot = i
		var sink := clampf(left / 0.4, 0.05, 1.0)
		_mm.set_instance_transform(i, Transform3D(basis.scaled(Vector3(1, sink, 1) * float(r.size)), at))
		_mm.set_instance_color(i, ColonyCut.coat(float(r.coat), 0.62 if i % 3 == 0 else 0.0))
	_mm.visible_instance_count = _rats.size()