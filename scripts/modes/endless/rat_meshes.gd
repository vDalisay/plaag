extends RefCounted
## The great rats, cut as blocks like the Shrouds (shroud_meshes.gd): a hunched
## back with the fur raked in bone, ears as big as hands, buck teeth, red eyes,
## clawed feet and a ringed tail of bone. One mesh per pose, and two cuts of every
## rat: the great one for Giants and the Rat King, a lighter one for hundreds.
## The spine is bent joint by joint, so that a pose is five angles and four feet.
## -Z is forward, the feet stand on zero, nose to rump is about 1.3.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Block := Shrouds.Block
const BONE := Shrouds.BONE
const OLD_BONE := Shrouds.LINEN
const GREY := Shrouds.GREY
const INK := Shrouds.INK
const RED := Shrouds.RED
## Turned on the Colony (Wrath): the enemy's ink, for the eyes and the bite.
const FOE := preload("res://scripts/style/enemy_ink.gd").KEY

## Length to the next joint, half width, half height; from the tail to the nose.
const JOINTS := [[0.07, 0.060, 0.055], [0.12, 0.185, 0.165], [0.16, 0.275, 0.245], [0.17, 0.290, 0.270], [0.16, 0.255, 0.250], [0.13, 0.215, 0.215],
	[0.10, 0.178, 0.180], [0.09, 0.158, 0.158], [0.10, 0.178, 0.152], [0.10, 0.158, 0.130], [0.10, 0.108, 0.092], [0.08, 0.072, 0.064], [0.0, 0.036, 0.034]]
const NOSE := 12

## `bend`: how steeply the spine climbs at rump, loin, shoulder, neck and head, in
## degrees. `turn`: the same sideways. Feet: forward (-) or back (+), and lift,
## for left fore, right fore, left hind, right hind. `lift` raises the whole rat.
const RUN := [
	{"bend": [46, 14, -42, -14, -18], "fore": [[0.20, 0.0], [0.15, 0.02]], "hind": [[-0.26, 0.02], [-0.18, 0.0]], "lift": 0.02, "tail": [0.10, 0.18]},
	{"bend": [22, 8, -10, 2, -10], "fore": [[-0.20, 0.10], [-0.10, 0.06]], "hind": [[0.20, 0.0], [0.26, 0.02]], "lift": 0.08, "tail": [0.22, 0.05]},
	{"bend": [4, 2, -4, 4, -8], "fore": [[-0.36, 0.12], [-0.30, 0.10]], "hind": [[0.40, 0.12], [0.46, 0.10]], "lift": 0.16, "tail": [-0.10, 0.16]},
	{"bend": [26, 6, -26, -8, -14], "fore": [[-0.12, 0.0], [-0.22, 0.0]], "hind": [[0.14, 0.10], [0.06, 0.12]], "lift": 0.04, "tail": [-0.24, 0.08]},
]
const LUNGE := [
	{"bend": [34, 4, -38, -10, 6], "fore": [[-0.10, 0.0], [-0.16, 0.0]], "hind": [[-0.20, 0.0], [-0.14, 0.0]], "jaw": 16, "lift": -0.04, "tail": [0.30, 0.24]},
	{"bend": [10, 14, 8, 12, 22], "fore": [[-0.34, 0.20], [-0.26, 0.16]], "hind": [[0.30, 0.0], [0.36, 0.0]], "jaw": 62, "lift": 0.10, "tail": [0.06, 0.10]},
	{"bend": [16, -2, -20, -14, -26], "fore": [[-0.24, 0.0], [-0.14, 0.0]], "hind": [[0.18, 0.0], [0.26, 0.0]], "jaw": 2, "lift": 0.0, "tail": [-0.26, 0.14]},
]
const SIT := {"bend": [64, 66, 44, 0, -26], "fore": [[-0.16, 0.50], [-0.16, 0.46]], "hind": [[-0.22, 0.0], [-0.22, 0.0]], "lift": -0.10, "tail": [0.42, 0.02]}
const CLIMB := {"bend": [50, 46, 40, 26, 10], "fore": [[-0.20, 0.62], [-0.26, 0.50]], "hind": [[-0.04, 0.06], [0.06, 0.0]], "lift": 0.0, "tail": [0.16, 0.0]}
## Hauling at the knot, each its own way: feet dug in left and right.
const HAUL := [
	{"bend": [16, 16, -20, -6, -12], "turn": [0, 4, 8, 8, 10], "fore": [[-0.34, 0.0], [0.02, 0.06]], "hind": [[0.16, 0.0], [-0.14, 0.02]], "lift": -0.02},
	{"bend": [34, 8, -34, -10, -4], "turn": [0, -4, -8, -8, -8], "fore": [[0.04, 0.04], [-0.30, 0.0]], "hind": [[-0.18, 0.02], [0.12, 0.0]], "lift": 0.02},
]

## The eight that are bound together. `fur` and `cut` are the coat and its cuts;
## `girth` and `long` the build; the rest is what life in the knot did to them.
const COATS := [
	{"fur": INK, "cut": BONE, "girth": 1.0, "long": 1.0},
	{"fur": INK, "cut": BONE, "girth": 0.84, "long": 1.10, "ribs": true, "nicks": 0.45},
	{"fur": BONE, "cut": INK, "girth": 1.0, "long": 1.02, "pale": true, "nicks": 0.8},
	{"fur": INK, "cut": BONE, "girth": 1.22, "long": 0.94, "torn": true},
	{"fur": GREY, "cut": INK, "girth": 1.06, "long": 1.0, "nicks": 1.1},
	{"fur": INK, "cut": BONE, "girth": 0.98, "long": 1.0, "sores": true, "nicks": 0.6},
	{"fur": INK, "cut": BONE, "girth": 1.05, "long": 0.97, "saddle": true},
	{"fur": INK, "cut": BONE, "girth": 1.12, "long": 1.06, "blind": true, "scar": true, "nicks": 0.8},
]


## Where the spine runs in a pose: a frame (side, up, back) and a size per joint.
class Spine extends RefCounted:
	var at: Array[Vector3] = []
	var frame: Array[Basis] = []
	var size: Array[Vector2] = []

	func _init(pose: Dictionary, coat: Dictionary) -> void:
		var bend: Array = pose.bend
		var turn: Array = pose.get("turn", [0, 0, 0, 0, 0])
		var keys := [0.0, 3.0, 5.6, 7.4, 9.0]
		var p := Vector3(0, 0.20 + float(pose.get("lift", 0.0)), 0)
		for i in JOINTS.size():
			var k := 0
			while k < 3 and i > keys[k + 1]:
				k += 1
			var t := clampf(inverse_lerp(keys[k], keys[k + 1], float(i)), 0.0, 1.0)
			var pitch := deg_to_rad(lerpf(bend[k], bend[k + 1], t))
			var yaw := deg_to_rad(lerpf(turn[k], turn[k + 1], t))
			var along := Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
			var side := along.cross(Vector3.UP).normalized()
			frame.append(Basis(side, side.cross(along), -along))
			at.append(p)
			var girth: float = coat.girth if i < 8 else lerpf(1.0, coat.girth, 0.4)
			size.append(Vector2(JOINTS[i][1], JOINTS[i][2]) * girth)
			p += along * float(JOINTS[i][0]) * float(coat.long)
		# The middle of the back stands over the origin.
		var shift := -at[4].z + 0.06
		for i in at.size():
			at[i].z += shift

	func middle(s: float) -> Vector3:
		var i := clampi(int(s), 0, NOSE - 1)
		return at[i].lerp(at[i + 1], s - i)

	func turn_at(s: float) -> Basis:
		return frame[clampi(roundi(s), 0, NOSE)]

	## A place on the hide, `a` round it: 0 is the right flank, PI/2 the ridge.
	func hide(s: float, a: float, grow := 0.0) -> Vector3:
		var i := clampi(int(s), 0, NOSE - 1)
		var t := s - i
		return middle(s) + _round(i, a, grow).lerp(_round(i + 1, a, grow), t)

	func _round(i: int, a: float, grow: float) -> Vector3:
		var up := sin(a) * (size[i].y + grow)
		return frame[i].x * cos(a) * (size[i].x + grow) + frame[i].y * (up if up > 0.0 else up * 0.78)

	func out(s: float, a: float) -> Vector3:
		var f := turn_at(s)
		var z := size[clampi(roundi(s), 0, NOSE)]
		return (f.x * cos(a) / maxf(z.x, 0.02) + f.y * sin(a) / maxf(z.y, 0.02)).normalized()


## A rat in one pose. `great` is the full cut; the other one keeps what reads
## from the roofs. Returns the mesh, bound to the figures' inks.
static func rat(figures: Node, pose: Dictionary, coat: Dictionary, great: bool, tail: bool, rim: float, lift := 0.0) -> ArrayMesh:
	return _ink_rat(figures, _cut_rat(pose, coat, great, tail), coat, rim, lift)


## `foe`: one of a Wrath's knot. None of our red on it: its eyes and the throat of its
## bite are the enemy's ink; a sore's heart and a pale ear's hollow black, a scar a cut.
static func _cut_rat(pose: Dictionary, coat: Dictionary, great: bool, tail: bool, foe := false) -> Array:
	var fur := Block.new()
	var bone := Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + COATS.find(coat) * 31
	var sp := Spine.new(pose, coat)
	var lead: bool = coat.get("lead", false)
	if lead:
		_lead_snout(sp)
	_body(fur, sp, coat, rng, great, not tail and great)
	if lead:
		_ruff(fur, sp, coat, rng)
	_head(fur, bone, sp, coat, pose, great, foe)
	for flank: float in [-1.0, 1.0]:
		var k := 0 if flank < 0.0 else 1
		_fore(fur, bone, sp, coat, flank, pose.fore[k], great)
		_hind(fur, bone, sp, coat, flank, pose.hind[k], great)
	if great:
		_life(fur, sp, coat, rng, foe)
	if tail:
		var root := bone.colors.size()
		_tail(bone, sp, pose.get("tail", [0.2, 0.1]), great)
		if lead:
			_lead_tail(bone, root)
	return [fur, bone]


## The Lead Rat's line is thin along its tail (lead_outline.gdshader): every tone of
## the tail keeps in its alpha how far it is from the tip, 0.5 at the root, 0 at the
## tip, under the 1 of the rest. The inks read no alpha.
static func _lead_tail(b: Block, root: int) -> void:
	var n := b.colors.size() - root
	for i in n:
		var tone := b.colors[root + i]
		tone.a = 0.5 * (1.0 - float(i) / n)
		b.colors[root + i] = tone


static func _ink_rat(figures: Node, cut: Array, coat: Dictionary, rim: float, lift: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var pale: bool = coat.get("pale", false)
	var coat_ink: ShaderMaterial = figures.ink(Color.WHITE, INK if pale else BONE, rim * (0.7 if pale else 1.0))
	if pale:
		(coat_ink.next_pass as ShaderMaterial).next_pass = figures.rim(BONE, rim * 1.8)
	var bone_ink: ShaderMaterial = figures.ink(Color.WHITE, INK, rim * 0.42)
	for m: ShaderMaterial in [coat_ink, bone_ink]:
		m.set_shader_parameter("flat_tones", true)
	if lift > 0.0:
		for m: ShaderMaterial in [coat_ink, bone_ink]:
			var pass_ink := m
			while pass_ink:
				pass_ink.set_shader_parameter("lift", lift)
				pass_ink = pass_ink.next_pass as ShaderMaterial
	cut[0].commit(mesh, coat_ink)
	cut[1].commit(mesh, bone_ink)
	return mesh


static func _body(b: Block, sp: Spine, coat: Dictionary, rng: RandomNumberGenerator, great: bool, yoked: bool) -> void:
	var sides := 12 if great else 8
	var fur: Color = coat.fur
	var rings := []
	for i in JOINTS.size():
		var ring: Array[Vector3] = []
		for k in sides:
			ring.append(sp.at[i] + sp._round(i, TAU * k / sides, 0.0))
		rings.append(ring)
	for i in JOINTS.size() - 1:
		var heart := (sp.at[i] + sp.at[i + 1]) * 0.5
		for k in sides:
			var n := (k + 1) % sides
			var ink := fur
			# A saddle of white over the loins.
			if coat.get("saddle", false) and i >= 2 and i <= 5 and k > 0 and k < sides / 2 - 1 + i % 2:
				ink = BONE
			# The wheel's rats wear through the fur where their shoulders haul.
			# A broad patch ending in three teeth reads over the black Colony.
			if yoked and k < sides / 2 and i >= 4 and i <= 5 + k % 2:
				ink = coat.cut
			b.quad(rings[i][k], rings[i][n], rings[i + 1][n], rings[i + 1][k], ink, heart)
	for k in sides:
		b.tri(sp.at[0] + sp.frame[0].z * 0.03, rings[0][k], rings[0][(k + 1) % sides], fur, sp.at[1])
		b.tri(sp.at[NOSE] - sp.frame[NOSE].z * 0.02, rings[NOSE][k], rings[NOSE][(k + 1) % sides], fur, sp.at[NOSE - 1])
	_tufts(b, sp, coat, rng, great)
	if coat.get("lead", false):
		for cut: Array in LEAD_CUTS:
			gouge(b, sp, float(cut[0]), PI * 0.5 - float(cut[1]), float(cut[2]), float(cut[3]), float(cut[4]), coat.cut)
	else:
		_nicks(b, sp, coat, rng, great)


## The edge of the coat: locks that stand off the flanks, the rump and the ridge.
static func _tufts(b: Block, sp: Spine, coat: Dictionary, rng: RandomNumberGenerator, great: bool) -> void:
	# The Lead Rat's coat lies smooth but for its ruff.
	var rows := (5 if coat.get("lead", false) else 13) if great else 3
	for row in rows:
		var s := lerpf(1.2, 7.4, (row + rng.randf_range(0.2, 0.8)) / rows)
		var angles := [0.10, 0.55, 2.60, 3.06] if great else [0.15, 2.99]
		if row % 2 == 0:
			angles = ([-0.25, 0.32, 2.82, 3.40] if great else [0.5, 2.64])
		for a: float in angles:
			a += rng.randf_range(-0.14, 0.14)
			var long := rng.randf_range(0.07, 0.15) * (1.0 if s < 5.5 else 0.8) * (1.0 if great else 1.25)
			var wide := rng.randf_range(0.032, 0.05) * (1.0 if great else 1.3)
			var from := sp.hide(s, a, -0.012)
			var n := sp.out(s, a)
			var back := sp.turn_at(s).z
			var side := n.cross(back).normalized()
			var tip := from + back * long + n * long * rng.randf_range(0.30, 0.62)
			var foot := from + back * long * 0.2
			b.tri(foot + side * wide, tip, from - back * wide * 1.4, coat.fur, from - n)
			b.tri(foot - side * wide, tip, from - back * wide * 1.4, coat.fur, from - n)
			b.tri(foot + side * wide, foot - side * wide, tip, coat.fur, from + n * 0.2)


## The fur: leaf-shaped cuts laid along it in broken rows, longest over the back,
## none down the middle of the ridge and none on the belly.
static func _nicks(b: Block, sp: Spine, coat: Dictionary, rng: RandomNumberGenerator, great: bool) -> void:
	var rows := 12 if great else 6
	var files := 6 if great else 4
	var much: float = coat.get("nicks", 1.0)
	for row in rows:
		var s := lerpf(1.0, 7.4, (row + rng.randf_range(0.2, 0.8)) / rows)
		for flank: float in [-1.0, 1.0]:
			for f in files:
				if rng.randf() > (0.60 if great else 0.40) * much:
					continue
				var t := (f + rng.randf_range(0.15, 0.85)) / files
				var a := PI * 0.5 - flank * lerpf(0.16, 1.62, t)
				var long := rng.randf_range(0.08, 0.17) * lerpf(1.0, 0.75, t) * (1.0 if great else 1.7)
				var wide := rng.randf_range(0.017, 0.034) * (1.0 if great else 1.6)
				_leaf(b, sp, s, a, long, wide, coat.cut, flank * rng.randf_range(0.0, 0.10))
	# The face and the brow, finer.
	for flank: float in [-1.0, 1.0]:
		for k in (4 if great else 2):
			var s := lerpf(7.6, 8.9, (k + 0.5) / (4.0 if great else 2.0))
			_leaf(b, sp, s, PI * 0.5 - flank * rng.randf_range(0.25, 1.1), 0.10 if great else 0.12, 0.016 if great else 0.02, coat.cut, 0.0)


# ------------------------------------------------------------ the Lead Rat's coat
## Cut like the crowned rat of the health mark (hud_health.gd): a smooth black
## coat with a few long cuts raked back over it, a jagged ruff, a long hard
## snout, narrow eyes under heavy brows, sabre fangs, the ear laid back, and a
## red mouth lined with teeth when it bites. Along, off the ridge (+ the right
## flank), joints long, wide, drift.
const LEAD_CUTS := [
	[6.4, 0.36, 1.5, 0.020, 0.05], [5.0, 0.30, 2.3, 0.025, 0.03], [3.5, 0.44, 1.7, 0.021, 0.06],
	[5.9, -0.42, 1.9, 0.023, -0.04], [4.3, -0.36, 2.5, 0.026, -0.03], [2.8, -0.30, 1.2, 0.019, -0.02],
	[5.4, 1.00, 1.6, 0.021, 0.12], [3.8, 1.10, 2.1, 0.023, 0.16],
	[4.8, -1.04, 1.9, 0.022, -0.14], [3.1, -1.16, 1.4, 0.020, -0.16],
	[2.5, 1.44, 1.7, 0.021, 0.45], [2.3, -1.38, 1.5, 0.020, -0.42],
	# Along the top of the snout, running back into the V of the brows.
	[11.9, 0.10, 1.7, 0.017, 0.02],
]
## The brow over each eye, inner end first: along, off the ridge, how far it
## stands off the skull, how thick. The two make a V pointing down the snout.
const BROW := [[10.14, 0.13, 0.006, 0.010], [9.76, 0.29, 0.026, 0.030], [9.34, 0.47, 0.030, 0.028], [8.92, 0.69, 0.012, 0.008]]
## The lower jaw's teeth when it opens, from the hinge out: how far along the
## jaw bone, how long. The last is the lower fang.
const JAW_TEETH := [[0.34, 0.042], [0.52, 0.066], [0.70, 0.048], [0.93, 0.125]]
## The ruff's spikes, broken: no two alike.
const RUFF := [0.62, 1.0, 0.70, 1.35, 0.55, 0.92, 1.18, 0.66, 0.84]


## The snout drawn out long and narrow.
static func _lead_snout(sp: Spine) -> void:
	for i in range(10, JOINTS.size()):
		sp.at[i] = sp.at[9] + (sp.at[i] - sp.at[9]) * 1.38
		sp.size[i] *= Vector2(0.86, 0.92)


## Two rows of black spikes standing off the neck, back and out, over the ridge
## and both flanks: the ruff of the health mark, seen from above.
static func _ruff(b: Block, sp: Spine, coat: Dictionary, rng: RandomNumberGenerator) -> void:
	for row in 1:
		var s := 7.5
		var count := 9
		for k in count:
			var a := lerpf(-0.30, PI + 0.30, (k + 0.5 * row) / float(count - 1 + row)) + rng.randf_range(-0.07, 0.07)
			var long := 0.27 * float(RUFF[(k + row * 4) % RUFF.size()]) * (1.0 if row == 0 else 0.78)
			var wide := 0.052
			var from := sp.hide(s, a, -0.015)
			var n := sp.out(s, a)
			var back := sp.turn_at(s).z
			var side := n.cross(back).normalized()
			var tip := from + back * long * 0.80 + n * long * 0.70
			b.tri(from + side * wide, tip, from - back * wide, coat.fur, from - n)
			b.tri(from - side * wide, tip, from - back * wide, coat.fur, from - n)
			b.tri(from + side * wide, from - side * wide, tip, coat.fur, from + n * 0.2)


## A gouge: the knife goes in at `s`, widest a little behind, and runs `long`
## joints back to nothing, its tip drifting `drift` round the body.
static func gouge(b: Block, sp: Spine, s: float, a: float, long: float, wide: float, drift: float, ink: Color) -> void:
	var gap := 0.012
	var back := maxf(0.5, s - long)
	var from := sp.hide(s, a, gap)
	var tip := sp.hide(back, a - drift, gap)
	var at := lerpf(s, back, 0.24)
	var widest := sp.hide(at, a - drift * 0.24, gap + 0.003)
	var n := sp.out(at, a)
	var side := n.cross(tip - from).normalized() * wide
	b.tri(from, widest + side, widest - side, ink, widest - n)
	b.tri(tip, widest + side, widest - side, ink, widest - n)


static func _leaf(b: Block, sp: Spine, s: float, a: float, long: float, wide: float, ink: Color, drift: float) -> void:
	var gap := 0.010
	var from := sp.hide(s, a, gap)
	var back := maxf(0.6, s - long * 6.5)
	var tip := sp.hide(back, a - drift, gap)
	var mid := sp.hide(lerpf(s, back, 0.42), a - drift * 0.4, gap + 0.002)
	var n := sp.out(lerpf(s, back, 0.42), a)
	var side := n.cross(tip - from).normalized() * wide
	b.tri(from, mid + side, mid - side, ink, mid - n)
	b.tri(tip, mid + side, mid - side, ink, mid - n)


static func _head(b: Block, bone: Block, sp: Spine, coat: Dictionary, pose: Dictionary, great: bool, foe := false) -> void:
	var f := sp.frame[9]
	var ahead := -f.z
	var fur: Color = coat.fur
	var gape := deg_to_rad(float(pose.get("jaw", 10)))
	var lead: bool = coat.get("lead", false)
	# The lower jaw, hung under the skull: the Lead Rat's long and wide, so that
	# from over its head the bite is a jaw and a red mouth.
	var hinge := sp.middle(8.6) - f.y * sp.size[9].y * 0.45
	var drop := (ahead * cos(gape) - f.y * sin(gape)).normalized()
	var chin := hinge + drop * 0.27
	if lead:
		# Two jaw bones splayed in a V out to under the nose, wider than the snout,
		# and the red inside open to the sky between them.
		var open := clampf(gape / deg_to_rad(60.0), 0.0, 1.0)
		var reach := (ahead * cos(gape * 0.5) - f.y * sin(gape * 0.5)).normalized()
		chin = hinge + reach * hinge.distance_to(sp.middle(12.0)) * 0.94
		for flank: float in [-1.0, 1.0]:
			var back := hinge + f.x * flank * 0.12
			var front := chin + f.x * flank * (0.035 + 0.075 * open)
			b.tube([back - ahead * 0.05, back.lerp(front, 0.5) + f.x * flank * 0.05 * open, front], [0.062, 0.050, 0.026], fur, 5)
		if gape > 0.3:
			var bed := f.y * 0.035
			b.quad(hinge + f.x * 0.13 + bed, hinge - f.x * 0.13 + bed, chin - f.x * (0.02 + 0.06 * open) + bed, chin + f.x * (0.02 + 0.06 * open) + bed, RED, hinge - f.y)
			b.quad(hinge + f.x * 0.08 + bed * 1.6, hinge - f.x * 0.08 + bed * 1.6, chin.lerp(hinge, 0.35) - f.x * 0.03 + bed * 1.6, chin.lerp(hinge, 0.35) + f.x * 0.03 + bed * 1.6, RED, hinge - f.y)
	else:
		b.tube([hinge - ahead * 0.05, hinge + drop * 0.08, hinge + drop * 0.20, chin], [0.085, 0.085, 0.052, 0.022], fur, 6 if great else 4)
	if lead and gape > 0.3:
		# Red gums along both sides of the snout, seen from above.
		for flank: float in [-1.0, 1.0]:
			var a := PI * 0.5 - flank * 1.62
			var gum: Array[Vector3] = []
			var low: Array[Vector3] = []
			for k in 4:
				var s := lerpf(9.0, 11.9, k / 3.0)
				gum.append(sp.hide(s, a, 0.014))
				low.append(sp.hide(s, a - flank * 0.55, 0.020) - f.y * 0.02)
			for k in 3:
				b.quad(gum[k], gum[k + 1], low[k + 1], low[k], RED, sp.middle(10.0))
	if gape > 0.5:
		# The throat, red between the jaws, seen from over the snout as well.
		var lip := sp.middle(11.4) - f.y * 0.03
		var throat := FOE if foe else RED
		for flank: float in [-1.0, 1.0]:
			var out := f.x * flank * 0.088
			b.tri(hinge + out, chin + out * 0.2, lip + out * 0.4, throat, hinge - out * 3.0)
			b.tri(hinge + out, lip + out * 0.4, sp.middle(9.2) + out, throat, hinge - out * 3.0)
		b.quad(hinge + f.x * 0.075 + f.y * 0.03, hinge - f.x * 0.075 + f.y * 0.03, chin - f.x * 0.02 + f.y * 0.03, chin + f.x * 0.02 + f.y * 0.03, throat, hinge - f.y)
	if lead:
		_fangs(bone, sp, gape, hinge, chin)
	else:
		# Buck teeth: long, crooked, and ahead of the nose so they are seen from above.
		var root := sp.middle(11.6) - f.y * 0.035
		for flank: float in [-1.0, 1.0]:
			var gap := f.x * flank * 0.036
			var long := 0.165 * (0.72 if coat.get("scar", false) and flank > 0.0 else 1.0) * (1.0 if great else 1.15)
			var wide := 0.032 if great else 0.034
			bone.tube([root + gap * 0.9 - ahead * 0.03, root + gap * 1.1 + ahead * long * 0.55 - f.y * long * 0.20, root + gap * 1.35 + ahead * long * 0.75 - f.y * long],
					[wide, wide * 1.05, wide * 0.42], BONE, 4)
			if great and gape > 0.2:
				bone.tube([chin + gap * 0.7 - drop * 0.04, chin + gap * 0.6 + drop * 0.05 + f.y * 0.04, chin + gap * 0.5 + drop * 0.05 + f.y * 0.13], [0.020, 0.020, 0.007], BONE, 4)
	for flank: float in [-1.0, 1.0]:
		# Red eyes, set high and wide.
		var up := PI * 0.5 - flank * 0.66
		var eye := sp.hide(9.35, up, 0.016)
		var look := (sp.out(9.35, up) + ahead * 0.15).normalized()
		if coat.get("blind", false) and flank < 0.0:
			_leaf(b, sp, 9.9, up, 0.20, 0.022, BONE, 0.35)
		elif lead:
			_glare(b, bone, sp, flank)
		else:
			b.gem(eye, look, 0.062 if great else 0.072, FOE if foe else RED)
		_ear(b, sp, coat, flank, great, foe)
		if great:
			# Whiskers: the Lead Rat's two, swept back along the snout.
			for k in (1 if lead else 3):
				var from := sp.hide(11.0 if not lead else 10.7, PI * 0.5 - flank * (1.0 + 0.25 * k), 0.004)
				var to := from + f.x * flank * (0.20 - 0.02 * k) + ahead * (0.09 - 0.09 * k) + Vector3.UP * (0.05 - 0.03 * k)
				if lead:
					to = from + f.x * flank * (0.16 - 0.03 * k) - ahead * (0.07 + 0.05 * k) + Vector3.UP * (0.03 - 0.02 * k)
				b.tri(from - ahead * 0.010, from + ahead * 0.010, to, BONE if not coat.get("pale", false) else INK, from + Vector3.DOWN)


## The Lead Rat's eye: a narrow bone slit slanting down to the snout under a
## heavy brow that stands off the skull, a cut of light along the brow's top and
## a small red glint in the slit's front corner. From over its head the two brows
## make a V down the snout and the eyes look out from the dark under them.
static func _glare(b: Block, bone: Block, sp: Spine, flank: float) -> void:
	var path: Array[Vector3] = []
	var widths: Array[float] = []
	var tops: Array[Vector3] = []
	for row: Array in BROW:
		var a := PI * 0.5 - flank * float(row[1])
		var thick: float = row[3]
		path.append(sp.hide(float(row[0]), a, float(row[2]) - thick * 0.45))
		widths.append(thick)
		tops.append(path[-1] + sp.out(float(row[0]), a) * (thick + 0.006))
	bone.tube(path, widths, INK, 6)
	# The light on the ridge: the knife goes in at the inner end, is widest soon
	# after and runs out to nothing over the temple.
	var steps := 7
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	var last := tops.size() - 1
	for k in steps:
		var t := k / float(steps - 1)
		var i := mini(int(t * last), last - 1)
		var top := tops[i].lerp(tops[i + 1], t * last - i)
		var n := sp.out(lerpf(10.14, 8.92, t), PI * 0.5 - flank * lerpf(0.13, 0.69, t))
		var across := n.cross(tops[i + 1] - tops[i]).normalized()
		var w := 0.027 * sin(PI * (0.12 + 0.86 * t)) * (1.15 - 0.62 * t)
		left.append(top + across * w)
		right.append(top - across * w)
	for k in steps - 1:
		b.quad(left[k], left[k + 1], right[k + 1], right[k], BONE, sp.middle(9.4))
	# The slit, its upper lid the brow's hard line, the lower one bellied.
	var mid := sp.hide(9.40, PI * 0.5 - flank * 0.76, 0.010)
	var face := sp.out(9.40, PI * 0.5 - flank * 0.76)
	var along := sp.hide(8.94, PI * 0.5 - flank * 0.96) - sp.hide(9.86, PI * 0.5 - flank * 0.56)
	along = (along - face * along.dot(face)).normalized()
	var up := face.cross(along).normalized()
	if up.dot(sp.hide(9.40, PI * 0.5) - mid) < 0.0:
		up = -up
	_lens(b, mid, face, along, up, 0.112, 0.013, 0.040, BONE)
	_lens(b, mid - along * 0.030 - up * 0.004 + face * 0.004, face, along, up, 0.048, 0.013, 0.023, RED)


## The Lead Rat's eyes when its Swipe is ready (lead_figure.gd), cut over the
## pose's own head: each slit burning red under its brow but for a bone lower lid,
## the red run back from the outer corner over the temple to nothing, the right
## longer than the left; from over its head a red V inside the brows' black one.
## Where each eye is, left then right, is kept on the mesh as "eyes".
static func lead_glare(figures: Node, pose: Dictionary, coat: Dictionary, rim: float, lift: float) -> ArrayMesh:
	var b := Block.new()
	var sp := Spine.new(pose, coat)
	_lead_snout(sp)
	var eyes := PackedVector3Array()
	for flank: float in [-1.0, 1.0]:
		var mid := sp.hide(9.40, PI * 0.5 - flank * 0.76, 0.010)
		var face := sp.out(9.40, PI * 0.5 - flank * 0.76)
		var along := sp.hide(8.94, PI * 0.5 - flank * 0.96) - sp.hide(9.86, PI * 0.5 - flank * 0.56)
		along = (along - face * along.dot(face)).normalized()
		var up := face.cross(along).normalized()
		if up.dot(sp.hide(9.40, PI * 0.5) - mid) < 0.0:
			up = -up
		_lens(b, mid + face * 0.005, face, along, up, 0.104, 0.013, 0.025, RED)
		eyes.append(mid + face * 0.02)
		# The run back: in at the outer corner, widest soon after, out to nothing
		# down the neck past the crown, sliding down the flank as it goes, so that
		# from over the head it shows either side of the crown.
		var long := 1.0 if flank > 0.0 else 0.78
		var path: Array[Vector3] = [mid + along * 0.07 + up * 0.004 + face * 0.006]
		var wide: Array[float] = [0.016]
		var at: Array[Vector2] = [Vector2(9.40, 0.76)]
		for t: float in [0.16, 0.34, 0.52, 0.70, 0.86, 1.0]:
			at.append(Vector2(9.30 - 2.1 * long * t, 0.80 + 0.42 * t))
			path.append(sp.hide(at[-1].x, PI * 0.5 - flank * at[-1].y, 0.016))
			wide.append(0.048 * sin(PI * minf(1.0, 0.3 + 0.85 * t)) * (1.0 - 0.3 * t))
		for k in path.size() - 1:
			var n := sp.out(at[k].x, PI * 0.5 - flank * at[k].y)
			var side_a := n.cross(path[k + 1] - path[k]).normalized()
			var side_b := side_a if k + 2 >= path.size() else n.cross(path[k + 2] - path[k + 1]).normalized()
			b.quad(path[k] + side_a * wide[k], path[k + 1] + side_b * wide[k + 1], path[k + 1] - side_b * wide[k + 1], path[k] - side_a * wide[k], RED, sp.middle(at[k].x))
	var mesh := ArrayMesh.new()
	var ink: ShaderMaterial = figures.ink(Color.WHITE, INK, rim * 0.42)
	ink.set_shader_parameter("flat_tones", true)
	var pass_ink := ink
	while pass_ink and lift > 0.0:
		pass_ink.set_shader_parameter("lift", lift)
		pass_ink = pass_ink.next_pass as ShaderMaterial
	b.commit(mesh, ink)
	mesh.set_meta("eyes", eyes)
	return mesh


## A lens cut flat on a surface: `half` long either way along `along`, its upper
## lid `high` and its lower `low` at the widest, both coming to a point.
static func _lens(b: Block, at: Vector3, n: Vector3, along: Vector3, up: Vector3, half: float, high: float, low: float, ink: Color) -> void:
	var ring: Array[Vector3] = []
	for x: float in [-1.0, -0.62, -0.2, 0.25, 0.66]:
		ring.append(at + along * x * half + up * high * (1.0 - x * x))
	for x: float in [1.0, 0.6, 0.18, -0.24, -0.64]:
		ring.append(at + along * x * half - up * low * pow(1.0 - x * x, 0.8))
	for k in ring.size():
		b.tri(at + n * 0.003, ring[k], ring[(k + 1) % ring.size()], ink, at - n)


## The Lead Rat's teeth: a sabre fang hanging from each side of the snout near
## its tip, splayed out past the jaw and hooked back, so that from over its head
## the pair stands off the snout like tusks; and when the jaw drops, a row of
## uneven teeth up each jaw bone into the red, the lower fang at the front.
static func _fangs(bone: Block, sp: Spine, gape: float, hinge: Vector3, chin: Vector3) -> void:
	var f := sp.frame[11]
	var ahead := -f.z
	for flank: float in [-1.0, 1.0]:
		var side := f.x * flank
		var root := sp.hide(10.8, PI * 0.5 - flank * 1.62, -0.008)
		var long := 1.06 if flank > 0.0 else 1.14
		var path: Array[Vector3] = []
		for p: Vector3 in [Vector3(-0.014, 0.014, 0.004), Vector3(0.034, -0.040, 0.020), Vector3(0.068, -0.110, 0.018), Vector3(0.086, -0.190, -0.012), Vector3(0.076, -0.248, -0.070)]:
			path.append(root + (side * p.x + f.y * p.y + ahead * p.z) * long)
		bone.tube(path, [0.025, 0.031, 0.024, 0.012, 0.002], BONE, 5)
	if gape <= 0.3:
		return
	var open := clampf(gape / deg_to_rad(60.0), 0.0, 1.0)
	var head := sp.frame[9]
	var inside := (head.y * cos(gape * 0.5) - head.z * sin(gape * 0.5)).normalized()
	for flank: float in [-1.0, 1.0]:
		var back := hinge + head.x * flank * 0.12
		var front := chin + head.x * flank * (0.035 + 0.075 * open)
		for k in JAW_TEETH.size():
			var t: float = JAW_TEETH[k][0]
			var long: float = float(JAW_TEETH[k][1]) * (1.0 if (k + int(flank > 0.0)) % 2 else 0.84)
			var at := back.lerp(front, t) + head.x * flank * 0.05 * open * (1.0 - absf(2.0 * t - 1.0)) + inside * 0.03
			var lean := (inside - head.x * flank * (0.40 if k < JAW_TEETH.size() - 1 else -0.30) - head.z * 0.15).normalized()
			var wide := 0.012 + long * 0.17
			bone.tube([at - inside * 0.02, at + lean * long * 0.55, at + lean * long - head.z * long * 0.14], [wide, wide * 0.8, 0.003], BONE, 4)


## An ear: a thick ragged dish, open to the page, black with a pale lip and the
## cuts of its veins.
static func _ear(b: Block, sp: Spine, coat: Dictionary, flank: float, great: bool, foe := false) -> void:
	var f := sp.frame[8]
	var lead: bool = coat.get("lead", false)
	var root := sp.hide(8.1, PI * 0.5 - flank * 0.80, -0.02)
	# The Lead Rat's is small and laid back along the skull.
	var face := (Vector3.UP * 0.85 - f.z * 0.55 + f.x * flank * 0.25).normalized() if not lead else (Vector3.UP * 0.9 + f.z * 0.30 + f.x * flank * 0.35).normalized()
	var out := (f.x * flank * 0.86 + Vector3.UP * 0.36 + f.z * 0.46).normalized() if not lead else (f.x * flank * 0.55 + f.z * 0.80).normalized()
	out = (out - face * out.dot(face)).normalized()
	var across := face.cross(out)
	var r := (0.160 if great else 0.165) * (0.74 if lead else 1.0)
	var torn: bool = coat.get("torn", false) and flank > 0.0
	var n := 12 if great else 8
	var rim: Array[Vector3] = []
	var mid := root + out * r * 0.90
	for k in n:
		var a := TAU * k / n
		var ragged := 1.0 - 0.12 * float(k * 7 % 5 == 1) - (0.45 if torn and k in [1, 2] else 0.0)
		# Widest past its middle, with a blunt point.
		rim.append(mid + (out * (cos(a) + 0.16 * maxf(0.0, cos(a))) + across * sin(a) * 0.80) * r * ragged + face * 0.012)
	for k in n:
		var m := (k + 1) % n
		b.tri(mid - face * 0.06, rim[k], rim[m], coat.fur, mid + face)
		b.tri(mid + face * 0.004, rim[k], rim[m], coat.fur, mid - face)
	b.tube([root - out * 0.04 - face * 0.03, mid - out * r * 0.5 - face * 0.03], [0.06, 0.055], coat.fur, 5)
	var pale: Color = ((INK if foe else RED) if coat.get("pale", false) else BONE)
	# The hollow: cuts fanning from the root, longest in the middle.
	var from := mid - out * r * 0.62 + face * 0.02
	var cuts := (1 if lead else 5) if great else 1
	for k in cuts:
		var a := lerpf(-0.80, 0.80, k / float(maxi(1, cuts - 1))) if great and not lead else (0.1 * flank if lead else 0.0)
		var long := r * (1.42 - 0.50 * absf(a)) * (0.94 if k % 2 else 1.0)
		var dir := out * cos(a) + across * sin(a)
		var side := face.cross(dir) * (0.032 if great else 0.088)
		var tip := from + dir * long + face * 0.016
		var belly := from + dir * long * 0.66 + face * 0.022
		var foot := from + dir * r * 0.22
		b.tri(foot, belly + side, belly - side, pale, belly - face)
		b.tri(tip, belly + side, belly - side, pale, belly - face)


static func _fore(b: Block, bone: Block, sp: Spine, coat: Dictionary, flank: float, step: Array, great: bool) -> void:
	var f := sp.frame[5]
	var shoulder := sp.middle(5.3) + f.x * flank * sp.size[5].x * 0.72 - f.y * 0.04
	var paw := Vector3(shoulder.x + flank * 0.13, 0.045 + float(step[1]), shoulder.z - 0.05 + float(step[0]))
	var elbow := shoulder.lerp(paw, 0.5) + Vector3(flank * 0.07, 0.03, 0.10)
	b.tube([shoulder, elbow, paw], [0.115, 0.070, 0.045], coat.fur, 6 if great else 4)
	_foot(b, bone, coat, paw, Vector3(flank * 0.30, 0, -1.0).normalized(), 0.15 if great else 0.17, great, float(step[1]))


static func _hind(b: Block, bone: Block, sp: Spine, coat: Dictionary, flank: float, step: Array, great: bool) -> void:
	var f := sp.frame[2]
	var hip := sp.middle(2.1) + f.x * flank * sp.size[2].x * 0.60
	var heel := Vector3(hip.x + flank * 0.15, 0.05 + float(step[1]), hip.z + 0.06 + float(step[0]))
	var knee := Vector3(hip.x + flank * 0.15, (hip.y + heel.y) * 0.5 + 0.04, minf(hip.z, heel.z) - 0.10)
	b.tube([hip + f.y * 0.03 + f.z * 0.10, hip + f.y * 0.03 - f.z * 0.02, hip.lerp(knee, 0.6), knee, knee + (knee - hip).normalized() * 0.05], [0.08, 0.17, 0.155, 0.082, 0.01], coat.fur, 7 if great else 5)
	b.tube([knee, knee.lerp(heel, 0.75), heel], [0.072, 0.044, 0.030], coat.fur, 5 if great else 4)
	var ahead := Vector3(flank * 0.22, 0, -1.0).normalized()
	var ball := heel + ahead * 0.14
	b.tube([heel - ahead * 0.03 + Vector3.UP * 0.02, heel, ball, ball + ahead * 0.04], [0.004, 0.040, 0.046, 0.030], coat.fur, 5 if great else 4)
	_foot(b, bone, coat, ball, ahead, 0.15 if great else 0.18, great, float(step[1]))


## Toes spread wide, a bone claw on each.
static func _foot(b: Block, bone: Block, coat: Dictionary, at: Vector3, ahead: Vector3, long: float, great: bool, lifted: float) -> void:
	var toes := 4 if great else 3
	for k in toes:
		var a := lerpf(-0.85, 0.85, k / float(toes - 1))
		var out := ahead.rotated(Vector3.UP, a)
		var knuckle := at + out * long * 0.55 + Vector3.UP * 0.012
		b.tube([at - out * 0.02, knuckle], [0.036, 0.026], coat.fur, 4)
		var tip := at + out * long * (1.34 if great else 1.30) + Vector3.DOWN * minf(0.03, 0.02 + lifted)
		var side := out.cross(Vector3.UP) * (0.027 if great else 0.030)
		bone.tri(knuckle + side, knuckle - side, tip, BONE, knuckle + Vector3.DOWN)
		bone.tri(knuckle + side, knuckle + Vector3.DOWN * 0.03, tip, BONE, knuckle - side * 3.0)
		bone.tri(knuckle - side, knuckle + Vector3.DOWN * 0.03, tip, BONE, knuckle + side * 3.0)


## What the knot did to them: ribs, sores, scars.
static func _life(b: Block, sp: Spine, coat: Dictionary, rng: RandomNumberGenerator, foe := false) -> void:
	if coat.get("ribs", false):
		for flank: float in [-1.0, 1.0]:
			for k in 5:
				var s := 2.9 + 0.48 * k
				var last := Vector3.ZERO
				for j in 6:
					var a := PI * 0.5 - flank * lerpf(0.30, 1.75, j / 5.0)
					var p := sp.hide(s - 0.10 * j, a, 0.014)
					if j:
						var n := sp.out(s, a)
						var w := sp.turn_at(s).z * (0.020 * sin(PI * (j - 0.4) / 5.0) + 0.006)
						b.quad(last - w, last + w, p + w, p - w, BONE, p - n)
					last = p
	if coat.get("sores", false):
		for k in 7:
			var s := rng.randf_range(1.6, 6.4)
			var a := PI * 0.5 + rng.randf_range(-1.2, 1.2)
			var size := rng.randf_range(0.050, 0.095)
			b.gem(sp.hide(s, a, -0.01), sp.out(s, a), size, BONE)
			b.gem(sp.hide(s, a, size * 0.50), sp.out(s, a), size * 0.45, INK if foe else RED)
	if coat.get("scar", false):
		for k in 3:
			var s := 4.4 + 0.5 * k
			_leaf(b, sp, s, PI * 0.5 + 0.5, 0.30, 0.026, BONE if foe else RED, -0.9)


static func _tail(bone: Block, sp: Spine, pose: Array, great: bool) -> void:
	var root := sp.at[0] + sp.frame[0].z * 0.01
	var back := sp.frame[0].z
	var steps := 15 if great else 7
	var curl: float = pose[0]
	var up: float = pose[1]
	var path: Array[Vector3] = []
	for k in steps + 1:
		var t := k / float(steps)
		var p := root + Vector3(back.x, 0, back.z).normalized() * 1.05 * t * (1.0 - 0.14 * t)
		p.x += sin(t * 4.4) * curl * (0.4 + t)
		p.y = maxf(0.035, lerpf(root.y, 0.03, smoothstep(0.0, 0.55, t)) + up * sin(t * PI) * 1.4)
		path.append(p)
	ringed(bone, path, 0.062 if great else 0.070, 0.016, great)


## A bone tail through `path`, with a black ring at every joint.
static func ringed(b: Block, path: Array[Vector3], thick: float, thin: float, great: bool) -> void:
	var n := path.size() - 1
	for k in n:
		var t := k / float(n)
		var w := lerpf(thick, thin, t)
		var next := lerpf(thick, thin, (k + 1.0) / n)
		var cut := path[k].lerp(path[k + 1], 0.26)
		b.tube([path[k], cut], [w * 0.86, w * 0.90], INK, 5 if great else 4)
		b.tube([cut, path[k + 1]], [w * 1.08, next * 0.96], BONE, 5 if great else 4)


# -------------------------------------------------------------- the small cut
const SMALL := {"fur": INK, "cut": BONE, "girth": 1.16, "long": 0.94}

## What reads at forty pixels: one black shape inside one bone rim, one ear, one
## red eye, three cuts in the back and a black tail. Only the body carries a rim,
## so that rats laid over one another read like shingles. `foe`: one of a Wrath's
## (the Wheel, the mother sore's), its eye in the enemy's ink and a little larger.
static func little(figures: Node, pose: Dictionary, flank: float, foe := false) -> ArrayMesh:
	var skin := Block.new()
	var marks := Block.new()
	var sp := Spine.new(pose, SMALL)
	for i in JOINTS.size():
		if i >= 7:
			sp.size[i] *= 1.25 if i < 11 else 1.1
	var sides := 8
	var last: Array[Vector3] = []
	for i in JOINTS.size():
		var ring: Array[Vector3] = []
		for k in sides:
			ring.append(sp.at[i] + sp._round(i, TAU * k / sides, 0.0))
		for k in (sides if i else 0):
			var n := (k + 1) % sides
			skin.quad(last[k], last[n], ring[n], ring[k], INK, (sp.at[i] + sp.at[i - 1]) * 0.5)
		last = ring
	for k in sides:
		skin.tri(sp.at[0] + sp.frame[0].z * 0.04, sp.at[0] + sp._round(0, TAU * k / sides, 0.0), sp.at[0] + sp._round(0, TAU * (k + 1) / sides, 0.0), INK, sp.at[1])
		skin.tri(sp.at[NOSE] - sp.frame[NOSE].z * 0.03, last[k], last[(k + 1) % sides], INK, sp.at[NOSE - 1])
	# Legs, plain black.
	for side: float in [-1.0, 1.0]:
		var leg := 0 if side < 0.0 else 1
		for fore in [true, false]:
			var step: Array = (pose.fore if fore else pose.hind)[leg]
			var s := 5.3 if fore else 2.1
			var root := sp.middle(s) + sp.turn_at(s).x * side * 0.16
			var paw := Vector3(root.x + side * 0.19, 0.04 + float(step[1]), root.z + float(step[0]))
			marks.tube([root, root.lerp(paw, 0.55) + Vector3.UP * 0.04, paw, paw + Vector3(side * 0.04, 0, -0.14)], [0.13, 0.085, 0.06, 0.02], INK, 4)
	# The ear: a black dish with one pale hollow.
	var f := sp.frame[8]
	var foot := sp.hide(8.0, PI * 0.5 - flank * 0.62, -0.02)
	var face := (Vector3.UP - f.z * 0.35 + f.x * flank * 0.15).normalized()
	var out := (f.x * flank * 0.75 + Vector3.UP * 0.3 + f.z * 0.65).normalized()
	out = (out - face * out.dot(face)).normalized()
	var across := face.cross(out)
	for layer in 2:
		var r := 0.115 if layer else 0.215
		var mid := foot + out * 0.17 + face * (0.05 if layer else 0.02)
		for k in 8:
			var a := TAU * k / 8
			var b := TAU * (k + 1) / 8
			marks.tri(mid, mid + (out * cos(a) * 1.1 + across * sin(a) * 0.85) * r, mid + (out * cos(b) * 1.1 + across * sin(b) * 0.85) * r, BONE if layer else INK, mid - face)
	# The eye, on the same side.
	var up := PI * 0.5 - flank * 0.55
	marks.gem(sp.hide(9.5, up, 0.012), (sp.out(9.5, up) + Vector3.UP * 0.4).normalized(), 0.10 if foe else 0.082, FOE if foe else RED)
	for cut: Array in [[3.6, 0.50], [5.2, -0.30], [2.5, -0.55]]:
		_leaf(marks, sp, cut[0], PI * 0.5 - flank * float(cut[1]), 0.24, 0.054, BONE, flank * 0.04)
	# The tail, black and alone.
	var path: Array[Vector3] = []
	var widths: Array[float] = []
	var sway: Array = pose.get("tail", [0.2, 0.1])
	for k in 7:
		var t := k / 6.0
		path.append(Vector3(sin(t * 4.0) * float(sway[0]) * (0.3 + 0.7 * t), maxf(0.05, lerpf(sp.at[0].y, 0.05, smoothstep(0.0, 0.5, t)) + float(sway[1]) * sin(t * PI)), sp.at[0].z + 0.95 * t))
		widths.append(lerpf(0.075, 0.022, t))
	marks.tube(path, widths, INK, 4)
	var mesh := ArrayMesh.new()
	var hide: ShaderMaterial = figures.ink(Color.WHITE, BONE, SMALL_RIM)
	var plain: ShaderMaterial = figures.ink(Color.WHITE, INK, 0.0)
	hide.set_shader_parameter("flat_tones", true)
	plain.set_shader_parameter("flat_tones", true)
	skin.commit(mesh, hide)
	marks.commit(mesh, plain)
	return mesh


# ------------------------------------------------------------------ the pools
const SMALL_RIM := 0.095
const LIGHT_SLOTS := 180       # of each of the four running poses
const LIFT := 14.0             # over the roofs and the trees
## The first drawing of each: gallop 0-3, lunge 4-6, sit 7, climb 8.
const BEAST_SIT := 7
const BEAST_CLIMB := 8

static func beast_poses() -> Array:
	return RUN + LUNGE + [SIT, CLIMB]


static var _pool_cache := {}


static func clear_cache() -> void:
	_pool_cache.clear()


## What runs by the hundred, and the Giants. The Rat King is cut when it is near
## (cut_king), one drawing a frame.
static func fill(figures: Node) -> void:
	for k in RUN.size():
		var key := "rat%d" % k
		if not _pool_cache.has(key):
			_pool_cache[key] = little(figures, RUN[k], 1.0 if k % 2 else -1.0)
		figures.pool(key, _pool_cache[key] as ArrayMesh, LIGHT_SLOTS, true)
	var poses := beast_poses()
	for k in poses.size():
		var key := "beast%d" % k
		if not _pool_cache.has(key):
			_pool_cache[key] = rat(figures, poses[k], COATS[0], true, true, 0.085, LIFT)
		figures.pool(key, _pool_cache[key] as ArrayMesh, 8, true)
	if not _pool_cache.has("carried"):
		_pool_cache["carried"] = limp(figures)
	figures.pool("carried", _pool_cache["carried"] as ArrayMesh, 10, false)


## A Wrath's own rats ("rat_foe0".."rat_foe3": the Wheel's rim, the mother sore's),
## the four gallops with the enemy's eye, over the Colony's marks as the other turned
## beasts are. Cut the first time a Wrath draws them; a few hundred triangles each.
const FOE_SLOTS := 32

static func fill_foe(figures: Node) -> void:
	for k in RUN.size():
		var key := "rat_foe%d" % k
		if not _pool_cache.has(key):
			var mesh := little(figures, RUN[k], 1.0 if k % 2 else -1.0, true)
			preload("res://scripts/modes/endless/beast_figures.gd")._above_marks(mesh)
			_pool_cache[key] = mesh
		figures.pool(key, _pool_cache[key] as ArrayMesh, FOE_SLOTS, true)


## Heavy enough to part the wheel from a thousand black backs.
const KING_RIM := 0.15


## `foe`: a Wrath's knot ("king_foe%d%d", "fangs_foe"); its tails and knots have no
## red and are the Colony's own.
static func king_keys(foe := false) -> PackedStringArray:
	var keys := PackedStringArray()
	for k in 3:
		keys.append("knot%d" % k)
	keys.append_array(PackedStringArray(["fangs_foe" if foe else "fangs", "cord"]))
	for coat in COATS.size():
		for pose in 4:
			keys.append(("king_foe%d%d" if foe else "king%d%d") % [coat, pose])
	return keys


## One drawing's blocks. Any thread may cut them.
static func cut_king(key: String) -> Array:
	var cut: Array
	if key.begins_with("knot"):
		cut = knot(int(key))
	elif key == "fangs" or key == "fangs_foe":
		cut = fangs(key == "fangs_foe")
	elif key == "cord":
		cut = cord()
	else:
		var foe := key.begins_with("king_foe")
		var numbers := key.trim_prefix("king_foe" if foe else "king")
		var pose: Dictionary = [HAUL[0], HAUL[1], LUNGE[1], LUNGE[2]][int(numbers[1])]
		cut = _cut_rat(pose, COATS[int(numbers[0])], true, false, foe)
	for block: RefCounted in cut:
		block.prepare()
	return cut


## The blocks inked and given their batch, on the main thread. A Wrath's are inked
## over the Colony's marks, as the other turned beasts are.
static func ink_king(figures: Node, key: String, cut: Array) -> void:
	if figures.pools.has(key):
		return
	var mesh: ArrayMesh
	if key.begins_with("king"):
		var numbers := key.trim_prefix("king_foe" if key.begins_with("king_foe") else "king")
		mesh = _ink_rat(figures, cut, COATS[int(numbers[0])], KING_RIM, LIFT)
	else:
		mesh = _bind(figures, cut[0], cut[1], 0.075 if key.begins_with("fangs") else KING_RIM * 0.8, LIFT)
	if key.contains("_foe"):
		preload("res://scripts/modes/endless/beast_figures.gd")._above_marks(mesh)
	figures.pool(key, mesh, 24 if key == "cord" else (4 if key.begins_with("knot") else 1), key.begins_with("king") or key.begins_with("knot"))


static func _bind(figures: Node, fur: RefCounted, bone: RefCounted, rim: float, lift: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var inks: Array[ShaderMaterial] = [figures.ink(Color.WHITE, BONE, rim), figures.ink(Color.WHITE, INK, rim * 0.6)]
	(inks[1].next_pass as ShaderMaterial).next_pass = figures.rim(BONE, rim * 1.3)
	for ink in inks:
		ink.set_shader_parameter("flat_tones", true)
		var pass_ink := ink
		while pass_ink:
			pass_ink.set_shader_parameter("lift", lift)
			pass_ink = pass_ink.next_pass as ShaderMaterial
	fur.commit(mesh, inks[0])
	bone.commit(mesh, inks[1])
	return mesh


## Eight tails that nobody will ever untie, drawn as one: a thick band over and
## under itself round a wet black middle.
static func knot(drawing: int) -> Array:
	var fur := Block.new()
	var bone := Block.new()
	var lean := Basis.from_euler(Vector3([0.05, -0.05, 0.0][drawing], drawing * 0.07, [-0.04, 0.02, 0.06][drawing]))
	var path: Array[Vector3] = []
	for k in 46:
		var t := TAU * k / 45.0
		var far := (2.0 + cos(3.0 * t)) / 3.0 * 0.52
		path.append(lean * Vector3(far * cos(2.0 * t), 0.13 * sin(3.0 * t), far * sin(2.0 * t)) + Vector3.UP * 0.16)
	banded(bone, path, 0.104, 0.104, 2, 8)
	fur.tube([Vector3(0, -0.14, 0), Vector3(0, 0.0, 0), Vector3(0, 0.12, 0), Vector3(0, 0.17, 0)], [0.20, 0.42, 0.36, 0.08], INK, 9)
	return [fur, bone]


## A bone band through `path` with a black ring at every `every`th joint.
static func banded(b: Block, path: Array[Vector3], thick: float, thin: float, every: int, sides: int) -> void:
	var n := path.size() - 1
	var run: Array[Vector3] = []
	var widths: Array[float] = []
	for k in n + 1:
		var w := lerpf(thick, thin, k / float(n))
		run.append(path[k])
		widths.append(w)
		if k % every == every - 1 and k < n:
			b.tube(run, widths, BONE, sides)
			var cut := path[k].lerp(path[k + 1], 0.34)
			b.tube([path[k], cut], [w * 0.95, w * 0.95], INK, sides)
			run = [cut]
			widths = [w]
	if run.size() > 1:
		b.tube(run, widths, BONE, sides)


## The crown: their longest teeth, driven into a ring of hide that stands on a
## black pad, so that no tail shows between them. `foe` (Wrath): black at the gums.
static func fangs(foe := false) -> Array:
	var fur := Block.new()
	var bone := Block.new()
	var n := 7
	fur.tube([Vector3(0, -0.12, 0), Vector3(0, -0.06, 0), Vector3(0, 0.0, 0), Vector3(0, 0.05, 0)], [0.30, 0.62, 0.64, 0.10], INK, 12)
	var band := []
	var widths := []
	for k in n * 2 + 1:
		var a := TAU * k / (n * 2)
		band.append(Vector3(cos(a) * 0.40, 0.02 * (k % 2), sin(a) * 0.40))
		widths.append(0.085)
	fur.tube(band, widths, INK, 6)
	for k in n:
		var a := TAU * (k + 0.25) / n + PI * 0.5
		var out := Vector3(cos(a), 0, sin(a))
		var high: float = [0.74, 0.46, 0.62, 0.48, 0.68, 0.44, 0.58][k]
		var from := out * 0.40
		bone.tube([from + Vector3.DOWN * 0.04, from + out * 0.08 + Vector3.UP * high * 0.45, from + out * 0.02 + Vector3.UP * high], [0.115, 0.100, 0.012], BONE, 6)
		# Red at the gums.
		if not foe:
			fur.gem(from + out * 0.08, out, 0.050, RED)
	return [fur, bone]


## A taut length of tail, one long, along Z.
static func cord() -> Array:
	var fur := Block.new()
	var bone := Block.new()
	var path: Array[Vector3] = []
	for k in 8:
		var t := k / 7.0
		path.append(Vector3(sin(t * TAU) * 0.03, sin(t * PI) * -0.05, t - 0.5))
	banded(bone, path, 0.12, 0.09, 4, 7)
	return [fur, bone]


## Somebody, held across the middle: head and arms hang on one side, legs on the
## other. In metres, the hips at the origin, along X.
static func limp(figures: Node) -> ArrayMesh:
	var fur := Block.new()
	var bone := Block.new()
	fur.tube([Vector3(-0.10, 0.02, 0), Vector3(0.22, 0.06, 0), Vector3(0.52, -0.10, 0), Vector3(0.64, -0.22, 0)], [0.16, 0.21, 0.19, 0.07], GREY, 7)
	fur.tube([Vector3(-0.30, -0.02, 0.0), Vector3(-0.10, 0.02, 0), Vector3(0.10, 0.04, 0)], [0.25, 0.20, 0.19], INK, 7)
	for s: float in [-1.0, 1.0]:
		fur.tube([Vector3(-0.22, 0, s * 0.10), Vector3(-0.58, -0.14, s * 0.16), Vector3(-0.90, -0.52, s * 0.12), Vector3(-0.98, -0.54, s * 0.24)], [0.11, 0.10, 0.065, 0.05], INK, 5)
		fur.tube([Vector3(0.48, -0.04, s * 0.18), Vector3(0.72, -0.40, s * 0.30), Vector3(0.86, -0.70, s * 0.26)], [0.085, 0.07, 0.05], GREY, 5)
		bone.tube([Vector3(0.86, -0.70, s * 0.26), Vector3(0.92, -0.84, s * 0.27)], [0.06, 0.02], BONE, 4)
	bone.tube([Vector3(0.62, -0.20, 0), Vector3(0.74, -0.32, 0), Vector3(0.86, -0.44, 0), Vector3(0.92, -0.50, 0)], [0.08, 0.16, 0.15, 0.04], BONE, 7)
	for k in 3:
		fur.gem(Vector3(0.06 + 0.12 * k, 0.21, 0.05 * (k - 1)), Vector3(0, 1, 0.2).normalized(), 0.085 - 0.015 * k, RED)
	return _bind(figures, fur, bone, 0.05, LIFT)
