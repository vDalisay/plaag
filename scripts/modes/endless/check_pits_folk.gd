extends RefCounted
## Plague Pits townsfolk checks (run standalone via
## --endless-check --area=pits --pits-folk-check --seed=43):
##   1. Only the Pits' kinds spawn (Crowd, Pressure ladder, Spawner).
##   2. A Corpse-bearer drops a corpse when startled that Followers feed on.
##   3. A Gravedigger's thrown earth lands on Followers only, and only after its mark.
##   4. A Flagellant's lash pushes Followers back, and the frenzy spreads to a neighbour.
##   5. The Pit Watch raises the Hue and Cry and closes a ring of fire that burns
##      a rat touching its line, breaking cleanly when a gap is bitten through.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const PitsFolk := preload("res://scripts/modes/endless/pits_folk.gd")
const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")

const PITS_KINDS: Array[String] = [
	"corpse_bearers", "flagellants",
	"gravediggers", "pit_watch", "mattock_men", "pyre_keepers", "pit_wardens",
]
const PITS_HOSTILES: Array[String] = [
	"gravediggers", "pit_watch", "mattock_men", "pyre_keepers", "pit_wardens",
]
const PITS_WATCH_KINDS: Array[String] = [
	"pit_watch", "pyre_keepers", "pit_wardens",
]
const NON_PITS_KINDS: Array[String] = [
	"market", "pilgrims",
	"ratters", "mob", "guards", "pikemen", "firewatch", "men_at_arms",
	"dockers", "fishwives",
	"sailors", "harbour_watch", "press_gang", "harbour_pikemen", "harbour_wardens",
]


static func exercise(flow: Node, pits_scene: Node) -> void:
	var area_id: String = str(pits_scene.get("area_id"))
	var crowd: Node = pits_scene.crowd
	var pressure: Node = crowd.pressure
	var folk: Node = crowd.pits
	flow.check(area_id == "pits" and bool(crowd.is_pits()) and folk != null,
		"Pits folk: Plague Pits Crowd & mechanics active (area=%s, folk=%s)" % [area_id, str(folk != null)])
	if area_id != "pits" or folk == null:
		return

	var lead: Node3D = pits_scene._rat
	var colony: Node = pits_scene._colony
	var sim: ColonySim = colony.sim
	var nav: NavField = colony.nav
	var d: RoundDirector = pits_scene.director
	var was_god: bool = bool(lead.god_mode)
	var was_next_hand: float = float(pits_scene.next_hand)
	var was_rites_paused: bool = bool(pits_scene.rites.paused)
	var was_colony_feed: bool = bool(colony.colony_feed)
	var area_start := float(d.area_started_at)
	var was_elapsed: float = float(d.elapsed)
	var was_vigil: float = float(d.vigilance)
	var was_v_from: float = float(d._v_from)
	var was_t_from: float = float(d._t_from)
	var was_step: int = int(d.step)
	var staged: Array[Person] = []
	var staged_bands: Array[RefCounted] = []

	lead.god_mode = true
	pits_scene.next_hand = INF
	pits_scene.rites.paused = true
	_clear_interrupts(pits_scene)
	await flow.get_tree().physics_frame
	await flow.get_tree().physics_frame

	# 1. Only the Pits' kinds spawn (Crowd tables, pressure ladder, spawner, live bands).
	var kinds_only_pits := true
	for k_v: Variant in crowd.KINDS.keys():
		var k: String = str(k_v)
		if not PITS_KINDS.has(k) or NON_PITS_KINDS.has(k):
			kinds_only_pits = false
	for hk_v: Variant in crowd.HOSTILE:
		var hk: String = str(hk_v)
		if not PITS_HOSTILES.has(hk) or NON_PITS_KINDS.has(hk):
			kinds_only_pits = false
	var ladder: PressureLadder = pressure.ladder
	var rung_ids: Array[String] = []
	for r: Dictionary in ladder.rungs:
		rung_ids.append(str(r.get("id", "")))
	flow.check(kinds_only_pits and rung_ids == PITS_HOSTILES,
		"Pits folk: Crowd and pressure ladder hold only Pits kinds (rungs=%s)" % str(rung_ids))
	flow.check(ladder.active_kinds(0.5) == ["gravediggers"]
		and ",".join(ladder.active_kinds(6.0)) == "gravediggers,pit_watch,mattock_men"
		and ",".join(ladder.active_kinds(10.5)) == "pit_watch,mattock_men,pyre_keepers"
		and ladder.is_retired("gravediggers", 10.5),
		"Pits folk: Pits pressure ladder runs its 3-kind turnover window")

	var pick_only_pits := true
	var picked_seen: Dictionary = {}
	for m: float in [0.5, 2.0, 4.0, 7.0, 11.0]:
		_set_town_minutes(d, m)
		for _draw in 5:
			var picked: String = crowd._pick_kind(m)
			picked_seen[picked] = true
			if not PITS_KINDS.has(picked) or NON_PITS_KINDS.has(picked):
				pick_only_pits = false
	_restore_clock(d, area_start, was_elapsed, was_vigil, was_v_from, was_t_from, was_step)
	var spawner_only_pits := true
	var test_rng := RandomNumberGenerator.new()
	test_rng.seed = 43
	for _r in 6:
		var res_def: TownsfolkDef = pits_scene._spawner.resident_def(test_rng) as TownsfolkDef
		if res_def == null or not res_def.id.begins_with("pits_"):
			spawner_only_pits = false
	for _s in 12:
		var td: TownsfolkDef = pits_scene._spawner.pick_def(3.0, true) as TownsfolkDef
		if td == null or not td.id.begins_with("pits_"):
			spawner_only_pits = false
	var existing_only_pits := true
	for b in crowd.bands:
		var bk: String = str(b.kind)
		if bk != "keepers" and bk != "retinue" and not PITS_KINDS.has(bk):
			existing_only_pits = false
	flow.check(pick_only_pits and spawner_only_pits and existing_only_pits,
		"Pits folk: only Pits kinds spawn (picked=%s, spawner=%s, bands=%s)" % [
			str(picked_seen.keys()), str(spawner_only_pits), str(existing_only_pits)])

	# 2. Corpse-bearers: drop a carried corpse when startled, and Followers feed on it.
	var base_xy: Vector2 = nav.resolve_xy(Vector2(lead.position.x, lead.position.z))
	var base_pos := Vector3(base_xy.x, 0.0, base_xy.y)
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	colony.colony_feed = true
	var drops_before: int = int(folk.corpses_dropped)
	var cb_band: RefCounted = crowd.new_band("corpse_bearers")
	cb_band.anchor = base_pos
	cb_band.home = base_pos
	cb_band.waiting = 3
	crowd.bands.append(cb_band)
	staged_bands.append(cb_band)
	var bearers: Array[Person] = []
	for i in 3:
		var a: float = TAU * float(i) / 3.0 + 0.2
		var cxy: Vector2 = nav.resolve_xy(Vector2(base_pos.x + cos(a) * 4.5, base_pos.z + sin(a) * 4.5))
		var cp: Person = crowd.recruit(cb_band, Vector3(cxy.x, 0.0, cxy.y), Vector2.ZERO)
		cp.infection.ward_left = 10.0
		cp.wait = 0.0
		cp.flee_wait = 0.0
		staged.append(cp)
		bearers.append(cp)
	var t0: int = Run.now_ms()
	while int(folk.corpses_dropped) <= drops_before and Run.now_ms() - t0 < 3000:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var dropped: Node3D = folk.last_dropped_corpse as Node3D
	var drop_valid: bool = int(folk.corpses_dropped) > drops_before and dropped != null and is_instance_valid(dropped) and dropped.is_in_group("corpses") and int(dropped.get("meals_left")) == 1
	flow.check(drop_valid,
		"Pits folk: Corpse-bearer drops a corpse into the existing food pool when the swarm comes (drops=%d, in_corpses=%s, meals=%d)" % [
			int(folk.corpses_dropped) - drops_before,
			str(dropped != null and is_instance_valid(dropped) and dropped.is_in_group("corpses")),
			int(dropped.get("meals_left")) if dropped != null and is_instance_valid(dropped) else -1])

	var followers_fed := false
	var births_before: int = int(colony.births)
	if drop_valid:
		var drop_pos: Vector3 = dropped.global_position
		# Park Lead Rat 4.8 m from the corpse: inside feed_lead_radius (7 m) so Followers feed,
		# outside Lead Rat's own 3.5 m feed reach so Followers eat it rather than Lead Rat.
		var lead_away: Vector3 = _open_spot_near(nav, drop_pos, 4.8)
		lead.position = Vector3(lead_away.x, lead.position.y, lead_away.z)
		lead.velocity = Vector3.ZERO
		_ensure_ring_followers(sim, nav, drop_pos, 10, 0.9)
		colony.sim.relayout()
		colony._emit_counts_changed()
		t0 = Run.now_ms()
		while Run.now_ms() - t0 < 3500:
			_clear_interrupts(pits_scene)
			lead.velocity = Vector3.ZERO
			if bool(dropped.get("eaten")) or int(dropped.get("meals_left")) <= 0:
				break
			await flow.get_tree().physics_frame
		await flow.get_tree().physics_frame
		await flow.get_tree().physics_frame
		followers_fed = (bool(dropped.get("eaten")) or int(dropped.get("meals_left")) <= 0) and int(colony.births) > births_before
	flow.check(followers_fed,
		"Pits folk: Followers feed on the dropped corpse and birth a Pup (eaten=%s, births=%d->%d)" % [
			str(dropped != null and is_instance_valid(dropped) and (bool(dropped.get("eaten")) or int(dropped.get("meals_left")) <= 0)),
			births_before, int(colony.births)])
	colony.colony_feed = was_colony_feed
	for cp: Person in bearers:
		if is_instance_valid(cp):
			cp.infection.ward_left = 0.0
			if crowd.people.has(cp):
				crowd.leave(cp)

	# 3. Gravediggers: thrown earth lands on Followers only, and only after its mark.
	for p0: Person in crowd.people.duplicate():
		if PitsFolk.is_gravedigger(p0):
			crowd.leave(p0)
	folk.clear_earth()
	await flow.get_tree().physics_frame
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	var dig_spot: Vector3 = _open_spot_near(nav, base_pos, 6.2)
	var dig_band: RefCounted = crowd.new_band("gravediggers")
	dig_band.roused = true
	dig_band.anchor = dig_spot
	dig_band.home = dig_spot
	dig_band.waiting = 2
	crowd.bands.append(dig_band)
	staged_bands.append(dig_band)
	# Stage the fighters in the Watch minute, before recruitment.
	_set_town_minutes(d, 3.5)
	var diggers: Array[Person] = []
	for i in 2:
		var dxy: Vector2 = nav.resolve_xy(Vector2(dig_spot.x + float(i) * 0.9, dig_spot.z))
		var dp: Person = crowd.recruit(dig_band, Vector3(dxy.x, 0.0, dxy.y), Vector2.ZERO)
		dp.state = Person.CHARGE
		dp.wait = 0.0
		dp.cooldown = 0.0
		dp.infection.ward_left = 12.0
		folk._earth_cd.erase(dp.get_instance_id())
		staged.append(dp)
		diggers.append(dp)
	_ensure_ring_followers(sim, nav, base_pos, 14, 0.9)
	colony.sim.relayout()
	colony._emit_counts_changed()
	var thrown_before: int = int(folk.earth_thrown)
	var landed_before: int = int(folk.earth_landed)
	var kills_before: int = int(folk.earth_kills)
	var saved_max_hp: float = float(lead.max_health)
	var saved_hp: float = float(lead.health)
	var saved_invuln: float = float(lead._invulnerable_left)
	lead.max_health = maxf(saved_max_hp, 100.0)
	lead.health = 100.0
	lead._invulnerable_left = 0.0
	lead.god_mode = false

	t0 = Run.now_ms()
	while (int(folk.earth_thrown) <= thrown_before or folk.earth_flights.is_empty()) and Run.now_ms() - t0 < 3000:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var marked_before_land := false
	var premature_kill := false
	var earth_target := base_pos
	if not folk.earth_flights.is_empty():
		var f0: Dictionary = folk.earth_flights[0]
		var z0: DangerZone = f0.get("zone") as DangerZone
		earth_target = f0["to"] as Vector3
		marked_before_land = z0 != null and is_instance_valid(z0) and z0.is_active() and int(folk.earth_landed) == landed_before and int(folk.earth_kills) == kills_before
		# Place Lead Rat and Followers directly on the marked landing spot while earth is in flight.
		lead.position = Vector3(earth_target.x, lead.position.y, earth_target.z)
		lead.velocity = Vector3.ZERO
		var placed_earth_rats: Array[int] = _ensure_ring_followers(sim, nav, earth_target, 12, 0.7)
		t0 = Run.now_ms()
		while int(folk.earth_landed) <= landed_before and Run.now_ms() - t0 < 2500:
			_clear_interrupts(pits_scene)
			if not folk.earth_flights.is_empty() and int(folk.earth_kills) > kills_before:
				premature_kill = true
			for rid: int in placed_earth_rats:
				if sim.has_rat(rid):
					sim.set_rat_position(rid, earth_target)
			# Keep Gravediggers at throwing range so melee swings cannot touch Lead Rat during earth flight.
			for dp: Person in diggers:
				if is_instance_valid(dp) and dp.position.distance_to(earth_target) < 4.5:
					dp.position = dig_spot
			await flow.get_tree().physics_frame
	var earth_kills_delta: int = int(folk.earth_kills) - kills_before
	var lead_untouched: bool = is_equal_approx(float(lead.health), 100.0)
	lead.god_mode = true
	lead.max_health = saved_max_hp
	lead.health = saved_hp
	lead._invulnerable_left = saved_invuln
	flow.check(marked_before_land and not premature_kill and int(folk.earth_landed) > landed_before,
		"Pits folk: Gravedigger marks the landing spot in enemy ink and earth lands only after its mark (marked=%s, premature=%s, landed=%d)" % [
			str(marked_before_land), str(premature_kill), int(folk.earth_landed) - landed_before])
	flow.check(earth_kills_delta > 0 and earth_kills_delta <= PitsFolk.EARTH_MATTOCK_KILLS and lead_untouched,
		"Pits folk: Gravedigger's earth buries Followers only and never hits the Lead Rat (kills=%d, lead_untouched=%s)" % [
			earth_kills_delta, str(lead_untouched)])
	folk.clear_earth()
	for dp: Person in diggers:
		if is_instance_valid(dp):
			dp.infection.ward_left = 0.0
			if crowd.people.has(dp):
				crowd.leave(dp)

	# 4. Flagellants: lash pushes Followers back, and frenzy spreads to a neighbour.
	for p0: Person in crowd.people.duplicate():
		if PitsFolk.is_flagellant(p0):
			crowd.leave(p0)
	folk._frenzy_left.clear()
	folk._lash_cd.clear()
	await flow.get_tree().physics_frame
	var flag_band: RefCounted = crowd.new_band("flagellants")
	flag_band.anchor = base_pos + Vector3(14.0, 0.0, 0.0)
	flag_band.home = base_pos
	flag_band.heading = Vector3.RIGHT
	flag_band.route.clear()
	flag_band.route.append(base_pos + Vector3(36.0, 0.0, 0.0))
	flag_band.waiting = 3
	crowd.bands.append(flag_band)
	staged_bands.append(flag_band)
	var f0_xy: Vector2 = nav.resolve_xy(Vector2(base_pos.x, base_pos.z))
	var f1_xy: Vector2 = nav.resolve_xy(Vector2(base_pos.x + 4.2, base_pos.z))
	var f2_xy: Vector2 = nav.resolve_xy(Vector2(base_pos.x + 4.6, base_pos.z + 1.4))
	var flagellants: Array[Person] = []
	for idx_xy: Array in [[0, f0_xy], [1, f1_xy], [2, f2_xy]]:
		var xy: Vector2 = idx_xy[1] as Vector2
		var fp: Person = crowd.recruit(flag_band, Vector3(xy.x, 0.0, xy.y), Vector2(float(idx_xy[0]), 0.0))
		fp.state = Person.MARCH
		fp.infection.ward_left = 10.0
		folk._lash_cd.erase(fp.get_instance_id())
		staged.append(fp)
		flagellants.append(fp)
	var f_lasher: Person = flagellants[0]
	var f_neighbour: Person = flagellants[1]
	# Put Followers close to f_lasher on the side away from f_neighbour so f_lasher lashes first.
	# Keep Lead Rat near rat_side so Followers stay pooled inside LASH_RADIUS until lashed.
	var rat_side_xy: Vector2 = nav.resolve_xy(Vector2(f_lasher.position.x - 1.4, f_lasher.position.z))
	var rat_side := Vector3(rat_side_xy.x, 0.0, rat_side_xy.y)
	var lead_near_xy: Vector2 = nav.resolve_xy(Vector2(f_lasher.position.x - 2.0, f_lasher.position.z))
	lead.position = Vector3(lead_near_xy.x, lead.position.y, lead_near_xy.y)
	lead.velocity = Vector3.ZERO
	var lash_rat_ids: Array[int] = _ensure_ring_followers(sim, nav, rat_side, 10, 0.45)
	colony.sim.relayout()
	colony._emit_counts_changed()
	var lashes_before: int = int(folk.lashes_landed)
	var lashed_before: int = int(folk.rats_lashed)
	var spreads_before: int = int(folk.frenzy_spreads)
	var lash_origin := f_lasher.position
	var d_lash_before: float = _mean_rat_dist(sim, lash_rat_ids, lash_origin)
	t0 = Run.now_ms()
	while int(folk.lashes_landed) <= lashes_before and Run.now_ms() - t0 < 2500:
		_clear_interrupts(pits_scene)
		lash_origin = f_lasher.position
		d_lash_before = _mean_rat_dist(sim, lash_rat_ids, lash_origin)
		await flow.get_tree().physics_frame
	for _f in 14:
		_clear_interrupts(pits_scene)
		await flow.get_tree().physics_frame
	var d_lash_after: float = _mean_rat_dist(sim, lash_rat_ids, lash_origin)
	flow.check(int(folk.lashes_landed) > lashes_before and int(folk.rats_lashed) > lashed_before and d_lash_after > d_lash_before + 0.35,
		"Pits folk: Flagellant's lash pushes Followers back (lashes=%d, rats=%d, dist %.2f->%.2f)" % [
			int(folk.lashes_landed) - lashes_before, int(folk.rats_lashed) - lashed_before, d_lash_before, d_lash_after])
	var neighbour_frenzied: bool = bool(folk.is_frenzied(f_neighbour))
	var faster_move: bool = float(folk.flagellant_speed_mult(f_neighbour)) > 1.0
	var faster_lash: bool = float(folk.flagellant_lash_cd(f_neighbour)) < PitsFolk.LASH_COOLDOWN
	flow.check(int(folk.frenzy_spreads) > spreads_before and neighbour_frenzied and faster_move and faster_lash,
		"Pits folk: Flagellant frenzy spreads to neighbour and speeds movement and lashes (spreads=%d, frenzied=%s, spd=%.2f, cd=%.2f)" % [
			int(folk.frenzy_spreads) - spreads_before, str(neighbour_frenzied),
			float(folk.flagellant_speed_mult(f_neighbour)), float(folk.flagellant_lash_cd(f_neighbour))])
	for fp: Person in flagellants:
		if is_instance_valid(fp):
			fp.infection.ward_left = 0.0
			if crowd.people.has(fp):
				crowd.leave(fp)

	# 5. The Pit Watch: raises Hue and Cry and closes a ring of fire that burns a rat touching it.
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	# At 3.5 minutes the Pit Watch is due; the staged clock skips its announcement.
	pressure.announced["pit_watch"] = true
	var hue_kind: String = pressure._pick_hue_kind()
	var hues_before: int = int(pressure.hue_and_cries)
	var hue_raised: bool = pressure.trigger_hue_and_cry(hue_kind, true, false)
	var hues_raised: int = int(pressure.hue_and_cries) - hues_before
	var hue_band: RefCounted = crowd.bands[-1] if hue_raised and not crowd.bands.is_empty() else null
	if hue_band != null and not (hue_band.hue_and_cry and str(hue_band.kind) == hue_kind):
		hue_band = null
	await flow.wait_seconds(0.35)
	var watch_chasing := false
	for p in crowd.people:
		if hue_band != null and p.band == hue_band and p.task == Person.LEAD and p.state == Person.CHARGE:
			watch_chasing = true
			break
	flow.check(PITS_WATCH_KINDS.has(hue_kind) and hue_raised and hues_raised == 1
		and hue_band != null and (watch_chasing or hue_band.waiting > 0),
		"Pits folk: Pit Watch raises the Hue and Cry (kind=%s, raised=%s, count=%d, band=%s, chasing=%s)" % [
			hue_kind, str(hue_raised), hues_raised, str(hue_band != null), str(watch_chasing)])

	if pressure.active_cordon != null:
		pressure._release_cordon(pressure.active_cordon, false)
	var cordons_before: int = int(pressure.cordons)
	var broken_before: int = int(pressure.cordons_broken)
	var cordon_raised: bool = pressure.trigger_cordon("", true)
	var cordon: RefCounted = pressure.active_cordon
	var cordon_band: RefCounted = cordon.band if cordon != null else null
	var cordon_kind: String = str(cordon.kind) if cordon != null else ""
	var fire_patches_now: int = flow.get_tree().get_nodes_in_group("fire_patches").size()
	flow.check(cordon_raised and int(pressure.cordons) == cordons_before + 1
		and bool(pressure.cordon_active()) and cordon != null
		and PITS_WATCH_KINDS.has(cordon_kind) and int(cordon.spawned) >= 10
		and bool(folk.fire_ring_active()) and fire_patches_now > 0,
		"Pits folk: Pit Watch forms a Cordon ring of fire (kind=%s, spawned=%d, fire_patches=%d)" % [
			cordon_kind, int(cordon.spawned) if cordon != null else 0, fire_patches_now])

	# Place a Follower rat directly on a living unblocked point of the closing fire ring line.
	var rat_burned := false
	var ring_closed := false
	if cordon != null:
		var start_radius: float = float(cordon.radius)
		var ring_slot := -1
		for k in int(cordon.slot_count):
			if not bool(cordon.valid_slot[k]) or bool(cordon.killed[k]):
				continue
			var ang: float = TAU * float(k) / float(cordon.slot_count)
			var pt: Vector3 = (cordon.center as Vector3) + Vector3(cos(ang), 0.0, sin(ang)) * start_radius
			if not nav.is_blocked_xy(pt.x, pt.z):
				ring_slot = k
				break
		if ring_slot < 0:
			for k in int(cordon.slot_count):
				if bool(cordon.valid_slot[k]) and not bool(cordon.killed[k]):
					ring_slot = k
					break
		if ring_slot >= 0:
			var ang: float = TAU * float(ring_slot) / float(cordon.slot_count)
			var ring_pt: Vector3 = (cordon.center as Vector3) + Vector3(cos(ang), 0.0, sin(ang)) * float(cordon.radius)
			var test_rat: int = sim.add_rat(false, ring_pt, 0)
			if test_rat >= 0:
				var start_rat_hp: float = sim.rat_hp(test_rat)
				var burns_before: int = int(folk.fire_ring_burns)
				t0 = Run.now_ms()
				while Run.now_ms() - t0 < 1200:
					_clear_interrupts(pits_scene)
					if not bool(cordon.active):
						break
					var cur_pt: Vector3 = (cordon.center as Vector3) + Vector3(cos(ang), 0.0, sin(ang)) * float(cordon.radius)
					if sim.has_rat(test_rat):
						sim.set_rat_position(test_rat, cur_pt)
					if not sim.has_rat(test_rat) or sim.rat_hp(test_rat) < start_rat_hp or int(folk.fire_ring_burns) > burns_before:
						rat_burned = true
						if float(cordon.radius) < start_radius - 0.05:
							break
					await flow.get_tree().physics_frame
				ring_closed = float(cordon.radius) < start_radius - 0.05
				if sim.has_rat(test_rat):
					sim.kill_rat(test_rat)
					colony.settle()
	flow.check(rat_burned and ring_closed,
		"Pits folk: Pit Watch closing ring of fire burns a rat that touches it (burned=%s, closed=%s, ring_burns=%d)" % [
			str(rat_burned), str(ring_closed), int(folk.fire_ring_burns)])

	if cordon != null:
		var slot_n: int = int(cordon.slot_count)
		var start := 0
		for s in slot_n:
			var run_ok := true
			for off in 4:
				var idx: int = (s + off) % slot_n
				var m: Person = cordon.slots[idx] as Person
				if not bool(cordon.valid_slot[idx]) or m == null or not is_instance_valid(m) or m.state == Person.AWAY:
					run_ok = false
					break
			if run_ok:
				start = s
				break
		var gap_killed := 0
		for off in slot_n:
			var idx: int = (start + off) % slot_n
			var member: Person = cordon.slots[idx] as Person
			if member != null and is_instance_valid(member) and member.state != Person.AWAY:
				member.infection.catch_plague(0.0, 100000.0)
				gap_killed += 1
				if gap_killed >= 4:
					break
	await flow.wait_seconds(0.25)
	var watch_returned := false
	for p in crowd.people:
		if p.band == cordon_band and p.state == Person.CHARGE:
			watch_returned = true
			break
	flow.check(not bool(pressure.cordon_active()) and int(pressure.cordons_broken) == broken_before + 1
		and not bool(folk.fire_ring_active()) and cordon_band != null and cordon_band.host == null and watch_returned,
		"Pits folk: Pit Watch Cordon breaks on a bitten gap, clears fire ring, and survivors hold ranks")

	# Clean up staged Pits folk cleanly.
	folk.clear_earth()
	folk.clear_fire_ring()
	if pressure.active_cordon != null:
		pressure._release_cordon(pressure.active_cordon, false)
	for p: Person in staged:
		if is_instance_valid(p) and crowd.people.has(p):
			p.infection.ward_left = 0.0
			crowd.leave(p)
	for b_clean: RefCounted in [hue_band, cordon_band]:
		if b_clean != null:
			b_clean.waiting = 0
			for p in crowd.people.duplicate():
				if is_instance_valid(p) and p.band == b_clean:
					crowd.leave(p)
	for sb: RefCounted in staged_bands:
		sb.waiting = 0
	_restore_clock(d, area_start, was_elapsed, was_vigil, was_v_from, was_t_from, was_step)
	colony.colony_feed = was_colony_feed
	pits_scene.next_hand = was_next_hand
	pits_scene.rites.paused = was_rites_paused
	lead.god_mode = was_god
	_clear_interrupts(pits_scene)
	await flow.get_tree().physics_frame


static func _open_spot_near(nav: NavField, origin: Vector3, dist: float) -> Vector3:
	for i in 8:
		var a: float = TAU * float(i) / 8.0
		var cand := Vector2(origin.x + cos(a) * dist, origin.z + sin(a) * dist)
		if not nav.is_blocked_xy(cand.x, cand.y):
			return Vector3(cand.x, 0.0, cand.y)
	var fallback: Vector2 = nav.resolve_xy(Vector2(origin.x + dist, origin.z))
	return Vector3(fallback.x, 0.0, fallback.y)


static func _ensure_ring_followers(sim: ColonySim, nav: NavField, center: Vector3, want: int, radius: float) -> Array[int]:
	var ids: PackedInt32Array = sim.rat_ids()
	var out: Array[int] = []
	for rid: int in ids:
		out.append(rid)
	while out.size() < want:
		var a: float = TAU * float(out.size()) / float(maxi(1, want))
		var xy: Vector2 = nav.resolve_xy(Vector2(center.x + cos(a) * radius, center.z + sin(a) * radius))
		var rid: int = sim.add_rat(false, Vector3(xy.x, 0.0, xy.y), 0)
		if rid < 0:
			break
		out.append(rid)
	var take: int = mini(want, out.size())
	var placed: Array[int] = []
	for i in take:
		var a: float = TAU * float(i) / float(maxi(1, take))
		var xy: Vector2 = nav.resolve_xy(Vector2(center.x + cos(a) * radius, center.z + sin(a) * radius))
		var rid: int = out[i]
		sim.set_rat_position(rid, Vector3(xy.x, 0.0, xy.y))
		placed.append(rid)
	return placed


static func _mean_rat_dist(sim: ColonySim, ids: Array[int], target: Vector3) -> float:
	var sum := 0.0
	var count := 0
	for rid: int in ids:
		if sim.has_rat(rid):
			var pos: Vector3 = sim.rat_position(rid)
			sum += Vector2(pos.x - target.x, pos.z - target.z).length()
			count += 1
	return sum / float(maxi(1, count))


static func _set_town_minutes(d: RoundDirector, target_min: float) -> void:
	d._t_from = d.elapsed
	d._v_from = target_min
	d.area_started_at = d.elapsed - target_min * 60.0
	d.vigilance = target_min
	d.step = floori(target_min)


static func _restore_clock(d: RoundDirector, area_start: float, elapsed: float, vigil: float, v_from: float, t_from: float, step_val: int) -> void:
	d.elapsed = elapsed
	d.area_started_at = area_start
	d.vigilance = vigil
	d._v_from = v_from
	d._t_from = t_from
	d.step = step_val


static func _clear_interrupts(scene_node: Node) -> void:
	if scene_node.picker.visible and not scene_node.picker.closing:
		scene_node.picker.select("")
	if scene_node.announce != null and bool(scene_node.announce.call("playing")):
		scene_node.announce.call("leave")
	if scene_node.church.page.modal and not bool(scene_node.church.page.get("won")):
		scene_node.church.page._dismiss()
