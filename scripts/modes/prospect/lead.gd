extends LeadRat

func _physics_process(delta: float) -> void:
	super(delta)
	if get_parent().auto_active and not is_hidden and not is_dead:
		surging = true
