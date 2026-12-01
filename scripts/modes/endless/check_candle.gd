extends "res://tests/modes/probe.gd"

func start() -> void:
	reparent(get_tree().root)
	scratch_slot = "res://docs/work/modes/endless/candle_%d.cfg" % OS.get_process_id()
	Run.save_path = scratch_slot
	Run.reset()
	get_tree().change_scene_to_file(Run.config.round_scene)
