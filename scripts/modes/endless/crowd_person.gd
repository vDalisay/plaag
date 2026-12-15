extends StreetWalker
## One of the Crowd: a place, an Infection and what they are doing. The Crowd
## moves and draws them all, and calls the same node back for someone new.

const ElitePlay := preload("res://scripts/modes/endless/elites/play.gd")
const CrowdInfection := preload("res://scripts/modes/endless/crowd_infection.gd")
## Villager roles whose hands are full: they never fight and flee sooner, farther and faster.
const FLEEING_ROLES := ["baker", "water_carrier", "washerwoman", "market_seller", "abbey_nun"]
## Band kinds that keep their own fight/march behaviour even when wearing stand-in villager roles.
const NON_FLEEING_KINDS := ["elite", "keepers", "peasants", "pitchfork_levy", "flail_men", "shire_muster", "shepherds"]
## The fields of every tick are native (native/src/street_walk.h): velocity, order,
## state, held, side, task (what they are after), wait (left of what they are doing),
## cooldown, touch_left (until they can hurt the Lead Rat by touch again), warned
## (shout mark left), field_left (following the streets instead of a straight line),
## detour_left, still and mark (since and where they last made headway), tries, perch
## (drawn so far from where they are: on a roof), yaw, size, seed_value, flight and
## flown (thrown: how long in the air, and since when on the Crowd's clock), bitten_at
## (when their Infection began), inward, fallen, role, prop and kind (their Band's).
##
## Also native are slot, spot, detour, may_fight, blind_left, flee_wait (a separate
## timer for fleeing roles), held_xf and held_pose (negative when the holder draws).
## MARCH in a column, MILL in a market, PANIC away, CHARGE at rats, STRIKE with a
## telegraph, SWING at followers, JAB at the Lead Rat by touch, REEL from a Surge,
## ALARM seeing a neighbour run, ARM picking something up, SHELTER running for a
## door, STEP through one, ESCORT round an Exterminator, POST where their Band's
## host puts them (archers, an engine's crew).
enum { AWAY, MARCH, MILL, PANIC, CHARGE, STRIKE, SWING, JAB, REEL, ALARM, ARM, SHELTER, STEP, ESCORT, POST }
## What someone hostile is after.
enum { NOTHING, RATS, LEAD, LINE, FLANK }

var ticket := 0  # order of the current admission, including returns from indoors
var infection := CrowdInfection.new()
var band: RefCounted:
	set(value):
		band = value
		kind = value.kind if value else ""
var aim := Vector3.ZERO         # what they swing at
var door: House                 # on their way in or out
var hidden_left := 0.0          # indoors until
var dropped_prop := ""          # weapon dropped while blinded


func _init() -> void:
	meter = infection
	infection.name = "Infection"
	add_child(infection)


## Use the same place as the figure, including archers on roofs and people carried away.
func number_anchor(height: float) -> Vector3:
	if state == AWAY:
		return Vector3.INF  # Indoors or back in the pool.
	var feet := held_xf.origin if held and held_pose >= 0 else global_position + perch
	if kind == "elite" and band.company:
		return ElitePlay.head_anchor(feet, band.company.kind, band.company.anointed)
	return feet + Vector3.UP * height


func fleeing_role() -> bool:
	return not may_fight


func hostile() -> bool:
	return may_fight and task != NOTHING
