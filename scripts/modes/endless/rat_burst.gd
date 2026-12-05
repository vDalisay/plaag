extends Node3D
## Pooled death bursts for Colony rats (and a bigger burst for the Lead Rat).
## One hook `burst(at, size)` plays a cut burst in five drawings at 12 fps: a black
## blot struck oversize with red in it, torn into splinters with bone end-grain,
## red drops and a tooth thrown, and nothing left (cut_marks.gd). One instance of
## one MultiMeshInstance3D per burst, cap 40 live at once, so mass deaths in one
## frame stay cheap.

const Marks := preload("res://scripts/modes/endless/cut_marks.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")

## Maximum simultaneous bursts live at once; overflow recycles the oldest slot.
const CAP := 40
## Five drawings at 12 fps (~0.42 s total).
const FPS := 12.0
const FRAMES := Marks.BURST_FRAMES
const LIFE := float(FRAMES) / FPS


class Burst extends RefCounted:
	var at := Vector3.ZERO
	var size := 1.0
	var age := 0.0
	var yaw := 0.0
	var cut := 0


var total_bursts := 0
var _bursts: Array[Burst] = []
var _dice := RandomNumberGenerator.new()
var _mmi: MultiMeshInstance3D
var _mm: MultiMesh


func _ready() -> void:
	add_to_group("rat_burst")
	_dice.seed = 4073
	if DisplayServer.get_name() != "headless":
		_build_mesh()


func _build_mesh() -> void:
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = Marks.burst()
	_mm.instance_count = CAP
	_mm.visible_instance_count = 0
	var bounds := AABB(Vector3(-100000.0, -100.0, -100000.0), Vector3(200000.0, 200.0, 200000.0))
	_mm.custom_aabb = bounds
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "RatBurstMesh"
	_mmi.multimesh = _mm
	_mmi.material_override = Marks.ink(0.022)
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.custom_aabb = bounds
	add_child(_mmi)


func active_count() -> int:
	return _bursts.size()


## One hook for every dying rat: plays a brief pooled cut death burst.
func burst(at: Vector3, size := 1.0) -> void:
	if not at.is_finite():
		return
	total_bursts += 1
	var b: Burst
	if _bursts.size() >= CAP:
		# Recycle the oldest burst so the latest deaths always show.
		var oldest := 0
		var max_age := _bursts[0].age
		for i in range(1, _bursts.size()):
			if _bursts[i].age > max_age:
				max_age = _bursts[i].age
				oldest = i
		b = _bursts[oldest]
	else:
		b = Burst.new()
		_bursts.append(b)
	b.at = Vector3(at.x, 0.0, at.z)
	b.size = maxf(0.35, size)
	b.age = 0.0
	b.yaw = _dice.randf() * TAU
	b.cut = _dice.randi() % Marks.BURST_CUTS


func _process(delta: float) -> void:
	if _bursts.is_empty():
		if _mm != null and _mm.visible_instance_count != 0:
			_mm.visible_instance_count = 0
		return
	for i in range(_bursts.size() - 1, -1, -1):
		var b := _bursts[i]
		b.age += delta
		if b.age >= LIFE:
			var last := _bursts.size() - 1
			if i != last:
				_bursts[i] = _bursts[last]
			_bursts.pop_back()
	if _mm != null:
		_upload()


func _upload() -> void:
	var drawn := 0
	var lift := Layers.OVER_CROWD / Layers.LIFT_MOST
	for b in _bursts:
		var frame := clampi(floori(b.age * FPS), 0, FRAMES - 1)
		var basis := Basis(Vector3.UP, b.yaw).scaled(Vector3.ONE * b.size)
		_mm.set_instance_transform(drawn, Transform3D(basis, b.at))
		_mm.set_instance_color(drawn, Marks.shows(b.cut * FRAMES + frame, lift))
		drawn += 1
		if drawn >= CAP:
			break
	_mm.visible_instance_count = drawn
