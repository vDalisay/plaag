## Standalone sample tryout level showcasing public-domain historical woodcuts
## & engravings (Viollet-le-Duc, Paul Furst, Robert Hooke, Vesalius, Holbein,
## Louis Figuier) as a cohesive 2.5D paper-theater diorama + ink-pressed UI.
##
## Does NOT modify the main game. Controls: WASD move Lead Rat, Tab toggle UI
## showcase cards, R reset camera. Supports --screenshot=<path> --screenshot-delay=<s>
## and --no-ui for clean diorama-only inspection.
extends Node3D

const Props := preload("res://scripts/town_props.gd")
const CUT := "res://assets_tryout/cutouts/"

var _props := Props.new(1347)
var _cam: Camera3D
var _lead: Node3D
var _lead_vel := Vector3.ZERO
var _swarm: Array[Dictionary] = []
var _npcs: Array[Dictionary] = []
var _doctor: Node3D
var _lanterns: Array[OmniLight3D] = []
var _ui_root: Control
var _time := 0.0
var _focus := Vector3(0.0, 1.4, 2.2)


func _ready() -> void:
	_setup_env_and_camera()
	_build_ground()
	_build_diorama_architecture()
	_build_actors()
	_build_showcase_ui()
	_parse_args()


func _setup_env_and_camera() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.14, 0.11, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.84, 0.76, 0.64)
	env.ambient_light_energy = 0.72
	env.fog_enabled = true
	env.fog_light_color = Color(0.22, 0.18, 0.14)
	env.fog_density = 0.016
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -34.0, 0.0)
	sun.light_color = Color(1.0, 0.92, 0.78)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.shadow_blur = 1.8
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)

	_cam = Camera3D.new()
	_cam.fov = 38.0
	add_child(_cam)
	_cam.position = Vector3(0.0, 11.5, 19.5)
	_cam.look_at(_focus, Vector3.UP)


func _build_ground() -> void:
	# Hand-inked parchment cobblestone street texture generated cleanly in code
	var img := Image.create(512, 512, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for y in 512:
		for x in 512:
			var n := sin(float(x) * 0.06) * cos(float(y) * 0.05) * 0.04 + rng.randf_range(-0.025, 0.025)
			var base := Color(0.56 + n, 0.49 + n, 0.39 + n, 1.0)
			# Cobblestone grid mortar lines (staggered rows)
			var row := int(y / 24)
			var ox := (row % 2) * 18
			var lx := (x + ox) % 36
			var ly := y % 24
			if lx <= 2 or ly <= 2:
				base = base.darkened(0.45)
			elif lx == 3 or ly == 3:
				base = base.lightened(0.08)
			else:
				var tone := float(hash(Vector2i(int((x + ox) / 36), row)) % 100) / 100.0
				base = base.darkened(tone * 0.14)
			img.set_pixel(x, y, base)
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.uv1_scale = Vector3(16.0, 16.0, 1.0)
	mat.roughness = 0.96

	var plane := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(70.0, 70.0)
	plane.mesh = pm
	plane.material_override = mat
	add_child(plane)

	# Subtle crimson plague puddles / stains on the cobbles
	for spot: Array in [[Vector3(-2.6, 0.02, 2.8), 1.4], [Vector3(4.2, 0.02, 4.0), 1.0]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.58, 0.10, 0.08, 0.65)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.4
		var disc := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = float(spot[1])
		cm.bottom_radius = float(spot[1])
		cm.height = 0.015
		disc.mesh = cm
		disc.material_override = m
		disc.position = spot[0]
		add_child(disc)


## Builds a crisp paper-theater 2.5D cutout plane standing upright in 3D space,
## casting real grounded shadows on the cobblestone street!
func _make_cutout(file: String, height_u: float, pos: Vector3, rot_y_deg := 0.0,
		billboard := false, tint := Color.WHITE) -> MeshInstance3D:
	var tex := load(CUT + file) as Texture2D
	if tex == null:
		push_warning("WoodcutTryout: missing cutout %s" % file)
		return null
	var sz := tex.get_size()
	var aspect := sz.x / maxf(sz.y, 1.0)
	var w := height_u * aspect

	var qm := QuadMesh.new()
	qm.size = Vector2(w, height_u)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.albedo_color = tint
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.45
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.95
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if billboard:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	var mi := MeshInstance3D.new()
	mi.mesh = qm
	mi.material_override = mat
	mi.position = Vector3(pos.x, height_u * 0.5 + pos.y, pos.z)
	mi.rotation_degrees.y = rot_y_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	return mi


func _add_lantern_glow(pos: Vector3, col := Color(1.0, 0.62, 0.22), energy := 2.4, rng := 8.5) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	add_child(l)
	_lanterns.append(l)


func _build_diorama_architecture() -> void:
	# Back medieval street wall: towering Viollet-le-Duc timber & stone facades!
	_make_cutout("house_laval.png", 9.6, Vector3(-9.4, 0.0, -4.8), 11.0, false, Color(0.88, 0.82, 0.72))
	_make_cutout("house_chateaudun.png", 10.6, Vector3(-2.6, 0.0, -5.6), 3.0, false, Color(0.94, 0.88, 0.78))
	_make_cutout("house_boutique.png", 7.8, Vector3(4.0, 0.0, -4.8), -4.0, false, Color(0.92, 0.86, 0.76))
	_make_cutout("house_laval.png", 9.2, Vector3(10.4, 0.0, -4.4), -13.0, false, Color(0.82, 0.76, 0.67))

	# Foreground framing wing houses on far left & right for stage depth
	_make_cutout("house_boutique.png", 7.6, Vector3(-13.8, 0.0, 2.2), 42.0, false, Color(0.76, 0.71, 0.63))
	_make_cutout("house_laval.png", 8.2, Vector3(14.0, 0.0, 2.6), -40.0, false, Color(0.76, 0.71, 0.63))

	# Plaza centerpiece: Viollet-le-Duc's 13th-century stone lion-head well!
	_make_cutout("well_medieval.png", 2.5, Vector3(-0.2, 0.0, 0.8), 0.0, false, Color(0.94, 0.89, 0.80))

	# Warm atmospheric window/doorway lantern pools casting golden light on cobbles & facades
	_add_lantern_glow(Vector3(-2.6, 3.2, -4.2), Color(1.0, 0.64, 0.24), 2.8, 10.5)
	_add_lantern_glow(Vector3(4.2, 2.8, -3.5), Color(1.0, 0.60, 0.20), 2.6, 9.5)
	_add_lantern_glow(Vector3(-9.4, 3.0, -3.4), Color(0.96, 0.56, 0.22), 2.2, 9.0)
	# Subtle eerie crimson plague glow near the infected victims
	_add_lantern_glow(Vector3(-2.8, 1.4, 3.2), Color(0.95, 0.16, 0.12), 1.6, 6.5)


func _build_actors() -> void:
	# 1. The Plague Doctor (Paul Furst 1656 engraving standee!) on the right side
	_doctor = _make_cutout("plague_doctor_standee.png", 3.4, Vector3(5.6, 0.0, 2.4), 0.0, true, Color(0.96, 0.90, 0.80))
	# Sage herb glow at the Plague Doctor's feet
	_add_lantern_glow(Vector3(5.6, 1.5, 2.8), Color(0.45, 0.75, 0.42), 1.5, 6.0)

	# 2. Medieval Townsfolk from Viollet-le-Duc (2 healthy, 2 crimson-infected!)
	var npc_specs := [
		{"file": "npc_noble.png", "pos": Vector3(-5.8, 0.0, 1.6), "infected": false, "h": 2.7, "phase": 0.0},
		{"file": "npc_builder.png", "pos": Vector3(-2.8, 0.0, 3.0), "infected": true, "h": 2.6, "phase": 1.7},
		{"file": "npc_noble.png", "pos": Vector3(1.8, 0.0, 4.2), "infected": true, "h": 2.65, "phase": 3.1},
		{"file": "npc_builder.png", "pos": Vector3(2.8, 0.0, -1.2), "infected": false, "h": 2.6, "phase": 4.4},
	]
	for sp in npc_specs:
		var tint := Color(0.84, 0.24, 0.20) if sp["infected"] else Color(0.92, 0.87, 0.77)
		var mi := _make_cutout(sp["file"], sp["h"], sp["pos"], 0.0, true, tint)
		if mi:
			_npcs.append({"node": mi, "home": sp["pos"], "phase": sp["phase"], "infected": sp["infected"]})

	# 3. Playable 3D Ink Lead Rat with Glowing Red Eyes + 22 scurrying ink swarm rats!
	_lead = Node3D.new()
	_lead.position = Vector3(-0.6, 0.0, 4.8)
	add_child(_lead)
	_props.rat(_lead, Vector3.ZERO, 0.0, 1.55)
	# Twin glowing crimson eyes on the Lead Rat
	var eye_m := StandardMaterial3D.new()
	eye_m.albedo_color = Color(1.0, 0.1, 0.06)
	eye_m.emission_enabled = true
	eye_m.emission = Color(1.0, 0.12, 0.06)
	eye_m.emission_energy_multiplier = 4.0
	for sx: float in [-1.0, 1.0]:
		var e := MeshInstance3D.new()
		e.mesh = _props.sphere(0.11, 8)
		e.material_override = eye_m
		e.position = Vector3(sx * 0.18, 0.40, 0.68)
		_lead.add_child(e)

	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for i in 24:
		var r := Node3D.new()
		var a := float(i) * 2.39996
		var rad := 0.9 + sqrt(float(i + 1)) * 0.65
		var off := Vector3(cos(a) * rad, 0.0, sin(a) * rad * 0.8 + 1.1)
		r.position = _lead.position + off
		var is_pup := i >= 18
		_props.rat(r, Vector3.ZERO, 0.0, 0.72 if is_pup else 1.05)
		if is_pup:
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.42, 0.34, 0.27)
			for m: Node in r.find_children("*", "MeshInstance3D", true, false):
				(m as MeshInstance3D).material_override = pm
		add_child(r)
		_swarm.append({"node": r, "off": off, "phase": rng.randf() * TAU})


func _build_showcase_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_ui_root = Control.new()
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_ui_root)

	# 1. Top-center Boss Plate with Paul Furst's engraved Plague Doctor portrait!
	var boss := PanelContainer.new()
	boss.add_theme_stylebox_override("panel", UiKit.panel_box(Color(UiKit.PARCHMENT, 0.94), 3, 10, 4))
	_ui_root.add_child(boss)
	boss.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 18)
	boss.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 14)
	boss.add_child(brow)

	var crest := TextureRect.new()
	crest.texture = load(CUT + "plague_doctor_crest.png") as Texture2D
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.custom_minimum_size = Vector2(58, 58)
	brow.add_child(crest)

	var bcol := VBoxContainer.new()
	bcol.add_theme_constant_override("separation", 4)
	brow.add_child(bcol)
	var btitle := UiKit.label("The Plague Doctor  ·  Woodcut Sample Tryout", UiKit.SIZE_LARGE, UiKit.INK, 0, true)
	bcol.add_child(btitle)
	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(310, 14)
	bar_bg.color = UiKit.PARCHMENT_DARK
	bcol.add_child(bar_bg)
	var bar_fill := ColorRect.new()
	bar_fill.size = Vector2(180, 14)
	bar_fill.color = UiKit.RED
	bar_bg.add_child(bar_fill)
	var bsub := UiKit.label("Viollet-le-Duc architecture & NPCs  ·  Furst Plague Doctor  ·  WASD move  ·  Tab toggle cards", UiKit.SIZE_SMALL - 1, UiKit.SEPIA)
	bcol.add_child(bsub)

	# 2. Bottom showcase strip: 4 Evolve / Upgrade Cards with authentic public-domain engravings!
	var strip := HBoxContainer.new()
	strip.alignment = BoxContainer.ALIGNMENT_CENTER
	strip.add_theme_constant_override("separation", 14)
	_ui_root.add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 16)
	strip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	strip.grow_vertical = Control.GROW_DIRECTION_BEGIN

	var cards := [
		{"img": "rat_card_ink.png", "title": "Plague Litters", "sub": "Figuier (1870)", "col": UiKit.INK},
		{"img": "flea_ink.png", "title": "Cursed Fleas", "sub": "Hooke (1665)", "col": UiKit.RED_DARK},
		{"img": "skull_ink.png", "title": "Carrion Tide", "sub": "Vesalius (1543)", "col": UiKit.AMBER.darkened(0.2)},
		{"img": "death_card_ink.png", "title": "Blood Clock", "sub": "Holbein (1538)", "col": UiKit.RED_DARK},
	]
	for c in cards:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(176, 150)
		var st := UiKit.panel_box(Color(UiKit.PARCHMENT_LIGHT, 0.95), 2, 10, 4)
		st.border_color = c["col"]
		card.add_theme_stylebox_override("panel", st)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		card.add_child(v)
		var tr := TextureRect.new()
		tr.texture = load(CUT + c["img"]) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(150, 88)
		tr.modulate = c["col"]
		v.add_child(tr)
		var tl := UiKit.label(c["title"], UiKit.SIZE_BODY - 1, UiKit.INK, 0, true)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(tl)
		var sl := UiKit.label(c["sub"], UiKit.SIZE_SMALL - 2, UiKit.SEPIA)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(sl)
		strip.add_child(card)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_TAB and _ui_root:
			_ui_root.visible = not _ui_root.visible


func _process(delta: float) -> void:
	_time += delta
	# Move Lead Rat with WASD / Arrows
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var want := Vector3(dir.x, 0.0, dir.y) * 6.5
	_lead_vel = _lead_vel.move_toward(want, 32.0 * delta)
	_lead.position += _lead_vel * delta
	_lead.position.x = clampf(_lead.position.x, -10.5, 10.5)
	_lead.position.z = clampf(_lead.position.z, -2.5, 8.0)
	if _lead_vel.length_squared() > 0.1:
		_lead.rotation.y = lerp_angle(_lead.rotation.y, atan2(_lead_vel.x, _lead_vel.z), 12.0 * delta)
	elif _time < 100.0:
		# Gentle idle scurry look toward the infected townsperson
		_lead.rotation.y = lerp_angle(_lead.rotation.y, atan2(-2.2, -1.8), 2.0 * delta)

	# Swarm rats follow Lead Rat with paper-stage bob
	for s in _swarm:
		var rn: Node3D = s["node"]
		var ph: float = s["phase"]
		var goal := _lead.position + (s["off"] as Vector3) + Vector3(sin(_time * 1.9 + ph) * 0.35, 0.0, cos(_time * 1.5 + ph) * 0.35)
		var to := goal - rn.position
		rn.position += to * minf(1.0, delta * 3.8)
		rn.position.y = absf(sin(_time * 14.0 + ph)) * 0.06
		if to.length_squared() > 0.002:
			rn.rotation.y = lerp_angle(rn.rotation.y, atan2(to.x, to.z), 8.0 * delta)

	# Paper-theater NPC waddle & infected shiver
	for npc in _npcs:
		var n: Node3D = npc["node"]
		var ph: float = npc["phase"]
		var home: Vector3 = npc["home"]
		var inf: bool = npc["infected"]
		var sway := sin(_time * (4.5 if inf else 1.8) + ph)
		n.position.x = home.x + sin(_time * 0.6 + ph) * (0.35 if inf else 1.1)
		n.rotation_degrees.z = sway * (4.5 if inf else 2.2)

	if _doctor != null:
		_doctor.rotation_degrees.z = sin(_time * 1.6) * 2.0
		_doctor.position.x = 5.6 + sin(_time * 0.5) * 0.7

	# Warm candlelight flicker
	for i in _lanterns.size():
		_lanterns[i].light_energy = (2.4 if i < 3 else 1.55) + sin(_time * 7.0 + float(i) * 2.1) * 0.22

	# Smooth diorama camera tracking
	var target_focus := Vector3(_lead.position.x * 0.35, 1.8, 1.0)
	_focus = _focus.lerp(target_focus, 1.0 - exp(-3.5 * delta))
	_cam.position = _focus + Vector3(0.0, 9.6, 17.8)
	_cam.look_at(_focus, Vector3.UP)


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	var shot := ""
	var delay := 1.2
	for a in args:
		if a == "--no-ui" and _ui_root:
			_ui_root.visible = false
		elif a.begins_with("--screenshot="):
			shot = a.trim_prefix("--screenshot=")
		elif a.begins_with("--screenshot-delay="):
			delay = float(a.trim_prefix("--screenshot-delay="))
	if not shot.is_empty():
		_take_shot(shot, delay)


func _take_shot(path: String, delay: float) -> void:
	await get_tree().create_timer(delay, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("tryout screenshot saved to ", path)
	get_tree().quit()
