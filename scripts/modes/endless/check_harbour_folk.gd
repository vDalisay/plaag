extends RefCounted
## Harbour townsfolk checks (called from check_areas.gd after Walk on enters the
## Harbour, and standalone via --endless-check --area=harbour --harbour-folk-check):
##   1. Only Harbour's kinds spawn (Crowd, Pressure ladder, Spawner).
##   2. Dockers mill as the Harbour's everyday passive Crowd.
##   3. A fleeing Fishwife flings fish guts whose lure pulls nearby Follower rats
##      off course to feed and never pulls the Lead Rat.
##   4. Sailors with boathooks gather into an active knot of 3..5, fight harder
##      in the knot than apart, and hook a Follower rat out of the swarm.
##   5. The Harbour Watch holds longer pike reach, raises the Hue and Cry, and
##      forms and breaks the Cordon.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const HarbourFolk := preload("res://scripts/modes/endless/harbour_folk.gd")
const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")

const HARBOUR_KINDS: Array[String] = [
	"dockers", "fishwives",
	"sailors", "harbour_watch", "press_gang", "harbour_pikemen", "harbour_wardens",
]
const HARBOUR_HOSTILES: Array[String] = [
	"sailors", "harbour_watch", "press_gang", "harbour_pikemen", "harbour_wardens",
]
const HARBOUR_WATCH_KINDS: Array[String] = [
	"harbour_watch", "harbour_pikemen", "harbour_wardens",
]
const TOWN_KINDS: Array[String] = [
	"market", "pilgrims", "flagellants",
	"ratters", "mob", "guards", "pikemen", "firewatch", "men_at_arms",
]


static func exercise(flow: Node, harbour: Node) -> void:
	var area_id: String = str(harbour.get("area_id"))
	var crowd: Node = harbour.crowd
	var pressure: Node = crowd.pressure
	var folk: Node = crowd.harbour
	flow.check(area_id == "harbour" and bool(crowd.is_harbour()) and folk != null,
		"Harbour folk: Harbour Crowd & mechanics active (area=%s, folk=%s)" % [area_id, str(folk != null)])
	if area_id != "harbour" or folk == null:
		return

	var lead: Node3D = harbour._rat
	var colony: Node = harbour._colony
	var sim: ColonySim = colony.sim
	var nav: NavField = colony.nav
	var d: RoundDirector = harbour.director
	var was_god: bool = lead.god_mode
	var was_next_hand: float = harbour.next_hand
	var was_rites_paused: bool = harbour.rites.paused
	var area_start := float(d.area_started_at)
	var was_elapsed: float = d.elapsed
	var was_vigil: float = d.vigilance
	var was_v_from: float = d._v_from
	var was_t_from: float = d._t_from
	var was_step: int = d.step
	var staged: Array[Person] = []
	var staged_bands: Array[RefCounted] = []

	lead.god_mode = true
	harbour.next_hand = INF
	harbour.rites.paused = true
	_clear_interrupts(harbour)
	await flow.get_tree().physics_frame
	await flow.get_tree().physics_frame

	# 1. Only Harbour's kinds spawn (Crowd tables, pressure ladder, spawner, live bands).
	var kinds_only_harbour := true
	for k_v: Variant in crowd.KINDS.keys():
		var k: String = str(k_v)
		if not HARBOUR_KINDS.has(k) or TOWN_KINDS.has(k):
			kinds_only_harbour = false
	for hk_v: Variant in crowd.HOSTILE:
		var hk: String = str(hk_v)
		if not HARBOUR_HOSTILES.has(hk) or TOWN_KINDS.has(hk):
			kinds_only_harbour = false
	var ladder: PressureLadder = pressure.ladder
	var rung_ids: Array[String] = []
	for r: Dictionary in ladder.rungs:
		rung_ids.append(str(r.get("id", "")))
	flow.check(kinds_only_harbour and rung_ids == HARBOUR_HOSTILES,
		"Harbour folk: Crowd and pressure ladder hold only Harbour kinds (rungs=%s)" % str(rung_ids))
	flow.check(ladder.active_kinds(0.5) == ["sailors"]
		and ",".join(ladder.active_kinds(6.0)) == "sailors,harbour_watch,press_gang"
		and ",".join(ladder.active_kinds(10.5)) == "harbour_watch,press_gang,harbour_pikemen"
		and ladder.is_retired("sailors", 10.5),
		"Harbour folk: Harbour pressure ladder runs its 3-kind turnover window")

	var pick_only_harbour := true
	var picked_seen: Dictionary = {}
	for m: float in [0.5, 2.0, 4.0, 7.0, 11.0]:
		_set_town_minutes(d, m)
		for _draw in 5:
			var picked: String = crowd._pick_kind(m)
			picked_seen[picked] = true
			if not HARBOUR_KINDS.has(picked) or TOWN_KINDS.has(picked):
				pick_only_harbour = false
	_restore_clock(d, area_start, was_elapsed, was_vigil, was_v_from, was_t_from, was_step)
	var spawner_only_harbour := true
	var test_rng := RandomNumberGenerator.new()
	test_rng.seed = 43
	for _r in 6:
		var res_def: TownsfolkDef = harbour._spawner.resident_def(test_rng) as TownsfolkDef
		if res_def == null or not res_def.id.begins_with("harbour_"):
			spawner_only_harbour = false
	for _s in 12:
		var td: TownsfolkDef = harbour._spawner.pick_def(3.0, true) as TownsfolkDef
		if td == null or not td.id.begins_with("harbour_"):
			spawner_only_harbour = false
	var existing_only_harbour := true
	for b in crowd.bands:
		var bk: String = str(b.kind)
		if bk != "keepers" and bk != "retinue" and not HARBOUR_KINDS.has(bk):
			existing_only_harbour = false
	flow.check(pick_only_harbour and spawner_only_harbour and existing_only_harbour,
		"Harbour folk: only Harbour kinds spawn (picked=%s, spawner=%s, bands=%s)" % [
			str(picked_seen.keys()), str(spawner_only_harbour), str(existing_only_harbour)])

	# 2. Dockers: common everyday Crowd milling in the Harbour.
	var base_xy: Vector2 = nav.resolve_xy(Vector2(lead.position.x, lead.position.z))
	var base_pos := Vector3(base_xy.x, 0.0, base_xy.y)
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	var dock_band: RefCounted = crowd.new_band("dockers")
	dock_band.anchor = base_pos
	dock_band.home = base_pos
	dock_band.waiting = 5
	crowd.bands.append(dock_band)
	staged_bands.append(dock_band)
	var dockers_alive := 0
	for i in 5:
		var a: float = TAU * float(i) / 5.0
		var dxy: Vector2 = nav.resolve_xy(Vector2(base_pos.x + cos(a) * 6.5, base_pos.z + sin(a) * 6.5))
		var dp: Person = crowd.recruit(dock_band, Vector3(dxy.x, 0.0, dxy.y), Vector2.ZERO)
		staged.append(dp)
		if dp != null and dp.state == Person.MILL:
			dockers_alive += 1
	flow.check(dock_band.kind == "dockers" and dock_band.style == "market" and dockers_alive == 5,
		"Harbour folk: Dockers spawn and mill as the Harbour's common Crowd (%d/5)" % dockers_alive)

	# 3. Fishwives: flee and fling fish guts that pull nearby Followers, never the Lead Rat.
	folk.clear_lures()
	_ensure_ring_followers(sim, nav, base_pos, 18, 2.2)
	colony.sim.relayout()
	colony._emit_counts_changed()
	var lead_start := Vector3(lead.position.x, lead.position.y, lead.position.z)
	lead.velocity = Vector3.ZERO
	var guts_before: int = int(folk.guts_thrown)
	var lures_before: int = int(folk.lures_landed)
	var lured_before: int = int(folk.rats_lured)

	var fw_band: RefCounted = crowd.new_band("fishwives")
	fw_band.anchor = base_pos
	fw_band.home = base_pos
	fw_band.waiting = 4
	crowd.bands.append(fw_band)
	staged_bands.append(fw_band)
	var fishwives: Array[Person] = []
	for i in 4:
		var a: float = TAU * float(i) / 4.0 + 0.3
		var fxy: Vector2 = nav.resolve_xy(Vector2(base_pos.x + cos(a) * 4.2, base_pos.z + sin(a) * 4.2))
		var fp: Person = crowd.recruit(fw_band, Vector3(fxy.x, 0.0, fxy.y), Vector2.ZERO)
		fp.infection.ward_left = 10.0
		fp.wait = 0.0
		fp.flee_wait = 0.0
		folk._fishwife_cd.erase(fp.get_instance_id())
		staged.append(fp)
		fishwives.append(fp)

	# Wait for fleeing Fishwives to naturally fling guts and for at least one gut lure to land.
	var landed_lure: Dictionary = {}
	var t0: int = Run.now_ms()
	while Run.now_ms() - t0 < 3500:
		_clear_interrupts(harbour)
		if not folk.lures.is_empty():
			var first_lure: Dictionary = folk.lures[0]
			var pulled: Array = first_lure["rats"] as Array
			if not pulled.is_empty():
				landed_lure = first_lure
				break
		await flow.get_tree().physics_frame

	var lure_at := Vector3.ZERO
	var pulled_ids: Array[int] = []
	var d_before := 0.0
	var d_after := 0.0
	if not landed_lure.is_empty():
		lure_at = landed_lure["at"] as Vector3
		for rid_v: Variant in (landed_lure["rats"] as Array):
			pulled_ids.append(int(rid_v))
		d_before = _mean_rat_dist(sim, pulled_ids, lure_at)
		for _f in 42:
			_clear_interrupts(harbour)
			await flow.get_tree().physics_frame
		d_after = _mean_rat_dist(sim, pulled_ids, lure_at)
	var lead_drift: float = Vector2(lead.position.x - lead_start.x, lead.position.z - lead_start.z).length()
	var pulled_moved_to_lure: bool = not pulled_ids.is_empty() and (d_after < d_before - 0.15 or d_after < 1.8)
	flow.check(int(folk.guts_thrown) > guts_before and int(folk.lures_landed) > lures_before
		and int(folk.rats_lured) > lured_before and pulled_moved_to_lure,
		"Harbour folk: fleeing Fishwife flings fish guts and pulls nearby Followers (guts=%d, lures=%d, pulled=%d, dist %.2f->%.2f)" % [
			int(folk.guts_thrown) - guts_before, int(folk.lures_landed) - lures_before, pulled_ids.size(), d_before, d_after])
	flow.check(lead_drift < 0.35,
		"Harbour folk: Fishwife's gut lure never pulls the Lead Rat (drift=%.2f m)" % lead_drift)
	folk.clear_lures()
	flow.check(int(folk.active_lured_count()) == 0, "Harbour folk: clearing gut lures releases pulled Followers")
	for fp: Person in fishwives:
		if is_instance_valid(fp):
			fp.infection.ward_left = 0.0
			if crowd.people.has(fp):
				crowd.leave(fp)

	# 4. Sailors with boathooks: form an active knot (3..5), fight harder in knot, hook a Follower.
	# Sailors already about would take the staged six into their own knot; send them off first.
	for p0: Person in crowd.people.duplicate():
		if HarbourFolk.is_sailor(p0):
			crowd.leave(p0)
	for _f in 14:
		await flow.get_tree().physics_frame
	var knots_before: int = int(folk.knots_formed)
	var hooks_before: int = int(folk.hooks_landed)
	var sailor_center: Vector3 = _open_spot_near(nav, base_pos, 6.0)
	var sailor_band: RefCounted = crowd.new_band("sailors")
	sailor_band.roused = true
	sailor_band.anchor = sailor_center
	sailor_band.home = sailor_center
	sailor_band.waiting = 6
	crowd.bands.append(sailor_band)
	staged_bands.append(sailor_band)
	# Stage the fighters in the Watch minute, before recruitment.
	_set_town_minutes(d, 3.5)
	var sailors: Array[Person] = []
	for i in 6:
		var a: float = TAU * float(i) / 6.0
		var sxy: Vector2 = nav.resolve_xy(Vector2(sailor_center.x + cos(a) * 1.4, sailor_center.z + sin(a) * 1.4))
		var sp: Person = crowd.recruit(sailor_band, Vector3(sxy.x, 0.0, sxy.y), Vector2.ZERO)
		sp.state = Person.CHARGE
		sp.wait = 0.0
		sp.cooldown = 0.0
		sp.infection.ward_left = 10.0
		folk._hook_cd.erase(sp.get_instance_id())
		staged.append(sp)
		sailors.append(sp)
	# Place Followers within boathook pull range (1.4..4.6 m) of the Sailors.
	var mid_hook: Vector3 = sailor_center.lerp(base_pos, 0.45)
	var hook_ring_xy: Vector2 = nav.resolve_xy(Vector2(mid_hook.x, mid_hook.z))
	var hook_ring := Vector3(hook_ring_xy.x, 0.0, hook_ring_xy.y)
	_ensure_ring_followers(sim, nav, hook_ring, 14, 0.9)
	colony.sim.relayout()
	colony._emit_counts_changed()
	var base_gain: float = float(folk._base_gain.get(sailors[0], sailors[0].infection.gain_multiplier)) if not sailors.is_empty() else 1.0

	var knot_active_seen := false
	var knot_size_ok := false
	var knot_harder := false
	t0 = Run.now_ms()
	while Run.now_ms() - t0 < 3500:
		_clear_interrupts(harbour)
		if int(folk.active_knot_count()) >= 1:
			for k: HarbourFolk.Knot in folk.knots:
				if k.active:
					var sz: int = k.members.size()
					if sz >= HarbourFolk.KNOT_MIN and sz <= HarbourFolk.KNOT_MAX:
						knot_active_seen = true
						knot_size_ok = true
						var rep: Person = k.members[0]
						if rep != null and rep.infection.gain_multiplier < base_gain - 0.001:
							knot_harder = true
						break
		if knot_active_seen and knot_harder and int(folk.hooks_landed) > hooks_before:
			break
		await flow.get_tree().physics_frame

	flow.check(knot_active_seen and knot_size_ok and int(folk.knots_formed) > knots_before and knot_harder,
		"Harbour folk: Sailors form an active knot (3..5) and fight harder together (knots=%d, active=%d, harder=%s)" % [
			int(folk.knots_formed) - knots_before, int(folk.active_knot_count()), str(knot_harder)])
	flow.check(HarbourFolk.BOATHOOK_STRIKE_REACH > crowd.STRIKE_REACH and int(folk.hooks_landed) > hooks_before,
		"Harbour folk: Sailors' boathooks reach further than clubs and hook a Follower out of the swarm (hooks=%d)" % [
			int(folk.hooks_landed) - hooks_before])
	for sp: Person in sailors:
		if is_instance_valid(sp):
			sp.infection.ward_left = 0.0
			if crowd.people.has(sp):
				crowd.leave(sp)

	# 5. Harbour Watch: longer pike reach, raises Hue and Cry, forms and breaks Cordon.
	flow.check(HarbourFolk.PIKE_STRIKE_REACH > crowd.STRIKE_REACH
		and HarbourFolk.PIKE_JAB_REACH > crowd.JAB_REACH
		and HarbourFolk.PIKE_RANK > crowd.RANK,
		"Harbour folk: Harbour Watch pikes reach further and hold firmer ranks than the town's Watch")
	# At 3.5 minutes the Watch is due; the staged clock skips its announcement.
	pressure.announced["harbour_watch"] = true
	var hue_kind: String = pressure._pick_hue_kind()
	var hues_before: int = int(pressure.hue_and_cries)
	var hue_raised: bool = pressure.trigger_hue_and_cry(hue_kind, true, false)
	# Counted at once: the staged clock may let the director raise another while we wait.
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
	flow.check(HARBOUR_WATCH_KINDS.has(hue_kind) and hue_raised and hues_raised == 1
		and hue_band != null and (watch_chasing or hue_band.waiting > 0),
		"Harbour folk: Harbour Watch raises the Hue and Cry (kind=%s, raised=%s, count=%d, band=%s, chasing=%s)" % [
			hue_kind, str(hue_raised), hues_raised, str(hue_band != null), str(watch_chasing)])

	if pressure.active_cordon != null:
		pressure._release_cordon(pressure.active_cordon, false)
	var cordons_before: int = int(pressure.cordons)
	var broken_before: int = int(pressure.cordons_broken)
	var cordon_raised: bool = pressure.trigger_cordon("", true)
	var cordon: RefCounted = pressure.active_cordon
	var cordon_band: RefCounted = cordon.band if cordon != null else null
	var cordon_kind: String = str(cordon.kind) if cordon != null else ""
	flow.check(cordon_raised and int(pressure.cordons) == cordons_before + 1
		and bool(pressure.cordon_active()) and cordon != null
		and HARBOUR_WATCH_KINDS.has(cordon_kind) and int(cordon.spawned) >= 10,
		"Harbour folk: Harbour Watch forms the Cordon (kind=%s, spawned=%d)" % [
			cordon_kind, int(cordon.spawned) if cordon != null else 0])
	if cordon != null:
		var start := 0
		for s in cordon.slot_count:
			var run_ok := true
			for off in 4:
				var idx: int = (s + off) % cordon.slot_count
				var m: Person = cordon.slots[idx] as Person
				if not cordon.valid_slot[idx] or m == null or not is_instance_valid(m) or m.state == Person.AWAY:
					run_ok = false
					break
			if run_ok:
				start = s
				break
		var gap_killed := 0
		for off in cordon.slot_count:
			var idx: int = (start + off) % cordon.slot_count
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
		and cordon_band != null and cordon_band.host == null and watch_returned,
		"Harbour folk: Harbour Watch Cordon breaks on a bitten gap and survivors hold ranks in normal minds")

	# Clean up staged Harbour folk so callers (check_areas.gd -> Bell end) proceed cleanly.
	folk.clear_lures()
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
	harbour.next_hand = was_next_hand
	harbour.rites.paused = was_rites_paused
	lead.god_mode = was_god
	_clear_interrupts(harbour)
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
