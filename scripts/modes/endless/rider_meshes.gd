extends RefCounted
## The Pale Rider (ADR 0016): Death, an old man gone to bone in a torn black
## shroud, leans out of the saddle of a starved pale horse and sweeps his sickle
## low across the street. The horse is bone inside an ink line, its ribs, hips and
## spine cut in ink through the hide; the rider is the black, his skull, his beard,
## his arms and the sickle's blade the bone, his eyes red.
## +Z ahead, +X his left, Y 0 the street; stood up and leaned back to the page like
## every upright figure. Opus, 2026-12-13.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const RED := Knife.RED
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
## The horse's ink line; a pale body has a bone hull outside it at twice.
const RIM := 0.065
## Death's black, in a bone rim.
const SHROUD_RIM := 0.065
## Its drawings at twelve a second: the walk beside the Colony, the gallop out
## and back with the blade laid low, and the rear where he turns.
const POSES := {
	"walk0": {"walk": 0}, "walk1": {"walk": 1}, "walk2": {"walk": 2}, "walk3": {"walk": 3},
	"ride0": {"ride": 0}, "ride1": {"ride": 1}, "ride2": {"ride": 2}, "ride3": {"ride": 3},
	"rear": {"rear": 1.0},
	# Turned on the Colony (wrath.gd): sat back on the haunches with the sickle trailing
	# low behind; half up; higher than the rear, the sickle cocked back over his skull;
	# the gallop's first stride with the blade swung out to the lane's edge; the skid at
	# the far end with the blade carried past.
	"gather": {"walk": 0, "gather": 1.0},
	"rear0": {"rear": 0.5},
	"rear1": {"rear": 1.25},
	"strike": {"ride": 0, "strike": 1.0},
	"skid": {"ride": 2, "skid": 1.0},
	# Round his ring (wrath.gd, the Reap): leant into the turn on a horse banked under
	# him, the sickle swung down round the inside and dragged behind him across the
	# ring, its hook open ahead so the edge leads and the point is the ring's inner edge.
	# Cut only for the foe; the player's Rider never rides a ring.
	"strike_in": {"ride": 0, "strike": 1.0, "inward": 1.0},
	"ride_in0": {"ride": 0, "inward": 1.0}, "ride_in1": {"ride": 1, "inward": 1.0},
	"ride_in2": {"ride": 2, "inward": 1.0}, "ride_in3": {"ride": 3, "inward": 1.0},
}
## Cut for a god turned on the Colony: the red of his eyes and his blade in the enemy's ink.
static var _foe := false
## The gallop, a flying one as the old prints have it: for the left fore, right
## fore, left hind and right hind, how far ahead of its root the hoof is and how
## high: stretched, hinds down, fores down, gathered.
const GALLOP := [
	[[0.66, 0.32], [0.50, 0.22], [-0.66, 0.30], [-0.50, 0.18]],
	[[0.02, 0.46], [-0.14, 0.34], [0.16, 0.0], [0.34, 0.0]],
	[[0.30, 0.0], [0.12, 0.0], [-0.46, 0.26], [-0.30, 0.40]],
	[[-0.26, 0.36], [-0.10, 0.26], [0.36, 0.30], [0.22, 0.20]],
]


## Where each drawing holds its blade, by pose, for the red that fills it.
static var _blades := {}
static var _cutting := ""
## The red is cut in this many steps of the load.
const FILLS := 8


static func key(pose: String) -> String:
	return "rider_%s" % pose


static func fill_key(pose: String, share: float) -> String:
	return "rider_fill_%s_%d" % [pose, clampi(ceili(share * FILLS), 1, FILLS)]


## The red that fills the blade from its heel as his scythe loads (R2): the
## same crescent as far as `share` of it, a little proud of the bone so it
## covers it. Cut after the drawing of the same pose, which says where it is.
static func fill(figures: Node, pose: String, share: float) -> ArrayMesh:
	if not _blades.has(pose):
		rider(figures, POSES[pose], pose)
	var xf: Transform3D = _blades[pose]
	var k := Knife.new()
	var step := clampi(ceili(share * FILLS), 1, FILLS) / float(FILLS)
	k.plate(k.pale, _crescent(step, 0.012), xf, 0.058, RED)
	var pale: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM * 0.6)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, SHROUD_RIM), pale, cuts])


## The blade's crescent as far as `share` of it from the heel, `grow` wider.
static func _crescent(share: float, grow := 0.0) -> Array[Vector2]:
	var radius := 0.5
	var outline: Array[Vector2] = []
	var inner: Array[Vector2] = []
	var n := maxi(2, ceili(12 * share))
	for i in n + 1:
		var t := share * i / float(n)
		var a := t * 2.75
		var p := Vector2(radius * sin(a), radius - radius * cos(a))
		var normal := Vector2(sin(a), -cos(a))
		# Broad through its first half, then drawn to a point.
		var w := 0.3 * pow(sin(PI * pow(t, 0.55)), 0.9) + 0.03 * (1.0 - t)
		outline.append(p + normal * (w + grow))
		inner.append(p - normal * grow)
	inner.reverse()
	outline.append_array(inner)
	return outline


## One drawing of the Rider on his horse.
static func rider(figures: Node, pose: Dictionary, name := "", foe := false) -> ArrayMesh:
	_cutting = name if not foe else ""
	_foe = foe
	var k := Knife.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 1349
	var at := _horse(k, pose, dice)
	_death(k, pose, at, dice)
	var pale: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM)
	(pale.next_pass as ShaderMaterial).next_pass = figures.rim(BONE, RIM * 2.0)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, SHROUD_RIM), pale, cuts])


## The red of his eyes and his blade: the enemy's ink when he is turned on the Colony.
static func _red() -> Color:
	return Knife.TRIM if _foe else RED


## The horse: a starved barrel with the belly tucked up under it, legs of knobs,
## a long head hung low as a skull is. Gives back where the rider sits and where
## the bit is.
static func _horse(k: Knife, pose: Dictionary, _dice: RandomNumberGenerator) -> Dictionary:
	var riding := pose.has("ride")
	var rearing := pose.has("rear")
	var high: float = pose.get("rear", 0.0)
	var gather: float = pose.get("gather", 0.0)
	var skid: float = pose.get("skid", 0.0)
	var d: int = pose.get("ride", pose.get("walk", 0))
	# Banked into the ring's turn about the street under it, its hooves left out wide.
	var bank := 0.1 * float(pose.get("inward", 0.0))
	var lift := 0.0
	var pitch := 0.0
	var pivot := Vector3(0, 1.2, 0)
	var legs: Array
	if rearing:
		pitch = -0.6 * high
		pivot = Vector3(0, 1.0, -0.7)
	elif gather > 0.0:
		# Down on its hocks, the forehand up a little and the forelegs planted ahead.
		pitch = -0.16
		pivot = Vector3(0, 1.0, -0.7)
		lift = -0.2
		legs = [[0.42, 0.0], [0.30, 0.0], [0.62, 0.0], [0.5, 0.0]]
	elif skid > 0.0:
		# Braking at the end of its run: the hinds far under it, the fores braced ahead.
		pitch = -0.2
		pivot = Vector3(0, 1.0, -0.7)
		lift = -0.1
		legs = [[0.7, 0.0], [0.56, 0.04], [0.78, 0.0], [0.64, 0.0]]
	elif riding:
		lift = [0.16, 0.0, 0.04, 0.13][d]
		pitch = [-0.05, -0.08, 0.08, 0.0][d]
		legs = GALLOP[d]
	else:
		lift = [0.0, 0.03, 0.0, 0.03][d]
		legs = []
		for off: float in [0.25, 0.75, 0.0, 0.5]:
			var p := fposmod(d / 4.0 - off, 1.0)
			if p < 0.7:
				legs.append([lerpf(0.26, -0.26, p / 0.7), 0.0])
			else:
				var q := (p - 0.7) / 0.3
				legs.append([lerpf(-0.26, 0.26, q), 0.22 * sin(PI * q)])
	var place := func(p: Vector3) -> Vector3:
		return (pivot + (p - pivot).rotated(Vector3.RIGHT, pitch) + Vector3.UP * lift).rotated(Vector3.BACK, bank)
	# The barrel, the belly tucked up: deep at the chest, shallow behind the girth.
	var back: Array = []
	for p: Vector3 in [Vector3(0, 1.22, -0.94), Vector3(0, 1.21, -0.56), Vector3(0, 1.25, -0.06), Vector3(0, 1.22, 0.42), Vector3(0, 1.15, 0.76)]:
		back.append(place.call(p))
	var barrel := Knife.Hide.new(back, [Vector2(0.16, 0.2), Vector2(0.26, 0.3), Vector2(0.22, 0.26), Vector2(0.27, 0.36), Vector2(0.2, 0.27)], 0.0, 3, Callable(), Vector3.UP)
	k.skin(k.pale, barrel, 10, BONE)
	# Ribs down both flanks, sloping back; the spine between two cuts; the hips
	# standing out of the hide with a hollow before them; the shoulder blade.
	for s: float in [1.0, -1.0]:
		for i in 6:
			var u := 1.72 + 0.25 * i
			k.gouge(barrel, Vector2(u, s * 0.42), Vector2(u - 0.34, s * 2.05), 0.034 + 0.006 * (i % 2), INK, 0.0, 0.03)
		k.gouge(barrel, Vector2(0.4, s * 0.28), Vector2(3.3, s * 0.3), 0.03, INK, 0.0, 0.03)
		k.pale.gem(barrel.at(0.95, s * 0.95, 0.05), barrel.out(0.95, s * 0.95), 0.1, BONE)
		k.gouge(barrel, Vector2(1.38, s * 0.72), Vector2(1.24, s * 1.95), 0.045, INK, 0.0, 0.03)
		k.gouge(barrel, Vector2(3.12, s * 0.5), Vector2(3.42, s * 1.6), 0.04, INK, 0.0, 0.03)
	# Legs, a knob at every joint, the fores' knees forward and the hocks back.
	var roots := [Vector3(0.15, 1.0, 0.5), Vector3(-0.15, 1.0, 0.5), Vector3(0.15, 1.06, -0.68), Vector3(-0.15, 1.06, -0.68)]
	for i in 4:
		var root: Vector3 = place.call(roots[i])
		var fore := i < 2
		var foot: Vector3
		if rearing and fore and high > 1.1:
			# Higher, the forelegs paw: one struck out, one tucked.
			foot = root + [Vector3(0, -0.22, 0.56), Vector3(0, -0.52, 0.16)][i]
		elif rearing and fore and high < 0.9:
			foot = root + Vector3(0, -0.62, 0.22 + 0.1 * i)
		elif rearing and fore:
			foot = root + Vector3(0, -0.42, 0.32 + 0.12 * i)
		elif rearing:
			foot = Vector3(root.x, 0.0, root.z + [0.1, -0.08][i - 2])
		else:
			foot = Vector3((roots[i] as Vector3).x, float(legs[i][1]), roots[i].z + float(legs[i][0]))
		var bend := Vector3.BACK if fore else Vector3.FORWARD
		var hoof := foot + Vector3.UP * 0.1
		k.limb(k.pale, root, hoof, Vector2(0.56, 0.5) if fore else Vector2(0.6, 0.52), bend, [0.13, 0.075, 0.085, 0.045, 0.055], BONE, 6)
		k.dark.tube([hoof, foot], [0.055, 0.075], INK, 6)
	# The neck and the head: hung low walking, thrust out at the gallop, thrown up
	# rearing.
	var neck: Array
	var muzzle: Vector3
	if rearing:
		neck = [Vector3(0, 1.36, 0.56), Vector3(0, 1.72, 0.74), Vector3(0, 1.98, 0.84)]
		muzzle = Vector3(0, 1.78, 1.28)
	elif riding:
		neck = [Vector3(0, 1.36, 0.56), Vector3(0, 1.46, 0.92), Vector3(0, 1.46, 1.24)]
		muzzle = Vector3(0, 1.12, 1.76)
	else:
		var nod := 0.05 * sin(TAU * d / 4.0)
		neck = [Vector3(0, 1.36, 0.56), Vector3(0, 1.42, 0.88), Vector3(0, 1.3 + nod, 1.12)]
		muzzle = Vector3(0, 0.86 + nod, 1.42)
	for i in neck.size():
		neck[i] = place.call(neck[i])
	muzzle = place.call(muzzle)
	var poll: Vector3 = neck[2]
	k.pale.tube(neck, [0.2, 0.15, 0.11], BONE, 8)
	var face := (muzzle - poll).normalized()
	var side := face.cross(Vector3.UP).normalized()
	var open := 0.1 if riding else 0.18 if rearing else 0.0
	# A horse's skull: the jowl deep behind, the face narrow, the muzzle a little
	# wider again at the nostrils.
	var low := face.cross(side).normalized()
	var skull := Knife.Hide.new([poll - face * 0.05, poll.lerp(muzzle, 0.2) + low * 0.06, poll.lerp(muzzle, 0.58), muzzle - face * 0.03],
		[Vector2(0.085, 0.1), Vector2(0.095, 0.16), Vector2(0.065, 0.085), Vector2(0.07, 0.085)], 0.0, 3, Callable(), -low)
	k.skin(k.pale, skull, 8, BONE)
	var jaw := muzzle + Vector3.DOWN * (0.07 + open)
	k.pale.tube([poll.lerp(muzzle, 0.42) + Vector3.DOWN * 0.07, jaw], [0.055, 0.035], BONE, 5)
	k.marks.tube([poll.lerp(muzzle, 0.5) + Vector3.DOWN * 0.05, muzzle.lerp(jaw, 0.5)], [0.035, 0.03 + open * 0.3], INK, 5)
	for s: float in [1.0, -1.0]:
		var eye := poll.lerp(muzzle, 0.16) + side * s * 0.085 + Vector3.UP * 0.03
		k.marks.gem(eye, (side * s + Vector3.UP * 0.6).normalized(), 0.05, INK)
		k.marks.gem(eye + (side * s + Vector3.UP * 0.6).normalized() * 0.02, (side * s + Vector3.UP * 0.6).normalized(), 0.018, _red())
		# The cheek fallen in under the eye; the ears laid back.
		k.sliver(poll.lerp(muzzle, 0.3) + side * s * 0.09, poll.lerp(muzzle, 0.78) + side * s * 0.065, 0.03, side * s, INK)
		k.pale.tube([poll + side * s * 0.05, poll + side * s * 0.08 + Vector3(0, 0.13, 0) - face * 0.14], [0.035, 0.0], BONE, 4)
		k.marks.gem(muzzle + side * s * 0.035 + face * 0.02, face, 0.022, INK)
	# The mane in torn locks, blown back at the gallop, hung over walking.
	for j in 6:
		var u := j / 5.0
		var root: Vector3 = (neck[0] as Vector3).lerp(poll, u) + Vector3.UP * 0.1
		var long := 0.22 + 0.16 * ((j * 3) % 4) / 3.0
		var fall: Vector3
		if riding:
			fall = Vector3(0, 0.12, -1.0).normalized() * long * 1.5
		else:
			fall = Vector3(0.5, -0.85, -0.1).normalized() * long
		k.dark.tri(root - face * 0.07, root + face * 0.07, root + fall + Vector3(0.03 * (j % 2), 0, 0), INK, root + Vector3.DOWN)
		k.dark.tri(root + face * 0.07, root - face * 0.07, root + fall + Vector3(0.03 * (j % 2), 0, 0), INK, root + Vector3.UP)
	# A thin tail: streaming at the gallop, hanging walking, on the street rearing.
	var dock: Vector3 = place.call(Vector3(0, 1.3, -0.94))
	for j in 3:
		var w := (j - 1) * 0.08
		var tip: Vector3
		if riding:
			tip = dock + Vector3(w, -0.08 + 0.1 * j, -0.9 - 0.15 * j)
		elif rearing:
			tip = Vector3(dock.x + w, 0.04, dock.z - 0.55 - 0.1 * j)
		else:
			tip = dock + Vector3(w, -0.72 - 0.06 * j, -0.2)
		k.dark.tube([dock, dock.lerp(tip, 0.5) + Vector3(w * 0.5, 0.05, 0), tip], [0.06, 0.045, 0.0], INK, 5)
	return {"seat": place.call(Vector3(0, 1.5, -0.12)), "bit": muzzle.lerp(jaw, 0.5), "riding": riding, "rearing": rearing, "d": d, "pitch": pitch,
		"high": high, "gather": gather, "skid": skid, "strike": float(pose.get("strike", 0.0)), "inward": bank > 0.0}


## Death in the saddle: a hunched black shroud, its skirts over the horse's flanks
## and bone shins under them, a long tail of it torn behind; a bald skull thrown
## up to the page with a bone beard; bone arms, one at the reins and one with the
## sickle, laid low beside him at the gallop, over his shoulder walking, high
## when the horse rears.
static func _death(k: Knife, _pose: Dictionary, at: Dictionary, _dice: RandomNumberGenerator) -> void:
	var riding: bool = at.riding
	var rearing: bool = at.rearing
	var d: int = at.d
	var seat: Vector3 = at.seat
	var high: float = at.high
	var gather: float = at.gather
	var skid: float = at.skid
	var strike: float = at.strike
	var inward: bool = at.inward
	var lean := 0.42 if riding else 0.08 if rearing else 0.18
	var out := 0.22 if riding else 0.0
	if inward:
		# Leant into the turn with his horse, further over the inside after the blade.
		lean = 0.45 if strike > 0.0 else 0.4
		out = 0.5 if strike > 0.0 else 0.38
	elif gather > 0.0:
		lean = 0.62    # bent low over the neck, to go
	elif skid > 0.0:
		lean = 0.7     # thrown forward as it brakes
		out = 0.12
	elif strike > 0.0:
		out = 0.46     # hung out of the saddle after the blade
	elif rearing and high > 1.1:
		lean = -0.08   # back in the saddle, the sickle cocked
	if strike > 0.0 or skid > 0.0:
		# The thrown-back shroud must not fold on itself: the gallop's drawing of it.
		riding = true
	var up := (Basis.from_euler(Vector3(lean, 0.0, out)) * Vector3.UP).normalized()
	var hips := seat + Vector3.UP * 0.06
	var chest := hips + up * 0.42
	var shoulders := hips + up * 0.64
	var neck := hips + up * 0.76
	k.dark.tube([hips + Vector3.DOWN * 0.08, hips, hips + up * 0.24, chest, shoulders, neck], [0.26, 0.24, 0.17, 0.2, 0.25, 0.09], INK, 10)
	# His skirts over the flanks, torn; under them bone shins.
	for s: float in [1.0, -1.0]:
		for j in 4:
			var z := lerpf(-0.32, 0.18, j / 3.0)
			var top := hips + Vector3(s * 0.16, -0.04, z)
			var hem := Vector3(seat.x + s * 0.36, 0.98 + 0.1 * ((j + (1 if s > 0.0 else 0)) % 2), top.z - (0.28 if riding else 0.08))
			if j == 2:
				hem.y -= 0.14
			k.dark.tri(top - Vector3(0, 0, 0.1), top + Vector3(0, 0, 0.1), hem, INK, (top + hem) * 0.5 - Vector3(s, 0, 0))
		var knee := hips + Vector3(s * 0.3, -0.36, 0.12)
		var heel := knee + Vector3(s * 0.04, -0.4, -0.06 if riding else 0.08)
		k.pale.tube([knee, knee.lerp(heel, 0.5), heel], [0.05, 0.035, 0.045], BONE, 5)
		k.pale.tube([heel, heel + Vector3(0, -0.02, 0.14)], [0.04, 0.0], BONE, 4)
		k.sliver(hips + Vector3(s * 0.2, -0.02, -0.1), Vector3(seat.x + s * 0.35, 1.12, hips.z - 0.3), 0.085, Vector3(s, 0.4, 0), Knife.BONE)
	# The shroud's tail, three tongues behind: streaming at the gallop, over the
	# rump walking.
	for j in 3:
		var s := (j - 1) * 0.12
		var wave := 0.12 * sin(TAU * (d / 4.0 + j * 0.3))
		var path: Array
		if riding:
			path = [shoulders + Vector3(s, -0.02, -0.08), shoulders + Vector3(s * 1.6, 0.04 + wave, -0.6), shoulders + Vector3(s * 2.2, -0.08 - wave, -1.15), shoulders + Vector3(s * 2.6, 0.02 + wave, -1.55 - 0.2 * (j % 2))]
		else:
			path = [shoulders + Vector3(s, -0.02, -0.1), shoulders + Vector3(s * 1.4, -0.32, -0.42), hips + Vector3(s * 1.8, -0.18, -0.62), hips + Vector3(s * 2.4, -0.55 - 0.15 * j, -0.78)]
		k.strap(k.dark, path, [0.2, 0.24, 0.17, 0.02], 0.04, Vector3.UP, INK)
		if j != 1:
			k.sliver((path[0] as Vector3).lerp(path[1], 0.5) + Vector3.UP * 0.05, (path[2] as Vector3) + Vector3.UP * 0.04, 0.085, Vector3.UP, BONE)
	# The hood thrown back off his skull.
	k.dark.tube([neck + Vector3(0, 0.03, -0.02), neck + Vector3(0, 0.16, -0.22), neck + Vector3(0, 0.04, -0.42)], [0.2, 0.23, 0.02], INK, 8)
	# The skull, turned up to the page; red in its eyes; a long beard of bone.
	var face := Vector3(0, 0.5, 0.87).rotated(Vector3.RIGHT, -lean * 0.4) if not rearing else Vector3(0, 0.62, 0.78)
	# Cut half as large again as a man's: it is what he is.
	var big := 1.45
	var head := neck + up * 0.17 + face * 0.05
	var side := face.cross(Vector3.UP).normalized()
	var crown := face.cross(side).normalized() * -1.0
	k.pale.tube([head - face * 0.12 * big, head, head + (face * 0.08 - crown * 0.02) * big, head + (face * 0.15 - crown * 0.08) * big], [0.09 * big, 0.135 * big, 0.12 * big, 0.075 * big], BONE, 8)
	for s: float in [1.0, -1.0]:
		var eye := head + (face * 0.11 + side * s * 0.058 + crown * 0.03) * big
		k.marks.gem(eye, face, 0.05 * big, INK)
		k.marks.gem(eye + face * 0.03 * big, face, 0.02 * big, _red())
		# The cheekbone, a cut under each eye.
		k.marks.tube([eye - crown * 0.06 * big - side * s * 0.01, eye - crown * 0.08 * big + side * s * 0.05 * big], [0.018 * big, 0.0], INK, 4)
	k.marks.gem(head + (face * 0.155 - crown * 0.025) * big, face, 0.026 * big, INK)
	k.marks.tube([head + (face * 0.13 - crown * 0.085 + side * 0.055) * big, head + (face * 0.15 - crown * 0.09 - side * 0.055) * big], [0.02 * big, 0.02 * big], INK, 4)
	for j in 5:
		var x := (j - 2.0) * 0.045
		var root := head + (face * 0.11 - crown * 0.1 + side * x) * big
		var blow := Vector3(x * 1.6, -0.08, -0.46) if riding else Vector3(x * 2.0, -0.36, 0.08)
		var long := 0.8 + 0.3 * ((j * 2) % 3) / 2.0
		k.pale.tube([root, root + blow * 0.5 * long + Vector3(0.04 * (j % 2), 0, 0), root + blow * long], [0.05, 0.042, 0.0], BONE, 4)
	# The bridle arm: a black sleeve, a bone forearm, the reins to the bit.
	var shoulder_l := shoulders + Vector3(0.22, -0.03, 0.0)
	var hand_l := shoulders + (Vector3(0.24, -0.32, 0.28) if rearing else Vector3(0.17, -0.42, 0.4))
	var elbow_l := k.limb(k.pale, shoulder_l, hand_l, Vector2(0.32, 0.3), Vector3(1, -0.2, -1), [0.05, 0.04, 0.045, 0.035, 0.04], BONE, 5)
	k.dark.tube([shoulder_l, shoulder_l.lerp(elbow_l, 0.9)], [0.11, 0.13], INK, 7)
	k.pale.gem(hand_l, (hand_l - elbow_l).normalized(), 0.055, BONE)
	var bit: Vector3 = at.bit
	for s: float in [1.0, -1.0]:
		k.marks.tube([hand_l, hand_l.lerp(bit, 0.5) + Vector3(s * 0.04, -0.1, 0), bit + Vector3(s * 0.06, 0, 0)], [0.018, 0.018, 0.018], INK, 4)
	# The sickle arm, and the sickle.
	var shoulder_r := shoulders + Vector3(-0.22, -0.03, 0.0)
	var hand_r: Vector3
	var haft: Vector3
	var turn: float
	var flat := riding
	# The blade drawn as big as the lane it cuts in the stroke (exaggerated to the reach).
	var blade := 1.0
	if inward:
		# Thrust out ahead over the horse's head and turned over, so the hook curls into
		# the ring and its point is the ring's inner edge (1.2 m in from his path, as
		# the mark is); larger and further out in the stroke.
		if strike > 0.0:
			hand_r = shoulders + Vector3(0.14, -0.32, 0.45)
			haft = Vector3(0.45, -0.1, 0.88).normalized()
			blade = 1.2
		else:
			hand_r = shoulders + Vector3(0.12, -0.3 + float([0.0, 0.04, -0.03, 0.02][d]), 0.42)
			haft = Vector3(0.35, -0.12, 0.9).normalized()
			blade = 1.05
		turn = 0.0
	elif gather > 0.0:
		# Drawn back low behind him, laid flat, trailing.
		hand_r = hips + Vector3(-0.42, 0.04, -0.3)
		haft = Vector3(-0.35, -0.22, -0.9).normalized()
		turn = 0.0
		flat = true
		blade = 1.15
	elif strike > 0.0:
		# Swung out and round to the right, laid flat at the lane's edge.
		hand_r = shoulders + Vector3(-0.98, -0.58, 0.5)
		haft = Vector3(-0.8, -0.22, 0.56).normalized()
		turn = 0.0
		blade = 1.5
	elif skid > 0.0:
		# Carried on past, behind him.
		hand_r = shoulders + Vector3(-0.6, -0.5, -0.36)
		haft = Vector3(-0.5, -0.3, -0.8).normalized()
		turn = 0.0
		blade = 1.25
	elif rearing and high > 1.1:
		# Cocked back over his skull, as high as he can reach.
		hand_r = shoulders + Vector3(-0.3, 0.68, -0.16)
		haft = Vector3(-0.2, 0.86, -0.46).normalized()
		turn = 1.25
		blade = 1.3
	elif rearing and high < 0.9:
		hand_r = shoulders + Vector3(-0.4, 0.26, 0.04)
		haft = Vector3(-0.3, 0.9, -0.1).normalized()
		turn = 1.1
		blade = 1.1
	elif riding:
		hand_r = shoulders + Vector3(-0.6, -0.62, 0.12)
		haft = Vector3(-0.55, -0.32, 0.3).normalized()
		turn = 0.0
	elif rearing:
		hand_r = shoulders + Vector3(-0.34, 0.52, 0.06)
		haft = Vector3(-0.15, 0.95, 0.1).normalized()
		turn = 1.1
	else:
		hand_r = hips + Vector3(-0.32, 0.18, 0.22)
		haft = Vector3(-0.08, 0.92, -0.32).normalized()
		turn = 1.05
	var elbow_r := k.limb(k.pale, shoulder_r, hand_r, Vector2(0.34, 0.33), Vector3(-1, -0.3, -0.6), [0.05, 0.04, 0.045, 0.035, 0.04], BONE, 5)
	k.dark.tube([shoulder_r, shoulder_r.lerp(elbow_r, 0.9)], [0.11, 0.13], INK, 7)
	k.pale.gem(hand_r, (hand_r - elbow_r).normalized(), 0.055, BONE)
	var heel := hand_r - haft * 0.2
	var neb := hand_r + haft * 0.78 * blade
	k.dark.tube([heel, hand_r, neb], [0.04, 0.036, 0.04 * blade], INK, 5)
	_sickle(k, neb, haft, turn, flat, blade, inward)


## A sickle as tall as a man, its blade a crescent swept round from the haft's
## end, bone with an ink edge and blood at the point. Laid flat at the gallop, so
## it is the whole crescent from above; turned up to the page when it is carried.
## `over`: laid flat turned over, so it curls to his right, not his left.
static func _sickle(k: Knife, root: Vector3, haft: Vector3, turn: float, riding: bool, big := 1.0, over := false) -> void:
	var x := haft
	var face := Vector3.UP
	if riding:
		x = Vector3(haft.x, 0.0, haft.z).normalized()
		if over:
			face = Vector3.DOWN
	else:
		face = x.cross(Vector3.RIGHT).normalized()
		if face.dot(Vector3(0, 0.5, 0.87)) < 0.0:
			face = -face
		face = face.rotated(x, turn - 1.0)
	var y := face.cross(x).normalized()
	if not riding and y.dot(Vector3.BACK) < 0.0:
		y = -y
		face = -face
	var radius := 0.5
	var xf := Transform3D(Basis(x * big, y * big, face), root)
	if _cutting != "":
		_blades[_cutting] = xf
	k.plate(k.pale, _crescent(1.0), xf, 0.04, BONE)
	# Blood along the edge near the point; on a god turned on the Colony, the enemy's
	# ink along the whole of the striking edge.
	var a0 := 1.25 if _foe else 2.0
	var a1 := 2.65
	# On the face turned up to the page.
	var up := -1.0 if over and riding else 1.0
	var e0 := xf * Vector3(radius * sin(a0) - sin(a0) * 0.03, radius - radius * cos(a0) + cos(a0) * 0.03, 0.03 * up)
	var e1 := xf * Vector3(radius * sin(a1) - sin(a1) * 0.03, radius - radius * cos(a1) + cos(a1) * 0.03, 0.03 * up)
	k.sliver(e0, e1, 0.05 * (1.3 if _foe else 1.0) * sqrt(big), face * up, _red())
