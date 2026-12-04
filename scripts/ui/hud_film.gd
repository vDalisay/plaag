extends "res://scripts/vfx/vfx_film.gd"
## Dev: the Endless HUD in a real run, filmed for the hud2 work notes.
##   --vfx-film=<s> --vfx-script=res://scripts/ui/hud_film.gd --vfx-scenes=hud[,calm,hud]
## Shots: whole screens at the window's size, into PLAAG_TEST_ROOT/vfx.

var game: Node
var marks: Node


func _hud() -> void:
	game = get_tree().current_scene
	marks = lead.get_tree().root.find_children("Marks", "HudMarks", true, false)[0]
	# No hand opens while filming; the levels owed hang under the number.
	game.set("next_hand", INF)
	await _wait(4.0)
	_points(6.0, 6.0)
	_blight(0.42)
	await _wait(2.5)
	await _shot("full", 1.0, 9999)
	# A real wound, from the right.
	await _strike(Vector3(6, 0, 1), 4.0)
	await _wait(2.0)
	await _shot("hurt", 1.0, 9999)
	# The last point.
	await _strike(Vector3(-5, 0, -3), 1.0)
	await _wait(1.6)
	await _shot("last", 1.0, 9999)
	_points(6.0, 6.0)
	# A level taken: the tail goes red, is shed and grows again.
	_blight(0.97)
	await _wait(1.2)
	game.set("blight", game.call("threshold") * 1.001)
	for i in 8:
		await _wait(0.075)
		await _shot("level_%d" % i, 1.0, 9999)
	await _wait(1.5)
	_blight(0.66)
	await _wait(1.5)
	await _shot("banked", 1.0, 9999)
	# An Exterminator, its head and bar under the tail.
	_hold_still(true)
	var spawner: Variant = game.get("_spawner")
	spawner.call("spawn_exterminator")
	await _wait(9.0)
	var boss: Node3D = get_tree().get_first_node_in_group("exterminator") as Node3D
	if boss:
		_go_to(boss.global_position + Vector3(4.0, 0.0, 3.0))
		await _wait(0.4)
		_hold_still(false)
		await _wait(5.0)
		await _shot("boss", 1.0, 9999)
		var inf: Node = boss.get_node_or_null("Infection")
		if inf:
			inf.set("value", 55.0)
			inf.set("struck_until", Time.get_ticks_msec() + 300)
		await _wait(0.05)
		await _shot("boss_struck", 1.0, 9999)
		await _strike(Vector3(3, 0, -4), 2.0)
		await _wait(0.6)
		await _shot("boss_hurt", 1.0, 9999)
	_hold_still(true)
	# A site near: its line under what stands at the top.
	var rites: Variant = game.get("rites")
	if rites != null:
		var best: Variant = null
		for s: Variant in rites.get("sites"):
			if s.get("state") != "gone" and (best == null or s.get("at").distance_to(lead.global_position) < best.get("at").distance_to(lead.global_position)):
				best = s
		if best != null:
			_go_to(best.get("at") + Vector3(9.0, 0.0, 6.0))
			await _wait(1.5)
			await _shot("quest", 1.0, 9999)
	_hold_still(false)


## A wound that leaves `left` points, from `way` (metres from the Lead Rat).
func _strike(way: Vector3, left: float) -> void:
	lead.set("god_mode", false)
	lead.set("_invulnerable_left", 0.0)
	lead.call("hit", 1.0, lead.global_position + way)
	lead.set("god_mode", true)
	lead.set("health", left)
	for i in 5:
		await _wait(0.06)
		await _shot("wound%d_%d" % [roundi(left), i], 1.0, 9999)


func _blight(share: float) -> void:
	game.set("blight", game.call("threshold") * share)
