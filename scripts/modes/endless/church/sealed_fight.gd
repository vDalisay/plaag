extends "res://scripts/modes/endless/church/encounter.gd"
## Shared base for sealed Area end-boss fights (docs/plan/contrast-and-pressure.md,
## Decisions 14 & 15):
## - seals a square with a ring shader, enemy-ink rim, and the boss's own kit;
## - frames the whole ring with follow_camera.gd while the seal holds;
## - holds the Lead Rat in, clears non-lull Crowd, and stops the town clock;
## - resolves blows with telegraphs, Colony shielding (church/shield.gd), and ceilings;
## - runs the lull's fleeing food bands across the ring;
## - provides dev-bot dodging (--church-bot / --church-naive) and probe telemetry.
##
## Subclasses override:
## - `_seal_group()`, `_on_seal_place()`, `_on_seal_burst()`, `_build_ring_kit()`, `_on_sealed()`
## - `_hits()`, `_wound_share()`, `_ceiling_share()`, and optional `_on_blow_*()` hooks
## - `_lull_band_kind()`, `_lull_band_each()`
## - `_bait_goal()`, optional `_extra_candidates()` / `_threatened_ahead()`
## - `_draw_ring_kit()`, `_draw_boss()`

const Shield := preload("res://scripts/modes/endless/church/shield.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")

# ------------------------------------------------------------------ shared tuning
## Seal geometry & camera framing.
const RING_MIN := 17.0
const RING_MAX := 24.0
const RING_CAM_FRAC := 0.42
const RING_DROP_TIME := 2.4
## The view frames the ring with this much room round it (times its width), easing
## over VIEW_EASE seconds.
const VIEW_ROOM := 1.16
const VIEW_EASE := 1.2

## Lull: fleeing bands across the ring as food.
const LULL_TIME := 10.0
const PILGRIMS_FROM := 12.0
const PILGRIMS_PASS := 1.5
const PILGRIMS_RUN := 5.5
const PILGRIMS_SLOW := 1.2
const PILGRIMS_AMONG := 4.0

## Shield & dev bot defaults.
const LEAD_HIT_REST := 0.9
const COLONY_PACE := 3.0
const BOT_SEES := 2.5


## One telegraphed blow of a sealed end boss.
class Blow extends RefCounted:
	var holy: Holy
	var name := ""
	var kind := ""
	var t := 0.0
	var warn := 1.8
	var burn := 0.5
	var at := Vector3.ZERO
	var angle := 0.0
	var half := 0.3
	var reach := 20.0
	var hole := 1.8
	var count := 3
	var spin := 0.0
	var reverse := false
	var reversed := false
	var radius := 3.8
	## Moving ring blows (Bell tolls, outward or inward).
	var r := 0.0
	var r_from := 0.0
	var r_to := 20.0
	var speed := 10.5
	var thick := 0.95
	var inward := false
	var gaps: Array = []          # Array of Vector4(angle, half, 0, 0)
	## Lane blows: [[from: Vector3, dir: Vector3, length: float], ...]
	var lanes: Array = []
	var offsets: Array[Vector2] = []
	var patches: Array = []
	var owner_soul: Node3D
	var struck := false
	var taken := 0
	var before := 0
	var sear_left := 0.0
	var done := false

	func live() -> bool:
		return t >= warn

	func until() -> float:
		return maxf(0.0, warn - t)


var heart: Soul
var ward := 1
var left := 0.0
var blows: Array[Blow] = []
var square := Vector3.ZERO

## The seal.
var ring_at := Vector3.ZERO
var ring_r := 21.0
var ring_w := 0.0
var sealed := false
var sealed_at := -1.0
var ring_falls := -1.0
var ring_kit: Array = []

## The lull.
var lull_time := LULL_TIME
var lull_bands: Array = []
var lull_heads := 0
var lull_eaten := 0

## Progress, probe telemetry & bot state.
var wards_seen: Array[int] = []
var rec := {}
var naive := false
var dodging := false
var _refuge := Vector3.INF
var _refuge_told := -1
var _paced := 1.0
var _beat := 0.0
var _held := 0.0
var _fell := 0.0
var _least_before := -1.0
var _entering := false
var _framed := false


func _now() -> float:
	return float(game.director.elapsed)


func _dir(a: float) -> Vector3:
	return Vector3(cos(a), 0.0, sin(a))


func _lead_angle(from := Vector3.INF) -> float:
	var origin := position if from == Vector3.INF else from
	var off := attack_point() - origin
	return atan2(off.z, off.x)


func _inside_ring(at: Vector3, margin: float) -> bool:
	return Vector2(at.x - ring_at.x, at.z - ring_at.z).length() < ring_r - margin


func _set_heart_open(open_now: bool) -> void:
	if heart == null or not is_instance_valid(heart):
		return
	if open_now and not over and heart.dead < 0.0:
		if not heart.is_in_group("townsfolk"):
			heart.add_to_group("townsfolk")
		if not heart.is_in_group("raid_quarry"):
			heart.add_to_group("raid_quarry")
	else:
		if heart.is_in_group("townsfolk"):
			heart.remove_from_group("townsfolk")
		if heart.is_in_group("raid_quarry"):
			heart.remove_from_group("raid_quarry")


func _init_sealed_rec(meta_key: StringName, extra := {}) -> void:
	naive = "--church-naive" in OS.get_cmdline_user_args()
	rec = {
		"came": snappedf(_now(), 0.1),
		"sealed": -1.0,
		"fell": -1.0,
		"fight": -1.0,
		"wards": [],
		"lull": {},
		"lead_hits": 0,
		"shield_blows": 0,
		"shield_rats": 0,
		"wounds_through": 0.0,
		"colony_at_seal": 0,
		"colony_at_fall": 0,
		"taken": 0,
		"costs": {},
		"naive": naive,
	}
	for k: Variant in extra:
		rec[k] = extra[k]
	church.set_meta(meta_key, rec)


func _record_fall() -> void:
	var rows: Array = rec["wards"]
	if rows.size() and float(rows[-1][2]) < 0.0:
		rows[-1][2] = snappedf(_now(), 0.1)
	rec["fell"] = snappedf(_now(), 0.1)
	rec["fight"] = snappedf(_now() - sealed_at, 0.1) if sealed_at >= 0.0 else -1.0
	rec["colony_at_fall"] = colony_size()


func raid_meter() -> InfectionComponent:
	return heart.infection


func raid_resume() -> void:
	pass


# ------------------------------------------------------------------ seal & view
func _seal_group() -> String:
	return ""


func _on_seal_place() -> void:
	pass


func _on_seal_burst() -> void:
	for k in 18:
		church.bits.spear(position + Vector3(0.0, 1.4, 0.0), TAU * float(k) / 18.0, dice.randf_range(5.0, 10.0), 0.32)


func _build_ring_kit() -> void:
	pass


func _on_sealed() -> void:
	pass


func _ring_aim() -> Vector3:
	var here: Vector3 = lead.global_position
	var off := square - here
	off.y = 0.0
	var far := off.length()
	var c := square
	if far > ring_r - 7.0:
		c = here + off / maxf(far, 0.01) * minf(far, 5.0)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(c.x, c.z))
	return Vector3(free.x, 0.0, free.y)


func _hold_enter(delta: float) -> void:
	_entering = true
	var waiting: bool = church.page.modal or game.announce.playing() or not game.announce._due.is_empty()
	if waiting and left < 1.2 and _held < 12.0:
		_held += delta
		left = 1.2
	if not sealed:
		var cam: Camera3D = game._camera
		ring_r = clampf((cam.size if cam else 50.0) * RING_CAM_FRAC, RING_MIN, RING_MAX)
		ring_at = ring_at.lerp(_ring_aim(), 1.0 - exp(-4.0 * delta))


func _seal() -> void:
	sealed = true
	sealed_at = _now()
	ring_at = _ring_aim()
	_on_seal_place()
	# Join the shared seal groups so Crowd, Vigilance clock, Pressure, Volleys, Trebuchets and Exterminators pause.
	add_to_group("archangel_seal")
	add_to_group("archangel")
	var own_group := _seal_group()
	if own_group != "":
		add_to_group(own_group)
	_paced = float(game.director.pace)
	game.director.set_pace(0.01)
	shake(0.75)
	GameFeel.hitstop(get_tree(), 0.12, 0.08, 2)
	colony.knockback_rats_in_circle(position, 5.5, 7.5, false, 0.0)
	crowd.fling(ring_at, ring_r + 2.0, 9.0)
	crowd.rout(ring_r + 12.0)
	_on_seal_burst()
	ring_kit.clear()
	_build_ring_kit()
	ward = 1
	wards_seen.append(1)
	(rec["wards"] as Array).append([1, snappedf(sealed_at, 0.1), -1.0])
	rec["sealed"] = snappedf(sealed_at, 0.1)
	rec["colony_at_seal"] = colony_size()
	_on_sealed()


func _hold_ring(delta: float) -> void:
	if ring_falls >= 0.0:
		return
	var off: Vector3 = lead.global_position - ring_at
	off.y = 0.0
	var room := ring_r - 1.2
	if off.length() > room:
		var to := ring_at + off.normalized() * room
		lead.global_position = Vector3(to.x, lead.global_position.y, to.z)
	for p in crowd.people:
		if p.held or lull_bands.has(p.band):
			continue
		var away: Vector3 = p.position - ring_at
		away.y = 0.0
		var d := away.length()
		if d < ring_r + 0.8:
			var out := away / maxf(d, 0.01) if d > 0.01 else Vector3.RIGHT
			p.position += out * minf(ring_r + 0.8 - d, 9.0 * delta)


func _drop_ring() -> void:
	if ring_falls >= 0.0:
		return
	ring_falls = 0.0
	for grp: String in ["archangel_seal", "archangel"]:
		if is_in_group(grp):
			remove_from_group(grp)
	var own_group := _seal_group()
	if own_group != "" and is_in_group(own_group):
		remove_from_group(own_group)
	game.director.set_pace(_paced)


func _process(delta: float) -> void:
	_frame_ring(delta)
	if not sealed and ring_w <= 0.0:
		return
	if sealed and ring_falls < 0.0:
		ring_w = minf(1.0, ring_w + delta / 1.4)
	else:
		ring_w = maxf(0.0, ring_w - delta / 1.8)
	RenderingServer.global_shader_parameter_set(&"endless_ring", Vector4(ring_at.x, ring_at.z, ring_r, ring_w))
	if sealed and ring_falls < 0.0 and DisplayServer.get_name() != "headless":
		var vfx := InkEffects.get_vfx(get_tree())
		if vfx and vfx.areas:
			vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, ring_at, ring_r, EnemyInk.mark_or(vfx.Areas.RED), -1.0)


## From the boss's entrance until the seal falls, the view frames the whole ring, so
## every pattern is seen to end at the seal; then the view goes back to the Lead Rat.
func _frame_ring(delta: float) -> void:
	if game != null and game.playground and game.playground._frame:
		return # The film follows the boss instead of holding the whole ring.
	var framing := (sealed or _entering) and ring_falls < 0.0 and not over
	if not framing and _least_before < 0.0 and not _framed:
		return
	var cam: Camera3D = game._camera if game != null else null
	if cam == null or not is_instance_valid(cam) or cam.get("hold") == null:
		return
	_framed = framing or float(cam.get("hold")) > 0.0
	if framing and _least_before < 0.0:
		_least_before = float(cam.get("least_view"))
	var hold := float(cam.get("hold"))
	cam.set("hold", move_toward(hold, 1.0 if framing else 0.0, delta / VIEW_EASE))
	if framing:
		var pitch := deg_to_rad(float(cam.get("pitch_deg")))
		cam.set("hold_at", _view_at(pitch))
		cam.set("least_view", maxf(_least_before, _view_height(pitch)))
	elif _least_before >= 0.0:
		cam.set("least_view", _least_before)
		_least_before = -1.0


## Where the view is held while it frames the ring: on its middle. A fight may hold
## it elsewhere (forsworn_sealed.gd frames its boss and the Lead Rat nearer).
func _view_at(_pitch: float) -> Vector3:
	return ring_at


## How high the page is while the ring is framed: all of it, with room round it.
func _view_height(pitch: float) -> float:
	return 2.0 * ring_r * VIEW_ROOM * sin(pitch)


func _let_view_go() -> void:
	var cam: Camera3D = game._camera if game != null else null
	if cam == null or not is_instance_valid(cam) or cam.get("hold") == null:
		return
	cam.set("hold", 0.0)
	if _least_before >= 0.0:
		cam.set("least_view", _least_before)
		_least_before = -1.0


func _exit_tree() -> void:
	super._exit_tree()
	_let_view_go()
	if sealed:
		RenderingServer.global_shader_parameter_set(&"endless_ring", Vector4.ZERO)
		if ring_falls < 0.0:
			_drop_ring()


# ------------------------------------------------------------------ lull & fleeing bands
func _lull_band_kind() -> String:
	return "pilgrims"


func _lull_band_each() -> int:
	return 16 + 2 * pilgrimage


func _start_lull() -> void:
	hush()
	_set_heart_open(false)
	var rows: Array = rec["wards"]
	if rows.size():
		rows[-1][2] = snappedf(_now(), 0.1)
	left = lull_time
	raid.exhausted = 0.0
	colony.knockback_rats_in_circle(position, 4.5, 5.5, false, 0.0)
	shake(0.6)
	var grow := MARK if _seal_group() != "forsworn" else 1.0
	var pulse := light.open(Light.RING, position, Vector3.RIGHT, Vector2(1.0, 0.6) * grow, 4)
	pulse.holy = grow == MARK
	pulse.gaps(0, [])
	pulse.burn()
	var from := position
	var tw := create_tween()
	tw.tween_method(func(r: float) -> void: pulse.put(from, Vector3.RIGHT, Vector2(r, 0.6) * grow), 1.0, ring_r, 0.85)
	tw.tween_callback(pulse.close)
	_send_pilgrims()
	rec["lull"] = {
		"from": snappedf(_now(), 0.1),
		"to": -1.0,
		"sent": lull_heads,
		"eaten": 0,
		"colony": colony_size(),
	}


func _send_pilgrims() -> void:
	lull_bands.clear()
	lull_heads = 0
	lull_eaten = 0
	var each := _lull_band_each()
	var band_kind := _lull_band_kind()
	var here: Vector3 = lead.global_position
	here.y = 0.0
	var ways := _pilgrim_ways(here)
	for k in 2:
		var u: Vector3 = ways[k] as Vector3
		var from := here + u * _to_ring_edge(here, u, ring_r + 2.5)
		var side := Vector3(-u.z, 0.0, u.x) * (1.0 if k == 0 else -1.0)
		var past := here + side * PILGRIMS_PASS
		var to := past - u * (2.0 * ring_r + 16.0)
		var band: RefCounted = crowd.new_band(band_kind)
		band.speed = PILGRIMS_RUN
		band.gain = 1.3
		band.heading = (past - from).normalized()
		band.anchor = from
		band.home = from
		band.route.append(past)
		band.route.append(to)
		band.set_meta(&"lull_side", 1.0 if k == 0 else -1.0)
		band.roused = false
		band.waiting = each
		crowd.bands.append(band)
		var b_heading: Vector3 = band.heading
		for i in each:
			var cols: int = maxi(1, int(band.columns))
			var slot := Vector2(float(i % cols) - float(cols - 1) * 0.5, floorf(float(i) / float(cols)))
			var place := from + Vector3(-b_heading.z, 0.0, b_heading.x) * slot.x * 1.15 - b_heading * slot.y * 1.3
			var flat: Vector2 = colony.nav.resolve_xy(Vector2(place.x, place.z))
			crowd.recruit(band, Vector3(flat.x, 0.0, flat.y), slot)
		band.waiting = 0
		lull_bands.append(band)
		lull_heads += each


func _pilgrim_ways(here: Vector3) -> Array:
	var scored: Array = []
	for k in 24:
		var a := TAU * float(k) / 24.0 + dice.randf_range(-0.1, 0.1)
		var u := _dir(a)
		var edge_d := _to_ring_edge(here, u, ring_r + 2.5)
		var at := here + u * edge_d
		var off := absf(edge_d - PILGRIMS_FROM)
		if colony.nav.is_blocked_xy(at.x, at.z):
			off += 30.0
		scored.append([off, a])
	scored.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var first: float = float(scored[0][1])
	var second := first + PI
	for row: Array in scored:
		if absf(angle_difference(first, float(row[1]))) > deg_to_rad(100.0):
			second = float(row[1])
			break
	return [_dir(first), _dir(second)]


func _to_ring_edge(here: Vector3, u: Vector3, r: float) -> float:
	var o := here - ring_at
	o.y = 0.0
	var b := o.dot(u)
	return -b + sqrt(maxf(0.0, b * b - (o.length_squared() - r * r)))


func _step_lull(_delta: float) -> void:
	var eaten := 0
	var here: Vector3 = lead.global_position
	here.y = 0.0
	var feast := _colony_middle(here)
	if Vector2(feast.x - here.x, feast.z - here.z).length() > 6.0:
		feast = here
	for band: RefCounted in lull_bands:
		eaten += int(band.dead)
		var away: Vector3 = band.anchor - feast
		away.y = 0.0
		band.speed = PILGRIMS_SLOW if away.length() < PILGRIMS_AMONG else PILGRIMS_RUN
		if band.route.size() == 2 and away.length() > 3.0:
			var u := away.normalized()
			var side := Vector3(-u.z, 0.0, u.x) * float(band.get_meta(&"lull_side", 1.0))
			band.route[0] = feast + side * PILGRIMS_PASS
			band.route[1] = feast + side * PILGRIMS_PASS - u * (2.0 * ring_r + 16.0)
	lull_eaten = eaten
	var lull_rec: Dictionary = rec["lull"]
	lull_rec["eaten"] = lull_eaten
	if left <= 0.0:
		lull_rec["to"] = snappedf(_now(), 0.1)
		raid.lift()


# ------------------------------------------------------------------ blows, hits & shield
func cast_holy(kind: String, origin: Vector3, aim: Vector3) -> void:
	var h := Holy.new(light, kind, origin, aim)
	var b := _new_blow(kind, kind, h.warn, h.burn)
	b.holy = h
	b.at = h.at
	b.patches = h.patches


func _new_blow(label: String, kind: String, warn: float, burn: float) -> Blow:
	var b := Blow.new()
	b.name = label
	b.kind = kind
	b.warn = warn
	b.burn = burn
	blows.append(b)
	return b


func _wound_share(_b: Blow) -> float:
	return 0.42


func _ceiling_share(_b: Blow) -> float:
	return 0.08


func _wound(b: Blow) -> float:
	return _wound_share(b) * maxf(1.0, float(lead.max_health))


## Resolves Lead Rat hits through church/shield.gd BEFORE searing followers in the blow,
## matching church/archangel.gd so packed followers shield the Lead Rat without double-kills.
func _burn(b: Blow, inside: Callable, rest := LEAD_HIT_REST) -> int:
	if b.holy:
		game.squares.fell(game, inside, b.at, 19.0)
	elif b.kind in ["arms", "sweep", "roar"]:
		game.squares.fell(game, inside, b.at, b.reach)
	elif b.kind in ["ring_in", "ring_out"]:
		game.squares.fell(game, inside, b.at, b.r + b.thick)
	else:
		game.squares.fell(game, inside, ring_at, 42.0 if _seal_group() == "forsworn" else 42.0 * MARK)
	if _lead_rest <= 0.0 and not lead.is_dead and not lead.is_hidden and inside.call(lead.global_position):
		var origin := b.at if b.at != Vector3.ZERO else global_position
		var hit_res: Dictionary = Shield.strike_lead(self, _wound(b), origin, "Church light")
		if bool(hit_res["hit"]):
			_lead_rest = rest
			rec["lead_hits"] = int(rec["lead_hits"]) + 1
			if bool(hit_res["shielded"]):
				rec["shield_blows"] = int(rec["shield_blows"]) + 1
				rec["shield_rats"] = int(rec["shield_rats"]) + int(hit_res["spent"])
			var got_through: float = float(hit_res["wound"])
			if got_through > 0.0:
				rec["wounds_through"] = snappedf(float(rec["wounds_through"]) + got_through, 0.01)
	if colony.sim == null:
		return 0
	var most := maxi(3, roundi(_ceiling_share(b) * maxf(float(b.before), float(colony_size())))) - b.taken
	if most <= 0:
		return 0
	var result: Vector2i = colony.sear_followers(inside, most, dice, ash)
	taken += result.y
	return result.x


## Subclass hook: returns true if `p` is caught by blow `b` (`ahead` seconds forward).
func _hits(_b: Blow, _p: Vector3, _ahead := 0.0) -> bool:
	return false


## One contact at the closest point of a lane or simultaneous fan.
func _lane_impact(b: Blow, strength: float, together := false) -> void:
	var here := lead.global_position
	var nearest := Vector3.INF
	for other in blows:
		if other != b and (not together or other.kind != b.kind):
			continue
		for lane: Array in other.lanes:
			var start: Vector3 = lane[0]
			var u: Vector3 = lane[1]
			var point := start + u * clampf((here - start).dot(u), 0.0, lane[2])
			if here.distance_squared_to(point) < here.distance_squared_to(nearest):
				nearest = point
	impact(nearest, strength)


func _on_blow_strike(b: Blow) -> void:
	for p: Light.Patch in b.patches:
		p.burn()
	shake(0.32)


func _on_blow_live(_b: Blow, _delta: float, _into: float) -> void:
	pass


func _blow_sear_gap(_b: Blow) -> float:
	return 0.10


func _blow_finished(b: Blow, into: float) -> bool:
	return into >= b.burn


func _on_blow_end(_b: Blow) -> void:
	pass


func _on_hush() -> void:
	pass


func _step_blows(delta: float) -> void:
	_zone_round_lead()
	for i in range(blows.size() - 1, -1, -1):
		var b := blows[i]
		if not b.done:
			_step_blow(b, delta)
		if b.done:
			blows.remove_at(i)


func _step_blow(b: Blow, delta: float) -> void:
	b.t += delta
	if b.holy:
		b.holy.advance(b.t)
		if not b.live():
			return
	elif not b.live():
		var f := b.t / maxf(b.warn, 0.01)
		for p: Light.Patch in b.patches:
			p.warn(f)
		return
	if not b.struck:
		b.struck = true
		b.before = colony_size()
		if not b.holy:
			_on_blow_strike(b)
		elif b.kind != "arcs":
			impact(b.at, 0.45)
	var into := b.t - b.warn
	if not b.holy:
		_on_blow_live(b, delta, into)
	b.sear_left -= delta
	if b.sear_left <= 0.0:
		b.sear_left = _blow_sear_gap(b)
		var inside := func(q: Vector3) -> bool: return _hits(b, q, 0.0)
		b.taken += _burn(b, inside, LEAD_HIT_REST)
		bless(inside, 10.0, 8)
	if (into >= b.burn if b.holy else _blow_finished(b, into)):
		_end_blow(b)


func _end_blow(b: Blow) -> void:
	if b.done:
		return
	b.done = true
	_on_blow_end(b)
	for p: Light.Patch in b.patches:
		p.close()
	var costs: Dictionary = rec["costs"]
	var row: Array = costs.get(b.name, [0, 0, 0])
	costs[b.name] = [int(row[0]) + 1, int(row[1]) + b.taken, int(row[2]) + b.before]
	rec["taken"] = int(rec["taken"]) + b.taken


func _zone_round_lead() -> void:
	if blows.is_empty():
		return
	var here: Vector3 = lead.global_position
	_zone_round(here)
	var mid := _colony_middle(here)
	if Vector2(mid.x - here.x, mid.z - here.z).length() > 3.0:
		_zone_round(mid)


func _zone_round(here: Vector3) -> void:
	var cell := 2.0
	var lead_at: Vector3 = lead.global_position
	for x in range(-3, 4):
		for z in range(-3, 4):
			if x * x + z * z > 10:
				continue
			var p := here + Vector3(float(x) * cell, 0.0, float(z) * cell)
			for b in blows:
				var soon := b.until() if not b.live() else 0.3
				if soon < 1.4 and _hits(b, p, soon + 0.2) and not _hits(b, lead_at, soon + 0.2):
					danger(p, 1.9, maxf(0.05, soon), false)
					break


func burns(p: Vector3) -> bool:
	for b in blows:
		if b.live() and _hits(b, p, 0.0):
			return true
	return false


func hush() -> void:
	shrug.cancel()
	for b in blows:
		for p: Light.Patch in b.patches:
			p.close()
	blows.clear()
	_on_hush()


# ------------------------------------------------------------------ dev bot (--church-bot)
## Subclass hook: desired target for the current state, or Vector3.INF to stand put
## without dodging (e.g. ENTER, DIE).
func _bait_goal(_here: Vector3) -> Vector3:
	return position


func _lull_bait(here: Vector3) -> Vector3:
	var goal := here
	var least := 8.0
	for p in crowd.people:
		if lull_bands.has(p.band) and p.position.distance_to(ring_at) < ring_r - 1.0:
			var d: float = p.position.distance_to(here)
			if d < least:
				least = d
				goal = p.position
	return goal


func _extra_candidates(_out: Array[Vector3], _here: Vector3, _goal: Vector3) -> void:
	pass


func _threatened_ahead(b: Blow, soon: float) -> float:
	return soon + 0.5 if not b.live() else 0.9


func bait() -> Vector3:
	var here: Vector3 = lead.global_position
	here.y = 0.0
	var goal := _bait_goal(here)
	if not goal.is_finite():
		dodging = false
		return here
	goal.y = 0.0
	dodging = false
	if naive:
		return goal
	var soon := false
	for b in blows:
		soon = soon or b.until() <= BOT_SEES
	if not soon and not _threatened(goal):
		_refuge = Vector3.INF
		return goal
	dodging = true
	var told := 0
	var soonest := INF
	for b in blows:
		told += b.get_instance_id() % 100003
		soonest = minf(soonest, b.until())
	var mid := _colony_middle(here)
	var flock := _colony_sample(mid)
	var follows := maxf(0.0, soonest * COLONY_PACE - 0.3)
	if _refuge != Vector3.INF and not _threatened(_refuge):
		if told == _refuge_told or _flock_hit(_refuge, mid, flock, follows) <= 0.0:
			_refuge_told = told
			dodging = _hold_surge(here, goal)
			return _refuge
	var best := here
	var best_score := INF
	var all := _candidates(here, goal)
	if _refuge != Vector3.INF:
		all.append(_refuge)
	for c in all:
		var score := c.distance_to(here) + c.distance_to(goal) * 0.25 + 28.0 * _flock_hit(c, mid, flock, follows)
		if _threatened(c):
			score += 60.0
		if c == _refuge:
			score -= 1.0
		if score < best_score:
			best_score = score
			best = c
	_refuge = best
	_refuge_told = told
	dodging = _hold_surge(here, goal)
	return best


func _hold_surge(here: Vector3, goal: Vector3) -> bool:
	if here.distance_to(_refuge) > 2.5:
		return true
	return _threatened(goal) or _threatened(here.lerp(goal, 0.5)) or burns(here.lerp(goal, 0.5))


func _flock_hit(c: Vector3, mid: Vector3, flock: Array[Vector3], follows: float) -> float:
	if flock.is_empty():
		return 0.0
	var n := 0
	for o in flock:
		var now_p := mid + o
		var to := now_p.move_toward(c + o * 0.6, follows)
		if _threatened(to) or burns(now_p.lerp(to, 0.33)) or burns(now_p.lerp(to, 0.67)):
			n += 1
	return float(n) / float(flock.size())


func _colony_sample(mid: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if colony.sim == null:
		return out
	var ps: PackedVector3Array = colony.sim.rat_positions(false)
	var every := maxi(1, ps.size() / 16)
	for i in range(0, ps.size(), every):
		var o: Vector3 = ps[i] - mid
		o.y = 0.0
		out.append(o)
	return out


func _colony_middle(here: Vector3) -> Vector3:
	if colony.sim == null:
		return here
	var ps: PackedVector3Array = colony.sim.rat_positions(false)
	if ps.is_empty():
		return here
	var mid := Vector3.ZERO
	for p in ps:
		mid += p
	mid /= float(ps.size())
	mid.y = 0.0
	return mid


func _candidates(here: Vector3, goal: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = [here, goal]
	for r: float in [2.0, 4.0, 6.5, 9.5, 13.0]:
		for k in 12:
			out.append(here + _dir(TAU * float(k) / 12.0 + r * 0.3) * r)
	for k in 8:
		out.append(goal + _dir(TAU * float(k) / 8.0) * 3.0)
	_extra_candidates(out, here, goal)
	var kept: Array[Vector3] = []
	for c in out:
		c.y = 0.0
		if sealed and not _inside_ring(c, 1.8):
			continue
		if colony.nav.is_blocked_xy(c.x, c.z):
			continue
		kept.append(c)
	return kept


func _threatened(p: Vector3) -> bool:
	for b in blows:
		var soon := b.until()
		if soon > BOT_SEES:
			continue
		var ahead := _threatened_ahead(b, soon)
		if _hits(b, p, ahead):
			return true
	return false


# ------------------------------------------------------------------ drawn
func draw() -> void:
	_draw_ring_kit()
	_draw_boss()


func _draw_ring_kit() -> void:
	pass


func _draw_boss() -> void:
	pass
