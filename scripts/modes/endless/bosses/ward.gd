extends Node3D
## The Infection threshold closes once. Only finishing the boss's rule
## reopens it. All damage routes go through the same Infection component.
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Shrug := preload("res://scripts/modes/endless/bosses/shrug.gd")
const THRESHOLDS: Array[float] = [40.0, 75.0]
## The Archangel's sealed fight (church/archangel.gd): four phases, and between each
## two a lull in which it rises out of reach. Its Ward is that lull: it ends when the
## Archangel comes down again (lift()), never by a rule of the Ward's own.
const ANGEL_THRESHOLDS: Array[float] = [25.0, 50.0, 75.0]
## Its Infection's ceiling, %/s, and how much Bite pressure reaches half of it (times
## the hunt's resistance): tuned so a good Colony takes each phase in about 40 s.
const ANGEL_PACE := 0.62
const ANGEL_RESISTANCE := 1.6
## The Reliquary, sealed (church/reliquary_sealed.gd): two Wards -> two layers on the
## big boss bar, split at 50%. Ward I's bearers bring it down exhausted to finish layer 1;
## the lull runs at 50%; Ward II's candles drain layer 2 and bring it down at 100%.
const RELIQUARY_END_THRESHOLDS: Array[float] = [50.0]
const RELIQUARY_END_PACE := 1.4
const RELIQUARY_END_RESISTANCE := 2.2
## The Bell of Saint Roch, sealed (church/bell_sealed.gd): two Wards -> two layers on the
## big boss bar, split at 50%. Ward I's team brings it exhausted to finish layer 1;
## the lull runs at 50%; Ward II's seal penitents drain layer 2 and end the fight at 100%.
const BELL_END_THRESHOLDS: Array[float] = [50.0]
const BELL_END_PACE := 1.2
const BELL_END_RESISTANCE := 2.4
## The Inquisitor, sealed (church/inquisitor_sealed.gd): three Wards -> three layers on the
## big boss bar, split at 33% and 66%. Wards I and II end exhausted when their chains are
## broken; a lull follows each; Ward III's last chain broken burns him at 100%.
const INQUISITOR_END_THRESHOLDS: Array[float] = [33.0, 66.0]
const INQUISITOR_END_PACE := 1.25
const INQUISITOR_END_RESISTANCE := 2.4
## The Cherub, sealed (church/cherub_sealed.gd): three Wards -> three layers, split at 33%
## and 66%. Wards I and II end exhausted when their faces are put out; a lull follows
## each; the Man put out in Ward III brings it down at 100%.
const CHERUB_END_THRESHOLDS: Array[float] = [33.0, 66.0]
const CHERUB_END_PACE := 1.25
const CHERUB_END_RESISTANCE := 2.4
## The Forsworn, sealed under the Hanged King's tree (church/forsworn_sealed.gd): not an
## end boss, but fought as one, harder than any: three Wards -> three layers, split at
## 33% and 66%; Wards I and II end exhausted when their seals or ropes are bitten
## through; a lull follows each; the eye blinded in Ward III brings him down at 100%.
const FORSWORN_THRESHOLDS: Array[float] = [33.0, 66.0]
const FORSWORN_PACE := 1.25
const FORSWORN_RESISTANCE := 2.6
const SEALED_ENDS := ["archangel", "reliquary_end", "bell_end", "inquisitor_end", "cherub_end", "forsworn"]
const STEPS := {
	"catcher": 4, "doctor": 3, "executioner": 1, "piper": 3,
	"fumigator": 3, "gravedigger_captain": 2, "bone_burner": 1,
	"quarantine_master": 2, "net_caster": 2,
	"field_burner": 2, "mother_of_cats": 4, "rat_knotter": 2,
	"bell": 2, "inquisitor": 2, "reliquary": 2, "archangel": 2,
}
const Titles := preload("res://scripts/modes/endless/bosses/boss_titles.gd")
## Distance lead (m) kept by the current primary boss so two nearby bosses do not flicker-swap bars.
const PRIMARY_HYSTERESIS := 2.5
var game: Node
var foe: Node3D
var kind: String
var meter: InfectionComponent
var phase := 0
var active := false
var exhausted := 0.0
var shrug := Shrug.new()
var ward_seconds := 0.0
var checks := 0
var reachable_checks := 0
var max_walk := 0.0
var steps := 0
var bleed := 0.0
var drained := 0
var waiting_for_cast := false
var retry_cast := 0.0
var cast: Cast
var ring: Light.Patch
var targets: Array[Node3D] = []
var glyphs := {}
var pace := 2.35
var resistance := 9.0
var cleared := 0
var evaded := 0
var blows := 0
var engaged := false


## Keep a slot for a nearby vulnerable target when a Crowd already occupies
## every Surge slot. The other Adults still spread through the street.
static func aim_surge(colony: Colony) -> void:
	var nearest: Node3D
	var least := INF
	var lead := colony.surge_center()
	for target: Node3D in colony.get_tree().get_nodes_in_group("raid_quarry"):
		var hp := target.get_node_or_null("Infection") as InfectionComponent
		if not hp or hp.is_dead() or is_inf(hp.ward_left) or hp.shared_meter and is_inf(hp.shared_meter.ward_left):
			continue
		var distance := lead.distance_to(target.global_position)
		if distance < least and distance <= colony._surge_reach(target):
			nearest = target
			least = distance
	if not nearest or colony.surge_targets.has(nearest):
		return
	if colony.surge_targets.size() == colony.SURGE_MAX_TARGETS:
		colony.surge_targets[0] = nearest
	else:
		colony.surge_targets.push_front(nearest)


static func boss_title(actor: Node, id: String) -> String:
	return Titles.of(actor, id)


static func caption_of(ward: Node) -> String:
	if not ward.active:
		return ""
	var words := {
		"catcher": "Gnaw bait",
		"doctor": "Strike patients",
		"executioner": "Axe",
		"piper": "Silent lanes",
		"fumigator": "Pots",
		"gravedigger_captain": "Trenches",
		"bone_burner": "Pyre",
		"quarantine_master": "Posts",
		"net_caster": "Nets",
		"field_burner": "Fire lines",
		"mother_of_cats": "Cats",
		"rat_knotter": "Knot",
		"bell": "Tolls",
		"inquisitor": "Crosses",
		"reliquary": "Bearers",
		"archangel": "Pilgrims",
	}
	var progress: int = ward.steps
	var goal: int = int(STEPS.get(ward.kind, 1))
	if ward.foe != null and is_instance_valid(ward.foe) and ward.foe.has_method("ward_goal"):
		goal = maxi(1, int(ward.foe.call("ward_goal", ward.phase)))
	if ward.kind == "archangel":
		# Out of reach: what there is to eat meanwhile.
		progress = int(ward.foe.get("lull_eaten"))
		goal = maxi(1, int(ward.foe.get("lull_heads")))
	return "%s  %d/%d" % [String(words.get(ward.kind, "Ward")), progress, goal]


static func draw_bar(marks: Control, at: Vector2, width: float, height: float, tint: Color, caption := "", caption_y := -1.0, font_size := 0) -> void:
	var unit: float = marks.UNIT
	var count := maxi(5, roundi(width / 72.0))
	var tally_s := clampf(height / 10.0, 0.85, 1.35) * unit
	for i in count:
		var middle := at + Vector2(width * (i + 0.5) / float(count), height * 0.5)
		for tilt: float in [0.75, -0.75]:
			marks.draw_set_transform(middle, tilt)
			Woodcut.draw(marks, "tally", Vector2(-2, -6) * tally_s, tally_s, tint)
	marks.draw_set_transform(Vector2.ZERO)
	var text := caption if caption != "" else String(marks.get("ward_caption"))
	if text == "":
		return
	var px: int = font_size if font_size > 0 else roundi(20.0 * unit)
	var baseline := Vector2(at.x, caption_y if caption_y >= 0.0 else at.y + 32.0 * unit)
	var font := UiKit.display_font()
	var outline := maxi(5, roundi(float(px) * 0.42))
	marks.draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_CENTER, width, px, outline, Color(Woodcut.BONE_COLOR, tint.a))
	marks.draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_CENTER, width, px, Color(Woodcut.INK_COLOR, tint.a))


## Collects every living (or final-blow) boss with a Ward, skipping Journeymen,
## ordered with the primary big-bar boss first: active Ward > Archangel > nearest
## to the Lead Rat (with PRIMARY_HYSTERESIS on `current_primary_id`).
static func collect_bars(tree: SceneTree, current_primary_id := 0) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var now := Run.now_ms()
	for ward: Node in tree.get_nodes_in_group("raid_boss"):
		# A Ward's meter or foe is freed a frame before the Ward leaves the group.
		if not is_instance_valid(ward.meter) or not is_instance_valid(ward.foe):
			continue
		if ward.foe.has_meta("journeyman"):
			continue
		var final_blow := int(ward.meter.struck_until) > now
		if ward.meter.is_dead() and not final_blow:
			continue
		var dist := 0.0
		if is_instance_valid(ward.game) and is_instance_valid(ward.game._rat):
			dist = ward.foe.global_position.distance_to(ward.game._rat.global_position)
		var foe_id: int = ward.foe.get_instance_id()
		var eff_dist := dist - (PRIMARY_HYSTERESIS if foe_id == current_primary_id else 0.0)
		var rank := 0 if ward.active else (1 if ward.kind in SEALED_ENDS else 2)
		var raw: float = maxf(0.0, float(ward.meter._raw))
		var cuts: Array[float] = []
		cuts.assign(ward.meter.ward_at)
		var open: bool = not ward.active and (ward.exhausted > 0.0 or (ward.foe.is_exposed() if ward.foe.has_method("is_exposed") else ward.foe.raid_open()))
		var net: float = float(ward.meter.call("net_rate")) if ward.meter.has_method("net_rate") else 0.0
		var raw_kind: String = String(ward.kind)
		var bar_kind := "reliquary" if raw_kind == "reliquary_end" else ("bell_roch" if raw_kind in ["bell", "bell_end"] else ("inquisitor" if raw_kind == "inquisitor_end" else ("cherub" if raw_kind == "cherub_end" else raw_kind)))
		var bar_warded: bool = bool(ward.foe.call("bar_warded")) if ward.foe.has_method("bar_warded") else bool(ward.active)
		var bar_caption: String = String(ward.foe.call("bar_caption")) if ward.foe.has_method("bar_caption") else caption_of(ward)
		entries.append({
			"id": foe_id,
			"kind": bar_kind,
			"title": boss_title(ward.foe, String(ward.kind)),
			"value": float(ward.meter.value),
			"thresholds": cuts,
			"ward_active": bar_warded,
			"ward_caption": bar_caption,
			"struck_until": int(ward.meter.struck_until),
			"pressure": raw / maxf(0.001, raw + float(ward.resistance)),
			"open": open,
			"net": net,
			"_rank": rank,
			"_dist": eff_dist,
		})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := int(a["_rank"])
		var rb := int(b["_rank"])
		if ra != rb:
			return ra < rb
		var da := float(a["_dist"])
		var db := float(b["_dist"])
		if not is_equal_approx(da, db):
			return da < db
		return int(a["id"]) < int(b["id"])
	)
	return entries


static func show_bar(tree: SceneTree, marks: Control) -> bool:
	var current_id := int(marks.call("primary_boss_id")) if marks.has_method("primary_boss_id") else 0
	var entries := collect_bars(tree, current_id)
	if marks.has_method("set_boss_bars"):
		marks.call("set_boss_bars", entries)
	return not entries.is_empty()


func setup(scene: Node, actor: Node3D, id: String, infection: InfectionComponent, hunt: int) -> void:
	game = scene
	foe = actor
	kind = id
	meter = infection
	name = "Ward"
	foe.add_child(self)
	add_to_group("raid_boss")
	meter.ward_at = (ANGEL_THRESHOLDS if kind == "archangel" else RELIQUARY_END_THRESHOLDS if kind == "reliquary_end" else BELL_END_THRESHOLDS if kind == "bell_end" else INQUISITOR_END_THRESHOLDS if kind == "inquisitor_end" else CHERUB_END_THRESHOLDS if kind == "cherub_end" else FORSWORN_THRESHOLDS if kind == "forsworn" else THRESHOLDS).duplicate()
	meter.ward_time = INF
	meter.warded.connect(begin)
	if meter.get_parent() is Node3D:
		meter.get_parent().add_to_group("raid_quarry")
	meter.cleanse_rate = 0.0
	# Later hunts expect a riper Colony. Never sample this player's actual
	# damage to scale it away: two builds at the same hunt face the same boss.
	var area_health := 1.0
	if game != null:
		var hm: Variant = game.get("area_health_mult")
		if (hm is float or hm is int) and float(hm) > 0.0:
			area_health = float(hm)
	resistance = (5.0 + 3.5 * maxi(0, hunt - 1)) * (1.0 + 0.18 * game.church.pilgrimages) * area_health
	if kind in ["catcher", "doctor"]:
		pace = 1.75 if kind == "doctor" else 1.85
	elif kind in ["fumigator", "gravedigger_captain", "bone_burner", "field_burner", "mother_of_cats", "rat_knotter"]:
		pace = 1.80
	elif kind in ["quarantine_master", "net_caster"]:
		pace = 1.80 if kind == "quarantine_master" else 1.90
	elif kind == "reliquary":
		pace = 1.55
	elif kind == "reliquary_end":
		pace = RELIQUARY_END_PACE
		resistance *= RELIQUARY_END_RESISTANCE
	elif kind == "bell_end":
		pace = BELL_END_PACE
		resistance *= BELL_END_RESISTANCE
	elif kind == "inquisitor_end":
		pace = INQUISITOR_END_PACE
		resistance *= INQUISITOR_END_RESISTANCE
	elif kind == "cherub_end":
		pace = CHERUB_END_PACE
		resistance *= CHERUB_END_RESISTANCE
	elif kind == "forsworn":
		pace = FORSWORN_PACE
		resistance *= FORSWORN_RESISTANCE
	elif kind == "archangel":
		pace = ANGEL_PACE
		resistance *= ANGEL_RESISTANCE
	tune()


func tune(open := false) -> void:
	meter.gain_half = resistance
	meter.gain_cap = pace * (2.0 if exhausted > 0 else (1.18 if open else 1.0))


func start_at(n: int) -> void:
	if active or n < 1 or n > meter.ward_at.size():
		return
	# F9 can start this from the far side of the district. Bring the actors
	# into view before laying the refuges around the player's actual feet.
	if kind not in SEALED_ENDS and foe.global_position.distance_to(game._rat.position) > 16.0:
		_pursue()
	meter._phase = n
	meter._set_value(meter.ward_at[n - 1])
	meter.ward_left = INF
	begin(n)


## An extra cast, even for a Journeyman. Leave the actual Infection and
## its next threshold alone when normal fighting resumes.
func playground_ward() -> void:
	meter.ward_left = INF
	begin(1)


func begin(n: int) -> void:
	shrug.cancel()
	phase = n
	steps = 0
	drained = 0
	active = true
	exhausted = 0.0
	meter._raw = 0.0
	meter._pending = 0.0
	foe.raid_pose(true)
	if kind in SEALED_ENDS:
		# Its lull is its own (archangel.gd / sealed_fight.gd), and it ends it with lift().
		return
	if foe.global_position.distance_to(game._rat.position) < 18.0:
		game.crowd.rout(12.0)
	var church_foe := kind in ["reliquary", "inquisitor", "bell"]
	ring = game.church.light.open(Light.RING, foe.global_position, Vector3.RIGHT, Vector2(2.8, 0.24) * (foe.MARK if church_foe else 1.0), 3)
	ring.holy = church_foe
	ring.gaps(0, [])
	ring.warn(1.0)
	if foe.has_method("ward_begin"):
		foe.call("ward_begin", n)
		return
	match kind:
		"catcher", "doctor", "reliquary":
			var count: int = 6 if kind == "catcher" else STEPS[kind]
			for i in count:
				_target(i, count)
			bleed = 7.0
		_:
			_next_cast()


func _target(i: int, count: int) -> void:
	var target: Node3D
	var hp: InfectionComponent
	var at: Vector3 = game._rat.position
	if kind == "reliquary":
		# Two people actually carrying the shrine step out from its poles.
		var bearers: Array = foe.living("bearer").filter(func(s): return not targets.has(s))
		if bearers.is_empty():
			return
		target = bearers[0]
		hp = target.get_node("Infection")
		hp.shared_meter = null
		hp.gain_cap = 34.0
	else:
		target = Node3D.new()
		hp = InfectionComponent.new()
		hp.name = "Infection"
		target.add_child(hp)
		add_child(target)
		target.top_level = true
		target.add_to_group("townsfolk")
		if kind != "catcher" and not is_in_group("raid_people"):
			add_to_group("raid_people")
	if not target.is_in_group("raid_quarry"):
		target.add_to_group("raid_quarry")
	hp.gain_multiplier = 9.0
	var length := 9.0 + 3.0 * (i % 2) if kind == "catcher" else 4.0 + i % 3
	target.global_position = Cast.reachable(game, at, i * TAU / count + phase * 0.7, length)
	_record_walk(at, target.global_position)
	targets.append(target)
	hp.died.connect(_gnawed.bind(target), CONNECT_ONE_SHOT)
	var patch: Light.Patch = game.church.light.open(Light.RING, target.global_position, Vector3.RIGHT, Vector2(1.25, 0.20) * (foe.MARK if kind == "reliquary" else 1.0))
	patch.holy = kind == "reliquary"
	patch.gaps(0, [])
	patch.warn(1.0)
	glyphs[target] = patch
	if kind == "catcher" and DisplayServer.get_name() != "headless":
		Marks.token(target, "lantern", 1.0).global_position = target.global_position


func draw_people() -> void:
	if kind == "catcher":
		return
	var pose := "kneel" if kind == "doctor" else ("bear0" if kind == "reliquary" else "candle0")
	for t in targets:
		game.church.cast.place(pose, Transform3D(Basis(Vector3.RIGHT, -0.42).scaled_local(Vector3.ONE * 1.65), t.global_position))


func _gnawed(target: Node3D) -> void:
	if not active or not targets.has(target):
		return
	_remove(target)
	if kind != "archangel":
		steps += 1
	if targets.is_empty() or kind == "catcher" and steps == 4:
		_break_ward()


func _remove(target: Node3D) -> void:
	if target.is_in_group("townsfolk"):
		target.remove_from_group("townsfolk")
	glyphs[target].close()
	glyphs.erase(target)
	targets.erase(target)
	if kind != "reliquary":
		target.queue_free()


func _record_walk(from: Vector3, to: Vector3) -> void:
	checks += 1
	var standing := from.distance_squared_to(to) < 0.04
	reachable_checks += int(standing or Cast.clear_walk(game, from, to))
	max_walk = maxf(max_walk, from.distance_to(to))


func _next_cast() -> void:
	# Two simultaneous hunts cannot print incompatible refuges. Finish the
	# current tell before a second boss prints a new one around the Lead Rat.
	for other: Node in get_tree().get_nodes_in_group("raid_boss"):
		if other != self and other.cast:
			waiting_for_cast = true
			retry_cast = 0.15
			return
	waiting_for_cast = false
	cast = Cast.new()
	var rule := kind
	if kind == "archangel":
		rule = "wheel" if steps == 0 else "judgement"
	cast.begin(game, rule, foe, steps + phase)
	if kind == "archangel":
		foe.body = "curse" if steps == 0 else "call"
		foe.want_wide = "spread" if steps == 0 else "high"
		foe.strokes += 1
	_record_walk(game._rat.position, cast.safe)
	if cast.contains(cast.safe):
		reachable_checks -= 1
	if kind == "piper":
		foe.sound(false, true)


func bait() -> Vector3:
	if kind in SEALED_ENDS:
		return foe.bait()
	if foe != null and is_instance_valid(foe) and foe.has_method("ward_bait"):
		return foe.call("ward_bait") as Vector3
	if cast:
		return cast.safe
	var host := meter.get_parent() as Node3D
	var best: Vector3 = host.global_position if host else foe.global_position
	var nearest := INF
	for target in targets:
		var dist := target.global_position.distance_squared_to(game._rat.position)
		if dist < nearest:
			nearest = dist
			best = target.global_position
	return best


## True while the normal attack clock and locomotion are suspended.
func tick(delta: float) -> bool:
	if kind in SEALED_ENDS:
		# Sealed in its ring: nothing to pursue, and its lull runs in its own step.
		engaged = true
		if active:
			ward_seconds += delta
		return false
	var distance := foe.global_position.distance_to(game._rat.position)
	if distance < 14.0:
		engaged = true
	if exhausted <= 0.0 and not shrug.active and (engaged or active) and distance > maxf(32.0, game.crowd.view.size.length()):
		_pursue()
	if shrug.active:
		return shrug.tick(delta)
	if exhausted > 0.0:
		exhausted = maxf(0.0, exhausted - delta)
		if exhausted == 0.0:
			tune()
			if not _foe_dead():
				var enc: Node = foe if foe.has_method("raid_meter") else null
				shrug.start(game, foe, enc, kind in SEALED_ENDS, -1.0, func() -> void:
					if is_instance_valid(foe) and not _foe_dead():
						foe.raid_resume())
			if not shrug.active and not _foe_dead():
				foe.raid_resume()
			return shrug.active
		return true
	if not active:
		return false
	ward_seconds += delta
	if foe.has_method("ward_tick"):
		if bool(foe.call("ward_tick", delta)):
			_break_ward()
		return true
	if waiting_for_cast:
		retry_cast -= delta
		if retry_cast <= 0.0:
			_next_cast()
	elif cast:
		if cast.tick(delta):
			blows += 1
			evaded += int(not cast.struck_lead)
			var silent := not cast.struck_lead and not cast.contains(game._rat.position)
			cast.close()
			cast = null
			if kind != "piper" or silent:
				steps += 1
				if kind == "piper":
					foe.release()
			if steps < STEPS[kind]:
				_next_cast()
			elif kind == "archangel":
				game.crowd.rout(12.0)
				for i in 3:
					_target(i, 3)
			else:
				_break_ward()
	elif kind == "doctor":
		bleed -= delta
		if bleed <= 0.0 and not targets.is_empty():
			var victim := targets[0]
			_remove(victim)
			foe.bled += 1
			drained += 1
			bleed = 4.0
			if targets.is_empty():
				_break_ward()
	return true


## Once the whole Square is behind the camera the fight follows to the
## next open street. Unfinished objectives and released rats stay counted.
func _pursue() -> void:
	var lead: Vector3 = game._rat.position
	var next := Cast.reachable(game, lead, phase * 1.4, 12.0)
	var shift := next - foe.global_position
	foe.global_position = next
	if "souls" in foe:
		for s in foe.living():
			s.global_position += shift
	if kind == "archangel":
		foe.base_at = next
	if kind == "catcher":
		for dog in foe.dogs:
			if is_instance_valid(dog) and not dog.is_dead():
				dog.global_position += shift
	if not active:
		if foe.has_method("hush"):
			foe.hush()
		foe.raid_resume()
	if ring:
		ring.put(next)
	if foe.has_method("ward_pursue"):
		foe.call("ward_pursue", next, shift)
	if cast:
		cast.close()
		cast = null
		_next_cast()
	for i in targets.size():
		var target := targets[i]
		target.global_position = Cast.reachable(game, lead, i * 2.4, 7.0)
		glyphs[target].put(target.global_position)
		_record_walk(lead, target.global_position)


## The Archangel comes down out of its lull: its Ward is over and it can be bitten.
func lift() -> void:
	if not active:
		return
	active = false
	cleared += 1
	if ring:
		ring.close()
		ring = null
	meter.ward_left = 0.0
	meter._pending = 0.0
	meter._raw = 0.0
	meter.bonus_rate = 0.0
	exhausted = 0.0
	tune()
	foe.raid_pose(false)


func finish_ward() -> void:
	if active:
		_break_ward()


func _break_ward() -> void:
	active = false
	# The playground can break a Ward in the middle of a cast.
	waiting_for_cast = false
	if cast:
		cast.close()
		cast = null
	if is_in_group("raid_people"):
		remove_from_group("raid_people")
	cleared += 1
	for t in targets.duplicate():
		_remove(t)
	if foe != null and is_instance_valid(foe) and foe.has_method("ward_end"):
		foe.call("ward_end", false)
	if ring:
		ring.close()
	ring = null
	meter.ward_left = 0.0
	if drained:
		meter.cleanse(3.0 * drained)
	meter._pending = 0.0
	meter._raw = 0.0
	meter.bonus_rate = 0.0
	exhausted = 4.0
	if foe.global_position.distance_to(game._rat.position) < 18.0:
		game.crowd.rout(12.0)
	tune()
	foe.raid_pose(false)


func cancel_shrug() -> void:
	shrug.cancel()


func _foe_dead() -> bool:
	if foe == null or not is_instance_valid(foe):
		return true
	if foe.get("is_beaten") == true or foe.get("over") == true:
		return true
	return meter != null and meter.is_dead()


func _exit_tree() -> void:
	shrug.cancel()
	if foe != null and is_instance_valid(foe) and foe.has_method("ward_end"):
		foe.call("ward_end", true)
	if cast:
		cast.close()
	if ring:
		ring.close()
	for p: Light.Patch in glyphs.values():
		p.close()
