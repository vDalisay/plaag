## The Endless pause (the `pause` action; the HUD opens it, never after the run has
## ended). The street freezes and carved rats gnaw it away from the left until a
## black torn half remains (six drawings at 12 a second, 0.5 s), still chewing at
## its edge: the HUD health mark's snarling head (menus.py gnaw0-5, two kin), worrying
## the paper. On the black: Resume, Settings, End the run, Quit, the word in focus marked
## by the red claw, and beside them the run so far in cut marks and woodcut figures,
## no words: the HUD toll's skull and the Death Toll, two links (the last red) and the
## Chain, an hourglass and the time; under them the Perks held as tokens (each leaf's
## window and emblem and its stacks cut under it). The hidden lean is never shown.
## Resume pushes the paper back (four drawings) and the street runs again.
##
## End the run and Quit ask for a second press (the word turns red, a red gash cut under
## it). End the run
## kills the Lead Rat, so the run ends as it always does (results, then the Bones);
## Quit goes to the title and the run is lost. `pause` or cancel backs out one
## level: settings, then an armed word, then the menu itself.
##
## The swarm (gnaw_swarm.gd) gnaws with them: small rats between and behind the heads,
## and red eyes in pairs in the black, thickest at the edge and thinning to the left,
## with a clear field round the words, the marks and the tokens.
##
## The pause menu's face (open, close, is_open, director, resumed), which the HUD
## opens. Reduced motion: no gnawing, the half is there at once.
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const RunClock := preload("res://scripts/game/run_clock.gd")
const Swarm := preload("res://scripts/ui/menus/gnaw_swarm.gd")

signal resumed

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const PickerCuts := preload("res://scripts/modes/endless/picker_cuts.gd")
const SETTINGS_SCENE := "res://scenes/ui/settings_panel.tscn"
const TITLE_SCENE := "res://scenes/ui/title.tscn"
const STEP := 1.0 / 12.0
## The bitten edge by drawing, as a share of the final edge.
const OPEN := [0.06, 0.26, 0.54, 0.8, 0.94, 1.0]
const CLOSE := [0.8, 0.5, 0.2, 0.0]
const ENTRIES := ["Resume", "Settings", "End the run", "Quit"]
const MARGIN := 84.0
const FIRST_Y := 268.0
const LINE := 50.0
const SIZE := 30
## The run so far: its marks' column, the figures' left, the first row's cap top, the
## rows' spacing, the figures' size (woodcut.gd's 30-unit em).
const STATS_X := 360.0
const FIGURES_X := 412.0
const STATS_Y := 232.0
const STATS_LINE := 64.0
const FIGURE_S := 0.98
## Each row's mark: piece, its scale, the point of it set on the row's middle.
const MARKS := [["mark_toll", 0.86, Vector2(12.5, 16.0)], ["mark_chain", 0.74, Vector2(23.0, 12.0)], ["mark_glass", 0.86, Vector2(10.6, 15.4)]]
const LEAVES_Y := 476.0
## A token: its box in the leaf's units (picker_emblems.gd), the window with the tally under it.
const TOKEN_BOX := Rect2(6, 6, 252, 298)
const TOKEN_TALLY_Y := 284.0
## Kept clear under the tokens for the words of the one looked at.
const TIP_ROOM := 72.0
## The gnawing heads' jaws by drawing (gnaw0 shut, 1 wide, 2 on a scrap); the second kin's are 3 on.
const JAWS := [0, 1, 2, 1]
## The point of a gnawing head that rides on the edge: behind its ear, so the head is out on the street.
const MOUTH := Vector2(26, 66)
## Where its teeth meet, from MOUTH: the street's scraps fly from there.
const BITE := Vector2(80, 20)
## The heads at the edge: share of the height, scale, phase, kin.
const HEADS := [[0.08, 0.95, 0, 0], [0.29, 1.25, 2, 1], [0.5, 1.05, 1, 0], [0.7, 1.3, 3, 1], [0.9, 1.1, 2, 0]]
const WORRY := [0.0, 3.0, 5.0, 2.0]
const TILT := [-4.0, 0.0, 3.0, 0.0]

var director: Node

var focus := 0
var _state := ""
var _drawing := 0
var _share := 0.0              # the edge as a share of its final place
var _acc := 0.0
var _step := 0
var _swarm_step := 0           # advances only while sliding in/out; frozen at rest
var _armed := -1
var _claw_at := -10
var _buttons: Array[Button] = []
var _token_buttons: Array[Button] = []
var _settings_panel: Node
var _art := {}
var _baking := false
var _leaves: Array = []         # the Perks held as tokens: [id, have, texture or null]
var _leaf_jobs := {}
var _perks := {}
var _stacks := {}
var _recipes := {}
var _run_game: Node
var _hovered_token := -1
var _focused_token := -1
var _expanded_index := -1
var _expanded_id := ""
var _expanded_awake := false
var _expanded_opened_frame := -1
var _expanded_tex: ImageTexture
var _expanded_cache := {}       # "id#have" -> ImageTexture
var _expanded_task := -1
var _expanded_image: Image
var _expanded_key := ""
var _chips: Array = []          # [pos, vel, life, spin, size]
var _stats := {}
var _rng := RandomNumberGenerator.new()
var _swarm := Swarm.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 80     # over the plates (40) and the announcements (66)
	theme = UiKit.theme()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_rng.seed = 23
	for i in ENTRIES.size():
		var b := Button.new()
		b.name = ENTRIES[i].replace(" ", "")
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			b.add_theme_stylebox_override(style, StyleBoxEmpty.new())
		b.position = Vector2(MARGIN - 40.0, FIRST_Y + LINE * i - 36.0)
		b.size = Vector2(250.0, LINE)
		b.focus_entered.connect(_on_focus.bind(i))
		b.mouse_entered.connect(func() -> void:
			if _settings_panel == null and _state != "closing" and _expanded_id == "":
				b.grab_focus())
		b.pressed.connect(_choose.bind(i))
		add_child(b)
		_buttons.append(b)
	_wire_focus()
	resized.connect(_layout_tokens)
	visible = false


func _exit_tree() -> void:
	_wait_expanded_task()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_wait_expanded_task()


func is_open() -> bool:
	return visible


func open() -> void:
	if visible:
		return
	get_tree().paused = true
	var parent := get_parent()
	if parent != null:
		parent.move_child(self, -1)
	visible = true
	_armed = -1
	_hovered_token = -1
	_focused_token = -1
	_close_expanded(false)
	_chips.clear()
	_swarm_step = 0
	_read_run()
	_bake()
	if UiKit.reduce_motion():
		_state = "open"
		_share = 1.0
	else:
		_state = "opening"
		_drawing = 0
		_share = OPEN[0]
		_acc = 0.0
	focus = 0
	_claw_at = -10
	_buttons[0].grab_focus()
	queue_redraw()


func close() -> void:
	if not visible or _state == "closing":
		return
	_close_expanded(false)
	_hovered_token = -1
	_focused_token = -1
	_close_settings()
	if UiKit.reduce_motion() or _state == "":
		_closed()
		return
	_state = "closing"
	_drawing = 0
	_acc = 0.0
	for b in _buttons:
		b.release_focus()
	for b in _token_buttons:
		b.release_focus()


func _closed() -> void:
	visible = false
	_state = ""
	_close_expanded(false)
	_hovered_token = -1
	_focused_token = -1
	_close_settings()
	var ended: bool = director != null and is_instance_valid(director) and director.has_method("has_ended") \
		and bool(director.call("has_ended"))
	if not ended:
		get_tree().paused = false
	resumed.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	_take_leaves()
	_take_expanded()
	_acc += delta
	if _acc < STEP:
		return
	_acc = fmod(_acc, STEP)
	_step += 1
	var moving := _state == "opening" or _state == "closing"
	if moving:
		_swarm_step += 1
	match _state:
		"opening":
			_drawing += 1
			if _drawing >= OPEN.size():
				_state = "open"
				_share = 1.0
				_chips.clear()
			else:
				_share = OPEN[_drawing]
		"closing":
			if _drawing >= CLOSE.size():
				_closed()
				return
			_share = CLOSE[_drawing]
			_drawing += 1
	if moving and _state != "open" and not UiKit.reduce_motion():
		_chew()
	if moving or _step - _claw_at <= 2:
		queue_redraw()


# ---------------------------------------------------------------------- the run so far
func _read_run() -> void:
	var game := get_tree().current_scene
	_stats = {}
	var d: Node = director if director != null and is_instance_valid(director) else (game.get("director") if game != null else null)
	if d != null:
		var dead: Variant = d.get("dead_count")
		_stats["toll"] = int(dead) if dead != null else 0
		var el: Variant = d.get("elapsed")
		_stats["time"] = float(el) if el != null else 0.0
	var chain: Variant = game.get("chain") if game != null else null
	if chain is Object:
		var longest: Variant = (chain as Object).get("longest")
		var length: Variant = (chain as Object).get("length")
		_stats["chain"] = int(longest) if longest != null else (int(length) if length != null else 0)
	var stacks: Variant = game.get("stacks") if game != null else null
	var perks: Variant = game.get("perks") if game != null else null
	var recipes: Variant = game.get("recipes") if game != null else null
	_run_game = game
	_stacks = (stacks as Dictionary).duplicate() if stacks is Dictionary else {}
	_perks = perks as Dictionary if perks is Dictionary else {}
	_recipes = recipes as Dictionary if recipes is Dictionary else {}
	var held: Array = []
	if stacks is Dictionary and perks is Dictionary:
		for id: String in stacks:
			if int(stacks[id]) > 0 and perks.has(id):
				held.append([id, int(stacks[id])])
	var keep := {}
	for l: Array in _leaves:
		keep["%s#%d" % [l[0], l[1]]] = l[2]
	_leaves.clear()
	for h: Array in held:
		var key := "%s#%d" % [h[0], h[1]]
		_leaves.append([h[0], h[1], keep.get(key)])
		if keep.get(key) == null and not _leaf_jobs.has(key) and DisplayServer.get_name() != "headless":
			var perk: PerkDef = perks[h[0]]
			var source := token_svg(perk, int(h[1]))
			var px := Woodcut.pixel_scale(self) * 64.0 / TOKEN_BOX.size.x * 1.25
			var job := {"image": null}
			job["task"] = WorkerThreadPool.add_task(func() -> void: job["image"] = Emblems.image(source, px))
			_leaf_jobs[key] = job
	_rebuild_token_buttons()


## A Perk held, as a token: its leaf's window with the emblem in it (the glory behind it
## when rare; the window black and the frame red when cursed) and its stacks cut under
## it. No words: the picker's leaf has them.
static func token_svg(perk: PerkDef, have: int) -> String:
	var cursed := perk.cursed
	var ground := Emblems.INK if cursed else Emblems.BONE
	var ink := Emblems.BONE if cursed else Emblems.INK
	var frame: Array = PickerCuts.FRAMES.get(perk.archetype, PickerCuts.FRAMES["General"])
	var s := PackedStringArray()
	s.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [frame[1], Emblems.RED if cursed else Emblems.BONE])
	s.append('<clipPath id="w"><path d="%s"/></clipPath>' % frame[0])
	if cursed:
		s.append('<path d="%s" fill="%s" stroke="%s" stroke-width="5" stroke-linejoin="round"/>' % [frame[0], Emblems.BONE, Emblems.BONE])
	s.append('<path d="%s" fill="%s"/>' % [frame[0], ground])
	s.append('<g clip-path="url(#w)">')
	if perk.rare:
		s.append('<g transform="translate(%.1f %.1f) scale(3.9) translate(-50 -50)"><path d="%s" fill="%s"/></g>' % [
			Emblems.WINDOW.x, Emblems.WINDOW.y, PickerCuts.GLORY[0], Emblems.RED])
	s.append(Emblems.figure(Emblems.recipe(perk), Emblems.WINDOW, Emblems.WINDOW_SCALE, ink, ground, Emblems.RED))
	s.append("</g>")
	var marks := PackedInt32Array()
	var total := perk.max_stacks
	if total != 1:
		for i in mini(total if total > 0 else have, 8):
			marks.append(2 if i < have else 0)
	s.append(Emblems._tally(marks, 132.0 - marks.size() * 6.5, TOKEN_TALLY_Y, Emblems.INK, Emblems.RED_LIT))
	return Emblems.svg(TOKEN_BOX, "".join(s))


## One token print a frame comes off the pool.
func _take_leaves() -> void:
	for key: String in _leaf_jobs.keys():
		var job: Dictionary = _leaf_jobs[key]
		if not RunClock.task_done(job["task"]):
			continue
		WorkerThreadPool.wait_for_task_completion(job["task"])
		_leaf_jobs.erase(key)
		var tex := ImageTexture.create_from_image(job["image"])
		for l: Array in _leaves:
			if "%s#%d" % [l[0], l[1]] == key:
				l[2] = tex
		queue_redraw()
		return


func _bake() -> void:
	if _baking or not _art.is_empty() or DisplayServer.get_name() == "headless":
		return
	_baking = true
	var ps := Woodcut.pixel_scale(self)
	var names := ["gnaw0", "gnaw1", "gnaw2", "gnaw3", "gnaw4", "gnaw5", "mark_toll", "mark_chain", "mark_glass"]
	# the swarm's prints, packed into one atlas after
	var swarm_jobs: Array = Swarm.jobs(ps)
	var images := {}
	var swarm_images := {}
	var lock := Mutex.new()
	var work := func(i: int) -> void:
		if i < names.size():
			var img := MenuArt.image(names[i], ps * (1.0 if i < 6 else 1.25), 0, true)
			lock.lock()
			images[names[i]] = img
			lock.unlock()
		else:
			var j: Array = swarm_jobs[i - names.size()]
			var cut := MenuArt.image(j[1], j[2], j[3], false)
			lock.lock()
			swarm_images[j[0]] = cut
			lock.unlock()
	var task := WorkerThreadPool.add_group_task(work, names.size() + swarm_jobs.size())
	while not WorkerThreadPool.is_group_task_completed(task):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_group_task_completion(task)
	for n: String in names:
		_art[n] = ImageTexture.create_from_image(images[n])
	queue_redraw()
	var packed := {}
	var pack_task := WorkerThreadPool.add_task(func() -> void: packed["image"] = _swarm.pack(swarm_images))
	while not WorkerThreadPool.is_task_completed(pack_task):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(pack_task)
	_swarm.set_atlas(packed["image"])
	_baking = false
	queue_redraw()


# ---------------------------------------------------------------------- the menu
func _on_focus(i: int) -> void:
	if i != _armed:
		_armed = -1
	_focused_token = -1
	focus = i
	_claw_at = _step
	queue_redraw()


func _on_token_focus(i: int) -> void:
	_armed = -1
	_focused_token = i
	queue_redraw()


func _on_token_blur(i: int) -> void:
	if _focused_token == i:
		_focused_token = -1
		queue_redraw()


func _on_token_hover(i: int) -> void:
	if _settings_panel == null and _state != "closing" and _expanded_id == "":
		_hovered_token = i
		queue_redraw()


func _on_token_unhover(i: int) -> void:
	if _hovered_token == i:
		_hovered_token = -1
		queue_redraw()


func _rebuild_token_buttons() -> void:
	for b in _token_buttons:
		remove_child(b)
		b.queue_free()
	_token_buttons.clear()
	var g := _token_grid()
	var count := mini(_leaves.size(), int(g[0]) * int(g[1]))
	for i in count:
		var b := Button.new()
		b.name = "PerkToken_%d" % i
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			b.add_theme_stylebox_override(style, StyleBoxEmpty.new())
		b.mouse_entered.connect(_on_token_hover.bind(i))
		b.mouse_exited.connect(_on_token_unhover.bind(i))
		b.focus_entered.connect(_on_token_focus.bind(i))
		b.focus_exited.connect(_on_token_blur.bind(i))
		b.pressed.connect(_open_expanded.bind(i))
		add_child(b)
		_token_buttons.append(b)
	_layout_tokens()
	_wire_focus()


func _layout_tokens() -> void:
	if _token_buttons.is_empty():
		return
	var g := _token_grid()
	var cols: int = g[0]
	var w: float = g[2]
	var h: float = g[3]
	for i in _token_buttons.size():
		var b := _token_buttons[i]
		b.position = Vector2(MARGIN + (i % cols) * (w + 10.0), LEAVES_Y + (i / cols) * (h + 10.0))
		b.size = Vector2(w, h)


func _wire_focus() -> void:
	var n := _token_buttons.size()
	for i in ENTRIES.size():
		var b := _buttons[i]
		b.focus_neighbor_top = b.get_path_to(_buttons[posmod(i - 1, ENTRIES.size())])
		if i == ENTRIES.size() - 1 and n > 0:
			b.focus_neighbor_bottom = b.get_path_to(_token_buttons[0])
		else:
			b.focus_neighbor_bottom = b.get_path_to(_buttons[posmod(i + 1, ENTRIES.size())])
		b.focus_neighbor_left = b.get_path()
		b.focus_neighbor_right = b.get_path()
	if n == 0:
		return
	var g := _token_grid()
	var cols: int = maxi(1, int(g[0]))
	var total_rows := ceili(float(n) / float(cols))
	for i in n:
		var b := _token_buttons[i]
		var row := i / cols
		var col := i % cols
		var row_start := row * cols
		var row_len := mini(cols, n - row_start)
		b.focus_neighbor_left = b.get_path_to(_token_buttons[row_start + posmod(col - 1, row_len)])
		b.focus_neighbor_right = b.get_path_to(_token_buttons[row_start + posmod(col + 1, row_len)])
		if row > 0:
			b.focus_neighbor_top = b.get_path_to(_token_buttons[(row - 1) * cols + col])
		else:
			b.focus_neighbor_top = b.get_path_to(_buttons[ENTRIES.size() - 1])
		if row + 1 < total_rows:
			b.focus_neighbor_bottom = b.get_path_to(_token_buttons[mini(n - 1, (row + 1) * cols + col)])
		else:
			b.focus_neighbor_bottom = b.get_path_to(_buttons[0])


func _open_expanded(i: int) -> void:
	if _state == "closing" or _settings_panel != null or i < 0 or i >= _leaves.size():
		return
	var id := String(_leaves[i][0])
	if not _perks.has(id):
		return
	var have := int(_leaves[i][1])
	_expanded_index = i
	_expanded_id = id
	_expanded_opened_frame = Engine.get_process_frames()
	var recipe := PerkDef.recipe_in(_recipes, id, _stacks, true)
	_expanded_awake = recipe != null and recipe.awake(_stacks)
	var key := "%s#%d" % [id, have]
	_expanded_tex = _expanded_cache.get(key) as ImageTexture
	_wait_expanded_task()
	if _expanded_tex == null and DisplayServer.get_name() != "headless" and is_inside_tree():
		var info := _leaf_info(id, have)
		var perk: PerkDef = info["perk"]
		Emblems.prime(perk.title + Emblems.short_text(perk) + String(info.get("awakens", "")))
		var k := clampf(size.y / 720.0, 0.5, 2.0)
		var px := Woodcut.pixel_scale(self) * 1.12 * k
		var svg_src := Emblems.leaf_svg(info)
		_expanded_key = key
		_expanded_task = WorkerThreadPool.add_task(func() -> void: _expanded_image = Emblems.image(svg_src, px))
	queue_redraw()


func _close_expanded(restore_focus: bool) -> void:
	if _expanded_id == "":
		return
	var idx := _expanded_index
	_expanded_id = ""
	_expanded_index = -1
	_expanded_awake = false
	_expanded_tex = null
	_wait_expanded_task()
	if restore_focus and visible and _state != "closing" and _settings_panel == null:
		if idx >= 0 and idx < _token_buttons.size():
			_token_buttons[idx].grab_focus()
		else:
			_buttons[clampi(focus, 0, _buttons.size() - 1)].grab_focus()
	queue_redraw()


func _wait_expanded_task() -> void:
	if _expanded_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_expanded_task)
		_expanded_task = -1
	_expanded_image = null
	_expanded_key = ""


func _take_expanded() -> void:
	if _expanded_task < 0 or not RunClock.task_done(_expanded_task):
		return
	WorkerThreadPool.wait_for_task_completion(_expanded_task)
	_expanded_task = -1
	if _expanded_image != null:
		var tex := ImageTexture.create_from_image(_expanded_image)
		_expanded_cache[_expanded_key] = tex
		if _expanded_id != "":
			_expanded_tex = tex
	_expanded_image = null
	_expanded_key = ""
	queue_redraw()


## Builds the picker's leaf info dictionary for an already-held Perk.
func _leaf_info(id: String, have: int) -> Dictionary:
	var perk: PerkDef = _perks[id]
	var info := {
		"perk": perk,
		"have": have,
		"need": perk.max_stacks,
		"partner": null,
		"partner_have": 0,
		"partner_need": 0,
		"awakens": "",
		"inspect": true,
	}
	var recipe := PerkDef.recipe_in(_recipes, id, _stacks, true)
	if recipe != null:
		var base := recipe.id == perk.id
		var other_id: String = recipe.partner if base else recipe.id
		if _perks.has(other_id):
			var other: PerkDef = _perks[other_id]
			info["need"] = recipe.max_stacks if base else 1
			info["have"] = mini(have, int(info["need"]))
			info["partner"] = other
			info["partner_need"] = 1 if base else recipe.max_stacks
			info["partner_have"] = mini(int(_stacks.get(other.id, 0)), int(info["partner_need"]))
		if recipe.awake(_stacks):
			info["awakens"] = recipe.evolution
	return info


## Same explanation lines the Perk picker displays for this Perk: [text, red].
func _perk_notes(id: String) -> Array:
	if not _perks.has(id):
		return []
	var perk: PerkDef = _perks[id]
	var lines: Array = [[perk.text, false]]
	var recipe := PerkDef.recipe_in(_recipes, id, _stacks, true)
	if recipe != null:
		var base := recipe.id == perk.id
		var other_id: String = recipe.partner if base else recipe.id
		if recipe.awake(_stacks):
			lines.append(["%s: %s" % [recipe.evolution, recipe.evolved_text], true])
			if _run_game != null and is_instance_valid(_run_game) and _run_game.has_method("perk_progress"):
				var prog: Dictionary = _run_game.call("perk_progress", id)
				for path: Dictionary in prog.get("abominations", []):
					if not bool(path.get("locked", false)) and int(path.get("have", 0)) >= int(path.get("need", 2)):
						lines.append(["%s: %s" % [String(path.get("title", "")), String(path.get("text", ""))], true])
						break
		elif _perks.has(other_id):
			var other: PerkDef = _perks[other_id]
			lines.append(["With %s: %s" % [other.title, recipe.evolution], false])
	return lines


func _choose(i: int) -> void:
	if _state == "closing" or _settings_panel != null:
		return
	match i:
		0:
			close()
		1:
			_open_settings()
		2, 3:
			if _armed != i:
				_armed = i
				queue_redraw()
				return
			if i == 2:
				_end_run()
			else:
				_quit()


## An entry's words: in the First Night "End the run" is "Skip the night".
func _entry(i: int) -> String:
	if i == 2 and _night() != null:
		return "Skip the night"
	return ENTRIES[i]


func _night() -> Node:
	var game := get_tree().current_scene if is_inside_tree() else null
	var night: Variant = game.get("first_night") if game != null else null
	return night as Node if night is Node and is_instance_valid(night) else null


func _end_run() -> void:
	visible = false
	_state = ""
	get_tree().paused = false
	resumed.emit()
	var night := _night()
	if night != null:
		night.call("skip")
		return
	var game := get_tree().current_scene
	var rat: Variant = game.get("_rat") if game != null else null
	if rat is Node and (rat as Node).has_method("_die") and not bool((rat as Node).get("is_dead")):
		(rat as Node).call("_die")
	elif director != null and is_instance_valid(director) and director.has_method("end_round"):
		director.call("end_round", "lead_rat_died")


## Quit: back to the title behind the swarm (right to left), the street held frozen
## under it until the title comes in.
func _quit() -> void:
	_state = ""
	var t := get_node_or_null("/root/Transition")
	if t != null and t.has_method("go"):
		t.call("go", TITLE_SCENE, false)
	else:
		visible = false
		get_tree().paused = false
		get_tree().change_scene_to_file(TITLE_SCENE)


## Settings opens behind the swarm (forward); the panel closes itself behind it (back).
func _open_settings() -> void:
	if not ResourceLoader.exists(SETTINGS_SCENE) or _settings_panel != null:
		return
	_settings_panel = self   # held while the swarm covers
	_close_expanded(false)
	_hovered_token = -1
	_focused_token = -1
	for b in _buttons:
		b.focus_mode = Control.FOCUS_NONE
	for b in _token_buttons:
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var open := func() -> void:
		if _settings_panel != self:
			return
		_settings_panel = (load(SETTINGS_SCENE) as PackedScene).instantiate()
		_settings_panel.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_settings_panel)
		if _settings_panel.has_signal("closed"):
			_settings_panel.connect("closed", _close_settings, CONNECT_ONE_SHOT)
		queue_redraw()
	# The autoload by path, so the quick checks (no autoloads) can compile this script.
	var tr := get_node_or_null("/root/Transition")
	if tr == null or not bool(tr.call("cover", true, open)):
		_settings_panel = null
		for b in _buttons:
			b.focus_mode = Control.FOCUS_ALL
		for b in _token_buttons:
			b.focus_mode = Control.FOCUS_ALL
			b.mouse_filter = Control.MOUSE_FILTER_STOP


func _close_settings() -> void:
	if _settings_panel == null:
		return
	if is_instance_valid(_settings_panel) and _settings_panel != self:
		_settings_panel.queue_free()
	_settings_panel = null
	for b in _buttons:
		b.focus_mode = Control.FOCUS_ALL
	for b in _token_buttons:
		b.focus_mode = Control.FOCUS_ALL
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	if visible and _state != "closing":
		_buttons[1].grab_focus()
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible or _expanded_id == "":
		return
	if event is InputEventMouseMotion:
		return
	if event.is_echo():
		get_viewport().set_input_as_handled()
		return
	if Engine.get_process_frames() == _expanded_opened_frame:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_expanded(true)
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		get_viewport().set_input_as_handled()
		_close_expanded(true)
		return
	if event.is_pressed():
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	if not (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		return
	get_viewport().set_input_as_handled()
	if _expanded_id != "":
		_close_expanded(true)
		return
	if _settings_panel != null:
		return  # the settings panel backs out itself (its `closed`)
	if _armed >= 0:
		_armed = -1
		queue_redraw()
		return
	close()


# ---------------------------------------------------------------------- drawing
## Where the edge stands when the half is whole.
func _edge_full() -> float:
	return maxf(size.x * 0.5, 660.0)


## The bitten edge from top to bottom: bites bulge into the street, cusps between.
func _edge(x: float, grow: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var y := -24.0
	var k := 0
	var shake := 0 if UiKit.reduce_motion() else _swarm_step
	while y < size.y + 40.0:
		var h := hash(k * 92821 + 7)
		var r := 12.0 + float(h % 34)
		var bite_shake := float(hash(k * 31 + shake / 2) % 5) - 2.0
		var c := Vector2(x - r * 0.45 + float((h >> 8) % 23) - 11.0 + bite_shake * grow, y + r)
		for j in 7:
			var a := lerpf(-1.25, 1.25, j / 6.0)
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		y += r * 2.0
		k += 1
	return pts


func _draw() -> void:
	if not visible:
		return
	var full := _edge_full()
	var x := full * _share
	var grow := clampf(_share, 0.0, 1.0)
	if x > 1.0:
		var edge := _edge(x, grow)
		# the street's torn lip in bone, then the black over it
		var lip := PackedVector2Array()
		for i in edge.size():
			var p := edge[i]
			lip.append(p + Vector2(3.0 + float(hash(i * 13 + _swarm_step / 3) % 4), 0.0))
		lip.append(Vector2(-10.0, size.y + 40.0))
		lip.append(Vector2(-10.0, -40.0))
		draw_colored_polygon(lip, MenuArt.BONE_COLOR)
		var black := PackedVector2Array(edge)
		black.append(Vector2(-10.0, size.y + 40.0))
		black.append(Vector2(-10.0, -40.0))
		draw_colored_polygon(black, MenuArt.INK_COLOR)
	var still := UiKit.reduce_motion()
	var keep := _keep(x)
	if x > 20.0:
		_swarm.layout(size, full)
		_swarm.draw_back(self, x, size.y, Woodcut.pixel_scale(self), _swarm_step, _state, _drawing, still, keep)
	_draw_heads(x)
	if x > 20.0:
		_swarm.draw_front(self, x, size.y, _swarm_step, _state, still, keep)
	_draw_chips()
	if _settings_panel == null:
		_draw_words(x)
		_draw_run(x)
		_draw_token_tooltip(x)
		if _expanded_id != "":
			_draw_expanded()


func _draw_heads(x: float) -> void:
	if not _art.has("gnaw0") or x < 20.0:
		return
	var still := UiKit.reduce_motion()
	for h: Array in HEADS:
		var s: float = h[1]
		var f := 0 if still else (_swarm_step + int(h[2])) % 4
		var jaw := "gnaw%d" % (int(JAWS[f]) + 3 * int(h[3]))
		var tex: Texture2D = _art[jaw]
		var b := MenuArt.box(jaw)
		var y: float = size.y * float(h[0])
		var at := Vector2(x + 6.0 - (0.0 if still else WORRY[f]) * s * (1.0 if _state != "closing" else -1.0), y)
		draw_set_transform(at, deg_to_rad(0.0 if still else TILT[f]), Vector2(s, s))
		draw_texture_rect(tex, Rect2(b.position - MOUTH, b.size), false)
	draw_set_transform(Vector2.ZERO)


func _chew() -> void:
	# scraps of the street spat back into the dark
	var x := _edge_full() * _share
	for h: Array in HEADS:
		if (_swarm_step + int(h[2])) % 4 == 2 and _rng.randf() < 0.6 and _state != "closing":
			var at := Vector2(x + 6.0, size.y * float(h[0])) + BITE * float(h[1]) + Vector2(0.0, _rng.randf_range(-4.0, 6.0))
			_chips.append([at, Vector2(_rng.randf_range(-9.0, -3.0), _rng.randf_range(-7.0, -1.0)), _rng.randi_range(4, 8), _rng.randf() * TAU, _rng.randf_range(2.5, 5.0)])
	# and the small ones' crumbs
	if _state != "closing" and x > 20.0:
		for b: Array in _swarm.bites(x, size.y, _swarm_step):
			if _rng.randf() < 0.4:
				var s: float = b[1]
				_chips.append([b[0] as Vector2, Vector2(_rng.randf_range(-6.0, -2.0), _rng.randf_range(-5.0, -1.0)), _rng.randi_range(3, 6), _rng.randf() * TAU, _rng.randf_range(2.6, 4.2) * s * 1.6])
	for c: Array in _chips:
		c[0] += c[1]
		c[1] += Vector2(0.0, 2.2)
		c[2] -= 1
		c[3] += 1.3
	_chips = _chips.filter(func(c: Array) -> bool: return c[2] > 0)


func _draw_chips() -> void:
	for c: Array in _chips:
		var p: Vector2 = c[0]
		var r: float = c[4]
		var a: float = c[3]
		draw_colored_polygon(PackedVector2Array([p + Vector2.from_angle(a) * r, p + Vector2.from_angle(a + 2.4) * r * 0.7, p + Vector2.from_angle(a + 4.1) * r * 0.9]), MenuArt.BONE_COLOR)


func _draw_words(edge_x: float) -> void:
	var font := UiKit.body_font()
	if edge_x < MARGIN + 200.0:
		return
	var on_entry := _focused_token < 0
	for i in ENTRIES.size():
		var col := MenuArt.BONE_COLOR if (on_entry and i == focus) else MenuArt.GREY_COLOR
		var text: String = _entry(i)
		if i == _armed:
			col = MenuArt.RED_COLOR
			text += "?"
		draw_string(font, Vector2(MARGIN, FIRST_Y + LINE * i), text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, col)
	if _armed >= 0:
		var ay := FIRST_Y + LINE * _armed
		var aw := font.get_string_size(_entry(_armed) + "?", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x
		MenuArt.gash(self, Vector2(MARGIN - 6.0, ay + 9.0), Vector2(MARGIN + aw + 14.0, ay + 5.0), 5.0)
	if _state == "closing" or not on_entry:
		return
	var cuts := 1 if _step - _claw_at < 1 and not UiKit.reduce_motion() else 3
	MenuArt.claw(self, Vector2(MARGIN - 40.0, FIRST_Y + LINE * focus - 25.0), cuts)


func _stat_rows() -> Array:
	var t := int(_stats.get("time", 0.0))
	return [str(int(_stats.get("toll", 0))), str(int(_stats.get("chain", 0))), "%d:%02d" % [t / 60, t % 60]]


## The tokens' grid: [columns, rows, width, height] for the Perks held.
func _token_grid() -> Array:
	var n := _leaves.size()
	var right := _edge_full() - 70.0
	var w := 64.0
	var aspect := TOKEN_BOX.size.y / TOKEN_BOX.size.x
	var cols := 1
	var rows_fit := 1
	while w > 26.0:
		cols = maxi(1, floori((right - MARGIN + 10.0) / (w + 10.0)))
		rows_fit = maxi(1, floori((size.y - 18.0 - TIP_ROOM - LEAVES_Y + 10.0) / (w * aspect + 10.0)))
		if cols * rows_fit >= n:
			break
		w -= 4.0
	return [cols, rows_fit, w, w * aspect]


## What the swarm keeps clear of, as the page shows it with the edge at `edge_x`: the
## words with their claw and gash, the run's marks and figures, the tokens.
func _keep(edge_x: float) -> Array:
	var out: Array = []
	if edge_x >= MARGIN + 200.0:
		var font := UiKit.body_font()
		var wide := 0.0
		for i in ENTRIES.size():
			wide = maxf(wide, font.get_string_size(_entry(i) + "?", HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x)
		out.append(Rect2(MARGIN - 44.0, FIRST_Y - 32.0, wide + 64.0, LINE * (ENTRIES.size() - 1) + 46.0))
	if edge_x > FIGURES_X + 170.0:
		var wide := 0.0
		for r: String in _stat_rows():
			wide = maxf(wide, Woodcut.number_width(r, FIGURE_S))
		out.append(Rect2(STATS_X, STATS_Y - 6.0, FIGURES_X - STATS_X + wide + 6.0, STATS_LINE * 2.0 + 30.0 * FIGURE_S + 12.0))
	var n := _leaves.size()
	if n > 0:
		var g := _token_grid()
		var cols: int = g[0]
		var w: float = g[2]
		var h: float = g[3]
		var shown := Rect2()
		for i in mini(n, cols * int(g[1])):
			var at := Vector2(MARGIN + (i % cols) * (w + 10.0), LEAVES_Y + (i / cols) * (h + 10.0))
			if at.x + w > edge_x - 24.0:
				continue
			var r := Rect2(at - Vector2(3.0, 3.0), Vector2(w, h) + Vector2(6.0, 6.0))
			shown = r if shown.size == Vector2.ZERO else shown.merge(r)
		if shown.size != Vector2.ZERO:
			out.append(shown)
			# The words of the token looked at, under them.
			if (_hovered_token >= 0 or _focused_token >= 0) and _expanded_id == "":
				out.append(Rect2(MARGIN - 6.0, shown.end.y, clampf(edge_x - 24.0 - MARGIN, 260.0, 640.0) + 12.0, TIP_ROOM))
	return out


func _draw_run(edge_x: float) -> void:
	if edge_x > FIGURES_X + 170.0:
		var rows := _stat_rows()
		for i in rows.size():
			var top := STATS_Y + i * STATS_LINE
			var mid := top + 15.0 * FIGURE_S
			var m: Array = MARKS[i]
			if _art.has(m[0]):
				var b := MenuArt.box(m[0])
				var ms: float = m[1]
				var pin: Vector2 = m[2]
				draw_texture_rect(_art[m[0]], Rect2(Vector2(STATS_X + 20.0, mid) + (b.position - pin) * ms, b.size * ms), false)
			Woodcut.plain(self, rows[i], Vector2(FIGURES_X, top), FIGURE_S)
	# the Perks held, as tokens
	var n := _leaves.size()
	if n == 0:
		return
	var g := _token_grid()
	var cols: int = g[0]
	var rows_fit: int = g[1]
	var w: float = g[2]
	var h: float = g[3]
	var inspected := _hovered_token if _hovered_token >= 0 else _focused_token
	for i in mini(n, cols * rows_fit):
		var at := Vector2(MARGIN + (i % cols) * (w + 10.0), LEAVES_Y + (i / cols) * (h + 10.0))
		if at.x + w > edge_x - 24.0:
			continue
		var tex: Texture2D = _leaves[i][2]
		if tex == null:
			continue
		var active := i == inspected and _state != "closing" and _expanded_id == ""
		var lean := 0.0 if active else deg_to_rad(float(hash(String(_leaves[i][0])) % 7) - 3.0)
		var lift := Vector2(0.0, -3.0) if active and not UiKit.reduce_motion() else Vector2.ZERO
		var sc := 1.06 if active and not UiKit.reduce_motion() else 1.0
		draw_set_transform(at + Vector2(w, h) * 0.5 + lift, lean, Vector2(sc, sc))
		draw_texture_rect(tex, Rect2(-Vector2(w, h) * 0.5, Vector2(w, h)), false)
		if active:
			draw_rect(Rect2(-Vector2(w, h) * 0.5 - Vector2(3.0, 3.0), Vector2(w, h) + Vector2(6.0, 6.0)), MenuArt.RED_COLOR, false, 2.6)
	draw_set_transform(Vector2.ZERO)


func _draw_token_tooltip(edge_x: float) -> void:
	if _state == "closing" or _expanded_id != "":
		return
	var idx := _hovered_token if _hovered_token >= 0 else _focused_token
	if idx < 0 or idx >= _leaves.size():
		return
	var g := _token_grid()
	var cols: int = g[0]
	var rows_fit: int = g[1]
	if idx >= cols * rows_fit:
		return
	var w: float = g[2]
	var h: float = g[3]
	var at := Vector2(MARGIN + (idx % cols) * (w + 10.0), LEAVES_Y + (idx / cols) * (h + 10.0))
	if at.x + w > edge_x - 24.0:
		return
	var id := String(_leaves[idx][0])
	var have := int(_leaves[idx][1])
	if not _perks.has(id):
		return
	var perk: PerkDef = _perks[id]
	var notes := _perk_notes(id)
	var title_font := Emblems.title_font()
	var body_font := UiKit.body_font()
	var title_size := 20
	var body_size := 15
	var title_text := perk.title
	if perk.max_stacks > 1:
		title_text += "  %d/%d" % [have, perk.max_stacks]
	elif perk.max_stacks == 0 and have > 1:
		title_text += "  x%d" % have
	# On the black under the tokens, in the room kept for them (TIP_ROOM): no box,
	# and over no token.
	var shown := mini(_leaves.size(), cols * rows_fit)
	var rows_used := ceili(float(shown) / float(cols))
	var x := MARGIN
	var max_w := clampf(edge_x - 24.0 - MARGIN, 260.0, 640.0)
	var ty := LEAVES_Y + rows_used * (h + 10.0) + 6.0 + float(title_size) * 0.82
	var last := size.y - 8.0
	draw_string(title_font, Vector2(x, ty), title_text, HORIZONTAL_ALIGNMENT_LEFT, max_w, title_size, MenuArt.RED_COLOR if perk.cursed else MenuArt.BONE_COLOR)
	ty += 22.0
	for note: Array in notes:
		for line: String in _wrap_text(body_font, String(note[0]), body_size, max_w):
			if ty > last:
				return
			var col := Color("#e0664f") if bool(note[1]) else Color("#d9c9a6")
			draw_string(body_font, Vector2(x, ty), line, HORIZONTAL_ALIGNMENT_LEFT, max_w, body_size, col)
			ty += float(body_size) + 5.0


func _draw_expanded() -> void:
	if not _perks.has(_expanded_id):
		return
	var perk: PerkDef = _perks[_expanded_id]
	var k := clampf(size.y / 720.0, 0.5, 2.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.055, 0.045, 0.038, 0.86))
	var card_scale := 0.98 * k
	var card_size := Emblems.LEAF_BOX.size * card_scale
	var cx := size.x * 0.5
	var cy := maxf(card_size.y * 0.5 + 20.0 * k, size.y * 0.37)
	var card_rect := Rect2(Vector2(cx, cy) - card_size * 0.5, card_size)
	if _expanded_awake and DisplayServer.get_name() != "headless":
		var r := 290.0 * k
		draw_texture_rect(Emblems.glory(0), Rect2(Vector2(cx, cy) - Vector2(r, r * 1.12), Vector2(r, r * 1.12) * 2.0), false)
	if _expanded_tex != null:
		draw_texture_rect(_expanded_tex, card_rect, false)
	else:
		draw_rect(card_rect.grow(3.0), MenuArt.BONE_COLOR)
		draw_rect(card_rect, MenuArt.RED_COLOR if perk.cursed else MenuArt.INK_COLOR)
		var tf := Emblems.title_font()
		draw_string(tf, Vector2(card_rect.position.x + 16.0, cy), perk.title, HORIZONTAL_ALIGNMENT_CENTER, card_rect.size.x - 32.0, roundi(28.0 * k), MenuArt.BONE_COLOR)
	var body_font := UiKit.body_font()
	var body_size := maxi(13, roundi(19.0 * k))
	var max_w := minf(760.0 * k, size.x - 80.0)
	var y := card_rect.end.y + 30.0 * k
	for note: Array in _perk_notes(_expanded_id):
		var col := Color("#e0664f") if bool(note[1]) else MenuArt.BONE_COLOR
		for line: String in _wrap_text(body_font, String(note[0]), body_size, max_w):
			draw_string(body_font, Vector2((size.x - max_w) * 0.5, y), line, HORIZONTAL_ALIGNMENT_CENTER, max_w, body_size, col)
			y += float(body_size) + 7.0 * k
	var hint := UiKit.prompt("ui_cancel") if UiKit.is_gamepad() else (UiKit.prompt("ui_cancel") + " / Click")
	draw_string(body_font, Vector2(0.0, size.y - 24.0 * k), hint, HORIZONTAL_ALIGNMENT_CENTER, size.x, maxi(12, roundi(14.0 * k)), MenuArt.GREY_COLOR)


static func _wrap_text(font: Font, text: String, font_size: int, max_w: float) -> PackedStringArray:
	var words := text.split(" ", false)
	if words.is_empty():
		return PackedStringArray()
	var out := PackedStringArray()
	var cur := words[0]
	for i in range(1, words.size()):
		var next := cur + " " + words[i]
		if font.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_w:
			cur = next
		else:
			out.append(cur)
			cur = words[i]
	out.append(cur)
	return out

