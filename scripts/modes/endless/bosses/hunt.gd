extends Exterminator
## Shared contract of the four Endless hunts. The Spawner owns arrival, Trophy
## listeners and retirement. Each hunter chooses its own tells and recoveries.
const Barrage := preload("res://scripts/modes/endless/bosses/barrage.gd")
const Defence := preload("res://scripts/modes/endless/defence.gd")
var defence := Defence.new()
const ThrowSite := preload("res://scripts/modes/endless/bosses/throw_site.gd")
var sites: Array[ThrowSite] = []
var barrage: Barrage
var turns_to_barrage := 1
var playground_turn := Callable()
var _stand_until := 0.0
var _retry_direction := 0
const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Pigment := preload("res://scripts/style/enemy_ink.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
## What the Hourglass never holds: his coming, his fall.
const UNHELD := ["walk_in", "entrance", "death"]
const TURN_RATE := 3.1
const RESUME_GAP := 1.0
var _goal := Vector3.INF
var _planted := false
var _stride := 0.0
var _stride_until := 0.0
@export var kind := "catcher"
signal presented
var raid := preload("res://scripts/modes/endless/bosses/ward.gd").new()
var figure: Figure
var colony: Colony
var action := "walk_in"
var duration := 2.0
var remaining := 2.0
var age := 0.0
var beat_count := 0
var weak := false
var focus := Vector3.ZERO
var heading := Vector3.RIGHT
var zone: DangerZone
var voice: AudioStreamPlayer3D


func sound(whistle: bool, strong := false) -> void:
	if not figure:
		return
	if not voice:
		voice = AudioStreamPlayer3D.new()
		voice.volume_db = -6
		add_child(voice)
	voice.stream = preload("res://scripts/modes/endless/bosses/music.gd").phrase(whistle, strong)
	voice.play()


func dress_kind() -> String:
	return kind


func art_kind() -> String:
	return kind


func pose_action() -> String:
	if raid.shrug.active and kind in ["catcher", "doctor", "piper"]:
		return "shrug"
	return action


func pose_position() -> Vector3:
	return global_position


func pose_phase() -> float:
	if raid.shrug.active and kind in ["catcher", "doctor", "piper"]:
		return 1.0 - raid.shrug.left / raid.shrug.WARN
	return 0.55 if action in ["ward", "exhausted"] else 1.0 - remaining / duration


func runs_during_ward() -> bool:
	return kind == "doctor" and raid.active


func is_exposed() -> bool:
	return weak


func _build() -> void:
	colony = get_tree().get_first_node_in_group("colony") as Colony
	if DisplayServer.get_name() != "headless" or "--steady" in OS.get_cmdline_user_args():
		figure = Figure.new()
		_visual.add_child(figure)
		figure.setup(kind, has_meta("journeyman"))
		figure.infection = infection


func _tower() -> void:
	crown = Figure.SCALE[kind] * 83.0
	infection.cleanse_rate = 0.08
	infection.gain_half = 6.0
	infection.gain_multiplier = 1.0
	infection.gain_cap = 2.15
	infection.ward_left = duration
	raid.setup(get_parent(), self, kind, infection, get_parent().hunts + 1)


const Feast := preload("res://scripts/modes/endless/bosses/feast.gd")
var feast: Feast


func leave_throw(at: Vector3, radius: float, seconds: float, token: String, pace: float, cap: int) -> void:
	if sites.size() >= cap:
		sites.pop_front().retire()
	var site := ThrowSite.new()
	site.land(self, at, radius, seconds, token, pace)
	sites.append(site)


func _step_sites(delta: float) -> void:
	for i in range(sites.size() - 1, -1, -1):
		if sites[i].step(delta, self):
			sites[i].retire()
			sites.remove_at(i)


func _clear_sites() -> void:
	for site in sites:
		site.retire()
	sites.clear()


func _physics_process(delta: float) -> void:
	if held():
		velocity = Vector3.ZERO
		return
	age += delta
	if not sites.is_empty():
		_step_sites(delta)
	if not is_beaten and raid.tick(delta):
		if figure:
			figure.pose(global_position, heading, age, pose_action(), pose_phase(), 0.0)
		if runs_during_ward():
			during(delta, lead_rat())
		return
	var lead := lead_rat()
	if not is_beaten and lead:
		if action == "walk_in":
			var view := get_viewport()
			var cam := view.get_camera_3d() if view else null
			var range_in_view := clampf(cam.size * 0.42, 6.0, 13.0) if cam else 10.0
			if flat_dist(global_position, lead.global_position) > range_in_view and age < 15.0:
				approach(lead.global_position, 5.6, delta)
				infection.ward_left = 0.2
				if figure:
					figure.pose(global_position, heading, age, "walk", 0, 1.0)
				return
			enter("entrance", 2.0)
			aim(lead.global_position)
			infection.ward_left = duration
			presented.emit()
		defence.step(delta, colony, global_position, lead.global_position, attack_reach(), true)
		during(delta, lead)
		if barrage:
			barrage.step(self, lead, delta)
		if action == "walk" or walks_in_action():
			if action == "walk" and age < _stand_until:
				velocity = Vector3.ZERO
			elif action == "walk" and _retry_direction != 0:
				var toward := flat(lead.global_position - global_position).normalized()
				approach(global_position + (toward if toward != Vector3.ZERO else heading) * _retry_direction, walk_speed, delta, 0.0)
			elif defence.knot.is_finite() and action == "walk":
				approach(defence.knot, walk_speed, delta)
			else:
				travel(delta, lead)
		elif action == "entrance" and flat_dist(global_position, lead.global_position) > 10:
			approach(lead.global_position, 5.6, delta)
		else:
			velocity = Vector3.ZERO
		if action == "walk" and get_tree().get_node_count_in_group("exterminator") > 1:
			move_and_collide(_apart() * delta)
		if zone:
			# The Piper's note can take rats before its pose ends.
			if kind == "piper" and time_until_impact() <= delta and not zone.has_meta(&"struck"):
				zone.set_meta(&"struck", true)
				smash(zone)
			zone.danger_time_left = maxf(time_until_impact(), 0.01)
	if barrage and not lead:
		enter("walk", 1.0)
	remaining = maxf(0.0, remaining - delta)
	if not is_beaten and remaining <= 0.0 and lead:
		if action == "entrance":
			has_arrived = true
			arrived.emit()
		if barrage:
			enter("barrage_rest", 1.65 + barrage_rest_extra(), true)
		elif action == "barrage_rest":
			enter("walk", 0.8)
		elif playground_turn.is_valid() and action in ["entrance", "walk"]:
			playground_turn.call(self)
		elif not _try_barrage(lead):
			advance(lead)
	if figure:
		figure.visible = not is_beaten or is_instance_valid(feast)
		var pose := pose_action()
		var phase := pose_phase()
		if barrage:
			pose = Barrage.TURNS[kind][1]
			if kind == "executioner":
				# One drawing from the hop to the slash (executioner_meshes.gd "dash").
				phase = barrage.elapsed / maxf(duration, 0.01)
		elif action == "barrage_rest":
			pose = Barrage.TURNS[kind][2]
			if figure.drawn == "executioner":
				pose = "dash_rest"
		figure.pose(pose_position(), heading, age, pose, phase, _walk_stride())


func _walk_stride() -> float:
	var pace := clampf(velocity.length() / 3.0, 0.0, 1.0)
	if action != "walk":
		return pace
	# Start the hold on the drawing that actually shows the new gait.
	if floori(age * 12.0) == figure._frame or age < _stride_until:
		return _stride
	if (pace > 0.12) != (_stride > 0.12):
		_stride_until = age + 0.5
	_stride = pace if pace > 0.12 else 0.0
	return _stride


func attack_reach() -> float:
	# The range at which this hunter commits. Wrath has no barrage.
	if Barrage.TURNS.has(kind):
		return Barrage.TURNS[kind][0]
	if kind == "fumigator":
		return 15.0
	return 3.6 if kind == "great_bubo" else 9.0


## Count only attack opportunities, never out-of-reach walk retries. Leave
## the hunter's normal combo counter intact so no regular move gets skipped.
func _try_barrage(lead: Node3D) -> bool:
	if not Barrage.TURNS.has(kind) or has_meta("journeyman"):
		return false
	if action != "walk" and not (action == "entrance" and kind in ["piper", "catcher"]):
		return false
	if flat_dist(global_position, defence.target(lead.global_position)) > float(Barrage.TURNS[kind][0]):
		return false
	if turns_to_barrage > 0:
		turns_to_barrage -= 1
		return false
	return _start_barrage(lead)


## Only called at a free turn. False keeps the ordered move until in reach.
func playground_move(move_name: String) -> bool:
	if move_name.begins_with("walk="):
		enter("walk", float(move_name.trim_prefix("walk=")))
		_stand_until = age + minf(1.0, duration * 0.5)
		return true
	match move_name:
		"bite":
			enter("walk", 0.5, true)
			if figure:
				figure.struck = age
			return true
		"death":
			infection._set_value(100.0)
			return true
		"ward", "exhausted":
			if not raid.active:
				raid.playground_ward()
			if move_name == "exhausted":
				raid.finish_ward()
			return true
	var lead := lead_rat()
	if move_name != "barrage" or not Barrage.TURNS.has(kind) or flat_dist(global_position, defence.target(lead.global_position)) > Barrage.TURNS[kind][0]:
		return false
	return _start_barrage(lead)


## A circling Piper will never close to reel, nor a planted catcher
## back up for a snare. Walk to range on a scripted retry only.
func playground_in_range(far: float, near := 0.0) -> bool:
	var distance := flat_dist(global_position, lead_rat().global_position)
	_retry_direction = 1 if distance > far else -1 if distance < near else 0
	return _retry_direction == 0


func _start_barrage(lead: Node3D) -> bool:
	var next := Barrage.new()
	if not next.prepare(self, lead):
		return false
	enter("barrage", next.length)
	barrage = next
	turns_to_barrage = 3
	return true


## The Hourglass holds him where he stands, his blow and its mark with him. A
## Ward, its exhaustion, his entrance and his fall run on.
func held() -> bool:
	return Hourglass.held() and not is_beaten and not raid.active and raid.exhausted <= 0.0 and not raid.shrug.active and action not in UNHELD


func enter(pose: String, seconds: float, exposed := false, keep_zone := false) -> void:
	_retry_direction = 0
	_stand_until = 0.0
	if not keep_zone:
		clear_zone()
	if pose == "walk" and action != "walk":
		_goal = Vector3.INF
		_stride_until = 0.0
		_stride = 0.0
	action = pose
	duration = seconds
	remaining = seconds
	weak = exposed
	raid.tune(weak)


func raid_pose(warded: bool) -> void:
	clear_zone()
	velocity = Vector3.ZERO
	action = "ward" if warded else "exhausted"
	weak = not warded
	duration = 4.0
	remaining = 2.0
	if kind == "piper":
		call("stop_music")
	if kind == "catcher":
		call("clear_bait")


func raid_resume() -> void:
	enter("walk", 1.0)


func travel(delta: float, lead: Node3D) -> void:
	approach(lead.global_position, walk_speed, delta)


func walks_in_action() -> bool:
	return false


## Seconds more a hunter rests after his barrage (the Executioner fights his axe out).
func barrage_rest_extra() -> float:
	return 0.0


func approach(at: Vector3, speed: float, delta: float, stop := 1.4) -> void:
	# Only the feet follow an eased point. Range checks and aim use the
	# current target, even on the first step of a turn.
	if action == "walk":
		_goal = _goal.lerp(at, 1.0 - exp(-7.0 * delta)) if _goal.is_finite() else at
		var distance := flat_dist(global_position, at)
		_planted = stop > 0.0 and distance <= stop + (RESUME_GAP if _planted else 0.0)
		if _planted:
			velocity = Vector3.ZERO
			return
		at = _goal
	var dir := flat(at - global_position).normalized()
	if dir.length_squared() < 0.01:
		velocity = Vector3.ZERO
		return
	if action == "walk_in" and age <= delta:
		heading = dir
	var angle := heading.signed_angle_to(dir, Vector3.UP)
	heading = heading.rotated(Vector3.UP, clampf(angle, -TURN_RATE * delta, TURN_RATE * delta)).normalized()
	walk(heading, speed * maxf(0.25, heading.dot(dir)), delta)


func aim(at: Vector3) -> void:
	focus = flat(defence.target(at) if action == "walk" else at)
	var d := flat(focus - global_position)
	if d.length_squared() > 0.01:
		heading = d.normalized()


## Most attacks hit at the end of their pose.
func time_until_impact() -> float:
	return remaining


func circle(at: Vector3, radius: float) -> void:
	zone = world_zone("Warning", at)
	zone.set_meta(&"priority_telegraph", true)
	zone.set_circle(at, radius, remaining)


func arc(radius: float, half: float) -> void:
	zone = world_zone("AxeArc", global_position)
	zone.set_meta(&"priority_telegraph", true)
	zone.set_arc(global_position, heading, radius, half, 0.5, remaining)


## A stationary thrust uses the charge's printed strip and its exact hit test.
func thrust(reach: float, half_width: float) -> void:
	var lane := Barrage.Charge.new()
	lane.start = flat(global_position)
	lane.direction = heading
	lane.finish = lane.start + heading * reach
	lane.set_meta(&"barbed", true)
	lane.mark(self, half_width, remaining)
	zone = lane
	focus = lane.finish


func strike_thrust(lead: Node3D, tip: DangerZone = null) -> void:
	smash(zone)
	smash(tip)
	var inside := func(p: Vector3) -> bool:
		return zone.danger_contains(p) or (tip != null and tip.danger_contains(p))
	if colony:
		colony.kill_followers_where(inside)
	if inside.call(lead.global_position):
		lead.hit(1.0, global_position, "impact", self)
	Impact.land(lead, focus, 0.4, heading)
	Impact.jolt(lead, focus, 0.8)


func clear_zone() -> void:
	if barrage:
		barrage.clear()
		barrage = null
	if is_instance_valid(zone):
		zone.retire()
	zone = null


func advance(_lead: Node3D) -> void:
	pass


func during(_delta: float, _lead: Node3D) -> void:
	pass


func _on_bitten(_chunk: float) -> void:
	if figure and weak and age - figure.struck > 0.47:
		figure.struck = age


func _on_cleanse_broken() -> void:
	pass


func _on_beaten() -> void:
	_clear_sites()
	raid.cancel_shrug()
	enter("death", 1.3)
	velocity = Vector3.ZERO


func _on_died() -> void:
	if is_beaten:
		return
	is_beaten = true
	remove_from_group("townsfolk")
	collision_layer = 0
	collision_mask = 0
	_shape.set_deferred("disabled", true)
	feast = Feast.new()
	feast.leave(get_parent(), global_position)
	_on_beaten()
	if has_meta("journeyman"):
		# Keep the Journeyman's smaller death shake and blood spill.
		Gnaws.pile(get_tree(), global_position, Gnaws.LESSER, 0.55, 0.2)
	else:
		GameFeel.shake_camera(get_tree(), 0.34)
	# An Area can end during the fall. A bound signal disconnects on exit.
	get_tree().create_timer(duration, false).timeout.connect(_finish_fall, CONNECT_ONE_SHOT)


func _finish_fall() -> void:
	if not is_inside_tree():
		return
	if figure and is_instance_valid(feast):
		figure.infection = null
		feast.lay(figure)
		figure = null
	Vfx.play(get_tree(), &"ext_beaten", global_position)
	beaten.emit()


func _exit_tree() -> void:
	_clear_sites()
	raid.cancel_shrug()
	clear_zone()
