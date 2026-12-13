class_name PerkDef
extends Resource

@export var id := ""
@export var title := ""
@export var text := ""
## What each level after the first adds, said plainly (shown once the Perk is held).
@export var next := ""
## One short line of flavour, printed apart under what it does.
@export var flavour := ""
enum Tier { COMMON, UNCOMMON, RARE, LEGENDARY }
const TIERS := ["Grey or green", "Blue", "Purple", "Legendary"]
const RINGS := ["Grey", "Green", "Blue", "Purple", "Legendary"]
@export var source := "Colony"
@export_range(0, 4) var ring := 0
@export var parked := false

## Prices and reward pools still use four bands.
var tier: Tier:
	get: return [Tier.COMMON, Tier.COMMON, Tier.UNCOMMON, Tier.RARE, Tier.LEGENDARY][ring]
var rare: bool:
	get: return tier >= Tier.RARE
@export var upgrade_hook := ""
@export var archetype := "General"
@export var cursed := false
## An Evolution belongs to its capped ingredient. Either ingredient can finish it.
@export var partner := ""
@export var evolution := ""
@export var evolved_text := ""
@export var evolved_hook := ""
## Older resources used zero for unlimited levels.
@export var max_stacks := 1:
	set(value): max_stacks = 5 if value == 0 else mini(value, 5)
@export var effects := {}
@export var prerequisite := ""
@export var needs_street_arm := false
@export var custom_hook := ""
## Given only by this foe, never dealt in a hand or drawn at random (round.gd
## shuffled): "forsworn" for the Champion's Sword.
@export var only_from := ""

func awake(stacks: Dictionary) -> bool:
	return partner != "" and int(stacks.get(id, 0)) >= max_stacks and int(stacks.get(partner, 0)) > 0

## The other half of this recipe, seen from the Perk `from`.
func other_half(from: String) -> String:
	return partner if from == id else id

## Every recipe the Perk `perk_id` is half of in a recipe map (round.gd's
## `recipes`): its own Evolution first, then those it finishes for other Perks.
## A Perk can be half of several (Miasma wakes Second Breath, and Black Fog with
## Plague-bearers). A map may also hold one PerkDef for a Perk.
static func recipes_in(recipes: Dictionary, perk_id: String) -> Array:
	var found: Variant = recipes.get(perk_id)
	if found is PerkDef:
		return [found]
	return found if found is Array else []

## The one recipe of `perk_id` to show or chase: one its next stack would wake,
## else one whose other half is held, else its own unfinished one, else its first.
## `woken_first` puts a recipe already awake before all of those.
static func recipe_in(recipes: Dictionary, perk_id: String, stacks := {}, woken_first := false) -> PerkDef:
	var all := recipes_in(recipes, perk_id)
	if all.is_empty():
		return null
	var next := stacks.duplicate()
	next[perk_id] = int(next.get(perk_id, 0)) + 1
	var best: PerkDef = all[0]
	var rank := 4
	for recipe: PerkDef in all:
		var r := 2
		if recipe.awake(stacks):
			r = -1 if woken_first else 4
		elif recipe.awake(next):
			r = 0
		elif int(stacks.get(recipe.other_half(perk_id), 0)) > 0:
			r = 1
		if r < rank:
			rank = r
			best = recipe
	return best

## The first recipe of `perk_id` whose base is one of `bases`, or null.
static func recipe_among(recipes: Dictionary, perk_id: String, bases: Array) -> PerkDef:
	for recipe: PerkDef in recipes_in(recipes, perk_id):
		if recipe.id in bases:
			return recipe
	return null

func ring_name() -> String:
	return RINGS[ring] + " Ring"
