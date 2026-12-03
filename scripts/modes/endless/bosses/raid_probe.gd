extends Node
## Opt-in driver in the playable Round. Stages only the starting Colony and
## clock. From the opening of the hunt it steers through ordinary player input.
const COUNT := {"catcher": 60, "doctor": 90, "executioner": 120, "piper": 150, "reliquary": 180, "inquisitor": 200, "bell": 230, "archangel": 250}
const HOUR := {"catcher": 240, "doctor": 240, "executioner": 480, "piper": 480, "reliquary": 360, "inquisitor": 450, "bell": 540, "archangel": 660}
var driver: Node
var game: Node
var foe: Node
var queue := PackedStringArray()
var which := ""
var rats := -1
var ward := 0
var film := false
var seen := {}
var began := 0.0
var lost := 0
var ending := false
var sample := 10.0
var elapsed := 0.0
var lead_wounds := 0
var born := 0
var empty_corners := 0
var samples := 0


func setup(probe: Node, args: PackedStringArray) -> void:
	driver = probe
	game = probe.game
	for a in args:
		if a.begins_with("--raid="):
			queue = a.trim_prefix("--raid=").split(",", false)
		elif a.begins_with("--raid-rats="):
			rats = maxi(0, int(a.get_slice("=", 1)))
		elif a.begins_with("--ward="):
			ward = {"60": 1, "25": 2}.get(a.get_slice("=", 1), 0)
	film = args.has("--raid-film") and DisplayServer.get_name() != "headless"
	if args.has("--raid-gentle"):
		Settings.effects_level = 0
	var root := probe.get_tree().root
	if root.has_meta("raid_queue"):
		queue = root.get_meta("raid_queue")
		root.remove_meta("raid_queue")
	which = queue[0]
	queue.remove_at(0)
	if not COUNT.has(which):
		push_error("Unknown raid " + which)
		probe.get_tree().quit(2)
		return
	game.church.next = 4
	game._spawner._next_hunt = INF
	game.next_hand = INF
	game.rites.paused = true
	game._rat.bot_mode = false
	probe.add_child(self)
	process_mode = PROCESS_MODE_PAUSABLE
	game._rat.hurt.connect(func(_hp): lead_wounds += 1)


func _start() -> void:
	var hour: int = HOUR[which]
	game.director.elapsed = hour
	game.hunts = maxi(0, floori(hour / 240.0) - 1)
	game.level = 8
	game.effects.apply({})
	var at: Vector3 = game.squares.prepare(game)
	game._rat.position = at + Vector3(3.0, 0, 0)
	var count: int = COUNT[which] if rats < 0 else rats
	var sim: ColonySim = game._colony.sim
	for i in maxi(0, count - sim.rat_count()):
		sim.add_rat(false, game._rat.position)
	for id in sim.rat_ids():
		sim.set_rat_position(id, game._rat.position + Vector3.RIGHT.rotated(Vector3.UP, id * 2.4) * sqrt(id % maxi(1, count)) * 0.17)
	sim.relayout()
	game._colony.settle()
	game._camera.snap()
	if game.hunters.SCENES.has(which):
		foe = game.call_hunter(which)
	else:
		game.church.spawn(which)
		foe = game.church.active[which]
	if ward:
		foe.raid.start_at(ward)
	began = game.director.elapsed
	lost = game._colony.losses
	foe.raid.meter.died.connect(_finish.bind(true))
	print("RAID_OPEN ", which, " rats=", sim.rat_count(), " hour=", hour, " half=", foe.raid.resistance, " bite=", game._colony.bite_chunk)


func _physics_process(delta: float) -> void:
	if ending:
		return
	if not foe:
		if game.director.elapsed >= 1.0:
			_start()
		return
	if game.director.has_ended() or elapsed > 180.0:
		_finish(false)
		return
	elapsed += delta
	var raid: Node = foe.raid
	var to: Vector3 = raid.bait()
	if not raid.active and which == "reliquary":
		to = foe.bait()
	elif not raid.active and which == "bell":
		to = foe.ringer.global_position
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
	if film and not game.church.page.visible and not game.plates._shown:
		var action := "exhausted" if raid.exhausted > 0.3 else ""
		if raid.active:
			if raid.cast:
				action = raid.cast.kind + ("-strike" if raid.cast.hit else "-warn")
			else:
				action = "objectives"
		var key := "%s-%d-%s" % [which, raid.phase, action]
		if action != "" and not seen.has(key):
			seen[key] = true
			driver._expose(key)
	sample -= delta
	if sample <= 0.0:
		sample = 10.0
		print("RAID_SAMPLE ", which, " age=", snappedf(elapsed, 0.1), " infection=", snappedf(raid.meter.value, 0.1), " ward=", raid.phase, " progress=", raid.steps, " raw=", snappedf(raid.meter._raw, 1.0), " distance=", snappedf(off.length(), 0.1))
		if DisplayServer.get_name() != "headless":
			var cam: Camera3D = game._camera
			var rect := get_viewport().get_visible_rect()
			for uv: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
				var pixel := rect.size * uv
				var p: Variant = Plane(Vector3.UP, 0).intersects_ray(cam.project_ray_origin(pixel), cam.project_ray_normal(pixel))
				if p != null:
					samples += 1
					empty_corners += int(not game.chunks.has(game.coordinate_at(p)))


func _finish(won: bool) -> void:
	if ending:
		return
	ending = true
	var raid: Node = foe.raid
	print("RAID_RESULT ", JSON.stringify({"kind": which, "won": won, "rats": COUNT[which] if rats < 0 else rats, "seconds": snappedf(elapsed, 0.1), "losses": game._colony.losses - lost, "ward_seconds": snappedf(raid.ward_seconds, 0.1), "ward_percent": snappedf(100.0 * raid.ward_seconds / maxf(elapsed, 0.01), 0.1), "safe": [raid.reachable_checks, raid.checks], "max_walk": snappedf(raid.max_walk, 0.1), "wards_cleared": raid.cleared, "unloaded_corners": [empty_corners, samples], "viewport": str(game.get_window().size)}))
	for key in ["move_right","move_left","move_up","move_down","surge"]:
		Input.action_release(key)
	if queue.is_empty():
		get_tree().quit(int(not won))
	else:
		get_tree().root.set_meta("raid_queue", queue)
		get_tree().reload_current_scene.call_deferred()
