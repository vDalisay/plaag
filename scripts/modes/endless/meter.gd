## Endless's own mark: Blight as a gnawed rat's tail that grows along the top of the
## page, ring by ring from its bitten root toward the level's number, the way a candle
## burns down but the other way. The levels owed for the next hand hang under the
## number as red drops. At a level the tail goes red for a drawing and is shed back to
## its root, then grows again. Parts: meter_cuts.gd (the tail generator beside the hud2
## work notes). Where things stand is rite_marks.gd's.
extends Control

const Cuts := preload("res://scripts/modes/endless/meter_cuts.gd")
const UNIT := 2.0 / 3.0
const FPS := 12.0
## The tail's middle, from the top of the page.
const MIDDLE := 20.0
## Where the root lies, clear of the health mark and its whiskers.
const LEFT := 272.0
## The number's right edge, from the page's right.
const RIGHT := 18.0
## Thickness at the root and where a full tail would end.
const THICK := 15.0
const THIN := 5.0
## Bone rim, page units, of the big and the small print.
const RIM := 1.8
## The two prints of every part: at this many page units per part unit.
const BIG := 0.75
const SMALL := 0.40
const FIGURE := 1.25
const SHED := [1.0, 1.0, 0.70, 0.40, 0.15, 0.0]
const POP := [1.35, 1.25, 1.15, 1.07]
const MOST_DROPS := 8

var fill := 0.0
## Levels waiting for the next hand: a red drop each under the number.
var banked := 0:
	set(value):
		if banked != value:
			banked = value
			queue_redraw()
var level := 0:
	set(v):
		if v > level and _ready_done:
			_leveled = 0.0
		level = v

var _ready_done := false
var _leveled := 99.0
var _shown := 0.0
var _t := 0.0
var _frame := -1
var _px := 0.0
var _prints := {}             # "part/size/kind" -> ImageTexture


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_ready_done = true


func _process(delta: float) -> void:
	var real := minf(delta / maxf(0.05, Engine.time_scale), 0.1)
	_t += real
	_leveled += real
	var frame := floori(_t * FPS)
	if frame == _frame:
		return
	_frame = frame
	var beat := floori(_leveled * FPS)
	if beat < SHED.size() and not calm():
		_shown = 0.0
	elif _leveled < 0.25 and calm():
		_shown = fill
	elif fill < _shown:
		_shown = fill
	else:
		# It grows a little each drawing, faster the further it has to go.
		_shown = minf(fill, _shown + maxf(0.004, (fill - _shown) * 0.35))
	queue_redraw()


func calm() -> bool:
	return UiKit.reduce_motion()


# ------------------------------------------------------------------------ drawing
func _draw() -> void:
	_fit()
	var beat := floori(_leveled * FPS)
	var red := beat < 2 if not calm() else _leveled < 0.25
	var share := _shown
	if not calm() and beat < SHED.size():
		share = SHED[beat]
	elif calm() and _leveled < 0.25:
		share = 1.0
	var figure := str(level)
	var big: float = UNIT * FIGURE * (POP[beat] if beat < POP.size() and not calm() else 1.0)
	var number_w := Woodcut.number_width(figure, UNIT * FIGURE)
	var end := size.x - RIGHT - number_w - 14.0
	var full := maxf(60.0, end - LEFT)
	_draw_track(LEFT + full * share, end)
	_draw_tail(full, full * share, red)
	# The level's number, at the end of the way.
	var at := Vector2(size.x - RIGHT - number_w - (big - UNIT * FIGURE) * 15.0, MIDDLE - 15.0 * big)
	Woodcut.number(self, figure, at, big, Color.WHITE, Woodcut.RED if red else Woodcut.INK)
	# The levels owed hang under it.
	var drops := mini(banked, MOST_DROPS)
	var ds := UNIT * 0.62
	for i in drops:
		var x := size.x - RIGHT - (i + 1) * 12.5 * ds * 1.25 - 2.0
		Woodcut.draw(self, "pestilence", Vector2(x, MIDDLE + 13.0 + (3.0 if i % 2 else 0.0) * ds), ds)


## Where the tail is still to grow: a thin cut line it lies along.
func _draw_track(from: float, to: float) -> void:
	if to - from < 6.0:
		return
	var line := PackedVector2Array()
	var x := from
	while x < to:
		line.append(Vector2(x, MIDDLE + _wave(x - LEFT)))
		x += 6.0
	line.append(Vector2(to, MIDDLE + _wave(to - LEFT)))
	draw_polyline(line, Woodcut.BONE_COLOR, 4.2, true)
	draw_polyline(line, Woodcut.INK_COLOR, 1.6, true)


## The tail, `length` long of a `full` one: every rim first, then every part.
func _draw_tail(full: float, length: float, red: bool) -> void:
	var placed := _lay(full, length)
	for kind in ["rim", "red" if red else "ink"]:
		for p: Array in placed:
			var s: float = p[2]
			var base := BIG if s >= 0.5 else SMALL
			var tex: Texture2D = _print(p[0], base, kind)
			if tex == null:
				continue
			var box: Rect2 = Cuts.PARTS[p[0]][0]
			var x: float = p[1]
			var turn := atan2(_wave(x + 4.0) - _wave(x - 4.0), 8.0)
			var page := Transform2D(turn, Vector2(LEFT + x, MIDDLE + _wave(x))) * Transform2D(0.0, Vector2.ONE * s, 0.0, Vector2(0.0, -Cuts.THICK * 0.5 * s))
			draw_set_transform_matrix(page)
			var room := Rect2(Vector2.ZERO, box.end).grow(Woodcut.PAD)
			draw_texture_rect(tex, room, false)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## [part, x along the tail, page units per part unit], root to tip.
func _lay(full: float, length: float) -> Array:
	var out := [["root", 0.0, _thick(0.0, full) / Cuts.THICK]]
	var tip := Cuts.TIP * _thick(length, full) / Cuts.THICK
	var stop := length - tip
	var x := Cuts.ROOT * THICK / Cuts.THICK
	var k := 0
	while x < stop:
		var s := _thick(x, full) / Cuts.THICK
		var v: int = Cuts.ROW[k % Cuts.ROW.size()]
		out.append(["seg%d" % v, x, s])
		x += float(Cuts.LENGTHS[v]) * s
		k += 1
	out.append(["tip", maxf(stop, Cuts.ROOT * THICK / Cuts.THICK * 0.5), _thick(maxf(0.0, stop), full) / Cuts.THICK])
	return out


func _thick(x: float, full: float) -> float:
	return lerpf(THICK, THIN, clampf(x / full, 0.0, 1.0))


## The tail lies in a slow wave that runs toward its tip; still when motion is reduced.
func _wave(x: float) -> float:
	var swing := 1.2 + 3.0 * clampf(x / 800.0, 0.0, 1.0)
	var run := 0.0 if calm() else _frame * 0.06
	return swing * sin(x / 55.0 - run)


# ------------------------------------------------------------------------- prints
## Prints anew when the page's size changes.
func _fit() -> void:
	var px := snappedf(Woodcut.pixel_scale(self), 0.125)
	if not is_equal_approx(px, _px):
		_px = px
		_prints.clear()


func _print(part: String, base: float, kind: String) -> Texture2D:
	var key := "%s/%.2f/%s" % [part, base, kind]
	if _prints.has(key):
		return _prints[key]
	var spec: Array = Cuts.PARTS[part]
	var box: Vector2 = (spec[0] as Rect2).end
	var layers := []
	if kind == "rim":
		layers.append([spec[1], Woodcut.BONE, RIM / base])
	else:
		for l: Array in spec[2]:
			var colour: String = l[1]
			if kind == "red":
				colour = Woodcut.RED if colour == Woodcut.INK else (Woodcut.INK if colour == Woodcut.RED else colour)
			layers.append([l[0], colour, 0.0])
	var tex := Woodcut.raster(box, layers, maxf(0.25, _px * base))
	_prints[key] = tex
	return tex
