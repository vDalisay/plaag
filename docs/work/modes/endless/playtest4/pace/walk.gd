extends "res://docs/work/modes/endless/playtest4/feel/film.gd"
## Same square, formation and refill as FEEL. Each launch starts a fresh Round.

var physics_start := 0
var physics_us := 0
var idle_start := 0
var idle_us := 0

func _physics_process(_delta: float) -> void:
	if physics_start:
		physics_us += Time.get_ticks_usec() - physics_start

func _process(_delta: float) -> void:
	if idle_start:
		idle_us += Time.get_ticks_usec() - idle_start

func _street() -> void:
	var game := get_tree().current_scene
	var crowd = game.crowd
	var stock := preload("res://scripts/modes/endless/bosses/probe.gd").new()
	var natural := "--street-bands" in OS.get_cmdline_user_args()
	var minute := 20
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--pace-minute="):
			minute = int(arg.get_slice("=", 1))
	for node in game.get_children():
		if node.get_script() and node.get_script().resource_path.ends_with("/endless/probe.gd"):
			node.set_process(false)
	var directions := ["move_right", "move_down", "move_left", "move_up"]
	for action in directions + ["surge"]:
		Input.action_release(action)
	game.director.elapsed = minute * 60
	game.choice_after = INF
	game._spawner._next_hunt = INF
	game.rites.paused = not natural
	game.church.next = game.church.ORDER.size()
	_set_followers(game, 999)
	game._camera.snap()
	if not natural:
		stock.fill(game, maxi(0, 384 - crowd.people.size()))
	await _wait(24 if natural else 1)
	while game.active != null or not game.pending.is_empty() or game.worker.is_started():
		await _wait(0.25)

	var viewport := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	process_physics_priority = 1000000
	process_priority = 1000000
	get_tree().physics_frame.connect(func(): physics_start = Time.get_ticks_usec())
	get_tree().process_frame.connect(func(): idle_start = Time.get_ticks_usec())
	set_process(true)
	game._colony.measure_native_step = true
	var frames := PackedFloat64Array()
	var render := PackedFloat64Array()
	var gpu := PackedFloat64Array()
	var since := Time.get_ticks_usec()
	var prev := since
	var initial_ticks: int = crowd.ticks
	var initial_us: int = crowd.total_us
	var initial_distance: float = game.distance
	var stock_beat := -1
	var facing := -1
	var visible_people := 0
	var people := 0
	var rats := 0
	var samples := 0
	var draws := 0.0
	print("PACE_START ", Time.get_unix_time_from_system(), " pid=", OS.get_process_id())
	while prev - since < 20000000:
		var elapsed := (prev - since) * 0.000001
		var beat := floori(elapsed * 2)
		if beat != stock_beat:
			_set_followers(game, 999)
			if not natural:
				stock.fill(game, maxi(0, 384 - crowd.people.size()))
			stock_beat = beat
			samples += 1
			for p in crowd.people:
				visible_people += int(crowd.view.has_point(Vector2(p.position.x, p.position.z)))
			people += crowd.people.size()
			rats += game._colony.sim.rat_count()
		var side := floori(elapsed / 2.5) % 4
		if side != facing:
			if facing >= 0:
				Input.action_release(directions[facing])
			Input.action_press(directions[side])
			facing = side
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frames.append((now - prev) * 0.001)
		prev = now
		render.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	Input.action_release(directions[facing])
	var ticks: int = maxi(1, crowd.ticks - initial_ticks)
	var wall_ms := (prev - since) * 0.001
	frames.sort()
	var result := {"minute": minute, "natural": natural, "frames": frames.size(),
		"end": Time.get_unix_time_from_system(), "fps": frames.size() * 1000 / wall_ms,
		"mean": wall_ms / frames.size(), "p95": frames[ceili(frames.size() * 0.95) - 1],
		"p99": frames[ceili(frames.size() * 0.99) - 1], "worst": frames[-1],
		"idle": idle_us * 0.001 / frames.size(), "physics": physics_us * 0.001 / ticks,
		"render": _average(render), "gpu": _average(gpu),
		"crowd": (crowd.total_us - initial_us) * 0.001 / ticks,
		"native": game._colony.native_step_total_us * 0.001 / ticks,
		"draws": draws / frames.size(), "visible": float(visible_people) / samples,
		"people": float(people) / samples, "rats": float(rats) / samples,
		"metres": game.distance - initial_distance, "viewport": str(get_viewport().get_texture().get_size())}
	print("PACE_WALK ", JSON.stringify(result))

func _average(values: PackedFloat64Array) -> float:
	var sum := 0.0
	for value in values:
		sum += value
	return sum / values.size()

