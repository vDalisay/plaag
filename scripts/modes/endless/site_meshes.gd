extends RefCounted
## What stands in the yards of a run, cut with the knife: a Landmark for each
## family, the Rat Altar, the Plague Bonfire and the Gallows, whole, hurt and
## brought down. Every drawing is planted on the street and sheared back when it
## is placed (SHEAR), so +Z is the page's foot and Y is nearly full height.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const FUR := Knife.FUR
const INK := Knife.INK
const DARK := Knife.DARK
const RED := Knife.RED
const RIM := 0.13

const POSES := {
	"brood": {}, "brood_hurt": {"hurt": true}, "brood_fallen": {},
	"carrion": {}, "carrion_hurt": {"hurt": true}, "carrion_fallen": {},
	"contagion": {}, "contagion_hurt": {"hurt": true}, "contagion_fallen": {},
	"frenzy": {}, "frenzy1": {"shut": 0.35}, "frenzy_hurt": {"hurt": true}, "frenzy_fallen": {},
	"glutton": {}, "glutton1": {"kick": true}, "glutton_hurt": {"hurt": true}, "glutton_fallen": {},
	"altar": {}, "altar_fallen": {},
	"pyre": {}, "pyre_charred": {"burnt": true}, "pyre_embers": {},
	"gallows": {}, "gallows_cut": {"cut": true}, "gallows_fallen": {},
	"hanged": {}, "dead": {}, "dead1": {"turned": true}, "crow": {}, "crow1": {"up": true},
	"stake": {}, "stake1": {"blown": true}, "stake_down": {},
	"candle0": {"f": 0}, "candle1": {"f": 1}, "candle2": {"f": 2}, "candle_out": {"f": -1},
	"fire0": {"f": 0}, "fire1": {"f": 1}, "fire2": {"f": 2}, "fire3": {"f": 3}, "fire4": {"f": 4},
	"smoke0": {"f": 0}, "smoke1": {"f": 1}, "smoke2": {"f": 2}, "smoke3": {"f": 3},
	"foot/town": {}, "foot/harbour": {}, "foot/pits": {}, "foot/countryside": {}, "foot/abbey": {},
	"veil": {}, "bed0": {"f": 0}, "bed1": {"f": 1},
}


static func cut(name: String) -> Knife:
	var k := Knife.new()
	var p: Dictionary = POSES[name]
	var hurt: bool = p.get("hurt", false)
	if name.begins_with("foot/"):
		_foot(k, name.get_slice("/", 1))
	elif name.ends_with("_fallen"):
		if name == "brood_fallen":
			_brood_down(k)
		elif name == "carrion_fallen":
			_carrion_down(k)
		elif name == "contagion_fallen":
			_contagion_down(k)
		elif name == "frenzy_fallen":
			_frenzy_down(k)
		elif name == "glutton_fallen":
			_glutton_down(k)
		elif name == "altar_fallen":
			_altar_down(k)
		else:
			_gallows_down(k)
	elif name.begins_with("brood"):
		_brood(k, hurt)
	elif name.begins_with("carrion"):
		_carrion(k, hurt)
	elif name.begins_with("contagion"):
		_contagion(k, hurt)
	elif name.begins_with("frenzy"):
		_frenzy(k, hurt, float(p.get("shut", 0.0)))
	elif name.begins_with("glutton"):
		_glutton(k, hurt, 1.0 if p.get("kick", false) else 0.0)
	elif name == "altar":
		_altar(k)
	elif name == "pyre" or name == "pyre_charred":
		_pyre(k, p.get("burnt", false))
	elif name == "pyre_embers":
		_embers(k)
	elif name.begins_with("gallows"):
		_gallows(k, p.get("cut", false))
	elif name == "hanged":
		_hanged(k)
	elif name.begins_with("dead"):
		_dead(k, p.get("turned", false))
	elif name.begins_with("crow"):
		_crow(k, Vector3.ZERO, 1.0, p.get("up", false), 1.0)
	elif name == "stake_down":
		_stake_down(k)
	elif name.begins_with("stake"):
		_stake(k, p.get("blown", false))
	elif name.begins_with("candle"):
		_candle(k, int(p.f))
	elif name.begins_with("fire"):
		_fire(k, int(p.f))
	elif name.begins_with("smoke"):
		_smoke(k, int(p.f))
	elif name == "veil":
		_veil(k)
	elif name.begins_with("bed"):
		_bed(k, int(p.f))
	return k


## The bed a prize was pulled out of: cuts on the ground all round it.
static func _bed(k: Knife, f: int) -> void:
	for i in 15:
		var a := TAU * (i + 0.5 * f) / 15.0 + 0.16 * sin(i * 3.3)
		var near := 1.05 + 0.12 * sin(i * 2.1 + f)
		var far := near + 0.42 + 0.40 * absf(sin(i * 1.7 + f * 1.4))
		var d := Vector3(sin(a), 0, cos(a))
		k.strap(k.dark, [d * near + Vector3.UP * 0.07, d * lerpf(near, far, 0.35) + Vector3.UP * 0.07, d * far + Vector3.UP * 0.06], [0.04, 0.12, 0.0], 0.05, Vector3.UP, INK)


# ------------------------------------------------------------------- small things
static func _radii(n: int, r: float) -> Array:
	var widths := []
	widths.resize(n)
	widths.fill(r)
	return widths


## A small part of the local street at the foot of every familiar activity.
## Keep the front clear for the prize and the centre clear for its family.
static func _foot(k: Knife, area: String) -> void:
	for side: float in [-1, 1]:
		var foot := Vector3(side * 2.45, 0, -0.5)
		match area:
			"town":
				# Broken barrel staves, one remaining hoop.
				for i in 6:
					var v := Vector3(sin(i*TAU/6), 0, cos(i*TAU/6))
					var h := 0.62 + 0.37 * sin(1.2*i + side)
					var top := foot + v*0.49 + Vector3.UP*h
					_timber(k, foot + v*0.36, top, 0.16, 0.19)
					k.sliver(top - v*0.13, top + v*0.15, 0.10, Vector3.UP)
				var hoop := []
				for i in 9:
					hoop.append(foot + Vector3(cos(i*PI/4)*0.58, 0.4+i*0.01, sin(i*PI/4)*0.58))
				k.pale.tube(hoop, _radii(hoop.size(), 0.061), LINEN, 5)
			"harbour":
				# Tarred mooring posts wound in three turns of salt-white hawser.
				var top := foot + Vector3(0.13*side, 1.49, 0.15)
				_timber(k, foot, top, 0.29, 0.05, 7)
				k.sliver(top + Vector3.LEFT*0.2, top + Vector3.RIGHT*0.2, 0.13, Vector3.UP)
				var coils := []
				for i in 26:
					var a := i*TAU/8
					coils.append(foot.lerp(top,0.44+i*0.012) + Vector3(cos(a),0,sin(a))*0.31)
				coils.append(foot + Vector3(side*0.58,0.1,0.9))
				coils.append(foot + Vector3(side*0.1,0.08,1.3))
				k.pale.tube(coils, _radii(coils.size(), 0.071), BONE, 5)
			"pits":
				# A broken grave marker behind a half-buried skull.
				var tilt := Basis(Vector3.BACK, -side*0.28)
				var centre := foot + Vector3.UP * 0.68
				k.dark.box(centre, Vector3(0.27,1.6,0.27), tilt, INK)
				k.dark.box(centre + tilt*Vector3.UP*0.36,Vector3(1.06,0.19,0.28),tilt,INK)
				k.sliver(centre + tilt*Vector3(-0.49,0.46,0.15),centre + tilt*Vector3(0.51,0.39,0.15),0.065,Vector3.BACK)
				_skull(k,foot+Vector3(0,0.35,0.47),Vector3(-side*0.35,0.37,0.9),0.68)
			"countryside":
				# A tied sheaf with its ears fanning out.
				var waist := foot + Vector3(0,0.61,0)
				for i in 7:
					var x := i / 6.0 - 0.5
					var end := foot + Vector3(x*1.35,1.64-absf(x)*0.53,0.2*sin(i*1.7))
					k.dark.tube([foot + Vector3(x*0.7,0,0), waist + Vector3.RIGHT*x*0.17, end],[0.12,0.052,0.05], INK, 4)
					k.pale.tube([waist.lerp(end,0.7),end,end+(end-waist)*0.17],[0.052,0.15,0.006], LINEN, 5)
				k.marks.box(waist,Vector3(0.43,0.19,0.26),Basis(Vector3.BACK,side*0.12),RED)
			"abbey":
				# Paired lancets, with the narrow bone reveal on the inner edge.
				for i in 2:
					var base := foot + Vector3(side*(i-0.5)*0.62,0,0)
					var h := 1.62 - i * 0.38
					k.dark.tube([base,base + Vector3.UP*h,base + Vector3.UP*(h+0.6)],[0.36,0.32,0.015], INK, 4)
					var apex := base + Vector3(0,h+0.15,0.21)
					for hand: float in [-1,1]:
						var low := base + Vector3(hand*0.13,0.12,0.24)
						k.pale.tube([low, low+Vector3.UP*(h-0.34), apex],[0.043,0.061,0.02], BONE, 4)


## Cobbles heaved up round a thing that was never part of the street.
static func _cobbles(k: Knife, rx: float, rz: float, n: int, from_a := -2.0, to_a := 2.0) -> void:
	for i in n:
		var a := lerpf(from_a, to_a, (i + 0.5 + 0.3 * sin(i * 5.1)) / n)
		var r := 1.0 + 0.10 * sin(i * 3.7)
		var at := Vector3(sin(a) * rx * r, 0.10 + 0.06 * sin(i * 2.9), cos(a) * rz * r)
		var turn := Basis(Vector3.UP, a + 0.5 * sin(i * 2.3)) * Basis(Vector3.RIGHT, -0.40 - 0.3 * sin(i * 4.1))
		k.dark.box(at, Vector3(0.66 + 0.22 * sin(i * 1.9), 0.34, 0.50 + 0.12 * sin(i * 7.7)), turn, INK)
		if i % 3 != 1:
			var up := turn * Vector3.UP
			k.sliver(at + up * 0.18 + turn * Vector3(-0.22, 0, 0.05), at + up * 0.18 + turn * Vector3(0.18, 0, -0.06), 0.05 + 0.02 * sin(i * 3.1), up)


## A beam, squared, its end hacked to a point.
static func _timber(k: Knife, a: Vector3, b: Vector3, w: float, point := 0.25, sides := 5) -> void:
	k.dark.tube([a, a.lerp(b, 0.5) + Vector3(0.04, 0, 0.05) * w, a.lerp(b, 1.0 - point), b], [w, w * 0.94, w * 0.9, w * (0.35 if point > 0.02 else 0.9)], INK, sides)


## A human skull with its jaw: `out` is where it looks.
static func _skull(k: Knife, at: Vector3, out: Vector3, size: float, jaw := true) -> void:
	out = out.normalized()
	var side := out.cross(Vector3.UP).normalized()
	var up := side.cross(out).normalized()
	var h := Knife.Hide.new([at - up * size * 0.62 + out * size * 0.30, at - up * size * 0.30 + out * size * 0.18, at + up * size * 0.12, at + up * size * 0.62 - out * size * 0.05, at + up * size * 0.92 - out * size * 0.14],
		[Vector2(0.34, 0.26) * size, Vector2(0.52, 0.48) * size, Vector2(0.80, 0.78) * size, Vector2(0.70, 0.72) * size, Vector2(0.16, 0.16) * size], 0.0, 2, Callable(), out)
	k.skin(k.pale, h, 10, BONE)
	for s: float in [-1.0, 1.0]:
		var e := at + out * size * 0.74 + side * s * size * 0.34 + up * size * 0.08
		k.marks.gem(e + out * size * 0.04, (out + up * 0.25).normalized(), size * (0.27 if s > 0.0 else 0.23), INK)
	k.sliver(at + out * size * 0.82 - up * size * 0.02, at + out * size * 0.72 - up * size * 0.40, size * 0.10, out, INK)
	if jaw:
		for t in 4:
			var x := (t - 1.5) * size * 0.17
			k.sliver(at + out * size * 0.66 + side * x - up * size * 0.42, at + out * size * 0.62 + side * x - up * size * 0.74, size * 0.045, out, INK)


## A whole rat, black, from its rump to its nose along `path`; the tail is its own.
static func _rat(k: Knife, at: Vector3, ahead: Vector3, up: Vector3, size: float, tail_to := Vector3.ZERO) -> void:
	ahead = ahead.normalized()
	var pts := [at - ahead * size * 0.95, at - ahead * size * 0.55 + up * size * 0.16, at + up * size * 0.20, at + ahead * size * 0.45 + up * size * 0.14, at + ahead * size * 0.80 + up * size * 0.06, at + ahead * size * 1.20]
	k.dark.tube(pts, [size * 0.12, size * 0.36, size * 0.38, size * 0.26, size * 0.21, size * 0.04], INK, 7)
	var side := ahead.cross(up).normalized()
	for s: float in [-1.0, 1.0]:
		k.dark.gem(at + ahead * size * 0.60 + up * size * 0.30 + side * s * size * 0.20, (up + side * s * 0.4).normalized(), size * 0.15, INK)
		k.dark.tube([at + ahead * size * 0.3 + side * s * size * 0.2, at + ahead * size * 0.45 + side * s * size * 0.36 - up * size * 0.15], [size * 0.09, size * 0.04], INK, 4)
		k.dark.tube([at - ahead * size * 0.5 + side * s * size * 0.25, at - ahead * size * 0.5 + side * s * size * 0.45 - up * size * 0.15], [size * 0.12, size * 0.05], INK, 4)
	k.marks.gem(at + ahead * size * 0.88 + up * size * 0.20 + side * size * 0.10, (up + side * 0.3).normalized(), size * 0.085, RED)
	k.marks.gem(at + ahead * size * 0.88 + up * size * 0.20 - side * size * 0.10, (up - side * 0.3).normalized(), size * 0.07, RED)
	k.sliver(at - ahead * size * 0.6 + up * size * 0.52, at + ahead * size * 0.2 + up * size * 0.56, size * 0.07, up)
	var t := tail_to if tail_to != Vector3.ZERO else at - ahead * size * 2.2 + side * size * 0.5
	k.whip(k.pale, [at - ahead * size * 0.9, at.lerp(t, 0.5) - ahead * size * 0.5 + up * size * 0.2, t], size * 0.10, size * 0.03, LINEN, 5)


## A pup: bare, blind and bone.
static func _pup(k: Knife, at: Vector3, ahead: Vector3, up: Vector3, size: float) -> void:
	ahead = ahead.normalized()
	var side := ahead.cross(up).normalized()
	k.pale.tube([at - ahead * size * 0.8, at - ahead * size * 0.4 + up * size * 0.25, at + up * size * 0.28, at + ahead * size * 0.5 + up * size * 0.16, at + ahead * size * 0.95], [size * 0.20, size * 0.46, size * 0.44, size * 0.36, size * 0.10], BONE, 7)
	k.sliver(at - ahead * size * 0.35 + up * size * 0.70 - side * size * 0.1, at - ahead * size * 0.2 + up * size * 0.62 + side * size * 0.40, size * 0.07, up, INK)
	k.sliver(at + ahead * size * 0.02 + up * size * 0.72 - side * size * 0.05, at + ahead * size * 0.12 + up * size * 0.62 + side * size * 0.38, size * 0.06, up, INK)
	k.sliver(at + ahead * size * 0.42 + up * size * 0.50 + side * size * 0.08, at + ahead * size * 0.62 + up * size * 0.46 + side * size * 0.28, size * 0.07, up, INK)
	k.whip(k.pale, [at - ahead * size * 0.7, at - ahead * size * 1.3 + up * size * 0.2 + side * size * 0.2, at - ahead * size * 1.6 + side * size * 0.7], size * 0.10, size * 0.04, BONE, 4)


## Two legs out of something that has the rest of him.
static func _legs(k: Knife, hip: Vector3, out: Vector3, kick: float, size: float) -> void:
	var side := out.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		var bend := (kick if s > 0.0 else 1.0 - kick)
		var foot := hip + out * size * (1.30 - 0.25 * bend) + side * s * size * 0.42 + Vector3.UP * size * (0.75 * bend - 0.25)
		var knee := Knife.joint(hip + side * s * size * 0.2, foot, size * 0.75, size * 0.75, Vector3.UP)
		k.pale.tube([hip + side * s * size * 0.2, knee, knee.lerp(foot, 0.55), foot], [size * 0.24, size * 0.20, size * 0.19, size * 0.11], LINEN, 7)
		k.dark.tube([foot - out * size * 0.06, foot + out * size * 0.06 + Vector3.UP * size * 0.15, foot + Vector3.UP * size * 0.45 + out * size * 0.08], [size * 0.16, size * 0.15, size * 0.05], INK, 6)
		k.sliver(knee + Vector3.UP * size * 0.17 - out * size * 0.1, knee.lerp(foot, 0.6) + Vector3.UP * size * 0.17, size * 0.05, (Vector3.UP + Vector3.BACK).normalized(), INK)


static func _crow(k: Knife, at: Vector3, size: float, up: bool, way: float) -> void:
	k.dark.tube([at + Vector3(-0.55 * way, 0.05, 0) * size, at + Vector3(-0.25 * way, 0.22, 0) * size, at + Vector3(0.05 * way, 0.42, 0) * size, at + Vector3(0.16 * way, 0.60, 0) * size, at + Vector3(0.26 * way, 0.66, 0) * size, at + Vector3(0.52 * way, 0.56, 0.02) * size],
		[0.05 * size, 0.18 * size, 0.23 * size, 0.15 * size, 0.14 * size, 0.02 * size], INK, 6)
	if up:
		for s: float in [-1.0, 1.0]:
			k.strap(k.dark, [at + Vector3(0, 0.45, 0) * size, at + Vector3(-0.30 * way + s * 0.28, 0.95, s * 0.15) * size, at + Vector3(-0.55 * way + s * 0.55, 1.20, s * 0.2) * size], [0.16 * size, 0.22 * size, 0.04 * size], 0.07 * size, Vector3(0, 0.3, 1), INK)
	k.sliver(at + Vector3(-0.38 * way, 0.30, 0.16) * size, at + Vector3(0.02 * way, 0.50, 0.24) * size, 0.045 * size, Vector3(0, 0.6, 0.8))
	k.marks.gem(at + Vector3(0.24 * way, 0.72, 0.12) * size, Vector3(0, 0.6, 0.8), 0.05 * size, RED)


# ---------------------------------------------------------------------- Landmarks
## Brood: a cradle no woman in the town ever rocked.
static func _brood(k: Knife, hurt: bool) -> void:
	var yaw := Basis(Vector3.UP, -0.62)
	var xf := Transform3D(yaw, Vector3.ZERO)
	var near := Transform3D(yaw * Basis(Vector3.RIGHT, 0.10), yaw * Vector3(0, 0, 1.30))
	var far := Transform3D(yaw * Basis(Vector3.RIGHT, -0.10), yaw * Vector3(0, 0, -1.30))
	var side := [Vector2(-2.25, 1.35), Vector2(-2.75, 3.3), Vector2(-2.55, 4.8), Vector2(-1.7, 5.6), Vector2(-0.80, 5.1), Vector2(-0.40, 4.1), Vector2(-0.65, 3.25), Vector2(0.3, 2.75), Vector2(1.6, 2.75), Vector2(2.85, 3.35), Vector2(2.35, 1.35)]
	k.plate(k.dark, side, near, 0.22, INK)
	side[7] = Vector2(0.3, 3.0)
	side[8] = Vector2(1.6, 3.0)
	k.plate(k.dark, side, far, 0.22, INK)
	# The hood's roof, and the two ends.
	var arch := [Vector2(-2.75, 3.3), Vector2(-2.55, 4.8), Vector2(-1.7, 5.6), Vector2(-0.80, 5.1), Vector2(-0.40, 4.1)]
	for i in 4:
		var a: Vector2 = arch[i]
		var b: Vector2 = arch[i + 1]
		var p := [near * Vector3(a.x, a.y, 0), near * Vector3(b.x, b.y, 0), far * Vector3(b.x, b.y, 0), far * Vector3(a.x, a.y, 0)]
		k.dark.quad(p[0], p[1], p[2], p[3], INK, xf * Vector3(-1.5, 3.0, 0))
		if i < 3:
			var n: Vector3 = (p[0] + p[1] + p[2] + p[3]) * 0.25
			k.sliver(p[0].lerp(p[3], 0.10).lerp(p[1].lerp(p[2], 0.10), 0.5), p[0].lerp(p[3], 0.75 - 0.15 * i).lerp(p[1].lerp(p[2], 0.75), 0.5), 0.09, (n - xf * Vector3(-1.5, 3.2, 0)).normalized())
	k.dark.quad(near * Vector3(-2.25, 1.35, 0), near * Vector3(-2.75, 3.3, 0), far * Vector3(-2.75, 3.3, 0), far * Vector3(-2.25, 1.35, 0), INK, xf * Vector3(0, 2, 0))
	k.dark.box(xf * Vector3(2.62, 2.35, 0), Vector3(0.24, 2.0, 2.8), yaw * Basis(Vector3.BACK, -0.20), INK)
	k.sliver(xf * Vector3(2.76, 1.7, 1.0), xf * Vector3(2.95, 3.1, 1.05), 0.08, yaw * Vector3(1, 0.1, 0))
	k.sliver(xf * Vector3(2.76, 1.7, 0.2), xf * Vector3(2.92, 2.8, 0.1), 0.10, yaw * Vector3(1, 0.1, 0))
	k.sliver(xf * Vector3(2.76, 1.8, -0.7), xf * Vector3(2.92, 2.9, -0.8), 0.06, yaw * Vector3(1, 0.1, 0))
	# Rockers are all that touches the street.
	for x: float in [-1.65, 1.75]:
		var bow := []
		for i in 9:
			var a := lerpf(-1.10, 1.10, i / 8.0)
			bow.append(Vector2(sin(a) * 2.75, 2.35 - cos(a) * 2.33))
		for i in 9:
			var a := lerpf(1.02, -1.02, i / 8.0)
			bow.append(Vector2(sin(a) * 2.5, 2.75 - cos(a) * 2.28))
		k.plate(k.dark, bow, Transform3D(Basis(yaw * Vector3(0, 0, 1), Vector3.UP, yaw * Vector3(-1, 0, 0)), xf * Vector3(x, 0, 0)), 0.34, INK)
		k.sliver(xf * Vector3(x + 0.20, 1.05, 2.05), xf * Vector3(x + 0.20, 0.42, 0.9), 0.09, yaw * Vector3(1, 0.2, 0))
		k.dark.box(xf * Vector3(x, 1.0, 0), Vector3(0.3, 1.0, 1.9), yaw, INK)
	k.dark.box(xf * Vector3(0.05, 1.4, 0), Vector3(4.5, 0.2, 2.5), yaw, INK)
	# What is laid in it.
	var heap := Knife.Hide.new([xf * Vector3(-2.0, 1.9, 0), xf * Vector3(-0.8, 2.4, 0), xf * Vector3(0.9, 2.5, 0.1), xf * Vector3(2.4, 2.3, 0)], [Vector2(0.9, 0.9), Vector2(1.25, 0.8), Vector2(1.25, 0.75), Vector2(0.8, 0.5)], 0.0, 2)
	k.skin(k.dark, heap, 10, INK)
	var pups := [[0.1, 3.40, 0.40, 0.6, 0.90], [1.05, 3.25, -0.40, 2.4, 0.82], [1.35, 3.30, 0.75, -0.5, 0.86], [2.15, 3.15, 0.05, 1.3, 0.72]]
	for q: Array in pups:
		_pup(k, xf * Vector3(q[0], q[1], q[2]), yaw * Vector3(cos(q[3]), 0.12, sin(q[3])), Vector3.UP, q[4])
	_pup(k, near * Vector3(0.85, 2.45, 0.35), yaw * Vector3(0.15, -1, 0.25), (yaw * Vector3(0, 0.2, 1)).normalized(), 0.62)
	_pup(k, xf * Vector3(1.9, 0.35, 3.0), yaw * Vector3(0.9, 0, 0.6), Vector3.UP, 0.55)
	_pup(k, xf * Vector3(-0.5, 0.35, 2.75), yaw * Vector3(-0.8, 0, 0.5), Vector3.UP, 0.50)
	# She is in the hood, and only her eyes, teeth and whiskers are out of the dark.
	var face := (yaw * Vector3(0.75, 0.35, 0.65)).normalized()
	var brow := near * Vector3(-0.40, 4.1, 0)
	var mid := brow.lerp(far * Vector3(-0.40, 4.1, 0), 0.50) + yaw * Vector3(0.18, -0.52, 0)
	var wide := yaw * Vector3(0.65, 0, -0.75)
	for s: float in [-1.0, 1.0]:
		k.sliver(mid + wide * s * 0.10 + Vector3.DOWN * 0.18, mid + wide * s * 1.05 + Vector3.UP * (0.42 + 0.1 * s), 0.30, face, RED)
		k.sliver(mid + wide * s * 0.30 + Vector3.DOWN * 0.02 + face * 0.06, mid + wide * s * 0.60 + Vector3.UP * 0.12 + face * 0.06, 0.06, face)
	for s: float in [-0.17, 0.17]:
		var out := wide * s
		k.sliver(mid + out + Vector3(0, -0.40, 0) + face * 0.3, mid + out * 0.8 + Vector3(0, -1.15, 0) + face * 0.35, 0.15, face)
		for i in 2:
			k.sliver(mid + out * 2.0 + Vector3(0, -0.30 - 0.18 * i, 0) + face * 0.3, mid + out * 6.5 + Vector3(0, -0.10 - 0.50 * i, 0) + face * 0.3, 0.045, face)
	# Boards, and the heart every cradle has.
	var lay := near.basis.z
	for c: Array in [[-1.95, 1.5, -2.35, 3.2, 0.11], [-1.15, 1.5, -1.25, 2.7, 0.08], [-0.2, 1.5, -0.30, 2.6, 0.11], [1.75, 1.5, 1.95, 2.7, 0.09], [2.2, 1.6, 2.5, 3.0, 0.07], [-2.45, 3.9, -2.2, 4.8, 0.08], [-1.15, 5.05, -0.75, 4.2, 0.10]]:
		k.sliver(near * Vector3(c[0], c[1], 0.13), near * Vector3(c[2], c[3], 0.13), c[4], lay)
	k.sliver(near * Vector3(-2.02, 4.55, 0.14), near * Vector3(-1.58, 3.30, 0.14), 0.24, lay)
	k.sliver(near * Vector3(-1.12, 4.50, 0.14), near * Vector3(-1.56, 3.28, 0.14), 0.22, lay)
	k.whip(k.pale, [xf * Vector3(-2.6, 2.3, -0.2), xf * Vector3(-3.5, 2.1, 0.5), xf * Vector3(-3.4, 0.7, 1.5), xf * Vector3(-2.6, 0.2, 2.6), xf * Vector3(-1.5, 0.35, 3.2), xf * Vector3(-0.9, 0.8, 3.3)], 0.30, 0.06, LINEN, 6)
	if hurt:
		k.sliver(near * Vector3(0.9, 2.75, 0.14), near * Vector3(0.4, 1.4, 0.14), 0.18, lay)
		k.sliver(near * Vector3(0.65, 2.1, 0.14), near * Vector3(1.4, 1.7, 0.14), 0.11, lay)
		k.sliver(near * Vector3(-2.3, 5.2, 0.14), near * Vector3(-1.0, 2.9, 0.14), 0.18, lay, RED)
		k.sliver(near * Vector3(-1.7, 4.2, 0.15), near * Vector3(-0.7, 4.5, 0.15), 0.12, lay, RED)
		_pup(k, xf * Vector3(3.3, 0.4, 1.6), yaw * Vector3(0.6, 0, 0.9), Vector3.UP, 0.55)


static func _brood_down(k: Knife) -> void:
	# Overturned: the bottom, two rockers in the air, and they have all run.
	var yaw := Basis(Vector3.UP, 0.30)
	var xf := Transform3D(yaw, Vector3.ZERO)
	var hull := Knife.Hide.new([xf * Vector3(-2.5, 0.5, 0), xf * Vector3(-1.4, 1.0, 0.1), xf * Vector3(0.6, 1.05, 0), xf * Vector3(1.9, 0.7, 0), xf * Vector3(2.5, 0.2, 0.2)], [Vector2(0.5, 1.2), Vector2(1.0, 1.35), Vector2(1.0, 1.3), Vector2(0.7, 1.1), Vector2(0.1, 0.5)], 0.0, 2, Callable(), Vector3.UP)
	k.skin(k.dark, hull, 9, INK)
	for q: Array in [[-1.5, 0.10, 1.0], [1.3, -0.35, 0.72]]:
		var bow := []
		for i in 8:
			var a := lerpf(-1.0, 1.0 if q[2] > 0.9 else 0.35, i / 7.0)
			bow.append(Vector2(sin(a) * 2.0, 1.0 + cos(a) * 1.5))
		for i in 8:
			var a := lerpf(0.9 if q[2] > 0.9 else 0.30, -0.9, i / 7.0)
			bow.append(Vector2(sin(a) * 1.85, 0.75 + cos(a) * 1.3))
		k.plate(k.dark, bow, Transform3D(Basis(yaw * Vector3(0.25, 0, 1), Vector3.UP, yaw * Vector3(-1, 0, 0.25)) * Basis(Vector3.BACK, q[1]), xf * Vector3(q[0], 0.1, 0)), 0.30, INK)
		k.sliver(xf * Vector3(q[0] + 0.2, 2.3, 0.8), xf * Vector3(q[0] + 0.2, 2.1, -0.5), 0.07, yaw * Vector3(0.6, 1, 0.2))
	var hood := [Vector2(-1.0, 0.0), Vector2(-1.2, 1.2), Vector2(-0.5, 2.1), Vector2(0.3, 1.9), Vector2(0.15, 1.1), Vector2(0.9, 0.8), Vector2(0.8, 0.0)]
	k.plate(k.dark, hood, Transform3D(Basis(Vector3.RIGHT, -1.0) * Basis(Vector3.BACK, 0.35), Vector3(-2.9, 0.15, 1.5)), 0.2, INK)
	k.sliver(Vector3(-3.2, 0.5, 1.6), Vector3(-2.9, 1.2, 0.7), 0.10, Vector3(0, 1, 0.5))
	for c: Array in [[-1.9, 0.9, -0.9], [-0.4, 1.1, 0.5], [0.4, 1.0, 1.6]]:
		k.sliver(xf * Vector3(c[0], 1.5, 1.05), xf * Vector3(c[2], 1.15, 1.22), 0.09 * c[1], yaw * Vector3(0, 0.5, 1))
	_pup(k, Vector3(0.6, 0.28, 2.1), Vector3(0.8, 0, 0.5), Vector3.UP, 0.48)
	_pup(k, Vector3(2.6, 0.28, 1.4), Vector3(1, 0, 0.1), Vector3.UP, 0.42)
	k.whip(k.pale, [Vector3(2.0, 0.2, 0.4), Vector3(3.1, 0.2, 0.9), Vector3(2.9, 0.15, 1.9), Vector3(1.9, 0.12, 2.5)], 0.2, 0.05, LINEN, 6)
	_cobbles(k, 2.9, 2.2, 8)


## Carrion: the ribs of something larger than the parish, shut over an open grave.
static func _carrion(k: Knife, hurt: bool) -> void:
	var mound := Knife.Hide.new([Vector3(0, -0.1, -0.1), Vector3(0, 0.55, -0.1), Vector3(0.1, 1.15, -0.2), Vector3(0.1, 1.5, -0.3)], [Vector2(3.0, 2.1), Vector2(2.5, 1.7), Vector2(1.6, 1.0), Vector2(0.4, 0.3)], 0.0, 2,
		func(u: float, a: float) -> float: return 1.0 + 0.07 * cos(a * 5.0 + u) + 0.05 * cos(a * 9.0 + 2.0))
	k.skin(k.dark, mound, 18, INK)
	for c: Array in [[0.2, 0.5, 1.5, 0.45, 0.10], [0.3, -0.9, 1.4, -0.75, 0.12], [0.1, 1.5, 1.0, 1.35, 0.09], [0.15, -1.7, 1.1, -1.5, 0.10], [0.2, -0.2, 0.8, -0.15, 0.08]]:
		k.gouge(mound, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# Ribs: the far row stands behind the coffin, the near row bars it.
	var far := [[-2.5, 4.3, 0.5], [-1.5, 5.6, 0.4], [-0.4, 6.1, 0.25], [0.8, 5.9, -0.1], [1.8, 5.0, -0.4], [2.6, 3.7, -0.6]]
	for i in 6:
		var r: Array = far[i]
		var tip := Vector3(r[0] * 0.82 + r[2] * 1.2, r[1], 0.75)
		k.whip(k.pale, [Vector3(r[0] * 1.0, 0.1, -1.1), Vector3(r[0] * 1.22, r[1] * 0.45, -1.55), Vector3(r[0] * 1.10, r[1] * 0.86, -1.1), tip], 0.27, 0.05, BONE, 6)
		k.sliver(Vector3(r[0] * 1.2 - 0.10, r[1] * 0.35, -1.22), Vector3(r[0] * 1.14 - 0.1, r[1] * 0.78, -0.95), 0.06, Vector3(0, 0.2, 1), INK)
	var near := [[-2.9, 2.6, 0.5], [-1.9, 3.3, 0.3], [1.5, 3.0, -0.2], [2.55, 2.3, -0.5]]
	for i in 4:
		var r: Array = near[i]
		if hurt and i == 1:
			k.whip(k.pale, [Vector3(r[0], 0.1, 1.2), Vector3(r[0] * 1.1, 0.9, 1.75), Vector3(r[0] * 1.08, 1.3, 1.85)], 0.25, 0.16, BONE, 6)
			k.whip(k.pale, [Vector3(-0.9, 0.35, 2.5), Vector3(-1.8, 0.45, 2.8), Vector3(-2.6, 0.25, 2.5)], 0.22, 0.05, BONE, 6)
			continue
		k.whip(k.pale, [Vector3(r[0], 0.1, 1.2), Vector3(r[0] * 1.15, r[1] * 0.5, 1.9), Vector3(r[0] * 1.02, r[1] * 0.9, 1.6), Vector3(r[0] * 0.75 + r[2], r[1] * 1.08, 0.9)], 0.25, 0.05, BONE, 6)
		k.sliver(Vector3(r[0] * 1.13, r[1] * 0.4, 2.1), Vector3(r[0] * 1.05, r[1] * 0.85, 1.8), 0.055, Vector3(0, 0.2, 1), INK)
	# The coffin, up on its foot, and who will not lie in it.
	var box := [Vector2(-0.75, 0.0), Vector2(-1.15, 2.1), Vector2(-0.65, 3.2), Vector2(0.65, 3.3), Vector2(1.15, 2.2), Vector2(0.8, 0.0)]
	var at := Transform3D(Basis(Vector3.BACK, 0.10) * Basis(Vector3.RIGHT, -0.16), Vector3(0.05, 1.0, -0.1))
	k.plate(k.dark, box, at, 0.6, INK)
	for c: Array in [[-0.95, 0.4, -1.0, 2.0, 0.08], [0.92, 0.5, 1.0, 2.1, 0.06], [-0.95, 2.3, -0.5, 3.05, 0.07]]:
		k.sliver(at * Vector3(c[0] * 0.92, c[1], 0.32), at * Vector3(c[2] * 0.92, c[3], 0.32), c[4], Vector3.BACK)
	var lid := [Vector2(-0.6, 0.0), Vector2(-0.95, 1.7), Vector2(-0.5, 2.7), Vector2(0.5, 2.75), Vector2(0.9, 1.75), Vector2(0.6, 0.0)]
	k.plate(k.dark, lid, Transform3D(Basis(Vector3.RIGHT, -0.75) * Basis(Vector3.BACK, -0.55), Vector3(1.5, 0.2, 1.8)), 0.2, INK)
	k.sliver(Vector3(1.7, 0.8, 1.75), Vector3(2.5, 1.7, 0.7), 0.07, Vector3(0, 0.8, 1))
	k.sliver(Vector3(1.75, 1.55, 1.1), Vector3(2.45, 1.1, 1.2), 0.07, Vector3(0, 0.8, 1))
	_skull(k, at * Vector3(-0.08, 2.55, 0.55), Vector3(0.1, 0.10, 1), 0.66)
	k.pale.tube([at * Vector3(0, 2.1, 0.35), at * Vector3(0.05, 1.5, 0.5), at * Vector3(0, 0.6, 0.45)], [0.30, 0.46, 0.28], LINEN, 8)
	for i in 4:
		k.sliver(at * Vector3(-0.42, 1.95 - 0.36 * i, 0.82), at * Vector3(0.40, 1.80 - 0.36 * i, 0.82), 0.05, Vector3.BACK, INK)
	for s: float in [-1.0, 1.0]:
		var hand := at * Vector3(s * 1.28 + 0.1, 1.75 + 0.4 * s, 0.95)
		k.pale.tube([at * Vector3(s * 0.4, 1.95, 0.45), at * Vector3(s * 1.05, 1.5 + 0.1 * s, 0.6), hand], [0.15, 0.12, 0.10], LINEN, 6)
		for f in 3:
			k.pale.tube([hand, hand + Vector3(s * 0.22, 0.10 - 0.12 * f, 0.18)], [0.08, 0.02], BONE, 4)
	# The beast's own skull, at the foot of its ribs.
	_skull(k, Vector3(-2.2, 0.75, 2.05), Vector3(-0.35, 0.25, 1), 0.98)
	_skull(k, Vector3(0.65, 0.42, 2.45), Vector3(0.3, 0.3, 1), 0.36)
	_crow(k, Vector3(1.75, 5.1, 0.5), 0.75, false, -1.0)
	if not hurt:
		_crow(k, Vector3(-2.4, 4.2, 0.65), 0.68, true, 1.0)


static func _carrion_down(k: Knife) -> void:
	var mound := Knife.Hide.new([Vector3(0, -0.1, 0), Vector3(0, 0.4, -0.1), Vector3(-0.3, 0.8, -0.3)], [Vector2(3.0, 2.0), Vector2(2.1, 1.3), Vector2(0.4, 0.3)], 0.0, 2, func(u: float, a: float) -> float: return 1.0 + 0.08 * cos(a * 5.0 + u))
	k.skin(k.dark, mound, 16, INK)
	for c: Array in [[0.2, 0.5, 1.2, 0.45, 0.10], [0.2, -0.9, 1.1, -0.75, 0.12], [0.1, 1.6, 0.8, 1.35, 0.09]]:
		k.gouge(mound, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	for r: Array in [[-2.4, 1.7, -0.5], [-1.1, 2.5, -0.2], [0.9, 1.3, 0.2], [2.1, 2.2, 0.9]]:
		k.whip(k.pale, [Vector3(r[0], 0.2, -0.9), Vector3(r[0] * 1.2, r[1] * 0.6, -1.1), Vector3(r[0] * 1.15 + r[2] * 0.3, r[1], -0.8)], 0.27, 0.19, BONE, 6)
	for r: Array in [[-1.6, 1.6, 1.5, 2.2], [0.4, 2.2, 2.7, 1.5], [-2.9, 0.4, -2.4, 1.9]]:
		k.whip(k.pale, [Vector3(r[0], 0.3, r[1]), Vector3((r[0] + r[2]) * 0.5, 0.75, (r[1] + r[3]) * 0.5 - 0.25), Vector3(r[2], 0.2, r[3])], 0.22, 0.06, BONE, 6)
	var box := [Vector2(-0.6, 0.0), Vector2(-0.95, 1.7), Vector2(-0.5, 2.7), Vector2(0.5, 2.75), Vector2(0.9, 1.75), Vector2(0.6, 0.0)]
	k.plate(k.dark, box, Transform3D(Basis(Vector3.RIGHT, -1.05) * Basis(Vector3.BACK, 0.75), Vector3(0.9, 0.5, 0.6)), 0.4, INK)
	k.sliver(Vector3(0.3, 1.1, 0.4), Vector3(-0.7, 1.4, -0.5), 0.08, Vector3(0, 1, 0.6))
	_skull(k, Vector3(-0.7, 0.6, 1.9), Vector3(0.5, 0.35, 1), 0.68)
	_crow(k, Vector3(2.4, 2.15, -0.7), 0.7, false, -1.0)


## Contagion: the head of a physician taller than his own house, coughing.
static func _contagion(k: Knife, hurt: bool) -> void:
	var lean := 0.0
	var h := Knife.Hide.new([Vector3(-1.9, 0.0, -0.5), Vector3(-1.75, 1.3, -0.4), Vector3(-1.3, 2.6, -0.2), Vector3(-0.2, 3.35, 0.15), Vector3(1.0, 3.0, 0.55), Vector3(2.1, 2.2, 1.0), Vector3(2.95, 1.1, 1.35), Vector3(3.2, 0.2, 1.5)],
		[Vector2(1.5, 1.35), Vector2(1.65, 1.55), Vector2(1.65, 1.70), Vector2(1.50, 1.60), Vector2(1.12, 1.15), Vector2(0.72, 0.75), Vector2(0.36, 0.36), Vector2(0.05, 0.05)], lean, 3, Callable(), Vector3(0.3, 0, 1))
	k.skin(k.dark, h, 16, INK)
	# The collar he is sunk in.
	for i in 11:
		var a := -2.0 + 4.0 * i / 10.0
		var foot := Vector3(-1.5 + sin(a) * 2.5, 0.0, -0.3 + cos(a) * 2.0)
		k.dark.tube([foot + Vector3(0, 0.0, 0), foot.lerp(Vector3(-1.6, 1.6, -0.3), 0.35) + Vector3.UP * 0.45, foot.lerp(Vector3(-1.5, 2.2, -0.3), 0.50) + Vector3.UP * (0.8 + 0.2 * sin(i * 2.6))], [0.55, 0.42, 0.05], INK, 5)
		if i % 2 == 0 and i < 10:
			k.sliver(foot + Vector3(0, 0.45, 0.42), foot.lerp(Vector3(-1.5, 2.0, 0.4), 0.5) + Vector3.UP * 0.6, 0.07, Vector3(0, 0.5, 1))
	# The eye: a ring of bone, black glass, and the one light in him.
	for e: Array in [[Vector3(-0.35, 3.35, 1.70), 0.80, Vector3(0.10, 0.28, 1.0)], [Vector3(1.35, 3.75, 1.10), 0.50, Vector3(0.75, 0.55, 0.7)]]:
		var at: Vector3 = e[0]
		var r: float = e[1]
		var out: Vector3 = (e[2] as Vector3).normalized()
		var side := out.cross(Vector3.UP).normalized()
		var up := side.cross(out)
		var ring := []
		for i in 13:
			var a := TAU * i / 12.0
			ring.append(at + side * cos(a) * r + up * sin(a) * r)
		k.pale.tube(ring, Knife.taper(0.17, 0.17, 13, 0.05), BONE, 5)
		k.dark.gem(at - out * 0.15, out, r * 0.95, INK)
		k.marks.gem(at + out * r * 0.42, out, r * 0.42, RED)
		k.sliver(at + out * r * 0.80 + side * r * 0.14 + up * r * 0.18, at + out * r * 0.80 - side * r * 0.02 + up * r * 0.42, r * 0.10, out)
	# Seam and stitches down the beak, and the slits he breathes by.
	k.gouge(h, Vector2(3.4, 0.35), Vector2(6.6, 0.15), 0.10)
	for i in 6:
		var u := 3.9 + 0.45 * i
		k.gouge(h, Vector2(u, 0.02), Vector2(u + 0.10, 0.62), 0.075 - 0.006 * i)
	for c: Array in [[2.9, -0.9, 5.2, -0.55, 0.12], [1.2, 0.9, 2.4, 1.15, 0.10], [0.9, -0.3, 2.0, -0.25, 0.13], [0.6, 0.45, 1.5, 0.5, 0.10], [4.2, 1.6, 5.8, 1.2, 0.08]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	for i in 3:
		k.marks.gem(h.at(5.0 + 0.45 * i, 0.95, 0.02), h.out(5.0 + 0.45 * i, 0.95), 0.15 - 0.02 * i, RED)
	# The hat.
	var crown := Vector3(-0.75, 4.75, -0.15)
	var tilt := Basis(Vector3.BACK, -0.20) * Basis(Vector3.RIGHT, 0.12)
	var brim := []
	for i in 20:
		var a := TAU * i / 20.0
		brim.append(Vector2(cos(a) * 2.95 * (1.0 + 0.05 * cos(a * 3.0 + 1.0)), sin(a) * 1.75 * (1.0 + 0.06 * cos(a * 5.0))))
	if hurt:
		brim[2] = brim[2] * 0.55
		brim[3] = brim[3] * 0.50
		brim[16] = brim[16] * 0.7
	k.plate(k.dark, brim, Transform3D(tilt * Basis(Vector3.RIGHT, -PI * 0.5 + 0.12), crown), 0.22, INK)
	var top := Knife.Hide.new([crown + tilt * Vector3(0, 0.0, 0), crown + tilt * Vector3(0.0, 0.8, -0.05), crown + tilt * Vector3(-0.15, 1.6, -0.1), crown + tilt * Vector3(-0.55, 2.25, -0.1)], [Vector2(1.35, 1.10), Vector2(1.15, 0.95), Vector2(1.12, 0.92), Vector2(0.85, 0.7)], 0.0, 2)
	k.skin(k.dark, top, 12, INK)
	k.gouge(top, Vector2(0.4, -1.1), Vector2(0.45, 1.2), 0.16, BONE, 0.0, 0.05)
	k.gouge(top, Vector2(1.0, -0.8), Vector2(2.6, -0.6), 0.12)
	k.gouge(top, Vector2(1.2, 0.5), Vector2(2.2, 0.45), 0.08)
	k.sliver(crown + tilt * Vector3(-2.5, 0.18, 0.4), crown + tilt * Vector3(-1.5, 0.18, 1.15), 0.09, Vector3(0, 1, 0.4))
	k.sliver(crown + tilt * Vector3(1.4, 0.18, 1.1), crown + tilt * Vector3(2.4, 0.18, 0.5), 0.07, Vector3(0, 1, 0.4))
	if hurt:
		k.gouge(h, Vector2(2.2, 0.1), Vector2(4.6, -0.5), 0.16)
		k.gouge(h, Vector2(3.2, -0.15), Vector2(3.0, -0.9), 0.12)
		k.gouge(h, Vector2(1.6, 0.75), Vector2(0.4, 0.2), 0.14)
	_cobbles(k, 3.1, 2.3, 9, -1.8, 1.3)


static func _contagion_down(k: Knife) -> void:
	# The hat lies over what is left; the beak has come off.
	var lump := Knife.Hide.new([Vector3(-0.8, -0.1, -0.2), Vector3(-0.8, 0.7, -0.2), Vector3(-0.8, 1.3, -0.3)], [Vector2(2.2, 1.5), Vector2(1.9, 1.3), Vector2(0.8, 0.6)], 0.0, 2, func(u: float, a: float) -> float: return 1.0 + 0.10 * cos(a * 6.0 + u))
	k.skin(k.dark, lump, 14, INK)
	k.gouge(lump, Vector2(0.2, 0.2), Vector2(1.2, 0.3), 0.12)
	k.gouge(lump, Vector2(0.2, 1.1), Vector2(1.0, 1.0), 0.10)
	var tilt := Basis(Vector3.BACK, 0.22) * Basis(Vector3.RIGHT, 0.25)
	var brim := []
	for i in 18:
		var a := TAU * i / 18.0
		brim.append(Vector2(cos(a) * 2.6 * (1.0 + 0.06 * cos(a * 3.0 + 1.0)), sin(a) * 1.6 * (1.0 + 0.08 * cos(a * 5.0))))
	brim[14] = brim[14] * 0.55
	brim[15] = brim[15] * 0.6
	var at := Vector3(-1.1, 1.55, -0.2)
	k.plate(k.dark, brim, Transform3D(tilt * Basis(Vector3.RIGHT, -PI * 0.5), at), 0.2, INK)
	var top := Knife.Hide.new([at, at + tilt * Vector3(0, 0.5, 0), at + tilt * Vector3(0.1, 0.85, 0.1), at + tilt * Vector3(0.35, 1.0, 0.1)], [Vector2(1.2, 1.0), Vector2(1.1, 0.9), Vector2(1.0, 0.8), Vector2(0.4, 0.3)], 0.0, 2)
	k.skin(k.dark, top, 11, INK)
	k.gouge(top, Vector2(0.4, -1.0), Vector2(0.45, 1.1), 0.14, BONE, 0.0, 0.05)
	k.sliver(at + tilt * Vector3(-2.2, 0.16, 0.4), at + tilt * Vector3(-1.2, 0.16, 1.1), 0.09, Vector3(0, 1, 0.4))
	var beak := Knife.Hide.new([Vector3(1.0, 0.6, 1.2), Vector3(1.8, 0.8, 1.6), Vector3(2.7, 0.6, 1.9), Vector3(3.4, 0.12, 1.9)], [Vector2(0.85, 0.75), Vector2(0.7, 0.65), Vector2(0.4, 0.38), Vector2(0.05, 0.05)], 0.0, 2)
	k.skin(k.dark, beak, 12, INK)
	for i in 4:
		k.gouge(beak, Vector2(0.4 + 0.5 * i, -0.5), Vector2(0.5 + 0.5 * i, 0.5), 0.08)
	for i in 8:
		var a := TAU * i / 8.0
		k.marks.gem(Vector3(0.95, 0.62, 1.2) + Vector3(-0.15, sin(a) * 0.5, cos(a) * 0.42), Vector3(-0.7, 0.4, 0.5).normalized(), 0.10, RED)
	var ring := []
	for i in 13:
		var a := TAU * i / 12.0
		ring.append(Vector3(-0.6 + cos(a) * 0.62, 0.55 + sin(a) * 0.30, 2.1 - sin(a) * 0.45))
	k.pale.tube(ring, Knife.taper(0.15, 0.15, 13, 0.04), BONE, 5)
	_cobbles(k, 2.9, 2.2, 8)


## Frenzy: it has gnawed up through the street and is not done.
static func _frenzy(k: Knife, hurt: bool, shut: float) -> void:
	var yaw := Basis(Vector3.UP, 0.30)
	var xf := Transform3D(yaw, Vector3(-0.5, 0, -0.2))
	var s1 := shut
	# The head thrown back, in profile: upper jaw at the sky, lower jaw at you.
	var up_pts := [Vector3(-0.9, -0.3, 0), Vector3(-1.55, 1.4, 0), Vector3(-1.75, 2.9, 0), Vector3(-1.10, 4.35, 0), Vector3(0.05 + 0.35 * s1, 5.45 - 0.3 * s1, 0), Vector3(1.25 + 0.5 * s1, 6.15 - 0.8 * s1, 0), Vector3(1.75 + 0.5 * s1, 6.30 - 1.0 * s1, 0)]
	var low_pts := [Vector3(0.2, -0.3, 0), Vector3(0.65, 0.9, 0), Vector3(1.5, 1.45 + 0.2 * s1, 0), Vector3(2.6, 1.9 + 0.5 * s1, 0), Vector3(3.5, 2.45 + 0.8 * s1, 0)]
	var a_pts := []
	var b_pts := []
	for p: Vector3 in up_pts:
		a_pts.append(xf * p)
	for p: Vector3 in low_pts:
		b_pts.append(xf * p)
	var upper := Knife.Hide.new(a_pts, [Vector2(1.5, 1.5), Vector2(1.45, 1.45), Vector2(1.35, 1.35), Vector2(1.10, 1.15), Vector2(0.80, 0.85), Vector2(0.50, 0.55), Vector2(0.22, 0.24)], 0.0, 3)
	k.skin(k.dark, upper, 14, INK)
	var lower := Knife.Hide.new(b_pts, [Vector2(1.3, 1.3), Vector2(0.95, 1.05), Vector2(0.62, 0.85), Vector2(0.48, 0.65), Vector2(0.22, 0.32)], 0.0, 3)
	k.skin(k.dark, lower, 12, INK)
	# The mouth between them.
	var front := yaw * Vector3(0, 0.15, 1)
	var gum := [Vector3(-0.55, 2.1, 0.75), Vector3(-0.35, 3.7, 0.80), Vector3(0.45 + 0.3 * s1, 4.85 - 0.3 * s1, 0.62), Vector3(1.35 + 0.5 * s1, 5.65 - 0.8 * s1, 0.35), Vector3(1.05, 4.3 - 0.3 * s1, 0.2), Vector3(0.85, 3.2, 0.2), Vector3(1.35, 2.55 + 0.2 * s1, 0.3), Vector3(2.55, 2.35 + 0.5 * s1, 0.45), Vector3(1.4, 1.85 + 0.2 * s1, 0.75), Vector3(0.4, 1.5, 0.90)]
	for i in 10:
		k.marks.tri(xf * (gum[i] as Vector3), xf * (gum[(i + 1) % 10] as Vector3), xf * Vector3(0.25, 2.9, 0.62), RED if i < 4 or i > 6 else INK, xf * Vector3(0, 3, -4))
	for i in 4:
		var t := i / 3.0
		k.sliver(xf * Vector3(-0.45 + 1.0 * t, 2.9 + 2.1 * t - 0.4 * s1 * t, 0.98 - 0.3 * t), xf * Vector3(0.45 + 0.55 * t, 2.85 + 1.5 * t - 0.4 * s1 * t, 0.75 - 0.3 * t), 0.10, front, INK)
	var tongue := [xf * Vector3(0.2, 1.8, 0.75), xf * Vector3(1.0, 2.55, 0.85), xf * Vector3(1.9, 2.75, 0.85), xf * Vector3(2.5, 3.4, 0.75), xf * Vector3(2.3, 4.1, 0.7)]
	k.strap(k.dark, Knife.curve(tongue, 2), [0.40, 0.46, 0.46, 0.44, 0.40, 0.36, 0.30, 0.22, 0.04], 0.16, front, INK)
	var lick := []
	for p: Vector3 in Knife.curve(tongue, 2):
		lick.append(p + front * 0.14)
	k.strap(k.marks, lick, [0.24, 0.30, 0.30, 0.28, 0.25, 0.22, 0.17, 0.11, 0.0], 0.02, front, RED)
	# Incisors that never stopped growing. One has a history.
	for s: float in [-1.0, 1.0]:
		var z := 0.18 + s * 0.24
		var root := xf * Vector3(1.60 + 0.5 * s1 - 0.12 * s, 6.05 - 0.95 * s1, z)
		var mid := xf * Vector3(2.75 + 0.3 * s1 - 0.10 * s, 5.65 - 0.9 * s1, z)
		var tip := xf * Vector3(3.05 - 0.12 * s, 4.05 - 0.6 * s1 - 0.3 * s, z)
		if hurt and s > 0.0:
			mid = root.lerp(mid, 0.45)
			tip = root.lerp(mid, 1.15)
		k.pale.tube([root, root.lerp(mid, 0.6) + Vector3.UP * 0.18, mid, mid.lerp(tip, 0.55) + xf.basis.x * 0.06, tip], [0.44, 0.54, 0.52, 0.38, 0.04 if not (hurt and s > 0.0) else 0.34], BONE, 7)
		k.sliver(root.lerp(mid, 0.75) + front * 0.52 + Vector3.UP * 0.08, mid.lerp(tip, 0.7) + front * 0.42, 0.06, front, INK)
		var l0 := xf * Vector3(3.2 - 0.1 * s, 2.4 + 0.75 * s1, z)
		var l1 := xf * Vector3(3.75 - 0.1 * s, 3.2 + 0.8 * s1, z)
		var l2 := xf * Vector3(3.35 - 0.16 * s, 4.15 + 0.5 * s1 - 0.12 * s, z)
		k.pale.tube([l0, l1, l1.lerp(l2, 0.55), l2], [0.36, 0.40, 0.30, 0.04], BONE, 6)
		k.sliver(l0.lerp(l1, 0.5) + front * 0.28, l1.lerp(l2, 0.7) + front * 0.24, 0.05, front, INK)
	for q: Array in [[0.05, 4.1, 0.95, 0.6, -0.35], [-0.35, 3.25, 1.05, 0.65, -0.25], [0.95, 1.95, 0.85, 0.05, 0.62], [0.35, 1.75, 1.0, 0.10, 0.6], [1.6, 2.1, 0.75, -0.02, 0.55]]:
		var at := xf * Vector3(q[0], q[1], q[2])
		k.pale.tube([at, at + xf.basis * Vector3(q[3], q[4], 0.05)], [0.24, 0.03], BONE, 5)
	# Nose, eye, ear, whiskers.
	var nose := xf * Vector3(1.85 + 0.5 * s1, 6.45 - 1.05 * s1, 0.25)
	k.dark.gem(nose, (front + xf.basis.x).normalized(), 0.34, INK)
	k.sliver(nose + front * 0.28 + xf.basis.x * 0.02, nose + front * 0.22 + xf.basis.x * 0.30 + Vector3.UP * 0.12, 0.10, front, RED)
	var eye := xf * Vector3(-0.95, 4.30, 1.13)
	k.sliver(eye + xf.basis * Vector3(-0.55, -0.30, 0.05), eye + xf.basis * Vector3(0.80, 0.52, 0.0), 0.52, front)
	k.marks.gem(eye + front * 0.06, front.normalized(), 0.40, RED)
	k.sliver(eye + xf.basis * Vector3(-0.75, -0.05, 0.12), eye + xf.basis * Vector3(0.75, 0.75, 0.05), 0.15, front, INK)
	for e: Array in [[0.7, 1.0], [-0.6, 0.85]]:
		var root := xf * Vector3(-1.75, 3.6, e[0])
		var m: float = e[1]
		k.strap(k.dark, [root, root + xf.basis * Vector3(-0.75, 0.55, 0.10) * m, root + xf.basis * Vector3(-1.5, 0.75, 0.15) * m, root + xf.basis * Vector3(-2.15, 0.45, 0.15) * m], [0.35 * m, 0.80 * m, 0.72 * m, 0.10], 0.2, front, INK)
		if m > 0.9:
			k.sliver(root + xf.basis * Vector3(-0.45, 0.35, 0.2), root + xf.basis * Vector3(-1.85, 0.6, 0.28), 0.22, front, RED)
			k.sliver(root + xf.basis * Vector3(-0.35, 0.65, 0.2), root + xf.basis * Vector3(-1.5, 1.15, 0.26), 0.07, front)
	for i in 3:
		var from := xf * Vector3(0.85 + 0.25 * i + 0.3 * s1, 5.95 + 0.16 * i - 0.5 * s1, 0.5)
		k.pale.tube([from, from + xf.basis * Vector3(-0.55, 0.75 + 0.1 * i, 0.5), from + xf.basis * Vector3(-1.35 + 0.4 * i, 1.15 + 0.2 * i, 0.6)], [0.06, 0.055, 0.02], BONE, 4)
	for c: Array in [[0.9, 0.6, 2.2, 0.25, 0.15], [1.2, -0.2, 2.5, -0.65, 0.13], [0.6, 1.1, 1.4, 0.9, 0.11], [1.8, -1.0, 3.1, -1.2, 0.14], [3.6, -0.5, 5.1, -0.8, 0.10], [3.9, 0.1, 5.2, -0.15, 0.07]]:
		k.gouge(upper, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	for c: Array in [[0.9, 0.7, 2.6, 0.55, 0.12], [0.6, 0.0, 1.9, 0.15, 0.10], [2.2, -0.2, 3.4, 0.0, 0.07]]:
		k.gouge(lower, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# Claws hooked over the edge of the hole.
	for q: Array in [[-2.1, 1.75, -0.5, 1.0], [2.0, 1.9, 0.4, 0.85]]:
		var wrist := Vector3(q[0], 0.75, q[1])
		k.dark.tube([Vector3(q[0] * 0.55, 0.1, q[1] - 1.2), wrist + Vector3(0, 0.15, -0.3), wrist + Vector3(q[2] * 0.2, -0.2, 0.35)], [0.55, 0.50, 0.40], INK, 7)
		k.sliver(wrist + Vector3(-0.2, 0.62, -0.5), wrist + Vector3(-0.1, 0.35, 0.3), 0.09, Vector3(0, 1, 0.5))
		for f in 4:
			var root := wrist + Vector3(-0.42 + 0.28 * f, -0.2, 0.35)
			k.dark.tube([root, root + Vector3(0.06 * (f - 1.5), 0.18, 0.40), root + Vector3(0.10 * (f - 1.5), -0.15, 0.62)], [0.17, 0.16, 0.10], INK, 5)
			k.pale.tube([root + Vector3(0.10 * (f - 1.5), -0.06, 0.58), root + Vector3(0.12 * (f - 1.5), -0.16, 0.85), root + Vector3(0.12 * (f - 1.5), -0.45, 1.02)], [0.11, 0.09, 0.02], BONE, 5)
	_cobbles(k, 2.8, 2.1, 14, -2.5, 2.5)
	if hurt:
		k.gouge(upper, Vector2(1.3, 0.9), Vector2(3.4, 0.35), 0.20, RED)
		k.gouge(upper, Vector2(0.8, -0.4), Vector2(2.9, -0.95), 0.17, RED)
		# Somebody's fork, left where it went in.
		k.dark.tube([xf * Vector3(-1.1, 2.6, 1.2), xf * Vector3(-2.4, 4.0, 3.0)], [0.10, 0.09], INK, 5)


static func _frenzy_down(k: Knife) -> void:
	# The head has come down along the street, tongue out; the hole has closed on it.
	var head := Knife.Hide.new([Vector3(-2.3, 0.3, -0.6), Vector3(-1.2, 1.0, -0.4), Vector3(0.3, 1.05, 0.2), Vector3(1.7, 0.8, 0.8), Vector3(2.7, 0.5, 1.3), Vector3(3.1, 0.4, 1.5)], [Vector2(0.9, 1.2), Vector2(1.15, 1.45), Vector2(1.0, 1.2), Vector2(0.72, 0.8), Vector2(0.45, 0.5), Vector2(0.25, 0.25)], 0.0, 3, Callable(), Vector3.UP)
	k.skin(k.dark, head, 14, INK)
	k.sliver(Vector3(-0.2, 1.95, 0.75), Vector3(0.5, 1.75, 1.05), 0.16, Vector3(0, 0.8, 1))
	k.sliver(Vector3(-0.05, 2.1, 0.6), Vector3(0.35, 1.55, 1.15), 0.10, Vector3(0, 0.8, 1))
	k.strap(k.dark, [Vector3(-1.4, 1.7, -0.3), Vector3(-1.8, 2.5, -0.6), Vector3(-2.5, 2.9, -0.9)], [0.6, 0.7, 0.05], 0.2, Vector3(0.2, 0.2, 1), INK)
	k.sliver(Vector3(-1.5, 1.9, -0.2), Vector3(-2.2, 2.7, -0.65), 0.13, Vector3(0.2, 0.2, 1))
	for s: float in [-1.0, 1.0]:
		k.pale.tube([Vector3(2.6, 0.6, 1.5 + s * 0.22), Vector3(2.75, 0.55, 2.0 + s * 0.25), Vector3(2.55, 0.2, 2.5 + s * 0.25)], [0.26, 0.25, 0.05 if s > 0.0 else 0.2], BONE, 6)
		k.sliver(Vector3(3.15, 0.7, 1.4 + 0.15 * s), Vector3(3.2, 0.5, 1.6 + 0.2 * s), 0.08, Vector3(0.6, 0.8, 0.2), RED)
	k.strap(k.marks, [Vector3(1.2, 0.5, 1.6), Vector3(1.5, 0.25, 2.2), Vector3(1.1, 0.12, 2.9), Vector3(0.5, 0.10, 3.2)], [0.4, 0.45, 0.36, 0.05], 0.1, Vector3(0, 1, 0.1), RED)
	k.pale.tube([Vector3(-0.9, 0.15, 2.3), Vector3(-0.2, 0.3, 2.5), Vector3(0.1, 0.15, 2.3)], [0.05, 0.28, 0.25], BONE, 6)
	for c: Array in [[0.5, 0.9, 1.6, 1.0, 0.14], [2.2, -0.4, 3.6, -0.3, 0.10], [1.1, -0.5, 2.0, -0.4, 0.12], [3.0, 0.9, 4.2, 0.8, 0.09]]:
		k.gouge(head, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	_cobbles(k, 2.8, 2.0, 12, -2.6, 2.2)


## Glutton: an oven that learned to like it.
static func _glutton(k: Knife, hurt: bool, kick: float) -> void:
	var h := Knife.Hide.new([Vector3(0, -0.1, -0.3), Vector3(0, 1.1, -0.3), Vector3(-0.05, 2.4, -0.3), Vector3(-0.1, 3.5, -0.35), Vector3(-0.1, 4.2, -0.4)], [Vector2(2.75, 2.0), Vector2(2.75, 2.05), Vector2(2.35, 1.8), Vector2(1.45, 1.2), Vector2(0.15, 0.15)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.025 * cos(a * 7.0 + u * 3.0))
	k.skin(k.dark, h, 20, INK)
	# Chimney: crooked, with a swallow going up it.
	var stack := Knife.Hide.new([Vector3(1.0, 2.6, -0.9), Vector3(1.2, 3.8, -0.9), Vector3(0.95, 4.8, -0.95), Vector3(1.25, 5.8, -1.0), Vector3(1.5, 6.6, -1.0)], [Vector2(0.75, 0.7), Vector2(0.62, 0.6), Vector2(0.78, 0.7), Vector2(0.55, 0.52), Vector2(0.66, 0.6)], 0.0, 2)
	k.skin(k.dark, stack, 9, INK)
	k.dark.box(Vector3(1.52, 6.65, -1.0), Vector3(1.7, 0.4, 1.5), Basis(Vector3.BACK, -0.18), INK)
	k.sliver(Vector3(0.85, 6.82, -0.5), Vector3(2.2, 6.62, -0.45), 0.10, Vector3(0, 1, 0.6))
	for i in 5:
		k.gouge(stack, Vector2(0.5 + 0.7 * i, -0.9 + 0.3 * (i % 2)), Vector2(0.5 + 0.7 * i, 0.4 + 0.3 * (i % 2)), 0.07)
	# Courses of brick, where the light finds them.
	for c: Array in [[0.5, -1.35, 0.5, -0.95, 0.09], [0.95, -1.55, 0.95, -1.05, 0.10], [1.45, -1.40, 1.45, -0.85, 0.09], [1.95, -1.20, 1.95, -0.55, 0.11], [2.4, -0.9, 2.4, -0.2, 0.09], [2.8, -0.7, 2.8, 0.25, 0.10], [0.55, 1.2, 0.55, 1.5, 0.08], [1.1, 1.15, 1.1, 1.5, 0.07], [1.75, 0.95, 1.75, 1.35, 0.09], [2.35, 0.6, 2.35, 1.1, 0.07], [3.2, -0.4, 3.2, 0.6, 0.08]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# The mouth: a black arch, fire at its back, brick teeth above and below.
	var arch := []
	var inner := []
	for i in 11:
		var a := lerpf(-1.65, 1.65, i / 10.0)
		arch.append(Vector3(-0.1 + sin(a) * 1.72, 1.05 + cos(a) * 1.35, 1.78 + 0.22 * cos(a)))
		inner.append(Vector3(-0.1 + sin(a) * 1.35, 1.0 + cos(a) * 1.05, 1.95 + 0.15 * cos(a)))
	k.pale.tube(arch, Knife.taper(0.20, 0.22, 11, 0.06), BONE, 6)
	for i in 10:
		k.sliver(arch[i].lerp(arch[i + 1], 0.5) + Vector3(0, 0.02, 0.26), inner[i].lerp(inner[i + 1], 0.5) + Vector3(0, 0.05, 0.22), 0.04, Vector3(0, 0.2, 1), INK)
	for i in 10:
		k.marks.tri(inner[i], inner[i + 1], Vector3(-0.1, 0.75, 2.05), INK, Vector3(0, 1, -3))
	for f: Array in [[-1.0, 0.55, 0.16], [-0.55, 1.05, 0.22], [0.0, 1.35, 0.28], [0.5, 0.95, 0.22], [0.95, 0.6, 0.16]]:
		k.sliver(Vector3(f[0], 0.35, 2.16), Vector3(f[0] + 0.12, 0.45 + f[1], 2.18), f[2], Vector3(0, 0.2, 1), RED)
	k.sliver(Vector3(-0.1, 0.4, 2.2), Vector3(0.05, 1.25, 2.2), 0.15, Vector3(0, 0.2, 1))
	for i in 5:
		var x := -1.0 + 0.45 * i
		var low := 1.65 + 0.35 * cos(x * 1.2)
		k.pale.tube([Vector3(x - 0.1, low + 0.25, 2.18), Vector3(x - 0.08, low - 0.42 - 0.14 * sin(i * 2.2), 2.42)], [0.24, 0.03], BONE, 4)
	for i in 4:
		var x := -0.85 + 0.52 * i
		k.pale.tube([Vector3(x, 0.05, 2.45), Vector3(x + 0.03, 0.62 + 0.12 * sin(i * 3.1), 2.55)], [0.25, 0.03], BONE, 4)
	# Eyes: the two vents over the mouth.
	for s: float in [-1.0, 1.0]:
		var at := h.at(2.35, s * 0.42, 0.02)
		k.marks.gem(at, h.out(2.35, s * 0.42), 0.30 if s < 0.0 else 0.24, RED)
		k.gouge(h, Vector2(2.75, s * 0.72), Vector2(2.48, s * 0.12), 0.11)
	# Tongue of a shelf, and the baker.
	k.strap(k.dark, [Vector3(-0.1, 0.42, 1.8), Vector3(0.0, 0.40, 2.7), Vector3(0.05, 0.25, 3.3)], [1.25, 1.15, 0.8], 0.25, Vector3(0, 1, 0.1), INK)
	k.sliver(Vector3(-0.9, 0.58, 3.0), Vector3(0.7, 0.52, 3.15), 0.07, Vector3(0, 1, 0.2))
	_legs(k, Vector3(0.1, 0.85, 2.35), Vector3(0.25, 0.15, 1).normalized(), kick, 1.0)
	# What he baked, and what it was made of.
	for q: Array in [[-2.5, 1.7, 0.42], [-1.9, 2.3, 0.36], [2.2, 2.1, 0.40]]:
		k.pale.tube([Vector3(q[0] - 0.5, 0.25, q[1]), Vector3(q[0] - 0.2, 0.36, q[1]), Vector3(q[0] + 0.2, 0.36, q[1] + 0.05), Vector3(q[0] + 0.5, 0.25, q[1] + 0.1)], [0.08, q[2], q[2], 0.08], LINEN, 7)
		for i in 3:
			k.sliver(Vector3(q[0] - 0.32 + 0.24 * i, 0.72, q[1] - 0.15), Vector3(q[0] - 0.22 + 0.24 * i, 0.62, q[1] + 0.22), 0.05, Vector3(0, 1, 0.4), INK)
	_skull(k, Vector3(2.65, 0.36, 1.5), Vector3(0.5, 0.35, 1), 0.36)
	var peel := Vector3(-2.9, 0.1, 1.2)
	k.dark.tube([peel, Vector3(-2.35, 3.4, 0.6)], [0.11, 0.11], INK, 5)
	k.plate(k.dark, [Vector2(-0.4, 0.0), Vector2(-0.5, 1.0), Vector2(0.0, 1.35), Vector2(0.5, 1.0), Vector2(0.4, 0.0)], Transform3D(Basis(Vector3.BACK, -0.16), Vector3(-2.38, 3.2, 0.62)), 0.14, INK)
	k.sliver(Vector3(-2.6, 3.5, 0.72), Vector3(-2.5, 4.2, 0.72), 0.07, Vector3(0, 0.1, 1))
	if hurt:
		for c: Array in [[3.6, -0.5, 1.6, -0.75, 0.20], [2.6, -0.62, 2.1, -1.3, 0.13], [3.4, 0.7, 2.0, 0.95, 0.18], [2.6, 0.82, 2.2, 1.4, 0.12]]:
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
		for c: Array in [[-2.9, 2.4], [1.6, 2.9], [3.0, 2.3]]:
			k.dark.box(Vector3(c[0], 0.2, c[1]), Vector3(0.6, 0.35, 0.4), Basis(Vector3.UP, c[0]), INK)


static func _glutton_down(k: Knife) -> void:
	# The dome has fallen in on its own supper.
	var h := Knife.Hide.new([Vector3(0, -0.1, -0.3), Vector3(0, 0.8, -0.3), Vector3(0, 1.4, -0.4)], [Vector2(2.75, 2.0), Vector2(2.6, 1.9), Vector2(2.2, 1.6)], 0.0, 3, func(u: float, a: float) -> float: return 1.0 + 0.03 * cos(a * 7.0))
	k.skin(k.dark, h, 18, INK, false)
	for i in 14:
		var a := TAU * i / 14.0 + 0.2
		var up := 0.35 + 0.55 * absf(sin(i * 2.3))
		if cos(a) > 0.55:
			up = 0.1
		var at := Vector3(sin(a) * 2.25, 1.35, -0.4 + cos(a) * 1.65)
		k.dark.box(at + Vector3.UP * up * 0.4, Vector3(0.85, 0.5 + up, 0.5), Basis(Vector3.UP, a) * Basis(Vector3.BACK, 0.25 * sin(i * 3.3)), INK)
		if i % 2:
			k.sliver(at + Vector3(-0.25, up + 0.2, 0.28), at + Vector3(0.25, up + 0.1, 0.28), 0.08, Vector3(0, 0.8, 1))
	var heap := Knife.Hide.new([Vector3(0, 0.3, -0.3), Vector3(0, 1.1, -0.2), Vector3(0.2, 1.6, -0.2)], [Vector2(2.2, 1.6), Vector2(1.6, 1.1), Vector2(0.3, 0.2)], 0.0, 2, func(u: float, a: float) -> float: return 1.0 + 0.12 * cos(a * 5.0))
	k.skin(k.dark, heap, 12, INK)
	for c: Array in [[0.6, -0.7, 0.6, -0.2, 0.10], [1.0, 0.1, 1.0, 0.6, 0.09], [0.3, 0.3, 0.3, 0.9, 0.09]]:
		k.gouge(heap, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	for c: Array in [[0.5, -1.2, 0.5, -0.5, 0.10], [0.9, -0.3, 0.9, 0.4, 0.09], [0.55, 0.6, 0.55, 1.2, 0.10]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	var stack := Knife.Hide.new([Vector3(1.6, 0.4, 0.6), Vector3(2.4, 0.5, 1.2), Vector3(3.2, 0.45, 1.6)], [Vector2(0.62, 0.6), Vector2(0.6, 0.6), Vector2(0.66, 0.62)], 0.0, 2, Callable(), Vector3.UP)
	k.skin(k.dark, stack, 9, INK)
	for i in 3:
		k.sliver(Vector3(1.75 + 0.5 * i, 1.0, 0.75 + 0.35 * i), Vector3(1.95 + 0.5 * i, 0.8, 1.35 + 0.35 * i), 0.07, Vector3(0, 1, 0.6))
	for i in 5:
		var x := -1.6 + 0.5 * i
		k.pale.tube([Vector3(x, 0.15, 2.1 + 0.25 * sin(i * 2.0)), Vector3(x + 0.3 * sin(i * 4.0), 0.25, 2.65 + 0.2 * sin(i * 2.0))], [0.23, 0.04], BONE, 4)
	_legs(k, Vector3(-0.7, 1.2, 0.9), Vector3(-0.35, 0.5, 1).normalized(), 0.3, 0.8)
	_cobbles(k, 3.0, 2.3, 7)


# ------------------------------------------------------------------------ the Altar
## A slab, and over it the skull of the rat all the others came out of. The slab's
## top at (+-0.88, 1.27) is where an offered Adult lands.
static func _altar(k: Knife) -> void:
	# Planted further down the page than the rest, because the rest is sheared back.
	k.dark.box(Vector3(0, 0.98, 1.05), Vector3(3.9, 0.40, 1.80), Basis(Vector3.BACK, 0.02), INK)
	for q: Array in [[-1.85, -1.30, 0.08], [0.95, 1.8, 0.07]]:
		k.sliver(Vector3(q[0], 1.08, 1.97), Vector3(q[1], 0.95, 1.97), q[2], Vector3(0, 0.2, 1))
	k.sliver(Vector3(-1.85, 1.22, 1.80), Vector3(-0.8, 1.22, 1.86), 0.08, Vector3.UP)
	k.sliver(Vector3(1.0, 1.22, 1.84), Vector3(1.85, 1.22, 1.70), 0.06, Vector3.UP)
	for s: float in [-1.0, 1.0]:
		var at := Vector3(s * 1.5, 0.42, 1.35)
		k.dark.tube([at + Vector3(-s * 0.35, 0.1, -0.9), at + Vector3(0, 0.12, -0.2), at + Vector3(s * 0.1, 0.15, 0.4), at + Vector3(s * 0.15, 0.05, 0.95)], [0.45, 0.58, 0.46, 0.10], INK, 8)
		k.marks.gem(at + Vector3(s * 0.28, 0.40, 0.60), Vector3(s * 0.3, 0.8, 0.5).normalized(), 0.12, RED)
		k.sliver(at + Vector3(-s * 0.15, 0.58, 0.25), at + Vector3(s * 0.3, 0.1, 0.70), 0.08, Vector3(0, 0.5, 1))
	# Blood over the slab's lip, dry and not.
	for q: Array in [[-0.70, 0.60, 0.17], [-0.28, 0.95, 0.22], [0.25, 0.45, 0.13], [0.80, 0.70, 0.16]]:
		k.sliver(Vector3(q[0], 1.22, 1.98), Vector3(q[0] + 0.06, 1.15 - q[1], 1.99), q[2], Vector3(0, 0.1, 1), RED)
	for q: Array in [[-1.05, 1.55, 1.15, 1.75, 0.24], [-0.5, 1.25, 0.75, 1.40, 0.16], [-0.95, 1.8, 0.1, 1.45, 0.14]]:
		k.sliver(Vector3(q[0], 1.21, q[1]), Vector3(q[2], 1.21, q[3]), q[4], Vector3.UP, RED)
	# The heap behind.
	var heap := Knife.Hide.new([Vector3(0, 0.0, -0.5), Vector3(0, 0.8, -0.5), Vector3(0.1, 1.7, -0.6), Vector3(0.1, 2.3, -0.7)], [Vector2(2.9, 1.2), Vector2(2.4, 1.0), Vector2(1.6, 0.8), Vector2(0.5, 0.4)], 0.0, 2, func(u: float, a: float) -> float: return 1.0 + 0.09 * cos(a * 6.0 + u * 2.0) + 0.05 * cos(a * 11.0))
	k.skin(k.dark, heap, 18, INK)
	for c: Array in [[0.3, -1.2, 1.3, -1.0, 0.11], [0.2, 1.1, 1.2, 1.3, 0.12], [0.5, -0.75, 1.5, -0.55, 0.08], [0.6, 0.8, 1.6, 0.6, 0.09]]:
		k.gouge(heap, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# The skull, at three quarters: low crown, long muzzle, and the teeth.
	var skull := Knife.Hide.new([Vector3(-1.55, 3.35, -0.9), Vector3(-1.2, 3.65, -0.6), Vector3(-0.45, 3.72, -0.05), Vector3(0.35, 3.45, 0.50), Vector3(1.20, 3.05, 0.95), Vector3(1.95, 2.65, 1.3), Vector3(2.25, 2.35, 1.45)], [Vector2(0.45, 0.4), Vector2(1.0, 0.85), Vector2(1.25, 0.92), Vector2(0.82, 0.66), Vector2(0.60, 0.50), Vector2(0.46, 0.40), Vector2(0.22, 0.2)], 0.0, 3, Callable(), Vector3(0, 1, 0.3))
	k.skin(k.pale, skull, 14, BONE)
	for e: Array in [[2.35, 0.90, 0.50], [2.45, -0.95, 0.40]]:
		var at := skull.at(e[0], e[1], 0.0)
		var out := (skull.out(e[0], e[1]) + Vector3(0, 0, 0.5)).normalized()
		k.marks.gem(at, out, e[2], INK)
		k.marks.gem(at + out * float(e[2]) * 0.6, out, float(e[2]) * 0.34, RED)
	k.gouge(skull, Vector2(2.9, 0.40), Vector2(5.2, 0.25), 0.10, INK)
	k.gouge(skull, Vector2(3.0, -0.35), Vector2(4.8, -0.3), 0.08, INK)
	k.gouge(skull, Vector2(0.8, 0.15), Vector2(2.0, -0.1), 0.08, INK)
	k.gouge(skull, Vector2(1.0, 0.8), Vector2(1.8, 1.4), 0.12, INK)
	k.gouge(skull, Vector2(3.2, 1.4), Vector2(5.0, 1.25), 0.15, INK)
	# Cheek arch.
	k.pale.tube(Knife.curve([skull.at(1.6, 1.5, 0.0), skull.at(2.4, 1.6, 0.35), skull.at(3.4, 1.5, 0.05)], 3), Knife.taper(0.17, 0.15, 7), BONE, 6)
	for s: float in [-1.0, 1.0]:
		var root := Vector3(2.15 + s * 0.16, 2.40, 1.45 - s * 0.12)
		var tip := root + Vector3(-0.15 + s * 0.05, -1.65 - 0.22 * s, 0.25)
		k.pale.tube([root, root.lerp(tip, 0.3) + Vector3(0.36, 0, 0.16), root.lerp(tip, 0.7) + Vector3(0.28, 0, 0.14), tip], [0.22, 0.25, 0.20, 0.03], BONE, 6)
		k.sliver(root.lerp(tip, 0.1) + Vector3(0.2, 0, 0.36), root.lerp(tip, 0.75) + Vector3(0.25, 0, 0.36), 0.05, Vector3(0, 0.2, 1), INK)
		k.marks.gem(skull.at(5.7, s * 0.6, 0.0), skull.out(5.7, s * 0.6), 0.13, INK)
	for i in 3:
		var at := skull.at(3.2 + 0.4 * i, 1.85, 0.0)
		k.pale.tube([at, at + Vector3(0.05, -0.45, 0.18)], [0.15, 0.03], BONE, 4)
	var jaw := [Vector3(-1.15, 2.75, -0.1), Vector3(-0.5, 2.15, 0.55), Vector3(0.45, 1.75, 1.05), Vector3(1.35, 1.65, 1.40)]
	k.pale.tube(Knife.curve(jaw, 2), [0.36, 0.34, 0.32, 0.28, 0.25, 0.21, 0.13], BONE, 7)
	k.pale.tube([Vector3(1.25, 1.70, 1.40), Vector3(1.62, 1.95, 1.52), Vector3(1.62, 2.45, 1.50)], [0.15, 0.15, 0.03], BONE, 5)
	k.sliver(Vector3(-0.85, 2.45, 0.40), Vector3(0.95, 1.72, 1.58), 0.08, Vector3(0, 0.3, 1), INK)
	# Wax run down the crown from what burns on it.
	for q: Array in [[1.2, -0.3, 0.9, 0.10], [1.7, 0.35, 1.1, 0.12], [2.1, -0.6, 0.7, 0.09]]:
		var top := skull.at(q[0], q[1], 0.04)
		k.pale.tube([top, top + Vector3(0.02, -float(q[2]) * 0.5, 0.30), top + Vector3(0.02, -float(q[2]), 0.42)], [0.14, float(q[3]), 0.05], LINEN, 5)
	# Gifts: arms out of the heap, a coffer, skulls.
	for q: Array in [[-2.25, 1.0, 0.45, -0.5], [2.55, 0.7, 0.35, 0.45]]:
		var hand := Vector3(q[0] + q[3] * 0.9, q[1] + 0.95, q[2] + 0.45)
		k.pale.tube([Vector3(q[0], q[1], q[2] - 0.5), Vector3(q[0] + q[3] * 0.3, q[1] + 0.4, q[2]), hand], [0.18, 0.15, 0.10], LINEN, 6)
		for f in 3:
			k.pale.tube([hand, hand + Vector3(q[3] * 0.2 + 0.16 * (f - 1), 0.34, 0.1)], [0.08, 0.02], BONE, 4)
	k.dark.box(Vector3(-2.35, 0.4, 1.4), Vector3(1.0, 0.7, 0.7), Basis(Vector3.UP, 0.4), INK)
	k.sliver(Vector3(-2.75, 0.78, 1.65), Vector3(-1.95, 0.78, 1.35), 0.07, Vector3(0, 1, 0.4))
	_skull(k, Vector3(2.55, 0.42, 1.35), Vector3(0.35, 0.3, 1), 0.42)
	_skull(k, Vector3(-1.75, 1.75, 0.15), Vector3(-0.3, 0.2, 1), 0.36, false)
	_cobbles(k, 3.0, 2.3, 9, -1.7, 1.7)


static func _altar_down(k: Knife) -> void:
	k.dark.box(Vector3(-0.95, 0.5, 0.5), Vector3(1.9, 0.4, 1.6), Basis(Vector3.BACK, 0.42) * Basis(Vector3.UP, 0.15), INK)
	k.dark.box(Vector3(1.15, 0.42, 0.6), Vector3(1.8, 0.4, 1.6), Basis(Vector3.BACK, -0.36) * Basis(Vector3.UP, -0.2), INK)
	k.sliver(Vector3(-1.7, 0.45, 1.2), Vector3(-0.3, 0.95, 1.2), 0.08, Vector3(-0.3, 1, 0.3))
	k.sliver(Vector3(0.5, 0.95, 1.2), Vector3(1.8, 0.5, 1.2), 0.07, Vector3(0.3, 1, 0.3))
	for q: Array in [[-0.6, 1.5, 1.0, 2.4, 0.22], [-0.9, 2.1, 0.3, 1.5, 0.16], [0.1, 1.4, 1.5, 1.9, 0.14]]:
		k.sliver(Vector3(q[0], 0.08, q[1]), Vector3(q[2], 0.08, q[3]), q[4], Vector3.UP, RED)
	# The great skull on its side, its muzzle in the dirt.
	var skull := Knife.Hide.new([Vector3(-1.6, 1.0, -0.8), Vector3(-1.2, 1.2, -0.7), Vector3(-0.5, 1.3, -0.4), Vector3(0.4, 1.0, 0.1), Vector3(1.0, 0.6, 0.6), Vector3(1.3, 0.35, 0.8)], [Vector2(0.5, 0.5), Vector2(1.0, 0.9), Vector2(1.1, 0.95), Vector2(0.7, 0.62), Vector2(0.48, 0.40), Vector2(0.28, 0.24)], 0.5, 3, Callable(), Vector3(0, 1, 0.3))
	k.skin(k.pale, skull, 13, BONE)
	k.marks.gem(skull.at(2.05, 0.6, 0.0), (skull.out(2.05, 0.6) + Vector3(0, 0, 0.5)).normalized(), 0.46, INK)
	k.gouge(skull, Vector2(2.7, 0.2), Vector2(4.4, 0.1), 0.09, INK)
	k.gouge(skull, Vector2(0.4, -0.3), Vector2(2.4, 0.2), 0.14, INK)
	k.gouge(skull, Vector2(1.2, 0.0), Vector2(1.5, 0.9), 0.09, INK)
	k.pale.tube([Vector3(1.4, 0.2, 1.6), Vector3(1.9, 0.35, 1.8), Vector3(2.4, 0.15, 1.7)], [0.2, 0.19, 0.03], BONE, 6)
	k.pale.tube(Knife.curve([Vector3(-2.7, 0.9, -0.3), Vector3(-2.6, 0.35, 0.7), Vector3(-1.9, 0.25, 1.5), Vector3(-1.1, 0.35, 1.9)], 2), [0.30, 0.32, 0.30, 0.27, 0.24, 0.2, 0.12], BONE, 7)
	k.pale.tube([Vector3(-1.2, 0.35, 1.85), Vector3(-0.9, 0.75, 2.0), Vector3(-0.95, 1.2, 2.0)], [0.14, 0.14, 0.03], BONE, 5)
	for q: Array in [[-0.6, 0.15, 2.5], [0.3, 0.15, 2.7], [2.7, 0.15, 1.6]]:
		k.pale.tube([Vector3(q[0], q[1], q[2]), Vector3(q[0] + 0.55, q[1] + 0.05, q[2] - 0.15)], [0.13, 0.11], LINEN, 6)
		k.marks.gem(Vector3(q[0] + 0.62, q[1] + 0.06, q[2] - 0.16), Vector3(0.3, 0.8, 0.5).normalized(), 0.06, INK)
	_skull(k, Vector3(2.2, 0.35, 0.8), Vector3(0.5, 0.3, 1), 0.36)
	_cobbles(k, 2.6, 2.1, 9)


# ---------------------------------------------------------------------- the Bonfire
static func _pyre(k: Knife, burnt: bool) -> void:
	# Doors, coffins, beams, all leaning on the stake.
	var tall := 0.62 if burnt else 1.0
	for q: Array in [[0.0, 2.3, 4.6, 0.26], [0.55, 2.2, 3.6, 0.22], [1.15, 2.5, 4.2, 0.24], [1.75, 2.2, 3.3, 0.2], [2.45, 2.3, 4.4, 0.24], [-0.5, 2.5, 4.0, 0.22], [-1.1, 2.3, 4.7, 0.25], [-1.7, 2.6, 3.5, 0.22], [-2.4, 2.2, 4.1, 0.23], [0.28, 2.65, 3.0, 0.18], [-0.85, 2.75, 2.9, 0.18]]:
		var foot := Vector3(sin(q[0]) * q[1], 0.0, cos(q[0]) * q[1] * 0.8)
		var head := Vector3(-sin(q[0]) * 0.55 + 0.1 * sin(q[0] * 7.0), q[2] * tall, -cos(q[0]) * 0.45)
		_timber(k, foot, head, q[3], 0.12)
		if absf(q[0]) < 1.5:
			var face := Vector3(sin(q[0]), 0.5, cos(q[0])).normalized()
			k.sliver(foot.lerp(head, 0.15) + face * q[3] * 1.02, foot.lerp(head, 0.62) + face * q[3] * 1.02, 0.075, face)
	# A door and a coffin lid propped among them.
	var door := Transform3D(Basis(Vector3.BACK, 0.14) * Basis(Vector3.UP, -0.35) * Basis(Vector3.RIGHT, -0.42), Vector3(-1.25, 0.1, 1.75))
	k.plate(k.dark, [Vector2(-0.75, 0.0), Vector2(-0.78, 2.4 * tall), Vector2(-0.2, 2.75 * tall), Vector2(0.75, 2.55 * tall), Vector2(0.72, 0.0)], door, 0.18, INK)
	for c: Array in [[-0.35, 0.2, -0.38, 2.2], [0.3, 0.3, 0.28, 2.1]]:
		k.sliver(door * Vector3(c[0], c[1], 0.11), door * Vector3(c[2], c[3] * tall, 0.11), 0.06, door.basis.z)
	if not burnt:
		# The plague's own cross on the door.
		k.sliver(door * Vector3(-0.45, 2.0, 0.12), door * Vector3(0.42, 0.9, 0.12), 0.13, door.basis.z, RED)
		k.sliver(door * Vector3(0.45, 1.95, 0.12), door * Vector3(-0.4, 1.0, 0.12), 0.11, door.basis.z, RED)
	var lid := Transform3D(Basis(Vector3.BACK, -0.30) * Basis(Vector3.UP, 0.45) * Basis(Vector3.RIGHT, -0.40), Vector3(1.35, 0.1, 1.7))
	k.plate(k.dark, [Vector2(-0.4, 0.0), Vector2(-0.68, 1.7 * tall), Vector2(-0.35, 2.5 * tall), Vector2(0.4, 2.5 * tall), Vector2(0.7, 1.7 * tall), Vector2(0.42, 0.0)], lid, 0.2, INK)
	k.sliver(lid * Vector3(0.0, 0.5, 0.12), lid * Vector3(0.02, 2.2 * tall, 0.12), 0.09, lid.basis.z)
	k.sliver(lid * Vector3(-0.4, 1.6 * tall, 0.12), lid * Vector3(0.42, 1.65 * tall, 0.12), 0.08, lid.basis.z)
	# The stake, and the wheel on it.
	if burnt:
		k.dark.tube([Vector3(0, 0, -0.3), Vector3(0.1, 3.6, -0.3), Vector3(0.35, 4.4, -0.3)], [0.24, 0.2, 0.04], INK, 6)
		for i in 5:
			var a := -0.9 + 0.45 * i
			k.marks.gem(Vector3(sin(a) * 1.6, 0.75 + 0.2 * sin(i * 3.0), 1.3 + 0.4 * cos(a)), Vector3(0, 0.6, 0.8), 0.14, RED)
	else:
		k.dark.tube([Vector3(0, 0, -0.3), Vector3(0.0, 3.0, -0.3), Vector3(0.12, 5.6, -0.3)], [0.26, 0.24, 0.2], INK, 6)
		var hub := Vector3(0.15, 5.75, -0.25)
		var ring := []
		var tilt := Basis(Vector3.RIGHT, 0.80) * Basis(Vector3.UP, 0.22)
		for i in 15:
			var a := TAU * i / 14.0
			ring.append(hub + tilt * Vector3(cos(a) * 1.65, 0.0, sin(a) * 1.65))
		k.dark.tube(ring, Knife.taper(0.21, 0.21, 15), INK, 6)
		for i in 5:
			var a := TAU * i / 5.0 + 0.3
			k.dark.tube([hub, hub + tilt * Vector3(cos(a) * 1.6, 0, sin(a) * 1.6)], [0.13, 0.11], INK, 5)
		for i in 6:
			var a := 0.3 + TAU * i / 6.0
			k.sliver(hub + tilt * Vector3(cos(a) * 1.65, 0.24, sin(a) * 1.65), hub + tilt * Vector3(cos(a + 0.5) * 1.65, 0.24, sin(a + 0.5) * 1.65), 0.06, tilt * Vector3.UP)
		# He was broken on it, and has been up there some time.
		k.pale.tube([hub + tilt * Vector3(-0.5, 0.25, 0.1), hub + tilt * Vector3(0.1, 0.36, 0.25), hub + tilt * Vector3(0.7, 0.25, 0.35)], [0.22, 0.30, 0.2], LINEN, 7)
		for q: Array in [[-0.5, 0.1, -1.3, -0.9], [-0.5, 0.15, -1.1, 1.2], [0.7, 0.3, 1.2, -0.9], [0.7, 0.4, 1.7, 1.0]]:
			k.pale.tube([hub + tilt * Vector3(q[0], 0.25, q[1]), hub + tilt * Vector3((q[0] + q[2]) * 0.55, 0.45, (q[1] + q[3]) * 0.5), hub + tilt * Vector3(q[2], 0.15, q[3])], [0.14, 0.11, 0.08], LINEN, 5)
		_skull(k, hub + Vector3(-0.75, 0.25, 0.75), Vector3(-0.3, -0.1, 1), 0.36)
		_crow(k, hub + Vector3(1.15, 0.55, -0.6), 0.8, true, -1.0)
	for q: Array in [[-2.4, 1.5, 0.5], [2.3, 1.9, -0.4], [0.3, 2.6, 0.1]]:
		for i in 3:
			_timber(k, Vector3(q[0] - 0.6, 0.15 + 0.16 * i, q[1] + 0.14 * i - 0.2), Vector3(q[0] + 0.6, 0.2 + 0.1 * i, q[1] + q[2] * (i - 1) * 0.4), 0.13, 0.1)
		k.sliver(Vector3(q[0] - 0.4, 0.5, q[1] + 0.16), Vector3(q[0] + 0.4, 0.5, q[1] + 0.1), 0.05, Vector3(0, 0.7, 0.7))


static func _embers(k: Knife) -> void:
	var h := Knife.Hide.new([Vector3(0, -0.1, 0), Vector3(0, 0.45, 0), Vector3(0.1, 0.9, -0.1)], [Vector2(2.5, 1.9), Vector2(1.6, 1.2), Vector2(0.3, 0.2)], 0.0, 2, func(u: float, a: float) -> float: return 1.0 + 0.12 * cos(a * 6.0 + u))
	k.skin(k.dark, h, 16, INK)
	for q: Array in [[-0.3, 1.6, 0.9], [1.0, 2.2, 1.7], [2.3, 1.3, 1.1], [-1.4, 2.0, 1.4], [-2.4, 1.7, 1.0]]:
		_timber(k, Vector3(sin(q[0]) * 2.2, 0.1, cos(q[0]) * 1.7), Vector3(sin(q[0]) * 0.4, q[2], cos(q[0]) * 0.3), 0.2, 0.2)
	for i in 7:
		var a := -1.6 + 0.55 * i
		k.marks.gem(h.at(0.5 + 0.35 * sin(i * 2.7), a, 0.0), h.out(0.6, a), 0.13 + 0.05 * sin(i * 1.7), RED)
	for c: Array in [[0.3, -0.5, 1.2, -0.4, 0.10], [0.3, 0.9, 1.1, 0.8, 0.12]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	_skull(k, Vector3(0.9, 0.55, 1.5), Vector3(0.2, 0.4, 1), 0.36)
	var ring := []
	for i in 10:
		var a := 0.4 + 4.6 * i / 9.0
		ring.append(Vector3(-1.5 + cos(a) * 1.2, 0.45 + sin(a) * 0.35, 1.2 - sin(a) * 0.75))
	k.dark.tube(ring, Knife.taper(0.17, 0.15, 10), INK, 5)


## Fire: tongues on their own. Black outside, red in it, a heart of bone.
static func _fire(k: Knife, f: int) -> void:
	var table := [
		[[-1.9, 1.9, -0.5], [-1.15, 3.2, 0.35], [-0.35, 5.2, -0.45], [0.5, 4.0, 0.55], [1.2, 2.9, -0.35], [1.95, 2.0, 0.5]],
		[[-1.8, 2.5, 0.4], [-1.05, 3.9, -0.55], [-0.3, 4.4, 0.5], [0.45, 5.3, -0.4], [1.25, 2.4, 0.45], [1.9, 1.6, -0.3]],
		[[-1.95, 1.6, 0.5], [-1.2, 4.4, 0.45], [-0.25, 3.8, -0.5], [0.55, 5.0, 0.5], [1.15, 3.6, -0.5], [1.85, 2.4, 0.35]],
		[[-1.85, 2.2, -0.45], [-1.1, 3.0, 0.5], [-0.4, 5.6, 0.4], [0.4, 3.6, -0.5], [1.3, 4.1, 0.4], [1.95, 1.7, -0.5]],
		[[-1.9, 2.7, 0.35], [-1.0, 3.6, -0.4], [-0.2, 4.9, -0.5], [0.6, 4.5, 0.4], [1.2, 2.6, 0.55], [1.9, 2.5, -0.4]],
	]
	var rows: Array = table[f]
	for i in 6:
		var r: Array = rows[i]
		var foot := Vector3(r[0], 0.15, 0.95 - 0.25 * absf(r[0]))
		var tip := Vector3(r[0] * 0.55 + r[2], r[1], -0.1 - 0.1 * r[1])
		var bend := Vector3(-r[2] * 1.1, 0, 0)
		var path := Knife.curve([foot, foot.lerp(tip, 0.35) + bend * 0.8, foot.lerp(tip, 0.7) + bend * 0.35, tip], 3)
		k.strap(k.dark, path, Knife.taper(0.46, 0.03, path.size(), 0.24), 0.2, Vector3(0, 0.25, 1), INK)
		var red := []
		var heart := []
		for p: Vector3 in path:
			red.append(foot.lerp(p, 0.80) + Vector3(0, 0.12, 0.22))
			heart.append(foot.lerp(p, 0.46) + Vector3(0, 0.12, 0.32))
		k.strap(k.marks, red, Knife.taper(0.28, 0.0, path.size(), 0.22), 0.02, Vector3(0, 0.25, 1), RED)
		if i > 0 and i < 5:
			k.strap(k.marks, heart, Knife.taper(0.14, 0.0, path.size(), 0.14), 0.02, Vector3(0, 0.25, 1), BONE)
	# A spark or two got away.
	for i in 3:
		var x := -0.9 + 0.9 * i + 0.3 * sin(f * 2.1 + i)
		var y := 4.6 + 0.5 * i + 0.55 * ((f + i * 2) % 5)
		k.sliver(Vector3(x, y, -0.5), Vector3(x + 0.12, y + 0.38, -0.55), 0.09, Vector3(0, 0.2, 1), RED)


## A cough of black smoke rolling up; four drawings, each further gone.
static func _smoke(k: Knife, f: int) -> void:
	var t := f / 3.0
	for q: Array in [[0.0, 0.5, 0.60, 1.0], [0.45, 1.5, 0.85, -1.0], [0.05, 2.7, 1.0, 1.0], [0.9, 3.8, 0.75, -1.0]]:
		var r: float = float(q[2]) * [0.55, 0.9, 1.0, 0.62][f]
		var hole := 0.55 if f == 3 else 0.0
		var at := Vector3(q[0] * (0.4 + t) + 0.15 * sin(f * 2.0 + q[1]), q[1] * (0.35 + 0.65 * t) + t * 0.6, 0.02 * q[1])
		var puff := []
		for i in 15:
			var a := TAU * i / 15.0
			var rr := r * (0.86 + 0.16 * absf(sin(a * 2.5 + q[1] + f)))
			if hole > 0.0 and i % 5 == 2:
				rr *= 1.0 - hole
			puff.append(Vector2(cos(a) * rr, sin(a) * rr * 0.92))
		k.plate(k.dark, puff, Transform3D(Basis.IDENTITY, at), 0.16, INK)
		# The curl in it.
		var last := Vector3.ZERO
		for i in 6:
			var a: float = float(q[3]) * (i * 0.75) + 1.2 + q[1]
			var p := at + Vector3(cos(a) * r * (0.62 - 0.08 * i), sin(a) * r * (0.60 - 0.08 * i), 0.12)
			if i:
				k.marks.quad(last + (at - last).normalized() * 0.02, p, p.lerp(at, 0.22 * sin(i / 5.0 * PI) + 0.02), last.lerp(at, 0.22 * sin((i - 1) / 5.0 * PI) + 0.02), BONE, at - Vector3.BACK * 4.0)
			last = p


# ---------------------------------------------------------------------- the Gallows
## The three-legged mare: posts, beams, and room for more.
const GALLOWS_POSTS := [Vector3(-2.35, 0, 1.0), Vector3(2.35, 0, 0.7), Vector3(0.25, 0, -2.1)]
const GALLOWS_TOP := 4.6


static func _gallows(k: Knife, cut_down: bool) -> void:
	var tops := []
	for i in 3:
		var foot: Vector3 = GALLOWS_POSTS[i]
		var top := Vector3(foot.x * 0.92 + 0.12 * sin(i * 2.0), GALLOWS_TOP + 0.18 * sin(i * 2.4 + 1.0), foot.z * 0.92)
		tops.append(top)
		k.dark.tube([foot, foot.lerp(top, 0.5) + Vector3(0.10 * sin(i * 3.0), 0, 0.08), top + Vector3.UP * 0.75], [0.34, 0.28, 0.24], INK, 6)
		k.sliver(foot + Vector3(0.10, 0.5, 0.36), foot.lerp(top, 0.7) + Vector3(0.12, 0, 0.33), 0.08, Vector3(0.2, 0.1, 1))
		for s: float in [-1.0, 1.0]:
			k.dark.tube([foot + Vector3(s * 0.85, 0, 0.25), foot + Vector3(0, 1.3, 0)], [0.17, 0.12], INK, 5)
	for i in 3:
		var a: Vector3 = tops[i]
		var b: Vector3 = tops[(i + 1) % 3]
		var over := (b - a).normalized() * 0.55
		k.dark.tube([a - over, a.lerp(b, 0.5) + Vector3.DOWN * 0.08, b + over], [0.25, 0.28, 0.22], INK, 6)
		k.sliver(a.lerp(b, 0.1) + Vector3(0, 0.28, 0.08), a.lerp(b, 0.85) + Vector3(0, 0.28, 0.08), 0.075, Vector3(0, 1, 0.5))
		# Braces.
		k.dark.tube([a + Vector3.DOWN * 1.1, a.lerp(b, 0.24)], [0.14, 0.13], INK, 5)
	# The ladder they go up, and nobody comes down.
	var lfoot := Vector3(1.3, 0, 2.3)
	var ltop := Vector3(0.55, 4.9, 0.85)
	for s: float in [-0.26, 0.26]:
		k.dark.tube([lfoot + Vector3(s, 0, 0), ltop + Vector3(s, 0, 0)], [0.10, 0.09], INK, 5)
	for i in 7:
		var at := lfoot.lerp(ltop, 0.10 + 0.13 * i)
		k.dark.tube([at + Vector3(-0.32, 0, 0), at + Vector3(0.32, 0.04, 0)], [0.07, 0.07], INK, 4)
	k.sliver(lfoot + Vector3(-0.2, 0.4, 0.1), lfoot.lerp(ltop, 0.8) + Vector3(-0.22, 0, 0.12), 0.04, Vector3(0, 0.3, 1))
	if cut_down:
		for q: Array in [[-1.4, 0.55], [0.0, 0.9], [1.5, 0.4]]:
			var at := Vector3(q[0], GALLOWS_TOP - 0.2, 0.85)
			k.pale.tube([at, at + Vector3(0.06, -q[1] * 0.6, 0.05), at + Vector3(0.25 * sin(q[0] * 3.0), -q[1], 0.05)], [0.09, 0.08, 0.05], LINEN, 5)
	# Skulls of earlier in the week, nailed up.
	_skull(k, Vector3(-2.2, 2.2, 1.35), Vector3(-0.1, 0.1, 1), 0.34)
	k.dark.tube([Vector3(-2.2, 2.45, 1.2), Vector3(-2.2, 2.5, 1.8)], [0.05, 0.03], INK, 4)
	_cobbles(k, 2.7, 1.9, 8, -1.6, 1.6)


static func _gallows_down(k: Knife) -> void:
	for i in 3:
		var foot: Vector3 = GALLOWS_POSTS[i]
		k.dark.tube([foot, foot + Vector3(0.1, 0.9 + 0.25 * i, 0.1), foot + Vector3(0.25, 1.3 + 0.25 * i, 0.15)], [0.34, 0.3, 0.05], INK, 6)
		k.sliver(foot + Vector3(0.05, 0.3, 0.36), foot + Vector3(0.1, 1.0 + 0.2 * i, 0.36), 0.08, Vector3(0.2, 0.1, 1))
	for q: Array in [[Vector3(-2.6, 0.3, 1.6), Vector3(1.4, 0.6, 2.3), 0.28], [Vector3(-1.8, 0.4, -0.9), Vector3(2.4, 1.0, 0.4), 0.27], [Vector3(-0.9, 0.5, 1.9), Vector3(0.9, 1.6, -1.6), 0.26]]:
		k.dark.tube([q[0], (q[0] as Vector3).lerp(q[1], 0.5) + Vector3(0, 0.12, 0), q[1]], [q[2], q[2], 0.06], INK, 6)
		k.sliver((q[0] as Vector3).lerp(q[1], 0.1) + Vector3(0, 0.3, 0.1), (q[0] as Vector3).lerp(q[1], 0.75) + Vector3(0, 0.34, 0.1), 0.08, Vector3(0, 1, 0.4))
	for x: float in [-0.9, 1.0]:
		var ring := []
		for i in 10:
			var a := TAU * i / 9.0
			ring.append(Vector3(x + cos(a) * 0.42, 0.12, 2.75 + sin(a) * 0.30))
		k.pale.tube(ring, Knife.taper(0.085, 0.085, 10), LINEN, 4)
		k.whip(k.pale, [Vector3(x + 0.4, 0.12, 2.7), Vector3(x + 0.9, 0.2, 2.5), Vector3(x + 1.2, 0.5, 2.1)], 0.085, 0.07, LINEN, 4)
	_skull(k, Vector3(2.3, 0.35, 1.9), Vector3(0.3, 0.3, 1), 0.34)
	_crow(k, Vector3(-0.2, 1.1, 0.1), 0.8, false, 1.0)
	_cobbles(k, 2.6, 2.0, 8)


## Hung from its own origin, which is where the rope leaves the beam.
static func _hanged(k: Knife) -> void:
	k.pale.tube([Vector3(0, 0.05, 0), Vector3(0.02, -0.75, 0), Vector3(0.05, -1.15, 0.05)], [0.08, 0.07, 0.10], LINEN, 5)
	var neck := Vector3(0.05, -1.25, 0.05)
	# Head snapped over to one side, hooded in a sack.
	k.pale.tube([neck + Vector3(0.02, -0.16, 0), neck + Vector3(0.14, 0.02, 0.06), neck + Vector3(0.34, 0.14, 0.10), neck + Vector3(0.50, 0.12, 0.10)], [0.18, 0.38, 0.40, 0.14], BONE, 8)
	k.sliver(neck + Vector3(0.08, -0.04, 0.44), neck + Vector3(0.22, 0.18, 0.46), 0.08, Vector3(0, 0.2, 1), INK)
	k.sliver(neck + Vector3(0.30, -0.06, 0.45), neck + Vector3(0.44, 0.16, 0.46), 0.075, Vector3(0, 0.2, 1), INK)
	k.sliver(neck + Vector3(-0.12, 0.06, 0.22), neck + Vector3(0.30, -0.14, 0.30), 0.055, Vector3(0, 0.2, 1), RED)
	var h := Knife.Hide.new([neck + Vector3(-0.02, -0.12, 0), neck + Vector3(-0.04, -0.45, 0), neck + Vector3(0.0, -0.95, 0), neck + Vector3(0.04, -1.35, 0), neck + Vector3(0.05, -1.75, 0)], [Vector2(0.20, 0.18), Vector2(0.48, 0.30), Vector2(0.38, 0.28), Vector2(0.44, 0.32), Vector2(0.50, 0.34)], 0.2, 2)
	k.skin(k.dark, h, 10, INK)
	k.rags(k.dark, h, 3.9, [[0.2, 0.3, 0.35], [1.2, 0.3, 0.5], [2.3, 0.3, 0.28], [3.4, 0.3, 0.4], [4.6, 0.3, 0.55], [5.6, 0.3, 0.3]], INK, 0.1)
	k.gouge(h, Vector2(1.0, -0.6), Vector2(3.2, -0.3), 0.07)
	k.gouge(h, Vector2(2.0, 0.6), Vector2(3.8, 0.5), 0.08)
	# Hands tied before him; one shoe.
	for s: float in [-1.0, 1.0]:
		k.dark.tube([neck + Vector3(s * 0.40, -0.42, 0), neck + Vector3(s * 0.56, -0.95, 0.05), neck + Vector3(s * 0.12, -1.22, 0.36)], [0.16, 0.13, 0.10], INK, 6)
		var knee := neck + Vector3(s * 0.20 + 0.04, -2.1, 0.05)
		k.dark.tube([neck + Vector3(s * 0.2, -1.6, 0), knee, neck + Vector3(s * 0.16 + 0.06, -2.62, 0.0 + 0.04 * s)], [0.18, 0.13, 0.09], INK, 6)
		var foot := neck + Vector3(s * 0.16 + 0.06, -2.66, 0.02)
		if s > 0.0:
			k.dark.tube([foot, foot + Vector3(0.02, -0.24, 0.14), foot + Vector3(0.02, -0.42, 0.22)], [0.11, 0.14, 0.04], INK, 6)
		else:
			k.pale.tube([foot, foot + Vector3(0.0, -0.22, 0.10), foot + Vector3(0.0, -0.40, 0.16)], [0.09, 0.11, 0.03], BONE, 6)
	k.pale.tube([neck + Vector3(-0.10, -1.20, 0.40), neck + Vector3(0.12, -1.28, 0.42)], [0.14, 0.12], BONE, 6)


# ------------------------------------------------------------------- who and what
## A limp townsperson, laid from heel to head along +Y.
static func _dead(k: Knife, turned: bool) -> void:
	var s0 := -1.0 if turned else 1.0
	var h := Knife.Hide.new([Vector3(0, 0.62, 0), Vector3(-0.05 * s0, 0.95, 0.02), Vector3(0.04 * s0, 1.25, 0.04), Vector3(0.13 * s0, 1.52, 0.04), Vector3(0.18 * s0, 1.70, 0.04)], [Vector2(0.36, 0.28), Vector2(0.28, 0.22), Vector2(0.36, 0.26), Vector2(0.42, 0.26), Vector2(0.13, 0.12)], 0.0, 2)
	k.skin(k.dark, h, 9, INK)
	k.rags(k.dark, h, 0.15, [[0.2, 0.35, 0.40], [1.5, 0.3, 0.5], [3.0, 0.35, 0.35], [4.5, 0.3, 0.55]], INK, 0.2)
	for s: float in [-1.0, 1.0]:
		var knee := Vector3(s * 0.22, 0.42, 0.18 if s * s0 < 0.0 else -0.10)
		var heel := Vector3(s * 0.36, 0.02, 0.06)
		k.dark.tube([Vector3(s * 0.17, 0.85, 0), knee, heel], [0.18, 0.14, 0.10], INK, 6)
		k.pale.tube([heel + Vector3(0, 0.05, 0), heel + Vector3(s * 0.05, -0.10, 0.10), heel + Vector3(s * 0.09, -0.16, 0.28)], [0.09, 0.11, 0.04], BONE, 5)
		var shoulder := Vector3(0.12 * s0 + s * 0.34, 1.50, 0.03)
		var elbow := shoulder + Vector3(s * 0.44, -0.10 + 0.25 * s * s0, 0.05)
		var hand := elbow + Vector3(s * 0.22, 0.42 if s * s0 > 0.0 else -0.36, 0.14)
		k.dark.tube([shoulder, elbow, hand], [0.17, 0.14, 0.09], INK, 6)
		k.pale.tube([hand, hand + Vector3(s * 0.06, 0.10 * s * s0, 0.02), hand + Vector3(s * 0.14, 0.22 * s * s0, 0.06)], [0.08, 0.12, 0.03], BONE, 5)
	var chin := Vector3(0.19 * s0, 1.72, 0.06)
	k.pale.tube([chin, chin + Vector3(0.06 * s0, 0.20, 0.05), chin + Vector3(0.13 * s0, 0.42, 0.0), chin + Vector3(0.12 * s0, 0.54, -0.04)], [0.12, 0.25, 0.23, 0.10], BONE, 8)
	k.dark.tube([chin + Vector3(0.04 * s0, 0.36, -0.12), chin + Vector3(0.13 * s0, 0.50, -0.05), chin + Vector3(0.16 * s0, 0.62, -0.02)], [0.22, 0.25, 0.10], INK, 7)
	for e: float in [-1.0, 1.0]:
		k.sliver(chin + Vector3(0.08 * s0 + e * 0.05, 0.30, 0.31), chin + Vector3(0.08 * s0 + e * 0.17, 0.32, 0.24), 0.05, Vector3(0, 0, 1), INK)
	k.sliver(chin + Vector3(-0.02 * s0, 0.12, 0.28), chin + Vector3(0.14 * s0, 0.14, 0.28), 0.06, Vector3(0, 0, 1), RED)
	k.gouge(h, Vector2(0.6, -0.5), Vector2(2.6, -0.2), 0.08)
	k.gouge(h, Vector2(1.5, 0.7), Vector2(3.2, 0.4), 0.07)


## A keeper's stake: a pole somebody's enemy was nailed to, and the watch's cloth.
static func _stake(k: Knife, blown: bool) -> void:
	k.dark.tube([Vector3(0, 0, 0), Vector3(0.10, 1.2, 0.02), Vector3(-0.02, 2.2, 0), Vector3(0.05, 2.75, 0)], [0.15, 0.13, 0.12, 0.02], INK, 5)
	k.sliver(Vector3(0.02, 0.4, 0.14), Vector3(0.02, 1.6, 0.14), 0.05, Vector3.BACK)
	var a := Vector3(0.05, 2.3, 0.03)
	var f := 0.16 if blown else -0.10
	var cloth := [a, a + Vector3(0.45, 0.05 + f, 0.10), a + Vector3(0.85, -0.22 - f, 0.0), a + Vector3(1.30, -0.10 + f, 0.05)]
	k.strap(k.marks, cloth, [0.38, 0.34, 0.24, 0.0], 0.02, Vector3(0, 0.15, 1), Knife.TRIM)
	k.strap(k.dark, [a + Vector3(0, -0.02, -0.04), cloth[1] + Vector3(0, 0, -0.04), cloth[2] + Vector3(0, 0, -0.04), cloth[3] + Vector3(0.14, 0, -0.04)], [0.48, 0.44, 0.34, 0.02], 0.04, Vector3(0, 0.15, 1), INK)
	_skull(k, Vector3(0.02, 1.75, 0.16), Vector3(0.1, 0.1, 1), 0.20, false)


static func _stake_down(k: Knife) -> void:
	k.dark.tube([Vector3(0, 0, 0), Vector3(0.04, 0.5, 0.05), Vector3(0.2, 0.85, 0.1)], [0.15, 0.14, 0.02], INK, 5)
	k.dark.tube([Vector3(0.3, 0.14, 0.3), Vector3(1.0, 0.18, 0.6), Vector3(1.7, 0.10, 0.75)], [0.03, 0.13, 0.12], INK, 5)
	k.sliver(Vector3(0.5, 0.3, 0.45), Vector3(1.4, 0.3, 0.75), 0.05, Vector3(0, 1, 0.3))
	k.strap(k.marks, [Vector3(1.2, 0.2, 0.8), Vector3(1.5, 0.1, 1.15), Vector3(1.35, 0.06, 1.5)], [0.26, 0.24, 0.0], 0.02, Vector3(0, 1, 0.2), Knife.TRIM)


static func _candle(k: Knife, f: int) -> void:
	k.pale.tube([Vector3(0, -0.4, 0), Vector3(0.02, 0.0, 0), Vector3(-0.01, 0.40, 0)], [0.20, 0.15, 0.13], LINEN, 7)
	for q: Array in [[-0.10, 0.42, 0.55], [0.06, 0.35, 0.8]]:
		k.pale.tube([Vector3(q[0], q[1], 0.11), Vector3(q[0], q[1] - q[2], 0.14)], [0.05, 0.03], BONE, 4)
	if f < 0:
		k.dark.tube([Vector3(0, 0.4, 0), Vector3(0.05, 0.58, 0.0), Vector3(0.0, 0.66, 0)], [0.04, 0.035, 0.02], INK, 4)
		k.dark.tube([Vector3(0.02, 0.80, 0), Vector3(0.16, 0.95, 0), Vector3(0.0, 1.15, 0), Vector3(0.12, 1.38, 0), Vector3(0.0, 1.52, 0)], [0.02, 0.07, 0.08, 0.05, 0.01], INK, 5)
		return
	var sway: float = [-0.10, 0.12, 0.0][f]
	var tall: float = [0.85, 0.72, 1.0][f]
	k.strap(k.dark, [Vector3(0, 0.40, 0), Vector3(sway * 0.6, 0.60, 0), Vector3(-sway * 0.4, 0.40 + tall * 0.6, 0), Vector3(sway, 0.44 + tall, 0)], [0.09, 0.22, 0.17, 0.01], 0.12, Vector3(0, 0.2, 1), INK)
	k.strap(k.marks, [Vector3(0, 0.44, 0.09), Vector3(sway * 0.6, 0.60, 0.09), Vector3(-sway * 0.4, 0.40 + tall * 0.55, 0.09), Vector3(sway, 0.40 + tall * 0.9, 0.09)], [0.05, 0.16, 0.11, 0.0], 0.01, Vector3(0, 0.2, 1), RED)
	k.sliver(Vector3(0, 0.46, 0.13), Vector3(sway * 0.3, 0.84, 0.13), 0.07, Vector3(0, 0.2, 1))


## Over an Adult that has been given: a winding sheet with its ears through, and a
## candle stuck to its back with its own wax, so the file can be told from the heap.
static func _veil(k: Knife) -> void:
	# -Z is ahead, as for every rat.
	var h := Knife.Hide.new([Vector3(0, 0.30, 0.62), Vector3(0, 0.40, 0.30), Vector3(0, 0.42, -0.10), Vector3(0, 0.40, -0.45), Vector3(0, 0.30, -0.72)], [Vector2(0.10, 0.10), Vector2(0.34, 0.26), Vector2(0.36, 0.26), Vector2(0.25, 0.20), Vector2(0.06, 0.05)], 0.0, 2, func(u: float, a: float) -> float: return 1.0 + 0.10 * cos(a * 6.0), Vector3.UP)
	k.skin(k.pale, h, 10, LINEN)
	for c: Array in [[0.6, 0.5, 2.8, 0.35, 0.05], [0.5, -0.7, 2.2, -0.6, 0.06], [1.2, 0.0, 1.9, 0.1, 0.04]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], INK)
	for s: float in [-1.0, 1.0]:
		k.dark.gem(Vector3(s * 0.20, 0.58, -0.44), Vector3(s * 0.4, 0.8, 0.1).normalized(), 0.14, INK)
		k.marks.gem(Vector3(s * 0.10, 0.50, -0.64), Vector3(s * 0.3, 0.9, -0.2).normalized(), 0.06, RED)
	k.pale.tube([Vector3(0, 0.60, 0.10), Vector3(0.03, 1.35, 0.06)], [0.13, 0.10], BONE, 6)
	k.strap(k.dark, [Vector3(0.03, 1.35, 0.06), Vector3(0.10, 1.60, 0.06), Vector3(-0.04, 1.90, 0.06), Vector3(0.10, 2.25, 0.06)], [0.10, 0.24, 0.19, 0.01], 0.10, Vector3(0, 0.4, 1), INK)
	k.strap(k.marks, [Vector3(0.03, 1.40, 0.13), Vector3(0.09, 1.60, 0.13), Vector3(-0.02, 1.85, 0.13), Vector3(0.07, 2.10, 0.13)], [0.05, 0.17, 0.12, 0.0], 0.01, Vector3(0, 0.4, 1), RED)
	k.sliver(Vector3(0.03, 1.42, 0.18), Vector3(0.05, 1.82, 0.18), 0.07, Vector3(0, 0.4, 1))
