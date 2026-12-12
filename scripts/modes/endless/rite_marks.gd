extends Control
## Where the places of a run lie that are not in the picture: at the edge, a cut
## arrow and the place's own board behind it. Two or three, never more than four.

## At 720 lines.
const INSET := Vector2(54, 52)
const APART := 74.0
## Further from the top edge, under Blight's tail.
const TOP := 18.0

var rites: Node3D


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
	var quest = rites.discoveries.quest
	if quest and quest.area == "town" and quest.state == "active":
		# The yard ring stays on the stone. Its two lintels must still be
		# readable when rats and bursts stand between the camera and barn.
		for i in quest.points.size():
			if quest.work[i] < 1.0 and not cam.is_position_behind(quest.points[i]):
				_lintel(local * cam.unproject_position(quest.points[i]), quest.work[i], u)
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
		# Keep letter counters open against both pale streets and dark roof hatching.
		var width := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var room := maxf(size.x * 0.6, size.x - 510.0 * u)
		if width > room:
			px = maxi(13, floori(px * room / width))
			width = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var half := width * 0.5 + 13.0 * u
		draw_set_transform(Vector2(size.x * 0.5, quest_y))
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half - 6*u, -26*u), Vector2(-half*0.56, -25*u), Vector2(half*0.18, -27*u),
			Vector2(half + 6*u, -25*u), Vector2(half, -15*u), Vector2(half + 9*u, -19*u),
			Vector2(half - 2*u, -6*u), Vector2(half + 3*u, 7*u), Vector2(half*0.22, 6*u),
			Vector2(-half*0.37, 8*u), Vector2(-half - 8*u, 6*u), Vector2(-half, -7*u),
			Vector2(-half - 9*u, -4*u), Vector2(-half + 2*u, -14*u)
		]), Woodcut.INK_COLOR)
		draw_string(font, Vector2(-width * 0.5, 0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Woodcut.BONE_COLOR)
		draw_set_transform(Vector2.ZERO)
	var beat := floorf(Run.now_ms() * 0.012)
	for mark: Dictionary in rites.beyond():
		if taken.size() >= 4:
			break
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
		Rect2(size.x - 164.0, 0.0, 164.0, 59.0),  # Blight and the candle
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


## A pair of broken jambs. Each cleat splits away as the door gives.
func _lintel(at: Vector2, progress: float, u: float) -> void:
	draw_set_transform(at.round(), 0.0, Vector2.ONE * u)
	draw_colored_polygon(PackedVector2Array([Vector2(-16, 2), Vector2(-16, -14), Vector2(-1, -22),
			Vector2(15, -15), Vector2(16, 1), Vector2(4, 0), Vector2(0, 5), Vector2(-4, 1)]), Woodcut.INK_COLOR)
	for face in [-1, 1]:
		var edge := PackedVector2Array([Vector2(12, -1), Vector2(12, -12), Vector2(5, -17)])
		for j in edge.size():
			edge[j].x *= face
		draw_polyline(edge, Woodcut.INK_COLOR, 6.0)
		draw_polyline(edge, Woodcut.BONE_COLOR, 3.0)
	for i in 3:
		if progress * 3.0 >= i + 1:
			continue
		var y := -10.0 + 4.0 * i
		draw_line(Vector2(-7, y), Vector2(7, y - 1), Woodcut.INK_COLOR, 4)
		draw_line(Vector2(-6, y), Vector2(6, y - 1), Woodcut.BONE_COLOR, 2.0)
	draw_set_transform(Vector2.ZERO)
