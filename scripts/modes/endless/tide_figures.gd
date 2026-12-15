extends Node3D
## The breaker on the page: one block of tide_meshes.gd for each crest, twelve
## drawings a second, and the Colony's own rats running into it and home again.
## A wave is known by its profile, so the page always sees it: the picture stands on
## the ground it sweeps, its foot at the near edge, and curls the way it rolls.
const Meshes := preload("res://scripts/modes/endless/tide_meshes.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const RAT := preload("res://shaders/ink/ink_tide_rat.gdshader")
const RAT_RIM := preload("res://shaders/ink/ink_tide_rat_rim.gdshader")
const SLOTS := 2048
const CRESTS := 3
const PRINTS := 13 + Meshes.FLAT        # its drawings from its side, then from behind
const RIM := 0.05
## It is drawn higher than it is, and laid back, so that the page sees its face.
const TALL := 1.15
const LAID := 0.62
const LONG := 0.52

var _fur: Array[ShaderMaterial] = []
var _ground: ImageTexture
var _count := 0
var _runners: MultiMesh
var _waves: Array[MultiMesh] = []       # every print, and then every one of them mirrored
var _hand := 1.0
var _along := true                      # it rolls across the page, not up or down it
var _behind := false
var _cuts := []
var _task := -1
var _inked := 0
var _inks: Array[ShaderMaterial] = []
var _stands: Array[Array] = []          # [transform, drawing] of each crest, for who rides it
## Turned on the Colony (Wrath, draw(foe)): its own prints, cut on the workers the first
## time a Wrath asks for them and each inked as it is first drawn (tide_meshes.gd cut(foe)).
var _foe_waves: Array[MultiMesh] = []
var _foe_cuts := []
var _foe_task := -1
var _foe_inks: Array[ShaderMaterial] = []


func setup() -> void:
	hide()
	_ground = ImageTexture.create_from_image(Image.create_empty(64, SLOTS / 64, false, Image.FORMAT_RGBF))
	_runners = _herd()
	for rim: Color in [Meshes.BONE, Meshes.BONE, Meshes.INK]:
		var ink: ShaderMaterial = get_parent().ink(Color.WHITE, rim, RIM if rim == Meshes.BONE else RIM * 0.6)
		ink.set_shader_parameter("flat_tones", true)
		ink.set_shader_parameter("lift", Rats.LIFT)
		(ink.next_pass as ShaderMaterial).set_shader_parameter("lift", Rats.LIFT)
		_inks.append(ink)
	_cuts.resize(PRINTS)
	_task = WorkerThreadPool.add_group_task(func(k: int) -> void:
		_cuts[k] = Meshes.both(k % Meshes.DRAWINGS.size(), k >= Meshes.DRAWINGS.size()), PRINTS)


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_task)
	if _foe_task >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_foe_task)
		_foe_task = -1


## Inks one drawing a frame. Says whether all of them are there. `foe` (Wrath): whether
## its own prints are cut (on the workers, from the first time it asks); each is then
## inked as it is first drawn.
func ready_to_print(foe := false) -> bool:
	if foe:
		_prepare_foe()
		if _foe_task >= 0:
			if not Run.group_done(_foe_task):
				return false
			WorkerThreadPool.wait_for_group_task_completion(_foe_task)
			_foe_task = -1
		return true
	if _inked == 2 * PRINTS:
		return true
	if _task >= 0:
		if not Run.group_done(_task):
			return false
		WorkerThreadPool.wait_for_group_task_completion(_task)
		_task = -1
	var mesh := ArrayMesh.new()
	var of := _inked % PRINTS
	var side := 0 if _inked == of else 3
	for k in 3:
		_cuts[of][side + k].commit(mesh, _inks[k])
	_waves.append(_batch(mesh, CRESTS))
	_inked += 1
	if _inked == 2 * PRINTS:
		_cuts.clear()
	return _inked == 2 * PRINTS


func _prepare_foe() -> void:
	if _foe_task >= 0 or not _foe_waves.is_empty():
		return
	_foe_waves.resize(2 * PRINTS)
	var cuts := []
	cuts.resize(PRINTS)
	_foe_cuts = cuts
	_foe_task = WorkerThreadPool.add_group_task(func(k: int) -> void:
		cuts[k] = Meshes.both(k % Meshes.DRAWINGS.size(), k >= Meshes.DRAWINGS.size(), true), PRINTS, -1, false, "Wrath's tide")
	# Its own inks, so the player's own Tide's stay as they are: over the Colony's marks,
	# in the Exterminators' inks, as the other turned beasts (beast_figures.gd).
	for ink in _inks:
		_foe_inks.append(_copy(ink))


static func _copy(ink: ShaderMaterial) -> ShaderMaterial:
	var copy := ink.duplicate() as ShaderMaterial
	if ink.next_pass:
		copy.next_pass = _copy(ink.next_pass as ShaderMaterial)
	return copy


## Print `i` (as _waves is laid out: the drawings, then their mirrors) of a Wrath's,
## inked from the workers' cut the first time it is drawn (after ready_to_print(true)).
func _foe_print(i: int) -> MultiMesh:
	if _foe_waves[i]:
		return _foe_waves[i]
	var cut: Array = _foe_cuts[i % PRINTS]
	var side := 0 if i < PRINTS else 3
	var mesh := ArrayMesh.new()
	for k in 3:
		cut[side + k].commit(mesh, _foe_inks[k])
	preload("res://scripts/modes/endless/beast_figures.gd")._above_marks(mesh)
	_foe_waves[i] = _batch(mesh, CRESTS)
	return _foe_waves[i]


func _batch(mesh: Mesh, capacity: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = capacity > CRESTS
	mm.mesh = mesh
	mm.instance_count = capacity
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-80, -25, -80), Vector3(160, 100, 160))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mm


func _herd() -> MultiMesh:
	var mesh := Rats.little(get_parent(), Rats.RUN[1], 1.0)
	for k in 2:
		var ink := ShaderMaterial.new()
		ink.shader = RAT
		mesh.surface_set_material(k, ink)
		_fur.append(ink)
	var edge := ShaderMaterial.new()
	edge.shader = RAT_RIM
	_fur[0].next_pass = edge
	_fur.append(edge)
	for ink in _fur:
		ink.set_shader_parameter("ground", _ground)
	var mm := _batch(mesh, SLOTS)
	for i in SLOTS:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(fposmod(0.5 + i * 0.8191725, 1.0), fposmod(0.5 + i * 0.6710436, 1.0), fposmod(0.5 + i * 0.5497005, 1.0), i))
	return mm


func rats(adults: PackedVector3Array, pups: PackedVector3Array) -> void:
	var bytes := adults.to_byte_array()
	bytes.append_array(pups.to_byte_array())
	bytes.resize(SLOTS * 12)
	_ground.update(Image.create_from_data(64, SLOTS / 64, false, Image.FORMAT_RGBF, bytes))
	_count = mini(adults.size() + pups.size(), SLOTS)
	for ink in _fur:
		ink.set_shader_parameter("adults", float(adults.size()))


## Which drawing a crest is at.
func _drawing(c: Dictionary, shake: int) -> int:
	match c.phase:
		"gather":
			return 0 if c.up < 0.40 else (1 if c.up < 0.85 else 2)
		"break":
			return 7 + shake if c.flat <= 0.0 else (9 if c.flat < 0.30 else 10)
		"lie", "back":
			return 11 + shake
	return 3 + 2 * clampi(floori((float(c.curl) - 0.42) / 0.14), 0, 2) + shake


## `foe`: a Wrath's, in its own prints (_foe_print).
func draw(at: Vector3, heading: Vector3, crests: Array[Dictionary], wide: float, tall: float, share: Vector2, clock: float, calm: bool, foe := false) -> void:
	for mm in _waves:
		mm.visible_instance_count = 0
	for mm in _foe_waves:
		if mm:
			mm.visible_instance_count = 0
	_stands.clear()
	_along = absf(heading.x) > (0.4 if _along else 0.6)
	_behind = not _along and heading.z < 0.0
	if absf(heading.x) > 0.25:
		_hand = signf(heading.x)
	# Its fur heaves and its rats snap on every second drawing.
	var shake := 0 if calm else roundi(clock * 12.0) / 2 % 2
	var packed := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
	var gathering := false
	for k in crests.size():
		var c := crests[k]
		var h := tall * float(c.size)
		var w := wide * float(c.size)
		var going: bool = c.phase == "back"
		packed[k] = Vector4(c.front, w, c.m, -1.0 if going else 1.0)
		gathering = gathering or c.m < 1.0
		if c.m < 0.12:
			continue
		var n := _drawing(c, shake)
		var print_at := n + (Meshes.DRAWINGS.size() if _behind and n < Meshes.FLAT else 0) + (0 if _hand > 0.0 else PRINTS)
		var mm := _foe_print(print_at) if foe else _waves[print_at]
		# It rises out of the street, and runs out into it again.
		var full := lerpf(0.45, 1.0, smoothstep(0.1, 0.9, c.m))
		var swell := 1.0
		if c.phase == "gather":
			swell = clampf(float(c.up) / float([0.34, 0.70, 1.0][n]), 0.35, 1.15)
		elif going:
			swell = maxf(0.15, c.m)
		var xf := _stand(heading, w, h, n >= Meshes.FLAT)
		# One that follows is printed behind the one before it.
		xf.origin += at + heading * float(c.front) + Vector3(0, 0.88, 0.47) * 0.08 * wide * (crests.size() - 1 - k)
		xf.basis.x *= full
		xf.basis.y *= swell
		mm.set_instance_transform(mm.visible_instance_count, xf)
		mm.visible_instance_count += 1
		_stands.append([xf, n])
	for ink in _fur:
		ink.set_shader_parameter("crest", packed)
		ink.set_shader_parameter("origin", at)
		ink.set_shader_parameter("heading", Vector2(heading.x, heading.z))
		ink.set_shader_parameter("tall", tall)
		ink.set_shader_parameter("beat", clock)
		ink.set_shader_parameter("calm", calm)
		ink.set_shader_parameter("share", share)
	_runners.visible_instance_count = (_count if Settings.effects_level > 0 else _count / 2) if gathering else 0


## A crest `w` wide and `h` high on its own ground.
func _stand(heading: Vector3, w: float, h: float, flat: bool) -> Transform3D:
	if flat:
		var turn := Basis(Vector3.UP, atan2(-heading.x, -heading.z))
		# Thrown away from the reader its arches would stand up like fingers.
		var low := lerpf(1.0, 0.55, maxf(0.0, -heading.z))
		return Transform3D(Basis(turn.x * w / Meshes.SPAN, Vector3(0, 1, -LAID) * h * TALL * low, turn.z * h), Vector3.ZERO)
	var face := Vector3(0, 0.88, 0.47)
	if _along:
		# Aslant it would lie down on its back: it keeps most of its feet under it.
		var way := Vector3(heading.x, 0, heading.z * 0.35).normalized()
		var m := signf(way.x)
		var up := Vector3(way.z * m, 0, -way.x * m)
		return Transform3D(Basis(way * LONG * w * m, up * 0.72 * w + Vector3.UP * 0.15 * w, face * 0.6 * w), up * -0.45 * w - way * 0.33 * w)
	var u := w / 2.3
	var s := 1.0 if heading.z > 0.0 else -1.0
	return Transform3D(Basis(Vector3(heading.z * s, 0, -heading.x * s * 0.35).normalized() * u, Vector3(0, 1, -LAID) * u, face * u), Vector3.ZERO)


## Where somebody it has taken lies on it: in the body of it, half sunk.
func berth(_person: Vector3, id: int) -> Transform3D:
	if _stands.is_empty():
		return Transform3D(Basis(), Vector3.INF)
	var xf: Transform3D = _stands[0][0]
	var mirror := Transform3D(Basis.from_scale(Vector3(_hand, 1, 1)), Vector3.ZERO)
	var luck := fposmod(id * 0.618034, 1.0)
	var spot := xf * mirror * (Meshes.place(_stands[0][1], 0.25 + 0.55 * luck, 0.2 + 0.7 * fposmod(id * 0.381966, 1.0)) + Vector3(0, 0, 0.02))
	return Transform3D(Basis.from_euler(Vector3(0.5 * luck, TAU * luck, 0.4)).scaled(Vector3.ONE * 1.35), spot)
