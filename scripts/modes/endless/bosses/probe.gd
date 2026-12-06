extends RefCounted
## A named hunt on the playable street. --boss-rats and --boss-crowd set an
## opening population once. The normal bot, Surge, wounds and losses take over.
const Crowd := preload("res://scripts/modes/endless/crowd.gd")
var queue := PackedStringArray()
var rats := 0
var people := 0
var film := false
var entered := false
var current: Node3D
var seen := {}
var last := ""
var next := 1.0
var initial := -1.0
var names: PackedStringArray
var done := false
var maintain := false
var street: Crowd.Band
var posted := 0
var packed_frames := PackedFloat32Array()
var fresh := false
var reload_pending := false
var watch := 0.0
var gallery := PackedStringArray()
var blink := false
var blinked := [[], []]             # frame ms with the figure, and without
var every := 0.0                    # --boss-every: a picture this often (s of the hunter's age)
var every_next := 0.0
var end_at := 0.0                   # --boss-end: the hunter dies at this age, to film it


func setup(game: Node, args: PackedStringArray) -> void:
	for a in args:
		if a.begins_with("--boss="):
			for title in a.trim_prefix("--boss=").split(",", false):
				var key: String = game.hunters.key(title)
				if not game.hunters.SCENES.has(key):
					push_error("Unknown Exterminator " + title)
					game.get_tree().quit(2)
					return
				queue.append(key)
		if a.begins_with("--boss-rats="):
			rats = clampi(int(a.trim_prefix("--boss-rats=")), 0, 1000)
		if a.begins_with("--boss-crowd="):
			people = clampi(int(a.trim_prefix("--boss-crowd=")), 0, 400)
		if a.begins_with("--boss-watch="):
			watch = clampf(float(a.trim_prefix("--boss-watch=")), 0.0, 25.0)
		if a.begins_with("--boss-every="):
			every = maxf(0.25, float(a.trim_prefix("--boss-every=")))
		if a.begins_with("--boss-end="):
			end_at = float(a.trim_prefix("--boss-end="))
	for a in args:
		if a.begins_with("--boss-gallery=") and DisplayServer.get_name() != "headless":
			gallery = a.trim_prefix("--boss-gallery=").split(",", false)
	blink = args.has("--boss-blink")
	film = args.has("--boss-poses") and DisplayServer.get_name() != "headless"
	maintain = args.has("--boss-floor")
	fresh = args.has("--boss-fresh")
	var root := game.get_tree().root
	if fresh and root.has_meta("boss_probe_queue"):
		queue = root.get_meta("boss_probe_queue")
		root.remove_meta("boss_probe_queue")
	names = queue.duplicate()
	if not names.is_empty() and args.has("--boss-1080") and DisplayServer.get_name() != "headless":
		var window := game.get_window()
		window.borderless = true
		window.size = Vector2i(1920, 1080)


func tick(driver: Node) -> void:
	var game: Node = driver.game
	var now: float = game.director.elapsed
	if fresh and initial >= 0.0 and not entered and not done and now >= next:
		if not reload_pending:
			reload_pending = true
			game.get_tree().root.set_meta("boss_probe_queue", queue)
			game.get_tree().reload_current_scene.call_deferred()
		return
	if not entered and now >= next and not queue.is_empty():
		entered = true
		if initial < 0:
			initial = now
			for i in maxi(0, rats - game._colony.sim.rat_count()):
				game._colony.sim.add_rat(false, game._rat.position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i) * 0.065)
			game._colony.sim.relayout()
			game._colony.settle()
			fill(game, people)
			var camera := game.get_viewport().get_camera_3d()
			if camera and camera.has_method("snap"):
				camera.snap()
		current = game.call_hunter(queue[0])
		if not current:
			entered = false
			next = now + 1.0
			return
		queue.remove_at(0)
		var entry: Vector3 = game.crowd.free_spot(game._rat.position + Vector3(3.6, 0, 3.0))
		var shift := entry - current.global_position
		current.global_position = entry
		for pet in current.get_children():
			if pet is Terrier:
				pet.global_position += shift
		for p in game.crowd.people:
			if p.band.boss == current:
				p.global_position += shift
		last = ""
		seen.clear()
		print("HUNT_OPEN ", current.kind, " ", now, " rats ", game._colony.sim.rat_count(), " crowd ", game.crowd.count())
		current.beaten.connect(finish.bind(game), CONNECT_ONE_SHOT)
	if not is_instance_valid(current):
		return
	if maintain:
		fill(game, mini(5, maxi(0, people - game.crowd.count())))
		for i in mini(8, maxi(0, rats - game._colony.sim.rat_count())):
			game._colony.sim.add_rat(false, game._rat.position)
		if (
			driver.previous
			and not current.is_beaten
			and current.age > 3
			and game.crowd.count() >= 390
			and game._colony.sim.rat_count() >= 900
		):
			packed_frames.append((Time.get_ticks_usec() - driver.previous) / 1000.0)
	if blink and driver.previous and not current.is_beaten:
		var gone := fmod(current.age, 2.0) > 1.0
		if current.figure.visible == not gone:
			blinked[int(gone)].append((Time.get_ticks_usec() - driver.previous) / 1000.0)
		current.figure.visible = not gone
	var pose: String = current.action
	if pose != last:
		last = pose
		print(
			"HUNT_POSE ",
			current.kind,
			" ",
			pose,
			" age ",
			snappedf(current.age, 0.1),
			" infection ",
			snappedf(current.infection.value, 0.1)
		)
	if end_at > 0.0 and current.age >= end_at and not current.is_beaten:
		current.infection._set_value(100.0)
	if every > 0.0 and current.age >= every_next and not game.picker.visible and DisplayServer.get_name() != "headless":
		var eye := game.get_viewport().get_camera_3d()
		if game.get_viewport().get_visible_rect().grow(-8).has_point(eye.unproject_position(current.global_position)):
			every_next = current.age + every
			driver._expose("%s_%04d_%s" % [current.kind, roundi(current.age * 10.0), current.action])
	var shot_at := 0.71 if pose == "note" else 0.41
	if current.kind == "piper" and current.dancers.size() >= 5 and pose == "walk":
		pose = "procession"
		shot_at = 1.0
	if (
		film
		and pose not in ["walk", "walk_in"]
		and not seen.has(pose)
		and current.remaining / current.duration < shot_at
		and not game.picker.visible
	):
		var cam := game.get_viewport().get_camera_3d()
		var point := cam.unproject_position(current.global_position)
		var top := cam.unproject_position(current.global_position + cam.global_basis.y * current.crown * 1.14)
		var page := game.get_viewport().get_visible_rect().grow(-8)
		if not page.has_point(point) or not page.has_point(top):
			return
		seen[pose] = true
		var id := "%s_%s" % [current.kind, pose]
		print(
			"HUNT_FRAME ",
			id,
			" feet ",
			Vector2i(point),
			" colony ",
			game._colony.sim.rat_count(),
			" crowd ",
			game.crowd.count(),
			" view ",
			snappedf(cam.size, 0.1)
		)
		driver._expose(id)


## For a film of a full phrase, circle outside the hunter for the requested
## number of seconds before the ordinary bot closes. All movement is input.
func watching(game: Node) -> bool:
	if watch <= 0.0 or not is_instance_valid(current):
		return false
	var watching_now: bool = current.age < watch and not current.is_beaten
	game._rat.bot_mode = not watching_now
	if watching_now:
		var away: Vector3 = game._rat.position - current.position
		away.y = 0.0
		var radial := away.normalized()
		var dir := (radial * clampf(8.5 - away.length(), -1.0, 1.0) + radial.cross(Vector3.UP) * 0.23).limit_length(1.0)
		Input.action_release("surge")
		for pair in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
			if pair[1] > 0.05:
				Input.action_press(pair[0], pair[1])
			else:
				Input.action_release(pair[0])
	return watching_now


func fill(game: Node, count: int) -> void:
	if count <= 0:
		return
	if not street or not game.crowd.bands.has(street):
		street = Crowd.Band.new()
		street.kind = "market"
		street.speed = 1.2
		street.roles = Crowd.BASE_KINDS.market[6]
		game.crowd.bands.append(street)
	street.home = game._rat.position
	street.anchor = street.home
	street.waiting += count
	for i in count:
		var at: Vector3 = street.home + Vector3.RIGHT.rotated(Vector3.UP, posted * 2.39996) * sqrt(posted % 400) * 1.12
		game.crowd.recruit(street, game.crowd.free_spot(at), Vector2.ZERO)
		posted += 1


func finish(game: Node) -> void:
	if not packed_frames.is_empty():
		packed_frames.sort()
		var p95 := packed_frames[floori((packed_frames.size() - 1) * 0.95)]
		var total := 0.0
		for ms in packed_frames:
			total += ms
		print(
			"HUNT_PACKED ",
			current.kind,
			" frames ",
			packed_frames.size(),
			" p95_ms ",
			p95,
			" fps ",
			snappedf(1000.0 * packed_frames.size() / total, 0.1)
		)
		packed_frames.clear()
	for gone in 2:
		if blink and blinked[gone].size() > 10:
			blinked[gone].sort()
			print("HUNT_BLINK ", current.kind, " without" if gone else " with", " frames ", blinked[gone].size(), " median_ms ", blinked[gone][blinked[gone].size() / 2])
			blinked[gone].clear()
	print("HUNT_BEATEN ", current.kind, " age ", snappedf(current.age, 0.1), " survivors ", game._colony.sim.rat_count())
	if current.kind == "piper":
		print("HUNT_DANCE peak ", current.peak_held, " released ", current.freed, " powering next note ", current.strongest)
	if current.kind == "doctor":
		print("HUNT_PATIENTS bled ", current.bled, " interrupted ", current.interrupted)
	if current.kind == "catcher":
		print("HUNT_DOGS lost ", current.lost)
	next = game.director.elapsed + 3.0
	entered = false
	done = queue.is_empty()
