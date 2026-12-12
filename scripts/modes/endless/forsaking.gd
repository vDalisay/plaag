extends RefCounted
## Taking a held Perk back, for a Rat Altar. Only what `effects.apply` can undo by
## its own arithmetic may be given up; whatever arrived at once (Pups, Adults)
## stays, and weapons, Evolutions' halves and curses cannot be handed back.

const Abominations := preload("res://scripts/modes/endless/abominations.gd")
## Keys that change the Colony or the street for good.
const FIXED := ["glass", "fragile", "miasma_unlocked", "feed_on_touch", "colony_feed", "pup_shelter", "contagion", "fleas",
	"flea_radius", "flea_chance", "piper", "pup_maturity", "choice", "deep", "knot", "king"]
const ONCE := ["pups_now", "adults_now"]


static func givable(scene: Node) -> Array:
	var out := []
	for id: String in scene.stacks:
		var perk: PerkDef = scene.perks.get(id)
		if perk == null or perk.cursed or perk.custom_hook != "" or id in Abominations.WEAPONS or perk.archetype == "Glutton":
			continue
		if PerkDef.recipes_in(scene.recipes, id).any(func(recipe: PerkDef) -> bool: return scene.evolved.has(recipe.id)):
			continue
		if int(scene.stacks[id]) == 1 and scene.stacks.keys().any(func(other: String) -> bool: return scene.perks[other].prerequisite == id):
			continue
		if perk.effects.keys().any(func(key: String) -> bool: return key in FIXED):
			continue
		out.append(perk)
	return out


static func give_up(scene: Node, id: String) -> void:
	var perk: PerkDef = scene.perks[id]
	var index: int = scene.perk_order.rfind(id)
	if index >= 0:
		scene.perk_order.remove_at(index)
	var left := int(scene.stacks[id]) - 1
	if left > 0:
		scene.stacks[id] = left
	else:
		scene.stacks.erase(id)
	var back := {}
	for key: String in perk.effects:
		var n := float(perk.effects[key])
		match key:
			"pups_now", "adults_now":
				continue
			"lead_health":
				if not scene.effects.amount("glass"):
					scene._rat.health = maxf(1.0 + n, scene._rat.health)
				back[key] = -n
			"rat_health", "pup_health":
				_soften(scene._colony, key, n)
				scene.effects.totals[key] = scene.effects.amount(key) - n
			_:
				back[key] = -n
	scene.effects.apply(back)


## Nobody dies of it: the living keep a point at least.
static func _soften(colony: Node, key: String, n: float) -> void:
	colony.set(key, float(colony.get(key)) - n)
	var sim: ColonySim = colony.sim
	for id in sim.rat_ids():
		if sim.rat_is_pup(id) == (key == "pup_health"):
			sim.set_rat_hp(id, maxf(1.0, sim.rat_hp(id) - n))