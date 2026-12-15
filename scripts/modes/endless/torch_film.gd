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
	print("TORCH_FILM ok=true")
	get_tree().quit(0)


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
