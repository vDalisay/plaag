extends Node
## The First Night (docs/adr/0013; GLOSSARY: First Night), the tutorial, played on the
## Endless Round (round.gd) so that every control is the real one. A road of the
## Countryside's own streets (field_chunk.gd) runs west to east between two hedged
## rows: the Hanged King's tree at its west end, the gate's yard and the Town's wall
## at its east (gate_yard.gd). Nothing of the town's own comes: no Vigilance, no
## Bands sent, no Exterminators, Church, Landmarks, rites or Finds. The night sets
## down the creatures and people it teaches with, lesson by lesson.
##
## Eight lessons, each a checkpoint (Round.snapshot_run() as it begins), each with one
## line and its key at the foot of the page (lesson_line.gd). Blight fills as the
## Lead Rat eats, but its levels come on the lessons' beats with fixed hands. The
## Lead Rat grows in jumps between lessons, from tiny to a Lead Rat's full size.
## A Lead Rat that dies goes down to the Nest (Run.night_return) and comes back to the
## start of the lesson it died in. The Bones a lesson earned go to the wallet when it
## is done, once (Run.night_paid), and never once the night is done.
##
## Dev and checks (after --): --first-night=N starts the night at lesson N (0..7),
## with what the lessons before it would have given (catch_up()).

const LessonLine := preload("res://scripts/modes/endless/first_night/lesson_line.gd")
const Drunkard := preload("res://scripts/modes/endless/first_night/drunkard.gd")
const GateYard := preload("res://scripts/modes/endless/first_night/gate_yard.gd")
const HangedTree := preload("res://scripts/modes/endless/church/hanged_tree.gd")
const PerkDef := preload("res://scripts/modes/endless/perk_def.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Prey := preload("res://scripts/modes/endless/prey.gd")
const Mauled := preload("res://scripts/modes/endless/first_night/mauled.gd")
const RoadDead := preload("res://scripts/modes/endless/first_night/road_dead.gd")
const BloodPath := preload("res://scripts/modes/endless/first_night/blood_path.gd")
const GATEWARDEN := "res://scenes/modes/endless/first_night/gatewarden.tscn"

enum { TREE, HEN, SCRAPS, DRUNKARD, SURGE, MOVE, FARM, GATE }
const LESSONS := 8
const NAMES := ["Under the tree", "The hen", "Scraps", "The Drunkard", "Surge", "The Movement hand", "The farmstead", "The Gatewarden"]

## The Area the night is built of.
const AREA := "countryside"
## The road: columns FIRST..LAST of rows 0 and 1 (rows 0 and 1 meet front to front
## along the road, field_chunk.gd), its middle along ROAD_Z.
const FIRST := 0
const LAST := 10
const ROAD_Z := 14.0
## From this column on, both rows are the gate's yard.
const YARD := 9
const YARD_KIND := "gate_yard"
## The streets west to east: [behind the road, before it].
const STREETS := [
	["stubble", "ploughed"], ["ploughed", "orchard"], ["orchard", "stubble"], ["stubble", "sheepfold"],
	["sheepfold", "ploughed"], ["ploughed", "stubble"], ["shrine", "orchard"], ["farmstead", "ploughed"],
	["crossroads", "stubble"],
]
## The night prints in the game's own cool inks, like every street; only the
## Gatewarden's lantern warms the page round it (gatewarden.gd, page warm_at; the
## user's call of 2026-12-11). The final palette pass (scripts/style/palette.gd)
## prints the page's paper and greys in colder inks, so the lantern's warm paper and
## fourth are set against it: through the default palette they print about
## 229 219 203 and 98 92 85, red over green over blue, and through a colder palette
## of the player's (bone 191 206 224) still never blue
## (docs/work/first_night/palette_model.py).
const LAMP_PAPER := Color(0.976, 0.875, 0.667)
const LAMP_FOURTH := Color(0.443, 0.388, 0.282)
## Where the Lead Rat stands as each lesson begins (x along the road).
const STARTS: Array[float] = [-9.0, 22.0, 50.0, 80.0, 110.0, 148.0, 178.0, 228.0]
## How big it is drawn as each lesson begins, of a grown Lead Rat.
const SIZES: Array[float] = [0.35, 0.35, 0.55, 0.55, 0.74, 0.74, 0.74, 1.0]
## The fixed hands, dealt after the lesson named.
const HANDS := {HEN: ["swift", "heart", "long_teeth"], SURGE: ["birth", "maturing", "hardy"], FARM: ["reach", "gnaw", "wave"]}
const MOVES := ["scurry", "burrow", "leap"]
## The Hanged King's tree stands by the road at the west end.
const TREE_AT := Vector3(-5.0, 0.0, 11.0)
## What the Drunkard carries and what the Gatewarden keeps (Bones).
const PURSE := 160
const WARDEN_PURSE := 100
## Where the Mauled lies on the road, below the gate's yard (x).
const MAULED_X := 232.0
## The Drunkard's meals, and the Pups each of them births.
const DRUNK_MEALS := 4
## The Lead Rat's Swipes that kill one of the farm's folk, and one of its pitchforks.
const FOLK_SWIPES := 3.0
const FORK_SWIPES := 5.0
const DRUNK_LITTER := 2
## Seconds a Pup takes to Mature while the Drunkard is eaten (the Colony's own is 15).
const QUICK_MATURE := 4.0
## Before the Nest, after the Lead Rat dies.
const DOWN_TIME := 1.8

var game: Node
var lesson := 0
var line: LessonLine
## The Round's snapshot as this lesson began.
var checkpoint := {}
var drunkard: Node3D
var warden: Node3D
var mauled: Node3D
## The blood fog from the beaten Gatewarden to the open gate.
var blood_path: Node3D
var yard: Node3D
var tree: Node3D
## Every stop of the night (a death, the end) moves this on, and a lesson in flight stops.
var _run := 0
var _leaving := false
var _fresh := true
var _bones_at := 0
## Seen by the checks: how many times the Lead Rat dodged the charging dog.
var dodged := 0


# ------------------------------------------------------------------ the frame
## Called by the Round before its streets are built: where the Lead Rat stands.
func plan(round: Node, night: Dictionary) -> void:
	game = round
	lesson = clampi(int(night.get("lesson", 0)), 0, LESSONS - 1)
	_fresh = (night.get("snapshot", {}) as Dictionary).is_empty()
	game._rat.position = start_of(lesson)


func start_of(k: int) -> Vector3:
	return Vector3(STARTS[clampi(k, 0, LESSONS - 1)], 0.0, ROAD_Z)


## The street the cell `at` is built as (Round.themes_at()).
func themes_at(at: Vector2i) -> Array:
	if at.x >= YARD:
		return ["gate_yard_gate" if at.x == LAST else YARD_KIND]
	var column: Array = STREETS[clampi(at.x, 0, STREETS.size() - 1)]
	return [column[clampi(at.y, 0, 1)]]


## Only the road's streets are built (Round._schedule()).
func on_road(at: Vector2i) -> bool:
	return at.x >= FIRST and at.x <= LAST and at.y >= 0 and at.y <= 1


## The ground of the road, its fields and its yard.
static func road_rect() -> Rect2:
	var size := 28.0
	return Rect2(Vector2(FIRST * size - size * 0.5, -size * 0.5), Vector2((LAST - FIRST + 1) * size, 2.0 * size))


## Walls round the road's ground, and the camera kept over it.
func lay_bounds() -> void:
	var r := road_rect()
	var t := 1.0
	var h := 4.0
	var c := r.get_center()
	for w: Array in [
			[Vector3(c.x, 0, r.position.y - t * 0.5), Vector3(r.size.x + 2 * t, h, t)],
			[Vector3(c.x, 0, r.end.y + t * 0.5), Vector3(r.size.x + 2 * t, h, t)],
			[Vector3(r.position.x - t * 0.5, 0, c.y), Vector3(t, h, r.size.y)],
			[Vector3(r.end.x + t * 0.5, 0, c.y), Vector3(t, h, r.size.y)]]:
		var shape := BoxShape3D.new()
		shape.size = w[1]
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.position = (w[0] as Vector3) + Vector3(0, h * 0.5, 0)
		game._collision.add_child(cs)
	# Keep just enough margin to see a rat against the wall.
	game._camera.set("overshoot", 1.1)
	game._camera.set("bounds", Rect2(r.position + Vector2(0.0, 3.0), r.size - Vector2(0.0, 9.0)))


func _ready() -> void:
	name = "FirstNight"
	_quiet()
	var rat: Node3D = game._rat
	rat.size_to(SIZES[lesson])
	rat.no_litters = lesson <= DRUNKARD
	rat.died.connect(_on_died)
	line = LessonLine.new()
	line.name = "LessonLine"
	game.get_node("HUD").add_child(line)
	tree = HangedTree.new()
	tree.game = game
	tree.middle = TREE_AT
	tree.position = TREE_AT
	tree.name = "NightTree"
	game.add_child(tree)
	if DisplayServer.get_name() != "headless":
		tree._cut()
	tree._gather_crows()
	yard = GateYard.new()
	game.add_child(yard)
	yard.setup(self)
	var dead := RoadDead.new()
	game.add_child(dead)
	dead.setup(game, yard.gate_x(), yard.wall_z())
	if _fresh and lesson > TREE:
		catch_up(lesson)
	print("FIRST_NIGHT begin lesson=%d (%s) fresh=%s" % [lesson, NAMES[lesson], str(_fresh)])
	_begin.call_deferred()


## Nothing of the town's own comes in the night.
func _quiet() -> void:
	game.round_title = "The First Night"
	_lamp_inks()
	# One line teaches here: the HUD's own "Hold: Surge" stays quiet.
	var hud := game.get_node_or_null("HUD")
	if hud != null and "_hint_done" in hud:
		hud.set("_hint_done", true)
	game.vigil.on = false
	for n: Node in [game.vigil, game.church, game.finds, game._spawner]:
		n.process_mode = Node.PROCESS_MODE_DISABLED
	game.rites.paused = true
	game.next_hand = INF


## The inks the Gatewarden's lantern warms the page in.
func _lamp_inks() -> void:
	var page: ShaderMaterial = game.get("_ink_page")
	if page == null:
		return
	page.set_shader_parameter("warm_cream", LAMP_PAPER)
	page.set_shader_parameter("warm_fourth", LAMP_FOURTH)


## Started at a later lesson with nothing carried (the flag): what the lessons
## before it would have given, the first card of each hand.
func catch_up(k: int) -> void:
	for at: int in [HEN, SURGE, FARM]:
		if k > at:
			game.level_up()
			game.banked = 0
			game.grant_perk(HANDS[at][0])
	if k > DRUNKARD:
		for i in 8:
			game._colony.spawn_adult_at(game._rat.position + Vector3(randf_range(-1.5, 1.5), 0.0, randf_range(-1.5, 1.5)))
	if k > MOVE:
		game.rites.movement.choose(MOVES[0])


# ------------------------------------------------------------------ the lessons
func _begin() -> void:
	var run := _run
	var lessons: Array[Callable] = [_tree_lesson, _hen_lesson, _scraps_lesson, _drunkard_lesson,
			_surge_lesson, _move_lesson, _farm_lesson, _gate_lesson]
	for k in range(lesson, LESSONS):
		lesson = k
		checkpoint = game.snapshot_run()
		_bones_at = int(game.director.bones)
		print("FIRST_NIGHT lesson=%d (%s)" % [k, NAMES[k]])
		var done: bool = await lessons[k].call()
		if not done or run != _run:
			return
		_pay(k)
		print("FIRST_NIGHT done lesson=%d" % k)
	_finish()


func _tree_lesson() -> bool:
	var rat: Node3D = game._rat
	var from := rat.global_position
	line.say("Walk", _move_key())
	if not await _until(func() -> bool: return _flat(rat.global_position - from).length() > 5.0, 25.0):
		return false
	var first: int = game.prey.eaten
	line.say("Run into the small ones: you pounce", _move_key())
	var spot := _ahead(9.0, 6.0)
	game.prey.flock("pigeon", spot, 3, 0, 1.6)
	game.prey.flock("chick", spot + Vector3(6.0, 0.0, 0.8), 3, 0, 1.0)
	var run := _run
	while int(game.prey.eaten) - first < 3:
		if not await _wait(0.5) or run != _run:
			return false
		if _living_near(rat.global_position, ["pigeon", "chick"], 26.0) == 0:
			game.prey.flock("chick", _ahead(8.0, 0.0), 3, 0, 1.0)
	line.clear()
	return await _wait(0.6)


func _hen_lesson() -> bool:
	var rat: Node3D = game._rat
	var hens: int = int(game.prey.kinds_eaten.get("hen", 0))
	line.say("A hen: kill her", _move_key())
	game.prey.flock("hen", _ahead(10.0, 34.0), 1)
	var run := _run
	while int(game.prey.kinds_eaten.get("hen", 0)) <= hens:
		if not await _wait(0.4) or run != _run:
			return false
		if _living_near(rat.global_position, ["hen"], 30.0) == 0:
			game.prey.flock("hen", _ahead(9.0, 0.0), 1)
	var meal: Node3D = _meal_near(rat.global_position, "hen", 8.0)
	line.say("Stand still on her to Feed")
	if meal != null and not await _until(func() -> bool:
			return not is_instance_valid(meal) or int(meal.get("meals_left")) < int(meal.get("max_meals")), 30.0):
		return false
	line.clear()
	if not await _level_hand(HEN, "Each Blight level deals a hand of Perks.\nChoose one: it is yours for the whole Run."):
		return false
	if not await _grow(SIZES[SCRAPS]):
		return false
	var cats: int = int(game.prey.kinds_eaten.get("cat", 0))
	game.prey.flock("cat", _ahead(11.0, 0.0), 1)
	line.say("A cat hunts you. Swipe left or right")
	while int(game.prey.kinds_eaten.get("cat", 0)) <= cats:
		if not await _wait(0.4) or run != _run:
			return false
		if _living_near(rat.global_position, ["cat"], 40.0) == 0:
			game.prey.flock("cat", _ahead(10.0, 0.0), 1)
	line.clear()
	return await _wait(0.8)


func _scraps_lesson() -> bool:
	var rat: Node3D = game._rat
	var x0 := maxf(58.0, rat.global_position.x + 7.0)
	var scraps := []
	var kinds := [&"crumb", &"bone", &"crumb", &"bone", &"crumb", &"trinket"]
	for i in kinds.size():
		var s := Scrap.new()
		s.kind = kinds[i]
		s.pickup_radius = Run.stat("scrap_radius")
		s.position = Vector3(x0 + 3.2 * i, 0.0, ROAD_Z + (0.9 if i % 2 else -0.9))
		game.add_child(s)
		scraps.append(s)
	line.say("Walk over Scraps: Pestilence and Bones", _move_key())
	if not await _until(func() -> bool: return scraps.all(func(s: Variant) -> bool: return not is_instance_valid(s)), 90.0):
		return false
	line.clear()
	return await _wait(0.6)


func _drunkard_lesson() -> bool:
	var rat: Node3D = game._rat
	var colony: Node = game._colony
	drunkard = Drunkard.new()
	game.add_child(drunkard)
	drunkard.setup(game, Vector3(maxf(96.0, rat.global_position.x + 12.0), 0.0, ROAD_Z + 0.75), DRUNK_MEALS)
	line.say("Keep the drunkard on the side you face. You Swipe on every beat")
	if not await _until(func() -> bool: return drunkard.dead):
		return false
	rat.no_litters = false
	var mature: float = colony.pup_maturity
	var extra: int = colony.extra_pups_per_feed
	colony.pup_maturity = QUICK_MATURE
	colony.extra_pups_per_feed = DRUNK_LITTER - 1
	line.say("Stand on him: Gorge")
	var ok := await _until(func() -> bool: return drunkard.meals_left() <= 0, 40.0)
	colony.extra_pups_per_feed = extra
	if not ok:
		colony.pup_maturity = mature
		return false
	game.director.bones += PURSE
	game.get_node("HUD").call("show_bones_drop", PURSE)
	line.say("His purse: Bones, for the Nest")
	ok = await _until(func() -> bool: return int(colony.pup_count) == 0, 12.0)
	colony.pup_maturity = mature
	if not ok:
		return false
	if not await _grow(SIZES[SURGE]):
		return false
	var from := rat.global_position
	line.say("Walk: your Adults follow. Stop: they gather", _move_key())
	if not await _until(func() -> bool: return _flat(rat.global_position - from).length() > 14.0, 40.0):
		return false
	line.clear()
	return await _wait(0.6)


func _surge_lesson() -> bool:
	var rat: Node3D = game._rat
	var run := _run
	var pigs: int = int(game.prey.kinds_eaten.get("pig", 0))
	game.prey.flock("pig", _ahead(12.0, 124.0) + Vector3(0.0, 0.0, 1.5), 1)
	line.say("Hold, and the Adults go where you point", "surge")
	while int(game.prey.kinds_eaten.get("pig", 0)) <= pigs:
		if not await _wait(0.4) or run != _run:
			return false
		if _living_near(rat.global_position, ["pig"], 40.0) == 0:
			game.prey.flock("pig", _ahead(11.0, 0.0), 1)
	line.say("Let go: they come back", "surge")
	if not await _until(func() -> bool: return not bool(rat.surging) and _adults_within(6.0) >= 0.6, 8.0):
		return false
	var dogs: int = int(game.prey.kinds_eaten.get("dog", 0))
	_dog(_ahead(12.0, 138.0))
	line.say("A stray dog: send them at it", "surge")
	while int(game.prey.kinds_eaten.get("dog", 0)) <= dogs:
		if not await _wait(0.4) or run != _run:
			return false
		if _living_near(rat.global_position, ["dog"], 40.0) == 0:
			_dog(_ahead(11.0, 0.0))
	line.clear()
	return await _level_hand(SURGE, "")


func _move_lesson() -> bool:
	var rat: Node3D = game._rat
	var run := _run
	if str(game.rites.movement.held) == "":
		game.rites.movement.offer_fixed(MOVES)
		if not await _until(func() -> bool: return not game.picker.visible and str(game.rites.movement.held) != ""):
			return false
	var dog := _dog(_ahead(11.0, 162.0))
	line.say("A dog leaps where it marks. Move out of the mark", "endless_movement")
	dodged = 0
	var dogs: int = int(game.prey.kinds_eaten.get("dog", 0))
	var was := -1
	var health: float = rat.health
	while dodged < 2 and int(game.prey.kinds_eaten.get("dog", 0)) <= dogs:
		if not await _frame(run):
			return false
		if dog == null or not dog in game.prey.creatures or dog.kind != "dog":
			dog = _dog(_ahead(10.0, 0.0))
			was = -1
			continue
		var state: int = dog.state
		if state == Prey.STARTLE and was != Prey.STARTLE:
			health = rat.health
		if was == Prey.SPRING and state != Prey.SPRING:
			if rat.health >= health:
				dodged += 1
				print("FIRST_NIGHT dodged=%d" % dodged)
				if dodged == 1:
					line.say("Dodged. Turn to Swipe")
		was = state
	if dog != null and dog in game.prey.creatures and dog.has_meta("kennel"):
		dog.remove_meta("kennel")   # it runs from the Colony now
	line.clear()
	return await _wait(0.8)


func _farm_lesson() -> bool:
	var rat: Node3D = game._rat
	var crowd: Node = game.crowd
	var run := _run
	var at := Vector3(maxf(198.0, rat.global_position.x + 16.0), 0.0, ROAD_Z)
	var folk: RefCounted = crowd.place_band("peasants", at + Vector3(2.0, 0.0, -1.0), 7, Vector3.LEFT)
	var forks: RefCounted = crowd.place_band("pitchfork_levy", at + Vector3(6.0, 0.0, 1.0), 2, Vector3.LEFT)
	# The night's folk are weaker than a Run's: so many of the Lead Rat's Swipes each.
	var chunk: float = maxf(1.0, float(rat._bite.chunk)) if rat.get("_bite") != null else 20.0
	folk.set("gain", 100.0 / (FOLK_SWIPES * chunk))
	forks.set("gain", 100.0 / (FORK_SWIPES * chunk))
	print("FIRST_NIGHT farm bite=%.1f folk_gain=%.2f fork_gain=%.2f" % [chunk, float(folk.get("gain")), float(forks.get("gain"))])
	line.say("Folk flee a swarm, and stand against a few rats")
	var fired: int = game.rage.fired
	if not await _until(func() -> bool: return _flat(rat.global_position - at).length() < 12.0 or _band_hurt(folk) or _band_hurt(forks), 40.0):
		return false
	if not await _wait(2.5):
		return false
	if game.rage.level < 0.5:
		game.rage.level = 0.5
	line.say("Rage: the Colony runs and bites harder", "rage")
	if not await _until(func() -> bool: return int(game.rage.fired) > fired):
		return false
	line.say("Take the farm")
	if not await _until(func() -> bool: return _band_spent(folk) and _band_spent(forks), 70.0):
		return false
	if run != _run:
		return false
	line.clear()
	if not await _level_hand(FARM, ""):
		return false
	return await _grow(SIZES[GATE])


func _gate_lesson() -> bool:
	var rat: Node3D = game._rat
	# Below the gate a man of the Watch lies torn open, a Perk's page in his hand.
	mauled = Mauled.new()
	game.add_child(mauled)
	mauled.setup(game, Vector3(maxf(MAULED_X, rat.global_position.x + 7.0), 0.0, ROAD_Z - 0.9))
	line.say("Something tore him open. He holds a page: walk over it", _move_key())
	if not await _until(func() -> bool: return mauled.taken):
		return false
	if not await _deal([Mauled.PERK], "From the dead", "The dead can hold a Perk. Take it: it is yours for the whole Run."):
		return false
	line.say("The Town's gate", _move_key())
	if not await _until(func() -> bool: return rat.global_position.x > yard.yard_x() + 6.0):
		return false
	var scene := load(GATEWARDEN) as PackedScene
	warden = scene.instantiate()
	warden.position = yard.warden_spot()
	warden.wander_bounds = yard.chase_rect()
	warden.gate_at = Vector3(yard.gate_x(), 0.0, yard.wall_z() + 1.6)
	game.add_child(warden)
	warden.called_watch.connect(func() -> void: line.say("He calls the Watch. Each you kill breeds"))
	warden.came_down.connect(func() -> void: line.say("He leans on his halberd after his blows. Then, Surge", "surge"))
	yard.rain(true)
	line.say("He leans on his halberd after his blows. Then, Surge", "surge")
	if not await _until(func() -> bool: return not is_instance_valid(warden) or bool(warden.is_beaten)):
		return false
	yard.rain(false)
	game.director.bones += WARDEN_PURSE
	game.get_node("HUD").call("show_bones_drop", WARDEN_PURSE)
	var body := warden
	line.say("Stand on him to Gorge")
	# Keep the gate on its own clock even when the Lead Rat is already feeding.
	var run := _run
	var since := 0.0
	var full := false
	while since < 12.0:
		if not await _frame(run):
			return false
		if get_tree().paused:
			continue
		var previous := since
		since += get_process_delta_time()
		if not full and is_instance_valid(body) and rat.feeding_corpse == body and game._colony.gorge_intensity >= 0.97:
			full = true
			line.say("Maximum Gorge")
		if since < 2.0:
			continue
		if previous < 2.0:
			yard.open_gate()
			_bleed_the_way(body)
		if not is_instance_valid(body) or int(body.get("meals_left")) <= 0 or yard.through(rat.global_position) \
				or _flat(body.global_position - rat.global_position).length() >= 7.0:
			break
	line.say("Into the Town", _move_key())
	if not await _until(func() -> bool: return yard.through(rat.global_position)):
		return false
	line.clear()
	if is_instance_valid(blood_path):
		blood_path.queue_free()
	return true


## The blood fog from where he fell to the open gate, and a few metres through it.
func _bleed_the_way(body: Node3D) -> void:
	var from: Vector3 = body.global_position if is_instance_valid(body) else game._rat.global_position
	var gate := Vector3(yard.gate_x(), 0.0, yard.wall_z() + 2.5)
	var way := PackedVector3Array([Vector3(from.x, 0.0, from.z)])
	# Along the yard to in front of the gate, then through it.
	if absf(from.x - gate.x) > 4.0:
		way.append(Vector3(gate.x, 0.0, lerpf(from.z, gate.z, 0.5) + 2.0))
	way.append(gate)
	way.append(Vector3(gate.x, 0.0, yard.wall_z() - 6.0))
	blood_path = BloodPath.new()
	blood_path.setup(way)
	game.add_child(blood_path)


# ------------------------------------------------------------------ the beats
## Blight fills to its brim and the level comes, with its fixed hand (and a note on
## the first). False when the night stopped meanwhile.
func _level_hand(at: int, words: String) -> bool:
	var run := _run
	var from: float = game.blight
	var t := 0.0
	while t < 1.0:
		if not await _frame(run):
			return false
		t = minf(1.0, t + get_process_delta_time() / 1.1)
		game.blight = lerpf(from, game.threshold() * 0.999, t)
	game.blight = 0.0
	game.level_up()
	game.banked = 0
	game.meter.banked = 0
	game.hands += 1
	game.current_offer = "Blight %d" % int(game.level)
	game.hand_picks = 1
	game.picker.burns = 0
	game.picker.can_lock = false
	var cards := []
	for id: String in HANDS[at]:
		cards.append(_perk(id))
	if words != "":
		line.note(words)
	game.picker.present(cards, game.stacks, game.current_offer, 0, 0, game.recipes, game.perks, 1, {"must": true})
	var ok := await _until(func() -> bool: return not game.picker.visible)
	line.note("")
	return ok


## A hand of `ids` that is not a level's: dealt, a note under it, and taken.
func _deal(ids: Array, offer: String, words: String) -> bool:
	game.current_offer = offer
	game.hand_picks = 1
	game.picker.burns = 0
	game.picker.can_lock = false
	var cards := []
	for id: String in ids:
		cards.append(_perk(id))
	line.note(words)
	game.picker.present(cards, game.stacks, offer, 0, 0, game.recipes, game.perks, 1, {"must": true})
	var ok := await _until(func() -> bool: return not game.picker.visible)
	line.note("")
	return ok


func _perk(id: String) -> PerkDef:
	if game.perks.has(id):
		return game.perks[id]
	return load("res://data/endless/perks/%s.tres" % id) as PerkDef


## The Lead Rat swells to `to` in three jumps, each with a burst of ink.
func _grow(to: float) -> bool:
	var rat: Node3D = game._rat
	var from: float = rat.drawn_size
	for k in 3:
		rat.size_to(lerpf(from, to, (k + 1) / 3.0))
		Vfx.play(get_tree(), &"endless_litter", rat.global_position, Vector3.ZERO, 0.8 + 0.4 * k)
		GameFeel.shake_camera(get_tree(), 0.10 + 0.05 * k)
		if not await _wait(0.18):
			return false
	return true


func _dog(at: Vector3) -> Object:
	var dogs: Array = game.prey.flock("dog", at, 1)
	if dogs.is_empty():
		return null
	var dog: Object = dogs[0]
	dog.set_meta("kennel", true)   # it stands against a Colony, not one to run
	return dog


## The Bones this lesson earned go to the wallet, the first time through only.
func _pay(k: int) -> void:
	var gained := maxi(0, int(game.director.bones) - _bones_at)
	if Run.first_night_done or k in Run.night_paid:
		return
	Run.night_paid.append(k)
	Run.bones += gained
	Run.save_run()
	print("FIRST_NIGHT paid lesson=%d bones=%d wallet=%d" % [k, gained, Run.bones])


func _finish() -> void:
	_leaving = true
	_run += 1
	line.clear()
	print("FIRST_NIGHT finished")
	Run.end_first_night()


func _on_died() -> void:
	if _leaving:
		return
	_leaving = true
	_run += 1
	line.clear()
	Run.night_return = {"lesson": lesson, "snapshot": checkpoint}
	print("FIRST_NIGHT died lesson=%d" % lesson)
	await get_tree().create_timer(DOWN_TIME, true, false, true).timeout
	Run.open_nest()


## "Skip the night" (the pause menu): marked done, straight to the Shire.
func skip() -> void:
	_leaving = true
	_run += 1
	line.clear()
	Run.skip_first_night()


# ------------------------------------------------------------------ waiting
## A frame on; false when the night has stopped meanwhile.
func _frame(run: int) -> bool:
	await get_tree().process_frame
	return run == _run and is_inside_tree()


## Until `done` holds, or `most` seconds of play have gone: false only when the night
## stopped meanwhile.
func _until(done: Callable, most := INF) -> bool:
	var run := _run
	var left := most
	while not done.call():
		if not await _frame(run):
			return false
		if not get_tree().paused:
			left -= get_process_delta_time()
		if left <= 0.0:
			break
	return run == _run


func _wait(seconds: float) -> bool:
	return await _until(func() -> bool: return false, seconds)


# ------------------------------------------------------------------ helpers
func _move_key() -> String:
	return "Stick" if UiKit.is_gamepad() else "WASD"


## A spot on the road `ahead` metres past the Lead Rat, never west of `least`.
func _ahead(ahead: float, least: float) -> Vector3:
	var x := clampf(maxf(game._rat.global_position.x + ahead, least), STARTS[0], yard.yard_x() - 4.0)
	return Vector3(x, 0.0, ROAD_Z + randf_range(-0.8, 0.8))


func _living_near(p: Vector3, kinds: Array, reach: float) -> int:
	var n := 0
	for c: Node3D in game.prey.creatures:
		if c.kind in kinds and c.state != Prey.AWAY and _flat(c.position - p).length() < reach:
			n += 1
	return n


func _meal_near(p: Vector3, kind: String, reach: float) -> Node3D:
	var best: Node3D = null
	var near := reach
	for meal: Node3D in game.prey._meals:
		if meal.kind == kind and meal.meals_left > 0 and _flat(meal.position - p).length() < near:
			near = _flat(meal.position - p).length()
			best = meal
	return best


## Of the Adults, the share within `reach` of the Lead Rat (1 with none).
func _adults_within(reach: float) -> float:
	var sim: Object = game._colony.sim
	var lead: Vector3 = game._rat.global_position
	var adults := 0
	var near := 0
	for id: int in sim.rat_ids():
		if sim.rat_is_pup(id):
			continue
		adults += 1
		if _flat(sim.rat_position(id) - lead).length() < reach:
			near += 1
	return 1.0 if adults == 0 else float(near) / float(adults)


func _band_hurt(band: RefCounted) -> bool:
	return band != null and (int(band.dead) > 0 or int(band.bitten) > 0)


func _band_spent(band: RefCounted) -> bool:
	return band == null or (int(band.waiting) == 0 and int(band.living) == 0 and int(band.total) > 0)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)
