extends Node3D

var stage := 0

func _ready() -> void:
	var shot := ""
	var proofs := OS.get_cmdline_user_args().has("--proofs")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="):
			stage = clampi(int(arg.trim_prefix("--stage=")), 0, 2)
		elif arg.begins_with("--shot="):
			shot = arg.trim_prefix("--shot=")
	$Sun.rotation_degrees = Vector3(-50, -45, 0)
	$Sun.light_energy = 1
	$Sun.directional_shadow_max_distance = 110
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(180, 90)
	ground.mesh = plane
	ground.material_override = Ink.material(Ink.PAGE, &"Ground")
	add_child(ground)
	var buildings := ["gabled_house_1", "cottage", "inn", "warehouse", "gabled_house_2", "workshop"]
	for i in buildings.size():
		var house := place("kit/buildings/" + buildings[i], (i - 2.5) * 9.1, -5)
		for roof in house.find_children("Roof_Y*", "Node3D", true, false):
			roof.visible = roof.name == "Roof_Y%d" % stage
	var paving := Rect2(-24.0, 0.05, 6.4, 4.1)
	var stones := preload("res://scripts/town_props.gd").new(1183)
	stones.cobbles(self, paving.position.x, paving.end.x, paving.position.y, paving.end.y, 0.48, -100, 0)
	var scatter := preload("res://scripts/world/ground_scatter.gd").new(self, stones, stage, "slums", 1183)
	scatter.build({"paved": [paving]})
	var groups := [["well","trough"], ["handcart","barrel","barrel"], ["stall_striped"], ["gate","fence_wattle"], ["crate","crate_slatted","grain_sack","basket_grain"], ["drain_grate"]]
	for i in groups.size():
		var group: Array = groups[i]
		for j in group.size():
			var prop := place("kit/props/" + group[j], (i - 2.5) * 8.7 + (j % 2) * 2.2, 2 + floori(j / 2.0) * 2)
			if group[j] == "trough":
				prop.rotation.y = PI / 2
	var people := ["baker","carpenter","sweeper","market_seller","lead_rat"]
	for i in people.size():
		place("characters/%s/%s" % [people[i], people[i]], -14 + i * 5, 9)
	if proofs:
		place("kit/props/tree_a", 24, 8)
		place("kit/props/tree_b", 27, 10)
		place("characters/rat_catcher/rat_catcher", -23, 8)
		var infected := place("characters/baker/baker", -19, 8)
		Ink.apply(infected)
		for mesh: MeshInstance3D in infected.find_children("*", "MeshInstance3D", true, false):
			for surface in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(surface) as ShaderMaterial
				if source:
					var marked := source.duplicate() as ShaderMaterial
					marked.set_shader_parameter("plague", 0.85)
					mesh.set_surface_override_material(surface, marked)
	make_swarm()
	if not shot.is_empty():
		await get_tree().create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		get_tree().quit(get_viewport().get_texture().get_image().save_png(shot))

func place(asset: String, x: float, z: float) -> Node3D:
	var scene := load("res://Assets/" + asset + ".glb") as PackedScene
	var instance := scene.instantiate() as Node3D
	instance.position = Vector3(x, 0, z)
	add_child(instance)
	var anim := instance.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim and anim.has_animation("idle"):
		anim.play("idle")
	return instance

func make_swarm() -> void:
	var source := preload("res://Assets/characters/swarm_rat/swarm_rat.glb").instantiate()
	var body := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var vat := ShaderMaterial.new()
	vat.shader = preload("res://shaders/swarm_rat_vat.gdshader")
	vat.set_shader_parameter("run_offsets", preload("res://Assets/characters/swarm_rat/swarm_rat_vat.png"))
	vat.set_shader_parameter("albedo_texture", preload("res://Assets/characters/swarm_rat/swarm_rat_fur.png"))
	var swarm := MultiMesh.new()
	swarm.transform_format = MultiMesh.TRANSFORM_3D
	swarm.use_colors = true
	swarm.mesh = body.mesh
	source.free()
	swarm.instance_count = 30
	var rng := RandomNumberGenerator.new()
	rng.seed = 423
	for i in swarm.instance_count:
		var x := 14 + (i % 8) * 0.9 + rng.randf_range(-0.3, 0.3)
		var z := 7 + floori(i / 8.0) * 0.8
		var basis := Basis(Vector3.UP, rng.randf_range(-PI, PI)).scaled(Vector3.ONE * 0.92)
		swarm.set_instance_transform(i, Transform3D(basis, Vector3(x, 0, z)))
		swarm.set_instance_color(i, Ink.BROWN_LIGHT if i % 6 == 0 else Ink.BROWN)
	var cluster := MultiMeshInstance3D.new()
	cluster.multimesh = swarm
	cluster.material_override = vat
	add_child(cluster)
