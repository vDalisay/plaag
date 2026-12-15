extends RefCounted
## Shared by the street's background printers on the main thread. A draw
## already needed on screen always takes the synchronous first-use path.
const RunClock := preload("res://scripts/game/run_clock.gd")
static var _frame := -1
static var _physics := -1
static var _idle := false
static var _start := -1
static var _left := 0


static func available() -> bool:
	if Engine.is_in_physics_frame():
		return false
	var frame := Engine.get_process_frames()
	if frame != _frame:
		_frame = frame
		var physics := Engine.get_physics_frames()
		_idle = physics == _physics
		_physics = physics
		_start = -1
		_left = 4
	if not _idle or _left == 0:
		return false
	# Stop starting uploads after one millisecond. Pinned checks use the
	# frame clock, so the count also bounds work when time stands still.
	var now := RunClock.now_ms()
	if _start < 0:
		_start = now
	if now != _start:
		return false
	_left -= 1
	PerfCounters.add(&"print_slot_count", 1)
	return true
