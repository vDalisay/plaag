## Top-down-ish camera that follows the Lead Rat with damping. Looks down at
## `pitch_deg` from `distance` units, and keeps its focus point clamped so the
## view doesn't stray far past the District bounds.
## shake(strength) jolts the view (Lead Rat hit): a decaying random offset of
## about `strength` units, scaled by UiKit.shake_scale() (0 with reduced motion
## or Screen shake off).
extends Camera3D

## The node to follow; if empty, the first node in group "lead_rat".
@export var target_path: NodePath
@export var pitch_deg := 62.0
@export var distance := 30.0
## Extra zoom-out added smoothly as the Colony scales into hundreds/thousands.
@export var max_swarm_zoom := 15.0
@export var fov_deg := 45.0
## Orthographic (the ink look, docs/adr/0002): the view height is the height a
## perspective camera at `distance` with `fov_deg` would see, so zoom keeps working.
@export var orthographic := true
## How far back an orthographic camera sits along its view axis (depth range only).
const ORTHO_BACKOFF := 70.0
## Orthographic only: renders from whole screen pixels along the view's right/up
## axes (the follow itself stays smooth). A sub-pixel step re-samples every hard
## ink edge and hatch, so the town shimmers as it scrolls; a whole-pixel step
## just moves the picture.
@export var pixel_snap := true
## At a steady speed the focus trails by about a quarter second.
@export var damping := 4.0
## District rectangle on the ground (x -> X, y -> Z).
@export var bounds := Rect2(-34.0, -34.0, 68.0, 68.0)
## How far (units) the view may show past the bounds.
@export var overshoot := 4.0
## Shake falls off at this rate (1/s) and wobbles at SHAKE_FREQ Hz.
@export var shake_decay := 9.0
const SHAKE_FREQ := 24.0
## How far the view closes in on a gorging Lead Rat.
const GORGE_ZOOM := 9.0
## Endless: the view keeps close to a rat alone and stands well back from a
## swarm. Set by the mode before the camera enters the tree.
@export var swarm_view := false
## Orthographic view height in metres, interpolated between Colony sizes.
const SWARM_NEAR := 13.0
const SWARM_HEIGHTS := [Vector2(1, SWARM_NEAR), Vector2(100, 23.5), Vector2(400, 34.0), Vector2(1000, 41.5)]
## Rats the Lead Rat's own girth counts for, per unit of its extra footprint.
const GIRTH_RATS := 60.0
## The steady view follows the numbers at this rate, and never faster than this
## (units of view height a second): the dead do not pull it in with a jerk.
const SWARM_EASE := 0.30
const SWARM_OUT := 1.6
const SWARM_IN := 0.45
## While a point is held (an end boss's seal), the view eases out to it this much
## faster and no faster than HOLD_OUT, so the whole seal is in the picture as it closes.
const HOLD_EASE := 2.4
const HOLD_OUT := 16.0
## A gorging Lead Rat takes this share of the view, but never below GORGE_LEAST.
const GORGE_SHARE := 0.22
const GORGE_LEAST := 10.5
## The view height shakes and punches were drawn for.
const FEEL_VIEW := 24.85

var _target: Node3D
var _colony: Node
var _focus := Vector3.ZERO
var _shake := 0.0
var _shake_t := 0.0
var _punch := Vector3.ZERO
var _cur_distance := 30.0
## The lowest the swarm's view goes, for whatever must stay in the picture.
var least_view := 0.0
## A point the view frames instead of its target (an end boss's seal), and how far
## the view leans to it: 0 follows the target alone, 1 holds the point.
var hold_at := Vector3.ZERO
var hold := 0.0
var _steady := NAN           # swarm_view: the view height it has eased to


func _ready() -> void:
	if orthographic:
		projection = PROJECTION_ORTHOGONAL
	else:
		projection = PROJECTION_PERSPECTIVE
	fov = fov_deg
	_cur_distance = distance
	rotation_degrees = Vector3(-pitch_deg, 0.0, 0.0)
	_find_target()
	if _target:
		_focus = _clamp_focus(_flat(_target.global_position))
	if swarm_view:
		_cur_distance = SWARM_NEAR / (2.0 * tan(deg_to_rad(fov_deg) * 0.5))
	_place()


func _process(delta: float) -> void:
	if _target == null or not is_instance_valid(_target):
		_find_target()
		if _target == null:
			return
	if swarm_view:
		_ease_steady(delta)
	var want_dist := _target_distance()
	_cur_distance = lerpf(_cur_distance, want_dist, 1.0 - exp(-(8.0 if want_dist < _cur_distance else 3.4) * delta))
	var goal := _clamp_focus(_flat(_target.global_position).lerp(_flat(hold_at), clampf(hold, 0.0, 1.0)))
	_focus = _focus.lerp(goal, 1.0 - exp(-damping * delta))
	if _shake > 0.001:
		_shake *= exp(-shake_decay * delta)
		_shake_t += delta
	else:
		_shake = 0.0
	if _punch.length_squared() > 0.0001:
		_punch *= exp(-18.0 * delta)
	else:
		_punch = Vector3.ZERO
	_place()


## Jolts the view by about `strength` units, scaled by the Screen shake setting.
func shake(strength: float) -> void:
	var k := UiKit.shake_scale()
	if k <= 0.0:
		return
	_shake = maxf(_shake, strength * k * _feel())


## The view lunges `by` units in and comes back with the follow (a bite).
func lunge(by: float) -> void:
	# Several impacts can land before the next follow step, and together they
	# could push the view through zero. Stop them at half the closest view used
	# while gorging: no single bite comes near that, so every one still lunges.
	var closest := 0.5 * GORGE_LEAST / (2.0 * tan(deg_to_rad(fov_deg) * 0.5))
	_cur_distance = maxf(closest, _cur_distance - by * UiKit.shake_scale() * _feel())


## Directional recoil kick (Lead Rat Bite, heavy strikes), decays quickly.
func punch(dir: Vector3, strength: float) -> void:
	var k := UiKit.shake_scale()
	if k <= 0.0:
		return
	var d := Vector3(dir.x, 0.0, dir.z)
	if d.length_squared() < 0.0001:
		return
	_punch += d.normalized() * strength * k * _feel()
	var most := 0.9 * _feel()
	if _punch.length() > most:
		_punch = _punch.normalized() * most


## Snaps the view onto the target at once (after a respawn or teleport).
func snap() -> void:
	_steady = NAN
	_cur_distance = _target_distance()
	if _target:
		_focus = _clamp_focus(_flat(_target.global_position))
		_place()


func _target_distance() -> float:
	if _colony == null or not is_instance_valid(_colony):
		_colony = get_tree().get_first_node_in_group("colony")
	if _colony == null:
		return distance
	var adults: Variant = _colony.get("adult_count")
	var pups: Variant = _colony.get("pup_count")
	var total := (int(adults) if adults is int else 1) + (int(pups) if pups is int else 0)
	# Smooth logarithmic zoom-out: 1..10 = base, 100 = +5.5u, 1000 = +11.5u, 2500+ = +max_swarm_zoom.
	if swarm_view:
		return _swarm_distance()
	var t := clampf(log(maxf(float(total), 1.0) / 8.0) / log(300.0), 0.0, 1.0)
	if Settings.reduce_motion:
		return distance + max_swarm_zoom * t
	var gorge_v: Variant = _colony.get("gorge_intensity")
	var gorge := float(gorge_v) if (gorge_v is float or gorge_v is int) else 0.0
	return distance + max_swarm_zoom * t - smoothstep(0.22, 0.80, gorge) * GORGE_ZOOM


## Endless: view height for the rats there are, counting the Lead Rat's girth
## (1.0 = its normal size) as the rats it would weigh.
func _swarm_height() -> float:
	var rats := 0.0
	if _colony != null and is_instance_valid(_colony):
		rats = float(int(_colony.get("adult_count")) + int(_colony.get("pup_count")))
	var girth: Variant = _target.get("girth") if _target != null and is_instance_valid(_target) else null
	if girth is float:
		rats += GIRTH_RATS * (girth * girth - 1.0)
	var height: float = SWARM_HEIGHTS[-1].y
	for i in range(1, SWARM_HEIGHTS.size()):
		var a: Vector2 = SWARM_HEIGHTS[i - 1]
		var b: Vector2 = SWARM_HEIGHTS[i]
		if rats <= b.x:
			height = lerpf(a.y, b.y, clampf(inverse_lerp(a.x, b.x, rats), 0.0, 1.0))
			break
	return maxf(least_view, height)


func _ease_steady(delta: float) -> void:
	if _colony == null or not is_instance_valid(_colony):
		return
	var want := _swarm_height()
	if is_nan(_steady):
		_steady = want
	var held := clampf(hold, 0.0, 1.0)
	var rate := lerpf(SWARM_EASE, HOLD_EASE, held)
	_steady += clampf((want - _steady) * rate, -SWARM_IN, lerpf(SWARM_OUT, HOLD_OUT, held)) * delta


func _swarm_distance() -> float:
	var height := _steady if not is_nan(_steady) else _swarm_height()
	if not Settings.reduce_motion:
		var gorge := smoothstep(0.22, 0.80, float(_colony.get("gorge_intensity")))
		height -= gorge * minf(height * GORGE_SHARE, maxf(0.0, height - GORGE_LEAST))
	return height / (2.0 * tan(deg_to_rad(fov_deg) * 0.5))


## Shakes, punches and lunges keep their size on the page as the view moves back.
func _feel() -> float:
	return clampf(size / FEEL_VIEW, 0.55, 1.6) if swarm_view else 1.0


func _find_target() -> void:
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D
	if _target == null:
		_target = get_tree().get_first_node_in_group("lead_rat") as Node3D


func _place() -> void:
	if orthographic:
		size = 2.0 * _cur_distance * tan(deg_to_rad(fov_deg) * 0.5)
		global_position = _focus + global_transform.basis.z * ORTHO_BACKOFF + _punch
	else:
		global_position = _focus + global_transform.basis.z * _cur_distance + _punch
	if _shake > 0.0:
		var t := _shake_t * SHAKE_FREQ
		var b := global_transform.basis
		global_position += (b.x * sin(t * 1.0 + 0.3) * cos(t * 0.53) + b.y * sin(t * 1.31 + 1.7)) * _shake
	if orthographic and pixel_snap and DisplayServer.get_name() != "headless":
		global_position = _snap_to_pixels(global_position)


## Rounds `p` to the screen-pixel grid along the view's right and up axes.
func _snap_to_pixels(p: Vector3) -> Vector3:
	var vp := get_viewport()
	var rows := float(vp.size.y) if vp is SubViewport else float((vp as Window).size.y)
	if rows * vp.scaling_3d_scale < 1.0:
		return p
	var px := size / (rows * vp.scaling_3d_scale)
	var b := global_transform.basis
	var x := p.dot(b.x)
	var y := p.dot(b.y)
	return p + b.x * (roundf(x / px) * px - x) + b.y * (roundf(y / px) * px - y)


func _flat(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z)


## Clamps the ground focus so the visible ground stays within bounds + overshoot.
## Extents are measured on the ground plane: the half width at the focus
## depth, and how far the top / bottom screen edges reach from the focus.
func _clamp_focus(f: Vector3) -> Vector3:
	var vp := get_viewport().get_visible_rect().size
	var aspect := vp.x / maxf(vp.y, 1.0)
	var half_v := deg_to_rad(fov_deg) * 0.5
	var pitch := deg_to_rad(pitch_deg)
	var dist := _cur_distance
	var height := dist * sin(pitch)
	var back := dist * cos(pitch)
	var half_w := dist * tan(half_v) * aspect
	var up_reach := height / tan(pitch - half_v) - back
	var down_reach := back - height / tan(minf(pitch + half_v, PI * 0.5 - 0.001))
	var lo_x := bounds.position.x + half_w - overshoot
	var hi_x := bounds.end.x - half_w + overshoot
	var lo_z := bounds.position.y + up_reach - overshoot
	var hi_z := bounds.end.y - down_reach + overshoot
	f.x = clampf(f.x, lo_x, hi_x) if lo_x <= hi_x else bounds.get_center().x
	f.z = clampf(f.z, lo_z, hi_z) if lo_z <= hi_z else bounds.get_center().y
	return f
