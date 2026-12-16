extends RefCounted
## Every drawing of the Exterminators and their Journeymen, cut on a worker thread and inked one
## a frame, long before the first of them is called (plates.gd turns the wheel).
## One set of inks per hunter, shared by all his drawings.

const PrintBudget := preload("res://scripts/modes/endless/print_budget.gd")
const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BODY := preload("res://shaders/ink/ink_exterminator.gdshader")
const EDGE := preload("res://shaders/ink/ink_exterminator_rim.gdshader")
const PRINT := preload("res://shaders/ink/ink_exterminator_print.gdshader")
const PRINT_EDGE := preload("res://shaders/ink/ink_exterminator_print_rim.gdshader")
const Pigment := preload("res://scripts/style/enemy_ink.gd")
const FLAT := preload("res://shaders/ink/ink_exterminator_flat.gdshader")
const EnemyEdge := preload("res://scripts/style/enemy_edge.gd")
const KINDS := {
	"catcher": preload("res://scripts/modes/endless/bosses/catcher_meshes.gd"),
	"doctor": preload("res://scripts/modes/endless/bosses/doctor_meshes.gd"),
	"piper": preload("res://scripts/modes/endless/bosses/piper_meshes.gd"),
	"hound": preload("res://scripts/modes/endless/bosses/hound_meshes.gd"),
	"token": preload("res://scripts/modes/endless/bosses/token_meshes.gd"),
	"executioner": preload("res://scripts/modes/endless/bosses/executioner_meshes.gd"),
	# The Harbour's own.
	"quarantine_master": preload("res://scripts/modes/endless/bosses/quarantine_master_meshes.gd"),
	"net_caster": preload("res://scripts/modes/endless/bosses/net_caster_meshes.gd"),
	# The Plague Pits' own.
	"fumigator": preload("res://scripts/modes/endless/bosses/fumigator_meshes.gd"),
	"gravedigger_captain": preload("res://scripts/modes/endless/bosses/gravedigger_captain_meshes.gd"),
	"bone_burner": preload("res://scripts/modes/endless/bosses/bone_burner_meshes.gd"),
	# The Countryside.
	"field_burner": preload("res://scripts/modes/endless/bosses/field_burner_meshes.gd"),
	"mother_of_cats": preload("res://scripts/modes/endless/bosses/mother_of_cats_meshes.gd"),
	"rat_knotter": preload("res://scripts/modes/endless/bosses/rat_knotter_meshes.gd"),
	# The First Night's, at the Town's gate.
	"gatewarden": preload("res://scripts/modes/endless/bosses/gatewarden_meshes.gd"),
	# Wrath's tar copy of the Lead Rat and its Patrons' signs (wrath.gd).
	"wrath": preload("res://scripts/modes/endless/bosses/wrath_meshes.gd"),
	# Their Journeymen, who come late in a Run (vigilance_director.gd).
	"catcher_journeyman": preload("res://scripts/modes/endless/bosses/catcher_journeyman_meshes.gd"),
	"doctor_journeyman": preload("res://scripts/modes/endless/bosses/doctor_journeyman_meshes.gd"),
	"executioner_journeyman": preload("res://scripts/modes/endless/bosses/executioner_journeyman_meshes.gd"),
	"piper_journeyman": preload("res://scripts/modes/endless/bosses/piper_journeyman_meshes.gd"),
}

static var meshes := {}             # "kind/pose" -> ArrayMesh
static var inks := {}               # kind -> [body, pale, marks, flag]
static var _pigment := {}           # kind -> the ink it was last printed in
static var _cut := {}               # "kind/pose" -> Knife, still to be inked
static var _lock := Mutex.new()
static var _task := -1
static var _halt := false


static func warm(kinds: Array = []) -> void:
	if kinds.is_empty() or _task >= 0 or DisplayServer.get_name() == "headless":
		return
	_halt = false
	_task = WorkerThreadPool.add_task(_cut_all.bind(kinds), false, "Exterminators")


static func rest() -> void:
	_halt = true
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_cut.clear()


static func _cut_all(kinds: Array) -> void:
	# The walk of each first: somebody may come early. A Journeyman comes late in
	# a Run, so his drawings are cut after all of his master's.
	for lesser: bool in [false, true]:
		for first: bool in [true, false]:
			for kind: String in KINDS:
				if kind.trim_suffix("_journeyman") not in kinds or kind.ends_with("_journeyman") != lesser:
					continue
				for pose: String in KINDS[kind].POSES:
					if _halt:
						return
					if pose.begins_with("walk") == first:
						_make(kind, pose)
				if not first:
					for pose: String in KINDS[kind].AIMED:
						if not KINDS[kind].AIMED[pose]:
							continue
						for q: int in [1, 2, 3]:
							if _halt:
								return
							_make(kind, "%s@%d" % [pose, q])


static func _make(kind: String, pose: String) -> void:
	var key := kind + "/" + pose
	_lock.lock()
	var done := _cut.has(key) or meshes.has(key)
	_lock.unlock()
	if done:
		return
	# "hit@2" is the same stroke cut for a page that sees it from behind.
	var k: Knife = KINDS[kind].cut(pose.get_slice("@", 0), int(pose.get_slice("@", 1)) if "@" in pose else 0)
	k.prepare()
	_lock.lock()
	if not meshes.has(key):
		_cut[key] = k
	_lock.unlock()


## Inks at most one of them; true while there are more.
static func turn() -> bool:
	_lock.lock()
	if _cut.is_empty() or not PrintBudget.available():
		var pending := not _cut.is_empty()
		_lock.unlock()
		return pending or (_task >= 0 and not WorkerThreadPool.is_task_completed(_task))
	var key := str(_cut.keys()[0])
	var k: Knife = _cut.get(key)
	_cut.erase(key)
	_lock.unlock()
	_commit(key, k)
	return true


## These props need the thrower's visibility settings without changing every token; what
## lies flat on the street to be walked in (the Doctor's vitriol) is printed under the walkers.
static func token_ink(pose: String) -> String:
	if pose.begins_with("vitriol"):
		return "laid"
	return "thrown" if pose in ["bottle", "torch_brand", "hellfire0", "hellfire1", "hellfire2"] else "token"


static func _commit(key: String, k: Knife) -> void:
	var kind := key.get_slice("/", 0)
	if kind == "token":
		kind = token_ink(key.get_slice("/", 1))
	var mesh := _keep(k, k.commit(ink(kind)))
	_lock.lock()
	meshes[key] = mesh
	_cut.erase(key)  # a simultaneous first-use cut may have finished too
	_lock.unlock()


## What the cutting marked (an eye's place) goes with the drawing.
static func _keep(k: Knife, mesh: ArrayMesh) -> ArrayMesh:
	for m: StringName in k.get_meta_list():
		mesh.set_meta(m, k.get_meta(m))
	return mesh


static func drawing(kind: String, pose: String) -> ArrayMesh:
	return now(kind, pose)


## A drawing that cannot wait.
static func now(kind: String, pose: String) -> ArrayMesh:
	var key := kind + "/" + pose
	if not meshes.has(key):
		_make(kind, pose)
		_lock.lock()
		var k: Knife = _cut.get(key)
		_cut.erase(key)
		_lock.unlock()
		if k:
			_commit(key, k)
	return meshes.get(key)


static func ink(kind: String) -> Array:
	if not inks.has(kind):
		var figures := Figures.new()
		var cut: Script = KINDS["token" if kind in ["thrown", "laid"] else kind]
		var rim: float = cut.RIM
		var marks := ShaderMaterial.new()
		marks.shader = FLAT
		marks.set_shader_parameter("tint", Color.WHITE)
		inks[kind] = [figures.ink(Color.WHITE, Figures.BONE, rim), figures.ink(Color.WHITE, Figures.INK, rim * 0.5), marks,
			figures.ink(Color.WHITE, Figures.INK, rim * 0.5)]
		figures.free()
		for m: ShaderMaterial in [inks[kind][0], inks[kind][1], inks[kind][3]]:
			m.shader = BODY
			(m.next_pass as ShaderMaterial).shader = EDGE
		# A hunter known by his pale (the Harbour's two) prints it flat: in lantern's dark
		# a shaded bone sinks to black and takes his likeness with it.
		if cut.get_script_constant_map().get("FLAT_PALE", false):
			(inks[kind][1] as ShaderMaterial).set_shader_parameter("flat_tones", true)
		# The line round what is pale is half as wide, and round a flag.
		for i: int in [1, 3]:
			(inks[kind][i].next_pass as ShaderMaterial).set_shader_parameter("rim_pixels", 1.6)
		for m: ShaderMaterial in inks[kind]:
			_print(m)
		# A flag's cloth (knife.gd) is printed over the page near as well as far, so that
		# its yellow stays: the one colour the page would not keep. Nobody else has one.
		(inks[kind][3].next_pass.next_pass as ShaderMaterial).set_shader_parameter("print_from", 0.0)
		# A hunter or his hound fights back: a thin line in his ink round all of him, last
		# of all, outside each ink's own rim. A dead hound loses it (hound.gd).
		if kind not in ["token", "thrown", "laid"] and EnemyEdge.on():
			for i in 3:
				var last: ShaderMaterial = inks[kind][i]
				while last.next_pass:
					last = last.next_pass as ShaderMaterial
				last.next_pass = EnemyEdge.edge([rim, rim * 0.5, 0.0][i], [3.4, 1.6, 0.0][i])
	return inks[kind]


## From far off he is printed again over the page: every ink of him, and its line.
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


## The line round him, near and far.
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
