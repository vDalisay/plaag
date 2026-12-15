## The Nest's picture (nest.gd lays the words over it): the rats' warren under the
## street in section, grown as a skill tree. The street lies along the top; a shaft
## runs down to the Lead Rat's chamber; from it five branches of tunnels (left to
## right the Larder, the Brood, the Throne, the Bone Heap, the Ossuary) run down to
## the chambers, one a stat boost, each with the icon of what it gives.
##
## At a glance:
##   bought     the chamber is dug out (bone), its icon black in it, red tallies
##              under it for the ranks held; the tunnel to it is dug (bone)
##   buyable    a dark hollow ringed in bone, its icon carved in bone; the tunnel
##              to it scratched out, waiting to be dug
##   too dear   the same ringed in grey, its icon grey
##   locked     no hollow yet: the icon a shape in the earth, the tunnel a faint line
##   in focus   it lifts, its edge cuts brighter, its icon a tone up, and the way to it
##              from the hub shows (the claw beside it, the words on the left)
## Rats run the dug tunnels at 12 drawings a second, more on the more bought. A first
## rank: three rats dig the tunnel open from the parent chamber in eight drawings,
## the earth over the chamber cracks, breaks and is thrown off, the icon settles and
## the tally is cut, then the tunnels it opens are scratched (about 1.4 s). A later
## rank: a run of rats into the chamber and a jolt. Nothing here holds input. Reduced
## motion cuts straight to the end and holds every drawing still.
##
## Page units: 720 to the screen's height, x = 0 at its middle (half = 360 * w / h).
## The tree (nest_cuts.gd) is laid in tree units, zoomed into a clipped room right of
## the words and panned within the warren's bounds.
extends Node2D

const Art := preload("res://scripts/ui/nest/nest_art.gd")
const Cuts := preload("res://scripts/ui/nest/nest_cuts.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

signal shown
signal panned

const STEP := 1.0 / 12.0
## The words' room left of the tree, in page units, and their margin.
const WORDS := 400.0
const MARGIN := 72.0
## Tree zoom relative to its old 1920x1080 fit (~1.8x). Kept constant in 720-tall
## page units so wider screens (3440x1440) keep the same chamber size and reveal more.
const ZOOM := 1.8
## Reference 16:9 page width for the old fit scale.
const REF_WIDTH := 1280.0
## Margin past the ground art bounds when panning, in tree units.
const PAN_MARGIN := 32.0
const PAN_MARGIN_BOTTOM := 24.0
## Breathing room round a focused chamber when gliding to keep it in view (tree units).
const VIEW_PAD := 36.0
## Duration of a focus, wheel or purchase glide (seconds); instant in reduced motion.
const GLIDE_TIME := 0.20
## The first rank of a boost: three rats cut the tunnel open from the parent chamber,
## so much of it at each drawing (DIG_F); then the earth over the chamber breaks away
## over OPEN drawings (cracks, chunks, the chunks thrown and falling) while the icon
## settles over POP; then the chamber's own tunnels are scratched out over SCRATCH.
const DIG_F := [0.08, 0.2, 0.34, 0.48, 0.62, 0.76, 0.9, 1.0]
const OPEN := 6
const POP := [1.18, 0.94, 1.02, 1.0]
const SCRATCH := 3
## The earth's chunks over the opening's drawings: thrown out (chamber radii), dropped
## (units) and shrunk.
const CHUNK_OUT := [0.0, 0.0, 0.34, 0.72, 1.08]
const CHUNK_DROP := [0.0, 0.0, 2.0, 7.0, 15.0]
const CHUNK_S := [1.0, 1.0, 0.8, 0.54, 0.3]
## A later rank: a run of rats down the dug tunnel over RUN drawings, then the chamber jolts.
const RUN := 5
const JOLT := [1.16, 0.95, 1.0]
## A chamber in focus lifts over these drawings and holds.
const LIFT := [1.04, 1.08]
## The icon's scale in its chamber (its box is 120 units).
const ICON_S := 0.5
## Rats: their size (100 units rump to nose), where their middle sits on the tunnel
## line, and their pace, units a drawing.
const RAT_S := 0.19
const RAT_AT := Vector2(-50.0, 10.0)
const PACE := 3.4
## The ground's print is held at this many pixels a tree unit at most (3440x1440 is 3.5).
const GROUND_PX := 4.2
const DIM_BONE := Color("#a8977a")
const SCRATCH_GREY := Color("#6b6157")
const FAINT := Color("#57493b")
const TALLY_OFF := Color("#796b57")

var half := 640.0
var fx0 := -240.0          # the tree's room starts here on the page
var room_w := 880.0        # width of the tree's clipped room in page units
var wx := -568.0           # where the words start
var reduced := false
var step := 0
var ready_art := false
var wallet := 0
var draw_usec := 0
var words: Node2D
var cam := Vector2.ZERO        # tree point at the middle of the clipped room
var cam_target := Vector2.ZERO # target tree point for the active glide
## The film's lens over the game's zoom (1.0 in play): the whole warren, or one tunnel close.
var view_zoom := 1.0

var _clip: Control         # clips the panned tree cleanly at fx0..half
var _tree: Node2D          # the tree's frame inside _clip: tree units to room units
var _ground: Node2D
var _tunnels: Node2D
var _life: Node2D
var _rooms: Node2D
var _acc := 0.0
const UPLOADS := 5
var _tex := {}
var _pending := {}
var _baking := false
var _baked_ps := 0.0
var _shown := false
var _fade := 0.0
var _focus := ""
var _focus_at := -100      # the drawing the focus came to it
var _cam_ready := false
var _glide_from := Vector2.ZERO
var _glide_t := 1.0
var _anim := {}            # id -> [step bought, first rank?]
var _refused := {}         # id -> step
var _lengths := {}         # id -> PackedFloat32Array of arc length at each point
var _rats: Array = []      # [path id, offset, way (1, -1), phase]
var _paths := {}           # id -> PackedVector2Array, the tunnel to it
var _shaft := PackedVector2Array()


func _ready() -> void:
	_clip = Control.new()
	_clip.name = "TreeRoom"
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clip)
	_tree = Node2D.new()
	_tree.name = "Tree"
	_clip.add_child(_tree)
	_ground = _layer(_tree, "Ground", _draw_ground)
	_tunnels = _layer(_tree, "Tunnels", _draw_tunnels)
	_life = _layer(_tree, "Life", _draw_life)
	_rooms = _layer(_tree, "Rooms", _draw_rooms)
	words = _layer(self, "Words", Callable())
	for n: CanvasItem in [_clip, words]:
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


## Fixed tree-to-page scale so every resolution keeps the same chamber size in page units.
func expected_scale() -> float:
	return ((REF_WIDTH - WORDS - 24.0) / Cuts.TW) * ZOOM


func tree_scale() -> float:
	return _tree.scale.x if _tree != null else expected_scale()


## Lays the picture out for a page `w` units wide and prints it.
func layout(w: float) -> void:
	half = w * 0.5
	wx = -half + MARGIN
	fx0 = -half + WORDS
	room_w = maxf(64.0, half - fx0)
	_clip.position = Vector2(fx0, 0.0)
	_clip.size = Vector2(room_w, 720.0)
	var s := expected_scale() * view_zoom
	_tree.scale = Vector2(s, s)
	if not _cam_ready:
		_cam_ready = true
		cam = _clamp_cam(Cuts.HUB)
		cam_target = cam
		_glide_from = cam
		_glide_t = 1.0
	else:
		cam = _clamp_cam(cam)
		cam_target = _clamp_cam(cam_target)
		_glide_from = _clamp_cam(_glide_from)
	_apply_tree_transform()
	_bake()


## Scrollable bounds in tree units: ground art [-500..500, 0..720] plus a small margin.
## Top y = 0 already holds ~20 tree units above the cobbles so the street and shaft down
## to the Lead Rat's chamber are always reachable.
func bounds_rect() -> Rect2:
	var gb := Art.box("ground")
	return Rect2(
		gb.position.x - PAN_MARGIN,
		gb.position.y,
		gb.size.x + PAN_MARGIN * 2.0,
		gb.size.y + PAN_MARGIN_BOTTOM)


func _view_half() -> Vector2:
	var s := maxf(0.01, tree_scale())
	return Vector2(room_w * 0.5, 360.0) / s


## Currently visible rectangle in tree units.
func view_rect() -> Rect2:
	var vh := _view_half()
	return Rect2(cam - vh, vh * 2.0)


## The tree's clipped room in page units.
func room_rect() -> Rect2:
	return Rect2(fx0, 0.0, room_w, 720.0)


func _clamp_cam(p: Vector2) -> Vector2:
	var b := bounds_rect()
	var vh := _view_half()
	var x0 := b.position.x + vh.x
	var x1 := b.end.x - vh.x
	var y0 := b.position.y + vh.y
	var y1 := b.end.y - vh.y
	var cx := (b.position.x + b.end.x) * 0.5 if x0 > x1 else clampf(p.x, x0, x1)
	var cy := (b.position.y + b.end.y) * 0.5 if y0 > y1 else clampf(p.y, y0, y1)
	return Vector2(cx, cy)


func _apply_tree_transform() -> void:
	var s := tree_scale()
	_tree.position = Vector2(room_w * 0.5, 360.0) - cam * s
	panned.emit()


func tree_to_page(p: Vector2) -> Vector2:
	return _clip.position + _tree.position + p * _tree.scale


func page_to_tree(p: Vector2) -> Vector2:
	return (p - _clip.position - _tree.position) / _tree.scale


## An upgrade's chamber on the page (panned and zoomed, for nest.gd's buttons).
func slot_rect(id: String) -> Rect2:
	var n: Array = Cuts.NODES[id]
	var r := Cuts.NODE_R + 6.0
	var c := tree_to_page(Vector2(float(n[0]), float(n[1])))
	var s := _tree.scale.x
	return Rect2(c - Vector2(r, r) * s, Vector2(r, r) * 2.0 * s)


## Reference chamber centre in the unpanned fit layout (keeps keyboard focus
## neighbours between chambers and Play/Back invariant while panning).
func fit_slot_center(id: String) -> Vector2:
	var n: Array = Cuts.NODES[id]
	var fit_room := maxf(64.0, half - 24.0 - fx0)
	var fit_s := minf(1.0, fit_room / Cuts.TW)
	var fit_pos := Vector2(fx0 + fit_room * 0.5, (720.0 - 720.0 * fit_s) * 0.5)
	return fit_pos + Vector2(float(n[0]), float(n[1])) * fit_s


## Direct pan (mouse drag, gamepad right stick, keyboard pan): cancels any glide.
func pan_by(tree_delta: Vector2) -> void:
	if tree_delta == Vector2.ZERO:
		return
	cam = _clamp_cam(cam + tree_delta)
	cam_target = cam
	_glide_from = cam
	_glide_t = 1.0
	_apply_tree_transform()


## Incremental pan (mouse wheel): short glide, or instant jump in reduced motion.
func nudge_pan(tree_delta: Vector2) -> void:
	if tree_delta == Vector2.ZERO:
		return
	glide_to(cam_target + tree_delta, false)


func glide_to(target: Vector2, instant := false) -> void:
	var clamped := _clamp_cam(target)
	if instant or reduced or cam.distance_squared_to(clamped) < 0.25:
		cam = clamped
		cam_target = clamped
		_glide_from = clamped
		_glide_t = 1.0
		_apply_tree_transform()
		return
	_glide_from = cam
	cam_target = clamped
	_glide_t = 0.0


func center_on_hub(instant := false) -> void:
	glide_to(Cuts.HUB, instant)


func center_on_chamber(id: String, instant := false) -> void:
	if not Cuts.NODES.has(id):
		return
	var n: Array = Cuts.NODES[id]
	glide_to(Vector2(float(n[0]), float(n[1])), instant)


## Glides just enough to keep chamber `id` (with its claw and rank tallies) in view.
func ensure_visible(id: String, instant := false) -> void:
	if not Cuts.NODES.has(id):
		return
	var n: Array = Cuts.NODES[id]
	var c := Vector2(float(n[0]), float(n[1]))
	var vh := _view_half()
	var t := cam_target
	var need_left := c.x - (Cuts.NODE_R + 26.0 + VIEW_PAD)
	var need_right := c.x + (Cuts.NODE_R + 12.0 + VIEW_PAD)
	var need_top := c.y - (Cuts.NODE_R + 12.0 + VIEW_PAD)
	var need_bottom := c.y + (Cuts.NODE_R + 24.0 + VIEW_PAD)
	if need_left < t.x - vh.x:
		t.x = need_left + vh.x
	elif need_right > t.x + vh.x:
		t.x = need_right - vh.x
	if need_top < t.y - vh.y:
		t.y = need_top + vh.y
	elif need_bottom > t.y + vh.y:
		t.y = need_bottom - vh.y
	glide_to(t, instant)


## Centres the purchased chamber so its dig and opening (or run and jolt) play in view.
func frame_purchase(id: String, instant := false) -> void:
	center_on_chamber(id, instant)


func is_gliding() -> bool:
	return _glide_t < 1.0


func is_in_view(tree_pt: Vector2, pad := 0.0) -> bool:
	var vr := view_rect()
	if pad > 0.0:
		vr = vr.grow(-pad)
	return vr.has_point(tree_pt)


## The chamber in focus (hovered or reached by keys or pad): it lifts, its edge
## brightens and the way to it from the hub shows.
func light(id: String) -> void:
	if id != _focus:
		_focus_at = step
	_focus = id
	_tunnels.queue_redraw()
	_rooms.queue_redraw()


func refused(id: String) -> void:
	_refused[id] = step
	_rooms.queue_redraw()


## A rank of `id` was bought (rank index `r`, for `price`). The first: the rats dig
## the way in and the chamber breaks open. A later one: the rats run in, it jolts.
func bought(id: String, r: int, _price: int) -> void:
	_anim[id] = [step, r == 0]
	_place_rats()
	_tunnels.queue_redraw()
	_life.queue_redraw()
	_rooms.queue_redraw()


# ---------------------------------------------------------------------- printing
func _bake() -> void:
	if _baking:
		return
	var ps := Woodcut.pixel_scale(self) * _tree.scale.x
	if ready_art and absf(ps - _baked_ps) < _baked_ps * 0.1:
		return
	if DisplayServer.get_name() == "headless":
		return   # nothing sees it, and its SVG workers never finish there (quitting waits on them)
	_baking = true
	# The ground is the size of the warren: past GROUND_PX a unit it only costs memory.
	var jobs: Array = [["proof_ground", "proof_ground", Woodcut.pixel_scale(self) * 1.15, 0, true], ["ground", "ground", minf(ps, GROUND_PX), 0, true], ["hub", "hub", ps * 1.2, 0, true], ["bonemark", "i_bonemark", Woodcut.pixel_scale(self) * 0.4, 0, true]]
	for id: String in Cuts.NODES:
		var icon := "i_" + id
		for d in 4:
			jobs.append(["%s@%d" % [icon, d], icon, maxf(ps * ICON_S * 1.4, Woodcut.pixel_scale(self) * 1.20) if d == 0 else ps * ICON_S * 1.4, d, true])
	# the tunnel rats: four drawings of the gallop, two of the dig
	for k in 4:
		jobs.append(["run%d" % k, "trun%d" % k, ps * RAT_S * 2.0, 0, true])
	for k in 2:
		jobs.append(["dig%d" % k, "tdig%d" % k, ps * RAT_S * 2.0, 0, true])
	var images := {}
	var lock := Mutex.new()
	var work := func(i: int) -> void:
		var j: Array = jobs[i]
		var img: Image = Art.image(j[1], j[2], j[3], j[4])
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
	# Stage the first page in batches, leaving the previous size intact on
	# resize. Other tones can follow during the fade. A change of focus,
	# purchase or animation can always ask for the exact tone immediately.
	var first: Array[String] = []
	for j: Array in jobs:
		if "@" not in j[0]:
			first.append(j[0])
	for id: String in Cuts.NODES:
		var price := Nest.cost(id)
		var dim := _icon_dim(_rank(id), _opening(id), Nest.is_open(id) and _scratched(id) >= 1.0,
			price >= 0 and wallet >= price, id == _focus)
		first.append("i_%s@%d" % [id, dim])
	var staged := {}
	for i in first.size():
		if i > 0 and i % UPLOADS == 0:
			await tree.process_frame
			if not is_inside_tree():
				return
		var key := first[i]
		staged[key] = ImageTexture.create_from_image(images[key])
		images.erase(key)
	_tex = staged
	_pending = images
	_baked_ps = ps
	_baking = false
	ready_art = true
	for n: CanvasItem in [_ground, _tunnels, _life, _rooms, words]:
		n.queue_redraw()
	if not _shown:
		_shown = true
		shown.emit()
	while not _pending.is_empty():
		await tree.process_frame
		if not is_inside_tree() or not is_same(_pending, images):
			return
		var keys := _pending.keys()
		for i in mini(UPLOADS, keys.size()):
			_texture(keys[i])


func _texture(key: String) -> Texture2D:
	if _pending.has(key):
		_tex[key] = ImageTexture.create_from_image(_pending[key])
		_pending.erase(key)
	return _tex.get(key)


func _icon_dim(rank_held: int, opening: int, available: bool, afford: bool, hover: bool) -> int:
	if rank_held > 0 and opening >= 1:
		return 0
	if rank_held > 0 or available:
		return 0 if hover else (1 if rank_held > 0 or afford else 2)
	return 1 if hover else 3


# ---------------------------------------------------------------------- time
func _process(delta: float) -> void:
	if _glide_t < 1.0:
		_glide_t = minf(1.0, _glide_t + delta / GLIDE_TIME)
		var e := 1.0 - pow(1.0 - _glide_t, 3.0)
		cam = _glide_from.lerp(cam_target, e)
		_apply_tree_transform()
	if not ready_art:
		return
	_acc += delta
	if _acc < STEP:
		return
	_acc = fmod(_acc, STEP)
	step += 1
	if reduced:
		return
	for r: Array in _rats:
		r[1] = float(r[1]) + PACE
	_life.queue_redraw()
	var busy := step - _focus_at <= LIFT.size()
	for id: String in _anim:
		if step - int(_anim[id][0]) <= _anim_len(id) + 1:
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
	for n: CanvasItem in [_clip, words]:
		n.modulate.a = v


# ---------------------------------------------------------------------- the state
func _rank(id: String) -> int:
	return Nest.rank(id)


## How many drawings a purchase of `id` plays: a first rank's dig, opening and
## scratching, or a later rank's run and jolt.
func _anim_len(id: String) -> int:
	return DIG_F.size() + OPEN + SCRATCH if bool(_anim[id][1]) else RUN + JOLT.size()


## Drawings since `id` was bought, or -1 when nothing of its purchase is playing
## (and always in reduced motion, which cuts straight to the end).
func _since(id: String) -> int:
	if reduced or not _anim.has(id):
		return -1
	var j := step - int(_anim[id][0])
	return j if j <= _anim_len(id) + 1 else -1


func _first(id: String) -> bool:
	return _anim.has(id) and bool(_anim[id][1])


## How far the tunnel to `id` is dug, 0..1: a first rank cuts it open in DIG_F's steps.
func _dug(id: String) -> float:
	if _rank(id) < 1:
		return 0.0
	var j := _since(id)
	if j < 0 or not _first(id) or j >= DIG_F.size():
		return 1.0
	return float(DIG_F[j])


## Where the chamber's opening is: -1 while the way in is dug, 0..OPEN-1 the drawings
## of the earth breaking away, OPEN once it is open.
func _opening(id: String) -> int:
	if _rank(id) < 1:
		return -1
	var j := _since(id)
	if j < 0 or not _first(id):
		return OPEN
	return clampi(j - DIG_F.size(), -1, OPEN)


## How far a tunnel opened by its parent's first rank is scratched, 0..1.
func _scratched(id: String) -> float:
	var p := Nest.parent(id)
	if p == "":
		return 1.0
	var j := _since(p)
	if j < 0 or not _first(p):
		return 1.0
	return clampf(float(j - DIG_F.size() - OPEN + 1) / float(SCRATCH), 0.0, 1.0)


## The chambers from `id` back up to the hub: the way to it.
func _route(id: String) -> Dictionary:
	var out := {}
	var at := id
	var guard := 0
	while at != "" and Cuts.NODES.has(at) and guard < 12:
		out[at] = true
		at = Nest.parent(at)
		guard += 1
	return out


func _place_rats() -> void:
	_rats = []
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
	# the way from the hub to the chamber in focus shows: dug tunnels on it wider and
	# flecked at their lips, scratched ones cut in bone, locked ones in grey
	var way := _route(_focus) if _focus != "" else {}
	var salt := 0
	for id: String in _paths:
		salt += 1
		var pts: PackedVector2Array = _paths[id]
		var on := way.has(id)
		var dug := _dug(id)
		var from := 0.0
		if dug > 0.0:
			var w := 11.0 if on else 7.5
			t.draw_colored_polygon(_channel(pts, dug, w, salt), MenuArt.BONE_COLOR)
			if dug >= 1.0:
				# chips in the floor
				for i in range(3, pts.size() - 3, 5):
					var p := pts[i] + Vector2(sin(i * 3.1 + salt) * 1.6, 1.6)
					t.draw_colored_polygon(PackedVector2Array([p + Vector2(-2.2, 0.0), p + Vector2(1.6, -0.9), p + Vector2(2.4, 0.6)]), MenuArt.INK_COLOR)
				if on:
					_flecks(pts, w, salt)
				continue
			from = dug
		if Nest.is_open(id) or dug > 0.0:
			# scratched out: knife marks along the way, waiting to be dug
			_marks(pts, from, _scratched(id), 3, 2, MenuArt.BONE_COLOR if on else SCRATCH_GREY, 2.1 if on else 1.1)
		else:
			# locked: the line the rats will dig, barely there
			_marks(pts, 0.0, 1.0, 3 if on else 4, 1, DIM_BONE if on else FAINT, 1.7 if on else 0.9)


## Knife marks along `pts` from share `f0` to `f1`: each `span` points long, one every `every`.
func _marks(pts: PackedVector2Array, f0: float, f1: float, every: int, span: int, col: Color, w: float) -> void:
	var n := pts.size()
	var i := int(f0 * float(n - 1))
	var last := int(f1 * float(n - 1))
	while i + span <= last:
		var a := pts[i]
		var b := pts[mini(i + span, n - 1)]
		var nrm := (b - a).normalized().orthogonal()
		_tunnels.draw_colored_polygon(PackedVector2Array([a + nrm * w * 1.15, b + nrm * w * 0.65, b - nrm * w * 0.9, a - nrm * w * 0.55]), col)
		i += every


## Bone flecks lifted off the lips of a dug tunnel, now one side, now the other.
func _flecks(pts: PackedVector2Array, w: float, salt: int) -> void:
	var n := pts.size()
	var k := 0
	for i in range(2, n - 3, 3):
		var a := pts[i]
		var b := pts[i + 2]
		var nrm := (b - a).normalized().orthogonal() * (1.0 if k % 2 == 0 else -1.0)
		var off := w * 0.5 + 2.4 + 0.8 * sin(float(i + salt))
		var l := 0.7 + 0.3 * absf(sin(float(i * 2 + salt)))
		var p := a + nrm * off
		var q := a.lerp(b, l) + nrm * (off + 0.6)
		_tunnels.draw_colored_polygon(PackedVector2Array([p + nrm * 0.9, q, p - nrm * 0.9]), MenuArt.BONE_COLOR)
		k += 1


func _draw_life() -> void:
	if not ready_art:
		return
	var began := Time.get_ticks_usec()
	for r: Array in _rats:
		var id: String = r[0]
		if id != "shaft" and _dug(id) < 1.0:
			continue
		# back and forth along the tunnel, from either end
		var total := _len(id)
		var m := fposmod(float(r[1]), total * 2.0)
		var out := m < total
		var along := m if out else total * 2.0 - m
		var way := 1 if out else -1
		if int(r[2]) < 0:
			along = total - along
			way = -way
		var f := 0 if reduced else (step + int(r[3])) % 4
		_rat_at(id, along, way, "run%d" % f)
	# the rats at work after a purchase
	for id: String in _anim:
		var j := _since(id)
		if j < 0:
			continue
		var total := _len(id)
		if _first(id):
			# three rats at the face, the first digging, the earth flung back past them
			if j >= DIG_F.size():
				continue
			var front := float(DIG_F[j]) * total
			for k in 3:
				var along := front - 4.0 - float(k) * 13.0
				if along > 0.0:
					_rat_at(id, along, 1, ("dig%d" % ((j + k) % 2)) if k == 0 else ("run%d" % ((j + k * 2) % 4)))
			_chips(id, front, j)
		elif j < RUN:
			# a later rank: a run of rats sprinting in
			for k in 3:
				var along := total * float(j + 1) / float(RUN) - float(k) * 15.0
				if along > 0.0:
					_rat_at(id, minf(along, total - 4.0), 1, "run%d" % ((j + k) % 4))
	_life.draw_set_transform(Vector2.ZERO)
	draw_usec = Time.get_ticks_usec() - began


## Where the first rat on tunnel `id` will be a few drawings on (the film looks at it close).
func rat_spot(id: String) -> Vector2:
	for r: Array in _rats:
		if str(r[0]) != id:
			continue
		var total := _len(id)
		var m := fposmod(float(r[1]) + PACE * 3.0, total * 2.0)
		var along := m if m < total else total * 2.0 - m
		if int(r[2]) < 0:
			along = total - along
		var at: Array = _on_path(id, along)
		return at[0]
	return Cuts.HUB


## The point `along` units down tunnel `id` (or the shaft) and the way it runs there.
func _on_path(id: String, along: float) -> Array:
	var pts: PackedVector2Array = _shaft if id == "shaft" else _paths[id]
	var lens: PackedFloat32Array = _lengths[id]
	var i := clampi(lens.bsearch(along), 1, pts.size() - 1)
	var u := (along - lens[i - 1]) / maxf(0.001, lens[i] - lens[i - 1])
	return [pts[i - 1].lerp(pts[i], clampf(u, 0.0, 1.0)), (pts[i] - pts[i - 1]).normalized()]


## Draws one tunnel rat (trun0-3 or tdig0-1, 100 units rump to nose, scaled by RAT_S)
## `along` units down tunnel `id`, facing in (`way` 1) or out (-1).
func _rat_at(id: String, along: float, way: int, key: String) -> void:
	var at: Array = _on_path(id, along)
	var p: Vector2 = at[0]
	var dir: Vector2 = at[1]
	dir *= float(way)
	var flip := dir.x < 0.0
	var ang := dir.angle() if not flip else (dir * -1.0).angle()
	var b := Art.box("trun0")
	_life.draw_set_transform(p, ang, Vector2(-RAT_S if flip else RAT_S, RAT_S))
	_life.draw_texture_rect(_tex[key], Rect2(b.position + RAT_AT, b.size), false)


## Earth flung back from the digging face: black crumbs over the dug floor, bone ones
## over the dark earth, never in the same places twice.
func _chips(id: String, front: float, j: int) -> void:
	var at: Array = _on_path(id, front)
	var p: Vector2 = at[0]
	var dir: Vector2 = at[1]
	var nrm := dir.orthogonal()
	if nrm.y > 0.0:
		nrm = -nrm
	_life.draw_set_transform(Vector2.ZERO)
	for k in 6:
		var h := float(j * 7 + k * 13 + id.length())
		var back := 2.0 + float(k) * 3.0 + 2.0 * sin(h)
		var up := (2.5 + 6.0 * absf(sin(h * 1.7))) * (1.0 if k % 3 != 2 else -0.7)
		var q := p - dir * back + nrm * up
		var r := 1.9 + 1.4 * absf(sin(h * 2.3))
		var a := h * 0.9
		var tri := PackedVector2Array([q + Vector2(cos(a), sin(a)) * r, q + Vector2(cos(a + 2.3), sin(a + 2.3)) * r * 0.8, q + Vector2(cos(a + 4.1), sin(a + 4.1)) * r * 0.9])
		_life.draw_colored_polygon(tri, MenuArt.BONE_COLOR if absf(up) > 3.4 else MenuArt.INK_COLOR)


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
	var ib := Art.box("i_might")
	var lift_k := LIFT.size() - 1 if reduced else clampi(step - _focus_at, 0, LIFT.size() - 1)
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
		var hover := id == _focus
		var o := _opening(id)
		var j := _since(id)
		var first := _first(id)
		var s := 1.0
		if j >= RUN and not first and j - RUN < JOLT.size():
			s = float(JOLT[j - RUN])
		elif o == 0:
			s = 1.05
		if _refused.has(id) and step - int(_refused[id]) <= 3 and not reduced:
			c.x += [3.0, -3.0, 2.0, -1.0][step - int(_refused[id])]
		if hover:
			# in focus it lifts, a drawing at a time, and holds
			s *= float(LIFT[lift_k])
			c.y -= 1.2 * float(lift_k + 1)
		var R := Cuts.NODE_R * s
		var available := open and _scratched(id) >= 1.0
		var dim := _icon_dim(r, o, available, afford, hover)
		if r > 0 and o >= 1:
			# dug out: the hollow in bone, its floor shadowed by the knife
			rm.draw_colored_polygon(_blob(c, R, salt), MenuArt.BONE_COLOR)
			for k in 2:
				var y := c.y + R * (0.6 + 0.17 * k)
				var half_w := sqrt(maxf(0.0, 1.0 - pow((y - c.y) / (R * 0.94), 2.0))) * R * 0.72
				if half_w > 4.0:
					var x0 := c.x - half_w + 2.0 + 3.0 * sin(salt + k)
					var x1 := c.x + half_w - 2.0
					var th := 1.0 + 0.7 * k
					rm.draw_colored_polygon(PackedVector2Array([Vector2(x0, y), Vector2(lerpf(x0, x1, 0.4), y - th * 0.6), Vector2(x1, y - th * 0.2), Vector2(x1 - 3.0, y + th), Vector2(x0 + 4.0, y + th * 0.7)]), MenuArt.INK_COLOR)
			if hover:
				# its knife edge: a broken bone ring cut round the hollow
				_rim(c, R + 5.5, 2.2, salt + 5, MenuArt.BONE_COLOR)
		elif r > 0 or available:
			# waiting (or being dug to): a dark hollow ringed in bone, in grey when too dear;
			# in focus the ring cuts wider, the grey goes to bone, the icon a tone up
			var lit := r > 0 or afford
			rm.draw_colored_polygon(_blob(c, R, salt), MenuArt.INK_COLOR)
			var col := MenuArt.BONE_COLOR if lit else (DIM_BONE if hover else SCRATCH_GREY)
			_rim(c, R, 5.0 if hover and lit else 3.4, salt, col)
		elif hover:
			# Revealed by focus, still undug. Keep the route and rim broken.
			rm.draw_colored_polygon(_blob(c, R, salt), MenuArt.INK_COLOR)
			_rim(c, R, 2.0, salt + 5, DIM_BONE)
		var key := "i_" + id
		var isz := ICON_S * s * (0.86 if dim == 3 else 1.0)
		if o >= 2 and o < OPEN:
			isz *= float(POP[o - 2])
		rm.draw_set_transform(c - Vector2(50.0, 50.0) * isz + Vector2(0.0, -2.0), 0.0, Vector2(isz, isz))
		rm.draw_texture_rect(_texture("%s@%d" % [key, dim]), ib, false)
		rm.draw_set_transform(Vector2.ZERO)
		if o == 0:
			_cracks(c, R, salt)
		elif o >= 1 and o < OPEN - 1:
			_chunks(c, R, salt, o)
		# the ranks: a tally cut for each, red when held; the next one blinks in bone
		# when the Bones will pay for it; the one just bought cut long
		var fresh := (first and o >= OPEN - 2 and o < OPEN) or (not first and j >= RUN and j < RUN + 2)
		if open or r > 0:
			for i in top:
				var tx := c.x - float(top - 1) * 6.0 + float(i) * 12.0 + (0.8 if i % 2 == 0 else -0.6)
				var ty := c.y + Cuts.NODE_R + 7.0
				var col := TALLY_OFF
				var lh := 13.0
				if i < r:
					col = MenuArt.RED_COLOR
					if fresh and i == r - 1:
						ty -= 2.0
						lh = 17.0
				elif i == r and afford and (reduced or (step / 6) % 2 == 0):
					col = MenuArt.BONE_COLOR
				rm.draw_colored_polygon(PackedVector2Array([Vector2(tx - 1.8, ty), Vector2(tx + 2.2, ty - 0.6), Vector2(tx + 1.0, ty + lh), Vector2(tx - 1.6, ty + lh - 0.6)]), col)
		# the claw at the chamber in focus
		if hover:
			# Pale chips point inwards even on hatching or a red tally.
			var tip := c + Vector2(R + 2.0, -2.0)
			var arrow := PackedVector2Array([tip, tip + Vector2(15, -8), tip + Vector2(12, -2), tip + Vector2(18, 5)])
			rm.draw_colored_polygon(arrow, MenuArt.BONE_COLOR)
			rm.draw_colored_polygon(PackedVector2Array([tip + Vector2(4, 0), tip + Vector2(18, -8), tip + Vector2(13, -2)]), MenuArt.RED_COLOR)
			var at := c + Vector2(-R - 22.0, -R - 2.0)
			for q in 3:
				var a := at + Vector2(q * 6.5, q * 1.4)
				var b := a + Vector2(12.0, 17.0)
				var nrm := (b - a).normalized().orthogonal() * (1.8 - q * 0.3)
				rm.draw_colored_polygon(PackedVector2Array([a - nrm * 0.3, a + nrm, b]), MenuArt.RED_COLOR)


## A new chamber's first opening drawing: the earth over it cracks, bone splitting out
## from the middle.
func _cracks(c: Vector2, R: float, salt: int) -> void:
	for k in 5:
		var a := float(k) * TAU / 5.0 + 0.4 * sin(float(salt + k))
		var d := Vector2(cos(a) * 1.06, sin(a) * 0.94)
		var nrm := d.orthogonal()
		var p0 := c + d * R * 0.1
		var p1 := c + d * R * 0.5 + nrm * R * 0.09 * sin(float(salt * 3 + k))
		var p2 := c + d * R * 0.98
		var w := 2.4 - 0.25 * float(k % 3)
		_rooms.draw_colored_polygon(PackedVector2Array([p0, p1 + nrm * w, p2, p1 - nrm * w * 0.6]), MenuArt.BONE_COLOR)


## The earth over a new chamber breaking away in five wedges between the cracks: lying
## split over the bone (drawing 1), then thrown out and falling, bone-edged over the dark.
func _chunks(c: Vector2, R: float, salt: int, o: int) -> void:
	for k in 5:
		if o >= 4 and k % 2 == 1:
			continue
		var a0 := float(k) * TAU / 5.0 + 0.4 * sin(float(salt + k)) + 0.09
		var a1 := float(k + 1) * TAU / 5.0 + 0.4 * sin(float(salt + k + 1)) - 0.09
		var mid := (a0 + a1) * 0.5
		var dir := Vector2(cos(mid), sin(mid))
		var wedge := PackedVector2Array([c + dir * R * 0.08])
		for q in 6:
			var a := lerpf(a0, a1, float(q) / 5.0)
			var kk := 1.0 + 0.07 * sin(a * 3.0 + salt) + 0.05 * sin(a * 5.0 + salt * 1.7)
			wedge.append(c + Vector2(cos(a) * 1.06, sin(a) * 0.94) * R * 0.96 * kk)
		var centre := c + dir * R * 0.55
		var off := dir * R * float(CHUNK_OUT[o]) + Vector2(0.0, float(CHUNK_DROP[o]))
		var spin := float(o - 1) * 0.35 * (1.0 if k % 2 == 0 else -1.0)
		var sc := float(CHUNK_S[o])
		var ink := PackedVector2Array()
		var edge := PackedVector2Array()
		for v: Vector2 in wedge:
			var rel := (v - centre).rotated(spin) * sc
			ink.append(centre + off + rel)
			edge.append(centre + off + rel * 1.16 + Vector2(-0.6, -0.8))
		if o >= 2:
			_rooms.draw_colored_polygon(edge, MenuArt.BONE_COLOR)
		_rooms.draw_colored_polygon(ink, MenuArt.INK_COLOR)


## Focus in the margin borrows the print prepared for the tree.
func draw_engraving(id: String, at: Vector2, height: float) -> void:
	if not ready_art:
		return
	if id == "":
		var hub := Art.box("hub")
		words.draw_set_transform(at - Cuts.HUB * 1.36, 0.0, Vector2.ONE * 1.36)
		words.draw_texture_rect(_tex["hub"], hub, false)
		words.draw_set_transform(Vector2.ZERO)
		return
	words.draw_texture_rect(_tex["proof_ground"], Rect2(at - Vector2(102, 61), Vector2(202, 122)), false)
	var key := "i_%s@0" % id
	var icon := _texture(key)
	if icon == null:
		return
	var unit := height / 100.0
	words.draw_set_transform(at - Vector2.ONE * (height * 0.5), 0.0, Vector2.ONE * unit)
	words.draw_texture_rect(icon, Art.box("i_might"), false)
	words.draw_set_transform(Vector2.ZERO)


## The mark beside the Bones held (nest.gd's words).
func draw_bone_mark(on: CanvasItem, at: Vector2, s: float, tint := Color(1, 1, 1, 1)) -> void:
	if not _tex.has("bonemark"):
		return
	var b := Art.box("i_bonemark")
	on.draw_set_transform(at - Vector2(50.0, 50.0) * s, 0.0, Vector2(s, s))
	on.draw_texture_rect(_tex["bonemark"], b, false, tint)
	on.draw_set_transform(Vector2.ZERO)
