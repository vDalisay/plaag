## Opt-in film of the year (--endless-probe --year-film): Vigilance is brought to
## the edge of its next three steps, and each toll is filmed as the year counts
## up beside the bell, holds and fades. Pictures, and a contact sheet of them, go
## to PLAAG_TEST_ROOT at whatever -Resolution the run has; a headless run still
## checks the tolls and the years.
extends Node

const SHEET_CELL := Vector2i(480, 270)
## Seconds after the toll each picture is taken: mid count, end of the count,
## the hold, mid fade, gone.
const SHOTS := [0.35, 1.25, 2.6, 3.8, 4.7]

var game: Node
var _started := false
var _shots: Array[Image] = []
var _notes: PackedStringArray = []
var _ok := true
var _tolls: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _started or game == null or game.director == null:
		return
	game._rat.god_mode = true
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	if game.director.elapsed < 1.2:
		return
	_started = true
	set_process(false)
	_run()


func _run() -> void:
	var d: RoundDirector = game.director
	d.vigilance_step.connect(func(step: int, year: int) -> void: _tolls.append([step, year]))
	_check(RoundDirector.year_of(0) == 476 and RoundDirector.year_of(1) == 563 and RoundDirector.year_of(10) == 1347, "years %d %d %d" % [RoundDirector.year_of(0), RoundDirector.year_of(1), RoundDirector.year_of(10)])
	var marks: Control = game.get_node("HUD")._marks
	for n in 3:
		var before := d.step
		# To within a breath of the next whole step: the toll comes on its own.
		d._v_from += float(before + 1) - d.vigilance - 0.002
		await _until(func() -> bool: return d.step > before, 2.0)
		var at := Time.get_ticks_msec()
		_check(d.step == before + 1, "toll %d step %d" % [n + 1, d.step])
		var last := 0.0
		for s: float in SHOTS:
			await _wait(s - last)
			last = s
			if s < 1.0:
				_check(marks._year_t >= 0.0 and marks._year_to == RoundDirector.year_of(before + 1), "year %d shown" % marks._year_to)
			await _save("year_%d_%.2f" % [n + 1, s])
		_check(marks._year_t < 0.0, "year %d gone after %.1f s" % [n + 1, (Time.get_ticks_msec() - at) / 1000.0])
	_check(_tolls.size() == 3, "tolls %s" % str(_tolls))
	var toasts: Array = game.get_node("HUD")._toasts
	_check(not toasts.any(func(t: Dictionary) -> bool: return str(t.get("kind", "")) == "vigilance" or str(t.get("kind", "")).begins_with("The town")), "no Vigilance toast")
	_sheet()
	print("YEAR_FILM ok=%s %s" % [_ok, " ".join(_notes)])
	get_tree().quit(0 if _ok else 1)


func _until(test: Callable, most: float) -> void:
	var waited := 0.0
	while not test.call() and waited < most:
		await _wait(0.05)
		waited += 0.05


func _check(pass_: bool, note: String) -> void:
	_notes.append(("" if pass_ else "FAIL:") + note.replace(" ", "_"))
	_ok = _ok and pass_


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var size := img.get_size()
	img.save_jpg(root.path_join("%s_%dx%d.jpg" % [tag, size.x, size.y]), 0.9)
	# The corner the year is in, at full size, for reading the type.
	var corner := img.get_region(Rect2i(0, size.y - size.y * 2 / 5, size.x * 2 / 5, size.y * 2 / 5))
	corner.save_jpg(root.path_join("%s_%dx%d_corner.jpg" % [tag, size.x, size.y]), 0.92)
	img.resize(SHEET_CELL.x, SHEET_CELL.y, Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGB8)
	_shots.append(img)


func _sheet() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if _shots.is_empty() or root.is_empty():
		return
	var cols := SHOTS.size()
	var rows := ceili(_shots.size() / float(cols))
	var sheet := Image.create(SHEET_CELL.x * cols, SHEET_CELL.y * rows, false, Image.FORMAT_RGB8)
	for i in _shots.size():
		sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, SHEET_CELL), Vector2i(i % cols, i / cols) * SHEET_CELL)
	var size := get_viewport().get_texture().get_size()
	sheet.save_jpg(root.path_join("year_sheet_%dx%d.jpg" % [size.x, size.y]), 0.9)
