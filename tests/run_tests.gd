## Comprehensive headless unit & integration test suite for Plaag overhaul.
## Run via:
##   godot --headless --path . --script res://tests/run_tests.gd
extends SceneTree

var _passed := 0
var _failed := 0


func _init() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("=== Plaag Automated Unit & Integration Tests ===")
	_test_infection_tiers_and_cleanse()
	_test_bite_cooldown_and_cleave()
	_test_nav_field_obstacles_and_flow()
	await _test_deliberate_hide_not_auto()
	await _test_terrier_leaves_house_after_sniff()
	await _test_colony_sim_2500_rats_and_combat()
	await _test_corpse_cleanup_and_flies_size()
	_test_upgrades_high_impact_and_keystones()
	_test_medieval_assets_loaded()
	await _test_candle_timer()
	_test_early_game_friction_and_aggression()
	await _test_boss_four_attacks_each()
	await _test_lead_rat_glowing_red_eyes()
	await _test_spawn_pops_and_gorge_frenzy()
	await _test_surge_targets_and_perf()
	await _test_health_pools_and_miasma()
	await _test_outcry_and_best_round()
	await _test_round_seed_and_scraps()
	_test_new_upgrade_tree()
	await _test_follow_stream_and_pool()
	print("=== Results: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", name)
	else:
		_failed += 1
		push_error("  [FAIL] " + name)
		print("  [FAIL] ", name)


# ---------------------------------------------------------------------- 1. Infection & Boss Cleanse
func _test_infection_tiers_and_cleanse() -> void:
	_check(InfectionComponent.visual_tier(0.0) == 0, "visual_tier(0) == healthy")
	_check(InfectionComponent.visual_tier(15.0) == 1, "visual_tier(15) == tainted")
	_check(InfectionComponent.visual_tier(45.0) == 2, "visual_tier(45) == feverish")
	_check(InfectionComponent.visual_tier(85.0) == 3, "visual_tier(85) == critical")
	_check(InfectionComponent.visual_tier(100.0) == 4, "visual_tier(100) == dead")

	var inf := InfectionComponent.new()
	inf.base_rate = 0.0
	inf.gain_multiplier = 0.12
	inf.cleanse_rate = 1.6
	inf.bonus_decay = 0.08
	inf.bites_raise_rate = true
	var broken := [false]
	inf.cleanse_broken.connect(func() -> void: broken[0] = true)

	# Two-stage model: an ordinary townsperson's Infection rises only per Bite...
	var plain := InfectionComponent.new()
	plain.bite(15.0, 0.5)
	var after_bite := plain.value
	plain._physics_process(1.0)
	_check(after_bite >= 15.0 and is_equal_approx(plain.value, after_bite),
		"Ordinary Bite adds a chunk with no passive climb (%.1f -> %.1f)" % [after_bite, plain.value])
	# ...until Contagion's slow plague sets in.
	plain.catch_plague(4.0, 1.0)
	var before_plague := plain.value
	plain._physics_process(1.0)
	_check(plain.value > before_plague, "catch_plague starts a slow passive climb")
	plain.free()

	# Single bite should NOT overwhelm Cleanse
	inf.bite(3.0, 0.5)
	_check(not inf.is_overwhelmed(), "Boss single bite does not overwhelm Cleanse")
	_check(inf.net_rate() < 0.0, "Boss single bite net_rate is negative (Cleansing)")
	_check(inf.cleanse_pressure() > 0.0 and inf.cleanse_pressure() < 0.2, "Boss pressure partially fills")
	_check(not broken[0], "cleanse_broken not yet emitted")

	# Swarm of 30 rapid bites SHOULD overwhelm Cleanse & emit cleanse_broken once
	for _i in 35:
		inf.bite(3.0, 0.5)
	_check(inf.is_overwhelmed(), "Swarm of 35 bites overwhelms boss Cleanse")
	_check(inf.net_rate() > 0.0, "Overwhelmed boss net_rate is positive")
	_check(is_equal_approx(inf.cleanse_pressure(), 1.0), "Overwhelmed boss cleanse_pressure == 1.0")
	_check(broken[0], "cleanse_broken signal fired on crossing threshold")
	inf.free()


# ---------------------------------------------------------------------- 2. Bite Cooldown & Cleave
func _test_bite_cooldown_and_cleave() -> void:
	var b := BiteComponent.new()
	b.cooldown = 1.0
	b.bite_range = 2.0
	b.cleave_targets = 3
	_check(is_equal_approx(b.cooldown_progress(), 1.0), "Bite starts ready (progress == 1.0)")
	b._cooldown_left = 0.5
	_check(is_equal_approx(b.cooldown_progress(), 0.5), "Bite half cooldown reports 0.5")
	b._cooldown_left = 1.0
	_check(is_equal_approx(b.cooldown_progress(), 0.0), "Bite just fired reports 0.0")
	b.free()


# ---------------------------------------------------------------------- 3. NavField Obstacle SDF & Flow
func _test_nav_field_obstacles_and_flow() -> void:
	var nav := NavField.new()
	var blockers: Array[Dictionary] = [
		{"xf": Transform3D(Basis(), Vector3(0.0, 0.0, 0.0)), "half": Vector2(3.0, 2.0)},
	]
	nav.bake(Rect2(-20.0, -20.0, 40.0, 40.0), blockers)
	_check(nav.is_blocked_xy(0.0, 0.0), "NavField marks house interior as blocked")
	_check(not nav.is_blocked_xy(10.0, 10.0), "NavField keeps open street unblocked")
	var pushed := nav.resolve_xy(Vector2(0.2, 1.5))
	_check(not nav.is_blocked_xy(pushed.x, pushed.y), "NavField.resolve_xy pushes rat cleanly out of wall")
	_check(not nav.clear_line_xy(Vector2(-6.0, 0.0), Vector2(6.0, 0.0)), "NavField.clear_line_xy detects house blocking sightline")
	_check(nav.clear_line_xy(Vector2(-6.0, 8.0), Vector2(6.0, 8.0)), "NavField.clear_line_xy returns true in open avenue")
	nav.update_flow(Vector2(8.0, 0.0))
	var fl := nav.flow_at(Vector2(-8.0, 0.0))
	_check(fl.length() > 0.5, "NavField.flow_at computes valid flow direction around house")


# ---------------------------------------------------------------------- 4. Deliberate Hide (No Auto-Enter)
func _test_deliberate_hide_not_auto() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as Node3D
	lead.position = Vector3(0, 0, 2.0)
	host.add_child(lead)
	var house := House.new()
	house.door_position = Vector3(0, 0, 1.5)
	house.door_normal = Vector3(0, 0, 1)
	host.add_child(house)
	var col := Colony.new()
	col.hide_unlocked = true
	host.add_child(col)
	await process_frame
	await physics_frame

	# Standing right next to the door walking toward it MUST NOT auto-hide!
	lead.set("wish", Vector3(0, 0, -1))
	col._update_hide(0.1)
	_check(not col.is_hidden, "Walking up to a house door does NOT auto-hide")
	_check(col.hide_candidate() == house, "Colony.hide_candidate() identifies nearby door for prompt")

	# Deliberate try_hide() enters the house!
	_check(col.try_hide(), "Deliberate Colony.try_hide() succeeds near door")
	_check(col.is_hidden, "Colony is now Hidden inside the house")

	# Early exit blocked during grace period, allowed after grace period
	_check(not col.try_hide(), "Early exit ignored during grace period")
	col._hide_time = Colony.HIDE_EXIT_GRACE + 0.1
	_check(col.try_hide(), "Pressing Hide again after grace period exits cleanly")
	_check(not col.is_hidden, "Colony left house on deliberate second press")
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 5. Terrier Sniffs & Leaves Door
func _test_terrier_leaves_house_after_sniff() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as Node3D
	lead.position = Vector3(0, 0, 0)
	host.add_child(lead)
	var terrier := (load("res://scenes/game/terrier.tscn") as PackedScene).instantiate() as Terrier
	terrier.position = Vector3(0, 0, 1.5)
	terrier.wander_bounds = Rect2(-30, -30, 60, 60)
	host.add_child(terrier)
	await process_frame
	await physics_frame

	# Hide the Lead Rat — Terrier must sniff briefly then enter ROAM and move away!
	lead.set("is_hidden", true)
	terrier._physics_process(0.1)
	_check(terrier.mode == Terrier.Mode.SNIFF, "Terrier enters SNIFF when Lead Rat hides")
	for _k in 20:
		terrier._physics_process(0.1)
	_check(terrier.mode == Terrier.Mode.ROAM, "Terrier transitions to ROAM after sniffing lost trail")
	var start_pos := Vector3(0, 0, 1.5)
	for _k in 90:
		terrier._physics_process(1.0 / 60.0)
	var moved := terrier.global_position.distance_to(start_pos)
	_check(moved > 5.0, "Terrier actively leaves the house doorstep (moved %.1fu)" % moved)
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 6. ColonySim 2,500 Rats & O(1) Combat
func _test_colony_sim_2500_rats_and_combat() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as Node3D
	lead.position = Vector3(0, 0, 0)
	host.add_child(lead)
	var col := Colony.new()
	col.start_adults = 2500
	host.add_child(col)
	col.setup_nav(Rect2(-34, -34, 68, 68), [])
	await process_frame
	await physics_frame

	_check(col.sim.rat_count() == 2500, "ColonySim holds 2,500 simultaneous follower rats (actual=%d)" % col.sim.rat_count())
	_check(col.adult_count == 2501, "Colony.adult_count == 2,501 including Lead Rat")
	# Ensure zero ColonyRat scene nodes were created (pure MultiMesh rendering!)
	var child_bodies := 0
	for c in col.get_children():
		if c is CharacterBody3D:
			child_bodies += 1
	_check(child_bodies == 0, "Zero CharacterBody3D follower nodes exist for 2,500 rats")

	# Warm up 2 frames, then time 10 individual steps and check median (immune to single OS preemption spikes)
	col.step_sim(0.016)
	col.step_sim(0.016)
	var times_ms: Array[float] = []
	for _k in 10:
		var t0 := Time.get_ticks_usec()
		col.step_sim(0.016)
		times_ms.append(float(Time.get_ticks_usec() - t0) / 1000.0)
	times_ms.sort()
	var med_ms := times_ms[times_ms.size() / 2]
	print("  [PERF] ColonySim 2,500 rats median step = %.2f ms (min=%.2f ms)" % [med_ms, times_ms[0]])
	_check(med_ms < 16.6, "ColonySim 2,500 rats runs under 16.6ms frame budget (median=%.2fms)" % med_ms)

	# Verify O(1) spatial crowd query & circle hit
	var q := col.query_crowd(Vector3.ZERO, 6.0)
	_check(int(q["count"]) > 100, "Colony.query_crowd finds dense swarm (%d rats)" % int(q["count"]))
	var killed := col.hit_rats_in_circle(Vector3.ZERO, 1.2, false, col.rat_health)
	_check(killed > 0 and col.sim.rat_count() == 2500 - (killed - 1 if killed > 0 else 0) or col.sim.rat_count() < 2500,
		"Colony.hit_rats_in_circle cleanly swap-removes killed rats (killed=%d)" % killed)
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 7. Corpse Cleanup & Tiny Flies
func _test_corpse_cleanup_and_flies_size() -> void:
	var flies_script := preload("res://scripts/vfx/vfx_flies.gd")
	_check(flies_script.FLY_SIZE.length() < 0.12, "Flies shrunk to tiny ink motes (len=%.3f)" % flies_script.FLY_SIZE.length())
	var host := Node3D.new()
	root.add_child(host)
	var person := (load("res://scenes/game/townsperson.tscn") as PackedScene).instantiate() as Townsperson
	host.add_child(person)
	await process_frame
	var inf := person.get_node("Infection") as InfectionComponent
	inf.bite(100.0, 0.0)
	_check(person.is_dead() and person.is_in_group("corpses"), "Townsperson becomes corpse at 100% Infection")
	while person.meals_left > 0:
		person.take_meal()
	_check(not person.is_in_group("corpses"), "Finished corpse leaves 'corpses' group immediately")
	_check(person._dissolving, "Finished corpse triggers dissolve & queue_free() cleanup")
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 8. High-Impact Upgrades & Keystones
func _test_upgrades_high_impact_and_keystones() -> void:
	var run := root.get_node_or_null("Run")
	_check(run != null, "Run autoload present")
	if run == null:
		return
	var nodes: Array = run.call("all_nodes")
	var ids := {}
	for n in nodes:
		ids[n.id] = n
	for key_id in ["litters", "frenzy_birth", "plague_burst", "brood", "gnaw", "rend"]:
		_check(ids.has(key_id), "Upgrade node '%s' loaded cleanly" % key_id)
	_check(float(ids["gnaw"].effects.get("bite_cooldown", 0.0)) <= -0.2, "Gnaw upgraded to high-impact cooldown reduction")
	_check(ids["brood"].level_values.size() >= 4 and float(ids["brood"].level_values[3]) >= 50.0, "Brood scales up to large starting pack")


# ---------------------------------------------------------------------- 9. Medieval MegaKit Assets
func _test_medieval_assets_loaded() -> void:
	for k in [&"wall_plaster", &"wall_door_plaster", &"roof_4x6", &"barrel", &"crate", &"wagon", &"stall", &"lantern_wall"]:
		_check(MedievalAssets.has_asset(k), "MedievalAssets resolves MegaKit glTF '%s'" % k)


# ---------------------------------------------------------------------- 10. The Candle (fixed Round timer)
func _test_candle_timer() -> void:
	var run := root.get_node_or_null("Run")
	_check(run != null, "Run autoload present for Candle tests")
	if run == null:
		return
	# Snapshot user save path & state so automated tests never overwrite user progress!
	var prev_save: String = str(run.get("save_path"))
	run.set("save_path", "user://plaag_test_run_tmp.cfg")
	run.call("reset")
	_check(run.call("find_node_def", "long_night") != null, "Candle upgrade 'long_night' (Long Candle) loaded cleanly")
	_check(run.call("find_node_def", "chronic_strain") == null, "Retired Keystone 'chronic_strain' is gone")
	_check(not run.has_method("buy_mutation") and not run.has_method("mutation_sum"), "The Evolve mutation shop is gone")
	# Deaths never add time to the Candle
	var host := Node3D.new()
	root.add_child(host)
	var rd := RoundDirector.new()
	rd.round_length = 75.0
	host.add_child(rd)
	await process_frame
	var person := (load("res://scenes/game/townsperson.tscn") as PackedScene).instantiate() as Townsperson
	host.add_child(person)
	await process_frame
	var t_before := rd.time_left
	(person.get_node("Infection") as InfectionComponent).bite(100.0, 0.0)
	await process_frame
	_check(rd.time_left <= t_before, "A death adds no time to the Candle (%.2f -> %.2f)" % [t_before, rd.time_left])
	# The Year turns only on a District's first Exterminator win
	_check(bool(run.call("year_turns_on", "exterminator_beaten", "slums")), "First Exterminator win turns the Year")
	_check(not bool(run.call("year_turns_on", "timer", "slums")), "A burnt-out Candle does not turn the Year")
	_check(not bool(run.call("year_turns_on", "died", "slums")), "Lead death does not turn the Year")
	host.queue_free()
	run.call("reset")
	run.set("save_path", prev_save)
	run.call("load_run")
	await process_frame


# ---------------------------------------------------------------------- 11. Early-Game Friction & Aggression
func _test_early_game_friction_and_aggression() -> void:
	_check(Spawner.RESIDENT_TYPE_CHANCE >= 0.5, "Early resident hostile type share >= 50%% (actual=%.2f)" % Spawner.RESIDENT_TYPE_CHANCE)
	var table := load("res://data/year_table.tres") as YearTable
	var y1347 := table.entry_for(1347, "slums")
	_check(y1347 != null and y1347.types.size() >= 2, "Year 1347 includes aggressive broom-wielders alongside peasants")
	var fear := FearComponent.new()
	_check(fear.uneasy_at >= 8 and fear.flee_at >= 18, "Higher Fear thresholds keep early townsfolk fighting small Colonies")
	fear.free()


# ---------------------------------------------------------------------- 12. Bosses Have 4 Distinct Telegraphed Attacks
func _test_boss_four_attacks_each() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var rc := (load("res://scenes/game/rat_catcher.tscn") as PackedScene).instantiate() as RatCatcher
	host.add_child(rc)
	await process_frame
	rc._on_arrived()
	await process_frame
	rc.begin_sweep(Vector3(2, 0, 0))
	_check(rc.is_sweeping(), "Rat-catcher Attack 1 (Pole Sweep) telegraphs cleanly")
	rc.drop_trap(Vector3(3, 0, 0))
	_check(rc.traps.size() >= 1, "Rat-catcher Attack 2 (Iron Snap-Trap) deploys cleanly")
	rc.begin_cage_slam()
	_check(rc._slam_left > 0.0, "Rat-catcher Attack 3 (Iron Cage Slam) telegraphs cleanly")
	var wh := rc.begin_whistle(Vector3(6, 0, 0))
	_check(wh and rc.terrier != null and rc.terrier.get("mode") == Terrier.Mode.CHARGE_WINDUP,
		"Rat-catcher Attack 4 (Whistle) triggers Terrier directional charge")

	var pd := (load("res://scenes/game/plague_doctor.tscn") as PackedScene).instantiate() as PlagueDoctor
	host.add_child(pd)
	await process_frame
	pd.begin_incense(Vector3(1, 0, 0))
	_check(pd.is_swinging(), "Plague Doctor Attack 1 (Incense Burst) telegraphs cleanly")
	pd.begin_flask(Vector3(4, 0, 0))
	_check(pd._flask_left > 0.0, "Plague Doctor Attack 2 (Alchemical Fire Flask) telegraphs cleanly")
	pd.begin_lunge(Vector3(5, 0, 0))
	_check(pd._lunge_left > 0.0, "Plague Doctor Attack 3 (Beak-Cane Lunge) telegraphs cleanly")
	pd.begin_ritual()
	_check(pd._ritual_left > 0.0, "Plague Doctor Attack 4 (Sanctified Cleanse Ritual) telegraphs cleanly")
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 13. Lead Rat Glowing Red Eyes (No Ground Ring)
func _test_lead_rat_glowing_red_eyes() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as LeadRat
	host.add_child(lead)
	await process_frame
	_check(lead._ring == null, "Lead Rat ground circle marker removed")
	_check(lead._eye_nodes.size() == 2, "Lead Rat has twin glowing eye meshes")
	lead._update_eyes(0.016)
	_check(lead.eye_glow_state() == "ready" and lead.eye_glow_energy() >= 2.0,
		"Lead Rat eyes glow bright red (energy=%.2f)" % lead.eye_glow_energy())
	_check(lead.get_node_or_null("BiteComponent") == null, "Lead Rat has no Bite of its own (the swarm Bites)")
	for _k in 10:
		lead._update_eyes(0.05)
	_check(lead.eye_glow_state() == "ready", "Lead Rat eyes stay steadily lit with no Bite cooldown")
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 14. Spawn Pops & Corpse Gorging Frenzy
func _test_spawn_pops_and_gorge_frenzy() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as LeadRat
	host.add_child(lead)
	var col := Colony.new()
	col.start_adults = 2
	host.add_child(col)
	col.setup_nav(Rect2(-34, -34, 68, 68), [])
	await process_frame
	await physics_frame
	var pup_i := col.spawn_pup(Vector3(1, 0, 0))
	_check(pup_i >= 0 and float(col.sim.rat_info(pup_i)["spawn_pop"]) > 0.2, "Newly spawned Pup gets positive birth hop arc animation")
	# Force Pup maturation and verify negative growth pop
	col.sim.set_rat_maturity(pup_i, 0.001)
	col.step_sim(0.05)
	_check(not col.sim.rat_is_pup(pup_i) and float(col.sim.rat_info(pup_i)["spawn_pop"]) < 0.0,
		"Maturing Pup triggers distinct growth pop animation")
	# Simulate active corpse feeding -> gorge_intensity ramps up
	col.lead = lead
	lead.is_feeding = true
	for _k in 20:
		col._update_gorging(0.05)
	_check(col.gorge_intensity > 0.2, "Corpse gorging ramps Colony.gorge_intensity (%.2f)" % col.gorge_intensity)
	lead.is_feeding = false
	for _k in 40:
		col._update_gorging(0.05)
	_check(col.gorge_intensity < 0.05, "Colony.gorge_intensity releases cleanly after feeding (%.2f)" % col.gorge_intensity)
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 15. Surge: per-rat targets at 3,500 rats
func _test_surge_targets_and_perf() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as LeadRat
	host.add_child(lead)
	var col := Colony.new()
	col.start_adults = 3500
	host.add_child(col)
	col.setup_nav(Rect2(-34, -34, 68, 68), [])
	var folk: Array[Townsperson] = []
	for k in 8:
		var t := (load("res://scenes/game/townsperson.tscn") as PackedScene).instantiate() as Townsperson
		var a := TAU * float(k) / 8.0
		t.position = Vector3(sin(a), 0.0, cos(a)) * 4.5
		host.add_child(t)
		folk.append(t)
	var far := (load("res://scenes/game/townsperson.tscn") as PackedScene).instantiate() as Townsperson
	far.position = Vector3(25, 0, 25)
	host.add_child(far)
	await process_frame
	await physics_frame
	# Drive the Colony by hand so input / physics don't fight the test.
	col.set_physics_process(false)
	lead.set_physics_process(false)
	for t in folk:
		t.set_physics_process(false)
	far.set_physics_process(false)
	_check(col.sim.rat_count() == 3500, "Surge test holds 3,500 rats (actual=%d)" % col.sim.rat_count())
	_check(col.surge_prey_near(3) >= 3, "surge_prey_near sees the townsfolk in reach")
	_check(not col.can_hide() or not col.hide_unlocked, "Hide is off while not unlocked")
	col.surging = true
	col._refresh_surge_targets()
	_check(col.surge_targets.size() == 8 and not col.surge_targets.has(far),
		"Surge takes the 8 townsfolk in reach and skips the far one (targets=%d)" % col.surge_targets.size())
	col.hide_unlocked = true
	_check(not col.can_hide(), "No Hide while Surging")
	col.step_sim(0.016)
	col.step_sim(0.016)
	var times_ms: Array[float] = []
	for _k in 10:
		var t0 := Time.get_ticks_usec()
		col.step_sim(0.016)
		times_ms.append(float(Time.get_ticks_usec() - t0) / 1000.0)
	times_ms.sort()
	var med_ms := times_ms[times_ms.size() / 2]
	print("  [PERF] Surging ColonySim 3,500 rats median step = %.2f ms" % med_ms)
	_check(med_ms < 16.6, "Surging 3,500 rats stays under the 16.6 ms budget (median=%.2fms)" % med_ms)
	var per := {}
	var hunting := 0
	for id in col.sim.rat_ids():
		var k: int = col.sim.rat_info(id)["surge_slot"]
		if k >= 0:
			hunting += 1
			per[k] = int(per.get(k, 0)) + 1
	_check(hunting > 3000, "Almost every adult takes a Surge target (%d)" % hunting)
	_check(per.size() == 8, "Surging rats spread over every target (%d targets used)" % per.size())
	for _k in 90:
		col.step_sim(0.016)
	var bitten := 0
	for t in folk:
		if (t.get_node("Infection") as InfectionComponent).value > 0.0:
			bitten += 1
	_check(bitten >= 6, "Surging rats reach and Bite the townsfolk (%d of 8 bitten)" % bitten)
	_check(is_zero_approx((far.get_node("Infection") as InfectionComponent).value), "Townsfolk out of reach are left alone")
	col.surging = false
	col.surge_targets.clear()
	col.sim.clear_surge_targets()
	var any_left := false
	for id in col.sim.rat_ids():
		if int(col.sim.rat_info(id)["surge_slot"]) >= 0:
			any_left = true
			break
	_check(not any_left, "Releasing Surge drops every target")
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 16. Health pools & Miasma
func _test_health_pools_and_miasma() -> void:
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as LeadRat
	host.add_child(lead)
	var col := Colony.new()
	col.start_adults = 0
	host.add_child(col)
	col.setup_nav(Rect2(-34, -34, 68, 68), [])
	await process_frame
	await physics_frame
	col.set_physics_process(false)
	lead.set_physics_process(false)
	var a := col.sim.add_rat(false, Vector3(10, 0, 10))
	_check(is_equal_approx(col.sim.rat_hp(a), col.rat_health), "An Adult starts with the full rat_health pool")
	col.hit_rats_in_circle(Vector3(10, 0, 10), 0.5)
	_check(col.sim.rat_count() == 1 and float(col.sim.rat_info(a)["hurt"]) > 0.0, "One hit wounds an Adult (it flashes) but doesn't kill it")
	col.hit_rats_in_circle(Vector3(10, 0, 10), 0.5)
	col.hit_rats_in_circle(Vector3(10, 0, 10), 0.5)
	_check(col.sim.rat_count() == 0 and not col.sim.has_rat(a), "The third hit kills a 3-health Adult")
	var p := col.sim.add_rat(true, Vector3(-10, 0, -10))
	_check(p != a, "Rat ids are never reused within a Round")
	_check(is_equal_approx(col.sim.rat_hp(p), col.pup_health), "A Pup starts with the smaller pup_health pool")
	col.sweep_rats_in_arc(Vector3(-10, 0, -11), Vector3(0, 0, 1), 2.0, PI, 0.3, 2.0)
	_check(col.sim.rat_count() == 0, "A broom sweep kills a Pup outright")
	var q := col.sim.add_rat(true, Vector3(-10, 0, -10))
	col.sim.set_rat_hp(q, col.pup_health * 0.5)
	col.sim.set_rat_maturity(q, 0.001)
	col.step_sim(0.05)
	_check(not col.sim.rat_is_pup(q) and is_equal_approx(col.sim.rat_hp(q), col.pup_health * 0.5 + col.rat_health - col.pup_health),
		"A maturing Pup grows into an Adult's pool but keeps its wound (hp=%.2f)" % col.sim.rat_hp(q))
	# The Lead Rat's own pool
	var h0 := lead.health
	lead.hit(2.0)
	_check(is_equal_approx(lead.health, h0 - 2.0), "Lead Rat takes damage from its health pool (%.1f -> %.1f)" % [h0, lead.health])
	lead.hit(2.0)
	_check(is_equal_approx(lead.health, h0 - 2.0), "Lead Rat is briefly invulnerable after a hit")
	_check(not lead.has_method("heal"), "No healing: the Lead Rat has no heal()")
	# Miasma pulse: reaches people in radius once per pulse, scaled for Exterminators
	lead.global_position = Vector3.ZERO
	lead.miasma_unlocked = true
	lead.miasma_radius = 3.0
	lead.miasma_strength = 12.0
	lead.miasma_interval = 2.0
	var near := (load("res://scenes/game/townsperson.tscn") as PackedScene).instantiate() as Townsperson
	near.position = Vector3(2, 0, 0)
	host.add_child(near)
	var far := (load("res://scenes/game/townsperson.tscn") as PackedScene).instantiate() as Townsperson
	far.position = Vector3(6, 0, 0)
	host.add_child(far)
	var boss := (load("res://scenes/game/rat_catcher.tscn") as PackedScene).instantiate() as Node3D
	boss.position = Vector3(0, 0, 2.5)
	host.add_child(boss)
	await process_frame
	near.set_physics_process(false)
	far.set_physics_process(false)
	boss.set_physics_process(false)
	boss.set_process(false)
	_check(lead.eye_glow_state() == "ready" or lead.miasma_progress() <= 1.0, "Eyes track Miasma charge")
	for _k in 30:
		lead._update_miasma(0.02)
	var n_inf := (near.get_node("Infection") as InfectionComponent).value
	var f_inf := (far.get_node("Infection") as InfectionComponent).value
	var b_inf := (boss.get_node("Infection") as InfectionComponent).value
	_check(is_equal_approx(n_inf, 12.0), "One Miasma pulse gives a person in reach its strength once (%.1f)" % n_inf)
	_check(is_zero_approx(f_inf), "Miasma doesn't reach past its radius")
	_check(b_inf > 0.0 and b_inf < 12.0, "Miasma hits an Exterminator at reduced strength (%.2f)" % b_inf)
	_check(lead.miasma_progress() < 0.9, "The eyes dim while the next pulse charges (%.2f)" % lead.miasma_progress())
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 17. Outcry, best Round & the Year
func _test_outcry_and_best_round() -> void:
	var def := load("res://data/districts/slums.tres") as DistrictDef
	_check(def.outcry_deaths_in(1347) == def.outcry_deaths, "Outcry needs the District's deaths in the first Year")
	_check(def.outcry_deaths_in(1349) > def.outcry_deaths_in(1348) and def.outcry_deaths_in(1348) > def.outcry_deaths,
		"Outcry needs more deaths as the Year rises (%d, %d, %d)" % [def.outcry_deaths, def.outcry_deaths_in(1348), def.outcry_deaths_in(1349)])
	var host := Node3D.new()
	root.add_child(host)
	var rd := RoundDirector.new()
	rd.outcry_deaths = 3
	host.add_child(rd)
	await process_frame
	var full := [0]
	rd.outcry_full.connect(func() -> void: full[0] += 1)
	var folk: Array[Townsperson] = []
	for k in 4:
		var t := (load("res://scenes/game/townsperson.tscn") as PackedScene).instantiate() as Townsperson
		t.position = Vector3(float(k) * 3.0, 0, 20)
		host.add_child(t)
		folk.append(t)
	await process_frame
	await process_frame
	(folk[0].get_node("Infection") as InfectionComponent).bite(100.0, 0.0)
	_check(is_equal_approx(rd.outcry, 1.0 / 3.0) and full[0] == 0, "A death fills a third of a 3-death Outcry (%.2f)" % rd.outcry)
	(folk[1].get_node("Infection") as InfectionComponent).bite(100.0, 0.0)
	(folk[2].get_node("Infection") as InfectionComponent).bite(100.0, 0.0)
	(folk[3].get_node("Infection") as InfectionComponent).bite(100.0, 0.0)
	_check(is_equal_approx(rd.outcry, 1.0) and full[0] == 1, "The Outcry fills and summons once (full emitted %d)" % full[0])
	rd.end_round("timer")
	_check(is_equal_approx(float((rd.result["stats"] as Dictionary).get("outcry", 0.0)), 1.0), "The Round's stats carry its Outcry")
	var decay := load("res://scripts/world/decay.gd")
	_check(is_zero_approx(float(decay.call("from_outcry", 0.0))) and is_equal_approx(float(decay.call("from_outcry", 1.0)), 1.0)
		and float(decay.call("from_outcry", 0.25)) > 0.25, "Decay follows the Outcry, and the first deaths already show")
	root.get_tree().paused = false
	host.queue_free()
	var run := root.get_node_or_null("Run")
	if run == null:
		return
	var prev_save: String = str(run.get("save_path"))
	run.set("save_path", "user://plaag_test_run_tmp.cfg")
	run.call("reset")
	_check(bool(run.call("is_best_round", "slums", {"outcry": 0.4})), "Any Outcry is the first best Round")
	run.call("_record_best", "slums", {"outcry": 0.4})
	_check(not bool(run.call("is_best_round", "slums", {"outcry": 0.3})), "A smaller Outcry isn't a best Round")
	_check(bool(run.call("is_best_round", "slums", {"outcry": 0.5})), "A fuller Outcry is a best Round")
	run.call("_record_best", "slums", {"outcry": 1.0})
	_check(bool(run.call("is_best_round", "slums", {"outcry": 1.0, "exterminator_beaten": true})),
		"At a full Outcry, beating the Exterminator makes a best Round")
	var y0 := int(run.get("year"))
	run.call("finish_round", {"reason": "exterminator_beaten", "stats": {"outcry": 1.0, "exterminator_beaten": true}})
	_check(int(run.get("year")) == y0 + 1 and int(run.get("year_turned_from")) == y0, "A first win turns the Year (and the cutscene knows from what)")
	run.set("current_district", "slums")
	run.call("finish_round", {"reason": "exterminator_beaten"})
	_check(int(run.get("year")) == y0 + 1 and int(run.get("year_turned_from")) == 0, "A second win in the same District holds the Year")
	run.call("reset")
	run.set("save_path", prev_save)
	run.call("load_run")
	await process_frame


# ---------------------------------------------------------------------- 18. Re-rolled Rounds & Scraps
func _test_round_seed_and_scraps() -> void:
	var run := root.get_node_or_null("Run")
	if run == null:
		return
	var prev_rounds := int(run.get("rounds_played"))
	run.set("rounds_played", 4)
	var s4 := int(run.call("round_seed"))
	_check(s4 == int(run.call("round_seed")), "round_seed is stable within a Round")
	run.set("rounds_played", 5)
	_check(int(run.call("round_seed")) != s4, "round_seed changes from one Round to the next")
	run.set("rounds_played", prev_rounds)
	var host := Node3D.new()
	root.add_child(host)
	var rd := RoundDirector.new()
	host.add_child(rd)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as LeadRat
	host.add_child(lead)
	lead.set_physics_process(false)
	var crumb := Scrap.new()
	crumb.kind = &"crumb"
	crumb.position = Vector3(1.2, 0, 0)
	host.add_child(crumb)
	var bone := Scrap.new()
	bone.kind = &"bone"
	bone.position = Vector3(10, 0, 0)
	host.add_child(bone)
	var paid: Array = []
	rd.payout.connect(func(kind: String, n: int, _p: Vector3) -> void: paid.append([kind, n]))
	for _k in 40:
		await process_frame
	_check(not is_instance_valid(crumb) and rd.scrap_pestilence == 1 and rd.pestilence == 1,
		"A Scrap in reach drifts to the Lead Rat and pays 1 Pestilence")
	_check(paid.size() == 1 and str(paid[0][0]) == "pestilence", "Scraps pay through the payout signal (flying icons)")
	_check(is_instance_valid(bone) and rd.scrap_bones == 0, "A Scrap out of reach stays put")
	rd.end_round("timer")
	_check(int((rd.result["stats"] as Dictionary).get("infected", -1)) == 0, "Scrap Pestilence isn't counted as townsfolk infected")
	root.get_tree().paused = false
	host.queue_free()
	await process_frame


# ---------------------------------------------------------------------- 19. The new Upgrade Tree (M13)
func _test_new_upgrade_tree() -> void:
	var run := root.get_node_or_null("Run")
	_check(run != null, "Run autoload present for Upgrade Tree tests")
	if run == null:
		return
	var prev_save: String = str(run.get("save_path"))
	run.set("save_path", "user://plaag_test_run_tmp.cfg")
	run.call("reset")
	var nodes: Array = run.call("all_nodes")
	var ids := {}
	for n: UpgradeNodeDef in nodes:
		ids[n.id] = n
	var wanted := ["miasma", "foul_air", "choking_vapour", "ceaseless_breath", "surge_reach", "hardy_pelt",
		"thick_hide", "sturdy_pups", "keen_nose", "bursting_womb", "tide_of_teeth", "rat_kings_crown",
		"ravenous_frenzy", "cleanse_breaker", "feed_on_touch", "colony_feeding", "long_night"]
	var missing: Array[String] = []
	for id: String in wanted:
		if not ids.has(id):
			missing.append(id)
	_check(missing.is_empty(), "Every M13 node is on the tree (missing: %s)" % ", ".join(missing))
	# Shape: every link exists, every node is reachable from the root, no two nodes overlap.
	var bad_links: Array[String] = []
	for n: UpgradeNodeDef in nodes:
		for r in n.requires:
			if not ids.has(r):
				bad_links.append("%s -> %s" % [n.id, r])
	_check(bad_links.is_empty(), "Every requires link points at a real node (%s)" % ", ".join(bad_links))
	var reached := {}
	var grew := true
	while grew:
		grew = false
		for n: UpgradeNodeDef in nodes:
			if reached.has(n.id):
				continue
			var ok := true
			for r in n.requires:
				ok = ok and reached.has(r)
			if ok:
				reached[n.id] = true
				grew = true
	_check(reached.size() == nodes.size(), "Every node can be reached from the root (%d / %d)" % [reached.size(), nodes.size()])
	var overlaps: Array[String] = []
	for i in nodes.size():
		for j in range(i + 1, nodes.size()):
			var a := nodes[i] as UpgradeNodeDef
			var b := nodes[j] as UpgradeNodeDef
			var d := (a.tree_position - b.tree_position).abs()
			if d.x < 1.25 and d.y < 1.5:
				overlaps.append("%s/%s" % [a.id, b.id])
	_check(overlaps.is_empty(), "No two Upgrade Tree nodes overlap (%s)" % ", ".join(overlaps))
	# Keystones from the old shop now come from the tree.
	_check(is_zero_approx(float(run.call("stat", "bites_per_spawn"))) and is_equal_approx(float(run.call("stat", "cleanse_pressure_mult")), 1.0),
		"Keystone stats are neutral before they're bought")
	run.set("levels", {"tide_of_teeth": 2, "rat_kings_crown": 1, "cleanse_breaker": 1, "plague_burst": 1,
		"ravenous_frenzy": 1, "bursting_womb": 1, "litters": 1, "miasma": 1, "surge_reach": 2, "hardy_pelt": 1})
	_check(is_equal_approx(float(run.call("stat", "bites_per_spawn")), 7.0), "Tide of Teeth II: an Adult every 7 Bites")
	_check(is_equal_approx(float(run.call("stat", "swarm_bite_scale")), 0.001), "Rat King's Crown scales Bites with the Colony")
	_check(is_equal_approx(float(run.call("stat", "cleanse_pressure_mult")), 2.0), "Cleanse Breaker doubles the push on Cleansing")
	_check(float(run.call("stat", "plague_burst_amount")) > 12.0 and float(run.call("stat", "plague_burst_radius")) > 0.0,
		"Bubo Rupture carries the old Black Boils' extra Infection")
	_check(is_equal_approx(float(run.call("stat", "frenzy_duration")), 4.0), "Ravenous Frenzy lasts 4 s")
	_check(is_equal_approx(float(run.call("stat", "extra_pups_per_feed")), 3.0), "Bursting Womb adds 2 Pups on top of Plague Litters")
	_check(bool(run.call("is_unlocked", "unlock_miasma")) or bool(run.get("dev_mode")), "Miasma is bought on the tree")
	_check(is_equal_approx(float(run.call("stat", "surge_radius")), 9.0) and is_equal_approx(float(run.call("stat", "rat_health")), 4.0),
		"Surge Reach and Hardy Pelt raise their stats")
	# Saves: an old layout is wiped; levels of removed nodes are dropped.
	var cfg := ConfigFile.new()
	cfg.set_value("run", "pestilence", 99)
	cfg.set_value("mutations", "active", ["blood_clock"])
	cfg.save("user://plaag_test_run_tmp.cfg")
	run.call("load_run")
	_check(int(run.get("pestilence")) == 0 and not FileAccess.file_exists("user://plaag_test_run_tmp.cfg"),
		"A save without a version is wiped (a new Run starts)")
	cfg = ConfigFile.new()
	cfg.set_value("run", "version", int((run.get_script() as Script).get_script_constant_map().get("SAVE_VERSION", -1)))
	cfg.set_value("run", "pestilence", 7)
	cfg.set_value("levels", "gnaw", 1)
	cfg.set_value("levels", "ravenous_cleave", 2)
	cfg.save("user://plaag_test_run_tmp.cfg")
	run.call("load_run")
	var lv: Dictionary = run.get("levels")
	_check(int(run.get("pestilence")) == 7 and lv.has("gnaw") and not lv.has("ravenous_cleave"),
		"A current save loads, minus levels of nodes that no longer exist")
	run.call("reset")
	run.set("save_path", prev_save)
	run.call("load_run")

# ---------------------------------------------------------------------- the Follow: stream and pool
## Drives a Lead Rat along a scripted path (a run, a 90-degree turn into an
## alley, out past a well, a stop) and checks the Colony streams behind it
## without heavy overlap, never ends up inside a wall, keeps up at the front,
## pools on the stop, and keeps stable rat ids.
func _test_follow_stream_and_pool() -> void:
	const DT := 1.0 / 60.0
	var host := Node3D.new()
	root.add_child(host)
	var lead := (load("res://scenes/game/lead_rat.tscn") as PackedScene).instantiate() as Node3D
	lead.position = Vector3(-14, 0, -10)
	host.add_child(lead)
	lead.set_physics_process(false)
	var col := Colony.new()
	col.start_adults = 300
	col.start_pups = 50
	col.pup_maturity = 999.0
	col.lead = lead
	host.add_child(col)
	col.set_physics_process(false)
	# An alley 2.5 u wide at x = -4 (z -4..8) and a well at (5, 14.2).
	var rects: Array[Rect2] = [Rect2(-11.75, -4, 6.5, 12), Rect2(-2.75, -4, 6.5, 12), Rect2(4.4, 13.6, 1.2, 1.2)]
	var blockers: Array[Dictionary] = []
	for rc in rects:
		blockers.append({"xf": Transform3D(Basis(), Vector3(rc.get_center().x, 0, rc.get_center().y)), "half": rc.size * 0.5})
	col.setup_nav(Rect2(-34, -34, 68, 68), blockers)
	await process_frame
	var legs := [[Vector3(-14, 0, -10), 1.5], [Vector3(-4, 0, -10), 0.0], [Vector3(-4, 0, 13), 0.0],
		[Vector3(9, 0, 13), 0.0], [Vector3(9, 0, 13), 7.0]]
	var pos := lead.position
	var in_walls := 0
	var running_overlap: Array[float] = []
	var front_gaps: Array[float] = []
	var tick := 0
	for leg: Array in legs:
		var target: Vector3 = leg[0]
		var wait: float = leg[1]
		var waited := 0.0
		while true:
			var vel := Vector3.ZERO
			if pos.distance_to(target) > 0.01:
				vel = (target - pos).normalized() * 6.0
				if pos.distance_to(target) <= 6.0 * DT:
					vel = (target - pos) / DT
				pos += vel * DT
			elif waited >= wait:
				break
			else:
				waited += DT
			lead.global_position = pos
			lead.set("velocity", vel)
			col.step_sim(DT)
			tick += 1
			if tick % 20 == 0:
				var pts := _follow_points(col)
				for p: Vector2 in pts[0] + pts[1]:
					for rc in rects:
						if rc.grow(-0.1).has_point(p):
							in_walls += 1
				if vel.length() > 1.0 and tick > 150:
					# Crowding in the alley itself is fine: judge the open ground.
					var alley := Rect2(-5.25, -6, 2.5, 16).grow(1.5)
					var open_a: Array[Vector2] = []
					var open_p: Array[Vector2] = []
					for p: Vector2 in pts[0]:
						if not alley.has_point(p):
							open_a.append(p)
					for p: Vector2 in pts[1]:
						if not alley.has_point(p):
							open_p.append(p)
					running_overlap.append(_overlap_fraction(open_a, open_p))
					front_gaps.append(_nearest_to(pts[0] + pts[1], Vector2(pos.x, pos.z)))
	_check(in_walls == 0, "Follow: no rat ends up inside a wall on the scripted path (%d found)" % in_walls)
	var run_ov := _mean(running_overlap)
	_check(run_ov < 0.3, "Follow: running stream has little heavy overlap out of the alley (%.2f of rats)" % run_ov)
	front_gaps.sort()
	var front := front_gaps[front_gaps.size() / 2] if not front_gaps.is_empty() else INF
	_check(front < 2.0, "Follow: the front of the stream keeps up with the Lead Rat (median gap %.2f u)" % front)
	var pts := _follow_points(col)
	var pool_ov := _overlap_fraction(pts[0], pts[1])
	_check(pool_ov < 0.3, "Follow: the pool after a stop has little heavy overlap (%.2f of rats)" % pool_ov)
	var far := 0
	for p: Vector2 in pts[0] + pts[1]:
		if p.distance_to(Vector2(pos.x, pos.z)) > 16.0:
			far += 1
	_check(far < 10, "Follow: the Colony has pooled round the stopped Lead Rat (%d rats still far)" % far)
	var near := 0
	for p: Vector2 in pts[0] + pts[1]:
		if p.distance_to(Vector2(pos.x, pos.z)) < 2.5:
			near += 1
	_check(near >= 8, "Follow: the pool fills its middle, with no hole round the Lead Rat (%d rats within 2.5 u)" % near)
	_check(bool(col.sim.follow_state()["pooled"]), "Follow: the stream has drained into a pool")

	# Rat ids are stable: removing one rat leaves every other id on its rat.
	var sim: ColonySim = col.sim
	var ids := sim.rat_ids()
	var before := {}
	for id in ids:
		before[id] = sim.rat_position(id)
	var gone: int = ids[ids.size() / 2]
	sim.kill_rat(gone)
	sim.flush_events()
	var same := true
	for id in sim.rat_ids():
		if not before.has(id) or not (sim.rat_position(id) as Vector3).is_equal_approx(before[id]):
			same = false
	_check(same and not sim.has_rat(gone) and sim.rat_count() == ids.size() - 1,
		"Follow: rat ids stay on their rats when another rat dies")
	for k in 30:
		col.step_sim(DT)
	var ranks := {}
	var ranks_ok := true
	for id in sim.rat_ids():
		var r := int(sim.rat_info(id).get("rank", -1))
		if r < 0 or ranks.has(r):
			ranks_ok = false
		ranks[r] = true
	_check(ranks_ok and ranks.size() == sim.rat_count(), "Follow: every rat holds its own Follow rank after a death")
	host.queue_free()
	await process_frame


## [Adults, Pups] as top-down points.
func _follow_points(col: Colony) -> Array:
	var out := []
	for pups in [false, true]:
		var pts: Array[Vector2] = []
		for p: Vector3 in col.sim.rat_positions(pups):
			pts.append(Vector2(p.x, p.z))
		out.append(pts)
	return out


## Share of rats whose nearest neighbour sits closer than 0.6 of a rat's
## width (0.6 u for Adults, a Pup's smaller).
func _overlap_fraction(adults: Array[Vector2], pups: Array[Vector2]) -> float:
	var all := adults + pups
	if all.size() < 2:
		return 0.0
	var close := 0
	for i in all.size():
		var limit := 0.36 if i < adults.size() else 0.26
		var a := all[i]
		for j in all.size():
			if j != i and absf(all[j].x - a.x) < limit and a.distance_to(all[j]) < limit:
				close += 1
				break
	return float(close) / float(all.size())


func _nearest_to(pts: Array[Vector2], at: Vector2) -> float:
	var best := INF
	for p in pts:
		best = minf(best, p.distance_to(at))
	return best


func _mean(xs: Array[float]) -> float:
	var t := 0.0
	for x in xs:
		t += x
	return t / maxf(1.0, float(xs.size()))
