extends UpgradeNodeDef

@export var branch: String
@export var task_key: String
@export var threshold: int
@export var task_text: String
@export var capstone: bool

func task_met() -> bool:
	return int(Run.mode_progress.get(task_key, 0)) >= threshold
