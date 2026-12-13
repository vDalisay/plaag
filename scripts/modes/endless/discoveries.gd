extends Node
## A finite set of opportunities on an endless road. Unlike roaming Landmarks
## they never recycle. Only a clue or the player's own sight reveals a Chest.
const Place := preload("res://scripts/modes/endless/discovery.gd")
const Chest := preload("res://scripts/modes/endless/guarded_chest.gd")
const Quest := preload("res://scripts/modes/endless/signature_quest.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Chunk := preload("res://scripts/town/chunk.gd")
const Art := preload("res://scripts/modes/endless/discovery_art.gd")

var rites: Node3D
var scene: Node
var sites: Array[Place] = []
var chests: Array[Chest] = []
var quest: Quest
var art: Node3D
var dice := RandomNumberGenerator.new()


func setup(owner_: Node3D) -> void:
	rites = owner_
	scene = rites.scene
	if scene.first_night:
		return
	dice.seed = hash([scene.world_seed, "discoveries", scene.area_id])
	add_to_group(&"quest_focus")
	quest = Quest.new(self)
	sites.append(quest)
	var count := chest_count(dice.randi_range(0, 99))
	for i in count:
		# Each opportunity has a window on the Area clock. A missed window
		# isn't rolled again, even if the player walks miles in one direction.
		var due := 95.0 + (i + dice.randf_range(0.0, 0.8)) * 660.0 / count
		var chest := Chest.new(self, i, due)
		chests.append(chest)
		sites.append(chest)


static func chest_count(roll: int) -> int:
	# 15, 65, 17, 2 and 1 percent.
	return 0 if roll < 15 else 1 if roll < 80 else 2 if roll < 97 else 3 if roll < 99 else 4


func _exit_tree() -> void:
	for site in sites:
		site.release()


func _physics_process(delta: float) -> void:
	if not quest or get_tree().paused or scene.director.has_ended():
		return
	if not art and rites.figures:
		art = Art.new()
		add_child(art)
		art.setup(self)
	var now: float = scene.director.area_elapsed()
	for site in sites:
		if site.cell == Vector2i.MAX:
			if rites.paused or now < site.due:
				continue
			if not _place(site):
				site.due = now + 3.0
				continue
		site.step(delta)
		if get_tree().paused:
			break


func _place(site: Place) -> bool:
	# Start near the player's current path, just past the streamed streets.
	# Widen the search if this part of the map is already known.
	var forward: Vector3 = rites.lead.velocity.normalized()
	if forward.length_squared() < 0.5:
		forward = rites.colony.heading.normalized()
	if forward.length_squared() < 0.5:
		forward = Vector3.RIGHT
	var quest_site := site == quest
	for attempt in 72:
		var spread := 0.52 if attempt < 28 and not quest_site else PI
		var way := forward.rotated(Vector3.UP, dice.randf_range(-spread, spread))
		var reach := dice.randf_range(86.0, 125.0) if quest_site else dice.randf_range(47.0, 73.0)
		var cell: Vector2i = scene.coordinate_at(rites.lead.position + way * (reach + maxf(0, attempt - 18)))
		if scene.reservations.has(cell) or scene.chunks.has(cell) or scene.explored.has(cell) \
				or scene.squares.parcels.has(cell) or scene.active and scene.active.coordinate == cell:
			continue
		var crowded := false
		for other: Vector2i in scene.reservations:
			if (other - cell).length_squared() < 4:
				crowded = true
				break
		if crowded:
			continue
		site.cell = cell
		site.at = Vector3(cell.x, 0, cell.y) * Chunk.SIZE
		scene.reservations[cell] = scene.YARD
		return true
	return false


func dress(chunk: Node3D) -> void:
	for site in sites:
		if site.cell == chunk.coordinate:
			site.dress(chunk)
			return


func enlist(p: Person) -> void:
	p.state = Person.POST
	p.task = Person.NOTHING
	p.spot = p.position


func post(p: Person, _delta: float, slow: float) -> void:
	if p.band.company:
		p.band.company.post(p, slow)
	else:
		# A held keeper may return after its challenge was abandoned.
		p.state = Person.PANIC
		p.wait = 0.0


# Fade overlapping friendly marks at the next objective while it is in reach.
func focus_point() -> Vector3:
	if quest.cell == Vector2i.MAX or quest.state not in ["waiting", "active"]:
		return Vector3.INF
	var point := quest.pin()
	return point if point.distance_squared_to(rites.lead.position) < 26.0 * 26.0 else Vector3.INF


func quest_line() -> String:
	var nearest: Place
	var distance := 26.0
	for site in sites:
		if site.cell == Vector2i.MAX or not site.spotted or site.state == "taken":
			continue
		var gap := site.pin().distance_to(rites.lead.position)
		if gap < distance:
			distance = gap
			nearest = site
	if nearest:
		if nearest.state == "reward":
			return nearest.title + "   ·   Take the prize"
		if nearest == quest and nearest.state == "waiting":
			return nearest.family + "   ·   " + nearest.instruction()
		return nearest.instruction()
	# A faint clue never covers an instruction at a familiar site.
	for s: RefCounted in rites.sites:
		if s.state != "gone" and rites.lead.position.distance_to(s.at) < 32.0:
			return ""
	for chest in chests:
		if chest.cell == Vector2i.MAX or chest.spotted:
			continue
		if chest.at.distance_to(rites.lead.position) <= Chest.CLUE or rites.crowd.in_sight(chest.at, 16.0):
			return chest.instruction()
	return ""


func beyond() -> Array:
	var marks := []
	for site in sites:
		if site.cell == Vector2i.MAX or not site.spotted or not site.sign_ or site.state == "taken":
			continue
		var point := site.pin()
		marks.append({"at": point, "board": site.sign_, "texture": site.sign_.texture,
				"metres": point.distance_to(rites.lead.position), "stirs": site.state == "reward"})
	marks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.metres < b.metres)
	return marks
