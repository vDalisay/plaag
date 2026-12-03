## Endless's own mark: Blight as a thin cut line along the bottom edge (it flashes
## when it fills). Where things stand is rite_marks.gd's.
extends Control

const UNIT := 2.0 / 3.0

var fill := 0.0
## Levels waiting for the next hand: a drop each above the line.
var banked := 0:
	set(value):
		if banked != value:
			banked = value
			queue_redraw()
var level := 0:
	set(v):
		if v > level:
			_flash = 1.0
		level = v
var _flash := 0.0
var _shown := 0.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _process(delta: float) -> void:
	var was_flashing := _flash > 0.0
	var old_edge := roundi(_shown * (size.x - 40.0))
	_flash = maxf(0.0, _flash - delta * 2.0)
	_shown = fill if fill < _shown else lerpf(_shown, fill, 1.0 - exp(-10.0 * delta))
	if was_flashing or old_edge != roundi(_shown * (size.x - 40.0)):
		queue_redraw()

func _draw() -> void:
	var y := size.y - 10.0
	var x0 := 20.0
	var w := size.x - 40.0
	# A cut line tapering to nothing at both ends, and the red that runs along it.
	_taper(x0 - 3.0, y - 1.8, w + 6.0, 7.6, Woodcut.BONE_COLOR)
	_taper(x0, y, w, 4.0, Woodcut.INK_COLOR)
	var run := w * clampf(1.0 if _flash > 0.5 else _shown, 0.0, 1.0)
	if run > 8.0:
		var red := Woodcut.RED_COLOR.lerp(Woodcut.BONE_COLOR, _flash)
		var lead := minf(40.0, run * 0.5)
		draw_colored_polygon(PackedVector2Array([Vector2(x0, y + 2.0), Vector2(x0 + lead, y - 0.6), Vector2(x0 + run, y - 0.6),
			Vector2(x0 + run - 3.0, y + 4.6), Vector2(x0 + lead, y + 4.6)]), red)
	for i in mini(banked, 12):
		var s := UNIT * 1.5
		Woodcut.draw(self, "drop", Vector2(size.x * 0.5 + (i - mini(banked, 12) * 0.5) * 12.0, y - 22.0), s)

func _taper(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x, y + h * 0.5), Vector2(x + 40, y), Vector2(x + w - 40, y),
		Vector2(x + w, y + h * 0.5), Vector2(x + w - 40, y + h), Vector2(x + 40, y + h)]), c)
