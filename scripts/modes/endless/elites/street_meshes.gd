extends RefCounted
## What lies and stands about the fights of the street: the armour of the Watch in
## its three states, the fire a Torchbearer leaves, the breath a Leper does. Cut
## with the Exterminators' knife; pooled with the archers' (archer_figures.gd).

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Torchbearer := preload("res://scripts/modes/endless/elites/torchbearer_meshes.gd")
const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const TRIM := Knife.TRIM
const SHARDS := 5
## The pieces the Abbey's shield breaks into (abbey_shard): the corner, then the rest.
const ABBEY_SHARDS := 2
const WHOLE := [Vector2(-0.46, 0.62), Vector2(0.0, 0.72), Vector2(0.46, 0.62), Vector2(0.44, 0.05), Vector2(0.28, -0.40), Vector2(0.0, -0.78), Vector2(-0.28, -0.40), Vector2(-0.44, 0.05)]
## The Abbey's shield bitten: its outer top corner gone. The board split down the grain
## beside the cross's upright, so that the outer arm went with the corner, and tore
## across under that arm to the edge, a tooth standing in the tear.
const BITTEN := [Vector2(-0.46, 0.62), Vector2(-0.10, 0.698), Vector2(-0.01, 0.585), Vector2(0.07, 0.565), Vector2(0.115, 0.47), Vector2(0.135, 0.40), Vector2(0.108, 0.33), Vector2(0.122, 0.24), Vector2(0.112, 0.14), Vector2(0.13, 0.07), Vector2(0.10, 0.02), Vector2(0.16, -0.04), Vector2(0.205, -0.06), Vector2(0.228, -0.012), Vector2(0.252, -0.075), Vector2(0.33, -0.03), Vector2(0.405, -0.05), Vector2(0.28, -0.40), Vector2(0.0, -0.78), Vector2(-0.28, -0.40), Vector2(-0.44, 0.05)]
## The corner itself: WHOLE beyond BITTEN's break, the break walked back.
const CHIP := [Vector2(-0.10, 0.698), Vector2(0.0, 0.72), Vector2(0.46, 0.62), Vector2(0.44, 0.05), Vector2(0.405, -0.05), Vector2(0.33, -0.03), Vector2(0.252, -0.075), Vector2(0.228, -0.012), Vector2(0.205, -0.06), Vector2(0.16, -0.04), Vector2(0.10, 0.02), Vector2(0.13, 0.07), Vector2(0.112, 0.14), Vector2(0.122, 0.24), Vector2(0.108, 0.33), Vector2(0.135, 0.40), Vector2(0.115, 0.47), Vector2(0.07, 0.565), Vector2(-0.01, 0.585)]
## The middle of each, that a piece lying in the street turns about.
const CHIP_MIDDLE := Vector2(0.255, 0.346)
const BITTEN_MIDDLE := Vector2(-0.089, 0.01)
## The Abbey's cross: the upright and the arm, in the enemy's ink, cut by hand off square.
const CROSS := [[Vector2(-0.09, 0.53), Vector2(0.07, 0.42), Vector2(0.05, -0.56), Vector2(-0.10, -0.40)],
		[Vector2(-0.34, 0.24), Vector2(0.35, 0.20), Vector2(0.35, 0.03), Vector2(-0.32, 0.07)]]
## The light on it, [from, to, width]: the inner edge, the outer foot, and the outer top
## corner, which the bite takes.
const CROSS_LIGHT := [[Vector2(-0.39, 0.52), Vector2(-0.34, -0.16), 0.074], [Vector2(0.33, -0.10), Vector2(0.08, -0.56), 0.058], [Vector2(0.40, 0.56), Vector2(0.05, 0.635), 0.045]]


static var _mesh_cache := {}


static func clear_cache() -> void:
	_mesh_cache.clear()


static func pools(into: Figures, abbey := false) -> void:
	var prefix := "abbey_plate" if abbey else "plate"
	if not _mesh_cache.has(prefix + "0"):
		var rim := 0.085
		var flat_mat := ShaderMaterial.new()
		flat_mat.shader = FLAT
		flat_mat.set_shader_parameter("tint", Color.WHITE)
		var mats: Array = [into.ink(Color.WHITE, Figures.BONE, rim), into.ink(Color.WHITE, Figures.INK, rim * 0.5), flat_mat]
		for state in 2:
			var plate_ := _abbey_shield(state) if abbey else plate(state)
			_mesh_cache[prefix + str(state)] = plate_.commit(mats)
		for n in SHARDS:
			_mesh_cache["shard%d" % n] = shard(n).commit(mats)
		if abbey:
			for n in ABBEY_SHARDS:
				_mesh_cache["abbey_shard%d" % n] = abbey_shard(n).commit(mats)
		for beat in 3:
			_mesh_cache["blaze%d" % beat] = blaze(beat).commit(mats)
			_mesh_cache["breath%d" % beat] = breath(beat).commit(mats)
	for state in 2:
		var key := "plate%d" % state
		into.pool(key, _mesh_cache[prefix + str(state)] as ArrayMesh, 48, true)
	# In the Abbey the first pieces are its own shield's (stage.gd knock, shatter); the
	# Watch's iron behind them is never thrown there.
	for n in SHARDS:
		var key := "shard%d" % n
		var cached := "abbey_" + key if abbey and n < ABBEY_SHARDS else key
		into.pool(key, _mesh_cache[cached] as ArrayMesh, 24)
	for beat in 3:
		var bkey := "blaze%d" % beat
		var rkey := "breath%d" % beat
		into.pool(bkey, _mesh_cache[bkey] as ArrayMesh, 32)
		into.pool(rkey, _mesh_cache[rkey] as ArrayMesh, 24)


static func cut(name: String) -> Knife:
	var n := int(name.right(1))
	if name.begins_with("plate"):
		return plate(n)
	if name.begins_with("shard"):
		return shard(n)
	return blaze(n) if name.begins_with("blaze") else breath(n)


## The Watch's iron, worn over its own figure (its hat 2.4 to 2.8, shoulders 2.0, waist
## 1.0), cut for the camera over the roofs, which sees tops and edges: a kettle hat, a
## pauldron of lames down each arm, a breastplate over three hoops of fauld, and the
## shield with the Watch's chevron. Each plate is black and stands proud of the one
## under it, so that its own rim rings it in bone there (the dome on its brim, lame over
## lame, hoop over hoop) and the man reads as plates, not as one black. The round plates
## (dome, the two caps, the breast) carry one broad light each on their near side,
## painted on their own faces under a cut, so that it holds from far off where a cut
## alone closes.
## Damaged (state 1), the iron is told by what is gone, not by cracks: the hat is
## knocked off and the pale quilted cap it was worn over is bare to the sky, and the
## shield and the pauldron of its arm are gone from his left side. They lie in the
## street (stage.gd knock).
static func plate(state: int) -> Knife:
	var k := Knife.new()
	if state == 0:
		_kettle(k, Vector3(0.0, 2.52, 0.04), Basis.IDENTITY)
		_shield(k, _shield_at())
	else:
		_coif(k, Vector3(0.0, 2.52, 0.05))
	_breast(k)
	for s: float in [-1.0, 1.0]:
		if state == 0 or s < 0.0:
			_pauldron(k, s)
	return k


## The Abbey Guard's plumed helm and gorget move with the figure. The shield alone
## breaks: at 25 its outer top corner goes, the cross's arm with it, and lies in the
## street (abbey_shard 0); at 50 the rest falls (abbey_shard 1).
static func _abbey_shield(state: int) -> Knife:
	var k := Knife.new()
	_abbey_face(k, _abbey_at(), WHOLE if state == 0 else BITTEN)
	return k


## Where the Abbey Guard carries it, on his left forearm (abbey_meshes.gd).
static func _abbey_at() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, 0.19) * Basis(Vector3.RIGHT, -0.56), Vector3(0.39, 1.17, 0.65))


## The shield, or the piece of it inside `outline`, at `xf` (its face out along z):
## black, the cross laid on clear of the edge so that a break cuts it with the board,
## and what light falls inside the piece.
static func _abbey_face(k: Knife, xf: Transform3D, outline: Array) -> void:
	var out := xf.basis.z.normalized()
	var shape := PackedVector2Array(outline)
	k.plate(k.dark, outline, xf, 0.09, INK)
	var inside := Geometry2D.offset_polygon(shape, -0.03, Geometry2D.JOIN_MITER)
	for bar: Array in CROSS:
		for room: PackedVector2Array in inside:
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(PackedVector2Array(bar), room):
				var ids := Geometry2D.triangulate_polygon(piece)
				for i in range(0, ids.size(), 3):
					k.marks.tri(xf * Vector3(piece[ids[i]].x, piece[ids[i]].y, 0.10), xf * Vector3(piece[ids[i + 1]].x, piece[ids[i + 1]].y, 0.10),
							xf * Vector3(piece[ids[i + 2]].x, piece[ids[i + 2]].y, 0.10), TRIM, xf.origin - out)
	# The light, a hair over the cross so the two never fight for the page.
	for light: Array in CROSS_LIGHT:
		var from: Vector2 = light[0]
		var to: Vector2 = light[1]
		if Geometry2D.is_point_in_polygon(from, shape) and Geometry2D.is_point_in_polygon(to, shape):
			k.sliver(xf * Vector3(from.x, from.y, 0.104), xf * Vector3(to.x, to.y, 0.104), float(light[2]), out)


## What comes off the Abbey's shield, each lying face up about its own middle: the
## corner bitten off at 25, its arm of the cross to the sky, tipped up on its torn
## edge (0); the rest of the shield at 50, in its bitten state (1).
static func abbey_shard(n: int) -> Knife:
	var k := Knife.new()
	if n == 0:
		var b := Basis(Vector3.UP, -0.5) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.2)
		_abbey_face(k, Transform3D(b, Vector3(0, 0.08, 0) - b * Vector3(CHIP_MIDDLE.x, CHIP_MIDDLE.y, 0.0)), CHIP)
	else:
		var b := Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.12)
		_abbey_face(k, Transform3D(b, Vector3(0, 0.09, 0) - b * Vector3(BITTEN_MIDDLE.x, BITTEN_MIDDLE.y, 0.0)), BITTEN)
	return k


static func _shield_at() -> Transform3D:
	return Transform3D((Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -0.50)).scaled(Vector3.ONE * 1.06), Vector3(0.52, 1.16, 0.72))


## The Watch's badge: one broad chevron in the enemy's ink, its point at the shield's
## middle, clear of the pauldron that hangs over its top, and its arms run out to the
## shield's edges, so that from over the roofs it is the one bright thing on him. Cut by
## hand: the near arm the fatter, its apex off the middle, a nick bitten from the far
## arm's back.
const CHEVRON := [Vector2(0.019, 0.341), Vector2(0.173, 0.172), Vector2(0.187, 0.135), Vector2(0.216, 0.13), Vector2(0.37, -0.038), Vector2(0.36, -0.076), Vector2(0.278, -0.292), Vector2(0.029, 0.0), Vector2(-0.005, 0.015), Vector2(-0.293, -0.316), Vector2(-0.37, -0.086), Vector2(-0.374, -0.038)]


## The shield: black, its iron rim lit down the near side and along the top, three
## rivets, and the chevron, which is laid on as a flat of its own.
static func _shield(k: Knife, xf: Transform3D) -> void:
	k.plate(k.dark, WHOLE, xf, 0.08, INK)
	var out := xf.basis.z.normalized()
	var flat := func(x: float, y: float) -> Vector3: return xf * Vector3(x, y, 0.05)
	k.plate(k.marks, CHEVRON, Transform3D(xf.basis, xf * Vector3(0, 0, 0.046)), 0.006, TRIM, TRIM)
	# Its lit edge, in pieces of unequal length, clear of the chevron's arms; the top in one.
	k.sliver(flat.call(-0.415, 0.60), flat.call(-0.40, 0.17), 0.05, out)
	k.sliver(flat.call(-0.235, -0.44), flat.call(-0.10, -0.62), 0.04, out)
	k.sliver(flat.call(-0.36, 0.645), flat.call(0.26, 0.645), 0.05, out, BONE, xf.basis.y * 0.04)
	for r: Vector2 in [Vector2(-0.22, 0.54), Vector2(0.27, 0.51), Vector2(0.0, -0.58)]:
		k.marks.gem(flat.call(r.x, r.y), out, 0.045, BONE)


## A hide in black and its light: each [u0, u1, a0, a1, half] cut as a crest, and the
## faces under the middle of the cut painted bone, so that from far off, where the
## page's lines close a cut, the light is still there.
static func _gleam(k: Knife, h: Knife.Hide, sides: int, list: Array) -> void:
	k.skin(k.dark, h, sides, func(u: float, a: float) -> Color: return _shine(u, a, list))
	for s: Array in list:
		k.crest(h, float(s[0]), float(s[1]), float(s[2]), float(s[3]), float(s[4]), BONE, 0.012)


static func _shine(u: float, a: float, list: Array) -> Color:
	for s: Array in list:
		var t := (u - float(s[0])) / (float(s[1]) - float(s[0]))
		if t >= 0.0 and t <= 1.0 and absf(wrapf(a - lerpf(float(s[2]), float(s[3]), t), -PI, PI)) < 0.8 * float(s[4]) * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t):
			return BONE
	return INK


## The brim's reach all round, from ahead by the left: dented, never round.
const BRIM := [0.52, 0.50, 0.53, 0.51, 0.54, 0.50, 0.52, 0.53, 0.50, 0.52, 0.50, 0.53, 0.54, 0.51, 0.50, 0.52]
## The light along the brim's lip: [from, to, width], angles from ahead by the left.
const LIP := [[-1.45, 0.30, 0.065], [0.55, 0.95, 0.04], [-2.30, -1.70, 0.04]]


## A kettle hat: a dome standing on a brim that slopes down and out, so that the
## dome's own rim rings it in bone; a comb over the crown, its rim another line. The
## light down the dome's near side and a little on its far one, and along the brim's
## near lip; rivets round the dome's foot, one missing.
static func _kettle(k: Knife, at: Vector3, turn: Basis) -> void:
	var n := BRIM.size()
	var up := turn * Vector3.UP
	var foot: Array[Vector3] = []
	var lip: Array[Vector3] = []
	var under := up * -0.04
	for i in n:
		var a := TAU * i / n
		var r: float = BRIM[i]
		var way := turn * Vector3(sin(a), 0.0, cos(a))
		foot.append(at + way * 0.36 - up * 0.02)
		lip.append(at + way * r - up * (0.08 + 0.012 * (i % 3)))
	for i in n:
		var j := (i + 1) % n
		# The near lip's light painted on its outer half, under the cut that tapers it.
		var mid_i := foot[i].lerp(lip[i], 0.45)
		var mid_j := foot[j].lerp(lip[j], 0.45)
		k.dark.quad(foot[i], mid_i, mid_j, foot[j], INK, at - up * 0.6)
		k.dark.quad(mid_i, lip[i], lip[j], mid_j, BONE if i >= 13 else INK, at - up * 0.6)
		k.dark.quad(foot[i] + under, lip[i] + under, lip[j] + under, foot[j] + under, INK, at + up * 0.6)
		k.dark.quad(lip[i], lip[j], lip[j] + under, lip[i] + under, INK, at)
	var dome := Knife.Hide.new([at + up * 0.02, at + up * 0.16, at + up * 0.29, at + up * 0.38, at + up * 0.42], [Vector2(0.41, 0.41), Vector2(0.40, 0.40), Vector2(0.33, 0.33), Vector2(0.20, 0.20), Vector2(0.04, 0.04)], 0.0, 3, Callable(), turn * Vector3.BACK)
	_gleam(k, dome, 18, [[0.6, 3.95, -0.62, -0.22, 0.82]])
	# The comb, a fin from the brow over the crown to the nape.
	var fin: Array[Vector2] = []
	for i in 9:
		var c := lerpf(-1.20, 1.15, i / 8.0)
		fin.append(Vector2(0.39 * sin(c), 0.02 + 0.39 * cos(c)))
	for i in 9:
		var c := lerpf(1.05, -1.10, i / 8.0)
		var tall := 0.11 * sin(PI * (i + 0.5) / 9.0) + 0.015
		fin.append(Vector2((0.39 + tall) * sin(c), 0.02 + (0.39 + tall) * cos(c)))
	var comb := Transform3D(turn * Basis(Vector3(0, 0, -1), Vector3.UP, Vector3.RIGHT), at)
	k.plate(k.dark, fin, comb, 0.05, INK)
	for d: Array in LIP:
		var from := turn * Vector3(sin(float(d[0])), 0.0, cos(float(d[0]))) * 0.47
		var to := turn * Vector3(sin(float(d[1])), 0.0, cos(float(d[1]))) * 0.47
		var bow := (from + to).normalized() * 0.47 * (1.0 - cos((float(d[1]) - float(d[0])) * 0.5))
		k.sliver(at + from - up * 0.055, at + to - up * 0.055, float(d[2]), up, BONE, bow)
	for i in 8:
		if i == 5:
			continue
		var way := turn * Vector3(sin(TAU * i / 8.0 + 0.4), 0.0, cos(TAU * i / 8.0 + 0.4))
		k.marks.gem(at + way * 0.415 + up * 0.08, (way + up * 0.3).normalized(), 0.04, BONE)


## A pauldron over the shoulder on side `s` (1 the man's left, the shield's): a cap,
## and lames down the arm, each flared at its lip and the next tucked under it, so
## that every lip is rimmed in bone like the tiles of a roof. The cap's light crosses
## its top. The shield's side is the greater.
static func _pauldron(k: Knife, s: float) -> void:
	var big := s > 0.0
	var down := Vector3(s * 0.62, -0.78, 0.0).normalized()
	var root := Vector3(s * 0.58, 2.0, 0.0) - down * 0.10
	_lames(k, root, down, 0.32 if big else 0.29, 3 if big else 2, s)


## The cap and `count` lames from `root` along `down`, on side `s`.
static func _lames(k: Knife, root: Vector3, down: Vector3, r0: float, count: int, s: float) -> void:
	var top := s * PI * 0.5
	var cap := Knife.Hide.new([root + down * 0.14, root + down * 0.04, root - down * 0.07, root - down * 0.13], [Vector2(r0, r0 * 1.05), Vector2(r0 * 0.94, r0 * 0.99), Vector2(r0 * 0.68, r0 * 0.72), Vector2(r0 * 0.12, r0 * 0.12)], 0.0, 3)
	_gleam(k, cap, 16, [[2.9, 0.3, top - s * 0.15, top - s * 0.65, 0.95]])
	k.marks.gem(cap.at(0.5, s * 0.15, 0.01), cap.out(0.5, s * 0.15), 0.04, BONE)
	for i in count:
		var c := root + down * (0.24 + 0.12 * i)
		var rl := r0 * (1.0 - 0.04 * i)
		var h := Knife.Hide.new([c + down * 0.075, c - down * 0.075], [Vector2(rl, rl * 1.05), Vector2(rl * 0.78, rl * 0.82)], 0.0, 1)
		k.skin(k.dark, h, 14, INK)
		if i == 1:
			k.marks.gem(h.at(0.35, s * 0.2, 0.01), h.out(0.35, s * 0.2), 0.036, BONE)


## The breast and back in one, a ridge down the middle of each, flared at its foot
## over three hoops of fauld, each hoop flared over the next, so that each foot is
## rimmed in bone. The light runs down the near side of the breast's ridge and the
## back's, and round the neck.
static func _breast(k: Knife) -> void:
	var keel := func(_u: float, a: float) -> float: return 1.0 + 0.10 * pow(absf(cos(a)), 6.0)
	var h := Knife.Hide.new([Vector3(0, 1.32, 0.05), Vector3(0, 1.58, 0.07), Vector3(0, 1.86, 0.05), Vector3(0, 2.06, 0.0)], [Vector2(0.52, 0.48), Vector2(0.52, 0.47), Vector2(0.50, 0.45), Vector2(0.33, 0.29)], 0.0, 3, keel)
	_gleam(k, h, 18, [[0.25, 2.8, -0.44, -0.30, 0.40], [0.55, 2.6, PI - 0.40, PI - 0.30, 0.26]])
	k.gouge(h, Vector2(2.94, -1.40), Vector2(2.90, 0.70), 0.05, BONE, 0.0, 0.012)
	for s: float in [-1.0, 1.0]:
		k.marks.gem(h.at(2.55, s * 0.62, 0.02), h.out(2.55, s * 0.62), 0.036, BONE)
	for i in 3:
		var y := 1.36 - 0.14 * i
		var w := 0.03 * i
		var hoop := Knife.Hide.new([Vector3(0, y - 0.19, 0.05), Vector3(0, y, 0.05)], [Vector2(0.53 + w, 0.49 + w), Vector2(0.43 + w, 0.39 + w)], 0.0, 1)
		k.skin(k.dark, hoop, 16, INK)
		var side := -1.57 if i != 1 else 1.57
		k.marks.gem(hoop.at(0.45, side, 0.015), hoop.out(0.45, side), 0.036, BONE)


## Where the quilting runs on the cap: [round, sway, from the crown], one stopping short.
const QUILT := [[0.30, 0.22, 3.9], [1.35, -0.20, 3.85], [2.40, 0.26, 3.6], [3.45, -0.18, 3.9], [4.50, 0.14, 2.9], [5.55, -0.12, 3.7]]


## The quilted linen cap the kettle hat was worn over, bare to the sky once the hat
## is knocked off: pale, so that from over the roofs the head shows where the iron
## was, and soft (a little lopsided, puffed between its seams, sewn in broad ink from
## the crown down and round the brow) so that it is never taken for a pale helmet.
## It is laid on flat, over a black shock of hair that sticks out ragged under it all
## round, rings it in ink and hides the figure's own hat (brim 0.49 at 2.35 to 2.5,
## crown 2.9). A tie hangs loose by each ear.
static func _coif(k: Knife, at: Vector3) -> void:
	var tufts := func(_u: float, a: float) -> float: return 1.0 + 0.07 * absf(sin(a * 6.5 + 0.3)) * (0.6 + 0.4 * sin(a * 2.0 + 1.0))
	var hair := Knife.Hide.new([at + Vector3(0, -0.18, 0.0), at + Vector3(0, -0.07, 0.0), at + Vector3(0, 0.05, -0.01), at + Vector3(0, 0.15, -0.02)], [Vector2(0.48, 0.48), Vector2(0.47, 0.47), Vector2(0.37, 0.37), Vector2(0.10, 0.10)], 0.0, 2, tufts)
	k.skin(k.dark, hair, 22, INK)
	var puff := func(_u: float, a: float) -> float: return 1.0 + 0.045 * absf(sin(a * 2.5 + 0.4)) + 0.02 * sin(a + 1.1)
	var cap := Knife.Hide.new([at + Vector3(0, -0.05, 0.0), at + Vector3(0, 0.07, 0.0), at + Vector3(0.01, 0.20, 0.0), at + Vector3(0.02, 0.31, -0.01), at + Vector3(0.03, 0.37, -0.02)], [Vector2(0.40, 0.40), Vector2(0.41, 0.41), Vector2(0.35, 0.35), Vector2(0.21, 0.20), Vector2(0.03, 0.03)], 0.0, 3, puff)
	k.skin(k.marks, cap, 20, LINEN)
	for q: Array in QUILT:
		k.gouge(cap, Vector2(float(q[2]), float(q[0])), Vector2(0.45, float(q[0]) + float(q[1])), 0.042, INK, 0.0, 0.014)
	k.gouge(cap, Vector2(0.28, -1.6), Vector2(0.34, 1.5), 0.03, INK, 0.08, 0.014)
	for s: float in [-1.0, 1.0]:
		var ear := at + Vector3(s * 0.45, -0.12, 0.10)
		k.strap(k.marks, [ear, ear + Vector3(s * 0.05, -0.16, 0.05), ear + Vector3(s * 0.02, -0.34, 0.10 + 0.04 * s)], [0.04, 0.034, 0.018], 0.02, Vector3(s, 0.3, 0.4).normalized(), LINEN)

## What comes off him. From 25 Infection (stage.gd knock): the shield, whole, lying
## face up with its chevron to the sky; the pauldron of the shield's arm; the kettle
## hat, tipped over on its brim. From 50 (stage.gd shatter): the other pauldron and a
## piece of the breast. Each about its own middle.
static func shard(n: int) -> Knife:
	var k := Knife.new()
	var flat := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.05, 0))
	var up := Vector3(0.1, 1.0, 0.2).normalized()
	if n == 0:
		_shield(k, Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.12), Vector3(0, 0.09, 0.05)))
	elif n == 1:
		_lames(k, Vector3(-0.30, 0.32, 0.0), Vector3(1.0, -0.24, 0.08).normalized(), 0.32, 3, 1.0)
	elif n == 2:
		_kettle(k, Vector3(0.12, 0.50, 0.0), Basis(Vector3.BACK, 1.12) * Basis(Vector3.UP, 0.5))
	elif n == 3:
		_lames(k, Vector3(-0.26, 0.30, 0.0), Vector3(1.0, -0.22, 0.05).normalized(), 0.29, 2, 1.0)
	else:
		k.plate(k.dark, [Vector2(-0.34, 0.30), Vector2(-0.02, 0.36), Vector2(0.26, 0.32), Vector2(0.12, 0.08), Vector2(0.28, -0.16), Vector2(0.02, -0.38), Vector2(-0.30, -0.30), Vector2(-0.38, -0.02)], flat, 0.09, INK)
		k.sliver(Vector3(-0.08, 0.10, -0.30), Vector3(-0.06, 0.10, 0.28), 0.065, Vector3.UP)
		k.marks.gem(Vector3(-0.26, 0.11, 0.18), up, 0.04, BONE)
		k.marks.gem(Vector3(0.16, 0.11, 0.22), up, 0.04, BONE)
	return k

## A fire on the stones: the same tongues the torch has.
static func blaze(beat: int) -> Knife:
	var k := Knife.new()
	var way := Vector3(0, 0.88, -0.46)
	Torchbearer.flame(k, Vector3(0, 0.08, 0), way, 1.0, beat)
	Torchbearer.flame(k, Vector3(-0.72, 0.06, 0.12), way, 0.52, (beat + 1) % 3)
	Torchbearer.flame(k, Vector3(0.66, 0.06, 0.20), way, 0.62, (beat + 2) % 3)
	return k


## A roll of breath: black, curled over, one bone line on its back.
static func breath(beat: int) -> Knife:
	var k := Knife.new()
	var b := Basis(Vector3.RIGHT, -0.46)
	for c: Array in [[-0.55, 0.0, 0.85, -1.0], [0.40, 0.25, 1.10, 1.0], [0.0, -0.35, 0.65, 1.0]]:
		var s: float = float(c[2]) * [1.0, 1.12, 0.94][(beat + int(float(c[2]) * 10.0)) % 3]
		var o: float = c[3]
		var turn: float = [0.0, 0.12, -0.10][beat]
		var root := Vector3(c[0], 0.04, c[1])
		var line := []
		for q: Array in [[0.0, 0.0], [0.50, 0.22], [0.98, 0.72], [0.72, 1.28], [0.22, 1.14], [0.32, 0.72], [0.58, 0.80]]:
			line.append(root + b * (Vector3(float(q[0]) * o * s, float(q[1]) * s, 0.0).rotated(Vector3.BACK, turn)))
		k.dark.tube(Knife.curve(line, 2), [0.03, 0.13 * s, 0.22 * s, 0.29 * s, 0.32 * s, 0.30 * s, 0.27 * s, 0.22 * s, 0.17 * s, 0.12 * s, 0.09 * s, 0.06 * s, 0.02], INK, 7)
		k.sliver(line[2] + b * Vector3(o * s * 0.16, -0.10 * s, 0.24 * s), line[3] + b * Vector3(o * s * 0.06, 0.16 * s, 0.22 * s), 0.17 * s, b.z, BONE, b * Vector3(o * s * 0.16, 0.05, 0))
	return k
