## Gorging in Endless: the mouth closes round the page. Gums with their teeth are cut
## in gorge_cuts.gd and come in from the edges, rats push in at the sides behind them,
## blood hangs off the gums, stretches and tears, and every bite snaps it all inwards.
## Printed once for a Round, on a thread; moved on 12 fps poses. Behind it the page itself
## goes dark from its edge (page.gdshader), deeper with each bite. Nothing reaches the
## middle. Reduced motion holds a thin one still; FX Reduced leaves out rats and ropes.
extends "res://scripts/vfx/gorge_vignette.gd"

const CUTS := "res://scripts/vfx/gorge_cuts.gd"
const FILL := {"k": Woodcut.INK, "b": Woodcut.BONE, "r": Woodcut.RED}
const CORNER := 0.84
const LIP := 0.80
const SNAP := [1.0, 0.62, 0.2, -0.12, 0.0]
## A rope of blood: the drawing for every pose, -1 for none.
const HANGS := [0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 4, 5, -1]
const SAGS := [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, -1]
## [gum, place on it, size]
const ROPES := [["corner_a", 2, 1.10], ["corner_b", 1, 1.0], ["corner_a", 0, 0.9], ["corner_b", 3, 0.8], ["middle_up", 0, 0.72], ["corner_a", 4, 0.7], ["corner_b", 0, 0.9], ["lip_up_b", 2, 0.75]]
## [side, height, size, turn, from which strength on]
const PACK := [[-1, 0.395, 0.80, 4.0, 0.22], [1, 0.60, 0.86, -5.0, 0.34], [-1, 0.685, 0.60, -14.0, 0.62], [1, 0.335, 0.58, 15.0, 0.74]]

## The night closing on the meal from the page's edge (page.gdshader, `endless_gorge`):
## how far at the top of a feast, under reduced motion and with effects reduced; how
## much each bite draws it in; how often its torn edge is cut again.
const SHUT := 0.75
const SHUT_CALM := 0.45
const SHUT_FEW := 0.6
const SHUT_BITE := 0.10
const SHUT_FPS := 4.0

static var _pieces := {}         # name -> [box, Texture2D, places]
static var _scale := 0.0

var _upload: Array[String] = []
var _since := 99                 # poses since the last bite
var _bitten := false
var _shut := 0.0
var _shut_sent := Vector2(-1.0, -1.0)


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	hide()
	if _pieces.is_empty():
		_scale = clampf(ceilf(get_viewport().get_final_transform().get_scale().y * size.y / 720.0 * 4.0) / 4.0, 1.0, 2.5)
		_task = WorkerThreadPool.add_task(_print_all)


func _print_all() -> void:
	var cuts := (load(CUTS) as Script).get_script_constant_map()
	var all: Dictionary = {}
	var gums: Dictionary = cuts["GUMS"]
	for gum: String in gums:
		all[gum] = gums[gum]
	for row: Array in [["strand_%d", cuts["STRANDS"]], ["bridge_%d", cuts["BRIDGES"]]]:
		for i in (row[1] as Array).size():
			all[str(row[0]) % i] = row[1][i]
	var rats: Array = cuts["RATS"]
	for r in rats.size():
		for g in 2:
			all["rat_%d_%d" % [r, g]] = rats[r][g]
	for piece: String in all:
		var box: Rect2 = all[piece][0]
		var svg := PackedStringArray(['<svg xmlns="http://www.w3.org/2000/svg" width="%.1f" height="%.1f" viewBox="%.1f %.1f %.1f %.1f">' % [box.size.x, box.size.y, box.position.x, box.position.y, box.size.x, box.size.y]])
		for l: Array in all[piece][1]:
			svg.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [l[1], FILL[l[0]]])
		svg.append("</svg>")
		var img := Image.new()
		if img.load_svg_from_string("".join(svg), _scale) == OK:
			img.fix_alpha_edges()
			img.generate_mipmaps()
			_prints[piece] = [box, img, all[piece][2] if all[piece].size() > 2 else []]


func bite() -> void:
	super()
	_bitten = true


## The Lead Rat's wound is the HUD's (HudMarks.struck).
func wound() -> void:
	pass


func follow(intensity: float, delta: float) -> void:
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_upload.assign(_prints.keys())
	if not _upload.is_empty():
		# One a frame: the page keeps its pace.
		var piece: String = _upload.pop_back()
		_pieces[piece] = [_prints[piece][0], ImageTexture.create_from_image(_prints[piece][1]), _prints[piece][2]]
		_prints.erase(piece)
	var want := clampf((intensity - 0.24) / 0.66, 0.0, 1.0)
	var real := delta / maxf(0.05, Engine.time_scale)
	_strength = move_toward(_strength, want, real * (3.2 if want > _strength else 1.0 / GONE))
	_close_night(intensity, real)
	if _strength <= 0.0:
		if visible:
			hide()
		return
	show()
	_clock += real
	var frame := floori(_clock * FPS)
	if frame != _frame:
		_frame = frame
		_since = 0 if _bitten else _since + 1
		_bitten = false
		queue_redraw()


func _draw() -> void:
	if _pieces.is_empty():
		return
	var calm := UiKit.reduce_motion()
	var full := Settings.effects_level >= 1
	var k := size.y / 720.0
	var w := size.x / k
	var g := 0.5 * _strength if calm else _strength
	var snap: float = 0.0 if calm or _since >= SNAP.size() else SNAP[_since] * lerpf(0.5, 1.0, g)
	if full and not calm:
		for i in PACK.size():
			_rat(i, k, w, g, snap)
	var lip := _in(g, 0.05, 0.55)
	var lip_at := 0.5 * (w * 0.5 + 212.0) - clampf((1500.0 - w) * 0.5, 0.0, 116.0)
	for side: float in [-1.0, 1.0]:
		var which := "a" if side < 0.0 else "b"
		var x := w * 0.5 + side * (w * 0.5 - lip_at)
		var slot := 0 if side < 0.0 else 1
		_gum("lip_up_" + which, Vector2(x, -70.0 * (1.0 - lip) + snap * 10.0) + _sway(slot, calm), LIP, k)
		_gum("lip_down_" + which, Vector2(x, 720.0 + 72.0 * (1.0 - lip) - snap * 10.0) + _sway(slot + 2, calm), LIP, k)
	var corner := _in(g, 0.0, 0.7)
	var mid := _in(g, 0.22, 0.9)
	var away := 270.0 * (1.0 - corner)
	var chew := snap * 26.0
	var at := {
		"corner_a": Vector2(-away * 0.5 + chew * 0.5, -away + chew) + _sway(4, calm),
		"corner_b": Vector2(w + away * 0.5 - chew * 0.5, -away + chew * 0.8) + _sway(5, calm),
		"corner_c": Vector2(-away * 0.5 + chew * 0.4, 720.0 + away - chew) + _sway(6, calm),
		"corner_d": Vector2(w + away * 0.5 - chew * 0.4, 720.0 + away - chew * 0.8) + _sway(7, calm),
		"middle_up": Vector2(w * 0.5 - 6.0, -190.0 * (1.0 - mid) + snap * 20.0) + _sway(8, calm),
		"middle_down": Vector2(w * 0.5 + 14.0, 720.0 + 180.0 * (1.0 - mid) - snap * 20.0) + _sway(9, calm),
		"lip_up_b": Vector2(w - lip_at, -70.0 * (1.0 - lip)),
	}
	_ropes(at, k, g, calm, full)
	if full and not calm and mid > 0.4:
		_bridge(Vector2(w * 0.5 - 372.0, 4.0), 0, 1.0, k)
		_bridge(Vector2(w * 0.5 + 352.0, 4.0), 9, -1.0, k)
	for gum: String in ["corner_a", "corner_b", "corner_c", "corner_d"]:
		_gum(gum, at[gum], CORNER, k)
	_gum("middle_up", at["middle_up"], 1.0, k)
	_gum("middle_down", at["middle_down"], 0.92, k)


## The page darkens from its edge while the Lead Rat eats, and every bite draws the
## dark in a little. Reduced motion holds it thinner and still.
func _close_night(intensity: float, real: float) -> void:
	var calm := UiKit.reduce_motion()
	var most := SHUT_CALM if calm else (SHUT_FEW if Settings.effects_level == 0 else SHUT)
	var want := smoothstep(0.20, 0.85, intensity) * most
	_shut = move_toward(_shut, want, real * (2.4 if want > _shut else 1.0 / GONE))
	var pull := 0.0 if calm or _since >= SNAP.size() else float(SNAP[_since]) * SHUT_BITE
	var edge := 0.0 if calm else float(floori(_clock * SHUT_FPS) % 64)
	var sent := Vector2(_shut * (1.0 + pull), edge) if _shut > 0.002 else Vector2.ZERO
	if sent != _shut_sent:
		_shut_sent = sent
		RenderingServer.global_shader_parameter_set(&"endless_gorge", sent)


func _exit_tree() -> void:
	super()
	RenderingServer.global_shader_parameter_set(&"endless_gorge", Vector2.ZERO)


func _in(g: float, from: float, to: float) -> float:
	var t := clampf((g - from) / (to - from), 0.0, 1.0)
	return t * (2.0 - t)


## It works, a little, each part by itself.
func _sway(slot: int, calm: bool) -> Vector2:
	if calm:
		return Vector2.ZERO
	var beat := (_frame + slot * 5) / 3
	return Vector2(_rand(beat, slot) - 0.5, _rand(beat, slot + 30.0) - 0.5) * 5.0


func _gum(piece: String, at: Vector2, s: float, k: float, turn := 0.0, flip := 1.0) -> void:
	if not _pieces.has(piece):
		return
	draw_set_transform(at * k, turn, Vector2(s * flip, s) * k)
	draw_texture_rect(_pieces[piece][1], _pieces[piece][0], false)
	draw_set_transform(Vector2.ZERO)


func _ropes(at: Dictionary, k: float, g: float, calm: bool, full: bool) -> void:
	var n := roundi((ROPES.size() if full else 3) * g)
	for i in n:
		var rope: Array = ROPES[i]
		if not _pieces.has(rope[0]):
			continue
		var places: Array = _pieces[rope[0]][2]
		if places.is_empty():
			continue
		var s: float = {"middle_up": 1.0, "lip_up_b": LIP}.get(rope[0], CORNER)
		var p: Vector2 = at[rope[0]] + (places[int(rope[1]) % places.size()] as Vector2) * s
		# Held, each rests a while before the next gathers.
		var pose := 1 + i % 2
		if not calm:
			var step := (_frame + i * 11) % (HANGS.size() + 5 + i % 4)
			pose = HANGS[step] if step < HANGS.size() else -1
		if pose < 0:
			continue
		# A bite shakes it longer.
		var pull := 1.0 if calm or _since > 2 else 1.14
		var big := float(rope[2])
		var piece := "strand_%d" % pose
		if _pieces.has(piece):
			draw_set_transform((p - Vector2(0.0, 5.0)) * k, 0.0, Vector2(big, big * pull) * k)
			draw_texture_rect(_pieces[piece][1], _pieces[piece][0], false)
	draw_set_transform(Vector2.ZERO)


func _bridge(at: Vector2, phase: int, flip: float, k: float) -> void:
	var step := (_frame + phase) % (SAGS.size() + 8)
	if step >= SAGS.size() or SAGS[step] < 0:
		return
	_gum("bridge_%d" % SAGS[step], at, 0.9, k, 0.0, flip)


func _rat(i: int, k: float, w: float, g: float, snap: float) -> void:
	var rat: Array = PACK[i]
	var share := _in(g, float(rat[4]), float(rat[4]) + 0.34)
	if share <= 0.0:
		return
	var side := float(rat[0])
	var s := float(rat[2])
	var beat := (_frame + i * 3) % 8
	var wide := beat in [0, 1, 2, 5, 6] and snap < 0.5
	var into := (-300.0 * (1.0 - share) + 6.0) * s + snap * 30.0 + ([0.0, 6.0, 8.0, 2.0, -4.0, 0.0, 4.0, 0.0][beat] as float)
	var at := Vector2(into if side < 0.0 else w - into, 720.0 * float(rat[1]) - 80.0 * s + (3.0 if wide else 0.0))
	var turn := deg_to_rad(float(rat[3]) + ([0.0, 2.5, 3.5, 1.0, -2.0, -1.0, 2.0, 0.0][beat] as float) * -side)
	_gum("rat_%d_%d" % [i % 2, int(wide)], at, s, k, turn, -side)
