## Reproducible Phase 0 smoke, walking and frame-time measurements.
## Launch probe.tscn with --god and --bot, --walk or --perf; it plays the one game.
extends Node

var elapsed := 0.0
var previous_usec := 0
var frames := PackedFloat64Array()
var rounds := 0
var distance := 0.0
var previous_position := Vector3.INF
var walking := false
var warmup := 1.0
var duration := 120.0
var slow_frames := 0
var scratch_slot := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	walking = args.has("--walk")
	duration = 300.0 if walking else (8.0 if args.has("--perf") else 120.0)
	start.call_deferred()


func start() -> void:
	reparent(get_tree().root)
	scratch_slot = "user://phase0_probe_%d.cfg" % OS.get_process_id()
	Run.save_path = scratch_slot
	Run.reset()
	if DisplayServer.get_name() != "headless":
		# Windowed at 1080p, never exclusive fullscreen: the desktop stays usable.
		var window := get_window()
		window.mode = Window.MODE_WINDOWED
		window.size = Vector2i(1920, 1080)
		window.move_to_center()
	get_tree().change_scene_to_file(Run.config.round_scene)


func _exit_tree() -> void:
	if not scratch_slot.is_empty() and FileAccess.file_exists(scratch_slot):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch_slot))


func _process(delta: float) -> void:
	var director := get_tree().get_first_node_in_group("round_director") as RoundDirector
	if director == null:
		previous_usec = 0
		return
	if director.has_ended():
		rounds += 1
		print("probe results ", director.end_reason, " ", director.elapsed)
		Run.finish_round(director.result)
		get_tree().paused = false
		get_tree().change_scene_to_file(Run.config.round_scene)
		previous_position = Vector3.INF
		previous_usec = 0
		return
	if walking and warmup > 0.0:
		warmup -= delta
		return
	elapsed += delta
	var now := Time.get_ticks_usec()
	if previous_usec and (walking or elapsed > 1.0):
		var ms := (now - previous_usec) / 1000.0
		frames.append(ms)
		if ms > 33.0:
			slow_frames += 1
			if walking:
				print("long frame %.3f ms at %.2f s, x=%.1f" % [ms, elapsed, previous_position.x])
	previous_usec = now
	var rat := get_tree().get_first_node_in_group("lead_rat")
	if walking:
		Input.action_press("move_right")
		if previous_position.is_finite():
			distance += rat.position.distance_to(previous_position)
		previous_position = rat.position
	if elapsed < duration:
		return
	var sum := 0.0
	for ms in frames:
		sum += ms
	frames.sort()
	print("average_fps=", frames.size() * 1000.0 / sum)
	print("slow_frames=", slow_frames)
	print("probe elapsed=%.2f rounds=%d distance=%.1f median_ms=%.3f max_ms=%.3f resolution=%s" % [
		elapsed, rounds, distance, frames[frames.size()/2], frames[-1], get_window().size])
	if walking:
		rat.god_mode = false
		rat.hit(1000)
		print("walk result=", director.end_reason)
	get_tree().quit()
