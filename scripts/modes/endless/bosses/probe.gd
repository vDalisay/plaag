extends RefCounted
## A named hunt on the playable street. --boss-rats and --boss-crowd set an
## opening population once. The normal bot, Surge, wounds and losses take over.
const Crowd := preload("res://scripts/modes/endless/crowd.gd")
var queue := PackedStringArray()
var rats := 0
var people := 0
var film := false
var entered := false
var current: Node3D
var seen := {}
var last := ""
var next := 1.0
var initial := -1.0
var names: PackedStringArray
var done := false
var maintain := false
var street: Crowd.Band
var posted := 0
var packed_frames := PackedFloat32Array()

func setup(game: Node, args: PackedStringArray) -> void:
	for a in args:
		if a.begins_with("--boss="):
			for title in a.trim_prefix("--boss=").split(",",false):
				var key: String = game.hunters.key(title)
				if not game.hunters.SCENES.has(key):
					push_error("Unknown Exterminator " + title)
					game.get_tree().quit(2)
					return
				queue.append(key)
		if a.begins_with("--boss-rats="):
			rats = clampi(int(a.trim_prefix("--boss-rats=")),0,1000)
		if a.begins_with("--boss-crowd="):
			people = clampi(int(a.trim_prefix("--boss-crowd=")),0,400)
	film = args.has("--boss-poses") and DisplayServer.get_name() != "headless"
	maintain = args.has("--boss-floor")
	names = queue.duplicate()

func tick(driver: Node) -> void:
	var game: Node = driver.game
	var now: float = game.director.elapsed
	if not entered and now >= next and not queue.is_empty():
		entered = true
		if initial < 0:
			initial = now
			for i in maxi(0,rats-game._colony.sim.rat_count()):
				game._colony.sim.add_rat(false,game._rat.position+Vector3.RIGHT.rotated(Vector3.UP,i*2.4)*sqrt(i)*0.065)
			game._colony.sim.relayout()
			game._colony.settle()
			fill(game,people)
		current = game.call_hunter(queue[0])
		if not current:
			entered = false
			next = now+1.0
			return
		queue.remove_at(0)
		var entry: Vector3 = game.crowd.free_spot(game._rat.position+Vector3.RIGHT*5.0)
		var shift := entry-current.global_position
		current.global_position = entry
		for pet in current.get_children():
			if pet is Terrier:
				pet.global_position += shift
		last = ""
		seen.clear()
		print("HUNT_OPEN ",current.kind," ",now," rats ",game._colony.sim.rat_count()," crowd ",game.crowd.count())
		current.beaten.connect(finish.bind(game),CONNECT_ONE_SHOT)
	if not is_instance_valid(current):
		return
	if maintain:
		fill(game,mini(5,maxi(0,people-game.crowd.count())))
		for i in mini(8,maxi(0,rats-game._colony.sim.rat_count())):
			game._colony.sim.add_rat(false,game._rat.position)
		if driver.previous and not current.is_beaten and current.age > 3 and game.crowd.count() >= 390 and game._colony.sim.rat_count() >= 900:
			packed_frames.append((Time.get_ticks_usec()-driver.previous)/1000.0)
	var pose: String = current.action
	if pose != last:
		last = pose
		print("HUNT_POSE ",current.kind," ",pose," age ",snappedf(current.age,0.1)," infection ",snappedf(current.infection.value,0.1))
	if film and pose != "walk" and not seen.has(pose) and current.remaining/current.duration < 0.41 and not game.picker.visible:
		seen[pose] = true
		var point: Vector2 = game.get_viewport().get_camera_3d().unproject_position(current.global_position)
		var id := "%s_%s" % [current.kind,pose]
		print("HUNT_FRAME ",id," feet ",Vector2i(point)," colony ",game._colony.sim.rat_count()," crowd ",game.crowd.count())
		driver._expose(id)

func fill(game: Node, count: int) -> void:
	if count <= 0:
		return
	if not street or not game.crowd.bands.has(street):
		street = Crowd.Band.new()
		street.kind = "market"
		street.speed = 1.2
		street.roles = Crowd.KINDS.market[6]
		game.crowd.bands.append(street)
	street.home = game._rat.position
	street.anchor = street.home
	street.waiting += count
	for i in count:
		var at: Vector3 = street.home+Vector3.RIGHT.rotated(Vector3.UP,posted*2.39996)*sqrt(posted%400)*1.12
		game.crowd.recruit(street,game.crowd.free_spot(at),Vector2.ZERO)
		posted += 1

func finish(game: Node) -> void:
	if not packed_frames.is_empty():
		packed_frames.sort()
		var p95 := packed_frames[floori((packed_frames.size()-1)*0.95)]
		print("HUNT_PACKED ",current.kind," frames ",packed_frames.size()," p95_ms ",p95)
		packed_frames.clear()
	print("HUNT_BEATEN ",current.kind," age ",snappedf(current.age,0.1)," survivors ",game._colony.sim.rat_count())
	if current.kind == "piper":
		print("HUNT_DANCE peak ",current.peak_held," released ",current.freed)
	if current.kind == "doctor":
		print("HUNT_PATIENTS bled ",current.bled," interrupted ",current.interrupted)
	if current.kind == "catcher":
		print("HUNT_DOGS lost ",current.lost)
	next = game.director.elapsed+3.0
	entered = false
	done = queue.is_empty()

