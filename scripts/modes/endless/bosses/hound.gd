extends Terrier
var master: Node3D
var heel := true
var flank := 1.0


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
	var dir: Vector3 = master.heading
	var offset := master.global_position + dir * 1.6 + dir.cross(Vector3.UP) * flank * 1.3 - global_position
	offset.y = 0.0
	_move(offset.normalized(), minf(run_speed, offset.length() * 4.0), delta)
	_gait += delta
	_animate()
