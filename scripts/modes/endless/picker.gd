extends ColorRect

signal chosen(id: String)
signal rerolled
var cards: HBoxContainer
var actions: HBoxContainer
var heading: Label
var buttons: Array[Button] = []
var reroll: Button
var skip: Button
var closing := false
var offers: Array = []
var transition: Tween

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	color = Color(0.075, 0.055, 0.04, 0.66)
	theme = UiKit.theme()
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	center.add_child(column)
	column.add_theme_constant_override("separation", 20)
	heading = UiKit.label("", 34, UiKit.PARCHMENT)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	cards = HBoxContainer.new()
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards.add_theme_constant_override("separation", 12)
	column.add_child(cards)
	actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(actions)
	reroll = Button.new()
	actions.add_child(reroll)
	reroll.pressed.connect(func(): if not closing: rerolled.emit())
	skip = Button.new()
	skip.text = "Skip  ·  +2 Bones"
	actions.add_child(skip)
	skip.pressed.connect(select.bind(""))
	hide()

func present(pool: Array, stacks: Dictionary, reason: String, remaining: int, skips: int, recipes: Dictionary, perks: Dictionary) -> void:
	offers = pool
	for button in buttons:
		cards.remove_child(button)
		button.queue_free()
	buttons.clear()
	heading.text = reason
	reroll.text = "Reroll  [R]  ·  %d" % remaining
	reroll.disabled = remaining == 0
	skip.text = "Skip (+2 Bones) · %d" % skips if skips > 0 else ("Continue" if pool.is_empty() else "Skip · 0")
	skip.disabled = skips == 0 and not pool.is_empty()
	for perk in pool:
		var b := Button.new()
		var n := int(stacks.get(perk.id, 0))
		var before := stack_text(n)
		var after := stack_text(n + 1)
		var details := "%s · %s · %s → %s" % [perk.archetype, perk.rarity_name(), before, after]
		var hint := ""
		var recipe: PerkDef = recipes.get(perk.id)
		if recipe and not recipe.awake(stacks):
			var next := stacks.duplicate()
			next[perk.id] = n + 1
			if recipe.awake(next):
				hint = "Awakens %s! %s" % [recipe.evolution, recipe.evolved_text]
			else:
				hint = "%s needs %s %d/%d + %s %d/1." % [recipe.evolution, recipe.title, int(next.get(recipe.id, 0)), recipe.max_stacks, perks[recipe.partner].title, mini(1, int(next.get(recipe.partner, 0)))]
		b.accessibility_name = " ".join([perk.title, details, perk.text, hint])
		var width := minf(330, (get_viewport_rect().size.x - 60) / maxi(1, pool.size()))
		b.custom_minimum_size = Vector2(width, 250)
		var content := VBoxContainer.new()
		b.add_child(content)
		content.mouse_filter = MOUSE_FILTER_IGNORE
		content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		content.offset_left = 8
		content.offset_right = -8
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 8)
		for line in [UiKit.label(perk.title, 23), UiKit.label(details, 15), UiKit.label(perk.text, 15, UiKit.SEPIA), UiKit.label(hint, 14, UiKit.RED_DARK)]:
			if line.text.is_empty():
				line.free()
				continue
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			content.add_child(line)
		for state in ["normal", "hover", "pressed"]:
			var box := UiKit.panel_box(UiKit.PARCHMENT_LIGHT if state == "hover" else UiKit.PARCHMENT, 2, 12)
			if perk.rare:
				box.border_color = UiKit.RED_DARK
			b.add_theme_stylebox_override(state, box)
		cards.add_child(b)
		b.pressed.connect(select.bind(perk.id))
		buttons.append(b)
	if not visible:
		show()
		get_tree().paused = true
		modulate.a = 0
		transition = create_tween()
		transition.tween_property(self, "modulate:a", 1, 0.25)
	if buttons.size():
		buttons[0].grab_focus()

static func stack_text(n: int) -> String:
	var numerals := ["—", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
	return numerals[n] if n < numerals.size() else str(n)

func select(id: String) -> void:
	if closing or not visible:
		return
	closing = true
	if transition:
		transition.kill()
	transition = create_tween()
	transition.tween_property(self, "modulate:a", 0, 0.25)
	await transition.finished
	hide()
	closing = false
	get_tree().paused = false
	chosen.emit(id)

func _move_pad_focus(key: JoyButton) -> void:
	var focused := get_viewport().gui_get_focus_owner()
	var lower: Array[Button] = []
	if not reroll.disabled:
		lower.append(reroll)
	if not skip.disabled:
		lower.append(skip)
	if key == JOY_BUTTON_DPAD_DOWN:
		if not lower.is_empty():
			lower[0].grab_focus()
	elif key == JOY_BUTTON_DPAD_UP:
		if not buttons.is_empty():
			buttons[0].grab_focus()
	else:
		var row: Array[Button] = buttons if focused in buttons else lower
		if row.is_empty():
			return
		var step := 1 if key == JOY_BUTTON_DPAD_RIGHT else -1
		row[posmod(row.find(focused) + step, row.size())].grab_focus()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if closing:
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
			_move_pad_focus(event.button_index)
			get_viewport().set_input_as_handled()
			return
		if event.button_index == JOY_BUTTON_A:
			var focused := get_viewport().gui_get_focus_owner() as Button
			if not focused and not buttons.is_empty():
				focused = buttons[0]
			if focused and is_ancestor_of(focused) and not focused.disabled:
				focused.pressed.emit()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < offers.size():
			select(offers[index].id)
		elif event.keycode == KEY_R and not reroll.disabled:
			rerolled.emit()
		elif event.keycode != KEY_ESCAPE:
			return
		get_viewport().set_input_as_handled()
