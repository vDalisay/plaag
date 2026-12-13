extends Node
## Houses and market days give way to the side rooms here. Nuns have a
## straight run to the chapel from their stalls. A few have a bell, which
## they may ring only at the altar. The Church brings its own company.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const AbbeyChunk := preload("res://scripts/town/abbey_chunk.gd")
const SMOKE_RADIUS := 4.3
const SWING := 0.72
const REST := 45.0
const RING := 1.65

var crowd: Node
var scene: Node
var _quiet_until := 0.0
var _visited := {}
var _room_flocks: Dictionary[Vector3, int] = {}
var _smoke: Dictionary[Person, DangerZone] = {}
var bells := 0
var pushed := 0
var swings := 0
var processions := 0


func summary() -> Dictionary:
	return {"bells": bells, "swings": swings, "pushed": pushed, "processions": processions}


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	scene = crowd.scene
	name = "AbbeyFolk"


## The opening hall always feeds a lone Lead Rat. Afterwards stock just
## beyond the camera, with enough for a Colony that has spent its last Adult.
func stock_rooms(opening: bool) -> void:
	if get_tree().has_group("archangel_seal"):
		return
	var nav: NavField = crowd.colony.nav
	var shown: Rect2 = scene.view_rect(2.5)
	var reach := shown.grow(16.0)
	var now: float = scene.director.area_elapsed()
	var occupied := {}
	# Prey move away from their feeding spot and return to a pool. Follow
	# the flock number until its last bird leaves, even after the room cools.
	var living := {}
	for bird in scene.prey.creatures:
		living[bird.flock] = true
	for at: Vector3 in _room_flocks.keys():
		if living.has(_room_flocks[at]):
			occupied[at] = true
		else:
			_room_flocks.erase(at)
	# Native street walkers on a post stay there until their host sends
	# them away. Leave quiet rooms behind as the Colony travels.
	for i in range(crowd.people.size() - 1, -1, -1):
		var p: Person = crowd.people[i]
		if p.band.host != self:
			continue
		if not shown.grow(28.0).has_point(Vector2(p.position.x, p.position.z)) and not p.held:
			crowd.leave(p)
		else:
			occupied[p.band.home] = true
	# The flanks come into view independently on an east-west crossing.
	# Age out old rooms, so even a long straight pilgrimage keeps a short list.
	for pos: Vector3 in _visited.keys():
		if now >= _visited[pos]:
			_visited.erase(pos)
	for cell: Vector2i in scene.chunks:
		var hall: AbbeyChunk = scene.chunks[cell]
		var room := hall.side_room()
		if room.is_empty():
			continue
		var at: Vector3 = room.prey
		var prayer: Vector3 = room.prayer
		var first := opening and cell == Vector2i.ZERO
		var roll := posmod(hall.chunk_seed, 10)
		var scarce: bool = scene.prey.creatures.size() < 8 and crowd.colony.adult_count < 8
		if (first or scarce or roll < 5) and not occupied.has(at) and _can_stock(at, shown, reach, nav, opening) \
				and at.distance_to(crowd.lead.position) < scene.prey._forget - 1.8:
			var flock: Array
			if not first and roll % 2 == 0:
				flock = scene.prey.flock("hen", at, 2, 1, 0.9)
			else:
				flock = scene.prey.flock("pigeon", at, 4)
			if not flock.is_empty():
				_room_flocks[at] = flock[0].flock
				_visited[at] = now + (30.0 if scarce else 90.0)
		if (first or roll >= 6) and not occupied.has(prayer) and _can_stock(prayer, shown, reach, nav, opening):
			_prayer(room, 2 + roll % 2, not first and roll in [7, 9])
			_visited[prayer] = now + 90.0


func _can_stock(pos: Vector3, shown: Rect2, reach: Rect2, nav: NavField, opening: bool) -> bool:
	var flat := Vector2(pos.x, pos.z)
	return not _visited.has(pos) and reach.has_point(flat) and nav.bounds.grow(-2.0).has_point(flat) \
			and (opening or not shown.has_point(flat)) and not nav.is_blocked_xy(pos.x, pos.z)


func _prayer(room: Dictionary, count: int, ringer: bool) -> void:
	var band: RefCounted = crowd.place_band("nuns", room.prayer, count, Vector3.BACK)
	band.host = self
	for k in count:
		var file := float(k) - (count - 1) * 0.5
		var offset := Vector3(file * 1.3, 0.0, 0.56 * (k % 2))
		var p: Person = crowd.recruit(band, room.prayer + offset, Vector2(file, 0))
		p.yaw = 0.18 - file * 0.37
		p.spot = room.chapel + offset
		if ringer and k == 0:
			p.prop = "chapel_bell"


## This host owns only the Nuns from side rooms. Quest ringers have their
## own host, so silencing the tower never summons an extra Guard wave.
func enlist(p: Person) -> void:
	p.state = Person.POST
	p.flee_wait = RING


func post(p: Person, delta: float, slow: float) -> void:
	if p.prop == "chapel_bell" and p.infection.value > 0.0:
		p.prop = ""
	if not p.band.roused:
		if p.position.distance_squared_to(crowd.lead.position) > 46.0 and p.infection.value == 0.0 and int(crowd.colony.sim.query_crowd(p.position, 4.2).count) == 0:
			p.velocity = Vector3.ZERO
			return
		p.band.roused = true
		p.warned = 0.65
	if p.position.distance_squared_to(p.spot) > 0.36:
		p.velocity = crowd.minds.steer(p, p.spot, p.band.speed * slow)
		return
	p.velocity = Vector3.ZERO
	p.yaw = PI
	if p.prop != "chapel_bell" or p.flee_wait < 0.0:
		return
	p.flee_wait -= delta
	p.warned = maxf(p.warned, 0.12)
	if p.flee_wait <= 0.0:
		p.prop = ""
		if guard_may_come() and not crowd.pressure.cordon_active() and crowd.pressure.trigger_hue_and_cry("abbey_guard", false, true):
			bells += 1
			InkEffects.play(get_tree(), &"foe_ward", p.position, Vector3.ZERO, 2.8)


func guard_may_come() -> bool:
	if crowd._clock < _quiet_until or not scene.church.active.is_empty() or scene.church.archangel_warning:
		return false
	var next: int = scene.church.next
	return next >= scene.church.HOURS.size() or scene.church.due_seconds(next) - scene.church.town_seconds() > 25.0


func guard_answered() -> void:
	_quiet_until = crowd._clock + REST


## File out of the Square the Church actually took. A normal street Band
## enters in front of the moving Lead Rat, which can be a whole hall away
## from the foe by the time the player turns towards the Square.
func procession(index: int, square: Vector3) -> void:
	processions += 1
	var feet: Vector3 = crowd.lead.position * Vector3(1, 0, 1)
	var along := feet.direction_to(square)
	var side := Vector3(-along.z, 0, along.x)
	var view: Rect2 = scene.view_rect(3.0)
	for wing: int in [-1, 1]:
		var kind := "monks" if wing < 0 else "lay_brothers"
		var count := (6 if wing < 0 else 4) + 2 * index
		var at := feet + side * (3.4 * wing)
		# Start just past the edge of the page, where the band can enter
		# abreast, keeping the open middle for the Reliquary or the Bell.
		for distance in range(13, 61, 2):
			var start := at + along * distance
			var flat := Vector2(start.x, start.z)
			if view.has_point(flat) or not crowd.colony.nav.bounds.grow(-2.0).has_point(flat):
				continue
			if crowd.colony.nav.is_blocked_xy(start.x, start.z):
				continue
			var band: RefCounted = crowd.place_band(kind, start, count, -along)
			band.roused = true
			crowd.arrivals += 1
			count = 0
			break
		if count > 0:
			crowd.send(kind, count)


func step(delta: float) -> void:
	for p: Person in _smoke.keys():
		var zone: DangerZone = _smoke[p]
		if not p.may_fight or p.state != Person.STRIKE or p.held or p.blind_left > 0.0:
			on_remove(p)
			continue
		zone.danger_time_left -= delta
		if zone.danger_time_left <= 0.0:
			swings += 1
			pushed += crowd.colony.sim.knockback_circle(zone.danger_center, SMOKE_RADIUS, 3.8, false, 0.0)
			InkEffects.play(get_tree(), &"incense", zone.danger_center, Vector3.ZERO, SMOKE_RADIUS)
			on_remove(p)


func swing_censer(p: Person) -> bool:
	if not p.may_fight or p.cooldown > 0.0 or _smoke.size() >= 2 or p.band.host != null:
		return false
	if int(crowd.colony.sim.query_crowd(p.position, SMOKE_RADIUS).count) == 0:
		return false
	var zone := DangerZone.new()
	add_child(zone)
	zone.set_circle(p.position, SMOKE_RADIUS, SWING)
	zone.position = zone.danger_center
	zone.set_meta(&"enemy_rim", true)
	zone.activate()
	InkEffects.play(get_tree(), &"incense_trail", zone.position + Vector3.UP)
	_smoke[p] = zone
	p.state = Person.STRIKE
	p.velocity = Vector3.ZERO
	p.wait = SWING + 0.2
	p.cooldown = SWING + 3.0
	p.warned = SWING
	return true


func on_remove(p: Person) -> void:
	if _smoke.has(p):
		_smoke[p].retire()
		_smoke.erase(p)
