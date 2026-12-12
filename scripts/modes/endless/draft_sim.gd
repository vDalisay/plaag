extends RefCounted
## Plays only the hands of many runs, in seconds instead of minutes, to see where
## the odds lead before whole runs are measured (probe.gd --draft-sim=<runs>).
## Level times are a recorded run's; a Landmark's hand and a Trophy come as often
## as they do in one.

const LEVELS := [15.2, 29.8, 43.8, 58.7, 66.3, 67.9, 73.2, 75.0, 78.5, 81.5, 85.7, 89.4, 93.2, 103.3, 108.5, 116.5, 123.7, 132.2, 138.6, 153.5,
	159.4, 163.6, 166.1, 168.1, 172.1, 179.4, 183.4, 187.4, 195.0, 197.6, 202.9, 207.5, 217.9, 226.9, 233.9, 243.4, 256.8, 268.6, 277.9, 287.1,
	298.4, 311.6, 325.2, 339.6, 352.4, 369.7, 384.1, 399.7, 416.6, 435.9, 455.3, 471.0, 494.8, 523.0, 548.5, 573.7]
const LANDMARK := [50.0, 42.0]
const TROPHY := [80.0, 75.0]
const ALTAR := [145.0, 145.0]  # roughly one paid trade per four-minute street run

var game: Node
var bot: Node


func play(round_node: Node, probe: Node, runs: int) -> void:
	game = round_node
	bot = probe
	for policy: String in ["follow", "force"]:
		var firsts := []
		var wakes := []
		var leaned := []
		var starved := []
		var seen := {}
		var missed := 0
		var on_time := 0
		var wrong := 0
		for run in runs:
			var form: String = bot.forced_row(run + 1)
			var out := _run(run + 1, policy, form)
			if out.evolved > 0.0:
				firsts.append(out.evolved)
			if out.woke <= 0.0:
				missed += 1
				continue
			var own: bool = policy == "follow" or game.Abominations.form_of(form) == out.form
			on_time += int(own and out.woke <= 420)
			wrong += int(not own)
			seen[out.form] = int(seen.get(out.form, 0)) + 1
			if not own:
				continue
			wakes.append(out.woke)
			if policy == "force":
				var kin: Array = game.Abominations.PAIRS[form].slice(0, 2).map(func(id: String) -> String: return game.perks[id].archetype)
				if kin.has(game.lean.spared):
					starved.append(out.woke)
				elif kin.any(func(f: String) -> bool: return game.lean.liked.has(f)):
					leaned.append(out.woke)
		print("DRAFT ", policy, " first ", _five(firsts), " abomination ", _five(wakes), " missed ", missed, "/", runs, " by 420 ", on_time, " wrong ", wrong, " forms ", seen, " | liked ", _five(leaned), " spared ", _five(starved))


func _five(list: Array) -> String:
	if list.is_empty():
		return "-"
	list.sort()
	var out := PackedStringArray()
	for q: float in [0.1, 0.5, 0.9]:
		out.append("%d" % list[mini(list.size() - 1, int(q * list.size()))])
	return "/".join(out) + " (%d)" % list.size()


func _run(seed_: int, policy: String, form: String) -> Dictionary:
	game.stacks.clear()
	game.evolved.clear()
	game.burnt.clear()
	game.abomination = ""
	game.pursuing = ""
	game.crossroads.clear()
	game.lean.roll(game.perks, seed_)
	game.draft_dice.seed = seed_
	game.hands = 0
	game.rerolls = 2
	bot.policy = policy
	bot.plan.clear()
	if policy == "force":
		for base: String in game.Abominations.PAIRS[form].slice(0, 2):
			bot.plan.append(base)
			bot.plan.append(game.perks[base].partner)
	var out := {"evolved": 0.0, "woke": 0.0, "form": ""}
	var banked := 0
	var level := 0
	var next_hand: float = game.FIRST_HAND
	var next_mark: float = LANDMARK[0]
	var next_trophy: float = TROPHY[0]
	var next_altar: float = ALTAR[0]
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_ * 77
	for t in range(10, 600):
		game.director.elapsed = float(t)
		while level < LEVELS.size() and LEVELS[level] <= t:
			level += 1
			banked += 1
		if t >= next_mark:
			next_mark = t + LANDMARK[1]
			var family: String = game.lean.draw(dice, game.lean.families)
			if policy == "force" and dice.randf() < 0.5:
				# Walks to the one that serves the plan when it stands.
				family = game.perks[bot.plan[0]].archetype
			game.lean.pull(family, game.LANDMARK_PULL)
			game.hand_picks = 1
			game.current_offer = "Landmark"
			game.offer_about = family
			game.rerolls += 1
			_pick(1, out, t)
		elif t >= next_trophy:
			next_trophy = t + TROPHY[1]
			var worn: Array = game.shuffled(func(p: PerkDef) -> bool: return not p.cursed and (not p.rare or t > 200) and p.archetype != "General")
			if worn.size() and (policy != "force" or bot._pick_score(worn[0][1]) >= 90):
				_take(worn[0][1], out, t)
				game.lean.pull(worn[0][1].archetype, game.RITE_PULL)
		elif t >= next_altar:
			next_altar = t + ALTAR[1]
			_trade(dice, out, t)
		elif banked > 0 and t >= next_hand:
			while banked > 0 and out.woke == 0.0:
				var picks: int = mini(banked, game.picks_per_hand())
				banked -= picks
				game.hand_picks = picks
				game.current_offer = "Blight %d" % (level - banked)
				game.offer_about = ""
				game.hands += 1
				_pick(picks, out, t)
			next_hand = t + game.HAND_GAP
		if out.woke > 0.0:
			break
	return out


## Model the card exchange using the actual Altar pool and the same choice
## as the street bot. Travel and enough Adults to pay are assumptions here.
func _trade(dice: RandomNumberGenerator, out: Dictionary, t: int) -> void:
	var held: Array = game.rites.Forsaking.givable(game)
	if held.size() < 2:
		return
	for i in range(held.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var swap: PerkDef = held[i]
		held[i] = held[j]
		held[j] = swap
	var family: String = game.lean.draw(dice, game.lean.families)
	var give: String = bot._rite_pick(held.slice(0, game.CARDS), "give")
	if give == "":
		return
	game.stacks[give] -= 1
	if game.stacks[give] == 0:
		game.stacks.erase(give)
	var family_hand: Array = game.rites.prizes.trade_options(family, give, game.stacks, dice.randi())
	if family_hand.is_empty():
		game.stacks[give] = int(game.stacks.get(give, 0)) + 1
		return
	family_hand.sort_custom(func(a: PerkDef, b: PerkDef) -> bool: return bot._pick_score(a) > bot._pick_score(b))
	if family_hand.size():
		_take(family_hand[0], out, t)
		game.lean.pull(family, game.RITE_PULL)


func _pick(picks: int, out: Dictionary, t: int) -> void:
	var hand: Array = game.deal()
	var threshold: int = bot.redraw_below()
	while threshold > 0 and game.rerolls > 0 and hand.all(func(c: PerkDef) -> bool: return bot._pick_score(c) < threshold):
		game.rerolls -= 1
		hand = game.deal()
	for k in picks:
		if hand.is_empty():
			return
		hand.sort_custom(func(a: PerkDef, b: PerkDef) -> bool: return bot._pick_score(a) > bot._pick_score(b))
		_take(hand.pop_front(), out, t, true)


func _take(perk: PerkDef, out: Dictionary, t: int, from_hand := false) -> void:
	if out.woke > 0.0 or not game.open_perk(perk):
		return
	var id := perk.id
	if from_hand and game.current_offer.begins_with("Blight") and game.crossroads.has(id):
		game.pursuing = game.crossroads[id]
		game.crossroads.clear()  # the first branch chosen in a banked hand
	game.stacks[id] = int(game.stacks.get(id, 0)) + 1
	var woke := false
	for recipe: PerkDef in PerkDef.recipes_in(game.recipes, id):
		if recipe.awake(game.stacks) and not game.evolved.has(recipe.id):
			game.evolved.append(recipe.id)
			woke = true
	if not woke:
		return
	if out.evolved == 0.0:
		out.evolved = float(t)
	for path: Dictionary in game.perk_progress(id).abominations:
		if path.have == path.need:
			out.woke = float(t)
			out.form = path.id
			return
