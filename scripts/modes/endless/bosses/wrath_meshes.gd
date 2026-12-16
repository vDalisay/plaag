extends RefCounted
## Wrath's copy of the Lead Rat (wrath.gd), and the sign of the Patron it was sent with.
## Cut on the Lead Rat's own spine (rat_meshes.gd Spine, its long snout, its ruff, its
## laid-back ears and sabre fangs), shown at one and a half times its size, gone to tar:
## the coat black and heavy, the belly sagging into a torn hem; its cuts run down the
## flanks as tar runs, thin from the ridge and fat where they stop, and a light lies broken
## along the ridge; a black crown sunk crooked into the skull to its points (the yellow
## crown is the Lead Rat's alone); slit eyes in the enemy's ink under heavy brows; a few
## drips hanging off it. The enemy's: black, cut densely, its ink only on its danger (the
## eyes, the throat of its bite). Its tail is black with a few bone rings, the Lead Rat's
## turned over. -Z ahead as the Lead Rat's drawings are, +X its right, Y 0 the street, in
## the spine's units (wrath.gd sizes it).
##
## A sign is its own drawing (sign_<patron>_<place>, and _out when the power leaves it),
## hung on the body where the body's drawing marks that place ("anchor_<place>": the ridge
## over the shoulders, the skull, the rump), in that place's frame: +X the right flank,
## +Y off the ridge, +Z back toward the tail. Each is 0.4 to 0.6 of the spine's units, a
## metre or so as shown. The whole Patron never stands in the street.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const BONE := Knife.BONE
const INK := Knife.INK
const DARK := Knife.DARK
const GREY := Knife.GREY
const TRIM := Knife.TRIM
const RIM := 0.05
const AIMED := {}
const SHOWN := ["walk1", "lunge", "rear", "gather"]
## The Lead Rat's coat (lead_figure.gd COAT): its spine, snout and ruff.
const COAT := {"fur": INK, "cut": BONE, "girth": 1.04, "long": 1.0, "nicks": 0.75, "lead": true}

## Every drawing of the copy (wrath.gd copy_pose()), two of the holds boiling, what is left
## of it on its feast, and every Patron's sign at rest and as its power leaves it.
const POSES := {
	"walk0": {}, "walk1": {}, "walk2": {}, "walk3": {}, "gather": {}, "gather_boil": {}, "rear": {}, "rear_boil": {},
	"lunge": {}, "slam": {}, "roll": {}, "flinch": {}, "fall": {}, "half_eaten": {},
	"sign_great_crow_back": {}, "sign_great_crow_back_out": {},
	"sign_wyrm_back": {}, "sign_wyrm_back_out": {}, "sign_wyrm_head": {}, "sign_wyrm_head_out": {},
	"sign_rider_back": {}, "sign_rider_back_out": {},
	"sign_danse_head": {}, "sign_danse_head_out": {},
	"sign_rat_wheel_rump": {}, "sign_rat_wheel_rump_out": {}, "sign_rat_wheel_core": {}, "sign_rat_wheel_core_out": {},
	"sign_rat_king_rump": {}, "sign_rat_king_rump_out": {},
	"sign_great_bubo_back": {}, "sign_great_bubo_back_out": {},
	"sign_maw_head": {}, "sign_maw_head_out": {},
	"sign_tide_back": {}, "sign_tide_back_out": {},
	"sign_drowned_back": {}, "sign_drowned_back_out": {},
}
## Where each Patron's sign grows out of the copy.
const SIGNS := {
	"great_crow": ["back"], "wyrm": ["back", "head"], "rider": ["back"], "danse": ["head"],
	"rat_wheel": ["rump", "core"], "rat_king": ["rump"], "great_bubo": ["back"], "maw": ["head"],
	"tide": ["back"], "drowned": ["back"],
}
## Along the spine, where each place is; the core is the body's heart, in its own frame.
const PLACES := {"back": 5.6, "head": 9.3, "rump": 1.2, "core": -1.0}

## The bites its feast takes out of it (knife.gd gnaw), on the flank and belly the page sees
## as it lies thrown (wrath.gd fall, rolled 2.2 about its length): along, round (0 the
## ridge, PI/2 the right flank), half along, half round, depth.
const BITES := [[4.2, 1.95, 1.3, 0.80, 0.55], [6.6, 1.45, 0.75, 0.55, 0.42], [2.3, 2.45, 0.6, 0.5, 0.34]]

## Tar running down each flank: along, off the ridge (round the hide, 0 the ridge) where it
## starts and where its drop hangs, how fat the drop.
const RUNS := [[2.0, 0.50, 1.36, 0.050], [3.0, 0.34, 1.58, 0.062], [3.9, 0.62, 1.30, 0.044],
	[4.8, 0.40, 1.62, 0.058], [5.8, 0.56, 1.40, 0.048], [6.8, 0.48, 1.22, 0.038]]


static func drawing(_action: String, _t: float, _since: float, _clock: float, _stride: float) -> Array:
	return ["walk0", 0.0, 1.0]


## The body's pose (rat_meshes.gd Spine): the Lead Rat's own run, and holds of its own.
static func pose_of(name: String) -> Dictionary:
	match name:
		"walk0", "walk1", "walk2", "walk3":
			return Rats.RUN[int(name.right(1))]
		"gather", "gather_boil":
			# Low, the head down and the jaw drawn back off the fangs.
			return {"bend": [38, 6, -40, -16, -2], "fore": [[-0.12, 0.0], [-0.18, 0.0]], "hind": [[-0.22, 0.0], [-0.14, 0.0]], "jaw": 26, "lift": -0.07, "tail": [0.34, 0.26]}
		"rear", "rear_boil":
			# Up on its haunches, the forepaws clawing, the jaw open.
			return {"bend": [56, 58, 40, 10, -12], "fore": [[-0.26, 0.40], [-0.12, 0.30]], "hind": [[-0.24, 0.0], [-0.16, 0.0]], "jaw": 44, "lift": -0.08, "tail": [0.40, 0.04]}
		"lunge":
			return Rats.LUNGE[1]
		"slam":
			# Down on its forepaws, splayed, the head driven at the street.
			return {"bend": [26, -4, -28, -22, -34], "fore": [[-0.32, 0.0], [-0.20, 0.0]], "hind": [[0.20, 0.0], [0.30, 0.0]], "jaw": 6, "lift": -0.03, "tail": [-0.30, 0.22]}
		"roll":
			# Hunched into a ball, the head tucked to its chest, every foot drawn in.
			return {"bend": [72, 44, -6, -54, -82], "fore": [[0.16, 0.16], [0.20, 0.12]], "hind": [[-0.30, 0.12], [-0.24, 0.16]], "jaw": 8, "lift": 0.0, "tail": [0.60, 0.20], "ball": true}
		"flinch":
			# Struck: the head flung back and round, the feet thrown off the street.
			return {"bend": [30, 12, -6, 24, 34], "turn": [0, 8, 16, 26, 34], "fore": [[0.10, 0.14], [-0.04, 0.06]], "hind": [[-0.10, 0.0], [0.06, 0.04]], "jaw": 34, "lift": 0.04, "tail": [0.40, 0.10]}
		"fall", "half_eaten":
			# Thrown: its legs stiff and splayed, the jaw hanging.
			return {"bend": [6, 0, -2, -8, -14], "fore": [[-0.32, 0.10], [-0.12, 0.18]], "hind": [[0.36, 0.12], [0.20, 0.06]], "jaw": 44, "lift": 0.0, "tail": [0.30, 0.02]}
	return Rats.RUN[0]


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	if name.begins_with("sign_"):
		_sign(k, name)
		return k
	var pose := pose_of(name)
	var sp := Rats.Spine.new(pose, COAT)
	Rats._lead_snout(sp)
	if pose.get("ball", false):
		_centre(sp)
	var eaten := name == "half_eaten"
	var h := Knife.Hide.new(sp.at, sp.size, 0.0, 3, func(u: float, a: float) -> float: return _sag(u, a), Vector3.UP)
	if eaten:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 14, INK)
	_coat(k, h, eaten)
	_hem(k, h)
	_ruff(k, sp)
	_head(k, sp, pose)
	_crown(k, sp)
	for flank: float in [-1.0, 1.0]:
		var i := 0 if flank < 0.0 else 1
		Rats._fore(k.dark, k.pale, sp, COAT, flank, pose.fore[i], true)
		if eaten and flank > 0.0:
			_picked(k, sp, pose.hind[i])
		else:
			Rats._hind(k.dark, k.pale, sp, COAT, flank, pose.hind[i], true)
	_tail(k, sp, pose.get("tail", [0.2, 0.1]))
	_drips(k, sp, h, name.ends_with("_boil"), eaten)
	if eaten:
		k.wounds(h, BITES, 4, 0.026)
	var heart := Vector3.ZERO
	for p: Vector3 in sp.at:
		heart += p / sp.at.size()
	for place: String in PLACES:
		var s: float = PLACES[place]
		k.set_meta("anchor_" + place, Transform3D(Basis.IDENTITY, heart) if s < 0.0 else Transform3D(sp.turn_at(s), sp.hide(s, PI * 0.5, -0.01)))
	return k


## The ball's middle over its feet, as high as it is round, so that it rolls about its
## heart (wrath.gd lifts it as it turns).
static func _centre(sp: Rats.Spine) -> void:
	var mid := Vector3.ZERO
	for p: Vector3 in sp.at:
		mid += p
	mid /= sp.at.size()
	var shift := Vector3(-mid.x, 0.30 - mid.y, -mid.z)
	for i in sp.at.size():
		sp.at[i] += shift


## The hide's round: heavy, the belly sagging where the Lead Rat's is tucked, and never
## quite even.
static func _sag(u: float, a: float) -> float:
	var low := maxf(0.0, -cos(a))
	return (1.0 - 0.12 * low) * (1.0 + 0.035 * sin(a * 5.0 + u * 2.3))


## Tar runs down each flank in fat cuts, as many as on any hunter; a light lies broken along
## the ridge, as on wet tar, and one down the snout into the brows.
static func _coat(k: Knife, h: Knife.Hide, eaten: bool) -> void:
	for flank: float in [1.0, -1.0]:
		for n in RUNS.size():
			if flank < 0.0 and n == 3:
				continue
			var r: Array = RUNS[n]
			var u := float(r[0]) + (0.0 if flank > 0.0 else 0.26)
			var top := float(r[1]) * flank
			var low := float(r[2]) * flank * (1.0 if flank > 0.0 else 0.94)
			var wide := float(r[3]) * (1.0 if flank > 0.0 else 0.9)
			var run := [u + 0.14, top, u - 0.18, low]
			if eaten and not Knife.clear_of(BITES, run):
				continue
			_tear(k, h, Vector2(run[0], run[1]), Vector2(run[2], run[3]), wide)
	for g: Array in [[2.0, 0.07, 4.4, -0.04, 0.030], [4.9, -0.06, 6.8, 0.05, 0.025], [7.3, 0.10, 8.2, 0.02, 0.018]]:
		if eaten and not Knife.clear_of(BITES, [g[0], g[1], g[2], g[3]]):
			continue
		k.gouge(h, Vector2(g[0], g[1]), Vector2(g[2], g[3]), g[4], BONE, 0.02, 0.03)
	k.gouge(h, Vector2(11.7, 0.10), Vector2(10.0, 0.02), 0.016, BONE, 0.0, 0.02)


## A run of tar cut in bone over the hide from (u, a) to (u, a): a thin thread from where
## it starts, swelling as it runs to a drop `drop` wide, round at its foot (colony_cut.gd
## _drip, the Plague-bearer's weeping).
static func _tear(k: Knife, h: Knife.Hide, from: Vector2, to: Vector2, drop: float) -> void:
	var steps := 9
	var mid: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for i in steps + 1:
		var p := from.lerp(to, i / float(steps))
		p.y += 0.06 * sin(PI * i / float(steps)) * signf(to.y)
		mid.append(h.at(p.x, p.y, 0.028))
		outs.append(h.out(p.x, p.y))
	var last: Array[Vector3] = []
	for i in steps + 1:
		var u := i / float(steps)
		var along := mid[mini(i + 1, steps)] - mid[maxi(i - 1, 0)]
		var w := drop * (0.16 + 0.84 * pow(u, 1.7))
		if u > 0.70:
			w *= sqrt(maxf(0.0, 1.0 - pow((u - 0.70) / 0.30, 2.0)))
		var side := outs[i].cross(along).normalized() * w * 0.5
		var now: Array[Vector3] = [mid[i] - side, mid[i] + side]
		if i:
			k.marks.quad(last[0], now[0], now[1], last[1], BONE, mid[i] - outs[i])
		last = now


## The belly's edge torn into tongues of tar hanging off the flanks.
static func _hem(k: Knife, h: Knife.Hide) -> void:
	const HEM := [[2.6, 0.10, 0.20, 0.12], [3.5, -0.06, 0.24, 0.16], [4.4, 0.08, 0.18, 0.10], [5.3, -0.04, 0.22, 0.14], [6.1, 0.06, 0.16, 0.09]]
	for flank: float in [1.0, -1.0]:
		var list := []
		for t: Array in HEM:
			list.append([flank * (PI * 0.5 + 0.62 + float(t[1])), float(t[2]), float(t[3]) * (1.0 if flank > 0.0 else 0.85)])
		for n in list.size():
			k.rags(k.dark, h, float(HEM[n][0]) + (0.0 if flank > 0.0 else 0.2), [list[n]], INK, 0.55)


## The Lead Rat's ruff, gone soft: the spikes over the ridge still stand back, those on the
## flanks hang down, two of them dripping.
static func _ruff(k: Knife, sp: Rats.Spine) -> void:
	const JIT := [0.4, -0.7, 0.2, 0.9, -0.3, 0.6, -0.8, 0.1, -0.5]
	for i in 9:
		var a := lerpf(-0.30, PI + 0.30, i / 8.0) + float(JIT[i]) * 0.07
		var long := 0.28 * float(Rats.RUFF[i])
		var from := sp.hide(7.5, a, -0.015)
		var n := sp.out(7.5, a)
		var back := sp.turn_at(7.5).z
		var side := n.cross(back).normalized()
		var hang := absf(cos(a))
		var tip := from + back * long * 0.72 + n * long * (0.64 - 0.44 * hang) + Vector3.DOWN * long * 0.60 * hang
		var wide := 0.058
		k.dark.tri(from + side * wide, tip, from - back * wide, INK, from - n)
		k.dark.tri(from - side * wide, tip, from - back * wide, INK, from - n)
		k.dark.tri(from + side * wide, from - side * wide, tip, INK, from + n * 0.2)
		if i in [1, 7]:
			_drip(k, tip, 0.12, 0.020)


## The Lead Rat's head (rat_meshes.gd _head, its lead), in tar: the jaw bones splayed in a
## V; between them, open, no red but black, and the throat in the enemy's ink; its fangs;
## the slit eyes in that ink under heavy brows; the ears laid back.
static func _head(k: Knife, sp: Rats.Spine, pose: Dictionary) -> void:
	var f := sp.frame[9]
	var ahead := -f.z
	var gape := deg_to_rad(float(pose.get("jaw", 10)))
	var open := clampf(gape / deg_to_rad(60.0), 0.0, 1.0)
	var hinge := sp.middle(8.6) - f.y * sp.size[9].y * 0.45
	var reach := (ahead * cos(gape * 0.5) - f.y * sin(gape * 0.5)).normalized()
	var chin := hinge + reach * hinge.distance_to(sp.middle(12.0)) * 0.94
	for flank: float in [-1.0, 1.0]:
		var back := hinge + f.x * flank * 0.12
		var front := chin + f.x * flank * (0.035 + 0.075 * open)
		k.dark.tube([back - ahead * 0.05, back.lerp(front, 0.5) + f.x * flank * 0.05 * open, front], [0.066, 0.052, 0.028], INK, 6)
	if gape > 0.3:
		var bed := f.y * 0.035
		k.dark.quad(hinge + f.x * 0.13 + bed, hinge - f.x * 0.13 + bed, chin - f.x * (0.02 + 0.06 * open) + bed, chin + f.x * (0.02 + 0.06 * open) + bed, DARK, hinge - f.y)
	if gape > 0.5:
		var lip := sp.middle(11.4) - f.y * 0.03
		for flank: float in [-1.0, 1.0]:
			var out := f.x * flank * 0.088
			k.marks.tri(hinge + out, chin + out * 0.2, lip + out * 0.4, TRIM, hinge - out * 3.0)
			k.marks.tri(hinge + out, lip + out * 0.4, sp.middle(9.2) + out, TRIM, hinge - out * 3.0)
		k.marks.quad(hinge + f.x * 0.075 + f.y * 0.04, hinge - f.x * 0.075 + f.y * 0.04, chin - f.x * 0.02 + f.y * 0.04, chin + f.x * 0.02 + f.y * 0.04, TRIM, hinge - f.y)
	Rats._fangs(k.pale, sp, gape, hinge, chin)
	for flank: float in [-1.0, 1.0]:
		_eye(k, sp, flank)
		Rats._ear(k.dark, sp, COAT, flank, true, true)
		# Its one whisker each side hangs, wet.
		var from := sp.hide(10.7, PI * 0.5 - flank * 1.0, 0.004)
		var to := from + f.x * flank * 0.13 - ahead * 0.07 + Vector3.DOWN * 0.09
		k.marks.tri(from - ahead * 0.012, from + ahead * 0.012, to, BONE, from + Vector3.DOWN)
	# A drop hangs off the chin.
	_drip(k, chin - f.y * 0.02, 0.16, 0.024)


## The Lead Rat's glare (rat_meshes.gd _glare) gone over to the enemy: the same heavy brow
## with its light along the top, under it a slit in the enemy's ink, a black pupil in it.
static func _eye(k: Knife, sp: Rats.Spine, flank: float) -> void:
	var path: Array[Vector3] = []
	var widths: Array[float] = []
	var tops: Array[Vector3] = []
	for row: Array in Rats.BROW:
		var a := PI * 0.5 - flank * float(row[1])
		var thick: float = float(row[3]) * 1.15
		path.append(sp.hide(float(row[0]), a, float(row[2]) - thick * 0.45))
		widths.append(thick)
		tops.append(path[-1] + sp.out(float(row[0]), a) * (thick + 0.006))
	k.dark.tube(path, widths, INK, 6)
	var steps := 7
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	var last := tops.size() - 1
	for i in steps:
		var t := i / float(steps - 1)
		var j := mini(int(t * last), last - 1)
		var top := tops[j].lerp(tops[j + 1], t * last - j)
		var n := sp.out(lerpf(10.14, 8.92, t), PI * 0.5 - flank * lerpf(0.13, 0.69, t))
		var across := n.cross(tops[j + 1] - tops[j]).normalized()
		var w := 0.026 * sin(PI * (0.12 + 0.86 * t)) * (1.15 - 0.62 * t)
		left.append(top + across * w)
		right.append(top - across * w)
	for i in steps - 1:
		k.marks.quad(left[i], left[i + 1], right[i + 1], right[i], BONE, sp.middle(9.4))
	var mid := sp.hide(9.40, PI * 0.5 - flank * 0.76, 0.010)
	var face := sp.out(9.40, PI * 0.5 - flank * 0.76)
	var along := sp.hide(8.94, PI * 0.5 - flank * 0.96) - sp.hide(9.86, PI * 0.5 - flank * 0.56)
	along = (along - face * along.dot(face)).normalized()
	var up := face.cross(along).normalized()
	if up.dot(sp.hide(9.40, PI * 0.5) - mid) < 0.0:
		up = -up
	Rats._lens(k.marks, mid, face, along, up, 0.120, 0.016, 0.046, TRIM)
	Rats._lens(k.marks, mid + face * 0.004 - along * 0.012, face, along, up, 0.040, 0.010, 0.018, INK)


## A crown like the Lead Rat's, but black and sunk crooked into the skull to the roots of its
## points, one of them broken off; a light down the face of each that stands.
static func _crown(k: Knife, sp: Rats.Spine) -> void:
	const TALL := [0.120, 0.080, 0.135, 0.030, 0.100]
	var f := sp.turn_at(8.7)
	var c := sp.hide(8.7, PI * 0.5, -0.040)
	var up := (f.y * cos(0.34) + f.x * sin(0.34) + f.z * 0.22).normalized()
	var side := (f.x - up * f.x.dot(up)).normalized()
	var fore := side.cross(up)
	var n := 10
	var low: Array[Vector3] = []
	var high: Array[Vector3] = []
	var dirs: Array[Vector3] = []
	for i in n:
		var t := TAU * i / n
		var d := side * cos(t) * 0.112 + fore * sin(t) * 0.094
		dirs.append(d.normalized())
		low.append(c + d - up * 0.03)
		high.append(c + d + up * 0.038)
	for i in n:
		var m := (i + 1) % n
		k.dark.quad(low[i], low[m], high[m], high[i], INK, c)
		k.dark.quad(low[i], low[m], high[m], high[i], INK, c + (dirs[i] + dirs[m]) * 2.0)
	for p in 5:
		var at := 2 * p
		var l := high[(at + n - 1) % n]
		var r := high[(at + 1) % n]
		var tip := high[at] + up * float(TALL[p]) + dirs[at] * 0.018
		if p == 3:
			# Broken: a splintered stump.
			tip = high[at] + up * float(TALL[p]) - dirs[at] * 0.01 + side * 0.012
		k.dark.tri(l, r, tip, INK, c)
		k.dark.tri(l, r, tip, INK, c + dirs[at] * 2.0)
		if p != 3:
			k.sliver(high[at] + dirs[at] * 0.012, tip - up * 0.012 + dirs[at] * 0.012, 0.016, dirs[at], BONE)


## A hind leg eaten to the bone, its thigh torn off at the hip (knife.gd picked).
static func _picked(k: Knife, sp: Rats.Spine, step: Array) -> void:
	var f := sp.frame[2]
	var hip := sp.middle(2.1) + f.x * sp.size[2].x * 0.60
	var heel := Vector3(hip.x + 0.15, 0.05 + float(step[1]), hip.z + 0.06 + float(step[0]))
	var knee := Vector3(hip.x + 0.15, (hip.y + heel.y) * 0.5 + 0.04, minf(hip.z, heel.z) - 0.10)
	k.picked(hip, knee, heel, 0.12, 0.026, Vector3(0.2, 0.0, -1.0).normalized(), 4)


## Its tail black, a few thin rings of bone along it: the Lead Rat's turned over.
static func _tail(k: Knife, sp: Rats.Spine, pose: Array) -> void:
	var root := sp.at[0] + sp.frame[0].z * 0.01
	var back := sp.frame[0].z
	var flat := Vector3(back.x, 0, back.z).normalized() if Vector2(back.x, back.z).length() > 0.05 else Vector3.BACK
	var steps := 15
	var curl: float = pose[0]
	var rise: float = pose[1]
	var path: Array[Vector3] = []
	for i in steps + 1:
		var t := i / float(steps)
		var p := root + flat * 1.05 * t * (1.0 - 0.14 * t)
		p.x += sin(t * 4.4) * curl * (0.4 + t)
		p.y = maxf(0.035, lerpf(root.y, 0.03, smoothstep(0.0, 0.55, t)) + rise * sin(t * PI) * 1.4)
		path.append(p)
	k.dark.tube(path, Knife.taper(0.066, 0.014, path.size()), INK, 5)
	for i: int in [2, 5, 9]:
		var w := lerpf(0.066, 0.014, i / float(steps)) * 1.16
		k.pale.tube([path[i], path[i].lerp(path[i + 1], 0.4)], [w, w * 0.96], BONE, 5)


## Drops of tar hanging off it, a few: off the flanks' hem, the rump, the belly. A held
## drawing boils: in the second the drops have run longer.
static func _drips(k: Knife, sp: Rats.Spine, h: Knife.Hide, boil: bool, eaten: bool) -> void:
	const AT := [[3.2, 1.0, 0.16], [5.0, 1.0, 0.11], [2.6, -1.0, 0.13], [4.2, -1.0, 0.18], [6.0, -1.0, 0.10]]
	for n in AT.size():
		var d: Array = AT[n]
		if eaten and float(d[1]) > 0.0:
			continue
		var a := float(d[1]) * (PI * 0.5 + 0.95)
		var long := float(d[2]) * (1.35 if boil and n % 2 == 0 else 1.0)
		_drip(k, h.at(float(d[0]), a, -0.01), long, 0.024)
	_drip(k, sp.hide(0.6, PI * 0.5 + 1.3, 0.0), 0.10 * (1.3 if boil else 1.0), 0.022)


## A drop hanging from `at`: thin where it leaves, a fat bead at its foot; never into the street.
static func _drip(k: Knife, at: Vector3, long: float, wide: float) -> void:
	long = minf(long, maxf(0.0, at.y - 0.02))
	if long < 0.03:
		return
	var down := Vector3.DOWN
	k.dark.tube([at - down * 0.01, at + down * long * 0.45, at + down * long * 0.80, at + down * long],
		[wide, wide * 0.55, wide * 1.15, wide * 0.25], INK, 5)


# ---------------------------------------------------------------- the signs
static func _sign(k: Knife, name: String) -> void:
	var out := name.ends_with("_out")
	var bare := name.trim_suffix("_out").trim_prefix("sign_")
	var place := bare.get_slice("_", bare.get_slice_count("_") - 1)
	var kind := bare.trim_suffix("_" + place)
	match kind + "/" + place:
		"great_crow/back": _feathers(k, out)
		"wyrm/back": _ribs(k, out)
		"wyrm/head": _jaw(k, out)
		"rider/back": _scythe(k, out)
		"danse/head": _horns(k, out)
		"rat_wheel/rump":
			if not out:
				_wheel(k, false)
		"rat_wheel/core":
			if out:
				_wheel(k, true)
		"rat_king/rump": _knot(k, out)
		"great_bubo/back": _sore(k, out)
		"maw/head": _split(k, out)
		"tide/back": _crest(k, out)
		"drowned/back": _great_eye(k, out)


static func _bez(a: Vector3, b: Vector3, c: Vector3, t: float) -> Vector3:
	return a.lerp(b, t).lerp(b.lerp(c, t), t)


## The Great Crow's: flight feathers out of the shoulders, black with a bone shaft, five a
## side. At rest folded back over it like a cloak; as the power leaves it, flung wide.
static func _feathers(k: Knife, out: bool) -> void:
	const LONG := [0.50, 0.60, 0.56, 0.47, 0.36]
	for side: float in [1.0, -1.0]:
		for i in 5:
			var root := Vector3(side * (0.10 + 0.035 * i), 0.03, -0.10 + 0.07 * i)
			var dir := Vector3(side * (0.32 + 0.06 * i), 0.30 - 0.05 * i, 1.0).normalized()
			if out:
				dir = Vector3(side * (1.0 - 0.12 * i), 0.62 - 0.10 * i, -0.10 + 0.34 * i).normalized()
			var long := float(LONG[i]) * (1.0 if side > 0.0 else 0.93) * (1.12 if out else 1.0)
			var sag := Vector3(0.0, -0.12 if out else 0.03, 0.0)
			var path := [root, root + dir * long * 0.35, root + dir * long * 0.70 + sag * 0.5, root + dir * long + sag]
			k.strap(k.dark, path, [0.024, 0.062, 0.056, 0.004], 0.016, Vector3.UP, INK)
			k.sliver(root + Vector3.UP * 0.014, path[3] - dir * long * 0.08 + Vector3.UP * 0.014, 0.016, Vector3.UP, BONE)
			# Its vane ragged: one notch near the tip.
			if i % 2 == 0:
				var at: Vector3 = path[2] + Vector3.UP * 0.012
				var across := dir.cross(Vector3.UP).normalized() * side
				k.sliver(at + across * 0.01, at + across * 0.06 + dir * 0.04, 0.012, Vector3.UP, BONE)


## The Bone Wyrm's: ribs arching out of its back, bone, a cage outside the tar, one broken
## short, on a knuckled spine. As the power leaves, the cage springs open.
static func _ribs(k: Knife, out: bool) -> void:
	var spread := 1.32 if out else 1.0
	var rise := 0.12 if out else 0.0
	for i in 4:
		var z := -0.10 + 0.13 * i
		for side: float in [1.0, -1.0]:
			var w := 0.032 * (1.0 - 0.10 * i)
			var path := [Vector3(side * 0.03, 0.03, z), Vector3(side * 0.16 * spread, 0.14 + rise, z + 0.02),
				Vector3(side * 0.31 * spread, 0.09 + rise * 0.6, z + 0.05), Vector3(side * 0.40 * spread, -0.09 + rise * 0.3, z + 0.08),
				Vector3(side * 0.38 * spread, -0.24 + rise * 0.4, z + 0.10)]
			if i == 2 and side > 0.0:
				path = path.slice(0, 3)
			k.pale.tube(path, Knife.taper(w, w * 0.4, path.size()), BONE, 5)
	var spine := []
	var knobs := []
	for i in 9:
		spine.append(Vector3(0.0, 0.035 + 0.01 * (i % 2), -0.18 + 0.08 * i))
		knobs.append(0.042 if i % 2 == 0 else 0.028)
	k.pale.tube(spine, knobs, BONE, 5)


## The Bone Wyrm's jaw worn over the snout: two bone jaw bones beside it, toothed, and a
## bone cap with black sockets. As the power leaves, its lower jaw hangs open under the
## snout and the upper ones splay.
static func _jaw(k: Knife, out: bool) -> void:
	var splay := 1.4 if out else 1.0
	for side: float in [1.0, -1.0]:
		var back := Vector3(side * 0.13, 0.0, 0.06)
		var front := Vector3(side * 0.09 * splay, -0.12, -0.56)
		var path := [back, back.lerp(front, 0.5) + Vector3(side * 0.04 * splay, 0.03, 0.0), front]
		k.pale.tube(path, [0.040, 0.034, 0.016], BONE, 5)
		for t in 6:
			var at: Vector3 = _bez(path[0], path[1], path[2], 0.22 + 0.13 * t)
			var long := 0.05 + 0.025 * (t % 2) + (0.04 if t == 5 else 0.0)
			k.pale.tri(at + Vector3(0, -0.01, 0.018), at + Vector3(0, -0.01, -0.018), at + Vector3(side * -0.01, -long, -0.01), BONE, at + Vector3(side * 0.1, 0.0, 0.0))
		if out:
			var low := Vector3(side * 0.10, -0.42, -0.40)
			var hang := [back + Vector3(0, -0.06, 0), back.lerp(low, 0.5) + Vector3(side * 0.05, 0, 0), low]
			k.pale.tube(hang, [0.036, 0.030, 0.014], BONE, 5)
			for t in 5:
				var at: Vector3 = _bez(hang[0], hang[1], hang[2], 0.3 + 0.15 * t)
				k.pale.tri(at + Vector3(0, 0, 0.016), at + Vector3(0, 0, -0.016), at + Vector3(side * -0.012, 0.06, 0.02), BONE, at + Vector3(side * 0.1, 0, 0))
	k.pale.tube([Vector3(0, 0.03, 0.14), Vector3(0, 0.07, 0.0), Vector3(0, 0.05, -0.16)], [0.09, 0.11, 0.06], BONE, 8)
	for side: float in [1.0, -1.0]:
		k.marks.gem(Vector3(side * 0.07, 0.12, -0.02), Vector3(side * 0.4, 1.0, -0.3).normalized(), 0.034, INK)


## The Pale Rider's: a scythe grown out of the spine, its snath black, its blade black with
## a bone edge. As the power leaves, the blade swings out over the head to reap, its edge
## the enemy's ink.
static func _scythe(k: Knife, out: bool) -> void:
	var base := Vector3(0.02, -0.02, 0.10)
	var top := Vector3(0.10, 0.64, 0.30) if not out else Vector3(0.16, 0.50, -0.40)
	var bend := Vector3(0.05, 0.0, 0.04 if not out else -0.06)
	k.dark.tube([base, base.lerp(top, 0.5) + bend, top], [0.032, 0.026, 0.022], INK, 6)
	for t: float in [0.38, 0.72]:
		var at := _bez(base, base.lerp(top, 0.5) + bend, top, t)
		k.dark.tube([at, at + Vector3(0.09, 0.02, 0.0)], [0.018, 0.012], INK, 4)
	# The blade: from the top, curving ahead and down (at rest), or out across (reaping).
	var ctrl := top + (Vector3(-0.02, 0.10, -0.30) if not out else Vector3(-0.30, 0.10, -0.12))
	var tip := top + (Vector3(-0.04, -0.14, -0.56) if not out else Vector3(-0.62, -0.18, 0.06))
	var face := Vector3(1.0, 0.0, 0.0) if not out else Vector3(0.0, 1.0, 0.2).normalized()
	var spine: Array = []
	var edge: Array = []
	var n := 9
	for i in n + 1:
		var t := i / float(n)
		var at := _bez(top, ctrl, tip, t)
		var along := (_bez(top, ctrl, tip, minf(1.0, t + 0.05)) - _bez(top, ctrl, tip, maxf(0.0, t - 0.05))).normalized()
		var across := along.cross(face).normalized()
		if across.y > 0.0 and not out or across.z > 0.0 and out:
			across = -across
		var w := 0.10 * pow(1.0 - t, 0.65) * (0.75 + 0.25 * sin(PI * minf(1.0, t * 1.6 + 0.2)))
		spine.append(at)
		edge.append(at + across * w)
	for i in n:
		var heart: Vector3 = (spine[i] + edge[i + 1]) * 0.5
		k.dark.quad(spine[i] + face * 0.008, spine[i + 1] + face * 0.008, edge[i + 1] + face * 0.008, edge[i] + face * 0.008, INK, heart - face)
		k.dark.quad(spine[i] - face * 0.008, spine[i + 1] - face * 0.008, edge[i + 1] - face * 0.008, edge[i] - face * 0.008, INK, heart + face)
		var a: Vector3 = edge[i]
		var b: Vector3 = edge[i + 1]
		# Its edge wide enough to read on the black back at rest.
		var ia: Vector3 = a.lerp(spine[i], 0.28 if out else 0.42)
		var ib: Vector3 = b.lerp(spine[i + 1], (0.28 if out else 0.42) if i + 1 < n else 0.0)
		for s: float in [1.0, -1.0]:
			k.marks.quad(a + face * 0.011 * s, b + face * 0.011 * s, ib + face * 0.011 * s, ia + face * 0.011 * s, TRIM if out else BONE, heart - face * s)


## The Black Mother's: a ram's horns curling out of the skull, old bone ridged in black, so
## they stand off the black head. As the power leaves, they swell and come round to the front.
static func _horns(k: Knife, out: bool) -> void:
	for side: float in [1.0, -1.0]:
		var root := Vector3(side * 0.11, 0.02, 0.04)
		var grow := 1.30 if out else 1.1
		var path: Array[Vector3] = []
		var steps := 14
		var r0 := 0.15 * grow
		var c := root - (Vector3.UP * cos(-0.4) + Vector3.BACK * sin(-0.4)) * r0
		for i in steps + 1:
			var t := i / float(steps)
			var phi := lerpf(-0.4, 4.3, t)
			var r := r0 * (1.0 - 0.50 * t)
			var p := c + Vector3(side * (0.20 * t * grow), 0.0, 0.0) + (Vector3.UP * cos(phi) + Vector3.BACK * sin(phi)) * r
			if out:
				p = root + Basis(Vector3.RIGHT, -0.55) * (p - root)
			path.append(p)
		k.pale.tube(path, Knife.taper(0.070 * grow, 0.012, path.size()), BONE, 6)
		for i: int in [1, 3, 5, 7, 9, 11]:
			var w := lerpf(0.070 * grow, 0.012, i / float(steps)) * 1.12
			k.marks.tube([path[i], path[i].lerp(path[i + 1], 0.24)], [w, w * 0.96], INK, 6)


## The Rat Wheel's: a hoop of tails bound together standing on the rump, bound with black
## cord, their ends hanging. As the power leaves, it opens round the whole body to roll on
## (its core: the hoop about the body's heart, in the plane it rolls in).
static func _wheel(k: Knife, out: bool) -> void:
	var r := 0.46 if out else 0.28
	var c := Vector3.ZERO if out else Vector3(0.0, r + 0.02, 0.10)
	var steps := 22
	for j in 4:
		var path: Array[Vector3] = []
		for i in steps + 1:
			var th := TAU * i / steps + 0.3
			var twist := 3.0 * th + j * PI * 0.5
			var rad := Vector3.UP * cos(th) + Vector3.BACK * sin(th)
			path.append(c + rad * (r + 0.026 * cos(twist)) + Vector3.RIGHT * 0.026 * sin(twist))
		Rats.ringed(k.pale, path, 0.036, 0.030, true)
	for th: float in [0.3, 2.4, 4.4]:
		var rad := Vector3.UP * cos(th) + Vector3.BACK * sin(th)
		var way := Vector3.UP * -sin(th) + Vector3.BACK * cos(th)
		var at := c + rad * r
		k.dark.tube([at - way * 0.05, at, at + way * 0.05], [0.074, 0.080, 0.074], INK, 6)
	var bind := c + (Vector3.UP * cos(0.3) + Vector3.BACK * sin(0.3)) * r
	for j in 3:
		var path: Array[Vector3] = []
		for i in 6:
			var t := i / 5.0
			path.append(bind + Vector3((j - 1) * 0.05 + sin(t * 3.0 + j) * 0.03, -0.20 * t * (1.0 + 0.2 * j), 0.10 * t))
		Rats.ringed(k.pale, path, 0.020, 0.008, true)


## The Rat King's: a black knot at the root of its tail and the tails of many rats out of
## it, hanging behind like a fringe. As the power leaves, they fly out flat all round as it spins.
static func _knot(k: Knife, out: bool) -> void:
	var c := Vector3(0.0, 0.06, 0.16)
	k.dark.tube([c + Vector3(-0.08, -0.02, -0.02), c + Vector3(-0.02, 0.04, 0.0), c + Vector3(0.05, 0.02, 0.03), c + Vector3(0.10, -0.02, -0.01)], [0.06, 0.11, 0.10, 0.06], INK, 8)
	k.dark.tube([c + Vector3(-0.04, 0.0, 0.08), c + Vector3(0.02, 0.06, 0.04), c + Vector3(0.06, 0.03, -0.04)], [0.05, 0.08, 0.05], INK, 7)
	k.sliver(c + Vector3(-0.06, 0.13, -0.02), c + Vector3(0.07, 0.11, 0.06), 0.022, Vector3.UP, BONE)
	k.sliver(c + Vector3(0.09, 0.09, -0.04), c + Vector3(0.12, 0.02, 0.08), 0.018, Vector3.RIGHT, BONE)
	const LONG := [0.62, 0.50, 0.70, 0.44, 0.58, 0.66]
	for j in 6:
		var ang := (j - 2.5) * (0.38 if not out else 1.05)
		var dir := Vector3(sin(ang), 0.0, cos(ang)).normalized()
		var long := float(LONG[j]) * (1.1 if out else 1.0)
		var path: Array[Vector3] = []
		for i in 8:
			var t := i / 7.0
			var drop := -0.36 * t * t if not out else 0.04 * sin(t * PI)
			var curl := dir.cross(Vector3.UP) * sin(t * 4.0 + j) * 0.05
			path.append(c + dir * (0.08 + long * t) + Vector3(0, drop, 0) + curl)
		Rats.ringed(k.pale, path, 0.026, 0.010, true)


## The Great Bubo's: a swollen sore on the back, black and tight, cracked in bone down its
## sides; its head a black pit ringed in bone. As the power leaves, it bursts: torn lips
## peeled back off a heart in the enemy's ink.
static func _sore(k: Knife, out: bool) -> void:
	var h := 0.30
	k.dark.tube([Vector3(0, -0.04, 0.02), Vector3(0, 0.06, 0.0), Vector3(0.01, 0.16, -0.01), Vector3(0.02, 0.25, 0.0), Vector3(0.02, h, 0.01)],
		[0.13, 0.20, 0.21, 0.17, 0.08 if not out else 0.12], INK, 12)
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		var o := Vector3(cos(a), 0.0, sin(a))
		var from := Vector3(0.0, h - 0.02, 0.0) + o * 0.08
		var to := Vector3(0.0, 0.05, 0.0) + o * (0.20 + 0.01 * (i % 3))
		k.sliver(from + o * 0.012, to + o * 0.012, 0.022 if i % 2 else 0.030, o, BONE, o * 0.06)
	var top := Vector3(0.02, h + 0.005, 0.01)
	if not out:
		for i in 8:
			var a := TAU * i / 8.0
			var b := TAU * (i + 1) / 8.0
			var w := 0.020 + 0.012 * (i % 3)
			k.marks.quad(top + Vector3(cos(a), 0, sin(a)) * 0.075, top + Vector3(cos(b), 0, sin(b)) * 0.075,
				top + Vector3(cos(b), 0, sin(b)) * (0.075 - w), top + Vector3(cos(a), 0, sin(a)) * (0.075 - w), BONE, top - Vector3.UP)
		return
	k.marks.gem(top + Vector3.UP * 0.01, Vector3.UP, 0.10, TRIM)
	for i in 6:
		var a := TAU * i / 6.0 + 0.2
		var o := Vector3(cos(a), 0.0, sin(a))
		var l := top + o.rotated(Vector3.UP, 0.3) * 0.10
		var r := top + o.rotated(Vector3.UP, -0.3) * 0.10
		var tip := top + o * (0.24 + 0.04 * (i % 2)) + Vector3.DOWN * 0.08
		k.dark.tri(l, r, tip, INK, top + Vector3.DOWN)
		k.dark.tri(l, r, tip, INK, top + Vector3.UP * 0.2)
		k.sliver(l.lerp(r, 0.5) + Vector3.UP * 0.01, tip + Vector3.UP * 0.01, 0.016, Vector3.UP, BONE)


## The Maw King's: its skull split down the ridge into a second jaw, toothed in bone. At rest
## shut on its teeth; as the power leaves, thrown open on a throat in the enemy's ink.
static func _split(k: Knife, out: bool) -> void:
	var open := 0.95 if out else 0.12
	var seam: Array[Vector3] = []
	for i in 6:
		seam.append(Vector3(0.0, 0.02 + 0.03 * sin(PI * i / 5.0), 0.14 - 0.11 * i))
	if out:
		for i in 5:
			k.marks.quad(seam[i] + Vector3(0.09, 0.004, 0), seam[i + 1] + Vector3(0.07, 0.004, 0), seam[i + 1] + Vector3(-0.07, 0.004, 0), seam[i] + Vector3(-0.09, 0.004, 0), TRIM, seam[i] + Vector3.DOWN)
	for side: float in [1.0, -1.0]:
		var hinge := Basis(Vector3.BACK, side * open)
		var lip: Array[Vector3] = []
		var outer: Array[Vector3] = []
		for i in 6:
			var w := (0.04 + 0.10 * sin(PI * (i + 0.5) / 6.0)) * (1.45 if out else 1.0)
			lip.append(seam[i] + hinge * Vector3(side * 0.01, 0.0, 0.0))
			outer.append(seam[i] + hinge * Vector3(side * w, -0.02, 0.0))
		for i in 5:
			k.pale.quad(lip[i], lip[i + 1], outer[i + 1], outer[i], INK, seam[i] + Vector3.DOWN * 0.3)
			k.pale.quad(lip[i], lip[i + 1], outer[i + 1], outer[i], INK, seam[i] + hinge * Vector3.UP * 0.3)
		for i in 6:
			var long := (0.05 + 0.03 * ((i + int(side > 0.0)) % 2)) * (1.6 if out else 0.7)
			var up := hinge * Vector3(-side * 0.35, 1.0, 0.0).normalized()
			var at := lip[i]
			k.pale.tri(at + Vector3(0, 0, 0.018), at + Vector3(0, 0, -0.018), at + up * long, BONE, at - hinge * Vector3(side, 0, 0))


## The Living Tide's: a breaking wave of tar off its back, its lip foaming in bone and the
## heads of rats in the foam. As the power leaves, it rears tall and curls over the head.
static func _crest(k: Knife, out: bool) -> void:
	var prof: Array = [Vector3(0, -0.02, 0.26), Vector3(0, 0.20, 0.08), Vector3(0, 0.26, -0.10), Vector3(0, 0.15, -0.20)]
	if out:
		prof = [Vector3(0, -0.02, 0.24), Vector3(0, 0.44, 0.02), Vector3(0, 0.52, -0.26), Vector3(0, 0.30, -0.50)]
	var rows: Array = Knife.curve(prof, 3)
	var widths: Array = Knife.taper(0.30, 0.20, rows.size(), 0.06)
	var cols := 6
	var last: Array[Vector3] = []
	for i in rows.size():
		var now: Array[Vector3] = []
		for j in cols + 1:
			var x := lerpf(-1.0, 1.0, j / float(cols))
			var lip := 0.03 * sin(x * 7.0 + i * 1.3) * float(i) / rows.size()
			now.append(rows[i] + Vector3(x * float(widths[i]), lip, absf(x) * 0.06))
		if i:
			for j in cols:
				var heart: Vector3 = (rows[i] + rows[i - 1]) * 0.5
				var n: Vector3 = ((rows[i] as Vector3) - (rows[i - 1] as Vector3)).cross(Vector3.RIGHT).normalized()
				k.pale.quad(last[j], last[j + 1], now[j + 1], now[j], INK, heart + n * 0.2)
				k.pale.quad(last[j], last[j + 1], now[j + 1], now[j], INK, heart - n * 0.2)
		last = now
	var crest: Vector3 = rows[rows.size() - 4]
	var lip_end: Vector3 = rows[-1]
	for j in 5:
		var x := lerpf(-0.8, 0.8, j / 4.0) * 0.30
		var from := crest + Vector3(x, 0.02, 0.0)
		k.sliver(from, lip_end + Vector3(x * 0.9, 0.0, -0.02), 0.024 if j % 2 else 0.034, Vector3.UP, BONE, Vector3(0, 0.03, 0))
	for j in 3:
		var at := lip_end + Vector3((j - 1) * 0.17, -0.02, -0.03)
		var face := (lip_end - crest).normalized()
		k.pale.tube([at - face * 0.04, at + face * 0.03, at + face * 0.08], [0.045, 0.04, 0.012], BONE, 6)
		for s: float in [1.0, -1.0]:
			k.marks.gem(at + Vector3(s * 0.022, 0.03, 0.0), Vector3(s * 0.3, 1.0, 0.0).normalized(), 0.013, INK)


## The Drowned God's: one great eye opened in the back, lying along it, the hide crowding
## round it in bone wrinkles. At rest all but shut on a slit of bone; as the power leaves,
## wide, its iris the enemy's ink.
static func _great_eye(k: Knife, out: bool) -> void:
	var c := Vector3(0.0, 0.03, 0.06)
	var long := 0.24
	var lid := 0.11 if out else 0.045
	for side: float in [1.0, -1.0]:
		var path := []
		for i in 7:
			var t := lerpf(-1.0, 1.0, i / 6.0)
			path.append(c + Vector3(side * (lid + 0.03) * (1.0 - t * t), 0.03 * (1.0 - t * t), t * long))
		k.dark.tube(path, [0.02, 0.045, 0.06, 0.065, 0.06, 0.045, 0.02], INK, 6)
		for w in 3:
			var r := lid + 0.09 + 0.06 * w
			var from := c + Vector3(side * r * 0.4, 0.02, -long * (0.9 + 0.15 * w))
			var mid := c + Vector3(side * r, 0.02, 0.02 * w)
			var to := c + Vector3(side * r * 0.5, 0.02, long * (0.85 + 0.2 * w))
			k.sliver(from, mid, 0.020 - 0.004 * w, Vector3.UP, BONE)
			k.sliver(mid, to, 0.018 - 0.004 * w, Vector3.UP, BONE)
	Rats._lens(k.pale, c + Vector3.UP * 0.035, Vector3.UP, Vector3.BACK, Vector3.RIGHT, long * 0.92, lid, lid, BONE)
	if out:
		k.marks.gem(c + Vector3.UP * 0.05, Vector3.UP, 0.075, TRIM)
		Rats._lens(k.marks, c + Vector3.UP * 0.085, Vector3.UP, Vector3.BACK, Vector3.RIGHT, 0.06, 0.016, 0.016, INK)
