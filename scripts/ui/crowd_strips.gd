extends RefCounted
## Up to thirty little bars can overlap in one drawing. Reuse the two cut
## edges and submit all four layers in one canvas command, in original order.
const CutBar := preload("res://scripts/ui/cut_bar.gd")
const STRIDE := 28 # two blocks of nine, the strike slot, six fill vertices
var bar: Vector2
var base: PackedVector2Array
var indices := PackedInt32Array()
var points := PackedVector2Array()
var inks := PackedColorArray()
var count := 0
var per_bar: int

func _init(rect: Vector2, rim: float, most: int) -> void:
	bar = rect
	var outline := CutBar.block(Vector2.ZERO, bar.x, bar.y, rim)
	base = Transform2D(0.0, CutBar.LIGHT * maxf(1.0, rim / 1.5)) * outline
	base.append_array(outline)
	base.append_array(PackedVector2Array([Vector2.ZERO, Vector2(bar.x, 0), bar, Vector2(0, bar.y)]))
	var shape := Geometry2D.triangulate_polygon(outline)
	var pattern := shape.duplicate()
	for j in shape:
		pattern.append(j + 9)
	pattern.append_array(PackedInt32Array([18,19,20, 18,20,21, 22,23,24, 22,24,27, 24,25,27, 25,26,27]))
	per_bar = pattern.size()
	for i in most:
		for j in pattern:
			indices.append(i * STRIDE + j)
	inks.resize(most * STRIDE)

func begin() -> void:
	count = 0
	points.clear()

func add(at: Vector2, share: float, alpha: float, struck: bool, ink: Color) -> void:
	if count * STRIDE >= inks.size():
		return
	var o := (at - bar * 0.5).round()
	points.append_array(Transform2D(0.0, o) * base)
	var part := CutBar.fill(o, bar.x, bar.y, clampf(share, 0.0, 1.0))
	if part.size() == 4:
		# Duplicate at the straight end so the same triangles cover a full slot.
		part = PackedVector2Array([part[0], part[1], part[1], part[2], part[2], part[3]])
	points.append_array(part)
	var start := count * STRIDE
	var a := 1.0 if struck else alpha
	var light := Color(CutBar.BONE, a)
	var dark := Color(CutBar.INK, a)
	var flash := Color(ink, a if struck else 0.0)
	var colour := Color(CutBar.BONE if struck else ink, a if share > 0.0001 else 0.0)
	for j in 9:
		inks[start + j] = light
		inks[start + 9 + j] = dark
	for j in 4:
		inks[start + 18 + j] = flash
	for j in 6:
		inks[start + 22 + j] = colour
	count += 1

func flush(ci: CanvasItem) -> void:
	if count > 0:
		RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(),
				indices.slice(0, count * per_bar), points, inks.slice(0, count * STRIDE))
