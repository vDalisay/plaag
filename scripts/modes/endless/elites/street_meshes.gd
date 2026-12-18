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
const WHOLE := [Vector2(-0.46, 0.62), Vector2(0.0, 0.72), Vector2(0.46, 0.62), Vector2(0.44, 0.05), Vector2(0.28, -0.40), Vector2(0.0, -0.78), Vector2(-0.28, -0.40), Vector2(-0.44, 0.05)]
## One corner gone and a notch driven in from it.
const BITTEN := [Vector2(-0.46, 0.62), Vector2(-0.10, 0.70), Vector2(0.02, 0.40), Vector2(0.16, 0.50), Vector2(0.28, 0.24), Vector2(0.45, 0.20), Vector2(0.43, 0.0), Vector2(0.28, -0.40), Vector2(0.0, -0.78), Vector2(-0.28, -0.40), Vector2(-0.44, 0.05)]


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
		for beat in 3:
			_mesh_cache["blaze%d" % beat] = blaze(beat).commit(mats)
			_mesh_cache["breath%d" % beat] = breath(beat).commit(mats)
	for state in 2:
		var key := "plate%d" % state
		into.pool(key, _mesh_cache[prefix + str(state)] as ArrayMesh, 48, true)
	for n in SHARDS:
		var key := "shard%d" % n
		into.pool(key, _mesh_cache[key] as ArrayMesh, 24)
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
## shield. Each plate is black and stands proud of the one under it, so that its own
## rim rings it in bone there (the dome on its brim, lame over lame, hoop over hoop)
## and the man reads as plates, not as one black. The round plates (dome, the two
## caps, the breast) carry one broad light each on their near side, painted on their
## own faces under a cut, so that it holds from far off where a cut alone closes.
## Cracked, the iron is split: the hat knocked askew, its brim bitten and its dome
## split to the bite, the shield's pauldron gone and the other's cap split, a split
## down breast and back with one half standing proud, the last hoop sprung, the shield
## bitten and split.
static func plate(state: int) -> Knife:
	var k := Knife.new()
	var torn := state == 1
	if torn:
		_kettle(k, Vector3(0.09, 2.49, 0.06), Basis(Vector3.BACK, -0.24) * Basis(Vector3.RIGHT, 0.10), true)
	else:
		_kettle(k, Vector3(0.0, 2.52, 0.04), Basis.IDENTITY, false)
	_breast(k, torn)
	for s: float in [-1.0, 1.0]:
		if torn and s > 0.0:
			continue
		_pauldron(k, s, torn)
	_shield(k, WHOLE if not torn else BITTEN, _shield_at(), torn)
	return k


## The Abbey Guard's plumed helm and gorget move with the figure. The
## shield alone breaks, taking one arm of its cross and then the rest.
static func _abbey_shield(state: int) -> Knife:
	var k := Knife.new()
	var xf := Transform3D(Basis(Vector3.UP, 0.19) * Basis(Vector3.RIGHT, -0.56), Vector3(0.39, 1.17, 0.65))
	var out := xf.basis.z
	k.plate(k.dark, WHOLE if state == 0 else BITTEN, xf, 0.09, INK)
	var flat := func(x: float, y: float) -> Vector3: return xf * Vector3(x, y, 0.10)
	k.marks.quad(flat.call(-0.09, 0.53), flat.call(0.07, 0.42), flat.call(0.05, -0.56),
			flat.call(-0.10, -0.40), TRIM, xf.origin - out)
	var end := 0.35 if state == 0 else 0.13
	k.marks.quad(flat.call(-0.34, 0.24), flat.call(end, 0.20), flat.call(end, 0.03),
			flat.call(-0.32, 0.07), TRIM, xf.origin - out)
	k.sliver(flat.call(-0.39, 0.52), flat.call(-0.34, -0.16), 0.074, out)
	k.sliver(flat.call(0.34, -0.02), flat.call(0.08, -0.56), 0.058, out)
	if state != 0:
		k.sliver(flat.call(0.24, 0.21), flat.call(-0.14, -0.08), 0.086, out)
		k.sliver(flat.call(-0.14, -0.08), flat.call(-0.01, -0.24), 0.060, out)
	return k


static func _shield_at() -> Transform3D:
	return Transform3D((Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -0.50)).scaled(Vector3.ONE * 1.06), Vector3(0.52, 1.16, 0.72))


## The shield: black, its iron rim lit down the near side and along the top, a boss
## standing off it, rivets, and the enemy's chevron. Bitten, a corner is gone and it
## is split.
static func _shield(k: Knife, rim: Array, xf: Transform3D, torn: bool) -> void:
	k.plate(k.dark, rim, xf, 0.08, INK)
	var out := xf.basis.z.normalized()
	var flat := func(x: float, y: float) -> Vector3: return xf * Vector3(x, y, 0.05)
	for s: float in [-1.0, 1.0]:
		if torn and s > 0.0:
			k.marks.quad(flat.call(0.0, -0.05), flat.call(0.15, -0.16), flat.call(0.12, -0.37), flat.call(0.0, -0.32), TRIM, xf.origin - out)
		else:
			k.marks.quad(flat.call(0.0, -0.05), flat.call(s * 0.32, -0.27), flat.call(s * 0.20, -0.50), flat.call(0.0, -0.33), TRIM, xf.origin - out)
	# Its lit edge, in pieces of unequal length; the top in one.
	k.sliver(flat.call(-0.36, 0.56), flat.call(-0.32, -0.16), 0.11, out)
	k.sliver(flat.call(-0.33, -0.24), flat.call(-0.14, -0.58), 0.045, out)
	if not torn:
		k.sliver(flat.call(-0.36, 0.64), flat.call(0.26, 0.64), 0.05, out, BONE, xf.basis.y * 0.04)
	else:
		k.sliver(flat.call(-0.36, 0.64), flat.call(-0.12, 0.67), 0.05, out)
	# The boss stands off the face, so that its own rim rings it.
	var boss: Vector3 = flat.call(0.0, 0.20)
	k.dark.tube([boss - out * 0.03, boss + out * 0.10, boss + out * 0.17], [0.15, 0.12, 0.03], INK, 9)
	for r: Vector2 in [Vector2(-0.30, 0.50), Vector2(0.30, 0.50), Vector2(-0.27, -0.06), Vector2(0.0, -0.60)]:
		if torn and r.x > 0.0:
			continue
		k.marks.gem(flat.call(r.x, r.y), out, 0.045, BONE)
	if torn:
		_split(k, [flat.call(0.10, 0.66), flat.call(-0.08, 0.40), flat.call(0.07, 0.02), flat.call(-0.12, -0.22), flat.call(0.02, -0.58)], out, [0.095, 0.085, 0.08, 0.07])
		_split(k, [flat.call(0.30, 0.22), flat.call(0.16, 0.02), flat.call(0.26, -0.22)], out, [0.07, 0.06])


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


## A split in the iron along `path` (each stroke `widths` wide): the light on its two
## lips and down its middle the black of the seam, so that it reads as iron broken.
static func _split(k: Knife, path: Array, face: Vector3, widths: Array) -> void:
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var w: float = widths[i]
		k.sliver(a - (b - a) * 0.08, b + (b - a) * 0.12, w, face)
		k.sliver(a + face * 0.012, b + face * 0.012, w * 0.36, face, INK)


## The brim's reach all round, from ahead by the left: dented, never round.
const BRIM := [0.52, 0.50, 0.53, 0.51, 0.54, 0.50, 0.52, 0.53, 0.50, 0.52, 0.50, 0.53, 0.54, 0.51, 0.50, 0.52]
## The light along the brim's lip: [from, to, width], angles from ahead by the left.
const LIP := [[-1.45, 0.30, 0.065], [0.55, 0.95, 0.04], [-2.30, -1.70, 0.04]]


## A kettle hat: a dome standing on a brim that slopes down and out, so that the
## dome's own rim rings it in bone; a comb over the crown, its rim another line. The
## light down the dome's near side and a little on its far one, and along the brim's
## near lip; rivets round the dome's foot, one missing. Torn, the brim is bitten and
## the dome split to the bite.
static func _kettle(k: Knife, at: Vector3, turn: Basis, torn: bool) -> void:
	var n := BRIM.size()
	var up := turn * Vector3.UP
	var foot: Array[Vector3] = []
	var lip: Array[Vector3] = []
	var under := up * -0.04
	for i in n:
		var a := TAU * i / n
		var r: float = BRIM[i]
		if torn and i >= 2 and i <= 4:
			r = [0.44, 0.34, 0.46][i - 2]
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
		if torn and float(d[0]) > 0.4:
			continue
		var from := turn * Vector3(sin(float(d[0])), 0.0, cos(float(d[0]))) * 0.47
		var to := turn * Vector3(sin(float(d[1])), 0.0, cos(float(d[1]))) * 0.47
		var bow := (from + to).normalized() * 0.47 * (1.0 - cos((float(d[1]) - float(d[0])) * 0.5))
		k.sliver(at + from - up * 0.055, at + to - up * 0.055, float(d[2]), up, BONE, bow)
	for i in 8:
		if i == 5:
			continue
		var way := turn * Vector3(sin(TAU * i / 8.0 + 0.4), 0.0, cos(TAU * i / 8.0 + 0.4))
		k.marks.gem(at + way * 0.415 + up * 0.08, (way + up * 0.3).normalized(), 0.04, BONE)
	if torn:
		_split(k, [dome.at(3.6, 0.15, 0.012), dome.at(2.6, 0.85, 0.012), dome.at(1.8, 0.50, 0.012), dome.at(0.9, 1.15, 0.012), dome.at(0.05, 0.90, 0.012), at + turn * Vector3(sin(0.95), -0.07, cos(0.95)) * 0.45], up, [0.095, 0.09, 0.08, 0.07, 0.06])


## A pauldron over the shoulder on side `s` (1 the man's left, the shield's): a cap,
## and lames down the arm, each flared at its lip and the next tucked under it, so
## that every lip is rimmed in bone like the tiles of a roof. The cap's light crosses
## its top. The shield's side is the greater. Torn, only the pike's side is left,
## short a lame, its cap split.
static func _pauldron(k: Knife, s: float, torn: bool) -> void:
	var big := s > 0.0
	var down := Vector3(s * 0.62, -0.78, 0.0).normalized()
	var root := Vector3(s * 0.58, 2.0, 0.0) - down * 0.10
	_lames(k, root, down, 0.32 if big else 0.29, (3 if big else 2) - (1 if torn else 0), s, torn)


## The cap and `count` lames from `root` along `down`, on side `s`.
static func _lames(k: Knife, root: Vector3, down: Vector3, r0: float, count: int, s: float, torn: bool) -> void:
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
	if torn:
		_split(k, [cap.at(2.7, top + s * 0.9, 0.012), cap.at(2.0, top + s * 0.1, 0.012), cap.at(1.3, top + s * 0.7, 0.012), cap.at(0.4, top - s * 0.1, 0.012)], cap.out(1.5, top), [0.085, 0.075, 0.065])


## The breast and back in one, a ridge down the middle of each, flared at its foot
## over three hoops of fauld, each hoop flared over the next, so that each foot is
## rimmed in bone. The light runs down the near side of the breast's ridge and the
## back's, and round the neck. Torn, a split runs down breast and back, the man's left
## half standing proud of the right, and the last hoop is sprung.
static func _breast(k: Knife, torn: bool) -> void:
	var proud := 0.05 if torn else 0.0
	var keel := func(u: float, a: float) -> float: return 1.0 + 0.10 * pow(absf(cos(a)), 6.0) + (proud if wrapf(a + 0.5 - 0.12 * sin(u * 4.0), 0.0, TAU) < 3.15 else 0.0)
	var h := Knife.Hide.new([Vector3(0, 1.32, 0.05), Vector3(0, 1.58, 0.07), Vector3(0, 1.86, 0.05), Vector3(0, 2.06, 0.0)], [Vector2(0.52, 0.48), Vector2(0.52, 0.47), Vector2(0.50, 0.45), Vector2(0.33, 0.29)], 0.0, 3, keel)
	_gleam(k, h, 18, [[0.25 if not torn else 1.55, 2.8, -0.44, -0.30, 0.40], [0.55, 2.6, PI - 0.40, PI - 0.30, 0.26]])
	k.gouge(h, Vector2(2.94, -1.40), Vector2(2.90, 0.70), 0.05, BONE, 0.0, 0.012)
	for s: float in [-1.0, 1.0]:
		k.marks.gem(h.at(2.55, s * 0.62, 0.02), h.out(2.55, s * 0.62), 0.036, BONE)
	if torn:
		var front := [[2.95, 0.10], [2.40, -0.18], [1.85, 0.06], [1.30, -0.22], [0.75, 0.0], [0.20, -0.25]]
		var back := [[2.90, PI + 0.40], [2.25, PI + 0.12], [1.55, PI + 0.46], [0.95, PI + 0.20]]
		for line: Array in [front, back]:
			var path := []
			for p: Array in line:
				path.append(h.at(float(p[0]), float(p[1]), 0.012))
			_split(k, path, h.out(1.6, float(line[2][1])), [0.09, 0.085, 0.08, 0.07, 0.06])
	for i in 3:
		var y := 1.36 - 0.14 * i
		var w := 0.03 * i
		var lip := Vector3(0, y - 0.19, 0.05)
		if torn and i == 2:
			lip = Vector3(0.12, y - 0.26, 0.10)
		var hoop := Knife.Hide.new([lip, Vector3(0, y, 0.05)], [Vector2(0.53 + w, 0.49 + w), Vector2(0.43 + w, 0.39 + w)], 0.0, 1)
		k.skin(k.dark, hoop, 16, INK)
		var side := -1.57 if i != 1 else 1.57
		k.marks.gem(hoop.at(0.45, side, 0.015), hoop.out(0.45, side), 0.036, BONE)


## What comes off him: the two halves of the shield, the hat, a pauldron, a piece of
## the breast. Each about its own middle, lying face up.
static func shard(n: int) -> Knife:
	var k := Knife.new()
	var flat := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.05, 0))
	var up := Vector3(0.1, 1.0, 0.2).normalized()
	if n == 0:
		_half(k, [Vector2(-0.46, 0.40), Vector2(-0.05, 0.50), Vector2(0.10, 0.16), Vector2(-0.04, 0.02), Vector2(0.12, -0.22), Vector2(-0.20, -0.46), Vector2(-0.44, -0.16)], flat)
		k.sliver(Vector3(-0.40, 0.10, 0.30), Vector3(-0.42, 0.10, -0.06), 0.065, Vector3.UP)
		k.marks.quad(Vector3(-0.04, 0.10, -0.10), Vector3(-0.32, 0.10, 0.10), Vector3(-0.27, 0.10, 0.20), Vector3(-0.04, 0.10, 0.02), TRIM, Vector3.DOWN)
		k.marks.gem(Vector3(-0.30, 0.11, -0.30), up, 0.045, BONE)
		_split(k, [Vector3(-0.05, 0.11, -0.50), Vector3(0.10, 0.11, -0.16), Vector3(-0.04, 0.11, -0.02), Vector3(0.12, 0.11, 0.22)], Vector3.UP, [0.07, 0.06, 0.05])
	elif n == 1:
		_half(k, [Vector2(-0.20, 0.42), Vector2(0.28, 0.30), Vector2(0.30, -0.10), Vector2(0.02, -0.62), Vector2(-0.24, -0.34), Vector2(-0.06, -0.12), Vector2(-0.22, 0.10)], flat)
		k.sliver(Vector3(-0.16, 0.10, -0.38), Vector3(0.24, 0.10, -0.30), 0.06, Vector3.UP)
		k.marks.gem(Vector3(0.16, 0.11, -0.16), up, 0.045, BONE)
	elif n == 2:
		_kettle(k, Vector3(0, 0.14, 0), Basis(Vector3.BACK, 0.35), true)
	elif n == 3:
		_lames(k, Vector3(-0.26, 0.30, 0.0), Vector3(1.0, -0.22, 0.05).normalized(), 0.30, 2, 1.0, false)
	else:
		_half(k, [Vector2(-0.34, 0.30), Vector2(-0.02, 0.36), Vector2(0.26, 0.32), Vector2(0.12, 0.08), Vector2(0.28, -0.16), Vector2(0.02, -0.38), Vector2(-0.30, -0.30), Vector2(-0.38, -0.02)], flat)
		k.sliver(Vector3(-0.08, 0.10, -0.30), Vector3(-0.06, 0.10, 0.28), 0.065, Vector3.UP)
		k.marks.gem(Vector3(-0.26, 0.11, 0.18), up, 0.04, BONE)
		k.marks.gem(Vector3(0.16, 0.11, 0.22), up, 0.04, BONE)
	return k


static func _half(k: Knife, rim: Array, xf: Transform3D) -> void:
	k.plate(k.dark, rim, xf, 0.09, INK)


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
