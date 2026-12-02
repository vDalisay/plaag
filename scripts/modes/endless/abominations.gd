extends RefCounted

## Each pair names the capped Perk of two Evolutions. Order breaks simultaneous
## ties. An acquired Abomination belongs to the Round until it ends.
const WEAPONS := ["lash", "mortar", "march", "runner"]
const PAIRS := {
	"rat_wheel": ["lash", "runner", "The Rat Wheel", "The flails knot into two rolling wheels. Every Adult adds weight to their Bites."],
	"caffa": ["mortar", "runner", "Caffa", "Every death loads the sling. Its victims launch the next volley."],
	"danse": ["march", "runner", "Danse Macabre", "The fallen join the line. A dancer's kill births two Pups."],
	"foundry": ["lash", "mortar", "The Bell Foundry", "A swinging bell hurls Shrouds from its lip. Every landing winds it faster."],
	"clock": ["lash", "march", "The Ossuary Clock", "Two hands of bone sweep the street. Every twelfth strike deals sixteenfold Infection. Twelve Shrouds then strike around the dial. Their kills widen the remaining blows."],
	"ship": ["mortar", "march", "The Plague Ship", "A galley sails the streets on a tide of rats, and the Lead Rat has the helm. It rams houses down. Surge is full ahead, and letting go drops the anchor."],
}

## Pure picker/HUD query. The per-ingredient counts are clamped to the recipe.
## Each Abomination row counts completed Evolutions; locked means another won.
static func progress(id: String, catalog: Dictionary, recipes: Dictionary, held: Dictionary, winner := "") -> Dictionary:
	var recipe: PerkDef = recipes.get(id)
	if not recipe:
		return {}
	var paths := []
	for key in PAIRS:
		var pair: Array = PAIRS[key]
		if recipe.id != pair[0] and recipe.id != pair[1]:
			continue
		var first: PerkDef = catalog[pair[0]]
		var second: PerkDef = catalog[pair[1]]
		paths.append({"id": key, "title": pair[2], "text": pair[3], "evolutions": [first.evolution, second.evolution],
			"have": int(first.awake(held)) + int(second.awake(held)), "need": 2, "locked": winner != "" and winner != key})
	return {"id": recipe.id, "title": recipe.evolution, "text": recipe.evolved_text,
		"base": clampi(int(held.get(recipe.id, 0)), 0, recipe.max_stacks), "need": recipe.max_stacks,
		"partner": recipe.partner, "partner_held": int(held.get(recipe.partner, 0)) > 0, "awake": recipe.awake(held), "abominations": paths}
