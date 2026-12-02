extends Node

var game: Node
var previous := 0
var frames := PackedFloat32Array()
var worst_ms := 0.0
var worst_second := 0.0
var total_ms := 0.0
var detour := 0.0
var sample_at := 5.0
var from := Vector3.ZERO
var next_input := 0.0
var sample_colony := []
var sample_kills := []
var captures := {}
var capture_mode := false
var choice_wait := 0.0
var limit := 1800.0
var god := false
var read_telegraphs := false
var straight_walk := false
var steer := Vector3.RIGHT
var waypoint := Vector3.INF
var destination := Vector3.INF
var death_trace := []
var build := ""
var preview := false
var spent_rerolls := 0
const PRIORITIES := {
	"brood": ["birth", "maturing", "carrion", "brood", "litters", "feeding", "crown"],
	"contagion": ["miasma", "wisp", "bubo", "contagion", "death", "breath", "vapour"],
	"carrion": ["corpse", "touch", "feeding", "frenzy", "bell", "gorge", "rot"],
	"frenzy": ["wave", "gnaw", "teeth", "rend", "king", "wake", "reach"],
}

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	game = get_parent()
	game._rat.died.connect(func():
		for frame in get_stack():
			death_trace.append(str(frame.source).get_file() + "." + str(frame.function)))
	var args := OS.get_cmdline_user_args()
	god = args.has("--god")
	capture_mode = args.has("--captures")
	straight_walk = args.has("--walk")
	read_telegraphs = args.has("--dodge")
	if straight_walk:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	if god:
		limit = 600.0
	if args.has("--perf"):
		limit = 8
	for a in args:
		if a.begins_with("--build="):
			build = a.trim_prefix("--build=").to_lower()
		if a.begins_with("--limit="):
			limit = float(a.trim_prefix("--limit="))
	preview = args.has("--preview-build")
	if build != "" and not PRIORITIES.has(build) and build != "scattered":
		push_error("Unknown Endless probe build: " + build)
		get_tree().quit(2)
		return
	if preview and PRIORITIES.has(build):
		var plan: Array = PRIORITIES[build]
		game._chosen(plan[0])
		game._chosen(plan[0])
		game._chosen(plan[1])
	if straight_walk:
		limit += 1.0  # one stationary second, then the full measured walk

func shot(id: String) -> void:
	if not capture_mode or captures.has(id):
		return
	captures[id] = true
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://docs/work/modes/endless/" + id + ".png")

func _pick_score(card: PerkDef) -> int:
	if build == "scattered":
		var invested := 0
		for held in game.stacks:
			if game.perks[held].archetype == card.archetype:
				invested += int(game.stacks[held])
		return -10 * invested - int(game.stacks.get(card.id, 0))
	var priority: Array = PRIORITIES.get(build, ["skin", "heart", "miasma", "regen", "carrion", "brood", "swift", "gnaw", "wisp"])
	var index := priority.find(card.id)
	if index >= 0:
		return 30 - index
	return 5 if card.archetype.to_lower() == build else 0

func _process(delta: float) -> void:
	var d: RoundDirector = game.director
	if d.has_ended():
		if capture_mode and choice_wait > 8.0:
			shot("results")
		if not capture_mode or choice_wait > 8.5:
			finish()
		choice_wait += delta
		return
	if straight_walk and d.elapsed < 1.0:
		return
	var now := Time.get_ticks_usec()
	if game.picker.visible:
		previous = 0
		choice_wait += delta
		if choice_wait < 0.32 or game.picker.closing:
			return
		shot("picker_normal" if game.current_offer.begins_with("Blight") else "picker_rare")
		var hand: Array = game.picker.offers
		var pick := ""
		var best := -2147483648
		for card in hand:
			var score := _pick_score(card)
			if score > best:
				best = score
				pick = card.id
		var wants_redraw := best < 5 if PRIORITIES.has(build) else false
		if build == "scattered":
			wants_redraw = not hand.is_empty() and hand.all(func(card): return game.stacks.has(card.id))
		if wants_redraw and game.rerolls > 0:
			game._reroll()
			spent_rerolls += 1
			choice_wait = 0.0
			return
		game.picker.select(pick)
		return
	choice_wait = 0
	if previous and d.elapsed > 1:
		var frame_ms := (now - previous) / 1000.0
		frames.append(frame_ms)
		total_ms += frame_ms
		if straight_walk and frame_ms > 33:
			print("Walk frame %.2f ms at %.2f s, %d m, Colony %d" % [frame_ms, d.elapsed, roundi(game.distance), game._colony.adult_count + game._colony.pup_count])
		if frame_ms > worst_ms:
			worst_ms = frame_ms
			worst_second = d.elapsed
	previous = now
	var walking_time := d.elapsed - (1.0 if straight_walk else 0.0)
	if walking_time >= 60 * (sample_colony.size() + 1):
		sample_colony.append(game._colony.adult_count + game._colony.pup_count)
		sample_kills.append(d.dead_count)
		print("minute ", sample_colony.size(), " distance ", roundi(game.distance), " health ", game._rat.health, " levels ", game.level_times)
		if sample_colony.size() in [1, 5, 10]:
			shot("minute_%d" % sample_colony.size())
	if d.elapsed >= limit + (0.3 if capture_mode else 0.0):
		if capture_mode:
			game._rat.god_mode = false
			game._rat.hit(10000)
		else:
			finish()
		return
	if game._rat.bot_mode:
		return
	if d.elapsed >= sample_at:
		if from.distance_to(game._rat.position) < 2:
			detour = d.elapsed + 2.2
			steer = Vector3.RIGHT.rotated(Vector3.UP, game.dice.randf() * TAU)
		from = game._rat.position
		sample_at += 2.5
	if d.elapsed < next_input:
		return
	next_input = d.elapsed + 0.2
	var p: Vector3 = game._rat.position
	var dir := Vector3.RIGHT.rotated(Vector3.UP, 0.7 * sin(d.elapsed / 7))
	if game.target.is_finite():
		var offset: Vector3 = game.target - p
		if destination != game.target:
			destination = game.target
			var cell: Vector2i = game.coordinate_at(p)
			waypoint = Vector3(cell.x, 0, cell.y) * 28
		if p.distance_to(waypoint) < 1.5:
			var rest := destination - waypoint
			if absf(rest.x) > absf(rest.z):
				waypoint.x += clampf(rest.x, -28, 28)
			else:
				waypoint.z += clampf(rest.z, -28, 28)
		dir = (waypoint - p).normalized()
		shot("landmark_arrow")
		if offset.length() < 9 and game.fallen.is_empty():
			shot("landmark_before")
	if game.fallen.size() and not game.picker.visible:
		shot("landmark_after")
	if detour > d.elapsed:
		dir = steer
	if straight_walk:
		dir = Vector3.RIGHT
	var nearby := false
	var prey := Vector3.INF
	for person in get_tree().get_nodes_in_group("townsfolk"):
		if p.distance_squared_to(person.position) < 45:
			nearby = true
			if p.distance_squared_to(person.position) < p.distance_squared_to(prey):
				prey = person.position
	# Alternate travel with a short fight or Feed. Never change the Lead Rat's position.
	if not god and fmod(d.elapsed, 18.0) < 5.0 and detour <= d.elapsed:
		var corpse: Node = game._colony.find_corpse(p, 1.2)
		if corpse:
			dir = Vector3.ZERO
		elif nearby:
			dir = (prey - p).normalized() if prey.distance_to(p) > 2.0 else Vector3.ZERO
	if read_telegraphs:
		for zone: DangerZone in get_tree().get_nodes_in_group(DangerZone.GROUP):
			var horizon := clampf(zone.danger_time_left, 0.2, 0.85)
			if zone.danger_contains(p) or zone.danger_contains(p + dir * game._rat.max_speed * horizon):
				var away := p - zone.danger_center
				dir = away.normalized() if away.length_squared() > 0.04 else Vector3.FORWARD
				break
	if nearby:
		Input.action_press("surge")
	else:
		Input.action_release("surge")
	for pair in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
		if pair[1] > 0.05:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])

func finish() -> void:
	set_process(false)
	frames.sort()
	var over := 0
	for ms in frames:
		if ms > 33:
			over += 1
	var evolutions := PackedStringArray()
	for held in game.stacks:
		var perk: PerkDef = game.perks[held]
		if perk.awake(game.stacks):
			evolutions.append(perk.evolution)
	var sample := {
		"evolutions": evolutions,
		"cumulative_kills_by_minute": sample_kills,
		"build": build,
		"rerolls_used": spent_rerolls,
		"lead_bot": game._rat.bot_mode,
		"preview": preview,
		"censored": not game.director.has_ended(),
		"kills": game.director.dead_count,
		"kills_per_minute": 60.0 * game.director.dead_count / maxf(0.01, game.director.elapsed),
		"colony": game._colony.adult_count + game._colony.pup_count,
		"viewport": str(get_window().size),
		"seed": game.world_seed,
		"seconds": game.director.elapsed,
		"walk_seconds": game.director.elapsed - 1.0 if straight_walk else 0.0,
		"distance": game.distance,
		"levels": game.level_times,
		"perks": game.stacks,
		"landmarks": game.fallen.size(),
		"met": game.hunts,
		"beaten": game.beaten,
		"peak": game.director.peak_colony,
		"death_trace": death_trace,
		"reason": game.director.end_reason,
		"colony_by_minute": sample_colony,
		"frames": frames.size(),
		"average_fps": frames.size() * 1000.0 / maxf(total_ms, 1),
		"worst_second": worst_second,
		"median_ms": frames[frames.size() / 2] if frames.size() else 0,
		"max_ms": frames[-1] if frames.size() else 0,
		"over_33": over,
	}
	print("ENDLESS_SAMPLE ", JSON.stringify(sample))
	get_tree().quit()
