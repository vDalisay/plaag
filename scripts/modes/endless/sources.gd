extends RefCounted
## Only the inventory counts. A built-in weapon or a suspended upgrade is never a parent.
const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")
const NAMES := ["Rat Wheel", "Great Crow", "Great Bubo", "Maw King", "Living Tide", "Drowned God", "Bell Foundry", "Black Mother", "Hellmouth", "Ossuary Clock", "Plague Ship"]
const FORMS := ["rat_wheel", "great_crow", "great_bubo", "maw", "tide", "drowned", "foundry", "danse", "hellmouth", "clock", "ship"]
const SIGNATURES := ["lash", "crow_call", "pox", "pounce", "press", "deep", "mortar", "march", "runner", "tally", "wake"]
const FORK := "upgrade_crow_call"
const GOAL := 4

var game: Node
var active_pairs := {}
var upgrades := {}
var last := ""
var pursuit: Array[String] = []
var count := {}
var distinct := {}
var eligible_pairs := 0


static func mark(source: String) -> String:
	var index := NAMES.find(source)
	return SIGNATURES[index] if index >= 0 else ""


static func unlocked(source: String) -> bool:
	var index := NAMES.find(source)
	return index < 0 or Arsenal.open(FORMS[index])


func setup(round_node: Node) -> void:
	game = round_node
	for p: PerkDef in game.perks.values():
		if p.upgrade_hook != "":
			p.set_meta("existing_emblem", p.prerequisite)
		elif not p.parents.is_empty():
			p.set_meta("existing_emblem", mark(p.parents[0]))


func owns_signature() -> bool:
	var i := FORMS.find(game.abomination)
	return i >= 0 and game.stacks.has(SIGNATURES[i])


func active(id: String) -> bool:
	return active_pairs.has(id) or upgrades.has(id) or (game.stacks.has(id) and game.perks[id].parents.is_empty() and game.perks[id].upgrade_hook == "")


func choose(p: PerkDef) -> void:
	if NAMES.has(p.source):
		last = p.source
		pursuit.erase(last)
		pursuit.push_front(last)


func totals(held: Dictionary) -> Dictionary:
	var n := {}
	var kinds := {}
	for id: String in held:
		var p: PerkDef = game.perks.get(id)
		if not p or not NAMES.has(p.source) or held[id] <= 0:
			continue
		if p.upgrade_hook != "" and not held.has(p.prerequisite):
			continue
		n[p.source] = int(n.get(p.source, 0)) + int(held[id])
		kinds[p.source] = int(kinds.get(p.source, 0)) + 1
	return {"n": n, "kinds": kinds}


func accepts(p: PerkDef, held: Dictionary) -> bool:
	if not unlocked(p.source):
		return false
	if p.id == FORK and (int(held.get("crow_call", 0)) < 3 or game.crow_branch != ""):
		return false
	if not p.parents.is_empty():
		var have: Dictionary = count if is_same(held, game.stacks) else totals(held).n
		return have.has(p.parents[0]) and have.has(p.parents[1])
	return true


func refresh() -> void:
	var tally := totals(game.stacks)
	count = tally.n
	distinct = tally.kinds
	active_pairs.clear()
	var next := {}
	for id: String in game.stacks:
		var p: PerkDef = game.perks[id]
		if not p.parents.is_empty() and accepts(p, game.stacks):
			active_pairs[id] = true
		if p.upgrade_hook != "" and game.stacks.has(p.prerequisite):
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
	eligible_pairs = (count.size() * (count.size() - 1)) >> 1
	for id: String in active_pairs:
		eligible_pairs -= 1
	if not active_pairs.is_empty():
		game.effects.arms.active = true


func winner(source: String) -> String:
	if game.abomination != "" or not NAMES.has(source) or not unlocked(source):
		return ""
	if count.get(source, 0) >= GOAL and distinct.get(source, 0) >= 2:
		return FORMS[NAMES.find(source)]
	return ""


# Re-evaluate dependencies at each step. A bundle has a single, leftmost winner.
func preview(held: Dictionary, bundle: Array, dropping := false) -> Dictionary:
	var after := held.duplicate()
	var state := totals(after)
	var win := ""
	for p: PerkDef in bundle:
		var n := int(after.get(p.id, 0)) + (-1 if dropping else 1)
		if n > 0:
			after[p.id] = n
		else:
			after.erase(p.id)
		state = totals(after)
		if win == "" and game.abomination == "" and not dropping and state.n.get(p.source, 0) >= GOAL and state.kinds.get(p.source, 0) >= 2:
			win = p.source
	var asleep := PackedStringArray()
	var restored := PackedStringArray()
	for id: String in game.stacks:
		if not after.has(id):
			continue
		var p: PerkDef = game.perks[id]
		if p.parents.is_empty() and p.upgrade_hook == "":
			continue
		var on: bool = after.has(p.prerequisite) if p.parents.is_empty() else state.n.has(p.parents[0]) and state.n.has(p.parents[1])
		if active(id) and not on:
			asleep.append(p.title)
		if not active(id) and on:
			restored.append(p.title)
	return {"win": win, "n": state.n, "kinds": state.kinds, "asleep": asleep, "restored": restored}


func at_risk() -> String:
	if game.abomination != "":
		return ""
	# A double prize can reactivate an upgrade as well as grant two
	# stacks. Test legal possibilities without looking at the hidden roll.
	var near := PackedStringArray()
	var reachable := count.duplicate()
	for id: String in game.stacks:
		var held: PerkDef = game.perks[id]
		if held.upgrade_hook != "" and not active(id):
			reachable[held.source] = int(reachable.get(held.source, 0)) + 1
	for family: String in reachable:
		if reachable[family] < GOAL - 2:
			continue
		var pool: Array = game.perks.values().filter(func(p: PerkDef) -> bool: return p.source == family and p.only_from == "" and not p.cursed)
		for a: PerkDef in pool:
			if not game.open_perk(a):
				continue
			var trial: Dictionary = game.stacks.duplicate()
			trial[a.id] = int(trial.get(a.id, 0)) + 1
			if preview(game.stacks, [a]).win == family or pool.any(func(b: PerkDef) -> bool: return game.open_perk(b, trial) and preview(trial, [b]).win == family):
				near.append(family)
				break
	return "May awaken " + ", ".join(near) if near.size() else ""


func describe(p: PerkDef, view: Dictionary) -> String:
	if not p.parents.is_empty():
		return " × ".join(p.parents) + "  ·  No progress"
	if p.source == "Colony":
		return "Colony  ·  Shared"
	if game.abomination != "":
		return p.source + ("  ·  Awakened" if FORMS[NAMES.find(p.source)] == game.abomination else "  ·  Support")
	var n := int(view.n.get(p.source, 0))
	var different := int(view.kinds.get(p.source, 0))
	return "%s   %d/4   ·   %d/2 Perks" % [p.source, mini(n, GOAL), mini(different, 2)]

# Four actual grants for the developer menu and the in-game route recorder.
func sample(form: String) -> Array:
	var index := FORMS.find(form)
	var grants := []
	if index < 0:
		return grants
	var pool := [game.perks[SIGNATURES[index]]]
	for p: PerkDef in game.perks.values():
		if p.source == NAMES[index] and not pool.has(p) and p.only_from == "" and not p.cursed and not p.prerequisite and p.id != "cannibal":
			pool.append(p)
	for p: PerkDef in pool:
		for i in mini(3, p.max_stacks if p.max_stacks else 3):
			grants.append(p.id)
			if grants.size() == GOAL:
				return grants
	return grants
