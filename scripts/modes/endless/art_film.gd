extends Node
## Dev: --art-film=<scene>[,<view>[,<count>]]+... prints consecutive drawings of Death
## or of the birds in the real street, side by side, and one whole page of each.
## Scenes: reap (standing), walk, page (Death), graze, flush, land, hens, crows, sky.
## `view` is how many metres of street the page is high. --art-tag=<name>.

const CELL := Vector2i(384, 384)
var game: Node
var _queue := PackedStringArray()
var _scene := ""
var _view := 20.0
var _most := 15
var _shots: Array[Image] = []
var _last := -1
var _t := 0.0
var _tag := "a"
var _set := false
var _flock: Array = []
var _busy := false
var _page: Image
var _wide := 3.0
var _n := 0
var _one := -1
var _followed: Node3D


func setup(of: Node, args: String) -> void:
	game = of
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 100
	_queue = args.split("+", false)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--art-tag="):
			_tag = a.trim_prefix("--art-tag=")
	game._rat.god_mode = true
	get_parent().set_process(false)
	game.next_hand = INF
	game.quiet_until = INF
	_next()


func _next() -> void:
	_loose()
	if _queue.is_empty():
		set_process(false)
		print("ENDLESS_SAMPLE {}")
		get_tree().quit()
		return
	var row := _queue[0].split(",")
	_queue.remove_at(0)
	_scene = row[0]
	_view = float(row[1]) if row.size() > 1 else 20.0
	_most = int(row[2]) if row.size() > 2 else 15
	_shots.clear()
	_page = null
	_t = 0.0
	_set = false
	_n += 1


func _loose() -> void:
	for action in ["move_right", "move_left", "move_up", "move_down", "surge"]:
		Input.action_release(action)


func _process(delta: float) -> void:
	var cam: Camera3D = game._camera
	cam.swarm_view = false
	cam.max_swarm_zoom = 0.0
	cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
	cam._cur_distance = cam.distance
	if _scene == "land" and _followed:
		cam.global_position += _followed.position - game._rat.position
	if _scene in ["reap", "walk"] and game.effects.arms.titan._death.is_finite():
		# The page is turned to Death.
		cam.global_position += (_middle() - game._rat.position) * Vector3(1, 1, 1)
	if game.director.elapsed < 2.0 or game.picker.visible or game.awakening.playing() or _busy:
		return
	if game.director.has_ended():
		return
	_t += delta
	if _t < 0.9:
		return
	if not _set:
		_set = true
		_begin()
	if _scene in ["reap", "walk", "page"]:
		game.next_hand = INF
		if _scene != "reap":
			_steer(Vector3(1, 0, 0.0))
	if _scene == "flush" and _shots.size() >= 4 or _scene == "hens" and _shots.size() >= 3:
		var at := Vector3.INF
		for c in _flock:
			if c.state in [1, 2, 3] and (not at.is_finite() or c.position.distance_to(game._rat.position) < at.distance_to(game._rat.position)):
				at = c.position
		_steer((at - game._rat.position) * Vector3(1, 0, 1) if at.is_finite() else Vector3.ZERO)
	var drawing := floori(Time.get_ticks_msec() * 0.012)
	if drawing == _last or _t < 1.4 + (1.6 if _scene in ["walk", "page"] else 0.0):
		return
	if _scene == "land" and _t < 9.0 and not _landing():
		return
	_last = drawing
	_busy = true
	await RenderingServer.frame_post_draw
	_take(cam)
	_busy = false
	if _shots.size() >= _most:
		_sheet()


func _steer(to: Vector3) -> void:
	var dir := to.normalized()
	for pair in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
		if pair[1] > 0.05:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _begin() -> void:
	_flock.clear()
	_one = -1
	_followed = null
	var prey: Node = game.prey
	if _scene in ["graze", "flush", "land", "sky", "hens"]:
		prey._flocks += 1
		var kind := "hen" if _scene == "hens" else "pigeon"
		# A clear patch of street, out of reach of the rats.
		var spot: Vector3 = game._rat.position + Vector3(0, 0, -4.6)
		for k in 24:
			var a := -PI * 0.5 + 0.5 * (k / 2 + 1) * (1.0 if k % 2 else -1.0)
			var p: Vector3 = game._rat.position + Vector3(cos(a), 0, sin(a)) * 5.2
			var clear := true
			for n in 8:
				var q := p + Vector3(cos(n * 0.785), 0, sin(n * 0.785)) * 2.0
				clear = clear and not game._colony.nav.is_blocked_xy(q.x, q.z)
			if clear:
				spot = p
				break
		for c: Node3D in prey.creatures.duplicate():
			prey._leave(c)
		prey._direct = 60.0
		for k in 3 if _scene == "hens" else 7:
			var c: Node3D = prey._put(kind, spot, 3.2 if _scene == "land" else 1.4)
			if c:
				_flock.append(c)
		if _scene in ["land", "sky"]:
			# Up, as if from the street just now, and free to come down again.
			for c in _flock:
				c.state = prey.FLY
				c.remove_from_group("townsfolk")
				var out := Vector3(1, 0, -0.35).rotated(Vector3.UP, prey.dice.randf_range(-0.4, 0.4))
				c.velocity = out * prey.dice.randf_range(4.0, 6.5) + Vector3.UP * prey.dice.randf_range(4.5, 7.0)
				c.wait = prey.dice.randf_range(1.5, 2.3)
				if _scene == "land":
					# Coming down already, in the middle of the page.
					c.set_meta("down", true)
					c.position += Vector3(-3.0, 0, 0)
					c.position.y = prey.dice.randf_range(3.2, 5.5)
					c.velocity = out * 3.2 + Vector3.DOWN
					c.wait = 0.0
					c.aloft = 2.0
					c.turn = 0.8 if c.order % 2 else -0.8
	elif _scene == "crows":
		for chunk: Node in game.chunks.values():
			if (chunk.origin - game._rat.position).length() < 60.0:
				game._gather_crows(chunk)
		var best: Node
		for chunk: Node in game.chunks.values():
			if best == null or chunk.origin.distance_to(game._rat.position) < best.origin.distance_to(game._rat.position):
				best = chunk
		for child in best.get_children():
			if child.has_method("test_near"):
				child.test_near(game._rat.position + Vector3(0, 0, -3.0), 5)
				_flock = [child]


func _middle() -> Vector3:
	if _scene in ["reap", "walk", "page"]:
		var at: Vector3 = game.effects.arms.titan._death
		return at + Vector3.UP * 2.1 * 1.9 * pow(game.effects.arms.titan._girth, 0.7) if at.is_finite() else game._rat.position
	if _scene == "crows":
		# One of them, and whoever is near it.
		var crows: Node = _flock[0]
		for i in crows._state.size():
			if crows._slot[i] >= 0 and crows._slots[crows._slot[i]]["test"] and _one < 0:
				_one = i
		return crows._pos[_one] + Vector3.UP * 0.3 if _one >= 0 else game._rat.position
	if _scene in ["flush", "land"]:
		# The first in the air (the first down), for as long as it is there.
		if _followed == null or _followed.state == 0:
			_followed = null
			for c in _flock:
				if c.state == 4 and (_scene == "flush" or _followed == null or c.position.y < _followed.position.y):
					_followed = c
		if _followed:
			return _followed.position
	var sum := Vector3.ZERO
	var n := 0
	for c in _flock:
		if c.state != 0:
			sum += c.position
			n += 1
	return sum / n if n else Vector3.INF


func _landing() -> bool:
	for c in _flock:
		if c.state != 0 and c.velocity.y < 0.0 and c.position.y < 4.6:
			return true
	return false


func _take(cam: Camera3D) -> void:
	var picture := get_viewport().get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	if _scene == "crows" and _shots.size() == 4:
		_flock[0].scatter_test(game._rat.position + Vector3(0, 0, -1))
	var middle := _middle()
	if _shots.size() == _most / 2 and _page == null:
		_page = picture.duplicate()
	if not middle.is_finite():
		middle = game._rat.position
	var at: Vector2 = cam.unproject_position(middle) * Vector2(picture.get_size()) / get_viewport().get_visible_rect().size
	# A cell shows a set share of the page, whatever the resolution.
	var span := Vector2i.ONE * int(picture.get_height() * (0.36 if _view > 15.0 else (0.9 if _scene == "reap" else 0.45)))
	var corner := (Vector2i(at) - span / 2).clamp(Vector2i.ZERO, picture.get_size() - span)
	var cell := picture.get_region(Rect2i(corner, span))
	if span.x > CELL.x:
		cell.resize(CELL.x, CELL.y, Image.INTERPOLATE_LANCZOS)
	elif span.x < CELL.x:
		cell.resize(CELL.x, CELL.y, Image.INTERPOLATE_NEAREST)
	_shots.append(cell)


func _sheet() -> void:
	var wide := 5
	var sheet := Image.create(CELL.x * wide, CELL.y * ceili(_shots.size() / float(wide)), false, Image.FORMAT_RGB8)
	for k in _shots.size():
		sheet.blit_rect(_shots[k], Rect2i(Vector2i.ZERO, CELL), Vector2i(k % wide, k / wide) * CELL)
	DirAccess.make_dir_recursive_absolute("res://builds/shots")
	var name_of := "res://builds/shots/%s_%02d_%s_%d" % [_tag, _n, _scene, int(_view)]
	sheet.save_jpg(name_of + "_film.jpg", 0.9)
	if _page:
		_page.save_jpg(name_of + "_page.jpg", 0.92)
	print("ART_FILM ", name_of)
	_next()
