extends "res://scripts/modes/endless/bosses/pits_hunt.gd"
## The Mother of Cats (Countryside Exterminator).
## A crone whose skirts pour out a tide of feral cats (reusing scenes/game/cat.tscn
## and the 23 woodcut cat poses in PreyFigures) that hunt the Colony's outer edge
## and carry caught Followers back to her. Each rat brought to her is lost and
## makes her larger and harder to infect. The swarm can kill her cats, and her
## harder Wards pour out more cats at once.

const Light := preload("res://scripts/modes/endless/church/light.gd")
const FeralCat := preload("res://scripts/modes/endless/bosses/feral_cat.gd")
const CAT_SCENE := preload("res://scenes/game/cat.tscn")

const Drawings := preload("res://scripts/modes/endless/bosses/mother_of_cats_meshes.gd")
const PreyFigures := preload("res://scripts/modes/endless/prey_figures.gd")
const HEM := 2.4
const TOM_RELEASE := 0.55


## Ordinary arcs include the attacker's feet. Her claw leaves a hole there.
class Claw extends HarbourMark:
	func rake(boss) -> DangerZone:
		inner = 0.6
		set_arc(boss.global_position, boss.heading, 4.5, 0.9, 0.0, boss.duration)
		_open(boss, Light.CONE, danger_center, Vector2(danger_radius, arc_half))
		if not has_meta(&"own_mark"):
			retire()
			return null
		# One cone: `_open` asks for no gaps, which a cone reads as no cones (light.gdshader
		# divides the round by `count`), and the whole round printed solid.
		patch.gaps(1, [])
		patch.hole(inner)
		return self

	func danger_contains(p: Vector3) -> bool:
		return super(p) and arc_contains(danger_center, arc_dir, danger_radius, arc_half, 0.0, p)


const POUR_MARK_TIME := 1.05
const POUR_WARD_MARK_TIME := 1.00
const POUR_RING_RADIUS := 2.65
const PACK := 10
const MAX_NORMAL_CATS := 20
var _pack_at := -INF
var _last_pack: Array[Node3D] = []
const FAT_SCALE_PER_RAT := 0.06
const MAX_FAT_SCALE := 1.72
const RESIST_PER_RAT := 0.14
const MAX_RESIST_MULT := 3.0
const PACE_SLOW_PER_RAT := 0.04

var cats: Array[Node3D] = []
var pending_pour: Dictionary = {}
var fatness_scale := 1.0

## Telemetry for checks and film.
var rats_fed := 0
var rats_caught := 0
var rats_rescued := 0
var cats_spawned := 0
var cats_killed := 0
var pounces_marked := 0
var ward_cats_killed := 0

var _skirt_turn := 0
var _claw_ready := 0.0
var _base_resistance := 9.0
var _base_pace := 1.80
var _ward_phase_active := 0
var _ward_cats_live := false
## When the Ward's cats came out of her, and how long her spring is drawn.
var _ward_poured_at := -9.0
const WARD_POURED := 1.0


func _tower() -> void:
	super()
	_base_resistance = raid.resistance
	_base_pace = raid.pace


func runs_during_ward() -> bool:
	return true


func ward_goal(phase_num: int) -> int:
	return 6 if phase_num >= 2 else 4


func travel(delta: float, lead: Node3D) -> void:
	var dist: float = flat_dist(global_position, lead.global_position)
	if dist > 10.5:
		approach(lead.global_position, 4.3, delta)
	elif dist < 4.5:
		var away: Vector3 = flat(global_position - lead.global_position).normalized()
		if away.length_squared() < 0.01:
			away = Vector3.RIGHT
		approach(global_position + away * 3.0, walk_speed * 0.85, delta)
	else:
		var side: Vector3 = heading.cross(Vector3.UP).normalized()
		var strafe: Vector3 = side * (1.0 if int(age * 0.4) % 2 == 0 else -1.0)
		approach(lead.global_position + strafe * 5.2, walk_speed, delta)


## Her Ward's pour is drawn as her own (mother_of_cats_meshes.gd): the hem gathered while it
## is marked (`ward_pour`), flung up as the cats come out (`ward_poured`).
func pose_action() -> String:
	if action == "ward" and not pending_pour.is_empty():
		return "ward_pour"
	if action == "ward" and age - _ward_poured_at < WARD_POURED:
		return "ward_poured"
	return "rest" if action == "recover" and duration < 1.42 else action


func pose_phase() -> float:
	if action == "ward" and not pending_pour.is_empty():
		return clampf(float(pending_pour["t"]) / maxf(0.05, float(pending_pour["dur"])), 0.0, 1.0)
	if action == "ward" and age - _ward_poured_at < WARD_POURED:
		return (age - _ward_poured_at) / WARD_POURED
	return super()


func _try_barrage(lead: Node3D) -> bool:
	if action == "walk" and pack_due() and total_living_cats() < MAX_NORMAL_CATS:
		return false
	return super(lead)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "recover", "claw_rest", "tom_rest":
			enter("walk", 0.55 if action != "entrance" else 1.5)
		"walk":
			if flat_dist(global_position, target_at) > 16.0:
				enter("walk", 0.5)
				return
			var room := MAX_NORMAL_CATS - total_living_cats()
			if room > 0 and pack_due():
				_skirt_turn += 1
				if not has_meta("journeyman") and _skirt_turn % 3 == 0:
					_begin_tom(lead)
				else:
					aim(target_at)
					begin_skirt_pour(mini(PACK, room))
			elif not has_meta("journeyman") and age >= _claw_ready and flat_dist(global_position, lead.global_position) <= 4.5:
				_begin_claw(lead)
			else:
				enter("walk", 0.35)
		"claw":
			strike_mark(lead, zone)
			zone.patch.burn()
			land(lead, zone.danger_center + heading * 3.0, 0.32, heading)
			for i in range(-2, 3):
				var dir := zone.arc_dir.rotated(Vector3.UP, zone.arc_half * i * 0.5)
				Vfx.play(get_tree(), &"cat_pounce", zone.danger_center + dir * 3.5, dir)
			enter("claw_rest", 1.2, true)
		"tom":
			strike_mark(lead, zone)
			land(lead, zone.danger_center, 0.3, heading)
			Vfx.play(get_tree(), &"cat_pounce", zone.danger_center, heading)
			_pack(zone.danger_center, PACK, false)
			zone.retire()
			zone = null
			enter("tom_rest", 1.3, true, true)
		"mark_pour":
			_release_pending_pour()
			enter("recover", 1.45, true)


func _begin_claw(lead: Node3D) -> bool:
	aim(lead.global_position)
	enter("claw", 1.35)
	zone = Claw.new().rake(self)
	if not zone:
		enter("walk", 0.5)
		return false
	_claw_ready = age + 5.0
	return true


func _begin_tom(lead: Node3D) -> void:
	aim(lead.global_position)
	enter("tom", 1.5)
	circle(focus, 1.9)


func _has_tom_token() -> bool:
	return Marks.Tokens.POSES.has("tom") and Marks.Tokens.ASKED.has("tom")


## The thrown tom leads a pack on landing. Until he has his own
## token use the feral cat's leap and run from the existing Prey cache.
func _tom_token() -> Node3D:
	if _has_tom_token():
		return Marks.thrown(self, "tom", 1.6 * figure.scale_by)
	var cat := Marks.Token.new()
	cat.add_child(cat.block)
	add_child(cat)
	cat.top_level = true
	cat.scale = Vector3.ONE * 1.6 * figure.scale_by
	cat.block.rotation.x = -0.38
	return cat


func fly() -> void:
	if action not in ["tom", "tom_rest"]:
		return
	var back := action == "tom_rest"
	var elapsed := duration - remaining
	var span := duration * (1.0 - TOM_RELEASE)
	if not back and remaining > span + 0.00001:
		return
	if back and elapsed >= 1.0:
		if not flights.is_empty():
			clear_zone()
		return
	var pose: Dictionary = Drawings.POSES[figure.pose_key]
	if flights.is_empty():
		released_at = figure.block.to_global((pose.right as Vector3).lerp(pose.left, 0.5))
		flights.append(_tom_token())
	var tom := flights[0] as Marks.Token
	if back:
		# Run along the ground, then spring up to her shoulder.
		var shoulder := figure.block.to_global(Vector3(-0.65, pose.high, pose.stoop * 0.58))
		var up := smoothstep(0.75, 1.0, elapsed)
		tom.global_position = focus.lerp(flat(global_position), elapsed).lerp(shoulder, up)
		tom.scale = Vector3.ONE * lerpf(1.6, 1.0, elapsed) * figure.scale_by
	else:
		var t := clampf(1.0 - remaining / span, 0.0, 1.0)
		tom.global_position = Marks.toss(released_at, focus, t, released_at.y + 2.5)
	if _has_tom_token():
		# His own drawings: spread to the page as he flies and springs, running on the way
		# home, turned to it.
		var drawn := "tom_run%d" % (floori(elapsed * 12.0) % 2) if back and elapsed < 0.75 else "tom"
		if str(tom.get_meta("drawn", "tom")) != drawn:
			tom.set_meta("drawn", drawn)
			Marks.redraw(tom, drawn)
		tom.rotation.y = atan2(heading.x, heading.z) + PI if drawn != "tom" else 0.0
	else:
		var meshes: Dictionary = PreyFigures._cache.get("meshes", {})
		var frame := PreyFigures.CAT_RUN + floori(elapsed * 12.0) % 4 if back and elapsed < 0.75 else PreyFigures.CAT_LEAP
		tom.block.mesh = meshes.get("cat%d" % frame)
		tom.rotation.y = atan2(heading.x, heading.z) + (PI if back else 0.0)


## Count survivors of the latest litter, even if an earlier pack still hunts.
func pack_due() -> bool:
	var warning := 1.5 if (_skirt_turn + 1) % 3 == 0 else POUR_MARK_TIME
	if age - _pack_at >= 6.0 - warning:
		return true
	var alive := 0
	for cat in _last_pack:
		if is_instance_valid(cat) and not cat.is_dead():
			alive += 1
	return alive * 3 <= _last_pack.size()


func playground_move(move_name: String) -> bool:
	if move_name in ["claw", "tom"]:
		if has_meta("journeyman") or not playground_in_range(4.5 if move_name == "claw" else 16.0):
			return false
		if move_name == "claw":
			return _begin_claw(lead_rat())
		_begin_tom(lead_rat())
		return true
	if move_name != "pour":
		return super(move_name)
	var room: int = MAX_NORMAL_CATS - total_living_cats()
	if room <= 0 or not playground_in_range(16.0):
		return false
	beat_count += 1
	aim(defence.target(lead_rat().global_position))
	begin_skirt_pour(mini(PACK, room), false)
	return true


func _light_mgr() -> Light:
	var parent_node := get_parent()
	if parent_node != null:
		var church: Variant = parent_node.get("church")
		if church != null and is_instance_valid(church):
			var lm: Variant = church.get("light")
			if lm is Light:
				return lm as Light
	return null


func _prune_cats() -> void:
	for i in range(cats.size() - 1, -1, -1):
		var c: Node3D = cats[i]
		if c == null or not is_instance_valid(c):
			cats.remove_at(i)


func living_cats(ward_only := false) -> int:
	_prune_cats()
	var n := 0
	for c: Node3D in cats:
		if bool(c.call("is_dead")):
			continue
		if ward_only and not bool(c.get("is_ward")):
			continue
		if not ward_only and bool(c.get("is_ward")):
			continue
		n += 1
	return n


func total_living_cats() -> int:
	_prune_cats()
	var n := 0
	for c: Node3D in cats:
		if not bool(c.call("is_dead")):
			n += 1
	return n


## Marks the enemy-ink ring round her skirts before pouring out `count` feral cats.
func begin_skirt_pour(count: int, is_ward := false) -> void:
	_clear_pending_pour()
	var mark_time: float = POUR_WARD_MARK_TIME if is_ward else POUR_MARK_TIME
	var radius: float = POUR_RING_RADIUS * (1.20 if is_ward else 1.0)
	var here: Vector3 = flat(global_position)
	# One warning. The Church ring used to overprint this same circle.
	var dz := world_zone("SkirtPourMark", here)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_meta(&"enemy_rim", true)
	dz.set_circle(here, radius, mark_time)
	pending_pour = {
		"count": maxi(1, count),
		"ward": is_ward,
		"zone": dz,
		"t": 0.0,
		"dur": mark_time,
	}
	if not is_ward:
		enter("mark_pour", mark_time)


func _clear_pending_pour() -> void:
	if pending_pour.is_empty():
		return
	var dz: DangerZone = pending_pour.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	pending_pour.clear()


func _release_pending_pour() -> void:
	if pending_pour.is_empty():
		return
	var count: int = int(pending_pour["count"])
	var is_ward: bool = bool(pending_pour["ward"])
	smash(pending_pour.zone)
	_clear_pending_pour()
	_pack(flat(global_position), count, is_ward)
	if DisplayServer.get_name() != "headless":
		land(lead_rat(), global_position, 0.22, heading)
		Vfx.play(get_tree(), &"ext_arrive", global_position)


func _pack(at: Vector3, count: int, is_ward: bool) -> void:
	if not is_ward:
		count = mini(count, MAX_NORMAL_CATS - total_living_cats())
		_last_pack.clear()
		_pack_at = age
	var start := atan2(heading.z, heading.x)
	for i in count:
		var cat := spawn_feral_cat(start + TAU * i / count, is_ward, at)
		if not is_ward:
			_last_pack.append(cat)



func spawn_feral_cat(angle: float, is_ward := false, at := Vector3.INF) -> Node3D:
	var cat_node := CAT_SCENE.instantiate() as CharacterBody3D
	cat_node.set_script(FeralCat)
	cat_node.name = "FeralCat_%d" % cats_spawned
	cat_node.set("master", self)
	cat_node.set("colony", colony)
	cat_node.set("is_ward", is_ward)
	cat_node.set("ward_phase", _ward_phase_active)
	var raw_pos: Vector3 = (flat(global_position) if not at.is_finite() else at) + Vector3(cos(angle), 0.0, sin(angle)) * HEM
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(raw_pos.x, raw_pos.z))
		raw_pos = Vector3(r.x, 0.0, r.y)
	cat_node.top_level = true
	add_child(cat_node)
	cat_node.global_position = raw_pos
	cat_node.leave_hem(PI * 0.5 - angle)
	cats.append(cat_node)
	cats_spawned += 1
	return cat_node


## Called when a feral cat carries a caught Follower all the way back to her.
func on_cat_delivered_rat(_cat: Node3D) -> void:
	feed_rat()


## Each rat brought to her makes her larger and harder to infect.
func feed_rat() -> void:
	if is_beaten:
		return
	rats_fed += 1
	fatness_scale = minf(MAX_FAT_SCALE, 1.0 + float(rats_fed) * FAT_SCALE_PER_RAT)
	if figure != null:
		figure.scale_by = fatness_scale
	crown = Figure.SCALE[kind] * 83.0 * fatness_scale
	if raid != null:
		var res_mult: float = minf(MAX_RESIST_MULT, 1.0 + float(rats_fed) * RESIST_PER_RAT)
		raid.resistance = _base_resistance * res_mult
		raid.pace = _base_pace / (1.0 + PACE_SLOW_PER_RAT * minf(float(rats_fed), 12.0))
		raid.tune(weak)
	if DisplayServer.get_name() != "headless":
		Vfx.play(get_tree(), &"herb", global_position + Vector3.UP * 0.6, Vector3.UP, 1.15)


func on_cat_killed(cat: Node3D) -> void:
	cats_killed += 1
	if bool(cat.get("is_ward")):
		ward_cats_killed += 1
		if raid != null and raid.active:
			raid.steps += 1
		if raid != null and raid.active and _ward_cats_live and living_cats(true) == 0:
			raid.finish_ward()


func during(delta: float, _lead: Node3D) -> void:
	if zone is Claw:
		zone.warn(1.0 - maxf(remaining - delta, 0.0) / duration)
	if not pending_pour.is_empty():
		pending_pour["t"] = float(pending_pour["t"]) + delta
		var dur: float = maxf(0.05, float(pending_pour["dur"]))
		var here: Vector3 = flat(global_position)
		var dz: DangerZone = pending_pour.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_center = here
			dz.danger_time_left = maxf(0.01, dur - float(pending_pour["t"]))


func _clear_cats(ward_only := false) -> void:
	_prune_cats()
	for i in range(cats.size() - 1, -1, -1):
		var c: Node3D = cats[i]
		if ward_only and not bool(c.get("is_ward")):
			continue
		if not bool(c.call("is_dead")):
			c.call("force_die", false)
		if is_instance_valid(c):
			c.queue_free()
		cats.remove_at(i)


# ------------------------------------------------------------------ Ward hooks
func ward_begin(phase_num: int) -> void:
	_clear_pending_pour()
	_clear_cats(true)
	# Reserve the Ward's quarry even when both packs are still at large.
	var excess := total_living_cats() + ward_goal(phase_num) - MAX_NORMAL_CATS
	for cat in cats:
		if excess <= 0:
			break
		if not cat.is_dead():
			cat.force_die(true)
			excess -= 1
	_ward_phase_active = phase_num
	_ward_cats_live = false
	begin_skirt_pour(ward_goal(phase_num), true)


func ward_tick(_delta: float) -> bool:
	if not _ward_cats_live:
		if not pending_pour.is_empty() and float(pending_pour["t"]) >= float(pending_pour["dur"]):
			_ward_cats_live = true
			_release_pending_pour()
			_ward_poured_at = age
		return false
	return living_cats(true) == 0


func ward_bait() -> Vector3:
	_prune_cats()
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var best: Vector3 = global_position
	var best_d2 := INF
	for c: Node3D in cats:
		if bool(c.call("is_dead")) or not bool(c.get("is_ward")):
			continue
		var d2: float = c.global_position.distance_squared_to(lead_pos)
		if d2 < best_d2:
			best_d2 = d2
			best = c.global_position
	return best


func ward_pursue(_next: Vector3, shift: Vector3) -> void:
	if not raid.active:
		_clear_pending_pour()
	_prune_cats()
	for c: Node3D in cats:
		if not bool(c.call("is_dead")):
			c.global_position += shift


func ward_end(_exiting: bool) -> void:
	_ward_phase_active = 0
	_ward_cats_live = false
	_clear_pending_pour()
	_clear_cats(true)


func _on_beaten() -> void:
	_clear_pending_pour()
	_clear_cats(false)
	super()


func _exit_tree() -> void:
	_clear_pending_pour()
	_clear_cats(false)
	super()
