extends Node3D
## The places and people of a run that are worth walking to: family Landmarks that
## fall with their keepers, Rat Altars, Plague Bonfires, and the Trophies elites
## and Exterminators wear. Two or three places stand at any time, in different
## directions and of different families, each under a board that can be read over
## the roofs and at the edge of the picture.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const Meshes := preload("res://scripts/modes/endless/rite_meshes.gd")
const Sign := preload("res://scripts/modes/endless/rite_sign.gd")
const Forsaking := preload("res://scripts/modes/endless/forsaking.gd")
const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Chunk := preload("res://scripts/town/chunk.gd")

const FIRST := 12.0             # seconds before the first place is told of
const MORE := 150.0             # from here on three stand at once
const NEAR := 78.0
const FAR := 128.0
const FORGET := 185.0
const AGAIN := Vector2(9.0, 15.0)
const ALTAR_FROM := 95.0
const BONFIRE_FROM := 135.0
const PLACE := Vector2(-4.4, -4.6)  # off the middle of its street
const RADIUS := {"landmark": 8.0, "altar": 5.0, "bonfire": 9.5, "gallows": 12.0}
const KEEPER_COUNT := 18
const CHARGE := 18.0
const TRIAL := 30.0
const RARE_COUNT := 8
const CURSED_COUNT := 18
const HOLD := 0.9               # seconds to hold the Altar trade
const PYRE_REACH := 9.5
const THROWN := 24
const PYRE_BODIES := 14
const BURNS := 26.0
const ELITE_FIRST := 62.0
const ELITE_GAP := Vector2(32.0, 48.0)
const ELITES := 2
const TAKE := 1.7
const FAMILY_ROLES := {
	"Brood": ["washerwoman", "baker"], "Carrion": ["sweeper", "carpenter"], "Contagion": ["pilgrim", "flagellant"],
	"Frenzy": ["carpenter", "market_seller"], "Glutton": ["baker", "water_carrier"],
}
## Who wears a family's Trophy, and what the street calls them.
const WEARERS := {
	"Brood": "The Midwife", "Carrion": "The Sexton", "Contagion": "The Leper", "Frenzy": "The Butcher", "Glutton": "The Miller",
}
const BONFIRE := [["skull", 50, 50, 0.84]]

class Site extends RefCounted:
	var kind := "landmark"       # altar, bonfire or gallows
	var family := ""
	var cell := Vector2i.ZERO
	var at := Vector3.ZERO
	var band: RefCounted         # its keepers
	var total := 0
	var shown := 0
	var awake := false
	var sent := false
	var progress := 0.0
	var wave := 0.0
	var tribute := ""
	var prize := Vector3.ZERO
	var enter := false
	var failure := ""
	var landed := 0
	var fire: MeshInstance3D
	var price := 0
	var thrown := 0
	var state := "stands"        # stands, failed, pays, reward, takes, gone
	var left := 0.0
	var away := false            # the Lead Rat has to leave and come back
	var sign_: MeshInstance3D

class Trophy extends RefCounted:
	var perk := ""
	var family := ""
	var band: RefCounted
	var person: Node
	var boss: Node3D
	var of_boss := false
	var at := Vector3.ZERO
	var named := false
	var state := "worn"          # then falls, lies, taken
	var left := 0.0
	var beat := 0.0
	var drop := 0.0
	var tall := 3.0
	var sign_: MeshInstance3D

var movement := preload("res://scripts/modes/endless/movement.gd").new()
var scene: Node
var crowd: Node
var lead: Node3D
var colony: Node
var marks: Control = preload("res://scripts/modes/endless/rite_marks.gd").new()
var figures: Node3D
var dice := RandomNumberGenerator.new()
var sites: Array[Site] = []
var trophies: Array[Trophy] = []
var ruins := {}                  # cell -> [family, place, kind]
var asking := ""                 # the outstanding picker transaction
var paused := false              # the checks place their own
var taken := {"landmark": 0, "altar": 0, "bonfire": 0, "gallows": 0, "elite": 0, "boss": 0}
var _asked: Site
var _given: Array[Dictionary] = []  # live Adult, approach and vault onto the slab
var _gone: Array[String] = []    # families of late
var _thrown: Array[Dictionary] = []
var _next := FIRST
var _next_elite := ELITE_FIRST
var _last_altar := 0.0
var _last_gallows := -60.0
var _last_fire := 0.0
var _last_dead := 0
var _clock := 0.0
var _drawn_at := 0.0
var _last_pose := -1


func setup(owner_scene: Node) -> void:
	scene = owner_scene
	crowd = scene.crowd
	lead = scene._rat
	colony = scene._colony
	movement.setup(scene)
	lead.movement = movement
	dice.seed = hash([scene.world_seed, "rites"])
	marks.rites = self
	scene.director.payout.connect(_died)
	# In the performance comparison the second run of each pair keeps the
	# live sites and trades but draws none of their geometry.
	var compare := "--perf-compare-rites" in OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless" or compare and int(Engine.get_meta("probe_run", 0)) % 2 == 1:
		return
	figures = Figures.new()
	figures.hide_empty_pools = true
	add_child(figures)
	for family: String in Meshes.FAMILIES:
		figures.pool("landmark/" + family, Meshes.landmark(figures, family), 3, true)
	figures.pool("altar", Meshes.altar(figures), 3, true)
	figures.pool("pyre", Meshes.pyre(figures), 3, true)
	figures.pool("ruin", Meshes.ruin(figures), 8, true)
	figures.pool("stake", Meshes.stake(figures), 15)
	figures.pool("pole", Meshes.pole(figures), 12)
	figures.pool("body", Meshes.dead(figures), 104)
	figures.pool("offering_cloth", Meshes.offering_cloth(figures), 40)
	for k in Rats.RUN.size():
		var body := Rats.little(figures, Rats.RUN[k], 1.0)
		for surface in body.get_surface_count():
			var ink: ShaderMaterial = body.surface_get_material(surface)
			ink.set_shader_parameter("window_radius", 0.0)
			ink.set_shader_parameter("lift", 1.6)
			if ink.next_pass:
				ink.next_pass.set_shader_parameter("lift", 1.6)
				ink.next_pass.set_shader_parameter("window_radius", 0.0)
		figures.pool("offering%d" % k, body, 40)
	for k in 2:
		figures.pool("candle%d" % k, Meshes.candle(figures, k), 12)
	for k in 3:
		Sign.fire(k)
	for family: String in scene.lean.families:
		for shape in ["landmark", "altar"]:
			var print_ := Sign.print_of(shape, family, Sign.emblem_of(family))
			figures.pool("broken/" + shape + family, Meshes.broken_board(figures, print_), 8)
	figures.pool("broken/bonfire", Meshes.broken_board(figures, Sign.print_of("bonfire", "", BONFIRE)), 8)


func _exit_tree() -> void:
	# Active Bands keep their company alive. Release the other side on a restart.
	for s in sites:
		s.band = null
	for t in trophies:
		t.band = null


# ------------------------------------------------------------------ the places
func nearest() -> Vector3:
	var best := Vector3.INF
	for s in sites:
		if s.state == "stands" and not s.away and (not best.is_finite() or s.at.distance_squared_to(lead.position) < best.distance_squared_to(lead.position)):
			best = s.at
	return best


func family_at(cell: Vector2i) -> String:
	return ruins[cell][0] if ruins.has(cell) else ""


## The motif that stands for a family or for a Perk.
func mark_of(about: String) -> String:
	if about == "":
		return ""
	if scene.perks.has(about):
		return Emblems.EMBLEMS[about][0][0] if Emblems.EMBLEMS.has(about) else Sign.emblem_of(scene.perks[about].archetype)[0][0]
	return Sign.emblem_of(about)[0][0]


## Keep the print seen in the street on its reward hand, even after the
## carrier or the site has gone. Both are impressions of the same block.
func reward_print(reason: String, about: String) -> Dictionary:
	if about == "" or not figures:
		return {}
	if reason == "Exterminator" and scene.perks.has(about):
		var family: String = scene.perks[about].archetype
		return {"board": Sign.print_of("trophy", about, Emblems.EMBLEMS.get(about, Sign.emblem_of(family)))}
	if reason == "Landmark":
		return {"board": Sign.print_of("landmark", about, Sign.emblem_of(about))}
	return {}


func wanted() -> int:
	return 2 if scene.director.elapsed < MORE else 3


## A place ahead of the player where nobody has been, as far round from the
## others as there is.
func reserve(kind: String, heading := Vector3.ZERO) -> Site:
	var family := "" if kind in ["bonfire", "gallows"] else _family_for(kind)
	if kind == "altar" and family == "":
		return null
	var best := Vector2i.ZERO
	var best_score := -INF
	for attempt in 40:
		var way := Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU)
		if heading.length_squared() > 0.1:
			way = heading.normalized().rotated(Vector3.UP, dice.randf_range(-0.58, 0.58))
		var cell: Vector2i = scene.coordinate_at(lead.position + way * (dice.randf_range(NEAR, FAR) + 2.0 * attempt * float(heading != Vector3.ZERO)))
		if scene.reservations.has(cell) or scene.explored.has(cell) or scene.chunks.has(cell) or scene.active and scene.active.coordinate == cell:
			continue
		var score := dice.randf() * 0.35 + 0.3 * way.dot(colony.heading)
		for s in sites:
			if s.state == "stands":
				score -= maxf(0.0, (s.at - lead.position).normalized().dot(way) + 0.1) * 1.6
				if (s.cell - cell).length_squared() < 6:
					score -= 2.0
		if score > best_score:
			best_score = score
			best = cell
	if best_score == -INF:
		return null
	var s := Site.new()
	s.kind = kind
	if kind == "gallows":
		_last_gallows = scene.director.elapsed
	s.family = family
	s.cell = best
	s.at = Vector3(best.x, 0, best.y) * Chunk.SIZE + Vector3(0, 0, -4.6)
	sites.append(s)
	scene.reservations[best] = scene.YARD
	if kind == "landmark":
		scene.unvisited[best] = true
	if figures:
		if kind == "bonfire":
			s.fire = Sign.new(Sign.fire(0))
			s.fire.size = 4.7
			s.fire.hide()
			add_child(s.fire)
		var board := "trophy" if kind == "gallows" else kind
		s.sign_ = Sign.new(Sign.print_of(board, s.family, Sign.emblem_of(s.family) if s.family != "" else BONFIRE))
		s.sign_.size = 3.0 if kind == "landmark" else 2.7
		s.sign_.hide()
		add_child(s.sign_)
	return s


## Unlike what stands, and unlike what fell last.
func _family_for(kind: String) -> String:
	var live: Array[String] = []
	for s in sites:
		live.append(s.family)
	var free: Array = scene.lean.families.filter(func(f: String) -> bool: return not live.has(f) and (kind != "altar" or _offers(f).size() >= 2))
	var fresh := free.filter(func(f: String) -> bool: return not _gone.has(f))
	if fresh.size() >= 2:
		free = fresh
	if free.is_empty():
		if kind == "altar":
			return ""
		free = scene.lean.families
	return scene.lean.draw(dice, free)


func _next_kind() -> String:
	var now: float = scene.director.elapsed
	var live := {}
	for s in sites:
		live[s.kind] = true
	if not live.has("landmark"):
		return "landmark"
	if now > 65.0 and not live.has("gallows") and now - _last_gallows > 110.0:
		return "gallows"
	if now > ALTAR_FROM and not live.has("altar") and now - _last_altar > 70.0 and not Forsaking.givable(scene).is_empty():
		return "altar"
	if now > BONFIRE_FROM and not live.has("bonfire") and now - _last_fire > 95.0:
		return "bonfire"
	return "landmark"


## Its street is being furnished: a wall stands where the thing will.
func dress(chunk: Node3D) -> void:
	for s in sites:
		if s.cell == chunk.coordinate and s.state != "gone" and not ruins.has(s.cell):
			s.at = chunk._spot(PLACE.x, PLACE.y)
			var wide: Vector3 = {"landmark": Vector3(3.2, 2.0, 2.4), "altar": Vector3(3.0, 1.2, 1.7), "bonfire": Vector3(2.4, 1.5, 2.2), "gallows": Vector3(3.0, 1.5, 1.0)}[s.kind]
			chunk._add_box(Transform3D(Basis.IDENTITY, s.at), wide)
			return
	if ruins.has(chunk.coordinate):
		chunk._add_box(Transform3D(Basis.IDENTITY, ruins[chunk.coordinate][1]), Vector3(2.4, 0.8, 1.8))


func _forget(s: Site) -> void:
	_dismiss(s.band)
	scene.unvisited.erase(s.cell)
	if not scene.explored.has(s.cell) and not scene.chunks.has(s.cell):
		scene.reservations.erase(s.cell)
	_remove(s)


func _remove(s: Site) -> void:
	s.band = null  # the keeper Band holds the Site as its company
	sites.erase(s)
	if s.sign_:
		s.sign_.queue_free()
	if s.fire:
		s.fire.queue_free()


func _done(s: Site) -> void:
	taken[s.kind] += 1
	s.state = "gone"
	s.left = 1.2
	_next = maxf(_next, scene.director.elapsed + dice.randf_range(AGAIN.x, AGAIN.y))
	if s.family != "":
		_gone.append(s.family)
		if _gone.size() > 2:
			_gone.pop_front()
	ruins[s.cell] = [s.family, s.at, s.kind]


func _dismiss(band: RefCounted) -> void:
	if band == null:
		return
	band.waiting = 0
	for p: Person in crowd.people.duplicate():
		if p.band == band and not p.held:
			crowd.leave(p)


# ------------------------------------------------------------------ every frame
func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	_clock += delta
	var now: float = scene.director.elapsed
	if not scene.director.has_ended():
		if not paused and now >= _next and _standing() < wanted():
			_next = now + 2.5
			reserve(_next_kind())
		for i in range(sites.size() - 1, -1, -1):
			_step(sites[i], delta)
		_elites(delta)
		_sacrifice(delta)
	var pose := floori(_clock * 12.0)
	if figures and pose != _last_pose:
		_draw(_clock - _drawn_at)
		marks.queue_redraw()
		_drawn_at = _clock
		_last_pose = pose


func _standing() -> int:
	var n := 0
	for s in sites:
		n += int(s.state != "gone")
	return n


func _step(s: Site, delta: float) -> void:
	var gap := s.at.distance_to(lead.position)
	s.left -= delta
	match s.state:
		"stands":
			if gap > FORGET:
				_forget(s)
				return
			if s.away and gap > 8.0:
				s.away = false
			match s.kind:
				"landmark": _keep(s, gap, delta)
				"altar": _hold(s, gap, delta)
				"bonfire", "gallows": _trial(s, gap, delta)
		"failed":
			if gap > FORGET:
				_forget(s)
			elif s.left <= 0.0 and gap > RADIUS[s.kind]:
				s.state = "stands"
				s.failure = ""
		"reward":
			if gap > FORGET:
				_forget(s)
				return
			var reach := lead.position.distance_to(s.prize)
			if reach > TAKE:
				s.enter = true
			elif s.enter and s.left <= 0.0:
				s.enter = false
				if _can_collect():
					_collect(s)
		"gone":
			if s.left <= 0.0:
				scene.unvisited.erase(s.cell)
				_remove(s)


# ------------------------------------------------------------------ Landmarks
func _keep(s: Site, gap: float, delta: float) -> void:
	if not s.sent:
		if gap > RADIUS.landmark or not scene.chunks.has(s.cell):
			s.progress = 0.0
			return
		s.progress = minf(1.0, s.progress + delta / 2.0)
		if s.progress < 0.99999:
			return
		s.sent = true
		s.awake = true
		s.total = KEEPER_COUNT
		s.band = _band("keepers", s, FAMILY_ROLES.get(s.family, ["carpenter"]), 0.62)
		_recruit(s, s.total)
	if gap > RADIUS.landmark * 3.0:
		_fail(s, "Keepers scattered")
		return
	s.shown = mini(s.total, s.band.dead)
	s.progress = s.shown / float(s.total)
	if s.shown == s.total:
		_fall(s)
	elif s.band.living + s.shown < s.total:
		_recruit(s, s.total - s.shown - s.band.living)


func _recruit(s: Site, count: int) -> void:
	for i in mini(count, crowd.CAP - crowd.people.size()):
		if not crowd.bands.has(s.band):
			crowd.bands.append(s.band)
		var k: int = s.band.total
		var point := _post_of(s, k % 24)
		if s.kind != "landmark":
			var radial := (point - s.at).normalized()
			point = s.at + radial * (float(RADIUS[s.kind]) + 0.8)
			if colony.nav.is_blocked_xy(point.x, point.z):
				point = crowd.free_spot(point)
		s.band.waiting += 1
		crowd.recruit(s.band, point, Vector2(k, 0))


func _fail(s: Site, why: String) -> void:
	_dismiss(s.band)
	s.band = null
	s.sent = false
	s.awake = false
	s.shown = 0
	s.progress = 0.0
	s.wave = 0.0
	s.tribute = ""
	s.state = "failed"
	s.failure = why
	s.left = 1.5


func _band(kind: String, company: RefCounted, roles: Array, gain: float) -> RefCounted:
	var band: RefCounted = crowd.Band.new()
	band.kind = kind
	band.host = self
	band.company = company
	band.roles = roles
	band.speed = 3.0
	band.columns = 1
	band.gain = gain / (1.0 + 0.16 * maxf(0.0, scene.director.elapsed / 60.0 - 1.0))
	band.roused = true
	band.anchor = company.at
	band.home = company.at
	crowd.bands.append(band)
	return band


func _post_of(s: Site, k: int) -> Vector3:
	var a := k * 2.399963
	var r := 2.7 + 0.42 * sqrt(float(k)) + 0.3 * (k % 2)
	var at := s.at + Vector3(cos(a) * r * 1.15, 0, sin(a) * r * 0.85)
	return at if not colony.nav.is_blocked_xy(at.x, at.z) else crowd.free_spot(at)


## From the Crowd: somebody new has their place.
func enlist(p: Person) -> void:
	p.state = Person.POST
	p.task = Person.NOTHING
	p.prop = ["torch", "fork", ""][p.order % 3]
	p.spot = p.position


## From the Crowd, for each of them every few frames.
func post(p: Person, delta: float, slow: float) -> void:
	if p.band.company is Trophy:
		_wander(p, p.band.company, delta, slow)
		return
	var s: Site = p.band.company
	if s.awake:
		p.state = Person.CHARGE
		p.task = Person.RATS
		return
	var to := p.spot - p.position
	to.y = 0.0
	if to.length() > 0.6:
		p.velocity = crowd.minds.steer(p, p.spot, 2.6 * slow)
		return
	p.velocity = Vector3.ZERO
	var out := p.position - s.at
	p.yaw = lerp_angle(p.yaw, atan2(out.x, out.z) + 0.5 * sin(_clock * 0.6 + p.order), 0.2)


func _fall(s: Site) -> void:
	ruins[s.cell] = [s.family, s.at, s.kind]
	_rise(s)
	InkEffects.play(get_tree(), &"endless_collapse", s.at, Vector3.ZERO, 1.0)
	scene.landmark_fell(s.cell)


# ------------------------------------------------------------------ the Rat Altar
func cost() -> int:
	return clampi(ceili(0.12 * colony.adult_count), 6, 40)


func paying() -> bool:
	return _asked != null and _asked.state == "pays"


func _can_collect() -> bool:
	return not lead.is_dead and _asked == null and scene.requests.is_empty() and not scene.picker.visible \
			and not scene.awakening.playing() and not scene.church.holds_page() and scene.director.elapsed >= scene.quiet_until


func _can_trade(s: Site) -> bool:
	return scene.perks.values().any(func(perk: PerkDef): return perk.archetype == s.family and not perk.cursed and scene.open_perk(perk))


func _hold(s: Site, gap: float, delta: float) -> void:
	if gap > RADIUS.altar or _asked != null:
		s.progress = 0.0
		return
	if s.tribute == "" or not scene.stacks.has(s.tribute):
		var givable := Forsaking.givable(scene)
		if not givable.is_empty():
			s.tribute = givable[0].id
	if s.progress == 0.0:
		s.price = cost()
	if not Input.is_action_pressed("door"):
		s.progress = 0.0
		return
	s.progress = minf(1.0, s.progress + delta / HOLD)
	if s.progress < 0.99999:
		return
	if not Forsaking.givable(scene).has(scene.perks.get(s.tribute)) or not _can_trade(s) or not _pay(s):
		_fail(s, "Trade unpaid")
		return
	_asked = s
	Forsaking.give_up(scene, s.tribute)


## Adults run in and die on the slab, one after another.
func _sacrifice(delta: float) -> void:
	if _asked == null or _asked.state != "pays":
		return
	var s := _asked
	var sim: ColonySim = colony.sim
	for i in range(_given.size() - 1, -1, -1):
		var rat := _given[i]
		rat.time += delta
		if not sim.has_rat(rat.id):
			_given.remove_at(i)
			continue
		if rat.time < 0:
			continue
		if not rat.has("from"):
			rat.from = sim.rat_position(rat.id)
			rat.walk = clampf(rat.from.distance_to(rat.lip) / 7.5, 0.38, 4.0)
		var walk := clampf(rat.time / rat.walk, 0.0, 1.0)
		if walk < 1.0:
			sim.set_rat_position(rat.id, (rat.from as Vector3).lerp(rat.lip, walk))
		else:
			# The native Colony owns this Adult until it reaches the top. Its
			# flat instance is inside the stone while the vault is drawn above it.
			sim.set_rat_position(rat.id, s.at)
			if rat.time - rat.walk >= 0.84:
				sim.kill_rat(rat.id)
				InkEffects.play(get_tree(), &"rat_splat", s.at + Vector3(0, 1.3, 0.6))
				if s.sign_:
					s.sign_.rattle()
				_given.remove_at(i)
	s.progress = 1.0 - _given.size() / float(maxi(1, s.price))
	if _given.is_empty():
		_asked = null
		_rise(s)
		InkEffects.play(get_tree(), &"gore", s.at + Vector3(0, 1.2, 0.4), Vector3.ZERO, 2.0)
		GameFeel.shake_camera(get_tree(), 0.35)


func _pay(s: Site) -> bool:
	var sim: ColonySim = colony.sim
	var order := []
	for id in sim.rat_ids():
		if not sim.rat_is_pup(id):
			order.append([sim.rat_position(id).distance_squared_to(s.at), id])
	if order.size() < s.price:
		return false
	order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_given.clear()
	for k in s.price:
		var side := 1.0 if k % 2 else -1.0
		var lip := s.at + Vector3(side * (3.4 + 0.18 * (k % 3)), 0, 0.65)
		_given.append({"id": order[k][1], "lip": lip, "time": -k * minf(0.24, 3.8 / s.price)})
	s.state = "pays"
	s.progress = 0
	return true


## A pair of processions up the two corners. Six poses: gather, rise, stamp.
func _draw_offerings(s: Site, calm: bool) -> void:
	for rat in _given:
		if not rat.has("walk"):
			continue
		var side := signf(float(rat.lip.x) - s.at.x)
		if rat.time < rat.walk:
			var towards: Vector3 = (rat.lip - rat.from).slide(Vector3.UP)
			var facing := Basis.looking_at(towards) if towards.length_squared() > 0.001 else Basis.IDENTITY
			var carrier := Transform3D(facing.scaled(Vector3.ONE * 1.25), colony.sim.rat_position(rat.id) + Vector3.UP * 0.48)
			figures.place("offering%d" % (floori(rat.time * 12.0) % 4), carrier)
			figures.place("offering_cloth", carrier)
			if not marks.offering_heads.has(side):
				marks.offering_heads[side] = carrier.origin
			continue
		var u := clampf(floorf((rat.time - rat.walk) * 12.0) / 7.0, 0.0, 1.0)
		var end := s.at + Vector3(side * 0.88, 1.27, 0.62)
		var at: Vector3 = (rat.lip as Vector3).lerp(end, u)
		at.y += (0.32 if calm else 1.02) * sin(u * PI)
		var forward: Vector3 = (end - (rat.lip as Vector3)).slide(Vector3.UP).normalized()
		var pose := Basis.looking_at(forward) * Basis(Vector3.RIGHT, lerpf(0.38, -0.22, u))
		var lifted := Transform3D(pose.scaled(Vector3.ONE * 1.25), at)
		figures.place("offering%d" % (int(u * 6.0) % 4), lifted)
		figures.place("offering_cloth", lifted)
		if not marks.offering_heads.has(side):
			marks.offering_heads[side] = at


## Perks of a family an Altar could give now.
func _offers(family: String) -> Array:
	return scene.shuffled(func(perk: PerkDef) -> bool: return perk.archetype == family and not perk.cursed)


## A paid family trade gives one place to its street weapon or a missing
## partner. Prefer a recipe the player has begun. Other leaves keep their odds.
func _altar_hand(family: String) -> Array:
	var options := _offers(family)
	var first: PerkDef
	for option: Array in options:
		var p: PerkDef = option[1]
		var recipe: PerkDef = scene.recipes.get(p.id)
		if not recipe or not recipe.id in scene.Abominations.WEAPONS or recipe.awake(scene.stacks):
			continue
		if p.id == recipe.partner and scene.stacks.has(p.id):
			continue
		if scene.stacks.has(recipe.id) or scene.stacks.has(recipe.partner):
			first = p
			break
		if first == null and p.id == recipe.id:
			first = p
	var hand := [first] if first else []
	for option: Array in options:
		if option[1] != first:
			hand.append(option[1])
		if hand.size() == 3:
			break
	return hand


# ------------------------------------------------------------------ the Bonfire
func _trial(s: Site, gap: float, delta: float) -> void:
	var inside := gap <= float(RADIUS[s.kind])
	if not s.sent:
		if not inside or not scene.chunks.has(s.cell):
			return
		s.sent = true
		s.awake = true
		s.left = TRIAL
		s.band = _band("keepers", s, ["carpenter", "pilgrim"], 0.8)
	if s.kind == "gallows":
		if gap > RADIUS.gallows * 2.0:
			_fail(s, "Gallows abandoned")
			return
		s.progress = clampf(1.0 - s.left / TRIAL, 0.0, 1.0)
		if s.left <= 0.0:
			if s.shown == 0:
				_fail(s, "No kills")
			else:
				_rise(s)
			return
	else:
		s.progress = clampf(s.progress + delta * (1.0 if inside else -0.5) / CHARGE, 0.0, 1.0)
		if s.progress <= 0.0:
			_fail(s, "Fire went out")
			return
		if s.progress >= 0.99999:
			_rise(s)
			InkEffects.play(get_tree(), &"flame", s.at + Vector3.UP, Vector3.ZERO, 3.0)
			return
	s.wave -= delta
	if inside and s.wave <= 0.0:
		s.wave = 2.5
		_recruit(s, mini(4, 18 - s.band.living))


func _rise(s: Site) -> void:
	_dismiss(s.band)
	s.band = null
	s.state = "reward"
	s.progress = 1.0
	s.left = 0.6
	# Raise the board on a walkable side, clear of the player's feet.
	s.prize = lead.position
	for side in [Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD]:
		var place: Vector3 = movement.landing(s.at + side * 4.5, Vector3.INF)
		if place.is_finite() and lead.position.distance_to(place) > TAKE + 0.6:
			s.prize = place
			break
	s.enter = lead.position.distance_to(s.prize) > TAKE


func _collect(s: Site) -> void:
	if s.kind == "landmark":
		scene.rerolls += 1
		scene.lean.pull(s.family, scene.LANDMARK_PULL)
		scene.requests.append("Landmark:" + s.family)
		_done(s)
		return
	_asked = s
	s.state = "takes"
	scene.requests.append({"altar": "Rat Altar:", "gallows": "Gallows:", "bonfire": "Plague Bonfire:"}[s.kind] + s.family)


func _died(_kind: String, _n: int, pos: Vector3) -> void:
	if scene.director.dead_count == _last_dead:
		return
	_last_dead = scene.director.dead_count
	for s in sites:
		if s.kind == "gallows" and s.sent and s.state == "stands" and s.at.distance_squared_to(pos) <= RADIUS.gallows * RADIUS.gallows:
			s.shown += 1
		if s.kind == "bonfire" and s.sent and s.state == "stands" and s.landed < PYRE_BODIES and s.at.distance_squared_to(pos) < PYRE_REACH * PYRE_REACH:
			s.thrown += 1
			if figures and _thrown.size() < THROWN and (Settings.effects_level >= 1 or s.thrown % 2):
				_thrown.append({"site": s, "from": pos, "t": 0.0, "k": s.thrown})
			else:
				s.landed = mini(PYRE_BODIES, s.landed + 1)
			return


# ------------------------------------------------------------------ the hands
func owns(offer_: String) -> bool:
	return offer_ in ["Movement", "Rat Altar", "Plague Bonfire", "Gallows"]


func offer(reason: String, _about: String) -> void:
	if reason == "Movement":
		asking = "movement"
		movement.offer()
		return
	var s := _asked
	if s == null:
		return
	var hand := []
	var terms := {}
	var stacks: Dictionary = scene.stacks
	if reason == "Plague Bonfire":
		asking = "burn"
		for option: Array in scene.shuffled(func(perk: PerkDef) -> bool: return not scene.stacks.has(perk.id)):
			hand.append(option[1])
			if hand.size() == scene.CARDS:
				break
		terms = {"title": "Plague Bonfire: burn one for this run", "mark": "skull", "free": true}
	elif reason == "Gallows":
		asking = "gallows"
		var tier := rarity(s)
		for option: Array in scene.shuffled(func(p: PerkDef): return p.rarity_name() == tier):
			hand.append(option[1])
			if hand.size() == 3:
				break
		terms = {"title": "Gallows  ·  " + tier, "must": true}
	else:
		asking = "take"
		hand = _altar_hand(s.family)
		terms = {"title": "Rat Altar", "mark": mark_of(s.family), "must": true}
	if hand.is_empty():
		scene.director.bones += 3
		if asking == "burn":
			asking = ""
			_asked = null
			_done(s)
			return
		answer("")
		return
	if s.sign_:
		terms.board = s.sign_.texture
	terms.action = asking
	terms.place = s.at + Vector3.UP
	scene.picker.present(hand, stacks, reason, scene.rerolls, scene.skips, scene.recipes, scene.perks, 1, terms)


## True when the choice ends here; a Perk taken from an Altar is taken as any is.
func answer(id: String) -> bool:
	var what := asking
	var s := _asked
	asking = ""
	match what:
		"movement":
			movement.choose(id)
			return true
		"burn":
			_asked = null
			if id == "":
				s.state = "reward"
				s.enter = false
				return true
			scene.burnt[id] = true
			_last_fire = scene.director.elapsed
			_done(s)
			s.left = BURNS
			InkEffects.play(get_tree(), &"flame", s.at + Vector3.UP * 1.5, Vector3.ZERO, 2.5)
			return true
		"gallows":
			_asked = null
			_done(s)
			return id == ""
		"take":
			_asked = null
			_last_altar = scene.director.elapsed
			scene.lean.pull(s.family, scene.RITE_PULL)
			_done(s)
			return id == ""
	return false


# ------------------------------------------------------------------ Trophies
func dress_boss(boss: Node3D) -> String:
	var options: Array = scene.shuffled(func(perk: PerkDef) -> bool: return perk.rare and not perk.cursed)
	if options.is_empty():
		return ""
	var t := Trophy.new()
	t.perk = options[0][1].id
	t.family = options[0][1].archetype
	t.boss = boss
	t.of_boss = true
	t.tall = 7.6
	_board(t, 2.6)
	trophies.append(t)
	return t.perk


func _board(t: Trophy, wide: float) -> void:
	if not figures:
		return
	t.sign_ = Sign.new(Sign.print_of("trophy", t.perk, Emblems.EMBLEMS.get(t.perk, Sign.emblem_of(t.family))))
	t.sign_.size = wide
	t.sign_.hide()
	add_child(t.sign_)


func _elites(delta: float) -> void:
	var now: float = scene.director.elapsed
	var living := 0
	for i in range(trophies.size() - 1, -1, -1):
		var t := trophies[i]
		living += int(not t.of_boss)
		_wear(t, delta)
	if paused or now < _next_elite or living >= (1 if now < 360.0 else ELITES):
		return
	_next_elite = now + 2.0
	_promote()


## One of those already in the street, out of the picture, wears something.
func _promote() -> void:
	var options: Array = scene.shuffled(func(perk: PerkDef) -> bool:
		return not perk.cursed and (not perk.rare or scene.director.elapsed > 200.0) and perk.archetype != "General")
	if options.is_empty():
		return
	var found: Person
	var score := INF
	for p: Person in crowd.people:
		if p.band.host or p.held or p.infection.value > 0.0 or not p.state in [Person.MARCH, Person.MILL] or crowd.in_sight(p.position, 3.0):
			continue
		var d := absf(p.position.distance_to(lead.position) - 34.0)
		if d < score:
			score = d
			found = p
	if found == null:
		return
	var perk: PerkDef = options[0][1]
	for option: Array in options:
		if not _gone.has(option[1].archetype):
			perk = option[1]
			break
	wear(found, perk)


func wear(found: Person, perk: PerkDef) -> Trophy:
	_next_elite = scene.director.elapsed + dice.randf_range(ELITE_GAP.x, ELITE_GAP.y)
	var t := Trophy.new()
	t.perk = perk.id
	t.family = perk.archetype
	t.at = found.position
	t.person = found
	t.band = _band("elite", t, [found.role], 1.0)
	found.band.living -= 1
	found.band = t.band
	t.band.living = 1
	t.band.total = 1
	var soft: float = {"Glutton": 0.10, "Frenzy": 0.17, "Brood": 0.24}.get(t.family, 0.18)
	found.infection.renew(soft / (1.0 + 0.30 * scene.director.elapsed / 60.0))
	found.size = 1.75 if t.family == "Glutton" else 1.45
	found.prop = {"Frenzy": "hunter", "Carrion": "fork", "Contagion": "cross"}.get(t.family, "")
	found.state = Person.POST
	found.task = Person.NOTHING
	found.spot = found.position
	found.cooldown = 0.5
	t.tall = 2.1 * found.size + 1.5
	_board(t, 2.25)
	trophies.append(t)
	return t


func _wear(t: Trophy, delta: float) -> void:
	t.left -= delta
	t.beat -= delta
	match t.state:
		"worn":
			if t.of_boss:
				if not is_instance_valid(t.boss):
					_unwear(t)
					return
				t.at = t.boss.position
				if t.boss.get("is_beaten") == true:
					t.state = "falls"
				return
			if t.band.dead > 0:
				t.state = "falls"
				taken.elite += 1
				_burst(t)
				return
			if t.person.band != t.band or t.person.state == Person.AWAY:
				_unwear(t)
				return
			t.at = t.person.position
			# A blow over, the host has them again.
			if t.person.state == Person.CHARGE:
				t.person.state = Person.POST
			if t.at.distance_to(lead.position) > 72.0:
				crowd.leave(t.person)
				_unwear(t)
		"falls":
			t.drop += delta
			if t.drop > 0.5:
				t.state = "lies"
				t.left = 2.6 if t.of_boss else 45.0
				taken.boss += int(t.of_boss)
				InkEffects.play(get_tree(), &"stomp", t.at)
		"lies":
			var gap := t.at.distance_to(lead.position)
			if t.of_boss:
				if t.left <= 0.0:
					_unwear(t)
			elif gap < TAKE and not lead.is_dead and not scene.picker.visible and _asked == null:
				_take(t)
			elif t.left <= 0.0 and gap > 20.0 or gap > 90.0:
				_unwear(t)
		"taken":
			if t.left <= 0.0:
					_unwear(t)


func _take(t: Trophy) -> void:
	t.state = "taken"
	t.left = 0.30
	var perk: PerkDef = scene.perks[t.perk]
	if scene.open_perk(perk):
		scene._chosen(t.perk)
		scene.lean.pull(t.family, scene.RITE_PULL)
		scene.get_node("HUD").toast(perk.title)
	else:
		scene.director.bones += 3
	InkEffects.play(get_tree(), &"endless_litter", t.at)
	GameFeel.hitstop(get_tree(), 0.06, 0.2, 1)


func _unwear(t: Trophy) -> void:
	t.band = null
	trophies.erase(t)
	if t.sign_:
		t.sign_.queue_free()


## What each family's wearer does. They keep to the streets round the Lead Rat
## and can always be found again; only the Butcher comes looking.
func _wander(p: Person, t: Trophy, _delta: float, slow: float) -> void:
	var off := p.position - lead.position
	off.y = 0.0
	var gap := off.length()
	if not t.named and gap < 18.0 and crowd.in_sight(p.position):
		t.named = true
		p.warned = 0.8
		scene.get_node("HUD").toast(WEARERS.get(t.family, "A Trophy"))
	match t.family:
		"Frenzy":
			p.velocity = crowd.minds._approach(p, lead.position, gap, 4.3 * slow)
			if gap < 3.4 and p.cooldown <= 0.0:
				crowd.begin_strike(p)
				p.cooldown = minf(p.cooldown, 1.1)
			return
		"Brood":
			# She runs, and is fast; a wall or the Colony has to stop her.
			if gap < 13.0:
				if t.beat <= 0.0:
					crowd.minds._run(p)
					p.state = Person.POST
					t.beat = 0.4
				p.velocity = p.velocity.normalized() * 4.7 * slow
				return
		"Contagion":
			# The clapper clears the street before him.
			if t.beat <= 0.0 and gap < 24.0:
				t.beat = 1.6
				p.warned = 0.6
				for other: Person in crowd.people:
					if other.band.host == null and other.state in [Person.MARCH, Person.MILL] and other.position.distance_squared_to(p.position) < 60.0:
						crowd.minds.startle(other, false)
		"Carrion":
			# He buries what the Colony would eat.
			if t.beat <= 0.0:
				t.beat = 0.4
				var corpse: Node = colony.find_corpse(p.position, 1.3)
				if corpse:
					t.beat = 0.8
					corpse.meals_left = 0
					corpse.remove_from_group("corpses")
					InkEffects.play(get_tree(), &"topple", corpse.position)
		"Glutton":
			if gap < 4.6 and p.cooldown <= 0.0:
				if crowd.begin_swing(p, p.position - off.normalized() * minf(gap, 1.6)):
					p.cooldown = 1.3
					return
			if gap < 12.0:
				p.velocity = crowd.minds._approach(p, lead.position, gap, 2.0 * slow) if gap > 1.6 else Vector3.ZERO
				return
	if p.position.distance_to(p.spot) < 1.2 or p.wait <= 0.0:
		p.wait = dice.randf_range(3.0, 6.0)
		# Round about, and never far from where the Lead Rat is going.
		var about: Vector3 = lead.position + colony.heading * 12.0 if gap > 30.0 else p.position
		for k in 6:
			var at := about + Vector3(dice.randf_range(5.0, 11.0), 0, 0).rotated(Vector3.UP, dice.randf() * TAU)
			if not colony.nav.is_blocked_xy(at.x, at.z) and crowd.minds.paths.steps_at(at) >= 0:
				p.spot = at
				break
	p.velocity = crowd.minds._approach(p, p.spot, p.position.distance_to(p.spot), 2.1 * slow) if gap > 30.0 else crowd.minds.steer(p, p.spot, 2.1 * slow)


## What they leave when they die of it.
func _burst(t: Trophy) -> void:
	InkEffects.play(get_tree(), &"plague_death", t.at)
	GameFeel.hitstop(get_tree(), 0.07, 0.2, 1)
	match t.family:
		"Brood":
			scene.effects.birth(4, t.at)
			InkEffects.play(get_tree(), &"endless_litter", t.at)
		"Contagion":
			InkEffects.play(get_tree(), &"endless_rupture", t.at, Vector3.ZERO, 4.0)
			scene.effects.pulse(t.at, 4.0, 40.0 * scene.effects.arms.scale_damage())


# ------------------------------------------------------------------ what is seen
## What lies outside the picture and is worth a mark, the nearest first.
func beyond() -> Array:
	var out := []
	for s in sites:
		if s.sign_ and s.state in ["stands", "reward", "pays", "failed"]:
			out.append({"at": s.at + Vector3.UP * 3.0, "board": s.sign_, "texture": s.sign_.texture, "metres": s.at.distance_to(lead.position), "stirs": s.state == "reward"})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.metres < b.metres)
	out.resize(mini(out.size(), 3))
	var best: Trophy
	for t in trophies:
		if t.sign_ and t.state != "taken" and not t.of_boss and t.at.distance_to(lead.position) < 60.0 and (best == null or t.state == "lies"):
			best = t
	if best:
		out.append({"at": best.at + Vector3.UP, "board": best.sign_, "texture": best.sign_.texture, "metres": best.at.distance_to(lead.position), "stirs": best.state == "lies"})
	return out


func _draw(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	figures.begin()
	marks.offering_heads.clear()
	movement.show_travel(figures)
	RenderingServer.global_shader_parameter_set(&"endless_lead_at", lead.position + Vector3.UP * lead._visual.position.y)
	var beat := floori(_clock * 12.0)
	var calm := UiKit.reduce_motion()
	var zoom := clampf(scene.view_rect().size.x / 44.0, 1.0, 1.9)
	var toppling: Array[Vector2i] = []
	for s in sites:
		var near_it: bool = crowd.in_sight(s.at, 10.0)
		var falls := s.state == "gone" and s.kind != "bonfire" and s.left > 0.62 and not calm
		if s.sign_:
			s.sign_.visible = near_it and (s.state != "gone" or falls)
		if s.fire:
			s.fire.visible = near_it and s.state in ["reward", "takes", "gone"]
			if s.fire.visible:
				_draw_fire(s, camera, beat, calm)
		if not near_it:
			continue
		var tall := _draw_site(s, beat, calm)
		if s.sign_ and s.sign_.visible:
			s.sign_.fill = s.progress
			if s.state in ["reward", "takes"]:
				var rise := 1.0 if calm else clampf(floorf((0.6 - s.left) * 12.0) / 7.0, 0.0, 1.0)
				s.sign_.stand(s.prize + Vector3.UP * (0.25 + 1.3 * zoom * rise), camera, zoom)
				continue
			# Smaller while the Lead Rat is where it hangs.
			var clear := smoothstep(2.0, 5.5, lead.position.distance_to(s.at + Vector3(0, 0, -3.6)))
			var board_at := s.at + Vector3(-3.1 if s.kind == "bonfire" else -1.65, tall + 0.5 * zoom, -2.8 * zoom)
			var scale_ := zoom * lerpf(0.68, 1.0, clear)
			if falls:
				var step_ := mini(6, floori((1.2 - s.left) * 12.0))
				var drop: float = [0.0, 0.04, 0.13, 0.34, 0.65, 1.0, 0.94][step_]
				board_at = board_at.lerp(s.at + Vector3(0, 0.75, 0.22), drop)
				s.sign_.stand(board_at, camera, scale_ * (1.0 - 0.37 * drop), -0.95 * drop)
				toppling.append(s.cell)
			else:
				s.sign_.stand(board_at, camera, scale_)
			figures.bar("pole", s.at + Vector3(-2.2, 0, -2.0), board_at, 0.17)
	for cell: Vector2i in scene.chunks:
		if not ruins.has(cell):
			continue
		var place: Vector3 = ruins[cell][1]
		if crowd.in_sight(place, 6.0) and not _burning(cell):
			var resting := Transform3D(Basis(Vector3.UP, 0.27 * (cell.x % 5)), place)
			figures.place("ruin", resting)
			if not toppling.has(cell) and ruins[cell][2] != "gallows":
				figures.place("broken/" + str(ruins[cell][2]) + str(ruins[cell][0]), resting)
	for t in trophies:
		_draw_trophy(t, camera, lerpf(1.0, zoom, 0.7), beat, calm)
	for i in range(_thrown.size() - 1, -1, -1):
		var f := _thrown[i]
		f.t += delta
		if f.t > 0.62:
			f.site.landed = mini(PYRE_BODIES, f.site.landed + 1)
			_thrown.remove_at(i)
			continue
		var u := floorf(f.t * 12.0) / 7.44
		var at: Vector3 = (f.from as Vector3).lerp(_heaped(f.site, f.k).origin, u) + Vector3.UP * sin(u * PI) * (1.0 if calm else 3.2)
		figures.place("body", Transform3D(Basis.from_euler(Vector3(-1.3 if calm else u * 7.0, f.k * 1.3, 1.2)).scaled(Vector3.ONE * 0.72), at))
	figures.finish()


## At its held half-time pose the existing wave crest lies at 79% of its radius.
func _process(_delta: float) -> void:
	if not figures or sites.is_empty() or scene.director.has_ended():
		return
	var vfx := InkEffects.get_vfx(get_tree())
	if vfx == null:
		return
	for s in sites:
		if s.state in ["stands", "failed", "pays"] and crowd.in_sight(s.at, RADIUS[s.kind]):
			vfx.areas.hold(vfx.Areas.Kind.WAVE, s.at, float(RADIUS[s.kind]) / 0.79, Woodcut.BONE_COLOR)


func rarity(s: Site) -> String:
	return "Cursed" if s.shown >= CURSED_COUNT else "Rare" if s.shown >= RARE_COUNT else "Common"


func quest_line() -> String:
	var nearest_site: Site
	var nearest_gap := 32.0
	for s in sites:
		var gap := s.at.distance_to(lead.position)
		if gap < nearest_gap and s.state != "gone":
			nearest_gap = gap
			nearest_site = s
	if nearest_site == null:
		return ""
	var s := nearest_site
	var title: String = {"landmark": "Landmark", "altar": "Rat Altar", "bonfire": "Plague Bonfire", "gallows": "Gallows"}[s.kind]
	if s.state == "failed":
		return "%s   ·   %s" % [title, s.failure]
	if s.state in ["reward", "takes"]:
		if scene.quiet_until > scene.director.elapsed and is_finite(scene.quiet_until):
			return "%s   ·   Reward in %d s" % [title, ceili(scene.quiet_until - scene.director.elapsed)]
		return "%s   ·   Take the %s" % [title, rarity(s) + " reward" if s.kind == "gallows" else "reward"]
	match s.kind:
		"landmark":
			if s.sent:
				return "Kill the keepers   %d / %d" % [s.shown, KEEPER_COUNT]
			return "Landmark   ·   Stand in the ring   %.1f / 2 s" % (2.0 * s.progress)
		"altar":
			if s.state == "pays":
				return "Rat Altar   ·   Adults given   %d / %d" % [s.price - _given.size(), s.price]
			var give: String = scene.perks[s.tribute].title if scene.perks.has(s.tribute) else "a held Perk"
			return "Hold %s   ·   %s + %d Adults for %s   ·   %d%%" % [UiKit.prompt("door"), give, s.price if s.price else cost(), s.family, floori(100 * s.progress)]
		"bonfire":
			return "Plague Bonfire   ·   Hold the ring   %d%%" % floori(100 * s.progress)
		"gallows":
			return "Kill in the Gallows ring   ·   %d s   ·   %d kills   ·   1 Common / %d Rare / %d Cursed" % [maxi(0, ceili(s.left)) if s.sent else int(TRIAL), s.shown, RARE_COUNT, CURSED_COUNT]
	return ""


func _burning(cell: Vector2i) -> bool:
	for s in sites:
		if s.cell == cell and s.kind == "bonfire":
			return true
	return false


## How tall it stands.
func _draw_site(s: Site, beat: int, calm: bool) -> float:
	match s.kind:
		"gallows":
			if s.state != "gone":
				var cross := s.at + Vector3.UP * 3.8
				for x in [-1.4, 1.4]:
					figures.bar("pole", s.at + Vector3.RIGHT * x, cross + Vector3.RIGHT * x, 0.35)
				figures.bar("pole", cross - Vector3.RIGHT * 1.8, cross + Vector3.RIGHT * 1.8, 0.42)
				figures.place("body", Transform3D(Basis.IDENTITY, cross - Vector3.UP * 1.8))
			return 3.8
		"landmark":
			if s.state in ["reward", "gone"]:
				return 3.0
			var key := "landmark/" + s.family
			figures.place(key if Meshes.FAMILIES.has(s.family) else "landmark/Glutton", Transform3D(Basis.IDENTITY, s.at))
			for k in ceili((1.0 - s.progress) * 5.0):
				var a := -2.4 + k * 1.2
				var wave := 0.0 if calm else 0.14 * float((beat / 3 + k) % 2)
				figures.place("stake", Transform3D(Basis(Vector3.RIGHT, -0.55) * Basis(Vector3.BACK, 0.06 * (k - 2)) * Basis(Vector3.UP, wave), s.at + Vector3(sin(a) * 3.1, 0, cos(a) * 2.2)))
			return 3.3
		"altar":
			if s.state == "gone":
				return 2.6
			figures.place("altar", Transform3D(Basis.IDENTITY, s.at))
			if s.state == "pays":
				_draw_offerings(s, calm)
			for k in (4 if s.state != "stands" else floori(s.progress * 4.99)):
				figures.place("candle%d" % (0 if calm else (beat / 2 + k) % 2), Transform3D(Basis.from_scale(Vector3.ONE * 1.5), s.at + Meshes.CANDLES[k]))
			return 2.6
	figures.place("pyre", Transform3D(Basis.IDENTITY, s.at))
	for k in s.landed:
		figures.place("body", _heaped(s, k + 1))
	return 3.4


func _draw_fire(s: Site, camera: Camera3D, beat: int, calm: bool) -> void:
	var drawing := 0 if calm else (beat / 2) % 3
	var print_ := Sign.fire(drawing)
	if s.fire.texture != print_:
		s.fire.texture = print_
		s.fire.material_override.set_shader_parameter("board", print_)
	var size_ := 1.0
	if s.state == "lit":
		size_ = clampf(floorf((1.0 - s.left) * 5.0) / 5.0, 0.3, 1.0)
	elif s.state == "gone":
		size_ = clampf(ceilf(s.left) / 6.0, 0.24, 1.0)
	var foot := s.at + Vector3(0.13, 1.1, -0.4)
	s.fire.stand(foot + camera.global_basis.y * (1.84 * size_), camera, size_)


func _heaped(s: Site, k: int) -> Transform3D:
	var n := (k - 1) % PYRE_BODIES
	if n == 0:
		# The first victim slumps against the stake. Later bodies bank around it.
		return Transform3D(Basis(Vector3.BACK, -0.23) * Basis(Vector3.RIGHT, -0.45), s.at + Vector3(0.12, 0.65, -0.55))
	var layer := (n - 1) / 5
	var a := n * 2.399963
	var r := 1.86 - 0.36 * layer
	var foot := s.at + Vector3(cos(a) * r, 0.30 + 0.48 * layer, sin(a) * r * 0.82)
	var lie := Basis(Vector3.UP, -a - 0.9 + 0.24 * (n % 3)) * Basis(Vector3.RIGHT, -1.25 - 0.16 * (n % 3))
	return Transform3D(lie.scaled(Vector3.ONE * 0.92), foot)


func _draw_trophy(t: Trophy, camera: Camera3D, zoom: float, beat: int, calm: bool) -> void:
	if t.sign_ == null:
		return
	t.sign_.visible = crowd.in_sight(t.at, 6.0)
	if not t.sign_.visible:
		return
	var swing := 0.0 if calm else 0.07 * float((beat / 2) % 3 - 1)
	var shoulder := camera.global_basis.x * (2.9 * zoom) if t.of_boss else Vector3.ZERO
	if t.state == "worn":
		var high := t.at + Vector3(0, t.tall, -0.1) + shoulder
		if t.of_boss:
			# The boss already has a face and a Cleanse shield above the hat.
			# Sling the hide from a staff on the outside shoulder.
			figures.bar("pole", t.at + Vector3.UP * (t.tall * 0.52) + shoulder * 0.4, high, 0.16)
		else:
			if t.person.held:
				t.sign_.hide()
				return
			figures.place("pole", Transform3D(Basis.from_scale(Vector3(0.09, t.tall * 0.62, 0.09)), t.at + Vector3(0, t.tall * 0.66, -0.12)))
		t.sign_.stand(high, camera, zoom, swing)
		return
	if t.state == "taken":
		var fold := 1.0 if calm else clampf(floorf((0.3 - t.left) * 12.0) / 3.0, 0.0, 1.0)
		var home := t.at.lerp(lead.position, fold * fold) + Vector3.UP * (1.35 + sin(fold * PI) * 0.6)
		t.sign_.stand(home, camera, zoom * lerpf(1.0, 0.2, fold), fold * 0.6)
		return
	var u := floorf(clampf(t.drop / 0.5, 0.0, 1.0) * 6.0) / 6.0
	if t.state == "lies":
		figures.place("pole", Transform3D(Basis(Vector3.BACK, 0.12).scaled(Vector3(0.1, 1.2, 0.1)), t.at + Vector3(0, 0.5, 0)))
	var beats := 1.1 if t.state == "lies" and not calm and (beat / 4) % 2 else 1.0
	t.sign_.stand(t.at + Vector3(0, lerpf(t.tall, 1.35, u * u), 0) + shoulder * (1.0 - u), camera, zoom * beats, 0.27 if t.state == "lies" else lerpf(swing, -0.32, u))
