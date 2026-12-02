extends Colony

## Above this many followers, births feed one giant instead of another sim slot.
const FOLLOWER_LIMIT := 384
signal overflow_birth(count: int)
signal corpse_finished(at: Vector3)
signal fourth_pup_born(at: Vector3)

func _spawn_start() -> void:
	var requested := start_adults + start_pups
	var room := maxi(0, FOLLOWER_LIMIT - sim.rat_count())
	start_adults = clampi(start_adults, 0, room)
	start_pups = clampi(start_pups, 0, room - start_adults)
	super()
	if requested > room:
		overflow_birth.emit(requested - room)

func _overflow() -> bool:
	if sim.rat_count() < FOLLOWER_LIMIT:
		return false
	overflow_birth.emit(1)
	return true

func spawn_adult_at(pos: Vector3) -> int:
	return -1 if _overflow() else super(pos)

func spawn_adult(pos: Vector3) -> int:
	return -1 if _overflow() else super(pos)

func spawn_pup(pos: Vector3) -> int:
	if _overflow():
		return -1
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
