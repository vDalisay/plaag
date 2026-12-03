extends Control
## Where the places of a run lie that are not in the picture: at the edge, a cut
## arrow and the place's own board behind it. Two or three, never more than four.

## At 720 lines.
const INSET := Vector2(54, 52)
const APART := 74.0

var rites: Node3D


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or rites == null or rites.scene.director.has_ended():
		return
	var taken: Array[Vector2] = []
	var u := size.y / 720.0
	var beat := floorf(Time.get_ticks_msec() * 0.012)
	for mark: Dictionary in rites.beyond():
		var p := cam.unproject_position(mark.at)
		var inner := Rect2(Vector2.ZERO, size).grow(-20.0 * u)
		if inner.has_point(p):
			continue
		var middle := size * 0.5
		var dir := (p - middle).normalized()
		var half := middle - INSET * u
		var tip := middle + dir * minf(half.x / maxf(0.001, absf(dir.x)), half.y / maxf(0.001, absf(dir.y)))
		tip = _clear(tip)
		for other in taken:
			if tip.distance_to(other) < APART * u:
				var along := Vector2.RIGHT if absf(tip.y - middle.y) > half.y - 4.0 else Vector2.DOWN
				tip = other + along * APART * u * (1.0 if (tip - other).dot(along) >= 0.0 else -1.0)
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


## Beside the counts in the corners, and under what stands at the top.
func _clear(tip: Vector2) -> Vector2:
	var u := size.y
	for zone: Rect2 in [Rect2(0, 0, 0.24 * u, 0.34 * u), Rect2(0, u - 0.24 * u, 0.32 * u, 0.24 * u), Rect2(size.x - 0.30 * u, u - 0.28 * u, 0.30 * u, 0.28 * u), Rect2(size.x * 0.5 - 0.22 * u, 0, 0.44 * u, 0.12 * u)]:
		if not zone.has_point(tip):
			continue
		if zone.position.x > size.x * 0.2 and zone.position.x < size.x * 0.6:
			tip.y = zone.end.y
		elif tip.y < 0.12 * u or tip.y > 0.88 * u:
			tip.x = zone.end.x if zone.position.x <= 0.0 else zone.position.x
		else:
			tip.y = zone.end.y if zone.position.y <= 0.0 else zone.position.y
	return tip