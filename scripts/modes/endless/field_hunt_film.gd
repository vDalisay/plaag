## Opt-in film of the three Countryside Exterminators at work in the Countryside
## (--endless-probe --area=countryside --field-hunt-film --seed=43, at 3440x1440).
## Captures every attack's enemy-ink mark and its landing for:
##   1. The Field-Burner (pincer fire-line mark, creeping FirePatch front with gap, Ward II stacks)
##   2. The Mother of Cats (skirt-pour mark, feral cat pounce mark, carrying rat to fattened crone, Ward II 6-cat tide)
##   3. The Rat-Knotter (snatch mark, grown living-knot flail arc mark, flail sweep landing)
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

	# 1. The Field-Burner
	await _film_field_burner(sq)

	# 2. The Mother of Cats
	await _film_mother_of_cats(sq)

	# 3. The Rat-Knotter
	await _film_rat_knotter(sq)

	print("FIELD_HUNT_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


func _film_field_burner(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x + 1.5, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 2.4)
	var boss: Node3D = game.call_hunter("field_burner")
	if boss == null:
		_say("Field-Burner spawned", false)
		return
	boss.global_position = sq + Vector3(-5.5, 0.0, -2.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	boss.set("wind_dir", Vector3(1.0, 0.0, 0.0))
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.25)

	# Pincer fire-line mark in enemy ink with open runnable gap.
	boss.call("begin_fire_lines", sq + Vector3(1.5, 0.0, 0.0), true, false)
	await _wait(0.55)
	_say("Field-Burner pincer fire-line mark shown", (boss.get("pending_lines") as Array).size() >= 1)
	await _expose("00_field_burner_line_mark")

	# Lit FirePatch lines creeping downwind.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("lines_lit")) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts()
		await get_tree().physics_frame
	await _wait(0.95)
	_say("Field-Burner fire lines creeping downwind", (boss.get("fire_lines") as Array).size() >= 1)
	await _expose("01_field_burner_fire_creep")

	# Ward II: wind turns, 3 blazing stubble stacks + creeping fire lines.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 2)
	await _wait(1.6)
	_say("Field-Burner Ward II stubble stacks active", (boss.get("ward_stacks") as Array).size() == 3)
	await _expose("02_field_burner_ward_stacks")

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
	boss.call("begin_skirt_pour", 3, false)
	await _wait(0.55)
	_say("Mother of Cats skirt-pour mark shown", not (boss.get("pending_pour") as Dictionary).is_empty())
	await _expose("03_mother_of_cats_pour_mark")

	# Wait for cats to pour out and stage a visible cat pounce mark on an edge Follower.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("cats_spawned")) < 3 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts()
		await get_tree().physics_frame
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	var cats_arr: Array = boss.get("cats") as Array
	if not cats_arr.is_empty():
		var c0: Node3D = cats_arr[0] as Node3D
		if is_instance_valid(c0):
			c0.global_position = sq + Vector3(0.2, 0.0, 0.6)
			c0.call("begin_pounce", sq + Vector3(-1.8, 0.0, 0.6))
	await _wait(0.22)
	_say("Mother of Cats feral cat pounce marked", int(boss.get("pounces_marked")) >= 1)
	await _expose("04_mother_of_cats_cat_pounce")

	# Show fattened Mother of Cats with a cat carrying a caught Follower back to her.
	for _f in 6:
		boss.call("feed_rat")
	if not cats_arr.is_empty():
		var c0: Node3D = cats_arr[0] as Node3D
		if is_instance_valid(c0):
			c0.global_position = sq + Vector3(1.2, 0.0, -0.4)
			c0.set("carrying_rat", true)
			c0.set("carried_rat", {"is_pup": false, "breed": 0, "hp": 2.0, "maturity": 0.0})
			c0.set("mode", 3) # CARRY
			var cm: Node3D = c0.get("_carried_mesh") as Node3D
			if cm != null and is_instance_valid(cm):
				cm.visible = true
	await _wait(0.25)
	_say("Mother of Cats grown fatter with carried rat", float(boss.get("fatness_scale")) > 1.3)
	await _expose("05_mother_of_cats_carry_and_grow")

	# Ward II pouring out 6 feral cats at once.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 2)
	await _wait(1.35)
	_say("Mother of Cats Ward II 6-cat tide active", int(boss.call("living_cats", true)) == 6)
	await _expose("06_mother_of_cats_ward_tide")

	_retire_boss(boss)
	await _wait(0.35)


func _film_rat_knotter(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x - 4.5, lead.position.y, sq.z + 1.0)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 2.5)
	var boss: Node3D = game.call_hunter("rat_knotter")
	if boss == null:
		_say("Rat-Knotter spawned", false)
		return
	boss.global_position = sq + Vector3(3.0, 0.0, 0.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.25)

	# Snatch mark in enemy ink over Followers.
	boss.call("begin_snatch_mark", sq + Vector3(-1.5, 0.0, 0.5), 1.1)
	await _wait(0.55)
	_say("Rat-Knotter snatch mark shown", not (boss.get("pending_snatch") as Dictionary).is_empty())
	await _expose("07_rat_knotter_snatch_mark")

	# Grow the living knot to 8 rats and film the wider, longer flail arc mark.
	boss.call("_clear_pending_snatch")
	boss.call("clear_zone")
	var ids: PackedInt32Array = colony.sim.rat_ids()
	for k in mini(8, ids.size()):
		boss.call("catch_rat_by_id", ids[k])
	colony.settle()
	boss.call("begin_swing_mark", lead.global_position, false, 1.2)
	await _wait(0.60)
	_say("Rat-Knotter grown knot swing arc marked", int(boss.call("knot_size")) >= 6 and not (boss.get("pending_swing") as Dictionary).is_empty())
	await _expose("08_rat_knotter_knot_swing_mark")

	# Wait for the grown knot flail sweep to land and film the enemy-ink sweep trail.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("swings_landed")) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts()
		await get_tree().physics_frame
	await _wait(0.10)
	_say("Rat-Knotter grown knot swing landed", int(boss.get("swings_landed")) >= 1)
	await _expose("09_rat_knotter_knot_swing_land")

	_retire_boss(boss)
	await _wait(0.25)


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
