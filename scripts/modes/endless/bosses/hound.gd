extends Terrier
## One of the Rat-catcher's terriers, cut for this street: his own drawings, twelve
## a second, over the terrier that the town keeps.
const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
const SIZE := 1.2
var master: Node3D
var heel := true
var flank := 1.0
var _block := MeshInstance3D.new()
var _tick := -1
var _white := false


func _build() -> void:
	super()
	_model.root.visible = false
	_block.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_block.mesh = Foundry.now("hound", "stand")
	_block.scale = Vector3.ONE * SIZE
	_visual.add_child(_block)
	Foundry.each("hound", "lift", 2.2)


func recall() -> void:
	if mode == Mode.DEAD:
		return
	_free_telegraph()
	mode = Mode.HUNT
	heel = true


func _physics_process(delta: float) -> void:
	if not heel or mode == Mode.DEAD or not is_instance_valid(master):
		super(delta)
		return
	if Hourglass.held():
		velocity = Vector3.ZERO
		return
	var dir: Vector3 = master.heading
	var offset := master.global_position + dir * 1.6 + dir.cross(Vector3.UP) * flank * 1.3 - global_position
	offset.y = 0.0
	_move(offset.normalized(), minf(run_speed, offset.length() * 4.0), delta)
	_gait += delta
	_animate()


func _animate() -> void:
	super()
	# Printed in paper inside an ink line while a hit's flash lasts (ink_titan's `flash`).
	var white := infection.flashing(Time.get_ticks_msec())
	if white != _white:
		_white = white
		_block.set_instance_shader_parameter(&"flash", 1.0 if white else 0.0)
	var tick := floori(_gait * 12.0)
	if tick == _tick or mode == Mode.DEAD:
		return
	_tick = tick
	var key := "stand"
	if mode == Mode.WINDUP or mode == Mode.CHARGE_WINDUP:
		key = "crouch"
	elif mode == Mode.LUNGE:
		key = "lunge"
	elif Vector2(velocity.x, velocity.z).length() > 0.4:
		key = "run%d" % posmod(tick / 2, 2)
	_block.mesh = Foundry.now("hound", key)
	# As large as his master is drawn: a Journeyman's dogs are small (figure.gd).
	var figure: Node = master.get("figure") if is_instance_valid(master) else null
	_block.scale = Vector3.ONE * SIZE * (float(figure.get("scale_by")) if figure else 1.0)
	Foundry.pigment("hound")


func _on_died() -> void:
	super()
	_block.mesh = Foundry.now("hound", "dead")
	# Dead, it fights no more: no edge in the enemy's ink (enemy_edge.gd), and down among the rats.
	_block.set_instance_shader_parameter(&"edged", 0.0)
	_block.set_instance_shader_parameter(&"lift_scale", 0.0)
	_block.set_instance_shader_parameter(&"flash", 0.0)
	_white = false