## The end of a run (the HUD opens it; decision 14 of docs/plan/feel-and-telling.md):
## the black page, four numbers and almost no words. Each row is a cut mark and a
## number in the woodcut's plain digits:
##   time      the hourglass (menu_cuts.gd mark_glass)      how long the run lasted
##   toll      the toll's skull (mark_toll)                 the Death Toll
##   colony    the Colony's rat (death_cuts.gd)             the most the Colony held
##   bones     the Nest's bone (nest_cuts.gd i_bonemark)    the Bones banked
## The numbers count up one after another (COUNT_TIME s each, quick, slowing into
## the last), and each settles with a small knock and a punch. The Run keeps a best
## for each (Run.record_bests(), across runs); a row that beats its best is marked
## as it settles with the red stone struck beside it and one grey word.
## A win puts the run's name (from the Church) over the rows; a death puts nothing.
## Continue (accept, a click) first skips the tally, then hands the result to
## Run.finish_round() and opens the Nest behind the swarm.
##
## open(result, info, wiped): wiped, the page comes in whole under the death's scurry
## and waits for release() (the scurry has run off it) to count; else it fades up and
## counts at once. Reduced motion: the numbers still count, with no punch.
class_name ResultsPanel
extends Control

signal continued

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const NestArt := preload("res://scripts/ui/nest/nest_art.gd")
const DeathCuts := preload("res://scripts/ui/menus/death_cuts.gd")

const ROWS := ["time", "toll", "colony", "bones"]
## Each row's mark, and how big it is drawn (page units of 720, the larger side).
const ICONS := {"time": ["mark_glass", 64.0], "toll": ["mark_toll", 62.0], "colony": ["death_mark_colony", 104.0], "bones": ["i_bonemark", 84.0]}
## The rows' middles down the page.
const ROW_Y := [214.0, 318.0, 422.0, 526.0]
## The marks' column, and the gap from it to the numbers.
const ICON_W := 100.0
const GAP := 34.0
## The digits' scale (30-unit em): 54 units tall.
const DIGITS := 1.8
const COUNT_TIME := 0.5
const SETTLE := 0.18
const GAP_TIME := 0.08
const TITLE_Y := 112.0
const TITLE_SIZE := 40
const AREA_Y := 156.0
const AREA_SIZE := 22
const CONTINUE_Y := 648.0
const NONE := "—"

var _result := {}
var _info := {}
var _t := 0.0
var _running := false
var _held := false
var _done := false
var _continued := false
var _continue: Button
var _page: Node2D
var _half := 640.0
var _tex := {}
var _baked_ps := 0.0
var _knock: AudioStreamPlayer
var _knocked := -1
## The four values shown, by row key, and the rows that beat the Run's best.
var values := {}
var beaten: Array = []
## Area reached in this run (shown quietly over the four rows; furthest kept on Run).
var area_id := ""
var area_name := ""
var area_best := false
var _claw_at := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiKit.theme()
	visible = false
	z_index = 60      # over the death plate (z 40) and the rest of the HUD; the scurry runs over it (z 70)
	_page = Node2D.new()
	_page.name = "Page"
	_page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_page.draw.connect(_draw_page)
	add_child(_page)
	_continue = Button.new()
	_continue.name = "Continue"
	_continue.focus_mode = Control.FOCUS_ALL
	_continue.flat = true
	_continue.modulate = Color(1, 1, 1, 0)
	for style in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		_continue.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	_continue.pressed.connect(_on_continue_pressed)
	_continue.focus_entered.connect(func() -> void: _claw_at = Time.get_ticks_msec())
	add_child(_continue)
	_knock = AudioStreamPlayer.new()
	_knock.volume_db = -16.0
	_knock.stream = _knock_sound()
	add_child(_knock)
	resized.connect(_lay_out)
	# Laid out (and its marks printed) now, not first when it opens.
	_lay_out.call_deferred()


func _process(delta: float) -> void:
	if not visible:
		return
	if _running and not _held:
		_t += delta
		_apply()
	elif _running or Time.get_ticks_msec() - _claw_at < 200:
		_page.queue_redraw()


## Fills and shows the page. info: {title: String (shown only for a win, when the
## Church names the run)}. `wiped`: the page comes in whole, under the death's
## scurry, and counts once release() is called.
func open(result: Dictionary, info: Dictionary, wiped := false) -> void:
	_result = result
	_info = info
	_build()
	visible = true
	_lay_out()
	_t = 0.0
	_done = false
	_running = true
	_held = wiped
	_knocked = -1
	if wiped:
		modulate.a = 1.0
	else:
		modulate.a = 0.0
		var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(self, "modulate:a", 1.0, 0.25)
	_apply()
	_continue.grab_focus.call_deferred()


## The scurry has run off the page: the numbers count.
func release() -> void:
	_held = false


## Jumps the tally to the end.
func skip() -> void:
	_held = false
	_t = 1000.0
	_apply()


func is_tallying() -> bool:
	return _running and not _done


## Seconds from the first number starting to count to the last one at rest, its
## punch and its mark done.
func tally_time() -> float:
	return _row_start(ROWS.size() - 1) + COUNT_TIME + 0.32


func _apply() -> void:
	if _t >= tally_time() and not _done:
		_done = true
		_running = false
	# The knock as each row settles; heavier where it beats its best.
	var settled := -1
	for i in ROWS.size():
		if _t >= _row_start(i) + COUNT_TIME:
			settled = i
	if settled > _knocked:
		if _t < tally_time() + 0.5 and _knock != null and _knock.is_inside_tree():
			_knock.pitch_scale = 0.78 if beaten.has(ROWS[settled]) else 1.0
			_knock.play()
		_knocked = settled
	_page.queue_redraw()


func _row_start(i: int) -> float:
	return float(i) * (COUNT_TIME + GAP_TIME)


## How far row `i` has counted, 0..1 (eased: quick, slowing into its number).
func _k(i: int) -> float:
	var s := clampf((_t - _row_start(i)) / COUNT_TIME, 0.0, 1.0)
	return 1.0 - pow(1.0 - s, 3.0)


func _on_continue_pressed() -> void:
	if not _done:
		skip()
		return
	if _continued:
		return
	_continued = true
	continued.emit()
	var run := get_node_or_null("/root/Run")
	if run == null:
		push_warning("Results: no Run autoload, restarting the run instead")
		get_tree().paused = false
		get_tree().reload_current_scene()
		return
	run.call("finish_round", _result)
	run.call("open_nest")


# ---------------------------------------------------------------------- building
## The four values from the result, kept as bests where they beat the Run's.
func _build() -> void:
	var st: Dictionary = _result.get("stats", {}) if _result.get("stats") is Dictionary else {}
	values = {
		"time": int(floor(float(st.get("elapsed", 0.0)))),
		"toll": int(st.get("dead", 0)),
		"colony": int(st.get("peak_colony", 0)),
		"bones": int(_result.get("bones", 0)),
	}
	beaten = []
	area_id = str(_info.get("area_id", st.get("area_id", "")))
	area_name = str(_info.get("area_name", st.get("area_name", "")))
	area_best = false
	var run := get_node_or_null("/root/Run")
	if run != null and run.has_method("record_bests"):
		beaten = run.call("record_bests", values)
	if run != null and run.has_method("record_area") and area_id != "":
		area_best = bool(run.call("record_area", area_id))


## The marks, printed for the page's size: as soon as it has one, so that they are
## there when the page cuts in, and again when the window changes size.
func _bake() -> void:
	var ps := Woodcut.pixel_scale(_page)
	if absf(ps - _baked_ps) < 0.02 * ps:
		return
	_baked_ps = ps
	var jobs: Array = []
	for key: String in ROWS:
		var piece: String = ICONS[key][0]
		if piece.begins_with("i_"):
			continue
		var b := MenuArt.box(piece)
		jobs.append([piece, piece, ps * float(ICONS[key][1]) / maxf(b.size.x, b.size.y), 0, true])
	jobs.append(["death_stone", "death_stone", ps * 1.6, 0, true])
	jobs.append(["death_stone_lit", "death_stone_lit", ps * 1.6, 0, true])
	_tex["i_bonemark"] = ImageTexture.create_from_image(NestArt.image("i_bonemark", ps * float(ICONS.bones[1]) / 120.0))
	MenuArt.bake(self, jobs, func(out: Dictionary) -> void:
		_tex.merge(out, true)
		_page.queue_redraw())


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	_page.scale = Vector2(k, k)
	_page.position = Vector2(size.x * 0.5, 0.0)
	_half = size.x * 0.5 / k
	var w := 220.0
	_continue.position = Vector2((-w * 0.5 - 30.0) * k + size.x * 0.5, (CONTINUE_Y - 36.0) * k)
	_continue.size = Vector2(w + 60.0, 52.0) * k
	_page.queue_redraw()
	if size.y > 0.0 and is_inside_tree():
		_bake.call_deferred()


# ---------------------------------------------------------------------- the page
func _draw_page() -> void:
	var p := _page
	var font := UiKit.body_font()
	p.draw_rect(Rect2(-_half - 20.0, -20.0, _half * 2.0 + 40.0, 760.0), MenuArt.INK_COLOR)
	var title := str(_info.get("title", ""))
	var reason_str: String = str(_result.get("reason", ""))
	if (reason_str == "archangel_beaten" or reason_str == "area_beaten") and title != "":
		p.draw_string(font, Vector2(-_half, TITLE_Y), title, HORIZONTAL_ALIGNMENT_CENTER, _half * 2.0, TITLE_SIZE, MenuArt.BONE_COLOR)
	if area_name != "" and area_name != title:
		p.draw_string(font, Vector2(-_half, AREA_Y), area_name, HORIZONTAL_ALIGNMENT_CENTER, _half * 2.0, AREA_SIZE, MenuArt.GREY_COLOR)
	# The block of rows, centred on the widest number it will come to.
	var widest := 0.0
	for key: String in ROWS:
		widest = maxf(widest, Woodcut.number_width(_text(key, 1.0), DIGITS))
	var left := -(ICON_W + GAP + widest) * 0.5
	var calm := UiKit.reduce_motion()
	for i in ROWS.size():
		var key: String = ROWS[i]
		var y: float = ROW_Y[i]
		_icon(key, Vector2(left + ICON_W * 0.5, y))
		var k := _k(i)
		if _t < _row_start(i) or (_held and _t <= 0.0):
			continue
		var since := _t - _row_start(i) - COUNT_TIME
		var punch := 1.0
		if since >= 0.0 and since < SETTLE and not calm:
			punch = 1.0 + 0.16 * sin(PI * since / SETTLE) * (1.0 - since / SETTLE)
		var text := _text(key, k)
		var s := DIGITS * punch
		var x := left + ICON_W + GAP
		var top := y - 15.0 * s
		Woodcut.plain(p, text, Vector2(x, top), s)
		if since >= 0.0 and beaten.has(key):
			_best(Vector2(x + Woodcut.number_width(_text(key, 1.0), DIGITS) + 34.0, y), since, font)
	# Continue, with the claw
	var focused := _continue.has_focus()
	var cw := font.get_string_size("Continue", HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	var cx := -cw * 0.5
	p.draw_string(font, Vector2(cx, CONTINUE_Y), "Continue", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, MenuArt.BONE_COLOR if focused and _done else MenuArt.GREY_COLOR)
	if focused and _done:
		var cuts := 1 if Time.get_ticks_msec() - _claw_at < 90 and not calm else 3
		MenuArt.claw(p, Vector2(cx - 40.0, CONTINUE_Y - 26.0), cuts)
	var run := get_node_or_null("/root/Run")
	if run != null and bool(run.get("dev_mode")):
		p.draw_string(font, Vector2(-_half, CONTINUE_Y + 40.0), "dev: R restarts the Run", HORIZONTAL_ALIGNMENT_CENTER, _half * 2.0, 14, MenuArt.GREY_COLOR)


## A row's mark, its middle at `at`.
func _icon(key: String, at: Vector2) -> void:
	var piece: String = ICONS[key][0]
	var tex: Texture2D = _tex.get(piece)
	if tex == null:
		return
	var b := NestArt.box(piece) if piece.begins_with("i_") else MenuArt.box(piece)
	var s: float = float(ICONS[key][1]) / maxf(b.size.x, b.size.y)
	if piece == "i_bonemark":
		# Its bone lies in the middle of a padded box.
		_page.draw_set_transform(at - Vector2(50.0, 50.0) * s, 0.0, Vector2(s, s))
	else:
		_page.draw_set_transform(at - b.get_center() * s, 0.0, Vector2(s, s))
	_page.draw_texture_rect(tex, b, false)
	_page.draw_set_transform(Vector2.ZERO)


## The mark of a new best, struck as the row settles: the red stone, its star of bone
## for the first drawings, and the one word.
func _best(at: Vector2, since: float, font: Font) -> void:
	var lit := since < 0.25 and not UiKit.reduce_motion()
	var key := "death_stone_lit" if lit else "death_stone"
	var tex: Texture2D = _tex.get(key)
	var s := 1.5 * (1.0 + (0.35 * maxf(0.0, 1.0 - since / 0.12) if not UiKit.reduce_motion() else 0.0))
	if tex != null:
		var b := MenuArt.box(key)
		_page.draw_set_transform(at, 0.0, Vector2(s, s))
		_page.draw_texture_rect(tex, b, false)
		_page.draw_set_transform(Vector2.ZERO)
	var a := clampf((since - 0.08) / 0.2, 0.0, 1.0)
	_page.draw_string(font, at + Vector2(24.0, 7.0), "best", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(MenuArt.GREY_COLOR, a))


## A row's number, counted `k` of the way up.
func _text(key: String, k: float) -> String:
	var v: Variant = values.get(key)
	if not (v is int or v is float):
		return NONE
	var n := int(round(float(v) * k)) if k < 1.0 else int(v)
	if key == "time":
		return "%d:%02d" % [n / 60, n % 60]
	return str(n)


## A short dry knock, cut here so the page needs no file.
static func _knock_sound() -> AudioStreamWAV:
	var hz := 22050
	var long := int(hz * 0.07)
	var bytes := PackedByteArray()
	bytes.resize(long * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var phase := 0.0
	for i in long:
		var t := float(i) / hz
		phase += TAU * (1650.0 - 5200.0 * t) / hz
		var env := exp(-t * 95.0)
		var value := 0.7 * sin(phase) + 0.45 * rng.randf_range(-1.0, 1.0) * exp(-t * 260.0)
		bytes.encode_s16(i * 2, clampi(roundi(value * env * 15000.0), -32767, 32767))
	var out := AudioStreamWAV.new()
	out.format = AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate = hz
	out.data = bytes
	return out
