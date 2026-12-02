## Pooled broken-ink rings on the well, trough and legacy fountain.
extends Node3D

const WorldMesh := preload("res://scripts/world/world_mesh.gd")
const Props := preload("res://scripts/town_props.gd")

const STEP := 1.0 / 12.0
const RINGS := 3
const LIFE := 2.6

var _last_ageing := Vector2(-1, -1)
var _elapsed := 0.0
var _length_offset := PackedFloat32Array()
var _ink := ShaderMaterial.new()

var _mm: MultiMesh
var _rng := RandomNumberGenerator.new()
var _centre := PackedVector3Array()     # per surface: water top centre
var _radius := PackedFloat32Array()     # per surface
var _left := PackedFloat32Array()       # per surface: s to the next ring
var _pos := PackedVector3Array()        # per ring
var _age := PackedFloat32Array()        # per ring, < 0 = idle
var _max_r := PackedFloat32Array()      # per ring
var _hidden := Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0))


## Entries give the surface centre, inner radius and optional travel along Z.
func setup(_kit: Props, surfaces: Array, seed_value: int) -> void:
	_rng.seed = seed_value
	if surfaces.is_empty():
		return
	for s: Array in surfaces:
		_centre.append(s[0])
		_radius.append(s[1])
		_length_offset.append(s[2] if s.size() > 2 else 0.0)
		_left.append(_rng.randf_range(0.0, 1.0))
	var n := surfaces.size() * RINGS
	_ink.shader = preload("res://shaders/ink/ink_ripple.gdshader")
	_ink.render_priority = 1  # drawn after the page pass, which would swallow it
	_mm = WorldMesh.multimesh(self, PlaneMesh.new(), n, _ink, true, "Ripples").multimesh
	_pos.resize(n)
	_age.resize(n)
	_max_r.resize(n)
	for i in n:
		_age[i] = -1.0
		_mm.set_instance_transform(i, _hidden)


func _process(delta: float) -> void:
	if _mm == null:
		return
	_elapsed += delta
	if _elapsed < STEP:
		return
	var advance := floorf(_elapsed / STEP) * STEP
	_elapsed -= advance
	for s in _centre.size():
		_left[s] -= advance
		if _left[s] <= 0.0:
			_left[s] = _rng.randf_range(2.8, 5.2)
			_spawn(s)
	for i in _age.size():
		if _age[i] < 0.0:
			continue
		_age[i] += advance
		var t := _age[i] / LIFE
		if t >= 1.0:
			_age[i] = -1.0
			_mm.set_instance_transform(i, _hidden)
			continue
		var r := lerpf(_max_r[i] * 0.16, _max_r[i], 1.0 - pow(1.0 - t, 2.0))
		_mm.set_instance_color(i, Color(0 if _length_offset[i / RINGS] > 0.0 else 1, 1, 1, 1.0 - t))
		_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(r, 1, r)), _pos[i]))


func _spawn(s: int) -> void:
	var base := s * RINGS
	var pick := base
	for k in RINGS:
		if _age[base + k] < 0.0:
			pick = base + k
			break
		if _age[base + k] > _age[pick]:
			pick = base + k
	var max_r := minf(0.75, _radius[s] * 0.45)
	var off := Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.0, maxf(_radius[s] - max_r - 0.1, 0.0))
	if _length_offset[s] > 0.0:
		off.y += _rng.randf_range(-_length_offset[s], _length_offset[s])
	_pos[pick] = _centre[s] + Vector3(off.x, 0.012, off.y)
	_max_r[pick] = max_r * _rng.randf_range(0.75, 1.0)
	_age[pick] = 0.0

func set_ageing(rot: float, stain: float) -> void:
	var ageing := Vector2(rot, stain)
	if ageing.is_equal_approx(_last_ageing):
		return
	_last_ageing = ageing
	_ink.set_shader_parameter("decay", rot)
	for deep: bool in [false, true]:
		var water := Ink.water_material(deep)
		water.set_shader_parameter("decay", rot)
		water.set_shader_parameter("plague", stain if deep else 0.0)

func _exit_tree() -> void:
	set_ageing(0.0, 0.0)
