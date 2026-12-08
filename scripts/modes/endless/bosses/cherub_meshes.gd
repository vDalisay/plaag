extends RefCounted
## The Cherub (GLOSSARY): four faces on one neck, a man before, a lion on the right,
## an ox on the left and an eagle behind; four wings, two up behind the faces like
## flames and two wrapped down over the body; straight legs on calves' hooves; the
## hands of a man under the wings; and a sword of flame that turns every way.
## Cut with the Exterminators' knife (bosses/knife.gd) so preview.py can print it,
## but played in the Church's cast (church/cherub_cast.gd) in separate blocks: the
## body in its poses, each face in each of its states (up, low, out, and the lion's
## roar), the sword, the flame, the eagle's shadow and a furrow. The face cluster
## sits on the neck at anchor(); each face is placed round it with face_at().
## +Z is ahead, +X the figure's left, Y 0 the street.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const TRIM := Knife.TRIM
const RIM := 0.13
const FACES := ["man", "lion", "ox", "eagle"]
const STATES := ["up", "low", "out"]
## Where each face looks on the neck: the man ahead, the lion on its right (-X),
## the ox on its left, the eagle behind (Ezekiel 1:10).
const TURN := {"man": 0.0, "lion": -PI * 0.5, "ox": PI * 0.5, "eagle": PI}
## The faces look a little up out of the cluster, to the page; they are cut a size
## larger than the body's own hands would say, to be told apart from far off.
const TILT := 0.38
const FACE := 1.45
const LENS := [0.85, 0.95, 0.75, 0.75]
## The upper wings, from the shoulders: wrist, tip and the way the feathers fall at
## the root (left side; the right is mirrored).
const WING := [Vector3(1.75, 1.35, -0.75), Vector3(1.25, 3.35, -0.35), Vector3(0.85, -0.45, -0.25)]
## The lower wings, in the frame of the body: they cross over its front.
const CLOAK := [Vector3(1.25, -1.10, 0.55), Vector3(-0.20, -3.45, 0.85), Vector3(-0.25, -1.0, 0.30)]
const BODY := ["stand0", "stand1", "plough0", "plough1", "bow", "roar", "rise0", "rise1", "stoop", "name", "spent0", "spent1", "fall0", "fall1", "fall2", "fall3"]

## hip: its height; bend: loin, chest, shoulders and neck, degrees ahead; step;
## kneel; air: the legs hang; wing, cloak: as WING and CLOAK; right, left: the
## hands. turn, low, out and sword are only for the contact sheet.
const POSES := {
	"stand0": {"hip": 2.05, "bend": [0, 3, 5, 8], "step": 0.15, "right": Vector3(-1.30, 3.70, 1.05), "left": Vector3(1.30, 3.75, 1.0), "open": 0.85, "sword": true},
	"stand1": {"hip": 2.10, "bend": [0, 2, 3, 5], "step": 0.15, "wing": [Vector3(1.85, 1.50, -0.80), Vector3(1.40, 3.50, -0.40), Vector3(0.85, -0.40, -0.25)], "right": Vector3(-1.35, 3.90, 1.0), "left": Vector3(1.35, 3.85, 1.05), "open": 0.8, "sword": true},
	# The Ox at the plough: low, the neck down before it, the horns in the ground.
	"plough0": {"hip": 1.65, "bend": [58, 78, 100, 128], "step": 0.85, "wing": [Vector3(1.55, 1.05, -1.25), Vector3(1.25, 2.55, -2.55), Vector3(0.55, -0.55, -0.65)], "cloak": [Vector3(1.35, -0.55, -0.25), Vector3(0.55, -2.35, -0.85), Vector3(0.30, -1.0, -0.40)], "right": Vector3(-1.25, 2.55, -0.55), "left": Vector3(1.25, 2.40, -0.40), "open": 0.4, "turn": -PI * 0.5},
	"plough1": {"hip": 1.75, "bend": [56, 76, 98, 124], "step": -0.85, "wing": [Vector3(1.65, 1.25, -1.15), Vector3(1.40, 2.85, -2.35), Vector3(0.60, -0.50, -0.60)], "cloak": [Vector3(1.40, -0.50, -0.20), Vector3(0.65, -2.25, -0.80), Vector3(0.35, -1.0, -0.35)], "right": Vector3(-1.30, 2.70, -0.45), "left": Vector3(1.30, 2.55, -0.55), "open": 0.4, "turn": -PI * 0.5},
	# A face set down on the stones to be bitten; the wings open, as if asking.
	"bow": {"hip": 0.85, "kneel": true, "bend": [62, 92, 118, 152], "wing": [Vector3(1.95, 0.55, -0.45), Vector3(2.65, 1.85, 0.55), Vector3(0.75, -0.60, -0.10)], "cloak": [Vector3(1.55, -0.20, 0.45), Vector3(1.95, -1.70, 0.95), Vector3(0.45, -1.0, 0.20)], "right": Vector3(-1.25, 0.18, 2.35), "left": Vector3(1.25, 0.18, 2.40), "open": 0.9, "turn": -PI * 0.5, "low": "ox"},
	# The Lion roars: it rears, the wings thrown wide.
	"roar": {"hip": 2.15, "bend": [-6, -12, -16, -20], "step": 0.45, "wing": [Vector3(2.35, 0.95, -0.50), Vector3(3.35, 2.45, -0.20), Vector3(0.90, -0.20, -0.30)], "cloak": [Vector3(1.75, -0.50, 0.40), Vector3(2.15, -2.35, 0.55), Vector3(0.60, -1.0, 0.10)], "right": Vector3(-2.05, 3.30, 0.85), "left": Vector3(2.05, 3.30, 0.80), "open": 1.0, "turn": PI * 0.5, "roar": true},
	# The Eagle lifts it: all four wings beat.
	"rise0": {"hip": 2.05, "bend": [8, 10, 12, 18], "air": 1.0, "wing": [Vector3(1.60, 2.05, -0.40), Vector3(1.10, 4.05, 0.10), Vector3(0.80, 0.10, -0.30)], "cloak": [Vector3(1.90, -0.30, 0.0), Vector3(2.85, -1.30, -0.20), Vector3(0.50, -1.0, -0.30)], "right": Vector3(-1.05, 2.95, 0.65), "left": Vector3(1.05, 2.95, 0.60), "open": 0.3, "turn": -PI},
	"rise1": {"hip": 2.05, "bend": [10, 12, 14, 20], "air": 1.0, "wing": [Vector3(2.25, 0.40, -0.20), Vector3(3.45, -0.60, 0.40), Vector3(0.50, -0.90, -0.20)], "cloak": [Vector3(1.60, -1.20, 0.30), Vector3(2.05, -3.00, 0.40), Vector3(0.35, -1.0, -0.10)], "right": Vector3(-1.10, 2.80, 0.70), "left": Vector3(1.10, 2.80, 0.70), "open": 0.3, "turn": -PI},
	"stoop": {"hip": 2.05, "bend": [30, 45, 60, 80], "air": 1.0, "wing": [Vector3(1.50, 0.80, -1.40), Vector3(1.20, 1.40, -3.20), Vector3(0.40, -0.20, -1.0)], "cloak": [Vector3(1.20, -0.80, -0.60), Vector3(1.00, -2.60, -1.40), Vector3(0.30, -0.60, -1.0)], "right": Vector3(-0.75, 2.70, 2.10), "left": Vector3(0.75, 2.70, 2.10), "open": 0.15, "turn": -PI},
	# The Man names the Lead Rat.
	"name": {"hip": 2.05, "bend": [0, 4, 8, 10], "step": 0.3, "right": Vector3(-0.55, 4.55, 2.95), "left": Vector3(1.25, 3.60, 0.90), "open": 0.15},
	# Spent, every face on the ground.
	"spent0": {"hip": 0.95, "kneel": true, "bend": [30, 52, 74, 104], "wing": [Vector3(1.65, -0.45, -0.30), Vector3(2.05, -1.95, 0.60), Vector3(0.50, -1.0, 0.20)], "cloak": [Vector3(1.35, -0.80, 0.60), Vector3(1.85, -1.95, 1.0), Vector3(0.30, -1.0, 0.30)], "right": Vector3(-1.20, 0.16, 1.65), "left": Vector3(1.10, 0.16, 1.75), "open": 0.6},
	"spent1": {"hip": 0.90, "kneel": true, "bend": [34, 58, 82, 112], "wing": [Vector3(1.70, -0.60, -0.25), Vector3(2.15, -2.05, 0.70), Vector3(0.45, -1.0, 0.25)], "cloak": [Vector3(1.40, -0.85, 0.65), Vector3(1.90, -2.0, 1.05), Vector3(0.30, -1.0, 0.30)], "right": Vector3(-1.25, 0.16, 1.70), "left": Vector3(1.15, 0.16, 1.80), "open": 0.6},
	# The last fall: it rears, sinks, goes over, and lies with its wings out.
	"fall0": {"hip": 2.15, "bend": [-10, -18, -26, -34], "step": 0.4, "wing": [Vector3(2.0, 1.65, -0.40), Vector3(2.25, 3.65, -0.30), Vector3(0.80, -0.30, -0.30)], "cloak": [Vector3(1.75, -0.40, 0.30), Vector3(2.25, -2.10, 0.40), Vector3(0.60, -1.0, 0.0)], "right": Vector3(-1.85, 4.40, 0.40), "left": Vector3(1.85, 4.35, 0.35), "open": 1.0},
	"fall1": {"hip": 1.0, "kneel": true, "bend": [10, 20, 32, 52], "wing": [Vector3(2.05, 0.0, -0.30), Vector3(2.85, -1.05, 0.20), Vector3(0.60, -1.0, -0.10)], "cloak": [Vector3(1.55, -0.70, 0.50), Vector3(2.0, -2.20, 0.80), Vector3(0.40, -1.0, 0.20)], "right": Vector3(-1.60, 1.40, 0.90), "left": Vector3(1.60, 1.30, 0.95), "open": 0.9},
	"fall2": {"hip": 0.70, "kneel": true, "bend": [70, 95, 120, 150], "wing": [Vector3(2.30, -0.80, -0.20), Vector3(3.60, -1.45, 0.50), Vector3(0.70, -0.50, -0.30)], "cloak": [Vector3(1.60, -0.40, 0.40), Vector3(2.30, -1.60, 0.90), Vector3(0.50, -1.0, 0.20)], "right": Vector3(-1.50, 0.15, 2.10), "left": Vector3(1.55, 0.15, 2.0), "open": 1.0},
	"fall3": {"hip": 0.45, "kneel": true, "bend": [90, 95, 100, 104], "wing": [Vector3(2.45, -0.25, 0.0), Vector3(3.95, -0.22, 0.85), Vector3(0.70, -0.10, -0.70)], "cloak": [Vector3(1.70, -0.20, 0.30), Vector3(2.60, -1.40, 0.30), Vector3(0.60, -1.0, 0.0)], "right": Vector3(-1.70, 0.12, 2.60), "left": Vector3(1.75, 0.12, 2.50), "open": 1.0},
	# For the contact sheet only: the faces, the sword and the kit, larger.
	"f_man": {"show": "face", "kind": "man"},
	"f_lion": {"show": "face", "kind": "lion"},
	"f_ox": {"show": "face", "kind": "ox"},
	"f_eagle": {"show": "face", "kind": "eagle"},
	"k_sword": {"show": "sword"},
	"k_flame": {"show": "flame"},
	"k_shadow": {"show": "shadow"},
	"k_furrow": {"show": "furrow"},
}


# ------------------------------------------------------------------ frames
static func spine_of(p: Dictionary) -> Array:
	return Knife.spine(Vector3(0, float(p.get("hip", 2.05)), float(p.get("fore", 0.0))), LENS, p.bend)


static func _fwd(d: Vector3) -> Vector3:
	var f := Vector3.BACK - d * d.z
	if f.length_squared() < 0.01:
		f = Vector3.UP - d * d.y
	return f.normalized()


## The body's own frame at the chest: x left, y up the body, z ahead of it.
static func _torso(pts: Array) -> Basis:
	var low: Vector3 = pts[1]
	var high: Vector3 = pts[3]
	var up := (high - low).normalized()
	var f := _fwd(up)
	return Basis(up.cross(f), up, f)


## The cluster's frame: origin in the middle of the neck's top, y up the neck, z
## where the face set ahead looks.
static func anchor(name: String) -> Transform3D:
	return anchor_of(POSES[name])


static func anchor_of(p: Dictionary) -> Transform3D:
	var pts: Array = spine_of(p)
	var top: Vector3 = pts[4]
	var sh: Vector3 = pts[3]
	var d := (top - sh).normalized()
	var f := _fwd(d)
	return Transform3D(Basis(d.cross(f), d, f), top + d * 0.22)


## Where a face sits on the cluster, turned `turn` round the neck, `droop` when it
## has been put out and hangs.
static func face_at(cluster: Transform3D, turn: float, tilt: float, droop: float) -> Transform3D:
	var spin := Basis(Vector3.UP, turn)
	var b: Basis = cluster.basis * spin * Basis(Vector3.RIGHT, droop - tilt)
	return Transform3D(Basis(b.x * FACE, b.y * FACE, b.z * FACE), cluster.origin + cluster.basis * (spin * Vector3(0.0, 0.12 - 0.60 * droop, 0.46 + 0.10 * droop)))


static func _even(n: int, w: float) -> Array:
	var out := []
	for i in n:
		out.append(w)
	return out


static func _along(path: Array, t: float) -> Vector3:
	var v := clampf(t, 0.0, 1.0) * float(path.size() - 1)
	var i := mini(int(v), path.size() - 2)
	var a: Vector3 = path[i]
	var b: Vector3 = path[i + 1]
	return a.lerp(b, v - float(i))


# ------------------------------------------------------------------ the body
static func body(name: String) -> Knife:
	var k := Knife.new()
	_body(k, POSES[name])
	return k


static func _body(k: Knife, p: Dictionary) -> void:
	var pts: Array = spine_of(p)
	var hip: Vector3 = pts[0]
	var sh: Vector3 = pts[3]
	var top: Vector3 = pts[4]
	var kneel: bool = p.get("kneel", false)
	var tf := _torso(pts)
	var hem := hip + Vector3(0, -minf(1.05, hip.y - 0.40), -0.12)
	if kneel:
		hem = hip + Vector3(0, -0.45, -0.40)
	var h := Knife.Hide.new([hem, hip, pts[1], pts[2], sh, top], [Vector2(0.80, 0.62), Vector2(0.72, 0.56), Vector2(0.80, 0.60), Vector2(1.04, 0.70), Vector2(1.20, 0.74), Vector2(0.46, 0.42)], 0.0, 3)
	k.skin(k.dark, h, 18, INK)
	# What light the body has is high on the chest, under the wings.
	k.gouge(h, Vector2(3.55, 0.95), Vector2(4.35, 0.55), 0.10, BONE)
	k.gouge(h, Vector2(3.35, -0.85), Vector2(4.25, -0.45), 0.09, BONE)
	_legs(k, p, hip)
	# The neck, and the capital the faces are set round, with its torc.
	var d := (top - sh).normalized()
	var f := _fwd(d)
	var x := d.cross(f)
	k.dark.tube([sh + d * 0.25, top, top + d * 0.44], [0.50, 0.44, 0.40], INK, 10)
	var ring: Array = []
	for i in 13:
		var a := TAU * float(i) / 12.0
		ring.append(top + d * 0.04 + (x * cos(a) + f * sin(a)) * 0.50)
	k.pale.tube(ring, _even(13, 0.075), BONE, 5)
	k.marks.gem(top + d * 0.04 + f * 0.57, f, 0.17, TRIM)
	_arms(k, p, sh, tf)
	var wing: Array = p.get("wing", WING)
	var cloak: Array = p.get("cloak", CLOAK)
	for s: float in [-1.0, 1.0]:
		var m := Vector3(s, 1.0, 1.0)
		var cw: Vector3 = cloak[0]
		var ct: Vector3 = cloak[1]
		var ctr: Vector3 = cloak[2]
		_wing(k, sh + tf * Vector3(s * 0.72, -0.28, 0.22), sh + tf * (cw * m), sh + tf * (ct * m + Vector3(0, 0, 0.07 * s)), (tf * (ctr * m)).normalized(), 1.55, 8, 0.4)
		var w1: Vector3 = wing[0]
		var w2: Vector3 = wing[1]
		var wtr: Vector3 = wing[2]
		_wing(k, sh + Vector3(s * 0.52, -0.05, -0.42), sh + w1 * m, sh + w2 * m, (wtr * m).normalized(), 2.0, 9, 1.0)


static func _legs(k: Knife, p: Dictionary, hip: Vector3) -> void:
	var kneel: bool = p.get("kneel", false)
	var air: float = p.get("air", 0.0)
	var step: float = p.get("step", 0.1)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.36, -0.10, 0.0)
		var foot := Vector3(s * 0.46, 0.12, hip.z * 0.4 + step * s)
		var knee := top.lerp(foot, 0.5)
		if kneel:
			knee = Vector3(s * 0.52, 0.30, hip.z + 0.80)
			foot = Vector3(s * 0.56, 0.16, hip.z - 0.60)
			k.dark.tube([top, knee], [0.38, 0.32], INK, 8)
			k.dark.tube([knee, foot], [0.30, 0.20], INK, 8)
			_hoof(k, foot, s, Vector3(0, 0.3, -1.0).normalized())
			continue
		if air > 0.0:
			foot = top + Vector3(s * 0.14, -1.55, -0.45 + 0.30 * s * step)
			knee = top.lerp(foot, 0.5) + Vector3(0, 0, 0.10)
		# Their legs were straight.
		k.dark.tube([top, knee, foot + Vector3(0, 0.14, 0)], [0.38, 0.30, 0.22], INK, 8)
		_hoof(k, foot, s, Vector3.BACK)


## A calf's hoof, cloven, its horn burnished.
static func _hoof(k: Knife, at: Vector3, s: float, ahead: Vector3) -> void:
	for t: float in [-1.0, 1.0]:
		var toe := at + Vector3(t * 0.11, -0.03, 0.0)
		k.dark.tube([toe - ahead * 0.12 + Vector3(0, 0.12, 0), toe + ahead * 0.10 + Vector3(0, 0.02, 0), toe + ahead * 0.30 + Vector3(t * 0.03, -0.05, 0)], [0.15, 0.13, 0.04], DARK, 6)
	k.sliver(at + Vector3(s * 0.13, 0.16, 0.0), at + ahead * 0.26 + Vector3(s * 0.10, -0.02, 0.0), 0.09, Vector3(s * 0.6, 0.6, 0.5).normalized())


## The hands of a man, under the wings.
static func _arms(k: Knife, p: Dictionary, sh: Vector3, tf: Basis) -> void:
	for s: float in [-1.0, 1.0]:
		var from_at := sh + tf * Vector3(s * 0.88, -0.22, 0.05)
		var to: Vector3 = p.get("left" if s > 0.0 else "right", Vector3(s * 1.2, 3.6, 1.0))
		var bend := (tf * Vector3(s * 0.8, -0.5, -0.3)).normalized()
		var elbow := k.limb(k.dark, from_at, to, Vector2(1.25, 1.2), bend, [0.32, 0.28, 0.24, 0.22, 0.16], INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		if up.length_squared() < 0.01:
			up = Vector3.BACK
		up = up.normalized()
		var top := Vector3.UP - (elbow - from_at).normalized() * (elbow - from_at).normalized().y
		if top.length_squared() < 0.01:
			top = Vector3.BACK
		top = top.normalized()
		k.sliver(from_at.lerp(elbow, 0.15) + top * 0.27, from_at.lerp(elbow, 0.92) + top * 0.21, 0.09, top)
		k.hand(k.pale, to, way, up, 0.95, float(p.get("open", 0.7)), LINEN, 0.45, s)


## A wing: its arm from `root` by `wrist` to `tip`; the feathers fall from it the
## way `trail` goes at the root and run on past the tip at the end. Two rows, the
## coverts over the flights; the light on some of their upper edges.
static func _wing(k: Knife, root: Vector3, wrist: Vector3, tip: Vector3, trail: Vector3, long: float, n: int, lit: float) -> void:
	var arm: Array = Knife.curve([root, wrist, tip], 4)
	k.dark.tube(arm, Knife.taper(0.22, 0.06, arm.size(), 0.05), INK, 6)
	var beyond := (tip - wrist).normalized()
	var plane := (wrist - root).cross(tip - wrist)
	if plane.length_squared() < 0.0001:
		plane = trail.cross(beyond)
	plane = plane.normalized()
	# The vane: one black sheet from the arm out to where the flights part, so the
	# wing is one mass with a torn edge, not a fan of sticks.
	var last_a := Vector3.ZERO
	var last_b := Vector3.ZERO
	for i in 13:
		var t := float(i) / 12.0
		var at := _along(arm, t)
		var way := trail.lerp(beyond, pow(t, 1.7)).normalized()
		var reach := long * (0.48 + 0.52 * t) * 0.72 * (1.0 - 0.6 * smoothstep(0.86, 1.0, t))
		var out_at := at + way * reach
		if i > 0:
			for side: float in [-1.0, 1.0]:
				k.dark.quad(last_a, at, out_at, last_b, INK, (last_a + out_at) * 0.5 - plane * (0.3 * side))
		last_a = at
		last_b = out_at
	for row in 2:
		var count := n if row == 0 else n - 2
		for i in count:
			var t := (float(i) + 0.35 + 0.5 * float(row)) / float(count)
			t = minf(t, 0.98)
			var at := _along(arm, t)
			var way := trail.lerp(beyond, pow(t, 1.7)).normalized()
			var across := plane.cross(way)
			if across.length_squared() < 0.01:
				across = _along(arm, minf(1.0, t + 0.05)) - _along(arm, maxf(0.0, t - 0.05))
			var length := long * (0.48 + 0.52 * t) * (1.0 - 0.12 * float((i * 5) % 3)) * (1.0 if row == 0 else 0.55)
			var width := (0.40 if row == 0 else 0.36) * (0.8 + 0.4 * t)
			var shine := (row == 0 and (i % 2 == 0 or t > 0.8) and lit > 0.5) or (row == 1 and i % 3 == 1)
			_feather(k, at + plane * (0.05 * float(row)), way, across.normalized(), length, width, shine)
	# The leading edge of it catches the light, from the wrist out.
	k.sliver(_along(arm, 0.42) + Vector3(0, 0.12, 0), _along(arm, 0.90) + Vector3(0, 0.08, 0), 0.085, (plane + Vector3(0, 0.6, 0.6)).normalized())


static func _feather(k: Knife, root: Vector3, way: Vector3, across: Vector3, length: float, width: float, lit: bool) -> void:
	var xf := Knife.set_to(root, way, across)
	var w := width
	var line := [Vector2(-0.45 * w, -0.05), Vector2(0.42 * w, -0.05), Vector2(0.62 * w, 0.42 * length), Vector2(0.38 * w, 0.84 * length), Vector2(0.06 * w, length), Vector2(-0.30 * w, 0.80 * length), Vector2(-0.52 * w, 0.36 * length)]
	k.plate(k.dark, line, xf, 0.05, INK)
	if lit:
		for z: float in [0.035, -0.035]:
			k.sliver(xf * Vector3(0.40 * w, 0.10 * length, z), xf * Vector3(0.20 * w, 0.84 * length, z), 0.10, xf.basis.z * signf(z))


# ------------------------------------------------------------------ the four faces
## One face at `xf` (origin on the capital, +Z where it looks). state: "up" (its
## eyes cut narrow), "low" (set down to be bitten, the eyes wide), "out" (dark, the
## eyes gone), and for the lion "roar".
static func face(k: Knife, kind: String, state: String, xf: Transform3D) -> void:
	if kind == "ox":
		_ox(k, state, xf)
	elif kind == "lion":
		_lion(k, state, xf)
	elif kind == "eagle":
		_eagle(k, state, xf)
	else:
		_man(k, state, xf)


static func _skull(k: Knife, xf: Transform3D, pts: Array, sizes: Array) -> Knife.Hide:
	var at: Array = []
	for q: Vector3 in pts:
		at.append(xf * q)
	var h := Knife.Hide.new(at, sizes, 0.0, 3, Callable(), xf.basis * Vector3.UP)
	k.skin(k.dark, h, 14, INK)
	return h


static func _eyes(k: Knife, xf: Transform3D, state: String, at: Vector3, out_dir: Vector3, size: float) -> void:
	for s: float in [-1.0, 1.0]:
		var c: Vector3 = xf * Vector3(at.x * s, at.y, at.z)
		var n: Vector3 = (xf.basis * Vector3(out_dir.x * s, out_dir.y, out_dir.z)).normalized()
		if state == "out":
			# Bitten out: a hollow, and the light gone from round it.
			k.dark.gem(c + n * 0.02, n, size * 1.15, INK)
		elif state == "low":
			k.pale.gem(c + n * 0.03, n, size * 1.75, BONE)
			k.marks.gem(c + n * 0.10, n, size * 0.95, TRIM)
			k.marks.gem(c + n * 0.14, n, size * 0.36, INK)
		else:
			var across: Vector3 = (xf.basis * Vector3(1.0, 0.25 * s, 0.0)).normalized()
			k.sliver(c - across * size + n * 0.02, c + across * size + n * 0.02, size * 0.72, n)


## A lock of hair, a tongue of mane or beard: a black blade, its light on one edge.
static func _lock(k: Knife, xf: Transform3D, root: Vector3, way: Vector3, length: float, width: float, lit: bool) -> void:
	var across := way.cross(Vector3.BACK)
	if across.length_squared() < 0.01:
		across = Vector3.RIGHT
	var txf := Knife.set_to(xf * root, xf.basis * way, xf.basis * across.normalized())
	k.plate(k.dark, [Vector2(-width, 0.0), Vector2(width, 0.0), Vector2(width * 0.5, length * 0.6), Vector2(0.02, length), Vector2(-width * 0.6, length * 0.55)], txf, 0.05, INK)
	if lit:
		k.sliver(txf * Vector3(width * 0.3, 0.06, 0.035), txf * Vector3(0.0, length * 0.8, 0.035), 0.09, txf.basis.z)


## The ox: a broad head, a blaze, and the horns, which are what is seen of it.
static func _ox(k: Knife, state: String, xf: Transform3D) -> void:
	var dead := state == "out"
	var h := _skull(k, xf, [Vector3(0, 0.04, -0.06), Vector3(0, 0.08, 0.22), Vector3(0, 0.0, 0.50), Vector3(0, -0.12, 0.76), Vector3(0, -0.18, 0.92)], [Vector2(0.30, 0.28), Vector2(0.36, 0.32), Vector2(0.31, 0.28), Vector2(0.27, 0.21), Vector2(0.27, 0.16)])
	if not dead:
		k.gouge(h, Vector2(0.8, 0.0), Vector2(3.5, 0.10), 0.12, BONE)
	for s: float in [-1.0, 1.0]:
		var horn: Array = []
		for q: Vector3 in [Vector3(0.24, 0.20, 0.20), Vector3(0.52, 0.30, 0.15), Vector3(0.70, 0.56, 0.20), Vector3(0.66, 0.88, 0.36), Vector3(0.48, 1.04, 0.52)]:
			horn.append(xf * Vector3(q.x * s, q.y, q.z))
		k.whip(k.dark if dead else k.pale, horn, 0.13, 0.016, GREY if dead else BONE, 6)
		# An ear under the horn.
		k.plate(k.dark, [Vector2(0.0, 0.0), Vector2(0.10, 0.20), Vector2(0.02, 0.34), Vector2(-0.10, 0.18)], Knife.set_to(xf * Vector3(0.30 * s, 0.06, 0.14), xf.basis * Vector3(s, -0.35, -0.25).normalized(), xf.basis * Vector3.BACK), 0.05, INK)
		if not dead:
			# The nostrils, wet.
			k.sliver(xf * Vector3(0.08 * s, -0.12, 1.02), xf * Vector3(0.18 * s, -0.22, 0.97), 0.09, xf.basis * Vector3(0.3 * s, 0.0, 1.0).normalized())
	# The curls between the horns.
	for i in 4:
		var x := (float(i) - 1.5) * 0.10
		_lock(k, xf, Vector3(x, 0.30, 0.22), Vector3(x * 0.6, 0.25, 1.0).normalized(), 0.30 + 0.06 * float(i % 2), 0.08, not dead and i == 1)
	_eyes(k, xf, state, Vector3(0.27, 0.12, 0.42), Vector3(1.0, 0.35, 0.45), 0.13)


## The lion: a round muzzle in a mane of tongues, none the length of the next.
static func _lion(k: Knife, state: String, xf: Transform3D) -> void:
	var dead := state == "out"
	var roar := state == "roar"
	var h := _skull(k, xf, [Vector3(0, 0.0, -0.05), Vector3(0, 0.04, 0.22), Vector3(0, -0.01, 0.46), Vector3(0, -0.10, 0.66), Vector3(0, -0.13, 0.76)], [Vector2(0.32, 0.32), Vector2(0.34, 0.34), Vector2(0.27, 0.27), Vector2(0.19, 0.17), Vector2(0.15, 0.12)])
	for i in 15:
		var a := TAU * (float(i) + 0.3 * sin(float(i) * 2.3)) / 15.0
		var radial := Vector3(cos(a), sin(a) * 0.92 + 0.06, -0.32).normalized()
		var tangent := Vector3(-sin(a), cos(a), 0.0)
		var root := Vector3(cos(a) * 0.26, sin(a) * 0.26 + 0.03, 0.14)
		var length := 0.40 + 0.22 * float((i * 7) % 5) / 4.0
		var txf := Knife.set_to(xf * root, xf.basis * radial, xf.basis * tangent)
		var wd := 0.17
		var bend := 0.05 * float((i % 3) - 1)
		k.plate(k.dark, [Vector2(-wd, 0.0), Vector2(wd, 0.0), Vector2(wd * 0.45 + bend, length * 0.62), Vector2(bend * 2.0, length), Vector2(-wd * 0.55 + bend, length * 0.5)], txf, 0.05, INK)
		if not dead and i % 3 == 0:
			k.sliver(txf * Vector3(wd * 0.35, 0.08, 0.035), txf * Vector3(bend * 1.6, length * 0.86, 0.035), 0.09, txf.basis.z)
	if not dead:
		k.pale.gem(xf * Vector3(0, -0.03, 0.78), (xf.basis * Vector3(0, 0.4, 1.0)).normalized(), 0.10, BONE)
		k.gouge(h, Vector2(1.0, 0.0), Vector2(3.1, 0.0), 0.09, BONE)
	for s: float in [-1.0, 1.0]:
		k.dark.tube([xf * Vector3(0.05 * s, 0.20, 0.42), xf * Vector3(0.21 * s, 0.22, 0.38), xf * Vector3(0.30 * s, 0.16, 0.26)], [0.06, 0.07, 0.04], INK, 5)
	if roar:
		# The jaw down; inside it is the enemy's.
		k.dark.tube([xf * Vector3(0, -0.16, 0.24), xf * Vector3(0, -0.42, 0.48), xf * Vector3(0, -0.55, 0.60)], [0.18, 0.14, 0.08], INK, 7)
		k.plate(k.pale, [Vector2(-0.15, 0.0), Vector2(0.15, 0.0), Vector2(0.11, 0.34), Vector2(-0.11, 0.34)], Knife.set_to(xf * Vector3(0, -0.16, 0.40), (xf.basis * Vector3(0, -0.62, 0.78)).normalized(), xf.basis * Vector3.RIGHT), 0.04, TRIM)
		for s: float in [-1.0, 1.0]:
			var fang := xf * Vector3(0.09 * s, -0.13, 0.70)
			k.plate(k.pale, [Vector2(-0.04, 0.0), Vector2(0.04, 0.0), Vector2(0.0, 0.16)], Knife.set_to(fang, (xf.basis * Vector3(0, -1.0, 0.1)).normalized(), xf.basis * Vector3.RIGHT), 0.03, BONE)
			var low := xf * Vector3(0.07 * s, -0.48, 0.56)
			k.plate(k.pale, [Vector2(-0.035, 0.0), Vector2(0.035, 0.0), Vector2(0.0, 0.13)], Knife.set_to(low, (xf.basis * Vector3(0, 1.0, 0.25)).normalized(), xf.basis * Vector3.RIGHT), 0.03, BONE)
	elif not dead:
		k.sliver(xf * Vector3(-0.12, -0.17, 0.66), xf * Vector3(0.12, -0.17, 0.66), 0.08, xf.basis * Vector3.BACK, INK)
	_eyes(k, xf, state if not roar else "up", Vector3(0.17, 0.10, 0.50), Vector3(0.7, 0.30, 0.65), 0.12)


## The eagle: a black hooked bill with its ridge lit, under a heavy brow, and a
## crest that stands up off the crown like a crown.
static func _eagle(k: Knife, state: String, xf: Transform3D) -> void:
	var dead := state == "out"
	var h := _skull(k, xf, [Vector3(0, -0.02, -0.08), Vector3(0, 0.04, 0.14), Vector3(0, 0.03, 0.34), Vector3(0, 0.0, 0.42)], [Vector2(0.25, 0.27), Vector2(0.27, 0.28), Vector2(0.20, 0.19), Vector2(0.15, 0.13)])
	var beak: Array = []
	for q: Vector3 in [Vector3(0, 0.07, 0.32), Vector3(0, 0.08, 0.60), Vector3(0, 0.02, 0.84), Vector3(0, -0.16, 0.99), Vector3(0, -0.36, 0.94)]:
		beak.append(xf * q)
	k.whip(k.dark, beak, 0.19, 0.02, INK, 7)
	k.dark.tube([xf * Vector3(0, -0.07, 0.36), xf * Vector3(0, -0.12, 0.58), xf * Vector3(0, -0.15, 0.68)], [0.10, 0.07, 0.02], INK, 5)
	if not dead:
		# The ridge of the bill and its hook catch the light.
		k.sliver(xf * Vector3(0, 0.25, 0.38), xf * Vector3(0, 0.12, 0.92), 0.12, (xf.basis * Vector3(0, 1.0, 0.3)).normalized())
		k.sliver(xf * Vector3(0, -0.02, 1.0), xf * Vector3(0, -0.30, 0.99), 0.10, xf.basis * Vector3.BACK)
	for i in 7:
		var x := (float(i) - 3.0) / 3.0
		_feather(k, xf * Vector3(x * 0.20, 0.20 - 0.04 * absf(x), 0.10 - 0.08 * absf(x)), (xf.basis * Vector3(x * 0.9, 0.85, -0.75)).normalized(), (xf.basis * Vector3(1.0, -x * 0.6, 0.0)).normalized(), 0.62 + 0.14 * float(i % 2) - 0.12 * absf(x), 0.24, not dead and (i == 2 or i == 5))
	for i in 3:
		var x := (float(i) - 1.0) * 0.16
		_lock(k, xf, Vector3(x, -0.16, 0.06), Vector3(x * 0.9, -1.0, -0.35).normalized(), 0.38, 0.10, false)
	for s: float in [-1.0, 1.0]:
		k.dark.tube([xf * Vector3(0.04 * s, 0.21, 0.40), xf * Vector3(0.19 * s, 0.20, 0.34), xf * Vector3(0.29 * s, 0.10, 0.20)], [0.07, 0.09, 0.03], INK, 5)
		if not dead:
			k.sliver(xf * Vector3(0.22 * s, -0.02, 0.32), xf * Vector3(0.27 * s, -0.12, 0.08), 0.09, (xf.basis * Vector3(s, 0.0, 0.5)).normalized())
	if not dead:
		k.gouge(h, Vector2(0.3, 0.4), Vector2(2.2, 0.25), 0.09, BONE)
	_eyes(k, xf, state, Vector3(0.17, 0.08, 0.31), Vector3(1.0, 0.20, 0.50), 0.11)


## The man: grave, the hair long and straight, the beard forked; the face in the
## dark with the light cut down one side of it, brow, cheek and the bridge of the nose.
static func _man(k: Knife, state: String, xf: Transform3D) -> void:
	var dead := state == "out"
	_skull(k, xf, [Vector3(0, -0.06, -0.05), Vector3(0, 0.02, 0.16), Vector3(0, 0.0, 0.34), Vector3(0, -0.05, 0.42)], [Vector2(0.26, 0.36), Vector2(0.28, 0.38), Vector2(0.24, 0.33), Vector2(0.15, 0.20)])
	k.dark.tube([xf * Vector3(0, 0.14, -0.10), xf * Vector3(0, 0.30, 0.12), xf * Vector3(0, 0.26, 0.32)], [0.30, 0.27, 0.12], INK, 8)
	for i in 7:
		var x := (float(i) - 3.0) / 3.0
		_lock(k, xf, Vector3(x * 0.27, 0.26 - 0.10 * absf(x), 0.10 - 0.14 * absf(x)), Vector3(x * 0.22, -1.0, -0.28).normalized(), 0.78 + 0.14 * float(i % 2), 0.12, not dead and i == 1)
	# The beard: one long blade, forked at the end.
	var bxf := Knife.set_to(xf * Vector3(0, -0.22, 0.40), (xf.basis * Vector3(0, -1.0, 0.18)).normalized(), xf.basis * Vector3.RIGHT)
	k.plate(k.dark, [Vector2(-0.21, 0.0), Vector2(0.21, 0.0), Vector2(0.17, 0.52), Vector2(0.11, 0.88), Vector2(0.03, 0.64), Vector2(-0.05, 0.86), Vector2(-0.13, 0.52)], bxf, 0.08, INK)
	if not dead:
		k.sliver(bxf * Vector3(0.15, 0.06, 0.05), bxf * Vector3(0.10, 0.78, 0.05), 0.10, bxf.basis.z)
		k.sliver(bxf * Vector3(0.0, 0.10, 0.05), bxf * Vector3(-0.02, 0.50, 0.05), 0.08, bxf.basis.z)
		k.sliver(xf * Vector3(0.02, 0.17, 0.45), xf * Vector3(0.24, 0.12, 0.36), 0.10, (xf.basis * Vector3(0.3, 0.3, 1.0)).normalized())
		k.sliver(xf * Vector3(0.17, 0.02, 0.42), xf * Vector3(0.22, -0.18, 0.33), 0.10, (xf.basis * Vector3(0.7, 0.0, 1.0)).normalized())
		k.sliver(xf * Vector3(0.02, 0.12, 0.49), xf * Vector3(0.03, -0.08, 0.53), 0.09, xf.basis * Vector3.BACK)
	_eyes(k, xf, state, Vector3(0.11, 0.06, 0.44), Vector3(0.45, 0.15, 1.0), 0.10)

# ------------------------------------------------------------------ the sword and its fire
## A tongue of the enemy's fire: its ink with a bone heart, a black line round it.
static func _tongue(k: Knife, root: Vector3, along: Vector3, toward: Vector3, length: float, width: float, bend: float) -> void:
	var xf := Knife.set_to(root, along, toward)
	k.plate(k.pale, [Vector2(-width, 0.0), Vector2(width, 0.0), Vector2(width * 0.8 + bend * 0.2, length * 0.35), Vector2(width * 0.3 + bend * 0.6, length * 0.7), Vector2(bend, length), Vector2(-width * 0.2 + bend * 0.4, length * 0.6), Vector2(-width * 0.7 + bend * 0.1, length * 0.3)], xf, 0.05, TRIM)
	for z: float in [0.04, -0.04]:
		var heart := Knife.set_to(root + xf.basis.z * z, along, toward)
		k.plate(k.marks, [Vector2(-width * 0.38, length * 0.06), Vector2(width * 0.34, length * 0.06), Vector2(width * 0.14 + bend * 0.3, length * 0.38), Vector2(bend * 0.45, length * 0.56), Vector2(-width * 0.24 + bend * 0.15, length * 0.3)], heart, 0.02, BONE)


## The sword: grip at `xf`, the blade up its y, flat in its x; fire runs off both
## edges, never the same twice (`frame`).
static func sword(k: Knife, xf: Transform3D, frame: int) -> void:
	k.dark.tube([xf * Vector3(0, -0.50, 0), xf * Vector3(0, -0.40, 0), xf * Vector3(0, 0.0, 0)], [0.13, 0.08, 0.075], INK, 6)
	k.dark.tube([xf * Vector3(-0.58, 0.06, 0), xf * Vector3(0, 0.12, 0), xf * Vector3(0.58, 0.06, 0)], [0.05, 0.10, 0.05], INK, 6)
	k.plate(k.dark, [Vector2(-0.16, 0.10), Vector2(0.16, 0.10), Vector2(0.14, 3.0), Vector2(0.0, 3.60), Vector2(-0.14, 3.0)], xf, 0.07, INK)
	for z: float in [0.045, -0.045]:
		k.sliver(xf * Vector3(0.10, 0.30, z), xf * Vector3(0.05, 3.25, z), 0.09, xf.basis.z * signf(z))
	for i in 9:
		var y := 0.40 + 0.36 * float(i)
		for s: float in [-1.0, 1.0]:
			var length := 0.34 + 0.26 * float((i * 3 + frame * 2 + (1 if s > 0.0 else 0)) % 4) / 3.0
			_tongue(k, xf * Vector3(0.13 * s, y, 0), (xf.basis * Vector3(0.75 * s, 1.0, 0)).normalized(), xf.basis * Vector3(1, -0.75 * s, 0).normalized(), length, 0.12, 0.05 * s * float(frame - 1))
	_tongue(k, xf * Vector3(0, 3.5, 0), xf.basis * Vector3.UP, xf.basis * Vector3.RIGHT, 0.75 + 0.15 * float(frame), 0.14, 0.06 * float(frame - 1))


## Three tongues of it, standing on a black root: the ring of flame is made of these.
static func flame(k: Knife, frame: int, xf := Transform3D.IDENTITY) -> void:
	var lean: float = [0.0, 0.12, -0.10][frame % 3]
	var tall: Array = [[1.0, 1.45, 0.85], [1.2, 1.15, 1.0], [0.85, 1.35, 1.15]][frame % 3]
	for i in 3:
		var x := (float(i) - 1.0) * 0.32
		var h: float = tall[i]
		_tongue(k, xf * Vector3(x, 0.0, 0.0), (xf.basis * Vector3(x * 0.25 + lean, 1.0, 0.0)).normalized(), xf.basis * Vector3.RIGHT, h, 0.20 - 0.04 * absf(float(i) - 1.0), (0.12 if i == 1 else -0.08) + lean * 0.4)
	k.dark.tube([xf * Vector3(-0.52, 0.05, 0), xf * Vector3(0, 0.10, 0.05), xf * Vector3(0.52, 0.05, 0)], [0.10, 0.16, 0.10], INK, 5)


## The eagle's shadow, flat on the street where it will stoop: black, its edge and
## its flight feathers in the enemy's ink.
static func shadow(k: Knife) -> void:
	var half := [Vector2(0.0, 1.75), Vector2(0.22, 1.40), Vector2(0.42, 1.00), Vector2(1.30, 1.05), Vector2(2.30, 0.95), Vector2(3.15, 0.70), Vector2(3.30, 0.42), Vector2(2.95, 0.30), Vector2(3.10, 0.05), Vector2(2.70, -0.05), Vector2(2.80, -0.32), Vector2(2.30, -0.30), Vector2(2.25, -0.58), Vector2(1.70, -0.42), Vector2(1.20, -0.55), Vector2(0.55, -0.45), Vector2(0.62, -1.05), Vector2(0.48, -1.55), Vector2(0.18, -1.35), Vector2(0.0, -1.62)]
	var line := []
	for v: Vector2 in half:
		line.append(v)
	for i in range(half.size() - 2, 0, -1):
		var v: Vector2 = half[i]
		line.append(Vector2(-v.x, v.y))
	var flat := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3(0, 0.03, 0))
	k.plate(k.marks, line, flat, 0.02, TRIM, TRIM)
	var inner := []
	for v: Vector2 in line:
		inner.append(v * 0.86 + Vector2(0, 0.06))
	k.plate(k.marks, inner, Transform3D(flat.basis, Vector3(0, 0.06, 0)), 0.02, INK, INK)
	# The flight feathers, cut in the same ink.
	for s: float in [-1.0, 1.0]:
		for c: Array in [[2.55, 0.62, 2.95, 0.30], [2.25, 0.55, 2.55, -0.05], [1.90, 0.50, 2.05, -0.30], [1.45, 0.45, 1.45, -0.30]]:
			k.sliver(Vector3(float(c[0]) * s, 0.09, float(c[1])), Vector3(float(c[2]) * s, 0.09, float(c[3])), 0.12, Vector3.UP, TRIM)


## A stretch of furrow the ox has cut: the turned earth thrown up either side.
static func furrow(k: Knife) -> void:
	for s: float in [-1.0, 1.0]:
		var ridge: Array = []
		for i in 7:
			var z := -1.05 + 0.35 * float(i)
			ridge.append(Vector3(s * (0.48 + 0.05 * sin(float(i) * 2.1 + s)), 0.10 + 0.04 * float(i % 2), z))
		k.dark.tube(ridge, [0.16, 0.22, 0.18, 0.24, 0.17, 0.22, 0.16], DARK, 6)
		for i in 3:
			var z := -0.75 + 0.62 * float(i) + 0.1 * s
			k.dark.box(Vector3(s * (0.62 + 0.08 * float(i % 2)), 0.14, z), Vector3(0.22, 0.16, 0.26), Basis(Vector3.UP, 0.5 * s + float(i)), INK)
		k.sliver(Vector3(s * 0.42, 0.30, -0.85), Vector3(s * 0.46, 0.32, 0.55), 0.09, Vector3(s * 0.3, 1.0, 0.4).normalized())
	k.dark.tube([Vector3(0, 0.02, -1.05), Vector3(0, 0.0, 1.05)], [0.20, 0.20], INK, 4)


# ------------------------------------------------------------------ the contact sheet
## The whole figure in a pose, its faces turned as the pose says, for preview.py.
static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Dictionary = POSES[name]
	var show: String = p.get("show", "")
	if show == "face":
		var kind: String = p.get("kind", "man")
		for i in 3:
			face(k, kind, ["up", "low", "out"][i], Transform3D(Basis.IDENTITY, Vector3(-2.6 + 2.6 * float(i), 1.2, 0.0)))
		if kind == "lion":
			face(k, kind, "roar", Transform3D(Basis.IDENTITY, Vector3(0.0, 3.0, 0.0)))
		return k
	if show == "sword":
		sword(k, Transform3D(Basis.IDENTITY, Vector3(-1.5, 0.6, 0.0)), 0)
		sword(k, Transform3D(Basis(Vector3.BACK, -0.9), Vector3(1.2, 0.8, 0.0)), 2)
		return k
	if show == "flame":
		for i in 3:
			flame(k, i, Transform3D(Basis.IDENTITY, Vector3(-2.0 + 2.0 * float(i), 0.0, 0.0)))
		return k
	if show == "shadow":
		shadow(k)
		return k
	if show == "furrow":
		furrow(k)
		return k
	_body(k, p)
	var c := anchor_of(p)
	var turn: float = p.get("turn", 0.0)
	for kind: String in FACES:
		var state := "up"
		if p.get("low", "") == kind:
			state = "low"
		if p.get("roar", false) and kind == "lion":
			state = "roar"
		face(k, kind, state, face_at(c, float(TURN[kind]) + turn, TILT, 0.0))
	if p.get("sword", false):
		sword(k, Transform3D(Basis(Vector3.BACK, 0.5), Vector3(0.0, 2.55, 1.85)), 0)
	return k

