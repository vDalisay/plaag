extends Node
## The Shire's check and film (docs/plan/shire.md), driven through the real game:
## the real Shire scene, the real Lead Rat and Colony, the run's own Surge action,
## the real round behind the bite and the real way back. It lives on /root so it
## rides the scene changes. Run through tests/run_tests.ps1 -Check shire only.
##
##   --shire-check   with --shire-reached=<id> (and --shire-reveal, --shire-ravage,
##                   --shire-won): what is shown, covered and ravaged; a ravage plays
##                   once, is skipped by a key and is saved, before any reveal; the
##                   reveal plays once and is saved; Surge on the
##                   furthest Area's threshold gnaws it through in GNAW_TIME and
##                   starts that Area at its step; the run's way back lands on the
##                   Shire in front of it; the Nest's burrow opens the Nest, and its
##                   way back lands in front of the burrow. Prints one SHIRE line and
##                   quits with the number of failures.
##   --shire-film=<name>[,...]  stills to PLAAG_TEST_ROOT/shire/ (rendered only):
##                   scroll (the printed sheet alone, as PNG; headless too),
##                   prints (what the game prints apart: landmarks, boat, the desk's
##                   things, each drawing of what moves; PNG, headless too),
##                   desk (the camera over each thing on the desk), alive (stills a
##                   fifth of a second apart over the Town, Harbour and Pits),
##                   land (the whole scroll on its desk), start (where the Lead Rat
##                   stands), reveal (the cut, frame by frame), plate (each place's
##                   plate up), bite (the gnaw, frame by frame), back (the land after
##                   a run), ruins (every ruin and its land both ways, as PNG;
##                   headless too), ravage (the fire, a still a fifth of a second
##                   apart; first in the list, with --shire-ravage), ruined (the
##                   camera over each ruin).

const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const SHIRE := "res://scenes/modes/endless/shire.tscn"

var failures: Array[String] = []
var _shot := 0
var _out := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_out = OS.get_environment("PLAAG_TEST_ROOT").path_join("shire")
	if OS.get_environment("PLAAG_TEST_ROOT") != "":
		DirAccess.make_dir_recursive_absolute(_out)
	# A hidden run keeps the asked size (the hidden desktop would shrink it).
	var requested := OS.get_environment("PLAAG_TEST_RESOLUTION").split("x")
	if DisplayServer.get_name() != "headless" and requested.size() == 2:
		var pixels := Vector2i(int(requested[0]), int(requested[1]))
		if pixels.x > 0 and pixels.y > 0:
			get_window().min_size = pixels
			get_window().size = pixels
	var film := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shire-film="):
			film = arg.trim_prefix("--shire-film=")
	if film != "":
		await _film(film.split(","))
	else:
		await _check()
	print("SHIRE %s %d failure(s)%s" % ["PASS" if failures.is_empty() else "FAIL", failures.size(),
			"" if failures.is_empty() else ": " + "; ".join(failures)])
	get_tree().quit(failures.size())


func _expect(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)
		print("  failed: ", what)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


## Until the current scene is `path` and has run a few frames (or `limit` s).
func _await_scene(path: String, limit := 40.0) -> Node:
	var left := limit
	while left > 0.0:
		var cur := get_tree().current_scene
		if cur != null and cur.scene_file_path == path and cur.is_node_ready():
			for i in 3:
				await get_tree().process_frame
			return cur
		await get_tree().process_frame
		left -= get_process_delta_time()
	_expect(false, "never reached " + path)
	return null


func _shire() -> Node:
	return await _await_scene(SHIRE)


## The Lead Rat set down just in front of `id`'s door (in its bite reach), and the swarm given time to come.
func _stand_at(shire: Node, id: String, settle := 1.5) -> void:
	var rat: Node3D = shire.get("_rat")
	rat.global_position = Land.door(id) + Vector3(0, 0, 2.4)
	# The swarm comes too (a walk across the land, in short).
	var colony: Node = shire.get("_colony")
	var sim: Variant = colony.get("sim")
	if sim != null:
		var dice := RandomNumberGenerator.new()
		dice.seed = 5
		for rid: int in sim.rat_ids():
			sim.set_rat_position(rid, rat.global_position + Vector3(dice.randf_range(-2.2, 2.2), 0, dice.randf_range(0.6, 4.0)))
	(shire.get("_camera") as Node).call("snap")
	await _wait(settle)


# ---------------------------------------------------------------- the check
func _check() -> void:
	var shire := await _shire()
	if shire == null:
		return
	var far: String = Run.furthest_area if Run.furthest_area != "" else Areas.first_id()
	var reached: Array[String] = []
	for id: String in Areas.ids():
		if Run.is_reached(id):
			reached.append(id)
	print("  reached: ", reached, "  revealed: ", Run.shire_revealed, "  pending: ", Run.pending_reveals())
	# What shows and what lies under the page.
	var places: Dictionary = shire.get("places")
	for id: String in Land.threshold_areas():
		var shown := (places[id]["holder"] as Node3D).visible
		_expect(shown == Run.is_reached(id), "%s threshold shown=%s, reached=%s" % [id, shown, Run.is_reached(id)])
	var page: Node = shire.get("page")
	for id: String in Areas.ids():
		if Land.patch(id).has_area() and not Run.is_reached(id):
			_expect(bool(page.call("covers", id)), id + " should lie under the page")
	# What lies ravaged: every Area the road has gone on from.
	var ravaged: Array[String] = []
	for id: String in Areas.ids():
		if Run.is_ravaged(id):
			ravaged.append(id)
		if Areas.index_of(id) < Areas.index_of(far):
			_expect(Run.is_ravaged(id), id + " lies before " + far + " and should lie ravaged")
	_expect(not Run.is_ravaged(far) or (Areas.is_last(far) and int(Run.mode_progress.get("archangels_beaten", 0)) > 0),
			far + " is the furthest reached and should not lie ravaged")
	print("  ravaged: ", ravaged, "  shown: ", Run.shire_ravaged)
	# The ravage, once, before any reveal.
	var to_burn := Run.pending_ravages()
	if not to_burn.is_empty() or String(shire.get("ravaging")) != "":
		var left := 6.0
		while String(shire.get("ravaging")) == "" and left > 0.0:
			await get_tree().process_frame
			left -= get_process_delta_time()
		var first := String(shire.get("ravaging"))
		_expect(first != "" and first in Run.pending_ravages() + [first], "a ravage should be playing, pending " + str(to_burn))
		_expect(String(shire.get("revealing")) == "", "no reveal should play while a ravage does")
		await _wait(1.6)
		_expect(float(shire.get("_burn")) > 0.0, "the fire should be running a second after the turn, at %.2f" % float(shire.get("_burn")))
		var burn := InputEventKey.new()
		burn.keycode = KEY_SPACE
		burn.pressed = true
		Input.parse_input_event(burn)
		left = 6.0
		while String(shire.get("ravaging")) != "" and left > 0.0:
			await get_tree().process_frame
			left -= get_process_delta_time()
		_expect(String(shire.get("ravaging")) == "", "the ravage should end once skipped")
		for id: String in to_burn:
			_expect(id in Run.shire_ravaged, id + " should be saved as shown ravaged")
	_expect(Run.pending_ravages().is_empty(), "no ravage should be left")
	# Below a ravaged Area by the water the river bleeds: a strand of it runs red, and
	# the blood runs into it off the ruin (rendered only: headless, nothing is printed
	# and there is no river).
	var bled: Dictionary = shire.get("_bled")
	for id: String in Land.BLEEDS if DisplayServer.get_name() != "headless" else []:
		if Run.is_ravaged(id):
			var water: ShaderMaterial = shire.get("_water")
			var on: Vector4 = water.get_shader_parameter("blood")
			_expect(bled.has(id) and on.w > 0.5, "the river should bleed below " + id)
			_expect(not Land.TRICKLES.has(id) or shire.get_node_or_null("Trickle_" + id) != null, "the blood should run off " + id + " into the river")
		else:
			_expect(not bled.has(id), "the river should not bleed below " + id + " while it stands")
	# The reveal, once.
	if "--shire-reveal" in OS.get_cmdline_user_args():
		_expect(String(shire.get("revealing")) == far or Run.pending_reveals() == [far], "the reveal of " + far + " should be playing")
		_expect(bool(page.call("covers", far)), far + " should be covered until its reveal")
		var wait := 4.0
		while String(shire.get("revealing")) == "" and wait > 0.0:
			await get_tree().process_frame
			wait -= get_process_delta_time()
		await _wait(1.0)
		var skip := InputEventKey.new()
		skip.keycode = KEY_SPACE
		skip.pressed = true
		Input.parse_input_event(skip)
		var left := 6.0
		while String(shire.get("revealing")) != "" and left > 0.0:
			await get_tree().process_frame
			left -= get_process_delta_time()
		_expect(String(shire.get("revealing")) == "", "the reveal should end once skipped")
		_expect(far in Run.shire_revealed, far + " should be saved as revealed")
		_expect(not bool(page.call("covers", far)), far + " should be uncovered after its reveal")
	_expect(Run.pending_reveals().is_empty(), "no reveal should be left")
	for id: String in Areas.ids():
		if Land.patch(id).has_area() and Run.is_reached(id):
			_expect(not bool(page.call("covers", id)), id + " is reached and should not be covered")
	# Out of reach of every door, Surge gnaws nothing.
	await _stand_at(shire, "starstone", 0.5)
	(shire.get("_rat") as Node3D).global_position = Vector3(Land.START.x, 0, Land.START.y)
	Input.action_press("surge")
	await _wait(0.6)
	_expect(String(shire.get("gnawing")) == "", "Surge in the open should gnaw nothing")
	Input.action_release("surge")
	# Standing on a landmark's picture: it is the place stood on, and it grows; off
	# it, it shrinks back.
	var town_pivot: Node3D = places["town"]["pivot"]
	_expect(String(shire.get("over")) == "" and is_equal_approx(town_pivot.scale.x, 1.0), "in the open no landmark should be stood on or grown")
	var on := Land.foot("town").get_center()
	(shire.get("_rat") as Node3D).global_position = Vector3(on.x, 0, on.y)
	await _wait(0.6)
	var at_on: Vector3 = (shire.get("_rat") as Node3D).global_position
	_expect(Land.zone("town").has_point(Vector2(at_on.x, at_on.z)), "the Lead Rat should stand on the Town's picture, was at %s" % at_on)
	_expect(String(shire.get("over")) == "town", "on the Town's picture the Town should be stood on, was '%s'" % shire.get("over"))
	_expect(town_pivot.scale.x > 1.08, "the Town should grow under the Lead Rat, its size %.3f" % town_pivot.scale.x)
	(shire.get("_rat") as Node3D).global_position = Vector3(Land.START.x, 0, Land.START.y)
	await _wait(0.6)
	_expect(is_equal_approx(town_pivot.scale.x, 1.0), "off it the Town should shrink back, its size %.3f" % town_pivot.scale.x)
	# The bite: Surge held on the furthest Area's threshold.
	await _stand_at(shire, far)
	var stood := String(shire.get("over"))
	_expect(stood == far, "before %s's door the Lead Rat should stand on %s, stood on '%s'" % [far, far, stood])
	Input.action_press("surge")
	var took := 0.0
	while String(shire.get("broke")) == "" and took < 5.0:
		await get_tree().process_frame
		took += get_process_delta_time()
	Input.action_release("surge")
	print("  gnawed %s through in %.2f s" % [far, took])
	_expect(String(shire.get("broke")) == far, far + " should be gnawed through")
	_expect(took >= 1.3 and took <= 2.4, "the gnaw took %.2f s, wants about 1.5" % took)
	var round := await _await_scene(Run.config.round_scene, 90.0)
	_expect(Run.shire_at == far, "shire_at should be " + far)
	if round != null:
		_expect(String(round.get("area_id")) == far, "the run should start in %s, started in %s" % [far, round.get("area_id")])
		_expect(int(round.get("area_step")) == Areas.step_of(far), "the run should start at %s's step %d, was %d" % [far, Areas.step_of(far), int(round.get("area_step"))])
		_expect(Run.started_in == far, "Run.started_in should be " + far)
		print("  run started in %s at step %d" % [round.get("area_id"), int(round.get("area_step"))])
	# The way back from a run (results_panel's Continue).
	await _wait(1.0)
	Run.open_shire()
	shire = await _shire()
	if shire == null:
		return
	var at: Vector3 = (shire.get("_rat") as Node3D).global_position
	_expect(Vector2(at.x, at.z).distance_to(Vector2(Land.stand(far).x, Land.stand(far).z)) < 1.0, "back on the Shire in front of %s, was at %s" % [far, at])
	_expect(Run.pending_reveals().is_empty() and String(shire.get("revealing")) == "", "the reveal should not play twice")
	_expect(Run.pending_ravages().is_empty() and String(shire.get("ravaging")) == "", "the ravage should not play twice")
	# The Nest's burrow.
	await _stand_at(shire, "nest")
	Input.action_press("surge")
	var nest := await _await_scene(Run.config.nest_scene, 8.0)
	Input.action_release("surge")
	_expect(nest != null, "the burrow should open the Nest")
	if nest != null:
		await _wait(0.6)
		nest.call("_back")
		shire = await _shire()
		if shire != null:
			var n: Vector3 = (shire.get("_rat") as Node3D).global_position
			_expect(Vector2(n.x, n.z).distance_to(Vector2(Land.stand("nest").x, Land.stand("nest").z)) < 1.0, "back from the Nest in front of the burrow, was at %s" % n)
	# The First Night's tree: bitten through, the night begins again.
	shire = await _shire()
	if shire == null:
		return
	await _stand_at(shire, "night")
	_expect(String(shire.get("over")) == "night", "before the tree the Lead Rat should stand on it, stood on '%s'" % shire.get("over"))
	Input.action_press("surge")
	var night := await _await_scene(Run.config.round_scene, 90.0)
	Input.action_release("surge")
	_expect(Run.shire_at == "night", "shire_at should be night, was " + Run.shire_at)
	_expect(night != null and night.get("first_night") != null, "the tree should start the First Night")
	if night != null and night.get("first_night") != null:
		print("  the tree began the First Night at lesson %d" % int((night.get("first_night") as Node).get("lesson")))
		# Skip the night (the pause menu's): marked done, back on the Shire before the tree.
		await _wait(1.0)
		(night.get("first_night") as Node).call("skip")
		shire = await _shire()
		_expect(Run.first_night_done, "skipping should mark the night done")
		if shire != null:
			var t: Vector3 = (shire.get("_rat") as Node3D).global_position
			_expect(Vector2(t.x, t.z).distance_to(Vector2(Land.stand("night").x, Land.stand("night").z)) < 1.0, "back from the night in front of its tree, was at %s" % t)


# ---------------------------------------------------------------- the film
func _film(names: PackedStringArray) -> void:
	var shire := await _shire()
	if shire == null:
		return
	# The ravage is filmed from its first drawing; the rest wait for it to burn out.
	if not "ravage" in names:
		await _wait(1.2)
		var burning := 12.0
		while String(shire.get("ravaging")) != "" and burning > 0.0:
			await get_tree().process_frame
			burning -= get_process_delta_time()
	var cam: Camera3D = shire.get("_camera")
	for name: String in names:
		match name:
			"scroll":
				# The printed sheet alone, as the SVG rasterizes it (headless works too):
				# scroll.png whole at 10 px a metre, scroll_close.png at 40.
				var whole: String = preload("res://scripts/modes/endless/shire/shire_scroll.gd").new().svg()
				for pair: Array in [["scroll", 1.0], ["scroll_close", 4.0]]:
					var img := Image.new()
					img.load_svg_from_string(whole, pair[1])
					img.save_png(_out.path_join("%s.png" % pair[0]))
				print("  still: scroll")
			"prints":
				# What the game prints apart, at 40 px a metre: print_<name>.png and
				# anim_<name>_<k>.png; the game's sheet at 10 (sheet_apart.png).
				var scroll: Object = preload("res://scripts/modes/endless/shire/shire_scroll.gd").new()
				var sheet: String = scroll.call("svg", true)
				var px: float = scroll.get_script().get_script_constant_map()["PRINT_PX"]
				var img := Image.new()
				img.load_svg_from_string(sheet, 1.0)
				img.save_png(_out.path_join("sheet_apart.png"))
				for what: String in scroll.get("prints"):
					img.load_svg_from_string(scroll.get("prints")[what]["svg"], 40.0 / px)
					img.save_png(_out.path_join("print_%s.png" % what))
				for what: String in scroll.get("anims"):
					var frames: Array = scroll.get("anims")[what]["frames"]
					for k in frames.size():
						img.load_svg_from_string(frames[k], 80.0 / px)
						img.save_png(_out.path_join("anim_%s_%d.png" % [what, k]))
				print("  still: prints")
			"ruins":
				# Every Area laid waste, printed (headless too): the whole sheet at 10 px a
				# metre (scroll_ruined.png), and at 40 each ruin (ruin_<id>.png) and each
				# Area's land both ways as its ravage prints it (land_<id>.png, waste_<id>.png).
				var all: Array[String] = ["town", "harbour", "pits", "countryside"]
				var burnt: Object = preload("res://scripts/modes/endless/shire/shire_scroll.gd").new()
				burnt.set("ravaged", all)
				var whole: String = burnt.call("svg")
				var img := Image.new()
				img.load_svg_from_string(whole, 1.0)
				img.save_png(_out.path_join("scroll_ruined.png"))
				var both: Object = preload("res://scripts/modes/endless/shire/shire_scroll.gd").new()
				both.set("ravaging", all)
				both.call("svg", true)
				var px: float = both.get_script().get_script_constant_map()["PRINT_PX"]
				for what: String in both.get("prints"):
					var tag := ""
					if what.ends_with("@ruin"):
						tag = "ruin_" + what.get_slice("@", 0)
					elif what.ends_with("@land"):
						tag = "land_" + what.get_slice("@", 0)
					elif what.ends_with("@waste"):
						tag = "waste_" + what.get_slice("@", 0)
					if tag != "":
						img.load_svg_from_string(both.get("prints")[what]["svg"], 40.0 / px)
						img.save_png(_out.path_join(tag + ".png"))
				print("  still: ruins")
			"desk":
				# The things on the desk, the camera held over each (the Lead Rat off every
				# landmark, so no plate stands over them).
				(shire.get("_rat") as Node3D).global_position = Vector3(Land.START.x, 0, Land.START.y)
				var props: Dictionary = preload("res://scripts/modes/endless/shire/shire_scroll.gd").PROPS
				for what: String in props:
					var at: Vector2 = props[what]
					cam.set("hold_at", Vector3(at.x, 0, at.y - 1.5))
					cam.set("hold", 1.0)
					await _wait(1.2)
					await _still("desk_" + what)
				cam.set("hold", 0.0)
				await _wait(0.6)
			"alive":
				# What moves, a still every fifth of a second over the Town and the Harbour.
				for id: String in ["town", "harbour", "pits"]:
					var b := Land.base(id)
					cam.set("hold_at", Vector3(b.x, 0, b.y - 5.0))
					cam.set("hold", 1.0)
					await _wait(1.2)
					for k in 5:
						await _still("alive_%s_%d" % [id, k])
						await _wait(0.2)
				cam.set("hold", 0.0)
				await _wait(0.6)
			"land":
				cam.set("least_view", 84.0)
				cam.set("hold_at", Vector3(0, 0, 0))
				cam.set("hold", 1.0)
				await _wait(3.5)
				await _still("land")
				cam.set("least_view", float(shire.get_script().get_script_constant_map()["VIEW"]))
				cam.set("hold", 0.0)
				cam.call("snap")
				await _wait(0.5)
			"start":
				await _still("start")
			"ravage":
				var left := 6.0
				while String(shire.get("ravaging")) == "" and left > 0.0:
					await get_tree().process_frame
					left -= get_process_delta_time()
				var k := 0
				while String(shire.get("ravaging")) != "" and k < 30:
					await _still("ravage_%02d" % k)
					await _wait(0.2)
					k += 1
				await _wait(0.6)
				await _still("ravaged")
			"ruined":
				# The camera over each ruin in turn.
				(shire.get("_rat") as Node3D).global_position = Vector3(Land.START.x, 0, Land.START.y)
				for id: String in Areas.ids():
					if not Run.is_ravaged(id) or not Run.is_reached(id):
						continue
					var b := Land.base(id)
					cam.set("hold_at", Vector3(b.x, 0, b.y - 4.0))
					cam.set("hold", 1.0)
					await _wait(1.4)
					await _still("ruined_" + id)
				cam.set("hold", 0.0)
				await _wait(0.6)
			"reveal":
				var left := 3.0
				while String(shire.get("revealing")) == "" and left > 0.0:
					await get_tree().process_frame
					left -= get_process_delta_time()
				for k in 14:
					await _still("reveal_%02d" % k)
					await _wait(0.2)
				while String(shire.get("revealing")) != "":
					await get_tree().process_frame
				await _wait(0.6)
				await _still("revealed")
			"plate":
				for id: String in Land.open_places(Run):
					await _stand_at(shire, id, 4.5)
					await _still("plate_" + id)
			"bite":
				var id: String = Run.furthest_area if Run.furthest_area != "" else Areas.first_id()
				await _stand_at(shire, id, 2.0)
				Input.action_press("surge")
				for k in 8:
					await _wait(0.19)
					await _still("bite_%s_%02d" % [id, k])
				Input.action_release("surge")
				return
			"blood":
				# The river close below the Harbour: where the blood runs in off the ruin, below
				# the bridge, and on down (on a save where it stands, the water alone).
				var bled: Dictionary = shire.get("_bled")
				print("  blood: ", bled)
				for z: float in [-13.0, -2.0, 12.0]:
					var near := Vector2.ZERO
					for p: Vector2 in Land.RIVER:
						if absf(p.y - z) < absf(near.y - z) or near == Vector2.ZERO:
							near = p
					cam.set("least_view", 14.0)
					cam.set("hold_at", Vector3(near.x, 0, z))
					cam.set("hold", 1.0)
					cam.call("snap")
					await _wait(2.6)
					for k in 4:
						await _still("blood_%d_%d" % [int(z), k])
						await _wait(0.25)
				cam.set("least_view", 28.0)
				cam.set("hold", 0.0)
			"conga":
				# The line behind the Lead Rat on a winding walk: east, north, west, south.
				var rat: Node3D = shire.get("_rat")
				rat.global_position = Vector3(Land.START.x, 0, Land.START.y)
				cam.set("hold", 0.0)
				cam.call("snap")
				await _wait(1.0)
				var k := 0
				for leg: Array in [["move_right", 1.6], ["move_up", 1.2], ["move_left", 1.8], ["move_down", 0.8], ["", 1.2]]:
					if leg[0] != "":
						Input.action_press(leg[0])
					var left: float = leg[1]
					while left > 0.0:
						await _wait(0.3)
						left -= 0.3
						await _still("conga_%02d" % k)
						k += 1
					if leg[0] != "":
						Input.action_release(leg[0])
			"back":
				var id2: String = Run.shire_at
				await _still("back_" + (id2 if id2 != "" else "start"))


func _still(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var size := DisplayServer.window_get_size()
	var path := _out.path_join("%02d_%s_%dx%d.jpg" % [_shot, name, size.x, size.y])
	_shot += 1
	img.save_jpg(path, 0.9)
	print("  still ", path)
