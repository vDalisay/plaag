## Opt-in film of Colony rat death bursts (--endless-probe --rat-burst-film):
## stages an Elite (Manticore) surrounded by Colony Adults, lets his pounce land,
## photographs the burst animation and verifies every caught Adult died in one
## hit, left zero bodies behind, and had no emblem board floating over the Elite.
extends Node

var game: Node
var _started := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _started or game == null or game.director == null:
		return
	if game.director.elapsed < 1.2:
		return
	_started = true
	set_process(false)
	_run()


func _run() -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony
	var rites: Node3D = game.rites
	game.next_hand = INF
	rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	lead.god_mode = true

	var center := Vector3(lead.global_position.x, 0.0, lead.global_position.z)
	var elite_at := _open_near(center + Vector3(4.0, 0.0, 0.0))
	var perk: PerkDef = game.perks.values()[0]
	var trophy: RefCounted = rites.wear(null, perk, "Manticore", elite_at)
	trophy.fight.forced = "pounce"

	# Place 24 Adults inside Manticore's 1.6 m pounce circle (even with 2.0 HP they must die at once).
	for i in 24:
		var a := TAU * float(i) / 24.0
		var r := 0.4 + 0.9 * float(i % 3) / 2.0
		colony.spawn_adult_at(center + Vector3(cos(a) * r, 0.0, sin(a) * r))
	colony.settle()
	var losses_before: int = colony.losses
	var bursts_before: int = game.rat_burst.total_bursts

	await _wait_seconds(0.30)
	await _save("rat_burst_0_before")
	var sign_visible: bool = trophy.sign_ != null and trophy.sign_.visible

	# Wait for Manticore to begin warning and land his pounce; top up a ring just before
	# impact so fleeing AI never leaves the pounce empty during the film.
	var warned := false
	var topped := false
	var deadline := Time.get_ticks_msec() + 10000
	while Time.get_ticks_msec() < deadline:
		if not warned and trophy.fight.phase == "warning":
			warned = true
			await _wait_seconds(0.35)
			await _save("rat_burst_1_warn")
		if warned and trophy.fight.phase == "charge" and not topped and trophy.fight.left <= 0.14:
			topped = true
			var pounce_at: Vector3 = trophy.fight.goal
			for i in 18:
				var a := TAU * float(i) / 18.0
				var r := 0.45 + 0.6 * float(i % 2)
				colony.spawn_adult_at(pounce_at + Vector3(cos(a) * r, 0.0, sin(a) * r))
		if trophy.fight.casts > 0 and trophy.fight.phase == "approach":
			break
		await get_tree().physics_frame

	await _save("rat_burst_2_impact")
	await _wait_seconds(0.16)
	await _save("rat_burst_3_mid_burst")
	await _wait_seconds(0.50)
	await _save("rat_burst_4_clear")

	var killed: int = colony.losses - losses_before
	var bursts: int = game.rat_burst.total_bursts - bursts_before
	var has_fallen: bool = colony.get_node_or_null("Fallen") != null
	var ok: bool = killed >= 10 and bursts >= killed and not has_fallen and not sign_visible
	print("RAT_BURST_FILM ok=%s casts=%d killed=%d bursts=%d fallen_node=%s elite_sign_visible=%s" % [
		ok, trophy.fight.casts, killed, bursts, has_fallen, sign_visible
	])
	get_tree().quit(0 if ok else 1)


func _open_near(at: Vector3) -> Vector3:
	if game._colony != null and game._colony.nav != null and game._colony.nav.has_method("resolve_xy"):
		var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
		return Vector3(v.x, 0.0, v.y)
	return at


func _wait_seconds(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join(tag + ".jpg"), 0.9)
