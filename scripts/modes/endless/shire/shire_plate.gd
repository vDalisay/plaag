extends Control
## The plate that rises when the Lead Rat comes near a threshold on the Shire
## (docs/plan/shire.md, step 7): a bone window like the Perk cards' (the picker's
## item leaf, picker_emblems.gd), the place's name cut under it and one line: an
## Area's step on the road and the best time survived there; in the window the
## stamps of its Exterminators' heads (woodcut.gd STAMPS), as they are on the boss
## bar. The Nest shows the Bones held, the Starstone the Telling. Under the card,
## in plain grey type, the one verb: hold Surge.
##
## It rises from under the screen's foot in a few drawings (twelve a second) and
## sinks the same way; while the Colony gnaws it jolts with each bite. Reduced
## motion puts it up and takes it down in one drawing, and it does not jolt.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")

## The card's height against the screen's, its margin from the right and foot.
const HEIGHT := 0.36
const MARGIN := 0.035
const FPS := 12.0
const RISE := 4               # drawings to rise or sink
const HINT := "hold Surge to gnaw through"
const ROMAN := ["I", "II", "III", "IV", "V", "VI"]

var shown := ""               # the place whose plate is up (or rising)
var _want := ""
var _up := 0.0                # 0 down .. RISE up, in drawings
var _clock := 0.0
var _jolt := 0
var _tex := {}                # place -> ImageTexture
var _px := 0.0
var _card: Node2D
var _reduced := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reduced = UiKit.reduce_motion()
	_card = Node2D.new()
	_card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_card.draw.connect(_draw_card)
	add_child(_card)
	resized.connect(_print_all)
	_print_all.call_deferred()


## The plate for `id` ("" for none) is wanted.
func want(id: String) -> void:
	_want = id


## A bite landed while gnawing: the card jolts.
func bite() -> void:
	if not _reduced:
		_jolt = 2


func _process(delta: float) -> void:
	_clock += delta
	var step := 1.0 / FPS
	while _clock >= step:
		_clock -= step
		_tick()
	_card.position = _home() + Vector2(0.0, _drop())
	if _jolt > 0:
		_card.position += Vector2(3.0 if _jolt % 2 == 0 else -2.0, 4.0) * (size.y / 1080.0)


func _tick() -> void:
	if _jolt > 0:
		_jolt -= 1
	var full := 1.0 if _reduced else float(RISE)
	if _want != shown:
		if _up > 0.0:
			_up = maxf(0.0, _up - (full if _reduced else 1.0))
		else:
			shown = _want
	elif shown != "" and _up < full:
		_up = minf(full, _up + (full if _reduced else 1.0))
	visible = shown != "" and _up > 0.0
	_card.queue_redraw()


func is_up() -> bool:
	return shown != "" and _up >= (1.0 if _reduced else float(RISE))


func _card_size() -> Vector2:
	var box := Emblems.LEAF_BOX.size
	var h := size.y * HEIGHT
	return Vector2(box.x * h / box.y, h)


func _home() -> Vector2:
	var cs := _card_size()
	# Room under it for the verb.
	return Vector2(size.x - cs.x - size.y * MARGIN, size.y - cs.y - size.y * MARGIN - _hint_px() * 2.2)


## How far under its home the card stands, for the drawing it is on.
func _drop() -> float:
	var full := 1.0 if _reduced else float(RISE)
	var k := clampf(_up / full, 0.0, 1.0)
	var eased := 1.0 - pow(1.0 - k, 2.0)
	return (1.0 - eased) * (_card_size().y + size.y * MARGIN * 2.0)


func _hint_px() -> int:
	return int(round(16.0 * size.y / 1080.0))


# ---------------------------------------------------------------- the prints
## What the plate of `id` says: [name, line, stamps].
static func words(id: String, run: Node) -> Array:
	if id == "nest":
		return ["The Nest", "%d Bones" % int(run.get("bones")), ["move_burrow"]]
	if id == "starstone":
		return ["The Starstone", "the Telling", ["pestilence"]]
	var best: Variant = (run.get("area_bests") as Dictionary).get(id)
	var best_text := "—" if best == null else "%d:%02d" % [int(best) / 60, int(best) % 60]
	var step := Areas.step_of(id)
	var heads: Array = []
	for kind: String in Areas.exterminators_of(id):
		if Woodcut.STAMPS.has(kind):
			heads.append(kind)
	return [Areas.name_of(id), "Step %s   Best %s" % [ROMAN[clampi(step, 0, ROMAN.size() - 1)], best_text], heads]


func _print_all() -> void:
	if size.y <= 0.0:
		return
	var px := _card_size().y / Emblems.LEAF_BOX.size.y
	if absf(px - _px) < 0.01:
		return
	_px = px
	_tex.clear()
	for id: String in Land.places():
		var w := words(id, Run)
		Emblems.prime(str(w[0]) + str(w[1]))
		var svg := Emblems.item_leaf_svg(str(w[0]), str(w[1]), hash(id))
		_tex[id] = ImageTexture.create_from_image(Emblems.image(svg, px))
	_card.queue_redraw()


## Prints the plate of `id` again (the Bones changed, a best was kept).
func refresh(id: String) -> void:
	if _px <= 0.0:
		return
	var w := words(id, Run)
	Emblems.prime(str(w[0]) + str(w[1]))
	_tex[id] = ImageTexture.create_from_image(Emblems.image(Emblems.item_leaf_svg(str(w[0]), str(w[1]), hash(id)), _px))


func _draw_card() -> void:
	if shown == "" or not _tex.has(shown):
		return
	var tex: Texture2D = _tex[shown]
	var cs := _card_size()
	var u := cs.y / Emblems.LEAF_BOX.size.y          # screen pixels a leaf unit
	_card.draw_texture_rect(tex, Rect2(Vector2.ZERO, cs), false)
	# The stamps in the window (leaf units: the window's middle at WINDOW).
	var heads: Array = words(shown, Run)[2]
	var n := heads.size()
	if n > 0:
		var cols := mini(n, 2)
		var rows := int(ceil(float(n) / cols))
		var s := minf(2.6, minf(196.0 / (cols * 46.0), 196.0 / (rows * 42.0)))
		var origin := -Emblems.LEAF_BOX.position + Emblems.WINDOW
		for k in n:
			var r := k / cols
			var in_row := mini(cols, n - r * cols)
			var c := k % cols
			var box: Vector2 = Woodcut.size(heads[k])
			var mid := origin + Vector2((float(c) - (in_row - 1) * 0.5) * 46.0 * s, (float(r) - (rows - 1) * 0.5) * 42.0 * s)
			Woodcut.draw(_card, heads[k], (mid - box * s * 0.5) * u, s * u)
	# The verb, plain and grey, under the card.
	var font := UiKit.body_font()
	var fs := _hint_px()
	var tw := font.get_string_size(HINT, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_card.draw_string(font, Vector2(cs.x * 0.5 - tw * 0.5, cs.y + fs * 1.5), HINT, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MenuArt.GREY_COLOR)
