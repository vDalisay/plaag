extends RefCounted
## The Forsworn's blocks for the Church's cast (schedule.gd cuts them on its worker
## thread with the People, the Works and the Cherub): cut in
## bosses/forsworn_meshes.gd, inked as the Cherub's are (cherub_cast.gd Cut: a bone
## line round the black, an ink line round the bone, the cuts flat).

const Meshes := preload("res://scripts/modes/endless/bosses/forsworn_meshes.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const CherubCast := preload("res://scripts/modes/endless/church/cherub_cast.gd")
## How many of each may stand at once: the hooks and their chain round the seal and
## his fire are many; a pose is one at a time.
const SLOTS := {"forsworn_hook": 44, "forsworn_chain": 44, "forsworn_flame0": 80, "forsworn_flame1": 80, "forsworn_flame2": 80,
	"forsworn_rope": 8, "forsworn_stake": 4, "forsworn_noose": 8, "forsworn_crow": 24, "forsworn_limb": 6, "forsworn_claw": 6,
	"forsworn_seal": 4, "forsworn_eye": 2, "forsworn_sword": 3}
const RIM := Meshes.RIM
const RIM_KIT := 0.06
const BACK := 2.0
## He and what he holds are printed nearer than the kit on the ground by about the
## height of his tree's great bough over his helm, so where he stands under it his
## black and its bone line stay over the tree's black (the bough is nearer the eye
## than his head is). The ropes go with him: they are read over the tree too.
const NEARER := 5.0
const HELD := ["sword", "seal", "eye", "rope"]
## The eye in his helm is nearer again than he is (it is set out before the helm and
## must lie over it and over his ring of hooks); its heart nearer than its white.
const GAZE_NEARER := 6.5
const IRIS_NEARER := 7.0


static func list() -> Dictionary:
	var all := {}
	for pose: String in Meshes.BODY:
		all["forsworn_" + pose] = CherubCast.Cut.new(Meshes.body(pose), true, RIM, BACK, NEARER)
	for what: String in Meshes.KIT:
		var k := Knife.new()
		Meshes.kit(k, what)
		var up := NEARER if HELD.has(what) else 0.0
		if what.begins_with("gaze_"):
			up = GAZE_NEARER
		elif what == "iris":
			up = IRIS_NEARER
		all["forsworn_" + what] = CherubCast.Cut.new(k, Meshes.THROWS.has(what), RIM_KIT, 0.0, up)
	# All of him is printed again over the page from far off (cast.gd cut), so that his
	# bone is bone there: the eye, the split, the edge of his blade, his ring of hooks.
	for key: String in all:
		(all[key] as CherubCast.Cut).printed = true
	return all


static func slots(key: String, fallback: int) -> int:
	return int(SLOTS.get(key, 2 if key.begins_with("forsworn_") else fallback))
