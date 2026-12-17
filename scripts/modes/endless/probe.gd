extends Node

var game: Node
var hunt := preload("res://scripts/modes/endless/bosses/probe.gd").new()
var previous := 0
var measure_from := 1.0
var frames := PackedFloat32Array()
var gpu_view: RID
var measured_people := 0
var measured_peak := 0
var full_crowd := false
var crowd_gates := false
var worst_ms := 0.0
var worst_second := 0.0
var worst_work := {}
var profile_from := INF
var street_laps := false
var profile_frames := PackedFloat32Array()
var cpu_frames := PackedFloat32Array()
var gpu_frames := PackedFloat32Array()
var work_frames := [[], [], []]
var total_ms := 0.0
var detour := 0.0
var sample_at := 5.0
var from := Vector3.ZERO
var next_input := 0.0
var sample_colony := []
var sample_kills := []
## Each minute: [Crowd mean, hostile mean, heads sent, Elites, Archer companies,
## people who left, Vigilance, credits earned, purse, reserved (formerly chest), Finds laid so far].
var town_by_minute := []
## Each minute: the living rats of each Breed, plain first (breeds.gd).
var breed_by_minute := []
var _town_sum := Vector3.ZERO
var captures := {}
var capture_mode := false
var choice_wait := 0.0
var limit := 1800.0
var draft_runs := 0
var perf_crowd := 0                 # time only frames with this many live people
var compare_rites := false
var next_crowd_sample := 0.0
var visible_crowd: Array[int] = []
var render_gpu: Array[float] = []
var run_count := 1
var both := false
var rite_spec := []
## --hunter=<kind>: the rite film's boss is this Exterminator, not the roster's next.
var rite_hunter := ""
var _rite_pin := Vector3.INF     # where --hunter keeps the Lead Rat, so the hunter comes to it
var tableau_wait := 0.0
var tableau := false              # exercise a rite up close on its own street
## The bot fires Rage when its meter is full (not with --no-rage, nor when a film
## sets the moment with --rage-at=).
var rage_bot := true
var _rage_held := false
var rite_site: RefCounted
var rite_who: RefCounted
var rite_from := 0.0
var rite_next := -1.0
var tired := {}
var near_site: RefCounted
var god := false
var church_rats := 0
var church_queue: Array = []    # --church=<kind,kind,...>, one after the other
var sealed_end_probe := ""
## Dev: --forsworn-start: the Countryside run starts with the King's signet, the Lead
## Rat is put down near the Hanged King's tree at once and under it after 1.5 s, so the
## Forsworn is called and his hooks seal the lea (church/forsworn_sealed.gd).
var forsworn_start := false
var forsworn_step := 0
var church_walk_on := false     # --church-walk-on: choose Walk on when an end boss is won
var walked_on := false          # this round was reached by that Walk on
var walked_for := 0.0
var film_every := 0.0
var film_next := 0.0
## The first reason the woodcut page stopped printing the street (round.gd
## page_fault), or "" if it held all Run. Dev: --tab-at=<s> presses Tab then, as a
## player might, to show that no key takes the page away.
var page_fault := ""
var tab_at := -1.0
## Dev: --move=<id> holds that movement from the start (its Practice and Mastery may
## then be granted with --grant); --move-every=<s> uses it that often, aimed along
## the way the Lead Rat runs; --move-film saves drawings 2 and 5 of each use.
var move_id := ""
var move_every := 0.0
var move_next := 0.0
var move_film := false
var move_uses := 0
var move_frames: Array = []
## Dev: --flash-film=<n> keeps n pictures, 1.5 s apart, each taken while somebody in
## sight is printed white by a hit (InfectionComponent.flashing).
var flash_film := 0
var flash_next := 0.0
## Dev: --bite-film=<n> makes the Lead Rat bite violently n times, 3 s apart, soft and
## hard by turns (lead_rat.gd trigger_violent_bite), and keeps every frame after each.
var bite_film := 0
var bite_next := 3.0
var bite_frames := 0
var bite_tag := ""
var church_start := -1
var church_film: RefCounted
var church_retreat: RefCounted
var church_bot := false         # goes where somebody who knows the Church would
var read_telegraphs := false
var straight_walk := false
var steer := Vector3.RIGHT
var waypoint := Vector3.INF
var destination := Vector3.INF
var death_trace := []
var first_follower := -1.0
var hand_times: Array[float] = []
var choice_log: Array = []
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
## Dev: --rats=<n,n,...> keeps the Colony at so many Adults, eight seconds each
## from the awakening on.
var rats: Array = []
var film_tide := false
var film_press := false
var film_house := false
var film_hands: Array = []
var grants_at := {}
var surge_at := -1.0
var slow: Array = []            # [second, ms, stream, reinforcement, weapons, crowd (us), process, physics (ms)]
var plate_shots: Array = [0.09, 0.4, 0.8, 1.6]
var kill_log := PackedInt32Array()
var kill_sample := 0.0
var peak_second := 0
var peak_five := 0
var fps_by_minute := []
var minute_frames := 0
var minute_ms := 0.0
## Dev: --policy=follow takes whatever the run offers towards the nearest recipe;
## --policy=force[:<form>] is after one Abomination whatever comes (chosen by the
## seed when none is named). --until-awake stops a little after it wakes.
var policy := ""
## --quick-hands advances just the Blight levels and their wait for dealer
## reviews. Every choice still comes from the live picker.
var quick_hands := false
var _review_at := 2.0
var until_awake := false
var awoke: Array = []           # [kind, title, second]
const LOOK := preload("res://scripts/style/look.gd")
const PRIORITIES := {
	"glutton": ["cannibal", "pounce", "belly", "haunch", "table", "bellow", "retch", "blubber"],
	"brood": ["birth", "maturing", "carrion", "brood", "red", "feeding", "crown"],
	"contagion": ["miasma", "wisp", "bubo", "contagion", "death", "breath", "vapour"],
	"carrion": ["corpse", "touch", "feeding", "frenzy", "bubo", "bell", "gorge", "rot"],
	"frenzy": ["wave", "gnaw", "teeth", "long_teeth", "king", "wake", "reach"],
	"crow": ["crow_call", "crow_wings", "crow_peck", "crow_feast", "skin", "regen"],
}

var limb_deaths := 0
var attributed_dead := 0

func _record_kill(_kind: String, _n: int, _at: Vector3) -> void:
	if game.director.dead_count > attributed_dead:
		if game.effects.arms.cause == "deep":
			limb_deaths += game.director.dead_count - attributed_dead
		attributed_dead = game.director.dead_count


func _record_kill_native(n: int) -> void:
	limb_deaths += n
	attributed_dead = game.director.dead_count

func _hitch(operation: String, key: String, us: int) -> void:
	print("HITCH frame=%d t=%.3f op=%s key=%s us=%d" % [Engine.get_process_frames(), game.director.elapsed, operation, key, us])


# --hitch-trace separates engine draw time from the two parts of the
# main loop around this probe. Keep render-server queries off normal runs.
const PIPELINES := [
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION,
]
var _trace_post := 0
var _trace_pre := 0
var _trace_process := 0
var _trace_patch := -1
var _trace_peak := 0
var _trace_boss: Node
var _trace_action := ""
var _trace_pipes := PackedInt64Array([0, 0, 0, 0, 0])


func _trace_before() -> void:
	var age: float = game.playground.age if game.playground else game.director.elapsed
	if is_instance_valid(_trace_boss) and _trace_action != _trace_boss.action:
		_trace_action = _trace_boss.action
		print("HITCH_HUNT frame=%d t=%.3f kind=%s action=%s" % [Engine.get_process_frames(), age, _trace_boss.kind, _trace_action])
	if _trace_patch < 0 and not game.church.light.patches.is_empty():
		_trace_patch = Engine.get_process_frames()
		print("HITCH_LIGHT frame=%d t=%.3f kind=%s" % [_trace_patch, age, game.church.light.patches[0].kind])
	_trace_pre = Time.get_ticks_usec()


func _trace_after() -> void:
	var now := Time.get_ticks_usec()
	var frame := now - _trace_post
	var age: float = game.playground.age if game.playground else game.director.elapsed
	var peak := age >= profile_from and frame > _trace_peak
	if peak:
		_trace_peak = frame
	var counts := PackedInt64Array()
	for source in PIPELINES:
		counts.append(RenderingServer.get_rendering_info(source))
	if peak or frame > 60000 or counts != _trace_pipes or _trace_patch == Engine.get_process_frames():
		var changes := counts.duplicate()
		for i in counts.size():
			changes[i] -= _trace_pipes[i]
		print("HITCH_TRACE frame=%d t=%.3f us=%d to_process=%d to_pre=%d draw=%d delta_pipes=%s" % [
			Engine.get_process_frames(), age, frame, _trace_process - _trace_post, _trace_pre - _trace_process, now - _trace_pre, changes])
		_trace_pipes = counts
	_trace_post = now


func _ready() -> void:
	const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
	Foundry.CutQueue.report_hitch = _hitch
	process_mode = PROCESS_MODE_ALWAYS
	game = get_parent()
	game.picker.visibility_changed.connect(func() -> void:
		if game.picker.visible:
			choice_log.append([snappedf(game.director.elapsed, 0.1), game.current_offer, game.hand_picks]))
	game.director.payout.connect(_record_kill)
	if game.get("death_queue") != null:
		game.death_queue.set_probe(self)
	game._rat.died.connect(func():
		for frame in get_stack():
			death_trace.append(str(frame.source).get_file() + "." + str(frame.function)))
	var requested := OS.get_environment("PLAAG_TEST_RESOLUTION").split("x")
	if DisplayServer.get_name() != "headless" and requested.size() == 2:
		var pixels := Vector2i(int(requested[0]), int(requested[1]))
		if pixels.x > 0 and pixels.y > 0:
			get_window().min_size = pixels
			get_window().size = pixels
	var args := OS.get_cmdline_user_args()
	if args.has("--hitch-trace") and DisplayServer.get_name() != "headless":
		print("HITCH_TRACE delta_pipes=canvas,mesh,surface,draw,specialization")
		_trace_post = Time.get_ticks_usec()
		game._spawner.exterminator_arrived.connect(func(boss: Node3D) -> void:
			if "action" in boss:
				_trace_boss = boss
				_trace_action = "")
		RenderingServer.frame_pre_draw.connect(_trace_before)
		RenderingServer.frame_post_draw.connect(_trace_after)
	# Dev: --frames films every drawn frame in any mode below (frame_film.gd).
	if Array(args).any(func(a): return a == "--frames" or a.begins_with("--frames=")) and DisplayServer.get_name() != "headless":
		var frames: Node = preload("res://scripts/modes/endless/frame_film.gd").new()
		frames.setup(game, args)
		add_child(frames)
		if game.playground:
			game.playground.recorder = frames
	if game.playground:
		for arg in args:
			if arg.begins_with("--profile-from="):
				profile_from = float(arg.trim_prefix("--profile-from="))
				if args.has("--profile-1080") and DisplayServer.get_name() != "headless":
					_profile_window()
				RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
				game.playground.report_profile = _report_profile
				return
		set_process(false)
		return
	street_laps = args.has("--street-laps")
	# --church-walk-on with a sealed end boss (--church=<id>_end): the bot walks on
	# from the won end boss, and the round it reaches (not the Area the run began
	# in) reports where it landed and ends the probe. Whole-run bots keep playing.
	var began_in := "town"
	for a: String in args:
		if a.begins_with("--area="):
			began_in = a.trim_prefix("--area=")
		if a.begins_with("--church=") and a.contains("_end"):
			church_walk_on = args.has("--church-walk-on")
	walked_on = church_walk_on and str(game.area_id) != began_in
	if Array(args).any(func(a): return a.begins_with("--raid=")):
		set_process(false)
		preload("res://scripts/modes/endless/bosses/raid_probe.gd").new().setup(self, args)
		return
	if Array(args).any(func(a): return a.begins_with("--menu-film=")):
		set_process(false)
		if not get_tree().root.has_meta(&"menu_film"):
			var film: Node = preload("res://scripts/ui/menus/menu_film.gd").new()
			film.setup(game, args)
			get_tree().root.set_meta(&"menu_film", true)
			get_tree().root.add_child.call_deferred(film)
		return
	if Array(args).any(func(a): return a.begins_with("--loading-film")):
		set_process(false)
		if not get_tree().root.has_meta(&"loading_film"):
			var loading_film: Node = preload("res://scripts/ui/menus/loading_film.gd").new()
			loading_film.setup(game, args)
			get_tree().root.set_meta(&"loading_film", true)
			get_tree().root.add_child.call_deferred(loading_film)
		return
	if args.has("--walk-on-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"walk_on_film"):
			var walk_on_film: Node = preload("res://scripts/modes/endless/walk_on_film.gd").new()
			walk_on_film.setup(game, args)
			get_tree().root.set_meta(&"walk_on_film", true)
			get_tree().root.add_child.call_deferred(walk_on_film)
		return
	if args.has("--harbour-folk-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"harbour_folk_film"):
			get_tree().root.set_meta(&"harbour_folk_film", true)
			var harbour_film: Node = preload("res://scripts/modes/endless/harbour_folk_film.gd").new()
			harbour_film.game = game
			game.add_child.call_deferred(harbour_film)
		return
	if args.has("--pits-folk-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"pits_folk_film"):
			get_tree().root.set_meta(&"pits_folk_film", true)
			var pits_film: Node = preload("res://scripts/modes/endless/pits_folk_film.gd").new()
			pits_film.game = game
			game.add_child.call_deferred(pits_film)
		return
	if args.has("--field-folk-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"field_folk_film"):
			get_tree().root.set_meta(&"field_folk_film", true)
			var field_film: Node = preload("res://scripts/modes/endless/field_folk_film.gd").new()
			field_film.game = game
			game.add_child.call_deferred(field_film)
		return
	if args.has("--pits-hunt-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"pits_hunt_film"):
			get_tree().root.set_meta(&"pits_hunt_film", true)
			var pits_hunt_film: Node = preload("res://scripts/modes/endless/pits_hunt_film.gd").new()
			pits_hunt_film.game = game
			game.add_child.call_deferred(pits_hunt_film)
		return
	if args.has("--harbour-hunt-film") or args.has("--harbour-sink-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"harbour_hunt_film"):
			get_tree().root.set_meta(&"harbour_hunt_film", true)
			var harbour_hunt_film: Node = preload("res://scripts/modes/endless/harbour_hunt_film.gd").new()
			harbour_hunt_film.game = game
			game.add_child.call_deferred(harbour_hunt_film)
		return
	if args.has("--field-hunt-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"field_hunt_film"):
			get_tree().root.set_meta(&"field_hunt_film", true)
			var field_hunt_film: Node = preload("res://scripts/modes/endless/field_hunt_film.gd").new()
			field_hunt_film.game = game
			game.add_child.call_deferred(field_hunt_film)
		return
	if args.has("--drain-film") and not get_tree().root.has_meta(&"drain_film"):
		get_tree().root.set_meta(&"drain_film", true)
		var drain_film: Node = preload("res://scripts/modes/endless/drain_film.gd").new()
		drain_film.game = game
		game.add_child.call_deferred(drain_film)
	if args.has("--torch-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"torch_film"):
			get_tree().root.set_meta(&"torch_film", true)
			var torch_film: Node = preload("res://scripts/modes/endless/torch_film.gd").new()
			torch_film.game = game
			game.add_child.call_deferred(torch_film)
		return
	if args.has("--carrier-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"carrier_film"):
			get_tree().root.set_meta(&"carrier_film", true)
			var carrier_film: Node = preload("res://scripts/modes/endless/carrier_film.gd").new()
			carrier_film.game = game
			game.add_child.call_deferred(carrier_film)
		return
	if args.has("--picker-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"picker_film"):
			get_tree().root.set_meta(&"picker_film", true)
			var picker_film: Node = preload("res://scripts/modes/endless/picker_film.gd").new()
			picker_film.game = game
			game.add_child.call_deferred(picker_film)
		return
	if args.has("--blight-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"blight_film"):
			get_tree().root.set_meta(&"blight_film", true)
			var blight_film: Node = preload("res://scripts/modes/endless/blight_film.gd").new()
			blight_film.game = game
			game.add_child.call_deferred(blight_film)
		return
	if args.has("--rat-burst-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"rat_burst_film"):
			get_tree().root.set_meta(&"rat_burst_film", true)
			var burst_film: Node = preload("res://scripts/modes/endless/rat_burst_film.gd").new()
			burst_film.game = game
			game.add_child.call_deferred(burst_film)
		return
	if Array(args).any(func(a: String) -> bool: return a == "--death-film" or a.begins_with("--death-film=")):
		set_process(false)
		if not get_tree().root.has_meta(&"death_film"):
			get_tree().root.set_meta(&"death_film", true)
			var death_film: Node = preload("res://scripts/modes/endless/death_film.gd").new()
			death_film.game = game
			game.add_child.call_deferred(death_film)
		return
	if Array(args).any(func(a: String) -> bool: return a == "--beasts-film" or a.begins_with("--beasts-film=")):
		set_process(false)
		if not get_tree().root.has_meta(&"beasts_film"):
			get_tree().root.set_meta(&"beasts_film", true)
			var beasts_film: Node = preload("res://scripts/modes/endless/beasts_film.gd").new()
			beasts_film.game = game
			game.add_child.call_deferred(beasts_film)
		return
	if args.has("--finds-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"finds_film"):
			get_tree().root.set_meta(&"finds_film", true)
			var finds_film: Node = preload("res://scripts/modes/endless/finds_film.gd").new()
			finds_film.game = game
			game.add_child.call_deferred(finds_film)
		return
	if args.has("--drop-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"drop_film"):
			get_tree().root.set_meta(&"drop_film", true)
			var drop_film: Node = preload("res://scripts/modes/endless/drop_film.gd").new()
			drop_film.game = game
			game.add_child.call_deferred(drop_film)
		return
	# The Vigilance director: the year tolled (--year-film), its late cards
	# (--director-film), and the Journeyman of every kind (--journeymen-film); the
	# Colony's three gnaws, boss, lesser and least (--gnaw-film).
	for film_flag: String in ["--year-film", "--director-film", "--journeymen-film", "--gnaw-film"]:
		if args.has(film_flag):
			set_process(false)
			var film_name := film_flag.trim_prefix("--").replace("-", "_")
			if not get_tree().root.has_meta(film_name):
				get_tree().root.set_meta(film_name, true)
				var vigil_film: Node = load("res://scripts/modes/endless/%s.gd" % film_name).new()
				vigil_film.game = game
				game.add_child.call_deferred(vigil_film)
			return
	if args.has("--rats-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"rats_film"):
			get_tree().root.set_meta(&"rats_film", true)
			var rats_film: Node = preload("res://scripts/modes/endless/rats_film.gd").new()
			rats_film.game = game
			game.add_child.call_deferred(rats_film)
		return
	if args.has("--breeds-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"breeds_film"):
			get_tree().root.set_meta(&"breeds_film", true)
			var breeds_film: Node = preload("res://scripts/modes/endless/breeds_film.gd").new()
			breeds_film.game = game
			game.add_child.call_deferred(breeds_film)
		return
	if args.has("--evolutions-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"evolutions_film"):
			get_tree().root.set_meta(&"evolutions_film", true)
			var evolutions_film: Node = preload("res://scripts/modes/endless/evolutions_film.gd").new()
			evolutions_film.game = game
			game.add_child.call_deferred(evolutions_film)
		return
	if args.has("--water-film"):
		set_process(false)
		if not get_tree().root.has_meta(&"water_film"):
			get_tree().root.set_meta(&"water_film", true)
			var water_film: Node = preload("res://scripts/modes/endless/water_film.gd").new()
			water_film.game = game
			game.add_child.call_deferred(water_film)
		return
	if args.has("--harbour-film") or args.has("--harbour-perf"):
		set_process(false)
		if not get_tree().root.has_meta(&"harbour_film"):
			get_tree().root.set_meta(&"harbour_film", true)
			var harbour_film: Node = preload("res://scripts/modes/endless/harbour_film.gd").new()
			harbour_film.game = game
			harbour_film.perf = args.has("--harbour-perf")
			game.add_child.call_deferred(harbour_film)
		return
	if args.has("--pits-film") or args.has("--pits-perf"):
		set_process(false)
		if not get_tree().root.has_meta(&"pits_film"):
			get_tree().root.set_meta(&"pits_film", true)
			var pits_film: Node = preload("res://scripts/modes/endless/pits_film.gd").new()
			pits_film.game = game
			pits_film.perf = args.has("--pits-perf")
			game.add_child.call_deferred(pits_film)
		return
	if args.has("--field-film") or args.has("--field-perf"):
		set_process(false)
		if not get_tree().root.has_meta(&"field_film"):
			get_tree().root.set_meta(&"field_film", true)
			var field_film: Node = preload("res://scripts/modes/endless/field_film.gd").new()
			field_film.game = game
			field_film.perf = args.has("--field-perf")
			game.add_child.call_deferred(field_film)
		return
	if args.has("--boss-bar-film"):
		set_process(false)
		return
	if args.has("--nest-acts") and not get_tree().root.has_meta(&"nest_acts"):
		get_tree().root.set_meta(&"nest_acts", true)
		var acts: Node = preload("res://scripts/modes/endless/nest_acts.gd").new()
		acts.game = game
		game.add_child.call_deferred(acts)
	if Array(args).any(func(a: String) -> bool: return a.begins_with("--nest-film") or a.begins_with("--nest-pan-film")):
		set_process(false)
		if not get_tree().root.has_meta(&"nest_film"):
			var nest_film: Node = preload("res://scripts/ui/nest/nest_film.gd").new()
			nest_film.setup(game, args)
			get_tree().root.set_meta(&"nest_film", true)
			get_tree().root.add_child.call_deferred(nest_film)
		return
	if Array(args).any(func(a): return a.begins_with("--announce-film=")):
		set_process(false)
		preload("res://scripts/modes/endless/announce/film.gd").new().start(self, game, args)
		return
	if args.has("--street-only"):
		game.church.next = game.church.HOURS.size()
		game._spawner._next_hunt = INF
	if args.has("--profile-1080") and DisplayServer.get_name() != "headless":
		# A decorated 1080p window loses rows to the Windows title bar.
		get_window().borderless = true
		get_window().size = Vector2i(1920, 1080)
	if args.has("--repeatable"):
		seed(game.world_seed)
	film_tide = args.has("--film-tide")
	film_press = args.has("--film-press")
	film_house = args.has("--film-house")
	if film_press:
		game.next_hand = INF
	full_crowd = args.has("--full-crowd") and DisplayServer.get_name() != "headless"
	crowd_gates = args.has("--crowd-gates")
	if full_crowd or (args.has("--profile-1080") and DisplayServer.get_name() != "headless"):
		_profile_window()
	hunt.setup(game,args)
	god = args.has("--god")
	capture_mode = args.has("--captures")
	tableau = args.has("--rite-tableau")
	rage_bot = not args.has("--no-rage")
	for a in args:
		if a.begins_with("--rage-at="):
			rage_bot = false
	compare_rites = args.has("--perf-compare-rites")
	if args.has("--gpu-perf") and DisplayServer.get_name() != "headless":
		gpu_view = get_viewport().get_viewport_rid()
	church_bot = args.has("--church-bot")
	if args.has("--church-retreat"):
		church_retreat = preload("res://scripts/modes/endless/church/retreat.gd").new()
	if args.has("--church-film"):
		church_film = preload("res://scripts/modes/endless/church/film.gd").new()
	straight_walk = args.has("--walk")
	read_telegraphs = args.has("--dodge")
	# --spared: the Lead Rat cannot die, so a bot Run lasts to --limit (Finds counts).
	if args.has("--spared"):
		game._rat.god_mode = true
	if god:
		limit = 960.0
	if args.has("--perf"):
		limit = 8
	# Dev: --breeds=bloater:7,runner:3 holds those Breeds' stacks from the start,
	# before --perf-adults raises its rats, whatever is picked later.
	for a in args:
		if a.begins_with("--breeds="):
			game.effects.breeds.force(a.trim_prefix("--breeds="))
	for a in args:
		if a.begins_with("--church="):
			church_queue = Array(a.trim_prefix("--church=").split(","))
			sealed_end_probe = "reliquary_end" if church_queue.has("reliquary_end") else ("bell_end" if church_queue.has("bell_end") else ("inquisitor_end" if church_queue.has("inquisitor_end") else ("cherub_end" if church_queue.has("cherub_end") else ("forsworn" if church_queue.has("forsworn") else ""))))
			game.church.next = game.church.ORDER.size()
			# He seals round the Hanged King's tree: the Lead Rat is put down by it first.
			forsworn_start = forsworn_start or church_queue.has("forsworn")
		if a == "--forsworn-start":
			forsworn_start = true
			sealed_end_probe = "forsworn"
			game.church.next = game.church.ORDER.size()
		if a.begins_with("--film-every="):
			film_every = float(a.trim_prefix("--film-every="))
		if a.begins_with("--tab-at="):
			tab_at = float(a.trim_prefix("--tab-at="))
		if a.begins_with("--move="):
			move_id = a.trim_prefix("--move=")
			game._rat.movement.offered = true
			game._rat.movement.choose(move_id)
		if a.begins_with("--move-every="):
			move_every = float(a.trim_prefix("--move-every="))
			move_next = move_every
		if a == "--move-film":
			move_film = true
		if a.begins_with("--flash-film="):
			flash_film = int(a.trim_prefix("--flash-film="))
		if a.begins_with("--bite-film="):
			bite_film = int(a.trim_prefix("--bite-film="))
		# Dev: --church-rats=<n> is what the Colony is made up to all along.
		# Dev: --church-great casts each street Church foe's screen-wide blow 3 s after arrival (church/great_blow.gd).
		if a.begins_with("--church-start="):
			church_start = int(a.trim_prefix("--church-start="))
		if a.begins_with("--church-rats="):
			church_rats = int(a.trim_prefix("--church-rats="))
		if a.begins_with("--build="):
			build = a.trim_prefix("--build=").to_lower()
		if a.begins_with("--preview-build="):
			build = a.trim_prefix("--preview-build=").to_lower()
			preview = true
		if a == "--crow-awake":
			build = "great_crow"
			preview = true
		elif a.begins_with("--crow-awake="):
			build = "great_crow"
			preview = true
			hold_stage = int(a.trim_prefix("--crow-awake="))
		if a == "--crow-gallery":
			# The Great Crow held beside the Lead Rat, its six drawings in turn at
			# three headings, half a second each (great_crow.gd).
			Engine.set_meta("crow_gallery", true)
		if a.begins_with("--film="):
			film = Array(a.trim_prefix("--film=").split_floats(","))
		if a.begins_with("--film-hand="):
			film_hands.append(a.trim_prefix("--film-hand=").split(","))
		if a.begins_with("--grant-at="):
			var grant := a.trim_prefix("--grant-at=").split(":")
			grants_at[float(grant[0])] = grant[1].split(",")
		if a.begins_with("--film-awake="):
			film_awake = Array(a.trim_prefix("--film-awake=").split_floats(","))
		if a.begins_with("--measure-from="):
			measure_from = float(a.trim_prefix("--measure-from="))
		if a.begins_with("--start-at="):
			game.director.elapsed = float(a.trim_prefix("--start-at="))
			game._spawner._elapsed = game.director.elapsed
		if a.begins_with("--profile-from="):
			profile_from = float(a.trim_prefix("--profile-from="))
			RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
		if a.begins_with("--course="):
			course = Array(a.trim_prefix("--course=").split_floats(","))
		if a.begins_with("--hold-stage="):
			hold_stage = int(a.trim_prefix("--hold-stage="))
		if a.begins_with("--rats="):
			rats = Array(a.trim_prefix("--rats=").split_floats(","))
		if a.begins_with("--surge-at="):
			surge_at = float(a.trim_prefix("--surge-at="))
		if a.begins_with("--wyrm-held="):
			game.effects.arms.wyrm.held = maxi(0, int(a.trim_prefix("--wyrm-held=")))
		if a.begins_with("--perf-crowd="):
			perf_crowd = int(a.trim_prefix("--perf-crowd="))
		if a.begins_with("--draft-sim=") and not Engine.has_meta("draft_sim_done"):
			draft_runs = int(a.trim_prefix("--draft-sim="))
		if a.begins_with("--hunter="):
			rite_hunter = a.trim_prefix("--hunter=")
		if a.begins_with("--rites="):
			var specs := a.trim_prefix("--rites=").split("+")
			run_count = specs.size()
			rite_spec = Array(specs[mini(int(Engine.get_meta("probe_run", 0)), run_count - 1)].split(":"))
		if a.begins_with("--policy="):
			policy = a.trim_prefix("--policy=")
			if policy == "both":
				both = true
				policy = ["follow", "force"][int(Engine.get_meta("probe_run", 0)) % 2]
		if a.begins_with("--runs="):
			run_count = int(a.trim_prefix("--runs="))
		if a.begins_with("--limit="):
			limit = float(a.trim_prefix("--limit="))
	if street_laps:
		limit = INF # The twenty-second walk starts after its district is full.
	if straight_walk or perf_crowd > 0 or args.has("--uncapped"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	if perf_crowd > 0 and DisplayServer.get_name() != "headless":
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	quick_hands = args.has("--quick-hands")
	if quick_hands:
		game.picker.chosen.connect(_review_pick)
		game.patron_in_wrath.connect(func(patron: String) -> void: print("WRATH ", patron))
	until_awake = args.has("--until-awake")
	game.awakened.connect(func(kind: String, title: String, _text: String) -> void: awoke.append([kind, title, snappedf(game.director.elapsed, 0.1)]))
	if policy.begins_with("force"):
		build = policy.trim_prefix("force:") if policy.begins_with("force:") else forced_row(game.world_seed)
		policy = "force"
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
	if game.Abominations.FORMS.has(build):
		plan.assign(game.sources.sample(build))
		if preview:
			for id in plan:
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
		# Dev: --evolve=swollen,fog,kings,lightning holds those Breeds' Evolutions from
		# the start (each Breed at its limit with its upgrade; breeds.gd evolve()).
		if a.begins_with("--evolve="):
			game.effects.breeds.evolve(a.trim_prefix("--evolve="), game)
		if a.begins_with("--king-mass=") and game.effects.arms.glutton:
			game._rat.swallowed = maxf(0.0, float(a.trim_prefix("--king-mass=")))
			game.effects.arms.glutton._grow()
		if a.begins_with("--art-film="):
			var art := preload("res://scripts/modes/endless/art_film.gd").new()
			add_child(art)
			art.setup(game, a.trim_prefix("--art-film="))
		if a.begins_with("--king-film="):
			var stage := preload("res://scripts/modes/endless/king_film.gd").new()
			add_child(stage)
			stage.setup(game, a.trim_prefix("--king-film="))
		if a.begins_with("--church-stage="):
			var stage := preload("res://scripts/modes/endless/church/stage_film.gd").new()
			add_child(stage)
			stage.setup(game, a.trim_prefix("--church-stage="))
		if a.begins_with("--tide-film="):
			var tide_film := preload("res://scripts/modes/endless/tide_film.gd").new()
			add_child(tide_film)
			tide_film.setup(game, a.trim_prefix("--tide-film="))
		if a == "--crow-dive-film":
			var dive_film := preload("res://scripts/modes/endless/crow_dive_film.gd").new()
			add_child(dive_film)
			dive_film.setup(game, self)
	# Grant the kit first so its places are available to the staged Colony.
	for a in args:
		if a.begins_with("--perf-adults="):
			game.effects.apply({"adults_now": maxi(0, int(a.trim_prefix("--perf-adults=")))})
			print("PERF_ADULTS ", game._colony.sim.adult_count(), " cap=", game._colony.follower_cap)
	# Compare two granted builds without borrowing further Perks from either pool.
	if args.has("--fixed-kit"):
		game.next_hand = INF
		game.quiet_until = INF
		game.awakening.done.connect(func(): game.quiet_until = INF)
	for arg in args:
		if arg.begins_with("--street-study="):
			set_process(false)
			var study := preload("res://scripts/modes/endless/street_study.gd").new()
			add_child(study)
			study.run.call_deferred(self, arg.trim_prefix("--street-study="))
		elif arg.begins_with("--elite-gallery="):
			set_process(false)
			preload("res://scripts/modes/endless/elites/gallery.gd").new().start.call_deferred(game, arg.trim_prefix("--elite-gallery=").split(","))
	if straight_walk:
		limit += 1.0  # one stationary second, then the full measured walk

func shot(id: String) -> void:
	if not capture_mode or captures.has(id):
		return
	captures[id] = true
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://docs/work/modes/endless/" + id + ".png")

## Give each named form the same number of trials. One recipe row is assigned
## before seeing a hand, independent of the run's family roll.
func forced_row(town_seed: int) -> String:
	var rows: Array = game.Abominations.rows(game.perks)
	return rows[posmod(town_seed - 1, rows.size())]


func _pick_score(card: PerkDef) -> int:
	if quick_hands and plan.is_empty() and card.ring > 0:
		if game.patrons.size() == 2 and game.temptations.is_empty() and not card.source in game.patrons:
			return 200
		return (90 if card.source in game.patrons else 40) + card.ring * 10
	if film_house and card.id == "foundations":
		return -1000
	if policy == "follow":
		return _follow_score(card)
	if not plan.is_empty():
		var favourite: String = game.perks[plan[0]].source
		if card.source == favourite:
			return 100 + 10 * card.ring + int(plan.has(card.id))
		return -30 if card.cursed else (4 if card.source == "Colony" else 0)
	if build == "scattered":
		var invested := 0
		for held in game.stacks:
			if game.perks[held].source == card.source:
				invested += int(game.stacks[held])
		return -10 * invested - int(game.stacks.get(card.id, 0))
	var priority: Array = PRIORITIES.get(build, ["skin", "miasma", "regen", "carrion", "brood", "swift", "gnaw", "wisp"])
	var index := priority.find(card.id)
	if index >= 0:
		return 30 - index
	return 5 if card.archetype.to_lower() == build else 0

func _follow_score(card: PerkDef) -> int:
	if card.cursed:
		return -20
	return 6 + 12 * int(game.sources.count.get(card.source, 0)) + 3 * card.ring + int(not game.stacks.has(card.id))

func _aim(p: Vector3) -> Vector3:
	var rites: Node3D = game.rites
	near_site = null
	for t: RefCounted in rites.trophies:
		if policy == "force" and _pick_score(game.perks[t.perk]) < 90:
			continue
		var gap: float = t.at.distance_to(p)
		if not t.of_boss and gap < (40.0 if t.state == "lies" else 28.0) and (t.family != "Brood" or t.state == "lies" or gap < 12.0):
			return t.at
	var best := Vector3.INF
	var least := INF
	for s: RefCounted in rites.sites:
		if s.state == "reward":
			return s.prize
		if s.away or s.state != "stands" or tired.get(s, 0.0) > 25.0:
			continue
		if s.kind == "altar" and (game._colony.adult_count < rites.cost() or rites.Forsaking.givable(game).is_empty()):
			continue
		var far: float = s.at.distance_to(p)
		if policy == "force" and plan.any(func(id: String) -> bool: return game.perks[id].source == s.family):
			far *= 0.55
		if s.kind == "bonfire":
			far *= 1.4
		if far < least:
			least = far
			best = s.at
			near_site = s
	if near_site and best == near_site.at and near_site.at.distance_to(p) < 9.0:
		tired[near_site] = tired.get(near_site, 0.0) + 0.2
	return best

func _close_to(p: Vector3, at: Vector3) -> bool:
	return p.distance_to(at) < 14.0

func _waits_at(p: Vector3) -> bool:
	return near_site != null and near_site.state in ["stands", "takes"] and near_site.kind != "landmark" and near_site.at.distance_to(p) < 3.3

## An Altar takes what does least; a Bonfire burns what would only be in the way.
func _rite_pick(hand: Array, action: String) -> String:
	var worst := ""
	var least := 1000000
	for card: PerkDef in hand:
		var score := _pick_score(card)
		if action == "give" and int(game.stacks.get(card.id, 0)) == 1:
			if plan.has(card.id):
				score = 100
			elif policy == "follow" and game.sources.count.has(card.source):
				score = 40
		if score < least:
			least = score
			worst = card.id
	if action == "give" and least >= (90 if policy == "force" else 38):
		return ""
	return worst

## Both players can spend their earned rerolls. One looks for an advance
## on an identifiable street weapon, the other for either assigned ingredient.
func redraw_below() -> int:
	if not game.current_offer.begins_with("Blight"):
		return 0
	if policy == "follow":
		return 50 if game.director.elapsed >= 90.0 else 0
	return 5 if not plan.is_empty() else 0

func _review_pick(id: String) -> void:
	var giants: Node = game.effects.arms.giants
	print("RINGS t=%.1f pick=%s patrons=%s temptations=%s forms=%s followers=%d giants=%d mass=%d king=%s" % [
		game.director.elapsed, id, game.patrons, game.temptations, game.forms, game._colony.sim.rat_count(),
		giants.beasts.size(), giants.mass, giants.king])
	_review_at = game.director.elapsed + 1.0


func _profile_window() -> void:
	# Keep a 1080p render target even when Windows reserves the title bar.
	var window := get_window()
	window.content_scale_size = Vector2i(1920, 1080)
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	window.borderless = true
	window.size = Vector2i(1920, 1080)


func _sample_profile(frame_ms: float) -> void:
	var rid := get_viewport().get_viewport_rid()
	profile_frames.append(frame_ms)
	cpu_frames.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
	gpu_frames.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	work_frames[0].append(game.stream_us)
	work_frames[1].append(game.effects.arms.last_us)
	work_frames[2].append(game.crowd.last_us)


func _record_worst(frame_ms: float, second: float) -> void:
	if frame_ms > worst_ms:
		worst_ms = frame_ms
		worst_second = second
		worst_work = {"stream_us": game.stream_us, "reinforce_us": game.reinforcement_us,
			"weapons_us": game.effects.arms.last_us, "tests": game.effects.arms.tests,
			"hits": game.effects.arms.hits, "flights": game.effects.arms.flights.size()}


func _report_profile() -> void:
	if not profile_frames.is_empty():
		profile_frames.sort()
		cpu_frames.sort()
		gpu_frames.sort()
		var p := floori((profile_frames.size() - 1) * 0.95)
		var total := 0.0
		for ms in profile_frames:
			total += ms
		print("STREET_PROFILE from=%.1f frames=%d fps=%.2f p50_ms=%.2f p95_ms=%.2f p99_ms=%.2f render_cpu_p95_ms=%.2f gpu_p95_ms=%.2f" % [profile_from, profile_frames.size(), profile_frames.size() * 1000.0 / total,
			profile_frames[floori((profile_frames.size() - 1) * 0.50)], profile_frames[p],
			profile_frames[floori((profile_frames.size() - 1) * 0.99)], cpu_frames[p], gpu_frames[p]])
		for times: Array in work_frames:
			times.sort()
		print("STREET_WORK_P95 stream_us=%d weapons_us=%d crowd_us=%d" % [work_frames[0][p], work_frames[1][p], work_frames[2][p]])
		print("STREET_WORST ms=%.2f second=%.2f worst_work=%s" % [worst_ms, worst_second, JSON.stringify(worst_work)])


func _process(delta: float) -> void:
	if _trace_post:
		_trace_process = Time.get_ticks_usec()
	if game.playground:
		# The Area clock stays at zero. Measure only uninterrupted fight frames.
		var age: float = game.playground.age
		if get_tree().paused or age < profile_from:
			previous = 0
			return
		var stamp := Time.get_ticks_usec()
		if previous:
			var ms := (stamp - previous) / 1000.0
			_sample_profile(ms)
			_record_worst(ms, age)
		previous = stamp
		return
	var d: RoundDirector = game.director
	if quick_hands and d.elapsed >= _review_at and not game.picker.visible and not get_tree().paused and d.elapsed < limit - 1.0:
		if game.hands == 0:
			_review_pick("start")
		if game.banked == 0:
			game.level_up()
		game.next_hand = 0.0
		game.choice_after = 0.0
		_review_at = INF
	if walked_on:
		walked_for += delta
		if walked_for >= 3.0:
			var at: Vector3 = game._rat.global_position
			print("WALK_ON_PROBE area=%s step=%d rats=%d lead_blocked=%s bones=%d elapsed=%.1f" % [
				game.area_id, game.area_step, game._colony.sim.rat_count(),
				str(game._colony.nav.is_blocked_xy(at.x, at.z)), Run.bones, d.elapsed])
			finish()
		return
	if first_follower < 0.0 and game._colony.sim.rat_count() > 0:
		first_follower = d.elapsed
	if game.hands > hand_times.size():
		hand_times.append(snappedf(d.elapsed, 0.1))
	for at: float in grants_at.keys():
		if d.elapsed >= at:
			for id in grants_at[at]:
				game._chosen(id)
			grants_at.erase(at)
	if church_film:
		church_film.frame(self, game)
	if game.church.page.won:
		if church_film and game.church.page.age < 2.3:
			return
		game.church.page._choose("--church-walk-on" in OS.get_cmdline_user_args() and game.church.page.can_walk_on)
		return
	if not hunt.gallery.is_empty() and d.elapsed > 2.0:
		preload("res://scripts/modes/endless/bosses/gallery.gd").new().start(game, hunt, hunt.gallery)
		set_process(false)
		return
	if not hunt.names.is_empty() and not game.picker.visible:
		hunt.tick(self)
		if hunt.done and d.elapsed >= hunt.next:
			finish()
			return
	if portrait and not portrait_taken and d.elapsed >= 4 and not game.picker.visible and _portrait_pose(d.elapsed):
		portrait_taken = true
		_take_portrait()
	_film(d.elapsed)
	if rats.size():
		var sim: ColonySim = game._colony.sim
		var want := int(rats[clampi(int((d.elapsed - game.awakened_at) / 8.0), 0, rats.size() - 1)])
		for i in mini(40, want - sim.rat_count()):
			game._colony.spawn_adult_at(game._rat.position + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)))
		var excess := sim.rat_count() - want - 4
		if excess > 0:
			for id in sim.rat_ids().slice(0, excess):
				sim.kill_rat(id)
	_stage_rite(d)
	if forsworn_start and game.get("hanged") != null:
		if forsworn_step == 0:
			forsworn_step = 1
			_put_by_tree(6.5, false)
		elif forsworn_step == 1 and d.elapsed >= 1.5 and not game.dirty and game._colony.nav.bounds.grow(-3.0).has_point(Vector2(game.hanged.middle.x - 2.0, game.hanged.middle.z)):
			forsworn_step = 2
			_put_by_tree(2.0, true)
	if church_start >= 0:
		_stock(church_start, 0.5)
		print("CHURCH_START colony=", game._colony.adult_count + game._colony.pup_count, " health=", game._rat.health)
		church_start = -1
	if church_retreat:
		church_retreat.arrivals(game, church_queue)
	elif church_queue.size() and (game.church.going.is_empty() or game.church.going[-1].clock > 5.0) and game.church.active.is_empty() and not game.picker.visible and not game.church.page.visible:
		game.church.spawn(church_queue.pop_front())
	# With --church-walk-on the film goes on through the win page and whatever Walk on brings.
	if church_film and not church_walk_on and not d.has_ended() and church_queue.is_empty() and game.church.active.is_empty() and not game.church.going.is_empty():
		var last: Node = game.church.going[-1]
		if last.clock > 5.2 and last.get_script() != game.church.KINDS.archangel:
			finish()
			return
	if sealed_end_probe != "" and not church_film and not church_walk_on and not d.has_ended() and church_queue.is_empty() and game.church.active.is_empty():
		var end_rec: Dictionary = game.church.get_meta(StringName(sealed_end_probe), {})
		if float(end_rec.get("fell", -1.0)) >= 0.0 and (game.church.going.is_empty() or game.church.going[-1].clock >= 3.5):
			finish()
			return
	if tab_at >= 0.0 and d.elapsed >= tab_at:
		tab_at = -1.0
		var tab := InputEventKey.new()
		tab.keycode = KEY_TAB
		tab.physical_keycode = KEY_TAB
		tab.pressed = true
		Input.parse_input_event(tab)
		print("PAGE_TAB t=%.1f" % d.elapsed)
	if move_id != "":
		_move_driver(d.elapsed)
	if flash_film > 0 and d.elapsed >= flash_next and not game.picker.visible:
		_flash_film(d.elapsed)
	if bite_frames > 0:
		bite_frames -= 1
		_expose("%s_f%02d" % [bite_tag, 14 - bite_frames])
	elif bite_film > 0 and d.elapsed >= bite_next and not game.picker.visible:
		_bite_film(d.elapsed)
	if page_fault == "":
		page_fault = game.page_fault()
		if page_fault != "":
			print("PAGE_FAULT t=%.1f %s" % [d.elapsed, page_fault])
	if film_every > 0.0 and d.elapsed >= film_next:
		film_next = maxf(d.elapsed, film_next + film_every)
		_expose("t%06.2f" % d.elapsed, true)
	for titan: Node in game.effects.arms.forms.values():
		if hold_stage < 0:
			break
		titan.kills = 0 if hold_stage == 0 else int(titan.STAGES[hold_stage - 1]) + 1
		titan.stage = hold_stage
	if d.has_ended():
		if capture_mode and choice_wait > 8.0:
			shot("results")
		if church_film and not church_film.end_exposed:
			return
		if not capture_mode or choice_wait > 8.5:
			finish()
		choice_wait += delta
		return
	if game.church.page.modal or game.awakening.playing() or game.announce.playing():
		previous = 0
		return
	if straight_walk and d.elapsed < 1.0:
		return
	if full_crowd and not get_tree().paused:
		_fill_street()
	var now := Time.get_ticks_usec()
	if game.picker.visible:
		previous = 0
		choice_wait += delta
		if captures.has("hand_pending") and not game.picker.closing:
			if choice_wait > 1.4:
				if not captures.has("exposing"):
					captures["exposing"] = true
					await _expose("hand_" + game.picker.offers[0].id)
					captures.erase("exposing")
					captures.erase("hand_pending")
					if game.picker.offers[0].id == game.sources.FORK:
						game.picker.crow_branch = "burst"
					game.picker.select(game.picker.offers[0].id)
			return
		var action: String = game.rites.prizes.source if game.rites.prizes.active() else game.rites.asking
		if tableau and (action != "" or game.current_offer == "Exterminator") and choice_wait >= 0.75 and not game.picker.closing:
			var moment: String = "hand_" + (action if action != "" else game.current_offer)
			if not captures.has(moment):
				captures[moment] = true
				_expose(moment)
		if tableau and game.picker.closing and game.picker._out > 0.15 and action in ["give", "burn"]:
			var moment: String = "commit_" + action
			if not captures.has(moment):
				captures[moment] = true
				_expose(moment)
		if choice_wait < (1.0 if tableau else 3.0 if capture_mode and game.hand_picks > 1 else 0.32) or game.picker.closing:
			return
		if game.hand_picks > 1:
			shot("picker_hand_%d" % game.picker.picks)
		shot("picker_normal" if game.current_offer.begins_with("Blight") else "picker_rare")
		var hand: Array = game.picker.offers
		var pick := ""
		var best := -2147483648
		for card in hand:
			if card.id in game.picker._terms.get("unavailable", []):
				continue
			var score := _pick_score(card)
			if score > best:
				best = score
				pick = card.id
		if action in ["give", "burn"]:
			game.picker.select(_rite_pick(hand, action))
			return
		var threshold := 5 if PRIORITIES.has(build) else redraw_below()
		var wants_redraw := threshold > 0 and best < threshold
		if build == "scattered":
			wants_redraw = not hand.is_empty() and hand.all(func(card): return game.stacks.has(card.id))
		if wants_redraw and not game.rites.prizes.active() and game.rerolls > 0 and not game.picker.reroll.disabled:
			game._reroll()
			spent_rerolls += 1
			choice_wait = 0.0
			return
		if pick == game.sources.FORK:
			game.picker.crow_branch = "burst"
		game.picker.select("" if best < 0 and not plan.is_empty() and not game.picker.skip.disabled else pick)
		return
	choice_wait = 0
	_press_rage()
	if previous and d.elapsed > measure_from and (perf_crowd == 0 or game.crowd.count() >= perf_crowd):
		var frame_ms := (now - previous) / 1000.0
		var living: int = game.crowd.people.size()
		measured_people += living
		measured_peak = maxi(measured_peak, living)
		frames.append(frame_ms)
		if d.elapsed >= profile_from:
			_sample_profile(frame_ms)
		if perf_crowd > 0 and d.elapsed >= next_crowd_sample:
			next_crowd_sample = d.elapsed + 1.0
			var on_screen := 0
			for person: Node3D in game.crowd.people:
				on_screen += int(game.crowd.in_sight(person.position))
			visible_crowd.append(on_screen)
			render_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
		if gpu_view.is_valid() and profile_from == INF:
			var gpu_ms := RenderingServer.viewport_get_measured_render_time_gpu(gpu_view)
			if gpu_ms > 0:
				gpu_frames.append(gpu_ms)
		total_ms += frame_ms
		minute_frames += 1
		minute_ms += frame_ms
		if straight_walk and frame_ms > 33:
			print("Walk frame %.2f ms at %.2f s, %d m, Colony %d" % [frame_ms, d.elapsed, roundi(game.distance), game._colony.adult_count + game._colony.pup_count])
		if frame_ms > 60.0:
			slow.append([snappedf(d.elapsed, 0.1), roundi(frame_ms), game.stream_us, game.reinforcement_us, game.effects.arms.last_us, game.crowd.last_us,
				roundi(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0), roundi(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)])
		_record_worst(frame_ms, d.elapsed)
	previous = now
	_town_sum += Vector3(game.crowd.count(), game.crowd.hostiles, 1.0)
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
		if OS.get_cmdline_user_args().has("--policy=follow") and sample_colony.size() in [1, 3, 6, 10, 15]:
			print("STREET_BUILD ", JSON.stringify([sample_colony.size(), game._colony.adult_count, game._colony.pup_count, game.level, game.stacks, game._rat.swallowed, game._rat.bulk]))
		sample_kills.append(d.dead_count)
		# The town each minute, for the director against --old-clocks: the
		# Crowd and its hostiles (means over the minute), and what came.
		town_by_minute.append([roundi(_town_sum.x / maxf(1.0, _town_sum.z)), roundi(_town_sum.y / maxf(1.0, _town_sum.z)),
			game.crowd.heads, game.rites.roster.promoted, game.crowd.volleys.archers.mustered, game.crowd.left_count,
			snappedf(d.vigilance, 0.01), roundi(game.vigil.earned) if game.vigil else 0,
			roundi(game.vigil.bank) if game.vigil else 0, 0,
			int(game.finds.summary()["dropped"]) if game.finds else 0])
		_town_sum = Vector3.ZERO
		breed_by_minute.append(Array(game.effects.breeds.counts()))
		fps_by_minute.append(snappedf(minute_frames * 1000.0 / maxf(1.0, minute_ms), 0.1))
		minute_frames = 0
		minute_ms = 0.0
		print("minute ", sample_colony.size(), " distance ", roundi(game.distance), " health ", game._rat.health, " levels ", game.level_times)
		if sample_colony.size() in [1, 5, 10, 15]:
			shot("minute_%d" % sample_colony.size())
	if draft_runs and d.elapsed > 0.5:
		get_tree().paused = true
		preload("res://scripts/modes/endless/draft_sim.gd").new().play(game, self, draft_runs)
		if run_count > 1:
			Engine.set_meta("draft_sim_done", true)
			set_process(false)
			get_tree().paused = false
			get_tree().reload_current_scene.call_deferred()
		else:
			get_tree().quit()
		return
	if until_awake and not game.forms.is_empty() and d.elapsed > game.awakened_at + 2.0:
		finish()
		return
	if d.elapsed >= limit + (0.3 if capture_mode else 0.0):
		if capture_mode:
			game._rat.god_mode = false
			game._rat.hit(10000)
		else:
			finish()
		return
	if tableau and rite_spec.size() and rite_spec[0] != "signs":
		for action in ["move_right", "move_left", "move_up", "move_down", "surge"]:
			Input.action_release(action)
		return
	if hunt.watching(game) or game._rat.bot_mode:
		return
	if street_laps:
		preload("res://scripts/modes/endless/bosses/raid_probe.gd").street_lap(self, d.elapsed)
		return
	if d.elapsed >= sample_at:
		if from.distance_to(game._rat.position) < 2:
			detour = d.elapsed + 2.2
			steer = Vector3.RIGHT.rotated(Vector3.UP, game.dice.randf() * TAU)
		from = game._rat.position
		sample_at += 2.5
	if church_rats > 0:
		_stock(church_rats, 3.0)
	if d.elapsed < next_input:
		return
	next_input = d.elapsed + (0.1 if church_bot else 0.2)
	var p: Vector3 = game._rat.position
	var dir := Vector3.RIGHT.rotated(Vector3.UP, 0.7 * sin(d.elapsed / 7))
	var aim := _aim(p)
	if _waits_at(p) and near_site.kind == "altar":
		Input.action_press("door")
	else:
		Input.action_release("door")
	if aim.is_finite():
		var offset: Vector3 = aim - p
		if destination != aim:
			destination = aim
			var cell: Vector2i = game.coordinate_at(p)
			waypoint = Vector3(cell.x, 0, cell.y) * 28
		if p.distance_to(waypoint) < 1.5:
			var rest := destination - waypoint
			if absf(rest.x) > absf(rest.z):
				waypoint.x += clampf(rest.x, -28, 28)
			else:
				waypoint.z += clampf(rest.z, -28, 28)
		dir = (waypoint - p).normalized()
		if _close_to(p, aim):
			dir = (aim - p).normalized()
		if _waits_at(p):
			dir = Vector3.ZERO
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
	if course.size():
		dir = Vector3.FORWARD.rotated(Vector3.UP, -deg_to_rad(course[int((d.elapsed - maxf(0.0, game.awakened_at)) / 3.0) % course.size()]))
		nearby = false
	if church_bot and not game.church.active.is_empty():
		var foe: Node = game.church.active.values()[0]
		var to: Vector3 = (foe.raid.bait() if foe.raid.active else foe.bait()) - p
		to.y = 0.0
		dir = to.normalized() if to.length() > 0.7 else Vector3.ZERO
		# While it leads its Colony out of something told it holds back the surge.
		nearby = to.length() < 7.0 and not ("dodging" in foe and foe.dodging)
	if church_bot and game.church.active.is_empty() and not game.church.going.is_empty() and game.church.going[-1].clock < 7.5:
		dir = Vector3.ZERO
		nearby = false
	if read_telegraphs:
		for zone: DangerZone in get_tree().get_nodes_in_group(DangerZone.GROUP):
			var horizon := clampf(zone.danger_time_left, 0.2, 0.85)
			if zone.danger_contains(p) or zone.danger_contains(p + dir * game._rat.max_speed * horizon):
				var away := p - zone.danger_center
				dir = away.normalized() if away.length_squared() > 0.04 else Vector3.FORWARD
				break
	if church_retreat:
		dir = church_retreat.direction(game, p)
		nearby = false
	if nearby or (surge_at >= 0.0 and d.elapsed >= surge_at and d.elapsed < surge_at + 0.5):
		Input.action_press("surge")
	else:
		Input.action_release("surge")
	for pair in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
		if pair[1] > 0.05:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])

## --forsworn-start: the Lead Rat, and its Colony with it, `r` metres from the
## Hanged King's trunk, on the side away from the great bough.
func _put_by_tree(r: float, resolve: bool) -> void:
	var middle: Vector3 = game.hanged.middle
	# The first time the field standing may not reach the tree yet: resolving through
	# it would hold the Colony at its edge.
	var free := Vector2(middle.x - r, middle.z)
	if resolve:
		free = game._colony.nav.resolve_xy(free)
	var at := Vector3(free.x, game._rat.global_position.y, free.y)
	game._rat.global_position = at
	game._rat.velocity = Vector3.ZERO
	var sim: ColonySim = game._colony.sim
	for id: int in sim.rat_ids():
		var off := Vector3(randf_range(-1.5, 1.5), 0.0, randf_range(-1.5, 1.5))
		var p := Vector2(at.x + off.x, at.z + off.z)
		if resolve:
			p = game._colony.nav.resolve_xy(p)
		sim.set_rat_position(id, Vector3(p.x, sim.rat_position(id).y, p.y))
	print("FORSWORN_START t=%.1f lead=(%.1f, %.1f) trunk=(%.1f, %.1f)" % [game.director.elapsed, at.x, at.z, middle.x, middle.z])


## Use the same single notification as the initial Colony. A synthetic refill
## must not charge the measured frame for hundreds of HUD changes.
func _stock(total: int, spread: float) -> void:
	var colony: Colony = game._colony
	var missing := mini(total, colony.follower_cap) - colony.sim.rat_count()
	if missing <= 0:
		return
	colony._sync_params()
	for i in missing:
		var offset := Vector3(randf_range(-spread, spread), 0, randf_range(-spread, spread))
		if colony.sim.add_rat(false, game._rat.position + offset) < 0:
			break
	colony._emit_counts_changed()

func _portrait_pose(elapsed: float) -> bool:
	if elapsed >= 12:
		return true
	var arms: Node = game.effects.arms
	if game.forms.has("clock"):
		return arms.forms.clock.hour < arms.forms.clock.DIAL or elapsed >= 9.0
	return true

## --rites=kind[:family[:seconds[:step]]] puts one in the way and photographs the
## Lead Rat coming to it.
func _stage_rite(d: RoundDirector) -> void:
	if rite_spec.is_empty():
		return
	var rites: Node3D = game.rites
	if tableau and tableau_wait < 4.0:
		rites.paused = rite_spec[0] != "signs"
		tableau_wait += get_process_delta_time()
		return
	if rite_site == null and rite_who == null and d.elapsed > 1.0:
		if rite_spec[0] == "elite" and not game.crowd.people.any(func(p): return p.band.host == null and not p.held):
			return
		rites.paused = rite_spec[0] != "signs"
		if tableau:
			game.next_hand = INF
			game.quiet_until = 0.0
		game.effects.apply({"adults_now": 34})
		for id in ["gnaw", "long_teeth", "skin", "swift", "bubo"]:
			game._chosen(id)
		if rite_spec[0] == "elite":
			for p in game.crowd.people:
				if p.band.host == null and not p.held and game.perks.has(rite_spec[1]):
					if tableau:
						p.position = game._rat.position + Vector3(6, 0, -2)
					rite_who = rites.wear(p, game.perks[rite_spec[1]])
					break
		elif rite_spec[0] == "boss":
			var boss: Node3D = game.call_hunter(rite_hunter) if rite_hunter != "" else game._spawner.spawn_exterminator()
			boss.position = game._rat.position + Vector3(7, 0, -2)
			if rite_hunter != "":
				boss.set("turns_to_barrage", 0)    # his first blow in reach is his barrage
				_rite_pin = game._rat.position
			for t: RefCounted in rites.trophies:
				if t.of_boss and t.boss == boss:
					rite_who = t
					break
		elif rite_spec[0] != "signs":
			rite_site = rites.reserve(rite_spec[0], Vector3.RIGHT)
			if rite_site.family != "" and rite_spec.size() > 1 and rite_spec[1] != "":
				rite_site.family = rite_spec[1]
				if rite_site.sign_:
					rite_site.sign_.texture = rites.Sign.print_of(rite_spec[0], rite_spec[1], rites.Sign.emblem_of(rite_spec[1]))
					rite_site.sign_.material_override.set_shader_parameter("board", rite_site.sign_.texture)
			game._rat.position = rite_site.at + Vector3(-26, 0, 4.6)
			for id in game._colony.sim.rat_ids():
				game._colony.sim.set_rat_position(id, game._rat.position + Vector3(randf() - 0.5, 0, randf() - 0.5) * 3.0)
		rite_from = d.elapsed + (0.5 if rite_spec[0] in ["elite", "boss", "signs"] else 5.0)
		rite_next = rite_from
		if rite_site == null and rite_who == null:
			rite_site = RefCounted.new()
	if _rite_pin.is_finite():
		game._rat.position = _rite_pin
	if tableau and rite_next > 0.0:
		_tableau(d.elapsed - rite_from)
	if rite_next > 0.0 and d.elapsed >= rite_next:
		rite_next += float(rite_spec[3]) if rite_spec.size() > 3 else 0.8
		_expose("%s%05.1f" % ["_".join(PackedStringArray(rite_spec.slice(0, 2))), d.elapsed - rite_from])
		if d.elapsed > rite_from + (float(rite_spec[2]) if rite_spec.size() > 2 else 16.0):
			_next_run()

## For the film, stand where the rite can be seen. Kills go through the same
## Infection and payout as a Bite. No production timer or price is shortened.
func _tableau(t: float) -> void:
	var kind: String = rite_spec[0]
	if kind in ["boss", "elite"]:
		if not rite_who:
			return
		if kind == "boss" and t > 3.8 and rite_who.state == "worn" and is_instance_valid(rite_who.boss):
			rite_who.boss.get_node("Infection").catch_plague(0.0, 100000.0)
		if kind == "elite" and t > 2.8 and rite_who.state == "worn":
			rite_who.person.infection.catch_plague(0.0, 100000.0)
		var state: String = rite_who.state
		if state in ["falls", "lies", "taken"] and (state != "falls" or rite_who.drop >= 0.3):
			var moment := kind + "_" + state
			if not captures.has(moment):
				captures[moment] = true
				_expose(moment)
		if kind == "elite" and state == "lies" and t > 4.8:
			game._rat.position = rite_who.at + Vector3(1.0, 0, 0.3)
		return
	if kind == "signs" or not rite_site or not game.chunks.has(rite_site.cell):
		return
	if not captures.has("arrived"):
		captures.arrived = true
		rite_from = game.director.elapsed
		rite_next = rite_from + 0.3
		var place: Vector3 = rite_site.at + (Vector3(1.0, 0, 2.8) if kind == "altar" else Vector3(1.8, 0, 8.0) if kind == "bonfire" else Vector3(2.0, 0, 6.0))
		game._rat.position = place
		var i := 0
		for id in game._colony.sim.rat_ids():
			var off := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * (3.0 + 0.7 * sqrt(float(i)))
			game._colony.sim.set_rat_position(id, place + off)
			i += 1
		get_viewport().get_camera_3d().snap()
	if kind == "bonfire" and not captures.has("carried"):
		for body: Dictionary in game.rites._thrown:
			if body.site == rite_site and body.t > 0.22 and body.t < 0.48:
				captures.carried = true
				_expose("bonfire_carried")
				break
	if kind == "bonfire" and t > 0.0 and rite_site.state == "stands" and rite_site.thrown < floori(t * 4.0):
		var victim: Node3D
		for p in game.crowd.people:
			if p.band.host != null or p.held or not p.is_in_group("townsfolk"):
				continue
			if not victim or p.position.distance_squared_to(rite_site.at) < victim.position.distance_squared_to(rite_site.at):
				victim = p
		if victim:
			if victim.position.distance_to(rite_site.at) > game.rites.PYRE_REACH:
				var k: int = rite_site.thrown
				victim.position = rite_site.at + Vector3((-1 if k % 3 else 1) * (4.0 + k % 4), 0, (k * 7 % 9) * 0.65 - 2.0)
			victim.get_node("Infection").catch_plague(0.0, 100000.0)
	if kind == "landmark" and rite_site.sent and t > 2.0:
		for p in game.crowd.people.duplicate():
			if p.band == rite_site.band:
				p.infection.catch_plague(0.0, 100000.0)

## Stress course only. Populate the current bands up to their normal live cap
## even when an awakened weapon kills faster than the gates admit new people.
func _fill_street(floor_count := 0) -> void:
	var crowd: Node = game.crowd
	var missing: int = mini(24, (floor_count if floor_count > 0 else crowd.CAP) - crowd.people.size())
	if missing <= 0 or crowd.bands.is_empty():
		return
	var band = crowd.bands[crowd.dice.randi() % crowd.bands.size()]
	# Cordon slots, site keepers and other posts belong to their host.
	# A stress replacement there would outlive the formation that releases it.
	if band.host != null or band.kind in ["retinue", "elite"]:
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
	if not film_hands.is_empty() and elapsed > 7 and not game.picker.visible and not game.awakening.playing():
		var hand := []
		for id in film_hands.pop_front():
			hand.append(game.perks[id])
		captures["hand_pending"] = true
		choice_wait = 0.0
		game.picker.present(hand, game.stacks, "Blight", game.rerolls, game.skips, game.recipes, game.perks)
	if film_press and elapsed > 2.0 and not game.picker.visible:
		for r: Dictionary in game.effects.arms.press.ranks:
			if r.t <= 0.02 or r.wait > 0.0:
				continue
			var pose := "bite" if r.t > 0.6 else ("rush" if r.t > 0.40 else "form")
			var id := "%s_%s" % ["crush" if r.shoves else "press", pose]
			if not captures.has(id):
				captures[id] = true
				_expose(id)
	if film_house and not captures.has("battered") and game.effects.arms.houses.battered > 0:
		captures["battered"] = true
		_expose("battered_" + "_".join(game.forms))
	if film_tide and game.forms.has("tide"):
		var tide = game.effects.arms.forms.tide.god
		var giants = game.effects.arms.giants
		if OS.get_cmdline_user_args().has("--film-king") and not giants.king:
			game.grant_perk("manifest_rat_king")
		if tide and tide.rearing() and tide.page and tide.page.visible:
			var c: Dictionary = tide.crests[0]
			var slot := clampi(int((elapsed - game.awakened_at) / 8.0), 0, maxi(0, rats.size() - 1))
			var age: float = elapsed - game.awakened_at - 8.0 * slot
			var phase: String = c.phase
			var action := ""
			if tide.thrown and phase == "roll" and c.t > 0.22:
				action = "surge_throw"
			elif tide.thrown and phase == "break" and c.flat > 0.7:
				action = "surge_landing"
			elif tide.crests.size() == 3 and tide.crests[2].up > 0.7 and c.m > 0.7:
				action = "following_crests"
			elif phase == "back" and c.m < 0.4 and c.m > 0.2:
				action = "run_home"
			if action != "" and not captures.has(action):
				captures[action] = true
				_expose(action)
			if age > 1.8 and ((phase == "roll" and c.t > 0.15) or (phase == "break" and c.flat > 0.5)):
				var id := "n%04d_%s" % [int(rats[slot]) if rats.size() else 0, phase]
				if not captures.has(id):
					captures[id] = true
					print("TIDE_FILM ", id, " count=", game._colony.sim.rat_count(), " width=", tide.width, " height=", tide.height, " reach=", tide.reach, " thrown=", tide.thrown, " king=", giants.king, " king_offset=", giants.king_at.distance_to(game._rat.position))
					_expose(id)
	if not film_house and game.awakening.playing() and (film.size() or film_awake.size()):
		while plate_shots.size() and game.awakening._t >= plate_shots[0]:
			_expose("p%05.2f" % plate_shots.pop_front())
	while film.size() and elapsed >= film[0]:
		_expose("t%05.1f" % film.pop_front(), true)
	if game.awakened_at >= 0.0:
		while film_awake.size() and elapsed >= game.awakened_at + film_awake[0]:
			_expose("a%05.1f" % film_awake.pop_front())

## --move-every: uses the move whenever it is ready and that long has passed, and
## with --move-film keeps two drawings of each use.
func _move_driver(elapsed: float) -> void:
	var m: RefCounted = game._rat.movement
	if not move_frames.is_empty() and elapsed >= float(move_frames[0][0]):
		var shot_at: Array = move_frames.pop_front()
		_expose("move_%s_%d_%s" % [move_id, move_uses, shot_at[1]])
	if move_every <= 0.0 or elapsed < move_next or game.picker.visible:
		return
	var aim: Vector3 = game._colony.heading
	if m.activate(aim):
		move_uses += 1
		move_next = elapsed + move_every
		print("MOVE_USED %s t=%.1f" % [move_id, elapsed])
		if move_film:
			move_frames.clear()
			for k: int in [2, 5]:
				move_frames.append([elapsed + k / 12.0, "d%d" % k])


func _flash_film(elapsed: float) -> void:
	var who := ""
	var now := Time.get_ticks_msec()
	for f: RefCounted in game.crowd.elite_art.living:
		if f.white:
			who = "elite"
	for h: Node in get_tree().get_nodes_in_group("exterminator"):
		var figure: Node = h.get("figure")
		if who == "" and figure and figure.get("_white"):
			who = "boss"
	for p: Node3D in game.crowd._flashed:
		if who == "" and p.infection.flashing(now) and game.crowd.in_sight(p.position):
			who = "townsfolk"
	for c: Node3D in game.prey.creatures:
		if who == "" and c.infection.flashing(now) and game.crowd.in_sight(c.position):
			who = "prey_" + str(c.kind)
	if who != "":
		flash_film -= 1
		flash_next = elapsed + 1.5
		print("FLASH_FILM %s t=%.1f" % [who, elapsed])
		_expose("flash_%s_t%05.1f" % [who, elapsed])


func _bite_film(elapsed: float) -> void:
	var rat: Node3D = game._rat
	if rat.is_dead or game.figure == null:
		return
	var face: Vector3 = game.figure.head.global_position - rat.global_position
	face.y = 0.0
	if face.length_squared() < 0.0001:
		face = Vector3.FORWARD
	var hard := 1.35 if bite_film % 2 == 0 else 1.0
	bite_film -= 1
	bite_next = elapsed + 3.0
	bite_tag = "bite_s%.2f_t%05.1f" % [hard, elapsed]
	bite_frames = 14
	print("BITE_FILM s=%.2f t=%.1f" % [hard, elapsed])
	rat.trigger_violent_bite(rat.global_position + face.normalized() * 0.8, face, hard)


func _expose(id: String, measure := false) -> void:
	if OS.get_cmdline_user_args().has("--film-looks"):
		# The awakening plate's quick shots would overlap: the looks film only what was asked.
		if not id.begins_with("p"):
			_expose_looks(id)
		return
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	previous = 0
	var path := OS.get_environment("PLAAG_TEST_ROOT").path_join(id + ".jpg")
	picture.save_jpg(path, 0.88)
	if measure:
		print("PAGE_COLOUR %s drain=%.2f fault=%s %s" % [id, game.ink_drain, game.page_fault(), _street_colours(picture)])


## Dev: --film-looks takes each exposure once in every look (look.gd), the Round held
## still meanwhile, so the four prints are of one moment: look_<look>_<id>.jpg.
func _expose_looks(id: String) -> void:
	var was: int = LOOK.current
	get_tree().paused = true
	for index in LOOK.NAMES.size():
		LOOK.choose(index)
		for i in 3:
			await RenderingServer.frame_post_draw
		var picture := get_viewport().get_texture().get_image()
		picture.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("look_%s_%s.jpg" % [LOOK.NAMES[index], id]), 0.85)
	LOOK.choose(was)
	get_tree().paused = false


## How much of the street (the HUD's margins left out) is printed in colours the
## four inks do not have: grass green, water blue, wood brown. The drained page
## leaves next to none; a street seen without its page is full of them.
static func _street_colours(picture: Image) -> String:
	var size := picture.get_size()
	var counts := [0, 0, 0]
	var total := 0
	for y in range(int(size.y * 0.14), int(size.y * 0.86), 6):
		for x in range(int(size.x * 0.12), int(size.x * 0.88), 6):
			var c := picture.get_pixel(x, y)
			total += 1
			if c.g > c.r + 0.12 and c.g > c.b + 0.08:
				counts[0] += 1
			elif c.b > c.r + 0.15 and c.b > c.g + 0.05:
				counts[1] += 1
			elif c.r > c.g + 0.08 and c.g > c.b + 0.06:
				counts[2] += 1
	var share := func(n: int) -> float: return 100.0 * n / maxf(1.0, total)
	return "green=%.1f%% blue=%.1f%% brown=%.1f%%" % [share.call(counts[0]), share.call(counts[1]), share.call(counts[2])]

func _take_portrait() -> void:
	await RenderingServer.frame_post_draw
	var filename := OS.get_environment("PLAAG_TEST_ROOT").path_join("street.png")
	get_viewport().get_texture().get_image().save_png(filename)

func finish() -> void:
	set_process(false)
	if street_laps and has_meta("lap_start"):
		preload("res://scripts/modes/endless/bosses/raid_probe.gd").finish_street_lap(self)
	_report_profile()
	frames.sort()
	visible_crowd.sort()
	render_gpu.sort()
	gpu_frames.sort()
	var over := 0
	for ms in frames:
		if ms > 33:
			over += 1
	var evolutions := PackedStringArray()
	for held in game.stacks:
		var perk: PerkDef = game.perks[held]
		if game.sources.upgrades.has(held):
			evolutions.append(perk.title)
	var vigil: Dictionary = game.vigil.summary()
	var sample := {
		"area": game.area_id, "area_step": game.area_step,
		"lead_health": game._rat.health, "church": game.church.log, "archangel": game.church.get_meta(&"archangel", {}), "reliquary_end": game.church.get_meta(&"reliquary_end", {}), "bell_end": game.church.get_meta(&"bell_end", {}), "still_fighting": game.church.active.keys(), "church_us": game.church.peak_us, "archangel_announced_at": snappedf(game.church.archangel_announced_at, 0.1),
		"evolutions": evolutions,
		"wyrm_held": game.effects.arms.wyrm.held, "rider_swallowed": game.effects.arms.rider.jaw.swallowed,
		"forms": game.forms, "growth": game.effects.arms.growth(), "patrons": game.patrons,
		"wrath": game.wrath, "temptations": game.temptations, "awakened_at": game.awakened_at,
		"battered": game.effects.arms.houses.battered, "felled": game.effects.arms.houses.felled,
		"peak_jobs": game.effects.arms.peak_jobs, "peak_flights": game.effects.arms.peak_flights,
		"peak_hits": game.effects.arms.peak_hits, "peak_tests": game.effects.arms.peak_tests,
		"peak_us": game.effects.arms.peak_us, "peak_depth": game.effects.arms.peak_depth,
		"proc_hits": game.effects.arms.proc_hits, "dropped": game.effects.arms.dropped,
		"giants": game.effects.arms.giants.beasts.size(), "giant_mass": game.effects.arms.giants.mass, "rat_king": game.effects.arms.giants.king,
		"longest_chain": game.chain.longest, "chain_tier": game.chain.best_tier, "fury": game.effects.arms.fury,
		"cumulative_kills_by_minute": sample_kills, "town_by_minute": town_by_minute,
		"peak_kills_second": peak_second, "peak_kills_5s": peak_five / 5.0,
		"crowd_peak": game.crowd.peak, "bodies": game.crowd.figures.total_bodies if game.crowd.figures else 0, "flung": game.crowd._flung.size(), "crowd_bands": game.crowd.arrivals, "crowd_us": game.crowd.peak_us, "crowd_mean_us": game.crowd.total_us / maxi(1, game.crowd.ticks),
		"weapons_mean_us": game.effects.arms.total_us / maxi(1, game.effects.arms.ticks),
		"fps_by_minute": fps_by_minute,
		"build": build, "policy": policy, "awoke": awoke, "lean": {"liked": game.lean.liked, "spared": game.lean.spared, "pulled": game.lean.pulled},
		"swallowed_mass": game._rat.swallowed, "girth": game._rat.girth, "bulk": game._rat.bulk, "max_health": game._rat.max_health, "major_meal": game._rat.gorging() and game._rat.major_meal, "violent_bites": game._rat.violent_bites, "gluttony": [game.effects.arms.glutton.eaten, game.effects.arms.glutton.people, game.effects.arms.glutton.moves] if game.effects.arms.glutton else [],
		"crow": [game.effects.arms.murder.dives, game.effects.arms.murder.blinds, game.effects.arms.murder.roof_jumps, game.effects.arms.murder.corpses_eaten, snappedf(game.effects.arms.murder.blight_gained, 0.1)] if game.effects.arms.murder else [],
		"crow_dives": [game.effects.arms.forms.great_crow.god.dives, game.effects.arms.forms.great_crow.god.surge_dives, game.effects.arms.forms.great_crow.god.carried_count] if game.forms.has("great_crow") and game.effects.arms.forms.great_crow.god else [],
		"rerolls_used": spent_rerolls,
		"lead_bot": game._rat.bot_mode,
		"preview": preview,
		"censored": not game.director.has_ended(),
		"kills": game.director.dead_count, "limb_kills": limb_deaths,
		"bones": game.director.bones, "bounty": game.director.bounty, "scrap_bones": game.director.scrap_bones, "nest": Run.mode_progress.duplicate(),
		"kills_per_minute": 60.0 * game.director.dead_count / maxf(0.01, game.director.elapsed),
		"colony": game._colony.adult_count + game._colony.pup_count,
		"viewport": str(get_window().size),
		"render_target": str(get_viewport().get_texture().get_size()) if full_crowd else "",
		"seed": game.world_seed,
		"seconds": game.director.elapsed,
		"walk_seconds": game.director.elapsed - 1.0 if straight_walk else 0.0,
		"distance": game.distance,
		"slow": slow.slice(0, 40), "hands": game.hands, "banked": game.banked, "picks_per_hand": game.picks_per_hand(),
		"arsenal_all": game.Arsenal.all_open, "arsenal_open": game.Arsenal.open_count(), "levels": game.level_times,
		"motes": {"dropped": game.motes.dropped_count, "collected": game.motes.collected_count, "by_lead": game.motes.collected_by_lead, "by_colony": game.motes.collected_by_colony, "expired": game.motes.expired_count, "merged": game.motes.merged_count},
		"finds": game.finds.summary(),
		"vigilance": snappedf(game.director.vigilance, 0.01), "year": RoundDirector.year_of(game.director.step),
		"old_clocks": game.director.old_clocks, "credits_earned": vigil.credits_earned, "spent": vigil.spent,
		"anointed": vigil.anointed, "journeymen": vigil.journeymen, "director": vigil,
		"elites": game.rites.roster.promoted,
		"hue_and_cries": game.crowd.pressure.hue_and_cries,
		"rage_fired": game.rage.fired, "rage_seconds": snappedf(game.rage.seconds, 0.1), "rage_peak": snappedf(game.rage.peak, 0.01),
		"rage_fill_seconds": game.rage.fill_times, "rage_kills": game.rage.kills_seen, "rage_bites": game.rage.bites_seen,
		"cordons": game.crowd.pressure.cordons,
		"cordons_broken": game.crowd.pressure.cordons_broken,
		"hostile_kinds": game.crowd.pressure.chosen_hostiles(),
		"harbour_folk": game.crowd.harbour.summary() if game.crowd.harbour != null else {},
		"pits_folk": game.crowd.pits.summary() if game.crowd.pits != null else {},
		"field_folk": game.crowd.fields.summary() if game.crowd.fields != null else {},
		"abbey_folk": game.crowd.abbey.summary() if game.crowd.abbey != null else {},
		"rat_bursts": game.rat_burst.total_bursts,
		"page_fault": page_fault,
		"perks": game.stacks,
		"landmarks": game.fallen.size(), "rites": game.rites.taken,
		"met": game.hunts, "eaten": game.prey.eaten, "joined": game.prey.joined, "prey": game.prey.kinds_eaten,
		"beaten": game.beaten,
		"peak": game.director.peak_colony,
		"death_trace": death_trace, "last_wound": game._rat.wound_cause, "first_follower": first_follower, "hand_times": hand_times, "choices": choice_log,
		"reason": game.director.end_reason,
		"colony_by_minute": sample_colony,
		"frames": frames.size(), "perf_crowd": perf_crowd,
		"rite_art": game.rites.figures != null,
		"visible_crowd_median": visible_crowd[visible_crowd.size() / 2] if visible_crowd.size() else 0,
		"visible_crowd_peak": visible_crowd[-1] if visible_crowd.size() else 0,
		"gpu_median_ms": render_gpu[render_gpu.size() / 2] if render_gpu.size() else 0,
		"measure_from": measure_from, "measured_crowd_mean": float(measured_people) / maxi(1, frames.size()), "measured_crowd_peak": measured_peak,
		"average_fps": frames.size() * 1000.0 / maxf(total_ms, 1),
		"worst_second": worst_second,
		"worst_work": worst_work,
		"gpu_p95_ms": gpu_frames[floori((gpu_frames.size() - 1) * 0.95)] if gpu_frames.size() else 0,
		"median_ms": frames[frames.size() / 2] if frames.size() else 0,
		"max_ms": frames[-1] if frames.size() else 0,
		"over_33": over,
		"p95_ms": frames[floori((frames.size() - 1) * 0.95)] if frames.size() else 0,
		"p99_ms": frames[floori((frames.size() - 1) * 0.99)] if frames.size() else 0,
	}
	sample.merge(game.effects.breeds.sample())
	sample["breed_by_minute"] = breed_by_minute
	if game.church.has_meta(&"inquisitor_end"):
		# Only where he was fought, so the town's and the Harbour's samples read as before.
		sample["inquisitor_end"] = game.church.get_meta(&"inquisitor_end")
	if game.church.has_meta(&"cherub_end"):
		sample["cherub_end"] = game.church.get_meta(&"cherub_end")
	if game.church.has_meta(&"forsworn"):
		sample["forsworn"] = game.church.get_meta(&"forsworn")
	print("ENDLESS_SAMPLE ", JSON.stringify(sample))
	var next := int(get_tree().get_meta("endless_pair_index", 0)) + 1
	if next < pair_runs:
		get_tree().set_meta("endless_pair_index", next)
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().reload_current_scene.call_deferred()
		return
	_next_run()

## The bot presses the Rage key for one tick when the meter is full.
func _press_rage() -> void:
	if _rage_held:
		Input.action_release("rage")
		_rage_held = false
		return
	if not rage_bot or capture_mode or tableau:
		return
	if not game.rage.active and game.rage.level >= 1.0:
		Input.action_press("rage")
		_rage_held = true


## --runs=<n> plays so many in one launch: a seed further on each time, or with
## --policy=both each seed twice. The machine is asked for once.
func _next_run() -> void:
	set_process(false)
	var index := int(Engine.get_meta("probe_run", 0)) + 1
	if index >= run_count:
		get_tree().quit()
		return
	Engine.set_meta("probe_run", index)
	Engine.set_meta("probe_seed", index / 2 if both or compare_rites else index)
	get_tree().paused = false
	Engine.time_scale = 1.0
	for action in ["move_right", "move_left", "move_up", "move_down", "surge", "rage"]:
		Input.action_release(action)
	get_tree().reload_current_scene.call_deferred()
