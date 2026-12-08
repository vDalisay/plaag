## Opt-in film of the Plague Pits' streets (--endless-probe --pits-film
## --area=pits): the wide views round the start, a pit's edge at 13 m and
## close, a burning pyre, a swarm of 48 crossing a plank between pits and
## running along a bank, the pits square, the Pits' townsfolk and the
## Gravedigger Captain at work by a pit, and an Exterminators' Square. Where the
## streets have no pit hooks yet (the town's stand-in) the swarm runs along the
## street and the folk work in it. --pits-tour adds each street kind at 23 m.
## --pits-perf instead holds 60 Adults at the game's own view and measures the
## frame. Pictures go to PLAAG_TEST_ROOT as pits_NN_<tag>.jpg; a headless run
## only reports what it found.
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


## The Pits' own streets stand (round.gd pits_ground), not the town's stand-in.
func _hooks() -> bool:
	return game.has_method("pits") and bool(game.get("pits_ground"))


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
		_notes.append("pits=%d pyres=%d trenches=%d" % [game.pits().size(), game.pyres().size(), game.pits_trenches().size()])
		await _edge(start)
		await _pyre(start)
		await _crossing(start)
		await _pits_square(start)
		if _has_arg("--pits-tour"):
			await _tour(start)
	else:
		await _street_run(start)
	await _work(start)
	await _square()
	print("PITS_FILM shots=%d %s" % [_n, " ".join(_notes)])
	get_tree().quit(0)


## The pit's edge nearest the start, at 13 m and close.
func _edge(from: Vector3) -> void:
	var edge: Dictionary = game.pit_edge(from)
	if edge.is_empty():
		_notes.append("edge=none")
		return
	var at: Vector3 = edge["at"]
	var out: Vector3 = edge["out"]
	await _go(at - out * 2.5)
	_notes.append("edge=%s out=%s" % [_v(at), _v(out)])
	await _shot("edge13", at + out * 1.0, 13.0)
	await _shot("edge_close", at + out * 0.6, 6.5)


## The burning pyre nearest the start, at 13 m and 23 m.
func _pyre(from: Vector3) -> void:
	var best := {}
	var best_d := INF
	for pyre: Dictionary in game.pyre_info():
		if not bool(pyre.get("burning", false)):
			continue
		var d := from.distance_squared_to(pyre["at"])
		if d < best_d:
			best_d = d
			best = pyre
	if best.is_empty():
		_notes.append("pyre=none")
		return
	var at: Vector3 = best["at"]
	await _go(_open_near(at + Vector3(0.0, 0.0, -3.0)))
	_notes.append("pyre=%s" % _v(at))
	await _shot("pyre13", at, 13.0)
	await _shot("pyre23", at, 23.5)


## A swarm of 48 crosses a plank between two pits, then runs on along the bank.
func _crossing(from: Vector3) -> void:
	var pit := {}
	var best_d := INF
	for p: Dictionary in game.pits():
		if (p.get("planks", []) as Array).is_empty():
			continue
		var r: Rect2 = p["rect"]
		var d := from.distance_squared_to(Vector3(r.get_center().x, 0.0, r.get_center().y))
		if d < best_d:
			best_d = d
			pit = p
	if pit.is_empty():
		_notes.append("plank=none")
		return
	var plank: Dictionary = pit["planks"][0]
	var a: Vector3 = plank["a"]
	var b: Vector3 = plank["b"]
	var along := (b - a).normalized()
	var stand := _open_near(a - along * 3.5)
	await _go(stand)
	_swarm(stand, 48)
	await _wait(2.5)
	_notes.append("swarm=%d plank=%s>%s" % [int(game._colony.get("adult_count")), _v(a), _v(b)])
	await _shot("swarm_ready", (stand + b) * 0.5, 23.5)
	var beyond := b + along * 2.0
	var side := Vector3(-along.z, 0.0, along.x)
	var walk := PackedVector3Array([a, b, beyond, _open_near(beyond + side * 10.0), _open_near(beyond + side * 20.0)])
	_walk(walk, 3.0)
	await _wait(1.9)
	await _shot("swarm_plank", (a + b) * 0.5, 23.5)
	await _wait(1.0)
	await _shot("swarm_plank13", b, 13.0)
	await _wait(2.2)
	await _shot("swarm_bank", game._rat.global_position - side * 3.0, 23.5)
	await _until_walked(10.0)
	await _wait(1.0)
	await _shot("swarm_bank34", game._rat.global_position - side * 6.0, 34.0)


## The pits' own square street, when one stands near.
func _pits_square(from: Vector3) -> void:
	var cell := _cell_of_kind(from, "pits_square", 6)
	if cell == Vector2i.MAX:
		_notes.append("pits_square=none")
		return
	var facing := 1.0 if posmod(cell.y, 2) == 0 else -1.0
	var middle := Vector3(cell.x * SIZE, 0.0, cell.y * SIZE + 1.0 * facing)
	_path = PackedVector3Array()
	await _go(middle)
	_notes.append("pits_square=%s" % [cell])
	await _shot("pits_square23", middle, 23.5)
	await _shot("pits_square34", middle, 34.0)


## Each kind of Pits street near the start, at 23 m (in the street's own frame,
## x along the row, z out over the pits).
const TOUR := ["lime_pits", "great_pit", "pyre_ground", "charnel_row", "dead_carts", "pest_house", "pits_square", "pits_rite"]


func _tour(from: Vector3) -> void:
	var seen := PackedStringArray()
	for street: String in TOUR:
		var cell := _cell_of_kind(from, street, 5)
		if cell == Vector2i.MAX:
			continue
		seen.append("%s@%s" % [street, cell])
		var facing := 1.0 if posmod(cell.y, 2) == 0 else -1.0
		var origin := Vector3(cell.x * SIZE, 0.0, cell.y * SIZE)
		_path = PackedVector3Array()
		await _go(_open_near(origin + Vector3(0.0, 0.0, -2.0 * facing)))
		await _shot("street_%s" % street, origin + Vector3(0.0, 0.0, 1.5 * facing), 23.5)
	_notes.append("tour=%s" % ",".join(seen))


## Before the Pits had ground of their own: a swarm of 48 runs 24 m along the street.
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


## The Pits' townsfolk (corpse-bearers) and the Gravedigger Captain at work: by
## the nearest pit when the streets have pits, else in the street.
func _work(start: Vector3) -> void:
	_path = PackedVector3Array()
	var stand := _open_near(start)
	var spot := stand + Vector3(5.5, 0.0, 0.0)
	var axis := Vector3(0.0, 0.0, 1.0)
	if _hooks():
		var edge: Dictionary = game.pit_edge(start + Vector3(6.0, 0.0, 0.0))
		if not edge.is_empty():
			var out: Vector3 = edge["out"]
			stand = _open_near(edge["at"] - out * 6.5)
			spot = _open_near(edge["at"] - out * 2.4)
			axis = Vector3(-out.z, 0.0, out.x)
	await _go(stand)
	var crowd: Node = game.crowd
	var colony: Colony = game._colony
	_swarm(stand, 12)
	# Corpse-bearers along the lane.
	var folk_at := _open_near(stand + axis * 5.0)
	if crowd.get("pits") != null:
		var band: RefCounted = crowd.new_band("corpse_bearers")
		band.anchor = folk_at
		band.home = folk_at
		band.waiting = 5
		crowd.bands.append(band)
		for i in 5:
			var p: Person = crowd.recruit(band, _open_near(folk_at + Vector3(cos(i * 1.3), 0.0, sin(i * 1.3)) * 1.4), Vector2.ZERO)
			if p != null:
				p.infection.ward_left = 12.0
		await _wait(0.6)
		await _shot("folk13", folk_at, 13.0)
	# The Gravedigger Captain cuts a trench beside the pit.
	var boss: Node3D = game.call_hunter("gravedigger_captain")
	if boss == null:
		_notes.append("captain=none")
		return
	boss.global_position = _open_near(spot + axis * 4.5)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	await _wait(0.3)
	var spec := {"origin": spot, "axis": axis, "length": 7.0}
	if not bool(boss.call("can_place_trench", spot, axis, 7.0, game._rat.global_position)):
		spec = boss.call("choose_safe_trench", game._rat.global_position, Vector3.RIGHT, 7.0)
	if spec.is_empty() or not bool(boss.call("begin_dig_trench", game._rat.global_position, Vector3.RIGHT, false, spec)):
		_notes.append("trench=none")
	else:
		await _wait(0.5)
		await _shot("work_mark13", spec["origin"], 13.0)
		var t0 := Time.get_ticks_msec()
		while int(boss.get("trenches_dug")) < 1 and Time.get_ticks_msec() - t0 < 3000:
			await get_tree().process_frame
		await _wait(0.3)
		_notes.append("trench=%s dug=%d" % [_v(spec["origin"]), int(boss.get("trenches_dug"))])
		await _shot("work_trench13", spec["origin"], 13.0)
		await _shot("work_trench23", spec["origin"], 23.5)
	colony.settle()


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
	print("PITS_PERF area=%s adults=%d %s" % [str(game.get("area_id")), int(game._colony.get("adult_count")), " ".join(_notes)])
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
	img.save_jpg(root.path_join("pits_%02d_%s.jpg" % [_n, tag]), 0.92)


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
