## Dev only (--endless-probe --torch-film --seed=43): a standing torch's pool on the
## page (page.gdshader `torches_at`, the owner's ask of 2026-12-16), with a market
## Band milling in it. Whole frames into PLAAG_TEST_ROOT: the Lead Rat beside the
## torch (torch_near), farther off so its pool burns in the night (torch_far), by a
## brazier lit before a house door, the Band brought to it (torch_brazier), and the
## same with the pools left out (torch_*_bare), to set side by side.
extends Node

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const FireProps := preload("res://scripts/world/fire_props.gd")

var game: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(0.8)
	var lead: Node3D = game._rat
	lead.god_mode = true
	lead.bot_mode = false
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	var nav: NavField = game._colony.nav
	# The standing torch nearest the Lead Rat.
	var torch: Node3D = null
	var best := INF
	for n: Node in get_tree().get_nodes_in_group(FireProps.POOL_GROUP):
		var d := (n as Node3D).global_position.distance_to(lead.global_position)
		if d < best:
			best = d
			torch = n
	print("TORCH_FILM torch ", "none" if torch == null else "%.1f m off" % best)
	if torch == null:
		get_tree().quit(1)
		return
	var foot := Vector3(torch.global_position.x, 0.0, torch.global_position.z)
	# A market Band milling round the torch.
	var crowd: Node = game.crowd
	var band: RefCounted = crowd.new_band("market")
	band.anchor = foot
	band.home = foot
	band.waiting = 6
	crowd.bands.append(band)
	var folk: Array[Person] = []
	for i in 6:
		var a := TAU * float(i) / 6.0
		var xy := nav.resolve_xy(Vector2(foot.x + cos(a) * 1.3, foot.z + sin(a) * 1.3))
		var p: Person = crowd.recruit(band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.state = Person.MILL
		p.infection.ward_left = 60.0
		folk.append(p)
	# A brazier lit before the house door nearest the torch, so a wall stands in a pool.
	var house: House = null
	best = INF
	for h: Node in get_tree().get_nodes_in_group("houses"):
		var d := (h as House).door_position.distance_to(foot)
		if d < best and (h as House).door_normal.z > 0.3:
			best = d
			house = h
	var bowl := foot
	if house != null:
		var out := Vector3(house.door_normal.x, 0.0, house.door_normal.z).normalized()
		bowl = house.door_position + out * 1.3 + out.cross(Vector3.UP) * 1.2
		bowl.y = 0.0
		FireProps.brazier(load("res://scripts/town_props.gd").new(7), game, bowl)
	var overlay: Node = get_tree().root.find_child("ParchmentOverlay", true, false)
	for shot: Array in [["near", foot, Vector3(2.6, 0, 2.2)], ["far", foot, Vector3(6.5, 0, 2.5)], ["brazier", bowl, Vector3(3.0, 0, 3.0)]]:
		if shot[0] == "brazier":
			if house == null:
				break
			for i in folk.size():
				if is_instance_valid(folk[i]):
					var a := TAU * float(i) / float(folk.size())
					var xy0 := nav.resolve_xy(Vector2(bowl.x + cos(a) * 1.6, bowl.z + sin(a) * 1.6))
					folk[i].position = Vector3(xy0.x, 0.0, xy0.y)
			band.anchor = bowl
			band.home = bowl
		var at: Vector3 = shot[1] + shot[2]
		var xy := nav.resolve_xy(Vector2(at.x, at.z))
		lead.position = Vector3(xy.x, lead.position.y, xy.y)
		lead.velocity = Vector3.ZERO
		await _wait(1.2)
		await _shot("torch_%s" % shot[0])
		if overlay != null:
			overlay.set("_no_pools", true)
			var mat := (overlay as MeshInstance3D).material_override as ShaderMaterial
			if mat != null:
				mat.set_shader_parameter("torches_n", 0)
			await _wait(0.1)
			await _shot("torch_%s_bare" % shot[0])
			overlay.set("_no_pools", false)
	if OS.get_cmdline_user_args().has("--torch-cost") and overlay != null:
		await _cost(overlay as MeshInstance3D, lead.global_position)
	print("TORCH_FILM ok=true")
	get_tree().quit(0)


## --torch-cost: what the pools cost. The overlay's own time to find and hand them over,
## and the frame's GPU time with eight pools spread over the middle of the view against
## none, in alternate blocks of sixty frames (medians), so a busy machine weighs on both.
func _cost(overlay: MeshInstance3D, mid: Vector3) -> void:
	var mat := overlay.material_override as ShaderMaterial
	var cam := get_viewport().get_camera_3d()
	var t0 := Time.get_ticks_usec()
	for i in 1000:
		overlay.call("_feed_pools", mat, cam)
	var cpu := float(Time.get_ticks_usec() - t0) / 1000.0
	overlay.set("_no_pools", true)
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var eight := PackedVector4Array()
	for i in 8:
		eight.append(Vector4(mid.x + (float(i % 4) - 1.5) * 4.0, mid.z + (float(i / 4) - 0.5) * 4.0, 2.3, 1.0))
	mat.set_shader_parameter("torches_at", eight)
	var times: Array = [[], []]
	for block in 10:
		var on := block % 2 == 0
		mat.set_shader_parameter("torches_n", 8 if on else 0)
		for f in 4:
			await RenderingServer.frame_post_draw
		for f in 60:
			await RenderingServer.frame_post_draw
			times[int(on)].append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
	mat.set_shader_parameter("torches_n", 8)
	await RenderingServer.frame_post_draw
	await _shot("torch_cost_eight")
	for k in 2:
		times[k].sort()
	print("TORCH_COST feed_us=%.1f gpu_ms_eight=%.3f gpu_ms_none=%.3f frames=%d" % [cpu, times[1][times[1].size() / 2], times[0][times[0].size() / 2], times[0].size() + times[1].size()])
	overlay.set("_no_pools", false)


func _shot(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root == "":
		root = ProjectSettings.globalize_path("user://")
	img.save_jpg(root.path_join("%s_%dx%d.jpg" % [id, img.get_width(), img.get_height()]), 0.92)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout
