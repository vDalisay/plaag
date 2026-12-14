extends RefCounted
## Cut only the piece of street just crossed. The Hellmouth retraces those
## same pieces a few paces behind, even at the turn and on a fresh Surge.
const Figures := preload("res://scripts/modes/endless/beast_figures.gd")
const Hellmouth := preload("res://scripts/modes/endless/hellmouth.gd")
const SPEED := 18.0
const REST := 3.0
const REAR := 1.0 / 3.0
const HALF := 1.2
const HEELS := 4.5
enum { WALK, OUT, TURN, BACK }

var arms: Node
var jaw: Hellmouth
const GUARD := 6.0
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
var load_fraction := 1.0
var _angle := 0.0
var _strike := 0.0
var _seek := 0.0
var _await_release := false
var strikes := 0
var rides := 0
var state := WALK
var at := Vector3.INF
var heading := Vector3.BACK
var destination := Vector3.ZERO
var _turn := 0.0
var _bit := {}
var _trail: Array[Dictionary] = []
var _claiming := {}
var _jaw_until := 0.0
var _mark := 0.0
var legendary: bool:
	get: return arms.forms.has("rider")


func _init(owner: Node) -> void:
	arms = owner
	jaw = Hellmouth.new(arms, true)


func snapshot() -> Dictionary:
	var pending: int = jaw.fed
	for step in _trail:
		pending += int(step.dead)
	return {"load": load_fraction, "fed": pending}


func restore(data: Dictionary) -> void:
	load_fraction = float(data.get("load", 1.0))
	_await_release = Input.is_action_pressed("surge") or arms.lead._pad_surges()
	jaw.fed = int(data.get("fed", 0))


func leave() -> void:
	at = Vector3.INF
	state = WALK
	_strike = 0.0
	_bit.clear()
	_trail.clear()
	_jaw_until = 0.0


func gain() -> void:
	if not at.is_finite():
		heading = arms.scene._colony.heading
		at = _beside()


func _beside() -> Vector3:
	return arms.lead.position.slide(Vector3.UP) + Vector3.RIGHT.rotated(Vector3.UP, _angle) * 3.0


func tick(delta: float, surge: bool) -> void:
	load_fraction = minf(1.0, load_fraction + delta * (2.0 if legendary else 1.0) / REST)
	if is_equal_approx(load_fraction, 1.0):
		load_fraction = 1.0
	_strike = maxf(0.0, _strike - delta)
	var lead: Vector3 = arms.lead.position.slide(Vector3.UP)
	# A stun or a gnaw breaks the Surge off; the input still held after it is
	# not a new press (R2), so the next ride waits for a release.
	if arms.lead.stun_left > 0.0 or arms.lead.gnawing:
		_await_release = true
	if _await_release and not Input.is_action_pressed("surge") and not arms.lead._pad_surges():
		_await_release = false
	if surge and not _await_release and state == WALK and load_fraction >= 1.0:
		at = lead
		destination = arms.lead.surge_goal().slide(Vector3.UP)
		if at.distance_squared_to(destination) < 0.25:
			destination = at + arms.scene._colony.heading * 12.0
		state = OUT
		load_fraction = 0.0
		rides += 1
		_mark = 0.0
		_bit.clear()
	match state:
		WALK:
			_angle = fmod(_angle + delta * 1.4, TAU)
			_seek -= delta
			if load_fraction >= 1.0 and _seek <= 0.0 and not arms.lead._pad_surges():
				_seek = 0.08
				_guard(lead)
			var goal := at if _strike > 0 else _beside()
			if at.distance_squared_to(goal) > 0.001:
				heading = at.direction_to(goal)
				at = goal if at.distance_to(goal) > 30.0 else at.move_toward(goal, delta * 10.0)
		TURN:
			_turn -= delta
			if _turn <= 0.0:
				state = BACK
				_bit.clear()
		OUT, BACK:
			var target := destination if state == OUT else lead
			var speed := SPEED * (2 if legendary else 1)
			var before := at
			at = at.move_toward(target, speed * delta)
			if not at.is_equal_approx(before):
				heading = before.direction_to(at)
				_pass(before, speed)
			if at.is_equal_approx(target):
				if state == OUT:
					_turn = REAR
					state = TURN
				else:
					state = WALK
					_bit.clear()
	while not _trail.is_empty() and _trail[0].due <= arms.effects.clock:
		var step: Dictionary = _trail.pop_front()
		if legendary and not step.has("guard"):
			_cut(step, true, true)
		var level := maxi(1, int(arms.effects.amount("hell_follows")))
		jaw.follow(step.to, step.dead, 4 - level)
		_jaw_until = arms.effects.clock + REAR


func _guard(lead: Vector3) -> void:
	var target: Node3D
	var best := INF
	for p in arms.around(lead, GUARD):
		if not is_instance_valid(p) or not p.is_in_group("townsfolk") or p.is_in_group("prey"):
			continue
		if p is StreetWalker and p.held or p.get_node("Infection").is_dead():
			continue
		var d: float = lead.distance_squared_to(p.global_position.slide(Vector3.UP))
		# R1: the enemy closest to the Lead Rat, whatever it is doing.
		if d > GUARD * GUARD:
			continue
		if d < best:
			target = p
			best = d
	if not target:
		return
	var spot := target.global_position.slide(Vector3.UP)
	heading = lead.direction_to(spot)
	if heading.is_zero_approx():
		heading = Vector3.BACK
	at = spot - heading * HALF
	_strike = REAR
	load_fraction = 0.0
	strikes += 1
	_bit.clear()
	_pass(at - heading * 0.1, SPEED, target)
	_bit.clear()
	if arms.figures:
		arms.InkEffects.play(arms.get_tree(), &"swipe", spot, heading, HALF, 0.2)


func _pass(before: Vector3, speed: float, guard: Node3D = null) -> void:
	var followed: bool = legendary or arms.effects.amount("hell_follows") > 0.0
	var step := {"from": before, "to": at, "width": HALF * (3 if arms.effects.amount("rider_sickle") else 1)}
	if guard:
		step.to = guard.global_position
		step.guard = guard
	step.dead = 0
	_cut(step, followed, false)
	if followed:
		step.due = arms.effects.clock + HEELS / speed
		_trail.append(step)
	if guard:
		return
	_mark -= at.distance_to(before)
	if arms.figures and _mark <= 0.0:
		_mark += 2.4
		arms.InkEffects.play(arms.get_tree(), &"swipe", at, heading, step.width, 0.14)


## Called exactly once at lethal Infection, before the Crowd releases the body.
func claim(victim: Node) -> void:
	if not (victim is StreetWalker or victim is Townsperson):
		return
	if victim is StreetWalker:
		victim.held = true
	else:
		# A Townsperson keeps its Infection private: reach it by the node, as _cut does.
		(victim.get_node("Infection") as InfectionComponent).died.connect(victim._remains_gone, CONNECT_ONE_SHOT)
	if not _claiming.is_empty():
		_claiming.dead += 1
	elif arms.effects.amount("rider"):
		# A capped meter can finish after the cut has passed.
		jaw.follow(victim.global_position, 1, 4 - maxi(1, int(arms.effects.amount("hell_follows"))))


func _cut(step: Dictionary, followed: bool, swallow: bool) -> void:
	_claiming = step
	var mid: Vector3 = (step.from + step.to) * 0.5
	var power: float = (180.0 + 60.0 * (arms.effects.amount("rider") - 1.0)) * arms.effects.might
	var targets: Array = [step.guard] if step.has("guard") else arms.around(mid, mid.distance_to(step.to) + step.width + 1.0)
	for p in targets:
		if not is_instance_valid(p) or not p.is_in_group("townsfolk") or (not swallow and _bit.has(p)):
			continue
		if not arms.effects.on_sword_cut(step, p.global_position, 1.0, step.width):
			continue
		var infection := p.get_node("Infection") as InfectionComponent
		if infection.is_dead() or (p is StreetWalker and p.held):
			continue
		if swallow:
			# The whole line of ordinary people, including survivors. Bosses
			# and protected elites still answer to their own Infection rules.
			if not (p is StreetWalker or p is Townsperson) or infection.gain_cap > 0.0:
				continue
			power = 101.0 / maxf(0.001, infection.gain_multiplier)
		else:
			_bit[p] = true
		infection.catch_plague(0.0, power, &"hellmouth" if followed else &"rider")
	_claiming = {}


func show_form() -> void:
	var frame := floori(arms.clock * 12.0) % 4
	var pose := "rear" if state == TURN or _strike > 0.0 else ("walk%d" if state == WALK else "ride%d") % frame
	Figures.rider(arms.figures, pose, at, heading, load_fraction)
	if _jaw_until > arms.effects.clock and jaw.maws[0].at.distance_squared_to(at) > 2.5 * 2.5:
		jaw.show_jaw()
