extends "res://scripts/ui/upgrade_tree.gd"

func _ready() -> void:
	Run.select_mode("prospect")
	super()
	_begin.text = "Start Round"
	var hint := get_node("Footer/Hints").get_child(4) as PromptHint
	hint.set_verb("Start Round")
	var picker := HBoxContainer.new()
	add_child(picker)
	picker.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	picker.grow_horizontal = Control.GROW_DIRECTION_BOTH
	picker.offset_top = HEADER_HEIGHT + 2
	for index in range(1, 7):
		var zone = load("res://data/prospect/zone_%d.tres" % index)
		var choice := Button.new()
		choice.text = zone.title
		choice.disabled = index > int(Run.mode_progress.get("cleared", 0)) + 1
		choice.toggle_mode = true
		choice.button_pressed = index == int(Run.mode_progress.get("selected", 1))
		choice.add_theme_color_override("font_color", UiKit.INK)
		choice.add_theme_stylebox_override("normal", _begin_style)
		choice.add_theme_stylebox_override("pressed", UiKit.panel_box(UiKit.INK, 1, 5, 2))
		choice.add_theme_color_override("font_pressed_color", UiKit.PARCHMENT_LIGHT)
		picker.add_child(choice)
		choice.pressed.connect(func():
			Run.mode_progress.selected = index
			Run.save_run()
			for button: Button in picker.get_children():
				if button.toggle_mode:
					button.button_pressed = button == choice)
	var overview := Button.new()
	overview.text = "Overview"
	overview.pressed.connect(_overview)
	picker.add_child(overview)
	var newest: UpgradeNodeDef
	for n in _nodes:
		if _can_buy(n) and (newest == null or n.tree_position.length() > newest.tree_position.length()):
			newest = n
	if OS.get_cmdline_user_args().has("--overview"):
		_overview.call_deferred()
	elif newest:
		_set_pan(-newest.tree_position * UNIT * _zoom)

func _is_visible(n: UpgradeNodeDef) -> bool:
	return super(n) and n.call("task_met")

func _can_buy(n: UpgradeNodeDef) -> bool:
	return n.call("task_met") and super(n)

func _compute_state(n: UpgradeNodeDef) -> State:
	if not _is_visible(n) and (n.get("capstone") or (Run.is_visible(n) and not n.call("task_met"))):
		return State.LOCKED
	return super(n)

func _fill_tip(n: UpgradeNodeDef) -> void:
	super(n)
	if n and not n.call("task_met"):
		if Run.is_visible(n) and _draw_state(n) == State.LOCKED:
			var prerequisite_hint := _tip_box.get_child(-1)
			_tip_box.remove_child(prerequisite_hint)
			prerequisite_hint.queue_free()
		_tip_box.add_child(UiKit.label(n.get("task_text"), UiKit.SIZE_BODY, UiKit.RED_DARK))

func _begin_round() -> void:
	Run.start_round()

func _zoom_at(z: float, at: Vector2) -> void:
	if _pan_tween:
		_pan_tween.kill()
	var world := (at - _board.position) / _zoom
	_zoom = clampf(z, 0.13, ZOOM_MAX)
	_set_pan(at - world * _zoom - _area().get_center())

func _draw_node(button: Button, n: UpgradeNodeDef) -> void:
	super(button, n)
	if not n.call("task_met") and _draw_state(n) == State.LOCKED:
		_text_c(button, CIRCLE + Vector2(0, 78), n.get("task_text"), 12, UiKit.SEPIA)

func _overview() -> void:
	var available := _area().grow_individual(-24, -42, -24, -12)
	var box := _tree_box()
	_zoom = minf(available.size.x / box.size.x, available.size.y / box.size.y)
	_set_pan(available.get_center() - _area().get_center() - box.get_center() * _zoom)

func _draw_board() -> void:
	super()
	for n in _nodes:
		if n.id.ends_with("_00"):
			var point := n.tree_position * UNIT
			_text_c(_board, point + Vector2(0, -55), n.get("branch"), 23, UiKit.SEPIA)
