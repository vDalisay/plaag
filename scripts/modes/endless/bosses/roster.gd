extends RefCounted
const SCENES := {
	"catcher": preload("res://scenes/modes/endless/bosses/catcher.tscn"),
	"doctor": preload("res://scenes/modes/endless/doctor.tscn"),
	"executioner": preload("res://scenes/modes/endless/bosses/executioner.tscn"),
	"piper": preload("res://scenes/modes/endless/bosses/piper.tscn")
}
const NAMES := {"catcher": "Rat-catcher", "doctor": "Plague Doctor", "executioner": "Executioner", "piper": "Piper"}
var dice := RandomNumberGenerator.new()
var bag: Array = []


static func key(title: String) -> String:
	return title.to_lower().strip_edges().replace("_", "-").replace(" ", "-").replace("rat-catcher", "catcher").replace(
		"plague-doctor", "doctor"
	)


func next(last := "") -> PackedScene:
	if bag.is_empty():
		bag = SCENES.keys()
		for i in range(bag.size() - 1, 0, -1):
			var other := dice.randi_range(0, i)
			var held: String = bag[i]
			bag[i] = bag[other]
			bag[other] = held
	if bag.back() == last and bag.size() > 1:
		bag.push_front(bag.pop_back())
	return SCENES[bag.pop_back()]
