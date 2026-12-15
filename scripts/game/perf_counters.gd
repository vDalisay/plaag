class_name PerfCounters
extends RefCounted
## Development counters for the fixed lap benchmark (tests/rites_flow.gd).
## Any system may add microseconds or a count under a name; the benchmark takes
## them once a drawn frame, prints their means and the worst frames' split.
## Off outside a measured lap, where add() returns at once.
##
##     var t := Time.get_ticks_usec()
##     ...
##     PerfCounters.add(&"nav_join", Time.get_ticks_usec() - t)

static var on := false
# A pinned NavField join can report from a worker at the same time as
# main-thread callbacks or the end-of-frame dictionary swap.
static var _lock := Mutex.new()
static var _frame := {}


static func add(key: StringName, value: int) -> void:
	if on:
		_lock.lock()
		_frame[key] = _frame.get(key, 0) + value
		_lock.unlock()


## This frame's counters, and a fresh set for the next.
static func take() -> Dictionary:
	_lock.lock()
	var out := _frame
	_frame = {}
	_lock.unlock()
	return out
