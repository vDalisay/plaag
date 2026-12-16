extends RefCounted
## Snapshot the attacker now. A wound can outlive its owner and its street.
const Titles := preload("res://scripts/modes/endless/bosses/boss_titles.gd")
const SOURCES := {
	"butcher_chop": "Butcher", "leper_embrace": "Leper", "sexton_coffin": "Sexton",
	"bear_maul": "Bear", "bear_rush": "Bear",
	"manticore_spines": "Manticore", "manticore_pounce": "Manticore", "knight_thrust": "Knight",
	"torchbearer_hurl": "Torchbearer",
	"executioner_arc": "executioner", "axe": "executioner", "butcher_charge": "Butcher",
	"knight_arc": "Knight", "arrow": "archer", "Siege Cow": "caffa", "Siege of Caffa": "caffa",
	"the Siege of Caffa": "caffa", "The Siege of Caffa": "caffa", "trap or cat": "cat",
	"rage_sweep": "catcher", "cave_in": "gravedigger_captain", "net": "net_caster",
	"smoke": "fumigator", "rat_knotter_snatch": "rat_knotter", "chain": "inquisitor",
	"boulder": "trebuchet", "barrel": "trebuchet", "hive": "trebuchet",
}
const NAMES := {
	"Bear": "the Starving Bear", "Manticore": "the Manticore",
	"harbour_watch": "a guard of the Harbour Watch", "sailors": "a sailor", "press_gang": "the Press Gang",
	"harbour_pikemen": "a Harbour pikeman", "harbour_wardens": "a Harbour warden",
	"gravediggers": "a gravedigger", "pit_watch": "a guard of the Pit Watch", "mattock_men": "a mattock man",
	"pyre_keepers": "a pyre keeper", "pit_wardens": "a pit warden", "pitchfork_levy": "the Pitchfork Levy",
	"peasants": "a peasant", "reapers": "a reaper", "harvest_reapers": "a harvest reaper", "flail_men": "a flail man",
	"shire_muster": "the Shire Muster", "monks": "a monk", "lay_brothers": "a lay brother",
	"abbey_guard": "an Abbey guard", "keepers": "a keeper of the rite", "rat": "a rival rat",
	"Town Watch": "the Town Watch", "Harbour Watch": "the Harbour Watch", "Abbey Guard": "an Abbey guard",
	"Gravedigger": "a gravedigger", "Reaper": "a reaper",
	"archer": "an archer of the Watch", "caffa": "the Siege of Caffa",
	"guards": "a guard of the Watch", "patrol": "a lone guard", "pikemen": "a pikeman",
	"men_at_arms": "a man-at-arms", "firewatch": "the Fire Watch", "retinue": "a bodyguard",
	"trebuchet": "a Trebuchet", "fire": "fire", "guardian": "a Chest guardian",
	"Blazing Star": "the Blazing Star", "Wild Hunt": "the Wild Hunt", "feral_cat": "a feral cat",
	"reaper scythe": "a reaper", "Church light": "the Church", "armed jab": "a guard",
	"impact": "a crushing blow", "": "the town", "kick": "a guard", "Houndmaster": "Cerberus",
}


static func record(attack: String, source: Variant) -> Dictionary:
	var id: String = SOURCES.get(attack, attack)
	var label := ""
	var actor := 0
	if source is String:
		id = source
	elif source is Node:
		actor = source.get_instance_id()
		if source is Townsperson:
			id = "resident"
		elif source.get("band") != null:
			id = "patrol" if source.band.patrol else source.band.kind
			if id == "elite":
				# An Anointed's second move still belongs to the original wearer.
				id = source.band.company.kind
		else:
			if source.get("kind") != null:
				id = source.kind
			elif source.get("raid") != null:
				id = source.raid.kind
			label = Titles.of(source, id)
			if source.has_meta("journeyman"):
				id = "journeyman_" + id
				label = "a " + label
	if label == "":
		label = NAMES.get(id, Titles.TITLES.get(id, "the " + id if id == id.capitalize() else "a " + id.replace("_", " ")))
	if label.begins_with("The "):
		label = "the " + label.substr(4)
	return {"id": id, "actor": actor, "attack": attack, "name": label}
