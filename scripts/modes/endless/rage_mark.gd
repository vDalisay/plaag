## Rage's mark (rage.gd), under the Colony's count at the top left: a torn black
## block raked by three claws. Each claw is a third of the meter. Empty, a claw is a
## bone cut; it fills red from where it went in at the top edge toward its tip, six
## steps a claw, the red lying in the cut's lower side under a lip of bone. From a
## third on the key fires it, and the key's own name (UiKit.prompt: "Q", "LB") stands
## beside the block; each claw that comes full prints the block red on drawings 0, 1
## and 3, the first large. Fired, the block strikes red and oversized for two
## drawings, then burns: on the root of each claw still red a red tongue stands, black
## rim and bone heart (the Woodcut flames re-inked), five drawings at twelve a second,
## lower as its claw drains, while the red goes back out of the claws, the last first,
## tip to root. Burnt out, a smoke curl leaves the first root. Reduced motion: no
## jolt, no boil, the flames held. Added by round.gd with HUD.add_mode_control().
extends Control

## HUD units (720 lines) per stamp unit.
const SCALE := 0.88
const BOX := Vector2(64, 50)
## The box's top left, under the Colony's count (HudMarks.HEAD_AT + (6, 216)).
const AT := Vector2(38, 236)
## Room it takes under the Colony's count: the bell stands lower by this.
const ROOM := 68.0
const FPS := 12.0
## The block's bone rim, stamp units.
const RIM := 2.0
## Steps a claw fills in.
const STEPS := 6
const CLAWS_N := 3
## Samples along a claw.
const SAMPLES := 12
## Where a claw crosses the block's top edge, along it; the red starts there.
const EDGE_T := 0.1
## The share of a claw's width the red takes, from its lower side.
const RED_SHARE := 0.72
## The ready flash: its length and the drawings in which the block prints red.
const FLASH := 0.42
const RED_BEATS := [0, 1, 3]
## The strike: drawings, and the block's size in each.
const STRIKE := [1.15, 1.06]
## The burn's boil: the block's place on the page, two drawings each (HUD units).
const BOIL := [Vector2(0, 0), Vector2(0.7, -0.5), Vector2(-0.5, 0.4)]
## The smoke curl after it burns out.
const SMOKE_TIME := 0.58
const SMOKE_SCALE := 1.0
## A tongue at full height, and the base of the Woodcut flames (box 15 x 24).
const FLAME_BOX := Vector2(15, 24)
const FLAME_FOOT := Vector2(4.6, 22.5)
const FLAME_RIM := 1.4

const OUTLINE := "M3 6 L17 2.4 L24 4.2 L38 0.8 L52 3.4 L62 1.2 L64 15 L61.4 27 L63.6 41 L57 49.4 L41 47.2 L27 50 L11 47.6 L1.4 43 L0 29 L2.2 17Z"
## Two nicks in the edge, so it is a cut block and not a card.
const NICKS := "M64 31 L57.4 33.6 L63.2 35.2Z M0.6 22 L6.2 23.4 L1.2 25.4Z"
## The claws, first to fill first: [root above the top edge, tip, half width, bow].
## Uneven on purpose: lengths, widths, gaps and bows all differ.
const CLAWS := [
	[Vector2(30.5, -1.6), Vector2(7.0, 40.0), 2.1, 3.0],
	[Vector2(43.0, -2.0), Vector2(17.5, 44.2), 2.5, 3.6],
	[Vector2(56.0, -0.6), Vector2(33.5, 43.0), 1.9, 2.6],
]

var rage: Node = null

var _t := 0.0
var _frame := -1
var _px := 0.0
var _prints := {}
var _steps := -1
var _active := false
var _can := false
var _flash := 99.0
var _strike := 99.0
var _smoke := 99.0
var _moving := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var s := UiKit.settings()
	if s != null and s.has_signal("device_changed"):
		s.connect("device_changed", func(_d: int) -> void: queue_redraw())
	# Struck and burnt out in the very frame Rage turns, with the Adults' print.
	if rage != null and is_instance_valid(rage):
		rage.connect("rage_started", _on_started)
		rage.connect("rage_ended", _on_ended)


func _on_started() -> void:
	_strike = 0.0
	_active = true
	_can = false
	_steps = steps_of(float(rage.get("level")), true)
	queue_redraw()


func _on_ended() -> void:
	_smoke = 0.0
	_active = false
	_steps = 0
	queue_redraw()


## Prints one drawing a frame ahead of need, so a step, a flash or the strike never
## waits on its print.
func _warm() -> void:
	if DisplayServer.get_name() == "headless" or _px <= 0.0:
		return
	var most := STEPS * CLAWS_N
	for steps in most + 1:
		for exchanged in [false, true]:
			if not _prints.has("block/%d/%s" % [steps, "red" if exchanged else "ink"]):
				_print_block(steps, exchanged)
				return
	for pick in 5:
		if not _prints.has("flame/flame_%d" % pick):
			_print_flame(pick, false)
			return
	for pick in 2:
		if not _prints.has("flame/flame_low_%d" % pick):
			_print_flame(pick, true)
			return


func _live() -> bool:
	if rage == null or not is_instance_valid(rage):
		return false
	var game: Node = rage.get("game")
	var d: Node = game.get("director") if game != null else null
	return d != null and not bool(d.call("has_ended"))


## The steps shown (0..18): filling, whole steps reached; burning, steps not yet gone.
static func steps_of(level: float, burning: bool) -> int:
	var n := float(STEPS * CLAWS_N)
	return clampi(ceili(level * n - 0.0001) if burning else floori(level * n + 0.0001), 0, STEPS * CLAWS_N)


func _process(delta: float) -> void:
	if not _live():
		if visible:
			hide()
		return
	if not visible:
		show()
	if get_tree().paused:
		return
	_warm()
	var real := minf(delta / maxf(0.05, Engine.time_scale), 0.1)
	_t += real
	_flash += real
	_strike += real
	_smoke += real
	var active: bool = rage.get("active")
	var can: bool = rage.get("can_fire")
	var steps := steps_of(float(rage.get("level")), active)
	if active and not _active:
		_strike = 0.0
	elif _active and not active:
		_smoke = 0.0
	elif not active and _steps >= 0 and steps / STEPS > _steps / STEPS:
		_flash = 0.0
	var changed := steps != _steps or active != _active or can != _can
	_steps = steps
	_active = active
	_can = can
	var frame := floori(_t * FPS)
	var moving := active or _flash < FLASH or _smoke < SMOKE_TIME
	# Once the last smoke or flash drawing is over, draw the plain block again.
	if changed or (moving and frame != _frame) or (_moving and not moving):
		_frame = frame
		queue_redraw()
	_moving = moving


func _draw() -> void:
	if _steps < 0 or not _live():
		return
	_fit()
	var calm := UiKit.reduce_motion()
	var red := false
	var zoom := 1.0
	var drawing := 0
	if _active and _strike < (0.25 if calm else STRIKE.size() / FPS):
		red = true
		drawing = floori(_strike * FPS)
		zoom = 1.0 if calm else float(STRIKE[mini(drawing, STRIKE.size() - 1)])
	elif not _active and _flash < FLASH:
		drawing = floori(_flash * FPS)
		red = drawing <= 2 if calm else drawing in RED_BEATS
		zoom = 1.12 if drawing == 0 and not calm else 1.0
	var s := SCALE * zoom
	var at := AT + BOX * SCALE * 0.5 - BOX * s * 0.5
	if _active and not red and not calm:
		at += BOIL[(_frame / 2) % BOIL.size()]
	var tex := _print_block(_steps, red)
	if tex != null:
		draw_texture_rect(tex, Rect2(at - Vector2.ONE * Woodcut.PAD * s, (BOX + Vector2.ONE * Woodcut.PAD * 2.0) * s), false)
	if _active and not red:
		_draw_flames(at, s, calm)
	elif not _active and _smoke < SMOKE_TIME:
		_draw_smoke(at, s, calm)
	if _can and not _active:
		_draw_key()


## A tongue on the root of each claw that still holds red: tall while the claw is
## nearly full, lower as it drains, the last ember from the low flames.
func _draw_flames(at: Vector2, s: float, calm: bool) -> void:
	for i in CLAWS_N:
		var held := clampi(_steps - i * STEPS, 0, STEPS)
		if held <= 0:
			continue
		var low := held <= 2
		var tall := 1.0 if held >= 5 else (0.82 if held >= 3 else 0.74)
		var n := 2 if low else 5
		var pick := 0 if calm else (floori(_frame * 0.5) + i if low else _frame + i * 2) % n
		var tex := _print_flame(pick, low)
		if tex == null:
			continue
		var claw: Array = CLAWS[i]
		var foot := _spine(claw, EDGE_T) + Vector2(0.0, 1.2)
		var fs := s * tall
		var origin := at + foot * s - FLAME_FOOT * fs
		draw_texture_rect(tex, Rect2(origin - Vector2.ONE * Woodcut.PAD * fs, (FLAME_BOX + Vector2.ONE * Woodcut.PAD * 2.0) * fs), false)


## A black curl leaves the first claw's root and rises, two drawings each.
func _draw_smoke(at: Vector2, s: float, calm: bool) -> void:
	var beat := floori(_smoke * FPS)
	var claw: Array = CLAWS[0]
	var foot := _spine(claw, EDGE_T)
	var ss := s * SMOKE_SCALE
	var rise := 0.0 if calm else beat * 1.6
	var where := at + foot * s - Vector2(5.0, 33.0) * ss - Vector2(0.0, rise)
	Woodcut.draw(self, "smoke_%d" % (0 if calm else (beat / 2) % 2), where, ss)


## The key's own name beside the block, plain words on the street.
func _draw_key() -> void:
	var text := UiKit.prompt("rage")
	var font := UiKit.body_font()
	var size_px := 14
	var from := AT + Vector2(BOX.x * SCALE + 9.0, BOX.y * SCALE * 0.5 + 5.0)
	draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, 5, Woodcut.INK_COLOR)
	draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, Woodcut.BONE_COLOR)


# -------------------------------------------------------------------------- cuts
static func _spine(claw: Array, t: float) -> Vector2:
	var root: Vector2 = claw[0]
	var tip: Vector2 = claw[1]
	var d := tip - root
	var bend := (root + tip) * 0.5 + Vector2(d.y, -d.x).normalized() * float(claw[3])
	var u := 1.0 - t
	return root * u * u + bend * 2.0 * u * t + tip * t * t


## The side of the claw toward the top left, where the light lies.
static func _up(claw: Array, t: float) -> Vector2:
	var along := (_spine(claw, minf(1.0, t + 0.01)) - _spine(claw, maxf(0.0, t - 0.01))).normalized()
	return Vector2(-along.y, along.x)


## Half the claw's width: it opens fast where it went in and dies to a point.
static func _half(claw: Array, t: float) -> float:
	return float(claw[2]) * sin(PI * pow(clampf(t, 0.0, 1.0), 0.62)) * (1.12 - 0.35 * t)


static func _xy(p: Vector2) -> String:
	return "%.2f %.2f" % [p.x, p.y]


static func _ribbon(top: PackedStringArray, low: PackedStringArray) -> String:
	var out := "M" + " L".join(top)
	for i in range(low.size() - 1, -1, -1):
		out += " L" + low[i]
	return out + "Z"


## A claw's cut, whole.
static func gash(claw: Array) -> String:
	var top := PackedStringArray()
	var low := PackedStringArray()
	for i in SAMPLES + 1:
		var t := float(i) / SAMPLES
		var c := _spine(claw, t)
		var n := _up(claw, t)
		var w := _half(claw, t)
		top.append(_xy(c + n * w))
		low.append(_xy(c - n * w))
	return _ribbon(top, low)


## The red in a claw `share` full: in its lower side, from the top edge, running to a
## point where it stops.
static func blood(claw: Array, share: float) -> String:
	var to := lerpf(EDGE_T, 1.0, share)
	var top := PackedStringArray()
	var low := PackedStringArray()
	for i in SAMPLES + 1:
		var t := lerpf(EDGE_T, to, float(i) / SAMPLES)
		var c := _spine(claw, t)
		var n := _up(claw, t)
		var w := _half(claw, t) * pow(clampf((to - t) / 0.12, 0.0, 1.0), 0.5)
		top.append(_xy(c + n * w * (2.0 * RED_SHARE - 1.0)))
		low.append(_xy(c - n * w))
	return _ribbon(top, low)


## The block's layers with `steps` of red: [path, colour, rim] (rim strokes in bone).
## `exchanged`: ink and red change places (the flash and the strike).
static func layers(steps: int, exchanged: bool) -> Array:
	var mass := Woodcut.RED if exchanged else Woodcut.INK
	var fill := Woodcut.INK if exchanged else Woodcut.RED
	var cuts := PackedStringArray([NICKS])
	var red := PackedStringArray()
	for i in CLAWS_N:
		cuts.append(gash(CLAWS[i]))
		var held := clampi(steps - i * STEPS, 0, STEPS)
		if held > 0:
			red.append(blood(CLAWS[i], float(held) / STEPS))
	var out := [[OUTLINE, Woodcut.BONE, RIM], [OUTLINE, mass, 0.0], [" ".join(cuts), Woodcut.BONE, 0.0]]
	if not red.is_empty():
		out.append([" ".join(red), fill, 0.0])
	return out


# ------------------------------------------------------------------------ prints
func _fit() -> void:
	var px := snappedf(Woodcut.pixel_scale(self), 0.125)
	if not is_equal_approx(px, _px):
		_px = px
		_prints.clear()


func _print_block(steps: int, exchanged: bool) -> Texture2D:
	var key := "block/%d/%s" % [steps, "red" if exchanged else "ink"]
	if not _prints.has(key):
		# Printed at the strike's size, so it is never stretched.
		_prints[key] = raster(BOX, layers(steps, exchanged), maxf(0.25, _px * SCALE * float(STRIKE[0])))
	return _prints[key]


## The Woodcut flames re-inked as fire is cut: a red tongue, a black rim, a bone heart.
func _print_flame(pick: int, low: bool) -> Texture2D:
	var name := "flame_low_%d" % pick if low else "flame_%d" % pick
	var key := "flame/" + name
	if not _prints.has(key):
		var spec: Array = Woodcut.STAMPS[name]
		var parts: Array = spec[1]
		var shape: String = parts[0][0]
		var heart: String = parts[1][0]
		_prints[key] = raster(FLAME_BOX, [[shape, Woodcut.INK, FLAME_RIM], [shape, Woodcut.RED, 0.0], [heart, Woodcut.BONE, 0.0]], maxf(0.25, _px * SCALE))
	return _prints[key]


## Layers [path, colour, rim] over `box` grown by the stamp's pad; a rim is a stroke in
## the layer's own colour (Woodcut.raster's rims are always bone).
static func raster(box: Vector2, parts: Array, px: float) -> ImageTexture:
	var room := Rect2(Vector2.ZERO, box).grow(Woodcut.PAD)
	var svg := PackedStringArray(['<svg xmlns="http://www.w3.org/2000/svg" width="%.3f" height="%.3f" viewBox="%.3f %.3f %.3f %.3f">' % [
			room.size.x, room.size.y, room.position.x, room.position.y, room.size.x, room.size.y]])
	for l: Array in parts:
		if float(l[2]) > 0.0:
			svg.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.3f" stroke-linejoin="round" fill-rule="evenodd"/>' % [l[0], l[1], l[1], float(l[2]) * 2.0])
		else:
			svg.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [l[0], l[1]])
	svg.append("</svg>")
	var img := Image.new()
	if img.load_svg_from_string("".join(svg), px) != OK:
		return null
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
