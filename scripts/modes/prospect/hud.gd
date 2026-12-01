extends "res://scripts/ui/hud.gd"

func _show_title_card() -> void:
	_card_box.get_child(0).text = get_parent().round_title
	_card_box.get_child(1).hide()
	_card_box.get_child(2).hide()
	_card.show()
	var fade := create_tween()
	fade.tween_interval(0.35)
	fade.tween_property(_card, "modulate:a", 0.0, 0.55)
	fade.tween_callback(_card.hide)

func _district_text(key: String, fallback: String) -> String:
	if key == "exterminator_title":
		return get_parent().zone.exterminator_title
	return super(key, fallback)
