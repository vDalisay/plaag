extends RefCounted

static func advance(scene: Node, result: Dictionary, zone: int) -> void:
	await scene.get_tree().process_frame
	Run.finish_round(result)
	var bought: Array[String] = []
	var priority := ["", "Teeth", "Brood", "Candle", "Plague", "Cunning", "Nests"]
	while true:
		var best: UpgradeNodeDef
		var lowest := INF
		for n in Run.all_nodes():
			if Run.can_buy(n) and n.call("task_met"):
				var price := Run.cost_of(n)
				var score: float = price.x + price.y + priority.find(n.get("branch")) * 0.01
				if score < lowest:
					best = n
					lowest = score
		if not best:
			break
		Run.buy(best)
		bought.append(best.title)
	print("PROSPECT_ROW ", JSON.stringify([Run.rounds_played, zone, snappedf(result.stats.elapsed, 0.1), result.pestilence, result.bones, bought, result.stats.peak_colony, result.stats.exterminator_beaten]))
	var tree := scene.get_tree()
	if Run.rounds_played >= 40 or int(Run.mode_progress.get("cleared", 0)) >= 6:
		tree.quit()
		return
	Run.mode_progress.selected = mini(6, int(Run.mode_progress.get("cleared", 0)) + 1)
	tree.paused = false
	tree.reload_current_scene()
