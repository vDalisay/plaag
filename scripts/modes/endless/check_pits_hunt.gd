extends RefCounted
## Plague Pits Exterminators check (run standalone via
## --endless-check --area=pits --pits-hunt-check --seed=43):
##   1. Only the Fumigator, Gravedigger Captain and Bone-Burner come in the Pits,
##      while Town and Harbour keep their exact 4-Exterminator SCENES key order.
##   2. The Fumigator: pot marked before landing; smoke drifts downwind and hurts
##      only rats inside it; rats leaving smoke recover; harder Wards turn the wind,
##      set more pots at once and grow the cloud; Infection to 100% drops Trophy.
##   3. The Gravedigger Captain: trench marked before cutting; open trench blocks
##      NavField across the street; pocket check prevents sealing Lead Rat in a
##      pocket; cave-in is marked before falling and kills only rats inside;
##      trench closes and reopens the street; Infection to 100% drops Trophy.
##   4. The Bone-Burner: keeps a pyre and returns to it between throws; burning
##      bone landing spot is marked first and lands as a ring of FirePatch fire
##      that burns rats in it; breaking his pyre breaks his Ward; Infection to
##      100% drops Trophy.

const Areas := preload("res://scripts/modes/endless/areas.gd")
const Roster := preload("res://scripts/modes/endless/bosses/roster.gd")

const PITS_HUNTERS: Array[String] = ["fumigator", "gravedigger_captain", "bone_burner"]
const TOWN_ORDER: Array[String] = ["catcher", "doctor", "executioner", "piper"]


static func exercise(flow: Node, pits_scene: Node) -> void:
	var area_id: String = str(pits_scene.get("area_id"))
	flow.check(area_id == "pits", "Pits hunt: running in Plague Pits (area=%s)" % area_id)
	if area_id != "pits":
		return

	var lead: Node3D = pits_scene._rat
	var colony: Colony = pits_scene._colony as Colony
	var sim: ColonySim = colony.sim
	var was_god: bool = bool(lead.god_mode)
	var was_next_hand: float = float(pits_scene.next_hand)
	var was_rites_paused: bool = bool(pits_scene.rites.paused)

	lead.god_mode = true
	pits_scene.next_hand = INF
	pits_scene.rites.paused = true
	pits_scene._spawner._next_hunt = INF
	pits_scene.church.next = pits_scene.church.HOURS.size()
	_clear_interrupts(pits_scene)
	await flow.get_tree().physics_frame
	await flow.get_tree().physics_frame

	# 1. Roster checks: only the three in the Pits; Town & Harbour keep exact key order; no Pits Journeymen.
	var live_pool: Array[String] = pits_scene.hunters.pool()
	flow.check(live_pool == PITS_HUNTERS, "Pits hunt: Pits roster holds only the three (pool=%s)" % str(live_pool))

	var pits_r := Roster.new()
	pits_r.dice.seed = 43
	pits_r.set_allowed(Areas.exterminators_of("pits"))
	var seen_pits: Dictionary = {}
	var all_pits_valid := true
	var last_k := ""
	for _i in 12:
		var packed: PackedScene = pits_r.next(last_k)
		var found_k := ""
		for k_v: Variant in Roster.SCENES.keys():
			var k: String = str(k_v)
			if Roster.SCENES[k] == packed:
				found_k = k
				break
		if not PITS_HUNTERS.has(found_k):
			all_pits_valid = false
		else:
			seen_pits[found_k] = true
		last_k = found_k
	flow.check(all_pits_valid and seen_pits.size() == 3,
		"Pits hunt: 12 Pits roster draws yield only and all 3 Pits Exterminators (seen=%s)" % str(seen_pits.keys()))

	var town_r := Roster.new()
	town_r.set_allowed(Areas.exterminators_of("town"))
	var harbour_r := Roster.new()
	harbour_r.set_allowed(Areas.exterminators_of("harbour"))
	flow.check(town_r.pool() == TOWN_ORDER and harbour_r.pool() == TOWN_ORDER,
		"Pits hunt: Town and Harbour keep exact SCENES key order (town=%s, harbour=%s)" % [
			str(town_r.pool()), str(harbour_r.pool())])

	var j_pool: Array[String] = pits_scene.vigil._journeyman_pool()
	flow.check(j_pool.is_empty(), "Pits hunt: no Journeymen for Pits Exterminators (pool=%s)" % str(j_pool))

	# Stage an open Square so all three fights have unobstructed space.
	var sq: Vector3 = await _stage_square(flow, pits_scene)

	# 2. The Fumigator
	await _check_fumigator(flow, pits_scene, sq)

	# 3. The Gravedigger Captain
	await _check_gravedigger_captain(flow, pits_scene, sq)

	# 4. The Bone-Burner
	await _check_bone_burner(flow, pits_scene, sq)

	lead.god_mode = was_god
	pits_scene.next_hand = was_next_hand
	pits_scene.rites.paused = was_rites_paused


static func _check_fumigator(flow: Node, pits_scene: Node, sq: Vector3) -> void:
	var lead: Node3D = pits_scene._rat
	var colony: Colony = pits_scene._colony as Colony
	var sim: ColonySim = colony.sim
	lead.position = Vector3(sq.x, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_clear_all_rats(colony)

	var boss: Node3D = pits_scene.call_hunter("fumigator")
	flow.check(boss != null and str(boss.get("kind")) == "fumigator", "Fumigator: spawned via Roster")
	if boss == null:
		return
	var trophy: RefCounted = pits_scene.rites.trophies.back()
	boss.global_position = sq + Vector3(6.5, 0.0, 0.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	await flow.get_tree().physics_frame

	# Lock wind along +X for deterministic downwind vs upwind verification.
	boss.set("wind_dir", Vector3(1.0, 0.0, 0.0))
	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	boss.call("begin_pot_mark", sq, 1)
	var pending: Array = boss.get("pending_marks") as Array
	var zones_marked: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(pending.size() == 1 and zones_marked > zones_before and int(boss.get("pots_placed")) == 0,
		"Fumigator: pot landing spot marked in enemy ink before pot lands (pending=%d, zones=%d->%d)" % [
			pending.size(), zones_before, zones_marked])

	# Wait for mark to finish and pot to land + smoke to drift downwind.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("pots_placed")) < 1 and Time.get_ticks_msec() - t0 < 3500:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var pots: Array = boss.get("pots") as Array
	flow.check(int(boss.get("pots_placed")) >= 1 and pots.size() >= 1, "Fumigator: smoking pot placed after mark")

	# Wait until smoke plume has drifted at least 4.5 m downwind.
	t0 = Time.get_ticks_msec()
	while pots.size() >= 1 and float((pots[0] as Dictionary)["length"]) < 4.5 and Time.get_ticks_msec() - t0 < 2500:
		boss.set("remaining", 99.0)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var pot0: Dictionary = pots[0] as Dictionary
	var pot_pos: Vector3 = pot0["pos"] as Vector3
	var downwind_pos := pot_pos + Vector3(3.2, 0.0, 0.0)
	var upwind_pos := pot_pos + Vector3(-4.0, 0.0, 0.0)
	var in_smoke_down: bool = bool(boss.call("is_in_smoke", downwind_pos))
	var in_smoke_up: bool = bool(boss.call("is_in_smoke", upwind_pos))
	flow.check(in_smoke_down and not in_smoke_up,
		"Fumigator: smoke drifts downwind only (down=%s, up=%s, len=%.2f)" % [
			str(in_smoke_down), str(in_smoke_up), float(pot0["length"])])

	# Place one rat downwind inside smoke and one rat upwind outside smoke.
	var rat_in: int = sim.add_rat(false, downwind_pos, 0)
	var rat_out: int = sim.add_rat(false, upwind_pos, 0)
	sim.set_rat_hp(rat_in, 3.0)
	sim.set_rat_hp(rat_out, 3.0)
	var hp_in_start: float = sim.rat_hp(rat_in)
	var hp_out_start: float = sim.rat_hp(rat_out)
	# One wound for each second in the smoke: stay long enough for the first.
	for _f in 80:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_in):
			sim.set_rat_position(rat_in, downwind_pos)
		if sim.has_rat(rat_out):
			sim.set_rat_position(rat_out, upwind_pos)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var hp_in_hurt: float = sim.rat_hp(rat_in) if sim.has_rat(rat_in) else 0.0
	var hp_out_after: float = sim.rat_hp(rat_out) if sim.has_rat(rat_out) else 0.0
	flow.check(sim.has_rat(rat_in) and hp_in_hurt < hp_in_start - 0.3 and sim.has_rat(rat_out) and is_equal_approx(hp_out_after, hp_out_start),
		"Fumigator: smoke hurts only rats inside downwind plume (in=%.2f->%.2f, out=%.2f->%.2f)" % [
			hp_in_start, hp_in_hurt, hp_out_start, hp_out_after])

	# Move hurt rat out of smoke and confirm HP recovers.
	for _f in 45:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_in):
			sim.set_rat_position(rat_in, upwind_pos)
		if sim.has_rat(rat_out):
			sim.set_rat_position(rat_out, upwind_pos)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var hp_in_recovered: float = sim.rat_hp(rat_in) if sim.has_rat(rat_in) else 0.0
	flow.check(sim.has_rat(rat_in) and hp_in_recovered > hp_in_hurt + 0.3,
		"Fumigator: rat recovers health after leaving smoke (%.2f -> %.2f)" % [hp_in_hurt, hp_in_recovered])

	# Harder Wards: wind turns, sets more pots at once (3 in Ward I, 4 in Ward II), cloud grows.
	var wind_before: Vector3 = boss.get("wind_dir") as Vector3
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 1)
	t0 = Time.get_ticks_msec()
	while not bool(boss.get("_ward_pots_live")) and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var wind_w1: Vector3 = boss.get("wind_dir") as Vector3
	var w1_pots: int = int(boss.call("_active_ward_pots"))
	var w1_len: float = float(boss.call("_plume_max_len", 1))
	flow.check(wind_w1.dot(wind_before) < 0.98 and w1_pots == 3 and w1_len > float(boss.call("_plume_max_len", 0)),
		"Fumigator: Ward I turns wind, sets 3 pots and grows cloud (pots=%d, len=%.1f)" % [w1_pots, w1_len])
	_kill_fumigator_ward_pots(boss)
	await flow.wait_seconds(0.15)
	raid.set("exhausted", 0.0)
	raid.call("start_at", 2)
	t0 = Time.get_ticks_msec()
	while not bool(boss.get("_ward_pots_live")) and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var w2_pots: int = int(boss.call("_active_ward_pots"))
	var w2_len: float = float(boss.call("_plume_max_len", 2))
	flow.check(w2_pots == 4 and w2_len > w1_len,
		"Fumigator: Ward II sets more pots at once and grows cloud further (pots=%d, len=%.1f)" % [w2_pots, w2_len])
	_kill_fumigator_ward_pots(boss)
	await flow.wait_seconds(0.15)

	# Beat Fumigator (Infection to 100%) and verify Trophy drop.
	await _beat_and_verify_trophy(flow, pits_scene, boss, trophy, "Fumigator")


static func _kill_fumigator_ward_pots(boss: Node3D) -> void:
	var pots_copy: Array = (boss.get("pots") as Array).duplicate()
	for p_v: Variant in pots_copy:
		var p: Dictionary = p_v as Dictionary
		if bool(p.get("ward", false)):
			var target: Node3D = p.get("target") as Node3D
			if target != null and is_instance_valid(target):
				var hp: InfectionComponent = target.get_node_or_null("Infection") as InfectionComponent
				if hp != null and not hp.is_dead():
					hp.gain_cap = 0.0
					hp.bite(100000.0, 1000.0)


static func _check_gravedigger_captain(flow: Node, pits_scene: Node, sq: Vector3) -> void:
	var lead: Node3D = pits_scene._rat
	var colony: Colony = pits_scene._colony as Colony
	var sim: ColonySim = colony.sim
	lead.position = Vector3(sq.x + 6.0, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_clear_all_rats(colony)

	var boss: Node3D = pits_scene.call_hunter("gravedigger_captain")
	flow.check(boss != null and str(boss.get("kind")) == "gravedigger_captain", "Gravedigger Captain: spawned via Roster")
	if boss == null:
		return
	var trophy: RefCounted = pits_scene.rites.trophies.back()
	boss.global_position = sq + Vector3(7.0, 0.0, 0.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	await flow.get_tree().physics_frame

	# Pocket-safety check: synthetic 3-sided box + closing 4th wall must be rejected by NavField.would_seal_pocket.
	var test_nav := NavField.new()
	var walls: Array[Dictionary] = []
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -4.0)), "half": Vector2(5.0, 0.6)})
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 4.0)), "half": Vector2(5.0, 0.6)})
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(-4.0, 0.0, 0.0)), "half": Vector2(0.6, 5.0)})
	test_nav.bake(Rect2(-24.0, -24.0, 48.0, 48.0), walls)
	var closing_wall: Array[Dictionary] = []
	closing_wall.append({"xf": Transform3D(Basis.IDENTITY, Vector3(4.0, 0.0, 0.0)), "half": Vector2(0.6, 5.0)})
	var safe_wall: Array[Dictionary] = []
	safe_wall.append({"xf": Transform3D(Basis.IDENTITY, Vector3(12.0, 0.0, 0.0)), "half": Vector2(0.6, 4.0)})
	var seals_box: bool = test_nav.would_seal_pocket(Vector2.ZERO, closing_wall, 80, 12.0)
	var leaves_out: bool = not test_nav.would_seal_pocket(Vector2.ZERO, safe_wall, 80, 12.0)
	var rejects_under_lead: bool = not bool(boss.call("can_place_trench", lead.global_position, Vector3.RIGHT, 9.0, lead.global_position))
	flow.check(seals_box and leaves_out and rejects_under_lead,
		"Gravedigger Captain: pocket check blocks sealing Lead Rat and allows open trenches (seals=%s, open=%s, lead_clear=%s)" % [
			str(seals_box), str(leaves_out), str(rejects_under_lead)])

	# Mark a trench across the center of the Square (axis = +Z, normal = +X).
	var t_origin := Vector3(sq.x, 0.0, sq.z)
	var t_axis := Vector3(0.0, 0.0, 1.0)
	var forced := {"origin": t_origin, "axis": t_axis, "length": 9.0}
	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	var started: bool = bool(boss.call("begin_dig_trench", lead.global_position, Vector3.RIGHT, false, forced))
	var pending: Dictionary = boss.get("pending_dig") as Dictionary
	var zones_after: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(started and not pending.is_empty() and zones_after > zones_before and int(boss.get("trenches_dug")) == 0,
		"Gravedigger Captain: trench marked in enemy ink before cutting ground")

	# Wait for trench to open.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("trenches_dug")) < 1 and Time.get_ticks_msec() - t0 < 3500:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var trenches: Array = boss.get("trenches") as Array
	var blocked_mid: bool = colony.nav.is_blocked_xy(t_origin.x, t_origin.z)
	var line_cut: bool = not colony.nav.clear_line_xy(Vector2(t_origin.x - 2.5, t_origin.z), Vector2(t_origin.x + 2.5, t_origin.z))
	flow.check(trenches.size() == 1 and blocked_mid and line_cut,
		"Gravedigger Captain: open trench blocks swarm across NavField (trenches=%d, blocked=%s, cut=%s)" % [
			trenches.size(), str(blocked_mid), str(line_cut)])

	# Place one rat inside the trench cave-in corridor and one rat safely outside.
	var trench0: Dictionary = trenches[0] as Dictionary
	var normal: Vector3 = trench0["normal"] as Vector3
	var inside_pos: Vector3 = t_origin + normal * 1.45
	var outside_pos: Vector3 = t_origin + normal * 5.2
	var rat_in: int = sim.add_rat(false, inside_pos, 0)
	var rat_out: int = sim.add_rat(false, outside_pos, 0)

	# Wait for cave-in warning mark before earth falls.
	t0 = Time.get_ticks_msec()
	while str(trench0["state"]) == "open" and Time.get_ticks_msec() - t0 < 6500:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_in):
			sim.set_rat_position(rat_in, inside_pos)
		if sim.has_rat(rat_out):
			sim.set_rat_position(rat_out, outside_pos)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var warned_before_fall: bool = str(trench0["state"]) == "cave_warn" and trench0.get("cave_zone") != null and sim.has_rat(rat_in) and sim.has_rat(rat_out)
	flow.check(warned_before_fall,
		"Gravedigger Captain: cave-in marked in enemy ink before collapsing (state=%s)" % str(trench0["state"]))

	# Wait for cave-in collapse.
	t0 = Time.get_ticks_msec()
	while int(boss.get("cave_ins")) < 1 and Time.get_ticks_msec() - t0 < 3500:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_in):
			sim.set_rat_position(rat_in, inside_pos)
		if sim.has_rat(rat_out):
			sim.set_rat_position(rat_out, outside_pos)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	flow.check(int(boss.get("cave_ins")) >= 1 and not sim.has_rat(rat_in) and sim.has_rat(rat_out),
		"Gravedigger Captain: cave-in kills only rats inside marked trench (in_alive=%s, out_alive=%s)" % [
			str(sim.has_rat(rat_in)), str(sim.has_rat(rat_out))])

	# Wait for trench to close and reopen the street.
	t0 = Time.get_ticks_msec()
	while int(boss.get("trenches_closed")) < 1 and Time.get_ticks_msec() - t0 < 3500:
		boss.set("remaining", 99.0)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var reopened: bool = not colony.nav.is_blocked_xy(t_origin.x, t_origin.z) and colony.nav.clear_line_xy(Vector2(t_origin.x - 2.5, t_origin.z), Vector2(t_origin.x + 2.5, t_origin.z))
	flow.check(int(boss.get("trenches_closed")) >= 1 and (boss.get("trenches") as Array).is_empty() and reopened,
		"Gravedigger Captain: trench closes and reopens NavField (closed=%d, reopened=%s)" % [
			int(boss.get("trenches_closed")), str(reopened)])

	await _beat_and_verify_trophy(flow, pits_scene, boss, trophy, "Gravedigger Captain")


static func _check_bone_burner(flow: Node, pits_scene: Node, sq: Vector3) -> void:
	var lead: Node3D = pits_scene._rat
	var colony: Colony = pits_scene._colony as Colony
	var sim: ColonySim = colony.sim
	lead.position = Vector3(sq.x - 7.0, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	_clear_all_rats(colony)

	var boss: Node3D = pits_scene.call_hunter("bone_burner")
	flow.check(boss != null and str(boss.get("kind")) == "bone_burner", "Bone-Burner: spawned via Roster")
	if boss == null:
		return
	var trophy: RefCounted = pits_scene.rites.trophies.back()
	boss.global_position = sq + Vector3(5.0, 0.0, 0.0)
	boss.call("establish_pyre", sq + Vector3(5.0, 0.0, 0.0))
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0

	# Move Bone-Burner away from his pyre and verify he returns to it between throws.
	boss.global_position = sq + Vector3(1.0, 0.0, 3.0)
	boss.call("enter", "return_pyre", 4.5)
	var returns_before: int = int(boss.get("pyre_returns"))
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("pyre_returns")) <= returns_before and Time.get_ticks_msec() - t0 < 4000:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var dist_to_pyre: float = Vector2(boss.global_position.x - (boss.get("pyre_pos") as Vector3).x,
		boss.global_position.z - (boss.get("pyre_pos") as Vector3).z).length()
	flow.check(int(boss.get("pyre_returns")) > returns_before and dist_to_pyre <= 3.0,
		"Bone-Burner: returns to his pyre between throws (returns=%d, dist=%.2f)" % [
			int(boss.get("pyre_returns")), dist_to_pyre])

	# Freeze state machine so only our launched bone is tested.
	boss.set("action", "recover")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.call("_clear_all_flights")
	boss.call("_clear_all_fire_rings")
	await flow.get_tree().physics_frame

	# Launch burning bone at open Square center; verify mark before landing.
	var ring_center := Vector3(sq.x, 0.0, sq.z)
	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	boss.call("launch_burning_bone", ring_center, 0.80)
	var flights: Array = boss.get("bone_flights") as Array
	var zones_marked: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(flights.size() == 1 and zones_marked > zones_before and int(boss.get("fire_rings_spawned")) == 0,
		"Bone-Burner: burning bone landing spot marked in enemy ink before impact (flights=%d, zones=%d->%d)" % [
			flights.size(), zones_before, zones_marked])

	# Place one rat on the fire ring circumference and one rat safely outside.
	var ring_r: float = 2.45
	var on_ring_pos := ring_center + Vector3(ring_r, 0.0, 0.0)
	var off_ring_pos := ring_center + Vector3(ring_r + 4.5, 0.0, 0.0)
	var rat_in: int = sim.add_rat(false, on_ring_pos, 0)
	var rat_out: int = sim.add_rat(false, off_ring_pos, 0)
	sim.set_rat_hp(rat_in, 5.0)
	sim.set_rat_hp(rat_out, 5.0)
	var hp_in_0: float = sim.rat_hp(rat_in)
	var hp_out_0: float = sim.rat_hp(rat_out)

	t0 = Time.get_ticks_msec()
	while int(boss.get("fire_rings_spawned")) < 1 and Time.get_ticks_msec() - t0 < 3000:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_in):
			sim.set_rat_position(rat_in, on_ring_pos)
		if sim.has_rat(rat_out):
			sim.set_rat_position(rat_out, off_ring_pos)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var fire_patch_count: int = flow.get_tree().get_node_count_in_group("fire_patches")
	var center_open: bool = not bool(boss.call("is_in_fire_ring", ring_center))
	flow.check(int(boss.get("fire_rings_spawned")) >= 1 and fire_patch_count >= 6 and center_open,
		"Bone-Burner: burning bone lands as a ring of WeaponComponent.FirePatch fire (patches=%d, center_open=%s)" % [
			fire_patch_count, str(center_open)])

	# Step ~0.9 s so fire burns the rat on the ring while sparing the rat outside.
	for _f in 55:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_in):
			sim.set_rat_position(rat_in, on_ring_pos)
		if sim.has_rat(rat_out):
			sim.set_rat_position(rat_out, off_ring_pos)
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var in_burned: bool = not sim.has_rat(rat_in) or sim.rat_hp(rat_in) < hp_in_0 - 0.3
	# Only the ring's own burns count: other things in a live street (townsfolk) may wound a rat.
	var ring_burned: Dictionary = boss.get("ring_burned_ids") as Dictionary
	var out_safe: bool = sim.has_rat(rat_out) and not ring_burned.has(rat_out) and not bool(boss.call("is_in_fire_ring", off_ring_pos))
	flow.check(in_burned and out_safe,
		"Bone-Burner: ringed fire burns rats in it and spares rats outside (in_burned=%s, out_safe=%s, out_alive=%s, out_hp=%.2f->%.2f, smoke_left=%d)" % [
			str(in_burned), str(out_safe), str(sim.has_rat(rat_out)), hp_out_0, sim.rat_hp(rat_out) if sim.has_rat(rat_out) else -1.0, flow.get_tree().get_node_count_in_group("danger_zones")])

	# Ward I: breaking his blazing pyre breaks his Ward.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 1)
	await flow.get_tree().physics_frame
	var wpyres: Array = boss.get("ward_pyres") as Array
	flow.check(bool(raid.get("active")) and wpyres.size() == 1,
		"Bone-Burner: Ward I lights a destructible pyre (pyres=%d)" % wpyres.size())
	if not wpyres.is_empty():
		var wp: Dictionary = wpyres[0] as Dictionary
		var target: Node3D = wp.get("target") as Node3D
		if target != null and is_instance_valid(target):
			var hp: InfectionComponent = target.get_node_or_null("Infection") as InfectionComponent
			if hp != null:
				hp.gain_cap = 0.0
				hp.bite(100000.0, 1000.0)
	await flow.wait_seconds(0.15)
	flow.check(not bool(raid.get("active")) and int(boss.get("ward_pyres_broken")) >= 1,
		"Bone-Burner: breaking his pyre ends his Ward")

	await _beat_and_verify_trophy(flow, pits_scene, boss, trophy, "Bone-Burner")


static func _beat_and_verify_trophy(flow: Node, pits_scene: Node, boss: Node3D, trophy: RefCounted, label: String) -> void:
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
	var beaten_before: int = int(pits_scene.beaten)
	inf.bite(100000.0, 1000.0)
	var t0: int = Time.get_ticks_msec()
	# A beaten Exterminator may be freed by the round before the wait ends: note it while he stands.
	var was_beaten := false
	while (int(pits_scene.beaten) <= beaten_before or str(trophy.state) not in ["lies", "taken"]) and Time.get_ticks_msec() - t0 < 3500:
		if is_instance_valid(boss) and bool(boss.get("is_beaten")):
			was_beaten = true
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	if is_instance_valid(boss) and bool(boss.get("is_beaten")):
		was_beaten = true
	was_beaten = was_beaten or (not is_instance_valid(boss) and int(pits_scene.beaten) > beaten_before)
	# Dropped: it lies, or the Lead Rat stood on it and took it at once.
	flow.check(was_beaten and int(pits_scene.beaten) > beaten_before and str(trophy.state) in ["lies", "taken"],
		"%s: beaten at 100%% Infection and drops Trophy (beaten=%s, trophy=%s)" % [
			label, str(was_beaten), str(trophy.state)])
	if is_instance_valid(boss):
		if boss.is_in_group("exterminator"):
			boss.remove_from_group("exterminator")
		boss.queue_free()
	await flow.wait_seconds(0.25)


static func _stage_square(flow: Node, pits_scene: Node) -> Vector3:
	var lead: Node3D = pits_scene._rat
	var colony: Colony = pits_scene._colony as Colony
	var sq: Vector3 = pits_scene.squares.take(pits_scene)
	lead.position = Vector3(sq.x, lead.position.y, sq.z)
	lead.velocity = Vector3.ZERO
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3500:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
		if colony.nav != null and not bool(pits_scene.dirty) and colony.nav.bounds.grow(-8.0).has_point(Vector2(sq.x, sq.z)) and not colony.nav.is_blocked_xy(sq.x, sq.z):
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
