## Opt-in film of Blight motes (--endless-probe --blight-film): drops motes of
## three sizes in the street, shows Colony rats picking them up on touch, then
## moves the Lead Rat into pull range (~3x rat pickup radius) so motes fly to
## it and advance the Blight meter. Pictures go to PLAAG_TEST_ROOT.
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
	var motes: Node = game.motes
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	lead.god_mode = true

	var center := Vector3(lead.global_position.x, 0.0, lead.global_position.z)
	var colony_spot := _ring_spot(center, 5.8, -PI * 0.5, [])
	var lead_spot := _ring_spot(center, 5.8, 0.0, [colony_spot])
	var extra_spot := _ring_spot(center, 5.8, PI * 0.85, [colony_spot, lead_spot])

	# Drop motes of small, medium and large values outside the Lead Rat's pull ring.
	motes.drop(colony_spot, 1.0)
	motes.drop(colony_spot + Vector3(0.7, 0.0, 0.0), 3.0)
	motes.drop(lead_spot, 6.0)
	motes.drop(lead_spot + Vector3(0.6, 0.0, 0.4), 10.0)
	motes.drop(extra_spot, 2.6)
	await _wait_seconds(0.24)
	await _save("blight_0_dropped")
	var dropped_live: int = motes.active_count()
	var before_blight: float = game.blight

	# Spawn Colony Adults on the northern cluster so they pick up motes on touch.
	for i in 4:
		var a := TAU * float(i) / 4.0
		colony.spawn_adult_at(colony_spot + Vector3(cos(a) * 0.5, 0.0, sin(a) * 0.5))
	await _wait_seconds(0.26)
	await _save("blight_1_colony_pickup")
	var by_colony: int = motes.collected_by_colony

	# Move the Lead Rat just inside the 3.5 m pull ring of the eastern cluster.
	var dir := (center - lead_spot)
	dir.y = 0.0
	var approach := lead_spot + (dir.normalized() if dir.length_squared() > 0.01 else Vector3.LEFT) * 2.8
	lead.global_position = Vector3(approach.x, lead.global_position.y, approach.z)
	await _wait_seconds(0.08)
	await _save("blight_2_lead_pull")
	await _wait_seconds(0.55)
	await _save("blight_3_collected")

	var by_lead: int = motes.collected_by_lead
	var ok: bool = (
		dropped_live >= 4
		and before_blight == 0.0
		and by_colony > 0
		and by_lead > 0
		and (game.level >= 1 or game.blight > 0.0)
	)
	print("BLIGHT_FILM ok=%s dropped_live=%d by_colony=%d by_lead=%d blight=%.2f level=%d" % [
		ok, dropped_live, by_colony, by_lead, game.blight, game.level
	])
	get_tree().quit(0 if ok else 1)


func _ring_spot(center: Vector3, radius: float, start_angle: float, avoid: Array) -> Vector3:
	for k in 16:
		var a := start_angle + TAU * float(k) / 16.0
		var p := _open_near(center + Vector3(cos(a) * radius, 0.0, sin(a) * radius))
		if p.distance_to(center) < 4.5:
			continue
		var clear := true
		for other: Vector3 in avoid:
			if p.distance_to(other) < 4.5:
				clear = false
				break
		if clear:
			return p
	return center + Vector3(cos(start_angle) * radius, 0.0, sin(start_angle) * radius)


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
