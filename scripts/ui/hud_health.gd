## The Lead Rat's health, cut in the upper left of the page, and its figure: what every
## cut of it shares. A mark is a puppet of cut parts (health_parts.gd), each printed once
## on another thread; _pose() places them, a drawing at a time, 12 a second.
##   --health-mark=jaw|knot|flea    (jaw1|heart|ribs: the first three, health_first.gd)
extends Control

const Parts := preload("res://scripts/ui/health_parts.gd")
const SWAP := preload("res://shaders/health_swap.gdshader")
const KINDS := {"jaw": "res://scripts/ui/health_jaw.gd", "knot": "res://scripts/ui/health_knot.gd", "flea": "res://scripts/ui/health_flea.gd"}

const UNIT := 2.0 / 3.0
const FPS := 12.0
const PAD := 4.0
const RIM := 2.7
const STRUCK := 0.75            # seconds
const FALL := 0.75
## Along the blow, a drawing each.
const JOLT := [11.0, -5.0, 4.0, -2.0, 1.0]
const CRACK_OPEN := [0.70, 1.0, 1.0, 1.0, 1.0, 0.70, 0.36, 0.36]
const TIERS := [4, 8, 16, 30]
const FILL := {"k": Woodcut.INK, "b": Woodcut.BONE, "r": Woodcut.RED}

var health := 0.0
var max_health := 0.0

## Of the kind that is drawn.
var cut := {}                   # its parts
var grow := 1.0                 # the most a part is enlarged
var size_of := 0.70
var box := Vector2(236, 214)
var origin := Vector2.ZERO
var middle := Vector2(118, 107)
var reach := Vector2(90, 80)
var cracks := false

var _shown := -1.0
var _most := -1.0
var _t := 0.0
var _frame := 0
var _struck := 99.0
var _healed := 99.0
var _grown := 99.0
var _snap := 99.0
var _from := Vector2.ZERO
var _blows := 0
var _pieces: Array[Dictionary] = []
var _fresh := false
var _flash := false
var _prints := {}               # part -> [box, rim, print]; null while it is being made
var _px := 0.0
var _tasks: Array[int] = []
var _placed: Array = []
var _stood: Array = []


static func make(args: PackedStringArray) -> Control:
	var kind := "jaw"
	for arg in args:
		if arg.begins_with("--health-mark="):
			kind = arg.trim_prefix("--health-mark=")
	if kind in ["jaw1", "heart", "ribs"]:
		var first: Control = (load("res://scripts/ui/health_first.gd") as Script).new()
		first.set("kind", ["jaw1", "heart", "ribs"].find(kind))
		return first
	return (load(KINDS.get(kind, KINDS["jaw"])) as Script).new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var swap := ShaderMaterial.new()
	swap.shader = SWAP
	material = swap


## The Lead Rat was wounded; `from` points on the page to where the blow came from
## (ZERO: from everywhere).
func struck(from := Vector2.ZERO) -> void:
	_struck = 0.0
	_from = from.normalized()
	_blows += 1
	_fresh = true


## The Lead Rat bit.
func snapped() -> void:
	if _snap > 0.5 and _struck > 0.4 and _healed > 0.75:
		_snap = 0.0


func _process(delta: float) -> void:
	if max_health <= 0.0:
		return
	var real := minf(delta / maxf(0.05, Engine.time_scale), 0.1)
	_t += real
	_struck += real
	_healed += real
	_grown += real
	_snap += real
	if not is_equal_approx(max_health, _most):
		if _most > 0.0 and max_health > _most:
			_grown = 0.0
		_most = max_health
		_shown = minf(_shown, max_health)
		_sized()
		_moved(0.0)
	if _shown < 0.0:
		_shown = health
		_moved(0.0)
	elif health < _shown - 0.001:
		if ceili(health - 0.001) < ceili(_shown - 0.001) or health < _shown - 0.45:
			if _struck > 0.25:
				struck()
			_threw(_shown - health)
		var by := health - _shown
		_shown = health
		_moved(by)
	var frame := floori(_t * FPS)
	if frame == _frame:
		return
	_frame = frame
	# The first drawing after a blow is the flash, however late it comes.
	_flash = _fresh
	_fresh = false
	if health > _shown + 0.001:
		# It grows back a third of a point to a drawing, faster when there is a lot of it.
		var was := _shown
		if _healed > 1.2 and health - was > 0.3:
			_healed = 0.0
		_shown = health if calm() else minf(health, _shown + maxf(0.34, (health - _shown) / 7.0))
		_moved(_shown - was)
	for i in range(_pieces.size() - 1, -1, -1):
		if _t - float(_pieces[i]["born"]) > FALL:
			_pieces.remove_at(i)
	queue_redraw()


## The health shown has changed by this.
func _moved(_by: float) -> void:
	pass


## The most there can be has changed.
func _sized() -> void:
	pass


## A blow cost `points`: what flies off.
func _threw(_points: float) -> void:
	pass


## Places the parts for this drawing with put().
func _pose() -> void:
	pass


func _figure(at: Vector2, _s: float) -> void:
	# The figure keeps one size on the page, whatever the block has grown to.
	var big := UNIT * (1.9 if calm() or _beat() != 0 else 2.15)
	var small := UNIT * 0.92
	var w := Woodcut.number(self, _now(), at, big)
	Woodcut.number(self, _of(), at + Vector2(w + 5.0 * UNIT, 30.0 * (big - small) - 0.5), small)


## Digits with no rim of their own, centred on t.
func _digits(text: String, at: Vector2, s: float, fill: String) -> void:
	var x := -0.5 * Woodcut.number_width(text, s)
	for ch in text:
		var g: Array = Woodcut.GLYPHS[ch]
		Woodcut._blit(self, "#%s%s plain" % [ch, fill], Vector2(g[0], 30), [[g[1], fill, 0.0]], at + Vector2(x, -15.0 * s), s, Color.WHITE)
		x += (float(g[0]) + Woodcut.TRACKING) * s


func calm() -> bool:
	return UiKit.reduce_motion()


func low() -> bool:
	return ceili(_shown - 0.001) <= 1


func share() -> float:
	return clampf(_shown / maxf(1.0, max_health), 0.0, 1.0)


func tier() -> int:
	var t := 0
	for step: int in TIERS:
		t += int(max_health > step + 0.01)
	return t


func _now() -> String:
	return str(maxi(0, ceili(health - 0.001)))


func _of() -> String:
	return "/%d" % ceili(max_health - 0.01)


## Drawings since the last blow.
func _beat() -> int:
	return floori(_struck * FPS)


# ------------------------------------------------------------------------ drawing
func _draw() -> void:
	if max_health <= 0.0 or _shown < 0.0:
		return
	var s := size_of * (1.0 + 0.03 * tier())
	_fit(s)
	_placed.clear()
	_pose()
	# Until every part is dry the last drawing stands.
	if _placed.any(func(p: Array) -> bool: return not _has(p[0])):
		_placed = _stood.duplicate()
		if _placed.any(func(p: Array) -> bool: return not _has(p[0])):
			return
	else:
		_stood = _placed.duplicate()
	var beat := _beat()
	var shift := Vector2.ZERO
	var size_now := 1.0
	if not calm():
		if beat < JOLT.size():
			shift = (-_from if _from != Vector2.ZERO else Vector2(0.4, 1.0)) * float(JOLT[beat]) * UNIT
			size_now = 1.10 if beat == 0 else 1.0
		elif _grown < 2.0 / FPS or _healed < 1.0 / FPS:
			size_now = 1.06
		elif low() and _frame % 11 in [0, 1, 4, 5]:
			size_now = 1.035
	# The two inks change places: for a drawing at a blow, and while one point is left.
	(material as ShaderMaterial).set_shader_parameter("swapped", low() != (_struck < 0.25 if calm() else _flash))
	var now := s * size_now
	var at := shift - origin * s - middle * (now - s)
	var page := Transform2D(0.0, Vector2.ONE * now, 0.0, at)
	for p: Array in _placed:
		var sheet: Array = _prints[p[0]]
		if sheet[1] != null:
			draw_set_transform_matrix(page * (p[1] as Transform2D))
			draw_texture_rect(sheet[1], sheet[0], false)
	for p: Array in _placed:
		var sheet: Array = _prints[p[0]]
		draw_set_transform_matrix(page * (p[1] as Transform2D))
		draw_texture_rect(sheet[2], sheet[0], false)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if cracks and _struck < STRUCK and beat < CRACK_OPEN.size():
		_draw_crack(page, 1.0 if calm() else float(CRACK_OPEN[beat]))
	_figure(at, s)
	if not calm():
		_draw_pieces(page)


## Places part `name`: grown about `pivot`, turned about it, then moved, then `on`.
func put(name: String, pivot := Vector2.ZERO, move := Vector2.ZERO, degrees := 0.0, scale_by := Vector2.ONE, on := Transform2D.IDENTITY) -> void:
	_placed.append([name, on * hinge(pivot, move, degrees, scale_by)])


static func hinge(pivot: Vector2, move := Vector2.ZERO, degrees := 0.0, scale_by := Vector2.ONE) -> Transform2D:
	return Transform2D(deg_to_rad(degrees), pivot + move) * Transform2D(0.0, scale_by, 0.0, Vector2.ZERO) * Transform2D(0.0, -pivot)


## Three gashes in from the side of the blow: red, their lips bone.
func _draw_crack(page: Transform2D, wide: float) -> void:
	var name := "_crack %d/%.2f" % [_blows, wide]
	if not _prints.has(name):
		for old: String in _prints.keys():
			if old.begins_with("_crack") and not old.begins_with("_crack %d/" % _blows):
				_prints.erase(old)
		_ask(name, [Rect2(middle - reach * 1.3, reach * 2.6), true, [["r", _crack_path(wide)]]])
	if not _has(name):
		return
	draw_set_transform_matrix(page)
	draw_texture_rect(_prints[name][1], _prints[name][0], false)
	draw_texture_rect(_prints[name][2], _prints[name][0], false)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _crack_path(wide: float) -> String:
	var from := _from if _from != Vector2.ZERO else Vector2(0.45, -1.0).normalized()
	var d := -from
	var n := d.orthogonal()
	var out := ""
	for i in 3:
		var side: float = [-0.34, -0.02, 0.30][i] + 0.10 * (_rand(i, 3.0 + _blows) - 0.5)
		var a := middle + (from * (0.86 + 0.16 * _rand(i, 5.0 + _blows)) + n * side) * reach
		var b := a + d * reach * (float([1.05, 1.50, 0.80][i]) + 0.2 * _rand(i, 7.0 + _blows)) + n * side * 14.0
		out += _gash(a, b, float([8.0, 12.0, 6.0][i]) * wide, (9.0 + 8.0 * _rand(i, 9.0 + _blows)) * (1.0 if _blows % 2 else -1.0))
	return out


## A cut from `a` to `b`, deepest early, its lower lip ragged.
func _gash(a: Vector2, b: Vector2, wide: float, bow: float) -> String:
	var n := (b - a).normalized().orthogonal()
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	for i in 13:
		var u := i / 12.0
		var p := a.lerp(b, u) + n * bow * sin(PI * u)
		var w := wide * 0.5 * minf(u * 4.0, (1.0 - u) * 1.35)
		up.append(p + n * w)
		down.append(p - n * w * (0.75 + 0.5 * _rand(i, 11.0 + _blows + wide)))
	down.reverse()
	return path_of(up + down.slice(1, 12))

# ------------------------------------------------------------------------- pieces
## Throws part `name` from `at`, away from the blow.
func fling(name: String, at: Vector2, size_by := 1.0, salt := 0) -> void:
	if calm() or _pieces.size() > 12:
		return
	var away := (-_from if _from != Vector2.ZERO else Vector2(0.5, 0.2)).rotated(1.6 * (_rand(salt, 6.0 + _blows) - 0.5))
	var r := _rand(salt, 2.0 + _blows)
	_pieces.append({"what": name, "at": at, "born": _t, "size": size_by, "turn": TAU * r, "spin": (4.0 + 7.0 * r) * (1.0 if salt % 2 else -1.0),
			"vel": away * (150.0 + 170.0 * r) + Vector2(0.0, -230.0 - 140.0 * _rand(salt, 4.0))})


func _draw_pieces(page: Transform2D) -> void:
	for p: Dictionary in _pieces:
		if not _has(p["what"]):
			continue
		var t := floorf((_t - float(p["born"])) * FPS + 1.0) / FPS
		var at: Vector2 = p["at"] + p["vel"] * t + Vector2(0.0, 1150.0) * t * t
		var turn: float = p["turn"] + p["spin"] * t if p["what"] != "drop" else (p["vel"] as Vector2 + Vector2(0.0, 2300.0) * t).angle() + PI * 0.5
		draw_set_transform_matrix(page * Transform2D(turn, Vector2.ONE * float(p["size"]), 0.0, at))
		var sheet: Array = _prints[p["what"]]
		if sheet[1] != null:
			draw_texture_rect(sheet[1], sheet[0], false)
		draw_texture_rect(sheet[2], sheet[0], false)
	draw_set_transform_matrix(Transform2D.IDENTITY)


# ------------------------------------------------------------------------- prints
## Prints every part anew when the page's size changes; the old ones stand until then.
func _fit(s: float) -> void:
	var px := ceilf(maxf(0.25, Woodcut.pixel_scale(self) * s * grow) * 8.0) / 8.0
	if is_equal_approx(px, _px):
		return
	_px = px
	for name: String in _prints.keys():
		if name.begins_with("_"):
			_prints.erase(name)
	_tasks.append(WorkerThreadPool.add_task(_print_all.bind(cut, cut.keys(), px)))


func _has(name: String) -> bool:
	return _prints.get(name) != null


## One print more, made for the moment: spec is [box, has a rim, layers].
func _ask(name: String, spec: Array) -> void:
	if _prints.has(name):
		return
	_prints[name] = null
	_tasks.append(WorkerThreadPool.add_task(_print_all.bind({name: spec}, [name], _px)))
	if _tasks.size() > 8 and WorkerThreadPool.is_task_completed(_tasks[0]):
		WorkerThreadPool.wait_for_task_completion(_tasks.pop_front())


func _print_all(specs: Dictionary, names: Array, px: float) -> void:
	for name: String in names:
		var spec: Array = specs[name]
		var room := (spec[0] as Rect2).grow(PAD)
		_dry.call_deferred(name, room, _image(spec[2], room, px, true) if spec[1] else null, _image(spec[2], room, px, false), px)


func _dry(name: String, room: Rect2, rim: Image, ink: Image, px: float) -> void:
	if ink == null or not is_equal_approx(px, _px):
		return
	_prints[name] = [room, ImageTexture.create_from_image(rim) if rim != null else null, ImageTexture.create_from_image(ink)]
	queue_redraw()


func _exit_tree() -> void:
	for task in _tasks:
		WorkerThreadPool.wait_for_task_completion(task)
	_tasks.clear()
	_px = 0.0


static func _image(layers: Array, room: Rect2, px: float, rim: bool) -> Image:
	var svg := PackedStringArray(['<svg xmlns="http://www.w3.org/2000/svg" width="%.3f" height="%.3f" viewBox="%.3f %.3f %.3f %.3f">' % [
			room.size.x, room.size.y, room.position.x, room.position.y, room.size.x, room.size.y]])
	for l: Array in layers:
		if rim:
			svg.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.2f" stroke-linejoin="round"/>' % [l[1], Woodcut.BONE, Woodcut.BONE, RIM * 2.0])
		else:
			svg.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [l[1], FILL[l[0]]])
	svg.append("</svg>")
	var img := Image.new()
	if img.load_svg_from_string("".join(svg), px) != OK:
		return null
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return img


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


static func path_of(points: PackedVector2Array) -> String:
	var s := PackedStringArray()
	for p in points:
		s.append("%.1f %.1f" % [p.x, p.y])
	return "M" + " ".join(s) + "Z"
