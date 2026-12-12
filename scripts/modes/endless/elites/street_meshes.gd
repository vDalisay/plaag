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


## Worn over the Watch's own figure (its hat 2.4 to 2.8, shoulders 2.0): black iron, cut
## twice, and a shield with the enemy's chevron on it. Bitten, it is another print.
static func plate(state: int) -> Knife:
	var k := Knife.new()
	var torn := state == 1
	_hat(k, Vector3(0.0, 2.48, 0.02) if not torn else Vector3(0.10, 2.46, 0.04), Basis(Vector3.BACK, -0.26 if torn else 0.0), torn)
	for s: float in [-1.0, 1.0]:
		if torn and s < 0.0:
			continue
		_pot(k, Vector3(s * 0.56, 1.92, 0.04), s)
	var h := Knife.Hide.new([Vector3(0, 0.98, 0.06), Vector3(0, 1.28, 0.09), Vector3(0, 1.70, 0.08), Vector3(0, 2.02, 0.02)], [Vector2(0.46, 0.42), Vector2(0.52, 0.48), Vector2(0.56, 0.48), Vector2(0.36, 0.32)], 0.0, 2)
	k.skin(k.dark, h, 10, INK)
	k.gouge(h, Vector2(2.8, 0.45), Vector2(0.6, 0.15), 0.08, BONE, 0.0, 0.03)
	k.gouge(h, Vector2(2.4, -0.7), Vector2(1.1, -0.55), 0.06, BONE, 0.0, 0.03)
	if torn:
		k.gouge(h, Vector2(2.9, -0.35), Vector2(1.2, 0.05), 0.12, BONE, 0.1, 0.04)
	var xf := _shield_at()
	_shield(k, WHOLE if not torn else BITTEN, xf, torn)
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
	return Transform3D((Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -0.45)).scaled(Vector3.ONE * 1.22), Vector3(0.42, 1.22, 0.72))


static func _shield(k: Knife, rim: Array, xf: Transform3D, torn: bool) -> void:
	k.plate(k.dark, rim, xf, 0.09, INK)
	var out := xf.basis.z
	var flat := func(x: float, y: float) -> Vector3: return xf * Vector3(x, y, 0.09)
	# Its badge: one chevron. One long cut of light down the sinister side.
	for s: float in [-1.0, 1.0]:
		if torn and s > 0.0:
			k.marks.quad(flat.call(0.0, 0.04), flat.call(0.16, -0.06), flat.call(0.14, -0.26), flat.call(0.0, -0.16), TRIM, xf.origin - out)
		else:
			k.marks.quad(flat.call(0.0, 0.10), flat.call(s * 0.36, -0.14), flat.call(s * 0.28, -0.46), flat.call(0.0, -0.22), TRIM, xf.origin - out)
	k.sliver(flat.call(-0.36, 0.52), flat.call(-0.32, -0.10), 0.07, out)
	k.sliver(flat.call(-0.14, 0.58), flat.call(-0.10, 0.30), 0.05, out)
	if torn:
		# The crack, in three strokes, each shorter.
		for c: Array in [[0.06, 0.44, -0.10, 0.16, 0.09], [-0.10, 0.18, 0.06, -0.04, 0.07], [0.04, -0.28, -0.08, -0.58, 0.08], [0.18, 0.34, 0.30, 0.10, 0.06]]:
			k.sliver(flat.call(c[0], c[1]), flat.call(c[2], c[3]), c[4], out)


static func _hat(k: Knife, at: Vector3, turn: Basis, torn: bool) -> void:
	var rim: Array[Vector3] = []
	for i in 12:
		var a := TAU * i / 12.0
		var r: float = 0.53 + 0.03 * (i % 3)
		if torn and i in [1, 2]:
			r = 0.36
		rim.append(at + turn * Vector3(cos(a) * r, -0.06, sin(a) * r))
	for i in 12:
		k.dark.tri(at + turn * Vector3(0, 0.10, 0), rim[i], rim[(i + 1) % 12], INK, at + turn * Vector3(0, -1, 0))
		k.dark.tri(at + turn * Vector3(0, -0.02, 0), rim[i], rim[(i + 1) % 12], INK, at + turn * Vector3(0, 1, 0))
	k.dark.tube([at + turn * Vector3(0, -0.02, 0), at + turn * Vector3(0, 0.22, 0), at + turn * Vector3(0, 0.40, 0)], [0.40, 0.36, 0.12], INK, 9)
	# Light along the front of the brim, and down the comb.
	for c: Array in [[-1.30, -0.35, 0.09], [-0.15, 0.55, 0.075], [0.75, 1.05, 0.06]]:
		if torn and float(c[0]) == -0.15:
			continue
		var from := Vector3(sin(c[0]), 0, cos(c[0])) * 0.48
		var to := Vector3(sin(c[1]), 0, cos(c[1])) * 0.48
		var out := (from + to).normalized() * 0.07
		k.sliver(at + turn * (from + Vector3.UP * 0.05), at + turn * (to + Vector3.UP * 0.05), c[2], turn.y, BONE, turn * out)
	k.sliver(at + turn * Vector3(0.02, 0.44, 0.02), at + turn * Vector3(0.0, 0.16, 0.42), 0.10, Vector3(0, 0.6, 0.8))
	if torn:
		k.sliver(at + turn * Vector3(0.10, 0.42, 0.06), at + turn * Vector3(0.30, 0.10, 0.34), 0.13, Vector3(0.2, 0.6, 0.75))
		k.sliver(at + turn * Vector3(-0.30, 0.22, 0.10), at + turn * Vector3(-0.16, 0.12, 0.38), 0.09, Vector3(-0.2, 0.6, 0.75))

static func _pot(k: Knife, at: Vector3, s: float) -> void:
	k.dark.tube([at + Vector3(-s * 0.16, 0.08, 0), at + Vector3(s * 0.02, 0.05, 0), at + Vector3(s * 0.14, -0.08, 0), at + Vector3(s * 0.18, -0.24, 0)], [0.18, 0.28, 0.28, 0.18], INK, 8)
	k.sliver(at + Vector3(-s * 0.02, 0.26, 0.10), at + Vector3(s * 0.18, 0.0, 0.26), 0.06, Vector3(s * 0.3, 0.6, 0.75))


## What comes off him: two halves of the shield, the hat, a pot, half a breast.
## Each about its own middle, lying face up.
static func shard(n: int) -> Knife:
	var k := Knife.new()
	var flat := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.05, 0))
	match n:
		0:
			_half(k, [Vector2(-0.46, 0.40), Vector2(-0.05, 0.50), Vector2(0.10, 0.16), Vector2(-0.04, 0.02), Vector2(0.12, -0.22), Vector2(-0.20, -0.46), Vector2(-0.44, -0.16)], flat)
			k.sliver(Vector3(-0.32, 0.12, -0.28), Vector3(-0.28, 0.12, 0.10), 0.08, Vector3.UP)
			k.marks.quad(Vector3(-0.04, 0.13, -0.14), Vector3(-0.34, 0.13, 0.10), Vector3(-0.26, 0.13, 0.26), Vector3(-0.04, 0.13, 0.04), TRIM, Vector3.DOWN)
		1:
			_half(k, [Vector2(-0.20, 0.42), Vector2(0.28, 0.30), Vector2(0.30, -0.10), Vector2(0.02, -0.62), Vector2(-0.24, -0.34), Vector2(-0.06, -0.12), Vector2(-0.22, 0.10)], flat)
			k.sliver(Vector3(0.18, 0.12, -0.20), Vector3(0.10, 0.12, 0.24), 0.07, Vector3.UP)
		2:
			_hat(k, Vector3(0, 0.14, 0), Basis(Vector3.BACK, 0.3), true)
		3:
			_pot(k, Vector3(0, 0.24, 0), 1.0)
		4:
			_half(k, [Vector2(-0.30, 0.30), Vector2(0.24, 0.34), Vector2(0.10, 0.05), Vector2(0.26, -0.18), Vector2(-0.02, -0.34), Vector2(-0.34, -0.14)], flat)
			k.sliver(Vector3(-0.16, 0.12, -0.16), Vector3(0.06, 0.12, 0.16), 0.08, Vector3.UP)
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
