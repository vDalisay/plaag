## Opt-in film of the Countryside's streets (--endless-probe --field-film
## --area=countryside): the wide views round the start, a swarm of 48 crossing
## a field and passing through a gate, a hedgerow up close at 13 m, the village
## green, the Field-Burner's fire line across stubble, the Countryside's
## townsfolk at work, and an Exterminators' Square. Where the streets have no
## field hooks yet (the town's stand-in) the swarm runs along the street, the
## fire line burns and the folk work there. --field-tour adds each street kind
## at 23 m. --field-perf instead holds 60 Adults at the game's own view and
## measures the frame (add --uncapped to lift vsync). Pictures go to PLAAG_TEST_ROOT as field_NN_<tag>.jpg; a
## headless run only reports what it found.
extends Node

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const SIZE := 28.0               # a street's side (chunk.gd SIZE)

var game: Node
var perf := false
var _started := false
var _view := 0.0                 # metres of street the page is high; 0: the game's own
var _mark := Node3D.new()        # where the camera looks
var _n := 0
var _notes := PackedStringArray()
var _hint: Control
var _path := PackedVector3Array()   # where the Lead Rat walks, one point after another
var _speed := 3.6


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	add_child(_mark)


func _process(delta: float) -> void:
	if game == null or game.director == null:
		return
	# Nothing may end the street or stop it with a page while the film runs.
	game._rat.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	var cam: Camera3D = game._camera
	if _view > 0.0:
		cam.swarm_view = false
		cam.max_swarm_zoom = 0.0
		cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
		cam._cur_distance = cam.distance
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	_step_path(delta)
	# Past the street's title plate.
	if _started or game.director.elapsed < 6.0:
		return
	_started = true
	if perf:
		_run_perf()
	else:
		_run()


## The Countryside's own streets stand (round.gd field_ground), not the town's stand-in.
func _hooks() -> bool:
	return game.has_method("fields") and bool(game.get("field_ground"))


func _has_arg(flag: String) -> bool:
	return OS.get_cmdline_user_args().has(flag) or OS.get_cmdline_args().has(flag)


func _run() -> void:
	var start: Vector3 = game._rat.global_position
	_notes.append("area=%s hooks=%s start=%s" % [str(game.get("area_id")), _hooks(), _v(start)])
	await _go(start)
	await _shot("wide55", start, 55.0)
	await _shot("wide34", start, 34.0)
	await _shot("street23", start, 23.5)
	if _hooks():
		_notes.append("fields=%d hedges=%d road=%d gates=%d" % [game.fields().size(), game.hedges().size(), game.road_points().size(), game.field_gates().size()])
		await _hedge(start)
		await _gate(start)
		await _green(start)
		if _has_arg("--field-tour"):
			await _tour(start)
	else:
		await _street_run(start)
	await _burner(start)
	await _work(start)
	await _square()
	print("FIELD_FILM shots=%d %s" % [_n, " ".join(_notes)])
	get_tree().quit(0)


## The hedgerow nearest the start, at 13 m.
func _hedge(from: Vector3) -> void:
	var best := {}
	var best_d := INF
	for h: Dictionary in game.hedges():
		if str(h["kind"]) != "hedge":
			continue
		var mid: Vector3 = (h["a"] + h["b"]) * 0.5
		var run: Vector3 = h["b"] - h["a"]
		if run.length() < 6.0 or absf(run.z) > absf(run.x):
			continue
		var d := from.distance_squared_to(mid)
		if d < best_d:
			best_d = d
			best = h
	if best.is_empty():
		_notes.append("hedge=none")
		return
	var mid: Vector3 = (best["a"] + best["b"]) * 0.5
	await _go(_open_near(mid + Vector3(0.0, 0.0, 2.5)))
	_notes.append("hedge=%s>%s" % [_v(best["a"]), _v(best["b"])])
	await _shot("hedge13", mid, 13.0)
	# A dry-stone wall and a hurdle line too, when one stands near.
	for kind: String in ["wall", "hurdle"]:
		var other := {}
		var od := INF
		for h: Dictionary in game.hedges():
			if str(h["kind"]) != kind:
				continue
			var d := from.distance_squared_to((h["a"] + h["b"]) * 0.5)
			if d < od:
				od = d
				other = h
		if other.is_empty() or od > 90.0 * 90.0:
			continue
		var at: Vector3 = (other["a"] + other["b"]) * 0.5
		await _go(_open_near(at + Vector3(0.0, 0.0, 2.5)))
		await _shot("%s13" % kind, at, 13.0)


## A swarm of 48 crosses a field and passes through a gate in its hedge.
func _gate(from: Vector3) -> void:
	var gate := {}
	var best_d := INF
	for g: Dictionary in game.field_gates():
		if not bool(g.get("gate", false)):
			continue
		var d := from.distance_squared_to(g["at"])
		if d < best_d:
			best_d = d
			gate = g
	if gate.is_empty():
		_notes.append("gate=none")
		return
	var at: Vector3 = gate["at"]
	var across: Vector3 = gate["across"]
	var side := Vector3(-across.z, 0.0, across.x)
	var stand := _open_near(at - across * 10.0 + side * 4.0)
	await _go(stand)
	_swarm(stand, 48)
	await _wait(2.5)
	_notes.append("swarm=%d gate=%s" % [int(game._colony.get("adult_count")), _v(at)])
	await _shot("swarm_field", (stand + at) * 0.5, 23.5)
	var walk := PackedVector3Array([stand, _open_near(at - across * 2.5), at, _open_near(at + across * 3.0), _open_near(at + across * 10.0 - side * 3.0)])
	_walk(walk, 3.0)
	await _wait(3.2)
	await _shot("swarm_gate", at, 23.5)
	await _wait(0.9)
	await _shot("swarm_gate13", at, 13.0)
	await _until_walked(10.0)
	await _wait(1.0)
	await _shot("swarm_through34", at + across * 4.0, 34.0)


## The village green nearest the start, at 23 m and 34 m.
func _green(from: Vector3) -> void:
	var cell: Variant = game.green_cell(from)
	if cell == null:
		_notes.append("green=none")
		return
	var c: Vector2i = cell
	var middle := Vector3(c.x * SIZE + SIZE * 0.5, 0.0, c.y * SIZE + SIZE * 0.5)
	_path = PackedVector3Array()
	await _go(middle)
	_notes.append("green=%s" % [c])
	await _shot("green23", middle, 23.5)
	await _shot("green34", middle, 34.0)
	await _shot("green55", middle, 55.0)


## Each kind of Countryside street near the start, at 23 m.
const TOUR := ["stubble", "ploughed", "sheepfold", "farmstead", "orchard", "mill", "shrine", "crossroads", "green", "field_rite"]


func _tour(from: Vector3) -> void:
	var seen := PackedStringArray()
	for street: String in TOUR:
		var cell := _cell_of_kind(from, street, 6)
		if cell == Vector2i.MAX:
			continue
		seen.append("%s@%s" % [street, cell])
		var facing := 1.0 if posmod(cell.y, 2) == 0 else -1.0
		var origin := Vector3(cell.x * SIZE, 0.0, cell.y * SIZE)
		_path = PackedVector3Array()
		await _go(origin + Vector3(0.0, 0.0, 2.0 * facing))
		await _shot("street_%s" % street, origin, 23.5)
	_notes.append("tour=%s" % ",".join(seen))


## Before the Countryside had ground of its own: a swarm of 48 runs 24 m along the street.
func _street_run(start: Vector3) -> void:
	await _go(start)
	_swarm(start, 48)
	await _wait(2.5)
	_notes.append("swarm=%d" % int(game._colony.get("adult_count")))
	await _shot("swarm_ready", start, 23.5)
	var a := _open_near(start)
	_walk(PackedVector3Array([a, _open_near(a + Vector3(12.0, 0.0, 0.0)), _open_near(a + Vector3(24.0, 0.0, 0.0))]), 3.4)
	await _wait(3.0)
	await _shot("swarm_street", game._rat.global_position - Vector3(3.0, 0.0, 0.0), 23.5)
	await _until_walked(10.0)
	await _wait(1.0)
	await _shot("swarm_street34", game._rat.global_position - Vector3(6.0, 0.0, 0.0), 34.0)


## The Field-Burner lays a fire line across the nearest stubble (or the street).
func _burner(from: Vector3) -> void:
	_path = PackedVector3Array()
	var at := from
	if _hooks():
		var best_d := INF
		for f: Dictionary in game.fields():
			if str(f["kind"]) != "stubble":
				continue
			var r: Rect2 = f["rect"]
			var c := Vector3(r.get_center().x, 0.0, r.get_center().y)
			var d := from.distance_squared_to(c)
			if d < best_d:
				best_d = d
				at = c
	at = _open_near(at)
	await _go(at)
	_swarm(at, 30)
	await _wait(1.5)
	var boss: Node3D = game.call_hunter("field_burner")
	if boss == null:
		_notes.append("burner=none")
		return
	boss.global_position = _open_near(at + Vector3(-7.0, 0.0, -2.0))
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	boss.set("wind_dir", Vector3(1.0, 0.0, 0.0))
	await _wait(0.25)
	boss.call("begin_fire_lines", at, true, false)
	await _wait(0.6)
	await _shot("burner_mark23", at, 23.5)
	var t0 := Time.get_ticks_msec()
	while int(boss.get("lines_lit")) < 1 and Time.get_ticks_msec() - t0 < 3000:
		await get_tree().process_frame
	await _wait(1.2)
	_notes.append("burner=%s lit=%d" % [_v(at), int(boss.get("lines_lit"))])
	await _shot("burner_fire13", at, 13.0)
	await _shot("burner_fire23", at, 23.5)
	await _shot("burner_fire34", at, 34.0)
	if boss.is_in_group("exterminator"):
		boss.remove_from_group("exterminator")
	boss.queue_free()
	await _wait(0.3)


## The Countryside's townsfolk at work on the ground: peasants, reapers and shepherds.
func _work(start: Vector3) -> void:
	_path = PackedVector3Array()
	var stand := _open_near(start + Vector3(14.0, 0.0, 0.0))
	await _go(stand)
	var crowd: Node = game.crowd
	_swarm(stand, 12)
	var groups := [["peasants", 6, Vector3(4.5, 0.0, -1.5)], ["reapers", 3, Vector3(-4.0, 0.0, -2.0)], ["shepherds", 3, Vector3(0.0, 0.0, 4.0)]]
	for g: Array in groups:
		var kind: String = g[0]
		var at := _open_near(stand + (g[2] as Vector3))
		var band: RefCounted = crowd.new_band(kind)
		if band == null:
			continue
		band.anchor = at
		band.home = at
		band.waiting = int(g[1])
		crowd.bands.append(band)
		for i in int(g[1]):
			var p: Person = crowd.recruit(band, _open_near(at + Vector3(cos(i * 1.7), 0.0, sin(i * 1.7)) * 1.3), Vector2(float(i), 0.0))
			if p != null:
				p.infection.ward_left = 12.0
	await _wait(0.8)
	_notes.append("folk=%s" % _v(stand))
	await _shot("folk13", stand, 13.0)
	await _shot("folk23", stand, 23.5)
	game._colony.settle()


## An Exterminators' Square opened ahead, as a hunt would open it.
func _square() -> void:
	_path = PackedVector3Array()
	var at: Vector3 = game.squares.prepare(game)
	await _go(at)
	_aim(at, 55.0)
	await _wait(3.0)
	_notes.append("square=%s" % _v(at))
	await _shot("square34", at, 34.0)
	await _shot("square55", at, 55.0)


func _run_perf() -> void:
	# --uncapped: no vsync, so the GPU runs flat out at its own clocks and
	# frame_ms is the frame's real cost, not the display's interval.
	if _has_arg("--uncapped"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		_notes.append("uncapped")
	var start: Vector3 = game._rat.global_position
	await _go(start)
	_swarm(start, 60)
	await _wait(3.0)
	_view = 0.0
	var cam: Camera3D = game._camera
	cam.swarm_view = true
	cam.set("_target", game._rat)
	cam.call("snap")
	await _wait(1.5)
	await _measure("game", 6.0)
	_aim(start, 55.0)
	await _wait(1.0)
	await _measure("wide55", 4.0)
	print("FIELD_PERF area=%s adults=%d %s" % [str(game.get("area_id")), int(game._colony.get("adult_count")), " ".join(_notes)])
	get_tree().quit(0)


func _swarm(at: Vector3, count: int) -> void:
	var colony: Colony = game._colony
	colony._litter = 1000.0
	for i in count:
		colony.spawn_adult_at(_open_near(at + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.45)))
	colony.settle()


func _walk(points: PackedVector3Array, speed: float) -> void:
	_path = points
	_speed = speed
	if not _path.is_empty():
		_put_lead(_path[0])


func _step_path(delta: float) -> void:
	if _path.is_empty():
		return
	var lead: Node3D = game._rat
	var at := Vector3(lead.global_position.x, 0.0, lead.global_position.z)
	var left := _speed * delta
	while left > 0.0 and not _path.is_empty():
		var to := Vector3(_path[0].x, 0.0, _path[0].z)
		var gap := at.distance_to(to)
		if gap <= left:
			at = to
			left -= gap
			_path.remove_at(0)
		else:
			at += (to - at) / gap * left
			left = 0.0
	_put_lead(at)


func _until_walked(limit: float) -> void:
	var until := Time.get_ticks_msec() + int(limit * 1000.0)
	while not _path.is_empty() and Time.get_ticks_msec() < until:
		await get_tree().process_frame


## The Lead Rat to `stand`, the camera over it, and a wait until the street
## and its neighbours stand.
func _go(stand: Vector3, rings := 1) -> void:
	_put_lead(stand)
	_aim(stand, 13.0)
	var cell: Vector2i = game.coordinate_at(stand)
	var need: Array[Vector2i] = []
	for z in range(-rings, rings + 1):
		for x in range(-rings, rings + 1):
			need.append(cell + Vector2i(x, z))
	for i in 400:
		if need.all(func(c: Vector2i) -> bool: return game.chunks.has(c)):
			break
		await _wait(0.1)
	var missing := need.filter(func(c: Vector2i) -> bool: return not game.chunks.has(c))
	if not missing.is_empty():
		_notes.append("unbuilt=%s" % [missing])
	# The way only knows a street once it stands: find the open ground again.
	await _wait(0.3)
	_put_lead(_open_near(stand))
	await _wait(0.5)


func _aim(at: Vector3, view: float) -> void:
	var cam: Camera3D = game._camera
	_mark.global_position = Vector3(at.x, 0.0, at.z)
	cam.set("_target", _mark)
	_view = view
	cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
	cam.call("snap")


func _shot(tag: String, at: Vector3, view: float) -> void:
	_aim(at, view)
	await _wait(0.45)
	# A still view waits for the streets it shows to stand; a running swarm doesn't.
	for i in 150:
		if tag.begins_with("swarm") or game.pending.is_empty() and game.active == null:
			break
		await _wait(0.1)
	_n += 1
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join("field_%02d_%s.jpg" % [_n, tag]), 0.92)


## Frame cost with the camera held still: medians of the GPU's and the CPU's
## render time, the whole frame, draw calls and primitives.
func _measure(tag: String, seconds: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	await _wait(0.5)
	var gpu := PackedFloat32Array()
	var cpu := PackedFloat32Array()
	var frame := PackedFloat32Array()
	var calls := PackedFloat32Array()
	var prims := PackedFloat32Array()
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	var last := Time.get_ticks_usec()
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frame.append((now - last) / 1000.0)
		last = now
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(view))
		calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	_notes.append("perf_%s:frames=%d,frame_ms=%.3f,gpu_ms=%.3f,cpu_ms=%.3f,draws=%d,prims=%d" % [tag, gpu.size(), _median(frame), _median(gpu), _median(cpu), int(_median(calls)), int(_median(prims))])


func _median(values: PackedFloat32Array) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]


func _cell_of_kind(from: Vector3, kind: String, rings: int) -> Vector2i:
	if not game.has_method("street_kind_at"):
		return Vector2i.MAX
	for at: Vector2i in _cells_near(game.coordinate_at(from), rings):
		if game.street_kind_at(at) == kind:
			return at
	return Vector2i.MAX


## Streets round `cell`, nearest first.
static func _cells_near(cell: Vector2i, rings: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in range(-rings, rings + 1):
		for x in range(-rings, rings + 1):
			out.append(cell + Vector2i(x, z))
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - cell).length_squared() < (b - cell).length_squared())
	return out


func _put_lead(at: Vector3) -> void:
	var lead: Node3D = game._rat
	lead.global_position = Vector3(at.x, lead.global_position.y, at.z)
	if lead is CharacterBody3D:
		(lead as CharacterBody3D).velocity = Vector3.ZERO


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


static func _v(p: Vector3) -> String:
	return "(%.1f,%.1f)" % [p.x, p.z]


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout
