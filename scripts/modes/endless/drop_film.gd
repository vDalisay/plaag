## Opt-in film of boss drops and pickup cards (--endless-probe --drop-film).
## Runs in a real Endless street (designed for 3440x1440 on the hidden desktop):
##  1. Spawns an Exterminator and saves `drop_01_boss_alive.jpg` (no worn Trophy
##     hide or pole floating beside him).
##  2. Kills the Exterminator and saves `drop_02_boss_drops_lying.jpg` (Trophy
##     and Finds lying where he fell).
##  3. Walks the Lead Rat onto the dropped Trophy and saves
##     `drop_03_pickup_perk_card.jpg` (Perk leaf card on the right edge).
##  4. Picks up a boss Find and saves `drop_04_pickup_find_card.jpg` (Find card
##     on the right edge once the queue advances).
##  5. Picks up an ordinary street Find and saves `drop_05_street_find_card.jpg`
##     (proving every Find shows the card and raises no toast).
## Runs headless too (checks all invariants without saving JPGs).
extends Node

var game: Node
var _started := false
var _ok := true
var _frames := 0
var _notes := PackedStringArray()
var _spare: Node3D
var _hint: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if game == null or game.director == null:
		return
	game._rat.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	game.escort_at = INF
	game.finds.grace = 0.0
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	if is_instance_valid(_spare):
		var inf := _spare.get_node_or_null("Infection") as InfectionComponent
		if inf != null and inf.value > 5.0:
			inf._set_value(5.0)
	if _started or game.director.elapsed < 1.5:
		return
	_started = true
	_run()


func _run() -> void:
	var hud: Node = game.get_node("HUD")
	var card: Control = hud.get("_drop_card") as Control
	var lead: Node3D = game._rat
	var colony: Colony = game._colony
	var settings := UiKit.settings()
	if settings != null:
		settings.set("boss_announcements", false)
	_quiet(hud)

	# Populate a real Colony around the Lead Rat.
	for i in 24:
		var a := float(i) * 2.39996
		var r := 1.6 + 0.09 * float(i)
		colony.spawn_adult_at(_open(lead.global_position + Vector3(cos(a), 0.0, sin(a)) * r))
	await _wait(0.4)

	# 1. Living Exterminator: no worn Trophy hide beside him.
	var boss: Node3D = game.call_hunter("executioner")
	_check(boss != null, "spawn_exterminator")
	if boss == null:
		_finish()
		return
	_spare = boss
	var boss_spot := _open(lead.global_position + Vector3(6.0, 0.0, -1.5))
	boss.global_position = boss_spot
	boss.set("has_arrived", true)
	boss.set("action", "walk")
	boss.set("duration", 10.0)
	boss.set("remaining", 10.0)
	_quiet(hud)
	if game._camera != null and game._camera.has_method("snap"):
		game._camera.call("snap")
	await _wait(0.7)
	_quiet(hud)

	var trophy: RefCounted = null
	for t: RefCounted in game.rites.trophies:
		if t.of_boss and t.boss == boss:
			trophy = t
			break
	_check(trophy != null, "boss_has_trophy")
	if trophy != null:
		var sign_hidden: bool = trophy.sign_ == null or not trophy.sign_.visible
		_check(trophy.state == "worn" and not bool(game.rites.trophy_shown(trophy)) and sign_hidden, "worn_boss_trophy_hidden")
	await _shot("drop_01_boss_alive")

	# 2. Kill the Exterminator: Trophy and two Finds lie where he fell.
	_spare = null
	var fell_at: Vector3 = boss.global_position
	var inf := boss.get_node("Infection") as InfectionComponent
	inf.ward_left = 0.0
	inf.gain_cap = 0.0
	inf.bite(100000.0, 1000.0)
	var boss_down := func() -> bool:
		return trophy != null and trophy.state == "lies" and int(game.beaten) >= 1
	await _until(boss_down, 5.0)
	await _wait(0.35)
	_quiet(hud)
	if trophy != null:
		var t_at: Vector3 = trophy.at
		var drop_dist: float = Vector2(t_at.x - fell_at.x, t_at.z - fell_at.z).length()
		var sign_shown: bool = trophy.sign_ == null or trophy.sign_.visible
		_check(trophy.state == "lies" and bool(game.rites.trophy_shown(trophy)) and sign_shown and drop_dist <= 2.0,
			"boss_trophy_lies_near_fall_%.2f" % drop_dist)
	_check(int(game.finds.count()) >= 2, "boss_dropped_two_finds_%d" % int(game.finds.count()))
	await _shot("drop_02_boss_drops_lying")

	# 3. Lead Rat picks up the boss Trophy -> Perk drop card on the right, no toast.
	if card != null:
		card.call("clear")
	var toasts_before: int = (hud.get("_toasts") as Array).size()
	if trophy != null:
		var pickup_at: Vector3 = trophy.at
		lead.global_position = Vector3(pickup_at.x, lead.global_position.y, pickup_at.z)
	var perk_ready := func() -> bool:
		return card != null and bool(card.call("is_showing")) and String(card.call("current_kind")) == "perk" \
			and int(card.get("_task")) < 0 and float(card.get("_age")) >= 0.75
	await _until(perk_ready, 4.0)
	var toasts_after_perk: int = (hud.get("_toasts") as Array).size()
	var perk_rect: Rect2 = card.call("card_rect", "perk") as Rect2 if card != null else Rect2()
	var card_view: Vector2 = card.size if card != null else Vector2.ZERO
	var perk_on_right: bool = perk_rect.has_area() and perk_rect.end.x <= card_view.x and perk_rect.position.x > card_view.x * 0.5 \
		and perk_rect.position.y >= 0.0 and perk_rect.end.y <= card_view.y
	_check(card != null and bool(card.call("is_showing")) and String(card.call("current_kind")) == "perk" \
		and perk_on_right and toasts_after_perk == toasts_before, "pickup_perk_card_shown")
	await _shot("drop_03_pickup_perk_card")

	# 4. Lead Rat picks up an Exterminator Find -> Find drop card on the right, no toast.
	var toasts_pre_boss_find: int = (hud.get("_toasts") as Array).size()
	if int(game.finds.count()) > 0:
		var boss_find: RefCounted = game.finds.all()[0]
		var bf_pos: Vector3 = boss_find.pos
		lead.global_position = Vector3(bf_pos.x, lead.global_position.y, bf_pos.z)
	var find_ready := func() -> bool:
		return card != null and bool(card.call("is_showing")) and String(card.call("current_kind")) == "find" \
			and int(card.get("_task")) < 0 and float(card.get("_age")) >= 0.75
	await _until(find_ready, 7.0)
	var toasts_post_boss_find: int = (hud.get("_toasts") as Array).size()
	_check(card != null and bool(card.call("is_showing")) and String(card.call("current_kind")) == "find" \
		and toasts_post_boss_find == toasts_pre_boss_find, "pickup_boss_find_card_shown")
	await _shot("drop_04_pickup_find_card")

	# 5. Ordinary street Find pickup -> Find drop card on the right, no toast.
	if card != null:
		card.call("clear")
	var street_at := _open(lead.global_position + Vector3(3.2, 0.0, 0.0))
	var street_find: RefCounted = game.finds.drop("black_candle", street_at, "street", true)
	var toasts_pre_street: int = (hud.get("_toasts") as Array).size()
	if street_find != null:
		var sf_pos: Vector3 = street_find.pos
		lead.global_position = Vector3(sf_pos.x, lead.global_position.y, sf_pos.z)
	await _until(find_ready, 4.0)
	var toasts_post_street: int = (hud.get("_toasts") as Array).size()
	_check(card != null and bool(card.call("is_showing")) and String(card.call("current_kind")) == "find" \
		and toasts_post_street == toasts_pre_street, "pickup_street_find_card_shown")
	await _shot("drop_05_street_find_card")

	_finish()


func _finish() -> void:
	var vp := get_viewport().get_texture().get_size() if DisplayServer.get_name() != "headless" else Vector2.ZERO
	print("DROP_FILM ok=%s vp=%dx%d frames=%d %s" % [_ok, int(vp.x), int(vp.y), _frames, " ".join(_notes)])
	get_tree().quit(0 if _ok else 1)


func _quiet(hud: Node) -> void:
	if game.get("announce") != null:
		game.announce._due.clear()
		if game.announce.playing():
			game.announce._finish()
	if game.get("plates") != null:
		game.plates._boss_t = -1.0
	var title_card: Control = hud.get("_card") as Control
	if title_card != null:
		title_card.visible = false
	var banner: Control = hud.get("_banner") as Control
	if banner != null:
		banner.visible = false
	var hint_panel: Control = hud.get("_hint_panel") as Control
	if hint_panel != null:
		hint_panel.visible = false
	hud.set("_hint_done", true)
	get_tree().paused = false


func _open(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _check(pass_: bool, note: String) -> void:
	_notes.append(("" if pass_ else "FAIL:") + note)
	_ok = _ok and pass_


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _until(test: Callable, most: float) -> void:
	var waited := 0.0
	while not bool(test.call()) and waited < most:
		await _wait(0.05)
		waited += 0.05


func _shot(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	for _i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(root.path_join(tag + ".jpg"), 0.92)
	_frames += 1
