extends Node3D
## The Prey as drawn: pigeons, hens and their chicks, a rooster, a pig, a stray
## dog, a cat and rival rats, cut as
## blocks like the Shrouds (shroud_meshes.gd). One mesh per pose, one batch per
## mesh; what is alive steps through them at twelve drawings a second. +Z is
## forward.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const Cats := preload("res://scripts/modes/endless/cat_meshes.gd")
const Dogs := preload("res://scripts/modes/endless/dog_meshes.gd")
const Carcasses := preload("res://scripts/modes/endless/carcass_meshes.gd")
const CUTS := preload("res://shaders/ink/ink_titan_flat.gdshader")
const EnemyEdge := preload("res://scripts/style/enemy_edge.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
## What fights back, black or a rival, is edged in the enemy's ink (enemy_edge.gd),
## each of its inks outside its own outermost rim.
const EDGED := ["cat", "dog", "rat"]
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
## kind -> slots for each of its poses
const POSES := {"pigeon": 11, "hen": 8, "chick": 4, "rooster": 10, "pig": 4, "dog": 8, "cat": 23}
const SLOTS := {"pigeon": 40, "hen": 20, "chick": 30, "rooster": 10, "pig": 6, "dog": 6, "cat": 6}
## The cat's drawings, by where they start in cat_meshes.gd's ORDER.
const CAT_SIT := 0
const CAT_WALK := 2
const CAT_STALK := 6
const CAT_RUN := 10
const CAT_SINK := 14
const CAT_WIGGLE := 15
const CAT_COIL := 17
const CAT_LEAP := 18
const CAT_REACH := 19
const CAT_PIN := 20
const CAT_ARCH := 21
const CAT_DEAD := 22
## What each kind lies dead in: [its drawing, how high its middle lies off the
## street at size 1, how far it is rolled over]. The cat and the dog are cut
## standing about their middle and rolled onto their sides; the others are cut
## lying (carcass_meshes.gd).
const DEAD := {"cat": [CAT_DEAD, 0.16, PI * 0.5], "dog": [Dogs.DEAD, 0.17, PI * 0.5], "pig": [3, 0.58, 0.0], "chick": [3, 0.24, 0.0],
	"pigeon": [10, 0.21, 0.0], "hen": [7, 0.29, 0.0], "rooster": [7, 0.29, 0.0]}
const RATS := 24
const RIVAL_POSES := Rats.RUN + Rats.LUNGE
const FEATHERS := 90
## One struck is printed in paper inside an ink line for two drawings: the same
## block in one ink (ink_titan's `flash`).
const STRUCK := 8
const SQUEALS := 14
const SQUEAL_TIME := 0.25

## Cached across Runs in one session, keyed on EnemyEdge.on().
## Holds meshes, crows, the struck-paper material and the shared EnemyEdge pass table
## (whose edge_ink parameter is synced to EnemyInk.current on setup and in finish).
static var _cache := {}

var cache_hit := false
var _instances: Dictionary[String, MultiMeshInstance3D] = {}
## A crow's ten drawings, for whoever keeps crows (street_crows.gd).
var crows: Array[ArrayMesh] = []
var _pools := {}
var _counts := {}
var _pose_keys := {}
var _struck_keys := {}
var _active_keys: Array[String] = []
var _used_keys: Array[String] = []
var _feathers: Array[Dictionary] = []
var _squeals: Array[Dictionary] = []
## rim (metres) -> [the place kept, the edge], shared by every ink with that rim
var _edges := {}
var _edge_pigment := ""


static func clear_cache() -> void:
	_cache.clear()


func setup(ink: Node) -> void:
	var edged := EnemyEdge.on()
	cache_hit = not _cache.is_empty() and bool(_cache.get("edged", false)) == edged
	if not cache_hit:
		var built_paper: ShaderMaterial = ink.ink(BONE, INK, 0.07, false)
		var built_meshes := {}
		for kind: String in POSES:
			for pose: int in POSES[kind]:
				var mesh: ArrayMesh
				match kind:
					"pigeon": mesh = _small_beast(ink, Carcasses.pigeon() if pose == DEAD["pigeon"][0] else Birds.small(pose, false), BONE, 0.032)
					"chick": mesh = _chick(ink, pose)
					"rooster": mesh = Birds.mesh(ink, Carcasses.hen(true) if pose == DEAD["rooster"][0] else Birds.hen(pose, true), 0.045)
					"cat": mesh = _cat(ink, pose)
					"hen": mesh = Birds.mesh(ink, Carcasses.hen(false) if pose == DEAD["hen"][0] else Birds.hen(pose, false), 0.045)
					"pig": mesh = _pig(ink, pose)
					"dog": mesh = _dog(ink, pose)
				built_meshes[kind + str(pose)] = mesh
		# Pale rivals draw back, bite and recoil independently of their gallop.
		for pose in RIVAL_POSES.size():
			built_meshes["rat%d" % pose] = _rival(ink, RIVAL_POSES[pose])
		var b := Shrouds.Block.new()
		b.quad(Vector3(-0.05, 0, -0.16), Vector3(0.09, 0.02, 0), Vector3(0, 0, 0.22), Vector3(-0.10, 0.02, 0.02), BONE, Vector3(0, -1, 0))
		var feather := ArrayMesh.new()
		b.commit(feather, ink.ink(Color.WHITE, INK, 0.03))
		built_meshes["feather"] = feather
		# A squeal: three short cuts flung up off the head.
		var cry := Shrouds.Block.new()
		for k in 3:
			var a := (k - 1) * 0.62
			var out := Vector3(sin(a), cos(a), 0.0)
			var across := Vector3(out.y, -out.x, 0.0)
			var long := 0.46 if k == 1 else 0.36
			cry.quad(out * 0.22 - across * 0.02, out * (0.22 + long * 0.75) - across * 0.085, out * (0.22 + long), out * (0.22 + long * 0.75) + across * 0.085, BONE, Vector3(0, 0, -1))
		var squeal_mesh := ArrayMesh.new()
		var ink_cry: ShaderMaterial = ink.ink(Color.WHITE, INK, 0.035)
		cry.commit(squeal_mesh, ink_cry)
		built_meshes["squeal"] = squeal_mesh
		var built_crows: Array[ArrayMesh] = []
		for pose in 10:
			built_crows.append(Birds.mesh(ink, Birds.small(pose, true), 0.05, false))
		var built_edges := {}
		if edged:
			for key: String in built_meshes.keys():
				if EDGED.has(key.rstrip("0123456789!")):
					_edge(built_meshes[key] as Mesh, built_edges)
		# Nothing here is ever large enough to hide the Lead Rat.
		built_paper.set_shader_parameter("window_radius", 0.0)
		(built_paper.next_pass as ShaderMaterial).set_shader_parameter("window_radius", 0.0)
		var all := {}
		for key: String in built_meshes:
			all[key] = built_meshes[key]
		for pose in built_crows.size():
			all["crow%d" % pose] = built_crows[pose]
		for key: String in all:
			var mesh: Mesh = all[key] as Mesh
			for surface in mesh.get_surface_count():
				var pass_material := mesh.surface_get_material(surface) as ShaderMaterial
				while pass_material:
					pass_material.set_shader_parameter("window_radius", 0.0)
					if key == "squeal":
						pass_material.set_shader_parameter("lift", 1.5)
					pass_material = pass_material.next_pass as ShaderMaterial
		_cache = {
			"edged": edged,
			"paper": built_paper,
			"meshes": built_meshes,
			"crows": built_crows,
			"edges": built_edges,
		}
	var paper: ShaderMaterial = _cache["paper"] as ShaderMaterial
	var meshes: Dictionary = _cache["meshes"] as Dictionary
	_edges = _cache["edges"] as Dictionary
	_edge_pigment = ""
	for kind: String in POSES:
		var pk: Array[String] = []
		var sk: Array[String] = []
		for pose: int in POSES[kind]:
			var key := kind + str(pose)
			var skey := key + "!"
			pk.append(key)
			sk.append(skey)
			var mesh: ArrayMesh = meshes[key] as ArrayMesh
			_batch(key, mesh, SLOTS[kind])
			_batch(skey, mesh, STRUCK, paper)
		_pose_keys[kind] = pk
		_struck_keys[kind] = sk
	var rpk: Array[String] = []
	var rsk: Array[String] = []
	for pose in RIVAL_POSES.size():
		var key := "rat%d" % pose
		var skey := key + "!"
		rpk.append(key)
		rsk.append(skey)
		var mesh: ArrayMesh = meshes[key] as ArrayMesh
		_batch(key, mesh, RATS)
		_batch(skey, mesh, STRUCK, paper)
	_pose_keys["rat"] = rpk
	_struck_keys["rat"] = rsk
	_batch("feather", meshes["feather"] as ArrayMesh, FEATHERS)
	_batch("squeal", meshes["squeal"] as ArrayMesh, SQUEALS)
	crows.clear()
	crows.assign(_cache["crows"] as Array)
	if _edge_pigment != EnemyInk.current:
		_edge_pigment = EnemyInk.current
		for pair: Array in _edges.values():
			(pair[1] as ShaderMaterial).set_shader_parameter("edge_ink", EnemyEdge.ink())


func _batch(key: String, mesh: Mesh, slots: int, over: Material = null) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = slots
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = over
	if over:
		node.set_instance_shader_parameter(&"flash", 1.0)
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 60, 2e5))
	mm.custom_aabb = node.custom_aabb
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if key not in ["feather", "squeal"] and over == null else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.hide()
	add_child(node)
	_instances[key] = node
	_pools[key] = mm
	_counts[key] = 0


## Each ink of a drawing gets, last of its passes, its place kept and then the edge,
## both outside the widest rim it has.
func _edge(mesh: Mesh, edges: Dictionary) -> void:
	for surface in mesh.get_surface_count():
		var last := mesh.surface_get_material(surface) as ShaderMaterial
		if last == null:
			continue
		var rim := 0.0
		while last.next_pass:
			last = last.next_pass as ShaderMaterial
			var width: Variant = last.get_shader_parameter("rim_width")
			if last.shader.resource_path.ends_with("_rim.gdshader") and width != null:
				rim = maxf(rim, float(width))
		var key := snappedf(rim, 0.001)
		if not edges.has(key):
			var mask := EnemyEdge.mask(rim)
			mask.next_pass = EnemyEdge.prey_edge(rim)
			edges[key] = [mask, mask.next_pass]
		if last != edges[key][1]:
			last.next_pass = edges[key][0]


func begin() -> void:
	for key: String in _active_keys:
		_counts[key] = 0
	_used_keys.clear()


func place(key: String, xf: Transform3D) -> void:
	var n: int = _counts[key]
	var mm: MultiMesh = _pools[key]
	if n < mm.instance_count:
		if n == 0:
			_used_keys.append(key)
		mm.set_instance_transform(n, xf)
		_counts[key] = n + 1


func draw(kind: String, pose: int, pos: Vector3, yaw: float, size: float, tilt := Vector3.ZERO, squash := Vector3.ONE, struck := false) -> void:
	# Leaned back a little, so that the page sees a side and not only a spine; what
	# flies rights itself on the way up.
	var lean := -0.38 * clampf(1.4 - pos.y * 0.6, 0.0, 1.0) if kind != "rat" else 0.0
	var turn := Basis(Vector3.RIGHT, lean) * Basis(Vector3.UP, yaw) * Basis.from_euler(tilt)
	if kind == "rat":
		# The model looks down -Z.
		turn = turn * Basis(Vector3.UP, PI)
	var keys: Array[String] = _struck_keys[kind] if struck else _pose_keys[kind]
	place(keys[pose], Transform3D(turn.scaled(squash * size), pos))


## The cuts of a squeal over a head.
func squeal(at: Vector3, size: float) -> void:
	if _squeals.size() < SQUEALS:
		_squeals.append({"pos": at, "size": size, "t": 0.0})


## Feathers where a bird was.
func puff(at: Vector3, count: int) -> void:
	for k in count:
		if _feathers.size() >= FEATHERS:
			return
		var a := randf() * TAU
		_feathers.append({"pos": at + Vector3.UP * 0.4, "vel": Vector3(cos(a) * randf_range(0.8, 2.6), randf_range(1.6, 3.8), sin(a) * randf_range(0.8, 2.6)),
			"t": 0.0, "life": randf_range(0.7, 1.3), "spin": randf_range(-6.0, 6.0), "size": randf_range(0.8, 1.5)})


func finish(delta: float) -> void:
	for i in range(_feathers.size() - 1, -1, -1):
		var f := _feathers[i]
		f.t += delta
		if f.t >= f.life:
			_feathers.remove_at(i)
			continue
		f.vel.y = maxf(-1.0, f.vel.y - 7.0 * delta)
		f.vel.x *= exp(-2.0 * delta)
		f.vel.z *= exp(-2.0 * delta)
		f.pos += f.vel * delta
		f.pos.y = maxf(0.05, f.pos.y)
		var t := floorf(f.t * 12.0) / 12.0
		place("feather", Transform3D(Basis.from_euler(Vector3(sin(t * 5.0) * 0.7, f.spin * t, 0.4)).scaled(Vector3.ONE * float(f.size) * minf(1.0, (f.life - f.t) * 5.0)), f.pos))
	for i in range(_squeals.size() - 1, -1, -1):
		var q := _squeals[i]
		q.t += delta
		if q.t >= SQUEAL_TIME:
			_squeals.remove_at(i)
			continue
		var drawing := int(float(q.t) * 12.0)
		var grown: float = float(q.size) * [0.8, 1.15, 1.0][mini(drawing, 2)]
		place("squeal", Transform3D((Basis(Vector3.RIGHT, -1.13) * Basis(Vector3.BACK, 0.12 * (drawing % 2))).scaled(Vector3.ONE * grown), q.pos))
	for key: String in _active_keys:
		if _counts[key] == 0:
			var mm: MultiMesh = _pools[key]
			if mm.visible_instance_count != 0:
				mm.visible_instance_count = 0
				_instances[key].visible = false
	for key: String in _used_keys:
		var n: int = _counts[key]
		var mm: MultiMesh = _pools[key]
		if mm.visible_instance_count != n:
			mm.visible_instance_count = n
			_instances[key].visible = n > 0
	var swap := _active_keys
	_active_keys = _used_keys
	_used_keys = swap
	if _edge_pigment != EnemyInk.current:
		_edge_pigment = EnemyInk.current
		for pair: Array in _edges.values():
			(pair[1] as ShaderMaterial).set_shader_parameter("edge_ink", EnemyEdge.ink())


# ------------------------------------------------------------------ the cuts
static func _finish(ink: Node, body: RefCounted, trim: RefCounted, width := 0.05) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var coat: ShaderMaterial = ink.ink(Color.WHITE, INK, width)
	(coat.next_pass as ShaderMaterial).next_pass = ink.rim(BONE, width * 2.4)
	body.commit(mesh, coat)
	trim.commit(mesh, ink.ink(Color.WHITE, INK, 0.0))
	return mesh


## A speckled chick. The down lifts clear of its shoulders as it hops.
static func _chick(ink: Node, pose: int) -> ArrayMesh:
	if pose == DEAD["chick"][0]:
		var dead := Carcasses.chick()
		return _finish(ink, dead[0], dead[1], 0.05)
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var up := 0.04 if pose == 1 else 0.0
	b.tube([Vector3(0, 0.28 + up, -0.30), Vector3(0, 0.30 + up, -0.18), Vector3(0, 0.30 + up, 0.04), Vector3(0, 0.34 + up, 0.16)], [0.03, 0.20, 0.25, 0.14], BONE, 7)
	var head := Vector3(0, 0.59 + up, 0.245)
	b.tube([head + Vector3(0, -0.12, -0.10), head + Vector3(0, 0, -0.04), head + Vector3(0, 0.02, 0.10)], [0.10, 0.215, 0.10], LINEN, 8)
	for j in 3:
		var base := head + Vector3((j - 1) * 0.05, 0.15, -0.05)
		b.tri(base - Vector3.RIGHT * 0.044, base + Vector3.RIGHT * 0.044, base + Vector3(0.04, 0.13 if j == 1 else 0.08, -0.10), FUR, head)
	trim.tube([head + Vector3(0, -0.02, 0.14), head + Vector3(0, -0.05, 0.32)], [0.07, 0.01], RED, 4)
	for s: float in [-1.0, 1.0]:
		trim.gem(head + Vector3(s * 0.14, 0.085, 0.06), Vector3(s, 0.6, 0.2).normalized(), 0.069, INK)
		var wing := Vector3(s * 0.21, 0.38 + up, 0.06)
		var tip := wing + Vector3(s * (0.18 if pose == 2 else 0.06), 0.12 if pose == 2 else -0.07, -0.28)
		trim.tube([wing, wing.lerp(tip, 0.32), tip], [0.038, 0.114, 0.007], FUR, 6)
		trim.tri(wing + Vector3(0, 0.1, -0.05), wing + Vector3(s * 0.08, 0.10, -0.08), tip + Vector3.UP * 0.05, BONE, wing)
		var stride: float = 0.0 if pose == 0 else (0.10 if (pose == 1) == (s > 0.0) else -0.10)
		trim.tube([Vector3(s * 0.08, 0.16, 0.0), Vector3(s * 0.09, 0.02, 0.03 + stride)], [0.03, 0.03], FUR, 4)
	return _finish(ink, b, trim, 0.05)


## The white rival shares the Giants' running and biting spine, but is small
## enough that outlining its feet and every joint in the tail fills them in.
## Carry one ink line from rump to muzzle. The ears cup back over the neck.
static func _rival(ink: Node, pose: Dictionary) -> ArrayMesh:
	var sp := Rats.Spine.new(pose, Rats.COATS[2])
	var hide := Shrouds.Block.new()
	var marks := Shrouds.Block.new()
	var last: Array[Vector3] = []
	for i in sp.at.size():
		if i >= 7 and i <= 10:
			sp.size[i] *= 1.16
		var ring: Array[Vector3] = []
		for j in 10:
			ring.append(sp.hide(i, TAU * j / 10.0))
		for j in 10:
			var n := (j + 1) % 10
			if i:
				hide.quad(last[j], last[n], ring[n], ring[j], BONE, sp.middle(i - 0.5))
			else:
				hide.tri(sp.at[0], ring[j], ring[n], BONE, sp.at[1])
		last = ring
	for j in 10:
		hide.tri(sp.at[-1], last[j], last[(j + 1) % 10], INK, sp.at[-2])
	var head := sp.frame[9]
	marks.gem(sp.at[-1] - head.z * 0.016, (-head.z + head.y * 0.4).normalized(), 0.070, INK)
	for side: float in [-1.0, 1.0]:
		var a := PI * 0.5 - side * 0.78
		_rival_ear(marks, sp, side, a)
		marks.gem(sp.hide(9.55, a, 0.008), sp.out(9.55, a), 0.058, RED)
		# A broken pair of cuts curling back over the hip.
		Rats.gouge(marks, sp, 4.7, a, 1.95, 0.043, side * 0.29, INK)
		Rats.gouge(marks, sp, 4.05, a - side * 0.39, 1.15, 0.024, side * 0.23, INK)
		var index := 0 if side < 0 else 1
		for fore in [true, false]:
			var step: Array = (pose.fore if fore else pose.hind)[index]
			var joint := sp.middle(5.35 if fore else 2.45) + Vector3.RIGHT * side * 0.127
			var foot := Vector3(side * (0.315 if fore else 0.355), 0.048 + float(step[1]), joint.z + float(step[0]))
			var knee := joint.lerp(foot, 0.52) + Vector3(0, 0.025, 0.090 if fore else -0.114)
			var reach := Vector3(side * 0.06, 0, -0.143)
			marks.tube([joint, knee, foot.lerp(knee, 0.22), foot, foot + reach * 0.72, foot + reach],
				[0.093, 0.065, 0.040, 0.042, 0.052, 0.010], INK, 6)
	var gape := deg_to_rad(float(pose.get("jaw", 8)))
	var hinge := sp.middle(8.7) - head.y * 0.072
	var chin := hinge - (head.z * cos(gape * 0.62) + head.y * sin(gape * 0.62)) * 0.34
	marks.tube([hinge, hinge.lerp(chin, 0.75), chin], [0.083, 0.059, 0.02], INK, 6)
	if gape > 0.5:
		for side: float in [-1.0, 1.0]:
			marks.tri(hinge + head.x * side * 0.094, sp.at[-1], chin, RED, hinge)
	var path := []
	var widths := []
	for i in 10:
		var t := i / 9.0
		var sway := sin(4.5 * t) * (0.5 + t) * float(pose.tail[0])
		var height := lerpf(sp.at[0].y, 0.042, smoothstep(0, 0.60, t)) + sin(PI * t) * float(pose.tail[1])
		path.append(Vector3(sway, height, sp.at[0].z + 1.08 * t))
		widths.append(lerpf(0.072, 0.012, t))
	marks.tube(path, widths, INK, 6)
	return _small_beast(ink, [hide, marks], INK, 0.033)


## A scooped ear against the pale head. Its inner crescent sits on the cup,
## with no second hull in the gap between the ear and the shoulder.
static func _rival_ear(marks: Shrouds.Block, sp: Rats.Spine, side: float, angle: float) -> void:
	var head := sp.frame[8]
	var root := sp.hide(7.85, angle, -0.025)
	var out := (head.x * side + head.z * 0.64 + Vector3.UP * 0.60).normalized()
	var across := out.cross(Vector3.UP).normalized()
	var front := across.cross(out)
	var cup := root + out * 0.15
	var rim: Array[Vector3] = []
	var inner: Array[Vector3] = []
	for i in 12:
		var t := TAU * i / 12.0
		var point := out * (cos(t) * 0.17) + across * (sin(t) * (0.136 + cos(t) * 0.022))
		rim.append(cup + point + front * 0.034)
		inner.append(cup + point * 0.68 + front * 0.017)
	for i in 12:
		var next := (i + 1) % 12
		marks.tri(cup - front * 0.062, rim[i], rim[next], INK, cup)
		marks.quad(rim[i], rim[next], inner[next], inner[i], INK, cup - front)
		var pale := (i + (3 if side > 0 else 2)) % 12 < 5
		marks.tri(cup - out * 0.032, inner[i], inner[next], LINEN if pale else INK, cup - front)


## Flat inks keep the page from hatching the shaded side of each small part.
## Only the main silhouette gets a rim.
static func _small_beast(ink: Node, blocks: Array, rim: Color, width: float) -> ArrayMesh:
	var out := ArrayMesh.new()
	for i in 2:
		var mat: ShaderMaterial = ink.ink(Color.WHITE, rim, width if i == 0 else 0.0)
		mat.set_shader_parameter("flat_tones", true)
		blocks[i].commit(out, mat)
	return out


## Cats are cut with the Exterminators' knife (cat_meshes.gd): a black mass with
## a bone rim, its fangs in bone inside an ink line, its cuts printed flat.
static func _cat(ink: Node, pose: int) -> ArrayMesh:
	var k: RefCounted = Cats.cut(Cats.ORDER[pose])
	# Lit as it is, ink prints brown: a cat is as black as the Lead Rat.
	var coat: ShaderMaterial = ink.ink(Color(0.5, 0.5, 0.5), BONE, Cats.RIM)
	var teeth: ShaderMaterial = ink.ink(Color.WHITE, INK, Cats.RIM * 0.4)
	for m: ShaderMaterial in [coat, teeth]:
		m.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = CUTS
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([coat, teeth, cuts])


## A long-backed, piebald forest pig. The black saddle and the saw of
## bristles describe its back from above, even with its head in the dirt.
static func _pig(ink: Node, pose: int) -> ArrayMesh:
	if pose == DEAD["pig"][0]:
		var dead := Carcasses.pig()
		return _finish(ink, dead[0], dead[1], 0.06)
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var root := pose == 0
	var lift := 0.0 if root else (0.06 if pose == 1 else -0.035)
	var hip := Vector3(0, 0.80 + lift, -0.62)
	var chest := Vector3(0, 0.85 - lift, 0.45)
	b.tube([hip + Vector3(0, 0.08, -0.54), hip + Vector3(0, 0.0, -0.36), hip, hip.lerp(chest, 0.41), chest, chest + Vector3(0, 0, 0.38)], [0.09, 0.41, 0.56, 0.61, 0.64, 0.39], LINEN, 11)
	var head := chest + Vector3(-0.09 if root else 0.0, -0.25 if root else 0.10, 0.62)
	var snout := head + Vector3(0, -0.31 if root else -0.09, 0.54)
	b.tube([chest, head - Vector3.BACK * 0.13, head, head.lerp(snout, 0.55), snout], [0.48, 0.46, 0.41, 0.25, 0.18], BONE, 10)
	# Tilted disc with two deep nostrils, and a lip below it.
	var look := Vector3(0, 0.46 if root else 0.56, 0.89).normalized()
	var tip := snout + look * 0.10
	trim.tube([snout - look * 0.08, snout, tip, tip + look * 0.016], [0.14, 0.235, 0.205, 0.001], INK, 10)
	trim.tube([tip, tip + look * 0.023], [0.168, 0.001], LINEN, 10)
	for s: float in [-1.0, 1.0]:
		trim.gem(tip + look * 0.025 + Vector3(s * 0.079, 0, 0), look, 0.063, INK)
		var eye := head + Vector3(s * 0.28, 0.205, 0.16)
		trim.gem(eye, Vector3(s * 0.64, 0.65, 0.4).normalized(), 0.065, INK)
		trim.tri(eye + Vector3(-s * 0.11, 0.08, 0.05), eye + Vector3(-s * 0.08, 0.12, -0.12), eye + Vector3(s * 0.12, 0.02, -0.21), FUR, head)
		# One ear bent across its own fold, the other flung outward.
		var ear := head + Vector3(s * 0.19, 0.25, -0.14)
		var ridge := ear + Vector3(s * 0.24, 0.29 + s * lift, 0.04)
		var fold := ear + Vector3(s * 0.36, 0.24, -0.13)
		var flap := ear + Vector3(s * (0.45 if s > 0 else 0.31), 0.04 - s * lift, 0.34)
		b.tri(ear, fold, ridge, INK, head)
		b.tri(ear, ridge, flap, INK, head)
		b.tri(ridge, fold, flap, FUR, head)
		trim.tri(ridge + Vector3.UP * 0.02, ridge.lerp(fold, 0.6) + Vector3.UP * 0.02, flap.lerp(fold, 0.11) + Vector3.UP * 0.02, LINEN, head)
		var stride := s * (0.0 if root else (0.27 if pose == 1 else -0.27))
		for pair in 2:
			var joint := (hip if pair else chest) + Vector3(s * 0.34, -0.14, 0)
			var step := stride * (-1.0 if pair else 1.0)
			var toe := Vector3(s * 0.35, 0.065 + maxf(step, 0) * 0.29, joint.z + step)
			var knee := joint.lerp(toe, 0.59) + Vector3(0, 0, -0.11 if pair else 0.08)
			b.tube([joint, joint.lerp(knee, 0.55), knee, toe], [0.214, 0.163, 0.104, 0.079], LINEN, 7)
			for side: float in [-1, 1]:
				trim.tube([toe, toe + Vector3(side * 0.058, 0, 0.094), toe + Vector3(side * 0.081, -0.036, 0.154)], [0.07, 0.058, 0.01], INK, 5)
	# A piebald shoulder at the withers, then little points of hair caught
	# in the light. The cuts move with the slant of the back.
	var crest := chest + Vector3.UP * 0.54
	var rear := hip + Vector3.UP * 0.46
	trim.tube([rear - Vector3.BACK * 0.18, rear.lerp(crest, 0.50), crest, head + Vector3(0, 0.32, 0.05)], [0.04, 0.18, 0.25, 0.012], FUR, 8)
	for i in 8:
		var along := float(i) * 0.145
		var start := rear.lerp(crest, along) + Vector3.UP * (0.08 + 0.12 * along)
		var high: float = [0.14, 0.18, 0.10, 0.23, 0.16, 0.25, 0.19, 0.11][i]
		var point := start + Vector3(0.06 if i % 2 else -0.04, high, -0.24)
		b.tri(start - Vector3(0.07, 0.04, 0.08), start + Vector3(0.065, -0.06, 0.10), point, INK, chest)
		if i in [3, 5, 6]:
			trim.tri(start - Vector3(0.05, 0, 0.04), start + Vector3(0.03, 0, 0.04), point + Vector3.UP * 0.015, BONE, chest)
	for blot: Array in [[-0.55, 0.9, 0.26, 0.42, 0.0], [0.10, -0.85, 0.24, 0.40, 2.0], [0.45, 0.55, 0.14, 0.28, 5.0]]:
		Carcasses._blot(trim, blot[0], blot[1], blot[2], blot[3], blot[4])
	var curl := hip + Vector3(0, 0.10, -0.45)
	b.tube([curl, curl + Vector3(0, 0.13, -0.22), curl + Vector3(-0.14, 0.23, -0.34), curl + Vector3(-0.05, 0.37, -0.44), curl + Vector3(0.13, 0.36, -0.33), curl + Vector3(0.10, 0.23, -0.20), curl + Vector3(-0.04, 0.21, -0.29)], [0.058, 0.055, 0.051, 0.047, 0.041, 0.035, 0.006], INK, 6)
	return _finish(ink, b, trim, 0.045)


## Stray dogs are cut like the cats (dog_meshes.gd): a lean black mass with a bone
## rim, standing, two bounds, crouched to spring, in the air, and dead.
static func _dog(ink: Node, pose: int) -> ArrayMesh:
	var k: RefCounted = Dogs.cut(Dogs.ORDER[pose])
	var coat: ShaderMaterial = ink.ink(Color(0.5, 0.5, 0.5), BONE, Dogs.RIM)
	var teeth: ShaderMaterial = ink.ink(Color.WHITE, INK, Dogs.RIM * 0.4)
	for m: ShaderMaterial in [coat, teeth]:
		m.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = CUTS
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([coat, teeth, cuts])
