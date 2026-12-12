extends Control
## The First Night's one line (docs/adr/0013): a plain line at the foot of the page
## with the key it asks for, in bone on the dark, fading in as a lesson starts and
## out when it is done. Never more than one; the world never waits for it.
## A note (note()) is the one exception: a short paragraph over the first Perk hand.

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
## 720-line units.
const SIZE := 24
const KEY_SIZE := 18
## Above the HUD's ability mark at the foot of the screen (in 720ths of its height).
const FOOT := 150.0
const FADE := 0.55

var _text := ""
var _key := ""
var _shown := 0.0
var _want := 0.0
var _note := ""
var _said := 0
var _now := ""
## Where the line is centred across (pixels); below 0, the middle of the view. The
## Nest centres it on its warren, on the right half (the user's call of 2026-12-11).
var centre_x := -1.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 40


## Says `text`, with `key` (an input action, or a key's own words like "WASD") on its cap.
func say(text: String, key := "") -> void:
	if text == _text and key == _key and _want > 0.0:
		return
	_said += 1
	_now = text
	var mine := _said
	if _shown > 0.0 and text != _text:
		# The old line goes out first, then the new one comes in.
		_want = 0.0
		get_tree().create_timer(FADE * _shown, true, false, true).timeout.connect(
				_show_line.bind(mine, text, key), CONNECT_ONE_SHOT)
		return
	_show_line(mine, text, key)


func _show_line(mine: int, text: String, key: String) -> void:
	if mine != _said or not is_inside_tree():
		return
	_text = text
	_key = key
	_want = 1.0


## The lesson is done: the line goes.
func clear() -> void:
	_said += 1
	_now = ""
	_want = 0.0


## The line now being said, or coming in ("" once cleared), for the checks.
func said() -> String:
	return _now


## A short note over a paused page (the first Perk hand), gone with the hand.
func note(text: String) -> void:
	_note = text
	queue_redraw()


func _process(delta: float) -> void:
	var before := _shown
	_shown = move_toward(_shown, _want, delta / FADE)
	if _shown != before or _note != "":
		queue_redraw()


func _glyph() -> String:
	if _key == "":
		return ""
	if InputMap.has_action(_key):
		return UiKit.prompt(_key)
	return _key


func _draw() -> void:
	var font := UiKit.body_font()
	var view := get_viewport_rect().size
	var unit := view.y / 720.0
	if _note != "":
		var lines := _note.split("\n")
		var y := view.y * 0.16
		for l in lines:
			var w := font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, int(SIZE * unit)).x
			var at := Vector2((view.x - w) * 0.5, y)
			draw_string_outline(font, at, l, HORIZONTAL_ALIGNMENT_LEFT, -1, int(SIZE * unit), int(6 * unit), MenuArt.INK_COLOR)
			draw_string(font, at, l, HORIZONTAL_ALIGNMENT_LEFT, -1, int(SIZE * unit), MenuArt.BONE_COLOR)
			y += SIZE * unit * 1.35
	if _shown <= 0.0 or _text == "":
		return
	var a := _shown
	var size := int(SIZE * unit)
	var key_size := int(KEY_SIZE * unit)
	var glyph := _glyph()
	var text_w := font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var key_w := 0.0
	var pad := 7.0 * unit
	if glyph != "":
		key_w = font.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, key_size).x + pad * 2.0
	var gap := 12.0 * unit if glyph != "" else 0.0
	var mid := centre_x if centre_x >= 0.0 else view.x * 0.5
	var left := mid - (key_w + gap + text_w) * 0.5
	var base := view.y - FOOT * unit
	if glyph != "":
		# The key: a bone block cut by hand, its corners off true.
		var top := base - key_size * 1.05
		var h := key_size * 1.45
		var pts := PackedVector2Array([
			Vector2(left + 1.5 * unit, top), Vector2(left + key_w, top + 1.0 * unit),
			Vector2(left + key_w - 1.0 * unit, top + h), Vector2(left, top + h - 1.5 * unit)])
		draw_colored_polygon(pts, Color(MenuArt.BONE_COLOR, a))
		draw_string(font, Vector2(left + pad, base), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, key_size, Color(MenuArt.INK_COLOR, a))
	var at := Vector2(left + key_w + gap, base)
	draw_string_outline(font, at, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(6 * unit), Color(MenuArt.INK_COLOR, a))
	draw_string(font, at, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(MenuArt.BONE_COLOR, a))
