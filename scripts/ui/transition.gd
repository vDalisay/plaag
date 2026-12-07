## Menu changes behind a swarm of rats (autoload "Transition"). One system for
## every change between the menus and the run: the title, the Nest, the results,
## Settings, the ESC menu.
##
## A swarm of black carved rats with shining red eyes crosses the screen and covers
## it: left to right going forward (Play, the Nest, Settings), right to left going
## back (Back, Quit, leaving Settings). Three drawings at 12 a second cover the
## screen (0.25 s); the change happens under the black; four drawings run the swarm
## off the far side while the new screen already takes input. Input is held only
## while the swarm covers, so never more than 0.5 s of it.
##
## go(path, forward) changes the scene; cover(forward, change) calls `change` under
## the black instead (Settings opens and closes so). A call while one is covering is
## ignored (returns false); a call while the swarm runs off starts a new cover.
## The loading screen splits one crossing in two: go(path, forward, true) keeps the
## black up after the change until lift() takes it off at once (the loading screen
## fades its ring up under it), and uncover(forward) runs the swarm off a screen that
## is black already (the loading screen has faded down to it over the street).
## Reduced motion: a plain quick fade to ink and back (0.12 s each way). Without a
## window (headless) the change happens at once.
##
## The swarm is the title's carved rats (menu_cuts.gd: the four gallop drawings and
## the eyes), printed once on the worker pool at the window's scale.
extends CanvasLayer

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

signal finished
signal covered

const STEP := 1.0 / 12.0
## The swarm's front, as a share of the width, by drawing while it covers.
const COVER := [0.34, 0.74, 1.16]
## Its tail, by drawing while it runs off.
const REVEAL := [0.02, 0.34, 0.68, 1.04]
const FADE := 0.12
## Rats along the front: how many, and their size (units a piece unit).
const FRONT_RATS := 48
const BACK_RATS := 34
const EYES := 72
const GALLOP := ["climb0", "climb1", "climb2", "climb3"]
## Where a gallop drawing's nose and rump lie in its 130-unit box (the piece faces +x).
const NOSE := 96.0
const RUMP := 10.0

var _busy := false               # a cover or reveal is running
var _holding := false            # input is held (covering)
var _phase := ""                 # "cover", "held", "reveal", "fade_in", "fade_out"
var _forward := true
var _drawing := 0
var _acc := 0.0
var _edge := 0.0                 # front (cover) or tail (reveal), share of the width
var _fade := 0.0
var _path := ""
var _change: Callable
var _keep := false               # the black stays after this change
var _kept := false               # it is staying, until lift()
var _lift_asked := false         # lift() came before the change was done: no keeping
var _veil: Control
var _tex := {}
var _baked_px := 0.0
var _baking := false
var _rats: Array = []            # [y share, behind (units), scale, phase, row]
var _eyes: Array = []            # [behind (units), y share, scale, phase]
var _crows: Array = []           # [point, velocity a drawing, scale, wing drawing, speed scale]
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS
	_veil = Control.new()
	_veil.name = "Swarm"
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_veil.draw.connect(_draw_swarm)
	add_child(_veil)
	_rng.seed = 1347
	_lay_swarm()
	if DisplayServer.get_name() != "headless":
		_bake.call_deferred()
		get_viewport().size_changed.connect(func() -> void:
			if absf(Woodcut.pixel_scale(_veil) - _baked_px) > _baked_px * 0.2:
				_bake())


## Crows that burst up over the swarm and fly away while it crosses (the title's
## Play hands its crows over here): each [canvas point, canvas scale]. They go with
## the next cover; reduced motion leaves them out.
func crows(birds: Array) -> void:
	_crows.clear()
	if UiKit.reduce_motion():
		return
	var r := RandomNumberGenerator.new()
	r.seed = 1349
	for b: Array in birds:
		var s: float = b[1]
		var k := s / 0.5   # a bird's speed goes with the page's scale
		_crows.append([b[0] as Vector2, Vector2(r.randf_range(-6.0, 16.0), r.randf_range(-34.0, -20.0)) * k, s, r.randi() % 4, k])


func _fly_crows() -> void:
	for c: Array in _crows:
		var k: float = c[4]
		c[0] = (c[0] as Vector2) + (c[1] as Vector2)
		c[1] = (c[1] as Vector2) + Vector2(5.0, -4.0) * k
		c[3] = (int(c[3]) + 1) % 4


func is_busy() -> bool:
	return _holding


## True while the swarm is on the screen at all.
func is_running() -> bool:
	return _busy


## Changes to the scene at `path` behind the swarm. Returns false (and does
## nothing) while the swarm is covering or the path does not exist.
func go(path: String, forward := true, keep := false) -> bool:
	if _holding:
		return false
	if not ResourceLoader.exists(path):
		push_warning("Transition: no scene at %s" % path)
		return false
	if DisplayServer.get_name() == "headless":
		get_tree().paused = false
		get_tree().change_scene_to_file(path)
		finished.emit()
		return true
	_path = path
	_change = Callable()
	_start(forward)
	_keep = keep
	return true


## Runs the swarm off a screen that is black already (the loading screen's end, over
## the street): no cover and no change, input the new screen's at once.
func uncover(forward := true) -> bool:
	if _holding:
		return false
	if DisplayServer.get_name() == "headless":
		finished.emit()
		return true
	_busy = true
	_forward = forward
	_keep = false
	_kept = false
	_lift_asked = false
	if _baked_px < Woodcut.pixel_scale(_veil) * 0.8:
		_bake()
	if UiKit.reduce_motion():
		_phase = "fade_out"
		_fade = 1.0
	else:
		_phase = "reveal"
		_drawing = 0
		_acc = 0.0
		_edge = REVEAL[0]
		_shuffle()
	_veil.queue_redraw()
	return true


## Takes off the black that go(path, forward, true) kept up, at once (or as soon as
## the change under it is done, when that is still to come).
func lift() -> void:
	if _kept:
		_kept = false
		_end()
	elif _keep:
		_lift_asked = true


## Covers the screen, calls `change` under the black, and runs off again.
func cover(forward: bool, change: Callable) -> bool:
	if _holding:
		return false
	if DisplayServer.get_name() == "headless":
		change.call()
		finished.emit()
		return true
	_path = ""
	_change = change
	_start(forward)
	return true


func _start(forward: bool) -> void:
	_busy = true
	_holding = true
	_keep = false
	_kept = false
	_lift_asked = false
	_forward = forward
	_drawing = 0
	_acc = 0.0
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	get_viewport().gui_disable_input = true
	if _baked_px < Woodcut.pixel_scale(_veil) * 0.8:
		_bake()
	if UiKit.reduce_motion():
		_phase = "fade_in"
		_fade = 0.0
	else:
		_phase = "cover"
		_edge = COVER[0]
		_shuffle()
	_veil.queue_redraw()


func _process(delta: float) -> void:
	if not _busy:
		return
	match _phase:
		"fade_in":
			_fade = minf(1.0, _fade + delta / FADE)
			_veil.queue_redraw()
			if _fade >= 1.0:
				_phase = "held"
				_swap()
		"fade_out":
			_fade = maxf(0.0, _fade - delta / FADE)
			_veil.queue_redraw()
			if _fade <= 0.0:
				_end()
		"cover", "reveal":
			_acc += delta
			if _acc < STEP:
				return
			_acc = fmod(_acc, STEP)
			_drawing += 1
			_shuffle()
			_fly_crows()
			if _phase == "cover":
				if _drawing < COVER.size():
					_edge = COVER[_drawing]
				else:
					_edge = COVER[COVER.size() - 1]
					_phase = "held"
					_swap()
			else:
				if _drawing < REVEAL.size():
					_edge = REVEAL[_drawing]
				else:
					_end()
					return
			_veil.queue_redraw()


## Under the black: the change, two frames for the new screen to lay out, then the
## swarm runs off and input is the new screen's again.
func _swap() -> void:
	_veil.queue_redraw()
	await get_tree().process_frame
	if _path != "":
		get_tree().paused = false   # a scene left paused (the ESC menu's Quit) stays frozen under the black
		get_tree().change_scene_to_file(_path)
	elif _change.is_valid():
		_change.call()
	covered.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_holding = false
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().gui_disable_input = false
	if _keep:
		_keep = false
		if _lift_asked:
			_lift_asked = false
			_end()
			return
		_kept = true
		_phase = "held"
		_veil.queue_redraw()
		return
	if UiKit.reduce_motion():
		_phase = "fade_out"
		_fade = 1.0
	else:
		_phase = "reveal"
		_drawing = 0
		_acc = 0.0
		_edge = REVEAL[0]
	_veil.queue_redraw()


func _end() -> void:
	_busy = false
	_crows.clear()
	_phase = ""
	_veil.queue_redraw()
	finished.emit()


func _input(_event: InputEvent) -> void:
	if _holding:
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------------- the swarm
## Where the rats and eyes stand in the swarm, once: shares of the height down the
## front, units behind it.
func _lay_swarm() -> void:
	_rats.clear()
	# the front: a ragged band, the leaders carved in bone, those just behind them half lit
	for i in FRONT_RATS:
		var y := (float(i) + _rng.randf_range(-0.45, 0.45)) / float(FRONT_RATS - 1)
		var behind := -60.0 + 230.0 * pow(_rng.randf(), 1.5)
		_rats.append([y, behind, _rng.randf_range(0.42, 1.0), _rng.randi() % 4, 0 if behind < 30.0 else 2])
	for i in BACK_RATS:
		_rats.append([_rng.randf_range(-0.05, 1.05), _rng.randf_range(150.0, 520.0), _rng.randf_range(0.45, 0.85), _rng.randi() % 4, 1])
	_rats.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	_eyes.clear()
	for i in EYES:
		_eyes.append([_rng.randf_range(40.0, 1500.0), _rng.randf_range(0.02, 0.98), _rng.randf_range(0.22, 0.55), _rng.randi() % 9])


## Each drawing the rats jostle a little: no two drawings alike.
func _shuffle() -> void:
	for r: Array in _rats:
		r[3] = (int(r[3]) + 1) % 4
	for e: Array in _eyes:
		e[3] = (int(e[3]) + 1) % 9


func _bake() -> void:
	if _baking or not is_inside_tree():
		return
	_baking = true
	var ps := Woodcut.pixel_scale(_veil)
	var jobs: Array = []
	for n: String in GALLOP:
		jobs.append([n, n, ps * 1.0, 0, true])
		jobs.append([n + "@1", n, ps * 1.0, 1, true])
		jobs.append([n + "@3", n, ps * 0.9, 3, true])
	for k in 4:
		jobs.append(["crow_fly%d" % k, "crow_fly%d" % k, ps * 0.7, 0, true])
	jobs.append(["eyes_open", "eyes_open", ps * 0.6, 0, true])
	jobs.append(["eyes_half", "eyes_half", ps * 0.6, 0, true])
	MenuArt.bake(self, jobs, func(out: Dictionary) -> void:
		_tex = out
		_baked_px = ps
		_baking = false
		_veil.queue_redraw())


## Page x of a point `behind` units behind the swarm's edge at share `edge`, the
## swarm running the way it runs.
func _x(edge: float, behind: float, w: float) -> float:
	var x := edge * (w + 260.0) - 130.0 - behind
	return x if _forward else w - x


func _draw_swarm() -> void:
	if not _busy:
		return
	var s := _veil.size
	if _phase == "fade_in" or _phase == "fade_out" or (_phase == "held" and UiKit.reduce_motion()):
		_veil.draw_rect(Rect2(Vector2(-4, -4), s + Vector2(8, 8)), Color(MenuArt.INK_COLOR, _fade))
		return
	var w := s.x
	var h := s.y
	var revealing := _phase == "reveal"
	# The black: behind the front while it covers, ahead of the tail while it leaves.
	var pts := PackedVector2Array()
	var steps := 31
	for i in steps + 1:
		var y := -10.0 + (h + 20.0) * float(i) / float(steps)
		var wob := 26.0 * sin(float(i) * 1.37 + float(_drawing) * 2.3) + 17.0 * sin(float(i) * 3.91 + float(_drawing) * 0.7) + 9.0 * sin(float(i) * 7.33)
		pts.append(Vector2(_x(_edge, (40.0 if not revealing else -30.0) + wob, w), y))
	var far := -40.0 if _forward != revealing else w + 40.0
	pts.append(Vector2(far, h + 10.0))
	pts.append(Vector2(far, -10.0))
	if _phase == "held":
		_veil.draw_rect(Rect2(Vector2(-4, -4), s + Vector2(8, 8)), MenuArt.INK_COLOR)
	else:
		_veil.draw_colored_polygon(pts, MenuArt.INK_COLOR)
	if _tex.is_empty():
		return
	# Eyes in the dark of the swarm.
	for e: Array in _eyes:
		var behind: float = e[0]
		if revealing:
			behind = -behind
		var x := _x(_edge, behind, w)
		if (x < -30.0 or x > w + 30.0):
			continue
		var ph: int = e[3]
		if ph == 0:
			continue
		var key := "eyes_half" if ph == 1 or ph == 8 else "eyes_open"
		var b := MenuArt.box(key)
		var sc: float = e[2]
		_veil.draw_set_transform(Vector2(x, float(e[1]) * h), 0.0, Vector2(sc, sc))
		_veil.draw_texture_rect(_tex[key], Rect2(b.position - Vector2(50, 50), b.size), false)
	# The rats: the ones at the edge carved in bone, those behind dark.
	for r: Array in _rats:
		var row: int = r[4]
		var behind: float = r[1]
		if revealing:
			behind = -behind + (NOSE - RUMP) * float(r[2])
		var x := _x(_edge, behind, w)
		if x < -140.0 or x > w + 140.0:
			continue
		var y: float = float(r[0]) * h
		var f: int = r[3]
		var key: String = GALLOP[f] + ["", "@3", "@1"][row]
		var sc: float = r[2]
		var b := MenuArt.box(GALLOP[f])
		var lift: float = [0.0, -6.0, -10.0, -3.0][f] * sc
		var tilt := deg_to_rad([0.0, -5.0, -9.0, 4.0][f] + float(int(y) % 7) - 3.0)
		_veil.draw_set_transform(Vector2(x, y + lift), tilt if _forward else -tilt, Vector2(sc if _forward else -sc, sc))
		_veil.draw_texture_rect(_tex[key], Rect2(b.position - Vector2(NOSE, 56.0), b.size), false)
	# The crows, up and away over it all.
	if _tex.has("crow_fly0"):
		var cb := MenuArt.box("crow_fly0")
		for c: Array in _crows:
			var at: Vector2 = c[0]
			if at.y < -120.0 or at.x > w + 120.0:
				continue
			var sc: float = c[2]
			_veil.draw_set_transform(at, (c[1] as Vector2).angle() + PI, Vector2(sc, sc))
			_veil.draw_texture_rect(_tex["crow_fly%d" % int(c[3])], cb, false)
	_veil.draw_set_transform(Vector2.ZERO)
