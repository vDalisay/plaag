extends Node3D
## An Exterminator as drawn: one block per drawing (*_meshes.gd, cut by the
## foundry), changed twelve times a second. Leaned back so that the page sees him,
## kept above the swarm while he lives. His hunter calls setup()
## once and pose() every frame; an action nobody drew is his walk.

const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
## Height over 83, which is how his hunter reckons it.
const SCALE := {
	"catcher": 0.050, "doctor": 0.060, "executioner": 0.058, "piper": 0.052,
	"fumigator": 0.060, "gravedigger_captain": 0.058, "bone_burner": 0.050,
	"quarantine_master": 0.060, "net_caster": 0.050,
	"field_burner": 0.058, "mother_of_cats": 0.060, "rat_knotter": 0.050,
	"gatewarden": 0.058,
}
## The two that are small of build are drawn a little larger than they were cut.
const SIZE := {
	"catcher": 1.12, "doctor": 1.0, "executioner": 1.0, "piper": 1.18,
	"fumigator": 1.0, "gravedigger_captain": 1.0, "bone_burner": 1.12,
	"quarantine_master": 1.0, "net_caster": 1.12,
	"field_burner": 1.0, "mother_of_cats": 1.0, "rat_knotter": 1.12,
	"gatewarden": 1.0,
}
const LEAN := 0.46
## How far round he is ever seen. The blade is turned to the page in the cutting.
const TURNED := 0.7
const FAR := {
	"catcher": 1.5, "doctor": 1.45, "executioner": 1.0, "piper": 1.5,
	"fumigator": 1.45, "gravedigger_captain": 1.0, "bone_burner": 1.5,
	"quarantine_master": 1.45, "net_caster": 1.5,
	"field_burner": 1.0, "mother_of_cats": 1.45, "rat_knotter": 1.5,
	"gatewarden": 1.0,
}
## His eye's glint: four drawings at twelve a second, how large in each, then gone.
const TWINKLE := [0.45, 1.15, 0.8, 0.35]
## Drawings between two glints while the blow goes on.
const TWINKLE_AGAIN := 18
## The page's own black and bone (page.gdshader pal_black, pal_cream), for what is
## drawn after it.
const PAGE_BLACK := Color(0.071, 0.055, 0.051)
const PAGE_BONE := Color(0.929, 0.875, 0.753)
const EnemyInkStyle := preload("res://scripts/style/enemy_ink.gd")
const OVER_RATS := preload("res://scripts/vfx/vfx_layers.gd").THREAT
## What is left of him on the feast (feast.gd), lying as he fell.
const HALF := "half_eaten"

var kind: String
## Whose drawings he wears: his own kind's, or his Journeyman's ("catcher_journeyman").
var drawn: String
## The pose actually on the page, for throws released between two drawings.
var pose_key: String
var _blows: Array
var _braced: Array
var struck := -2.0
var block := MeshInstance3D.new()
var glint := MeshInstance3D.new()
var _glint_from := -100
var _frame := -1
var _action := ""
var _since := 0.0
var _yaw := NAN
var _side := 1.0
var _side_until := 0.0
var _flash := false
## Whose hits flash him white (his hunter's meter, set by hunt.gd).
var infection: InfectionComponent
var _white := false
var _grounded := false
## Drawn this much of his size: a Journeyman is 0.8 (vigilance_director.gd).
var scale_by := 1.0


## A Journeyman wears his own drawings (*_journeyman_meshes.gd) on his master's beats.
func setup(id: String, journeyman := false) -> void:
	kind = id
	drawn = id + "_journeyman" if journeyman and Foundry.KINDS.has(id + "_journeyman") else id
	var poses := (Foundry.KINDS[drawn] as Script).get_script_constant_map()
	_blows = poses.get("BLOWS", [])
	_braced = poses.get("BRACED", [])
	top_level = true
	block.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(block)
	glint.mesh = _star()
	glint.visible = false
	glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glint)
	Foundry.arriving(drawn)
	Foundry.now(drawn, "walk1")
	Foundry.each(drawn, "lift", OVER_RATS)
	Foundry.each(drawn, "window_radius", 0.0)
	Foundry.each(drawn, "print_from", 0.0)


func pose(at: Vector3, dir: Vector3, clock: float, action: String, phase: float, stride: float) -> void:
	# Contact starts a fresh exposure, even halfway through
	# the street's beat. Otherwise a single drawing can be lost altogether.
	# These throws also need their own clock. The Fumigator's Ward
	# releases all pots on the same drawing, 0.6 s after the marks open.
	var blow := action in _blows or (action == "flask" and kind == "doctor") or (action == "ward" and kind == "fumigator")
	if action != _action:
		_action = action
		_since = clock
		if blow:
			_frame = -1
	var tick := floori(clock * 12.0)
	if blow:
		tick = floori((clock - _since) * 12.0 + 0.00001)
	# All of it: a top-level child takes its parent's turn when it enters the tree.
	global_transform = Transform3D(Basis.IDENTITY, at)
	# Printed the other way round, bone for ink, for one drawing after a hit (ink_titan's
	# `flash` 2), so that the blow he is striking still reads through it.
	# Not before his first drawing is on: a parameter set on an empty block is lost,
	# and the renderer complains when the drawing arrives (no material yet).
	var white := infection != null and InfectionComponent.lit(infection.flash_from, Run.now_ms(), InfectionComponent.STRUCK_MS) and block.mesh != null
	if white != _white:
		_white = white
		block.set_instance_shader_parameter(&"flash", 2.0 if white else 0.0)
	if tick == _frame:
		return
	_frame = tick
	Foundry.turn()
	Foundry.pigment(drawn)
	var calm := UiKit.reduce_motion()
	var t := floorf(clampf(phase, 0.0, 1.0) * 24.0) / 24.0
	# A hair of a drawing on, so that a pose that starts now is the one shown.
	var since := (tick + 0.5) / 12.0 - _since
	if blow:
		since = (tick + 0.5) / 12.0
		if action == "dose":
			since = clock - _since
		t = phase
	var now: Array = Foundry.KINDS[drawn].drawing(action, t, since, clock, stride)
	var key: String = now[0]
	var rise: float = now[1]
	var keeps: float = now[2]
	var hurt := clock - struck < 0.17
	# Braced drawings keep the flash and rim without a flinch or shake.
	var braced := action in _braced
	if hurt and not calm and not braced and action in [
		"walk", "walk_in", "exhausted", "stuck", "land", "bow", "curtsy",
		"flask_rest", "bleed_rest", "vapour_rest", "dose_rest", "chord_rest",
	]:
		key = "flinch" if action != "exhausted" else key
	pose_key = key
	# A stroke goes where its mark lies, though it show the page his back.
	var want := atan2(dir.x, dir.z)
	var aimed: bool = keeps >= 1.0 and Foundry.KINDS[drawn].AIMED.has(key)
	if aimed and Foundry.KINDS[drawn].AIMED[key]:
		var quarter := posmod(roundi(want / (PI * 0.5)), 4)
		if quarter:
			key += "@%d" % quarter
	var mesh := Foundry.drawing(drawn, key)
	if mesh:
		block.mesh = mesh
	elif block.mesh == null:
		block.mesh = Foundry.now(drawn, key)
	# Only the final pose loses threat depth. Stuns, kneels and the
	# falling animation stay above the Colony, even on a shared mesh.
	var down := (action == "death" and (key in ["fall3", "fallen", "dead"] or t >= 0.84)) or action == HALF
	if down != _grounded and block.mesh != null:
		_grounded = down
		block.set_instance_shader_parameter(&"lift_scale", 0.0 if down else 1.0)
		block.set_instance_shader_parameter(&"edged", 0.0 if down else 1.0)
	# He turns by drawings, and shows the page his face when he has no mark.
	# Never his back but in a stroke: whoever he hunts up the page, he is cut from the side of it.
	var away := absf(want)
	if away < 2.5 and want * _side < 0.0:
		if action in ["walk", "walk_in"] and not aimed and (clock < _side_until or away < 0.1):
			want = 0.0
			away = 0.0
		else:
			_side = signf(want)
			_side_until = clock + 0.5
	if away > TURNED and not aimed:
		want = _side * remap(away, TURNED, PI, TURNED, float(FAR[kind]))
	want *= keeps
	if is_nan(_yaw) or aimed:
		_yaw = want
	_yaw = want if calm else wrapf(_yaw + clampf(wrapf(want - _yaw, -PI, PI), -0.62, 0.62), -PI, PI)
	var lean := LEAN + (float(now[3]) if now.size() > 3 else 0.0)
	var turn := Basis(Vector3.RIGHT, -lean) * Basis(Vector3.UP, _yaw + (float(now[4]) if now.size() > 4 else 0.0))
	var size: Vector3 = Vector3.ONE * float(SIZE[kind]) * scale_by
	# Squash and stretch the drawing asks for (a landing, a spring), the same
	# across x and z, whichever way he faces.
	if now.size() > 5 and not calm:
		size *= now[5] as Vector3
	if hurt and not calm and not braced:
		turn = Basis(Vector3.BACK, 0.10 if tick % 2 else -0.07) * turn
		size *= Vector3(1.05, 0.94, 1.05)
	block.transform = Transform3D(turn.scaled(size), Vector3.UP * (0.0 if calm else rise))
	_twinkle(key, tick)
	if hurt != _flash:
		_flash = hurt
		Foundry.rim(drawn, Foundry.Knife.RED if hurt else Foundry.Figures.BONE)


## Beaten and lying on his feast, nobody poses him any more: show `action`'s drawing
## (HALF, what is left of him) in the place of the last, the same way round and the
## same size. A kind that has none keeps the drawing he fell in.
func lie(action := HALF) -> void:
	if not Foundry.KINDS[drawn].POSES.has(action):
		return
	var key: String = Foundry.KINDS[drawn].drawing(action, 1.0, 9.0, 0.0, 0.0)[0]
	var mesh := Foundry.now(drawn, key)
	if mesh:
		block.mesh = mesh
		pose_key = key
		glint.visible = false


## In the drawings his kind names (GLINT), a star struck off the eye where the
## cutting marked it: once as the blow begins, again while it goes on.
func _twinkle(key: String, tick: int) -> void:
	var names: Array = (Foundry.KINDS[drawn] as Script).get_script_constant_map().get("GLINT", [])
	var eye: Variant = block.mesh.get_meta("eye") if block.mesh and block.mesh.has_meta("eye") else null
	var on := eye != null and key.get_slice("@", 0) in names
	# A fresh exposure can restart the drawing clock before the last glint.
	if tick < _glint_from:
		_glint_from = -100
	if on and tick - _glint_from >= TWINKLE_AGAIN:
		_glint_from = tick
	var f := tick - _glint_from
	glint.visible = on and f < TWINKLE.size()
	if glint.visible:
		var size := float(TWINKLE[f]) * float(SIZE[kind]) * scale_by
		glint.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), block.transform * (eye as Vector3))


## A four-pointed star, not even: bone inside an ink line, the enemy's ink at its heart.
## Faces the page whatever way he turns, over his brim. It is drawn after the page,
## which never prints it, so it is cut in the page's own black and bone (page.gdshader
## pal_black, pal_cream) and its colours read as they are written: bone, never white.
static func _star() -> ArrayMesh:
	var long := [0.34, 0.20, 0.27, 0.17]
	var tilt := 0.18
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer: Array in [[1.35, 0.10, PAGE_BLACK, 0.0], [1.0, 0.045, PAGE_BONE, 0.01], [0.0, 0.05, EnemyInkStyle.printed(), 0.02]]:
		var grow: float = layer[0]
		var waist: float = layer[1]
		for i in 4:
			var a := tilt + PI * 0.5 * i
			var tip := Vector3(cos(a), sin(a), 0.0) * (float(long[i]) * grow + waist)
			var l := Vector3(cos(a + PI * 0.25), sin(a + PI * 0.25), 0.0) * waist
			var r := Vector3(cos(a - PI * 0.25), sin(a - PI * 0.25), 0.0) * waist
			var z := Vector3(0, 0, float(layer[3]))
			for v: Vector3 in [z, r + z, tip + z, z, tip + z, l + z]:
				st.set_color(layer[2])
				st.add_vertex(v)
	var start := Time.get_ticks_usec()
	var mesh := st.commit()
	Foundry.CutQueue.hitch("commit", "hunter/glint", start)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.no_depth_test = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = 20
	mesh.surface_set_material(0, m)
	return mesh
