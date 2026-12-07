extends RefCounted
## Opt-in branch of the real Endless flow. Concentrated Infection should push
## the Archangel through its lulls and the two choices on successive wins.
static func exercise(flow: Node) -> void:
	var game: Node = flow.scene
	var church: Node = game.church
	game._rat.god_mode = true
	game.next_hand = INF
	var previous_wins := int(Run.mode_progress.get("archangels_beaten", 0))
	for lap in 2:
		church.spawn("archangel")
		var angel: Node3D = church.active["archangel"]
		var infection: InfectionComponent = angel.heart.infection
		angel.lull_time = 1.5
		var intact := true
		var second := false
		for i in 9000:
			await flow.get_tree().physics_frame
			if church.page.won or game.director.has_ended():
				break
			if game.picker.visible and not game.picker.closing:
				game.picker.select("")
			if church.page.modal or game.picker.visible or not is_instance_valid(angel) or infection.is_dead():
				continue
			if angel.state == angel.LAST:
				# The Last Light: only its shades can be eaten, and each takes a share of it.
				for shade in angel.shades:
					if is_instance_valid(shade) and shade.dead < 0.0:
						shade.infection.apply_direct(100.0)
						break
			elif not angel.raid.active:
				infection.apply_direct(4.0)
			if angel.raid.active:
				intact = intact and is_equal_approx(infection.value, angel.raid.meter.ward_at[angel.raid.phase - 1])
				second = second or angel.raid.phase == 2
				for singer in angel.raid.targets.duplicate():
					singer.get_node("Infection").bite(1000, 0)
		flow.check(church.page.won and second, "Archangel survived to its second lull")
		flow.check(intact, "Neither Ward admitted Infection")
		if not church.page.won:
			break
		church.page.choices.get_child(1 if lap == 0 else 0).pressed.emit()
		if lap == 0:
			flow.check(church.pilgrimages == 1 and not flow.get_tree().paused and church.next == 0, "Walk on restarted the Church")
			game.director.elapsed += 280.0
			# 280 s at once carries the year over several steps, and a step can open
			# the picker, which holds the Church's hours (schedule.gd _quiet()): answer
			# it as above. A short wait: without the jump the hour is minutes away.
			for i in 120:
				await flow.get_tree().process_frame
				if church.active.has("reliquary"):
					break
				if game.picker.visible and not game.picker.closing:
					game.picker.select("")
			flow.check(church.active.has("reliquary"), "Returning Reliquary came earlier")
	flow.check(game.director.end_reason == "archangel_beaten" and church.wins == 2, "End here recorded the victory")
	await flow.wait_seconds(0.5)
	var results: Control = game.get_node("HUD")._results
	flow.check(results.is_visible_in_tree() and game.director.result.stats.get("run_name") == church.run_name, "Named results page opened")
	Run.load_run()
	flow.check(int(Run.mode_progress.get("archangels_beaten", 0)) == previous_wins + 2 and Run.mode_progress.get("last_won_run") == church.run_name, "Both victories survived a save reload")
	print("ENDLESS_CHURCH checks=", flow.checks, " failed=", flow.failures)
	flow.get_tree().quit(int(flow.failures > 0))

