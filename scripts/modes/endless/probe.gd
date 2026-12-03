extends Node

var game: Node
var previous := 0
var measure_from := 1.0
var frames := PackedFloat32Array()
var measured_people := 0
var measured_peak := 0
var full_crowd := false
var crowd_gates := false
var worst_ms := 0.0
var worst_second := 0.0
var worst_work := {}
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
var pair_runs := 0
var preview := false
var portrait := false
var portrait_taken := false
var plan: Array = []
var spent_rerolls := 0
## Dev: --film=<s,s,...> and --film-awake=<s,s,...> (after the awakening) save
## frames to PLAAG_TEST_ROOT; --start-at=<s> begins the Round that far in.
var film: Array = []
var film_awake: Array = []
## Dev: --course=<deg,deg,...> sails three seconds on each heading (0 is up the
## page, clockwise); --hold-stage=<n> keeps the Abomination at that stage.
var course: Array = []
var hold_stage := -1
var slow: Array = []            # [second, ms, stream, reinforcement, weapons, crowd (us), process, physics (ms)]
var plate_shots: Array = [0.09, 0.4, 0.8, 1.6]
var kill_log := PackedInt32Array()
var kill_sample := 0.0
var peak_second := 0
var peak_five := 0
var fps_by_minute := []
var minute_frames := 0
var minute_ms := 0.0
const PRIORITIES := {
	"glutton": ["cannibal", "pounce", "belly", "haunch", "table", "bellow", "retch", "blubber"],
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
	full_crowd = args.has("--full-crowd") and DisplayServer.get_name() != "headless"
	crowd_gates = args.has("--crowd-gates")
	if full_crowd:
		# Keep a 1080p render target even when Windows reserves the title bar.
		var window := get_window()
		window.content_scale_size = Vector2i(1920, 1080)
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
		window.borderless = true
		window.size = Vector2i(1920, 1080)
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
		if a.begins_with("--preview-build="):
			build = a.trim_prefix("--preview-build=").to_lower()
			preview = true
		if a.begins_with("--film="):
			film = Array(a.trim_prefix("--film=").split_floats(","))
		if a.begins_with("--film-awake="):
			film_awake = Array(a.trim_prefix("--film-awake=").split_floats(","))
		if a.begins_with("--measure-from="):
			measure_from = float(a.trim_prefix("--measure-from="))
		if a.begins_with("--start-at="):
			game.director.elapsed = float(a.trim_prefix("--start-at="))
			game._spawner._elapsed = game.director.elapsed
		if a.begins_with("--course="):
			course = Array(a.trim_prefix("--course=").split_floats(","))
		if a.begins_with("--hold-stage="):
			hold_stage = int(a.trim_prefix("--hold-stage="))
		if a.begins_with("--limit="):
			limit = float(a.trim_prefix("--limit="))
	# A fresh scene and empty run for each half of a headless pair.
	# --build=maw --versus=danse,3 compares three consecutive world seeds.
	for arg in args:
		if arg.begins_with("--versus=") and DisplayServer.get_name() == "headless":
			var pair := arg.trim_prefix("--versus=").split(",")
			pair_runs = 2 * maxi(1, int(pair[1]) if pair.size() > 1 else 1)
			if int(get_tree().get_meta("endless_pair_index", 0)) % 2:
				build = pair[0]
	preview = preview or args.has("--preview-build")
	portrait = args.has("--portrait")
	if game.Abominations.PAIRS.has(build):
		var pair: Array = game.Abominations.PAIRS[build]
		for base in pair.slice(0, 2):
			plan.append(base)
			plan.append(game.perks[base].partner)
		if preview:
			for id in plan:
				var count: int = game.perks[id].max_stacks if game.perks[id].partner != "" else 1
				for i in count:
					game._chosen(id)

	if build != "" and not PRIORITIES.has(build) and build != "scattered" and plan.is_empty():
		push_error("Unknown Endless probe build: " + build)
		get_tree().quit(2)
		return
	if preview and PRIORITIES.has(build):
		var legacy: Array = PRIORITIES[build]
		game._chosen(legacy[0])
		game._chosen(legacy[0])
		game._chosen(legacy[1])
	# Dev: --grant=<Perk,Perk> holds these from the start.
	for a in args:
		if a.begins_with("--grant="):
			for id in a.trim_prefix("--grant=").split(","):
				game._chosen(id)
		if a.begins_with("--king-mass=") and game.effects.arms.glutton:
			game._rat.swallowed = maxf(0.0, float(a.trim_prefix("--king-mass=")))
			game.effects.arms.glutton._grow()
		if a.begins_with("--king-film="):
			var stage := preload("res://scripts/modes/endless/king_film.gd").new()
			add_child(stage)
			stage.setup(game, a.trim_prefix("--king-film="))
	# Compare two granted builds without borrowing further Perks from either pool.
	if args.has("--fixed-kit"):
		game.next_hand = INF
		game.quiet_until = INF
		game.awakening.done.connect(func(): game.quiet_until = INF)
	if straight_walk:
		limit += 1.0  # one stationary second, then the full measured walk

func shot(id: String) -> void:
	if not capture_mode or captures.has(id):
		return
	captures[id] = true
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://docs/work/modes/endless/" + id + ".png")

func _pick_score(card: PerkDef) -> int:
	if not plan.is_empty():
		var index := plan.find(card.id)
		if index >= 0:
			return 100 - index
		if card.cursed:
			return -30
		var other: PerkDef = game.recipes.get(card.id)
		if other and other.id in game.Abominations.WEAPONS:
			return -10
		return 4 if card.id in ["heart", "skin", "regen", "tithe", "heel"] else 0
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
	if portrait and not portrait_taken and d.elapsed >= 4 and not game.picker.visible and _portrait_pose(d.elapsed):
		portrait_taken = true
		_take_portrait()
	_film(d.elapsed)
	if hold_stage >= 0 and game.abomination != "":
		var titan: Node = game.effects.arms.titan
		titan.kills = 0 if hold_stage == 0 else int(titan.STAGES[hold_stage - 1]) + 1
		titan.stage = hold_stage
	if d.has_ended():
		if capture_mode and choice_wait > 8.0:
			shot("results")
		if not capture_mode or choice_wait > 8.5:
			finish()
		choice_wait += delta
		return
	if straight_walk and d.elapsed < 1.0:
		return
	if full_crowd and not get_tree().paused:
		_fill_street()
	var now := Time.get_ticks_usec()
	if game.picker.visible:
		previous = 0
		choice_wait += delta
		if choice_wait < (3.0 if capture_mode and game.hand_picks > 1 else 0.32) or game.picker.closing:
			return
		if game.hand_picks > 1:
			shot("picker_hand_%d" % game.picker.picks)
		shot("picker_normal" if game.current_offer.begins_with("Blight") else "picker_rare")
		var hand: Array = game.picker.offers
		var pick := ""
		var best := -2147483648
		for card in hand:
			var score := _pick_score(card)
			if score > best:
				best = score
				pick = card.id
		var wants_redraw: bool = best < 5 and (PRIORITIES.has(build) or (not plan.is_empty() and game.current_offer.begins_with("Blight")))
		if build == "scattered":
			wants_redraw = not hand.is_empty() and hand.all(func(card): return game.stacks.has(card.id))
		if wants_redraw and game.rerolls > 0:
			game._reroll()
			spent_rerolls += 1
			choice_wait = 0.0
			return
		game.picker.select("" if best < 0 and not plan.is_empty() and game.skips > 0 else pick)
		return
	choice_wait = 0
	if previous and d.elapsed > measure_from:
		var frame_ms := (now - previous) / 1000.0
		var living: int = game.crowd.people.size()
		measured_people += living
		measured_peak = maxi(measured_peak, living)
		frames.append(frame_ms)
		total_ms += frame_ms
		minute_frames += 1
		minute_ms += frame_ms
		if straight_walk and frame_ms > 33:
			print("Walk frame %.2f ms at %.2f s, %d m, Colony %d" % [frame_ms, d.elapsed, roundi(game.distance), game._colony.adult_count + game._colony.pup_count])
		if frame_ms > 60.0:
			slow.append([snappedf(d.elapsed, 0.1), roundi(frame_ms), game.stream_us, game.reinforcement_us, game.effects.arms.last_us, game.crowd.last_us,
				roundi(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0), roundi(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)])
		if frame_ms > worst_ms:
			worst_ms = frame_ms
			worst_second = d.elapsed
			worst_work = {"stream_us": game.stream_us, "reinforce_us": game.reinforcement_us,
				"weapons_us": game.effects.arms.last_us, "tests": game.effects.arms.tests,
				"hits": game.effects.arms.hits, "flights": game.effects.arms.flights.size()}
	previous = now
	if d.elapsed >= kill_sample:
		kill_sample = d.elapsed + 0.5
		kill_log.append(d.dead_count)
		var n := kill_log.size()
		if n > 2:
			peak_second = maxi(peak_second, kill_log[-1] - kill_log[-3])
		if n > 10:
			peak_five = maxi(peak_five, kill_log[-1] - kill_log[-11])
	var walking_time := d.elapsed - (1.0 if straight_walk else 0.0)
	if walking_time >= 60 * (sample_colony.size() + 1):
		sample_colony.append(game._colony.adult_count + game._colony.pup_count)
		sample_kills.append(d.dead_count)
		fps_by_minute.append(snappedf(minute_frames * 1000.0 / maxf(1.0, minute_ms), 0.1))
		minute_frames = 0
		minute_ms = 0.0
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
	# A player goes hunting first: whatever animal is nearest, at a run.
	if not god and d.elapsed < game.prey.EARLY and detour <= d.elapsed:
		var quarry := Vector3.INF
		for c: Node3D in game.prey.creatures:
			if c.is_in_group("townsfolk") and p.distance_squared_to(c.position) < p.distance_squared_to(quarry) and p.distance_to(c.position) < 20.0:
				quarry = c.position
		if quarry.is_finite():
			nearby = true
			if not game._colony.find_corpse(p, 1.2):
				dir = (quarry - p).normalized()
	if course.size() and game.abomination != "":
		dir = Vector3.FORWARD.rotated(Vector3.UP, -deg_to_rad(course[int((d.elapsed - game.awakened_at) / 3.0) % course.size()]))
		nearby = false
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

func _portrait_pose(elapsed: float) -> bool:
	if elapsed >= 12:
		return true
	var arms: Node = game.effects.arms
	if game.abomination == "clock":
		return arms.titan.hour < arms.titan.DIAL or elapsed >= 9.0
	return true

## Stress course only. Populate the current bands up to their normal live cap
## even when an awakened weapon kills faster than the gates admit new people.
func _fill_street() -> void:
	var crowd: Node = game.crowd
	var missing: int = mini(24, crowd.CAP - crowd.people.size())
	if missing <= 0 or crowd.bands.is_empty():
		return
	var band = crowd.bands[crowd.dice.randi() % crowd.bands.size()]
	if band.kind == "retinue":
		return
	if crowd_gates:
		if not crowd.in_sight(band.home, crowd.KEEP_AHEAD):
			return
		for i in missing:
			band.waiting += 1
			if not crowd._enter(band):
				band.waiting -= 1
				break
		return
	for i in missing:
		var at: Vector3 = game._rat.position + Vector3(crowd.dice.randf_range(-18, 18), 0, crowd.dice.randf_range(-10, 10))
		var street: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
		if game._colony.nav.is_blocked_xy(street.x, street.y):
			continue
		band.waiting += 1
		crowd.recruit(band, Vector3(street.x, 0, street.y), Vector2(i % 5 - 2, i / 5))

func _film(elapsed: float) -> void:
	if game.awakening.playing() and (film.size() or film_awake.size()):
		while plate_shots.size() and game.awakening._t >= plate_shots[0]:
			_expose("p%05.2f" % plate_shots.pop_front())
	while film.size() and elapsed >= film[0]:
		_expose("t%05.1f" % film.pop_front())
	if game.awakened_at >= 0.0:
		while film_awake.size() and elapsed >= game.awakened_at + film_awake[0]:
			_expose("a%05.1f" % film_awake.pop_front())

func _expose(id: String) -> void:
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	previous = 0
	var path := OS.get_environment("PLAAG_TEST_ROOT").path_join(id + ".jpg")
	picture.save_jpg(path, 0.88)

func _take_portrait() -> void:
	await RenderingServer.frame_post_draw
	var filename := OS.get_environment("PLAAG_TEST_ROOT").path_join("street.png")
	get_viewport().get_texture().get_image().save_png(filename)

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
		"abomination": game.abomination, "awakened_at": game.awakened_at,
		"peak_jobs": game.effects.arms.peak_jobs, "peak_flights": game.effects.arms.peak_flights,
		"peak_hits": game.effects.arms.peak_hits, "peak_tests": game.effects.arms.peak_tests,
		"peak_us": game.effects.arms.peak_us, "peak_depth": game.effects.arms.peak_depth,
		"proc_hits": game.effects.arms.proc_hits, "dropped": game.effects.arms.dropped,
		"giant_mass": game.effects.arms.giants.mass, "rat_king": game.effects.arms.giants.king,
		"midnights": game.effects.arms.titan.midnight_count, "stage": game.effects.arms.titan.stage,
		"longest_chain": game.chain.longest, "chain_tier": game.chain.best_tier, "fury": game.effects.arms.fury,
		"cumulative_kills_by_minute": sample_kills,
		"peak_kills_second": peak_second, "peak_kills_5s": peak_five / 5.0,
		"crowd_peak": game.crowd.peak, "bodies": game.crowd.figures.total_bodies if game.crowd.figures else 0, "flung": game.crowd._flung.size(), "crowd_bands": game.crowd.arrivals, "crowd_us": game.crowd.peak_us, "crowd_mean_us": game.crowd.total_us / maxi(1, game.crowd.ticks),
		"weapons_mean_us": game.effects.arms.total_us / maxi(1, game.effects.arms.ticks),
		"fps_by_minute": fps_by_minute,
		"build": build, "swallowed_mass": game._rat.swallowed, "girth": game._rat.girth, "bulk": game._rat.bulk, "max_health": game._rat.max_health, "gluttony": [game.effects.arms.glutton.eaten, game.effects.arms.glutton.people, game.effects.arms.glutton.moves] if game.effects.arms.glutton else [],
		"rerolls_used": spent_rerolls,
		"lead_bot": game._rat.bot_mode,
		"preview": preview,
		"censored": not game.director.has_ended(),
		"kills": game.director.dead_count,
		"kills_per_minute": 60.0 * game.director.dead_count / maxf(0.01, game.director.elapsed),
		"colony": game._colony.adult_count + game._colony.pup_count,
		"viewport": str(get_window().size),
		"render_target": str(get_viewport().get_texture().get_size()) if full_crowd else "",
		"seed": game.world_seed,
		"seconds": game.director.elapsed,
		"walk_seconds": game.director.elapsed - 1.0 if straight_walk else 0.0,
		"distance": game.distance,
		"slow": slow.slice(0, 40), "hands": game.hands, "banked": game.banked, "levels": game.level_times,
		"perks": game.stacks,
		"landmarks": game.fallen.size(),
		"met": game.hunts, "eaten": game.prey.eaten, "joined": game.prey.joined, "prey": game.prey.kinds_eaten,
		"beaten": game.beaten,
		"peak": game.director.peak_colony,
		"death_trace": death_trace,
		"reason": game.director.end_reason,
		"colony_by_minute": sample_colony,
		"frames": frames.size(),
		"measure_from": measure_from, "measured_crowd_mean": float(measured_people) / maxi(1, frames.size()), "measured_crowd_peak": measured_peak,
		"average_fps": frames.size() * 1000.0 / maxf(total_ms, 1),
		"worst_second": worst_second,
		"worst_work": worst_work,
		"median_ms": frames[frames.size() / 2] if frames.size() else 0,
		"max_ms": frames[-1] if frames.size() else 0,
		"over_33": over,
		"p95_ms": frames[floori((frames.size() - 1) * 0.95)] if frames.size() else 0,
		"p99_ms": frames[floori((frames.size() - 1) * 0.99)] if frames.size() else 0,
	}
	print("ENDLESS_SAMPLE ", JSON.stringify(sample))
	var next := int(get_tree().get_meta("endless_pair_index", 0)) + 1
	if next < pair_runs:
		get_tree().set_meta("endless_pair_index", next)
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().reload_current_scene.call_deferred()
		return
	get_tree().quit()
