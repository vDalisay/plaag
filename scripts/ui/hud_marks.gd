## Every HUD mark, drawn in one pass from woodcut stamps: the
## Exterminator's head and Infection gauge (top centre, while one lives), the
## Lead Rat's ribs (under it, while it matters) and its health mark in the
## upper left (hud_health.gd), the Colony under the health mark's head and the
## bell under that, and the counts that come and go (bottom left).
## The HUD writes the fields; nothing here reads the game except the camera.
class_name HudMarks
extends Control

signal wounded(current: float, maximum: float)

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const UNIT := 2.0 / 3.0
const ROW_SHOW := 2.6
const BIRTH_SHOW := 1.8
const BELL_SHOW := 6.0
## The year beside the bell at a toll: it counts up from the last over YEAR_COUNT,
## holds YEAR_HOLD and fades over YEAR_FADE. "AD 563", plain, nothing round it.
const YEAR_COUNT := 1.2
const YEAR_HOLD := 2.0
const YEAR_FADE := 1.2
const YEAR_TYPE := 44.0
const RIBS_SHOW := 3.5
const FADE := 0.45
const HEAD := 1.95 * UNIT

# The Colony
var adults := -1:
	set(v):
		if v > adults and adults >= 0:
			_adult_pop = 1.0
		adults = v
var born := 0              # Pups in the current birth pulse
var _born_left := 0.0
var _adult_pop := 0.0
# Contextual counts: kind -> [value, seconds left, pop]
var rows := {}
# Alarm
var tier := 0
var _bell_left := 0.0
var _bell_pop := 0.0
var _year_from := 0
var _year_to := 0
var _year_t := -1.0             # seconds since the toll; under 0 it is not shown
# The Lead Rat
var health := 0.0
var max_health := 0.0
var rat: Node3D
var _ribs_left := RIBS_SHOW
var _ribs_pop := 0.0
# The Exterminator
var ward_caption := ""
var boss_kind := ""        # "", "catcher" or "doctor"
var boss_value := 0.0      # 0..100
var boss_struck_until := 0
var boss_pressure := 0.0   # 0..1
var boss_open := false     # overwhelmed: the Infection sticks
var boss_net := 0.0
var _boss_alpha := 0.0
var _boss_drawn := "catcher"
var _boss_pop := 0.0
var _t := 0.0
var _last_drawing := -1
# The Lead Rat's health mark, and the wound cut in from the page's edge.
const HudHealth := preload("res://scripts/ui/hud_health.gd")
const WoundRim := preload("res://scripts/ui/wound_rim.gd")
var mark: Control
var rim: WoundRim
var _struck_at := -1000
var _biter: Node
## Where the health mark's head stands. Blight's tail loops round it from behind
## (meter_loop.gd is cut for the head standing here); the Colony and the bell stand
## under it.
const HEAD_AT := Vector2(32, 20)
## Blight's tail runs along the top; what stands at the top centre stands under it.
var top_room := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top_room = 14.0
	rim = WoundRim.new()
	add_child(rim)
	mark = HudHealth.make()
	mark.position = HEAD_AT
	add_child(mark)


func show_count(kind: String, value: int) -> void:
	rows[kind] = [value, ROW_SHOW, 1.0]


func birth(n: int) -> void:
	born = (born if _born_left > 0.0 else 0) + n
	_born_left = BIRTH_SHOW


func ring(pop := true) -> void:
	_bell_left = BELL_SHOW
	if pop:
		_bell_pop = 1.0


## A toll of Vigilance: the year counts up from `from` to `to` beside the bell.
func show_year(from: int, to: int) -> void:
	_year_from = from
	_year_to = to
	_year_t = 0.0


func hurt() -> void:
	_ribs_left = RIBS_SHOW
	_ribs_pop = 1.0
	if mark != null and Time.get_ticks_msec() - _struck_at > 120:
		struck()


## The Lead Rat's wound, drawn. `from_dir` points on the page from the
## Lead Rat to where the blow came from; ZERO when it came from nowhere. The rim is
## cut in from that side, the health mark cracks and jolts. Call it at the blow; the
## hurt() of the same blow then adds nothing.
func struck(from_dir := Vector2.ZERO) -> void:
	if mark == null:
		return
	_struck_at = Time.get_ticks_msec()
	rim.struck(from_dir)
	mark.struck(from_dir)


func boss_break() -> void:
	_boss_pop = 1.0


## Where a flying payout of `kind` lands, in this control's space.
func count_target(kind: String) -> Vector2:
	return _row_at(kind) + Vector2(14, 16) * UNIT


func bottom_of_top() -> float:
	# The health mark stands there too, and Blight's tail along the top.
	return (112.0 if _boss_alpha > 0.0 or mark != null else 24.0) * UNIT + top_room


func _process(delta: float) -> void:
	_t += delta
	_born_left = maxf(0.0, _born_left - delta)
	_bell_left = maxf(0.0, _bell_left - delta)
	if _year_t >= 0.0:
		_year_t += delta
		if _year_t > YEAR_COUNT + YEAR_HOLD + YEAR_FADE:
			_year_t = -1.0
	_adult_pop = maxf(0.0, _adult_pop - delta * 5.0)
	_bell_pop = maxf(0.0, _bell_pop - delta * 3.0)
	_ribs_pop = maxf(0.0, _ribs_pop - delta * 3.5)
	_boss_pop = maxf(0.0, _boss_pop - delta * 2.5)
	if mark != null:
		mark.health = health
		mark.max_health = max_health
		if rat != _biter and rat != null and is_instance_valid(rat):
			_biter = rat
			if rat.get("_bite") != null:
				rat.get("_bite").connect(&"bit", func(_target: Node3D) -> void: mark.call(&"snapped"))
	for k: String in rows:
		rows[k][1] = maxf(0.0, rows[k][1] - delta)
		rows[k][2] = maxf(0.0, rows[k][2] - delta * 5.0)
	if health < max_health - 0.01:
		_ribs_left = RIBS_SHOW
	else:
		_ribs_left = maxf(0.0, _ribs_left - delta)
	if boss_kind != "":
		_boss_drawn = boss_kind
	_boss_alpha = move_toward(_boss_alpha, 1.0 if boss_kind != "" else 0.0, delta / FADE)
	var camera := get_viewport().get_camera_3d()
	var drawing := floori(Time.get_ticks_msec() * 0.024)
	if camera == null or camera.size < 55.0 or drawing != _last_drawing:
		queue_redraw()
	_last_drawing = drawing


func _draw() -> void:
	_draw_boss()
	_draw_ribs()
	_draw_colony()
	_draw_rows()
	_draw_bell()
	_draw_year()


func _pop(v: float, amount: float) -> float:
	return 1.0 if UiKit.reduce_motion() else 1.0 + amount * v * v


func _fade(left: float) -> Color:
	return Color(1, 1, 1, clampf(left / FADE, 0.0, 1.0))


# ------------------------------------------------------------------ top centre
func _draw_boss() -> void:
	if _boss_alpha <= 0.0:
		return
	var tint := Color(1, 1, 1, _boss_alpha)
	var head := HEAD * _pop(_boss_pop, 0.22)
	var w := 31.0 * HEAD
	var track := 190.0 * UNIT
	var gap := 18.0 * UNIT
	var at := Vector2((size.x - w - gap - track) * 0.5, 34.0 * UNIT + top_room)
	var face := at - Vector2(31, 35) * (head - HEAD) * 0.5
	if boss_open and not UiKit.reduce_motion() and fmod(_t, 0.5) < 0.25:
		face.x += 1.5
	var struck := boss_struck_until > Time.get_ticks_msec()
	Woodcut.draw(self, _boss_drawn, face, head, tint.lerp(Color(Woodcut.RED_COLOR, _boss_alpha), 0.32) if struck else tint)
	# The bubo swells as the swarm presses on him, and stands open when he breaks.
	var b := HEAD * (0.8 + 1.0 * (1.0 if boss_open else clampf(boss_pressure, 0.0, 1.0)))
	var neck: Vector2 = face + {"catcher": Vector2(17, 24), "doctor": Vector2(20, 30)}.get(_boss_drawn, Vector2(22, 24)) * head
	Woodcut.draw(self, "bubo", neck - Vector2(3, 3) * b, b, tint)
	# The Infection gauge: a cut slot that fills in the enemy's ink.
	var g0 := at + Vector2(w + gap, 40.0 * UNIT)
	var th := 10.0 * UNIT
	_bar(g0, track, th, clampf(boss_value / 100.0, 0.0, 1.0), _boss_alpha, struck)
	if ward_caption != "":
		preload("res://scripts/modes/endless/bosses/ward.gd").draw_bar(self, g0, track, th, tint)
	if boss_net < -0.05 and not boss_open and boss_value > 0.5:
		# Cleanse: bone nicks crawl back along the fill.
		var fill := track * clampf(boss_value / 100.0, 0.0, 1.0)
		for i in 3:
			var x := fill - fmod(floorf(_t * 12.0) * 1.5 + i * 9.0, 27.0) * UNIT * 1.4
			if x > 4.0 * UNIT:
				draw_line(g0 + Vector2(x, 2.0 * UNIT), g0 + Vector2(x - 3.0 * UNIT, th - 2.0 * UNIT), Color(Woodcut.BONE_COLOR, _boss_alpha), 1.6, true)


## A hand-cut gauge: bone rim, ink frame, bone slot, filled in the enemy's ink.
func _bar(at: Vector2, w: float, h: float, share: float, alpha: float, struck: bool) -> void:
	var rim := 2.3
	var inset := 1.6
	# The gauge is his, so it fills in his ink; a blow flashes the slot in it.
	var his := EnemyInk.bright()
	if EnemyInk.on:
		_quad(at - Vector2.ONE * rim * 1.8, w + rim * 3.6, h + rim * 3.6, Color(Woodcut.INK_COLOR, alpha))
	_quad(at - Vector2.ONE * rim, w + rim * 2.0, h + rim * 2.0, Color(Woodcut.BONE_COLOR, alpha))
	_quad(at, w, h, Color(Woodcut.INK_COLOR, alpha))
	if share < 1.0:
		_quad(at + Vector2.ONE * inset, w - inset * 2.0, h - inset * 2.0, Color(his if struck else Woodcut.BONE_COLOR, alpha))
	if share > 0.0:
		_quad(at + Vector2.ONE * inset, maxf(3.0, (w - inset * 2.0) * share), h - inset * 2.0, Color(Woodcut.BONE_COLOR if struck else his, alpha))


## A strip with a bowed edge and a slanted end, so it never looks ruled.
func _quad(at: Vector2, w: float, h: float, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at + Vector2(1.0, 0.0), at + Vector2(w * 0.5, 0.0), at + Vector2(w, 0.0),
		at + Vector2(w - 2.0, h), at + Vector2(w * 0.45, h), at + Vector2(0.0, h)]), c)


# ------------------------------------------------------------------ the Lead Rat
func _draw_ribs() -> void:
	if mark != null or _ribs_left <= 0.0 or max_health <= 0.0 or rat == null or not is_instance_valid(rat):
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(rat.global_position):
		return
	var feet := get_global_transform().affine_inverse() * cam.unproject_position(rat.global_position)
	# Clear of it as the view closes in and it grows on the page.
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		feet.y += maxf(0.0, size.y / cam.size - 29.0) * 0.5
	var total := ceili(max_health)
	var sound := ceili(health - 0.001)
	var s := 2.05 * UNIT * _pop(_ribs_pop, 0.25)
	var gap := 6.8 * s
	if sound <= maxi(1, total / 4) and not UiKit.reduce_motion() and fmod(_t, 0.7) < 0.17:
		s *= 1.06
	var per := mini(total, 12)
	var tint := _fade(_ribs_left)
	for i in total:
		var row := i / per
		var n := mini(per, total - row * per)
		var off := (i % per) - (n - 1) * 0.5
		var at := feet + Vector2((off - 0.5) * gap, 14.0 + (24.0 + row * 34.0) * UNIT + absf(off) * 0.5 * UNIT)
		if i < sound:
			Woodcut.draw(self, "rib", at, s, tint)
		else:
			Woodcut.draw(self, "rib_lost", at + Vector2(0, 1.5 * s), s, tint)


# ------------------------------------------------------------------ under the head
## The Colony's count, under the health mark's head.
func _colony_at() -> Vector2:
	return HEAD_AT + Vector2(4, 166)


## The bell and the year it tolled, under the Colony's count.
func _bell_at() -> Vector2:
	return HEAD_AT + Vector2(10, 205)


func _draw_colony() -> void:
	if adults < 0:
		return
	var at := _colony_at()
	Woodcut.draw(self, "rat", at, 1.65 * UNIT)
	var s := 1.28 * UNIT * _pop(_adult_pop, 0.12)
	var w := Woodcut.number(self, str(adults), at + Vector2(95, 0) * UNIT - Vector2(0, 15.0 * (s - 1.28 * UNIT)), s)
	if _born_left > 0.0:
		var k := 1.0 - _born_left / BIRTH_SHOW
		var lift := 0.0 if UiKit.reduce_motion() else -10.0 * k
		Woodcut.number(self, "+%d" % born, at + Vector2(95, -9.0 + lift) * UNIT + Vector2(w + 10.0 * UNIT, 0), 0.96 * UNIT, _fade(_born_left))


func _row_at(kind: String) -> Vector2:
	var x: float = {"pestilence": 46.0, "bones": 186.0}.get(kind, 46.0)
	return Vector2(x * UNIT, size.y - 232.0 * UNIT)


func _draw_rows() -> void:
	for kind: String in rows:
		var r: Array = rows[kind]
		if r[1] <= 0.0:
			continue
		var tint := _fade(r[1])
		var at := _row_at(kind)
		var s := 1.35 * UNIT * _pop(r[2], 0.18)
		Woodcut.draw(self, kind, at, s, tint)
		Woodcut.number(self, str(r[0]), at + Vector2(Woodcut.size(kind).x * 1.35 + 12.0, 3.0) * UNIT, 0.96 * UNIT, tint)


func _draw_bell() -> void:
	var alpha := clampf(_bell_left / FADE, 0.0, 1.0)
	if alpha <= 0.0:
		return
	var tint := Color(1, 1, 1, alpha)
	var at := _bell_at()
	if _bell_pop > 0.0 and not UiKit.reduce_motion():
		at.x += sin(floorf(_t * 12.0) * 2.1) * 2.0 * _bell_pop
	Woodcut.draw(self, "bell_%d" % clampi(tier, 0, 3), at, 1.40 * UNIT * _pop(_bell_pop, 0.25), tint)


## The year the toll reached, beside the bell, in the HUD's type: ink, a bone rim.
func _draw_year() -> void:
	if _year_t < 0.0:
		return
	var k := 1.0 if UiKit.reduce_motion() else clampf(_year_t / YEAR_COUNT, 0.0, 1.0)
	# The count slows into the new year, a whole year at a time.
	var year := roundi(lerpf(float(_year_from), float(_year_to), 1.0 - (1.0 - k) * (1.0 - k)))
	var alpha := clampf(_year_t / 0.3, 0.0, 1.0) * clampf(1.0 - (_year_t - YEAR_COUNT - YEAR_HOLD) / YEAR_FADE, 0.0, 1.0)
	if alpha <= 0.0:
		return
	var bell := _bell_at()
	var baseline := bell + Vector2(Woodcut.size("bell_0").x * 1.40 + 16.0, 36.0) * UNIT
	var text := "AD %d" % year
	var font := UiKit.display_font()
	var size_px := roundi(YEAR_TYPE * UNIT)
	draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, roundi(9 * UNIT), Color(Woodcut.BONE_COLOR, alpha))
	draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, Color(Woodcut.INK_COLOR, alpha))
