## Drives the parchment post-process quad.
## Feeds the sun direction (in view space) to the shader every frame so the
## normal-based tone bands follow the real light, and toggles the effect with Tab.
## Also sums the camera's travel into `page_scroll`, which pins the page's
## procedural patterns to the town (see page.gdshader).
extends MeshInstance3D

@export var sun: DirectionalLight3D

## Camera travel along its right/up axes in view heights. Summed in 64-bit so
## a long Endless walk never drifts against the street.
var _scroll_x := 0.0
var _scroll_y := 0.0
var _last_cam := Vector3.INF

var _material: ShaderMaterial


func _ready() -> void:
	_material = material_override as ShaderMaterial


func _process(_delta: float) -> void:
	if _material == null:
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
	_material.set_shader_parameter("page_scroll", Vector2(_scroll_x, _scroll_y))
	if sun == null:
		return
	# Direction *towards* the light, expressed in the camera's view space,
	# which is the space the normal buffer uses.
	# A DirectionalLight3D shines along its -Z, so the light lies towards +Z.
	var to_light := sun.global_transform.basis.z
	var view_dir := cam.global_transform.basis.inverse() * to_light
	_material.set_shader_parameter("light_dir_view", view_dir)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		visible = not visible
