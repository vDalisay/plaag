extends RefCounted
## The Living Tide. The whole Colony rears into one breaking wave: width, height
## and reach come from how many rats there are, and every one of them is in it. It
## gathers before the Lead Rat, rolls down the street with the Crowd on its face,
## breaks, and runs back into the swarm. Surge throws it: at once, farther and the
## way the Lead Rat is heading.

const Figures := preload("res://scripts/modes/endless/tide_figures.gd")
const CRESTS := [1, 1, 2, 2, 3, 3]
const SHARES := [Vector2(1, 1), Vector2(0.70, 1), Vector2(0.62, 0.85)]    # of the rats
const SIZES := [[1.0], [1.0, 0.62], [1.0, 0.63, 0.45]]
const FOLLOWS := 0.62           # seconds between two crests
const GATHER := 0.85
const BREAK := 0.46
const LIES := 0.22
const BACK := 0.95
const CLEAR := 3.2              # paper kept before the Lead Rat
const CARRIED := 36             # people on its face at once
const RIDERS := 7               # of them drawn on it
const BROKEN := 320             # it can break over at once
const SLICE := 96               # rats sent where they broke, in one frame
const LEAPS := 12               # knots of rats airborne beyond the lip
const GREAT := 1.28

var titan: Node
var arms: Node
var scene: Node
var lead: Node3D
var page: Figures
var t := -1.0                   # seconds into this one, or none
var wait := 0.4
var thrown := false             # by Surge
var tides := 0
var gather := GATHER
var at := Vector3.ZERO          # the Lead Rat as it set off
var heading := Vector3.FORWARD
var width := 0.0
var height := 0.0
var reach := 0.0
var speed := 0.0
var crests: Array[Dictionary] = []
var _held := false
var _drawn := -1
var _carried := {}
var _crushed: Array = []        # [person, power]
var _homing := PackedInt32Array() # same roster for the leading breaker and its followers
var _bite_left := 0.0
var _house_left := 0.0
var _rumble := 0.0
var _leaps: Array[Dictionary] = []
var _lip_ids := PackedInt32Array()
var _off_lip := {}
var _next_leaper := 0
var _share := Vector2.ONE


func _init(owner: Node) -> void:
	titan = owner
	arms = titan.arms
	scene = titan.scene
	lead = titan.lead
	if arms.figures:
		page = Figures.new()
		arms.figures.add_child(page)
		page.setup()
	scene.director.round_ended.connect(func(_reason): _put_away())


func mass() -> float:
	return scene._colony.adult_count + 0.6 * scene._colony.pup_count


func power() -> float:
	return 60.0 * maxf(1.0, arms.effects.amount("press")) * arms.scale_damage() * (1.0 + 0.0022 * mass()) * (1.0 + 0.12 * titan.stage)


## Six metres wide with the first thirty rats and as wide as any street with all.
func _measure() -> void:
	var n := maxf(8.0, mass())
	var swell: float = (1.0 + 0.05 * titan.stage) * lerpf(1.0, arms.reach(), 0.5)
	var great: bool = titan.stage >= 2 and tides % (4 if titan.stage < 4 else 3) == 0
	width = (2.4 + 0.84 * sqrt(n)) * swell * (1.12 if great else 1.0)
	height = (0.72 + 0.52 * pow(n, 0.335)) * swell * (GREAT if great else 1.0)
	reach = (8.0 + 0.46 * sqrt(n)) * swell * (1.25 if thrown else 0.85)
	speed = 10.5 + 0.22 * reach + (5.0 if thrown else 0.0)


func rearing() -> bool:
	return t >= 0.0


func tick(delta: float, strike: bool) -> void:
	var pressed: bool = lead.surging and not _held
	_held = lead.surging
	wait -= delta
	if t >= 0.0 and scene._colony.sim.rat_count() == 0:
		_put_away()
		wait = 0.25
	if t < 0.0:
		if pressed or wait <= 0.0:
			_rear(pressed)
	elif pressed and not thrown and crests[0].phase in ["roll", "gather"]:
		_throw()
	elif pressed and crests.all(func(c: Dictionary): return c.phase == "back" and c.home < 0) and wait < 2.0:
		_rear(true)
	if t >= 0.0:
		_roll_on(delta, strike)
	_settle(delta)
	_crush()
	_send_home()
	_land_leapers(delta)
	if page:
		_draw()


func _rear(by_surge: bool) -> void:
	_lip_ids = scene._colony.sim.rat_ids()
	if _lip_ids.is_empty():
		wait = 0.25
		return
	_next_leaper = 0
	_off_lip.clear()
	tides += 1
	t = 0.0
	thrown = by_surge
	gather = 0.42 if by_surge else GATHER
	at = lead.position
	heading = scene._colony.surge_heading() if by_surge else _thickest()
	_measure()
	var sizes: Array = SIZES[CRESTS[titan.stage] - 1]
	if titan.signature():
		# The page has room for three moving ranks. At full size strengthen
		# the two following ranks instead of taking more rats off the crest.
		sizes = SIZES[sizes.size()] if sizes.size() < 3 else [1.0, 0.78, 0.62]
	_share = SHARES[sizes.size() - 1]
	crests.clear()
	for k in sizes.size():
		crests.append({"size": sizes[k], "wait": FOLLOWS * k, "front": 0.0, "phase": "gather", "t": 0.0, "up": 0.0, "curl": 0.0, "flat": 0.0, "m": 0.0, "hit": {}, "home": -1, "wash": 0.0})
	wait = maxf(1.6, 4.6 * arms.haste() - 0.25 * titan.stage)
	_homing.clear()


## Surge takes over one that had set off by itself.
func _throw() -> void:
	thrown = true
	var lead_crest := crests[0]
	var front := at + heading * float(lead_crest.front)
	heading = scene._colony.surge_heading()
	if lead_crest.phase == "roll":
		at = front - heading * float(lead_crest.front)
	if lead_crest.phase == "gather":
		gather = minf(gather, float(lead_crest.t) + 0.2)
	_measure()


## Where the Crowd is thickest, the way the Lead Rat is heading for choice.
func _thickest() -> Vector3:
	var ahead: Vector3 = scene._colony.heading
	ahead.y = 0.0
	ahead = ahead.normalized() if ahead.length_squared() > 0.01 else Vector3.FORWARD
	var score := PackedFloat32Array()
	score.resize(8)
	for p in arms.prey:
		if is_instance_valid(p):
			var off: Vector3 = p.global_position - lead.position
			if off.length_squared() < 26.0 * 26.0:
				score[posmod(roundi((atan2(-off.x, -off.z) - atan2(-ahead.x, -ahead.z)) / (TAU / 8.0)), 8)] += 1.0
	var best := 0
	var most := -1.0
	for k in 8:
		var worth := (score[k] + 0.5 * (score[posmod(k - 1, 8)] + score[(k + 1) % 8])) * (1.0 + 0.45 * cos(TAU * k / 8.0)) + 0.01 * cos(TAU * k / 8.0)
		if worth > most:
			most = worth
			best = k
	return ahead.rotated(Vector3.UP, TAU * best / 8.0)


func side() -> Vector3:
	return Vector3(-heading.z, 0, heading.x)


func _tall(c: Dictionary) -> float:
	return height * float(c.size)


func _wide(c: Dictionary) -> float:
	return width * float(c.size)


## The foot of its back: how far behind the crest it begins.
func _back(c: Dictionary) -> float:
	return 0.48 * _tall(c) + 0.6


func _roll_on(delta: float, strike: bool) -> void:
	t += delta
	var over := true
	for k in crests.size():
		var c := crests[k]
		if t < float(c.wait):
			over = false
			continue
		c.t += delta
		var start := CLEAR + _back(c)
		match c.phase:
			"gather":
				var q := minf(1.0, float(c.t) / gather)
				if k == 0:
					at = lead.position
				c.front = start
				c.m = smoothstep(0.0, 0.75, q)
				c.up = smoothstep(0.25, 1.0, q) * (1.0 + 0.12 * sin(PI * q))
				c.curl = lerpf(0.0, 0.42, smoothstep(0.5, 1.0, q))
				if strike and k == 0:
					# The Colony runs through the feet of the Crowd to rear up.
					arms._sweep(lead.position.lerp(at + heading * start, q), 3.0 + _wide(c) * 0.46, power() * 0.75, "tide", 0)
				if q >= 1.0:
					c.phase = "roll"
					c.t = 0.0
					if page:
						GameFeel.shake_camera(scene.get_tree(), 0.10 + 0.02 * height)
			"roll":
				c.front += speed * delta
				c.up = 1.0
				c.curl = lerpf(0.42, 0.84, smoothstep(0.0, reach, float(c.front) - start))
				_carry_front(c, delta)
				if strike:
					_leap(c)
				if float(c.front) - start >= reach:
					c.phase = "break"
					c.t = 0.0
			"break":
				var q := minf(1.0, float(c.t) / BREAK)
				if strike and q < 0.6:
					_leap(c)
				c.front += speed * delta * (1.0 - q) * 0.8
				c.curl = lerpf(0.84, 1.0, minf(1.0, q * 3.0))
				var was: float = c.flat
				c.flat = pow(clampf((q - 0.22) / 0.62, 0.0, 1.0), 2.2)
				if c.flat < 0.5:
					_carry_front(c, delta)
				if was < 0.5 and c.flat >= 0.5:
					_break_over(c, k)
				if q >= 1.0:
					c.phase = "lie"
					c.t = 0.0
			"lie":
				if c.t >= LIES:
					c.phase = "back"
					c.t = 0.0
			"back":
				c.m = maxf(0.0, 1.0 - float(c.t) / BACK)
				c.up = maxf(0.2, 1.0 - float(c.t) / BACK)
				if strike:
					var home := lead.position.lerp(at + heading * float(c.front), float(c.m))
					arms._sweep(home, 2.5 + _wide(c) * 0.48, power(), "tide", 0)
		if strike and k == 0 and c.phase in ["gather", "back"]:
			_bite_on_foot()
		over = over and c.phase == "back" and float(c.m) <= 0.0 and c.home < 0
	if over:
		_put_away()


func leave() -> void:
	_put_away()
	_crushed.clear()
	_leaps.clear()
	crests.clear()
	_held = false


func _put_away() -> void:
	t = -1.0
	_homing.clear()
	for id: int in _carried:
		if is_instance_id_valid(id):
			instance_from_id(id).position.y = 0.0
	_carried.clear()
	if page and page.visible:
		page.hide()
		var colony: Colony = scene._colony
		colony.show_swarm(true)


## Files still on the ground bite where the Colony actually runs. A new
## sample each beat keeps the cost the same in a Colony of a thousand.
func _bite_on_foot() -> void:
	var rats: PackedVector3Array = scene._colony.sim.rat_positions(false)
	if rats.is_empty():
		return
	var count := mini(8, rats.size())
	var first := posmod(floori(arms.clock * 11.0) * 17, rats.size())
	var p0 := power()
	for file in count:
		var foot := rats[(first + file * rats.size() / count) % rats.size()]
		arms._sweep(foot, 2.4, p0, "tide", 0)


## Distance across the crest and ahead of its bowed lip, in world units.
func _stand(off: Vector3, crosswise: Vector3, bow: float) -> Vector2:
	var across := off.dot(crosswise)
	return Vector2(across, off.dot(heading) + across * across * bow)


## The falling lip still advances through people until it hits the paving.
func _carry_front(c: Dictionary, delta: float) -> void:
	c.wash += delta
	if c.wash >= 1.0 / 24.0:
		_wash(c, c.wash)
		c.wash = 0.0


## Whoever it reaches rides its face, and against a wall it heaps them up.
func _wash(c: Dictionary, delta: float) -> void:
	var tall := _tall(c)
	var wide := _wide(c)
	var front := at + heading * float(c.front)
	var crosswise := side()
	var bow := 0.52 / wide
	var taken := 0
	_bite_left -= delta
	var bites := _bite_left <= 0.0
	if bites:
		_bite_left = 0.16
	arms.blast_at = front - heading * 3.0
	arms.blast_force = 6.0
	var p0 := power()
	for p in arms.around(front, wide * 0.5 + 1.5 + tall * 0.5):
		if taken >= CARRIED:
			break
		if not is_instance_valid(p):
			continue
		var s := _stand(p.position - front, crosswise, bow)
		if absf(s.x) > wide * 0.5 or s.y < -1.8 or s.y > 0.8 + 1.1 * tall:
			continue
		var fresh: bool = not c.hit.has(p.get_instance_id())
		var rides: bool = (p.is_in_group("crowd") or p.is_in_group("prey")) and not p.get("held")
		if fresh and arms.hits < arms.HIT_BUDGET:
			c.hit[p.get_instance_id()] = true
			arms._hit(p, minf(32.0, p0 * 0.3) if rides else p0, "tide", 0)
			if not is_instance_valid(p):
				continue
		if not rides or p.get_node("Infection").is_dead():
			continue
		var id: int = p.get_instance_id()
		if not _carried.has(id) and _carried.size() >= CARRIED:
			continue
		taken += 1
		var luck := fposmod(id * 0.618034, 1.0)
		var goal: Vector3 = p.position + heading * speed * delta * (1.0 if s.y > 0.2 + luck * 1.1 * tall else 1.6)
		goal += crosswise * sin(arms.clock * 5.0 + luck * TAU) * delta * 1.4
		var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(goal.x, goal.z))
		var pinned := Vector2(goal.x, goal.z).distance_squared_to(flat) > 0.02
		p.position.x = flat.x
		p.position.z = flat.y
		var top := 0.4 + luck * (1.9 if pinned else 0.95 * tall)
		p.position.y = move_toward(p.position.y, top, delta * (5.0 + tall))
		_carried[id] = arms.clock
		if pinned and bites:
			arms._hit(p, p0 * 0.5, "tide", 0)
	arms.blast_force = 0.0
	_house_left -= delta
	if _house_left <= 0.0:
		_house_left = 0.12
		_houses(c)
	_rumble -= delta
	if page and _rumble <= 0.0:
		_rumble = 0.14
		GameFeel.shake_camera(scene.get_tree(), 0.03 + 0.012 * tall)
		# What it drags along at the foot.
		var off := randf_range(-0.45, 0.45) * wide
		arms.InkEffects.run_dust_at(scene.get_tree(), front + side() * off + heading * 1.2, -heading, 1.4)


func _houses(c: Dictionary) -> void:
	var front := at + heading * float(c.front)
	var wide := _wide(c)
	var crosswise := side()
	var bow := 0.52 / wide
	var cell: Vector2i = scene.coordinate_at(front)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house == null or not is_instance_valid(house):
					continue
				var s := _stand((lot.root as Node3D).global_position - front, crosswise, bow)
				if absf(s.x) < wide * 0.5 - 1.0 and absf(s.y) < 2.0:
					arms.houses.break_house(house, true)


## It comes down.
func _break_over(c: Dictionary, k: int) -> void:
	var tall := _tall(c)
	var wide := _wide(c)
	var front := at + heading * float(c.front)
	var p0 := power() * 2.2 * (1.3 if thrown else 1.0)
	var crosswise := side()
	var bow := 0.52 / wide
	arms.blast_at = front - heading * 2.0
	for p in arms.around(front + heading * tall * 0.6, wide * 0.5 + tall):
		if _crushed.size() >= BROKEN:
			break
		if is_instance_valid(p):
			var s := _stand(p.position - front, crosswise, bow)
			if absf(s.x) < wide * 0.52 and s.y > -1.2 * tall and s.y < 2.0 * tall + 0.8:
				_crushed.append([p, p0])
	for n in maxi(1, roundi(wide / 9.0)):
		var spot := front + heading * tall * 0.9 + side() * ((n + 0.5) / maxi(1, roundi(wide / 9.0)) - 0.5) * wide
		scene.crowd.siege.struck(spot, 4.5 + tall * 0.4, p0)
	# Every rat that was in it is now where it broke.
	if k == 0:
		_homing = scene._colony.sim.rat_ids()
	c.home = 0 if not _homing.is_empty() else -1
	if not page:
		return
	GameFeel.hitstop(scene.get_tree(), 0.03 + 0.005 * tall, 0.2, 1)
	GameFeel.shake_camera(scene.get_tree(), minf(0.55, 0.16 + 0.06 * tall))
	var marks := clampi(roundi(wide / 6.0), 1, 5)
	for n in marks:
		var spot := front + heading * tall * 1.3 + side() * ((n + 0.5) / marks - 0.5) * wide * 0.9
		arms.InkEffects.play(scene.get_tree(), &"endless_crater", spot, Vector3.ZERO, 2.4 + tall * 0.5)
		if n % 2 == 0:
			arms.InkEffects.mark(scene.get_tree(), &"crack", spot, randf() * TAU, 1.2 + tall * 0.3, 2.6)


func _crush() -> void:
	arms.blast_force = 9.0 + height
	for i in mini(_crushed.size(), arms.HIT_BUDGET):
		if arms.hits >= arms.HIT_BUDGET:
			break
		var row: Array = _crushed.pop_back()
		if is_instance_valid(row[0]):
			arms._hit(row[0], row[1], "tide_break", 0)
	arms.blast_force = 0.0


## Knots of rats clear the lip and land feet first among the people beyond it.
## Their landing places are fixed when they spring.
func _leap(c: Dictionary) -> void:
	var wide := _wide(c)
	var tall := _tall(c)
	var front := at + heading * float(c.front)
	var files := clampi(3 + floori(wide / 8.0), 3, 6)
	var airborne := 0
	for leap in _leaps:
		airborne += int(not leap.landed)
	var room := mini(LEAPS - airborne, 2 * LEAPS - _leaps.size())
	for i in mini(files, room):
		if _next_leaper >= _lip_ids.size():
			break
		var foot := front + side() * ((i + 0.5) / files - 0.5) * wide
		var target: Node3D = arms.any(foot, 15.0 + tall * 1.3)
		if target == null:
			continue
		var land := target.global_position
		land.y = 0.0
		var id := _lip_ids[_next_leaper]
		_next_leaper += 1
		if not scene._colony.sim.has_rat(id):
			continue
		_off_lip[id] = true
		_leaps.append({"id": id, "landed": false, "from": foot + Vector3.UP * tall, "to": land, "t": 0.0,
			"life": 0.30 + 0.014 * foot.distance_to(land), "height": tall, "power": power()})


func _land_leapers(delta: float) -> void:
	var sim: ColonySim = scene._colony.sim
	for i in range(_leaps.size() - 1, -1, -1):
		var leap := _leaps[i]
		if not sim.has_rat(leap.id):
			_leaps.remove_at(i)
			continue
		leap.t += delta
		if leap.landed:
			if leap.t >= leap.life + 0.42:
				arms._sweep(sim.rat_position(leap.id), 2.8, leap.power, "tide", 0)
				_leaps.remove_at(i)
		elif leap.t >= leap.life:
			var radius := 3.3 + 0.67 * float(leap.height)
			var bites: int = arms._sweep(leap.to, radius, leap.power, "tide_break", 0, 6.0)
			var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(leap.to.x, leap.to.z))
			sim.set_rat_position(leap.id, Vector3(flat.x, 0.0, flat.y))
			leap.landed = true
			if bites > 0 and page and i == 0:
				arms.InkEffects.run_dust_at(scene.get_tree(), leap.to, -heading, 1.25)
		elif page and (Settings.effects_level > 0 or i % 2 == 0):
			var q := floorf(float(leap.t) / float(leap.life) * 7.0) / 7.0
			var dir: Vector3 = leap.to - leap.from
			var p := (leap.from as Vector3).lerp(leap.to, q)
			p.y += sin(PI * q) * (1.0 + 0.45 * float(leap.height))
			arms.figures.draw_body("rat", p, atan2(-dir.x, -dir.z), 0.0, 1.5 + 0.13 * float(leap.height), 0.6 - q)


## The rats that broke there run home from there.
func _send_home() -> void:
	if _homing.is_empty() or crests.is_empty():
		return
	var sim: ColonySim = scene._colony.sim
	var budget := SLICE
	for k in crests.size():
		var c := crests[k]
		if c.home < 0:
			continue
		var end := mini(_homing.size(), int(c.home) + budget)
		var wide := _wide(c)
		var tall := _tall(c)
		var back := _back(c)
		var crosswise := side() * wide
		var front := at + heading * float(c.front)
		for i in range(c.home, end):
			var w := fposmod(0.5 + i * 0.5497004779, 1.0)
			if (0 if w < _share.x else (1 if w < _share.y else 2)) != k or _off_lip.has(_homing[i]) or not sim.has_rat(_homing[i]):
				continue
			var u := fposmod(0.5 + i * 0.8191725134, 1.0)
			var v := fposmod(0.5 + i * 0.6710436067, 1.0)
			var a := absf(2.0 * u - 1.0)
			var spot := front + heading * (lerpf(-back, 1.6 * tall, v) - a * a * 0.13 * wide) + crosswise * (u - 0.5)
			var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(spot.x, spot.z))
			sim.set_rat_position(_homing[i], Vector3(flat.x, 0.0, flat.y))
		budget -= end - int(c.home)
		c.home = -1 if end == _homing.size() else end
		if budget == 0:
			break


## Those it has let go of come down.
func _settle(delta: float) -> void:
	for id: int in _carried.keys():
		if arms.clock - float(_carried[id]) < 0.08:
			continue
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		if p == null or p.position.y <= 0.02:
			if p != null:
				p.position.y = 0.0
				# A wall may have stopped this rider before the crest broke.
				# He still takes the fall when he reaches the paving.
				if not p.get_node("Infection").is_dead() and _crushed.size() < BROKEN:
					_crushed.append([p, power() * 1.8])
			_carried.erase(id)
			continue
		p.position.y = maxf(0.0, p.position.y - delta * 8.0)


## The silhouette is carved at twelve poses a second. Only the return and the
## gathering need fresh positions from the native Colony.
func _draw() -> void:
	if not page.ready_to_print() or t < 0.0:
		return
	_riders()
	var drawing := floori(arms.clock * 12.0)
	var fresh := not page.visible
	if not fresh and drawing == _drawn:
		return
	var colony: Node = scene._colony
	if fresh:
		page.show()
		# The native sim keeps moving and biting. Only the Tide needs its
		# positions while it is printed; skip the hidden GPU uploads.
		colony.show_swarm(false)
	if fresh or crests.any(func(c: Dictionary): return c.m < 1.0):
		page.rats(colony.sim.rat_positions(false), colony.sim.rat_positions(true))
	_drawn = drawing
	page.draw(at, heading, crests, width, height, _share, drawing / 12.0, UiKit.reduce_motion())


## A few of those it carries are seen on it: heads and arms over the back of the lip.
func _riders() -> void:
	var shown := 0
	for id: int in _carried:
		if shown >= (RIDERS if Settings.effects_level > 0 else RIDERS / 2):
			return
		if not is_instance_id_valid(id):
			continue
		var xf := page.berth((instance_from_id(id) as Node3D).position, id)
		if xf.origin.is_finite():
			arms.figures.place("carried", xf)
			shown += 1
