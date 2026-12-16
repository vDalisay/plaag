## Opt-in film of beating the town's end boss, choosing Walk on, loading, and
## arriving in the Harbour (--endless-probe --walk-on-film). Lives on /root so
## it outlasts the scene transition through LoadingScreen.
extends Node

const LOADING := "res://scenes/ui/loading.tscn"
const ReliquarySealed := preload("res://scripts/modes/endless/church/reliquary_sealed.gd")

var game: Node
var _ok := true
var _carried_rats := -1


func setup(g: Node, _args: PackedStringArray) -> void:
	game = g
	process_mode = Node.PROCESS_MODE_ALWAYS


# The new street plays under the loading screen. Check the transfer before
# feeding or losses can change the Colony while the film records the uncover.
func _on_scene_changed() -> void:
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path == Run.config.round_scene:
		_carried_rats = scene._colony.sim.rat_count()


func _ready() -> void:
	await _wait(0.6)
	if not is_instance_valid(game):
		_say("town scene valid", false)
		get_tree().quit(1)
		return
	var round_path: String = str(Run.config.round_scene)
	var town: Node = game
	_say("starts in town", str(town.get("area_id")) == "town")
	town._rat.god_mode = true
	town.next_hand = INF
	town.rites.paused = true
	# Stage a visible Colony, Perks, Bones and Death Toll to verify Walk-on carry-over.
	for pid: String in ["magnet", "gnaw"]:
		if town.perks.has(pid):
			town.grant_perk(pid)
	var sim: ColonySim = town._colony.sim
	var origin: Vector3 = town._rat.global_position
	for k in 40:
		var a: float = TAU * float(k) / 40.0
		var r: float = 1.2 + 0.04 * float(k)
		var flat: Vector2 = town._colony.nav.resolve_xy(Vector2(origin.x + cos(a) * r, origin.z + sin(a) * r))
		sim.add_rat(false, Vector3(flat.x, 0.0, flat.y), 0)
	town._colony.sim.relayout()
	town._colony._emit_counts_changed()
	town.director.bones += 25
	town.director.dead_count += 40
	await _wait(0.4)

	# Bring the town's sealed Reliquary in and finish it quickly.
	var church: Node = town.church
	church.spawn("reliquary_end")
	var boss: Node3D = church.active.get("reliquary_end") as Node3D
	_say("town end boss spawned (reliquary_end)", boss != null)
	if boss == null:
		print("WALK_ON_FILM ok=", _ok)
		get_tree().quit(1)
		return
	boss.set("lull_time", 1.2)
	var t0: int = Time.get_ticks_msec()
	while is_instance_valid(boss) and not bool(boss.get("sealed")) and Time.get_ticks_msec() - t0 < 25000:
		_clear_interrupts(town)
		await get_tree().physics_frame
	_say("reliquary_end sealed", is_instance_valid(boss) and bool(boss.get("sealed")))
	await _expose("00_town_boss")

	# Defeat Ward I -> lull -> Ward II cleanly and quickly.
	t0 = Time.get_ticks_msec()
	while is_instance_valid(boss) and not bool(boss.get("over")) and Time.get_ticks_msec() - t0 < 35000:
		_clear_interrupts(town)
		if not get_tree().paused:
			var ward_num: int = int(boss.get("ward"))
			var st: int = int(boss.get("state"))
			if ward_num == 1:
				var bearers: Array = boss.call("living", "bearer") as Array
				if not bearers.is_empty():
					for bearer: Variant in bearers:
						var inf: InfectionComponent = bearer.get("infection") as InfectionComponent
						if inf != null:
							inf.apply_direct(100.0)
				elif st == ReliquarySealed.WARD1_EXHAUSTED and not bool(boss.raid.active):
					var heart: Variant = boss.get("heart")
					if heart != null:
						var hinf: InfectionComponent = heart.get("infection") as InfectionComponent
						if hinf != null:
							hinf.apply_direct(10.0)
			elif ward_num == 2:
				var candles: Array = boss.call("living", "ring_candle") as Array
				for candle: Variant in candles:
					var cinf: InfectionComponent = candle.get("infection") as InfectionComponent
					if cinf != null:
						cinf.apply_direct(100.0)
		await get_tree().physics_frame
	_say("reliquary_end beaten", is_instance_valid(boss) and bool(boss.get("over")))

	# Let the dying animation finish and open the End here / Walk on page.
	t0 = Time.get_ticks_msec()
	while not bool(church.page.get("won")) and Time.get_ticks_msec() - t0 < 15000:
		if town.picker.visible and not town.picker.closing:
			town.picker.select("")
		await get_tree().physics_frame
	_say("walk-on page opened", bool(church.page.get("won")))
	if not bool(church.page.get("won")):
		print("WALK_ON_FILM ok=", _ok)
		get_tree().quit(1)
		return
	await _wait(1.1)
	await _expose("01_walk_on_page")

	# Record pre-Walk-on state before clicking Walk on.
	var pre_rats: int = town._colony.sim.rat_count()
	var pre_bones: int = int(town.director.bones)
	var pre_toll: int = int(town.director.dead_count)
	var pre_elapsed: float = float(town.director.elapsed)
	var walk_btn: Button = church.page.choices.get_child(1) as Button
	_say("Walk on choice visible", walk_btn.visible)
	get_tree().scene_changed.connect(_on_scene_changed)
	walk_btn.pressed.emit()

	# Capture swarm cover into LoadingScreen.
	var tr: Node = get_node_or_null("/root/Transition")
	var pressed: int = Time.get_ticks_msec()
	var k := 0
	var last := ""
	while not _scene_is(LOADING) and not (_scene_is(round_path) and get_tree().current_scene != town) and Time.get_ticks_msec() - pressed < 5000:
		var now_key: String = "%s %d" % [str(tr.get("_phase")), int(tr.get("_drawing"))] if tr != null else ""
		if now_key != last and k < 3 and tr != null:
			last = now_key
			await _expose("02_cover_%d" % k)
			k += 1
		else:
			await get_tree().process_frame

	# Capture LoadingScreen frames across its states.
	if _scene_is(LOADING):
		var loading: Node = get_tree().current_scene
		var gone: WeakRef = weakref(loading)
		var entered: int = Time.get_ticks_msec()
		var n := 0
		var seen_state := ""
		var next_at := 0
		while gone.get_ref() != null and Time.get_ticks_msec() - entered < 30000:
			var l: Node = gone.get_ref() as Node
			var st: String = str(l.get("state"))
			var at: int = Time.get_ticks_msec() - entered
			if (at >= next_at or st != seen_state) and n < 14:
				seen_state = st
				next_at = at + 180
				await _expose("03_load_%02d_%s_%03d" % [n, st, int(100.0 * float(l.get("shown")))])
				n += 1
			else:
				await RenderingServer.frame_post_draw
	else:
		await _until_new_round(round_path, town, 20000)

	var harbour: Node = get_tree().current_scene
	_say("reached Harbour round scene", harbour != null and harbour != town and harbour.scene_file_path == round_path)
	if harbour == null or harbour == town:
		print("WALK_ON_FILM ok=", _ok)
		get_tree().quit(1)
		return
	harbour._rat.god_mode = true
	harbour.next_hand = INF

	# Capture swarm running off the Harbour street.
	var j := 0
	last = ""
	var u0: int = Time.get_ticks_msec()
	while tr != null and bool(tr.call("is_running")) and Time.get_ticks_msec() - u0 < 4000:
		var now_key: String = "%s %d" % [str(tr.get("_phase")), int(tr.get("_drawing"))]
		if now_key != last and j < 3:
			last = now_key
			await _expose("04_uncover_%d" % j)
			j += 1
		else:
			await get_tree().process_frame

	# Verify carried run state & fresh Harbour clock.
	var post_rats: int = harbour._colony.sim.rat_count()
	var post_magnet: int = int(harbour.stacks.get("magnet", 0))
	var post_gnaw: int = int(harbour.stacks.get("gnaw", 0))
	var post_bones: int = int(harbour.director.bones)
	var post_toll: int = int(harbour.director.dead_count)
	var post_elapsed: float = float(harbour.director.elapsed)
	var post_vigil: float = float(harbour.director.vigilance)
	var post_church_next: int = int(harbour.church.next)
	_say("Area is Harbour (step 1)", str(harbour.get("area_id")) == "harbour" and int(harbour.get("area_step")) == 1)
	_say("Perks carried (magnet=%d, gnaw=%d)" % [post_magnet, post_gnaw], post_magnet >= 1 and post_gnaw >= 1)
	_say("Colony carried (%d -> %d), %d after uncover" % [pre_rats, _carried_rats, post_rats], _carried_rats == pre_rats)
	_say("Bones/Toll/Elapsed carried (bones %d->%d, toll %d->%d, t %.1f->%.1f)" % [pre_bones, post_bones, pre_toll, post_toll, pre_elapsed, post_elapsed],
		post_bones >= pre_bones and post_toll >= pre_toll and post_elapsed >= pre_elapsed)
	_say("Harbour clock reset (vigil=%.2f, church.next=%d)" % [post_vigil, post_church_next],
		post_vigil < 0.5 and post_church_next == 0)

	# Record the first seconds of the Harbour with the carried Colony moving behind the Lead Rat.
	await _wait(0.2)
	await _expose("05_harbour_0")
	Input.action_press("move_right")
	await _wait(1.0)
	await _expose("05_harbour_1")
	await _wait(1.2)
	await _expose("05_harbour_2")
	Input.action_release("move_right")
	await _wait(1.4)
	await _expose("05_harbour_3")

	print("WALK_ON_FILM ok=", _ok, " area=", str(harbour.get("area_id")), " rats=", post_rats, " bones=", post_bones, " toll=", post_toll, " elapsed=", snappedf(post_elapsed, 0.1))
	get_tree().quit(0 if _ok else 1)


func _clear_interrupts(scene_node: Node) -> void:
	if scene_node.picker.visible and not scene_node.picker.closing:
		scene_node.picker.select("")
	if scene_node.announce != null and bool(scene_node.announce.call("playing")):
		scene_node.announce.call("leave")
	if scene_node.church.page.modal and not bool(scene_node.church.page.get("won")):
		scene_node.church.page._dismiss()


func _say(what_: String, good: bool) -> void:
	_ok = _ok and good
	print("WALK_ON ", "ok   " if good else "FAIL ", what_)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _expose(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var picture: Image = get_viewport().get_texture().get_image()
	var dir_path: String = OS.get_environment("PLAAG_TEST_ROOT")
	if dir_path == "":
		dir_path = ProjectSettings.globalize_path("user://")
	picture.save_jpg(dir_path.path_join("walk_on_%s_%dx%d.jpg" % [id, picture.get_width(), picture.get_height()]), 0.9)


func _scene_is(path: String) -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path


func _until_new_round(path: String, old_scene: Node, limit_ms: int) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < limit_ms:
		var cur: Node = get_tree().current_scene
		if cur != null and cur != old_scene and cur.scene_file_path == path:
			return true
		await get_tree().process_frame
	return false
