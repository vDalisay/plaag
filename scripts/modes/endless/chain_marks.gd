extends Control
## The run in one figure, cut at the bottom right: the Death Toll, large, every death
## of the run, a skull beside it that snaps at each. It is the one number there. The
## Chain has no figure of its own on the page any more: the toll warms from ink to red
## as the Chain climbs its tiers, punches at each tier reached and cools when it
## breaks (the plates' skulls still stamp over it from the fourth tier). On the
## hundreds it flares red and swells for a moment.
## Also the Lead Rat's crown, in our yellow, on its head and always in sight.

const RunClock := preload("res://scripts/game/run_clock.gd")
const Movement := preload("res://scripts/modes/endless/movement.gd")
const UNIT := 2.0 / 3.0

const SKULL := "M0 12 Q0 1 12 0 Q24 0 25 12 L23 17 20 18.6 19.6 22 5.6 22 5 18.8 1.6 17.4Z"
const SKULL_FACE := "M4.6 11 Q7.6 7.4 10.4 11 L9.8 15.2 5.4 15.6Z M14.6 11 Q17.6 7.2 20.6 10.8 L20 15.4 15.6 15.4Z M12.6 15 L14.4 19 11 19Z M8.4 22 L9 19.6 9.6 22Z M15.4 22 L16 19.6 16.6 22Z"
const JAW := "M5.6 0 L8 1 L9.2 3 L11 1.2 L12.6 3 L14.2 1.2 L16 3 L17.2 1 L19.6 0 L18.4 5.6 L15 7.6 L10 7.6 L6.8 5.6Z"

## The Lead Rat's crown: an ink mass and the metal in it.
const CROWN := "M0 24 L-2.4 4.4 L7 11 L14 -1 L16 -1 L23 11 L32.4 4.4 L30 24 Q15 28.6 0 24Z"
const CROWN_FACE := "M2.8 21.6 L1.4 9.4 L8 14.8 L15 4.2 L22 14.8 L28.6 9.4 L27.2 21.6 Q15 25.4 2.8 21.6Z"
const CROWN_CUTS := "M4.6 17.6 Q15 20.8 25.6 17.4 L25.5 18.7 Q15 22.2 4.7 18.9Z M14 9.6 L15 7.4 16 9.6 15 13.4Z M6.6 16 L9 16.2 7.6 18Z"
const CROWN_GEMS := "M13 21 L15 19.6 17 21 15 22.6Z"
const YELLOW := "#e0a92c"
## Wide as the head it sits on, never smaller than this on the page.
const CROWN_LEAST := 21.0       # px of 720
## The Colony's count over the crown: small woodcut figures, bone in a thick rim of
## our red (the user's ask of 2026-12-11: it is to be seen over the street).
const COUNT_SIZE := 0.5
const COUNT_RIM := 5.5
const COUNT_GAP := 4.0

## Every print this ever needs, cut once at load: key -> [texture, box].
const PRINT := 4.5
## The toll's ink at each Chain tier from the first: ink, two embers, red.
const FILLS := [Woodcut.INK, "#3a1d18", "#5f241c", Woodcut.RED]

## The toll's figures: their size, and their foot and right edge off the page's corner.
const TOLL_SIZE := UNIT * 2.1
const FOOT := 30.0
const RIGHT := 30.0
## The skull beside them, against the figures' size, and the air between.
const SKULL_SIZE := 0.92
const SKULL_GAP := 10.0
## The most a punch or a hundred swells it, for whatever stands over it.
const SWELL := 1.22

var chain: Node
## The crown and the count over it, printed on a page of their own over all the
## street, the HUD and its plates (the user's ask of 2026-12-14: it is never to
## fall behind an effect or a boss). The Perk hand and the menus pause the street
## and hide it; the transitions still pass over it.
const TOP_LAYER := 100
## The least room it keeps from the page's edge, so it never leaves the view.
const CROWN_MARGIN := 28.0
var _top: Control
var _crown: Texture2D
var _cuts := {}
var _printed := 0.0
var _punch := 0.0
var _toll := 0
var _bite := 0.0
var _hundred := 0.0
var _cool := 0.0
var _was_broken := 0.0
var _drawing := -1
var _last_tier := -1
var _crown_at := Vector2.INF
var _tilt := 0.0
var _count := -1


func _ready() -> void:
	# Project after the camera, including the recorder's temporary zoom.
	process_priority = 1001
	mouse_filter = MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = TOP_LAYER
	add_child(layer)
	_top = Control.new()
	_top.mouse_filter = MOUSE_FILTER_IGNORE
	_top.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_top.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_top.draw.connect(func() -> void: _draw_crown(_top))
	layer.add_child(_top)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if DisplayServer.get_name() != "headless":
		_print_all()
		get_viewport().size_changed.connect(_print_all, CONNECT_DEFERRED)
	chain.tier_reached.connect(func(_tier: int) -> void: _punch = 1.0)


func _print_all() -> void:
	var px := PRINT * UNIT * Woodcut.pixel_scale(self)
	if is_equal_approx(px, _printed):
		return
	_printed = px
	_top.queue_redraw()
	for fill: String in FILLS:
		for ch: String in "0123456789":
			_print(ch + fill, Vector2(Woodcut.GLYPHS[ch][0], 30), [[Woodcut.GLYPHS[ch][1], fill, 2.3]])
		_print("skull" + fill, Vector2(25, 22), [[SKULL, fill, 2.3], [SKULL_FACE, Woodcut.BONE, 0.0]])
		_print("jaw" + fill, Vector2(25, 8), [[JAW, fill, 2.0]])
	_crown = Woodcut.raster(Vector2(30, 26), [[CROWN, Woodcut.INK, 2.0], [CROWN_FACE, YELLOW, 0.0], [CROWN_CUTS, Woodcut.INK, 0.0], [CROWN_GEMS, Woodcut.RED, 0.0]], px)
	for stamp_name: String in Movement.PRINT.values():
		Woodcut.warm(self, stamp_name, 0.8)
	Woodcut.warm_number(self, "0123456789", 0.54)
	# warm_number fixes the width at 2.3. Match number()'s full cache key.
	for ch in "0123456789.KM":
		if Woodcut.GLYPHS.has(ch):
			var g: Array = Woodcut.GLYPHS[ch]
			Woodcut._fetch(_top, "#%s%s:%s/%.1f" % [ch, Woodcut.BONE, Woodcut.RED, COUNT_RIM],
				Vector2(g[0], 30), [[g[1], Woodcut.BONE, COUNT_RIM, Woodcut.RED]], COUNT_SIZE)


## How far over the page's lower edge the toll ever reaches, swollen. The plates'
## Chain skulls stand over it. The same at every tier now.
static func height(_tier: int) -> float:
	return FOOT + 30.0 * TOLL_SIZE * SWELL


func _process(delta: float) -> void:
	_punch = maxf(0.0, _punch - delta * 4.5)
	_bite = maxf(0.0, _bite - delta * 4.0)
	_hundred = maxf(0.0, _hundred - delta * 1.6)
	_cool = maxf(0.0, _cool - delta * 2.0)
	var broken: float = chain.broken
	if broken > _was_broken and int(chain.broken_tier) >= 2:
		_cool = 1.0
	_was_broken = broken
	var toll: int = chain.scene.director.dead_count
	var drawing := floori(RunClock.now_ms() * 0.012)
	if toll != _toll or _last_tier != chain.tier or drawing != _drawing:
		queue_redraw()
		_last_tier = chain.tier
		_drawing = drawing
	if toll != _toll:
		_bite = 1.0
		if toll / 100 > _toll / 100:
			_hundred = 1.0
		_toll = toll
	# A CanvasLayer keeps no visibility of the HUD it hangs in: follow it by hand.
	_top.visible = is_visible_in_tree() and not get_tree().paused
	if _top.visible and not _cuts.is_empty():
		_track_crown(_top)


func _draw() -> void:
	if _cuts.is_empty():
		return
	if _toll > 0:
		_draw_toll()


## Every death of the run: the figures large and right-set on their foot, the skull
## before them snapping at each death. Warmed by the Chain's tier, red on the hundreds.
func _draw_toll() -> void:
	var calm := UiKit.reduce_motion()
	var fill: String = FILLS[clampi(int(chain.tier) - 1, 0, 3)]
	if _hundred > 0.0:
		fill = Woodcut.RED
	var swell := 0.0
	if not calm:
		swell = maxf(floorf(_punch * 4.0) / 4.0 * 0.22, floorf(_hundred * 4.0) / 4.0 * 0.16)
	var s := TOLL_SIZE * (1.0 + swell)
	var text := str(_toll)
	var foot := size.y - FOOT
	var top := foot - 30.0 * s
	var x := size.x - RIGHT - Woodcut.number_width(text, s)
	# A broken Chain shakes it for a moment as it cools.
	var shake := 0.0
	if _cool > 0.0 and not calm:
		shake = (2.0 if floori(_cool * 10.0) % 2 else -2.0) * UNIT
	var ss := s * SKULL_SIZE
	var skull := Vector2(x - 25.0 * ss - SKULL_GAP * UNIT + shake, foot - 30.0 * ss)
	for ch in text:
		_mark(ch + fill, Vector2(x + shake, top), s)
		x += (Woodcut.GLYPHS[ch][0] + Woodcut.TRACKING) * s
	var open := 0.0 if calm else ceilf(_bite * 2.0) / 2.0 * 4.0 * ss
	_mark("jaw" + fill, skull + Vector2(0, 22.0 * ss + 1.0 + open * 0.7), ss)
	_mark("skull" + fill, skull - Vector2(0, open * 0.3), ss)


func _track_crown(page: Control) -> void:
	var lead: Node3D = chain.scene._rat
	var cam := get_viewport().get_camera_3d()
	if cam == null or lead.is_dead or lead.is_hidden or not lead._visual.visible or chain.scene.figure == null:
		if _crown_at != Vector2.INF:
			_crown_at = Vector2.INF
			page.queue_redraw()
		return
	var seen := page.get_global_transform().affine_inverse()
	var at := seen * cam.unproject_position(chain.scene.figure.head.global_position)
	var metre := page.size.y / cam.size
	var grown: float = lead._model.root.scale.x
	var wide := CROWN_LEAST
	# On the head where that is large enough to wear it, floating clear where not.
	at.y -= maxf(0.14 * grown * metre, 5.0)
	var s := wide / 30.0
	var tilt: float = clampf(lead._visual.global_basis.z.x, -1.0, 1.0) * 0.20
	# The Maw King's figure stands in for the Lead Rat's and keeps no daze.
	var daze: Variant = chain.scene.figure.get("_dazed") if chain.scene.figure != null else null
	var dazed: float = float(daze) if daze != null else 0.0
	if dazed > 0.0:
		# Knocked askew while the Lead Rat is dazed, rocking with its head (lead_figure.gd).
		var side := 1.0 if floori(dazed * 4.0) % 2 == 0 else -1.0
		tilt += 0.55 * side if dazed >= 2.0 / 12.0 else 0.9
		at.x += 5.0 * s * side
	# Never out of the view, whatever the camera does: held in from the edges.
	at = at.clamp(Vector2(CROWN_MARGIN, CROWN_MARGIN + 30.0 * COUNT_SIZE + COUNT_GAP + 25.0 * s), page.size - Vector2.ONE * CROWN_MARGIN)
	tilt = roundf(tilt * 12.0) / 12.0
	var count: int = chain.scene._colony.sim.rat_count() if _show_lead_count() and chain.scene._colony != null else -1
	if at != _crown_at or tilt != _tilt or count != _count:
		_crown_at = at
		_tilt = tilt
		_count = count
		page.queue_redraw()


func _draw_crown(page: Control) -> void:
	if _crown_at == Vector2.INF:
		return
	var s := CROWN_LEAST / 30.0
	page.draw_set_transform(_crown_at, _tilt)
	page.draw_texture_rect(_crown, Rect2(-Vector2(15 + Woodcut.PAD, 24 + Woodcut.PAD) * s, Vector2(30 + Woodcut.PAD * 2.0, 26 + Woodcut.PAD * 2.0) * s), false)
	page.draw_set_transform(Vector2.ZERO)
	if _count >= 0:
		_draw_lead_count(page, _crown_at, s, _count)


static func _show_lead_count() -> bool:
	var st := UiKit.settings()
	return st == null or bool(st.get("lead_count"))


func _draw_lead_count(page: Control, crown_at: Vector2, crown_s: float, count: int) -> void:
	var text := Woodcut.abbreviate_count(count)
	var font := UiKit.display_font()
	var font_px := maxi(10, roundi(32.0 * COUNT_SIZE))
	var track := Woodcut.TRACKING * COUNT_SIZE
	var total_w := 0.0
	for i in text.length():
		total_w += _count_advance(text[i], COUNT_SIZE, font, font_px)
		if i + 1 < text.length():
			total_w += track
	var top := crown_at.y - 25.0 * crown_s - COUNT_GAP - 30.0 * COUNT_SIZE
	var x := crown_at.x - total_w * 0.5
	var baseline := top + 29.0 * COUNT_SIZE
	var rim_col := Color(Woodcut.RED)
	var bone_col := Color(Woodcut.BONE)
	for ch in text:
		if Woodcut.GLYPHS.has(ch):
			Woodcut.number(page, ch, Vector2(x, top), COUNT_SIZE, Color.WHITE, Woodcut.BONE, Woodcut.RED, COUNT_RIM)
		else:
			page.draw_string_outline(font, Vector2(x, baseline), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px, 6, rim_col)
			page.draw_string(font, Vector2(x, baseline), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px, bone_col)
		x += _count_advance(ch, COUNT_SIZE, font, font_px) + track


static func _count_advance(ch: String, s: float, font: Font, font_px: int) -> float:
	if Woodcut.GLYPHS.has(ch):
		return float(Woodcut.GLYPHS[ch][0]) * s
	return font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x


func _print(key: String, box: Vector2, layers: Array) -> void:
	_cuts[key] = [Woodcut.raster(box, layers, _printed), box]


func _mark(key: String, at: Vector2, s: float) -> void:
	var cut: Array = _cuts[key]
	draw_texture_rect(cut[0], Rect2(at - Vector2.ONE * Woodcut.PAD * s, (cut[1] + Vector2.ONE * Woodcut.PAD * 2.0) * s), false)
