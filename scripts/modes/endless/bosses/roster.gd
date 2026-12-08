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
## Area-bound Exterminator ids (areas.gd). When `_restricted` is true, only
## these Exterminators walk in; an empty list (the Abbey) sends none.
var allowed: Array[String] = []
var _restricted := false


func set_allowed(kinds: Array) -> void:
	_restricted = true
	allowed.clear()
	# In SCENES' order, whatever order the road lists them in: the town's four then
	# shuffle exactly as they did before Areas, and a seed keeps its Exterminators.
	var wanted: Array[String] = []
	for raw: Variant in kinds:
		wanted.append(str(raw))
	for raw: Variant in SCENES.keys():
		var k: String = str(raw)
		if wanted.has(k):
			allowed.append(k)
	bag.clear()


func pool() -> Array[String]:
	if _restricted:
		return allowed.duplicate()
	var all: Array[String] = []
	for raw: Variant in SCENES.keys():
		all.append(str(raw))
	return all


static func key(title: String) -> String:
	return title.to_lower().strip_edges().replace("_", "-").replace(" ", "-").replace("rat-catcher", "catcher").replace(
		"plague-doctor", "doctor"
	)


func next(last := "") -> PackedScene:
	var choices: Array[String] = pool()
	if choices.is_empty():
		return null
	if bag.is_empty():
		bag = choices.duplicate()
		for i in range(bag.size() - 1, 0, -1):
			var other := dice.randi_range(0, i)
			var held: String = bag[i]
			bag[i] = bag[other]
			bag[other] = held
	if bag.back() == last and bag.size() > 1:
		bag.push_front(bag.pop_back())
	return SCENES[bag.pop_back()]
