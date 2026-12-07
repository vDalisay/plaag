extends Control
## Where the places of a run lie that are not in the picture: at the edge, a cut
## arrow and the place's own board behind it. Two or three, never more than four.

## At 720 lines.
const INSET := Vector2(54, 52)
const APART := 74.0
## Further from the top edge, under Blight's tail.
const TOP := 18.0

var rites: Node3D
var offering_heads := {}  # Leading live Adult on each side of the slab, at this drawing.


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _draw() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or rites == null or rites.scene.director.has_ended():
		return
	var local := get_global_transform_with_canvas().affine_inverse()
	var taken: Array[Vector2] = []
	var u := size.y / 720.0
	for side: float in offering_heads:
		var foot := local * cam.unproject_position(offering_heads[side])
		var scale_ := 0.56 * u
		var box := Woodcut.size("offering") * scale_
		var at := foot + Vector2(-box.x if side < 0.0 else 0.0, -box.y - 7.0 * u)
		Woodcut.draw(self, "offering", at, scale_)
	var words: String = rites.quest_line()
	if words != "":
		var font := UiKit.display_font()
		var px := maxi(13, roundi(23.0 * u))
		var quest_y := 110.0 * u  # under the health mark, and a boss's bar and its Ward line
		var hud_marks := _hud_marks()
		if hud_marks != null and hud_marks.has_method("boss_bar_bounds"):
			var boss_box: Rect2 = hud_marks.call("boss_bar_bounds") as Rect2
			if boss_box.has_area():
				quest_y = maxf(quest_y, boss_box.end.y + 24.0 * u)
		var at := Vector2(0, quest_y)
		draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, maxi(6, roundi(9.0 * u)), Woodcut.BONE_COLOR)
		draw_string(font, at, words, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, Woodcut.INK_COLOR)
	var beat := floorf(Time.get_ticks_msec() * 0.012)
	for mark: Dictionary in rites.beyond():
		var p := local * cam.unproject_position(mark.at)
		var board: MeshInstance3D = mark.board
		if board.visible:
			var extent := (board.global_basis.x + board.global_basis.y) * 0.45
			var corner := local * cam.unproject_position(board.global_position + extent)
			p = local * cam.unproject_position(board.global_position)
			var radius := (corner - p).abs()
			if Rect2(p - radius, radius * 2.0).intersects(Rect2(Vector2.ZERO, size)):
				continue
		elif Rect2(Vector2.ZERO, size).has_point(p):
			continue
		var middle := size * 0.5
		var dir := (p - middle).normalized()
		var half := middle - INSET * u - Vector2(0.0, TOP * u if dir.y < 0.0 else 0.0)
		var tip := middle + dir * minf(half.x / maxf(0.001, absf(dir.x)), half.y / maxf(0.001, absf(dir.y)))
		tip = _clear(tip, taken, u)
		if not tip.is_finite():
			continue
		taken.append(tip)
		var metres: float = mark.metres
		var tall := (68.0 if metres < 45.0 else 58.0 if metres < 80.0 else 50.0) * u
		var hop := 4.0 * u if mark.get("stirs", false) and not UiKit.reduce_motion() and int(beat) % 6 < 3 else 0.0
		var box := Vector2(tall * 120.0 / 136.0, tall)
		var at := tip - dir * (tall * 0.30) + dir * hop
		draw_set_transform(at + dir * (tall * 0.5 + 10.0 * u), dir.angle())
		Woodcut.draw(self, "arrow", Vector2(-13, -11) * 0.95 * u, 0.95 * u)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(mark.texture, Rect2(at - box * 0.5, box), false)


func _hud_marks() -> Control:
	if rites == null or rites.scene == null:
		return null
	var hud: Node = rites.scene.get_node_or_null("HUD")
	return hud.get("_marks") as Control if hud != null else null


## Beside the marks in the corners, and under what stands at the top.
func _clear(tip: Vector2, taken: Array[Vector2], u: float) -> Vector2:
	var rim := Rect2(INSET * u + Vector2(0.0, TOP * u), size - 2.0 * INSET * u - Vector2(0.0, TOP * u))
	var height := size.y
	var top_zone := Rect2(size.x * 0.5 - height * 0.22, 0, height * 0.44, height * 0.12)
	var hud_marks := _hud_marks()
	if hud_marks != null and hud_marks.has_method("boss_bar_bounds"):
		var boss_box: Rect2 = hud_marks.call("boss_bar_bounds") as Rect2
		if boss_box.has_area():
			top_zone = top_zone.merge(Rect2(boss_box.position.x, 0.0, boss_box.size.x, boss_box.end.y))
	var zones := [
		Rect2(0, 0, 0.39 * height, 0.44 * height),  # the health mark, the Colony's count, Rage and the bell under them
		Rect2(size.x - height * 0.29, height * 0.77, height * 0.29, height * 0.23),  # the Death Toll
		top_zone,
	]
	if not zones.any(func(r: Rect2): return r.grow(34.0 * u).has_point(tip)) and not taken.any(func(other: Vector2): return tip.distance_to(other) < APART * u):
		return tip
	var best := Vector2.INF
	var least := INF
	# Try the original bearing first, then the closest free space on any edge.
	for edge in 4:
		var horizontal := edge < 2
		for i in range(-8, 9):
			var at := tip + (Vector2.RIGHT if horizontal else Vector2.DOWN) * i * (APART * 0.5 * u)
			at = at.clamp(rim.position, rim.end)
			if horizontal:
				at.y = rim.position.y if edge == 0 else rim.end.y
			else:
				at.x = rim.position.x if edge == 2 else rim.end.x
			var distance := tip.distance_squared_to(at)
			if distance >= least or zones.any(func(r: Rect2): return r.grow(34.0 * u).has_point(at)):
				continue
			if taken.any(func(other: Vector2): return at.distance_to(other) < APART * u):
				continue
			if distance < 0.01:
				return at
			least = distance
			best = at
	return best
