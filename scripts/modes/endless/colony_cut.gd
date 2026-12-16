extends RefCounted
## The Colony's own rats, the Adult and the Pup, as the title page draws them and
## seen from over their heads: a black hump inside a thin bone rim, the fur raked
## in a few bone slivers along the back, round ears each with a bone crescent and
## a slit, red eyes and a black tail. The Pup is the same rat young: short and
## round, its head as big as its haunch, ears like saucers, a stub of a tail.
## Every drawing the Colony uses (standing, trotting, the gallop, at a meal) is
## baked into one texture, a row of places, a row of normals and a row of second
## places each, and colony_cut.gdshader steps every rat through them at twelve
## drawings a second.
## No two rats are cut alike. Each has a seed, carried in the coat colour the sim
## writes (palette()), and the shader reads from it which family of gouges the
## rat wears, which of them are left out or cut short, and whether it is paler,
## splashed with bone, scarred, torn at the ear, bitten at the tail, shaggy or
## sleek. Every rat carries all of it in one mesh; what it lacks closes to nothing.
## -Z is the nose; the size is the old swarm model's, so the sim's scales stand.

const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const Block := Rats.Block
const BODY := preload("res://shaders/ink/colony_cut.gdshader")
const EDGE := preload("res://shaders/ink/colony_cut_rim.gdshader")

## What a triangle is, for the shader. The hide and the limbs carry the bone rim;
## the rest lies on them.
const HIDE := 0
const LIMB := 1
const PLAIN := 2
const CUT := 3
const EYE := 4
const PATCH := 5
const HOLLOW := 6

## What a rat may carry, chosen from its seed by colony_cut.gdshaderinc trait_of()
## (the same numbers and the odds there). A corner is shown, or pulled to its
## second place, by one of them: + when the rat has it, - when it has not.
const T_PALE := 7
const T_SADDLE := 8
const T_FLANK := 9
const T_RUMP := 10
const T_SCAR := 11
const T_CLAWS := 12
const T_ONE_EYE := 13
const T_TORN_L := 14
const T_TORN_R := 15
const T_DOCKED := 16
const T_SHAGGY := 17
const T_SLEEK := 18
## A Sewer King's (breeds.gd): shown by size, not by seed (the shader's king_from).
const T_KING := 19
## And per gouge, by its number: left out, or cut short.
const T_DROP := 20
const T_SHORT := 60

## The build: `girth`, `long` as the great rats' coats; `shape` widens each joint
## from the tail to the nose (a teardrop from above: the haunch widest, the head
## a wedge); how much shorter the snout; ear, eye, tail and leg in metres. The
## families of gouges it may wear, and how often the first, the old cut.
const ADULT := {"girth": 0.80, "long": 0.84, "snout": 1.06, "ear": 0.105, "eye": 0.038, "tail": 0.78, "leg": 0.80, "tufts": 1.0,
	"families": 6, "first": 0.10,
	"shape": [0.9, 0.98, 1.10, 1.08, 1.10, 1.06, 1.02, 1.0, 0.78, 0.76, 0.84, 0.82, 0.72]}
const PUP := {"girth": 1.04, "long": 0.62, "snout": 0.58, "ear": 0.17, "eye": 0.056, "tail": 0.40, "leg": 0.66, "tufts": 0.7, "pup": true,
	"families": 3, "first": 0.30,
	"shape": [1.0, 1.10, 1.08, 1.04, 1.0, 0.94, 0.90, 1.0, 1.24, 1.20, 1.04, 0.92, 0.80]}
## The Breeds (GLOSSARY: Breed; docs/adr/0009): each is the Adult with a build
## of its own and one mark of its own, in the same two inks. `bend` and `lift` are
## added to every drawing (a hunch, a crouch); `mark` is cut in bone that stays
## bone in Rage, so a Breed still reads when every other cut prints red. The sim
## draws each at its own size (breeds.gd SIZE).
## A Bloater: a smooth black ball on stubs, buboes swollen on its back.
const BLOATER := {"name": "bloater", "girth": 1.08, "long": 0.80, "snout": 0.90, "ear": 0.095, "eye": 0.036, "tail": 0.58, "leg": 0.62, "tufts": 0.5,
	"families": 3, "first": 0.25, "lift": 0.05, "bend": [-4, 4, 0, 2, -2], "mark": "bubo",
	"shape": [1.02, 1.28, 1.40, 1.44, 1.45, 1.42, 1.32, 1.12, 0.84, 0.76, 0.84, 0.82, 0.72]}
## A Plague-bearer: thin and stooped, a great sore open over its loin weeping two
## drips down its flank, and a small one on its shoulder.
const BEARER := {"name": "bearer", "girth": 0.82, "long": 0.90, "snout": 1.10, "ear": 0.10, "eye": 0.038, "tail": 0.70, "leg": 0.78, "tufts": 1.25,
	"families": 6, "first": 0.10, "lift": -0.02, "bend": [6, 6, -6, -12, -10], "mark": "sore",
	"shape": [0.86, 0.94, 1.02, 1.04, 1.06, 1.02, 0.98, 0.96, 0.78, 0.74, 0.80, 0.80, 0.70]}
## A Sewer Brute: shoulders over its head, the head slung low, a notch cut in
## the hump. Grown into a Sewer King (breeds.gd), it wears a crown of its meals'
## ribs: shown from `king_from`, its drawn size (0.92 x 1.6) grown by one and a
## half meals (breeds.gd KING_SIZE 0.16).
const BRUTE := {"name": "brute", "girth": 0.96, "long": 0.90, "snout": 1.0, "ear": 0.095, "eye": 0.034, "tail": 0.70, "leg": 0.92, "tufts": 1.1,
	"families": 6, "first": 0.10, "lift": 0.02, "bend": [14, 14, -10, -24, -16], "mark": "notch", "king_from": 1.83,
	"shape": [0.84, 0.90, 0.98, 1.04, 1.18, 1.32, 1.36, 1.20, 0.88, 0.80, 0.86, 0.84, 0.74]}
## A Runner: long and low, a thin head, a slash down its back.
const RUNNER := {"name": "runner", "girth": 0.72, "long": 1.30, "snout": 1.22, "ear": 0.082, "eye": 0.034, "tail": 1.12, "leg": 0.98, "tufts": 0.8,
	"families": 6, "first": 0.10, "lift": -0.07, "bend": [-14, -4, 8, 8, 10], "mark": "slash",
	"shape": [0.86, 0.92, 1.0, 1.0, 1.0, 0.98, 0.94, 0.90, 0.76, 0.72, 0.80, 0.78, 0.70]}
## Wrath's sludge (bosses/sludge.gd): the Adult gone to tar and turned on us. Low
## and slumped, the haunch heavy and the head slung; no bone raked along its back
## but tar running down its flanks to drops, a wet sheen down the ridge, tongues of
## it hanging off its belly. Its eyes and its rim the enemy's ink, never red.
const SLUDGE := {"name": "sludge", "girth": 0.86, "long": 0.86, "snout": 1.10, "ear": 0.090, "eye": 0.048, "tail": 0.74, "leg": 0.78, "tufts": 1.15,
	"families": 4, "first": 0.0, "lift": -0.03, "bend": [6, 4, -8, -12, -10], "sludge": true,
	"shape": [0.92, 1.04, 1.14, 1.14, 1.10, 1.04, 0.98, 0.94, 0.76, 0.72, 0.78, 0.76, 0.66]}
## Its drawings in the rows the Colony's shader counts on: standing low, four slinking
## (the trot), four at a gallop, two biting (the meal's: the lunge in, then the worry),
## two melting (the tug's: slumping, then gone to a puddle).
const SLUDGE_STAND := {"bend": [22, 4, -16, -18, -22], "fore": [[-0.06, 0.0], [0.02, 0.0]], "hind": [[0.04, 0.0], [-0.04, 0.0]], "lift": -0.06, "tail": [0.34, 0.02]}
const SLUDGE_BITE := [
	{"bend": [10, 14, 8, 14, 26], "fore": [[-0.36, 0.18], [-0.28, 0.14]], "hind": [[0.30, 0.0], [0.36, 0.0]], "lift": 0.06, "tail": [0.06, 0.10], "bite": 1.0},
	{"bend": [26, 8, -22, -26, -30], "turn": [0, 4, 10, 18, 26], "fore": [[-0.16, 0.0], [-0.06, 0.0]], "hind": [[0.06, 0.0], [0.12, 0.0]], "lift": -0.06, "tail": [0.40, 0.04], "bite": 0.7},
]
const SLUDGE_MELT := [
	{"bend": [16, 2, -20, -22, -24], "fore": [[-0.12, 0.0], [-0.02, 0.0]], "hind": [[0.10, 0.0], [0.02, 0.0]], "lift": -0.08, "tail": [0.40, 0.02], "melt": 0.45},
	{"bend": [6, 0, -8, -10, -12], "fore": [[-0.20, 0.0], [-0.10, 0.0]], "hind": [[0.18, 0.0], [0.10, 0.0]], "lift": -0.10, "tail": [0.46, 0.02], "melt": 1.0},
]
## Tar run down the flanks to a drop: [the families that wear it, its path [along,
## off the ridge], the drop's half width]. Families 1 to 3 (bits 2, 4, 8).
const TAR_RUNS := [
	[14, [[6.3, 0.40], [6.1, 0.85], [5.9, 1.38]], 0.034], [6, [[4.9, 0.30], [4.7, 0.80], [4.4, 1.42]], 0.042],
	[10, [[3.6, 0.46], [3.4, 0.95], [3.1, 1.46]], 0.036], [12, [[5.6, 0.36], [5.4, 0.90], [5.2, 1.32]], 0.030],
	[14, [[5.8, -0.38], [5.6, -0.86], [5.4, -1.38]], 0.036], [6, [[4.2, -0.32], [4.0, -0.84], [3.7, -1.44]], 0.042],
	[10, [[5.0, -0.42], [4.8, -0.90], [4.6, -1.30]], 0.030], [12, [[3.2, -0.40], [3.0, -0.92], [2.7, -1.42]], 0.034],
	[8, [[2.4, 0.30], [2.2, 0.80], [1.9, 1.22]], 0.028], [2, [[7.2, -0.30], [7.0, -0.70], [6.8, -1.08]], 0.026],
]
## Every Adult's kind by Breed, the plain one first (the sim's Breed numbers).
const BREEDS := [ADULT, BLOATER, BEARER, BRUTE, RUNNER]
## The bone rim, metres at the size of one.
const RIM := 0.045

## Rows of the pose texture: one standing drawing, four trotting, four galloping,
## two at a meal, two at a tug (colony_cut.gdshaderinc counts on this order).
const STAND := {"bend": [30, 6, -20, -8, -14], "fore": [[-0.04, 0.0], [0.03, 0.0]], "hind": [[0.03, 0.0], [-0.04, 0.0]], "lift": -0.04, "tail": [0.30, 0.03]}
const MEAL := [
	{"bend": [44, 16, -46, -40, -44], "fore": [[-0.06, 0.0], [0.0, 0.0]], "hind": [[0.06, 0.0], [0.0, 0.0]], "lift": -0.06, "tail": [0.36, 0.02]},
	{"bend": [26, 10, -12, 6, 2], "fore": [[0.06, 0.0], [0.10, 0.0]], "hind": [[0.10, 0.0], [0.04, 0.0]], "lift": -0.04, "tail": [0.22, 0.06]},
]
## Two at a tug, the lesser gnaws' (gnaws.gd): the jaws set low in the body and the
## rat braced back on its haunches, forefeet planted out in front; then the wrench,
## the head thrown up and aside with what it tore and the forefeet skidding.
const TUG := [
	{"bend": [10, 0, -16, -34, -40], "turn": [0, 2, 4, 6, 8], "fore": [[-0.20, 0.0], [-0.14, 0.0]], "hind": [[-0.06, 0.0], [0.0, 0.0]], "lift": -0.10, "tail": [0.42, 0.02]},
	{"bend": [4, -4, -2, 8, 6], "turn": [0, -4, -10, -20, -28], "fore": [[-0.28, 0.04], [-0.16, 0.0]], "hind": [[-0.10, 0.0], [-0.04, 0.0]], "lift": -0.12, "tail": [0.46, 0.05]},
]

## Bone slivers raked back along the back, the knife going in at the front and
## running out to nothing behind: where along the spine, how far off the ridge
## (+ toward the right flank), how many joints long, how wide, how far the tip
## drifts round. They come in groups that each follow one form, and a family is
## a few groups: [the families that cut this group, its gouges].
const ADULT_GROUPS := [
	# The ridge: two broken rows each side of it, longest at the hump.
	[[0, 2], [[6.3, 0.42, 1.2, 0.017, 0.04], [5.2, 0.36, 1.9, 0.021, 0.02], [3.9, 0.46, 1.6, 0.019, 0.05],
		[5.8, -0.40, 1.5, 0.019, -0.03], [4.6, -0.44, 2.2, 0.022, -0.04], [3.3, -0.34, 1.1, 0.016, -0.02]]],
	# The flanks, a row each side lower down.
	[[0, 4], [[5.5, 0.98, 1.4, 0.019, 0.10], [4.3, 1.04, 2.0, 0.021, 0.12], [5.0, -0.96, 1.8, 0.020, -0.10], [3.7, -1.08, 1.3, 0.018, -0.12]]],
	# The haunch: one long gouge curving down each hip.
	[[0, 3, 5], [[2.9, 1.40, 1.6, 0.019, 0.42], [2.7, -1.34, 1.4, 0.018, -0.40]]],
	# The eel: one broken line straight down the ridge.
	[[1, 4], [[7.4, 0.04, 1.6, 0.024, 0.01], [5.8, -0.05, 2.2, 0.027, -0.02], [3.6, 0.06, 1.7, 0.023, 0.03]]],
	# Streaks low along the flanks, long and level.
	[[1, 3], [[6.1, 1.22, 2.6, 0.020, 0.06], [4.7, 1.42, 1.9, 0.018, 0.10], [5.7, -1.28, 2.3, 0.020, -0.05], [4.1, -1.18, 1.5, 0.017, -0.08]]],
	# The saddle: sweeps off the shoulders and down round the ribs.
	[[2], [[6.7, 0.22, 1.5, 0.023, 0.80], [6.5, -0.28, 1.4, 0.022, -0.74], [7.0, 0.74, 0.9, 0.018, 0.40]]],
	# The rump raked in a fan.
	[[3], [[3.0, 0.28, 1.2, 0.021, 0.18], [2.5, 0.78, 1.3, 0.019, 0.40], [3.2, -0.52, 1.4, 0.020, -0.26], [2.2, -0.98, 1.0, 0.017, -0.46]]],
	# The scruff standing up behind the ears.
	[[1, 2, 5], [[8.0, 0.30, 0.8, 0.016, 0.05], [7.8, -0.24, 0.7, 0.015, -0.06], [7.6, 0.62, 0.7, 0.014, 0.12]]],
	# Two great slashes, one each side.
	[[5], [[6.0, 0.62, 3.2, 0.034, 0.22], [5.3, -0.72, 2.8, 0.031, -0.26]]],
]
const PUP_GROUPS := [
	[[0], [[4.6, 0.50, 1.8, 0.026, 0.08], [4.1, -0.58, 1.6, 0.024, -0.08], [3.3, 1.20, 1.3, 0.022, 0.36]]],
	[[1], [[5.0, 0.04, 2.2, 0.028, 0.0], [3.2, -1.15, 1.2, 0.022, -0.34]]],
	[[2], [[4.8, 1.02, 2.0, 0.024, 0.06], [4.3, -1.08, 1.8, 0.024, -0.06], [7.6, 0.20, 0.8, 0.020, 0.04]]],
]
## Locks that break the rim along the flanks and the rump: along, round, length.
const LOCKS := [[2.0, 0.12, 1.0], [3.3, -0.10, 1.0], [4.7, 0.18, 0.8], [2.6, PI - 0.08, 1.0], [3.9, PI + 0.12, 0.9],
	[5.3, PI - 0.20, 0.7], [1.2, PI * 0.5 + 0.9, 0.8], [1.3, PI * 0.5 - 1.1, 0.7], [7.9, -0.15, 0.6], [8.0, PI + 0.2, 0.55]]
## The locks a sleek rat has lost, and a shaggy one's more.
const SLEEK := [1, 4, 6, 8]
const SHAGGY := [[2.4, 0.38, 1.2], [3.7, PI - 0.36, 1.1], [4.4, -0.22, 1.0], [5.0, PI + 0.26, 0.9], [6.0, 0.06, 0.85],
	[6.4, PI - 0.02, 0.8], [1.7, PI * 0.5 + 0.35, 1.0]]
## Bone splashes, cleared with a few broad strokes of the knife side by side: a
## band over the shoulders, a patch down the right flank or one on the left of
## the rump. Which, where along, off the ridge, how far along, how far round,
## how many strokes.
const SPLASHES := [[T_SADDLE, 5.4, -0.05, 0.75, 1.40, 7], [T_FLANK, 4.4, 0.95, 0.90, 0.55, 5], [T_RUMP, 2.6, -0.45, 0.70, 0.85, 6]]
const PUP_SPLASHES := [[T_SADDLE, 5.0, -0.05, 0.70, 1.35, 6], [T_FLANK, 4.1, 0.90, 0.80, 0.60, 5], [T_RUMP, 2.6, -0.40, 0.60, 0.85, 5]]
## Where each stroke goes in, how long it runs and how broad it is, broken.
const STROKE_IN := [0.3, 0.9, 0.55, 1.0, 0.2, 0.75, 0.45]
const STROKE_LONG := [0.6, 0.2, 0.9, 0.5, 1.0, 0.35, 0.7]
const STROKE_WIDE := [0.4, 0.8, 0.6, 1.0, 0.7, 0.3, 0.5]
## Scars, as [along, off the ridge] through the hide, kept high where the page
## sees them: a slash across the shoulders with a kink at the ridge, three claws
## across the right haunch, and down through a lost left eye.
const SCAR := [[5.65, 0.90], [5.25, 0.32], [5.12, 0.05], [4.72, -0.45], [4.40, -0.88]]
const CLAWS := [[[3.55, 0.30], [3.42, 0.85], [3.30, 1.30]], [[3.12, 0.24], [2.98, 0.80], [2.86, 1.38]], [[2.70, 0.40], [2.60, 0.85], [2.52, 1.18]]]
const BLIND := [[9.70, -0.20], [9.36, -0.66], [9.02, -1.02]]

static var _baked := {}
static var _with_rim: Dictionary[Mesh, ArrayMesh] = {}
## Drawings cut ahead on a worker, waiting to be made into their texture and mesh
## (cut_ahead(): bosses/sludge.gd warm()), by the kind's name.
static var _cut := {}
static var _guard := Mutex.new()


## The cut, each corner with a second place a pull may take it to (by default
## where it is).
class Cut extends Block:
	var alts := PackedVector3Array()

	func tri(a: Vector3, b: Vector3, c: Vector3, ink: Color, heart: Vector3) -> void:
		pulled(a, b, c, a, b, c, ink, heart)

	## A triangle that a pull carries from a, b, c to a2, b2, c2.
	func pulled(a: Vector3, b: Vector3, c: Vector3, a2: Vector3, b2: Vector3, c2: Vector3, ink: Color, heart: Vector3) -> void:
		var away := (c - a).cross(b - a).dot((a + b + c) / 3.0 - heart) >= 0.0
		points.append(a)
		alts.append(a2)
		points.append(b if away else c)
		alts.append(b2 if away else c2)
		points.append(c if away else b)
		alts.append(c2 if away else b2)
		for k in 3:
			colors.append(ink)

	func pulled_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, a2: Vector3, b2: Vector3, c2: Vector3, d2: Vector3, ink: Color, heart: Vector3) -> void:
		pulled(a, b, c, a2, b2, c2, ink, heart)
		pulled(a, c, d, a2, c2, d2, ink, heart)


## Every drawing, in the texture's order.
static func drawings() -> Array[Dictionary]:
	var out: Array[Dictionary] = [STAND]
	for k in Rats.RUN.size():
		out.append(_trot(Rats.RUN[k]))
	for k in Rats.RUN.size():
		var run: Dictionary = (Rats.RUN[k] as Dictionary).duplicate(true)
		run.lift = float(run.lift) - 0.04
		out.append(run)
	for meal: Dictionary in MEAL:
		out.append(meal)
	for tug: Dictionary in TUG:
		out.append(tug)
	return out


## The sludge's drawings, in the same rows.
static func sludge_drawings() -> Array[Dictionary]:
	var out: Array[Dictionary] = [SLUDGE_STAND]
	for k in Rats.RUN.size():
		var slink := _trot(Rats.RUN[k])
		slink.lift = float(slink.lift) - 0.03
		out.append(slink)
	for k in Rats.RUN.size():
		var run: Dictionary = (Rats.RUN[k] as Dictionary).duplicate(true)
		run.lift = float(run.lift) - 0.05
		out.append(run)
	for bite: Dictionary in SLUDGE_BITE:
		out.append(bite)
	for melt: Dictionary in SLUDGE_MELT:
		out.append(melt)
	return out


## Half a gallop, from standing.
static func _trot(run: Dictionary) -> Dictionary:
	var out := {"bend": [], "fore": [], "hind": [], "lift": -0.04 + float(run.lift) * 0.4}
	for k in 5:
		(out.bend as Array).append(lerpf(float(STAND.bend[k]), float(run.bend[k]), 0.5))
	for leg: String in ["fore", "hind"]:
		for k in 2:
			var step: Array = run[leg][k]
			var rest: Array = STAND[leg][k]
			(out[leg] as Array).append([lerpf(float(rest[0]), float(step[0]), 0.5), float(step[1]) * 0.5])
	var tail: Array = run.tail
	out.tail = [lerpf(0.30, float(tail[0]), 0.5), lerpf(0.03, float(tail[1]), 0.5)]
	return out


## The two batches' looks: [adult mesh, adult ink, pup mesh, pup ink].
static func looks() -> Array:
	var out := []
	for kind: Dictionary in [ADULT, PUP]:
		var baked := bake(kind)
		out.append(baked[0])
		out.append(ink(baked[1] as Texture2D, kind))
	return out


## The sim's coats as seeds (ColonySim configure keys). A brown coat runs from
## green to blue, so its blue share is where the rat falls in its run of looks;
## a hit bleeds it toward pure red and leaves that share be. The piebald one in
## five is pale blue, past every seed, and keeps the old cut.
static func palette() -> Dictionary:
	return {"coat_brown": Color(0.0, 1.0, 0.0), "coat_dark": Color(0.0, 0.0, 1.0), "coat_cream": Color(0.0, 0.0, 0.0),
		"coat_light": Color(0.0, 0.1, 0.9), "hurt_red": Color(1.0, 0.0, 0.0)}


## A coat in that palette for a rat drawn outside the sim: `h` as the sim's own
## (0.2 to 1), bled `hurt` toward red; alpha the standing pose.
static func coat(h: float, hurt: float) -> Color:
	return Color(hurt, (1.0 - h * 0.5) * (1.0 - hurt), h * 0.5 * (1.0 - hurt), 0.25)


## What the shader makes of seed `u` for a kind, for films and checks: {"family",
## and each T_* the rat has: true}. It mirrors colony_cut.gdshaderinc die(),
## family_of() and trait_of(); change them together. A pup has no scars, torn
## ears or bitten tail.
static func traits(u: float, kind: Dictionary) -> Dictionary:
	var out := {"family": 0}
	if u < 0.0:
		return out
	var first: float = kind.first
	var d := die(u, 1)
	var many: int = kind.families
	out.family = 0 if d < first else 1 + mini(int((d - first) / (1.0 - first) * (many - 1)), many - 2)
	var splash := die(u, 2) >= 0.08 and die(u, 3) < 0.16
	var scar := die(u, 5) < 0.13 and not kind.has("pup")
	var have := {T_PALE: die(u, 2) < 0.08,
		T_SADDLE: splash and int(die(u, 4) * 3.0) == 0, T_FLANK: splash and int(die(u, 4) * 3.0) == 1, T_RUMP: splash and int(die(u, 4) * 3.0) == 2,
		T_SCAR: scar and int(die(u, 6) * 3.0) == 0, T_CLAWS: scar and int(die(u, 6) * 3.0) == 1, T_ONE_EYE: scar and int(die(u, 6) * 3.0) == 2,
		T_TORN_L: die(u, 7) < 0.07 and not kind.has("pup"), T_TORN_R: die(u, 8) < 0.07 and not kind.has("pup"),
		T_DOCKED: die(u, 9) < 0.09 and not kind.has("pup"), T_SHAGGY: die(u, 10) < 0.25, T_SLEEK: die(u, 10) > 0.75}
	for g: int in have:
		if have[g]:
			out[g] = true
	return out


## The shader's die k for seed u: a rate and an offset of its own per die.
static func die(u: float, k: int) -> float:
	var h := (k * 747796405 + 2891336453) & 0xFFFFFFFF
	h = (((h >> ((h >> 28) + 4)) ^ h) * 277803737) & 0xFFFFFFFF
	h = h ^ (h >> 22)
	return fposmod(u * (29.0 + float(h >> 24) * 0.73) + float(h & 65535) / 65536.0, 1.0)


## The seed a coat of the sim's `h` carries (as the shader reads it).
static func seed_of(h: float) -> float:
	return -1.0 if h < 0.2 else clampf((h - 0.2) / 0.8, 0.0, 0.99999)


## The body's ink and, after it, the bone rim round the hide and limbs.
static func ink(poses: Texture2D, kind: Dictionary) -> ShaderMaterial:
	var body := ShaderMaterial.new()
	body.shader = BODY
	var edge := ShaderMaterial.new()
	edge.shader = EDGE
	for m: ShaderMaterial in [body, edge]:
		m.set_shader_parameter("poses", poses)
		m.set_shader_parameter("families", int(kind.families))
		m.set_shader_parameter("first_family", float(kind.first))
	edge.set_shader_parameter("rim_width", RIM)
	if kind.has("king_from"):
		body.set_shader_parameter("king_from", float(kind.king_from))
	body.next_pass = edge
	return body


## The sludge's ink: its eyes, its bite and its rim the enemy's, never red nor bone.
static func ink_sludge(poses: Texture2D) -> ShaderMaterial:
	var body := ink(poses, SLUDGE)
	body.set_shader_parameter("red_color", EnemyInk.KEY)
	var edge := body.next_pass as ShaderMaterial
	edge.set_shader_parameter("bone_color", EnemyInk.KEY)
	edge.set_shader_parameter("red_color", EnemyInk.KEY)
	# Wider than our bone rim, and never under three pixels: at the farthest view a
	# rat is a dozen pixels long, and this is what says which side it is on.
	edge.set_shader_parameter("rim_width", 0.06)
	edge.set_shader_parameter("rim_pixels", 3.0)
	return body


## The rat in one drawing, every variant in it: [hide and limbs, what lies on them].
static func cut(kind: Dictionary, drawing: Dictionary) -> Array:
	var skin := Cut.new()
	var marks := Cut.new()
	var pose := _posed(kind, drawing)
	var sp := spine(kind, pose)
	if kind.has("sludge"):
		_hide(skin, sp, kind)
		_tar(marks, sp)
		_head(marks, sp, kind)
		_maw(marks, sp, float(drawing.get("bite", 0.0)))
		for flank: float in [-1.0, 1.0]:
			var k := 0 if flank < 0.0 else 1
			_leg(skin, marks, sp, kind, flank, pose.fore[k], true)
			_leg(skin, marks, sp, kind, flank, pose.hind[k], false)
		_tail(marks, sp, kind, pose.get("tail", [0.2, 0.1]))
		for part: Cut in [skin, marks]:
			_melt(part, float(drawing.get("melt", 0.0)))
		return [skin, marks]
	_hide(skin, sp, kind)
	_fur(marks, sp, kind)
	_head(marks, sp, kind)
	for flank: float in [-1.0, 1.0]:
		var k := 0 if flank < 0.0 else 1
		_leg(skin, marks, sp, kind, flank, pose.fore[k], true)
		_leg(skin, marks, sp, kind, flank, pose.hind[k], false)
	_tail(marks, sp, kind, pose.get("tail", [0.2, 0.1]))
	match String(kind.get("mark", "")):
		"bubo": _buboes(marks, sp, kind)
		"sore": _sore(marks, sp, kind)
		"notch": _notch(marks, sp, kind)
		"slash": _scar(marks, sp, SLASH, 0.046, role(PATCH))
	if kind.has("king_from"):
		_crown(marks, sp, kind)
	return [skin, marks]


## A drawing bent and raised by the kind's own carriage.
static func _posed(kind: Dictionary, pose: Dictionary) -> Dictionary:
	if not kind.has("bend"):
		return pose
	var out: Dictionary = pose.duplicate(true)
	var bend: Array = out.bend
	var add: Array = kind.bend
	for k in 5:
		bend[k] = float(bend[k]) + float(add[k])
	out.lift = float(out.get("lift", 0.0)) + float(kind.get("lift", 0.0))
	return out


## The sludge's coat: a wet sheen cut down the ridge, broken where the back rounds,
## and the tar running down its flanks to drops, which runs going by its family.
static func _tar(marks: Cut, sp: Rats.Spine) -> void:
	_scar(marks, sp, [[7.7, 0.12], [6.9, 0.04], [6.0, -0.02], [5.2, 0.06]], 0.032, role(CUT))
	_scar(marks, sp, [[4.6, 0.10], [3.9, 0.02], [3.1, -0.06], [2.4, 0.02]], 0.028, role(CUT))
	for run: Array in TAR_RUNS:
		_drip(marks, sp, run[1], float(run[2]), int(run[0]))


## Its bite: the jaws thrown open `gape` (0 shut, the whole of it closed to nothing),
## the throat between them the enemy's ink and two fangs of bone above and below.
static func _maw(marks: Cut, sp: Rats.Spine, gape: float) -> void:
	var f := sp.frame[11]
	var tip := sp.at[Rats.NOSE] - f.z * 0.01
	var hinge := sp.at[9]
	var mid := hinge.lerp(tip, 0.55)
	var low := tip - f.y * 0.10 * gape - f.z * 0.04 * gape
	var throat := tip.lerp(low, 0.5) - f.z * 0.10 * gape + f.y * 0.03 * gape
	var w := f.x * 0.060 * gape
	marks.tri(hinge + f.y * 0.02, mid + w + f.y * 0.04 * gape, throat, role(EYE), mid - f.y)
	marks.tri(hinge + f.y * 0.02, throat, mid - w + f.y * 0.04 * gape, role(EYE), mid - f.y)
	for side: float in [-1.0, 1.0]:
		var top := tip + f.x * side * 0.026
		marks.tri(top - f.z * 0.016, top + f.z * 0.016, top - (f.y * 0.06 + f.z * 0.05) * gape - f.z * 0.014, role(PATCH), top + f.y)
		var foot := low + f.x * side * 0.022
		marks.tri(foot - f.z * 0.014, foot + f.z * 0.014, foot + (f.y * 0.05 - f.z * 0.04) * gape - f.z * 0.012, role(PATCH), foot - f.y)


## Melting `much` (0 not at all, 1 a puddle): every corner sunk toward the ground and
## spread, the eyes going out.
static func _melt(part: Cut, much: float) -> void:
	if much <= 0.0:
		return
	for i in part.points.size():
		part.points[i] = _sunk(part.points[i], much)
		part.alts[i] = _sunk(part.alts[i], much)
	for i in range(0, part.points.size(), 3):
		if roundi(part.colors[i].r * 8.0) != EYE:
			continue
		var heart := (part.points[i] + part.points[i + 1] + part.points[i + 2]) / 3.0
		for k in 3:
			part.points[i + k] = part.points[i + k].lerp(heart, minf(1.0, much * 1.6))
			part.alts[i + k] = part.points[i + k]


static func _sunk(p: Vector3, much: float) -> Vector3:
	return Vector3(p.x * (1.0 + 0.65 * much), 0.03 + (p.y - 0.03) * (1.0 - 0.86 * much), p.z * (1.0 + 0.14 * much))


## A Runner's slash: from behind the left ear, over the ridge, down the right hip
## ([along, off the ridge]).
const SLASH := [[7.0, -0.66], [5.7, -0.34], [4.3, 0.06], [3.0, 0.44], [2.1, 0.74]]


## Buboes swollen on a Bloater's back, each lit as a knife lifts a dome: a thick
## crescent of bone on its ridge side dying to nothing round its foot, the rest
## left black. Where they sit goes by the rat's family, so no two neighbours wear
## the same: [family mask, along, off the ridge, radius in metres]...
const BUBOES := [
	[1, 4.3, -0.42, 0.125], [1, 2.5, 0.66, 0.080],
	[2, 5.5, 0.40, 0.115], [2, 3.0, -0.70, 0.090], [2, 1.9, 0.30, 0.060],
	[4, 5.0, -0.78, 0.095], [4, 3.7, -0.86, 0.110], [4, 2.4, -0.62, 0.070], [4, 3.9, 0.50, 0.060],
]
static func _buboes(marks: Cut, sp: Rats.Spine, kind: Dictionary) -> void:
	var k := 0
	for b: Array in BUBOES:
		_bubo(marks, sp, kind, float(b[1]), float(b[2]), float(b[3]), int(b[0]), k)
		k += 1


static func _bubo(marks: Cut, sp: Rats.Spine, kind: Dictionary, s: float, off: float, r: float, fams: int, n: int) -> void:
	var i := clampi(roundi(s), 0, Rats.NOSE - 1)
	var ds: float = r / (float(Rats.JOINTS[i][0]) * float(kind.long))
	var da := r / maxf(sp.size[i].x, 0.05)
	var a0 := PI * 0.5 - off
	# Lit on the side toward the ridge, and a little toward the head.
	var lit := (PI * 0.5 if off < 0.0 else -PI * 0.5) - 0.35 * signf(off)
	var ink := role(PATCH, 0, 0, fams)
	var outer: Array[Vector3] = []
	var inner: Array[Vector3] = []
	var steps := 8
	for k in steps + 1:
		var u := k / float(steps)
		var t := lit + lerpf(-2.5, 2.5, u)
		var thick := pow(sin(PI * u), 1.4) * (0.62 + 0.10 * sin(n * 2.3 + k * 1.7))
		var wob := 1.0 + 0.07 * sin(n * 1.9 + k * 2.9)
		outer.append(sp.hide(s + cos(t) * ds * wob, a0 + sin(t) * da * wob, 0.020))
		inner.append(sp.hide(s + cos(t) * ds * wob * (1.0 - thick), a0 + sin(t) * da * wob * (1.0 - thick), 0.022))
	for k in steps:
		marks.quad(outer[k], outer[k + 1], inner[k + 1], inner[k], ink, sp.middle(s))


## A Plague-bearer's sores, cut in bone: a great one open over its loin, a ragged
## lip round a black pit, weeping drips down and back along the flank that swell
## to a drop as they run; and a small crescent on a shoulder, open toward the tail,
## with one short drip. Where they sit goes by the rat's family, so the swarm is
## not printed with one stamp: [family mask, along, off the ridge, radius, where
## the lip breaks (0 toward the head, PI/2 down the left side) and by how much
## either way, [[a drip's path [along, off the ridge] from the lip, the drop's
## half width]...]].
const SORES := [
	[21, 3.95, -0.36, 0.150, -PI * 0.25, 0.35, [[[[3.62, -0.95], [3.25, -1.22], [2.80, -1.58]], 0.040], [[[4.26, -0.97], [4.05, -1.18], [3.78, -1.40]], 0.030]]],
	[42, 4.55, 0.30, 0.130, PI * 0.75, 0.35, [[[[4.40, 0.95], [4.05, 1.25], [3.60, 1.55]], 0.038], [[[4.92, 0.98], [4.76, 1.20], [4.55, 1.38]], 0.028]]],
	[11, 6.20, 0.55, 0.085, PI, 0.85, [[[[6.08, 1.04], [5.92, 1.22], [5.70, 1.42]], 0.024]]],
	[52, 6.10, -0.62, 0.075, PI, 0.90, [[[[5.98, -1.08], [5.82, -1.26], [5.62, -1.44]], 0.022]]],
]
## The lip's thickness round the pit, a share of its radius: never even.
const LIP := [0.42, 0.70, 0.34, 0.76, 0.52, 0.30, 0.68, 0.48, 0.74, 0.40, 0.62, 0.36, 0.56]
static func _sore(marks: Cut, sp: Rats.Spine, kind: Dictionary) -> void:
	for sore: Array in SORES:
		var fams: int = sore[0]
		_pit(marks, sp, kind, float(sore[1]), float(sore[2]), float(sore[3]), float(sore[4]), float(sore[5]), fams)
		for drip: Array in sore[6]:
			_drip(marks, sp, drip[0], float(drip[1]), fams)


## A sore at `s`, `off`: a lip of bone `r` round, broken at `gap_at` by `gap`
## radians either way, each end running out to a point.
static func _pit(marks: Cut, sp: Rats.Spine, kind: Dictionary, s: float, off: float, r: float, gap_at: float, gap: float, fams: int) -> void:
	var i := clampi(roundi(s), 0, Rats.NOSE - 1)
	var ds: float = r / (float(Rats.JOINTS[i][0]) * float(kind.long))
	var da := r / maxf(sp.size[i].x, 0.05)
	var a0 := PI * 0.5 - off
	var steps := LIP.size() - 1
	var outer: Array[Vector3] = []
	var inner: Array[Vector3] = []
	for k in steps + 1:
		var u := k / float(steps)
		var t := gap_at + lerpf(gap, TAU - gap, u)
		var thick := float(LIP[k]) * pow(sin(PI * u), 0.4)
		var wob := 1.0 + 0.08 * sin(k * 2.7 + s)
		outer.append(sp.hide(s + cos(t) * ds * wob, a0 + sin(t) * da * wob, 0.020))
		inner.append(sp.hide(s + cos(t) * ds * wob * (1.0 - thick), a0 + sin(t) * da * wob * (1.0 - thick), 0.022))
	for k in steps:
		marks.quad(outer[k], outer[k + 1], inner[k + 1], inner[k], role(PATCH, 0, 0, fams), sp.middle(s))


## A drip of bone over the hide through `path` ([along, off the ridge]): thin from
## the lip, swelling as it runs to a drop `drop` wide, rounded at its foot.
static func _drip(marks: Cut, sp: Rats.Spine, path: Array, drop: float, fams: int) -> void:
	var steps := 10
	var last := path.size() - 1
	var centre: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for k in steps + 1:
		var t := float(k) / steps * last
		var i := mini(int(t), last - 1)
		var f := t - i
		var s := lerpf(float(path[i][0]), float(path[i + 1][0]), f)
		var a := PI * 0.5 - lerpf(float(path[i][1]), float(path[i + 1][1]), f)
		centre.append(sp.hide(s, a, 0.019))
		outs.append(sp.out(s, a))
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	for k in steps + 1:
		var u := float(k) / steps
		var along := centre[mini(k + 1, steps)] - centre[maxi(k - 1, 0)]
		var w := drop * (0.30 + 0.70 * pow(u, 1.6))
		if u > 0.72:
			w *= sqrt(maxf(0.0, 1.0 - pow((u - 0.72) / 0.28, 2.0)))
		var side := outs[k].cross(along).normalized() * w
		left.append(centre[k] + side)
		right.append(centre[k] - side)
	for k in steps:
		marks.quad(left[k], left[k + 1], right[k + 1], right[k], role(PATCH, 0, 0, fams), centre[k] - outs[k] * 0.1)

## A Sewer Brute's notch: a wedge of bone cut out of the hump, its broad end
## toothed across the shoulders, its point running back along the ridge.
const NOTCH_BASE := [[6.05, -0.52], [6.30, -0.30], [6.08, -0.10], [6.36, 0.12], [6.12, 0.34], [6.02, 0.44]]
static func _notch(marks: Cut, sp: Rats.Spine, _kind: Dictionary) -> void:
	var apex := sp.hide(4.35, PI * 0.5 - 0.10, 0.016)
	var heart := sp.middle(5.2)
	for k in NOTCH_BASE.size() - 1:
		var a: Array = NOTCH_BASE[k]
		var b: Array = NOTCH_BASE[k + 1]
		marks.tri(apex, sp.hide(float(a[0]), PI * 0.5 - float(a[1]), 0.016), sp.hide(float(b[0]), PI * 0.5 - float(b[1]), 0.016), role(PATCH), heart)


## A Sewer King's crown: the ribs of its meals worn through its hide across the
## shoulders, curved horns of bone that stand out from the hump on every side and
## curl back at their tips, a broken ring that reads from the roofs as a spiked
## collar; the one on the ridge snapped short. Shown on a King alone (T_KING);
## bone, so it stays bone in Rage. [along, off the ridge, length, half width at
## the root, snapped].
const CROWN := [[5.05, -1.28, 0.44, 0.062, 0], [5.55, -0.78, 0.56, 0.068, 0], [5.85, -0.12, 0.20, 0.064, 1],
	[5.65, 0.50, 0.58, 0.070, 0], [5.20, 1.00, 0.40, 0.060, 0], [4.70, 1.34, 0.26, 0.052, 0]]
static func _crown(marks: Cut, sp: Rats.Spine, _kind: Dictionary) -> void:
	var ink := role(PATCH, T_KING)
	for spike: Array in CROWN:
		var s: float = spike[0]
		var a := PI * 0.5 - float(spike[1])
		var long: float = spike[2]
		var wide: float = spike[3]
		var f := sp.turn_at(s)
		var out := sp.out(s, a)
		var root := sp.hide(s, a, -0.012)
		var rise := (out * 0.9 + f.y * 0.5 + f.z * 0.08).normalized()
		var curl := (out * 0.7 + f.y * 0.05 + f.z * 0.55).normalized()
		var knee := root + rise * long * 0.55
		var p := rise.cross(f.z).normalized()
		var q := rise.cross(p).normalized()
		var base: Array[Vector3] = []
		var mid: Array[Vector3] = []
		for k in 3:
			var t := PI * 0.5 + TAU * k / 3.0
			var ring := p * cos(t) + q * sin(t)
			base.append(root + ring * wide)
			mid.append(knee + ring * wide * 0.6)
		for k in 3:
			marks.quad(base[k], base[(k + 1) % 3], mid[(k + 1) % 3], mid[k], ink, (root + knee) * 0.5)
		if int(spike[4]) == 1:
			# Broken off: a splintered stump, one corner standing above the rest.
			var cap: Array[Vector3] = []
			for k in 3:
				cap.append(mid[k] + curl * long * (0.42 if k == 1 else 0.10))
			for k in 3:
				marks.quad(mid[k], mid[(k + 1) % 3], cap[(k + 1) % 3], cap[k], ink, knee + curl * long * 0.05)
			marks.tri(cap[0], cap[1], cap[2], ink, knee)
		else:
			var tip := knee + curl * long * 0.45
			for k in 3:
				marks.tri(mid[k], mid[(k + 1) % 3], tip, ink, knee.lerp(tip, 0.3))

static func spine(kind: Dictionary, pose: Dictionary) -> Rats.Spine:
	var sp := Rats.Spine.new(pose, kind)
	var shape: Array = kind.shape
	var snout: float = kind.snout
	for i in Rats.JOINTS.size():
		var wide := float(shape[i])
		sp.size[i] = Vector2(sp.size[i].x * wide, sp.size[i].y * lerpf(1.0, wide, 0.5))
	for i in range(9, Rats.JOINTS.size()):
		sp.at[i] = sp.at[8] + (sp.at[i] - sp.at[8]) * snout
	return sp


## A triangle's role and its tags: shown by `show`, pulled by `pull` (T_* codes),
## cut only by the families in the mask `fams` (0: every family).
static func role(of: int, show := 0, pull := 0, fams := 0) -> Color:
	return Color(of / 8.0, (show + 128) / 256.0, (pull + 128) / 256.0, fams / 256.0)


static func _hide(b: Cut, sp: Rats.Spine, kind: Dictionary) -> void:
	var sides := 8
	var last: Array[Vector3] = []
	for i in Rats.JOINTS.size():
		var ring: Array[Vector3] = []
		for k in sides:
			ring.append(sp.at[i] + sp._round(i, TAU * k / sides, 0.0))
		if i > 0:
			var heart := (sp.at[i] + sp.at[i - 1]) * 0.5
			for k in sides:
				var n := (k + 1) % sides
				b.quad(last[k], last[n], ring[n], ring[k], role(HIDE), heart)
		last = ring
	var nose := Rats.NOSE
	for k in sides:
		var n := (k + 1) % sides
		b.tri(sp.at[0] + sp.frame[0].z * 0.03, sp.at[0] + sp._round(0, TAU * k / sides, 0.0), sp.at[0] + sp._round(0, TAU * n / sides, 0.0), role(HIDE), sp.at[1])
		b.tri(sp.at[nose] - sp.frame[nose].z * 0.03, last[k], last[n], role(HIDE), sp.at[nose - 1])
	# The edge of the coat: locks standing off the flanks, the rump and the cheeks;
	# a sleek rat has lost some, a shaggy one has more.
	var much: float = kind.tufts
	if kind.has("sludge"):
		# Tongues of tar hanging off it, where the Adult's locks stand.
		for k in LOCKS.size():
			_tongue(b, sp, LOCKS[k], much, role(HIDE, -T_SLEEK if k in SLEEK else 0))
		for lock: Array in SHAGGY:
			_tongue(b, sp, lock, much * 1.1, role(HIDE, T_SHAGGY))
		return
	for k in LOCKS.size():
		_lock(b, sp, LOCKS[k], much, role(HIDE, -T_SLEEK if k in SLEEK else 0))
	for lock: Array in SHAGGY:
		_lock(b, sp, lock, much * 1.1, role(HIDE, T_SHAGGY))


static func _lock(b: Cut, sp: Rats.Spine, lock: Array, much: float, ink: Color) -> void:
	var s: float = lock[0]
	var a: float = lock[1]
	var long := 0.10 * float(lock[2]) * much
	var wide := 0.036 * much
	var from := sp.hide(s, a, -0.012)
	var n := sp.out(s, a)
	var back := sp.turn_at(s).z
	var side := n.cross(back).normalized()
	var tip := from + back * long + n * long * 0.5
	var foot := from + back * long * 0.2
	b.tri(foot + side * wide, tip, from - back * wide * 1.4, ink, from - n)
	b.tri(foot - side * wide, tip, from - back * wide * 1.4, ink, from - n)
	b.tri(foot + side * wide, foot - side * wide, tip, ink, from + n * 0.2)


## A tongue of tar: a lock that hangs, swelling to a drop at its end.
static func _tongue(b: Cut, sp: Rats.Spine, lock: Array, much: float, ink: Color) -> void:
	var s: float = lock[0]
	var a: float = lock[1]
	var long := 0.11 * float(lock[2]) * much
	var wide := 0.034 * much
	var from := sp.hide(s, a, -0.012)
	var n := sp.out(s, a)
	var back := sp.turn_at(s).z
	var side := n.cross(back).normalized()
	var hang := (n * 0.45 + Vector3.DOWN * 0.8 + back * 0.35).normalized()
	var drop := from + hang * long
	var neck := from + hang * long * 0.55
	b.tri(from + side * wide, neck + side * wide * 0.35, from - side * wide, ink, from - n)
	b.tri(neck + side * wide * 0.35, neck - side * wide * 0.35, from - side * wide, ink, from - n)
	b.tri(neck - side * wide * 0.35, neck + side * wide * 0.35, drop + side * wide * 0.8, ink, from - n)
	b.tri(neck - side * wide * 0.35, drop + side * wide * 0.8, drop - side * wide * 0.8, ink, from - n)
	b.tri(drop - side * wide * 0.8, drop + side * wide * 0.8, drop + hang * wide * 1.4, ink, from - n)


static func _fur(b: Cut, sp: Rats.Spine, kind: Dictionary) -> void:
	var pup := kind.has("pup")
	var c := 0
	for group: Array in (PUP_GROUPS if pup else ADULT_GROUPS):
		var fams := 0
		for f: int in group[0]:
			fams |= 1 << f
		for g: Array in group[1]:
			# Each gouge has dice of its own: an Adult's may be left out, any cut short.
			var ink := role(CUT, 0 if pup else -(T_DROP + c), T_SHORT + c, fams)
			_sliver(b, sp, float(g[0]), PI * 0.5 - float(g[1]), float(g[2]), float(g[3]), float(g[4]), ink)
			c += 1
	for splash: Array in (PUP_SPLASHES if pup else SPLASHES):
		_splash(b, sp, splash)
	if pup:
		return
	_scar(b, sp, SCAR, 0.031, role(CUT, T_SCAR))
	for claw: Array in CLAWS:
		_scar(b, sp, claw, 0.017, role(CUT, T_CLAWS))


## A gouge: the knife goes in at `s`, widest a little behind, and runs `long`
## joints back to nothing, its tip drifting `drift` round the body. Cut short,
## it stops at a little over half.
static func _sliver(b: Cut, sp: Rats.Spine, s: float, a: float, long: float, wide: float, drift: float, ink: Color) -> void:
	var full := _gouge(sp, s, a, long, wide, drift, 0.012)
	var short := _gouge(sp, s, a, long * 0.55, wide * 0.8, drift * 0.6, 0.012)
	b.pulled(full[0], full[1], full[2], short[0], short[1], short[2], ink, full[4])
	b.pulled(full[3], full[1], full[2], short[3], short[1], short[2], ink, full[4])


## A gouge's corners: [where the knife goes in, the widest two, the tip, inside].
static func _gouge(sp: Rats.Spine, s: float, a: float, long: float, wide: float, drift: float, gap: float) -> Array[Vector3]:
	var back := maxf(0.5, s - long)
	var from := sp.hide(s, a, gap)
	var tip := sp.hide(back, a - drift, gap)
	var at := lerpf(s, back, 0.24)
	var widest := sp.hide(at, a - drift * 0.24, gap + 0.003)
	var n := sp.out(at, a)
	var side := n.cross(tip - from).normalized() * wide
	return [from, widest + side, widest - side, tip, widest - n]


## A bone splash, cleared as a woodcutter clears a pale patch: broad strokes side
## by side round the body, raked back, each going in at a point and running out
## to one, so both edges are toothed; the side strokes shorter, and three black
## hairs left standing in it.
static func _splash(b: Cut, sp: Rats.Spine, splash: Array) -> void:
	var which: int = splash[0]
	var s0: float = splash[1]
	var off: float = splash[2]
	var rs: float = splash[3]
	var ra: float = splash[4]
	var n: int = splash[5]
	for j in n:
		var t := j / float(n - 1)
		var side := sin(PI * (j + 0.5) / n)
		var s := s0 + rs * (0.55 + 0.45 * float(STROKE_IN[j]))
		var long := rs * (1.8 + 1.2 * float(STROKE_LONG[j])) * (0.55 + 0.45 * side)
		var wide := (0.050 + 0.020 * float(STROKE_WIDE[j])) * (0.7 + 0.3 * side)
		var a := PI * 0.5 - (off + ra * lerpf(-0.9, 0.9, t))
		var g := _gouge(sp, s, a, long, wide, 0.05 * (t - 0.5), 0.009)
		b.tri(g[0], g[1], g[2], role(PATCH, which), g[4])
		b.tri(g[3], g[1], g[2], role(PATCH, which), g[4])
	for hair: Array in [[0.20, 0.25, 1.0, 0.013], [-0.40, -0.35, 0.8, 0.011], [0.55, -0.10, 0.9, 0.012]]:
		var g := _gouge(sp, s0 + rs * float(hair[0]), PI * 0.5 - (off + ra * float(hair[1])), float(hair[2]), float(hair[3]), 0.04, 0.015)
		b.tri(g[0], g[1], g[2], role(PLAIN, which), g[4])
		b.tri(g[3], g[1], g[2], role(PLAIN, which), g[4])


## A scar: a bone line over the hide through `path` ([along, off the ridge]),
## `wide` at its middle and running out to nothing at both ends.
static func _scar(b: Cut, sp: Rats.Spine, path: Array, wide: float, ink: Color) -> void:
	var steps := 8
	var last := path.size() - 1
	var centre: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for k in steps + 1:
		var t := float(k) / steps * last
		var i := mini(int(t), last - 1)
		var f := t - i
		var s := lerpf(float(path[i][0]), float(path[i + 1][0]), f)
		var a := PI * 0.5 - lerpf(float(path[i][1]), float(path[i + 1][1]), f)
		centre.append(sp.hide(s, a, 0.014))
		outs.append(sp.out(s, a))
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	for k in steps + 1:
		var along := centre[mini(k + 1, steps)] - centre[maxi(k - 1, 0)]
		var w := wide * pow(sin(PI * k / steps), 0.7) * (0.8 if k % 3 == 1 else 1.0)
		var side := outs[k].cross(along).normalized() * w
		left.append(centre[k] + side)
		right.append(centre[k] - side)
	for k in steps:
		b.quad(left[k], left[k + 1], right[k + 1], right[k], ink, centre[k] - outs[k] * 0.1)


static func _head(marks: Cut, sp: Rats.Spine, kind: Dictionary) -> void:
	var pup := kind.has("pup")
	var ahead := -sp.frame[9].z
	for flank: float in [-1.0, 1.0]:
		# Red eyes, high and wide, looking a little up so they are seen from above.
		# The one-eyed rat has lost its left; a scar runs down through where it was.
		var up := PI * 0.5 - flank * (0.70 if not pup else 0.62)
		var eye := sp.hide(9.3, up, 0.010)
		var look := (sp.out(9.3, up) + Vector3.UP * 0.5 + ahead * 0.15).normalized()
		marks.gem(eye, look, float(kind.eye), role(EYE, -T_ONE_EYE if flank < 0.0 and not pup else 0))
		_ear(marks, sp, kind, flank)
	if not pup:
		_scar(marks, sp, BLIND, 0.030, role(CUT, T_ONE_EYE))


## A round ear standing off the skull and open to the sky: black, with a bone
## crescent along its far lip and a slit down to the root, so that the hollow
## never reads as an eye. A torn ear (never a pup's) has lost a bite from its
## back lip: those corners are pulled in, and the crescent breaks there.
static func _ear(marks: Cut, sp: Rats.Spine, kind: Dictionary, flank: float) -> void:
	var f := sp.frame[8]
	var r: float = kind.ear
	var torn := 0 if kind.has("pup") else (T_TORN_L if flank < 0.0 else T_TORN_R)
	var root := sp.hide(8.2, PI * 0.5 - flank * 0.85, -0.02)
	var face := (Vector3.UP * 0.92 + f.x * flank * 0.28 + f.z * 0.22).normalized()
	var out := (f.x * flank * 0.78 + Vector3.UP * 0.20 + f.z * 0.58).normalized()
	out = (out - face * out.dot(face)).normalized()
	var across := face.cross(out)
	var mid := root + out * r * 0.80
	var n := 10
	# The bite: from the tip round toward the back (-across on the right ear).
	var bite := {0: 0.78, (9 if flank > 0.0 else 1): 0.24, (8 if flank > 0.0 else 2): 0.42}
	var lip: Array[Vector3] = []
	var bitten: Array[Vector3] = []
	for k in n:
		var a := TAU * k / n
		var ragged := 1.0 - 0.14 * float(k * 7 % 5 == 1) + 0.06 * float(k % 3 == 0)
		var p := mid + (out * (cos(a) + 0.14 * maxf(0.0, cos(a))) + across * sin(a) * 0.86) * r * ragged
		lip.append(p)
		bitten.append(mid + (p - mid) * float(bite.get(k, 1.0)) if torn != 0 else p)
	for k in n:
		var m := (k + 1) % n
		marks.pulled(mid + face * 0.010, lip[k], lip[m], mid + face * 0.010, bitten[k], bitten[m], role(PLAIN, 0, torn), mid - face)
		marks.pulled(mid - face * 0.05, lip[k], lip[m], mid - face * 0.05, bitten[k], bitten[m], role(PLAIN, 0, torn), mid + face)
	var lift := face * 0.024
	var arc: Array[Vector3] = []
	var inner: Array[Vector3] = []
	var arc2: Array[Vector3] = []
	var inner2: Array[Vector3] = []
	for k in 5:
		var a := lerpf(-1.70, 1.70, k / 4.0) * flank
		var thick := sin(PI * k / 4.0)
		var dir := out * cos(a) + across * sin(a) * 0.86
		arc.append(mid + dir * r * 0.80 + lift)
		inner.append(mid + dir * r * lerpf(0.78, 0.42, thick) + lift)
		# The crescent's second corner from the back sits in the bite.
		var gone := torn != 0 and k == 1
		arc2.append(mid + dir * r * 0.22 + lift if gone else arc[k])
		inner2.append(mid + dir * r * 0.22 + lift if gone else inner[k])
	for k in 4:
		marks.pulled_quad(arc[k], arc[k + 1], inner[k + 1], inner[k], arc2[k], arc2[k + 1], inner2[k + 1], inner2[k], role(HOLLOW, 0, torn), mid - face)
	var foot := mid - out * r * 0.62 + lift
	var tip := mid + out * r * 0.18 + across * flank * r * 0.10 + lift
	var side := across * r * 0.075
	marks.tri(foot + side, foot - side, tip, role(HOLLOW), mid - face)


static func _leg(skin: Cut, marks: Cut, sp: Rats.Spine, kind: Dictionary, flank: float, step: Array, fore: bool) -> void:
	var leg: float = kind.leg
	var s := 5.3 if fore else 2.2
	var f := sp.turn_at(s)
	var root := sp.middle(s) + f.x * flank * sp.size[roundi(s)].x * 0.48 - f.y * 0.05
	var paw := Vector3(root.x + flank * 0.07 * leg, 0.04 + float(step[1]) * leg, root.z + float(step[0]) * leg + (-0.04 if fore else 0.04))
	var knee := root.lerp(paw, 0.5) + Vector3(flank * 0.05, 0.03, 0.06 if fore else -0.08) * leg
	var w := (0.052 if fore else 0.062) * leg / 0.8
	skin.tube([root, knee, paw], [w, w * 0.62, w * 0.48], role(LIMB), 4)
	# The paw spread flat: three toes.
	var ahead := Vector3(flank * (0.25 if fore else 0.18), 0.0, -1.0).normalized()
	var toe := 0.10 * leg
	for k in 3:
		var dir := ahead.rotated(Vector3.UP, (k - 1) * 0.55)
		var side := dir.cross(Vector3.UP) * 0.026
		marks.tri(paw + side, paw - side, paw + dir * toe + Vector3.DOWN * 0.01, role(PLAIN), paw + Vector3.UP * 0.3)


## The tail, black and alone. A bitten one (never a pup's) stops a third of the
## way: the rings past it are pulled onto that one.
static func _tail(b: Cut, sp: Rats.Spine, kind: Dictionary, sway: Array) -> void:
	var long: float = kind.tail
	var root := sp.at[0] + sp.frame[0].z * 0.01
	var path: Array[Vector3] = []
	var widths: Array[float] = []
	for k in 7:
		var t := k / 6.0
		var x := root.x + sin(t * 4.0) * float(sway[0]) * (0.3 + 0.7 * t) * long
		var y := maxf(0.035, lerpf(root.y, 0.035, smoothstep(0.0, 0.5, t)) + float(sway[1]) * sin(t * PI))
		path.append(Vector3(x, y, root.z + long * t * (1.0 - 0.1 * t)))
		widths.append(lerpf(0.040, 0.007, t) * (1.3 if kind.has("pup") else 1.0))
	var docked := 0 if kind.has("pup") else T_DOCKED
	var stump := 2
	var sides := 4
	var rings: Array = []
	for i in path.size():
		var along := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
		var up := side.cross(along)
		var ring: Array[Vector3] = []
		for k in sides:
			var a := TAU * k / sides
			ring.append(path[i] + (side * cos(a) + up * sin(a)) * widths[i])
		rings.append(ring)
	for i in range(1, path.size()):
		var was: Array = rings[i - 1]
		var now: Array = rings[i]
		var was2: Array = rings[mini(i - 1, stump)] if docked != 0 else was
		var now2: Array = rings[mini(i, stump)] if docked != 0 else now
		for k in sides:
			var n := (k + 1) % sides
			b.pulled_quad(was[k], now[k], now[n], was[n], was2[k], now2[k], now2[n], was2[n], role(PLAIN, 0, docked), (path[i] + path[i - 1]) * 0.5)


## [mesh, pose texture] of one kind, made once. Corners that are the same, with
## the same tags, in every drawing are one vertex; the texture has a column per
## vertex. The mesh's UV is (role + 8 * (pull + 128), column), UV2 (families,
## show + 128).
static func bake(kind: Dictionary) -> Array:
	var key: String = kind.get("name", "pup" if kind.has("pup") else "adult")
	if _baked.has(key):
		return _baked[key]
	_guard.lock()
	var laid: Dictionary = _cut.get(key, {})
	_cut.erase(key)
	_guard.unlock()
	if laid.is_empty():
		laid = cut_all(kind)
	var image := Image.create_from_data(laid.width, laid.rows, false, Image.FORMAT_RGBAF, (laid.data as PackedFloat32Array).to_byte_array())
	var texture := ImageTexture.create_from_image(image)
	var arrays: Array = laid.arrays
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	# The same again with a second surface of the rim's triangles only (split_rim()).
	var split := ArrayMesh.new()
	split.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var edged := arrays.duplicate()
	edged[Mesh.ARRAY_INDEX] = laid.edge
	split.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, edged)
	var out := [mesh, texture]
	_with_rim[mesh] = split
	_baked[key] = out
	return out


## A kind's drawings cut and laid out for its texture and mesh, with no resource made:
## any thread may run it (bosses/sludge.gd warm() does, on a worker).
static func cut_ahead(kind: Dictionary) -> void:
	var key: String = kind.get("name", "pup" if kind.has("pup") else "adult")
	var cut := cut_all(kind)
	_guard.lock()
	_cut[key] = cut
	_guard.unlock()


static func cut_all(kind: Dictionary) -> Dictionary:
	var poses := sludge_drawings() if kind.has("sludge") else drawings()
	var places: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	var seconds: Array[PackedVector3Array] = []
	var tags: Array[Vector4i] = []
	for p in poses.size():
		var whole := Cut.new()
		for part: Cut in cut(kind, poses[p]):
			whole.points.append_array(part.points)
			whole.colors.append_array(part.colors)
			whole.alts.append_array(part.alts)
		whole.prepare()
		places.append(whole.points)
		normals.append(whole._normals)
		seconds.append(whole.alts)
		if p == 0:
			for c: Color in whole.colors:
				tags.append(Vector4i(roundi(c.r * 8.0), roundi(c.g * 256.0) - 128, roundi(c.b * 256.0) - 128, roundi(c.a * 256.0)))
	var corners := places[0].size()
	for p in poses.size():
		assert(places[p].size() == corners, "every drawing of the Colony's rat has the same triangles")
	var found := {}
	var firsts := PackedInt32Array()
	var order := PackedInt32Array()
	for i in corners:
		var id: Array = [tags[i]]
		for p in poses.size():
			id.append(Vector3i((places[p][i] * 2000.0).round()))
			if tags[i].z != 0:
				id.append(Vector3i((seconds[p][i] * 2000.0).round()))
		var at: int = found.get(id, -1)
		if at < 0:
			at = firsts.size()
			found[id] = at
			firsts.append(i)
		order.append(at)
	var width := firsts.size()
	var data := PackedFloat32Array()
	data.resize(width * poses.size() * 12)
	for p in poses.size():
		for v in width:
			var i := firsts[v]
			var o := (p * 3 * width + v) * 4
			for row: Vector4 in [_w(places[p][i], 1.0), _w(normals[p][i], 0.0), _w(seconds[p][i], 1.0)]:
				data[o] = row.x
				data[o + 1] = row.y
				data[o + 2] = row.z
				data[o + 3] = row.w
				o += width * 4
	var vertices := PackedVector3Array()
	var rest_normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	for v in width:
		var tag := tags[firsts[v]]
		vertices.append(places[0][firsts[v]])
		rest_normals.append(normals[0][firsts[v]])
		uvs.append(Vector2(tag.x + 8 * (tag.z + 128), v))
		uv2s.append(Vector2(tag.w, tag.y + 128))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = rest_normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_INDEX] = order
	# Keep every body triangle and every pose column. Only the rim is
	# shortened, to the triangles passing the shader's role < 1.5 test.
	var edge := PackedInt32Array()
	for i in range(0, corners, 3):
		if tags[i].x <= LIMB or tags[i + 1].x <= LIMB or tags[i + 2].x <= LIMB:
			edge.append(order[i])
			edge.append(order[i + 1])
			edge.append(order[i + 2])
	return {"width": width, "rows": poses.size() * 3, "data": data, "arrays": arrays, "edge": edge}


## Install the Round's actual materials on a private copy. Never attach a
## live body field, Rage or a Breed's settings to a cached mesh.
static func split_rim(mmi: MultiMeshInstance3D) -> void:
	var source := mmi.material_override as ShaderMaterial
	if source == null or source.shader != BODY:
		return
	var mesh := _with_rim[mmi.multimesh.mesh].duplicate() as ArrayMesh
	# Keep the original material resources and their draw order. The
	# override belongs to this batch after the Round's tint pass.
	mesh.surface_set_material(0, source)
	mesh.surface_set_material(1, source.next_pass)
	source.next_pass = null
	mmi.multimesh.mesh = mesh
	mmi.material_override = null


static func _w(v: Vector3, w: float) -> Vector4:
	return Vector4(v.x, v.y, v.z, w)
