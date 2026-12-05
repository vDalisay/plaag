## The Telling (scenes/ui/story.tscn): eight woodcut plates before the first run, one
## short line under each. A star falls; its stone is set in a crown; kings kneel to the
## Church's light; the daughter will not (she is never shown, only her burnt land and
## her circlet in the ash); the king hangs; the crows take his eyes; the crown falls and
## a rat eats the stone; the rat rises. The plates are cut by
## docs/work/modes/endless/story/src/story.py (story_cuts.gd) and printed here on the
## worker pool at the window's scale; the positions below mirror that file's scene().
##
## Each plate fades in from the black page, its line a moment after, stands, and fades
## out. The drawings move at 12 a second, poses not tweens: the star's blaze, the
## forge's sparks, the lunette's light and the kings bowing, the embers, the King's sway
## and the crows' caws, the crow at his eye, the crown's fall with the stone flying out
## of it and the rat's look, bite and gulp, the rat rising and its kin coming over the
## ridge. Reduced motion holds each plate at its telling drawing (the rat's three poses
## in plate 7 still change, held) and the fades are short. The Church's ink is the
## player's pigment, EnemyInk.bright() (menu_art.gd prints it).
##
## Input: a press (accept, a click, a key, a pad button) goes on to the next plate;
## holding it 0.7 s skips the rest, a small red claw cut growing at the foot while it
## is held; cancel (ESC) skips the rest at once. Presses in a plate's first moments are
## ignored so one press does not skip two.
##
## Where it goes after: the root's meta "story_after" ("round", the default, or
## "title"); the title sets it. Settings.story_seen is set when it starts.
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
## Loaded here so the worker threads find it cached.
const StoryCuts := preload("res://scripts/ui/menus/story_cuts.gd")
const TITLE := "res://scenes/ui/title.tscn"
const AFTER := &"story_after"

const LINES := [
	"Out of the dreaming dark a *star* broke and fell.",
	"Men took its *stone* in tongs and set it in a *crown*.",
	"The Church caged the same *light*, and kings knelt before it.",
	"One king's daughter would not kneel. Her land *burned* down to *ash*.",
	"Under the moon, her father tied a *noose* and *hanged* himself.",
	"At dawn the crows perched on him and took his *eyes*.",
	"The crown fell to the grass. A starved *rat* ate the *stone*.",
	"The old dream woke. The *rat* rose, and its *Colony* followed.",
]
const LINE_Y := 676.0
const LINE_GAP := 32.0
const LINE_MAX_W := 860.0
const LINE_SIZE := 24
const STEP := 1.0 / 12.0
const FADE_IN := 0.8
const FADE_OUT := 0.6
const LINE_WAIT := 0.4
const CHAR_RATE := 20.0
const REVEAL_MIN := 0.65
const REVEAL_MAX := 1.90
## Posed 12-FPS shiver offsets for heavy (*marked*) letters; never tweened.
const SHIVER: Array[Vector2] = [
	Vector2(-1.0, -0.5), Vector2(0.5, 1.0), Vector2(1.0, -1.0), Vector2(-0.5, 0.5),
	Vector2(1.0, 0.5), Vector2(-1.0, 0.0), Vector2(0.0, -1.0), Vector2(0.5, 1.0),
]
## Seconds each plate stands at full after it has faded in.
const STAND := [4.2, 4.2, 4.4, 4.6, 4.4, 4.2, 5.2, 4.8]
const QUIET := 0.35
const SKIP_HOLD := 0.7

# ---------------------------------------------------------------- the layout (story.py)
const STAR_FROM := Vector2(300, 92)
const STAR_TO := Vector2(180, 162)
const STONE2 := Vector2(26, 300)
const MON3 := Vector2(0, 196)
## The kneeling kings: [front toe, scale, flipped].
const KINGS3 := [[Vector2(-262, 590), 1.5, false], [Vector2(-150, 548), 1.02, false], [Vector2(236, 572), 1.26, true]]
const BOW3 := 1.5                        # the near king bows lower at this second
const ROPE5 := Vector2(128, 126)
const KING5 := 1.45
const PERCH5 := [[-14.0, 100.0, 1.05, false], [262.0, 100.0, 0.92, true]]
const CROW5_S := 0.72                     # the crows' scale on their perches (times each perch's own)
const SWAY := [0.0, 0.5, 0.9, 1.1, 0.9, 0.5, 0.0, -0.5, -0.9, -1.1, -0.9, -0.5]
const RAT7 := Vector2(-170, 566)
const RAT7_S := 1.5
const CROWN7 := Vector2(84, 530)
const CROWN7_ROT := 34.0
const CROWN7_FROM := Vector2(150, -70)
const CROWN7_FALL := [0.85, 0.6]         # starts (once the plate is up), lasts (seconds into the plate)
const STONE7 := Vector2(-34, 546)
const STONE7_FLY := 0.55
const STONE7_G := 1500.0
## The rat's head in plate 7: [from second, head, turn in degrees].
const RAT7_POSES := [[0.0, "p7_head_shut", -2.0], [2.05, "p7_head_shut", 14.0], [2.9, "p7_head_bite", 4.0], [3.65, "p7_head_gulp", -12.0]]
const RIDGE8 := 500.0
const RAT8 := Vector2(-40, 512)
const RAT8_S := 1.62
## The rats coming over the ridge: [x, scale, flipped, the second it comes up].
const RATS8 := [[-226.0, 0.62, false, 1.2], [-150.0, 0.78, false, 1.45], [150.0, 0.72, true, 1.3], [232.0, 0.6, true, 1.65],
	[78.0, 0.55, true, 1.85], [-300.0, 0.5, false, 2.0]]
const PEER_FEET := Vector2(52, 96)
## The rat rising: [from second, body, head, head's turn].
const RAT8_POSES := [[0.0, "p8_sit", "p8_head", 12.0], [1.0, "p8_sit", "p8_head", -6.0], [1.6, "p8_rise0", "p8_head", -16.0],
	[2.2, "p8_rise1", "p8_head_open", -26.0]]
const LEAD_NECK := Vector2(62, 26)
const LEAD_FEET := Vector2(52, 120)
const HEAD_PIVOT := Vector2(10, 62)
const HEAD_S := 0.82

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
var _line_forced := false
var _shown_chars := 0
var _laid_plate := -1
var _laid_width := 0.0
var _laid_lines: Array[Dictionary] = []
var _laid_chars := 0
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
	# Looked up, not named: the quick checks load this script without the autoloads.
	var settings: Node = get_node_or_null("/root/Settings")
	if settings != null and settings.get("story_seen") != null and not bool(settings.get("story_seen")):
		settings.call("set_value", "story_seen", true)
	_go_to(0)


## 720 units to the screen's height, x = 0 at its middle; a change of scale of more
## than a fifth prints the plates again.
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
## The pieces of plate `n`: [piece, scale on the page].
func _pieces(n: int) -> Array:
	match n:
		0:
			return [["p1_sky", 1.0], ["p1_star0", 1.0], ["p1_star1", 1.0], ["p1_star2", 1.0]]
		1:
			return [["p2_forge", 1.0], ["p2_sparks0", 1.0], ["p2_sparks1", 1.0], ["p2_sparks2", 1.0]]
		2:
			return [["p3_glory", 1.0], ["p3_light0", 1.0], ["p3_light1", 1.0], ["p3_light2", 1.0],
				["p3_king0", 1.5], ["p3_king1", 1.5], ["p3_king_far", 1.02], ["p3_king_right", 1.26]]
		3:
			return [["p4_ash", 1.0], ["p4_embers0", 1.0], ["p4_embers1", 1.0], ["p4_embers2", 1.0]]
		4:
			return [["p5_moon", 1.0], ["p5_king", KING5], ["p5_crow0", CROW5_S * 1.06], ["p5_crow1", CROW5_S * 1.06]]
		5:
			return [["p6_dawn", 1.0], ["p6_crow0", 1.0], ["p6_crow1", 1.0], ["p6_crow2", 1.0]]
		6:
			return [["p7_ground", 1.0], ["p7_near", 1.0], ["p7_crown", 1.0], ["p7_crown_bare", 1.0], ["p7_stone_fly", 1.0],
				["p7_stone", 1.4], ["p7_body0", RAT7_S], ["p7_body1", RAT7_S], ["p7_head_shut", RAT7_S * HEAD_S],
				["p7_head_bite", RAT7_S * HEAD_S], ["p7_head_gulp", RAT7_S * HEAD_S]]
		_:
			return [["p8_moon", 1.0], ["p8_ridge", 1.0], ["p8_kin", 0.78], ["p8_sit", RAT8_S], ["p8_rise0", RAT8_S],
				["p8_rise1", RAT8_S], ["p8_head", RAT8_S * HEAD_S], ["p8_head_open", RAT8_S * HEAD_S]]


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
	_line_forced = false
	_shown_chars = 0
	_laid_plate = -1
	_age = 0.0
	step = 0
	page.modulate.a = 0.0
	_bake(n)
	if _tex.has(n):
		_begin()
	page.queue_redraw()


func _begin() -> void:
	_phase = "in"
	_age = 0.0
	step = 0
	_acc = 0.0
	_line_forced = false
	_ensure_line_layout()
	_update_reveal()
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
		_update_reveal()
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


## First press during the line reveal shows the whole line at once;
## the next press (or a press once revealed) goes on to the next plate.
func advance() -> void:
	if done or _phase == "out" or _phase == "wait" or plate >= LINES.size():
		return
	if _age < QUIET:
		return
	_ensure_line_layout()
	if not _line_revealed():
		_line_forced = true
		_shown_chars = _laid_chars
		_line_alpha = 1.0
		page.queue_redraw()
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
	page.queue_redraw()
	var after: String = str(get_tree().root.get_meta(AFTER, "round"))
	if get_tree().root.has_meta(AFTER):
		get_tree().root.remove_meta(AFTER)
	var to_title := after == "title"
	var run: Node = get_node("/root/Run")    # looked up, not named (see _ready)
	var path: String = TITLE if to_title else str(run.get("config").get("round_scene"))
	var t := get_node_or_null("/root/Transition")
	while t != null and bool(t.call("is_busy")):
		await get_tree().process_frame
	run.call("go", path, not to_title)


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


## The piece's point `pivot` (its own units) lands on page point `at`.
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
			_draw_kneel()
		3:
			_draw_ash()
		4:
			_draw_hanged()
		5:
			_draw_crows()
		6:
			_draw_fall()
		7:
			_draw_rise()
	page.draw_set_transform(Vector2.ZERO)
	_draw_line(UiKit.body_font())


# ---------------------------------------------------------------------- line reveal & marks
## Splits `raw` into [{text, heavy}] runs. Text between matching `*...*` pairs
## is marked heavy; an unmatched `*` stays literal.
static func parse_marked(raw: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var i := 0
	var n := raw.length()
	var plain := ""
	while i < n:
		if raw[i] == "*":
			var close := raw.find("*", i + 1)
			var nl := raw.find("\n", i + 1)
			if close > i + 1 and (nl == -1 or close < nl):
				if plain != "":
					out.append({"text": plain, "heavy": false})
					plain = ""
				out.append({"text": raw.substr(i + 1, close - i - 1), "heavy": true})
				i = close + 1
				continue
		plain += raw[i]
		i += 1
	if plain != "":
		out.append({"text": plain, "heavy": false})
	return out


static func _join_words(words: Array[Dictionary], from_i: int, to_i: int, font: Font, font_size: int) -> Dictionary:
	var plain := ""
	var heavy := PackedByteArray()
	for i in range(from_i, to_i):
		if i > from_i:
			plain += " "
			heavy.append(0)
		var w: Dictionary = words[i]
		plain += w["text"] as String
		heavy.append_array(w["heavy"] as PackedByteArray)
	var width := font.get_string_size(plain, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x if plain != "" else 0.0
	return {"plain": plain, "heavy": heavy, "width": width}


## Wraps `raw` (with `*heavy*` marks and optional `\n` breaks) into centred lines
## fitting `max_width`, preferring balanced two-line splits when wrapping.
static func layout_lines(raw: String, font: Font, font_size: int, max_width: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for para: String in raw.split("\n"):
		var runs := parse_marked(para)
		var words: Array[Dictionary] = []
		var cur_text := ""
		var cur_heavy := PackedByteArray()
		for run: Dictionary in runs:
			var text: String = run["text"]
			var is_heavy := 1 if bool(run["heavy"]) else 0
			for ci in text.length():
				var ch := text[ci]
				if ch == " ":
					if cur_text != "":
						words.append({"text": cur_text, "heavy": cur_heavy})
						cur_text = ""
						cur_heavy = PackedByteArray()
				else:
					cur_text += ch
					cur_heavy.append(is_heavy)
		if cur_text != "":
			words.append({"text": cur_text, "heavy": cur_heavy})
		if words.is_empty():
			continue
		var whole := _join_words(words, 0, words.size(), font, font_size)
		if float(whole["width"]) <= max_width or words.size() == 1:
			result.append(whole)
			continue
		# Prefer a balanced two-line break when the paragraph fits in two lines.
		var best_split := -1
		var best_max := INF
		var best_a: Dictionary = {}
		var best_b: Dictionary = {}
		for sp in range(1, words.size()):
			var a := _join_words(words, 0, sp, font, font_size)
			var b := _join_words(words, sp, words.size(), font, font_size)
			var top_w := maxf(float(a["width"]), float(b["width"]))
			if top_w <= max_width and top_w < best_max:
				best_max = top_w
				best_split = sp
				best_a = a
				best_b = b
		if best_split > 0:
			result.append(best_a)
			result.append(best_b)
			continue
		# Fallback greedy wrap for longer passages.
		var start := 0
		while start < words.size():
			var end := start + 1
			var best := _join_words(words, start, end, font, font_size)
			while end < words.size():
				var cand := _join_words(words, start, end + 1, font, font_size)
				if float(cand["width"]) > max_width:
					break
				best = cand
				end += 1
			result.append(best)
			start = end
	return result


func _ensure_line_layout() -> void:
	if plate < 0 or plate >= LINES.size():
		_laid_lines.clear()
		_laid_chars = 0
		_laid_plate = plate
		return
	var max_w := minf(LINE_MAX_W, maxf(240.0, half * 2.0 - 120.0))
	if _laid_plate == plate and is_equal_approx(_laid_width, max_w):
		return
	_laid_plate = plate
	_laid_width = max_w
	_laid_lines = layout_lines(LINES[plate], UiKit.body_font(), LINE_SIZE, max_w)
	_laid_chars = 0
	for line: Dictionary in _laid_lines:
		_laid_chars += (line["plain"] as String).length()


func _reveal_duration() -> float:
	return clampf(float(maxi(1, _laid_chars)) / CHAR_RATE, REVEAL_MIN, REVEAL_MAX)


func _line_revealed() -> bool:
	return reduced or _line_forced or _laid_chars == 0 or _shown_chars >= _laid_chars


func _update_reveal() -> void:
	_ensure_line_layout()
	if reduced or _line_forced:
		_shown_chars = _laid_chars
		_line_alpha = 1.0
		return
	var elapsed := _age - LINE_WAIT
	if elapsed <= 0.0:
		_shown_chars = 0
		_line_alpha = 0.0
		return
	var frac := clampf(elapsed / _reveal_duration(), 0.0, 1.0)
	_shown_chars = clampi(ceili(frac * float(_laid_chars)), 0, _laid_chars)
	_line_alpha = 1.0


func _draw_line(font: Font) -> void:
	_ensure_line_layout()
	if _laid_lines.is_empty() or _shown_chars <= 0 or _line_alpha <= 0.0:
		return
	var remaining := _shown_chars
	var count := _laid_lines.size()
	var bone := Color(MenuArt.BONE_COLOR, _line_alpha)
	var red := Color(MenuArt.RED_COLOR, _line_alpha)
	var global_ci := 0
	for li in count:
		if remaining <= 0:
			break
		var line: Dictionary = _laid_lines[li]
		var plain: String = line["plain"]
		var heavy: PackedByteArray = line["heavy"]
		var line_w: float = line["width"]
		var base_y := LINE_Y - float(count - 1) * LINE_GAP * 0.5 + float(li) * LINE_GAP
		var start_x := -line_w * 0.5
		var vis_len := mini(plain.length(), remaining)
		remaining -= plain.length()
		var ci := 0
		while ci < vis_len:
			if heavy[ci] == 1:
				var ch := plain.substr(ci, 1)
				var x := start_x + (font.get_string_size(plain.substr(0, ci), HORIZONTAL_ALIGNMENT_LEFT, -1, LINE_SIZE).x if ci > 0 else 0.0)
				var off := Vector2.ZERO if reduced else SHIVER[posmod(step + (global_ci + ci) * 3 + plate * 5, SHIVER.size())]
				page.draw_string(font, Vector2(x, base_y) + off, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, LINE_SIZE, red)
				ci += 1
			else:
				var run_start := ci
				while ci < vis_len and heavy[ci] == 0:
					ci += 1
				var seg := plain.substr(run_start, ci - run_start)
				var x := start_x + (font.get_string_size(plain.substr(0, run_start), HORIZONTAL_ALIGNMENT_LEFT, -1, LINE_SIZE).x if run_start > 0 else 0.0)
				page.draw_string(font, Vector2(x, base_y), seg, HORIZONTAL_ALIGNMENT_LEFT, -1, LINE_SIZE, bone)
		global_ci += plain.length()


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


func _draw_kneel() -> void:
	_put("p3_glory", Vector2.ZERO)
	_put("p3_light%d" % _boil(3), MON3)
	var bow := 1 if reduced or _t() >= BOW3 else 0
	var names := ["p3_king%d" % bow, "p3_king_far", "p3_king_right"]
	for i in KINGS3.size():
		var k: Array = KINGS3[i]
		_put(names[i], k[0], float(k[1]), 0.0, k[2])


func _draw_ash() -> void:
	_put("p4_ash", Vector2.ZERO)
	_put("p4_embers%d" % _boil(3), Vector2.ZERO)


func _sway() -> float:
	return 0.0 if reduced else float(SWAY[(step / 3) % SWAY.size()])


func _draw_hanged() -> void:
	_put("p5_moon", Vector2.ZERO)
	_put("p5_king", ROPE5, KING5, _sway())
	for i in PERCH5.size():
		var p: Array = PERCH5[i]
		var caw := not reduced and (step + i * 29) % 40 < 4
		_put("p5_crow1" if caw else "p5_crow0", Vector2(p[0], p[1]), float(p[2]) * CROW5_S, 0.0, p[3], Vector2(0.0, 26.0))


## The crow at his eye: in, its beak in the socket; back, the red thread drawn out;
## further back, wings half up. Held on the thread with reduced motion.
func _draw_crows() -> void:
	_put("p6_dawn", Vector2.ZERO)
	var k := 1
	if not reduced:
		var c := step % 16
		k = 0 if c < 4 else (1 if c < 12 else 2)
	_put("p6_crow%d" % k, Vector2.ZERO)


func _draw_fall() -> void:
	var t := _t()
	_put("p7_ground", Vector2.ZERO)
	var e := 1.0 if reduced else clampf((t - float(CROWN7_FALL[0])) / float(CROWN7_FALL[1]), 0.0, 1.0)
	var landed := 9.0 if reduced else t - float(CROWN7_FALL[0]) - float(CROWN7_FALL[1])
	var stone_fly := false
	var stone_at := Vector2.ZERO
	var stone_turn := 0.0
	if e < 1.0:
		var at := Vector2(lerpf(CROWN7_FROM.x, CROWN7.x, e), lerpf(CROWN7_FROM.y, CROWN7.y, e * e))
		_put("p7_crown", at, 1.0, lerpf(-150.0, CROWN7_ROT, e))
	else:
		var bounce: float = [10.0, 14.0, 8.0, 0.0][mini(3, int(landed * 12.0))]
		_put("p7_crown_bare", CROWN7 - Vector2(0.0, bounce), 1.0, CROWN7_ROT - bounce * 0.6)
		if landed < STONE7_FLY:
			# out of the socket and down into the grass at the rat's feet, on an arc
			var s: Vector2 = StoryCuts.SOCKET7
			var v := Vector2((STONE7.x - s.x) / STONE7_FLY, (STONE7.y - s.y - 0.5 * STONE7_G * STONE7_FLY * STONE7_FLY) / STONE7_FLY)
			stone_at = s + v * landed + Vector2(0.0, 0.5 * STONE7_G * landed * landed)
			stone_turn = rad_to_deg(Vector2(v.x, v.y + STONE7_G * landed).angle()) + 180.0
			stone_fly = true
	_put("p7_near", Vector2(0.0, CROWN7.y))
	if stone_fly:
		_put("p7_stone_fly", stone_at, 1.0, stone_turn)
	var body := "p7_body1" if not reduced and (step / 7) % 2 == 1 else "p7_body0"
	_put(body, RAT7, RAT7_S, 0.0, false, LEAD_FEET)
	var pose: Array = RAT7_POSES[0]
	for p: Array in RAT7_POSES:
		if t >= float(p[0]):
			pose = p
	if reduced and t < float(RAT7_POSES[1][0]):
		pose = RAT7_POSES[1]
	var neck := RAT7 + (LEAD_NECK - LEAD_FEET) * RAT7_S
	var turn := float(pose[2])
	if not reduced:
		turn += [0.0, 1.0, 0.0, -1.0][(step / 3) % 4]
	if pose[1] == "p7_head_shut" and landed >= STONE7_FLY:
		_put("p7_stone", STONE7, 1.4)
	_put(pose[1], neck, RAT7_S * HEAD_S, turn, false, HEAD_PIVOT)


func _ridge8(x: float) -> float:
	return RIDGE8 + 10.0 * sin(x * 0.009 + 2.2) + 6.0 * sin(x * 0.027 + 0.4)


func _draw_rise() -> void:
	var t := _t()
	_put("p8_moon", Vector2.ZERO)
	# its kin come up over the ridge behind it, one by one
	for r: Array in RATS8:
		var since := 9.0 if reduced else t - float(r[3])
		if since < 0.0:
			continue
		var up: float = [30.0, 14.0, 4.0, 0.0][mini(3, int(since * 6.0))]
		_put("p8_kin", Vector2(r[0], _ridge8(r[0]) + up + 8.0), float(r[1]), 0.0, r[2], PEER_FEET)
	_put("p8_ridge", Vector2.ZERO)
	var pose: Array = RAT8_POSES[RAT8_POSES.size() - 1] if reduced else RAT8_POSES[0]
	if not reduced:
		for p: Array in RAT8_POSES:
			if t >= float(p[0]):
				pose = p
	var neck: Vector2 = RAT8 + (StoryCuts.NECK[pose[1]] - LEAD_FEET) * RAT8_S
	_put(pose[1], RAT8, RAT8_S, 0.0, false, LEAD_FEET)
	_put(pose[2], neck, RAT8_S * HEAD_S, float(pose[3]), false, HEAD_PIVOT)
