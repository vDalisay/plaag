extends Node3D
## The places and people of a run that are worth walking to: family Landmarks that
## fall with their keepers, Rat Altars, Plague Bonfires, and the Trophies elites
## and Exterminators wear. Two or three places stand at any time, in different
## directions and of different families, each under a board that can be read over
## the roofs and at the edge of the picture.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const Meshes := preload("res://scripts/modes/endless/rite_meshes.gd")
const Moves := preload("res://scripts/modes/endless/move_meshes.gd")
const Art := preload("res://scripts/modes/endless/site_art.gd")
const Sign := preload("res://scripts/modes/endless/rite_sign.gd")
const Forsaking := preload("res://scripts/modes/endless/forsaking.gd")
const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Chunk := preload("res://scripts/town/chunk.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")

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
const UNCOMMON_COUNT := 8
const RARE_COUNT := 18
const LEGENDARY_COUNT := 30
const HOLD := 0.9               # seconds to hold the Altar trade
const PYRE_REACH := 9.5
const THROWN := 24
const PYRE_BODIES := 14
const BURNS := 26.0
const ELITE_FIRST := 62.0
const ELITE_MIN_GAP_EARLY := 45.0
const ELITE_MIN_GAP_LATE := 25.0
const ELITE_GAP_SHRINK_BY := 780.0
const ELITE_TWO_AFTER := 540.0
const ELITE_EXTRA_GAP := 12.0
const ELITES := 2
const TAKE := 1.7
const FAMILY_ROLES := {
	"Brood": ["washerwoman", "baker"], "Carrion": ["sweeper", "carpenter"], "Contagion": ["pilgrim", "flagellant"],
	"Frenzy": ["carpenter", "market_seller"], "Glutton": ["baker", "water_carrier"],
}
const Elite := preload("res://scripts/modes/endless/elites.gd")
const GNAW_TIME := 0.8
var roster := preload("res://scripts/modes/endless/elite_roster.gd").new(self)
const BONFIRE := [["skull", 50, 50, 0.84]]

class Site extends RefCounted:
	var space := 1.22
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
	var thrown := 0
	var state := "stands"        # stands, failed, reward, takes, gone
	var left := 0.0
	var away := false            # the Lead Rat has to leave and come back
	var sign_: MeshInstance3D

class Trophy extends RefCounted:
	var kind := ""
	var fight: Elite
	var perk := ""
	var family := ""
	var band: RefCounted
	var person: Node
	var boss: Node3D
	var of_boss := false
	var at := Vector3.ZERO
	var named := false
	var state := "worn"          # then falls, lies, gnaw, taken
	var left := 0.0
	var drop := 0.0
	var tall := 3.0
	var sign_: MeshInstance3D
	var anointed := false        # two Elites' attacks; leaves two Trophies' worth
	var journeyman := false      # a lesser Exterminator's

var movement := preload("res://scripts/modes/endless/movement.gd").new()
var scene: Node
var crowd: Node
var lead: Node3D
var colony: Node
var marks: Control = preload("res://scripts/modes/endless/rite_marks.gd").new()
var figures: Node3D
var art := Art.new()
var dice := RandomNumberGenerator.new()
var sites: Array[Site] = []
var trophies: Array[Trophy] = []
var ruins := {}                  # cell -> [family, place, kind]
var asking := ""                 # the outstanding picker transaction
var paused := false              # the checks place their own
var taken := {"landmark": 0, "altar": 0, "bonfire": 0, "gallows": 0, "elite": 0, "boss": 0}
var _asked: Site
var _gone: Array[String] = []    # families of late
var _thrown: Array[Dictionary] = []
var _next := FIRST
var _next_elite := ELITE_FIRST
var _elites_due := 0
var _last_elite_at := -INF
var _elite_retry_at := 0.0
var _last_altar := 0.0
var _last_gallows := -60.0
var _last_fire := 0.0
var _last_dead := 0
var _clock := 0.0
var _drawn_at := 0.0
var _last_pose := -1


var discoveries := preload("res://scripts/modes/endless/discoveries.gd").new()


func setup(owner_scene: Node) -> void:
	scene = owner_scene
	prizes.game = scene
	crowd = scene.crowd
	lead = scene._rat
	colony = scene._colony
	movement.setup(scene)
	lead.movement = movement
	dice.seed = hash([scene.world_seed, "rites"])
	marks.rites = self
	scene.director.payout.connect(_died)
	add_child(discoveries)
	discoveries.setup(self)
	# In the performance comparison the second run of each pair keeps the
	# live sites and trades but draws none of their geometry.
	var compare := "--perf-compare-rites" in OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless" or compare and int(Engine.get_meta("probe_run", 0)) % 2 == 1:
		return
	figures = Figures.new()
	add_child(figures)
	art.setup(self, figures)
	figures.pool("pole", Meshes.pole(figures), 12)
	for k in Moves.PACK_POSES.size():
		var body := Rats.little(figures, Moves.PACK_POSES[k], 1.0)
		for surface in body.get_surface_count():
			var ink: ShaderMaterial = body.surface_get_material(surface)
			while ink:
				ink.set_shader_parameter("window_radius", 0.0)
				ink.set_shader_parameter("lift", 7.0)
				if ink.next_pass == null:
					ink.set_shader_parameter("rim_width", 0.11)
				ink = ink.next_pass
		figures.pool("leaper%d" % k, body, 16)
	for family: String in scene.lean.families:
		for shape in ["landmark", "altar"]:
			var print_ := Sign.print_of(shape, family, Sign.emblem_of(family))
			figures.pool("broken/" + shape + family, Meshes.broken_board(figures, print_), 8)
	for shape in ["bonfire", "gallows"]:
		figures.pool("broken/" + shape, Meshes.broken_board(figures, Sign.print_of(shape, "", BONFIRE)), 8)


func _exit_tree() -> void:
	# Active Bands keep their company alive. Release the other side on a restart.
	for s in sites:
		s.band = null
	for t in trophies:
		t.band = null
	Sign.flush(true)
	Art.Plates.rest()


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
		return Emblems.EMBLEMS[about][0][0] if Emblems.EMBLEMS.has(about) else Sign.emblem_of(scene.perks[about].source)[0][0]
	return Sign.emblem_of(about)[0][0]


## Keep the print seen in the street on its reward hand, even after the
## carrier or the site has gone. Both are impressions of the same block.
func reward_print(reason: String, about: String) -> Dictionary:
	if about == "" or not figures:
		return {}
	if reason == "Exterminator" and scene.perks.has(about):
		var family: String = scene.perks[about].source
		return {"board": Sign.print_of("trophy", about, Emblems.EMBLEMS.get(about, Sign.emblem_of(family)))}
	if reason == "Landmark":
		return {"board": Sign.print_of("prize", about, Sign.emblem_of(about))}
	return {}


func wanted() -> int:
	return 2 if scene.director.elapsed < MORE else 3


## A place ahead of the player where nobody has been, as far round from the
## others as there is.
func reserve(kind: String, heading := Vector3.ZERO) -> Site:
	var family := "" if kind in ["bonfire", "gallows"] else _family_for(kind)
	if kind == "altar" and family == "" and scene.patrons.is_empty():
		return null
	var best := Vector2i.ZERO
	var best_score := -INF
	for attempt in 40:
		var way := Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU)
		if heading.length_squared() > 0.1:
			way = heading.normalized().rotated(Vector3.UP, dice.randf_range(-0.58, 0.58))
		var cell: Vector2i = scene.coordinate_at(lead.position + way * (dice.randf_range(NEAR, FAR) + 2.0 * attempt * float(heading != Vector3.ZERO)))
		if scene.squares.parcels.has(cell) or scene.reservations.has(cell) or scene.explored.has(cell) or scene.chunks.has(cell) or scene.active and scene.active.coordinate == cell:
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
		s.sign_ = Sign.new(Sign.print_of(kind, s.family, Sign.emblem_of(s.family) if s.family != "" else BONFIRE))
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
	if now > ALTAR_FROM and not live.has("altar") and now - _last_altar > 70.0 and _can_offer():
		return "altar"
	if now > BONFIRE_FROM and not live.has("bonfire") and now - _last_fire > 95.0:
		return "bonfire"
	return "landmark"


## Its street is being furnished: a wall stands where the thing will.
func dress(chunk: Node3D) -> void:
	discoveries.dress(chunk)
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


## Widen the drawn boundary and the actual test together. Once the Colony is
## inside, deaths must never pull the boundary out from under a holding player.
func yard_scale() -> float:
	var count := float(colony.sim.rat_count())
	return 1.22 + 0.43 * sqrt(clampf((count - 12.0) / 988.0, 0.0, 1.0))


func radius(s: Site) -> float:
	return float(RADIUS[s.kind]) * s.space


func _step(s: Site, delta: float) -> void:
	s.space = maxf(s.space, yard_scale())
	var gap := s.at.distance_to(lead.position)
	s.left -= delta
	match s.state:
		"stands":
			if gap > FORGET:
				_forget(s)
				return
			if s.away and gap > radius(s) + 1.0:
				s.away = false
			match s.kind:
				"landmark": _keep(s, gap, delta)
				"altar": _hold(s, gap, delta)
				"bonfire", "gallows": _trial(s, gap, delta)
		"failed":
			if gap > FORGET:
				_forget(s)
			elif s.left <= 0.0 and gap > radius(s):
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
				else:
					s.enter = true
		"gone":
			if s.left <= 0.0:
				scene.unvisited.erase(s.cell)
				_remove(s)


# ------------------------------------------------------------------ Landmarks
func _keep(s: Site, gap: float, delta: float) -> void:
	if not s.sent:
		if gap > radius(s) or not scene.chunks.has(s.cell):
			s.progress = 0.0
			return
		s.progress = minf(1.0, s.progress + delta / 2.0)
		if s.progress < 0.99999:
			return
		s.sent = true
		s.awake = true
		s.total = KEEPER_COUNT
		s.band = _band("keepers", s, FAMILY_ROLES.get(scene.lean.CLIMATE.get(s.family, s.family), ["carpenter"]), 0.62)
		_recruit(s, s.total)
	if gap > radius(s) * 3.0:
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
			point = s.at + radial * (radius(s) + 0.8)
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
	band.gain = gain / (1.0 + 0.16 * maxf(0.0, scene.director.town_minutes() - 1.0))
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
func post(p: Person, _delta: float, slow: float) -> void:
	if p.band.company is Trophy:
		p.band.company.fight.walk(slow)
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
var prizes := preload("res://scripts/modes/endless/site_offers.gd").new()
var landmark_at := Vector3.ZERO

func cost(tier := PerkDef.Tier.COMMON) -> int:
	return prizes.cost(tier)


func paying() -> bool:
	return lead.gnawing or prizes.active()


func offer_discovery(kind: String, key: String, title: String, family: String, at: Vector3) -> bool:
	return prizes.discovery(kind, key, title, family, at)


func _can_collect() -> bool:
	return not lead.is_dead and not lead.gnawing and _asked == null and scene.requests.is_empty() and not scene.picker.visible \
			and not scene.awakening.playing() and not scene.church.holds_page() and scene.director.elapsed >= scene.quiet_until


func _can_offer() -> bool:
	return not scene.patrons.is_empty() or not Forsaking.givable(scene).is_empty()


func _hold(s: Site, gap: float, delta: float) -> void:
	if gap > radius(s) or s.away or not _can_collect() or not Input.is_action_pressed("door"):
		s.progress = 0.0
		return
	s.progress = minf(1.0, s.progress + delta / HOLD)
	if s.progress < 0.99999:
		return
	if not _can_offer():
		_fail(s, "No Perk to trade")
		return
	s.state = "takes"
	s.prize = s.at
	_asked = s
	prizes.altar(s)


## Perks of a family an Altar could give now.
func _offers(family: String) -> Array:
	return scene.shuffled(func(perk: PerkDef) -> bool: return perk.source == family and not perk.cursed)


# ------------------------------------------------------------------ the Bonfire
func _trial(s: Site, gap: float, delta: float) -> void:
	var inside := gap <= radius(s)
	if not s.sent:
		if not inside or not scene.chunks.has(s.cell):
			return
		s.sent = true
		s.awake = true
		s.left = TRIAL
		s.band = _band("keepers", s, ["carpenter", "pilgrim"], 0.8)
	if s.kind == "gallows":
		if gap > radius(s) * 2.0:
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
	# The player deliberately stepped onto the prize. The Blight cooldown
	# must not postpone this hand until the player has left the site.
	scene.choice_after = scene.director.elapsed
	if s.kind == "landmark":
		landmark_at = s.at
		scene.rerolls += 1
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
		if s.kind == "gallows" and s.sent and s.state == "stands" and s.at.distance_squared_to(pos) <= radius(s) * radius(s):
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
	return offer_ in ["Movement", "Plague Bonfire", "Gallows"]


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
			if not scene.sources.fits(option[1], hand):
				continue
			hand.append(option[1])
			if hand.size() == scene.CARDS:
				break
		terms = {"title": "Plague Bonfire: burn one for this run", "mark": "skull", "free": true}
	elif reason == "Gallows":
		asking = "gallows"
		var tier := gallows_tier(s)
		hand = prizes.gallows(tier)
		var safe := hand.any(func(p: PerkDef) -> bool: return not p.cursed)
		terms = {"title": "Gallows  ·  " + PerkDef.TIERS[hand[0].tier if hand.size() else tier], "must": safe, "free": not safe, "leave_label": "Take 3 Bones"}
	else:
		return
	if hand.is_empty():
		scene.director.bones += 3
		scene.get_node("HUD").show_bones_drop(3)
		asking = ""
		_asked = null
		_done(s)
		return
	if s.sign_:
		terms.board = s.sign_.texture
	terms.action = asking
	terms.place = s.at + Vector3.UP
	scene.picker.present(hand, stacks, reason, scene.rerolls, scene.skips, scene.recipes, scene.perks, 1, terms)


## True when this choice ends here without granting a Perk.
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
			if id.is_empty() and not scene.picker.offers.is_empty():
				scene.director.bones += 3
			_asked = null
			_done(s)
			return id == ""
	return false


# ------------------------------------------------------------------ Trophies
func dress_boss(boss: Node3D) -> String:
	var options: Array = scene.trophy_pool()
	if options.is_empty():
		return ""
	return _boss_trophy(boss, options[0][1]).perk


func _boss_trophy(boss: Node3D, perk: PerkDef) -> Trophy:
	var t := Trophy.new()
	t.perk = perk.id
	t.family = perk.archetype
	t.boss = boss
	t.of_boss = true
	t.tall = 7.6
	_board(t, 2.6)
	trophies.append(t)
	return t


## The Ring is decided at death, after any hands taken during the fight.
func drop_wrath(boss: Node3D, perk: PerkDef) -> void:
	if not perk:
		scene.grant_trophy("") # Every eligible Perk is at its limit.
		return
	var t := _boss_trophy(boss, perk)
	t.at = boss.position
	t.state = "falls"


## A Journeyman wears a Perk as an Elite does, not a rare one (elite_roster.gd).
func dress_journeyman(boss: Node3D) -> String:
	var options: Array = scene.shuffled(roster.wearable)
	if options.is_empty():
		return ""
	var t := Trophy.new()
	t.perk = options[0][1].id
	t.family = options[0][1].archetype
	t.boss = boss
	t.of_boss = true
	t.journeyman = true
	t.tall = 6.4
	_board(t, 2.3)
	trophies.append(t)
	return t.perk


func _board(t: Trophy, wide: float) -> void:
	if not figures:
		return
	t.sign_ = Sign.new()
	t.sign_.size = wide
	t.sign_.hide()
	add_child(t.sign_)
	Sign.attach(t.sign_, "trophy", t.perk, Emblems.EMBLEMS.get(t.perk, Sign.emblem_of(t.family)))


func elite_min_gap(now: float) -> float:
	return lerpf(ELITE_MIN_GAP_EARLY, ELITE_MIN_GAP_LATE, clampf(now / ELITE_GAP_SHRINK_BY, 0.0, 1.0))


func elite_cap(now: float) -> int:
	return 1 if now < ELITE_TWO_AFTER else ELITES


func _elites(delta: float) -> void:
	var now: float = scene.director.elapsed
	var living := 0
	for i in range(trophies.size() - 1, -1, -1):
		var t := trophies[i]
		living += int(not t.of_boss and t.state == "worn")
		_wear(t, delta)
	# The Vigilance director buys Elites; this gap timer is the old clock's.
	if paused or not scene.director.old_clocks:
		return
	var gap := elite_min_gap(now)
	if now >= _next_elite:
		_elites_due += 1
		_next_elite = maxf(_next_elite, now) + dice.randf_range(gap, gap + ELITE_EXTRA_GAP)
	if _elites_due <= 0 or living >= elite_cap(now):
		return
	if now - _last_elite_at < gap or now < _elite_retry_at:
		return
	if not scene.arrivals.ready("elite"):
		return
	if roster.promote():
		scene.arrivals.arrived("elite")
		_elites_due -= 1
	else:
		scene.arrivals.waiting.erase("elite")
		_elite_retry_at = now + 2.0


## One of those already in the street, out of the picture, wears something.
func wear(found: Person, perk: PerkDef, kind := "", at := Vector3.ZERO) -> Trophy:
	return roster.wear(found, perk, kind, at)


func _wear(t: Trophy, delta: float) -> void:
	t.left -= delta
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
				t.fight.clear(true)
				t.state = "falls"
				taken.elite += 1
				scene.motes.drop(t.at, 4.0)
				scene.finds.on_elite_death(t.at)
				if t.anointed:
					# Two Trophies' worth: the Perk it wears, and a second Find.
					scene.finds.on_anointed_death(t.at)
				# Now and then the King's signet, on its own die (church/signet.gd).
				scene.signet.on_elite_death(t.at)
				if scene.vigil:
					scene.vigil.fell(t)
				_burst(t)
				return
			if t.person.band != t.band or t.person.state == Person.AWAY:
				_unwear(t)
				return
			t.at = t.person.position
			if not t.named and crowd.in_sight(t.at) and t.at.distance_to(lead.position) < 18.0:
				t.named = true
				scene.get_node("HUD").toast(("The Anointed " if t.anointed else "The ") + t.kind)
			if not t.person.held and not Hourglass.held():
				t.fight.tick(delta)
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
				t.left = 45.0
				taken.boss += int(t.of_boss and not t.journeyman)
				InkEffects.play(get_tree(), &"stomp", t.at)
		"lies":
			var gap := t.at.distance_to(lead.position)
			if gap < TAKE and not lead.is_dead and not scene.picker.visible and _asked == null and not paying() and movement.left <= 0.0 and lead.leap_left <= 0.0:
				t.state = "gnaw"
				t.left = GNAW_TIME
				lead.begin_gnaw(t.at)
			elif t.left <= 0.0 and gap > 20.0 or gap > 90.0:
				_unwear(t)
		"gnaw":
			if t.left <= 0.0 and not lead.is_dead:
				lead.gnawing = false
				lead.is_feeding = false
				_take(t)
		"taken":
			if t.left <= 0.0:
				_unwear(t)


func _take(t: Trophy) -> void:
	t.state = "taken"
	t.left = 0.30
	scene.grant_trophy(t.perk, t.of_boss)


func _unwear(t: Trophy) -> void:
	if t.fight:
		t.fight.clear(true)
	t.band = null
	trophies.erase(t)
	if t.sign_:
		t.sign_.queue_free()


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
		if s.sign_ and s.state in ["stands", "reward", "failed"]:
			out.append({"at": s.at + Vector3.UP * 3.0, "board": s.sign_, "texture": s.sign_.texture, "metres": s.at.distance_to(lead.position), "stirs": s.state == "reward"})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.metres < b.metres)
	out.resize(mini(out.size(), 3))
	var best: Trophy
	for t in trophies:
		if t.sign_ and t.sign_.texture and t.state == "lies" and not t.of_boss and t.at.distance_to(lead.position) < 60.0 and best == null:
			best = t
	if best:
		out.append({"at": best.at + Vector3.UP, "board": best.sign_, "texture": best.sign_.texture, "metres": best.at.distance_to(lead.position), "stirs": best.state == "lies"})
	return discoveries.beyond() + out


func _draw(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	figures.begin()
	art.begin(camera)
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
			art.board(s)
		if not near_it:
			continue
		var tall := art.site(s, beat, calm)
		if s.sign_ and s.sign_.visible:
			s.sign_.prize = s.state == "reward"
			s.sign_.fill = 0.0 if s.state in ["reward", "takes"] else s.progress
			if s.state in ["reward", "takes"]:
				# Pulled off the street, swinging, then two drawings of it held up.
				var rise := 1.0 if calm else clampf(floorf((0.6 - s.left) * 12.0) / 7.0, 0.0, 1.0)
				var hop := 0.0 if calm or rise < 1.0 else 0.10 * float((beat / 4) % 2)
				var sway := 0.0 if calm else 0.35 * (1.0 - rise) + (0.04 if (beat / 4) % 2 else -0.03)
				s.sign_.stand(s.prize + Vector3.UP * (0.25 + 1.5 * zoom * rise + hop), camera, zoom * lerpf(0.55, 1.12, rise), sway)
				continue
			# Smaller while the Lead Rat is where it hangs.
			var clear := smoothstep(2.0, 5.5, lead.position.distance_to(s.at + Vector3(0, 0, -3.6)))
			var board_at := s.at + Vector3(-4.3 * art._skies, tall + 0.3 * zoom, -2.4 * zoom)
			var scale_ := zoom * lerpf(0.68, 1.0, clear)
			if falls:
				var step_ := mini(6, floori((1.2 - s.left) * 12.0))
				var drop: float = [0.0, 0.04, 0.13, 0.34, 0.65, 1.0, 0.94][step_]
				board_at = board_at.lerp(s.at + Vector3(0, 0.75, 0.22), drop)
				s.sign_.stand(board_at, camera, scale_ * (1.0 - 0.37 * drop), -0.95 * drop)
				toppling.append(s.cell)
			else:
				s.sign_.stand(board_at, camera, scale_, 0.42 if s.state == "failed" else 0.0)
			figures.bar("pole", s.at + Vector3(-3.7 * art._skies, 0, -1.8), board_at, 0.17)
	for cell: Vector2i in scene.chunks:
		if not ruins.has(cell):
			continue
		var place: Vector3 = ruins[cell][1]
		if crowd.in_sight(place, 8.0) and not _burning(cell):
			var resting := Transform3D(Basis(Vector3.UP, 0.27 * (cell.x % 5)), place + Vector3(-2.6, 0, 1.4))
			art.ruin(cell, ruins[cell])
			if not toppling.has(cell):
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
		var at: Vector3 = (f.from as Vector3).lerp(art._heaped(f.site, f.k).origin, u) + Vector3.UP * sin(u * PI) * (1.0 if calm else 3.2)
		art.figures_body(Transform3D(Basis.from_euler(Vector3(-1.3 if calm else u * 7.0, f.k * 1.3, 1.2)).scaled(Vector3.ONE * 0.85), at), f.k)
	figures.finish()


func _process(_delta: float) -> void:
	if not figures:
		return
	Sign.flush()
	art.turn()
	movement.art.follow(movement, figures)
	if sites.is_empty() or scene.director.has_ended():
		return
	var vfx := InkEffects.get_vfx(get_tree())
	if vfx == null:
		return
	for s in sites:
		if s.state in ["stands", "failed"] and crowd.in_sight(s.at, radius(s) + 1.0):
			art.yards(vfx, s)


func gallows_tier(s: Site) -> int:
	if s.shown >= LEGENDARY_COUNT:
		return PerkDef.Tier.LEGENDARY
	if s.shown >= RARE_COUNT:
		return PerkDef.Tier.RARE
	return PerkDef.Tier.UNCOMMON if s.shown >= UNCOMMON_COUNT else PerkDef.Tier.COMMON


func quest_line() -> String:
	var task := discoveries.quest_line()
	if not task.is_empty():
		return task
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
		return "%s   ·   Take the %s" % [title, PerkDef.TIERS[gallows_tier(s)] + " reward" if s.kind == "gallows" else "reward"]
	match s.kind:
		"landmark":
			if s.sent:
				return "%s   ·   Kill the keepers   %d / %d" % [s.family, s.shown, KEEPER_COUNT]
			return "%s more likely here   ·   Hold   %.1f / 2 s" % [s.family, 2.0 * s.progress]
		"altar":
			if not scene.patrons.is_empty():
				return "Hold %s   ·   Trade or renounce   ·   %d%%" % [UiKit.prompt("door"), floori(100 * s.progress)]
			return "Hold %s   ·   Preview %s trades   ·   %d%%" % [UiKit.prompt("door"), s.family, floori(100 * s.progress)]
		"bonfire":
			return "Hold the ring   %d%%" % floori(100 * s.progress)
		"gallows":
			var clock := maxi(0, ceili(s.left)) if s.sent else int(TRIAL)
			if s.shown == 0:
				return "Gallows   ·   %d s   ·   Kill one in the ring for a Perk" % clock
			var line := "Gallows   ·   %d s   ·   %d kills   ·   %s" % [clock, s.shown, PerkDef.TIERS[gallows_tier(s)]]
			if s.shown < UNCOMMON_COUNT:
				return line + "   ·   Blue at %d" % UNCOMMON_COUNT
			if s.shown < RARE_COUNT:
				return line + "   ·   Purple at %d" % RARE_COUNT
			if s.shown < LEGENDARY_COUNT:
				return line + "   ·   Legendary at %d" % LEGENDARY_COUNT
			return line
	return ""


func _burning(cell: Vector2i) -> bool:
	for s in sites:
		if s.cell == cell and (s.kind == "bonfire" or art.falling(s)):
			return true
	return false


## True when a Trophy should be drawn in the street (hidden while worn, by an Elite or a boss).
func trophy_shown(t: Trophy) -> bool:
	return t != null and t.state != "worn"


func _draw_trophy(t: Trophy, camera: Camera3D, zoom: float, beat: int, calm: bool) -> void:
	if t.sign_ == null:
		return
	if not trophy_shown(t):
		t.sign_.hide()
		return
	t.sign_.visible = t.sign_.texture != null and crowd.in_sight(t.at, 6.0)
	if not t.sign_.visible:
		return
	var swing := 0.0 if calm else 0.07 * float((beat / 2) % 3 - 1)
	t.sign_.prize = t.state == "lies"
	var shoulder := Vector3.ZERO if t.of_boss else camera.global_basis.x * 1.5 * zoom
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
