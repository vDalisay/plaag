## Right-edge notification card for Trophy and Find pickups (Exterminator,
## Journeyman, Elite, Anointed, Church Perk grants, all Finds, and Bones
## fallbacks). Sits inside HUD._root so it scales with Settings.hud_scale,
## stays clear of the upper-left health mark and lower-right Death Toll, draws
## above mode edge marks and toasts, and queues multiple drops one after another
## (shortening hold to HOLD_FAST when more than QUEUE_FAST_AT cards are waiting).
##
## Every drop is a leaf of the Perk picker (picker_emblems.gd), scaled down: a Perk
## its own; a Find or Bones the same cut block with its window bare, its existing
## UiIcons mark printed in ink in the window, its GLOSSARY name cut under it and one
## short line.
extends Control

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const RunClock := preload("res://scripts/game/run_clock.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

const MARGIN := 24.0
const TOP_MIN := 82.0
const BOTTOM_KEEP := 148.0
const PERK_WIDTH := 180.0
const ITEM_WIDTH := 164.0
const SLIDE_IN := 36.0
const SLIDE_OUT := 20.0
## Slow fade-in, hold, slow fade-out (~4.2 s total; ~2.7 s when >2 cards wait).
const FADE_IN := 0.55
const HOLD := 3.0
const HOLD_FAST := 1.5
const QUEUE_FAST_AT := 2
const FADE_OUT := 0.65
const TOTAL_TIME := FADE_IN + HOLD + FADE_OUT

## GLOSSARY names and one-line explanations for the eight Finds of Endless.
const FIND_INFO := {
	"knell": ["Knell", "Calls all Blight in the street to you."],
	"censer": ["Censer", "Sickens everyone in sight."],
	"hourglass": ["Hourglass", "Holds the town still for a few breaths."],
	"rind": ["Rind", "Closes a wound."],
	"tithe_purse": ["Tithe Purse", "Pays a purse of Bones."],
	"plague_cart": ["Plague Cart", "Brings Pups to the Colony."],
	"black_candle": ["Black Candle", "Doubles Blight taken for a while."],
	"rat_bell": ["Rat Bell", "Sends the Colony into a harder Surge."],
}

var _queue: Array[Dictionary] = []
var _current: Dictionary = {}
var _age := 0.0
var _hold := HOLD
var _tex: ImageTexture
var _task := -1
var _image: Image


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	z_index = 10
	resized.connect(_on_resized)


func _on_resized() -> void:
	if not _current.is_empty():
		queue_redraw()


func _exit_tree() -> void:
	_wait_task()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_wait_task()


func is_showing() -> bool:
	return not _current.is_empty()


func queued_count() -> int:
	return _queue.size()


func current_kind() -> String:
	return String(_current.get("kind", ""))


func current_hold() -> float:
	return _hold


func current_total_time() -> float:
	return FADE_IN + _hold + FADE_OUT


func clear() -> void:
	_wait_task()
	_queue.clear()
	_current.clear()
	_tex = null
	_age = 0.0
	_hold = HOLD
	self_modulate.a = 0.0
	queue_redraw()


## Queues a Perk drop card (scaled-down Picker leaf).
func show_perk(perk: PerkDef, have: int, recipes := {}, perks := {}, stacks := {}) -> void:
	if perk == null:
		return
	var prior := maxi(0, have - 1)
	var info := {
		"perk": perk,
		"have": prior,
		"need": perk.max_stacks,
		"partner": null,
		"partner_have": 0,
		"partner_need": 0,
		"awakens": "",
	}
	# The recipe this stack woke, else the one it is nearest to (stacks before it).
	var before := stacks.duplicate()
	before[perk.id] = prior
	var recipe := PerkDef.recipe_in(recipes, perk.id, before)
	if recipe != null:
		var base := recipe.id == perk.id
		var other_id: String = recipe.partner if base else recipe.id
		if perks.has(other_id):
			var other: PerkDef = perks[other_id]
			info["need"] = recipe.max_stacks if base else 1
			info["have"] = mini(prior, int(info["need"]))
			info["partner"] = other
			info["partner_need"] = 1 if base else recipe.max_stacks
			info["partner_have"] = mini(int(stacks.get(other.id, 0)), int(info["partner_need"]))
			if not recipe.awake(before) and recipe.awake(stacks):
				info["awakens"] = recipe.evolution
	_enqueue({
		"kind": "perk",
		"title": perk.title,
		"line": Emblems.short_text(perk),
		"cursed": perk.cursed,
		"rare": perk.rare,
		"info": info,
	})


## Queues a Find drop card using its existing UiIcons mark (`find_<kind>`).
func show_find(kind: String) -> void:
	var spec: Array = FIND_INFO.get(kind, [kind.capitalize(), ""])
	_enqueue({
		"kind": "find",
		"icon": "find_" + kind if UiIcons.KINDS.has("find_" + kind) else "skull",
		"title": String(spec[0]),
		"line": String(spec[1]),
	})


## Queues a Bones drop card (boss bounty or capped-Trophy fallback).
func show_bones(amount: int) -> void:
	if amount <= 0:
		return
	_enqueue({
		"kind": "bones",
		"icon": "bones",
		"title": "%d Bones" % amount,
		"line": "Spent in the Nest between Runs.",
	})


func _enqueue(item: Dictionary) -> void:
	_queue.append(item)
	if _current.is_empty():
		_start_next()
	elif _queue.size() > QUEUE_FAST_AT:
		for waiting: Dictionary in _queue:
			waiting["fast"] = true
		if _age < FADE_IN + _hold:
			_hold = minf(_hold, maxf(HOLD_FAST, _age - FADE_IN))


func _start_next() -> void:
	_wait_task()
	_tex = null
	_image = null
	_age = 0.0
	if _queue.is_empty():
		_current.clear()
		_hold = HOLD
		self_modulate.a = 0.0
		queue_redraw()
		return
	_current = _queue.pop_front()
	_hold = HOLD_FAST if bool(_current.get("fast", false)) or _queue.size() > QUEUE_FAST_AT else HOLD
	self_modulate.a = 0.0
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		var r := card_rect()
		var px := Woodcut.pixel_scale(self) * (r.size.x / Emblems.LEAF_BOX.size.x) * 1.25
		var svg_src := ""
		if _current.get("kind") == "perk":
			var info: Dictionary = _current["info"]
			var perk: PerkDef = info["perk"]
			Emblems.prime(perk.title + Emblems.short_text(perk) + String(info.get("awakens", "")))
			svg_src = Emblems.leaf_svg(info)
		else:
			var title := String(_current.get("title", ""))
			var line := String(_current.get("line", ""))
			Emblems.prime(title + line)
			svg_src = Emblems.item_leaf_svg(title, line, hash(String(_current.get("icon", ""))))
		_task = WorkerThreadPool.add_task(func() -> void: _image = Emblems.image(svg_src, px))
	queue_redraw()


func _wait_task() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_image = null


func _poll_task() -> void:
	if _task < 0 or not RunClock.task_done(_task):
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if _image != null:
		_tex = ImageTexture.create_from_image(_image)
		_image = null
		queue_redraw()


func _process(delta: float) -> void:
	if _current.is_empty():
		return
	_poll_task()
	if is_inside_tree() and get_tree().paused:
		return
	# Wait for the leaf raster before starting the fade-in clock.
	if _task >= 0 and DisplayServer.get_name() != "headless":
		return
	_age += minf(delta, 0.05)
	if _age >= FADE_IN + _hold + FADE_OUT:
		_start_next()
		return
	self_modulate.a = _current_alpha()
	queue_redraw()


func _current_alpha() -> float:
	if _current.is_empty():
		return 0.0
	if _age < FADE_IN:
		var u := clampf(_age / FADE_IN, 0.0, 1.0)
		return u * u * (3.0 - 2.0 * u)
	if _age > FADE_IN + _hold:
		var u := clampf((_age - FADE_IN - _hold) / FADE_OUT, 0.0, 1.0)
		return 1.0 - u * u * (3.0 - 2.0 * u)
	return 1.0


## Resting screen-space rect (in HUD._root coordinates) for `kind` ("perk", "find", "bones").
## Guaranteed clear of the upper-left health mark and lower-right Death Toll.
func card_rect(kind := "") -> Rect2:
	var k := kind if kind != "" else String(_current.get("kind", "find"))
	var view := size if size.x > 1.0 and size.y > 1.0 else Vector2(1280.0, 720.0)
	var max_h := maxf(120.0, view.y - TOP_MIN - BOTTOM_KEEP)
	# Every kind is a leaf; a Find's or Bones' a little smaller than a Perk's.
	var aspect := Emblems.LEAF_BOX.size.y / Emblems.LEAF_BOX.size.x
	var h := minf((PERK_WIDTH if k == "perk" else ITEM_WIDTH) * aspect, max_h)
	var w := h / aspect
	var y := clampf(96.0, TOP_MIN, maxf(TOP_MIN, view.y - BOTTOM_KEEP - h))
	var x := view.x - MARGIN - w
	return Rect2(Vector2(x, y), Vector2(w, h))


func _draw() -> void:
	if _current.is_empty():
		return
	var calm := UiKit.reduce_motion()
	var alpha := _current_alpha()
	if alpha <= 0.005:
		return
	var offset_x := 0.0
	if not calm:
		if _age < FADE_IN:
			var u := clampf(_age / FADE_IN, 0.0, 1.0)
			offset_x = pow(1.0 - u, 3.0) * SLIDE_IN
		elif _age > FADE_IN + _hold:
			var u := clampf((_age - FADE_IN - _hold) / FADE_OUT, 0.0, 1.0)
			offset_x = u * u * SLIDE_OUT
	var box := card_rect()
	box.position.x += offset_x
	if _current.get("kind") == "perk":
		_draw_perk_card(box)
	else:
		_draw_item_card(box)


func _draw_perk_card(box: Rect2) -> void:
	if _tex != null:
		draw_texture_rect(_tex, box, false)
		return
	# Fallback if texture is unavailable (e.g. headless): clean dark woodcut frame.
	_draw_frame(box, bool(_current.get("cursed", false)))
	_draw_caption(box, String(_current.get("title", "")), String(_current.get("line", "")), box.position.y + box.size.y * 0.48)


func _draw_item_card(box: Rect2) -> void:
	if _tex != null:
		draw_texture_rect(_tex, box, false)
		# Its mark in ink in the leaf's bare window.
		var k := box.size.x / Emblems.LEAF_BOX.size.x
		var mid := box.position + (Emblems.WINDOW - Emblems.LEAF_BOX.position) * k
		UiIcons.draw(self, String(_current.get("icon", "skull")), mid, 150.0 * k, Woodcut.INK_COLOR)
		return
	# Headless, or before the raster: the plain frame.
	_draw_frame(box, false)
	# Bone emblem window at the top of the card so every UiIcons mark keeps full contrast.
	var win_s := minf(box.size.x - 40.0, 74.0)
	var win := Rect2(Vector2(box.get_center().x - win_s * 0.5, box.position.y + 18.0), Vector2(win_s, win_s))
	draw_rect(win, Woodcut.BONE_COLOR)
	draw_rect(win.grow(2.0), Woodcut.BONE_COLOR, false, 2.0)
	UiIcons.draw(self, String(_current.get("icon", "skull")), win.get_center(), win_s * 0.72, Woodcut.INK_COLOR)
	_draw_caption(box, String(_current.get("title", "")), String(_current.get("line", "")), win.end.y + 26.0)


func _draw_frame(box: Rect2, cursed: bool) -> void:
	var bg := Color(MenuArt.RED_COLOR if cursed else MenuArt.INK_COLOR, 0.96)
	draw_rect(box.grow(2.5), MenuArt.BONE_COLOR)
	draw_rect(box, bg)
	draw_rect(box.grow(-4.0), Color(MenuArt.BONE_COLOR, 0.45), false, 1.5)


func _draw_caption(box: Rect2, title: String, line: String, y_start: float) -> void:
	var pad := 14.0
	var max_w := box.size.x - pad * 2.0
	var title_font := Emblems.title_font()
	var title_size := 20
	while title_size > 14 and title_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x > max_w:
		title_size -= 1
	draw_string(title_font, Vector2(box.position.x + pad, y_start), title, HORIZONTAL_ALIGNMENT_CENTER, max_w, title_size, MenuArt.BONE_COLOR)
	if line == "":
		return
	var body_font := UiKit.body_font()
	var body_size := 14
	var rows := _wrap_lines(body_font, line, body_size, max_w)
	var y := y_start + 22.0
	var col := Color("#d9c9a6")
	for row: String in rows:
		if y > box.end.y - 8.0:
			break
		draw_string(body_font, Vector2(box.position.x + pad, y), row, HORIZONTAL_ALIGNMENT_CENTER, max_w, body_size, col)
		y += float(body_size) + 4.0


static func _wrap_lines(font: Font, text: String, font_size: int, max_w: float) -> PackedStringArray:
	var words := text.split(" ", false)
	if words.is_empty():
		return PackedStringArray()
	var out := PackedStringArray()
	var cur := words[0]
	for i in range(1, words.size()):
		var next := cur + " " + words[i]
		if font.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_w:
			cur = next
		else:
			out.append(cur)
			cur = words[i]
	out.append(cur)
	return out
