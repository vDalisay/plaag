extends RefCounted
## The two Exterminator bodies that do not come through the roster.
const Gods := preload("res://scripts/modes/endless/abominations.gd")
const Gate := preload("res://scenes/modes/endless/first_night/gatewarden.tscn")
const BLOWS := ["chop", "delayed", "sweep", "thrust", "lantern", "dash", "roar", "leap", "spent"]
## A named drawing belongs to a phase of the same warned attack.
const PHASES := {
	"wyrm": {"warn": "gather", "rush": "gape", "rest": "roar"},
	"rider": {"warn": "rear", "rush": "ride"},
	"rat_wheel": {"rush": "spin"},
	"drowned": {"warn": "slam"},
}

var ground: Node
var boss: Node3D
var gate := false
var previous := ""


static func knows(entry: String) -> bool:
	return entry == "gatewarden" or (entry.begins_with("wrath:") and entry.trim_prefix("wrath:") in Gods.forms())


static func moves(entry: String) -> Array:
	if entry == "gatewarden":
		return BLOWS
	var form := entry.trim_prefix("wrath:")
	match form:
		"maw": return ["pounce"]
		"great_bubo": return ["burst"]
	var out := ["warn"] if form == "drowned" else ["warn", "rush"]
	out.append_array(PHASES.get(form, {}).values())
	return out


func spawn(playground: Node, entry: String, at: Vector3, first: bool) -> void:
	ground = playground
	var game: Node = ground.game
	gate = entry == "gatewarden"
	if gate:
		boss = Gate.instantiate()
		# There is no Watch in the square. A leap uses his solo pounce.
		boss._down_at = INF
		boss._called_once = true
		if first and not ground._moves.is_empty():
			boss.playground_turn = _gate_turn
	else:
		boss = game.Wrath.instantiate()
		boss.kind = entry.trim_prefix("wrath:")
		boss.title = Gods.FORMS[boss.kind][0]
		if boss.kind == "rat_king" and game.effects.arms.figures:
			# Normally prepared over many frames after taking his first Perk.
			# The film needs the same pools complete on the first frame.
			var giants: Node = game.effects.arms.giants
			giants.prepare()
			if giants._work >= 0:
				WorkerThreadPool.wait_for_group_task_completion(giants._work)
				giants._work = -1
				for i in giants._uncut.size():
					giants.prepare()
		game.wrath_boss = boss
		boss.beaten.connect(boss.queue_free, CONNECT_ONE_SHOT)
		if first and not ground._moves.is_empty():
			boss.playground_turn = _wrath_turn
	boss.position = at
	game.add_child(boss)
	if not gate:
		# Stop show_form on the same death signal as the Round, without paying a Trophy.
		boss.infection.died.connect(func() -> void: game.wrath_boss = null, CONNECT_ONE_SHOT)


func step(_delta: float) -> void:
	if not is_instance_valid(boss):
		return
	if not ground._moves.is_empty() and not boss.is_beaten:
		if previous != boss.action:
			if not gate:
				_wrath_phase()
			elif boss.action == ground._moves[0] and boss.action in ["dash", "leap"]:
				ground.took_move()
				if ground._moves.is_empty():
					boss.playground_turn = Callable()
	previous = boss.action
	# The Gatewarden's halberd crosses the bar as the Lead Rat backs away.
	var large: bool = gate or boss.kind in ["great_crow", "rat_king", "wyrm"]
	ground.see(boss.position, boss.action, 3.0 if large else 2.0, 24.0 if large else 17.0)


## Use the hunt's normal free turn and retry at walking pace until advance
## has a clear mark. Even a request for just the rush must warn first.
func _wrath_turn(hunter: Node3D) -> void:
	var move: String = ground._moves[0]
	if move.begins_with("walk"):
		hunter.playground_move("walk=%s" % ground.walk_time())
	elif move == "bite":
		hunter.playground_move(move)
		hunter.infection.bite(3.0, 0.0)
	elif move == "death":
		hunter.playground_move(move)
	else:
		hunter.enter("walk", 0.18)
		hunter.advance(ground.game._rat)
		return
	ground.took_move()
	if ground._moves.is_empty():
		hunter.playground_turn = Callable()


func _wrath_phase() -> void:
	var names := []
	if boss.action in ["pounce", "burst", "warn", "rush"]:
		names.append(boss.action)
	var poses: Dictionary = PHASES.get(boss.kind, {})
	if poses.has(boss.action):
		names.append(poses[boss.action])
	while not ground._moves.is_empty() and ground._moves[0] in names:
		names.erase(ground._moves[0])
		ground.took_move()
	if ground._moves.is_empty():
		boss.playground_turn = Callable()


func _gate_turn(lead: Node3D) -> void:
	var move: String = ground._moves[0]
	if move.begins_with("walk"):
		boss.enter("walk", ground.walk_time())
	elif move == "bite":
		boss.enter("walk", 0.6, true)
		boss.infection.bite(3.0, 0.0)
	elif move == "death":
		boss.infection._set_value(100.0)
	elif move == "leap":
		boss._pounce()
		return
	elif move == "roar":
		boss.phase = 1
		boss._on_infection_changed(boss.SECOND)
	elif move == "spent":
		boss._spent()
	else:
		if boss.flat_dist(boss.position, lead.position) > boss.NEAR:
			return
		boss._swing(lead, "lantern" if move == "dash" else move)
		if move == "dash":
			return
	ground.took_move()
	if ground._moves.is_empty():
		boss.playground_turn = Callable()
