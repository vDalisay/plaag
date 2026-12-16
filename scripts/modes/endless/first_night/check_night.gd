extends RefCounted
## The First Night's checks (docs/adr/0013), headless:
##   ./tests/run_tests.ps1 -Check endless -TimeoutSeconds 400 -Arguments @('--endless-check', '--first-night=0', '--first-night-check')
## plays the night through from the tree to the gate with a scripted hand on the
## Lead Rat (it is set beside what it must reach, and the picks are made), and checks
## each lesson's line, hand, growth and pay. With --first-night-check=death it starts
## at the Drunkard, lets the Lead Rat die and checks the way down to the Nest.
## With --first-night-film (rendered, from --first-night=7) it also keeps stills of
## the gate's yard and fight in PLAAG_TEST_ROOT/first_night/.

const FirstNight := preload("res://scripts/modes/endless/first_night/first_night.gd")
const Prey := preload("res://scripts/modes/endless/prey.gd")

static func exercise(flow: Node, scene: Node) -> void:
	var night: Node = scene.first_night
	flow.check(night != null, "Night: the Round is the First Night")
	if night == null:
		return
	flow.check(str(scene.area_id) == FirstNight.AREA, "Night: built of the Countryside (%s)" % scene.area_id)
	flow.check(not bool(scene.vigil.on) and scene._spawner.process_mode == Node.PROCESS_MODE_DISABLED and bool(scene.rites.paused),
		"Night: Vigilance, the Spawner and the rites are quiet")
	var off_road := 0
	for at: Vector2i in scene.chunks:
		if not night.on_road(at):
			off_road += 1
	flow.check(off_road == 0 and scene.chunks.size() > 0, "Night: only the road's streets are built (%d built, %d off it)" % [scene.chunks.size(), off_road])
	if "--first-night-check=death" in OS.get_cmdline_user_args():
		await _death(flow, scene, night)
		return
	await _walk_through(flow, scene, night)


## Until `done` holds or `most` seconds pass; true when it held.
## Game seconds, so a rendered run at 165 fps does not spend its budget faster than a
## headless one at a fixed 30.
static func _until(flow: Node, done: Callable, most: float) -> bool:
	var left := most
	while not done.call():
		await (Engine.get_main_loop() as SceneTree).process_frame
		left -= flow.get_process_delta_time()
		if left <= 0.0:
			return false
	return true


static func _put(scene: Node, at: Vector3) -> void:
	var lead: Node3D = scene._rat
	lead.global_position = Vector3(at.x, 0.0, at.z)
	lead.velocity = Vector3.ZERO


## Sets the Lead Rat on whatever of `kinds` is nearest, until `done` holds.
static func _hunt(flow: Node, scene: Node, kinds: Array, done: Callable, most: float) -> bool:
	var left := most
	while not done.call():
		var best: Node3D = null
		for c: Node3D in scene.prey.creatures:
			if c.kind in kinds and c.state != Prey.AWAY and (best == null or c.position.distance_to(scene._rat.position) < best.position.distance_to(scene._rat.position)):
				best = c
		if best != null:
			_put(scene, best.position - scene._rat._bite.swipe_side * 0.3)
		await flow.wait_seconds(0.25)
		left -= 0.25
		if left <= 0.0:
			return false
	return true


static func _hand(flow: Node, scene: Node, ids: Array, label: String) -> void:
	var up: bool = await _until(flow, func() -> bool: return scene.picker.visible, 30.0)
	flow.check(up, "%s: the hand is dealt" % label)
	if not up:
		return
	var dealt: Array = []
	for card: Variant in scene.picker.offers:
		dealt.append(str(card.id))
	flow.check(dealt == ids, "%s: the fixed cards %s (dealt %s)" % [label, str(ids), str(dealt)])
	await flow.wait_seconds(0.6)
	scene.picker.select(ids[0])
	await _until(flow, func() -> bool: return not scene.picker.visible, 6.0)
	flow.check(int(scene.stacks.get(ids[0], 0)) >= 1 or str(scene.rites.movement.held) == ids[0], "%s: %s taken" % [label, ids[0]])


static func _walk_through(flow: Node, scene: Node, night: Node) -> void:
	var lead: Node3D = scene._rat
	lead.god_mode = true
	var wallet_before: int = Run.bones
	if night.lesson == FirstNight.GATE:
		# Started at the gate (--first-night=7): the fight alone, for tuning him.
		await _gate(flow, scene, night)
		return
	# 1. Under the tree.
	flow.check(night.lesson == FirstNight.TREE and absf(lead.drawn_size - 0.35) < 0.01, "Tree: the Lead Rat starts tiny under the tree")
	await flow.wait_seconds(1.0)
	flow.check(night.line.said() == "Walk", "Tree: the line says Walk (%s)" % night.line.said())
	_put(scene, lead.global_position + Vector3(7.0, 0.0, 0.0))
	await _until(flow, func() -> bool: return night.line.said().begins_with("Run into"), 5.0)
	var eaten: int = scene.prey.eaten
	flow.check(await _hunt(flow, scene, ["pigeon", "chick"], func() -> bool: return night.lesson > FirstNight.TREE, 60.0),
		"Tree: three small ones pounced on (%d)" % (int(scene.prey.eaten) - eaten))
	# 2. The hen, her Feed, the first hand, the first jump, the cat.
	await _hunt(flow, scene, ["hen"], func() -> bool: return int(scene.prey.kinds_eaten.get("hen", 0)) > 0, 40.0)
	flow.check(int(scene.prey.kinds_eaten.get("hen", 0)) > 0, "Hen: killed")
	await _until(flow, func() -> bool: return night.line.said().begins_with("Stand still"), 5.0)
	var meal: Node3D = night._meal_near(lead.global_position, "hen", 10.0)
	if meal != null:
		_put(scene, meal.global_position)
	await _hand(flow, scene, FirstNight.HANDS[FirstNight.HEN], "Hen")
	await _until(flow, func() -> bool: return absf(lead.drawn_size - 0.55) < 0.01, 5.0)
	flow.check(absf(lead.drawn_size - 0.55) < 0.01, "Hen: the first growth jump (%.2f)" % lead.drawn_size)
	flow.check(await _hunt(flow, scene, ["cat"], func() -> bool: return night.lesson > FirstNight.HEN, 60.0), "Hen: the cat killed")
	# 3. Scraps.
	var bones: int = scene.director.bones
	await flow.wait_seconds(0.5)
	for s: Node in scene.get_children():
		if s is Scrap:
			_put(scene, (s as Node3D).global_position)
			await flow.wait_seconds(0.5)
	flow.check(await _until(flow, func() -> bool: return night.lesson > FirstNight.SCRAPS, 20.0), "Scraps: all taken (Bones %d -> %d)" % [bones, int(scene.director.bones)])
	# 4. The Drunkard.
	await _until(flow, func() -> bool: return night.drunkard != null, 5.0)
	var drunk: Node3D = night.drunkard
	flow.check(drunk != null and not drunk.dead and bool(lead.no_litters), "Drunkard: asleep in the road, no litters yet")
	if _filming():
		_put(scene, drunk.global_position + Vector3(-3.9, 0.0, 1.3))
		await flow.wait_seconds(1.0)
		await _shot(scene, "asleep")
	# Approach on foot, then hold the last side for all four Swipes.
	_put(scene, drunk.global_position + Vector3.LEFT * 2.6)
	Input.action_press("move_right")
	await flow.wait_seconds(0.25)
	Input.action_release("move_right")
	await _until(flow, func() -> bool: return drunk.dead, 8.0)
	flow.check(drunk.dead and drunk._bites == drunk.SWIPES, "Drunkard: dies to the Lead Rat's Swipes (%d)" % drunk._bites)
	_put(scene, drunk.corpse.global_position if drunk.corpse else drunk.global_position)
	flow.check(await _until(flow, func() -> bool: return drunk.meals_left() <= 0, 40.0), "Drunkard: gorged on")
	flow.check(int(scene._colony.pup_count) + int(scene._colony.adult_count) >= 7, "Drunkard: a litter born (%d pups, %d adults)" % [int(scene._colony.pup_count), int(scene._colony.adult_count)])
	flow.check(await _until(flow, func() -> bool: return int(scene._colony.pup_count) == 0 and int(scene._colony.adult_count) >= 7, 15.0), "Drunkard: the Pups Mature (%d adults)" % int(scene._colony.adult_count))
	await _until(flow, func() -> bool: return night.line.said().begins_with("Walk"), 8.0)
	for k in 8:
		_put(scene, lead.global_position + Vector3(2.5, 0.0, 0.0))
		await flow.wait_seconds(0.3)
	flow.check(await _until(flow, func() -> bool: return night.lesson > FirstNight.DRUNKARD, 10.0), "Drunkard: Follow walked")
	flow.check(absf(lead.drawn_size - 0.74) < 0.01, "Drunkard: the second growth jump (%.2f)" % lead.drawn_size)
	# 5. Surge on the pig and the dog.
	await _until(flow, func() -> bool: return night.line.said().begins_with("Hold"), 6.0)
	flow.check(await _surge_at(flow, scene, "pig", func() -> bool: return int(scene.prey.kinds_eaten.get("pig", 0)) > 0, 60.0), "Surge: the pig killed by the Adults sent")
	Input.action_release("surge")
	lead.aim_override = Vector3.INF
	flow.check(await _surge_at(flow, scene, "dog", func() -> bool: return night.line.said() == "" or scene.picker.visible, 70.0), "Surge: the stray dog killed")
	Input.action_release("surge")
	lead.aim_override = Vector3.INF
	await _hand(flow, scene, FirstNight.HANDS[FirstNight.SURGE], "Surge")
	# 6. The Movement hand and the charging dog.
	await _hand(flow, scene, FirstNight.MOVES, "Move")
	# The dog waits ahead on the road until approached. Move within its
	# notice, trigger Scurry on the warning and take the opening to Swipe.
	for attempt in 3:
		if night.lesson != FirstNight.MOVE:
			break
		await _until(flow, func() -> bool: return night.lesson != FirstNight.MOVE or scene.prey.creatures.any(func(c): return c.kind == "dog" and c.has_meta("kennel")), 4.0)
		for dog in scene.prey.creatures:
			if dog.kind != "dog" or not dog.has_meta("kennel"):
				continue
			_put(scene, dog.position + Vector3.LEFT * 4.8)
			await _until(flow, func() -> bool: return night.lesson != FirstNight.MOVE or not is_instance_valid(dog) or dog.state == Prey.STARTLE, 4.0)
			Input.action_press("move_right")
			Input.action_press("endless_movement")
			await flow.wait_seconds(0.45)
			Input.action_release("endless_movement")
			Input.action_release("move_right")
			await flow.wait_seconds(1.0)
			break
	flow.check(await _until(flow, func() -> bool: return night.lesson > FirstNight.MOVE, 8.0), "Move: dodge the leaps or defeat the dog")
	# 7. The farmstead and Rage.
	var fired: int = scene.rage.fired
	_put(scene, Vector3(200.0, 0.0, FirstNight.ROAD_Z))
	flow.check(await _until(flow, func() -> bool: return night.line.said().begins_with("Rage"), 30.0), "Farm: Rage comes up")
	Input.action_press("rage")
	await flow.wait_seconds(0.3)
	Input.action_release("rage")
	flow.check(int(scene.rage.fired) > fired, "Farm: Rage fired")
	await _farm(flow, scene, night)
	await _hand(flow, scene, FirstNight.HANDS[FirstNight.FARM], "Farm")
	flow.check(await _until(flow, func() -> bool: return night.lesson == FirstNight.GATE and absf(lead.drawn_size - 1.0) < 0.01, 6.0), "Farm: full size")
	# 8. The Gatewarden.
	await _gate(flow, scene, night)
	flow.check(Run.bones - wallet_before >= FirstNight.PURSE + FirstNight.WARDEN_PURSE, "Pay: the night's Bones went to the wallet (%d)" % (Run.bones - wallet_before))
	flow.check(Run.night_paid.size() == FirstNight.LESSONS, "Pay: every lesson paid once (%s)" % str(Run.night_paid))


static func _gate(flow: Node, scene: Node, night: Node) -> void:
	await _shot(scene, "road")
	# The Mauled first: his page taken, its Perk dealt.
	flow.check(await _until(flow, func() -> bool: return is_instance_valid(night.mauled), 10.0), "Gate: the Mauled lies below the gate")
	var dead: Node3D = night.mauled
	if dead != null:
		if _filming():
			_put(scene, dead.global_position + Vector3(-3.5, 0.0, 2.2))
			await flow.wait_seconds(2.5)
			await _shot(scene, "mauled")
		_put(scene, dead.call("page_at"))
		flow.check(await _until(flow, func() -> bool: return bool(dead.taken), 6.0), "Gate: his page taken by walking over it")
		await _hand(flow, scene, [FirstNight.Mauled.PERK], "Gate")
	if _filming():
		_put(scene, Vector3(night.yard.gate_x() - 5.0, 0.0, night.yard.wall_z() + 4.0))
		await flow.wait_seconds(7.0)
		await _shot(scene, "wall")
	_put(scene, Vector3(night.yard.yard_x() + 10.0, 0.0, FirstNight.ROAD_Z))
	flow.check(await _until(flow, func() -> bool: return is_instance_valid(night.warden), 10.0), "Gate: the Gatewarden comes")
	flow.check(night.yard.raining, "Gate: it rains in the yard")
	await flow.wait_seconds(1.2)
	await _shot(scene, "entrance")
	var warden: Node3D = night.warden
	if warden != null:
		await _pounce(flow, scene, warden)
		await _fight(flow, scene, warden)
	if warden != null and is_instance_valid(warden) and bool(warden.is_beaten):
		await _gorge(flow, scene, night, warden)
	# A page the game holds up meanwhile (an Abomination's waking) is passed as a
	# player passes it: any key.
	var opened := false
	for i in 80:
		if bool(night.yard.gate_open):
			opened = true
			break
		var awake: Node = scene.get("awakening")
		if awake != null and bool(awake.call("playing")):
			print("CHECK gate: an awakening holds the page")
			awake.call("_finish")
		await flow.wait_seconds(0.25)
	flow.check(opened, "Gate: the gate opens")
	flow.check(not night.yard.raining, "Gate: the rain stops")
	if _filming():
		_put(scene, Vector3(night.yard.gate_x() + 1.0, 0.0, night.yard.wall_z() + 4.0))
		await flow.wait_seconds(7.0)
		await _shot(scene, "open")
		# Under the gate's arch, short of through it: its red line hatched with ink.
		_put(scene, Vector3(night.yard.gate_x(), 0.0, night.yard.wall_z() - 1.0))
		await flow.wait_seconds(1.2)
		await _shot(scene, "under_arch")
		# Behind the yard's wall, off the gate: hidden but for its line, hatched dark.
		_put(scene, Vector3(night.yard.gate_x() + 9.0, 0.0, night.yard.wall_z() - 2.0))
		await flow.wait_seconds(0.4)
		await _shot(scene, "behind_wall")
		# Walked along behind the wall and past the arch, a still at each drawing: where
		# the wall covers it only its line shows, hatched (lead_outline.gdshader).
		for i in 36:
			_put(scene, Vector3(night.yard.gate_x() + 9.0 - 0.5 * i, 0.0, night.yard.wall_z() - 1.5))
			scene._rat.velocity = Vector3.LEFT * 6.0
			await flow.wait_seconds(1.0 / 12.0)
			await _shot(scene, "walk_%02d" % i)
		# The road's dead, before going through: a still at each.
		for x: float in [34.0, 64.0, 100.0, 126.0, 152.0, 188.0, 214.0]:
			_put(scene, Vector3(x, 0.0, FirstNight.ROAD_Z))
			await flow.wait_seconds(1.6)
			await _shot(scene, "road_%d" % int(x))
	_put(scene, Vector3(night.yard.gate_x(), 0.0, night.yard.wall_z() - 3.0))
	flow.check(await _until(flow, func() -> bool: return Run.first_night_done, 6.0), "Gate: through the gate, the night is done")
	await _shot(scene, "through")


static func _surge_at(flow: Node, scene: Node, kind: String, done: Callable, most: float) -> bool:
	var lead: Node3D = scene._rat
	var left := most
	while not done.call():
		var best: Node3D = null
		for c: Node3D in scene.prey.creatures:
			if c.kind == kind and c.state != Prey.AWAY:
				best = c
		if best != null:
			_put(scene, best.position - Vector3(7.0, 0.0, 0.0))
			lead.aim_override = best.position
			Input.action_press("surge")
		await flow.wait_seconds(0.5)
		left -= 0.5
		if left <= 0.0:
			return false
	return true


## The farm's folk: the Lead Rat goes from one to the next until the lesson is done.
static func _farm(flow: Node, scene: Node, night: Node) -> void:
	var left := 90.0
	while not scene.picker.visible and night.lesson == FirstNight.FARM and left > 0.0:
		var best: Node3D = null
		for p: Variant in scene.crowd.people:
			var person := p as Node3D
			if person != null and (best == null or person.position.distance_to(scene._rat.position) < best.position.distance_to(scene._rat.position)):
				best = person
		if best != null:
			_put(scene, best.position - scene._rat._bite.swipe_side * 0.6)
			scene._rat.aim_override = best.position
			Input.action_press("surge")
		await flow.wait_seconds(0.5)
		left -= 0.5
	Input.action_release("surge")
	scene._rat.aim_override = Vector3.INF
	flow.check(scene.picker.visible or night.lesson > FirstNight.FARM, "Farm: the farm taken")


## The Gatewarden fought by the book: each spent opening is Surged.
static func _fight(flow: Node, scene: Node, warden: Node3D) -> void:
	var lead: Node3D = scene._rat
	var saw := {}
	var saw_shot := {}
	var left := 180.0
	var told := 0.0
	while is_instance_valid(warden) and not bool(warden.is_beaten) and left > 0.0:
		saw[str(warden.action)] = true
		if left <= told:
			told = left - 5.0
			print("CHECK gate %.0f s: %s weak=%s meter=%.1f adults=%d" % [180.0 - left, warden.action, warden.weak, float(warden.infection.value), int(scene._colony.adult_count)])
		elif told == 0.0:
			told = left - 5.0
		if _filming() and str(warden.action) not in saw_shot and str(warden.action) in ["chop", "sweep", "spent", "lantern", "thrust", "roar", "delayed", "smashed", "crouch", "leap", "away", "drop", "landed"]:
			saw_shot[str(warden.action)] = true
			# The drop is filmed when he is seen falling, the Watch when it has come.
			await flow.wait_seconds({"drop": 1.5, "leap": 0.18, "crouch": 0.3, "away": 2.4, "landed": 0.2}.get(str(warden.action), 0.35))
			await _shot(scene, "fight_" + str(warden.action))
		if str(warden.action) == "away":
			# The Watch he called: the Lead Rat goes for the nearest of them.
			var near: Node3D = null
			for c: Node3D in scene.prey.creatures:
				if c.kind == "cat" and c.state != Prey.AWAY and (near == null or c.position.distance_to(lead.position) < near.position.distance_to(lead.position)):
					near = c
			for p: Variant in scene.crowd.people:
				var person := p as Node3D
				if person != null and (near == null or person.position.distance_to(lead.position) < near.position.distance_to(lead.position)):
					near = person
			if near != null:
				_put(scene, near.position - lead._bite.swipe_side * 0.9)
				lead.aim_override = near.position
				Input.action_press("surge")
			else:
				Input.action_release("surge")
				lead.aim_override = Vector3.INF
		elif str(warden.action) == "drop":
			# Out from under him.
			Input.action_release("surge")
			lead.aim_override = Vector3.INF
			if lead.global_position.distance_to(warden.focus) < float(warden.DROP_RING) + 1.5:
				_put(scene, warden.focus + Vector3(float(warden.DROP_RING) + 3.0, 0.0, 1.0))
		elif bool(warden.weak):
			# Put his opening in front of the teeth. Surge only aims the Adults.
			_put(scene, warden.global_position - lead._bite.swipe_side * 1.5)
			lead.aim_override = warden.global_position
			Input.action_press("surge")
		else:
			Input.action_release("surge")
			lead.aim_override = Vector3.INF
			_put(scene, warden.global_position + Vector3(7.0, 0.0, 3.0))
		await flow.wait_seconds(0.25)
		left -= 0.25
	Input.action_release("surge")
	lead.aim_override = Vector3.INF
	flow.check(is_instance_valid(warden) and bool(warden.is_beaten), "Gate: the Gatewarden beaten on his openings (%.0f s)" % (180.0 - left))
	flow.check(int(warden.calls) >= 1, "Gate: he went over the wall and called the Watch (%d times)" % int(warden.calls))
	flow.check(saw.has("landed"), "Gate: he came down on the Lead Rat and knelt open")
	for move: String in ["chop", "sweep", "spent"]:
		flow.check(saw.has(move), "Gate: he %s" % move)
	flow.check(saw.has("lantern") or saw.has("delayed") or saw.has("thrust"), "Gate: his second phase (%s)" % str(saw.keys()))


## Kept out of his reach, he leaps on the Lead Rat (gatewarden.gd POUNCE_AFTER): the
## Lead Rat stands 24 m off him, in the yard, until he comes down.
static func _pounce(flow: Node, scene: Node, warden: Node3D) -> void:
	var lead: Node3D = scene._rat
	await _until(flow, func() -> bool: return not is_instance_valid(warden) or str(warden.action) == "walk", 10.0)
	if not is_instance_valid(warden):
		return
	var before := int(warden.pounces)
	var spot := Vector3(warden.global_position.x - 24.0, 0.0, FirstNight.ROAD_Z)
	var began := Time.get_ticks_msec()
	var off := INF
	var landed := false
	var left := 14.0
	while left > 0.0 and is_instance_valid(warden) and not bool(warden.is_beaten):
		var now := str(warden.action)
		if now == "drop":
			off = Vector2(warden.focus.x - lead.global_position.x, warden.focus.z - lead.global_position.z).length()
		elif now == "landed":
			landed = true
			break
		else:
			_put(scene, spot)
		await flow.wait_seconds(0.25)
		left -= 0.25
	var took := (Time.get_ticks_msec() - began) / 1000.0
	flow.check(int(warden.pounces) > before, "Gate: kept out of his reach, he leaps at the Lead Rat (%d leaps, landed after %.1f s)" % [int(warden.pounces) - before, took])
	flow.check(landed and off < float(warden.DROP_RING), "Gate: his leap comes down on the Lead Rat (%.1f m off)" % off)
	await _shot(scene, "fight_pounce")
	await flow.wait_seconds(1.8)


## Beaten, he is a body: the Lead Rat on him gorges at the full, and a blood fog runs
## from him to the gate.
static func _gorge(flow: Node, scene: Node, night: Node, warden: Node3D) -> void:
	flow.check(warden.is_in_group("corpses") and int(warden.meals_left) > 0, "Gate: beaten, he is a body to eat (%d meals)" % int(warden.meals_left))
	_put(scene, warden.global_position + Vector3(0.6, 0.0, 0.4))
	var colony: Node = scene._colony
	var top := 0.0
	var left := 8.0
	while left > 0.0 and top < 0.97:
		top = maxf(top, float(colony.gorge_intensity))
		await flow.wait_seconds(0.1)
		left -= 0.1
	flow.check(top >= 0.97, "Gate: the Lead Rat on him gorges at the full (%.2f, %d meals left)" % [top, int(warden.meals_left)])
	if _filming():
		await flow.wait_seconds(1.05)
		await _shot(scene, "gorge_warden")
	flow.check(await _until(flow, func() -> bool: return is_instance_valid(night.blood_path) and int(night.blood_path.call("patches")) > 0, 8.0),
		"Gate: a blood fog runs from him to the gate (%d patches)" % (int(night.blood_path.call("patches")) if is_instance_valid(night.blood_path) else 0))
	if _filming():
		var mid: Vector3 = warden.global_position.lerp(Vector3(night.yard.gate_x(), 0.0, night.yard.wall_z()), 0.5)
		_put(scene, mid + Vector3(-6.0, 0.0, 6.0))
		await flow.wait_seconds(2.0)
		await _shot(scene, "blood_path")


static func _filming() -> bool:
	return "--first-night-film" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"


static func _shot(scene: Node, name: String) -> void:
	if not _filming():
		return
	await RenderingServer.frame_post_draw
	var folder := OS.get_environment("PLAAG_TEST_ROOT").path_join("first_night")
	DirAccess.make_dir_recursive_absolute(folder)
	scene.get_viewport().get_texture().get_image().save_png(folder.path_join(name + ".png"))


## A Lead Rat dead in the night goes down to the Nest and comes back to its lesson.
static func _death(flow: Node, scene: Node, night: Node) -> void:
	var lesson: int = night.lesson
	await flow.wait_seconds(1.0)
	var menu: Variant = scene.get_node("HUD").get("_pause")
	flow.check(menu is Node and str((menu as Node).call("_entry", 2)) == "Skip the night", "Night: the pause menu offers Skip the night")
	scene._rat.god_mode = false
	scene._rat.health = 0.5
	scene._rat.hit(5.0, scene._rat.global_position + Vector3.RIGHT, "check")
	flow.check(bool(scene._rat.is_dead), "Death: the Lead Rat dies")
	flow.check(await _until(flow, func() -> bool: return not Run.night_return.is_empty(), 3.0) and int(Run.night_return.get("lesson", -1)) == lesson,
		"Death: it will come back to lesson %d" % lesson)
	flow.check(not scene.director.has_ended(), "Death: no Results in the night")
	await flow.wait_seconds(4.0)
	var now := flow.get_tree().current_scene
	flow.check(now != null and str(now.scene_file_path).contains("nest"), "Death: down to the Nest (%s)" % (str(now.scene_file_path) if now else "none"))
	if now != null:
		var lesson_line: Node = now.get_node_or_null("Lesson")
		flow.check(lesson_line != null, "Death: the Nest teaches on its first visit")
		await flow.wait_seconds(1.5)
		await _shot(now, "nest_lesson_0")
		await flow.wait_seconds(3.0)
		await _shot(now, "nest_lesson_1")
		# Leaving the Nest: back up to the lesson the Lead Rat died in.
		now.call("_play")
		var back: Node = null
		var left := 90.0
		while left > 0.0:
			await flow.wait_seconds(0.5)
			left -= 0.5
			back = flow.get_tree().current_scene
			if back != null and back.get("first_night") != null and is_instance_valid(back.get("first_night")):
				break
		var again: Node = back.get("first_night") if back != null else null
		flow.check(again != null and int(again.get("lesson")) == lesson, "Death: out of the Nest, back to lesson %d (%s)" % [lesson, str(again.get("lesson")) if again != null else "none"])
		flow.check(Run.nest_taught, "Death: the Nest's lesson is kept as taught")
		await flow.wait_seconds(2.0)
