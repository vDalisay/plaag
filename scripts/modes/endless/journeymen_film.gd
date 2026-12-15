## Opt-in film of the Journeymen (--endless-probe --journeymen-film). For every
## Exterminator kind the roster can send: every drawing his Journeyman can show,
## stood on cleared paper with the master beside him for scale (one gallery
## frame), the pair of them close at 13 m, then the Journeyman sent into the live
## street beside the Lead Rat and filmed at 13 m coming in, warning, striking and
## beaten, with the frame cost taken while he stands on screen and while he does
## not. Pictures go to PLAAG_TEST_ROOT as jm_<kind>_<tag>.jpg. A headless run
## cuts every drawing and checks only that each one came, fought and fell.
extends Node

const Roster := preload("res://scripts/modes/endless/bosses/roster.gd")
const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
const Hunt := preload("res://scripts/modes/endless/bosses/probe.gd")
const JOURNEYMAN_SCALE := 0.8
## What each kind's hunter does in a street, and for how long (its behaviour
## script); "walk" is sampled at a stride and standing.
const ACTIONS := {
	"catcher": {"walk": 1.0, "entrance": 2.0, "whistle": 1.0, "bait": 1.0, "taunt": 2.4, "rage": 1.05, "rage_rest": 0.9, "death": 1.3},
	"doctor": {"walk": 1.0, "entrance": 2.0, "flask": 1.35, "vapour": 2.0, "bleed": 2.55, "bow": 2.2, "flask_rest": 1.75,
		"vapour_rest": 1.8, "bleed_rest": 2.0, "dose_rest": 1.65, "death": 1.3},
	"executioner": {"walk": 1.0, "entrance": 2.0, "arc": 1.1, "dash": 2.33, "stuck": 0.95, "block": 1.55, "land": 3.3, "death": 1.3},
	"piper": {"walk": 1.0, "entrance": 2.0, "note": 1.65, "curtsy": 2.5, "death": 1.3},
}
## His warning and the phase of it to film, then his blow and its phase.
const WARN := {"catcher": ["rage", 0.55], "doctor": ["flask", 0.30], "executioner": ["arc", 0.55], "piper": ["note", 0.20]}
const STRIKE := {"catcher": ["rage_rest", 0.02], "doctor": ["flask", 0.46], "executioner": ["stuck", 0.08], "piper": ["note", 0.62]}

var game: Node
var _started := false
var _view := 13.0
var _mark := Node3D.new()
var _follow: Node3D
var _spare := false
var _home := Vector3.ZERO
var _notes := PackedStringArray()
var _ok := true
var _props: Array[Node3D] = []
var _layers: Array[CanvasLayer] = []
var _hint: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	add_child(_mark)


func _process(_delta: float) -> void:
	if game == null or game.director == null:
		return
	# Nothing may end the street or stop it with a page while the film runs.
	game._rat.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	if _spare and is_instance_valid(_follow):
		(_follow.get_node("Infection") as InfectionComponent)._set_value(0.0)
	if not get_tree().paused:
		var cam: Camera3D = game._camera
		if is_instance_valid(_follow):
			var mid: Vector3 = (_follow.global_position + game._rat.global_position) * 0.5
			_mark.global_position = Vector3(mid.x, 0.0, mid.z)
		cam.set("swarm_view", false)
		cam.set("max_swarm_zoom", 0.0)
		cam.set("distance", _view / (2.0 * tan(deg_to_rad(float(cam.get("fov_deg"))) * 0.5)))
		cam.set("_cur_distance", cam.get("distance"))
	# Past the street's title plate.
	if _started or game.director.elapsed < 6.0:
		return
	_started = true
	_run()


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	_home = game._rat.global_position
	var kinds: Array = Roster.SCENES.keys()
	for kind: String in kinds:
		_cut_all(kind)
	if DisplayServer.get_name() != "headless":
		await _galleries(kinds)
	await _street(kinds)
	print("JOURNEYMEN_FILM ok=%s %s" % [_ok, " ".join(_notes)])
	get_tree().quit(0 if _ok else 1)


## The Foundry key his drawings are under: his own once they are cut, his
## master's (drawn at 0.8) before.
static func drawn_as(kind: String) -> String:
	return kind + "_journeyman" if Foundry.KINDS.has(kind + "_journeyman") else kind


## Every drawing his actions can ask for, in the order they first come.
func _drawings(kind: String) -> Array[String]:
	var drawn := drawn_as(kind)
	var out: Array[String] = []
	var acts: Dictionary = ACTIONS.get(kind, {"walk": 1.0})
	for action: String in acts:
		for stride: float in ([1.0, 0.0] if action == "walk" else [1.0]):
			for i in 25:
				var t := i / 24.0
				for beat in 24:
					var now: Array = Foundry.KINDS[drawn].drawing(action, t, t * float(acts[action]), (beat + 0.5) / 12.0, stride)
					var key: String = now[0]
					if not out.has(key):
						out.append(key)
	if Foundry.KINDS[drawn].POSES.has("flinch") and not out.has("flinch"):
		out.append("flinch")
	return out


## Cut every drawing now (and every quarter of an aimed one): a broken drawing
## fails here, headless too.
func _cut_all(kind: String) -> void:
	var drawn := drawn_as(kind)
	var began := Time.get_ticks_usec()
	var most := 0
	var tris := 0
	var n := 0
	var keys: Array[String] = []
	for pose: String in Foundry.KINDS[drawn].POSES:
		keys.append(pose)
		if bool(Foundry.KINDS[drawn].AIMED.get(pose, false)):
			for q: int in [1, 2, 3]:
				keys.append("%s@%d" % [pose, q])
	for key: String in keys:
		var t0 := Time.get_ticks_usec()
		var mesh := Foundry.now(drawn, key)
		most = maxi(most, Time.get_ticks_usec() - t0)
		if mesh == null:
			_check(false, "%s/%s cut" % [drawn, key])
			continue
		n += 1
		var count := 0
		for s in mesh.get_surface_count():
			count += mesh.surface_get_array_len(s) / 3
		tris = maxi(tris, count)
	var missing: Array[String] = []
	for key: String in _drawings(kind):
		if not Foundry.KINDS[drawn].POSES.has(key):
			missing.append(key)
	_check(missing.is_empty(), "%s_drawn_for_every_action%s" % [drawn, "" if missing.is_empty() else ":" + ",".join(missing)])
	_notes.append("cut_%s:drawings=%d,ms=%.1f,worst_ms=%.1f,most_tris=%d" % [drawn, n, (Time.get_ticks_usec() - began) / 1000.0, most / 1000.0, tris])


# ------------------------------------------------------------------ gallery
func _galleries(kinds: Array) -> void:
	var cam: Camera3D = game._camera
	for hud in game.find_children("*", "CanvasLayer", true, false):
		if (hud as CanvasLayer).layer >= 0 and (hud as CanvasLayer).visible:
			_layers.append(hud as CanvasLayer)
			(hud as CanvasLayer).visible = false
	get_tree().paused = true
	var was := cam.process_mode
	cam.process_mode = Node.PROCESS_MODE_DISABLED
	_houses(false)
	for i in 4:
		await get_tree().process_frame
	var at := _home + Vector3(-44.0, 0.0, 30.0)
	for kind: String in kinds:
		await _gallery(kind, at)
		await _pair(kind, at)
		for drawn: String in [kind, drawn_as(kind)]:
			Foundry.each(drawn, "lift", Figure.OVER_RATS)
			Foundry.each(drawn, "window_radius", 2.4)
	_houses(true)
	cam.process_mode = was
	get_tree().paused = false
	for layer in _layers:
		layer.visible = true
	_aim_live(game._rat.global_position, 13.0)
	await _wait(0.5)


## The streets go, all of them, so that the gallery stands on bare paper.
func _houses(shown: bool) -> void:
	for chunk: Node in game.chunks.values():
		(chunk as Node3D).visible = shown


## The master at the left, then every drawing of the Journeyman in rows.
func _gallery(kind: String, at: Vector3) -> void:
	var drawn := drawn_as(kind)
	var keys := _drawings(kind)
	_paint(kind)
	_paint(drawn)
	var across := 7
	var gap := 4.7
	var row := 5.6
	var rows := ceili(keys.size() / float(across))
	_stand(kind, kind, "walk1", at + Vector3(-17.0, 0.0, (rows - 1) * row * 0.5 - 0.6), 1.0)
	for i in keys.size():
		var spot := at + Vector3((i % across - (across - 1) * 0.5) * gap + 3.4, 0.0, (i / across) * row)
		_stand(kind, drawn, keys[i], spot, JOURNEYMAN_SCALE)
	var aspect := _aspect()
	var wide := across * gap + 11.0
	var deep := rows * row * 0.88 + 6.0
	_aim_still(at + Vector3(0.0, 0.0, (rows - 1) * row * 0.5 + 0.4), maxf(wide / aspect, deep))
	await _shot("jm_%s_gallery" % kind)
	_clear()


## Close, at the game's own nearest view: the master walking, his Journeyman
## walking, warning and striking.
func _pair(kind: String, at: Vector3) -> void:
	var drawn := drawn_as(kind)
	var tell: Array = WARN.get(kind, ["walk", 0.0])
	var blow: Array = STRIKE.get(kind, ["walk", 0.5])
	var warn: Array = Foundry.KINDS[drawn].drawing(tell[0], tell[1], tell[1], 0.04, 0.0)
	var hit: Array = Foundry.KINDS[drawn].drawing(blow[0], blow[1], 0.05, 0.04, 0.0)
	var walk: Array = Foundry.KINDS[drawn].drawing("walk", 0.0, 0.0, 0.2, 1.0)
	_stand(kind, kind, "walk1", at + Vector3(-5.6, 0.0, 0.0), 1.0)
	_stand(kind, drawn, str(walk[0]), at + Vector3(-1.4, 0.0, 0.3), JOURNEYMAN_SCALE)
	_stand(kind, drawn, str(warn[0]), at + Vector3(2.4, 0.0, 0.0), JOURNEYMAN_SCALE)
	_stand(kind, drawn, str(hit[0]), at + Vector3(6.2, 0.0, 0.3), JOURNEYMAN_SCALE)
	_aim_still(at + Vector3(0.3, 0.0, 0.0), maxf(13.0, 15.5 / _aspect()))
	await _shot("jm_%s_pair13" % kind)
	_clear()


func _paint(drawn: String) -> void:
	Foundry.pigment(drawn)
	Foundry.each(drawn, "lift", 8.0)
	Foundry.each(drawn, "window_radius", 0.0)


func _stand(kind: String, drawn: String, pose: String, at: Vector3, scale_by: float) -> void:
	var f := Figure.new()
	add_child(f)
	f.kind = kind
	f.top_level = true
	f.add_child(f.block)
	f.block.mesh = Foundry.now(drawn, pose)
	f.global_transform = Transform3D(Basis.IDENTITY, at)
	f.block.transform.basis = (Basis(Vector3.RIGHT, -Figure.LEAN) * Basis(Vector3.UP, 0.0)).scaled(Vector3.ONE * float(Figure.SIZE[kind]) * scale_by)
	_props.append(f)


func _clear() -> void:
	for p in _props:
		p.queue_free()
	_props.clear()


func _aim_still(at: Vector3, view: float) -> void:
	var cam: Camera3D = game._camera
	cam.size = view
	cam.global_position = at + cam.global_basis.z * 70.0


# ------------------------------------------------------------------ street
func _street(kinds: Array) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony
	for i in 14:
		colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(i * 0.45), 0.0, sin(i * 0.45)) * (1.2 + 0.1 * i)))
	Hunt.new().fill(game, 26)
	_aim_live(lead.global_position, 13.0)
	await _wait(2.0)
	for kind: String in kinds:
		await _live(kind)


func _live(kind: String) -> void:
	var lead: Node3D = game._rat
	var vigil: Node = game.vigil
	_follow = null
	_aim_live(lead.global_position, 13.0)
	await _wait(0.6)
	var bare := await _measure()
	var j: Node3D = vigil.bring_journeyman(_open_near(lead.global_position + Vector3(7.0, 0.0, 2.5)), true, kind)
	var id := j.get_instance_id()
	_follow = j
	# Setup, not proof: the rats about him may not end him before he is filmed.
	_spare = true
	var drew: String = str(j.get("figure").get("drawn")) if j.get("figure") != null and j.get("figure").get("drawn") != null else kind
	_notes.append("%s_drawn_as:%s" % [kind, drew])
	await _until(func() -> bool: return _doing(id) != "walk_in", 8.0)
	_check(_doing(id) not in ["walk_in", ""], "%s_came" % kind)
	await _wait(0.7)
	await _shot("jm_%s_street_in" % kind)
	# Outside the Town, sample the first move and its end until a kind
	# has its own film timings. Never count the entrance or walk as a blow.
	if not WARN.has(kind):
		await _until(func() -> bool: return _doing(id) not in ["entrance", "walk", ""], 14.0)
	var warn: Array = WARN.get(kind, [_doing(id), 0.25])
	await _until(func() -> bool: return _doing(id) == warn[0] and _phase(id) >= float(warn[1]), 14.0)
	_check(_doing(id) == warn[0] and warn[0] not in ["entrance", "walk", ""], "%s_warned" % kind)
	await _shot("jm_%s_street_warn" % kind)
	var hit: Array = STRIKE.get(kind, [warn[0], 0.85])
	await _until(func() -> bool: return _doing(id) == hit[0] and _phase(id) >= float(hit[1]), 14.0)
	_check(_doing(id) == hit[0], "%s_struck" % kind)
	await _shot("jm_%s_street_strike" % kind)
	var with_him := await _measure()
	_notes.append("frame_%s:bare_ms=%.2f,with_ms=%.2f,bare_gpu=%.3f,with_gpu=%.3f,bare_prims=%d,with_prims=%d" % [kind, bare[0], with_him[0], bare[1], with_him[1], int(bare[2]), int(with_him[2])])
	_spare = false
	if not is_instance_id_valid(id):
		_check(false, "%s_lived_to_fall" % kind)
		return
	var inf := j.get_node("Infection") as InfectionComponent
	inf.gain_cap = 0.0
	inf.bite(100000, 1000)
	await _wait(0.55)
	await _shot("jm_%s_street_fall" % kind)
	_follow = null
	await _until(func() -> bool: return not is_instance_id_valid(id), 4.0)
	_check(not is_instance_id_valid(id), "%s_fell_and_went" % kind)
	if is_instance_id_valid(id):
		(instance_from_id(id) as Node).queue_free()


## What the Journeyman with this id is doing ("" once he is gone).
func _doing(id: int) -> String:
	var j: Node3D = instance_from_id(id) as Node3D if is_instance_id_valid(id) else null
	return str(j.get("action")) if j else ""


func _phase(id: int) -> float:
	var j: Node3D = instance_from_id(id) as Node3D if is_instance_id_valid(id) else null
	return 1.0 - float(j.get("remaining")) / maxf(0.001, float(j.get("duration"))) if j else 0.0


func _aim_live(at: Vector3, view: float) -> void:
	var cam: Camera3D = game._camera
	_mark.global_position = Vector3(at.x, 0.0, at.z)
	cam.set("_target", _mark)
	_view = view
	cam.set("distance", _view / (2.0 * tan(deg_to_rad(float(cam.get("fov_deg"))) * 0.5)))
	cam.call("snap")


## Wall-clock frame, the GPU's render time and the primitives, medians over 3 s.
func _measure() -> Array[float]:
	if DisplayServer.get_name() == "headless":
		return [0.0, 0.0, 0.0]
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	await get_tree().process_frame
	var wall := PackedFloat32Array()
	var gpu := PackedFloat32Array()
	var prims := PackedFloat32Array()
	var last := Time.get_ticks_usec()
	var until := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		wall.append((now - last) / 1000.0)
		last = now
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
		prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	return [_median(wall), _median(gpu), _median(prims)]


func _median(values: PackedFloat32Array) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]


# ------------------------------------------------------------------ helpers
func _aspect() -> float:
	var pixels := get_viewport().get_visible_rect().size
	return pixels.x / maxf(pixels.y, 1.0)


func _shot(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join(tag + ".jpg"), 0.92)


func _until(test: Callable, most: float) -> void:
	var waited := 0.0
	while not test.call() and waited < most:
		await _wait(0.05)
		waited += 0.05


func _check(pass_: bool, note: String) -> void:
	if not pass_:
		_notes.append("FAIL:" + note.replace(" ", "_"))
	_ok = _ok and pass_


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout
