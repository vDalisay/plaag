## The settings page (scenes/ui/settings_panel.tscn), shared by the title and the
## ESC menu: the black page in the title's plain type, one row a setting of the
## Settings autoload, then Back. It opens and closes behind the Transition's swarm.
##
## Rows: Screen shake (a cut strip 0-100%), Damage numbers (On / Off), Reduce
## motion, HUD size (a strip 80-140%), Effects (Full / Reduced), Enemy ink (a block
## of each pigment), Boss announcements, Fullscreen (not on the web), then Back.
## The row in focus is bone with the red claw at it; the rest grey. Every change
## goes through Settings.set_value(); Back, B or Esc emits `closed` and frees the
## page (under the swarm). Works while the tree is paused (process_mode always).
##
## The real controls (HSlider, toggle Buttons) stand invisible over their rows, so
## keys, pad and mouse work as Godot's own: up / down walk the rows, left / right
## move a strip or walk the pigments, accept toggles, a click or a drag sets.
## Without the Settings autoload the rows show "—" and do nothing.
extends Control

signal closed

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

const MARGIN := 84.0
const NAME_Y := 150.0
const FIRST_Y := 238.0
const LINE := 45.0
const SIZE := 24
const NAME_SIZE := 46
const VALUE_X := 330.0
const STRIP := 220.0
const BLOCK := 30.0
const BLOCK_GAP := 40.0
const DIM_BONE := Color("#a8977a")
const GROOVE := Color("#3d352d")

var _settings: Node
var _rows: Array[Control] = []
var _keys: Array[String] = []         # the setting each row shows, "" for Back
var _labels: Array[String] = []
var _controls := {}                   # key -> Range / Button
var _choices := {}                    # key -> [word for 0, word for 1]
var _ranges := {}                     # key -> [lo, hi]
var _inks := {}                       # pigment -> Button
var _back: Button
var _closing := false
var _page: Node2D
var _half := 640.0
var _focus := 0
var _focus_ink := ""
var _claw_at := 0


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
	_slider_row("Screen shake", "screen_shake", 0.0, 1.0, 0.05)
	_toggle_row("Damage numbers", "damage_numbers")
	_toggle_row("Reduce motion", "reduce_motion")
	_slider_row("HUD size", "hud_scale", 0.8, 1.4, 0.05)
	_toggle_row("Effects", "effects_level")
	_choices["effects_level"] = ["Reduced", "Full"]
	_ink_row("Enemy ink")
	_toggle_row("Boss announcements", "boss_announcements")
	if not OS.has_feature("web"):
		_toggle_row("Fullscreen", "fullscreen")
	_back = _plain(Button.new())
	_back.pressed.connect(close)
	_add_row(_back, "", "Back")
	# Up / down walk the rows in order and wrap; left / right stay in the row.
	for i in _rows.size():
		var c := _rows[i]
		var up := _rows[posmod(i - 1, _rows.size())]
		var down := _rows[posmod(i + 1, _rows.size())]
		var group: Array = [c]
		if _keys[i] == "enemy_ink":
			group = _inks.values()
		for b: Control in group:
			b.focus_neighbor_top = b.get_path_to(up)
			b.focus_neighbor_bottom = b.get_path_to(down)
			b.focus_previous = b.focus_neighbor_top
			b.focus_next = b.focus_neighbor_bottom
		if c is Button and _keys[i] != "enemy_ink":
			c.focus_neighbor_left = c.get_path_to(c)
			c.focus_neighbor_right = c.get_path_to(c)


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


func _add_row(c: Control, key: String, text: String) -> void:
	var row := _rows.size()
	_rows.append(c)
	_keys.append(key)
	_labels.append(text)
	c.focus_entered.connect(_on_focus.bind(row, ""))


func _slider_row(text: String, key: String, lo: float, hi: float, step: float) -> void:
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	_plain(s)
	s.value_changed.connect(func(v: float) -> void: _apply(key, v))
	_controls[key] = s
	_ranges[key] = [lo, hi]
	_add_row(s, key, text)


func _toggle_row(text: String, key: String) -> void:
	var b: Button = _plain(Button.new())
	b.toggle_mode = true
	b.toggled.connect(func(on: bool) -> void: _apply(key, (1 if on else 0) if _choices.has(key) else on))
	_controls[key] = b
	_add_row(b, key, text)


## The pigments of Endless, a block of each; the chosen one's name beside them.
func _ink_row(text: String) -> void:
	var first: Button
	var row := _rows.size()
	var prev: Button
	for key: String in EnemyInk.INKS:
		var b: Button = _plain(Button.new())
		b.tooltip_text = EnemyInk.INKS[key][0]
		b.pressed.connect(_apply.bind("enemy_ink", key))
		b.focus_entered.connect(_on_focus.bind(row, key))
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


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	_page.scale = Vector2(k, k)
	_page.position = Vector2(size.x * 0.5, 0.0)
	_half = size.x * 0.5 / k
	var x0 := -_half + MARGIN
	for i in _rows.size():
		var y := FIRST_Y + LINE * i
		var key := _keys[i]
		var r := Rect2(x0 - 40.0, y - 32.0, VALUE_X + STRIP + 140.0, LINE)
		if key == "enemy_ink":
			var j := 0
			for ink: String in _inks:
				_place(_inks[ink], Rect2(x0 + VALUE_X + j * BLOCK_GAP - 5.0, y - 30.0, BLOCK + 10.0, BLOCK + 12.0), k)
				j += 1
			continue
		if _controls.get(key) is Range:
			r = Rect2(x0 + VALUE_X - 8.0, y - 30.0, STRIP + 16.0, 40.0)
		_place(_rows[i], r, k)
	_page.queue_redraw()


func _place(c: Control, r: Rect2, k: float) -> void:
	c.position = Vector2(r.position.x * k + size.x * 0.5, r.position.y * k)
	c.size = r.size * k


func _on_focus(row: int, ink: String) -> void:
	if row != _focus:
		_claw_at = Time.get_ticks_msec()
	_focus = row
	_focus_ink = ink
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
	_page.queue_redraw()


func _apply(key: String, v: Variant) -> void:
	if _settings == null or not _settings.has_method("set_value"):
		return
	_settings.call("set_value", key, v)
	_sync()


# ---------------------------------------------------------------------- the page
func _draw_page() -> void:
	var p := _page
	var font := UiKit.body_font()
	p.draw_rect(Rect2(-_half - 20.0, -20.0, _half * 2.0 + 40.0, 760.0), MenuArt.INK_COLOR)
	var x0 := -_half + MARGIN
	p.draw_string(font, Vector2(x0, NAME_Y), "Settings", HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, MenuArt.BONE_COLOR)
	for i in _rows.size():
		var y := FIRST_Y + LINE * i
		var key := _keys[i]
		var on := i == _focus
		var col := MenuArt.BONE_COLOR if on else MenuArt.GREY_COLOR
		p.draw_string(font, Vector2(x0, y), _labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, col)
		if key == "":
			continue
		var vx := x0 + VALUE_X
		var v: Variant = _value(key)
		if v == null:
			p.draw_string(font, Vector2(vx, y), "—", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.GREY_COLOR)
		elif key == "enemy_ink":
			_draw_inks(p, font, vx, y, str(v), on)
		elif _ranges.has(key):
			var lo: float = _ranges[key][0]
			var hi: float = _ranges[key][1]
			_draw_strip(p, vx, y - 9.0, clampf((float(v) - lo) / (hi - lo), 0.0, 1.0), on, i)
			p.draw_string(font, Vector2(vx + STRIP + 22.0, y), "%d%%" % roundi(float(v) * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE - 4, col)
		else:
			var word := "On" if bool(v) else "Off"
			if _choices.has(key):
				word = str(_choices[key][1 if bool(v) else 0])
			var lit := bool(v)
			p.draw_string(font, Vector2(vx, y), word, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.BONE_COLOR if lit and on else (DIM_BONE if lit else MenuArt.GREY_COLOR))
	# the claw at the row in focus: one cut, then three
	var cuts := 1 if Time.get_ticks_msec() - _claw_at < 90 and not UiKit.reduce_motion() else 3
	var cy := FIRST_Y + LINE * _focus
	for j in cuts:
		var a := Vector2(x0 - 40.0 + j * 7.0, cy - 25.0 + j * 1.5)
		var b := a + Vector2(14.0, 19.0)
		var n := (b - a).normalized().orthogonal() * (1.9 - j * 0.3)
		p.draw_colored_polygon(PackedVector2Array([a - n * 0.3, a + n, b]), MenuArt.RED_COLOR)


## A strip cut in the black: a dark groove the whole way, bone gouged up to the
## value, a bone notch standing at it. Uneven, as a knife leaves it.
func _draw_strip(p: Node2D, x: float, y: float, t: float, on: bool, salt: int) -> void:
	var groove := PackedVector2Array()
	var under := PackedVector2Array()
	var n := 14
	for k in n + 1:
		var u := float(k) / float(n)
		var wob := 0.7 * sin(u * 23.0 + salt * 1.9) + 0.4 * sin(u * 51.0 + salt)
		groove.append(Vector2(x + STRIP * u, y - 1.3 + wob * 0.6))
		under.append(Vector2(x + STRIP * u, y + 1.4 + wob * 0.5))
	under.reverse()
	groove.append_array(under)
	p.draw_colored_polygon(groove, MenuArt.GREY_COLOR if on else GROOVE)
	var end := x + STRIP * t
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
		p.draw_string(font, Vector2(x + j * BLOCK_GAP + 12.0, y), EnemyInk.INKS[chosen][0], HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE - 4, MenuArt.BONE_COLOR if on else MenuArt.GREY_COLOR)
