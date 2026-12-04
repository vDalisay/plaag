## The end of a run (the HUD opens it): the black page in the title's plain type.
## open(result, info) fills it from the RoundDirector's result and tallies it, one
## row after another (ROW_TIME s each), each number counting up:
## * the title by how the run ended ("The bells toll" / "The Lead Rat is dead", or
##   the run's name from the Church), the run's own title beneath when it has one;
## * the Run, in two columns: time survived, townsfolk infected, the dead, houses
##   fallen, peak Colony, Bites, Pups born, then the rows the mode adds (info.rows;
##   a row with no value is left out);
## * the earnings: Pestilence and Bones (Scraps and the Bounty on their own), then
##   the wallet before and after;
## * the Perks held, by name, in a grey line;
## * Continue, a menu word with the red claw at it.
## Continue (accept, a click) first skips the tally, then hands the result to
## Run.finish_round() and opens the Nest behind the swarm. Values the Run can't
## give show "—". Reduced motion: the tally still counts (no movement but numbers).
class_name ResultsPanel
extends Control

signal continued

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

const ROW_TIME := 0.18
const NONE := "—"
const MARGIN := 84.0
const TITLE_Y := 150.0
const FIRST_Y := 250.0
const ROW_H := 34.0
const COL_W := 470.0
const VALUE_W := 400.0
const SIZE := 22
const VALUE_SIZE := 26
const TITLE_SIZE := 46
const SMALL := 17
const CONTINUE_Y := 664.0

var _result := {}
var _info := {}
var _t := 0.0
var _running := false
var _done := false
var _continued := false
var _continue: Button
var _page: Node2D
var _half := 640.0
var _rows: Array = []         # [label, value, as_time, prefix, column, line]
var _earn: Array = []         # [label, value]
var _wallet := []             # [before, after] of Bones and Pestilence, or []
var _perks := ""
var _claw_at := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiKit.theme()
	visible = false
	z_index = 60      # over the death plate (z 40) and the rest of the HUD
	_page = Node2D.new()
	_page.name = "Page"
	_page.draw.connect(_draw_page)
	add_child(_page)
	_continue = Button.new()
	_continue.name = "Continue"
	_continue.focus_mode = Control.FOCUS_ALL
	_continue.flat = true
	_continue.modulate = Color(1, 1, 1, 0)
	for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		_continue.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	_continue.pressed.connect(_on_continue_pressed)
	_continue.focus_entered.connect(func() -> void: _claw_at = Time.get_ticks_msec())
	add_child(_continue)
	resized.connect(_lay_out)


func _process(delta: float) -> void:
	if not visible:
		return
	if _running:
		_t += delta
		_apply()
	elif Time.get_ticks_msec() - _claw_at < 200:
		_page.queue_redraw()


## Fills and shows the page. info: {title: String, district_title: String (the
## run's title), rows: Array of {label, value}, dead_label: String}.
func open(result: Dictionary, info: Dictionary) -> void:
	_result = result
	_info = info
	_build()
	visible = true
	_lay_out()
	modulate.a = 0.0
	var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	_t = 0.0
	_done = false
	_running = true
	_apply()
	_continue.grab_focus.call_deferred()


## Jumps the tally to the end.
func skip() -> void:
	_t = 1000.0
	_apply()


func is_tallying() -> bool:
	return _running and not _done


func _steps() -> int:
	return _rows.size() + _earn.size() + 1


func _apply() -> void:
	if _t >= float(_steps()) * ROW_TIME and not _done:
		_done = true
		_running = false
	_page.queue_redraw()


## How far row `i` of the tally has come, 0..1.
func _k(i: int) -> float:
	return clampf((_t - float(i) * ROW_TIME) / ROW_TIME, 0.0, 1.0)


func _on_continue_pressed() -> void:
	if not _done:
		skip()
		return
	if _continued:
		return
	_continued = true
	continued.emit()
	var run := get_node_or_null("/root/Run")
	if run == null:
		push_warning("Results: no Run autoload, restarting the run instead")
		get_tree().paused = false
		get_tree().reload_current_scene()
		return
	run.call("finish_round", _result)
	run.call("open_nest")


# ---------------------------------------------------------------------- building
func _build() -> void:
	_rows.clear()
	_earn.clear()
	var st: Dictionary = _result.get("stats", {}) if _result.get("stats") is Dictionary else {}
	var run_rows: Array = [
		["Time survived", st.get("elapsed"), true],
		["Townsfolk infected", st.get("infected", _result.get("pestilence")), false],
		[str(_info.get("dead_label", "Townsfolk dead")), st.get("dead"), false],
		["Houses fallen", st.get("houses_fallen"), false],
		["Peak Colony", st.get("peak_colony"), false],
		["Bites", st.get("bites"), false],
		["Pups born", st.get("pups_born"), false],
	]
	for row: Dictionary in _info.get("rows", []):
		var v: Variant = row.get("value")
		if v is String and (v as String) == "":
			continue      # a row the mode fills itself (the Perks): named below instead
		run_rows.append([str(row.get("label", "")), v, false])
	var per := ceili(run_rows.size() / 2.0)
	for i in run_rows.size():
		var r: Array = run_rows[i]
		_rows.append([r[0], r[1], r[2], "", i / per, i % per])
	var bounty := int(_result.get("bounty", 0))
	var p := int(_result.get("pestilence", 0))
	var b := int(_result.get("bones", 0))
	var sp := int(st.get("scrap_pestilence", 0))
	var sb := int(st.get("scrap_bones", 0))
	_earn.append(["Pestilence", p - sp])
	_earn.append(["Bones", b - bounty - sb])
	if sp > 0:
		_earn.append(["Scraps", sp])
	if sb > 0:
		_earn.append(["Scraps", sb])
	if bounty > 0:
		_earn.append(["Bounty", bounty])
	var run := get_node_or_null("/root/Run")
	var wb: Variant = run.get("bones") if run != null else null
	_wallet = [int(wb), int(wb) + b] if wb is int else []
	_perks = _perk_names(st)


## The Perks the run held, by name: "Name ×n", or the awakened form.
func _perk_names(st: Dictionary) -> String:
	var held: Variant = st.get("perks")
	if not held is Dictionary or (held as Dictionary).is_empty():
		return ""
	var scene := get_tree().current_scene
	var defs: Variant = scene.get("perks") if scene != null else null
	var names := PackedStringArray()
	for id: String in held:
		var n := int(held[id])
		var title := id.capitalize()
		if defs is Dictionary and (defs as Dictionary).has(id):
			var perk: Variant = defs[id]
			title = str(perk.get("title"))
			if perk.has_method("awake") and bool(perk.call("awake", held)):
				names.append(str(perk.get("evolution")))
				continue
		names.append(title if n <= 1 else "%s ×%d" % [title, n])
	return "   ".join(names)


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	_page.scale = Vector2(k, k)
	_page.position = Vector2(size.x * 0.5, 0.0)
	_half = size.x * 0.5 / k
	var x0 := -_half + MARGIN
	_continue.position = Vector2((x0 - 44.0) * k + size.x * 0.5, (CONTINUE_Y - 36.0) * k)
	_continue.size = Vector2(260.0, 50.0) * k
	_page.queue_redraw()


# ---------------------------------------------------------------------- the page
func _draw_page() -> void:
	var p := _page
	var font := UiKit.body_font()
	p.draw_rect(Rect2(-_half - 20.0, -20.0, _half * 2.0 + 40.0, 760.0), MenuArt.INK_COLOR)
	var x0 := -_half + MARGIN
	var col_w := minf(COL_W, (_half * 2.0 - MARGIN * 2.0) * 0.5)
	var val_w := col_w - 70.0
	p.draw_string(font, Vector2(x0, TITLE_Y), str(_info.get("title", "The Run is over")), HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, MenuArt.BONE_COLOR)
	var sub := str(_info.get("district_title", ""))
	if sub != "" and sub != "Endless" and sub != NONE:
		p.draw_string(font, Vector2(x0, TITLE_Y + 34.0), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, MenuArt.GREY_COLOR)
	# the Run, counting up
	for i in _rows.size():
		var r: Array = _rows[i]
		var k := _k(i)
		if k <= 0.0:
			continue
		var x := x0 + col_w * float(r[4])
		var y := FIRST_Y + ROW_H * float(r[5])
		var a := minf(1.0, k * 3.0)
		p.draw_string(font, Vector2(x, y), str(r[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, Color(MenuArt.GREY_COLOR, a))
		p.draw_string(font, Vector2(x, y), _value_text(r[1], k, bool(r[2]), str(r[3])), HORIZONTAL_ALIGNMENT_RIGHT, val_w, VALUE_SIZE, Color(MenuArt.BONE_COLOR, a))
	# the earnings, then the wallet
	var rows_h := ceili(_rows.size() / 2.0)
	var ey := FIRST_Y + ROW_H * rows_h + 34.0
	var ex := x0
	for j in _earn.size():
		var e: Array = _earn[j]
		var k := _k(_rows.size() + j)
		if k <= 0.0:
			continue
		var a := minf(1.0, k * 3.0)
		p.draw_string(font, Vector2(ex, ey), str(e[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, Color(MenuArt.GREY_COLOR, a))
		var lw := font.get_string_size(str(e[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x
		var vt := "+" + str(roundi(float(e[1]) * k))
		p.draw_string(font, Vector2(ex + lw + 12.0, ey), vt, HORIZONTAL_ALIGNMENT_LEFT, -1, VALUE_SIZE, Color(MenuArt.BONE_COLOR if e[0] != "Pestilence" else MenuArt.RED_COLOR, a))
		ex += lw + 12.0 + font.get_string_size(vt, HORIZONTAL_ALIGNMENT_LEFT, -1, VALUE_SIZE).x + 44.0
	var wk := _k(_rows.size() + _earn.size())
	if not _wallet.is_empty() and wk > 0.0:
		var wt := "%d  →  %d" % [_wallet[0], _wallet[1]]
		var a := minf(1.0, wk * 3.0)
		var wx := x0 + col_w * 2.0 - 70.0 - font.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, VALUE_SIZE).x
		wx = maxf(wx, ex)
		p.draw_string(font, Vector2(wx - 70.0, ey), "Bones", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, Color(MenuArt.GREY_COLOR, a))
		p.draw_string(font, Vector2(wx, ey), wt, HORIZONTAL_ALIGNMENT_LEFT, -1, VALUE_SIZE, Color(MenuArt.BONE_COLOR, a))
	# the Perks held, one grey line (two when it must)
	if _perks != "" and _done:
		var room := col_w * 2.0 - 70.0
		var lines := _wrap(font, _perks, room, SMALL)
		for li in mini(lines.size(), 2):
			p.draw_string(font, Vector2(x0, ey + 44.0 + 24.0 * li), lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, MenuArt.GREY_COLOR)
	# Continue, with the claw
	var focused := _continue.has_focus()
	p.draw_string(font, Vector2(x0, CONTINUE_Y), "Continue", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, MenuArt.BONE_COLOR if focused and _done else MenuArt.GREY_COLOR)
	if focused:
		var cuts := 1 if Time.get_ticks_msec() - _claw_at < 90 and not UiKit.reduce_motion() else 3
		for j in cuts:
			var a := Vector2(x0 - 40.0 + j * 7.0, CONTINUE_Y - 25.0 + j * 1.5)
			var b := a + Vector2(14.0, 19.0)
			var n := (b - a).normalized().orthogonal() * (1.9 - j * 0.3)
			p.draw_colored_polygon(PackedVector2Array([a - n * 0.3, a + n, b]), MenuArt.RED_COLOR)
	var run := get_node_or_null("/root/Run")
	if run != null and bool(run.get("dev_mode")):
		p.draw_string(font, Vector2(x0 + 200.0, CONTINUE_Y), "dev: R restarts the Run", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MenuArt.GREY_COLOR)


func _value_text(value: Variant, k: float, as_time: bool, prefix: String) -> String:
	if value is String:
		return value
	if not (value is int or value is float):
		return NONE
	var target := float(value)
	if as_time:
		var s := int(target * k)
		return "%d:%02d" % [s / 60, s % 60]
	return prefix + str(roundi(target * k))


func _wrap(font: Font, text: String, room: float, px: int) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for word in text.split("   ", false):
		var trial := word if line == "" else line + "   " + word
		if line != "" and font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room:
			out.append(line)
			line = word
		else:
			line = trial
	if line != "":
		out.append(line)
	return out
