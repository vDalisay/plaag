extends RefCounted
## Every drawing of the quest sites and of the Lead Rat's moves, cut on a worker
## thread and put into its pool at one a frame, in the order they can be met.

const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Sites := preload("res://scripts/modes/endless/site_meshes.gd")
const Moves := preload("res://scripts/modes/endless/move_meshes.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
## Pool -> how many of it there may be; everything else has three.
const SLOTS := {
	"foot/town": 9, "foot/harbour": 9, "foot/pits": 9, "foot/countryside": 9, "foot/abbey": 9,
	"hanged": 12, "dead": 56, "dead1": 56, "crow": 12, "crow1": 12, "stake": 15, "stake1": 15, "stake_down": 15,
	"candle0": 12, "candle1": 12, "candle2": 12, "candle_out": 12, "veil": 40,
	"move/after0": 4, "move/after1": 4, "move/after2": 4, "move/rake0": 8, "move/rake1": 8, "move/rake2": 8,
	"move/hole0": 2, "move/hole1": 2, "move/hole2": 2, "move/heave0": 2, "move/heave1": 3, "move/heave2": 6, "move/heave3": 10,
	"move/tile0": 6, "move/tile1": 6, "move/tile2": 6, "move/link": 40, "move/slam0": 14, "move/slam1": 14, "move/slam2": 14, "move/slam3": 14,
}
const SMALL := ["hanged", "dead", "dead1", "crow", "crow1", "stake", "stake1", "stake_down", "candle0", "candle1", "candle2", "candle_out", "veil"]
## Too low, or too hot, to cast a shadow.
const LOW := ["fire", "smoke", "bed", "candle", "veil", "move/"]

static var _cut := {}               # pool -> Knife, cut and not yet inked
static var _meshes := {}            # pool -> ArrayMesh, kept for the next run
static var _inks := {}
static var _lock := Mutex.new()
static var _task := -1
static var _halt := false


static func warm() -> void:
	if _task >= 0 or DisplayServer.get_name() == "headless":
		return
	_halt = false
	_task = WorkerThreadPool.add_task(_cut_all, false, "Quest sites")


static func rest() -> void:
	_halt = true
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


static func _cut_all() -> void:
	for name: String in Sites.POSES:
		if _halt:
			return
		_make(name, Sites.cut.bind(name))
	for name: String in Moves.POSES:
		if _halt:
			return
		_make("move/" + name, Moves.cut.bind(name))


static func _make(key: String, how: Callable) -> void:
	_lock.lock()
	var done := _cut.has(key) or _meshes.has(key)
	_lock.unlock()
	if done:
		return
	var k: Knife = how.call()
	k.prepare()
	_lock.lock()
	_cut[key] = k
	_lock.unlock()


## Puts at most one more drawing into the pools; false when there are none left.
static func turn(figures: Node3D) -> bool:
	for key: String in _meshes:
		if not figures.holds(key):
			_pool(figures, key)
			return true
	_lock.lock()
	var key := "" if _cut.is_empty() else str(_cut.keys()[0])
	var k: Knife = _cut.get(key)
	_cut.erase(key)
	_lock.unlock()
	if k:
		_meshes[key] = k.commit(_ink(key))
		_pool(figures, key)
		return true
	return _meshes.size() < Sites.POSES.size() + Moves.POSES.size()


static func _pool(figures: Node3D, key: String) -> void:
	var low := LOW.any(func(p: String) -> bool: return key.begins_with(p))
	figures.pool(key, _meshes[key], SLOTS.get(key, 3), not low)


## Sites open round the Lead Rat as houses do; a move is drawn over what it passes.
static func _ink(key: String) -> Array:
	var kind := "fire" if key.begins_with("fire") or key.begins_with("smoke") else "move" if key.begins_with("move/") else "veil" if key == "veil" else "small" if key in SMALL else "site"
	if _inks.has(kind):
		return _inks[kind]
	var figures := Figures.new()
	var rim: float = {"move": Moves.RIM, "veil": 0.075, "small": 0.085, "fire": 0.10, "site": Sites.RIM}[kind]
	var marks := ShaderMaterial.new()
	marks.shader = FLAT
	marks.set_shader_parameter("tint", Color.WHITE)
	_inks[kind] = [figures.ink(Color.WHITE, Figures.BONE, rim), figures.ink(Color.WHITE, Figures.INK, rim * 0.5), marks]
	figures.free()
	if kind in ["move", "veil", "fire"]:
		for m: ShaderMaterial in _inks[kind]:
			var layer := m
			while layer:
				layer.set_shader_parameter("window_radius", 0.0)
				layer.set_shader_parameter("lift", {"move": 1.3, "veil": 1.6, "fire": 2.6}[kind])
				layer = layer.next_pass as ShaderMaterial
	return _inks[kind]
