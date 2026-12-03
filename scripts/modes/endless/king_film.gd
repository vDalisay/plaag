extends Node
## Dev: --king-film=<bulk>,<scene>[,<yaw>[,<view>]] prints every drawing of one
## of the Glutton's scenes side by side: a move, "walk", "eat", "call", "stand",
## "sit", "feed" or "die". `view` is how many metres of street the page is high.

const CELL := Vector2i(600, 460)
var game: Node
var _scene := "walk"
var _bulk := 1.0
var _yaw := 0.0
var _view := 20.0
var _shots: Array[Image] = []
var _last := -1
var _t := 0.0
var _held := false


func setup(of: Node, args: String) -> void:
	game = of
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 100
	var row := args.split(",")
	_bulk = float(row[0])
	_scene = row[1]
	if row.size() > 2:
		_yaw = deg_to_rad(float(row[2]))
	if row.size() > 3:
		_view = float(row[3])
	if not game.effects.arms.glutton:
		game._chosen("cannibal")
	game._rat.god_mode = true
	get_parent().next_input = INF
	game.next_hand = INF
	game.quiet_until = INF


func _process(delta: float) -> void:
	var cam: Camera3D = game._camera
	cam.distance = _view * 1.207
	cam.max_swarm_zoom = 0.0
	if game.director.elapsed < 2.0:
		return
	var g: RefCounted = game.effects.arms.glutton
	var rat: CharacterBody3D = game._rat
	if game.picker.visible:
		return
	if rat.bulk != _bulk:
		rat.set_bulk(_bulk)
	_t += delta
	var king: Node3D = g.king
	if _t < 1.2:
		rat._visual.rotation.y = _yaw
		king._yaw = _yaw
		return
	if not _held:
		_held = true
		_begin(g, rat)
	var dir := Vector3(sin(_yaw), 0, cos(_yaw))
	if _scene == "walk":
		for pair in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
			if pair[1] > 0.05:
				Input.action_press(pair[0], pair[1])
			else:
				Input.action_release(pair[0])
	else:
		rat._visual.rotation.y = _yaw
		g._rest = 5.0
	if king._drawn != _last:
		_last = king._drawn
		await RenderingServer.frame_post_draw
		_take(cam)
	var most: int = {"walk": 12, "eat": 18, "call": 24, "stand": 16, "sit": 44, "feed": 12, "die": 16}.get(_scene, 18)
	if _shots.size() >= most:
		_sheet()


func _begin(g: RefCounted, rat: CharacterBody3D) -> void:
	match _scene:
		"walk", "stand", "sit", "feed":
			pass
		"eat", "call":
			for k in 14:
				game._colony.spawn_pup(rat.position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))
			if _scene == "call":
				Input.action_press("surge")
		"die":
			rat.god_mode = false
			rat.hit(1e6)
		_:
			g._leap = 4.0 + _bulk
			g._begin(_scene, Vector3(sin(_yaw), 0, cos(_yaw)))


func _take(cam: Camera3D) -> void:
	var picture := get_viewport().get_texture().get_image()
	var at: Vector2 = cam.unproject_position(game._rat.global_position + Vector3.UP * 0.3 * _bulk) * Vector2(picture.get_size()) / get_viewport().get_visible_rect().size
	var corner := Vector2i(at) - CELL / 2
	corner = corner.clamp(Vector2i.ZERO, picture.get_size() - CELL)
	_shots.append(picture.get_region(Rect2i(corner, CELL)))


func _sheet() -> void:
	set_process(false)
	var pick := _shots
	if _scene == "sit":
		pick = []
		for k in range(0, _shots.size(), 3):
			pick.append(_shots[k])
	var wide := 4
	var sheet := Image.create(CELL.x * wide, CELL.y * ceili(pick.size() / float(wide)), false, Image.FORMAT_RGB8)
	for k in pick.size():
		pick[k].convert(Image.FORMAT_RGB8)
		sheet.blit_rect(pick[k], Rect2i(Vector2i.ZERO, CELL), Vector2i(k % wide, k / wide) * CELL)
	sheet.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("king_%s_%.1f_%d.jpg" % [_scene, _bulk, roundi(rad_to_deg(_yaw))]), 0.85)
	print("ENDLESS_SAMPLE {}")
	get_tree().quit()
