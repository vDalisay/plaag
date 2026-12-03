extends PlagueDoctor

func _think(delta: float) -> void:
	# Cast across a street before the front of a large Colony reaches the Doctor.
	# The landing ring stays fixed throughout the wind-up and can be sidestepped.
	var idle := maxf(_incense_left, _ritual_left) <= 0.0 and maxf(_lunge_left, _lunge_dash) <= 0.0
	if idle and _flask_left <= 0.0 and _flask_cd <= 0.0:
		var lead := lead_rat()
		if lead and flat_dist(global_position, lead.global_position) <= 42.0:
			begin_flask(lead.global_position)
	super(delta)

func begin_flask(at: Vector3) -> void:
	var lead := lead_rat() as CharacterBody3D
	if lead:
		at += lead.velocity * (flask_windup + 0.18)
	super(at)

func _finish_flask() -> void:
	_flask_left = 0.0
	_flask_cd = flask_cooldown
	_free_telegraph()
	var fire := WeaponComponent.FirePatch.new()
	fire.setup(_props, flask_radius, flask_burn_time, 0.15)
	fire.name = "AlchemyFire"
	fire.position = _flask_at
	get_parent().add_child(fire)
	# Its ring, flames and warning mark say it: a solid plate of red hides the street.
	(fire.get_child(0) as Node3D).hide()
	var colony := get_tree().get_first_node_in_group("colony") as Colony
	if colony:
		colony.hit_rats_in_circle(_flask_at, flask_radius, false, 2.0)
	Vfx.play(get_tree(), &"torch_impact", _flask_at, Vector3.ZERO, flask_radius)
