extends Node3D
## The garrison shoots: bolts into the street, in patches marked on the ground
## first. They come closer together, in more patches and with more bite as the
## run goes on. Nothing the Colony kills stops them, so every run ends.

const InkEffects := preload("res://scripts/vfx/vfx.gd")
const FROM := 200.0             # seconds
const RADIUS := 1.35
const WARN := 1.05
const DROP := 0.17              # the bolts are in the air
const LIE := 3.5                # and stand in the ground
const PATCHES := 16             # in the air at once
const BOLTS := 6                # each
const STUCK := 40               # patches of standing bolts

var crowd: Node
var fired := 0
var _left := 0.0
var _patches: Array[Dictionary] = []
var _stuck: Array[Dictionary] = []
var _free: Array[DangerZone] = []
var _dice := RandomNumberGenerator.new()


func setup(owner_crowd: Node) -> void:
	crowd = owner_crowd
	_dice.seed = crowd.scene.world_seed + 131


func minute() -> float:
	return crowd.scene.director.elapsed / 60.0


## Seconds between volleys.
func pause() -> float:
	return maxf(1.5, 13.0 * pow(0.70, minute() - FROM / 60.0))


func patches() -> int:
	return mini(12, 2 + int((minute() - FROM / 60.0) * 1.5))


func damage() -> float:
	return 1.0 + floorf(maxf(0.0, minute() - 4.0) / 2.0)


func step(delta: float) -> void:
	for i in range(_stuck.size() - 1, -1, -1):
		_stuck[i].left -= delta
		if _stuck[i].left <= 0.0:
			_stuck.remove_at(i)
	for i in range(_patches.size() - 1, -1, -1):
		var patch := _patches[i]
		patch.left -= delta
		var zone: DangerZone = patch.zone
		zone.danger_time_left = patch.left
		if patch.left > 0.0:
			var t := clampf(1.0 - patch.left / patch.warn, 0.0, 1.0)
			zone.get_child(1).scale = Vector3(lerpf(0.08, 1.0, t * t), 1.0, lerpf(0.08, 1.0, t * t))
			continue
		crowd.colony.hit_rats_in_circle(zone.danger_center, RADIUS, false, damage())
		if i % 3 == 0:
			InkEffects.play(get_tree(), &"stomp", zone.danger_center)
		zone.remove_from_group(DangerZone.GROUP)
		zone.hide()
		_free.append(zone)
		patch.left = LIE
		if _stuck.size() >= STUCK:
			_stuck.pop_front()
		_stuck.append(patch)
		_patches.remove_at(i)
	if crowd.scene.director.elapsed < FROM:
		return
	_left -= delta
	if _left <= 0.0:
		_left = pause() * _dice.randf_range(0.8, 1.2)
		_fire()


## One patch where the Lead Rat will be, the others round it. The gaps stay
## wider than the Lead Rat, so there is always a way through.
func _fire() -> void:
	if fired == 0:
		crowd.scene.get_node("HUD").toast("The garrison shoots")
	fired += 1
	var lead: Node3D = crowd.lead
	var from := Vector3(1, 0, 0.35).rotated(Vector3.UP, _dice.randf() * TAU).normalized()
	var aim: Vector3 = lead.position + (lead.velocity as Vector3) * (WARN * 0.8)
	for i in patches():
		if _patches.size() >= PATCHES:
			return
		var at := aim
		if i > 0:
			for attempt in 8:
				at = aim + Vector3.RIGHT.rotated(Vector3.UP, _dice.randf() * TAU) * _dice.randf_range(RADIUS * 2.0, 4.0 + patches() * 0.5)
				if _patches.all(func(other): return at.distance_squared_to(other.zone.danger_center) > pow(RADIUS * 2.0, 2)):
					break
		at.y = 0.0
		var warn := WARN + 0.05 * i
		var zone: DangerZone = _free.pop_back() if _free.size() else crowd.new_zone(RADIUS)
		zone.set_circle(at, RADIUS, warn)
		zone.position = at
		zone.get_child(1).scale = Vector3(0.08, 1.0, 0.08)
		zone.show()
		zone.activate()
		_patches.append({"zone": zone, "left": warn, "warn": warn, "at": at, "from": from, "seed": _dice.randi()})


## Drawn with the street figures. In flight on one long slant, then standing.
func draw(figures: Node) -> void:
	for patch in _patches:
		if patch.left < DROP:
			_draw_patch(figures, patch, floorf(patch.left * 24.0) / 24.0)
	for patch in _stuck:
		_draw_patch(figures, patch, 0.0)


func _draw_patch(figures: Node, patch: Dictionary, up: float) -> void:
	var slant: Vector3 = (Vector3.UP * 1.15 + patch.from).normalized()
	for k in BOLTS:
		var a := fmod(float(patch.seed % 997) + k * 2.399963, TAU)
		var foot: Vector3 = patch.at + Vector3(cos(a), 0, sin(a)) * RADIUS * sqrt((k + 0.5) / BOLTS) * 0.9
		var lean: Vector3 = (slant + Vector3(sin(a * 3.0), 0, cos(a * 5.0)) * 0.16).normalized()
		var long := 2.3 + 0.35 * sin(a * 7.0)
		foot += lean * up * 60.0
		figures.draw_bar("bolt", foot + lean * long, foot - lean * 0.15, 1.0)
