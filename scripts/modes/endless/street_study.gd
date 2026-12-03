extends Node
## Opt-in courses inside the live Endless Round. Reuse the probe's kit grants and camera.
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Elite := preload("res://scripts/modes/endless/elites.gd")
var driver: Node
var game: Node
var colony: Colony
var lead: Node3D
var crowd: Node
var errors := 0

func run(probe: Node, course: String) -> void:
	driver = probe
	game = probe.game
	colony = game._colony
	lead = game._rat
	crowd = game.crowd
	lead.bot_mode = false
	lead.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner.set_physics_process(false)
	game.escort_at = INF
	print("STREET_BASE adult_hp=", colony.rat_health, " pup_hp=", colony.pup_health, " meal=", colony.feed_time, " maturity=", colony.pup_maturity)
	if not (colony.rat_health == 2.0 and colony.pup_health == 1.0 and colony.feed_time == 0.75 and colony.pup_maturity == 7.5):
		errors += 1
	await get_tree().create_timer(1.0, false).timeout
	if course == "elites":
		await _elites()
	elif course == "street":
		await _street()
	elif course == "lap":
		await _lap()
	elif course == "blows":
		await _blows()
	elif course == "cohorts":
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--street-builds="):
				var builds: Array = JSON.parse_string(Marshalls.base64_to_utf8(arg.trim_prefix("--street-builds=")))
				for sample: Array in builds:
					for key: String in sample[4]:
						for extra in int(sample[4][key]) - int(game.stacks.get(key, 0)):
							game._chosen(key)
					if sample.size() >= 7:
						lead.swallowed = float(sample[5])
						lead.set_bulk(float(sample[6]))
					await _times(PackedStringArray(["times", str(int(sample[0])), str(int(sample[1]) - 1), str(int(sample[2])), str(int(sample[3]))]))
	elif course.begins_with("times:"):
		await _times(course.split(":"))
	else:
		push_error("Unknown street study " + course)
		errors += 1
	print("STREET_STUDY ", course, " errors=", errors)
	get_tree().quit(errors)

func _stock(adults: int, pups: int, spread := 0.9) -> void:
	for id in colony.sim.rat_ids():
		colony.sim.kill_rat(id)
	colony.sim.flush_events()
	colony._sync_params()
	var total := adults + pups
	for i in total:
		var offset := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * spread * sqrt((i + 1.0) / (adults + pups))
		colony.sim.add_rat((i + 1) * pups / total != i * pups / total, lead.position + offset)
	colony.sim.relayout()
	colony._emit_counts_changed()

func _person(kind: String, at: Vector3) -> Person:
	var band: RefCounted = crowd.new_band(kind)
	band.waiting = 1
	crowd.bands.append(band)
	return crowd.recruit(band, at, Vector2.ZERO)

func _elites() -> void:
	var home := lead.position
	var i := 0
	for kind: String in Elite.KINDS:
		lead.position = home
		_stock(0, 0)
		var perk: PerkDef = game.perks[["swift", "heart", "gorge", "gnaw", "rend", "long_stride", "red_heels", "clear_street"][i]]
		i += 1
		var t: RefCounted = game.rites.wear(null, perk, kind, home + Vector3.RIGHT * 3.2)
		var warned := false
		for frame in 480:
			await get_tree().physics_frame
			if not warned and t.fight.phase == "warning" and t.fight.left < 0.52:
				warned = true
				if DisplayServer.get_name() != "headless":
					await driver._expose(kind + "_warn")
			if t.fight.casts > 0:
				break
		await get_tree().create_timer(0.25, false).timeout
		if DisplayServer.get_name() != "headless":
			await driver._expose(kind + "_land")
		print("STREET_ELITE ", kind, " warned=", warned, " casts=", t.fight.casts,
			" helpers=", t.fight.helpers.living if t.fight.helpers else 0, " dogs=", game.prey.creatures.filter(func(c): return c.has_meta("kennel")).size())
		if not warned or t.fight.casts == 0:
			errors += 1
		var before := int(game.stacks.get(perk.id, 0))
		t.person.infection.gain_cap = 0.0 # Finish the staged cast to exercise its Trophy.
		t.person.infection.bite(100000.0, 0.0)
		await get_tree().create_timer(0.7, false).timeout
		lead.position = t.at
		await get_tree().create_timer(0.4, false).timeout
		if int(game.stacks.get(perk.id, 0)) <= before:
			print("STREET_TROPHY_MISSING ", kind, " state=", t.state, " at=", t.at)
			errors += 1
		for p: Person in crowd.people.duplicate():
			if p.band == t.fight.helpers:
				crowd.leave(p)

	game.rites.paused = false
	game.rites._next = INF
	for minute: int in [1, 3, 6, 9]:
		game.director.elapsed = 62.0 if minute == 1 else minute * 60.0
		for attempt in 6:
			game.rites._next_elite = game.director.elapsed
			game.rites._elites(0.0)
		var worn: int = game.rites.trophies.filter(func(wearer): return not wearer.of_boss and wearer.state == "worn").size()
		print("STREET_ELITES minute=", minute, " worn=", worn)
		if worn != 1 + minute / 3:
			errors += 1

func _times(spec: PackedStringArray) -> void:
	var minute := int(spec[1])
	var weight: float = lead.swallowed
	var bulk: float = lead.bulk
	game.level = int(spec[4])
	crowd.set_physics_process(false) # Stationary, single-target contact trial.
	game.rites.set_physics_process(false)
	game.prey.set_physics_process(false)
	game.set_process(false) # Hold the sampled level between targets.
	for n in get_tree().get_nodes_in_group("townsfolk"):
		n.remove_from_group("townsfolk")
	for kind: String in ["baker", "torch", "Watchman", "Elite"]:
		for body in get_tree().get_nodes_in_group("corpses"):
			body.remove_from_group("corpses") # A previous trial cannot supply this trial with a litter.
		game.director.elapsed = minute * 60.0
		game.effects.apply({})
		Input.action_release("surge")
		_stock(int(spec[2]), int(spec[3]), maxf(1.0, 0.53 * sqrt(float(int(spec[2]) + int(spec[3])))))
		# Let the native Colony find its ordinary standing positions before contact.
		await get_tree().create_timer(2.0, false).timeout
		lead.swallowed = weight
		lead.set_bulk(bulk)
		Input.action_press("surge")
		var at := lead.position + Vector3.RIGHT * 0.85
		var foe: Person
		if kind == "Elite":
			foe = game.rites.wear(null, game.perks.swift, "Miller", at).person
		else:
			var band := "market" if kind == "baker" else "guards" if kind == "Watchman" else "mob"
			foe = _person(band, at)
			foe.role = "baker" if kind == "baker" else foe.role
			while kind == "torch" and foe.prop != "torch":
				crowd.leave(foe)
				foe = _person(band, at)
		lead._bite._cooldown_left = 0.0
		lead._bite._scan_left = 0.0
		# A kill may refill the pooled Crowd node before the next physics frame.
		var death := [false]
		var record_death := func(): death[0] = true
		foe.infection.died.connect(record_death, CONNECT_ONE_SHOT)
		var time := 0.0
		while not death[0] and time < 150.0:
			# Some Perks push directly, even with Crowd movement paused.
			# Keep the measured contact distance constant through the cast.
			if not foe.held and foe.state != Person.AWAY:
				foe.position = lead.position + Vector3.RIGHT * 0.85
				foe.velocity = Vector3.ZERO
			await get_tree().physics_frame
			time += get_physics_process_delta_time()
		print("STREET_TTK ", minute, " ", kind, " ", snappedf(time, 0.01), " dead=", death[0], " bite=", colony.bite_chunk)
		if not death[0]:
			foe.infection.died.disconnect(record_death)
			print("STREET_CONTACT_MISSED state=", foe.state, " held=", foe.held, " position=", foe.position, " lead=", lead.position,
				" infection=", foe.infection.value, " grouped=", foe.is_in_group("townsfolk"), " ticking=", foe.infection.is_physics_processing(), " band=", foe.band.kind)
			errors += 1
			crowd.leave(foe)
	Input.action_release("surge")

func _meal(i: int, at: Vector3) -> Node3D:
	var meal: Node3D = crowd._meals[i]
	meal.position = at
	meal.meals_left = 1
	meal.eaten = false
	meal.age = 0.0
	if not meal.is_in_group("corpses"):
		meal.add_to_group("corpses")
	return meal

func _picture(label: String) -> void:
	if DisplayServer.get_name() != "headless":
		await driver._expose(label)


func _street() -> void:
	var home := lead.position
	for n in get_tree().get_nodes_in_group("townsfolk"):
		if n is Townsperson:
			n.set_physics_process(false)
	game.prey.set_physics_process(false)
	crowd.set_physics_process(false)
	lead._bite.enabled = false
	_stock(1, 1)
	for id in colony.sim.rat_ids():
		var pup := colony.sim.rat_is_pup(id)
		var first := colony.sim.damage_rat(id, 4.0)
		if first != pup or (not first and (colony.sim.rat_hp(id) != 1.0 or not colony.sim.damage_rat(id, 0.25))):
			errors += 1
	_stock(1, 1)
	colony.sim.hit_circles(PackedVector3Array([home, home + Vector3.RIGHT * 0.1]), 2.0, 1.0)
	var survivors := colony.sim.rat_ids()
	var once := survivors.size() == 1 and not colony.sim.rat_is_pup(survivors[0]) and colony.sim.rat_hp(survivors[0]) == 1.0
	print("STREET_OVERLAP one_wound=", once)
	if not once:
		errors += 1
	# Walk an empty lane so an incidental Bite cannot cancel quiet running.
	var bystanders := get_tree().get_nodes_in_group("townsfolk")
	for bystander in bystanders:
		bystander.remove_from_group("townsfolk")
	game.set_process(false)
	var best := 0.0
	var way := "move_right"
	var along := Vector3.RIGHT
	var directions := {"move_right": Vector3.RIGHT, "move_left": Vector3.LEFT, "move_up": Vector3.FORWARD, "move_down": Vector3.BACK}
	for action: String in directions:
		var length := 0.0
		for metres in range(2, 45, 2):
			if not colony.clear_line(home, home + directions[action] * metres):
				break
			length = metres
		if length > best:
			best = length
			way = action
			along = directions[action]
	_stock(24, 0)
	Input.action_press(way)
	await get_tree().create_timer(clampf(best / 8.5, 2.5, 5.0), false).timeout
	var minimum := Vector2(INF, INF)
	var maximum := -minimum
	for id in colony.sim.rat_ids():
		var offset := colony.sim.rat_position(id) - lead.position
		var point := Vector2(offset.dot(along), offset.dot(along.cross(Vector3.UP)))
		minimum = minimum.min(point)
		maximum = maximum.max(point)
	var extent := maximum - minimum
	print("STREET_FILE length=", extent.x, " width=", extent.y, " pace=", lead.street_pace(), " moved=", lead.position.distance_to(home))
	if lead.quiet_time < 2.0 or extent.x < 2.0 * extent.y:
		errors += 1
	await _picture("quiet_file")
	Input.action_release(way)
	for bystander in bystanders:
		if is_instance_valid(bystander) and bystander.is_inside_tree():
			bystander.add_to_group("townsfolk")
	game.set_process(true)
	lead.position = home
	lead.velocity = Vector3.ZERO
	_stock(0, 0)
	Input.action_press("surge")
	await get_tree().create_timer(0.2, false).timeout
	print("STREET_PACE surge=", lead.street_pace())
	Input.action_release("surge")
	await get_tree().create_timer(2.2, false).timeout
	print("STREET_PACE quiet=", lead.street_pace())
	if not is_equal_approx(lead.street_pace(), 1.35):
		errors += 1
	for id in ["swift", "long_stride", "clear_street", "red_heels"]:
		game._chosen(id)
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.hit(1.0)
	print("STREET_PACE wounded=", lead.street_pace(), " base=", lead.max_speed)
	var p := _person("market", home + Vector3.RIGHT * 2.8)
	await get_tree().physics_frame
	await get_tree().physics_frame
	p.infection.bite(10000, 0)
	if lead.burst_left <= 0.0:
		errors += 1
	print("STREET_PACE kill=", lead.street_pace())
	game._chosen("gorge")
	game._chosen("second_helping")
	print("STREET_FEED meal=", colony.feed_time, " between=", colony.breed_cooldown)
	if not is_equal_approx(colony.feed_time, 0.63) or not is_equal_approx(colony.breed_cooldown, 0.4):
		errors += 1
	lead.god_mode = true
	home = lead.position
	var other := _meal(6, home + Vector3.LEFT * 3.2)
	var meal := _meal(1, home + Vector3.RIGHT * 2.3)
	for frame in 180:
		await get_tree().physics_frame
		if other.eaten and meal.eaten:
			break
	print("STREET_FEED positions=", lead.position, " home=", home, " speed=", lead.velocity.length(), " feeding=", lead.is_feeding, " timer=", lead._feed_left)
	print("STREET_FEED standing=", meal.eaten, " burst_left=", lead.burst_left, " pups=", colony.sim.pup_count())
	if not meal.eaten or not other.eaten:
		errors += 1
	await _picture("gorge")
	game._chosen("pup_table")
	_stock(0, 1)
	var pup := colony.sim.rat_ids()[0]
	var pup_at := home + Vector3.RIGHT * 4.1
	colony.sim.set_rat_position(pup, pup_at)
	var near_pup := _meal(2, pup_at)
	for frame in 245:
		await get_tree().physics_frame
		if not colony.sim.rat_ids().has(pup) or not colony.sim.rat_is_pup(pup):
			break
	var mature := colony.sim.rat_ids().has(pup) and not colony.sim.rat_is_pup(pup)
	print("STREET_FEED pup_ate=", near_pup.eaten, " mature=", mature, " live=", colony.sim.rat_count())
	if not near_pup.eaten or not mature:
		errors += 1
	# Walk over the same meal, then repeat with the touch Perk.
	_stock(0, 0)
	Input.action_press("move_right")
	await get_tree().create_timer(0.35, false).timeout
	for touch in [false, true]:
		if touch:
			game._chosen("touch")
		var snack := _meal(4, lead.position)
		await get_tree().physics_frame
		await get_tree().physics_frame
		print("STREET_TOUCH perk=", touch, " eaten=", snack.eaten, " speed=", lead.velocity.length())
		if snack.eaten != touch or lead.velocity.length() < lead.feed_max_speed:
			errors += 1
	Input.action_release("move_right")
	lead.position = home
	lead.velocity = Vector3.ZERO
	var guard := _person("guards", home + Vector3.FORWARD * 2.5)
	var plated := guard.infection.gain_multiplier
	guard.infection.bite(30.0 / plated, 0)
	crowd.set_physics_process(true)
	await get_tree().create_timer(0.12, false).timeout
	await _picture("watch_plate")
	guard.infection.bite(23.0 / plated, 0)
	await get_tree().create_timer(0.12, false).timeout
	await _picture("watch_shed")
	var resident: Townsperson = game._spawner.person_scene.instantiate()
	resident.setup(preload("res://data/townsfolk/club_guard.tres"), null)
	game.add_child(resident)
	resident.position = lead.position + Vector3.FORWARD * 2.8
	var uniform := resident.is_in_group("plated_residents")
	resident._infection.bite(55.0 / resident._infection.gain_multiplier, 0)
	print("STREET_RESIDENT plated=", uniform, " shed=", not resident.is_in_group("plated_residents"))
	if not uniform or resident.is_in_group("plated_residents"):
		errors += 1
	resident.queue_free()
	print("STREET_PLATE marked=", guard.bitten_at >= 0.0, " shed=", not guard.infection.has_meta("plated"), " gain=", guard.infection.gain_multiplier / plated)
	if guard.bitten_at < 0.0 or guard.infection.has_meta("plated") or not is_equal_approx(guard.infection.gain_multiplier / plated, 5.0 / 3.0):
		errors += 1
	crowd.set_physics_process(false)
	var arms: Node = game.effects.arms
	var well: RefCounted = arms.well
	var t: RefCounted = game.rites.wear(null, game.perks.swift, "Miller", home + Vector3.RIGHT * 4.0)
	arms.place([t.person])
	game._chosen("deep")
	var found_water := false
	for chunk: Node in game.chunks.values():
		var spots: Array = well.WATERS.get(chunk.kind, [])
		if spots.is_empty() or chunk.kind == "alley":
			continue
		var spot: Vector2 = spots[0]
		found_water = true
		var water: Vector3 = chunk._spot(spot.x, spot.y)
		lead.position = water
		var person := _person("market", water + Vector3.RIGHT * 4.0)
		arms.place([person])
		well._take(water, well.reach(), 0)
		print("STREET_WELL source=", chunk.kind, " held=", person.held)
		await _picture("water_limb")
		if not person.held:
			errors += 1
		break
	if not found_water:
		errors += 1
	var dry := home
	for chunk: Node in game.chunks.values():
		var at: Vector3 = chunk._spot(0, 0)
		lead.position = at
		if not well.source(at).is_finite():
			dry = at
			break
	lead.position = dry
	t.person.position = dry + Vector3.RIGHT * 4.0
	arms.place([t.person])
	for stack in range(1, 5):
		if stack > 1:
			game._chosen("deep")
		var before: int = arms.grabs.count()
		t.person.position = dry + Vector3.RIGHT * (9.5 if stack == 4 else 4.0)
		arms.place([t.person])
		well._take(dry, well.reach(), 0)
		var cast: bool = arms.grabs.count() > before
		print("STREET_WELL stack=", stack, " dry_cast=", cast, " held=", t.person.held, " radius=", well.reach())
		if cast != (stack >= 3) or t.person.held:
			errors += 1
	arms.grabs.tick(0.8)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("STREET_WELL elite_infection=", t.person.infection.value)
	if t.person.infection.value <= 0:
		errors += 1
	var boss: Node3D = game.hunters.SCENES.executioner.instantiate()
	game.add_child(boss)
	boss.position = dry + Vector3.LEFT * 5.0
	boss.infection.ward_left = 0.0
	boss.set_physics_process(false)
	var from := boss.position
	arms.place([boss])
	well._take(dry, well.reach(), 0)
	arms.grabs.tick(0.8)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("STREET_WELL boss_infection=", boss.infection.value, " moved=", from.distance_to(boss.position))
	if boss.infection.value <= 0 or from.distance_to(boss.position) > 0.01:
		errors += 1

	arms.transform_into("drowned")
	var edge := _person("market", dry + Vector3.RIGHT * 10.1)
	var inside := _person("market", dry + Vector3.FORWARD * 9.9)
	var foe_gain: float = t.person.infection._pending
	var boss_gain: float = boss.infection._pending
	arms.titan.god._pull([t.person, boss, edge, inside], dry, 12.0, 4)
	print("STREET_DROWNED inside=", inside.held, " outside=", edge.held, " elite_held=", t.person.held,
		" elite_hit=", t.person.infection._pending > foe_gain, " boss_hit=", boss.infection._pending > boss_gain)
	if not inside.held or edge.held or t.person.held or t.person.infection._pending <= foe_gain or boss.infection._pending <= boss_gain:
		errors += 1


## Two ten-second laps at the previous round's density, without a raid interruption.
func _lap() -> void:
	var window := get_window()
	window.content_scale_size = Vector2i(1920, 1080)
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var viewport := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	game.director.elapsed = 1200.0
	game.rites.paused = false
	game.rites._next = INF
	_stock(999, 0, 10.0)
	game._camera.snap()
	while game.active != null or not game.pending.is_empty() or game.worker.is_started():
		await get_tree().process_frame
	for kind in ["market", "mob", "guards", "pilgrims"]:
		crowd.send(kind, 28)
	# The probe fills real Bands at navigable positions around the camera.
	var clock := 0.0
	var refill := 0.0
	var previous := Time.get_ticks_usec()
	var samples: Array[float] = []
	var gpu := 0.0
	var physics := 0.0
	var process_ms := 0.0
	var stream_us := 0.0
	var calls := 0
	var primitives := 0
	var onscreen := 0
	var crowd_us := 0.0
	var colony_us := 0.0
	var sum := 0.0
	var crowd_sum := 0
	var rat_sum := 0
	var way := ""
	while clock < 25.0:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var dt := (now - previous) / 1000000.0
		previous = now
		clock += dt
		refill -= dt
		if refill <= 0.0:
			refill = 0.5
			for i in maxi(0, 999 - colony.sim.rat_count()):
				colony.sim.add_rat(false, lead.position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * 1.5)
			colony._emit_counts_changed()
			for i in 32:
				if crowd.count() >= 384:
					break
				driver._fill_street()
		if clock < 5.0:
			continue
		var action: String = ["move_right", "move_down", "move_left", "move_up"][int((clock - 5.0) / 2.5) % 4]
		if action != way:
			if way != "":
				Input.action_release(way)
			Input.action_press(action)
			way = action
		samples.append(dt)
		sum += dt
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
		physics += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		process_ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		stream_us += game.stream_us
		calls += int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		primitives += int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		if samples.size() % 60 == 1:
			onscreen = crowd.people.filter(func(p): return crowd.in_sight(p.position, 0.0)).size()
		crowd_us += crowd.last_us
		colony_us += game._colony.step_us
		crowd_sum += crowd.count()
		rat_sum += colony.sim.rat_count()
	Input.action_release(way)
	print("STREET_RENDER process_ms=", snappedf(process_ms / samples.size(), 0.1), " stream_us=", int(stream_us / samples.size()), " draws=", calls / samples.size(), " triangles=", primitives / samples.size(), " visible_sample=", onscreen, " vsync=", DisplayServer.window_get_vsync_mode(), " low_processor=", OS.low_processor_usage_mode)
	samples.sort()
	print("STREET_LAP frames=", samples.size(), " fps=", snappedf(samples.size() / sum, 0.01),
		" p95_ms=", snappedf(samples[int(samples.size() * 0.95)] * 1000.0, 0.01),
		" followers_mean=", rat_sum / samples.size(), " crowd_mean=", crowd_sum / samples.size(),
		" gpu_mean_ms=", snappedf(gpu / samples.size(), 0.1), " physics_mean_ms=", snappedf(physics * 1000 / samples.size(), 0.1),
		" colony_mean_us=", int(colony_us / samples.size()), " crowd_mean_us=", int(crowd_us / samples.size()), " camera=", game._camera.size, " viewport=", get_viewport().get_texture().get_size())


func _blows() -> void:
	crowd.set_physics_process(false)
	game.prey.set_physics_process(false)
	var home := lead.position
	for name_: String in ["Executioner", "Archangel"]:
		lead.position = home
		_stock(36, 24)
		var before := colony.sim.rat_count()
		if name_ == "Executioner":
			var hunter: Node3D = game.hunters.SCENES.executioner.instantiate()
			game.add_child(hunter)
			hunter.position = home - Vector3.RIGHT * 2.2
			hunter.heading = Vector3.RIGHT
			hunter.enter("arc", 1.1)
			hunter.advance(lead)
			await _picture("axe_blow")
			hunter.queue_free()
		else:
			game.church.spawn("archangel")
			while game.church.page.waiting():
				await get_tree().process_frame
			lead.position = home
			_stock(36, 24) # Fresh formation after the boss entrance.
			var angel: Node3D = game.church.active.archangel
			angel.position = home - Vector3.RIGHT * 3.0
			angel._aim_strike()
			angel._strike()
			game.church.set_physics_process(false)
			await _picture("angel_blow")
		var lost := before - colony.sim.rat_count()
		var hurt := 0
		for id in colony.sim.rat_ids():
			if colony.sim.rat_hp(id) < (colony.pup_health if colony.sim.rat_is_pup(id) else colony.rat_health):
				hurt += 1
		lead.position = home
		lead.velocity = Vector3.ZERO
		lead._knock_left = 0.0
		lead._breed_left = 0.0
		lead._feed_left = colony.feed_time
		for i in lost:
			_meal(i, home + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * 2.6)
		var time := 0.0
		while colony.sim.rat_count() < before and time < 12.0:
			await get_tree().physics_frame
			time += get_physics_process_delta_time()
		print("STREET_RECOVERY ", name_, " lead=", lead.position, " home=", home, " speed=", lead.velocity.length(), " feeding=", lead.is_feeding, " paused=", get_tree().paused)
		print("STREET_BLOW ", name_, " start=", before, " lost=", lost, " wounded=", hurt, " feed=", snappedf(time, 0.01), " final=", colony.sim.rat_count())
		await _picture(name_ + "_fed")
		if lost == 0 or colony.sim.rat_count() < before:
			errors += 1
