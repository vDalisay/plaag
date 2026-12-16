extends Node3D
## What the Church's four have in common: who walks with them, what may be bitten,
## how holy light takes rats (never more than a share of the Colony), how they
## come along the streets, and what flies off them when they break.

signal fallen

const Feast := preload("res://scripts/modes/endless/bosses/feast.gd")
var feast: Feast

const Impact := preload("res://scripts/game/impact.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Shrug := preload("res://scripts/modes/endless/bosses/shrug.gd")
const GreatBlow := preload("res://scripts/modes/endless/church/great_blow.gd")
# Scale legacy distances at their source. A sealed Square itself stays fixed.
const MARK := 1.5
const SIZE := 1.35
const LEAN := 0.42
const FAR := 44.0               # it is not outrun: it comes round another street
const ZONES := 40


class Holy extends RefCounted:
	# Both fights use the same patches, dimensions and clocks. The sealed fight
	# still owns its Shield, casualty ceiling, threat predictions and ledger.
	const SUN := Vector2(18.0, 0.6)
	const STAKE := 0.78
	const ARC := Vector2(14.0, PI / 6.0)
	const DEPTH := 1.4
	const SPEED := 9.0
	const STEP := 0.35
	var kind: String
	var at: Vector3
	var axis: Vector3
	var patches: Array[Light.Patch] = []
	var directions: Array[Vector3] = []
	var warn := 1.8
	var burn := 1.0
	var t := 0.0
	var next_hit := 0.0

	func _init(light: Light, name: String, origin: Vector3, aim: Vector3) -> void:
		kind = name
		at = Vector3(origin.x, 0, origin.z)
		axis = Vector3(aim.x, 0, aim.z).normalized()
		if axis.is_zero_approx():
			axis = Vector3.RIGHT
		match kind:
			"sunburst":
				for i in 12:
					var d := axis.rotated(Vector3.UP, TAU * i / 12)
					directions.append(d)
					patches.append(light.open_holy(Light.LANE, at, d, SUN).cut())
			"stakes":
				burn = 3.0
				for i in 10:
					var d := axis.rotated(Vector3.UP, TAU * i / 10)
					directions.append(d)
					patches.append(light.open_holy(Light.ROUND, at + d * 7.0, d, Vector2(STAKE, 0)).cut())
			"arcs":
				warn = 0.65
				burn = (ARC.x - DEPTH) / SPEED + 2.0 * STEP
				# One warning for the shared path. Reveal each band on its own beat.
				for i in 3:
					var p := light.open_holy(Light.CONE, at, axis, ARC).cut()
					p.hole(0.0)
					if i and p.node:
						p.node.hide()
					patches.append(p)

	func radius(time: float) -> float:
		return lerpf(7.0, 2.0, clampf(time / burn, 0.0, 1.0))

	## The Auto-da-fé's stakes where its circles stand (beta 4): cold while it is warned,
	## then burning, their fire flickering through three drawings (inquisitor_meshes.gd
	## `stake`). Nothing for the other kinds.
	func draw_stakes(cast: Node, clock: float) -> void:
		if kind != "stakes":
			return
		var lit := t >= warn
		for i in patches.size():
			var p := patches[i]
			if p.gone or p.dying >= 0.0:
				continue
			var f := posmod(floori(clock * 8.0) + i, 3) if lit else 3
			cast.place("inq_stake%d" % f, Transform3D(Basis(Vector3.RIGHT, -0.42), p.at))

	func advance(time: float) -> void:
		t = time
		for i in patches.size():
			var p := patches[i]
			if p.dying >= 0.0:
				continue
			var age := time - warn
			if kind == "arcs":
				age -= STEP * i
				if age < 0.0 and i:
					continue
			if age < 0.0:
				p.warn(time / warn)
				continue
			if p.mode == Light.WARN:
				if p.node:
					p.node.show()
				p.burn()
			if kind == "stakes":
				p.put(at + directions[i] * radius(age))
			elif kind == "arcs":
				var inner := age * SPEED
				if inner > ARC.x - DEPTH:
					p.close()
				else:
					p.put(at, axis, Vector2(inner + DEPTH, ARC.y))
					p.hole(inner)

	func hits(p: Vector3, ahead := 0.0) -> bool:
		var age := t - warn
		if age + ahead < 0.0 or age > burn:
			return false
		var q := Vector3(p.x - at.x, 0, p.z - at.z)
		match kind:
			"sunburst":
				for d in directions:
					var along := q.dot(d)
					if along >= 0.0 and along <= SUN.x and absf(q.x * d.z - q.z * d.x) <= SUN.y:
						return true
			"stakes":
				var inner := radius(age + ahead)
				var outer := radius(age)
				for d in directions:
					var r := clampf(q.dot(d), inner, outer)
					if q.distance_squared_to(d * r) <= STAKE * STAKE:
						return true
			"arcs":
				var r := q.length()
				if r > ARC.x or q.dot(axis) < r * cos(ARC.y):
					return false
				for i in 3:
					var inner := (age - i * STEP) * SPEED
					if inner <= ARC.x - DEPTH and inner + ahead * SPEED >= 0.0 and r >= inner and r <= inner + ahead * SPEED + DEPTH:
						return true
		return false


var holy: Array[Holy] = []


static func bell_scale(since: float) -> Vector3:
	if since >= 0.2 or UiKit.reduce_motion():
		return Vector3.ONE
	return Vector3.ONE * lerpf(1.25, 1.0, smoothstep(0.06, 0.2, since))


func cast_holy(kind: String, origin: Vector3, aim: Vector3) -> void:
	holy.append(Holy.new(light, kind, origin, aim))


func _step_holy(delta: float) -> void:
	for i in range(holy.size() - 1, -1, -1):
		var h := holy[i]
		var strike := h.t < h.warn
		h.advance(h.t + delta)
		if h.t < h.warn:
			continue
		if strike and h.kind != "arcs":
			impact(h.at, 0.45)
		if h.t >= h.next_hit:
			h.next_hit = h.t + (0.05 if h.kind == "arcs" else 0.1)
			game.squares.fell(game, h.hits, h.at, 19.0)
			sear_rats(h.hits, 1.0 if h.kind == "stakes" else 0.75, 0.9)
		if h.t >= h.warn + h.burn:
			for p in h.patches:
				p.close()
			holy.remove_at(i)


func _clear_holy() -> void:
	for h in holy:
		for p in h.patches:
			p.close()
	holy.clear()


## Somebody on foot, who can be bitten.
class Soul extends Node3D:
	var infection := InfectionComponent.new()
	var role := ""
	var hood := "cowl"
	var yaw := 0.0
	var post := Vector3.ZERO        # where he belongs, in the train's own frame
	var t := 0.0
	var swung := -9.0
	var dead := -1.0
	var fling := Vector3.ZERO
	var spin := 0.0
	var moving := false
	var size := SIZE

	func _init(what: String, cap: float, hood_kind := "cowl") -> void:
		role = what
		hood = hood_kind
		infection.name = "Infection"
		infection.flash_ms = InfectionComponent.STRUCK_MS
		infection.cleanse_rate = 1.5
		infection.gain_cap = cap
		add_child(infection)
		add_to_group("townsfolk")

	## World-space point directly above this figure's leaned head so numbers
	## never sit inside tall Church bosses or followers.
	func number_anchor(_height: float) -> Vector3:
		match role:
			"inquisitor":
				var h := 2.45 * size
				return global_position + Vector3(0.0, h * cos(LEAN), -h * sin(LEAN))
			"ringer":
				return global_position + Vector3(0.0, 5.2 * cos(0.62), -5.2 * sin(0.62))
			"archangel":
				return global_position + Vector3(0.0, 6.2, -3.2)
			"link":
				return global_position + Vector3.UP * 1.4
			"face":
				# A Cherub's face set down (cherub_sealed.gd): just over the face itself.
				return (post if post != Vector3.ZERO else global_position) + Vector3.UP * 1.1
			"cherub":
				var c := 3.6 * size
				return global_position + Vector3(0.0, c * cos(LEAN), -c * sin(LEAN))
			"forsworn":
				var f := 9.6 * size
				return global_position + Vector3(0.0, f * cos(LEAN), -f * sin(LEAN))
			"seal", "rope", "eye":
				# The Forsworn's tasks (forsworn_sealed.gd): just over where each lies.
				return (post if post != Vector3.ZERO else global_position) + Vector3.UP * 1.1
		var tall := 2.6 * size
		return global_position + Vector3(0.0, tall * cos(LEAN), -tall * sin(LEAN))


var raid := preload("res://scripts/modes/endless/bosses/ward.gd").new()
var shrug := Shrug.new()
var great: GreatBlow = null
var church: Node
var defence := preload("res://scripts/modes/endless/defence.gd").new()
var game: Node
var crowd: Node
var colony: Node
var lead: Node3D
var cast: Node
var light: Light
var dice := RandomNumberGenerator.new()
var pilgrimage := 0
var heading := Vector3.BACK
var clock := 0.0
var over := false               # beaten, and still falling
var done := false               # nothing left to draw
var souls: Array[Soul] = []
var taken := 0                  # rats its light has had
var _zones: Array[DangerZone] = []
var _zone_count := 0
var _lead_rest := 0.0
var _sear_t := 0.0


func setup(owner_church: Node, at: Vector3) -> void:
	church = owner_church
	game = church.game
	crowd = game.crowd
	colony = game._colony
	lead = game._rat
	cast = church.cast
	light = church.light
	pilgrimage = church.pilgrimages
	position = at
	dice.seed = int(game.world_seed) + 7919 * (church.arrived + 1)
	var off := lead.global_position - at
	off.y = 0.0
	if off.length_squared() > 0.1:
		heading = off.normalized()
	# Some sealed fights snap to the nearest navigable point in begin().
	# Strike the actual landing before the old field can shift that point.
	game.squares.crush(game, position, SIZE)
	begin()
	if position != at:
		game.squares.crush(game, position, SIZE)


# for each of the four
func begin() -> void:
	pass


func raid_open() -> bool:
	return false


func raid_meter() -> InfectionComponent:
	return null


func raid_pose(_warded: bool) -> void:
	hush()


func raid_resume() -> void:
	pass


func step(_delta: float) -> void:
	pass


func draw() -> void:
	pass


## Where somebody who knows it would run to now (the dev bot asks).
func bait() -> Vector3:
	return position


## Where it burns.
func burns(_p: Vector3) -> bool:
	for h in holy:
		if h.hits(_p):
			return true
	return false


## What it has warned of and not done yet comes to nothing.
func hush() -> void:
	_clear_holy()
	shrug.cancel()
	if great != null:
		great.cancel()


func init_great_blow(usual_lead_damage: float) -> void:
	great = GreatBlow.new()
	great.setup(self, usual_lead_damage)


func begin_shrug(is_sealed := false, size_scale := -1.0, on_done := Callable()) -> bool:
	if over:
		return false
	shrug.start(game, self, self, is_sealed, size_scale, on_done)
	return shrug.active


func lost(_s: Soul) -> void:
	pass


func tick(delta: float) -> void:
	clock += delta
	_lead_rest = maxf(0.0, _lead_rest - delta)
	_zone_count = 0
	for s in souls:
		s.t += delta
		if s.dead >= 0.0:
			_tumble(s, delta)
	for i in range(souls.size() - 1, -1, -1):
		if souls[i].dead > 14.0:
			souls[i].queue_free()
			souls.remove_at(i)
	if not holy.is_empty():
		_step_holy(delta)
	if over or not raid.tick(delta):
		if not over:
			defence.step(delta, colony, position, lead.global_position, attack_reach())
			shrug.tick(delta)
			if great != null:
				great.sync_timers(delta)
		var before := position
		step(delta)
		if not over and before != position:
			game.squares.crush(game, position, SIZE)
		if over and is_instance_valid(feast):
			var at := feast_at()
			feast.global_position = Vector3(at.x, 0.0, at.z)
		if not over:
			raid.tune(raid_open())
	elif great != null:
		# A Ward or its exhausted window holds the foe: a blow it was winding up comes to nothing.
		if great.active() and has_method("_end_great"):
			call("_end_great")
		great.sync_timers(delta)
	for i in _zones.size():
		if i >= _zone_count and _zones[i].is_active():
			_zones[i].remove_from_group(DangerZone.GROUP)


## Quicker and harder each time the Church comes back.
func haste() -> float:
	return 1.0 + 0.14 * pilgrimage


# ------------------------------------------------------------------ the people
func add_soul(role: String, cap: float, hood := "cowl", at := Vector3.INF) -> Soul:
	var health_mult := 1.0
	if game != null:
		var hm: Variant = game.get("area_health_mult")
		if (hm is float or hm is int) and float(hm) > 0.0:
			health_mult = float(hm)
	var s := Soul.new(role, cap / (1.0 + 0.12 * pilgrimage) / health_mult, hood)
	souls.append(s)
	s.top_level = true
	add_child(s)
	s.global_position = position if at == Vector3.INF else at
	s.yaw = atan2(heading.x, heading.z)
	s.infection.died.connect(_soul_died.bind(s), CONNECT_ONE_SHOT)
	s.t = dice.randf()
	return s


func _soul_died(s: Soul) -> void:
	s.dead = 0.0
	s.remove_from_group("townsfolk")
	var away := s.global_position - lead.global_position
	away.y = 0.0
	s.fling = away.normalized() * dice.randf_range(2.0, 5.0) + Vector3.UP * dice.randf_range(4.0, 6.5)
	s.spin = dice.randf_range(-7.0, 7.0)
	if crowd.in_sight(s.global_position, 2.0):
		InkEffects.play(get_tree(), &"rat_splat", s.global_position, Vector3.ZERO, 1.4)
	lost(s)


func _tumble(s: Soul, delta: float) -> void:
	s.dead += delta
	if s.fling == Vector3.ZERO:
		return
	s.fling.y -= 17.0 * delta
	var to := s.global_position + s.fling * delta
	if colony.nav.is_blocked_xy(to.x, to.z):
		s.fling.x = 0.0
		s.fling.z = 0.0
		to = Vector3(s.global_position.x, to.y, s.global_position.z)
	if to.y <= 0.0:
		to.y = 0.0
		s.fling = Vector3.ZERO
		if crowd.in_sight(to, 1.0):
			InkEffects.mark(get_tree(), &"blood", to, s.yaw, 1.6, 14.0)
	s.global_position = to


func living(role := "") -> Array[Soul]:
	var out: Array[Soul] = []
	for s in souls:
		if s.dead < 0.0 and (role == "" or s.role == role):
			out.append(s)
	return out


func nearest(to: Vector3, role := "") -> Soul:
	var best: Soul = null
	for s in living(role):
		if best == null or s.global_position.distance_squared_to(to) < best.global_position.distance_squared_to(to):
			best = s
	return best


## Walks to `to`; he turns where he goes, or to `face`.
func walk(s: Soul, to: Vector3, pace: float, delta: float, face := INF) -> bool:
	var off := to - s.global_position
	off.y = 0.0
	var far := off.length()
	s.moving = far > 0.06
	if s.moving:
		s.global_position += off / far * minf(far, pace * delta)
		if face == INF:
			s.yaw = lerp_angle(s.yaw, atan2(off.x, off.z), 1.0 - exp(-9.0 * delta))
	if face != INF:
		s.yaw = lerp_angle(s.yaw, face, 1.0 - exp(-9.0 * delta))
	s.global_position.y = 0.0
	return far < 0.3


## He strikes what is at his hem, one rat or none, and shoves the rest.
func fight(s: Soul, every := 1.7) -> void:
	if s.t < every:
		return
	s.t = 0.0
	var near: Dictionary = colony.query_crowd(s.global_position, 2.0)
	if int(near.count) < 2:
		return
	s.swung = clock
	colony.knockback_rats_in_circle(s.global_position, 1.9, 4.0, false, 0.0)
	colony.kill_one_follower_near(s.global_position, 1.6)
	if s.role == "censer":
		church.bits.toss("puff0", s.global_position + Vector3(0, 1.0, 0), Vector3(0, 0.8, 0), 0.5, 1.0, 0.0)


func frame(of: float, rate := 12.0, n := 4) -> int:
	return posmod(floori(of * rate), n)


static func stand(at: Vector3, yaw: float, size: float, lean := LEAN) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, -lean) * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * size), at)


## A living soul in a pose, or a dead one in the air or on the stones.
func put(s: Soul, pose: String) -> void:
	if s.dead < 0.0:
		cast.place(pose, stand(s.global_position, s.yaw, s.size), s.infection.flashing(Run.now_ms()))
		return
	if s.dead > 12.0 and fmod(s.dead, 0.3) > 0.15:
		return
	var turn := floorf(s.dead * 12.0) / 12.0
	if s.fling != Vector3.ZERO:
		cast.place("fall_" + s.hood, Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, s.yaw) * Basis(Vector3.RIGHT, -0.4 - absf(turn * s.spin)) * Basis.from_scale(Vector3.ONE * s.size), s.global_position + Vector3.UP * 0.4))
	else:
		cast.place("fall_" + s.hood, Transform3D(Basis(Vector3.UP, s.yaw + s.spin) * Basis(Vector3.RIGHT, -1.45) * Basis.from_scale(Vector3.ONE * s.size), s.global_position + Vector3.UP * 0.32))


## How a Ward has it stand: "ward" while nothing gets in, "exhausted" while it is
## spent, "" otherwise (and wherever there are no Wards).
func bearing() -> String:
	var held: Variant = get("raid")
	if over or held == null:
		return ""
	if held.get("active") == true:
		return "ward"
	var spent: Variant = held.get("exhausted")
	return "exhausted" if spent != null and float(spent) > 0.0 else ""


# ------------------------------------------------------------------ the streets
func along(from: Vector3) -> Vector3:
	var dir: Vector3 = crowd.minds.paths.toward(from)
	if dir == Vector3.ZERO:
		dir = lead.global_position - from
		dir.y = 0.0
		dir = dir.normalized() if dir.length_squared() > 0.01 else Vector3.ZERO
	return dir


## Sealed foes can reach across the arena. Use the same engagement
## distance as the street Inquisitor for their aimed attacks.
func attack_reach() -> float:
	return 13.5


func attack_point() -> Vector3:
	return defence.target(lead.global_position)


func to_lead() -> Vector3:
	var off := lead.global_position - position
	off.y = 0.0
	return off


## Left too far behind, it is already in the next street.
func keep_up() -> bool:
	if to_lead().length() < FAR:
		return false
	var at: Vector3 = church.entry(22.0)
	if not at.is_finite():
		return false
	var shift := at - position
	position = at
	for s in souls:
		s.global_position += shift
	heading = to_lead().normalized()
	return true


# ------------------------------------------------------------------ holy light
## A circle the Colony should get out of, for this step only. What it looks like
## is drawn by a patch of light, unless it is `plain`.
func danger(at: Vector3, radius: float, left: float, plain := false) -> void:
	if _zone_count >= ZONES:
		return
	if _zone_count >= _zones.size():
		var fresh := DangerZone.new()
		add_child(fresh)
		_zones.append(fresh)
	var z := _zones[_zone_count]
	_zone_count += 1
	z.set_meta(&"own_mark", not plain)
	z.set_circle(at, radius, left)
	if not z.is_active():
		z.activate()


## A row of them.
func danger_lane(from: Vector3, dir: Vector3, length: float, half: float, left: float) -> void:
	var gap := maxf(half * 1.5, 1.6)
	for k in ceili(length / gap):
		danger(from + dir * minf(length, (k + 0.5) * gap), half * 1.15, left)


func danger_ring(band: Vector2, when: float) -> void:
	for k in 16:
		var a := TAU * k / 16
		danger(position + Vector3(cos(a), 0, sin(a)) * band.x, band.y, when)


func colony_size() -> int:
	return colony.adult_count + colony.pup_count


func share(part: float, least := 2) -> int:
	return maxi(least, roundi(part * colony_size()))


## Kills every exposed follower for whom `inside` (a Callable of Vector3) holds.
func sear(inside: Callable, _most: int, lead_damage := 0.0, rest := 0.9, shove := 0.0) -> int:
	game.squares.fell(game, inside, position, 32.0)
	return sear_rats(inside, lead_damage, rest, shove)


## Some blows sweep a separate, wider slice between house tests.
func sear_rats(inside: Callable, lead_damage: float, rest: float, shove := 0.0) -> int:
	if lead_damage > 0.0 and _lead_rest <= 0.0 and not lead.is_dead and not lead.is_hidden and inside.call(lead.global_position):
		_lead_rest = rest
		var before: float = lead.health
		lead.hit(lead_damage, global_position, "Church light", self)
		if shove > 0.0 and lead.health < before:
			lead.knockback(global_position, shove)
	if colony.sim == null:
		return 0
	var result: Vector2i = colony.sear_followers(inside, -1, dice, ash)
	taken += result.y
	return result.x


func ash(p: Vector3) -> void:
	for k in 2:
		church.bits.toss("puff%d" % (dice.randi() % 2), p + Vector3(0, 0.3, 0), Vector3(dice.randf_range(-0.7, 0.7), dice.randf_range(0.6, 1.6), dice.randf_range(-0.7, 0.7)), 0.55, dice.randf_range(0.45, 0.9), 0.0)
	church.bits.toss("shard", p + Vector3(0, 0.3, 0), Vector3(dice.randf_range(-2, 2), dice.randf_range(3.0, 5.0), dice.randf_range(-2, 2)), 0.7, 0.45, 9.0)


## It does them good: the Crowd in it is Cleansed.
func bless(inside: Callable, amount: float, most := 24) -> void:
	var n := 0
	for p in crowd.people:
		if n >= most:
			return
		if p.infection.value > 0.0 and inside.call(p.position):
			p.infection.cleanse(amount)
			n += 1


func impact(at: Vector3, strength: float) -> void:
	Impact.shake(lead, at, strength)
	Impact.jolt(lead, at, strength * 2.0)


func shake(amount: float) -> void:
	var near := clampf(1.0 - (position.distance_to(lead.global_position) - 14.0) / 30.0, 0.0, 1.0)
	if near > 0.0 and not UiKit.reduce_motion():
		GameFeel.shake_camera(get_tree(), amount * near)


## Everything breaks: spears of light, splinters, dust, and it goes dark.
func burst(at: Vector3, r: float, shards := 26, spears := 18) -> void:
	for k in shards:
		var a := TAU * k / shards + dice.randf() * 0.2
		church.bits.toss("shard", at + Vector3(0, 0.8, 0), Vector3(cos(a), 0, sin(a)) * dice.randf_range(2.0, r * 1.6) + Vector3.UP * dice.randf_range(3.0, 8.0), dice.randf_range(0.7, 1.3), dice.randf_range(0.5, 1.2), dice.randf_range(-12.0, 12.0))
	for k in spears:
		church.bits.spear(at + Vector3(0, 0.4, 0), TAU * k / spears + dice.randf_range(-0.1, 0.1), r * dice.randf_range(0.7, 1.35), dice.randf_range(0.22, 0.4))
	for k in 14:
		var a := TAU * k / 14
		church.bits.toss("puff%d" % (2 + k % 2), at + Vector3(cos(a), 0.1, sin(a)) * r * 0.3, Vector3(cos(a), 0.12, sin(a)) * r * 0.9, 0.8, dice.randf_range(1.0, 1.9), 0.0)
	var flash := light.open_holy(Light.ROUND, at, Vector3.RIGHT, Vector2(r * MARK, 0), 1).cut()
	flash.burn()
	get_tree().create_timer(0.34, false).timeout.connect(flash.close)
	impact(at, 0.7)


func feast_at() -> Vector3:
	return position


func fall() -> void:
	if over:
		return
	_clear_holy()
	over = true
	feast = Feast.new()
	feast.leave(game, position)
	shrug.cancel()
	raid.cancel_shrug()
	if great != null:
		great.cancel()
	clock = 0.0
	for s in living():
		s.remove_from_group("townsfolk")
	fallen.emit()


## Those left run for it.
func scatter(delta: float, from: Vector3, since: float) -> void:
	for s in living():
		var away := s.global_position - from
		away.y = 0.0
		if away.length() < 0.1:
			away = Vector3.RIGHT
		walk(s, s.global_position + away.normalized() * 4.0, 5.4, delta)
		if since > 2.0 and not crowd.in_sight(s.global_position, 2.0) or since > 9.0:
			s.dead = 99.0


func _exit_tree() -> void:
	shrug.cancel()
	raid.cancel_shrug()
	hush()
