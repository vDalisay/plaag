extends RefCounted
## Opt-in branch of the real Endless flow. Concentrated Infection should push
## the Archangel through both choirs and the two choices on successive wins.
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
		var strokes := 0
		var guarded_peak := 0.0
		var exposed := false
		var saw_second := false
		for i in 9000:
			await flow.get_tree().physics_frame
			if church.page.won or game.director.has_ended():
				break
			if game.picker.visible and not game.picker.closing:
				game.picker.select("")
			if church.page.modal or game.picker.visible:
				continue
			if not is_instance_valid(angel) or infection.is_dead():
				continue
			infection.bite(10000.0, 0)
			strokes = maxi(strokes, angel.strokes)
			saw_second = saw_second or angel.phase == 2
			exposed = exposed or angel.state == angel.OPEN
			if not exposed:
				guarded_peak = maxf(guarded_peak, infection.value)
		flow.check(church.page.won and strokes >= 2 and saw_second, "Archangel survived to the second choir")
		flow.check(guarded_peak < 8.0, "Opening ward capped Infection")
		if not church.page.won:
			break
		church.page.choices.get_child(1 if lap == 0 else 0).pressed.emit()
		if lap == 0:
			flow.check(church.pilgrimages == 1 and not flow.get_tree().paused and church.next == 0, "Walk on restarted the Church")
			game.director.elapsed = church.began + 224
			await flow.get_tree().process_frame
			await flow.get_tree().process_frame
			flow.check(church.active.has("reliquary"), "Returning Reliquary came earlier")
	flow.check(game.director.end_reason == "archangel_beaten" and church.wins == 2, "End here recorded the victory")
	await flow.wait_seconds(0.5)
	var results: Control = game.get_node("HUD")._results
	flow.check(results.is_visible_in_tree() and game.director.result.stats.get("run_name") == church.run_name, "Named results page opened")
	Run.load_run()
	flow.check(int(Run.mode_progress.get("archangels_beaten", 0)) == previous_wins + 2 and Run.mode_progress.get("last_won_run") == church.run_name, "Both victories survived a save reload")
	print("ENDLESS_CHURCH checks=", flow.checks, " failed=", flow.failures)
	flow.get_tree().quit(int(flow.failures > 0))

