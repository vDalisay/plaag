## World feedback drawn over the 3D view and under the HUD panels: the HUD adds
## it as its first child, full screen and unscaled, so world points map 1:1
## through camera.unproject_position.
## * Damage numbers (Settings.damage_numbers) sum street Infection per person
##   over NUMBER_WINDOW. One number speaks for close neighbours. A Swipe makes
##   the sum larger and bone, with the usual rise and rim. Resisted hits keep
##   their own style. At most NUMBER_MAX alive, oldest replaced first.
## * Boss emblems, including the Journeyman's bar, and siege engine wear.
## * Flying payouts (Nodebuster): add_payout() pops a currency icon at the
##   world point and flies it on a curve to `target_for.call(kind)` (the
##   HUD's wallet counter) in FLY_TIME s, then emits `landed(kind, amount)`.
##   At most FLY_MAX in flight; beyond that the amount joins the newest icon of
##   that kind. With reduced motion it lands at once. pending(kind) is what is
##   still in the air, so the HUD shows the wallet minus that.
## * Off-screen arrow: while a living Exterminator (group "exterminator") is
##   off-screen, an ink arrow with a small skull at the screen edge (inside
##   the safe margin) points at it.
## * Hit vignette: flash_hit() darkens the screen edges with ink for 0.35 s.
## Missing camera / nodes simply draw nothing.
class_name WorldOverlay
extends Control

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const RunClock := preload("res://scripts/game/run_clock.gd")
const CutBar := preload("res://scripts/ui/cut_bar.gd")

signal landed(kind: String, amount: int)

const BAR_RIM := 1.5
const JOURNEYMAN_BAR := Vector2(54, 6)
const SIEGE_BAR := Vector2(74, 7)
const NUMBER_WINDOW := 0.35
const NUMBER_RISE := 20.0
const NUMBER_TIME := 0.7
const NUMBER_MAX := 24
const SWIPE_SIZE := roundi(UiKit.SIZE_BODY * 1.3)
const SWIPE_INK := Color("f4e6c3")
const NUMBER_HEIGHT := 3.1
const FLY_TIME := 0.6
const FLY_POP := 0.12
const FLY_MAX := 12
const FLY_ICON := 22.0
## Payouts start this high above the person (u).
const FLY_HEIGHT := 1.6
const SAFE_MARGIN := 24.0
const ARROW_INSET := 30.0
const VIGNETTE_TIME := 0.35
const VIGNETTE_DEPTH := 110.0

## kind -> screen position of its wallet counter (set by the HUD).
var target_for: Callable
## The off-screen arrow stays below this y (the HUD's top bar), set by the HUD.
var top_inset := 0.0

var _time := 0.0
var _last_drawing := -1
var _camera_transform := Transform3D()
var _projection := Projection()
var _had_camera := false
var _empty := false
var _pending: Dictionary[int, Hit] = {}   # life_id -> one open window
var _closing: Array[int] = []
var _numbers: Array[Hit] = []
var _flights: Array = []    # [kind: String, amount: int, from: Vector2, age: float, bend: float]
var _vignette := 0.0
var _font: Font
@onready var _settings := UiKit.settings()


class Hit:
	var meter: InfectionComponent
	var world: Vector3
	var amount := 0.0
	var swipe := false
	var resisted := false
	var started: float
	var text: String


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_priority = 1001  # sample the camera after the recorder zoom
	_font = UiKit.body_font()
	add_to_group(&"infection_feedback")


func _process(delta: float) -> void:
	var started := Time.get_ticks_usec() if PerfCounters.on else 0
	_time += delta
	if _vignette > 0.0:
		_vignette = maxf(0.0, _vignette - delta)
	_step_numbers()
	var i := 0
	while i < _flights.size():
		var f: Array = _flights[i]
		f[3] += delta
		if f[3] >= FLY_TIME:
			_flights.remove_at(i)
			queue_redraw()
			landed.emit(f[0], f[1])
		else:
			i += 1
	var cam := get_viewport().get_camera_3d()
	var drawing := floori(_time * 12.0)
	# Keep the world anchors glued to the camera, including pans between poses.
	var moved := _had_camera != (cam != null)
	_had_camera = cam != null
	if cam:
		var view := cam.get_camera_transform()
		var projection := cam.get_camera_projection()
		moved = moved or view != _camera_transform or projection != _projection
		_camera_transform = view
		_projection = projection
	if moved or drawing != _last_drawing:
		if not _empty or not _nothing_to_draw(cam):
			queue_redraw() # including the first empty frame, to clear the old commands
		elif PerfCounters.on:
			PerfCounters.add(&"overlay_skip_count", 1)
	_last_drawing = drawing
	if PerfCounters.on:
		PerfCounters.add(&"overlay", Time.get_ticks_usec() - started)


# ---------------------------------------------------------------------- API
## Called by the meter before death, even for the Crowd's pooled members.
func add_hit(meter: InfectionComponent, amount: float) -> void:
	if not _numbers_on():
		return
	var world := _number_anchor(meter.get_parent() as Node3D)
	if not world.is_finite():
		return
	var hit: Hit = _pending.get(meter.life_id)
	if hit == null:
		hit = Hit.new()
		hit.meter = meter
		hit.started = _time
		_pending[meter.life_id] = hit
	hit.amount += amount
	hit.swipe = hit.swipe or BiteComponent.lead_biting
	hit.resisted = not meter.is_overwhelmed() and meter.get_parent().is_in_group(&"exterminator")
	hit.world = world


func _number_anchor(target: Node3D) -> Vector3:
	if not target or target.is_in_group(&"indoors"):
		return Vector3.INF  # The house shows its own Bites.
	# An Abomination can hold someone out of reach of the townsfolk targeting group.
	if not target.is_in_group(&"townsfolk") and not target.is_in_group(&"crowd"):
		return Vector3.INF
	if target.has_method(&"number_anchor"):
		return target.number_anchor(NUMBER_HEIGHT)
	return target.global_position + Vector3.UP * NUMBER_HEIGHT


## A currency payout earned at `world_pos`: flies an icon to the wallet.
func add_payout(kind: String, amount: int, world_pos: Vector3) -> void:
	if amount <= 0:
		return
	var cam := get_viewport().get_camera_3d()
	var to := _target(kind)
	if UiKit.reduce_motion() or cam == null or to == Vector2.INF:
		landed.emit(kind, amount)
		return
	var at := world_pos + Vector3.UP * FLY_HEIGHT
	if cam.is_position_behind(at):
		landed.emit(kind, amount)
		return
	if _flights.size() >= FLY_MAX:
		for j in range(_flights.size() - 1, -1, -1):
			if _flights[j][0] == kind:
				_flights[j][1] += amount
				return
		landed.emit(kind, amount)
		return
	var from := cam.unproject_position(at)
	queue_redraw()
	_flights.append([kind, amount, from, 0.0, randf_range(0.6, 1.0) * (1.0 if randf() < 0.5 else -1.0)])


## What of `kind` is still flying to the wallet.
func pending(kind: String) -> int:
	var n := 0
	for f: Array in _flights:
		if f[0] == kind:
			n += int(f[1])
	return n


## Lands every icon still in the air (the Round ended).
func land_all() -> void:
	for f: Array in _flights:
		landed.emit(f[0], f[1])
	if not _flights.is_empty():
		queue_redraw()
	_flights.clear()


## The ink vignette at the screen edges (the Lead Rat was hit).
func flash_hit() -> void:
	queue_redraw()
	_vignette = VIGNETTE_TIME


## Which way on the page a blow on the Lead Rat came from; ZERO from nowhere.
func blow_side(origin: Vector3, feet: Vector3) -> Vector2:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not origin.is_finite():
		return Vector2.ZERO
	var off := cam.unproject_position(origin) - cam.unproject_position(feet)
	return off.normalized() if off.length_squared() > 0.01 else Vector2.ZERO


func _numbers_on() -> bool:
	return _settings == null or _settings.damage_numbers


func _step_numbers() -> void:
	if _pending.is_empty() and _numbers.is_empty():
		return
	if not _numbers_on():
		_pending.clear()
		_numbers.clear()
		queue_redraw()
		return
	while not _numbers.is_empty() and _time - _numbers[0].started >= NUMBER_TIME:
		_numbers.pop_front()
		queue_redraw()
	for id: int in _pending:
		# Windows open in insertion order. Further hits never extend them.
		if _time - _pending[id].started < NUMBER_WINDOW:
			break
		_closing.append(id)
	if _closing.is_empty():
		return
	var crowd := get_tree().get_first_node_in_group(&"crowd_host") != null
	for id in _closing:
		var hit := _pending[id]
		_pending.erase(id)
		# Follow a moving person until print time. If gone or replaced, use
		# the last impact, even when the killing blow was the only hit.
		if is_instance_valid(hit.meter) and hit.meter.life_id == id and hit.meter.is_inside_tree() and not hit.meter.is_dead():
			var world := _number_anchor(hit.meter.get_parent() as Node3D)
			if world.is_finite():
				hit.world = world
		hit.meter = null
		_spawn_number(hit, crowd)
	_closing.clear()


func _spawn_number(hit: Hit, crowd: bool) -> void:
	if hit.resisted and hit.amount < 0.8:
		return  # The shield already shows Cleanse resisting.
	if crowd:
		# In a press one number speaks for its neighbours. Give the Swipe
		# the spot even if a nearby Adult's window closed first.
		for i in _numbers.size():
			var other := _numbers[i]
			if _time - other.started < 0.3 and other.world.distance_squared_to(hit.world) < 1.7:
				if not hit.swipe or other.swipe:
					return
				_numbers.remove_at(i)
				break
	if _numbers.size() >= NUMBER_MAX:
		_numbers.pop_front()
	hit.text = "+%.1f%%" % hit.amount if hit.resisted or hit.amount < 1.0 else "+%d%%" % roundi(hit.amount)
	hit.started = _time
	_numbers.append(hit)
	queue_redraw()


func _target(kind: String) -> Vector2:
	if not target_for.is_valid():
		return Vector2.INF
	var v: Variant = target_for.call(kind)
	return v if v is Vector2 else Vector2.INF


# ---------------------------------------------------------------------- drawing
# Keep this list alongside _draw. Pending damage has no ink yet. Closing
# a window or landing a flight also invalidates the canvas directly.
func _nothing_to_draw(cam: Camera3D) -> bool:
	if not _numbers.is_empty() or not _flights.is_empty() or _vignette > 0.0:
		return false
	if not cam:
		return true
	var tree := get_tree()
	if tree.has_group(&"piper_lanes") or tree.has_group(&"exterminator"):
		return false
	var host := tree.get_first_node_in_group(&"crowd_host")
	if host and ((host.siege and not host.siege.engines.is_empty()) or not host.call("edge_marks").is_empty()):
		return false
	return not is_instance_valid(_prompt_house(tree.get_first_node_in_group(&"colony")))


func _draw() -> void:
	var started := Time.get_ticks_usec() if PerfCounters.on else 0
	var cam := get_viewport().get_camera_3d()
	# Only trust a blank canvas after actually clearing it. A payout or hit
	# can also request a redraw between camera samples.
	_empty = _nothing_to_draw(cam)
	if _empty:
		if PerfCounters.on:
			PerfCounters.add(&"overlay_draw", Time.get_ticks_usec() - started)
		return
	if cam != null:
		_draw_music(cam)
		_draw_hide_prompt(cam)
		_draw_siege(cam)
		_draw_boss_emblem(cam)
		_draw_numbers(cam)
		_draw_boss_arrow(cam)
		_draw_edge_marks(cam)
	_draw_flights()
	if _vignette > 0.0:
		_draw_vignette(_vignette / VIGNETTE_TIME)
	if PerfCounters.on:
		PerfCounters.add(&"overlay_draw", Time.get_ticks_usec() - started)


## The Piper's tune, kept above even a packed Colony (the user's call of 2026-12-16): a
## stave of five lines cut straight along its lane, its two edges the lane's own and
## never wandering, square-cut at both ends by a bar. The tune writes itself along it
## as he plays (piper.gd Melody.written): the three inner lines, the bars a measure
## apart and the notes, square heads on stems. Ink on bone, nothing round; the enemy's
## ink only on the heads about to take, from the Piper outwards (Melody.struck).
func _draw_music(cam: Camera3D) -> void:
	const INK := Color("191512")
	const BONE := Color("f4e6c3")
	const CUTS := 16
	var px := clampf(size.y / 720.0, 0.9, 2.0)
	for lane in get_tree().get_nodes_in_group(&"piper_lanes"):
		if not lane.is_active():
			continue
		var written: float = lane.written
		var at := func(along: float, across: float) -> Vector2:
			var p: Vector2 = _music_at(lane, along, across)
			return cam.unproject_position(Vector3(p.x, 0.0, p.y))
		var lines: Array[PackedVector2Array] = []
		var widths: Array[float] = []
		for l in 5:
			var reach := 1.0 if l in [0, 4] else written
			var path := PackedVector2Array()
			for c in CUTS + 1:
				var along := float(c) / CUTS
				if along > reach:
					path.append(at.call(reach, l / 4.0))
					break
				path.append(at.call(along, l / 4.0))
			if path.size() > 1:
				lines.append(path)
				widths.append(3.0 if l in [0, 4] else 1.6)
		for bar in 5:
			var along := bar / 4.0
			if bar in [1, 2, 3] and along > written:
				continue
			lines.append(PackedVector2Array([at.call(along, 0.0), at.call(along, 1.0)]))
			widths.append(4.0 if bar in [0, 4] else 2.4)
		for i in lines.size():
			draw_polyline(lines[i], BONE, (widths[i] + 2.6) * px, true)
		for i in lines.size():
			draw_polyline(lines[i], INK, widths[i] * px, true)
		# The notes: a head 0.4 m square on its line or space, its stem in toward the middle.
		var half: float = lane.half
		for head: Vector2 in lane.heads:
			if head.x > written:
				continue
			var c: Vector2 = _music_at(lane, head.x, head.y / 8.0)
			var way: Vector2 = _music_at(lane, minf(head.x + 0.01, 1.0), head.y / 8.0) - _music_at(lane, maxf(head.x - 0.01, 0.0), head.y / 8.0)
			way = way.normalized()
			var out := Vector2(-way.y, way.x)
			# The line `out` runs toward the stave's 0 edge or away from it.
			if (_music_at(lane, head.x, 0.0) - c).dot(out) < 0.0:
				out = -out
			var s := 0.2
			var corners := PackedVector2Array()
			for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var g := c + (way * k.x + out * k.y) * s
				corners.append(cam.unproject_position(Vector3(g.x, 0.0, g.y)))
			var inward := 1.0 if head.y > 4.0 else -1.0
			var root := c + way * s + out * s * inward
			var tip := root + out * inward * minf(0.9, half * 0.9)
			var stem := PackedVector2Array([cam.unproject_position(Vector3(root.x, 0.0, root.y)), cam.unproject_position(Vector3(tip.x, 0.0, tip.y))])
			var takes: bool = lane.struck >= 0.72 + 0.28 * head.x
			var rim := corners.duplicate()
			rim.append(corners[0])
			draw_polyline(rim, BONE, 2.6 * px, true)
			draw_polyline(stem, BONE, 4.4 * px, true)
			draw_colored_polygon(corners, EnemyInk.bright() if takes else INK)
			draw_polyline(rim, INK, 1.2 * px, true)
			draw_polyline(stem, INK, 2.0 * px, true)


## A point of the Piper's stave on the street (x, z): `along` its lane 0..1, `across`
## it 0..1 from one edge to the other, between its fixed outline's two sides.
func _music_at(lane: Node, along: float, across: float) -> Vector2:
	var outline: PackedVector2Array = lane.outline
	var steps := outline.size() / 2 - 1
	var x := clampf(along, 0.0, 1.0) * steps
	var i := mini(floori(x), steps - 1)
	var f := x - i
	var one := outline[i].lerp(outline[i + 1], f)
	var other := outline[outline.size() - 1 - i].lerp(outline[outline.size() - 2 - i], f)
	return one.lerp(other, across)


## Diegetic world-space Cleanse Shield & Swarm Pressure ring over living Exterminators.
func _draw_boss_emblem(cam: Camera3D) -> void:
	for n: Node in get_tree().get_nodes_in_group("exterminator"):
		var b := n as Node3D
		if b == null or not is_instance_valid(b) or b.get("is_beaten") == true:
			continue
		var inf := b.get_node_or_null("Infection")
		if inf == null:
			continue
		var crown_h: float = float(b.get("crown")) if b.get("crown") is float else 3.3
		var head := b.global_position + (cam.global_basis.y * (crown_h * 1.25) if b.has_method("is_exposed") else Vector3(0.0, crown_h, 0.0))
		if cam.is_position_behind(head):
			continue
		var c := cam.unproject_position(head)
		# Over the hat of one who towers, in the inks of the street.
		var towering: bool = crown_h > 4.0
		if b.has_method("is_exposed"):
			towering = true
			c.y -= 16.0
		elif towering:
			c.y -= 52.0
		if b.has_meta("journeyman"):
			var jval: float = float(inf.get("value")) if inf.get("value") is float else 0.0
			var jstruck: int = int(inf.get("struck_until")) if inf.get("struck_until") is int else 0
			if jval > 0.0 or jstruck > RunClock.now_ms():
				_cut_bar(c + Vector2(0.0, 4.0), JOURNEYMAN_BAR, jval * 0.01, jstruck)
				c.y -= 18.0
		var pressure := float(inf.call("cleanse_pressure")) if inf.has_method("cleanse_pressure") else 0.0
		var over := bool(inf.call("is_overwhelmed")) if inf.has_method("is_overwhelmed") else false
		if b.has_method("is_exposed"):
			over = b.is_exposed()
		var r := 13.0
		draw_circle(c, r, Color(UiKit.PANEL_FILL, 0.85))
		draw_arc(c, r, 0.0, TAU, 24, Color(UiKit.INK, 0.5), 2.0, true)
		if pressure > 0.02:
			var pcol := EnemyInk.bright() if over else UiKit.INK if towering else EnemyInk.mark()
			draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * clampf(pressure, 0.0, 1.0), 24, pcol, 3.0, true)
		var sh := PackedVector2Array([
			c + Vector2(-5, -6), c + Vector2(5, -6),
			c + Vector2(5, 1), c + Vector2(0, 7), c + Vector2(-5, 1)
		])
		if over:
			draw_colored_polygon(sh, Color(UiKit.RED, 0.9))
			draw_polyline(PackedVector2Array([c + Vector2(-3, -5), c + Vector2(1, 0), c + Vector2(3, 5)]), UiKit.PARCHMENT_LIGHT, 1.8, true)
		else:
			draw_colored_polygon(sh, EnemyInk.mark() if towering else Color(0.24, 0.48, 0.26, 0.92))
		draw_polyline(sh + PackedVector2Array([sh[0]]), UiKit.INK, 1.2, true)
		if b.has_method("dress_kind") and b.dress_kind() == "piper":
			_draw_dancers(b, c, cam)


## Keep the count on the side of the shield away from the Lead Rat's crown.
func _draw_dancers(piper: Node3D, shield: Vector2, cam: Camera3D) -> void:
	var held: int = piper.dancers.size()
	var free := held == 0
	if free and (piper.returned == 0 or piper.age - piper.returned_at > 0.85):
		return
	var lead: Node3D = piper.lead_rat()
	var left := lead != null and cam.unproject_position(lead.global_position).x > shield.x
	var at := shield + Vector2(-81.0 if left else 20.0, 0.0)
	var text := "+%d" % piper.returned if free else str(held)
	if free:
		Woodcut.draw(self, "move_scurry", at + Vector2(0, -6), 0.63)
		at.x += 26.0
	else:
		Woodcut.draw(self, "piper_note", at + Vector2(0, -10))
		at.x += 18.0
	at.y += 6.0
	draw_string_outline(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, UiKit.INK)
	draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiKit.PARCHMENT_LIGHT)


## Floating icon-driven "[E] [Door] • •" doorway prompt (Show, don't tell!).
## While Surging it marks the house the door button would Raid instead.
func _prompt_house(col: Node) -> House:
	if col == null or not col.has_method("hide_candidate"):
		return null
	# While Surging the door button Raids instead: point at that house.
	return (col.call("raid_candidate") if col.get("surging") else col.call("hide_candidate")) as House


func _draw_hide_prompt(cam: Camera3D) -> void:
	var col := get_tree().get_first_node_in_group(&"colony")
	var house := _prompt_house(col)
	var raid_mode := col != null and bool(col.get("surging"))
	if house == null or not is_instance_valid(house):
		return
	var door_pos := house.door_position + Vector3(0.0, 1.85, 0.0)
	if cam.is_position_behind(door_pos):
		return
	var p := cam.unproject_position(door_pos)
	p.y += sin(floorf(_time * 12.0) * (4.5 / 12.0)) * 3.0
	var key := UiKit.prompt("door")
	var fs := UiKit.SIZE_SMALL + 1
	var kw := _font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var living := house.living_occupants().size()
	var healthy := house.healthy_occupants().size()
	var pip_w := float(living) * 10.0 + (6.0 if living > 0 else 0.0)
	var box_w := kw + 40.0 + pip_w
	var box_h := 28.0
	var rect := Rect2(p - Vector2(box_w * 0.5, box_h), Vector2(box_w, box_h))
	draw_rect(rect.grow(1.0), Color(UiKit.INK, 0.85))
	draw_rect(rect, Color(UiKit.PARCHMENT_LIGHT, 0.95))
	draw_rect(rect, UiKit.RED if raid_mode else UiKit.AMBER, false, 2.0)
	# Keycap box
	var cap := Rect2(rect.position + Vector2(5, 4), Vector2(kw + 10.0, box_h - 8.0))
	draw_rect(cap, UiKit.INK)
	draw_string(_font, Vector2(cap.position.x + 5.0, cap.get_center().y + fs * 0.34), key, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.PARCHMENT_LIGHT)
	# Crisp Door icon (no prose word!)
	UiIcons.draw(self, "raid" if raid_mode else "door", Vector2(cap.end.x + 12.0, rect.get_center().y), 16.0, UiKit.INK)
	# Occupant pips
	var px := cap.end.x + 26.0
	var py := rect.get_center().y
	for i in living:
		var is_healthy := i < healthy
		var c := UiKit.AMBER if is_healthy else UiKit.RED
		draw_circle(Vector2(px + i * 10.0, py), 3.6, c)
		draw_arc(Vector2(px + i * 10.0, py), 3.6, 0.0, TAU, 12, UiKit.INK, 1.0, true)


## A siege engine's wear belongs to the machine, independent of its crew.
func _draw_siege(cam: Camera3D) -> void:
	var host := get_tree().get_first_node_in_group(&"crowd_host")
	if host and host.siege and not host.siege.engines.is_empty():
		for bar: Array in host.siege.bars():
			if not cam.is_position_behind(bar[0]):
				_cut_bar(cam.unproject_position(bar[0]), SIEGE_BAR, 1.0 - float(bar[1]))


func _cut_bar(at: Vector2, bar: Vector2, share: float, struck_until := 0) -> void:
	var struck := struck_until > RunClock.now_ms()
	var o := (at - bar * 0.5).round()
	CutBar.strip(self, o, bar.x, bar.y, BAR_RIM, clampf(share, 0.0, 1.0), EnemyInk.bright(), 1.0, struck)
	CutBar.nick(self, o, bar.x * 0.64, bar.y, BAR_RIM, 0.62, minf(2.6, bar.y * 0.5), Woodcut.BONE_COLOR)


func _draw_numbers(cam: Camera3D) -> void:
	if _numbers.is_empty():
		return
	var host := get_tree().get_first_node_in_group(&"crowd_host")
	var focus := Vector2.INF
	if host and is_instance_valid(host.get("lead")):
		focus = cam.unproject_position(host.get("lead").global_position + Vector3.UP)
	for num in _numbers:
		if cam.is_position_behind(num.world):
			continue
		var t := floorf((_time - num.started) * 12.0) / (12.0 * NUMBER_TIME)
		var p := cam.unproject_position(num.world) + Vector2(0, -NUMBER_RISE * t)
		var text := num.text
		var fs := UiKit.SIZE_BODY
		var col := UiKit.SEPIA if num.amount < 1.0 else UiKit.RED
		if num.resisted:
			col = UiKit.SAGE
		elif num.swipe:
			fs = SWIPE_SIZE
			col = SWIPE_INK
		var tw := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		# Lift the readout clear of the rat and its crown. The hit stays put.
		if absf(p.x - focus.x) < tw * 0.5 + 27.0 and absf(p.y - focus.y) < 60.0:
			p.y = focus.y - 65.0 - t * NUMBER_RISE
		var at := p - Vector2(tw * 0.5, 0)
		var a := 1.0 - t * t
		draw_string_outline(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(UiKit.OUTLINE, UiKit.OUTLINE.a * a))
		draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col, a))


func _draw_flights() -> void:
	for f: Array in _flights:
		var to := _target(f[0])
		if to == Vector2.INF:
			continue
		var from: Vector2 = f[2]
		var age: float = f[3]
		var s := 1.0
		var pos := from
		if age < FLY_POP:
			var k := age / FLY_POP
			s = sin(k * PI * 0.5) * 1.3
		else:
			var k := clampf((age - FLY_POP) / (FLY_TIME - FLY_POP), 0.0, 1.0)
			k = k * k * (3.0 - 2.0 * k)
			var mid := (from + to) * 0.5
			var side: Vector2 = (to - from).orthogonal().normalized() * f[4] * minf(160.0, from.distance_to(to) * 0.35)
			var ctrl: Vector2 = mid + side + Vector2(0, -60)
			pos = from.lerp(ctrl, k).lerp(ctrl.lerp(to, k), k)
			s = lerpf(1.3, 0.8, k)
		var big: int = f[1]
		var px := FLY_ICON * s * (1.0 + minf(0.6, 0.08 * float(big - 1)))
		if px < 1.0:
			continue
		draw_circle(pos, px * 0.62, Color(UiKit.PARCHMENT_LIGHT, 0.85))
		UiIcons.draw(self, f[0], pos, px)


## The ink arrow + skull at the screen edge pointing at an off-screen Exterminator.
func _draw_boss_arrow(cam: Camera3D) -> void:
	var boss := _living_boss()
	if boss == null:
		return
	var found := _edge(cam, boss.global_position + Vector3.UP * 1.0)
	if found.is_empty():
		return
	var tip: Vector2 = _clear_of_corners(found[0])
	var dir: Vector2 = found[1]
	if not UiKit.reduce_motion():
		tip += dir * 3.0 * sin(floorf(_time * 12.0) * 0.5)
	# The cut arrow, with his head riding behind it.
	draw_set_transform(tip, dir.angle())
	Woodcut.draw(self, "enemy_arrow" if EnemyInk.on else "arrow", Vector2(-13, -11) * 1.1, 1.1)
	draw_set_transform(Vector2.ZERO)
	var head: String = boss.dress_kind() if boss.has_method("dress_kind") else "catcher"
	if not Woodcut.STAMPS.has(head):
		head = str(boss.call("art_kind")) if boss.has_method("art_kind") else "catcher"
		if not Woodcut.STAMPS.has(head):
			head = "catcher"
	Woodcut.draw(self, head, tip - dir * 36.0 - Woodcut.size(head) * 0.5, 1.0)


## What shoots from beyond the picture: a smaller arrow and its stamp,
## hopping while it is about to.
func _draw_edge_marks(cam: Camera3D) -> void:
	var host := get_tree().get_first_node_in_group("crowd_host")
	if host == null:
		return
	var taken: Array[Vector2] = []
	var boss := _living_boss()
	if boss:
		var own := _edge(cam, boss.global_position + Vector3.UP * 1.0)
		if own.size():
			taken.append(_clear_of_corners(own[0]))
	for mark: Array in host.call("edge_marks"):
		var found := _edge(cam, mark[0])
		if found.is_empty():
			continue
		var tip: Vector2 = found[0]
		var dir: Vector2 = found[1]
		tip = _clear_of_corners(tip)
		for other in taken:
			if tip.distance_to(other) < 62.0:
				tip += (dir.orthogonal() * 62.0) if (tip - other).dot(dir.orthogonal()) >= 0.0 else -dir.orthogonal() * 62.0
		tip = _clear_of_corners(tip)
		taken.append(tip)
		var hop := 0.0
		if mark[2] and not UiKit.reduce_motion():
			hop = 6.0 if int(_time * 6.0) % 2 else 0.0
		draw_set_transform(tip + dir * hop, dir.angle())
		Woodcut.draw(self, "enemy_arrow", Vector2(-13, -11) * 0.8, 0.8)
		draw_set_transform(Vector2.ZERO)
		var kind: String = mark[1]
		Woodcut.draw(self, kind, tip - dir * 31.0 - Woodcut.size(kind) * 0.5, 1.0)


## Beside the health mark and the Death Toll in the corners, not on them.
func _clear_of_corners(tip: Vector2) -> Vector2:
	var u := size.y
	# The health mark stands in the first, the Colony's count and the bell under it.
	var wide := 0.41
	var tall := 0.40
	for zone: Rect2 in [Rect2(0, 0, wide * u, tall * u), Rect2(size.x - 0.30 * u, size.y - 0.30 * u, 0.30 * u, 0.30 * u)]:
		if zone.has_point(tip):
			var left := zone.position.x <= 0.0
			var high := zone.position.y <= 0.0
			var across := zone.end.x - tip.x if left else tip.x - zone.position.x
			var along := zone.end.y - tip.y if high else tip.y - zone.position.y
			if across < along:
				tip.x = zone.end.x if left else zone.position.x
			else:
				tip.y = zone.end.y if high else zone.position.y
	return tip


## Where the edge of the picture lies towards `at`, and which way that is; empty
## when it is in the picture.
func _edge(cam: Camera3D, at: Vector3) -> Array:
	var behind := cam.is_position_behind(at)
	var p := cam.unproject_position(at)
	var inner := Rect2(Vector2.ZERO, size).grow(-SAFE_MARGIN)
	if not behind and inner.has_point(p):
		return []
	# The arrow runs round the screen inside the safe margin, below the top bar.
	var edge := Rect2(Vector2.ZERO, size).grow(-(SAFE_MARGIN + ARROW_INSET))
	var top := top_inset + ARROW_INSET
	if top > edge.position.y and top < edge.end.y - 40.0:
		edge = Rect2(edge.position.x, top, edge.size.x, edge.end.y - top)
	var c := edge.get_center()
	var dir := (p - c) if not behind else (c - p)
	if dir.length_squared() < 0.01:
		dir = Vector2.DOWN
	dir = dir.normalized()
	var half := edge.size * 0.5
	var t := minf(half.x / maxf(absf(dir.x), 0.0001), half.y / maxf(absf(dir.y), 0.0001))
	return [c + dir * t, dir]


func _living_boss() -> Node3D:
	for n: Node in get_tree().get_nodes_in_group("exterminator"):
		var b := n as Node3D
		if b == null or not is_instance_valid(b) or b.get("is_beaten") == true:
			continue
		if b.get("has_arrived") == false and not b.is_inside_tree():
			continue
		return b
	return null


## Ink darkening at the four screen edges, fading inwards.
func _draw_vignette(k: float) -> void:
	var a := 0.55 * k
	var d := VIGNETTE_DEPTH
	var w := size.x
	var h := size.y
	var dark := Color(UiKit.INK, a)
	var clear := Color(UiKit.INK, 0.0)
	var quads := [
		[Vector2(0, 0), Vector2(w, 0), Vector2(w - d, d), Vector2(d, d)],
		[Vector2(w, 0), Vector2(w, h), Vector2(w - d, h - d), Vector2(w - d, d)],
		[Vector2(w, h), Vector2(0, h), Vector2(d, h - d), Vector2(w - d, h - d)],
		[Vector2(0, h), Vector2(0, 0), Vector2(d, d), Vector2(d, h - d)],
	]
	for q: Array in quads:
		draw_polygon(PackedVector2Array(q), PackedColorArray([dark, dark, clear, clear]))
