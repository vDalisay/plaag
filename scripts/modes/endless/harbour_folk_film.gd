## Opt-in film of the four Harbour townsfolk at work in the Harbour
## (--endless-probe --area=harbour --harbour-folk-film --seed=43).
## Captures Dockers milling, Fishwives flinging fish guts & luring Followers
## (leaving the Lead Rat free), Sailors forming knots of 3..5 & hooking a
## Follower with a boathook, and the Harbour Watch raising Hue and Cry and
## closing a Cordon.
extends Node

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const HarbourFolk := preload("res://scripts/modes/endless/harbour_folk.gd")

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
	var crowd: Node = game.crowd
	var pressure: Node = crowd.pressure
	var folk: Node = crowd.harbour
	_say("running in Harbour with HarbourFolk", area_id == "harbour" and bool(crowd.is_harbour()) and folk != null)
	if area_id != "harbour" or folk == null:
		print("HARBOUR_FOLK_FILM ok=", _ok)
		get_tree().quit(1)
		return

	var lead: Node3D = game._rat
	var colony: Node = game._colony
	var sim: ColonySim = colony.sim
	var nav: NavField = colony.nav
	var d: RoundDirector = game.director
	lead.god_mode = true
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF

	# Populate a visible Colony around the Lead Rat.
	var base_xy: Vector2 = nav.resolve_xy(Vector2(lead.position.x, lead.position.z))
	var base_pos := Vector3(base_xy.x, 0.0, base_xy.y)
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(sim, nav, base_pos, 32, 2.4)
	colony.sim.relayout()
	colony._emit_counts_changed()
	await _wait(0.35)

	# 1. Dockers: common everyday Harbour Crowd milling.
	var dock_band: RefCounted = crowd.new_band("dockers")
	dock_band.anchor = base_pos
	dock_band.home = base_pos
	dock_band.waiting = 10
	crowd.bands.append(dock_band)
	var dockers: Array[Person] = []
	var dock_spot: Vector3 = _open_spot_near(nav, base_pos, 6.5, 0)
	for i in 10:
		var a: float = TAU * float(i) / 10.0
		var r: float = 1.6 + 0.35 * float(i % 3)
		var xy: Vector2 = nav.resolve_xy(Vector2(dock_spot.x + cos(a) * r, dock_spot.z + sin(a) * r))
		var p: Person = crowd.recruit(dock_band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.infection.ward_left = 12.0
		dockers.append(p)
	await _wait(0.5)
	_say("Dockers staged (%d)" % dockers.size(), dockers.size() == 10)
	await _expose("00_dockers")
	_clear_people(crowd, dockers)

	# 2. Fishwives: flee and fling fish guts -> Followers break off to feed; Lead Rat stays free.
	folk.clear_lures()
	_ensure_followers(sim, nav, base_pos, 28, 2.2)
	colony.sim.relayout()
	colony._emit_counts_changed()
	var lead_start := Vector3(lead.position.x, lead.position.y, lead.position.z)
	var fw_band: RefCounted = crowd.new_band("fishwives")
	fw_band.anchor = base_pos
	fw_band.home = base_pos
	fw_band.waiting = 5
	crowd.bands.append(fw_band)
	var fishwives: Array[Person] = []
	for i in 5:
		var a: float = TAU * float(i) / 5.0 + 0.25
		var xy: Vector2 = nav.resolve_xy(Vector2(base_pos.x + cos(a) * 4.5, base_pos.z + sin(a) * 4.5))
		var p: Person = crowd.recruit(fw_band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.infection.ward_left = 12.0
		p.wait = 0.0
		p.flee_wait = 0.0
		folk._fishwife_cd.erase(p.get_instance_id())
		fishwives.append(p)
	var t0: int = Time.get_ticks_msec()
	while int(folk.guts_thrown) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.22)
	await _expose("01_fishwives_fling")
	t0 = Time.get_ticks_msec()
	while int(folk.active_lured_count()) < 1 and Time.get_ticks_msec() - t0 < 2000:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.65)
	var lead_drift: float = Vector2(lead.position.x - lead_start.x, lead.position.z - lead_start.z).length()
	_say("Fishwives flung guts & lured Followers (guts=%d, lures=%d, pulled=%d, lead_drift=%.2f)" % [
		int(folk.guts_thrown), int(folk.lures_landed), int(folk.rats_lured), lead_drift],
		int(folk.guts_thrown) >= 1 and int(folk.lures_landed) >= 1 and int(folk.rats_lured) >= 1 and lead_drift < 0.4)
	await _expose("02_fishwives_lure")
	folk.clear_lures()
	_clear_people(crowd, fishwives)

	# 3. Sailors with boathooks: gather into active knots of 3..5 and hook a Follower out of the swarm.
	var sailor_spot: Vector3 = _open_spot_near(nav, base_pos, 6.2, 2)
	var sailor_band: RefCounted = crowd.new_band("sailors")
	sailor_band.roused = true
	sailor_band.anchor = sailor_spot
	sailor_band.home = sailor_spot
	sailor_band.waiting = 8
	crowd.bands.append(sailor_band)
	var sailors: Array[Person] = []
	for i in 8:
		var cluster: Vector3 = sailor_spot if i < 4 else _open_spot_near(nav, base_pos, 6.2, 6)
		var a: float = TAU * float(i % 4) / 4.0
		var xy: Vector2 = nav.resolve_xy(Vector2(cluster.x + cos(a) * 1.3, cluster.z + sin(a) * 1.3))
		var p: Person = crowd.recruit(sailor_band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.state = Person.CHARGE
		p.wait = 0.0
		p.cooldown = 0.0
		p.infection.ward_left = 15.0
		folk._hook_cd.erase(p.get_instance_id())
		sailors.append(p)
	var mid_hook: Vector3 = sailor_spot.lerp(base_pos, 0.45)
	var mid_xy: Vector2 = nav.resolve_xy(Vector2(mid_hook.x, mid_hook.z))
	_ensure_followers(sim, nav, Vector3(mid_xy.x, 0.0, mid_xy.y), 24, 1.4)
	colony.sim.relayout()
	colony._emit_counts_changed()
	t0 = Time.get_ticks_msec()
	while int(folk.active_knot_count()) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.25)
	await _expose("03_sailors_knot")
	t0 = Time.get_ticks_msec()
	while int(folk.hooks_landed) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.15)
	_say("Sailors knotted & hooked Follower (knots=%d, active=%d, hooks=%d)" % [
		int(folk.knots_formed), int(folk.active_knot_count()), int(folk.hooks_landed)],
		int(folk.knots_formed) >= 1 and int(folk.hooks_landed) >= 1)
	await _expose("04_sailors_hook")
	_clear_people(crowd, sailors)

	# 4. Harbour Watch: Hue and Cry + Cordon (lanterns & pikes).
	d._t_from = d.elapsed
	d._v_from = 3.5
	d.vigilance = 3.5
	d.step = 3
	# The staged clock skips the Watch's announcement.
	pressure.announced["harbour_watch"] = true
	var hue_kind: String = pressure._pick_hue_kind()
	var hue_ok: bool = pressure.trigger_hue_and_cry(hue_kind, true, true)
	await _wait(1.6)
	_say("Harbour Watch Hue and Cry raised (%s)" % hue_kind, hue_ok and hue_kind == "harbour_watch")
	await _expose("05_watch_hue")

	var cordon_ok: bool = pressure.trigger_cordon("", true)
	var cordon: RefCounted = pressure.active_cordon
	await _wait(1.8)
	_say("Harbour Watch Cordon closing (kind=%s, spawned=%d)" % [
		str(cordon.kind) if cordon != null else "", int(cordon.spawned) if cordon != null else 0],
		cordon_ok and cordon != null and str(cordon.kind) == "harbour_watch" and int(cordon.spawned) >= 10)
	await _expose("06_watch_cordon")

	print("HARBOUR_FOLK_FILM ok=", _ok,
		" area=", area_id,
		" guts=", int(folk.guts_thrown),
		" lures=", int(folk.lures_landed),
		" rats_lured=", int(folk.rats_lured),
		" knots=", int(folk.knots_formed),
		" hooks=", int(folk.hooks_landed),
		" hues=", int(pressure.hue_and_cries),
		" cordons=", int(pressure.cordons))
	get_tree().quit(0 if _ok else 1)


func _open_spot_near(nav: NavField, origin: Vector3, dist: float, start_i: int) -> Vector3:
	for step_i in 8:
		var idx: int = (start_i + step_i) % 8
		var a: float = TAU * float(idx) / 8.0
		var cand := Vector2(origin.x + cos(a) * dist, origin.z + sin(a) * dist)
		if not nav.is_blocked_xy(cand.x, cand.y):
			return Vector3(cand.x, 0.0, cand.y)
	var fallback: Vector2 = nav.resolve_xy(Vector2(origin.x + dist, origin.z))
	return Vector3(fallback.x, 0.0, fallback.y)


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
	var take: int = mini(want, list.size())
	for i in take:
		var a: float = TAU * float(i) / float(maxi(1, take))
		var r: float = radius * (0.65 + 0.35 * fposmod(float(i) * 0.618, 1.0))
		var xy: Vector2 = nav.resolve_xy(Vector2(center.x + cos(a) * r, center.z + sin(a) * r))
		sim.set_rat_position(list[i], Vector3(xy.x, 0.0, xy.y))


func _clear_people(crowd: Node, list: Array[Person]) -> void:
	for p: Person in list:
		if is_instance_valid(p):
			p.infection.ward_left = 0.0
			if crowd.people.has(p):
				crowd.leave(p)


func _clear_interrupts(scene_node: Node) -> void:
	if scene_node.picker.visible and not scene_node.picker.closing:
		scene_node.picker.select("")
	if scene_node.announce != null and bool(scene_node.announce.call("playing")):
		scene_node.announce.call("leave")
	if scene_node.church.page.modal and not bool(scene_node.church.page.get("won")):
		scene_node.church.page._dismiss()


func _say(what_: String, good: bool) -> void:
	_ok = _ok and good
	print("HARBOUR_FOLK ", "ok   " if good else "FAIL ", what_)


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
	picture.save_jpg(dir_path.path_join("harbour_folk_%s_%dx%d.jpg" % [id, picture.get_width(), picture.get_height()]), 0.9)
