extends RefCounted
## One move belongs to the Lead Rat for this Round. Its Practice and Mastery
## enter the ordinary dealer after selection. Both hands use the existing picker.
const MOVES := {
	"scurry": ["Scurry", "Dash through people, biting as you go.", 0.34, 5.0],
	"burrow": ["Burrow", "Tunnel for 1.2 s, untouchable. Burst up biting.", 1.2, 8.0],
	"rooftop": ["Rooftop Run", "Race over roofs for 3 s, beyond every blow.", 3.0, 12.0],
	"swing": ["Tail Swing", "Hook a nearby house and swing past it.", 0.70, 7.0],
	"swap": ["Swap", "Trade places with your farthest follower.", 0.0, 6.0],
	"leap": ["Pack Leap", "Leap forward with the front rank.", 0.58, 6.0],
}
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")
const PRINT := {"scurry": "move_scurry", "burrow": "move_burrow", "rooftop": "move_rooftop", "swing": "move_swing", "swap": "move_swap", "leap": "move_leap"}
const Art := preload("res://scripts/modes/endless/movement_art.gd")
const MASTERY := {
	"scurry": ["Raking Teeth", "Scurry Bites reach 0.6 m farther."],
	"burrow": ["Broken Street", "Burrow bursts 1.25 m wider."],
	"rooftop": ["Ridge Runner", "Cross roofs 2 m/s faster."],
	"swing": ["Long Tail", "Hook 4 m farther and fling 3 m farther."],
	"swap": ["Parting Bite", "Bite at both ends of Swap. Each stack widens the Bite."],
	"leap": ["Forward Rank", "Four more rats leap with you, 1.5 m farther."],
}
const ACTION := "endless_movement"
const POUNCE_WAIT := 3.0
const HOLD := 0.4
var pounce_left := 0.0
var pounce_max := 0.0
var _pressed_for := -1.0
var _feeding := false
var _next_feed := 0.0
var game: Node
var lead: CharacterBody3D
var sim: ColonySim
var held := ""
var offered := false
var cooldown := 0.0
var cooldown_max := 0.0
var left := 0.0
var direction := Vector3.ZERO
var start := Vector3.ZERO
var safe := Vector3.ZERO
var hook := Vector3.ZERO
var swing_angle := 0.0
var pack := {}
var _mastery := 0
var _bite_in := 0.0
var _could_bite := true
var _collider: CollisionShape3D
var _query := PhysicsShapeQueryParameters3D.new()
var art := Art.new()

func setup(scene: Node) -> void:
	game = scene
	scene.picker.visibility_changed.connect(cancel_press)
	lead = scene._rat
	sim = scene._colony.sim
	_collider = lead.get_node("CollisionShape3D")
	_query.shape = _collider.shape
	_query.collision_mask = lead.collision_mask
	_query.exclude = [lead.get_rid()]

func offer() -> void:
	var bag: Array = MOVES.keys().filter(func(id: String) -> bool: return Arsenal.open(id))
	var hand := []
	for i in mini(3, bag.size()):
		var id: String = bag.pop_at(game.draft_dice.randi_range(0, bag.size() - 1))
		var card := PerkDef.new()
		card.id = id
		card.set_meta("existing_emblem", PRINT[id])
		card.title = MOVES[id][0]
		card.text = MOVES[id][1]
		hand.append(card)
	game.picker.present(hand, {}, "Movement", 0, 0, {}, game.perks, 1,
		{"must": true, "title": "Choose a move  ·  " + UiKit.prompt(ACTION)})

## The First Night's hand (docs/adr/0013): always these moves, whatever the Nest has opened.
func offer_fixed(ids: Array) -> void:
	offered = true
	var hand := []
	for id: String in ids:
		var card := PerkDef.new()
		card.id = id
		card.set_meta("existing_emblem", PRINT[id])
		card.title = MOVES[id][0]
		card.text = MOVES[id][1]
		hand.append(card)
	game.rites.asking = "movement"
	game.picker.present(hand, {}, "Movement", 0, 0, {}, game.perks, 1,
		{"must": true, "title": "Choose a move  ·  " + UiKit.prompt(ACTION)})

func choose(id: String) -> void:
	if held != "" or not MOVES.has(id):
		return
	held = id
	var practice := PerkDef.new()
	practice.id = "practice_" + id
	practice.title = MOVES[id][0] + " Practice"
	practice.text = "Recover %s 15%% sooner per stack." % MOVES[id][0]
	practice.max_stacks = 3
	practice.set_meta("existing_emblem", PRINT[id])
	game.perks[practice.id] = practice
	var mastery := PerkDef.new()
	mastery.id = "mastery_" + id
	mastery.title = MASTERY[id][0]
	mastery.text = MASTERY[id][1]
	mastery.max_stacks = 2
	mastery.set_meta("existing_emblem", PRINT[id])
	game.perks[mastery.id] = mastery

func untouchable() -> bool:
	return left > 0.0 and held in ["burrow", "rooftop"]

func clear_at(at: Vector3) -> bool:
	if not game.chunks.has(game.coordinate_at(at)) or game._colony.nav.is_blocked_xy(at.x, at.z):
		return false
	_query.transform = _collider.global_transform
	_query.transform.origin += at - lead.position
	return lead.get_world_3d().direct_space_state.intersect_shape(_query, 1).is_empty()

func landing(at: Vector3, fallback: Vector3) -> Vector3:
	if clear_at(at):
		return at
	# Search the far lip first. The last walkable stride covers deep blocks.
	var outward := Vector3.RIGHT if direction.is_zero_approx() else direction
	for ring in range(1, 7):
		for k in 8:
			var p := at + outward.rotated(Vector3.UP, k * TAU / 8.0) * (0.65 * ring)
			if clear_at(p):
				return p
	return fallback

## Sacrifice stands in for Movement only while a sworn Wyrm is hatched (W3): an
## Egg laid again after its Wrath gives the Lead Rat its Movement back.
func sworn() -> bool:
	return game.patrons.has("Bone Wyrm") and game.sources.hatched


func has_pounce() -> bool:
	return game.effects.amount("pounce") > 0.0


func replaced() -> bool:
	return sworn() or has_pounce()


func paired() -> bool:
	return has_pounce() and sworn() and game.effects.amount("wyrm") > 0.0


func cancel_press() -> void:
	_pressed_for = -1.0
	_feeding = false


func _read_action(delta: float) -> void:
	if game.picker.visible or lead.gnawing or lead.stun_left > 0.0:
		cancel_press()
		return
	if not sworn() or not game.effects.amount("wyrm"):
		cancel_press()
		if Input.is_action_just_pressed(ACTION):
			activate(lead._input_direction())
		return
	if Input.is_action_just_pressed(ACTION):
		_pressed_for = 0.0
		_feeding = not paired()
		_next_feed = 0.0
	if _pressed_for < 0.0:
		return
	if not Input.is_action_pressed(ACTION):
		if not _feeding and paired() or _feeding and _pressed_for == 0.0 and Input.is_action_just_pressed(ACTION):
			activate(lead._input_direction())
		cancel_press()
		return
	_pressed_for += delta
	if not _feeding:
		if _pressed_for + 0.00001 < HOLD:
			return
		_feeding = true
		_pressed_for = 0.0
	_next_feed -= delta
	if _next_feed <= 0.0:
		if left > 0.0 or not game.effects.arms.wyrm.sacrifice():
			cancel_press()
			return
		_next_feed += 1.0 / minf(10.0, 2.0 + 2.0 * _pressed_for)


func step(delta: float) -> bool:
	if not offered and not replaced() and game.director.elapsed >= 90.0 and not game.director.has_ended():
		offered = true
		game.requests.append("Movement")
	cooldown = maxf(0.0, cooldown - delta)
	pounce_left = maxf(0.0, pounce_left - delta)
	if lead.is_dead or lead.is_hidden:
		_pressed_for = -1.0
		if left > 0.0:
			_finish()
		return false
	_read_action(delta)
	if left <= 0.0:
		return false
	var dt := minf(delta, left)
	lead._update_invulnerable(dt)
	var duration: float = MOVES[held][2]
	var u := clampf(1.0 - (left - dt) / duration, 0.0, 1.0)
	var next := lead.position
	match held:
		"scurry":
			lead.move_and_collide(direction * 26.0 * dt)
			next = lead.position
			_bite_in -= dt
			if _bite_in <= 0:
				_bite_in = 0.11
				_bite_near(next, 2.0 + 0.6 * _mastery, lead._bite.chunk)
		"burrow", "rooftop":
			var steer: Vector3 = lead._input_direction()
			if steer != Vector3.ZERO:
				direction = steer
			next += direction * (12.0 + 2.0 * _mastery if held == "rooftop" else 10.0) * dt
		"swing":
			next = hook + (start - hook).rotated(Vector3.UP, swing_angle * minf(u / 0.70, 1.0))
			var tangent := Vector3.UP.cross(next - hook).normalized() * signf(swing_angle)
			next += tangent * (maxf(0.0, u - 0.70) * (18.0 + 10.0 * _mastery))
			if not next.is_equal_approx(lead.position):
				direction = lead.position.direction_to(next)
		"leap":
			next = start + direction * (9.0 + 1.5 * _mastery) * u
	if game.chunks.has(game.coordinate_at(next)):
		lead.position = next
	if clear_at(lead.position):
		safe = lead.position
	lead.wish = direction
	lead._visual.rotation.y = atan2(direction.x, direction.z)
	lead.velocity = Vector3.ZERO
	var beat := floorf(u * duration * 12.0) / (duration * 12.0)
	var lift := 0.0
	if held == "rooftop":
		lift = 5.8 * minf(1.0, minf(beat, 1.0 - beat) * 10.0)
	elif held in ["leap", "swing"]:
		lift = sin(PI * beat) * 2.4
	if game.figure:
		game.figure.position.y = lift
		game.figure.visible = held != "burrow"
	if held == "leap":
		_move_pack(lead.position, false)
	left = maxf(0.0, left - dt)
	if left <= 0.00001:
		_finish()
	return true

func activate(aim: Vector3) -> bool:
	if left > 0.0 or lead.is_dead or lead.is_hidden:
		return false
	if has_pounce():
		if pounce_left > 0.00001 or not lead.glutton.pounce(aim):
			return false
		pounce_max = POUNCE_WAIT * _recovery()
		pounce_left = pounce_max
		return true
	if sworn():
		return game.effects.arms.wyrm.sacrifice()
	if held == "" or cooldown > 0.0:
		return false
	direction = aim.normalized() if aim.length_squared() > 0.01 else lead._visual.global_basis.z.slide(Vector3.UP).normalized()
	_mastery = int(game.stacks.get("mastery_" + held, 0))
	start = lead.position
	safe = landing(start, Vector3.INF)
	if not safe.is_finite():
		return false
	match held:
		"swing":
			var lots: Array = game.effects.arms.calamities.houses(start, 18.0 + 4.0 * _mastery)
			var score := -INF
			for lot: Array in lots:
				var p: Vector3 = lot[0].root.global_position.slide(Vector3.UP)
				var offset := p - start
				if offset.length_squared() < 1:
					continue
				var weight := direction.dot(offset.normalized()) - offset.length() / 20.0
				if weight > score:
					score = weight
					hook = p
			if score == -INF:
				return false
			var radial := start - hook
			swing_angle = minf(1.8, 10.0 / radial.length())
			if Vector3.UP.cross(radial).dot(direction) < 0:
				swing_angle *= -1
		"swap":
			var farthest := -1
			var gap := 0.0
			for id in sim.rat_ids():
				var p := sim.rat_position(id)
				var d := p.distance_squared_to(start)
				if d > gap:
					farthest = id
					gap = d
			if farthest == -1:
				return false
			var destination := landing(sim.rat_position(farthest), Vector3.INF)
			if not destination.is_finite():
				return false
			lead.position = destination
			sim.set_rat_position(farthest, safe)
			if _mastery > 0:
				_bite_near(start, 1.5 + _mastery, lead._bite.chunk)
				_bite_near(destination, 1.5 + _mastery, lead._bite.chunk)
		"leap":
			var rank := []
			for id in sim.rat_ids():
				var off := sim.rat_position(id) - start
				if off.length_squared() <= 144.0:
					rank.append([off.dot(direction), id, off])
			rank.sort_custom(func(a, b): return a[0] > b[0])
			for i in mini(8 + 4 * _mastery, rank.size()):
				pack[rank[i][1]] = rank[i][2]
	left = MOVES[held][2]
	if untouchable():
		_could_bite = lead._bite.enabled
		lead._bite.enabled = false
	var base: float = MOVES[held][3]
	if held == "burrow":
		base -= Arsenal.Nest.boost("unlock_burrow")
	cooldown = base * _recovery()
	cooldown_max = cooldown
	_bite_in = 0
	lead._knock_left = 0
	lead.velocity = Vector3.ZERO
	lead.is_feeding = false
	lead.surging = false
	return true


func _recovery() -> float:
	return (1.0 - 0.15 * int(game.stacks.get("practice_" + held, 0))) * game.effects.cool


func _bite_near(at: Vector3, reach: float, power: float) -> void:
	for target in game.effects.arms.around(at, reach):
		if not is_instance_valid(target) or not target.is_in_group("townsfolk"):
			continue
		if at.distance_squared_to(target.global_position) > reach * reach:
			continue
		var infection := target.get_node_or_null("Infection") as InfectionComponent
		if infection and not infection.is_dead():
			infection.bite(power, lead._bite.rate_bonus)


func _move_pack(at: Vector3, landed: bool) -> void:
	for id: int in pack:
		if sim.has_rat(id):
			var p: Vector3 = at + pack[id]
			sim.set_rat_position(id, landing(p, at) if landed else p)

func _finish() -> void:
	if held in ["burrow", "rooftop"] and not lead.is_dead:
		lead._bite.enabled = _could_bite
	left = 0.0
	lead.position = landing(lead.position, safe)
	if game.figure:
		game.figure.position.y = 0.0
		game.figure.visible = true
	if held == "burrow" and not lead.is_dead:
		_bite_near(lead.position, 4.0 + 1.25 * _mastery, lead._bite.chunk * 2.0)
		Vfx.play(lead.get_tree(), &"endless_crater", lead.position, Vector3.ZERO, 4.0 + 1.25 * _mastery)
	if held == "leap":
		_move_pack(lead.position, true)
		pack.clear()

## Twelve drawings a second (movement_art.gd).
func show_travel(figures: Node3D) -> void:
	art.draw(self, figures)


func sacrifice_state() -> Dictionary:
	return {
		"held": "sacrifice", "stamp": "move_sacrifice", "action": ACTION,
		"title": "Hold · Sacrifice" if paired() else "Sacrifice" if game.effects.amount("wyrm") else "Asleep",
		"cooldown": 0.0, "cooldown_max": 0.0,
		"active": false,
	}


func slot_state() -> Dictionary:
	if has_pounce():
		return {
			"held": "pounce", "stamp": "move_pounce", "action": ACTION,
			"title": "Tap · Pounce" if paired() else "Pounce",
			"cooldown": pounce_left, "cooldown_max": pounce_max,
			"active": lead.glutton.move == "pounce",
		}
	if sworn():
		return sacrifice_state()
	return {
		"held": held,
		"stamp": String(PRINT.get(held, "")),
		"title": String(MOVES[held][0]) if MOVES.has(held) else "",
		"cooldown": cooldown,
		"cooldown_max": cooldown_max,
		"active": left > 0.0,
		"action": ACTION,
	}


func draw_mark(hud: Control, at: Vector2) -> void:
	if held == "":
		return
	if cooldown > 0:
		Woodcut.number(hud, str(ceili(cooldown)), at, 0.54)
	else:
		Woodcut.draw(hud, PRINT[held], at - Vector2(0, 6), 0.8)
