extends Node3D
## The street weapons and the Abominations, in bold flat tones inside a rim, the
## way the HUD's woodcut stamps are cut: black bodies rimmed in bone, bone bodies
## rimmed in ink. Shared meshes, one batch each. Poses step at twelve drawings a
## second, and whatever would hide the Lead Rat opens along the hatch.
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Ships := preload("res://scripts/modes/endless/ship_meshes.gd")
const Preys := preload("res://scripts/modes/endless/prey_figures.gd")
const Mother := preload("res://scripts/modes/endless/mother_meshes.gd")
const Young := preload("res://scripts/modes/endless/young_meshes.gd")
const Cows := preload("res://scripts/modes/endless/cow_meshes.gd")
const Cauls := preload("res://scripts/modes/endless/caul_meshes.gd")
const BODY := preload("res://shaders/ink/ink_titan.gdshader")
const RIM := preload("res://shaders/ink/ink_titan_rim.gdshader")
const BONE := Color("f4e6c3")
const OLD_BONE := Color("d9c69c")
const INK := Color("191512")
const FUR := Color("3a302a")
## key -> slots
const POOLS := {"bundle": 72, "rag": 48, "caul": 24, "caul_torn": 48, "bell": 12, "hand": 8,
	"stitch": 24, "beam": 720, "link": 64, "bone_bar": 320,
	"hull": 6, "cow_fall": 14, "cow_lying": 14, "mast": 8, "main": 2, "castle": 6, "oar": 64, "anchor": 1, "wave0": 6, "wave1": 6, "wave2": 6, "swell0": 24, "swell1": 24, "swell2": 24}
## Immutable figure meshes cached across Runs in one session (POOLS + Mother + Young).
## Each Run still builds its own MultiMesh instances and counts.
static var _mesh_cache := {}
var cache_hit := false

var pools := {}
var counts := {}
var _batches := {}
var _running := PackedStringArray()
var _runs := 0
var _drawing := 0
var _beams := 0
## What lies where it fell and keeps its own count.
const LYING := ["beam", "rag", "caul_torn"]
var _lying := {"rag": 0, "caul_torn": 0}


static func clear_cache() -> void:
	_mesh_cache.clear()


func _ready() -> void:
	var all_cached := true
	for key: String in POOLS:
		var mesh: Mesh = _mesh_cache.get(key) as Mesh
		if mesh == null:
			all_cached = false
			match key:
				"bundle": mesh = Shrouds.bundle(self, BONE, INK, INK, INK, 0.05)

				"rag": mesh = Shrouds.rag(self, BONE, INK, INK, 0.04)
				"caul", "caul_torn": mesh = Cauls.mesh(self, key)
				"hull": mesh = Ships.hull(self)
				"mast": mesh = Ships.mast(self)
				"main": mesh = Ships.mast(self, true)
				# The Siege of Caffa throws the plague dead (cows.gd keeps the cow's name).
				"cow_fall", "cow_lying": mesh = Shrouds.plague_dead(self)
				"castle": mesh = Ships.castle(self)
				"oar": mesh = Ships.oar(self)
				"anchor": mesh = Ships.anchor(self)
				"wave0", "wave1", "wave2": mesh = Ships.wave(self, int(key))
				"swell0", "swell1", "swell2": mesh = Ships.swell(self, int(key))
				"bell": mesh = _bell()
				"hand": mesh = _clock_hand()
				"stitch": mesh = _box(Vector3(0.12, 0.09, 0.75), BONE, INK, 0.05)

				"beam": mesh = _box(Vector3(1, 1, 1), Color("4f4236"), BONE, 0.11)
				"bone_bar": mesh = _box(Vector3(0.22, 0.2, 1.0), BONE, INK, 0.06)
				"link": mesh = _box(Vector3(0.22, 0.2, 1.0), FUR, BONE, 0.05)
			_mesh_cache[key] = mesh
		pool(key, mesh, POOLS[key], key in ["bell", "hull", "mast", "cow_fall", "cow_lying"])
		LoadingScreen.pump()   # the loading screen's ring, while a run sets itself up
	cache_hit = all_cached
	Rats.fill(self)
	for pose in 4:
		_running.append("rat%d" % pose)
	# The Black Mother and her Dark Young are cut on other threads and inked one
	# drawing a frame; any already inked in an earlier Run are reused directly.
	_pending_keys.clear()
	_pending_mother.clear()
	for key: String in Mother.KEYS:
		if _mesh_cache.has(key):
			pool(key, _mesh_cache[key] as Mesh, Mother.slots(key), false)
		else:
			pool(key, ArrayMesh.new(), Mother.slots(key), false)
			_pending_keys.append(key)
			_pending_mother.append(true)
	for key: String in Young.KEYS:
		if _mesh_cache.has(key):
			pool(key, _mesh_cache[key] as Mesh, Young.slots(key), false)
		else:
			pool(key, ArrayMesh.new(), Young.slots(key), false)
			_pending_keys.append(key)
			_pending_mother.append(false)
	if _pending_keys.is_empty():
		set_process(false)
	else:
		_cut.resize(_pending_keys.size())
		_mother = WorkerThreadPool.add_group_task(_cut_one, _cut.size(), 2, false, "Black Mother")

var _mother := -1
var _cut: Array = []
var _pending_keys: Array[String] = []
var _pending_mother: Array[bool] = []
var _inked := 0

## One drawing of hers or her young's, on a worker thread.
func _cut_one(i: int) -> void:
	_cut[i] = Mother.prepared(_pending_keys[i]) if _pending_mother[i] else Young.prepared(_pending_keys[i])

func _process(_delta: float) -> void:
	if _mother >= 0 and not Run.group_done(_mother):
		return
	if _mother >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_mother)
		_mother = -1
	var key := _pending_keys[_inked]
	var mesh: Mesh = Mother.ink(self, _cut[_inked]) if _pending_mother[_inked] else Young.ink(self, _cut[_inked])
	_mesh_cache[key] = mesh
	(pools[key] as MultiMesh).mesh = mesh
	_inked += 1
	if _inked == _cut.size():
		_cut.clear()
		_pending_keys.clear()
		_pending_mother.clear()
		set_process(false)

func _exit_tree() -> void:
	if _mother >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_mother)
		_mother = -1

## One batch of `slots` of a mesh, drawn by place() under `key` from then on.
func pool(key: String, mesh: Mesh, slots: int, shadow: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = slots
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 80, 2e5))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Persistent marks manage their own counts. Keep unused weapon poses out
	# of the renderer's street-wide visibility and shadow lists.
	node.visible = key in LYING
	add_child(node)
	_batches[key] = node
	pools[key] = mm
	counts[key] = 0

## A batch that somebody else draws with: their mesh, under a key of their own.
func add_pool(key: String, mesh: Mesh, count: int) -> void:
	pool(key, mesh, count, false)

func ink(tint: Color, rim: Color, width: float, tones := true) -> ShaderMaterial:
	var body := ShaderMaterial.new()
	body.shader = BODY
	body.set_shader_parameter("tint", tint)
	body.set_shader_parameter("vertex_tones", tones)
	if width > 0.0:
		body.next_pass = self.rim(rim, width)
	return body

func rim(tint: Color, width: float) -> ShaderMaterial:
	var edge := ShaderMaterial.new()
	edge.shader = RIM
	edge.set_shader_parameter("tint", tint)
	edge.set_shader_parameter("rim_width", width)
	return edge

func _box(size: Vector3, tint: Color, rim: Color, width: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_beam(st, size, Transform3D.IDENTITY)
	st.set_material(ink(tint, rim, width, false))
	return st.commit()

## A squared timber, its corners' normals bent outward so the rim stays whole.
func _beam(st: SurfaceTool, size: Vector3, at: Transform3D) -> void:
	for face: Array in [[0, 2, 3, 1], [5, 7, 6, 4], [4, 6, 2, 0], [1, 3, 7, 5], [2, 6, 7, 3], [4, 0, 1, 5]]:
		for k: int in [0, 1, 2, 0, 2, 3]:
			var c: int = face[k]
			var corner := Vector3(1.0 if c & 1 else -1.0, 1.0 if c & 2 else -1.0, -1.0 if c & 4 else 1.0)
			st.set_normal((at.basis * corner).normalized())
			st.add_vertex(at * (corner * size * 0.5))

func _timber(st: SurfaceTool, from: Vector3, to: Vector3, width: float) -> void:
	var along := to - from
	var up := Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.RIGHT
	_beam(st, Vector3(width, width, along.length()), Transform3D(Basis.looking_at(along, up), (from + to) * 0.5))

## A long, arrow-tipped hand of the clock. The open centre leaves the Lead Rat
## exposed; the rest of it is thigh bones laid end to end.
func _clock_hand() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := 2.4
	while z < 8.0:
		_timber(st, Vector3(0, 0, z), Vector3(0, 0, z + 1.5), 0.3)
		for end: float in [z + 0.05, z + 1.45]:
			for x: float in [-0.2, 0.2]:
				_beam(st, Vector3(0.36, 0.36, 0.36), Transform3D(Basis(Vector3.UP, 0.78), Vector3(x, 0, end)))
		z += 1.62
	st.set_material(ink(BONE, INK, 0.06, false))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A solid head, as on a church clock.
	for level in 2:
		var y := 0.18 if level else -0.18
		var head := [Vector3(0, y, 10.0), Vector3(1.25, y, 7.3), Vector3(0, y, 7.9), Vector3(-1.25, y, 7.3)]
		for k: int in ([0, 2, 1, 0, 3, 2] if level else [0, 1, 2, 0, 2, 3]):
			st.set_normal((head[k] - Vector3(0, 0, 8.2)).normalized())
			st.add_vertex(head[k])
	st.set_material(ink(INK, BONE, 0.2, false))
	st.commit(mesh)
	return mesh

func _cast(st: SurfaceTool, profile: Array, colours: Array) -> void:
	for row in profile.size() - 1:
		for side in 18:
			for corner in [0, 1, 2, 2, 1, 3]:
				var p: Vector2 = profile[row + (corner >> 1)]
				var a: float = TAU * (side + (corner % 2)) / 18
				var slope: Vector2 = (profile[row + 1] - profile[row]).orthogonal().normalized()
				st.set_color(colours[row])
				st.set_normal(Vector3(cos(a) * slope.x, slope.y, sin(a) * slope.x))
				st.add_vertex(Vector3(cos(a) * p.x, p.y, sin(a) * p.x))

## The dark interior and bright flared lip stay visible as the swinging mouth
## faces the camera. The clapper protrudes and the crown has a cast collar.
func _bell() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var metal := Color("4a4038")
	_cast(st, [Vector2(0, 1.4), Vector2(0.11, 1.38), Vector2(0.12, 1.13), Vector2(0.36, 1.06), Vector2(0.5, 0.90),
			Vector2(0.52, 0.82), Vector2(0.48, 0.79), Vector2(0.60, 0.40), Vector2(0.64, 0.34), Vector2(0.70, 0.20),
			Vector2(0.87, 0.12), Vector2(0.86, 0)],
			[metal, metal, metal, metal, BONE, metal, metal, BONE, metal, metal, BONE])
	st.set_material(ink(Color.WHITE, BONE, 0.045))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cast(st, [Vector2(0.86, 0), Vector2(0.72, 0.05), Vector2(0.44, 0.60), Vector2(0, 0.72)], [BONE, INK, INK])
	_cast(st, [Vector2(0.08, 0.61), Vector2(0.12, -0.07), Vector2(0.21, -0.17), Vector2(0.17, -0.32), Vector2(0, -0.37)], [OLD_BONE, BONE, BONE, BONE])
	st.set_material(ink(Color.WHITE, BONE, 0.0))
	st.commit(mesh)
	return mesh

## A wreck leaves a few timbers lying flat, until enough more have fallen.
func rubble(at: Vector3, yaw: float, span: Vector2) -> void:
	var mm: MultiMesh = pools["beam"]
	var turn := Basis(Vector3.UP, yaw)
	for k in 5:
		var out := Vector3(randf_range(-1.0, 1.0) * span.x, 0, randf_range(-1.0, 1.0) * span.y)
		var long := randf_range(1.2, 2.6)
		var width := randf_range(0.16, 0.26)
		var lie := turn * Basis.from_euler(Vector3(0, randf_range(-0.6, 0.6) + PI * 0.5 * (k % 2), 0))
		mm.set_instance_transform(_beams % POOLS["beam"], Transform3D(lie * Basis.from_scale(Vector3(width, 0.06, long)), Vector3(at.x, 0.04 + 0.03 * k, at.z) + turn * out))
		_beams += 1
	mm.visible_instance_count = mini(_beams, POOLS["beam"])

func begin(lead: Vector3) -> void:
	for key in counts:
		counts[key] = 0
	_runs = 0
	_drawing = floori(Run.now_ms() * 0.012)
	RenderingServer.global_shader_parameter_set("endless_lead_at", lead)

## "rat" is whichever drawing of the gallop the next rat is at.
func place(key: String, xf: Transform3D) -> void:
	if key == "rat":
		key = _running[(_runs * 3 + _runs / 4 + _drawing) & 3]
		_runs += 1
	var n: int = counts[key]
	var mm: MultiMesh = pools[key]
	if n < mm.instance_count:
		mm.set_instance_transform(n, xf)
		counts[key] = n + 1

func draw_body(key: String, pos: Vector3, yaw: float, lean: float, size: float, pitch := 0.0) -> void:
	place(key, Transform3D(Basis.from_euler(Vector3(pitch, yaw, lean)).scaled(Vector3.ONE * size), pos))

## One of the Black Mother's Dark Young, at `drawing` drawings of its walk or of
## the ring, turned `yaw` from facing the page. It rocks off one hoof onto the other
## as the drawing says, thrown back like everything in the street so that its
## mouth looks up at the page.
func draw_young(pos: Vector3, yaw: float, drawing: int, size: float, ringing := false) -> void:
	var number := Young.at(drawing, ringing)
	var lean: float = Young.POSES[number]["lean"]
	var rock := lean * 0.5
	var stand := Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.BACK, rock) * Basis(Vector3.UP, yaw)
	place(Young.KEYS[number], Transform3D(stand.scaled(Vector3.ONE * size), pos + Vector3.UP * absf(rock) * 0.5 * size))

## What a burst thing leaves lying, until enough more have burst: her torn caul,
## or ("rag") the sheet a tipped cart's dead were sewn in.
func drop_rag(at: Vector3, size: float, key := "caul_torn") -> void:
	var mm: MultiMesh = pools[key]
	var n: int = _lying[key]
	mm.set_instance_transform(n % POOLS[key], Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * size), Vector3(at.x, 0.06, at.z)))
	_lying[key] = n + 1
	mm.visible_instance_count = mini(n + 1, POOLS[key])

## Share the pose sequence with the other rats already drawn in this frame.
func draw_wheel(at: Vector3, dir: Vector3, size: float, turned: float) -> void:
	_runs = StreetPoseBuffer.wheel(pools, counts, _running, _runs, _drawing, at, dir, size, turned)

## A bar from one point to another.
func draw_bar(key: String, from: Vector3, to: Vector3, width: float) -> void:
	var along := to - from
	if along.length_squared() < 0.0001:
		return
	var up := Vector3.UP if absf(along.normalized().y) < 0.95 else Vector3.RIGHT
	place(key, Transform3D(Basis.looking_at(along, up) * Basis.from_scale(Vector3(width, width, along.length())), (from + to) * 0.5))

func finish() -> void:
	for key in pools:
		if key not in LYING:
			var mm: MultiMesh = pools[key]
			if mm.visible_instance_count != counts[key]:
				mm.visible_instance_count = counts[key]
				_batches[key].visible = counts[key] > 0
