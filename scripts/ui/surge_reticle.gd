extends Node
## The pointer in play (docs/adr/0012): the bone arrow that stands everywhere
## (bone_arrow.gd, the owner's ask of 2026-12-16, in place of the claw cuts that
## stood here) prints its head in our red while Surge is held, on the spot the
## Adults are sent to. Paused (the picker, the menus) or off the world it is the
## plain arrow. A child of a player's Lead Rat; nothing in a headless run or for
## the bot.

const BoneArrow := preload("res://scripts/ui/bone_arrow.gd")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	BoneArrow.hold(false)


func _process(_delta: float) -> void:
	BoneArrow.hold(not get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and Input.is_action_pressed("surge"))
