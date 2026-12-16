## Opt-in film of the three Plague Pits Exterminators at work in the Plague Pits
## (--endless-probe --area=pits --pits-hunt-film --seed=43, at 3440x1440).
## Captures every attack's enemy-ink mark and its landing for:
##   1. The Fumigator (pot mark, drifting downwind smoke, Ward multi-pot cloud)
##   2. The Gravedigger Captain (trench mark, open blocking trench, cave-in mark, cave-in collapse)
##   3. The Charnel Abbot (pyre + burning bone arc & landing mark, joined fire, Ward pyres)
extends Node

var game: Node
var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(0.8)
	if not is_instance_valid(game):
		_say("pits scene valid", false)
		get_tree().quit(1)
		return
	var area_id: String = str(game.get("area_id"))
	_say("running in Plague Pits", area_id == "pits")
	if area_id != "pits":
		print("PITS_HUNT_FILM ok=", _ok)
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
	_ensure_followers(sim, colony.nav, lead.position, 36, 2.5)
	colony.sim.relayout()
	colony._emit_counts_changed()
	if game._camera != null and game._camera.has_method("snap"):
		game._camera.call("snap")
	await _wait(0.4)

	# 1. The Fumigator
	await _film_fumigator(sq)

	# 2. The Gravedigger Captain
	await _film_gravedigger(sq)

	# 3. The Charnel Abbot
	await _film_bone_burner(sq)

	print("PITS_HUNT_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


func _film_fumigator(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x - 3.0, lead.position.y, sq.z + 2.0)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 2.4)
	var boss: Node3D = game.call_hunter("fumigator")
	if boss == null:
		_say("Fumigator spawned", false)
		return
	boss.global_position = sq + Vector3(-5.0, 0.0, -1.5)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	boss.set("wind_dir", Vector3(1.0, 0.0, 0.0))
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.25)

	# Pot mark in enemy ink before landing.
	boss.call("begin_pot_mark", sq, 2)
	await _wait(0.55)
	_say("Fumigator pot mark shown", (boss.get("pending_marks") as Array).size() >= 1)
	await _expose("00_fumigator_pot_mark")

	# Wait for pots to land and smoke to drift downwind.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("pots_placed")) < 2 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts()
		await get_tree().physics_frame
	await _wait(1.1)
	_say("Fumigator smoke drifting downwind", (boss.get("pots") as Array).size() >= 2)
	await _expose("01_fumigator_smoke_drift")

	# Ward II multi-pot cloud after wind shift.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 2)
	await _wait(1.7)
	_say("Fumigator Ward II cloud active", int(boss.call("_active_ward_pots")) == 4)
	await _expose("02_fumigator_ward_cloud")

	_retire_boss(boss)
	await _wait(0.35)


func _film_gravedigger(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x - 4.2, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 2.2)
	var boss: Node3D = game.call_hunter("gravedigger_captain")
	if boss == null:
		_say("Gravedigger Captain spawned", false)
		return
	boss.global_position = sq + Vector3(5.5, 0.0, 0.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.25)

	# Trench dig mark in enemy ink.
	var forced := {"origin": sq, "axis": Vector3(0.0, 0.0, 1.0), "length": 9.2}
	boss.call("begin_dig_trench", lead.global_position, Vector3.RIGHT, false, forced)
	await _wait(0.55)
	_say("Gravedigger Captain trench mark shown", not (boss.get("pending_dig") as Dictionary).is_empty())
	await _expose("03_gravedigger_trench_mark")

	# Wait for open blocking trench.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("trenches_dug")) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts()
		await get_tree().physics_frame
	_ensure_followers(colony.sim, colony.nav, sq + Vector3.RIGHT * 1.5, 36, 1.0)
	await _wait(0.45)
	_say("Gravedigger Captain open trench blocking", (boss.get("trenches") as Array).size() == 1)
	await _expose("04_gravedigger_trench_open")

	# Wait for cave-in warning mark.
	var trenches: Array = boss.get("trenches") as Array
	var trench0: Dictionary = trenches[0] as Dictionary
	boss._step_trenches(9.8, lead)
	t0 = Time.get_ticks_msec()
	while str(trench0["state"]) == "open" and Time.get_ticks_msec() - t0 < 6500:
		boss.set("remaining", 99.0)
		_clear_interrupts()
		await get_tree().physics_frame
	await _wait(0.65)
	_say("Gravedigger Captain cave-in mark shown", str(trench0["state"]) == "cave_warn")
	await _expose("05_gravedigger_cave_mark")

	# Wait for cave-in collapse.
	t0 = Time.get_ticks_msec()
	while int(boss.get("cave_ins")) < 1 and Time.get_ticks_msec() - t0 < 3000:
		boss.set("remaining", 99.0)
		_clear_interrupts()
		await get_tree().physics_frame
	await _wait(0.12)
	_say("Gravedigger Captain cave-in landed", int(boss.get("cave_ins")) >= 1)
	await _expose("06_gravedigger_cave_in")
	await _wait(0.5)
	await _expose("06b_filled")
	boss.global_position = lead.global_position + Vector3.RIGHT * 7.0
	boss.playground_move("spadeful")
	await _wait(0.92)
	await _expose("06c_quicklime_mark")
	await _wait(0.8)
	await _expose("06d_quicklime")

	_retire_boss(boss)
	await _wait(0.35)


func _film_bone_burner(sq: Vector3) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.position = Vector3(sq.x - 5.0, lead.position.y, sq.z + 1.0)
	lead.velocity = Vector3.ZERO
	_ensure_followers(colony.sim, colony.nav, lead.position, 36, 2.4)
	var boss: Node3D = game.call_hunter("bone_burner")
	if boss == null:
		_say("Charnel Abbot spawned", false)
		return
	boss.global_position = lead.global_position + Vector3.BACK * 6.0
	boss.establish_pyre(boss.global_position)
	boss.enter("walk", 99.0)
	boss.has_arrived = true
	# Followers approach the Lead from the other side of the raised wall.
	_say("Wall warns", boss.playground_move("wall"))
	await _wait(0.9)
	await _expose("07_wall_mark")
	await _wait(0.58)
	await _expose("07a_rising")
	await _wait(0.12)
	_ensure_followers(colony.sim, colony.nav, lead.position - Vector3.BACK * 5.5, 36, 1.0)
	await _wait(0.36)
	_say("Wall blocks", boss.walls.size() == 1)
	await _expose("07b_wall")
	boss.global_position = lead.global_position + Vector3.RIGHT * 6.0
	boss.establish_pyre(boss.global_position)
	_say("Abbot throws", boss.playground_move("bones"))
	await _wait(1.03)
	await _expose("08_bones_mark")
	await _wait(0.8)
	await _expose("08b_bones_fire")
	boss._clear_fires()
	boss.global_position = lead.global_position + Vector3.RIGHT * 3.8
	_say("Abbot swings", boss.playground_move("lantern"))
	await _wait(0.85)
	await _expose("08c_lantern_mark")
	await _wait(0.9)
	await _expose("08d_lantern_fire")
	boss._clear_fires()
	_say("Pyre bursts", boss.playground_move("barrage"))
	await _wait(0.96)
	await _expose("08e_spokes")
	await _wait(0.94)
	await _expose("08f_skulls")
	await _wait(0.34)
	await _expose("08g_skulls")

	# Ward II blazing pyres.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 2)
	await _wait(0.85)
	_say("Charnel Abbot Ward II blazing pyres active", (boss.get("ward_pyres") as Array).size() == 2)
	await _expose("09_bone_burner_ward_pyres")
	if not boss.walls.is_empty():
		await _wait(maxf(0.01, boss.walls[0].left - 0.24))
		await _expose("09b_crumbling")
		await _wait(0.17)
		await _expose("09c_heap")
		await _wait(0.15)
		_say("Wall cleared", boss.walls.is_empty())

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
	print("PITS_HUNT_FILM ", "ok   " if good else "FAIL ", what_)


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
	picture.save_jpg(dir_path.path_join("pits_hunt_%s_%dx%d.jpg" % [id, picture.get_width(), picture.get_height()]), 0.9)
