extends Control
signal end_here
signal walk_on
const Blocks := preload("res://scripts/modes/endless/church/blocks.gd")
const Pigment := preload("res://scripts/style/enemy_ink.gd")
var kind := ""
var title := ""
var won := false
var modal := false
var age := 0.0
var choices := HBoxContainer.new()

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 65
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(choices)
	choices.add_theme_constant_override("separation", 22)
	for caption: String in ["End here", "Walk on"]:
		var button := Button.new()
		button.text = caption
		button.add_theme_font_override("font", UiKit.display_font())
		button.pressed.connect(_choose.bind(caption == "Walk on"))
		choices.add_child(button)
	choices.set_anchors_and_offsets_preset(PRESET_CENTER)
	choices.grow_horizontal = GROW_DIRECTION_BOTH
	hide()

func arrival(which: String, name_on_plate: String) -> void:
	kind = which
	title = name_on_plate
	won = false
	modal = kind == "archangel"
	age = 0
	choices.hide()
	mouse_filter = MOUSE_FILTER_STOP if modal else MOUSE_FILTER_IGNORE
	if modal:
		get_tree().paused = true
	show()

func victory(name_of_run: String) -> void:
	kind = "archangel"
	title = name_of_run
	age = 0
	modal = true
	won = true
	get_tree().paused = true
	mouse_filter = MOUSE_FILTER_STOP
	choices.show()
	show()
	choices.get_child(0).grab_focus()

func _choose(continue_run: bool) -> void:
	if not won:
		return
	won = false
	_dismiss()
	if continue_run:
		walk_on.emit()
	else:
		end_here.emit()

func _dismiss() -> void:
	hide()
	if modal:
		get_tree().paused = false
	modal = false

func _input(event: InputEvent) -> void:
	if visible and modal and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if not won and age > 0.3:
			_dismiss()
		return
	if visible and modal and not won and age > 0.3 and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		_dismiss()

func _process(delta: float) -> void:
	if not visible or (get_tree().paused and not modal):
		return
	age += delta
	if not won and age >= 3.8:
		_dismiss()
		return
	queue_redraw()

func _draw() -> void:
	var k := size.y / 720
	var span := size if modal else Vector2(286, 234) * k
	var at := size * 0.5 if modal else Vector2(size.x - span.x * 0.46, size.y * 0.4)
	if not modal and not UiKit.reduce_motion():
		at.x += span.x * clampf(maxf(1.0 - floorf(age * 12) / 4, (age - 3.45) * 3), 0, 1)
	draw_set_transform(at)
	var r := span * 0.5
	draw_colored_polygon(PackedVector2Array([Vector2(-r.x, -r.y * 0.97), Vector2(r.x, -r.y), r, Vector2(-r.x * 0.98, r.y * 0.96)]), Woodcut.INK_COLOR)
	var centre := Vector2(0, -span.y * (0.14 if modal else 0.1))
	var stamp := span.y * (0.47 if modal else 0.58)
	if age >= 0.2 or won:
		for i in 18:
			var dir := Vector2.from_angle(i * TAU / 18 + 0.05)
			var base := centre + dir * stamp * 0.4
			var edge := dir.orthogonal() * stamp * 0.037
			draw_colored_polygon(PackedVector2Array([base - edge, centre + dir * stamp * (0.61 + 0.09 * sin(i * 6.7)), base + edge]), Pigment.mark())
		if modal:
			for side: int in [-1, 1]:
				draw_set_transform(at + centre, 0, Vector2(side, 1))
				draw_texture_rect(Blocks.block("wing"), Rect2(stamp * 0.22, -stamp * 0.45, span.x * 0.36, stamp * 0.75), false)
			draw_set_transform(at)
		draw_texture_rect(Blocks.block(kind), Rect2(centre - Vector2.ONE * stamp * 0.5, Vector2.ONE * stamp), false)
	if age > 0.45 or won:
		draw_string(UiKit.display_font(), Vector2(-r.x, span.y * 0.33), title, HORIZONTAL_ALIGNMENT_CENTER, span.x, roundi((36 if modal else 24) * k), Woodcut.BONE_COLOR)
	if won:
		choices.position = size * Vector2(0.5, 0.89) - choices.size * 0.5

