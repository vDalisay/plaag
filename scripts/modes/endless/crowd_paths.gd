extends RefCounted
## How far every bit of street round the Lead Rat is from it by foot. The Crowd
## comes along the streets with it, and runs away along them too. Filled on a
## worker thread about twice a second.

const REACH := 46               # cells (metres) each side of the Lead Rat
const SIDE := REACH * 2 + 1
const PAUSE := 0.4
const NEAR := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

var _steps := PackedInt32Array()
var _at := Vector2i.ZERO
var _next := PackedInt32Array()
var _next_at := Vector2i.ZERO
var _task := -1
var _left := 0.0


func refresh(nav: NavField, lead: Vector3, delta: float) -> void:
	_left -= delta
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_steps = _next
		_at = _next_at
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
	var steps := PackedInt32Array()
	steps.resize(SIDE * SIDE)
	steps.fill(-1)
	# Walls are -2 from the start, so the flood itself only looks at one array.
	for z in SIDE:
		var gz := corner.y + z - origin.y
		for x in SIDE:
			var gx := corner.x + x - origin.x
			if gx < 0 or gz < 0 or gx >= size.x or gz >= size.y or solid[gz * size.x + gx] != 0:
				steps[z * SIDE + x] = -2
	var queue := PackedInt32Array()
	queue.resize(SIDE * SIDE)
	var tail := 0
	var start := REACH * SIDE + REACH
	for dz in range(-2, 3):
		for dx in range(-2, 3):
			var i := start + dz * SIDE + dx
			if steps[i] == -1 and (dx == 0 and dz == 0 or steps[start] == -2):
				steps[i] = 0
				queue[tail] = i
				tail += 1
	var head := 0
	while head < tail:
		var i := queue[head]
		head += 1
		var d := steps[i] + 1
		var x := i % SIDE
		if x > 0 and steps[i - 1] == -1:
			steps[i - 1] = d
			queue[tail] = i - 1
			tail += 1
		if x < SIDE - 1 and steps[i + 1] == -1:
			steps[i + 1] = d
			queue[tail] = i + 1
			tail += 1
		if i >= SIDE and steps[i - SIDE] == -1:
			steps[i - SIDE] = d
			queue[tail] = i - SIDE
			tail += 1
		if i < SIDE * (SIDE - 1) and steps[i + SIDE] == -1:
			steps[i + SIDE] = d
			queue[tail] = i + SIDE
			tail += 1
	_next = steps


## Metres by foot to the Lead Rat; negative in a wall or where nobody can come from.
func steps_at(p: Vector3) -> int:
	if _steps.is_empty():
		return -1
	var x := floori(p.x) - _at.x
	var z := floori(p.z) - _at.y
	return -1 if x < 0 or z < 0 or x >= SIDE or z >= SIDE else _steps[z * SIDE + x]


## One step along the streets to the Lead Rat, or zero where there is no way.
func toward(p: Vector3) -> Vector3:
	if _steps.is_empty():
		return Vector3.ZERO
	var x := floori(p.x) - _at.x
	var z := floori(p.z) - _at.y
	if x < 1 or z < 1 or x >= SIDE - 1 or z >= SIDE - 1:
		return Vector3.ZERO
	var best := _steps[z * SIDE + x]
	if best < 0:
		best = 1 << 20
	var dir := Vector2i.ZERO
	for n: Vector2i in NEAR:
		var d := _steps[(z + n.y) * SIDE + x + n.x]
		if d < 0 or d >= best:
			continue
		# Never across the corner of a house.
		if n.x != 0 and n.y != 0 and (_steps[z * SIDE + x + n.x] < 0 or _steps[(z + n.y) * SIDE + x]  < 0):
			continue
		best = d
		dir = n
	if dir == Vector2i.ZERO:
		return Vector3.ZERO
	var goal := Vector3(_at.x + x + dir.x + 0.5, 0, _at.y + z + dir.y + 0.5)
	return Vector3(goal.x - p.x, 0, goal.z - p.z).normalized()
