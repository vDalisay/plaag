extends RefCounted
## The Cherub's blocks for the Church's cast (schedule.gd cuts them on its worker
## thread with the People and the Works): cut with the Exterminators' knife in
## bosses/cherub_meshes.gd, inked like the Church's own (a bone line round the black,
## an ink line round the bone, the cuts flat).

const Meshes := preload("res://scripts/modes/endless/bosses/cherub_meshes.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
## How many of each may stand at once: the ring of flame and the burning furrows
## are many; a face or a pose is one at a time.
const SLOTS := {"cherub_flame0": 90, "cherub_flame1": 90, "cherub_flame2": 90, "cherub_furrow": 110, "cherub_sword0": 3, "cherub_sword1": 3, "cherub_sword2": 3, "cherub_sweep0": 2, "cherub_sweep1": 2, "cherub_sweep2": 2, "cherub_shadow": 2}
## The bone line round the black, in metres at one scale (cast.gd thickens it with the
## view): the figure's a little heavier than the Church's kit, so its outline holds over
## the black swarm; a face set down heavier still; a face put out a thin one, so it hangs
## dark. Each is its own key among the cast's inks, so its line may be pushed back
## (BACK) without moving the Church's.
const RIM := 0.065
const RIM_LOW := 0.08
const RIM_OUT := 0.035
const RIM_KIT := 0.06
## How far behind its black a block's bone line is printed. Pushed back so, the line is
## hidden wherever the block's own black lies in front of it, and runs round the whole
## figure, not round each part inside it (a wing over the body, a lock on the brow).
const BACK := 2.0
const FACE_BACK := 0.5
## The faces are printed a little nearer than the body. One set down lies on the stones
## at the head of the bowed body, which from behind or the side its back and wings
## would hide: it is printed nearer by the height of a wing, over all of them.
const FACE_LIFT := 0.05
const LOW_LIFT := 3.5
## A face set down opens round the Lead Rat only as wide as the rat's back, not as wide
## as the body does (ink_titan's window, 2.4 m), for the Lead Rat stands on it to bite.
const LOW_WINDOW := 0.45
const FLAT := ["cherub_shadow", "cherub_furrow"]


## One block of the Cherub, as church/knife.gd's Set is one of the People.
class Cut extends RefCounted:
	var k: RefCounted
	var throws := true
	var rim := RIM_KIT
	var back := 0.0
	var nearer := 0.0
	var window := -1.0
	## Printed once more over the page from far off (cast.gd `cut`).
	var printed := false

	func _init(knife: RefCounted, shadow := true, line := RIM_KIT, line_back := 0.0, up := 0.0, opens := -1.0) -> void:
		k = knife
		throws = shadow
		rim = line
		back = line_back
		nearer = up
		window = opens

	func prepare() -> void:
		k.prepare()

	func mesh(cast: Node, width := -1.0, lift := 4.8, layer := 0, flat := false) -> ArrayMesh:
		if width < 0.0:
			width = rim
		lift += nearer
		var inks: Array[ShaderMaterial] = [cast.cut(1, width, lift, layer, flat, printed), cast.cut(0, width * 0.55, lift + 0.006, layer, true, printed), cast.cut(0, 0.0, lift + 0.01, layer, true, printed)]
		if back > 0.0 and inks[0].next_pass != null:
			(inks[0].next_pass as ShaderMaterial).set_shader_parameter("lift", lift - back)
			# And its print's line (cast.gd `_print`), two passes on.
			if printed and inks[0].next_pass.next_pass and inks[0].next_pass.next_pass.next_pass:
				(inks[0].next_pass.next_pass.next_pass as ShaderMaterial).set_shader_parameter("lift", lift - back)
		if window >= 0.0:
			for ink: ShaderMaterial in inks:
				var m := ink
				while m != null:
					m.set_shader_parameter("window_radius", window)
					m = m.next_pass as ShaderMaterial
		return k.commit(inks)


static func list() -> Dictionary:
	var all := {}
	for name: String in Meshes.BODY:
		all["cherub_" + name] = Cut.new(Meshes.body(name), true, RIM, BACK)
	for kind: String in Meshes.FACES:
		var states: Array = Meshes.STATES.duplicate()
		# The lion's roar, and every face's breath in the Four Ways.
		states.append("roar")
		for state: String in states:
			var k := Knife.new()
			Meshes.face(k, kind, state, Transform3D.IDENTITY)
			var cut := Cut.new(k, true, RIM, FACE_BACK, FACE_LIFT)
			if state == "low":
				cut = Cut.new(k, true, RIM_LOW, FACE_BACK, LOW_LIFT, LOW_WINDOW)
			elif state == "out":
				cut = Cut.new(k, true, RIM_OUT, FACE_BACK, FACE_LIFT)
			all["cherub_%s_%s" % [kind, state]] = cut
	for f in 3:
		var blade := Knife.new()
		Meshes.sword(blade, Transform3D.IDENTITY, f)
		all["cherub_sword%d" % f] = Cut.new(blade, true, RIM, BACK)
		var swept := Knife.new()
		Meshes.sword(swept, Transform3D.IDENTITY, f, true)
		all["cherub_sweep%d" % f] = Cut.new(swept, true, RIM, BACK)
		var fire := Knife.new()
		Meshes.flame(fire, f)
		all["cherub_flame%d" % f] = Cut.new(fire, false)
	# The page would hatch out the brows, bill and bones of the wings.
	# Give the figure and sword the same distant pass as the Forsworn.
	# Leave the numerous flames, furrows and shadow on the ground.
	for key: String in all:
		if not key.begins_with("cherub_flame"):
			(all[key] as Cut).printed = true
	var shade := Knife.new()
	Meshes.shadow(shade)
	all["cherub_shadow"] = Cut.new(shade, false)
	var earth := Knife.new()
	Meshes.furrow(earth)
	all["cherub_furrow"] = Cut.new(earth, false)
	return all


static func slots(key: String, fallback: int) -> int:
	return int(SLOTS.get(key, 2 if key.begins_with("cherub_") else fallback))
