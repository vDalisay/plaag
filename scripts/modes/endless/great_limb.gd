extends RefCounted
## One limb with a will: it rises, hangs, and then slams along a line, sweeps the
## street, or takes a house and pulls it down whole. Everything is a pose held for
## a twelfth of a second or more; a blow is slow to rise, three drawings to fall
## and long on the ground, and the tip is always behind the foot.

const Tentacles := preload("res://scripts/modes/endless/tentacles.gd")
const FRAME := 1.0 / 12.0
enum { GONE, RISE, HANG, SLAM, SWEEP, WRAP, SINK }

## How much of it is out, drawing by drawing.
const RISING := [0.06, 0.20, 0.42, 0.66, 0.88, 1.0, 1.0]
const SINKING := [0.94, 0.82, 0.62, 0.38, 0.16, 0.04]
const REAR_UP := 5              # drawings it takes to rear back
const REAR_HOLD := 3
const FALL := 3
const LIE := 7
const HAUL := 7
const SWEEP_BACK := 5
const SWEEP_OVER := 7
const SWEEP_UP := 5
const GRIP := 10                # drawings to go round a house
const CRUSH := 7
const PULL := 9

var owner: RefCounted               # gets struck(), swept(), gripped(), pulled()
var figures: Node                   # tentacles.gd, or null without a page
var limb: Tentacles.Limb
var state := GONE
var t := 0.0
var drawing := -1
var wait := 0.0
var side := 1.0
var king := false               # the largest of them
var facing := 0.0                   # where it looked before
var lot := {}
var house: Node3D
var wet := true
## Drawings it lies where it fell (a god's own lies longer: its cost, wrath.gd).
var lying := LIE
var _path: Array[Vector3] = []
var _rest := Vector3.ZERO
var _turn := Vector3.ZERO


func rise(tentacles: Node, at: Vector3, yaw: float, girth: float, length: float) -> bool:
	figures = tentacles
	limb = tentacles.take()
	if limb == null:
		return false
	limb.root = at
	limb.yaw = yaw
	limb.girth = girth
	limb.length = length
	_go(RISE)
	return true


func _go(next: int) -> void:
	state = next
	t = 0.0
	drawing = -1


func busy() -> bool:
	return state != HANG


func reach() -> float:
	return limb.length * 0.92


## The point on the ground its blow ends at.
func end_of(yaw: float) -> Vector3:
	return limb.root + Vector3(sin(yaw), 0, cos(yaw)) * reach()


func slam(yaw: float) -> void:
	facing = limb.yaw
	limb.yaw = yaw
	_go(SLAM)


func sweep(yaw: float, way: float) -> void:
	facing = limb.yaw
	limb.yaw = yaw
	side = way
	_go(SWEEP)


func sink() -> void:
	if state != SINK and state != GONE:
		facing = limb.yaw
		_go(SINK)


## Takes hold of a house from where it stands.
func wrap(of: Dictionary, mirror: float) -> void:
	lot = of
	house = of.house
	side = mirror
	_path = path_over(of, mirror, limb.girth)
	limb.root = _path[0]
	_rest = house.visual.position
	_turn = house.visual.rotation
	_go(WRAP)


## Up the near wall and slantwise over the roof, down behind, and over it again: two
## bands of it lie across what the page sees, and the tip feels along the front.
static func path_over(of: Dictionary, mirror: float, girth: float) -> Array[Vector3]:
	var root: Node3D = of.root
	var xf := Transform3D(root.global_transform.basis.orthonormalized(), root.global_position)
	var hx: float = of.size.x * 0.5
	var hz: float = of.size.y * 0.5
	var eave: float = of.boxes[0][0].y * 2.0
	var ridge: float = of.boxes[1][0].y + of.boxes[1][1].y
	# Always from the side the page sees, whichever way the house faces.
	var near := 1.0 if xf.basis.z.z >= 0.0 else -1.0
	var out: Array[Vector3] = []
	var lie := girth * 0.62
	var roof := func(x: float, u: float) -> Vector3:
		# On the near slope (u from 0 at the eaves to 1 at the ridge), or down the far one.
		return Vector3(x * hx, lerpf(eave, ridge, 1.0 - absf(1.0 - u)) + lie, hz * (1.0 - u) + lie * 0.5 * signf(1.0 - u))
	for p: Vector3 in [Vector3(-0.72 * hx, -0.4, hz + 1.3 + girth), Vector3(-0.74 * hx, eave * 0.55, hz + 0.5 + girth * 0.8), roof.call(-0.62, 0.25), roof.call(-0.10, 0.70), roof.call(0.30, 1.0), roof.call(0.62, 1.55),
			Vector3(hx * 0.78, eave * 0.6, -hz - 0.4 - lie), Vector3(-0.1 * hx, eave * 0.5, -hz - 0.5 - lie), roof.call(-0.42, 1.5), roof.call(-0.20, 1.02), roof.call(0.22, 0.60), roof.call(0.66, 0.18),
			Vector3(0.80 * hx, eave * 0.6, hz + 0.35 + lie), Vector3(0.45 * hx, eave * 0.36, hz + 0.5 + lie), Vector3(0.05 * hx, eave * 0.44, hz + 0.4 + lie * 0.6)]:
		out.append(xf * Vector3(p.x * mirror * near, p.y, p.z * near))
	out[0].y = -0.4
	return out


func tick(delta: float, beat: float) -> void:
	if state == GONE:
		return
	t += delta
	wait -= delta
	var now := int(t / FRAME)
	if now == drawing:
		return
	# A slow frame may skip a drawing, never a blow.
	var first := drawing + 1
	drawing = now
	match state:
		RISE: _draw_rise(now, beat)
		HANG: _pose(Tentacles.HANG, Tentacles.HANG, 1.0, 1.0, 0.4, beat)
		SLAM: _draw_slam(first, now, beat)
		SWEEP: _draw_sweep(first, now, beat)
		WRAP: _draw_wrap(first, now)
		SINK: _draw_sink(now, beat)


func _pose(was: Array, next: Array, u: float, out: float, lag: float, beat: float, was_yaw := INF, alive := 1.0) -> void:
	figures.stand(limb, was, next, u, out, lag, was_yaw, alive, beat)


func _draw_rise(now: int, beat: float) -> void:
	if now == 0:
		owner.broke_out(self)
	if now >= RISING.size():
		_go(HANG)
		_pose(Tentacles.HANG, Tentacles.HANG, 1.0, 1.0, 0.4, beat)
		return
	_pose(Tentacles.RISE, Tentacles.HANG, clampf((now - 2) / 4.0, 0.0, 1.0), RISING[now], 0.3, beat, INF, 0.5)


func _draw_sink(now: int, beat: float) -> void:
	if now >= SINKING.size():
		end()
		return
	_pose(Tentacles.HANG, Tentacles.RISE, now / 3.0, SINKING[now], 0.3, beat, INF, 0.4)


func _draw_slam(first: int, now: int, beat: float) -> void:
	var up := REAR_UP + REAR_HOLD
	var down := up + FALL
	for d in range(first, now + 1):
		if d == down:
			owner.struck(self)
		elif d > down and d < down + 4:
			owner.shook(self, d - down)
	if now < REAR_UP:
		# The eye reads the gathering: most of it in the first two drawings.
		_pose(Tentacles.HANG, Tentacles.REAR, 1.0 - pow(1.0 - (now + 1.0) / REAR_UP, 2.0), 1.0, 0.35, beat, facing, 0.5)
	elif now < up:
		_pose(Tentacles.REAR, Tentacles.REAR, 1.0, 1.0, 0.0, beat + 0.3 * (now % 2), INF, 0.7)
	elif now < down:
		var k := now - up
		if k == 0:
			_pose(Tentacles.REAR, Tentacles.OVER, 0.55, 1.0, 0.8, beat, INF, 0.0)
		elif k == 1:
			_pose(Tentacles.REAR, Tentacles.OVER, 1.0, 1.0, 0.5, beat, INF, 0.0)
		else:
			_pose(Tentacles.OVER, Tentacles.FLAT, 0.62, 1.0, 0.7, beat, INF, 0.0)
	elif now < down + lying:
		var k := now - down
		if k == 0:
			_pose(Tentacles.FLAT, Tentacles.FLAT, 1.0, 1.0, 0.0, beat, INF, 0.0)
		elif k < 3:
			_pose(Tentacles.FLAT, Tentacles.BOUNCE, 1.0 if k == 1 else 0.45, 1.0, 0.3, beat, INF, 0.0)
		else:
			_pose(Tentacles.FLAT, Tentacles.FLAT, 1.0, 1.0, 0.0, beat, INF, 0.25)
	elif now < down + lying + HAUL:
		# Hauled home by its own foot, the tip dragging last.
		var u := (now - down - lying + 1.0) / HAUL
		if u < 0.55:
			_pose(Tentacles.FLAT, Tentacles.DRAG, u / 0.55, 1.0, 0.6, beat, INF, 0.2)
		else:
			_pose(Tentacles.DRAG, Tentacles.HANG, (u - 0.55) / 0.45, 1.0, 0.5, beat, INF, 0.4)
	else:
		_rest_again(beat)


func _draw_sweep(first: int, now: int, beat: float) -> void:
	var mid := limb.yaw
	var span := 1.25 * side
	var over := SWEEP_BACK + SWEEP_OVER
	for d in range(first, now + 1):
		if d >= SWEEP_BACK and d < over:
			owner.swept(self, _sweep_yaw(mid, span, d - SWEEP_BACK), side)
	if now < SWEEP_BACK:
		var u := 1.0 - pow(1.0 - (now + 1.0) / SWEEP_BACK, 1.7)
		limb.yaw = mid - span
		_pose(Tentacles.HANG, Tentacles.LOW, u, 1.0, 0.3, beat, lerp_angle(facing, mid - span, u * 0.6), 0.3)
		limb.yaw = mid
	elif now < over:
		var k := now - SWEEP_BACK
		limb.yaw = _sweep_yaw(mid, span, k)
		_pose(Tentacles.LOW, Tentacles.LOW, 0.62, 1.0, 0.55, beat, _sweep_yaw(mid, span, k - 2), 0.0)
		limb.yaw = mid
	elif now < over + SWEEP_UP:
		var u := (now - over + 1.0) / SWEEP_UP
		limb.yaw = mid + span * (1.0 + 0.16 * sin(u * PI))
		_pose(Tentacles.LOW, Tentacles.HANG, u, 1.0, 0.5, beat, mid + span * 0.8, 0.4)
		limb.yaw = mid
	else:
		limb.yaw = mid + span
		_rest_again(beat)


## Slow off the mark, all its way in the middle, and spent at the end.
func _sweep_yaw(mid: float, span: float, k: int) -> float:
	var u := clampf((k + 0.5) / SWEEP_OVER, 0.0, 1.0)
	return mid + span * (smoothstep(0.0, 1.0, smoothstep(0.0, 1.0, u)) * 2.0 - 1.0)


func _draw_wrap(first: int, now: int) -> void:
	if not is_instance_valid(house) or house.visual == null:
		end()
		return
	if now < GRIP:
		var u := (now + 1.0) / GRIP
		figures.follow(limb, _path, smoothstep(0.0, 1.0, u) * 0.75 + u * 0.25, Vector3.ZERO)
		_face_house()
	elif now < GRIP + CRUSH:
		for d in range(first, now + 1):
			if d == GRIP:
				owner.gripped(self)
		# It tightens in three jerks, and the house with it.
		var k := now - GRIP
		var tight := [0.0, 0.5, 0.35, 1.0, 0.8, 1.3, 1.1][mini(k, 6)] as float
		var path: Array[Vector3] = []
		var middle: Vector3 = house.visual.global_position
		for p in _path:
			path.append(Vector3(lerpf(p.x, middle.x, 0.045 * tight), p.y * (1.0 - 0.05 * tight), lerpf(p.z, middle.z, 0.045 * tight)))
		path[0] = _path[0]
		figures.follow(limb, path, 1.0, Vector3.ZERO)
		_face_house()
		if side > 0.0:
			house.visual.position = _rest + Vector3(0.14 * (k % 2 * 2 - 1), -0.12 * tight, 0)
			house.visual.rotation = _turn + Vector3(0, 0, 0.03 * tight * (k % 2 * 2 - 1))
	elif now < GRIP + CRUSH + PULL:
		for d in range(first, now + 1):
			if d == GRIP + CRUSH:
				owner.pulled(self)
				# A house that stands is wrung and let go: only the limb goes under.
				if side > 0.0 and not house.fallen:
					house.visual.position = _rest
					house.visual.rotation = _turn
		var k := now - GRIP - CRUSH
		var drop := [0.5, 1.1, 1.9, 2.9, 4.1, 5.5, 7.1, 8.9, 11.0][k] as float
		var path: Array[Vector3] = []
		for p in _path:
			path.append(p + Vector3.DOWN * drop)
		figures.follow(limb, path, 1.0, Vector3.ZERO)
		_face_house()
		if side > 0.0 and house.fallen:
			house.visual.position = _rest + Vector3.DOWN * drop
			house.visual.rotation = _turn + Vector3(0.015 * k, 0, 0.055 * k * (1.0 if house.index % 2 else -1.0))
	else:
		if side > 0.0:
			if house.fallen:
				house.visual.position = _rest + Vector3.DOWN * 30.0
				house.visual.hide()
			owner.swallowed(self)
		end()


func _face_house() -> void:
	var middle: Vector3 = house.visual.global_position
	for k in Tentacles.JOINTS:
		var p := limb.points[k]
		figures._put(limb, k, p, figures._girth(limb, k / float(Tentacles.JOINTS - 1)), Vector3(middle.x, p.y - 1.4, middle.z) - p)


func _rest_again(beat: float) -> void:
	_go(HANG)
	wait = maxf(wait, 0.1)
	drawing = 0
	_pose(Tentacles.HANG, Tentacles.HANG, 1.0, 1.0, 0.4, beat)


func end() -> void:
	if limb:
		figures.give(limb)
	limb = null
	state = GONE
