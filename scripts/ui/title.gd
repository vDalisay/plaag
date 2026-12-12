## The title screen (scenes/ui/title.tscn, the project's main scene). A black page:
## a heaving hill of carved rats under a plain bone moon, a bare tree on it with the
## Hanged King in it and crows, the crowned Lead Rat on the top (menus/title_page.gd
## draws it), and three plain words on the left: Play, Settings, Quit. The pile
## turns and looks as the focus moves through them. Play: the crows burst up and
## away and the Transition's swarm crosses the screen left to right with the Shire
## behind it (docs/adr/0011), where the Lead Rat walks to a threshold and bites
## through it to start a run. Plaag is one game (docs/adr/0007).
##
## The first Play ever shows the telling first (scenes/ui/story.tscn: eight plates,
## how the Lead Rat came to be) and goes on from it into the First Night, the
## tutorial (docs/adr/0013), and from that to the Shire; every later Play goes to
## the Shire, where the First Night stands as a tree to be walked again. The Nest and the Starstone (the telling again) are
## places on the Shire now, bitten into like the thresholds.
##
## Keys, pad and mouse: up / down or the mouse move the focus, accept or a click
## chooses, cancel moves the focus to Quit. Reduced motion holds the drawings and
## every change is a short fade. Settings opens and closes behind the swarm too.
##
## Forwarding (keeps every round debug flag working with the title as the main
## scene): when OS.get_cmdline_user_args() holds any argument other than the
## title's own (--screenshot=, --screenshot-delay=, --title, --settings-test,
## --menu-film...), the title goes straight to the round without building anything;
## --shire (and the Shire's own --shire-* flags) open the Shire instead.
## Launching res://scenes/ui/title.tscn explicitly (the path is in
## OS.get_cmdline_args()) or passing --title always shows the title.
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

const Page := preload("res://scripts/ui/menus/title_page.gd")
const SETTINGS_SCENE := "res://scenes/ui/settings_panel.tscn"
const STORY_SCENE := "res://scenes/ui/story.tscn"
const OWN_FLAGS := ["--title", "--settings-test"]
const OWN_PREFIXES := ["--screenshot=", "--screenshot-delay=", "--menu-film"]
const ENTRIES := ["Play", "Settings", "Quit"]
const SETTINGS := 1
const QUIT := 2
const MARGIN := 84.0
const NAME_Y := 236.0
const FIRST_Y := 336.0
const LINE := 50.0
const SIZE := 30
const NAME_SIZE := 58
const FADE_IN := 1.4

var page: Page
var focus := 0
var leaving := false
var _buttons: Array[Button] = []
var _settings_panel: Node
var _in_settings := false
var _claw_at := -10
var _relayout := 0.0


func _ready() -> void:
	if _wants_shire():
		set_process(false)
		(func() -> void: get_tree().change_scene_to_file(Run.SHIRE_SCENE)).call_deferred()
		return
	if _should_forward():
		set_process(false)
		(func() -> void: get_tree().change_scene_to_file(Run.config.round_scene)).call_deferred()
		return
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	page = Page.new()
	page.name = "Page"
	page.reduced = UiKit.reduce_motion()
	page.fewer = int(Settings.get("effects_level")) == 0 if Settings.get("effects_level") != null else false
	add_child(page)
	page.words.draw.connect(_draw_words)
	page.shown.connect(_on_shown)
	for i in ENTRIES.size():
		_buttons.append(_entry_button(i))
	var n := _buttons.size()
	for i in n:
		var b := _buttons[i]
		b.focus_neighbor_top = b.get_path_to(_buttons[posmod(i - 1, n)])
		b.focus_neighbor_bottom = b.get_path_to(_buttons[posmod(i + 1, n)])
		b.focus_neighbor_left = b.get_path()
		b.focus_neighbor_right = b.get_path()
	_lay_out()
	resized.connect(func() -> void: _relayout = 0.25)
	_buttons[0].grab_focus()
	_apply_debug_args()


## True when the Shire is asked for from the command line (--shire, --shire-*), and
## no flag that starts a run straight away (--area=, a probe) is given with it.
static func _wants_shire() -> bool:
	var args := OS.get_cmdline_user_args()
	var shire := false
	for a in args:
		if a == "--shire" or a.begins_with("--shire-"):
			shire = true
		elif a.begins_with("--area=") or a.begins_with("--endless-"):
			return false
	return shire


## True when a user argument is not one of the title's own and the title was
## not asked for explicitly.
static func _should_forward() -> bool:
	var args := OS.get_cmdline_user_args()
	if args.has("--title"):
		return false
	for a in OS.get_cmdline_args():
		if a.ends_with("scenes/ui/title.tscn"):
			return false
	for a in args:
		if a.begins_with("--menu-film") or a.begins_with("--loading-film"):
			return false
	for a in args:
		if a in OWN_FLAGS:
			continue
		var own := false
		for p: String in OWN_PREFIXES:
			if a.begins_with(p):
				own = true
		if not own:
			return true
	return false


func _process(delta: float) -> void:
	if _relayout > 0.0:
		_relayout -= delta
		if _relayout <= 0.0:
			_lay_out()
	if page != null and page.step - _claw_at <= 2:
		page.words.queue_redraw()


## The black page itself, there from the first frame (the picture prints after).
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MenuArt.INK_COLOR)


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	page.scale = Vector2(k, k)
	page.position = Vector2(size.x * 0.5, 0.0)
	var w := size.x / k
	page.layout(w)
	for i in _buttons.size():
		var b := _buttons[i]
		b.position = Vector2(MARGIN - 40.0, _entry_y(i) - 36.0) * k
		b.size = Vector2(300.0, LINE) * k


## The baseline of entry i.
func _entry_y(i: int) -> float:
	return FIRST_Y + LINE * i


func _on_shown() -> void:
	# Behind the swarm the picture is up as it runs off; from the black of a cold
	# start it fades in slowly, the eyes first.
	var swarm := get_node_or_null("/root/Transition")
	if swarm != null and bool(swarm.call("is_running")):
		page.fade_in(0.2, 0.0)
	else:
		page.fade_in(FADE_IN)
	if not leaving:
		get_tree().create_timer(0.9 if not page.reduced else 0.2).timeout.connect(func() -> void:
			if is_instance_valid(page) and not leaving:
				_look(focus))


# ---------------------------------------------------------------------- the menu
func _entry_button(i: int) -> Button:
	var b := Button.new()
	b.name = ENTRIES[i].replace(" ", "")
	b.flat = true
	b.text = ""
	b.focus_mode = Control.FOCUS_ALL
	for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	b.focus_entered.connect(_on_focus.bind(i))
	b.mouse_entered.connect(func() -> void:
		if not _in_settings and not leaving:
			b.grab_focus())
	b.pressed.connect(_choose.bind(i))
	add_child(b)
	return b


func _on_focus(i: int) -> void:
	if i == focus and _claw_at >= 0:
		return
	focus = i
	_claw_at = page.step if page != null else 0
	if page != null and page.ready_art:
		_look(i)
	if page != null:
		page.words.queue_redraw()


func _look(i: int) -> void:
	page.look(i, Vector2(-page.half + MARGIN + 60.0, _entry_y(i) - 10.0))


## The menu by its index; the film uses it as a player would.
func choose(i: int) -> void:
	if i < _buttons.size():
		_buttons[i].grab_focus()
	_choose(i)


func _choose(i: int) -> void:
	if leaving or _in_settings:
		return
	match i:
		0:
			play()
		SETTINGS:
			_open_settings()
		QUIT:
			get_tree().quit()


## Play: the crows burst up and away and the swarm brings the Shire in behind it;
## the very first Play brings the telling and then a run in the Town.
func play() -> void:
	if leaving:
		return
	leaving = true
	for b in _buttons:
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if DisplayServer.get_name() == "headless":
		Run.start_round()
		return
	page.scatter()
	if not bool(Settings.get("story_seen")) and ResourceLoader.exists(STORY_SCENE):
		# The Telling, then the First Night (docs/adr/0013), then the Shire.
		get_tree().root.set_meta(&"story_after", "round" if Run.first_night_done else "night")
		Run.go(STORY_SCENE, true, true)
		return
	Run.go(Run.SHIRE_SCENE, true, true)


func _open_settings() -> void:
	if _in_settings or not ResourceLoader.exists(SETTINGS_SCENE):
		return
	for b in _buttons:
		b.focus_mode = Control.FOCUS_NONE
	_in_settings = true
	var open := func() -> void:
		_settings_panel = (load(SETTINGS_SCENE) as PackedScene).instantiate()
		add_child(_settings_panel)
		_settings_panel.connect("closed", _on_settings_closed)
	if not Transition.cover(true, open):
		_in_settings = false
		for b in _buttons:
			b.focus_mode = Control.FOCUS_ALL


## The panel has closed itself behind the swarm (settings_panel.gd covers its close).
func _on_settings_closed() -> void:
	_settings_panel = null
	_in_settings = false
	for b in _buttons:
		b.focus_mode = Control.FOCUS_ALL
	page.reduced = UiKit.reduce_motion()
	_buttons[SETTINGS].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if _in_settings or leaving:
		return
	# A click or a touch off the words takes the focus from them; the next press from
	# the keys or a pad gives it back to the word still lit, and accept chooses it.
	if get_viewport().gui_get_focus_owner() == null and UiKit.wakes_focus(event):
		get_viewport().set_input_as_handled()
		_buttons[focus].grab_focus()
		if event.is_action_pressed("ui_accept"):
			_choose(focus)
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_buttons[QUIT].grab_focus()


# ---------------------------------------------------------------------- the words
## Plain type on the black, under the hill so the wave takes it too.
func _draw_words() -> void:
	var w: Node2D = page.words
	var font := UiKit.body_font()
	var x := -page.half + MARGIN
	w.draw_string(font, Vector2(x, NAME_Y - 9), "Black Death", HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, MenuArt.BONE_COLOR)
	w.draw_string(font, Vector2(x + 2, NAME_Y + 24), "Rise of the Rat King", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, MenuArt.BONE_COLOR)
	for i in ENTRIES.size():
		var col := MenuArt.BONE_COLOR if i == focus else Color(MenuArt.DIMS[1])
		w.draw_string(font, Vector2(x, FIRST_Y + LINE * i), ENTRIES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, col)
	# The claw at the chosen word: one cut, then three.
	var cuts := 1 if page.step - _claw_at < 1 and not page.reduced else 3
	var y := _entry_y(focus)
	MenuArt.claw(w, Vector2(x - 40.0, y - 25.0), cuts)


# ---------------------------------------------------------------------- debug
func _apply_debug_args() -> void:
	var shot := ""
	var delay := 3.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			shot = arg.trim_prefix("--screenshot=")
		elif arg.begins_with("--screenshot-delay="):
			delay = float(arg.trim_prefix("--screenshot-delay="))
		elif arg == "--settings-test":
			_open_settings.call_deferred()
	if shot != "":
		_screenshot(shot, delay)


func _screenshot(path: String, delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	get_tree().quit()
