extends RefCounted
## Boss deadlines survive a fight. Elite slots are consumable, never a queue.
## Only a placed actor moves last (Run seconds, carried through Walk on).
const Clock := preload("res://scripts/modes/endless/area_clock.gd")
const GAP := Clock.GAP

var game: Node
var last := -GAP
var waiting := {} # oaths, ordered by eligibility in Run seconds
var slot := 0
var watch_arrived := false


func _init(round_node: Node) -> void:
	game = round_node


func ready(key: String, due := INF, warning := 0.0) -> bool:
	var now: float = game.director.elapsed
	var area: float = game.director.area_elapsed()
	if key in ["wrath", "forsworn"]:
		waiting.get_or_add(key, minf(now, due))
	if game.director.has_ended():
		return false
	var blocked: bool = game.boss_fight_on() or now + warning + 0.000001 < last + GAP
	if key == "end":
		return not blocked
	if area >= Clock.END - GAP:
		return false
	var hunt: float = game._spawner._next_hunt
	var church := INF
	if game.church.next < game.church.HOURS.size() - 1:
		church = game.church.due_seconds(game.church.next) + game.church.began
	if key == "hunt":
		return not blocked and (church > area or hunt <= church)
	if key == "church":
		return not blocked and (hunt > area or church < hunt)
	while slot < Clock.ELITES.size() and area >= Clock.ELITES[slot] + GAP:
		slot += 1
	if slot >= Clock.ELITES.size() or area < Clock.ELITES[slot]:
		return false
	if game.boss_fight_on() or minf(hunt, church) <= area:
		slot += 1
		return false
	if blocked:
		return false
	var choice := "elite"
	for oath: String in waiting:
		if choice == "elite" or waiting[oath] < waiting[choice]:
			choice = oath
	return key == choice


func arrived(key: String) -> void:
	if key == "hunt" or (game.area_id == "abbey" and key == "church"):
		watch_arrived = true
	if key in ["elite", "wrath", "forsworn"]:
		slot += 1
	waiting.erase(key)
	last = game.director.elapsed
	print("ARRIVAL t=%.3f area=%.3f %s" % [last, game.director.area_elapsed(), key])
