extends Node
## Dev only (--boss-gallery=<kind,...>): the street is stopped and every drawing
## of the named Exterminators is stood on it, then one of each beside townsfolk
## and the Colony's loved figures at 13, 34, 55 and 70 m. Saves to builds/shots.

const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")

var game: Node
var driver: RefCounted
var kinds := PackedStringArray()
var tag := "g"
var only := PackedStringArray()
var quarters := false
var gap := 6.7
var _cam: Camera3D
var _props: Array[Node3D] = []


func start(scene: Node, probe: RefCounted, of: PackedStringArray) -> void:
	game = scene
	driver = probe
	kinds = of
	process_mode = PROCESS_MODE_ALWAYS
	scene.add_child(self)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gallery-tag="):
			tag = a.trim_prefix("--gallery-tag=")
		if a.begins_with("--gallery-poses="):
			only = a.trim_prefix("--gallery-poses=").split(",", false)
		# --gallery-quarters: each aimed drawing four times, as each quarter of the page sees it.
		if a == "--gallery-quarters":
			quarters = true
		# --gallery-gap=<m>: room between drawings on a sheet, for wide strokes.
		if a.begins_with("--gallery-gap="):
			gap = float(a.trim_prefix("--gallery-gap="))
	_run()


func _run() -> void:
	var began := Time.get_ticks_msec()
	for kind in kinds:
		for pose: String in Foundry.KINDS.get(kind, {"POSES": {}}).POSES:
			Foundry.now(kind, pose)
	print("GALLERY cut in ms ", Time.get_ticks_msec() - began)
	_cam = get_viewport().get_camera_3d()
	for hud in game.find_children("*", "CanvasLayer", true, false):
		if (hud as CanvasLayer).layer >= 0:
			(hud as CanvasLayer).visible = false
	get_tree().paused = true
	_cam.process_mode = Node.PROCESS_MODE_DISABLED
	for chunk: Node in game.chunks.values():
		for lot: Dictionary in chunk._houses:
			lot.root.hide()
		chunk.scenery.hide()
	for i in 4:
		await get_tree().process_frame
	var home: Vector3 = game._rat.position
	for kind in kinds:
		if kind == "sludge":
			await _sludge(home)
			continue
		if kind.begins_with("throws_"):
			await _throws(kind.trim_prefix("throws_"), home)
			continue
		await _sheet(kind, home + Vector3(-44, 0, 30))
		if kind == "wrath":
			await _signs(home + Vector3(-44, 0, 30))
		await _beside(kind, home)
	print("GALLERY_DONE")
	get_tree().quit()


func _aim(at: Vector3, view: float) -> void:
	_cam.size = view
	_cam.global_position = at + _cam.global_basis.z * 70.0


func _stand(kind: String, pose: String, at: Vector3, yaw := 0.0) -> Node3D:
	if kind == "wrath":
		return _copy(pose, at, yaw, "", false)
	var f := Figure.new()
	add_child(f)
	f.kind = kind
	Foundry.pigment(kind)
	f.top_level = true
	f.add_child(f.block)
	f.block.mesh = Foundry.now(kind, pose)
	f.global_position = at
	f.block.transform.basis = (Basis(Vector3.RIGHT, -Figure.LEAN) * Basis(Vector3.UP, yaw)).scaled(Vector3.ONE * float(Figure.SIZE.get(kind, 1.0)))
	# His eye's glint, at its largest drawing, where he has one.
	f.drawn = kind
	f.glint.mesh = Figure._star()
	f.add_child(f.glint)
	f._glint_from = 0
	f._twinkle(pose, 1)
	_props.append(f)
	return f


## Wrath's tar copy (wrath_meshes.gd) as wrath.gd shows it: on all fours, not leaned, at
## one and a half times the Lead Rat at its full size, turned three-quarters to the page;
## with a Patron's sign hung where its drawing marks the place.
func _copy(pose: String, at: Vector3, yaw: float, patron: String, out: bool) -> Node3D:
	const CopyCut := preload("res://scripts/modes/endless/bosses/wrath_meshes.gd")
	var root := Node3D.new()
	add_child(root)
	Foundry.pigment("wrath")
	Foundry.each("wrath", "flat_tones", true)
	var body := MeshInstance3D.new()
	body.mesh = Foundry.now("wrath", pose)
	root.add_child(body)
	for place: String in CopyCut.SIGNS.get(patron, []):
		var art := Foundry.now("wrath", "sign_%s_%s%s" % [patron, place, "_out" if out else ""])
		if art == null or art.get_surface_count() == 0:
			continue
		var sign := MeshInstance3D.new()
		sign.mesh = art
		sign.transform = body.mesh.get_meta("anchor_" + place, Transform3D.IDENTITY)
		root.add_child(sign)
	root.top_level = true
	root.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.5 + yaw).scaled(Vector3.ONE * 1.26 * 1.5), at)
	_props.append(root)
	return root


## Every Patron's sign on the copy, at rest on its gathered body and as its power leaves it.
func _signs(home: Vector3) -> void:
	const CopyCut := preload("res://scripts/modes/endless/bosses/wrath_meshes.gd")
	# One page a Patron, each under the lantern: the sign at rest on the walking copy,
	# and out as it lunges.
	for patron: String in CopyCut.SIGNS:
		_copy("walk1", home + Vector3(-gap * 0.5, 0, 0), 0.0, patron, false)
		_copy("lunge", home + Vector3(gap * 0.5, 0, 0), 0.0, patron, true)
		_aim(home + Vector3(0, 1.0, 0), gap * 1.9)
		RenderingServer.global_shader_parameter_set(&"endless_lantern_at", home)
		await _shot("wrath_sign_%s" % patron)
		_clear()


## Wrath's sludge (colony_cut.gd SLUDGE) beside the Colony's Adults: each drawing
## close, theirs above and ours below; then a pack of them among the swarm at the
## four views.
func _sludge(home: Vector3) -> void:
	const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
	var baked := Cut.bake(Cut.SLUDGE)
	var theirs := _batch(baked[0], Cut.ink_sludge(baked[1] as Texture2D))
	var plain := Cut.bake(Cut.ADULT)
	var ours := _batch(plain[0], Cut.ink(plain[1] as Texture2D, Cut.ADULT))
	var sheet := home + Vector3(-44, 0, 30)
	# Standing, slinking (a trot), the gallop, the bite, slumping, a puddle.
	var drawn := [0.25, 0.47, 1.0, 0.05, 0.15, 0.21]
	for i in drawn.size():
		_rat(theirs, i, sheet + Vector3((i - 2.5) * 1.1, 0, -0.8), drawn[i], -1.27 + 0.05 * i)
	for i in 4:
		_rat(ours, i, sheet + Vector3((i - 2.5) * 1.1, 0, 0.8), drawn[i], -1.27 + 0.05 * i)
	theirs.multimesh.visible_instance_count = drawn.size()
	ours.multimesh.visible_instance_count = 4
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", sheet)
	_aim(sheet + Vector3(0, 0.3, 0), 4.2)
	await _shot("sludge_sheet")
	_aim(sheet + Vector3(0, 0.3, 0), 13.0)
	await _shot("sludge_sheet13")
	# A pack of sixteen coming on at a swarm of ours (twenty-four, drawn as the sim draws them).
	for i in 24:
		var at := home + Vector3(-1.0, 0, 0.5) + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4 + 0.7) * sqrt(i + 1.0) * 0.6
		_rat(ours, i, at, [1.0, 0.47, 0.25, 0.05][i % 4], atan2(-1.0, -0.6) + 0.4 * sin(i * 1.3))
	ours.multimesh.visible_instance_count = 24
	for i in 16:
		var at := home + Vector3(5.0, 0, 3.0) + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i + 1.0) * 0.55
		_rat(theirs, i, at, [1.0, 0.47, 0.05, 0.25][i % 4], atan2(1.0, 0.6) + 0.3 * sin(i * 1.7))
	theirs.multimesh.visible_instance_count = 16
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", home)
	for view: float in [13.0, 34.0, 55.0, 70.0]:
		_aim(home + Vector3(2.0, 0.5, 1.0), view)
		await _shot("sludge_%02d" % int(view))
	theirs.queue_free()
	ours.queue_free()


## A thrower and his throws (throw_meshes.gd) at life about the Lead Rat, under the lantern:
## what flies in the air, what lands and lies, at 22 m; then close at 13 m and with a swarm of
## ours walking in it at 34 m (--boss-gallery=throws_<kind>).
func _throws(kind: String, home: Vector3) -> void:
	const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
	const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
	Foundry.each(kind, "lift", 0.5)
	Foundry.each(kind, "window_radius", 0.0)
	var holder := Node3D.new()
	add_child(holder)
	_props.append(holder)
	var plain := Cut.bake(Cut.ADULT)
	var ours := _batch(plain[0], Cut.ink(plain[1] as Texture2D, Cut.ADULT))
	# [drawing, where from the Lead Rat, size, turned about z (in the air), about y]
	var laid: Array = []
	var close := Vector3.ZERO
	match kind:
		"fumigator":
			_stand(kind, "bellows2", home + Vector3(-13, 0, -4))
			_stand(kind, "bellows_hit", home + Vector3(-7, 0, -4))
			laid = [["gust1", Vector3(-7, 0, -4), 1.0, 0.0, 0.0], ["pot", Vector3(-1, 4.2, -5), 0.085 * 1.8, 0.9, 0.0],
				["burst_pot", Vector3(3.4, 0, -1.6), 1.0, 0.0, 0.0], ["cloud0", Vector3(4.2, 0, -0.6), 1.0, 0.0, 0.0], ["cloud2", Vector3(10.5, 0, -0.6), 1.0, 0.0, 0.0]]
			close = Vector3(4.2, 0, -0.6)
		"doctor":
			_stand(kind, "aloft1", home + Vector3(-10, 0, -3))
			laid = [["bottle", Vector3(-3.5, 3.6, -4), 0.085 * 1.6, 1.3, 0.0], ["vitriol0", Vector3(3.5, 0, -0.6), 1.0, 0.0, 0.0], ["vitriol1", Vector3(9.5, 0, -0.6), 1.0, 0.0, 0.0]]
			close = Vector3(3.5, 0, -0.6)
		"catcher":
			_stand(kind, "wind1", home + Vector3(-11, 0, -3))
			laid = [["jaws", Vector3(-4.5, 3.2, -4), 1.0, 0.7, 0.0], ["jaws_wait0", Vector3(1.8, 0, -0.8), 1.0, 0.0, 0.0], ["jaws_shut", Vector3(6.4, 0, -0.8), 1.0, 0.0, 0.0],
				["bait", Vector3(10.6, 0, -0.8), 1.0, 0.0, 0.0]]
			close = Vector3(3.8, 0, -0.8)
		"net_caster":
			_stand(kind, "throw1", home + Vector3(-12, 0, -3))
			laid = [["net_fly0", Vector3(-7, 3.0, -6), 1.0, 0.3, 0.0], ["net_fly1", Vector3(-2.5, 3.4, -6), 1.0, -0.2, 0.0], ["net_fly2", Vector3(3.5, 3.2, -6), 1.0, 0.15, 0.0],
				["net_laid", Vector3(6.5, 0, 0.5), 1.0, 0.0, 0.0]]
			close = Vector3(6.5, 0, 0.5)
		"quarantine_master":
			_stand(kind, "hurl", home + Vector3(-12, 0, -4))
			laid = [["post", Vector3(-6.5, 3.4, -5), 1.35, 0.8, 0.0]]
			for i in 4:
				laid.append(["post", Vector3(-1.5 + 3.0 * i, 0, -1.0), 1.35, 0.0, 0.0])
			for i in 3:
				laid.append(["chain_ground", Vector3(-1.5 + 3.0 * i, 0, -1.0), 1.0, 0.0, PI * 0.5])
			laid.append(["chain_loose", Vector3(-1.5, 0, -1.0), 1.0, 0.0, -PI * 0.5])
			laid.append(["chain_loose", Vector3(7.5, 0, -1.0), 1.0, 0.0, PI * 0.5])
			laid.append(["post_down", Vector3(12.5, 0, 2.5), 1.35, 0.0, 0.0])
			laid.append(["chain_fallen", Vector3(9.5, 0, 2.5), 1.0, 0.0, PI * 0.5])
			close = Vector3(3.0, 0, -1.0)
	for l: Array in laid:
		var art := Marks.token(holder, l[0], float(Marks.Tokens.ASKED[l[0]]) * float(l[2]))
		art.global_transform = Transform3D(Basis(Vector3.UP, float(l[4])) * Basis(Vector3.BACK, float(l[3])), home + (l[1] as Vector3))
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", home)
	_aim(home + Vector3(0, 1.0, -1.0), 22.0)
	await _shot("throws_%s" % kind)
	_aim(home + close + Vector3(0, 0.5, 0), 13.0)
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", home + close)
	await _shot("throws_%s13" % kind)
	# A swarm of ours walking in what lies there.
	for i in 30:
		var at := home + close + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4 + 0.3) * sqrt(i + 1.0) * 0.62
		_rat(ours, i, at, [1.0, 0.47, 0.25, 0.05][i % 4], 0.7 * sin(i * 1.3) - 1.2)
	ours.multimesh.visible_instance_count = 30
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", home + close)
	_aim(home + close + Vector3(0, 0.5, 0), 13.0)
	await _shot("throws_%s13_rats" % kind)
	_aim(home + Vector3(0, 1.0, -1.0), 34.0)
	RenderingServer.global_shader_parameter_set(&"endless_lantern_at", home)
	await _shot("throws_%s34" % kind)
	ours.queue_free()
	_clear()


func _batch(mesh: Mesh, ink: ShaderMaterial) -> MultiMeshInstance3D:
	const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = 40
	mm.visible_instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = ink
	mmi.custom_aabb = AABB(Vector3(-400, -4, -400), Vector3(800, 12, 800))
	add_child(mmi)
	Cut.split_rim(mmi)
	return mmi


func _rat(batch: MultiMeshInstance3D, i: int, at: Vector3, drawing: float, yaw: float) -> void:
	const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
	var coat := Cut.coat(0.2 + fmod(i * 0.37, 0.8), 0.0)
	coat.a = drawing
	batch.multimesh.set_instance_color(i, coat)
	batch.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * 0.92), at))


func _clear() -> void:
	for p in _props:
		p.queue_free()
	_props.clear()


func _sheet(kind: String, home: Vector3) -> void:
	var names: Array = Foundry.KINDS[kind].POSES.keys()
	if not only.is_empty():
		names = names.filter(func(n): return Array(only).any(func(o): return n.begins_with(o)))
	var yaws := []
	if quarters:
		var each := []
		for n: String in names:
			for q in (4 if Foundry.KINDS[kind].AIMED.get(n, false) else 1):
				each.append(n + ("@%d" % q if q else ""))
				yaws.append(q * PI * 0.5)
		names = each
	Foundry.each(kind, "lift", 8.0)
	Foundry.each(kind, "window_radius", 0.0)
	var across := 4 if quarters else 5
	var page := 0
	for first in range(0, names.size(), across * 2):
		for i in mini(across * 2, names.size() - first):
			var at := home + Vector3((i % across - (across - 1) * 0.5) * gap, 0, (i / across) * gap * 1.28 - gap * 0.45)
			_stand(kind, names[first + i], at, yaws[first + i] if quarters else 0.0)
		_aim(home + Vector3(0, 1.4, 0), 19.0 * gap / 6.7)
		if kind == "wrath":
			# Under the lantern, as it is seen in a fight (the Lead Rat's, held still here).
			RenderingServer.global_shader_parameter_set(&"endless_lantern_at", home)
		await _shot("%s_sheet%d" % [kind, page])
		_clear()
		page += 1


func _beside(kind: String, home: Vector3) -> void:
	Foundry.each(kind, "lift", 0.5)
	var poses: Array = Foundry.KINDS[kind].POSES.keys()
	var show: Array = Foundry.KINDS[kind].SHOWN
	driver.fill(game, 46)
	for i in 3:
		await get_tree().process_frame
	var figures: Node = game.effects.arms.figures
	for view: float in [13.0, 34.0, 55.0, 70.0]:
		for i in show.size():
			if view < 20.0 and i > 1:
				break
			_stand(kind, show[i], home + Vector3([-4.5, 5.0, -15, 15, -6, 8, -24, 24][i], 0, [1, 1.5, -5, -4, -11, -10, 6, 7][i]), [0.0, 0.7, -0.9, 2.6, 0.4, -0.4, 1.4, -1.6][i])
		_aim(home + Vector3(0, 1.0, 0), view)
		for i in 2:
			figures.begin(home + Vector3(200, 0, 0))
			figures.place("blackmother0", Transform3D((Basis(Vector3.RIGHT, -0.5)).scaled(Vector3.ONE * 2.2), home + Vector3(0.5, 0, -2.5)))
			for k in 4:
				figures.draw_young(home + Vector3(-9 + 6 * k, 0, 6.5), 0.3 * k - 0.45, k * 3, 1.0)
			figures.place("beast0", Transform3D(Basis(Vector3.UP, 0.9).scaled(Vector3.ONE * 2.6), home + Vector3(9.5, 0, -2)))
			figures.finish()
			await get_tree().process_frame
		await _shot("%s_%02d" % [kind, int(view)])
		_clear()


func _shot(name_of: String) -> void:
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://builds/shots")
	get_viewport().get_texture().get_image().save_png("res://builds/shots/%s_%s.png" % [tag, name_of])
	print("GALLERY_SHOT ", name_of)
