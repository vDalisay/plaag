## Drives the parchment post-process quad.
## Feeds the sun direction (in view space) to the shader every frame so the
## normal-based tone bands follow the real light. Also sums the camera's travel
## into `page_scroll`, which pins the page's procedural patterns to the town (see
## page.gdshader).
##
## The page is the whole look and nothing a player presses takes it away: a dev
## toggle on Tab hid this quad until 2026-12-05, and an Alt+Tab or a stray Tab
## left the street in its raw colours for the rest of the Run.
##
## It also hands the page the torches' pools (page.gdshader `torches_at`, the
## owner's ask of 2026-12-16): the standing torches and braziers nearest the middle
## of the view (fire_props.gd POOL_GROUP), each pool's reach breathing with its
## light's flicker. `--no-torch-pools` leaves them out, to measure what they cost.
extends MeshInstance3D

## Pools on the page at once, the nearest first, and how far each reaches (metres;
## about 4 m across, its outer half hatched).
const POOLS := 8
const POOL_REACH := 2.3

@export var sun: DirectionalLight3D

## Camera travel along its right/up axes in view heights. Summed in 64-bit so
## a long Endless walk never drifts against the street.
var _scroll_x := 0.0
var _scroll_y := 0.0
var _last_cam := Vector3.INF
var _pools := PackedVector4Array()
var _pools_n := 0
var _no_pools := false


func _ready() -> void:
	_no_pools = OS.get_cmdline_user_args().has("--no-torch-pools")
	_pools.resize(POOLS)


func _process(_delta: float) -> void:
	# Whichever page the quad prints with now: a mode gives the Run its own copy.
	var material := material_override as ShaderMaterial
	if material == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	# Only the travel moves the patterns: a zoom keeps them still on screen
	# instead of sliding them about the world origin. A perspective camera
	# (debug only) uses one fixed focus distance.
	var at := cam.global_position
	if _last_cam.is_finite():
		var view_h := cam.size if cam.projection == Camera3D.PROJECTION_ORTHOGONAL \
				else 2.0 * 30.0 * tan(deg_to_rad(cam.fov) * 0.5)
		var moved := at - _last_cam
		_scroll_x += moved.dot(cam.global_basis.x) / view_h
		_scroll_y -= moved.dot(cam.global_basis.y) / view_h
	_last_cam = at
	material.set_shader_parameter("page_scroll", Vector2(_scroll_x, _scroll_y))
	_feed_pools(material, cam)
	if sun == null:
		return
	# Direction *towards* the light, expressed in the camera's view space,
	# which is the space the normal buffer uses.
	# A DirectionalLight3D shines along its -Z, so the light lies towards +Z.
	var to_light := sun.global_transform.basis.z
	var view_dir := cam.global_transform.basis.inverse() * to_light
	material.set_shader_parameter("light_dir_view", view_dir)


## The standing torches and braziers nearest the middle of the view, to the page.
func _feed_pools(material: ShaderMaterial, cam: Camera3D) -> void:
	if _no_pools or material.shader == null or not material.shader.resource_path.ends_with("ink/page.gdshader"):
		return
	# The middle of the view on the ground, and how far from it a pool may still show.
	var mid := cam.global_position
	var fwd := -cam.global_basis.z
	if fwd.y < -0.01:
		mid += fwd * (-mid.y / fwd.y)
	var view := cam.size if cam.projection == Camera3D.PROJECTION_ORTHOGONAL else 60.0
	var far := view + POOL_REACH * 2.0
	var near: Array = []
	for node: Node in get_tree().get_nodes_in_group(FireProps.POOL_GROUP):
		var light := node as FireLight
		if light == null or not light.is_visible_in_tree():
			continue
		var p := light.global_position
		var d := Vector2(p.x - mid.x, p.z - mid.z).length_squared()
		if d < far * far:
			near.append(Vector4(p.x, p.z, light.light_energy / maxf(0.001, light.base_energy), d))
	if near.is_empty() and _pools_n == 0:
		return
	near.sort_custom(func(a: Vector4, b: Vector4) -> bool: return a.w < b.w)
	var n := mini(near.size(), POOLS)
	for i in n:
		var f: Vector4 = near[i]
		_pools[i] = Vector4(f.x, f.y, POOL_REACH * (0.9 + 0.1 * f.z), 1.0)
	material.set_shader_parameter("torches_at", _pools)
	material.set_shader_parameter("torches_n", n)
	_pools_n = n
