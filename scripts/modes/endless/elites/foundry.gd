extends RefCounted
## Every drawing of the Elites, cut on a worker thread when one of them is first
## put in the street and inked one a frame, as bosses/foundry.gd does for the
## Exterminators. One set of inks per kind, shared by all its drawings.

const Bosses := preload("res://scripts/modes/endless/bosses/foundry.gd")
const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Play := preload("res://scripts/modes/endless/elites/play.gd")
const Anoint := preload("res://scripts/modes/endless/elites/anoint.gd")
const FLAT := preload("res://shaders/ink/ink_exterminator_flat.gdshader")
const BODY := preload("res://shaders/ink/ink_exterminator.gdshader")
const EDGE := preload("res://shaders/ink/ink_exterminator_rim.gdshader")
const PRINT := preload("res://shaders/ink/ink_exterminator_print.gdshader")
const PRINT_EDGE := preload("res://shaders/ink/ink_exterminator_print_rim.gdshader")
const Pigment := preload("res://scripts/style/enemy_ink.gd")
const EnemyEdge := preload("res://scripts/style/enemy_edge.gd")
## The dead are the print turned over: pale, cut in black, so rats read on them.
const BLED := Color("d6c7a3")
## The drawings of the dead and the fall each is cut from: felled up the page, a Bear lies
## as it fell, from behind.
const DEAD := {"dead": "fall3", "dead_up": "fall_up3"}

## Stage asks meshes.get("kind/pose") as it draws. With a physics tick
## on every frame there may be no background upload slot at all, so a
## missing drawing must take exactly the same path as now().
class PoseLookup:
	var _fetch: Callable

	func _init(fetch: Callable) -> void:
		_fetch = fetch

	func _get(property: StringName) -> Variant:
		var key := String(property)
		if "/" not in key:
			return null
		var kind := key.get_slice("/", 0)
		var pose := key.get_slice("/", 1)
		if not Play.KINDS.has(kind) or not Play.KINDS[kind].POSES.has(DEAD.get(pose, pose.get_slice("+", 0))):
			return null
		return _fetch.call(kind, pose)


static var meshes := PoseLookup.new(now)
static var _meshes := {}             # "kind/pose" -> ArrayMesh
static var inks := {}               # kind -> [body, pale, marks]
static var _pigment := {}           # kind -> the ink it was last printed in
static var _queue := Bosses.CutQueue.new(_make)


## The drawings of `kind` dead.
static func dead(kind: String) -> Array:
	return DEAD.keys().filter(func(d: String) -> bool: return Play.KINDS[kind].POSES.has(DEAD[d]))


static func warm(kind: String) -> void:
	_ask(kind)


static func arriving(kind: String) -> void:
	warm(kind)
	_queue.first(kind)


static func bless(kind: String) -> void:
	_ask(kind + "+")


static func _ask(what: String) -> void:
	if _queue.asked.has(what) or DisplayServer.get_name() == "headless":
		return
	_queue.asked[what] = true
	var kind := what.trim_suffix("+")
	var poses: Array = Play.anointed(kind) if what.ends_with("+") else Play.KINDS[kind].POSES.keys() + dead(kind)
	var keys: Array[String] = []
	for first: bool in [true, false]:
		for pose: String in poses:
			if (pose.begins_with("walk") or pose.begins_with("idle")) == first and not _meshes.has(kind + "/" + pose):
				keys.append(kind + "/" + pose)
	_queue.enqueue(keys)
	ink(kind)


static func rest() -> void:
	_queue.rest()


static func _make(key: String) -> Knife:
	var kind := key.get_slice("/", 0)
	var pose := key.get_slice("/", 1)
	var plain := pose.get_slice("+", 0)
	var k: Knife = Play.KINDS[kind].cut(DEAD.get(plain, plain))
	if plain != pose:
		Anoint.glory(k, kind, pose.ends_with("+r"))
	if DEAD.has(pose):
		for i in k.dark.colors.size():
			k.dark.colors[i] = BLED
		for i in k.marks.colors.size():
			k.marks.colors[i] = Knife.INK
	k.prepare()
	return k


static func turn() -> void:
	_queue.turn(_commit)


static func _commit(key: String, k: Knife) -> void:
	var start := Time.get_ticks_usec()
	var mesh := k.commit(_mats(key))
	_meshes[key] = mesh
	Bosses.CutQueue.hitch("commit", key, start)


static func _mats(key: String) -> Array:
	var mats := ink(key.get_slice("/", 0))
	return [mats[1], mats[1], mats[2]] if DEAD.has(key.get_slice("/", 1)) else mats


## A drawing that cannot wait. `pose` may end "+a" or "+r" (_make()).
static func now(kind: String, pose: String) -> ArrayMesh:
	var key := kind + "/" + pose
	if not _meshes.has(key):
		_commit(key, _queue.take(key))
	return _meshes.get(key)


static func ink(kind: String) -> Array:
	if not inks.has(kind):
		var figures := Figures.new()
		var rim: float = Play.KINDS[kind].RIM
		var marks := ShaderMaterial.new()
		marks.shader = FLAT
		marks.set_shader_parameter("tint", Color.WHITE)
		inks[kind] = [figures.ink(Color.WHITE, Figures.BONE, rim), figures.ink(Color.WHITE, Figures.INK, rim * 0.5), marks]
		figures.free()
		for m: ShaderMaterial in inks[kind].slice(0, 2):
			m.shader = BODY
			(m.next_pass as ShaderMaterial).shader = EDGE
		(inks[kind][1].next_pass as ShaderMaterial).set_shader_parameter("rim_pixels", 1.6)
		for m: ShaderMaterial in inks[kind]:
			_print(m)
		# They fight back: a thin line in the enemy's ink round all of them, last of all,
		# outside each ink's own rim. The fallen lose it (stage.gd).
		for i in 3:
			_edge(inks[kind][i], [rim, rim * 0.5, 0.0][i], [3.4, 1.6, 0.0][i])
	return inks[kind]


static func _edge(m: ShaderMaterial, rim: float, rim_pixels: float) -> void:
	if not EnemyEdge.on():
		return
	var last := m
	while last.next_pass:
		last = last.next_pass as ShaderMaterial
	last.next_pass = EnemyEdge.edge(rim, rim_pixels)


## From far off they are printed again over the page, as the Exterminators are.
static func _print(m: ShaderMaterial) -> void:
	var edge := m.next_pass as ShaderMaterial
	var last := edge if edge else m
	for from: ShaderMaterial in ([m, edge] if edge else [m]):
		var again := from.duplicate() as ShaderMaterial
		again.next_pass = null
		again.shader = PRINT_EDGE if from == edge else PRINT
		again.render_priority = 5
		last.next_pass = again
		last = again


## The line round them, near and far.
static func rim(kind: String, colour: Color) -> void:
	var edge := ink(kind)[0].next_pass as ShaderMaterial
	edge.set_shader_parameter("tint", colour)
	(edge.next_pass.next_pass as ShaderMaterial).set_shader_parameter("tint", colour)


static func pigment(kind: String) -> void:
	if _pigment.get(kind, "") != Pigment.current:
		_pigment[kind] = Pigment.current
		each(kind, "pigment", Pigment.printed())
		each(kind, "edge_ink", EnemyEdge.ink())


## Every ink of a kind and the lines round them.
static func each(kind: String, what: String, value: Variant) -> void:
	for m: ShaderMaterial in ink(kind):
		var pass_ink := m
		while pass_ink:
			pass_ink.set_shader_parameter(what, value)
			pass_ink = pass_ink.next_pass as ShaderMaterial
