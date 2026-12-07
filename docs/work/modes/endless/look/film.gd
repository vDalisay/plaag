extends "res://scripts/vfx/vfx_film.gd"
## The look lane's films (docs/work/modes/endless/look): the Lead Rat's tail as it
## runs, the gorging edge while it eats, and the bars over the enemy's heads.
##   ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 600
##     -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--vfx-film=2',
##       '--vfx-script=res://docs/work/modes/endless/look/film.gd','--vfx-scenes=bars,tail,gorge',
##       '--look-tag=after')
## Bars first, on a street nobody has eaten from yet. --look-tag=<before|after>
## prefixes every picture. Pictures go to PLAAG_TEST_ROOT/endless/vfx.

## Metres of street the page is high: alone, 100 rats, 400, 1000 (follow_camera.gd).
const VIEWS := [13.0, 23.5, 34.0, 41.5]

var game: Node
var _view := 0.0                # held page height, 0 the camera's own
var _run := ""                  # the action held down
var _pinned := {}               # one of the Crowd -> where it is held


func start(after: float) -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--look-tag="):
			tag = a.trim_prefix("--look-tag=") + "_"
	await super(after)


func _process(delta: float) -> void:
	super(delta)
	if _run != "":
		Input.action_press(_run)
	for p: Variant in _pinned:
		p.position = _pinned[p]
	if _view > 0.0 and game != null:
		var cam: Camera3D = game._camera
		cam.swarm_view = false
		cam.max_swarm_zoom = 0.0
		cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
		cam._cur_distance = cam.distance


func _ready_street() -> void:
	game = get_tree().current_scene
	game.next_hand = INF
	game.quiet_until = INF
	game.choice_after = INF
	game._spawner._next_hunt = INF
	game.escort_at = INF
	game.rites.paused = true
	game.church.next = game.church.ORDER.size()
	lead.set("god_mode", true)
	_hold_still(true)


## A box of the screen round a point of the street, in the window's own pixels.
func _crop(title: String, world: Vector3, half: Vector2) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var cam := get_viewport().get_camera_3d()
	var k := float(img.get_height()) / get_viewport().get_visible_rect().size.y
	var at := cam.unproject_position(world) * k
	var box := Rect2i(Vector2i(at - half), Vector2i(half * 2.0)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	img.get_region(box).save_png(root.path_join(tag + title + ".png"))


func _whole(title: String) -> void:
	await _shot(title, 1.0, 99999)


func _followers(n: int) -> void:
	var sim: ColonySim = game._colony.sim
	for i in maxi(0, n - sim.rat_count()):
		sim.add_rat(false, lead.global_position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i) * 0.10)
	game._colony._emit_counts_changed()


# ------------------------------------------------------------------------ the tail
## Running left and right and standing, at each height of the street camera, over
## paper and among the Colony.
func _tail() -> void:
	_ready_street()
	for v: float in VIEWS:
		_view = v
		if v > 20.0:
			_followers(int(v * 4.0))
		for way: String in ["move_left", "move_right"]:
			await _to_open()
			_go_to(lead.global_position + (Vector3.RIGHT if way == "move_left" else Vector3.LEFT) * 5.0)
			await _wait(0.4)
			_run = way
			await _wait(0.5)
			for i in 4:
				await _crop("tail_%02d_%s_%d" % [int(v), way.trim_prefix("move_"), i], lead.global_position + Vector3(0, 0.4, 0), Vector2(520, 300))
				await _wait(0.09)
			if way == "move_left":
				await _whole("tail_%02d_page" % int(v))
			_run = ""
			await _wait(0.4)
			await _crop("tail_%02d_%s_crouch" % [int(v), way.trim_prefix("move_")], lead.global_position + Vector3(0, 0.4, 0), Vector2(520, 300))
		await _wait(2.6)
		await _crop("tail_%02d_sit" % int(v), lead.global_position + Vector3(0, 0.4, 0), Vector2(520, 300))
	_view = 0.0


# ----------------------------------------------------------------------- gorging
## The Lead Rat at a townsperson, a pig and an Elite, with the camera as it plays.
func _gorge() -> void:
	_ready_street()
	game._camera.swarm_view = true
	await _to_open()
	_pack(30)
	var colony := get_tree().get_first_node_in_group("colony")
	var people: Array = await _gather(8, 2.5, 7.0)
	game.crowd.set("_strike_gap", 99.0)
	if not people.is_empty():
		var meal: Variant = people[0]
		meal.position = lead.global_position + Vector3(0.9, 0, 0.2)
		_slay([meal])
	await _meal("person", colony)
	var pig: Variant = game.prey._put("pig", lead.global_position + Vector3(1.1, 0, 0.3), 0)
	if pig != null:
		pig.infection.bite(100000.0, 0.0)
	await _meal("pig", colony)
	var t: RefCounted = game.rites.wear(null, game.perks["gorge"], "Butcher", game.crowd.free_spot(lead.global_position + Vector3(1.4, 0, 0.4)))
	if t != null:
		await _wait(0.3)
		t.person.infection.bite(100000.0, 0.0)
	await _meal("elite", colony)
	Settings.reduce_motion = true
	Settings.effects_level = 0
	await _meal("calm", colony, 6)
	Settings.reduce_motion = false
	Settings.effects_level = 1


func _meal(what: String, colony: Node, frames := 14) -> void:
	await _wait(0.7)
	var body: Node3D
	for c: Node3D in get_tree().get_nodes_in_group("corpses"):
		if body == null or c.global_position.distance_to(lead.global_position) < body.global_position.distance_to(lead.global_position):
			body = c
	if body != null:
		lead.global_position = body.global_position + Vector3(-0.7, 0, 0.1)
	await _wait(0.2)
	await _whole("gorge_%s_00_start" % what)
	for i in frames:
		await _wait(0.1 if i < 6 else 0.25)
		await _whole("gorge_%s_%02d" % [what, i + 1])
		print("LOOK gorge %s %d intensity %.2f view %.1f feeding %s night %s" % [what, i + 1, float(colony.get("gorge_intensity")), get_viewport().get_camera_3d().size, lead.get("is_feeding"),
			colony.get("_mouth").get("_shut_sent") if colony.get("_mouth") != null else null])
	for c in get_tree().get_nodes_in_group("corpses"):
		if c.global_position.distance_to(lead.global_position) < 4.0:
			c.remove_from_group("corpses")
	for i in 4:
		await _wait(0.2)
		await _whole("gorge_%s_out_%d" % [what, i])


# ------------------------------------------------------------------------- bars
## Bitten people at every height of Infection, a struck one, a pig and a cat, an
## Elite, a Band further off and an engine, at 13 and 26 metres.
func _bars() -> void:
	_ready_street()
	await _to_open()
	game.crowd.set("_strike_gap", 99.0)
	var people: Array = await _gather(12, 2.4, 6.5)
	var levels := [6.0, 14.0, 24.0, 33.0, 45.0, 52.0, 63.0, 71.0, 82.0, 90.0, 97.0, 38.0]
	for i in people.size():
		people[i].infection.gain_cap = 0.0
		people[i].infection.bite(levels[i % levels.size()] / maxf(0.01, people[i].infection.gain_multiplier), 0.0)
		_pinned[people[i]] = people[i].position
	for kind: String in ["pig", "cat", "dog"]:
		var c: Variant = game.prey._put(kind, lead.global_position + Vector3(-4.0 + 3.6 * ["pig", "cat", "dog"].find(kind), 0, 4.2), 0)
		if c != null:
			c.infection.bite([30.0, 62.0, 12.0][["pig", "cat", "dog"].find(kind)], 0.0)
	var t: RefCounted = game.rites.wear(null, game.perks["gorge"], "Knight", game.crowd.free_spot(lead.global_position + Vector3(9.5, 0, -1.0)))
	if t != null:
		t.person.infection.gain_cap = 0.0
		t.person.infection.bite(40.0 / maxf(0.01, t.person.infection.gain_multiplier), 0.0)
	game.crowd.siege.muster()
	for e: RefCounted in game.crowd.siege.engines:
		e.at = lead.global_position + Vector3(-10.0, 0, -9.0)
		e.gnawed = 6.0
	for v: float in [13.0, 26.0]:
		_view = v
		await _wait(1.2)
		await _whole("bars_%02d" % int(v))
		await _crop("bars_%02d_near" % int(v), lead.global_position + Vector3(0, 1.0, 0), Vector2(900, 470))
		# A blow on two of them, and on the Elite.
		people[3].infection.bite(2.0, 0.0)
		people[8].infection.bite(2.0, 0.0)
		if t != null:
			t.person.infection.bite(2.0, 0.0)
		await _wait(0.03)
		await _crop("bars_%02d_struck" % int(v), lead.global_position + Vector3(0, 1.0, 0), Vector2(900, 470))
		await _wait(0.4)
	_pinned.clear()
	# A Band further off, two of it bitten: the one bar over its middle.
	var host := get_tree().get_first_node_in_group("crowd_host")
	var far: RefCounted
	for band: RefCounted in host.get("bands"):
		if int(band.get("total")) >= 5 and (band.get("middle") as Vector3).distance_to(lead.global_position) > 9.0:
			if far == null or (band.get("middle") as Vector3).distance_to(lead.global_position) < (far.get("middle") as Vector3).distance_to(lead.global_position):
				far = band
	if far == null:
		game.crowd.send("mob", 18)
		await _wait(2.0)
		for band: RefCounted in host.get("bands"):
			if int(band.get("total")) >= 5:
				far = band
	var bitten := 0
	for p: Variant in game.crowd.people:
		if far != null and p.band == far and bitten < 2:
			p.infection.bite(20.0, 0.0)
			bitten += 1
	_view = 30.0
	await _wait(0.8)
	print("LOOK band %s bitten %d at %s" % [far != null, bitten, far.get("middle") if far != null else null])
	await _whole("bars_band")
	if far != null:
		await _crop("bars_band_near", far.get("middle") + Vector3.UP * 4.2, Vector2(700, 300))
	_view = 0.0
