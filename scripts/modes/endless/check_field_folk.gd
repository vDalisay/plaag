extends RefCounted
## Countryside townsfolk checks (run standalone via
## --endless-check --area=countryside --field-folk-check --seed=43):
##   1. Only the Countryside's kinds spawn (Crowd, Pressure ladder, Spawner).
##   2. A large Peasant Band stands and fights; thinning it below threshold breaks
##      it into flight; a small Peasant Band flees on sight.
##   3. A Reaper's scythe sweep is marked in enemy ink first, cuts only Followers
##      inside its arc, may wound the Lead Rat, and puts the Reaper on cooldown.
##   4. A Shepherd walks with 1-2 dogs; a dog harries (kills or scatters) edge
##      Followers and returns; killing the Shepherd makes his dogs run off.
##   5. Pilgrims flee when the swarm comes.
##   6. The Countryside raises the Hue and Cry and closes a ring-of-pitchforks
##      Cordon that breaks cleanly on a bitten gap.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const FieldFolk := preload("res://scripts/modes/endless/field_folk.gd")
const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")

const COUNTRYSIDE_KINDS: Array[String] = [
	"peasants", "pilgrims", "shepherds",
	"pitchfork_levy", "reapers", "flail_men", "harvest_reapers", "shire_muster",
]
const COUNTRYSIDE_HOSTILES: Array[String] = [
	"pitchfork_levy", "reapers", "flail_men", "harvest_reapers", "shire_muster",
]
const COUNTRYSIDE_LEVY_KINDS: Array[String] = [
	"pitchfork_levy", "flail_men", "shire_muster",
]
const NON_COUNTRYSIDE_KINDS: Array[String] = [
	"market", "flagellants",
	"ratters", "mob", "guards", "pikemen", "firewatch", "men_at_arms",
	"dockers", "fishwives",
	"sailors", "harbour_watch", "press_gang", "harbour_pikemen", "harbour_wardens",
	"corpse_bearers",
	"gravediggers", "pit_watch", "mattock_men", "pyre_keepers", "pit_wardens",
]


static func exercise(flow: Node, field_scene: Node) -> void:
	var area_id: String = str(field_scene.get("area_id"))
	var crowd: Node = field_scene.crowd
	var pressure: Node = crowd.pressure
	var folk: Node = crowd.fields
	flow.check(area_id == "countryside" and bool(crowd.is_countryside()) and folk != null,
		"Field folk: Countryside Crowd & mechanics active (area=%s, folk=%s)" % [area_id, str(folk != null)])
	if area_id != "countryside" or folk == null:
		return

	var lead: Node3D = field_scene._rat
	var colony: Node = field_scene._colony
	var sim: ColonySim = colony.sim
	var nav: NavField = colony.nav
	var d: RoundDirector = field_scene.director
	var was_god: bool = bool(lead.god_mode)
	var was_next_hand: float = float(field_scene.next_hand)
	var was_rites_paused: bool = bool(field_scene.rites.paused)
	var area_start := float(d.area_started_at)
	var was_elapsed: float = float(d.elapsed)
	var was_vigil: float = float(d.vigilance)
	var was_v_from: float = float(d._v_from)
	var was_t_from: float = float(d._t_from)
	var was_step: int = int(d.step)
	var staged: Array[Person] = []
	var staged_bands: Array[RefCounted] = []

	lead.god_mode = true
	field_scene.next_hand = INF
	field_scene.rites.paused = true
	_clear_interrupts(field_scene)
	await flow.get_tree().physics_frame
	await flow.get_tree().physics_frame

	# 1. Only the Countryside's kinds spawn (Crowd tables, pressure ladder, spawner, live bands).
	var kinds_only_fields := true
	for k_v: Variant in crowd.KINDS.keys():
		var k: String = str(k_v)
		if not COUNTRYSIDE_KINDS.has(k) or NON_COUNTRYSIDE_KINDS.has(k):
			kinds_only_fields = false
	for hk_v: Variant in crowd.HOSTILE:
		var hk: String = str(hk_v)
		if not COUNTRYSIDE_HOSTILES.has(hk) or NON_COUNTRYSIDE_KINDS.has(hk):
			kinds_only_fields = false
	var ladder: PressureLadder = pressure.ladder
	var rung_ids: Array[String] = []
	for r: Dictionary in ladder.rungs:
		rung_ids.append(str(r.get("id", "")))
	flow.check(kinds_only_fields and rung_ids == COUNTRYSIDE_HOSTILES,
		"Field folk: Crowd and pressure ladder hold only Countryside kinds (rungs=%s)" % str(rung_ids))
	flow.check(ladder.active_kinds(0.5) == ["pitchfork_levy"]
		and ",".join(ladder.active_kinds(6.0)) == "pitchfork_levy,reapers,flail_men"
		and ",".join(ladder.active_kinds(10.5)) == "reapers,flail_men,harvest_reapers"
		and ladder.is_retired("pitchfork_levy", 10.5),
		"Field folk: Countryside pressure ladder runs its 3-kind turnover window")

	var pick_only_fields := true
	var picked_seen: Dictionary = {}
	for m: float in [0.5, 2.0, 4.0, 7.0, 11.0]:
		_set_town_minutes(d, m)
		for _draw in 5:
			var picked: String = crowd._pick_kind(m)
			picked_seen[picked] = true
			if not COUNTRYSIDE_KINDS.has(picked) or NON_COUNTRYSIDE_KINDS.has(picked):
				pick_only_fields = false
	_restore_clock(d, area_start, was_elapsed, was_vigil, was_v_from, was_t_from, was_step)
	var spawner_only_fields := true
	var test_rng := RandomNumberGenerator.new()
	test_rng.seed = 43
	for _r in 6:
		var res_def: TownsfolkDef = field_scene._spawner.resident_def(test_rng) as TownsfolkDef
		if res_def == null or not res_def.id.begins_with("countryside_"):
			spawner_only_fields = false
	for _s in 12:
		var td: TownsfolkDef = field_scene._spawner.pick_def(3.0, true) as TownsfolkDef
		if td == null or not td.id.begins_with("countryside_"):
			spawner_only_fields = false
	var existing_only_fields := true
	for b in crowd.bands:
		var bk: String = str(b.kind)
		if bk != "keepers" and bk != "retinue" and not COUNTRYSIDE_KINDS.has(bk):
			existing_only_fields = false
	flow.check(pick_only_fields and spawner_only_fields and existing_only_fields,
		"Field folk: only Countryside kinds spawn (picked=%s, spawner=%s, bands=%s)" % [
			str(picked_seen.keys()), str(spawner_only_fields), str(existing_only_fields)])

	# Stage the fighters in the Watch minute, before recruitment.
	_set_town_minutes(d, 3.5)
	# 2. Peasants: a large Band stands and fights, and breaks to flee once thinned below threshold;
	#    a small Band flees on sight.
	var base_xy: Vector2 = nav.resolve_xy(Vector2(lead.position.x, lead.position.z))
	var base_pos := Vector3(base_xy.x, 0.0, base_xy.y)
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	for p0: Person in crowd.people.duplicate():
		if FieldFolk.is_peasant(p0):
			crowd.leave(p0)
	await flow.get_tree().physics_frame

	var rallies_before: int = int(folk.peasant_rallies)
	var breaks_before: int = int(folk.peasant_breaks)
	var big_spot: Vector3 = _open_spot_near(nav, base_pos, 5.2)
	var big_band: RefCounted = crowd.new_band("peasants")
	big_band.anchor = big_spot
	big_band.home = big_spot
	big_band.waiting = 12
	crowd.bands.append(big_band)
	staged_bands.append(big_band)
	var big_peasants: Array[Person] = []
	for i in 12:
		var a: float = TAU * float(i) / 12.0
		var r: float = 1.2 + 0.35 * float(i % 3)
		var pxy: Vector2 = nav.resolve_xy(Vector2(big_spot.x + cos(a) * r, big_spot.z + sin(a) * r))
		var pp: Person = crowd.recruit(big_band, Vector3(pxy.x, 0.0, pxy.y), Vector2.ZERO)
		pp.infection.ward_left = 15.0
		pp.wait = 0.0
		staged.append(pp)
		big_peasants.append(pp)
	var t0: int = Run.now_ms()
	var big_fighting := 0
	while Run.now_ms() - t0 < 2500:
		_clear_interrupts(field_scene)
		big_fighting = 0
		for pp: Person in big_peasants:
			if is_instance_valid(pp) and pp.state in [Person.CHARGE, Person.STRIKE, Person.SWING, Person.JAB] and pp.hostile():
				big_fighting += 1
		if bool(big_band.roused) and big_fighting >= 8:
			break
		await flow.get_tree().physics_frame
	flow.check(bool(big_band.roused) and big_fighting >= 8 and int(folk.peasant_rallies) > rallies_before,
		"Field folk: large Peasant Band stands and fights (roused=%s, fighting=%d/12, rallies=%d)" % [
			str(big_band.roused), big_fighting, int(folk.peasant_rallies) - rallies_before])

	# Thin the large Band below PEASANT_STAND_THRESHOLD (kill 7 of 12, leaving 5 < 8).
	var killed_big := 0
	for pp: Person in big_peasants:
		if killed_big >= 7:
			break
		if is_instance_valid(pp) and crowd.people.has(pp):
			pp.infection.ward_left = 0.0
			pp.infection.catch_plague(0.0, 100000.0)
			killed_big += 1
	t0 = Run.now_ms()
	var survivors_fleeing := 0
	var survivors_fighting := 0
	while Run.now_ms() - t0 < 2000:
		_clear_interrupts(field_scene)
		survivors_fleeing = 0
		survivors_fighting = 0
		for pp: Person in big_peasants:
			if is_instance_valid(pp) and crowd.people.has(pp):
				if pp.state in [Person.PANIC, Person.SHELTER, Person.STEP] and pp.task == Person.NOTHING:
					survivors_fleeing += 1
				elif pp.state in [Person.CHARGE, Person.STRIKE, Person.SWING, Person.JAB]:
					survivors_fighting += 1
		if int(folk.peasant_breaks) > breaks_before and not bool(big_band.roused) and survivors_fleeing > 0 and survivors_fighting == 0:
			break
		await flow.get_tree().physics_frame
	flow.check(int(folk.peasant_breaks) > breaks_before and not bool(big_band.roused)
		and survivors_fleeing > 0 and survivors_fighting == 0,
		"Field folk: Peasant Band breaks and flees once below threshold (breaks=%d, roused=%s, fleeing=%d, fighting=%d)" % [
			int(folk.peasant_breaks) - breaks_before, str(big_band.roused), survivors_fleeing, survivors_fighting])
	for pp: Person in big_peasants:
		if is_instance_valid(pp):
			pp.infection.ward_left = 0.0
			if crowd.people.has(pp):
				crowd.leave(pp)

	# Stage a small Peasant Band of 4 (< 8) and confirm it flees immediately without fighting.
	var small_spot: Vector3 = _open_spot_near(nav, base_pos, 4.6)
	var small_band: RefCounted = crowd.new_band("peasants")
	small_band.anchor = small_spot
	small_band.home = small_spot
	small_band.waiting = 4
	crowd.bands.append(small_band)
	staged_bands.append(small_band)
	var small_peasants: Array[Person] = []
	for i in 4:
		var a: float = TAU * float(i) / 4.0 + 0.3
		var pxy: Vector2 = nav.resolve_xy(Vector2(small_spot.x + cos(a) * 1.1, small_spot.z + sin(a) * 1.1))
		var pp: Person = crowd.recruit(small_band, Vector3(pxy.x, 0.0, pxy.y), Vector2.ZERO)
		pp.infection.ward_left = 12.0
		pp.wait = 0.0
		staged.append(pp)
		small_peasants.append(pp)
	t0 = Run.now_ms()
	var small_fleeing := 0
	var small_fighting := 0
	while Run.now_ms() - t0 < 2000:
		_clear_interrupts(field_scene)
		small_fleeing = 0
		small_fighting = 0
		for pp: Person in small_peasants:
			if is_instance_valid(pp) and crowd.people.has(pp):
				if pp.state in [Person.PANIC, Person.SHELTER, Person.STEP]:
					small_fleeing += 1
				elif pp.state in [Person.CHARGE, Person.STRIKE, Person.SWING, Person.JAB]:
					small_fighting += 1
		if small_fleeing >= 3 and small_fighting == 0:
			break
		await flow.get_tree().physics_frame
	flow.check(not bool(small_band.roused) and small_fleeing > 0 and small_fighting == 0,
		"Field folk: small Peasant Band flees on sight without fighting (roused=%s, fleeing=%d, fighting=%d)" % [
			str(small_band.roused), small_fleeing, small_fighting])
	for pp: Person in small_peasants:
		if is_instance_valid(pp):
			pp.infection.ward_left = 0.0
			if crowd.people.has(pp):
				crowd.leave(pp)

	# 3. Reapers: scythe sweep is marked in enemy ink first, cuts only Followers inside its arc,
	#    may wound the Lead Rat, and enforces a per-Reaper cooldown.
	for p0: Person in crowd.people.duplicate():
		if FieldFolk.is_reaper(p0):
			crowd.leave(p0)
	folk.clear_sweeps()
	await flow.get_tree().physics_frame
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	var reap_spot: Vector3 = _open_spot_near(nav, base_pos, 3.0)
	var reap_band: RefCounted = crowd.new_band("reapers")
	reap_band.roused = true
	reap_band.anchor = reap_spot
	reap_band.home = reap_spot
	reap_band.waiting = 1
	crowd.bands.append(reap_band)
	staged_bands.append(reap_band)
	var reaper: Person = crowd.recruit(reap_band, reap_spot, Vector2.ZERO)
	reaper.state = Person.CHARGE
	reaper.wait = 0.0
	reaper.cooldown = 0.0
	reaper.infection.ward_left = 15.0
	folk._scythe_cd.erase(reaper.get_instance_id())
	staged.append(reaper)
	_ensure_ring_followers(sim, nav, base_pos, 8, 0.7)
	colony.sim.relayout()
	colony._emit_counts_changed()

	var started_before: int = int(folk.sweeps_started)
	var landed_before: int = int(folk.sweeps_landed)
	var kills_before: int = int(folk.sweep_kills)
	var lead_hits_before: int = int(folk.sweep_lead_hits)
	t0 = Run.now_ms()
	while (int(folk.sweeps_started) <= started_before or folk.active_sweeps.is_empty()) and Run.now_ms() - t0 < 2500:
		_clear_interrupts(field_scene)
		await flow.get_tree().physics_frame

	var marked_before_cut := false
	var premature_cut := false
	var inside_killed := 0
	var outside_killed := 0
	var lead_wounded := false
	var on_cooldown := false
	var saved_max_hp: float = float(lead.max_health)
	var saved_hp: float = float(lead.health)
	var saved_invuln: float = float(lead._invulnerable_left)
	if not folk.active_sweeps.is_empty():
		var s0: Dictionary = folk.active_sweeps[0]
		var z0: DangerZone = s0.get("zone") as DangerZone
		var arc_origin: Vector3 = s0["origin"] as Vector3
		var arc_dir: Vector3 = s0["dir"] as Vector3
		var arc_radius: float = float(s0["radius"])
		var arc_half: float = float(s0["half"])
		var arc_feet: float = float(s0["feet"])
		marked_before_cut = z0 != null and is_instance_valid(z0) and z0.is_active() \
			and z0.arc_half > 0.0 and int(folk.sweeps_landed) == landed_before and int(folk.sweep_kills) == kills_before

		# Clear trigger followers so only the staged inside/outside groups test the arc cut cleanly.
		for eid: int in sim.rat_ids():
			sim.kill_rat(eid)
		sim.flush_events()
		# Find an unblocked spot strictly inside the arc and one strictly outside (behind the Reaper).
		var inside_pt: Vector3 = _find_arc_spot(nav, arc_origin, arc_dir, arc_radius, arc_half, arc_feet, true)
		var outside_pt: Vector3 = _find_arc_spot(nav, arc_origin, arc_dir, arc_radius, arc_half, arc_feet, false)
		var inside_ids: Array[int] = _spawn_followers_at(sim, inside_pt, 5)
		var outside_ids: Array[int] = _spawn_followers_at(sim, outside_pt, 5)
		lead.max_health = maxf(saved_max_hp, 100.0)
		lead.health = 100.0
		lead._invulnerable_left = 0.0
		lead.god_mode = false
		lead.position = Vector3(inside_pt.x, lead.position.y, inside_pt.z)
		lead.velocity = Vector3.ZERO

		t0 = Run.now_ms()
		while int(folk.sweeps_landed) <= landed_before and Run.now_ms() - t0 < 2500:
			_clear_interrupts(field_scene)
			if not folk.active_sweeps.is_empty() and int(folk.sweep_kills) > kills_before:
				premature_cut = true
			for rid: int in inside_ids:
				if sim.has_rat(rid):
					sim.set_rat_position(rid, inside_pt)
			for rid: int in outside_ids:
				if sim.has_rat(rid):
					sim.set_rat_position(rid, outside_pt)
			lead.position = Vector3(inside_pt.x, lead.position.y, inside_pt.z)
			lead.velocity = Vector3.ZERO
			lead.health = 100.0
			lead._invulnerable_left = 0.0
			await flow.get_tree().physics_frame

		for rid: int in inside_ids:
			if not sim.has_rat(rid):
				inside_killed += 1
			else:
				sim.kill_rat(rid)
		for rid: int in outside_ids:
			if not sim.has_rat(rid):
				outside_killed += 1
			else:
				sim.kill_rat(rid)
		colony.settle()
		lead_wounded = float(lead.health) < 100.0 and int(folk.sweep_lead_hits) > lead_hits_before
		on_cooldown = folk._scythe_cd.has(reaper.get_instance_id()) and float(folk._scythe_cd[reaper.get_instance_id()]) > 0.5
	lead.god_mode = true
	lead.max_health = saved_max_hp
	lead.health = saved_hp
	lead._invulnerable_left = saved_invuln
	flow.check(marked_before_cut and not premature_cut and int(folk.sweeps_landed) > landed_before,
		"Field folk: Reaper marks wide scythe arc in enemy ink before cutting (marked=%s, premature=%s, landed=%d)" % [
			str(marked_before_cut), str(premature_cut), int(folk.sweeps_landed) - landed_before])
	flow.check(inside_killed > 0 and outside_killed == 0 and lead_wounded and on_cooldown,
		"Field folk: Reaper cuts only Followers inside arc, may wound Lead Rat, and obeys cooldown (in_cut=%d, out_cut=%d, lead_hit=%s, cd=%s)" % [
			inside_killed, outside_killed, str(lead_wounded), str(on_cooldown)])
	folk.clear_sweeps()
	if is_instance_valid(reaper):
		reaper.infection.ward_left = 0.0
		if crowd.people.has(reaper):
			crowd.leave(reaper)

	# 4. Shepherds and their dogs: 1-2 dogs harry edge Followers (kill or scatter) and return;
	#    killing the Shepherd makes his dogs run off.
	for p0: Person in crowd.people.duplicate():
		if FieldFolk.is_shepherd(p0):
			crowd.leave(p0)
	folk.clear_dogs()
	await flow.get_tree().physics_frame
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	var shep_spot: Vector3 = _open_spot_near(nav, base_pos, 5.5)
	var shep_band: RefCounted = crowd.new_band("shepherds")
	shep_band.anchor = shep_spot
	shep_band.home = shep_spot
	shep_band.heading = Vector3.RIGHT
	shep_band.route.clear()
	shep_band.route.append(shep_spot + Vector3(32.0, 0.0, 0.0))
	shep_band.waiting = 1
	crowd.bands.append(shep_band)
	staged_bands.append(shep_band)
	var shepherd: Person = crowd.recruit(shep_band, shep_spot, Vector2.ZERO)
	shepherd.state = Person.MARCH
	shepherd.infection.ward_left = 15.0
	staged.append(shepherd)
	var shep_dogs: Array = folk.dogs_of(shepherd)
	for dg: Variant in shep_dogs:
		dg.set("harry_cd", 0.0)
		var dinf: InfectionComponent = dg.get("infection") as InfectionComponent
		if dinf != null:
			dinf.ward_left = 10.0
	var edge_xy: Vector2 = nav.resolve_xy(Vector2(
		lerpf(base_pos.x, shep_spot.x, 0.55),
		lerpf(base_pos.z, shep_spot.z, 0.55)
	))
	var edge_pt := Vector3(edge_xy.x, 0.0, edge_xy.y)
	_ensure_ring_followers(sim, nav, edge_pt, 8, 0.8)
	colony.sim.relayout()
	colony._emit_counts_changed()
	var harried_before: int = int(folk.dogs_harried)
	var dog_kills_before: int = int(folk.dog_kills)
	var dog_scatters_before: int = int(folk.dog_scatters)
	var returned_before: int = int(folk.dogs_returned)
	t0 = Run.now_ms()
	while Run.now_ms() - t0 < 4000:
		_clear_interrupts(field_scene)
		if int(folk.dogs_harried) > harried_before and int(folk.dogs_returned) > returned_before:
			break
		await flow.get_tree().physics_frame
	flow.check(shep_dogs.size() >= 1 and shep_dogs.size() <= 2
		and int(folk.dogs_harried) > harried_before
		and (int(folk.dog_kills) > dog_kills_before or int(folk.dog_scatters) > dog_scatters_before)
		and int(folk.dogs_returned) > returned_before,
		"Field folk: Shepherd's dog harries edge Followers and returns (dogs=%d, harried=%d, kills=%d, scatters=%d, returned=%d)" % [
			shep_dogs.size(), int(folk.dogs_harried) - harried_before,
			int(folk.dog_kills) - dog_kills_before, int(folk.dog_scatters) - dog_scatters_before,
			int(folk.dogs_returned) - returned_before])

	var fled_before: int = int(folk.dogs_fled)
	shepherd.infection.ward_left = 0.0
	shepherd.infection.catch_plague(0.0, 100000.0)
	await flow.wait_seconds(0.25)
	var all_fled := true
	for dg: Variant in shep_dogs:
		if is_instance_valid(dg) and int(dg.get("state")) != FieldFolk.Dog.State.FLEE:
			all_fled = false
	flow.check(int(folk.dogs_fled) > fled_before and all_fled,
		"Field folk: killing the Shepherd makes his dogs run off (fled=%d, all_fleeing=%s)" % [
			int(folk.dogs_fled) - fled_before, str(all_fled)])
	folk.clear_dogs()

	# 5. Pilgrims on the road to the Abbey: flee when the swarm approaches.
	for p0: Person in crowd.people.duplicate():
		if FieldFolk.is_pilgrim(p0):
			crowd.leave(p0)
	await flow.get_tree().physics_frame
	var pil_spot: Vector3 = _open_spot_near(nav, base_pos, 5.2)
	var pil_band: RefCounted = crowd.new_band("pilgrims")
	pil_band.anchor = pil_spot
	pil_band.home = pil_spot
	pil_band.heading = Vector3.RIGHT
	pil_band.route.clear()
	pil_band.route.append(pil_spot + Vector3(36.0, 0.0, 0.0))
	pil_band.waiting = 4
	crowd.bands.append(pil_band)
	staged_bands.append(pil_band)
	var pilgrims: Array[Person] = []
	for i in 4:
		var xy: Vector2 = nav.resolve_xy(Vector2(pil_spot.x + float(i % 2) * 1.1, pil_spot.z + float(i / 2) * 1.1))
		var pp: Person = crowd.recruit(pil_band, Vector3(xy.x, 0.0, xy.y), Vector2(float(i % 2), float(i / 2)))
		pp.state = Person.MARCH
		pp.infection.ward_left = 12.0
		staged.append(pp)
		pilgrims.append(pp)
	t0 = Run.now_ms()
	var pil_fleeing := 0
	var pil_fighting := 0
	while Run.now_ms() - t0 < 2500:
		_clear_interrupts(field_scene)
		pil_fleeing = 0
		pil_fighting = 0
		for pp: Person in pilgrims:
			if is_instance_valid(pp) and crowd.people.has(pp):
				if pp.state in [Person.PANIC, Person.SHELTER, Person.STEP]:
					pil_fleeing += 1
				elif pp.state in [Person.CHARGE, Person.STRIKE, Person.SWING, Person.JAB]:
					pil_fighting += 1
		if pil_fleeing >= 3 and pil_fighting == 0:
			break
		await flow.get_tree().physics_frame
	flow.check(pil_fleeing > 0 and pil_fighting == 0,
		"Field folk: Pilgrims flee when the swarm approaches (fleeing=%d, fighting=%d)" % [pil_fleeing, pil_fighting])
	for pp: Person in pilgrims:
		if is_instance_valid(pp):
			pp.infection.ward_left = 0.0
			if crowd.people.has(pp):
				crowd.leave(pp)

	# 6. Countryside Hue and Cry and Cordon (ring of pitchforks closing in).
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	# At 3.5 minutes pitchfork_levy and reapers are due; the staged clock skips announcements.
	pressure.announced["pitchfork_levy"] = true
	pressure.announced["reapers"] = true
	var hue_kind: String = pressure._pick_hue_kind()
	var hues_before: int = int(pressure.hue_and_cries)
	var hue_raised: bool = pressure.trigger_hue_and_cry(hue_kind, true, false)
	var hues_raised: int = int(pressure.hue_and_cries) - hues_before
	var hue_band: RefCounted = crowd.bands[-1] if hue_raised and not crowd.bands.is_empty() else null
	if hue_band != null and not (bool(hue_band.hue_and_cry) and str(hue_band.kind) == hue_kind):
		hue_band = null
	await flow.wait_seconds(0.35)
	var hue_chasing := false
	for p in crowd.people:
		if hue_band != null and p.band == hue_band and p.task == Person.LEAD and p.state == Person.CHARGE:
			hue_chasing = true
			break
	flow.check(COUNTRYSIDE_HOSTILES.has(hue_kind) and hue_raised and hues_raised == 1
		and hue_band != null and (hue_chasing or int(hue_band.waiting) > 0),
		"Field folk: Countryside raises the Hue and Cry (kind=%s, raised=%s, count=%d, chasing=%s)" % [
			hue_kind, str(hue_raised), hues_raised, str(hue_chasing)])

	if pressure.active_cordon != null:
		pressure._release_cordon(pressure.active_cordon, false)
	var cordons_before: int = int(pressure.cordons)
	var broken_before: int = int(pressure.cordons_broken)
	var cordon_raised: bool = pressure.trigger_cordon("", true)
	var cordon: RefCounted = pressure.active_cordon
	var cordon_band: RefCounted = cordon.band if cordon != null else null
	var cordon_kind: String = str(cordon.kind) if cordon != null else ""
	var start_radius: float = float(cordon.radius) if cordon != null else 0.0
	var forks_count := 0
	if cordon != null:
		for k in int(cordon.slot_count):
			var member: Person = cordon.slots[k] as Person
			if member != null and is_instance_valid(member) and member.prop in ["fork", "standard"]:
				forks_count += 1
	await flow.wait_seconds(0.35)
	var ring_closed: bool = cordon != null and float(cordon.radius) < start_radius - 0.05
	flow.check(cordon_raised and int(pressure.cordons) == cordons_before + 1
		and bool(pressure.cordon_active()) and cordon != null
		and COUNTRYSIDE_LEVY_KINDS.has(cordon_kind) and int(cordon.spawned) >= 10
		and forks_count >= 10 and ring_closed,
		"Field folk: Countryside closes a ring-of-pitchforks Cordon (kind=%s, spawned=%d, forks=%d, closed=%s)" % [
			cordon_kind, int(cordon.spawned) if cordon != null else 0, forks_count, str(ring_closed)])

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
	var levy_returned := false
	for p in crowd.people:
		if p.band == cordon_band and p.state == Person.CHARGE:
			levy_returned = true
			break
	flow.check(not bool(pressure.cordon_active()) and int(pressure.cordons_broken) == broken_before + 1
		and cordon_band != null and cordon_band.host == null and levy_returned,
		"Field folk: Countryside Cordon breaks on a bitten gap and survivors fight on")

	# Clean up staged Countryside folk cleanly.
	folk.clear_sweeps()
	folk.clear_dogs()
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
	field_scene.next_hand = was_next_hand
	field_scene.rites.paused = was_rites_paused
	lead.god_mode = was_god
	_clear_interrupts(field_scene)
	await flow.get_tree().physics_frame


static func _open_spot_near(nav: NavField, origin: Vector3, dist: float) -> Vector3:
	for i in 8:
		var a: float = TAU * float(i) / 8.0
		var cand := Vector2(origin.x + cos(a) * dist, origin.z + sin(a) * dist)
		if not nav.is_blocked_xy(cand.x, cand.y):
			return Vector3(cand.x, 0.0, cand.y)
	var fallback: Vector2 = nav.resolve_xy(Vector2(origin.x + dist, origin.z))
	return Vector3(fallback.x, 0.0, fallback.y)


static func _find_arc_spot(nav: NavField, origin: Vector3, dir: Vector3, radius: float, half: float, feet: float, want_inside: bool) -> Vector3:
	var angles: Array[float] = []
	var dists: Array[float] = []
	if want_inside:
		for a_in: float in [0.0, 0.35, -0.35, 0.65, -0.65]:
			angles.append(a_in)
		for d_in: float in [2.2, 1.7, 2.8, 1.3]:
			dists.append(d_in)
	else:
		for a_out: float in [PI, PI - 0.55, PI + 0.55, PI - 1.0, PI + 1.0]:
			angles.append(a_out)
		for d_out: float in [2.6, 2.1, 3.2, 1.7]:
			dists.append(d_out)
	for dist: float in dists:
		for ang: float in angles:
			var d_rot: Vector3 = dir.rotated(Vector3.UP, ang)
			var raw: Vector3 = origin + d_rot * dist
			var xy: Vector2 = nav.resolve_xy(Vector2(raw.x, raw.z))
			var pt := Vector3(xy.x, 0.0, xy.y)
			var inside: bool = DangerZone.arc_contains(origin, dir, radius, half, feet, pt)
			if inside == want_inside and not nav.is_blocked_xy(xy.x, xy.y):
				return pt
	var fallback_raw: Vector3 = origin + (dir * 2.0 if want_inside else -dir * 2.5)
	var fxy: Vector2 = nav.resolve_xy(Vector2(fallback_raw.x, fallback_raw.z))
	return Vector3(fxy.x, 0.0, fxy.y)


static func _spawn_followers_at(sim: ColonySim, at: Vector3, count: int) -> Array[int]:
	var out: Array[int] = []
	for _i in count:
		var rid: int = sim.add_rat(false, at, 0)
		if rid >= 0:
			sim.set_rat_position(rid, at)
			out.append(rid)
	return out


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
