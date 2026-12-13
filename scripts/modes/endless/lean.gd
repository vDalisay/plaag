extends RefCounted
## Street and band flavour stays tied to the original five environments.
const Abominations := preload("res://scripts/modes/endless/abominations.gd")
const CLIMATE := {"Rat Wheel":"Frenzy", "Great Crow":"Carrion", "Great Bubo":"Contagion",
	"Maw King":"Glutton", "Living Tide":"Brood", "Drowned God":"Contagion",
	"Black Mother":"Brood", "Rat King":"Frenzy",
	"Bone Wyrm":"Contagion", "Pale Rider":"Carrion",
	# A carried Lean can still name these streets.
	"Bell Foundry":"Carrion", "Hellmouth":"Glutton", "Ossuary Clock":"Frenzy", "Plague Ship":"Carrion"}
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")

const LIKED := Vector2(1.5, 1.8)
const SPARED := Vector2(0.4, 0.7)
const LEAST := 0.4
const MOST := 3.5
const GENERAL := "Colony"
## A family's people come out more often where the run leans its way.
const BANDS := {
	"market": "Brood", "pilgrims": "Contagion", "flagellants": "Carrion", "mob": "Frenzy", "guards": "Glutton",
	"dockers": "Brood", "fishwives": "Contagion", "sailors": "Frenzy", "press_gang": "Frenzy",
	"harbour_watch": "Glutton", "harbour_pikemen": "Glutton", "harbour_wardens": "Glutton",
	"corpse_bearers": "Brood", "gravediggers": "Frenzy", "mattock_men": "Frenzy",
	"pit_watch": "Glutton", "pyre_keepers": "Glutton", "pit_wardens": "Glutton",
	"peasants": "Brood", "shepherds": "Carrion",
	"pitchfork_levy": "Frenzy", "reapers": "Frenzy",
	"flail_men": "Glutton", "harvest_reapers": "Frenzy", "shire_muster": "Glutton",
}
## And its streets stand more often.
const STREETS := {"Brood": "alley", "Carrion": "churchyard", "Contagion": "riverside", "Frenzy": "market", "Glutton": "granary"}
## The same in the Harbour's streets (areas.gd HARBOUR_STREETS).
const HARBOUR_STREETS := {"Brood": "net_lofts", "Carrion": "fish_market", "Contagion": "wharf", "Frenzy": "quay", "Glutton": "warehouses"}
## The same in the Plague Pits' streets (areas.gd PITS_STREETS).
const PITS_STREETS := {"Brood": "charnel_row", "Carrion": "great_pit", "Contagion": "pest_house", "Frenzy": "pyre_ground", "Glutton": "dead_carts"}
## The same in the Countryside's streets (areas.gd COUNTRYSIDE_STREETS).
const COUNTRYSIDE_STREETS := {"Brood": "farmstead", "Carrion": "crossroads", "Contagion": "shrine", "Frenzy": "stubble", "Glutton": "mill"}
const ABBEY_STREETS := {"Brood": "cloister", "Carrion": "ossuary", "Contagion": "scriptorium", "Frenzy": "nave", "Glutton": "refectory"}

var families: Array[String] = []
var liked: Array[String] = []
var spared := ""
var rolled := {}
var pulled := {}
var taken := {}


func roll(_catalog: Dictionary, town_seed: int) -> void:
	families.clear()
	rolled.clear()
	pulled.clear()
	families.assign(Abominations.OFFERED.keys())
	families.sort()
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([town_seed, "lean"])
	var order := families.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var other: String = order[i]
		order[i] = order[j]
		order[j] = other
	liked.assign(order.slice(0, 3))
	spared = ""
	var chosen := Nest.chosen_lean()
	if families.has(chosen):
		liked.erase(chosen)
		liked.push_front(chosen)
		liked.resize(3)
	for family in liked:
		rolled[family] = dice.randf_range(LIKED.x, LIKED.y) * (1.0 + Nest.boost("lean") if family == chosen else 1.0)
	taken.clear()


## Perks taken affect later hands only. The world keeps its own Lean.
func perk_weight(family: String) -> float:
	var start := Nest.boost("lean") if family == Nest.chosen_lean() else 0.0
	return minf(3.0, 1.0 + start + 0.35 * int(taken.get(family, 0)))


func take(p: PerkDef) -> void:
	if p.ring > 0:
		taken[p.source] = int(taken.get(p.source, 0)) + 1


func of(family: String) -> float:
	return clampf(float(rolled.get(family, 1.0)) * float(pulled.get(family, 1.0)), LEAST, MOST)


func pull(family: String, by: float) -> void:
	if family != GENERAL and family != "":
		pulled[family] = float(pulled.get(family, 1.0)) * by


func band(kind: String) -> float:
	for family in liked:
		if CLIMATE[family] == BANDS.get(kind, GENERAL):
			return sqrt(of(family))
	return 1.0


## The streets this run is built of: a liked family's own twice over, from
## whichever Area's streets `all` are.
func streets(all: Array) -> Array:
	var out := all.duplicate()
	for source in liked:
		var family: String = CLIMATE[source]
		if STREETS.has(family) and all.has(STREETS[family]):
			out.append(STREETS[family])
		elif HARBOUR_STREETS.has(family) and all.has(HARBOUR_STREETS[family]):
			out.append(HARBOUR_STREETS[family])
		elif PITS_STREETS.has(family) and all.has(PITS_STREETS[family]):
			out.append(PITS_STREETS[family])
		elif COUNTRYSIDE_STREETS.has(family) and all.has(COUNTRYSIDE_STREETS[family]):
			out.append(COUNTRYSIDE_STREETS[family])
		elif ABBEY_STREETS.has(family) and all.has(ABBEY_STREETS[family]):
			out.append(ABBEY_STREETS[family])
	return out


## One of `among`, where the lean is felt but never decides.
func draw(dice: RandomNumberGenerator, among: Array) -> String:
	var total := 0.0
	for family: String in among:
		total += sqrt(of(family))
	var at := dice.randf() * total
	for family: String in among:
		at -= sqrt(of(family))
		if at <= 0.0:
			return family
	return among[-1] if among.size() else ""
