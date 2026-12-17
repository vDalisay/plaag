## Every HUD mark, drawn in separate blocks from woodcut stamps: the
## bosses' top-centre draining layered bar(s) (while an Exterminator, Church foe
## or Area end boss lives), the Lead Rat's ribs (under it, while it matters) and
## its health mark in the upper left (hud_health.gd), the Colony under the health
## mark's head and the bell under that, and the counts that come and go (bottom
## left). The HUD writes the fields; nothing here reads the game except the camera.
class_name HudMarks
extends Control

signal wounded(current: float, maximum: float)

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const RunClock := preload("res://scripts/game/run_clock.gd")
## ward.gd is loaded when the bar first draws a Ward, not preloaded: it pulls in
## scripts that name autoloads, and the quick checks load this script without them.
var _ward_script: GDScript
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
## Top-centre boss bar layout in HUD logical units (1280x720 at 1920x1080,
## 1720x720 at 3440x1440, hud_scale = 1.0). Sits just under the Blight tail.
const BOSS_MAX_BARS := 2
const BOSS_TOP_OFFSET := 30.0
const BOSS_WIDTH_FRAC := 0.50
const BOSS_WIDTH_MIN := 280.0
const BOSS_WIDTH_MAX := 760.0
const BOSS_SIDE_CLEAR := 270.0
const BOSS_PRIMARY_H := 16.0
const BOSS_PRIMARY_NAME_SIZE := 22
const BOSS_PRIMARY_NAME_ASCENT := 17.0
const BOSS_PRIMARY_NAME_GAP := 24.0
const BOSS_PRIMARY_LAYER_STEP := 5.5
const BOSS_PRIMARY_LAYER_INSET := 6.0
const BOSS_PRIMARY_WARD_SIZE := 16
const BOSS_PRIMARY_EMBLEM := 0.85
const BOSS_PRIMARY_RIM := 2.4
const BOSS_PRIMARY_INSET := 1.8
const BOSS_SECONDARY_FRAC := 0.72
const BOSS_SECONDARY_H := 9.0
const BOSS_SECONDARY_NAME_SIZE := 15
const BOSS_SECONDARY_NAME_ASCENT := 12.0
const BOSS_SECONDARY_NAME_GAP := 17.0
const BOSS_SECONDARY_LAYER_STEP := 3.5
const BOSS_SECONDARY_LAYER_INSET := 4.5
const BOSS_SECONDARY_WARD_SIZE := 13
const BOSS_SECONDARY_EMBLEM := 0.55
const BOSS_SECONDARY_RIM := 1.8
const BOSS_SECONDARY_INSET := 1.4
const BOSS_STACK_GAP := 10.0
## The boss bar's cuts (cut_bar.gd), in shares of its slot: slivers of light along the
## top of the fill [from, to], gouges up from below [at, how deep].
const BOSS_SLIVERS := [[0.04, 0.21], [0.47, 0.53], [0.66, 0.79]]
const BOSS_GOUGES := [[0.17, 0.80], [0.43, 0.55], [0.71, 0.92]]
const CutBar := preload("res://scripts/ui/cut_bar.gd")

# Keep the original exposure times. Between boils a change to the
# count or bars also advances any pop, flash or fade still on screen.
enum { BARS = 1, RIBS = 2, COLONY = 4, ROWS = 8, BELL = 16, YEAR = 32 }
var _changed := 0
var _moving := 0
var _ribs: Node2D
var _colony: Node2D
var _rows: Node2D
var _bell: Node2D
var _year: Node2D

# The Colony
var followers := -1:
	set(v):
		if v > followers and followers >= 0:
			_follower_pop = 1.0
		if followers != v:
			_changed |= COLONY
		followers = v
var cap := -1:
	set(v):
		if v > cap and cap >= 0:
			_cap_pop = 1.0
		if cap != v:
			_changed |= COLONY
		cap = v
var _cap_pop := 0.0
var born := 0              # Pups in the current birth pulse
var _born_left := 0.0
var _follower_pop := 0.0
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
# Bosses (up to BOSS_MAX_BARS: primary big bar + secondary thin bar)
var boss_bars: Array[Dictionary] = []
var ward_caption := ""
var boss_kind := ""
var boss_value := 0.0      # 0..100
var boss_struck_until := 0
var boss_pressure := 0.0   # 0..1
var boss_open := false     # overwhelmed / exposed: the Infection sticks
var boss_net := 0.0
var _boss_alpha := 0.0
var _boss_drawn := "catcher"
var _boss_pop := 0.0
var _boss_drawn_entries: Array[Dictionary] = []
var _slot_alphas: Array[float] = [0.0, 0.0]
var _boss_pops := {}       # instance id -> pop 0..1
var _boss_was_open := {}   # instance id -> bool
var _t := 0.0
var _last_drawing := -1
var _feet := Vector2.INF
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
## Room a mode's own mark takes under the Colony's count (Endless: Rage's); the bell
## and its year stand under that.
var colony_room := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top_room = 14.0
	# The bars stay on the parent. The children follow in paint order,
	# underneath the existing wound rim and health mark.
	_ribs = _block(_draw_ribs)
	_colony = _block(_draw_colony)
	_rows = _block(_draw_rows)
	_bell = _block(_draw_bell)
	_year = _block(_draw_year)
	resized.connect(_boil)
	rim = WoundRim.new()
	add_child(rim)
	mark = HudHealth.make()
	mark.position = HEAD_AT
	add_child(mark)


func _block(paint: Callable) -> Node2D:
	var block := Node2D.new()
	block.draw.connect(_paint.bind(paint, block))
	add_child(block)
	return block


func _paint(paint: Callable, block: Node2D) -> void:
	var start := Time.get_ticks_usec() if PerfCounters.on else 0
	paint.call(block)
	if PerfCounters.on:
		PerfCounters.add(&"hud_draw", Time.get_ticks_usec() - start)


func _boil() -> void:
	_changed |= COLONY
	if not _boss_drawn_entries.is_empty():
		_changed |= BARS
	if mark == null:
		_changed |= RIBS
	if not rows.is_empty():
		_changed |= ROWS
	if _bell_left > 0.0:
		_changed |= BELL
	if _year_t >= 0.0:
		_changed |= YEAR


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
	if mark != null and RunClock.now_ms() - _struck_at > 120:
		struck()


## The Lead Rat's wound, drawn. `from_dir` points on the page from the
## Lead Rat to where the blow came from; ZERO when it came from nowhere. The rim is
## cut on all four edges, the health mark still cracks towards the blow. Call it at the blow; the
## hurt() of the same blow then adds nothing.
func struck(from_dir := Vector2.ZERO) -> void:
	if mark == null:
		return
	_struck_at = RunClock.now_ms()
	var settings := UiKit.settings()
	if settings == null or float(settings.get("screen_shake")) > 0.0:
		rim.struck()
	mark.struck(from_dir)


func boss_break() -> void:
	_boss_pop = 1.0


## Splits Infection (0..100) into draining layers at `thresholds` (e.g. [40, 75] ->
## 3 layers: 0-40, 40-75, 75-100). `share` drains 1 -> 0 as Infection rises within
## the active layer; `below` is how many layers remain beneath it.
static func layer_state(value: float, thresholds: Array) -> Dictionary:
	var cuts: Array[float] = []
	for raw: Variant in thresholds:
		var t := float(raw)
		if t > 0.0 and t < 100.0 and not cuts.has(t):
			cuts.append(t)
	cuts.sort()
	var bounds: Array[float] = [0.0]
	bounds.append_array(cuts)
	bounds.append(100.0)
	var v := clampf(value, 0.0, 100.0)
	var total := bounds.size() - 1
	var idx := total - 1
	for i in total:
		if v + 0.0001 < bounds[i + 1]:
			idx = i
			break
	var lo := bounds[idx]
	var hi := bounds[idx + 1]
	var span := maxf(0.001, hi - lo)
	return {
		"layer": idx,
		"total": total,
		"below": maxi(0, total - 1 - idx),
		"share": clampf((hi - v) / span, 0.0, 1.0),
	}


## Updates the active boss bar entries (up to BOSS_MAX_BARS: primary + secondary).
func set_boss_bars(entries: Array[Dictionary]) -> void:
	if entries.is_empty() and boss_bars.is_empty():
		return
	var count := mini(entries.size(), BOSS_MAX_BARS)
	var next_bars: Array[Dictionary] = []
	var alive_ids := {}
	for i in count:
		var entry := entries[i]
		next_bars.append(entry)
		var bid := int(entry.get("id", 0))
		alive_ids[bid] = true
		var is_open := bool(entry.get("open", false))
		var was_open := bool(_boss_was_open.get(bid, false))
		if is_open and not was_open:
			_boss_pops[bid] = 1.0
			if i == 0:
				boss_break()
		_boss_was_open[bid] = is_open
	for bid: Variant in _boss_was_open.keys():
		if not alive_ids.has(bid):
			_boss_was_open.erase(bid)
			_boss_pops.erase(bid)
	# If the secondary boss was promoted to primary, drop its stale secondary ghost immediately.
	if next_bars.size() == 1 and _boss_drawn_entries.size() >= 2:
		if int(_boss_drawn_entries[1].get("id", 0)) == int(next_bars[0].get("id", -1)):
			_slot_alphas[1] = 0.0
			_boss_drawn_entries.resize(1)
	if boss_bars != next_bars:
		_changed |= BARS
	boss_bars = next_bars
	if not boss_bars.is_empty():
		var primary := boss_bars[0]
		boss_kind = String(primary.get("kind", ""))
		boss_value = float(primary.get("value", 0.0))
		boss_struck_until = int(primary.get("struck_until", 0))
		boss_pressure = float(primary.get("pressure", 0.0))
		boss_open = bool(primary.get("open", false))
		boss_net = float(primary.get("net", 0.0))
		ward_caption = String(primary.get("ward_caption", ""))
		_boss_drawn = boss_kind if boss_kind != "" else _boss_drawn
		# HUD supplies fresh entries. Keep the last of each slot for its fade.
		for i in count:
			if i == _boss_drawn_entries.size():
				_boss_drawn_entries.append(boss_bars[i])
			else:
				_boss_drawn_entries[i] = boss_bars[i]
	else:
		boss_kind = ""
		ward_caption = ""
		boss_open = false
		boss_net = 0.0


## Instance id of the boss currently occupying the primary big bar (0 if none).
func primary_boss_id() -> int:
	return int(boss_bars[0].get("id", 0)) if not boss_bars.is_empty() else 0


## Primary boss bar track rect in HUD logical units (just under the Blight tail).
func primary_bar_rect() -> Rect2:
	var view := size if size.x > 1.0 and size.y > 1.0 else Vector2(1280.0, 720.0)
	var avail := maxf(BOSS_WIDTH_MIN, view.x - BOSS_SIDE_CLEAR * 2.0)
	var w := minf(clampf(view.x * BOSS_WIDTH_FRAC, BOSS_WIDTH_MIN, BOSS_WIDTH_MAX), avail)
	var x := (view.x - w) * 0.5
	var y := top_room + BOSS_TOP_OFFSET + BOSS_PRIMARY_NAME_GAP
	return Rect2(Vector2(x, y), Vector2(w, BOSS_PRIMARY_H))


## Secondary (thin) boss bar track rect beneath the primary boss block.
func secondary_bar_rect(primary_bottom: float) -> Rect2:
	var view := size if size.x > 1.0 and size.y > 1.0 else Vector2(1280.0, 720.0)
	var pri := primary_bar_rect()
	var w := maxf(BOSS_WIDTH_MIN * 0.72, pri.size.x * BOSS_SECONDARY_FRAC)
	var x := (view.x - w) * 0.5
	var y := primary_bottom + BOSS_STACK_GAP + BOSS_SECONDARY_NAME_GAP
	return Rect2(Vector2(x, y), Vector2(w, BOSS_SECONDARY_H))


func _slot_bottom(slot_idx: int, bar_rect: Rect2, entry: Dictionary) -> float:
	var raw_thresholds: Variant = entry.get("thresholds", [])
	var cuts_in: Array = raw_thresholds if raw_thresholds is Array else []
	var state := layer_state(float(entry.get("value", 0.0)), cuts_in)
	var below := int(state["below"])
	var step := BOSS_PRIMARY_LAYER_STEP if slot_idx == 0 else BOSS_SECONDARY_LAYER_STEP
	var edge_rim := BOSS_PRIMARY_RIM if slot_idx == 0 else BOSS_SECONDARY_RIM
	var stack_bottom := bar_rect.end.y + float(below) * step + edge_rim + 1.5
	var cap := String(entry.get("ward_caption", ""))
	if cap != "":
		var ward_px := BOSS_PRIMARY_WARD_SIZE if slot_idx == 0 else BOSS_SECONDARY_WARD_SIZE
		return stack_bottom + float(ward_px) + 8.0
	return stack_bottom


## Bounding rect covering all visible top-centre boss bars (empty if none visible).
func boss_bar_bounds() -> Rect2:
	if _slot_alphas[0] <= 0.0 or _boss_drawn_entries.is_empty():
		return Rect2()
	var pri := primary_bar_rect()
	var top_y := top_room + BOSS_TOP_OFFSET
	var bottom_y := _slot_bottom(0, pri, _boss_drawn_entries[0])
	if _slot_alphas[1] > 0.0 and _boss_drawn_entries.size() >= 2:
		var sec := secondary_bar_rect(bottom_y)
		bottom_y = _slot_bottom(1, sec, _boss_drawn_entries[1])
	var left_pad := 52.0
	return Rect2(Vector2(pri.position.x - left_pad, top_y), Vector2(pri.size.x + left_pad + 12.0, bottom_y - top_y))


## Where a flying payout of `kind` lands, in this control's space.
func count_target(kind: String) -> Vector2:
	return _row_at(kind) + Vector2(14, 16) * UNIT


func bottom_of_top() -> float:
	# The health mark stands there too, and Blight's tail along the top.
	var base := (112.0 if _boss_alpha > 0.0 or mark != null else 24.0) * UNIT + top_room
	var box := boss_bar_bounds()
	return maxf(base, box.end.y + 6.0) if box.has_area() else base


func _process(delta: float) -> void:
	var start := Time.get_ticks_usec() if PerfCounters.on else 0
	_update_marks(delta)
	if PerfCounters.on:
		PerfCounters.add(&"marks", Time.get_ticks_usec() - start)


func _update_marks(delta: float) -> void:
	# Check before decrementing so the final, empty drawing also clears.
	if _born_left > 0.0 or _cap_pop > 0.0 or _follower_pop > 0.0:
		_moving |= COLONY
	if _bell_left > 0.0:
		_moving |= BELL
	if _year_t >= 0.0:
		_moving |= YEAR
	if mark == null and _ribs_left > 0.0:
		_moving |= RIBS
	_t += delta
	_born_left = maxf(0.0, _born_left - delta)
	_bell_left = maxf(0.0, _bell_left - delta)
	if _year_t >= 0.0:
		_year_t += delta
		if _year_t > YEAR_COUNT + YEAR_HOLD + YEAR_FADE:
			_year_t = -1.0
	_cap_pop = maxf(0.0, _cap_pop - delta * 5.0)
	_follower_pop = maxf(0.0, _follower_pop - delta * 5.0)
	_bell_pop = maxf(0.0, _bell_pop - delta * 3.0)
	_ribs_pop = maxf(0.0, _ribs_pop - delta * 3.5)
	_boss_pop = maxf(0.0, _boss_pop - delta * 2.5)
	for bid: Variant in _boss_pops.keys():
		_boss_pops[bid] = maxf(0.0, float(_boss_pops[bid]) - delta * 2.5)
	if mark != null:
		mark.health = health
		mark.max_health = max_health
		if rat != _biter and rat != null and is_instance_valid(rat):
			_biter = rat
			if rat.get("_bite") != null:
				rat.get("_bite").connect(&"bit", func(_target: Node3D) -> void: mark.call(&"snapped"))
	for k: String in rows:
		if rows[k][1] > 0.0:
			_moving |= ROWS
		rows[k][1] = maxf(0.0, rows[k][1] - delta)
		rows[k][2] = maxf(0.0, rows[k][2] - delta * 5.0)
	if health < max_health - 0.01:
		_ribs_left = RIBS_SHOW
	else:
		_ribs_left = maxf(0.0, _ribs_left - delta)
	if boss_kind != "":
		_boss_drawn = boss_kind
	for slot_idx in BOSS_MAX_BARS:
		var want := 1.0 if slot_idx < boss_bars.size() else 0.0
		if _slot_alphas[slot_idx] != want:
			_moving |= BARS
		_slot_alphas[slot_idx] = move_toward(_slot_alphas[slot_idx], want, delta / FADE)
	_boss_alpha = _slot_alphas[0]
	var feet := Vector2.INF
	if mark == null and _ribs_left > 0.0 and is_instance_valid(rat):
		var camera := get_viewport().get_camera_3d()
		if camera and not camera.is_position_behind(rat.global_position):
			feet = _rib_anchor(camera)
	var drawing := floori(RunClock.now_ms() * 0.012)
	if feet != _feet:
		_feet = feet
		_changed |= RIBS
	if drawing != _last_drawing:
		_last_drawing = drawing
		_boil()
	if _changed == 0:
		return
	var repaint := _changed | _moving
	_changed = 0
	_moving = 0
	if repaint & BARS:
		queue_redraw()
	if repaint & RIBS:
		_ribs.queue_redraw()
	if repaint & COLONY:
		_colony.queue_redraw()
	if repaint & ROWS:
		_rows.queue_redraw()
	if repaint & BELL:
		_bell.queue_redraw()
	if repaint & YEAR:
		_year.queue_redraw()


func _draw() -> void:
	var start := Time.get_ticks_usec() if PerfCounters.on else 0
	_draw_boss()
	if PerfCounters.on:
		PerfCounters.add(&"hud_draw", Time.get_ticks_usec() - start)


func _pop(v: float, amount: float) -> float:
	return 1.0 if UiKit.reduce_motion() else 1.0 + amount * v * v


func _fade(left: float) -> Color:
	return Color(1, 1, 1, clampf(left / FADE, 0.0, 1.0))


# ------------------------------------------------------------------ top centre
func _draw_boss() -> void:
	if _slot_alphas[0] <= 0.0 or _boss_drawn_entries.is_empty():
		return
	var pri_entry := _boss_drawn_entries[0]
	var pri_rect := primary_bar_rect()
	var pri_bottom := _draw_boss_slot(0, pri_rect, top_room + BOSS_TOP_OFFSET, pri_entry, _slot_alphas[0])
	if _slot_alphas[1] > 0.0 and _boss_drawn_entries.size() >= 2:
		var sec_entry := _boss_drawn_entries[1]
		var sec_rect := secondary_bar_rect(pri_bottom)
		_draw_boss_slot(1, sec_rect, pri_bottom + BOSS_STACK_GAP, sec_entry, _slot_alphas[1])


func _draw_boss_slot(slot_idx: int, bar_rect: Rect2, block_top: float, entry: Dictionary, alpha: float) -> float:
	var is_primary := slot_idx == 0
	var tint := Color(1, 1, 1, alpha)
	var font := UiKit.display_font()
	var name_px := BOSS_PRIMARY_NAME_SIZE if is_primary else BOSS_SECONDARY_NAME_SIZE
	var name_ascent := BOSS_PRIMARY_NAME_ASCENT if is_primary else BOSS_SECONDARY_NAME_ASCENT
	var layer_step := BOSS_PRIMARY_LAYER_STEP if is_primary else BOSS_SECONDARY_LAYER_STEP
	var layer_inset := BOSS_PRIMARY_LAYER_INSET if is_primary else BOSS_SECONDARY_LAYER_INSET
	var edge_rim := BOSS_PRIMARY_RIM if is_primary else BOSS_SECONDARY_RIM
	var inset := BOSS_PRIMARY_INSET if is_primary else BOSS_SECONDARY_INSET
	var ward_px := BOSS_PRIMARY_WARD_SIZE if is_primary else BOSS_SECONDARY_WARD_SIZE
	var emblem_base := BOSS_PRIMARY_EMBLEM if is_primary else BOSS_SECONDARY_EMBLEM

	var boss_name := String(entry.get("title", ""))
	if boss_name != "":
		var name_outline := maxi(5, roundi(float(name_px) * 0.34))
		var name_pos := Vector2(bar_rect.position.x, block_top + name_ascent)
		draw_string_outline(font, name_pos, boss_name, HORIZONTAL_ALIGNMENT_CENTER, bar_rect.size.x, name_px, name_outline, Color(Woodcut.BONE_COLOR, alpha))
		draw_string(font, name_pos, boss_name, HORIZONTAL_ALIGNMENT_CENTER, bar_rect.size.x, name_px, Color(Woodcut.INK_COLOR, alpha))

	var raw_thresholds: Variant = entry.get("thresholds", [])
	var cuts_in: Array = raw_thresholds if raw_thresholds is Array else []
	var state := layer_state(float(entry.get("value", 0.0)), cuts_in)
	var share := float(state["share"])
	var below := int(state["below"])
	var struck_now := int(entry.get("struck_until", 0)) > RunClock.now_ms()
	var is_open := bool(entry.get("open", false))
	var net := float(entry.get("net", 0.0))

	if struck_now or is_open or net < -0.05 or _boss_pop > 0.0 or float(_boss_pops.get(entry.get("id", 0), 0.0)) > 0.0:
		_moving |= BARS
	_draw_layered_bar(
		bar_rect.position,
		bar_rect.size.x,
		bar_rect.size.y,
		share,
		below,
		layer_step,
		layer_inset,
		edge_rim,
		inset,
		alpha,
		struck_now,
		net,
		is_open,
	)

	# Existing woodcut head emblem on the left end of the bar (when one exists for this kind).
	var stamp_key := String(entry.get("kind", ""))
	if stamp_key != "" and Woodcut.STAMPS.has(stamp_key):
		var bid := int(entry.get("id", 0))
		var pop_val := float(_boss_pops.get(bid, _boss_pop if is_primary else 0.0))
		var s := emblem_base * _pop(pop_val, 0.18)
		var box_sz := Woodcut.size(stamp_key)
		var head_pos := Vector2(
			bar_rect.position.x - box_sz.x * emblem_base - (12.0 if is_primary else 8.0),
			bar_rect.position.y + bar_rect.size.y * 0.5 - box_sz.y * emblem_base * 0.54,
		) - box_sz * (s - emblem_base) * 0.5
		if is_open and not UiKit.reduce_motion() and fmod(_t, 0.5) < 0.25:
			head_pos.x += 1.5
		Woodcut.draw(self, stamp_key, head_pos, s, tint)

	var stack_bottom := bar_rect.end.y + float(below) * layer_step + edge_rim + 1.5
	var cap := String(entry.get("ward_caption", ""))
	var is_warded := bool(entry.get("ward_active", false)) or cap != ""
	if is_warded:
		if _ward_script == null:
			_ward_script = load("res://scripts/modes/endless/bosses/ward.gd") as GDScript
		_ward_script.call("draw_bar", self, bar_rect.position, bar_rect.size.x, bar_rect.size.y, tint, cap, stack_bottom + float(ward_px) + 2.0, ward_px)
		if cap != "":
			return stack_bottom + float(ward_px) + 8.0
	return stack_bottom


## Hand-cut draining boss bar: stacked remaining layers step down behind the
## active bar in deeper enemy ink; the active layer empties right-to-left over a
## dark ink trough as Infection rises, flashing bone on a hit.
func _draw_layered_bar(
	at: Vector2,
	w: float,
	h: float,
	share: float,
	below: int,
	layer_step: float,
	layer_inset: float,
	edge_rim: float,
	inset: float,
	alpha: float,
	struck_now: bool,
	net: float,
	is_open: bool,
) -> void:
	# The layers still to come: shorter blocks stacked behind, each a step lower, their
	# slots in the enemy's deeper ink.
	for k in range(below, 0, -1):
		var off_x := float(k) * layer_inset
		var lw := maxf(24.0, w - off_x * 2.0)
		var lat := Vector2(at.x + off_x, at.y + float(k) * layer_step)
		CutBar.strip(self, lat, lw, h, edge_rim, 0.0, EnemyInk.mark(), alpha)
		draw_colored_polygon(CutBar.fill(lat + Vector2.ONE * inset, maxf(2.0, lw - inset * 2.0), maxf(2.0, h - inset * 2.0), 1.0), Color(EnemyInk.mark(), alpha))

	# The block, and the fill in the slot cut into it.
	var o := at + Vector2.ONE * inset
	var inner_w := maxf(0.0, w - inset * 2.0)
	var inner_h := maxf(2.0, h - inset * 2.0)
	CutBar.strip(self, at, w, h, edge_rim, 0.0, EnemyInk.bright(), alpha)
	if share > 0.0001 and inner_w > 0.0:
		var fill_w := maxf(3.0, inner_w * clampf(share, 0.0, 1.0))
		draw_colored_polygon(CutBar.fill(o, inner_w, inner_h, fill_w / inner_w), Color(EnemyInk.bright(), alpha))
		var ink := Color(Woodcut.INK_COLOR, alpha)
		var bone := Color(Woodcut.BONE_COLOR, alpha)
		# The knife's light along the top of what is left, and its gouges up from below,
		# at uneven places and lengths, so the strip reads cut, not ruled.
		for cut: Array in BOSS_SLIVERS:
			CutBar.sliver(self, o, inner_w * float(cut[0]), inner_w * float(cut[1]), inner_h * 0.28, maxf(1.4, inner_h * 0.24), fill_w - inner_h * 0.6, bone)
		for cut: Array in BOSS_GOUGES:
			var nx := inner_w * float(cut[0])
			if nx < fill_w - inner_h:
				CutBar.nick(self, o, nx, inner_h, inset, float(cut[1]), maxf(2.0, inner_h * 0.42), ink)
		if struck_now:
			# A hit flashes bone at the draining end only: under a long fight the bar
			# stays in the enemy's ink (docs/adr/0008) instead of reading white.
			var nick := minf(fill_w, maxf(6.0, inner_h * 1.8))
			var lean := minf(inner_h * 0.45, 3.0)
			draw_colored_polygon(PackedVector2Array([o + Vector2(fill_w - nick, 0.0), o + Vector2(minf(fill_w + lean * 0.5, inner_w), 0.0),
				o + Vector2(maxf(fill_w - lean * 0.5, fill_w - nick + 1.0), inner_h), o + Vector2(fill_w - nick - lean, inner_h)]), bone)
		if net < -0.05 and not is_open and share < 0.995:
			# Cleanse: bone slivers crawl back along the fill while the boss recovers.
			for i in 3:
				var nx := fill_w - fmod(floorf(_t * 12.0) * 1.5 + float(i) * 9.0, 27.0) * UNIT * 1.4
				if nx > 4.0 * UNIT:
					Woodcut.slash(self, o + Vector2(nx, 0.5), o + Vector2(nx - 3.0 * UNIT, inner_h - 0.5), 1.1, bone)
	# A nick of bone up into the block, under the fill or the empty slot alike.
	CutBar.nick(self, at, w * 0.37, h, edge_rim, 0.55, maxf(2.6, h * 0.22), Color(Woodcut.BONE_COLOR, alpha))


# ------------------------------------------------------------------ the Lead Rat
func _rib_anchor(cam: Camera3D) -> Vector2:
	var feet := get_global_transform().affine_inverse() * cam.unproject_position(rat.global_position)
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		feet.y += maxf(0.0, size.y / cam.size - 29.0) * 0.5
	return feet


func _draw_ribs(block: Node2D) -> void:
	if mark != null or _ribs_left <= 0.0 or max_health <= 0.0 or rat == null or not is_instance_valid(rat):
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(rat.global_position):
		return
	var feet := _rib_anchor(cam)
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
			Woodcut.draw(block, "rib", at, s, tint)
		else:
			Woodcut.draw(block, "rib_lost", at + Vector2(0, 1.5 * s), s, tint)


# ------------------------------------------------------------------ under the head
## The Colony's count, under the health mark's head.
func _colony_at() -> Vector2:
	return HEAD_AT + Vector2(4, 166)


## The bell and the year it tolled, under the Colony's count.
func _bell_at() -> Vector2:
	return HEAD_AT + Vector2(10, 205 + colony_room)


func _draw_colony(block: Node2D) -> void:
	if followers < 0:
		return
	var at := _colony_at()
	Woodcut.draw(block, "rat", at, 1.65 * UNIT)
	var base := 1.28 * UNIT
	var next := at + Vector2(95, 0) * UNIT
	var s := base * _pop(_follower_pop, 0.12)
	next.x += Woodcut.number(block, str(followers), next - Vector2(0, 15.0 * (s - base)), s)
	next.x += Woodcut.number(block, " / ", next, base)
	s = base * _pop(_cap_pop, 0.12)
	next.x += Woodcut.number(block, str(cap), next - Vector2(0, 15.0 * (s - base)), s)
	if _born_left > 0.0:
		var k := 1.0 - _born_left / BIRTH_SHOW
		var lift := 0.0 if UiKit.reduce_motion() else -10.0 * k
		Woodcut.number(block, "+%d" % born, next + Vector2(10.0, -9.0 + lift) * UNIT, 0.96 * UNIT, _fade(_born_left))


func _row_at(kind: String) -> Vector2:
	var x: float = {"pestilence": 46.0, "bones": 186.0}.get(kind, 46.0)
	return Vector2(x * UNIT, size.y - 232.0 * UNIT)


func _draw_rows(block: Node2D) -> void:
	for kind: String in rows:
		var r: Array = rows[kind]
		if r[1] <= 0.0:
			continue
		var tint := _fade(r[1])
		var at := _row_at(kind)
		var s := 1.35 * UNIT * _pop(r[2], 0.18)
		Woodcut.draw(block, kind, at, s, tint)
		Woodcut.number(block, str(r[0]), at + Vector2(Woodcut.size(kind).x * 1.35 + 12.0, 3.0) * UNIT, 0.96 * UNIT, tint)


func _draw_bell(block: Node2D) -> void:
	var alpha := clampf(_bell_left / FADE, 0.0, 1.0)
	if alpha <= 0.0:
		return
	var tint := Color(1, 1, 1, alpha)
	var at := _bell_at()
	if _bell_pop > 0.0 and not UiKit.reduce_motion():
		at.x += sin(floorf(_t * 12.0) * 2.1) * 2.0 * _bell_pop
	Woodcut.draw(block, "bell_%d" % clampi(tier, 0, 3), at, 1.40 * UNIT * _pop(_bell_pop, 0.25), tint)


## The year the toll reached, beside the bell, in the HUD's type: ink, a bone rim.
func _draw_year(block: Node2D) -> void:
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
	block.draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, roundi(9 * UNIT), Color(Woodcut.BONE_COLOR, alpha))
	block.draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, Color(Woodcut.INK_COLOR, alpha))
