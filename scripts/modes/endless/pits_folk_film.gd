## Opt-in film of the four Plague Pits townsfolk at work in the Plague Pits
## (--endless-probe --area=pits --pits-folk-film --seed=43).
## Captures Corpse-bearers dropping corpses that Followers feed on, Gravediggers
## marking and burying Followers under thrown earth, Flagellant processions
## lashing Followers back and spreading frenzy, and the Pit Watch raising Hue
## and Cry and closing a burning Cordon ring of fire.
extends Node

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const PitsFolk := preload("res://scripts/modes/endless/pits_folk.gd")

var game: Node
var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(0.8)
	if not is_instance_valid(game):
		_say("pits scene valid", false)
		get_tree().quit(1)
		return
	var area_id: String = str(game.get("area_id"))
	var crowd: Node = game.crowd
	var pressure: Node = crowd.pressure
	var folk: Node = crowd.pits
	_say("running in Plague Pits with PitsFolk", area_id == "pits" and bool(crowd.is_pits()) and folk != null)
	if area_id != "pits" or folk == null:
		print("PITS_FOLK_FILM ok=", _ok)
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
	colony.colony_feed = true

	# Populate a visible Colony around the Lead Rat.
	var base_xy: Vector2 = nav.resolve_xy(Vector2(lead.position.x, lead.position.z))
	var base_pos := Vector3(base_xy.x, 0.0, base_xy.y)
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	_ensure_followers(sim, nav, base_pos, 32, 2.4)
	colony.sim.relayout()
	colony._emit_counts_changed()
	await _wait(0.35)

	# 1. Corpse-bearers: startle, drop their corpses, flee, and Followers feed on them.
	var cb_spot: Vector3 = _open_spot_near(nav, base_pos, 6.2, 0)
	var cb_band: RefCounted = crowd.new_band("corpse_bearers")
	cb_band.anchor = cb_spot
	cb_band.home = cb_spot
	cb_band.waiting = 8
	crowd.bands.append(cb_band)
	var bearers: Array[Person] = []
	for i in 8:
		var a: float = TAU * float(i) / 8.0
		var r: float = 1.6 + 0.35 * float(i % 3)
		var xy: Vector2 = nav.resolve_xy(Vector2(cb_spot.x + cos(a) * r, cb_spot.z + sin(a) * r))
		var p: Person = crowd.recruit(cb_band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.infection.ward_left = 12.0
		p.wait = 0.0
		p.flee_wait = 0.0
		bearers.append(p)
	await _wait(0.15)
	await _expose("00_corpse_bearers")
	var t0: int = Time.get_ticks_msec()
	while int(folk.corpses_dropped) < 2 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	if folk.last_dropped_corpse != null and is_instance_valid(folk.last_dropped_corpse):
		var drop_pos: Vector3 = (folk.last_dropped_corpse as Node3D).global_position
		_ensure_followers(sim, nav, drop_pos, 24, 1.4)
		colony.sim.relayout()
		colony._emit_counts_changed()
	await _wait(0.45)
	_say("Corpse-bearers dropped corpses (%d)" % int(folk.corpses_dropped), int(folk.corpses_dropped) >= 1)
	await _expose("01_corpse_drop_feed")
	_clear_people(crowd, bearers)

	# 2. Gravediggers: mark the landing spot in enemy ink, then earth lands on Followers.
	for p0: Person in crowd.people.duplicate():
		if PitsFolk.is_gravedigger(p0):
			crowd.leave(p0)
	folk.clear_earth()
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	var dig_spot: Vector3 = _open_spot_near(nav, base_pos, 6.0, 2)
	var dig_band: RefCounted = crowd.new_band("gravediggers")
	dig_band.roused = true
	dig_band.anchor = dig_spot
	dig_band.home = dig_spot
	dig_band.waiting = 6
	crowd.bands.append(dig_band)
	var diggers: Array[Person] = []
	for i in 6:
		var a: float = TAU * float(i) / 6.0
		var xy: Vector2 = nav.resolve_xy(Vector2(dig_spot.x + cos(a) * 1.4, dig_spot.z + sin(a) * 1.4))
		var p: Person = crowd.recruit(dig_band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.state = Person.CHARGE
		p.wait = 0.0
		p.cooldown = 0.0
		p.infection.ward_left = 15.0
		folk._earth_cd.erase(p.get_instance_id())
		diggers.append(p)
	_ensure_followers(sim, nav, base_pos, 28, 1.5)
	colony.sim.relayout()
	colony._emit_counts_changed()
	t0 = Time.get_ticks_msec()
	while int(folk.earth_thrown) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.30)
	await _expose("02_gravediggers_mark")
	t0 = Time.get_ticks_msec()
	while int(folk.earth_landed) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.10)
	_say("Gravediggers marked & threw earth (thrown=%d, landed=%d, kills=%d)" % [
		int(folk.earth_thrown), int(folk.earth_landed), int(folk.earth_kills)],
		int(folk.earth_thrown) >= 1 and int(folk.earth_landed) >= 1)
	await _expose("03_gravediggers_bury")
	folk.clear_earth()
	_clear_people(crowd, diggers)

	# 3. Flagellants: procession lashes Followers back and spreads frenzy to neighbours.
	var lead_flag_xy: Vector2 = nav.resolve_xy(Vector2(base_pos.x - 2.2, base_pos.z))
	lead.position = Vector3(lead_flag_xy.x, lead.position.y, lead_flag_xy.y)
	lead.velocity = Vector3.ZERO
	for p0: Person in crowd.people.duplicate():
		if PitsFolk.is_flagellant(p0):
			crowd.leave(p0)
	var flag_band: RefCounted = crowd.new_band("flagellants")
	flag_band.anchor = base_pos + Vector3(12.0, 0.0, 0.0)
	flag_band.home = base_pos
	flag_band.heading = Vector3.RIGHT
	flag_band.route.clear()
	flag_band.route.append(base_pos + Vector3(36.0, 0.0, 0.0))
	flag_band.waiting = 8
	crowd.bands.append(flag_band)
	var flagellants: Array[Person] = []
	for i in 8:
		var col_x: float = float(i % 4) * 1.4
		var col_z: float = (float(i / 4) - 0.5) * 1.8
		var xy: Vector2 = nav.resolve_xy(Vector2(base_pos.x + col_x, base_pos.z + col_z))
		var p: Person = crowd.recruit(flag_band, Vector3(xy.x, 0.0, xy.y), Vector2(float(i % 4), float(i / 4)))
		p.state = Person.MARCH
		p.infection.ward_left = 15.0
		folk._lash_cd.erase(p.get_instance_id())
		flagellants.append(p)
	var rat_front_xy: Vector2 = nav.resolve_xy(Vector2(base_pos.x - 1.5, base_pos.z))
	_ensure_followers(sim, nav, Vector3(rat_front_xy.x, 0.0, rat_front_xy.y), 24, 1.1)
	colony.sim.relayout()
	colony._emit_counts_changed()
	t0 = Time.get_ticks_msec()
	while int(folk.lashes_landed) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.18)
	_say("Flagellants lashed Followers & spread frenzy (lashes=%d, rats=%d, spreads=%d)" % [
		int(folk.lashes_landed), int(folk.rats_lashed), int(folk.frenzy_spreads)],
		int(folk.lashes_landed) >= 1 and int(folk.frenzy_spreads) >= 1)
	await _expose("04_flagellants_lash")
	_clear_people(crowd, flagellants)

	# 4. The Pit Watch: Hue and Cry + Cordon ring of fire.
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	d._t_from = d.elapsed
	d._v_from = 3.5
	d.vigilance = 3.5
	d.step = 3
	# The staged clock skips the Pit Watch's announcement.
	pressure.announced["pit_watch"] = true
	var hue_kind: String = pressure._pick_hue_kind()
	var hue_ok: bool = pressure.trigger_hue_and_cry(hue_kind, true, true)
	await _wait(1.6)
	_say("Pit Watch Hue and Cry raised (%s)" % hue_kind, hue_ok and PitsFolk.is_watch_kind(hue_kind))
	await _expose("05_watch_hue")

	var cordon_ok: bool = pressure.trigger_cordon("", true)
	var cordon: RefCounted = pressure.active_cordon
	await _wait(1.8)
	_say("Pit Watch Cordon ring of fire closing (kind=%s, spawned=%d, fire=%s)" % [
		str(cordon.kind) if cordon != null else "",
		int(cordon.spawned) if cordon != null else 0,
		str(folk.fire_ring_active())],
		cordon_ok and cordon != null and PitsFolk.is_watch_kind(str(cordon.kind)) and int(cordon.spawned) >= 10 and bool(folk.fire_ring_active()))
	await _expose("06_watch_fire_cordon")

	print("PITS_FOLK_FILM ok=", _ok,
		" area=", area_id,
		" drops=", int(folk.corpses_dropped),
		" earth_thrown=", int(folk.earth_thrown),
		" earth_landed=", int(folk.earth_landed),
		" earth_kills=", int(folk.earth_kills),
		" lashes=", int(folk.lashes_landed),
		" frenzy_spreads=", int(folk.frenzy_spreads),
		" hues=", int(pressure.hue_and_cries),
		" cordons=", int(pressure.cordons),
		" fire_burns=", int(folk.fire_ring_burns))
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
	print("PITS_FOLK ", "ok   " if good else "FAIL ", what_)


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
	picture.save_jpg(dir_path.path_join("pits_folk_%s_%dx%d.jpg" % [id, picture.get_width(), picture.get_height()]), 0.9)
