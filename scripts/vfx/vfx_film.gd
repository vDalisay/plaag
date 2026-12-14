extends Node
## Dev: films one moment after another into PLAAG_TEST_ROOT/vfx and quits. Run in
## Endless (a crowd is sent in for what needs one).
##   --vfx-film=<s>          from <s> on: every effect kind, three frames each,
##                           on a packed street with two telegraphs standing
##   --vfx-scenes=a,b,c      instead: feast, hit, gnaw, canal, well, trees, fall,
##                           arrival, landmark, death, tiers, cover, fire, blows, ours, inks,
##                           mouth, health, wound, blood, marks,
##                           page1080, calm (after --vfx-film's <s>)

const Recipes := preload("res://scripts/vfx/vfx_recipes.gd")

const COVER_GAP := 1.5

var vfx: Node
var kinds: Array[StringName] = []
var scenes: PackedStringArray = []
var lead: Node3D
var root := ""
var through_pause := false
var held := false
var gorging := -1.0
var tag := ""


func start(after: float) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = OS.get_environment("PLAAG_TEST_ROOT").path_join("vfx")
	DirAccess.make_dir_recursive_absolute(root)
	await get_tree().create_timer(after, false).timeout
	lead = get_tree().get_first_node_in_group("lead_rat") as Node3D
	if scenes.is_empty():
		await _every_kind()
	for scene in scenes:
		print("VFX scene ", scene)
		await call("_" + scene)
	print("VFX film done")
	get_tree().quit()


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout
	while get_tree().paused and not through_pause:
		await get_tree().process_frame


## The barest ground near, so roofs hide nothing.
func _to_open() -> void:
	var best := lead.global_position
	var most := 0.0
	var houses := get_tree().get_nodes_in_group("houses")
	for i in 240:
		var at := lead.global_position + Vector3(fmod(i * 7.31, 44.0) - 22.0, 0.0, fmod(i * 3.17, 30.0) - 15.0)
		var room := 30.0
		for h: Node3D in houses:
			room = minf(room, h.global_position.distance_to(at))
		if room > most:
			most = room
			best = at
	_go_to(best)
	await _wait(0.3)


## `n` of the Crowd round the Lead Rat, at `from`..`to` metres.
func _gather(n: int, from: float, to: float) -> Array:
	var crowd: Variant = get_tree().current_scene.get("crowd")
	if crowd == null:
		return []
	crowd.send("market", n)
	for i in 60:
		if crowd.people.size() >= n:
			break
		await _wait(0.1)
	var got := []
	for p: Variant in crowd.people:
		if got.size() >= n:
			break
		p.position = lead.global_position + Vector3.RIGHT.rotated(Vector3.UP, got.size() * 2.4) * lerpf(from, to, sqrt(got.size() / float(n)))
		got.append(p)
	return got


func _slay(people: Array) -> void:
	for p: Variant in people:
		p.infection.bite(999.0, 0.0)


## `share` of the screen round its middle.
func _shot(title: String, share := 1.0, wide := 1120) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var part := Vector2i(img.get_size() * share)
	img = img.get_region(Rect2i((img.get_size() - part) / 2, part))
	if img.get_width() > wide:
		img.resize(wide, img.get_height() * wide / img.get_width(), Image.INTERPOLATE_LANCZOS)
	img.save_jpg(root.path_join(tag + title + ".jpg"), 0.88)


func _roll(title: String, count: int, gap: float, share := 1.0, wide := 1120) -> void:
	for i in count:
		await _wait(gap)
		await _shot("%s_%02d" % [title, i], share, wide)


func _every_kind() -> void:
	_hold_still(true)
	await _to_open()
	_pack(60)
	var crowd: Variant = get_tree().current_scene.get("crowd")
	await _gather(110, 2.0, 7.0)
	var at := 0
	for kind: StringName in (kinds if not kinds.is_empty() else Recipes.TEST_KINDS):
		# The crowd stands packed and strikes no blow: only the two telegraphs and the kind are printed.
		if crowd != null:
			crowd.set("_strike_gap", 99.0)
			var people: Array = crowd.people.slice(0, 110)
			for i in people.size():
				people[i].infection.renew(1.0)
				people[i].position = lead.global_position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * lerpf(2.2, 7.0, sqrt(i / 110.0))
		var p := Vector3(lead.global_position.x, 0.0, lead.global_position.z)
		var zones: Array[DangerZone] = []
		for side in [-1.0, 1.0]:
			var zone := DangerZone.new()
			vfx.add_child(zone)
			if side < 0.0:
				zone.set_circle(p + Vector3(-5.0, 0.0, 2.5), 1.6, 0.6)
			else:
				zone.set_arc(p + Vector3(4.5, 0.0, 1.0), Vector3(1, 0, 1), 3.0, deg_to_rad(50.0), 0.5, 0.6)
			zone.activate()
			zones.append(zone)
		vfx.call("_test_play", kind, p + Vector3(0.6, 0.0, 0.4), Vector3(1, 0, 0.3))
		for shot in 3:
			var wait := [0.05, 0.10, 0.12][shot] as float
			await get_tree().create_timer(wait, false).timeout
			for z in zones:
				z.danger_time_left = maxf(0.02, z.danger_time_left - wait)
			await _shot("%02d_%s_%d" % [at, kind, shot], 0.42, 680)
		for z in zones:
			z.retire()
		at += 1
		await get_tree().create_timer(0.35, false).timeout


# ------------------------------------------------------------------------ scenes
func _kill_near(reach: float, most: int) -> void:
	var n := 0
	for p: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		if n >= most or p.global_position.distance_to(lead.global_position) > reach:
			continue
		var inf := p.get_node_or_null("Infection")
		if inf != null and not inf.is_dead() and not p.is_in_group("exterminator"):
			inf.call("bite", 999.0, 0.0)
			n += 1


## Held, the Lead Rat gets no input (a probe may still take Perks).
func _hold_still(still: bool) -> void:
	held = still


func _process(_delta: float) -> void:
	if gorging >= 0.0:
		get_tree().get_first_node_in_group("colony").set("gorge_intensity", gorging)
	for node in get_tree().current_scene.get_children():
		if node.get_script() != null and str(node.get_script().resource_path).ends_with("endless/probe.gd"):
			node.set_process(not held or get_tree().paused)
	if held:
		for action in ["move_left", "move_right", "move_up", "move_down", "surge"]:
			if Input.is_action_pressed(action):
				Input.action_release(action)


func _crowd(kind := "market", size := 90) -> void:
	var crowd: Variant = get_tree().current_scene.get("crowd")
	if crowd != null:
		crowd.send(kind, size)


func _pack(n: int) -> void:
	var colony := get_tree().get_first_node_in_group("colony")
	for i in n:
		colony.call("spawn_adult_at", lead.global_position)


func _feast() -> void:
	_hold_still(true)
	await _to_open()
	_pack(50)
	var people: Array = await _gather(26, 0.8, 7.0)
	if people.is_empty():
		_kill_near(13.0, 10)
	_slay(people)
	await _wait(0.9)
	var best: Node3D
	for c: Node3D in get_tree().get_nodes_in_group("corpses"):
		if best == null or _room(c) > _room(best):
			best = c
	if best != null:
		lead.global_position = Vector3(best.global_position.x + 0.5, 0.0, best.global_position.z)
	var colony := get_tree().get_first_node_in_group("colony")
	for i in 30:
		await _roll("feast%02d" % i, 1, 0.1)
		print("feast %d gorge %.2f view %.1f bodies %d feeders %d states %s feast %s learnt %s surge %s" % [i, float(colony.get("gorge_intensity")), get_viewport().get_camera_3d().size,
			get_tree().get_nodes_in_group("corpses").size(), int(colony.sim.active_feeders()), _states(colony), colony.is_feasting(), colony.colony_feed, colony.surging])
	for c in get_tree().get_nodes_in_group("corpses"):
		c.remove_from_group("corpses")
	await _roll("feast_out", 6, 0.09)
	_hold_still(false)


func _states(colony: Node) -> Dictionary:
	var out := {}
	for id in colony.sim.rat_ids():
		var s: int = colony.sim.rat_state(id)
		out[s] = int(out.get(s, 0)) + 1
	return out


func _room(c: Node3D) -> float:
	var room := 8.0
	for h: Node3D in get_tree().get_nodes_in_group("houses"):
		room = minf(room, h.global_position.distance_to(c.global_position))
	return room - 0.2 * c.global_position.distance_to(lead.global_position)


func _hit() -> void:
	_hold_still(true)
	lead.set("god_mode", false)
	lead.set("max_health", 9.0)
	lead.set("health", 9.0)
	await _wait(0.2)
	lead.call("hit", 1.0)
	await _roll("hit", 8, 0.04, 0.6)
	lead.set("god_mode", true)
	_hold_still(false)


func _gnaw() -> void:
	_hold_still(true)
	await _to_open()
	await _gather(46, 1.2, 6.0)
	for i in 24:
		await _wait(0.07)
		await _shot("gnaw_%02d" % i, 0.45, 760)
	_hold_still(false)


func _go_to(at: Vector3) -> void:
	lead.global_position = at
	var cam := get_viewport().get_camera_3d()
	if cam.has_method("snap"):
		cam.call("snap")


func _canal() -> void:
	_hold_still(true)
	for water in get_tree().current_scene.find_children("Water_Quay*", "MeshInstance3D", true, false):
		_go_to((water as Node3D).global_position + Vector3(4.0, 0.0, 3.0))
		break
	await _wait(1.2)
	await _roll("canal", 8, 0.17)
	_hold_still(false)


func _well() -> void:
	_hold_still(true)
	for at in _of_kind("well") + _of_kind("ountain"):
		_go_to(at + Vector3(0.0, 0.0, 2.2))
		break
	await _wait(1.0)
	await _roll("well", 4, 0.25, 0.5)
	_hold_still(false)


func _trees() -> void:
	_hold_still(true)
	for at in _of_kind("tree"):
		_go_to(at + Vector3(0.0, 0.0, 3.0))
		break
	await _wait(1.0)
	await _roll("trees", 12, 0.25, 0.5)
	_hold_still(false)


func _of_kind(word: String) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for node in get_tree().current_scene.find_children("*%s*" % word, "Node3D", true, false):
		out.append((node as Node3D).global_position)
	return out


func _fall() -> void:
	_hold_still(true)
	await _to_open()
	_pack(40)
	for wave in 3:
		_slay(await _gather(40, 2.0, 8.0))
		for i in 3:
			await _wait(0.25)
			await _shot("fall_%d_%d" % [wave, i], 0.7)
	for i in 12:
		await _wait(2.5)
		await _shot("lie_%02d" % i, 0.7)
	_hold_still(false)


func _arrival() -> void:
	var scene := get_tree().current_scene
	scene.get("_spawner").call("spawn_exterminator") if scene.get("_spawner").has_method("spawn_exterminator") else null
	await _roll("arrival", 16, 0.08)


func _plate(kind: String, args: Array, count: int, gap: float) -> void:
	var plates: Variant = get_tree().current_scene.get("plates")
	if plates != null:
		plates.callv(kind, args)
	await _roll(kind, count, gap)
	await _wait(1.0)


func _landmark() -> void:
	await _plate("landmark", ["granary"], 14, 0.08)


func _boss() -> void:
	await _plate("exterminator", ["catcher", "The Rat Catcher"], 18, 0.1)


func _tiers() -> void:
	for tier in [4, 6, 8, 10]:
		await _plate("chain", [tier], 10, 0.08)


func _death() -> void:
	through_pause = true
	# The probe leaves at a death.
	for node in get_tree().current_scene.get_children():
		if node.get_script() != null and str(node.get_script().resource_path).ends_with("probe.gd"):
			node.queue_free()
	lead.set("god_mode", false)
	lead.set("health", 0.1)
	lead.call("hit", 5.0)
	await _roll("death", 26, 0.1)


## How much of the screen the Colony's own effects print solid red or black:
## every COVER_GAP s the street is held and shot with and without them (and once
## more without, for the noise). Keeps the fullest pictures.
func _cover() -> void:
	through_pause = true
	var all: Array[float] = []
	var noise := 0.0
	for i in 40:
		await get_tree().create_timer(COVER_GAP, false).timeout
		while get_tree().paused:
			await get_tree().process_frame
		get_tree().paused = true
		var with := await _small()
		_hide_effects(true)
		var without := await _small()
		var again := await _small()
		_hide_effects(false)
		get_tree().paused = false
		var share := _solid(with, without)
		noise = maxf(noise, _solid(without, again))
		print("COVER %02d %.1f" % [i, share * 100.0])
		with.save_jpg(root.path_join("cover_%02d_%04.1f.jpg" % [i, share * 100.0]), 0.88)
		all.append(share)
	all.sort()
	var sum := 0.0
	for share in all:
		sum += share
	print("COVER mean %.1f median %.1f p90 %.1f most %.1f noise %.2f (percent of the screen)" % [sum / all.size() * 100.0,
			all[all.size() / 2] * 100.0, all[int(all.size() * 0.9)] * 100.0, all[-1] * 100.0, noise * 100.0])


func _small() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.resize(960, 960 * img.get_height() / img.get_width(), Image.INTERPOLATE_NEAREST)
	img.convert(Image.FORMAT_RGB8)
	return img


func _hide_effects(hidden: bool) -> void:
	for node in vfx.get_children():
		if node is MultiMeshInstance3D and node.name != &"Areas_Telegraphs":
			node.visible = not hidden


## The share of pixels that are red or black in `with` and something else in `without`.
func _solid(with: Image, without: Image) -> float:
	var a := with.get_data()
	var b := without.get_data()
	var n := 0
	for i in range(0, a.size(), 3):
		if absi(a[i] - b[i]) + absi(a[i + 1] - b[i + 1]) + absi(a[i + 2] - b[i + 2]) > 90 and a[i + 1] < 75 and a[i + 2] < 75:
			n += 1
	return n / (a.size() / 3.0)


## Everything heavy the enemy does, into the thick of the Colony.
func _blows() -> void:
	_hold_still(true)
	lead.set("god_mode", true)
	await _to_open()
	_pack(420)
	await _wait(2.5)
	var crowd: Variant = get_tree().current_scene.get("crowd")
	var colony := get_tree().get_first_node_in_group("colony")
	var Impact := preload("res://scripts/game/impact.gd")
	for shot: String in ["boulder", "barrel", "hive"]:
		await _gather(40, 5.0, 10.0)
		await _to_open()
		crowd.set("_strike_gap", 99.0)
		var to := Vector3.ZERO
		var room := -1.0
		for k in 8:
			var spot := Vector3(lead.global_position.x, 0.0, lead.global_position.z) + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 8.0) * 3.6
			var free := 99.0
			for h: Node3D in get_tree().get_nodes_in_group("houses"):
				free = minf(free, h.global_position.distance_to(spot))
			if free > room:
				room = free
				to = spot
		var zone: DangerZone = crowd.siege._zone(crowd.siege.SHOTS[shot][0])
		zone.set_circle(to, crowd.siege.SHOTS[shot][0], crowd.siege.FLIGHT)
		zone.position = to
		zone.activate()
		crowd.siege._flights.append({"shot": shot, "from": to + Vector3(-24, 9, -8), "to": to, "t": 0.0, "zone": zone, "spin": 3.0, "yaw": 1.0})
		print("BLOW ", shot, " colony ", colony.sim.rat_count())
		await _wait(float(crowd.siege.FLIGHT) - 0.45)
		await _roll("blow_" + shot, 22, 0.06, 0.62, 960)
		print("BLOW ", shot, " left ", colony.sim.rat_count())
		await _wait(1.5)
		_pack(60)
	for k in 5:
		var at := Vector3(lead.global_position.x - 4.0 + 2.6 * k, 0.0, lead.global_position.z + (1.4 if k % 2 else -0.4))
		var zone: DangerZone = crowd.new_zone(1.35)
		zone.set_circle(at, 1.35, 0.7)
		zone.position = at
		zone.activate()
		var from := []
		for i in 6:
			from.append(at + Vector3(-16, 3, -9 + i))
		crowd.volleys._patches.append({"zone": zone, "left": 0.7, "warn": 1.15, "at": at, "company": null, "rank": 0, "first": k, "from": from, "loosed": true, "seed": 91 * k + 7})
	await _roll("blow_volley", 14, 0.12, 0.62, 960)
	print("BLOW volley left ", colony.sim.rat_count())
	for k in 3:
		Impact.boom(colony, lead.global_position + Vector3(2.4 - 2.4 * k, 0, 1.4), 1.15, 2.3, 3.2, 0.0)
		await _roll("blow_strike%d" % k, 6, 0.06, 0.5, 960)
	print("BLOW strikes left ", colony.sim.rat_count())
	Impact.sweep(colony, lead.global_position + Vector3(-3.0, 0, 0), 3.0, 4.2, 5.0, 0.0, Vector3.RIGHT, deg_to_rad(60.0))
	await _roll("blow_sweep", 8, 0.06, 0.5, 960)
	Impact.boom(colony, lead.global_position + Vector3(2.0, 0, 1.0), 8.0, 13.0, 12.0, 0.0)
	await _roll("blow_tower", 14, 0.07, 1.0, 1280)
	print("BLOW tower left ", colony.sim.rat_count())
	await _roll("blow_after", 2, 1.0, 1.0, 1280)
	_hold_still(false)


## What the player called down himself and must keep off.
func _ours() -> void:
	_hold_still(true)
	lead.set("god_mode", true)
	await _to_open()
	_pack(160)
	await _gather(60, 4.0, 10.0)
	var calls: RefCounted = get_tree().current_scene.effects.arms.calamities
	for key: String in ["star", "hunt"]:
		calls.gain(key)
		calls.parts[key].call("_call")
		await _roll("ours_" + key, 8, 0.3, 0.8)
	_hold_still(false)


## One street in every pigment, changed while it runs.
func _inks() -> void:
	_hold_still(true)
	lead.set("god_mode", true)
	await _to_open()
	_pack(120)
	var scene: Node = get_tree().current_scene
	scene._spawner.spawn_exterminator()
	var crowd: Variant = scene.get("crowd")
	for k in 3:
		crowd.volleys.archers.muster()
	crowd.siege.muster()
	crowd.send("mob", 40)
	crowd.send("guards", 24)
	await _wait(0.9)
	await _shot("ink_plate", 1.0, 1600)
	await _wait(8.0)
	var settings := get_node("/root/Settings")
	for key: String in preload("res://scripts/style/enemy_ink.gd").INKS:
		settings.call("set_value", "enemy_ink", key)
		for boss: Node3D in get_tree().get_nodes_in_group("exterminator"):
			boss.global_position = lead.global_position + Vector3(4.6, 0, -2.0)
			if boss.has_method("begin_cage_slam"):
				boss.call("begin_cage_slam")
		for c: RefCounted in crowd.volleys.archers.companies:
			c.anchor = lead.global_position + Vector3(-9.0, 0, -5.0)
			for i in c.members.size():
				c.members[i].position = c.anchor + Vector3((i % 4) * 1.2, 0, 1.4 * (i / 4))
			break
		for e: RefCounted in crowd.siege.engines:
			e.at = lead.global_position + Vector3(8.0, 0, -8.0)
		for k in 3:
			var at := Vector3(lead.global_position.x - 5.0 + 3.2 * k, 0.0, lead.global_position.z + 4.0 - k)
			var zone: DangerZone = crowd.new_zone(1.35)
			zone.set_circle(at, 1.35, 1.4)
			zone.position = at
			zone.activate()
			var from := []
			for i in 6:
				from.append(at + Vector3(-14, 4, -9 + i))
			crowd.volleys._patches.append({"zone": zone, "left": 0.5 + 0.3 * k, "warn": 1.4, "at": at, "company": null, "rank": 0, "first": k, "from": from, "loosed": true, "seed": 91 * k + 7})
		await _wait(0.42)
		await _shot("ink_%s" % key, 1.0, 1920)
		await _wait(2.4)
	settings.call("set_value", "enemy_ink", "verdigris")
	var sheet := CanvasLayer.new()
	sheet.layer = 120
	get_tree().root.add_child(sheet)
	var panel: Node = (load("res://scenes/ui/settings_panel.tscn") as PackedScene).instantiate()
	sheet.add_child(panel)
	for k in 2:
		await _wait(0.4)
		await _shot("ink_settings_%d" % k)
		(panel._inks["smalt"] as Button).grab_focus()
		(panel._inks["smalt"] as Button).pressed.emit()
	sheet.queue_free()
	settings.call("set_value", "enemy_ink", "verdigris")
	_hold_still(false)


## The Plague Doctor's burning flask, beside the Lead Rat.
func _fire() -> void:
	_hold_still(true)
	await _to_open()
	for k in 3:
		var patch := WeaponComponent.FirePatch.new()
		patch.setup(null, 2.1, 4.0, 9.0)
		get_tree().current_scene.add_child(patch)
		patch.global_position = Vector3(lead.global_position.x - 5.0 + 5.0 * k, 0.0, lead.global_position.z + 3.0)
	await _roll("fire", 6, 0.5, 0.5, 960)
	_hold_still(false)

## The gorging mouth coming in, at its height, biting and leaving, and the blood under
## it close to.
func _mouth() -> void:
	_hold_still(true)
	await _to_open()
	_pack(50)
	var people: Array = await _gather(40, 0.8, 8.0)
	get_tree().current_scene.get("crowd").set("_strike_gap", 99.0)
	_slay(people.slice(0, 20))
	var colony := get_tree().get_first_node_in_group("colony")
	for i in 24:
		gorging = minf(1.0, 0.3 + i * 0.07) if i < 20 else 0.0
		var mouth: Variant = colony.get("_mouth")
		if mouth != null and i in [10, 14]:
			mouth.call("bite")
		await _wait(0.085)
		if i in [2, 5, 9, 10, 11, 12, 13, 14, 16, 18, 20, 21, 22]:
			await _shot("mouth_%02d" % i, 1.0, 9999)
		if i % 4 == 1:
			vfx.call("_test_play", &"gore", lead.global_position + Vector3(-2.6, 0.0, 1.4), Vector3(-1, 0, 0.3))
			vfx.call("_test_play", &"gnawed", lead.global_position + Vector3(2.6, 0.0, 1.2), Vector3(1, 0, 0.3))
			vfx.call("_test_play", &"bitten", lead.global_position + Vector3(0.4, 0.0, 2.4), Vector3(1, 0, 0.3))
	gorging = -1.0
	_hold_still(false)


## From here on the page is 1080p; what is shot is called p_...
func _page1080() -> void:
	get_window().size = Vector2i(1920, 1080)
	tag = "p_"
	await _wait(1.0)


## The blood of eating on a bare street: a bite, a body gnawed to its end, teeth, pools.
func _blood() -> void:
	_hold_still(true)
	await _to_open()
	_slay(await _gather(9, 3.0, 5.0))
	get_tree().current_scene.get("crowd").set("_strike_gap", 99.0)
	await _wait(1.6)
	# Slow, or the shots would miss drawings.
	Engine.time_scale = 0.12
	for i in 14:
		if i % 7 == 0:
			var p := lead.global_position
			vfx.call("_test_play", &"gore", p + Vector3(-1.8, 0.0, 0.6), Vector3(-1, 0, 0.3))
			vfx.call("_test_play", &"gnawed", p + Vector3(1.8, 0.0, 0.4), Vector3(1, 0, 0.3))
			vfx.call("_test_play", &"bitten", p + Vector3(0.2, 0.0, 1.9), Vector3(1, 0, 0.3))
			vfx.call("_test_play", &"gore", p + Vector3(0.0, 0.0, -1.9), Vector3(1, 0, -0.6))
		await _wait(0.055)
		await _shot("blood_%02d" % i, 0.40, 9999)
	Engine.time_scale = 1.0
	_hold_still(false)

## `share` x `share` of the screen's upper left.
func _corner_shot(title: String, share: Vector2) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img = img.get_region(Rect2i(Vector2i.ZERO, Vector2i(img.get_height() * share)))
	img.save_png(root.path_join(tag + title + ".png"))


## A thronged street, an Exterminator in it.
func _street(n := 110) -> void:
	_hold_still(true)
	await _to_open()
	_pack(60)
	var scene := get_tree().current_scene
	if scene.get("_spawner").has_method("spawn_exterminator"):
		scene.get("_spawner").call("spawn_exterminator")
	await _wait(7.0)
	await _gather(n, 2.0, 9.0)
	scene.get("crowd").set("_strike_gap", 99.0)


func _points(now: float, most: float) -> void:
	lead.set("max_health", most)
	lead.set("health", now)


## The Lead Rat's health mark: in the street, and its states close to.
func _health() -> void:
	if tag == "":
		await _street()
	else:
		_hold_still(true)
		await _gather(110, 2.0, 9.0)
	var marks: Variant = lead.get_tree().root.find_children("Marks", "HudMarks", true, false)[0]
	var share := Vector2(0.42, 0.30)
	for kind: String in ["jaw"]:
		_points(6.0, 8.0)
		await _wait(2.5)
		if tag == "calm_":
			marks.struck(Vector2(1.0, -0.5))
			_points(3.0, 8.0)
			await _wait(0.06)
			await _corner_shot("%s_struck" % kind, share)
			await _wait(1.2)
			await _corner_shot("%s_held" % kind, share)
			continue
		await _shot("%s_street" % kind, 1.0, 9999)
		for state: Array in [[8, 8], [5, 8], [1, 8], [1, 1], [4, 4], [9, 16], [31, 42]]:
			for i in 14:
				_points(state[0], state[1])
				await _wait(0.2)
			await _corner_shot("%s_%02d_of_%02d" % [kind, state[0], state[1]], share)
		_points(6.0, 8.0)
		await _wait(2.8)
		marks.struck(Vector2(1.0, -0.5))
		_points(5.0, 8.0)
		for i in 9:
			_points(5.0, 8.0)
			await _corner_shot("%s_struck_%d" % [kind, i], share)
			await _wait(0.07)
		await _wait(1.0)
		_points(7.0, 8.0)
		for i in 9:
			await _corner_shot("%s_heal_%d" % [kind, i], share)
			await _wait(0.09)
		await _wait(1.0)
		marks.mark.snapped()
		for i in 5:
			await _corner_shot("%s_snap_%d" % [kind, i], share)
			await _wait(0.07)
		marks.struck(Vector2(-1.0, 0.4))
		_points(1.0, 8.0)
		for i in 5:
			await _corner_shot("%s_last_%d" % [kind, i], share)
			await _wait(0.12)
	_hold_still(false)

## The wound: from the right, from the upper left, from nowhere, and each pose.
func _wound() -> void:
	await _street()
	var marks: Variant = lead.get_tree().root.find_children("Marks", "HudMarks", true, false)[0]
	var from := {"right": Vector2(1, 0.2), "upper_left": Vector2(-0.8, -1.0), "below": Vector2(0.2, 1.0), "nowhere": Vector2.ZERO}
	for way: String in from:
		_points(6.0, 8.0)
		await _wait(1.2)
		marks.struck(from[way])
		_points(5.0, 8.0)
		for i in (6 if way == "right" else 2):
			await _wait(0.03 if i == 0 else 0.075)
			await _shot("wound_%s_%d" % [way, i], 1.0, 1720)
	_hold_still(false)


## From here on motion and effects are reduced; what is shot is called calm_...
func _calm() -> void:
	Settings.reduce_motion = true
	Settings.effects_level = 0
	tag = "calm_"
	await _wait(0.2)


## The Executioner's marks on bare ground: the leap's crater and the axe's
## gouge, from the blow until they have settled (8 shots over 13 s).
func _marks() -> void:
	_hold_still(true)
	await _to_open()
	var c := Vector3(lead.global_position.x, 0.0, lead.global_position.z)
	vfx.call("burst", &"great_crater", c + Vector3(-4.5, 0.0, 1.0), Vector3.ZERO, 1.64, 0.0)
	vfx.call("burst", &"axe_scar", c + Vector3(2.0, 0.0, -2.5), Vector3(0.0, 0.0, 1.0), 1.0, 0.0)
	# The dust a heavy landing and a stamp throw (Impact.land, _dust_ring).
	vfx.call("burst", &"giant_land", c + Vector3(5.5, 0.0, 3.0), Vector3(0.0, 0.0, 1.0), 1.76, 0.0)
	vfx.call("burst", &"stomp", c + Vector3(-0.5, 0.0, 4.5), Vector3.ZERO, 1.4, 0.0)
	var at := 0.0
	for when in [0.05, 0.25, 0.6, 1.2, 2.2, 3.5, 7.0, 13.0]:
		await _wait(when - at)
		at = when
		await _shot("marks_%05.2f" % when, 0.8, 1280)
