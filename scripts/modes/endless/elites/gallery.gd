extends Node
## Dev only (--elite-gallery=<what,...>): "sheets" stands every drawing on an empty
## street, "beside" stands the eight among townsfolk at 13, 34, 55 and 70 m,
## "armour" the Watch in its states, "films" lets each Elite strike and die in a
## crowded street, a picture for each drawing, and the whole page at each warning
## and each blow. Pictures go to PLAAG_TEST_ROOT.
## --gallery-anointed=<Kind:Second,...> adds those kinds as Anointed: in "films" each
## strikes with its own attack and then with the second kind's before it dies.
## --gallery-poses=<start,...> stands only the drawings whose names begin so, in "sheets".

const Foundry := preload("res://scripts/modes/endless/elites/foundry.gd")
const Play := preload("res://scripts/modes/endless/elites/play.gd")
const Stage := preload("res://scripts/modes/endless/elites/stage.gd")
const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")
const YAWS := [0.0, 0.55, -0.6, 1.2, 0.3, -1.1, -0.2, 0.8]

var game: Node
var crowd: Node
var kinds: Array = Play.KINDS.keys()
var what: PackedStringArray
var view := 34.0
var films_view := 26.0
var seconds := {}                   # an Anointed kind -> the kind whose attack it borrows
var only := PackedStringArray()
var _cam: Camera3D
var _at := Vector3.ZERO
var _props: Array[Node3D] = []
var _hold := true


func start(scene: Node, of: PackedStringArray) -> void:
	game = scene
	crowd = scene.crowd
	what = of
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 1000
	scene.add_child(self)
	var named := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gallery-kinds="):
			kinds = Array(a.trim_prefix("--gallery-kinds=").split(","))
			named = true
		elif a.begins_with("--gallery-view="):
			films_view = float(a.trim_prefix("--gallery-view="))
		elif a.begins_with("--gallery-poses="):
			only = a.trim_prefix("--gallery-poses=").split(",")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gallery-anointed="):
			if not named:
				kinds = []
			for pair in a.trim_prefix("--gallery-anointed=").split(","):
				var two := pair.split(":")
				seconds[two[0]] = two[1]
				if not kinds.has(two[0]):
					kinds.append(two[0])
	_run()


func _run() -> void:
	game._rat.god_mode = true
	game._rat.bot_mode = false
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.rites._next = INF
	game._spawner.set_physics_process(false)
	await get_tree().create_timer(1.0, false).timeout
	_cam = get_viewport().get_camera_3d()
	_cam.process_mode = Node.PROCESS_MODE_DISABLED
	var began := Time.get_ticks_usec()
	var n := 0
	var tris := 0
	var most := 0
	for kind: String in kinds:
		var worst := 0
		var drawings: Array = Play.KINDS[kind].POSES.keys() + Foundry.dead(kind)
		if seconds.has(kind):
			drawings.append_array(Play.anointed(kind))
		for pose: String in drawings:
			var mesh := Foundry.now(kind, pose)
			var count := 0
			for s in mesh.get_surface_count():
				count += mesh.surface_get_array_len(s) / 3
			worst = maxi(worst, count)
			tris += count
			n += 1
		most = maxi(most, worst)
		print("GALLERY_TRIS ", kind, " most=", worst)
	print("GALLERY cut ", n, " drawings in ms ", (Time.get_ticks_usec() - began) / 1000, " mean_tris=", tris / maxi(n, 1), " vertex_mb=", snappedf(tris * 3 * 28 / 1048576.0, 0.1))
	for part in what:
		match part:
			"sheets", "beside", "armour":
				_still(true)
				if part == "sheets":
					await _sheets()
				elif part == "beside":
					await _beside()
				else:
					await _armour()
				_still(false)
			"films":
				await _films()
	print("GALLERY_DONE")
	get_tree().quit()


func _shown(pose: String) -> bool:
	if only.is_empty():
		return true
	for start: String in only:
		if pose.begins_with(start):
			return true
	return false


func _still(on: bool) -> void:
	get_tree().paused = on
	for hud in game.find_children("*", "CanvasLayer", true, false):
		if (hud as CanvasLayer).layer >= 0:
			(hud as CanvasLayer).visible = not on
	_hide_town(on)
	_hold = on


func _hide_town(on: bool) -> void:
	for chunk: Node in game.chunks.values():
		for lot: Dictionary in chunk._houses:
			lot.root.visible = not on
		chunk.scenery.visible = not on


func _process(_delta: float) -> void:
	if _cam:
		_cam.size = view
		_cam.global_position = _at + _cam.global_basis.z * 70.0


func _stand(kind: String, pose: String, at: Vector3, yaw := 0.0) -> void:
	var block := MeshInstance3D.new()
	block.mesh = Foundry.now(kind, pose)
	add_child(block)
	block.global_transform = Transform3D((Basis(Vector3.RIGHT, -Stage.LEAN) * Basis(Vector3.UP, yaw)).scaled(Vector3.ONE * float(Play.SIZE[kind])), at)
	_props.append(block)


func _clear() -> void:
	for p in _props:
		p.queue_free()
	_props.clear()


func _sheets() -> void:
	var home: Vector3 = game._rat.position + Vector3(0, 0, 26)
	for kind: String in kinds:
		Foundry.each(kind, "lift", 4.0)
		# An Anointed's drawings after its plain ones, with the glory on and flared.
		var sets := [["", (Play.KINDS[kind].POSES.keys() + Foundry.dead(kind)).filter(_shown)]]
		if seconds.has(kind):
			sets.append(["_anointed", Play.anointed(kind)])
		for set_: Array in sets:
			var names: Array = set_[1]
			for zoom: Array in [["near", 22.0, 8], ["middle", 34.0, 24], ["far", 70.0, 24]]:
				var per: int = zoom[2]
				for first in range(0, names.size(), per):
					var across := 4 if per == 8 else 6
					var gap: float = zoom[1] * 16.0 / 9.0 / across * (0.98 if per == 8 or zoom[0] == "middle" else 0.5)
					var deep := 11.5 if per == 8 else 9.0
					for i in mini(per, names.size() - first):
						_stand(kind, names[first + i], home + Vector3((i % across - (across - 1) * 0.5) * gap, 0, (i / across - (0.5 if per == 8 else 1.5)) * deep))
					_at = home + Vector3(0, 1.6, 0)
					view = zoom[1] if zoom[0] != "middle" else 34.0
					await _shot("sheet_%s%s_%s%d" % [kind, set_[0], zoom[0], first / per])
					_clear()
		Foundry.each(kind, "lift", 0.5)


func _beside() -> void:
	var home: Vector3 = game._rat.position
	var arms: Node = game.effects.arms.figures
	for set_: String in ["hold", "strike", "walk"]:
		for size: float in [13.0, 34.0, 55.0, 70.0]:
			view = size
			_at = home + Vector3(0, 1.0, 0)
			var list: Array = kinds.slice(0, 2) if size < 20.0 else kinds
			for i in list.size():
				var kind: String = list[i]
				var pose := "walk0"
				if set_ == "hold":
					# The beasts have no hold: their warning at its height.
					pose = "hold0" if Play.KINDS[kind].POSES.has("hold0") else Play.pose(kind, "warning", 0.5, false)
				elif set_ == "strike":
					pose = Play.STRIKE[kind]
				# An Anointed with its glory, flared in the warning.
				if seconds.has(kind):
					pose += "+r" if set_ == "hold" else "+a"
				var spot := Vector3(-5.5 + 11.0 * i, 0, 2.0) if size < 20.0 else Vector3((i % 4 - 1.5) * minf(size * 0.40, 15.5), 0, -6.0 + 12.0 * (i / 4) + float(i % 2) * 2.0)
				_stand(kind, pose, home + spot, YAWS[i])
			for k in 3:
				crowd.figures.begin()
				for q in 70:
					var a := q * 2.4
					var r := (2.2 if size < 20.0 else 3.4) * sqrt(q + 1.0)
					crowd.figures.draw(Figures.ROLES[q % 8], Transform3D(Basis(Vector3.UP, a * 1.7), home + Vector3(cos(a) * r * 1.5, 0, sin(a) * r + 3.5)), (q * 3) % 12, 0.0, q * 0.13)
				crowd.figures.finish()
				arms.begin(home + Vector3(200, 0, 0))
				arms.place("blackmother0", Transform3D((Basis(Vector3.RIGHT, -0.5)).scaled(Vector3.ONE * 2.2), home + Vector3(0.5, 0, -1.5)))
				arms.finish()
				await get_tree().process_frame
			await _shot("beside_%s_%02d" % [set_, int(size)])
			_clear()
	crowd.figures.begin()
	crowd.figures.finish()


func _armour() -> void:
	var home: Vector3 = game._rat.position + Vector3(0, 0, 26)
	var pools: Node = crowd.volleys.archers.figures
	for size: float in [13.0, 34.0, 70.0]:
		view = size
		_at = home + Vector3(0, 1.0, 0)
		for k in 3:
			crowd.figures.begin()
			pools.begin()
			for state in 5:
				for n in 3:
					var pose: int = [Figures.IDLE, Figures.WALK + 2, Figures.ATTACK + 1][n]
					var xf := Transform3D(Basis(Vector3.UP, [0.0, 0.8, -0.9][n]), home + Vector3((state - 2) * 4.2, 0, (n - 1) * 3.6))
					var role := "town_guard"
					if state == 3:
						role = "unplated"
					elif state == 4:
						role = "carpenter"
						crowd.figures.draw_prop("stick", xf)
					crowd.figures.draw(role, xf, pose, 0.0, 0.2)
					if state == 1 or state == 2:
						pools.place("plate%d" % (state - 1), xf)
					if state == 3:
						for s in 5:
							pools.place("shard%d" % s, Transform3D(Basis(Vector3.UP, s * 1.7), xf.origin + Vector3(cos(s * 1.26), 0, sin(s * 1.26)) * 1.0))
			for beat in 3:
				pools.place("blaze%d" % beat, Transform3D(Basis.IDENTITY, home + Vector3(-13.5, 0, -4.0 + beat * 4.0)))
				pools.place("breath%d" % beat, Transform3D(Basis.IDENTITY, home + Vector3(13.5, 0, -4.0 + beat * 4.0)))
			crowd.figures.finish()
			pools.finish()
			await get_tree().process_frame
		await _shot("armour_%02d" % int(size))
	crowd.figures.begin()
	crowd.figures.finish()
	pools.begin()
	pools.finish()


# ------------------------------------------------------------------ films
func _films() -> void:
	var home: Vector3 = game._rat.position
	var lead: Node3D = game._rat
	var colony: Colony = game._colony
	game.set_physics_process(false)
	_hide_huds()
	view = films_view
	game.effects.arms.figures.begin(home + Vector3(200, 0, 0))
	game.effects.arms.figures.finish()
	for i in 34 - colony.sim.rat_count():
		colony.sim.add_rat(false, home + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * 0.4 * sqrt(i + 1.0))
	colony.sim.relayout()
	colony._emit_counts_changed()
	var perks := ["swift", "skin", "gorge", "gnaw", "long_teeth", "magnet", "red_heels", "clear_street"]
	for kind: String in kinds:
		_people(home)
		await get_tree().create_timer(0.5, false).timeout
		lead.position = home
		var t: RefCounted = game.rites.wear(null, game.perks[perks[kinds.find(kind) % 8]], kind, crowd.free_spot(home + Vector3(minf(6.5, float(t_range(kind)) * 0.9), 0, 0.8)))
		# An Anointed, as elite_roster.gd bring() makes one.
		var blows := 1
		if seconds.has(kind):
			blows = 2
			t.anointed = true
			t.fight.second = seconds[kind]
			t.person.infection.renew(t.person.infection.gain_multiplier / 3.0, t.person.infection.gain_cap / 3.0)
			if crowd.elite_art:
				crowd.elite_art.anoint(t.fight)
		var n := 0
		var after := 0.0
		var killed := -1.0
		var total := 0.0
		var cast := 0
		var was := ""
		var warned := -99
		var struck := -99
		var acting := kind
		for frame in 900 * blows:
			await get_tree().physics_frame
			total += 1.0 / 60.0
			if frame % 10 == 0:
				_people(home)
			if t.fight.casts > cast:
				cast = t.fight.casts
				after = 0.0
			if t.fight.casts > 0:
				after += 1.0 / 60.0
			# The Lead Rat gets out of it, as a player would.
			if killed < 0.0 and t.fight.casts < blows and t.fight.phase == "warning" and t.fight.left < 0.55:
				lead.position += Vector3(-7.0, 0, 2.5) / 60.0
			# And between an Anointed's two blows it stands where it can be reached.
			if killed < 0.0 and blows > 1 and t.fight.casts == 1 and t.fight.phase == "approach" and after > 1.0:
				lead.position = lead.position.move_toward(t.at + Vector3(-float(t_range(t.fight.kind)) * 0.8, 0, 0.6), 6.0 / 60.0)
			_at = t.at.lerp(lead.position, 0.35) + Vector3(0, 1.0, 0) if killed < 0.0 else _at
			var quiet: bool = t.fight.phase == "approach"
			if killed < 0.0 and (t.fight.casts >= blows and quiet and after > 1.7 or total > 11.0 * blows):
				killed = total
				t.person.infection.gain_cap = 0.0
				t.person.infection.bite(60.0 / t.person.infection.gain_multiplier, 0.0)
			if killed > 0.0 and total > killed + 0.4 and t.state == "worn":
				t.person.infection.bite(100000.0, 0.0)
			if killed > 0.0 and total > killed + 2.4:
				break
			if frame % 5 == 0 and (t.fight.phase != "approach" or t.fight.casts > 0):
				var phase: String = t.fight.phase if t.state == "worn" else "dead"
				if phase != was:
					if phase == "warning":
						warned = n
						acting = t.fight.kind
					elif was == "warning":
						struck = n
					was = phase
				# The whole page: into each warning, and the blow and the drawing after it.
				var full := n == warned + 4 or n == struck or n == struck + 2
				await _frame(kind, n, t, full, acting)
				n += 1
		print("GALLERY_FILM ", kind, " frames=", n, " casts=", t.fight.casts, " anointed=", seconds.get(kind, ""))
		game.rites._unwear(t)
		for p: Node in crowd.people.duplicate():
			crowd.leave(p)
		for c: Node in game.prey.creatures.duplicate():
			if c.has_meta("kennel"):
				game.prey.creatures.erase(c)
				c.queue_free()


func t_range(kind: String) -> float:
	return preload("res://scripts/modes/endless/elites.gd").KINDS[kind][4]


func _hide_huds() -> void:
	for hud in game.find_children("*", "CanvasLayer", true, false):
		if (hud as CanvasLayer).layer >= 0 and hud.name != "HUD":
			(hud as CanvasLayer).visible = false


func _people(home: Vector3) -> void:
	var want := ["market", "guards", "market", "flagellants", "mob"]
	var at := 0
	while crowd.count() < 44 and at < 44:
		var band: RefCounted = crowd.new_band(want[at % 5])
		band.waiting = 1
		band.roused = at % 2 == 0
		crowd.bands.append(band)
		var a: float = at * 2.4 + crowd.count()
		crowd.recruit(band, crowd.free_spot(home + Vector3(cos(a) * 17.0, 0, sin(a) * 11.0)), Vector2.ZERO)
		at += 1


## `acting`: whose attack this is (an Anointed's second kind for its borrowed blow).
func _frame(kind: String, n: int, t: RefCounted, full: bool, acting: String) -> void:
	get_tree().paused = true
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	var phase: String = t.fight.phase if t.state == "worn" else "dead"
	var whose := "" if acting == kind else "_as_" + acting
	if full:
		picture.save_jpg(root.path_join("full_%s_%02d_%s%s.jpg" % [kind, n, phase, whose]), 0.9)
	var to := _cam.unproject_position(t.at + Vector3(0, 1.2, 0))
	to *= Vector2(picture.get_size()) / get_viewport().get_visible_rect().size
	var size := Vector2i(760, 600) * picture.get_height() / 1080
	var box := Rect2i(Vector2i(to) - size / 2, size)
	box.position = box.position.clamp(Vector2i.ZERO, picture.get_size() - size)
	# At the page's own size, so a close look loses nothing.
	picture.get_region(box).save_jpg(root.path_join("film_%s_%03d_%s%s.jpg" % [kind, n, phase, whose]), 0.86)
	get_tree().paused = false


func _shot(name_of: String) -> void:
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join(name_of + ".jpg"), 0.9)
