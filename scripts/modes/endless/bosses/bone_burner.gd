extends "res://scripts/modes/endless/bosses/pits_hunt.gd"
## The Bone-Burner (Plague Pits Exterminator).
## Keeps a pyre of the dead and returns to it between throws. Hurls burning bones
## in parabolic arcs; every landing spot is marked in enemy ink before impact and
## erupts into a ring of fire built on WeaponComponent.FirePatch.
## Wards: breaking/scattering his blazing pyre (1 in Ward I, 2 in Ward II) breaks
## the Ward and leaves him exhausted.

const Drawings := preload("res://scripts/modes/endless/bosses/bone_burner_meshes.gd")
const BOWL_AT := 0.55
const BOUNCE := 0.25
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")

const PYRE_REACH := 2.2
const PYRE_REKINDLE_DIST := 22.0
const BONE_FLIGHT_TIME := 1.25
const BONE_ARC_HEIGHT := 4.4
const FIRE_RING_RADIUS := 2.45
const FIRE_RING_HALF := 0.85
const FIRE_PATCH_RADIUS := 0.82
const FIRE_RING_PATCHES := 6
const FIRE_RING_DURATION := 4.8
const FIRE_BURN_DELAY := 0.25
const FIRE_BURN_TICK := 0.30
const FIRE_RING_DAMAGE := 0.90
const MAX_FIRE_RINGS := 4
const WARD_VOLLEY_PERIOD := 2.6

# A ring owns six ordinary FirePatches. Keep their instances and lights
# in the street between throws. Only reuse after the ring lets them go.
class RingPatch extends WeaponComponent.FirePatch:
	var retired := false
	var ring: MeshInstance3D
	var energy: float
	var calm: bool

	func _ready() -> void:
		super()
		flame_effect = &"enemy_flame"
		_light.light_color = Dress.TRIM
		energy = _light.base_energy
		calm = Settings.reduce_motion
		# FirePatch adds its random rim immediately before the light.
		if WeaponComponent.Contact.applies(self):
			ring = get_child(_light.get_index() - 1) as MeshInstance3D

	func retire() -> void:
		if retired:
			return
		retired = true
		if is_active():
			remove_from_group(GROUP)
		# As with queue_free, finish this frame before leaving the street.
		_park.call_deferred()

	func _park() -> void:
		if is_queued_for_deletion():
			return
		process_mode = Node.PROCESS_MODE_DISABLED
		hide()
		remove_from_group(&"fire_patches")

	func relight() -> void:
		# Restore scene order, overlap history, danger and the same random
		# rim choice, flicker phase and ignition tween as FirePatch._ready.
		get_parent().move_child(self, -1)
		_age = 0.0
		_inside.clear()
		_burned.clear()
		_flame_left = 0.0
		_smoke_left = 0.1
		retired = false
		process_mode = Node.PROCESS_MODE_INHERIT
		add_to_group(&"fire_patches")
		set_circle(global_position, radius, -1.0)
		activate()
		ring.mesh = WeaponComponent._ring_mesh(radius, randi() % 4)
		_light.light_energy = energy
		_light.base_energy = energy
		_light._step = -1
		var wobble := _light.flicker
		_light._ready()
		_light.light_color = Dress.TRIM
		_light.flicker = wobble
		scale = Vector3(0.3, 1.0, 0.3)
		create_tween().tween_property(self, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		show()


var _spares: Array[RingPatch] = []
var _draw_turn := 0
var _scripted_hurl := false
var pyre_pos := Vector3.ZERO
var pyre_ready := false
var bone_flights: Array[Dictionary] = []
var fire_rings: Array[Dictionary] = []
var ward_pyres: Array[Dictionary] = []

var pyre_returns := 0
## Rat ids the ring of fire has burned (telemetry for the checks).
var ring_burned_ids: Dictionary = {}
var bones_thrown := 0
var fire_rings_spawned := 0
var ring_burns := 0
var ward_pyres_broken := 0

var _pyre_block: Node3D
var _pyre_brand: Node3D
var _pyre_ring: Light.Patch
var _pyre_fx_left := 0.0
var _burn_tick_left := 0.0
var _ward_phase_active := 0
var _ward_volley_left := 0.0


func runs_during_ward() -> bool:
	return true


## Which drawings he is in (bone_burner_meshes.gd): each of his Ward's volleys is thrown on
## the throw's own drawings (`ward_hurl`), 0.9 s of wind-up before the bones leave and
## 0.5 s past it, timed by the volley's clock.
const WARD_HURL_LEAD := 0.9
const WARD_HURL := 1.4


func pose_action() -> String:
	if action == "ward" and _ward_hurl_at() >= 0.0:
		return "ward_hurl"
	return super()


func pose_phase() -> float:
	var at := _ward_hurl_at()
	if action == "ward" and at >= 0.0:
		return at / WARD_HURL
	return super()


## How far into a Ward volley's throw he is (below nought: in none).
func _ward_hurl_at() -> float:
	if ward_pyres.is_empty():
		return -1.0
	if _ward_volley_left <= WARD_HURL_LEAD:
		return WARD_HURL_LEAD - _ward_volley_left
	var after := WARD_VOLLEY_PERIOD * (0.85 if _ward_phase_active >= 2 else 1.0) - _ward_volley_left
	if after >= 0.0 and after < WARD_HURL - WARD_HURL_LEAD:
		return WARD_HURL_LEAD + after
	return -1.0


func walks_in_action() -> bool:
	return action == "return_pyre"


func ward_goal(phase_num: int) -> int:
	return 2 if phase_num >= 2 else 1


func _light_mgr() -> Light:
	var parent_node := get_parent()
	if parent_node != null:
		var church: Variant = parent_node.get("church")
		if church != null and is_instance_valid(church):
			var lm: Variant = church.get("light")
			if lm is Light:
				return lm as Light
	return null


func _resolve_open(p: Vector3) -> Vector3:
	var flat_p := Vector3(p.x, 0.0, p.z)
	if colony != null and colony.nav != null:
		var r: Vector2 = colony.nav.resolve_xy(Vector2(flat_p.x, flat_p.z))
		return Vector3(r.x, 0.0, r.y)
	return flat_p


## Places or moves the Bone-Burner's home pyre to `spot`.
func establish_pyre(spot: Vector3) -> void:
	pyre_pos = _resolve_open(spot)
	pyre_ready = true
	if _pyre_ring != null:
		_pyre_ring.put(pyre_pos, Vector3.RIGHT, Vector2(1.45, 0.22))
	else:
		var lm := _light_mgr()
		if lm != null:
			_pyre_ring = lm.open(Light.RING, pyre_pos, Vector3.RIGHT, Vector2(1.45, 0.22), 3)
			_pyre_ring.gaps(0, [])
			_pyre_ring.warn(0.55)
	if figure != null:
		if _pyre_block == null or not is_instance_valid(_pyre_block):
			_pyre_block = Marks.token(self, "block", 0.095)
		_pyre_block.global_position = pyre_pos + Vector3.UP * 0.28
		_pyre_block.show()
		if _pyre_brand == null or not is_instance_valid(_pyre_brand):
			_pyre_brand = Marks.token(self, "torch_brand", 1.05)
		_pyre_brand.global_position = pyre_pos + Vector3.UP * 0.55
		_pyre_brand.show()


func _clear_home_pyre() -> void:
	pyre_ready = false
	if _pyre_ring != null:
		_pyre_ring.close()
		_pyre_ring = null
	if _pyre_block != null and is_instance_valid(_pyre_block):
		_pyre_block.queue_free()
	_pyre_block = null
	if _pyre_brand != null and is_instance_valid(_pyre_brand):
		_pyre_brand.queue_free()
	_pyre_brand = null


func travel(delta: float, lead: Node3D) -> void:
	if action == "return_pyre" and pyre_ready:
		var dist_pyre: float = flat_dist(global_position, pyre_pos)
		if dist_pyre <= PYRE_REACH:
			velocity = Vector3.ZERO
			remaining = 0.0
			return
		approach(pyre_pos, walk_speed * 1.15, delta)
		return
	var dist_lead: float = flat_dist(global_position, lead.global_position)
	if dist_lead > 10.5:
		approach(lead.global_position, 4.8, delta)
	else:
		approach(pyre_pos if pyre_ready else lead.global_position, walk_speed, delta)


func advance(lead: Node3D) -> void:
	if not pyre_ready:
		establish_pyre(global_position)
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance":
			establish_pyre(global_position)
			enter("draw_bone", 0.85, true)
		"walk":
			if flat_dist(pyre_pos, target_at) > PYRE_REKINDLE_DIST:
				establish_pyre(global_position)
			enter("return_pyre", 3.5)
		"return_pyre":
			if flat_dist(pyre_pos, target_at) > PYRE_REKINDLE_DIST:
				establish_pyre(global_position)
			pyre_returns += 1
			aim(target_at)
			enter("draw_bone", 0.78, true)
		"draw_bone":
			# Keep every third actual hurl a pair. Barrages have already
			# taken their turn, and a forced hurl stays a hurl.
			if not has_meta("journeyman") and not _scripted_hurl:
				_draw_turn += 1
				var distance := flat_dist(global_position, lead.global_position)
				if _draw_turn % 3 == 0 and distance <= 6.0:
					_club(lead)
					return
				if _draw_turn % 3 == 2 and distance >= 1.9 and distance <= 11.1:
					_skull(lead)
					return
			beat_count += 1
			aim(target_at)
			enter("hurl_bone", 0.65)
			var count: int = 2 if beat_count % 3 == 0 else 1
			hurl_bones(target_at, count)
		"hurl_bone":
			enter("recover", 1.25, true)
		"club":
			var at := zone.danger_center
			strike_mark(lead, zone)
			land(lead, at, 0.4, heading)
			Vfx.play(get_tree(), &"stomp", at, heading, 2.0)
			Vfx.play(get_tree(), &"enemy_flame", at, heading, 1.5)
			enter("club_rest", 1.3, true)
		"skull":
			# On one knee watching it go. Its last two marks remain live.
			_bounce(lead)
			enter("skull_rest", 1.2, true, true)
		"recover", "club_rest", "skull_rest":
			if playground_turn.is_valid():
				# Scripted (playground.gd): back to a walk, where the next move is taken.
				enter("walk", 0.5)
			elif flat_dist(pyre_pos, target_at) > PYRE_REKINDLE_DIST:
				enter("walk", 1.4)
			else:
				enter("return_pyre", 3.8)


func clear_zone() -> void:
	_scripted_hurl = false
	super()


func _club(lead: Node3D) -> void:
	aim(lead.global_position)
	enter("club", 1.4)
	circle(global_position + heading * 3.0, 2.6)


func _skull(lead: Node3D) -> void:
	aim(lead.global_position)
	enter("skull", 1.4)
	for i in 3:
		mark_landing(global_position + heading * (3.5 + 3.0 * i), 1.6, BOUNCE * i)


func _bounce(lead: Node3D) -> void:
	var mark: DangerZone = landings.pop_front()
	var at := mark.danger_center
	strike_mark(lead, mark)
	land(lead, at, 0.3, heading)
	Vfx.play(get_tree(), &"enemy_flame", at, heading, 1.25)
	mark.retire()
	released_at = at
	if landings.is_empty():
		clear_zone()


func fly() -> void:
	# Ward volleys are launched before Hunt poses the throw. Take the
	# hand on that drawing once, then leave the arc locked in the world.
	for bone in bone_flights:
		if bone.erase("leaving"):
			var hand := figure.block.to_global(Drawings.POSES[figure.pose_key].right)
			bone.from = hand
			bone.pos = hand
			bone.token.global_position = hand
			Vfx.play(get_tree(), &"enemy_flame", hand, heading, 0.9)
	if landings.is_empty():
		return
	var first := action == "skull"
	var span := duration * (1.0 - BOWL_AT) if first else BOUNCE
	if first and remaining > span:
		return
	if flights.is_empty():
		var pose: Dictionary = Drawings.POSES[figure.pose_key]
		released_at = figure.block.to_global(pose.right)
		flights.append(Marks.thrown(self, "skull", 2.0, "torch_brand"))
	var t := clampf(1.0 - landings[0].danger_time_left / span, 0.0, 1.0)
	var peak := released_at.y + 0.6 if first else 1.25
	flights[0].global_position = Marks.toss(released_at, landings[0].danger_center, t, peak)
	# Roll about the tilted face so the sockets stay in view between bounces.
	var skull := flights[0] as Marks.Token
	skull.quaternion = Quaternion(skull.block.basis.z.normalized(), 0.4 * sin(PI * t))


## Dev (playground.gd): `hurl` draws a bone from his pyre and throws it where his
## turn would; every third is two. A scripted hurl is never turned into his Barrage.
func playground_move(move_name: String) -> bool:
	if move_name == "club":
		if has_meta("journeyman") or not playground_in_range(6.0):
			return false
		_club(lead_rat())
		return true
	if move_name == "skull":
		if has_meta("journeyman") or not playground_in_range(11.1, 1.9):
			return false
		_skull(lead_rat())
		return true
	if move_name != "hurl":
		return super(move_name)
	if not playground_in_range(19.0):
		return false
	if not pyre_ready:
		establish_pyre(global_position)
	aim(defence.target(lead_rat().global_position))
	turns_to_barrage = maxi(turns_to_barrage, 1)
	enter("draw_bone", 0.78, true)
	_scripted_hurl = true
	return true


## Hurls `count` burning bones in arcs toward `lead_pos`, marking every landing
## spot in enemy ink before impact.
func hurl_bones(lead_pos: Vector3, count := 1) -> void:
	var targets: Array[Vector3] = _pick_landing_spots(lead_pos, count)
	for spot: Vector3 in targets:
		launch_burning_bone(spot)


func _pick_landing_spots(lead_pos: Vector3, count: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var lead := lead_rat()
	var vel := Vector3.ZERO
	if lead != null and is_instance_valid(lead):
		var v: Variant = lead.get("velocity")
		if v is Vector3:
			vel = Vector3((v as Vector3).x, 0.0, (v as Vector3).z)
	var base := defence.target(flat(lead_pos) + vel * 0.30)
	var side := heading.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.01:
		side = Vector3.FORWARD
	for i in count:
		var spread := Vector3.ZERO
		if count > 1:
			var frac: float = float(i) / float(count - 1) - 0.5
			spread = side * (frac * 5.2)
		var spot := _resolve_open(base + spread)
		out.append(spot)
	return out


## Launches a single burning bone arc toward `spot`, marking the landing ring first.
func launch_burning_bone(spot: Vector3, flight_time := BONE_FLIGHT_TIME) -> Dictionary:
	var target := _resolve_open(spot)
	var launch_from := Vector3(global_position.x, 1.8, global_position.z)
	var ring_patch: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		ring_patch = lm.open(Light.RING, target, Vector3.RIGHT, Vector2(FIRE_RING_RADIUS, FIRE_RING_HALF), 3)
		ring_patch.gaps(0, [])
		ring_patch.warn(0.0)
	var dz := world_zone("BoneRingMark", target)
	dz.set_meta(&"priority_telegraph", true)
	dz.set_circle(target, FIRE_RING_RADIUS + FIRE_RING_HALF, flight_time)
	var bone_tok: Node3D = null
	if figure != null:
		bone_tok = Marks.thrown(self, "bone", 1.8 * figure.scale_by)
		bone_tok.global_position = launch_from
	var flight := {
		"from": launch_from,
		"to": target,
		"pos": launch_from,
		"t": 0.0,
		"dur": flight_time,
		"ring_patch": ring_patch,
		"zone": dz,
		"token": bone_tok,
		"fx_left": 0.12 if bone_tok and action in ["hurl_bone", "ward"] else 0.0,
	}
	bone_flights.append(flight)
	bones_thrown += 1
	if bone_tok and action in ["hurl_bone", "ward"]:
		flight["leaving"] = true
	return flight


func _take_patch() -> RingPatch:
	for i in range(_spares.size() - 1, -1, -1):
		var patch := _spares[i]
		# A retired patch might still be in this frame's danger snapshot.
		if not is_instance_valid(patch) or patch.is_queued_for_deletion():
			_spares.remove_at(i)
			continue
		if patch.is_in_group(&"fire_patches") or (is_instance_valid(colony) and patch in colony._zones):
			continue
		if patch.calm != Settings.reduce_motion:
			continue
		_spares.remove_at(i)
		return patch
	return RingPatch.new()


func _spawn_ringed_fire(center: Vector3) -> Dictionary:
	Squares.crush(get_parent(), center, FIRE_RING_RADIUS + FIRE_RING_HALF, FIRE_RING_RADIUS - FIRE_RING_HALF)
	if fire_rings.size() >= MAX_FIRE_RINGS:
		_retire_fire_ring(0)
	WeaponComponent.warm_fire_patch(FIRE_PATCH_RADIUS)
	var patches: Array[WeaponComponent.FirePatch] = []
	var host := get_parent() if get_parent() != null else self
	for k in FIRE_RING_PATCHES:
		var ang: float = TAU * float(k) / float(FIRE_RING_PATCHES)
		var at := center + Vector3(cos(ang), 0.0, sin(ang)) * FIRE_RING_RADIUS
		var patch := _take_patch()
		patch.name = "BoneFireRing_%d_%d" % [fire_rings_spawned, k]
		patch.setup(_props, FIRE_PATCH_RADIUS, FIRE_RING_DURATION, FIRE_BURN_DELAY, 2.5)
		patch.position = at
		if patch.retired:
			patch.relight()
		else:
			host.add_child(patch)
		patches.append(patch)
	var ground_ring: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		ground_ring = lm.open(Light.RING, center, Vector3.RIGHT, Vector2(FIRE_RING_RADIUS, FIRE_RING_HALF), 3)
		ground_ring.gaps(0, [])
		ground_ring.burn()
	if DisplayServer.get_name() != "headless":
		land(lead_rat(), center, 0.33, heading)
		Vfx.play(get_tree(), &"enemy_flame", center, Vector3.ZERO, 1.5)
		for k in FIRE_RING_PATCHES:
			var ang: float = TAU * float(k) / float(FIRE_RING_PATCHES)
			var at := center + Vector3(cos(ang), 0.0, sin(ang)) * FIRE_RING_RADIUS
			Vfx.play(get_tree(), &"enemy_flame", at, Vector3.ZERO, 1.0)
	var ring_data := {
		"center": center,
		"radius": FIRE_RING_RADIUS,
		"half": FIRE_RING_HALF,
		"left": FIRE_RING_DURATION,
		"patches": patches,
		"light": ground_ring,
		"fx_left": 0.0,
	}
	fire_rings.append(ring_data)
	fire_rings_spawned += 1
	return ring_data


func _retire_fire_ring(idx: int) -> void:
	if idx < 0 or idx >= fire_rings.size():
		return
	var r: Dictionary = fire_rings[idx]
	fire_rings.remove_at(idx)
	var patch_list: Variant = r.get("patches")
	if patch_list is Array:
		for p: Variant in patch_list as Array:
			var fp := p as RingPatch
			if is_instance_valid(fp):
				fp.retire()
				if _spares.size() < MAX_FIRE_RINGS * FIRE_RING_PATCHES and fp._age >= 0.2 and fp.ring:
					_spares.append(fp)
				else:
					fp.queue_free()
	var lp: Light.Patch = r.get("light") as Light.Patch
	if lp != null:
		lp.close()


func _clear_all_fire_rings() -> void:
	while not fire_rings.is_empty():
		_retire_fire_ring(fire_rings.size() - 1)


func _clear_all_flights() -> void:
	for f: Dictionary in bone_flights:
		var rp: Light.Patch = f.get("ring_patch") as Light.Patch
		if rp != null:
			rp.close()
		var dz: DangerZone = f.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.retire()
		var tok: Node3D = f.get("token") as Node3D
		if tok != null and is_instance_valid(tok):
			tok.queue_free()
	bone_flights.clear()


## True if world XZ `pt` lies on the burning circumference of any active ringed fire.
func is_in_fire_ring(pt: Vector3) -> bool:
	for r: Dictionary in fire_rings:
		var center: Vector3 = r["center"] as Vector3
		var radius: float = float(r["radius"])
		var half: float = float(r["half"])
		var d: float = Vector2(pt.x - center.x, pt.z - center.z).length()
		if absf(d - radius) <= half:
			return true
	return false


func during(delta: float, lead: Node3D) -> void:
	if not landings.is_empty():
		# Count from the first impact, so the two hops never accumulate
		# independent rounding delays.
		var left := maxf(0.0, remaining - delta) if action == "skull" else remaining - delta - duration
		for i in landings.size():
			landings[i].danger_time_left = left + (3 - landings.size() + i) * BOUNCE
		while action == "skull_rest" and not landings.is_empty() and landings[0].danger_time_left <= 0.00001:
			_bounce(lead)
	_step_flights(delta)
	_step_fire_rings(delta)
	_step_pyre_vfx(delta)


func _step_pyre_vfx(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_pyre_fx_left -= delta
	if _pyre_fx_left > 0.0:
		return
	_pyre_fx_left = 0.24 if Settings.effects_level > 0 else 0.45
	if pyre_ready:
		Vfx.play(get_tree(), &"enemy_flame", pyre_pos + Vector3.UP * 0.45, Vector3.UP, 0.95)
	for wp: Dictionary in ward_pyres:
		var pos: Vector3 = wp["pos"] as Vector3
		Vfx.play(get_tree(), &"enemy_flame", pos + Vector3.UP * 0.55, Vector3.UP, 1.25)


func _step_flights(delta: float) -> void:
	for i in range(bone_flights.size() - 1, -1, -1):
		var f: Dictionary = bone_flights[i]
		var t: float = float(f["t"]) + delta
		f["t"] = t
		var dur: float = maxf(0.05, float(f["dur"]))
		var u: float = clampf(t / dur, 0.0, 1.0)
		var from_p: Vector3 = f["from"] as Vector3
		var to_p: Vector3 = f["to"] as Vector3
		var pos: Vector3 = from_p.lerp(to_p, u)
		pos.y = lerpf(from_p.y, 0.15, u) + 4.0 * BONE_ARC_HEIGHT * u * (1.0 - u)
		f["pos"] = pos
		var rp: Light.Patch = f.get("ring_patch") as Light.Patch
		if rp != null:
			rp.warn(u)
		var dz: DangerZone = f.get("zone") as DangerZone
		if dz != null and is_instance_valid(dz):
			dz.danger_time_left = maxf(0.01, dur - t)
		var tok: Node3D = f.get("token") as Node3D
		if tok != null and is_instance_valid(tok):
			tok.global_position = pos
			tok.rotation.z = u * TAU * 1.5
		var fx_left: float = float(f["fx_left"]) - delta
		if fx_left <= 0.0:
			fx_left = 0.12
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"enemy_flame", pos, Vector3.UP, 0.65)
		f["fx_left"] = fx_left
		if t >= dur:
			bone_flights.remove_at(i)
			if rp != null:
				rp.close()
			if dz != null and is_instance_valid(dz):
				dz.retire()
			if tok != null and is_instance_valid(tok):
				tok.queue_free()
			_spawn_ringed_fire(to_p)


func _step_fire_rings(delta: float) -> void:
	for i in range(fire_rings.size() - 1, -1, -1):
		var r: Dictionary = fire_rings[i]
		r["left"] = float(r["left"]) - delta
		if float(r["left"]) <= 0.0:
			_retire_fire_ring(i)
			continue
		var fx_left: float = float(r["fx_left"]) - delta
		if fx_left <= 0.0:
			fx_left = 0.22 if Settings.effects_level > 0 else 0.45
			if DisplayServer.get_name() != "headless":
				var center: Vector3 = r["center"] as Vector3
				var radius: float = float(r["radius"])
				var ang: float = _rng.randf_range(0.0, TAU)
				var pt := center + Vector3(cos(ang), 0.0, sin(ang)) * radius
				Vfx.play(get_tree(), &"enemy_flame", pt, Vector3.UP, 0.85)
		r["fx_left"] = fx_left
	# Burn Follower rats along any active ring circumference (mirrors pits_folk.gd Pit Watch fire ring).
	if fire_rings.is_empty():
		return
	_burn_tick_left -= delta
	if _burn_tick_left > 0.0:
		return
	_burn_tick_left = FIRE_BURN_TICK
	if colony != null and colony.sim != null and colony.sim.rat_count() > 0:
		var sim: ColonySim = colony.sim
		var burned := false
		for rid: int in sim.rat_ids():
			if sim.rat_state(rid) >= ColonySim.STATE_FUNNEL_IN:
				continue
			var rp: Vector3 = sim.rat_position(rid)
			if is_in_fire_ring(rp):
				sim.damage_rat(rid, FIRE_RING_DAMAGE)
				ring_burned_ids[rid] = true
				burned = true
				ring_burns += 1
		if burned:
			colony.settle()


# ------------------------------------------------------------------ Ward hooks
## Decision: breaking/scattering his blazing pyre(s) breaks the Ward (1 in Ward I, 2 in Ward II).
func ward_begin(phase_num: int) -> void:
	_clear_ward_pyres()
	_ward_phase_active = phase_num
	_ward_volley_left = 1.1
	var count: int = ward_goal(phase_num)
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	if not pyre_ready:
		establish_pyre(global_position)
	for i in count:
		var spot: Vector3
		if i == 0 and flat_dist(pyre_pos, lead_pos) < 14.0:
			spot = pyre_pos
		else:
			var ang: float = float(i) * PI + float(phase_num) * 0.85
			spot = Cast.reachable(raid.game, lead_pos, ang, 6.2) if raid != null and raid.game != null else _resolve_open(lead_pos + Vector3(cos(ang), 0.0, sin(ang)) * 6.2)
		_spawn_ward_pyre(spot)


func _spawn_ward_pyre(spot: Vector3) -> void:
	var target := Node3D.new()
	target.name = "BoneBurnerPyre"
	var hp := InfectionComponent.new()
	hp.name = "Infection"
	hp.gain_multiplier = 8.5
	hp.gain_cap = 30.0
	target.add_child(hp)
	add_child(target)
	target.top_level = true
	target.global_position = spot
	target.add_to_group("townsfolk")
	target.add_to_group("raid_quarry")
	hp.died.connect(_on_ward_pyre_broken.bind(target), CONNECT_ONE_SHOT)
	var ring_patch: Light.Patch = null
	var lm := _light_mgr()
	if lm != null:
		ring_patch = lm.open(Light.RING, spot, Vector3.RIGHT, Vector2(1.55, 0.24), 3)
		ring_patch.gaps(0, [])
		ring_patch.warn(1.0)
	var tok_block: Node3D = null
	var tok_brand: Node3D = null
	if figure != null:
		tok_block = Marks.token(self, "block", 0.11)
		tok_block.global_position = spot + Vector3.UP * 0.30
		tok_brand = Marks.token(self, "torch_brand", 1.15)
		tok_brand.global_position = spot + Vector3.UP * 0.65
	ward_pyres.append({
		"pos": spot,
		"target": target,
		"ring": ring_patch,
		"block": tok_block,
		"brand": tok_brand,
	})


func _on_ward_pyre_broken(target: Node3D) -> void:
	for i in range(ward_pyres.size() - 1, -1, -1):
		if ward_pyres[i].get("target") == target:
			var at: Vector3 = ward_pyres[i]["pos"] as Vector3
			_retire_ward_pyre(i)
			ward_pyres_broken += 1
			if raid != null and raid.active:
				raid.steps += 1
			if DisplayServer.get_name() != "headless":
				Vfx.play(get_tree(), &"topple", at, Vector3.ZERO, 1.5)
			break
	if raid != null and raid.active and ward_pyres.is_empty():
		raid.finish_ward()


func _retire_ward_pyre(idx: int) -> void:
	if idx < 0 or idx >= ward_pyres.size():
		return
	var wp: Dictionary = ward_pyres[idx]
	ward_pyres.remove_at(idx)
	var rp: Light.Patch = wp.get("ring") as Light.Patch
	if rp != null:
		rp.close()
	var b: Node3D = wp.get("block") as Node3D
	if b != null and is_instance_valid(b):
		b.queue_free()
	var l: Node3D = wp.get("brand") as Node3D
	if l != null and is_instance_valid(l):
		l.queue_free()
	var target: Node3D = wp.get("target") as Node3D
	if target != null and is_instance_valid(target):
		if target.is_in_group("townsfolk"):
			target.remove_from_group("townsfolk")
		if target.is_in_group("raid_quarry"):
			target.remove_from_group("raid_quarry")
		target.queue_free()


func _clear_ward_pyres() -> void:
	while not ward_pyres.is_empty():
		_retire_ward_pyre(ward_pyres.size() - 1)


func ward_tick(delta: float) -> bool:
	if ward_pyres.is_empty():
		return true
	_ward_volley_left -= delta
	if _ward_volley_left <= 0.0:
		_ward_volley_left = WARD_VOLLEY_PERIOD * (0.85 if _ward_phase_active >= 2 else 1.0)
		var lead := lead_rat()
		if lead != null:
			hurl_bones(lead.global_position, 2 if _ward_phase_active >= 2 else 1)
	return false


func ward_bait() -> Vector3:
	var lead_pos: Vector3 = raid.game._rat.position if raid != null and raid.game != null else global_position
	var best: Vector3 = global_position
	var best_d2 := INF
	for wp: Dictionary in ward_pyres:
		var pp: Vector3 = wp["pos"] as Vector3
		var d2: float = pp.distance_squared_to(lead_pos)
		if d2 < best_d2:
			best_d2 = d2
			best = pp
	return best


func ward_pursue(next: Vector3, _shift: Vector3) -> void:
	establish_pyre(next)
	if raid == null or raid.game == null or not raid.active:
		return
	var lead_pos: Vector3 = raid.game._rat.position
	for i in ward_pyres.size():
		var wp: Dictionary = ward_pyres[i]
		var spot: Vector3 = Cast.reachable(raid.game, lead_pos, float(i) * PI, 6.0)
		wp["pos"] = spot
		var target: Node3D = wp.get("target") as Node3D
		if target != null and is_instance_valid(target):
			target.global_position = spot
		var rp: Light.Patch = wp.get("ring") as Light.Patch
		if rp != null:
			rp.put(spot)
		var b: Node3D = wp.get("block") as Node3D
		if b != null and is_instance_valid(b):
			b.global_position = spot + Vector3.UP * 0.30
		var l: Node3D = wp.get("brand") as Node3D
		if l != null and is_instance_valid(l):
			l.global_position = spot + Vector3.UP * 0.65


func ward_end(_exiting: bool) -> void:
	_ward_phase_active = 0
	_clear_ward_pyres()


func _on_beaten() -> void:
	_clear_all_flights()
	_clear_all_fire_rings()
	_clear_ward_pyres()
	_clear_home_pyre()
	super()


func _exit_tree() -> void:
	_clear_all_flights()
	_clear_all_fire_rings()
	for patch in _spares:
		if is_instance_valid(patch):
			patch.queue_free()
	_spares.clear()
	_clear_ward_pyres()
	_clear_home_pyre()
	super()
