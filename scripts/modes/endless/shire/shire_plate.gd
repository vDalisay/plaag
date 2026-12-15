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
## Left of card and band stands a torn black column. While the Colony gnaws it fills
## from its foot with a heap of rats in bone (the Perk cards' rats printed the other
## way round: bone bodies, the cuts and rims in ink), the heap as high as the Colony
## is through, the newest rats coming up into it and the topmost scrabbling (the
## owner's ask of 2026-12-16, in place of a red line along the band's foot).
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
const PickerCuts := preload("res://scripts/modes/endless/picker_cuts.gd")

## The card's height against the screen's, and its margin from the left edge.
const HEIGHT := 0.46
const MARGIN := 0.045
## The column's width against the screen's height, and the paper between it and the card.
const COLUMN := 0.12
const COLUMN_GAP := 0.01
const FPS := 12.0
const RISE := 4               # drawings to rise or sink
const VERB := ["Hold", "to enter"]
const ROMAN := ["I", "II", "III", "IV", "V", "VI"]
## The heap, from the foot up: [motif, across (0..1 of the column's width), up (0..1
## of its height, from the foot), size (column widths), turn (degrees), flipped].
## Lying and curled at the foot, climbing in the middle, rearing at the top; two
## lanes, every rat over a third of its neighbours, so the column fills solid.
const HEAP := [
	["rat_run", 0.52, 0.045, 0.82, -4.0, false],
	["pup", 0.58, 0.10, 0.74, 8.0, true],
	["rat_bow", 0.44, 0.16, 0.82, -20.0, true],
	["rat_top", 0.61, 0.22, 0.80, 16.0, false],
	["rat_head", 0.43, 0.28, 0.76, -58.0, false],
	["rat_run", 0.59, 0.35, 0.82, -72.0, true],
	["rat_face", 0.44, 0.42, 0.70, 10.0, false],
	["rat_top", 0.61, 0.49, 0.78, -10.0, true],
	["rat_hold", 0.42, 0.56, 0.80, 6.0, true],
	["rat_head", 0.60, 0.63, 0.74, -76.0, true],
	["rat_run", 0.44, 0.70, 0.78, -66.0, false],
	["rat_top", 0.59, 0.77, 0.78, 8.0, false],
	["rat_face", 0.45, 0.84, 0.66, -8.0, true],
	["rat_rear", 0.56, 0.90, 0.86, 2.0, true],
]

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
var _rats := {}               # motif -> Texture2D, printed for the column's width
var _was := 0.0               # gnawed a drawing before
var _drawing := 0             # drawings since the plate was made, for the scrabble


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
	_drawing += 1
	_was = gnawed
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
	# At the left, column, card and band together a little under the middle.
	var whole := cs.y + _band_h()
	var lip := maxf(0.0, (_band_w(cs) - cs.x) * 0.5)
	return Vector2(size.y * (MARGIN + COLUMN + COLUMN_GAP) + lip, maxf(size.y * 0.02, (size.y - whole) * 0.56))


## The column, in the card's own frame: left of the band and the card, from the
## card's top to the band's foot.
func _column_rect(cs: Vector2) -> Rect2:
	var lip := maxf(0.0, (_band_w(cs) - cs.x) * 0.5)
	var w := size.y * COLUMN
	return Rect2(-lip - size.y * COLUMN_GAP - w, 0.0, w, cs.y + _band_h() * 0.92)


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
	# Each rat of the heap once, at the largest size it is drawn; the rest scale down.
	var biggest := {}
	for r: Array in HEAP:
		biggest[r[0]] = maxf(float(biggest.get(r[0], 0.0)), float(r[3]))
	_rats.clear()
	for motif: String in biggest:
		_rats[motif] = ImageTexture.create_from_image(Emblems.image(rat_svg(motif), size.y * COLUMN * 0.01 * float(biggest[motif])))
	_card.queue_redraw()


## A Perk card's rat printed the other way round, for the column: bone body, the
## cuts in ink, and an ink rim a little wider than the card's, so that rats heaped
## on one another part by a black line. Its box runs from -15 to 115.
static func rat_svg(motif: String) -> String:
	var fill := {"g": Emblems.INK, "k": Emblems.BONE, "b": Emblems.INK, "r": Emblems.RED}
	var s := PackedStringArray()
	for l: Array in PickerCuts.MOTIFS[motif]:
		var rim := ' stroke="%s" stroke-width="1.8" stroke-linejoin="round"' % Emblems.INK if l[0] == "g" else ""
		s.append('<path fill="%s"%s fill-rule="evenodd" d="%s"/>' % [fill[l[0]], rim, l[1]])
	return Emblems.svg(Rect2(-15, -15, 130, 130), "".join(s))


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
	_draw_column(cs)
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


## The column left of the card: torn black, and the heap in it as high as the
## Colony is through. Rats are drawn top first, so each lower one stands in front of
## the one above; one that came this drawing stands a little low and tipped, coming
## up; the two topmost scrabble, a turn either way each drawing.
func _draw_column(cs: Vector2) -> void:
	var r := _column_rect(cs)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(r.size.y)
	var w := r.size.x
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var n := 11
	for i in n + 1:
		var y := r.position.y + r.size.y * i / n
		left.append(Vector2(r.position.x + rng.randf_range(0.0, w * 0.07), y))
		right.append(Vector2(r.end.x - rng.randf_range(0.0, w * 0.07), y))
	var foot := PackedVector2Array()
	var head := PackedVector2Array()
	for k in range(1, 4):
		foot.append(Vector2(r.position.x + w * k / 4.0, r.end.y - rng.randf_range(0.0, w * 0.06)))
		head.append(Vector2(r.position.x + w * k / 4.0, r.position.y + rng.randf_range(0.0, w * 0.06)))
	right.reverse()
	head.reverse()
	_card.draw_colored_polygon(left + foot + right + head, MenuArt.INK_COLOR)
	if gnawed <= 0.0:
		return
	var count := HEAP.size()
	var shown_top := -1
	for i in count:
		if gnawed >= _arrives(i):
			shown_top = i
	var unit := w * 0.01
	for i in range(shown_top, -1, -1):
		var h: Array = HEAP[i]
		var tex: Texture2D = _rats.get(h[0])
		if tex == null:
			continue
		var at := Vector2(r.position.x + w * float(h[1]), r.end.y - r.size.y * float(h[2]))
		var turn := float(h[4])
		if not _reduced:
			if _was < _arrives(i):
				at.y += r.size.y * 0.035
				turn += -9.0 if h[5] else 9.0
			elif i >= shown_top - 1:
				turn += 4.0 if (_drawing + i) % 2 == 0 else -3.0
		var s := float(h[3]) * unit
		_card.draw_set_transform(at, deg_to_rad(turn), Vector2(-s if h[5] else s, s))
		_card.draw_texture_rect(tex, Rect2(-65, -65, 130, 130), false)
	_card.draw_set_transform(Vector2.ZERO)


## How far through the door the Colony must be for the heap's rat `i` to stand.
func _arrives(i: int) -> float:
	return (float(i) + 0.6) / HEAP.size()


## The band under the card: torn black, "Hold [key] to enter" in bone with the key
## in a bone cap.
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
	var x0 := cs.x * 0.5 - line * 0.5
	var base := top + bh * 0.5 + fs * 0.36
	_card.draw_string(font, Vector2(x0, base), VERB[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MenuArt.BONE_COLOR)
	var cap := Rect2(x0 + w0 + gap, top + bh * 0.5 - fs * 0.72, wk, fs * 1.44)
	_card.draw_rect(cap, MenuArt.BONE_COLOR)
	_card.draw_string(font, Vector2(cap.position.x + pad, base), key, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MenuArt.INK_COLOR)
	_card.draw_string(font, Vector2(cap.end.x + gap, base), VERB[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MenuArt.BONE_COLOR)
