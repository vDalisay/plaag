extends Node3D
## The Shire (GLOSSARY: Shire; docs/adr/0011, docs/plan/shire.md): the land
## between runs, a printed scroll map. The Lead Rat walks it with a small Colony at
## its heels (the real Lead Rat and the real Colony sim, with the run's own
## controls: move, and hold Surge) to a landmark and bites through its door.
##
##   - The scroll (shire_scroll.gd, laid out by shire_land.gd) is one flat sheet
##     of cold paper on the ground, under the page pass: each Area a small black
##     vignette joined by white roads, the river, woods and fields; the camera
##     close, panning over it.
##   - Each reached Area has its landmark on the scroll; an Area not reached
##     lies under ink (shire_page.gd) and cannot be walked into. The first
##     time the Shire is shown after a run reached a new Area, the camera turns to
##     it and the ink is cut away from it once (Run.shire_revealed). Any input
##     cuts the rest away at once.
##   - Near a threshold its plate rises (shire_plate.gd). Hold Surge on it and the
##     Colony swarms it and gnaws it through in GNAW_TIME seconds, bites and
##     splinters flying, the door breaking in stages; let go or walk off and the
##     damage heals back over HEAL_TIME. Through an Area's, a fresh run starts there
##     at its step (Run.start_in); through the Nest's burrow, the Nest; through the
##     Starstone, the Telling with every beat earned, and back here.
##   - After a run the Lead Rat stands in front of the threshold it left from.
##   - ESC goes back to the title.
##
## Flags (after `--`; the title opens the Shire for them): --shire opens it;
## --shire-reached=<id> makes that Area the furthest reached for this launch;
## --shire-reveal plays the reveal of the furthest reached Area again;
## --shire-film=<name>[,...] and --shire-check are the film and the check
## (shire_check.gd). --rats=<n> sets the swarm (default START_RATS).

const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")
const Scroll := preload("res://scripts/modes/endless/shire/shire_scroll.gd")
const Page := preload("res://scripts/modes/endless/shire/shire_page.gd")
const Plate := preload("res://scripts/modes/endless/shire/shire_plate.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const LeadFigure := preload("res://scripts/modes/endless/lead_figure.gd")
const ChainMarks := preload("res://scripts/modes/endless/chain_marks.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
## Not drawn here: preloaded so the street scripts (and the cycles among them) are
## first loaded on the main thread. Loaded first on the loading screen's thread,
## going from here into a run, Godot leaks them at exit (the check fails on it).
const _STREETS := preload("res://scripts/town/field_chunk.gd")
const STORY_SCENE := "res://scenes/ui/story.tscn"
const TITLE_SCENE := "res://scenes/ui/title.tscn"

## The swarm at the Lead Rat's heel (the plan's default 30).
const START_RATS := 30
## Owner decision: a threshold is gnawed through in 1.5 s of Surge.
const GNAW_TIME := 1.5
## Let go, the damage heals back over this long.
const HEAL_TIME := 1.0
## Seconds between the bites and splinters thrown while gnawing.
const BITE_GAP := 0.09
## After the last drawing of the break, this long before the scene goes.
const BREAK_HOLD := 0.35
## The view's least height: close enough that the Lead Rat and its swarm read on
## the scroll, which is larger than the screen and is panned over.
const VIEW := 28.0
## The paper's colour, a cold pale bone, as the page pass prints it.
const PAPER := Color8(224, 239, 251)
## The reveal: the camera turns to the patch, the page is cut, the camera holds,
## then turns back (seconds).
const TURN := 0.6
const HOLD_AFTER := 0.3
const FOURTH_INK := Color("6b6355")

var places := {}              # id -> {"holder", "bites", "marker", "stage", "prints"}
var page: Page
var plate: Plate
## The place being gnawed, how far through (0..1), and whether it broke.
var gnawing := ""
var gnawed := 0.0
var broke := ""
var leaving := false
## Reveals still to play, and the one playing.
var reveals: Array[String] = []
var revealing := ""
var _reveal_t := 0.0
var _bite_left := 0.0
var _body: StaticBody3D
var _walls := {}              # patch id -> CollisionShape3D
var _crown: Texture2D
var _crown_layer: Control
var _page_mat: ShaderMaterial
var _figure: Node3D
var _rng := RandomNumberGenerator.new()

@onready var _rat: Node3D = $LeadRat
@onready var _colony: Node3D = $Colony
@onready var _camera: Camera3D = $Camera3D


func _enter_tree() -> void:
	$Camera3D.swarm_view = true
	$Camera3D.least_view = VIEW
	_use_four_inks()
	var rats := START_RATS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rats="):
			rats = maxi(0, int(arg.trim_prefix("--rats=")))
	$Colony.start_adults = rats


func _ready() -> void:
	# Launched as the first scene (a check), the save may not be read yet.
	set_process(false)
	set_process_unhandled_input(false)
	if not Run.is_node_ready():
		await Run.ready
	_apply_flags()
	_rng.seed = 1351
	_setup_light()
	_body = StaticBody3D.new()
	_body.name = "Bounds"
	add_child(_body)
	_lay_land()
	_lay_places()
	_lay_bounds()
	reveals = Run.pending_reveals()
	page = Page.new()
	page.name = "BlackPage"
	add_child(page)
	page.lay(Land.covered(Run, reveals), UiKit.reduce_motion())
	page.cut_done.connect(_on_cut)
	for id: String in Land.covered(Run, reveals):
		_wall(id, true)
	_install_nav()
	# The Lead Rat in front of the threshold it left from.
	var at := Land.stand(Run.shire_at)
	_rat.position = at
	_rat.rotation.y = PI
	_colony.lead = _rat
	_colony.street_defaults()
	# The view may go out to the rolls and the torn edge.
	_camera.set("bounds", Land.PAPER.grow_individual(6.0, 3.0, 6.0, 3.0))
	_camera.call("snap")
	if DisplayServer.get_name() != "headless":
		_figure = LeadFigure.attach(_rat, _Ink.new())
		_crown_layer = Control.new()
		_crown_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_crown_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_crown_layer.draw.connect(_draw_crown)
		var ui := CanvasLayer.new()
		ui.name = "UI"
		ui.layer = 5
		add_child(ui)
		ui.add_child(_crown_layer)
		plate = Plate.new()
		plate.name = "Plate"
		ui.add_child(plate)
		_print_crown()
	set_process(true)
	set_process_unhandled_input(true)
	if not reveals.is_empty():
		_begin_reveals.call_deferred()
	for arg in OS.get_cmdline_user_args():
		if (arg.begins_with("--shire-film") or arg == "--shire-check") and not get_tree().root.has_node("ShireCheck"):
			var check := preload("res://scripts/modes/endless/shire/shire_check.gd").new()
			check.name = "ShireCheck"
			get_tree().root.add_child.call_deferred(check)
			break


## Once a launch: the flags stand for the launch, not for each visit.
func _apply_flags() -> void:
	if get_tree().root.has_meta(&"shire_flags"):
		return
	get_tree().root.set_meta(&"shire_flags", true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shire-reached="):
			var id := arg.trim_prefix("--shire-reached=")
			if Areas.has_id(id):
				Run.furthest_area = id
				# The Areas before it were cut free long since.
				for other: String in Areas.ids():
					if Areas.index_of(other) > 0 and Areas.index_of(other) <= Areas.index_of(id) and not other in Run.shire_revealed:
						Run.shire_revealed.append(other)
	if "--shire-reveal" in OS.get_cmdline_user_args():
		Run.shire_revealed.erase(Run.furthest_area)


# ---------------------------------------------------------------- the look
func _setup_light() -> void:
	var sun := $Sun as DirectionalLight3D
	sun.rotation_degrees = Vector3(-50.0, -45.0, 0.0)
	sun.light_color = Color.WHITE
	sun.light_energy = 1.0
	sun.directional_shadow_max_distance = 110.0


## The page in four inks from the first second, as a run's street is printed
## (round.gd _use_four_inks), the enemy's ink printed on it.
func _use_four_inks() -> void:
	var overlay := get_node_or_null("Camera3D/ParchmentOverlay") as MeshInstance3D
	if overlay == null or not overlay.material_override is ShaderMaterial:
		return
	_page_mat = (overlay.material_override as ShaderMaterial).duplicate() as ShaderMaterial
	overlay.material_override = _page_mat
	_page_mat.set_shader_parameter("palette_mix", 0.0)
	_page_mat.set_shader_parameter("pal_keys", 1.0)
	_page_mat.set_shader_parameter("pal_fourth", FOURTH_INK)
	_page_mat.set_shader_parameter("early_chroma", Ink.EARLY_CHROMA)
	_page_mat.set_shader_parameter("pal_edge", 0.06)
	# The scroll's paper is cold, and it is not burnt round the picture's edge.
	_page_mat.set_shader_parameter("pal_cream", PAPER)
	_page_mat.set_shader_parameter("edge_burn", 0.0)
	var env := ($WorldEnvironment as WorldEnvironment).environment.duplicate() as Environment
	env.background_color = Color.BLACK
	($WorldEnvironment as WorldEnvironment).environment = env
	EnemyInk.print_on(_page_mat)
	tree_exiting.connect(EnemyInk.lift.bind(_page_mat))


# ---------------------------------------------------------------- the scroll
## The printed sheet, in tiles laid flat and unshaded on the ground (none headless).
func _lay_land() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for t: Array in Scroll.tiles(Scroll.new().svg()):
		var r: Rect2 = t[0]
		var tile := MeshInstance3D.new()
		tile.name = "Sheet"
		var plane := PlaneMesh.new()
		plane.size = r.size
		tile.mesh = plane
		tile.position = Vector3(r.get_center().x, 0.0, r.get_center().y)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_texture = t[1]
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		# Clamped, or the filter reaches round to the tile's far edge and a seam shows
		# where two tiles meet.
		mat.texture_repeat = false
		tile.material_override = mat
		tile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(tile)


## Each place: the marker its Surge goes for, the bites printed over its door
## while it is gnawed, and the ground its picture covers made solid.
func _lay_places() -> void:
	var box := Scroll.GNAW_BOX
	for id: String in Land.places():
		var holder := Node3D.new()
		holder.name = "Place_" + id
		add_child(holder)
		var bites := MeshInstance3D.new()
		bites.name = "Bites"
		var plane := PlaneMesh.new()
		plane.size = box.size
		bites.mesh = plane
		bites.position = Land.door(id) + Vector3(box.get_center().x, 0.03, box.get_center().y)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bites.material_override = mat
		bites.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bites.visible = false
		holder.add_child(bites)
		var marker := Node3D.new()
		marker.name = "GnawAt"
		marker.position = Land.door(id) + Vector3(0.0, 0.0, 0.9)
		holder.add_child(marker)
		holder.visible = not Land.is_area(id) or Run.is_reached(id)
		places[id] = {"holder": holder, "bites": bites, "marker": marker, "stage": 0, "prints": {}}
	for id: String in Land.PLACES:
		var f := Land.foot(id)
		if f.has_area():
			_box(Vector3(f.get_center().x, 0.0, f.get_center().y), Vector3(f.size.x, 2.0, f.size.y))


func _box(centre: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = centre + Vector3(0, size.y * 0.5, 0)
	_body.add_child(cs)


## Four walls round the land.
func _lay_bounds() -> void:
	var r := Land.LAND
	for b: Array in [[Vector3(r.get_center().x, 0, r.position.y - 0.5), Vector3(r.size.x + 4, 3, 1)],
			[Vector3(r.get_center().x, 0, r.end.y + 0.5), Vector3(r.size.x + 4, 3, 1)],
			[Vector3(r.position.x - 0.5, 0, r.get_center().y), Vector3(1, 3, r.size.y + 4)],
			[Vector3(r.end.x + 0.5, 0, r.get_center().y), Vector3(1, 3, r.size.y + 4)]]:
		_box(b[0], b[1])


## An unreached patch walled off (or opened again).
func _wall(id: String, shut: bool) -> void:
	if shut and not _walls.has(id):
		var r := Land.patch(id)
		var shape := BoxShape3D.new()
		shape.size = Vector3(r.size.x, 3.0, r.size.y)
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.position = Vector3(r.get_center().x, 1.5, r.get_center().y)
		_body.add_child(cs)
		_walls[id] = cs
	elif not shut and _walls.has(id):
		(_walls[id] as Node).queue_free()
		_walls.erase(id)
	_install_blockers()


## The Colony's ground: the paper, the pictures' feet and the inked patches laid
## over it.
func _install_nav() -> void:
	var none: Array[Dictionary] = []
	_colony.setup_nav(Land.LAND.grow(2.0), none)
	_install_blockers()


func _install_blockers() -> void:
	if _colony == null or _colony.sim == null:
		return
	var list: Array[Dictionary] = []
	for cs: Node in _body.get_children():
		var shape := (cs as CollisionShape3D).shape as BoxShape3D
		if shape == null or cs.is_queued_for_deletion():
			continue
		var p: Vector3 = (cs as CollisionShape3D).position
		list.append({"xf": Transform3D(Basis.IDENTITY, Vector3(p.x, 0, p.z)), "half": Vector2(shape.size.x, shape.size.z) * 0.5})
	_colony.set_dynamic_blockers(get_instance_id(), list)


# ---------------------------------------------------------------- each frame
func _process(delta: float) -> void:
	if _crown_layer != null:
		_crown_layer.queue_redraw()
	if revealing != "":
		_step_reveal(delta)
		return
	if leaving:
		return
	var near := _nearest(Land.PLATE_NEAR)
	if plate != null:
		plate.want(near)
	var at := _nearest(Land.BITE_NEAR)
	var surging := bool(_rat.get("surging"))
	if at != "" and surging and broke == "":
		if at != gnawing:
			gnawed = 0.0
		gnawing = at
		gnawed = minf(1.0, gnawed + delta / GNAW_TIME)
		_colony.gnaw_at = places[at]["marker"]
		_bite_left -= delta
		if _bite_left <= 0.0:
			_bite_left = BITE_GAP
			_throw_bite(at)
		if gnawed >= 1.0:
			_break(at)
	else:
		_colony.gnaw_at = null
		if gnawing != "":
			gnawed = maxf(0.0, gnawed - delta / HEAL_TIME)
			if gnawed <= 0.0:
				_show_leaf(gnawing, 0.0)
				gnawing = ""
	if gnawing != "":
		_show_leaf(gnawing, gnawed)


func _unhandled_input(event: InputEvent) -> void:
	if revealing != "" and _is_press(event):
		get_viewport().set_input_as_handled()
		page.finish()
		return
	if event.is_action_pressed("pause") and not leaving and revealing == "":
		get_viewport().set_input_as_handled()
		leaving = true
		Run.go(TITLE_SCENE, false)


static func _is_press(event: InputEvent) -> bool:
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		return event.is_pressed() and not event.is_echo()
	return false


## The open place nearest the Lead Rat within `reach` of its door, or "".
func _nearest(reach: float) -> String:
	var best := ""
	var best_d := reach
	var p := Vector3(_rat.global_position.x, 0, _rat.global_position.z)
	for id: String in Land.open_places(Run):
		if not places.has(id) or not (places[id]["holder"] as Node3D).visible:
			continue
		var d := p.distance_to(Land.door(id) + Vector3(0, 0, 0.6))
		if d <= best_d:
			best_d = d
			best = id
	return best


func _show_leaf(id: String, share: float) -> void:
	var stage := clampi(int(floor(share * Scroll.STAGES + 0.0001)), 0, Scroll.STAGES)
	var p: Dictionary = places[id]
	if int(p["stage"]) == stage:
		return
	p["stage"] = stage
	var bites: MeshInstance3D = p["bites"]
	bites.visible = stage > 0 and DisplayServer.get_name() != "headless"
	if not bites.visible:
		return
	var prints: Dictionary = p["prints"]
	if not prints.has(stage):
		var img := Image.new()
		img.load_svg_from_string(Scroll.gnaw_svg(id, stage), 1.0)
		img.generate_mipmaps()
		prints[stage] = ImageTexture.create_from_image(img)
	(bites.material_override as StandardMaterial3D).albedo_texture = prints[stage]


## Teeth on the door: a bite's red and its splinters thrown, at a spot on it.
func _throw_bite(id: String) -> void:
	var d := Land.door(id)
	var spot := d + Vector3(_rng.randf_range(-1.1, 1.1), _rng.randf_range(0.2, 1.2), 0.5)
	var out := Vector3(_rng.randf_range(-0.6, 0.6), 0.4, 1.0).normalized()
	Vfx.play(get_tree(), &"door_dust", spot, out, 0.7)
	if _rng.randf() < 0.55:
		Vfx.play(get_tree(), &"nibble", spot, out, 1.0)
	if plate != null:
		plate.bite()


## Through: the door bursts, and after a breath the run (or the Nest, or the
## Telling) comes in behind the swarm.
func _break(id: String) -> void:
	broke = id
	leaving = true
	_show_leaf(id, 1.0)
	var d := Land.door(id)
	Vfx.play(get_tree(), &"boss_break", d + Vector3(0, 1.0, 0.6), Vector3(0, 0, 1), 1.2)
	Vfx.play(get_tree(), &"door_dust", d + Vector3(0, 0.6, 0.6), Vector3(0, 0.3, 1), 1.4)
	GameFeel.shake_camera(get_tree(), 0.35)
	if plate != null:
		plate.want("")
	get_tree().create_timer(BREAK_HOLD).timeout.connect(_go_through.bind(id))


func _go_through(id: String) -> void:
	match id:
		"nest":
			Run.shire_at = "nest"
			Run.save_run()
			Run.open_nest()
		"starstone":
			Run.shire_at = "starstone"
			Run.save_run()
			get_tree().root.set_meta(&"story_after", "shire")
			Run.go(STORY_SCENE, true)
		_:
			Run.start_in(id)


# ---------------------------------------------------------------- reveals
func _begin_reveals() -> void:
	# Wait for the swarm to run off the picture first.
	var t := get_node_or_null("/root/Transition")
	while t != null and bool(t.call("is_running")):
		await get_tree().process_frame
	_next_reveal()


func _next_reveal() -> void:
	if reveals.is_empty():
		revealing = ""
		_camera.set("hold", 0.0)
		_rat.set_physics_process(true)
		return
	revealing = reveals.pop_front()
	_reveal_t = 0.0
	if places.has(revealing):
		(places[revealing]["holder"] as Node3D).visible = true
	var r := Land.patch(revealing)
	_camera.set("hold_at", Vector3(r.get_center().x, 0, r.get_center().y))
	_rat.set_physics_process(false)
	_rat.set("velocity", Vector3.ZERO)
	if plate != null:
		plate.want("")


func _step_reveal(delta: float) -> void:
	_reveal_t += delta
	var turn := clampf(_reveal_t / TURN, 0.0, 1.0)
	if UiKit.reduce_motion():
		turn = 1.0
	_camera.set("hold", turn)
	if turn >= 1.0 and not page.is_cutting() and page.covers(revealing):
		page.cut_away(revealing)


func _on_cut(id: String) -> void:
	Run.mark_revealed(id)
	_wall(id, false)
	get_tree().create_timer(HOLD_AFTER).timeout.connect(func() -> void:
		var back := create_tween()
		back.tween_method(func(v: float) -> void: _camera.set("hold", v), 1.0, 0.0, TURN)
		back.finished.connect(_next_reveal))


# ---------------------------------------------------------------- the crown
## The Lead Rat's crown, in our yellow, over its head (chain_marks.gd's).
func _print_crown() -> void:
	var px := ChainMarks.PRINT * ChainMarks.UNIT * Woodcut.pixel_scale(_crown_layer)
	_crown = Woodcut.raster(Vector2(30, 26), [[ChainMarks.CROWN, Woodcut.INK, 2.0], [ChainMarks.CROWN_FACE, ChainMarks.YELLOW, 0.0],
			[ChainMarks.CROWN_CUTS, Woodcut.INK, 0.0], [ChainMarks.CROWN_GEMS, Woodcut.RED, 0.0]], px)


func _draw_crown() -> void:
	if _crown == null or _figure == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var at := _crown_layer.get_global_transform().affine_inverse() * cam.unproject_position(_figure.head.global_position)
	var metre := _crown_layer.size.y / cam.size
	at.y -= maxf(0.14 * metre, 5.0)
	var s := ChainMarks.CROWN_LEAST * (_crown_layer.size.y / 720.0) / 30.0
	_crown_layer.draw_texture_rect(_crown, Rect2(at - Vector2(15 + Woodcut.PAD, 24 + Woodcut.PAD) * s, Vector2(30 + Woodcut.PAD * 2.0, 26 + Woodcut.PAD * 2.0) * s), false)


## The two materials the Lead Rat's figure is cut in (street_figures.gd ink(),
## rim()), without the street's pools.
class _Ink:
	extends Node
	const BODY := preload("res://shaders/ink/ink_titan.gdshader")
	const RIM := preload("res://shaders/ink/ink_titan_rim.gdshader")

	func ink(tint: Color, rim_tint: Color, width: float, tones := true) -> ShaderMaterial:
		var body := ShaderMaterial.new()
		body.shader = BODY
		body.set_shader_parameter("tint", tint)
		body.set_shader_parameter("vertex_tones", tones)
		if width > 0.0:
			body.next_pass = rim(rim_tint, width)
		return body

	func rim(tint: Color, width: float) -> ShaderMaterial:
		var edge := ShaderMaterial.new()
		edge.shader = RIM
		edge.set_shader_parameter("tint", tint)
		edge.set_shader_parameter("rim_width", width)
		return edge
