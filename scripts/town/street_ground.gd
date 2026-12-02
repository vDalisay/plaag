## Pigment underneath the ink wash. Each lot plan shares one coloured surface
## across both facings. All paths are painted in the lot's own coordinate frame.
extends RefCounted

static var _surfaces := {}
static var _paper: ShaderMaterial
static var _sett: Mesh
static var _stone: ShaderMaterial


static func lay(chunk: Node3D, kind: String, origin: Vector3, facing: int, doors: Array, size: int) -> void:
	# Merchant modules choose their door bay for the current Year stage.
	var layout := kind + str(chunk.visual_stage) if kind == "merchant_row" else kind
	if not _surfaces.has(layout):
		var paths: Array[Vector2] = []
		for door: Vector3 in doors:
			paths.append(Vector2(door.x - origin.x, door.z - origin.z) * facing)
		if kind == "well":
			paths.append(Vector2(4.0, 3.6))
		elif kind == "market":
			paths.append(Vector2(7.5, 9.7))
			for x: float in [-8.8, 8.8]:
				for z: float in [-4.3, 4.3]:
					paths.append(Vector2(x, z))
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE * size
		plane.subdivide_width = size - 1
		plane.subdivide_depth = plane.subdivide_width
		var arrays := plane.get_mesh_arrays()
		var colors := PackedColorArray()
		var uv := PackedVector2Array()
		var noise := FastNoiseLite.new()
		noise.frequency = 1.15
		for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			colors.append(_pigment(Vector2(v.x, v.z), kind, paths, noise, size * 0.5))
			uv.append(Vector2(v.x, v.z) / 4.7)
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_TEX_UV] = uv
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_surfaces[layout] = mesh
	if not _paper:
		_paper = ShaderMaterial.new()
		_paper.shader = preload("res://shaders/ink/town_ground.gdshader")
		_paper.set_shader_parameter("wash_texture", preload("res://Assets/ink/textures/wash.png"))
		_paper.set_shader_parameter("albedo_texture", preload("res://Assets/ink/textures/town_ground.png"))
	var ground := MeshInstance3D.new()
	ground.mesh = _surfaces[layout]
	ground.material_override = _paper
	ground.position = origin
	ground.rotation.y = PI if facing < 0 else 0.0
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chunk.add_child(ground)


static func _pigment(p: Vector2, kind: String, paths: Array[Vector2], noise: FastNoiseLite, half_size: float) -> Color:
	var fleck := noise.get_noise_2dv(p)
	var verge := smoothstep(0.0, 2.8, half_size - maxf(absf(p.x), absf(p.y)))
	# Pale sage and earth share a paper value. Filled areas that differ much
	# in luminance cross an entire tone tier on the Endless page.
	var grass := 0.23 if kind in ["churchyard", "chapel"] else 0.16
	var color := Ink.CREAM.lerp(Ink.SAGE, grass + fleck * 0.07)
	if kind == "riverside":
		color = color.lerp(Ink.BROWN_LIGHT, (1.0 - smoothstep(1.9, 2.8, absf(p.y - 6.2))) * 0.18)
	if kind in ["well", "market"]:
		var water := Vector2(4.8, 3.6) if kind == "well" else Vector2(7.5, 9.7)
		color = color.lerp(Ink.BROWN_LIGHT, (1.0 - smoothstep(0.55, 1.65, p.distance_to(water))) * 0.21)
	var main := absf(p.y - sin(p.x * PI / half_size) * 0.36)
	var route := minf(main - 1.15, absf(p.x - sin(p.y * PI / half_size) * 0.65) - 0.52)
	if kind == "alley":
		route = minf(route, absf(absf(p.y) - 12.5) - 0.55)
	for door in paths:
		var join := Vector2(door.x * 0.79, 0)
		var closest := Geometry2D.get_closest_point_to_segment(p, door, join)
		route = minf(route, p.distance_to(closest) - 0.48)
	var worn := 1.0 - smoothstep(-0.25, 0.65, route + fleck * 0.85)
	var earth := Ink.CREAM.lerp(Ink.PAGE, 0.66 + fleck * 0.10)
	color = color.lerp(earth, worn)
	# All four edges meet the same paper and road mouths on adjacent chunks.
	var mouth := 1.0 - smoothstep(0.6, 2.0, minf(absf(p.x), absf(p.y)))
	color = Ink.CREAM.lerp(Ink.PAGE, 0.49 + mouth * 0.17).lerp(color, verge)
	color.a = lerpf(mouth, worn, verge)
	return color


## One batch of worn, offset stones. The two margins break away in patches
## and the occasional narrow, tilted sett leaves a pocket of earth.
static func pave(chunk: Node3D, origin: Vector3, seed_value: int, width: float, size: int) -> void:
	if not _sett:
		_sett = preload("res://scripts/world/ground_scatter.gd")._paving_block(Vector3(0.59, 0.045, 0.42))
		_stone = Ink.material(Ink.STONE, &"Stone").duplicate()
		_stone.set_shader_parameter("uv_edge_ink", true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var stones: Array[Transform3D] = []
	for row in range(-ceili(width / 0.44), ceili(width / 0.44) + 1):
		var z := row * 0.44
		var x := -size * 0.5 + 0.30 + posmod(row, 2) * 0.29
		while x < size * 0.5 - 0.28:
			var edge := width - absf(z) + 0.55 * sin(x * 0.62 + signf(z)) + 0.25 * sin(x * 1.6)
			# Short tongues of paving run out independently across the lane.
			var tongue := sin(z * 1.27 + signf(x)) * 1.4 + sin(z * 2.8)
			edge = minf(edge, (size * 0.5 - absf(x) + tongue) * 0.56 - 1.7)
			if rng.randf() < smoothstep(-0.5, 1.45, edge) * 0.93:
				var twist := Basis(Vector3.UP, rng.randf_range(-0.09, 0.09))
				var wear := rng.randf()
				var scale_x := 0.60 if wear < 0.12 else 1.0
				var sink := -0.024 if wear < 0.26 else 0.0
				stones.append(Transform3D(twist.scaled(Vector3(scale_x, 1.0, 1.0)), origin + Vector3(x, sink, z)))
			x += 0.62
	preload("res://scripts/world/world_mesh.gd").scatter(chunk, _sett, stones, _stone, "WornSetts")
