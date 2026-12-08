## The Run's clock (Run.now_ms(), Run.task_done(), Run.group_done()) for scripts that
## cannot name the `Run` autoload: those the quick suite (tests/run_checks.gd) compiles
## before the autoloads are added. Preload it by path:
##     const RunClock := preload("res://scripts/game/run_clock.gd")
## Outside a tree, or with no Run, it is the wall clock and the worker's own word.
extends RefCounted

static var _run: Node


static func now_ms() -> int:
	var run := _the_run()
	return int(run.call(&"now_ms")) if run != null else Time.get_ticks_msec()


static func task_done(task: int) -> bool:
	var run := _the_run()
	return bool(run.call(&"task_done", task)) if run != null else WorkerThreadPool.is_task_completed(task)


static func _the_run() -> Node:
	if is_instance_valid(_run):
		return _run
	var tree := Engine.get_main_loop() as SceneTree
	_run = tree.root.get_node_or_null(^"Run") if tree != null else null
	return _run
