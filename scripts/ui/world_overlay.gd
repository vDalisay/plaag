## World feedback drawn over the 3D view and under the HUD panels: the HUD adds
## it as its first child, full screen and unscaled, so world points map 1:1
## through camera.unproject_position. The Crowd bars follow their pose sheet.
## * Infection bars: a 30x4 bar cut as a black block (cut_bar.gd) over the head
##   of every living, infected, outdoor, on-screen townsperson (group "townsfolk";
##   Exterminators and their pets excluded, they have the boss bar). It fades
##   in on infection; above PULSE_AT % a skull stands by it and the fill changes
##   ink in steps. Every bar over the enemy fills in the enemy's ink (bright on the
##   black block, the flat mark for what is drawn on the paper itself); red is the
##   Colony's own.
## * Bite numbers (Settings.damage_numbers): add_bite() sums each target's
##   Bites over NUMBER_WINDOW s, then "+7" in sepia rises 20 px and fades over
##   0.7 s. At most NUMBER_MAX alive (the oldest is reused).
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

const BAR_SIZE := Vector2(30, 4)
## The black of a bar's block round its slot.
const BAR_RIM := 1.5
## Bar height above a townsperson's feet (u).
const HEAD_HEIGHT := 2.75
const BAR_FADE := 0.3
## The Crowd: a bar each for the bitten round the Lead Rat, one for a whole Band
## further off.
const CROWD_BAR := Vector2(20, 3)
const CROWD_BARS := 30
const CROWD_NEAR := 9.0
const ELITE_BAR := Vector2(44, 5)
const ANOINTED_BAR := Vector2(54, 6)
const JOURNEYMAN_BAR := Vector2(54, 6)
const BAND_BAR := Vector2(74, 7)
const BAND_BARS := 6
const PULSE_AT := 80.0
const NUMBER_WINDOW := 0.35
const NUMBER_RISE := 20.0
const NUMBER_TIME := 0.7
const NUMBER_MAX := 24
## The page prints the Lead Rat's own Bites, and others from this size (%).
const BURST := 40.0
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
var _crowd_paper: Node2D
var _crowd_pose := -1
var _crowd_zoom := -1.0
var _crowd_origin := Vector2.ZERO
var _crowd_size := Vector2.ZERO
var _crowd_strips := preload("res://scripts/ui/crowd_strips.gd").new(CROWD_BAR, BAR_RIM, CROWD_BARS)
var _bar_age := {}          # instance id -> time the bar appeared
var _bites := {}            # instance id -> [sum: float, left: float, node: Node3D, resisted: bool]
var _numbers: Array = []    # [world: Vector3, text: String, age: float, color: Color]
var _flights: Array = []    # [kind: String, amount: int, from: Vector2, age: float, bend: float]
var _vignette := 0.0
var _font: Font
var _bite_flash := 0.0      # brief ring pop when Lead Rat Bite comes off cooldown
var _prev_bite_prog := 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_font = UiKit.body_font()
	_crowd_paper = Node2D.new()
	_crowd_paper.show_behind_parent = true
	_crowd_paper.draw.connect(_print_crowd)
	add_child(_crowd_paper)


func _process(delta: float) -> void:
	_time += delta
	if _vignette > 0.0:
		_vignette = maxf(0.0, _vignette - delta)
	_bite_flash = maxf(0.0, _bite_flash - delta)
	# Close the Bite windows into floating numbers.
	for id: int in _bites.keys():
		var b: Array = _bites[id]
		b[1] -= delta
		if b[1] <= 0.0:
			_bites.erase(id)
			if is_instance_valid(b[2]) and b[2].is_inside_tree():
				var n: Node3D = b[2]
				_spawn_number(n.global_position + Vector3.UP * NUMBER_HEIGHT, float(b[0]), bool(b[3]))
	var i := 0
	while i < _numbers.size():
		_numbers[i][2] += delta
		if _numbers[i][2] >= NUMBER_TIME:
			_numbers.remove_at(i)
		else:
			i += 1
	i = 0
	while i < _flights.size():
		var f: Array = _flights[i]
		f[3] += delta
		if f[3] >= FLY_TIME:
			_flights.remove_at(i)
			landed.emit(f[0], f[1])
		else:
			i += 1
	var cam := get_viewport().get_camera_3d()
	var drawing := floori(RunClock.now_ms() * 0.024)
	if cam == null or cam.size < 55.0 or drawing != _last_drawing:
		queue_redraw()
	_last_drawing = drawing
	if cam:
		# At street scale people hold each pose across several video frames.
		# Slide the previous print with the parallel camera between poses.
		# Reproject while zooming. Attack warnings stay on the main canvas.
		var host := get_tree().get_first_node_in_group(&"crowd_host")
		var pose := int(host.get("_last_drawing")) if host else -1
		var origin := cam.unproject_position(Vector3.ZERO)
		if cam.size < 36.0 or pose != _crowd_pose or cam.size != _crowd_zoom or size != _crowd_size:
			_crowd_origin = origin
			_crowd_pose = pose
			_crowd_zoom = cam.size
			_crowd_size = size
			_crowd_paper.queue_redraw()
		_crowd_paper.position = origin - _crowd_origin
	_crowd_paper.visible = cam != null


# ---------------------------------------------------------------------- API
## A Bite of `chunk` Infection landed on `target` (summed per target).
func add_bite(target: Node3D, chunk: float) -> void:
	if target == null or not is_instance_valid(target) or not _numbers_on():
		return
	if not target.is_in_group("townsfolk"):
		return  # indoors: the house shows the Bite
	# The bars and buboes tell the rest.
	if not BiteComponent.lead_biting and chunk < BURST and get_tree().get_first_node_in_group("crowd_host") != null:
		return
	var resisted := false
	if target.is_in_group("exterminator"):
		var inf := target.get_node_or_null("Infection")
		if inf != null and inf.has_method("is_overwhelmed"):
			resisted = not bool(inf.call("is_overwhelmed"))
	var id := target.get_instance_id()
	if _bites.has(id):
		_bites[id][0] += chunk
		_bites[id][3] = resisted
	else:
		_bites[id] = [chunk, NUMBER_WINDOW, target, resisted]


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
	_flights.clear()


## The ink vignette at the screen edges (the Lead Rat was hit).
func flash_hit() -> void:
	_vignette = VIGNETTE_TIME


## Which way on the page a blow on the Lead Rat came from; ZERO from nowhere.
func blow_side(origin: Vector3, feet: Vector3) -> Vector2:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not origin.is_finite():
		return Vector2.ZERO
	var off := cam.unproject_position(origin) - cam.unproject_position(feet)
	return off.normalized() if off.length_squared() > 0.01 else Vector2.ZERO


func _numbers_on() -> bool:
	var s := UiKit.settings()
	return s == null or bool(s.get("damage_numbers"))


func _spawn_number(world: Vector3, amount: float, resisted := false) -> void:
	# In a press one number speaks for its neighbours.
	if get_tree().get_first_node_in_group("crowd_host") != null:
		for num: Array in _numbers:
			if num[2] < 0.3 and (num[0] as Vector3).distance_squared_to(world) < 1.7:
				return
	if _numbers.size() >= NUMBER_MAX:
		_numbers.remove_at(0)
	var text := ""
	var col := UiKit.RED
	if resisted:
		if amount < 0.8:
			return  # world-space Shield emblem already shows Cleanse resisting without text spam
		text = "+%.1f%%" % amount
		col = UiKit.SAGE
	elif amount < 1.0:
		text = "+%.1f%%" % amount
		col = UiKit.SEPIA
	else:
		text = "+%d%%" % roundi(amount)
	_numbers.append([world, text, 0.0, col])


func _target(kind: String) -> Vector2:
	if not target_for.is_valid():
		return Vector2.INF
	var v: Variant = target_for.call(kind)
	return v if v is Vector2 else Vector2.INF


# ---------------------------------------------------------------------- drawing
func _draw() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_draw_music(cam)
		_draw_hide_prompt(cam)
		_draw_bars(cam)
		_draw_boss_emblem(cam)
		_draw_numbers(cam)
		_draw_boss_arrow(cam)
		_draw_edge_marks(cam)
	_draw_flights()
	if _vignette > 0.0:
		_draw_vignette(_vignette / VIGNETTE_TIME)


## Keep the narrow edges of the Piper's pull above even a packed Colony.
## The stave on the ground is animated, but the boundary never wanders.
func _draw_music(cam: Camera3D) -> void:
	for lane in get_tree().get_nodes_in_group(&"piper_lanes"):
		if not lane.is_active():
			continue
		var forward: Vector3 = lane.from.direction_to(lane.end)
		var side := forward.cross(Vector3.UP)
		var path := PackedVector2Array()
		for i in 2:
			var end: Vector3 = lane.end if i == 0 else lane.from
			for j in 9:
				var a := PI * (i + j / 8.0)
				var edge: Vector3 = end + (side * cos(a) + forward * sin(a)) * lane.half
				path.append(cam.unproject_position(edge))
		path.append(path[0])
		var u := clampf(size.y / 720.0, 0.9, 2.0)
		draw_polyline(path, UiKit.INK, 4.8 * u, true)
		draw_polyline(path, EnemyInk.bright(), 2.5 * u, true)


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
				_cut_bar(c + Vector2(0.0, 4.0), JOURNEYMAN_BAR, jval * 0.01, 1.0, jstruck)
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
func _draw_hide_prompt(cam: Camera3D) -> void:
	var col := get_tree().get_first_node_in_group("colony")
	if col == null or not col.has_method("hide_candidate"):
		return
	# While Surging the door button Raids instead: point at that house.
	var raid_mode := bool(col.get("surging"))
	var house: House = (col.call("raid_candidate") if raid_mode else col.call("hide_candidate")) as House
	if house == null or not is_instance_valid(house):
		return
	var door_pos := house.door_position + Vector3(0.0, 1.85, 0.0)
	if cam.is_position_behind(door_pos):
		return
	var p := cam.unproject_position(door_pos)
	p.y += sin(_time * 4.5) * 3.0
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


func _draw_bars(cam: Camera3D) -> void:
	var view := Rect2(Vector2.ZERO, size).grow(-4.0)
	var seen := {}
	var group := &"bitten_townsfolk"
	for n: Node in get_tree().get_nodes_in_group(group):
		if n.is_in_group("indoors") or n.is_in_group("exterminator") or n.is_in_group("exterminator_pets") or n.is_in_group("terrier") or n.is_in_group("crowd") or n.is_in_group("prey"):
			continue
		var body := n as Node3D
		if body == null:
			continue
		var inf := body.get_node_or_null("Infection")
		if inf == null:
			continue
		var v: Variant = inf.get("value")
		var struck := int(inf.struck_until) > RunClock.now_ms()
		if not (v is float) or float(v) <= 0.0 or (not struck and inf.has_method("is_dead") and inf.call("is_dead")):
			continue
		var custom_head := body.has_method("bar_anchor")
		var head: Vector3 = body.call("bar_anchor") as Vector3 if custom_head else body.global_position + Vector3.UP * HEAD_HEIGHT
		if cam.is_position_behind(head):
			continue
		var p := cam.unproject_position(head) - (Vector2(0.0, 8.0) if custom_head else Vector2.ZERO)
		if not view.has_point(p):
			continue
		var id := body.get_instance_id()
		var since: float = _bar_age.get(id, _time)
		seen[id] = since
		var a := clampf((_time - since) / BAR_FADE, 0.0, 1.0)
		if struck:
			a = 1.0
		var val := float(v)
		var tier := InfectionComponent.visual_tier(val)
		var bsize := BAR_SIZE + (Vector2(8.0, 2.0) if tier >= 3 else (Vector2(4.0, 1.0) if tier == 2 else Vector2.ZERO))
		# Nearly turned: the fill steps between its two inks four times a second, never fading.
		var turning := tier >= 3 and not UiKit.reduce_motion() and (floori(_time * 4.0) + id) % 2 == 1
		_cut_bar(p, bsize, val / 100.0, a, int(inf.struck_until), EnemyInk.mark() if turning else Color(0, 0, 0, 0))
		if val >= PULSE_AT:
			UiIcons.draw(self, "skull", Vector2(p.x + bsize.x * 0.5 + 12.0, p.y), 11.0, Color(EnemyInk.mark(), a))
	_bar_age = seen


## Everyone bitten near the Lead Rat carries a bar, also through the
## moment they seize up; the rest of a Band shares one over its middle.
func _print_crowd() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var host := get_tree().get_first_node_in_group("crowd_host")
	if host == null:
		return
	var lead: Node3D = host.get("lead")
	if lead == null or not is_instance_valid(lead):
		return
	var shown := Rect2(Vector2.ZERO, size).grow(-6.0)
	var now := RunClock.now_ms()
	_crowd_strips.begin()
	# Keep the tiny ordinary bars away from the crown and silhouette.
	# Elite bars, edge marks and all hostile warnings keep their full priority.
	var focus := cam.unproject_position(lead.global_position + Vector3.UP * 0.75)
	var crowded: bool = host.get("people").size() >= 64 or host.get("colony").adult_count >= 160
	var clearance := clampf(size.y / cam.size * 2.2, 25.0, 78.0) if crowded else 0.0
	var set_down := {}          # a bar may not cover the next one
	for entry: Array in host.call("bitten_near", CROWD_NEAR, CROWD_BARS):
		var head: Vector3 = entry[0] + Vector3.UP * 2.6
		if cam.is_position_behind(head):
			continue
		var p := cam.unproject_position(head)
		if not shown.has_point(p) or p.distance_squared_to(focus) < clearance * clearance:
			continue
		var slot := Vector2i(floori(p.x / (40.0 if crowded else 24.0)), floori(p.y / (15.0 if crowded else 8.0)))
		if set_down.has(slot):
			continue
		set_down[slot] = true
		_crowd_strips.add(p, entry[1], minf(1.0, float(entry[2]) / 0.12), entry[3] > now, EnemyInk.bright())
	_crowd_strips.flush(_crowd_paper)
	for bar: Array in host.get("scene").get("prey").call("bars"):
		if not cam.is_position_behind(bar[0]):
			_strip_on(_crowd_paper, cam.unproject_position(bar[0]), bar[2], bar[1], 1.0, bar[3])
	for bar: Array in host.get("siege").call("bars"):
		if not cam.is_position_behind(bar[0]):
			_strip_on(_crowd_paper, cam.unproject_position(bar[0]), BAND_BAR, 1.0 - float(bar[1]), 1.0)
	var drawn := 0
	var taken: Array[Vector2] = []
	for band: RefCounted in host.get("bands"):
		if drawn >= BAND_BARS:
			break
		if int(band.get("bitten")) < 1 and int(band.get("dead")) < 1 or int(band.get("total")) < 5 or int(band.get("living")) < 1:
			continue
		var middle: Vector3 = band.get("middle")
		# The people beside the Lead Rat have their own.
		if middle.distance_squared_to(lead.global_position) < 30.0:
			continue
		var p := cam.unproject_position(middle + Vector3.UP * 4.2)
		# Over the head of the one at the back, so it never cuts through the bodies in front.
		var back: Vector3 = band.get("back")
		if back != Vector3.ZERO and not cam.is_position_behind(back):
			p.y = minf(p.y, cam.unproject_position(back + Vector3.UP * 3.0).y)
		if not shown.has_point(p):
			continue
		# Columns that met: two bars at most, one above the other, never a wall.
		var over := 0
		for other in taken:
			if absf(p.x - other.x) < BAND_BAR.x + 22.0 and absf(p.y - other.y) < 13.0:
				p.y = other.y - 14.0
				over += 1
		if over > 1 or taken.any(func(o: Vector2) -> bool: return absf(p.x - o.x) < BAND_BAR.x and absf(p.y - o.y) < 12.0):
			continue
		taken.append(p)
		drawn += 1
		_strip_on(_crowd_paper, p, BAND_BAR, float(band.get("share")), 1.0, band.struck_until, Color(0, 0, 0, 0), 5)
		UiIcons.draw(_crowd_paper, "skull", p - Vector2(BAND_BAR.x * 0.5 + 15.0, 0.0), 15.0, EnemyInk.mark())
	if host.has_method("elite_bars"):
		for bar: Array in host.call("elite_bars"):
			var head: Vector3 = bar[0]
			if cam.is_position_behind(head):
				continue
			var p := cam.unproject_position(head) - Vector2(0.0, 10.0)
			if not shown.has_point(p):
				continue
			var bsize := ANOINTED_BAR if bool(bar[4]) else ELITE_BAR
			_strip_on(_crowd_paper, p, bsize, float(bar[1]), float(bar[2]), int(bar[3]))


## A bar over a head, cut as the boss's is (cut_bar.gd): the fill in the enemy's ink
## on a black block; struck, the block's slot in his ink and the fill in bone for the
## drawings of the hit. Long bars carry a nick of bone; `marks` cuts it from above
## into that many parts (a Band's).
func _cut_bar(at: Vector2, bar: Vector2, share: float, alpha: float, struck_until := 0, ink := Color(0, 0, 0, 0), marks := 0) -> void:
	_strip_on(self, at, bar, share, alpha, struck_until, ink, marks)


func _strip_on(sheet: CanvasItem, at: Vector2, bar: Vector2, share: float, alpha: float, struck_until := 0, ink := Color(0, 0, 0, 0), marks := 0) -> void:
	var struck := struck_until > RunClock.now_ms()
	if struck:
		alpha = 1.0
	var o := (at - bar * 0.5).round()
	CutBar.strip(sheet, o, bar.x, bar.y, BAR_RIM, clampf(share, 0.0, 1.0), EnemyInk.bright() if ink.a <= 0.0 else ink, alpha, struck)
	for k in range(1, marks):
		# Black across the fill, bone across the empty black, so the parts show on both.
		var x := bar.x * (k / float(marks) + (0.03 if k % 2 else -0.02))
		CutBar.notch(sheet, o, x, bar.y, BAR_RIM, 0.78, 2.2, Color(UiKit.INK if struck or x < bar.x * share else Woodcut.BONE_COLOR, alpha))
	if bar.x >= 40.0:
		CutBar.nick(sheet, o, bar.x * 0.64, bar.y, BAR_RIM, 0.62, minf(2.6, bar.y * 0.5), Color(Woodcut.BONE_COLOR, alpha))


func _draw_numbers(cam: Camera3D) -> void:
	if _numbers.is_empty():
		return
	var fs := UiKit.SIZE_BODY
	var host := get_tree().get_first_node_in_group(&"crowd_host")
	var focus := Vector2.INF
	if host and is_instance_valid(host.get("lead")):
		focus = cam.unproject_position(host.get("lead").global_position + Vector3.UP)
	for num: Array in _numbers:
		var w: Vector3 = num[0]
		if cam.is_position_behind(w):
			continue
		var t: float = num[2] / NUMBER_TIME
		var p := cam.unproject_position(w) + Vector2(0, -NUMBER_RISE * t)
		var text: String = num[1]
		var col: Color = num[3] if num.size() > 3 else UiKit.SEPIA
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
