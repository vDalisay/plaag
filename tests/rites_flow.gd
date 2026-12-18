extends RefCounted
## Scripted controls on the live Round. Shorten downtime between attempts and
## sample loaded town cells. Every traversal runs the production physics steps.
var test: Node
var game: Node
var lead: CharacterBody3D
var move: RefCounted
var dice := RandomNumberGenerator.new()
const LAP_FPS := 144
const LAP_FRAMES := LAP_FPS * 10
var _extras := {} # injected Crowd member -> seed_value of this recruitment


# A frame begins with physics_frame, or process_frame when there's no tick.
# Report the completed frame before any of the new frame's nodes run. A
# threaded frame_post_draw can arrive in either frame's deferred work.
class LapClock extends RefCounted:
	signal completed
	var ticks := 0
	var _frame := Engine.get_process_frames()

	func _init(tree: SceneTree) -> void:
		tree.physics_frame.connect(_begin.bind(true))
		tree.process_frame.connect(_begin.bind(false))

	func _begin(physics: bool) -> void:
		var frame := Engine.get_process_frames()
		if frame == _frame:
			return
		_frame = frame
		# Godot increments the tick counter just before physics_frame.
		ticks = Engine.get_physics_frames() - int(physics)
		completed.emit()


# Read the viewport on its own thread behind the draw. Synchronous getters
# from the lap driver would stall the next tick on the previous render.
class LapRender extends RefCounted:
	var cpu: Array[float] = []
	var gpu: Array[float] = []

	func sample(view: RID) -> void:
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(view))
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))


# One or zero ticks per fixed frame. Take wall timestamps at engine boundaries,
# keeping the native call out of the enclosing callback time. A physics timer
# runs after the first scene-tree flush. Its deferred call lands in the next
# flush, after navigation and immediately before the two physics servers step.
class LapPhases extends Node:
	var tick := 0
	var last_node := 0
	var before_step := 0
	var idle := 0
	var after_process := 0
	var after_deferred := 0
	var draw := 0
	var native := 0
	var rows: Array[Array] = []
	var counted: Array[Dictionary] = [] # PerfCounters of each row's frame

	func _ready() -> void:
		process_physics_priority = 1000000
		process_priority = 1000000
		get_tree().physics_frame.connect(_tick)
		get_tree().process_frame.connect(_idle)
		RenderingServer.frame_pre_draw.connect(_draw_start)

	func _tick() -> void:
		tick = Time.get_ticks_usec()
		get_tree().create_timer(0.0, true, true).timeout.connect(_before_step, CONNECT_DEFERRED)

	func _physics_process(_delta: float) -> void:
		last_node = Time.get_ticks_usec()

	func _before_step() -> void:
		before_step = Time.get_ticks_usec()

	func _idle() -> void:
		idle = Time.get_ticks_usec()

	func _process(_delta: float) -> void:
		after_process = Time.get_ticks_usec()
		# Queue behind work requested by the callbacks, including InkStyle.
		_deferred_end.call_deferred()

	func _deferred_end() -> void:
		after_deferred = Time.get_ticks_usec()

	func _draw_start() -> void:
		draw = Time.get_ticks_usec()

	func record(start: int, ready_at: int, now: int, physics: bool, total: int, costs: Dictionary) -> void:
		var sim := total - native
		native = total
		var callbacks := last_node - tick - sim if physics else 0
		var flush := before_step - last_node if physics else 0
		# Upper bound. Also includes the post-step flush and transition to idle.
		var servers := idle - before_step if physics else 0
		if physics:
			costs.callbacks.append(callbacks * 0.001)
			costs.native.append(sim * 0.001)
			costs.flush.append(flush * 0.001)
			costs.servers.append(servers * 0.001)
		rows.append([now - start, ready_at - start, (tick if physics else idle) - ready_at,
			callbacks, sim, flush, servers, draw - idle, now - draw, physics])
		PerfCounters.add(&"proc_nodes", after_process - idle)
		PerfCounters.add(&"proc_deferred", after_deferred - after_process)
		# Includes nested deferred work, timers, tweens, deletes and server sync.
		PerfCounters.add(&"proc_delete_sync", draw - after_deferred)
		counted.append(PerfCounters.take())

	# Conditional means add up on the very same frames. Percentiles do not.
	func report(lap: int, times: Array[float], costs: Dictionary) -> void:
		var names := ["frame", "driver", "front", "callbacks", "native", "flush", "servers", "process", "draw"]
		for group: String in ["idle", "tick", "p95", "p99"]:
			var sums := PackedInt64Array()
			sums.resize(names.size())
			var count := 0
			var ticks := 0
			var threshold := times[floori((times.size() - 1) * (0.95 if group == "p95" else 0.99))]
			var process := Vector3.ZERO
			for i in rows.size():
				var row := rows[i]
				if group in ["idle", "tick"]:
					if row[-1] != (group == "tick"):
						continue
				elif row[0] / 1000.0 < threshold:
					continue
				count += 1
				ticks += int(row[-1])
				var c := counted[i]
				process += Vector3(c.proc_nodes, c.proc_deferred, c.proc_delete_sync)
				for k in sums.size():
					sums[k] += row[k]
			var line := ""
			for k in sums.size():
				line += " %s=%.3f" % [names[k], sums[k] * 0.001 / maxi(count, 1)]
			process *= 0.001 / maxi(count, 1)
			print("LAP_PROCESS_PHASE lap=%d group=%s frames=%d mean_ms nodes=%.3f deferred=%.3f delete_sync=%.3f" % [
				lap, group, count, process.x, process.y, process.z])
			print("LAP_PHASE lap=%d group=%s frames=%d ticks=%d mean_ms%s" % [lap, group, count, ticks, line])
		var line := ""
		for key in ["crowd", "sim", "targets", "effects", "breeds", "motes", "prey", "residents", "arms", "stream", "bodies"]:
			var total := 0.0
			for value: float in costs[key]:
				total += value
			line += " %s=%.3f" % [key, total / maxi(1, costs[key].size())]
		print("LAP_PHASE lap=%d group=components tick_frame_mean_ms%s" % [lap, line])
		_report_counters(lap, times)
		rows.clear()
		counted.clear()

	# PerfCounters: the mean per frame of every name over all, p95 and p99 frames
	# (frames without it count as zero), then the worst 1 % one by one, slowest first.
	func _report_counters(lap: int, times: Array[float]) -> void:
		var keys := {}
		for c in counted:
			for key in c:
				keys[key] = true
		var names: Array = keys.keys()
		names.sort()
		for group: String in ["all", "p95", "p99"]:
			var threshold := 0.0 if group == "all" else times[floori((times.size() - 1) * (0.95 if group == "p95" else 0.99))]
			var count := 0
			var sums := {}
			for i in rows.size():
				if rows[i][0] / 1000.0 < threshold:
					continue
				count += 1
				for key in counted[i]:
					sums[key] = sums.get(key, 0) + counted[i][key]
			var line := ""
			for key in names:
				line += " %s=%.3f" % [key, sums.get(key, 0) * 0.001 / maxi(count, 1)]
			print("LAP_COUNTERS lap=%d group=%s frames=%d mean_ms_or_k%s" % [lap, group, count, line])
		var peaks := ""
		for key in names:
			var peak := 0
			var frames := 0
			for c in counted:
				if c.has(key):
					frames += 1
					peak = maxi(peak, c[key])
			peaks += " %s=%d/%d" % [key, frames, peak]
		print("LAP_PEAK lap=%d frames/peak_us_or_count%s" % [lap, peaks])
		var order := range(rows.size())
		order.sort_custom(func(a: int, b: int) -> bool: return rows[a][0] > rows[b][0])
		var cutoff := times[floori((times.size() - 1) * 0.99)]
		for rank in order.size():
			var i: int = order[rank]
			var row: Array = rows[i]
			if row[0] / 1000.0 < cutoff:
				break
			var line := ""
			var c: Dictionary = counted[i]
			var ranked: Array = c.keys()
			ranked.sort_custom(func(a: StringName, b: StringName) -> bool: return c[a] > c[b])
			for key in ranked:
				if String(key).ends_with("_count"):
					line += " %s=%d" % [key, c[key]]
				else:
					line += " %s=%.2f" % [key, c[key] * 0.001]
			print("LAP_TOP lap=%d rank=%d index=%d tick=%s frame=%.2f callbacks=%.2f process=%.2f draw=%.2f%s" % [
				lap, rank + 1, i, row[-1], row[0] * 0.001, row[3] * 0.001, row[7] * 0.001, row[8] * 0.001, line])

# Bracket a callback in scene order, before its children run. Keep profiling
# nodes out of production scenes, including the render-only body batches.
class LapTimer extends Node:
	var start: LapTimer
	var us := 0

	func watch(target: Node, physics := true) -> LapTimer:
		start = LapTimer.new()
		target.get_parent().add_child(start)
		target.get_parent().move_child(start, target.get_index())
		target.add_child(self)
		target.move_child(self, 0)
		for timer in [start, self]:
			timer.set_physics_process(physics)
			timer.set_process(not physics)
		return self

	func _physics_process(_delta: float) -> void:
		us = Time.get_ticks_usec() - (start.us if start else 0)

	func _process(_delta: float) -> void:
		us = Time.get_ticks_usec() - (start.us if start else 0)


func exercise(host: Node) -> void:
	test = host
	game = host.scene
	lead = game._rat
	move = game.rites.movement
	dice.seed = 413
	game.next_hand = INF
	game._spawner.set_physics_process(false)
	game._spawner.set_process(false)
	if "--colony-check" in OS.get_cmdline_user_args():
		await colony_check()
		return
	if "--beasts-town" in OS.get_cmdline_user_args():
		await beasts_town()
		return
	if "--beasts-check" in OS.get_cmdline_user_args():
		await beasts()
		return
	if "--wrath-check" in OS.get_cmdline_user_args():
		await wrath()
		return
	if "--trade-check" in OS.get_cmdline_user_args():
		await payment()
		return
	if "--street-laps" in OS.get_cmdline_user_args():
		await street_laps()
		return
	var cam := game.get_viewport().get_camera_3d()
	cam.least_view = 70.0
	cam.snap()
	lead.god_mode = true
	if "--discovery-tour" in OS.get_cmdline_user_args():
		move.offered = true
		await discovery_tour()
		return
	if "--quest-tour" in OS.get_cmdline_user_args():
		move.offered = true
		await quest_tour()
		return
	game.director.elapsed = 89.8
	await frames(24)
	test.check(game.picker.visible and game.current_offer == "Movement" and game.picker.offers.size() == 3, "Three movement leaves at 90 s")
	if not game.picker.visible:
		return
	var offered_at: float = game.director.elapsed
	await test.wait_seconds(0.65)
	await test.capture_frame("movement_offer")
	var choice: String = game.picker.offers[0].id
	game.picker.select(choice)
	await test.wait_seconds(1.0)
	test.check(move.held == choice and game.perks.has("practice_" + choice) and game.perks.has("mastery_" + choice), "Movement pick registers matching practice")
	var later: Array = game.shuffled(func(p: PerkDef): return p.id.begins_with("practice_") or p.id.begins_with("mastery_"))
	test.check(later.size() == 2, "Two held-move Perks eligible in the ordinary dealer")
	game._chosen("practice_" + choice)
	for other: String in move.MOVES:
		if other != choice:
			test.check(not game.perks.has("practice_" + other) and not game.perks.has("mastery_" + other), "No off-move practice in dealer")
	for i in 12:
		game._colony.spawn_adult_at(lead.position)
	await frames(15)
	print("MOVEMENT_HAND at=", snappedf(offered_at, 0.1), " choice=", choice, " practice=", game.stacks.get("practice_" + choice), " camera_m=", snappedf(cam.size, 0.1))
	await bindings()
	await movement_tour()
	if "--with-quests" in OS.get_cmdline_user_args():
		move.held = choice
		await quest_tour()

func frames(n: int) -> void:
	for i in n:
		await test.get_tree().physics_frame


## One transaction repeated with each Patron. Choose a draft roll that turns
## only the first. Shorten repeat waits and start the final Bite near 100%.
func wrath() -> void:
	move.offered = true
	game.church.next = game.church.ORDER.size()
	game.vigil.on = false
	game.crowd.set_physics_process(false)
	lead.god_mode = true
	var camera := game.get_viewport().get_camera_3d()
	camera.least_view = 24.0
	var square: Vector3 = game.squares.take(game)
	var gods: Array = game.Abominations.OFFERED.keys()
	# Swear A and B, manifest A, tempt C into a form, renounce B: D, never sworn,
	# cannot take B's empty place; a newly sworn E can.
	var sworn: Array[String] = game.patrons.duplicate()
	var legend := func(n: int) -> PerkDef: return game.perks["manifest_" + game.Abominations.OFFERED[gods[n]]]
	var forms_held := {legend.call(0).id: 1, legend.call(2).id: 1}
	game.patrons.assign([gods[0]])
	var outsider: bool = game.sources.can_manifest(legend.call(3), forms_held)
	game.patrons.assign([gods[0], gods[4]])
	test.check(not outsider and game.sources.can_manifest(legend.call(4), forms_held), "One form from a god not sworn, even with an oath renounced")
	game.patrons.assign(sworn)
	for i in gods.size():
		lead.position = square
		lead.velocity = Vector3.ZERO
		camera.snap()
		await frames(45)
		var patron: String = gods[i]
		var form: String = game.Abominations.OFFERED[patron]
		var kit: Array = game.sources.sample(form)
		var next: Array = game.sources.sample(game.Abominations.OFFERED[gods[(i + 1) % gods.size()]])
		var bait: String = game.sources.mark(gods[(i + 2) % gods.size()])
		for id in kit + next.slice(0, 2):
			if not game.stacks.has(id):
				game.grant_perk(id)
			if id == "wyrm" and not game.sources.hatched:
				hatch()
		if i == 1:
			test.check(game.patrons == [patron, gods[2]], "The next blue Perk swore a new oath after the Rat Altar")
		var effect: String = game.perks[kit[0]].effects.keys()[0]
		var took: float = game.director.elapsed
		# Ten Wraths back to back. An oath takes the next Elite minute (area_clock.gd):
		# each here is the first minute of a fresh Area clock, a second away, with no
		# other arrival in line (the 60 s gap is boss_timeline's).
		var minute: float = game.arrivals.Clock.ELITES[0]
		game.arrivals.slot = 0
		game.arrivals.last = took - game.arrivals.GAP
		game.director.area_started_at = took - (minute - 1.0)
		var due := took + 1.0
		var chance: float = game.sources.wrath_chance(game.perks[bait])
		for attempt in 1024:
			game.draft_dice.state = dice.state
			if dice.randf() < chance and dice.randf() >= chance:
				break
		game.grant_perk(bait)
		test.check(game.wrath == [patron] and form in game.forms and game.effects.amount(effect) > 0, patron + " in Wrath, still fighting for the Colony")
		for tick in 1320:
			if game.wrath_boss:
				break
			await frames(1)
		var boss: Node = game.wrath_boss
		var wait: float = game.director.elapsed - took
		test.check(boss != null and boss.kind == form and wait >= 0.95 and absf(game.director.elapsed - due) < 0.2 and form not in game.forms and game.effects.amount(effect) == 0, patron + " turns at its Elite minute, Perks sleep")
		if not boss:
			return
		var tell := 1.06 if form in ["great_crow", "great_bubo"] else 0.42
		for tick in 540:
			if boss.zone and boss.remaining < tell:
				break
			await frames(1)
		test.check(boss.zone != null and boss.zone.danger_contains(lead.position), patron + " warns the Lead Rat")
		await test.capture_frame("wrath_" + form)
		lead.health = lead.max_health
		var before: float = lead.health
		lead.god_mode = false
		lead._invulnerable_left = 0.0
		# Prey can heal the Lead Rat before the end of the observation.
		# Read health at contact, keeping the whole attack window.
		var wounds: Array[float] = []
		var on_hurt := func(hp: float) -> void:
			if lead.last_hit.actor == boss.get_instance_id():
				wounds.append(hp)
		lead.hurt.connect(on_hurt)
		await frames(125)
		lead.hurt.disconnect(on_hurt)
		lead.god_mode = true
		var at_hit: float = wounds.min() if not wounds.is_empty() else before
		test.check(at_hit < before, patron + " hits a stationary Lead Rat")
		print("BLOW ", form, " wound=", lead.wound_cause, " loss=", before - at_hit, " Infection=", boss.infection.value)
		if i == 0 and "--film-check" in OS.get_cmdline_user_args():
			game.picker.present([game.perks.lash, game.perks.crow_call, game.perks.pox], game.stacks, "Blight", 0, 0, game.recipes, game.perks)
			await test.wait_seconds(0.9)
			await test.capture_frame("sleeping")
			game.picker.select("")
			await test.wait_seconds(0.8)
		var pack = boss.swarm
		boss.infection._set_value(99.6)
		boss.infection.bite(120.0, 0.5)
		await frames(42)
		test.check(pack.points.is_empty(), patron + " sludge melts on defeat")
		var t: RefCounted = null if game.rites.trophies.is_empty() else game.rites.trophies.back()
		if form == "wyrm":
			test.check(game.wrath.is_empty() and not game.sources.hatched and not game.effects.amount(effect) and form not in game.forms and game.stacks.wyrm == 1, "Wrath returns the Egg")
			hatch()
			test.check(form in game.forms and game.effects.amount(effect) == 1, "Rehatching restores the form once")
			game.renounce(patron)
			continue
		test.check(game.wrath.is_empty() and form in game.forms and game.effects.amount(effect) > 0 and t and game.perks[t.perk].source == patron, patron + " falls, returns and drops its Trophy")
		if not t:
			return
		var held := int(game.stacks.get(t.perk, 0))
		lead.position = t.at
		await frames(65)
		test.check(int(game.stacks.get(t.perk, 0)) == held + 1, "Took " + t.perk)
		print("WRATH ", form, " bait=", bait, " delay=", snappedf(wait, 0.01), " Trophy=", t.perk)
		if i == 0:
			var altar := await stage("altar")
			if not altar:
				return
			street(altar, Vector3.BACK * 3.2)
			camera.snap()
			Input.action_press("door")
			await frames(60)
			Input.action_release("door")
			await test.wait_seconds(0.9)
			await test.capture_frame("renounce")
			game.picker.select("renounce_" + form)
			game.picker.select("renounce_" + form)
			await test.wait_seconds(1.0)
			square = game.squares.take(game)
		else:
			game.renounce(patron)
		test.check(not game.sources.count.has(patron) and form not in game.forms and game.patrons == [gods[(i + 1) % gods.size()]], "Renounced " + patron)

## Reproduce the playtest-three reference separately from the continuous gate stress course.
## Two ten-second squares and a settled 45 m view. Fixed laps start each
## frame full. The original wall-clock route replenishes the Crowd every 0.5 s.
func street_laps() -> void:
	test.check(DisplayServer.get_name() != "headless", "Street timing requires the rendered Round")
	if DisplayServer.get_name() == "headless":
		return
	var pinned := Run.pinned
	var fixed := "--fixed-laps" in OS.get_cmdline_user_args()
	if fixed:
		test.check(pinned and "--live-stream" not in OS.get_cmdline_user_args(), "Fixed laps require pinned streaming")
	elif "--live-stream" in OS.get_cmdline_user_args():
		Run.pinned = false
	var window := game.get_window()
	window.borderless = true
	window.content_scale_size = Vector2i(1920, 1080)
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	window.min_size = Vector2i(1920, 1080)
	window.size = Vector2i(1920, 1080)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	game.church.next = game.church.ORDER.size()
	game.director.elapsed = 1200.0
	game.quiet_until = INF
	lead.god_mode = true
	move.offered = true
	var sites_on := "--without-rites" not in OS.get_cmdline_user_args()
	game.rites.paused = not sites_on
	if not sites_on:
		game.rites.set_physics_process(false)
		game.rites.set_process(false)
		game.rites.hide()
		game.rites.marks.hide()
	var stock := preload("res://scripts/modes/endless/probe.gd").new()
	stock.game = game
	var camera := game.get_viewport().get_camera_3d()
	camera.least_view = 45.0
	camera.snap()
	# Feeding briefly zooms the normal camera. Hold the reference projection while it follows.
	var keep_view := func(): camera.size = 45.0
	RenderingServer.frame_pre_draw.connect(keep_view)
	seed(game.world_seed)
	var began := Time.get_ticks_msec()
	var next_stock := began
	if fixed:
		print("LAP_DEVICE thread_model=", ProjectSettings.get_setting("rendering/driver/threads/thread_model"), " build_ms=", game.build_times.total_ms)
		_pipeline_counts("start")
	var warm := 0
	var clock := LapClock.new(test.get_tree()) if fixed else null
	var boundary := clock.completed if fixed else RenderingServer.frame_post_draw
	while (warm < 20 * LAP_FPS if fixed else Time.get_ticks_msec() - began < 20000):
		await boundary
		if fixed:
			if warm % (LAP_FPS / 2) == 0:
				_stock_fixed(stock)
			warm += 1
		elif Time.get_ticks_msec() >= next_stock:
			stock_street(stock)
			next_stock = Time.get_ticks_msec() + 500
		var settled := warm >= LAP_FPS * 5 / 2 if fixed else Time.get_ticks_msec() - began >= 2500
		if settled and game.pending.is_empty() and not game.active and game.crowd.count() >= 384:
			break
	test.check(game.active == null and game.pending.is_empty() and game.crowd.count() >= 384, "Reference street settled and populated")
	var pixels := game.get_viewport().get_texture().get_size()
	test.check(pixels == Vector2(1920, 1080), "Reference render target %s" % pixels)
	test.check(absf(camera.size - 45.0) < 0.1, "Reference camera %.2f m" % camera.size)
	var filming := "--film-check" in OS.get_cmdline_user_args()
	if filming:
		print("Street film includes synchronous captures. Discard its timings.")
	if fixed:
		_pipeline_counts("settled")
	var loaded := "--late-build" in OS.get_cmdline_user_args()
	if loaded:
		for id in ["gnaw", "wave", "wave", "miasma", "miasma", "wisp", "bile", "bile", "bubo", "bell", "lash", "sinew", "upgrade_lash", "manifest_rat_wheel", "runner", "runner", "runner", "fuse", "bloaters", "plague_bearers"]:
			game.grant_perk(id)
		for id in game._colony.sim.rat_ids():
			if id % 4 == 0:
				game._colony.sim.set_rat_breed(id, game.effects.breeds.BLOATER)
		test.check(game.forms.has("rat_wheel"), "Late build formed the Rat Wheel")
		print("LAP_BUILD ", game.stacks, " forms=", game.forms, " pinned=", Run.pinned)
		# A physics boundary has already emitted the first of these signals.
		await frames(120 - int(fixed and Engine.is_in_physics_frame()))
	var tracing := fixed and "--lap-street-trace" in OS.get_cmdline_user_args()
	var census := tracing or fixed and "--lap-census" in OS.get_cmdline_user_args()
	var view := game.get_viewport().get_viewport_rid()
	game.profile_frames = true
	game._colony._timed = true
	RenderingServer.viewport_set_measure_render_time(view, true)
	var directions := [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD]
	var timers := {
		"effects": LapTimer.new().watch(game.effects),
		"breeds": LapTimer.new().watch(game.effects.breeds),
		"motes": LapTimer.new().watch(game.motes),
		"prey": LapTimer.new().watch(game.prey),
		"bodies": LapTimer.new().watch(game.crowd.bodies, false),
	}
	Townsperson.time_laps = true
	FearComponent.time_laps = true
	var phases: LapPhases
	var arms_timer: LapTimer
	var colony: Colony = game._colony
	var measuring := colony.measure_native_step
	if fixed:
		arms_timer = LapTimer.new().watch(game.effects.arms, false)
		phases = LapPhases.new()
		game.add_child(phases)
		colony.measure_native_step = true
		# frames(120) resumes inside a tick. Wait for its frame to finish.
		await boundary
		_pipeline_counts("ready")
		phases.native = colony.native_step_total_us
		PerfCounters.on = true
		PerfCounters.take()
		Townsperson.lap_us = 0
		FearComponent.lap_us = 0
		print("LAP_FIXED fps=", LAP_FPS, " pinned=", Run.pinned, " warm=", warm,
			" crowd_target=", game.crowd.CAP, " follower_target=", colony.follower_cap)
	for lap in 2:
		var render := LapRender.new()
		var costs := {"render": [], "gpu": [], "crowd": [], "sim": [], "arms": [], "stream": [], "physics": [], "idle": []}
		for key in timers:
			costs[key] = []
		costs.phys_engine = []
		costs.residents = []
		costs.fear = []
		if fixed:
			for key in ["callbacks", "native", "targets", "flush", "servers"]:
				costs[key] = []
		var last_snapshot := colony.target_snapshot_total_us
		var last_tick := clock.ticks if fixed else Engine.get_physics_frames()
		var first_tick := last_tick
		var signature := 0
		var missed := 0
		var withdrawn := 0
		var trace := [0, 0, 0, 0, 0]
		var hud_was_visible := false
		var off: Array[GeometryInstance3D] = []
		var first_miss := ""
		var late := 0
		var origin_metres: float = game.distance
		var times: Array[float] = []
		var start := Time.get_ticks_usec()
		var previous := start
		var next_topup := start
		var shown := 0
		var samples := 0
		var step := -1
		while (times.size() < LAP_FRAMES if fixed else previous - start < 10000000):
			var elapsed := times.size() * 1000000 / LAP_FPS if fixed else previous - start
			if fixed:
				withdrawn += _stock_fixed(stock)
				if game.crowd.count() != game.crowd.CAP or colony.sim.rat_count() != colony.follower_cap:
					if missed == 0:
						first_miss = "frame=%d crowd=%d followers=%d" % [times.size(), game.crowd.count(), colony.sim.rat_count()]
					missed += 1
			else:
				stock_followers(stock)
			var heading := mini(3, floori(elapsed / 2500000.0))
			if step != heading:
				steer(directions[heading])
				step = heading
			if loaded:
				lead.aim_override = lead.position + directions[heading] * 13.0
				if elapsed % 1700000 < 1100000:
					Input.action_press("surge")
				else:
					Input.action_release("surge")
			if census and lap == 1 and times.size() == LAP_FRAMES / 2:
				_lap_census()
			var film_frame := filming and times.size() in [14, 100]
			if film_frame and not fixed:
				await test.capture_frame("stress_%d_%03d" % [lap, times.size()])
			if elapsed >= next_topup - start:
				if not fixed:
					stock_street(stock)
				for person: Node3D in game.crowd.people:
					shown += int(game.crowd.in_sight(person.position))
				samples += 1
				next_topup += 500000
			var street_only := tracing and times.size() in [1, 361, 721, 745, 781, 1191]
			if street_only:
				hud_was_visible = game.get_node("HUD").visible
				off.clear()
				RenderingServer.frame_pre_draw.connect(_street_only.bind(off), CONNECT_ONE_SHOT)
			var arms_ticks: int = game.effects.arms.ticks if fixed else 0
			var ready_at := Time.get_ticks_usec() if fixed else 0
			await boundary
			var now := Time.get_ticks_usec()
			if film_frame and fixed:
				var path := OS.get_environment("PLAAG_TEST_ROOT").path_join("stress_%d_%03d.jpg" % [lap, times.size()])
				game.get_viewport().get_texture().get_image().save_jpg(path, 0.9)
			if tracing:
				_trace_street(trace)
			if census and (street_only or times.size() in [0, 360, 720, 744, 780, 1190]):
				var file := ("street%d_%04d.png" if street_only else "lap%d_%04d.png") % [lap + 1, times.size()]
				game.get_viewport().get_texture().get_image().save_png(OS.get_environment("PLAAG_TEST_ROOT").path_join(file))
			if street_only:
				for lamp in game.find_children("*", "OmniLight3D", true, false):
					if lamp is FireLight and lamp.is_visible_in_tree():
						trace[4] = hash([trace[4], lamp.light_energy, lamp.global_position])
				for item in off:
					if is_instance_valid(item) and item.is_visible_in_tree():
						RenderingServer.instance_set_visible(item.get_instance(), true)
				game.get_node("HUD").visible = hud_was_visible
				print("LAP_TRACE ", lap + 1, " ", times.size(), " doors/pose/scrap/ambient/lamps ", trace, " jolts=", game._colony._gnaws.jolts if game._colony._gnaws else 0)
			times.append((now - previous) / 1000.0)
			var tick := clock.ticks if fixed else Engine.get_physics_frames()
			var physics := tick != last_tick
			last_tick = tick
			if fixed:
				# The arms owner's clock excludes indexing and early returns.
				var body: int = game.effects.arms.last_us if game.effects.arms.ticks != arms_ticks else 0
				PerfCounters.add(&"arms_body", body)
				PerfCounters.add(&"arms_front", maxi(0, arms_timer.us - body))
				PerfCounters.add(&"arms", arms_timer.us)
				PerfCounters.add(&"bodies", timers.bodies.us)
				PerfCounters.add(&"stream", game.stream_us)
				# Physics-only samples still hold the previous tick on idle frames.
				PerfCounters.add(&"crowd", game.crowd.last_us if physics else 0)
				PerfCounters.add(&"sim", colony.step_us if physics else 0)
				PerfCounters.add(&"effects", timers.effects.us if physics else 0)
				PerfCounters.add(&"breeds", timers.breeds.us if physics else 0)
				PerfCounters.add(&"prey", timers.prey.us if physics else 0)
				PerfCounters.add(&"residents", Townsperson.lap_us + FearComponent.lap_us if physics else 0)
				phases.record(previous, ready_at, now, physics, colony.native_step_total_us, costs)
				# Hash before replenishment. Matching caps alone hide different fights.
				signature = hash([signature, physics, lead.position, game.crowd.count(),
					colony.sim.rat_count(), game.director.dead_count, game.crowd.dice.state])
			if now - previous > 8333:
				late += 1
			if fixed:
				RenderingServer.call_on_render_thread(render.sample.bind(view))
			else:
				render.sample(view)
			if physics:
				if fixed:
					costs.targets.append((colony.target_snapshot_total_us - last_snapshot) * 0.001)
					last_snapshot = colony.target_snapshot_total_us
				# Godot's periodically refreshed aggregate includes script time.
				costs.phys_engine.append(1000.0 * Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
				costs.residents.append((Townsperson.lap_us + FearComponent.lap_us) * 0.001)
				costs.fear.append(FearComponent.lap_us * 0.001)
				Townsperson.lap_us = 0
				FearComponent.lap_us = 0
				for key in timers:
					costs[key].append(timers[key].us * 0.001)
				costs.crowd.append(game.crowd.last_us * 0.001)
				costs.sim.append(game._colony.step_us * 0.001)
				costs.arms.append(game.effects.arms.last_us * 0.001)
				costs.stream.append(game.stream_us * 0.001)
			costs["physics" if physics else "idle"].append(times.back())
			previous = now
		if fixed:
			RenderingServer.force_sync()
		costs.render = render.cpu
		costs.gpu = render.gpu
		times.sort()
		var extra := ""
		if fixed:
			test.check(missed == 0, "Full population on every input frame (%d misses, %s)" % [missed, first_miss])
			test.check(last_tick - first_tick == 10 * Engine.physics_ticks_per_second and costs.physics.size() == last_tick - first_tick, "Fixed lap tick cadence")
			extra = " fixed_fps=%d ticks=%d missed=%d withdrawn=%d signature=%d" % [LAP_FPS, last_tick - first_tick, missed, withdrawn, signature]
			phases.report(lap + 1, times, costs)
		var report := ""
		for key in costs:
			var rows: Array = costs[key]
			if rows.is_empty():
				continue
			rows.sort()
			report += " %s=%.2f/%.2f" % [key, rows[(rows.size()-1)/2], rows[floori((rows.size()-1)*0.95)]]
		if fixed:
			_pipeline_counts("lap%d" % (lap + 1))
		print("LAP_COST late_build=%s over8.33ms=%.1f%% p99=%.2fms median/p95%s" % [loaded, 100.0 * late / times.size(), times[floori((times.size()-1)*0.99)], report])
		print("RITES_STREET rites=%s lap=%d frames=%d wall_ms=%.2f fps=%.2f p95_ms=%.2f followers=%d crowd=%d visible_mean=%.1f metres=%.1f sites=%d primitives=%d draws=%d" % [sites_on, lap + 1, times.size(), (previous - start) / 1000.0, times.size() * 1000000.0 / (previous - start), times[floori((times.size() - 1) * 0.95)], game._colony.sim.rat_count(), game.crowd.count(), float(shown) / samples, game.distance - origin_metres, game.rites.sites.size(), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)] + extra)
	steer(Vector3.ZERO)
	if loaded:
		Input.action_release("surge")
		lead.aim_override = Vector3.INF
	Townsperson.time_laps = false
	FearComponent.time_laps = false
	if fixed:
		colony.measure_native_step = measuring
		PerfCounters.on = false
		PerfCounters.take()
		phases.queue_free()
		arms_timer.start.queue_free()
		arms_timer.queue_free()
	for timer: LapTimer in timers.values():
		timer.start.queue_free()
		timer.queue_free()
	RenderingServer.frame_pre_draw.disconnect(keep_view)
	stock.free()
	Run.pinned = pinned


# --lap-street-trace adds one street-only draw after each normal census
# capture. Suppress submissions for that draw without changing the state
# of the rigs or the visibility tests used by the game.
func _street_only(off: Array[GeometryInstance3D]) -> void:
	game.get_node("HUD").hide()
	var wards: Array = game.chunks.values()
	for item: GeometryInstance3D in game.find_children("*", "GeometryInstance3D", true, false):
		if not item.is_visible_in_tree() or (game.wide_street and game.wide_street.is_ancestor_of(item)):
			continue
		var root: Node = item
		while root.get_parent() != game:
			root = root.get_parent()
		if root in wards or root == game.active:
			continue
		RenderingServer.instance_set_visible(item.get_instance(), false)
		off.append(item)


func _trace_street(trace: Array) -> void:
	for chunk: Node in game.chunks.values():
		for actor in chunk.get_children():
			if actor is Townsperson:
				trace[0] = hash([trace[0], actor.rng_seed, actor.is_indoors, actor._inside_left, actor._door_left, actor.global_position])
				var p: AnimationPlayer = actor._model.player
				trace[1] = hash([trace[1], p.current_animation, p.current_animation_position, p.speed_scale])
			elif actor is Scrap:
				trace[2] = hash([trace[2], actor.global_position, actor._body.transform, actor._taken])
			elif actor.get_script() in [preload("res://scripts/world/chimney_smoke.gd"), preload("res://scripts/world/ripples.gd")]:
				trace[3] = hash([trace[3], actor.visible, actor._elapsed, actor._rng.state])


# Snapshot at phase boundaries only. In particular a per-frame query can
# serialize the render thread being measured. Counts are cumulative.
func _pipeline_counts(stage: String) -> void:
	print("LAP_PIPELINES ", stage,
		" canvas=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS),
		" mesh=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH),
		" surface=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE),
		" draw=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW),
		" background=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION))


# Opt in on a separate run. Walking the tree itself would spoil a timed lap.
# Visible surfaces are submission candidates, before frustum and pass culling.
func _lap_census() -> void:
	var totals := {}
	for item: GeometryInstance3D in game.find_children("*", "GeometryInstance3D", true, false):
		if not item.is_visible_in_tree():
			continue
		var mesh: Mesh
		if item is MultiMeshInstance3D:
			var mm: MultiMesh = item.multimesh
			if mm == null or mm.visible_instance_count == 0 or mm.instance_count == 0:
				continue
			mesh = mm.mesh
		elif item is MeshInstance3D:
			mesh = item.mesh
		if not mesh:
			continue
		var category := "other"
		if item.get_script() == preload("res://scripts/world/wind_mesh.gd"):
			category = "wind"
		elif String(item.name).begins_with("Ground_") or item.name == &"WornSetts":
			category = "ground"
		elif game.wide_street.is_ancestor_of(item):
			category = "wide"
		elif game.crowd.figures.is_ancestor_of(item):
			category = "crowd"
		elif game.effects.arms.figures and game.effects.arms.figures.is_ancestor_of(item):
			category = "arms"
		elif game._colony.is_ancestor_of(item):
			category = "colony"
		var count: Array = totals.get_or_add(category, [0, 0, 0, 0])
		count[0] += 1
		for surface in mesh.get_surface_count():
			count[1] += 1
			count[2] += int(item.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
			var mat := item.material_override
			if item is MeshInstance3D:
				mat = item.get_active_material(surface)
			elif mat == null:
				mat = mesh.surface_get_material(surface)
			count[3] += int(mat != null and mat.next_pass != null)
	for key in totals:
		print("LAP_MESH category=", key, " nodes/surfaces/shadow/next=", totals[key])


func stock_street(stock: Node) -> void:
	stock_followers(stock)
	for attempt in 30:
		if game.crowd.count() >= 384:
			break
		stock._fill_street()


func _stock_fixed(stock: Node) -> int:
	var crowd: Node = game.crowd
	stock._stock(game._colony.follower_cap, 3.0)
	# Doors and posts can bring people back above the recruitment cap. Give
	# them room by sending off only healthy, unattached benchmark recruits.
	var removed := 0
	if crowd.count() > crowd.CAP:
		for i in range(crowd.count() - 1, -1, -1):
			var p: Node3D = crowd.people[i]
			if _extras.get(p, -1.0) != p.seed_value or p.held or p.door or p.band.host or p.infection.is_infected():
				continue
			_extras.erase(p)
			crowd.leave(p)
			removed += 1
			if crowd.count() == crowd.CAP:
				break
	for attempt in 120:
		var first: int = crowd.count()
		if first >= crowd.CAP:
			break
		stock._fill_street(crowd.CAP)
		for i in range(first, crowd.count()):
			var p: Node3D = crowd.people[i]
			_extras[p] = p.seed_value
	return removed


func stock_followers(stock: Node) -> void:
	var colony: Colony = game._colony
	var missing := 999 - colony.sim.rat_count()
	if missing > 0:
		stock._stock(colony.adult_count + colony.pup_count + missing, 3.0)

func movement_tour() -> void:
	var sim: ColonySim = game._colony.sim
	var film := "--film-check" in OS.get_cmdline_user_args()
	var required := 2 if film else 200
	for key: String in move.MOVES:
		move.held = key
		var used := 0
		var stuck := 0
		var wounded := 0
		var traveled := 0.0
		var cells := {}
		for attempt in maxi(120, required * 10):
			if used == required:
				break
			if attempt % 4 == 0:
				await frames(2)
			var chunk: Node = game.chunks.values()[dice.randi_range(0, game.chunks.size() - 1)]
			var origin: Vector3 = chunk.origin + Vector3(dice.randf_range(-11,11), 0, dice.randf_range(-11,11))
			var aim := Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU)
			if not move.clear_at(origin):
				continue
			lead.position = origin
			if film and used == 0:
				game.get_viewport().get_camera_3d().snap()
			if key in ["swap", "leap"]:
				for id in sim.rat_ids():
					var at: Vector3 = move.landing(origin + aim.rotated(Vector3.UP, dice.randf_range(-1,1)) * dice.randf_range(3,10), origin)
					sim.set_rat_position(id, at)
			move.cooldown = 0.0
			lead.god_mode = not (key in ["burrow", "rooftop"])
			lead._invulnerable_left = 0.0
			var hp: float = lead.health
			if film and used == 0:
				await frames(2)
				await test.capture_frame(key + "_start")
			if not move.activate(aim):
				continue
			used += 1
			if used == 1:
				var base: float = move.MOVES[key][3]
				test.check(is_equal_approx(move.cooldown, base * (0.85 if game.stacks.has("practice_" + key) else 1.0)), key + " recovery follows held Practice")
			cells[chunk.coordinate] = true
			var ticks := 0
			while move.left > 0.0 and ticks < 220:
				if key in ["burrow", "rooftop"]:
					lead.hit(1.0)
					lead.knockback(origin - aim, 2.0)
					wounded += int(lead.health != hp or lead._knock_left > 0.0)
				if film and used == 1:
					if ticks in [3, 10, 22, 43]:
						await test.capture_frame(key + "_" + str(ticks))
					await frames(1)
				else:
					move.step(1.0 / 30.0)
				ticks += 1
			lead.god_mode = true
			if film and used == 1:
				await frames(2)
				await test.capture_frame(key + "_land")
			traveled += origin.distance_to(lead.position)
			var can_step := false
			for i in 8:
				if not lead.test_move(lead.transform, Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 8.0) * 0.35):
					can_step = true
					break
			stuck += int(not move.clear_at(lead.position) or not can_step)
			lead.god_mode = true
		print("MOVE ", key, " uses=", used, " cells=", cells.size(), " stuck=", stuck, " hurt_or_shoved=", wounded, " metres=", snappedf(traveled, 0.1))
		test.check(used == required and stuck == 0 and wounded == 0 and traveled > required, "Town traversal " + key)


func bindings() -> void:
	move.held = "scurry"
	var tested := 0
	for binding: InputEvent in InputMap.action_get_events(move.ACTION):
		var evt := binding.duplicate() as InputEvent
		evt.device = 0
		move.cooldown = 0.0
		evt.pressed = true
		Input.parse_input_event(evt)
		await frames(3)
		test.check(move.cooldown > 0.0, "Mapped movement input " + evt.as_text())
		tested += int(move.cooldown > 0.0)
		evt.pressed = false
		Input.parse_input_event(evt)
		await frames(26)
	test.check(tested == 2, "Both RMB and RB launched Scurry")

func street(s: RefCounted, off: Vector3) -> void:
	for side in [0, 1, -1, 2, -2, 3, -3, 4]:
		var at: Vector3 = s.at + off.rotated(Vector3.UP, side * PI / 4.0)
		if move.clear_at(at):
			lead.position = at
			lead.velocity = Vector3.ZERO
			return
	test.check(false, "Clear staging position near " + s.kind)

func stage(kind: String) -> RefCounted:
	var s: RefCounted = game.rites.reserve(kind, Vector3.RIGHT)
	if s == null:
		test.check(false, "Reserve " + kind)
		return null
	lead.position = s.at + Vector3.BACK * 18
	for i in 480:
		if game.chunks.has(s.cell):
			break
		await frames(1)
	await frames(15)
	test.check(game.chunks.has(s.cell), "Loaded yard " + kind)
	return s

## Steer back into the yard between blows. A stationary bot can be pushed
## clear of even the Bonfire's ring by the people it has called.
func hold_ring(s: RefCounted, ticks: int) -> void:
	for i in ticks:
		var off: Vector3 = s.at + Vector3.BACK * 3.2 - lead.position
		steer(off.normalized() if off.length() > 1.0 else Vector3.ZERO)
		await frames(1)
	steer(Vector3.ZERO)

func steer(direction: Vector3) -> void:
	for pair in [["move_right", direction.x], ["move_left", -direction.x], ["move_down", direction.z], ["move_up", -direction.z]]:
		if pair[1] > 0.02:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])

## --discovery-tour --area=<id>. Shorten the wait, travel and Bite build,
## never a keeper's meter, quest counter or reward.
func discovery_tour() -> void:
	var discoveries: Node = game.rites.discoveries
	var camera := game.get_viewport().get_camera_3d()
	camera.least_view = 34.0
	camera.snap()
	var route: Array = [discoveries.quest]
	if not discoveries.chests.is_empty():
		route.push_front(discoveries.chests[0])
	for s: RefCounted in route:
		s.due = 0.0
		game.rites.paused = false
		await frames(2)
		game.rites.paused = true
		test.check(s.cell != Vector2i.MAX, "Discovery reservation")
		if s.cell == Vector2i.MAX:
			return
		var chest: bool = s.kind == "chest"
		test.check(not chest or not s.spotted, "Distant Chest stays hidden")
		lead._bite.enabled = not chest
		if chest:
			lead.position = s.at + Vector3.RIGHT * 45.0
			camera.snap()
			await frames(132)
			await test.capture_frame("chest_clue")
		lead.position = s.at + Vector3.RIGHT * 6.0
		for i in 420:
			if game.chunks.has(s.cell):
				break
			await frames(1)
		await frames(35)
		test.check(game.chunks.has(s.cell), "Loaded " + s.title)
		if not game.chunks.has(s.cell):
			return
		await test.capture_frame(s.kind + "_approach")
		if chest:
			var outside := Vector3.RIGHT * (1.6 if s.home.x > s.at.x else -1.6)
			street(s, s.home - s.at + outside)
			for i in 120:
				if s.warning:
					break
				await frames(1)
			test.check(s.spotted and s.guard != null and s.warning != null, "Keeper gives warning")
			if not s.guard:
				return
			await frames(9)
			await test.capture_frame("guardian")
			var body: Node = s.guard
			lead.position = s.at + Vector3.RIGHT * 135.0
			await frames(16)
			test.check(s.warning == null and s.asleep, "Retreat clears the warning")
			lead.position = s.home + outside
			for i in 420:
				if not s.asleep:
					break
				await frames(1)
			test.check(s.guard == body and not s.asleep, "Return to the same guard")
			lead._bite.enabled = true
		else:
			match game.area_id:
				"town": street(s, Vector3.BACK * 6.0)
				"harbour": lead.position = s.points[0]
				"countryside":
					# Let the fire catch us, then run the same trail again.
					lead.position = s.points[0]
					await frames(155)
					test.check(s.state == "failed" and not game.picker.visible, "Caught by the fire")
					await test.capture_frame("quest_failed")
					await frames(170)
				"pits", "abbey": street(s, Vector3.RIGHT * 3.4)
		for i in 12:
			game._colony.spawn_adult_at(lead.position)
		game.effects.apply({"bite_chunk": 240, "bite_cooldown": -0.95, "bite_range": 2.4})
		Input.action_press("surge")
		for tick in 1150:
			if s.state in ["failed", "reward", "taken"]:
				break
			if chest:
				lead.aim_override = s.guard.position
			else:
				match game.area_id:
					"town":
						lead.aim_override = s.points[s.next]
						steer(Vector3.LEFT if tick % 40 < 20 else Vector3.RIGHT)
					"harbour", "countryside":
						var diff: Vector3 = s.points[s.next] - lead.position
						steer(diff.normalized() if diff.length() > 0.55 else Vector3.ZERO)
					"pits", "abbey":
						if not s.workers.is_empty():
							lead.aim_override = s.workers[0].position
			if tick == 122:
				await test.capture_frame(s.kind + "_active")
			await frames(1)
		Input.action_release("surge")
		steer(Vector3.ZERO)
		lead.aim_override = Vector3.INF
		game.effects.apply({"bite_chunk": -240, "bite_cooldown": 0.95, "bite_range": -2.4})
		test.check(s.state == "reward", "%s earned a prize (%s, %s)" % [s.title, s.state, s.instruction()])
		if s.state != "reward":
			return
		if chest:
			lead.position = s.at + Vector3.RIGHT * 135.0
			await frames(88)
			await test.capture_frame("chest_return")
			lead.position = s.at + Vector3.RIGHT * 5.0
			for i in 420:
				if game.chunks.has(s.cell):
					break
				await frames(1)
			test.check(s.guard == null and s.state == "reward", "Return to an unguarded prize")
		street(s, Vector3.RIGHT * 5.0)
		await frames(44)
		await test.capture_frame(s.kind + "_reward")
		test.check(not game.picker.visible and s.state == "reward", "Leave the revealed prize")
		lead.position = s.prize
		await frames(15)
		test.check(game.picker.visible and s.state == "taken", "Return to collect " + s.title)
		if not game.picker.visible:
			return
		var id: String = game.picker.offers[0].id
		var had := int(game.stacks.get(id, 0))
		await test.wait_seconds(0.65)
		await test.capture_frame(s.kind + "_offer")
		game.picker.select(id)
		await test.wait_seconds(1.0)
		test.check(int(game.stacks.get(id, 0)) > had and not game.picker.visible, "Commit free prize")
		test.check(not game.rites.offer_discovery(s.kind, s.key, s.title, s.family, s.prize), "Never pay twice")
		print("DISCOVERY ", game.area_id, " ", s.title, " reward=", id, " chests=", discoveries.chests.size())


func quest_tour() -> void:
	var rites: Node = game.rites
	game._chosen("swift")
	var selected := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--site="):
			selected = arg.trim_prefix("--site=")
	for kind in ["gallows", "landmark", "bonfire", "altar"]:
		if selected != "" and selected != kind:
			continue
		var s := await stage(kind)
		if s == null:
			return
		if kind in ["gallows", "altar"]:
			for id in game._colony.sim.rat_ids():
				game._colony.sim.kill_rat(id)
		game.quiet_until = 0.0
		var waiting: int = game.requests.size()
		var before: int = rites.taken[kind]
		street(s, Vector3.BACK * 3.2)
		await frames(24)
		await test.capture_frame(kind + "_approach")
		# Walk out through an open side of the ring with movement input.
		for tick in 240:
			if lead.position.distance_to(s.at) > game.rites.RADIUS[kind] + 1.0:
				break
			var away: Vector3 = (lead.position - s.at).normalized()
			for turn in [0.0, 0.55, -0.55, 1.1, -1.1, 1.5, -1.5]:
				var step := away.rotated(Vector3.UP, turn)
				if not move.clear_at(lead.position + step * 0.8):
					continue
				steer(step)
				break
			await frames(1)
		steer(Vector3.ZERO)
		test.check(lead.position.distance_to(s.at) > game.rites.RADIUS[kind], kind + " left the ring on foot")
		await frames(80)
		test.check(game.requests.size() == waiting and not game.picker.visible and rites.taken[kind] == before, kind + " walk away without payment or hand")
		# Make the next attempt independent of the interrupted one.
		if s.sent:
			street(s, Vector3.BACK * (3.0 * rites.radius(s) + 5.0))
			for tick in 960:
				if not s.sent:
					break
				await frames(1)
		if s.state == "failed":
			await frames(105)
		street(s, Vector3.BACK * 3.2)
		match kind:
			"landmark":
				await frames(126)
				test.check(s.band != null and s.total == 18, "18 keepers after two seconds")
				await test.capture_frame("landmark_keepers")
				street(s, Vector3.BACK * (3.0 * rites.radius(s) + 5.0))
				await frames(3)
			"bonfire":
				await frames(64)
				var charged: float = s.progress
				street(s, Vector3.BACK * 16)
				await frames(32)
				test.check(s.progress > 0.0 and s.progress < charged, "Charge drains gradually")
				for tick in 300:
					if s.state == "failed":
						break
					await frames(1)
			"gallows":
				lead._bite.enabled = false
				await frames(3)
				var lookout := Vector3.INF
				for i in 16:
					var at: Vector3 = s.at + Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 16) * 16.0
					if move.clear_at(at):
						lookout = at
						break
				test.check(lookout.is_finite(), "Clear lookout outside the Gallows")
				for tick in 2300:
					if s.state == "failed" or s.state == "reward":
						break
					lead.position = lookout
					await frames(1)
				lead._bite.enabled = true
				test.check(s.failure == "No kills", "Gallows expires at zero kills")
			"altar":
				Input.action_press("door")
				await frames(60)
				Input.action_release("door")
				test.check(game.picker.visible and rites.prizes.source == "give", "Altar previews when broke")
				if not game.picker.visible:
					return
				game.picker.select(game.picker.offers[0].id)
				test.check(game.picker._terms.unavailable.size() == game.picker.offers.size(), "No follower to pay")
				game.picker.select("")
				await test.wait_seconds(1.0)
				test.check(s.state == "stands" and game.stacks.has("swift"), "Decline keeps the held Perk")
		if kind != "altar":
			test.check(s.state == "failed", kind + " failed attempt: " + s.state)
		print("QUEST ", kind, " leave_without_hand=", not game.picker.visible, " failed=", s.failure)
		await test.capture_frame(kind + "_failed")
		street(s, Vector3.BACK * 18)
		await frames(105)
		if kind == "altar":
			for i in 400:
				game._colony.spawn_adult_at(lead.position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(float(i)) * 0.16)
			await frames(20)
		street(s, Vector3.BACK * 3.2)
		var started: float = rites._clock
		# A staged Bite build lets the bot fight without advancing quest counters.
		game.effects.apply({"bite_chunk": 240, "bite_cooldown": -0.95, "bite_range": 2.4})
		Input.action_press("surge")
		match kind:
			"landmark":
				await frames(125)
				for tick in 240:
					if s.state == "reward":
						break
					await hold_ring(s, 6)
			"bonfire":
				await hold_ring(s, 540)
				await test.capture_frame("bonfire_half")
				await hold_ring(s, 545)
			"gallows":
				for beat in 30:
					await hold_ring(s, 60)
					if beat == 9:
						await test.capture_frame("gallows_count")
			"altar":
				await frames(66)
				test.check(s.state == "stands" and s.progress == 0, "Standing at a payable Altar costs nothing")
				Input.action_press("door")
				await frames(58)
				Input.action_release("door")
				Input.action_release("surge")
				if not game.picker.visible:
					test.check(false, "Altar opened")
					return
				var tribute: String = game.picker.offers[0].id
				var count: int = game.stacks[tribute]
				var adults: int = rites.prizes.available()
				game.picker.select(tribute)
				await test.wait_seconds(0.9)
				await test.capture_frame("altar_trade")
				var gain: PerkDef = game.picker.offers[0]
				var price: int = rites.cost(gain.tier)
				test.check(rites.prizes.available() == adults and game.stacks[tribute] == count, "Preview removes nothing")
				var losses: int = game._colony.losses
				game.picker.select(gain.id)
				while game.picker.visible:
					await frames(1)
				test.check(game._colony.losses - losses == price, "Exact advertised Adult cost")
				test.check(int(game.stacks.get(tribute, 0)) == count - 1 and game.stacks.has(gain.id), "Traded the chosen stack")
				test.check(game.perk_order.count(tribute) == count - 1 and rites.taken.altar == before + 1, "Walk on retains only owned stacks")
				game.effects.apply({"bite_chunk": -240, "bite_cooldown": 0.95, "bite_range": -2.4})
				continue
		for tick in 600:
			if s.state == "reward":
				break
			await frames(1)
		Input.action_release("surge")
		game.effects.apply({"bite_chunk": -240, "bite_cooldown": 0.95, "bite_range": -2.4})
		var elapsed: float = rites._clock - started
		test.check(s.state == "reward" and not game.picker.visible, kind + " raises an uncollected reward: " + s.state)
		if s.state != "reward":
			print("QUEST_TRACE ", kind, " gap=", lead.position.distance_to(s.at), " progress=", s.progress, " sent=", s.sent, " elapsed=", elapsed, " picker=", game.picker.visible, " why=", s.failure)
			return
		if kind == "gallows":
			test.check(s.shown >= rites.RARE_COUNT, "Reached the marked Gallows thresholds")
		for i in 16:
			var side := Vector3.BACK.rotated(Vector3.UP, i * TAU / 16.0)
			if move.clear_at(s.prize + side * 3.0) and move.clear_at(s.prize + side * 2.0):
				lead.position = s.prize + side * 3.0
				lead.velocity = Vector3.ZERO
				break
		await frames(45)
		await test.capture_frame(kind + "_reward")
		test.check(not game.picker.visible and rites.taken[kind] == before, kind + " reward can be passed")
		for i in 120:
			if game.picker.visible:
				break
			steer(lead.position.direction_to(s.prize))
			await frames(1)
		steer(Vector3.ZERO)
		test.check(game.picker.visible, "%s reward collected on foot (state %s, gap %.2f, requests %s, time %.1f, quiet %.1f)" % [kind, s.state, lead.position.distance_to(s.prize), game.requests, game.director.elapsed, game.quiet_until])
		if not game.picker.visible:
			return
		var picked: PerkDef = game.picker.offers[0]
		if kind == "gallows":
			var earned: int = rites.gallows_tier(s)
			var best := 0
			for perk: PerkDef in game.perks.values():
				if perk.tier <= earned and perk.only_from == "" and not perk.cursed and game.open_perk(perk):
					best = maxi(best, perk.tier)
			test.check(picked.tier == best, "Gallows pays the highest open Ring earned")
		game.picker.select(picked.id)
		await test.wait_seconds(1.0)
		test.check(rites.taken[kind] == before + 1 and (game.burnt.has(picked.id) if kind == "bonfire" else game.stacks.has(picked.id)), kind + " pays exactly once")
		print("QUEST ", kind, " completed=", rites.taken[kind], " observed_s=", snappedf(elapsed, 0.1), " counted=", s.shown, " reward=", picked.title)

## A real debit above the ordinary burst queue, then a paid blind reroll.
func payment() -> void:
	var prizes: RefCounted = game.rites.prizes
	var breeds: Node = game.effects.breeds
	var sim: ColonySim = game._colony.sim
	lead.god_mode = true
	move.offered = true
	for id in sim.rat_ids():
		sim.kill_rat(id)
	game._colony.settle()
	game.director.step = 10
	var price: int = prizes.cost(PerkDef.Tier.LEGENDARY)
	test.check(price == 66 and prizes.cost(PerkDef.Tier.RARE) == 38, "Tenth bell prices")
	for i in price:
		var id: int = game._colony.spawn_adult_at(lead.position + Vector3.RIGHT * i * 0.06)
		sim.set_rat_breed(id, breeds.BLOATER)
	var before: int = breeds.bursts
	test.check(not prizes.pay(price + 1, lead.position) and sim.adult_count() == price, "No partial charge")
	test.check(prizes.pay(price, lead.position) and sim.adult_count() == 0 and not lead.is_dead, "Last Adult is spendable")
	await frames(120)
	test.check(breeds.bursts == before + price, "Every sacrificed Bloater bursts")
	game.grant_perk("rib")
	var far: int = game._colony.spawn_adult_at(lead.position + Vector3.RIGHT * 9.0)
	for i in 98:
		game._colony.spawn_adult_at(lead.position + Vector3.RIGHT * 2.0)
	var near: int = game._colony.spawn_adult_at(lead.position)
	game.quiet_until = 0.0
	var hp: float = lead.max_health
	var remaining: int = game.rerolls
	var seen: int = game.perk_order.size()
	var opened: bool = game.rites.offer_discovery("chest", "probe", "Guarded Chest", "", lead.position)
	test.check(opened, "Chest offer opens")
	if not opened:
		return
	var fee: int = prizes._fee
	var count: int = sim.adult_count()
	var first: String = game.picker.offers[0].id
	await test.wait_seconds(0.9)
	await test.capture_frame("chest_free")
	game.picker._ask_reroll()
	game.picker._ask_reroll()
	test.check(fee > 0 and sim.adult_count() == count - fee and game.rerolls == remaining and lead.max_health == hp, "One Adult price, no surcharge from The Flagellants")
	test.check(sim.has_rat(far) and not sim.has_rat(near), "The nearest Adults pay at the Chest")
	test.check(first != game.picker.offers[0].id and game.picker.offers.all(func(p): return not p.cursed), "Blind replacement")
	var quantity: int = prizes._chest.size()
	game.picker.select(game.picker.offers[0].id)
	await test.wait_seconds(1.0)
	test.check(game.perk_order.size() == seen + quantity and not prizes.active(), "Grant the whole prize once")
	print("TRADE price=", price, " bursts=", breeds.bursts - before, " chest_fee=", fee, " pieces=", quantity)
	# Open purple with one missing base.
	game.grant_perk("teeth")
	game.grant_perk("sinew")
	var losses: int = game._colony.losses
	game.rites.prizes.earned("Landmark", "Rat Wheel", [game.perks.swift], lead.position)
	var premium: PerkDef = game.picker.offers.back()
	await test.wait_seconds(0.9)
	await test.capture_frame("landmark_premium")
	test.check(prizes._prices.has(premium.id), "One optional paid leaf")
	game.picker.select(premium.id)
	await test.wait_seconds(1.0)
	test.check(game._colony.losses - losses == prizes.cost(premium.tier), "Only the displayed premium is debited")
	test.check(premium.ring == 3 and game.stacks.has(premium.prerequisite) and game.effects.amount(premium.upgrade_hook) == 1, "Paid purple includes its base and applies once")
	hp = lead.max_health  # The Chest may itself have granted health.
	game.current_offer = "Blight 2"
	game.rerolls = 1
	game._offer()
	losses = game._colony.losses
	await test.wait_seconds(0.9)
	await test.capture_frame("rib_reroll")
	game.picker._ask_reroll()
	print("RIB payment=", game._colony.losses - losses, " price=", prizes.cost(PerkDef.Tier.COMMON), " remaining=", game.rerolls, " hp=", hp, " to ", lead.max_health, " held=", game.stacks)
	test.check(game._colony.losses - losses == prizes.cost(PerkDef.Tier.COMMON) and game.rerolls == 0 and lead.max_health == hp, "The Flagellants spend a reroll and the Common price")
	game.picker.select(game.picker.offers[0].id)
	await test.wait_seconds(1.0)
	game.grant_perk("skin")
	game.grant_perk("glass")
	game.rites.Forsaking.give_up(game, "skin")
	test.check(lead.health <= 1 and not game.open_perk(game.perks.skin), "Trading health respects Porcelain Teeth")


## One replenished Square, with Rider counts at one game minute. Only live damage advances the Egg.
func beasts_town() -> void:
	move.offered = true
	move.choose("scurry")
	lead.god_mode = true
	lead.position = game.squares.take(game)
	game.vigil.on = false
	game.church.next = game.church.ORDER.size()
	await frames(24)
	game.locked_perk = "wyrm"
	game.current_offer = "Blight 1"
	game._offer()
	await test._wait_for_hand()
	game.picker.select("wyrm")
	await test._wait_for_choice()
	test.check(game.stacks.has("wyrm"), "Took the Egg from a Blight hand")
	game.grant_perk("rider")
	game.effects.apply({"adults_now": 90})
	var start: float = game.director.elapsed
	var rider = game.effects.arms.rider
	var wyrm = game.effects.arms.wyrm
	var next := 0
	var hatch_at := -1.0
	var ribs := -1.0
	var retry := 0.0
	var crowd_peak := 0
	while game.director.elapsed - start < 300.0 and (next <= 60 or ribs < 0):
		var t: float = game.director.elapsed - start
		if t >= next:
			if next == 60:
				print("RIDER Town seconds=60 strikes=", rider.strikes, " rides=", rider.rides, " peak_people=", crowd_peak)
			if next % 10 == 0:
				print("EGG Town t=%.1f kills=%d/500 held=%d crowd=%d" % [t, game.sources.egg_kills, wyrm.held, game.crowd.people.size()])
			var count := mini(36, 320 - game.crowd.people.size())
			if count > 0:
				var band = game.crowd.place_band("market", lead.position, count)
				for k in count:
					var offset := Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU) * dice.randf_range(1.0, 7.0)
					game.crowd.recruit(band, lead.position + offset, Vector2(offset.x, offset.z))
			crowd_peak = maxi(crowd_peak, game.crowd.people.size())
			if next % 7 == 0:
				lead.aim_override = lead.position + Vector3.RIGHT * 8
				Input.action_press("surge")
			else:
				Input.action_release("surge")
			next += 1
		if hatch_at < 0 and game.sources.hatched:
			hatch_at = t
			print("HATCH Town kills=500 t=%.2f level=%d" % [t, game.stacks.wyrm])
			game.grant_perk("wyrm_embers")
		if hatch_at >= 0 and ribs < 0:
			if wyrm.stage:
				ribs = t
				print("RIBS Town t=%.2f held=%d" % [t, wyrm.held])
				Input.action_release(move.ACTION)
			elif not Input.is_action_pressed(move.ACTION):
				Input.action_press(move.ACTION)
				retry = t + 1.0
			elif t >= retry and not move._feeding:
				Input.action_release(move.ACTION)
		await frames(1)
	Input.action_release(move.ACTION)
	Input.action_release("surge")
	test.check(ribs >= 0 and rider.strikes > 0 and rider.rides > 0, "Town Egg, growth and both scythe spends")


func hatch() -> void:
	game.sources.egg(499)
	game.prey.flock("hen", lead.position + Vector3.RIGHT * 11.0, 1)[0].infection.bite(100.0, 0.0)


## A mixed Colony on either side of the six-metre limit, then a short
## Surge past two market folk. Staged positions, live Perks and Infection.
func beasts() -> void:
	move.offered = true
	move.choose("scurry")
	lead.god_mode = true
	lead.position = game.squares.take(game)
	await frames(150)
	game.finds.Hourglass.start()
	await frames(24)
	var camera := game.get_viewport().get_camera_3d()
	camera.least_view = 19.0
	camera.snap()
	game.grant_perk("wyrm")
	var wyrm = game.effects.arms.wyrm
	game.grant_perk("fire")
	game.grant_perk("wyrm_hoard")
	game.grant_perk("wyrm")
	test.check(game.stacks == {"wyrm": 1} and not game.effects.amount("wyrm") and not game.sources.accepts(game.perks.wyrm_embers, game.stacks), "Only one Egg, no second green, blue or direct grant")
	var at := lead.position + Vector3.RIGHT * 5.0
	var band = game.crowd.place_band("market", at, 2)
	var victim = game.crowd.recruit(band, at, Vector2.ZERO)
	game.sources.egg(499)
	game.crowd.siege._crush(at, 0.5, 0.0)
	test.check(victim.infection.killed_by == &"town" and game.sources.egg_kills == 499, "Trebuchet does not hatch the Egg")
	var hens: Array = game.prey.flock("hen", at, 2)
	var rooster = game.prey._put("rooster", at, 0.2)
	rooster.infection.bite(8.0, 0.0)
	hens[0].infection.bite(100.0, 0.0)
	test.check(game.sources.egg_kills == 500 and game.effects.amount("wyrm") == 1 and not move.sworn() and not rooster.enraged, "Kill 500 hatches once without swearing")
	hens[1].infection.bite(100.0, 0.0)
	rooster.infection.bite(8.0, 0.0)
	test.check(rooster.enraged and rooster.infection.value == 30.0, "Last hen doubles remaining and maximum Health")
	await frames(3)
	await test.capture_frame("hatchling")
	if "--film-check" in OS.get_cmdline_user_args():
		# The Rooster on clear street: his outburst, then bristling and larger.
		rooster.position = lead.position + Vector3(-6.5, 0.0, 3.0)
		rooster.fury = 0.6
		await frames(2)
		await test.capture_frame("rooster_fury")
		await frames(int(Engine.physics_ticks_per_second * 0.62))
		await test.capture_frame("rooster_raging")
		# The Egg again, for its drawings: rocking, cracked, burst, its shell left.
		wyrm.hatch()
		for still: Array in [[0.30, "egg_whole"], [0.75, "egg_cracked"], [1.10, "egg_burst"], [2.40, "egg_shell"]]:
			while wyrm.hatching < still[0]:
				await frames(1)
			await test.capture_frame(still[1])
	game.grant_perk("wyrm_hoard")
	var sim: ColonySim = game._colony.sim
	var pup := sim.add_rat(true, wyrm.at)
	var far := sim.add_rat(false, wyrm.at + Vector3.RIGHT * 6.1)
	var close := sim.add_rat(false, wyrm.at)
	for i in 39:
		sim.add_rat(false, wyrm.at + Vector3.LEFT)
	test.check(move.slot_state().held == "sacrifice" and move.activate(Vector3.ZERO) and wyrm.held == 1 and not sim.has_rat(close) and sim.has_rat(pup) and sim.has_rat(far), "One tap takes only the nearest Adult")
	Input.action_press(move.ACTION)
	await frames(Engine.physics_ticks_per_second * 2)
	Input.action_release(move.ACTION)
	await frames(1)
	test.check(wyrm.held >= 6 and wyrm.held <= 10, "Held Sacrifice takes several Adults")
	while wyrm.held < 40 and move.activate(Vector3.ZERO):
		pass
	test.check(wyrm.stage == 1, "Forty held grow ribs")
	if "--film-check" in OS.get_cmdline_user_args():
		# Gorging: the jaws open on the rats running in, lumps going down it.
		await frames(int(Engine.physics_ticks_per_second * 0.5))
		await test.capture_frame("wyrm_gorge")
		await frames(int(Engine.physics_ticks_per_second * 0.25))
		await test.capture_frame("wyrm_gorge_late")
	var first: Vector2 = Vector2(wyrm.reach(), wyrm.period())
	for i in 4:
		game.grant_perk("wyrm")
	test.check(first == Vector2(6, 4) and Vector2(wyrm.reach(), wyrm.period()).is_equal_approx(Vector2(10, 2.4)),
			"Five levels lengthen the gout and shorten its wait")
	lead.position += Vector3.RIGHT * 4
	await frames(14)
	await test.capture_frame("wyrm_turn")
	# The ribbed Wyrm slithering after the Lead Rat round a bend (its pieces follow its path).
	if "--film-check" in OS.get_cmdline_user_args():
		for shot in 3:
			lead.position += Vector3.RIGHT.rotated(Vector3.UP, 0.7 * shot) * 2.5
			await frames(10)
			await test.capture_frame("wyrm_slither_%d" % shot)
	game.grant_perk("wyrm_embers")
	var spot: Vector3 = wyrm.at + wyrm.heading * 4.0
	var ember = game.crowd.recruit(game.crowd.place_band("market", spot, 1), spot, Vector2.ZERO)
	game.effects.arms._index()
	wyrm._gout(0)
	var first_burn: float = ember.infection.value
	wyrm._embers(0.36)
	test.check(first_burn > 0 and is_equal_approx(ember.infection.value, 2 * first_burn), "Embers repeat the gout's damage on the ground")
	if "--film-check" in OS.get_cmdline_user_args():
		# A whole breath: the gout at its height, then the street it leaves burning.
		wyrm._ashes.clear()
		wyrm._aim = wyrm.heading
		wyrm.breath = 0.0
		wyrm._frame = 0
		while wyrm.breath >= 0.0 and wyrm.breath < 0.55:
			await frames(1)
		await test.capture_frame("wyrm_gout")
		while wyrm.breath >= 0.0:
			await frames(1)
		await frames(int(Engine.physics_ticks_per_second * 0.3))
		await test.capture_frame("wyrm_embers")
		await frames(int(Engine.physics_ticks_per_second * 1.4))
		await test.capture_frame("wyrm_embers_late")
	game.crowd.leave(ember)
	game.renounce("Bone Wyrm")
	game.grant_perk("wyrm")
	game.sources.colony_kill()
	game.rites.Forsaking.give_up(game, "wyrm")
	test.check(game.sources.egg_kills == 0 and game.open_perk(game.perks.wyrm) and wyrm.held == 40, "Trade returns a fresh Egg and preserves Adults")
	game.grant_perk("wyrm")
	game.sources.egg(499)
	game.sources.colony_kill()
	game.patrons.append("Bone Wyrm")
	var sworn_hatched: bool = move.sworn()
	game.forgo("wyrm")
	test.check(sworn_hatched and not game.burnt.has("wyrm") and game.sources.egg_kills == 0 and wyrm.held == 40
			and not game.effects.amount("wyrm") and game.open_perk(game.perks.wyrm), "Banish returns the hatched Wyrm to an Egg")
	game.grant_perk("wyrm")
	test.check(not move.sworn() and move.slot_state().held != "sacrifice", "A sworn Egg gives back Movement until it hatches")
	game.patrons.erase("Bone Wyrm")
	game.rites.Forsaking.give_up(game, "wyrm")
	game.grant_perk("rider")
	game.grant_perk("hell_follows")
	var rider = game.effects.arms.rider
	at = lead.position + Vector3.RIGHT * 5.0
	band = game.crowd.place_band("market", at, 2)
	var struck = game.crowd.recruit(band, at, Vector2.ZERO)
	var aside = game.crowd.recruit(band, at + Vector3.BACK * 2.0, Vector2.ZERO)
	game.effects.arms._index()
	lead.aim_override = lead.position + Vector3.RIGHT * 8.0
	Input.action_press("surge")
	await frames(24)
	Input.action_release("surge")
	test.check(rider.rides == 1 and struck.fallen and not aside.fallen, "The Rider cuts the pointed line and spares the bystander")
	# On a pad the stick alone Surges and its circle glides out from the Lead Rat; the
	# Rider still rides where the stick points, not the way the Colony walks.
	lead.aim_override = Vector3.INF
	await frames(65)
	test.check(rider.jaw.swallowed == 1, "The jaw swallows the one lethal cut once across both passes")
	var pad: Node = UiKit.settings()
	var device: int = pad.last_device
	pad.last_device = 1    # Device.GAMEPAD
	rider.load_fraction = 1.0
	Input.action_press("aim_up", 1.0)
	await frames(2)
	var ride: Vector3 = game.effects.arms.rider.destination - lead.position
	await frames(Engine.physics_ticks_per_second * 4)
	rider.load_fraction = 1.0
	var near = game.crowd.recruit(game.crowd.place_band("market", lead.position, 1), lead.position + Vector3.LEFT * 3.5, Vector2.ZERO)
	game.effects.arms._index()
	await frames(6)
	test.check(rider.rides == 2 and rider.load_fraction == 1.0 and not near.fallen, "Holding a tilted stick keeps the next load")
	await test.capture_frame("rider_full")
	Input.action_release("aim_up")
	pad.last_device = device
	game._colony.ring_bell(8.0)
	await frames(7)
	test.check(rider.rides == 2 and rider.strikes > 0 and near.fallen, "Guard strikes near the Lead Rat, Bell never rides")
	await test.capture_frame("rider_guard")
	game._colony.bell_left = 0.0
	# Half a load later his blade is red to the middle.
	await frames(int(Engine.physics_ticks_per_second * 1.5))
	await test.capture_frame("rider_half")
	game.renounce("Pale Rider")
	var siege = game.crowd.siege
	var stone: Vector3 = lead.position + Vector3.BACK * 4.0
	camera.snap()
	siege._land({"shot": "boulder", "to": stone, "yaw": 0.0, "zone": null})
	siege._step_stones(0.0)
	await frames(25)
	test.check(game._colony.nav.is_blocked_xy(stone.x, stone.z) and siege.stones.back().has("wall"), "Stone blocks both Colony and Lead Rat")
	await test.capture_frame("stone")
	if "--film-check" in OS.get_cmdline_user_args():
		# Its last moments: it settles into its crack and breaks up.
		siege._step_stones(siege.stones.back().left - siege.CRUMBLE * 0.6)
		await frames(3)
		await test.capture_frame("stone_crumble")
		# Two patches of a volley stand in the street, shot from either side.
		var volleys = game.crowd.volleys
		for side: float in [1.0, -1.0]:
			var patch_at: Vector3 = lead.position + Vector3(3.2 * side, 0.0, -1.2 * side)
			var from := []
			for k in volleys.ARROWS:
				from.append(patch_at + Vector3(14.0 * side, 2.3, -9.0 * side + k))
			volleys._stuck.append({"at": patch_at, "seed": 77 + int(side), "from": from, "left": volleys.LIE})
		await frames(3)
		await test.capture_frame("arrows_standing")
	siege._step_stones(10.0)
	test.check(siege.stones.is_empty() and not game._colony.nav.is_blocked_xy(stone.x, stone.z), "Stone gone at ten seconds")
	test.check(ride.z < -3.0 and absf(ride.x) < -ride.z * 0.5, "On a pad the Rider rides where the stick points at once")


## One live street. Supply the Perks and the people, then use the normal
## Movement input, clocks, births and oath changes.
func colony_check() -> void:
	move.offered = true
	move.choose("scurry")
	game.vigil.on = false
	game.church.next = game.church.ORDER.size()
	game.crowd._next_band = INF
	lead.god_mode = true
	lead.position = game.squares.take(game)
	game._camera.snap()
	await frames(36)
	var colony = game._colony
	var sim: ColonySim = colony.sim
	var hud = game.get_node("HUD")
	var giants = game.effects.arms.giants
	var action: String = move.ACTION
	var hz := Engine.physics_ticks_per_second
	game.grant_perk("pounce")
	var maw = lead.glutton
	lead.aim_override = lead.position + Vector3.RIGHT * 4.0
	var start := lead.position
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	test.check(maw.move == "pounce" and is_equal_approx(move.pounce_max, 3.0), "Movement Pounces on a three-second clock")
	await frames(hz)
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	test.check(lead.position.x > start.x + 3.5 and maw.moves == 1, "Pointed leap lands, second press refused")

	game.grant_perk("bellow")
	game.finds.Hourglass.start()
	var targets := []
	for side in [-1, 1]:
		var at: Vector3 = lead.position + Vector3.RIGHT * 3.0 * side
		var b = game.crowd.place_band("ratters" if side < 0 else "men_at_arms", at, 3)
		for z in [-1, 0, 1]:
			targets.append(game.crowd.recruit(b, at + Vector3.BACK * z * 1.5, Vector2.ZERO))
	var wearer = game.rites.roster.wear(null, game.perks.skin, "Knight", lead.position + Vector3.FORWARD * 3.0)
	var knight = wearer.person
	var positions := targets.map(func(p): return p.position)
	await frames(hz * 3)
	test.check(maw.move != "pounce" and knight.state == knight.POST and knight.infection.value == 0.0
			and targets.all(func(p): return p.state == p.REEL and p.velocity == Vector3.ZERO and is_equal_approx(p.wait, 1.5))
			and targets.map(func(p): return p.position) == positions, "Automatic bellow drops both Bands in place and spares the Knight")
	for person in targets:
		game.crowd.leave(person)
	game.crowd.leave(knight)
	game.rites._unwear(wearer)

	game.grant_perk("wyrm")
	hatch()
	game.grant_perk("wyrm_embers")
	var wyrm = game.effects.arms.wyrm
	await frames(4)
	lead.aim_override = lead.position + Vector3.LEFT * 4.0
	Input.action_press(action)
	await frames(4)
	Input.action_release(action)
	await frames(2)
	test.check(maw.move == "pounce" and move.pounce_left > 2.8 and wyrm.held == 0, "Tap Pounces with both held")
	colony.spawn_adult_at(wyrm.at)
	Input.action_press(action)
	await frames(roundi(0.4 * hz) + 1)
	Input.action_release(action)
	await frames(2)
	test.check(wyrm.held == 1 and move.pounce_left > 0 and move.pounce_left < 2.7, "Hold Sacrifices during Pounce cooldown")
	await test.capture_frame("colony_paired")

	game.effects.apply({"adults_now": 160})
	await test.get_tree().process_frame
	await test.get_tree().process_frame
	test.check(sim.rat_count() == 140 and hud._marks.followers == 140 and hud._marks.cap == 140, "Two blue levels fill to 140 / 140")
	game.renounce("Bone Wyrm")
	game.renounce("Maw King")
	test.check(move.slot_state().held == "scurry" and sim.rat_count() == 100 and colony.follower_cap == 100, "Renounce restores Movement and the baseline cap")
	for i in 3:
		game.grant_perk("crown")
	game.effects.apply({"adults_now": 240})
	var bones: int = game.director.bones
	game.effects.birth(30)
	game.grant_perk("heel")
	test.check(sim.rat_count() == 340 and giants.mass == 20 and game.director.bones == bones, "Only births 321 to 340 feed Giants. Excess grants pay nothing")
	game.sources.sleep("Rat King")
	test.check(colony.follower_cap == 100 and sim.rat_count() == 100, "Wrath cuts the cap")
	game.sources.wake()
	test.check(colony.follower_cap == 340 and sim.rat_count() == 100, "Waking restores places only")
	for id in ["king", "giants_table", "manifest_rat_king"]:
		game.grant_perk(id)
	test.check(colony.follower_cap == 620, "Blue and purple birth Perks earn both raises")
	test.check(giants.king and giants.SPIN == 2.0 and is_equal_approx(giants.PERIOD, 4.88), "Two seconds sawing and the original rest")
	for id in ["press", "numbers", "upgrade_press", "manifest_tide"]:
		game.grant_perk(id)
	game.effects.apply({"adults_now": 1450})
	test.check(sim.rat_count() == 1400 and colony.follower_cap == colony.FOLLOWER_LIMIT, "Living Tide fills to the engine limit")
