## The settings page (scenes/ui/settings_panel.tscn), shared by the title and the
## ESC menu: the black page in the title's plain type, one row a setting of the
## Settings autoload, Back, and a Palette group on the right (Ink, Bone, Red, Enemy
## HSV sliders with swatches, Fade at start, Reset). Opens and closes behind the
## Transition's swarm.
##
## The row in focus is bone with the red claw at it; the rest grey. Every change
## goes through Settings.set_value(); Back, B or Esc emits `closed` and frees the
## page (under the swarm). Works while the tree is paused (process_mode always).
##
## The real controls (HSlider, toggle Buttons) stand invisible over their rows, so
## keys, pad and mouse work as Godot's own: up / down walk every control, left /
## right move a strip or walk the pigments, accept toggles or resets, a click or
## drag sets. Without the Settings autoload the rows show "—" and do nothing.
extends Control

signal closed

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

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
const PAL_SWATCH_X := 84.0
const SWATCH := 24.0
const PAL_HSV_X := 128.0
const PAL_STRIP := 120.0
const PAL_STRIP_GAP := 142.0
const PAL_TOGGLE_X := 190.0
const PAL_EXTRA_GAP := 22.0
const PAL_CHANNELS: Array[String] = ["H", "S", "V"]
const PAL_ROWS := [
	["Ink", "palette_ink"],
	["Bone", "palette_bone"],
	["Red", "palette_red"],
	["Enemy", "palette_enemy"],
]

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
var _pal_sliders := {}                # palette key -> Array[HSlider] (H, S, V)
var _pal_hsv := {}                    # palette key -> Vector3(h, s, v)
var _back: Button
var _reset: Button
var _closing := false
var _pushed_menu := false
var _page: Node2D
var _half := 640.0
var _focus := 0
var _focus_ink := ""
var _focus_ch := -1
var _claw_at := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiKit.theme()
	_settings = UiKit.settings()
	var pal := get_node_or_null("/root/Palette")
	if pal != null and pal.has_method("push_menu"):
		pal.call("push_menu")
		_pushed_menu = true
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


func _exit_tree() -> void:
	if _pushed_menu:
		_pushed_menu = false
		var pal := get_node_or_null("/root/Palette")
		if pal != null and pal.has_method("pop_menu"):
			pal.call("pop_menu")


func _process(_delta: float) -> void:
	if Time.get_ticks_msec() - _claw_at < 200:
		_page.queue_redraw()


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed("ui_cancel") or (InputMap.has_action("pause") and event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close()


## Emits `closed` and frees the page under the swarm (also what Back does).
func close() -> void:
	if _closing:
		return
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
	_toggle_row("Fade at start", "palette_fade_at_start", 1, py)
	py += LINE
	_reset = _plain(Button.new()) as Button
	_reset.pressed.connect(_reset_palette)
	_add_row(_reset, "_reset", "Reset", 1, py)

	_wire_focus()


## Walks every focusable control cleanly on up / down and keeps left / right
## inside sliders and pigment blocks.
func _wire_focus() -> void:
	# Ordered list of vertical focus steps; each step is either one Control or
	# an Array of horizontal siblings (Enemy ink pigments).
	var steps: Array = []
	for i in _rows.size():
		var key := _keys[i]
		if key == "enemy_ink":
			steps.append(_inks.values())
		elif _pal_sliders.has(key):
			var sliders: Array = _pal_sliders[key]
			for sl: HSlider in sliders:
				steps.append([sl])
		else:
			steps.append([_rows[i]])
	var n := steps.size()
	var first_pal: Control = null
	if _pal_sliders.has("palette_ink"):
		first_pal = (_pal_sliders["palette_ink"] as Array)[0] as Control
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
				var is_pal: bool = c == _reset or c == _controls.get("palette_fade_at_start")
				if is_pal:
					c.focus_neighbor_left = c.get_path_to(_back)
					c.focus_neighbor_right = c.get_path_to(c)
				else:
					c.focus_neighbor_left = c.get_path_to(c)
					c.focus_neighbor_right = c.get_path_to(first_pal) if first_pal != null else c.get_path_to(c)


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
		if not _closing:
			c.grab_focus())
	add_child(c)
	return c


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


## One palette colour row: swatch + H, S, V sliders in the same plain dark style.
func _palette_row(text: String, key: String, y: float) -> void:
	var row := _rows.size()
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
	_rows.append(sliders[0])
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
	for i in _rows.size():
		var y := _row_y[i]
		var key := _keys[i]
		if _row_col[i] == 1:
			if _pal_sliders.has(key):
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
	_page.queue_redraw()


# ---------------------------------------------------------------------- values
func _value(key: String) -> Variant:
	if _settings == null or not key in _settings:
		return null
	return _settings.get(key)


func _sync() -> void:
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
		else:
			for sl: HSlider in sliders:
				sl.set_value_no_signal(0.0)
				sl.editable = false
	if _reset != null:
		_reset.disabled = _settings == null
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


func _reset_palette() -> void:
	_pal_hsv.clear()
	var pal := get_node_or_null("/root/Palette")
	if pal != null and pal.has_method("reset_to_defaults"):
		pal.call("reset_to_defaults")
	elif _settings != null and _settings.has_method("set_palette"):
		_settings.call("set_palette", MenuArt.INK_COLOR, MenuArt.BONE_COLOR, MenuArt.RED_COLOR, EnemyInk.bright())
	_sync()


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
## full-screen remap prints the live target colour without double-mapping) and
## three HSV strips.
func _draw_palette_row(p: Node2D, font: Font, x: float, y: float, key: String, on: bool, salt: int) -> void:
	var v: Variant = _value(key)
	if v == null:
		p.draw_string(font, Vector2(x + PAL_HSV_X, y), "—", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.GREY_COLOR)
		return
	var sx := x + PAL_SWATCH_X
	var center := Vector2(sx + SWATCH * 0.5, y - SWATCH * 0.5 + 2.0)
	_draw_swatch(p, center, SWATCH * 0.5, _source_swatch(key), on, salt)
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
