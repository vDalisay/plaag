extends Node3D

signal taken
var lead: Node3D
var life := 8.0
var magnet := 0.0
var age := 0.0
var smoke := Sprite3D.new()
var frame := -1
var ink := StandardMaterial3D.new()
var ribbon := ImmediateMesh.new()

func _ready() -> void:
	smoke.texture = preload("res://Assets/ink/textures/smoke_wisps.png")
	smoke.hframes = 3
	smoke.pixel_size = 2.6 / (smoke.texture.get_width() / 3.0)
	smoke.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	smoke.render_priority = 3
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(smoke)
	var drawing := MeshInstance3D.new()
	drawing.mesh = ribbon
	drawing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drawing)
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.render_priority = 2
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_draw_curl()

func _process(delta: float) -> void:
	age += delta
	if age >= life:
		queue_free()
		return
	var distance := global_position.distance_to(lead.global_position)
	if distance < 1.45:
		taken.emit()
		queue_free()
		return
	if frame == int(age * 12.0):
		return
	frame = int(age * 12.0)
	if magnet > 0 and distance < magnet + 1.45:
		global_position = global_position.move_toward(lead.global_position, 0.48)
	else:
		position += Vector3(sin(age * 0.7), 0, cos(age * 0.5)) * 0.035
	_draw_curl()

func _draw_curl() -> void:
	smoke.frame = int(age * 2.0) % 3
	smoke.position = Vector3(sin(age * 1.6) * 0.22, 1.25 + 0.21 * sin(age * 2.1), 0)
	smoke.modulate = Color(0.63, 0.76, 0.63, 0.9 * clampf(life - age, 0.0, 1.0))
	ink.albedo_color = Color(0.22, 0.32, 0.25, clampf(life - age, 0.0, 1.0))
	ribbon.clear_surfaces()
	for strand in 2:
		ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, ink)
		for i in 41:
			var t := i / 40.0
			var angle := t * TAU * 1.15 + age * 0.8 + strand * 2.1
			var radius := (0.9 - 0.65 * t) if strand else 0.96
			var y := 0.1 + (1.65 * t if strand else 0.0)
			var normal := Vector3(cos(angle), 0.3, sin(angle))
			var point := Vector3(normal.x * radius, y, normal.z * radius)
			var width := 0.018 + 0.065 * sin(PI * t)
			ribbon.surface_add_vertex(point - normal * width)
			ribbon.surface_add_vertex(point + normal * width)
		ribbon.surface_end()
