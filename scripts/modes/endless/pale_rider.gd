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
var rest := 0.0
var state := WALK
var at := Vector3.INF
var heading := Vector3.BACK
var destination := Vector3.ZERO
var _turn := 0.0
var _bit := {}
var _trail: Array[Dictionary] = []
var _jaw_until := 0.0
var _mark := 0.0
var legendary: bool:
	get: return arms.forms.has("rider")


func _init(owner: Node) -> void:
	arms = owner
	jaw = Hellmouth.new(arms, true)


func snapshot() -> Dictionary:
	return {"rest": rest, "fed": jaw.fed}


func restore(data: Dictionary) -> void:
	rest = float(data.get("rest", 0.0))
	jaw.fed = int(data.get("fed", 0))


func leave() -> void:
	at = Vector3.INF
	state = WALK
	_bit.clear()
	_trail.clear()
	_jaw_until = 0.0


func gain() -> void:
	if not at.is_finite():
		heading = arms.scene._colony.heading
		at = _beside()


func _beside() -> Vector3:
	var h: Vector3 = arms.scene._colony.heading
	return arms.lead.position.slide(Vector3.UP) + Vector3(h.z, 0, -h.x) * 3.0 - h * 0.8


func tick(delta: float, surge: bool) -> void:
	rest = maxf(0.0, rest - delta)
	var lead: Vector3 = arms.lead.position.slide(Vector3.UP)
	if surge and (legendary or rest <= 0.0):
		at = lead
		destination = arms.lead.surge_center().slide(Vector3.UP)
		if at.distance_squared_to(destination) < 0.25:
			destination = at + arms.scene._colony.heading * 12.0
		state = OUT
		rest = 0.0 if legendary else REST
		_mark = 0.0
		_bit.clear()
	match state:
		WALK:
			var goal := _beside()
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
		var dead: int = step.dead
		if legendary:
			dead += _cut(step, true, true)
		var level := maxi(1, int(arms.effects.amount("hell_follows")))
		jaw.follow(step.to, dead, 4 - level)
		_jaw_until = arms.effects.clock + REAR


func _pass(before: Vector3, speed: float) -> void:
	var followed: bool = legendary or arms.effects.amount("hell_follows") > 0.0
	var step := {"from": before, "to": at, "width": HALF * (3 if arms.effects.amount("rider_sickle") else 1)}
	var dead := _cut(step, followed, false)
	if followed:
		step.dead = dead
		step.due = arms.effects.clock + HEELS / speed
		_trail.append(step)
	_mark -= at.distance_to(before)
	if arms.figures and _mark <= 0.0:
		_mark += 2.4
		arms.InkEffects.play(arms.get_tree(), &"swipe", at, heading, step.width, 0.14)


func _cut(step: Dictionary, followed: bool, swallow: bool) -> int:
	var dead := 0
	var mid: Vector3 = (step.from + step.to) * 0.5
	var power: float = (180.0 + 60.0 * (arms.effects.amount("rider") - 1.0)) * arms.effects.might
	for p in arms.around(mid, mid.distance_to(step.to) + step.width + 1.0):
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
		# A body claimed by the jaw cannot also be a meal for the Colony.
		if followed and p is StreetWalker:
			p.held = true
		infection.catch_plague(0.0, power)
		if followed and p is StreetWalker:
			p.held = false
		if followed and infection.is_dead() and (p is StreetWalker or p is Townsperson):
			dead += 1
			if p is Townsperson and p.is_in_group("corpses"):
				p._remains_gone()
	return dead


func show_form() -> void:
	var frame := floori(arms.clock * 12.0) % 4
	var pose := "rear" if state == TURN else ("walk%d" if state == WALK else "ride%d") % frame
	Figures.rider(arms.figures, pose, at, heading)
	if _jaw_until > arms.effects.clock and jaw.maws[0].at.distance_squared_to(at) > 2.5 * 2.5:
		jaw.show_jaw()
