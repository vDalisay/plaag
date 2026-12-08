extends RefCounted
## The Road of Areas (docs/plan/contrast-and-pressure.md, Decisions 9, 13, 14, 15;
## GLOSSARY.md: Area): one table of the built Areas and their difficulty step.
## The whole road runs the town, the Harbour, the Plague Pits, the Countryside and
## the Abbey (step 0 to 4). Walk on never skips ahead (the user, 2026-12-08): an
## Area's "next" is the next Area only once that one is built, and until then its
## end boss offers only End here. Today the town walks on to the Harbour, and the
## Harbour ends the road; the Plague Pits (--area=pits) and the Abbey (--area=abbey)
## are reached by flag until their streets and end bosses exist.
##   The Town        (reliquary_end; all four of today's Exterminators; step 0)
##   The Harbour     (bell_end; the Quarantine Master and the Net-Caster, with the
##                    town's four standing in until they are built; step 1)
##   The Plague Pits (bell_end standing in for the Inquisitor; the Fumigator, the
##                    Gravedigger Captain and the Bone-Burner, with the town's four
##                    standing in until they are built; step 2)
##   The Countryside (bell_end standing in for the Cherub; the Field-Burner, the
##                    Mother of Cats and the Rat-Knotter, with the town's four
##                    standing in until they are built; step 3)
##   The Abbey       (archangel; no Exterminators, the Church hunts; step 4)
##
## The Harbour has its own streets and ground (harbour_chunk.gd) and dresses the
## town's buildings. The Plague Pits, the Countryside and the Abbey use the town's ground
## and building kit as stand-ins until their own art is cut. Changing an Area's
## Exterminators, kit, townsfolk, end boss or next Area is a one-line edit in ROAD below.

## Per-Area difficulty step multipliers applied as pow(step_mult, area.step):
##   step 0 (Town):        health x1.00, damage x1.00, pressure x1.00
##   step 1 (Harbour):     health x1.35, damage x1.15, pressure x1.20
##   step 2 (Plague Pits): health x1.82, damage x1.32, pressure x1.44
##   step 3 (Countryside): health x2.46, damage x1.52, pressure x1.73
##   step 4 (Abbey):       health x3.32, damage x1.75, pressure x2.07
const HEALTH_STEP := 1.35
const DAMAGE_STEP := 1.15
const PRESSURE_STEP := 1.20

const TOWN_STREETS: Array[String] = [
	"alley", "market", "churchyard", "riverside", "merchant_row",
	"square", "well", "chapel", "granary",
]

## The Harbour's own streets (scripts/town/harbour_chunk.gd): quays along open
## water, a timber wharf with a cog moored, warehouses with their crane, a
## boatyard, the fish market by the tavern, the net lofts and the chandler's,
## and the harbour square where a basin ends.
const HARBOUR_STREETS: Array[String] = [
	"quay", "wharf", "warehouses", "boatyard", "fish_market", "net_lofts", "harbour_square",
]

## The Plague Pits' own streets (scripts/town/pits_chunk.gd): lime pits and the
## gravediggers' yard, the great pit, the pyre ground, the charnel row, the
## dead-carts' lane, the pest-house and its graves, and the pits' square with
## its trenches, the great pyre, the gibbet and the bell.
const PITS_STREETS: Array[String] = [
	"lime_pits", "great_pit", "pyre_ground", "charnel_row", "dead_carts", "pest_house", "pits_square",
]

## The Countryside's own streets (scripts/town/field_chunk.gd), each a field
## behind its hedge on the road to the Abbey: stubble with its stooks and the
## corn not yet reaped, ploughland with the plough left in it, the sheepfold,
## the farmstead, the orchard, the mill on its pond and race, the wayside
## shrine, and the crossroads with its hollow lane and gibbet. Village greens
## stand among them where the lattice puts them.
const COUNTRYSIDE_STREETS: Array[String] = [
	"stubble", "ploughed", "sheepfold", "farmstead", "orchard", "mill", "shrine", "crossroads",
]

const ROAD: Array[Dictionary] = [
	{
		"id": "town",
		"name": "The Town",
		"ground_kit": "town",
		"building_kit": "town",
		"streets": TOWN_STREETS,
		"townsfolk": "town",
		"exterminators": ["piper", "catcher", "doctor", "executioner"],
		"end_boss": "reliquary_end",
		"end_boss_title": "The Reliquary",
		"step": 0,
		"next": "harbour",
	},
	{
		"id": "harbour",
		"name": "The Harbour",
		"ground_kit": "harbour",    # quays, basins, moles (harbour_chunk.gd)
		"building_kit": "town",     # the town's kit buildings, dressed as warehouses, lofts, a tavern
		"streets": HARBOUR_STREETS,
		"townsfolk": "harbour",    # Dockers, Sailors, Fishwives, the Harbour Watch (town figures stand in)
		# The Harbour's own Exterminators (quarantine_master.gd, net_caster.gd).
		"exterminators": ["quarantine_master", "net_caster"],
		"end_boss": "bell_end",
		"end_boss_title": "The Bell of Saint Roch",
		"step": 1,
		"next": "",                 # the Plague Pits, once built
	},
	{
		"id": "pits",
		"name": "The Plague Pits",
		"ground_kit": "pits",       # open pits, pyres, graves (pits_chunk.gd)
		"building_kit": "town",     # stand-in; Plague Pits art needed
		"streets": PITS_STREETS,
		"townsfolk": "pits",        # Corpse-bearers, Gravediggers, Flagellants, the Pit Watch (town figures stand in)
		# Stand-ins: the Fumigator, the Gravedigger Captain and the Bone-Burner replace these when built.
		"exterminators": ["fumigator", "gravedigger_captain", "bone_burner"],
		# Stand-in: the Inquisitor replaces this when built.
		"end_boss": "bell_end",
		"end_boss_title": "The Bell of Saint Roch",
		"step": 2,
		"next": "",                 # the Countryside, once built
	},
	{
		"id": "countryside",
		"name": "The Countryside",
		"ground_kit": "fields",     # fields, hedges, the road to the Abbey (field_chunk.gd)
		"building_kit": "town",     # stand-in; Countryside art needed
		"streets": COUNTRYSIDE_STREETS,
		"townsfolk": "countryside", # Peasants, Reapers, Shepherds with dogs, Pilgrims (town figures & hound stand in)
		# Stand-ins: the Field-Burner, the Mother of Cats and the Rat-Knotter replace these when built.
		"exterminators": ["field_burner", "mother_of_cats", "rat_knotter"],
		# Stand-in: the Cherub replaces this when built.
		"end_boss": "bell_end",
		"end_boss_title": "The Bell of Saint Roch",
		"step": 3,
		"next": "",                 # the Abbey, once built
	},
	{
		"id": "abbey",
		"name": "The Abbey",
		"ground_kit": "town",       # stand-in; Abbey art needed
		"building_kit": "town",     # stand-in; Abbey art needed
		"streets": TOWN_STREETS,
		"townsfolk": "town",        # stand-in; Abbey townsfolk art needed
		"exterminators": [],
		"end_boss": "archangel",
		"end_boss_title": "The Archangel",
		"step": 4,
		"next": "",                 # the end of the road
	},
]


static func first_id() -> String:
	return str(ROAD[0]["id"])


static func ids() -> Array[String]:
	var out: Array[String] = []
	for entry: Dictionary in ROAD:
		out.append(str(entry["id"]))
	return out


static func index_of(id: String) -> int:
	for i in ROAD.size():
		if str(ROAD[i]["id"]) == id:
			return i
	return -1


static func has_id(id: String) -> bool:
	return index_of(id) >= 0


static func of(id: String) -> Dictionary:
	var idx: int = index_of(id)
	return ROAD[idx] if idx >= 0 else ROAD[0]


static func name_of(id: String) -> String:
	var idx: int = index_of(id)
	return str(ROAD[idx]["name"]) if idx >= 0 else ""


## The Area Walk on leads to from `id`, or "" when its end boss offers only End here.
static func next_of(id: String) -> String:
	var idx: int = index_of(id)
	if idx < 0:
		return ""
	var nxt := str(ROAD[idx].get("next", ""))
	return nxt if has_id(nxt) else ""


static func is_last(id: String) -> bool:
	return has_id(id) and next_of(id) == ""


static func step_of(id: String) -> int:
	return int(of(id)["step"])


static func exterminators_of(id: String) -> Array[String]:
	var raw: Variant = of(id).get("exterminators", [])
	var out: Array[String] = []
	if raw is Array:
		for item: Variant in raw as Array:
			out.append(str(item))
	return out


static func streets_of(id: String) -> Array[String]:
	var raw: Variant = of(id).get("streets", TOWN_STREETS)
	var out: Array[String] = []
	if raw is Array:
		for item: Variant in raw as Array:
			out.append(str(item))
	return out if not out.is_empty() else TOWN_STREETS.duplicate()


## Whose streets and ground an Area is built of: "town" or "harbour".
static func ground_kit_of(id: String) -> String:
	return str(of(id).get("ground_kit", "town"))


static func end_boss_of(id: String) -> String:
	return str(of(id)["end_boss"])


static func end_boss_title_of(id: String) -> String:
	return str(of(id)["end_boss_title"])


static func health_mult(id: String) -> float:
	return pow(HEALTH_STEP, float(step_of(id)))


static func damage_mult(id: String) -> float:
	return pow(DAMAGE_STEP, float(step_of(id)))


static func pressure_mult(id: String) -> float:
	return pow(PRESSURE_STEP, float(step_of(id)))


## Returns whichever of `a` and `b` lies further along the road ("" if neither is valid).
static func further(a: String, b: String) -> String:
	var ia: int = index_of(a)
	var ib: int = index_of(b)
	if ia < 0 and ib < 0:
		return ""
	return a if ia >= ib else b


## Parses `--area=<id>` from user command-line arguments; returns "" when absent or unknown.
static func from_args(args: PackedStringArray) -> String:
	for raw_arg: String in args:
		if raw_arg.begins_with("--area="):
			var candidate: String = raw_arg.trim_prefix("--area=").strip_edges().to_lower()
			if has_id(candidate):
				return candidate
	return ""
