extends RefCounted

func run(flow: Node) -> void:
	var g: Node = flow.scene
	var large := "--clock-large" in OS.get_cmdline_user_args()
	var opening := large or "--clock-small" in OS.get_cmdline_user_args()
	g._rat.god_mode = false
	g._rat.max_health = 100000.0
	g._rat.health = g._rat.max_health
	var harmless := [0]
	g._rat.hurt.connect(func(_hp):
		if g.director.area_elapsed() < 200 and g._rat.last_hit.get("id") in ["ratters", "mob", "resident"]:
			harmless[0] += 1)
	var target := 100 if large else 6
	if opening:
		for i in target:
			g._colony.spawn_adult_at(g._rat.position)
	print("CLOCK start large=", large, " followers=", g._colony.sim.rat_count())
	g.next_hand = INF
	g.rites.movement.offered = true
	g.rites.paused = false
	g.rites._next = INF
	if not opening:
		g.effects.arms.manifest("maw")
	var log := []
	var expected := [80, 140, 200, 260, 320, 380, 440]
	if not opening:
		expected.append_array([578, 638, 698, 758, 818, 900])
	var seen := {}
	var active := {}
	var last := -INF
	var report := 60.0
	while g.director.elapsed < (480.0 if opening else 901.0):
		await flow.get_tree().physics_frame
		var now: float = g.director.elapsed
		if g.picker.visible and not g.picker.closing:
			g.picker.select("")
		if now >= report:
			if opening:
				for i in target - g._colony.sim.adult_count():
					g._colony.spawn_adult_at(g._rat.position)
			print("CLOCK ", report, " followers=", g._colony.sim.rat_count())
			report += 60
		var actors := []
		actors.append_array(flow.get_tree().get_nodes_in_group("exterminator"))
		actors.append_array(g.church.active.values())
		for t in g.rites.trophies:
			if not t.of_boss and t.state == "worn":
				actors.append(t)
		for id in active.keys():
			if active[id].get_ref() not in actors or active[id].get_ref().get("is_beaten") == true:
				active.erase(id)
		for a in actors:
			var id: int = a.get_instance_id()
			var hunter: bool = a is Node and a.is_in_group("exterminator")
			var real: bool = a is Node and not a.has_meta("journeyman")
			if not seen.has(id):
				var label: String = a.kind if not real or hunter else g.church.active.find_key(a)
				if hunter:
					label = ("hunter " if real else "journeyman ") + label
				elif not real:
					label = ("anointed " if a.anointed else "elite ") + label
				var arrival: float = g.arrivals.last
				print("TIMELINE %.3f %s gap=%.3f fight=%s" % [arrival,label,arrival-last,not active.is_empty()])
				flow.check(arrival-last >= 59.99999 and active.is_empty(), label)
				log.append(roundi(arrival))
				seen[id] = now
				last = arrival
				if real:
					active[id] = weakref(a)
			# Keep the second hunter through an Elite and a Church hour.
			if not opening and hunter and float(seen[id]) > 439 and float(seen[id]) < 441 and now < 578.0:
				# The manifested Colony can kill him early. Hold his meter until the staged defeat.
				a.infection.ward_left = INF
				continue
			if now - float(seen[id]) >= 36:
				if hunter:
					if not a.is_beaten:
						a._on_died()
				elif real:
					a.fall()
				else:
					a.person.infection._set_value(100.0)
	print("CLOCK log=", log, " harmless_hits=", harmless[0], " followers=", g._colony.sim.rat_count())
	flow.check(harmless[0] == 0 and log == expected, "Placed appointments %s expected %s" % [log, expected])
	print("CLOCK done ", g.vigil.summary(), " checks=", flow.checks, " failures=", flow.failures, " pending=", g.arrivals.waiting)
