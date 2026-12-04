extends RefCounted
## Scripted controls on the live Round. Shorten downtime between attempts and
## sample loaded town cells. Every traversal runs the production physics steps.
var test: Node
var game: Node
var lead: CharacterBody3D
var move: RefCounted
var dice := RandomNumberGenerator.new()

func exercise(host: Node) -> void:
	test = host
	game = host.scene
	lead = game._rat
	move = game.rites.movement
	dice.seed = 413
	game.next_hand = INF
	game._spawner.set_physics_process(false)
	game._spawner.set_process(false)
	if "--street-laps" in OS.get_cmdline_user_args():
		await street_laps()
		return
	var cam := game.get_viewport().get_camera_3d()
	cam.least_view = 70.0
	cam.snap()
	lead.god_mode = true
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

## Reproduce the playtest-three reference separately from the continuous gate stress course.
## Two ten-second squares, a settled 45 m view and a half-second population top-up.
func street_laps() -> void:
	test.check(DisplayServer.get_name() != "headless", "Street timing requires the rendered Round")
	if DisplayServer.get_name() == "headless":
		return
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
	while Time.get_ticks_msec() - began < 20000:
		await RenderingServer.frame_post_draw
		if Time.get_ticks_msec() >= next_stock:
			stock_street(stock)
			next_stock = Time.get_ticks_msec() + 500
		if Time.get_ticks_msec() - began >= 2500 and game.pending.is_empty() and not game.active and game.crowd.count() >= 384:
			break
	test.check(game.active == null and game.pending.is_empty() and game.crowd.count() >= 384, "Reference street settled and populated")
	var pixels := game.get_viewport().get_texture().get_size()
	test.check(pixels == Vector2(1920, 1080), "Reference render target %s" % pixels)
	test.check(absf(camera.size - 45.0) < 0.1, "Reference camera %.2f m" % camera.size)
	var directions := [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD]
	for lap in 2:
		var origin_metres: float = game.distance
		var times: Array[float] = []
		var start := Time.get_ticks_usec()
		var previous := start
		var next_topup := start
		var shown := 0
		var samples := 0
		var step := -1
		while previous - start < 10000000:
			stock_followers(stock)
			var heading := mini(3, floori((previous - start) / 2500000.0))
			if step != heading:
				steer(directions[heading])
				step = heading
			if previous >= next_topup:
				stock_street(stock)
				for person: Node3D in game.crowd.people:
					shown += int(game.crowd.in_sight(person.position))
				samples += 1
				next_topup += 500000
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			times.append((now - previous) / 1000.0)
			previous = now
		times.sort()
		print("RITES_STREET rites=%s lap=%d frames=%d wall_ms=%.2f fps=%.2f p95_ms=%.2f followers=%d crowd=%d visible_mean=%.1f metres=%.1f sites=%d primitives=%d draws=%d" % [sites_on, lap + 1, times.size(), (previous - start) / 1000.0, times.size() * 1000000.0 / (previous - start), times[floori((times.size() - 1) * 0.95)], game._colony.sim.rat_count(), game.crowd.count(), float(shown) / samples, game.distance - origin_metres, game.rites.sites.size(), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	steer(Vector3.ZERO)
	RenderingServer.frame_pre_draw.disconnect(keep_view)
	stock.free()

func stock_street(stock: Node) -> void:
	stock_followers(stock)
	for attempt in 30:
		if game.crowd.count() >= 384:
			break
		stock._fill_street()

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
			street(s, Vector3.BACK * 29)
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
				street(s, Vector3.BACK * 29)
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
		var paid_ids := []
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
				var adults: int = game._colony.adult_count
				Input.action_press("door")
				await frames(58)
				Input.action_release("door")
				for rat: Dictionary in rites._given:
					paid_ids.append(rat.id)
				print("OFFERING adults=", adults, " price=", s.price, " enrolled=", paid_ids.size())
				for i in 5:
					await frames(28)
					await test.capture_frame("altar_sacrifice_" + str(i))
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
		if kind == "altar":
			test.check(paid_ids.size() == s.price and paid_ids.all(func(id): return not game._colony.sim.has_rat(id)), "Every named Adult sacrificed")
		if kind == "gallows":
			test.check(s.shown >= rites.CURSED_COUNT, "Reached the marked Gallows thresholds")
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
		test.check(game.picker.visible, kind + " reward collected on foot")
		if not game.picker.visible:
			return
		var picked: PerkDef = game.picker.offers[0]
		if kind == "gallows":
			test.check(picked.rarity_name() == rites.rarity(s), "Gallows pays earned rarity")
		game.picker.select(picked.id)
		await test.wait_seconds(1.0)
		test.check(rites.taken[kind] == before + 1 and (game.burnt.has(picked.id) if kind == "bonfire" else game.stacks.has(picked.id)), kind + " pays exactly once")
		print("QUEST ", kind, " completed=", rites.taken[kind], " observed_s=", snappedf(elapsed, 0.1), " counted=", s.shown, " reward=", picked.title)
