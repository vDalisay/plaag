## Opt-in film of the town's canal (--endless-probe --water-film): the nearest
## riverside street whose canal ends at both sides, with both ends in the
## picture, each end at 13 m and close, the street's wider views, all of it in
## the run's early colour and again drained to four inks, beside a swarm, then
## where two riverside streets meet (when one is near) and the well's water.
## Pictures go to PLAAG_TEST_ROOT as water_NN_<tag>.jpg; a headless run only
## reports what it found.
extends Node

const SIZE := 28.0               # a street's side (chunk.gd SIZE)
const BANK := 6.2                # the canal's middle from the street's (chunk.gd _quay)

var game: Node
var _started := false
var _view := 0.0                 # metres of street the page is high; 0: the game's own
var _mark := Node3D.new()        # where the camera looks
var _n := 0
var _notes := PackedStringArray()
var _hint: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	add_child(_mark)


func _process(_delta: float) -> void:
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
	# Past the street's title plate.
	if _started or game.director.elapsed < 6.0:
		return
	_started = true
	_run()


func _run() -> void:
	var lone := Vector2i.MAX
	var pair := Vector2i.MAX
	var well := Vector2i.MAX
	for at: Vector2i in _cells_near(12):
		var here := _plan(at)
		if here[0] == "well" and well == Vector2i.MAX:
			well = at
		if here[0] != "riverside":
			continue
		var west := _plan(at + Vector2i.LEFT)
		var east := _plan(at + Vector2i.RIGHT)
		var joins_west: bool = west[0] == "riverside" and west[1] == here[1]
		var joins_east: bool = east[0] == "riverside" and east[1] == here[1]
		if lone == Vector2i.MAX and not joins_west and not joins_east:
			lone = at
		if pair == Vector2i.MAX and joins_east:
			pair = at
	_notes.append("lone=%s pair=%s well=%s" % [lone, pair, well])
	if lone != Vector2i.MAX:
		await _canal(lone)
	if pair != Vector2i.MAX:
		await _join(pair)
	if well != Vector2i.MAX:
		await _well(well)
	print("WATER_FILM shots=%d %s" % [_n, " ".join(_notes)])
	get_tree().quit(0)


## Both ends, each end near and far, the street's views, then the same drained
## to four inks and beside a swarm.
func _canal(cell: Vector2i) -> void:
	var facing: int = _plan(cell)[1]
	var middle := Vector3(cell.x * SIZE, 0.0, cell.y * SIZE + BANK * facing)
	var west := middle - Vector3(SIZE * 0.5 - 1.0, 0.0, 0.0)
	var east := middle + Vector3(SIZE * 0.5 - 1.0, 0.0, 0.0)
	# The Lead Rat stands on the street side of the bank, where it may walk.
	await _go(cell, middle - Vector3(0.0, 0.0, 3.3 * facing))
	_notes.append("canal=%s facing=%d" % [cell, facing])
	_report(cell)
	var pixels := get_viewport().get_visible_rect().size
	var aspect := pixels.x / maxf(pixels.y, 1.0)
	for drained: bool in [false, true]:
		var ink := "ink_" if drained else ""
		if drained and game._ink_page != null:
			game.ink_drain = 1.0
			game._ink_page.set_shader_parameter("palette_mix", 1.0)
		await _shot(ink + "canal13", middle, 13.0)
		if not drained:
			await _measure("13", 4.0)
		# Wide enough for both ends and 5 m of street beyond each.
		await _shot(ink + "canal_both", middle, 38.0 / aspect)
		if not drained:
			await _measure("both", 4.0)
		await _shot(ink + "west13", west, 13.0)
		await _shot(ink + "east13", east, 13.0)
		await _shot(ink + "west_close", west, 6.5)
		await _shot(ink + "east_close", east, 6.5)
		await _shot(ink + "canal23", middle, 23.5)
		if not drained:
			await _shot("canal34", middle, 34.0)
	# A swarm at the west end, on the street side of the bank.
	var colony: Colony = game._colony
	var stand := west + Vector3(1.5, 0.0, -3.4 * facing)
	_put_lead(stand)
	colony._litter = 1000.0
	for i in 180:
		colony.spawn_adult_at(_open_near(stand + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.45)))
	colony.settle()
	await _wait(2.0)
	await _shot("ink_swarm_west13", west, 13.0)
	await _shot("ink_swarm23", middle, 23.5)


## Where two riverside streets meet: the canal should run on.
func _join(cell: Vector2i) -> void:
	var facing: int = _plan(cell)[1]
	var seam := Vector3(cell.x * SIZE + SIZE * 0.5, 0.0, cell.y * SIZE + BANK * facing)
	await _go(cell, seam - Vector3(0.0, 0.0, 3.3 * facing), [cell + Vector2i.RIGHT, cell + Vector2i(2, 0)])
	_notes.append("pair=%s+%s facing=%d" % [cell, cell + Vector2i.RIGHT, facing])
	_report(cell)
	_report(cell + Vector2i.RIGHT)
	await _shot("ink_join13", seam, 13.0)
	await _shot("ink_join_close", seam, 6.5)
	await _shot("ink_join23", seam + Vector3(SIZE * 0.25, 0.0, 0.0), 23.5)


## The well's water, the other open water in a street.
func _well(cell: Vector2i) -> void:
	var facing: int = _plan(cell)[1]
	var at := Vector3(cell.x * SIZE, 0.0, cell.y * SIZE) + Vector3(3.8, 0.0, 3.6) * facing
	await _go(cell, at + Vector3(0.0, 0.0, -2.4 * facing))
	await _shot("ink_well13", at, 13.0)
	await _shot("ink_well_close", at, 4.0)


## The Lead Rat to `stand`, the camera over the street, and a wait until the
## street and its neighbours east and west stand.
func _go(cell: Vector2i, stand: Vector3, more: Array[Vector2i] = []) -> void:
	_put_lead(stand)
	_aim(stand, 13.0)
	var need: Array[Vector2i] = [cell, cell + Vector2i.LEFT, cell + Vector2i.RIGHT]
	need.append_array(more)
	for i in 300:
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
	_n += 1
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join("water_%02d_%s.jpg" % [_n, tag]), 0.92)


## Frame cost with the camera held still: medians of the GPU's and the CPU's
## render time, draw calls and primitives.
func _measure(tag: String, seconds: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	await _wait(0.5)
	var gpu := PackedFloat32Array()
	var cpu := PackedFloat32Array()
	var calls := PackedFloat32Array()
	var prims := PackedFloat32Array()
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(view))
		calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	_notes.append("perf_%s:frames=%d,gpu_ms=%.3f,cpu_ms=%.3f,draws=%d,prims=%d" % [tag, gpu.size(), _median(gpu), _median(cpu), int(_median(calls)), int(_median(prims))])


func _median(values: PackedFloat32Array) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]


## What the street's canal shows at each end, where the street can tell.
func _report(cell: Vector2i) -> void:
	var chunk: Node = game.chunks.get(cell)
	if chunk == null:
		return
	var quay := chunk.get_node_or_null("Water_Quay")
	if quay == null:
		_notes.append("%s:no_quay" % [cell])
		return
	var ends := PackedStringArray()
	for side: String in ["West", "East"]:
		var end := quay.get_node_or_null("End" + side) as Node3D
		ends.append("%s=%s" % [side.to_lower(), "none" if end == null else ("closed" if end.visible else "open")])
	_notes.append("%s:%s" % [cell, ",".join(ends)])


## The street's theme and facing, by the same two dice Chunk.begin() throws.
func _plan(at: Vector2i) -> Array:
	var themes: Array = game.themes_at(at)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([game.world_seed, at])
	var kind: String = themes[rng.randi_range(0, themes.size() - 1)]
	var facing := 1 if rng.randi() % 2 else -1
	return [kind, facing]


## Streets round the Lead Rat's first, nearest first.
func _cells_near(rings: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in range(-rings, rings + 1):
		for x in range(-rings, rings + 1):
			out.append(Vector2i(x, z))
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.length_squared() < b.length_squared())
	return out


func _put_lead(at: Vector3) -> void:
	var lead: Node3D = game._rat
	lead.global_position = Vector3(at.x, lead.global_position.y, at.z)
	if lead is CharacterBody3D:
		(lead as CharacterBody3D).velocity = Vector3.ZERO


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout
