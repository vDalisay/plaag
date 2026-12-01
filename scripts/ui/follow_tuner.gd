## The F7 Follow tuner (dev builds only): one slider per FollowTuning knob,
## applied live to the Colony; Save writes them back to
## res://data/colony/follow_tuning.tres, Reset returns to what was saved.
## Closed, it only listens for F7. Open, the Lead Rat ignores Surge clicks
## over the panel (see has_pointer()).
class_name FollowTuner
extends CanvasLayer

const FILL := Color(0.03, 0.03, 0.03, 0.92)
const EDGE := Color(1, 1, 1, 0.1)
const TEXT := Color(0.86, 0.86, 0.86)
const DIM := Color(0.55, 0.55, 0.55)

var colony: Colony
var _saved := FollowTuning.new()
var _panel: PanelContainer
var _sliders := {}
var _values := {}
var _status: Label
var _status_left := 0.0


func _init(target: Colony = null) -> void:
	colony = target
	layer = 120
	name = "FollowTuner"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	add_to_group("follow_tuner")
	if colony != null and colony.follow_tuning != null:
		_saved.copy_from(colony.follow_tuning)
	_build()
	_panel.visible = false


## True while the open panel is under the mouse (the Lead Rat skips Surge).
func has_pointer() -> bool:
	return _panel != null and _panel.visible and _panel.get_global_rect().has_point(_panel.get_global_mouse_position())


func is_open() -> bool:
	return _panel != null and _panel.visible


func toggle() -> void:
	_panel.visible = not _panel.visible
	if _panel.visible:
		_refresh()


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F7:
		toggle()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _status_left > 0.0:
		_status_left -= delta
		if _status_left <= 0.0:
			_status.text = ""


func _tuning() -> FollowTuning:
	return colony.follow_tuning if colony != null else null


# ---------------------------------------------------------------------- the panel
func _build() -> void:
	_panel = PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = FILL
	box.border_color = EDGE
	box.set_border_width_all(1)
	box.set_corner_radius_all(2)
	box.set_content_margin_all(12)
	_panel.add_theme_stylebox_override("panel", box)
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.offset_left = -372
	_panel.offset_right = -12
	_panel.offset_top = 12
	add_child(_panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	_panel.add_child(rows)
	rows.add_child(_text("Follow  (F7)", TEXT))
	for knob: Array in FollowTuning.KNOBS:
		rows.add_child(_knob_row(knob))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	buttons.add_child(_button("Save", _save))
	buttons.add_child(_button("Reset to saved", _reset))
	_status = _text("", DIM)
	buttons.add_child(_status)
	rows.add_child(buttons)


func _knob_row(knob: Array) -> HBoxContainer:
	var prop: String = knob[0]
	var row := HBoxContainer.new()
	var name_label := _text(prop.replace("_", " "), DIM)
	name_label.custom_minimum_size.x = 110
	row.add_child(name_label)
	var slider := HSlider.new()
	slider.min_value = knob[1]
	slider.max_value = knob[2]
	slider.step = knob[3]
	slider.focus_mode = Control.FOCUS_NONE
	slider.custom_minimum_size.x = 170
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(_on_slider.bind(prop))
	row.add_child(slider)
	var value := _text("", TEXT)
	value.custom_minimum_size.x = 52
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	_sliders[prop] = slider
	_values[prop] = value
	return row


func _text(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	var s := LabelSettings.new()
	s.font_size = 13
	s.font_color = color
	l.label_settings = s
	return l


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_font_size_override("font_size", 13)
	b.pressed.connect(on_press)
	return b


func _refresh() -> void:
	var t := _tuning()
	if t == null:
		return
	for prop: String in _sliders:
		var v := float(t.get(prop))
		(_sliders[prop] as HSlider).set_value_no_signal(v)
		_show_value(prop, v)


func _show_value(prop: String, v: float) -> void:
	(_values[prop] as Label).text = ("%.2f" % v) if v < 10.0 else ("%.1f" % v)


func _on_slider(v: float, prop: String) -> void:
	var t := _tuning()
	if t == null:
		return
	t.set(prop, v)
	_show_value(prop, v)


func _save() -> void:
	var t := _tuning()
	if t == null:
		return
	var err := ResourceSaver.save(t, FollowTuning.DEFAULT_PATH)
	if err == OK:
		_saved.copy_from(t)
	_say("Saved." if err == OK else "Save failed (%d)." % err)


func _reset() -> void:
	var t := _tuning()
	if t == null:
		return
	t.copy_from(_saved)
	_refresh()
	_say("Reset.")


func _say(text: String) -> void:
	_status.text = text
	_status_left = 2.5
