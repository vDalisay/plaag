extends RefCounted
## What the Exterminators throw, set down and play: one block each, in metres.
## Those that fly or drift face the page; those that lie are the things they are.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Master := preload("res://scripts/modes/endless/bosses/quarantine_master_meshes.gd")
const Throws := preload("res://scripts/modes/endless/bosses/throw_meshes.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.075
const POSES := {"trap": {}, "snapped": {}, "bottle": {}, "pot": {}, "fume": {}, "gas": {}, "note": {}, "block": {}, "axe": {}, "splinter": {}, "lantern": {}, "gnawed": {},
	"flag": {}, "flag_limp": {}, "post": {}, "post_tip": {}, "post_down": {}, "link": {}, "link_edge": {}, "link_ward": {}, "link_ward_edge": {},
	"brand": {}, "fire0": {}, "fire1": {}, "fire2": {}, "net_fly": {}, "net_open": {}, "net_full": {}, "drag": {},
	"chain_laid": {}, "chain_haul": {}, "chain_end": {}, "torch_brand": {}, "clod": {}, "skull": {}, "bone": {}, "sheaf": {}, "tom": {}, "tom_run0": {}, "tom_run1": {}, "knot": {}, "sore": {},
	"hellfire0": {}, "hellfire1": {}, "hellfire2": {},
	"bone_wall0": {}, "bone_wall1": {}, "bone_wall2": {}, "bone_wall3": {}, "bone_wall4": {}, "skull_roll0": {}, "skull_roll1": {}, "skull_roll2": {}, "skull_roll3": {}, "bone_laid": {},
	"bale_roll0": {}, "bale_roll1": {}, "bale_roll2": {}, "bale_roll3": {}, "bale_burst": {}, "ball": {}, "gaol_chain": {}, "gaol_crater": {},
	"grave_open": {}, "grave_filled": {}, "lime": {}, "lime_burn": {},
	"cloud0": {}, "cloud1": {}, "cloud2": {}, "burst_pot": {}, "gust0": {}, "gust1": {}, "gust2": {}, "vitriol0": {}, "vitriol1": {}, "vitriol2": {},
	"jaws": {}, "jaws_wait0": {}, "jaws_wait1": {}, "jaws_shut": {}, "bait": {}, "net_fly0": {}, "net_fly1": {}, "net_fly2": {}, "net_laid": {},
	"chain_ground": {}, "chain_loose": {}, "chain_fallen": {}}
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {}
const SHOWN := ["trap", "bottle", "fume", "note", "block", "axe", "lantern", "gnawed"]
## The scale a hunter asks for that means: as large as it was cut.
const ASKED := {"trap": 0.062, "bottle": 0.085, "pot": 0.085, "fume": 0.041, "gas": 0.041, "note": 0.054, "block": 0.07, "axe": 0.10, "splinter": 0.05, "lantern": 1.0, "gnawed": 1.0, "snapped": 0.062, "flag": 1.0, "flag_limp": 1.0, "post": 1.0, "post_tip": 1.0, "post_down": 1.0, "link": 1.0, "link_edge": 1.0, "link_ward": 1.0, "link_ward_edge": 1.0, "brand": 1.0, "fire0": 1.0, "fire1": 1.0, "fire2": 1.0, "net_fly": 1.0, "net_open": 1.0, "net_full": 1.0, "drag": 1.0, "chain_laid": 1.0, "chain_haul": 1.0, "chain_end": 1.0, "torch_brand": 1.0, "clod": 1.0, "skull": 1.0, "bone": 1.0, "sheaf": 1.0, "tom": 1.0, "tom_run0": 1.0, "tom_run1": 1.0, "knot": 1.0, "sore": 1.0, "hellfire0": 1.0, "hellfire1": 1.0, "hellfire2": 1.0, "bone_wall0": 1.0, "bone_wall1": 1.0, "bone_wall2": 1.0, "bone_wall3": 1.0, "bone_wall4": 1.0, "skull_roll0": 1.0, "skull_roll1": 1.0, "skull_roll2": 1.0, "skull_roll3": 1.0, "bone_laid": 1.0, "bale_roll0": 1.0, "bale_roll1": 1.0, "bale_roll2": 1.0, "bale_roll3": 1.0, "bale_burst": 1.0, "ball": 1.0, "gaol_chain": 1.0, "gaol_crater": 1.0, "grave_open": 1.0, "grave_filled": 1.0, "lime": 1.0, "lime_burn": 1.0,
	"cloud0": 1.0, "cloud1": 1.0, "cloud2": 1.0, "burst_pot": 1.0, "gust0": 1.0, "gust1": 1.0, "gust2": 1.0, "vitriol0": 1.0, "vitriol1": 1.0, "vitriol2": 1.0,
	"jaws": 1.0, "jaws_wait0": 1.0, "jaws_wait1": 1.0, "jaws_shut": 1.0, "bait": 1.0, "net_fly0": 1.0, "net_fly1": 1.0, "net_fly2": 1.0, "net_laid": 1.0,
	"chain_ground": 1.0, "chain_loose": 1.0, "chain_fallen": 1.0}
## How far each leans back to the page. The links lean as the chain they hang in is turned.
const LEANS := {"bottle": 0.9, "pot": 0.7, "fume": 1.05, "gas": 1.05, "note": 1.0, "splinter": 0.9, "lantern": 0.46, "gnawed": 0.46, "block": 0.3, "trap": 0.12, "flag": 0.40, "flag_limp": 0.40, "post": 0.32, "post_tip": 0.32, "post_down": 0.24, "brand": 0.5, "fire0": 0.5, "fire1": 0.5, "fire2": 0.5, "net_fly": 0.26, "net_open": 0.10, "net_full": 0.30, "torch_brand": 0.5, "clod": 0.9, "skull": 0.62, "bone": 0.5, "sheaf": 0.5, "knot": 0.46, "sore": 0.8, "hellfire0": HELL_LEAN, "hellfire1": HELL_LEAN, "hellfire2": HELL_LEAN, "skull_roll0": 0.62, "skull_roll1": 0.62, "skull_roll2": 0.62, "skull_roll3": 0.62, "bone_laid": 0.5, "bale_roll0": 0.5, "bale_roll1": 0.5, "bale_roll2": 0.5, "bale_roll3": 0.5, "bale_burst": 0.5, "ball": 0.46, "lime": 0.9,
	"jaws": 0.12, "jaws_wait0": 0.12, "jaws_wait1": 0.12, "jaws_shut": 0.12, "bait": 0.12, "net_fly0": 0.26, "net_fly1": 0.26, "net_fly2": 0.26}
## Cerberus's fire faces the page square (the camera looks 62 degrees down) and is
## turned in that plane the way it flies (elites.gd).
const HELL_LEAN := 1.08
## Fire on a deck, three drawings so it boils: its tongues (from x, so wide, so high,
## leaning, curling, so far ahead) and its bone heart, in metres.
const FIRES := [
	[[0.05, 0.72, 1.45, 0.08, -0.5, 0.0], [-0.30, 0.56, 0.98, -0.22, 0.45, 0.05], [0.40, 0.50, 1.08, 0.28, 0.55, 0.05], [-0.60, 0.36, 0.60, -0.38, 0.30, 0.09], [0.66, 0.30, 0.52, 0.30, -0.35, 0.09]],
	[[0.02, 0.70, 1.30, 0.22, 0.4, 0.0], [-0.32, 0.56, 1.10, -0.10, -0.45, 0.05], [0.42, 0.50, 0.92, 0.40, 0.30, 0.05], [-0.62, 0.34, 0.70, -0.28, -0.30, 0.09], [0.64, 0.32, 0.58, 0.18, 0.40, 0.09]],
	[[0.06, 0.74, 1.52, -0.12, 0.55, 0.0], [-0.28, 0.54, 0.90, -0.34, 0.30, 0.05], [0.38, 0.52, 1.18, 0.16, -0.50, 0.05], [-0.58, 0.36, 0.56, -0.44, 0.40, 0.09], [0.68, 0.28, 0.62, 0.36, -0.20, 0.09]],
]
const HEARTS := [[0.02, 0.40, 0.66, 0.05, -0.3], [0.04, 0.38, 0.58, 0.18, 0.3], [0.0, 0.42, 0.72, -0.08, 0.35]]


static func drawing(_action: String, _t: float, _since: float, _clock: float, _stride: float) -> Array:
	return ["trap", 0.0, 1.0]


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	match name:
		"trap": _trap(k, 0.16)
		"snapped": _trap(k, 1.30)
		# As large as the flask he holds (doctor_meshes.gd, fsize 1.25), so that it flies at
		# 1.6 times life (marks.gd fly_flask), as big as he holds it aloft.
		"bottle": bottle(k, Vector3(0, -0.57, 0), Vector3(0.18, 1, 0), 1.25)
		# The Fumigator's pot, as he carries it, smoking from the lid.
		"pot": preload("res://scripts/modes/endless/bosses/fumigator_meshes.gd").pot(k, Vector3(0, -0.45, 0), 0.7, 1)
		"fume": _fume(k)
		# The Fumigator's smoke drifting down his lanes: green, as all he lets out.
		"gas": preload("res://scripts/modes/endless/bosses/fumigator_meshes.gd").gas(k, Basis(Vector3.RIGHT * 0.84, Vector3.UP * 0.84, Vector3.BACK * 0.84), Vector3.ZERO, Vector3.BACK * 0.12, 0.16, 0.42)
		"note": _note(k)
		"block": _block(k)
		"axe": preload("res://scripts/modes/endless/bosses/executioner_meshes.gd").axe(k, Vector3(-1.3, 0, 0), Vector3.RIGHT, Vector3(0, 0, 1), 1.1, false)
		"splinter":
			k.dark.tube([Vector3(-0.4, -0.1, 0), Vector3(0.1, 0, 0), Vector3(0.34, 0.16, 0)], [0.10, 0.12, 0.01], INK, 5)
			k.sliver(Vector3(-0.3, -0.02, 0.1), Vector3(0.2, 0.08, 0.1), 0.05, Vector3.BACK)
		"lantern": _lantern(k, false)
		"gnawed": _lantern(k, true)
		"flag": _flag_pole(k, 0.0, 0.15)
		"flag_limp": _flag_pole(k, 0.85, 0.0)
		"post": _post(k, 0)
		"post_tip": _post(k, 1)
		"post_down": _post(k, 2)
		"link": _link(k, false, false)
		"link_edge": _link(k, false, true)
		"link_ward": _link(k, true, false)
		"link_ward_edge": _link(k, true, true)
		"brand": Master._brand(k, Vector3.ZERO, Vector3(0.3, 1.0, 0.0).normalized())
		"fire0": _fire(k, 0)
		"fire1": _fire(k, 1)
		"fire2": _fire(k, 2)
		"net_fly": _net(k, 0.34, 0.26, 0.5)
		"net_open": _net(k, 0.08, 0.04, 1.0)
		"net_full": _bundle(k)
		"drag": _drag(k)
		# The Quarantine Master's chain lashed down his Cordon (9 m from 1.2 m), and hauled in.
		"chain_laid": _chain_laid(k, 10.2)
		"chain_haul": _chain_laid(k, 6.4)
		"chain_end": _chain_laid(k, 3.2)
		# The Torchbearer's own brand for his hurl (elites.gd), not the Master's red one.
		"torch_brand": _torch_brand(k)
		# The Gravedigger Captain's Spadeful: a clod of grave-earth, cut at life (0.8 across)
		# to fly at twice that (gravedigger_captain.gd), as big as a third of his heap.
		"clod": preload("res://scripts/modes/endless/bosses/gravedigger_captain_meshes.gd").clod(k, Vector3.ZERO, 1.0)
		# The Bone-Burner's skull, bowled (bone_burner.gd, at twice life): 0.65 across at life,
		# burning at its crown.
		"skull": preload("res://scripts/modes/endless/bosses/bone_burner_meshes.gd").skull(k, Vector3.ZERO, Vector3.BACK, 1.0, 1.0)
		# His burning thighbone, hurled and in his Ward's volleys (bone_burner.gd, at 1.8
		# times) and in his Barrage's fire (barrage.gd): a metre at life.
		"bone": preload("res://scripts/modes/endless/bosses/bone_burner_meshes.gd").thrown_bone(k)
		# The Burning Rider's bale, flung off its chain (field_burner.gd, at twice life): a metre
		# of bound straw at life, burning.
		"sheaf": preload("res://scripts/modes/endless/bosses/field_burner_meshes.gd").thrown_sheaf(k)
		# The Mother of Cats' tom, flung (mother_of_cats.gd, at 1.6 times) spread to the page,
		# and running home to her, turned by his way (no lean: cut round, like her).
		"tom": preload("res://scripts/modes/endless/bosses/mother_of_cats_meshes.gd").thrown_tom(k)
		"tom_run0": preload("res://scripts/modes/endless/bosses/mother_of_cats_meshes.gd").running_tom(k, 0.0)
		"tom_run1": preload("res://scripts/modes/endless/bosses/mother_of_cats_meshes.gd").running_tom(k, 1.0)
		# The Gaoler's iron ball (rat_knotter.gd, the old knot), 1.2 m through at life, when it
		# is out of his drawing: thrown, or lying where it landed.
		"knot", "ball": preload("res://scripts/modes/endless/bosses/rat_knotter_meshes.gd").knot(k)
		# His chain laid in the street as he drags the ball back: 6 m along +z, lean 0; turn it
		# along its line and stretch it in z as the Quarantine Master's chain is laid.
		"gaol_chain": preload("res://scripts/modes/endless/bosses/rat_knotter_meshes.gd").laid_chain(k)
		# Where his slam came down: the street broken 2.4 m out, flat, lean 0.
		"gaol_crater": preload("res://scripts/modes/endless/bosses/rat_knotter_meshes.gd").crater(k)
		# The Great Bubo's Spatter (wrath.gd): a sore torn off its hide, flung at 1.8 times
		# its life, 0.8 m across, over its marks.
		"sore": preload("res://scripts/modes/endless/pox_meshes.gd").thrown_sore(k)
		# Cerberus's fire in flight (elites.gd), a metre across at life, flown at 1.7.
		"hellfire0": _hellfire(k, 0)
		"hellfire1": _hellfire(k, 1)
		"hellfire2": _hellfire(k, 2)
		# The Charnel Abbot's wall of bones heaving up (0-2) and crumbling (3-4), 8 by 0.8 m and
		# 1.6 high, laid along +x; his skulls bowled rolling (four turns, at twice life); a
		# burning bone of his row lying in the street (bone_burner_meshes.gd).
		"bone_wall0", "bone_wall1", "bone_wall2", "bone_wall3", "bone_wall4":
			preload("res://scripts/modes/endless/bosses/bone_burner_meshes.gd").bone_wall(k, int(name.right(1)))
		"skull_roll0", "skull_roll1", "skull_roll2", "skull_roll3":
			preload("res://scripts/modes/endless/bosses/bone_burner_meshes.gd").skull_roll(k, int(name.right(1)))
		"bone_laid": preload("res://scripts/modes/endless/bosses/bone_burner_meshes.gd").bone_laid(k)
		# The Burning Rider's bale rolling (four turns about its length, rolling along +z) and
		# bursting where it stops, 2.4 m across (field_burner_meshes.gd).
		"bale_roll0", "bale_roll1", "bale_roll2", "bale_roll3":
			preload("res://scripts/modes/endless/bosses/field_burner_meshes.gd").bale_roll(k, int(name.right(1)))
		"bale_burst": preload("res://scripts/modes/endless/bosses/field_burner_meshes.gd").bale_burst(k)
		# The Gravedigger Captain's grave, open (9.2 by 1.1 m, its spoil beside it) and fallen in
		# (the 9.9 by 4.1 m corridor of its cave-in), laid along +z, lean 0; his quicklime, a load
		# of it in the air (a metre across, flown at life) and burning where it lands (1.8 m out).
		"grave_open": preload("res://scripts/modes/endless/bosses/gravedigger_captain_meshes.gd").grave(k)
		"grave_filled": preload("res://scripts/modes/endless/bosses/gravedigger_captain_meshes.gd").filled(k)
		"lime": preload("res://scripts/modes/endless/bosses/gravedigger_captain_meshes.gd").lime(k)
		"lime_burn": preload("res://scripts/modes/endless/bosses/gravedigger_captain_meshes.gd").lime_burn(k)
		# What the throws leave lying, and fly as (throw_meshes.gd): the Fumigator's cloud (three
		# drawings, boiling), his burst pot and his bellows' gust; the Doctor's vitriol (three,
		# printed under what walks in it: foundry.gd token_ink); the Catcher's great jaws flying,
		# set (two, glinting by turns) and sprung, and his bait; the Net-Caster's net opening in
		# three and lying; the Quarantine Master's chain on the ground, its loose end, and fallen.
		"cloud0", "cloud1", "cloud2": Throws.cloud(k, int(name.right(1)))
		"burst_pot": Throws.burst_pot(k)
		"gust0", "gust1", "gust2": Throws.gust(k, int(name.right(1)))
		"vitriol0", "vitriol1", "vitriol2": Throws.pool(k, int(name.right(1)))
		"jaws": Throws.jaws(k, 0.0, -1)
		"jaws_wait0", "jaws_wait1": Throws.jaws(k, 0.08, int(name.right(1)))
		"jaws_shut": Throws.jaws(k, 1.35, -1)
		"bait": Throws.bait(k)
		"net_fly0", "net_fly1", "net_fly2": Throws.net_fly(k, int(name.right(1)) * 0.5)
		"net_laid": Throws.net_laid(k)
		"chain_ground": Throws.chain_ground(k)
		"chain_loose": Throws.chain_loose(k)
		"chain_fallen": Throws.chain_fallen(k)
	return k


## Two jaws of iron on a plate, and what is on the plate.
static func _trap(k: Knife, shut: float) -> void:
	k.dark.tube([Vector3(0, 0.02, 0), Vector3(0, 0.12, 0)], [0.34, 0.28], INK, 9)
	var teeth := [0.20, 0.34, 0.26, 0.46, 0.30, 0.40, 0.22]
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.RIGHT, -s * shut)
		var path := []
		for i in 10:
			var a := PI * i / 9.0
			path.append(turn * (Vector3(cos(a) * 0.92, 0, sin(a) * 0.80 * s)) + Vector3.UP * 0.08)
		k.dark.tube(path, Knife.taper(0.09, 0.09, 10, 0.03), INK, 5)
		for i in 7:
			var a := PI * (i + 0.9 + 0.12 * sin(i * 2.3)) / 8.6
			var root := turn * Vector3(cos(a) * 0.92, 0, sin(a) * 0.80 * s)
			var up := turn * Vector3(-cos(a) * 0.35, 0.9, -sin(a) * 0.5 * s).normalized()
			var tip: Vector3 = root + up * float(teeth[i]) + Vector3.UP * 0.08
			k.pale.tube([root + Vector3.UP * 0.06, root + up * float(teeth[i]) * 0.5 + Vector3.UP * 0.08, tip], [0.085, 0.07, 0.008], TRIM if i % 2 else BONE, 4)
	# A heel of cheese, gnawed.
	if shut < 0.8:
		k.plate(k.pale, [Vector2(-0.26, -0.02), Vector2(0.30, 0.0), Vector2(0.24, 0.20), Vector2(0.02, 0.36), Vector2(-0.10, 0.27), Vector2(-0.20, 0.30)], Transform3D(Basis(Vector3.RIGHT, -0.4), Vector3(0, 0.12, 0.05)), 0.26, LINEN, BONE)
		for c: Array in [[0.10, 0.10, 0.06], [-0.10, 0.14, 0.045]]:
			k.marks.gem(Vector3(c[0], 0.13 + float(c[1]), 0.18), Vector3(0, 0.5, 0.86), c[2], INK)
	for i in 4:
		var a := 2.2 + 0.25 * i
		k.dark.tube([Vector3(0.9 + 0.24 * i, 0.06, 0.16 * sin(a)), Vector3(1.06 + 0.24 * i, 0.06, 0.16 * sin(a + 1.0))], [0.07, 0.05], INK, 4)


## A flask: a black belly with the enemy's ink standing in it, a bone throat.
static func bottle(k: Knife, at: Vector3, up: Vector3, size: float) -> void:
	up = up.normalized()
	var side := up.cross(Vector3.BACK).normalized()
	var out := side.cross(up)
	k.dark.tube([at, at + up * 0.06 * size, at + up * 0.30 * size, at + up * 0.52 * size, at + up * 0.68 * size, at + up * 0.74 * size], [0.16 * size, 0.30 * size, 0.42 * size, 0.32 * size, 0.12 * size, 0.11 * size], INK_FAR, 10)
	k.pale.tube([at + up * 0.72 * size, at + up * 0.96 * size, at + up * 1.0 * size], [0.11 * size, 0.10 * size, 0.16 * size], BONE, 7)
	k.dark.tube([at + up * 0.98 * size, at + up * 1.14 * size], [0.09 * size, 0.11 * size], INK, 6)
	var face := at + out * 0.43 * size
	var pts := [Vector2(-0.30, 0.34), Vector2(-0.12, 0.45), Vector2(0.06, 0.37), Vector2(0.30, 0.50), Vector2(0.28, 0.14), Vector2(0.08, 0.02), Vector2(-0.16, 0.04)]
	for i in pts.size() - 2:
		var tri := [pts[0], pts[i + 1], pts[i + 2]]
		var v: Array[Vector3] = []
		for p: Vector2 in tri:
			v.append(face + side * p.x * size + up * p.y * size - out * (p.length_squared() * 0.5) * size)
		k.marks.tri(v[0], v[1], v[2], TRIM, at - out)
	k.sliver(at + up * 0.62 * size - side * 0.16 * size + out * 0.30 * size, at + up * 0.32 * size - side * 0.34 * size + out * 0.30 * size, 0.06 * size, out - side * 0.4)


static func _fume(k: Knife) -> void:
	var body := [Vector2(-0.62, -0.28), Vector2(-0.30, -0.46), Vector2(0.06, -0.36), Vector2(0.40, -0.50), Vector2(0.72, -0.22), Vector2(0.62, 0.04), Vector2(0.84, 0.30), Vector2(0.52, 0.56), Vector2(0.24, 0.46),
		Vector2(0.10, 0.74), Vector2(-0.26, 0.70), Vector2(-0.34, 0.40), Vector2(-0.66, 0.44), Vector2(-0.86, 0.12)]
	k.plate(k.dark, body, Transform3D.IDENTITY, 0.16, INK)
	k.sliver(Vector3(-0.60, 0.10, 0.10), Vector3(0.02, 0.50, 0.10), 0.11, Vector3.BACK, BONE, Vector3(-0.10, 0.16, 0))
	k.sliver(Vector3(0.34, -0.26, 0.10), Vector3(0.56, 0.20, 0.10), 0.07, Vector3.BACK, BONE, Vector3(0.10, 0, 0))


## A note as the Piper's stave writes them (the user's call of 2026-12-16): a square
## head, a stem that leans, a flag cut straight.
static func _note(k: Knife) -> void:
	k.plate(k.dark, [Vector2(-0.36, -0.60), Vector2(0.18, -0.64), Vector2(0.20, -0.18), Vector2(-0.34, -0.14)], Transform3D.IDENTITY, 0.14, INK)
	k.plate(k.dark, [Vector2(0.06, -0.40), Vector2(0.18, -0.42), Vector2(0.28, 0.62), Vector2(0.14, 0.66)], Transform3D.IDENTITY, 0.14, INK)
	k.plate(k.dark, [Vector2(0.14, 0.68), Vector2(0.66, 0.44), Vector2(0.62, 0.08), Vector2(0.25, 0.34)], Transform3D.IDENTITY, 0.14, INK)
	k.sliver(Vector3(-0.26, -0.40, 0.09), Vector3(0.10, -0.40, 0.09), 0.09, Vector3.BACK, TRIM, Vector3(0, 0.05, 0))
	k.sliver(Vector3(0.30, 0.52, 0.09), Vector3(0.58, 0.22, 0.09), 0.05, Vector3.BACK)


## The block he brings with him: a stump, hollowed for a chin.
static func _block(k: Knife) -> void:
	var h := Knife.Hide.new([Vector3(0, 0.0, 0), Vector3(0, 0.25, 0), Vector3(0.03, 0.75, 0)], [0.86, 0.72, 0.70], 0.0, 2, func(_u: float, a: float) -> float: return 1.0 + 0.07 * cos(a * 5.0) + 0.05 * cos(a * 8.0 + 1.0))
	k.skin(k.dark, h, 16, INK)
	for c: Array in [[0.2, 0.3, 1.5, 0.09], [0.1, 0.9, 1.2, 0.06], [0.3, -0.5, 1.7, 0.08], [0.1, -1.1, 0.9, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[1]), c[3])
	var ring: Array = []
	for i in 14:
		var a := TAU * i / 14
		var r := 0.60 * (1.0 + 0.10 * sin(i * 2.4))
		ring.append(Vector2(cos(a) * r, sin(a) * r * (0.72 if sin(a) < 0.0 else 1.0)))
	k.plate(k.pale, ring, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.03, 0.80, 0)), 0.08, LINEN)
	for c: Array in [[-0.42, 0.10, 0.36, 0.18, 0.07], [-0.30, -0.14, 0.44, -0.10, 0.05], [-0.10, 0.36, 0.16, 0.02, 0.08]]:
		k.sliver(Vector3(c[0], 0.86, c[1]), Vector3(c[2], 0.86, c[3]), c[4], Vector3.UP, INK)
	k.sliver(Vector3(0.26, 0.87, 0.40), Vector3(0.02, 0.87, -0.16), 0.10, Vector3.UP, RED)


## A bait lantern on a crook: the flame is red with a bone heart, the cheese
## hangs under it. Gnawed, the crook is down and the flame is out.
static func _lantern(k: Knife, down: bool) -> void:
	var turn := Basis(Vector3.BACK, 1.35) if down else Basis.IDENTITY
	var at := Vector3(0, 0.12 if down else 0.0, 0)
	var put := func(v: Vector3) -> Vector3: return at + turn * v
	k.whip(k.dark, [put.call(Vector3(0, 0, 0)), put.call(Vector3(0.05, 1.1, 0)), put.call(Vector3(-0.06, 2.1, 0)), put.call(Vector3(0.18, 2.75, 0)), put.call(Vector3(0.66, 2.72, 0)), put.call(Vector3(0.74, 2.40, 0))], 0.13, 0.06, INK, 6)
	var lamp: Vector3 = put.call(Vector3(0.74, 1.72, 0)) if not down else Vector3(-2.35, 0.36, 0.5)
	k.dark.tube([lamp + Vector3.UP * 0.62, lamp + Vector3.UP * 0.46, lamp + Vector3.UP * 0.36], [0.05, 0.30, 0.40], INK, 7)
	k.dark.tube([lamp + Vector3.DOWN * 0.40, lamp + Vector3.DOWN * 0.28], [0.36, 0.38], INK, 7)
	for i in 5:
		var a := TAU * (i + 0.4) / 5.0
		k.dark.tube([lamp + Vector3(cos(a) * 0.33, -0.32, sin(a) * 0.33), lamp + Vector3(cos(a) * 0.33, 0.40, sin(a) * 0.33)], [0.05, 0.05], INK, 4)
	if down:
		return
	k.pale.tube([lamp + Vector3.DOWN * 0.28, lamp + Vector3.DOWN * 0.10, lamp + Vector3.UP * 0.12, lamp + Vector3(0.04, 0.40, 0)], [0.10, 0.24, 0.16, 0.01], RED, 6)
	k.sliver(lamp + Vector3(0, -0.22, 0.25), lamp + Vector3(0.02, 0.18, 0.20), 0.10, Vector3.BACK)
	# The bait, on a string.
	var bait := lamp + Vector3.DOWN * 0.86
	k.dark.tube([lamp + Vector3.DOWN * 0.36, bait], [0.03, 0.03], INK, 4)
	k.plate(k.pale, [Vector2(-0.24, -0.16), Vector2(0.28, -0.12), Vector2(0.22, 0.08), Vector2(0.0, 0.22), Vector2(-0.16, 0.14)], Transform3D(Basis.IDENTITY, bait), 0.24, LINEN, BONE)
	k.marks.gem(bait + Vector3(0.06, 0.0, 0.13), Vector3.BACK, 0.06, INK)


## A quarantine flag at a pen's corner: a black pole wedged in a heap of stones, the
## Master's yellow at its head. Limp while it goes up, flying once the chain is shut.
static func _flag_pole(k: Knife, limp: float, wave: float) -> void:
	var top := Vector3(0.05, 1.62, -0.02)
	var d := top.normalized()
	k.dark.tube([Vector3(0.0, -0.02, 0.0), Vector3(0.01, 0.80, 0.0), top], [0.055, 0.05, 0.045], INK, 6)
	k.dark.tube([top - d * 0.02, top + d * 0.08, top + d * 0.15], [0.06, 0.09, 0.02], GREY, 6)
	k.sliver(Vector3(-0.02, 1.30, 0.05), Vector3(-0.01, 0.55, 0.05), 0.04, Vector3.BACK)
	for c: Array in [[-0.17, 0.08, 0.16, 0.12], [0.15, 0.05, 0.13, 0.10], [0.03, -0.15, 0.14, 0.09], [-0.04, 0.20, 0.10, 0.07]]:
		var at := Vector3(c[0], 0.0, c[1])
		k.dark.tube([at, at + Vector3(0.01, c[3], 0.0)], [c[2], float(c[2]) * 0.62], INK, 6)
	k.sliver(Vector3(-0.28, 0.13, 0.12), Vector3(-0.08, 0.15, 0.16), 0.045, Vector3(0.0, 1.0, 0.5).normalized())
	Master._flag(k, top - d * 0.04, d, Vector3(1.0, 0.0, 0.25), wave, limp)


## A mooring post at a pen's inland corner, worn at the waist where the ropes ran, the
## pen's chain wound on it and the Master's padlock hung on the chain: what the swarm
## must bite. Bitten, it tips (1) and lies (2) by its gnawed stump, the chain slack on
## the stone and the lock sprung.
static func _post(k: Knife, fall: int) -> void:
	var base := Vector3(0.0, -0.02, 0.0)
	var d := Vector3.UP
	var long := 1.24
	var ahead := Vector3.BACK
	if fall > 0:
		_stump(k)
		long = 0.94
		base = Vector3(0.06, 0.28, 0.02) if fall == 1 else Vector3(0.36, 0.20, 0.10)
		d = Vector3(0.64, 0.76, 0.10).normalized() if fall == 1 else Vector3(0.95, 0.05, 0.30).normalized()
		ahead = Vector3.BACK if fall == 1 else Vector3.UP
	var top := base + d * long
	var h := Knife.Hide.new([base, base + d * long * 0.35, base + d * long * 0.70, top], [0.235, 0.228, 0.218, 0.205], 0.0, 2,
		func(u: float, a: float) -> float: return 1.0 + 0.05 * cos(a * 5.0 + u) + 0.03 * cos(a * 9.0 + 0.5), ahead)
	k.skin(k.dark, h, 12, INK)
	# The grain, long and thin down its lit side.
	for c: Array in [[0.15, -0.55, 2.85, -0.48, 0.045], [0.60, 0.15, 2.40, 0.22, 0.04], [1.90, -0.95, 2.90, -0.88, 0.035]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# Its head sawn a little aslant: the end grain, split.
	var x := d.cross(Vector3.BACK if absf(d.z) < 0.9 else Vector3.RIGHT).normalized()
	var y := d.cross(x)
	var sawn := Basis(x, y, d).rotated(x, 0.22)
	var grain := []
	for i in 9:
		var a := TAU * i / 9.0
		grain.append(Vector2(cos(a), sin(a)) * (0.185 + 0.02 * sin(a * 3.0 + 0.5)))
	k.plate(k.pale, grain, Transform3D(sawn, top + d * 0.01), 0.03, LINEN)
	k.sliver(top + sawn.z * 0.03 - sawn.x * 0.13 + sawn.y * 0.03, top + sawn.z * 0.03 + sawn.x * 0.08 - sawn.y * 0.05, 0.035, sawn.z, INK)
	if fall > 0:
		# Splinters where it broke, the chain slack on the stone, the lock sprung.
		for c: Array in [[-0.10, 0.20, 0.05], [0.09, 0.14, 0.06], [0.02, 0.26, 0.045]]:
			var root := base + x * float(c[0]) + y * float(c[0]) * 0.5
			k.pale.tube([root + d * 0.06, root - d * float(c[1])], [c[2], 0.005], LINEN, 4)
		var path := Knife.curve([Vector3(-0.60, 0.05, 0.22), Vector3(-0.32, 0.05, 0.50), Vector3(0.12, 0.05, 0.40), Vector3(0.50, 0.05, 0.62), Vector3(0.98, 0.05, 0.52)], 2)
		for i in path.size() - 1:
			var at: Vector3 = path[i]
			var along: Vector3 = ((path[i + 1] as Vector3) - at).normalized()
			var side := Vector3.UP if i % 2 else along.cross(Vector3.UP).normalized()
			var ring := []
			for j in 9:
				var th := TAU * j / 8.0
				ring.append(at + along * cos(th) * 0.15 + side * sin(th) * 0.09)
			k.marks.tube(ring, Knife.taper(0.045, 0.045, 9), GREY, 4)
		var sprung := Vector3(0.22, 0.08, 0.74)
		k.plate(k.marks, [Vector2(-0.23, -0.20), Vector2(0.21, -0.22), Vector2(0.26, 0.01), Vector2(0.21, 0.17), Vector2(-0.20, 0.18), Vector2(-0.26, 0.03)], Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), sprung), 0.12, TRIM)
		k.marks.tube([sprung + Vector3(-0.12, 0.04, -0.16), sprung + Vector3(-0.13, 0.10, -0.34), sprung + Vector3(0.02, 0.14, -0.42), sprung + Vector3(0.12, 0.16, -0.32)], [0.045, 0.05, 0.05, 0.045], GREY, 4)
		k.sliver(sprung + Vector3(0.0, 0.08, -0.06), sprung + Vector3(0.0, 0.08, 0.12), 0.05, Vector3.UP, INK)
		return
	# The chain once round it, big links, and the lock hung from it.
	for i in 8:
		var a := -2.6 + 0.78 * i
		var link := h.at(1.5 - 0.03 * i, a, 0.07)
		var along := (h.at(1.5 - 0.03 * i, a + 0.1, 0.07) - link).normalized()
		var out := h.out(1.5, a)
		var ring := []
		for j in 9:
			var th := TAU * j / 8.0
			ring.append(link + along * cos(th) * 0.19 + (Vector3.UP if i % 2 == 0 else out) * sin(th) * 0.11)
		k.marks.tube(ring, Knife.taper(0.05, 0.05, 9), GREY, 4)
	var lock := h.at(0.80, 0.30, 0.22)
	var lock_out := h.out(0.80, 0.30)
	var lock_up := (Vector3.UP - lock_out * lock_out.y).normalized()
	var lock_across := lock_up.cross(lock_out).normalized()
	k.marks.tube([lock + lock_up * 0.14 - lock_across * 0.12, lock + lock_up * 0.36 - lock_across * 0.10, lock + lock_up * 0.40 + lock_across * 0.06, lock + lock_up * 0.14 + lock_across * 0.12], [0.045, 0.05, 0.05, 0.045], GREY, 4)
	k.plate(k.marks, [Vector2(-0.23, -0.20), Vector2(0.21, -0.22), Vector2(0.26, 0.01), Vector2(0.21, 0.17), Vector2(-0.20, 0.18), Vector2(-0.26, 0.03)], Transform3D(Basis(lock_across, lock_up, lock_out), lock), 0.12, TRIM)
	k.sliver(lock + lock_out * 0.08 + lock_up * 0.05, lock + lock_out * 0.08 - lock_up * 0.13, 0.05, lock_out, INK)


## What the swarm leaves of a post: a stump, its top bitten to splinters.
static func _stump(k: Knife) -> void:
	var h := Knife.Hide.new([Vector3(0.0, -0.02, 0.0), Vector3(0.0, 0.16, 0.0), Vector3(0.01, 0.30, 0.0)], [0.25, 0.245, 0.235], 0.0, 2)
	k.skin(k.dark, h, 12, INK)
	var bite := [Vector2(-0.22, 0.02), Vector2(-0.12, -0.17), Vector2(-0.02, -0.10), Vector2(0.08, -0.21), Vector2(0.20, -0.10), Vector2(0.15, 0.0), Vector2(0.23, 0.08), Vector2(0.10, 0.20), Vector2(0.0, 0.12), Vector2(-0.12, 0.21)]
	k.plate(k.pale, bite, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.01, 0.31, 0.0)), 0.03, LINEN)
	for c: Array in [[-0.6, 0.06], [-0.1, 0.07], [0.5, 0.055], [1.1, 0.06]]:
		k.gouge(h, Vector2(1.45, c[0]), Vector2(1.95, float(c[0]) + 0.08), c[1])
	for c: Array in [[-0.14, 0.10, 0.14], [0.10, 0.06, 0.18], [0.02, -0.12, 0.12]]:
		var root := Vector3(c[0], 0.30, c[1])
		k.pale.tube([root, root + Vector3(float(c[0]) * 0.3, c[2], 0.02)], [0.05, 0.005], LINEN, 4)


## One link of the heavy chain a pen is hung with, 0.85 long: black iron lit along its
## top; in a ward pen the enemy's. Edge-on, it lies across the next one.
static func _link(k: Knife, ward: bool, edge: bool) -> void:
	var across := Vector3.BACK if edge else Vector3.UP
	var ring := []
	for i in 17:
		var a := TAU * i / 16.0
		var r := 1.0 + 0.04 * sin(a * 3.0 + 1.0)
		ring.append(Vector3.RIGHT * signf(cos(a)) * pow(absf(cos(a)), 0.6) * 0.35 * r + across * signf(sin(a)) * pow(absf(sin(a)), 0.8) * 0.15 * r)
	k.dark.tube(ring, Knife.taper(0.075, 0.075, 17), INK_FAR if ward else INK, 6)
	var lit := Vector3.UP if edge else Vector3(0.0, 0.6, 0.8)
	var top := across * 0.15 + lit * 0.06
	k.sliver(top - Vector3.RIGHT * 0.22, top + Vector3.RIGHT * 0.18, 0.035, lit, TRIM if ward else BONE)


## Fire on a burning deck: tongues of red each in its ink line, round a bone heart, never
## white, on the black of the planks it is eating.
static func _fire(k: Knife, n: int) -> void:
	for c: Array in FIRES[n]:
		k.plate(k.pale, _tongue(c[0], c[1], c[2], c[3], c[4]), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.04, c[5])), 0.05, RED, RED)
	var heart: Array = HEARTS[n]
	k.plate(k.marks, _tongue(heart[0], heart[1], heart[2], heart[3], heart[4]), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05, 0.13)), 0.02, BONE, BONE)
	for c: Array in [[-0.80, 0.05, 0.25, 0.70, 0.02, -0.20, 0.09], [-0.55, 0.04, -0.30, 0.78, 0.05, 0.28, 0.075], [0.20, 0.05, 0.32, 0.86, 0.03, -0.05, 0.08]]:
		k.dark.tube([Vector3(c[0], c[1], c[2]), Vector3(c[3], c[4], c[5])], [c[6], float(c[6]) * 0.85], INK, 6)
	k.sliver(Vector3(-0.62, 0.13, 0.30), Vector3(0.40, 0.11, 0.10), 0.04, Vector3.UP)
	k.marks.gem(Vector3(0.52, 0.10, 0.12), Vector3(0.0, 0.6, 0.8).normalized(), 0.06, RED)


## One tongue of fire: from a foot `w` wide at `x` it licks up `h`, leaning and curling,
## to a point.
static func _tongue(x: float, w: float, h: float, lean: float, curl: float) -> Array:
	var left := []
	var right := []
	for i in 7:
		var t := i / 6.0
		var mid := x + lean * h * t * t + curl * sin(t * PI * 1.2) * 0.12
		var half := w * 0.5 * pow(1.0 - t, 0.75) * (1.0 + 0.25 * sin(t * PI))
		left.append(Vector2(mid - half, h * t))
		if i < 6:
			right.append(Vector2(mid + half, h * t))
	right.reverse()
	return left + right


## The cast-net, 2.6 across: one black sheet, billowing (`dome`) in the air and flat on
## the stone, its rim drawn out to a point at each lead and slack between (`droop`); a
## few cords cut in it crosswise, and the lead in the enemy's ink, one weight gone.
static func _net(k: Knife, dome: float, droop: float, crumple: float) -> void:
	var rings := 4
	var spokes := 27
	var grid := []
	for r in rings + 1:
		var line := []
		for s in spokes:
			line.append(_on_net(TAU * s / spokes, r / float(rings), dome, droop, crumple))
		grid.append(line)
	for r in rings:
		for s in spokes:
			var n := (s + 1) % spokes
			var mid: Vector3 = (grid[r][s] + grid[r + 1][n]) * 0.5
			for d: float in [0.035, -0.035]:
				var lift := Vector3.UP * d
				k.dark.quad(grid[r][s] + lift, grid[r][n] + lift, grid[r + 1][n] + lift, grid[r + 1][s] + lift, INK_FAR, mid - lift * 10.0)
	for s in spokes:
		var a: Vector3 = grid[rings][s]
		var b: Vector3 = grid[rings][(s + 1) % spokes]
		k.dark.quad(a + Vector3.UP * 0.035, b + Vector3.UP * 0.035, b - Vector3.UP * 0.035, a - Vector3.UP * 0.035, INK_FAR, Vector3(0.0, a.y, 0.0))
	# Its mesh: pale cords two ways across it in big diamonds, as on the net he carries,
	# each cut in two so that it rides the billow; a rope round the rim.
	for fam: float in [0.72, -0.72]:
		for i in 8:
			var off := -0.84 + i * 0.24 + 0.03 * sin(i * 2.3 + fam)
			var u := Vector2(cos(fam), sin(fam))
			var o := Vector2(-u.y, u.x) * off
			var reach := sqrt(maxf(0.02, 0.90 - off * off))
			var p0 := o - u * reach
			var p1 := o + u * reach
			var pm := (p0 + p1) * 0.5
			for half: Array in [[p0, pm], [pm, p1]]:
				var q0: Vector2 = half[0]
				var q1: Vector2 = half[1]
				var a := _net_at(q0.x, q0.y, dome, droop, crumple)
				var b := _net_at(q1.x, q1.y, dome, droop, crumple)
				var m := _net_at((q0.x + q1.x) * 0.5, (q0.y + q1.y) * 0.5, dome, droop, crumple)
				k.sliver(a, b, 0.052 + 0.008 * sin(i * 1.7 + fam), Vector3.UP, BONE, Vector3.UP * (m.y - (a.y + b.y) * 0.5))
	var rim := []
	for s in spokes + 1:
		rim.append(_on_net(TAU * s / spokes, 0.97, dome, droop, crumple) + Vector3.UP * 0.05)
	k.pale.tube(rim, Knife.taper(0.065, 0.065, spokes + 1), BONE, 5)
	var leads := [0.12, 0.09, 0.13, 0.08, 0.11, 0.10, 0.0, 0.13, 0.10]
	for i in leads.size():
		if float(leads[i]) <= 0.0:
			continue
		var a := TAU * i / leads.size()
		var at := _on_net(a, 1.0, dome, droop, crumple) + Vector3.UP * 0.02
		var along := (_on_net(a + 0.05, 1.0, dome, droop, crumple) - _on_net(a - 0.05, 1.0, dome, droop, crumple)).normalized()
		k.marks.tube([at - along * float(leads[i]), at, at + along * float(leads[i])], [0.06, 0.09, 0.06], TRIM, 6)
	var knot := _on_net(0.0, 0.0, dome, droop, crumple)
	k.dark.tube([knot, knot + Vector3(0.02, 0.14, 0.0)], [0.13, 0.06], INK, 6)


## A point of the net by its angle and its share of the way out: the rim pulled out to a
## point and down at each of the nine leads.
static func _on_net(a: float, f: float, dome: float, droop: float, crumple: float) -> Vector3:
	var points := 0.11 * cos(a * 9.0) + crumple * 0.05 * sin(a * 4.0 + 1.1)
	var rad := 1.3 * f * (1.0 + points * f * f)
	var y := 0.06 + dome * (1.0 - f * f) - droop * f * f * (0.55 + 0.45 * cos(a * 9.0))
	return Vector3(cos(a) * rad, y, sin(a) * rad)


## A point of the net by where it lies across (x and z from -1 to 1), a little over it.
static func _net_at(x: float, z: float, dome: float, droop: float, crumple: float) -> Vector3:
	return _on_net(atan2(z, x), minf(1.0, sqrt(x * x + z * z)), dome, droop, crumple) + Vector3.UP * 0.05


## Rats caught: the net drawn up round them in a bundle, humped where they kick, the lead
## round its foot, two heads out through the mesh and a tail out under it.
static func _bundle(k: Knife) -> void:
	var h := Knife.Hide.new([Vector3(0.0, 0.02, 0.0), Vector3(0.02, 0.30, 0.0), Vector3(0.05, 0.58, -0.02), Vector3(0.09, 0.82, -0.03), Vector3(0.11, 0.98, -0.03)],
		[Vector2(0.95, 0.80), Vector2(0.86, 0.74), Vector2(0.52, 0.46), Vector2(0.14, 0.13), Vector2(0.03, 0.03)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.20 * maxf(0.0, cos(a * 4.0 + 0.6 + u * 0.9)) + 0.06 * cos(a * 9.0 + u), Vector3.BACK)
	k.skin(k.dark, h, 16, INK_FAR)
	for c: Array in [[0.15, -0.85, 2.90, -0.25, 0.05], [0.12, 0.05, 2.95, 0.12, 0.055], [0.18, 0.95, 2.85, 0.45, 0.045], [0.70, -1.50, 0.90, 1.40, 0.05], [1.50, -1.10, 1.60, 0.90, 0.045],
			[0.15, -0.30, 2.85, -1.10, 0.045], [0.15, 0.60, 2.85, -0.20, 0.045], [0.15, 1.40, 2.85, 0.70, 0.04], [2.20, -0.90, 2.25, 0.80, 0.04]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.04)
	# Gathered at the neck and knotted.
	var neck := h.middle(3.0)
	k.dark.tube([neck - Vector3(0.0, 0.06, 0.0), neck + Vector3(0.02, 0.10, 0.0), neck + Vector3(0.10, 0.22, 0.02)], [0.12, 0.10, 0.04], INK, 6)
	for c: Array in [[0.3, 0.10], [1.0, 0.08], [1.7, 0.12], [2.5, 0.09], [3.3, 0.11], [4.1, 0.08], [5.0, 0.12], [5.7, 0.09]]:
		var p := h.at(0.12, c[0], 0.05)
		var o := h.out(0.12, c[0])
		var along := Vector3.UP.cross(o).normalized()
		k.marks.tube([p - along * float(c[1]), p, p + along * float(c[1])], [0.06, 0.085, 0.06], TRIM, 6)
	for c: Array in [[-0.65, 0.35, 0.30, 0.15], [0.95, 0.55, 0.26, 0.30]]:
		var o := h.out(c[1], c[0])
		o = (Vector3(o.x, 0.0, o.z).normalized() + Vector3.UP * float(c[3])).normalized()
		k.rat(k.dark, h.at(c[1], c[0], 0.16), o, c[2])
	var tail_out := h.out(0.1, 0.55)
	tail_out = Vector3(tail_out.x, 0.0, tail_out.z).normalized()
	k.tail(k.dark, h.at(0.1, 0.55, -0.04) + Vector3.UP * 0.03, tail_out, 0.95, 0.45, INK, 0.07, 0.35)


## The Quarantine Master's chain of office lashed down the quay ("The Cordon"), from his
## boots (z 0) ahead along +z to `reach`: links as heavy as he whirled them, lying flat
## and standing by turns, snaking a little; the padlock at its end and the stone it
## cracked. Shorter as he hauls it home.
static func _chain_laid(k: Knife, reach: float) -> void:
	var path := []
	var n := maxi(3, int(reach / 1.6))
	for i in n + 1:
		var z := lerpf(1.0, reach, i / float(n))
		path.append(Vector3(0.18 * sin(z * 0.9 + 0.4) + 0.08 * sin(z * 2.3), 0.22, z))
	Master.swung_chain(k, path, 1.75, 1.8, 1.0, 0.085)
	if reach > 6.0:
		var end: Vector3 = path[-1] + Vector3(0.0, -0.22, 0.25)
		for c: Array in [[0.4, 0.9, 0.05], [1.5, 0.6, -0.04], [2.6, 1.1, 0.05], [3.6, 0.7, -0.05], [4.8, 1.0, 0.04], [5.7, 0.5, -0.03]]:
			var o := Vector3(sin(c[0]), 0.0, cos(c[0]))
			var mid := end + o * float(c[1]) * 0.7 + o.cross(Vector3.UP) * float(c[2]) * 2.0
			k.sliver(end + o * 0.35 + Vector3.UP * 0.03, mid + Vector3.UP * 0.03, 0.07, Vector3.UP)
			k.sliver(mid + Vector3.UP * 0.03, mid + o * float(c[1]) * 0.5 + Vector3.UP * 0.03, 0.045, Vector3.UP)


## The Torchbearer's brand: a stick out of his own bundle, hewn pale at its butt, lit
## with his basket's fire (torchbearer_meshes.gd: black tongues with the enemy's ink in
## them, a bone heart), cut so that at the 1.6 it flies at (elites.gd) it is as big as
## in his hand.
static func _torch_brand(k: Knife) -> void:
	var torch := preload("res://scripts/modes/endless/elites/torchbearer_meshes.gd")
	var way := Vector3(0.3, 1.0, 0.0).normalized()
	var s := 0.71
	k.dark.tube([-way * 0.35 * s, Vector3.ZERO, way * 1.25 * s], [0.09 * s, 0.11 * s, 0.08 * s], INK, 5)
	k.marks.gem(-way * 0.36 * s, -way, 0.09 * s, BONE)
	torch.flame(k, way * 1.3 * s, (way * 0.4 + Vector3.UP * 0.8).normalized(), 0.95 * s, 1)


## Cerberus's fire in flight (elites.gd; the user's calls of 2026-12-16 and 17): a ball of
## black flame about a metre across flying +X, its face to the page (z). A round head,
## edged in front with the enemy's ink in three broken strokes; behind it a lick peels
## off over and one under, and three long tongues wave back and close in on its line,
## the middle one longest, so that it is a comet whichever way it flies: thrown fire,
## never a torch on a stick. A bone heart that streams back into the tongues in three
## points, and three drops torn off them. Three drawings, so that it boils.
static func _hellfire(k: Knife, n: int) -> void:
	var boil: float = [0.0, 1.0, -1.0][n]
	var outline: Array[Vector2] = []
	# The head: round and a little uneven, from under it round the front to over it.
	var knots := [-1.95, -1.30, -0.65, 0.0, 0.65, 1.30, 1.95]
	var radii := [0.42, 0.45, 0.47, 0.48, 0.47, 0.45, 0.42]
	var last := Vector2.from_angle(knots[0]) * float(radii[0])
	outline.append(last)
	for i in range(1, knots.size()):
		var p := Vector2.from_angle(knots[i]) * (float(radii[i]) + 0.02 * boil * float((i + n) % 3 - 1))
		_bow(outline, last, p, -(0.035 + 0.015 * float((i + n) % 2)), 3)
		last = p
	# The tail, over to under.
	var lick_up := Vector2(-0.44 + 0.03 * boil, 0.50 - 0.02 * boil)
	var long_up := Vector2(-0.94 - 0.04 * boil, 0.20 + 0.04 * boil)
	var middle := Vector2(-1.06 + 0.04 * boil, -0.04 - 0.04 * boil)
	var long_down := Vector2(-0.90 + 0.04 * boil, -0.30 - 0.03 * boil)
	var lick_down := Vector2(-0.42 - 0.03 * boil, -0.50 + 0.02 * boil)
	_bow(outline, last, lick_up, -0.05, 3)
	_bow(outline, lick_up, Vector2(-0.34, 0.33), 0.02, 2)
	_wave(outline, Vector2(-0.34, 0.33), long_up, 0.035 + 0.01 * boil)
	_bow(outline, long_up, Vector2(-0.60, 0.08), 0.02, 2)
	_wave(outline, Vector2(-0.60, 0.08), middle, 0.025)
	_bow(outline, middle, Vector2(-0.62, -0.15), -0.02, 2)
	_bow(outline, Vector2(-0.62, -0.15), long_down, 0.02, 2)
	_wave(outline, long_down, Vector2(-0.32, -0.33), -0.035 + 0.01 * boil)
	_bow(outline, Vector2(-0.32, -0.33), lick_down, 0.02, 2)
	_bow(outline, lick_down, outline[0], -0.05, 3)
	outline.remove_at(outline.size() - 1)
	k.plate(k.dark, outline, Transform3D.IDENTITY, 0.06, INK)
	# Drops torn off the tongues, their points to the fire.
	for f: Array in [[Vector2(-1.18 + 0.06 * boil, 0.14 - 0.04 * boil), 0.055, 0.2], [Vector2(-1.08 - 0.05 * boil, -0.22 - 0.05 * boil), 0.045, -0.3], [Vector2(-0.70 + 0.04 * boil, 0.56 + 0.03 * boil), 0.04, 0.6]]:
		var at: Vector2 = f[0]
		var size: float = f[1]
		var bit: Array[Vector2] = []
		for c in 6:
			var a := TAU * c / 6.0 + float(f[2]) * 0.3
			var r := size * (2.2 if c == 0 else 1.0)
			bit.append(at + Vector2(cos(a) * r, sin(a) * r * 0.8))
		k.plate(k.dark, bit, Transform3D.IDENTITY, 0.04, INK)
	# The enemy's ink round its front, in three strokes, not one.
	var z := 0.045
	for c: Array in [[-1.30, -0.62], [-0.38, 0.36 + 0.08 * boil], [0.60, 1.28]]:
		var a0: float = c[0]
		var a1: float = c[1]
		var p0 := Vector2.from_angle(a0) * 0.37
		var p1 := Vector2.from_angle(a1) * 0.37
		var out := Vector2.from_angle((a0 + a1) * 0.5) * 0.045
		k.sliver(Vector3(p0.x, p0.y, z), Vector3(p1.x, p1.y, z), 0.032, Vector3.BACK, TRIM, Vector3(out.x, out.y, 0.0))
	# Its heart, bone, never white: round ahead, three points streaming back. One piece,
	# so that it is never a pad and toes.
	var heart: Array[Vector2] = []
	var mid := Vector2(0.10, 0.02)
	for c: Array in [[-1.7, 0.16], [-1.1, 0.19], [-0.5, 0.20], [0.1, 0.20], [0.7, 0.19], [1.3, 0.17], [1.8, 0.15]]:
		heart.append(mid + Vector2(cos(c[0]) * float(c[1]) * 1.1, sin(c[0]) * float(c[1])))
	for p: Vector2 in [Vector2(-0.42 + 0.03 * boil, 0.18), Vector2(-0.14, 0.09), Vector2(-0.60 - 0.04 * boil, 0.01 - 0.02 * boil), Vector2(-0.13, -0.05), Vector2(-0.38 + 0.03 * boil, -0.14)]:
		heart.append(p)
	k.plate(k.marks, heart, Transform3D(Basis.IDENTITY, Vector3(0, 0, z)), 0.01, BONE, BONE)


## Points from `a` (left out) to `b` along a curve bowed `bulge` to the left of the way
## from one to the other; onto `out`.
static func _bow(out: Array[Vector2], a: Vector2, b: Vector2, bulge: float, steps: int) -> void:
	var side := (b - a).orthogonal().normalized() * -1.0
	var c := (a + b) * 0.5 + side * bulge * 2.0
	for i in range(1, steps + 1):
		var t := i / float(steps)
		out.append(a.lerp(c, t).lerp(c.lerp(b, t), t))


## A wave from `a` to `b`: bowed one way to halfway and the other way after.
static func _wave(out: Array[Vector2], a: Vector2, b: Vector2, bulge: float) -> void:
	var half := a.lerp(b, 0.5)
	_bow(out, a, half, bulge, 3)
	_bow(out, half, b, -bulge, 3)


## Where a net was hauled: scratches on the stone, uneven, all one way.
static func _drag(k: Knife) -> void:
	for c: Array in [[-0.80, -0.28, 0.75, -0.20, 0.05], [-0.95, -0.02, 0.60, 0.06, 0.065], [-0.50, 0.24, 0.85, 0.30, 0.045], [-0.20, -0.48, 0.40, -0.44, 0.035]]:
		k.sliver(Vector3(c[0], 0.02, c[1]), Vector3(c[2], 0.02, c[3]), c[4], Vector3.UP, INK, Vector3(0.0, 0.0, 0.05))
