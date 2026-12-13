extends RefCounted
## Each clock keeps its own deadline. A ticket stays in line until the
## scheduler actually places the actor. Ties follow registration order.
const GAP := 60.0

var game: Node
var last := -GAP
var waiting := {}


func _init(round_node: Node) -> void:
	game = round_node


func ready(key: String, due := INF, warning := 0.0) -> bool:
	var now: float = game.director.elapsed
	waiting.get_or_add(key, minf(now, due))
	if now + warning < last + GAP or game.boss_fight_on() or game.director.has_ended():
		return false
	var first: String = waiting.keys()[0]
	for other: String in waiting:
		if waiting[other] < waiting[first]:
			first = other
	return first == key


func arrived(key: String) -> void:
	waiting.erase(key)
	last = game.director.elapsed
	print("ARRIVAL t=%.3f %s" % [last, key])
