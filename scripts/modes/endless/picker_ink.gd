## Ink from a Blight leaf. Every cut depends only on the selection clock and
## its index. No gameplay rolls, particle nodes or live simulation while paused.
extends RefCounted

const FLIGHT := 0.70
const INK := Color("#110e10")
const BLOOD := Color("#a51b26")
const RED := Color("#db1826")
const BONE := Woodcut.BONE_COLOR
const HALF := preload("res://scripts/modes/endless/picker_emblems.gd").BLOCK * 0.5


# The flecks cling to the moving, tilted print, just outside the text.
static func gather(fx: Node2D, card: Transform2D, k: float, tension: float) -> void:
	var count := 76 if Settings.effects_level else 36
	for i in count:
		var grain := fposmod(i * 0.754878, 1.0)
		var born := sqrt(float(i) / count) * 0.86
		var age := (tension - born) / (0.20 + grain * 0.13)
		if age < 0.0 or age >= 1.0:
			continue
		var dir := Vector2.from_angle(2.399963 * i)
		var edge := card * _rim(dir)
		var outward := (edge - card.origin).normalized()
		var curl := outward.orthogonal() * (1.0 if i % 3 else -1.0)
		var axis := (outward + curl * (0.14 + 0.64 * (1.0 - age))).normalized()
		var reach := (56.0 + 116.0 * grain) * (0.5 + tension * 0.5)
		var at := edge + axis * (k * reach * (1.0 - age * age))
		var weight := k * sin(PI * age) * (0.6 + tension)
		_cut(fx, at, -axis, weight * (4.0 + age * age * 17.0), weight * (1.2 + 1.8 * grain), i)


# Throw the rim first. The smaller cuts follow the receding edge of the rot.
static func scatter(fx: Node2D, centre: Vector2, goal: Vector2, k: float, t: float) -> void:
	var count := 116 if Settings.effects_level else 54
	for i in count:
		var grain := fposmod((i + 1) * 0.754878, 1.0)
		var layer := fposmod(i * 0.414214, 1.0)
		var burst := i % 4 == 0
		# The rim is already in flight on the first frame of the pop.
		var born := -0.035 - 0.018 * layer if burst else 0.13 + 0.24 * layer
		var end := 0.46 + 0.13 * grain + (0.0 if burst else 0.10 * layer)
		var age := (t - born) / (end - born)
		if age < 0.0 or age >= 1.0:
			continue
		var dir := Vector2.from_angle(i * 2.399963)
		var start := _rim(dir) * (1.48 if burst else 1.30 * (1.0 - 0.88 * layer))
		var bow := (78.0 if burst else 30.0) + 108.0 * grain
		var turn := (1.3 + 1.75 * grain) * (-1.0 if i % 5 == 1 else 1.0)
		var at := _path(centre, goal, start, k, bow, turn, age)
		var tail := _path(centre, goal, start, k, bow, turn, maxf(0.0, age - 0.04))
		var scale := k * minf(1.0, sin(PI * age) * 4.0)
		var flash := (1.0 - smoothstep(0.0, 0.13, t)) if burst else 0.0
		var length := scale * (3.0 + 12.0 * grain + 16.0 * age * age + flash * (12.0 + 28.0 * grain))
		_cut(fx, at, (at - tail).normalized(), length, scale * (1.3 + 3.4 * grain), i)
	# A handful of long strokes carry the eye from the print to the rat.
	for i in (7 if Settings.effects_level else 4):
		var grain := fposmod(i * 0.754878, 1.0)
		var born := 0.025 + 0.215 * grain
		var age := (t - born) / (0.445 - 0.10 * grain)
		var span := 0.33 - 0.12 * grain
		if age <= 0.0 or age >= 1.0 + span:
			continue
		var start := _rim(Vector2.from_angle(0.31 + 2.399963 * i)) * (1.36 - 0.69 * grain)
		_trail(fx, centre, goal, start, k, grain, age, span)
	if t > 0.48:
		_arrival(fx, goal, k, (t - 0.48) / (FLIGHT - 0.48))


static func _rim(dir: Vector2) -> Vector2:
	return dir * HALF / maxf(absf(dir.x), absf(dir.y))


# An outward flick and accelerating curl. All paths end on the projected rat,
# even when the camera is leading it across the street.
static func _path(centre: Vector2, goal: Vector2, start: Vector2, k: float, bow: float, turn: float, age: float) -> Vector2:
	var pull := age * age
	var curl := start.rotated(turn * (0.28 * age + 0.72 * pull))
	var reach := curl.length() * (1.0 - pull) + bow * sin(age * PI)
	return centre.lerp(goal, pull) + curl.normalized() * (k * reach)


# An uneven, pointed flake with a second cut on the lit edge.
static func _cut(fx: Node2D, at: Vector2, axis: Vector2, length: float, width: float, i: int) -> void:
	if width < 0.3 or axis.is_zero_approx():
		return
	var nose := at + axis * (length * 0.66)
	var tail := at - axis * length
	var rib := axis.orthogonal() * width
	var flank := at - rib - axis * (length * 0.18)
	_fill(fx, PackedVector2Array([nose, at + rib, tail, flank]), INK if i % 3 else BLOOD)
	if i % 4 != 2:
		_fill(fx, PackedVector2Array([nose, at + rib, tail.lerp(at, 0.34)]), BONE if i % 7 == 0 else RED)


# Sample the path behind the head so the tapered tail follows the same bend
# at any frame rate. Close the tail into the rat without crossing its centre.
static func _trail(fx: Node2D, centre: Vector2, goal: Vector2, start: Vector2, k: float, grain: float, age: float, span: float) -> void:
	var bow := 74.0 + 59.0 * grain
	var turn := 1.48 + 1.42 * grain
	var front := minf(1.0, age)
	var back := maxf(0.0, age - span)
	var width := k * (4.0 + 11.0 * grain * grain) * minf(1.0, (front - back) * 7.0)
	if width < 0.45:
		return
	var pos := _path(centre, goal, start, k, bow, turn, back)
	var edge := Vector2.ZERO
	for j in range(1, 9):
		var u := float(j) / 8.0
		var next := _path(centre, goal, start, k, bow, turn, lerpf(back, front, u))
		var along := (next - pos).normalized()
		var side := along.orthogonal()
		var nick := sin(j * 8.7 + 37.0 * grain)
		var rib := side * (width * u * u * (1.0 - u) * (6.0 + 2.7 * nick))
		# The grain tears away in uneven slivers along the outside of the bend.
		if j > 1 and j < 8:
			var tear := pos - edge * 0.6
			var barb := tear - along * width * (2.7 + nick * 1.8) - side * width * 0.72
			_fill(fx, PackedVector2Array([tear, barb, next - rib]), INK)
			_cut(fx, pos - side * width * (2.1 + nick), along, width * (1.15 + nick * 0.6), width * 0.25, j)
		_fill(fx, PackedVector2Array([pos + edge, next + rib, next - rib, pos - edge]), INK)
		_fill(fx, PackedVector2Array([pos + edge * 0.36, next + rib * 0.36, next + rib, pos + edge]), RED if j > 4 else BLOOD)
		if j in [5, 6, 7]:
			fx.draw_line(pos + edge, next + rib, BONE, k * 1.45)
		pos = next
		edge = rib


static func _arrival(fx: Node2D, goal: Vector2, k: float, age: float) -> void:
	var hit := 1.0 - (1.0 - age) * (1.0 - age)
	for i in 11:
		var dir := Vector2.from_angle(i * 2.399963)
		var grain := fposmod(i * 0.754878, 1.0)
		var at := goal + dir * (k * (24.0 + (35.0 + 65.0 * grain) * hit))
		_cut(fx, at, dir, k * (1.0 - hit) * (13.0 + 19.0 * grain), k * (1.0 - hit) * 4.5, i)
	for i in 2:
		var begin := float(i) * PI + 1.3 * hit
		var radius := k * (22.0 + hit * 52.0)
		fx.draw_arc(goal, radius, begin, begin + 2.65 * (1.0 - hit), 18, INK, k * (7.0 - 6.0 * hit))
		fx.draw_arc(goal, radius - 4.0 * k, begin, begin + 2.4 * (1.0 - hit), 18, RED, k * (4.0 - 3.0 * hit))


## A sliver folded flat or over itself at some frame times cannot be filled:
## those are skipped rather than handed to the renderer.
static func _fill(fx: Node2D, points: PackedVector2Array, ink: Color) -> void:
	if Geometry2D.triangulate_polygon(points).is_empty():
		return
	fx.draw_colored_polygon(points, ink)
