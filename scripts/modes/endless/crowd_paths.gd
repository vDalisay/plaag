extends RefCounted
## How far every bit of street round the Lead Rat is from it by foot. The Crowd
## comes along the streets with it, and runs away along them too. Filled on a
## worker thread about twice a second.

const REACH := 46               # cells (metres) each side of the Lead Rat
const SIDE := REACH * 2 + 1
const PAUSE := 0.4

var walk: StreetWalk
var _next := PackedInt32Array()
var _next_at := Vector2i.ZERO
var _task := -1
var _left := 0.0


func refresh(nav: NavField, lead: Vector3, delta: float) -> void:
	_left -= delta
	if _task >= 0:
		# A pinned check takes the fill on the next refresh, whatever the machine's speed.
		if not Run.pinned and not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		walk.set_paths(_next, _next_at, SIDE)
	if _left > 0.0 or nav.f_cols <= 0:
		return
	_left = PAUSE
	var corner := Vector2i(floori(lead.x) - REACH, floori(lead.z) - REACH)
	_next_at = corner
	_task = WorkerThreadPool.add_task(_fill.bind(nav._f_solid, Vector2i(nav.bounds.position.floor()), Vector2i(nav.f_cols, nav.f_rows), corner))


func finish() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _fill(solid: PackedByteArray, origin: Vector2i, size: Vector2i, corner: Vector2i) -> void:
	_next = StreetWalk.street_distances(solid, origin, size, corner, REACH)


## Metres by foot to the Lead Rat; negative in a wall or where nobody can come from.
func steps_at(p: Vector3) -> int:
	return walk.steps_at(p)


func toward(p: Vector3) -> Vector3:
	return walk.toward(p)
