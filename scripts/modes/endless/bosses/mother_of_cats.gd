extends "res://scripts/modes/endless/bosses/hunt.gd"
## The Mother of Cats (Countryside Exterminator).
## A crone whose skirts pour out a tide of feral cats (reusing scenes/game/cat.tscn
## and the 23 woodcut cat poses in PreyFigures) that hunt the Colony's outer edge
## and carry caught Followers back to her. Each rat brought to her is lost and
## makes her larger and harder to infect. The swarm can kill her cats, and her
## harder Wards pour out more cats at once.

const Light := preload("res://scripts/modes/endless/church/light.gd")
const FeralCat := preload("res://scripts/modes/endless/bosses/feral_cat.gd")
const CAT_SCENE := preload("res://scenes/game/cat.tscn")

const POUR_MARK_TIME := 1.05
const POUR_WARD_MARK_TIME := 1.00
const POUR_RING_RADIUS := 2.65
const MAX_NORMAL_CATS := 6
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


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "recover":
			enter("walk", 1.5)
		"walk":
			if flat_dist(global_position, target_at) > 16.0:
				enter("walk", 0.5)
				return
			beat_count += 1
			var want: int = 3 if beat_count % 3 == 0 else 2
			var room: int = MAX_NORMAL_CATS - living_cats(false)
			if room <= 0:
				enter("recover", 1.4, true)
				return
			aim(target_at)
			begin_skirt_pour(mini(want, room), false)
		"mark_pour":
			_release_pending_pour()
			enter("recover", 1.45, true)


## Dev (playground.gd): `pour` rings her skirts and pours out two cats (three every
## third), as her turn would. While six of hers live it waits, as she does.
func playground_move(move_name: String) -> bool:
	if move_name != "pour":
		return super(move_name)
	var room: int = MAX_NORMAL_CATS - living_cats(false)
	if room <= 0 or not playground_in_range(16.0):
		return false
	beat_count += 1
	aim(defence.target(lead_rat().global_position))
	begin_skirt_pour(mini(3 if beat_count % 3 == 0 else 2, room), false)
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
	var ring_patch: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		ring_patch = lm.open(Light.RING, here, Vector3.RIGHT, Vector2(radius, 0.32), 3)
		ring_patch.gaps(0, [])
		ring_patch.warn(0.0)
	var dz := world_zone("SkirtPourMark", here)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_circle(here, radius, mark_time)
	pending_pour = {
		"count": maxi(1, count),
		"ward": is_ward,
		"ring": ring_patch,
		"zone": dz,
		"t": 0.0,
		"dur": mark_time,
	}
	if not is_ward:
		enter("mark_pour", mark_time)


func _clear_pending_pour() -> void:
	if pending_pour.is_empty():
		return
	var rp: Light.Patch = pending_pour.get("ring") as Light.Patch
	if rp != null:
		rp.close()
	var dz: DangerZone = pending_pour.get("zone") as DangerZone
	if dz != null and is_instance_valid(dz):
		dz.retire()
	pending_pour.clear()


func _release_pending_pour() -> void:
	if pending_pour.is_empty():
		return
	var count: int = int(pending_pour["count"])
	var is_ward: bool = bool(pending_pour["ward"])
	_clear_pending_pour()
	for i in count:
		var ang: float = TAU * float(i) / float(maxi(1, count)) + _rng.randf_range(-0.22, 0.22)
		spawn_feral_cat(ang, is_ward)
	if DisplayServer.get_name() != "headless":
		Impact.land(lead_rat(), global_position, 0.22, heading)
		Vfx.play(get_tree(), &"ext_arrive", global_position)


## Instantiates a feral cat from scenes/game/cat.tscn under her skirts.
func spawn_feral_cat(angle: float, is_ward := false) -> Node3D:
	var cat_node := CAT_SCENE.instantiate() as CharacterBody3D
	cat_node.set_script(FeralCat)
	cat_node.name = "FeralCat_%d" % cats_spawned
	cat_node.set("master", self)
	cat_node.set("colony", colony)
	cat_node.set("is_ward", is_ward)
	cat_node.set("ward_phase", _ward_phase_active)
	var raw_pos: Vector3 = flat(global_position) + Vector3(cos(angle), 0.0, sin(angle)) * 1.65
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(raw_pos.x, raw_pos.z))
		raw_pos = Vector3(r.x, 0.0, r.y)
	cat_node.top_level = true
	add_child(cat_node)
	cat_node.global_position = raw_pos
	cat_node.rotation.y = angle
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
	if not pending_pour.is_empty():
		pending_pour["t"] = float(pending_pour["t"]) + delta
		var dur: float = maxf(0.05, float(pending_pour["dur"]))
		var frac: float = clampf(float(pending_pour["t"]) / dur, 0.0, 1.0)
		var here: Vector3 = flat(global_position)
		var rp: Light.Patch = pending_pour.get("ring") as Light.Patch
		if rp != null:
			rp.put(here)
			rp.warn(frac)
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
