## Opt-in film of the four Countryside townsfolk at work in the Countryside
## (--endless-probe --area=countryside --field-folk-film --seed=43).
## Captures a large Peasant Band standing and fighting then breaking once thinned,
## Reapers marking wide scythe arcs in enemy ink and cutting Followers inside,
## Shepherds with dogs harrying the swarm's edge, Pilgrims fleeing on the road to
## the Abbey, and the Countryside's Hue and Cry and ring-of-pitchforks Cordon.
extends Node

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const FieldFolk := preload("res://scripts/modes/endless/field_folk.gd")

var game: Node
var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(0.8)
	if not is_instance_valid(game):
		_say("countryside scene valid", false)
		get_tree().quit(1)
		return
	var area_id: String = str(game.get("area_id"))
	var crowd: Node = game.crowd
	var pressure: Node = crowd.pressure
	var folk: Node = crowd.fields
	_say("running in Countryside with FieldFolk", area_id == "countryside" and bool(crowd.is_countryside()) and folk != null)
	if area_id != "countryside" or folk == null:
		print("FIELD_FOLK_FILM ok=", _ok)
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

	# 1. Peasants: large Band stands and fights, then breaks and flees when thinned.
	var pe_spot: Vector3 = _open_spot_near(nav, base_pos, 6.2, 0)
	var pe_band: RefCounted = crowd.new_band("peasants")
	pe_band.anchor = pe_spot
	pe_band.home = pe_spot
	pe_band.waiting = 12
	crowd.bands.append(pe_band)
	var peasants: Array[Person] = []
	for i in 12:
		var a: float = TAU * float(i) / 12.0
		var r: float = 1.4 + 0.35 * float(i % 3)
		var xy: Vector2 = nav.resolve_xy(Vector2(pe_spot.x + cos(a) * r, pe_spot.z + sin(a) * r))
		var p: Person = crowd.recruit(pe_band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.infection.ward_left = 15.0
		p.wait = 0.0
		peasants.append(p)
	var t0: int = Time.get_ticks_msec()
	while not bool(pe_band.roused) and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.35)
	_say("Large Peasant Band rallied (%d)" % int(folk.peasant_rallies), bool(pe_band.roused) and int(folk.peasant_rallies) >= 1)
	await _expose("00_peasants_stand")

	var thinned := 0
	for p: Person in peasants:
		if thinned >= 7:
			break
		if is_instance_valid(p) and crowd.people.has(p):
			p.infection.ward_left = 0.0
			p.infection.catch_plague(0.0, 100000.0)
			thinned += 1
	await _wait(0.55)
	_say("Thinned Peasant Band broke and fled (%d)" % int(folk.peasant_breaks), not bool(pe_band.roused) and int(folk.peasant_breaks) >= 1)
	await _expose("01_peasants_break")
	_clear_people(crowd, peasants)

	# 2. Reapers: mark wide scythe arcs in enemy ink, then cut Followers inside the arc.
	for p0: Person in crowd.people.duplicate():
		if FieldFolk.is_reaper(p0):
			crowd.leave(p0)
	folk.clear_sweeps()
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	var reap_spot: Vector3 = _open_spot_near(nav, base_pos, 3.4, 2)
	var reap_band: RefCounted = crowd.new_band("reapers")
	reap_band.roused = true
	reap_band.anchor = reap_spot
	reap_band.home = reap_spot
	reap_band.waiting = 4
	crowd.bands.append(reap_band)
	var reapers: Array[Person] = []
	for i in 4:
		var a: float = TAU * float(i) / 4.0
		var xy: Vector2 = nav.resolve_xy(Vector2(reap_spot.x + cos(a) * 1.2, reap_spot.z + sin(a) * 1.2))
		var p: Person = crowd.recruit(reap_band, Vector3(xy.x, 0.0, xy.y), Vector2.ZERO)
		p.state = Person.CHARGE
		p.wait = 0.0
		p.cooldown = 0.0
		p.infection.ward_left = 15.0
		folk._scythe_cd.erase(p.get_instance_id())
		reapers.append(p)
	_ensure_followers(sim, nav, base_pos, 30, 1.8)
	colony.sim.relayout()
	colony._emit_counts_changed()
	t0 = Time.get_ticks_msec()
	while int(folk.sweeps_started) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.32)
	await _expose("02_reapers_arc")
	t0 = Time.get_ticks_msec()
	while int(folk.sweeps_landed) < 1 and Time.get_ticks_msec() - t0 < 2500:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.08)
	_say("Reapers marked & swept scythe arcs (started=%d, landed=%d, kills=%d)" % [
		int(folk.sweeps_started), int(folk.sweeps_landed), int(folk.sweep_kills)],
		int(folk.sweeps_started) >= 1 and int(folk.sweeps_landed) >= 1)
	await _expose("03_reapers_sweep")
	folk.clear_sweeps()
	_clear_people(crowd, reapers)

	# 3. Shepherds and their dogs: dogs dart out to harry the swarm's edge and return.
	for p0: Person in crowd.people.duplicate():
		if FieldFolk.is_shepherd(p0):
			crowd.leave(p0)
	folk.clear_dogs()
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	var shep_spot: Vector3 = _open_spot_near(nav, base_pos, 6.0, 4)
	var shep_band: RefCounted = crowd.new_band("shepherds")
	shep_band.anchor = shep_spot
	shep_band.home = shep_spot
	shep_band.heading = Vector3.RIGHT
	shep_band.route.clear()
	shep_band.route.append(shep_spot + Vector3(32.0, 0.0, 0.0))
	shep_band.waiting = 3
	crowd.bands.append(shep_band)
	var shepherds: Array[Person] = []
	for i in 3:
		var xy: Vector2 = nav.resolve_xy(Vector2(shep_spot.x + float(i) * 1.4, shep_spot.z))
		var p: Person = crowd.recruit(shep_band, Vector3(xy.x, 0.0, xy.y), Vector2(float(i), 0.0))
		p.state = Person.MARCH
		p.infection.ward_left = 15.0
		shepherds.append(p)
	for dg: Variant in folk.dogs:
		dg.set("harry_cd", 0.0)
	var edge_xy: Vector2 = nav.resolve_xy(Vector2(
		lerpf(base_pos.x, shep_spot.x, 0.55),
		lerpf(base_pos.z, shep_spot.z, 0.55)
	))
	_ensure_followers(sim, nav, Vector3(edge_xy.x, 0.0, edge_xy.y), 24, 1.5)
	colony.sim.relayout()
	colony._emit_counts_changed()
	t0 = Time.get_ticks_msec()
	while int(folk.dogs_harried) < 1 and Time.get_ticks_msec() - t0 < 3000:
		_clear_interrupts(game)
		await get_tree().physics_frame
	await _wait(0.12)
	_say("Shepherds' dogs harried edge Followers (dogs=%d, harried=%d, kills=%d)" % [
		int(folk.dogs_spawned), int(folk.dogs_harried), int(folk.dog_kills)],
		int(folk.dogs_spawned) >= 1 and int(folk.dogs_harried) >= 1)
	await _expose("04_shepherds_dogs")
	_clear_people(crowd, shepherds)
	folk.clear_dogs()

	# 4. Pilgrims on the road to the Abbey: flee when the swarm approaches.
	var pil_spot: Vector3 = _open_spot_near(nav, base_pos, 5.4, 6)
	var pil_band: RefCounted = crowd.new_band("pilgrims")
	pil_band.anchor = pil_spot
	pil_band.home = pil_spot
	pil_band.heading = Vector3.RIGHT
	pil_band.route.clear()
	pil_band.route.append(pil_spot + Vector3(36.0, 0.0, 0.0))
	pil_band.waiting = 8
	crowd.bands.append(pil_band)
	var pilgrims: Array[Person] = []
	for i in 8:
		var xy: Vector2 = nav.resolve_xy(Vector2(pil_spot.x + float(i % 4) * 1.2, pil_spot.z + (float(i / 4) - 0.5) * 1.4))
		var p: Person = crowd.recruit(pil_band, Vector3(xy.x, 0.0, xy.y), Vector2(float(i % 4), float(i / 4)))
		p.state = Person.MARCH
		p.infection.ward_left = 15.0
		pilgrims.append(p)
	await _wait(0.75)
	var pil_fleeing := 0
	for p: Person in pilgrims:
		if is_instance_valid(p) and p.state in [Person.PANIC, Person.SHELTER, Person.STEP]:
			pil_fleeing += 1
	_say("Pilgrims fled from the swarm (%d/8)" % pil_fleeing, pil_fleeing >= 1)
	await _expose("05_pilgrims_flee")
	_clear_people(crowd, pilgrims)

	# 5. Countryside Hue and Cry + ring-of-pitchforks Cordon.
	lead.position = Vector3(base_pos.x, lead.position.y, base_pos.z)
	lead.velocity = Vector3.ZERO
	d._t_from = d.elapsed
	d._v_from = 3.5
	d.vigilance = 3.5
	d.step = 3
	# The staged clock skips announcements.
	pressure.announced["pitchfork_levy"] = true
	pressure.announced["reapers"] = true
	var hue_kind: String = pressure._pick_hue_kind()
	var hue_ok: bool = pressure.trigger_hue_and_cry(hue_kind, true, true)
	await _wait(1.0)
	_say("Countryside Hue and Cry raised (%s)" % hue_kind, hue_ok and (FieldFolk.is_levy_kind(hue_kind) or FieldFolk.is_reaper_kind(hue_kind)))

	var cordon_ok: bool = pressure.trigger_cordon("", true)
	var cordon: RefCounted = pressure.active_cordon
	await _wait(1.8)
	_say("Countryside pitchfork Cordon closing (kind=%s, spawned=%d)" % [
		str(cordon.kind) if cordon != null else "",
		int(cordon.spawned) if cordon != null else 0],
		cordon_ok and cordon != null and FieldFolk.is_levy_kind(str(cordon.kind)) and int(cordon.spawned) >= 10)
	await _expose("06_countryside_cordon")

	print("FIELD_FOLK_FILM ok=", _ok,
		" area=", area_id,
		" rallies=", int(folk.peasant_rallies),
		" breaks=", int(folk.peasant_breaks),
		" sweeps_started=", int(folk.sweeps_started),
		" sweeps_landed=", int(folk.sweeps_landed),
		" sweep_kills=", int(folk.sweep_kills),
		" dogs_harried=", int(folk.dogs_harried),
		" dogs_returned=", int(folk.dogs_returned),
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
	print("FIELD_FOLK ", "ok   " if good else "FAIL ", what_)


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
	picture.save_jpg(dir_path.path_join("field_folk_%s_%dx%d.jpg" % [id, picture.get_width(), picture.get_height()]), 0.9)
