## Opt-in film of the three Countryside Exterminators at work in the Countryside
## (--endless-probe --area=countryside --field-hunt-film --seed=43, at 3440x1440).
## The Burning Rider, Mother of Cats and Gaoler in their hunting ground.
extends Node

var game: Node
var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(0.8)
	if not is_instance_valid(game):
		_say("countryside scene valid", false)
		get_tree().quit(1)
		return
	var area_id: String = str(game.get("area_id"))
	_say("running in Countryside", area_id == "countryside")
	if area_id != "countryside":
		print("FIELD_HUNT_FILM ok=", _ok)
		get_tree().quit(1)
		return

	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	var sim: ColonySim = colony.sim
	lead.god_mode = true
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF

	# Open a wide Square for clear 3440x1440 sightlines.
	var sq: Vector3 = await _stage_square()
	lead.position = Vector3(sq.x - 4.5, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(sim, colony.nav, lead.position, 36, 2.6)
	colony.sim.relayout()
	colony._emit_counts_changed()
	if game._camera != null and game._camera.has_method("snap"):
		game._camera.call("snap")
	await _wait(0.4)

	# 1. The Burning Rider
	await _film_field_burner(sq)

	# 2. The Mother of Cats
	await _film_mother_of_cats(sq)

	# 3. The Gaoler
	await _film_rat_knotter(sq)

	print("FIELD_HUNT_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


func _film_field_burner(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x + 1.5, lead.position.y, sq.z - 3.5)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 2.4)
	var boss: Node3D = game.call_hunter("field_burner")
	if boss == null:
		_say("Burning Rider spawned", false)
		return
	# Keep the closing gate on clear ground, away from the dark track.
	boss.global_position = lead.position + Vector3(6.85, 0.0, 1.5)
	boss.has_arrived = true
	boss.enter("walk", 99.0)
	_say("Ring starts", boss.playground_move("ring"))
	await _wait(1.0)
	await _expose("01_ring_mark")
	await _wait(2.4)
	await _expose("01b_ride")
	await _wait(2.3)
	await _expose("01c_gap")
	await _wait(1.4)
	await _expose("01d_closing")
	boss.enter("walk", 3.0)
	await _wait(1.8)
	await _expose("01e_closed")
	_say("Ring closed", boss.fires.size() == 1 and boss.fires[0].area.gap <= 0.001)
	boss._clear_fires()
	boss.global_position = lead.position - Vector3.RIGHT * 7.0
	_say("Gallop starts", boss.playground_move("gallop"))
	await _wait(0.85)
	await _expose("02_gallop_mark")
	await _wait(1.6)
	await _expose("02b_gallop")
	await _wait(1.0)
	await _expose("02c_line")
	boss._clear_fires()
	boss.global_position = lead.position - Vector3.RIGHT * 6.0
	_say("Bale starts", boss.playground_move("bale"))
	await _wait(1.1)
	await _expose("02d_bale_mark")
	await _wait(0.65)
	await _expose("02da_bale_roll")
	await _wait(0.4)
	await _expose("02e_bale_roll")
	await _wait(0.55)
	await _expose("02f_burst")
	_say("Charge starts", boss.playground_move("barrage"))
	await _wait(1.0)
	await _expose("02g_rear")
	await _wait(1.08)
	await _expose("02h_charge")
	boss.raid.start_at(2)
	await _wait(0.85)
	await _expose("02i_stacks")
	_retire_boss(boss)
	await _wait(0.35)


func _film_mother_of_cats(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x - 4.0, lead.position.y, sq.z + 1.0)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 3.0)
	var boss: Node3D = game.call_hunter("mother_of_cats")
	if boss == null:
		_say("Mother of Cats spawned", false)
		return
	boss.global_position = sq + Vector3(4.5, 0.0, -1.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.25)

	# Skirt-pour enemy-ink mark before cats pour out.
	boss.playground_move("pour")
	await _wait(0.55)
	_say("Mother of Cats skirt-pour mark shown", not (boss.get("pending_pour") as Dictionary).is_empty())
	await _expose("03_mother_of_cats_pour_mark")

	await _wait(0.58)
	await _expose("04_pack")
	await _wait(0.7)
	await _expose("04b_pounce")
	await _wait(1.4)
	await _expose("04c_fight")
	boss.playground_move("tom")
	await _wait(1.1)
	await _expose("05_tom")
	await _wait(0.6)
	await _expose("05b_litter")
	await _wait(1.7)
	await _expose("05c_kills")
	print("FIELD_HUNT_FILM cats born=", boss.cats_spawned, " dead=", boss.cats_killed)
	boss.raid.start_at(2)
	await _wait(1.15)
	await _expose("06_mother_of_cats_ward_tide")

	_retire_boss(boss)
	await _wait(0.35)


func _film_rat_knotter(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x - 4.5, lead.position.y, sq.z - 3.5)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 2.5)
	var boss: Node3D = game.call_hunter("rat_knotter")
	if boss == null:
		_say("Gaoler spawned", false)
		return
	boss.global_position = lead.position - Vector3.RIGHT * 4.0
	boss.has_arrived = true
	boss.enter("walk", 99.0)
	for move in ["swing", "slam", "throw", "barrage"]:
		_say("Gaoler " + move, boss.playground_move(move))
		await _wait(0.95)
		await _expose("07_" + move + "_mark")
		if move == "throw":
			await _wait(boss.remaining - 0.1)
			await _expose("07_release")
		await _wait(boss.remaining + 0.18)
		await _expose("07_" + move + "_hit")
		if move == "throw":
			await _wait(0.28)
			await _expose("07_cast")
			_say("Chain reaches the ball in flight", _linked(boss))
			await _wait(0.44)
			await _expose("07_haul_mark")
			_say("Chain reaches the landed ball", _linked(boss))
			await _wait(1.65)
			await _expose("07_drag")
			_say("Chain reaches the dragged ball", _linked(boss))
			await _wait(0.5)
			await _expose("07_drag_in")
		if move == "barrage":
			await _wait(1.95)
			await _expose("07_spin_wide")
	_retire_boss(boss)
	await _wait(0.25)


func _linked(boss: Node3D) -> bool:
	if boss.flights.size() != 2 or boss.figure.block.mesh.has_meta(&"ball"):
		return false
	var ball: Node3D = boss.flights[0].block
	var links: Node3D = boss.flights[1]
	var centre := ball.to_global(Vector3.UP * boss.Drawings.BALL)
	return links.visible and links.to_global(Vector3(0, 0.08, 6)).distance_to(centre) < 0.01


func _retire_boss(boss: Node3D) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	var raid: Node = boss.get("raid") as Node
	if raid != null:
		if bool(raid.get("active")):
			raid.call("finish_ward")
		raid.call("cancel_shrug")
		raid.set("exhausted", 0.0)
	if boss.is_in_group("exterminator"):
		boss.remove_from_group("exterminator")
	boss.queue_free()


func _stage_square() -> Vector3:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	var sq: Vector3 = game.squares.take(game)
	lead.position = Vector3(sq.x, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3500:
		_clear_interrupts()
		await get_tree().physics_frame
		if colony.nav != null and not bool(game.dirty) and colony.nav.bounds.grow(-8.0).has_point(Vector2(sq.x, sq.z)) and not colony.nav.is_blocked_xy(sq.x, sq.z):
			break
	var resolved: Vector2 = colony.nav.resolve_xy(Vector2(sq.x, sq.z))
	return Vector3(resolved.x, 0.0, resolved.y)


func _ensure_followers(sim: ColonySim, nav: NavField, center: Vector3, want: int, radius: float) -> void:
	var ids: PackedInt32Array = sim.rat_ids()
	var list: Array[int] = []
	for rid: int in ids:
		list.append(rid)
	while list.size() < want:
		var a: float = TAU * float(list.size()) / float(maxi(1, want))
		var xy: Vector2 = nav.resolve_xy(Vector2(center.x + cos(a) * radius, center.z + sin(a) * radius))
		var rid: int = sim.add_rat(false, Vector3(xy.x, 0.0, xy.y), 0)
		if rid < 0:
			break
		list.append(rid)
	var take: int = mini(want, list.size())
	for i in take:
		var a: float = TAU * float(i) / float(maxi(1, take))
		var r: float = radius * (0.65 + 0.35 * fposmod(float(i) * 0.618, 1.0))
		var xy: Vector2 = nav.resolve_xy(Vector2(center.x + cos(a) * r, center.z + sin(a) * r))
		sim.set_rat_position(list[i], Vector3(xy.x, 0.0, xy.y))


func _clear_interrupts() -> void:
	if game.picker.visible and not game.picker.closing:
		game.picker.select("")
	if game.announce != null and bool(game.announce.call("playing")):
		game.announce.call("leave")
	if game.church.page.modal and not bool(game.church.page.get("won")):
		game.church.page._dismiss()


func _say(what_: String, good: bool) -> void:
	_ok = _ok and good
	print("FIELD_HUNT_FILM ", "ok   " if good else "FAIL ", what_)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _expose(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var picture: Image = get_viewport().get_texture().get_image()
	var dir_path: String = OS.get_environment("PLAAG_TEST_ROOT")
	if dir_path == "":
		dir_path = ProjectSettings.globalize_path("user://")
	picture.save_jpg(dir_path.path_join("field_hunt_%s_%dx%d.jpg" % [id, picture.get_width(), picture.get_height()]), 0.9)
