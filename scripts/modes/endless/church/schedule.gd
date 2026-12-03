extends Node3D
const Encounter := preload("res://scripts/modes/endless/church/encounter.gd")
const Page := preload("res://scripts/modes/endless/church/page.gd")
const HOURS := [360.0, 450.0, 540.0, 720.0]
const ORDER := ["reliquary", "inquisitor", "bell", "archangel"]
const TITLES := ["Reliquary", "Inquisitor", "Bell of Saint Roch", "Archangel"]
var game: Node
var next := 0
var began := 0.0
var pilgrimages := 0
var wins := 0
var run_name := ""
var active := {}
var page := Page.new()

func _ready() -> void:
	game = get_parent()
	game.get_node("HUD").add_child(page)
	page.walk_on.connect(_walk_on)
	page.end_here.connect(_end_here)

func _process(_delta: float) -> void:
	if next >= HOURS.size() or game.director.has_ended() or game.picker.visible or game.awakening.playing() or page.visible:
		return
	var due: float = HOURS[next]
	if next == 3:
		due -= minf(135, float(game.director.dead_count) * 0.045)
	if pilgrimages:
		due *= maxf(0.32, 0.7 - 0.08 * pilgrimages)
	if game.director.elapsed - began >= due:
		var kind: String = ORDER[next]
		next += 1
		spawn(kind)

func spawn(kind: String) -> void:
	var index := ORDER.find(kind)
	if index < 0 or active.has(kind) or game.director.has_ended():
		return
	var actor := Encounter.new(kind, game, pilgrimages)
	# Use the Lead Rat's own street as a fallback in dense blocks.
	var origin: Vector3 = game._rat.global_position
	origin.y = 0.65
	var space := game._rat.get_world_3d().direct_space_state as PhysicsDirectSpaceState3D
	var best := origin
	for direction: Vector3 in [Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK]:
		var end := origin + direction * 7
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, end, 1))
		if not hit.is_empty():
			end = (hit.position as Vector3) - direction * 0.8
		if end.distance_squared_to(origin) > best.distance_squared_to(origin):
			best = end
	actor.position = Vector3(best.x, 0, best.z)
	active[kind] = actor
	actor.fallen.connect(_fallen.bind(kind), CONNECT_ONE_SHOT)
	add_child(actor)
	page.arrival(kind, TITLES[index])

func _fallen(kind: String) -> void:
	active.erase(kind)
	if kind != "archangel" or game.director.has_ended():
		return
	wins += 1
	run_name = "The Broken Halo"
	if game.abomination != "" and game.Abominations.PAIRS.has(game.abomination):
		run_name = "%s and the Broken Halo" % game.Abominations.PAIRS[game.abomination][2]
	elif game.director.dead_count > 1000:
		run_name = "The Thousand Graves"
	page.victory(run_name)

func _walk_on() -> void:
	for actor: Node in active.values():
		actor.queue_free()
	active.clear()
	began = game.director.elapsed
	next = 0
	pilgrimages += 1

func _end_here() -> void:
	game.director.end_round("archangel_beaten")

func record(result: Dictionary, info: Dictionary) -> void:
	if wins > 0:
		result.stats["archangels_beaten"] = wins
		result.stats["run_name"] = run_name
		if result.reason == "archangel_beaten":
			info.title = run_name

