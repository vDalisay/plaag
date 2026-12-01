class_name PerkDef
extends Resource

@export var id := ""
@export var title := ""
@export var text := ""
@export var rare := false
## Zero keeps a Perk available throughout a long Round.
@export var max_stacks := 1
@export var effects := {}
@export var prerequisite := ""
@export var custom_hook := ""
