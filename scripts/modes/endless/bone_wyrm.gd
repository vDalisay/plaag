extends RefCounted
## Held Adults belong to this Run, including before Manifest and during Wrath.
const Figures := preload("res://scripts/modes/endless/beast_figures.gd")
const Wyrm := preload("res://scripts/modes/endless/wyrm_meshes.gd")
const RADIUS := 6.0
const STAGE_SCALE := [0.22, 0.50, 0.75, 1.10]
const TURN_RATE := 5.0
const SPACING := 0.25
const SAMPLES := 80
var _trail: Array[Vector3] = []
var _travel := 0.0
var _tail := 0.0
var _turning := false
const JAW := 1.4
const LIFT := 4.0
const GATHER := 3
const GOUT := 9
const ROAR := 3
const ARC := PI / 3.0
const RUN_IN := 0.62

var arms: Node
var at := Vector3.INF
var heading := Vector3.BACK
var held := 0
var stage: int:
	get: return 3 if held >= 300 else 2 if held >= 120 else 1 if held >= 40 else 0
var flying: bool:
	get: return stage == 3 and arms.forms.has("wyrm")
var wait := 0.0
var breath := -1.0
var _moving := false
var _seek := 0.0
var _aim := Vector3.ZERO
var _asked := Vector3.ZERO
var _wide := false
var _frame := -1
var _hit := {}
var _running: Array[Vector3] = []
## Rats swallowed, as how far down the body each has gone (in bones).
var _gulps: Array[float] = []
const GULP := 14.0              # bones a second
const GULPS := 6                # lumps at once
var _ashes: Array[Dictionary] = []
## Seconds since the Egg began to hatch; below 0 it has not, or long since.
var hatching := -1.0
var _egg := Transform3D.IDENTITY
## It rocks, cracks, and bursts at OUT; its shell lies there until SHELL.
const OUT := 1.0
const SHELL := 4.5


func _init(owner: Node) -> void:
	arms = owner


func snapshot() -> Dictionary:
	return {"held": held, "wait": wait}


func restore(data: Dictionary) -> void:
	held = int(data.get("held", 0))
	wait = float(data.get("wait", 0.0))
	if at.is_finite():
		_seed()


## The Egg in the street where the Wyrm will be: it rocks, cracks with fire and
## bursts; the hatchling crawls out of it and the shell is left behind.
func hatch() -> void:
	if not at.is_finite():
		return
	hatching = 0.0
	# Lying across the way the Wyrm will crawl out.
	_egg = Transform3D(Basis(Vector3.UP, atan2(heading.x, heading.z) + PI * 0.5), at)
	wait = maxf(wait, 0.6)


func leave() -> void:
	hatching = -1.0
	at = Vector3.INF
	_trail.clear()
	_turning = false
	breath = -1.0
	_frame = -1
	_moving = false
	_seek = 0.0
	_asked = Vector3.ZERO
	_hit.clear()
	_running.clear()
	_gulps.clear()
	_ashes.clear()


func gain() -> void:
	if not at.is_finite():
		heading = arms.scene._colony.heading
		at = _beside()
		_seed()
		wait = period()
	else:
		wait = minf(wait, period())


func reach() -> float:
	return 5.0 + arms.effects.amount("wyrm")


func period() -> float:
	return 4.0 - 0.4 * (arms.effects.amount("wyrm") - 1.0)


func _beside() -> Vector3:
	var h: Vector3 = arms.scene._colony.heading
	return arms.lead.position.slide(Vector3.UP) + Vector3(-h.z, 0, h.x) * 3.2 - h * 0.8


func _seed() -> void:
	_trail.clear()
	_travel = 0.0
	_tail = 0.0
	for i in SAMPLES:
		_trail.append(at - heading * SPACING * i)


## +Z faces the skull. Distances are world metres behind its pivot.
func trail_at(distance: float) -> Transform3D:
	if _trail.is_empty():
		return Transform3D.IDENTITY
	var pos := at
	var forward := heading
	if distance > 0.0 and distance < _tail:
		pos = at.lerp(_trail[0], distance / _tail)
	elif distance > 0.0:
		var u := minf((distance - _tail) / SPACING, SAMPLES - 1.0)
		var i := mini(floori(u), SAMPLES - 2)
		pos = _trail[i].lerp(_trail[i + 1], u - i)
		forward = _trail[i + 1].direction_to(_trail[i])
	return Transform3D(Basis(Vector3.UP, atan2(forward.x, forward.z)), pos + Vector3.UP * (LIFT if flying else 0.0))


func _steer(goal: Vector3, delta: float) -> void:
	var turn := heading.signed_angle_to(goal, Vector3.UP)
	heading = heading.rotated(Vector3.UP, clampf(turn, -TURN_RATE * delta, TURN_RATE * delta)).normalized()


func _follow(delta: float) -> void:
	var goal := _beside()
	var gap := at.distance_to(goal)
	_moving = gap > 0.35
	if not _moving:
		return
	var curve := 0.09 if stage == 2 else 0.44
	var wave := sin(_travel * (0.62 if flying else 1.35)) * curve
	var target := at.direction_to(goal)
	_steer(target.rotated(Vector3.UP, wave), delta)
	var step := minf(11.0, gap * 4.0) * delta * maxf(0.0, heading.dot(target))
	_travel += step
	_tail += step
	at += heading * step
	while _tail >= SPACING:
		_tail -= SPACING
		_trail.pop_back()
		_trail.push_front(at - heading * _tail)


func sacrifice() -> bool:
	if not arms.effects.amount("wyrm") or not arms.scene.patrons.has("Bone Wyrm"):
		return false
	var taken: Vector3 = arms.scene._colony.sacrifice(at, RADIUS)
	if not taken.is_finite():
		return false
	_hold(taken)
	return true


func fell(pos: Vector3) -> void:
	if arms.effects.amount("wyrm_pyre") and not arms.effects.breeds.sacrificing and pos.distance_squared_to(at) <= RADIUS * RADIUS:
		_hold(pos)


func _hold(taken: Vector3) -> void:
	var before := stage
	held += 1
	if arms.figures:
		_running.append(taken)
	if stage != before:
		if arms.forms.has("wyrm"):
			arms.forms.wyrm.stage = stage
		arms.scene.get_node("HUD").toast("%d held · %s" % [held, ["", "Ribs", "Legs", "Wings"][stage]])


func tick(delta: float) -> void:
	if hatching >= 0.0:
		var was := hatching
		hatching += delta
		if was < OUT and hatching >= OUT and arms.figures:
			arms.InkEffects.play(arms.get_tree(), &"egg_burst", _egg.origin + Vector3.UP * Wyrm.EGG_LIFT, _egg.basis.x)
		if hatching >= SHELL:
			hatching = -1.0
		elif hatching < OUT:
			return
	if at.distance_to(_beside()) > 30.0:
		heading = arms.scene._colony.heading
		at = _beside()
		_seed()
		_turning = false
		breath = -1.0
		_asked = Vector3.ZERO
		_hit.clear()
		_running.clear()
	wait = maxf(0.0, wait - delta)
	_embers(delta)
	if arms.forms.has("wyrm") and arms.lead.surging:
		_asked = at.direction_to(arms.lead.surge_goal().slide(Vector3.UP))
	if breath < 0:
		_seek -= delta
		if wait <= 0.0 and (_seek <= 0.0 or not _asked.is_zero_approx()):
			_seek = 0.12
			_gather()
		if not _turning:
			_follow(delta)
		else:
			_moving = false
			var start := _aim.rotated(Vector3.UP, -ARC * 0.5 if _wide else 0.0)
			_steer(start, delta)
			if heading.is_equal_approx(start):
				_turning = false
				breath = 0.0
				_frame = 0
				wait = period()
	else:
		breath += delta
		var frame := floori(breath * 12.0)
		if frame < GATHER + GOUT:
			if not _asked.is_zero_approx():
				_aim = _asked
				_asked = Vector3.ZERO
			var turn := ARC * (clampf((breath * 12.0 - GATHER) / (GOUT - 1), 0.0, 1.0) - 0.5) if _wide else 0.0
			_steer(_aim.rotated(Vector3.UP, turn), delta)
		if frame >= GATHER + GOUT + ROAR:
			breath = -1.0
			_hit.clear()
		elif frame != _frame and frame >= GATHER and frame < GATHER + GOUT:
			_gout(frame - GATHER)
		_frame = frame
	# These rats have already left the sim. Run the existing gallop into the jaw.
	if not _running.is_empty():
		var jaw := at + heading * 0.5 + Vector3.UP * (LIFT if flying else 0.35)
		for i in range(_running.size() - 1, -1, -1):
			_running[i] = _running[i].move_toward(jaw, (RADIUS + 2.0) * delta / RUN_IN)
			if _running[i].is_equal_approx(jaw):
				_running[i] = _running[-1]
				_running.pop_back()
				if arms.figures and _gulps.size() < GULPS:
					_gulps.append(0.0)
	for i in range(_gulps.size() - 1, -1, -1):
		_gulps[i] += GULP * delta
		if _gulps[i] > Wyrm.BONES:
			_gulps.remove_at(i)


func _gather() -> void:
	if not _asked.is_zero_approx():
		_aim = _asked
		_asked = Vector3.ZERO
	else:
		var closest: float = reach() + JAW * STAGE_SCALE[stage]
		_aim = Vector3.ZERO
		for p in arms.around(at, closest):
			if not is_instance_valid(p) or not p.is_in_group("townsfolk") or p.is_in_group("prey") or p.get_node("Infection").is_dead():
				continue
			var offset: Vector3 = (p.global_position - at).slide(Vector3.UP)
			if offset.length_squared() <= closest * closest:
				closest = offset.length()
				_aim = offset.normalized() if closest > 0.01 else heading
		if _aim.is_zero_approx():
			_turning = false
			return
	_turning = true
	_wide = arms.effects.amount("wyrm_brimstone") > 0.0


func _gout(frame: int) -> void:
	var jaw: Vector3 = at + heading * JAW * STAGE_SCALE[stage]
	var cut := {"from": jaw, "to": jaw + heading * reach()}
	var width: float = arms.effects.SWORD_HALF * (2 if _wide else 1)
	var power: float = arms.effects.SWORD_FIRE * (1.0 + held * (0.005 + 0.01 * arms.effects.amount("wyrm_hoard")))
	arms.effects.burn_line(cut, power, width, _hit)
	if not arms.effects.amount("wyrm_embers"):
		return
	if frame == 0 or _ashes.is_empty():
		_ashes.append({"lines": [], "left": 3.0, "next": arms.effects.SWORD_FIRE_EVERY, "width": width, "power": power})
	var ash: Dictionary = _ashes.back()
	if not ash.lines.is_empty() and ash.lines.back().to.distance_squared_to(cut.to) < width * width:
		return
	ash.left = 3.0
	cut.left = 3.0
	ash.lines.append(cut)
	if arms.figures:
		arms.InkEffects.play(arms.get_tree(), &"embers", jaw.lerp(cut.to, 0.5), heading, reach(), width)


func _embers(delta: float) -> void:
	for i in range(_ashes.size() - 1, -1, -1):
		var ash := _ashes[i]
		ash.left -= delta
		for cut: Dictionary in ash.lines:
			cut.left -= delta
		ash.next -= delta
		if ash.left <= 0.0:
			_ashes.remove_at(i)
		elif ash.next <= 0.0:
			ash.next += arms.effects.SWORD_FIRE_EVERY
			var hit := {}
			for cut: Dictionary in ash.lines:
				if cut.left <= 0.0:
					continue
				arms.effects.burn_line(cut, ash.power * arms.effects.amount("wyrm_embers"), ash.width, hit)
				if arms.figures:
					arms.InkEffects.play(arms.get_tree(), &"flame", cut.from.lerp(cut.to, 0.65), heading)


func show_form() -> void:
	if hatching >= 0.0 and _show_egg():
		return
	# On legs a foot is set down every half stride of its own size.
	var step := floori(arms.clock * 12.0 if flying else _travel / (0.45 * STAGE_SCALE[stage])) % 4
	var pose := "fly%d" % step if flying else "crawl%d" % (step if _moving else 0)
	var pos := trail_at(0.0).origin
	if breath >= 0.0:
		var frame := _frame - GATHER
		pose = "gather" if frame < 0 else "roar" if frame >= GOUT else "gape"
		if frame >= 0 and frame < GOUT:
			Figures.gout(arms.figures, pos + heading * JAW * STAGE_SCALE[stage], heading, reach(), _wide, frame, GOUT)
	# Gorging: its jaws stand open on the rats coming in, and each it swallows
	# goes down it as a lump, the bones it passes drawn fat round it.
	var swell := {}
	if breath < 0.0:
		var mouth: Vector3 = pos + heading * JAW * STAGE_SCALE[stage]
		for rat in _running:
			if rat.distance_squared_to(mouth) < 2.2 * 2.2:
				pose = "gape"
				break
		for gulp in _gulps:
			if gulp < 0.6:
				pose = "gather"
	for gulp in _gulps:
		for i in range(maxi(1, floori(gulp) - 1), mini(Wyrm.BONES, floori(gulp) + 3)):
			swell[i] = maxf(float(swell.get(i, 1.0)), 1.0 + 0.55 * maxf(0.0, 1.0 - absf(i - gulp) / 1.6))
	# Its pieces follow the skull's path (wyrm_meshes.gd lay()).
	Figures.wyrm(arms.figures, stage, pose, flying, Wyrm.lay(trail_at, STAGE_SCALE[stage], _travel, stage, flying), heading, STAGE_SCALE[stage], swell)
	for rat in _running:
		var out := rat - pos - heading * 0.5
		arms.figures.draw_body("rat", rat, atan2(out.x, out.z), 0, 1.0)


## The Egg's drawings, 12 a second; true while it still hides the Wyrm.
func _show_egg() -> bool:
	var drawing := floori(hatching * 12.0)
	var turn := _egg.basis
	if hatching < OUT:
		# Rocking in its nest, harder once it has cracked.
		var cracked := hatching >= OUT * 0.55
		var rock := (0.08 if not cracked else 0.15) * float([0, 1, 0, -1][(drawing / (3 if not cracked else 1)) % 4])
		Figures.egg(arms.figures, Wyrm.EGG_CRACKED if cracked else Wyrm.EGG_WHOLE, Transform3D(turn * Basis(Vector3.RIGHT, rock), _egg.origin))
		return true
	# The blunt half stays where it lay, in its spilled fire; the other is thrown
	# off, turning in the air, and lands on its side. At the last both sink in
	# three drawings.
	var sink := 1.0
	if hatching > SHELL - 0.25:
		sink = 1.0 - (floorf((hatching - SHELL + 0.25) * 12.0) + 1.0) / 4.0
	var squash := Basis.from_scale(Vector3(1.0, maxf(0.05, sink), 1.0))
	Figures.egg(arms.figures, Wyrm.EGG_HALF, Transform3D(turn * squash, _egg.origin))
	var thrown := minf(1.0, floorf((hatching - OUT) * 12.0) / 5.0)
	var middle := Vector3(0.2, Wyrm.EGG_LIFT, 0.0)
	var spin := Transform3D(Basis(Vector3.UP, 2.4 * thrown) * Basis(Vector3.BACK, 0.6 * sin(PI * thrown)), middle) * Transform3D(Basis.IDENTITY, -middle)
	var to := Vector3(0.95, 0.6 * sin(thrown * PI), 0.35) * thrown
	Figures.egg(arms.figures, Wyrm.EGG_TOP, Transform3D(turn * squash, _egg.origin) * Transform3D(Basis.IDENTITY, to) * spin)
	return false
