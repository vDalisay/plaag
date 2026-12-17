extends RefCounted
## Rings, oaths and prerequisites all read the same inventory, including the
## prospective inventory used by a Chest or a Rat Altar.
const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")
const Abominations := preload("res://scripts/modes/endless/abominations.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const SIGNATURES := {
	"Rat Wheel": "lash", "Great Crow": "crow_call", "Great Bubo": "pox",
	"Maw King": "pounce", "Living Tide": "press", "Drowned God": "deep",
	"Black Mother": "march", "Rat King": "crown",
	"Bone Wyrm": "wyrm", "Pale Rider": "rider",
}
const FORK := "upgrade_crow_call"
const WRATH := [0.0, 0.05, 0.10, 0.15, 0.25]

var game: Node
var upgrades := {}
var count := {}
var rings := {}
## The inventory still opens Rings while one Patron's effects sleep.
var sleeping := ""
const HATCH := 500
var egg_kills := 0
var hatched: bool:
	get: return egg_kills == HATCH


## One inventory slot throughout. Only the Round's own copy changes.
func egg(count := 0) -> void:
	egg_kills = count
	var card: PerkDef = game.perks.wyrm
	card.set_meta("emblem", "wyrm" if hatched else "wyrm_egg")
	if hatched:
		card.title = "The Bone Wyrm"
		card.text = "The Wyrm crawls beside you and breathes hellfire 6 m every 4 s."
		card.next = "+1 m reach, and it breathes 0.4 s sooner."
		card.flavour = "Bones remember fire."
		card.max_stacks = 5
		card.effects = {"wyrm": 1}
	else:
		var original := preload("res://data/endless/perks/wyrm.tres")
		card.title = original.title + (" · %d/500" % count if game.stacks.has("wyrm") or count else "")
		card.text = original.text
		card.next = original.next
		card.flavour = original.flavour
		card.max_stacks = 1
		card.effects = {}
	if game.get("death_queue") != null:
		game.death_queue.set_wyrm_egg_active(not hatched and active("wyrm"))


func colony_kill() -> void:
	if hatched or not active("wyrm"):
		return
	egg_kills += 1
	if hatched:
		egg(HATCH)
		game.effects.apply(game.perks.wyrm.effects)
		game.effects.arms.resume("wyrm")
		game.effects.arms.wyrm.hatch()
		game.get_node("HUD").toast("The Bone Wyrm hatches")
	else:
		game.perks.wyrm.title = "The Wyrm's Egg · %d/500" % egg_kills
	if game.get("death_queue") != null:
		game.death_queue.set_wyrm_egg_active(not hatched and active("wyrm"))


static func mark(source: String) -> String:
	return SIGNATURES.get(source, "")


func setup(round_node: Node) -> void:
	game = round_node
	game.perks.wyrm = game.perks.wyrm.duplicate()
	for p: PerkDef in game.perks.values():
		if p.parked or p.ring == 0:
			continue
		rings.get_or_add(p.source, {}).get_or_add(p.ring, []).append(p)
		if p.upgrade_hook != "":
			p.set_meta("existing_emblem", p.prerequisite)
		elif p.ring == 4 and p.id not in ["manifest_wyrm", "manifest_rider"]:
			p.set_meta("existing_emblem", mark(p.source))
		elif p.id == "giants_table":
			p.set_meta("existing_emblem", "sewer_brutes")


func owns_signature(form: String) -> bool:
	var family: Variant = Abominations.OFFERED.find_key(form)
	return family != null and active(mark(family))


func active(id: String) -> bool:
	return game.stacks.has(id) and game.perks[id].source != sleeping and (game.perks[id].upgrade_hook == "" or upgrades.has(id))


## Suspend the contributions to effects.amount(), including the derived stats
## applied to the Lead Rat and native Colony. Never replay a litter on waking.
func sleep(patron: String) -> void:
	game.rites.movement.cancel_press()
	sleeping = patron
	for id: String in game.stacks:
		var p: PerkDef = game.perks[id]
		if p.source == patron:
			game.rites.Forsaking.withdraw(game, p, game.stacks[id])
	refresh()


func wake() -> void:
	var patron := sleeping
	sleeping = ""
	for id: String in game.stacks:
		var p: PerkDef = game.perks[id]
		if p.source != patron:
			continue
		var changes := p.effects.duplicate()
		for key in game.rites.Forsaking.ONCE:
			changes.erase(key)
		for level in range(1, int(game.stacks[id]) + 1):
			game.effects.apply(changes)
			if p.custom_hook != "":
				game.effects.call(p.custom_hook, level)
	refresh()


func trophy(patron: String) -> PerkDef:
	var level: PerkDef
	for ring in range(1, 5):
		for p: PerkDef in rings[patron][ring]:
			if not game.open_perk(p):
				continue
			if not game.stacks.has(p.id):
				return p
			if not level:
				level = p
	return level


func totals(held: Dictionary) -> Dictionary:
	var n := {}
	for id: String in held:
		var p: PerkDef = game.perks.get(id)
		if p and p.ring > 0 and held[id] > 0:
			n[p.source] = int(n.get(p.source, 0)) + int(held[id])
	return n


## Only the Nest and parked cards can make an entire Ring count as held.
## A deliberate Banish does not open the next Ring.
func _available(p: PerkDef) -> bool:
	return not p.parked and Arsenal.open(p.id) and (p.prerequisite == "" or _available(game.perks[p.prerequisite]))


## Keep a place for each Patron even if a Temptation manifests first: of the
## three forms, at most one is from a god not sworn now. That holds with an oath
## renounced and its place empty too, so a second outsider cannot fill it.
## Include any legendary Perk already promised by the same Chest.
func can_manifest(p: PerkDef, held: Dictionary) -> bool:
	var count_held := 0
	var outsiders := 0
	for god: String in Abominations.OFFERED:
		if held.has("manifest_" + Abominations.OFFERED[god]):
			count_held += 1
			outsiders += int(not game.patrons.has(god))
	if outsiders > 0 and not game.patrons.has(p.source):
		return false
	return count_held < Abominations.MAX_FORMS


func accepts(p: PerkDef, held: Dictionary) -> bool:
	if p.source == "Bone Wyrm":
		if game.burnt.has("wyrm") or sleeping == p.source:
			return false
		if not held.has("wyrm") or not hatched:
			return p.id == "wyrm" and not held.has("wyrm") and _available(p)
	if not _available(p):
		return false
	if p.id == FORK and game.crow_branch != "":
		return false
	if p.ring == 4 and not can_manifest(p, held):
		return false
	if p.prerequisite != "" and not held.has(p.prerequisite):
		if game.perks[p.prerequisite].source != p.source:
			return false
		for base: PerkDef in brings(p, held):
			if game.burnt.has(base.id):
				return false
	for previous in range(p.ring - 1, 0, -1):
		var choices: Array = rings[p.source].get(previous, [])
		if choices.any(func(card: PerkDef) -> bool: return held.has(card.id)):
			return true
		if choices.any(_available):
			return false
	return true


func brings(p: PerkDef, held: Dictionary) -> Array[PerkDef]:
	var added: Array[PerkDef] = []
	while p.prerequisite != "" and not held.has(p.prerequisite):
		var base: PerkDef = game.perks[p.prerequisite]
		if base.source != p.source:
			break
		added.push_front(base)
		p = base
	return added


func put(held: Dictionary, p: PerkDef) -> void:
	for base in brings(p, held):
		held[base.id] = 1
	held[p.id] = int(held.get(p.id, 0)) + 1


func oath(p: PerkDef, patrons: Array) -> bool:
	return p.ring == 2 and patrons.size() < 2 and not patrons.has(p.source)


func temptation(p: PerkDef, patrons: Array) -> bool:
	return p.ring > 0 and patrons.size() == 2 and not patrons.has(p.source)


func fits(p: PerkDef, hand: Array) -> bool:
	if p.cursed and hand.any(func(q: PerkDef) -> bool: return q.cursed):
		return false
	return not temptation(p, game.patrons) or not hand.any(func(q: PerkDef) -> bool: return temptation(q, game.patrons))


func wrath_chance(p: PerkDef) -> float:
	var held := 0
	for levels: int in game.temptations.values():
		held += levels
	return minf(1.0, (WRATH[p.ring] + 0.03 * held) * (1.0 - Nest.boost("luck")))


func describe(p: PerkDef, held: Dictionary, taking := true) -> String:
	var name := p.source if p.ring == 0 else "The " + p.source
	if taking and oath(p, game.patrons):
		name = "Swear to " + name
	var lines := PackedStringArray([name + "  ·  " + p.ring_name()])
	if taking:
		if p.source == "Bone Wyrm" and oath(p, game.patrons):
			var input := "Tap to Pounce. Hold 0.4 s to Sacrifice." if held.has("pounce") else "Sacrifice replaces Movement."
			lines.append(input + " Give the nearest Adult within 6 m. Hold for more.")
		elif p.id == "pounce" and game.patrons.has("Bone Wyrm"):
			lines.append("Tap to Pounce. Hold 0.4 s to Sacrifice.")
		for base in brings(p, held):
			lines.append("Brings " + base.title)
		if temptation(p, game.patrons):
			lines[0] = "Temptation  ·  " + lines[0]
			for patron: String in game.patrons:
				lines.append(wrath_line(p, patron))
	return "\n".join(lines)


func wrath_line(p: PerkDef, patron: String) -> String:
	if game.wrath.has(patron):
		return "The " + patron + " in Wrath"
	var chance := wrath_chance(p)
	var odds := "1 in %d" % roundi(1.0 / chance) if chance <= 0.5 else "%s%%" % snappedf(chance * 100.0, 0.1)
	return "Wrath · The " + patron + " " + odds


func refresh() -> void:
	count = totals(game.stacks)
	game._colony.refresh_cap(game)
	game._colony.giants_from = 200 if active("giants_table") else game._colony.GIANTS_FROM
	var next := {}
	for id: String in game.stacks:
		var p: PerkDef = game.perks[id]
		if p.source != sleeping and p.upgrade_hook != "" and game.stacks.has(p.prerequisite):
			next[id] = p.upgrade_hook
	for id: String in upgrades:
		if not next.has(id):
			var key: String = upgrades[id]
			game.effects.totals.erase(key)
			game.effects.breeds.awake.erase(key)
			if key == "kings":
				game._colony.sim.configure({"king_feeds": false})
				game._colony.kings_feed = false
			elif key == "black_fog" and game.effects.breeds._fog_view:
				game.effects.breeds._fog_view.hide()
	for id: String in next:
		if not upgrades.has(id):
			game.effects.apply({next[id]: 1})
			if next[id] == "black_fog" and game.effects.breeds._fog_view:
				game.effects.breeds._fog_view.show()
	upgrades = next
	if game.get("death_queue") != null:
		game.death_queue.set_wyrm_egg_active(not hatched and active("wyrm"))
	if game.effects:
		game.effects.sync_death_queue()
		if game.effects.arms:
			game.effects.arms.sync_death_queue()


## A path through the Rings for a developer preview, even on an empty Nest.
func sample(form: String) -> Array:
	var family: Variant = Abominations.OFFERED.find_key(form)
	var ids := []
	if family == null:
		return ids
	for ring in range(1, 5):
		for p: PerkDef in rings[family][ring]:
			if _available(p) and p.id != FORK and (ring != 1 or p.id == mark(family)):
				ids.append(p.id)
				break
	return ids
