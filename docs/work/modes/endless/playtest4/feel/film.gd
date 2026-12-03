extends "res://scripts/vfx/vfx_film.gd"
## Staged FEEL shots on the real street. The survival sample uses the ordinary probe.

func start(after: float) -> void:
	if Engine.has_meta("feel_film_started"):
		queue_free()
		return
	Engine.set_meta("feel_film_started", true)
	await super(after)


func _modes() -> void:
	set_process(false)
	reparent(get_tree().root)
	for mode in ["endless", "candle", "prospect"]:
		if mode != "endless":
			Run.select_mode(mode)
			get_tree().change_scene_to_file(Run.config.round_scene)
			await get_tree().scene_changed
			await _wait(0.3)
		GameFeel.hitstop(get_tree(), 0.06, 0.15, 2)
		print("FEEL_STOP ", mode, " ordinary=", Engine.time_scale, " scene=", get_tree().current_scene.scene_file_path)
		await _wait(0.12)
		if mode == "endless":
			var marks = get_tree().current_scene.get_node("HUD")._marks
			marks.wounded.connect(func(current: float, maximum: float): print("FEEL_MARK ", current, "/", maximum))
			for reason in [GameFeel.Stop.WOUND, GameFeel.Stop.BOSS_DEATH, GameFeel.Stop.AWAKENING]:
				GameFeel.hitstop(get_tree(), 0.06, 0.15, 2, reason)
				print("FEEL_STOP allowed=", reason, " scale=", Engine.time_scale)
				await _wait(0.12)
			lead.health = 4
			lead.god_mode = false
			for i in 3:
				lead._invulnerable_left = 0.0
				lead.hit(1.5, lead.global_position + Vector3.RIGHT, "armed jab")
				print("FEEL_MISTAKE ", i + 1, " health=", lead.health, " dead=", lead.is_dead)
			await get_tree().current_scene.plates.done()
			await get_tree().process_frame
			get_tree().paused = false


func _feel() -> void:
	var game := get_tree().current_scene
	_hold_still(true)
	await _to_open()
	var cam := get_viewport().get_camera_3d()
	cam.snap()
	print("FEEL_VIEW rats=", game._colony.sim.rat_count() + 1, " metres=", cam.size)
	game.get_node("HUD")._marks.wounded.connect(func(current: float, maximum: float): print("FEEL_HEALTH ", current, "/", maximum))
	lead.god_mode = true
	var boss: Node3D = game.call_hunter("executioner")
	boss.position = lead.position + Vector3(-5, 0, -3)
	await _wait(3.8)
	for i in 4:
		game.chain.add()
	await _wait(0.35)
	await _shot("before", 1.0, 1920)
	var cat: Node3D = game.prey._put("cat", lead.position + Vector3.RIGHT * 3.2, 0)
	if cat == null:
		cat = game.prey.creatures.front()
	cat.infection.bite(30.0, 0.0)
	boss.get_node("Infection").bite(20.0, 0.0)
	game.chain.add()
	lead.health = 4
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.hit(1.5, cat.global_position, "cat")
	await _shot("struck", 1.0, 1920)
	await _wait(0.10)
	await _shot("red", 1.0, 1920)
	await _wait(0.45)
	await _shot("settled", 1.0, 1920)
	print("FEEL_WOUND health=", lead.health, " max=", lead.max_health, " reduced=", Settings.reduce_motion, " effects=", Settings.effects_level)
	lead.god_mode = true
	for n: int in [100, 400, 1000]:
		_set_followers(game, n - 1)
		cam.snap()
		print("FEEL_VIEW rats=", game._colony.sim.rat_count() + 1, " metres=", cam.size)
		await _wait(0.3)
		await _shot("view_%d" % n, 1.0, 1280)
	var before: float = cam.size
	for id in game._colony.sim.rat_ids():
		game._colony.sim.kill_rat(id)
	game._colony.settle()
	await _wait(0.2)
	print("FEEL_LOSS before=", before, " after_0.2s=", cam.size)


func _last_hits() -> void:
	var game := get_tree().current_scene
	_hold_still(true)
	await _to_open()
	lead.god_mode = true
	game.choice_after = INF
	var boss: Node3D = game.call_hunter("executioner")
	boss.global_position = lead.global_position + Vector3(-3.5, 0, -2)
	await _wait(3.8)
	var townsfolk := get_tree().get_nodes_in_group("townsfolk").filter(func(n): return n is Townsperson and not n.is_dead())
	var person: Townsperson = townsfolk.front()
	person.global_position = lead.global_position + Vector3(3.5, 0, 0)
	var cat: Node3D = game.prey._put("cat", lead.global_position + Vector3(-1, 0, 3), 0)
	var gauge: Control = game.get_node("HUD")._marks
	boss.get_node("Infection").gain_cap = 0.0
	for target: Node3D in [person, cat, boss]:
		target.get_node("Infection").bite(10000.0, 0.0)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("FEEL_LAST_HITS resident=", person.is_in_group("bitten_townsfolk"), " prey=", game.prey._last_bars.size(), " boss=", gauge.boss_kind, " boss_flashing=", gauge.boss_struck_until > Time.get_ticks_msec())
	await _shot("last_hits", 1.0, 1920)
	await _wait(0.35)
	print("FEEL_LAST_HITS_SETTLED resident=", person.is_in_group("bitten_townsfolk"), " prey=", game.prey._last_bars.size(), " boss=", gauge.boss_kind)


func _set_followers(game: Node, n: int) -> void:
	var sim: ColonySim = game._colony.sim
	if sim.rat_count() >= n:
		return
	for i in maxi(0, n - sim.rat_count()):
		sim.add_rat(false, lead.global_position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i) * 0.10)
	game._colony._emit_counts_changed()


func _street() -> void:
	set_process(false)
	var game := get_tree().current_scene
	for action in ["move_right", "move_down", "move_left", "move_up", "surge"]:
		Input.action_release(action)
	var crowd = preload("res://scripts/modes/endless/bosses/probe.gd").new()
	for node in game.get_children():
		if node.get_script() and node.get_script().resource_path.ends_with("/endless/probe.gd"):
			node.set_process(false)
	game.director.elapsed = 1200
	game.choice_after = INF
	game._spawner._next_hunt = INF
	var street_bands := "--street-bands" in OS.get_cmdline_user_args()
	game.rites.paused = not street_bands
	game.church.next = game.church.ORDER.size()
	_set_followers(game, 999)
	game._camera.snap()
	if not street_bands:
		crowd.fill(game, maxi(0, 384 - game.crowd.people.size()))
	await _wait(24 if street_bands else 1)
	while game.active != null or not game.pending.is_empty() or game.worker.is_started():
		await _wait(0.25)
	print("FEEL_READY chunks=", game.chunks.size(), " pending=", game.pending.size(), " at=", lead.position)
	var begin := Time.get_ticks_usec()
	var turn := -1
	var frames := 0
	var people_total := 0
	var visible_total := 0
	var intervals := PackedFloat32Array()
	var last_frame := begin
	var start_distance: float = game.distance
	var physics := 0.0
	var draw := 0.0
	var gpu := 0.0
	var calls := 0.0
	var primitives := 0.0
	var rid := get_viewport().get_viewport_rid()
	var profile := "--feel-profile" in OS.get_cmdline_user_args()
	if profile:
		RenderingServer.viewport_set_measure_render_time(rid, true)
	var samples := 0
	var last_stock := -1
	var directions := ["move_right", "move_down", "move_left", "move_up"]
	while Time.get_ticks_usec() - begin < 20000000:
		var elapsed := (Time.get_ticks_usec() - begin) * 0.000001
		var stock := floori(elapsed * 2)
		if stock != last_stock:
			last_stock = stock
			_set_followers(game, 999)
			if not street_bands:
				crowd.fill(game, maxi(0, 384 - game.crowd.people.size()))
		var side := floori(elapsed / 2.5) % 4
		if side != turn:
			if turn >= 0:
				Input.action_release(directions[turn])
			Input.action_press(directions[side])
			turn = side
		if frames % 30 == 0:
			samples += 1
			people_total += game.crowd.people.size()
			for person in game.crowd.people:
				if game.crowd.view.has_point(Vector2(person.position.x, person.position.z)):
					visible_total += 1
			physics += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
			calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			primitives += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			if profile:
				draw += RenderingServer.viewport_get_measured_render_time_cpu(rid)
				gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		frames += 1
		await get_tree().process_frame
		var end := Time.get_ticks_usec()
		intervals.append((end - last_frame) * 0.001)
		last_frame = end
	Input.action_release(directions[turn])
	intervals.sort()
	print("FEEL_WALK metres=", game.distance - start_distance, " p95_ms=", intervals[floori((frames - 1) * 0.95)])
	print("FEEL_STREET fps=", frames * 1000000.0 / (Time.get_ticks_usec() - begin), " crowd=", game.crowd.people.size(), " followers=", game._colony.sim.rat_count(), " metres=", game._camera.size, " viewport=", get_window().size)
	print("FEEL_RENDER draws=", roundi(calls / samples), " primitives=", roundi(primitives / samples), " vsync=", DisplayServer.window_get_vsync_mode(), " cap=", Engine.max_fps)
	print("FEEL_PHYSICS sampled_ms=", physics / samples, " crowd_mean=", float(people_total) / samples, " visible_mean=", float(visible_total) / samples)
	if profile:
		print("FEEL_FRAME render_ms=", draw / samples, " gpu_ms=", gpu / samples)
	await _shot("late_street", 1.0, 1920)
