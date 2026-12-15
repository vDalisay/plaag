extends InfectionComponent
## The Infection of one of the Crowd. It only ticks while a slow plague burns in
## it, and the same meter serves the next person who comes in.


func _ready() -> void:
	set_physics_process(false)


func catch_plague(rate: float, chunk := 1.0, source := &"colony", bearer: InfectionComponent = null) -> void:
	super(rate, chunk, source, bearer)
	if (slow_rate > 0.0 or gain_cap > 0.0) and not _dead:
		set_physics_process(true)


func renew(gain: float, limit := 0.0) -> void:
	life_id = _new_life()
	struck_until = 0
	flash_from = -100000
	gain_cap = limit
	gain_half = limit
	_pending = 0.0
	_raw = 0.0
	value = 0.0
	slow_rate = 0.0
	gain_multiplier = gain
	_was_infected = false
	_dead = false
	killed_by = &""
	_pending_source = &"colony"
	set_physics_process(limit > 0.0)
