extends Control

var fill := 0.0
var level := 0
var metres := 0
var direction := Vector2.RIGHT
var has_target := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _draw() -> void:
	var width := size.x - 32
	draw_rect(Rect2(16, size.y - 9, width, 5), UiKit.PARCHMENT_DARK)
	draw_rect(Rect2(16, size.y - 9, width * fill, 5), UiKit.RED_DARK)
	draw_string_outline(UiKit.body_font(), Vector2(18, size.y - 13), "Blight %d" % level, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 3, UiKit.PARCHMENT)
	draw_string(UiKit.body_font(), Vector2(18, size.y - 13), "Blight %d" % level, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiKit.INK)
	if has_target and direction.length_squared() > 0.001:
		var half := size * 0.5 - Vector2(76, 74)
		var anchor := size * 0.5 + direction * minf(half.x / maxf(0.001, absf(direction.x)), half.y / maxf(0.001, absf(direction.y)))
		if anchor.y < 120 and absf(anchor.x - size.x * 0.5) < 330:
			anchor.y = 125
		var side := direction.orthogonal() * 6
		draw_colored_polygon(PackedVector2Array([anchor + direction * 11, anchor - direction * 7 + side, anchor - direction * 7 - side]), UiKit.INK)
		var label := "%d m" % metres
		draw_string_outline(UiKit.body_font(), anchor + Vector2(-34, 25), label, HORIZONTAL_ALIGNMENT_CENTER, 68, 17, 4, UiKit.PARCHMENT)
		draw_string(UiKit.body_font(), anchor + Vector2(-34, 25), label, HORIZONTAL_ALIGNMENT_CENTER, 68, 17, UiKit.INK)
