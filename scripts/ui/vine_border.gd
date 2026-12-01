## The thin page frame of the concept sheets (docs/adr/0002): a double ink rule
## round the screen and a short leafy vine curling out of each corner.
## Restrained on purpose: it frames the page and never covers play.
## Drawn once (no animation); fills its parent.
class_name VineBorder
extends Control

## Inset of the outer rule and the gap to the inner hairline (base units).
const INSET := 7.0
const GAP := 4.0
## How far each corner vine runs along each edge, and its leaves per edge.
const REACH := 74.0
const LEAVES := 3
const LEAF_LEN := 9.0
const LEAF_WIDTH := 4.0

const INK := Color(0.165, 0.129, 0.106, 0.85)
const INK_FAINT := Color(0.165, 0.129, 0.106, 0.38)
const LEAF := Color(0.43, 0.50, 0.29, 0.9)
const LEAF_DARK := Color(0.333, 0.388, 0.227, 0.9)
const PETAL := Color(0.71, 0.32, 0.23, 0.95)
const HEART := Color(0.79, 0.59, 0.25)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size).grow(-INSET)
	if r.size.x < REACH * 3.0 or r.size.y < REACH * 3.0:
		return
	_rule(r, INK, 1.4)
	_rule(r.grow(-GAP), INK_FAINT, 1.0)
	# Corners: origin and the two edge directions running away from it.
	var corners := [
		[r.position, Vector2.RIGHT, Vector2.DOWN],
		[Vector2(r.end.x, r.position.y), Vector2.LEFT, Vector2.DOWN],
		[r.end, Vector2.LEFT, Vector2.UP],
		[Vector2(r.position.x, r.end.y), Vector2.RIGHT, Vector2.UP],
	]
	for k in corners.size():
		var c: Array = corners[k]
		_corner(c[0], c[1], c[2], k)


func _rule(r: Rect2, color: Color, width: float) -> void:
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end,
		Vector2(r.position.x, r.end.y), r.position])
	draw_polyline(pts, color, width, true)


## A vine leaving the corner along each edge: it starts on the rule, bows
## inward a little and runs out to nothing, with leaves on alternate sides.
func _corner(o: Vector2, a: Vector2, b: Vector2, idx: int) -> void:
	var inward := (a + b).normalized()
	# A small knot of leaves at the corner itself.
	_leaf(o + inward * 6.0, inward, 1.15, LEAF_DARK)
	_leaf(o + inward * 4.0, (inward + a * 0.8).normalized(), 0.9, LEAF)
	_leaf(o + inward * 4.0, (inward + b * 0.8).normalized(), 0.9, LEAF)
	_flower(o + inward * 13.0, 4.2)
	for dir: Vector2 in [a, b]:
		var side := b if dir == a else a  # points into the screen from this edge
		var pts := PackedVector2Array()
		var n := 18
		for i in n + 1:
			var t := float(i) / n
			var bow := sin(t * PI) * 5.0 + sin(t * TAU * 2.0 + idx) * 1.2
			pts.append(o + dir * (6.0 + t * REACH) + side * (GAP * 0.5 + bow))
		draw_polyline(pts, INK, 1.1, true)
		for j in LEAVES:
			var t := (j + 0.7) / (LEAVES + 0.4)
			var i := int(t * n)
			var p := pts[i]
			var tangent := (pts[mini(i + 1, n)] - pts[maxi(i - 1, 0)]).normalized()
			var flip := 1.0 if (j + idx) % 2 == 0 else -1.0
			var out := (tangent + side * flip * 1.3).normalized()
			_leaf(p, out, lerpf(1.0, 0.6, t), LEAF if j % 2 == 0 else LEAF_DARK)
		_flower(pts[n] + side * 1.5, 2.6)


## An almond leaf from `base` along `dir`, filled and outlined in ink, with a vein.
func _leaf(base: Vector2, dir: Vector2, scale_k: float, fill: Color) -> void:
	var ll := LEAF_LEN * scale_k
	var wid := LEAF_WIDTH * scale_k
	var perp := Vector2(-dir.y, dir.x)
	var pts := PackedVector2Array()
	var n := 8
	for i in n + 1:
		var t := float(i) / n
		pts.append(base + dir * ll * t + perp * sin(t * PI) * wid * 0.5)
	for i in range(n - 1, 0, -1):
		var t := float(i) / n
		pts.append(base + dir * ll * t - perp * sin(t * PI) * wid * 0.5)
	draw_colored_polygon(pts, fill)
	pts.append(pts[0])
	draw_polyline(pts, INK, 0.9, true)
	draw_line(base, base + dir * ll * 0.8, Color(INK, 0.55), 0.7, true)


## A small four-petal flower (the sheets' corner rosettes): red petals, ochre heart.
func _flower(c: Vector2, r: float) -> void:
	for k in 4:
		var a := TAU * k / 4.0 + PI * 0.25
		var p := c + Vector2(cos(a), sin(a)) * r * 0.62
		draw_circle(p, r * 0.5, PETAL, true, -1.0, true)
		draw_circle(p, r * 0.5, INK, false, 0.8, true)
	draw_circle(c, r * 0.28, HEART, true, -1.0, true)
	draw_circle(c, r * 0.28, INK, false, 0.7, true)
