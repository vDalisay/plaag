extends RefCounted

## Each row pairs the capped Perks of two Evolutions: [a, b, title, text]. Its key
## is the form it wakes, and a form with several pairs adds rows with a suffix:
## `form`, `form:2`, `form:3`. The first row of a form is its own name everywhere
## else (plate, probe, dev menu). Order breaks simultaneous ties. An acquired
## Abomination belongs to the Round until it ends. Two rows with the same Perks the
## other way round wake the form of whichever row names first the Evolution that
## came first. A row whose Perk does not exist is left out.
const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")
const WEAPONS := ["lash", "mortar", "march", "runner", "pox", "deep", "press", "cannibal", "pounce", "crow_call", "crow_peck"]
const TIDE_TEXT := "The whole Colony rears into a breaking wave. It carries the Crowd, and each kill under its breaking lip births a Pup. The more rats, the greater the wave. Surge throws it."
const GREAT_CROW_TEXT := "The Murder gathers into one Great Crow wheeling over the Lead Rat. It grows with the dead until its wings black the page out. Surge sends it diving down the street, carrying the Crowd along its line."
const PAIRS := {
	"maw": ["cannibal", "pounce", "The Maw King", "The Colony feeds one enormous Lead Rat. He leaps, sweeps, bellows and brings his supper back up."],
	"rat_wheel": ["lash", "runner", "The Rat Wheel", "The flails knot into two rolling wheels. Every Adult adds weight to their Bites."],
	"hellmouth": ["mortar", "runner", "The Hellmouth", "A jaw opens in the street and comes after you. Tongues of rats drag the Crowd in, and every death it feeds on comes back up as charging Pups."],
	"danse": ["march", "runner", "The Black Mother", "Her young follow in a herd. The fallen are born among them. Each kill they make births two Pups."],
	"foundry": ["lash", "mortar", "The Bell Foundry", "A swinging bell tolls graves open under the Crowd. Every grave winds it faster."],
	"clock": ["lash", "march", "The Ossuary Clock", "Two hands of bone sweep the street. Every twelfth strike deals sixteenfold Infection. Twelve Dark Young then strike around the dial. Their kills widen the remaining blows."],
	"ship": ["mortar", "march", "The Plague Ship", "A galley sails the streets on a tide of rats, and the Lead Rat has the helm. It rams what stands in its way. Surge is full ahead, and letting go drops the anchor."],
	"great_bubo": ["pox", "lash", "The Great Bubo", "A mother sore beats under the cobbles. Every beat splits what is ripe, and every burst seeds two more. Boils split the roofs, and the sick swell and burst."],
	"great_bubo:2": ["pox", "mortar", "The Great Bubo", "A mother sore beats under the cobbles. Every beat splits what is ripe, and every burst seeds two more. Boils split the roofs, and the sick swell and burst."],
	"great_bubo:3": ["pox", "march", "The Great Bubo", "A mother sore beats under the cobbles. Every beat splits what is ripe, and every burst seeds two more. Boils split the roofs, and the sick swell and burst."],
	"great_bubo:4": ["pox", "runner", "The Great Bubo", "A mother sore beats under the cobbles. Every beat splits what is ripe, and every burst seeds two more. Boils split the roofs, and the sick swell and burst."],
	"great_bubo:5": ["pox", "deep", "The Great Bubo", "A mother sore beats under the cobbles. Every beat splits what is ripe, and every burst seeds two more. Boils split the roofs, and the sick swell and burst."],
	"drowned": ["deep", "lash", "The Drowned God", "The street sinks into black water. Limbs slam in lines, sweep crowds and wring houses. Those its eye rests on walk in by themselves."],
	"drowned:2": ["deep", "mortar", "The Drowned God", "The street sinks into black water. Limbs slam in lines, sweep crowds and wring houses. Those its eye rests on walk in by themselves."],
	"drowned:3": ["deep", "march", "The Drowned God", "The street sinks into black water. Limbs slam in lines, sweep crowds and wring houses. Those its eye rests on walk in by themselves."],
	"drowned:4": ["deep", "runner", "The Drowned God", "The street sinks into black water. Limbs slam in lines, sweep crowds and wring houses. Those its eye rests on walk in by themselves."],
	"drowned:5": ["deep", "pox", "The Drowned God", "The street sinks into black water. Limbs slam in lines, sweep crowds and wring houses. Those its eye rests on walk in by themselves."],
	"tide": ["press", "lash", "The Living Tide", TIDE_TEXT],
	"tide:2": ["press", "mortar", "The Living Tide", TIDE_TEXT],
	"tide:3": ["press", "march", "The Living Tide", TIDE_TEXT],
	"tide:4": ["press", "runner", "The Living Tide", TIDE_TEXT],
	"tide:5": ["press", "pox", "The Living Tide", TIDE_TEXT],
	"tide:6": ["press", "deep", "The Living Tide", TIDE_TEXT],
	"great_crow": ["crow_call", "crow_peck", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:2": ["crow_call", "deep", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:3": ["crow_call", "march", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:4": ["crow_call", "pox", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:5": ["crow_call", "mortar", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:6": ["crow_peck", "deep", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:7": ["crow_peck", "march", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:8": ["crow_peck", "pox", "The Great Crow", GREAT_CROW_TEXT],
	"great_crow:9": ["crow_peck", "lash", "The Great Crow", GREAT_CROW_TEXT],
}

static func form_of(key: String) -> String:
	return key.get_slice(":", 0)

static func forms() -> Array:
	return PAIRS.keys().filter(func(key: String) -> bool: return not ":" in key)

## The rows whose Perks exist and whose form is open in the Arsenal.
static func rows(catalog: Dictionary) -> Array:
	return PAIRS.keys().filter(func(key: String) -> bool: return catalog.has(PAIRS[key][0]) and catalog.has(PAIRS[key][1]) and Arsenal.open(form_of(key)))

## The weapons whose last ingredient would wake an Abomination now.
static func branches(catalog: Dictionary, held: Dictionary) -> Dictionary:
	var out := {}
	for key: String in rows(catalog):
		var a: PerkDef = catalog[PAIRS[key][0]]
		var b: PerkDef = catalog[PAIRS[key][1]]
		if a.awake(held) != b.awake(held):
			out[b.id if a.awake(held) else a.id] = true
	return out

static func wakes(catalog: Dictionary, held: Dictionary) -> bool:
	return rows(catalog).any(func(key: String) -> bool: return catalog[PAIRS[key][0]].awake(held) and catalog[PAIRS[key][1]].awake(held))

## False for a row that its twin, the same two Perks the other way round, beats.
static func _leads(key: String, catalog: Dictionary, held: Dictionary, order: Array) -> bool:
	var a: String = PAIRS[key][0]
	var b: String = PAIRS[key][1]
	var open_rows: Array = rows(catalog)
	if not open_rows.any(func(other: String) -> bool: return PAIRS[other][0] == b and PAIRS[other][1] == a):
		return true
	if catalog[a].awake(held) and catalog[b].awake(held):
		return order.find(a) <= order.find(b)
	return not catalog[b].awake(held)

## Pure picker/HUD query. The per-ingredient counts are clamped to the recipe.
## Each Abomination row counts completed Evolutions; locked means another won.
## `order` lists the Evolutions as they awoke.
static func progress(id: String, catalog: Dictionary, recipes: Dictionary, held: Dictionary, winner := "", order := []) -> Dictionary:
	# Of a Perk's recipes, one already awake, else the one it is nearest to.
	var recipe := PerkDef.recipe_in(recipes, id, held, true)
	if not recipe:
		return {}
	var paths := []
	for key: String in rows(catalog):
		var pair: Array = PAIRS[key]
		if recipe.id != pair[0] and recipe.id != pair[1] or not _leads(key, catalog, held, order):
			continue
		var first: PerkDef = catalog[pair[0]]
		var second: PerkDef = catalog[pair[1]]
		var form := form_of(key)
		paths.append({"id": form, "title": pair[2], "text": pair[3], "evolutions": [first.evolution, second.evolution],
			"have": int(first.awake(held)) + int(second.awake(held)), "need": 2, "locked": winner != "" and winner != form})
	return {"id": recipe.id, "title": recipe.evolution, "text": recipe.evolved_text,
		"base": clampi(int(held.get(recipe.id, 0)), 0, recipe.max_stacks), "need": recipe.max_stacks,
		"partner": recipe.partner, "partner_held": int(held.get(recipe.partner, 0)) > 0, "awake": recipe.awake(held), "abominations": paths}
