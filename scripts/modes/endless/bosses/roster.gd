extends RefCounted
const SCENES := {
	"catcher": preload("res://scenes/modes/endless/bosses/catcher.tscn"),
	"doctor": preload("res://scenes/modes/endless/doctor.tscn"),
	"executioner": preload("res://scenes/modes/endless/bosses/executioner.tscn"),
	"piper": preload("res://scenes/modes/endless/bosses/piper.tscn"),
	"fumigator": preload("res://scenes/modes/endless/bosses/fumigator.tscn"),
	"gravedigger_captain": preload("res://scenes/modes/endless/bosses/gravedigger_captain.tscn"),
	"bone_burner": preload("res://scenes/modes/endless/bosses/bone_burner.tscn"),
	"field_burner": preload("res://scenes/modes/endless/bosses/field_burner.tscn"),
	"mother_of_cats": preload("res://scenes/modes/endless/bosses/mother_of_cats.tscn"),
	"rat_knotter": preload("res://scenes/modes/endless/bosses/rat_knotter.tscn"),
	"quarantine_master": preload("res://scenes/modes/endless/bosses/quarantine_master.tscn"),
	"net_caster": preload("res://scenes/modes/endless/bosses/net_caster.tscn"),
}
const NAMES := {
	"catcher": "Rat-catcher",
	"doctor": "Plague Doctor",
	"executioner": "Executioner",
	"piper": "Piper",
	"fumigator": "Fumigator",
	"gravedigger_captain": "Gravedigger Captain",
	"bone_burner": "Charnel Abbot",
	"field_burner": "Burning Rider",
	"mother_of_cats": "Mother of Cats",
	"rat_knotter": "Gaoler",
	"quarantine_master": "Quarantine Master",
	"net_caster": "Net-Caster",
}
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
	return title.to_lower().strip_edges().trim_prefix("the ").replace("_", "-").replace(" ", "-").replace("rat-catcher", "catcher").replace(
		"plague-doctor", "doctor"
	).replace("gravedigger-captain", "gravedigger_captain").replace("bone-burner", "bone_burner").replace(
		"field-burner", "field_burner"
	).replace("mother-of-cats", "mother_of_cats").replace("rat-knotter", "rat_knotter").replace(
		"quarantine-master", "quarantine_master"
	).replace("net-caster", "net_caster").replace("charnel-abbot", "bone_burner").replace(
		"burning-rider", "field_burner"
	).replace("gaoler", "rat_knotter")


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
