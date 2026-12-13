extends CanvasLayer
## The F9 dev menu of Endless (dev builds only): Blight, a hand now, any Perk or
## Abomination, rats, and a Lead Rat that cannot be hurt. The Round holds its
## breath while it is open.

const FILL := Color(0.03, 0.03, 0.03, 0.98)
const EDGE := Color(1, 1, 1, 0.1)
const TEXT := Color(0.86, 0.86, 0.86)
const DIM := Color(0.5, 0.5, 0.5)

var scene: Node
var _panel: PanelContainer
var _state: Label
var _ward := OptionButton.new()
var _god: Button
var _arsenal: Button
var _perks := {}                # id -> Button
var _wakes: Array[Button] = []


func _init(owner_scene: Node = null) -> void:
	scene = owner_scene
	layer = 120
	name = "DevMenu"
	process_mode = PROCESS_MODE_ALWAYS


func _ready() -> void:
	_build()
	_panel.hide()


func is_open() -> bool:
	return _panel.visible


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_F9 or (is_open() and key.keycode == KEY_ESCAPE):
		toggle()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	if is_open():
		close()
	elif not get_tree().paused and not scene.picker.visible and not scene.director.has_ended():
		get_tree().paused = true
		Engine.time_scale = 1.0
		_panel.show()
		_refresh()


func close() -> void:
	_panel.hide()
	get_tree().paused = false


# ---------------------------------------------------------------------- what it does
func give_blight(levels: int) -> void:
	for i in levels:
		scene.level_up()
	_refresh()


## Deals the next hand as soon as the menu is gone; owes a level if none is owed.
func deal(rare := false) -> void:
	scene.quiet_until = 0.0
	scene.choice_after = 0.0
	if rare:
		scene.requests.append("Landmark")
	else:
		if scene.banked == 0:
			scene.level_up()
		scene.next_hand = 0.0
	close()


func grant(id: String) -> void:
	if id == scene.sources.FORK:
		close()
		scene.picker.present([scene.perks[id]], scene.stacks, "Choose a flight", 0, 0, scene.recipes, scene.perks)
		scene.picker.select(id)
		return
	var before: int = scene.forms.size()
	scene._chosen(id)
	if scene.forms.size() > before:
		close()
	else:
		_refresh()


func wake(key: String) -> void:
	close()
	for id: String in scene.sources.sample(key):
		scene._chosen(id)


func add_rats(count: int) -> void:
	for i in count:
		scene._colony.spawn_adult_at(scene._rat.position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))
	_refresh()


func _flip_god() -> void:
	scene._rat.god_mode = not scene._rat.god_mode
	_refresh()


func _flip_arsenal() -> void:
	scene.Arsenal.all_open = not scene.Arsenal.all_open
	_refresh()


func _heal() -> void:
	scene._rat.health = scene._rat.max_health


func _hunt(kind: String) -> void:
	close()
	var foe: Node = scene.call_hunter(kind)
	if foe and _ward.selected:
		foe.raid.start_at(_ward.selected)


func _church(kind: String) -> void:
	close()
	scene.church.spawn(kind)
	if _ward.selected and scene.church.active.has(kind):
		scene.church.active[kind].raid.start_at(_ward.selected)


func _refresh() -> void:
	_state.text = "Blight %d     picks owed %d     per hand %d     rats %d     F9 closes" % [scene.level, scene.banked, scene.picks_per_hand(), scene._colony.sim.rat_count()]
	var pressure: Node = scene.crowd.pressure
	_state.text += "     Weight %.1f     Clock Tier %d     Coming Tier %d" % [scene.effects.breeds.colony_weight(), pressure.clock_tier, pressure.coming_tier]
	_god.text = "Cannot be hurt: %s" % ("on" if scene._rat.god_mode else "off")
	_arsenal.text = "Arsenal: %s" % ("all" if scene.Arsenal.all_open else "save")
	for id: String in _perks:
		var perk: PerkDef = scene.perks[id]
		var n := int(scene.stacks.get(id, 0))
		var b: Button = _perks[id]
		b.text = perk.title if n == 0 else "%s  %d" % [perk.title, n]
		b.disabled = not scene.open_perk(perk)
	for i in _wakes.size():
		_wakes[i].disabled = scene.forms.size() >= scene.Abominations.MAX_FORMS or scene.forms.has(scene.Abominations.forms()[i])


# ---------------------------------------------------------------------- the panel
func _build() -> void:
	_panel = PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = FILL
	box.border_color = EDGE
	box.set_border_width_all(1)
	box.set_content_margin_all(14)
	_panel.add_theme_stylebox_override("panel", box)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(_panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	_panel.add_child(rows)
	_state = _text("", TEXT)
	rows.add_child(_state)
	var hand := _row(rows, "Picker")
	_button(hand, "Open now", deal)
	_button(hand, "Open rare", deal.bind(true))
	_button(hand, "+1 Blight", give_blight.bind(1))
	_button(hand, "+5 Blight", give_blight.bind(5))
	_button(hand, "+20 Blight", give_blight.bind(20))
	_arsenal = _button(hand, "", _flip_arsenal)
	var rat := _row(rows, "Colony")
	_button(rat, "+20 rats", add_rats.bind(20))
	_button(rat, "+200 rats", add_rats.bind(200))
	_button(rat, "Heal", _heal)
	_god = _button(rat, "", _flip_god)
	var hunts := _row(rows,"Exterminators")
	for title in ["Arrival", "Ward 60%", "Ward 25%"]:
		_ward.add_item(title)
	hunts.add_child(_ward)
	for kind: String in scene.hunters.NAMES:
		_button(hunts,scene.hunters.NAMES[kind],_hunt.bind(kind))
	var church := _row(rows, "Church")
	for i in scene.church.ORDER.size():
		_button(church, scene.church.TITLES[i], _church.bind(scene.church.ORDER[i]))
	var wakes := _row(rows, "Abomination")
	for key: String in scene.Abominations.forms():
		_wakes.append(_button(wakes, scene.Abominations.FORMS[key][0], wake.bind(key)))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	rows.add_child(columns)
	var groups := {}
	for perk: PerkDef in scene.perks.values():
		if perk.parked or perk.source in scene.Abominations.HELD_FOR_LATER:
			continue
		groups.get_or_add(perk.source, []).append(perk)
	for archetype: String in groups:
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 0)
		column.add_child(_text(archetype, DIM))
		columns.add_child(column)
		var members: Array = groups[archetype]
		members.sort_custom(func(a: PerkDef, b: PerkDef) -> bool: return a.title < b.title)
		for perk: PerkDef in members:
			var b := _button(column, perk.title, grant.bind(perk.id))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.tooltip_text = perk.text
			_perks[perk.id] = b


func _row(rows: Container, title: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var l := _text(title, DIM)
	l.custom_minimum_size.x = 96
	row.add_child(l)
	rows.add_child(row)
	return row


func _text(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	var s := LabelSettings.new()
	s.font_size = 13
	s.font_color = color
	l.label_settings = s
	return l


func _button(into: Container, text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.25))
	b.add_theme_font_size_override("font_size", 13)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var pad := StyleBoxEmpty.new()
		pad.set_content_margin_all(2)
		pad.content_margin_left = 6
		pad.content_margin_right = 6
		b.add_theme_stylebox_override(state, pad)
	b.pressed.connect(on_press)
	into.add_child(b)
	return b
