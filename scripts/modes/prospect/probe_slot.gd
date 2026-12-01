extends Node

var slot := ""

func _ready() -> void:
	start.call_deferred()

func start() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.has("--bot") or not args.has("--prospect-balance"):
		push_error("The Prospect balance probe needs --bot and --prospect-balance.")
		get_tree().quit(2)
		return
	reparent(get_tree().root)
	Run.select_mode("prospect")
	slot = "user://prospect_balance_%d.cfg" % OS.get_process_id()
	Run.save_path = slot
	Run.reset()
	get_tree().change_scene_to_file(Run.config.round_scene)

func _exit_tree() -> void:
	if not slot.is_empty() and FileAccess.file_exists(slot):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
