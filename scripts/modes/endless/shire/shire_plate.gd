extends Control
## The plate that rises when the Lead Rat stands on a threshold's landmark on the
## Shire (docs/plan/shire.md, step 7): a bone window like the Perk cards' (the
## picker's item leaf, picker_emblems.gd), the place's name cut under it and one
## line: an Area's step on the road and the best time survived there; in the
## window the stamps of its Exterminators' heads (woodcut.gd STAMPS), as they are
## on the boss bar. The Nest shows the Bones held, the Starstone the Telling.
##
## Under the card, on a torn black band, the one verb with the key that does it:
## "Hold [Click] to enter" (the Surge binding, as the device last used shows it).
## While the Colony gnaws, our red runs along the band's foot as far as it is through.
##
## It slides in from the screen's left edge to stand at the left, its middle a little
## under the screen's (the user's ask of 2026-12-11: bigger, and from the left), in
## a few drawings (twelve a second) and goes out the same way; while the Colony gnaws
## it jolts with each bite. Reduced motion puts it up and takes it down in one
## drawing, and it does not jolt.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")

## The card's height against the screen's, and its margin from the left edge.
const HEIGHT := 0.46
const MARGIN := 0.045
const FPS := 12.0
const RISE := 4               # drawings to rise or sink
const VERB := ["Hold", "to enter"]
const ROMAN := ["I", "II", "III", "IV", "V", "VI"]

var shown := ""               # the place whose plate is up (or rising)
## How far the Colony is through the shown place's door (0..1), drawn a drawing late.
var gnawed := 0.0
var _want := ""
var _progress := 0.0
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


## How far through the door the Colony is (0..1).
func progress(v: float) -> void:
	_progress = clampf(v, 0.0, 1.0)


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
	_card.position = _home() - Vector2(_drop(), 0.0)
	if _jolt > 0:
		_card.position += Vector2(3.0 if _jolt % 2 == 0 else -2.0, 4.0) * (size.y / 1080.0)


func _tick() -> void:
	if _jolt > 0:
		_jolt -= 1
	gnawed = _progress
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
	# At the left, card and band together a little under the middle.
	var whole := cs.y + _band_h()
	return Vector2(size.y * MARGIN + (_band_w(cs) - cs.x) * 0.5, maxf(size.y * 0.02, (size.y - whole) * 0.56))


## How far left of its home the card stands, for the drawing it is on.
func _drop() -> float:
	var full := 1.0 if _reduced else float(RISE)
	var k := clampf(_up / full, 0.0, 1.0)
	var eased := 1.0 - pow(1.0 - k, 2.0)
	var cs := _card_size()
	return (1.0 - eased) * (_home().x + (cs.x + _band_w(cs)) * 0.5 + size.y * MARGIN)


## The band's width under a card of `cs`.
func _band_w(cs: Vector2) -> float:
	var font := UiKit.body_font()
	var fs := _verb_px()
	var key := UiKit.prompt("surge")
	var line := font.get_string_size(VERB[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + font.get_string_size(VERB[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x \
			+ font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + fs * 0.42 * 2.0 + fs * 0.45 * 2.0
	return maxf(cs.x * 0.92, line + fs * 2.4)


func _verb_px() -> int:
	return int(round(24.0 * size.y / 1080.0))


## The band's height under the card.
func _band_h() -> float:
	return _verb_px() * 2.3


# ---------------------------------------------------------------- the prints
## What the plate of `id` says: [name, line, stamps].
static func words(id: String, run: Node) -> Array:
	if id == "nest":
		return ["The Nest", "%d Bones" % int(run.get("bones")), ["move_burrow"]]
	if id == "starstone":
		return ["The Starstone", "the Telling", ["pestilence"]]
	if id == "night":
		return ["The First Night", "the road to the gate", ["hanged_tree"]]
	var best: Variant = (run.get("area_bests") as Dictionary).get(id)
	var best_text := "—" if best == null else "%d:%02d" % [int(best) / 60, int(best) % 60]
	var step := Areas.step_of(id)
	var heads: Array = []
	for kind: String in Areas.exterminators_of(id):
		if Woodcut.STAMPS.has(kind):
			heads.append(kind)
	# Only the Church hunts here. Show its three processions and the Archangel.
	if id == "abbey":
		heads = ["reliquary", "inquisitor", "bell_roch", "archangel"]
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
	_draw_band(cs)


## The band under the card: torn black, "Hold [key] to enter" in bone with the key
## in a bone cap, and our red along its foot as far as the Colony is through.
func _draw_band(cs: Vector2) -> void:
	var font := UiKit.body_font()
	var fs := _verb_px()
	var key := UiKit.prompt("surge")
	var gap := fs * 0.45
	var pad := fs * 0.42
	var w0 := font.get_string_size(VERB[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var wk := font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + pad * 2.0
	var w1 := font.get_string_size(VERB[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var line := w0 + gap + wk + gap + w1
	var bw := maxf(cs.x * 0.92, line + fs * 2.4)
	var bh := _band_h() * 0.82
	var top := cs.y + _band_h() * 0.1
	var left := (cs.x - bw) * 0.5
	# Torn top and foot: the same tears every time for one width.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(bw)
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	var n := 14
	for i in n + 1:
		var x := left + bw * i / n
		up.append(Vector2(x, top + rng.randf_range(0.0, fs * 0.16)))
		down.append(Vector2(x, top + bh - rng.randf_range(0.0, fs * 0.16)))
	down.reverse()
	var band := up + down
	_card.draw_colored_polygon(band, MenuArt.INK_COLOR)
	# Our red along its foot as the door gives.
	if gnawed > 0.0:
		var rw := bw * gnawed
		var rh := maxf(4.0, fs * 0.3)
		_card.draw_rect(Rect2(left, top + bh - rh - fs * 0.12, rw, rh), MenuArt.RED_COLOR)
	var x0 := cs.x * 0.5 - line * 0.5
	var base := top + bh * 0.5 + fs * 0.36
	_card.draw_string(font, Vector2(x0, base), VERB[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MenuArt.BONE_COLOR)
	var cap := Rect2(x0 + w0 + gap, top + bh * 0.5 - fs * 0.72, wk, fs * 1.44)
	_card.draw_rect(cap, MenuArt.BONE_COLOR)
	_card.draw_string(font, Vector2(cap.position.x + pad, base), key, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MenuArt.INK_COLOR)
	_card.draw_string(font, Vector2(cap.end.x + gap, base), VERB[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MenuArt.BONE_COLOR)
