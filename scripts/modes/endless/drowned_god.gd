extends RefCounted
## The Drowned God. The street sinks into black water wherever the Lead Rat goes.
## An eye opens in it and looks for people. Limbs as thick as houses rise all
## round, slam along lines, sweep the street, and take houses down whole; small
## ones drag people under, and the paving opens under the thickest of the Crowd,
## swallows them one after the other and closes. Whoever the eye rests on puts on a robe, kneels, and
## walks into the water of their own accord. At the last its brow comes up under
## half the street, and it has three eyes. Surge brings every limb down at once,
## the way the Lead Rat is heading.

const Great := preload("res://scripts/modes/endless/great_limb.gd")
const Grabs := preload("res://scripts/modes/endless/grabs.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")
const FRAME := 1.0 / 12.0
const LIMBS := [3, 3, 4, 5, 5, 6]
const GIRTH := [0.58, 0.74, 0.92, 1.12, 1.32, 1.55]
const KING := 1.12              # one of them is the largest, and reads so
const LESSER := 0.64
## At its largest it takes half the page. The town stays the page.
const FLOOD := [5.5, 6.6, 7.7, 8.8, 9.7, 10.5]
const CULT := [0, 8, 12, 16, 20, 26]
const EYE := [1.9, 2.2, 2.5, 2.8, 3.1, 3.4]
const EYES := [1, 1, 1, 2, 2, 3]
const DRY := 2.3                # the ground the Lead Rat keeps
const SWARM := 3.1              # the most its swarm keeps
const SMALL := 4                # small limbs about at once, while it wakes
const UNDER := 9                # drawings to go under
const POOLS := 24
const SURGE_GAP := 2.6
const MOUTH := [3.3, 3.4, 3.5, 3.6, 3.7, 3.8]        # how wide the street opens under the Crowd
const MOUTH_GAP := [0.52, 0.5, 0.5, 0.66, 0.62, 0.58]
const MOUTH_REACH := 10.0
const DEEP := 0.62              # how far people sink in it
const SLOW := 0.45

var titan: Node
var arms: Node
var scene: Node
var lead: Node3D
var deep: Node
var limbs: Array[Great] = []
var eyes: Array[Dictionary] = []
var cult: Array[Dictionary] = []
var houses := 0
var drowned := 0
var _pools: Array[Dictionary] = []
var _wade := {}
var _last := -1
var _beat := 0.0
var _turn := 0
var _drag := 0.4
var _mouth_left := 1.5
var _gaze_left := 2.0
var _gaze := Vector3.INF
var _surge := 0.0
var _held_surge := false
var _rise_left := 0.0
var _wrapping := 0
var _slams := 0
var _row := 0
var _going: Array[Dictionary] = []
var _dry := PackedVector3Array([Vector3.ZERO, Vector3.ZERO])   # x, z, radius: the Lead Rat and its swarm
var _astray: Array[Vector3] = []
var _count_left := 0.0


func _init(owner: Node) -> void:
	titan = owner
	arms = titan.arms
	scene = titan.scene
	lead = titan.lead
	deep = arms.deep
	arms.tree_exiting.connect(_let_go)
	arms.grabs.most = SMALL
	if deep:
		deep.wet(scene)
	_pools.append({"at": lead.position, "r": 0.6, "want": FLOOD[0], "pace": 6.0})


func leave() -> void:
	arms.tree_exiting.disconnect(_let_go)
	for g in cult + _going:
		Grabs.free_person(g.who)
	for p in scene.crowd.people:
		if _wade.has(p.get_instance_id()) and not p.held:
			p.position.y = 0.0
	for great in limbs:
		if is_instance_valid(great.house) and great.house.has_meta("wrapped"):
			great.house.remove_meta("wrapped")
			if is_instance_valid(great.house.visual):
				great.house.visual.position = great._rest
				great.house.visual.rotation = great._turn
		great.end()
	_let_go()
	if deep:
		deep.flood(lead.position, PackedVector3Array(), PackedVector4Array(), PackedVector4Array(), PackedVector4Array())


## The limbs hold the god that holds them.
func _let_go() -> void:
	for great in limbs:
		great.owner = null
	limbs.clear()


func power() -> float:
	var partner: float = maxf(maxf(arms.effects.amount("lash"), arms.effects.amount("mortar")), maxf(arms.effects.amount("march"), arms.effects.amount("runner")))
	return 26.0 * maxf(1.0, arms.effects.amount("deep") + maxf(partner, arms.effects.amount("pox"))) * arms.scale_damage() * (1.0 + 0.1 * titan.stage)


func girth() -> float:
	return GIRTH[titan.stage] * (1.0 + 0.04 * (titan.girth() - 1.0))


func tick(delta: float, _strike: bool) -> void:
	_beat += delta
	_ground(delta)
	_flood(delta)
	_wading(delta)
	if deep:
		_bodies()
	_look(delta)
	_will(delta)
	for great in limbs:
		great.tick(delta, _beat)
	for i in range(limbs.size() - 1, -1, -1):
		if limbs[i].state == Great.GONE:
			limbs.remove_at(i)
	_mouth_left -= delta
	if _mouth_left <= 0.0:
		_mouth_left = float(MOUTH_GAP[titan.stage]) * arms.haste()
		for k in 1 + titan.stage / 3:
			_open_mouth()
	_drag -= delta
	if _drag <= 0.0:
		_drag = maxf(0.30, (0.95 - 0.13 * titan.stage) * arms.haste())
		for k in 1 + titan.stage / 3:
			_drag_under()
	_chant(delta)
	_go_under(delta)
	if deep:
		_draw(delta)


# ------------------------------------------------------------------ the water
## The ground its own rats keep: round the Lead Rat, and under the swarm at its heels.
func _ground(delta: float) -> void:
	_dry[0] = Vector3(lead.position.x, lead.position.z, DRY)
	_count_left -= delta
	if _count_left > 0.0:
		return
	_count_left = FRAME
	var near: Array[Vector3] = []
	var sum := Vector3.ZERO
	var rats: PackedVector3Array = scene._colony.sim.rat_positions(false)
	for p in rats:
		if p.distance_squared_to(lead.position) < 64.0:
			near.append(p)
			sum += p
	var want := Vector3(lead.position.x, lead.position.z, 0.0)
	if near.size() > 0:
		sum /= near.size()
		var spread := 0.0
		for p in near:
			spread += p.distance_squared_to(sum)
		want = Vector3(sum.x, sum.z, minf(SWARM, 0.7 + 1.35 * sqrt(spread / near.size())))
	_dry[1] = want if _dry[1].z == 0.0 else _dry[1].lerp(want, 0.4)
	# Whoever is off on its own draws a wake.
	_astray.clear()
	for k in mini(rats.size(), 48):
		var p := rats[k * maxi(1, rats.size() / 48)]
		if _astray.size() >= 8:
			break
		if in_water(p, 0.0) and _astray.all(func(q: Vector3) -> bool: return q.distance_to(p) > 1.2):
			_astray.append(p)


## Pools lie where the Lead Rat has been. They rise, and they drain behind it.
func _flood(delta: float) -> void:
	var want: float = FLOOD[titan.stage]
	var last: Dictionary = _pools[-1]
	if lead.position.distance_to(last.at) > 3.2:
		_pools.append({"at": lead.position, "r": maxf(1.0, want - 3.4), "want": want, "pace": 7.0})
	else:
		last.want = want
	for i in range(_pools.size() - 1, -1, -1):
		var pool := _pools[i]
		var far: float = lead.position.distance_to(pool.at)
		if pool.has("house"):
			if pool.has("till"):
				pool.till -= delta
			if far > 15.0 and not pool.has("till") or pool.get("till", 1.0) <= 0.0:
				pool.want = 0.0
				pool.pace = 4.0
		elif i < _pools.size() - 1:
			# What is behind the Lead Rat runs out into a tail.
			pool.want = maxf(0.0, want - far * 1.15) if i > _pools.size() - POOLS else 0.0
			pool.pace = 6.0
		pool.r = move_toward(pool.r, pool.want, delta * float(pool.pace))
		if pool.r <= 0.3 and pool.want <= 0.0:
			_pools.remove_at(i)


func in_water(pos: Vector3, margin := 0.4) -> bool:
	for d in _dry:
		if (pos.x - d.x) * (pos.x - d.x) + (pos.z - d.y) * (pos.z - d.y) < d.z * d.z:
			return false
	for pool in _pools:
		var r: float = pool.r - margin
		var off: Vector3 = pos - pool.at
		if r > 0.0 and off.x * off.x + off.z * off.z < r * r:
			return true
	return false


## The Crowd stands in it to the waist and cannot hurry. A third of it a frame.
func _wading(delta: float) -> void:
	if scene.crowd.death_queue and scene.crowd.death_queue.has_pending_retires():
		scene.crowd.death_queue.flush_retires()
	_turn = (_turn + 1) % 3
	var all: Array = scene.crowd.people
	for i in range(_turn, all.size(), 3):
		var p: Person = all[i]
		if p.held or p.state == Person.AWAY:
			continue
		if in_water(p.position):
			p.position.y = move_toward(p.position.y, -DEEP, delta * 3.0 * 3.0)
			p.position -= p.velocity * delta * 3.0 * SLOW
			_wade[p.get_instance_id()] = true
			continue
		if p.position.y < 0.0:
			p.position.y = move_toward(p.position.y, 0.0, delta * 3.0 * 3.0)
	for id: int in _wade.keys():
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		if p == null or p.state == Person.AWAY:
			if p != null:
				p.position.y = 0.0
			_wade.erase(id)


## The water keeps no bodies: whatever lies in it floats a moment and goes under.
func _bodies() -> void:
	var lists: Dictionary = scene.crowd.bodies._batches
	if lists.is_empty():
		return
	_row = (_row + 1) % (lists.size() * 4)
	var list: Array = lists.values()[_row / 4]
	for n in range(_row % 4, list.size(), 4):
		var body: RefCounted = list[n]
		if body.lies and body.until - body.age > 1.4 and in_water(body.xf.origin, 0.8):
			body.until = body.age + 0.4 + 0.9 * fposmod(body.seed, 1.0)
			body.going = 1.5


# ------------------------------------------------------------------ the eyes
func _eye_count() -> int:
	return EYES[titan.stage]


func _look(delta: float) -> void:
	_gaze_left -= delta
	if _gaze_left <= 0.0:
		_gaze_left = maxf(2.2, 4.6 - 0.45 * titan.stage)
		var p: Node3D = arms.any(lead.position, MOUTH_REACH)
		_gaze = p.global_position if p else lead.position + scene._colony.heading * 9.0
		_call()
	while eyes.size() < _eye_count():
		var first := eyes.is_empty()
		eyes.append({"at": _seat(eyes.size()), "size": EYE[0] if first else randf_range(1.5, 1.9), "open": 0.0, "want": 1.0, "blink": randf_range(1.0, 4.0), "look": Vector2.ZERO,
			"seed": randf(), "tilt": 0.0 if first else randf_range(-0.35, 0.35), "late": 0.4 + (0.0 if first else 0.16 * eyes.size()), "great": first, "under": 0.0})
	for i in eyes.size():
		var e := eyes[i]
		e.late -= delta
		if e.late > 0.0:
			continue
		if e.great:
			e.size = move_toward(e.size, EYE[titan.stage], delta * 0.8)
		var off: Vector3 = e.at - lead.position
		var lost := Vector2(off.x / 16.0, off.z / 10.5).length() > 1.0 or Vector2(off.x / (2.4 + float(e.size)), off.z / (2.2 + 0.72 * float(e.size))).length() < 1.0
		e.blink -= delta
		if e.under > 0.0:
			# Shut and sunk; it opens somewhere else.
			e.under -= delta
			if e.under <= 0.0:
				e.at = _seat(i)
				e.blink = randf_range(1.6, 4.5)
		elif lost and e.open <= 0.05:
			e.under = randf_range(0.2, 0.6)
		e.want = 0.0 if lost or e.under > 0.0 else 1.0
		if e.blink < 0.0:
			e.want = 0.0
			if e.blink < -0.17:
				e.blink = randf_range(1.8, 5.0)
		e.open = move_toward(e.open, e.want, delta * (7.0 if e.want < e.open else 3.2))
		var to := (_gaze if e.great or i % 3 else lead.position) - (e.at as Vector3)
		var aim := Vector2(to.x, to.z).limit_length(12.0) / 12.0
		# The eye moves in jerks, as eyes do.
		if aim.distance_to(e.look) > 0.16:
			e.look = e.look.move_toward(aim, delta * 5.0)


## Somewhere in the open and in the water that the page can see. The great eye
## keeps to the upper half of it; the rest stand all round.
func _seat(i: int) -> Vector3:
	var best := lead.position + Vector3(0, 0, -8)
	var best_cost := INF
	var size: float = EYE[titan.stage] if i == 0 else 2.2
	for attempt in 10:
		var at := lead.position
		if i == 0:
			var a := randf_range(-1.15, 1.15) + 0.5 * signf(scene._colony.heading.x)
			at += Vector3(sin(a) * 1.3, 0, -cos(a)) * (3.2 + size * 0.95 + randf() * 0.8)
		else:
			# One low on either side of the great one, in the water's own edge.
			var a := (0.5 if i == 1 else PI - 0.5) + randf_range(-0.45, 0.45)
			var wide: float = FLOOD[titan.stage]
			at += Vector3(cos(a) * wide * randf_range(0.72, 0.9), 0, sin(a) * wide * randf_range(0.6, 0.8))
		var cost := randf() * 0.5
		for probe: Vector3 in [Vector3.ZERO, Vector3(size * 0.7, 0, 0), Vector3(-size * 0.7, 0, 0), Vector3(0, 0, size * 0.5), Vector3(0, 0, -size * 0.4)]:
			cost += float(scene._colony.nav.is_blocked_xy(at.x + probe.x, at.z + probe.z))
		for j in eyes.size():
			if j != i and eyes[j].at.distance_to(at) < float(eyes[j].size) + size * 1.15:
				cost += 3.0
		for great in limbs:
			if great.limb and great.limb.root.distance_to(at) < size * 1.15 + great.limb.girth * 1.4:
				cost += 2.0
		if cost < best_cost:
			best_cost = cost
			best = at
	best.y = 0.0
	return best


# ------------------------------------------------------------------ those it calls
## Whoever stands where the eye rests is its own now.
func _call() -> void:
	var room: int = CULT[titan.stage] - cult.size()
	if room <= 0:
		return
	var taken := 0
	for p in arms.around(_gaze, 4.5):
		if taken >= mini(room, 3 + 2 * titan.stage):
			break
		if not (is_instance_valid(p) and p.is_in_group("crowd")):
			continue
		var one := p as Person
		if not Grabs.can_lift(one) or one.position.distance_to(lead.position) > MOUTH_REACH or one.state == Person.AWAY or one.position.distance_to(_gaze) > 4.5:
			continue
		Grabs.seize(one)
		one.held_pose = -1
		one.position.y = 0.0
		taken += 1
		cult.append({"who": one, "t": -0.08 * taken, "kneel": randf_range(1.8, 3.0), "at": one.position, "down": 0.0, "to": Vector3.INF})
	if taken and arms.figures:
		arms.InkEffects.play(scene.get_tree(), &"endless_litter", _gaze, Vector3.ZERO, 4.0)


func _chant(delta: float) -> void:
	for i in range(cult.size() - 1, -1, -1):
		var c := cult[i]
		var p: Person = c.who
		c.t += delta
		if not p.held:
			cult.remove_at(i)
			continue
		if float(c.t) < float(c.kneel):
			continue
		var goal: Vector3 = eyes[0].at if eyes.size() else lead.position
		var to: Vector3 = goal - c.at
		to.y = 0.0
		var gap := to.length()
		if gap > 26.0 or float(c.t) > 14.0:
			goal = c.at
			gap = 0.0
		else:
			c.at += to / maxf(gap, 0.01) * minf(gap, 2.6 * delta)
		if in_water(c.at, 0.2):
			c.down = move_toward(c.down, clampf(1.9 - gap * 0.26, 0.45, 2.3) if gap > 1.2 else 2.6, delta * 1.5)
		p.position = Vector3(c.at.x, 0.0, c.at.z)
		if gap < 1.6 and float(c.down) > 2.2 or gap <= 0.0:
			Grabs.drown(arms, p, "cult")
			drowned += 1
			# A willing one is worth three.
			titan.kills += 2
			if deep:
				deep.splash(c.at, 0.6, 0.9)
			cult.remove_at(i)


# ------------------------------------------------------------------ what the limbs do
func _will(delta: float) -> void:
	_surge = maxf(0.0, _surge - delta)
	_rise_left -= delta
	var held: bool = lead.surging and not lead.is_dead
	var all_down: bool = held and not _held_surge and _surge <= 0.0
	_held_surge = held
	if all_down:
		_surge = SURGE_GAP
	if limbs.size() < LIMBS[titan.stage] and _rise_left <= 0.0:
		_rise_left = 0.16
		_raise()
	var heading: Vector3 = scene._colony.surge_heading() if held else scene._colony.heading
	for great in limbs:
		if great.state == Great.HANG and great.limb.root.distance_to(lead.position) > 9.0 + great.reach() * 0.75:
			great.sink()
			continue
		if great.state != Great.HANG:
			continue
		if all_down:
			var far: Vector3 = lead.position + heading * (4.0 + great.reach() * 0.7) - great.limb.root
			great.slam(atan2(far.x, far.z))
			continue
		if great.wait > 0.0:
			continue
		great.wait = randf_range(0.2, 0.7) * maxf(0.45, 1.0 - 0.09 * titan.stage) * arms.haste()
		if titan.stage >= 1 and not great.king and _wrapping < 1 + titan.stage / 3 and limbs.size() <= LIMBS[titan.stage] and randf() < 0.18 and _take_house(great):
			continue
		# It goes where they stand thickest, of three it looks at.
		var target: Node3D = null
		var thickest := -1
		for look in 3:
			var one: Node3D = arms.any(great.limb.root, great.reach())
			var about: int = arms.around(one.global_position, 3.0).size() if one and one.global_position.distance_to(lead.position) <= MOUTH_REACH else -1
			if about > thickest:
				thickest = about
				target = one
		if target == null:
			# Nobody in its reach: it goes down, and comes up nearer to them.
			if arms.any(lead.position, MOUTH_REACH):
				great.sink()
			continue
		var to: Vector3 = target.global_position - great.limb.root
		var yaw := atan2(to.x, to.z)
		if titan.stage >= 1 and randf() < 0.5:
			great.sweep(yaw, 1.0 if randf() < 0.5 else -1.0)
		else:
			great.slam(yaw)


func _raise() -> void:
	var king := true
	for other in limbs:
		king = king and not other.king
	var g := girth() * (KING if king else LESSER)
	var length: float = 5.0 + g * 8.2
	var best := Vector3.INF
	var best_cost := INF
	for attempt in 12:
		var a := randf() * TAU
		var at: Vector3 = lead.position + Vector3(cos(a) * 1.25, 0, sin(a) * 0.95) * (3.8 + g * 1.4 + randf() * length * 0.22) + scene._colony.heading * 3.0
		if attempt % 2:
			# Its own length short of whoever it wants.
			var one: Node3D = arms.any(lead.position, MOUTH_REACH)
			if one and one.global_position.distance_to(lead.position) > 4.0:
				at = one.global_position.move_toward(lead.position, length * 0.65)
		at.y = 0.0
		if at.distance_to(lead.position) > MOUTH_REACH:
			continue
		var cost := randf() * 1.5
		if at.distance_to(lead.position) < 3.0 + g:
			cost += 4.0
		cost -= 0.12 * mini(40, arms.around(at.move_toward(at * 2.0 - lead.position, length * 0.6), 4.0).size())
		if scene._colony.nav.is_blocked_xy(at.x, at.z):
			cost += 4.0
		if not in_water(at, 0.6):
			cost += 1.5
		# It does not stand in its own eyes.
		for e in eyes:
			cost += 2.5 if at.distance_to(e.at) < float(e.size) * 1.15 + g * 1.4 else 0.0
		# Never between the page and the Lead Rat, where its whole length would hang over it.
		var off := at - lead.position
		if off.z > 0.5 and absf(off.x) < 4.0 + g * 1.5:
			cost += 3.0
		for other in limbs:
			cost += maxf(0.0, 2.0 - 0.35 * other.limb.root.distance_to(at)) if other.limb else 0.0
		if cost < best_cost:
			best_cost = cost
			best = at
	var out := best - lead.position
	var great := Great.new()
	great.owner = self
	great.king = king
	if great.rise(arms.limbs, best, atan2(out.x, out.z), g * (1.0 if king else randf_range(0.85, 1.1)), length * randf_range(0.9, 1.08)):
		great.wait = randf_range(0.2, 0.9)
		limbs.append(great)


## A limb, and its fellow from the other side, on the nearest house that stands.
func _take_house(great: Great) -> bool:
	var at: Vector3 = great.limb.root
	var cell: Vector2i = scene.coordinate_at(at)
	var best := {}
	var best_gap := MOUTH_REACH
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house == null or not is_instance_valid(house) or house.visual == null or house.has_meta("broken") or house.has_meta("wrapped") or not house.visual.visible \
						or scene.director.elapsed - float(house.get_meta("wrung", -100.0)) < 30.0:
					continue
				var gap: float = (lot.root as Node3D).global_position.distance_to(lead.position)
				if gap < best_gap:
					best_gap = gap
					best = lot
	if best.is_empty():
		return false
	best.house.set_meta("wrapped", true)
	_wrapping += 1
	# The one that hangs here goes under, and comes up at the house.
	if deep:
		deep.splash(at, great.limb.girth * 1.3, 2.0)
	great.limb.girth = clampf(great.limb.girth * 0.75, 0.52, 0.95)
	great.wrap(best, 1.0)
	var fellow := Great.new()
	fellow.owner = self
	if fellow.rise(arms.limbs, at, 0.0, great.limb.girth * 0.8, 10.0):
		fellow.wrap(best, -1.0)
		limbs.append(fellow)
	return true


# what a limb reports
func broke_out(great: Great) -> void:
	arms._sweep(great.limb.root, 1.2 + great.limb.girth * 1.6, power(), "deep", 0, 10.0)
	if arms.figures:
		deep.splash(great.limb.root, great.limb.girth * 1.5, 2.6 + great.limb.girth, 0.6)
		arms.InkEffects.play(scene.get_tree(), &"endless_litter", great.limb.root, Vector3.ZERO, 1.4 + great.limb.girth * 1.5)
		GameFeel.shake_camera(scene.get_tree(), 0.05 + 0.06 * great.limb.girth)


func struck(great: Great) -> void:
	_slams += 1
	_lane(great, 0.25, 0.55, true)
	if arms.figures:
		var g := great.limb.girth
		GameFeel.shake_camera(scene.get_tree(), 0.16 + 0.16 * g)
		GameFeel.hitstop(scene.get_tree(), 0.02 + 0.016 * g, 0.25, 1)


## The blow runs out along the limb over three drawings.
func shook(great: Great, k: int) -> void:
	if k == 1:
		_lane(great, 0.55, 0.85, true)
	elif k == 2:
		_lane(great, 0.80, 1.05, true)
	elif k == 3 and titan.signature():
		_lane(great, 0.90, 0.12, true)


func _lane(great: Great, from: float, to: float, mark: bool) -> void:
	var limb := great.limb
	var wide: float = (1.6 + limb.girth * 1.6) * arms.reach()
	var ahead := limb.towards()
	for k in 3:
		var s := lerpf(from, to, (k + 0.5) / 3.0)
		var at := limb.root + ahead * great.reach() * s
		arms._sweep(at, wide, power() * 2.2, "deep", 0, 9.0 + 4.0 * limb.girth)
		if mark and arms.figures and k == 1:
			arms.InkEffects.mark(scene.get_tree(), &"crack", at, limb.yaw, wide * 0.7, 3.0)
			arms.InkEffects.play(scene.get_tree(), &"endless_litter", at, Vector3.ZERO, wide * 1.15)
			if in_water(at):
				deep.splash(at + ahead.rotated(Vector3.UP, PI * 0.5) * wide * 0.6, 0.8 * wide, 1.5, 0.42)
				deep.splash(at - ahead.rotated(Vector3.UP, PI * 0.5) * wide * 0.6, 0.7 * wide, 1.3, 0.42)


func swept(great: Great, yaw: float, way: float) -> void:
	var limb := great.limb
	var ahead := Vector3(sin(yaw), 0, cos(yaw))
	var push := ahead.rotated(Vector3.UP, PI * 0.5 * way)
	for s: float in [0.35, 0.55, 0.75, 0.95, 1.12]:
		var at := limb.root + ahead * great.reach() * s
		# It carries them along in front of it.
		arms._sweep(at, (1.6 + limb.girth) * arms.reach(), power() * 0.85, "deep", 0, 8.0 + 3.0 * limb.girth)
		for p in arms.around(at + push * 0.8, 1.2 + limb.girth):
			if is_instance_valid(p) and p is Person and Grabs.can_lift(p) and p.position.distance_to(lead.position) <= MOUTH_REACH:
				var on: Vector3 = p.position + push * 0.55
				var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(on.x, on.z))
				p.position.x = flat.x
				p.position.z = flat.y


func gripped(great: Great) -> void:
	if arms.figures and great.side > 0.0:
		GameFeel.shake_camera(scene.get_tree(), 0.18)
		arms.InkEffects.play(scene.get_tree(), &"endless_collapse", great.house.visual.global_position, Vector3.ZERO, 3.0)


func pulled(great: Great) -> void:
	if great.side < 0.0:
		return
	var house: Node3D = great.house
	var middle: Vector3 = house.visual.global_position
	if not arms.houses.can_fell(house):
		# Wrung: whoever is in it is squeezed sick, and it is let go.
		arms.houses.batter(house)
		arms._sweep(Vector3(house.door_position.x, 0, house.door_position.z), 4.5, power() * 2.0, "deep", 0, 10.0)
		if arms.figures:
			arms.InkEffects.play(scene.get_tree(), &"endless_collapse", middle + Vector3.UP * 2.0, Vector3.ZERO, 3.0)
			GameFeel.shake_camera(scene.get_tree(), 0.25)
		return
	houses += 1
	arms.houses.drown(house)
	arms._sweep(Vector3(middle.x, 0, middle.z), 6.0, power() * 2.4, "deep", 0, 12.0)
	_pools.insert(0, {"at": Vector3(middle.x, 0, middle.z), "r": 1.0, "want": 4.2, "pace": 9.0, "house": true})
	if arms.figures:
		arms.InkEffects.play(scene.get_tree(), &"endless_collapse", middle, Vector3.ZERO, 4.0)
		arms.InkEffects.play(scene.get_tree(), &"endless_wave", Vector3(middle.x, 0, middle.z), Vector3.ZERO, 7.0)
		for k in 5:
			var a := TAU * k / 5 + 0.5
			deep.splash(Vector3(middle.x + cos(a) * 3.2, 0, middle.z + sin(a) * 2.6), 1.5, 2.6, 0.75)
		GameFeel.shake_camera(scene.get_tree(), 0.42)
		GameFeel.hitstop(scene.get_tree(), 0.05, 0.25, 1)


func swallowed(great: Great) -> void:
	_wrapping = maxi(0, _wrapping - 1)
	var middle: Vector3 = great.lot.root.global_position
	if is_instance_valid(great.house) and not great.house.has_meta("broken"):
		great.house.remove_meta("wrapped")
		great.house.set_meta("wrung", scene.director.elapsed)
	if arms.figures:
		if great.house.fallen:
			arms.houses._lie(great.house)
		deep.splash(middle, 2.2, 3.4, 0.7)


## The street opens where the Crowd stands thickest, as wide as a cart. Everyone on it
## goes under, one after the other, and it closes.
func _open_mouth() -> void:
	var at := Vector3.INF
	var thickest := 2
	for look in 8:
		var one: Node3D = arms.any(lead.position, MOUTH_REACH)
		if one == null or one.global_position.distance_to(lead.position) < 5.5:
			continue
		var about: int = arms.around(one.global_position, 2.0).size()
		if about < 3:
			continue
		# Where it is seen, before where it is not.
		about += 6 if one.global_position.distance_to(lead.position) < 17.0 else 0
		if about > thickest:
			thickest = about
			at = one.global_position
	if not at.is_finite():
		return
	at.y = 0.0
	var wide: float = MOUTH[titan.stage]
	if not in_water(at, 1.0):
		_pools.insert(0, {"at": at, "r": 0.4, "want": wide, "pace": 9.0, "house": true, "till": 1.1})
		if deep:
			deep.splash(at, 1.3, 2.4, 0.6)
			arms.InkEffects.play(scene.get_tree(), &"endless_litter", at, Vector3.ZERO, wide)
	_pull(arms.around(at, wide), at, wide, 20 + 3 * titan.stage)


func _pull(all: Array, at: Vector3, wide: float, most: int) -> void:
	var k := 0
	for p: Variant in all:
		if k >= most or _going.size() >= 120:
			return
		if not is_instance_valid(p) or not p.is_in_group("townsfolk") or p.position.distance_to(lead.position) > MOUTH_REACH or p.get_node("Infection").is_dead() or p.position.distance_to(at) > wide:
			continue
		if not p is Person or not Grabs.can_lift(p):
			arms._hit(p, power(), "deep", 0)
			k += 1
			continue
		Grabs.seize(p)
		p.held_pose = Figures.RUN
		# One after the other, as whatever it is goes along under them.
		_going.append({"who": p, "t": -k / 18.0, "at": p.position, "drawing": -1})
		k += 1


func _drag_under() -> void:
	var p: Node3D = null
	for attempt in 4:
		var one: Node3D = arms.any(lead.position, MOUTH_REACH)
		if one and not (one.is_in_group("crowd") and one.held):
			p = one
			break
	if p == null:
		return
	var at := p.global_position
	var wet := in_water(at)
	if wet and p is Person and Grabs.can_lift(p):
		# What has them by the foot is not seen.
		_pull(arms.around(at, 2.6), at, 2.6, 3 + titan.stage)
		if deep:
			deep.splash(at, 0.55, 1.0, 0.4)
	else:
		arms.grabs.reach_for(p, at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 1.2, power() * 0.5, 0.40 + 0.03 * titan.stage, "deep", wet)


## Straight down, arms up, over nine drawings. Twice they come up again a little.
func _go_under(delta: float) -> void:
	for i in range(_going.size() - 1, -1, -1):
		var g := _going[i]
		var p: Person = g.who
		g.t += delta
		var now := int(float(g.t) * 12.0)
		if not p.held:
			_going.remove_at(i)
			continue
		if now == int(g.drawing) or g.t < 0.0:
			continue
		g.drawing = now
		if now >= UNDER:
			if deep:
				deep.splash(g.at, 0.45, 0.7, 0.35)
			Grabs.drown(arms, p, "deep")
			drowned += 1
			_going.remove_at(i)
			continue
		var down: float = [-0.5, -0.9, -0.75, -1.05, -1.3, -1.15, -1.5, -1.9, -2.3][now]
		p.position = Vector3(g.at.x, 0.0, g.at.z)
		p.held_pose = Figures.RUN + now % 6
		var turn := Basis(Vector3.RIGHT, -0.35) * Basis(Vector3.BACK, 0.16 * (1.0 if now % 2 else -1.0)) * Basis(Vector3.UP, p.yaw)
		p.held_xf = Transform3D(turn.scaled(Vector3.ONE * p.size), Vector3(g.at.x, down, g.at.z))


# ------------------------------------------------------------------ as drawn
func _draw(_delta: float) -> void:
	for k in limbs.size():
		var great := limbs[k]
		if great.limb and great.state != Great.WRAP:
			if not in_water(great.limb.root, 1.0):
				var wide := great.limb.girth * 1.75
				deep.place("hole", Transform3D(Basis(Vector3.UP, k * 1.3).scaled(Vector3(wide, 0.8 + 0.5 * great.limb.girth, wide)), great.limb.root))
			deep.ring(great.limb.root, great.limb.girth * 1.28, arms.clock, k)
	var seen := PackedVector4Array()
	for e in eyes:
		if e.late > 0.0 or e.under > 0.0:
			continue
		var open: float = [0.0, 0.18, 0.45, 0.8, 1.0][clampi(int(ceilf(float(e.open) * 4.0 - 0.01)), 0, 4)]
		var look := Vector2(snappedf(e.look.x, 0.12), snappedf(-e.look.y, 0.16))
		deep.eye(e.at, e.size, open, look, e.seed, e.tilt)
		if open > 0.1:
			seen.append(Vector4(e.at.x, e.at.z, float(e.size) * 0.62, e.tilt))
	var pools := PackedVector4Array()
	for i in _pools.size():
		var pool := _pools[i]
		if i < _pools.size() - 14 and not pool.has("house") or pools.size() >= 24:
			continue
		pools.append(Vector4(pool.at.x, pool.at.z, pool.r, 0))
	for e in eyes:
		if pools.size() < 28 and e.late <= 0.0 and e.under <= 0.0:
			pools.append(Vector4(e.at.x, e.at.z, float(e.size) * 1.15 * float(e.open) + 0.4, 0))
	var life := PackedVector4Array()
	for great in limbs:
		if great.limb:
			life.append(Vector4(great.limb.root.x, great.limb.root.z, great.limb.girth * 3.4, 0))
	# Whatever else is in it, and is not of the Crowd, stirs a wide pale wake.
	for boss: Variant in scene.crowd.bosses:
		if is_instance_valid(boss) and life.size() < 12 and in_water(boss.position):
			life.append(Vector4(boss.position.x, boss.position.z, 3.0, 0))
	for p in _astray:
		life.append(Vector4(p.x, p.z, 1.5, 0))
	for c in cult:
		if life.size() < 26:
			life.append(Vector4(c.at.x, c.at.z, 1.4, 0))
	for id: int in _wade:
		if life.size() >= 32:
			break
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		if p != null and p.position.y < -0.3:
			life.append(Vector4(p.position.x, p.position.z, 1.3, 0))
	deep.flood(lead.position, _dry, pools, seen, life)
	var t := floori(arms.clock * 12.0)
	for k in cult.size():
		var c := cult[k]
		if float(c.t) < 0.0:
			continue
		var goal: Vector3 = eyes[0].at if eyes.size() else lead.position
		var to: Vector3 = goal - c.at
		var pose := 0
		var hop := 0.0
		if float(c.t) < float(c.kneel):
			# They bow and rise together, three drawings down and three up.
			pose = 1 if posmod(t / 4, 3) == 1 else 0
		else:
			pose = 2 + posmod(t / 3 + k, 2)
			hop = 0.10 * float(posmod(t / 3 + k, 2))
		var grow: float = [0.5, 0.9, 1.12, 1.0][mini(3, int(float(c.t) * 12.0))]
		var turn := Basis(Vector3.RIGHT, -0.42) * Basis(Vector3.UP, clampf(atan2(to.x, to.z), -PI, PI))
		deep.place("cult%d" % pose, Transform3D(turn.scaled(Vector3.ONE * 1.22 * grow), Vector3(c.at.x, hop - float(c.down), c.at.z)))
