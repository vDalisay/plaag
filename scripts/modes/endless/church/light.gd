extends Node3D
## Holy light on the street, and what is drawn before it falls. One patch is one
## shape printed over the page (shaders/church/light.gdshader); the pool is small.

const Cast := preload("res://scripts/modes/endless/church/cast.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SHADER := preload("res://shaders/church/light.gdshader")
const MOST := 96
enum { ROUND, LANE, CONE, RING, JUDGE, CROSS, EYE, EYES }
enum { WARN, LIT, ASH }


class Patch extends RefCounted:
	var node: MeshInstance3D
	var ink: ShaderMaterial
	var holy := false
	var kind := ROUND
	var mode := WARN
	var at := Vector3.ZERO
	var size := Vector2(3, 1)
	var fill := 0.0
	var dying := -1.0
	var gone := false

	func put(where: Vector3, dir := Vector3.RIGHT, how := Vector2.ZERO) -> void:
		at = Vector3(where.x, 0.0, where.z)
		if how != Vector2.ZERO:
			size = how
		if ink == null:
			return
		ink.set_shader_parameter("origin", Vector2(at.x, at.z))
		ink.set_shader_parameter("dir", Vector2(dir.x, dir.z).normalized())
		ink.set_shader_parameter("size", size)
		var radius := size.x + (size.y if kind == RING else 0.0)
		var extent := Vector2(radius, radius)
		var middle := at
		if kind == LANE:
			var axis := Vector2(dir.x, dir.z).normalized()
			middle += Vector3(axis.x, 0, axis.y) * size.x * 0.5
			extent = axis.abs() * size.x * 0.5 + axis.orthogonal().abs() * size.y
		# Only shade the lane's projected bounds, including the roof displacement.
		extent += Vector2.ONE * 2.6
		node.transform = Transform3D(Basis.from_scale(Vector3(extent.x * 2.0, 1, extent.y * 2.0 + 10.0)), middle + Vector3(0, 0.05, -4.0))


	func cover(view: Rect2) -> void:
		if node:
			var c := view.get_center()
			node.transform = Transform3D(Basis.from_scale(Vector3(view.size.x + 12.0, 1, view.size.y + 24.0)), Vector3(c.x, 0.05, c.y))

	func gaps(count: int, values: Array) -> void:
		if ink:
			ink.set_shader_parameter("count", count)
			var four := values.duplicate()
			while four.size() < 4:
				four.append(Vector4.ZERO)
			ink.set_shader_parameter("gaps", four)

	## The Archangel's eyes in it, all looking at `target` (shaders/church/light.gdshader).
	func stare(target: Vector3, eyed := true) -> void:
		if ink:
			ink.set_shader_parameter("look", Vector2(target.x, target.z))
			ink.set_shader_parameter("eyed", 1.0 if eyed else 0.0)

	func hole(r: float) -> void:
		if ink:
			ink.set_shader_parameter("hole", r)

	## Its body cut, not poured: strokes of bone with the street between, the Church's ink
	## round its edge (the street foes' light; shaders/church/light.gdshader `cut_body`).
	## Nothing in it is whiter than bone.
	func cut() -> Patch:
		if ink:
			ink.set_shader_parameter("white", Cast.K_BONE)
			ink.set_shader_parameter("cut_body", 1.0)
		return self

	## Holy fire, not holy light (beta 4): when it burns it is one sheet of bone flame rimmed
	## black (the Cherub's ring and furrows). Its warning is holy light's.
	func fire() -> Patch:
		holy = true
		if ink:
			ink.set_shader_parameter("holy", 2.0)
		return self

	func warn(t: float) -> void:
		_mode(WARN)
		_fill(clampf(t, 0.0, 1.0))

	func burn() -> void:
		_mode(LIT)

	## It goes out: a charred edge, for a moment, where it burned.
	func close() -> void:
		if dying < 0.0:
			dying = 0.0
			if mode == LIT:
				_mode(ASH)

	func _mode(m: int) -> void:
		mode = m
		if ink:
			ink.set_shader_parameter("mode", m)

	func _fill(t: float) -> void:
		fill = t
		if ink:
			ink.set_shader_parameter("fill", t)


var patches: Array[Patch] = []
var _free: Array[MeshInstance3D] = []
var _clock := 0.0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Compile the holy-light shader and its Vulkan surface pipeline on the
	# opening frame instead of stalling the first net, gallop or Church mark.
	var warm := _make()
	var ink := warm.material_override as ShaderMaterial
	ink.render_priority = Layers.TELEGRAPH
	ink.set_shader_parameter("mode", ASH)
	ink.set_shader_parameter("fill", 2.0)
	ink.set_shader_parameter("origin", Vector2(1e6, 1e6))
	ink.set_shader_parameter("size", Vector2(0.01, 0.01))
	warm.transform = Transform3D(Basis.from_scale(Vector3(0.001, 1.0, 0.001)), Vector3.ZERO)
	warm.extra_cull_margin = 16384.0
	RenderingServer.frame_post_draw.connect(_retire_warm.bind(warm), CONNECT_ONE_SHOT)


func _retire_warm(warm: MeshInstance3D) -> void:
	if not is_instance_valid(self) or not is_instance_valid(warm):
		return
	warm.extra_cull_margin = 0.0
	warm.hide()
	_free.append(warm)


## What stands over the street at `plane` hides the light behind it.
func behind(plane: Node3D, reach: float) -> void:
	var n := plane.global_basis.z.normalized()
	var at := plane.global_position
	for p in patches:
		if p.ink:
			p.ink.set_shader_parameter("slab", Vector4(n.x, n.y, n.z, n.dot(at)))
			p.ink.set_shader_parameter("slab_at", Vector2(at.x, at.z))
			p.ink.set_shader_parameter("slab_reach", reach)


func open_holy(kind: int, at: Vector3, dir: Vector3, size: Vector2, over := 0) -> Patch:
	var p := open(kind, at, dir, size, over)
	p.holy = true
	# Cut as rays struck out from a bare centre (shaders/church/light.gdshader `holy`).
	if p.ink:
		p.ink.set_shader_parameter("holy", 1.0)
	return p


func open(kind: int, at: Vector3, dir: Vector3, size: Vector2, _over := 0) -> Patch:
	var p := Patch.new()
	p.kind = kind
	if DisplayServer.get_name() != "headless" and (_free.size() or patches.size() < MOST):
		var node: MeshInstance3D = _free.pop_back() if _free.size() else _make()
		p.node = node
		p.ink = node.material_override
		p.ink.render_priority = Layers.TELEGRAPH
		p.ink.set_shader_parameter("kind", kind)
		p.ink.set_shader_parameter("bright", Cast.bright())
		p.ink.set_shader_parameter("count", 1)
		p.ink.set_shader_parameter("seed", 0.0)
		p.ink.set_shader_parameter("hole", 1.2)
		p.ink.set_shader_parameter("slab_reach", 0.0)
		p.ink.set_shader_parameter("eyed", 0.0)
		p.ink.set_shader_parameter("white", Cast.K_BONE)
		p.ink.set_shader_parameter("cut_body", 0.0)
		p.ink.set_shader_parameter("holy", 0.0)
		node.show()
	p.put(at, dir, size)
	p.warn(0.0)
	patches.append(p)
	return p


func _make() -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	node.mesh = plane
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = SHADER
	node.material_override = m
	add_child(node)
	return node


func _process(delta: float) -> void:
	_clock += delta
	var beat := 0.0 if UiKit.reduce_motion() else floorf(_clock * 8.0)
	for i in range(patches.size() - 1, -1, -1):
		var p := patches[i]
		if p.dying >= 0.0:
			p.dying += delta
			p._fill(p.dying / 1.6)
			if p.dying > 1.6 or p.mode != ASH:
				patches.remove_at(i)
				p.gone = true
				if p.node:
					p.node.hide()
					_free.append(p.node)
				p.node = null
				p.ink = null
				continue
		if p.ink and p.mode == LIT:
			p.ink.set_shader_parameter("seed", fmod(beat, 97.0))


func clear() -> void:
	for p in patches:
		p.close()
