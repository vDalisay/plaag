## Between Play and the Shire or Telling, and on every street entry. Present the
## full engraving before scheduling scene IO or building the world. The rats form
## a running circle on the same clock that pumps construction frames.
## The page owns its canvas item so setup can refresh it from pump() even when
## scene setup blocks the main loop. Headless checks skip presentation entirely.
class_name LoadingScreen
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const Cuts := preload("res://scripts/ui/menus/loading_cuts.gd")

const STEP := 1.0 / 12.0
## Above the street's HUD and the dev menus (120), under the swarm (128) and the Palette (129).
const LAYER := 126
## The least time the screen is up, s.
const HOLD := 0.8
## The ring fading up from the black and down to it again, s (reduced motion: QUICK).
const FADE_IN := 0.5
const FADE_OUT := 0.35
const QUICK := 0.12
## The groove's most a second, a share of its length.
const POUR := 1.6
## The groove's share for reading the files; the rest is the setting up.
const READ_SHARE := 0.35
## How long the street took to set itself up the last time, s (a first guess before any).
static var build_guess := 5.0
## If the art has not printed by then, the black lifts anyway, s.
const ART_WAIT := 2.0
## The street is ready, but the HUD's head is still printing on its thread: the ring runs on
## until it is whole, at most this long, s (hud_health.gd printed()).
const SETTLE_MAX := 2.5

## The ring, in page units (720 to the screen's height, x = 0 at its middle): seven
## runners, cycling through the drawings of the gallop, of two kin.
const N := 7
const PHASES := [0, 2, 1, 3, 0, 3, 2]
const KINS := [0, 1, 0, 0, 1, 0, 1]
const SIZES := [1.0, 0.97, 1.02, 0.98, 1.01, 0.96, 1.0]
const RING_Y := 318.0
const GROOVE_Y := 592.0
const GROOVE_W := 420.0
const GROOVE_COLOR := Color("#3d352d")

## The screen whose street is setting itself up, for pump().
static var _building: LoadingScreen

## The street's path (from the root's meta "loading_to"), and which way the swarm runs.
var target := ""
var forward := true
var _menu := false
## How far the load is (0..1: the read, then the setting up) and what the groove shows.
var progress := 0.0
var shown := 0.0
## "reading", "building", "settling", "leaving", "gone".
var state := "reading"
var threaded := true
## For the film: ms marks since the screen came up (art, read, built, left), the longest
## frame while the files were read, the longest the ring stood still while the street set
## itself up, and how many drawings it made then.
var marks := {}
var worst_frame_ms := 0.0
var worst_hold_ms := 0.0
var built_drawings := 0
var step := 0
## The street, once it is in.
var street: Node

var _t := 0.0
var _acc := 0.0
var _packed: PackedScene
var _fade := 0.0           # 0 black, 1 the ring fully up
var _lifted := false
var _tex := {}
var _baked_px := 0.0
var _born := 0
var _scheduled := false
var _presented := false
var _layer: CanvasLayer
var _page: Control
var _ci := RID()
var _build_began := 0
var _last_draw_us := 0
var _drawn_3d := false
var _settle_began := 0
var _pumped := 0.0         # s already drawn by pump() inside the frame now ending


## Called by the street at its steps while it sets itself up: draws the ring when a
## drawing is due. Nothing when no loading screen is waiting on a street.
static func pump() -> void:
	if _building != null and is_instance_valid(_building):
		_building._pump()


func _ready() -> void:
	_born = Time.get_ticks_msec()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var root := get_tree().root
	target = str(root.get_meta(&"loading_to", ""))
	forward = bool(root.get_meta(&"loading_forward", true))
	_menu = bool(root.get_meta(&"loading_menu", false)) and not _headless()
	for m: StringName in [&"loading_to", &"loading_forward", &"loading_menu"]:
		if root.has_meta(m):
			root.remove_meta(m)
	if target == "":
		var run := root.get_node_or_null("Run")
		target = str(run.get("config").get("round_scene")) if run != null else ""
	if _headless():
		# nothing to see: the street read plainly at once, as it always was, so checks
		# that count frames after Play find it as soon as before
		threaded = false
		_lift()
		return
	_layer = CanvasLayer.new()
	_layer.layer = LAYER
	add_child(_layer)
	_page = Control.new()
	_page.name = "Page"
	_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_page)
	_ci = RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(_ci, _page.get_canvas_item())
	RenderingServer.canvas_item_set_default_texture_filter(_ci, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	_bake()
	get_viewport().size_changed.connect(func() -> void:
		if absf(_px() - _baked_px) > _baked_px * 0.2:
			_bake())
	_paint()


func _exit_tree() -> void:
	if _building == self:
		_building = null
	if _ci.is_valid():
		RenderingServer.free_rid(_ci)
		_ci = RID()


func _headless() -> bool:
	return DisplayServer.get_name() == "headless"


func _reduced() -> bool:
	return UiKit.reduce_motion()


func _size() -> Vector2:
	return _page.size if _page != null else size


func _zoom() -> float:
	return maxf(0.01, _size().y / 720.0)


func _px() -> float:
	return Woodcut.pixel_scale(_page if _page != null else self) * _zoom()


func _mark(key: String) -> void:
	if not marks.has(key):
		marks[key] = Time.get_ticks_msec() - _born


## Printed at twice the screen's pixels and drawn down with their mipmaps: the thin
## rims turn round the ring each drawing, and printed one to one they shimmer.
func _bake() -> void:
	var px := _px() * 2.0
	var jobs: Array = []
	for kin in 2:
		for pose in 4:
			var n := "loading_run%d_%d" % [kin, pose]
			jobs.append([n, n, px, 0, true])
	jobs.append(["loading_stone0", "loading_stone0", px, 0, true])
	MenuArt.bake(self, jobs, func(out: Dictionary) -> void:
		_tex = out
		_baked_px = px / 2.0
		_mark("art")
		_lift())


## The swarm's black comes off; the ring fades up under where it was.
func _lift() -> void:
	if _lifted:
		return
	_lifted = true
	var tr := get_node_or_null("/root/Transition")
	if tr != null and tr.has_method("lift"):
		tr.call("lift")


func _process(delta: float) -> void:
	if state == "gone":
		return
	if _lifted and state == "reading" and _fade >= 1.0:
		worst_frame_ms = maxf(worst_frame_ms, delta * 1000.0)
	if not _lifted and _t > ART_WAIT:
		_lift()
	if _headless() or _presented:
		_read()
	# The frame's time less what pump() already counted inside it, or the ring jumps.
	_advance(maxf(0.0, delta - _pumped))
	_pumped = 0.0
	if state == "reading" and _packed != null and (_headless() or (_lifted and _t >= HOLD * 0.5 and shown >= READ_SHARE - 0.001)):
		_build()
		return
	if state == "settling" and shown >= 1.0 and (_settled() or Time.get_ticks_msec() - _settle_began > int(SETTLE_MAX * 1000.0)):
		_mark("settled")
		state = "leaving"
	if state == "leaving" and (_fade <= 0.0 or _headless()):
		_leave()
		return
	_paint()
	if not _headless() and not _scheduled and _fade >= 1.0:
		_scheduled = true
		await RenderingServer.frame_post_draw
		_mark("presented")
		threaded = not (OS.has_feature("nothreads") or (OS.has_feature("web") and not OS.has_feature("threads")))
		if threaded and ResourceLoader.load_threaded_request(target, "PackedScene", true) != OK:
			threaded = false
		_presented = true


## Time on: the drawings at 12 a second, the fades, the groove following the load.
func _advance(delta: float) -> void:
	_t += delta
	var fade_in := QUICK if _reduced() else FADE_IN
	var fade_out := QUICK if _reduced() else FADE_OUT
	if state == "leaving":
		_fade = maxf(0.0, _fade - delta / fade_out)
	elif _lifted:
		_fade = minf(1.0, _fade + delta / fade_in)
	if state == "building":
		var made := (Time.get_ticks_msec() - _build_began) / 1000.0
		progress = lerpf(READ_SHARE, 1.0, minf(0.96, made / maxf(0.5, build_guess)))
	_acc += delta
	if _acc >= STEP:
		_acc = minf(_acc - STEP, STEP)
		step += 1
	var want := minf(progress, _t / HOLD)
	shown = move_toward(shown, want, POUR * minf(delta, STEP))
	if _headless():
		shown = progress


## Reads the loader; takes the street's files when they are in.
func _read() -> void:
	if _packed != null or state != "reading":
		return
	if not threaded:
		_packed = load(target) as PackedScene
		_got()
		return
	var p := []
	var status := ResourceLoader.load_threaded_get_status(target, p)
	if not p.is_empty():
		progress = maxf(progress, float(p[0]) * READ_SHARE)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_packed = ResourceLoader.load_threaded_get(target) as PackedScene
		_got()
	elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		threaded = false


func _got() -> void:
	_mark("read")
	progress = READ_SHARE
	if _packed == null:
		push_warning("Loading: no scene at %s; back to the title" % target)
		state = "gone"
		var tr := get_node_or_null("/root/Transition")
		if tr != null:
			tr.call("go", "res://scenes/ui/title.tscn", false)
		else:
			get_tree().change_scene_to_file("res://scenes/ui/title.tscn")


## The street in under the ring: it becomes the scene (this screen stays on the root
## beside it, no longer the scene) and sets itself up on the main thread, pumping the
## ring at its steps; when it is ready the ring goes down over it.
func _build() -> void:
	state = "building"
	_paint()
	street = _packed.instantiate()
	# The Telling and Shire can prepare their art under the seal, but cannot
	# spend a story beat, accept input or start a reveal until on screen.
	if _menu:
		street.process_mode = Node.PROCESS_MODE_DISABLED
	street.ready.connect(_built, CONNECT_ONE_SHOT)
	_build_began = Time.get_ticks_msec()
	_last_draw_us = Time.get_ticks_usec()
	_drawn_3d = get_viewport().disable_3d
	if not _headless():
		get_viewport().disable_3d = true   # the street half-built is not to be drawn under the ring
	_building = self
	var tree := get_tree()
	if tree.current_scene == self:
		tree.current_scene = null
	tree.change_scene_to_node(street)


func _built() -> void:
	_building = null
	get_viewport().disable_3d = _drawn_3d
	worst_hold_ms = maxf(worst_hold_ms, (Time.get_ticks_usec() - _last_draw_us) / 1000.0)
	build_guess = clampf((Time.get_ticks_msec() - _build_began) / 1000.0, 0.5, 30.0)
	progress = 1.0
	_mark("built")
	if _headless():
		state = "leaving"
		_leave()
		return
	state = "settling"
	_settle_began = Time.get_ticks_msec()


## Whatever the street prints on other threads to be shown at once (the HUD's head) is in.
func _settled() -> bool:
	for n: Node in get_tree().get_nodes_in_group(&"printing"):
		if n.has_method(&"printed") and not bool(n.call(&"printed")):
			return false
	return true


func _pump() -> void:
	if state != "building" or _headless():
		return
	var now := Time.get_ticks_usec()
	var gap := now - _last_draw_us
	# The construction loop can call us many times per pose. A forced
	# viewport draw before the next 12 Hz drawing only repeats that pose.
	if gap < ceili(STEP * 1000000.0):
		return
	worst_hold_ms = maxf(worst_hold_ms, gap / 1000.0)
	_last_draw_us = now
	_advance(minf(gap / 1000000.0, 0.25))
	_pumped += gap / 1000000.0
	_paint()
	built_drawings += 1
	RenderingServer.force_draw(true, gap / 1000000.0)


## Down in the black over the street: the swarm runs off it; this screen goes.
func _leave() -> void:
	if state == "gone":
		return
	state = "gone"
	_mark("left")
	var tr := get_node_or_null("/root/Transition")
	if _menu:
		if tr != null and tr.has_signal("finished"):
			tr.connect("finished", street.set_process_mode.bind(Node.PROCESS_MODE_INHERIT), CONNECT_ONE_SHOT)
		else:
			street.process_mode = Node.PROCESS_MODE_INHERIT
	if tr != null and tr.has_method("uncover"):
		tr.call("uncover", forward)
	queue_free()


# ---------------------------------------------------------------------- drawing
## Draws the page straight to its own canvas item, so it can be drawn while the street
## holds the main thread.
func _paint() -> void:
	if not _ci.is_valid():
		return
	var rs := RenderingServer
	rs.canvas_item_clear(_ci)
	var s := _size()
	var page := Rect2(Vector2(-4, -4), s + Vector2(8, 8))
	rs.canvas_item_add_rect(_ci, page, MenuArt.INK_COLOR)
	var z := _zoom()
	var mid := Vector2(s.x * 0.5, RING_Y * z)
	var reduced := _reduced()
	if not _tex.is_empty():
		var stretch := _page.get_screen_transform().get_scale()
		var aspect := Transform2D.IDENTITY.scaled(Vector2(stretch.y / maxf(stretch.x, 0.001), 1.0))
		aspect.origin = mid
		var turn := 0.0 if reduced else _t * 0.72
		for i in N:
			var k: int = PHASES[i] if reduced else (PHASES[i] + step) % 4
			var key := "loading_run%d_%d" % [KINS[i], k]
			var sc: float = z * float(SIZES[i])
			rs.canvas_item_add_set_transform(_ci, aspect * Transform2D(turn + TAU * i / N, Vector2(sc, sc), 0.0, Vector2.ZERO))
			rs.canvas_item_add_texture_rect(_ci, _box(key), (_tex[key] as Texture2D).get_rid())
		var stone := "loading_stone0"
		var pulse := 1.0 if reduced else 0.90 + 0.10 * cos(_t * 3.2)
		rs.canvas_item_add_set_transform(_ci, aspect.scaled_local(Vector2(z, z)))
		rs.canvas_item_add_texture_rect(_ci, _box(stone), (_tex[stone] as Texture2D).get_rid(), false, Color(pulse, pulse, pulse))
		rs.canvas_item_add_set_transform(_ci, Transform2D.IDENTITY)
	_groove(Vector2(s.x * 0.5, GROOVE_Y * z), z)
	if _fade < 1.0:
		rs.canvas_item_add_rect(_ci, page, Color(MenuArt.INK_COLOR, 1.0 - _fade))


func _box(piece: String) -> Rect2:
	var a: Array = Cuts.ART[piece]
	return Rect2(a[0], a[1], a[2], a[3])


## The groove: a dark bed cut in the black, wobbling, its ends tapered; the bone cut
## in it fat where the knife went in at the left, thinning on, its head running to a
## point at what has loaded.
func _groove(at: Vector2, z: float) -> void:
	var x0 := -GROOVE_W * 0.5
	var x1 := GROOVE_W * 0.5
	var bed := _strip(at, z, 40, func(u: float) -> Vector3:
		var wob := 0.8 * sin(u * 23.0 + 1.9) + 0.5 * sin(u * 61.0 + 0.4)
		var end := minf(1.0, minf(u * 30.0, (1.0 - u) * 22.0))
		return Vector3(lerpf(x0, x1, u), -3.0 * end + wob * 0.5, 3.2 * end + wob * 0.4))
	RenderingServer.canvas_item_add_polygon(_ci, bed, PackedColorArray([GROOVE_COLOR]))
	if shown <= 0.002:
		return
	var xf := lerpf(x0, x1, shown)
	var wiggle := 0.0 if _reduced() else 1.0 + sin(_t * 3.2)
	var cut := _strip(at, z, maxi(4, int(40.0 * shown)), func(u: float) -> Vector3:
		var x := lerpf(x0 - 1.0, xf, u)
		var g := (x - x0) / (x1 - x0)
		var head := pow(clampf((xf - x) / 18.0, 0.0, 1.0), 0.7)
		var w := (4.8 - 1.2 * g + 0.5 * sin(g * 37.0 + 2.1)) * head * minf(1.0, (x - x0 + 3.0) / 6.0)
		return Vector3(x, -w * 0.58 + 0.4 * sin(g * 71.0), w * 0.42 + 0.3 * sin(g * 53.0 + wiggle)))
	RenderingServer.canvas_item_add_polygon(_ci, cut, PackedColorArray([MenuArt.BONE_COLOR]))


## A strip along x from `edge(u)` = (x, top, under) for u in 0..1, its two ends single
## points and its under side always a little below its top, so it never crosses itself.
func _strip(at: Vector2, z: float, n: int, edge: Callable) -> PackedVector2Array:
	var top := PackedVector2Array()
	var under := PackedVector2Array()
	for i in n + 1:
		var e: Vector3 = edge.call(float(i) / float(n))
		if i == 0 or i == n:
			top.append(at + Vector2(e.x, (e.y + e.z) * 0.5) * z)
			continue
		var lo := maxf(e.z, e.y + 0.25)
		top.append(at + Vector2(e.x, e.y) * z)
		under.append(at + Vector2(e.x, lo) * z)
	under.reverse()
	top.append_array(under)
	return top
