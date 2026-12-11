extends Node
## The pointer in play (docs/adr/0012): the system cursor becomes four claw cuts
## round a speck of our red, printed by Woodcut. Holding Surge closes the claws in
## on the spot the Adults are sent to. Paused (the picker, the menus) and off the
## world the ordinary arrow comes back. A child of a player's Lead Rat; nothing in
## a headless run or for the bot.

const Woodcut := preload("res://scripts/ui/woodcut.gd")
## Units across the drawing (the Woodcut PAD lies round it).
const BOX := 40.0
## Pixels a unit at 1080 lines.
const PX_1080 := 0.62
## [angle (deg), outer reach, inner reach, width, bow] for each claw, uneven by hand.
const CLAWS := [
	[38.0, 19.0, 8.5, 3.6, 1.6],
	[146.0, 17.0, 9.5, 3.1, -1.2],
	[219.0, 19.5, 7.5, 3.9, 1.0],
	[317.0, 15.5, 9.0, 2.8, -1.8],
]

var _shown := -1
var _cursors: Array[Texture2D] = []
var _hotspot := Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_print()
	get_viewport().size_changed.connect(_print)


func _exit_tree() -> void:
	Input.set_custom_mouse_cursor(null)


func _process(_delta: float) -> void:
	var want := -1
	if not get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		want = 1 if Input.is_action_pressed("surge") else 0
	if want == _shown:
		return
	_shown = want
	if want < 0 or _cursors.size() < 2 or _cursors[want] == null:
		Input.set_custom_mouse_cursor(null)
	else:
		Input.set_custom_mouse_cursor(_cursors[want], Input.CURSOR_ARROW, _hotspot)


func _print() -> void:
	var lines := float(get_viewport().get_visible_rect().size.y) if is_inside_tree() else 1080.0
	var px := clampf(PX_1080 * lines / 1080.0, 0.45, 1.6)
	_cursors = [Woodcut.raster(Vector2(BOX, BOX), layers(false), px), Woodcut.raster(Vector2(BOX, BOX), layers(true), px)]
	_hotspot = Vector2.ONE * (Woodcut.PAD + BOX * 0.5) * px
	_shown = -1


## The drawing: each claw a sliver bowed off its line, thickest a third of the way
## in from its outer end and cut to nothing at both; held, the claws close in.
static func layers(held: bool) -> Array:
	var c := Vector2(BOX, BOX) * 0.5
	var out := []
	for claw: Array in CLAWS:
		var a := deg_to_rad(float(claw[0]))
		var along := Vector2(cos(a), sin(a))
		var across := Vector2(-along.y, along.x)
		var reach_out: float = float(claw[1]) * (0.82 if held else 1.0)
		var reach_in: float = float(claw[2]) * (0.45 if held else 1.0)
		var w: float = float(claw[3])
		var bow: float = float(claw[4])
		var tip := c + along * reach_out
		var root := c + along * reach_in
		var mid := c + along * lerpf(reach_out, reach_in, 0.36) + across * bow
		var p := "M%.2f %.2f Q%.2f %.2f %.2f %.2f Q%.2f %.2f %.2f %.2f Z" % [
			tip.x, tip.y,
			(mid + across * w).x, (mid + across * w).y, root.x, root.y,
			(mid - across * w * 0.55).x, (mid - across * w * 0.55).y, tip.x, tip.y]
		out.append([p, Woodcut.INK, 1.7])
		# One cut of light down the claw's lit side, dying before the root.
		var c0 := c + along * (reach_out - 1.4) + across * (w * 0.15 + bow * 0.3)
		var c1 := c + along * lerpf(reach_out, reach_in, 0.62) + across * (w * 0.35 + bow * 0.5)
		var c2 := c + along * lerpf(reach_out, reach_in, 0.30) + across * (w * 0.75 + bow * 0.6)
		out.append(["M%.2f %.2f Q%.2f %.2f %.2f %.2f Z" % [c0.x, c0.y, c2.x, c2.y, c1.x, c1.y], Woodcut.BONE, 0.0])
	# The speck of red where they are sent: a drop, off round.
	var r := 2.6 if held else 1.8
	out.append(["M%.2f %.2f Q%.2f %.2f %.2f %.2f Q%.2f %.2f %.2f %.2f Q%.2f %.2f %.2f %.2f Z" % [
		c.x + 0.3, c.y - r * 1.3,
		c.x + r * 1.2, c.y - r * 0.1, c.x + r * 0.4, c.y + r,
		c.x - r * 0.6, c.y + r * 1.2, c.x - r, c.y + r * 0.1,
		c.x - r * 0.9, c.y - r * 0.8, c.x + 0.3, c.y - r * 1.3], Woodcut.RED, 1.2])
	return out
