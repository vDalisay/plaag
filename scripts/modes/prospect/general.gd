extends "res://scripts/game/rat_catcher.gd"

func _on_arrived() -> void:
	super()
	if terrier_scene:
		var second := terrier_scene.instantiate() as Node3D
		second.position = flat(global_position - global_basis.x)
		second.set("wander_bounds", wander_bounds)
		get_parent().add_child(second)
