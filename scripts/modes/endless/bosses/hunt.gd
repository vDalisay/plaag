extends Exterminator
## Shared contract of the four Endless hunts. The Spawner owns arrival, Trophy
## listeners and retirement. Each hunter chooses its own tells and recoveries.
const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Pigment := preload("res://scripts/style/enemy_ink.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
## What the Hourglass never holds: his coming, his fall.
const UNHELD := ["walk_in", "entrance", "death"]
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
	return action


func runs_during_ward() -> bool:
	return kind == "doctor" and raid.active


func is_exposed() -> bool:
	return weak


func _build() -> void:
	colony = get_tree().get_first_node_in_group("colony") as Colony
	if DisplayServer.get_name() != "headless":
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


func _physics_process(delta: float) -> void:
	if held():
		velocity = Vector3.ZERO
		return
	age += delta
	if not is_beaten and raid.tick(delta):
		if figure:
			figure.pose(global_position, heading, age, pose_action(), 0.55, 0.0)
		if runs_during_ward():
			during(delta, lead_rat())
		return
	var lead := lead_rat()
	if not is_beaten and lead:
		if action == "walk_in":
			var cam := get_viewport().get_camera_3d()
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
		during(delta, lead)
		if action == "walk" or walks_in_action():
			travel(delta, lead)
		elif action == "entrance" and flat_dist(global_position, lead.global_position) > 10:
			approach(lead.global_position, 5.6, delta)
		else:
			velocity = Vector3.ZERO
		if action == "walk" and get_tree().get_node_count_in_group("exterminator") > 1:
			move_and_collide(_apart() * delta)
		if zone:
			zone.danger_time_left = maxf(time_until_impact(), 0.01)
	remaining = maxf(0.0, remaining - delta)
	if not is_beaten and remaining <= 0.0 and lead:
		if action == "entrance":
			has_arrived = true
			arrived.emit()
		advance(lead)
	if figure:
		figure.pose(global_position, heading, age, pose_action(), 1.0 - remaining / duration, clampf(velocity.length() / 3.0, 0.0, 1.0))


## The Hourglass holds him where he stands, his blow and its mark with him. A
## Ward, its exhaustion, his entrance and his fall run on.
func held() -> bool:
	return Hourglass.held() and not is_beaten and not raid.active and raid.exhausted <= 0.0 and not raid.shrug.active and action not in UNHELD


func enter(pose: String, seconds: float, exposed := false) -> void:
	clear_zone()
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
	if flat_dist(global_position, lead.global_position) > 1.4:
		approach(lead.global_position, walk_speed, delta)
	else:
		velocity = Vector3.ZERO


func walks_in_action() -> bool:
	return false


func approach(at: Vector3, speed: float, delta: float) -> void:
	var dir := flat(at - global_position).normalized()
	if dir.length_squared() < 0.01:
		return
	heading = dir
	walk(dir, speed, delta)


func aim(at: Vector3) -> void:
	focus = flat(at)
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


func clear_zone() -> void:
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
	_on_beaten()
	if has_meta("journeyman"):
		# A lesser Exterminator gets the shorter pile and its smaller shake
		# (gnaws.gd); the boss's own fall keeps the big one.
		Gnaws.pile(get_tree(), global_position, Gnaws.LESSER, 0.55, 0.2)
	else:
		GameFeel.shake_camera(get_tree(), 0.34)
	# An Area can end during the fall. A bound signal disconnects on exit.
	get_tree().create_timer(duration, false).timeout.connect(_finish_fall, CONNECT_ONE_SHOT)


func _finish_fall() -> void:
	if not is_inside_tree():
		return
	Vfx.play(get_tree(), &"ext_beaten", global_position)
	beaten.emit()


func _exit_tree() -> void:
	raid.cancel_shrug()
	clear_zone()
