## The Nest's picture (nest.gd lays the words over it): the rats' warren under the
## street in section, grown as a skill tree. The street lies along the top; a shaft
## runs down to the Lead Rat's chamber; from it five branches of tunnels (the
## Brood, the Larder, the Throne, the Bone Heap, the Ossuary) run down to the
## chambers, one an upgrade, each with the icon of what it gives.
##
## At a glance:
##   bought     the chamber is dug out (bone), its icon black in it, red tallies
##              under it for the ranks held; the tunnel to it is dug (bone)
##   buyable    a dark hollow ringed in bone, its icon carved in bone; the tunnel
##              to it scratched out, waiting to be dug
##   too dear   the same ringed in grey, its icon grey
##   locked     no hollow yet: the icon a shape in the earth, the tunnel a faint line
## Rats run the dug tunnels at 12 drawings a second, more on the more bought. A
## purchase jolts the chamber, digs the tunnel to it and lights it, scratches the
## tunnels it opens, and sends a run of rats in. Nothing here holds input. Reduced
## motion holds every drawing still.
##
## Page units: 720 to the screen's height, x = 0 at its middle (half = 360 * w / h).
## The tree (nest_cuts.gd) is laid in tree units, scaled into the room right of the words.
extends Node2D

const Art := preload("res://scripts/ui/nest/nest_art.gd")
const Cuts := preload("res://scripts/ui/nest/nest_cuts.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

signal shown

const STEP := 1.0 / 12.0
## The words' room left of the tree, in page units, and their margin.
const WORDS := 400.0
const MARGIN := 72.0
## A chamber's size over the drawings after a purchase.
const JOLT := [1.18, 0.94, 1.0]
## A new tunnel dug over these drawings; then the chamber lights; then its own
## tunnels are scratched out.
const DIG := 4
const LIGHT := 3
const SCRATCH := 4
## The icon's scale in its chamber (its box is 120 units).
const ICON_S := 0.5
## Rats: their size (the gallop's 130-unit box) and their pace, units a drawing.
const RAT_S := 0.15
const PACE := 3.4
const DIM_BONE := Color("#a8977a")
const SCRATCH_GREY := Color("#6b6157")
const FAINT := Color("#3a312a")
const TALLY_OFF := Color("#4a3e33")

var half := 640.0
var fx0 := -240.0          # the tree's room starts here on the page
var wx := -568.0           # where the words start
var reduced := false
var step := 0
var ready_art := false
var wallet := 0
var draw_usec := 0
var words: Node2D

var _tree: Node2D          # the tree's frame: tree units to page units
var _ground: Node2D
var _tunnels: Node2D
var _life: Node2D
var _rooms: Node2D
var _acc := 0.0
var _tex := {}
var _baking := false
var _shown := false
var _fade := 0.0
var _focus := ""
var _anim := {}            # id -> [step bought, first rank?]
var _refused := {}         # id -> step
var _lengths := {}         # id -> PackedFloat32Array of arc length at each point
var _rats: Array = []      # [path id, offset, way (1, -1), phase]
var _paths := {}           # id -> PackedVector2Array, the tunnel to it
var _shaft := PackedVector2Array()


func _ready() -> void:
	_tree = Node2D.new()
	_tree.name = "Tree"
	add_child(_tree)
	_ground = _layer(_tree, "Ground", _draw_ground)
	_tunnels = _layer(_tree, "Tunnels", _draw_tunnels)
	_life = _layer(_tree, "Life", _draw_life)
	_rooms = _layer(_tree, "Rooms", _draw_rooms)
	words = _layer(self, "Words", Callable())
	for n: CanvasItem in [_tree, words]:
		n.modulate.a = 0.0
	for n: CanvasItem in [_ground, _tunnels, _life, _rooms, words]:
		n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for id: String in Cuts.PATHS:
		_paths[id] = _points(Cuts.PATHS[id])
		_lengths[id] = _measure(_paths[id])
	_shaft = _points(Cuts.SHAFT)
	_lengths["shaft"] = _measure(_shaft)
	_place_rats()


func _layer(parent: Node, n: String, painter: Callable) -> Node2D:
	var l := Node2D.new()
	l.name = n
	if painter.is_valid():
		l.draw.connect(painter)
	parent.add_child(l)
	return l


func _points(xy: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, xy.size() - 1, 2):
		out.append(Vector2(xy[i], xy[i + 1]))
	return out


func _measure(pts: PackedVector2Array) -> PackedFloat32Array:
	var out := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		out.append(out[i - 1] + pts[i].distance_to(pts[i - 1]))
	return out


## Lays the picture out for a page `w` units wide and prints it.
func layout(w: float) -> void:
	half = w * 0.5
	wx = -half + MARGIN
	fx0 = -half + WORDS
	var room := half - 24.0 - fx0
	var s := minf(1.0, room / Cuts.TW)
	_tree.scale = Vector2(s, s)
	_tree.position = Vector2(fx0 + room * 0.5, (720.0 - 720.0 * s) * 0.5)
	_bake()


## An upgrade's chamber on the page (for nest.gd's buttons and the keys).
func slot_rect(id: String) -> Rect2:
	var n: Array = Cuts.NODES[id]
	var r := Cuts.NODE_R + 6.0
	var c := _tree.transform * Vector2(n[0], n[1])
	var s := _tree.scale.x
	return Rect2(c - Vector2(r, r) * s, Vector2(r, r) * 2.0 * s)


func light(id: String) -> void:
	_focus = id
	_rooms.queue_redraw()


func refused(id: String) -> void:
	_refused[id] = step
	_rooms.queue_redraw()


## A rank of `id` was bought (rank index `r`, for `price`): jolt, dig and light it.
func bought(id: String, r: int, _price: int) -> void:
	_anim[id] = [step, r == 0]
	_place_rats()
	if r == 0 and not reduced:
		# a run of rats down the new tunnel into the chamber
		for k in 4:
			_rats.append([id, -float(k) * 14.0 - 6.0, 1, k, step])
	_tunnels.queue_redraw()
	_rooms.queue_redraw()


# ---------------------------------------------------------------------- printing
func _bake() -> void:
	if _baking:
		return
	_baking = true
	var ps := Woodcut.pixel_scale(self) * _tree.scale.x
	var jobs: Array = [["ground", "ground", ps, 0, true, 0], ["hub", "hub", ps * 1.2, 0, true, 0], ["bonemark", "i_bonemark", Woodcut.pixel_scale(self) * 0.4, 0, true, 0]]
	for key: String in Cuts.ART:
		if key.begins_with("i_") and key != "i_bonemark":
			for d in 4:
				jobs.append(["%s@%d" % [key, d], key, ps * ICON_S * 1.4, d, true, 0])
	for k in 4:
		jobs.append(["run%d" % k, "climb%d" % k, ps * RAT_S * 2.0, 3, true, 1])
	var images := {}
	var lock := Mutex.new()
	var work := func(i: int) -> void:
		var j: Array = jobs[i]
		var img: Image = Art.image(j[1], j[2], j[3], j[4]) if int(j[5]) == 0 else MenuArt.image(j[1], j[2], j[3], j[4])
		lock.lock()
		images[j[0]] = img
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(work, jobs.size(), -1, false, "nest art")
	var tree := get_tree()
	while not WorkerThreadPool.is_group_task_completed(task):
		await tree.process_frame
		if not is_inside_tree():
			WorkerThreadPool.wait_for_group_task_completion(task)
			return
	WorkerThreadPool.wait_for_group_task_completion(task)
	for j: Array in jobs:
		_tex[j[0]] = ImageTexture.create_from_image(images[j[0]])
	_baking = false
	ready_art = true
	for n: CanvasItem in [_ground, _tunnels, _life, _rooms, words]:
		n.queue_redraw()
	if not _shown:
		_shown = true
		shown.emit()


# ---------------------------------------------------------------------- time
func _process(delta: float) -> void:
	if not ready_art:
		return
	_acc += delta
	if _acc < STEP:
		return
	_acc = fmod(_acc, STEP)
	step += 1
	if reduced:
		return
	var moved := false
	for r: Array in _rats:
		r[1] = float(r[1]) + PACE
		moved = true
	# the run of rats after a purchase leaves when it reaches the chamber
	for i in range(_rats.size() - 1, -1, -1):
		var r: Array = _rats[i]
		if r.size() > 4 and float(r[1]) > float(_len(str(r[0]))):
			_rats.remove_at(i)
	if moved:
		_life.queue_redraw()
	var busy := false
	for id: String in _anim:
		if step - int(_anim[id][0]) <= DIG + LIGHT + SCRATCH + 2:
			busy = true
	for id: String in _refused:
		if step - int(_refused[id]) <= 4:
			busy = true
	if busy:
		_tunnels.queue_redraw()
		_rooms.queue_redraw()
	elif step % 6 == 0:
		_rooms.queue_redraw()   # the next rank's tally blinks


func _len(id: String) -> float:
	var l: PackedFloat32Array = _lengths[id]
	return l[l.size() - 1]


## Fades the picture in: slowly from a cold start, at once behind the swarm.
func fade_in(time: float) -> void:
	_fade = 0.0
	var tw := create_tween()
	tw.tween_method(_set_fade, 0.0, 1.0, time * (0.5 if reduced else 1.0))


func _set_fade(v: float) -> void:
	_fade = v
	for n: CanvasItem in [_tree, words]:
		n.modulate.a = v


# ---------------------------------------------------------------------- the state
func _rank(id: String) -> int:
	return Nest.rank(id)


## How far the tunnel to `id` is dug, 0..1 (a purchase digs it over DIG drawings).
func _dug(id: String) -> float:
	if _rank(id) < 1:
		return 0.0
	if reduced or not _anim.has(id) or not bool(_anim[id][1]):
		return 1.0
	return clampf(float(step - int(_anim[id][0]) + 1) / float(DIG), 0.0, 1.0)


## How lit the chamber is, 0..1, after the tunnel reaches it.
func _lit(id: String) -> float:
	if _rank(id) < 1:
		return 0.0
	if reduced or not _anim.has(id) or not bool(_anim[id][1]):
		return 1.0
	return clampf(float(step - int(_anim[id][0]) - DIG + 1) / float(LIGHT), 0.0, 1.0)


## How far a tunnel opened by its parent's purchase is scratched, 0..1.
func _scratched(id: String) -> float:
	var p := Nest.parent(id)
	if p == "" or reduced or not _anim.has(p) or not bool(_anim[p][1]):
		return 1.0
	return clampf(float(step - int(_anim[p][0]) - DIG - LIGHT + 1) / float(SCRATCH), 0.0, 1.0)


func _place_rats() -> void:
	var keep: Array = []
	for r: Array in _rats:
		if r.size() > 4:
			keep.append(r)
	_rats = keep
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for i in 3:
		_rats.append(["shaft", rng.randf_range(0.0, 200.0), 1 if i % 2 == 0 else -1, rng.randi() % 4])
	for id: String in _paths:
		var r := _rank(id)
		if r < 1:
			continue
		var n := 1 + (1 if r >= Nest.top(id) else 0) + (1 if r >= 2 else 0)
		for k in n:
			_rats.append([id, rng.randf_range(0.0, 400.0), 1 if rng.randf() < 0.5 else -1, rng.randi() % 4])


# ---------------------------------------------------------------------- drawing
func _draw_ground() -> void:
	if not ready_art:
		return
	var gb := Art.box("ground")
	_ground.draw_texture_rect(_tex["ground"], gb, false)


## A tunnel's channel: ragged sides, dug up to `f` of its length.
func _channel(pts: PackedVector2Array, f: float, w0: float, salt: int) -> PackedVector2Array:
	var n := pts.size()
	var last := clampi(int(ceil(f * float(n - 1))), 1, n - 1)
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in last + 1:
		var a := pts[maxi(0, i - 1)]
		var b := pts[mini(n - 1, i + 1)]
		var nrm := (b - a).normalized().orthogonal()
		var w := w0 + 1.1 * sin(float(i) * 1.7 + salt) + 0.7 * sin(float(i) * 0.53 + salt * 2.0)
		if i == last and f < 1.0:
			w *= 0.5
		left.append(pts[i] + nrm * w * 0.5)
		right.append(pts[i] - nrm * w * 0.56)
	right.reverse()
	left.append_array(right)
	return left


func _draw_tunnels() -> void:
	var t := _tunnels
	t.draw_colored_polygon(_channel(_shaft, 1.0, 9.0, 3), MenuArt.BONE_COLOR)
	var salt := 0
	for id: String in _paths:
		salt += 1
		var pts: PackedVector2Array = _paths[id]
		var dug := _dug(id)
		if dug > 0.0:
			t.draw_colored_polygon(_channel(pts, dug, 7.5, salt), MenuArt.BONE_COLOR)
			if dug < 1.0:
				continue
			# chips in the floor
			for i in range(3, pts.size() - 3, 5):
				var p := pts[i] + Vector2(sin(i * 3.1 + salt) * 1.6, 1.6)
				t.draw_colored_polygon(PackedVector2Array([p + Vector2(-2.2, 0.0), p + Vector2(1.6, -0.9), p + Vector2(2.4, 0.6)]), MenuArt.INK_COLOR)
		elif Nest.is_open(id):
			# scratched out: knife marks along the way, waiting to be dug
			var f := _scratched(id)
			var last := int(f * float(pts.size() - 1))
			var i := 0
			while i + 2 <= last:
				var a := pts[i]
				var b := pts[mini(i + 2, pts.size() - 1)]
				var nrm := (b - a).normalized().orthogonal()
				t.draw_colored_polygon(PackedVector2Array([a + nrm * 0.9, b + nrm * 0.5, b - nrm * 0.7, a - nrm * 0.4]), SCRATCH_GREY)
				i += 3
		else:
			# locked: the line the rats will dig, barely there
			var i := 0
			while i + 1 < pts.size():
				var a := pts[i]
				var b := pts[i + 1]
				var nrm := (b - a).normalized().orthogonal()
				t.draw_colored_polygon(PackedVector2Array([a + nrm * 0.7, b + nrm * 0.5, b - nrm * 0.6, a - nrm * 0.5]), FAINT)
				i += 4


func _draw_life() -> void:
	if not ready_art:
		return
	var began := Time.get_ticks_usec()
	var b := MenuArt.box("climb0")
	for r: Array in _rats:
		var id: String = r[0]
		var pts: PackedVector2Array = _shaft if id == "shaft" else _paths[id]
		if id != "shaft" and _dug(id) < 1.0:
			continue
		var lens: PackedFloat32Array = _lengths[id]
		var total := lens[lens.size() - 1]
		var d := float(r[1])
		var way := int(r[2])
		var along := 0.0
		if r.size() > 4:
			if d < 0.0:
				continue
			along = d
		else:
			# back and forth along the tunnel, from either end
			var m := fposmod(d, total * 2.0)
			var out := m < total
			along = m if out else total * 2.0 - m
			way = 1 if out else -1
			if int(r[2]) < 0:
				along = total - along
				way = -way
		var i := lens.bsearch(along)
		i = clampi(i, 1, pts.size() - 1)
		var u := (along - lens[i - 1]) / maxf(0.001, lens[i] - lens[i - 1])
		var p := pts[i - 1].lerp(pts[i], clampf(u, 0.0, 1.0))
		var dir := (pts[i] - pts[i - 1]).normalized() * float(way)
		var f := 0 if reduced else (step + int(r[3])) % 4
		var flip := dir.x < 0.0
		var ang := dir.angle() if not flip else (dir * -1.0).angle()
		_life.draw_set_transform(p + Vector2(0.0, 1.5), ang, Vector2(-RAT_S if flip else RAT_S, RAT_S))
		_life.draw_texture_rect(_tex["run%d" % f], Rect2(b.position - Vector2(50.0, 70.0), b.size), false)
	_life.draw_set_transform(Vector2.ZERO)
	draw_usec = Time.get_ticks_usec() - began


## A chamber's hollow: ragged, a little wider than tall, never the same twice.
func _blob(c: Vector2, r: float, salt: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		var k := 1.0 + 0.07 * sin(a * 3.0 + salt) + 0.05 * sin(a * 5.0 + salt * 1.7) + 0.03 * sin(a * 11.0 + salt)
		out.append(c + Vector2(cos(a) * r * k * 1.06, sin(a) * r * k * 0.94))
	return out


## The rim of an open hollow: a band round it, broken in two places.
func _rim(c: Vector2, r: float, w: float, salt: int, col: Color) -> void:
	var gaps := [fposmod(salt * 1.3, TAU), fposmod(salt * 1.3 + 2.6, TAU)]
	var n := 30
	var seg_in := PackedVector2Array()
	var seg_out := PackedVector2Array()
	for i in n + 1:
		var a := TAU * float(i) / float(n)
		var gap := false
		for g: float in gaps:
			if absf(angle_difference(a, g)) < 0.22:
				gap = true
		var k := 1.0 + 0.07 * sin(a * 3.0 + salt) + 0.05 * sin(a * 5.0 + salt * 1.7) + 0.03 * sin(a * 11.0 + salt)
		var dir := Vector2(cos(a) * 1.06, sin(a) * 0.94)
		var ww := w * (0.7 + 0.5 * absf(sin(a * 2.0 + salt)))
		if gap or i == n:
			if seg_in.size() >= 2:
				seg_in.reverse()
				seg_out.append_array(seg_in)
				_rooms.draw_colored_polygon(seg_out, col)
			seg_in = PackedVector2Array()
			seg_out = PackedVector2Array()
			continue
		seg_out.append(c + dir * r * k)
		seg_in.append(c + dir * (r * k - ww))


func _draw_rooms() -> void:
	if not ready_art:
		return
	var rm := _rooms
	# the Lead Rat's chamber
	var hb := Art.box("hub")
	rm.draw_texture_rect(_tex["hub"], hb, false)
	var ib := Art.box("i_health")
	var salt := 0
	for id: String in Cuts.NODES:
		salt += 3
		var n: Array = Cuts.NODES[id]
		var c := Vector2(n[0], n[1])
		var r := _rank(id)
		var top := Nest.top(id)
		var open := Nest.is_open(id)
		var price := Nest.cost(id)
		var afford := price >= 0 and wallet >= price
		var s := 1.0
		if _anim.has(id) and not reduced:
			var j := step - int(_anim[id][0]) - (DIG if bool(_anim[id][1]) else 0)
			if j >= 0 and j < JOLT.size():
				s = JOLT[j]
		if _refused.has(id) and step - int(_refused[id]) <= 3 and not reduced:
			c.x += [3.0, -3.0, 2.0, -1.0][step - int(_refused[id])]
		var R := Cuts.NODE_R * s
		var lit := _lit(id)
		var dim := 3
		if lit > 0.0:
			# dug out and lit: the hollow in bone, its floor shadowed by the knife
			var hollow := _blob(c, R * (0.45 + 0.55 * lit), salt)
			rm.draw_colored_polygon(hollow, MenuArt.BONE_COLOR)
			for k in 2:
				var y := c.y + R * (0.6 + 0.17 * k)
				var half_w := sqrt(maxf(0.0, 1.0 - pow((y - c.y) / (R * 0.94), 2.0))) * R * 0.72
				if half_w > 4.0:
					var x0 := c.x - half_w + 2.0 + 3.0 * sin(salt + k)
					var x1 := c.x + half_w - 2.0
					var th := 1.0 + 0.7 * k
					rm.draw_colored_polygon(PackedVector2Array([Vector2(x0, y), Vector2(lerpf(x0, x1, 0.4), y - th * 0.6), Vector2(x1, y - th * 0.2), Vector2(x1 - 3.0, y + th), Vector2(x0 + 4.0, y + th * 0.7)]), MenuArt.INK_COLOR)
			dim = 0 if lit >= 1.0 else 1
		elif open and _scratched(id) >= 1.0:
			rm.draw_colored_polygon(_blob(c, R, salt), MenuArt.INK_COLOR)
			_rim(c, R, 3.4, salt, MenuArt.BONE_COLOR if afford else SCRATCH_GREY)
			dim = 1 if afford else 2
		var key := _icon(id)
		var isz := ICON_S * s * (0.86 if dim == 3 else 1.0)
		rm.draw_set_transform(c - Vector2(50.0, 50.0) * isz + Vector2(0.0, -2.0), 0.0, Vector2(isz, isz))
		rm.draw_texture_rect(_tex["%s@%d" % [key, dim]], ib, false)
		rm.draw_set_transform(Vector2.ZERO)
		# the ranks: a tally cut for each, red when held; the next one blinks in bone
		# when the Bones will pay for it
		if open or r > 0:
			for i in top:
				var tx := c.x - float(top - 1) * 6.0 + float(i) * 12.0 + (0.8 if i % 2 == 0 else -0.6)
				var ty := c.y + Cuts.NODE_R + 7.0
				var col := TALLY_OFF
				if i < r:
					col = MenuArt.RED_COLOR
				elif i == r and afford and (reduced or (step / 6) % 2 == 0):
					col = MenuArt.BONE_COLOR
				rm.draw_colored_polygon(PackedVector2Array([Vector2(tx - 1.8, ty), Vector2(tx + 2.2, ty - 0.6), Vector2(tx + 1.0, ty + 13.0), Vector2(tx - 1.6, ty + 12.4)]), col)
		# the claw at the chamber in focus
		if id == _focus:
			var at := c + Vector2(-R - 22.0, -R - 2.0)
			for j in 3:
				var a := at + Vector2(j * 6.5, j * 1.4)
				var b := a + Vector2(12.0, 17.0)
				var nrm := (b - a).normalized().orthogonal() * (1.8 - j * 0.3)
				rm.draw_colored_polygon(PackedVector2Array([a - nrm * 0.3, a + nrm, b]), MenuArt.RED_COLOR)


## The icon a chamber shows: weapons and forms show the next rank's (the last when full).
func _icon(id: String) -> String:
	if id == "weapons" or id == "forms":
		return "i_%s%d" % [id, mini(_rank(id), Nest.top(id) - 1)]
	return "i_" + id


## The mark beside the Bones held (nest.gd's words).
func draw_bone_mark(on: CanvasItem, at: Vector2, s: float, tint := Color(1, 1, 1, 1)) -> void:
	if not _tex.has("bonemark"):
		return
	var b := Art.box("i_bonemark")
	on.draw_set_transform(at - Vector2(50.0, 50.0) * s, 0.0, Vector2(s, s))
	on.draw_texture_rect(_tex["bonemark"], b, false, tint)
	on.draw_set_transform(Vector2.ZERO)
