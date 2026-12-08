## Opt-in film of the Harbour's streets (--endless-probe --harbour-film
## --area=harbour): the wide views round the start, the water's edge at 13 m
## and close, a moored boat, a swarm of 48 crossing a gangplank and running
## along a quay, the harbour square and an Exterminators' Square. Where the
## streets have no water hooks yet (the town's stand-in) the swarm runs along
## the street and the edge is the nearest canal's. --harbour-perf instead holds
## 60 Adults at the game's own view and measures the frame.
## Pictures go to PLAAG_TEST_ROOT as harbour_NN_<tag>.jpg; a headless run only
## reports what it found.
extends Node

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


func _hooks() -> bool:
	return game.has_method("water_edge") and game.has_method("boats") and game.has_method("quays")


func _run() -> void:
	var start: Vector3 = game._rat.global_position
	_notes.append("area=%s hooks=%s start=%s" % [str(game.get("area_id")), _hooks(), _v(start)])
	await _go(start)
	await _shot("wide55", start, 55.0)
	await _shot("wide34", start, 34.0)
	await _shot("street23", start, 23.5)
	if _hooks():
		await _edge(start)
		await _boat(start)
		await _crossing(start)
		await _harbour_square(start)
		if OS.get_cmdline_user_args().has("--harbour-tour") or OS.get_cmdline_args().has("--harbour-tour"):
			await _tour(start)
	else:
		await _canal_edge()
		await _street_run(start)
	await _square()
	print("HARBOUR_FILM shots=%d %s" % [_n, " ".join(_notes)])
	get_tree().quit(0)


## The water's edge nearest the start, at 13 m and close.
func _edge(from: Vector3) -> void:
	var edge: Dictionary = game.water_edge(from)
	if edge.is_empty():
		_notes.append("edge=none")
		return
	var at: Vector3 = edge["at"]
	var out: Vector3 = edge["out"]
	await _go(at - out * 2.5)
	_notes.append("edge=%s out=%s" % [_v(at), _v(out)])
	await _shot("edge13", at + out * 1.0, 13.0)
	await _shot("edge_close", at, 6.5)


## A moored boat and its gangplanks, at 13 m and 23 m.
func _boat(from: Vector3) -> void:
	var boat := _nearest_boat(from, true)
	if boat.is_empty():
		_notes.append("boat=none")
		return
	var at: Vector3 = boat["at"]
	var plank: Dictionary = boat["gangplanks"][0]
	await _go(plank["a"] - (plank["b"] - plank["a"]).normalized() * 2.0)
	_notes.append("boat=%s kind=%s planks=%d" % [_v(at), boat.get("kind", ""), boat["gangplanks"].size()])
	await _shot("boat13", at, 13.0)
	await _shot("boat_close", at, 7.0)
	await _shot("boat23", at, 23.5)


## A swarm of 48 crosses a moored boat's gangplanks, then runs on along a quay.
func _crossing(from: Vector3) -> void:
	var boat := _nearest_boat(from, true)
	if boat.is_empty():
		return
	var plank: Dictionary = boat["gangplanks"][0]
	var a: Vector3 = plank["a"]
	var b: Vector3 = plank["b"]
	var along := (b - a).normalized()
	var stand := a - along * 4.0
	await _go(stand)
	_swarm(stand, 48)
	await _wait(2.5)
	_notes.append("swarm=%d" % int(game._colony.get("adult_count")))
	await _shot("swarm_ready", stand, 23.5)
	# Over the gangplank, across the deck and off by the other plank if it has one.
	var walk := PackedVector3Array([a, b, boat["at"]])
	if boat["gangplanks"].size() > 1:
		var other: Dictionary = boat["gangplanks"][1]
		walk.append(other["b"])
		walk.append(other["a"])
		walk.append(other["a"] + (other["a"] - other["b"]).normalized() * 3.0)
	_walk(walk, 3.2)
	await _wait(1.6)
	await _shot("swarm_gangplank", b, 23.5)
	await _wait(0.9)
	await _shot("swarm_deck", boat["at"], 23.5)
	await _until_walked(12.0)
	await _wait(1.5)
	await _shot("swarm_across", boat["at"], 34.0)
	# Then along the nearest quay, 20 m.
	var lead: Vector3 = game._rat.global_position
	var quay := _nearest_quay(lead)
	if quay.is_empty():
		return
	var q0: Vector3 = quay["a"]
	var q1: Vector3 = quay["b"]
	var out: Vector3 = quay["out"]
	var near := _on_segment(lead, q0, q1) - out * 2.2
	var dir := (q1 - q0).normalized()
	_walk(PackedVector3Array([near, near + dir * 10.0, near + dir * 20.0]), 3.4)
	await _wait(3.2)
	await _shot("swarm_quay", game._rat.global_position - dir * 3.0, 23.5)
	await _until_walked(10.0)
	await _wait(1.0)
	await _shot("swarm_quay34", game._rat.global_position - dir * 6.0, 34.0)


## The harbour's own square street, when one stands near.
func _harbour_square(from: Vector3) -> void:
	var cell := Vector2i.MAX
	if game.has_method("street_kind_at"):
		for at: Vector2i in _cells_near(game.coordinate_at(from), 6):
			if game.street_kind_at(at) == "harbour_square":
				cell = at
				break
	if cell == Vector2i.MAX:
		_notes.append("harbour_square=none")
		return
	var middle := Vector3(cell.x * SIZE, 0.0, cell.y * SIZE)
	await _go(middle)
	_notes.append("harbour_square=%s" % [cell])
	await _shot("harbour_square23", middle, 23.5)
	await _shot("harbour_square34", middle, 34.0)


## Each kind of Harbour street near the start: its quay and basin at 23 m, and
## what it is known by at 13 m (in the street's own frame, x along the quay, z
## out over the water).
const TOUR := {"quay": Vector2(2.2, 7.3), "wharf": Vector2(3.7, 7.3), "warehouses": Vector2(-5.6, 2.6),
		"boatyard": Vector2(-5.6, -2.0), "fish_market": Vector2(-4.6, 5.6), "net_lofts": Vector2(-6.0, -4.0), "quay_rite": Vector2(1.6, 7.3)}


func _tour(from: Vector3) -> void:
	if not game.has_method("street_kind_at"):
		return
	var seen := PackedStringArray()
	for street: String in TOUR:
		var cell := Vector2i.MAX
		for at: Vector2i in _cells_near(game.coordinate_at(from), 5):
			if game.street_kind_at(at) == street:
				cell = at
				break
		if cell == Vector2i.MAX:
			continue
		seen.append("%s@%s" % [street, cell])
		var facing := 1.0 if posmod(cell.y, 2) == 0 else -1.0
		var origin := Vector3(cell.x * SIZE, 0.0, cell.y * SIZE)
		var mark: Vector2 = TOUR[street]
		await _go(origin + Vector3(0.0, 0.0, -2.0 * facing))
		await _shot("street_%s" % street, origin + Vector3(0.0, 0.0, 0.5 * facing), 23.5)
		await _shot("mark_%s" % street, origin + Vector3(mark.x, 0.0, mark.y) * facing, 13.0)
	_notes.append("tour=%s" % ",".join(seen))


## Before the Harbour had water of its own: the town's nearest canal.
func _canal_edge() -> void:
	for at: Vector2i in _cells_near(Vector2i.ZERO, 6):
		var plan: Array = game.Chunk.plan(at, game.world_seed, game.themes_at(at))
		if plan[0] != "riverside":
			continue
		var facing: int = plan[1]
		var bank := Vector3(at.x * SIZE, 0.0, at.y * SIZE + 6.2 * facing)
		await _go(bank - Vector3(0.0, 0.0, 3.3 * facing))
		_notes.append("canal=%s" % [at])
		await _shot("edge13", bank - Vector3(0.0, 0.0, 1.5 * facing), 13.0)
		await _shot("edge_close", bank - Vector3(0.0, 0.0, 2.0 * facing), 6.5)
		return
	_notes.append("canal=none")


## Before: a swarm of 48 runs 24 m along the street.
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
	print("HARBOUR_PERF area=%s adults=%d %s" % [str(game.get("area_id")), int(game._colony.get("adult_count")), " ".join(_notes)])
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
	await _wait(0.8)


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
	img.save_jpg(root.path_join("harbour_%02d_%s.jpg" % [_n, tag]), 0.92)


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


func _nearest_boat(from: Vector3, with_plank: bool) -> Dictionary:
	var best := {}
	var best_d := INF
	for boat: Dictionary in game.boats():
		if with_plank and (boat["gangplanks"] as Array).is_empty():
			continue
		var d := from.distance_squared_to(boat["at"])
		if d < best_d:
			best_d = d
			best = boat
	return best


func _nearest_quay(from: Vector3) -> Dictionary:
	var best := {}
	var best_d := INF
	for quay: Dictionary in game.quays():
		var a: Vector3 = quay["a"]
		var b: Vector3 = quay["b"]
		if a.distance_to(b) < 18.0:
			continue
		var d := from.distance_squared_to(_on_segment(from, a, b))
		if d < best_d:
			best_d = d
			best = quay
	return best


static func _on_segment(p: Vector3, a: Vector3, b: Vector3) -> Vector3:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
	return a + ab * t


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
