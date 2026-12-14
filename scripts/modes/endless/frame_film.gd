extends Node
## Dev: --frames[=<n>] saves every drawn frame as f000000.jpg, f000001.jpg ... to PLAAG_TEST_ROOT,
## in any probe mode (the raid driver too), and quits after n frames. Under a fixed step
## (tests/run_tests.ps1 -FixedFps) the film is smooth however slowly the street renders:
## tools/steam/trailer.ps1 films the Steam trailer this way.
## --frames-slow=<from>:<to>:<scale>[,...] runs the Round's clock at that scale between those
## Round seconds (slow motion); a hit-stop inside the window still holds.
## --frames-zoom=<start>[:<end>] draws each frame with the view at that share of its height, easing
## from start to end across the n frames (a slow push-in). Only the picture changes: the view's size is
## put back once the frame is drawn, so nothing in the Round reads it.

var game: Node
var _root := ""
var _n := 0
var _most := -1
var _slow: Array = []
var _slowed := false
var _zoom_from := 1.0
var _zoom_to := 1.0


func setup(of: Node, args: PackedStringArray) -> void:
	game = of
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 1000
	_root = OS.get_environment("PLAAG_TEST_ROOT")
	for a in args:
		if a.begins_with("--frames="):
			_most = int(a.trim_prefix("--frames="))
		elif a.begins_with("--frames-slow="):
			for part in a.trim_prefix("--frames-slow=").split(",", false):
				var bits := part.split(":")
				if bits.size() == 3:
					_slow.append([float(bits[0]), float(bits[1]), clampf(float(bits[2]), 0.05, 1.0)])
		elif a.begins_with("--frames-zoom="):
			var ends := a.trim_prefix("--frames-zoom=").split(":")
			_zoom_from = clampf(float(ends[0]), 0.2, 1.0)
			_zoom_to = clampf(float(ends[1]), 0.2, 1.0) if ends.size() > 1 else _zoom_from


func _process(_delta: float) -> void:
	_pace()
	var camera := get_viewport().get_camera_3d()
	var kept := -1.0
	if camera != null and camera.projection == Camera3D.PROJECTION_ORTHOGONAL and (_zoom_from < 1.0 or _zoom_to < 1.0):
		var along := clampf(float(_n) / float(maxi(_most - 1, 1)), 0.0, 1.0) if _most > 0 else 0.0
		kept = camera.size
		camera.size = kept * lerpf(_zoom_from, _zoom_to, smoothstep(0.0, 1.0, along))
		# The view snaps to its own pixels; snap again on the closer view's finer grid.
		if camera.get("pixel_snap") == true:
			camera.set("pixel_snap", false)
		if camera.has_method("_snap_to_pixels"):
			camera.global_position = camera.call("_snap_to_pixels", camera.global_position)
	await RenderingServer.frame_post_draw
	if kept > 0.0 and is_instance_valid(camera):
		camera.size = kept
	if _most >= 0 and _n >= _most:
		return
	get_viewport().get_texture().get_image().save_jpg(_root.path_join("f%06d.jpg" % _n), 0.92)
	_n += 1
	if _most >= 0 and _n >= _most:
		print("FRAMES_DONE ", _n)
		get_tree().quit()


func _pace() -> void:
	if _slow.is_empty() or game == null or game.director == null:
		return
	var now: float = game.playground.age if game.playground else game.director.elapsed
	var scale := 1.0
	for s: Array in _slow:
		if now >= s[0] and now < s[1]:
			scale = s[2]
	if scale < 1.0:
		Engine.time_scale = minf(Engine.time_scale, scale) if Engine.time_scale < 1.0 else scale
		_slowed = true
	elif _slowed:
		Engine.time_scale = 1.0
		_slowed = false
