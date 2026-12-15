extends RefCounted
## Countryside Exterminators check (run standalone via
## --endless-check --area=countryside --field-hunt-check --seed=43):
##   1. Only the Field-Burner, Mother of Cats and Rat-Knotter come in the
##      Countryside, while Town, Harbour and Plague Pits keep their exact SCENES
##      key order and no Countryside Journeymen spawn.
##   2. The Field-Burner: fire line marked in enemy ink before lighting; pocket
##      check prevents closing without a gap; lit WeaponComponent.FirePatch line
##      creeps downwind, burns rats it reaches, and spares rats in the gap;
##      Wards turn wind and set stubble stacks; 100% Infection drops Trophy.
##   3. The Mother of Cats: skirt-pour marked before cats pour out; feral cats
##      mark pounces before landing, catch edge Followers and carry them back to
##      her; rats delivered are lost and make her larger and harder to infect;
##      the swarm can kill her cats; harder Wards pour out more cats at once;
##      100% Infection drops Trophy.
##   4. The Rat-Knotter: snatch and swing marked in enemy ink before landing;
##      caught rats leave the Colony while knotted; knot grows with each catch
##      increasing swing reach and width; beating him frees surviving knotted
##      rats and drops Trophy.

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

	# 2. The Field-Burner
	await _check_field_burner(flow, field_scene, sq)

	# 3. The Mother of Cats
	await _check_mother_of_cats(flow, field_scene, sq)

	# 4. The Rat-Knotter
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
	flow.check(boss != null and str(boss.get("kind")) == "field_burner", "Field-Burner: spawned via Roster")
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

	# Synthetic pocket check: 3 walls + solid closing fire line must be rejected; ensure_fire_gap opens a runnable gap.
	var test_nav := NavField.new()
	var walls: Array[Dictionary] = []
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -4.0)), "half": Vector2(5.0, 0.6)})
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 4.0)), "half": Vector2(5.0, 0.6)})
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(-4.0, 0.0, 0.0)), "half": Vector2(0.6, 5.0)})
	test_nav.bake(Rect2(-24.0, -24.0, 48.0, 48.0), walls)
	var closed_specs: Array[Dictionary] = []
	closed_specs.append({
		"origin": Vector3(4.0, 0.0, 0.0),
		"axis": Vector3(0.0, 0.0, 1.0),
		"length": 10.0,
		"half_width": 0.85,
		"creep_dir": Vector3(-1.0, 0.0, 0.0),
		"creep_speed": 2.8,
		"max_travel": 10.0,
		"gap_offset": NAN,
		"gap_half": 0.0,
	})
	var sealed_rejected: bool = not bool(boss.call("can_place_fire_lines", closed_specs, Vector3.ZERO, test_nav))
	var gapped_specs: Array = boss.call("ensure_fire_gap", closed_specs, Vector3.ZERO, test_nav) as Array
	var gapped_safe: bool = not gapped_specs.is_empty() and bool(boss.call("can_place_fire_lines", gapped_specs, Vector3.ZERO, test_nav))
	var carved_gap: bool = not gapped_specs.is_empty() and not is_nan(float((gapped_specs[0] as Dictionary).get("gap_offset", NAN)))
	flow.check(sealed_rejected and gapped_safe and carved_gap,
		"Field-Burner: pocket check rejects closing fire without a gap and carves a runnable gap (rejected=%s, safe=%s, carved=%s)" % [
			str(sealed_rejected), str(gapped_safe), str(carved_gap)])

	# Lock wind along +X and mark a fire line with a gap at offset 0.0.
	boss.set("wind_dir", Vector3(1.0, 0.0, 0.0))
	var line_start := Vector3(sq.x - 1.5, 0.0, sq.z)
	var forced_specs: Array[Dictionary] = []
	forced_specs.append({
		"origin": line_start,
		"axis": Vector3(0.0, 0.0, 1.0),
		"length": 11.0,
		"half_width": 0.85,
		"creep_dir": Vector3(1.0, 0.0, 0.0),
		"creep_speed": 3.0,
		"max_travel": 12.0,
		"gap_offset": 0.0,
		"gap_half": 1.7,
		"ward": false,
	})
	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	var started: bool = bool(boss.call("begin_fire_lines", lead.global_position, false, false, forced_specs))
	var pending: Array = boss.get("pending_lines") as Array
	var zones_marked: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(started and pending.size() == 1 and zones_marked > zones_before and int(boss.get("lines_lit")) == 0,
		"Field-Burner: fire line marked in enemy ink before lighting (pending=%d, zones=%d->%d)" % [
			pending.size(), zones_before, zones_marked])

	# Place one rat downwind in the burning path and one rat downwind in the gap.
	var burn_pos := Vector3(line_start.x + 2.6, 0.0, line_start.z + 3.4)
	var gap_pos := Vector3(line_start.x + 2.6, 0.0, line_start.z)
	var rat_burn: int = sim.add_rat(false, burn_pos, 0)
	var rat_gap: int = sim.add_rat(false, gap_pos, 0)
	sim.set_rat_hp(rat_burn, 4.0)
	sim.set_rat_hp(rat_gap, 4.0)

	# Wait for the line to ignite with WeaponComponent.FirePatch nodes.
	var t0: int = Run.now_ms()
	while int(boss.get("lines_lit")) < 1 and Run.now_ms() - t0 < 3500:
		if sim.has_rat(rat_burn):
			sim.set_rat_position(rat_burn, burn_pos)
		if sim.has_rat(rat_gap):
			sim.set_rat_position(rat_gap, gap_pos)
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	var patches_live: int = flow.get_tree().get_node_count_in_group("fire_patches")
	var lines: Array = boss.get("fire_lines") as Array
	flow.check(int(boss.get("lines_lit")) >= 1 and lines.size() == 1 and patches_live >= 4,
		"Field-Burner: lit fire line uses WeaponComponent.FirePatch (lit=%d, patches=%d)" % [
			int(boss.get("lines_lit")), patches_live])

	# Let the fire line creep downwind past burn_pos and gap_pos (~1.4 s at 3.0 m/s = 4.2 m).
	for _f in 85:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_burn):
			sim.set_rat_position(rat_burn, burn_pos)
		if sim.has_rat(rat_gap):
			sim.set_rat_position(rat_gap, gap_pos)
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	var line0: Dictionary = lines[0] as Dictionary if not lines.is_empty() else {}
	var crept_origin: Vector3 = line0.get("origin", line_start) as Vector3
	var traveled: float = float(line0.get("traveled", 0.0))
	var moved_downwind: bool = (crept_origin.x - line_start.x) > 2.5 and traveled > 2.5
	flow.check(moved_downwind,
		"Field-Burner: fire line creeps downwind (dx=%.2f, traveled=%.2f)" % [crept_origin.x - line_start.x, traveled])

	var burned_dict: Dictionary = boss.get("line_burned_ids") as Dictionary
	var burn_hit: bool = burned_dict.has(rat_burn) or not sim.has_rat(rat_burn)
	var gap_spared: bool = not burned_dict.has(rat_gap)
	flow.check(burn_hit and gap_spared,
		"Field-Burner: creeping fire burns reached rat and spares rat in gap (burn_hit=%s, gap_spared=%s)" % [
			str(burn_hit), str(gap_spared)])

	# Pincer (two lines from either side) leaves a safe gap.
	boss.call("_clear_all_fire_lines")
	var pincer_ok: bool = bool(boss.call("begin_fire_lines", sq, true, false))
	var pincer_pending: Array = boss.get("pending_lines") as Array
	flow.check(pincer_ok and pincer_pending.size() == 2,
		"Field-Burner: two-line pincer stages cleanly with gap check (ok=%s, lines=%d)" % [
			str(pincer_ok), pincer_pending.size()])
	boss.call("_clear_pending_lines")

	# Ward I turns wind and lights 2 destructible stubble stacks; Ward II lights 3.
	var wind_before: Vector3 = boss.get("wind_dir") as Vector3
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 1)
	await flow.get_tree().physics_frame
	var wind_w1: Vector3 = boss.get("wind_dir") as Vector3
	var w1_stacks: Array = boss.get("ward_stacks") as Array
	flow.check(wind_w1.dot(wind_before) < 0.98 and w1_stacks.size() == 2,
		"Field-Burner: Ward I turns wind and sets 2 stubble stacks (stacks=%d)" % w1_stacks.size())
	_break_field_burner_stacks(boss)
	await flow.wait_seconds(0.15)
	raid.set("exhausted", 0.0)
	raid.call("start_at", 2)
	await flow.get_tree().physics_frame
	var w2_stacks: Array = boss.get("ward_stacks") as Array
	flow.check(w2_stacks.size() == 3, "Field-Burner: Ward II sets 3 stubble stacks (stacks=%d)" % w2_stacks.size())
	_break_field_burner_stacks(boss)
	await flow.wait_seconds(0.15)

	await _beat_and_verify_trophy(flow, field_scene, boss, trophy, "Field-Burner")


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
	boss.call("begin_skirt_pour", 2, false)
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
	flow.check(int(boss.get("cats_spawned")) >= 2 and living_n >= 2,
		"Mother of Cats: feral cats pour out of her skirts (spawned=%d, living=%d)" % [
			int(boss.get("cats_spawned")), living_n])

	# Stage a single cat and an edge Follower: cat marks pounce, catches Follower, carries it back, Mother grows fatter & harder to infect.
	boss.call("_clear_cats", false)
	await flow.get_tree().physics_frame
	var scale_before: float = float(boss.get("fatness_scale"))
	var raid: Node = boss.get("raid") as Node
	var resist_before: float = float(raid.get("resistance"))
	var half_before: float = float(inf.gain_half)
	var fed_before: int = int(boss.get("rats_fed"))

	var edge_pos := Vector3(sq.x + 1.0, 0.0, sq.z)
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
		boss.global_position = sq + Vector3(5.0, 0.0, 0.0)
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
	flow.check(boss != null and str(boss.get("kind")) == "rat_knotter", "Rat-Knotter: spawned via Roster")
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

	var reach0: float = float(boss.call("swing_reach"))
	var half0: float = float(boss.call("swing_half_angle"))

	# Snatch attack marked in enemy ink before catching rats into the knot.
	var snatch_spot := sq + Vector3(2.8, 0.0, 0.0)
	var r1: int = sim.add_rat(false, snatch_spot + Vector3(0.2, 0.0, 0.0), 0)
	var r2: int = sim.add_rat(false, snatch_spot + Vector3(-0.2, 0.0, 0.2), 0)
	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	boss.call("begin_snatch_mark", snatch_spot, 0.65)
	var pending_snatch: Dictionary = boss.get("pending_snatch") as Dictionary
	var zones_snatch: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(not pending_snatch.is_empty() and zones_snatch > zones_before and int(boss.call("knot_size")) == 0,
		"Rat-Knotter: snatch marked in enemy ink before catching rats (zones=%d->%d)" % [zones_before, zones_snatch])

	# Wait for snatch to land and knot the two rats.
	var t0: int = Run.now_ms()
	while int(boss.call("knot_size")) < 2 and Run.now_ms() - t0 < 2500:
		if sim.has_rat(r1):
			sim.set_rat_position(r1, snatch_spot + Vector3(0.2, 0.0, 0.0))
		if sim.has_rat(r2):
			sim.set_rat_position(r2, snatch_spot + Vector3(-0.2, 0.0, 0.2))
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	var knot_after_snatch: int = int(boss.call("knot_size"))
	var lost_from_colony: bool = not sim.has_rat(r1) and not sim.has_rat(r2)
	flow.check(knot_after_snatch == 2 and lost_from_colony,
		"Rat-Knotter: caught rats leave Colony and join the living knot (knot=%d, lost=%s)" % [
			knot_after_snatch, str(lost_from_colony)])

	# Catch 4 more rats and verify knot grows further: longer reach and wider swing.
	for k in 4:
		var extra_id: int = sim.add_rat(false, sq + Vector3(1.5, 0.0, float(k) * 0.2), 0)
		boss.call("catch_rat_by_id", extra_id)
	colony.settle()
	var knot_grown: int = int(boss.call("knot_size"))
	var reach_grown: float = float(boss.call("swing_reach"))
	var half_grown: float = float(boss.call("swing_half_angle"))
	flow.check(knot_grown == 6 and reach_grown > reach0 + 1.5 and half_grown > half0 + 0.25,
		"Rat-Knotter: knot growth lengthens reach and widens swing (knot=%d, reach=%.2f->%.2f, half=%.2f->%.2f)" % [
			knot_grown, reach0, reach_grown, half0, half_grown])

	# Mark a swing with the grown knot: verify enemy-ink arc mark before landing AND extended reach kills rat beyond base reach.
	var target_dir := Vector3(1.0, 0.0, 0.0)
	var far_spot := sq + target_dir * (reach0 + 1.1)  # beyond base reach (3.6 + 1.1 = 4.7), inside grown reach (5.52)!
	var safe_back := sq - target_dir * 4.5
	var rat_far: int = sim.add_rat(false, far_spot, 0)
	var rat_back: int = sim.add_rat(false, safe_back, 0)
	zones_before = flow.get_tree().get_node_count_in_group("danger_zones")
	boss.call("begin_swing_mark", far_spot, false, 0.65)
	var pending_sw: Dictionary = boss.get("pending_swing") as Dictionary
	var zones_sw: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(not pending_sw.is_empty() and zones_sw > zones_before and int(boss.get("swings_landed")) == 0,
		"Rat-Knotter: flail swing arc marked in enemy ink before landing (zones=%d->%d)" % [zones_before, zones_sw])

	t0 = Run.now_ms()
	while int(boss.get("swings_landed")) < 1 and Run.now_ms() - t0 < 2500:
		if sim.has_rat(rat_far):
			sim.set_rat_position(rat_far, far_spot)
		if sim.has_rat(rat_back):
			sim.set_rat_position(rat_back, safe_back)
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame
	var far_hit: bool = not sim.has_rat(rat_far)
	var back_safe: bool = sim.has_rat(rat_back)
	var recorded_reach: float = float(boss.get("last_swing_reach"))
	flow.check(far_hit and back_safe and recorded_reach > reach0 + 1.5,
		"Rat-Knotter: grown knot swing reaches past base reach and spares safe dodge (far_hit=%s, back_safe=%s, reach=%.2f)" % [
			str(far_hit), str(back_safe), recorded_reach])

	# Beating Rat-Knotter frees surviving knotted rats back into the Colony and drops Trophy.
	var knotted_before_death: int = int(boss.call("knot_size"))
	var colony_before_death: int = sim.rat_count()
	await _beat_and_verify_trophy(flow, field_scene, boss, trophy, "Rat-Knotter", false)
	var freed_telemetry: int = int(boss.get("rats_freed")) if is_instance_valid(boss) else 0
	var colony_after_death: int = sim.rat_count()
	flow.check(freed_telemetry == knotted_before_death and colony_after_death >= colony_before_death + knotted_before_death,
		"Rat-Knotter: beating him frees surviving knotted rats back into the Colony (knotted=%d, freed=%d, colony=%d->%d)" % [
			knotted_before_death, freed_telemetry, colony_before_death, colony_after_death])
	if is_instance_valid(boss):
		if boss.is_in_group("exterminator"):
			boss.remove_from_group("exterminator")
		boss.queue_free()
	await flow.wait_seconds(0.25)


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
