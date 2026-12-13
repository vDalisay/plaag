extends Node
## Dev: --art-film=<scene>[,<view>[,<count>]]+... prints consecutive drawings of the Black Mother
## or of the birds in the real street, side by side, and one whole page of each.
## Scenes: reap (standing), walk, page (the Black Mother), ring (her herd closing round the
## Lead Rat, from the moment it starts), march (the Dark Young of the Perk behind the Lead Rat,
## with --grant=march), graze, flush, land, hens, crows, sky,
## cats (a pair let loose on the Lead Rat: stalk, crouch, spring, struck, killed)
## and catposes (every drawing of the cat in rows, a page for each of four turns).
## `view` is how many metres of street the page is high. --art-tag=<name>.
## A fourth number holds the Abomination at that many deaths (its girth and its
## stage with them), so one film can show it small and grown: reap,13,15,900.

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
var _rows_at := Vector3.ZERO
var _yaw_page := 0
var _drawn_frame := -1
var _kills := -1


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
	Engine.time_scale = 1.0
	if _queue.is_empty():
		set_process(false)
		print("ENDLESS_SAMPLE {}")
		get_tree().quit()
		return
	var row := _queue[0].split(",")
	_queue.remove_at(0)
	_scene = row[0]
	if _scene in ["reap", "walk", "page", "ring"] and not game.forms.has("danse"):
		game.effects.arms.manifest("danse")
	_view = float(row[1]) if row.size() > 1 else 20.0
	_most = int(row[2]) if row.size() > 2 else 15
	_kills = int(row[3]) if row.size() > 3 else -1
	_shots.clear()
	_page = null
	_subject = Vector3.INF
	_t = 0.0
	_set = false
	_n += 1


## The scenes of what the Black Mother's brood does for the other Perks and
## Abominations: each waits for its moment and turns the page to it.
## shell: a caul hurled by the Plague Ship, from its launch; split: one landing;
## grave: an Open Grave from its opening; cart: a Dead Cart; midnight: the
## Ossuary Clock's dial once its hours have begun to strike.
const BROOD := ["shell", "split", "grave", "cart", "midnight"]
var _subject := Vector3.INF


func _find() -> bool:
	var arms: Node = game.effects.arms
	match _scene:
		"shell", "split":
			for f: Dictionary in arms.flights:
				if f.kind == "shell" and (float(f.t) < 0.12 if _scene == "shell" else float(f.t) > 0.9):
					_subject = (f.start as Vector3).lerp(f.end, 0.65 if _scene == "shell" else 1.0)
					return true
		"grave":
			for g: Dictionary in arms.graves.graves:
				if float(g.t) < 0.1:
					_subject = g.at
					return true
		"cart":
			for c: RefCounted in arms.sickness.carts:
				if float(c.get("tip")) < 0.0:
					_subject = c.get("at")
					return true
		"midnight":
			var titan: Node = arms.forms.get("clock")
			if titan and int(titan.hour) >= 3 and int(titan.hour) < 8:
				_subject = titan.dial_origin
				return true
	return false


func _loose() -> void:
	for action in ["move_right", "move_left", "move_up", "move_down", "surge"]:
		Input.action_release(action)


func _process(delta: float) -> void:
	var cam: Camera3D = game._camera
	cam.swarm_view = false
	cam.max_swarm_zoom = 0.0
	cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
	cam._cur_distance = cam.distance
	if _kills >= 0:
		for body: Node in game.effects.arms.forms.values():
			body.kills = _kills
			body.stage = body.STAGES.filter(func(s: int) -> bool: return s <= _kills).size()
			if not _set:
				body._girth = minf(body.GIRTH_MAX, 1.15 + 0.095 * sqrt(float(_kills)) + 0.12 * body.stage)
	if _scene == "land" and _followed:
		cam.global_position += _followed.position - game._rat.position
	if _scene in ["reap", "walk"] and game.effects.arms.forms.danse._mother.is_finite():
		# The page is turned to the Black Mother.
		cam.global_position += (_middle() - game._rat.position) * Vector3(1, 1, 1)
	if _scene in BROOD and _subject.is_finite():
		# The page is turned to what the scene waits for.
		cam.global_position += (_subject - game._rat.position) * Vector3(1, 0, 1)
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
	if _scene in ["reap", "walk", "page", "ring", "march"]:
		game.next_hand = INF
		if _scene in ["walk", "page", "march"]:
			_steer(Vector3(1, 0, 0.0))
	if _scene == "ring" and _shots.is_empty() and game.effects.arms.forms.danse.ring_time <= 0.0:
		# Nothing until the herd starts to close.
		return
	if _scene in BROOD and _shots.is_empty() and not _find() and _t < 40.0:
		return
	if _scene == "catposes":
		_cat_rows()
		return
	if _scene == "cats" and not _flock.any(func(c: Node3D) -> bool: return c.state in [5, 2, 6]) and _shots.is_empty():
		# Nothing to see until one of them has the Lead Rat in its eye.
		return
	if _scene == "flush" and _shots.size() >= 4 or _scene == "hens" and _shots.size() >= 3:
		var at := Vector3.INF
		for c in _flock:
			if c.state in [1, 2, 3] and (not at.is_finite() or c.position.distance_to(game._rat.position) < at.distance_to(game._rat.position)):
				at = c.position
		_steer((at - game._rat.position) * Vector3(1, 0, 1) if at.is_finite() else Vector3.ZERO)
	var drawing := floori(Time.get_ticks_msec() * 0.012)
	if _scene == "cats":
		# Every drawing of theirs, and the street slowed while one springs or is hit.
		drawing = floori(game.prey._clock * 12.0)
		Engine.time_scale = 0.25 if _flock.any(func(c: Node3D) -> bool: return c.state in [2, 6] or c.peck > 0.0 or c.hurt > 0.0) else 1.0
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
	if _scene == "ring":
		game.effects.arms.forms.danse.ring_left = 0.7
	if _n == 1 and (_scene in ["reap", "walk", "page", "ring", "march"] or _scene in BROOD):
		# What each drawing of the Black Mother, her young, her cauls and the cart's dead costs.
		var pools: Dictionary = game.effects.arms.figures.pools
		for key: String in pools:
			if key.begins_with("blackmother") or key.begins_with("birth") or key.begins_with("young") or key.begins_with("caul") or key in ["bundle", "rag"]:
				var mesh: Mesh = (pools[key] as MultiMesh).mesh
				var tris := 0
				for s in mesh.get_surface_count():
					tris += mesh.surface_get_array_len(s) / 3
				print("ART_TRIS %s %d" % [key, tris])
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
	elif _scene in ["cats", "catposes"]:
		for c: Node3D in prey.creatures.duplicate():
			prey._leave(c)
		prey._direct = 60.0
		# Nobody kicks: a kick takes the patch of street the cat would spring into.
		prey._kick_gap = 1e9
		var spot := _clear(game._rat.position, 7.5, 4.5)
		game._rat.position = Vector3(spot.x, game._rat.position.y, spot.z)
		_rows_at = spot
		if _scene == "cats":
			prey._flocks += 1
			for k in 2:
				var c: Node3D = prey._put("cat", spot + Vector3(-6.0 if k else 6.0, 0, -1.0 + 2.0 * k), 0.3)
				if c:
					c.gap = 0.4 + 1.6 * k
					_flock.append(c)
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
	if _scene in BROOD:
		return _subject + Vector3.UP if _subject.is_finite() else game._rat.position
	if _scene == "ring":
		return game._rat.position
	if _scene == "march":
		# The middle of the Perk's line behind the Lead Rat.
		var arms: Node = game.effects.arms
		var count: int = (3 if game.effects.amount("march_evolved") else 1) + arms.more()
		return arms.along_trail(2.6 + (count - 1) * 0.85) + Vector3.UP * 1.4
	if _scene in ["reap", "walk", "page"]:
		var at: Vector3 = game.effects.arms.forms.danse._mother
		return at + Vector3.UP * 2.1 * 1.9 * pow(game.effects.arms.forms.danse._girth, 0.7) if at.is_finite() else game._rat.position
	if _scene == "crows":
		# One of them, and whoever is near it.
		var crows: Node = _flock[0]
		for i in crows._state.size():
			if crows._slot[i] >= 0 and crows._slots[crows._slot[i]]["test"] and _one < 0:
				_one = i
		return crows._pos[_one] + Vector3.UP * 0.3 if _one >= 0 else game._rat.position
	if _scene == "cats":
		# The nearer cat and the Lead Rat it is after.
		var near: Node3D = null
		for c in _flock:
			if c.state != 0 and (near == null or c.position.distance_to(game._rat.position) < near.position.distance_to(game._rat.position)):
				near = c
		return near.position + Vector3.UP * 0.4 if near else game._rat.position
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
	var share := 0.34 if _scene == "cats" else 0.36 if _view > 15.0 else (0.9 if _scene == "reap" else 0.62 if _scene == "march" else 0.45)
	if _scene == "ring":
		share = 0.75
	if _scene in ["reap", "walk"]:
		# The whole figure, however much it has grown.
		share = clampf(3.6 * 1.9 * pow(game.effects.arms.forms.danse._girth, 0.7) / _view, 0.32, 0.95)
	var span := Vector2i.ONE * int(picture.get_height() * share)
	var corner := (Vector2i(at) - span / 2).clamp(Vector2i.ZERO, picture.get_size() - span)
	var cell := picture.get_region(Rect2i(corner, span))
	if span.x > CELL.x:
		cell.resize(CELL.x, CELL.y, Image.INTERPOLATE_LANCZOS)
	elif span.x < CELL.x:
		cell.resize(CELL.x, CELL.y, Image.INTERPOLATE_NEAREST)
	_shots.append(cell)


## Open street round `around`, `half_x` either way and `half_z` towards the page.
func _clear(around: Vector3, half_x: float, half_z: float) -> Vector3:
	for ring in 14:
		for k in 12:
			var a := TAU * k / 12.0
			var p := around + Vector3(cos(a), 0, sin(a)) * ring * 4.0
			var open := true
			for x in range(-int(half_x), int(half_x) + 1):
				for z in range(-int(half_z), int(half_z) + 1):
					open = open and not game._colony.nav.is_blocked_xy(p.x + x, p.z + z)
			for person: Node3D in get_tree().get_nodes_in_group("townsfolk"):
				open = open and (person.is_in_group("prey") or person.global_position.distance_to(p) > 12.0)
			if open:
				return p
	return around


## Every drawing of the cat in rows round the Lead Rat; a page for each turn.
func _cat_rows() -> void:
	var figures: Node = game.prey.figures
	var frame := Engine.get_physics_frames()
	var yaw: float = [PI * 0.5, 2.7, -0.8, 1.3][mini(_yaw_page, 3)]
	if frame != _drawn_frame:
		_drawn_frame = frame
		var count: int = figures.POSES["cat"]
		# A close page shows four drawings from the count given (`<view>` under 8).
		var close := _view < 8.0
		var first := mini(_most, count - 1) if close and _most < count else 0
		var across := 4 if close else 8
		for k in range(first, mini(count, first + 4) if close else count):
			var n := k - first
			var at: Vector3 = _rows_at + Vector3((n % across - (across - 1) * 0.5) * 2.6, 0, (1.0 if close else -3.4 + 2.6 * (n / across)))
			figures.draw("cat", k, at, yaw, 0.92)
		figures.finish(0.0)
	if _t < 1.6 + 0.4 * _yaw_page or _busy:
		return
	_busy = true
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://builds/shots")
	var name_of := "res://builds/shots/%s_%02d_catposes_%d_yaw%d.jpg" % [_tag, _n, int(_view), _yaw_page]
	get_viewport().get_texture().get_image().save_jpg(name_of, 0.92)
	print("ART_FILM ", name_of)
	_busy = false
	_yaw_page += 1
	if _yaw_page >= 4:
		_yaw_page = 0
		_next()


func _sheet() -> void:
	var wide := 6 if _scene == "cats" else 5
	var sheet := Image.create(CELL.x * wide, CELL.y * ceili(_shots.size() / float(wide)), false, Image.FORMAT_RGB8)
	for k in _shots.size():
		sheet.blit_rect(_shots[k], Rect2i(Vector2i.ZERO, CELL), Vector2i(k % wide, k / wide) * CELL)
	DirAccess.make_dir_recursive_absolute("res://builds/shots")
	var name_of := "res://builds/shots/%s_%02d_%s_%d" % [_tag, _n, _scene, int(_view)]
	if _kills >= 0:
		name_of += "_k%d" % _kills
	sheet.save_jpg(name_of + "_film.jpg", 0.9)
	if _page:
		_page.save_jpg(name_of + "_page.jpg", 0.92)
	print("ART_FILM ", name_of)
	_next()
