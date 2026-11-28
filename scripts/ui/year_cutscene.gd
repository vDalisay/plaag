## The Year turns: a plain, dark full-screen beat shown after the results when
## a District's first win advanced the Year (Run.year_turned_from > 0).
## A black page; the old Year fades out, the new one fades in, and after a
## moment it moves on to the Upgrade Tree by itself (any key or click skips
## once the new Year is showing).
## Debug (after `--`): --screenshot=<png> saves a frame after --screenshot-delay
## (default 4) s and quits; --year-from=<n> shows n -> n+1 without a Run.
extends Control

## Seconds: the old Year alone, its fade out, the new Year's fade in, then the hold.
const HOLD_OLD := 1.2
const FADE_OUT := 0.9
const FADE_IN := 1.4
const HOLD_NEW := 1.8
const NUMERAL_SIZE := 96
const NUMERAL_COLOR := Color(0.78, 0.72, 0.60)

var _from := 1347
var _to := 1348
var _old: Label
var _new: Label
var _can_skip := false
var _gone := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var run := get_node_or_null("/root/Run")
	if run != null:
		var f := int(run.get("year_turned_from"))
		_to = int(run.get("year"))
		_from = f if f > 0 else _to - 1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--year-from="):
			_from = int(arg.trim_prefix("--year-from="))
			_to = _from + 1
	_build()
	_play()
	_debug_shot()


func _unhandled_input(event: InputEvent) -> void:
	var pressed := event.is_action_pressed("ui_accept") or event.is_action_pressed("door") \
		or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	if _can_skip:
		_continue()


func _continue() -> void:
	if _gone:
		return
	_gone = true
	var run := get_node_or_null("/root/Run")
	if run != null and run.has_method("open_tree"):
		run.call("open_tree")


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.02)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_old = _numeral(str(_from))
	_new = _numeral(str(_to))
	_new.modulate.a = 0.0


func _numeral(text: String) -> Label:
	var l := UiKit.label(text, NUMERAL_SIZE, NUMERAL_COLOR, 0, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _play() -> void:
	var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_interval(HOLD_OLD)
	tw.tween_property(_old, "modulate:a", 0.0, FADE_OUT)
	tw.tween_property(_new, "modulate:a", 1.0, FADE_IN)
	tw.tween_callback(func() -> void: _can_skip = true)
	tw.tween_interval(HOLD_NEW)
	tw.tween_callback(_continue)


func _debug_shot() -> void:
	var path := ""
	var delay := 4.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			path = arg.trim_prefix("--screenshot=")
		elif arg.begins_with("--screenshot-delay="):
			delay = float(arg.trim_prefix("--screenshot-delay="))
	if path.is_empty():
		return
	_gone = true  # stay on this scene for the shot
	await get_tree().create_timer(delay, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("screenshot saved to ", path)
	get_tree().quit()
