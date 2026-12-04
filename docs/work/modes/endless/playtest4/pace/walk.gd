extends "res://scripts/vfx/vfx_film.gd"
## Same square, formation and refill as FEEL. Each checkpoint starts a fresh Round.

var physics_start := 0
var physics_us := 0
var idle_start := 0
var idle_us := 0
var walk_case := ""
var sections := {}
var tick_log := []             # each tick: the whole, then every section
var logging := false

func start(after: float) -> void:
	var cases := PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--pace-cases="):
			cases = arg.trim_prefix("--pace-cases=").split(",")
	if cases.is_empty():
		await super(after)
		return
	var scene_id := get_tree().current_scene.get_instance_id()
	if int(Engine.get_meta("pace_scene", 0)) == scene_id:
		queue_free()
		return
	Engine.set_meta("pace_scene", scene_id)
	var index := int(Engine.get_meta("pace_index", 0))
	walk_case = cases[index]
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(after, false).timeout
	lead = get_tree().get_first_node_in_group("lead_rat") as Node3D
	await _street()
	if index + 1 == cases.size():
		get_tree().quit()
	else:
		Engine.set_meta("pace_index", index + 1)
		Engine.time_scale = 1.0
		get_tree().reload_current_scene.call_deferred()

class Stamp extends Node:
	var before: Stamp
	var last_physics := 0
	var last_idle := 0
	var physics := 0
	var cost := 0
	var idle := 0

	func _physics_process(_dt: float) -> void:
		last_physics = Time.get_ticks_usec()
		if before:
			cost = last_physics - before.last_physics
			physics += cost

	func _process(_dt: float) -> void:
		last_idle = Time.get_ticks_usec()
		if before:
			idle += last_idle - before.last_idle

func _bracket(node: Node) -> Stamp:
	var parent := node.get_parent()
	var before := Stamp.new()
	parent.add_child(before)
	parent.move_child(before, node.get_index())
	var after := Stamp.new()
	after.before = before
	parent.add_child(after)
	parent.move_child(after, node.get_index() + 1)
	return after

func _physics_process(_delta: float) -> void:
	if physics_start:
		var whole := Time.get_ticks_usec() - physics_start
		physics_us += whole
		if logging:
			var row := [whole]
			for key in sections:
				row.append(sections[key].cost)
			tick_log.append(row)

func _process(_delta: float) -> void:
	if idle_start:
		idle_us += Time.get_ticks_usec() - idle_start

func _street(_n := 110) -> void:
	var game := get_tree().current_scene
	var crowd = game.crowd
	var stock := preload("res://scripts/modes/endless/bosses/probe.gd").new()
	var natural := "--street-bands" in OS.get_cmdline_user_args()
	var minute := 20
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--pace-minute="):
			minute = int(arg.get_slice("=", 1))
	if walk_case != "":
		natural = walk_case.begins_with("n") or walk_case.begins_with("c")
		minute = walk_case.substr(1).to_int()
	for node in game.get_children():
		if node.get_script() and node.get_script().resource_path.ends_with("/endless/probe.gd"):
			node.set_process(false)
	var directions := ["move_right", "move_down", "move_left", "move_up"]
	for action in directions + ["surge"]:
		Input.action_release(action)
	game.director.elapsed = minute * 60
	game.choice_after = INF
	game._spawner._next_hunt = INF
	game.rites.paused = not natural or walk_case.begins_with("c")
	game.church.next = game.church.ORDER.size()
	_set_followers(game, 999)
	game._camera.snap()
	if not natural:
		stock.fill(game, maxi(0, 384 - crowd.people.size()))
	await _wait(24 if natural or walk_case.begins_with("w") else 1)
	while game.active != null or not game.pending.is_empty() or game.worker.is_started():
		await _wait(0.25)

	var viewport := get_viewport().get_viewport_rid()
	for key in ["crowd", "prey", "rites", "wide_street", "_colony", "effects"]:
		sections[key] = _bracket(game.get(key))
	sections.hud = _bracket(game.get_node("HUD"))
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
	var setup := 0.0
	logging = true
	var by_ticks := {}           # ticks in the frame -> its times, physics and idle
	var last_ticks: int = crowd.ticks
	var last_physics := physics_us
	var last_idle := idle_us
	var stream := PackedFloat64Array()
	var reinforcements := PackedFloat64Array()
	var peak_crowd_tick := 0
	var compiled := _pipelines()
	var made: int = crowd._made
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
		var stepped := int(crowd.ticks) - last_ticks
		last_ticks = crowd.ticks
		if not by_ticks.has(stepped):
			by_ticks[stepped] = []
		by_ticks[stepped].append([frames[-1], (physics_us - last_physics) * 0.001, (idle_us - last_idle) * 0.001])
		last_physics = physics_us
		last_idle = idle_us
		setup += RenderingServer.get_frame_setup_time_cpu()
		prev = now
		render.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		stream.append(game.stream_us * 0.001)
		reinforcements.append(game.reinforcement_us * 0.001)
		peak_crowd_tick = maxi(peak_crowd_tick, crowd.last_us)
	Input.action_release(directions[facing])
	var ticks: int = maxi(1, crowd.ticks - initial_ticks)
	var wall_ms := (prev - since) * 0.001
	frames.sort()
	var result := {"minute": minute, "natural": natural, "case": walk_case, "frames": frames.size(),
		"end": Time.get_unix_time_from_system(), "fps": frames.size() * 1000 / wall_ms,
		"mean": wall_ms / frames.size(), "p95": frames[ceili(frames.size() * 0.95) - 1],
		"p99": frames[ceili(frames.size() * 0.99) - 1], "worst": frames[-1],
		"idle": idle_us * 0.001 / frames.size(), "physics": physics_us * 0.001 / ticks,
		"render": _average(render), "gpu": _average(gpu),
		"crowd": (crowd.total_us - initial_us) * 0.001 / ticks,
		"native": game._colony.native_step_total_us * 0.001 / ticks,
		"targets": game._colony.target_snapshot_total_us * 0.001 / ticks,
		"draws": draws / frames.size(), "visible": float(visible_people) / samples,
		"people": float(people) / samples, "rats": float(rats) / samples,
		"metres": game.distance - initial_distance, "viewport": str(get_viewport().get_texture().get_size())}
	result.frames_by_ticks = {}
	for count: int in by_ticks:
		var rows: Array = by_ticks[count]
		var sum := Vector3.ZERO
		for row: Array in rows:
			sum += Vector3(row[0], row[1], row[2])
		sum /= rows.size()
		rows.sort()
		result.frames_by_ticks[count] = {"frames": rows.size(), "mean": snappedf(sum.x, 0.01), "physics": snappedf(sum.y, 0.01), "idle": snappedf(sum.z, 0.01), "p95": rows[ceili(rows.size() * 0.95) - 1]}
	logging = false
	tick_log.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var top := maxi(1, tick_log.size() / 20)
	result.worst_ticks = {}
	for k in sections.size() + 1:
		var sum := 0.0
		for i in top:
			sum += tick_log[i][k]
		result.worst_ticks["whole" if k == 0 else sections.keys()[k - 1]] = snappedf(sum * 0.001 / top, 0.01)
	result.setup = setup / frames.size()
	result.sections = {}
	result.stream_mean = _average(stream)
	stream.sort()
	reinforcements.sort()
	result.stream_max = stream[-1]
	result.reinforce_max = reinforcements[-1]
	result.last_tick_max = peak_crowd_tick * 0.001
	result.compilations = _pipelines() - compiled
	result.new_people_nodes = crowd._made - made
	for key in sections:
		var section: Stamp = sections[key]
		result.sections[key] = [section.physics * 0.001 / ticks, section.idle * 0.001 / frames.size()]
	if ClassDB.class_exists("TownTargets"):
		var people_now := get_tree().get_nodes_in_group("townsfolk")
		var ids := PackedInt64Array()
		var positions := PackedVector3Array()
		for node in people_now:
			var infection := node.get_node_or_null("Infection") as InfectionComponent
			if node is Node3D and infection and not infection.is_dead():
				ids.append(node.get_instance_id())
				positions.append(node.global_position)
		var adapter: Object = game._colony._targets
		adapter.call("send", ColonySim.new(), people_now, game._colony._find_infection)
		result.ordered_targets_match = adapter.call("matches", ids, positions)
		result.ordered_targets = ids.size()
	result.colony_digest = _colony_digest()
	print("PACE_WALK ", JSON.stringify(result))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join(walk_case + ".jpg"), 0.9)

func _set_followers(game: Node, n: int) -> void:
	var sim: ColonySim = game._colony.sim
	if sim.rat_count() >= n:
		return
	for i in maxi(0, n - sim.rat_count()):
		sim.add_rat(false, lead.global_position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i) * 0.10)
	game._colony._emit_counts_changed()

func _average(values: PackedFloat64Array) -> float:
	var sum := 0.0
	for value in values:
		sum += value
	return sum / values.size()

func _pipelines() -> int:
	var total := 0
	for monitor in range(Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION + 1):
		total += int(Performance.get_monitor(monitor))
	return total

## Outside the timed walk, replay identical native inputs independent of the host's frame rate.
func _colony_digest() -> String:
	var sim := ColonySim.new()
	var field := NavField.new()
	field.bake(Rect2(-28, -28, 56, 56), [{"xf": Transform3D.IDENTITY, "half": Vector2(2, 1)}])
	sim.set_nav_grid(field.grid())
	sim.configure({"single_wounds": true, "rat_health": 2.0, "pup_health": 1.0, "pup_maturity": 1.2})
	sim.set_townsfolk(PackedInt64Array([7, 9]), PackedVector3Array([Vector3(-3, 0, 2), Vector3(3, 0, 3)]))
	for i in 192:
		sim.add_rat(i % 5 == 0, Vector3(-5 + (i % 12) * 0.21, 0, (i / 12) * 0.25))
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	for tick in 180:
		sim.set_lead(Vector3(-5 + tick * 0.05, 0, 3), Vector3(3, 0, 0), 6.0, 1.0)
		if tick == 45:
			sim.set_surge(true, PackedVector3Array([Vector3(3, 0, 3)]))
		elif tick == 105:
			sim.set_surge(false, PackedVector3Array())
		if tick in [70, 90]:
			sim.hit_circle(Vector3(-3, 0, 2), 3.0, false, 1.0)
		sim.step(1.0 / 60.0)
		digest.update(var_to_bytes(sim.flush_events()))
		if tick % 30 == 29:
			for id in sim.rat_ids():
				digest.update(var_to_bytes(sim.rat_info(id)))
	return digest.finish().hex_encode()

