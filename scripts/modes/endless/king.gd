extends Node3D
## The Glutton as drawn: one block (king_meshes.gd) bent by its joints, twelve
## drawings a second. Every drawing is held whole: nothing slides between two of
## them, except that he is where the Lead Rat is. glutton.gd says what he does;
## here is only how that looks.

const Meshes := preload("res://scripts/modes/endless/king_meshes.gd")
const Poses := preload("res://scripts/modes/endless/king_poses.gd")
const Figures := preload("res://scripts/modes/endless/street_figures.gd")
const FRAME := 1.0 / 12.0
## The smallest he is drawn, against the cut.
const CUB := 0.88
const CROWN := "M2 25 L-1 8 L7 12 L10 0 L17 10 L25 2 L23 12 L32 6 L28 22 Q16 27 2 25Z"
const CROWN_FACE := "M4 22 L2 12 L9 16 L11 5 L17 14 L22 8 L20 16 L28 11 L26 20 Q16 24 4 22Z"
const GOLD := "#e0a92c"
const MASK := "res://shaders/ink/lead_mask.gdshader"
const EDGE := preload("res://shaders/ink/king_edge.gdshader")
## How far the trap hangs open at rest, fat.
const AGAPE := 14.0
const PUSH := [0.35, 1.0, 0.8, 1.05, 0.5, 0.0]
static var _cut := []
static var _task := -1

var lead: CharacterBody3D
var logic: RefCounted                # glutton.gd
var head := Marker3D.new()          # where the crown sits
var size := 1.0                      # how big he is drawn, eased a drawing at a time
var bones: Skeleton3D
var _body: MeshInstance3D
var _inks: Array[ShaderMaterial] = []   # body, rim, red, for fur and for bone
var _crown: Sprite3D
var _spot: MeshInstance3D
var _slurp: MeshInstance3D
var _ids := {}
var _clock := 0.0
var _drawn := -1
var _yaw := 0.0
var _turn := 0.0
var _still := 0.0
var _seen := Vector3.ZERO
var _sag := 0.0
var _swell := 0.0
var _died := -1.0
var _lumps: Array[Dictionary] = []
var _kicks := [99, 99, 99]
var _hop := 0.0
var _blade: Array[ShaderMaterial] = []
var _stencil: ShaderMaterial


## Cut off the main thread as soon as the first Perk of his is on offer.
static func prepare() -> void:
	if _task < 0 and _cut.is_empty():
		_task = WorkerThreadPool.add_task(func() -> void: _cut = Meshes.cut())


static func finish_preparing() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _init(of: RefCounted) -> void:
	logic = of
	lead = of.lead
	name = "Glutton"
	process_mode = PROCESS_MODE_ALWAYS
	prepare()


func _ready() -> void:
	finish_preparing()
	bones = Meshes.skeleton()
	for i in bones.get_bone_count():
		_ids[bones.get_bone_name(i)] = i
	add_child(bones)
	var mesh := ArrayMesh.new()
	for k in 2:
		# Turned on the Colony (Wrath), in his foe colours: none of our red (king_meshes.gd cut()).
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, (_cut[k] as Meshes.Flesh).arrays(lead is Exterminator))
	_body = _skin(mesh)
	_body.set_surface_override_material(0, _ink(Figures.BONE, 0.034))
	_body.set_surface_override_material(1, _ink(Figures.INK, 0.009))
	var line := _outline()
	if line:
		var edge := _skin(mesh)
		edge.material_override = line
		edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(head)
	_make_crown()
	_spot = MeshInstance3D.new()
	_spot.mesh = Meshes.spot(logic.arms.figures)
	_spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spot.hide()
	logic.arms.figures.add_child(_spot)
	_slurp = MeshInstance3D.new()
	_slurp.mesh = Meshes.slurp(logic.arms.figures)
	_slurp.hide()
	add_child(_slurp)
	_yaw = lead._visual.rotation.y
	_seen = lead.global_position
	if lead is Exterminator:
		return # In Wrath the Maw King stands apart from the Lead Rat.
	lead._model.root.hide()
	var scene: Node = logic.arms.scene
	if "figure" in scene:
		if scene.figure:
			scene.figure.hide()
		scene.figure = self
	lead.died.connect(func() -> void: _died = 0.0)
	lead.hurt.connect(func(_left: float) -> void: logic.wobble())


func _skin(mesh: ArrayMesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.skin = bones.create_skin_from_rest_transforms()
	node.custom_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 8, 8))
	bones.add_child(node)
	node.skeleton = NodePath("..")
	return node


## Body, a thin rim, and our red outside it.
func _ink(rim: Color, width: float) -> ShaderMaterial:
	var body := ShaderMaterial.new()
	body.shader = Figures.BODY
	body.set_shader_parameter("flat_tones", true)
	var last := body
	for pass_at in (1 if rim == Figures.INK or ResourceLoader.exists(MASK) else 2):
		var edge := ShaderMaterial.new()
		edge.shader = Figures.RIM
		edge.set_shader_parameter("tint", rim if pass_at == 0 else Meshes.RED)
		edge.set_meta(&"width", width if pass_at == 0 else 0.062)
		last.next_pass = edge
		last = edge
	last = body
	while last:
		last.set_shader_parameter("window_radius", 0.0)
		_inks.append(last)
		last = last.next_pass as ShaderMaterial
	return body


## The Lead Rat's red line (lead_figure.gd), where there is one.
func _outline() -> ShaderMaterial:
	if not ResourceLoader.exists(MASK):
		return null
	var mask := ShaderMaterial.new()
	mask.shader = load(MASK)
	_stencil = mask
	mask.render_priority = 7
	var last := mask
	for ring in 2:
		var m := ShaderMaterial.new()
		m.shader = EDGE
		m.render_priority = 8 + ring
		# Ours: the Colony's red outside the bone. Turned on the Colony (Wrath), the enemy's ink.
		var outer: Color = preload("res://scripts/style/enemy_edge.gd").ink() if lead is Exterminator else Woodcut.RED_COLOR
		m.set_shader_parameter("tint", Woodcut.BONE_COLOR if ring == 0 else outer)
		last.next_pass = m
		last = m
		_blade.append(m)
	return mask


func _make_crown() -> void:
	if "figure" in logic.arms.scene:
		return          # chain_marks.gd draws it at `head`
	_crown = Sprite3D.new()
	_crown.texture = Woodcut.raster(Vector2(30, 26), [[CROWN, Woodcut.INK, 1.6], [CROWN_FACE, GOLD, 0.0]], 5.0)
	_crown.pixel_size = 0.00190
	_crown.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_crown.no_depth_test = true
	_crown.shaded = false
	_crown.render_priority = 8
	add_child(_crown)


# ------------------------------------------------------------------- what is told to him
## Something goes down, `big` for a person; or comes up.
func gulp(big := false) -> void:
	if _lumps.size() < 6:
		_lumps.append({"at": 0, "big": big})


func _process(delta: float) -> void:
	_clock += delta
	if _died >= 0.0:
		_died += minf(delta / maxf(0.05, Engine.time_scale), 0.05)     # the street stops for him, he does not
	var moved := lead.global_position - _seen
	_seen = lead.global_position
	var run := Vector2(moved.x, moved.z).length()
	if run < 6.0:
		_still = 0.0 if run > 0.3 * delta else _still + delta
	var now := floori(_clock * 12.0)
	if now != _drawn:
		_drawn = now
		_draw_frame(now)
	# Held in the world while whatever he hangs on turns.
	rotation.y = PI + _turn - lead._visual.rotation.y


func fat() -> float:
	return smoothstep(1.05, 2.9, size)


func _draw_frame(now: int) -> void:
	# He swells a drawing at a time, and past it, as the lump arrives.
	var want: float = lead.bulk
	_swell = maxf(0.0, _swell - 0.34)
	size = want if absf(want - size) < 0.004 else lerpf(size, want, 0.30)
	var f := fat()
	var scl := size * CUB
	scale = Vector3.ONE * scl
	_face(f)
	var pose := {}
	var feet := {}
	var move: String = logic.move
	var k: int = logic.drawing
	if _died >= 0.0:
		move = "die"
		k = floori(_died * 12.0)
		if k >= 7:
			k = 7 if k % 30 > 2 else 6      # a last breath now and then
	if move != "" and Poses.MOVES.has(move):
		var all: Array = Poses.MOVES[move].drawings
		pose = (all[clampi(k, 0, all.size() - 1)] as Dictionary).duplicate()
		if move in ["bellow", "retch", "wobble"] and _still < 0.10:
			var going := {}
			_walk(going, feet, f)
			pose.merge(going)
	else:
		_stand(pose, feet, now, f)
	_mouthful(pose, move)
	_apply(pose, feet, f, move, k)
	_wear(f, scl)


## Which way he looks: quickly while small, a step of the circle at a time when big.
func _face(f: float) -> void:
	var want: float = lead._visual.rotation.y
	if logic.face != Vector3.ZERO:
		want = atan2(logic.face.x, logic.face.z)
	var left := angle_difference(_yaw, want)
	var most := lerpf(1.6, 0.62, f)
	_yaw = wrapf(_yaw + clampf(left * lerpf(0.85, 0.6, f), -most, most), -PI, PI)
	_sag = clampf(left, -0.9, 0.9)
	var steps := 48.0
	_turn = roundf(_yaw * steps / TAU) * TAU / steps


## Walking, standing, Feeding, sitting, calling.
func _stand(pose: Dictionary, feet: Dictionary, now: int, f: float) -> void:
	var beat := (now / 4) % 4
	if logic.calling:
		pose.merge(Poses.CALL[(now / 2) % 2], true)
		pose["tl"] = [5.0, -5.0][(now / 2) % 2]
		return
	if lead.is_feeding:
		pose.merge(Poses.FEED[(now / 1) % 6], true)
		pose["tl"] = [8.0, 8.0, 3.0, -8.0, -8.0, -3.0][now % 6]
		pose["tp"] = 16.0
		return
	if lead._knock_left > 0.0:
		pose.merge({"s": 0.86, "p": 10, "dp": 14, "j": 26, "gut": 1.2, "ears": -24}, true)
		return
	if _still < 0.10:
		_walk(pose, feet, f)
		return
	# Breathing is most of what a fat rat does.
	var breath: float = [0.0, 0.5, 1.0, 0.5][beat]
	pose.merge({"s": 1.0 + 0.025 * breath, "gut": 1.0 + (0.05 + 0.04 * f) * breath, "dp": 4.0 * breath, "tl": [4.0, 7.0, 4.0, -2.0][(now / 5) % 4], "ears": 10.0 if now % 29 < 2 else 0.0}, true)
	if now % 41 > 36:
		pose["tongue"] = [0.0, 1.35]
		pose["j"] = 10.0
		pose["dp"] = 10.0
	if _still > 2.2 and f > 0.35:
		pose.merge(Poses.SIT, true)
		pose["s"] = 0.97 + 0.02 * breath
		pose["gut"] = 1.14 + 0.06 * breath
		pose["dw"] = [0.0, 26.0, 26.0, 0.0, -26.0, -26.0, 0.0, 0.0][(now / 6) % 8]
		pose["jowl"] = 1.0 + 0.1 * breath


## A gallop while he is a rat; a waddle, weight thrown from one side to the other,
## when he is more. The gut is a drawing behind.
func _walk(pose: Dictionary, feet: Dictionary, f: float) -> void:
	var u := floorf(fposmod(logic.strides, 1.0) * 8.0) / 8.0
	var amp := lerpf(0.26, 0.20, f)
	var offs := {"paw_l": 0.0, "paw_r": lerpf(0.10, 0.5, f), "foot_l": lerpf(0.5, 0.45, f), "foot_r": lerpf(0.6, 0.95, f)}
	for key: String in offs:
		var t := fposmod(u + offs[key], 1.0)
		if t < 0.55:
			feet[key] = Vector3(0, 0, lerpf(-amp, amp, t / 0.55))
		else:
			var q := (t - 0.55) / 0.45
			feet[key] = Vector3(0, sin(q * PI) * lerpf(0.10, 0.17, f), lerpf(amp, -amp, q))
	var side := sin(TAU * u)
	var late := sin(TAU * (u - 0.17))
	# Two drawings under load, then the shoulder heaves off the planted hand.
	var dip: float = [1.0, 0.92, 0.30, 0.04][int(u * 8.0) % 4]
	var leap := sin(TAU * u)
	pose.merge({
		"x": 0.080 * side * f, "y": lerpf(0.05 * leap, 0.065 - 0.135 * dip, f), "s": 1.0 + lerpf(0.05 * leap, 0.06 - 0.16 * dip, f),
		"p": lerpf(7.0 * cos(TAU * u), -2.0, f), "r": 13.0 * side * f, "w": -7.0 * side * f,
		"hp": lerpf(-10.0 * cos(TAU * u), 0.0, f), "hw": 9.0 * side * f, "cw": -5.0 * side * f, "cp": lerpf(8.0 * cos(TAU * u), 0.0, f),
		"dw": 5.0 * side * f, "dr": -8.0 * late * f, "dp": 4.0 + 4.0 * dip * f, "j": 4.0 + 5.0 * dip * f,
		"gut": 1.0 + 0.10 * f * (1.0 - 2.0 * absf(cos(TAU * (u - 0.17)))), "gx": -0.11 * late * f, "jowl": 1.0 + 0.16 * f * dip,
		"ears": 8.0 + 10.0 * dip, "tl": -lerpf(5.0, 11.0, f) * sin(TAU * (u - 0.22)), "tp": 6.0}, true)

func _mouthful(pose: Dictionary, move: String) -> void:
	if move != "" and move != "wobble":
		return
	var row := {}
	if logic.snap >= 0 and logic.snap < Poses.SNAP.size():
		row = Poses.SNAP[logic.snap]
	elif logic.gape > 0:
		row = Poses.GAPE[mini(logic.gape - 1, 1)]
	for key: String in row:
		if key == "lump" and pose.has("lump"):
			continue
		pose[key] = row[key]


func _apply(pose: Dictionary, feet: Dictionary, f: float, move: String, k: int) -> void:
	var calm := UiKit.reduce_motion()
	if calm:
		# Hold the mouth and planted limbs as the tell. Take the roll, spin and bounce out.
		pose["w"] = 0.0
		pose["r"] = pose.get("r", 0.0) if move == "die" else 0.0
		pose["gx"] = 0.0
		pose["x"] = 0.0
		pose["y"] = 0.0
	var s: float = 1.0 if calm else pose.get("s", 1.0)
	var wide := 1.0 + (1.0 - s) * 0.55
	var root := _turned(pose.get("p", 0.0), pose.get("w", 0.0), pose.get("r", 0.0))
	var at := Meshes.place_of("root") + Vector3(pose.get("x", 0.0), float(pose.get("y", 0.0)) - 0.36 * (1.0 - s) - 0.05 * (1.0 - f), pose.get("z", 0.0))
	_bone("root", at, root, Vector3(wide, s, 1.0 + (1.0 - s) * 0.30))
	_bone("hips", Vector3.INF, _turned(pose.get("hp", 0.0), pose.get("hw", 0.0), 0.0))
	_bone("chest", Vector3.INF, _turned(pose.get("cp", 0.0), pose.get("cw", 0.0), 0.0))
	_bone("neck", Vector3.INF, _turned(pose.get("np", 0.0), pose.get("nw", 0.0), 0.0))
	var full := smoothstep(2.9, 5.6, size)
	# The head keeps up with him; the jaw and the mane grow out of it, the rest is gut.
	var skull := lerpf(0.80, 1.02, f) * lerpf(1.0, 1.04, full)
	_bone("head", Meshes.place_of("head") - Meshes.place_of("neck") + Vector3(0, 0, 0.05 * (1.0 - f)), _turned(pose.get("dp", 0.0), pose.get("dw", 0.0), pose.get("dr", 0.0)), Vector3.ONE * skull)
	_bone("jaw", Vector3.INF, _turned(-float(pose.get("j", 0.0)) - AGAPE * f, 0.0, 0.0), Vector3.ONE * lerpf(0.58, 1.0, f) * lerpf(1.0, 1.10, full))
	var tongue: Array = pose.get("tongue", [0.0, 1.0])
	_bone("tongue", Vector3.INF, _turned(-float(tongue[0]), 0.0, 0.0), Vector3(1, 1, tongue[1]))
	var ear := float(pose.get("ears", 0.0))
	for flank in 2:
		var sign := -1.0 if flank == 0 else 1.0
		_bone("ear_l" if flank == 0 else "ear_r", Vector3.INF, _turned(ear * 0.6, -sign * ear * 0.8, 0.0))
		_bone("jowl_l" if flank == 0 else "jowl_r", Vector3.INF, Basis.IDENTITY, Vector3.ONE * lerpf(0.40, 1.0, f) * Vector3(pose.get("jowl", 1.0), 1.0, 1.0))
	var lump := _swallow(pose.get("lump", [0.0, 0.0, 0.0]))
	var gut := float(pose.get("gut", 1.0)) * (1.0 + 0.16 * lump.z)
	var sway := Vector3(float(pose.get("gx", 0.0)) + 0.10 * _sag * f, 0.0, 0.0)
	var fed := Vector3(lerpf(0.50, 1.0 + 0.14 * full, f) * gut, lerpf(0.56, 1.0 + 0.05 * full, f) * lerpf(1.0, gut, 0.6), lerpf(0.9, 1.0, f) * lerpf(1.0, gut, 0.3))
	_bone("gut", Meshes.place_of("gut") - Meshes.place_of("root") + sway, Basis.IDENTITY, fed)
	_bone("rump", Vector3.INF, Basis.IDENTITY, Vector3.ONE * lerpf(0.60, 1.0, f) * lerpf(1.0, gut, 0.25))
	_bone("hump", Vector3.INF, Basis.IDENTITY, Vector3.ONE * lerpf(0.56, 1.0 + 0.08 * full, f) * (1.0 + 0.30 * lump.y))
	_bone("throat", Vector3.INF, Basis.IDENTITY, Vector3.ONE * lerpf(0.80, 1.0, f) * (1.0 + 0.50 * lump.x))
	_bone("mane", Vector3.INF, Basis.IDENTITY, Vector3.ONE * lerpf(0.5, 1.0, smoothstep(0.3, 1.0, f)) * lerpf(1.0, 1.16, full))
	_feet(pose, feet, f, at, root, move)
	_tail(pose, f, move)
	_kick(fed)
	var hop := 0.0
	if move != "" and _died < 0.0 and not calm:
		var air: Array = Poses.MOVES[move].air
		if k >= int(air[0]) and k < int(air[1]):
			var t := (k - int(air[0]) + 0.6) / (int(air[1]) - int(air[0]) + 0.2)
			hop = sin(t * PI) * (0.55 + 0.35 * size)
	position.y = hop
	_spot.visible = hop > 0.0
	if hop > 0.0:
		_spot.global_transform = Transform3D(Basis(Vector3.UP, PI + _turn).scaled(Vector3.ONE * size * 0.75), lead.global_position + Vector3.UP * 0.07)
	_hop = hop


func _turned(p: float, w: float, r: float) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(p), deg_to_rad(w), deg_to_rad(r)))


func _bone(joint: String, at := Vector3.INF, turn := Basis.IDENTITY, grown := Vector3.ONE) -> void:
	var id: int = _ids[joint]
	if at != Vector3.INF:
		bones.set_bone_pose_position(id, at)
	bones.set_bone_pose_rotation(id, turn.get_rotation_quaternion())
	bones.set_bone_pose_scale(id, grown)


func _feet(pose: Dictionary, feet: Dictionary, f: float, at: Vector3, root: Basis, move: String) -> void:
	var stance := lerpf(0.58, 1.0, f)
	var asked: Array = pose.get("feet", [])
	var w: float = pose.get("w", 0.0)
	var r: float = pose.get("r", 0.0)
	var spun := absf(w) > 40.0 and absf(w) < 330.0
	var i := 0
	for joint: String in ["paw_l", "paw_r", "foot_l", "foot_r"]:
		var place := Meshes.place_of(joint) * Vector3(stance, 1, 1)
		var off: Vector3 = feet.get(joint, Vector3.ZERO)
		if i < asked.size():
			off = Vector3(asked[i][0] * (1.0 if stance > 0.7 else 0.6), asked[i][1], asked[i][2])
		place += off
		var turn := Basis.IDENTITY
		var middle := Meshes.place_of("root")
		if spun:
			turn = Basis(Vector3.UP, deg_to_rad(w))
			var flat := place - Vector3(middle.x, 0, middle.z)
			place = Vector3(middle.x, 0, middle.z) + turn * flat
		elif absf(r) > 30.0:
			# Carried: feet in the air with the rest of him.
			turn = root
			place = at + root * ((place - middle) * Vector3(0.85, 1.0, 0.9))
			if move == "die" and _drawn % 3 == 0 and _died < 1.4:
				place.y += 0.05 * (1.0 if i % 2 else -1.0)
		_bone(joint, place, turn)
		i += 1


func _tail(pose: Dictionary, f: float, move: String) -> void:
	var bend: float = pose.get("tl", 0.0)
	# It trails round a turn.
	var drag := rad_to_deg(_sag) * -0.12 if move == "" else 0.0
	for k in Meshes.TAIL:
		var curl := bend * (0.5 if k == 0 else 1.0) + drag
		if move == "":
			curl += lerpf(3.0, 8.0, k / float(Meshes.TAIL))
		if move == "" and k > 0:
			curl += 5.0 * sin(_drawn * 0.52 - k * 0.9)
		var up := 0.0
		if k == 0:
			up = -float(pose.get("tp", 0.0)) * 0.6
		elif k == 3:
			up = float(pose.get("tp", 0.0)) * 0.25
		_bone("tail_%d" % k, Vector3.INF, _turned(up, curl, 0.0), Vector3.ONE if k else Vector3(lerpf(0.72, 1.0, f), lerpf(0.72, 1.0, f), 1.0))


## Where what he ate has got to: throat, hump, gut.
func _swallow(of: Array) -> Vector3:
	var out := Vector3(of[0], of[1], of[2])
	for i in range(_lumps.size() - 1, -1, -1):
		var l := _lumps[i]
		var row: Vector3 = [Vector3(1, 0, 0), Vector3(1, 0.2, 0), Vector3(0.4, 1, 0), Vector3(0, 1, 0.3), Vector3(0, 0.3, 1), Vector3(0, 0, 1), Vector3(0, 0, 0.4)][mini(l.at, 6)]
		out = out.max(row * (1.4 if l.big else 0.9))
		l.at += 1
		if l.at == 5:
			_swell = 1.0
			if l.big or _drawn % 3 == 0:
				_kicks[randi() % 3] = -randi_range(4, 16)
		if l.at > 6:
			_lumps.remove_at(i)
	out.z = maxf(out.z, _swell * 0.8)
	return out


## Not everything that went down lies still: it stands out from the gut ed has made.
func _kick(fed: Vector3) -> void:
	var middle := Meshes.place_of("gut")
	for k in 3:
		var t: int = _kicks[k]
		_kicks[k] = mini(99, t + 1)
		var out: float = PUSH[t] if t >= 0 and t < PUSH.size() else 0.0
		var joint := "kick_%d" % k
		var away := (Meshes.place_of(joint) - Vector3(0, 0.40, 0.14)).normalized()
		var out_at := middle + (Meshes.place_of(joint) - middle) * Vector3(lerpf(1.0, fed.x, 0.9), lerpf(1.0, fed.y, 0.7), lerpf(1.0, fed.z, 0.8))
		_bone(joint, out_at - Meshes.place_of("root") - away * (0.26 * (1.0 - out) - 0.05), Basis.IDENTITY, Vector3.ONE * (0.2 if out <= 0.0 or fat() < 0.5 else 1.0))


## Ink as thick as his size asks, towards the page as far as a house is high.
func _wear(f: float, scl: float) -> void:
	var lift := lerpf(0.5, 14.0, smoothstep(1.1, 1.8, size))
	# Keep the stencil in front of the lifted skin. Losing it fills the
	# silhouette with the red outer pass, especially over a downed Elite.
	if _stencil:
		_stencil.set_shader_parameter("lift", lift + 0.05)
	for edge in _blade:
		edge.set_shader_parameter("lift", lift + 0.05)
	for m in _inks:
		m.set_shader_parameter("lift", lift)
		if m.has_meta(&"width"):
			# Undo what the rim adds for size, but for a little.
			m.set_shader_parameter("rim_width", float(m.get_meta(&"width")) * pow(scl, 0.45) / (0.55 + 0.45 * scl) * (1.15 if size < 1.6 else 1.0))
	var top := bones.get_bone_global_pose(_ids["head"])
	var seat := top * Vector3(0.05, 0.20, -0.14)
	head.position = seat
	if _crown:
		_crown.position = top * Vector3(0.045, 0.26, -0.14) + Vector3.UP * 0.04
		_crown.visible = visible
		# It was made for an ordinary Lead Rat.
		_crown.scale = Vector3.ONE * lerpf(1.0, 0.44, smoothstep(1.0, 5.0, size))
	_slurp.visible = logic.snap >= 0 and logic.snap < 4 and logic.move == ""
	if _slurp.visible:
		var jaw := bones.get_bone_global_pose(_ids["jaw"])
		var left: float = [1.0, 0.8, 0.5, 0.2][logic.snap]
		_slurp.transform = Transform3D(Basis(Vector3.UP, 0.35 * (1.0 if _drawn % 2 else -1.0)).scaled(Vector3(1, 1, left)), jaw * Vector3(0.12, 0.02, -0.62))
	var cam := get_viewport().get_camera_3d()
	if cam and _blade.size():
		var red := lerpf(3.6, 2.8, clampf((cam.size - 13.0) / 32.0, 0.0, 1.0))
		for i in _blade.size():
			_blade[i].set_shader_parameter("width", red + 1.7 if i == 0 else red)
			_blade[i].set_shader_parameter("boil", 0.0 if UiKit.reduce_motion() else 1.0)


## His mouth, on the street.
func mouth() -> Vector3:
	return global_transform * (bones.get_bone_global_pose(_ids["jaw"]) * Vector3(0, 0.0, -0.42))
