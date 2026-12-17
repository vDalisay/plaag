extends Node
## The Chain: deaths that follow one another. Every further death buys it time,
## and less of it with every tier. Each tier makes the street weapons hit harder,
## wider and faster, and reaching one births Pups and feeds the weapons for the
## rest of the Round. When the time runs out the Chain loses three tiers.

signal tier_reached(tier: int)

## Deaths in the Chain at which each tier begins.
const TIERS := [8, 20, 45, 90, 180, 350, 700, 1400, 2800, 5600]
const HOLD := 3.4               # how long it holds at first
const HOLD_LEAST := 0.8
const HOLD_TIER := 0.29         # less with every tier
const BROKEN := 0.6             # seconds a broken Chain takes to drop off the page
const COST := 0.85              # deaths it takes to fill the time, per tier
const LOST := 3                 # tiers a break costs
const POWER := 1.22             # per tier

var scene: Node
var length := 0
var tier := 0
var left := 0.0
var longest := 0
var best_tier := 0
var broken_at := 0              # the length of the Chain that just broke
var broken_tier := 0
var broken := 0.0               # fades after it broke
var death_queue: StreetDeathQueue


func sync_death_queue() -> void:
	if death_queue:
		death_queue.set_chain_state(length, tier, left, longest, best_tier)


func _on_tier_reached_native() -> void:
	while tier < TIERS.size() and length >= TIERS[tier]:
		tier += 1
		left = hold()
		sync_death_queue()
		tier_reached.emit(tier)
		scene.effects.chain_tier(tier, tier > best_tier)
		best_tier = maxi(best_tier, tier)
	sync_death_queue()


func setup(owner_scene: Node) -> void:
	scene = owner_scene


func hold() -> float:
	return maxf(HOLD_LEAST, HOLD - HOLD_TIER * tier) + scene.effects._rosary


func power() -> float:
	return pow(POWER, tier)


func add() -> void:
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	length += 1
	longest = maxi(longest, length)
	var h := hold()
	left = minf(h, left + h / (1.0 + COST * tier))
	while tier < TIERS.size() and length >= TIERS[tier]:
		tier += 1
		left = hold()
		tier_reached.emit(tier)
		scene.effects.chain_tier(tier, tier > best_tier)
		best_tier = maxi(best_tier, tier)
	sync_death_queue()


func _process(delta: float) -> void:
	broken = maxf(0.0, broken - delta)
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	if length == 0 or scene.director.has_ended():
		return
	left -= delta
	if left <= 0.0:
		if length >= TIERS[0]:
			broken_at = length
			broken_tier = tier
			broken = BROKEN
		tier = maxi(0, tier - LOST)
		length = TIERS[tier - 1] if tier > 0 else 0
		left = hold()
	sync_death_queue()
