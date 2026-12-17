## Dev only (--town-probe): counts people who want to move and have not for 3 s,
## and people who appear inside the view. Prints TOWN_STUCK every half minute.
extends Node

const STEP := 0.5
const WINDOW := 6               # samples: 3 s
const MOVED := 0.6

var scene: Node
var _left := STEP
var _track := {}                # id -> [positions, stuck]
var _samples := 0
var _people := 0
var _stuck_sum := 0
var _stuck_max := 0
var _episodes := {}
var _on_screen := 0
var _print_at := 20.0
var _popped := 0
var _seen := {}
var _pops := {}


var _streets_popped := 0
var _streets := 0


var _shots: Array = []
var _tag := "t"
var _boss_at: Array = []
var _sends: Array = []          # [second, kind, size]


## Pictures at --town-shots=<s,s> or --town-burst=<from,count,step>; an
## Exterminator at --town-boss=<s,s>; a Band with --town-send=<kind:size@s>.
func _arguments() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--town-shots="):
			_shots.append_array(Array(arg.trim_prefix("--town-shots=").split_floats(",")))
		elif arg.begins_with("--town-burst="):
			var b := arg.trim_prefix("--town-burst=").split_floats(",")
			for k in int(b[1]):
				_shots.append(b[0] + k * b[2])
		elif arg.begins_with("--town-doors="):
			_doors_left = int(arg.trim_prefix("--town-doors="))
		elif arg.begins_with("--town-tag="):
			_tag = arg.trim_prefix("--town-tag=")
		elif arg.begins_with("--town-boss="):
			_boss_at = Array(arg.trim_prefix("--town-boss=").split_floats(","))
		elif arg.begins_with("--town-send="):
			var bits := arg.trim_prefix("--town-send=").split("@")
			_sends.append([float(bits[1]), bits[0].get_slice(":", 0), int(bits[0].get_slice(":", 1))])
	_shots.sort()
	scene._spawner.exterminator_arrived.connect(func(boss: Node3D) -> void:
		if "--town-nocap" in OS.get_cmdline_user_args():
			boss.get_node("Infection").gain_cap = 0.0
		var from: float = scene.director.elapsed
		boss.beaten.connect(func() -> void:
			print("TOWN_BOSS ", boss.name, " beaten after ", snappedf(scene.director.elapsed - from, 0.1), " s of which fought ", snappedf(scene.director.elapsed - float(boss.get_meta("bitten", from)), 0.1), " hunt ", scene.hunts, " colony ", scene._colony.adult_count + scene._colony.pup_count))
		boss.get_node("Infection").warded.connect(func(_phase: int) -> void:
			for k in 4:
				_shots.append(scene.director.elapsed + 0.3 + k * 0.7)
			_shots.sort())
		boss.get_node("Infection").bitten.connect(func(_c: float) -> void:
			if not boss.has_meta("bitten"):
				boss.set_meta("bitten", scene.director.elapsed)))


func _stage() -> void:
	var now: float = scene.director.elapsed
	while _boss_at.size() and now >= _boss_at[0]:
		_boss_at.pop_front()
		scene._spawner.spawn_exterminator()
	for send: Array in _sends.duplicate():
		if now >= send[0] and _bring(send[1], send[2]):
			_sends.erase(send)
	for arg in OS.get_cmdline_user_args():
		# --town-stone=<s>[:<view>]: a siege stone comes down 7 m up the page from the Lead Rat
		# at that second, the view held at <view> metres; to see its crater.
		if arg.begins_with("--town-stone="):
			var bits := arg.trim_prefix("--town-stone=").split(":")
			if bits.size() > 1:
				scene._camera.least_view = float(bits[1])
				scene._camera._steady = float(bits[1])
			scene._rat.bot_mode = false
			if now >= float(bits[0]) and not has_meta(&"stone"):
				set_meta(&"stone", true)
				scene.crowd.siege._land({"shot": "boulder", "to": scene._rat.position + Vector3(0, 0, -7.0), "yaw": 0.0, "zone": null})
	_watch_doors()
	if "--town-fight" in OS.get_cmdline_user_args():
		var bosses := get_tree().get_nodes_in_group("exterminator")
		bosses.reverse()
		for boss: Node3D in bosses:
			if boss.get("is_beaten") != true:
				var off: Vector3 = scene._rat.position - boss.position
				off.y = 0.0
				scene._rat.bot_mode = false
				scene._rat.position = scene._rat.position.lerp(boss.position + off.normalized() * 3.4, 0.08)
				break
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--town-watch="):
			_watch(arg.trim_prefix("--town-watch="))
	_watch_cats(now)
	if _shots.size() and now >= _shots[0]:
		var at: float = _shots.pop_front()
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute("res://builds/shots")
		get_viewport().get_texture().get_image().save_jpg("res://builds/shots/%s_%06.2f.jpg" % [_tag, at], 0.9)


## --town-watch=street|roof|engine: the Lead Rat stands a little way off from it.
func _watch(what: String) -> void:
	var spot := Vector3.INF
	if what == "engine":
		for e: RefCounted in scene.crowd.siege.engines:
			spot = e.at + Vector3(13.0 * (-1.0 if e.flip else 1.0), 0, 3.0)
			break
	else:
		for c: RefCounted in scene.crowd.volleys.archers.companies:
			if (c.house != null) == (what == "roof") and c.phase != 2 and c.members.size() > 2 and (c.house != null or c.anchor.distance_to(scene._rat.position) < 34.0):
				spot = c.anchor + c.front * 8.0
				break
	if spot.is_finite():
		scene._rat.bot_mode = false
		scene._rat.position = scene._rat.position.lerp(Vector3(spot.x, scene._rat.position.y, spot.z), 0.05)


## --town-siege: what every company and engine is at, every two seconds.
func _siege() -> void:
	var v: Node3D = scene.crowd.volleys
	var out := []
	for c: RefCounted in v.archers.companies:
		out.append("%s%s %dm %d men behind %.1f clock %.1f" % ["COME SET BROKEN".split(" ")[c.phase], " roof" if c.house else "", int(c.anchor.distance_to(scene._rat.position)), c.members.size(), v.archers._behind(c), c.clock])
	for e: RefCounted in scene.crowd.siege.engines:
		out.append("engine %s %dm %d men wound %.1f loaded %.1f gnawed %d" % ["ROLL SET DOWN".split(" ")[e.phase], int(e.at.distance_to(scene._rat.position)), e.members.size(), e.wound, e.loaded, int(e.gnawed)])
	print("TOWN_SIEGE %.0f rats %d fired %d landed %d stopped %d mustered %d broken %d | thrown %d landed %d own %d houses %d wrecked %d | " % [scene.director.elapsed, scene._colony.adult_count, v.fired, v.landed, v.stopped, v.archers.mustered, v.archers.broken,
			scene.crowd.siege.thrown, scene.crowd.siege.landed, scene.crowd.siege.own, scene.crowd.siege.houses, scene.crowd.siege.wrecked], " ; ".join(out))


func _bring(kind: String, size: int) -> bool:
	match kind:
		"archers":
			return scene.crowd.volleys.archers.muster()
		"roof":
			return scene.crowd.volleys.archers.muster_roof()
		"trebuchet":
			return scene.crowd.siege.muster()
	return scene.crowd.send(kind, size)


var _cats_left := -1            # --town-cats=<n>: pictures while a cat hunts on the page
var _cat_drawing := -1


func _watch_cats(now: float) -> void:
	if _cats_left < 0:
		_cats_left = 0
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--town-cats="):
				_cats_left = int(arg.trim_prefix("--town-cats="))
	var prey: Node = scene.get("prey")
	if _cats_left <= 0 or prey == null:
		return
	var drawing := floori(now * 6.0)
	if drawing == _cat_drawing:
		return
	var rect := view().grow(-2.0)
	for c: Node3D in prey.creatures:
		# Stalking, crouched, in the air, or struck.
		if c.kind == "cat" and (c.state in [2, 5, 6] or c.hurt > 0.0) and rect.has_point(Vector2(c.position.x, c.position.z)):
			_cat_drawing = drawing
			_cats_left -= 1
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute("res://builds/shots")
			get_viewport().get_texture().get_image().save_jpg("res://builds/shots/%s_cat_%06.2f.jpg" % [_tag, now], 0.9)
			return


var _doors_left := 0            # --town-doors=<n>: pictures of people in doorways
var _door_shots := 0
var _door_gap := 0.0
var _door_spot := Vector3.INF
var _door_seq := 0


func _watch_doors() -> void:
	if _doors_left <= 0:
		return
	_door_gap -= get_physics_process_delta_time()
	if _door_seq <= 0:
		_door_spot = Vector3.INF
		var rect := view().grow(-4.0)
		for p: Node3D in get_tree().get_nodes_in_group("townsfolk"):
			var crossing: bool = p is Townsperson and p._door_left > 0.0 or p.is_in_group("crowd") and p.state == 12
			if crossing and rect.has_point(Vector2(p.global_position.x, p.global_position.z)) and not _seen_doors.has(p.get_instance_id()):
				var house: House = p.current_house if p is Townsperson else p.door
				if house == null or house.door_normal.z < 0.5:
					continue
				_seen_doors[p.get_instance_id()] = true
				_door_spot = p.global_position
				_door_seq = 12
				_doors_left -= 1
				break
		return
	if _door_gap > 0.0:
		return
	_door_gap = 0.12
	_door_seq -= 1
	_door_shots += 1
	var n := _door_shots
	await RenderingServer.frame_post_draw
	var c := get_viewport().get_camera_3d().unproject_position(_door_spot + Vector3.UP)
	var img := get_viewport().get_texture().get_image()
	c *= img.get_size().x / get_viewport().get_visible_rect().size.x
	var cut := Rect2i(int(c.x) - 160, int(c.y) - 120, 320, 240).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if cut.has_area():
		img.get_region(cut).save_png("res://builds/shots/door_%03d.png" % n)


var _seen_doors := {}


func setup(owner_scene: Node) -> void:
	scene = owner_scene
	_arguments.call_deferred()
	scene.chunk_loaded.connect(func(_at: Vector2i, chunk: Node3D) -> void:
		if scene.director and scene.director.elapsed > 0.5:
			_streets += 1
			if view().intersects(chunk.bounds):
				_streets_popped += 1)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--town-rats="):
			for i in int(arg.trim_prefix("--town-rats=")):
				scene._colony.spawn_adult_at.call_deferred(scene._rat.position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))


static func wants(p: Node3D) -> bool:
	if p.is_in_group("crowd"):
		return p.velocity.length_squared() > 0.16
	if p is Townsperson:
		var t := p as Townsperson
		if t._dead or t.is_indoors:
			return false
		return t._going != null or t._mode == Townsperson.Mode.FLEE or (t._mode == Townsperson.Mode.WANDER and t._idle_left <= 0.0)
	return false


func label(p: Node3D) -> String:
	if p.is_in_group("crowd"):
		return "%s/%d" % [p.band.kind, p.state]
	if p is Townsperson:
		return "person/%s" % ("door" if p._going != null else Townsperson.Mode.keys()[p._mode])
	return str(p.name)


func view() -> Rect2:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return Rect2()
	var h := cam.size / sin(deg_to_rad(65.0))
	var w := cam.size * 16.0 / 9.0
	var c: Vector3 = cam.get("_focus")
	return Rect2(c.x - w * 0.5, c.z - h * 0.5, w, h)


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	_stage()
	_left -= delta
	var seen_now := {}
	var rect := view()
	for p: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		var id := p.get_instance_id()
		seen_now[id] = true
		if not _seen.has(id) and scene.director.elapsed > 2.0 and rect.has_point(Vector2(p.global_position.x, p.global_position.z)):
			if p is Townsperson and p.get("_door_left") is float and p._door_left > 0.0:
				continue        # stepping out of a door
			if p.is_in_group("crowd") and p.get("door") != null:
				continue
			_popped += 1
			print("TOWN_POP ", label(p), " at ", p.global_position, " t ", scene.director.elapsed, " view ", rect)
			var l := label(p)
			_pops[l] = int(_pops.get(l, 0)) + 1
	_seen = seen_now
	if _left > 0.0:
		return
	_left += STEP
	if "--town-siege" in OS.get_cmdline_user_args() and int(scene.director.elapsed * 2.0) % 4 == 0:
		_siege()
	var now := {}
	var stuck := 0
	for p: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		var id := p.get_instance_id()
		_people += 1
		if p.process_mode == PROCESS_MODE_DISABLED or not wants(p):
			continue
		var was: Array = _track.get(id, [[], false])
		var path: Array = was[0]
		path.append(p.global_position)
		if path.size() > WINDOW + 1:
			path.pop_front()
		var is_stuck: bool = path.size() > WINDOW and (path[0] as Vector3).distance_to(path[-1]) < MOVED
		if is_stuck:
			stuck += 1
			if rect.has_point(Vector2(p.global_position.x, p.global_position.z)):
				_on_screen += 1
			if not was[1]:
				_episodes[label(p)] = int(_episodes.get(label(p), 0)) + 1
		now[id] = [path, is_stuck]
	_track = now
	_samples += 1
	_stuck_sum += stuck
	_stuck_max = maxi(_stuck_max, stuck)
	if scene.director.elapsed >= _print_at or scene.director.elapsed < 1.0 and _print_at < 0.0:
		_print_at = scene.director.elapsed + 10.0
		report()


func report() -> void:
	var out := {"t": roundi(scene.director.elapsed), "people_mean": snappedf(float(_people) / maxi(1, _samples), 0.1),
		"stuck_mean": snappedf(float(_stuck_sum) / maxi(1, _samples), 0.01), "stuck_max": _stuck_max,
		"stuck_share_pct": snappedf(100.0 * _stuck_sum / maxi(1, _people), 0.01),
		"stuck_samples_on_screen": _on_screen, "episodes": _episodes, "streets": _streets, "streets_popped": _streets_popped, "popped": _popped, "pops": _pops, "kills": scene.director.dead_count,
		"unstuck": scene.crowd.minds.unstuck, "sent_off": scene.crowd.minds.helped_off, "doors_in": scene.crowd.minds.doors.entered, "doors_out": scene.crowd.minds.doors.came_out, "barred": scene.crowd.minds.doors.barred,
		"swings": scene.crowd.swings, "touches": scene.crowd.touches, "blocked": scene.crowd.blocked, "broken": scene.crowd.broken_ranks, "hostiles": scene.crowd.hostiles}
	print("TOWN_STUCK ", JSON.stringify(out))
