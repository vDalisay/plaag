## Endless's own mark: Blight as the Lead Rat's own tail. It comes out from behind the
## health mark's head, loops up round the back of its skull and behind its ears, and
## grows on along the top of the page, ring by ring, toward the level's number, the way
## a candle burns down but the other way. Its rim is red, the HUD's, so it reads as the
## mark and not as one more rat's tail in the street. The levels owed for the next hand
## hang under the number as red drops. At a level the whole tail goes red for a drawing
## and what grew is shed back to the loop, then grows again. Parts: meter_cuts.gd (the
## run's rings, cut beside the hud2 work notes) and meter_loop.gd (the loop, cut beside
## the hud work notes). It is drawn under the head (hud.gd add_mode_control). Where
## things stand is rite_marks.gd's.
extends Control

const RunClock := preload("res://scripts/game/run_clock.gd")
const PrintBudget := preload("res://scripts/modes/endless/print_budget.gd")
const Cuts := preload("res://scripts/modes/endless/meter_cuts.gd")
const Loop := preload("res://scripts/modes/endless/meter_loop.gd")
const UNIT := 2.0 / 3.0
const FPS := 12.0
## The run's middle, from the top of the page, and where it leaves the loop.
const MIDDLE: float = Loop.END.y
const LEFT: float = Loop.END.x
## The number's right edge, from the page's right.
const RIGHT := 133.0
var elapsed := -1.0
## Thickness where the run leaves the loop and where a full tail would end.
## Grows with Blight `level` from thin/light at level 0 up to LEVEL_CAP.
const THICK: float = Loop.THICK
const THIN := 5.0
const LEVEL_CAP := 12
const LEVEL_EXP := 0.85
const THICK_MIN := 7.6
const THICK_MAX := 19.6
const THIN_MIN := 2.6
const THIN_MAX := 9.6
## Short blend from Loop.THICK right after the loop so every level joins cleanly.
const COLLAR := 36.0
## Rim, page units, of the big and the small print: red, bone while the tail is red.
const RIM := 1.8
## Print scales (page units per part unit) across thin level-0 to heavy late-level tails.
const HUGE := 1.00
const BIG := 0.65
const SMALL := 0.32
const FIGURE := 1.25
const SHED := [1.0, 1.0, 0.70, 0.40, 0.15, 0.0]
const POP := [1.35, 1.25, 1.15, 1.07]
const MOST_DROPS := 8
## The track ahead: a red line with an ink heart, scaling lighter at level 0.
const TRACK_MIN := 2.2
const TRACK_MAX := 4.4
const TRACK_HEART_MIN := 0.8
const TRACK_HEART_MAX := 1.7
const WAVE_MIN := 2.7
const WAVE_MAX := 4.8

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
		if level != v:
			level = v
			queue_redraw()

var _ready_done := false
var _leveled := 99.0
var _shown := 0.0
var _t := 0.0
var _frame := -1
var _px := -1.0
var _task := -1
var _images := {}
var _prints := {}             # "part/size/kind" -> ImageTexture


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_ready_done = true
	if DisplayServer.get_name() != "headless":
		_fit()


func _process(delta: float) -> void:
	if (_task >= 0 or not _images.is_empty()) and PrintBudget.available():
		if _task >= 0 and RunClock.task_done(_task):
			_join()
		if _task < 0 and not _images.is_empty():
			_texture(_images.keys()[0])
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
	if DisplayServer.get_name() == "headless":
		return
	_fit()
	if elapsed >= 0.0:
		_draw_clock()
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
	var grown := full * share
	_draw_track(LEFT + maxf(grown, _tip_length(grown, full) * 0.8), end)
	_draw_tail(full, grown, red)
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
	var g := _level_growth()
	draw_polyline(line, Woodcut.RED_COLOR, lerpf(TRACK_MIN, TRACK_MAX, g), true)
	draw_polyline(line, Woodcut.INK_COLOR, lerpf(TRACK_HEART_MIN, TRACK_HEART_MAX, g), true)


## The loop and then the run, `length` long of a `full` one: every rim first, then
## every part, so no rim crosses the ink where two meet.
func _draw_tail(full: float, length: float, red: bool) -> void:
	var placed := _lay(full, length)
	for kind in ["rim_bone" if red else "rim", "red" if red else "ink"]:
		var loop := _print_loop(kind)
		if loop != null:
			draw_texture_rect(loop, (Loop.LOOP[0] as Rect2).grow(Woodcut.PAD), false)
		for p: Array in placed:
			var s: float = p[2]
			var base := HUGE if s >= 0.78 else (BIG if s >= 0.42 else SMALL)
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


## The tip's length on the page when the run is `length` long.
func _tip_length(length: float, full: float) -> float:
	return Cuts.TIP * _thick(length, full) / Cuts.THICK


## [part, x along the run, page units per part unit], from the loop to the tip. The
## run leaves the loop as rings; the tip is always there, even when nothing has grown.
func _lay(full: float, length: float) -> Array:
	var out := []
	var tip := _tip_length(length, full)
	var stop := length - tip
	var x := 0.0
	var k := 0
	while x < stop:
		var s := _thick(x, full) / Cuts.THICK
		var v: int = Cuts.ROW[k % Cuts.ROW.size()]
		out.append(["seg%d" % v, x, s])
		x += float(Cuts.LENGTHS[v]) * s
		k += 1
	out.append(["tip", maxf(stop, 0.0), _thick(maxf(0.0, stop), full) / Cuts.THICK])
	return out


## 0..1 growth factor from Blight level (0 -> LEVEL_CAP).
func _level_growth() -> float:
	return pow(clampf(float(level) / float(LEVEL_CAP), 0.0, 1.0), LEVEL_EXP)


func _root_thick() -> float:
	return lerpf(THICK_MIN, THICK_MAX, _level_growth())


func _tip_thick() -> float:
	return lerpf(THIN_MIN, THIN_MAX, _level_growth())


func _thick(x: float, full: float) -> float:
	var body := lerpf(_root_thick(), _tip_thick(), clampf(x / full, 0.0, 1.0))
	if x < COLLAR:
		return lerpf(Loop.THICK, body, smoothstep(0.0, COLLAR, x))
	return body


## The run lies in a slow wave that runs toward its tip, still where it leaves the loop
## and still when motion is reduced.
func _wave(x: float) -> float:
	var amp := lerpf(WAVE_MIN, WAVE_MAX, _level_growth())
	var swing := amp * clampf(x / 520.0, 0.0, 1.0)
	var run := 0.0 if calm() else _frame * 0.06
	return swing * sin(x / 55.0 - run)


# ------------------------------------------------------------------------- prints
## Prints anew when the page's size changes.
func _fit() -> void:
	var px := snappedf(Woodcut.pixel_scale(self), 0.125)
	if not is_equal_approx(px, _px):
		_join()
		_px = px
		_prints.clear()
		_images.clear()
		_task = WorkerThreadPool.add_task(_warm.bind(px))


func _exit_tree() -> void:
	_join()


func _join() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _warm(px: float) -> void:
	for kind: String in ["rim", "ink", "rim_bone", "red"]:
		_images["loop/" + kind] = _raster(Loop.LOOP[0], _layers(Loop.LOOP[1], Loop.LOOP[2], RIM, kind), maxf(0.25, px))
		for part: String in Cuts.PARTS:
			var spec: Array = Cuts.PARTS[part]
			for base: float in [SMALL, BIG, HUGE]:
				var key := "%s/%.2f/%s" % [part, base, kind]
				_images[key] = _raster(Rect2(Vector2.ZERO, (spec[0] as Rect2).end),
					_layers(spec[1], spec[2], RIM / base, kind), maxf(0.25, px * base))


func _texture(key: String) -> Texture2D:
	if not _prints.has(key):
		_join()
		var image: Image = _images[key]
		_prints[key] = ImageTexture.create_from_image(image) if image else null
		_images.erase(key)
	return _prints[key]


## `kind`: "rim" (red), "rim_bone", "ink" or "red" (ink and red change places).
func _layers(outline: String, layers: Array, rim: float, kind: String) -> Array:
	var out := []
	if kind.begins_with("rim"):
		out.append([outline, Woodcut.BONE if kind == "rim_bone" else Woodcut.RED, rim])
		return out
	for l: Array in layers:
		var colour: String = l[1]
		if kind == "red":
			colour = Woodcut.RED if colour == Woodcut.INK else (Woodcut.INK if colour == Woodcut.RED else colour)
		out.append([l[0], colour, 0.0])
	return out


func _print(part: String, base: float, kind: String) -> Texture2D:
	return _texture("%s/%.2f/%s" % [part, base, kind])


## The loop, printed in page units: its box is Loop.LOOP's own, not from the origin.
func _print_loop(kind: String) -> Texture2D:
	return _texture("loop/" + kind)


## Layers [path, colour, rim] over `view` grown by the stamp's pad; a rim is a stroke
## in the layer's own colour (Woodcut.raster's rims are always bone).
static func _raster(view: Rect2, layers: Array, px: float) -> Image:
	var room := view.grow(Woodcut.PAD)
	var svg := PackedStringArray(['<svg xmlns="http://www.w3.org/2000/svg" width="%.3f" height="%.3f" viewBox="%.3f %.3f %.3f %.3f">' % [
			room.size.x, room.size.y, room.position.x, room.position.y, room.size.x, room.size.y]])
	for l: Array in layers:
		if float(l[2]) > 0.0:
			svg.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.3f" stroke-linejoin="round" fill-rule="evenodd"/>' % [l[0], l[1], l[1], float(l[2]) * 2.0])
		else:
			svg.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [l[0], l[1]])
	svg.append("</svg>")
	var img := Image.new()
	if img.load_svg_from_string("".join(svg), px) != OK:
		return null
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return img

## The dial is total playing time. Each minute burns one taper to the socket.
## Both stop with the director during choices, menus and other pauses.
func _draw_clock() -> void:
	var seconds := floori(elapsed)
	var reading := "%02d:%02d" % [seconds / 60, seconds % 60]
	var numeral := minf(0.72, 81.0 / Woodcut.number_width(reading, 1.0))
	var width := Woodcut.number_width(reading, numeral)
	var ink := Woodcut.INK_COLOR
	var bone := Woodcut.BONE_COLOR
	var red := Woodcut.RED_COLOR
	var x := size.x - 24.0
	var left := minf(-94.0, -width - 26.0)
	draw_set_transform(Vector2(x, 0), 0.0)
	# A black iron bracket struck through the top border.
	draw_colored_polygon(PackedVector2Array([Vector2(left - 5, 6), Vector2(12, 4), Vector2(17, 40), Vector2(-7, 45), Vector2(-18, 38), Vector2(left, 39), Vector2(left - 7, 22)]), ink)
	draw_line(Vector2(left, 8), Vector2(-13, 6), red, 2.0, true)
	draw_line(Vector2(left, 36), Vector2(-15, 38), red, 1.5, true)
	Woodcut.plain(self, reading, Vector2(-16 - width, 22.0 - 15.0 * numeral), numeral)
	var top := 17.0 + floorf(fmod(elapsed, 60.0) * 0.26)
	var sway := 0.0 if calm() else sin(elapsed * 5.1) * 1.5 + sin(elapsed * 11.1) * 0.5
	draw_colored_polygon(PackedVector2Array([Vector2(-6, top), Vector2(-1, top+1), Vector2(5, top-1), Vector2(6, 36), Vector2(-6, 36)]), bone)
	draw_line(Vector2(2, top+2), Vector2(3, 35), Color("#735449"), 2, true)
	draw_line(Vector2(-4, top+2), Vector2(-5, minf(top+8, 35)), Color("#b99877"), 1, true)
	draw_line(Vector2(-6, top), Vector2(-7, minf(top+5, 34)), bone, 2, true)
	draw_line(Vector2(0, top+2), Vector2(0, top-5), ink, 1.8, true)
	draw_colored_polygon(PackedVector2Array([Vector2(0,top-1), Vector2(-5,top-5), Vector2(-4,top-9), Vector2(2+sway,top-16), Vector2(2,top-11), Vector2(5,top-6), Vector2(4,top-3)]), red)
	draw_colored_polygon(PackedVector2Array([Vector2(0,top-2), Vector2(-2,top-6), Vector2(sway,top-10), Vector2(2,top-5)]), bone)
	draw_polyline(PackedVector2Array([Vector2(-11,34),Vector2(-8,38),Vector2(8,38),Vector2(11,34)]), bone, 1.6, true)
	draw_line(Vector2(-4,41), Vector2(4,41), red, 2, true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
