extends RefCounted
## Harbour Exterminators check (run standalone via
## --endless-check --area=harbour --harbour-hunt-check --seed=43):
##   1. Only the Quarantine Master and the Net-Caster walk in, in the Harbour,
##      with no Harbour Journeymen, while Town & Plague Pits keep their exact rosters.
##   2. The Quarantine Master:
##      - pocket safety prevents sealing the Lead Rat in;
##      - pen is telegraphed first (flags & enemy-ink chain marks) before closing;
##      - closed pen splits the Colony in NavField until a post is bitten down;
##      - moored boat with rats aboard is marked first, then burns rats aboard on a
##        whole-wound dwell period while rats off the deck (or leaving in time) survive;
##      - Ward posts break his Ward; beaten at 100% Infection and drops his Trophy.
##   3. The Net-Caster:
##      - net landing patch is marked in enemy ink before falling;
##      - landed net holds & drags rats toward the nearest open-water edge;
##      - biting through the net frees caught rats onto dry stone;
##      - biting the Net-Caster also frees caught rats;
##      - netted rats hauled into open water (water_edge.at + out * 1.5) drown;
##      - Ward nets break his Ward; beaten at 100% Infection and drops his Trophy.
##   4. The boats and the announcements (docs/work/modes/endless/harbour_hunt/HULL.md):
##      - every moored boat is a node of its own, where it lies;
##      - a burning boat's hull chars; burnt out, it lists, goes under and stays
##        gone, never to be set alight again;
##      - its deck and planks stay in the nav as they were (the fire never closed
##        them), and a rat on the deck as it goes down is unharmed;
##      - every Area's Exterminator has an announce page, and the Harbour's two
##        arrive to theirs.

const Areas := preload("res://scripts/modes/endless/areas.gd")
const Roster := preload("res://scripts/modes/endless/bosses/roster.gd")
const Announcer := preload("res://scripts/modes/endless/announce/announcer.gd")
const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")

const HARBOUR_HUNTERS: Array[String] = ["quarantine_master", "net_caster"]
const TOWN_ORDER: Array[String] = ["catcher", "doctor", "executioner", "piper"]
const PITS_ORDER: Array[String] = ["fumigator", "gravedigger_captain", "bone_burner"]


static func exercise(flow: Node, harbour_scene: Node) -> void:
	var area_id: String = str(harbour_scene.get("area_id"))
	var is_harbour: bool = bool(harbour_scene.get("harbour"))
	flow.check(area_id == "harbour" and is_harbour,
		"Harbour hunt: running in the Harbour (area=%s, harbour=%s)" % [area_id, str(is_harbour)])
	if area_id != "harbour":
		return

	var lead: Node3D = harbour_scene._rat
	var colony: Colony = harbour_scene._colony as Colony
	var was_god: bool = bool(lead.god_mode)
	var was_next_hand: float = float(harbour_scene.next_hand)
	var was_rites_paused: bool = bool(harbour_scene.rites.paused)

	lead.god_mode = true
	harbour_scene.next_hand = INF
	harbour_scene.rites.paused = true
	harbour_scene._spawner._next_hunt = INF
	harbour_scene.church.next = harbour_scene.church.HOURS.size()
	_clear_interrupts(harbour_scene)
	await _wait_harbour_ready(flow, harbour_scene)

	# 0. Each moored boat is a node of its own; who arrives is noted for 4.
	_check_boat_nodes(flow, harbour_scene)
	var arrived: Array[String] = []
	var on_arrived := func(boss: Node3D) -> void:
		arrived.append(str(boss.call("dress_kind")))
	harbour_scene._spawner.exterminator_arrived.connect(on_arrived)

	# 1. Roster & Journeymen checks.
	var live_pool: Array[String] = harbour_scene.hunters.pool()
	flow.check(live_pool == HARBOUR_HUNTERS,
		"Harbour hunt: Harbour roster holds only the two (pool=%s)" % str(live_pool))

	var hr := Roster.new()
	hr.dice.seed = 43
	hr.set_allowed(Areas.exterminators_of("harbour"))
	var seen_h: Dictionary = {}
	var all_h_valid := true
	var last_k := ""
	for _i in 10:
		var packed: PackedScene = hr.next(last_k)
		var found_k := ""
		for k_v: Variant in Roster.SCENES.keys():
			var k: String = str(k_v)
			if Roster.SCENES[k] == packed:
				found_k = k
				break
		if not HARBOUR_HUNTERS.has(found_k):
			all_h_valid = false
		else:
			seen_h[found_k] = true
		last_k = found_k
	flow.check(all_h_valid and seen_h.size() == 2,
		"Harbour hunt: 10 Harbour roster draws yield only and both Harbour Exterminators (seen=%s)" % str(seen_h.keys()))

	var town_r := Roster.new()
	town_r.set_allowed(Areas.exterminators_of("town"))
	var pits_r := Roster.new()
	pits_r.set_allowed(Areas.exterminators_of("pits"))
	flow.check(town_r.pool() == TOWN_ORDER and pits_r.pool() == PITS_ORDER,
		"Harbour hunt: Town and Plague Pits keep exact SCENES key order (town=%s, pits=%s)" % [
			str(town_r.pool()), str(pits_r.pool())])

	var j_pool: Array[String] = harbour_scene.vigil._journeyman_pool()
	flow.check(j_pool.is_empty(), "Harbour hunt: no Journeymen for Harbour Exterminators (pool=%s)" % str(j_pool))

	# 2. The Quarantine Master.
	await _check_quarantine_master(flow, harbour_scene)

	# 3. The Net-Caster.
	await _check_net_caster(flow, harbour_scene)

	# 4. Every Area's Exterminator has his announce page.
	harbour_scene._spawner.exterminator_arrived.disconnect(on_arrived)
	_check_announce_pages(flow, arrived)

	lead.god_mode = was_god
	harbour_scene.next_hand = was_next_hand
	harbour_scene.rites.paused = was_rites_paused


static func _check_quarantine_master(flow: Node, harbour_scene: Node) -> void:
	var lead: Node3D = harbour_scene._rat
	var colony: Colony = harbour_scene._colony as Colony
	var sim: ColonySim = colony.sim
	_clear_all_rats(colony)

	var quay: Dictionary = _find_open_quay_spot(harbour_scene, colony.nav)
	flow.check(not quay.is_empty(), "Quarantine Master: found an open Harbour quay lip")
	if quay.is_empty():
		return

	var anchor: Vector3 = quay["anchor"] as Vector3
	var along: Vector3 = quay["along"] as Vector3
	var inland: Vector3 = quay["inland"] as Vector3
	var lead_out: Vector3 = _resolve_open(colony.nav, anchor + inland * 6.8)
	lead.position = Vector3(lead_out.x, lead.position.y, lead_out.z)
	lead.velocity = Vector3.ZERO

	var boss: Node3D = harbour_scene.call_hunter("quarantine_master")
	flow.check(boss != null and str(boss.get("kind")) == "quarantine_master" and str(boss.call("art_kind")) == "quarantine_master",
		"Quarantine Master: spawned via Roster in his own woodcut")
	if boss == null:
		return
	var trophy: RefCounted = harbour_scene.rites.trophies.back()
	var boss_pos: Vector3 = _resolve_open(colony.nav, lead_out + along * 5.0)
	boss.global_position = boss_pos
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	await flow.get_tree().physics_frame

	# Pocket safety: rejects pen enclosing Lead Rat and rejects synthetic closing wall.
	var bad_spec: Dictionary = boss.call("build_pen_spec", anchor, along, inland, 3.6, 4.4, true) as Dictionary
	var pen_mid: Vector3 = bad_spec["center"] as Vector3
	var rejects_lead_inside: bool = not bool(boss.call("can_place_pen", bad_spec, pen_mid))
	var test_nav := NavField.new()
	var walls: Array[Dictionary] = []
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -4.0)), "half": Vector2(5.0, 0.6)})
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 4.0)), "half": Vector2(5.0, 0.6)})
	walls.append({"xf": Transform3D(Basis.IDENTITY, Vector3(-4.0, 0.0, 0.0)), "half": Vector2(0.6, 5.0)})
	test_nav.bake(Rect2(-24.0, -24.0, 48.0, 48.0), walls)
	var closing: Array[Dictionary] = []
	closing.append({"xf": Transform3D(Basis.IDENTITY, Vector3(4.0, 0.0, 0.0)), "half": Vector2(0.6, 5.0)})
	var seals_pocket: bool = test_nav.would_seal_pocket(Vector2.ZERO, closing, 80, 12.0)
	flow.check(rejects_lead_inside and seals_pocket,
		"Quarantine Master: pocket safety never seals Lead Rat in (lead_inside_rejected=%s, seals_box=%s)" % [
			str(rejects_lead_inside), str(seals_pocket)])

	# Pen telegraph: flags go up and chain lanes mark in enemy ink before closing.
	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	var pen_started: bool = bool(boss.call("begin_pen_mark", pen_mid, lead_out, false, bad_spec))
	var pending: Array = boss.get("pending_pens") as Array
	var zones_after: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(pen_started and pending.size() == 1 and zones_after > zones_before and int(boss.get("pens_closed")) == 0,
		"Quarantine Master: pen is telegraphed first (flags & enemy-ink mark) before chain closes")

	# Wait for chain to close.
	var t0: int = Run.now_ms()
	while int(boss.get("pens_closed")) < 1 and Run.now_ms() - t0 < 3500:
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	boss.set("remaining", 99.0)
	var pens: Array = boss.get("pens") as Array
	var line_blocked: bool = not colony.nav.clear_line_xy(Vector2(pen_mid.x, pen_mid.z), Vector2(lead_out.x, lead_out.z))
	colony.nav.update_flow(Vector2(lead_out.x, lead_out.z))
	var flow_inside: Vector2 = colony.nav.flow_at(Vector2(pen_mid.x, pen_mid.z))
	var rat_inside: int = sim.add_rat(false, pen_mid, 0)
	var rat_outside: int = sim.add_rat(false, lead_out, 0)
	flow.check(pens.size() == 1 and line_blocked and flow_inside.length_squared() < 0.001 and sim.has_rat(rat_inside) and sim.has_rat(rat_outside),
		"Quarantine Master: closed pen splits the Colony in NavField (pens=%d, line_blocked=%s, inside_flow=%.2f)" % [
			pens.size(), str(line_blocked), flow_inside.length()])

	# Bite a post down -> pen opens and NavField reconnects.
	var pen0: Dictionary = pens[0] as Dictionary
	var posts: Array = pen0["posts"] as Array
	if not posts.is_empty():
		var post0: Node3D = posts[0] as Node3D
		var php: InfectionComponent = post0.get_node_or_null("Infection") as InfectionComponent
		if php != null:
			php.gain_cap = 0.0
			php.bite(100000.0, 1000.0)
	await flow.wait_seconds(0.15)
	var reopened_line: bool = colony.nav.clear_line_xy(Vector2(pen_mid.x, pen_mid.z), Vector2(lead_out.x, lead_out.z))
	colony.nav.update_flow(Vector2(lead_out.x, lead_out.z))
	var reopened_flow: Vector2 = colony.nav.flow_at(Vector2(pen_mid.x, pen_mid.z))
	flow.check((boss.get("pens") as Array).is_empty() and int(boss.get("pens_broken")) >= 1 and reopened_line and reopened_flow.length() > 0.5,
		"Quarantine Master: biting a post down opens the pen and reconnects Colony (broken=%d, line=%s, flow=%.2f)" % [
			int(boss.get("pens_broken")), str(reopened_line), reopened_flow.length()])

	# Burning moored boat with rats aboard.
	_clear_all_rats(colony)
	var boat: Dictionary = _find_boardable_boat(harbour_scene)
	flow.check(not boat.is_empty(), "Quarantine Master: found a moored boardable Harbour boat")
	if not boat.is_empty():
		var deck: Rect2 = boat["deck"] as Rect2
		var deck_mid := Vector3(deck.get_center().x, 0.0, deck.get_center().y)
		var planks: Array = boat["gangplanks"] as Array
		var shore_raw: Vector3 = (planks[0] as Dictionary)["a"] as Vector3 if not planks.is_empty() else (deck_mid + Vector3(0.0, 0.0, -5.0))
		var shore_dir: Vector3 = (shore_raw - deck_mid)
		shore_dir.y = 0.0
		shore_dir = shore_dir.normalized() if shore_dir.length_squared() > 0.01 else Vector3.FORWARD
		var shore_pos: Vector3 = _resolve_open(colony.nav, shore_raw + shore_dir * 3.0)
		lead.position = Vector3(shore_pos.x, lead.position.y, shore_pos.z)
		lead.velocity = Vector3.ZERO
		boss.global_position = _resolve_open(colony.nav, shore_pos + Vector3(3.5, 0.0, 0.0))

		# Keep Prey from wounding the staged rats during the boat tell.
		var prey_active: bool = harbour_scene.prey.is_physics_processing()
		harbour_scene.prey.set_physics_process(false)
		var rat_aboard: int = sim.add_rat(false, deck_mid, 0)
		var rat_shore: int = sim.add_rat(false, shore_pos, 0)
		sim.set_rat_hp(rat_aboard, 2.0)
		sim.set_rat_hp(rat_shore, 3.0)
		await flow.get_tree().physics_frame

		# How the nav stands over the deck and its planks before the fire.
		var open_before: Array[bool] = _deck_open(harbour_scene, colony.nav, boat)
		var picked_boat: Dictionary = boss.call("find_target_boat", lead.global_position, true) as Dictionary
		var zones_b0: int = flow.get_tree().get_node_count_in_group("danger_zones")
		var boat_started: bool = bool(boss.call("begin_burn_boat", boat, false))
		flow.check(boat_started and boss.duration >= 1.35 and boss.pending_boats[0].zone.danger_time_left >= 1.35, "Boat tell")
		var zones_b1: int = flow.get_tree().get_node_count_in_group("danger_zones")
		flow.check(not picked_boat.is_empty() and boat_started and zones_b1 > zones_b0 and int(boss.get("boats_ignited")) == 0,
			"Quarantine Master: moored boat with rats aboard is detected and marked in enemy ink before ignition")

		# Wait for boat ignition.
		t0 = Run.now_ms()
		while int(boss.get("boats_ignited")) < 1 and Run.now_ms() - t0 < 3500:
			if sim.has_rat(rat_aboard):
				sim.set_rat_position(rat_aboard, deck_mid)
			if sim.has_rat(rat_shore):
				sim.set_rat_position(rat_shore, shore_pos)
			_clear_interrupts(harbour_scene)
			await flow.get_tree().physics_frame
		boss.set("remaining", 99.0)
		flow.check(int(boss.get("boats_ignited")) >= 1 and bool(boss.call("is_on_burning_boat", deck_mid)),
			"Quarantine Master: moored boat ignites after its telegraph")

		# Hold rat_aboard on the burning deck long enough for 2 whole-wound dwell periods (~1.55 s).
		for _f in 96:
			boss.set("remaining", 99.0)
			if sim.has_rat(rat_aboard):
				sim.set_rat_position(rat_aboard, deck_mid)
			if sim.has_rat(rat_shore):
				sim.set_rat_position(rat_shore, shore_pos)
			_clear_interrupts(harbour_scene)
			await flow.get_tree().physics_frame
		var burned_map: Dictionary = boss.get("boat_burned_ids") as Dictionary
		var aboard_killed: bool = burned_map.has(rat_aboard) and not sim.has_rat(rat_aboard) and int(boss.get("boat_burn_kills")) >= 1
		var shore_untouched: bool = sim.has_rat(rat_shore) and not burned_map.has(rat_shore)
		flow.check(aboard_killed and shore_untouched,
			"Quarantine Master: burning boat kills rats staying aboard and spares shore rats (aboard_killed=%s, shore_safe=%s, kills=%d)" % [
				str(aboard_killed), str(shore_untouched), int(boss.get("boat_burn_kills"))])

		# A rat that leaves the burning deck before a dwell period survives untouched.
		var rat_leave: int = sim.add_rat(false, deck_mid, 0)
		sim.set_rat_hp(rat_leave, 3.0)
		for _f in 12:
			boss.set("remaining", 99.0)
			if sim.has_rat(rat_leave):
				sim.set_rat_position(rat_leave, deck_mid)
			_clear_interrupts(harbour_scene)
			await flow.get_tree().physics_frame
		for _f in 42:
			boss.set("remaining", 99.0)
			if sim.has_rat(rat_leave):
				sim.set_rat_position(rat_leave, shore_pos)
			_clear_interrupts(harbour_scene)
			await flow.get_tree().physics_frame
		var escaped_ok: bool = sim.has_rat(rat_leave) and not (boss.get("boat_burned_ids") as Dictionary).has(rat_leave)
		flow.check(escaped_ok, "Quarantine Master: rat that leaves a burning boat escapes unburned")

		await _check_boat_goes_down(flow, harbour_scene, boss, boat, open_before)
		harbour_scene.prey.set_physics_process(prey_active)

	# Ward I: breaking Ward posts ends his Ward.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 1)
	flow.check(boss._ward_mark_left >= 1.05 and boss.pending_pens[0].zone.danger_time_left >= 1.05, "Ward pen tell")
	t0 = Run.now_ms()
	while not bool(boss.get("_ward_pens_live")) and Run.now_ms() - t0 < 2500:
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	var ward_pens_n: int = int(boss.call("_active_ward_pens"))
	flow.check(bool(raid.get("active")) and ward_pens_n >= 1,
		"Quarantine Master: Ward I raises destructible Quarantine Posts (pens=%d)" % ward_pens_n)
	var pens_copy: Array = (boss.get("pens") as Array).duplicate()
	for p_v: Variant in pens_copy:
		var p: Dictionary = p_v as Dictionary
		if bool(p.get("ward", false)):
			var p_posts: Array = p["posts"] as Array
			if not p_posts.is_empty():
				var pt: Node3D = p_posts[0] as Node3D
				if pt != null and is_instance_valid(pt):
					var hp: InfectionComponent = pt.get_node_or_null("Infection") as InfectionComponent
					if hp != null and not hp.is_dead():
						hp.gain_cap = 0.0
						hp.bite(100000.0, 1000.0)
	await flow.wait_seconds(0.15)
	flow.check(not bool(raid.get("active")), "Quarantine Master: biting down Ward posts breaks his Ward")

	await _beat_and_verify_trophy(flow, harbour_scene, boss, trophy, "Quarantine Master")


static func _check_net_caster(flow: Node, harbour_scene: Node) -> void:
	var lead: Node3D = harbour_scene._rat
	var colony: Colony = harbour_scene._colony as Colony
	var sim: ColonySim = colony.sim
	_clear_all_rats(colony)

	var quay: Dictionary = _find_open_quay_spot(harbour_scene, colony.nav)
	flow.check(not quay.is_empty(), "Net-Caster: found an open Harbour quay edge over water")
	if quay.is_empty():
		return

	var anchor: Vector3 = quay["anchor"] as Vector3
	var along: Vector3 = quay["along"] as Vector3
	var inland: Vector3 = quay["inland"] as Vector3
	var out_dir: Vector3 = -inland
	var patch_pos: Vector3 = _resolve_open(colony.nav, anchor + inland * 4.5)
	var lead_safe: Vector3 = _resolve_open(colony.nav, patch_pos + along * 5.8)
	lead.position = Vector3(lead_safe.x, lead.position.y, lead_safe.z)
	lead.velocity = Vector3.ZERO

	var boss: Node3D = harbour_scene.call_hunter("net_caster")
	flow.check(boss != null and str(boss.get("kind")) == "net_caster" and str(boss.call("art_kind")) == "net_caster",
		"Net-Caster: spawned via Roster in his own woodcut")
	if boss == null:
		return
	var trophy: RefCounted = harbour_scene.rites.trophies.back()
	boss.global_position = _resolve_open(colony.nav, anchor + inland * 1.6 - along * 3.5)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	await flow.get_tree().physics_frame

	# Stage 4 Followers at patch_pos; verify landing patch is marked first.
	var caught_group: Array[int] = []
	for k in 4:
		var ang: float = TAU * float(k) / 4.0
		var pos: Vector3 = _resolve_open(colony.nav, patch_pos + Vector3(cos(ang) * 0.65, 0.0, sin(ang) * 0.65))
		var rid: int = sim.add_rat(false, pos, 0)
		if rid >= 0:
			caught_group.append(rid)

	var zones_before: int = flow.get_tree().get_node_count_in_group("danger_zones")
	boss.call("begin_cast_net", patch_pos, false, 0.70)
	var pending: Array = boss.get("pending_casts") as Array
	var zones_after: int = flow.get_tree().get_node_count_in_group("danger_zones")
	flow.check(pending.size() == 1 and zones_after > zones_before and int(boss.get("nets_landed")) == 0,
		"Net-Caster: net landing patch is marked in enemy ink before it falls")

	# Hold staged rats in the patch until the net lands.
	var t0: int = Run.now_ms()
	while int(boss.get("nets_landed")) < 1 and Run.now_ms() - t0 < 2500:
		for k in caught_group.size():
			if sim.has_rat(caught_group[k]):
				var ang: float = TAU * float(k) / float(maxi(1, caught_group.size()))
				sim.set_rat_position(caught_group[k], patch_pos + Vector3(cos(ang) * 0.6, 0.0, sin(ang) * 0.6))
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	boss.set("remaining", 99.0)

	var nets: Array = boss.get("active_nets") as Array
	var net_held_ok := false
	var edge_at := Vector3.ZERO
	var net_dist_0 := 0.0
	var rat_dist_0 := 0.0
	var net_adults: Array[int] = []
	if nets.size() == 1:
		var net0: Dictionary = nets[0] as Dictionary
		edge_at = net0["edge_at"] as Vector3
		var npos0: Vector3 = net0["pos"] as Vector3
		net_dist_0 = Vector2(npos0.x - edge_at.x, npos0.z - edge_at.z).length()
		for rid_v: Variant in net0["adults"] as Array:
			net_adults.append(int(rid_v))
		rat_dist_0 = _mean_rat_dist(sim, net_adults, edge_at)
		net_held_ok = not net_adults.is_empty() and bool(net0["has_water"])

	# Step ~0.65 s and verify net & caught rats are dragged toward the water's edge.
	for _f in 40:
		boss.set("remaining", 99.0)
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	var net_dist_1 := net_dist_0
	var rat_dist_1 := rat_dist_0
	if (boss.get("active_nets") as Array).size() >= 1:
		var net0: Dictionary = (boss.get("active_nets") as Array)[0] as Dictionary
		var npos1: Vector3 = net0["pos"] as Vector3
		net_dist_1 = Vector2(npos1.x - edge_at.x, npos1.z - edge_at.z).length()
		rat_dist_1 = _mean_rat_dist(sim, net_adults, edge_at)
	flow.check(net_held_ok and net_dist_1 < net_dist_0 - 0.6 and rat_dist_1 < rat_dist_0 - 0.4,
		"Net-Caster: net holds and drags caught rats toward open water (net %.2f->%.2f m, rats %.2f->%.2f m)" % [
			net_dist_0, net_dist_1, rat_dist_0, rat_dist_1])

	# Biting through the net frees the caught rats onto dry stone.
	var freed_before: int = int(boss.get("rats_freed"))
	if not (boss.get("active_nets") as Array).is_empty():
		var net0: Dictionary = (boss.get("active_nets") as Array)[0] as Dictionary
		var target: Node3D = net0.get("target") as Node3D
		if target != null and is_instance_valid(target):
			var nhp: InfectionComponent = target.get_node_or_null("Infection") as InfectionComponent
			if nhp != null:
				nhp.gain_cap = 0.0
				nhp.bite(100000.0, 1000.0)
	await flow.wait_seconds(0.12)
	var all_freed_dry := true
	var alive_freed := 0
	for rid: int in net_adults:
		if sim.has_rat(rid):
			alive_freed += 1
			if bool(harbour_scene.call("is_open_water", sim.rat_position(rid))):
				all_freed_dry = false
	flow.check((boss.get("active_nets") as Array).is_empty() and int(boss.get("nets_bitten")) >= 1
		and int(boss.get("rats_freed")) > freed_before and alive_freed >= 1 and all_freed_dry,
		"Net-Caster: biting the net frees caught rats onto dry stone (bitten=%d, freed=%d, alive=%d, dry=%s)" % [
			int(boss.get("nets_bitten")), int(boss.get("rats_freed")) - freed_before, alive_freed, str(all_freed_dry)])

	# Biting the Net-Caster also frees caught rats.
	boss.call("begin_cast_net", patch_pos, false, 0.40)
	t0 = Run.now_ms()
	while (boss.get("active_nets") as Array).is_empty() and Run.now_ms() - t0 < 2000:
		for k in caught_group.size():
			if sim.has_rat(caught_group[k]):
				var ang: float = TAU * float(k) / float(maxi(1, caught_group.size()))
				sim.set_rat_position(caught_group[k], patch_pos + Vector3(cos(ang) * 0.55, 0.0, sin(ang) * 0.55))
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	boss.set("remaining", 99.0)
	var caster_freed_before: int = int(boss.get("nets_freed_by_caster"))
	inf.ward_left = 0.0
	inf.bite(15.0, 2.0)
	await flow.get_tree().physics_frame
	flow.check((boss.get("active_nets") as Array).is_empty() and int(boss.get("nets_freed_by_caster")) > caster_freed_before,
		"Net-Caster: biting the Net-Caster frees netted rats (freed_by_caster=%d)" % int(boss.get("nets_freed_by_caster")))

	# Netted rats hauled to water_edge.at + out * 1.5 drown.
	_clear_all_rats(colony)
	var lip_patch: Vector3 = _resolve_open(colony.nav, anchor + inland * 1.7)
	var drown_rats: Array[int] = []
	for k in 3:
		var pos: Vector3 = _resolve_open(colony.nav, lip_patch + along * (float(k - 1) * 0.5))
		var rid: int = sim.add_rat(false, pos, 0)
		if rid >= 0:
			drown_rats.append(rid)
	var drowned_before: int = int(boss.get("rats_drowned"))
	boss.call("begin_cast_net", lip_patch, false, 0.40)
	t0 = Run.now_ms()
	while (boss.get("active_nets") as Array).is_empty() and Run.now_ms() - t0 < 2000:
		for k in drown_rats.size():
			if sim.has_rat(drown_rats[k]):
				sim.set_rat_position(drown_rats[k], lip_patch + along * (float(k - 1) * 0.45))
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	# Let the net haul them over the lip to water_edge.at + out * 1.5 and drown them.
	t0 = Run.now_ms()
	while int(boss.get("rats_drowned")) <= drowned_before and Run.now_ms() - t0 < 5000:
		boss.set("remaining", 99.0)
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	var drowned_map: Dictionary = boss.get("drowned_ids") as Dictionary
	var any_drowned_dead := false
	for rid: int in drown_rats:
		if drowned_map.has(rid) and not sim.has_rat(rid):
			any_drowned_dead = true
			break
	flow.check(int(boss.get("rats_drowned")) > drowned_before and any_drowned_dead,
		"Net-Caster: netted rats hauled to open water drown (drowned=%d, dead_verified=%s)" % [
			int(boss.get("rats_drowned")) - drowned_before, str(any_drowned_dead)])

	# Ward I: biting through Ward nets breaks his Ward.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 1)
	flow.check(boss.pending_casts[0].zone.danger_time_left >= 1.0, "Ward net tell")
	var goal_w1: int = int(boss.call("ward_goal", 1))
	t0 = Run.now_ms()
	while bool(raid.get("active")) and Run.now_ms() - t0 < 6000:
		var active_copy: Array = (boss.get("active_nets") as Array).duplicate()
		for n_v: Variant in active_copy:
			var n: Dictionary = n_v as Dictionary
			if bool(n.get("ward", false)):
				var tnode: Node3D = n.get("target") as Node3D
				if tnode != null and is_instance_valid(tnode):
					var nhp: InfectionComponent = tnode.get_node_or_null("Infection") as InfectionComponent
					if nhp != null and not nhp.is_dead():
						nhp.gain_cap = 0.0
						nhp.bite(100000.0, 1000.0)
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
	flow.check(not bool(raid.get("active")) and int(raid.get("steps")) >= goal_w1,
		"Net-Caster: biting through Ward nets breaks his Ward (steps=%d/%d)" % [int(raid.get("steps")), goal_w1])

	await _beat_and_verify_trophy(flow, harbour_scene, boss, trophy, "Net-Caster")


## Every boat of the streets that stand is a node of its own (harbour_boat.gd),
## turned as its street is, its hull where the boat lies.
static func _check_boat_nodes(flow: Node, harbour_scene: Node) -> void:
	var boats: Array[Dictionary] = harbour_scene.boats()
	var nodes := 0
	var placed := 0
	for b: Dictionary in boats:
		var node: Node3D = harbour_scene.boat_node(b)
		if node == null or not node.is_inside_tree() or str(node.get("stage")) != "moored":
			continue
		nodes += 1
		var hull: MeshInstance3D = node.call("hull") as MeshInstance3D
		if hull == null or hull.mesh == null:
			continue
		var at: Vector3 = b["at"] as Vector3
		var box: AABB = hull.global_transform * hull.mesh.get_aabb()
		var yaw: float = float(b["yaw"])
		var turned: bool = node.global_basis.x.dot(Vector3(cos(yaw), 0.0, -sin(yaw))) > 0.99
		if turned and box.grow(0.05).has_point(Vector3(at.x, box.get_center().y, at.z)) and Vector2(node.global_position.x - at.x, node.global_position.z - at.z).length() < 0.05:
			placed += 1
	print("HARBOUR_BOATS boats=%d nodes=%d in_place=%d" % [boats.size(), nodes, placed])
	flow.check(boats.size() >= 2 and nodes == boats.size() and placed == nodes,
		"Harbour boats: every moored boat is a node of its own, where it lies (boats=%d, nodes=%d, in place=%d)" % [
			boats.size(), nodes, placed])


## The burning boat chars; burnt out it lists, goes under where it burned and
## stays gone; the nav over its deck and planks stays as it was.
static func _check_boat_goes_down(flow: Node, harbour_scene: Node, boss: Node3D, boat: Dictionary, open_before: Array[bool]) -> void:
	var colony: Colony = harbour_scene._colony as Colony
	var sim: ColonySim = colony.sim
	var lead: Node3D = harbour_scene._rat
	var node: Node3D = harbour_scene.boat_node(boat)
	var charred: float = float(node.get("charred")) if node != null else 0.0
	flow.check(node != null and str(node.get("stage")) == "moored" and charred > 0.05,
		"Quarantine Master: the burning boat's hull chars as it burns (charred=%.2f)" % charred)
	if node == null:
		return

	var deck: Rect2 = boat["deck"] as Rect2
	var deck_mid := Vector3(deck.get_center().x, 0.0, deck.get_center().y)
	var rat_stays: int = sim.add_rat(false, deck_mid, 0)
	sim.set_rat_hp(rat_stays, 3.0)
	# The fire burns out now rather than in its own time.
	for b_v: Variant in boss.get("burning_boats") as Array:
		var burn: Dictionary = b_v as Dictionary
		if (burn["at"] as Vector3).distance_to(boat["at"] as Vector3) < 0.5:
			burn["left"] = 0.05
	var seen: Array[String] = []
	var t0: int = Run.now_ms()
	while Run.now_ms() - t0 < 8000:
		boss.set("remaining", 99.0)
		if sim.has_rat(rat_stays):
			sim.set_rat_position(rat_stays, deck_mid)
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
		if not is_instance_valid(node):
			break
		var stage: String = str(node.get("stage"))
		if seen.is_empty() or seen.back() != stage:
			seen.append(stage)
		if bool(node.get("under")):
			break
	var listed := "?"
	var gone_entry: Dictionary = {}
	for b: Dictionary in harbour_scene.boats():
		if b["cell"] == boat["cell"] and int(b["index"]) == int(boat["index"]):
			listed = str(b["stage"])
			gone_entry = b
	var fate: Dictionary = (harbour_scene.boat_fates_of(boat["cell"]) as Dictionary).get(int(boat["index"]), {})
	var in_order: bool = seen.has("list") and seen.has("gone") and seen.find("list") < seen.find("gone") and seen.back() == "gone"
	var under: bool = is_instance_valid(node) and bool(node.get("under")) and not node.visible
	flow.check(in_order and under and listed == "gone" and str(fate.get("stage", "")) == "gone" and int(boss.get("boats_sunk")) == 1
		and (boss.get("burning_boats") as Array).is_empty(),
		"Quarantine Master: burnt out, the boat lists, then goes under where it burned and stays gone (stages=%s, listed=%s, sunk=%d)" % [
			str(seen), listed, int(boss.get("boats_sunk"))])

	# What has gone down is never set alight again.
	var again: bool = not gone_entry.is_empty() and bool(boss.call("begin_burn_boat", gone_entry, true))
	var picked: Dictionary = boss.call("find_target_boat", deck_mid, false) as Dictionary
	var picked_it: bool = not picked.is_empty() and picked["cell"] == boat["cell"] and int(picked["index"]) == int(boat["index"])
	flow.check(not again and not picked_it,
		"Quarantine Master: a boat gone down is never set alight again (refused=%s, picked=%s)" % [str(not again), str(picked_it)])

	# The fire never closed the deck, so neither does the sinking: it stays as it was.
	var open_after: Array[bool] = _deck_open(harbour_scene, colony.nav, boat)
	var rat_ok: bool = sim.has_rat(rat_stays) and not (boss.get("boat_burned_ids") as Dictionary).has(rat_stays)
	flow.check(open_before == open_after and not open_after.has(false) and rat_ok,
		"Quarantine Master: the burnt deck and its planks stay open as before, the hull a picture only; a rat on it as it goes down is unharmed (before=%s, after=%s, rat=%s)" % [
			str(open_before), str(open_after), str(rat_ok)])
	print("HARBOUR_HULL charred_mid_burn=%.2f stages=%s listed=%s fate=%s sunk=%d refused_again=%s deck_before=%s deck_after=%s rat_on_deck_unharmed=%s" % [
		charred, str(seen), listed, str(fate.get("stage", "")), int(boss.get("boats_sunk")), str(not again), str(open_before), str(open_after), str(rat_ok)])
	if sim.has_rat(rat_stays):
		sim.kill_rat(rat_stays)
	lead.velocity = Vector3.ZERO


## Whether the deck's middle and each gangplank's middle can be walked.
static func _deck_open(harbour_scene: Node, nav: NavField, boat: Dictionary) -> Array[bool]:
	var out: Array[bool] = []
	var deck: Rect2 = boat["deck"] as Rect2
	var mid := deck.get_center()
	out.append(not nav.is_blocked_xy(mid.x, mid.y) and not bool(harbour_scene.is_open_water(Vector3(mid.x, 0.0, mid.y))))
	for p_v: Variant in boat["gangplanks"] as Array:
		var plank: Dictionary = p_v as Dictionary
		var m: Vector3 = ((plank["a"] as Vector3) + (plank["b"] as Vector3)) * 0.5
		out.append(not nav.is_blocked_xy(m.x, m.z) and not bool(harbour_scene.is_open_water(m)))
	return out


## Every Area's Exterminator has an announce page that cuts, his name on it; the
## Harbour's two (who arrived during this check) arrive to theirs.
static func _check_announce_pages(flow: Node, arrived: Array[String]) -> void:
	var kinds: Array[String] = []
	var missing: Array[String] = []
	var blank: Array[String] = []
	for area: String in Areas.ids():
		for kind: String in Areas.exterminators_of(area):
			if kinds.has(kind):
				continue
			kinds.append(kind)
			if not Announcer.PLATES.has(kind):
				missing.append(kind)
				continue
			var art: GDScript = Announcer.PLATES[kind]
			var k := Cutter.new()
			k.half = 640.0
			var still: float = float(art.get("STILL"))
			art.call("draw", k, still, floori(still * 12.0 + 0.01))
			var pieces: Array = art.call("pieces", 640.0) as Array
			if k.faces.size() < 300 or k.word.is_empty() or pieces.size() < 2:
				blank.append(kind)
	flow.check(kinds.size() >= 12 and missing.is_empty() and blank.is_empty(),
		"Announce: every Area's Exterminator has an announce page that cuts, his name on it (kinds=%d, missing=%s, blank=%s)" % [
			kinds.size(), str(missing), str(blank)])
	print("ANNOUNCE_PAGES kinds=%d missing=%s blank=%s arrived=%s" % [kinds.size(), str(missing), str(blank), str(arrived)])
	var unpaged: Array[String] = []
	for kind: String in arrived:
		if not Announcer.PLATES.has(kind):
			unpaged.append(kind)
	flow.check(arrived.has("quarantine_master") and arrived.has("net_caster") and unpaged.is_empty(),
		"Announce: the Harbour's Exterminators arrive to their own announce page (arrived=%s, without=%s)" % [str(arrived), str(unpaged)])


static func _beat_and_verify_trophy(flow: Node, scene_node: Node, boss: Node3D, trophy: RefCounted, label: String) -> void:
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
	var beaten_before: int = int(scene_node.beaten)
	inf.bite(100000.0, 1000.0)
	var t0: int = Run.now_ms()
	var was_beaten := false
	while (int(scene_node.beaten) <= beaten_before or str(trophy.state) not in ["lies", "taken"]) and Run.now_ms() - t0 < 3500:
		if is_instance_valid(boss) and bool(boss.get("is_beaten")):
			was_beaten = true
		_clear_interrupts(scene_node)
		await flow.get_tree().physics_frame
	if is_instance_valid(boss) and bool(boss.get("is_beaten")):
		was_beaten = true
	was_beaten = was_beaten or (not is_instance_valid(boss) and int(scene_node.beaten) > beaten_before)
	flow.check(was_beaten and int(scene_node.beaten) > beaten_before and str(trophy.state) in ["lies", "taken"],
		"%s: beaten at 100%% Infection and drops Trophy (beaten=%s, trophy=%s)" % [
			label, str(was_beaten), str(trophy.state)])
	if is_instance_valid(boss):
		if boss.is_in_group("exterminator"):
			boss.remove_from_group("exterminator")
		boss.queue_free()
	await flow.wait_seconds(0.25)


static func _wait_harbour_ready(flow: Node, harbour_scene: Node) -> void:
	var t0: int = Run.now_ms()
	while Run.now_ms() - t0 < 12000:
		_clear_interrupts(harbour_scene)
		await flow.get_tree().physics_frame
		var worker: Thread = harbour_scene.worker as Thread
		if harbour_scene.pending.is_empty() and harbour_scene.active == null and not bool(harbour_scene.needs_field) and not worker.is_started():
			break
	for _f in 3:
		await flow.get_tree().physics_frame


## Finds a Harbour quay lip segment where the stone inland is open and the
## basin 1.5 m out is real open water (clear of gangplanks/decks).
static func _find_open_quay_spot(harbour_scene: Node, nav: NavField) -> Dictionary:
	var quays: Array[Dictionary] = harbour_scene.quays()
	var lead_pos: Vector3 = harbour_scene._rat.global_position
	var best: Dictionary = {}
	var best_d := INF
	for q: Dictionary in quays:
		if str(q.get("kind", "")) != "lip":
			continue
		var a: Vector3 = q["a"] as Vector3
		var b: Vector3 = q["b"] as Vector3
		var out_dir: Vector3 = (q["out"] as Vector3).normalized()
		var inland: Vector3 = -out_dir
		var along: Vector3 = Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
		var seg_len: float = Vector2(b.x - a.x, b.z - a.z).length()
		if seg_len < 10.0:
			continue
		for frac: float in [0.25, 0.5, 0.75]:
			var anchor: Vector3 = a.lerp(b, frac)
			var wet_mid: Vector3 = anchor + out_dir * 1.5
			var wet_l: Vector3 = anchor - along * 2.4 + out_dir * 1.5
			var wet_r: Vector3 = anchor + along * 2.4 + out_dir * 1.5
			if not (bool(harbour_scene.is_open_water(wet_mid)) and bool(harbour_scene.is_open_water(wet_l)) and bool(harbour_scene.is_open_water(wet_r))):
				continue
			var pen_mid: Vector3 = anchor + inland * 2.2
			var lead_out: Vector3 = anchor + inland * 6.8
			if nav.is_blocked_xy(pen_mid.x, pen_mid.z) or nav.is_blocked_xy(lead_out.x, lead_out.z):
				continue
			if not nav.clear_line_xy(Vector2(pen_mid.x, pen_mid.z), Vector2(lead_out.x, lead_out.z)):
				continue
			var d: float = Vector2(anchor.x - lead_pos.x, anchor.z - lead_pos.z).length()
			if d < best_d:
				best_d = d
				best = {"anchor": anchor, "along": along, "inland": inland, "out": out_dir}
	return best


static func _find_boardable_boat(harbour_scene: Node) -> Dictionary:
	var lead_pos: Vector3 = harbour_scene._rat.global_position
	var best: Dictionary = {}
	var best_d := INF
	for b: Dictionary in harbour_scene.boats():
		if not b.has("deck"):
			continue
		var at: Vector3 = b["at"] as Vector3
		var d: float = Vector2(at.x - lead_pos.x, at.z - lead_pos.z).length()
		if d < best_d:
			best_d = d
			best = b
	return best


static func _resolve_open(nav: NavField, p: Vector3) -> Vector3:
	var xy: Vector2 = nav.resolve_xy(Vector2(p.x, p.z))
	return Vector3(xy.x, 0.0, xy.y)


static func _mean_rat_dist(sim: ColonySim, ids: Array[int], target: Vector3) -> float:
	var sum := 0.0
	var count := 0
	for rid: int in ids:
		if sim.has_rat(rid):
			var rp: Vector3 = sim.rat_position(rid)
			sum += Vector2(rp.x - target.x, rp.z - target.z).length()
			count += 1
	return sum / float(maxi(1, count))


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
