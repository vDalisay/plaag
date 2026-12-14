## The end of a run (the HUD opens it; decision 14 of docs/plan/feel-and-telling.md):
## the black page, four numbers and almost no words, beside what the horde left. Each
## row is a cut mark and a number in the woodcut's plain digits:
##   time      the hourglass (menu_cuts.gd mark_glass)      how long the run lasted
##   toll      the toll's skull (mark_toll)                 the Death Toll
##   colony    the Colony's rat (death_cuts.gd)             the most the Colony held
##   bones     the Nest's bone (nest_cuts.gd i_bonemark)    the Bones banked
## The rows stand on the right; on the left lies the aftermath, cut large: the Lead
## Rat picked to his bones (death_cuts.gd death_bones) in the dirt with his crown
## fallen by him. The numbers count up one after another (COUNT_TIME s each, quick,
## slowing into the last), and each lands like a bite: the row jolts and a spatter of
## red is cut behind its number. The Run keeps a best for each (Run.record_bests(),
## across runs); a row that beats its best is clawed across in red as it settles,
## with the one word.
## A win returns to the Shire. On death both buttons share the same tally
## skip and one settlement, then go down to the Nest or retry the first Area.
## The time
## is kept as the best of every Area the run started in or passed through
## (Run.record_area_bests), for the thresholds' plates.
##
## open(result, info, wiped): wiped, the page comes in whole under the death's scurry
## and waits for release() (the scurry has run off it) to count; else it fades up and
## counts at once. Reduced motion keeps the tally without the jolt.
class_name ResultsPanel
extends Control

signal continued

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const NestArt := preload("res://scripts/ui/nest/nest_art.gd")
const DeathCuts := preload("res://scripts/ui/menus/death_cuts.gd")
const Crown := preload("res://scripts/modes/endless/death_crown.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")

const ROWS := ["time", "toll", "colony", "bones"]
## Each row's mark, and how big it is drawn (page units of 720, the larger side).
const ICONS := {"time": ["mark_glass", 84.0], "toll": ["mark_toll", 80.0], "colony": ["death_mark_colony", 136.0], "bones": ["i_bonemark", 110.0]}
## The rows' middles down the page.
const ROW_Y := [196.0, 312.0, 428.0, 544.0]
## The marks' column, and the gap from it to the numbers.
const ICON_W := 136.0
const GAP := 40.0
## The digits' scale (30-unit em): 69 units tall.
const DIGITS := 2.3
const COUNT_TIME := 0.5
const SETTLE := 0.18
const GAP_TIME := 0.08
const TITLE_Y := 112.0
const TITLE_SIZE := 40
const CONTINUE_Y := 668.0
## The Area reached, quiet in grey where a win's title would stand; never in the town.
const AREA_SIZE := 26
const NONE := "—"
## The aftermath: the skeleton's box (death.py CORPSE_BOX) this wide (of the half
## page), at most so many units; its ground; the left of its box from the page's edge.
const BONES_W := 1.05
const BONES_MAX := 900.0
const BONES_GROUND := 600.0
const BONES_LEFT := 0.97
## The crown fallen in the dirt (skeleton units), printed so many page units a unit;
## the dirt so many a unit, under his middle and under the crown.
const CROWN_AT := Vector2(-74.0, 20.0)
const CROWN_UNIT := 46.0
const DIRT_UNIT := 96.0
## The bite's spatter: so many page units across; the claw's three gouges.
const SPAT := 132.0
const CLAW := [[-10.0, -30.0, 22.0, 6.5], [0.0, 0.0, 6.0, 7.5], [8.0, 26.0, -10.0, 6.0]]
const CLAW_TIME := 0.1

var _result := {}
var _info := {}
var _t := 0.0
var _running := false
var _held := false
var _done := false
var _continued := false
var _continue: Button
var _retry: Button
var _first_area := ""
var _slayer := {}
var _portrait: Texture2D
var _page: Node2D
var _half := 640.0
var _tex := {}
var _crown_info := {}
var _baked_ps := 0.0
var _baked_s := 0.0
var _s := 1.0                   # page units a skeleton unit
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
	_continue.focus_entered.connect(func() -> void: _claw_at = Run.now_ms())
	add_child(_continue)
	_retry = _continue.duplicate(0) as Button
	_retry.name = "TryAgain"
	add_child(_retry)
	_retry.hide()
	_retry.pressed.connect(_on_continue_pressed.bind(true))
	_retry.focus_entered.connect(func() -> void: _claw_at = Run.now_ms())
	for button: Button in [_continue, _retry]:
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_page.queue_redraw)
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
	elif _running or Run.now_ms() - _claw_at < 200:
		_page.queue_redraw()


## Fills and shows the page. info: {title: String (shown only for a win, when the
## Church names the run)}. `wiped`: the page comes in whole, under the death's
## scurry, and counts once release() is called.
func open(result: Dictionary, info: Dictionary, wiped := false) -> void:
	_result = result
	_info = info
	_retry.visible = result.get("reason") == "lead_rat_died" and Run.night_return.is_empty()
	var stats: Dictionary = result.get("stats", {})
	_first_area = stats.get("first_area", Run.started_in)
	if _first_area == "":
		_first_area = Areas.first_id()
	_slayer = stats.get("slain_by", {})
	if _retry.visible and not _slayer.is_empty() and DisplayServer.get_name() != "headless":
		var scene := get_tree().current_scene
		if scene.get("plates") != null:
			_portrait = scene.plates.killer_head(_slayer.id)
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
## bite and its claw done.
func tally_time() -> float:
	return _row_start(ROWS.size() - 1) + COUNT_TIME + 0.32


func _apply() -> void:
	if _t >= tally_time() and not _done:
		_done = true
		_running = false
	# The knock as each row lands; heavier where it beats its best.
	var settled := -1
	for i in ROWS.size():
		if _t >= _row_start(i) + COUNT_TIME:
			settled = i
	if settled > _knocked:
		if _t < tally_time() + 0.5 and _knock != null and _knock.is_inside_tree():
			_knock.pitch_scale = 0.72 if beaten.has(ROWS[settled]) else 0.9
			_knock.play()
		_knocked = settled
	_page.queue_redraw()


func _row_start(i: int) -> float:
	return float(i) * (COUNT_TIME + GAP_TIME)


## How far row `i` has counted, 0..1 (eased: quick, slowing into its number).
func _k(i: int) -> float:
	var s := clampf((_t - _row_start(i)) / COUNT_TIME, 0.0, 1.0)
	return 1.0 - pow(1.0 - s, 3.0)


func _on_continue_pressed(retry := false) -> void:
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
	if not _retry.visible:
		run.call("open_shire")
	elif retry:
		run.call("start_in", _first_area)
	else:
		run.call("open_nest", _first_area)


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
	if run != null and run.has_method("record_area_bests"):
		var from := str(run.get("started_in"))
		run.call("record_area_bests", from if from != "" else Areas.first_id(), area_id if area_id != "" else from, int(values.time))


## The marks and the aftermath, printed for the page's size: as soon as it has one,
## so that they are there when the page cuts in, and again when the window changes size.
func _bake() -> void:
	var ps := Woodcut.pixel_scale(_page)
	if absf(ps - _baked_ps) < 0.02 * ps and absf(_s - _baked_s) < 0.02 * _s:
		return
	_baked_ps = ps
	_baked_s = _s
	var jobs: Array = []
	for key: String in ROWS:
		var piece: String = ICONS[key][0]
		if piece.begins_with("i_"):
			continue
		var b := MenuArt.box(piece)
		jobs.append([piece, piece, ps * float(ICONS[key][1]) / maxf(b.size.x, b.size.y), 0, true])
	for k in 3:
		jobs.append(["death_spat%d" % k, "death_spat%d" % k, ps * SPAT / MenuArt.box("death_spat%d" % k).size.x, 0, true])
	jobs.append(["death_bones", "death_bones", ps * _s, 0, false])
	_tex["i_bonemark"] = ImageTexture.create_from_image(NestArt.image("i_bonemark", ps * float(ICONS.bones[1]) / 120.0))
	MenuArt.bake(self, jobs, func(out: Dictionary) -> void:
		_tex.merge(out, true)
		_page.queue_redraw())
	_bake_crown(ps)


## The crown as it came to lie, and the dirt, printed on a worker.
func _bake_crown(ps: float) -> void:
	var poses := Crown.poses(40)
	var rest: Dictionary = poses[poses.size() - 1]
	var view: Dictionary = Crown.cuts(poses)[int(rest.cut)]
	var made := []
	var task := WorkerThreadPool.add_task(func() -> void:
		var crown := Crown.cut(view, ps * CROWN_UNIT, ps * CROWN_UNIT)
		var dirt := Crown.floor_cut(1, ps * DIRT_UNIT)
		made.append_array([Crown.image(crown, ps * CROWN_UNIT), crown, Crown.image(dirt, ps * DIRT_UNIT), dirt]))
	var tree := get_tree()
	while not WorkerThreadPool.is_task_completed(task):
		await tree.process_frame
		if not is_instance_valid(self):
			WorkerThreadPool.wait_for_task_completion(task)
			return
	WorkerThreadPool.wait_for_task_completion(task)
	if made.size() < 4 or made[0] == null or made[2] == null:
		return
	_tex["crown"] = ImageTexture.create_from_image(made[0])
	_tex["dirt"] = ImageTexture.create_from_image(made[2])
	var crown_d: Dictionary = made[1]
	var dirt_d: Dictionary = made[3]
	_crown_info = {"origin": crown_d.origin, "size": crown_d.size, "bottom": crown_d.bottom, "dirt_origin": dirt_d.origin, "dirt_size": dirt_d.size}
	_page.queue_redraw()


func _lay_out() -> void:
	var k := size.y / 720.0 if size.y > 0.0 else 1.0
	_page.scale = Vector2(k, k)
	_page.position = Vector2(size.x * 0.5, 0.0)
	_half = size.x * 0.5 / k
	_s = minf(BONES_W * _half, BONES_MAX) / MenuArt.box("death_bones").size.x
	for button: Button in [_continue, _retry]:
		var cx := _button_x(button)
		button.position = Vector2((cx - 120.0) * k + size.x * 0.5, (CONTINUE_Y - 36.0) * k)
		button.size = Vector2(240.0, 52.0) * k
	_page.queue_redraw()
	if size.y > 0.0 and is_inside_tree():
		_bake.call_deferred()


## The rows' left edge: their block centred in the right half, on the widest number it
## will come to.
func _block_left() -> float:
	var widest := 0.0
	for key: String in ROWS:
		widest = maxf(widest, Woodcut.number_width(_text(key, 1.0), DIGITS))
	var block := ICON_W + GAP + maxf(widest, 160.0)
	return maxf(_half * 0.5 - block * 0.5, 40.0)


# ---------------------------------------------------------------------- the page
func _draw_page() -> void:
	var p := _page
	var font := UiKit.body_font()
	p.draw_rect(Rect2(-_half - 20.0, -20.0, _half * 2.0 + 40.0, 760.0), MenuArt.INK_COLOR)
	_aftermath()
	if _retry.visible and not _slayer.is_empty():
		var label := "Slain by " + str(_slayer.name)
		var px := mini(30, int(30.0 * (_half - 90.0) / maxf(1.0, font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x)))
		var x := -_half * 0.5 + 32.0 - font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x * 0.5
		var key := str(_slayer.id).trim_suffix("_end")
		if key == "bell":
			key = "bell_roch"
		elif key == "archer":
			key = "archers"
		elif key == "caffa":
			key = "trebuchet"
		var pos := Vector2(x - 64.0, 228.0)
		if _portrait:
			p.draw_texture_rect(_portrait, Rect2(pos, Vector2(54, 54)), false)
		elif Woodcut.STAMPS.has(key):
			Woodcut.draw(p, key, pos, 54.0 / Woodcut.size(key).x, MenuArt.BONE_COLOR)
		p.draw_string(font, Vector2(x, pos.y + 37.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, px, MenuArt.BONE_COLOR)
	var title := str(_info.get("title", ""))
	var reason_str: String = str(_result.get("reason", ""))
	if (reason_str == "archangel_beaten" or reason_str == "area_beaten") and title != "":
		p.draw_string(font, Vector2(-_half, TITLE_Y), title, HORIZONTAL_ALIGNMENT_CENTER, _half * 2.0, TITLE_SIZE, MenuArt.BONE_COLOR)
	elif area_name != "" and area_id != Areas.first_id():
		p.draw_string(font, Vector2(-_half, TITLE_Y), area_name, HORIZONTAL_ALIGNMENT_CENTER, _half * 2.0, AREA_SIZE, MenuArt.GREY_COLOR)
	var left := _block_left()
	var calm := UiKit.reduce_motion()
	for i in ROWS.size():
		var key: String = ROWS[i]
		var y: float = ROW_Y[i]
		var k := _k(i)
		var counting := not (_t < _row_start(i) or (_held and _t <= 0.0))
		var since := _t - _row_start(i) - COUNT_TIME
		# The bite: the row knocked down and back as its number lands.
		var jolt := Vector2.ZERO
		if since >= 0.0 and since < SETTLE and not calm:
			var d := 1.0 - since / SETTLE
			jolt = Vector2(5.0 * sin(since * 90.0) * d, 12.0 * sin(PI * since / SETTLE) * d)
		_icon(key, Vector2(left + ICON_W * 0.5, y) + jolt)
		if not counting:
			continue
		var x := left + ICON_W + GAP
		var full := Woodcut.number_width(_text(key, 1.0), DIGITS)
		if since >= 0.0:
			_spatter(i, Vector2(x + full * 0.62, y + 6.0) + jolt, since)
		Woodcut.plain(p, _text(key, k), Vector2(x, y - 15.0 * DIGITS) + jolt, DIGITS)
		if since >= 0.0 and beaten.has(key):
			_best(Vector2(x, y) + jolt, full, since, font)
	for button: Button in [_continue, _retry]:
		if not button.visible:
			continue
		var focused := button.has_focus()
		var label := "Continue" if not _retry.visible else ("Try again" if button == _retry else "Go to the Nest")
		var cw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		var cx := _button_x(button) - cw * 0.5
		p.draw_string(font, Vector2(cx, CONTINUE_Y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, MenuArt.BONE_COLOR if focused and _done else MenuArt.GREY_COLOR)
		if focused and _done:
			var cuts := 1 if Run.now_ms() - _claw_at < 90 and not calm else 3
			MenuArt.claw(p, Vector2(cx - 36.0, CONTINUE_Y - 26.0), cuts)
	var run := get_node_or_null("/root/Run")
	if run != null and bool(run.get("dev_mode")):
		p.draw_string(font, Vector2(-_half, CONTINUE_Y + 36.0), "dev: R restarts the Run", HORIZONTAL_ALIGNMENT_CENTER, _half * 2.0, 14, MenuArt.GREY_COLOR)


func _button_x(button: Button) -> float:
	return _half * 0.5 + ((125.0 if button == _retry else -125.0) if _retry.visible else 0.0)



func _aftermath() -> void:
	var box := MenuArt.box("death_bones")
	var o := Vector2(-_half * BONES_LEFT - box.position.x * _s, BONES_GROUND)
	var dirt: Texture2D = _tex.get("dirt")
	if dirt != null:
		var dsize: Vector2 = _crown_info.dirt_size
		var dorigin: Vector2 = _crown_info.dirt_origin
		for spot: Vector2 in [o + Vector2(60.0 * _s, 4.0), o + Vector2(CROWN_AT.x * _s, CROWN_AT.y * _s + 2.0)]:
			_page.draw_texture_rect(dirt, Rect2(spot - dorigin * DIRT_UNIT, dsize * DIRT_UNIT), false)
	_put("death_bones", o, _s)
	var crown: Texture2D = _tex.get("crown")
	if crown != null:
		var corigin: Vector2 = _crown_info.origin
		var csize: Vector2 = _crown_info.size
		var centre := o + CROWN_AT * _s - Vector2(0.0, float(_crown_info.bottom) * CROWN_UNIT)
		_page.draw_texture_rect(crown, Rect2(centre - corigin * CROWN_UNIT, csize * CROWN_UNIT), false)


func _put(key: String, at: Vector2, u: float, flip := false, turn := 0.0) -> void:
	var tex: Texture2D = _tex.get(key)
	if tex == null:
		return
	_page.draw_set_transform(at, turn, Vector2(-u if flip else u, u))
	_page.draw_texture_rect(tex, MenuArt.box(key), false)
	_page.draw_set_transform(Vector2.ZERO)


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


## The bite's red, cut behind row `i`'s number as it lands: thrown a little larger on
## its first drawing, then lying.
func _spatter(i: int, at: Vector2, since: float) -> void:
	var key := "death_spat%d" % (i % 3)
	var b := MenuArt.box(key)
	var grow := 1.0 + (0.22 if since < 1.0 / 12.0 and not UiKit.reduce_motion() else 0.0)
	_put(key, at, SPAT / b.size.x * grow, i % 2 == 1, -0.5 + 0.9 * float(i))


## A new best, struck as the row settles: three red gouges clawed across it, quick,
## and the one word after its number.
func _best(at: Vector2, full: float, since: float, font: Font) -> void:
	var reach := clampf(since / CLAW_TIME, 0.0, 1.0) if not UiKit.reduce_motion() else 1.0
	var from_x := at.x - ICON_W * 0.4
	var to_x := at.x + full + 30.0
	for c: Array in CLAW if reach > 0.05 else []:
		var a := Vector2(from_x + float(c[0]), at.y + float(c[1]) + float(c[2]))
		var b := Vector2(to_x + float(c[0]), at.y + float(c[1]) - float(c[2]))
		MenuArt.gash(_page, a, a.lerp(b, reach), float(c[3]))
	var shown := clampf((since - CLAW_TIME) / 0.12, 0.0, 1.0)
	_page.draw_string(font, Vector2(to_x + 18.0, at.y + 9.0), "best", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(MenuArt.BONE_COLOR, shown))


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
