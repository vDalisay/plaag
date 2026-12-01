extends "res://scripts/game/plague_doctor.gd"

func _finish_flask() -> void:
	_flask_left = 0.0
	_flask_cd = flask_cooldown
	_free_telegraph()
	var patch := WeaponComponent.FirePatch.new()
	patch.name = "AlchemyFire"
	patch.setup(_props, flask_radius, flask_burn_time, 0.15)
	patch.position = _flask_at
	get_parent().add_child(patch)
	Vfx.play(get_tree(), &"torch_impact", _flask_at, Vector3.ZERO, flask_radius)
