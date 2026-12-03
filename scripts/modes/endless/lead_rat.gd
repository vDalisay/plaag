extends LeadRat

## Camera and damage queries read the same street footprint. The navigation shape
## stays at its ordinary radius so the King can fold through a narrow lane.
var girth := 1.0
var swallowed := 0.0
var leap_velocity := Vector3.ZERO
var leap_left := 0.0
var incoming_damage_scale := 1.0

## In Endless the Lead Rat's own teeth do the work of one follower's, on two at once.
const CLEAVE := 2
const SWIPE_ARC := 78.0


func _ready() -> void:
	var teeth := BiteComponent.new()
	teeth.name = "BiteComponent"
	teeth.cleave_targets = CLEAVE
	add_child(teeth)
	_bite = teeth
	super()


## Four claws in front of the rat as wide as the Bite reaches, as long as it takes; the
## next one comes from the other side. Perks that widen or hasten the Bite show here.
func _on_bit(target: Node3D) -> void:
	var to := target.global_position - global_position
	to.y = 0.0
	if to.length_squared() < 0.0001:
		to = _visual.global_basis.z
	_swiped = not _swiped
	Vfx.play(get_tree(), &"swipe", global_position, to, _bite.bite_range + 0.9, clampf(_bite.cooldown * 0.6, 0.26, 0.34))
	if _bite.bite_range > 2.6:
		Vfx.play(get_tree(), &"swipe", global_position, -to, _bite.bite_range + 0.4, 0.28)
	for other in _bite.find_targets(_bite.cleave_targets):
		Vfx.play(get_tree(), &"bitten", other.global_position + Vector3(0.0, 0.0, -0.5), Vector3.ZERO, 1.35)
	if _bite.cooldown > 0.5 and _recoil == INF:
		_lunge_t = 0.0

var _swiped := false


## How much of a Lead Rat it is yet, 0..1.
func grow(share: float) -> void:
	_model.root.scale = Vector3.ONE * (visual_scale / MODEL_SCALE) * lerpf(0.74, 1.0, share)

func set_bulk(value: float) -> void:
	var weight_change := sqrt(value / girth)
	girth = value
	acceleration /= weight_change
	deceleration /= weight_change
	var colony := _get_colony()
	if colony:
		colony.configure_bite(_bite)

func _physics_process(delta: float) -> void:
	super(delta)
	if leap_left > 0.0 and not is_dead and not is_hidden:
		move_and_collide(leap_velocity * minf(delta, leap_left))
		leap_left -= delta

func damage_point(origin: Vector3) -> Vector3:
	return global_position.move_toward(Vector3(origin.x, global_position.y, origin.z), (girth - 1.0) * 0.84)

# Later Vigilance makes a landed strike more dangerous. Dodges still avoid it.
func hit(damage := 1.0) -> void:
	var director := get_tree().get_first_node_in_group("round_director") as RoundDirector
	var pressure := clampf(director.vigilance - 4, 0, 12) if director else 0.0
	super(damage * (1.0 + 0.65 * pressure) * incoming_damage_scale)
	# Endless has no Hide. The shared bot otherwise suppresses Surge after a low-health hit.
	if bot_mode:
		_bot_want_hide = false
