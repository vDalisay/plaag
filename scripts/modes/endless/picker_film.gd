## Opt-in film of choosing a Perk at each rarity (--endless-probe --picker-film):
## a Blight hand is dealt, one leaf is chosen and its burst is filmed, from a
## common up to a legendary and its awakening; then a rare one again with a
## press as soon as it is chosen (the rest plays at 2x). Pictures go to
## PLAAG_TEST_ROOT, and PICKER_FILM lines to the log.
extends Node

var game: Node
var _started := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _started or game == null or game.director == null:
		return
	if game.director.elapsed < 1.5:
		return
	_started = true
	set_process(false)
	_run()


func _run() -> void:
	game.next_hand = INF
	var picks := [_of_ring(1, ""), _of_ring(2, ""), _of_ring(3, ""), "manifest_rider"]
	for tier in 4:
		await _choose(picks[tier], "t%d" % tier, false)
	await _choose(_of_ring(3, picks[2]), "haste", true)
	print("PICKER_FILM done")
	get_tree().quit()


## One hand of three with `id` in the middle, chosen once it has landed.
func _choose(id: String, tag: String, press: bool) -> void:
	var perk: PerkDef = game.perks[id]
	var hand := [game.perks[_of_ring(1, id)], perk, game.perks[_of_ring(0, id)]]
	game.picker.present(hand, game.stacks, "Blight", 0, 0, game.recipes, game.perks)
	await _wait(1.0)
	await _save(tag + "_dealt")
	var from := Time.get_ticks_msec()
	game.picker.select(id)
	if press:
		var key := InputEventKey.new()
		key.keycode = KEY_SPACE
		key.pressed = true
		Input.parse_input_event(key)
	var step := 0.25 if perk.ring == 4 else 0.08
	var frames := 26 if perk.ring == 4 else 24
	for f in frames:
		await _wait(step)
		await _save("%s_%02d" % [tag, f])
		if not game.picker.visible and not game.awakening.playing() and not get_tree().paused and f > 4:
			break
	while game.picker.visible or game.awakening.playing() or get_tree().paused:
		await _wait(0.05)
	print("PICKER_FILM %s ring=%d id=%s back_in=%.2f s" % [tag, perk.ring, id, (Time.get_ticks_msec() - from) / 1000.0])
	await _wait(0.8)


func _of_ring(ring: int, not_id: String) -> String:
	for id: String in game.perks:
		var p: PerkDef = game.perks[id]
		if p.ring == ring and id != not_id and not p.parked and not p.cursed and int(game.stacks.get(id, 0)) == 0 and p.prerequisite == "":
			return id
	for id: String in game.perks:
		var p: PerkDef = game.perks[id]
		if p.ring == ring and id != not_id and not p.parked:
			return id
	return not_id


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join("picker_" + tag + ".jpg"), 0.88)
