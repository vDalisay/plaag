extends RefCounted
## Only the choice of the next turn belongs here. The Church still runs its
## encounter, the people, danger marks, blows, openings and fall.
const MOVES := {
	"inquisitor": ["raise", "strike", "cast", "haul", "pull", "stagger", "great", "brand", "sentence", "stakes"],
	"bell": ["ring", "toll", "great", "run", "knell"],
	"reliquary": ["bearers", "blaze", "great", "hand", "setdown", "sunburst"],
	"cherub": ["wheel", "plough", "roar", "rise", "stoop", "dart", "sweep", "ways", "name"],
	"forsworn": ["drag", "cut", "round", "plant", "split", "gaze", "hooks", "reach"],
	"archangel": ["seals", "sweep", "fan", "cross", "rain", "wheel", "eyes", "judge", "eyeline",
		"field", "fan2", "star", "sweep2", "wheel_eyes", "tempest", "close", "cleave", "lull"],
}
## In enum order, for the contact sheet.
const STREET := {
	"inquisitor": ["stalk", "raise", "cast", "haul", "open", "pray", "reel", "great", "brand", "sentence"],
	"bell": ["roll", "winding", "hanging", "climbing", "great", "run", "knell"],
	"reliquary": ["walk", "opening", "blazing", "shut", "great", "hand", "setdown"],
}

var ground: Node
var kind: String
var boss: Node3D
var wait := 0.0
var previous := ""
var called: Array = []


func spawn(playground: Node, entry: String, at: Vector3, first: bool) -> void:
	ground = playground
	kind = entry
	var game: Node = ground.game
	var key := "cherub_end" if entry == "cherub" else entry
	# Leave room inside the seal for the Lead Rat and the Forsworn's home offset.
	game.squares.waiting = at if STREET.has(kind) else game._rat.position.lerp(at, 0.5)
	game.church.spawn(key)
	boss = game.church.active[key]
	if first and not ground._moves.is_empty():
		# A face or seal lost to the swarm would skip its remaining patterns.
		if kind == "cherub":
			for face in boss.faces.values():
				face.infection.ward_left = INF
		if kind == "forsworn":
			for task in boss._tasks():
				task.infection.ward_left = INF


## The people the guest called in itself, who belong to the square: the pilgrims of the
## Archangel's lull (its bands, kept here past its fall).
func own_people() -> int:
	var n := 0
	for p: Node in ground.game.crowd.people:
		if p.band in called:
			n += 1
	return n


func _phase() -> String:
	if boss.over:
		return "death"
	if kind == "archangel":
		return boss.film_key()[0]
	if not STREET.has(kind):
		return boss.act if boss.act != "" else boss._pose()
	if kind == "inquisitor":
		if boss.state == boss.REEL and previous == "raise":
			return "strike"
		if boss.state == boss.HAUL and boss.hooked >= 0.2:
			return "pull"
	return STREET[kind][boss.state]


func step(delta: float) -> void:
	if not is_instance_valid(boss):
		return
	if kind == "archangel":
		for band: RefCounted in boss.lull_bands:
			if band not in called:
				called.append(band)
	if not ground._moves.is_empty() and not boss.over:
		wait -= delta
		_turn()
		if ground._moves.is_empty():
			if kind == "cherub":
				for face in boss.faces.values():
					face.infection.ward_left = 0.0
			if kind == "forsworn":
				for task in boss._tasks():
					task.infection.ward_left = 0.0
	previous = _phase()
	if kind == "inquisitor":
		# The cross reaches highest during the great strike.
		ground.see(boss.position, previous, 8.5, 30.0)
	elif STREET.has(kind):
		ground.see(boss.position, previous, 3.5, 21.0)
	elif kind == "cherub":
		# Follow the raised wings above the furrow. Leave room for the Lead
		# Rat below them when it backs away during the last walk.
		ground.see(boss.position, previous, 7.0 + boss.lift * 0.6, maxf(35.0, boss.to_lead().length() + 20.0))
	elif kind == "archangel":
		# The far wing reaches past the side of the picture on a wide cast.
		ground.see(boss.position, previous, 4.5, maxf(38.0, boss.to_lead().length() + 18.0))
	else:
		# Keep the Forsworn's horn below the bar and his sword in the fall.
		ground.see(boss.position, previous, 4.5, maxf(35.0, boss.to_lead().length() + 14.0))


func _turn() -> void:
	var move: String = ground._moves[0]
	# Some requests name a later moment of a blow already in progress.
	var phase := _phase()
	if phase != previous and phase == move and move in ["strike", "haul", "pull", "stoop", "dart", "ways", "round", "name"]:
		ground.took_move()
		return
	if kind == "inquisitor" and boss.state == boss.HAUL and move == "stagger" and boss.hooked >= 0.5:
		boss.snap()
		ground.took_move()
		return
	if not _free() or wait > 0.0:
		return
	if move.begins_with("walk") or move == "bearers":
		wait = 2.0 if move == "bearers" else ground.walk_time()
		if kind in STREET or kind == "archangel":
			boss.left = wait
		else:
			boss.ward = 2 if kind == "cherub" else 1
			boss._pattern_t = wait
	elif move == "bite":
		var target: InfectionComponent = boss.poles[0].infection if kind == "reliquary" else boss.raid.meter
		target.bite(3.0, 0.0)
		wait = 0.6
	elif move == "death":
		if kind == "bell":
			boss.raid.phase = 2 # the last ringer
		boss.raid.meter._set_value(100.0)
	elif move == "great":
		boss._begin_great()
		if not boss.great.active():
			return
	elif kind == "archangel" and move == "lull":
		# Its Ward: it rises out of reach while the pilgrims run, comes down, and the
		# next phase begins (archangel.gd `_lull`, ward.gd `lift`).
		boss.raid.playground_ward()
	elif kind == "archangel":
		for i in boss.PLANS.size():
			if move in boss.PLANS[i]:
				boss.phase = i
				break
		boss.plan.push_front(move)
		boss._next()
	elif kind == "cherub":
		if not _cherub(move):
			return
	elif kind == "forsworn":
		_forsworn(move)
	elif kind == "bell":
		if move == "run":
			if boss.to_lead().length() < 7.0 and ground._probe and not ground._circle:
				ground.make_room(0.2)
				return
			boss._run()
		elif move == "knell":
			boss._knell()
		else:
			boss._wind()
	elif kind == "reliquary":
		if boss.carried() < 2:
			return
		if move == "sunburst":
			boss._sunburst()
		elif move == "hand":
			boss._hand()
		elif move == "setdown":
			boss._set_down()
		elif boss.to_lead().length() < boss.attack_reach():
			boss._open(boss.attack_point() - boss.position)
		else:
			return
	elif move == "stakes":
		boss._stakes()
	elif move == "brand":
		boss._brand()
	elif move == "sentence":
		# A second forced reading can catch the tail of the first burn.
		# Leave room for all three prints under the five-cross limit.
		if boss.crosses.size() > 2:
			return
		boss._sentence()
	elif move in ["raise", "strike"]:
		boss._raise()
		if move == "strike":
			return
	else:
		if boss.to_lead().length() < 7.5 and ground._probe and not ground._circle:
			ground.make_room(0.2)
			return
		if boss.to_lead().length() > boss.SNAP - 1.0:
			return
		boss._aim_chain()
		if move != "cast":
			return
	ground.took_move()


## Keep the normal approach, drift or return home, but reserve the next
## choice until the queued turn can start. Never cut a recovery short.
func _free() -> bool:
	if kind in STREET:
		if boss.state != 0:
			return false
		boss.great.cool = maxf(boss.great.cool, 0.5)
	elif kind == "archangel":
		if boss.state != boss.IDLE:
			return false
	else:
		if boss.state != boss.FIGHT or boss.act != "":
			return false
		boss._pattern_t = maxf(boss._pattern_t, 0.5)
		return true
	boss.left = maxf(boss.left, 0.5)
	return true


func _cherub(move: String) -> bool:
	match move:
		"wheel":
			boss._wheel()
		"plough":
			boss.ward = 1
			boss._furrow_n = boss.FURROWS
			boss._plough()
			return boss.act == "fly"
		"roar":
			boss.ward = 2
			boss._roar()
		"rise", "stoop":
			boss.ward = 2
			boss.stoops = 1
			boss._rise()
			return move == "rise"
		"dart":
			boss.ward = 2
			boss._dart()
		"ways":
			boss.ward = 3
			boss._ways()
		"sweep":
			boss.ward = 3
			boss._man()
		"name":
			boss.ward = 3
			boss._name()
	return true


func _forsworn(move: String) -> void:
	boss.ward = 1 if move in ["drag", "cut", "round", "plant"] else 3
	match move:
		"drag":
			boss._drags_left = 1
			boss._start_drag(boss.DRAG_WARN)
		"cut": boss._cut(1)
		"round": boss._round()
		"plant": boss._plant(false)
		"split": boss._split()
		"gaze": boss._gaze(false)
		"hooks": boss._hooks()
		"reach": boss._reach(3)
