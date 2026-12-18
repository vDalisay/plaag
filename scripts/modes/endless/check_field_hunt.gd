extends RefCounted
## Countryside Exterminators check (run standalone via
## --endless-check --area=countryside --field-hunt-check --seed=43):
##   1. Only the Burning Rider, Mother of Cats and Gaoler come in the
##      Countryside, while Town, Harbour and Plague Pits keep their exact SCENES
##      key order and no Countryside Journeymen spawn.
##   2. Rides and stacks, packs and pounces, the ball and chain, Wards and Trophies.

const Areas := preload("res://scripts/modes/endless/areas.gd")
const Roster := preload("res://scripts/modes/endless/bosses/roster.gd")

const FIELD_HUNTERS: Array[String] = ["field_burner", "mother_of_cats", "rat_knotter"]
const TOWN_ORDER: Array[String] = ["catcher", "doctor", "executioner", "piper"]
const PITS_ORDER: Array[String] = ["fumigator", "gravedigger_captain", "bone_burner"]
const HARBOUR_ORDER: Array[String] = ["quarantine_master", "net_caster"]


static func exercise(flow: Node, field_scene: Node) -> void:
	var area_id: String = str(field_scene.get("area_id"))
	flow.check(area_id == "countryside", "Field hunt: running in Countryside (area=%s)" % area_id)
	if area_id != "countryside":
		return

	var lead: Node3D = field_scene._rat
	var was_god: bool = bool(lead.god_mode)
	var was_next_hand: float = float(field_scene.next_hand)
	var was_rites_paused: bool = bool(field_scene.rites.paused)

	lead.god_mode = true
	field_scene.next_hand = INF
	field_scene.rites.paused = true
	field_scene._spawner._next_hunt = INF
	field_scene.church.next = field_scene.church.HOURS.size()
	_clear_interrupts(field_scene)
	await flow.get_tree().physics_frame
	await flow.get_tree().physics_frame

	# 1. Roster checks: only the three in the Countryside; Town, Harbour & Pits keep exact key order; no Journeymen.
	var live_pool: Array[String] = field_scene.hunters.pool()
	flow.check(live_pool == FIELD_HUNTERS, "Field hunt: Countryside roster holds only the three (pool=%s)" % str(live_pool))

	var field_r := Roster.new()
	field_r.dice.seed = 43
	field_r.set_allowed(Areas.exterminators_of("countryside"))
	var seen_field: Dictionary = {}
	var all_field_valid := true
	var last_k := ""
	for _i in 12:
		var packed: PackedScene = field_r.next(last_k)
		var found_k := ""
		for k_v: Variant in Roster.SCENES.keys():
			var k: String = str(k_v)
			if Roster.SCENES[k] == packed:
				found_k = k
				break
		if not FIELD_HUNTERS.has(found_k):
			all_field_valid = false
		else:
			seen_field[found_k] = true
		last_k = found_k
	flow.check(all_field_valid and seen_field.size() == 3,
		"Field hunt: 12 Countryside roster draws yield only and all 3 Countryside Exterminators (seen=%s)" % str(seen_field.keys()))

	var town_r := Roster.new()
	town_r.set_allowed(Areas.exterminators_of("town"))
	var harbour_r := Roster.new()
	harbour_r.set_allowed(Areas.exterminators_of("harbour"))
	var pits_r := Roster.new()
	pits_r.set_allowed(Areas.exterminators_of("pits"))
	flow.check(town_r.pool() == TOWN_ORDER and harbour_r.pool() == HARBOUR_ORDER and pits_r.pool() == PITS_ORDER,
		"Field hunt: Town, Harbour and Pits keep exact SCENES key order (town=%s, harbour=%s, pits=%s)" % [
			str(town_r.pool()), str(harbour_r.pool()), str(pits_r.pool())])

	var j_pool: Array[String] = field_scene.vigil._journeyman_pool()
	flow.check(j_pool.is_empty(), "Field hunt: no Journeymen for Countryside Exterminators (pool=%s)" % str(j_pool))

	# Stage an open Square so all three fights have unobstructed space.
	var sq: Vector3 = await _stage_square(flow, field_scene)

	# 2. The Burning Rider
	await _check_field_burner(flow, field_scene, sq)

	# 3. The Mother of Cats
	await _check_mother_of_cats(flow, field_scene, sq)

	# 4. The Gaoler
	await _check_rat_knotter(flow, field_scene, sq)

	lead.god_mode = was_god
	field_scene.next_hand = was_next_hand
	field_scene.rites.paused = was_rites_paused


static func _check_field_burner(flow: Node, field_scene: Node, sq: Vector3) -> void:
	var lead: Node3D = field_scene._rat
	var colony: Colony = field_scene._colony as Colony
	var sim: ColonySim = colony.sim
	lead.position = Vector3(sq.x - 6.0, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_clear_all_rats(colony)
	field_scene.crowd.rout(24.0)

	var boss: Node3D = field_scene.call_hunter("field_burner")
	flow.check(boss != null and str(boss.get("kind")) == "field_burner", "Burning Rider: spawned via Roster")
	if boss == null:
		return
	var trophy: RefCounted = field_scene.rites.trophies.back()
	boss.global_position = sq + Vector3(-5.0, 0.0, -4.5)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	await flow.get_tree().physics_frame

	boss.global_position = lead.position - Vector3.RIGHT * 6.0
	for escape in [true, false]:
		var started: bool = boss.playground_move("ring")
		flow.check(started and boss.duration >= 1.5, "Ring gives time to run")
		if not started:
			break
		var ring: DangerZone = boss.zone
		var gate: Vector3 = ring.danger_center + Vector3(cos(ring.opening), 0.0, sin(ring.opening)) * 7.0
		var opposite: Vector3 = ring.danger_center * 2.0 - gate
		boss._physics_process(boss.duration)
		boss._physics_process(boss.duration)
		flow.check(not ring.danger_contains(gate) and ring.danger_contains(opposite), "One open gate after the lap")
		var elapsed := 0.0
		if escape:
			var exit_point := ring.danger_center.lerp(gate, 1.25)
			var clear := true
			while elapsed < 2.7 and lead.position.distance_to(exit_point) > 0.05:
				var to := lead.position.move_toward(exit_point, lead.max_speed / 60.0)
				lead.move_and_collide(to - lead.position)
				boss._step_fire(1.0 / 60.0, lead)
				elapsed += 1.0 / 60.0
				clear = clear and not ring.danger_contains(lead.position)
			flow.check(clear and lead.position.distance_to(exit_point) <= 0.05, "Lead runs out through the closing gap without touching fire")
		var victim := sim.add_rat(false, opposite)
		var spared := sim.add_rat(false, gate)
		var hp := sim.rat_hp(victim)
		var before := sim.rat_hp(spared)
		boss._step_fire(2.99 - elapsed, lead)
		flow.check(ring.gap > 0.0 and sim.rat_hp(victim) < hp and sim.rat_hp(spared) == before, "Fire misses the gap")
		boss._step_fire(0.02, lead)
		flow.check(ring.danger_contains(gate) != escape, "Gap closes only if Lead stays inside")
		boss._step_fire(4.99, lead)
		flow.check(boss.fires.is_empty(), "Ring clears at eight seconds")
		lead.position = ring.danger_center
		_clear_all_rats(colony)
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 1)
	await flow.get_tree().physics_frame
	var w1_stacks: Array = boss.get("ward_stacks") as Array
	flow.check(w1_stacks.size() == 2,
		"Burning Rider: Ward I sets 2 stubble stacks (stacks=%d)" % w1_stacks.size())
	_break_field_burner_stacks(boss)
	await flow.wait_seconds(0.15)
	raid.set("exhausted", 0.0)
	raid.call("start_at", 2)
	await flow.get_tree().physics_frame
	var w2_stacks: Array = boss.get("ward_stacks") as Array
	flow.check(w2_stacks.size() == 3, "Burning Rider: Ward II sets 3 stubble stacks (stacks=%d)" % w2_stacks.size())
	_break_field_burner_stacks(boss)
	await flow.wait_seconds(0.15)

	await _beat_and_verify_trophy(flow, field_scene, boss, trophy, "Burning Rider")


static func _break_field_burner_stacks(boss: Node3D) -> void:
	var copy: Array = (boss.get("ward_stacks") as Array).duplicate()
	for s_v: Variant in copy:
		var s: Dictionary = s_v as Dictionary
		var target: Node3D = s.get("target") as Node3D
		if target != null and is_instance_valid(target):
			var hp: InfectionComponent = target.get_node_or_null("Infection") as InfectionComponent
			if hp != null and not hp.is_dead():
				hp.gain_cap = 0.0
				hp.bite(100000.0, 1000.0)


static func _check_mother_of_cats(flow: Node, field_scene: Node, sq: Vector3) -> void:
	var lead: Node3D = field_scene._rat
	var colony: Colony = field_scene._colony as Colony
	var sim: ColonySim = colony.sim
	lead.position = Vector3(sq.x - 6.0, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_clear_all_rats(colony)
	field_scene.crowd.rout(24.0)

	var boss: Node3D = field_scene.call_hunter("mother_of_cats")
	flow.check(boss != null and str(boss.get("kind")) == "mother_of_cats", "Mother of Cats: spawned via Roster")
	if boss == null:
		return
	var trophy: RefCounted = field_scene.rites.trophies.back()
	boss.global_position = sq + Vector3(5.0, 0.0, 0.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	await flow.get_tree().physics_frame

	# Skirt-pour is marked in enemy ink before feral cats pour out.
	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	boss.playground_move("pour")
	var pending: Dictionary = boss.get("pending_pour") as Dictionary
	var zones_after: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(not pending.is_empty() and zones_after > zones_before and int(boss.get("cats_spawned")) == 0,
		"Mother of Cats: skirt-pour marked in enemy ink before cats pour out (zones=%d->%d)" % [zones_before, zones_after])

	# Wait for cats to pour out.
	var t0: int = Run.now_ms()
	while int(boss.get("cats_spawned")) < 2 and Run.now_ms() - t0 < 3500:
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	var living_n: int = int(boss.call("living_cats", false))
	flow.check(int(boss.get("cats_spawned")) == 10 and living_n == 10,
		"Mother of Cats: feral cats pour out of her skirts (spawned=%d, living=%d)" % [
			int(boss.get("cats_spawned")), living_n])

	flow.check(not boss.pack_due(), "Full litter waits")
	var cat: Node3D = boss.cats[0]
	cat.global_position = lead.global_position + Vector3.RIGHT
	var swipe: BiteComponent = lead._bite
	swipe._cooldown_left = 0.0
	swipe.step_swipe(0.01, Vector3.RIGHT)
	var first: bool = cat.infection.value > 0.0
	swipe.step_swipe(swipe.cooldown, Vector3.RIGHT)
	flow.check(first and cat.is_dead(), "Two opening Swipes kill a cat")
	for i in range(1, 7):
		boss.cats[i].force_die(true)
	flow.check(boss.pack_due(), "Seven losses call the next pack")
	boss.playground_move("tom")
	var spot: Vector3 = boss.zone.danger_center
	boss.advance(lead)
	flow.check(boss.living_cats() == 13 and boss.cats.back().global_position.distance_to(spot) < 2.5, "Tom starts ten cats at the landing")
	boss.age += 6.0
	flow.check(boss.pack_due(), "Six seconds call another pack even without losses")
	boss.playground_move("pour")
	boss.advance(lead)
	flow.check(boss.total_living_cats() == 20, "Twenty live cats at most")
	boss.enter("walk", 99.0)

	# Stage a single cat and an edge Follower: cat marks pounce, catches Follower, carries it back, Mother grows fatter & harder to infect.
	boss.call("_clear_cats", false)
	await flow.get_tree().physics_frame
	var scale_before: float = float(boss.get("fatness_scale"))
	var raid: Node = boss.get("raid") as Node
	var resist_before: float = float(raid.get("resistance"))
	var half_before: float = float(inf.gain_half)
	var fed_before: int = int(boss.get("rats_fed"))

	# The square can still have blocked ground beside its centre.
	# Keep both the pounce and the four-metre return on open ground.
	var edge_pos := Vector3(sq.x + 1.0, 0.0, sq.z)
	for offset in [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6]:
		var start := Vector2(edge_pos.x, sq.z + float(offset))
		if colony.nav.clear_line_xy(start - Vector2.RIGHT, start + Vector2.RIGHT * 5.0):
			edge_pos.z = start.y
			break
	var edge_rat: int = sim.add_rat(false, edge_pos, 0)
	sim.set_rat_hp(edge_rat, 3.0)
	var hunter_cat: Node3D = boss.call("spawn_feral_cat", PI, false) as Node3D
	hunter_cat.global_position = edge_pos + Vector3(2.2, 0.0, 0.0)
	hunter_cat.set("target_rat_id", edge_rat)

	var saw_pounce_mark := false
	var saw_carry := false
	t0 = Run.now_ms()
	while int(boss.get("rats_fed")) <= fed_before and Run.now_ms() - t0 < 6000:
		boss.set("remaining", 99.0)
		boss.global_position = edge_pos + Vector3.RIGHT * 4.0
		if sim.has_rat(edge_rat):
			sim.set_rat_position(edge_rat, edge_pos)
		if int(boss.get("pounces_marked")) >= 1:
			saw_pounce_mark = true
		if is_instance_valid(hunter_cat) and bool(hunter_cat.get("carrying_rat")):
			saw_carry = true
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame

	var rat_lost: bool = not sim.has_rat(edge_rat)
	var scale_after: float = float(boss.get("fatness_scale"))
	var resist_after: float = float(raid.get("resistance"))
	var half_after: float = float(inf.gain_half)
	flow.check(saw_pounce_mark and saw_carry and rat_lost and int(boss.get("rats_fed")) > fed_before,
		"Mother of Cats: cat marks pounce, takes edge Follower back to her and rat is lost (mark=%s, carry=%s, lost=%s, fed=%d)" % [
			str(saw_pounce_mark), str(saw_carry), str(rat_lost), int(boss.get("rats_fed"))])
	flow.check(scale_after > scale_before and resist_after > resist_before and half_after > half_before,
		"Mother of Cats: grows larger and harder to infect with delivered rat (scale=%.2f->%.2f, resist=%.2f->%.2f, gain_half=%.2f->%.2f)" % [
			scale_before, scale_after, resist_before, resist_after, half_before, half_after])

	# The swarm can kill a cat (place a cat in the middle of swarming Adults).
	boss.call("_clear_cats", false)
	await flow.get_tree().physics_frame
	var kill_spot := Vector3(sq.x - 4.0, 0.0, sq.z)
	lead.position = Vector3(kill_spot.x, lead.position.y, kill_spot.z)
	var prey_cat: Node3D = boss.call("spawn_feral_cat", 0.0, false) as Node3D
	prey_cat.global_position = kill_spot + Vector3(0.4, 0.0, 0.0)
	prey_cat.set("mode", 4) # PAUSE so it stays amid the biting swarm
	prey_cat.set("_pause_left", 9.0)
	var killed_before: int = int(boss.get("cats_killed"))
	var biters: Array[int] = []
	for k in 14:
		var a: float = TAU * float(k) / 14.0
		var bp := kill_spot + Vector3(cos(a) * 0.7, 0.0, sin(a) * 0.7)
		var rid: int = sim.add_rat(false, bp, 0)
		if rid >= 0:
			biters.append(rid)
	colony.ring_bell(3.0)
	t0 = Run.now_ms()
	while int(boss.get("cats_killed")) <= killed_before and Run.now_ms() - t0 < 4000:
		boss.set("remaining", 99.0)
		if is_instance_valid(prey_cat) and not bool(prey_cat.call("is_dead")):
			prey_cat.global_position = kill_spot + Vector3(0.4, 0.0, 0.0)
			# Hold contact through the staggered Bite timers, as for the edge rat above.
			for id in biters:
				if sim.has_rat(id):
					sim.set_rat_position(id, prey_cat.global_position)
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	colony.bell_left = 0.0
	var cat_died: bool = int(boss.get("cats_killed")) > killed_before and (not is_instance_valid(prey_cat) or bool(prey_cat.call("is_dead")))
	flow.check(cat_died,
		"Mother of Cats: the swarm can kill her feral cats (killed=%d->%d)" % [killed_before, int(boss.get("cats_killed"))])
	_clear_all_rats(colony)

	# Harder Wards pour out more cats at once (4 in Ward I, 6 in Ward II).
	raid.call("start_at", 1)
	t0 = Run.now_ms()
	while not bool(boss.get("_ward_cats_live")) and Run.now_ms() - t0 < 2500:
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	var w1_cats: int = int(boss.call("living_cats", true))
	flow.check(w1_cats == 4, "Mother of Cats: Ward I pours out 4 feral cats at once (cats=%d)" % w1_cats)
	_kill_mother_ward_cats(boss)
	await flow.wait_seconds(0.15)
	raid.set("exhausted", 0.0)
	raid.call("start_at", 2)
	t0 = Run.now_ms()
	while not bool(boss.get("_ward_cats_live")) and Run.now_ms() - t0 < 2500:
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	var w2_cats: int = int(boss.call("living_cats", true))
	flow.check(w2_cats == 6 and w2_cats > w1_cats,
		"Mother of Cats: Ward II pours out more cats at once than Ward I (w1=%d, w2=%d)" % [w1_cats, w2_cats])
	_kill_mother_ward_cats(boss)
	await flow.wait_seconds(0.15)

	await _beat_and_verify_trophy(flow, field_scene, boss, trophy, "Mother of Cats")


static func _kill_mother_ward_cats(boss: Node3D) -> void:
	var copy: Array = (boss.get("cats") as Array).duplicate()
	for c_v: Variant in copy:
		var c: Node3D = c_v as Node3D
		if c != null and is_instance_valid(c) and bool(c.get("is_ward")) and not bool(c.call("is_dead")):
			var hp: InfectionComponent = c.get_node_or_null("Infection") as InfectionComponent
			if hp != null and not hp.is_dead():
				hp.bite(10000.0, 1000.0)


static func _check_rat_knotter(flow: Node, field_scene: Node, sq: Vector3) -> void:
	var lead: Node3D = field_scene._rat
	var colony: Colony = field_scene._colony as Colony
	var sim: ColonySim = colony.sim
	lead.position = Vector3(sq.x - 8.0, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_clear_all_rats(colony)
	field_scene.crowd.rout(24.0)

	var boss: Node3D = field_scene.call_hunter("rat_knotter")
	flow.check(boss != null and str(boss.get("kind")) == "rat_knotter", "Gaoler: spawned via Roster")
	if boss == null:
		return
	var trophy: RefCounted = field_scene.rites.trophies.back()
	boss.global_position = sq
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	await flow.get_tree().physics_frame

	var raid: Node = boss.raid
	for phase in [1, 2]:
		raid.start_at(phase)
		for step in phase + 1:
			boss.ward_tick(1.0)
			flow.check(boss.zone.danger_time_left >= 1.3, "Ward swing warns")
			boss.ward_tick(1.5)
			flow.check(raid.steps == step + 1, "Ward advances once per swing")
		raid.finish_ward()
	await _beat_and_verify_trophy(flow, field_scene, boss, trophy, "Gaoler")


static func _beat_and_verify_trophy(
	flow: Node, field_scene: Node, boss: Node3D, trophy: RefCounted, label: String, free_boss := true
) -> void:
	var raid: Node = boss.get("raid") as Node
	if raid != null:
		if bool(raid.get("active")):
			raid.call("finish_ward")
		raid.set("exhausted", 0.0)
		raid.call("cancel_shrug")
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_at.clear()
	inf.ward_left = 0.0
	inf.gain_cap = 0.0
	var beaten_before: int = int(field_scene.beaten)
	inf.bite(100000.0, 1000.0)
	var t0: int = Run.now_ms()
	var was_beaten := false
	while (int(field_scene.beaten) <= beaten_before or str(trophy.state) not in ["lies", "taken"]) and Run.now_ms() - t0 < 3500:
		if is_instance_valid(boss) and bool(boss.get("is_beaten")):
			was_beaten = true
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	if is_instance_valid(boss) and bool(boss.get("is_beaten")):
		was_beaten = true
	was_beaten = was_beaten or (not is_instance_valid(boss) and int(field_scene.beaten) > beaten_before)
	flow.check(was_beaten and int(field_scene.beaten) > beaten_before and str(trophy.state) in ["lies", "taken"],
		"%s: beaten at 100%% Infection and drops Trophy (beaten=%s, trophy=%s)" % [
			label, str(was_beaten), str(trophy.state)])
	if free_boss:
		if is_instance_valid(boss):
			if boss.is_in_group("exterminator"):
				boss.remove_from_group("exterminator")
			boss.queue_free()
		await flow.wait_seconds(0.25)


static func _stage_square(flow: Node, field_scene: Node) -> Vector3:
	var lead: Node3D = field_scene._rat
	var colony: Colony = field_scene._colony as Colony
	var sq: Vector3 = field_scene.squares.take(field_scene)
	lead.position = Vector3(sq.x, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	var t0: int = Run.now_ms()
	while Run.now_ms() - t0 < 3500:
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
		if colony.nav != null and not bool(field_scene.dirty) and colony.nav.bounds.grow(-8.0).has_point(Vector2(sq.x, sq.z)) and not colony.nav.is_blocked_xy(sq.x, sq.z):
			break
	var resolved: Vector2 = colony.nav.resolve_xy(Vector2(sq.x, sq.z))
	return Vector3(resolved.x, 0.0, resolved.y)


static func _clear_all_rats(colony: Colony) -> void:
	if colony == null or colony.sim == null:
		return
	var sim: ColonySim = colony.sim
	for rid: int in sim.rat_ids():
		sim.kill_rat(rid)
	colony.settle()


static func _clear_interrupts(scene_node: Node) -> void:
	if scene_node.picker.visible and not scene_node.picker.closing:
		scene_node.picker.select("")
	if scene_node.announce != null and bool(scene_node.announce.call("playing")):
		scene_node.announce.call("leave")
	if scene_node.church.page.modal and not bool(scene_node.church.page.get("won")):
		scene_node.church.page._dismiss()
