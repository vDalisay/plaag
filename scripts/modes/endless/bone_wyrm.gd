extends RefCounted
## Held Adults belong to this Run, including before Manifest and during Wrath.
const Figures := preload("res://scripts/modes/endless/beast_figures.gd")
const RADIUS := 6.0
const SACRIFICE := 5.0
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
	get: return arms.forms.has("wyrm")
var sacrifice_left := 0.0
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
var _ashes: Array[Dictionary] = []


func _init(owner: Node) -> void:
	arms = owner


func snapshot() -> Dictionary:
	return {"held": held, "wait": wait, "sacrifice": sacrifice_left}


func restore(data: Dictionary) -> void:
	held = int(data.get("held", 0))
	wait = float(data.get("wait", 0.0))
	sacrifice_left = float(data.get("sacrifice", 0.0))


func leave() -> void:
	at = Vector3.INF
	breath = -1.0
	_frame = -1
	_moving = false
	_seek = 0.0
	_asked = Vector3.ZERO
	_hit.clear()
	_running.clear()
	_ashes.clear()


func gain() -> void:
	if not at.is_finite():
		heading = arms.scene._colony.heading
		at = _beside()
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


func sacrifice() -> bool:
	if sacrifice_left > 0.0 or not arms.effects.amount("wyrm"):
		return false
	var taken: PackedVector3Array = arms.scene._colony.sacrifice(at, RADIUS)
	if taken.is_empty():
		return false
	sacrifice_left = SACRIFICE
	_hold(taken)
	return true


func fell(pos: Vector3) -> void:
	if arms.effects.amount("wyrm_pyre") and not arms.effects.breeds.sacrificing and pos.distance_squared_to(at) <= RADIUS * RADIUS:
		_hold(PackedVector3Array([pos]))


func _hold(taken: PackedVector3Array) -> void:
	var before := stage
	held += taken.size()
	if arms.figures:
		for p in taken:
			_running.append(p)
	if stage != before:
		if flying:
			arms.forms.wyrm.stage = stage
		arms.scene.get_node("HUD").toast("%d held · %s" % [held, ["", "Ribs", "Legs", "Wings"][stage]])


func tick(delta: float) -> void:
	sacrifice_left = maxf(0.0, sacrifice_left - delta)
	wait = maxf(0.0, wait - delta)
	_embers(delta)
	# A tap between breaths still points the next gout.
	if flying and arms.lead.surging:
		_asked = arms.scene._colony.surge_heading()
	if breath < 0:
		var goal := _beside()
		var old := at
		at = goal if at.distance_to(goal) > 30.0 else at.move_toward(goal, delta * 11.0)
		_moving = old.distance_squared_to(at) > 0.00001
		if _moving:
			heading = old.direction_to(at)
		_seek -= delta
		if wait <= 0.0 and (_seek <= 0.0 or not _asked.is_zero_approx()):
			_seek = 0.12
			_gather()
	else:
		breath += delta
		var frame := floori(breath * 12.0)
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


func _gather() -> void:
	if not _asked.is_zero_approx():
		_aim = _asked
		_asked = Vector3.ZERO
	else:
		var closest := reach() + JAW
		_aim = Vector3.ZERO
		for p in arms.around(at, closest):
			if not is_instance_valid(p) or not p.is_in_group("townsfolk") or p.is_in_group("prey") or p.get_node("Infection").is_dead():
				continue
			var offset: Vector3 = (p.global_position - at).slide(Vector3.UP)
			if offset.length_squared() <= closest * closest:
				closest = offset.length()
				_aim = offset.normalized() if closest > 0.01 else heading
		if _aim.is_zero_approx():
			return
	heading = _aim
	breath = 0.0
	_frame = 0
	wait = period()
	_wide = arms.effects.amount("wyrm_brimstone") > 0.0


func _gout(frame: int) -> void:
	if not _asked.is_zero_approx():
		_aim = _asked
		_asked = Vector3.ZERO
	var turn := ARC * (float(frame) / (GOUT - 1) - 0.5) if _wide else 0.0
	heading = _aim.rotated(Vector3.UP, turn)
	var jaw := at + heading * JAW
	var cut := {"from": jaw, "to": jaw + heading * reach()}
	var width: float = arms.effects.SWORD_HALF * (2 if _wide else 1)
	var power: float = arms.effects.SWORD_FIRE * (1.0 + held * (0.005 + 0.01 * arms.effects.amount("wyrm_hoard")))
	arms.effects.burn_line(cut, power, width, _hit)
	if not arms.effects.amount("wyrm_embers"):
		return
	if frame == 0 or _ashes.is_empty():
		_ashes.append({"lines": [], "left": 3.0, "next": arms.effects.SWORD_FIRE_EVERY, "width": width, "power": power})
	var ash: Dictionary = _ashes.back()
	ash.left = 3.0
	if not ash.lines.is_empty() and ash.lines.back().to.distance_squared_to(cut.to) < width * width:
		return
	ash.lines.append(cut)
	if arms.figures:
		var n := ceili(reach() / (width * 1.5))
		for i in n:
			arms.InkEffects.mark(arms.get_tree(), &"scorch", jaw.lerp(cut.to, (i + 0.5) / n), 0.0, width, 3.0)


func _embers(delta: float) -> void:
	for i in range(_ashes.size() - 1, -1, -1):
		var ash := _ashes[i]
		ash.left -= delta
		ash.next -= delta
		if ash.left <= 0.0:
			_ashes.remove_at(i)
		elif ash.next <= 0.0:
			ash.next += arms.effects.SWORD_FIRE_EVERY
			var hit := {}
			for cut: Dictionary in ash.lines:
				arms.effects.burn_line(cut, ash.power * arms.effects.amount("wyrm_embers"), ash.width, hit)
				if arms.figures:
					arms.InkEffects.play(arms.get_tree(), &"flame", cut.from.lerp(cut.to, 0.65), heading)


func show_form() -> void:
	var step := floori(arms.clock * 12.0) % 4
	var pose := "fly%d" % step if flying else "crawl%d" % (step if _moving else 0)
	var pos := at + Vector3.UP * (LIFT if flying else 0.0)
	if breath >= 0.0:
		var frame := _frame - GATHER
		pose = "gather" if frame < 0 else "roar" if frame >= GOUT else "gape"
		if frame >= 0 and frame < GOUT:
			Figures.gout(arms.figures, pos + heading * JAW, heading, reach(), _wide, frame, GOUT)
	Figures.wyrm(arms.figures, Figures.Wyrm.WINGS if flying else stage, pose, pos, heading)
	for rat in _running:
		var out := rat - pos - heading * 0.5
		arms.figures.draw_body("rat", rat, atan2(out.x, out.z), 0, 1.0)
