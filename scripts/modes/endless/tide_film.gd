extends Node
## Dev: --tide-film=<Adults>,<degrees>,<metres>[,calm][+...] has the Living Tide roll
## that way (90 is to the right, 0 at the reader) and prints it rising, rolling,
## thrown over, broken and lying, a row for each. "hell,0,<metres>" prints the
## Hellmouth at the same size instead.

const CELL := Vector2i(640, 360)
const ACTS := ["rise", "roll", "over", "broken", "lie"]
var game: Node
var _queue := PackedStringArray()
var _row := PackedStringArray()
var _rows: Array[Array] = []
var _shots: Array[Image] = []
var _t := 0.0


func setup(of: Node, args: String) -> void:
	game = of
	process_priority = 100
	_queue = args.split("+", false)
	game._rat.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	get_parent().set_process(false)
	game._chosen("press")
	game._chosen("mortar")
	_next()


func _next() -> void:
	_row = _queue[0].split(",")
	_queue.remove_at(0)
	_shots = []
	_t = 0.0
	Settings.reduce_motion = _row.has("calm")


func _process(delta: float) -> void:
	game._camera.distance = float(_row[2]) * 1.207
	game._camera.max_swarm_zoom = 0.0
	var titan: Node = game.effects.arms.titan
	if game.director.elapsed < 2.0 or game.picker.visible:
		return
	_t += delta
	if _row[0] == "hell":
		if titan.form != "hellmouth":
			game.abomination = "hellmouth"
			game.effects.arms.transform_into("hellmouth")
			titan.stage = 3
			titan.kills = 400
		if _t > 3.0 + 0.9 * _shots.size():
			await _take()
		return
	if titan.form != "tide":
		game.abomination = "tide"
		game.effects.arms.transform_into("tide")
	var tide: RefCounted = titan.god
	var want := int(_row[0])
	for k in mini(60, want - game._colony.sim.rat_count()):
		game._colony.spawn_adult_at(game._rat.position + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5)))
	if game._colony.sim.rat_count() < want * 0.96 or _t < 1.5:
		tide.wait = 0.4
		return
	var a := deg_to_rad(float(_row[1]))
	tide.heading = Vector3(sin(a), 0, cos(a))
	if _t > 22.0:
		push_warning("Tide film: nothing more of " + ",".join(_row))
		while _shots.size() < ACTS.size() - 1:
			_shots.append(Image.create(CELL.x, CELL.y, false, Image.FORMAT_RGB8))
		await _take()
		return
	if tide.t < 0.0 or not tide.page.visible:
		return
	var c: Dictionary = tide.crests[0]
	if c.phase in ["roll", "break", "lie"]:
		# The camera goes with it.
		game._rat.position = tide.at + tide.heading * (float(c.front) - 4.0)
	var now := ""
	match c.phase:
		"gather": now = "rise" if c.up > 0.6 else ""
		"roll": now = "over" if c.curl > 0.72 else ("roll" if c.curl > 0.52 else "")
		"break": now = "broken" if c.flat > 0.45 else ""
		"lie": now = "lie"
	if _shots.size() < ACTS.size() and now == ACTS[_shots.size()]:
		await _take()


func _take() -> void:
	set_process(false)
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	picture.resize(CELL.x, CELL.y, Image.INTERPOLATE_LANCZOS)
	_shots.append(picture)
	if _shots.size() == ACTS.size():
		_rows.append(_shots)
		if _queue.is_empty():
			_sheet()
			return
		_next()
	set_process(true)


func _sheet() -> void:
	var sheet := Image.create(CELL.x * ACTS.size(), CELL.y * _rows.size(), false, Image.FORMAT_RGB8)
	for y in _rows.size():
		for x in ACTS.size():
			sheet.blit_rect(_rows[y][x], Rect2i(Vector2i.ZERO, CELL), Vector2i(x, y) * CELL)
	sheet.save_png(OS.get_environment("PLAAG_TEST_ROOT").path_join("tide_film.png"))
	print("ENDLESS_SAMPLE {}")
	get_tree().quit()
