## The Endless pause (the `pause` action; the HUD opens it, never after the run has
## ended). The street freezes and carved rats gnaw it away from the left until a
## black torn half remains (six drawings at 12 a second, 0.5 s), still chewing at
## its edge. On the black: Resume, Settings, End the run, Quit, and beside them the
## run so far: the Perks held as woodcut leaves, the Chain, the Death Toll and the
## time. The hidden lean is never shown. Resume pushes the paper back (four
## drawings) and the street runs again.
##
## End the run and Quit ask for a second press (the word turns red). End the run
## kills the Lead Rat, so the run ends as it always does (results, then the Bones);
## Quit goes to the title and the run is lost. `pause` or cancel backs out one
## level: settings, then an armed word, then the menu itself.
##
## The pause menu's face (open, close, is_open, director, resumed), which the HUD
## opens. Reduced motion: no gnawing, the half is there at once.
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

signal resumed

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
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
const STATS_X := 372.0
const LEAVES_Y := 476.0
const JAWS := ["gnaw0", "gnaw1", "gnaw2", "gnaw1"]
## The point of a gnawing head that rides on the edge: behind its ear, so the head is out on the street.
const MOUTH := Vector2(26, 66)
## The heads at the edge: share of the height, scale, phase.
const HEADS := [[0.08, 0.95, 0], [0.29, 1.25, 2], [0.5, 1.05, 1], [0.7, 1.3, 3], [0.9, 1.1, 2]]
const WORRY := [0.0, 3.0, 5.0, 2.0]
const TILT := [-4.0, 0.0, 3.0, 0.0]

var director: Node

var focus := 0
var _state := ""
var _drawing := 0
var _share := 0.0              # the edge as a share of its final place
var _acc := 0.0
var _step := 0
var _armed := -1
var _claw_at := -10
var _buttons: Array[Button] = []
var _settings_panel: Node
var _art := {}
var _baking := false
var _leaves: Array = []         # [id, have, texture or null]
var _leaf_jobs := {}
var _chips: Array = []          # [pos, vel, life, spin, size]
var _stats := {}
var _rng := RandomNumberGenerator.new()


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
			if _settings_panel == null and _state != "closing":
				b.grab_focus())
		b.pressed.connect(_choose.bind(i))
		add_child(b)
		_buttons.append(b)
	for i in ENTRIES.size():
		var b := _buttons[i]
		b.focus_neighbor_top = b.get_path_to(_buttons[posmod(i - 1, ENTRIES.size())])
		b.focus_neighbor_bottom = b.get_path_to(_buttons[posmod(i + 1, ENTRIES.size())])
		b.focus_neighbor_left = b.get_path()
		b.focus_neighbor_right = b.get_path()
	visible = false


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
	_chips.clear()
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
	_close_settings()
	if UiKit.reduce_motion() or _state == "":
		_closed()
		return
	_state = "closing"
	_drawing = 0
	_acc = 0.0
	for b in _buttons:
		b.release_focus()


func _closed() -> void:
	visible = false
	_state = ""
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
	_acc += delta
	if _acc < STEP:
		return
	_acc = fmod(_acc, STEP)
	_step += 1
	match _state:
		"opening":
			_drawing += 1
			if _drawing >= OPEN.size():
				_state = "open"
				_share = 1.0
			else:
				_share = OPEN[_drawing]
		"closing":
			if _drawing >= CLOSE.size():
				_closed()
				return
			_share = CLOSE[_drawing]
			_drawing += 1
	if not UiKit.reduce_motion():
		_chew()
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
			var info := {"perk": perk, "have": h[1], "need": perk.max_stacks, "partner": null, "partner_have": 0, "partner_need": 0, "awakens": ""}
			Emblems.prime(perk.title + Emblems.short_text(perk))
			var px := Woodcut.pixel_scale(self) * 64.0 / 284.0 * 1.25
			var job := {"image": null}
			job["task"] = WorkerThreadPool.add_task(func() -> void: job["image"] = Emblems.image(Emblems.leaf_svg(info), px))
			_leaf_jobs[key] = job


## One leaf print a frame comes off the pool.
func _take_leaves() -> void:
	for key: String in _leaf_jobs.keys():
		var job: Dictionary = _leaf_jobs[key]
		if not WorkerThreadPool.is_task_completed(job["task"]):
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
	var names := ["gnaw0", "gnaw1", "gnaw2"]
	var images := {}
	var lock := Mutex.new()
	var work := func(i: int) -> void:
		var img := MenuArt.image(names[i], ps * 1.0, 0, true)
		lock.lock()
		images[names[i]] = img
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(work, names.size())
	while not WorkerThreadPool.is_group_task_completed(task):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_group_task_completion(task)
	for n: String in names:
		_art[n] = ImageTexture.create_from_image(images[n])
	_baking = false
	queue_redraw()


# ---------------------------------------------------------------------- the menu
func _on_focus(i: int) -> void:
	if i != _armed:
		_armed = -1
	focus = i
	_claw_at = _step
	queue_redraw()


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


func _end_run() -> void:
	visible = false
	_state = ""
	get_tree().paused = false
	resumed.emit()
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
	for b in _buttons:
		b.focus_mode = Control.FOCUS_NONE
	var open := func() -> void:
		if _settings_panel != self:
			return
		_settings_panel = (load(SETTINGS_SCENE) as PackedScene).instantiate()
		_settings_panel.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_settings_panel)
		if _settings_panel.has_signal("closed"):
			_settings_panel.connect("closed", _close_settings, CONNECT_ONE_SHOT)
		queue_redraw()
	if not Transition.cover(true, open):
		_settings_panel = null
		for b in _buttons:
			b.focus_mode = Control.FOCUS_ALL


func _close_settings() -> void:
	if _settings_panel == null:
		return
	if is_instance_valid(_settings_panel) and _settings_panel != self:
		_settings_panel.queue_free()
	_settings_panel = null
	for b in _buttons:
		b.focus_mode = Control.FOCUS_ALL
	if visible and _state != "closing":
		_buttons[1].grab_focus()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	if not (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		return
	get_viewport().set_input_as_handled()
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
	var shake := 0 if UiKit.reduce_motion() else _step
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
			lip.append(p + Vector2(3.0 + float(hash(i * 13 + _step / 3) % 4), 0.0))
		lip.append(Vector2(-10.0, size.y + 40.0))
		lip.append(Vector2(-10.0, -40.0))
		draw_colored_polygon(lip, MenuArt.BONE_COLOR)
		var black := PackedVector2Array(edge)
		black.append(Vector2(-10.0, size.y + 40.0))
		black.append(Vector2(-10.0, -40.0))
		draw_colored_polygon(black, MenuArt.INK_COLOR)
	_draw_heads(x)
	_draw_chips()
	if _settings_panel == null:
		_draw_words(x)
		_draw_run(x)


func _draw_heads(x: float) -> void:
	if not _art.has("gnaw0") or x < 20.0:
		return
	var still := UiKit.reduce_motion()
	for h: Array in HEADS:
		var s: float = h[1]
		var f := 0 if still else (_step + int(h[2])) % 4
		var tex: Texture2D = _art[JAWS[f]]
		var b := MenuArt.box(JAWS[f])
		var y: float = size.y * float(h[0])
		var at := Vector2(x + 6.0 - (0.0 if still else WORRY[f]) * s * (1.0 if _state != "closing" else -1.0), y)
		draw_set_transform(at, deg_to_rad(0.0 if still else TILT[f]), Vector2(s, s))
		draw_texture_rect(tex, Rect2(b.position - MOUTH, b.size), false)
	draw_set_transform(Vector2.ZERO)


func _chew() -> void:
	# scraps of the street spat back into the dark
	var x := _edge_full() * _share
	for h: Array in HEADS:
		if (_step + int(h[2])) % 4 == 2 and _rng.randf() < 0.6 and _state != "closing":
			var at := Vector2(x + 62.0 * float(h[1]), size.y * float(h[0]) + _rng.randf_range(-4.0, 6.0))
			_chips.append([at, Vector2(_rng.randf_range(-9.0, -3.0), _rng.randf_range(-7.0, -1.0)), _rng.randi_range(4, 8), _rng.randf() * TAU, _rng.randf_range(2.5, 5.0)])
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
	for i in ENTRIES.size():
		var col := MenuArt.BONE_COLOR if i == focus else MenuArt.GREY_COLOR
		var text: String = ENTRIES[i]
		if i == _armed:
			col = MenuArt.RED_COLOR
			text += "?"
		draw_string(font, Vector2(MARGIN, FIRST_Y + LINE * i), text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, col)
	if _state == "closing":
		return
	var cuts := 1 if _step - _claw_at < 1 and not UiKit.reduce_motion() else 3
	var y := FIRST_Y + LINE * focus
	for j in cuts:
		var a := Vector2(MARGIN - 40.0 + j * 7.0, y - 25.0 + j * 1.5)
		var b := a + Vector2(14.0, 19.0)
		var n := (b - a).normalized().orthogonal() * (1.9 - j * 0.3)
		draw_colored_polygon(PackedVector2Array([a - n * 0.3, a + n, b]), MenuArt.RED_COLOR)


func _draw_run(edge_x: float) -> void:
	var font := UiKit.body_font()
	if edge_x > STATS_X + 190.0:
		var t := int(_stats.get("time", 0.0))
		var rows := [["Death Toll", _thousands(int(_stats.get("toll", 0)))], ["Chain", str(int(_stats.get("chain", 0)))],
			["", "%d:%02d" % [t / 60, t % 60]]]
		for i in rows.size():
			var y := FIRST_Y - 30.0 + i * 70.0
			if rows[i][0] != "":
				draw_string(font, Vector2(STATS_X, y), rows[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MenuArt.GREY_COLOR)
			draw_string(font, Vector2(STATS_X, y + 34.0), rows[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, MenuArt.BONE_COLOR)
	# the Perks held, as their leaves
	var n := _leaves.size()
	if n == 0:
		return
	var right := _edge_full() - 70.0
	var w := 58.0
	var cols := 1
	var rows_fit := 1
	while w > 26.0:
		cols = maxi(1, floori((right - MARGIN + 10.0) / (w + 10.0)))
		rows_fit = maxi(1, floori((size.y - 18.0 - LEAVES_Y + 10.0) / (w * 450.0 / 284.0 + 10.0)))
		if cols * rows_fit >= n:
			break
		w -= 4.0
	var h := w * 450.0 / 284.0
	for i in mini(n, cols * rows_fit):
		var at := Vector2(MARGIN + (i % cols) * (w + 10.0), LEAVES_Y + (i / cols) * (h + 10.0))
		if at.x + w > edge_x - 24.0:
			continue
		var tex: Texture2D = _leaves[i][2]
		if tex == null:
			continue
		var lean := deg_to_rad(float(hash(String(_leaves[i][0])) % 7) - 3.0)
		draw_set_transform(at + Vector2(w, h) * 0.5, lean, Vector2.ONE)
		draw_texture_rect(tex, Rect2(-Vector2(w, h) * 0.5, Vector2(w, h)), false)
	draw_set_transform(Vector2.ZERO)


static func _thousands(v: int) -> String:
	var s := str(v)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out
