extends RefCounted
## Every drawing of the Elites, cut on a worker thread when one of them is first
## put in the street and inked one a frame, as bosses/foundry.gd does for the
## Exterminators. One set of inks per kind, shared by all its drawings.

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

static var meshes := {}             # "kind/pose" -> ArrayMesh
static var inks := {}               # kind -> [body, pale, marks]
static var _pigment := {}           # kind -> the ink it was last printed in
static var _cut := {}               # "kind/pose" -> Knife, still to be inked
static var _asked := {}
static var _wanted: Array[String] = []
static var _lock := Mutex.new()
static var _task := -1
static var _halt := false


## Cut all of a kind, its walk first.
static func warm(kind: String) -> void:
	_ask(kind)


## Cut an Anointed's drawings of a kind too (Play.anointed()), once its plain ones are.
static func bless(kind: String) -> void:
	_ask(kind + "+")


static func _ask(what: String) -> void:
	if _asked.has(what) or DisplayServer.get_name() == "headless":
		return
	_asked[what] = true
	_lock.lock()
	_wanted.append(what)
	_lock.unlock()
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	if _task < 0:
		_halt = false
		_task = WorkerThreadPool.add_task(_cut_all, false, "Elites")


static func rest() -> void:
	_halt = true
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	# What was not finished is asked for again.
	for what: String in _asked.keys():
		if not meshes.has(_last(what)):
			_asked.erase(what)
	_wanted.clear()


## The key of the last drawing cut for a kind (or its Anointed, "kind+").
static func _last(what: String) -> String:
	if what.ends_with("+"):
		var kind := what.trim_suffix("+")
		var last: String = Play.anointed(kind).back()
		return kind + "/" + last
	return what + "/dead"


static func _cut_all() -> void:
	while not _halt:
		_lock.lock()
		var what: String = "" if _wanted.is_empty() else _wanted.pop_front()
		_lock.unlock()
		if what == "":
			return
		var kind := what.trim_suffix("+")
		var poses: Array = Play.KINDS[kind].POSES.keys() + ["dead"]
		if what.ends_with("+"):
			poses = Play.anointed(kind)
		poses.sort_custom(func(a: String, b: String) -> bool: return int(a.begins_with("walk")) > int(b.begins_with("walk")))
		for pose: String in poses:
			if _halt:
				return
			_make(kind, pose)


## `pose` may end "+a" or "+r": the drawing with an Anointed's glory on it (anoint.gd).
static func _make(kind: String, pose: String) -> void:
	var key := kind + "/" + pose
	_lock.lock()
	var done := _cut.has(key) or meshes.has(key)
	_lock.unlock()
	if done:
		return
	var plain := pose.get_slice("+", 0)
	var k: Knife = Play.KINDS[kind].cut("fall3" if plain == "dead" else plain)
	if plain != pose:
		Anoint.glory(k, kind, pose.ends_with("+r"))
	if pose == "dead":
		for i in k.dark.colors.size():
			k.dark.colors[i] = BLED
		for i in k.marks.colors.size():
			k.marks.colors[i] = Knife.INK
	k.prepare()
	_lock.lock()
	_cut[key] = k
	_lock.unlock()


## Inks at most one of them.
static func turn() -> void:
	_lock.lock()
	var key := "" if _cut.is_empty() else str(_cut.keys()[0])
	var k: Knife = _cut.get(key)
	_cut.erase(key)
	if k:
		meshes[key] = k.commit(_mats(key))
	_lock.unlock()


static func _mats(key: String) -> Array:
	var mats := ink(key.get_slice("/", 0))
	return [mats[1], mats[1], mats[2]] if key.ends_with("/dead") else mats


## A drawing that cannot wait. `pose` may end "+a" or "+r" (_make()).
static func now(kind: String, pose: String) -> ArrayMesh:
	var key := kind + "/" + pose
	if not meshes.has(key):
		_make(kind, pose)
		_lock.lock()
		var k: Knife = _cut.get(key)
		_cut.erase(key)
		if k:
			meshes[key] = k.commit(_mats(key))
		_lock.unlock()
	return meshes.get(key)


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
