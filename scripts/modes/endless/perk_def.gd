class_name PerkDef
extends Resource

@export var id := ""
@export var title := ""
@export var text := ""
@export var rare := false
@export var archetype := "General"
@export var cursed := false
## An Evolution belongs to its capped ingredient. Either ingredient can finish it.
@export var partner := ""
@export var evolution := ""
@export var evolved_text := ""
@export var evolved_hook := ""
## Zero keeps a Perk available throughout a long Round.
@export var max_stacks := 1
@export var effects := {}
@export var prerequisite := ""
@export var needs_street_arm := false
@export var custom_hook := ""

func awake(stacks: Dictionary) -> bool:
	return partner != "" and int(stacks.get(id, 0)) >= max_stacks and int(stacks.get(partner, 0)) > 0

func rarity_name() -> String:
	return "Cursed" if cursed else ("Rare" if rare else "Common")
