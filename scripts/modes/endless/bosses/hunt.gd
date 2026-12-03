extends Exterminator
## Shared contract of the four Endless hunts. The Spawner owns arrival, Trophy
## listeners and retirement. Each hunter chooses its own tells and recoveries.
const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Pigment := preload("res://scripts/style/enemy_ink.gd")
@export var kind := "catcher"
var figure: Figure
var colony: Colony
var action := "entrance"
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
	voice.stream = preload("res://scripts/modes/endless/bosses/music.gd").phrase(whistle,strong)
	voice.play()

func dress_kind() -> String:
	return kind

func is_exposed() -> bool:
	return weak

func _build() -> void:
	colony = get_tree().get_first_node_in_group("colony") as Colony
	if DisplayServer.get_name() != "headless":
		figure = Figure.new()
		_visual.add_child(figure)
		figure.setup(kind)

func _tower() -> void:
	crown = Figure.SCALE[kind] * 83.0
	infection.cleanse_rate = 0.08
	infection.gain_half = 1.25
	infection.gain_multiplier = 1.0
	infection.gain_cap = 2.15
	infection.ward_left = duration
	infection.ward_at.clear()

func _physics_process(delta: float) -> void:
	age += delta
	var lead := lead_rat()
	if not is_beaten and lead:
		during(delta,lead)
		if action == "walk":
			travel(delta,lead)
		elif action == "entrance" and flat_dist(global_position,lead.global_position) > 10:
			approach(lead.global_position,5.6,delta)
		else:
			velocity = Vector3.ZERO
		if action == "walk" and get_tree().get_node_count_in_group("exterminator") > 1:
			move_and_collide(_apart()*delta)
		if zone:
			zone.danger_time_left = maxf(remaining,0.01)
	remaining = maxf(0.0,remaining-delta)
	if not is_beaten and remaining <= 0.0 and lead:
		if action == "entrance":
			has_arrived = true
			arrived.emit()
		advance(lead)
	if figure:
		figure.pose(global_position,heading,age,action,1.0-remaining/duration,clampf(velocity.length()/3.0,0.0,1.0))

func enter(pose: String, seconds: float, exposed := false) -> void:
	clear_zone()
	action = pose
	duration = seconds
	remaining = seconds
	weak = exposed
	infection.gain_cap = 6.8 if weak else 2.15
	infection.gain_half = 0.55 if weak else 1.25

func travel(delta: float, lead: Node3D) -> void:
	if flat_dist(global_position,lead.global_position) > 1.4:
		approach(lead.global_position,walk_speed,delta)
	else:
		velocity = Vector3.ZERO

func approach(at: Vector3, speed: float, delta: float) -> void:
	var dir := flat(at-global_position).normalized()
	if dir.length_squared() < 0.01:
		return
	heading = dir
	walk(dir,speed,delta)

func aim(at: Vector3) -> void:
	focus = flat(at)
	var d := flat(focus-global_position)
	if d.length_squared() > 0.01:
		heading = d.normalized()

func circle(at: Vector3, radius: float) -> void:
	zone = world_zone("Warning",at)
	zone.set_circle(at,radius,remaining)

func arc(radius: float, half: float) -> void:
	zone = world_zone("AxeArc",global_position)
	zone.set_arc(global_position,heading,radius,half,0.5,remaining)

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
	enter("death",1.3)
	velocity = Vector3.ZERO

func _on_died() -> void:
	if is_beaten:
		return
	is_beaten = true
	remove_from_group("townsfolk")
	collision_layer = 0
	collision_mask = 0
	_shape.set_deferred("disabled",true)
	_on_beaten()
	GameFeel.shake_camera(get_tree(),0.34)
	await get_tree().create_timer(duration,false).timeout
	Vfx.play(get_tree(),&"ext_beaten",global_position)
	beaten.emit()

func _exit_tree() -> void:
	clear_zone()

