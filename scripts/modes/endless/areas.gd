extends RefCounted
## The Road of Areas (docs/plan/contrast-and-pressure.md, Decisions 9, 13, 14, 15;
## GLOSSARY.md: Area): one ordered table of the built Areas and their difficulty
## step. Until the Plague Pits and the Countryside are built, the road runs:
##   1. The Town     (reliquary_end; Piper, Rat Catcher; step 0)
##   2. The Harbour  (bell_end; Plague Doctor, Executioner; step 1)
##   3. The Abbey    (archangel; no Exterminators; step 2 — end of the road)
##
## Harbour and Abbey use the town's ground, building kit and townsfolk as stand-ins
## until their own art is cut. Changing an Area's Exterminators, kit, townsfolk or
## end boss is a one-line edit in ROAD below.

## Per-Area difficulty step multipliers applied as pow(step_mult, area.step):
##   step 0 (Town):    health x1.00, damage x1.00, pressure x1.00
##   step 1 (Harbour): health x1.35, damage x1.15, pressure x1.20
##   step 2 (Abbey):   health x1.82, damage x1.32, pressure x1.44
const HEALTH_STEP := 1.35
const DAMAGE_STEP := 1.15
const PRESSURE_STEP := 1.20

const TOWN_STREETS: Array[String] = [
	"alley", "market", "churchyard", "riverside", "merchant_row",
	"square", "well", "chapel", "granary",
]

const ROAD: Array[Dictionary] = [
	{
		"id": "town",
		"name": "The Town",
		"ground_kit": "town",
		"building_kit": "town",
		"streets": TOWN_STREETS,
		"townsfolk": "town",
		"exterminators": ["piper", "catcher"],
		"end_boss": "reliquary_end",
		"end_boss_title": "The Reliquary",
		"step": 0,
	},
	{
		"id": "harbour",
		"name": "The Harbour",
		"ground_kit": "town",       # stand-in; Harbour art needed
		"building_kit": "town",     # stand-in; Harbour art needed
		"streets": TOWN_STREETS,
		"townsfolk": "town",        # stand-in; Harbour townsfolk art needed
		"exterminators": ["doctor", "executioner"],
		"end_boss": "bell_end",
		"end_boss_title": "The Bell of Saint Roch",
		"step": 1,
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
		"step": 2,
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


static func next_of(id: String) -> String:
	var idx: int = index_of(id)
	if idx < 0 or idx + 1 >= ROAD.size():
		return ""
	return str(ROAD[idx + 1]["id"])


static func is_last(id: String) -> bool:
	var idx: int = index_of(id)
	return idx >= 0 and idx == ROAD.size() - 1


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
