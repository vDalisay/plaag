extends Colony

signal corpse_finished(at: Vector3)
signal fourth_pup_born(at: Vector3)

func spawn_pup(pos: Vector3) -> int:
	var id := super(pos)
	if id >= 0 and births % 4 == 0:
		fourth_pup_born.emit(pos)
	return id

# Avoid the shared 3D slerp's degenerate axis on nearly parallel street turns.
func _physics_process(delta: float) -> void:
	if is_instance_valid(lead):
		var velocity: Vector3 = lead.velocity
		velocity.y = 0
		if velocity.length_squared() > 0.36 and absf(heading.dot(velocity.normalized())) > 0.9999:
			heading = velocity.normalized()
	super(delta)

func on_corpse_consumed(pos: Vector3) -> void:
	super(pos)
	corpse_finished.emit(pos)
