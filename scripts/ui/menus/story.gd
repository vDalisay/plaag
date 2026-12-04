## The Telling (scenes/ui/story.tscn): eight lino plates before the first run, one
## short line under each. A star falls; its stone is set in a crown; kings kneel to
## the Church's light; the daughter will not (she is never shown, only her burnt
## land and her circlet); the king hangs; the crows take his eyes; the crown falls
## and a rat eats the stone; the rat rises. The plates are cut and printed offline by
## docs/work/modes/endless/story/src/plates.py into Assets/story, and its bake writes
## story_plates.gd: every layer's file and box, and what is drawn at each twelfth of
## a second, so the drawings here are exactly the drafts'.
##
## Each plate fades in from the black page, its line a moment after, stands, and
## fades out. The drawings move at 12 a second, poses not tweens. Reduced motion holds
## each plate still and the fades are short. The Church's ink (the reliquary's light,
## the bishop's ring, the circlet's stone) is printed white and tinted here with
## EnemyInk.bright(), the player's pigment.
##
## Input: a press (accept, a click, a key, a pad button) goes on to the next plate;
## holding it 0.7 s skips the rest, a small red claw cut growing at the foot while
## it is held; cancel (ESC) skips the rest at once. Presses in a plate's first
## moments are ignored so one press does not skip two.
##
## Where it goes after: the root's meta "story_after" ("round", the default, or
## "title"); the title sets it. Settings.story_seen is set when it starts.
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const Plates := preload("res://scripts/ui/menus/story_plates.gd")
const TITLE := "res://scenes/ui/title.tscn"
const AFTER := &"story_after"

const LINES: Array = Plates.LINES
const PLATE := Vector2(1200, 600)   # a plate's size in its own units
const PLATE_Y := 24.0               # its top on the 720-unit page
const LINE_Y := 676.0
const LINE_SIZE := 24
const STEP := 1.0 / 12.0
const LINE_WAIT := 0.4
const LINE_FADE := 0.7
const QUIET := 0.35
const SKIP_HOLD := 0.7

var plate := -1
var reduced := false
var step := 0
var done := false

var page: Node2D            # the line and the hold's claw, in page units
var clip: Control           # the plate's frame on the screen: nothing drawn spills out of it
var canvas: Node2D          # the plate, in plate units
var mark: Node2D
var half := 640.0
var _tex := {}              # plate index -> {layer name: texture}
var _loading := {}          # plate index -> [paths]
var _acc := 0.0
var _age := 0.0             # seconds since the plate began to fade in
var _phase := ""            # "wait", "in", "stand", "out"
var _alpha := 0.0
var _line_alpha := 0.0
var _out_time := 0.6
var _held := -1.0           # seconds a press has been held, -1 none


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	reduced = UiKit.reduce_motion()
	clip = Control.new()
	clip.name = "Plate"
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)
	canvas = Node2D.new()
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	canvas.draw.connect(_draw_plate)
	clip.add_child(canvas)
	page = Node2D.new()
	page.name = "Line"
	page.draw.connect(_draw_line)
	add_child(page)
	mark = Node2D.new()
	mark.name = "Hold"
	mark.draw.connect(_draw_hold)
	add_child(mark)
	_lay_out()
	resized.connect(_lay_out)
	if Settings.get("story_seen") != null and not bool(Settings.get("story_seen")):
		Settings.set_value("story_seen", true)
	_go_to(0)


## 720 units to the screen's height; the plate as wide as it can be under 1200, with
## 20 units of page each side, its top at 24, its middle on the screen's middle.
func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	page.scale = Vector2(k, k)
	page.position = Vector2(size.x * 0.5, 0.0)
	mark.scale = page.scale
	mark.position = page.position
	half = (size.x / k) * 0.5 if k > 0.0 else 640.0
	var fit := minf(1.0, (half * 2.0 - 40.0) / PLATE.x)
	var w := PLATE * fit * k
	clip.position = Vector2(roundf(size.x * 0.5 - w.x * 0.5), roundf(PLATE_Y * k))
	clip.size = Vector2(roundf(w.x), roundf(w.y))
	canvas.scale = Vector2(clip.size.x / PLATE.x, clip.size.y / PLATE.y)
	canvas.queue_redraw()
	page.queue_redraw()


## The black page, there from the first frame.
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MenuArt.INK_COLOR)


# ---------------------------------------------------------------------- loading
## Every layer plate `n` draws, read on the loader's threads.
func _layers(n: int) -> Array:
	var names := {}
	for frame: Array in ([Plates.REDUCED[n]] if reduced else Plates.FRAMES[n]):
		for e: Variant in frame:
			var key: String = e if e is String else str(e[0])
			names[key] = true
			if Plates.LAYERS.has(key + "+"):
				names[key + "+"] = true
	return names.keys()


func _load(n: int) -> void:
	if n < 0 or n >= LINES.size() or _tex.has(n) or _loading.has(n):
		return
	var keys := _layers(n)
	for key: String in keys:
		ResourceLoader.load_threaded_request(Plates.LAYERS[key][0], "Texture2D")
	_loading[n] = keys


## Gathers what the loader has finished; true when plate `n` is all in.
func _gather(n: int) -> bool:
	if _tex.has(n):
		return true
	if not _loading.has(n):
		return false
	for key: String in _loading[n]:
		var st := ResourceLoader.load_threaded_get_status(Plates.LAYERS[key][0])
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
	var out := {}
	for key: String in _loading[n]:
		var path: String = Plates.LAYERS[key][0]
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
			out[key] = ResourceLoader.load_threaded_get(path)
		else:
			push_warning("story: %s did not load" % path)
	_loading.erase(n)
	_tex[n] = out
	return true


func ready_art() -> bool:
	return _tex.has(plate)


# ---------------------------------------------------------------------- the plates
func _go_to(n: int) -> void:
	# Plates already shown are let go.
	for k: int in _tex.keys():
		if k < n:
			_tex.erase(k)
	plate = n
	if n >= LINES.size():
		_finish()
		return
	_phase = "wait"
	_alpha = 0.0
	_line_alpha = 0.0
	_age = 0.0
	step = 0
	clip.modulate.a = 0.0
	_load(n)
	if _gather(n):
		_begin()
	canvas.queue_redraw()
	page.queue_redraw()


func _begin() -> void:
	_phase = "in"
	_age = 0.0
	step = 0
	_acc = 0.0
	canvas.queue_redraw()
	_load(plate + 1)


func _fade_in_time() -> float:
	return float(Plates.FADE_IN) * (0.4 if reduced else 1.0)


func _stand_time() -> float:
	return float(Plates.STAND[plate])


func _process(delta: float) -> void:
	if _held >= 0.0 and not done:
		_held += delta
		if _held >= SKIP_HOLD:
			_held = -1.0
			skip()
			return
		mark.queue_redraw()
	if done or _phase == "":
		return
	if _phase == "wait":
		if _gather(plate):
			_begin()
		return
	if plate + 1 < LINES.size():
		_gather(plate + 1)
	_age += delta
	match _phase:
		"in":
			_alpha = minf(1.0, _age / _fade_in_time())
			if _alpha >= 1.0:
				_phase = "stand"
		"stand":
			if _age >= _fade_in_time() + _stand_time():
				_fade_out(float(Plates.FADE_OUT))
		"out":
			_alpha = maxf(0.0, _alpha - delta / _out_time)
			_line_alpha = minf(_line_alpha, _alpha)
			if _alpha <= 0.0:
				_go_to(plate + 1)
				return
	if _phase != "out":
		var lw := LINE_WAIT * (0.5 if reduced else 1.0)
		_line_alpha = clampf((_age - lw) / (LINE_FADE * (0.5 if reduced else 1.0)), 0.0, 1.0)
	_acc += delta
	var moved := false
	while _acc >= STEP:
		_acc -= STEP
		step += 1
		moved = true
	clip.modulate.a = _alpha
	if moved and not reduced:
		canvas.queue_redraw()
	page.queue_redraw()


func _fade_out(time: float) -> void:
	if _phase == "out":
		return
	_phase = "out"
	_out_time = time * (0.4 if reduced else 1.0)


## On to the next plate: the one showing fades out quicker.
func advance() -> void:
	if done or _phase == "out" or _phase == "wait" or plate >= LINES.size():
		return
	if _age < QUIET:
		return
	_fade_out(float(Plates.FADE_OUT) * 0.6)


## The rest is skipped: straight on to where the telling leads.
func skip() -> void:
	if done:
		return
	_finish()


func _finish() -> void:
	if done:
		return
	done = true
	_phase = ""
	_held = -1.0
	mark.queue_redraw()
	canvas.queue_redraw()
	page.queue_redraw()
	var after: String = str(get_tree().root.get_meta(AFTER, "round"))
	if get_tree().root.has_meta(AFTER):
		get_tree().root.remove_meta(AFTER)
	var to_title := after == "title"
	var path: String = TITLE if to_title else Run.config.round_scene
	var t := get_node_or_null("/root/Transition")
	while t != null and bool(t.call("is_busy")):
		await get_tree().process_frame
	Run.go(path, not to_title)


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		skip()
		return
	var press := false
	var release := false
	if event is InputEventKey and not event.echo:
		press = event.pressed
		release = not event.pressed
	elif event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		press = event.pressed
		release = not event.pressed
	elif event is InputEventJoypadButton:
		press = event.pressed
		release = not event.pressed
	if press:
		get_viewport().set_input_as_handled()
		if _held < 0.0:
			_held = 0.0
	elif release and _held >= 0.0:
		get_viewport().set_input_as_handled()
		_held = -1.0
		mark.queue_redraw()
		advance()


# ---------------------------------------------------------------------- drawing
## What is drawn now: the baked frame for this step (the last one held past its end).
func _frame() -> Array:
	if reduced:
		return Plates.REDUCED[plate]
	var frames: Array = Plates.FRAMES[plate]
	return frames[mini(step, frames.size() - 1)]


func _draw_plate() -> void:
	if done or plate < 0 or plate >= LINES.size() or not _tex.has(plate):
		return
	var tex: Dictionary = _tex[plate]
	var church := EnemyInk.bright()
	for e: Variant in _frame():
		var key: String = e if e is String else str(e[0])
		var at := Vector2.ZERO
		var turn := 0.0
		if not e is String:
			at = Vector2(float(e[1]), float(e[2]))
			turn = float(e[3])
		_put(tex, key, at, turn, Color.WHITE)
		if tex.has(key + "+"):
			_put(tex, key + "+", at, turn, church)
	canvas.draw_set_transform(Vector2.ZERO)


func _put(tex: Dictionary, key: String, at: Vector2, turn: float, tint: Color) -> void:
	if not tex.has(key):
		return
	var layer: Array = Plates.LAYERS[key]
	var box: Rect2 = layer[1]
	if layer[2] == null:
		canvas.draw_set_transform(Vector2.ZERO)
		canvas.draw_texture_rect(tex[key], box, false, tint)
		return
	var anchor: Vector2 = layer[2]
	canvas.draw_set_transform(at, deg_to_rad(turn), Vector2.ONE)
	canvas.draw_texture_rect(tex[key], Rect2(box.position - anchor, box.size), false, tint)


func _draw_line() -> void:
	if done or plate < 0 or plate >= LINES.size():
		return
	var font := UiKit.body_font()
	page.draw_string(font, Vector2(-half, LINE_Y), LINES[plate], HORIZONTAL_ALIGNMENT_CENTER, half * 2.0, LINE_SIZE,
		Color(MenuArt.BONE_COLOR, _line_alpha))


## The claw at the foot while a press is held: one cut, then two, then three.
func _draw_hold() -> void:
	if _held < 0.0 or done:
		return
	var cuts := 1 + mini(2, int(_held / SKIP_HOLD * 3.0))
	var x := half - 70.0
	var y := LINE_Y - 18.0
	for j in cuts:
		var a := Vector2(x + j * 7.0, y + j * 1.5)
		var b := a + Vector2(14.0, 19.0)
		var n := (b - a).normalized().orthogonal() * (1.9 - j * 0.3)
		mark.draw_colored_polygon(PackedVector2Array([a - n * 0.3, a + n, b]), MenuArt.RED_COLOR)
