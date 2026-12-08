extends Control
## The Church's plates: the three lesser ones as a block at the edge of the page,
## the Archangel's over all of it, and the page its death is worth, where the run
## gets its name and the player ends it there or walks on.

signal end_here
signal walk_on

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Art := preload("res://scripts/modes/endless/church/plate_art.gd")
const FPS := 12.0
const SLIDE := [1.0, 0.45, -0.07, 0.03, 0.0]
const SMALL_TIME := 4.0
const WHOLE_TIME := 4.0
const SEEN := Vector2(268, 344)     # a block, at 720 lines
const DIM := Color(0.62, 0.58, 0.50)

var kind := ""
var title := ""
var note := ""
var won := false
var modal := false
var can_walk_on := true
var show_art := true
var age := 0.0
var choices := HBoxContainer.new()
var game: Node
var _due: Array = []                # [kind, title] that have to wait for the page
var _task := -1
var _word_task := -1
var _prints := {}
var _art := {}
var _word: Array = []
var _word_print: Texture2D
var _frame := -1
var _hit := false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 65
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(choices)
	choices.add_theme_constant_override("separation", 90)
	for caption: String in ["End here", "Walk on"]:
		var button := Button.new()
		button.text = caption
		button.flat = true
		button.focus_mode = FOCUS_ALL
		button.custom_minimum_size = Vector2(210, 58)
		button.add_theme_font_override("font", UiKit.display_font())
		for style: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
		button.add_theme_color_override("font_color", DIM)
		for style: String in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(style, Woodcut.BONE_COLOR)
		button.pressed.connect(_choose.bind(caption == "Walk on"))
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(queue_redraw)
		choices.add_child(button)
	choices.hide()
	hide()
	if DisplayServer.get_name() != "headless":
		_task = WorkerThreadPool.add_task(func() -> void: _prints = Art.list())


func _exit_tree() -> void:
	for task in [_task, _word_task]:
		if task >= 0:
			WorkerThreadPool.wait_for_task_completion(task)


func arrival(which: String, name_on_plate: String) -> void:
	_due.append([which, name_on_plate])


## Something of the Church's is still to be shown.
func waiting() -> bool:
	return not _due.is_empty() or visible and not won


func _show(which: String, name_on_plate: String) -> void:
	kind = which
	title = name_on_plate
	won = false
	modal = kind == "archangel"
	age = 0.0
	_hit = false
	choices.hide()
	mouse_filter = MOUSE_FILTER_STOP if modal else MOUSE_FILTER_IGNORE
	if modal:
		get_tree().paused = true
	_letter(title)
	show()


func victory(name_of_run: String, allow_walk_on := true, show_halo := true) -> void:
	kind = "won"
	title = name_of_run
	age = 0.0
	modal = true
	won = true
	can_walk_on = allow_walk_on
	show_art = show_halo
	var seconds := int(game.director.elapsed) if game else 0
	note = "%d:%02d     /     Death Toll %d" % [seconds / 60, seconds % 60, game.director.dead_count if game else 0]
	get_tree().paused = true
	mouse_filter = MOUSE_FILTER_STOP
	_letter(title)
	var walk_btn := choices.get_child(1) as Control
	walk_btn.visible = allow_walk_on
	choices.reset_size()
	choices.show()
	show()
	(choices.get_child(1 if allow_walk_on else 0) as Control).grab_focus()


func _letter(text: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_word_print = null
	if _word_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_word_task)
	Emblems.prime(text)
	_word_task = WorkerThreadPool.add_task(func() -> void: _word = Emblems.line(text, 40.0, 4.0))


func _choose(continue_run: bool) -> void:
	if not won:
		return
	won = false
	choices.hide()
	_dismiss()
	if continue_run:
		walk_on.emit()
	else:
		end_here.emit()


func _dismiss() -> void:
	hide()
	mouse_filter = MOUSE_FILTER_IGNORE
	if modal:
		get_tree().paused = false
	modal = false


func _input(event: InputEvent) -> void:
	if not visible or not modal:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if not won and age > 0.8:
			_dismiss()
		return
	if not won and age > 0.8 and event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()
		_dismiss()


## No two plates share the page, and nothing of the Church's interrupts a hand.
func _free_page() -> bool:
	return game != null and not game.picker.visible and not game.awakening.playing() and not game.announce.playing() and not game.director.has_ended() \
			and (game.plates == null or not game.plates._shown) and not get_tree().paused


func _process(delta: float) -> void:
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		for key: String in _prints:
			_art[key] = ImageTexture.create_from_image(_prints[key])
		_prints.clear()
	if _word_task >= 0 and WorkerThreadPool.is_task_completed(_word_task):
		WorkerThreadPool.wait_for_task_completion(_word_task)
		_word_task = -1
		_word_print = ImageTexture.create_from_image(_word[0])
	if not visible:
		if _due.size() and _free_page():
			var next: Array = _due.pop_front()
			_show(next[0], next[1])
		return
	if get_tree().paused and not modal:
		return
	age += minf(delta / maxf(0.05, Engine.time_scale), 0.05)
	if modal and not won and not _hit and age >= 1.15:
		_hit = true
		GameFeel.shake_camera(get_tree(), 0.0 if UiKit.reduce_motion() else 0.9)
	if not won and age >= (WHOLE_TIME if modal else SMALL_TIME):
		_dismiss()
		return
	var now := floori(age * FPS)
	if now != _frame or won:
		_frame = now
		queue_redraw()


func _draw() -> void:
	if modal:
		_draw_whole()
	else:
		_draw_block()


## Hand-cut: never quite straight, and never twice the same way.
func _slab(middle: Vector2, half: Vector2, grow: float, ink: Color, seed_value: int) -> void:
	var pts := PackedVector2Array()
	var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for k in 4:
		var a: Vector2 = corners[k] * (half + Vector2.ONE * grow)
		var b: Vector2 = corners[(k + 1) % 4] * (half + Vector2.ONE * grow)
		for i in 6:
			var t := i / 6.0
			var n := sin(float(k * 17 + i * 31 + seed_value) * 12.99) * 0.5
			pts.append(middle + a.lerp(b, t) + (a - b).orthogonal().normalized() * n * half.y * 0.022)
	draw_colored_polygon(pts, ink)


func _word_at(middle: Vector2, tall: float, most: float) -> void:
	if _word_print == null or _word.size() < 2:
		return
	var box: Rect2 = _word[1]
	var k := tall / box.size.y
	if box.size.x * k > most:
		k = most / box.size.x
	var span := box.size * k
	draw_texture_rect(_word_print, Rect2(middle - span * 0.5, span), false)


func _draw_block() -> void:
	var k := size.y / 720.0
	var span := SEEN * k
	var still := UiKit.reduce_motion()
	var slide := 0.0
	if not still:
		slide = SLIDE[mini(_frame, SLIDE.size() - 1)]
		var out := SMALL_TIME - age
		if out < 0.25:
			slide = maxf(slide, [1.0, 0.6, 0.2][clampi(floori(out * FPS), 0, 2)])
	var at := Vector2(size.x - span.x * 0.5 - 14.0 * k + slide * (span.x + 40.0 * k), size.y * 0.43)
	_slab(at, span * 0.5, 5.0 * k, Woodcut.BONE_COLOR, 3)
	_slab(at, span * 0.5, 0.0, Woodcut.INK_COLOR, 7)
	if _art.has(kind) and age > 0.2:
		var wide := span.x * 0.94
		var shown := Vector2(wide, wide * Art.SMALL.size.y / Art.SMALL.size.x)
		draw_texture_rect(_art[kind], Rect2(at + Vector2(-shown.x * 0.5, -span.y * 0.5 + 9.0 * k), shown), false)
	if age > 0.45:
		_word_at(at + Vector2(0, span.y * 0.5 - 27.0 * k), 34.0 * k, span.x * 0.9)


func _draw_whole() -> void:
	var still := UiKit.reduce_motion()
	var drop := 0.0
	if not won and not still:
		drop = [1.0, 0.4, -0.02, 0.0][mini(_frame, 3)]
		var out := WHOLE_TIME - age
		if out < 0.25:
			drop = -[1.0, 0.5, 0.15][clampi(floori(out * FPS), 0, 2)]
	var off := Vector2(0, -drop * size.y * 1.05)
	draw_rect(Rect2(off - Vector2(0, 30), size + Vector2(0, 60)), Woodcut.INK_COLOR)
	var tall := size.y * (0.86 if not won else 0.74)
	var shown := Vector2(tall * Art.WHOLE.size.x / Art.WHOLE.size.y, tall)
	if won:
		var up := 1.0 if still else clampf(age / 0.9, 0.0, 1.0)
		var tint := Color(up, up, up)
		if show_art and _art.has("won"):
			draw_texture_rect(_art["won"], Rect2(Vector2(size.x * 0.5 - shown.x * 0.5, size.y * 0.02), shown), false, tint)
		var title_y: float = size.y * (0.70 if show_art else 0.40)
		var note_y: float = size.y * (0.785 if show_art else 0.51)
		var choices_y: float = size.y * (0.86 if show_art else 0.64)
		if age > 0.5 or still:
			_word_at(Vector2(size.x * 0.5, title_y), size.y * 0.085, size.x * 0.8)
			var font := UiKit.display_font()
			draw_string(font, Vector2(0, note_y), note, HORIZONTAL_ALIGNMENT_CENTER, size.x, roundi(size.y * 0.032), Woodcut.BONE_COLOR)
		var row_w: float = choices.get_combined_minimum_size().x
		choices.size = Vector2(row_w, choices.get_combined_minimum_size().y)
		choices.position = Vector2(size.x * 0.5 - row_w * 0.5, choices_y)
		choices.modulate.a = 1.0 if still else clampf((age - 0.8) / 0.4, 0.0, 1.0)
		for button: Button in choices.get_children():
			if not button.visible:
				continue
			button.add_theme_font_size_override("font_size", roundi(size.y * 0.042))
			if button.has_focus() and choices.modulate.a > 0.9:
				var r := Rect2(choices.position + button.position, button.size)
				var y := r.end.y - 4.0
				var pts := PackedVector2Array([Vector2(r.position.x + 24, y), Vector2(r.get_center().x, y - 3.0), Vector2(r.end.x - 24, y + 1.0), Vector2(r.get_center().x, y + 4.0)])
				draw_colored_polygon(pts, Woodcut.RED_COLOR)
		return
	var drawn := "angel0" if age < 1.0 else "angel1" if age < 1.2 else "angel2"
	if _art.has(drawn):
		var shake := Vector2.ZERO
		if drawn == "angel2" and age < 1.6 and not still:
			shake = Vector2(sin(_frame * 2.1), cos(_frame * 1.7)) * 9.0
		var grow := 1.0 if drawn != "angel2" else 1.06 - 0.02 * clampf(age - 1.2, 0.0, 1.0)
		var big := shown * grow * (1.0 if drawn == "angel0" else 1.12)
		draw_texture_rect(_art[drawn], Rect2(off + shake + Vector2(size.x * 0.5 - big.x * 0.5, size.y * 0.46 - big.y * 0.5), big), false)
	if age > 1.5:
		# The name stands on its own ground, over whatever feathers hang there.
		_slab(off + Vector2(size.x * 0.5, size.y * 0.915), Vector2(size.y * 0.42, size.y * 0.066), 0.0, Woodcut.INK_COLOR, 11)
		_word_at(off + Vector2(size.x * 0.5, size.y * 0.915), size.y * 0.10, size.y * 0.8)
