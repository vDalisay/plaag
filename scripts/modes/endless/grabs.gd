extends RefCounted
## The small limbs. One bursts up beside somebody, winds round them, hauls them
## into the air, beats the street with them left and right, and takes them down
## the hole. Nobody who is of the Crowd comes back; whoever else it finds it
## flogs where they stand.

const Tentacles := preload("res://scripts/modes/endless/tentacles.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")
## Towards whoever looks, as ink_tentacle.gdshaderinc lifts a small limb.
const OVER := Vector3(0.0, 1.50, 0.80)
const FRAME := 1.0 / 12.0
const MOST := 18
const CLEAR := 2.4
const BURST := 4                # drawings
const WIND := 3
## Where they are swung, drawing by drawing: across and up, in metres for a limb
## of size one. The two that touch the ground are the blows.
const SWING := [[0.0, 2.6], [-0.4, 4.1], [0.9, 4.4], [2.3, 2.7], [2.7, 0.35], [2.7, 0.35], [2.0, 2.0], [-0.5, 4.5], [-2.3, 2.9], [-2.8, 0.35], [-2.8, 0.35], [-1.6, 2.1], [0.0, 3.6], [0.0, 4.0]]
const BLOWS := [4, 9]
const DOWN := [[0.0, 2.4], [0.0, 1.0], [0.0, -0.4], [0.0, -1.6], [0.0, -2.8]]
const SHUT := 4
## The same for a flogging: which pose it goes from, to, and how far.
const WHIP_UP := 5
const WHIP_HIT := 8
const WHIP_END := 17

var arms: Node
var deep: Node                      # deep_figures.gd, or null
var taken := 0
var most := MOST
var _grabs: Array[Dictionary] = []


func _init(owner: Node) -> void:
	arms = owner


func count() -> int:
	return _grabs.size()


## Goes for somebody. `kind` is the cause of what it kills; `wet` limbs come out
## of water and break no paving.
func reach_for(who: Node3D, root: Vector3, power: float, girth: float, kind: String, wet: bool) -> bool:
	if _grabs.size() >= most or not is_instance_valid(who):
		return false
	# Never over the Lead Rat, whose own teeth are there.
	if arms.lead.position.distance_to(who.global_position) < CLEAR:
		return false
	var limb: Tentacles.Limb = null
	if deep:
		limb = deep.limbs.take()
		if limb == null:
			return false
		limb.root = Vector3(root.x, 0.0, root.z)
		limb.girth = girth
		limb.lifted = true
		# Clear of the heads of whoever stands round it.
		limb.length = maxf(7.4 + girth * 4.0, root.distance_to(who.global_position) + 5.0)
	var reach_limit: float = 6.0 if not wet and not arms.forms.has("drowned") and arms.effects.amount("deep") == 3 else arms.well.reach()
	var g := {"limit": reach_limit, "limb": limb, "who": null, "root": Vector3(root.x, 0.0, root.z), "at": who.global_position, "t": 0.0, "drawing": -1, "power": power,
		"size": 0.95 + girth * 0.9, "girth": girth, "kind": kind, "wet": wet, "side": 1.0 if randf() < 0.5 else -1.0, "held": false}
	if who is Person and can_lift(who):
		seize(who)
		g.who = who
		g.held = true
	_grabs.append(g)
	return true


static func can_lift(p: Person) -> bool:
	return not p.held and p.band.kind != "elite" and not p.is_in_group("exterminator")


## Out of everyone's reach but the holder's.
static func seize(p: Person) -> void:
	p.held = true
	p.held_pose = Figures.IDLE
	p.held_xf = Transform3D(Basis(Vector3.UP, p.yaw).scaled(Vector3.ONE * p.size), p.position)
	p.velocity = Vector3.ZERO
	# Nor on their way anywhere, or through a door.
	p.state = Person.MILL
	p.task = Person.NOTHING
	p.door = null
	p.remove_from_group("townsfolk")
	p.is_townsfolk = false
	p.set_meta("gain", p.infection.gain_multiplier)
	p.infection.gain_multiplier = 0.0


## Gone, and nothing is left lying in the street.
static func drown(arms_node: Node, p: Person, kind: String) -> void:
	if not p.held or p.state == Person.AWAY:
		return
	p.infection.gain_multiplier = 1.0
	p.position.y = 0.0
	arms_node.cause = kind
	p.infection.bite(1000.0, 0.0)
	arms_node.cause = ""


static func free_person(p: Person) -> void:
	if is_instance_valid(p) and p.held and p.state != Person.AWAY:
		p.held = false
		p.position.y = 0.0
		p.infection.gain_multiplier = float(p.get_meta("gain", 1.0))
		p.add_to_group("townsfolk")
		p.is_townsfolk = true


func release() -> void:
	for g in _grabs:
		free_person(g.who)
		if g.limb:
			deep.limbs.give(g.limb)
	_grabs.clear()
	most = MOST


func tick(delta: float) -> void:
	for i in range(_grabs.size() - 1, -1, -1):
		var g := _grabs[i]
		g.t += delta
		var now := int(float(g.t) / FRAME)
		if now == int(g.drawing):
			continue
		var first := int(g.drawing) + 1
		g.drawing = now
		var over := _hold(g, first, now) if g.held else _flog(g, first, now)
		if over:
			if g.limb:
				deep.limbs.give(g.limb)
			_grabs.remove_at(i)
	if deep:
		for g in _grabs:
			_mouth(g)


## The hole it comes out of, open a drawing before it and shut one after.
func _mouth(g: Dictionary) -> void:
	var now := int(g.drawing)
	var last: int = (BURST + WIND + SWING.size() + DOWN.size() + SHUT) if g.held else WHIP_END
	var open := clampf((now + 1.0) / 2.0, 0.0, 1.0) * clampf((last - now) / 3.0, 0.0, 1.0)
	var wide: float = (0.75 + float(g.girth) * 1.15) * open
	if open <= 0.02:
		return
	if g.wet:
		deep.ring(g.root, wide * 0.8, float(g.t), int(g.t * 3.0) + 1)
	else:
		deep.place("hole", Transform3D(Basis(Vector3.UP, g.root.x * 3.0).scaled(Vector3(wide, 0.6 + 0.4 * open, wide)), g.root))


func _hold(g: Dictionary, first: int, now: int) -> bool:
	var p: Person = g.who
	var s: float = g.size
	var root: Vector3 = g.root
	var swing_from := BURST + WIND
	var down_from := swing_from + SWING.size()
	var gone := down_from + DOWN.size()
	for d in range(first, now + 1):
		if d == 0:
			if deep:
				_jolt(root, 1.6 * s, 0, 0.05)
				if g.wet:
					deep.splash(root, 0.9 * s, 1.6 * s)
		elif d - swing_from in BLOWS:
			var side := signf(SWING[d - swing_from][0]) * float(g.side)
			var hit := root + Vector3(side * 2.7 * s, 0, 0)
			var struck: int = arms._sweep(hit, (1.5 + 0.5 * s) * arms.reach(), float(g.power), g.kind, 0, 7.0, g.limit)
			if deep:
				_jolt(hit, 1.5 + 0.5 * s, struck, 0.07)
				arms.InkEffects.play(arms.get_tree(), &"gore", hit, Vector3(side, 0, 0), 1.0)
		elif d == down_from + 2:
			arms._sweep(root, 1.6 * s * arms.reach(), float(g.power) * 0.6, g.kind, 0, 4.0, g.limit)
			if deep:
				if g.wet:
					deep.splash(root, 1.0 * s, 1.5 * s)
				arms.InkEffects.play(arms.get_tree(), &"rat_splat", root, Vector3.ZERO, 1.2)
		elif d == down_from + 3:
			taken += 1
			drown(arms, p, g.kind)
	if now >= gone + SHUT:
		return true
	if deep == null:
		return false
	var limb: Tentacles.Limb = g.limb
	var at: Vector3 = g.at
	if now < BURST:
		limb.yaw = atan2(at.x - root.x, at.z - root.z)
		var out: float = [0.16, 0.45, 0.8, 1.0][now]
		deep.limbs.stand(limb, Tentacles.RISE, Tentacles.CURL, now / 5.0, out, 0.3, INF, 0.6, float(g.t))
		_carry(p, at, 0.0, Figures.IDLE, 0)
		return false
	if now < swing_from:
		var u := (now - BURST + 1.0) / WIND
		deep.limbs.coil(limb, at + Vector3.UP * 0.9, lerpf(1.1, 0.42 + limb.girth * 0.35, u), 1.0 + 0.7 * u, u)
		_carry(p, at + Vector3.UP * 0.1 * u, 0.12 * (now % 2 * 2 - 1), Figures.RUN, now)
		return false
	if now < gone:
		var pose: Array = SWING[now - swing_from] if now < down_from else DOWN[now - down_from]
		var lead_in := clampf((now - swing_from) / 3.0, 0.0, 1.0)
		var place := root + Vector3(float(pose[0]) * float(g.side) * s, maxf(0.15, float(pose[1]) * s) if now < down_from else float(pose[1]), 0.0)
		place = place.lerp(Vector3(at.x, place.y, at.z), 1.0 - lead_in)
		var tilt := clampf(-float(pose[0]) * float(g.side) * 0.42, -1.3, 1.3)
		limb.bulge = -1.0
		deep.limbs.coil(limb, place + Vector3.UP * 0.85, 0.42 + limb.girth * 0.35, 1.7, 1.0)
		_carry(p, place, tilt, Figures.RUN, now)
		return false
	var k := now - gone
	limb.yaw += 0.2
	limb.bulge = -1.0
	p.held_pose = -1
	deep.limbs.stand(limb, Tentacles.CURL, Tentacles.RISE, k / 3.0, [0.5, 0.34, 0.18, 0.06][k], 0.2, INF, 0.4, float(g.t))
	return false


## What it breaks. Nothing is printed over the limb itself.
func _jolt(at: Vector3, radius: float, struck: int, shake: float) -> void:
	if arms.thud_left > 0.0:
		return
	arms.thud_left = arms.THUD_GAP
	arms.InkEffects.mark(arms.get_tree(), &"crack", at, randf() * TAU, radius * 0.5, 2.6)
	if struck:
		GameFeel.shake_camera(arms.get_tree(), minf(0.45, shake + struck * 0.012))


## The one in the coil: kicking, tilted the way they are thrown.
func _carry(p: Person, at: Vector3, tilt: float, pose: int, now: int) -> void:
	if not p.held:
		return
	p.position = Vector3(at.x, 0.0, at.z)
	p.held_pose = pose + (now % 6 if pose == Figures.RUN else 0)
	var turn := Basis(Vector3.RIGHT, -0.35) * Basis(Vector3.BACK, tilt) * Basis(Vector3.UP, p.yaw)
	p.held_xf = Transform3D(turn.scaled(Vector3.ONE * p.size), at + OVER)


func _flog(g: Dictionary, first: int, now: int) -> bool:
	var root: Vector3 = g.root
	var away: Vector3 = (g.at as Vector3) - root
	away.y = 0.0
	for d in range(first, now + 1):
		if d == 0 and deep:
			_jolt(root, 1.4 * float(g.size), 0, 0.05)
		elif d == WHIP_HIT:
			var hit: Vector3 = g.at
			var struck: int = arms._sweep(hit, (1.5 + 0.5 * float(g.size)) * arms.reach(), float(g.power) * 2.0, g.kind, 0, 6.0, g.limit)
			if deep:
				_jolt(hit, 1.7, struck, 0.07)
	if now >= WHIP_END:
		return true
	if deep == null:
		return false
	var limb: Tentacles.Limb = g.limb
	limb.yaw = atan2(away.x, away.z) if away.length_squared() > 0.04 else 0.4
	var beat := float(g.t)
	if now < WHIP_UP:
		deep.limbs.stand(limb, Tentacles.RISE, Tentacles.REAR, now / 4.0, [0.2, 0.5, 0.85, 1.0, 1.0][now], 0.3, INF, 0.5, beat)
	elif now < WHIP_HIT:
		deep.limbs.stand(limb, Tentacles.REAR, Tentacles.OVER, [0.0, 0.5, 1.0][now - WHIP_UP], 1.0, 0.6, INF, 0.2, beat)
	elif now < WHIP_HIT + 5:
		deep.limbs.stand(limb, Tentacles.FLAT, Tentacles.BOUNCE, [0.0, 0.8, 0.3, 0.0, 0.0][now - WHIP_HIT], 1.0, 0.2, INF, 0.0, beat)
	else:
		deep.limbs.stand(limb, Tentacles.FLAT, Tentacles.RISE, (now - WHIP_HIT - 4) / 4.0, [0.8, 0.55, 0.3, 0.1][now - WHIP_HIT - 5], 0.5, INF, 0.2, beat)
	return false
