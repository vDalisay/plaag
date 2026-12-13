extends RefCounted
## Site transactions. The picker owns presentation. The Run remains the only
## place that applies Perks, manifests Abominations and records acquisition order.
const Forsaking := preload("res://scripts/modes/endless/forsaking.gd")
const BASE := [2, 4, 8, 16]
const INCREASE := [1, 2, 3, 5]
const PAGE := 4

var game: Node
var source := ""
var title := ""
var family := ""
var at := Vector3.ZERO
var _choices := {}
var _prices := {}
var _chest := []
var _replacement := []
var _fee := 0
var _tribute := ""
var _page := 0
var _site: RefCounted
var _oaths := {}
var _claimed := {}


func active() -> bool:
	return source != ""


func cost(tier: int) -> int:
	return BASE[tier] + game.director.step * INCREASE[tier]


func available() -> int:
	return game._colony.sim.adult_count()


func quote(amount: int) -> String:
	var left := available() - amount
	if left < 0:
		return "%d Adults  ·  %d short" % [amount, -left]
	return "%d Adults  ·  %d left" % [amount, left]


func reroll_quote(amount: int) -> String:
	return "%d available  ·  %s" % [available(), quote(amount)]


func pay(amount: int, centre: Vector3) -> bool:
	if amount <= 0 or available() < amount or game._rat.is_dead:
		return false
	var sim: ColonySim = game._colony.sim
	var nearest := []
	for id in sim.rat_ids():
		if not sim.rat_is_pup(id):
			nearest.append([sim.rat_position(id).distance_squared_to(centre), id])
	if nearest.size() < amount:
		return false
	nearest.sort()
	game._colony.settle()
	game.effects.breeds.sacrificing = true
	for i in amount:
		sim.kill_rat(nearest[i][1])
	game._colony.settle()
	game.effects.breeds.sacrificing = false
	return true


func _legal(perk: PerkDef, held: Dictionary) -> bool:
	return perk.only_from == "" and game.open_perk(perk, held)


func _put(held: Dictionary, p: PerkDef) -> void:
	game.sources.put(held, p)


func _safe(hand: Array, from_tier: int) -> void:
	if hand.any(func(p: PerkDef) -> bool: return not p.cursed):
		return
	for tier in range(from_tier, -1, -1):
		var options: Array = game.shuffled(func(p: PerkDef) -> bool: return p.tier == tier and not p.cursed)
		if options.size():
			hand.append(options[0][1])
			return


func gallows(tier: int) -> Array:
	# A high count can come before any legendary opens. Pay the best
	# available band earned, keeping the usual three choices where possible.
	var options: Array = game.shuffled(func(p: PerkDef) -> bool: return p.tier <= tier, "", 1.0, true)
	var best := -1
	for row: Array in options:
		if not row[1].cursed:
			best = maxi(best, row[1].tier)
	var hand := []
	for row: Array in options:
		var perk: PerkDef = row[1]
		if perk.tier != best or not game.sources.fits(perk, hand):
			continue
		hand.append(perk)
		if hand.size() == 3:
			break
	return hand


# Keep any earned hand free. Reserve a separate fourth leaf for progress.
func earned(label: String, archetype: String, hand: Array, position: Vector3) -> void:
	source = "earned"
	title = label
	family = archetype
	at = position
	_safe(hand, PerkDef.Tier.RARE)
	var safe := hand.any(func(p: PerkDef) -> bool: return not p.cursed)
	var next: PerkDef
	var best := -1
	for row: Array in game.shuffled(func(p: PerkDef) -> bool: return not p.cursed and not hand.has(p), family, game.OWN):
		var p: PerkDef = row[1]
		if not game.sources.fits(p, hand):
			continue
		var score := 4 if p.ring >= 3 else 0
		if game.sources.count.has(p.source):
			score = maxi(score, 3)
		if game.stacks.has(p.id):
			score = maxi(score, 2)
		if score == 0:
			# A single unrelated unlock would give less than the free hand.
			var trial: Dictionary = game.stacks.duplicate()
			_put(trial, p)
			if not _legal(p, trial):
				continue
			score = 1
		if p.source == family:
			score += 3
		if score > best:
			best = score
			next = p
	var terms := {"must": safe, "free": not safe, "title": title + ("  ·  " + family + " more likely here" if family != "" else "  ·  Choose one")}
	if not safe:
		terms.leave_label = "Take 3 Bones"
	for p: PerkDef in hand:
		_choices[p.id] = [p]
	if next:
		var copies := [next]
		var held: Dictionary = game.stacks.duplicate()
		_put(held, next)
		if not game.sources.temptation(next, game.patrons) and _legal(next, held):
			copies.append(next)
		_choices[next.id] = copies
		_prices[next.id] = cost(next.tier)
		hand.append(next)
	if hand.is_empty():
		_bones()
		_clear()
		return
	_show(hand, terms)


func trophy(perk: PerkDef) -> void:
	source = "trophy"
	title = "Trophy"
	_choices[perk.id] = [perk]
	_show([perk], {"free": true})


func discovery(kind: String, key: String, label: String, archetype: String, position: Vector3) -> bool:
	if active() or _claimed.has(key) or not game.rites._can_collect() or game.announce.playing() or game.director.has_ended():
		return false
	_claimed[key] = true
	if kind == "quest":
		var hand: Array = game.marked_hand(archetype)
		earned(label, archetype, hand, position)
		return true
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([game.world_seed, "chest", key])
	_chest = _roll(dice)
	if _chest.is_empty():
		_bones()
		return true
	source = "chest"
	title = label
	at = position
	_replacement = _roll(dice, _chest)
	if not _replacement.is_empty():
		for p: PerkDef in _chest:
			_fee = maxi(_fee, cost(p.tier))
	_chest_hand()
	return true


# Use a private stream with equal odds per eligible Perk. A second draw checks
# the first stack too. Neither the Lean nor ordinary hand rerolls are touched.
func _roll(dice: RandomNumberGenerator, old := []) -> Array:
	var result := []
	var held: Dictionary = game.stacks.duplicate()
	var chance := dice.randi_range(0, 99)
	for i in (1 if chance < 80 else 2):
		var options := []
		for p: PerkDef in game.perks.values():
			if p.cursed or p.id == game.sources.FORK or not _legal(p, held):
				continue
			if i == 0 and not old.is_empty() and old.has(p):
				continue
			if i == 1 and (p == result[0] or not game.sources.fits(p, result)):
				continue
			# A Chest claims both cards at once. The second must carry
			# the same terms when it lands as when it was printed.
			if i == 1 and game.sources.oath(result[0], game.patrons) and p.ring > 0 and p.source != result[0].source and not game.patrons.has(p.source):
				continue
			options.append(p)
		var picked: PerkDef
		if i == 1 and chance >= 90 and _legal(result[0], held) and not game.sources.temptation(result[0], game.patrons):
			picked = result[0]
		elif not options.is_empty():
			picked = options[dice.randi_range(0, options.size() - 1)]
		else:
			break
		result.append(picked)
		_put(held, picked)
	return result


func _chest_hand() -> void:
	_choices.clear()
	var hand := []
	for p: PerkDef in _chest:
		if not hand.has(p):
			hand.append(p)
		_choices[p.id] = _chest
	var heading := "Take both" if hand.size() == 2 else ("Double stack" if _chest.size() == 2 else "Take the Perk")
	var terms := {"title": title + "  ·  " + heading, "must": true}
	if _fee:
		terms.reroll_label = "Roll again"
		terms.no_reroll = available() < _fee
		terms.reroll_cost = "Random  ·  " + reroll_quote(_fee)
	_show(hand, terms)


func altar(site: RefCounted) -> void:
	_site = site
	at = site.at
	family = site.family
	source = "give"
	_page = 0
	_give_hand()


func _give_hand() -> void:
	source = "give"
	_tribute = ""
	_oaths.clear()
	_choices.clear()
	_prices.clear()
	var held := Forsaking.givable(game)
	var trades: int = PAGE - game.patrons.size()
	var pages := maxi(1, ceili(float(held.size()) / trades))
	_page %= pages
	var terms := {"free": true, "title": "Rat Altar  ·  Offer one stack", "preview": _preview}
	if pages > 1:
		terms.reroll_label = "More  %d/%d" % [_page + 1, pages]
	var hand := held.slice(_page * trades, (_page + 1) * trades)
	if not game.patrons.is_empty():
		terms.title = "Rat Altar  ·  Trade or renounce"
		for patron: String in game.patrons:
			var choice := PerkDef.new()
			choice.id = "renounce_" + game.Abominations.OFFERED[patron]
			choice.title = "Renounce"
			choice.source = patron
			choice.text = "Burn all Perks of the %s. Free its place for a new oath." % patron
			choice.set_meta("existing_emblem", game.sources.mark(patron))
			_oaths[choice.id] = choice
			hand.append(choice)
	_show(hand, terms)


func _after_trade() -> Dictionary:
	var held: Dictionary = game.stacks.duplicate()
	held[_tribute] = int(held.get(_tribute, 0)) - 1
	if int(held[_tribute]) <= 0:
		held.erase(_tribute)
	return held


func _preview(id: String) -> void:
	if source != "give":
		return
	if _oaths.has(id):
		source = "renounce"
		_tribute = id
		_show([_oaths[id]], {"title": "Renounce the " + _oaths[id].source + "?", "free": true, "reroll_label": "Back", "action": "burn"})
		return
	if not Forsaking.givable(game).has(game.perks.get(id)):
		return
	_tribute = id
	source = "trade"
	var held := _after_trade()
	var hand := trade_options(family, id, held, hash([game.world_seed, _site.cell, family]))
	for p: PerkDef in hand:
		_choices[p.id] = [p]
		_prices[p.id] = cost(p.tier)
	_show(hand, {"title": "Give up " + game.perks[id].title + ("  ·  " + family + " more likely here" if family != "" else "  ·  Choose one"), "free": true, "reroll_label": "Back"}, held)


func trade_options(archetype: String, id: String, held: Dictionary, seed_value: int) -> Array:
	var hand := []
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	var pool := []
	for p: PerkDef in game.perks.values():
		if p.id == id or p.cursed or p.source != archetype or not _legal(p, held):
			continue
		var priority := int(p.upgrade_hook != "")
		pool.append([priority + dice.randf(), p])
	pool.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for row: Array in pool.slice(0, 3):
		var p: PerkDef = row[1]
		if game.sources.fits(p, hand):
			hand.append(p)
	return hand


func _show(hand: Array, terms: Dictionary, held := {}) -> void:
	var captions := {}
	var bundles := {}
	var unavailable := []
	for p: PerkDef in hand:
		var amount := int(_prices.get(p.id, 0))
		var label := quote(amount) if amount else "Free"
		if _oaths.has(p.id):
			label = "Renounce" if source == "renounce" else "Preview oath"
		elif source == "give":
			label = "Preview  ·  %d held" % int(game.stacks[p.id])
		elif source == "chest":
			label = "Claim both" if hand.size() > 1 else "Claim"
		if _choices.has(p.id):
			bundles[p.id] = _choices[p.id]
			if bundles[p.id].count(p) > 1:
				label = "×2  ·  " + label
		captions[p.id] = label
		if amount > available():
			unavailable.append(p.id)
	if not _prices.is_empty():
		var count := available()
		terms.balance = "%d %s available  ·  The Lead Rat and Pups stay" % [count, "Adult" if count == 1 else "Adults"]
	terms.prices = captions
	terms.bundles = bundles
	terms.unavailable = unavailable
	game.picker.burns = 0
	game.picker.can_lock = false
	game.picker.locked_id = ""
	game.picker.present(hand, held if source == "trade" else game.stacks, title, 0, 0, game.recipes, game.perks, 1, terms)


# Check the complete bundle against the same shadow inventory used for
# rolling. A stale offer must never take a payment, even on a blind redraw.
func _valid(bundle: Array, held: Dictionary) -> bool:
	for p: PerkDef in bundle:
		if not _legal(p, held):
			return false
		_put(held, p)
	return not bundle.is_empty()


func action() -> void:
	match source:
		"give":
			_page += 1
			_give_hand()
		"trade", "renounce":
			_give_hand()
		"chest":
			if _fee and _valid(_replacement, game.stacks.duplicate()) and pay(_fee, at):
				_chest = _replacement
				_replacement = []
				_fee = 0
				_chest_hand()


func commit(id: String) -> void:
	if id.is_empty():
		if _site:
			_site.progress = 0.0
			_site.state = "stands"
			_site.away = true
			game.rites._asked = null
		elif source == "earned":
			_bones()
		_clear()
		return
	if source == "renounce":
		if id != _tribute or not _oaths.has(id) or not game.renounce(_oaths[id].source):
			commit("")
			return
		_finish_altar()
		_clear()
		return
	var bundle: Array = _choices.get(id, [])
	var amount := int(_prices.get(id, 0))
	var held: Dictionary = _after_trade() if source == "trade" else game.stacks.duplicate()
	var valid := _valid(bundle, held)
	if source == "trade":
		valid = valid and Forsaking.givable(game).has(game.perks.get(_tribute))
	if not valid or (amount and not pay(amount, at)):
		commit("")
		return
	if source == "trade":
		Forsaking.give_up(game, _tribute)
		_finish_altar()
		game.lean.pull(family, game.RITE_PULL)
	for p: PerkDef in bundle:
		if source == "trophy":
			game.lean.pull(p.source, game.RITE_PULL)
		if p.id == game.sources.FORK:
			game.crow_branch = game.picker.crow_branch
		game.grant_perk(p.id)
		# A Trophy that asked first (an oath, a Temptation) still drops its card on
		# the right once taken, as every Trophy does (feedback_beta B5).
		if source == "trophy" and game.stacks.has(p.id):
			game.get_node("HUD").show_perk_drop(p, int(game.stacks.get(p.id, 1)), game.recipes, game.perks, game.stacks)
	_clear()


func _finish_altar() -> void:
	game.rites._asked = null
	game.rites._last_altar = game.director.elapsed
	game.rites._done(_site)


func _bones() -> void:
	game.director.bones += 3
	game.get_node("HUD").show_bones_drop(3)


func _clear() -> void:
	source = ""
	_oaths.clear()
	title = ""
	_choices.clear()
	_prices.clear()
	_chest = []
	_replacement = []
	_fee = 0
	_site = null
	_tribute = ""
