extends RefCounted
## The eight Finds, each cut as the thing it is and lying in the street, and the
## four drawings of the flash that takes one. Cut with the Exterminators' knife:
## `dark` is the black mass inside a bone line, `pale` is bone and linen inside an
## ink line, `marks` are the cuts and the red, printed flat. Metres, Y up, +Z
## towards the page, the street at Y 0, each about its own middle.
## Each Find has two drawings: lying, and lifted a hand's breadth and tipped (the
## nod, finds.gd). What stands upright leans back to the page, as figures do.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const WOOD := Knife.WOOD
const FUR := Knife.FUR
const RED := Knife.RED
## The bone line round the black, in metres; the ink line round the pale is half.
## Thinner than a figure's: these are things a metre long.
const RIM := 0.035
## The nod: a hand's breadth up, tipped a few degrees.
const RAISE := 0.12
const TIP := 0.14
const KINDS := ["knell", "censer", "hourglass", "rind", "tithe_purse", "plague_cart", "black_candle", "rat_bell"]
const FLASH := 4
## From the page: the eye of the 62 degree camera.
const EYE := Vector3(0.0, 0.883, 0.469)


## Every drawing there is: "<kind>/lie", "<kind>/lift", "flash/0".."flash/3".
static func names() -> Array[String]:
	var out: Array[String] = []
	for kind: String in KINDS:
		out.append(kind + "/lie")
		out.append(kind + "/lift")
	for n in FLASH:
		out.append("flash/%d" % n)
	return out


static func cut(name: String) -> Knife:
	var kind := name.get_slice("/", 0)
	var pose := name.get_slice("/", 1)
	if kind == "flash":
		return flash(int(pose))
	var k := Knife.new()
	if kind == "knell":
		knell(k)
	elif kind == "censer":
		censer(k)
	elif kind == "hourglass":
		hourglass(k)
	elif kind == "rind":
		rind(k)
	elif kind == "tithe_purse":
		tithe_purse(k)
	elif kind == "plague_cart":
		plague_cart(k)
	elif kind == "black_candle":
		black_candle(k)
	elif kind == "rat_bell":
		rat_bell(k)
	if pose == "lift":
		_lift(k)
	return k


## Raised a hand's breadth and tipped, every block alike.
static func _lift(k: Knife) -> void:
	var turn := Basis(Vector3(0.62, 0.0, 0.78).normalized(), TIP)
	for b: RefCounted in [k.dark, k.pale, k.marks]:
		var pts: PackedVector3Array = b.points
		for i in pts.size():
			pts[i] = turn * pts[i] + Vector3.UP * RAISE
		b.points = pts


## A flat shape lying in the plane of `xf`, facing its Z.
static func _flat(b: RefCounted, outline: Array, xf: Transform3D, ink: Color) -> void:
	var c := xf.origin
	var n := xf.basis.z
	for i in outline.size():
		var p: Vector2 = outline[i]
		var q: Vector2 = outline[(i + 1) % outline.size()]
		b.tri(c, xf * Vector3(p.x, p.y, 0.0), xf * Vector3(q.x, q.y, 0.0), ink, c - n)


## Short bone nicks across a rope or chain at the points given, slanted.
static func _nicks(k: Knife, path: Array, at: Array, width: float, up := 0.04) -> void:
	for i: int in at:
		var p: Vector3 = path[i]
		var q: Vector3 = path[mini(i + 1, path.size() - 1)]
		var across := (q - p).cross(Vector3.UP).normalized()
		k.sliver(p + Vector3.UP * up - across * width * 1.1, p.lerp(q, 0.7) + Vector3.UP * up + across * width * 1.1, width * 0.55, Vector3.UP)


## ------------------------------------------------------------------ Knell
## A passing bell fallen on its lip and shoulder, its mouth gaping at the page,
## the clapper rolled out of it like a tongue and the rope it tolled by trailing
## off along the stones. A crack runs up from the lip.
static func knell(k: Knife) -> void:
	var way := Vector3(0.50, 0.0, 0.86).normalized()
	var rise := 0.25
	var along := (way * cos(rise) + Vector3.UP * sin(rise)).normalized()
	var crown := Vector3(-0.10, 0.25, -0.28)
	var lengths := [0.0, 0.07, 0.25, 0.43, 0.57, 0.67, 0.75]
	var radii := [0.10, 0.215, 0.20, 0.215, 0.27, 0.355, 0.40]
	var pts := []
	for d: float in lengths:
		pts.append(crown + along * d)
	var h := Knife.Hide.new(pts, radii, 0.0, 3, func(u: float, a: float) -> float: return 1.0 + 0.03 * sin(a * 3.0 + u * 1.7), Vector3.UP)
	k.skin(k.dark, h, 18, INK, false)
	var top := crown - along * 0.05
	for i in 18:
		k.dark.tri(top, h.row(0, TAU * i / 18.0), h.row(0, TAU * (i + 1) / 18.0), INK, crown + along * 0.3)
	# Inside: the wall of the bell inked from the lip back to the dark of its
	# crown, and a spot of red low in the throat where the clapper hung.
	var deep := 4.4
	var mouth := h.middle(deep)
	var rows := [deep, 4.9, 5.4, 5.97]
	for i in 16:
		var a0 := TAU * i / 16.0
		var a1 := TAU * (i + 1) / 16.0
		k.marks.tri(mouth, h.at(deep, a0, -0.02), h.at(deep, a1, -0.02), INK, mouth - along)
		for r in rows.size() - 1:
			var u0: float = rows[r]
			var u1: float = rows[r + 1]
			k.marks.quad(h.at(u0, a0, -0.02), h.at(u0, a1, -0.02), h.at(u1, a1, -0.02), h.at(u1, a0, -0.02), INK,
				h.at((u0 + u1) * 0.5, (a0 + a1) * 0.5, 0.3))
	k.gouge(h, Vector2(4.5, PI - 0.35), Vector2(5.2, PI + 0.15), 0.05, RED, 0.08, -0.03)
	# The lip: a broken ring of bone round the mouth.
	for c: Array in [[-2.6, -1.35, 0.05], [-1.05, 0.55, 0.075], [0.8, 1.95, 0.055], [2.25, 2.9, 0.035]]:
		k.gouge(h, Vector2(5.9, c[0]), Vector2(5.93, c[1]), c[2], BONE, 0.0, 0.015)
	# Its bands, cut round where the camera sees them, never the whole way.
	k.gouge(h, Vector2(4.72, -0.6), Vector2(4.78, 0.95), 0.05)
	k.gouge(h, Vector2(4.8, 1.2), Vector2(4.74, 2.25), 0.035)
	k.gouge(h, Vector2(1.15, -0.25), Vector2(1.1, 1.45), 0.04)
	# Light along the top, longest where the waist turns to the sound bow.
	k.gouge(h, Vector2(1.7, 0.42), Vector2(4.45, 0.3), 0.06, BONE, 0.08)
	k.gouge(h, Vector2(5.0, 0.25), Vector2(5.75, 0.55), 0.05)
	# The crack: up from the lip, a kink, a short fork.
	k.gouge(h, Vector2(5.97, -0.30), Vector2(4.55, -0.02), 0.06, BONE, 0.10)
	k.gouge(h, Vector2(4.62, -0.04), Vector2(3.3, -0.40), 0.04, BONE, -0.06)
	k.gouge(h, Vector2(5.05, -0.16), Vector2(4.4, -0.75), 0.03)
	# The canons it hung by, and the rope off them along the stones.
	var side := along.cross(Vector3.UP).normalized()
	var loop := []
	for i in 7:
		var a := PI * i / 6.0
		loop.append(top - along * (0.02 + 0.10 * sin(a)) + side * 0.08 * cos(a) + Vector3.UP * 0.05 * sin(a))
	k.dark.tube(loop, [0.03, 0.034, 0.036, 0.036, 0.036, 0.034, 0.03], INK, 6)
	var rope := Knife.curve([loop[3], Vector3(-0.26, 0.12, -0.55), Vector3(-0.42, 0.04, -0.52), Vector3(-0.56, 0.035, -0.36), Vector3(-0.64, 0.03, -0.17)], 3)
	k.dark.tube(rope, Knife.taper(0.046, 0.036, rope.size()), INK, 6)
	_nicks(k, rope, [2, 4, 7, 9, 11], 0.04, 0.035)
	var end: Vector3 = rope[rope.size() - 1]
	for c: Array in [[-0.08, 0.06, 0.10], [0.02, 0.10, 0.12], [0.09, 0.03, 0.07]]:
		k.dark.tube([end, end + Vector3(float(c[0]) - 0.04, 0.0, float(c[1])), end + Vector3(float(c[0]) * 1.5 - 0.07, 0.0, float(c[2]) * 1.5)], [0.03, 0.02, 0.004], INK, 4)
	# The clapper, rolled out over the lip onto the stones.
	var ball := Vector3(-0.06, 0.09, 0.50)
	k.dark.tube([mouth - along * 0.22 + Vector3(0, -0.20, 0), h.at(5.9, PI) + Vector3(0, 0.02, 0), ball], [0.032, 0.03, 0.05], INK, 6)
	k.dark.tube([ball - Vector3(0.04, 0.0, -0.05), ball + Vector3(-0.02, 0.0, 0.04), ball + Vector3(-0.10, -0.01, 0.14), ball + Vector3(-0.16, -0.02, 0.17)], [0.06, 0.095, 0.075, 0.03], INK, 8)
	k.sliver(ball + Vector3(-0.08, 0.09, 0.02), ball + Vector3(-0.15, 0.06, 0.14), 0.04, EYE)


## ------------------------------------------------------------------ Censer
## A thurible set down hard: the lid knocked askew, one chain fallen in a heap
## behind it and the other run out to its ring, and out of the gap a black plume
## climbing and curling over, an ember leaking red.
static func censer(k: Knife) -> void:
	var lean := Basis(Vector3.RIGHT, -0.32)
	var at := Vector3(0.12, 0.0, 0.14)
	var put := func(v: Vector3) -> Vector3: return at + lean * v
	var ahead: Vector3 = lean * Vector3.BACK
	var bowl := Knife.Hide.new([put.call(Vector3(0, 0.0, 0)), put.call(Vector3(0, 0.06, 0)), put.call(Vector3(0, 0.12, 0)), put.call(Vector3(0, 0.23, 0)),
		put.call(Vector3(0, 0.32, 0)), put.call(Vector3(0, 0.35, 0))], [0.12, 0.055, 0.17, 0.265, 0.26, 0.275], 0.0, 3, Callable(), ahead)
	k.skin(k.dark, bowl, 16, INK)
	# The foot, and a broken band of light round the belly where it turns.
	k.gouge(bowl, Vector2(3.1, -1.75), Vector2(3.2, -0.35), 0.06)
	k.gouge(bowl, Vector2(3.05, 0.0), Vector2(3.15, 0.75), 0.04)
	k.gouge(bowl, Vector2(2.2, -1.25), Vector2(1.05, -0.55), 0.05, BONE, 0.1)
	k.gouge(bowl, Vector2(4.75, -1.55), Vector2(4.8, 0.2), 0.035, BONE, 0.0, 0.02)
	# The lid, knocked up on its left and slid right.
	var tilt := Basis(Vector3.BACK, -0.50)
	var hinge: Vector3 = put.call(Vector3(0.27, 0.35, 0.0))
	var lidput := func(v: Vector3) -> Vector3: return hinge + lean * (tilt * (v - Vector3(0.27, 0.0, 0.0)))
	var lid := Knife.Hide.new([lidput.call(Vector3(0.04, 0.0, 0)), lidput.call(Vector3(0.04, 0.03, 0)), lidput.call(Vector3(0.04, 0.10, 0)), lidput.call(Vector3(0.04, 0.17, 0)),
		lidput.call(Vector3(0.04, 0.22, 0)), lidput.call(Vector3(0.04, 0.25, 0)), lidput.call(Vector3(0.04, 0.29, 0)), lidput.call(Vector3(0.04, 0.33, 0))],
		[0.275, 0.265, 0.22, 0.14, 0.065, 0.05, 0.065, 0.01], 0.0, 3, Callable(), lean * (tilt * Vector3.BACK))
	k.skin(k.dark, lid, 16, INK)
	# One piercing shows the fire; light down the lid's left.
	k.gouge(lid, Vector2(0.9, 0.0), Vector2(2.4, 0.08), 0.04, RED)
	k.gouge(lid, Vector2(0.4, -1.3), Vector2(2.6, -0.95), 0.05, BONE, 0.08)
	k.sliver(lidput.call(Vector3(-0.01, 0.33, 0.04)), lidput.call(Vector3(0.05, 0.27, 0.08)), 0.035, ahead)
	# One chain down the far side and round in a heap on the stones behind.
	var heap := Vector3(-0.30, 0.03, -0.26)
	var coil := [put.call(Vector3(-0.25, 0.33, 0.04)), put.call(Vector3(-0.31, 0.14, 0.0)), Vector3(-0.22, 0.03, 0.02)]
	for i in 16:
		var a := 0.9 + TAU * 2.2 * i / 15.0
		var r := 0.19 - 0.10 * i / 15.0
		coil.append(heap + Vector3(cos(a) * r * 1.15, 0.012 * i, sin(a) * r * 0.8))
	var chain := Knife.curve(coil, 2)
	k.dark.tube(chain, Knife.taper(0.032, 0.03, chain.size()), INK, 5)
	_nicks(k, chain, [3, 6, 8, 13, 15, 20, 23, 27, 31, 34], 0.03, 0.03)
	# The other down the near side and out over the stones to its ring.
	var ring_at := Vector3(0.66, 0.03, 0.40)
	var other := Knife.curve([put.call(Vector3(0.24, 0.33, 0.08)), Vector3(0.38, 0.05, 0.28), Vector3(0.52, 0.03, 0.38), ring_at + Vector3(-0.07, 0, -0.01)], 3)
	k.dark.tube(other, Knife.taper(0.03, 0.028, other.size()), INK, 5)
	_nicks(k, other, [4, 6, 8], 0.028, 0.03)
	var ring := []
	for i in 10:
		var a := 0.5 + 5.2 * i / 9.0
		ring.append(ring_at + Vector3(cos(a) * 0.08, 0.0, sin(a) * 0.065))
	k.dark.tube(ring, Knife.taper(0.03, 0.03, ring.size()), INK, 5)
	# The plume: out of the gap, up a little and then off along the wind away
	# from the page, swelling and thinning as it goes, hooked over at its end;
	# a wisp torn off it, and one bone line round the back of the hook.
	var mouth: Vector3 = lidput.call(Vector3(-0.22, 0.02, 0.06))
	var plume := []
	for q: Vector3 in [Vector3(0.0, 0.0, 0.0), Vector3(-0.04, 0.10, -0.03), Vector3(0.0, 0.19, -0.11), Vector3(0.09, 0.25, -0.22), Vector3(0.11, 0.30, -0.34),
			Vector3(0.04, 0.34, -0.45), Vector3(0.07, 0.38, -0.57), Vector3(0.19, 0.41, -0.64), Vector3(0.27, 0.40, -0.57), Vector3(0.22, 0.38, -0.50)]:
		plume.append(mouth + q)
	var line := Knife.curve(plume, 2)
	var widths := [0.03, 0.05, 0.075, 0.07, 0.095, 0.11, 0.085, 0.10, 0.125, 0.10, 0.115, 0.12, 0.10, 0.11, 0.09, 0.07, 0.05, 0.035, 0.018]
	k.dark.tube(line, widths, INK, 7)
	var wisp := Knife.curve([plume[3], mouth + Vector3(-0.08, 0.30, -0.30), mouth + Vector3(-0.17, 0.34, -0.36), mouth + Vector3(-0.19, 0.36, -0.46)], 2)
	k.dark.tube(wisp, [0.04, 0.05, 0.045, 0.04, 0.03, 0.02, 0.006], INK, 6)
	k.sliver(plume[6] + Vector3(-0.08, 0.06, -0.02), plume[8] + Vector3(0.08, 0.06, -0.06), 0.05, EYE, BONE, Vector3(0.02, 0.04, -0.06))
	k.sliver(plume[2] + Vector3(-0.08, 0.04, 0.03), plume[4] + Vector3(-0.09, 0.05, 0.02), 0.035, EYE)
	# The ember leaking at the gap, black round red round a bone heart, and one
	# fallen on the stones.
	var gap: Vector3 = put.call(Vector3(-0.12, 0.37, 0.10))
	k.dark.tube([gap + Vector3(-0.07, 0.0, -0.01), gap + Vector3(0.0, 0.03, 0.0), gap + Vector3(0.08, 0.01, -0.01)], [0.04, 0.08, 0.035], INK, 6)
	k.marks.tube([gap + Vector3(-0.05, 0.01, 0.03), gap + Vector3(0.0, 0.04, 0.035), gap + Vector3(0.06, 0.02, 0.03)], [0.03, 0.055, 0.025], RED, 6)
	k.marks.gem(gap + Vector3(0.0, 0.07, 0.07), EYE, 0.022, BONE)
	var fell := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.26, 0.022, 0.46))
	_flat(k.marks, [Vector2(-0.07, -0.02), Vector2(-0.01, -0.07), Vector2(0.08, -0.02), Vector2(0.05, 0.06), Vector2(-0.05, 0.05)], fell, INK)
	_flat(k.marks, [Vector2(-0.04, -0.01), Vector2(0.0, -0.04), Vector2(0.05, -0.01), Vector2(0.03, 0.03), Vector2(-0.03, 0.03)], Transform3D(fell.basis, fell.origin + Vector3.UP * 0.004), RED)


## ------------------------------------------------------------------ Hourglass
## An hourglass in a turned frame, set down leaning: its sand stopped halfway
## through the fall, the upper glass cracked.
static func hourglass(k: Knife) -> void:
	var turn := Basis(Vector3.RIGHT, -0.46) * Basis(Vector3.BACK, 0.12)
	var at := Vector3(0.0, 0.0, 0.18)
	var put := func(v: Vector3) -> Vector3: return at + turn * v
	# The two plates, turned, black.
	for y0: float in [0.0, 0.84]:
		k.dark.tube([put.call(Vector3(0, y0, 0)), put.call(Vector3(0, y0 + 0.02, 0)), put.call(Vector3(0, y0 + 0.04, 0)), put.call(Vector3(0, y0 + 0.06, 0))],
			[0.21, 0.245, 0.235, 0.2], INK, 14)
	# Three posts, each turned with its own swellings.
	for c: Array in [[0.70, 0.0], [2.75, 0.4], [4.65, 0.8]]:
		var a: float = c[0]
		var spot := Vector3(cos(a) * 0.205, 0.0, sin(a) * 0.205)
		var path := []
		for y: float in [0.06, 0.14, 0.27, 0.45, 0.62, 0.75, 0.84]:
			path.append(put.call(spot + Vector3.UP * y))
		var swell: float = c[1]
		k.dark.tube(path, [0.028, 0.044 + 0.006 * swell, 0.022, 0.042 - 0.008 * swell, 0.023, 0.044, 0.029], INK, 7)
	# The glass: pale and inked round, so its waist reads between the posts; the
	# sand in it black.
	var ys := [0.062, 0.11, 0.23, 0.35, 0.425, 0.45, 0.475, 0.55, 0.67, 0.79, 0.838]
	var rs := [0.10, 0.17, 0.19, 0.15, 0.06, 0.03, 0.06, 0.15, 0.19, 0.17, 0.10]
	var mid := []
	for y: float in ys:
		mid.append(put.call(Vector3.UP * y))
	var glass := Knife.Hide.new(mid, rs, 0.0, 3, Callable(), turn * Vector3.BACK)
	# Lower: a heap risen past the middle of its bulb. Upper: what is left, sunk
	# into the neck.
	var sand := func(u: float, a: float) -> Color:
		var lower := u < 2.3 + 0.18 * sin(a * 2.0 + 0.7)
		var upper := u > 5.35 and u < 6.5 + 0.2 * sin(a * 3.0)
		return INK if lower or upper else LINEN
	k.skin(k.pale, glass, 18, sand)
	# The sand stopped in its fall: a thread from the neck, a gap, two grains.
	k.gouge(glass, Vector2(5.2, 0.0), Vector2(3.6, 0.05), 0.03, INK, 0.0, 0.01)
	k.marks.gem(glass.at(3.15, 0.08, 0.012), turn * Vector3.BACK, 0.026, INK)
	k.marks.gem(glass.at(2.75, -0.06, 0.012), turn * Vector3.BACK, 0.02, INK)
	# The shade of each bulb hatched down its right.
	k.gouge(glass, Vector2(2.6, 1.05), Vector2(4.1, 0.95), 0.03, INK, 0.08, 0.008)
	k.gouge(glass, Vector2(9.4, 1.0), Vector2(6.9, 1.15), 0.034, INK, -0.1, 0.008)
	k.gouge(glass, Vector2(8.7, 1.5), Vector2(7.5, 1.55), 0.024, INK, 0.0, 0.008)
	# The crack in the upper glass: a kink and a fork.
	k.gouge(glass, Vector2(9.6, -0.5), Vector2(8.6, -0.2), 0.04, INK, 0.06, 0.008)
	k.gouge(glass, Vector2(8.7, -0.22), Vector2(7.5, -0.6), 0.032, INK, -0.05, 0.008)
	k.gouge(glass, Vector2(8.95, -0.33), Vector2(8.3, -0.95), 0.022, INK, 0.0, 0.008)
	# Light on the plates' front edges, broken; a lathe nick on the near post.
	for y0: float in [0.0, 0.84]:
		var lit := []
		for i in 6:
			var a := 1.65 + (1.0 if y0 > 0.0 else 1.3) * i / 5.0
			lit.append(put.call(Vector3(cos(a) * 0.25, y0 + 0.035, sin(a) * 0.25)))
		k.sliver(lit[0], lit[5], 0.032 if y0 > 0.0 else 0.042, EYE, BONE, turn * Vector3(0.03, 0.0, 0.08))
	var near := Vector3(cos(0.7) * 0.205, 0.0, sin(0.7) * 0.205)
	k.sliver(put.call(near + Vector3(-0.045, 0.71, 0.03)), put.call(near + Vector3(-0.05, 0.50, 0.04)), 0.028, EYE)
	# A red cord tied round the post nearest the page.
	var post: Vector3 = put.call(near + Vector3.UP * 0.58)
	var knot := []
	for i in 9:
		var a := TAU * i / 8.0
		knot.append(post + turn * Vector3(cos(a) * 0.04, 0.012 * sin(a * 2.0), sin(a) * 0.04))
	k.marks.tube(knot, Knife.taper(0.018, 0.018, 9), RED, 4)
	var tag: Vector3 = post + turn * Vector3(0.03, 0.0, 0.05)
	k.marks.tube([tag, tag + turn * Vector3(0.06, -0.06, 0.03), tag + turn * Vector3(0.05, -0.15, 0.04)], [0.02, 0.016, 0.006], RED, 4)


## ------------------------------------------------------------------ Rind
## The heel of a black loaf gnawed to the crumb, three bites out of its edge and
## the teeth that took them scored white round each in pairs; beside it the curl
## of cheese rind the rats left.
static func rind(k: Knife) -> void:
	var turn := Basis(Vector3.UP, -0.55) * Basis(Vector3.BACK, 0.10)
	var at := Vector3(0.10, 0.0, -0.06)
	var put := func(v: Vector3) -> Vector3: return at + turn * v
	var xs := [-0.33, -0.30, -0.23, -0.13, 0.0, 0.12, 0.21, 0.25]
	var sizes := [Vector2(0.04, 0.03), Vector2(0.12, 0.10), Vector2(0.185, 0.16), Vector2(0.22, 0.195), Vector2(0.235, 0.205), Vector2(0.235, 0.2), Vector2(0.23, 0.19), Vector2(0.225, 0.18)]
	var mid := []
	for x: float in xs:
		mid.append(put.call(Vector3(x, 0.11, 0.0)))
	# Bites out of it: [u, a, how wide along, how wide round, how deep]. a 0 is
	# the top of the crust, PI/2 the side to the page.
	var bites := [[1.1, -0.95, 0.9, 0.62, 0.55], [4.6, -1.05, 0.75, 0.52, 0.45], [2.9, 1.15, 0.6, 0.42, 0.34]]
	var gnawed := func(u: float, a: float) -> float: return _bitten(bites, u, a)
	var shape := func(u: float, a: float) -> float: return (1.0 - 0.45 * pow(maxf(0.0, -cos(a)), 1.5)) * (1.0 - float(gnawed.call(u, a)))
	var crust := Knife.Hide.new(mid, sizes, 0.0, 3, shape, turn * Vector3.UP)
	var crumb := func(u: float, a: float) -> Color: return LINEN if float(gnawed.call(u, a)) > 0.16 else INK
	k.skin(k.dark, crust, 20, crumb, false)
	# The cut face, the crumb, holed.
	var face: Vector3 = crust.middle(7.0)
	for i in 20:
		k.pale.tri(face + turn * Vector3(0.01, 0, 0), crust.row(21, TAU * i / 20.0), crust.row(21, TAU * (i + 1) / 20.0), LINEN, face - turn * Vector3.RIGHT)
	for c: Array in [[0.06, 0.05, 0.035], [-0.08, 0.02, 0.028], [0.02, -0.05, 0.03], [-0.11, -0.04, 0.02], [0.12, -0.02, 0.022]]:
		k.marks.gem(face + turn * Vector3(0.015, float(c[1]), float(c[0])), turn * Vector3.RIGHT, c[2], DARK)
	# Pores in the bitten crumb.
	for c: Array in [[1.0, -0.8, 0.022], [1.4, -1.0, 0.016], [4.5, -0.95, 0.02], [2.9, 1.1, 0.016]]:
		k.marks.gem(crust.at(c[0], c[1], 0.008), crust.out(c[0], c[1]), c[2], DARK)
	# Light along the crust where it turns to the page, long, dying out.
	k.gouge(crust, Vector2(0.7, 0.45), Vector2(4.6, 0.3), 0.05, BONE, 0.1)
	k.gouge(crust, Vector2(5.4, 0.75), Vector2(6.6, 0.6), 0.04)
	# The teeth: incisor scores in pairs on the crust round each bite.
	for b: Array in bites:
		var bu: float = b[0]
		var ba: float = b[1]
		for t: float in [-0.8, -0.2, 0.45, 1.0]:
			var ring := Vector2(cos(t * 2.2), sin(t * 2.2))
			var foot := Vector2(bu + ring.x * float(b[2]) * 1.02, ba + ring.y * float(b[3]) * 1.02)
			var away := Vector2(ring.x * float(b[2]), ring.y * float(b[3])).normalized()
			var beside := Vector2(-away.y, away.x)
			for s: float in [-0.09, 0.09]:
				var p0 := foot + beside * s
				k.gouge(crust, p0, p0 + away * 0.42, 0.03, BONE, 0.0, 0.025)
	# The cheese rind: a curl lying flat on the stones, cheese up, its wax edge
	# black, one end gnawed ragged.
	var curl := []
	for i in 8:
		var a := 2.2 + 1.75 * i / 7.0
		curl.append(Vector3(-0.14 + cos(a) * 0.30, 0.02 + 0.006 * sin(i * 1.7), 0.08 + sin(a) * 0.24))
	var ws := [0.014, 0.05, 0.07, 0.078, 0.075, 0.065, 0.05, 0.036]
	k.strap(k.pale, curl, ws, 0.03, Vector3.UP, LINEN)
	var wax := []
	for i in curl.size():
		var p: Vector3 = curl[i]
		var o := Vector3(p.x + 0.14, 0.0, p.z - 0.08).normalized()
		wax.append(p + o * float(ws[i]) + Vector3.UP * 0.018)
	k.strap(k.marks, wax, [0.004, 0.011, 0.014, 0.015, 0.014, 0.013, 0.011, 0.008], 0.01, Vector3.UP, INK)
	var end: Vector3 = curl[curl.size() - 1]
	for c: Array in [[0.03, 0.02], [-0.005, 0.045], [-0.03, 0.02]]:
		k.marks.gem(end + Vector3(float(c[0]), 0.02, float(c[1])) * 0.9, Vector3.UP, 0.016, INK)
	# Red specks of mould by the cut, the plague in the bread: scattered, so they
	# never sit as an eye.
	for c: Array in [[5.5, 1.05, 0.024], [5.95, 1.35, 0.017], [6.35, 0.95, 0.014], [5.8, 0.7, 0.012]]:
		k.marks.gem(crust.at(c[0], c[1], 0.01), crust.out(c[0], c[1]), c[2], RED)


## How deep the bites go at (u, a): 0 whole, up to the bite's depth.
static func _bitten(bites: Array, u: float, a: float) -> float:
	var most := 0.0
	for b: Array in bites:
		var du := (u - float(b[0])) / float(b[2])
		var da := wrapf(a - float(b[1]), -PI, PI) / float(b[3])
		var d := du * du + da * da
		if d < 1.0:
			most = maxf(most, float(b[4]) * sqrt(1.0 - d))
	return most


## ------------------------------------------------------------------ Tithe Purse
## A church purse of black hide flopped on its side, its neck loose and its
## string undone, small bones and one coin struck with a red cross spilt out of it.
static func tithe_purse(k: Knife) -> void:
	var turn := Basis(Vector3.UP, -0.50)
	var at := Vector3(-0.14, 0.0, -0.02)
	var put := func(v: Vector3) -> Vector3: return at + turn * v
	var xs := [-0.42, -0.37, -0.22, -0.02, 0.12, 0.19, 0.25, 0.31]
	var sizes := [Vector2(0.05, 0.04), Vector2(0.17, 0.12), Vector2(0.23, 0.15), Vector2(0.19, 0.13), Vector2(0.10, 0.075), Vector2(0.06, 0.05), Vector2(0.10, 0.07), Vector2(0.16, 0.085)]
	var mid := []
	for x: float in xs:
		mid.append(put.call(Vector3(x, 0.14 - 0.06 * maxf(0.0, x - 0.08), 0.02 * sin(x * 9.0))))
	# Sagging where it lies; the frill at its mouth in uneven lobes.
	var shape := func(u: float, a: float) -> float: return (1.0 - 0.42 * pow(maxf(0.0, -cos(a)), 1.4)) * (1.0 + (0.26 * sin(a * 5.0 + 0.6) * clampf((u - 5.6) * 1.5, 0.0, 1.0) if u > 5.6 else 0.04 * sin(a * 3.0 + u)))
	var hide := Knife.Hide.new(mid, sizes, 0.0, 3, shape, turn * Vector3.UP)
	k.skin(k.dark, hide, 16, INK, false)
	var bottom: Vector3 = mid[0]
	for i in 16:
		k.dark.tri(bottom - turn * Vector3(0.02, 0, 0), hide.row(0, TAU * i / 16.0), hide.row(0, TAU * (i + 1) / 16.0), INK, bottom + turn * Vector3(0.1, 0, 0))
	# Its mouth, black inside, the frill lit along its upper hem.
	var lip: Vector3 = hide.middle(7.0)
	for i in 14:
		k.marks.tri(lip - turn * Vector3(0.03, 0, 0), lip.lerp(hide.at(7.0, TAU * i / 14.0), 0.85), lip.lerp(hide.at(7.0, TAU * (i + 1) / 14.0), 0.85), INK, lip - turn * Vector3(0.2, 0, 0))
	k.gouge(hide, Vector2(6.9, -1.7), Vector2(6.95, 0.5), 0.045, BONE, 0.0, 0.02)
	k.gouge(hide, Vector2(6.9, 0.9), Vector2(6.95, 1.8), 0.035, BONE, 0.0, 0.02)
	# Gathered at the neck: folds running back from it that catch the light.
	for c: Array in [[-0.9, 4.5, 3.0, 0.03], [0.15, 4.6, 2.6, 0.042], [1.05, 4.4, 3.3, 0.028]]:
		k.gouge(hide, Vector2(c[1], c[0]), Vector2(c[2], float(c[0]) * 1.3), c[3], BONE, 0.08)
	# Light where the hide turns to the page, short and broken.
	k.gouge(hide, Vector2(1.0, 1.25), Vector2(2.3, 1.15), 0.04, BONE, 0.06)
	# The string, undone: once round the neck and its two ends out on the stones.
	var neck := []
	for i in 10:
		var a := TAU * i / 9.0
		neck.append(hide.at(5.0, a, 0.02))
	k.dark.tube(neck, Knife.taper(0.022, 0.022, 10), FUR, 4)
	for c: Array in [[1.3, Vector3(0.16, 0.025, 0.24), Vector3(0.06, 0.02, 0.34)], [1.9, Vector3(0.10, 0.025, 0.20), Vector3(-0.04, 0.02, 0.24)]]:
		var tail := Knife.curve([hide.at(5.0, c[0], 0.02), put.call(c[1]), put.call(c[2])], 3)
		k.dark.tube(tail, Knife.taper(0.022, 0.014, tail.size()), FUR, 4)
	# What spilt: finger bones and the coin propped on them.
	var spill: Vector3 = put.call(Vector3(0.40, 0.0, 0.0))
	for c: Array in [[0.10, 0.12, 0.6, 0.22], [0.27, -0.07, -0.5, 0.18], [0.0, 0.27, 1.7, 0.16]]:
		var root: Vector3 = spill + turn * Vector3(c[0], 0.035, c[1])
		var way: Vector3 = turn * Vector3(cos(float(c[2])), 0.0, sin(float(c[2])))
		var long: float = c[3]
		k.pale.tube([root - way * long * 0.5, root - way * long * 0.36, root + way * long * 0.36, root + way * long * 0.5], [0.044, 0.026, 0.024, 0.046], BONE, 6)
	# The coin, propped on the bones, its cross struck in red.
	var coin := Transform3D(turn * Basis(Vector3.UP, 0.3) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.6), spill + turn * Vector3(0.11, 0.11, -0.02))
	var rim := []
	for i in 13:
		var a := TAU * i / 13.0
		rim.append(Vector2(cos(a), sin(a)) * (0.125 + (0.01 if i % 4 == 1 else 0.0) - (0.014 if i == 7 else 0.0)))
	k.plate(k.pale, rim, coin, 0.028, BONE)
	var stamp := func(x: float, y: float) -> Vector3: return coin * Vector3(x, y, 0.015)
	k.marks.quad(stamp.call(-0.017, -0.09), stamp.call(0.019, -0.088), stamp.call(0.016, 0.083), stamp.call(-0.019, 0.088), RED, coin.origin - coin.basis.z)
	k.marks.quad(stamp.call(-0.069, 0.03), stamp.call(0.066, 0.035), stamp.call(0.069, 0.002), stamp.call(-0.066, -0.005), RED, coin.origin - coin.basis.z)


## ------------------------------------------------------------------ Plague Cart
## A corpse handcart tipped over on its side, one wheel up in the air and one
## handle snapped, the sheet slumped out of it over its load, and in the dark
## under the hem the red eyes and the tails of pups.
static func plague_cart(k: Knife) -> void:
	var tip := Basis(Vector3.UP, 0.40) * Basis(Vector3.RIGHT, 1.22)
	var at := Vector3(0.02, 0.38, -0.14)
	var put := func(v: Vector3) -> Vector3: return at + tip * v
	var sky: Vector3 = tip * Vector3(0, 0, -1)
	# The bed: a floor, two sides and two ends.
	k.dark.box(put.call(Vector3(0.0, -0.07, 0.0)), Vector3(0.86, 0.05, 0.52), tip, INK)
	for s: float in [-1.0, 1.0]:
		k.dark.box(put.call(Vector3(0.0, 0.04, s * 0.26)), Vector3(0.86, 0.20, 0.045), tip, INK)
		k.dark.box(put.call(Vector3(s * 0.43, 0.04, 0.0)), Vector3(0.045, 0.20, 0.52), tip, INK)
	# The side that faces the sky now: the seams of its planks, one plank split.
	k.sliver(put.call(Vector3(-0.40, 0.05, -0.29)), put.call(Vector3(0.28, 0.06, -0.29)), 0.04, sky)
	k.sliver(put.call(Vector3(-0.10, -0.02, -0.29)), put.call(Vector3(0.40, -0.03, -0.29)), 0.03, sky)
	k.sliver(put.call(Vector3(0.41, 0.12, -0.29)), put.call(Vector3(0.30, 0.09, -0.29)), 0.03, sky)
	# The axle and the wheels: the lower one under it, the upper one up in the air.
	k.dark.tube([put.call(Vector3(0.05, -0.12, -0.36)), put.call(Vector3(0.05, -0.12, 0.36))], [0.035, 0.035], INK, 6)
	for s: float in [-1.0, 1.0]:
		var hub: Vector3 = put.call(Vector3(0.05, -0.12, s * 0.35))
		var u: Vector3 = tip * Vector3.RIGHT
		var v: Vector3 = tip * Vector3.UP
		var rim := []
		for i in 15:
			var a := TAU * i / 14.0 + 0.2
			var r := 0.28 - (0.025 if i == 4 else 0.0)
			rim.append(hub + u * cos(a) * r + v * sin(a) * r)
		k.dark.tube(rim, Knife.taper(0.042, 0.042, 15), INK, 6)
		k.dark.tube([hub - tip * Vector3(0, 0, 0.05 * s), hub + tip * Vector3(0, 0, 0.06 * s)], [0.07, 0.06], INK, 7)
		for i in 6:
			var a := TAU * i / 6.0 + 0.45 + (0.12 if i == 2 else 0.0)
			var reach := 0.62 if (s < 0.0 and i == 4) else 1.0
			k.dark.tube([hub, hub + (u * cos(a) + v * sin(a)) * 0.27 * reach], [0.026, 0.022 if reach > 0.9 else 0.03], INK, 5)
		if s < 0.0:
			# Light round the upper rim where the sun has it, and on the hub.
			for c: Array in [[0.5, 2.3, 0.045], [2.7, 3.3, 0.03]]:
				var p0: Vector3 = hub + (u * cos(float(c[0])) + v * sin(float(c[0]))) * 0.29
				var p1: Vector3 = hub + (u * cos(float(c[1])) + v * sin(float(c[1]))) * 0.29
				var m: Vector3 = hub + (u * cos((float(c[0]) + float(c[1])) * 0.5) + v * sin((float(c[0]) + float(c[1])) * 0.5)) * 0.31
				k.sliver(p0 + sky * 0.045, p1 + sky * 0.045, c[2], sky, BONE, m - (p0 + p1) * 0.5)
			k.marks.gem(hub + sky * 0.08, sky, 0.03, BONE)
	# The handles: the lower one along the stones, the upper one snapped short.
	k.dark.tube([put.call(Vector3(-0.40, -0.04, 0.20)), put.call(Vector3(-0.70, -0.06, 0.22)), put.call(Vector3(-1.02, -0.08, 0.25))], [0.036, 0.032, 0.027], INK, 5)
	k.sliver(put.call(Vector3(-0.50, -0.01, 0.20)) + Vector3.UP * 0.02, put.call(Vector3(-0.94, -0.03, 0.24)) + Vector3.UP * 0.02, 0.026, Vector3.UP)
	var snap: Vector3 = put.call(Vector3(-0.66, -0.05, -0.21))
	k.dark.tube([put.call(Vector3(-0.40, -0.04, -0.20)), put.call(Vector3(-0.58, -0.05, -0.205)), snap], [0.034, 0.032, 0.03], INK, 5)
	k.dark.tube([snap, snap + tip * Vector3(-0.07, 0.02, -0.01)], [0.03, 0.006], INK, 4)
	k.dark.tube([snap, snap + tip * Vector3(-0.05, -0.025, 0.02)], [0.028, 0.004], INK, 4)
	# The load under its sheet, slumped out of the bed onto the stones.
	var lump := func(u: float, a: float) -> float: return (1.0 - 0.5 * pow(maxf(0.0, -cos(a)), 1.3)) * (1.0 + 0.16 * sin(u * 2.4 + 0.8) + 0.06 * cos(a * 4.0 + u))
	var sheet := Knife.Hide.new([Vector3(-0.44, 0.15, 0.20), Vector3(-0.38, 0.17, 0.22), Vector3(-0.20, 0.19, 0.24), Vector3(0.02, 0.18, 0.25), Vector3(0.22, 0.20, 0.23), Vector3(0.40, 0.17, 0.20), Vector3(0.47, 0.15, 0.18)],
		[Vector2(0.06, 0.05), Vector2(0.20, 0.13), Vector2(0.24, 0.17), Vector2(0.23, 0.15), Vector2(0.25, 0.17), Vector2(0.18, 0.13), Vector2(0.05, 0.05)], 0.0, 3, lump, Vector3.UP)
	k.skin(k.pale, sheet, 18, LINEN)
	# Its folds: a few ink cuts slanting down the drape, none alike, none
	# reaching the hem with another.
	for c: Array in [[1.1, 0.15, 2.1, 1.25, 0.03], [3.0, -0.25, 3.95, 1.7, 0.036], [4.7, 0.55, 5.0, 1.05, 0.022], [2.3, -0.85, 2.95, -1.5, 0.026]]:
		k.gouge(sheet, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], INK, 0.12, 0.012)
	# The dark under the hem, and the pups in it: eyes, and tails out of it.
	var shade := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.012, 0.44))
	_flat(k.marks, [Vector2(-0.46, 0.02), Vector2(-0.30, -0.06), Vector2(-0.05, -0.10), Vector2(0.20, -0.07), Vector2(0.44, -0.03), Vector2(0.40, 0.06), Vector2(0.0, 0.09), Vector2(-0.36, 0.08)], shade, INK)
	for c: Array in [[-0.27, 0.47, 0.035], [-0.17, 0.48, 0.03], [0.10, 0.50, 0.032], [0.19, 0.49, 0.028], [0.33, 0.47, 0.026]]:
		k.marks.gem(Vector3(c[0], 0.05, c[1]), EYE, c[2], RED)
	for c: Array in [[-0.38, 0.40, 2.2, 0.36, -0.5], [0.0, 0.46, 1.4, 0.30, 0.6], [0.40, 0.38, 0.5, 0.32, 0.4], [-0.10, 0.44, 1.9, 0.26, -0.6]]:
		var root := Vector3(c[0], 0.04, c[1])
		var out := Vector3(cos(float(c[2])) * 0.8, 0.1, sin(float(c[2]))).normalized()
		k.tail(k.dark, root, out, c[3], c[4], FUR, 0.034, 0.12)


## ------------------------------------------------------------------ Black Candle
## A stub of black tallow on an iron pricket, its top melted down on one side,
## its wax run down in thick tears and over the dish, its flame cut as three
## red teeth.
static func black_candle(k: Knife) -> void:
	var turn := Basis(Vector3.RIGHT, -0.46) * Basis(Vector3.BACK, -0.06)
	var at := Vector3(0.0, 0.0, 0.18)
	var put := func(v: Vector3) -> Vector3: return at + turn * v
	var ahead: Vector3 = turn * Vector3.BACK
	# The pricket: three clawed feet, a short stem, a dish with a lip.
	for c: Array in [[0.5, 0.16], [2.6, 0.14], [4.4, 0.17]]:
		var a: float = c[0]
		var r: float = c[1]
		k.dark.tube([put.call(Vector3(0, 0.08, 0)), put.call(Vector3(cos(a) * r * 0.6, 0.03, sin(a) * r * 0.6)), put.call(Vector3(cos(a) * r, 0.0, sin(a) * r)), put.call(Vector3(cos(a) * r * 1.15, 0.03, sin(a) * r * 1.15))],
			[0.035, 0.03, 0.026, 0.012], INK, 5)
	k.dark.tube([put.call(Vector3(0, 0.06, 0)), put.call(Vector3(0, 0.10, 0)), put.call(Vector3(0, 0.14, 0))], [0.04, 0.028, 0.045], INK, 7)
	k.dark.tube([put.call(Vector3(0, 0.135, 0)), put.call(Vector3(0, 0.15, 0)), put.call(Vector3(0, 0.17, 0)), put.call(Vector3(0, 0.185, 0))], [0.05, 0.17, 0.21, 0.205], INK, 16)
	# The candle, lumpy, fat, its top melted down on its right.
	var shape := func(u: float, a: float) -> float: return 1.0 + 0.07 * sin(u * 2.3 + a * 2.0) + 0.05 * cos(a * 3.0)
	var stub := Knife.Hide.new([put.call(Vector3(0, 0.18, 0)), put.call(Vector3(0, 0.30, 0)), put.call(Vector3(0, 0.42, 0)), put.call(Vector3(0.0, 0.54, 0)), put.call(Vector3(-0.01, 0.595, 0.0)), put.call(Vector3(-0.015, 0.61, 0.0))],
		[0.11, 0.105, 0.106, 0.10, 0.088, 0.05], 0.0, 3, shape, ahead)
	k.skin(k.dark, stub, 14, INK)
	# Tears of wax: down its side in lumps, one over the dish's lip and hanging.
	for c: Array in [[-0.55, 0.57, 0.38, 0.0], [0.35, 0.56, 0.28, 0.0], [-1.35, 0.54, 0.21, 0.09], [1.25, 0.53, 0.32, 0.0], [2.4, 0.51, 0.26, 0.0]]:
		var a: float = c[0]
		var out := Vector3(sin(a), 0.0, cos(a))
		var path := [put.call(out * 0.095 + Vector3.UP * float(c[1]))]
		var bottom: float = c[2]
		path.append(put.call(out * 0.108 + Vector3.UP * lerpf(float(c[1]), bottom, 0.5)))
		path.append(put.call(out * 0.11 + Vector3.UP * bottom))
		var widths := [0.022, 0.026, 0.034]
		var hang: float = c[3]
		if hang > 0.0:
			path.append(put.call(out * 0.17 + Vector3.UP * 0.19))
			path.append(put.call(out * 0.205 + Vector3.UP * 0.18))
			path.append(put.call(out * 0.21 + Vector3.UP * (0.18 - hang)))
			widths += [0.03, 0.032, 0.045]
		path.append(put.call(out * (0.22 if hang > 0.0 else 0.112) + Vector3.UP * ((0.18 - hang) if hang > 0.0 else bottom) + Vector3.DOWN * 0.035))
		widths.append(0.012)
		k.dark.tube(path, widths, INK, 6)
	# Light down the left of the stub, on a tear, round the front of the dish.
	k.sliver(put.call(Vector3(-0.09, 0.56, 0.05)), put.call(Vector3(-0.10, 0.24, 0.058)), 0.045, ahead)
	k.sliver(put.call(Vector3(-0.042, 0.50, 0.10)), put.call(Vector3(-0.047, 0.35, 0.105)), 0.028, ahead)
	var dish := []
	for i in 6:
		var a := 1.45 + 1.5 * i / 5.0
		dish.append(put.call(Vector3(cos(a) * 0.215, 0.185, sin(a) * 0.215)))
	k.sliver(dish[0], dish[5], 0.04, EYE, BONE, turn * Vector3(-0.03, 0.0, 0.07))
	# The wick, and the flame: three red teeth on a black ground, a bone heart.
	var wick: Vector3 = put.call(Vector3(0.0, 0.59, 0.0))
	var up: Vector3 = turn * Vector3.UP
	k.dark.tube([wick, wick + up * 0.035 + Vector3(0.01, 0, 0), wick + up * 0.06 + Vector3(0.025, 0, 0)], [0.012, 0.01, 0.006], INK, 4)
	var face := (EYE - up * EYE.dot(up)).normalized()
	var side := up.cross(face).normalized()
	var flame := Transform3D(Basis(side, up, face), wick + up * 0.045 + face * 0.02)
	# The flame is the thing that is seen first: as tall again as the stub shows.
	var teeth := [[-0.075, 0.21, -0.30, 0.05], [0.0, 0.34, 0.08, 0.06], [0.075, 0.23, 0.34, 0.046]]
	var behind := Transform3D(flame.basis, flame.origin - face * 0.012)
	var front := Transform3D(flame.basis, flame.origin + face * 0.004)
	k.plate(k.dark, [Vector2(-0.14, 0.04), Vector2(-0.10, -0.07), Vector2(0.0, -0.10), Vector2(0.105, -0.07), Vector2(0.145, 0.04), Vector2(0.08, 0.08), Vector2(-0.08, 0.08)], behind, 0.012, INK)
	for t: Array in teeth:
		k.plate(k.dark, _fang(t, 0.03), behind, 0.012, INK)
		k.plate(k.marks, _fang(t, 0.0), front, 0.006, RED)
	k.plate(k.marks, [Vector2(-0.115, 0.025), Vector2(-0.095, -0.04), Vector2(0.0, -0.07), Vector2(0.095, -0.04), Vector2(0.12, 0.025)], front, 0.006, RED)
	k.plate(k.marks, [Vector2(-0.034, 0.0), Vector2(0.0, -0.04), Vector2(0.04, 0.006), Vector2(0.01, 0.11), Vector2(-0.013, 0.09)], Transform3D(flame.basis, flame.origin + face * 0.012), 0.004, BONE)


## A tooth of flame: [foot across, height, lean, half width at the foot], grown by `grow`.
static func _fang(t: Array, grow: float) -> Array:
	var foot: float = t[0]
	var tall: float = float(t[1]) + grow * 1.6
	var bend: float = t[2]
	var half: float = float(t[3]) + grow
	var left := []
	var right := []
	for i in 6:
		var s := i / 5.0
		var w := half * (1.0 - pow(s, 1.75))
		var x := foot + bend * tall * s * s * 0.6
		left.append(Vector2(x - w, -0.02 + tall * s))
		right.append(Vector2(x + w, -0.02 + tall * s))
	var out := []
	for p: Vector2 in left:
		out.append(p)
	for i in range(right.size() - 2, -1, -1):
		out.append(right[i])
	return out


## ------------------------------------------------------------------ Rat Bell
## A hand bell knocked over on its side, its mouth to the page's left, and its
## handle is a rat reared on its hind legs. Lying so, the rat shows the page its
## whole side: snout up, forepaws held to its chest, its tail wound round the
## yoke and run out along the stones.
static func rat_bell(k: Knife) -> void:
	var flat := Vector3(0.92, 0.0, -0.38).normalized()
	var dip := 0.28
	var ax := (flat * cos(dip) + Vector3.DOWN * sin(dip)).normalized()
	var mouth := Vector3(-0.30, 0.205, 0.12)
	var pts := []
	for d: float in [0.0, 0.025, 0.08, 0.16, 0.24, 0.29, 0.32]:
		pts.append(mouth + ax * d)
	var bell := Knife.Hide.new(pts, [0.21, 0.20, 0.16, 0.13, 0.125, 0.095, 0.035], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.025 * sin(a * 2.0 + u), Vector3.UP)
	k.skin(k.dark, bell, 18, INK)
	# Its lip lit and broken round the black of its mouth; a band at the
	# shoulder; light along the top where it turns to the page.
	for c: Array in [[-1.25, -0.3, 0.028], [0.0, 1.25, 0.04], [1.55, 2.25, 0.028]]:
		k.gouge(bell, Vector2(0.36, c[0]), Vector2(0.4, c[1]), c[2], BONE, 0.0, 0.012)
	k.gouge(bell, Vector2(4.0, -0.7), Vector2(4.05, 0.9), 0.03)
	k.gouge(bell, Vector2(0.8, 0.6), Vector2(3.6, 0.45), 0.045, BONE, 0.1)
	k.gouge(bell, Vector2(4.4, 0.3), Vector2(5.4, 0.55), 0.035)
	# The yoke, and the rat's frame: up its body, to its belly, to the page.
	var rx := (flat * cos(0.1) + Vector3.UP * sin(0.1)).normalized()
	var crown: Vector3 = mouth + ax * 0.32
	var base: Vector3 = crown + ax * 0.03 + rx * 0.05
	k.dark.tube([crown - ax * 0.01, crown + ax * 0.03, base], [0.05, 0.04, 0.055], INK, 8)
	var side := (EYE - rx * EYE.dot(rx)).normalized()
	var belly_way := side.cross(rx).normalized()
	var back_way := -belly_way
	var at := func(r: float, v: float, l: float) -> Vector3: return base + rx * r + belly_way * v + side * l
	# The body: haunch on the yoke, belly, chest, neck, the back bowed.
	var hip: Vector3 = at.call(0.06, -0.01, 0.0)
	var chest: Vector3 = at.call(0.27, -0.02, 0.0)
	var neck: Vector3 = at.call(0.34, 0.012, 0.0)
	k.dark.tube([base, hip, at.call(0.16, -0.035, 0.0), chest, neck], [0.05, 0.088, 0.092, 0.075, 0.052], INK, 9)
	# The head turned to its belly side and up, long in the snout.
	var look := (rx * 0.45 + belly_way * 0.89).normalized()
	k.dark.tube([neck - look * 0.01, neck + look * 0.08, neck + look * 0.16, neck + look * 0.24], [0.062, 0.058, 0.032, 0.006], INK, 8)
	# Ears on the back of the head, the near one lined.
	var e_up := (rx * 0.55 + back_way * 0.83).normalized()
	var e_side := e_up.cross(side).normalized()
	for s: float in [1.0, -1.0]:
		var ear: Vector3 = neck + look * 0.01 + rx * 0.05 + back_way * 0.03 + side * s * 0.04 + rx * (0.0 if s > 0.0 else 0.025)
		var grow := 1.0 if s > 0.0 else 0.85
		var xf := Transform3D(Basis(e_side, e_up, side), ear)
		k.plate(k.dark, [Vector2(-0.042, -0.012) * grow, Vector2(-0.036, 0.04) * grow, Vector2(0.004, 0.064) * grow, Vector2(0.04, 0.042) * grow, Vector2(0.042, -0.012) * grow], xf, 0.014, INK)
		if s > 0.0:
			k.plate(k.pale, [Vector2(-0.022, 0.0), Vector2(-0.016, 0.03), Vector2(0.014, 0.042), Vector2(0.022, 0.008)], Transform3D(xf.basis, ear + side * 0.01), 0.004, LINEN)
	k.marks.gem(neck + look * 0.085 + side * 0.045 + rx * 0.015, (side + EYE).normalized(), 0.027, RED)
	k.sliver(neck + look * 0.17 + rx * 0.022 + side * 0.02, neck + look * 0.09 + rx * 0.046 + side * 0.03, 0.016, side)
	# Forepaws held up before its chest.
	for s: float in [1.0, -1.0]:
		var sh: Vector3 = chest + belly_way * 0.06 + side * s * 0.03
		k.dark.tube([sh, sh + belly_way * 0.05 - rx * 0.02, sh + belly_way * 0.075 + rx * 0.02], [0.028, 0.022, 0.014], INK, 5)
	# Hind legs gripping the yoke.
	for s: float in [1.0, -1.0]:
		var thigh: Vector3 = hip + belly_way * 0.02 + side * s * 0.05
		var foot: Vector3 = at.call(-0.025, 0.05, s * 0.05)
		k.dark.tube([thigh, thigh + belly_way * 0.05 - rx * 0.03, foot, foot + belly_way * 0.03], [0.05, 0.036, 0.02, 0.012], INK, 6)
	# The tail: round the yoke one turn and a half, then out along the stones.
	var tail := [at.call(0.02, -0.05, 0.0)]
	for i in 9:
		var ang := PI + TAU * 1.4 * i / 8.0
		tail.append(crown.lerp(base, i / 8.0) + (belly_way * cos(ang) + side * sin(ang)) * 0.07)
	var last: Vector3 = tail[tail.size() - 1]
	for q: Vector3 in [Vector3(0.03, 0.06, 0.12), Vector3(0.0, 0.025, 0.24), Vector3(0.12, 0.015, 0.33), Vector3(0.25, 0.012, 0.36)]:
		tail.append(Vector3(last.x + q.x, q.y, last.z + q.z))
	var line := Knife.curve(tail, 2)
	k.dark.tube(line, Knife.taper(0.03, 0.008, line.size()), FUR, 5)
	# Light along the rat's back and on its haunch.
	k.sliver(at.call(0.04, -0.062, 0.075), at.call(0.28, -0.058, 0.07), 0.035, side, BONE, back_way * 0.02)
	k.sliver(at.call(0.06, 0.0, 0.1), at.call(0.12, -0.03, 0.105), 0.022, side)


## ------------------------------------------------------------------ the flash
## Taking a Find, in four drawings: it splits into bone shards that fly (two
## drawings), a ring of cut ink spikes, a few specks. About 1.6 m across.
static func flash(n: int) -> Knife:
	var k := Knife.new()
	if n <= 1:
		# Shards: [angle, out at 0, out at 1, length, width, height, roll].
		var shards := [[0.3, 0.30, 0.66, 0.30, 0.07, 0.30, 0.5], [1.25, 0.26, 0.58, 0.22, 0.06, 0.38, -0.4], [2.05, 0.34, 0.74, 0.34, 0.08, 0.22, 0.7],
			[2.95, 0.22, 0.52, 0.18, 0.05, 0.42, -0.6], [3.7, 0.32, 0.70, 0.28, 0.07, 0.26, 0.3], [4.6, 0.24, 0.60, 0.20, 0.055, 0.34, -0.3],
			[5.45, 0.36, 0.76, 0.26, 0.065, 0.20, 0.6], [0.85, 0.16, 0.44, 0.12, 0.04, 0.50, 0.2]]
		for s: Array in shards:
			var a: float = s[0]
			var way := Vector3(cos(a), 0.0, sin(a) * 0.9)
			var out: float = float(s[1]) * 1.3 if n == 0 else float(s[2]) * 1.12
			var long: float = float(s[3]) * (1.35 if n == 0 else 1.0)
			var wide: float = float(s[4]) * (1.35 if n == 0 else 1.05)
			var height: float = float(s[5]) * (1.0 if n == 0 else 0.7)
			var spin: float = float(s[6]) * (1.0 if n == 0 else 2.2)
			var middle := way * out + Vector3.UP * height
			var across := way.cross(Vector3.UP).normalized()
			var normal := (Vector3.UP * 0.7 + EYE * 0.5 + across * spin * 0.5).normalized()
			var along := (way - normal * way.dot(normal)).normalized()
			var side := along.cross(normal).normalized()
			var xf := Transform3D(Basis(side, along, normal), middle)
			var chip := [Vector2(-wide, -long * 0.42), Vector2(wide * 0.4, -long * 0.5), Vector2(wide, -long * 0.1), Vector2(wide * 0.15, long * 0.55), Vector2(-wide * 0.55, long * 0.05)]
			k.plate(k.pale, chip, xf, 0.02, BONE)
			# A black back to each chip, cut fatter and dropped behind it, so bone
			# reads on a pale street.
			var backing := []
			for p: Vector2 in chip:
				backing.append(p * 1.45 + Vector2(0.012, -0.03))
			k.plate(k.dark, backing, Transform3D(xf.basis, middle - normal * 0.02), 0.012, INK)
		if n == 0:
			# The heart of it: a black splash struck oversize with red in it.
			var ring := []
			for i in 12:
				var a := TAU * i / 12.0
				ring.append(Vector2(cos(a), sin(a) * 0.9) * (0.19 if i % 2 else 0.145))
			_flat(k.dark, ring, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.06, 0)), INK)
			for t: Array in [[0.2, 0.42, 0.12], [1.3, 0.31, 0.09], [2.3, 0.47, 0.13], [3.3, 0.28, 0.08], [4.3, 0.39, 0.11], [5.3, 0.34, 0.09]]:
				var a: float = t[0]
				var way := Vector3(cos(a), 0.0, sin(a) * 0.9)
				var side := way.cross(Vector3.UP).normalized()
				var root := way * 0.11 + Vector3.UP * 0.06
				var point: Vector3 = way * float(t[1]) + Vector3.UP * 0.07
				var w: float = t[2]
				k.dark.tri(root - side * w, root + side * w, point, INK, root + Vector3.DOWN)
			_flat(k.marks, [Vector2(-0.06, 0.0), Vector2(-0.01, 0.05), Vector2(0.07, 0.015), Vector2(0.03, -0.055)], Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.075, 0.0)), RED)
	elif n == 2:
		# A ring of cut ink spikes, uneven, a gap in it.
		var spikes := [[0.10, 0.80, 0.07], [0.45, 0.66, 0.05], [0.82, 0.86, 0.08], [1.20, 0.62, 0.05], [1.55, 0.74, 0.06], [1.95, 0.84, 0.075], [2.35, 0.64, 0.05],
			[2.70, 0.78, 0.065], [3.40, 0.70, 0.06], [3.78, 0.88, 0.08], [4.15, 0.63, 0.05], [4.55, 0.76, 0.06], [4.95, 0.68, 0.055], [5.35, 0.85, 0.075], [5.75, 0.66, 0.05]]
		for s: Array in spikes:
			var a: float = s[0]
			var way := Vector3(cos(a), 0.0, sin(a) * 0.9)
			var side := way.cross(Vector3.UP).normalized()
			var root := way * (0.38 + 0.05 * sin(a * 2.3 + 1.0) + 0.025 * sin(a * 5.0)) + Vector3.UP * 0.04
			var point: Vector3 = way * float(s[1]) + side * 0.03 * sin(a * 5.0) + Vector3.UP * 0.04
			var w: float = s[2]
			var mid := root.lerp(point, 0.3) + side * w * 0.15
			k.dark.quad(root - side * w, mid - side * w * 0.8, point, root + side * w * 0.9, INK, root + Vector3.DOWN)
			k.dark.tri(root - side * w, point, root + side * w * 0.9, INK, root + Vector3.DOWN)
	else:
		# A few specks, flying on.
		for s: Array in [[0.4, 0.82, 0.05, 0], [1.6, 0.70, 0.04, 1], [2.5, 0.90, 0.055, 0], [3.5, 0.76, 0.035, 0], [4.4, 0.86, 0.045, 1], [5.4, 0.72, 0.04, 0]]:
			var a: float = s[0]
			var spot := Vector3(cos(a), 0.0, sin(a) * 0.9) * float(s[1]) + Vector3.UP * 0.12
			if int(s[3]) == 1:
				k.pale.box(spot, Vector3.ONE * float(s[2]) * 1.8, Basis(Vector3(1, 1, 0).normalized(), a), BONE)
			else:
				k.dark.box(spot, Vector3.ONE * float(s[2]) * 1.9, Basis(Vector3(0, 1, 1).normalized(), a), INK)
	return k
