extends Node
## The pointer everywhere (autoload "BoneArrow"; the owner's ask of 2026-12-16):
## the system arrow becomes a bone arrow cut out of a heavy ink block, the ink
## thicker on its shadow side (below and right), two cuts down its length and one
## across the wing. It reads on the pale street by its ink and on a black page by
## its bone. In play, while Surge is held, its head is printed in our red
## (surge_reticle.gd says when); on the Shire, in the picker and every menu it is
## the plain arrow. The tip is the hotspot.
##
## Sized by the screen's lines, not the window's (the canvas stretch leaves the
## window's own size out): about 43 px tall at 1080, 57 at 1440, 86 at 2160, about
## twice the claw it replaces. Printed again when the window changes size. Nothing
## without a window. `--cursor-film[=x,y]` also prints it into the picture at that
## share of the screen (0.62, 0.42 by default), since a still of the viewport
## leaves the system's pointer out.

const Woodcut := preload("res://scripts/ui/woodcut.gd")
## The drawing's units across and down (Woodcut's PAD lies round it).
const BOX := Vector2(21, 31)
## Pixels a unit at 1080 screen lines.
const PX_1080 := 1.4
## The ink block, its tip at the hotspot: the arrow grown unevenly, thin on the
## lit edges, heavy under the wing and along the tail.
const BLOCK := "M-0.7 -1.5 Q-2.6 13.0 -0.9 29.6 L6.5 23.7 Q8.0 28.4 10.0 32.8 L18.0 29.6 Q16.2 25.0 14.0 21.2 L23.2 19.8 Q11.6 7.6 -0.7 -1.5Z"
## The bone cut out of it: each long edge bowed, the ends off square.
const BODY := "M0.8 0.6 Q-0.6 13.2 1.0 26.2 L7.0 20.4 Q8.9 25.4 11.2 30.2 L15.4 28.2 Q13.4 23.4 11.0 18.6 L19.4 18.0 Q9.6 9.8 0.8 0.6Z"
## Ink cuts back into the bone: down the head's lit side, down the tail, across the wing.
const CUTS := [
	"M3.4 7.2 Q2.6 14.6 3.8 21.2 Q5.2 14.2 3.4 7.2Z",
	"M10.4 21.6 Q12.2 25.0 12.6 28.6 Q11.0 25.2 10.4 21.6Z",
	"M8.2 15.6 Q12.6 15.8 15.6 16.8 Q11.6 17.4 8.2 15.6Z",
]
## Held: the head in red, torn off across under the wing's root.
const HEAD := "M1.6 3.6 Q1.0 8.6 1.2 12.8 L3.0 11.4 L4.4 13.6 L6.6 11.2 L8.6 12.8 L10.4 10.6 Q5.4 7.4 1.6 3.6Z"
## Where the click lands: a hair inside the block's tip.
const TIP := Vector2(-0.3, -0.9)

static var _arrows: Array[Texture2D] = []
static var _hotspot := Vector2.ZERO
static var _held := false
static var _shown := -1
var _film: Node2D
var _film_at := Vector2(0.62, 0.42)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless":
		return
	_print()
	get_tree().root.size_changed.connect(_print)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cursor-film"):
			var at := a.trim_prefix("--cursor-film").trim_prefix("=").split(",")
			if at.size() == 2:
				_film_at = Vector2(float(at[0]), float(at[1]))
			var layer := CanvasLayer.new()
			layer.layer = 128
			add_child(layer)
			_film = Node2D.new()
			_film.draw.connect(_draw_film)
			layer.add_child(_film)


func _process(_delta: float) -> void:
	if _film != null:
		_film.queue_redraw()


## Surge held in play (true) or let go (false).
static func hold(on: bool) -> void:
	if on == _held:
		return
	_held = on
	_apply()


static func held() -> bool:
	return _held


static func _apply() -> void:
	if _arrows.size() < 2:
		return
	var want := 1 if _held else 0
	if want == _shown:
		return
	_shown = want
	for shape in [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND]:
		Input.set_custom_mouse_cursor(_arrows[want], shape, _hotspot)


func _print() -> void:
	var px := clampf(PX_1080 * float(_lines()) / 1080.0, 0.9, 3.2)
	_arrows = [Woodcut.raster(BOX, layers(false), px), Woodcut.raster(BOX, layers(true), px)]
	_hotspot = (Vector2.ONE * Woodcut.PAD + TIP) * px
	_shown = -1
	_apply()


## The screen's lines where the window stands, or the window's if it is taller.
func _lines() -> int:
	var screen := DisplayServer.window_get_current_screen()
	return maxi(DisplayServer.screen_get_size(screen).y, get_window().size.y)


## The drawing as Woodcut layers: the block, the bone, the red head when held, the cuts.
static func layers(on: bool) -> Array:
	var out := [[BLOCK, Woodcut.INK, 0.0], [BODY, Woodcut.BONE, 0.0]]
	if on:
		out.append([HEAD, Woodcut.RED, 0.0])
	for c: String in CUTS:
		out.append([c, Woodcut.INK, 0.0])
	return out


func _draw_film() -> void:
	if _arrows.size() < 2:
		return
	var tex := _arrows[1 if _held else 0]
	var stretch := get_tree().root.get_final_transform().get_scale().y
	var at := get_tree().root.get_visible_rect().size * _film_at
	_film.draw_set_transform(at - _hotspot / stretch, 0.0, Vector2.ONE / stretch)
	_film.draw_texture(tex, Vector2.ZERO)
	_film.draw_set_transform(Vector2.ZERO)
