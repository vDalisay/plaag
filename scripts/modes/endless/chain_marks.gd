extends Control
## The run in figures, cut at the bottom right. The Chain stands large: its
## length, its name and, under it, the chain itself, a link forged for every tier
## and the next one quarter by quarter. The wedge under the links is how long it
## still holds, and the links pull apart as it runs out. Broken, it drops off the
## page. Below the wedge, small and always there, the Death Toll.
## Also the Lead Rat's crown, in our yellow, on its head and always in sight.

const Movement := preload("res://scripts/modes/endless/movement.gd")
const UNIT := 2.0 / 3.0
## What the town calls it by now.
const NAMES := ["", "A Cough", "Fever", "Buboes", "Outbreak", "Pestilence", "Murrain", "The Great Dying", "Black Death", "Judgement", "Nobody Left"]

## The four quarters of a link, and the link seen on edge that joins two.
const QUARTERS := [
	"M0 8.4 Q-.4 .6 9.4 0 L13 -.4 12.4 4.6 10 4.8 Q5.2 5 5 8.2Z",
	"M13 -.4 L17 .2 Q26.4 1 26 8.4 L21.2 8 Q21 4.8 16.4 4.8 L12.4 4.6Z",
	"M26 8.4 Q26.4 16 16.6 16.4 L12.6 16.6 13.2 11.8 16.2 11.6 Q21 11.4 21.2 8Z",
	"M13 16.6 L9.4 16.4 Q-.4 16 0 8.4 L5 8.2 Q5.2 11.4 10 11.6 L13.2 11.8Z",
]
const LINK := "M0 8.4 Q-.4 .6 9.4 0 L17 .2 Q26.4 1 26 8.4 Q26.4 16 16.6 16.4 L9.4 16.4 Q-.4 16 0 8.4Z M5 8.2 Q5.2 11.4 10 11.6 L16.2 11.6 Q21 11.4 21.2 8 Q21 4.8 16.4 4.8 L10 4.8 Q5.2 5 5 8.2Z"
const BAR := "M0 2.4 L2.6 0 L14 .5 L17 2.6 L14.4 5 L3 5.2Z"
const LINK_BOX := Vector2(26, 16.4)
const BAR_BOX := Vector2(17, 5.2)
const PITCH := 31.0             # link to link
const PULL := 5.0               # what it gives before it snaps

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

## Every print this ever needs, cut once at load: key -> [texture, box].
const PRINT := 4.5
const FILLS := [Woodcut.INK, "#3a1d18", "#5f241c", Woodcut.RED]

## Over the lower edge of the page: the toll's caps, the wedge, the links.
const TOLL := 50.0
const FUSE := 63.0
const LINKS := 69.0
const TOLL_SIZE := UNIT
const LINK_SIZE := UNIT * 1.12
const GAP := 20.0               # the links, and the air over them

var chain: Node
var _crown: Texture2D
var _cuts := {}
var _printed := 0.0
var _punch := 0.0
var _jolt := 0.0
var _seen := 0
var _toll := 0
var _bite := 0.0
var _hundred := 0.0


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
			_print(ch + fill, Vector2(Woodcut.GLYPHS[ch][0], 30), [[Woodcut.GLYPHS[ch][1], fill, 2.3]])
		_print("link" + fill, LINK_BOX, [[LINK, fill, 2.0]])
		_print("bar" + fill, BAR_BOX, [[BAR, fill, 2.0]])
	for k in 4:
		_print("part%d" % k, LINK_BOX, [[QUARTERS[k], Woodcut.INK, 1.7]])
	for fill: String in [Woodcut.INK, Woodcut.RED]:
		_print("skull" + fill, Vector2(25, 22), [[SKULL, fill, 2.3], [SKULL_FACE, Woodcut.BONE, 0.0]])
		_print("jaw" + fill, Vector2(25, 8), [[JAW, fill, 2.0]])
	_crown = Woodcut.raster(Vector2(30, 26), [[CROWN, Woodcut.INK, 2.0], [CROWN_FACE, YELLOW, 0.0], [CROWN_CUTS, Woodcut.INK, 0.0], [CROWN_GEMS, Woodcut.RED, 0.0]], px)
	for stamp_name: String in Movement.PRINT.values():
		Woodcut.warm(self, stamp_name, 0.8)
	Woodcut.warm_number(self, "0123456789", 0.54)


## How far over the page's lower edge the number and its name ever reach at a tier.
static func height(tier: int) -> float:
	return LINKS + GAP + 2.0 + 31.0 * UNIT * (1.5 + 0.36 * mini(tier, 8)) * 1.22 + 9.0 + 18.0 + tier * 2.0


func _process(delta: float) -> void:
	_punch = maxf(0.0, _punch - delta * 4.5)
	_jolt = maxf(0.0, _jolt - delta * 4.0)
	_bite = maxf(0.0, _bite - delta * 4.0)
	_hundred = maxf(0.0, _hundred - delta * 1.6)
	if chain.length > _seen:
		_jolt = 1.0
	_seen = chain.length
	var toll: int = chain.scene.director.dead_count
	if toll != _toll:
		_bite = 1.0
		if toll / 100 > _toll / 100:
			_hundred = 1.0
		_toll = toll
	queue_redraw()


func _draw() -> void:
	if _cuts.is_empty():
		return
	_draw_crown()
	if _toll > 0:
		_draw_toll()
	if chain.length >= 3:
		_cut(chain.length, chain.tier, 0.0)
	if chain.broken > 0.0 and not UiKit.reduce_motion():
		_cut(chain.broken_at, chain.broken_tier, maxf(0.1, floorf((1.0 - chain.broken / chain.BROKEN) * 8.0) / 8.0))


func _right() -> float:
	return size.x - 30.0


## Every death of the run: a skull that snaps at each, red on the hundreds.
func _draw_toll() -> void:
	var calm := UiKit.reduce_motion()
	var fill := Woodcut.RED if _hundred > 0.0 else Woodcut.INK
	var s := TOLL_SIZE * (1.0 if calm else 1.0 + 0.16 * floorf(_hundred * 4.0) / 4.0)
	var text := str(_toll)
	var top := size.y - TOLL
	var x := _right() - Woodcut.number_width(text, s)
	var skull := Vector2(x - 25.0 * s * 0.98 - 9.0, top - 2.0 * s)
	for ch in text:
		_mark(ch + fill, Vector2(x, top), s)
		x += (Woodcut.GLYPHS[ch][0] + Woodcut.TRACKING) * s
	var open := 0.0 if calm else ceilf(_bite * 2.0) / 2.0 * 4.0 * s
	_mark("jaw" + fill, skull + Vector2(0, 22.0 * s + 1.0 + open), s)
	_mark("skull" + fill, skull - Vector2(0, open * 0.3), s)


func _cut(length: int, tier: int, fall: float) -> void:
	var fill: String = FILLS[clampi(tier - 1, 0, 3)]
	var calm := UiKit.reduce_motion()
	var pop := 0.0 if calm else floorf(_punch * 4.0) / 4.0 * 0.22
	var growth := 0.10 * ceilf(_jolt * 3.0) / 3.0 if not calm and fall <= 0.0 else 0.0
	var s := UNIT * (1.5 + 0.36 * mini(tier, 8)) * (1.0 + maxf(pop, growth))
	var right := _right()
	var floor_y := size.y
	if fall > 0.0:
		# It loses its footing, then goes.
		draw_set_transform(Vector2(right - 60.0, floor_y + 260.0 * fall * fall), -0.5 * fall)
		right = 60.0
		floor_y = 0.0
	var held: float = clampf(chain.left / chain.hold(), 0.0, 1.0) if fall <= 0.0 else 0.0
	_draw_links(length, tier, fill, right, floor_y, held, fall)
	var top := floor_y - LINKS - GAP - 31.0 * s
	var text := str(length)
	var x := right - Woodcut.number_width(text, s)
	for i in text.length():
		# The figure that just turned stands a little proud of the rest.
		var up := 2.4 * s * ceilf(_jolt * 2.0) / 2.0 if i == text.length() - 1 and fall <= 0.0 and not calm else 0.0
		_mark(text[i] + fill, Vector2(x, top - up), s)
		x += (Woodcut.GLYPHS[text[i]][0] + Woodcut.TRACKING) * s
	if tier > 0:
		var font := UiKit.display_font()
		var px := 18 + tier * 2
		var span := font.get_string_size(NAMES[tier], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var at := Vector2(right - span, top - 9.0)
		draw_string_outline(font, at, NAMES[tier], HORIZONTAL_ALIGNMENT_LEFT, -1, px, 6, Woodcut.BONE_COLOR)
		draw_string(font, at, NAMES[tier], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(fill))
	if fall <= 0.0:
		var run := (64.0 + 14.0 * tier) * held
		if run > 4.0:
			_wedge(right + 2.0, floor_y - FUSE + 2.0, run + 5.0, 4.6, Woodcut.BONE_COLOR)
			_wedge(right, floor_y - FUSE + 2.0, run, 2.2, Color(fill))
	draw_set_transform(Vector2.ZERO)


func _draw_links(length: int, tier: int, fill: String, right: float, floor_y: float, held: float, fall: float) -> void:
	var s := LINK_SIZE
	var calm := UiKit.reduce_motion()
	var tight := clampf(1.0 - held / 0.5, 0.0, 1.0)
	var pitch := (PITCH + (0.0 if calm else floorf(tight * 4.0) / 4.0 * PULL)) * s
	var y := floor_y - LINKS - LINK_BOX.y * s
	for k in tier:
		var x := right - LINK_BOX.x * s - k * pitch
		if k > 0:
			_mark("bar" + fill, Vector2(x + LINK_BOX.x * s - 3.0 * s + (pitch - PITCH * s) * 0.5, y + 5.6 * s), s)
	for k in tier:
		var slip := 0.0 if fall <= 0.0 else fall * 16.0 * (1.0 if k % 2 else -0.6)
		var shake := 0.0 if calm or tight < 0.75 else (1.2 if (Engine.get_process_frames() / 5 + k) % 2 else -1.2)
		_mark("link" + fill, Vector2(right - LINK_BOX.x * s - k * pitch, y + slip + shake), s)
	if fall > 0.0 or tier >= chain.TIERS.size():
		return
	# The next link, a quarter at a time.
	var from: int = chain.TIERS[tier - 1] if tier else 0
	var parts := clampi(int(4.99 * float(length - from) / (chain.TIERS[tier] - from)), 0, 4)
	for q in parts:
		_mark("part%d" % q, Vector2(right - LINK_BOX.x * s - tier * pitch, y), s)


func _draw_crown() -> void:
	var lead: Node3D = chain.scene._rat
	var cam := get_viewport().get_camera_3d()
	if cam == null or lead.is_dead or lead.is_hidden or not lead._visual.visible:
		return
	if chain.scene.figure == null:
		return
	var seen := get_global_transform().affine_inverse()
	var at := seen * cam.unproject_position(chain.scene.figure.head.global_position)
	var metre := size.y / cam.size
	var grown: float = lead._model.root.scale.x
	var wide := CROWN_LEAST
	# On the head where that is large enough to wear it, floating clear where not.
	at.y -= maxf(0.14 * grown * metre, 5.0)
	var s := wide / 30.0
	var tilt: float = clampf(lead._visual.global_basis.z.x, -1.0, 1.0) * 0.20
	draw_set_transform(at, roundf(tilt * 12.0) / 12.0)
	draw_texture_rect(_crown, Rect2(-Vector2(15 + Woodcut.PAD, 24 + Woodcut.PAD) * s, Vector2(30 + Woodcut.PAD * 2.0, 26 + Woodcut.PAD * 2.0) * s), false)
	draw_set_transform(Vector2.ZERO)
	chain.scene.rites.movement.draw_mark(self, at + Vector2(wide * 0.62, -wide * 0.7))


func _wedge(x: float, y: float, run: float, half: float, ink: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x, y - half), Vector2(x, y + half), Vector2(x - run, y)]), ink)


func _print(key: String, box: Vector2, layers: Array) -> void:
	_cuts[key] = [Woodcut.raster(box, layers, _printed), box]


func _mark(key: String, at: Vector2, s: float) -> void:
	var cut: Array = _cuts[key]
	draw_texture_rect(cut[0], Rect2(at - Vector2.ONE * Woodcut.PAD * s, (cut[1] + Vector2.ONE * Woodcut.PAD * 2.0) * s), false)
