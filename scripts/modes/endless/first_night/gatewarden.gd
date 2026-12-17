extends Exterminator
## The Gatewarden (docs/plan/first-night.md, ADR 0012): the First Night's last
## lesson, a hard and simple man at the Town's gate. He keeps one rule the
## player can learn: every blow is marked on the ground before it falls, and
## after his blows he leans on his halberd. That is the opening, and the only
## time the Colony's bites go into him. Half-bitten he takes up his lantern,
## and his blows come late, long and burning.
## Once, as he takes up his lantern, and again whenever the Colony is down to
## LOW Adults, he goes up off the yard and over the wall and calls the Watch: cats
## off the wall and one guard out of the gate, each of whom dies into a litter, so
## the Colony grows again. When they are all dead he comes down on the Lead Rat
## out of the dark, marked on the ground, and kneels a moment over his halberd.
## Kept out of his reach for POUNCE_AFTER seconds, he leaps on the Lead Rat as he comes
## down after the Watch, so a Lead Rat that runs and leaves the Colony on him cannot
## keep him off (the user's call of 2026-12-11). Beaten, he is a great body: the Lead
## Rat that stands on him gorges at the full (max_gorge, colony.gd).
## Drawn in gatewarden_meshes.gd and posed by figure.gd; no Ward, no Contact.

signal called_watch
signal came_down

const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Prey := preload("res://scripts/modes/endless/prey.gd")
const Drawn := preload("res://scripts/modes/endless/bosses/gatewarden_meshes.gd")
const HarbourMark := preload("res://scripts/modes/endless/bosses/harbour_mark.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const FRAME := 1.0 / 12.0
const KIND := "gatewarden"
## He strikes from here, and walks in from farther.
const NEAR := 8.5
const PACE := 1.7
## [reach, half-angle] of each blow.
const CHOP := [6.2, 0.20]
const SWEEP := [4.9, 1.30]
const THRUST := [9.0, 0.13]
const HOOK := [9.0, 0.16]
const PULL_TIME := 0.25
const KNOCK_RADII := [2.5, 4.5, 6.5]
const KNOCK_SHAKE := [0.30, 0.35, 0.45]
const KNOCK_WARN := 0.95
## The burning oil round where his lantern comes down.
const RING := 2.6
const DASH := 7.0
const FIRE_TIME := 8.0
const SPENT := 2.5
## The most Adults one blow kills.
const MOST := 2
const SECOND := 50.0
## His lantern's warm light on the page (page.gdshader warm_at): how far it
## reaches (metres) and how far to his left it hangs.
const LAMP_REACH := 6.5
const LAMP_SIDE := 1.3
## The Watch he calls: so many cats, then one guard after CALL_GUARD seconds.
const LOW := 2
const CALL_GAP := 30.0
const CALL_CATS := 2
const CALL_GUARD := 1.6
## Each one called dies into this many pups, which grow up in QUICK seconds.
const CALL_PUPS := 3
const QUICK := 3.0
## Gone at least this long, at most this long whatever the Watch does.
const AWAY_LEAST := 3.0
const AWAY_MOST := 45.0
## His drop: the ring's radius, the seconds from its marking to the blow, how much
## of that it follows the Lead Rat, and how long he kneels open after it.
const DROP_RING := 3.0
const DROP_TIME := 1.75
const DROP_TRACK := 0.5
const LANDED := 1.6
## Out of his reach (NEAR) this long while he walks, he leaps on the Lead Rat.
const POUNCE_AFTER := 5.0
## The meals in him, beaten.
const MEALS := 8
## Bites glance off him but on his openings.
const GUARDED_CAP := 0.7
const OPEN_CAP := 9.0
## His rounds: blows, then he leans on his halberd.
const ROUNDS := [["chop", "sweep"], ["sweep", "chop"], ["chop", "chop", "sweep"]]
const ROUNDS_TWO := [["lantern", "delayed", "thrust"], ["thrust", "lantern", "sweep"],
	["delayed", "thrust", "lantern"], ["thrust", "hook"], ["delayed", "knock"]]

var figure: Figure
var colony: Colony
var action := "walk_in"
var duration := 1.0
var remaining := 1.0
var age := 0.0
var weak := false
var phase := 1
var heading := Vector3.LEFT
var focus := Vector3.ZERO
var zone: DangerZone
var _round := 0
var _blow := 0
var _from := Vector3.ZERO
var _lunge_again := false
var _pull_to := Vector3.INF
var _knocks: Array[DangerZone] = []
var _knock_hit := false
var _light: FireLight
var _page: ShaderMaterial
var _lamp := 0.0
## Where the Watch's guard comes out of the Town (the night sets it to the gate).
var gate_at := Vector3.INF
var calls := 0
var _called_once := false
var _down_at := -INF
var _cats: Array = []
var _hooks: Array = []
var _guards: Array = []
var _hidden := false
var _layer := 0
var _mask := 0
var _mature := -1.0
var _far_for := 0.0
var _pouncing := false
## His leaps at a Lead Rat that kept away (for the checks).
var pounces := 0
var playground_turn := Callable()
## Beaten, a body to eat (colony.gd reads these as it reads any body's).
var meals_left := 0
var max_meals := 0
var max_gorge := false


func _init() -> void:
	title = "The Gatewarden"
	walk_speed = PACE


func dress_kind() -> String:
	return KIND


func is_exposed() -> bool:
	return weak


func _build() -> void:
	colony = get_tree().get_first_node_in_group("colony") as Colony
	if DisplayServer.get_name() == "headless":
		return
	figure = Figure.new()
	_visual.add_child(figure)
	figure.setup(KIND)
	figure.infection = infection
	# His lantern lights the yard round him: you see him come.
	_light = FireLight.fire(1.2)
	_light.position = Vector3(0.0, 2.2, 0.0)
	add_child(_light)


func _tower() -> void:
	crown = Figure.SCALE[KIND] * 83.0
	infection.cleanse_rate = 0.08
	infection.gain_half = 6.0
	infection.gain_multiplier = 1.0
	infection.gain_cap = GUARDED_CAP
	infection.ward_left = 2.0


func _physics_process(delta: float) -> void:
	age += delta
	remaining = maxf(0.0, remaining - delta)
	if not is_beaten:
		_step(delta, lead_rat())
	if is_instance_valid(zone):
		zone.danger_time_left = maxf(remaining, 0.01)
	if figure:
		var t := 1.0 - remaining / maxf(duration, 0.01)
		figure.visible = action != "away" and not (action == "drop" and t < Drawn.DROP_SEEN)
		# Printed white only by the bites that go in, on his openings: a glancing bite
		# shows its deflection, and his blows are never lost under a flash.
		figure.infection = infection if weak else null
		var elapsed := duration - remaining
		# The third contact starts the opening. Keep its two drawings on
		# screen while the first two frames of that opening tick away.
		if action == "knock" or (action == "knock_rest" and elapsed < 2.0 * FRAME):
			if action == "knock_rest":
				elapsed += Drawn.KNOCKS[-1]
			figure.pose(global_position, heading, age - elapsed + knock_clock(elapsed), "knock", minf(elapsed / Drawn.KNOCKS[-1], 1.0), 0.0)
		else:
			figure.pose(global_position, heading, age, action, t, clampf(velocity.length() / 3.0, 0.0, 1.0))
	_glow(delta)


## The warm light round his lantern, the only warmth in the night: it comes up as
## he arrives and goes out with him.
func _glow(delta: float) -> void:
	if _page == null:
		var scene := get_tree().current_scene
		_page = scene.get("_ink_page") as ShaderMaterial if scene != null else null
		if _page == null:
			return
	var want := 0.0 if is_beaten or _hidden else 1.0
	_lamp = move_toward(_lamp, want, delta / (1.6 if is_beaten else 0.8))
	var at := global_position + Vector3.UP.cross(heading).normalized() * LAMP_SIDE
	_page.set_shader_parameter("warm_at", Vector4(at.x, at.z, LAMP_REACH, _lamp))


func _step(delta: float, lead: Node3D) -> void:
	if lead == null:
		velocity = Vector3.ZERO
		return
	var d := flat_dist(global_position, lead.global_position)
	match action:
		"walk_in":
			if d > 12.0 and age < 8.0:
				approach(lead.global_position, 3.0, delta)
				return
			velocity = Vector3.ZERO
			aim(lead.global_position)
			enter("entrance", 2.2)
			infection.ward_left = 2.2
			has_arrived = true
			arrived.emit()
			return
		"walk":
			_far_for = _far_for + delta if d > NEAR else 0.0
			if _far_for > POUNCE_AFTER and not playground_turn.is_valid():
				_pounce()
				return
			if d > NEAR - 1.5:
				approach(lead.global_position, walk_speed, delta)
			else:
				velocity = Vector3.ZERO
				aim(lead.global_position)
			if remaining <= 0.0:
				if playground_turn.is_valid():
					playground_turn.call(lead)
				elif d <= NEAR:
					_strike(lead)
			return
		"dash":
			var t := smoothstep(FRAME, duration, duration - remaining)
			global_position = _from.lerp(focus, t) + Vector3.UP * global_position.y
			Squares.crush(get_parent(), global_position, 1.0)
		"lunged":
			if _lunge_again and duration - remaining >= FRAME - 0.000001:
				_lunge_again = false
				move_and_collide(heading * 0.6)
		"hooked":
			if _pull_to.is_finite():
				_haul(lead, delta)
		"knock":
			_knock()
		"away":
			velocity = Vector3.ZERO
			if remaining <= 0.0 or (duration - remaining >= AWAY_LEAST and _watch_beaten()):
				_fall_on(lead)
			return
		"drop":
			# The ring follows the Lead Rat a while, then holds where he will land.
			if duration - remaining < duration * DROP_TRACK:
				focus = _inside(flat(lead.global_position))
				global_position = Vector3(focus.x, global_position.y, focus.z)
				if is_instance_valid(zone):
					zone.global_position = focus
					zone.set_circle(focus, DROP_RING, remaining)
	velocity = Vector3.ZERO
	if remaining <= 0.0:
		_land(lead)


## The next blow of his round, or, the round done, the opening.
func _strike(lead: Node3D) -> void:
	# Even if the Hook took the last Adult, finish its opening before the Watch.
	if action != "hooked" and colony and int(colony.adult_count) <= LOW and age - _down_at > CALL_GAP:
		_crouch()
		return
	var rounds: Array = ROUNDS if phase == 1 else ROUNDS_TWO
	var list: Array = rounds[_round % rounds.size()]
	if _blow >= list.size():
		_blow = 0
		_round += 1
		_spent()
		return
	var move: String = list[_blow]
	_blow += 1
	_swing(lead, move)


func _spent() -> void:
	enter("spent", SPENT, true)
	infection.gain_cap = OPEN_CAP


func _swing(lead: Node3D, move: String) -> void:
	aim(lead.global_position)
	match move:
		"chop":
			enter("chop", 1.05)
			arc(CHOP)
		"delayed":
			enter("delayed", 1.85)
			arc(CHOP)
		"sweep":
			enter("sweep", 0.95)
			arc(SWEEP)
		"thrust":
			enter("thrust", 0.85)
			arc(THRUST)
		"hook":
			enter("hook", 1.1)
			arc(HOOK)
		"knock":
			enter("knock", Drawn.KNOCKS[-1])
			_knock_hit = false
			_knock()
		"lantern":
			_from = flat(global_position)
			focus = _from + flat(lead.global_position - _from).limit_length(DASH)
			if not _clear(_from, focus):
				focus = _from
			focus = _inside(focus)
			enter("lantern", 1.15)
			circle(focus, RING + 0.6)


func _land(lead: Node3D) -> void:
	match action:
		"entrance":
			enter("walk", 0.4)
		"roar":
			if _called_once:
				enter("walk", 0.4)
			else:
				_crouch()
		"crouch":
			enter("leap", 0.5)
			Vfx.play(get_tree(), &"giant_land", global_position, Vector3.ZERO, 1.1)
			Impact.shake(lead, global_position, 0.25)
		"leap":
			_hide(true)
			if _pouncing:
				_drop_on(lead_rat() if lead_rat() != null else self)
			else:
				_call_watch()
				enter("away", AWAY_MOST)
		"drop":
			_come_down()
		"landed":
			_close()
			_grown()
			enter("walk", 0.3)
		"chop", "delayed":
			_hit(CHOP)
			enter("stuck", 0.6)
		"sweep":
			_hit(SWEEP)
			enter("swept", 0.45)
		"thrust":
			_hit(THRUST)
			_lunge_again = move_and_collide(heading * 1.6) == null
			enter("lunged", 0.6)
		"hook":
			_hit(HOOK)
			enter("hooked", 0.8)
		"knock":
			enter("knock_rest", 0.9, true)
			infection.gain_cap = OPEN_CAP
		"hooked", "knock_rest":
			_close()
			if playground_turn.is_valid():
				enter("walk", 0.35)
			elif _blow == 0:
				# The last forced playground blow had no round of its own.
				_spent()
			else:
				_strike(lead)
		"lantern":
			_from = flat(global_position)
			var keep := zone
			zone = null
			enter("dash", 0.42)
			zone = keep
		"dash":
			clear_zone()
			_burn()
			enter("smashed", 0.75)
		"spent":
			_close()
			enter("walk", 0.3)
		"stuck", "swept", "lunged", "smashed":
			enter("walk", 0.35)


## A blow costs the Colony the few it catches, at most MOST of them; the rest
## are thrown, or pulled in by the Hook.
func _hit(shape: Array) -> void:
	smash(zone)
	if action == "hook" and colony:
		var wounded := Impact.marked_boom(colony, zone, _wound(), MOST, 0.58)
		_catch(lead_rat(), wounded)
	clear_zone()
	if action != "hook" and colony:
		Impact._blow(colony, global_position, shape[0], shape[0] + 1.2, 6.0, _wound(), MOST, heading, shape[1], false)


func _catch(lead: Node3D, wounded: bool) -> void:
	_pull_to = Vector3.INF
	if lead and (wounded or lead.god_mode) and zone.danger_contains(lead.global_position) and flat_dist(global_position, lead.global_position) > 2.5:
		_pull_to = _inside(zone.danger_center + heading * 2.5)
		# His chase bounds extend west along the road. A rat already in
		# the yard must stay inside it even if he swung from that road.
		var night: Node = get_parent().get("first_night")
		if night:
			var yard: Rect2 = night.yard.fight_rect()
			if yard.has_point(Vector2(lead.global_position.x, lead.global_position.z)):
				_pull_to.x = maxf(_pull_to.x, yard.position.x)
	var sim := colony.sim
	if sim:
		for id in sim.rat_ids():
			var p := sim.rat_position(id)
			if sim.rat_state(id) < ColonySim.STATE_FUNNEL_IN and zone.danger_contains(p):
				var to := _inside(p.move_toward(zone.danger_center, 2.0))
				if _clear(p, to):
					sim.set_rat_position(id, to)


func _haul(lead: Node3D, delta: float) -> void:
	var left := PULL_TIME - (duration - remaining) + delta
	if left <= 0.0 or (lead.movement and lead.movement.untouchable()):
		_pull_to = Vector3.INF
		return
	var from := flat(lead.global_position)
	var shift := flat(_pull_to - from) * minf(delta / left, 1.0)
	# His line is gone. Stop short of another live warning or lingering oil.
	for mark in get_tree().get_nodes_in_group(DangerZone.GROUP):
		if not mark is DangerZone:
			continue
		var check_at := from + shift
		if mark is WeaponComponent.FirePatch:
			# A grazing step can cross the edge even with both ends clear.
			check_at = Geometry3D.get_closest_point_to_segment(mark.danger_center, from, check_at)
		if mark.danger_contains(check_at):
			_pull_to = Vector3.INF
			return
	if lead.move_and_collide(shift) or left <= delta:
		_pull_to = Vector3.INF


## Figure samples the middle of a drawing. Start a fresh drawing at each
## knock, never showing the first plant at 11/12 s or missing the last.
static func knock_clock(elapsed: float) -> float:
	var clock := elapsed
	for at: float in Drawn.KNOCKS:
		var strike := roundf(at / FRAME) * FRAME
		if elapsed < at:
			return minf(clock, strike - FRAME * 0.5)
		clock = strike + elapsed - at
	return clock


func _light_mgr() -> Light:
	return get_parent().church.light


## Overlapping tells, disjoint ground. Each mark keeps its own deadline.
func _knock() -> void:
	var elapsed := duration - remaining
	for i in Drawn.KNOCKS.size():
		var left: float = Drawn.KNOCKS[i] - elapsed
		if left > KNOCK_WARN + 0.000001:
			break
		if i == _knocks.size():
			var mark: DangerZone
			if i == 0:
				mark = world_zone("WardenKnock", global_position)
				mark.set_meta(&"priority_telegraph", true)
				mark.set_circle(global_position, KNOCK_RADII[i], left)
			else:
				var ring := HarbourMark.new()
				ring.name = "WardenKnock%d" % (i + 1)
				mark = ring.ring(self, KNOCK_RADII[i - 1], KNOCK_RADII[i])
				if not mark:
					# Never land an unprinted ring if the Light pool is full.
					enter("walk", 0.35)
					return
			_knocks.append(mark)
		var z := _knocks[i]
		if not z:
			continue
		z.danger_time_left = maxf(0.0, left)
		if z is HarbourMark:
			z.warn(1.0 - left / KNOCK_WARN)
		if left <= 0.0:
			smash(z)
			if colony:
				var wound := 0.0 if _knock_hit else _wound()
				if Impact.marked_boom(colony, z, wound, MOST, KNOCK_SHAKE[i]):
					_knock_hit = true
			z.retire()
			_knocks[i] = null


## A blow that lands takes a third of the Lead Rat.
func _wound() -> float:
	var lead := lead_rat()
	return float(lead.get("max_health")) / 3.0 if lead else 2.0


## The lantern comes down: its oil burns in a ring round him, and the rain puts
## it out (FIRE_TIME).
func _burn() -> void:
	Squares.crush(get_parent(), focus, RING)
	if colony:
		Impact.boom(colony, focus, RING, RING + 2.0, 7.0, _wound(), MOST + 1, false)
	var host := get_parent()
	for i in 10:
		var a := TAU * i / 10.0 + 0.3
		var fp := WeaponComponent.FirePatch.new()
		fp.name = "WardenOil_%d" % i
		fp.setup(_props, 0.95, FIRE_TIME + 0.25 * (i % 3), 0.3, 2.5)
		fp.position = focus + Vector3(cos(a), 0.0, sin(a)) * RING
		host.add_child(fp)


## Half-bitten, he throws the rats off him and takes up his lantern.
func _on_infection_changed(value: float) -> void:
	if is_beaten or phase != 1 or value < SECOND:
		return
	phase = 2
	_round = 0
	_blow = 0
	_close()
	enter("roar", 1.6)
	infection.ward_left = 1.6
	var here := flat(global_position)
	if colony:
		Impact.boom(colony, here, 0.0, 6.0, 4.5, 0.0, 0)
	var lead := lead_rat()
	if lead and flat_dist(lead.global_position, here) < 6.0:
		lead.call("knockback", here, 3.0)
	Impact.shake(lead, here, 0.4)
	Impact.jolt(lead, here, 0.8)
	Vfx.play(get_tree(), &"foe_ward", global_position, Vector3.ZERO, 3.6)


# ------------------------------------------------------------------ the Watch
## Down on his heels to go up over the wall.
## Kept away from too long: up, and down on the Lead Rat as after the Watch.
func _pounce() -> void:
	_far_for = 0.0
	_pouncing = true
	pounces += 1
	_crouch()


func _crouch() -> void:
	_close()
	enter("crouch", 0.55)
	infection.ward_left = 0.6


## Out of the picture he stops being there: nothing can bite him, nothing bumps
## into him, his lantern goes out.
func _hide(on: bool) -> void:
	if on == _hidden:
		return
	_hidden = on
	if on:
		remove_from_group("townsfolk")
		_layer = collision_layer
		_mask = collision_mask
		collision_layer = 0
		collision_mask = 0
	else:
		add_to_group("townsfolk")
		collision_layer = _layer
		collision_mask = _mask
	_shape.set_deferred("disabled", on)
	if _light:
		_light.visible = not on


## The cats come down off the wall either side of the gate, and one of the Watch
## out of it after them, after the Lead Rat. Each of them dies into a litter.
func _call_watch() -> void:
	_called_once = true
	calls += 1
	_cats.clear()
	_guards.clear()
	var scene := get_tree().current_scene
	if colony:
		_mature = colony.pup_maturity
		colony.pup_maturity = QUICK
	var b := wander_bounds.abs() if wander_bounds.has_area() else Rect2(global_position.x - 10.0, global_position.z - 8.0, 20.0, 16.0)
	var gate := gate_at if gate_at.is_finite() else Vector3(b.get_center().x, 0.0, b.position.y + 1.0)
	var prey: Node = scene.get("prey") if scene != null else null
	if prey != null:
		for i in CALL_CATS:
			var side := -1.0 if i % 2 == 0 else 1.0
			var at := Vector3(gate.x + side * (5.0 + 2.5 * (i / 2)), 0.0, gate.z + 0.6)
			for c: Node3D in prey.call("flock", "cat", at, 1):
				_cats.append(c)
				_hook(c.get("infection"), c)
	called_watch.emit()
	get_tree().create_timer(CALL_GUARD, false).timeout.connect(_call_guard.bind(gate, calls))


func _call_guard(gate: Vector3, call: int) -> void:
	if call != calls or not _hidden or not is_inside_tree():
		return
	var crowd: Node = get_tree().current_scene.get("crowd")
	if crowd == null:
		return
	var lead := lead_rat()
	var dir := flat((lead.global_position if lead else gate + Vector3.BACK) - gate).normalized()
	var band: RefCounted = crowd.call("new_band", "guards")
	band.hue_and_cry = true
	band.roused = true
	band.waiting = 1
	band.anchor = gate
	band.home = gate
	band.heading = dir
	crowd.get("bands").append(band)
	var p: Node3D = crowd.call("recruit", band, gate, Vector2.ZERO)
	# A grunt in a jack, not in plate: a Colony of two can have him.
	var inf: InfectionComponent = p.get("infection") as InfectionComponent
	if inf.has_meta("plated"):
		inf.remove_meta("plated")
		inf.gain_multiplier *= 5.0
	_hook(inf, p)
	_guards.append(band)
	Vfx.play(get_tree(), &"door_dust", gate, dir, 1.2)


## Its death breeds, while he is away: the people and animals are pooled, so the
## hook comes off when he comes down.
func _hook(inf: InfectionComponent, one: Node3D) -> void:
	var cb := _litter.bind(one)
	if one is StreetWalker:
		one.custom_death = true
	if not inf.died.is_connected(cb):
		inf.died.connect(cb, CONNECT_ONE_SHOT)
		_hooks.append([inf, cb, one])


func _unhook() -> void:
	for h: Array in _hooks:
		var inf: InfectionComponent = h[0]
		if is_instance_valid(inf) and inf.died.is_connected(h[1]):
			inf.died.disconnect(h[1])
		if h.size() > 2 and is_instance_valid(h[2]) and h[2] is StreetWalker:
			h[2].custom_death = false
	_hooks.clear()


## One of the Watch dies into a litter where it lies.
func _litter(one: Node3D) -> void:
	if colony == null or not is_instance_valid(one):
		return
	var at := flat(one.global_position)
	for i in CALL_PUPS:
		colony.spawn_pup(at)
	Vfx.play(get_tree(), &"endless_litter", at, Vector3.ZERO, 0.9)


func _watch_beaten() -> bool:
	for c: Variant in _cats:
		if is_instance_valid(c) and int(c.get("state")) != Prey.AWAY:
			return false
	for band: Variant in _guards:
		if int(band.get("waiting")) > 0 or int(band.get("living")) > 0:
			return false
	return true


## The Watch beaten (or kept waiting long enough), he comes down on the Lead Rat.
func _fall_on(lead: Node3D) -> void:
	_unhook()
	_drop_on(lead)


## The marked ring over the Lead Rat that follows it a while, then his fall into it.
func _drop_on(lead: Node3D) -> void:
	focus = _inside(flat(lead.global_position))
	global_position = Vector3(focus.x, global_position.y, focus.z)
	heading = flat(lead.global_position - global_position + Vector3.BACK * 0.1).normalized()
	enter("drop", DROP_TIME)
	circle(focus, DROP_RING)


func _come_down() -> void:
	smash(zone)
	clear_zone()
	_hide(false)
	if colony:
		Impact.boom(colony, focus, DROP_RING, DROP_RING + 2.0, 7.0, _wound(), MOST, false)
	var lead := lead_rat()
	if lead and flat_dist(lead.global_position, focus) < DROP_RING + 1.5:
		lead.call("knockback", focus, 3.5)
	Vfx.play(get_tree(), &"giant_land", focus, Vector3.ZERO, 2.0)
	Vfx.play(get_tree(), &"endless_crater", focus, Vector3.ZERO, 1.2)
	# A leap at a Lead Rat that kept away is not a coming back from the Watch: the
	# Watch's clock and its line are left alone.
	if not _pouncing:
		_down_at = age
		came_down.emit()
	_pouncing = false
	_far_for = 0.0
	# Knelt over his halberd in the ground: an opening as long as a spent one.
	enter("landed", LANDED, true)
	infection.gain_cap = OPEN_CAP


## The last litters up, his pups grow at the Colony's own pace again.
func _grown() -> void:
	if colony and _mature > 0.0:
		colony.pup_maturity = _mature
		_mature = -1.0


func _close() -> void:
	weak = false
	infection.gain_cap = GUARDED_CAP


func _on_bitten(_chunk: float) -> void:
	if is_beaten:
		return
	if weak:
		if figure and age - figure.struck > 0.47:
			figure.struck = age
		return
	# A bite that glances off, shown, so that the player sees why it did nothing.
	var now := RunClock.now_ms()
	if now - _last_deflect_ms >= 320:
		_last_deflect_ms = now
		Vfx.play(get_tree(), &"cleanse_deflect", global_position)


func _on_cleanse_broken() -> void:
	pass


func _on_beaten() -> void:
	clear_zone()
	_hide(false)
	_grown()
	weak = false
	_pouncing = false
	max_meals = MEALS
	meals_left = MEALS
	max_gorge = true
	add_to_group("boss_feast")
	add_to_group("corpses")
	enter("death", 1.6)
	velocity = Vector3.ZERO
	if _light:
		create_tween().tween_property(_light, "base_energy", 0.0, 1.6)


## A meal off him, beaten (Colony.take_meal); the last leaves the bones.
func take_meal() -> bool:
	if meals_left <= 0:
		return false
	meals_left -= 1
	if meals_left > 0 and meals_left * 2 <= max_meals and action == "death":
		# Half of him gone: what is left lies where he fell (feast.gd).
		action = "half_eaten"
	if meals_left <= 0:
		remove_from_group("corpses")
		_visual.hide()
	return true


func enter(pose: String, seconds: float, exposed := false) -> void:
	clear_zone()
	action = pose
	duration = seconds
	remaining = seconds
	weak = exposed


func approach(at: Vector3, speed: float, delta: float) -> void:
	var dir := flat(at - global_position).normalized()
	if dir.length_squared() < 0.01:
		return
	heading = dir
	walk(dir, speed, delta)


func aim(at: Vector3) -> void:
	focus = flat(at)
	var d := flat(focus - global_position)
	if d.length_squared() > 0.01:
		heading = d.normalized()


func arc(shape: Array) -> void:
	zone = world_zone("WardenBlow", global_position)
	zone.set_meta(&"priority_telegraph", true)
	zone.set_arc(global_position, heading, shape[0], shape[1], 0.5, remaining)


func circle(at: Vector3, radius: float) -> void:
	zone = world_zone("WardenLantern", at)
	zone.set_meta(&"priority_telegraph", true)
	zone.set_circle(at, radius, remaining)


func clear_zone() -> void:
	for mark in _knocks:
		if is_instance_valid(mark):
			mark.retire()
	_knocks.clear()
	if is_instance_valid(zone):
		zone.retire()
	zone = null


## Kept in the yard he keeps.
func _inside(p: Vector3) -> Vector3:
	if not wander_bounds.has_area():
		return p
	var b := wander_bounds.abs()
	return Vector3(clampf(p.x, b.position.x, b.end.x), p.y, clampf(p.z, b.position.y, b.end.y))


func _exit_tree() -> void:
	clear_zone()
	_unhook()
	if _page != null:
		_page.set_shader_parameter("warm_at", Vector4.ZERO)
