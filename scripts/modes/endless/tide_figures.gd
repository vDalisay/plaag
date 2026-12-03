extends Node3D
## One cut block for the deep Colony, with running rats printed individually
## over its back. Opaque street geometry, including the paper visible in the curl.
const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const BODY := preload("res://shaders/ink/ink_tide_body.gdshader")
const RAT := preload("res://shaders/ink/ink_tide_rat.gdshader")
const SLOTS := 2048
const CRESTS := 3
const BOX := Rect2(-12, -19, 132, 126)

var _body := ShaderMaterial.new()
var _fur := ShaderMaterial.new()
var _ground: ImageTexture
var _runners: MultiMesh
var _blocks: MultiMesh
var _crests := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
var _fold := PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])
var _cuts: Array[Image] = []
var _task := -1


func setup() -> void:
	hide()
	_body.shader = BODY
	_fur.shader = RAT
	_ground = ImageTexture.create_from_image(Image.create_empty(64, SLOTS / 64, false, Image.FORMAT_RGBF))
	_fur.set_shader_parameter("ground", _ground)
	_blocks = _batch(_body, CRESTS, 18)
	_runners = _batch(_fur, SLOTS, 0)
	_task = WorkerThreadPool.add_task(_carve)


## Whips of bare tail make the foam. The white cut tapers to a point on both
## sides. A few rats clear of the block tell its material even in silhouette.
func _carve() -> void:
	var foam := PackedStringArray()
	for tuft: Array in [[26, 22, -52, 0.62], [38, 15, -28, 0.8], [55, 14, -4, 0.72], [70, 19, 24, 0.83], [79, 28, 48, 0.65]]:
		foam.append('<g transform="translate(%s %s) rotate(%s) scale(%s)"><path fill="%s" stroke="%s" stroke-width="1.1" d="M-10 4 Q-4 -1 0 -7 Q6 -17 14 -14 Q20 -12 18 -5 Q16 -13 11 -10 Q6 -7 4 0 Q1 5 -10 4Z M0 4 Q6 0 11 -4 Q17 -8 22 -2 Q17 -5 13 0 Q8 6 0 7Z"/></g>' % [tuft[0], tuft[1], tuft[2], tuft[3], Emblems.BONE, Emblems.INK])
	var carving := "".join(foam) + Emblems.figure([["wave_tide", 50, 50, 1.0]], Vector2(50, 50), 1.0)
	var running := Emblems.figure([["rat_run", 50, 50, 1.0]], Vector2(50, 50), 1.0)
	running += '<path fill="%s" d="M82 51L85 48L90 51L86 55Z"/>' % Emblems.RED
	_cuts = [Emblems.image(Emblems.svg(BOX, carving), 5), Emblems.image(Emblems.svg(Rect2(-12, 14, 122, 76), running), 1.5)]


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)


func ready_to_print() -> bool:
	if _task < 0:
		return true
	if not WorkerThreadPool.is_task_completed(_task):
		return false
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_body.set_shader_parameter("block", ImageTexture.create_from_image(_cuts[0]))
	_fur.set_shader_parameter("block", ImageTexture.create_from_image(_cuts[1]))
	_cuts.clear()
	return true


func _batch(ink: ShaderMaterial, capacity: int, cuts: int) -> MultiMesh:
	var quad := QuadMesh.new()
	quad.subdivide_width = cuts
	quad.subdivide_depth = cuts
	quad.material = ink
	ink.set_shader_parameter("lift", Layers.OVER_ROOFS)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = capacity
	mm.visible_instance_count = 0
	for i in capacity:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(fposmod(0.5 + i * 0.8191725, 1.0), fposmod(0.5 + i * 0.6710436, 1.0), fposmod(0.5 + i * 0.5497005, 1.0), i))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-80, -25, -80), Vector3(160, 100, 160))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mm


func rats(adults: PackedVector3Array, pups: PackedVector3Array) -> void:
	var bytes := adults.to_byte_array()
	bytes.append_array(pups.to_byte_array())
	bytes.resize(SLOTS * 12)
	_ground.update(Image.create_from_data(64, SLOTS / 64, false, Image.FORMAT_RGBF, bytes))
	_runners.visible_instance_count = mini(adults.size() + pups.size(), SLOTS)
	_fur.set_shader_parameter("adults", float(adults.size()))


func draw(at: Vector3, heading: Vector3, lead: Vector3, crests: Array[Dictionary], wide: float, tall: float, share: Vector2, clock: float, calm: bool) -> void:
	position = at
	for k in crests.size():
		var c := crests[k]
		_crests[k] = Vector4(c.front, wide * lerpf(1.0, c.size, 0.6), c.m, tall * float(c.size))
		_fold[k] = Vector3(c.up, c.curl, c.flat)
	_blocks.visible_instance_count = crests.size()
	for ink: ShaderMaterial in [_body, _fur]:
		ink.set_shader_parameter("crest", _crests)
		ink.set_shader_parameter("fold", _fold)
		ink.set_shader_parameter("origin", at)
		ink.set_shader_parameter("heading", Vector2(heading.x, heading.z))
		ink.set_shader_parameter("lead_at", lead)
		ink.set_shader_parameter("beat", clock)
		ink.set_shader_parameter("calm", calm)
	_fur.set_shader_parameter("share", share)
	_fur.set_shader_parameter("resolved", clampf(wide * 1.3, 10.0, 40.0) * (0.5 if Settings.effects_level == 0 else 1.0))

