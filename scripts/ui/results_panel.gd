## The end-of-run results screen (replaces the HUD's old end panel), over an
## ink-dimmed backdrop. open(result, info) fills it from the RoundDirector's
## result and tallies it Vampire Survivors style:
## * the title by reason ("The bells toll" / "The Lead Rat is dead");
## * "The Round": time survived, townsfolk infected and dead, houses fallen,
##   peak Colony, Bites and Pups born, then the rows the run adds (info.rows),
##   counting up one row at a time (ROW_TIME s each);
## * "Earnings": Pestilence +N and Bones +N (the Exterminator bounty on its
##   own line), then the wallet before -> after.
## Continue (a PromptHint for ui_accept in a focusable button) first skips the
## tally, then hands the result to Run.finish_round() and opens the Nest.
## Values the Run can't give show "—".
class_name ResultsPanel
extends Control

signal continued

const ROW_TIME := 0.25
const NONE := "—"
## The subtitle's date, after the run's title.
const DATE_LINE := "Year of Our Lord 1347"

var _result := {}
var _steps: Array[Callable] = []
var _t := 0.0
var _running := false
var _done := false
var _continued := false
var _continue: Button
var _card: PanelContainer
var _left: VBoxContainer
var _right: VBoxContainer
var _title: Label
var _sub: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiKit.theme()
	visible = false


func _process(delta: float) -> void:
	if not _running:
		return
	_t += delta
	_apply()


## Fills and shows the screen. info: {title: String (the screen title),
## district_title: String (the run's title), rows: Array, dead_label: String}.
func open(result: Dictionary, info: Dictionary) -> void:
	_result = result
	for c in get_children():
		c.queue_free()
	_steps.clear()
	_build(info)
	visible = true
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


func _apply() -> void:
	for i in _steps.size():
		_steps[i].call(clampf((_t - float(i) * ROW_TIME) / ROW_TIME, 0.0, 1.0))
	if _t >= float(_steps.size()) * ROW_TIME and not _done:
		_done = true
		_running = false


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
func _build(info: Dictionary) -> void:
	var dim := ColorRect.new()
	dim.color = Color(UiKit.INK, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UiKit.panel_box(UiKit.PARCHMENT, 2, 22, 4))
	_card.custom_minimum_size = Vector2(820, 0)
	center.add_child(_card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_card.add_child(box)

	_title = UiKit.label(str(info.get("title", "The Round is over")), UiKit.SIZE_TITLE, UiKit.INK, 0, true)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_sub = UiKit.label("%s  ·  %s" % [str(info.get("district_title", NONE)), DATE_LINE],
		UiKit.SIZE_SMALL, UiKit.SEPIA)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_sub)
	box.add_child(_rule())

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 28)
	box.add_child(cols)
	_left = VBoxContainer.new()
	_left.add_theme_constant_override("separation", 4)
	_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(_left)
	var sep := VSeparator.new()
	sep.add_theme_stylebox_override("separator", _vline())
	cols.add_child(sep)
	_right = VBoxContainer.new()
	_right.add_theme_constant_override("separation", 4)
	_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(_right)

	# Left: the run.
	_left.add_child(_header("The Round"))
	var st: Dictionary = _result.get("stats", {}) if _result.get("stats") is Dictionary else {}
	_count_row(_left, "", "Time survived", st.get("elapsed"), true)
	_count_row(_left, "pestilence", "Townsfolk infected", st.get("infected", _result.get("pestilence")))
	_count_row(_left, "skull", info.get("dead_label", "Townsfolk dead"), st.get("dead"))
	_count_row(_left, "house", "Houses fallen", st.get("houses_fallen"))
	_count_row(_left, "rat", "Peak Colony", st.get("peak_colony"))
	_count_row(_left, "", "Bites", st.get("bites"))
	_count_row(_left, "pup", "Pups born", st.get("pups_born"))

	for row: Dictionary in info.get("rows", []):
		_count_row(_left, row.get("icon", ""), row.label, row.value)

	# Right: earnings and the wallet.
	_right.add_child(_header("Earnings"))
	var bounty := int(_result.get("bounty", 0))
	var p := int(_result.get("pestilence", 0))
	var b := int(_result.get("bones", 0))
	var sp := int(st.get("scrap_pestilence", 0))
	var sb := int(st.get("scrap_bones", 0))
	_count_row(_right, "pestilence", "Pestilence", p - sp, false, "+")
	_count_row(_right, "bones", "Bones", b - bounty - sb, false, "+")
	if sp > 0:
		_count_row(_right, "pestilence", "Scraps", sp, false, "+")
	if sb > 0:
		_count_row(_right, "bones", "Scraps", sb, false, "+")
	if bounty > 0:
		_count_row(_right, "bones", "Bounty", bounty, false, "+")
	_wallet_row(p, b)
	_right.add_child(_spacer(6))

	# Bottom: Continue.
	box.add_child(_rule())
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 18)
	box.add_child(bottom)
	_continue = Button.new()
	_continue.name = "Continue"
	_continue.focus_mode = Control.FOCUS_ALL
	_continue.custom_minimum_size = Vector2(180, 40)
	var hint := PromptHint.make("ui_accept", "Continue", UiKit.SIZE_BODY)
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint.grow_vertical = Control.GROW_DIRECTION_BOTH
	hint.alignment = BoxContainer.ALIGNMENT_CENTER
	_continue.add_child(hint)
	_continue.pressed.connect(_on_continue_pressed)
	bottom.add_child(_continue)
	var run := get_node_or_null("/root/Run")
	if run != null and bool(run.get("dev_mode")):
		bottom.add_child(UiKit.label("dev: R restarts the Round", UiKit.SIZE_SMALL, UiKit.SEPIA))


func _header(text: String) -> Label:
	var l := UiKit.label(text.to_upper(), UiKit.SIZE_SMALL, UiKit.SEPIA)
	return l


## A stat row: [icon] label ........ value, counting up from 0 in its step.
func _count_row(parent: Control, icon: String, text: String, value: Variant, as_time := false, prefix := "") -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	if icon != "":
		row.add_child(IconRect.make(icon, 20))
	else:
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(20, 20)
		row.add_child(gap)
	var name_l := UiKit.label(text, UiKit.SIZE_BODY)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_l)
	var val_l := UiKit.label(NONE, UiKit.SIZE_LARGE)
	val_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_l.custom_minimum_size.x = 70
	row.add_child(val_l)
	row.modulate.a = 0.0
	var known := value is int or value is float
	var target := float(value) if known else 0.0
	_steps.append(func(k: float) -> void:
		row.modulate.a = minf(1.0, k * 3.0)
		if value is String:
			val_l.text = value
		elif not known:
			val_l.text = NONE
		elif as_time:
			var s := int(target * k)
			val_l.text = "%d:%02d" % [s / 60, s % 60]
		else:
			val_l.text = prefix + str(roundi(target * k)))


## Wallet before -> after (the Run's wallet plus this run's earnings).
func _wallet_row(p: int, b: int) -> void:
	var run := get_node_or_null("/root/Run")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_right.add_child(_spacer(4))
	_right.add_child(row)
	row.add_child(UiKit.label("Wallet", UiKit.SIZE_BODY))
	var fill := Control.new()
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(fill)
	var wp: Variant = run.get("pestilence") if run != null else null
	var wb: Variant = run.get("bones") if run != null else null
	row.add_child(IconRect.make("pestilence", 18))
	row.add_child(UiKit.label("%s → %s" % [str(wp), str(int(wp) + p)] if wp is int else NONE, UiKit.SIZE_BODY))
	var gap := Control.new()
	gap.custom_minimum_size.x = 10
	row.add_child(gap)
	row.add_child(IconRect.make("bones", 18))
	row.add_child(UiKit.label("%s → %s" % [str(wb), str(int(wb) + b)] if wb is int else NONE, UiKit.SIZE_BODY))
	row.modulate.a = 0.0
	_steps.append(func(k: float) -> void: row.modulate.a = k)


func _rule() -> HSeparator:
	var s := HSeparator.new()
	var line := StyleBoxLine.new()
	line.color = UiKit.INK_FADED
	line.thickness = 1
	s.add_theme_stylebox_override("separator", line)
	return s


func _vline() -> StyleBoxLine:
	var line := StyleBoxLine.new()
	line.color = UiKit.INK_FADED
	line.thickness = 1
	line.vertical = true
	return line


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c
