## Dev only (--endless-probe --carrier-film --seed=43): the water carrier fleeing
## with her yoke and buckets, as a resident of the town (townsperson.gd: her own
## model, its run clip and the flee pose) and as one of the Crowd (crowd_figures.gd:
## the run baked into six drawings); and the baker, the washerwoman and the market
## seller fleeing as residents with their loads. Each is filmed twelve drawings a
## second, cropped round her, into PLAAG_TEST_ROOT as carrier_<who>_<n>.png, with one
## whole frame of each. The owner saw the carrier break while she fled (2026-12-16).
extends Node

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const DRAWINGS := 16
const CROP := 420
const RESIDENTS := ["water_carrier", "baker", "washerwoman", "market_seller"]

var game: Node
var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(0.8)
	var lead: Node3D = game._rat
	lead.god_mode = true
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	var nav: NavField = game._colony.nav
	var at := Vector2(lead.position.x, lead.position.z)

	# 1. Residents of the town whose hands are full, startled into running: the water
	# carrier (the resident's film keeps its old name) and the baker, the washerwoman and
	# the market seller with their trays and baskets (fixes3, 2026-12-16).
	for role: String in RESIDENTS:
		var her: Townsperson = null
		for s in range(1, 200):
			var p := game._spawner.person_scene.instantiate() as Townsperson
			p.rng_seed = s
			var xy := nav.resolve_xy(at + Vector2(-2.5, 1.0))
			p.position = Vector3(xy.x, 0.0, xy.y)
			p.wander_bounds = Rect2(xy - Vector2(40, 40), Vector2(80, 80))
			game.add_child(p)
			if p.role == role:
				her = p
				break
			p.queue_free()
		_say("a %s among the residents" % role, her != null)
		if her == null:
			continue
		her.rotation.y = -PI * 0.5
		her._reenter_left = 999.0  # she runs on rather than ducking indoors
		her._flee_dir = Vector3.LEFT
		her._flee_left = 30.0
		await _wait(0.6)
		_say("the %s runs (%s)" % [role, her._model.player.current_animation], her._mode == Townsperson.Mode.FLEE and her._model.player.current_animation == &"run")
		await _film("resident" if role == "water_carrier" else role, func() -> Vector3: return her.global_position)
		var fled := await _load(her)
		# Her hands stay on her load as her run clip has them (townsperson.gd FLEEING_ROLES):
		# not flung up, which threw the baker's peel over her head (+0.18 m over her crown)
		# and wrenched the baskets out to arm's length (1.4 m off her, from one hand).
		_say("the %s keeps her load (its top %+.2f m against her crown, %.2f m out from her)" % [role, fled.x, fled.y], her._flee_pose.arms.is_empty() and fled.x < 0.0)
		her.queue_free()
		await _wait(0.2)

	# 2. One of the Crowd, a market Band's water carrier, panicking.
	var crowd: Node = game.crowd
	var band: RefCounted = crowd.new_band("market")
	var spot_xy := nav.resolve_xy(at + Vector2(-2.5, 1.0))
	var spot := Vector3(spot_xy.x, 0.0, spot_xy.y)
	band.anchor = spot
	band.home = spot
	band.waiting = 1
	crowd.bands.append(band)
	var one: Person = crowd.recruit(band, spot, Vector2.ZERO)
	one.role = "water_carrier"
	one.infection.ward_left = 30.0
	one.state = Person.PANIC
	one.flee_wait = 0.0
	await _wait(0.6)
	_say("the Crowd's carrier runs (state %d, %.1f m/s)" % [one.state, one.velocity.length()], one.velocity.length() > 1.0)
	await _film("crowd", func() -> Vector3: return one.global_position + one.perch)
	print("CARRIER_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


## Sixteen drawings of whoever `where` follows, a twelfth of a second apart.
func _film(who: String, where: Callable) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root == "":
		root = ProjectSettings.globalize_path("user://")
	for n in DRAWINGS:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		if n == 0:
			img.save_jpg(root.path_join("carrier_%s_whole.jpg" % who), 0.9)
		var cam := get_viewport().get_camera_3d()
		var c := cam.unproject_position(where.call() + Vector3.UP * 1.1)
		c *= img.get_size().x / get_viewport().get_visible_rect().size.x
		var cut := Rect2i(int(c.x) - CROP / 2, int(c.y) - CROP / 2, CROP, CROP).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		if cut.has_area():
			img.get_region(cut).save_png(root.path_join("carrier_%s_%02d.png" % [who, n]))
		await _wait(1.0 / 12.0)


## Over a second of her run, how high the top of what she carries comes against the top
## of her head (x, metres: below it is negative) and how far it swings out from her (y).
func _load(her: Townsperson) -> Vector2:
	var rig: Skeleton3D = her._model.skeleton
	var head := rig.find_bone("Head")
	var worst := Vector2(-INF, 0.0)
	for n in 12:
		# The head's bone is at its neck, 2.1 up a figure whose crown is 2.58 up.
		var neck := (rig.global_transform * rig.get_bone_global_pose(head)).origin.y
		var crown := neck + (neck - her.global_position.y) * 0.48 / 2.1
		for m in her._model.root.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh == null or not her._model._is_tool(mi):
				continue
			var box := mi.global_transform * mi.get_aabb()
			worst.x = maxf(worst.x, box.end.y - crown)
			var mid := box.get_center() - her.global_position
			worst.y = maxf(worst.y, Vector2(mid.x, mid.z).length())
		await _wait(1.0 / 12.0)
	return worst


func _say(what: String, good: bool) -> void:
	_ok = _ok and good
	print("CARRIER ", "ok   " if good else "FAIL ", what)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout
