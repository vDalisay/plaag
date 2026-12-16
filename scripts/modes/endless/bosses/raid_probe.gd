extends Node
## Opt-in driver in the playable Round. Stages only the starting Colony and
## clock. From the opening of the hunt it steers through ordinary player input.
const COUNT := {"catcher": 60, "doctor": 90, "executioner": 120, "piper": 150, "reliquary": 180, "inquisitor": 200, "bell": 230, "archangel": 250}
const HOUR := {"catcher": 240, "doctor": 240, "executioner": 480, "piper": 480, "reliquary": 450, "inquisitor": 570, "bell": 690, "archangel": 900}
var driver: Node
var game: Node
var foe: Node
var queue := PackedStringArray()
var which := ""
var rats := -1
var build := "typical"
var ward := 0
var film := false
var seen := {}
var endurance := false
var staged_ward_only := false
var lost := 0
var ending := false
var sample := 10.0
var elapsed := 0.0
var lead_wounds := 0
var unfinished_corners := 0
var empty_corners := 0
var samples := 0
var corner_timer := 0.0
var staging := false
var ready_at := 0.0
var pursuit := false
var street_ready := false
var square := Vector3.ZERO
var passed_edge := false
const Steady := preload("res://scripts/modes/endless/bosses/steady_probe.gd")
var steady: Steady


## The previous round's minute-20 reference walk. Restock twice a second
## and use ten-second laps so continuous travel can be measured separately.
static func street_lap(probe: Node, now: float) -> void:
	if not probe.game.wide_street:
		push_error("The street lap needs the rendered Endless Round.")
		probe.set_process(false)
		probe.get_tree().quit(2)
		return
	if now >= probe.next_input:
		probe.next_input = now + 0.5
		probe._stock(1000, 3.0) # The HUD count includes the Lead Rat.
		probe._fill_street(384)
	if not probe.has_meta("lap_warmup"):
		probe.set_meta("lap_warmup", now + 2.0)
		probe.set_meta("lap_gpu", is_finite(probe.profile_from))
		probe.limit = INF
		probe.profile_from = INF
		probe.game._camera.snap()
	if not probe.has_meta("lap_start"):
		if now < float(probe.get_meta("lap_warmup")) or probe.game.crowd.count() < 384 or not probe.game.pending.is_empty() or probe.game.active:
			if now > float(probe.get_meta("lap_warmup")) + 60.0:
				push_error("Street lap could not fill the starting district. Crowd %d, pending streets %d." % [probe.game.crowd.count(), probe.game.pending.size()])
				probe.set_process(false)
				probe.get_tree().quit(1)
			return
		probe._stock(1000, 3.0)
		probe.set_meta("lap_start", now)
		probe.set_meta("lap_usec", Time.get_ticks_usec())
		probe.set_meta("lap_drawn", Engine.get_frames_drawn())
		if probe.get_meta("lap_gpu"):
			probe.profile_from = now
		probe.limit = now + 20.0
		print("STREET_LAP_START cells=", probe.game.chunks.size(), " followers=", probe.game._colony.sim.rat_count(), " crowd=", probe.game.crowd.count(), " camera=", probe.game._camera.size)
	var second := floori(now - float(probe.get_meta("lap_start")))
	if second % 5 == 0 and second != int(probe.get_meta("lap_second", -1)):
		probe.set_meta("lap_second", second)
		print("STREET_LAP_SAMPLE ", JSON.stringify({
			"age": second, "crowd": probe.game.crowd.count(),
			"camera": probe.game._camera.size, "wide": probe.game.wide_street._wide,
			"residents": probe.game.wide_street._residents.size(), "cells": probe.game.chunks.size(),
			"stream_us": probe.game.stream_us, "street_us": probe.game.wide_street.draw_us,
			"crowd_us": probe.game.crowd.last_us, "draws": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			"physics_ms": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000,
			"frame_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000,
		}))
	var keys := [&"move_right", &"move_down", &"move_left", &"move_up"]
	var leg := floori((now - float(probe.get_meta("lap_start"))) / 2.5) % 4
	for i in 4:
		if i == leg:
			Input.action_press(keys[i])
		else:
			Input.action_release(keys[i])


static func finish_street_lap(probe: Node) -> void:
	var seconds := (Time.get_ticks_usec() - int(probe.get_meta("lap_usec"))) / 1000000.0
	var frames := Engine.get_frames_drawn() - int(probe.get_meta("lap_drawn"))
	print("STREET_PRESENTED frames=%d wall_seconds=%.3f fps=%.2f gpu_timing=%s" % [frames, seconds, frames / seconds, probe.get_meta("lap_gpu")])


func setup(probe: Node, args: PackedStringArray) -> void:
	driver = probe
	game = probe.game
	for a in args:
		if a.begins_with("--raid="):
			queue = a.trim_prefix("--raid=").split(",", false)
		elif a.begins_with("--raid-rats="):
			rats = maxi(0, int(a.get_slice("=", 1)))
		elif a.begins_with("--raid-build="):
			build = a.get_slice("=", 1)
		elif a.begins_with("--ward="):
			ward = {"60": 1, "25": 2}.get(a.get_slice("=", 1), 0)
	endurance = args.has("--raid-endurance")
	pursuit = args.has("--raid-pursuit")
	street_ready = args.has("--raid-street-ready") and DisplayServer.get_name() != "headless"
	staged_ward_only = ward != 0 and args.has("--ward-only")
	film = args.has("--raid-film") and DisplayServer.get_name() != "headless"
	if args.has("--raid-gentle"):
		Settings.effects_level = 0
	var root := probe.get_tree().root
	if root.has_meta("raid_queue"):
		queue = root.get_meta("raid_queue")
		root.remove_meta("raid_queue")
	if queue.is_empty():
		probe.get_tree().quit(2)
		return
	var case := queue[0].split(":")
	which = case[0]
	if case.size() > 1:
		build = case[1]
	if case.size() > 2:
		rats = int(case[2])
	queue.remove_at(0)
	if "--steady" in args:
		steady = Steady.new()
		steady.knots = "--steady-knots" in args
		if case.size() > 3:
			steady.partner = case[3]
		if not game.hunters.SCENES.has(which) or (steady.partner != "" and not game.hunters.SCENES.has(steady.partner)):
			push_error("--steady needs hunters from the roster")
			probe.get_tree().quit(2)
			return
	if not COUNT.has(which) or build not in ["weak", "typical", "strong"]:
		push_error("Unknown raid " + which)
		probe.get_tree().quit(2)
		return
	seed(game.world_seed)
	game.church.next = 4
	game._spawner._next_hunt = INF
	game.next_hand = INF
	game.choice_after = INF
	game.requests.clear()
	game.rites.paused = true
	game.rites.movement.offered = true
	game._rat.bot_mode = false
	probe.add_child(self)
	process_mode = PROCESS_MODE_PAUSABLE
	game._rat.hurt.connect(_wounded)
	game.director.round_ended.connect(_on_round_ended)


func _on_round_ended(_reason: String) -> void:
	if ending:
		return
	if foe:
		_finish(false)
		return
	ending = true
	for key: String in ["move_right", "move_left", "move_up", "move_down", "surge"]:
		Input.action_release(key)
	var root := get_tree().root
	root.set_meta("raid_failed", true)
	get_tree().paused = false
	Engine.time_scale = 1.0
	if queue.is_empty():
		get_tree().quit(1)
	else:
		root.set_meta("raid_queue", queue)
		get_tree().reload_current_scene.call_deferred()


func _wounded(_hp: float) -> void:
	lead_wounds += 1
	if endurance:
		game._rat.health = game._rat.max_health


func _stock_colony() -> void:
	var count: int = COUNT[which] if rats < 0 else rats
	var sim: ColonySim = game._colony.sim
	for i in maxi(0, count - sim.rat_count()):
		sim.add_rat(false, game._rat.position)
	for id in sim.rat_ids():
		sim.set_rat_position(id, game._rat.position + Vector3.RIGHT.rotated(Vector3.UP, id * 2.4) * sqrt(id % maxi(1, count)) * 0.17)
	sim.relayout()
	game._colony.settle()
	game._colony._emit_counts_changed()
	game._camera.snap()


func _start() -> void:
	var hour: int = HOUR[which]
	game.director.elapsed = hour
	game.hunts = maxi(0, floori(hour / 240.0) - 1)
	game.level = 8
	game.effects.apply({})
	var kit := {"weak": [], "typical": ["gnaw", "long_teeth", "teeth"], "strong": ["gnaw", "gnaw", "gnaw", "long_teeth", "long_teeth", "hollow", "reach", "teeth"]}
	for id: String in kit[build]:
		game._chosen(id)
	_stock_colony()
	var menu := game.get_node_or_null("DevMenu") if film and ward else null
	if menu:
		menu.toggle()
		menu._ward.select(ward)
		var title: String = game.hunters.NAMES[which] if game.hunters.SCENES.has(which) else game.church.TITLES[game.church.ORDER.find(which)]
		for button: Button in menu.find_children("*", "Button", true, false):
			if button.text == title:
				button.pressed.emit()
				break
		foe = game._spawner.exterminator if game.hunters.SCENES.has(which) else game.church.active[which]
	elif game.hunters.SCENES.has(which):
		foe = game.call_hunter(which)
	else:
		game.church.spawn(which)
		foe = game.church.active[which]
	if ward and not menu:
		foe.raid.start_at(ward)
	lost = game._colony.losses
	foe.raid.meter.died.connect(_finish.bind(true))
	if steady:
		steady.start(game, foe)
	print("RAID_OPEN ", which, " rats=", game._colony.sim.rat_count(), " hour=", hour, " half=", foe.raid.resistance, " bite=", game._colony.bite_chunk)


func _physics_process(delta: float) -> void:
	if ending:
		return
	if not foe:
		if not staging and game.director.elapsed >= 1.0:
			var at: Vector3 = game.squares.prepare(game)
			square = at
			game._rat.position = at + Vector3(3.0, 0, 0)
			if street_ready:
				_stock_colony()
			game._camera.snap()
			staging = true
			ready_at = game.director.elapsed + 4.0
		elif staging and game.director.elapsed >= ready_at:
			if street_ready and not game.pending.is_empty():
				return
			var lead: Vector3 = game._rat.position
			if game._colony.nav.is_blocked_xy(lead.x, lead.z):
				var free: Vector2 = game._colony.nav.resolve_xy(Vector2(lead.x, lead.z))
				game._rat.position = Vector3(free.x, 0, free.y)
			_start()
		return
	if game.director.has_ended() or elapsed > 180.0:
		_finish(false)
		return
	elapsed += delta
	if steady:
		steady.sample(delta)
		if steady.knots:
			if steady.stage(game, foe, elapsed):
				_finish(true)
			return
	if DisplayServer.get_name() != "headless":
		corner_timer -= delta
		if corner_timer <= 0.0:
			corner_timer = 0.25
			_sample_corners()
	var raid: Node = foe.raid
	var to: Vector3 = raid.bait()
	if not raid.active and which == "reliquary":
		to = foe.bait()
	elif not raid.active and which == "bell" and is_instance_valid(foe.ringer):
		to = foe.ringer.global_position
	if pursuit:
		var road := snappedf(square.z, 28.0)
		var lead: Vector3 = game._rat.position
		to = Vector3(square.x + 48.0, 0, road) if absf(lead.z - road) < 1.0 or passed_edge else Vector3(lead.x, 0, road)
		if not passed_edge and lead.x - square.x > 32.0:
			passed_edge = true
			if film:
				driver._expose("leaving-square")
		if passed_edge and foe.global_position.x - square.x > 30.0 and foe.global_position.distance_to(lead) < 12.0:
			_finish(true)
			return
	var off := to - (game._rat.position as Vector3)
	off.y = 0.0
	var dir := off.normalized() if off.length() > 0.55 else Vector3.ZERO
	for pair in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
		if pair[1] > 0.02:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])
	if off.length() < 7.0:
		Input.action_press("surge")
	else:
		Input.action_release("surge")
	if film and not game.church.page.modal and not game.plates._shown:
		var action := "exhausted" if raid.exhausted > 0.3 else ""
		if raid.active:
			if raid.cast:
				action = raid.cast.kind + ("-strike" if raid.cast.hit else "-warn")
			else:
				action = "objectives"
		var key := "%s-%d-%s" % [which, raid.phase, action]
		if action != "" and elapsed > 0.35 and not seen.has(key):
			seen[key] = true
			driver._expose(key)
	if staged_ward_only and raid.cleared > 0 and raid.exhausted < 2.5:
		_finish(true)
		return
	sample -= delta
	if sample <= 0.0:
		sample = 10.0
		print("RAID_SAMPLE ", which, " age=", snappedf(elapsed, 0.1), " infection=", snappedf(raid.meter.value, 0.1), " ward=", raid.phase, " progress=", raid.steps, " raw=", snappedf(raid.meter._raw, 1.0), " distance=", snappedf(off.length(), 0.1), " rats=", game._colony.sim.rat_count(), " lead_bite=", game._rat._bite.chunk)


func _sample_corners() -> void:
	var cam: Camera3D = game._camera
	var rect := get_viewport().get_visible_rect()
	for uv: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var pixel := rect.size * uv
		var p: Variant = Plane(Vector3.UP, 0).intersects_ray(cam.project_ray_origin(pixel), cam.project_ray_normal(pixel))
		if p != null:
			samples += 1
			var cell: Vector2i = game.coordinate_at(p)
			if not game.chunks.has(cell):
				unfinished_corners += 1
				empty_corners += int(not game.squares.paving_ahead.has(cell))


func _finish(won: bool) -> void:
	if ending:
		return
	ending = true
	if DisplayServer.get_name() != "headless":
		_sample_corners()
	var raid: Node = foe.raid
	var result := {
		"kind": which, "build": build, "won": won,
		"rats": COUNT[which] if rats < 0 else rats,
		"seconds": snappedf(elapsed, 0.1), "losses": game._colony.losses - lost,
		"lead_wounds": lead_wounds, "felled": game.effects.arms.houses.felled,
		"ward_seconds": snappedf(raid.ward_seconds, 0.1),
		"ward_percent": snappedf(100.0 * raid.ward_seconds / maxf(elapsed, 0.01), 0.1),
		"safe": [raid.reachable_checks, raid.checks], "max_walk": snappedf(raid.max_walk, 0.1),
		"evaded": [raid.evaded, raid.blows], "wards_cleared": raid.cleared,
		"pursuit_met": pursuit and won and passed_edge,
		"unloaded_corners": [unfinished_corners, samples], "bare_corners": [empty_corners, samples], "viewport": str(game.get_window().size),
	}
	print("RAID_RESULT ", JSON.stringify(result))
	if steady:
		steady.report()
	for key in ["move_right","move_left","move_up","move_down","surge"]:
		Input.action_release(key)
	var root := get_tree().root
	if not won:
		root.set_meta("raid_failed", true)
	get_tree().paused = false
	Engine.time_scale = 1.0
	if queue.is_empty():
		get_tree().quit(int(root.has_meta("raid_failed")))
	else:
		root.set_meta("raid_queue", queue)
		get_tree().reload_current_scene.call_deferred()
