## The Nest's upgrades (GLOSSARY: Nest). Bones buy ranks between Endless runs; a
## rank lasts for every run after. Every upgrade is a plain lasting boost to a stat
## the Run already has (docs/work/modes/endless/nest2/STATS.md). The ranks live in
## Run.mode_progress under the upgrade's id. The Nest scene (scripts/ui/nest/) draws
## them; the Endless round reads them through rank() and boost().
##
## Probe and check runs start from an empty save, every boost at rank 0, and play as
## the Run does without a Nest. --nest=full buys everything; --nest=id:rank,id:rank
## buys those.
extends RefCounted

const CHAMBERS := ["throne", "brood", "larder", "heap", "ossuary"]
const CHAMBER_NAMES := {"throne": "The Throne", "brood": "The Brood", "larder": "The Larder", "heap": "The Bone Heap", "ossuary": "The Ossuary"}
## id: [chamber, name, what it does, the number each rank stands at]
const UPGRADES := {
	"max_health": ["throne", "Max Health", "The Lead Rat takes another wound.", ["+1 wound", "+2 wounds", "+3 wounds"]],
	"move_speed": ["throne", "Move Speed", "The Lead Rat runs faster.", ["+5% speed", "+10% speed"]],
	"armour": ["throne", "Armour", "Blows land softer on the Lead Rat.", ["-10% wounds taken", "-20% wounds taken", "-30% wounds taken"]],
	"recovery": ["throne", "Recovery", "The Lead Rat's wounds close in time.", ["A wound every 90 s", "A wound every 70 s", "A wound every 50 s"]],
	"rage_start": ["throne", "Starting Rage", "Start each Run with Rage in the meter.", ["25% Rage", "50% Rage", "75% Rage"]],
	"rage_fill": ["throne", "Quick Rage", "Kills and Bites fill Rage faster.", ["+15% Rage fill", "+30% Rage fill", "+45% Rage fill"]],
	"rage_burn": ["throne", "Long Rage", "Rage burns down slower.", ["-12% Rage burn", "-24% Rage burn", "-36% Rage burn"]],
	"might": ["brood", "Might", "Every bite cuts deeper.", ["+5% damage", "+10% damage", "+15% damage", "+20% damage", "+25% damage"]],
	"area": ["brood", "Area", "Weapons and Miasma reach wider.", ["+6% area", "+12% area"]],
	"duration": ["brood", "Duration", "What the weapons leave lingers.", ["+12% duration", "+24% duration"]],
	"cooldown": ["brood", "Cooldown", "Weapons and moves come round sooner.", ["-4% cooldown", "-8% cooldown"]],
	"amount": ["brood", "Amount", "Every weapon throws one more.", ["+1 of each"]],
	"start_rats": ["brood", "Starting Brood", "Begin each Run with Adults beside the Lead Rat.", ["+2 Adults", "+4 Adults", "+6 Adults"]],
	"first_hand": ["brood", "Early Hand", "The first Perk hand comes sooner.", ["-10 s to first hand", "-20 s to first hand", "-30 s to first hand"]],
	"magnet": ["larder", "Magnet", "Blight is drawn from farther off.", ["+25% reach", "+50% reach"]],
	"growth": ["larder", "Growth", "Blight gathers faster.", ["+3% Blight", "+6% Blight", "+9% Blight", "+12% Blight", "+15% Blight"]],
	"greed": ["larder", "Greed", "More Bones from every Run.", ["+10% Bones", "+20% Bones", "+30% Bones", "+40% Bones", "+50% Bones"]],
	"running_feed": ["larder", "Running Feed", "The Lead Rat Feeds on a Corpse without stopping.", ["Feed while running"]],
	"fetch": ["larder", "Gather", "Bones and Finds fly to the Lead Rat from afar.", ["8 m pull", "16 m pull"]],
	"rage_auto": ["larder", "Auto-Rage", "Rage fires itself when the meter is full.", ["Fires when full"]],
	"reroll": ["heap", "Reroll", "Another hand can be thrown back.", ["+1 reroll", "+2 rerolls", "+3 rerolls"]],
	"banish": ["heap", "Banish", "An offered Perk is burnt for the Run.", ["+1 banish", "+2 banishes", "+3 banishes"]],
	"skip": ["heap", "Skip", "Another hand can be passed by.", ["+1 skip", "+2 skips", "+3 skips"]],
	"luck": ["heap", "Luck", "Rare Perks turn up more often.", ["+10% luck", "+20% luck", "+30% luck"]],
	"wide_hand": ["heap", "Wide Hand", "Each hand offers another Perk.", ["+1 Perk per hand", "+2 Perks per hand"]],
	"grasp": ["heap", "Grasp", "Choose one from a wider Blight hand.", ["+1 Blight option", "+2 Blight options"]],
	"lock": ["heap", "Lock", "Hold one offered Perk for the next hand.", ["Lock 1 Perk"]],
	"lean": ["heap", "Starting Lean", "Favour one unlocked Abomination from the start.", ["+25% lean", "+50% lean", "+75% lean"]],
	"curse": ["ossuary", "Curse", "A thicker Crowd and a harder town, for more Bones and Blight.", ["+10% everything", "+20% everything", "+30% everything", "+40% everything", "+50% everything"]],
	"revival": ["ossuary", "Revival", "The Lead Rat rises once from death.", ["Once, at half its wounds"]],
	"unlock_danse": ["ossuary", "The Black Mother", "Her herd may wake in a Run.", ["Unlocks Abomination"]],
	"unlock_hellmouth": ["ossuary", "The Hellmouth", "The street's jaw may wake in a Run.", ["Unlocks Abomination"]],
	"unlock_clock": ["ossuary", "The Ossuary Clock", "The bone dial may wake in a Run.", ["Unlocks Abomination"]],
	"unlock_ship": ["ossuary", "The Plague Ship", "The galley may wake in a Run.", ["Unlocks Abomination"]],
	"unlock_burrow": ["throne", "Burrow", "Tunnel beneath the street, untouchable.", ["Unlocks move"]],
	"unlock_rooftop": ["throne", "Rooftop Run", "Race over roofs beyond every blow.", ["Unlocks move"]],
	"unlock_swap": ["throne", "Swap", "Trade places with your farthest follower.", ["Unlocks move"]],
	"unlock_bloaters": ["larder", "Bloaters", "Adds Bloaters to the Perk pool.", ["Unlocks Breed"]],
	"unlock_plague_bearers": ["larder", "Plague-bearers", "Adds Plague-bearers to the Perk pool.", ["Unlocks Breed"]],
	"unlock_sewer_brutes": ["brood", "Sewer Brutes", "Adds Sewer Brutes to the Perk pool.", ["Unlocks Breed"]],
	"unlock_runners": ["brood", "Runners", "Adds Runners to the Perk pool.", ["Unlocks Breed"]],
	"unlock_tally": ["brood", "The Reckoning", "Adds The Reckoning to the Legendary Perk pool.", ["Unlocks Legendary Perk"]],
	"unlock_knot": ["brood", "Knotted Tails", "Adds Knotted Tails to the Rare Perk pool.", ["Unlocks Rare Perk"]],
	"unlock_rib": ["heap", "Rib Cage", "Adds Rib Cage to the Rare Perk pool.", ["Unlocks Cursed Perk"]],
	"unlock_glass": ["heap", "Porcelain Teeth", "Adds Porcelain Teeth to the Legendary Perk pool.", ["Unlocks Cursed Perk"]],
}
## What one rank adds (boost()). Recovery counts seconds instead (recovery_every()).
const STEP := {
	"max_health": 1.0, "move_speed": 0.05, "armour": 0.10, "might": 0.05, "area": 0.06,
	"duration": 0.12, "cooldown": 0.04, "amount": 1.0, "magnet": 0.25, "growth": 0.03,
	"greed": 0.10, "reroll": 1.0, "banish": 1.0, "skip": 1.0, "luck": 0.10, "curse": 0.10,
	"revival": 1.0,
	"rage_start": 0.25, "rage_fill": 0.15, "rage_burn": 0.12,
	"start_rats": 2.0, "first_hand": 10.0,
	"running_feed": 1.0, "fetch": 8.0, "rage_auto": 1.0,
	"wide_hand": 1.0, "grasp": 1.0, "lock": 1.0, "lean": 0.25,
	"unlock_danse": 1.0, "unlock_hellmouth": 1.0, "unlock_clock": 1.0, "unlock_ship": 1.0,
	"unlock_burrow": 1.0, "unlock_rooftop": 1.0, "unlock_swap": 1.0,
	"unlock_bloaters": 1.0, "unlock_plague_bearers": 1.0, "unlock_sewer_brutes": 1.0, "unlock_runners": 1.0,
	"unlock_tally": 1.0, "unlock_knot": 1.0, "unlock_rib": 1.0, "unlock_glass": 1.0,
}
const RECOVERY := [0.0, 90.0, 70.0, 50.0]
## The price curve, the one place it lives: [first rank, times dearer each rank after].
## A root's first rank is about twenty times the old Nest's (8 to 80 Bones), so one
## decent Run buys one; the whole Nest is about a thousand times the old one.
const PRICE := {
	"max_health": [200, 30.0], "move_speed": [6000, 25.0], "armour": [8000, 20.0], "recovery": [12000, 15.0],
	"rage_start": [320, 15.0], "rage_fill": [400, 18.0], "rage_burn": [500, 18.0],
	"might": [160, 15.0], "area": [20000, 25.0], "duration": [15000, 25.0], "cooldown": [40000, 25.0], "amount": [4000000, 1.0],
	"start_rats": [240, 15.0], "first_hand": [320, 15.0],
	"magnet": [160, 40.0], "growth": [2000, 8.0], "greed": [1500, 8.0],
	"running_feed": [400, 1.0], "fetch": [350, 20.0], "rage_auto": [600, 1.0],
	"reroll": [400, 25.0], "banish": [5000, 20.0], "skip": [3000, 20.0], "luck": [8000, 20.0],
	"wide_hand": [600, 6.0], "grasp": [1500, 6.0], "lock": [800, 1.0], "lean": [500, 18.0],
	"curse": [1600, 8.0], "revival": [5000000, 1.0],
	"unlock_danse": [400, 1.0], "unlock_hellmouth": [800, 1.0], "unlock_clock": [1500, 1.0], "unlock_ship": [2500, 1.0],
	"unlock_burrow": [250, 1.0], "unlock_rooftop": [350, 1.0], "unlock_swap": [450, 1.0],
	"unlock_bloaters": [250, 1.0], "unlock_plague_bearers": [350, 1.0], "unlock_sewer_brutes": [300, 1.0], "unlock_runners": [300, 1.0],
	"unlock_tally": [600, 1.0], "unlock_knot": [1200, 1.0], "unlock_rib": [500, 1.0], "unlock_glass": [700, 1.0],
}
## The tree: each upgrade's parent, whose first rank opens it (none: a root, open from
## the start). Each chamber has one cheap root, and every Arsenal unlock sits on the
## trunk ahead of deeper upgrades.
const PARENTS := {
	"max_health": "", "unlock_burrow": "max_health", "move_speed": "unlock_burrow",
	"unlock_rooftop": "max_health", "armour": "unlock_rooftop", "recovery": "armour",
	"rage_start": "move_speed", "unlock_swap": "rage_start", "rage_fill": "unlock_swap", "rage_burn": "rage_start",
	"might": "", "unlock_sewer_brutes": "might", "start_rats": "unlock_sewer_brutes",
	"unlock_runners": "might", "first_hand": "unlock_runners", "duration": "might",
	"unlock_tally": "might", "area": "unlock_tally", "unlock_knot": "area", "cooldown": "unlock_knot", "amount": "cooldown",
	"magnet": "", "unlock_bloaters": "magnet", "growth": "unlock_bloaters",
	"greed": "magnet", "unlock_plague_bearers": "greed", "running_feed": "unlock_plague_bearers",
	"fetch": "running_feed", "rage_auto": "running_feed",
	"reroll": "", "banish": "reroll", "luck": "banish",
	"unlock_rib": "banish", "skip": "unlock_rib",
	"wide_hand": "reroll", "grasp": "wide_hand", "unlock_glass": "wide_hand", "lock": "unlock_glass", "lean": "lock",
	"unlock_danse": "", "curse": "unlock_danse", "unlock_hellmouth": "unlock_danse", "unlock_clock": "unlock_hellmouth",
	"unlock_ship": "unlock_clock", "revival": "unlock_ship",
}

## The old Nest, for the one refund migrate() pays: each old id's price per rank.
const OLD_PRICES := {
	"health": [10, 60, 400], "speed": [12, 70, 450], "bite": [15, 80, 500], "quiet": [20, 150, 600],
	"move": [200, 950, 3000], "start": [8, 60, 550], "litter": [25, 200, 800], "growth": [30, 200, 900],
	"hide": [4000], "feed": [15, 90, 550], "pups_feed": [1600], "stores": [350, 1400],
	"reach": [8, 40, 250], "blight": [40, 250, 1100], "bones": [50, 400, 2000], "reroll": [20, 200, 950],
	"banish": [150, 600, 2400], "luck": [60, 400, 1500], "drop": [30, 200, 800], "unlock": [80, 700, 2700],
	"weapons": [400, 1600, 5000], "forms": [700, 2700, 7000], "gift": [5500],
}
## Old ids that mean the same boost; every other old rank is refunded.
const OLD_TO_NEW := {
	"health": "max_health", "speed": "move_speed", "blight": "growth", "bones": "greed",
	"reroll": "reroll", "banish": "banish", "luck": "luck", "reach": "magnet",
}
## Marks a save whose old Nest has been turned into boosts.
const MIGRATED := "nest_stats"
## Archetypes the Starting Lean upgrade can favour (matches lean.gd).
const ARCHETYPES: Array[String] = ["Rat Wheel", "Great Crow", "Great Bubo", "Maw King", "Living Tide", "Drowned God", "Bell Foundry", "Black Mother", "Hellmouth", "Ossuary Clock", "Plague Ship"]

static func choices_open() -> Array[String]:
	var result := ARCHETYPES.slice(0, 7)
	for i in 4:
		if rank(["unlock_danse", "unlock_hellmouth", "unlock_clock", "unlock_ship"][i]) > 0:
			result.append(ARCHETYPES[i + 7])
	return result
## Key in Run.mode_progress holding the chosen Starting Lean Archetype ("" = none).
const LEAN_KEY := "lean_archetype"


## Ranks a probe or check run is given on top of the save (probe_ranks()).
static var forced := {}
## Archetype forced by --nest-lean=<Archetype> (probe_ranks()).
static var forced_lean := ""
## The last chamber bought this session; the Nest opens centred on it when still held.
static var last_bought := ""


## The Run autoload when mounted (null under autoload-free --script checks).
static func _run() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("Run") if tree != null and tree.root != null else null


static func _progress() -> Dictionary:
	var run := _run()
	if run == null:
		return {}
	var prog: Variant = run.get("mode_progress")
	return prog as Dictionary if prog is Dictionary else {}


static func rank(id: String) -> int:
	var r := maxi(int(_progress().get(id, 0)), int(forced.get(id, 0)))
	return clampi(r, 0, top(id)) if UPGRADES.has(id) else r


static func top(id: String) -> int:
	return (UPGRADES[id][3] as Array).size()


## What the ranks held add: 0.0 at rank 0, so an empty Nest changes nothing.
static func boost(id: String) -> float:
	return float(rank(id)) * float(STEP.get(id, 0.0))


## Seconds between the wounds Recovery heals; 0.0 when it is not bought.
static func recovery_every() -> float:
	return float(RECOVERY[rank("recovery")])


## The price of rank r (0 is the first), to two figures.
static func price(id: String, r: int) -> int:
	var p: Array = PRICE[id]
	var raw: float = float(p[0]) * pow(float(p[1]), r)
	var step: float = pow(10.0, maxf(0.0, floorf(log(raw) / log(10.0) + 0.000001) - 1.0))
	return int(roundf(raw / step) * step)


## A Bone count with commas between thousands, as the Nest prints it: 5,000,000.
static func digits(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


## The next rank's cost, or -1 when it is full.
static func cost(id: String) -> int:
	var r := rank(id)
	return -1 if r >= top(id) else price(id, r)


## True when the tree has opened the upgrade: a root, its parent bought, or a rank
## of its own already held.
static func is_open(id: String) -> bool:
	var p: String = PARENTS.get(id, "")
	return p == "" or rank(p) >= 1 or rank(id) >= 1


static func parent(id: String) -> String:
	return str(PARENTS.get(id, ""))


static func can_buy(id: String) -> bool:
	var c := cost(id)
	var run := _run()
	return c >= 0 and run != null and int(run.get("bones")) >= c and is_open(id)


## Spends the Bones and gives the rank. False when it is full or too dear.
static func buy(id: String) -> bool:
	if not can_buy(id):
		return false
	var run := _run()
	if run == null:
		return false
	run.set("bones", int(run.get("bones")) - cost(id))
	var prog := _progress()
	prog[id] = rank(id) + 1
	if id == "lean" and not prog.has(LEAN_KEY):
		prog[LEAN_KEY] = ARCHETYPES[0]
	last_bought = id
	run.call("save_run")
	return true


## The Archetype favoured by Starting Lean for this Run, or "" at rank 0 / off.
static func chosen_lean() -> String:
	if rank("lean") <= 0:
		return ""
	if forced_lean != "" and ARCHETYPES.has(forced_lean):
		return forced_lean
	var prog := _progress()
	if prog.has(LEAN_KEY):
		var saved := str(prog[LEAN_KEY])
		return saved if choices_open().has(saved) else ""
	return ARCHETYPES[0]


static func set_lean(archetype: String) -> void:
	if archetype != "" and not choices_open().has(archetype):
		return
	forced_lean = ""
	var run := _run()
	if run == null:
		return
	var prog := _progress()
	prog[LEAN_KEY] = archetype
	run.call("save_run")


## Cycles the chosen Starting Lean Archetype through ARCHETYPES and "" (off).
static func cycle_lean(step := 1) -> String:
	var choices: Array[String] = [""]
	choices.append_array(choices_open())
	var idx := choices.find(chosen_lean())
	if idx < 0:
		idx = 0
	var next_pick := choices[posmod(idx + step, choices.size())]
	set_lean(next_pick)
	return next_pick


## What the upgrade does, in one plain line.
static func line(id: String) -> String:
	return str(UPGRADES[id][2])


## Where the next rank takes it, or the last rank's when it is full.
static func numbers(id: String) -> String:
	var l: Array = UPGRADES[id][3]
	return str(l[mini(rank(id), l.size() - 1)])


static func name_of(id: String) -> String:
	return str(UPGRADES[id][1])


static func chamber(id: String) -> String:
	return str(UPGRADES[id][0])


static func ranks_bought() -> int:
	var n := 0
	for id: String in UPGRADES:
		n += rank(id)
	return n


static func ranks_total() -> int:
	var n := 0
	for id: String in UPGRADES:
		n += top(id)
	return n


static func cost_total() -> int:
	var n := 0
	for id: String in UPGRADES:
		for r in top(id):
			n += price(id, r)
	return n


## Once per save: the old Nest's ranks that mean a boost become that boost (as many
## ranks as it has), and every other old rank is paid back at its old price.
static func migrate() -> void:
	var run := _run()
	if run == null:
		return
	var prog := _progress()
	if prog.has(MIGRATED):
		return
	var old := {}
	for id: String in OLD_PRICES:
		if prog.has(id):
			old[id] = int(prog[id])
			prog.erase(id)
	var refund := 0
	for id: String in old:
		var prices: Array = OLD_PRICES[id]
		var held := clampi(int(old[id]), 0, prices.size())
		var kept := 0
		if OLD_TO_NEW.has(id):
			var to: String = OLD_TO_NEW[id]
			kept = mini(held, top(to))
			if kept > 0:
				prog[to] = kept
		for r in range(kept, held):
			refund += int(prices[r])
	run.set("bones", int(run.get("bones")) + refund)
	prog[MIGRATED] = 1
	run.call("save_run")


## Probe and check runs: the ranks --nest= names (full: every rank), else none.
## --nest-lean=<Archetype> chooses the Starting Lean Archetype for the probe.
static func probe_ranks(args: PackedStringArray) -> void:
	var given := ""
	forced_lean = ""
	for a in args:
		if a.begins_with("--nest="):
			given = a.trim_prefix("--nest=")
		elif a.begins_with("--nest-lean="):
			var pick := a.trim_prefix("--nest-lean=")
			if ARCHETYPES.has(pick):
				forced_lean = pick
	forced = {}
	if given == "full":
		for id: String in UPGRADES:
			forced[id] = top(id)
		return
	for part in given.split(",", false):
		var kv := part.split(":")
		if UPGRADES.has(kv[0]):
			forced[kv[0]] = clampi(int(kv[1]) if kv.size() > 1 else top(kv[0]), 0, top(kv[0]))
