extends RefCounted
## Locusts. A black cloud comes in over the edge of the page, goes wherever the
## Crowd is thickest, and eats the living and the thatch over the rest of them.

const Meshes := preload("res://scripts/modes/endless/calamity_meshes.gd")
const EVERY := 30.0
const STAYS := 11.0
const SWARM := 190
const ROOFS := 26
const PACE := 6.5
const CLEAR := 1.9              # round the Lead Rat

var all: Node
var them: RefCounted
var left := 4.0
var stay := -1.0                # left of this visit
var at := Vector3.ZERO
var goal := Vector3.ZERO
var leave := Vector3.ZERO
var look := 0.0
var nibble := 0.0
var strip := 0.0
var eaten := 0
var _roofs: Array[Dictionary] = []
var _clock := 0.0
var _heading := Vector3.RIGHT


func _init(owner: RefCounted) -> void:
	them = owner
	all = owner.arms


func cut(ink: Node) -> void:
	for k in 2:
		them.figures.add("locust%d" % k, Meshes.cached("locust%d" % k, func() -> ArrayMesh: return Meshes.locust(ink, k)), SWARM)
	if not them.figures.pools.has("shade"):
		them.figures.add("shade", Meshes.cached("shade", func() -> ArrayMesh: return Meshes.shade(ink)), 6)
	them.figures.add("bare", Meshes.cached("bare", func() -> ArrayMesh: return Meshes.bare_roof(ink)), ROOFS)


func size(stacks: int) -> float:
	return 3.4 + 0.8 * stacks


func tick(delta: float, stacks: int) -> void:
	_clock += delta
	left -= delta
	if left <= 0.0 and stay <= 0.0:
		left = EVERY
		stay = STAYS + 3.0 * stacks
		var side := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		at = all.lead.position + side * 27.0
		leave = -side
		goal = all.lead.position
	if stay > -4.0 and (stay > 0.0 or _visible()):
		stay -= delta
		_fly(delta, stacks)
		if them.figures:
			_draw(stacks)
	elif stay <= -4.0:
		stay = -99.0
	if them.figures:
		_draw_roofs(delta)


func _visible() -> bool:
	return at.distance_to(all.lead.position) < 34.0


func _fly(delta: float, stacks: int) -> void:
	look -= delta
	if stay <= 0.0:
		goal = at + leave * 20.0
	elif look <= 0.0:
		look = 1.1
		goal = them.thick(13.0)
	var to := goal - at
	to.y = 0.0
	if to.length() > 0.4:
		_heading = _heading.slerp(to.normalized(), 1.0 - exp(-3.0 * delta)).normalized() if absf(_heading.dot(to.normalized())) < 0.999 else to.normalized()
	at += to.limit_length(PACE * delta * (1.8 if stay <= 0.0 or to.length() > 14.0 else 1.0))
	if stay <= 0.0:
		return
	var wide := size(stacks)
	nibble -= delta
	if nibble <= 0.0:
		nibble = 0.25
		all._sweep(at, wide * all.reach(), (9.0 + 9.0 * stacks) * all.scale_damage(), "locust", 0, 2.0)
	strip -= delta
	if strip <= 0.0:
		strip = 0.3
		for row: Array in them.houses(at, wide + 2.0):
			var house: Node3D = row[1]
			for person in house.living_occupants():
				person.get_node("Infection").bite(14.0 * stacks * all.scale_damage(), 0.2)
			if house.has_meta("stripped"):
				continue
			house.set_meta("stripped", true)
			eaten += 1
			if _roofs.size() >= ROOFS:
				_roofs.pop_front()
			_roofs.append({"lot": row[0], "house": house, "t": 0.0})
			if all.figures:
				all.InkEffects.play(all.get_tree(), &"endless_litter", (row[0].root as Node3D).global_position + Vector3.UP * 3.0, Vector3.ZERO, 6.0)
			break


## Three drawings of the straw going, then rafters for as long as the house stands.
func _draw_roofs(delta: float) -> void:
	for i in range(_roofs.size() - 1, -1, -1):
		var r := _roofs[i]
		var house: Variant = r.house
		if not is_instance_valid(house) or house.visual == null:
			_roofs.remove_at(i)
			continue
		r.t += delta
		if house.has_meta("broken") or not house.visual.visible or r.lot.get("cut", false) or house.visual.scale.y < 0.98:
			continue
		var root: Node3D = r.lot.root
		var box: Array = r.lot.boxes[1]
		var foot: float = box[0].y - box[1].y
		# The chimney stands 0.6 over the ridge in half of them; the slope stops short of it.
		var rise: float = house._roof_rise if house._roof_rise > 0.1 else box[1].y * 2.0
		var grow: float = [0.35, 0.65, 0.88, 1.0][mini(3, int(float(r.t) * 6.0))]
		var basis := root.global_transform.basis.orthonormalized()
		var middle: Vector3 = root.global_transform * Vector3(0, 0, 0) + basis * Vector3(box[0].x, 0.0, box[0].z)
		them.figures.place("bare", Transform3D(basis.scaled_local(Vector3(box[1].x * 0.93 * grow, rise, box[1].z)), Vector3(middle.x, root.global_position.y + foot + 0.16, middle.z)))


func _draw(stacks: int) -> void:
	var t := floorf(_clock * 12.0) / 12.0
	var wide := size(stacks)
	var count := mini(SWARM, 70 + 45 * stacks)
	them.figures.place("shade", Transform3D(Basis(Vector3.UP, 0.5 * t).scaled_local(Vector3(wide * 1.05, 1, wide * 0.8)), at + Vector3.UP * 0.15))
	for k in count:
		# Three lobes that turn through one another, each insect on its own ring.
		var u := fposmod(k * 0.618034, 1.0)
		var v := fposmod(k * 0.754878, 1.0)
		var lobe := k % 3
		var turn := t * (0.9 + 0.3 * lobe) * (1.0 if lobe != 1 else -1.0)
		var core := Vector3(cos(turn + lobe * 2.1), 0, sin(turn + lobe * 2.1)) * wide * 0.45
		var spin := t * (2.6 + 2.4 * v) * (1.0 if k % 2 else -1.0) + u * TAU
		var r := wide * (0.10 + 0.78 * pow(v, 0.7))
		var p := at + core + Vector3(cos(spin) * r, 0, sin(spin) * r * 0.8)
		p.y = 0.7 + 3.4 * u * (1.0 - 0.4 * v) + 0.5 * sin(t * 5.0 + k)
		# A few hang back along the way it came.
		if k % 9 == 0:
			p -= _heading * wide * (0.6 + 1.2 * v)
		# They part round the Lead Rat, as the page sees it.
		var off := Vector2(p.x - all.lead.position.x, p.z - all.lead.position.z - (p.y - 0.3) * 0.532)
		if off.length() < CLEAR:
			off = off.normalized() * CLEAR - off if off.length() > 0.05 else Vector2(CLEAR, 0)
			p += Vector3(off.x, 0, off.y)
		var along := Vector3(-sin(spin), 0.0, cos(spin) * 0.8) * (1.0 if k % 2 else -1.0)
		# Mostly the way it flies, a little the way they all go.
		along += _heading * 0.7
		var turn_on_page := atan2(-along.z, along.x) + 0.25 * sin(k * 3.0 + t * 6.0)
		var s := 0.60 + 0.45 * u
		them.figures.place("locust%d" % posmod(int(t * 12.0) + k, 2), Transform3D(Meshes.facing(turn_on_page).scaled_local(Vector3.ONE * s), p))
