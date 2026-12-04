extends Node3D
## Pooled death bursts for Colony rats (and a bigger burst for the Lead Rat).
## One hook `burst(at, size)` plays a brief 5-frame, 12 fps ink-and-red burst
## using existing VFX puff meshes in a single MultiMeshInstance3D (cap 40 live
## bursts at once so mass deaths in one frame stay cheap).

const Meshes := preload("res://scripts/vfx/vfx_meshes.gd")
const Recipes := preload("res://scripts/vfx/vfx_recipes.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SOLID := preload("res://shaders/vfx_solid.gdshader")

## Maximum simultaneous bursts live at once; overflow recycles the oldest slot.
const CAP := 40
## 4-5 frame burst at 12 fps (~0.42 s total).
const FPS := 12.0
const FRAMES := 5
const LIFE := float(FRAMES) / FPS
## Pieces per burst in the shared MultiMesh (3 ink lobes + 1 red core/speck).
const PARTS := 4
## Stand-in spread (~1.6x a rat's length across the burst at size = 1.0).
const BASE_SPAN := 0.82

## Relative radial offsets for the 3 ink lobes and 1 red core piece.
const PART_ANGLES := [0.0, 2.094395, 4.18879, 0.7]
const PART_DIST := [0.42, 0.50, 0.46, 0.22]
const PART_SCALE := [0.52, 0.44, 0.38, 0.34]
## Discrete frame curves (frames 0..4 at 12 fps): outward reach and piece scale.
const FRAME_SPREAD := [0.22, 0.68, 1.00, 1.18, 1.32]
const FRAME_SIZE := [0.75, 1.10, 0.92, 0.58, 0.30]
const FRAME_HEIGHT := [0.24, 0.46, 0.52, 0.36, 0.18]


class Burst extends RefCounted:
	var at := Vector3.ZERO
	var size := 1.0
	var age := 0.0
	var yaw := 0.0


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
	var mat := ShaderMaterial.new()
	mat.shader = SOLID
	mat.set_shader_parameter("glow", 0.0)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = Meshes.puff()
	_mm.instance_count = CAP * PARTS
	_mm.visible_instance_count = 0
	var bounds := AABB(Vector3(-100000.0, -100.0, -100000.0), Vector3(200000.0, 200.0, 200000.0))
	_mm.custom_aabb = bounds
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "RatBurstMesh"
	_mmi.multimesh = _mm
	_mmi.material_override = mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.custom_aabb = bounds
	add_child(_mmi)


func active_count() -> int:
	return _bursts.size()


## One hook for every dying rat: plays a brief pooled ink-and-red death burst.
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
	var ink := Color(Recipes.INK.r, Recipes.INK.g, Recipes.INK.b, lift)
	var red := Color(Recipes.RED.r, Recipes.RED.g, Recipes.RED.b, lift)
	for b in _bursts:
		var frame := clampi(floori(b.age * FPS), 0, FRAMES - 1)
		var spread: float = BASE_SPAN * b.size * FRAME_SPREAD[frame]
		var scale_k: float = b.size * FRAME_SIZE[frame]
		var height: float = FRAME_HEIGHT[frame] * b.size
		for p in PARTS:
			var a: float = b.yaw + PART_ANGLES[p] + float(frame) * 0.14
			var r: float = spread * PART_DIST[p]
			var s: float = scale_k * PART_SCALE[p]
			var pos := Vector3(b.at.x + cos(a) * r, height * (0.75 if p == 3 else 1.0), b.at.z + sin(a) * r)
			var xf := Transform3D(Basis.IDENTITY.scaled(Vector3(s, s * 0.72, s)), pos)
			_mm.set_instance_transform(drawn, xf)
			_mm.set_instance_color(drawn, red if p == 3 else ink)
			drawn += 1
			if drawn >= CAP * PARTS:
				break
		if drawn >= CAP * PARTS:
			break
	_mm.visible_instance_count = drawn
