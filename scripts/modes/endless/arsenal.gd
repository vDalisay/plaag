## The Arsenal (Decision 9): what starts open in a new Run and what must first
## be bought in the Nest. One place answers open(id) for the Perk dealer,
## abominations.gd, movement.gd and finds.gd.
##
## Normal play reads Nest.rank() on the player's save (existing saves keep their
## Bones and start with the base set). Probe and check runs (--endless-probe,
## --endless-check) open the whole arsenal by default so existing checks and
## films keep working, unless --arsenal=base is passed. --nest=full buys every
## Nest rank and therefore opens everything too.
extends RefCounted

const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")

## Base-set Abominations (open from the start).
const BASE_ABOMINATIONS: Array[String] = ["rat_wheel", "maw", "great_bubo", "tide", "drowned", "foundry"]
## Locked Abominations (the Black Mother first in the Nest's Ossuary).
const LOCKED_ABOMINATIONS: Array[String] = ["danse", "hellmouth", "clock", "ship", "great_crow"]
## Base-set Movement moves (open from the start).
const BASE_MOVES: Array[String] = ["scurry", "swing", "leap"]
## Locked Movement moves.
const LOCKED_MOVES: Array[String] = ["burrow", "rooftop", "swap"]
## Locked Breed Perks (breeds.gd).
const LOCKED_BREEDS: Array[String] = ["bloaters", "plague_bearers", "sewer_brutes", "runners"]
## Locked rare Perks (hardest to read on a first Run).
const LOCKED_RARES: Array[String] = ["glass", "rib", "knot", "tally"]

## Item id -> Nest upgrade id that opens it.
const LOCKS := {
	"danse": "unlock_danse",
	"hellmouth": "unlock_hellmouth",
	"clock": "unlock_clock",
	"ship": "unlock_ship",
	"great_crow": "unlock_great_crow",
	"burrow": "unlock_burrow",
	"rooftop": "unlock_rooftop",
	"swap": "unlock_swap",
	"bloaters": "unlock_bloaters",
	"plague_bearers": "unlock_plague_bearers",
	"sewer_brutes": "unlock_sewer_brutes",
	"runners": "unlock_runners",
	"glass": "unlock_glass",
	"rib": "unlock_rib",
	"knot": "unlock_knot",
	"tally": "unlock_tally",
}

## True when a probe/check run opens the whole arsenal by default.
static var all_open := false


## Whether `id` (a Perk, Movement move, Abomination form, or Find) may appear or wake.
static func open(id: String) -> bool:
	if not LOCKS.has(id):
		return true
	if all_open:
		return true
	return Nest.rank(String(LOCKS[id])) > 0


## The Nest upgrade id that opens `id`, or "" when `id` is in the base set.
static func unlock_id(id: String) -> String:
	return String(LOCKS.get(id, ""))


## True when `nest_id` is an Arsenal unlock node in Nest.UPGRADES.
static func is_unlock(nest_id: String) -> bool:
	return LOCKS.values().has(nest_id)


## Every Nest upgrade id that unlocks an Arsenal item.
static func all_unlock_ids() -> Array[String]:
	var out: Array[String] = []
	for key: String in LOCKS:
		out.append(String(LOCKS[key]))
	return out


## Count of Arsenal unlocks currently open (0..LOCKS.size()).
static func open_count() -> int:
	var n := 0
	for id: String in LOCKS:
		if open(id):
			n += 1
	return n


## Probe and check runs start from an empty save and open the whole arsenal
## unless --arsenal=base is passed. --nest=full opens every unlock either way.
static func probe_mode(args: PackedStringArray) -> void:
	all_open = not args.has("--arsenal=base")
