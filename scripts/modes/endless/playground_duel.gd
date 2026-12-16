extends RefCounted
## The two Exterminator bodies that do not come through the roster.
const Gods := preload("res://scripts/modes/endless/abominations.gd")
const Wrath := preload("res://scripts/modes/endless/bosses/wrath.gd")
const Gate := preload("res://scenes/modes/endless/first_night/gatewarden.tscn")
const Riders := preload("res://scripts/modes/endless/rider_meshes.gd")
const Wyrms := preload("res://scripts/modes/endless/wyrm_meshes.gd")
const Crows := preload("res://scripts/modes/endless/great_crow_meshes.gd")
const BLOWS := ["chop", "delayed", "sweep", "thrust", "hook", "knock", "lantern", "dash", "roar", "leap", "spent"]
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
	var out := ["warn"] if form == "drowned" else ["warn", "rush"]
	match form:
		"maw": out = ["pounce"]
		"great_bubo": out = ["burst"]
	out.append_array(PHASES.get(form, {}).values())
	out.append_array(Wrath.NEW_MOVES[form])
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
		if "--playground-cuts" in OS.get_cmdline_user_args() or "--playground-cuts" in OS.get_cmdline_args():
			_gate_cuts()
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
		# Drawn through its fall as in the Round, without paying a Trophy.
		boss.falls = true
		boss.beaten.connect(func() -> void: game.wrath_boss = null, CONNECT_ONE_SHOT)
		boss.beaten.connect(boss.queue_free, CONNECT_ONE_SHOT)
		if first and not ground._moves.is_empty():
			boss.playground_turn = _wrath_turn
		if "--playground-cuts" in OS.get_cmdline_user_args() or "--playground-cuts" in OS.get_cmdline_args():
			_wrath_cuts(boss.kind)
	boss.position = at
	game.add_child(boss)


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
		hunter.begin_turn(ground.game._rat, move)
		return
	ground.took_move()
	if ground._moves.is_empty():
		hunter.playground_turn = Callable()


func _wrath_phase() -> void:
	var names := []
	if boss.action in ["pounce", "burst", "warn", "rush"] or boss.action in Wrath.NEW_MOVES[boss.kind]:
		names.append(boss.action)
	var poses: Dictionary = PHASES.get(boss.kind, {})
	if poses.has(boss.action) and not boss.special:
		names.append(poses[boss.action])
	while not ground._moves.is_empty() and ground._moves[0] in names:
		names.erase(ground._moves[0])
		ground.took_move()
	if ground._moves.is_empty():
		boss.playground_turn = Callable()


## His drawings against their budget (docs/work/gods/anim/gatewarden.md): every one,
## and every quarter of an aimed one, cut, prepared and made into its mesh on this
## thread, the best of three. Opt-in (--playground-cuts); the film does not need it.
func _gate_cuts() -> void:
	const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
	var art: GDScript = Foundry.KINDS["gatewarden"]
	var keys := []
	for pose: String in art.POSES:
		keys.append(pose)
		if bool(art.AIMED.get(pose, false)):
			for q: int in [1, 2, 3]:
				keys.append("%s@%d" % [pose, q])
	var worst := [0.0, ""]
	var most := [0, ""]
	for key: String in keys:
		var best := INF
		var tris := 0
		for go in 3:
			var from := Time.get_ticks_usec()
			var k: RefCounted = art.cut(key.get_slice("@", 0), int(key.get_slice("@", 1)) if "@" in key else 0)
			k.prepare()
			var mesh: ArrayMesh = k.commit(Foundry.ink("gatewarden"))
			best = minf(best, (Time.get_ticks_usec() - from) / 1000.0)
			tris = 0
			for s in mesh.get_surface_count():
				tris += mesh.surface_get_array_len(s) / 3
		print("PLAYGROUND cut gatewarden key=%s ms=%.2f tris=%d" % [key, best, tris])
		if best > worst[0]:
			worst = [best, key]
		if tris > most[0]:
			most = [tris, key]
	print("PLAYGROUND cuts gatewarden drawings=%d worst_ms=%.2f (%s) most_tris=%d (%s) %s" % [keys.size(), worst[0], worst[1], most[0], most[1],
		"within" if worst[0] < 20.0 and most[0] < 6000 else "OVER"])


## The drawings cut for Wrath's forms in this pass against their budget
## (docs/work/gods/anim/wrath.md): the Rider's every pose, his own and turned; the
## Wyrm's skull at every stage in its breath, and the turned gout; the turned Great
## Crow, its mantles with it; the Great Bubo's flung sore. Each cut and made into its
## mesh on this thread, the best of three.
func _wrath_cuts(kind: String) -> void:
	var figures: Node = ground.game.effects.arms.figures
	var loose: Node = null
	if not figures:
		# Headless there is no street to print on; the inks need none.
		loose = preload("res://scripts/modes/endless/street_figures.gd").new()
		figures = loose
	var jobs := []
	match kind:
		"rider":
			for pose: String in Riders.POSES:
				for foe: bool in [false, true]:
					jobs.append(["%s%s" % [pose, "_foe" if foe else ""], func() -> ArrayMesh: return Riders.rider(figures, Riders.POSES[pose], "", foe)])
		"wyrm":
			for stage in 4:
				for pose: String in Wyrms.BREATH:
					for foe: bool in [false, true]:
						var v := Wyrms.variant(stage, 0, pose, false)
						jobs.append(["skull%d_%s%s" % [stage, v, "_foe" if foe else ""], func() -> ArrayMesh: return Wyrms.piece(figures, stage, 0, v, foe)])
			for d in Wyrms.GOUTS:
				jobs.append(["gout_foe%d" % d, func() -> ArrayMesh: return Wyrms.gout(figures, d, true)])
		"great_crow":
			for pose in Crows.FOE_COUNT:
				jobs.append(["gcrow_foe%d" % pose, func() -> ArrayMesh: return _crow_foe(figures, pose)])
		"great_bubo":
			jobs.append(["token_sore", _sore_cut])
	# The tar copy itself (wrath_meshes.gd): every drawing of its body, and this Patron's sign.
	const CopyCut := preload("res://scripts/modes/endless/bosses/wrath_meshes.gd")
	for pose: String in CopyCut.POSES:
		if pose.begins_with("sign_") and not pose.begins_with("sign_%s_" % kind):
			continue
		jobs.append(["copy_" + pose, func() -> ArrayMesh: return _copy_cut(pose)])
	# Its sludge (bosses/sludge.gd): all thirteen drawings baked into the one batch.
	jobs.append(["sludge_bake13", func() -> ArrayMesh:
		const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
		Cut._baked.erase("sludge")
		return Cut.bake(Cut.SLUDGE)[0]])
	var worst := [0.0, ""]
	var most := [0, ""]
	for job: Array in jobs:
		var best := INF
		var tris := 0
		for go in 3:
			var from := Time.get_ticks_usec()
			var mesh: ArrayMesh = (job[1] as Callable).call()
			best = minf(best, (Time.get_ticks_usec() - from) / 1000.0)
			tris = 0
			for s in mesh.get_surface_count():
				var indexed := mesh.surface_get_array_index_len(s)
				tris += (indexed if indexed > 0 else mesh.surface_get_array_len(s)) / 3
		print("PLAYGROUND cut wrath:%s key=%s ms=%.2f tris=%d" % [kind, job[0], best, tris])
		if best > worst[0]:
			worst = [best, job[0]]
		if tris > most[0]:
			most = [tris, job[0]]
	print("PLAYGROUND cuts wrath:%s drawings=%d worst_ms=%.2f (%s) most_tris=%d (%s) %s" % [kind, jobs.size(), worst[0], worst[1], most[0], most[1],
		"within" if worst[0] < 20.0 and most[0] < 6000 else "OVER"])
	if loose:
		loose.free()


## A drawing of the tar copy, cut and inked as the Foundry does on the worker and the page.
func _copy_cut(pose: String) -> ArrayMesh:
	const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
	var k: RefCounted = Foundry.KINDS["wrath"].cut(pose)
	k.prepare()
	return k.commit(Foundry.ink("wrath"))


## The Great Bubo's flung sore, cut as the Foundry cuts it on its first throw.
func _sore_cut() -> ArrayMesh:
	const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
	var k: RefCounted = Foundry.KINDS["token"].cut("sore")
	k.prepare()
	return k.commit(Foundry.ink(Foundry.token_ink("sore")))


func _crow_foe(figures: Node, pose: int) -> ArrayMesh:
	var blocks: Array = Crows.cut(pose, true)
	for b: RefCounted in blocks:
		b.prepare()
	return Crows.mesh(figures, blocks, 0.10)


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
