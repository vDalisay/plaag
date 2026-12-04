## The telling (scenes/ui/story.tscn): five woodcut plates before the first run,
## one short line under each. The star falls; its stone is set in a crown; the
## King hangs; the crows feed and the crown falls; a rat eats the stone. The
## daughter is never shown. The plates are cut by docs/work/modes/endless/story/src/story.py
## (story_cuts.gd) and printed here on the worker pool at the window's scale; the
## positions below mirror that file's REST and PHASES5.
##
## Each plate fades in from the black page, its line a moment after, stands, and
## fades out. The drawings move at 12 a second, poses not tweens: the star's three
## blazes, the forge's sparks, the King's sway and the crows' caws, the pecking
## and the crown's fall with the stone flying out of it, the rat's look, bite and
## gulp. Reduced motion holds the plates at rest (the rat's three poses still
## change, held) and the fades are short.
##
## Input: a press (accept, a click, a key, a pad button) goes on to the next plate;
## holding it 0.7 s skips the rest, a small red claw cut growing at the foot while
## it is held; cancel (ESC) skips the rest at once. Presses in a plate's first
## moments are ignored so one press does not skip two.
##
## Where it goes after: the root's meta "story_after" ("round", the default, or
## "title"); the title sets it. Settings.story_seen is set when it starts.
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
## Loaded here so the worker threads find it cached.
const StoryCuts := preload("res://scripts/ui/menus/story_cuts.gd")
const TITLE := "res://scenes/ui/title.tscn"
const AFTER := &"story_after"

const LINES := ["A star fell.", "Its stone was set in a crown.", "The king hanged himself.", "The crows fed. The crown fell.", "A rat ate the stone."]
const LINE_Y := 676.0
const LINE_SIZE := 24
const STEP := 1.0 / 12.0
const FADE_IN := 1.4
const FADE_OUT := 0.9
const LINE_WAIT := 0.6
const LINE_FADE := 1.0
## Seconds each plate stands at full after it has faded in.
const STAND := [4.2, 4.4, 4.6, 5.4, 5.6]
const QUIET := 0.35
const SKIP_HOLD := 0.7

# ---------------------------------------------------------------- the layout (story.py)
const STAR_FROM := Vector2(300, 92)
const STAR_TO := Vector2(180, 162)
const STONE2 := Vector2(26, 300)
const ROPE3 := Vector2(128, 126)
const KING3 := 1.45
const PERCH3 := [[-14.0, 100.0, 1.05, false], [262.0, 100.0, 0.92, true]]
const SWAY := [0.0, 0.5, 0.9, 1.1, 0.9, 0.5, 0.0, -0.5, -0.9, -1.1, -0.9, -0.5]
const ROPE4 := Vector2(40, 14)
const KING4 := 2.05
## The peckers on the King: [point of his piece, scale, flipped].
const PECKERS4 := [[Vector2(-6, 70), 1.0, false], [Vector2(17, 107), 0.9, true], [Vector2(-27, 196), 0.85, false]]
## The crows round him: [x, y, scale, first wing drawing].
const FLYERS4 := [[-300.0, 150.0, 0.78, 0], [250.0, 70.0, 0.66, 1], [330.0, 300.0, 0.72, 2], [-380.0, 380.0, 0.6, 3], [210.0, 480.0, 0.58, 1], [-140.0, 40.0, 0.5, 2]]
const CROWN4_HEAD := Vector2(-9, 70)      # where it sits on his head, a point of his piece
const CROWN4_REST := Vector2(-166, 465)   # in the air, held (reduced motion)
const CROWN4_TO := Vector2(-236, 578)
const CROWN4_FALL := [2.0, 1.1]           # starts, lasts (seconds into the plate)
const STONE4_REST := Vector2(-112, 398)
const RAT5 := Vector2(-170, 566)
const RAT5_S := 1.5
const LEAD_NECK := Vector2(62, 26)
const LEAD_FEET := Vector2(52, 120)
const HEAD_PIVOT := Vector2(10, 62)
const HEAD_S := 0.82
const STONE5 := Vector2(-34, 546)
## The rat's poses: [from second, head, turn in degrees].
const RAT_POSES := [[0.0, "p5_head_shut", 14.0], [2.6, "p5_head_bite", 4.0], [3.6, "p5_head_gulp", -6.0]]

var plate := -1
var reduced := false
var step := 0
var done := false

var page: Node2D
var mark: Node2D           # the hold's claw, over the plate and its fades
var half := 640.0
var _tex := {}             # plate index -> {key: texture}
var _baking := {}          # plate index -> true while it prints
var _px := 0.0
var _acc := 0.0
var _age := 0.0            # seconds since the plate began to fade in
var _phase := ""           # "wait", "in", "stand", "out"
var _alpha := 0.0
var _line_alpha := 0.0
var _out_time := FADE_OUT
var _held := -1.0          # seconds a press has been held, -1 none
var _relayout := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	reduced = UiKit.reduce_motion()
	page = Node2D.new()
	page.name = "Plate"
	page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	page.draw.connect(_draw_plate)
	add_child(page)
	mark = Node2D.new()
	mark.name = "Hold"
	mark.draw.connect(_draw_hold)
	add_child(mark)
	# a frame for the page to take the window's size before anything prints
	await get_tree().process_frame
	_lay_out()
	resized.connect(func() -> void: _relayout = 0.25)
	if Settings.get("story_seen") != null and not bool(Settings.get("story_seen")):
		Settings.set_value("story_seen", true)
	_go_to(0)


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	page.scale = Vector2(k, k)
	page.position = Vector2(size.x * 0.5, 0.0)
	mark.scale = page.scale
	mark.position = page.position
	half = (size.x / k) * 0.5 if k > 0.0 else 640.0
	var ps := Woodcut.pixel_scale(page) if page.is_inside_tree() else k
	if _px > 0.0 and absf(ps - _px) > _px * 0.2:
		_tex.clear()
		_baking.clear()
		if plate >= 0 and plate < LINES.size():
			_bake(plate)
	_px = ps
	page.queue_redraw()


## The black page, there from the first frame.
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MenuArt.INK_COLOR)


# ---------------------------------------------------------------------- printing
## The pieces of plate `n`: [key, piece, scale on the page].
func _pieces(n: int) -> Array:
	match n:
		0:
			return [["p1_sky", 1.0], ["p1_star0", 1.0], ["p1_star1", 1.0], ["p1_star2", 1.0]]
		1:
			return [["p2_forge", 1.0], ["p2_sparks0", 1.0], ["p2_sparks1", 1.0], ["p2_sparks2", 1.0]]
		2:
			return [["p3_moon", 1.0], ["p3_king", KING3], ["crow_perch0", 0.66], ["crow_perch1", 0.66]]
		3:
			var l := [["p4_sky", 1.0], ["p4_king", KING4], ["p4_peck0", 1.0], ["p4_peck1", 1.0], ["p4_crown", 1.0], ["p4_stone", 1.0]]
			for k in 4:
				l.append(["crow_fly%d" % k, 0.78])
			return l
		_:
			return [["p5_ground", 1.0], ["lead_body", RAT5_S], ["lead_body2", RAT5_S], ["p5_head_shut", RAT5_S * HEAD_S],
				["p5_head_bite", RAT5_S * HEAD_S], ["p5_head_gulp", RAT5_S * HEAD_S], ["p5_stone", 1.4]]


func _bake(n: int) -> void:
	if n < 0 or n >= LINES.size() or _tex.has(n) or _baking.has(n):
		return
	_baking[n] = true
	var ps := Woodcut.pixel_scale(page)
	var jobs: Array = []
	for p: Array in _pieces(n):
		var big: bool = MenuArt.box(p[0]).size.x > 400.0
		jobs.append([p[0], p[0], ps * float(p[1]) * (1.0 if big else 1.25), 0, not big])
	MenuArt.bake(self, jobs, func(out: Dictionary) -> void:
		_baking.erase(n)
		_tex[n] = out
		if n == plate and _phase == "wait":
			_begin())


func ready_art() -> bool:
	return _tex.has(plate)


# ---------------------------------------------------------------------- the plates
func _go_to(n: int) -> void:
	# Plates already shown are let go.
	for k: int in _tex.keys():
		if k < n:
			_tex.erase(k)
	plate = n
	if n >= LINES.size():
		_finish()
		return
	_phase = "wait"
	_alpha = 0.0
	_line_alpha = 0.0
	_age = 0.0
	step = 0
	_bake(n)
	if _tex.has(n):
		_begin()
	page.queue_redraw()


func _begin() -> void:
	_phase = "in"
	_age = 0.0
	step = 0
	_acc = 0.0
	_bake(plate + 1)


func _fade_in_time() -> float:
	return FADE_IN * (0.4 if reduced else 1.0)


func _process(delta: float) -> void:
	if _relayout > 0.0:
		_relayout -= delta
		if _relayout <= 0.0:
			_lay_out()
	if _held >= 0.0 and not done:
		_held += delta
		if _held >= SKIP_HOLD:
			_held = -1.0
			skip()
			return
		mark.queue_redraw()
	if _phase == "wait" or _phase == "" or done:
		return
	_age += delta
	match _phase:
		"in":
			_alpha = minf(1.0, _age / _fade_in_time())
			if _alpha >= 1.0:
				_phase = "stand"
		"stand":
			if _age >= _fade_in_time() + float(STAND[plate]):
				_fade_out(FADE_OUT)
		"out":
			_alpha = maxf(0.0, _alpha - delta / _out_time)
			_line_alpha = minf(_line_alpha, _alpha)
			if _alpha <= 0.0:
				_go_to(plate + 1)
				return
	if _phase != "out":
		var lw := LINE_WAIT * (0.5 if reduced else 1.0)
		_line_alpha = clampf((_age - lw) / (LINE_FADE * (0.5 if reduced else 1.0)), 0.0, 1.0)
	_acc += delta
	if _acc >= STEP:
		_acc = fmod(_acc, STEP)
		step += 1
	page.modulate.a = _alpha
	page.queue_redraw()


func _fade_out(time: float) -> void:
	if _phase == "out":
		return
	_phase = "out"
	_out_time = time * (0.4 if reduced else 1.0)


## On to the next plate: the one showing fades out quicker.
func advance() -> void:
	if done or _phase == "out" or plate >= LINES.size():
		return
	if _phase == "wait":
		return
	if _age < QUIET:
		return
	_fade_out(FADE_OUT * 0.6)


## The rest is skipped: straight on to where the telling leads.
func skip() -> void:
	if done:
		return
	_finish()


func _finish() -> void:
	if done:
		return
	done = true
	_phase = ""
	_held = -1.0
	mark.queue_redraw()
	var after: String = str(get_tree().root.get_meta(AFTER, "round"))
	if get_tree().root.has_meta(AFTER):
		get_tree().root.remove_meta(AFTER)
	var to_title := after == "title"
	var path: String = TITLE if to_title else Run.config.round_scene
	var t := get_node_or_null("/root/Transition")
	while t != null and bool(t.call("is_busy")):
		await get_tree().process_frame
	Run.go(path, not to_title)


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		skip()
		return
	var press := false
	var release := false
	if event is InputEventKey and not event.echo:
		press = event.pressed
		release = not event.pressed
	elif event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		press = event.pressed
		release = not event.pressed
	elif event is InputEventJoypadButton:
		press = event.pressed
		release = not event.pressed
	if press:
		get_viewport().set_input_as_handled()
		if _held < 0.0:
			_held = 0.0
	elif release and _held >= 0.0:
		get_viewport().set_input_as_handled()
		_held = -1.0
		mark.queue_redraw()
		advance()


# ---------------------------------------------------------------------- drawing
## Seconds into the plate, at 12 drawings a second.
func _t() -> float:
	return float(step) * STEP


func _put(key: String, at: Vector2, s := 1.0, turn := 0.0, flip := false, pivot := Vector2.ZERO) -> void:
	var tex: Dictionary = _tex.get(plate, {})
	if not tex.has(key):
		return
	var b := MenuArt.box(key)
	page.draw_set_transform(at, deg_to_rad(turn), Vector2(-s if flip else s, s))
	page.draw_texture_rect(tex[key], Rect2(b.position - pivot, b.size), false)


func _draw_plate() -> void:
	if not _tex.has(plate) or done:
		return
	match plate:
		0:
			_draw_star()
		1:
			_draw_forge()
		2:
			_draw_hanged()
		3:
			_draw_fed()
		4:
			_draw_rat()
	page.draw_set_transform(Vector2.ZERO)
	var font := UiKit.body_font()
	var w := half * 2.0
	page.draw_string(font, Vector2(-half, LINE_Y), LINES[plate], HORIZONTAL_ALIGNMENT_CENTER, w, LINE_SIZE,
		Color(MenuArt.BONE_COLOR, _line_alpha))


## The claw at the foot while a press is held: one cut, then two, then three.
func _draw_hold() -> void:
	if _held < 0.0 or done:
		return
	var cuts := 1 + mini(2, int(_held / SKIP_HOLD * 3.0))
	var x := half - 70.0
	var y := LINE_Y - 18.0
	for j in cuts:
		var a := Vector2(x + j * 7.0, y + j * 1.5)
		var b := a + Vector2(14.0, 19.0)
		var n := (b - a).normalized().orthogonal() * (1.9 - j * 0.3)
		mark.draw_colored_polygon(PackedVector2Array([a - n * 0.3, a + n, b]), MenuArt.RED_COLOR)


func _boil(n: int) -> int:
	return 0 if reduced else (step / 2) % n


func _draw_star() -> void:
	_put("p1_sky", Vector2.ZERO)
	var u := 0.5 if reduced else clampf(_t() / (FADE_IN + float(STAND[0]) + FADE_OUT), 0.0, 1.0)
	_put("p1_star%d" % _boil(3), STAR_FROM.lerp(STAR_TO, u))


func _draw_forge() -> void:
	_put("p2_forge", Vector2.ZERO)
	_put("p2_sparks%d" % _boil(3), STONE2)


func _sway(amount := 1.0) -> float:
	return 0.0 if reduced else float(SWAY[(step / 3) % SWAY.size()]) * amount


func _draw_hanged() -> void:
	_put("p3_moon", Vector2.ZERO)
	_put("p3_king", ROPE3, KING3, _sway())
	for i in PERCH3.size():
		var p: Array = PERCH3[i]
		var caw := not reduced and (step + i * 29) % 40 < 4
		var s: float = float(p[2]) * 0.62
		_put("crow_perch1" if caw else "crow_perch0", Vector2(p[0], p[1]), s, 0.0, p[3], Vector2(0.0, 26.0))


func _king4(p: Vector2, sway: float) -> Vector2:
	return ROPE4 + (p * KING4).rotated(deg_to_rad(sway))


func _draw_fed() -> void:
	var t := _t()
	var sway := _sway(0.6)
	_put("p4_sky", Vector2.ZERO)
	# the crows round him, wings at 12 a second, drifting
	for i in FLYERS4.size():
		var f: Array = FLYERS4[i]
		var at := Vector2(f[0], f[1])
		var pose := int(f[3])
		if not reduced:
			at += Vector2(sin(t * 0.7 + i * 1.9) * 16.0 - t * 4.0, cos(t * 0.55 + i * 1.3) * 9.0)
			pose = (pose + step) % 4
		_put("crow_fly%d" % pose, at, float(f[2]), 200.0)
	_put("p4_king", ROPE4, KING4, sway)
	for i in PECKERS4.size():
		var pk: Array = PECKERS4[i]
		var down := i % 2 if reduced else int((step / 2 + i * 3) % 7 < 2)
		_put("p4_peck%d" % down, _king4(pk[0], sway), float(pk[1]), sway, pk[2])
	# the crown: on his head, then it slips and falls; the stone flies out of it
	var crown_at := CROWN4_REST
	var crown_turn := 28.0
	var stone_at := STONE4_REST
	var stone_turn := 60.0
	var stone_shown := true
	if not reduced:
		var e := clampf((t - float(CROWN4_FALL[0])) / float(CROWN4_FALL[1]), 0.0, 1.0)
		var head := _king4(CROWN4_HEAD, sway)
		crown_at = Vector2(lerpf(head.x, CROWN4_TO.x, e), lerpf(head.y, CROWN4_TO.y, e * e))
		crown_turn = lerpf(-30.0 + sway, 104.0, e)
		var socket := crown_at + Vector2(0.0, -14.0).rotated(deg_to_rad(crown_turn))
		var pop := 0.3
		if e < pop:
			stone_at = socket
			stone_turn = crown_turn
		else:
			var since := t - float(CROWN4_FALL[0]) - pop * float(CROWN4_FALL[1])
			var from := Vector2(lerpf(head.x, CROWN4_TO.x, pop), lerpf(head.y, CROWN4_TO.y, pop * pop)) + Vector2(0.0, -14.0)
			var v := Vector2(-80.0, -200.0)
			stone_at = from + v * since + Vector2(0.0, 520.0) * since * since
			var vel := v + Vector2(0.0, 1040.0) * since
			stone_turn = rad_to_deg(vel.angle())
			stone_shown = stone_at.y < 640.0
	_put("p4_crown", crown_at, 1.0, crown_turn)
	if stone_shown:
		_put("p4_stone", stone_at, 1.0, stone_turn)


func _draw_rat() -> void:
	var t := _t()
	_put("p5_ground", Vector2.ZERO)
	var body := "lead_body2" if not reduced and (step / 7) % 2 == 1 else "lead_body"
	_put(body, RAT5, RAT5_S, 0.0, false, LEAD_FEET)
	var pose: Array = RAT_POSES[0]
	for p: Array in RAT_POSES:
		if t >= float(p[0]) + _fade_in_time() * 0.5:
			pose = p
	var neck := RAT5 + (LEAD_NECK - LEAD_FEET) * RAT5_S
	var turn := float(pose[2])
	if not reduced:
		turn += [0.0, 1.0, 0.0, -1.0][(step / 3) % 4]
	if pose[1] == "p5_head_shut":
		_put("p5_stone", STONE5, 1.4)
	_put(pose[1], neck, RAT5_S * HEAD_S, turn, false, HEAD_PIVOT)
