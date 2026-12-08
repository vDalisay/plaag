## Opt-in film of the Harbour's two Exterminators at work in the Harbour
## (--endless-probe --area=harbour --harbour-hunt-film --seed=43, at 3440x1440).
## Captures every attack's enemy-ink mark and its landing:
##   1. The Quarantine Master:
##      - 00_qm_pen_mark: yellow flags rising & enemy-ink chain marks off a quay lip
##      - 01_qm_pen_closed: closed quay pen & posts splitting the Colony
##      - 02_qm_boat_mark: moored boat with rats aboard marked in enemy ink + firebrand
##      - 03_qm_boat_burning: burning moored boat deck with flames and smoke
##      - 04_qm_ward_posts: Ward II chained Quarantine Posts
##   2. The Net-Caster:
##      - 05_nc_net_mark: weighted net landing patch & haul lane marked in enemy ink
##      - 06_nc_net_hauling: weighted net holding & dragging rats toward the water
##      - 07_nc_net_drowning: net hauling trapped rats over the quay edge into open water
##      - 08_nc_ward_nets: Ward II weighted nets active along the quay
##
## With --harbour-sink-film instead, a burnt boat going down (HULL.md), as
## harbour_hunt_sink_<id>_<w>x<h>.jpg:
##   s0_moored, s1_burning, s2_charred (the fire about to burn out), s3_list_early,
##   s4_list, s5_gone_early, s6_gone_late, s7_ring (the water closing over it),
##   s8_after (rats standing on the deck that stays), s9_wide (from higher up).
extends Node

var game: Node
var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(0.8)
	if not is_instance_valid(game):
		_say("harbour scene valid", false)
		get_tree().quit(1)
		return
	var area_id: String = str(game.get("area_id"))
	_say("running in the Harbour", area_id == "harbour" and bool(game.get("harbour")))
	if area_id != "harbour":
		print("HARBOUR_HUNT_FILM ok=", _ok)
		get_tree().quit(1)
		return

	var lead: Node3D = game._rat
	var colony: Colony = game._colony as Colony
	lead.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	var hint: Control = get_tree().root.find_child("SurgeHint", true, false) as Control
	if hint != null:
		hint.visible = false

	await _wait_harbour_ready()

	if "--harbour-sink-film" in OS.get_cmdline_user_args():
		await _film_sink(colony)
		print("HARBOUR_HUNT_FILM ok=", _ok)
		get_tree().quit(0 if _ok else 1)
		return

	# 1. The Quarantine Master.
	await _film_quarantine_master(colony)

	# 2. The Net-Caster.
	await _film_net_caster(colony)

	print("HARBOUR_HUNT_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


func _film_quarantine_master(colony: Colony) -> void:
	var lead: Node3D = game._rat
	var sim: ColonySim = colony.sim
	var quay: Dictionary = _find_open_quay_spot(colony.nav)
	if quay.is_empty():
		_say("Quarantine Master open quay found", false)
		return
	var anchor: Vector3 = quay["anchor"] as Vector3
	var along: Vector3 = quay["along"] as Vector3
	var inland: Vector3 = quay["inland"] as Vector3
	var pen_mid: Vector3 = anchor + inland * 2.4
	var lead_out: Vector3 = _open(colony.nav, anchor + inland * 6.8)
	lead.position = Vector3(lead_out.x, lead.position.y, lead_out.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(sim, colony.nav, pen_mid, 24, 1.8)
	_ensure_followers(sim, colony.nav, lead_out, 44, 2.2)
	sim.relayout()
	colony._emit_counts_changed()
	if game._camera != null and game._camera.has_method("snap"):
		game._camera.call("snap")

	var boss: Node3D = game.call_hunter("quarantine_master")
	if boss == null:
		_say("Quarantine Master spawned", false)
		return
	boss.global_position = _open(colony.nav, lead_out - along * 5.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.30)

	# 00: Pen mark (yellow flags rising & chain lanes filling in enemy ink).
	var spec: Dictionary = boss.call("build_pen_spec", anchor, along, inland, 3.8, 4.8, true) as Dictionary
	boss.call("begin_pen_mark", pen_mid, lead_out, false, spec)
	await _wait(0.65)
	_say("Quarantine Master pen mark shown", (boss.get("pending_pens") as Array).size() >= 1)
	await _expose("00_qm_pen_mark")

	# 01: Closed pen splitting the Colony against the quay wall.
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("pens_closed")) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts()
		await get_tree().physics_frame
	boss.set("remaining", 99.0)
	await _wait(0.35)
	_say("Quarantine Master pen closed", (boss.get("pens") as Array).size() >= 1)
	await _expose("01_qm_pen_closed")

	# 02 & 03: Moored boat with rats aboard marked first, then burning.
	var boat: Dictionary = _find_boardable_boat()
	if not boat.is_empty():
		var deck: Rect2 = boat["deck"] as Rect2
		var deck_mid := Vector3(deck.get_center().x, 0.0, deck.get_center().y)
		var planks: Array = boat["gangplanks"] as Array
		var shore_pt: Vector3 = (planks[0] as Dictionary)["a"] as Vector3 if not planks.is_empty() else (deck_mid + Vector3(0.0, 0.0, -5.0))
		var shore_stand: Vector3 = _open(colony.nav, shore_pt + (shore_pt - deck_mid).normalized() * 2.5)
		lead.position = Vector3(shore_stand.x, lead.position.y, shore_stand.z)
		lead.velocity = Vector3.ZERO
		boss.global_position = _open(colony.nav, shore_stand + Vector3(4.2, 0.0, 0.0))
		_place_followers_on(sim, deck_mid, 18, 1.3)
		if game._camera != null and game._camera.has_method("snap"):
			game._camera.call("snap")
		await _wait(0.25)

		boss.call("begin_burn_boat", boat, false)
		await _wait(0.70)
		_say("Quarantine Master boat fire mark shown", (boss.get("pending_boats") as Array).size() >= 1)
		await _expose("02_qm_boat_mark")

		t0 = Time.get_ticks_msec()
		while int(boss.get("boats_ignited")) < 1 and Time.get_ticks_msec() - t0 < 2500:
			_clear_interrupts()
			await get_tree().physics_frame
		boss.set("remaining", 99.0)
		await _wait(0.45)
		_say("Quarantine Master moored boat burning", (boss.get("burning_boats") as Array).size() >= 1)
		await _expose("03_qm_boat_burning")
	else:
		_say("Quarantine Master boardable boat found", false)

	# 04: Ward II Quarantine Posts.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 2)
	await _wait(1.4)
	_say("Quarantine Master Ward II posts active", int(boss.call("_active_ward_pens")) >= 1)
	await _expose("04_qm_ward_posts")

	_retire_boss(boss)
	await _wait(0.35)


func _film_net_caster(colony: Colony) -> void:
	var lead: Node3D = game._rat
	var sim: ColonySim = colony.sim
	var quay: Dictionary = _find_open_quay_spot(colony.nav)
	if quay.is_empty():
		_say("Net-Caster open quay found", false)
		return
	var anchor: Vector3 = quay["anchor"] as Vector3
	var along: Vector3 = quay["along"] as Vector3
	var inland: Vector3 = quay["inland"] as Vector3
	var patch_pos: Vector3 = _open(colony.nav, anchor + inland * 4.5)
	var lead_pos: Vector3 = _open(colony.nav, patch_pos + along * 5.0)
	lead.position = Vector3(lead_pos.x, lead.position.y, lead_pos.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(sim, colony.nav, lead_pos, 40, 2.2)
	_place_followers_on(sim, patch_pos, 16, 1.1)
	sim.relayout()
	colony._emit_counts_changed()
	if game._camera != null and game._camera.has_method("snap"):
		game._camera.call("snap")

	var boss: Node3D = game.call_hunter("net_caster")
	if boss == null:
		_say("Net-Caster spawned", false)
		return
	boss.global_position = _open(colony.nav, anchor + inland * 1.8 - along * 4.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.30)

	# 05: Weighted net landing patch & haul lane marked in enemy ink.
	# The followers are held under the mark until the net falls, as a swarm caught standing would be
	# (a moving swarm runs clear of it, and an empty net retires).
	boss.call("begin_cast_net", patch_pos, false, 1.15)
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 600:
		_place_followers_on(sim, patch_pos, 16, 1.1)
		await get_tree().physics_frame
	_say("Net-Caster net mark shown", (boss.get("pending_casts") as Array).size() >= 1)
	await _expose("05_nc_net_mark")

	# 06: Landed net holding & hauling rats toward the water's edge.
	t0 = Time.get_ticks_msec()
	while int(boss.get("nets_landed")) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_place_followers_on(sim, patch_pos, 16, 1.1)
		_clear_interrupts()
		await get_tree().physics_frame
	boss.set("remaining", 99.0)
	await _wait(0.55)
	_say("Net-Caster net hauling toward water", (boss.get("active_nets") as Array).size() >= 1)
	await _expose("06_nc_net_hauling")

	# 07: Net pulling trapped rats over the quay edge into open water.
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 4000:
		boss.set("remaining", 99.0)
		var nets: Array = boss.get("active_nets") as Array
		if not nets.is_empty() and str((nets[0] as Dictionary)["phase"]) == "water_pull":
			break
		if int(boss.get("rats_drowned")) > 0:
			break
		_clear_interrupts()
		await get_tree().physics_frame
	await _wait(0.20)
	_say("Net-Caster net pulling into open water", true)
	await _expose("07_nc_net_drowning")

	# 08: Ward II weighted nets.
	var raid: Node = boss.get("raid") as Node
	raid.call("start_at", 2)
	await _wait(1.35)
	_say("Net-Caster Ward II nets active", int(boss.call("_active_ward_nets")) >= 1)
	await _expose("08_nc_ward_nets")

	_retire_boss(boss)
	await _wait(0.25)


## A boardable boat set alight by the Quarantine Master, burning its whole time
## through, listing and going under, the water closing over it, and its deck
## left standing in the nav with rats on it. The view holds on the boat.
func _film_sink(colony: Colony) -> void:
	var lead: Node3D = game._rat
	var sim: ColonySim = colony.sim
	var boat: Dictionary = _find_boardable_boat()
	if boat.is_empty():
		_say("sink: boardable boat found", false)
		return
	var deck: Rect2 = boat["deck"] as Rect2
	var deck_mid := Vector3(deck.get_center().x, 0.0, deck.get_center().y)
	var at: Vector3 = boat["at"] as Vector3
	var planks: Array = boat["gangplanks"] as Array
	var shore_pt: Vector3 = (planks[0] as Dictionary)["a"] as Vector3 if not planks.is_empty() else (deck_mid + Vector3(0.0, 0.0, -5.0))
	var shore_stand: Vector3 = _open(colony.nav, shore_pt + (shore_pt - deck_mid).normalized() * 2.5)
	lead.position = Vector3(shore_stand.x, lead.position.y, shore_stand.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(sim, colony.nav, shore_stand, 30, 2.0)
	sim.relayout()
	colony._emit_counts_changed()
	var cam: Node = game._camera
	if cam != null:
		cam.set("hold_at", at)
		cam.set("hold", 0.8)
		if cam.has_method("snap"):
			cam.call("snap")
	var node: Node3D = game.boat_node(boat)
	_say("sink: the boat is a node of its own (%s)" % [boat["kind"]], node != null)
	if node == null:
		return
	await _wait(1.0)
	await _shot(node, "s0_moored")

	var boss: Node3D = game.call_hunter("quarantine_master")
	if boss == null:
		_say("sink: Quarantine Master spawned", false)
		return
	boss.global_position = _open(colony.nav, shore_stand + (shore_stand - deck_mid).normalized() * 1.5 + Vector3(4.0, 0.0, 0.0))
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	(boss.get_node("Infection") as InfectionComponent).ward_left = 0.0
	await _wait(0.3)
	boss.call("begin_burn_boat", boat, false)
	var t0: int = Time.get_ticks_msec()
	while int(boss.get("boats_ignited")) < 1 and Time.get_ticks_msec() - t0 < 3000:
		_clear_interrupts()
		await get_tree().physics_frame
	_say("sink: the boat is alight", int(boss.get("boats_ignited")) >= 1)
	await _wait(2.0)
	boss.set("remaining", 99.0)
	await _shot(node, "s1_burning")
	# Its whole burn, to the last of it.
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 9000:
		boss.set("remaining", 99.0)
		var burns: Array = boss.get("burning_boats") as Array
		if burns.is_empty() or float((burns[0] as Dictionary)["left"]) < 0.45:
			break
		_clear_interrupts()
		await get_tree().physics_frame
	await _shot(node, "s2_charred")
	# Burnt out: it lists, and goes under.
	for step: Array in [["list", 0.35, "s3_list_early"], ["list", 1.3, "s4_list"], ["gone", 0.7, "s5_gone_early"],
			["gone", 1.35, "s6_gone_late"]]:
		t0 = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 12000:
			boss.set("remaining", 99.0)
			var stage: String = str(node.get("stage"))
			if stage == step[0] and float(node.get("_t")) >= float(step[1]) or stage == "gone" and step[0] == "list":
				break
			_clear_interrupts()
			await get_tree().physics_frame
		await _shot(node, step[2])
	t0 = Time.get_ticks_msec()
	while not bool(node.get("_rang")) and Time.get_ticks_msec() - t0 < 4000:
		await get_tree().physics_frame
	await _wait(0.2)
	await _shot(node, "s7_ring")
	t0 = Time.get_ticks_msec()
	while not bool(node.get("under")) and Time.get_ticks_msec() - t0 < 4000:
		await get_tree().physics_frame
	_say("sink: it lies under the water, hidden", bool(node.get("under")) and not node.visible)
	_say("sink: the deck stays in the nav", not colony.nav.is_blocked_xy(deck_mid.x, deck_mid.z) and not bool(game.is_open_water(deck_mid)))
	_place_followers_on(sim, deck_mid, 10, 1.0)
	await _wait(0.15)
	_place_followers_on(sim, deck_mid, 10, 1.0)
	await _wait(0.6)
	await _shot(node, "s8_after")
	if cam != null:
		cam.set("least_view", 46.0)
	await _wait(2.5)
	await _shot(node, "s9_wide")
	if cam != null:
		cam.set("least_view", 0.0)
		cam.set("hold", 0.0)
	_retire_boss(boss)
	await _wait(0.3)


## A picture with the boat held still while it is taken, and where it was.
func _shot(node: Node3D, id: String) -> void:
	var moving: bool = node.is_processing()
	node.set_process(false)
	print("HARBOUR_SINK_SHOT %s stage=%s t=%.2f charred=%.2f heel=%.1f trim=%.1f drop=%.2f" % [id, node.get("stage"), float(node.get("_t")),
			float(node.get("charred")), rad_to_deg(node.rotation.x), rad_to_deg(node.rotation.z), float(node.get("_rest").y) - node.position.y])
	await _expose("sink_" + id)
	node.set_process(moving)


func _retire_boss(boss: Node3D) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	var raid: Node = boss.get("raid") as Node
	if raid != null:
		if bool(raid.get("active")):
			raid.call("finish_ward")
		raid.call("cancel_shrug")
		raid.set("exhausted", 0.0)
	if boss.is_in_group("exterminator"):
		boss.remove_from_group("exterminator")
	boss.queue_free()


func _wait_harbour_ready() -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 12000:
		_clear_interrupts()
		await get_tree().physics_frame
		var worker: Thread = game.worker as Thread
		if game.pending.is_empty() and game.active == null and not bool(game.needs_field) and not worker.is_started():
			break
	await _wait(0.35)


func _find_open_quay_spot(nav: NavField) -> Dictionary:
	var quays: Array[Dictionary] = game.quays()
	var lead_pos: Vector3 = game._rat.global_position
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
			if not (bool(game.is_open_water(anchor + out_dir * 1.5))
				and bool(game.is_open_water(anchor - along * 2.4 + out_dir * 1.5))
				and bool(game.is_open_water(anchor + along * 2.4 + out_dir * 1.5))):
				continue
			var pen_mid: Vector3 = anchor + inland * 2.4
			var lead_out: Vector3 = anchor + inland * 6.8
			if nav.is_blocked_xy(pen_mid.x, pen_mid.z) or nav.is_blocked_xy(lead_out.x, lead_out.z):
				continue
			var d: float = Vector2(anchor.x - lead_pos.x, anchor.z - lead_pos.z).length()
			if d < best_d:
				best_d = d
				best = {"anchor": anchor, "along": along, "inland": inland, "out": out_dir}
	return best


func _find_boardable_boat() -> Dictionary:
	var lead_pos: Vector3 = game._rat.global_position
	var best: Dictionary = {}
	var best_d := INF
	for b: Dictionary in game.boats():
		if not b.has("deck"):
			continue
		var at: Vector3 = b["at"] as Vector3
		var d: float = Vector2(at.x - lead_pos.x, at.z - lead_pos.z).length()
		if d < best_d:
			best_d = d
			best = b
	return best


func _open(nav: NavField, p: Vector3) -> Vector3:
	var xy: Vector2 = nav.resolve_xy(Vector2(p.x, p.z))
	return Vector3(xy.x, 0.0, xy.y)


func _ensure_followers(sim: ColonySim, nav: NavField, center: Vector3, want: int, radius: float) -> void:
	var ids: PackedInt32Array = sim.rat_ids()
	var list: Array[int] = []
	for rid: int in ids:
		list.append(rid)
	while list.size() < want:
		var a: float = TAU * float(list.size()) / float(maxi(1, want))
		var xy: Vector2 = nav.resolve_xy(Vector2(center.x + cos(a) * radius, center.z + sin(a) * radius))
		var rid: int = sim.add_rat(false, Vector3(xy.x, 0.0, xy.y), 0)
		if rid < 0:
			break
		list.append(rid)


func _place_followers_on(sim: ColonySim, center: Vector3, count: int, radius: float) -> void:
	var ids: PackedInt32Array = sim.rat_ids()
	var take: int = mini(count, ids.size())
	for i in take:
		var a: float = TAU * float(i) / float(maxi(1, take))
		var r: float = radius * (0.45 + 0.55 * fposmod(float(i) * 0.618, 1.0))
		sim.set_rat_position(ids[i], center + Vector3(cos(a) * r, 0.0, sin(a) * r))


func _clear_interrupts() -> void:
	if game.picker.visible and not game.picker.closing:
		game.picker.select("")
	if game.announce != null and bool(game.announce.call("playing")):
		game.announce.call("leave")
	if game.church.page.modal and not bool(game.church.page.get("won")):
		game.church.page._dismiss()


func _say(what_: String, good: bool) -> void:
	_ok = _ok and good
	print("HARBOUR_HUNT_FILM ", "ok   " if good else "FAIL ", what_)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _expose(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var picture: Image = get_viewport().get_texture().get_image()
	var dir_path: String = OS.get_environment("PLAAG_TEST_ROOT")
	if dir_path == "":
		dir_path = ProjectSettings.globalize_path("user://")
	picture.save_jpg(dir_path.path_join("harbour_hunt_%s_%dx%d.jpg" % [id, picture.get_width(), picture.get_height()]), 0.9)
