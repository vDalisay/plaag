## The Lead Rat's wound on the page: red cuts in from the edge nearest the blow, a
## torn black lip outside them, five drawings and gone in 0.25 s. A blow from nowhere
## (ZERO) nicks every edge. Reduced motion and effects hold one thin drawing.
extends Control

const FPS := 20.0
const REACH := [0.72, 1.0, 0.82, 0.48, 0.20]
const LIP := [1.0, 1.0, 0.86, 0.60, 0.30]

var _t := 99.0
var _from := Vector2.ZERO
var _turn := 0
var _drawn := -1


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	show_behind_parent = true


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func struck(from := Vector2.ZERO) -> void:
	_from = from.normalized()
	_t = 0.0
	_turn += 1
	_drawn = -1
	set_process(true)


func _process(delta: float) -> void:
	_t += delta / maxf(0.05, Engine.time_scale)
	var pose := floori(_t * FPS)
	if pose != _drawn:
		_drawn = pose
		queue_redraw()
	if pose >= REACH.size():
		set_process(false)


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


func _draw() -> void:
	var pose := floori(_t * FPS)
	if pose >= REACH.size():
		return
	# The autoload by path, so the quick checks (no autoloads) can compile this script.
	var settings := get_node_or_null("/root/Settings")
	var held := UiKit.reduce_motion() or (settings != null and int(settings.get("effects_level")) < 1)
	if held:
		if pose < 3:
			_rim(0.34, 0.5, 0.9)
		return
	_rim(REACH[pose], LIP[pose], 1.0)


## A point on the page's edge, `s` along it from the top left, and the way in.
func _edge(s: float) -> Array:
	var w := size.x
	var h := size.y
	s = fposmod(s, 2.0 * (w + h))
	var p: Vector2
	var n: Vector2
	if s < w:
		p = Vector2(s, 0)
		n = Vector2.DOWN
	elif s < w + h:
		p = Vector2(w, s - w)
		n = Vector2.LEFT
	elif s < 2.0 * w + h:
		p = Vector2(2.0 * w + h - s, h)
		n = Vector2.UP
	else:
		p = Vector2(0, 2.0 * (w + h) - s)
		n = Vector2.RIGHT
	return [p, n.lerp((size * 0.5 - p).normalized(), 0.35).normalized()]


func _rim(reach: float, lip: float, wide: float) -> void:
	var unit := size.y
	if _from == Vector2.ZERO:
		for side in 4:
			_gash([size.x * 0.46, size.x + size.y * 0.55, size.x * 1.56 + size.y, size.x * 2.0 + size.y * 1.46][side], unit * 0.42 * wide, unit * 0.10 * reach, unit * 0.022 * lip, side * 7.0)
		return
	var middle := size * 0.5
	var out := minf(middle.x / maxf(absf(_from.x), 0.001), middle.y / maxf(absf(_from.y), 0.001))
	var p := middle + _from * out
	var s := 0.0
	if p.y < 1.0:
		s = p.x
	elif p.x > size.x - 1.0:
		s = size.x + p.y
	elif p.y > size.y - 1.0:
		s = 2.0 * size.x + size.y - p.x
	else:
		s = 2.0 * (size.x + size.y) - p.y
	_gash(s, unit * 0.72 * wide, unit * 0.30 * reach, unit * 0.052 * lip, 0.0)
	# The claws themselves: four in a row, the second longest.
	for i in 4:
		var long: float = [0.62, 1.0, 0.86, 0.5][i]
		_claw(s + unit * (0.085 * (i - 1.5) + 0.02 * _rand(i, _turn)), unit * 0.40 * reach * long, unit * 0.030 * long, i)


## Cuts along the edge round `s`: a long one in the middle, its neighbours shorter
## and leaning after it, no two of them alike; between them the torn lip.
func _gash(s: float, half: float, deep: float, lip: float, salt: float) -> void:
	salt += _turn * 3.0
	var at := s - half
	var i := 0
	var cuts: Array[Array] = []
	while at < s + half:
		var step := size.y * lerpf(0.040, 0.125, pow(_rand(i, salt + 1.0), 1.4))
		var u := clampf((at + step * 0.5 - s) / half, -1.0, 1.0)
		var bell := pow(maxf(0.0, 1.0 - u * u), 1.5)
		cuts.append([at, step, bell, i])
		at += step
		i += 1
	for ink in [true, false]:
		for c: Array in cuts:
			_one(c, deep, lip, salt, ink)


func _one(c: Array, deep: float, lip: float, salt: float, ink: bool) -> void:
	var k: float = c[3]
	var bell: float = c[2]
	var a: Array = _edge(c[0])
	var b: Array = _edge(c[0] + c[1])
	var m: Array = _edge(c[0] + c[1] * lerpf(0.34, 0.66, _rand(k, salt + 2.0)))
	var along: Vector2 = ((b[0] as Vector2) - (a[0] as Vector2)).normalized()
	var line := size.y / 720.0 * 3.4
	var shallow := lip * bell * lerpf(0.5, 1.5, _rand(k, salt + 4.0))
	var d := deep * bell * lerpf(0.22, 1.0, pow(_rand(k, salt + 3.0), 1.6))
	var n: Vector2 = m[1]
	var out := -n * 30.0
	var tip: Vector2 = m[0] + n * (shallow + d) + along * d * (0.36 * (_rand(k, salt + 5.0) - 0.3))
	var bow: Vector2 = along * d * 0.07 * (1.0 if _rand(k, salt + 6.0) > 0.5 else -1.0)
	var w: float = float(c[1]) * lerpf(0.20, 0.40, _rand(k, salt + 7.0))
	var mid: Vector2 = (m[0] as Vector2).lerp(tip, 0.42) + bow
	var grow := line if ink else 0.0
	var fill := Woodcut.INK_COLOR if ink else Woodcut.RED_COLOR
	# The lip along the edge, and the gouge out of it.
	var la: Vector2 = a[0] + (a[1] as Vector2) * (shallow * 0.45 + grow * 1.6)
	var lb: Vector2 = b[0] + (b[1] as Vector2) * (lip * bell * 0.4 + grow * 1.6)
	_fill([a[0] + out - along * grow, la - along * grow, m[0] + n * (shallow + grow * 1.6), lb + along * grow, b[0] + out + along * grow], fill)
	if d > 6.0:
		_fill([m[0] + out - along * (w + grow), m[0] + n * shallow * 0.6 - along * (w * 0.8 + grow), mid - along * (w * 0.36 + grow), tip + n * grow * 2.4, mid + along * (w * 0.30 + grow), m[0] + n * shallow * 0.6 + along * (w * 0.72 + grow), m[0] + out + along * (w + grow)], fill)
		if not ink and bell > 0.35 and _rand(k, salt + 8.0) < 0.42:
			# The light on a wet one.
			var root: Vector2 = m[0] + n * shallow * 0.4 - along * w * 0.34
			_fill([root - along * w * 0.10, mid - along * w * 0.16, root.lerp(tip, 0.64), mid - along * w * 0.02, root + along * w * 0.10], Woodcut.BONE_COLOR)


## A rake in from the edge: fat where it went in, hooked, torn on its dark side.
func _claw(s: float, long: float, wide: float, i: int) -> void:
	var e := _edge(s)
	var n: Vector2 = e[1]
	var t := n.orthogonal()
	var bow := long * (0.16 + 0.10 * _rand(i, _turn + 4.0)) * (1.0 if _turn % 2 else -1.0)
	var up := []
	var down := []
	var lit := []
	for k in 8:
		var u := k / 7.0
		var p: Vector2 = e[0] + n * (long * u - 20.0 * (1.0 - u)) + t * bow * u * u
		var w := wide * (1.0 - u * u) * (1.0 + 0.28 * (_rand(k, i + _turn * 7.0) - 0.5))
		up.append(p + t * w * 0.5)
		down.push_front(p - t * w * (0.5 + 0.45 * _rand(k + 3, i + _turn) * (1.0 - u)))
		if k in [2, 3, 4, 5]:
			lit.append(p + t * w * 0.30)
	var line := size.y / 720.0 * 4.0
	var ink := []
	for k in up.size():
		ink.append(up[k] + (t + n * 0.4) * line * (1.0 - 0.6 * k / 7.0))
	for k in down.size():
		ink.append(down[k] + (n * 0.4 - t) * line * 1.5 * (0.4 + 0.6 * k / 7.0))
	_fill(ink, Woodcut.INK_COLOR)
	_fill(up + down, Woodcut.RED_COLOR)
	_fill([lit[0], lit[1] + t * wide * 0.07, lit[2] + t * wide * 0.06, lit[3], lit[2] - t * wide * 0.05, lit[1] - t * wide * 0.07], Woodcut.BONE_COLOR)


func _fill(points: Array, c: Color) -> void:
	var p := PackedVector2Array(points)
	if Geometry2D.triangulate_polygon(p).is_empty():
		return
	draw_colored_polygon(p, c)
	# A hair of the same ink takes the steps off the edge.
	p.append(p[0])
	draw_polyline(p, c, 1.0, true)
