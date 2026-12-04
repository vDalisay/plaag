## The Nest (GLOSSARY: Nest), scenes/nest.tscn: where Bones buy lasting upgrades
## between Endless runs. The end of a run comes here (data/endless/config.tres
## nest_scene) and so does the title's The Nest. The picture is nest_page.gd: the
## warren under the street grown as a skill tree, five branches of tunnels from the
## Lead Rat's chamber, every upgrade a chamber of its own; an upgrade opens when its
## parent's first rank is bought (Nest.PARENTS). The words stand on the black at the
## left: the Bones held, the upgrade in focus (its branch, its name, what the next
## rank gives, its ranks, its price, or what opens it), then Play and Back.
##
## Keys, pad and mouse: the arrows move the focus through the chambers by where they
## stand and out to Play and Back on the left; accept or a click buys the upgrade in
## focus; cancel goes back to the title. Play runs forward behind the swarm, Back
## and cancel back. Nothing holds input: a purchase digs while the next is made.
extends Control

const Page := preload("res://scripts/ui/nest/nest_page.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

const TITLE_SCENE := "res://scenes/ui/title.tscn"
const MARGIN := 72.0
const Y_BONES := 118.0
const Y_CHAMBER := 284.0
const Y_NAME := 322.0
const Y_LINE := 356.0
const LINE_H := 23.0
const Y_PLAY := 606.0
const Y_BACK := 656.0
const SIZE := 30
const SMALL := 18
const FADE_IN := 1.0
const DIM_INK := Color("#4a3e33")

var page: Page
var focus := ""
var leaving := false
var _buttons := {}
var _claw_at := -10
var _refused_at := -10
var _relayout := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	page = Page.new()
	page.name = "Page"
	page.reduced = UiKit.reduce_motion()
	page.wallet = Run.bones
	add_child(page)
	page.words.draw.connect(_draw_words)
	page.shown.connect(func() -> void:
		var swarm := get_node_or_null("/root/Transition")
		page.fade_in(0.2 if swarm != null and bool(swarm.call("is_running")) else FADE_IN))
	for id: String in Nest.UPGRADES:
		_buttons[id] = _button(id)
	_buttons["play"] = _button("play")
	_buttons["back"] = _button("back")
	_lay_out()
	resized.connect(func() -> void: _relayout = 0.25)
	_first_focus().grab_focus()


func _process(delta: float) -> void:
	if _relayout > 0.0:
		_relayout -= delta
		if _relayout <= 0.0:
			_lay_out()
	if page != null and (page.step - _claw_at <= 2 or page.step - _refused_at <= 4):
		page.words.queue_redraw()


## Where the focus starts: the cheapest rank the Bones will buy, else Play.
func _first_focus() -> Button:
	var best := ""
	for id: String in Nest.UPGRADES:
		if Nest.can_buy(id) and (best == "" or Nest.cost(id) < Nest.cost(best)):
			best = id
	return _buttons[best if best != "" else "play"]


## The black page itself, there from the first frame (the picture prints after).
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MenuArt.INK_COLOR)


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	page.scale = Vector2(k, k)
	page.position = Vector2(size.x * 0.5, 0.0)
	page.layout(size.x / k)
	var centres := {}
	for key: String in _buttons:
		var r: Rect2
		if key == "play" or key == "back":
			r = Rect2(Vector2(page.wx - 40.0, (Y_PLAY if key == "play" else Y_BACK) - 36.0), Vector2(260.0, 50.0))
		else:
			r = page.slot_rect(key)
		var b: Button = _buttons[key]
		b.position = Vector2(r.position.x * k + page.position.x, r.position.y * k)
		b.size = r.size * k
		centres[key] = r.get_center()
	# Small boxes over big ones, so a click finds the nearer thing.
	var order := _buttons.keys()
	order.sort_custom(func(a: String, b: String) -> bool: return _buttons[a].size.length() > _buttons[b].size.length())
	for key: String in order:
		move_child(_buttons[key], -1)
	_neighbours(centres)


## Each way from each entry: the nearest one that lies that way.
func _neighbours(centres: Dictionary) -> void:
	var ways := {"top": Vector2.UP, "bottom": Vector2.DOWN, "left": Vector2.LEFT, "right": Vector2.RIGHT}
	for key: String in _buttons:
		var b: Button = _buttons[key]
		var c: Vector2 = centres[key]
		for side: String in ways:
			var dir: Vector2 = ways[side]
			var best := ""
			var score := INF
			for other: String in _buttons:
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
func _button(key: String) -> Button:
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
		if not leaving:
			b.grab_focus())
	b.pressed.connect(_choose.bind(key))
	add_child(b)
	return b


func _on_focus(key: String) -> void:
	if key == focus:
		return
	focus = key
	_claw_at = page.step
	page.light(key if Nest.UPGRADES.has(key) else "")
	page.words.queue_redraw()


## The entry by its key, as a player would press it; the film uses it.
func choose(key: String) -> void:
	if _buttons.has(key):
		_buttons[key].grab_focus()
	_choose(key)


func _choose(key: String) -> void:
	if leaving:
		return
	match key:
		"play":
			_play()
		"back":
			_back()
		_:
			buy(key)


## Buys the next rank of `id` when the Bones will pay for it.
func buy(id: String) -> bool:
	var price := Nest.cost(id)
	if not Nest.buy(id):
		_refused_at = page.step
		page.refused(id)
		page.words.queue_redraw()
		return false
	page.wallet = Run.bones
	page.bought(id, Nest.rank(id) - 1, price)
	page.words.queue_redraw()
	return true


## Play: forward into a run behind the swarm.
func _play() -> void:
	leaving = true
	Run.go(Run.config.round_scene, true)


## Back: to the title, the swarm running right to left.
func _back() -> void:
	leaving = true
	Run.go(TITLE_SCENE, false)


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
	# The Bones held.
	page.draw_bone_mark(w, Vector2(x + 13.0, Y_BONES - 13.0), 0.3)
	w.draw_string(font, Vector2(x + 38.0, Y_BONES), str(Run.bones), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, MenuArt.BONE_COLOR)
	# The upgrade in focus.
	if Nest.UPGRADES.has(focus):
		var id := focus
		w.draw_string(font, Vector2(x, Y_CHAMBER), Nest.CHAMBER_NAMES[Nest.chamber(id)], HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, MenuArt.GREY_COLOR)
		w.draw_string(font, Vector2(x, Y_NAME), Nest.name_of(id), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.BONE_COLOR)
		var lines := _wrap(font, Nest.line(id), room, SMALL)
		var y := Y_LINE
		for l in lines:
			w.draw_string(font, Vector2(x, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, MenuArt.GREY_COLOR)
			y += LINE_H
		if not Nest.is_open(id):
			y += 12.0
			w.draw_string(font, Vector2(x, y), "Opens with %s" % Nest.name_of(Nest.parent(id)), HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, MenuArt.RED_COLOR)
			_draw_play_back(w, font, x)
			return
		# its ranks: a tally cut for each, bone when bought
		y += 18.0
		var r := Nest.rank(id)
		for i in Nest.top(id):
			var top := Vector2(x + 3.0 + i * 13.0, y - 20.0)
			var foot := top + Vector2(-1.5, 21.0)
			w.draw_colored_polygon(PackedVector2Array([top + Vector2(-2.2, 0.6), top + Vector2(2.4, -0.4), foot + Vector2(1.0, 0.0), foot + Vector2(-0.6, 0.4)]),
				MenuArt.BONE_COLOR if i < r else DIM_INK)
		var price := Nest.cost(id)
		if price >= 0:
			y += 40.0
			var refused := page.step - _refused_at <= 4
			var col := MenuArt.RED_COLOR if refused else (MenuArt.BONE_COLOR if Run.bones >= price else MenuArt.GREY_COLOR)
			page.draw_bone_mark(w, Vector2(x + 10.0, y - 9.0), 0.2, Color(1, 1, 1, 1) if Run.bones >= price else Color(0.55, 0.5, 0.45, 1))
			w.draw_string(font, Vector2(x + 28.0 + (2.0 * sin(page.step * 2.2) if refused and not page.reduced else 0.0), y), str(price), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, col)
	_draw_play_back(w, font, x)


## Play and Back, the claw at the one in focus.
func _draw_play_back(w: Node2D, font: Font, x: float) -> void:
	for key in ["play", "back"]:
		var yy := Y_PLAY if key == "play" else Y_BACK
		w.draw_string(font, Vector2(x, yy), key.capitalize(), HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, MenuArt.BONE_COLOR if focus == key else MenuArt.GREY_COLOR)
	if focus == "play" or focus == "back":
		var cuts := 1 if page.step - _claw_at < 1 and not page.reduced else 3
		var cy := Y_PLAY if focus == "play" else Y_BACK
		for j in cuts:
			var a := Vector2(x - 40.0 + j * 7.0, cy - 25.0 + j * 1.5)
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
