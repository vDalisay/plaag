## The Candle as a woodcut tallow stub that burns down: wax shrinks from the top,
## drips run down its sides and set, the pool round its foot spreads, and the
## flame flickers at the ink look's 12 fps. No numerals; the wax is the timer.
##
## `left` and `total` are seconds. The height is proportional to seconds, so a
## longer Candle is a taller one. Near the end the flame gutters low and red;
## at zero it dies into a thread of smoke. A raised `left` (a fresh Candle in
## Endless) grows the wax back and relights it.
class_name HudCandle
extends Control

const UNIT := 2.0 / 3.0          # mockup pixels (1080p) to base pixels (720p)
const HALF := 50.0               # half the wax's width
const SHORTEST := 120.0          # a fresh Candle's height, at least
const TALLEST := 190.0
const PX_PER_SECOND := 1.55
const STUB := 13.0               # what is left of the wax at zero
const FPS := 12.0
const LOW_SECONDS := 12.0
const GROW_TIME := 0.7
## Drips per side: the height (share of a full Candle) each one spills from.
const DRIPS := [[0.97, 0.72, 0.46, 0.24], [0.88, 0.60, 0.35]]

var left := 0.0
var total := 1.0
var known := false

var _h := -1.0
var _t := 0.0
var _wax: Texture2D
var _wax_key := ""
var _drop_t := 1.5
var _drop_side := -1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(230, 290) * UNIT
	size = custom_minimum_size


func _process(delta: float) -> void:
	if not known:
		return
	_t += delta
	var want := _height(left)
	if _h >= 0.0 and want > _h + 2.0:
		_h = minf(want, _h + (_height(total) - STUB) * delta / GROW_TIME)
	else:
		_h = want
	if not UiKit.reduce_motion():
		_drop_t -= delta
		if _drop_t < -0.8:
			_drop_t = randf_range(2.2, 4.5)
			_drop_side = -_drop_side
	if Run.mode != "endless" or floori(_t * FPS) != floori((_t - delta) * FPS):
		queue_redraw()


func full_height() -> float:
	return clampf(total * PX_PER_SECOND, SHORTEST, TALLEST)


func _height(seconds: float) -> float:
	return lerpf(STUB, full_height(), clampf(seconds / maxf(1.0, total), 0.0, 1.0))


func _draw() -> void:
	if not known or _h < 0.0:
		return
	var out := left <= 0.0
	var low := not out and left <= minf(LOW_SECONDS, total * 0.2)
	# The foot sits at a fixed line below the tallest Candle's flame.
	var foot := Vector2(size.x * 0.5, 66.0 * UNIT + full_height() * UNIT)
	_draw_wax(foot)
	var frame := int(_t * FPS)
	var top := foot + Vector2(-13.0, -_h + 4.0) * UNIT
	if out:
		Woodcut.draw(self, "smoke_%d" % (frame / 3 % 2), top + Vector2(6, -40) * UNIT, UNIT * 1.2, Color(1, 1, 1, 0.85))
		return
	# Picked by hash, so the flicker never reads as a cycle.
	var kind := "flame_%d" % posmod(hash(frame / 2), 5)
	var fs := 1.96
	if low:
		kind = "flame_low_%d" % (frame / 2 % 2)
		fs = 1.7 + (0.25 if frame % 12 < 2 else 0.0)
	if UiKit.reduce_motion():
		kind = "flame_low_0" if low else "flame_0"
	Woodcut.draw(self, kind, top + Vector2(0, -24.0 * fs) * UNIT, UNIT * fs)
	if _drop_t < 0.0 and _h > STUB + 26.0:
		var k := floorf((-_drop_t / 0.8) * 9.0) / 9.0
		var y := lerpf(-_h + 2.0, -14.0, k * k)
		var x := _drop_side * (HALF + 2.0) + (-6.0 if _drop_side < 0.0 else 0.0)
		Woodcut.draw(self, "drop", foot + Vector2(x, y) * UNIT, UNIT)


func _draw_wax(foot: Vector2) -> void:
	var px := maxf(0.05, snappedf(Woodcut.pixel_scale(self) * UNIT, 0.05))
	var h := snappedf(_h, 0.5)
	var key := "%.1f@%.2f" % [h, px]
	var box := Vector2(230, TALLEST + 40.0)
	if key != _wax_key:
		_wax_key = key
		_wax = Woodcut.raster(box, _wax_layers(h, box), px)
	if _wax != null:
		var at := foot - Vector2(box.x * 0.5, box.y - 12.0) * UNIT
		draw_texture_rect(_wax, Rect2(at - Vector2.ONE * Woodcut.PAD * UNIT, (box + Vector2.ONE * Woodcut.PAD * 2.0) * UNIT), false)


func _wax_layers(h: float, box: Vector2) -> Array:
	var origin := Vector2(box.x * 0.5, box.y - 12.0)
	var burnt := 1.0 - (h - STUB) / (full_height() - STUB)
	var pool := 62.0 + 34.0 * burnt
	var deep := 10.0 + 4.0 * burnt
	var p := PackedVector2Array()
	# Foot and pool, left side.
	p.append_array([Vector2(-pool, 1), Vector2(-pool + 3, -deep * 0.55), Vector2(-pool * 0.80, -deep * 0.75),
		Vector2(-HALF - 7, -deep)])
	var y := -deep - 6.0
	while y > -h + 9.0:
		p.append(Vector2(-_edge(-y, h, 0), y))
		y -= 7.0
	# The molten top: two uneven lips and the hollow the wick stands in.
	var dip := clampf(h * 0.06, 2.0, 7.0)
	p.append_array([Vector2(-_edge(h, h, 0) - 1, -h + 4), Vector2(-HALF + 3, -h - 3), Vector2(-HALF + 13, -h - 5),
		Vector2(-HALF + 26, -h + 1), Vector2(-16, -h + dip), Vector2(4, -h + dip + 1), Vector2(17, -h + dip - 2),
		Vector2(HALF - 22, -h - 1), Vector2(HALF - 10, -h - 6), Vector2(HALF - 1, -h - 3), Vector2(_edge(h, h, 1) + 1, -h + 5)])
	y = -h + 11.0
	while y < -deep - 5.0:
		p.append(Vector2(_edge(-y, h, 1), y))
		y += 7.0
	p.append_array([Vector2(HALF + 8, -deep + 1), Vector2(pool * 0.78, -deep * 0.8), Vector2(pool - 4, -deep * 0.5), Vector2(pool, 2),
		Vector2(pool * 0.82, 7), Vector2(pool * 0.5, 5), Vector2(pool * 0.18, 9), Vector2(-pool * 0.16, 6),
		Vector2(-pool * 0.45, 9), Vector2(-pool * 0.8, 6)])
	var layers: Array = [[_smooth(p, origin), Woodcut.INK, 2.8]]
	var cuts := PackedStringArray()
	# The lit inner lip.
	cuts.append(_leaf(origin, Vector2(-HALF + 8, -h + 5), Vector2(-8, -h + dip + 10), Vector2(HALF - 10, -h + 3), 5.5))
	# Vertical gouges down the lit side, a few answering on the right.
	for g: Array in [[-HALF + 8, 20, 50, 7.0], [-HALF + 7, 58, 96, 8.0], [-HALF + 8, 104, 152, 7.5], [-HALF + 8, 160, 180, 6.0],
			[-HALF + 21, 30, 66, 4.6], [-HALF + 20, 80, 122, 5.0], [-HALF + 21, 130, 168, 4.4],
			[-HALF + 33, 18, 36, 3.2], [-HALF + 32, 56, 88, 3.4], [-HALF + 33, 112, 136, 3.0],
			[HALF - 10, 24, 72, 4.6], [HALF - 11, 90, 142, 4.6], [HALF - 20, 18, 40, 3.2], [HALF - 19, 66, 100, 3.4], [HALF - 20, 122, 148, 3.0],
			[-4, 16, 30, 2.8], [12, 42, 60, 2.6], [2, 92, 110, 2.6]]:
		var a := float(g[1])
		var b := minf(float(g[2]), h - 16.0)
		if b - a > 8.0:
			cuts.append(_leaf(origin, Vector2(g[0], -a), Vector2(float(g[0]) + 1.6, -(a + b) * 0.5), Vector2(g[0], -b), g[3]))
	# Drips are cut free of the wax by a line down their inner side.
	for side in 2:
		for share: float in DRIPS[side]:
			var span := _drip(share, h)
			if span.y - span.x > 10.0:
				var sx := -1.0 if side == 0 else 1.0
				cuts.append(_leaf(origin, Vector2(sx * (HALF - 3), -span.x - 4), Vector2(sx * (HALF - 1), -(span.x + span.y) * 0.5), Vector2(sx * (HALF - 4), -span.y + 2), 4.2))
	# The pool.
	cuts.append(_leaf(origin, Vector2(-pool * 0.86, 0), Vector2(-pool * 0.6, -4), Vector2(-HALF * 0.6, -1), 4.0))
	cuts.append(_leaf(origin, Vector2(HALF * 0.5, 1), Vector2(pool * 0.7, -4), Vector2(pool * 0.9, 1), 4.0))
	if burnt > 0.35:
		cuts.append(_leaf(origin, Vector2(-pool * 0.7, 5), Vector2(-pool * 0.4, 2), Vector2(-pool * 0.2, 5), 3.0))
	layers.append([" ".join(cuts), Woodcut.BONE, 0.0])
	return layers


## Half width of the wax at height `y`, with the hand's wobble and the drips.
func _edge(y: float, h: float, side: int) -> float:
	var x := HALF + 1.8 * sin(y * 0.11 + side * 2.1) + 1.1 * sin(y * 0.29 + side)
	for share: float in DRIPS[side]:
		var span := _drip(share, h)
		if span.y > span.x and y >= span.x - 5.0 and y <= span.y:
			x = maxf(x, HALF + 6.0 + 2.6 * exp(-pow((y - span.x - 3.0) / 6.0, 2.0)) + 0.8 * sin(y * 0.2))
	return x


## The (tip, top) heights of the drip that spilled at `share` of a full Candle.
func _drip(share: float, h: float) -> Vector2:
	var born := share * full_height()
	if h > born:
		return Vector2.ZERO
	var tip := maxf(17.0, born - 12.0 - (born - h) * 1.7)
	return Vector2(tip, h)


## A closed path through the midpoints of `p`, curving by each point.
static func _smooth(p: PackedVector2Array, o: Vector2) -> String:
	var n := p.size()
	var m := (p[n - 1] + p[0]) * 0.5 + o
	var s := PackedStringArray(["M%.2f %.2f" % [m.x, m.y]])
	for i in n:
		var c := p[i] + o
		var e := (p[i] + p[(i + 1) % n]) * 0.5 + o
		s.append("Q%.2f %.2f %.2f %.2f" % [c.x, c.y, e.x, e.y])
	s.append("Z")
	return " ".join(s)


## A gouge: a thin leaf from `a` to `b` bowing through `c`, `w` wide.
static func _leaf(o: Vector2, a: Vector2, c: Vector2, b: Vector2, w: float) -> String:
	var n := (b - a).normalized().orthogonal() * w
	a += o
	b += o
	var c1 := c + o
	var c2 := c1 + n
	return "M%.2f %.2f Q%.2f %.2f %.2f %.2f Q%.2f %.2f %.2f %.2fZ" % [a.x, a.y, c1.x, c1.y, b.x, b.y, c2.x, c2.y, a.x, a.y]
