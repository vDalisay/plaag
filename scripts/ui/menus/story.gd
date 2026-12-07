## The Telling (scenes/ui/story.tscn): follow the stone. One camera stays on the
## Starstone, which holds one place on the screen (StoryCuts.STONE_AT, a little above
## the middle) at one size, while the world changes round it in hard match cuts, never
## fades. The cold open is three beats: the star falls, burning; the crown lands in the
## mud; a lean rat bites down on the stone and its eye takes the red. Earned beats slot
## in between in story order, each once its milestone is met in a run (Run.telling):
## the stone set in the crown, the kings kneeling, the King before his daughter's
## burning land, the rope, the crows. First Play shows what is earned then (the cold
## open alone on a new save); "The Starstone" on the title tells it again with every
## beat earned since.
##
## The beats are cut by docs/work/menus/telling/src/telling.py (story_cuts.gd): each a
## list of drawings, a twelfth of a second apart, of pieces laid out from the stone;
## they are poses, never tweens. The pieces are printed here on the worker pool at the
## window's scale, the next beat while this one plays. Reduced motion holds each beat
## on its telling drawing and cuts hard all the same.
##
## Words come on three beats only, never saying what the picture shows (LINES).
##
## Input: a press (accept, a click, a key, a pad button) goes on: it shows a line still
## coming whole, else cuts to the next beat. Holding it SKIP_HOLD seconds skips the
## rest, a small red claw cut growing at the foot while it is held; cancel (ESC) skips
## the rest at once. Presses in a beat's first moments are ignored so one press does
## not skip two.
##
## Where it goes after: the root's meta "story_after" ("round", the default, or
## "title"); the title sets it. Settings.story_seen is set when it starts.
extends Control

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
## Loaded here so the worker threads find it cached.
const StoryCuts := preload("res://scripts/ui/menus/story_cuts.gd")
const TITLE := "res://scenes/ui/title.tscn"
const AFTER := &"story_after"

## The words, by beat.
const LINES := {
	"daughter": "His daughter would *not*.",
	"mud": "A king *fell*.",
	"bite": "The stone wanted a *king*.",
}
const LINE_Y := 676.0
const LINE_GAP := 32.0
const LINE_MAX_W := 860.0
const LINE_SIZE := 24
const STEP := 1.0 / 12.0
## Seconds into a beat before its line begins to come.
const LINE_WAIT := 0.6
## A beat with words stands on its last drawing until its line has been out this long.
const LINE_READ := 2.0
const CHAR_RATE := 20.0
const REVEAL_MIN := 0.65
const REVEAL_MAX := 1.90
## How much a heavy letter is thickened (an outline in its own red, no halo).
const HEAVY_WEIGHT := 3
## Posed 12-FPS shiver offsets for heavy (*marked*) letters; never tweened.
const SHIVER: Array[Vector2] = [
	Vector2(-1.0, -0.5), Vector2(0.5, 1.0), Vector2(1.0, -1.0), Vector2(-0.5, 0.5),
	Vector2(1.0, 0.5), Vector2(-1.0, 0.0), Vector2(0.0, -1.0), Vector2(0.5, 1.0),
]
## Every beat stands on its last drawing this long before the cut.
const TAIL := 0.45
## The last beat stands this much longer before the Telling ends.
const END_HOLD := 1.4
const QUIET := 0.35
const SKIP_HOLD := 0.7
## A piece is printed at no more pixels than this (the widest worlds come out a little
## soft on the largest screens rather than taking hundreds of megabytes).
const MAX_PIXELS := 6.5e6

## The beats being told, in story order (beats_for).
var beats: Array = []
## The beat on the page; -1 before the first is printed.
var index := -1
var reduced := false
## Drawings into the beat.
var step := 0
var done := false

var page: Node2D
var mark: Node2D           # the hold's claw, over the page
var half := 640.0
var _tex := {}             # beat index -> {piece: texture}
var _baking := {}          # beat index -> true while it prints
var _want := 0             # the beat to cut to once it is printed
var _px := 0.0
var _acc := 0.0
var _age := 0.0            # seconds into the beat on the page
var _line_alpha := 0.0
var _line_forced := false
var _shown_chars := 0
var _laid_beat := -1
var _laid_width := 0.0
var _laid_lines: Array[Dictionary] = []
var _laid_chars := 0
var _held := -1.0          # seconds a press has been held, -1 none
var _relayout := 0.0


## The beats told for the earned ones `earned` (Run.telling): the cold open's always,
## each earned one in its place in the story.
static func beats_for(earned: Array) -> Array:
	var out := []
	for b: String in StoryCuts.ORDER:
		if b in StoryCuts.COLD or b in earned:
			out.append(b)
	return out


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	reduced = UiKit.reduce_motion()
	page = Node2D.new()
	page.name = "Page"
	page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	page.draw.connect(_draw_page)
	add_child(page)
	mark = Node2D.new()
	mark.name = "Hold"
	mark.draw.connect(_draw_hold)
	add_child(mark)
	# Looked up, not named: the quick checks load this script without the autoloads.
	var run: Node = get_node_or_null("/root/Run")
	if beats.is_empty():
		beats = beats_for(run.get("telling") if run != null and run.get("telling") is Array else [])
	# a frame for the page to take the window's size before anything prints
	await get_tree().process_frame
	_lay_out()
	resized.connect(func() -> void: _relayout = 0.25)
	var settings: Node = get_node_or_null("/root/Settings")
	if settings != null and settings.get("story_seen") != null and not bool(settings.get("story_seen")):
		settings.call("set_value", "story_seen", true)
	_want = 0
	_bake(0)


## 720 units to the screen's height, x = 0 at its middle; a change of scale of more
## than a fifth prints the beats again.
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
		if index >= 0:
			_bake(index)
			_want = index
		_bake(_want)
	_px = ps
	page.queue_redraw()


## The black page, there from the first frame.
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MenuArt.INK_COLOR)


# ---------------------------------------------------------------------- printing
func _beat(n: int) -> Dictionary:
	return StoryCuts.BEATS[beats[n]] if n >= 0 and n < beats.size() else {}


func _bake(n: int) -> void:
	if n < 0 or n >= beats.size() or _tex.has(n) or _baking.has(n) or not is_inside_tree():
		return
	_baking[n] = true
	var ps := Woodcut.pixel_scale(page)
	var jobs: Array = []
	for p: Array in _beat(n)["pieces"]:
		var b := MenuArt.box(p[0])
		var px := ps * float(p[1])
		px = minf(px, sqrt(MAX_PIXELS / maxf(1.0, b.size.x * b.size.y)))
		var small := b.size.x * b.size.y * px * px < 1.5e6
		jobs.append([p[0], p[0], px, 0, small])
	MenuArt.bake(self, jobs, func(out: Dictionary) -> void:
		_baking.erase(n)
		if n < _want - 1 or done:
			return
		_tex[n] = out)


func ready_art() -> bool:
	return index >= 0 and _tex.has(index)


# ---------------------------------------------------------------------- the beats
## Cuts to beat `n` (a hard cut on the next frame it is printed); past the last, ends.
func _go_to(n: int) -> void:
	_want = n
	if n >= beats.size():
		_finish()
		return
	_bake(n)


func _cut() -> void:
	for k: int in _tex.keys():
		if k < _want:
			_tex.erase(k)
	index = _want
	_age = 0.0
	_acc = 0.0
	step = 0
	_line_forced = false
	_shown_chars = 0
	_line_alpha = 0.0
	_laid_beat = -1
	_ensure_line_layout()
	_update_reveal()
	_bake(index + 1)
	page.queue_redraw()


## Seconds the beat on the page lasts, its last drawing's stand included.
func _beat_time() -> float:
	var b := _beat(index)
	if b.is_empty():
		return 0.0
	var t := float(b["frames"].size()) * STEP + TAIL
	if LINES.has(beats[index]):
		_ensure_line_layout()
		t = maxf(t, LINE_WAIT + _reveal_duration() + LINE_READ)
	if index == beats.size() - 1:
		t += END_HOLD
	return t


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
	if done:
		return
	if _want != index and _want < beats.size() and _tex.has(_want):
		_cut()
		return
	if index < 0:
		return
	_age += delta
	_acc += delta
	var frames: int = _beat(index)["frames"].size()
	while _acc >= STEP:
		_acc -= STEP
		if step < frames - 1:
			step += 1
	_update_reveal()
	if _want == index and _age >= _beat_time():
		_go_to(index + 1)
	page.queue_redraw()


## Goes on: a line still coming is shown whole; else the cut to the next beat.
func advance() -> void:
	if done or index < 0 or _want != index:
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
	_go_to(index + 1)


## The rest is skipped: straight on to where the telling leads.
func skip() -> void:
	if done:
		return
	_finish()


func _finish() -> void:
	if done:
		return
	done = true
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
## The drawing on the page: the beat's telling drawing held with reduced motion.
func drawing() -> int:
	var b := _beat(index)
	if b.is_empty():
		return 0
	return int(b["hold"]) if reduced else mini(step, b["frames"].size() - 1)


func _draw_page() -> void:
	if done or index < 0 or not _tex.has(index):
		return
	var tex: Dictionary = _tex[index]
	var at0: Vector2 = StoryCuts.STONE_AT
	for e: Array in _beat(index)["frames"][drawing()]:
		var key: String = e[0]
		if not tex.has(key):
			continue
		var s := float(e[3])
		var b := MenuArt.box(key)
		page.draw_set_transform(at0 + Vector2(e[1], e[2]), deg_to_rad(float(e[4])), Vector2(-s if e[5] else s, s))
		page.draw_texture_rect(tex[key], b, false)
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
	if index < 0 or index >= beats.size() or not LINES.has(beats[index]):
		_laid_lines.clear()
		_laid_chars = 0
		_laid_beat = index
		return
	var max_w := minf(LINE_MAX_W, maxf(240.0, half * 2.0 - 120.0))
	if _laid_beat == index and is_equal_approx(_laid_width, max_w):
		return
	_laid_beat = index
	_laid_width = max_w
	_laid_lines = layout_lines(LINES[beats[index]], UiKit.body_font(), LINE_SIZE, max_w)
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
	if _laid_lines.is_empty():
		return
	var count := _laid_lines.size()
	# the block is cleared where the words will be cut, from the beat's first drawing,
	# so no hatching runs through a letter
	var widest := 0.0
	for line: Dictionary in _laid_lines:
		widest = maxf(widest, float(line["width"]))
	var top := LINE_Y - float(count - 1) * LINE_GAP * 0.5 - float(LINE_SIZE) - 12.0
	var bottom := LINE_Y + float(count - 1) * LINE_GAP * 0.5 + 14.0
	page.draw_rect(Rect2(-widest * 0.5 - 30.0, top, widest + 60.0, bottom - top), MenuArt.INK_COLOR)
	if _shown_chars <= 0 or _line_alpha <= 0.0:
		return
	var remaining := _shown_chars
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
				var off := Vector2.ZERO if reduced else SHIVER[posmod(step + (global_ci + ci) * 3 + index * 5, SHIVER.size())]
				# heavy: the letter thickened in its own red, so the dark red holds on the black
				page.draw_string_outline(font, Vector2(x, base_y) + off, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, LINE_SIZE, HEAVY_WEIGHT, red)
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
	MenuArt.claw(mark, Vector2(x, y), cuts)
