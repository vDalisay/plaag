extends MultiMeshInstance3D
## The way to the gate, once the Gatewarden is down (the user's call of 2026-12-11): a
## blood fog from his body to the open gate and a little through it, patches of red
## hatching (shaders/vfx_fog.gdshader, the Black Fog's, in our red) that creep along
## the way towards the gate at twelve drawings a second, coming in at his body and
## thinning out past the gate, so the way reads as a flow, not a stain. Printed after
## the page under every mark (vfx_layers.gd VEIL); paper is kept round the Lead Rat.
## No alpha: a line is red or it is not there.

const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SHADER := preload("res://shaders/vfx_fog.gdshader")
const CAP := 64
## Metres between patches along the way, and how fast they creep (m/s).
const SPACING := 3.4
const FLOW := 2.2
## A patch's radius (m), and how far its thickness wanders.
const RADIUS := 2.6
const DRAWINGS := 12.0
## Seconds it takes to come in.
const COME := 1.4

var _way := PackedVector3Array()
var _along := PackedFloat32Array()
var _length := 0.0
var _clock := 0.0
var _drawn := -1
var _mat: ShaderMaterial


## The way's points, from the body to past the gate (flat, y ignored).
func setup(way: PackedVector3Array) -> void:
	_way = way
	_along.resize(way.size())
	_length = 0.0
	for i in way.size():
		if i > 0:
			_length += Vector2(way[i].x - way[i - 1].x, way[i].z - way[i - 1].z).length()
		_along[i] = _length


func _ready() -> void:
	name = "BloodPath"
	var quad := PlaneMesh.new()
	quad.size = Vector2(2.0, 2.0)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = CAP
	mm.visible_instance_count = 0
	multimesh = mm
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.render_priority = Layers.VEIL
	_mat.set_shader_parameter("black_ink", Woodcut.RED_COLOR)
	# No swarm is sent: an empty count, so nothing clears it but the Lead Rat's paper.
	var none := Image.create_empty(1, 1, false, Image.FORMAT_R8)
	_mat.set_shader_parameter("swarm", ImageTexture.create_from_image(none))
	_mat.set_shader_parameter("paper", 2.2)
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-100000, -5, -100000), Vector3(200000, 10, 200000))
	mm.custom_aabb = custom_aabb
	ignore_occlusion_culling = true


## How many patches lie on the way now (for the checks).
func patches() -> int:
	return multimesh.visible_instance_count if multimesh else 0


func _process(delta: float) -> void:
	_clock += delta
	var drawing := int(_clock * DRAWINGS)
	if drawing == _drawn or _length <= 0.0:
		return
	_drawn = drawing
	var t := float(drawing) / DRAWINGS
	var come := clampf(t / COME, 0.0, 1.0)
	var count := mini(CAP, int(ceil(_length / SPACING)) + 1)
	var mm := multimesh
	for k in count:
		var u := fposmod(k * SPACING + t * FLOW, _length)
		var at := _at(u)
		var seed := fposmod(float(k) * 0.618, 1.0)
		# In at his body, out past the gate; each patch its own size and weight.
		var thick := (0.55 + 0.35 * seed) * smoothstep(0.0, 4.0, u) * (1.0 - smoothstep(_length - 5.0, _length, u)) * come
		var r := RADIUS * (0.8 + 0.45 * seed)
		mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(r, 1.0, r)), Vector3(at.x, 0.04, at.z)))
		mm.set_instance_custom_data(k, Color(thick, seed, 0.0, 0.0))
	mm.visible_instance_count = count


## The point `u` metres along the way.
func _at(u: float) -> Vector3:
	for i in range(1, _way.size()):
		if u <= _along[i] or i == _way.size() - 1:
			var span := maxf(0.001, _along[i] - _along[i - 1])
			return _way[i - 1].lerp(_way[i], clampf((u - _along[i - 1]) / span, 0.0, 1.0))
	return _way[0] if not _way.is_empty() else Vector3.ZERO
