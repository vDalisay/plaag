extends Button
## The Nest lesson's offer as a button of its own (the user's call of 2026-12-11): the
## key's cap, then "Dig this one out", on the black inside a thin rim cut by hand,
## centred under the warren on the right half of the page where the lesson's line
## stands. Under the pointer the rim goes to bone and our red claw marks it, as a word in
## focus is marked. It takes no focus: the chamber in focus keeps it, so the key on the
## cap digs that chamber as a click on the button does. It fades in, and out when gone.

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
## 720-line units, as the lesson's line.
const SIZE := 24
const KEY_SIZE := 18
const FADE := 0.55

var words := "Dig this one out"
var key := "ui_accept"
var _shown := 0.0
var _want := 1.0
var _unit := 1.0


func _ready() -> void:
	flat = true
	text = ""
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	accessibility_name = words
	z_index = 40
	for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)


## Sizes it to its words and stands it centred on `centre_x`, its words' baseline on
## `base_y` (pixels), at `unit` pixels a 720th of the screen.
func place(centre_x: float, base_y: float, unit: float) -> void:
	_unit = unit
	var font := UiKit.body_font()
	var key_w := font.get_string_size(_glyph(), HORIZONTAL_ALIGNMENT_LEFT, -1, int(KEY_SIZE * unit)).x + 14.0 * unit
	var text_w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, int(SIZE * unit)).x
	var w := key_w + 12.0 * unit + text_w + 40.0 * unit
	var h := 58.0 * unit
	size = Vector2(w, h)
	position = Vector2(centre_x - w * 0.5, base_y - h * 0.66)
	queue_redraw()


## It goes: no longer pressed, fading out, then freed.
func go() -> void:
	_want = 0.0
	disabled = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	var before := _shown
	_shown = move_toward(_shown, _want, delta / FADE)
	if _shown != before:
		queue_redraw()
	elif _want == 0.0 and _shown == 0.0:
		queue_free()


func _glyph() -> String:
	return UiKit.prompt(key) if InputMap.has_action(key) else key


func _draw() -> void:
	if _shown <= 0.0:
		return
	var a := _shown
	var u := _unit
	var lit := is_hovered() and not disabled
	var down := 1.5 * u if is_pressed() else 0.0
	var font := UiKit.body_font()
	var w := size.x
	var h := size.y
	# The black field and its rim, cut by hand: no corner true.
	var rim := PackedVector2Array([
		Vector2(2.0 * u, 1.0 * u + down), Vector2(w - 1.0 * u, 2.5 * u + down),
		Vector2(w - 2.5 * u, h - 1.0 * u + down), Vector2(1.0 * u, h - 2.0 * u + down)])
	draw_colored_polygon(rim, Color(MenuArt.INK_COLOR, a))
	var closed := rim.duplicate()
	closed.append(rim[0])
	draw_polyline(closed, Color(MenuArt.BONE_COLOR if lit else MenuArt.GREY_COLOR, a), 1.6 * u)
	if lit:
		MenuArt.claw(self, Vector2(-14.0 * u, -10.0 * u + down), 3, Color(MenuArt.RED_COLOR, a), u)
	# The key's cap, a bone block, then the words, along one baseline.
	var key_size := int(KEY_SIZE * u)
	var glyph := _glyph()
	var key_w := font.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, key_size).x + 14.0 * u
	var left := 20.0 * u
	var base := h * 0.66 + down
	var top := base - key_size * 1.05
	var kh := key_size * 1.45
	draw_colored_polygon(PackedVector2Array([
		Vector2(left + 1.5 * u, top), Vector2(left + key_w, top + 1.0 * u),
		Vector2(left + key_w - 1.0 * u, top + kh), Vector2(left, top + kh - 1.5 * u)]), Color(MenuArt.BONE_COLOR, a))
	draw_string(font, Vector2(left + 7.0 * u, base), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, key_size, Color(MenuArt.INK_COLOR, a))
	draw_string(font, Vector2(left + key_w + 12.0 * u, base), words, HORIZONTAL_ALIGNMENT_LEFT, -1, int(SIZE * u), Color(MenuArt.BONE_COLOR, a))
