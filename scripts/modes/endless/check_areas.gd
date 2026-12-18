extends RefCounted
## Areas checks (called from check_flow.gd on --endless-check, or standalone via
## --endless-check --areas-check):
##   1. The road's order, end bosses, Exterminators and difficulty step multipliers.
##   2. Only an Area's own Exterminators walk in. None walk into the Abbey.
##   3. The town's end boss at 900 s town-time is the sealed Reliquary.
##   4. Walk on carries Perks, Colony, Bones, Death Toll and run time into Harbour
##      through LoadingScreen and starts Harbour's own 15-minute clock.
##   5. The Harbour's end boss at 900 s town-time is the sealed Bell of Saint Roch.
##   6. End here reaches the Results as a win, shows the Area reached, and records
##      the furthest Area reached on Run (surviving a save reload).

const Areas := preload("res://scripts/modes/endless/areas.gd")
const Roster := preload("res://scripts/modes/endless/bosses/roster.gd")
const ReliquarySealed := preload("res://scripts/modes/endless/church/reliquary_sealed.gd")
const BellSealed := preload("res://scripts/modes/endless/church/bell_sealed.gd")
const InquisitorSealed := preload("res://scripts/modes/endless/church/inquisitor_sealed.gd")
const CherubSealed := preload("res://scripts/modes/endless/church/cherub_sealed.gd")
const FieldChunk := preload("res://scripts/town/field_chunk.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")


static func exercise(flow: Node, town: Node) -> void:
	# 1. Road table order, bosses, Exterminators and difficulty step.
	var road_ids: Array[String] = Areas.ids()
	var expected_road: Array[String] = ["town", "harbour", "pits", "countryside", "abbey"]
	flow.check(road_ids == expected_road, "Areas: road order is town -> harbour -> pits -> countryside -> abbey (%s)" % str(road_ids))
	# Walk on never skips ahead. The Archangel ends the Abbey.
	flow.check(Areas.next_of("town") == "harbour" and Areas.next_of("harbour") == "pits" and Areas.next_of("pits") == "countryside"
		and Areas.next_of("countryside") == "abbey" and Areas.next_of("abbey") == ""
		and not Areas.is_last("town") and not Areas.is_last("harbour") and not Areas.is_last("pits")
		and not Areas.is_last("countryside") and Areas.is_last("abbey"),
		"Areas: Town to Harbour, Pits, Countryside and Abbey, where the road ends")
	flow.check(Areas.end_boss_of("town") == "reliquary_end" and Areas.end_boss_of("harbour") == "bell_end"
		and Areas.end_boss_of("pits") == "inquisitor_end" and Areas.end_boss_of("countryside") == "cherub_end"
		and Areas.end_boss_of("abbey") == "archangel",
		"Areas: end bosses match town=reliquary_end, harbour=bell_end, pits=inquisitor_end, countryside=cherub_end, abbey=archangel")
	flow.check(Areas.from_args(PackedStringArray(["--area=pits"])) == "pits"
		and Areas.step_of("pits") == 2 and Areas.name_of("pits") == "The Plague Pits"
		and str(Areas.of("pits").get("townsfolk", "")) == "pits",
		"Areas: --area=pits is known to the road at step 2 with Pits townsfolk")
	flow.check(Areas.from_args(PackedStringArray(["--area=countryside"])) == "countryside"
		and Areas.step_of("countryside") == 3 and Areas.name_of("countryside") == "The Countryside"
		and str(Areas.of("countryside").get("townsfolk", "")) == "countryside",
		"Areas: --area=countryside is known to the road at step 3 with Countryside townsfolk")
	flow.check(Areas.health_mult("town") < Areas.health_mult("harbour") and Areas.health_mult("harbour") < Areas.health_mult("pits")
		and Areas.health_mult("pits") < Areas.health_mult("countryside") and Areas.health_mult("countryside") < Areas.health_mult("abbey")
		and Areas.damage_mult("town") < Areas.damage_mult("harbour") and Areas.damage_mult("harbour") < Areas.damage_mult("pits")
		and Areas.damage_mult("pits") < Areas.damage_mult("countryside") and Areas.damage_mult("countryside") < Areas.damage_mult("abbey")
		and Areas.pressure_mult("town") < Areas.pressure_mult("harbour") and Areas.pressure_mult("harbour") < Areas.pressure_mult("pits")
		and Areas.pressure_mult("pits") < Areas.pressure_mult("countryside") and Areas.pressure_mult("countryside") < Areas.pressure_mult("abbey"),
		"Areas: health, damage and pressure step up town < harbour < pits < countryside < abbey")

	# The Plague Pits begun alone (--area=pits): its own streets, pits, planks and banks.
	if str(town.get("area_id")) == "pits":
		await _check_pits_streets(flow, town)
		return
	# The Countryside begun alone (--area=countryside): its fields, hedges, gates and green.
	if str(town.get("area_id")) == "countryside":
		# The Forsworn under the Hanged King's tree, the optional boss (FORSWORN.md).
		await flow.check_forsworn()
		await _check_field_streets(flow, town)
		return
	if str(town.get("area_id")) == "abbey":
		await _check_abbey(flow, town, true)
		return

	# 2. Only an Area's own Exterminators walk in (Town, Pits, Countryside & Abbey checked here; Harbour checked after Walk on).
	flow.check(str(town.get("area_id")) == "town", "Areas: fresh run begins in the town (%s)" % str(town.get("area_id")))
	var town_ok: bool = _check_roster_only(town.hunters, ["piper", "catcher", "doctor", "executioner"])
	flow.check(town_ok, "Areas: the town keeps all four of today's Exterminators")
	var pits_roster := Roster.new()
	pits_roster.set_allowed(Areas.exterminators_of("pits"))
	flow.check(_check_roster_only(pits_roster, Areas.exterminators_of("pits")), "Areas: Plague Pits uses the road table's Exterminators")
	var countryside_roster := Roster.new()
	countryside_roster.set_allowed(Areas.exterminators_of("countryside"))
	flow.check(_check_roster_only(countryside_roster, Areas.exterminators_of("countryside")), "Areas: Countryside uses the road table's Exterminators")
	var abbey_roster := Roster.new()
	abbey_roster.set_allowed(Areas.exterminators_of("abbey"))
	flow.check(abbey_roster.pool().is_empty() and abbey_roster.next() == null, "Areas: Abbey has no Exterminators")

	# Stage clean Perks, Colony, Bones, Death Toll and elapsed time in Town.
	town._rat.god_mode = true
	town.next_hand = INF
	town.rites.paused = true
	town.burnt.clear()
	town.stacks.clear()
	town.perk_order.clear()
	for pid: String in ["magnet", "gnaw"]:
		if town.perks.has(pid):
			town.grant_perk(pid)
	var sim: ColonySim = town._colony.sim
	for existing_id: int in sim.rat_ids():
		sim.kill_rat(existing_id)
	sim.flush_events()
	var origin: Vector3 = town._rat.global_position
	for k in 24:
		var a: float = TAU * float(k) / 24.0
		var flat: Vector2 = town._colony.nav.resolve_xy(Vector2(origin.x + cos(a) * 1.5, origin.z + sin(a) * 1.5))
		sim.add_rat(false, Vector3(flat.x, 0.0, flat.y), 0)
	town._colony.sim.relayout()
	town._colony._emit_counts_changed()
	town.director.elapsed = maxf(float(town.director.elapsed), 185.0)
	town.director.bones += 17
	town.director.dead_count += 23
	var expected_rats: int = sim.rat_count()
	var expected_bones: int = int(town.director.bones)
	var expected_toll: int = int(town.director.dead_count)
	var expected_elapsed: float = float(town.director.elapsed)

	# 3. At 900 s town-time in Town, the sealed Reliquary arrives (not the Archangel).
	var t_church: Node = town.church
	await _bring_end_boss(flow, town, "reliquary_end")
	var reliquary: Node3D = t_church.active.get("reliquary_end") as Node3D
	flow.check(reliquary != null and not t_church.active.has("archangel"),
		"Areas: Town's end boss at 15:00 is the sealed Reliquary (active=%s)" % str(t_church.active.keys()))
	if reliquary == null:
		return

	# Defeat Town's Reliquary and verify the End here / Walk on page opens with both choices.
	await _defeat_reliquary_end(flow, town, reliquary)
	var t_page: Control = t_church.page as Control
	var t_end_btn: Button = t_page.choices.get_child(0) as Button
	var t_walk_btn: Button = t_page.choices.get_child(1) as Button
	flow.check(bool(t_page.get("won")) and t_end_btn.visible and t_walk_btn.visible,
		"Areas: beating Town's Reliquary offers End here and Walk on")
	if not bool(t_page.get("won")):
		return

	# 4. Walk on carries Perks, Colony, Bones, Death Toll and elapsed time into Harbour and resets Harbour's clock.
	var round_path: String = str(Run.config.round_scene)
	# The Colony bred and fed through the fight: carry-over is measured as Walk on is chosen.
	expected_rats = town._colony.sim.rat_count()
	# The King's signet, once taken, rides with the run until the Hanged King's tree.
	town.signet.carried = true
	# Walk on must restore a purchased upgrade without restoring the Altar tribute.
	town.grant_perk("wyrm")
	town.sources.colony_kill()
	town.grant_perk("swift")
	town.rites.Forsaking.give_up(town, "swift")
	town.grant_perk("miasma")
	for i in 6:
		town.grant_perk("plague_bearers")
	town.grant_perk("upgrade_plague_bearers")
	var favourites: Array = town.lean.liked.duplicate()
	for id: String in ["upgrade_pox", "teeth", "sinew", "upgrade_lash"]:
		town.grant_perk(id)
	var offers: Array = town.marked_hand("Great Bubo") + town.marked_hand("Great Bubo")
	flow.check(offers.has(town.perks.manifest_great_bubo) and offers.has(town.perks.manifest_rat_wheel)
			and town.stacks.get("lash") == 1 and town.stacks.get("plague_bearers") == 5,
		"Both legendary Perks appear within two hands. Millwheel brings Tail Flail and Plague-bearers cap at five")
	for id: String in ["manifest_great_bubo", "manifest_rat_wheel", "march"]:
		town.grant_perk(id)
	var cap: int = town._colony.follower_cap
	var angered: Array = town.wrath.duplicate()
	var manifested: Array = town.forms
	var sworn: Array = town.patrons.duplicate()
	var incubated: int = town.sources.egg_kills
	var last_boss: float = town.arrivals.last
	t_walk_btn.pressed.emit()
	var harbour: Node = await _wait_for_new_round(flow, round_path, town, 20000)
	flow.check(harbour != null and harbour != town and str(harbour.get("area_id")) == "harbour",
		"Areas: Walk on loads the Harbour through LoadingScreen (area=%s)" % (str(harbour.get("area_id")) if harbour != null else "null"))
	if harbour == null or harbour == town:
		return
	flow.check(incubated > 0 and harbour.sources.egg_kills == incubated and harbour.stacks.wyrm == 1 and not harbour.effects.amount("wyrm"), "Walk on keeps an unhatched Egg")
	flow.check(bool(harbour.signet.carried) and not bool(harbour.signet.beaten),
		"Areas: the King's signet rides through Walk on (carried=%s)" % str(harbour.signet.carried))
	flow.check(harbour.arrivals.last == last_boss and not harbour.announce.first_arrival("reliquary"), "Walk on keeps the arrival time and the Reliquary intro")
	# Read the restored Colony before the Harbour can breed or kill any rats.
	var h_rats: int = harbour._colony.sim.rat_count()
	harbour.signet.carried = false
	harbour._rat.god_mode = true
	harbour.next_hand = INF
	harbour.rites.paused = true
	await flow.get_tree().physics_frame
	await flow.get_tree().physics_frame

	flow.check(cap > 100 and harbour._colony.follower_cap == cap, "Walk on restores the cap from the carried Perks (%d)" % cap)
	flow.check(not harbour.stacks.has("swift") and harbour.effects.amount("black_fog") == 1
			and harbour.rites.cost(PerkDef.Tier.RARE) == 8 and harbour.lean.liked == favourites and harbour.forms == manifested
			and harbour.patrons == sworn and manifested.size() == 2 and sworn.size() == 2
			and harbour.temptations.get("march") == 1 and harbour.wrath == angered,
		"Walk on keeps both Patrons, both forms, Temptations, Wrath and Black Fog, leaves the tribute behind and resets purple prices")
	var h_magnet: int = int(harbour.stacks.get("magnet", 0))
	var h_gnaw: int = int(harbour.stacks.get("gnaw", 0))
	var h_vigil: float = float(harbour.director.vigilance)
	var h_area_t: float = float(harbour.director.area_elapsed())
	var h_elapsed: float = float(harbour.director.elapsed)
	flow.check(h_magnet >= 1 and h_gnaw >= 1 and h_rats == expected_rats,
		"Areas: Walk on carries Perks and Colony (magnet=%d, gnaw=%d, rats=%d/%d)" % [h_magnet, h_gnaw, h_rats, expected_rats])
	flow.check(int(harbour.director.bones) >= expected_bones and int(harbour.director.dead_count) >= expected_toll and h_elapsed >= expected_elapsed,
		"Areas: Walk on carries Bones, Death Toll and run time (bones=%d/%d, toll=%d/%d, elapsed=%.1f/%.1f)" % [
			int(harbour.director.bones), expected_bones, int(harbour.director.dead_count), expected_toll, h_elapsed, expected_elapsed])
	flow.check(h_vigil < 0.5 and h_area_t < 5.0 and int(harbour.church.next) == 0 and is_equal_approx(float(harbour.church.began), 0.0),
		"Areas: Walk on starts Harbour's fresh 15-minute clock and Church hours (vigil=%.2f, area_t=%.2f, church.next=%d)" % [
			h_vigil, h_area_t, int(harbour.church.next)])
	flow.check(float(harbour.get("area_health_mult")) > 1.3 and float(harbour.get("area_damage_mult")) > 1.1 and float(harbour.get("area_pressure_mult")) > 1.15,
		"Areas: Harbour applies step-1 difficulty scaling (hp=%.2f, dmg=%.2f, pres=%.2f)" % [
			float(harbour.get("area_health_mult")), float(harbour.get("area_damage_mult")), float(harbour.get("area_pressure_mult"))])

	# Harbour's Exterminators: the road table's (the town's four stand in until its own are built).
	var harbour_ok: bool = _check_roster_only(harbour.hunters, Areas.exterminators_of("harbour"))
	flow.check(harbour_ok, "Areas: only the Harbour's Exterminators walk in")

	# The Harbour's own streets: open water stops the swarm; planks and decks carry it.
	await _check_harbour_streets(flow, harbour)

	# Harbour's townsfolk: Dockers, Fishwives with fish guts, Sailors in knots, Harbour Watch.
	await preload("res://scripts/modes/endless/check_harbour_folk.gd").exercise(flow, harbour)

	# 5. At 900 s town-time in Harbour, the sealed Bell of Saint Roch arrives (not the Archangel).
	var h_church: Node = harbour.church
	await _bring_end_boss(flow, harbour, "bell_end")
	var bell: Node3D = h_church.active.get("bell_end") as Node3D
	flow.check(bell != null and not h_church.active.has("archangel"),
		"Areas: Harbour's end boss at 15:00 is the sealed Bell of Saint Roch (active=%s)" % str(h_church.active.keys()))
	if bell == null:
		return
	await _check_bell_square(flow, harbour, bell)

	# 6. Beating Harbour's Bell offers Walk on too; choosing End here reaches Results as a win and records furthest Area.
	await _defeat_bell_end(flow, harbour, bell)
	var h_page: Control = h_church.page as Control
	var h_end_btn: Button = h_page.choices.get_child(0) as Button
	var h_walk_btn: Button = h_page.choices.get_child(1) as Button
	flow.check(bool(h_page.get("won")) and h_end_btn.visible and h_walk_btn.visible,
		"Areas: beating the Harbour's Bell offers End here and Walk on to the Pits")
	if not bool(h_page.get("won")):
		return
	Run.furthest_area = ""
	h_end_btn.pressed.emit()
	await flow.wait_seconds(0.4)
	var panel: ResultsPanel = harbour.get_node("HUD").get("_results") as ResultsPanel
	flow.check(harbour.director.has_ended() and str(harbour.director.end_reason) == "area_beaten"
		and panel != null and panel.is_visible_in_tree(),
		"Areas: End here reaches Results as a win (reason=%s, shown=%s)" % [
			str(harbour.director.end_reason), str(panel != null and panel.is_visible_in_tree())])
	flow.check(panel != null and panel.area_id == "harbour" and panel.area_name == "The Harbour"
		and panel.values.size() == 4,
		"Areas: Results show the Area reached while keeping the four rows (area=%s/%s, rows=%d)" % [
			panel.area_id if panel != null else "", panel.area_name if panel != null else "", panel.values.size() if panel != null else -1])
	flow.check(Run.furthest_area == "harbour", "Areas: Run recorded furthest Area reached (%s)" % Run.furthest_area)
	Run.load_run()
	flow.check(Run.furthest_area == "harbour", "Areas: furthest Area survived a save reload (%s)" % Run.furthest_area)


## The Plague Pits' own streets (--area=pits): every street stands on the Pits'
## kinds; an open pit shuts the Colony's field and walls off the Lead Rat and the
## townsfolk, and a rat pushed into one is put back on its lip; the planks and
## the banks between the pits carry the swarm across the pit band; the
## Gravedigger Captain may cut a trench across a plank's one end but never the
## second that would shut the Lead Rat on it; a Square opened over the Pits lies
## on open ground and leaves the pits' walls; the Inquisitor lands on it and seals
## on open ground, no stake in a pit.
static func _check_pits_streets(flow: Node, pits: Node) -> void:
	var lead: Node3D = pits._rat
	lead.god_mode = true
	pits.next_hand = INF
	pits.rites.paused = true
	pits._spawner._next_hunt = INF
	await _settle_streets(flow, pits)
	var kinds: Array[String] = []
	var strays: Array[String] = []
	for street: Variant in pits.chunks.values():
		var kind: String = str(street.get("kind"))
		kinds.append(kind)
		if not Areas.PITS_STREETS.has(kind) and kind != "pits_rite":
			strays.append(kind)
	flow.check(bool(pits.get("pits_ground")) and not kinds.is_empty() and strays.is_empty(),
		"Pits streets: the Plague Pits stand on their own streets (%d streets, strays=%s)" % [kinds.size(), str(strays)])

	var nav: NavField = pits._colony.nav
	var space: PhysicsDirectSpaceState3D = pits.get_viewport().find_world_3d().direct_space_state
	var probe := PhysicsPointQueryParameters3D.new()
	var list: Array[Dictionary] = pits.pits()
	var seen := 0
	var mouths := 0
	var holes := 0
	var shut := 0
	var walled := 0
	var known := 0
	var saved := 0
	var planks := 0
	var planks_open := 0
	var banks := 0
	var banks_open := 0
	for pit: Dictionary in list:
		var r: Rect2 = pit["rect"]
		if not nav.bounds.grow(-2.0).encloses(r):
			continue
		seen += 1
		var poly: PackedVector2Array = pit["poly"]
		var inside := poly.size() >= 8 and Geometry2D.is_point_in_polygon(r.get_center(), poly)
		for q: Vector2 in poly:
			inside = inside and r.grow(0.01).has_point(q)
		if inside:
			mouths += 1
		for o: Rect2 in pit["open"]:
			var inner := o.grow(-0.7)
			if inner.size.x <= 0.0 or inner.size.y <= 0.0:
				continue
			for t: Vector2 in [Vector2(0.5, 0.5), Vector2(0.15, 0.2), Vector2(0.85, 0.8)]:
				var q: Vector2 = inner.position + inner.size * t
				holes += 1
				if nav.is_blocked_xy(q.x, q.y):
					shut += 1
				probe.position = Vector3(q.x, 0.4, q.y)
				if not space.intersect_point(probe, 1).is_empty():
					walled += 1
				if pits.is_in_pit(Vector3(q.x, 0.0, q.y)):
					known += 1
				var back: Vector2 = nav.resolve_xy(q)
				if not pits.is_in_pit(Vector3(back.x, 0.0, back.y)) and not nav.is_blocked_xy(back.x, back.y):
					saved += 1
		for plank: Dictionary in pit["planks"]:
			var a: Vector3 = plank["a"]
			var b: Vector3 = plank["b"]
			planks += 1
			var whole: bool = nav.clear_line_xy(Vector2(a.x, a.z), Vector2(b.x, b.z))
			for t: float in [0.2, 0.35, 0.5, 0.65, 0.8]:
				var on: Vector3 = a.lerp(b, t)
				whole = whole and not nav.is_blocked_xy(on.x, on.z) and not pits.is_in_pit(on)
			if whole:
				planks_open += 1
		# The banks beside the pit's ends cross the pit band from the lane to the far bank.
		for x: float in [r.position.x - 0.8, r.end.x + 0.8]:
			banks += 1
			if nav.clear_line_xy(Vector2(x, r.position.y + 0.3), Vector2(x, r.end.y - 0.3)) \
					and not pits.is_in_pit(Vector3(x, 0.0, r.get_center().y)):
				banks_open += 1
	flow.check(seen >= 3 and mouths == seen,
		"Pits streets: every pit's ragged mouth lies inside its walls' rect (%d of %d)" % [mouths, seen])
	flow.check(holes >= 6 and shut == holes,
		"Pits streets: an open pit shuts the Colony's field (%d of %d points shut, %d pits)" % [shut, holes, seen])
	flow.check(holes > 0 and walled == holes,
		"Pits streets: an open pit walls off the Lead Rat and the townsfolk (%d of %d points walled)" % [walled, holes])
	flow.check(holes > 0 and known == holes and saved * 10 >= holes * 9,
		"Pits streets: the round knows its pits, and a rat pushed into one is put back on its lip (%d of %d known, %d back)" % [
			known, holes, saved])
	flow.check(planks >= 2 and planks_open == planks,
		"Pits streets: the swarm may cross every plank end to end (%d of %d open)" % [planks_open, planks])
	flow.check(banks >= 4 and banks_open == banks,
		"Pits streets: the banks beside the pits cross the pit band (%d of %d open)" % [banks_open, banks])
	print("PITS_STREETS streets=%d pits=%d/%d mouths=%d holes=%d shut=%d walled=%d known=%d back=%d planks=%d/%d banks=%d/%d" % [
		kinds.size(), seen, list.size(), mouths, holes, shut, walled, known, saved, planks_open, planks, banks_open, banks])

	await _check_pits_trenches(flow, pits, list)

	# A Square opened over the Pits: on open ground, the pits' walls left standing.
	# The Lead Rat is set down at it so its four streets stand in the field.
	var sq: Vector3 = pits.squares.take(pits)
	lead.global_position = Vector3(sq.x, lead.global_position.y, sq.z)
	lead.velocity = Vector3.ZERO
	# Long enough for the round to see the Lead Rat in another street and move its field.
	for _f in 30:
		_clear_interrupts(pits)
		await flow.get_tree().physics_frame
	await _settle_streets(flow, pits)
	nav = pits._colony.nav
	var edge: Dictionary = pits.pit_edge(sq)
	var kept := 0
	var near := 0
	for pit: Dictionary in pits.pits():
		var r: Rect2 = pit["rect"]
		if r.get_center().distance_to(Vector2(sq.x, sq.z)) > 34.0 or not nav.bounds.grow(-2.0).encloses(r):
			continue
		for o: Rect2 in pit["open"]:
			if o.size.x < 1.6 or o.size.y < 1.6:
				continue
			near += 1
			if pits._colony.nav.is_blocked_xy(o.get_center().x, o.get_center().y):
				kept += 1
	var sq_blocked: bool = nav.is_blocked_xy(sq.x, sq.z)
	flow.check(sq.is_finite() and nav.bounds.has_point(Vector2(sq.x, sq.z)) and not sq_blocked and not pits.is_in_pit(sq)
			and float(edge.get("distance", INF)) >= 6.0,
		"Pits streets: a Square opens on open ground (at %.1f, %.1f; pit %.1f m off; blocked=%s)" % [
			sq.x, sq.z, float(edge.get("distance", -1.0)), str(sq_blocked)])
	flow.check(near >= 1 and kept == near,
		"Pits streets: a Square leaves the pits by it standing (%d of %d still shut)" % [kept, near])

	# The Pits' end boss: the Inquisitor lands on its Square and seals it with his stakes on open ground.
	var end_kind: String = Areas.end_boss_of("pits")
	await _bring_end_boss(flow, pits, end_kind)
	var boss: Node3D = pits.church.active.get(end_kind) as Node3D
	flow.check(end_kind == "inquisitor_end" and boss != null and not pits.church.active.has("archangel"),
		"Pits streets: the Pits' end boss at 15:00 is the sealed Inquisitor (active=%s)" % str(pits.church.active.keys()))
	if boss == null:
		return
	var t0: int = Run.now_ms()
	while is_instance_valid(boss) and not bool(boss.get("sealed")) and Run.now_ms() - t0 < 25000:
		_clear_interrupts(pits)
		await flow.get_tree().physics_frame
	if not is_instance_valid(boss):
		flow.check(false, "Pits streets: the Inquisitor's seal finds its Square (he is gone)")
		return
	var ring_at: Vector3 = boss.get("ring_at")
	var ring_r: float = float(boss.get("ring_r"))
	var ring: Array = boss.get("ring_kit") as Array
	var in_pits := 0
	for stake: Variant in ring:
		# Each stake is [angle, lands_at, bound] round his ring.
		var at: Vector3 = ring_at + (boss.call("_dir", float((stake as Array)[0])) as Vector3) * ring_r
		if pits.is_in_pit(at):
			in_pits += 1
	var square: Vector3 = boss.get("square")
	var ring_edge: Dictionary = pits.pit_edge(ring_at)
	flow.check(bool(boss.get("sealed")) and not pits.is_in_pit(ring_at) and not pits.is_in_pit(square)
			and not pits._colony.nav.is_blocked_xy(ring_at.x, ring_at.z),
		"Pits streets: the Inquisitor's seal closes on open ground (at %.1f, %.1f; pit %.1f m off)" % [
			ring_at.x, ring_at.z, float(ring_edge.get("distance", -1.0))])
	flow.check(ring.size() * 3 >= InquisitorSealed.STAKES and in_pits == 0,
		"Pits streets: the Inquisitor's stakes ring his seal on the earth (%d of %d stand, %d in a pit, r=%.1f)" % [
			ring.size(), InquisitorSealed.STAKES, in_pits, ring_r])
	print("PITS_INQUISITOR square=(%.1f, %.1f) ring=(%.1f, %.1f) r=%.1f ring_pit=%.1f stakes=%d/%d in_pits=%d" % [
		square.x, square.z, ring_at.x, ring_at.z, ring_r, float(ring_edge.get("distance", -1.0)), ring.size(),
		InquisitorSealed.STAKES, in_pits])

## The Countryside's own streets (--area=countryside): every street stands on
## the Countryside's kinds; the round's hooks know its fields, hedges, road and
## green; a hedge, wall or hurdle shuts the Colony's field and walls off the Lead
## Rat, a gate or gap through one is open both ways; no open ground in any street
## is cut off from the Lead Rat (each street is crossable, water by its ford and
## bridge); a Square ahead of the green opens on it, and the Bell lands there and
## seals on open ground.
static func _check_field_streets(flow: Node, fields: Node) -> void:
	const KINDS := ["stubble", "pasture", "ploughed", "orchard"]
	var lead: Node3D = fields._rat
	lead.god_mode = true
	fields.next_hand = INF
	fields.rites.paused = true
	fields._spawner._next_hunt = INF
	await _settle_streets(flow, fields)
	var kinds: Array[String] = []
	var strays: Array[String] = []
	for street: Variant in fields.chunks.values():
		var kind: String = str(street.get("kind"))
		kinds.append(kind)
		if not Areas.COUNTRYSIDE_STREETS.has(kind) and kind != "green" and kind != "field_rite" and kind != FieldChunk.HANGED:
			strays.append(kind)
	flow.check(bool(fields.get("field_ground")) and not kinds.is_empty() and strays.is_empty(),
		"Field streets: the Countryside stands on its own streets (%d streets, strays=%s)" % [kinds.size(), str(strays)])

	# The hooks.
	var list: Array[Dictionary] = fields.fields()
	var lines: Array[Dictionary] = fields.hedges()
	var road: PackedVector3Array = fields.road_points()
	var green: Variant = fields.green_cell(lead.global_position)
	var odd := 0
	for f: Dictionary in list:
		if not KINDS.has(str(f.get("kind"))) or not (f.get("rect") is Rect2) or not (f.get("cell") is Vector2i):
			odd += 1
	for h: Dictionary in lines:
		if not ["hedge", "wall", "hurdle"].has(str(h.get("kind"))) or not (h.get("a") is Vector3) or not (h.get("b") is Vector3):
			odd += 1
	var green_ok: bool = green is Vector2i and str(fields.street_kind_at(green)) == "green"
	flow.check(list.size() >= 4 and lines.size() >= 10 and road.size() >= 5 and green_ok and odd == 0,
		"Field streets: the hooks know the fields, hedges, road and green (fields=%d hedges=%d road=%d green=%s odd=%d)" % [
			list.size(), lines.size(), road.size(), str(green), odd])

	# Hedges, walls and hurdles shut the field and wall off the Lead Rat.
	var nav: NavField = fields._colony.nav
	var space: PhysicsDirectSpaceState3D = fields.get_viewport().find_world_3d().direct_space_state
	var probe := PhysicsPointQueryParameters3D.new()
	var inner := nav.bounds.grow(-2.0)
	var points := 0
	var shut := 0
	var walled := 0
	var by_kind := {"hedge": 0, "wall": 0, "hurdle": 0}
	for h: Dictionary in lines:
		var a: Vector3 = h["a"]
		var b: Vector3 = h["b"]
		if not inner.has_point(Vector2(a.x, a.z)) or not inner.has_point(Vector2(b.x, b.z)) or a.distance_to(b) < 1.0:
			continue
		by_kind[str(h["kind"])] += 1
		for t: float in [0.3, 0.5, 0.7]:
			var p := a.lerp(b, t)
			points += 1
			if nav.is_blocked_xy(p.x, p.z):
				shut += 1
			probe.position = Vector3(p.x, 0.5, p.z)
			if not space.intersect_point(probe, 1).is_empty():
				walled += 1
	flow.check(points >= 30 and shut == points,
		"Field streets: a hedge, wall or hurdle shuts the Colony's field (%d of %d points; hedges=%d walls=%d hurdles=%d)" % [
			shut, points, by_kind["hedge"], by_kind["wall"], by_kind["hurdle"]])
	flow.check(points > 0 and walled == points,
		"Field streets: a hedge, wall or hurdle walls off the Lead Rat and the townsfolk (%d of %d points)" % [walled, points])

	# The ways through: open in the field and to the Lead Rat, both ways across.
	var ways := 0
	var ways_open := 0
	var hung := 0
	var stuck: Array[String] = []
	for g: Dictionary in fields.field_gates():
		var at: Vector3 = g["at"]
		var across: Vector3 = g["across"]
		if not inner.has_point(Vector2(at.x, at.z)):
			continue
		ways += 1
		if bool(g.get("gate", false)):
			hung += 1
		var a := at - across * 2.0
		var b := at + across * 2.0
		probe.position = Vector3(at.x, 0.5, at.z)
		if not nav.is_blocked_xy(at.x, at.z) and nav.clear_line_xy(Vector2(a.x, a.z), Vector2(b.x, b.z)) and space.intersect_point(probe, 1).is_empty():
			ways_open += 1
		elif stuck.size() < 4:
			stuck.append("(%.1f,%.1f)" % [at.x, at.z])
	flow.check(ways >= 6 and hung >= 2 and ways_open == ways,
		"Field streets: every gate and gap through a hedge is open both ways (%d of %d open, %d gates hung, shut at %s)" % [
			ways_open, ways, hung, ",".join(stuck)])

	# Every street crossable: the Lead Rat set down in each street round the
	# start in turn, no open ground in it is cut off from it.
	var start := lead.global_position
	var start_cell: Vector2i = fields.coordinate_at(start)
	var whole := 0
	var open_n := 0
	var reached := 0
	var pockets: Array[String] = []
	var crossed: Array[String] = []
	for dz in range(-2, 3):
		for dx in range(-2, 3):
			var cell := start_cell + Vector2i(dx, dz)
			var r := Rect2(Vector2(cell * 28) - Vector2(14.0, 14.0), Vector2(28.0, 28.0))
			lead.global_position = Vector3(cell.x * 28, lead.global_position.y, cell.y * 28)
			lead.velocity = Vector3.ZERO
			for _f in 20:
				_clear_interrupts(fields)
				await flow.get_tree().physics_frame
			await _settle_streets(flow, fields)
			nav = fields._colony.nav
			var from := nav.resolve_xy(Vector2(cell * 28))
			lead.global_position = Vector3(from.x, lead.global_position.y, from.y)
			if not nav.bounds.grow(-0.5).encloses(r):
				continue
			whole += 1
			crossed.append(str(fields.street_kind_at(cell)))
			var reach := nav.clone()
			reach.update_flow(from)
			for i in 18:
				for j in 18:
					var p := r.position + Vector2(0.8 + i * 1.54, 0.8 + j * 1.54)
					var c := floori((p.x - reach.bounds.position.x) / NavField.FLOW_CELL)
					var row := floori((p.y - reach.bounds.position.y) / NavField.FLOW_CELL)
					var idx := row * reach.f_cols + c
					if nav.is_blocked_xy(p.x, p.y) or reach._f_solid[idx] != 0:
						continue
					open_n += 1
					if reach._dist[idx] >= 0:
						reached += 1
					elif pockets.size() < 6:
						pockets.append("%s@(%.1f,%.1f)" % [str(fields.street_kind_at(cell)), p.x, p.y])
	flow.check(whole >= 20 and open_n > 0 and reached == open_n,
		"Field streets: every street is crossable, no open ground cut off (%d of %d points in %d streets: %s; cut off: %s)" % [
			reached, open_n, whole, ",".join(crossed), ",".join(pockets)])
	print("FIELD_STREETS streets=%d fields=%d hedges=%d road=%d green=%s points=%d shut=%d walled=%d ways=%d/%d hung=%d reached=%d/%d whole=%d field=%s crossed=%s" % [
		kinds.size(), list.size(), lines.size(), road.size(), str(green), points, shut, walled, ways_open, ways, hung, reached, open_n, whole,
		str(nav.bounds.size), ",".join(crossed)])

	# The Square: the Lead Rat on the green's row, heading for it, finds the green.
	if not (green is Vector2i):
		return
	var g_cell: Vector2i = green
	var middle := Vector3(g_cell.x * 28 + 14, 0.0, g_cell.y * 28 + 14)
	var stand := nav.resolve_xy(Vector2(middle.x - 32.0, middle.z))
	lead.global_position = Vector3(stand.x, lead.global_position.y, stand.y)
	lead.velocity = Vector3.ZERO
	for _f in 30:
		_clear_interrupts(fields)
		await flow.get_tree().physics_frame
	await _settle_streets(flow, fields)
	stand = fields._colony.nav.resolve_xy(Vector2(middle.x - 32.0, middle.z))
	lead.global_position = Vector3(stand.x, lead.global_position.y, stand.y)
	fields._colony.set("heading", Vector3.RIGHT)
	var sq: Vector3 = fields.squares.take(fields)
	# The Lead Rat set down at it so its four streets stand in the field.
	lead.global_position = Vector3(sq.x, lead.global_position.y, sq.z)
	lead.velocity = Vector3.ZERO
	for _f in 30:
		_clear_interrupts(fields)
		await flow.get_tree().physics_frame
	await _settle_streets(flow, fields)
	nav = fields._colony.nav
	var sq_top := Vector2i(roundi((sq.x - 14.0) / 28.0), roundi((sq.z - 14.0) / 28.0))
	var sq_blocked: bool = nav.is_blocked_xy(sq.x, sq.z)
	var hedge_near := 0
	for h: Dictionary in fields.hedges():
		var a: Vector3 = h["a"]
		var b: Vector3 = h["b"]
		var q := Geometry2D.get_closest_point_to_segment(Vector2(sq.x, sq.z), Vector2(a.x, a.z), Vector2(b.x, b.z))
		if q.distance_to(Vector2(sq.x, sq.z)) < 8.0:
			hedge_near += 1
	flow.check(sq.is_finite() and str(fields.street_kind_at(sq_top)) == "green" and not sq_blocked and hedge_near == 0,
		"Field streets: a Square ahead of the green opens on the green (at %.1f, %.1f; street %s; blocked=%s; hedges within 8 m=%d)" % [
			sq.x, sq.z, str(fields.street_kind_at(sq_top)), str(sq_blocked), hedge_near])

	# The Countryside's end boss: the Cherub lands on its Square and seals on open
	# ground, the Lead Rat back on the green's row heading for it.
	lead.global_position = Vector3(stand.x, lead.global_position.y, stand.y)
	lead.velocity = Vector3.ZERO
	for _f in 30:
		_clear_interrupts(fields)
		await flow.get_tree().physics_frame
	await _settle_streets(flow, fields)
	fields._colony.set("heading", Vector3.RIGHT)
	await _bring_end_boss(flow, fields, "cherub_end")
	var cherub: Node3D = fields.church.active.get("cherub_end") as Node3D
	flow.check(cherub != null and not fields.church.active.has("archangel"),
		"Field streets: the Countryside's end boss at 15:00 is the sealed Cherub (active=%s)" % str(fields.church.active.keys()))
	if cherub == null:
		return
	var t0: int = Run.now_ms()
	while is_instance_valid(cherub) and not bool(cherub.get("sealed")) and Run.now_ms() - t0 < 25000:
		_clear_interrupts(fields)
		await flow.get_tree().physics_frame
	if not is_instance_valid(cherub):
		flow.check(false, "Field streets: the Cherub's seal finds its Square (the Cherub is gone)")
		return
	nav = fields._colony.nav
	var ring_at: Vector3 = cherub.get("ring_at")
	var ring_r: float = float(cherub.get("ring_r"))
	var square: Vector3 = cherub.get("square")
	# The seal now crosses hedges continuously. Sample the same 44 positions
	# as before to check that at least a third still lies on open ground.
	var rim: RefCounted = cherub.get("_rim")
	var open := 0
	for i in 44:
		var p := Vector2(ring_at.x, ring_at.z) + Vector2.from_angle(TAU * i / 44) * ring_r
		if nav.bounds.has_point(p) and not nav.is_blocked_xy(p.x, p.y):
			open += 1
	var cherub_top := Vector2i(roundi((square.x - 14.0) / 28.0), roundi((square.z - 14.0) / 28.0))
	flow.check(bool(cherub.get("sealed")) and not nav.is_blocked_xy(ring_at.x, ring_at.z) and str(fields.street_kind_at(cherub_top)) == "green",
		"Field streets: the Cherub's seal closes on the green (square %.1f, %.1f on %s; ring at %.1f, %.1f)" % [
			square.x, square.z, str(fields.street_kind_at(cherub_top)), ring_at.x, ring_at.z])
	flow.check(rim != null and rim.size.is_equal_approx(Vector2(ring_r, CherubSealed.RING_BAND)) and open * 3 >= 44,
		"Field streets: the joined ring crosses open ground (%d of 44 samples)" % open)
	print("FIELD_CHERUB square=(%.1f, %.1f) street=%s ring=(%.1f, %.1f) r=%.1f open=%d/44" % [
		square.x, square.z, str(fields.street_kind_at(cherub_top)), ring_at.x, ring_at.z, ring_r, open])

	# Past the Cherub, Walk on takes this Colony through the Abbey gates.
	var church: Node = fields.church
	cherub.call("hush")
	cherub.call("_drop_ring")
	church.active.erase("cherub_end")
	cherub.queue_free()
	await flow.get_tree().physics_frame
	church.won("cherub_end")
	var walk_btn: Button = church.page.choices.get_child(1) as Button
	var offered: bool = bool(church.page.get("won")) and walk_btn.visible and bool(church.page.get("can_walk_on"))
	var elapsed: float = fields.director.elapsed
	var rats: int = fields._colony.sim.rat_count()
	walk_btn.pressed.emit()
	var abbey: Node = await _wait_for_new_round(flow, str(Run.config.round_scene), fields, 30000)
	flow.check(offered and abbey != null and abbey.get("area_id") == "abbey",
		"Field streets: past the Cherub, Walk on enters the Abbey")
	if abbey == null or abbey.get("area_id") != "abbey":
		return
	flow.check(abbey.director.elapsed >= elapsed and abbey._colony.sim.rat_count() == rats
			and abbey.director.area_elapsed() < 5.0 and abbey.church.next == 0,
		"Abbey: the Colony and run time carry across, the Church starts fresh")
	await _check_abbey(flow, abbey)


static func _check_abbey(flow: Node, abbey: Node, fresh := false) -> void:
	abbey._rat.god_mode = true
	abbey.next_hand = INF
	abbey.rites.paused = true
	flow.check(abbey.rites.cost(PerkDef.Tier.RARE) == 8, "Abbey starts at the base Rare price")
	await _settle_streets(flow, abbey)
	var church: Node = abbey.church
	var nav: NavField = abbey._colony.nav
	var open := true
	for z in range(-24, 25):
		if nav.is_blocked_xy(0, z):
			open = false
	flow.check(abbey.street_kind_at(Vector2i.ZERO) == "nave" and open and nav.is_blocked_xy(6.55, 4.65),
		"Abbey: stone piers leave the length of the nave open")
	var nuns := 0
	var nearest: Person
	for p: Person in abbey.crowd.people:
		if p.role == "abbey_nun" and p.band.host == abbey.crowd.abbey:
			nuns += 1
			if nearest == null or p.position.length_squared() < nearest.position.length_squared():
				nearest = p
	flow.check(nuns > 0 and not abbey.prey.creatures.is_empty() and not abbey.allows_exterminators(),
		"Abbey: Nuns and Prey inhabit the side rooms, no Exterminators enter")
	if fresh and nearest != null:
		# The opening room is normally quiet. Give one Nun a handbell, walk
		# close enough to startle her and rout the Band on its way to the altar.
		# The Guard come by the Area clock alone (pressure.gd trigger_hue_and_cry):
		# rung before their minute, her bell calls no one.
		var start := nearest.position
		var altar := nearest.spot
		var folk: Node = abbey.crowd.abbey
		var pressure: Node = abbey.crowd.pressure
		var hues_was: int = pressure.hue_and_cries
		nearest.prop = "chapel_bell"
		abbey._rat.position = start + Vector3.BACK * 4.0
		abbey._rat.velocity = Vector3.ZERO
		var routed := false
		for _frame in 10 * Engine.physics_ticks_per_second:
			_clear_interrupts(abbey)
			await flow.get_tree().physics_frame
			if not routed and nearest.position.distance_to(start) > 2.0:
				abbey.crowd.rout(12.0)
				routed = true
			if nearest.prop == "":
				break
		var rang: bool = nearest.prop == "" and nearest.flee_wait <= 0.0
		flow.check(routed and rang and nearest.position.distance_to(altar) < 0.7 and folk.bells == 0 and pressure.hue_and_cries == hues_was
				and not _guard_called(abbey),
			"Abbey: a routed Nun reaches her chapel and rings her handbell, and before their minute the Guard do not come")
		# From the Guard's minute her bell calls them. The clock stands at that
		# minute with the Church's first hour taken as passed (no hour within 25 s)
		# and the Bands of the minutes passed announced; the Area's own timed calls
		# are held as tests/town_flow.gd holds them, so the Guard who come are her bell's.
		var guard_at: float = float(pressure.ladder.rung_of("abbey_guard").arrive) * 60.0
		var next_was: int = church.next
		var hue_was: float = pressure._next_hue
		var cordon_was: float = pressure._next_cordon
		church.next = 1
		_set_town_seconds(abbey.director, guard_at)
		for rung: Dictionary in pressure.ladder.rungs:
			if float(rung.arrive) * 60.0 <= guard_at:
				pressure.announced[str(rung.id)] = true
		pressure._next_hue = INF
		pressure._next_cordon = INF
		nearest.prop = "chapel_bell"
		folk.enlist(nearest)
		var answered := false
		for _frame in 8 * Engine.physics_ticks_per_second:
			_clear_interrupts(abbey)
			await flow.get_tree().physics_frame
			answered = folk.bells > 0 and _guard_called(abbey)
			if answered:
				break
		church.next = next_was
		pressure._next_hue = hue_was
		pressure._next_cordon = cordon_was
		flow.check(answered and nearest.prop == "" and nearest.position.distance_to(altar) < 0.7,
			"Abbey: from the Guard's minute on the Area clock, the Guard answer her handbell")
	# Cross each hour with the live schedule and allow its Bands through the
	# arches. Skip the fights themselves, already exercised by --church-check.
	for kind: String in ["reliquary", "inquisitor", "bell", "reliquary", "inquisitor", "bell"]:
		abbey.director.elapsed = maxf(abbey.director.elapsed, abbey.arrivals.last + abbey.arrivals.GAP)
		_set_town_seconds(abbey.director, church.due_seconds(church.next))
		for _frame in 140:
			_clear_interrupts(abbey)
			await flow.get_tree().process_frame
		var foe: Node3D = church.active.get(kind)
		if not foe:
			flow.check(false, "Abbey: the Church brings " + kind)
			return
		church.active.erase(kind)
		foe.queue_free()
	flow.check(abbey.crowd.abbey.processions == 6 and church.due_seconds(6) == 900.0,
		"Abbey: six processions lead up to the Archangel at 15:00")
	print("ABBEY_HOURS nuns=", nuns, " folk=", abbey.crowd.abbey.summary(), " arrived=", church.arrived)
	await _bring_end_boss(flow, abbey, "archangel")
	var angel: Node3D = church.active.get("archangel") as Node3D
	flow.check(angel != null and church.archangel_announcements > 0,
		"Abbey: the Archangel comes heralded at the end of the road")
	if angel != null:
		angel.call("hush")
		angel.call("_drop_ring")
		church.active.erase("archangel")
		angel.queue_free()
		church.won("archangel")
		flow.check(church.page.won and not church.page.can_walk_on,
			"Abbey: beating the Archangel ends the road")


## The Gravedigger Captain beside a pit, the Lead Rat on the nearest plank: a
## trench across the plank's lane end is his to cut; the one across its far end
## would shut the Lead Rat on the plank, and he may not; what he chooses next
## from there never shuts the Lead Rat in.
static func _check_pits_trenches(flow: Node, pits: Node, list: Array[Dictionary]) -> void:
	var lead: Node3D = pits._rat
	var nav: NavField = pits._colony.nav
	var chosen := {}
	var best := INF
	for pit: Dictionary in list:
		for plank: Dictionary in pit["planks"]:
			var mid: Vector3 = (plank["a"] as Vector3).lerp(plank["b"], 0.5)
			var d := Vector2(mid.x, mid.z).distance_to(Vector2(lead.global_position.x, lead.global_position.z))
			if d < best and nav.bounds.grow(-8.0).has_point(Vector2(mid.x, mid.z)):
				best = d
				chosen = plank
	if chosen.is_empty():
		flow.check(false, "Gravedigger Captain beside a pit: a plank stands in the Colony's field")
		return
	var a: Vector3 = chosen["a"]
	var b: Vector3 = chosen["b"]
	var mid := a.lerp(b, 0.5)
	var d := signf(b.z - a.z)
	lead.global_position = Vector3(mid.x, lead.global_position.y, mid.z)
	lead.velocity = Vector3.ZERO
	await _settle_streets(flow, pits)
	var boss: Node3D = pits.call_hunter("gravedigger_captain")
	flow.check(boss != null and str(boss.get("kind")) == "gravedigger_captain", "Gravedigger Captain beside a pit: he comes to the Pits")
	if boss == null:
		return
	boss.global_position = a - Vector3(0.0, 0.0, d * 3.0)
	boss.set("action", "walk")
	boss.set("remaining", 99.0)
	boss.set("duration", 99.0)
	boss.set("has_arrived", true)
	await flow.get_tree().physics_frame
	var lead_pos: Vector3 = lead.global_position
	var near_edge := Vector3(mid.x, 0.0, a.z + d * 0.6)
	var far_edge := Vector3(mid.x, 0.0, b.z - d * 0.6)
	var first_ok: bool = bool(boss.call("can_place_trench", near_edge, Vector3.RIGHT, 6.0, lead_pos))
	var opened: Dictionary = boss.call("open_trench", near_edge, Vector3.RIGHT, 6.0, false) if first_ok else {}
	await flow.get_tree().physics_frame
	var refused_before: int = int(boss.get("pocket_rejections"))
	var second_ok: bool = bool(boss.call("can_place_trench", far_edge, Vector3.RIGHT, 6.0, lead_pos))
	flow.check(first_ok and not opened.is_empty() and not second_ok and int(boss.get("pocket_rejections")) > refused_before,
		"Gravedigger Captain beside a pit: he cuts across a plank's lane end, never across its far end too (first=%s, opened=%s, second=%s)" % [
			str(first_ok), str(not opened.is_empty()), str(second_ok)])
	var spec: Dictionary = boss.call("choose_safe_trench", lead_pos, (b - a).normalized(), 9.2)
	var sealed := false
	if not spec.is_empty():
		# His open graves and the one he chooses, over the field as it was baked.
		var extra: Array[Dictionary] = boss.call("_collect_blockers")
		var block_half: float = (boss.get_script() as Script).get_script_constant_map()["TRENCH_BLOCK_HALF"]
		extra.append(boss.call("_make_blocker", spec["origin"], spec["axis"], spec["length"], block_half))
		var base: NavField = pits._colony.get("_base_nav")
		sealed = base.would_seal_pocket(Vector2(lead_pos.x, lead_pos.z), extra, 80, 12.0)
	flow.check(not sealed,
		"Gravedigger Captain beside a pit: the trench he chooses next never shuts the Lead Rat in (chosen=%s)" % str(not spec.is_empty()))
	print("PITS_TRENCH plank=(%.1f, %.1f)>(%.1f, %.1f) first=%s second=%s next=%s sealed=%s" % [
		a.x, a.z, b.x, b.z, str(first_ok), str(second_ok), str(not spec.is_empty()), str(sealed)])
	# He has had his say: his trenches shut and he is beaten, so nothing he digs stands in the Square's way.
	boss.call("_close_all_trenches")
	var raid: Node = boss.get("raid") as Node
	if raid != null:
		if bool(raid.get("active")):
			raid.call("finish_ward")
		raid.set("exhausted", 0.0)
		raid.call("cancel_shrug")
	var inf: InfectionComponent = boss.get_node("Infection") as InfectionComponent
	inf.ward_at.clear()
	inf.ward_left = 0.0
	inf.gain_cap = 0.0
	inf.bite(100000.0, 1000.0)
	var t0: int = Run.now_ms()
	while is_instance_valid(boss) and not bool(boss.get("is_beaten")) and Run.now_ms() - t0 < 3000:
		_clear_interrupts(pits)
		await flow.get_tree().physics_frame
	for _f in 3:
		await flow.get_tree().physics_frame


## Waits for the streets about the Lead Rat to stand and the Colony's field to settle.
static func _settle_streets(flow: Node, round_node: Node) -> void:
	var t0: int = Run.now_ms()
	while Run.now_ms() - t0 < 15000 and not (round_node.pending.is_empty() and round_node.active == null
			and not bool(round_node.needs_field) and not (round_node.worker as Thread).is_started()):
		_clear_interrupts(round_node)
		await flow.get_tree().physics_frame
	for _f in 3:
		await flow.get_tree().physics_frame


## The Harbour's streets stand on its own kinds; the Colony's field is shut over
## open water a pace off the quay, open on the quay behind it, and open on the
## gangplanks and the decks of the boats one may board.
static func _check_harbour_streets(flow: Node, harbour: Node) -> void:
	var t0: int = Run.now_ms()
	while Run.now_ms() - t0 < 15000 and not (harbour.pending.is_empty() and harbour.active == null
			and not bool(harbour.needs_field) and not (harbour.worker as Thread).is_started()):
		await flow.get_tree().physics_frame
	for _f in 3:
		await flow.get_tree().physics_frame
	var kinds: Array[String] = []
	var strays: Array[String] = []
	for street: Variant in harbour.chunks.values():
		var kind: String = str(street.get("kind"))
		kinds.append(kind)
		if not Areas.HARBOUR_STREETS.has(kind):
			strays.append(kind)
	flow.check(bool(harbour.get("harbour")) and not kinds.is_empty() and strays.is_empty(),
		"Areas: the Harbour stands on its own streets (%d streets, strays=%s)" % [kinds.size(), str(strays)])

	var nav: NavField = harbour._colony.nav
	var lines: Array[Dictionary] = harbour.quays()
	var space: PhysicsDirectSpaceState3D = harbour.get_viewport().find_world_3d().direct_space_state
	var probe := PhysicsPointQueryParameters3D.new()
	var wet := 0
	var shut := 0
	var walled := 0
	var saved := 0
	var dry := 0
	var open := 0
	for line: Dictionary in lines:
		var a: Vector3 = line["a"]
		var b: Vector3 = line["b"]
		var out: Vector3 = line["out"]
		for t: float in [0.12, 0.31, 0.5, 0.69, 0.88]:
			var on: Vector3 = a.lerp(b, t)
			var water: Vector3 = on + out * 1.6
			if harbour.is_open_water(water):
				wet += 1
				if nav.is_blocked_xy(water.x, water.z):
					shut += 1
				# The Lead Rat and the townsfolk walk by physics: a wall stands there too.
				probe.position = Vector3(water.x, 0.4, water.z)
				if not space.intersect_point(probe, 1).is_empty():
					walled += 1
				var back: Vector2 = nav.resolve_xy(Vector2(water.x, water.z))
				if not harbour.is_open_water(Vector3(back.x, 0.0, back.y)):
					saved += 1
			var land: Vector3 = on - out * 1.6
			if str(line["kind"]) != "end" and not harbour.is_open_water(land):
				dry += 1
				if not nav.is_blocked_xy(land.x, land.z):
					open += 1
	flow.check(lines.size() >= 4 and wet >= 8 and shut == wet,
		"Areas: open water shuts the Colony's field a pace off the quay (%d of %d points shut, %d edges)" % [shut, wet, lines.size()])
	flow.check(wet > 0 and walled == wet,
		"Areas: open water walls off the Lead Rat and the townsfolk (%d of %d points walled)" % [walled, wet])
	flow.check(wet > 0 and saved * 10 >= wet * 9,
		"Areas: a rat pushed onto open water is put back on land or deck (%d of %d)" % [saved, wet])
	flow.check(dry >= 8 and open * 2 >= dry,
		"Areas: the quays behind the water stay open to the swarm (%d of %d points open)" % [open, dry])

	var decks := 0
	var decks_open := 0
	var planks := 0
	var planks_open := 0
	for boat: Dictionary in harbour.boats():
		if boat.has("deck"):
			var deck: Rect2 = boat["deck"]
			decks += 1
			var mid: Vector2 = deck.get_center()
			if not nav.is_blocked_xy(mid.x, mid.y) and not harbour.is_open_water(Vector3(mid.x, 0.0, mid.y)):
				decks_open += 1
		for plank: Dictionary in boat["gangplanks"]:
			var pa: Vector3 = plank["a"]
			var pb: Vector3 = plank["b"]
			planks += 1
			var whole := true
			for t: float in [0.25, 0.5, 0.75]:
				var on: Vector3 = pa.lerp(pb, t)
				whole = whole and not nav.is_blocked_xy(on.x, on.z) and not harbour.is_open_water(on)
			if whole:
				planks_open += 1
	flow.check(decks >= 1 and decks_open == decks,
		"Areas: the swarm may stand on the moored decks (%d of %d open)" % [decks_open, decks])
	flow.check(planks >= 1 and planks_open == planks,
		"Areas: the swarm may cross the gangplanks (%d of %d open end to end)" % [planks_open, planks])
	print("HARBOUR_STREETS streets=%d edges=%d water=%d/%d walled=%d back=%d quay=%d/%d decks=%d/%d planks=%d/%d" % [
		kinds.size(), lines.size(), shut, wet, walled, saved, open, dry, decks_open, decks, planks_open, planks])


## The Bell lands on its Square on land, and seals it: its middle is dry and a
## third or more of its penitents find stone (where the ring runs out over the
## basins the water itself is the seal, and no penitent stands on it).
static func _check_bell_square(flow: Node, harbour: Node, bell: Node3D) -> void:
	var t0: int = Run.now_ms()
	while is_instance_valid(bell) and not bool(bell.get("sealed")) and Run.now_ms() - t0 < 25000:
		_clear_interrupts(harbour)
		await flow.get_tree().physics_frame
	if not is_instance_valid(bell):
		flow.check(false, "Areas: the Bell's seal finds its Square (the Bell is gone)")
		return
	var ring_at: Vector3 = bell.get("ring_at")
	var ring_r: float = float(bell.get("ring_r"))
	var kit: Array = bell.get("ring_kit") as Array
	var nav: NavField = harbour._colony.nav
	var wet := 0
	for link: Variant in kit:
		var at: Vector3 = (link as Array)[0]
		if harbour.is_open_water(at):
			wet += 1
	var square: Vector3 = bell.get("square")
	var edge: Dictionary = harbour.water_edge(ring_at)
	var square_edge: Dictionary = harbour.water_edge(square)
	# The Square lies where two quays meet back to back: some 17 m of stone each way.
	flow.check(not harbour.is_open_water(square) and float(square_edge.get("distance", 0.0)) >= 12.0,
		"Areas: the Bell's Square lies on the land between two basins (at %.1f, %.1f; water %.1f m off)" % [
			square.x, square.z, float(square_edge.get("distance", -1.0))])
	flow.check(bool(bell.get("sealed")) and not harbour.is_open_water(ring_at) and not nav.is_blocked_xy(ring_at.x, ring_at.z),
		"Areas: the Bell's seal closes on dry stone (at %.1f, %.1f; water %.1f m off)" % [
			ring_at.x, ring_at.z, float(edge.get("distance", -1.0))])
	flow.check(kit.size() * 3 >= BellSealed.RING_PENITENTS and wet == 0,
		"Areas: the Bell's penitents chain its ring on stone (%d of %d stand, %d on water, r=%.1f)" % [
			kit.size(), BellSealed.RING_PENITENTS, wet, ring_r])
	print("HARBOUR_BELL square=(%.1f, %.1f) square_water=%.1f ring=(%.1f, %.1f) r=%.1f ring_water=%.1f penitents=%d/%d" % [
		square.x, square.z, float(square_edge.get("distance", -1.0)), ring_at.x, ring_at.z, ring_r,
		float(edge.get("distance", -1.0)), kit.size(), BellSealed.RING_PENITENTS])


static func _check_roster_only(roster: Roster, expected: Array[String]) -> bool:
	var pool: Array[String] = roster.pool()
	if pool.size() != expected.size():
		return false
	for k: String in expected:
		if not pool.has(k):
			return false
	var allowed_scenes: Array = []
	for k: String in expected:
		allowed_scenes.append(Roster.SCENES[k])
	var last := ""
	for _i in 6:
		var picked: PackedScene = roster.next(last)
		if picked == null or not allowed_scenes.has(picked):
			return false
		for k: String in expected:
			if Roster.SCENES[k] == picked:
				last = k
				break
	return true


## Runs the Area's clock into the 15:00 warning window, then to 15:00, and waits
## (clearing the picker, the arrival card and pages, which hold the Church's
## hours) until `kind` has landed or two seconds pass.
static func _bring_end_boss(flow: Node, scene_node: Node, kind: String) -> void:
	var church: Node = scene_node.church
	_clear_interrupts(scene_node)
	if church.page.visible:
		church.page._dismiss()
	# The fast-forward also has to cross the previous arrival in Run time.
	scene_node.director.elapsed = maxf(scene_node.director.elapsed, scene_node.arrivals.last + scene_node.arrivals.GAP)
	_set_town_seconds(scene_node.director, 900.0 - float(church.ARCHANGEL_WARN) + 0.5)
	church.began = 0.0
	church.next = church.HOURS.size() - 1
	church._clear_archangel_announce()
	for _f in 30:
		_clear_interrupts(scene_node)
		await flow.get_tree().process_frame
		if bool(church.archangel_warning):
			break
	_set_town_seconds(scene_node.director, 900.0)
	var t0: int = Run.now_ms()
	while not church.active.has(kind) and Run.now_ms() - t0 < 2000:
		_clear_interrupts(scene_node)
		await flow.get_tree().process_frame


static func _set_town_seconds(d: RoundDirector, target_s: float) -> void:
	d.area_started_at = d.elapsed - target_s
	var target_v: float = target_s / 60.0
	d._t_from = d.elapsed
	d._v_from = target_v
	d.vigilance = target_v
	d.step = floori(target_v)


static func _defeat_reliquary_end(flow: Node, scene_node: Node, boss: Node3D) -> void:
	boss.set("lull_time", 0.5)
	var t0: int = Run.now_ms()
	while is_instance_valid(boss) and not bool(boss.get("sealed")) and Run.now_ms() - t0 < 25000:
		_clear_interrupts(scene_node)
		await flow.get_tree().physics_frame
	t0 = Run.now_ms()
	while is_instance_valid(boss) and not bool(boss.get("over")) and Run.now_ms() - t0 < 30000:
		_clear_interrupts(scene_node)
		if not flow.get_tree().paused:
			var ward_num: int = int(boss.get("ward"))
			var st: int = int(boss.get("state"))
			if ward_num == 1:
				var bearers: Array = boss.call("living", "bearer") as Array
				if not bearers.is_empty():
					for bearer: Variant in bearers:
						var inf: InfectionComponent = bearer.get("infection") as InfectionComponent
						if inf != null:
							inf.apply_direct(100.0)
				elif st == ReliquarySealed.WARD1_EXHAUSTED and not bool(boss.raid.active):
					var heart: Variant = boss.get("heart")
					if heart != null:
						var hinf: InfectionComponent = heart.get("infection") as InfectionComponent
						if hinf != null:
							hinf.apply_direct(10.0)
			elif ward_num == 2:
				var candles: Array = boss.call("living", "ring_candle") as Array
				for candle: Variant in candles:
					var cinf: InfectionComponent = candle.get("infection") as InfectionComponent
					if cinf != null:
						cinf.apply_direct(100.0)
		await flow.get_tree().physics_frame
	if is_instance_valid(boss):
		boss.set("_fell", ReliquarySealed.DYING + 0.1)
	for _f in 6:
		if bool(scene_node.church.page.get("won")):
			break
		await flow.get_tree().physics_frame


static func _defeat_bell_end(flow: Node, scene_node: Node, boss: Node3D) -> void:
	boss.set("lull_time", 0.5)
	var t0: int = Run.now_ms()
	while is_instance_valid(boss) and not bool(boss.get("sealed")) and Run.now_ms() - t0 < 25000:
		_clear_interrupts(scene_node)
		await flow.get_tree().physics_frame
	t0 = Run.now_ms()
	while is_instance_valid(boss) and not bool(boss.get("over")) and Run.now_ms() - t0 < 35000:
		_clear_interrupts(scene_node)
		if not flow.get_tree().paused:
			var ward_num: int = int(boss.get("ward"))
			var st: int = int(boss.get("state"))
			if ward_num == 1:
				var pullers: Array = boss.call("living", "pull") as Array
				if not pullers.is_empty():
					var pinf: InfectionComponent = pullers[0].get("infection") as InfectionComponent
					if pinf != null:
						pinf.apply_direct(100.0)
				else:
					var ringer: Variant = boss.get("ringer")
					if ringer != null and is_instance_valid(ringer) and float(ringer.get("dead")) < 0.0:
						var rinf: InfectionComponent = ringer.get("infection") as InfectionComponent
						if rinf != null:
							rinf.apply_direct(100.0)
					elif st == BellSealed.WARD1_EXHAUSTED and not bool(boss.raid.active):
						var heart: Variant = boss.get("heart")
						if heart != null:
							var hinf: InfectionComponent = heart.get("infection") as InfectionComponent
							if hinf != null:
								hinf.apply_direct(10.0)
			elif ward_num == 2:
				var pen: Variant = boss.get("active_penitent")
				if pen != null and is_instance_valid(pen) and float(pen.get("dead")) < 0.0:
					var peinf: InfectionComponent = pen.get("infection") as InfectionComponent
					if peinf != null:
						peinf.apply_direct(100.0)
		await flow.get_tree().physics_frame
	if is_instance_valid(boss):
		boss.set("_fell", BellSealed.DYING + 0.1)
	for _f in 6:
		if bool(scene_node.church.page.get("won")):
			break
		await flow.get_tree().physics_frame


## An Abbey Guard raised by a Hue and Cry walks in the Abbey.
static func _guard_called(abbey: Node) -> bool:
	for p: Person in abbey.crowd.people:
		if p.role == "abbey_guard" and p.band.hue_and_cry:
			return true
	return false


static func _clear_interrupts(scene_node: Node) -> void:
	if scene_node.picker.visible and not scene_node.picker.closing:
		scene_node.picker.select("")
	if scene_node.announce != null and bool(scene_node.announce.call("playing")):
		scene_node.announce.call("leave")
	if scene_node.church.page.modal and not bool(scene_node.church.page.get("won")):
		scene_node.church.page._dismiss()


static func _wait_for_new_round(flow: Node, round_path: String, old_scene: Node, limit_ms: int) -> Node:
	var t0: int = Run.now_ms()
	while Run.now_ms() - t0 < limit_ms:
		var cur: Node = flow.get_tree().current_scene
		if cur != null and cur != old_scene and cur.scene_file_path == round_path:
			return cur
		await flow.get_tree().physics_frame
	return null
