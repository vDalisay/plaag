extends RefCounted

func run(flow: Node) -> void:
	var g: Node = flow.scene
	g._rat.god_mode = true
	g.next_hand = INF
	g.rites.movement.offered = true
	g.rites.paused = false
	g.rites._next = INF
	g.effects.arms.manifest("maw")
	var seen := {}
	var active := {}
	var last := -INF
	var report := 60.0
	while g.director.elapsed < 900.05:
		await flow.get_tree().physics_frame
		var now: float = g.director.elapsed
		if g.picker.visible and not g.picker.closing:
			g.picker.select("")
		if now >= report:
			print("CLOCK ", report, " earned=", g.vigil.earned)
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
				flow.check(arrival-last >= 60 and active.is_empty(), label)
				seen[id] = now
				last = arrival
				if real:
					active[id] = weakref(a)
			if now - float(seen[id]) >= 36:
				if hunter:
					if not a.is_beaten:
						a._on_died()
				elif real:
					a.fall()
				else:
					a.person.infection._set_value(100.0)
	# A stalled line must not pass for a quiet one: seed 43 brought 14 in these fifteen minutes.
	flow.check(seen.size() >= 8, "Arrivals keep coming (%d in fifteen minutes)" % seen.size())
	print("CLOCK done ", g.vigil.summary(), " checks=", flow.checks, " failures=", flow.failures, " pending=", g.arrivals.waiting)
