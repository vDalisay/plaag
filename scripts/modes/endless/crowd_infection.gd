extends InfectionComponent
## The Infection of one of the Crowd. It only ticks while a slow plague burns in
## it, and the same meter serves the next person who comes in.


# Prey also uses this script, with its own Node callback and no Crowd slot.
var batch: CrowdInfectionSim
var slot := -1


func _ready() -> void:
	set_physics_process(false)


# Prey and any explicitly re-enabled guard still run through the Node.
# Count both paths so the before/after totals cover the same population.
func _physics_process(delta: float) -> void:
	var started := Time.get_ticks_usec() if PerfCounters.on else 0
	super(delta)
	if PerfCounters.on:
		PerfCounters.add(&"dot_us", Time.get_ticks_usec() - started)
		PerfCounters.add(&"dot_calls", 1000)
		PerfCounters.add(&"dot_node_calls", 1000)


func suspend() -> void:
	set_physics_process(false)
	if batch:
		batch.suspend(slot)


func resume() -> void:
	if batch:
		batch.schedule(slot, self, slow_rate)
	else:
		set_physics_process(true)


func _step_special(delta: float) -> void:
	# Capped guards and Elites have pending chunks, wards and Cleanse.
	super._physics_process(delta)


func _step_plague(amount: float, after: float) -> void:
	if not _dead:
		_report_gain(amount)
		_set_value(after)


func catch_plague(rate: float, chunk := 1.0, source := &"colony", bearer: InfectionComponent = null) -> void:
	super(rate, chunk, source, bearer)
	if (slow_rate > 0.0 or gain_cap > 0.0) and not _dead:
		resume()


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
	swipe_multiplier = 1.0
	_was_infected = false
	_dead = false
	killed_by = &""
	_pending_source = &"colony"
	suspend()
	if limit > 0.0:
		resume()
