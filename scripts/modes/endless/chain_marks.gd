extends Control
## The Chain on the HUD, cut at the bottom right: its length in the woodcut
## digits, a gate of five strokes for every tier, and a thin line for how long it
## still holds. It grows and reddens tier by tier. Broken, it drops off the page.

const UNIT := 2.0 / 3.0
const STROKE := "M0 11 l1 -10 3 -1 -1 10Z"
const CROSS := "M0 8.5 L25 1 L26 4 L1 11.5Z"
## What the town calls it by now.
const NAMES := ["", "A Cough", "Fever", "Buboes", "Outbreak", "Pestilence", "Murrain", "The Great Dying", "Black Death", "Judgement", "Nobody Left"]
const PER_ROW := 5
## Over the Lead Rat once its followers could hide it.
const CROWN := "M1 25 L0 5 L8 12 L14 0 L16 0 L22 12 L30 5 L29 25Z"
const CROWN_FACE := "M4 21.5 L3.6 12.5 L9 17 L15 5.5 L21 17 L26.4 12.5 L26 21.5Z"
const CROWN_FROM := 60

## Every print this ever needs, cut once at load: key -> [texture, box].
const PRINT := 4.5
const FILLS := [Woodcut.INK, "#3a1d18", "#5f241c", Woodcut.RED]

var chain: Node
var _crown: Texture2D
var _crowned := 0.0
var _cuts := {}
var _printed := 0.0
var _punch := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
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
	for fill: String in FILLS:
		for ch: String in "0123456789":
			_print(ch + fill, Vector2(Woodcut.GLYPHS[ch][0], 30), Woodcut.GLYPHS[ch][1], fill, 2.3)
		_print(STROKE + fill, Vector2(5, 12), STROKE, fill, 1.75)
		_print(CROSS + fill, Vector2(26, 12), CROSS, fill, 1.75)
	_crown = Woodcut.raster(Vector2(30, 26), [[CROWN, Woodcut.INK, 2.6], [CROWN_FACE, Woodcut.BONE, 0.0]], px)


## How far over the page's lower edge the number and its name ever reach at a tier.
static func height(tier: int) -> float:
	var rows := ceili((tier + 1) / float(PER_ROW))
	return 34.0 + 17.0 * UNIT * (1.15 + 0.1 * tier) * rows + 33.0 * UNIT * (1.5 + 0.36 * mini(tier, 8)) * 1.22 + 9.0 + 18.0 + tier * 2.0


func _process(delta: float) -> void:
	_punch = maxf(0.0, _punch - delta * 4.5)
	queue_redraw()


func _draw() -> void:
	if _cuts.is_empty():
		return
	_draw_crown()
	if chain.length >= 3:
		_cut(chain.length, chain.tier, 0.0)
	if chain.broken > 0.0 and not UiKit.reduce_motion():
		_cut(chain.broken_at, chain.broken_tier, maxf(0.1, floorf((1.0 - chain.broken / chain.BROKEN) * 8.0) / 8.0))


func _cut(length: int, tier: int, fall: float) -> void:
	var fill: String = FILLS[clampi(tier - 1, 0, 3)]
	var pop := 0.0 if UiKit.reduce_motion() else floorf(_punch * 4.0) / 4.0 * 0.22
	var s := UNIT * (1.5 + 0.36 * mini(tier, 8)) * (1.0 + pop)
	var right := size.x - 30.0
	var base := size.y - 34.0
	if fall > 0.0:
		# It loses its footing, then goes.
		draw_set_transform(Vector2(right - 60.0, base + 260.0 * fall * fall), -0.5 * fall)
		right = 60.0
		base = 0.0
	var g := UNIT * (1.15 + 0.1 * tier)
	var wide := 33.0 * g
	var shown := tier + int(fall <= 0.0 and tier < chain.TIERS.size())
	for k in shown:
		var at := Vector2(right - wide * (1 + k % PER_ROW), base - 15.0 * g - 17.0 * g * (k / PER_ROW))
		var strokes := 4
		if k == tier:
			# The next gate, stroke by stroke.
			var from: int = chain.TIERS[tier - 1] if tier else 0
			strokes = int(4.99 * float(length - from) / (chain.TIERS[tier] - from))
		for i in strokes:
			_mark(STROKE, at + Vector2(i * 6.2, 0) * g, g, fill if k < tier else Woodcut.INK)
		if k < tier:
			_mark(CROSS, at - Vector2(1, 0) * g, g, fill)
	var rows := maxi(1, ceili(shown / float(PER_ROW)))
	var top := base - 17.0 * g * rows - 33.0 * s
	var text := str(length)
	var x := right - Woodcut.number_width(text, s)
	for ch in text:
		_mark(ch, Vector2(x, top), s, fill)
		x += (Woodcut.GLYPHS[ch][0] + Woodcut.TRACKING) * s
	if tier > 0:
		var font := UiKit.display_font()
		var px := 18 + tier * 2
		var span := font.get_string_size(NAMES[tier], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var at := Vector2(right - span, top - 9.0)
		draw_string_outline(font, at, NAMES[tier], HORIZONTAL_ALIGNMENT_LEFT, -1, px, 6, Woodcut.BONE_COLOR)
		draw_string(font, at, NAMES[tier], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(fill))
	if fall <= 0.0:
		var run: float = (60.0 + 14.0 * tier) * clampf(chain.left / chain.hold(), 0.0, 1.0)
		if run > 4.0:
			_wedge(right + 2.0, base + 4.5, run + 5.0, 5.0, Woodcut.BONE_COLOR)
			_wedge(right, base + 4.5, run, 2.4, Color(fill))
	draw_set_transform(Vector2.ZERO)


func _draw_crown() -> void:
	var lead: Node3D = chain.scene._rat
	var cam := get_viewport().get_camera_3d()
	var shown: bool = chain.scene._colony.sim.rat_count() >= CROWN_FROM and not lead.is_dead and not lead.is_hidden
	_crowned = move_toward(_crowned, 1.0 if shown else 0.0, get_process_delta_time() * 4.0)
	if _crowned <= 0.0 or cam == null:
		return
	var at := get_global_transform().affine_inverse() * cam.unproject_position(lead.position + Vector3.UP * 1.3)
	var s := UNIT * 1.5 * _crowned
	draw_texture_rect(_crown, Rect2(at - Vector2(15 + Woodcut.PAD, 30 + Woodcut.PAD) * s, Vector2(30 + Woodcut.PAD * 2.0, 26 + Woodcut.PAD * 2.0) * s), false)


func _wedge(x: float, y: float, run: float, half: float, ink: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x, y - half), Vector2(x, y + half), Vector2(x - run, y)]), ink)


func _print(key: String, box: Vector2, path: String, fill: String, rim: float) -> void:
	_cuts[key] = [Woodcut.raster(box, [[path, fill, rim]], _printed), box]


func _mark(key: String, at: Vector2, s: float, fill: String) -> void:
	var cut: Array = _cuts[key + fill]
	draw_texture_rect(cut[0], Rect2(at - Vector2.ONE * Woodcut.PAD * s, (cut[1] + Vector2.ONE * Woodcut.PAD * 2.0) * s), false)
