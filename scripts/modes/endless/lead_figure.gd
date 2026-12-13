extends Node3D
## The Lead Rat of Endless as drawn: cut as the great rats are (rat_meshes.gd),
## stepped through its poses at twelve drawings a second in place of the rigged
## model, which goes on underneath for whoever hangs something on it. It is drawn
## over the other rats. Tall scenery covers the figure and both lines.
## Only chain_marks.gd prints the crown above the scenery.

const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const Moves := preload("res://scripts/modes/endless/move_meshes.gd")
const MASK := preload("res://shaders/ink/lead_mask.gdshader")
const LINE := preload("res://shaders/ink/lead_outline.gdshader")
## Cut as the crowned rat of the health mark (rat_meshes.gd, "lead").
const COAT := {"fur": Rats.INK, "cut": Rats.BONE, "girth": 1.04, "long": 1.0, "nicks": 0.75, "lead": true}
## Its length against the rigged model's.
const SCALE := 1.26
## Metres towards the page: over rats and bodies, not over people.
const LIFT := 1.1
const STRIDE := 1.5
## Line and edge in pixels at 1080p at every view height.
const LINE_WIDTH := 3.6
const EDGE := 1.7
## And along the tail, at its root: a thin line of its own that runs out before the tip
## (lead_outline.gdshader), where the body's would box the tail in.
const TAIL_LINE := 1.6
const TAIL_EDGE := 0.9
## Over the telegraphs (vfx_layers.gd).
const ORDER := 7
const CROUCH := 4
const GAPE := 5
const SNAP := 6

## Cached Lead Rat pose meshes and outline chain across Runs in one session.
## Each Run still builds its own MeshInstance3D nodes and wound overlay materials.
static var _mesh_cache: Array[ArrayMesh] = []
static var _line_cache: ShaderMaterial

var cache_hit := false
var lead: Node3D
var head := Marker3D.new()      # where the crown sits
var _poses: Array[Node3D] = []       # one drawing each, body and line; one is shown
var _shown: Node3D
var _step := 0.0
var _still := 0.0
var _dazed := 0.0
var _clock := 0.0
var _seen := Vector3.ZERO
var _lantern_at := Vector3.INF
var _wound_until := 0
var _shield_until := 0
var _flash_pose := -1
var _wound_materials: Array[ShaderMaterial] = []


static func clear_cache() -> void:
	_mesh_cache.clear()
	_line_cache = null


static func attach(to: Node3D, ink: Node) -> Node3D:
	if ink == null:
		return null
	var figure := new()
	figure.name = "Figure"
	figure.lead = to
	var hit := not _mesh_cache.is_empty()
	figure.cache_hit = hit
	if not hit:
		var drawings: Array = Rats.beast_poses() + Moves.LEAD_POSES
		for k in drawings.size():
			var pose: Dictionary = drawings[k]
			if k == SNAP:
				# It shuts on what it bit with its mouth still red.
				pose = pose.duplicate(true)
				pose.jaw = 30
			var mesh := Rats.rat(ink, pose, COAT, true, true, 0.055, LIFT)
			for surface in mesh.get_surface_count():
				var m := mesh.surface_get_material(surface) as ShaderMaterial
				while m:
					m.set_shader_parameter("window_radius", 0.0)
					m = m.next_pass as ShaderMaterial
			_mesh_cache.append(mesh)
	for mesh in _mesh_cache:
		figure._cut(mesh)
	to._body.add_child(figure)
	return figure


func _cut(mesh: ArrayMesh) -> void:
	var pose := Node3D.new()
	for k in 2:
		var part := MeshInstance3D.new()
		part.mesh = mesh
		if k:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.extra_cull_margin = 1.0
		pose.add_child(part)
	pose.visible = false
	add_child(pose)
	_poses.append(pose)


func _ready() -> void:
	rotation.y = PI
	for colour: Color in [Woodcut.BONE_COLOR, UiKit.RED, Woodcut.RED_COLOR]:
		# Match the opaque body's lift with a small bias for the flash. Like
		# the mask itself this colours only the portions outside cover.
		var mat := ShaderMaterial.new()
		mat.shader = MASK
		mat.set_shader_parameter("lift", LIFT + 0.008)
		mat.set_shader_parameter("tint", colour)
		mat.render_priority = ORDER - 1
		_wound_materials.append(mat)
	lead.hurt.connect(func(_hp: float) -> void:
		if UiKit.shake_scale() <= 0.0:
			return
		_wound_until = Run.now_ms() + roundi(1000.0 / 12.0)
		_flash_wound())
	for part: MeshInstance3D in lead._model.root.find_children("*", "MeshInstance3D", true, false):
		part.visible = false
	if _line_cache == null:
		_line_cache = _chain()
	for pose in _poses:
		(pose.get_child(1) as MeshInstance3D).material_override = _line_cache
	add_child(head)
	head.position = Vector3(0, 0.46, -0.62)
	_seen = lead.global_position


## Its place first, then the edge, then the red over it.
func _chain() -> ShaderMaterial:
	var mask := ShaderMaterial.new()
	mask.shader = MASK
	mask.set_shader_parameter("lift", LIFT)
	mask.render_priority = ORDER
	var last := mask
	for ring in 2:
		for k in 6:
			var m := ShaderMaterial.new()
			m.shader = LINE
			m.render_priority = ORDER + 1 + ring
			m.set_shader_parameter("tint", Woodcut.BONE_COLOR if ring == 0 else Woodcut.RED_COLOR)
			m.set_shader_parameter("width", LINE_WIDTH + EDGE if ring == 0 else LINE_WIDTH)
			m.set_shader_parameter("tail_width", TAIL_LINE + TAIL_EDGE if ring == 0 else TAIL_LINE)
			m.set_shader_parameter("way", Vector2.RIGHT.rotated(TAU * k / 6.0))
			m.set_shader_parameter("inner", ring == 1)
			m.set_shader_parameter("lift", LIFT)
			last.next_pass = m
			last = m
	return mask


# Only the lantern is eased. Keep the actual Lead position for combat,
# sight lines and silhouettes, even while the figure jumps or recoils.
func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", Vector3.ONE * 1.0e6)


func _process(delta: float) -> void:
	var feet := lead.global_position
	if _lantern_at.distance_squared_to(feet) > 9.0:
		_lantern_at = feet
	else:
		_lantern_at = _lantern_at.lerp(feet, 1.0 - exp(-28.0 * delta))
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", _lantern_at)
	if _flash_pose >= 0:
		_flash_wound()
	# The Glutton hides this drawing. The lantern still follows the real feet.
	if not visible:
		return
	_clock += delta
	scale = lead._model.root.scale * SCALE
	_pose(delta)


## Short bone flash when the Colony shields the Lead Rat from an end boss's blow
## (reuses the existing bone wound-flash overlay material; yields to a real wound).
func flash_shield() -> void:
	_shield_until = Run.now_ms() + 140
	_flash_wound()


func _flash_wound() -> void:
	if _wound_materials.is_empty():
		return
	var pose := -1
	var now := Run.now_ms()
	var remaining := _wound_until - now
	if remaining > 0:
		pose = 2
	elif _shield_until > now:
		pose = 0
	if _flash_pose == pose:
		return
	_flash_pose = pose
	if lead.glutton and lead.glutton.king:
		lead.glutton.king._body.material_overlay = _wound_materials[pose] if pose == 2 else null
	for drawing in _poses:
		(drawing.get_child(0) as MeshInstance3D).material_overlay = _wound_materials[pose] if pose >= 0 else null


func _pose(delta: float) -> void:
	var moved := lead.global_position - _seen
	_seen = lead.global_position
	var speed := Vector2(moved.x, moved.z).length() / maxf(delta, 0.001)
	_step += Vector2(moved.x, moved.z).length()
	_still = 0.0 if speed > 0.4 else _still + delta
	var beat := floori(_clock * 12.0)
	var pose := 0
	var lift := 0.0
	var tilt := Vector3.ZERO
	var turn := 0.0
	var stunned: bool = float(lead.get("stun_left") if lead.get("stun_left") != null else 0.0) > 0.0
	_dazed = _dazed + delta if stunned and not lead.is_dead else 0.0
	if lead.is_dead:
		pose = 2
		tilt.z = 2.2
		lift = 0.30
	elif stunned:
		# Dazed (lead_rat.gd stun, feedback_beta B4): thrown onto a shoulder for two
		# drawings, then low and swaying, the head rolled one way with the jaw
		# hanging, then the other, three drawings each; gathered for the last.
		var side := 1.0 if floori(_dazed * 4.0) % 2 == 0 else -1.0
		if _dazed < 2.0 / 12.0:
			pose = 2
			tilt.z = 0.55
			lift = 0.05
		elif float(lead.stun_left) < 1.5 / 12.0:
			pose = CROUCH
			tilt.z = 0.10
		else:
			pose = GAPE if side > 0.0 else CROUCH
			tilt = Vector3(0.16, 0.0, 0.30 * side)
			turn = 0.42 * side
	elif lead.movement and lead.movement.art.pose >= 0:
		# Its moves come after every other drawing it has.
		pose = _poses.size() - Moves.LEAD_POSES.size() + lead.movement.art.pose
		tilt.x = lead.movement.art.tilt
	elif lead._recoil != INF:
		pose = CROUCH
	elif lead._lunge_t < lead.LUNGE_OUT:
		pose = GAPE
	elif lead._lunge_t < lead.LUNGE_OUT + lead.LUNGE_BACK:
		pose = SNAP
	elif lead.is_feeding:
		# In to the neck, and back with a mouthful.
		pose = [SNAP, SNAP, CROUCH, CROUCH, GAPE, GAPE][beat % 6]
	elif lead._knock_left > 0.0:
		pose = 2
	elif _still > 2.4:
		pose = Rats.BEAST_SIT
		turn = 0.30 * [0.0, 1.0, 1.0, 0.0, -1.0, -1.0, -0.3, 0.0][(beat / 3) % 8]
	elif _still > 0.10:
		# Gathered, breathing.
		pose = CROUCH
		lift = 0.02 if (beat / 5) % 2 else 0.0
	else:
		pose = mini(3, floori(fposmod(_step / (STRIDE * scale.x * 1.15), 1.0) * 4.0))
		lift = [0.0, 0.05, 0.09, 0.03][pose]
		tilt.x = [-0.05, 0.12, 0.0, -0.10][pose]
	if _shown != _poses[pose]:
		if _shown:
			_shown.hide()
		_shown = _poses[pose]
		_shown.show()
	var at := Transform3D(Basis.from_euler(tilt) * Basis(Vector3.UP, turn), Vector3.UP * lift)
	_shown.transform = at
	head.position = at * (([Vector3(0, 0.50, -0.50), Vector3(0, 0.46, -0.58), Vector3(0, 0.48, -0.70), Vector3(0, 0.44, -0.58), Vector3(0, 0.42, -0.50), Vector3(0, 0.62, -0.60), Vector3(0, 0.40, -0.62), Vector3(0, 0.92, -0.26), Vector3(0, 0.95, -0.3)] + Moves.HEADS)[pose] as Vector3)