## Dev only (--town-probe): counts people who want to move and have not for 3 s,
## and people who appear inside the view. Prints TOWN_STUCK every half minute.
extends Node

const STEP := 0.5
const WINDOW := 6               # samples: 3 s
const MOVED := 0.6

var scene: Node
var _left := STEP
var _track := {}                # id -> [positions, stuck]
var _samples := 0
var _people := 0
var _stuck_sum := 0
var _stuck_max := 0
var _episodes := {}
var _on_screen := 0
var _print_at := 20.0
var _popped := 0
var _seen := {}
var _pops := {}


var _streets_popped := 0
var _streets := 0


func setup(owner_scene: Node) -> void:
	scene = owner_scene
	scene.chunk_loaded.connect(func(_at: Vector2i, chunk: Node3D) -> void:
		if scene.director and scene.director.elapsed > 0.5:
			_streets += 1
			if view().intersects(chunk.bounds):
				_streets_popped += 1)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--town-rats="):
			for i in int(arg.trim_prefix("--town-rats=")):
				scene._colony.spawn_adult_at.call_deferred(scene._rat.position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))


static func wants(p: Node3D) -> bool:
	if p.is_in_group("crowd"):
		return p.velocity.length_squared() > 0.16
	if p is Townsperson:
		var t := p as Townsperson
		if t._dead or t.is_indoors:
			return false
		return t._going != null or t._mode == Townsperson.Mode.FLEE or (t._mode == Townsperson.Mode.WANDER and t._idle_left <= 0.0)
	return false


func label(p: Node3D) -> String:
	if p.is_in_group("crowd"):
		return "%s/%d" % [p.band.kind, p.state]
	if p is Townsperson:
		return "person/%s" % ("door" if p._going != null else Townsperson.Mode.keys()[p._mode])
	return str(p.name)


func view() -> Rect2:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return Rect2()
	var h := cam.size / sin(deg_to_rad(65.0))
	var w := cam.size * 16.0 / 9.0
	var c: Vector3 = cam.get("_focus")
	return Rect2(c.x - w * 0.5, c.z - h * 0.5, w, h)


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	_left -= delta
	var seen_now := {}
	var rect := view()
	for p: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		var id := p.get_instance_id()
		seen_now[id] = true
		if not _seen.has(id) and scene.director.elapsed > 2.0 and rect.has_point(Vector2(p.global_position.x, p.global_position.z)):
			if p is Townsperson and p.get("_door_left") is float and p._door_left > 0.0:
				continue        # stepping out of a door
			if p.is_in_group("crowd") and p.get("door") != null:
				continue
			_popped += 1
			var l := label(p)
			_pops[l] = int(_pops.get(l, 0)) + 1
	_seen = seen_now
	if _left > 0.0:
		return
	_left += STEP
	var now := {}
	var stuck := 0
	for p: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		var id := p.get_instance_id()
		_people += 1
		if not wants(p):
			continue
		var was: Array = _track.get(id, [[], false])
		var path: Array = was[0]
		path.append(p.global_position)
		if path.size() > WINDOW + 1:
			path.pop_front()
		var is_stuck: bool = path.size() > WINDOW and (path[0] as Vector3).distance_to(path[-1]) < MOVED
		if is_stuck:
			stuck += 1
			if rect.has_point(Vector2(p.global_position.x, p.global_position.z)):
				_on_screen += 1
			if not was[1]:
				_episodes[label(p)] = int(_episodes.get(label(p), 0)) + 1
		now[id] = [path, is_stuck]
	_track = now
	_samples += 1
	_stuck_sum += stuck
	_stuck_max = maxi(_stuck_max, stuck)
	if scene.director.elapsed >= _print_at or scene.director.elapsed < 1.0 and _print_at < 0.0:
		_print_at = scene.director.elapsed + 10.0
		report()


func report() -> void:
	var out := {"t": roundi(scene.director.elapsed), "people_mean": snappedf(float(_people) / maxi(1, _samples), 0.1),
		"stuck_mean": snappedf(float(_stuck_sum) / maxi(1, _samples), 0.01), "stuck_max": _stuck_max,
		"stuck_share_pct": snappedf(100.0 * _stuck_sum / maxi(1, _people), 0.01),
		"stuck_samples_on_screen": _on_screen, "episodes": _episodes, "streets": _streets, "streets_popped": _streets_popped, "popped": _popped, "pops": _pops, "kills": scene.director.dead_count}
	print("TOWN_STUCK ", JSON.stringify(out))
