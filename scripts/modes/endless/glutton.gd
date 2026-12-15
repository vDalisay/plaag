extends RefCounted
## The Glutton: the Lead Rat eats the Colony and fights for himself. Pups past
## what the Colony can spare run into his mouth by themselves; whoever stands and
## holds Surge calls the rest. A mouthful is out of the Colony at once and pays
## when it reaches the jaws. Only Pounce needs the Movement input. Each move has
## drawings (king_poses.gd) with its blow on one of them. king.gd draws him.

const Poses := preload("res://scripts/modes/endless/king_poses.gd")
const King := preload("res://scripts/modes/endless/king.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Grabs := preload("res://scripts/modes/endless/grabs.gd")
const FRAME := 1.0 / 12.0
const MOVES := ["haunch", "bellow", "retch"]
## What he leaves the Colony: Pups when he snaps for himself, followers when called.
const SPARED_PUPS := 1
const SPARED := 6
const LAST := 4
const SNAP_GAP := 2.4
const CALL_GAP := 0.17
const CALL_AFTER := 0.22
const REACH := 13.0
const SCAN := 90
const SPITS := 5
const SHOVES := 26
const STUN := 20
const DOWN := 1.5

var arms: Node
var lead: CharacterBody3D
var colony: Colony
var king: Node3D                 # king.gd, where there is a page
# What the drawing reads.
var move := ""
var drawing := -1
var face := Vector3.ZERO
var snap := -1
var gape := 0
var calling := false
var strides := 0.0

var meals: Array[Dictionary] = []
var spits: Array[Dictionary] = []
var eaten := 0
var people := 0
var moves := 0
var _t := 0.0
var _rest := 1.2
var _next := 0
var _aim := Vector3.BACK
var _leap := 0.0
var _echo: Array[Dictionary] = []
var _feed_left := 1.0
var _stood := 0.0
var _scan_from := 0
var _last := Vector3.ZERO
var _foot := 0
var _stage := -2
var _beat := 0.0
var _room := 0.0
var _swallow_left := 3.0
var _prey: Person
var _prey_t := 0.0
var _fat_left := 0.0


var _lead_figure: Node3D


func _init(street: Node, foe: CharacterBody3D = null) -> void:
	arms = street
	lead = foe if foe else arms.lead
	colony = arms.effects.colony
	_last = lead.position
	_lead_figure = arms.scene.figure
	if arms.figures:
		king = King.new(self)
		lead._visual.add_child(king)
		king.tree_exiting.connect(king._spot.queue_free)
		if not foe and not arms.figures.pools.has("half"):
			arms.figures.pool("half", King.Meshes.half_eaten(arms.figures), SPITS, false)
	if not foe:
		lead.glutton = self


func leave() -> void:
	Grabs.free_person(_prey)
	lead.glutton = null
	lead.pace = 1.0
	lead.leap_left = 0.0
	lead.set_bulk(1.0)
	if _stage >= 0 and not arms.effects.amount("glass"):
		var bonus := 3.0 * (_stage + 1)
		lead.max_health = maxf(1.0, lead.max_health - bonus)
		lead.health = maxf(1.0, lead.health - bonus)
	if king:
		king.queue_free()
		arms.scene.figure = _lead_figure
		if _lead_figure:
			_lead_figure.show()


func awake() -> bool:
	return arms.forms.has("maw")


func tick(delta: float) -> void:
	if lead.is_dead or lead.is_hidden:
		spits.clear()
		meals.clear()
		_let_go()
		move = ""
		return
	var stage: int = arms.forms.maw.stage if awake() else -1
	if stage != _stage:
		if stage >= 0 and not arms.effects.amount("glass"):
			var more := 3.0 * (stage - maxi(-1, _stage))
			lead.health += more
			lead.max_health += more
		if stage >= 0 and _stage < 0:
			_begin("wake", lead._visual.global_basis.z)
		_stage = stage
		_grow()
	var went := _last.distance_to(lead.position)
	_last = lead.position
	if went < 4.0 and lead.leap_left <= 0.0:
		strides += went / stride()
	_fat_left -= delta
	_beat += delta
	while _beat >= FRAME:
		_beat -= FRAME
		if snap >= 0:
			snap = snap + 1 if snap < Poses.SNAP.size() else -1
	if arms.effects.amount("cannibal"):
		_call(delta)
	_meals(delta)
	if arms.effects.amount("cannibal_evolved"):
		_swallow(delta)
	_footfalls()
	_spits(delta)
	_echoes(delta)
	_make_room(delta)
	_moves(delta)


# ------------------------------------------------------------------- size
func _grow() -> void:
	var s: float = lead.swallowed
	lead.set_bulk(1.0 + 2.7 * s / (s + 26.0) + (0.6 + 0.3 * _stage if _stage >= 0 else 0.0))


## Weight, health and Bite for one mouthful.
func _fed(weight: float) -> void:
	lead.swallowed += weight
	var health: float = weight * 0.65 / (1.0 + lead.swallowed * 0.04)
	if not arms.effects.amount("glass"):
		lead.max_health += health
		lead.health = minf(lead.max_health, lead.health + health + 0.5 * arms.effects.amount("belly"))
	_grow()


func mouth() -> Vector3:
	return lead.position + _look() * 1.27 * lead.bulk


func _look() -> Vector3:
	return face if face != Vector3.ZERO else lead._visual.global_basis.z as Vector3


func stride() -> float:
	var f: float = smoothstep(1.05, 2.9, lead.bulk)
	return lerpf(1.45, 1.10, f) * lead.bulk * 0.88


func _footfalls() -> void:
	var foot := floori(strides * 2.0)
	if foot == _foot:
		return
	_foot = foot
	if lead.bulk < 1.7:
		return
	# Each step is a blow on whoever is under it.
	var flank := 1.0 if foot % 2 else -1.0
	var ahead := _look()
	var at: Vector3 = lead.position + ahead.cross(Vector3.UP) * 0.42 * lead.bulk * flank + ahead * 0.2 * lead.bulk
	# The awakened king buckles the paving. A second, wider contact follows
	# the first as the broken street heaves up around his planted foot.
	var reach: float = 0.50 * lead.bulk
	var share := 0.45
	if awake():
		reach = (3.0 + 1.95 * lead.bulk + 0.9 * _stage) * arms.reach()
		share = 1.45
	var struck: int = arms._sweep(at, reach, _power(share), "trample", 0, 6.0)
	if awake() and struck:
		var outer := reach * 1.24
		_echo.append({"left": FRAME, "at": at, "wide": outer, "power": _power(share), "kind": "trample", "force": 6.0})
		if _stage >= 2:
			_echo.append({"left": 2.0 * FRAME, "at": at, "wide": outer, "power": _power(share), "kind": "trample", "force": 4.0})
		if king and foot % 2 == 0:
			arms.InkEffects.play(arms.get_tree(), &"endless_wave", at, ahead, outer)

	if king:
		arms.InkEffects.play(arms.get_tree(), &"giant_land", at, ahead, lead.bulk * 0.55)
		if struck:
			arms.InkEffects.play(arms.get_tree(), &"gore", at, ahead, 0.8)
		GameFeel.shake_camera(arms.get_tree(), clampf(0.018 * (lead.bulk - 1.6), 0.0, 0.06) * UiKit.shake_scale())


func _power(share := 1.0) -> float:
	var force := 1.8 + 0.22 * _stage if awake() else 1.0
	return (30.0 + 15.0 * lead.bulk) * share * force * arms.scale_damage()


## The same Chain widens his blows as it does the other street weapons.
func _reach() -> float:
	return arms.reach() * (1.70 + 0.16 * _stage if awake() else 1.0)


# ------------------------------------------------------------------- eating
func _call(delta: float) -> void:
	var sim := colony.sim
	if not sim:
		return
	var stacks: float = arms.effects.amount("cannibal")
	_stood = _stood + delta if lead.wish == Vector3.ZERO and not lead.is_feeding else 0.0
	calling = lead.surging and _stood >= CALL_AFTER and move == "" and sim.rat_count() + meals.size() > LAST
	_feed_left -= delta
	var evolved: bool = arms.effects.amount("cannibal_evolved") > 0.0
	var mouths := (8 if evolved else 4) if calling else (3 if evolved else 1)
	if _feed_left > 0.0 or meals.size() >= mouths:
		return
	_feed_left = (CALL_GAP if calling else SNAP_GAP) / sqrt(stacks)
	var spare := sim.rat_count() - (LAST if calling else SPARED)
	var pups := colony.pup_count - (0 if calling else SPARED_PUPS)
	var adults := calling and stacks >= 2
	for k in mini(spare, mini(3 if evolved else 1, mouths - meals.size())):
		if pups <= 0 and not adults:
			break
		var id := _pick(sim, pups > 0, adults)
		if id < 0:
			break
		var pup := sim.rat_is_pup(id)
		var at := sim.rat_position(id)
		# Out of the Colony at once; what dies there, dies where nobody sees.
		sim.set_rat_position(id, Vector3(1e5, 0, 1e5))
		sim.kill_rat(id)
		pups -= int(pup)
		meals.append({"at": at, "pup": pup, "hop": -1.0, "from": at, "lost": 0.0, "side": 1.0 if randf() < 0.5 else -1.0})


## The nearest of a handful: Pups before Adults.
func _pick(sim: ColonySim, pups: bool, adults: bool) -> int:
	var ids := sim.rat_ids()
	var count := mini(SCAN, ids.size())
	var at := mouth()
	var reach: float = (REACH + lead.bulk) * (REACH + lead.bulk)
	var best := -1
	var best_score := INF
	for k in count:
		var id := ids[(_scan_from + k) % ids.size()]
		if sim.rat_state(id) > ColonySim.STATE_FEED:
			continue
		var pup := sim.rat_is_pup(id)
		if not (pups if pup else adults):
			continue
		var score := sim.rat_position(id).distance_squared_to(at)
		if score < reach and score + (0.0 if pup else reach) < best_score:
			best_score = score + (0.0 if pup else reach)
			best = id
	_scan_from = (_scan_from + count) % maxi(1, ids.size())
	return best


## They run round to the front of him, hop, and are gone.
func _meals(delta: float) -> void:
	gape = 0
	var jaws := mouth()
	var ahead := _look()
	var front: Vector3 = jaws + ahead * (0.9 + 0.30 * lead.bulk)
	for i in range(meals.size() - 1, -1, -1):
		var m := meals[i]
		m.lost += delta
		if float(m.hop) < 0.0:
			var at: Vector3 = m.at
			# Not through him: whoever comes from behind goes round.
			var off: Vector3 = at - lead.position
			var goal := front
			if off.dot(ahead) < 0.35 * lead.bulk:
				goal = lead.position + ahead.cross(Vector3.UP) * float(m.side) * (0.8 * lead.bulk + 0.5) + ahead * 0.5 * lead.bulk
			m.yaw = atan2(-(goal - at).x, -(goal - at).z)
			m.at = at.move_toward(goal, delta * (15.0 + 2.0 * lead.bulk + 6.0 * float(m.lost)))
			if (m.at as Vector3).distance_squared_to(front) < 0.35 or float(m.lost) > 1.6:
				m.hop = 0.0
				m.from = m.at
		else:
			m.hop += delta / 0.20
			var bite_at := king.mouth() as Vector3 if king else jaws
			m.at = (m.from as Vector3).lerp(bite_at, minf(1.0, m.hop))
			gape = maxi(gape, 2 if float(m.hop) > 0.4 else 1)
			if float(m.hop) >= 1.0:
				meals.remove_at(i)
				_eat(m, jaws, ahead)
				continue
		if king:
			var t := clampf(float(m.hop), 0.0, 1.0)
			var y: float = sin(t * PI) * 0.8
			var grown := 0.62 if m.pup else 0.95
			arms.figures.draw_body("rat", m.at + Vector3.UP * y, float(m.get("yaw", 0.0)), 0.0, grown, 0.5 * (1.0 - t) if t > 0.0 else 0.0)
	if meals.size() and gape == 0 and (meals[0].at as Vector3).distance_squared_to(jaws) < 9.0 + lead.bulk * lead.bulk:
		gape = 1


func _eat(m: Dictionary, jaws: Vector3, ahead: Vector3) -> void:
	eaten += 1
	snap = 0
	_fed(1.0 if m.pup else 2.0)
	if king:
		king.gulp(not m.pup)
		arms.InkEffects.play(arms.get_tree(), &"lead_bite", jaws, ahead, clampf(0.8 + 0.3 * lead.bulk, 1.0, 2.4))
	arms._sweep(jaws + ahead * 0.4, 1.0 + 0.6 * lead.bulk, _power(0.5), "cannibal")


## The Bottomless Gullet takes one of the Crowd whole, now and then.
func _swallow(delta: float) -> void:
	_swallow_left -= delta
	if _prey:
		_shake(delta)
		return
	if _swallow_left > 0.0 or lead.bulk < 1.6 or move not in ["", "pounce"]:
		return
	_swallow_left = 0.12
	var jaws := mouth()
	var best: Person
	var near: float = 1.75 + 0.85 * lead.bulk
	for p in arms.around(jaws, near):
		if _loose(p) and Grabs.can_lift(p) and p.position.distance_to(jaws) < near:
			near = p.position.distance_to(jaws)
			best = p
	if not best:
		return
	_swallow_left = maxf(1.2, 3.2 - 0.3 * maxi(0, _stage))
	Grabs.seize(best)
	best.held_pose = -1
	_prey = best
	_prey_t = 0.0
	snap = 0


func _shake(delta: float) -> void:
	if not is_instance_valid(_prey) or not _prey.held:
		_prey = null
		return
	_prey_t += delta
	var jaws := mouth()
	_prey.position = Vector3(jaws.x, 0.0, jaws.z)
	var k := floori(_prey_t * 12.0)
	gape = 1 if k < 6 else 2
	if king:
		# Crosswise in the teeth, then up on end and down.
		var ahead := _look()
		var at: Vector3 = king.mouth() + ahead * lead.bulk * 0.08
		var yaw := atan2(-ahead.x, -ahead.z)
		var twist := 0.35 if k in [2, 3, 5] else -0.35
		var hang := Basis(Vector3.UP, yaw + twist) * Basis(Vector3.BACK, twist)
		if k >= 6:
			hang = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.24) * Basis(Vector3.BACK, -1.34)
			at += Vector3.UP * (0.90 - 0.48 * (k - 6))
		else:
			# He grips the shirt at one shoulder. The boots and head clear the incisors.
			at += ahead.cross(Vector3.UP) * 0.38 + Vector3.UP * 0.27
		arms.figures.place("carried", Transform3D(hang.scaled(Vector3.ONE * 1.45), at))
	if k < 9:
		return
	var p := _prey
	_prey = null
	Grabs.drown(arms, p, "cannibal")
	people += 1
	snap = 0
	_fed(0.5)
	lead.health = minf(lead.max_health, lead.health + 0.35)
	if king:
		king.gulp(true)
		arms.InkEffects.play(arms.get_tree(), &"gore", jaws, _look(), 1.1)


func _let_go() -> void:
	if is_instance_valid(_prey) and _prey.held:
		Grabs.drown(arms, _prey, "cannibal")
	_prey = null


# ------------------------------------------------------------------- moves
func _begin(which: String, dir: Vector3) -> void:
	move = which
	drawing = -1
	_t = 0.0
	_aim = dir
	moves += 1


func _moves(delta: float) -> void:
	if move == "":
		face = Vector3.ZERO
		lead.pace = 1.0
		_rest -= delta
		# A stunned or gnawing Lead Rat starts nothing new (feedback_beta B4, B5).
		if _rest <= 0.0 and not calling and not _prey and lead.stun_left <= 0.0 and not lead.gnawing:
			_choose()
		return
	var row: Dictionary = Poses.MOVES[move]
	# A stun or a gnaw in the wind-up takes the move: no leap later, no blow from
	# where it stood (feedback_beta B4, B5). Once in the air it lands.
	if (lead.stun_left > 0.0 or lead.gnawing) and drawing < int(row.strike) and lead.leap_left <= 0.0:
		move = ""
		drawing = -1
		face = Vector3.ZERO
		lead.pace = 1.0
		_rest = maxf(_rest, (0.45 if awake() else 1.5) * arms.haste())
		return
	_t += delta
	var now := floori(_t * 12.0)
	if move in ["pounce", "retch"]:
		face = _aim
	lead.pace = 0.45 if move in ["pounce", "wake"] and now < int(row.strike) else (0.75 if move in ["bellow", "retch"] else 1.0)
	# A slow frame may lose a drawing. It never loses a blow.
	for d in range(drawing + 1, now + 1):
		if move == "pounce" and d == int(row.air[0]):
			var time := (int(row.strike) - d) * FRAME
			lead.leap_velocity = _aim * (_leap / time)
			lead.leap_left = time
		if d == int(row.strike):
			_strike()
	drawing = now
	if now >= (row.drawings as Array).size():
		move = ""
		drawing = -1
		_rest = maxf(_rest, (0.45 if awake() else 1.5) * arms.haste())


## A deliberate leap takes precedence over an automatic move. Keep the
## pointed distance within the old leap range, even on an empty street.
func pounce(aim: Vector3) -> bool:
	if lead.gorging() and not _leaps_break_gorge():
		return false
	var spot: Vector3 = lead.pointed_spot()
	var offset: Vector3 = (spot - lead.global_position).slide(Vector3.UP) if spot.is_finite() else Vector3.ZERO
	var reach: float = (7.5 if arms.effects.amount("pounce_evolved") else 5.0) + 0.4 * lead.bulk
	if offset.length_squared() < 0.01:
		var forward := aim if not aim.is_zero_approx() else lead._visual.global_basis.z as Vector3
		offset = forward.slide(Vector3.UP).normalized() * reach
	_leap = clampf(offset.length(), 2.0, reach)
	_begin("pounce", offset.normalized())
	return true


func _choose() -> void:
	_rest = 0.2
	for k in MOVES.size():
		var i := (_next + k) % MOVES.size()
		var which: String = MOVES[i]
		if not awake() and not arms.effects.amount(which):
			continue
		var span: float = {"haunch": 1.5 + 1.2 * lead.bulk, "bellow": 2.5 + 1.8 * lead.bulk, "retch": 9.0 + lead.bulk}[which]
		var target: Node3D = arms._nearest(lead.position, span * _reach())
		if not target:
			continue
		var dir: Vector3 = target.global_position - lead.position
		dir.y = 0.0
		var far := dir.length()
		dir = dir.normalized() if far > 0.05 else colony.heading
		_next = (i + 1) % MOVES.size()
		_rest = 0.0
		_begin(which, dir)
		return


static func _leaps_break_gorge() -> bool:
	var s := UiKit.settings()
	return s != null and bool(s.get("leaps_break_gorge"))


func _strike() -> void:
	var stacks: float = maxf(1.0, arms.effects.amount(move))
	var at: Vector3 = lead.position
	var tree: SceneTree = arms.get_tree()
	match move:
		"pounce":
			var far: bool = arms.effects.amount("pounce_evolved") > 0.0
			var wide: float = (1.6 + 1.15 * lead.bulk + (1.6 if far else 0.0)) * _reach()
			_blow(at, wide, _power(1.3 + 0.35 * stacks), "pounce", 12.0, 3)
			_stun(at, wide * 1.5, 1.0, 6.0)
			if awake() and arms.forms.maw.signature():
				_echo.append({"left": 0.12, "at": at + _aim * 1.35 * wide, "wide": wide * 0.72, "power": _power(0.95), "kind": "pounce", "print": true})
			if king:
				# Split the paving beyond the planted hands. Leave the body clear on the impact drawing.
				var landing: Vector3 = at + _aim * lead.bulk * 0.8
				arms.InkEffects.play(tree, &"endless_wave", landing, _aim, wide)
				arms.InkEffects.mark(tree, &"crack", landing, atan2(_aim.x, _aim.z), wide * 0.54, 2.4)
				arms.InkEffects.play(tree, &"giant_land", landing, _aim, lead.bulk * 0.75)
				GameFeel.shake_camera(tree, 0.12 + 0.05 * lead.bulk)
				if far:
					for k in 5:
						var a := TAU * k / 5.0 + 0.4
						arms.InkEffects.mark(tree, &"crack", at + Vector3(cos(a), 0, sin(a)) * wide * 0.9, a, wide * 0.34, 5.0)
				GameFeel.hitstop(tree, 0.05, 0.05, 1)
			if far:
				# The street goes on breaking outward.
				for k in 3:
					_echo.append({"left": 0.10 + 0.10 * k, "at": at, "wide": wide * (1.25 + 0.3 * k), "power": _power(0.7), "kind": "pounce", "print": k == 2})
		"haunch":
			var wide: float = (1.2 + 1.45 * lead.bulk) * _reach()
			_blow(at, wide, _power(0.95 + 0.25 * stacks), "haunch", 14.0, 2)
			_shove(at, wide * 1.15, 2.2)
			if king:
				arms.InkEffects.play(tree, &"swipe", at, -_look(), wide, 0.30)
				arms.InkEffects.play(tree, &"swipe", at, _look(), wide, 0.36)
				GameFeel.shake_camera(tree, 0.05 + 0.02 * lead.bulk)
		"bellow":
			var wide: float = (3.0 + 1.9 * lead.bulk) * _reach()
			_knock_down(at, wide * 1.25, wide, _power(0.55 + 0.25 * stacks), "bellow")
			if king:
				arms.InkEffects.play(tree, &"endless_wave", at + _look() * lead.bulk, _look(), wide)
				GameFeel.shake_camera(tree, 0.10 + 0.03 * lead.bulk)
				GameFeel.punch_camera(tree, _look(), 0.2)
		"retch":
			_spit(stacks)
		"wake":
			_knock_down(at, 18.0, 11.0, _power(2.0), "maw")
			if king:
				arms.thud_left = 0.0
				arms.thud(at, 8.0, 1, 0.4)
				arms.InkEffects.play(tree, &"endless_wave", at, Vector3.ZERO, 16.0)


## One blow, dealt over as many passes as the hit budget asks.
func _blow(at: Vector3, wide: float, power: float, kind: String, force: float, passes: int) -> void:
	arms._sweep(at, wide, power, kind, 0, force)
	for k in passes - 1:
		_echo.append({"left": 0.017 * (k + 1), "at": at, "wide": wide, "power": power, "kind": kind, "force": force})


func _echoes(delta: float) -> void:
	for i in range(_echo.size() - 1, -1, -1):
		var e := _echo[i]
		e.left -= delta
		if float(e.left) > 0.0:
			continue
		_echo.remove_at(i)
		if e.has("force"):
			# Whoever the first pass had no room for: those still standing.
			arms._sweep(e.at, e.wide, e.power, e.kind, 0, e.force)
			continue
		var struck: int = arms._sweep(e.at, e.wide, e.power, e.kind, 0, 10.0)
		if king and e.get("print", true):
			arms.InkEffects.play(arms.get_tree(), &"endless_wave", e.at, Vector3.ZERO, e.wide)
			if struck:
				GameFeel.shake_camera(arms.get_tree(), 0.10)


## The living give ground inside the walls, as many as the budget holds.
func _shove(at: Vector3, radius: float, distance: float) -> void:
	var moved := 0
	for p in arms.around(at, radius):
		if moved == SHOVES:
			break
		if not _loose(p) or p.position.distance_squared_to(at) >= radius * radius:
			continue
		var goal: Vector3 = p.position + at.direction_to(p.position) * distance
		var flat := colony.nav.resolve_xy(Vector2(goal.x, goal.z))
		p.position = Vector3(flat.x, p.position.y, flat.y)
		moved += 1


## A roar reaches the whole street in range, even past the weapon target
## budget. Whoever ranks below a Knight is bitten where they stand (within
## hurt), never thrown, and drops into the landed part of REEL. Knights, Elites,
## Journeymen and Exterminators are untouched (feedback_beta C6).
func _knock_down(at: Vector3, radius: float, hurt: float, power: float, kind: String) -> void:
	for p: Node3D in arms.get_tree().get_nodes_in_group("townsfolk"):
		var far: float = p.global_position.distance_squared_to(at)
		if far > radius * radius or p.is_in_group("exterminator"):
			continue
		if not (p is Townsperson or _loose(p) and p.band and p.band.kind != "elite"):
			continue
		if far <= hurt * hurt:
			arms._hit(p, power, kind, 0)
			if not is_instance_valid(p) or (p.get_node("Infection") as InfectionComponent).is_dead():
				continue
		if p is Townsperson:
			p.knock_down(DOWN)
		elif _loose(p) and p.band and p.band.kind != "elite" and p.state not in [Person.AWAY, Person.STEP]:
			p.state = Person.REEL
			p.velocity = Vector3.ZERO
			p.wait = DOWN
			p.cooldown = maxf(p.cooldown, DOWN)
			p.touch_left = maxf(p.touch_left, DOWN)
			p.flight = 0.35
			p.flown = arms.scene.crowd._clock - p.flight


## The landing and the fat still throw people.
func _stun(at: Vector3, radius: float, seconds: float, speed: float) -> void:
	var told := 0
	for p in arms.around(at, radius):
		if told == STUN:
			break
		if not _loose(p) or p.position.distance_squared_to(at) >= radius * radius or p.state in [Person.AWAY, Person.STEP, Person.REEL]:
			continue
		var away := at.direction_to(p.position)
		p.state = Person.REEL
		p.wait = seconds
		p.cooldown = maxf(p.cooldown, seconds + 0.4)
		p.velocity = Vector3(away.x, 0, away.z) * speed
		told += 1


func _loose(p: Variant) -> bool:
	return is_instance_valid(p) and p is Person and not p.held and p.perch.y <= 0.0 and p.is_in_group("townsfolk") and not p.infection.is_dead()


## Nobody stands where he is.
func _make_room(delta: float) -> void:
	_room -= delta
	if _room > 0.0 or lead.bulk < 1.5:
		return
	_room = 0.08
	var ahead := _look()
	var along: float = 0.62 * lead.bulk
	var across: float = 0.44 * lead.bulk
	var moved := 0
	for p in arms.around(lead.position, along + 1.0):
		if moved == SHOVES:
			break
		if not _loose(p) or p.state == Person.REEL:
			continue
		var off: Vector3 = p.position - lead.position
		off.y = 0.0
		var u := off.dot(ahead) / along
		var v := off.dot(ahead.cross(Vector3.UP)) / across
		var d := sqrt(u * u + v * v)
		if d >= 1.0:
			continue
		var out := off.normalized() if off.length_squared() > 0.01 else ahead.cross(Vector3.UP)
		var goal: Vector3 = p.position + out * minf(0.5, (1.0 - d) * across)
		var flat := colony.nav.resolve_xy(Vector2(goal.x, goal.z))
		p.position = Vector3(flat.x, p.position.y, flat.y)
		moved += 1


# ------------------------------------------------------------------- what comes back up
func _spit(stacks: float) -> void:
	var count := mini(SPITS, (3 if awake() else 1) + int(stacks) - 1 + (1 if float(lead.bulk) > 3.0 else 0))
	for k in count:
		if spits.size() >= SPITS:
			break
		var dir := _aim.rotated(Vector3.UP, [0.0, -0.42, 0.42, -0.8, 0.8][k])
		var end: Vector3 = lead.position + dir * (6.0 + 1.2 * lead.bulk) * _reach()
		var aim: Node3D = arms._nearest(end, 4.5)
		if aim:
			end = aim.global_position
		spits.append({"start": mouth(), "end": Vector3(end.x, 0.0, end.z), "t": -0.06 * k, "power": _power(1.1), "wide": (1.8 + 0.55 * lead.bulk) * _reach()})
	if king:
		arms.InkEffects.play(arms.get_tree(), &"gore", mouth() + _aim * lead.bulk * 0.6, _aim, 0.9 + 0.35 * lead.bulk)
		GameFeel.punch_camera(arms.get_tree(), -_aim, 0.2)


func _spits(delta: float) -> void:
	for i in range(spits.size() - 1, -1, -1):
		var s := spits[i]
		s.t += delta / 0.50
		if float(s.t) < 0.0:
			continue
		if float(s.t) >= 1.0:
			spits.remove_at(i)
			_blow(s.end, s.wide, s.power, "retch", 9.0, 2)
			if king:
				arms.InkEffects.play(arms.get_tree(), &"gore", s.end, _aim, 1.5 + 0.15 * lead.bulk)
				arms.InkEffects.mark(arms.get_tree(), &"blood", s.end, randf() * TAU, 0.5 * float(s.wide), 10.0)
			# Not all of them were done with.
			if randf() < 0.5:
				colony.spawn_pup(s.end)
		elif king:
			var at: Vector3 = (s.start as Vector3).lerp(s.end, s.t)
			var t := floorf(float(s.t) * 6.0) / 6.0
			arms.figures.place("half", Transform3D(Basis.from_euler(Vector3(t * 7.0 + i, t * 3.0, i)).scaled(Vector3.ONE * (1.0 + 0.28 * lead.bulk)), at + Vector3.UP * (0.5 * lead.bulk + sin(PI * t) * 3.0) * (1.0 - t * 0.6)))


# ------------------------------------------------------------------- blows on him
## Told by the Lead Rat before a blow counts. True when the fat takes it.
func padded() -> bool:
	if not arms.effects.amount("blubber") or _fat_left > 0.0:
		return false
	_fat_left = 9.0
	_stun(lead.position, 3.0 + 1.2 * lead.bulk, 1.2, 9.0)
	if king:
		arms.InkEffects.play(arms.get_tree(), &"endless_wave", lead.position, Vector3.ZERO, 2.0 + lead.bulk)
	wobble()
	return true


func wobble() -> void:
	if move == "":
		_begin("wobble", _aim)
		_rest = maxf(_rest, 0.3)


## Snap once when the Lead Rat's Swipe lands.
func bite() -> void:
	if snap < 0 and move == "":
		snap = 0 if lead.bulk > 1.4 else 2


## A body he Feeds on is a meal like any other.
func fed_on_body() -> void:
	if not arms.effects.amount("table"):
		return
	_fed(0.5 * arms.effects.amount("table"))
	snap = 0
	if king:
		king.gulp(false)
