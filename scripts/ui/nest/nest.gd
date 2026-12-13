## The Nest (GLOSSARY: Nest), scenes/nest.tscn: where Bones buy lasting stat boosts
## between Endless runs (nest_upgrades.gd; an old save's Nest is turned into them as
## this opens). The Shire's burrow is bitten through to come here (Run.open_nest),
## and Play and Back both lead back out onto the Shire (docs/adr/0011). The picture is nest_page.gd: the
## warren under the street grown as a skill tree, five branches of tunnels from the
## Lead Rat's chamber, every upgrade a chamber of its own; an upgrade opens when its
## parent's first rank is bought (Nest.PARENTS). The words stand on the black at the
## left: the Bones held, the upgrade in focus (its branch, its name, what it does,
## where the next rank takes it, its ranks, its price, or what opens it), then Play
## and Back.
##
## Keys, pad and mouse: the arrows move the focus through the chambers by where they
## stand and out to Play and Back on the left; accept or a click buys the upgrade in
## focus; cancel goes back to the Shire. Left-dragging empty ground, the wheel
## (vertical / shift+wheel horizontal), the gamepad right stick, or arrows/WASD when
## no chamber has focus pan the zoomed tree within its clipped room. Play runs forward
## behind the swarm, Back and cancel back. Nothing holds input: a purchase digs while
## the next is made.
extends Control

const Areas := preload("res://scripts/modes/endless/areas.gd")
const Page := preload("res://scripts/ui/nest/nest_page.gd")
const Cuts := preload("res://scripts/ui/nest/nest_cuts.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const LessonLine := preload("res://scripts/modes/endless/first_night/lesson_line.gd")
const DigButton := preload("res://scripts/ui/nest/dig_button.gd")

const TITLE_SCENE := "res://scenes/ui/title.tscn"
const MARGIN := 72.0
const Y_BONES := 66.0
const Y_CHAMBER := 250.0
const Y_NAME := 287.0
const Y_LINE := 318.0
const LINE_H := 23.0
const Y_LEAN := 552.0
const Y_PLAY := 606.0
const Y_BACK := 656.0
const LESSON_FOOT := 45.0
const SIZE := 30
const SMALL := 19
const FADE_IN := 1.0
const DIM_INK := Color("#796b57")
const LINEN := Color("#d9c69c")
const ALERT := Color("#db654b")
## Panning speed in tree units per second (keyboard and gamepad right stick).
const PAN_SPEED := 360.0
## Mouse wheel pan distance per notch, in tree units.
const WHEEL_STEP := 64.0
## Gamepad right-stick deadzone for panning.
const STICK_DEADZONE := 0.22

var page: Page
var focus := ""
var leaving := false
var _buttons := {}
var _room_buttons: Control
var _claw_at := -10
var _refused_at := -10
var _bought_at := -10
var _bought_id := ""
var _words_step := -1
var _relayout := 0.0
var _dragging := false
var _hover_ready := false
var _opening := false
var _stick_event := Vector2.ZERO
## The Nest's lesson, on its first visit (the First Night's, docs/plan/first-night.md).
var _lesson: Control
## Its offer, "Dig this one out", a button under the warren (dig_button.gd), and the
## chamber it digs.
var dig: Button
var _dig_id := ""
var _dug := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	Nest.migrate()
	page = Page.new()
	page.name = "Page"
	page.reduced = UiKit.reduce_motion()
	page.wallet = Run.bones
	add_child(page)
	page.words.draw.connect(_draw_words)
	page.panned.connect(_on_panned)
	page.shown.connect(func() -> void:
		var swarm := get_node_or_null("/root/Transition")
		page.fade_in(0.2 if swarm != null and bool(swarm.call("is_running")) else FADE_IN))
	_room_buttons = Control.new()
	_room_buttons.name = "RoomButtons"
	_room_buttons.clip_contents = true
	_room_buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_room_buttons)
	for id: String in Nest.UPGRADES:
		_buttons[id] = _button(id, _room_buttons)
	_buttons["lean_pick"] = _button("lean_pick", self)
	_buttons["play"] = _button("play", self)
	_buttons["back"] = _button("back", self)
	_update_lean_label()
	_lay_out()
	if Nest.last_bought != "" and Cuts.NODES.has(Nest.last_bought) and Nest.rank(Nest.last_bought) > 0:
		page.center_on_chamber(Nest.last_bought, true)
	else:
		page.center_on_hub(true)
	resized.connect(func() -> void: _relayout = 0.25)
	_opening = true
	_first_focus().grab_focus()
	_opening = false
	if not Run.nest_taught:
		_teach.call_deferred()


func _process(delta: float) -> void:
	if _relayout > 0.0:
		_relayout -= delta
		if _relayout <= 0.0:
			_lay_out()
	if not leaving and page != null:
		var pan := _read_right_stick() + _read_key_pan()
		if pan != Vector2.ZERO:
			if pan.length_squared() > 1.0:
				pan = pan.normalized()
			_hover_ready = false
			page.pan_by(pan * PAN_SPEED * delta)
	if page != null and page.step != _words_step:
		_words_step = page.step
		if page.step - _claw_at <= 2 or page.step - _refused_at <= 5 or page.step - _bought_at <= 4:
			page.words.queue_redraw()


func _retrying() -> bool:
	return Run.night_return.is_empty() and Run.retry_area != ""


## After death focus Try again. Otherwise focus the cheapest available rank or Play.
func _first_focus() -> Button:
	if _retrying():
		return _buttons["play"]
	var best := ""
	var best_cost := 1 << 30
	var best_dist := INF
	for id: String in Nest.UPGRADES:
		if not Nest.can_buy(id):
			continue
		var c := Nest.cost(id)
		var n: Array = Cuts.NODES[id]
		var d := page.cam.distance_squared_to(Vector2(float(n[0]), float(n[1])))
		if best == "" or c < best_cost or (c == best_cost and d < best_dist):
			best = id
			best_cost = c
			best_dist = d
	return _buttons[best if best != "" else "play"]


## The black page itself, there from the first frame (the picture prints after).
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MenuArt.INK_COLOR)


func _page_scale() -> float:
	return size.y / 720.0 if size.y > 0.0 else 1.0


func _room_left_px() -> float:
	return page.fx0 * _page_scale() + page.position.x


## Maps a point in tree units to this Control's coordinates (for input / probes).
func tree_to_control(tree_pt: Vector2) -> Vector2:
	var p := page.tree_to_page(tree_pt)
	var k := _page_scale()
	return Vector2(p.x * k + page.position.x, p.y * k)


func _lean_open() -> bool:
	return Nest.rank("lean") > 0


func _update_lean_label() -> void:
	if not _buttons.has("lean_pick"):
		return
	var pick := Nest.chosen_lean()
	(_buttons["lean_pick"] as Button).accessibility_name = "Lean: %s" % (pick if pick != "" else "None")


func _lay_out() -> void:
	var k := _page_scale()
	page.scale = Vector2(k, k)
	page.position = Vector2(size.x * 0.5, 0.0)
	page.layout(size.x / k)
	_room_buttons.position = Vector2(page.fx0 * k + page.position.x, 0.0)
	_room_buttons.size = Vector2(page.room_w * k, size.y)
	var centres := {}
	var lean_on := _lean_open()
	var lb: Button = _buttons["lean_pick"]
	var lr := Rect2(Vector2(page.wx - 40.0, Y_LEAN - 32.0), Vector2(260.0, 42.0))
	lb.position = Vector2(lr.position.x * k + page.position.x, lr.position.y * k)
	lb.size = lr.size * k
	lb.visible = lean_on
	lb.disabled = not lean_on
	lb.focus_mode = Control.FOCUS_ALL if lean_on else Control.FOCUS_NONE
	lb.mouse_filter = Control.MOUSE_FILTER_STOP if lean_on else Control.MOUSE_FILTER_IGNORE
	if lean_on:
		centres["lean_pick"] = lr.get_center()
	for key: String in ["play", "back"]:
		var r := Rect2(Vector2(page.wx - 40.0, (Y_PLAY if key == "play" else Y_BACK) - 36.0), Vector2(260.0, 50.0))
		if _retrying():
			r = Rect2(page.wx + (150.0 if key == "back" else -28.0), Y_PLAY - 36.0, 166.0, 68.0)
		var b: Button = _buttons[key]
		b.position = Vector2(r.position.x * k + page.position.x, r.position.y * k)
		b.size = r.size * k
		centres[key] = r.get_center()
	for id: String in Nest.UPGRADES:
		centres[id] = page.fit_slot_center(id)
	_sync_buttons()
	_neighbours(centres)
	_place_lesson()


## The lesson's line and its button, centred on the warren (the right half) at the
## line's height.
func _place_lesson() -> void:
	var k := _page_scale()
	var mid := _room_left_px() + page.room_w * k * 0.5
	if _lesson != null:
		_lesson.set("centre_x", mid)
		_lesson.position.y = (LessonLine.FOOT - LESSON_FOOT) * k
	if dig != null and is_instance_valid(dig):
		dig.place(mid, size.y - LESSON_FOOT * k, k)


func _on_panned() -> void:
	if _room_buttons == null or _buttons.is_empty():
		return
	_hover_ready = false
	_sync_buttons()


## Keeps every chamber button's hit-test aligned with the panned and zoomed tree.
func _sync_buttons() -> void:
	var k := _page_scale()
	var room := page.room_rect()
	for id: String in Nest.UPGRADES:
		if not _buttons.has(id):
			continue
		var r := page.slot_rect(id)
		var b: Button = _buttons[id]
		b.position = Vector2((r.position.x - page.fx0) * k, r.position.y * k)
		b.size = r.size * k
		b.mouse_filter = Control.MOUSE_FILTER_STOP if room.intersects(r) else Control.MOUSE_FILTER_IGNORE


## Each way from each entry: the nearest one that lies that way.
func _neighbours(centres: Dictionary) -> void:
	var ways := {"top": Vector2.UP, "bottom": Vector2.DOWN, "left": Vector2.LEFT, "right": Vector2.RIGHT}
	for key: String in centres:
		var b: Button = _buttons[key]
		var c: Vector2 = centres[key]
		for side: String in ways:
			var dir: Vector2 = ways[side]
			var best := ""
			var score := INF
			for other: String in centres:
				if other == key:
					continue
				var d: Vector2 = centres[other] - c
				var along := d.dot(dir)
				if along <= 4.0:
					continue
				var s := along + 2.2 * absf(d.dot(dir.orthogonal()))
				if s < score:
					score = s
					best = other
			b.set("focus_neighbor_" + side, b.get_path_to(_buttons[best]) if best != "" else b.get_path())


# ---------------------------------------------------------------------- the entries
func _button(key: String, parent: Node) -> Button:
	var b := Button.new()
	b.name = key.capitalize().replace(" ", "")
	b.flat = true
	b.text = ""
	b.focus_mode = Control.FOCUS_ALL
	b.accessibility_name = key.capitalize() if not Nest.UPGRADES.has(key) else Nest.name_of(key)
	for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	b.focus_entered.connect(_on_focus.bind(key))
	b.mouse_entered.connect(func() -> void:
		if not leaving and not _dragging and _hover_ready:
			b.grab_focus())
	b.pressed.connect(_choose.bind(key))
	parent.add_child(b)
	return b


func _on_focus(key: String) -> void:
	if key == focus:
		return
	focus = key
	_claw_at = page.step
	var is_chamber := Nest.UPGRADES.has(key)
	# The pointer can stay on Dig while the keys change the preview.
	# Click and Accept must always buy the same previewed chamber.
	if is_instance_valid(dig):
		_dig_id = key if is_chamber and Nest.can_buy(key) else ""
		dig.visible = _dig_id != ""
	page.light(key if is_chamber else "")
	if is_chamber and not _opening:
		page.ensure_visible(key)
	page.words.queue_redraw()


func _clear_focus() -> void:
	var foc: Control = get_viewport().gui_get_focus_owner()
	if foc != null:
		foc.release_focus()
	if focus != "":
		focus = ""
		if is_instance_valid(dig):
			_dig_id = ""
			dig.hide()
		page.light("")
		page.words.queue_redraw()


func _focus_hovered(pos: Vector2) -> void:
	if leaving or _dragging:
		return
	for key: String in ["lean_pick", "play", "back"]:
		var b: Button = _buttons[key]
		if b.visible and not b.disabled and b.get_global_rect().has_point(pos):
			if focus != key:
				b.grab_focus()
			return
	if pos.x < _room_left_px():
		return
	# Over the lesson's button: the chamber it digs, not the one under it.
	if dig != null and is_instance_valid(dig) and dig.visible and not dig.disabled and dig.get_global_rect().has_point(pos):
		if _dig_id != "" and focus != _dig_id:
			_buttons[_dig_id].grab_focus()
		return
	for id: String in Nest.UPGRADES:
		var b: Button = _buttons[id]
		if b.mouse_filter != Control.MOUSE_FILTER_IGNORE and b.get_global_rect().has_point(pos):
			if focus != id:
				b.grab_focus()
			return


## The entry by its key, as a player would press it; the film uses it.
func choose(key: String) -> void:
	if _buttons.has(key):
		_buttons[key].grab_focus()
	_choose(key)


func _choose(key: String) -> void:
	if leaving:
		return
	match key:
		"lean_pick":
			if _lean_open():
				Nest.cycle_lean(1)
				_update_lean_label()
				page.words.queue_redraw()
		"play":
			_play()
		"back":
			_back()
		_:
			if _buttons.has(key) and focus != key:
				_buttons[key].grab_focus()
			buy(key)


## Buys the next rank of `id` when the Bones will pay for it.
func buy(id: String) -> bool:
	var price := Nest.cost(id)
	if not Nest.buy(id):
		_refused_at = page.step
		page.refused(id)
		page.ensure_visible(id)
		page.words.queue_redraw()
		return false
	page.wallet = Run.bones
	page.bought(id, Nest.rank(id) - 1, price)
	_bought_at = page.step
	_bought_id = id
	if _lesson != null and not _dug:
		_dug = true
		_dig_id = ""
		if dig != null and is_instance_valid(dig):
			dig.go()
		dig = null
		_lesson.say("Dug out for every Run. Play to continue.", "ui_accept")
		# The line asks for the key to go on: it is Play's now, not another rank's.
		_buttons["play"].grab_focus()
	if id == "lean":
		_update_lean_label()
		_lay_out()
	page.frame_purchase(id)
	page.words.queue_redraw()
	return true


## Return to a lesson first, then retry a lost Run, otherwise open the Shire.
func _play() -> void:
	leaving = true
	_taught()
	if not Run.night_return.is_empty():
		Run.start_first_night(int(Run.night_return.get("lesson", 0)), Run.night_return.get("snapshot", {}))
		return
	if _retrying():
		Run.start_in(Run.retry_area)
		return
	Run.open_shire(true)


## Back: to the Shire, the swarm running right to left (or up to the night).
func _back() -> void:
	leaving = true
	_taught()
	if not Run.night_return.is_empty():
		Run.start_first_night(int(Run.night_return.get("lesson", 0)), Run.night_return.get("snapshot", {}))
		return
	Run.open_shire(false)


## The first visit's lesson: what Bones buy here, pointed at the cheapest chamber
## that is open; and, when they will not pay for it, where Bones come from.
func _teach() -> void:
	_lesson = LessonLine.new()
	_lesson.name = "Lesson"
	add_child(_lesson)
	_place_lesson()
	_lesson.say("Spend Bones to dig chambers. Their upgrades last for every Run.")
	get_tree().create_timer(2.8).timeout.connect(_show_dig_lesson, CONNECT_ONE_SHOT)


func _show_dig_lesson() -> void:
	if leaving or not is_inside_tree() or _dug:
		return
	var best := ""
	for id: String in Nest.UPGRADES:
		if Nest.is_open(id) and Nest.cost(id) > 0 and (best == "" or Nest.cost(id) < Nest.cost(best)):
			best = id
	if best != "" and _buttons.has(best):
		_buttons[best].grab_focus()
	if best != "" and Nest.can_buy(best):
		_lesson.clear()
		_dig_id = best
		dig = DigButton.new()
		dig.name = "Dig"
		dig.pressed.connect(func() -> void:
			if _dig_id != "" and focus == _dig_id and not leaving:
				choose(focus))
		add_child(dig)
		_place_lesson()
	else:
		_lesson.say("Earn more Bones by killing folk and beasts.")


func _taught() -> void:
	if _lesson != null and not Run.nest_taught:
		Run.nest_taught = true
		Run.save_run()


func _gui_input(event: InputEvent) -> void:
	if leaving:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and mb.position.x >= _room_left_px():
			_dragging = true
			_hover_ready = false
			_clear_focus()
			accept_event()


func _input(event: InputEvent) -> void:
	if leaving:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_dragging = false
			return
		if mb.pressed:
			var factor := mb.factor if mb.factor > 0.0 else 1.0
			var wstep := WHEEL_STEP * factor
			var wdelta := Vector2.ZERO
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				wdelta = Vector2(-wstep, 0.0) if mb.shift_pressed else Vector2(0.0, -wstep)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				wdelta = Vector2(wstep, 0.0) if mb.shift_pressed else Vector2(0.0, wstep)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_LEFT:
				wdelta = Vector2(-wstep, 0.0)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
				wdelta = Vector2(wstep, 0.0)
			if wdelta != Vector2.ZERO:
				_hover_ready = false
				page.nudge_pan(wdelta)
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _dragging:
			var denom := maxf(0.01, _page_scale() * page.tree_scale())
			page.pan_by(-mm.relative / denom)
			get_viewport().set_input_as_handled()
			return
		if mm.relative.length_squared() > 0.25:
			_hover_ready = true
			_focus_hovered(mm.position)
	elif event is InputEventJoypadMotion:
		var jm := event as InputEventJoypadMotion
		if jm.axis == JOY_AXIS_RIGHT_X:
			_stick_event.x = jm.axis_value
		elif jm.axis == JOY_AXIS_RIGHT_Y:
			_stick_event.y = jm.axis_value
	elif event is InputEventKey:
		var ek := event as InputEventKey
		if get_viewport().gui_get_focus_owner() == null and ek.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			get_viewport().set_input_as_handled()


func _read_right_stick() -> Vector2:
	var v := _stick_event
	for dev: int in Input.get_connected_joypads():
		var j := Vector2(Input.get_joy_axis(dev, JOY_AXIS_RIGHT_X), Input.get_joy_axis(dev, JOY_AXIS_RIGHT_Y))
		if j.length_squared() > v.length_squared():
			v = j
	var mag := v.length()
	if mag <= STICK_DEADZONE:
		return Vector2.ZERO
	return v.normalized() * minf(1.0, (mag - STICK_DEADZONE) / (1.0 - STICK_DEADZONE))


func _read_key_pan() -> Vector2:
	if Nest.UPGRADES.has(focus):
		return Vector2.ZERO
	var v := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_A):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_D):
		v.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_W):
		v.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_S):
		v.y += 1.0
	if get_viewport().gui_get_focus_owner() == null:
		if Input.is_key_pressed(KEY_LEFT):
			v.x -= 1.0
		if Input.is_key_pressed(KEY_RIGHT):
			v.x += 1.0
		if Input.is_key_pressed(KEY_UP):
			v.y -= 1.0
		if Input.is_key_pressed(KEY_DOWN):
			v.y += 1.0
	return v.normalized() if v.length_squared() > 1.0 else v


func _unhandled_input(event: InputEvent) -> void:
	if leaving:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


# ---------------------------------------------------------------------- the words
func _draw_words() -> void:
	var w: Node2D = page.words
	var font := UiKit.body_font()
	var x := page.wx
	var room := page.fx0 - x - 28.0
	page.draw_bone_mark(w, Vector2(x + 13.0, Y_BONES - 13.0), 0.34)
	var balance := Nest.digits(Run.bones)
	w.draw_string(font, Vector2(x + 38.0, Y_BONES), balance, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, MenuArt.BONE_COLOR)
	var label := x + 49.0 + font.get_string_size(balance, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x
	w.draw_string(font, Vector2(label, Y_BONES), "Bones", HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, LINEN)
	var id := focus if Nest.UPGRADES.has(focus) else ""
	var j := page.step - _bought_at
	var strike := not page.reduced and j >= 0 and j < 4 and id == _bought_id
	var height := 104.0 * float([0.87, 1.09, 0.97, 1.0][j]) if strike else 104.0
	page.draw_engraving(id, Vector2(x + 98, 159), height)
	if id == "":
		var ranks := Nest.ranks_bought()
		w.draw_string(font, Vector2(x, Y_NAME), "The Nest", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, MenuArt.BONE_COLOR)
		var total := Nest.ranks_total()
		var progress := "%d / %d ranks" % [ranks, total] if ranks < total else "All ranks dug out"
		w.draw_string(font, Vector2(x, Y_LINE), progress, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, LINEN)
		if ranks < total:
			var y := Y_LINE + 40.0
			for line in _wrap(font, "Spend Bones to keep an upgrade for every Run.", room, SMALL):
				w.draw_string(font, Vector2(x, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, LINEN)
				y += LINE_H
	else:
		_draw_upgrade(w, font, id, x, room)
	_draw_play_back(w, font, x)


func _draw_upgrade(w: Node2D, font: Font, id: String, x: float, room: float) -> void:
	w.draw_string(font, Vector2(x, Y_CHAMBER), Nest.CHAMBER_NAMES[Nest.chamber(id)], HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, LINEN)
	var title := Nest.name_of(id)
	var px := mini(34, floori(34.0 * room / maxf(1.0, font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x)))
	w.draw_string(font, Vector2(x, Y_NAME), title, HORIZONTAL_ALIGNMENT_LEFT, -1, px, MenuArt.BONE_COLOR)
	var y := Y_LINE
	for line in _wrap(font, Nest.line(id), room, SMALL):
		w.draw_string(font, Vector2(x, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, LINEN)
		y += LINE_H
	w.draw_string(font, Vector2(x, y + 9), Nest.numbers(id), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, MenuArt.BONE_COLOR)
	var refused := page.step - _refused_at <= 4
	var warn := ALERT if refused else LINEN
	if not Nest.is_open(id):
		var need := "Opens with %s" % Nest.name_of(Nest.parent(id))
		y += 52.0
		for line in _wrap(font, need, room, SMALL):
			w.draw_string(font, Vector2(x, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, warn)
			y += LINE_H
		return
	var rank := Nest.rank(id)
	var top := Nest.top(id)
	y = maxf(y + 51.0, 426.0)
	for i in top:
		var head := Vector2(x + 4.0 + i * 13.0, y - 18.0 + float(i % 3))
		var foot := head + Vector2(-2.2, 20.0)
		w.draw_colored_polygon(PackedVector2Array([head + Vector2(-2.6, 0.6), head + Vector2(3.0, -0.8), foot + Vector2(1.0, 0), foot - Vector2(2, 0)]), MenuArt.BONE_COLOR if i < rank else DIM_INK)
	var count := "Full" if rank == top else "Rank %d / %d" % [rank, top]
	w.draw_string(font, Vector2(x + top * 13.0 + 8.0, y), count, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, LINEN)
	var price := Nest.cost(id)
	if price < 0:
		return
	y += 44.0
	var shake := 2.0 * sin(page.step * 2.2) if refused and not page.reduced else 0.0
	page.draw_bone_mark(w, Vector2(x + 10, y - 9), 0.23)
	w.draw_string(font, Vector2(x + 28 + shake, y), Nest.digits(price), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, ALERT if refused else MenuArt.BONE_COLOR)
	if price > Run.bones:
		w.draw_string(font, Vector2(x, y + 26), "1 Bone short" if price - Run.bones == 1 else "%s Bones short" % Nest.digits(price - Run.bones), HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, warn)


## Starting Lean (when bought), Play and Back, the claw at the one in focus.
func _draw_play_back(w: Node2D, font: Font, x: float) -> void:
	if _lean_open():
		var pick := Nest.chosen_lean()
		var label := "Lean: " + (pick if pick != "" else "—")
		w.draw_string(font, Vector2(x, Y_LEAN), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, MenuArt.BONE_COLOR if focus == "lean_pick" else LINEN)
	if _retrying():
		w.draw_string(font, Vector2(x, Y_PLAY + 28.0), Areas.name_of(Run.retry_area), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LINEN)
	for key in ["play", "back"]:
		if _retrying():
			var dx := 178.0 if key == "back" else 0.0
			w.draw_string(font, Vector2(x + dx, Y_PLAY), "The Shire" if key == "back" else "Try again", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, MenuArt.BONE_COLOR if focus == key else LINEN)
			continue
		var yy := Y_PLAY if key == "play" else Y_BACK
		w.draw_string(font, Vector2(x, yy), key.capitalize(), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.BONE_COLOR if focus == key else LINEN)
	if focus == "lean_pick" or focus == "play" or focus == "back":
		var cuts := 1 if page.step - _claw_at < 1 and not page.reduced else 3
		var cy := Y_LEAN if focus == "lean_pick" else (Y_PLAY if focus == "play" else Y_BACK)
		if _retrying() and focus == "back":
			x += 178.0
			cy = Y_PLAY
		for j in cuts:
			var a := Vector2(x - 40.0 + j * 7.0, cy - (21.0 if focus == "lean_pick" else 25.0) + j * 1.5)
			var b := a + Vector2(14.0, 19.0)
			var n := (b - a).normalized().orthogonal() * (1.9 - j * 0.3)
			w.draw_colored_polygon(PackedVector2Array([a - n * 0.3, a + n, b]), MenuArt.RED_COLOR)


## The words of `text` in lines no wider than `room`.
func _wrap(font: Font, text: String, room: float, px: int) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for word in text.split(" ", false):
		var trial := word if line == "" else line + " " + word
		if line != "" and font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room:
			out.append(line)
			line = word
		else:
			line = trial
	if line != "":
		out.append(line)
	return out
