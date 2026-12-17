extends RefCounted
## The Perks that live off the infected. Dirty Lancet sprays. Saint Anthony's Fire
## makes the sick dance till they burn. Dead Carts come for the bodies, and the
## mourners come for the carts. A Quarantine boards a house up until it bursts.

const Meshes := preload("res://scripts/modes/endless/pox_meshes.gd")
const BURNING := 26
const BURN := 4.0
const FULL := 14                # bodies a cart holds
const CARTS := 3
const BOARDED := 6.0
const QUARANTINES := 3


class Cart extends RefCounted:
	var at := Vector3.ZERO
	var yaw := 0.0
	var load := 0
	var born := 0.0
	var tip := -1.0
	var goal := Vector3.ZERO
	var rest := 0.0


var arms: Node
var scene: Node
var lead: Node3D
var burning := {}               # person -> seconds alight
var carts: Array[Cart] = []
var boarded: Array[Dictionary] = []
var bites := 0
var _burn_left := 0.0
var _cart_left := 1.0
var _board_left := 3.0
var _lure_left := 0.0


func _init(owner: Node) -> void:
	arms = owner
	scene = owner.scene
	lead = owner.lead
	var f: Node = arms.figures
	if f:
		for i in 3:
			f.add_pool("fire%d" % i, Meshes.cached("fire%d" % i, func() -> ArrayMesh: return Meshes.fire(f, i)), BURNING + 12)
		f.add_pool("cart", Meshes.cached("cart", func() -> ArrayMesh: return Meshes.cart(f)), CARTS)
		f.add_pool("boards", Meshes.cached("boards", func() -> ArrayMesh: return Meshes.boards(f)), QUARANTINES * 2)


func on_bite(target: Node3D) -> void:
	if not arms.effects.amount("lancet") or arms.depth > 0:
		return
	bites += 1
	if bites % 8:
		return
	var at := target.global_position
	arms.depth = 1
	arms.effects.pulse(at, 3.0, 12.0 * minf(8.0, arms.scale_damage()), 2.0)
	arms.depth = 0
	arms.pox.spurt(at, 0.6)
	for s in arms.pox.sores:
		if s.house == null and s.age > s.ripe * 0.5 and s.at.distance_squared_to(at) < 9.0:
			arms.pox.burst(s)
			break


func on_death(pos: Vector3) -> void:
	for cart in carts:
		if cart.tip < 0.0 and cart.load < FULL and cart.at.distance_squared_to(pos) < 11.0 * 11.0:
			cart.load += 1
			break


func tick(delta: float) -> void:
	if arms.effects.amount("fire"):
		_fire(delta)
	if arms.effects.amount("carts") or carts.size():
		_carts(delta)
	if arms.effects.amount("quarantine") or boarded.size():
		_quarantine(delta)


# ------------------------------------------------------------------ Saint Anthony's Fire
func _fire(delta: float) -> void:
	_burn_left -= delta
	var strike := _burn_left <= 0.0
	if strike:
		_burn_left = 0.25
		for attempt in 48:
			if arms.prey.is_empty() or burning.size() >= BURNING:
				break
			_light(arms.prey[randi() % arms.prey.size()], 6.0)
	var power: float = 5.0 * arms.scale_damage() * arms.effects.amount("fire")
	for id: int in burning.keys():
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		var inf: InfectionComponent = p.get_node("Infection") if p != null else null
		if inf == null or inf.is_dead() or float(burning[id]) > BURN * arms.lasting() or not inf.is_infected():
			if p != null:
				p.position.y = 0.0
			burning.erase(id)
			continue
		burning[id] += delta
		# They cannot stop dancing.
		var beat := floorf(arms.clock * 6.0) + id % 7
		p.velocity = Vector3(cos(beat * 1.3), 0, sin(beat * 1.3)) * 2.6
		p.position.y = 0.35 * absf(sin(beat * PI * 0.5))
		if strike:
			arms._hit(p, power, "fire", 1)
			var spread := 0
			for q in arms.around(p.position, 2.2):
				if spread >= 3 or not is_instance_valid(q) or q == p or q.global_position.distance_squared_to(p.position) > 2.2 * 2.2:
					continue
				spread += 1
				q.get_node("Infection").catch_plague(2.0, 5.0)
				if randf() < 0.2:
					_light(q, 3.0)
	if arms.figures:
		var t := floorf(arms.clock * 12.0)
		for id: int in burning:
			if is_instance_id_valid(id):
				var p: Node3D = instance_from_id(id)
				var grow := clampf(float(burning[id]) * 4.0, 0.3, 1.0)
				arms.figures.place("fire%d" % posmod(int(t / 2.0) + id, 3), Transform3D((Basis(Vector3.RIGHT, -0.45) * Basis(Vector3.BACK, 0.2 * sin(t * 1.1 + id))).scaled(Vector3(1.25, 1.35, 1.25) * grow), p.global_position + Vector3(0, 0.25, -0.1)))


func _light(p: Variant, least: float) -> void:
	if is_instance_valid(p) and p.is_in_group("crowd") and burning.size() < BURNING and not burning.has(p.get_instance_id()):
		var inf: InfectionComponent = p.get_node("Infection")
		if not inf.is_dead() and inf.is_infected() and inf.value >= least:
			burning[p.get_instance_id()] = 0.0


# ------------------------------------------------------------------ Dead Carts
func _carts(delta: float) -> void:
	_cart_left -= delta
	if _cart_left <= 0.0 and carts.size() < mini(CARTS, int(arms.effects.amount("carts"))) + arms.more():
		_cart_left = 7.0
		var cart := Cart.new()
		var out := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 15.0
		var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(lead.position.x + out.x, lead.position.z + out.z))
		cart.at = Vector3(flat.x, 0, flat.y)
		cart.goal = cart.at
		cart.yaw = randf() * TAU
		carts.append(cart)
		if carts.size() == 1:
			arms.sync_death_queue()
	_lure_left -= delta
	var lure := _lure_left <= 0.0
	if lure:
		_lure_left = 0.1
	for i in range(carts.size() - 1, -1, -1):
		var cart := carts[i]
		cart.born += delta
		if cart.tip >= 0.0:
			cart.tip += delta
			if cart.tip > 0.9:
				carts.remove_at(i)
				_cart_left = maxf(_cart_left, 2.5)
				if carts.is_empty():
					arms.sync_death_queue()
				continue
		else:
			_drive(cart, delta)
			if lure:
				_mourn(cart)
			if cart.load >= FULL:
				_tip(cart)
		if cart.at.distance_squared_to(lead.position) > 42.0 * 42.0:
			carts.remove_at(i)
			_cart_left = minf(_cart_left, 0.5)
			continue
		if arms.figures:
			_draw_cart(cart)


## It goes where people are thickest round the Lead Rat, at a walk.
func _drive(cart: Cart, delta: float) -> void:
	cart.rest -= delta
	var off := cart.goal - cart.at
	off.y = 0.0
	if off.length() < 1.5 or cart.rest <= 0.0:
		cart.rest = 3.0
		var p: Node3D = arms.any(lead.position, 16.0)
		cart.goal = p.global_position if p else lead.position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
		return
	var dir := off.normalized()
	cart.yaw = lerp_angle(cart.yaw, atan2(-dir.x, -dir.z), 1.0 - exp(-4.0 * delta))
	var step := Vector3(-sin(cart.yaw), 0, -cos(cart.yaw)) * (3.6 + 0.6 * float(cart.at.distance_to(lead.position) > 14.0) * 5.0) * delta
	var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(cart.at.x + step.x, cart.at.z + step.z))
	cart.at = Vector3(flat.x, 0, flat.y)


## The bereaved run after it, and stand round it in the miasma.
func _mourn(cart: Cart) -> void:
	var budget := 26
	for p in arms.around(cart.at, 9.0):
		budget -= 1
		if budget < 0:
			return
		if not is_instance_valid(p) or not p.is_in_group("crowd"):
			continue
		var off: Vector3 = cart.at - p.position
		off.y = 0.0
		var far := off.length()
		if far > 9.0:
			continue
		if far > 2.2:
			p.velocity = off / far * 3.4
		else:
			p.velocity = Vector3.ZERO
		if far < 4.0 and randf() < 0.3:
			arms.depth = 1
			p.get_node("Infection").catch_plague(1.5, 2.5 + cart.load * 0.3)
			arms.depth = 0


func _tip(cart: Cart) -> void:
	cart.tip = 0.0
	var power: float = 70.0 * arms.scale_damage() * arms.effects.amount("carts")
	arms._sweep(cart.at, 5.2 * arms.reach(), power, "cart", 1, 9.0)
	arms.effects.birth(4, cart.at)
	for k in 5:
		if arms.effects.amount("pox"):
			arms.pox.sow(cart.at + Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 5.0) * randf_range(2.0, 4.5))
	arms.burst(cart.at, 1.5, 7, true, "rag")
	arms.pox.spurt(cart.at, 1.3)
	if arms.figures:
		arms.InkEffects.play(arms.get_tree(), &"endless_rupture", cart.at, Vector3.ZERO, 5.0)
		GameFeel.shake_camera(arms.get_tree(), 0.2)


func _draw_cart(cart: Cart) -> void:
	var f: Node = arms.figures
	var t := floorf(arms.clock * 12.0)
	var jolt := 0.10 * absf(sin(t * 0.9))
	var turn := Basis(Vector3.UP, cart.yaw)
	var lean := Basis.IDENTITY
	var up := jolt
	if cart.tip >= 0.0:
		var u := floorf(minf(1.0, cart.tip / 0.35) * 4.0) / 4.0
		lean = Basis(Vector3.RIGHT, 1.05 * u)
		up += 0.5 * u
	f.place("cart", Transform3D(turn * lean * Basis(Vector3.BACK, 0.05 * sin(t * 0.9)), cart.at + Vector3.UP * up))
	var forward := turn * Vector3.FORWARD
	# One of the Black Mother's young leads it, lurching ahead and turned partly the
	# way it goes; the dead are still laid in the back sewn in their sheets.
	var way := clampf(wrapf(atan2(forward.x, forward.z), -PI, PI), -1.0, 1.0)
	f.draw_young(cart.at + forward * 4.2, way, int(t) + 3, 0.95)
	if cart.tip < 0.0:
		# What it has so far, laid crossways.
		for k in mini(8, int(cart.load * 8.0 / FULL + 0.5)):
			var row := k / 4
			var spot := cart.at + turn * Vector3(-0.95 + 0.14 * (k % 3), 1.35 + 0.48 * row + up, 1.4 - 0.85 * (k % 4) - 0.3 * row)
			f.place("bundle", Transform3D((turn * Basis(Vector3.UP, 0.2 * sin(k * 3.0)) * Basis(Vector3.BACK, -PI * 0.5)).scaled(Vector3.ONE * 0.78), spot))


# ------------------------------------------------------------------ Quarantine
func unboard() -> void:
	for b in boarded:
		if is_instance_valid(b.house):
			b.house.remove_meta("boarded")
			if is_instance_valid(b.house.visual):
				b.house.visual.rotation.z = 0.0
	boarded.clear()


func _quarantine(delta: float) -> void:
	_board_left -= delta
	if _board_left <= 0.0:
		_board_left = 9.0 / maxf(1.0, arms.effects.amount("quarantine"))
		if boarded.size() < QUARANTINES + arms.more():
			_board()
	for i in range(boarded.size() - 1, -1, -1):
		var b := boarded[i]
		var house: Variant = b.house
		if not is_instance_valid(house) or house.visual == null or house.has_meta("rammed") or house.has_meta("broken"):
			if is_instance_valid(house) and house.visual:
				house.visual.rotation.z = 0.0
			boarded.remove_at(i)
			continue
		b.t += delta
		if float(b.t) >= BOARDED:
			boarded.remove_at(i)
			_break_out(house)
			continue
		# It knocks, then it heaves.
		var u := float(b.t) / BOARDED
		var t := floorf(arms.clock * 12.0)
		house.visual.rotation.z = 0.045 * u * sin(t * 2.3) * float(posmod(int(t), 12) < 3 + 9.0 * u)
		if arms.figures:
			var top: Vector3 = house.visual.global_transform * (house._roof_base + Vector3(0, house._roof_rise * 0.62, house._roof_depth * 0.26))
			var slope := atan2(house._roof_rise, house._roof_depth * 0.5)
			var stamp := 1.0 if float(b.t) > 0.2 else 1.6 - 3.0 * floorf(float(b.t) * 12.0) / 12.0
			arms.figures.place("boards", Transform3D((house.visual.global_transform.basis.orthonormalized() * Basis(Vector3.RIGHT, slope)).scaled(Vector3.ONE * stamp), top + Vector3.UP * 0.25))


func _board() -> void:
	var best: Node3D
	var best_gap := 22.0 * 22.0
	var cell: Vector2i = scene.coordinate_at(lead.position)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house == null or not is_instance_valid(house) or house.visual == null or house.has_meta("rammed") or house.has_meta("broken") or house.has_meta("bubo") or house.has_meta("boarded") \
						or scene.director.elapsed - float(house.get_meta("freed", -100.0)) < 40.0:
					continue
				var gap: float = lot.root.global_position.distance_squared_to(lead.position)
				if gap < best_gap and gap > 25.0:
					best_gap = gap
					best = house
	if best == null:
		return
	best.set_meta("boarded", true)
	boarded.append({"house": best, "t": 0.0})
	for person in best.living_occupants():
		person.get_node("Infection").catch_plague(12.0, 30.0)


func _break_out(house: Node3D) -> void:
	house.visual.rotation.z = 0.0
	house.remove_meta("boarded")
	var door: Vector3 = house.door_position
	var inside := 0
	for person in house.living_occupants():
		inside += 1
		person.get_node("Infection").bite(1000.0, 0.0)
	# The door goes, and the house with it if its foundations were gnawed.
	arms.houses.break_house(house, true)
	house.set_meta("freed", scene.director.elapsed)
	arms.effects.birth(6 + 2 * inside, door)
	var power: float = 40.0 * arms.scale_damage() * arms.effects.amount("quarantine")
	arms._sweep(door, 6.0 * arms.reach(), power, "quarantine", 1, 10.0)
	for k in 4:
		arms._launch("pup", door, power, 1)
	if arms.effects.amount("pox"):
		for k in 4:
			arms.pox.sow(door + Vector3(randf_range(-3, 3), 0, randf_range(0, 4)))
	if arms.figures:
		arms.burst(door, 1.4, 8, false)
		arms.InkEffects.play(arms.get_tree(), &"endless_rupture", door, Vector3.ZERO, 5.0)
		GameFeel.shake_camera(arms.get_tree(), 0.2)
