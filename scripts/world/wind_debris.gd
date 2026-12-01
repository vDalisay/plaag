## Four ink scraps share one draw. Their vertex poses follow the town wind.
extends MultiMeshInstance3D

func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(.18,.10)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/ink/wind_scrap.gdshader")
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = quad
	multimesh.instance_count = 4
	for i in 4:
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY,
				Vector3(-12+i*4,.15,-6+i*3.5)))
	extra_cull_margin = 12
