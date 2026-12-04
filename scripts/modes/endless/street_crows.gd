extends "res://scripts/world/crows.gd"
## The crows of Endless, in its own cut: the Candle's birds in all they do, drawn from
## ten held drawings (bird_meshes.gd) instead of a body with two stiff wings.

const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const SIZE := 0.80
const BURST := 0.55          # seconds of hard beating off the perch

## prey_figures.gd's, shared by every flock.
var birds: Array[ArrayMesh] = []
var _batches: Array[MultiMeshInstance3D] = []
var _count := PackedInt32Array()
var _since := PackedFloat32Array()
var _heading := PackedFloat32Array()
var _bank := PackedFloat32Array()
var _clock := 0.0
var _step := -1
var _fresh := false


func setup(kit: Props, bounds: Rect2, seed_value: int) -> void:
	super.setup(kit, bounds, seed_value)
	if birds.is_empty():
		return
	for plain in ["CrowBodies", "CrowWings"]:
		(get_node(plain) as Node3D).visible = false
	for mesh in birds:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = CAP
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(bounds.position.x - 20.0, -2.0, bounds.position.y - 20.0), Vector3(bounds.size.x + 40.0, 24.0, bounds.size.y + 40.0))
		node.visible = false
		add_child(node)
		_batches.append(node)
	_count.resize(birds.size())
	_since.resize(CAP)
	_heading.resize(CAP)
	_bank.resize(CAP)
	_since.fill(9.0)


func _process(delta: float) -> void:
	_clock += delta
	var drawing := floori(_clock * 12.0)
	_fresh = drawing != _step
	_step = drawing
	_count.fill(0)
	for i in _since.size():
		_since[i] += delta
	super._process(delta)
	for pose in _batches.size():
		var mm := _batches[pose].multimesh
		if mm.visible_instance_count != _count[pose]:
			mm.visible_instance_count = _count[pose]
			_batches[pose].visible = _count[pose] > 0


func _scatter(i: int, threat: Vector3) -> void:
	super._scatter(i, threat)
	if _batches.size():
		_since[i] = 0.0
		_bank[i] = 0.0


func _perch(i: int, s: int) -> void:
	super._perch(i, s)
	if _batches.size():
		_since[i] = 0.0


func _draw(i: int) -> void:
	if _batches.is_empty():
		super._draw(i)
		return
	var at := _pos[i]
	var own := _step + i * 5
	var pose := Birds.STAND
	var tilt := Vector3.ZERO
	if _state[i] == PERCHED:
		if _since[i] < 0.17 and _timer[i] < 2.4:
			pose = Birds.CROUCH
		elif _anim_kind[i] == 1:
			at.y += sin(PI * floorf(_anim[i] * 4.0) / 4.0) * 0.16
			pose = Birds.CROUCH if _anim[i] < 0.2 else Birds.STAND
		elif _anim_kind[i] == 2:
			pose = Birds.PECK if sin(PI * _anim[i] * 2.0) * sin(PI * _anim[i] * 2.0) > 0.35 else Birds.STAND
		elif own % 29 > 22:
			pose = Birds.LOOK
	else:
		var drawing := int(_since[i] * 12.0)
		var landing := _state[i] == LAND and _pos[i].distance_to(_slot_pos(_slot[i])) < 1.6
		if _state[i] == FLEE and drawing == 0:
			pose = Birds.CROUCH
		elif landing:
			pose = Birds.FLARE if own % 3 else Birds.UP
		elif _since[i] < BURST:
			pose = [Birds.UP, Birds.DOWN, Birds.FOLD][(drawing + i) % 3]
		elif _state[i] == LAND and _vel[i].y < -0.4:
			pose = Birds.GLIDE if own % 19 < 14 else Birds.BEAT[own & 3]
		else:
			# Four strokes or five, and it hangs on the wing a while.
			pose = Birds.GLIDE if own % (23 + i % 4) > 16 else Birds.BEAT[own & 3]
		if _fresh:
			_bank[i] = lerpf(_bank[i], wrapf(_yaw[i] - _heading[i], -PI, PI) * 12.0, 0.4)
			_heading[i] = _yaw[i]
		if not reduce_motion:
			if pose in Birds.BEAT:
				at.y += float(Birds.RISE[pose - Birds.UP]) * SIZE
			tilt.z = snappedf(clampf(-_bank[i] * 0.45, -0.7, 0.7), 0.14)
		if pose != Birds.FLARE:
			tilt.x = snappedf(clampf(-_vel[i].y * 0.08, -0.4, 0.3), 0.1)
	var lean := -0.38 if _state[i] == PERCHED else 0.0
	var turn := Basis(Vector3.RIGHT, lean) * Basis(Vector3.UP, _yaw[i]) * Basis.from_euler(tilt)
	var n := _count[pose]
	if n < CAP:
		_batches[pose].multimesh.set_instance_transform(n, Transform3D(turn.scaled(Vector3.ONE * SIZE), at))
		_count[pose] = n + 1
