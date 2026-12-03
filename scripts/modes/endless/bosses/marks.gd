extends RefCounted
## Reusable jagged bands for leashes, the cut stave and the axe's score.
const Ink := preload("res://scripts/style/enemy_ink.gd")
const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
static var paint: StandardMaterial3D


static func band(parent: Node3D) -> MeshInstance3D:
	var line := MeshInstance3D.new()
	line.top_level = true
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not paint:
		paint = StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = true
	line.material_override = paint
	line.mesh = ImmediateMesh.new()
	parent.add_child(line)
	line.global_transform = Transform3D.IDENTITY
	return line


static func over_crowd(node: Node3D) -> Vector3:
	var cam := node.get_viewport().get_camera_3d()
	return cam.global_basis.z * Layers.OVER_CROWD if cam else Vector3.ZERO


static func stroke(
	line: MeshInstance3D, points: PackedVector3Array, width: float, colour := Ink.KEY, lift := Vector3.ZERO
) -> void:
	var mesh := line.mesh as ImmediateMesh
	mesh.clear_surfaces()
	if points.size() < 2:
		return
	# Both ribbons share one surface, the pale edge showing on either side.
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in 2:
		var w := width * (1.0 if layer == 0 else 0.60)
		mesh.surface_set_color(Color.FLORAL_WHITE if layer == 0 else colour)
		var up := Vector3.UP * (0.03 * layer) + lift
		for j in range(1, points.size()):
			var a := points[j - 1] + up
			var b := points[j] + up
			var across := (b - a).cross(Vector3.UP).normalized() * w
			for p: Vector3 in [a - across, b - across, b + across, a - across, b + across, a + across]:
				mesh.surface_add_vertex(p)
	mesh.surface_end()


static func token(parent: Node3D, key: String, size: float) -> Sprite3D:
	var art := Figure.stamp(key)
	parent.add_child(art)
	art.top_level = true
	art.pixel_size *= size
	art.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return art
