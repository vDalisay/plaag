extends MultiMeshInstance3D
## Black Fog's drawing (breeds.gd, the Plague-bearers' Evolution): one flat quad
## a patch, printed by shaders/vfx_fog.gdshader after the page under every mark
## (vfx_layers.gd VEIL), so the Colony's marks and every warning go on over it.
## Every few frames it sends the shader where the swarm is packed (the sim's
## rat_density), so the fog thins to nothing over the pool and reads at its edges.

const Breeds := preload("res://scripts/modes/endless/breeds.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SHADER := preload("res://shaders/vfx_fog.gdshader")
## The swarm's squares: m a side, how many a side, sent every SEND_EVERY drawings.
const CELL := 2.2
const GRID := 48
const SEND_EVERY := 4

var _mat: ShaderMaterial
var _image: Image
var _density: ImageTexture
var _drawn := 0


func _ready() -> void:
	var quad := PlaneMesh.new()
	quad.size = Vector2(2.0, 2.0)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = Breeds.FOG_CAP
	mm.visible_instance_count = 0
	multimesh = mm
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.render_priority = Layers.VEIL
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-100000, -5, -100000), Vector3(200000, 10, 200000))
	mm.custom_aabb = custom_aabb
	ignore_occlusion_culling = true
	_image = Image.create_empty(GRID, GRID, false, Image.FORMAT_R8)
	_density = ImageTexture.create_from_image(_image)
	_mat.set_shader_parameter("swarm", _density)
	_mat.set_shader_parameter("swarm_size", CELL * GRID)


## The patches ({pos, r, thick, seed}) as they are this frame.
func show_fog(patches: Array, colony: Colony) -> void:
	var mm := multimesh
	var n := mini(patches.size(), mm.instance_count)
	for k in n:
		var patch: Dictionary = patches[k]
		var r := float(patch.r)
		var at: Vector3 = patch.pos
		mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(r, 1.0, r)), Vector3(at.x, 0.03, at.z)))
		mm.set_instance_custom_data(k, Color(clampf(float(patch.thick), 0.0, 1.0), float(patch.get("seed", 0.0)), 0.0, 0.0))
	mm.visible_instance_count = n
	_drawn += 1
	if n == 0 or _drawn % SEND_EVERY != 0:
		return
	# The squares are held to the street, so the clearing does not swim.
	var lead := colony.lead_position()
	var centre := Vector3(roundf(lead.x / CELL) * CELL, 0.0, roundf(lead.z / CELL) * CELL)
	_image.set_data(GRID, GRID, false, Image.FORMAT_R8, colony.sim.rat_density(centre, CELL, GRID))
	_density.update(_image)
	_mat.set_shader_parameter("swarm_origin", Vector2(centre.x, centre.z) - Vector2.ONE * CELL * GRID * 0.5)
