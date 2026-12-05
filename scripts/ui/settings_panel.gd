## The settings page (scenes/ui/settings_panel.tscn), shared by the title and the
## ESC menu: the black page in the title's plain type, one row a setting of the
## Settings autoload, Back, and a Palette group on the right (Ink, Bone, Red, Enemy
## clickable swatches with a small plain SV/H picker, #RRGGBB hex fields, HSV sliders,
## and Reset). Opens and closes behind the Transition's swarm.
##
## The row in focus is bone with the red claw at it; the rest grey. Every change
## goes through Settings.set_value(); Back, B or Esc emits `closed` and frees the
## page (under the swarm). Works while the tree is paused (process_mode always).
##
## The real controls (HSlider, toggle Buttons, hex LineEdits) stand over their rows,
## so keys, pad and mouse work as Godot's own: up / down walk every control, left /
## right move a strip or walk the pigments, accept toggles, opens the colour picker
## or resets, a click or drag sets. Without the Settings autoload the rows show "—"
## and do nothing.
extends Control

signal closed

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const PaletteScript := preload("res://scripts/style/palette.gd")
const SettingsScript := preload("res://scripts/ui/settings.gd")

const MARGIN := 72.0
const NAME_Y := 112.0
const FIRST_Y := 196.0
const LINE := 46.0
const BACK_GAP := 30.0
const SIZE := 23
const NAME_SIZE := 44
const GROUP_SIZE := 28
const VALUE_X := 248.0
const STRIP := 188.0
const BLOCK := 28.0
const BLOCK_GAP := 36.0

const PAL_X := 604.0
const PAL_HEAD_Y := 148.0
const PAL_COL_Y := 178.0
const PAL_FIRST_Y := 216.0
const PAL_LINE := 52.0
const PAL_SWATCH_X := 80.0
const SWATCH := 24.0
const PAL_HEX_X := 114.0
const PAL_HEX_W := 98.0
const HEX_SIZE := 17
const PAL_HSV_X := 228.0
const PAL_STRIP := 90.0
const PAL_STRIP_GAP := 108.0
const PAL_TOGGLE_X := 190.0
const PAL_EXTRA_GAP := 22.0
const PAL_CHANNELS: Array[String] = ["H", "S", "V"]
const PAL_ROWS := [
	["Ink", "palette_ink"],
	["Bone", "palette_bone"],
	["Red", "palette_red"],
	["Enemy", "palette_enemy"],
]

const CH_NONE := -1
const CH_SWATCH := -2
const CH_HEX := -3

const PICKER_SV := 168.0
const PICKER_HUE_W := 20.0
const PICKER_GAP := 10.0
const PICKER_PAD := 10.0
const PICKER_SV_STRIPS := 48
const PICKER_STEP_SV := 0.025
const PICKER_STEP_H := 0.02

const DIM_BONE := Color("#a8977a")
const GROOVE := Color("#3d352d")

var _settings: Node
var _rows: Array[Control] = []        # primary focusable control per visual row
var _keys: Array[String] = []         # setting key, "" for Back, "_reset" for Reset
var _labels: Array[String] = []
var _row_col: Array[int] = []         # 0 = left column, 1 = Palette column
var _row_y: Array[float] = []
var _controls := {}                   # key -> Range / Button
var _choices := {}                    # key -> [word for 0, word for 1]
var _ranges := {}                     # key -> [lo, hi]
var _inks := {}                       # pigment -> Button
var _pal_swatches := {}               # palette key -> Button
var _pal_hexes := {}                  # palette key -> LineEdit
var _pal_sliders := {}                # palette key -> Array[HSlider] (H, S, V)
var _pal_hsv := {}                    # palette key -> Vector3(h, s, v)
var _back: Button
var _reset: Button
var _closing := false
var _page: Node2D
var _half := 640.0
var _focus := 0
var _focus_ink := ""
var _focus_ch := CH_NONE
var _claw_at := 0
var _syncing := false
var _hex_applying := ""

# Small plain SV/H picker, on CanvasLayer 130 (above Palette at 129) so the SV
# square and hue strip show true un-remapped colours while the page remaps live.
var _picker_layer: CanvasLayer
var _picker_backdrop: Control
var _picker_box: Control
var _picker_sv: Control
var _picker_hue: Control
var _picker_key := ""
var _drag_sv := false
var _drag_hue := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiKit.theme()
	_settings = UiKit.settings()
	_page = Node2D.new()
	_page.name = "Page"
	_page.draw.connect(_draw_page)
	add_child(_page)
	_build()
	_lay_out()
	resized.connect(_lay_out)
	_sync()
	if _settings != null and _settings.has_signal("changed"):
		_settings.connect("changed", _sync)
	(func() -> void:
		if not _rows.is_empty():
			_rows[0].grab_focus()).call_deferred()



func _process(_delta: float) -> void:
	if Time.get_ticks_msec() - _claw_at < 200:
		_page.queue_redraw()


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if _picker_key != "":
		if event.is_action_pressed("ui_cancel") or (InputMap.has_action("pause") and event.is_action_pressed("pause")):
			get_viewport().set_input_as_handled()
			_close_picker()
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit:
		var le := focused as LineEdit
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			if _revert_hex_if_dirty(le):
				return
			close()
			return
		if InputMap.has_action("pause") and event.is_action_pressed("pause"):
			var is_letter_key := event is InputEventKey and (event as InputEventKey).keycode != KEY_ESCAPE and (event as InputEventKey).physical_keycode != KEY_ESCAPE
			if not is_letter_key:
				get_viewport().set_input_as_handled()
				if _revert_hex_if_dirty(le):
					return
				close()
		return
	if event.is_action_pressed("ui_cancel") or (InputMap.has_action("pause") and event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close()


## Emits `closed` and frees the page under the swarm (also what Back does).
func close() -> void:
	if _closing:
		return
	_close_picker(false)
	_closing = true
	var shut := func() -> void:
		closed.emit()
		queue_free()
	var t := get_node_or_null("/root/Transition")
	if t == null or not t.call("cover", false, shut):
		shut.call()


# ---------------------------------------------------------------------- building
func _build() -> void:
	var y := FIRST_Y
	_slider_row("Screen shake", "screen_shake", 0.0, 1.0, 0.05, 0, y)
	y += LINE
	_toggle_row("Damage numbers", "damage_numbers", 0, y)
	y += LINE
	_toggle_row("Reduce motion", "reduce_motion", 0, y)
	y += LINE
	_slider_row("HUD size", "hud_scale", 0.8, 1.4, 0.05, 0, y)
	y += LINE
	_toggle_row("Effects", "effects_level", 0, y)
	_choices["effects_level"] = ["Reduced", "Full"]
	y += LINE
	_ink_row("Enemy ink", 0, y)
	y += LINE
	_toggle_row("Boss announcements", "boss_announcements", 0, y)
	y += LINE
	if not OS.has_feature("web"):
		_toggle_row("Fullscreen", "fullscreen", 0, y)
		y += LINE
	y += BACK_GAP
	_back = _plain(Button.new()) as Button
	_back.pressed.connect(close)
	_add_row(_back, "", "Back", 0, y)

	var py := PAL_FIRST_Y
	for spec: Array in PAL_ROWS:
		_palette_row(str(spec[0]), str(spec[1]), py)
		py += PAL_LINE
	py += PAL_EXTRA_GAP
	_reset = _plain(Button.new()) as Button
	_reset.pressed.connect(_reset_palette)
	_add_row(_reset, "_reset", "Reset", 1, py)

	_build_picker()
	_wire_focus()


## Walks every focusable control cleanly on up / down and keeps left / right
## inside sliders, hex fields and pigment blocks.
func _wire_focus() -> void:
	# Ordered list of vertical focus steps; each step is either one Control or
	# an Array of horizontal siblings (Enemy ink pigments).
	var steps: Array = []
	for i in _rows.size():
		var key := _keys[i]
		if key == "enemy_ink":
			steps.append(_inks.values())
		elif _pal_sliders.has(key):
			steps.append([_pal_swatches[key]])
			steps.append([_pal_hexes[key]])
			var sliders: Array = _pal_sliders[key]
			for sl: HSlider in sliders:
				steps.append([sl])
		else:
			steps.append([_rows[i]])
	var n := steps.size()
	var first_pal: Control = _pal_swatches.get("palette_ink", null) as Control
	var first_left: Control = _rows[0] if not _rows.is_empty() else null
	for s in n:
		var cur_group: Array = steps[s]
		var prev_ctrl: Control = (steps[posmod(s - 1, n)] as Array)[0] as Control
		var next_ctrl: Control = (steps[posmod(s + 1, n)] as Array)[0] as Control
		for c: Control in cur_group:
			c.focus_neighbor_top = c.get_path_to(prev_ctrl)
			c.focus_neighbor_bottom = c.get_path_to(next_ctrl)
			c.focus_previous = c.focus_neighbor_top
			c.focus_next = c.focus_neighbor_bottom
			if c is Button and cur_group.size() == 1:
				var swatch_key := _swatch_key_of(c)
				if swatch_key != "":
					var hex_ctrl: Control = _pal_hexes.get(swatch_key, c) as Control
					c.focus_neighbor_left = c.get_path_to(first_left) if first_left != null else c.get_path_to(c)
					c.focus_neighbor_right = c.get_path_to(hex_ctrl)
				elif c == _reset:
					c.focus_neighbor_left = c.get_path_to(_back)
					c.focus_neighbor_right = c.get_path_to(c)
				else:
					c.focus_neighbor_left = c.get_path_to(c)
					c.focus_neighbor_right = c.get_path_to(first_pal) if first_pal != null else c.get_path_to(c)


func _swatch_key_of(c: Control) -> String:
	for k: String in _pal_swatches:
		if _pal_swatches[k] == c:
			return k
	return ""


## A control that draws nothing of its own: the page draws the row.
func _plain(c: Control) -> Control:
	c.focus_mode = Control.FOCUS_ALL
	c.modulate = Color(1, 1, 1, 0)
	if c is Button:
		(c as Button).flat = true
		(c as Button).text = ""
		for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			c.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	c.mouse_entered.connect(func() -> void:
		if not _closing and _picker_key == "":
			c.grab_focus())
	add_child(c)
	return c


## Plain borderless hex input drawn directly on the dark page.
func _plain_hex(key: String, row: int) -> LineEdit:
	var le := LineEdit.new()
	le.focus_mode = Control.FOCUS_ALL
	le.flat = true
	le.max_length = 7
	le.context_menu_enabled = false
	le.select_all_on_focus = true
	le.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var empty := StyleBoxEmpty.new()
	for style in ["normal", "focus", "read_only"]:
		le.add_theme_stylebox_override(style, empty)
	le.add_theme_font_override("font", UiKit.body_font())
	le.add_theme_font_size_override("font_size", HEX_SIZE)
	le.add_theme_color_override("font_color", DIM_BONE)
	le.add_theme_color_override("font_uneditable_color", MenuArt.GREY_COLOR)
	le.add_theme_color_override("font_selected_color", MenuArt.BONE_COLOR)
	le.add_theme_color_override("caret_color", MenuArt.RED_COLOR)
	le.add_theme_color_override("selection_color", Color(MenuArt.RED_COLOR, 0.45))
	le.focus_entered.connect(_on_focus.bind(row, "", CH_HEX))
	le.focus_exited.connect(_on_hex_commit.bind(key, le))
	le.text_changed.connect(_on_hex_changed.bind(key))
	le.text_submitted.connect(func(_t: String) -> void: _on_hex_commit(key, le))
	add_child(le)
	return le


func _add_row(c: Control, key: String, text: String, col: int, y: float) -> void:
	var row := _rows.size()
	_rows.append(c)
	_keys.append(key)
	_labels.append(text)
	_row_col.append(col)
	_row_y.append(y)
	c.focus_entered.connect(_on_focus.bind(row, "", -1))


func _slider_row(text: String, key: String, lo: float, hi: float, step: float, col: int, y: float) -> void:
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	_plain(s)
	s.value_changed.connect(func(v: float) -> void: _apply(key, v))
	_controls[key] = s
	_ranges[key] = [lo, hi]
	_add_row(s, key, text, col, y)


func _toggle_row(text: String, key: String, col: int, y: float) -> void:
	var b := _plain(Button.new()) as Button
	b.toggle_mode = true
	b.toggled.connect(func(on: bool) -> void: _apply(key, (1 if on else 0) if _choices.has(key) else on))
	_controls[key] = b
	_add_row(b, key, text, col, y)


## The pigments of Endless, a block of each; the chosen one's name beside them.
func _ink_row(text: String, col: int, y: float) -> void:
	var first: Button
	var row := _rows.size()
	var prev: Button
	for key: String in EnemyInk.INKS:
		var b := _plain(Button.new()) as Button
		b.tooltip_text = EnemyInk.INKS[key][0]
		b.pressed.connect(_apply.bind("enemy_ink", key))
		b.focus_entered.connect(_on_focus.bind(row, key, -1))
		_inks[key] = b
		if prev != null:
			b.focus_neighbor_left = b.get_path_to(prev)
			prev.focus_neighbor_right = prev.get_path_to(b)
		else:
			first = b
		prev = b
	first.focus_neighbor_left = first.get_path_to(first)
	prev.focus_neighbor_right = prev.get_path_to(prev)
	_rows.append(first)
	_keys.append("enemy_ink")
	_labels.append(text)
	_row_col.append(col)
	_row_y.append(y)


## One palette colour row: clickable swatch (opens SV/H picker), #RRGGBB hex field,
## and H, S, V sliders in the same plain dark style.
func _palette_row(text: String, key: String, y: float) -> void:
	var row := _rows.size()
	var swatch := _plain(Button.new()) as Button
	swatch.focus_entered.connect(_on_focus.bind(row, "", CH_SWATCH))
	swatch.pressed.connect(_toggle_picker.bind(key))
	_pal_swatches[key] = swatch

	var hex := _plain_hex(key, row)
	_pal_hexes[key] = hex

	var sliders: Array[HSlider] = []
	var steps := [0.005, 0.01, 0.01]
	for ch in 3:
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = float(steps[ch])
		_plain(s)
		s.focus_entered.connect(_on_focus.bind(row, "", ch))
		s.value_changed.connect(_on_palette_slider.bind(key, ch))
		sliders.append(s)
	_pal_sliders[key] = sliders
	_rows.append(swatch)
	_keys.append(key)
	_labels.append(text)
	_row_col.append(1)
	_row_y.append(y)


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	_page.scale = Vector2(k, k)
	_page.position = Vector2(size.x * 0.5, 0.0)
	_half = size.x * 0.5 / k
	var x0 := -_half + MARGIN
	var xp := x0 + PAL_X
	var hex_font_px := maxi(10, roundi(HEX_SIZE * k))
	for i in _rows.size():
		var y := _row_y[i]
		var key := _keys[i]
		if _row_col[i] == 1:
			if _pal_sliders.has(key):
				var swatch: Control = _pal_swatches[key] as Control
				_place(swatch, Rect2(xp + PAL_SWATCH_X - 4.0, y - SWATCH - 2.0, SWATCH + 8.0, SWATCH + 10.0), k)
				var hex: LineEdit = _pal_hexes[key] as LineEdit
				hex.add_theme_font_size_override("font_size", hex_font_px)
				_place(hex, Rect2(xp + PAL_HEX_X, y - 21.0, PAL_HEX_W, 28.0), k)
				var sliders: Array = _pal_sliders[key]
				for ch in 3:
					var sx := xp + PAL_HSV_X + ch * PAL_STRIP_GAP
					_place(sliders[ch] as Control, Rect2(sx - 6.0, y - 26.0, PAL_STRIP + 12.0, 38.0), k)
			elif key == "_reset":
				_place(_rows[i], Rect2(xp - 40.0, y - 30.0, 180.0, LINE), k)
			else:
				_place(_rows[i], Rect2(xp - 40.0, y - 30.0, 320.0, LINE), k)
			continue
		var r := Rect2(x0 - 40.0, y - 30.0, VALUE_X + 160.0, LINE)
		if key == "enemy_ink":
			var j := 0
			for ink: String in _inks:
				_place(_inks[ink] as Control, Rect2(x0 + VALUE_X + j * BLOCK_GAP - 4.0, y - 26.0, BLOCK + 8.0, BLOCK + 12.0), k)
				j += 1
			continue
		if _controls.get(key) is Range:
			r = Rect2(x0 + VALUE_X - 8.0, y - 26.0, STRIP + 16.0, 38.0)
		_place(_rows[i], r, k)
	if _picker_key != "":
		_position_picker()
	_page.queue_redraw()


func _place(c: Control, r: Rect2, k: float) -> void:
	c.position = Vector2(r.position.x * k + size.x * 0.5, r.position.y * k)
	c.size = r.size * k


func _on_focus(row: int, ink: String, ch: int) -> void:
	if row != _focus:
		_claw_at = Time.get_ticks_msec()
	_focus = row
	_focus_ink = ink
	_focus_ch = ch
	_update_hex_colors()
	_page.queue_redraw()


func _update_hex_colors() -> void:
	var focus_key := _keys[_focus] if _focus >= 0 and _focus < _keys.size() else ""
	for key: String in _pal_hexes:
		var le: LineEdit = _pal_hexes[key] as LineEdit
		var col := MenuArt.BONE_COLOR if (key == focus_key and _focus_ch == CH_HEX) else (DIM_BONE if key == focus_key else MenuArt.GREY_COLOR)
		le.add_theme_color_override("font_color", col)


# ---------------------------------------------------------------------- values
func _value(key: String) -> Variant:
	if _settings == null or not key in _settings:
		return null
	return _settings.get(key)


func _sync() -> void:
	if _syncing:
		return
	_syncing = true
	var chosen: Variant = _value("enemy_ink")
	for key: String in _inks:
		(_inks[key] as Button).disabled = chosen == null
	for key: String in _controls:
		var v: Variant = _value(key)
		var c: Control = _controls[key]
		if c is Range:
			var r := c as Range
			r.set_value_no_signal(float(v) if v != null else r.min_value)
			r.editable = v != null
		elif c is Button:
			var b := c as Button
			b.set_pressed_no_signal(bool(v) if v != null else false)
			b.disabled = v == null
	for key: String in _pal_sliders:
		var v: Variant = _value(key)
		var sliders: Array = _pal_sliders[key]
		var swatch: Button = _pal_swatches[key] as Button
		var hex: LineEdit = _pal_hexes[key] as LineEdit
		if v is Color:
			var c := v as Color
			var cur: Vector3 = _pal_hsv.get(key, Vector3(c.h, c.s, c.v))
			var h := c.h if (c.s > 0.001 and c.v > 0.001) else cur.x
			var s := c.s if c.v > 0.001 else cur.y
			var val := c.v
			_pal_hsv[key] = Vector3(h, s, val)
			(sliders[0] as HSlider).set_value_no_signal(h)
			(sliders[1] as HSlider).set_value_no_signal(s)
			(sliders[2] as HSlider).set_value_no_signal(val)
			for sl: HSlider in sliders:
				sl.editable = true
			swatch.disabled = false
			hex.editable = true
			hex.visible = true
			if _hex_applying != key:
				var formatted := SettingsScript.format_hex(c)
				if hex.text != formatted:
					hex.text = formatted
		else:
			for sl: HSlider in sliders:
				sl.set_value_no_signal(0.0)
				sl.editable = false
			swatch.disabled = true
			hex.editable = false
			hex.visible = false
	if _reset != null:
		_reset.disabled = _settings == null
	_update_hex_colors()
	_syncing = false
	if _picker_key != "":
		_redraw_picker()
	_page.queue_redraw()


func _apply(key: String, v: Variant) -> void:
	if _settings == null or not _settings.has_method("set_value"):
		return
	_settings.call("set_value", key, v)
	_sync()


func _on_palette_slider(val: float, key: String, channel: int) -> void:
	var cur: Vector3 = _pal_hsv.get(key, Vector3.ZERO)
	if channel == 0:
		cur.x = val
	elif channel == 1:
		cur.y = val
	else:
		cur.z = val
	_pal_hsv[key] = cur
	_apply(key, Color.from_hsv(cur.x, cur.y, cur.z, 1.0))


func _on_hex_changed(new_text: String, key: String) -> void:
	if _syncing:
		return
	var parsed: Variant = SettingsScript.parse_hex(new_text)
	if parsed is Color:
		var c := parsed as Color
		_hex_applying = key
		_pal_hsv[key] = Vector3(c.h, c.s, c.v)
		_apply(key, c)
		_hex_applying = ""


func _on_hex_commit(key: String, le: LineEdit) -> void:
	if _syncing:
		return
	var parsed: Variant = SettingsScript.parse_hex(le.text)
	if parsed is Color:
		var c := parsed as Color
		_pal_hsv[key] = Vector3(c.h, c.s, c.v)
		_apply(key, c)
		le.text = SettingsScript.format_hex(c)
	else:
		var cur: Variant = _value(key)
		if cur is Color:
			le.text = SettingsScript.format_hex(cur as Color)


## If the focused hex field holds unapplied or invalid edits, reverts it and returns true.
func _revert_hex_if_dirty(le: LineEdit) -> bool:
	for key: String in _pal_hexes:
		if _pal_hexes[key] == le:
			var cur: Variant = _value(key)
			if cur is Color:
				var expected := SettingsScript.format_hex(cur as Color)
				if le.text != expected:
					le.text = expected
					return true
			return false
	return false


func _reset_palette() -> void:
	_pal_hsv.clear()
	var pal := get_node_or_null("/root/Palette")
	if pal != null and pal.has_method("reset_to_defaults"):
		pal.call("reset_to_defaults")
	elif _settings != null and _settings.has_method("set_palette"):
		_settings.call("set_palette", PaletteScript.DEFAULT_INK, PaletteScript.DEFAULT_BONE, PaletteScript.DEFAULT_RED, EnemyInk.bright())
	_sync()


# ---------------------------------------------------------------------- colour picker
func _build_picker() -> void:
	_picker_layer = CanvasLayer.new()
	_picker_layer.name = "PalettePickerLayer"
	_picker_layer.layer = PaletteScript.LAYER + 1
	_picker_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_picker_layer.visible = false
	add_child(_picker_layer)

	_picker_backdrop = Control.new()
	_picker_backdrop.name = "Backdrop"
	_picker_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picker_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_picker_backdrop.gui_input.connect(_on_backdrop_input)
	_picker_layer.add_child(_picker_backdrop)

	_picker_box = Control.new()
	_picker_box.name = "PickerBox"
	_picker_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_picker_box.draw.connect(_draw_picker_box)
	_picker_backdrop.add_child(_picker_box)

	_picker_sv = Control.new()
	_picker_sv.name = "SvSquare"
	_picker_sv.focus_mode = Control.FOCUS_ALL
	_picker_sv.mouse_filter = Control.MOUSE_FILTER_STOP
	_picker_sv.draw.connect(_draw_picker_sv)
	_picker_sv.gui_input.connect(_on_sv_input)
	_picker_sv.focus_entered.connect(_redraw_picker)
	_picker_sv.focus_exited.connect(_redraw_picker)
	_picker_box.add_child(_picker_sv)

	_picker_hue = Control.new()
	_picker_hue.name = "HueStrip"
	_picker_hue.focus_mode = Control.FOCUS_ALL
	_picker_hue.mouse_filter = Control.MOUSE_FILTER_STOP
	_picker_hue.draw.connect(_draw_picker_hue)
	_picker_hue.gui_input.connect(_on_hue_input)
	_picker_hue.focus_entered.connect(_redraw_picker)
	_picker_hue.focus_exited.connect(_redraw_picker)
	_picker_box.add_child(_picker_hue)

	# Keep focus contained inside the picker while it is open.
	_picker_sv.focus_neighbor_left = _picker_sv.get_path_to(_picker_sv)
	_picker_sv.focus_neighbor_right = _picker_sv.get_path_to(_picker_sv)
	_picker_sv.focus_neighbor_top = _picker_sv.get_path_to(_picker_sv)
	_picker_sv.focus_neighbor_bottom = _picker_sv.get_path_to(_picker_sv)
	_picker_sv.focus_next = _picker_sv.get_path_to(_picker_hue)
	_picker_sv.focus_previous = _picker_sv.get_path_to(_picker_hue)

	_picker_hue.focus_neighbor_left = _picker_hue.get_path_to(_picker_sv)
	_picker_hue.focus_neighbor_right = _picker_hue.get_path_to(_picker_hue)
	_picker_hue.focus_neighbor_top = _picker_hue.get_path_to(_picker_hue)
	_picker_hue.focus_neighbor_bottom = _picker_hue.get_path_to(_picker_hue)
	_picker_hue.focus_next = _picker_hue.get_path_to(_picker_sv)
	_picker_hue.focus_previous = _picker_hue.get_path_to(_picker_sv)


func _toggle_picker(key: String) -> void:
	if _picker_key == key:
		_close_picker()
		return
	if _value(key) == null:
		return
	_picker_key = key
	_drag_sv = false
	_drag_hue = false
	_picker_layer.visible = true
	_position_picker()
	_redraw_picker()
	_picker_sv.grab_focus()
	_page.queue_redraw()


func _close_picker(refocus := true) -> void:
	if _picker_key == "":
		return
	var prev_key := _picker_key
	_picker_key = ""
	_drag_sv = false
	_drag_hue = false
	if _picker_layer != null:
		_picker_layer.visible = false
	if refocus and not _closing and _pal_swatches.has(prev_key):
		(_pal_swatches[prev_key] as Control).grab_focus()
	_page.queue_redraw()


func _position_picker() -> void:
	if _picker_key == "" or not _pal_swatches.has(_picker_key):
		return
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	var pad := PICKER_PAD * k
	var sv_sz := PICKER_SV * k
	var gap := PICKER_GAP * k
	var hue_w := PICKER_HUE_W * k
	var box_w := pad * 2.0 + sv_sz + gap + hue_w
	var box_h := pad * 2.0 + sv_sz
	var sr := (_pal_swatches[_picker_key] as Control).get_global_rect()
	var vp := get_viewport_rect().size
	var px := clampf(sr.position.x, 8.0 * k, maxf(8.0 * k, vp.x - box_w - 8.0 * k))
	var py := sr.end.y + 8.0 * k
	if py + box_h > vp.y - 8.0 * k:
		py = sr.position.y - box_h - 8.0 * k
	py = clampf(py, 8.0 * k, maxf(8.0 * k, vp.y - box_h - 8.0 * k))
	_picker_box.position = Vector2(px, py)
	_picker_box.size = Vector2(box_w, box_h)
	_picker_sv.position = Vector2(pad, pad)
	_picker_sv.size = Vector2(sv_sz, sv_sz)
	_picker_hue.position = Vector2(pad + sv_sz + gap, pad)
	_picker_hue.size = Vector2(hue_w, sv_sz)


func _redraw_picker() -> void:
	if _picker_box != null and _picker_layer != null and _picker_layer.visible:
		_picker_box.queue_redraw()
		_picker_sv.queue_redraw()
		_picker_hue.queue_redraw()


func _live_color(slot: String, fallback: Color) -> Color:
	var pal := get_node_or_null("/root/Palette")
	if pal != null and pal.has_method("target_color"):
		return pal.call("target_color", slot) as Color
	var v: Variant = _value(slot)
	return v as Color if v is Color else fallback


func _apply_picker_hsv(h: float, s: float, v: float) -> void:
	if _picker_key == "":
		return
	var hsv := Vector3(clampf(h, 0.0, 1.0), clampf(s, 0.0, 1.0), clampf(v, 0.0, 1.0))
	_pal_hsv[_picker_key] = hsv
	_apply(_picker_key, Color.from_hsv(hsv.x, hsv.y, hsv.z, 1.0))


func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_picker_backdrop.accept_event()
		_close_picker()


func _set_sv_from_pos(pos: Vector2) -> void:
	var sz := _picker_sv.size
	if sz.x <= 0.0 or sz.y <= 0.0:
		return
	var cur: Vector3 = _pal_hsv.get(_picker_key, Vector3.ZERO)
	_apply_picker_hsv(cur.x, clampf(pos.x / sz.x, 0.0, 1.0), clampf(1.0 - pos.y / sz.y, 0.0, 1.0))


func _set_hue_from_pos(pos: Vector2) -> void:
	var sz := _picker_hue.size
	if sz.y <= 0.0:
		return
	var cur: Vector3 = _pal_hsv.get(_picker_key, Vector3.ZERO)
	_apply_picker_hsv(clampf(pos.y / sz.y, 0.0, 1.0), cur.y, cur.z)


func _on_sv_input(event: InputEvent) -> void:
	if _picker_key == "":
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_drag_sv = mb.pressed
			if mb.pressed:
				_picker_sv.grab_focus()
				_set_sv_from_pos(mb.position)
			_picker_sv.accept_event()
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _drag_sv and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_set_sv_from_pos(mm.position)
			_picker_sv.accept_event()
		return
	var cur: Vector3 = _pal_hsv.get(_picker_key, Vector3.ZERO)
	if event.is_action_pressed("ui_left", true):
		_apply_picker_hsv(cur.x, cur.y - PICKER_STEP_SV, cur.z)
		_picker_sv.accept_event()
	elif event.is_action_pressed("ui_right", true):
		_apply_picker_hsv(cur.x, cur.y + PICKER_STEP_SV, cur.z)
		_picker_sv.accept_event()
	elif event.is_action_pressed("ui_up", true):
		_apply_picker_hsv(cur.x, cur.y, cur.z + PICKER_STEP_SV)
		_picker_sv.accept_event()
	elif event.is_action_pressed("ui_down", true):
		_apply_picker_hsv(cur.x, cur.y, cur.z - PICKER_STEP_SV)
		_picker_sv.accept_event()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_focus_next"):
		_picker_hue.grab_focus()
		_picker_sv.accept_event()


func _on_hue_input(event: InputEvent) -> void:
	if _picker_key == "":
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_drag_hue = mb.pressed
			if mb.pressed:
				_picker_hue.grab_focus()
				_set_hue_from_pos(mb.position)
			_picker_hue.accept_event()
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _drag_hue and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_set_hue_from_pos(mm.position)
			_picker_hue.accept_event()
		return
	var cur: Vector3 = _pal_hsv.get(_picker_key, Vector3.ZERO)
	if event.is_action_pressed("ui_up", true):
		_apply_picker_hsv(fposmod(cur.x - PICKER_STEP_H, 1.0), cur.y, cur.z)
		_picker_hue.accept_event()
	elif event.is_action_pressed("ui_down", true):
		_apply_picker_hsv(fposmod(cur.x + PICKER_STEP_H, 1.0), cur.y, cur.z)
		_picker_hue.accept_event()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_focus_prev"):
		_picker_sv.grab_focus()
		_picker_hue.accept_event()
	elif event.is_action_pressed("ui_accept"):
		_close_picker()
		_picker_hue.accept_event()


func _draw_picker_box() -> void:
	var ink := _live_color("palette_ink", PaletteScript.DEFAULT_INK)
	var bone := _live_color("palette_bone", PaletteScript.DEFAULT_BONE)
	var rim := ink.lerp(bone, 0.35)
	var r := Rect2(Vector2.ZERO, _picker_box.size)
	_picker_box.draw_rect(r, ink, true)
	_picker_box.draw_rect(r, rim, false, 1.0)


func _draw_picker_sv() -> void:
	if _picker_key == "":
		return
	var sz := _picker_sv.size
	var hsv: Vector3 = _pal_hsv.get(_picker_key, Vector3.ZERO)
	var black := Color(0.0, 0.0, 0.0, 1.0)
	for i in PICKER_SV_STRIPS:
		var s0 := float(i) / float(PICKER_SV_STRIPS)
		var s1 := float(i + 1) / float(PICKER_SV_STRIPS)
		var x0 := s0 * sz.x
		var x1 := s1 * sz.x
		var c0 := Color.from_hsv(hsv.x, s0, 1.0, 1.0)
		var c1 := Color.from_hsv(hsv.x, s1, 1.0, 1.0)
		_picker_sv.draw_polygon(
			PackedVector2Array([Vector2(x0, 0.0), Vector2(x1, 0.0), Vector2(x1, sz.y), Vector2(x0, sz.y)]),
			PackedColorArray([c0, c1, black, black]))
	var rim := _live_color("palette_red", PaletteScript.DEFAULT_RED) if _picker_sv.has_focus() else _live_color("palette_ink", PaletteScript.DEFAULT_INK).lerp(_live_color("palette_bone", PaletteScript.DEFAULT_BONE), 0.3)
	_picker_sv.draw_rect(Rect2(Vector2.ZERO, sz), rim, false, 1.0)
	var cur := Vector2(clampf(hsv.y, 0.0, 1.0) * sz.x, (1.0 - clampf(hsv.z, 0.0, 1.0)) * sz.y)
	_picker_sv.draw_rect(Rect2(cur - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), Color.BLACK, false, 2.0)
	_picker_sv.draw_rect(Rect2(cur - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color.WHITE, false, 1.0)


func _draw_picker_hue() -> void:
	if _picker_key == "":
		return
	var sz := _picker_hue.size
	var hsv: Vector3 = _pal_hsv.get(_picker_key, Vector3.ZERO)
	for i in 6:
		var h0 := float(i) / 6.0
		var h1 := float(i + 1) / 6.0
		var y0 := h0 * sz.y
		var y1 := h1 * sz.y
		var c0 := Color.from_hsv(h0, 1.0, 1.0, 1.0)
		var c1 := Color.from_hsv(h1, 1.0, 1.0, 1.0)
		_picker_hue.draw_polygon(
			PackedVector2Array([Vector2(0.0, y0), Vector2(sz.x, y0), Vector2(sz.x, y1), Vector2(0.0, y1)]),
			PackedColorArray([c0, c0, c1, c1]))
	var rim := _live_color("palette_red", PaletteScript.DEFAULT_RED) if _picker_hue.has_focus() else _live_color("palette_ink", PaletteScript.DEFAULT_INK).lerp(_live_color("palette_bone", PaletteScript.DEFAULT_BONE), 0.3)
	_picker_hue.draw_rect(Rect2(Vector2.ZERO, sz), rim, false, 1.0)
	var hy := clampf(hsv.x, 0.0, 1.0) * sz.y
	_picker_hue.draw_line(Vector2(-1.0, hy), Vector2(sz.x + 1.0, hy), Color.BLACK, 3.0)
	_picker_hue.draw_line(Vector2(0.0, hy), Vector2(sz.x, hy), Color.WHITE, 1.0)


func _source_swatch(key: String) -> Color:
	var pal := get_node_or_null("/root/Palette")
	if pal != null and pal.has_method("source_color"):
		return pal.call("source_color", key) as Color
	match key:
		"palette_ink":
			return MenuArt.INK_COLOR
		"palette_bone":
			return MenuArt.BONE_COLOR
		"palette_red":
			return MenuArt.RED_COLOR
		"palette_enemy":
			return EnemyInk.bright()
	return MenuArt.INK_COLOR


# ---------------------------------------------------------------------- the page
func _draw_page() -> void:
	var p := _page
	var font := UiKit.body_font()
	p.draw_rect(Rect2(-_half - 20.0, -20.0, _half * 2.0 + 40.0, 760.0), MenuArt.INK_COLOR)
	var x0 := -_half + MARGIN
	var xp := x0 + PAL_X
	p.draw_string(font, Vector2(x0, NAME_Y), "Settings", HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, MenuArt.BONE_COLOR)
	p.draw_string(font, Vector2(xp, PAL_HEAD_Y), "Palette", HORIZONTAL_ALIGNMENT_LEFT, -1, GROUP_SIZE, MenuArt.BONE_COLOR)
	var focus_in_pal_sliders := _focus >= 0 and _focus < _keys.size() and _pal_sliders.has(_keys[_focus])
	var hex_hc := MenuArt.BONE_COLOR if (focus_in_pal_sliders and _focus_ch == CH_HEX) else MenuArt.GREY_COLOR
	p.draw_string(font, Vector2(xp + PAL_HEX_X, PAL_COL_Y), "#", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, hex_hc)
	for ch in 3:
		var hc := MenuArt.BONE_COLOR if (focus_in_pal_sliders and _focus_ch == ch) else MenuArt.GREY_COLOR
		p.draw_string(font, Vector2(xp + PAL_HSV_X + ch * PAL_STRIP_GAP, PAL_COL_Y), PAL_CHANNELS[ch], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, hc)

	for i in _rows.size():
		var y := _row_y[i]
		var key := _keys[i]
		var on := i == _focus
		var col := MenuArt.BONE_COLOR if on else MenuArt.GREY_COLOR
		var rx := xp if _row_col[i] == 1 else x0
		p.draw_string(font, Vector2(rx, y), _labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, col)
		if key == "" or key == "_reset":
			continue
		if _pal_sliders.has(key):
			_draw_palette_row(p, font, xp, y, key, on, i)
			continue
		var vx := (xp + PAL_TOGGLE_X) if _row_col[i] == 1 else (x0 + VALUE_X)
		var v: Variant = _value(key)
		if v == null:
			p.draw_string(font, Vector2(vx, y), "—", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.GREY_COLOR)
		elif key == "enemy_ink":
			_draw_inks(p, font, vx, y, str(v), on)
		elif _ranges.has(key):
			var lo: float = _ranges[key][0]
			var hi: float = _ranges[key][1]
			_draw_strip(p, vx, y - 9.0, clampf((float(v) - lo) / (hi - lo), 0.0, 1.0), on, i, STRIP)
			p.draw_string(font, Vector2(vx + STRIP + 18.0, y), "%d%%" % roundi(float(v) * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE - 4, col)
		else:
			var word := "On" if bool(v) else "Off"
			if _choices.has(key):
				word = str(_choices[key][1 if bool(v) else 0])
			var lit := bool(v)
			p.draw_string(font, Vector2(vx, y), word, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.BONE_COLOR if lit and on else (DIM_BONE if lit else MenuArt.GREY_COLOR))

	# the claw at the row in focus: one cut, then three
	if _focus >= 0 and _focus < _row_y.size():
		var cuts := 1 if Time.get_ticks_msec() - _claw_at < 90 and not UiKit.reduce_motion() else 3
		var cx := (xp if _row_col[_focus] == 1 else x0) - 40.0
		var cy := _row_y[_focus]
		for j in cuts:
			var a := Vector2(cx + j * 7.0, cy - 25.0 + j * 1.5)
			var b := a + Vector2(14.0, 19.0)
			var n := (b - a).normalized().orthogonal() * (1.9 - j * 0.3)
			p.draw_colored_polygon(PackedVector2Array([a - n * 0.3, a + n, b]), MenuArt.RED_COLOR)


## One palette colour row: hand-cut swatch (drawn in the source ink so the
## full-screen remap prints the live target colour without double-mapping),
## hex underline, and three HSV strips.
func _draw_palette_row(p: Node2D, font: Font, x: float, y: float, key: String, on: bool, salt: int) -> void:
	var v: Variant = _value(key)
	if v == null:
		p.draw_string(font, Vector2(x + PAL_HEX_X, y), "—", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.GREY_COLOR)
		return
	var sx := x + PAL_SWATCH_X
	var center := Vector2(sx + SWATCH * 0.5, y - SWATCH * 0.5 + 2.0)
	var swatch_on := (on and _focus_ch == CH_SWATCH) or _picker_key == key
	_draw_swatch(p, center, SWATCH * 0.5, _source_swatch(key), swatch_on or on, salt)
	if swatch_on:
		var smid := sx + SWATCH * 0.5
		p.draw_colored_polygon(PackedVector2Array([
			Vector2(smid - 8.0, y + 7.5),
			Vector2(smid + 8.0, y + 6.5),
			Vector2(smid, y + 11.5),
		]), MenuArt.RED_COLOR)
	var hx := x + PAL_HEX_X
	var hex_on := on and _focus_ch == CH_HEX
	p.draw_line(Vector2(hx, y + 5.0), Vector2(hx + PAL_HEX_W - 8.0, y + 5.0), MenuArt.BONE_COLOR if hex_on else GROOVE, 1.5)
	if hex_on:
		var hmid := hx + (PAL_HEX_W - 8.0) * 0.5
		p.draw_colored_polygon(PackedVector2Array([
			Vector2(hmid - 9.0, y + 7.5),
			Vector2(hmid + 9.0, y + 6.5),
			Vector2(hmid, y + 11.5),
		]), MenuArt.RED_COLOR)
	var hsv: Vector3 = _pal_hsv.get(key, Vector3.ZERO)
	var vals := [hsv.x, hsv.y, hsv.z]
	for ch in 3:
		var ch_on := on and _focus_ch == ch
		var bx := x + PAL_HSV_X + ch * PAL_STRIP_GAP
		_draw_strip(p, bx, y - 9.0, clampf(float(vals[ch]), 0.0, 1.0), ch_on, salt * 3 + ch, PAL_STRIP)
		if ch_on:
			var mid := bx + PAL_STRIP * 0.5
			p.draw_colored_polygon(PackedVector2Array([
				Vector2(mid - 10.0, y + 7.5),
				Vector2(mid + 10.0, y + 6.5),
				Vector2(mid, y + 11.5),
			]), MenuArt.RED_COLOR)


## Plain hand-cut swatch block with a thin hairline rim so the Ink swatch reads on black.
func _draw_swatch(p: Node2D, c: Vector2, h: float, swatch_color: Color, on: bool, salt: int) -> void:
	var jit := [Vector2(1.1, 0.4), Vector2(-0.8, 1.0), Vector2(-1.2, -0.5), Vector2(0.8, -0.9)]
	var corners := [Vector2(-1.0, -1.0), Vector2(1.0, -0.93), Vector2(0.96, 1.0), Vector2(-1.02, 0.97)]
	var rim := PackedVector2Array()
	var fill := PackedVector2Array()
	for k in 4:
		var jv: Vector2 = jit[(k + salt) % 4]
		var cv: Vector2 = corners[k]
		rim.append(c + cv * (h + 1.6) + jv)
		fill.append(c + cv * h + jv)
	p.draw_colored_polygon(rim, DIM_BONE if on else MenuArt.GREY_COLOR)
	p.draw_colored_polygon(fill, swatch_color)


## A strip cut in the black: a dark groove the whole way, bone gouged up to the
## value, a bone notch standing at it. Uneven, as a knife leaves it.
func _draw_strip(p: Node2D, x: float, y: float, t: float, on: bool, salt: int, width: float = STRIP) -> void:
	var groove := PackedVector2Array()
	var under := PackedVector2Array()
	var n := 14
	for k in n + 1:
		var u := float(k) / float(n)
		var wob := 0.7 * sin(u * 23.0 + salt * 1.9) + 0.4 * sin(u * 51.0 + salt)
		groove.append(Vector2(x + width * u, y - 1.3 + wob * 0.6))
		under.append(Vector2(x + width * u, y + 1.4 + wob * 0.5))
	under.reverse()
	groove.append_array(under)
	p.draw_colored_polygon(groove, MenuArt.GREY_COLOR if on else GROOVE)
	var end := x + width * t
	var lit := MenuArt.BONE_COLOR if on else DIM_BONE
	if t > 0.0:
		p.draw_colored_polygon(PackedVector2Array([Vector2(x - 1.0, y - 2.6), Vector2(lerpf(x, end, 0.5), y - 3.2), Vector2(end, y - 2.4),
			Vector2(end + 1.5, y + 2.8), Vector2(lerpf(x, end, 0.4), y + 3.3), Vector2(x - 1.5, y + 2.5)]), lit)
	p.draw_colored_polygon(PackedVector2Array([Vector2(end - 2.6, y - 11.0), Vector2(end + 2.2, y - 10.0), Vector2(end + 3.0, y + 10.5), Vector2(end - 1.8, y + 11.5)]), lit)


## The pigments: a hand-cut block of each in its colour on black, the chosen one
## standing on a bone sliver, the one in focus marked with a red cut under it.
func _draw_inks(p: Node2D, font: Font, x: float, y: float, chosen: String, on: bool) -> void:
	var jit := [Vector2(1.5, 0.5), Vector2(-1.0, 1.4), Vector2(-1.8, -0.6), Vector2(1.0, -1.2)]
	var j := 0
	for key: String in EnemyInk.INKS:
		var bx := x + j * BLOCK_GAP
		var s := 1.0 if key == chosen else 0.8
		var c := Vector2(bx + BLOCK * 0.5, y - BLOCK * 0.5 + 2.0)
		var h := BLOCK * 0.5 * s
		var corners := [Vector2(-h, -h), Vector2(h, -h * 0.92), Vector2(h * 0.95, h), Vector2(-h * 1.03, h * 0.97)]
		var block := PackedVector2Array()
		for k in 4:
			block.append(c + (corners[k] as Vector2) + (jit[(k + j) % 4] as Vector2))
		p.draw_colored_polygon(block, EnemyInk.INKS[key][3])
		if key == chosen:
			p.draw_colored_polygon(PackedVector2Array([Vector2(bx - 2.0, y + 6.0), Vector2(bx + BLOCK + 1.0, y + 5.0), Vector2(bx + BLOCK - 1.0, y + 8.5), Vector2(bx, y + 9.0)]), MenuArt.BONE_COLOR)
		if on and key == _focus_ink:
			p.draw_colored_polygon(PackedVector2Array([Vector2(bx + 2.0, y + 13.0), Vector2(bx + BLOCK - 2.0, y + 11.5), Vector2(bx + BLOCK * 0.5, y + 17.0)]), MenuArt.RED_COLOR)
		j += 1
	if EnemyInk.INKS.has(chosen):
		p.draw_string(font, Vector2(x + j * BLOCK_GAP + 10.0, y), EnemyInk.INKS[chosen][0], HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE - 4, MenuArt.BONE_COLOR if on else MenuArt.GREY_COLOR)
