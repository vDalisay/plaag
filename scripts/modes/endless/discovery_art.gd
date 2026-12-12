extends "res://scripts/modes/endless/cut_figures.gd"
## Poses and marks read the live encounter. The whole Area has at most one
## of each building. Bake only those in use, and upload one piece per frame.
const Place := preload("res://scripts/modes/endless/discovery.gd")
const Chest := preload("res://scripts/modes/endless/guarded_chest.gd")
const Quest := preload("res://scripts/modes/endless/signature_quest.gd")
const Meshes := preload("res://scripts/modes/endless/discovery_meshes.gd")
const Plates := preload("res://scripts/modes/endless/site_plates.gd")
const Sign := preload("res://scripts/modes/endless/rite_sign.gd")
const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Enemy := preload("res://scripts/style/enemy_ink.gd")
const SHEAR := preload("res://scripts/modes/endless/site_art.gd").SHEAR
const RED := Meshes.RED
const WATER := preload("res://scripts/town/harbour_kit.gd").WATER_Y
const SLOTS := {"sheaf": 5, "door": 2, "spill": 2, "knot": 3, "hawser": 3, "windrow": 15}
const POSTS := {
	"town": Vector3(-4.95, 4.1, -0.8), "harbour": Vector3(0, 5.5, -3.2),
	"pits": Vector3(-3.3, 3.9, -1.3), "abbey": Vector3(-3.6, 4.7, -0.7),
}
const SWAY := [0.0, 0.07, 0.1, 0.06, 0.0, -0.065, -0.1, -0.065]
const OPEN := [0.0, 0.13, 0.47, 1.18, 1.86, 2.09, 1.82, 1.93]

var host: Node
var _task := -1
var _pending := {}
var _pose := -1
var _calm := false
static var _cache := {}
static var _boards := {}


func setup(owner_: Node) -> void:
	host = owner_
	var area: String = host.scene.area_id
	var pieces: Array = Meshes.PIECES[area].duplicate()
	if not host.chests.is_empty():
		pieces.append_array(["coffer", "lid"])
	if area in ["pits", "countryside"]:
		for i in 5:
			pieces.append("fire%d" % i)
	for site: Place in host.sites:
		site.sign_ = Sign.new(_print(site))
		site.sign_.size = 2.7
		site.sign_.hide()
		add_child(site.sign_)
	for piece: String in pieces:
		_pending[piece] = _cache.get(piece)
	_task = WorkerThreadPool.add_task(_prepare.bind(_pending), false, "Cut the discovery sites")


static func _prepare(job: Dictionary) -> void:
	for key: String in job:
		if job[key] == null:
			var block := Meshes.cut(key)
			block.prepare()
			job[key] = block


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)


func _warm() -> void:
	if _task >= 0:
		if not Run.task_done(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	if _pending.is_empty():
		return
	var piece: String = _pending.keys()[0]
	if not _cache.has(piece):
		_cache[piece] = _pending[piece].commit(Plates._ink(piece))
	var fire := piece.begins_with("fire") or piece.begins_with("smoke")
	pool(piece, _cache[piece], SLOTS.get(piece, 9 if fire else 4), not fire)
	_pending.erase(piece)


## A torn pennant for a quest, carrying the family's usual device. A vault
## with an enormous keyhole for a Chest, its lid kicked loose for a prize.
static func _print(site: Place, open := false) -> Texture2D:
	var id := site.family if site.kind == "quest" else ("open" if open else "shut")
	if _boards.has(id):
		return _boards[id]
	var edge := ""
	var bone := ""
	var blood := ""
	var detail := ""
	if site.kind == "chest":
		edge = "M0 54L5 39 15 26 55 21 79 24 96 37 102 56 98 62 96 97 81 95 78 102 60 99 23 103 20 97 5 99 4 66 -2 62Z"
		bone = "M6 54L11 39 22 31 39 29 20 35 14 43Z M25 29L33 27 26 42 23 85 17 75 20 47Z M63 28L71 27 79 44 80 82 73 91 73 49Z M9 60L37 54 89 54 82 58 45 58Z M14 91L33 87 69 91 37 93Z M36 53L40 44 51 41 63 47 66 64 58 76 41 75 35 69Z"
		detail = '<path fill="%s" d="M47 61L44 55 47 49 55 49 58 55 54 60 57 70 44 70Z"/>' % Emblems.INK
		if open:
			edge = "M-2 49L12 12 23 8 82 4 93 9 100 44 90 55 97 60 92 96 66 101 55 97 7 102 2 62 10 54Z"
			bone = "M5 46L17 16 37 14 23 20Z M62 12L84 10 93 43 86 31 80 16Z M12 56L25 48 42 53 66 45 90 55 85 61 52 67 19 63Z M19 62L27 61 24 95 19 87Z M70 59L77 63 74 94 68 87Z M37 66L61 65 56 78 42 79Z"
			blood = "M32 57L21 27 41 51 45 18 55 50 75 24 63 56Z"
	else:
		edge = "M0 14L10 13 12 2 19 -2 25 11 67 7 82 -3 87 6 104 5 100 17 90 19 88 71 96 91 86 86 85 116 46 95 16 121 18 91 6 99 13 69 9 29 4 30Z"
		bone = "M2 18L41 12 92 11 71 14 19 18Z M14 25L19 29 19 48 16 60Z M84 31L86 46 84 60 81 42Z M20 107L24 91 37 91 26 96Z M65 94L80 96 81 107Z"
		blood = "M55 15L86 10 84 21 97 18 84 30 80 19Z"
		detail = Emblems.figure(Sign.emblem_of(site.family), Vector2(50, 56), 0.71, Emblems.BONE, Emblems.INK, Emblems.RED_LIT)
	var cut := '<path d="%s" fill="%s" stroke="%s" stroke-width="8" stroke-linejoin="bevel"/>' % [edge, Emblems.BONE, Emblems.BONE]
	cut += '<path d="%s" fill="%s"/><path d="%s" fill="%s"/>' % [edge, Emblems.INK, bone, Emblems.BONE]
	if blood != "":
		cut += '<path d="%s" fill="%s"/>' % [blood, Emblems.RED_LIT]
	_boards[id] = Emblems.raster(Sign.BOX, cut + detail, Sign.PX)
	return _boards[id]


func reveal(site: Place) -> void:
	var board := Sign.print_of("prize", site.family, Sign.emblem_of(site.family)) if site.kind == "quest" else _print(site, true)
	site.sign_.set_board(board)
	site.sign_.fill = 0.0
	site.sign_.rattle()


func _process(_delta: float) -> void:
	_warm()
	if host.scene.director.has_ended():
		return
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return
	var beat := floori(host.rites._clock * 12.0)
	var redraw := beat != _pose
	if redraw:
		begin()
		_pose = beat
		_calm = UiKit.reduce_motion()
	for site: Place in host.sites:
		if site.cell == Vector2i.MAX or not site.spotted:
			continue
		var seen: bool = host.scene.chunks.has(site.cell) and site.crowd.in_sight(site.at, 16.0)
		if not seen:
			site.sign_.hide()
			continue
		if redraw:
			_board(site, cam)
			if site is Chest:
				_coffer(site, beat)
			else:
				_quest(site, beat)
		if site is Quest and site.state not in ["taken", "reward"]:
			var vfx := Vfx.get_vfx(get_tree())
			if vfx:
				_marks(vfx.areas, site)
	if redraw:
		finish()


func _board(site: Place, cam: Camera3D) -> void:
	var board := site.sign_
	board.visible = site.state != "taken"
	if not board.visible:
		return
	var zoom := clampf(cam.size / 26.0, 0.78, 1.95)
	if site.state == "reward":
		var t := 1.0 if _calm else clampf(floorf(site.elapsed * 12.0) / 6.0, 0.0, 1.0)
		var hop := 0.0 if _calm else 0.11 * float((_pose / 4) % 2)
		board.stand(site.prize + Vector3.UP * ((0.4 + t * 1.28) * zoom + hop), cam, zoom * (0.34 + 0.77 * t), (1.0 - t) * 0.51)
		return
	var spot := site.at
	var turn := 0.0
	if site is Chest:
		# Keep the board off the keeper's side of a reversed street too.
		var side := 1.0 if site.home.x < site.at.x else -1.0
		spot += Vector3(side * (1.88 + zoom * 1.22), 2.1, -1.05)
	elif site.area == "countryside":
		spot = site.pin() + Vector3(0, 4.1, -2.02)
		zoom *= 0.81
	elif site.area == "abbey" and site.state == "active" and not site.workers.is_empty():
		# Follow the ringer, far enough above her head to leave the rope
		# and the ground warning in view.
		spot = site.pin() + Vector3(0, 3.9, -1.85)
		zoom *= 0.72
	else:
		spot += POSTS[site.area]
	if site.state == "failed":
		turn = 0.42
	board.fill = site.progress
	board.stand(spot, cam, zoom, turn)


func _part(piece: String, at: Vector3, turn := Basis.IDENTITY, size := 1.0) -> void:
	if holds(piece):
		place(piece, Transform3D(SHEAR * turn.scaled(Vector3.ONE * size), at))


func _coffer(s: Chest, beat: int) -> void:
	var open := 0.0
	if s.state in ["reward", "taken"]:
		open = OPEN[7 if _calm else mini(7, floori(12.0 * s.elapsed))]
	elif s.warning and not _calm:
		open = 0.04 * float(beat % 2)
	var tilt := Basis(Vector3.UP, -0.14)
	_part("coffer", s.at, tilt)
	var hinge := s.at + SHEAR * (tilt * Vector3(0, 1.17, -0.82))
	_part("lid", hinge, tilt * Basis(Vector3.RIGHT, -open))


func _quest(s: Quest, beat: int) -> void:
	var won := s.state in ["reward", "taken"]
	var sway: float = 0.0 if _calm else SWAY[(beat / 2) % 8]
	match s.area:
		"town":
			_part("granary", s.at)
			_part("sheaf", s.at + SHEAR * Vector3(-0.4, 4.55, 1.9), Basis(Vector3.BACK, -0.36), 0.78)
			for i in 2:
				var pos := s.at + Vector3(-1.54 if i == 0 else 1.54, 0, 1.34)
				if s.work[i] >= 1.0:
					_part("spill", pos + Vector3.BACK * 0.35, Basis(Vector3.UP, -0.22 + 0.43 * i), 1.2)
				else:
					var crack := 0.0 if _calm else s.work[i] * (0.15 + 0.05 * float(beat % 2))
					_part("door", pos, Basis(Vector3.BACK, crack * (1 if i else -1)))
		"harbour":
			_boat(s, sway, won)
		"pits":
			_part("bier", s.at)
			if s.state in ["waiting", "failed"]:
				_part("fire%d" % (0 if _calm else (beat / 2) % 5), s.at + Vector3.UP * 0.5, Basis.IDENTITY, 0.81)
			elif s.state == "active":
				_part("smoke%d" % (1 if _calm else (beat / 3) % 4), s.at + Vector3.UP * 1.53, Basis.IDENTITY, 0.56)
		"countryside":
			_harvest(s, beat)
		"abbey":
			_tower(s, sway, won)


func _boat(s: Quest, sway: float, won: bool) -> void:
	var freed := 0.0 if not won else 1.0 if _calm else minf(1.0, floorf(s.elapsed * 12.0) / 26.0)
	var berth := s.at + Vector3(5.89 * s.facing, WATER, (4.38 + 2.94 * freed) * s.facing)
	var bow := Basis(Vector3.UP, (0.0 if s.facing > 0 else PI) - freed * 0.56)
	_part("boat", berth, bow * Basis(Vector3.RIGHT, sway * (0.48 + freed)))
	for i in 3:
		if s.work[i] >= 1.0:
			continue
		var post := s.points[i]
		_part("knot", post, Basis(Vector3.UP, 0.52 * i))
		var eye := berth + SHEAR * (bow * Vector3((i - 1) * 1.98, 1.25, -0.49))
		if holds("hawser"):
			bar("hawser", post + SHEAR * Vector3.UP, eye, 1.1)


func _harvest(s: Quest, beat: int) -> void:
	var active := s.state == "active"
	for i in s.points.size():
		var turn := Basis(Vector3.UP, -0.42 + 0.3 * i)
		if i >= s.next:
			_part("sheaf", s.points[i], turn)
		else:
			_part("windrow", s.points[i], turn, 0.71)
	for i in 10:
		var side := 1 if i % 2 else -1
		var pos := Vector3((i / 2) * 4.95 - 10.1 + 0.75 * sin(i), 0, side * (5.4 + 0.4 * cos(i)))
		_part("windrow", s.at + pos * s.facing, Basis(Vector3.UP, 0.61 * sin(i * 3.1)), 1.16 if i % 3 else 0.83)
	if active:
		for i in 8:
			var pos := Vector3(s.fire_x(), 0, i * 1.97 - 7.1)
			var frame := i % 5 if _calm else (beat + i * 3) % 5
			_part("fire%d" % frame, s.at + pos * s.facing, Basis.IDENTITY, 0.47 + 0.08 * sin(i * 2.34))


func _tower(s: Quest, sway: float, won: bool) -> void:
	_part("tower", s.at)
	var yoke := s.at + SHEAR * Vector3(-0.12, 4.99, 0.21)
	var tilt := -0.16
	if won:
		tilt = -0.83
	elif s.state == "failed":
		tilt += sway * 5.3
	elif s.next > 0 and s.work[s.next - 1] < 1:
		tilt += (0.28 + sway * 2.5) * s.work[s.next - 1]
	_part("tocsin", yoke, Basis(Vector3.BACK, tilt))
	for i in s.points.size():
		if s.work[i] >= 1.0:
			continue
		_part("knot", s.points[i], Basis(Vector3.UP, 0.75 * i))
		if holds("hawser"):
			var foot := s.points[i] + SHEAR * Vector3.UP
			bar("hawser", yoke + Vector3([-1.32, 1.32, 0.93][i], 0, -0.39), foot, 0.76)


func _marks(areas: RefCounted, s: Quest) -> void:
	var yard: int = areas.Kind.YARD
	var failed := s.state == "failed"
	match s.area:
		"town", "harbour":
			for i in s.points.size():
				if s.work[i] < 1.0:
					areas.hold(yard, s.points[i], Quest.REACH, RED, -1.0 if failed else s.work[i], 3)
		"countryside":
			if s.next < s.points.size():
				var along := s.ready / Quest.PREVIEW if s.next == 0 else 1.0
				areas.hold(yard, s.points[s.next], Quest.SEMI, RED, -1.0 if failed else along, 1)
		"pits", "abbey":
			if s.area == "pits" or s.state != "active":
				var progress := s.progress if s.state == "active" else s.ready / Quest.PREVIEW
				areas.hold(yard, s.at, Quest.BANK if s.area == "pits" else 6.0, RED, -1.0 if failed else progress, 2 if s.area == "pits" else 3)
			for p: Node3D in s.workers:
				if s._present(p):
					var work: float = s.work[int(p.slot.x)]
					areas.hold(yard, p.position, 1.35, Enemy.mark(), maxf(0.18, work), 2 if s.area == "pits" else 3)
