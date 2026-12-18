extends Node3D
## Volleys: arrows into the street, in patches marked on the ground first, from
## the companies in archers.gd. They come closer together, in more patches and
## with more bite as the run goes on, and as many companies with them; only a
## company that is dead or broken stops shooting.

const Impact := preload("res://scripts/game/impact.gd")
const CutFigures := preload("res://scripts/modes/endless/cut_figures.gd")
const Archers := preload("res://scripts/modes/endless/archers.gd")
const FROM := 200.0             # seconds
const RADIUS := 1.35
const WARN := 1.15
const FLIGHT := 0.75            # of which the arrows are in the air
const LIE := 3.5                # and stand in the ground
const PATCHES := 16             # in the air at once
const ARROWS := 6               # each
const PASSAGE := 0.7           # room between marks for the Lead Rat's feet
const PIERCE := 0.5             # how near an arrow a rat must be
const STUCK := 40               # patches of standing arrows


class StandingArrow extends RefCounted:
	var foot: Vector3
	var lean: Vector3
	var lean_dir: Vector3
	var yaw_scale: Basis

var crowd: Node
var archers := Archers.new()
var fired := 0
var pinned := 0
var landed := 0                 # patches, for the probe
var stopped := 0                # patches whose archers died before they loosed
var _left := 0.0
var _patches: Array[Dictionary] = []
var _stuck: Array[Dictionary] = []
var _free: Array[DangerZone] = []
var _dice := RandomNumberGenerator.new()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	_dice.seed = crowd.scene.world_seed + 131
	add_child(archers)
	archers.setup(crowd)


## The town's minute: Vigilance (the Run's own minutes under --old-clocks).
func minute() -> float:
	return crowd.scene.director.town_minutes()


## Seconds between volleys, with every company in its place.
func pause() -> float:
	return maxf(1.5, 13.0 * pow(0.70, minute() - FROM / 60.0))


func patches() -> int:
	return mini(12, 2 + int((minute() - FROM / 60.0) * 1.5))


func damage() -> float:
	return 1.0 + floorf(maxf(0.0, minute() - 4.0) / 2.0)


## How long the string is held once the marks are down.
static func held() -> float:
	return WARN - FLIGHT


func step(delta: float) -> void:
	archers.step(delta)
	for i in range(_stuck.size() - 1, -1, -1):
		_stuck[i].left -= delta
		if _stuck[i].left <= 0.0:
			_stuck.remove_at(i)
	for i in range(_patches.size() - 1, -1, -1):
		var patch := _patches[i]
		patch.left -= delta
		var zone: DangerZone = patch.zone
		zone.danger_time_left = patch.left
		if not patch.loosed and patch.left <= FLIGHT:
			_loose(patch)
			if not patch.loosed:
				stopped += 1
				_clear(zone)
				_patches.remove_at(i)
				continue
		if patch.left > 0.0:
			var t := clampf(1.0 - patch.left / patch.warn, 0.0, 1.0)
			zone.get_child(1).scale = Vector3(lerpf(0.08, 1.0, t * t), 1.0, lerpf(0.08, 1.0, t * t))
			continue
		landed += 1
		_strike(patch, zone.danger_center)
		_clear(zone)
		patch.left = LIE
		if _stuck.size() >= STUCK:
			_stuck.pop_front()
		_stuck.append(patch)
		_patches.remove_at(i)
	if minute() < FROM / 60.0 or get_tree().has_group("archangel"):
		return
	_left -= delta
	if _left > 0.0:
		return
	var company: RefCounted = archers.next_company()
	if company == null:
		return
	archers.order(company)
	# Those who are missing are not shooting (under the old clock's table; the
	# Vigilance director's companies are all there are).
	var want: float = float(Archers.wanted(minute())) if crowd.scene.director.old_clocks else 1.0
	_left = pause() * _dice.randf_range(0.8, 1.2) * clampf(want / maxf(1.0, archers.standing()), 1.0, 2.0)


## Every arrow nails the rat it finds to the ground; from the fifth minute on the
## rest of the patch does not get off either.
func _strike(patch: Dictionary, at: Vector3) -> void:
	var lead: Node3D = crowd.lead
	var in_patch := DangerZone.circle_contains(at, RADIUS, lead.global_position)
	var pierced := false
	for k in ARROWS:
		var foot := _foot(patch, k)
		if Impact.pin(crowd.colony, foot, PIERCE, LIE):
			pinned += 1
		if in_patch and DangerZone.circle_contains(foot, PIERCE, lead.global_position):
			pierced = true
	# Volleys count as big hits: every follower caught in the landed patch dies at once.
	var hurt := damage()
	Impact.boom(crowd.colony, at, RADIUS, RADIUS + 0.4, 1.1, 0.0, -1, true)
	if pierced and not lead.is_dead and not lead.is_hidden:
		lead.call("hit", hurt, at, "arrow")


func _foot(patch: Dictionary, k: int) -> Vector3:
	var a := fmod(float(patch.seed % 997) + k * 2.399963, TAU)
	return patch.at + Vector3(cos(a), 0, sin(a)) * RADIUS * sqrt((k + 0.5) / ARROWS) * 0.9


func _clear(zone: DangerZone) -> void:
	zone.remove_from_group(DangerZone.GROUP)
	zone.hide()
	_free.append(zone)


## One patch where the Lead Rat will be, the others round it. The gaps stay
## wider than the Lead Rat, so there is always a way through.
func fire(company: RefCounted, shooters: Array) -> void:
	if shooters.is_empty():
		return
	fired += 1
	var lead: Node3D = crowd.lead
	var aim: Vector3 = lead.position + (lead.velocity as Vector3) * (WARN * 0.8)
	for i in patches():
		if _patches.size() >= PATCHES:
			return
		var at := Vector3(aim.x, 0.0, aim.z)
		var fits := false
		for attempt in 8:
			if i > 0 or attempt > 0:
				at = Vector3(aim.x, 0.0, aim.z) + Vector3.RIGHT.rotated(Vector3.UP, _dice.randf() * TAU) * _dice.randf_range(RADIUS * 2.0 + PASSAGE, 4.0 + patches() * 0.5)
			if _patches.all(func(other): return at.distance_squared_to(other.zone.danger_center) >= (RADIUS * 2.0 + PASSAGE) ** 2):
				fits = true
				break
		if not fits:
			continue
		var warn := WARN + 0.05 * i
		var zone: DangerZone = _free.pop_back() if _free.size() else crowd.new_zone(RADIUS)
		zone.set_circle(at, RADIUS, warn)
		zone.position = at
		zone.get_child(1).scale = Vector3(0.08, 1.0, 0.08)
		zone.activate()
		_patches.append({"zone": zone, "left": warn, "warn": warn, "at": at, "company": company, "rank": company.rank, "first": i, "from": [], "loosed": false, "seed": _dice.randi()})


## The string is let go: every arrow of the patch has somebody who shot it.
func _loose(patch: Dictionary) -> void:
	var bows: Array = archers.shooters(patch.company, patch.rank)
	if bows.is_empty():
		return
	patch.loosed = true
	for k in ARROWS:
		var p: Node3D = bows[(int(patch.first) * 3 + k) % bows.size()]
		patch.from.append(p.position + p.perch + Vector3(0, 2.3, 0))


## A company has broken: what it has not loosed never comes.
func forget(company: RefCounted) -> void:
	for patch in _patches:
		if patch.company == company and not patch.loosed:
			patch.left = minf(patch.left, FLIGHT)


## In flight on a high arc over their shadows, then standing.
func draw() -> void:
	for patch in _patches:
		if patch.loosed:
			var t := 1.0 - clampf(floorf(float(patch.left) * 24.0) / 24.0 / FLIGHT, 0.0, 1.0)
			if t >= 1.0:
				_draw_standing(patch, true)
			else:
				_draw_patch(patch, t)
	for patch in _stuck:
		_draw_standing(patch)


## Come down on its arc, each arrow stands leaning back the way it came, its tail
## across the page (upright on the view axis it would be a dot). It shivers as it
## goes in, and at the last it sinks into the street in three drawings.
func _draw_standing(patch: Dictionary, landing := false) -> void:
	if not crowd.in_sight(patch.at, RADIUS + 2.0):
		return
	var arrows: Array[StandingArrow]
	var rest_xfs: Array
	if not patch.has("standing"):
		arrows = []
		rest_xfs = []
		for k in ARROWS:
			var foot := _foot(patch, k)
			var way := foot - (patch.from[k] as Vector3)
			var a := fmod(float(patch.seed % 997) + k * 2.399963, TAU)
			var stray := Vector3(sin(a * 3.0), 0, cos(a * 5.0)) * 0.12
			var lean := Vector3(way.x, 0, way.z).normalized() * -0.55 + stray
			if absf(lean.x) < 0.38:
				lean.x = 0.42 if lean.x >= 0 else -0.42
			var arrow := StandingArrow.new()
			arrow.foot = foot
			arrow.lean = lean
			arrow.lean_dir = lean.normalized()
			arrow.yaw_scale = Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * (1.05 + 0.2 * fmod(a * 7.0, 1.0)))
			arrows.append(arrow)
			var shear := Basis(Vector3.RIGHT, Vector3(lean.x, 1.0, lean.z), Vector3.BACK)
			rest_xfs.append(Transform3D(shear * arrow.yaw_scale, foot))
		patch.standing = arrows
		patch.rest_xfs = rest_xfs
	else:
		arrows = patch.standing
		rest_xfs = patch.rest_xfs
	var age := 0.0 if landing else LIE - float(patch.left)
	var drawing := floorf(age * 12.0)
	var shiver := 0.14 * (1.0 if int(drawing) % 2 else -1.0) * maxf(0.0, 1.0 - drawing / 4.0)
	var high := 1.0
	if not landing and patch.left < 0.25:
		high = 1.0 - (floorf((0.25 - float(patch.left)) * 12.0) + 1.0) / 4.0
	var figs: Node = archers.figures
	if shiver == 0.0 and high == 1.0:
		figs.place_batch("stuck_arrow", rest_xfs)
		return
	for arrow: StandingArrow in arrows:
		var tip := arrow.lean + arrow.lean_dir * shiver
		var shear := Basis(Vector3.RIGHT, Vector3(tip.x, 1.0, tip.z) * high, Vector3.BACK)
		figs.place("stuck_arrow", Transform3D(shear * arrow.yaw_scale, arrow.foot))


func _draw_patch(patch: Dictionary, t: float) -> void:
	var figures: Node = archers.figures
	for k in ARROWS:
		var foot := _foot(patch, k)
		var start: Vector3 = patch.from[k]
		var way := foot - start
		var flat := Vector3(way.x, 0, way.z)
		var tall := 5.0 + flat.length() * 0.22
		var u := clampf(t * 1.06 - 0.03 * (k % 3), 0.0, 1.0)
		var at := _on_arc(start, foot, tall, u)
		var next := _on_arc(start, foot, tall, minf(1.06, u + 0.04))
		var dir := (next - at).normalized()
		figures.bar("arrow", at - dir * 1.15, at + dir * 1.15, 1.25)
		var ground := Vector3(at.x, 0.07, at.z)
		figures.bar("streak", ground - flat.normalized() * 0.7, ground + flat.normalized() * 0.7, 1.0)


static func _on_arc(from: Vector3, to: Vector3, tall: float, t: float) -> Vector3:
	var at := from.lerp(to, t)
	at.y = lerpf(from.y, to.y, t) + 4.0 * tall * t * (1.0 - t)
	return at
