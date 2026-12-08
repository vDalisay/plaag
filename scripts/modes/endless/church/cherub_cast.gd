extends RefCounted
## The Cherub's blocks for the Church's cast (schedule.gd cuts them on its worker
## thread with the People and the Works): cut with the Exterminators' knife in
## bosses/cherub_meshes.gd, inked like the Church's own (a bone line round the black,
## an ink line round the bone, the cuts flat).

const Meshes := preload("res://scripts/modes/endless/bosses/cherub_meshes.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
## How many of each may stand at once: the ring of flame and the burning furrows
## are many; a face or a pose is one at a time.
const SLOTS := {"cherub_flame0": 90, "cherub_flame1": 90, "cherub_flame2": 90, "cherub_furrow": 110, "cherub_sword0": 3, "cherub_sword1": 3, "cherub_sword2": 3, "cherub_shadow": 2}
const FLAT := ["cherub_shadow", "cherub_furrow"]


## One block of the Cherub, as church/knife.gd's Set is one of the People.
class Cut extends RefCounted:
	var k: RefCounted
	var throws := true

	func _init(knife: RefCounted, shadow := true) -> void:
		k = knife
		throws = shadow

	func prepare() -> void:
		k.prepare()

	func mesh(cast: Node, width := 0.06, lift := 4.8, layer := 0, flat := false) -> ArrayMesh:
		return k.commit([cast.cut(1, width, lift, layer, flat), cast.cut(0, width * 0.55, lift + 0.006, layer, true), cast.cut(0, 0.0, lift + 0.01, layer, true)])


static func list() -> Dictionary:
	var all := {}
	for name: String in Meshes.BODY:
		all["cherub_" + name] = Cut.new(Meshes.body(name))
	for kind: String in Meshes.FACES:
		var states: Array = Meshes.STATES.duplicate()
		if kind == "lion":
			states.append("roar")
		for state: String in states:
			var k := Knife.new()
			Meshes.face(k, kind, state, Transform3D.IDENTITY)
			all["cherub_%s_%s" % [kind, state]] = Cut.new(k)
	for f in 3:
		var blade := Knife.new()
		Meshes.sword(blade, Transform3D.IDENTITY, f)
		all["cherub_sword%d" % f] = Cut.new(blade)
		var fire := Knife.new()
		Meshes.flame(fire, f)
		all["cherub_flame%d" % f] = Cut.new(fire, false)
	var shade := Knife.new()
	Meshes.shadow(shade)
	all["cherub_shadow"] = Cut.new(shade, false)
	var earth := Knife.new()
	Meshes.furrow(earth)
	all["cherub_furrow"] = Cut.new(earth, false)
	return all


static func slots(key: String, fallback: int) -> int:
	return int(SLOTS.get(key, 2 if key.begins_with("cherub_") else fallback))
