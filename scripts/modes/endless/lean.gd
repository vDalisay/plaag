extends RefCounted
## What this run favours, and never says. Two families come more often and one
## less, rolled from the seed; the General ones belong to every run alike and are
## neither. What the player takes in the street (a Landmark, an Altar, a Trophy)
## pulls its family a little further for the rest of the run.

const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")

const LIKED := Vector2(1.5, 1.8)
const SPARED := Vector2(0.4, 0.7)
const LEAST := 0.4
const MOST := 2.6
const GENERAL := "General"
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


func roll(catalog: Dictionary, town_seed: int) -> void:
	families.clear()
	rolled.clear()
	pulled.clear()
	for perk: PerkDef in catalog.values():
		if perk.archetype != GENERAL and not families.has(perk.archetype):
			families.append(perk.archetype)
	families.sort()
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([town_seed, "lean"])
	var order := families.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var other: String = order[i]
		order[i] = order[j]
		order[j] = other
	liked.assign(order.slice(0, 2))
	spared = order[-1] if order.size() > 2 else ""
	for family in liked:
		rolled[family] = dice.randf_range(LIKED.x, LIKED.y)
	if spared != "":
		rolled[spared] = dice.randf_range(SPARED.x, SPARED.y)
	# The Nest's Starting Lean: pulls the chosen Archetype into the favoured pair
	# and raises its starting weight; does nothing at rank 0.
	var chosen := Nest.chosen_lean()
	if chosen != "" and families.has(chosen):
		if spared == chosen:
			rolled.erase(spared)
			spared = ""
		if liked.has(chosen):
			liked.erase(chosen)
		elif liked.size() >= 2:
			var dropped: String = liked.pop_back()
			rolled.erase(dropped)
		liked.insert(0, chosen)
		rolled[chosen] = clampf(LIKED.y + Nest.boost("lean"), LIKED.x, MOST)


func of(family: String) -> float:
	return clampf(float(rolled.get(family, 1.0)) * float(pulled.get(family, 1.0)), LEAST, MOST)


func pull(family: String, by: float) -> void:
	if family != GENERAL and family != "":
		pulled[family] = float(pulled.get(family, 1.0)) * by


func band(kind: String) -> float:
	return sqrt(of(BANDS.get(kind, GENERAL)))


## The streets this run is built of: a liked family's own twice over, from
## whichever Area's streets `all` are.
func streets(all: Array) -> Array:
	var out := all.duplicate()
	for family in liked:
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
