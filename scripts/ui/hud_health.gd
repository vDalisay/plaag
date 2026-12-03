## The Lead Rat's health, cut in the upper left of the page: a gaping rat with a
## tooth for every point (JAW), a heart in thorns that drains (HEART) or a rat torn
## open whose ribs snap (RIBS), and the figure beside it. The blocks are cut in
## health_cuts.gd; teeth, levels and broken ribs are set into them here. A print is
## made once for every state. Everything moves on 12 fps poses.
##   --health-mark=jaw|heart|ribs
extends Control

const Cuts := preload("res://scripts/ui/health_cuts.gd")

enum Kind { JAW, HEART, RIBS }
## What is drawn until one is chosen for good.
static var kind := Kind.JAW

const UNIT := 2.0 / 3.0
const FPS := 12.0
const BOX := Vector2(226, 206)
const PAD := 10.0
const RIM := 5.4
const STRUCK := 0.75            # seconds
## Along the blow, a drawing each.
const JOLT := [11.0, -5.0, 4.0, -2.0, 1.0]
const CRACK_OPEN := [0.70, 1.0, 1.0, 1.0, 1.0, 0.70, 0.36, 0.36]
const FALL := 0.75
const PIECES := 4
## Over the mark: the figure's left end and cap line, and the middle and reach of the block.
const FIGURE := [Vector2(188, 62), Vector2(182, 66), Vector2(186, 78)]
const MIDDLE := [Vector2(96, 92), Vector2(92, 104), Vector2(94, 112)]
const REACH := [Vector2(84, 82), Vector2(64, 66), Vector2(58, 66)]
const TOOTH := "M2 0 L14 0 Q16 10 12.4 22 L9.6 30 6 28.6 Q1 14 2 0Z"
const TOOTH_SHADE := "M14.4 0 Q16 10 12.4 22 L9.6 30 10 20 12 15 9.4 9 12 4Z"
const DROP := "M6 0 Q6.6 7 10 12 Q13 17 9 21 Q5 23.4 1.6 20 Q-1.6 15.6 2.4 11 Q5 7 6 0Z"

var health := 0.0
var max_health := 0.0

var _shown := -1.0
var _most := -1.0
var _t := 0.0
var _frame := -1
var _struck := 99.0
var _healed := 99.0
var _grown := 99.0
var _from := Vector2.ZERO
var _crack: Texture2D
var _crack_seed := 0
var _pieces: Array[Dictionary] = []
var _prints := {}
var _asked := {}                # key -> the task that prints it
var _mark: Texture2D
var _stamps := {}


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func choose_from(args: PackedStringArray) -> void:
	for arg in args:
		if arg.begins_with("--health-mark="):
			kind = maxi(0, ["jaw", "heart", "ribs"].find(arg.trim_prefix("--health-mark="))) as Kind


## The Lead Rat was wounded; `from` points on the page to where the blow came from
## (ZERO: from everywhere).
func struck(from := Vector2.ZERO) -> void:
	_struck = 0.0
	_from = from.normalized()
	_crack_seed += 1
	_crack = null


func _process(delta: float) -> void:
	if max_health <= 0.0:
		return
	var real := minf(delta / maxf(0.05, Engine.time_scale), 0.1)
	_t += real
	_struck += real
	_healed += real
	_grown += real
	if not is_equal_approx(max_health, _most):
		if _most > 0.0 and max_health > _most:
			_grown = 0.0
		_most = max_health
	if _shown < 0.0:
		_shown = health
	elif health < _shown - 0.001:
		if _standing(health) < _standing(_shown) or health < _shown - 0.45:
			if _struck > 0.25:
				struck()
			_throw(_standing(_shown), _standing(health))
		_shown = health
	var frame := floori(_t * FPS)
	if frame == _frame:
		return
	_frame = frame
	if health > _shown + 0.001:
		# It grows back a third of a tooth to a drawing, faster when there is a lot of it.
		var was := _standing(_shown)
		_shown = health if UiKit.reduce_motion() else minf(health, _shown + maxf(0.34, (health - _shown) / 7.0))
		if _standing(_shown) > was:
			_healed = 0.0
	for i in range(_pieces.size() - 1, -1, -1):
		if _t - float(_pieces[i]["born"]) > FALL:
			_pieces.remove_at(i)
	queue_redraw()


func low() -> bool:
	return ceili(health - 0.001) <= 1


## Whole points of `h`.
func _standing(h: float) -> int:
	return floori(h + 0.01)


## How far the next one has grown back, in thirds.
func _growing(h: float) -> float:
	var part := h - _standing(h)
	return 0.0 if part < 0.05 else clampf(ceilf(part * 3.0) / 3.0, 0.34, 0.67)


# ------------------------------------------------------------------------ drawing
func _scale() -> float:
	var n := ceili(max_health - 0.01)
	var k := 1.0
	for step: int in [8, 14, 24, 34]:
		if n > step:
			k += 0.08
	return UNIT * 0.94 * k


func _draw() -> void:
	if max_health <= 0.0:
		return
	var calm := UiKit.reduce_motion()
	var s := _scale()
	var beat := floori(_struck * FPS)
	var shift := Vector2.ZERO
	var size_now := 1.0
	var red := _struck < (0.25 if calm else 1.0 / FPS)
	if not calm:
		if beat < JOLT.size():
			shift = (-_from if _from != Vector2.ZERO else Vector2(0.4, 1.0)) * float(JOLT[beat]) * UNIT
			size_now = 1.12 if beat == 0 else 1.0
		elif _healed < 1.0 / FPS or _grown < 2.0 / FPS:
			size_now = 1.06
		elif low() and _frame % 9 < 2:
			shift = Vector2(1.6 if _frame % 9 == 0 else -1.6, 0.0)
	var origin := shift - BOX * s * 0.5 * (size_now - 1.0)
	var now := s * size_now
	var mark := _print(red, s)
	if mark != null:
		draw_texture_rect(mark, Rect2(origin - Vector2.ONE * PAD * now, (BOX + Vector2.ONE * PAD * 2.0) * now), false)
	if _struck < STRUCK:
		var wide: float = 1.0 if calm else CRACK_OPEN[mini(beat, CRACK_OPEN.size() - 1)]
		if beat < CRACK_OPEN.size():
			_draw_crack(origin, now, wide)
	_draw_figure(origin, s, beat, calm)
	if not calm:
		_draw_pieces(origin, s)


func _draw_figure(origin: Vector2, s: float, beat: int, calm: bool) -> void:
	var at: Vector2 = origin + (FIGURE[kind] as Vector2) * s
	var fill := Woodcut.RED if low() or beat == 0 else Woodcut.INK
	# The figure keeps one size on the page, whatever the block has grown to.
	var big := UNIT * (1.9 if calm or beat != 0 else 2.15)
	var small := UNIT * 0.92
	var w := Woodcut.number(self, str(maxi(0, ceili(health - 0.001))), at, big, Color.WHITE, fill)
	Woodcut.number(self, "/%d" % ceili(max_health - 0.01), at + Vector2(w + 5.0 * UNIT, 30.0 * (big - small) - 0.5), small, Color.WHITE, fill)


## A fissure in from the side of the blow, forked twice: red, its lips bone.
func _draw_crack(origin: Vector2, s: float, wide: float) -> void:
	var key := "crack %d/%.2f/%.2f" % [_crack_seed, wide, _pixels(s)]
	if not _prints.has(key) and not _asked.has(key):
		_ask(key, [[_crack_path(wide), Woodcut.RED, Woodcut.BONE, 2.6]], s, false)
	_crack = _prints.get(key, _crack)
	if _crack == null:
		return
	draw_texture_rect(_crack, Rect2(origin - Vector2.ONE * PAD * s, (BOX + Vector2.ONE * PAD * 2.0) * s), false)


func _crack_path(wide: float) -> String:
	var from := _from if _from != Vector2.ZERO else Vector2(0.45, -1.0).normalized()
	var mid: Vector2 = MIDDLE[kind]
	var reach: Vector2 = REACH[kind]
	var a := mid + from * reach * 1.12
	var b := mid - from * reach * 0.62
	var d := (b - a).normalized()
	var n := d.orthogonal()
	var spine: Array[Vector2] = [a]
	for i in range(1, 6):
		var off := (1.0 if (i + _crack_seed) % 2 else -1.0) * (3.0 + 11.0 * pow(_rand(i, 3.0 + _crack_seed), 1.5))
		spine.append(a.lerp(b, (i - 0.35 + 0.6 * _rand(i, 5.0 + _crack_seed)) / 5.7) + n * off)
	spine.append(b)
	var out := _fissure(spine, 15.0 * wide)
	for f in 2:
		var root := spine[1 + f * 2]
		var side := 1.0 if f == _crack_seed % 2 else -1.0
		var elbow := root + d * 14.0 + n * side * (13.0 + 5.0 * f)
		out += _fissure([root, elbow, elbow + d * 8.0 + n * side * 24.0], 7.0 * wide)
	return out


## A crack along `spine`: widest at its first corner but one, a point at its end.
func _fissure(spine: Array[Vector2], wide: float) -> String:
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	for i in spine.size():
		var d := (spine[mini(i + 1, spine.size() - 1)] - spine[maxi(i - 1, 0)]).normalized().orthogonal()
		# Widest in the middle of the mark, not where it enters.
		var u := i / float(spine.size() - 1)
		var w := wide * minf(0.45 + u * 2.0, (1.0 - u) * 1.5) * (0.35 + 0.9 * _rand(i, 8.0 + _crack_seed))
		up.append(spine[i] + d * w * 0.5)
		down.append(spine[i] - d * w * 0.5)
	down.reverse()
	return _path(up + down)


# ------------------------------------------------------------------------- pieces
func _throw(had: int, has: int) -> void:
	if UiKit.reduce_motion():
		return
	var away := -_from if _from != Vector2.ZERO else Vector2(0.5, 0.2)
	var n := ceili(max_health - 0.01)
	for i in mini(had - has, PIECES):
		var point := clampi(had - 1 - i, 0, n - 1)
		var at: Vector2 = MIDDLE[kind]
		var what := "drop"
		var size_of := 1.0
		match kind:
			Kind.JAW:
				var tooth := _tooth(n, point)
				at = tooth["at"]
				what = "tooth"
				size_of = clampf(float(tooth["wide"]) / 14.0, 0.7, 1.7)
			Kind.RIBS:
				var plan := _plan(n)
				var r: Array = Cuts.CHESTS[plan["pairs"] - 1][1][mini(point / int(plan["each"]), int(plan["count"]) - 1)]
				at = r[4]
				what = "rib"
		_fling(what, at, away, size_of, i)
	for i in 3:
		_fling("drop", (MIDDLE[kind] as Vector2) + _from * (REACH[kind] as Vector2) * 0.5, away.rotated(1.1 * (i - 1)), 0.6 + 0.35 * i, 10 + i)


func _fling(what: String, at: Vector2, away: Vector2, size_of: float, salt: int) -> void:
	var r := _rand(salt, 2.0 + _crack_seed)
	_pieces.append({"what": what, "at": at, "born": _t, "size": size_of, "turn": TAU * r, "spin": (4.0 + 7.0 * r) * (1.0 if salt % 2 else -1.0),
			"vel": away * (150.0 + 170.0 * r) + Vector2(0.0, -230.0 - 140.0 * _rand(salt, 4.0))})


func _draw_pieces(origin: Vector2, s: float) -> void:
	for p: Dictionary in _pieces:
		var t := floorf((_t - float(p["born"])) * FPS + 1.0) / FPS
		var at: Vector2 = p["at"] + p["vel"] * t + Vector2(0.0, 1150.0) * t * t
		var tex := _stamp(p["what"], s)
		if tex == null:
			continue
		var box := Vector2(16, 30) if p["what"] == "tooth" else (Vector2(12, 24) if p["what"] == "drop" else Vector2(62, 18))
		var turn: float = p["turn"] + p["spin"] * t if p["what"] != "drop" else (p["vel"] as Vector2 + Vector2(0.0, 2300.0) * t).angle() + PI * 0.5
		draw_set_transform(origin + at * s, turn, Vector2.ONE * s * float(p["size"]))
		draw_texture_rect(tex, Rect2(-box * 0.5 - Vector2.ONE * PAD, box + Vector2.ONE * PAD * 2.0), false)
	draw_set_transform(Vector2.ZERO)


func _stamp(what: String, s: float) -> Texture2D:
	if not _stamps.has(what):
		match what:
			"tooth":
				_stamps[what] = _svg([[TOOTH, Woodcut.BONE, Woodcut.BONE, RIM + 4.0], [TOOTH, Woodcut.BONE, Woodcut.INK, 4.4], [TOOTH, Woodcut.BONE, "", 0.0], [TOOTH_SHADE, Woodcut.INK, "", 0.0], ["M2 -1 L14 -1 15 5 11 3 8 7 5 3 1 6Z", Woodcut.RED, "", 0.0]], s, Vector2(16, 30))
			"drop":
				_stamps[what] = _svg([[DROP, Woodcut.RED, Woodcut.BONE, 3.4], [DROP, Woodcut.RED, "", 0.0], ["M3 13 Q1 17 4 20 Q2.6 17 3 13Z", Woodcut.BONE, "", 0.0]], s, Vector2(12, 24))
			_:
				var rib := "M0 12 L6 15 3 9 9 10 Q26 0 48 4 Q58 7 62 15 Q60 17 56 13 Q46 8 34 9 Q18 10 9 16 L4 18Z"
				_stamps[what] = _svg([[rib, Woodcut.BONE, Woodcut.BONE, RIM + 3.4], [rib, Woodcut.BONE, Woodcut.INK, 3.6], [rib, Woodcut.BONE, "", 0.0], ["M0 12 L6 15 3 9 9 10 11 14 9 16 4 18Z", Woodcut.RED, "", 0.0]], s, Vector2(62, 18))
	return _stamps[what]


# ------------------------------------------------------------------------- prints
func _print(red: bool, s: float) -> Texture2D:
	var n := maxi(1, ceili(max_health - 0.01))
	var key := "%d/%d/%d/%.2f/%d/%d/%.2f" % [kind, n, _standing(_shown), _growing(_shown), int(red), int(low()), _pixels(s)]
	if not _prints.has(key) and not _asked.has(key):
		var layers: Array
		match kind:
			Kind.HEART: layers = _heart(n)
			Kind.RIBS: layers = _ribs(n)
			_: layers = _jaw(n)
		if red:
			for l: Array in layers:
				l[1] = Woodcut.RED if l[1] == Woodcut.INK else l[1]
				l[2] = Woodcut.RED if l[2] == Woodcut.INK else l[2]
		_ask(key, layers, s, true)
	_mark = _prints.get(key, _mark)
	return _mark


## Prints key on another thread; until it is dry the last print stands.
func _ask(key: String, layers: Array, s: float, rim: bool) -> void:
	_asked[key] = WorkerThreadPool.add_task(_print_out.bind(key, layers, _pixels(s), rim))


func _print_out(key: String, layers: Array, px: float, rim: bool) -> void:
	_dry.call_deferred(key, _image(layers, px, rim))


func _dry(key: String, img: Image) -> void:
	if not _asked.has(key):
		return
	WorkerThreadPool.wait_for_task_completion(_asked[key])
	_asked.erase(key)
	if _prints.size() > 24:
		_prints.clear()
		_stamps.clear()
	_prints[key] = ImageTexture.create_from_image(img) if img != null else null
	queue_redraw()


func _exit_tree() -> void:
	for key: String in _asked:
		WorkerThreadPool.wait_for_task_completion(_asked[key])
	_asked.clear()


func _pixels(s: float) -> float:
	return ceilf(maxf(0.25, Woodcut.pixel_scale(self) * s) * 8.0) / 8.0


const FILL := {"k": Woodcut.INK, "b": Woodcut.BONE, "r": Woodcut.RED}


static func _put(into: Array, layers: Array) -> void:
	for l: Array in layers:
		into.append([l[1], FILL[l[0]], "", 0.0])


## Layers are [path, fill, stroke, stroke width]; the mass is every layer's shape,
## printed under them all in bone as the rim.
static func _image(layers: Array, px: float, rim: bool, box := BOX) -> Image:
	var svg := PackedStringArray(['<svg xmlns="http://www.w3.org/2000/svg" width="%.3f" height="%.3f" viewBox="%.3f %.3f %.3f %.3f">' % [
			box.x + PAD * 2, box.y + PAD * 2, -PAD, -PAD, box.x + PAD * 2, box.y + PAD * 2]])
	if rim:
		for l: Array in layers:
			if l[1] == Woodcut.INK or l[2] != "" or l[1] == Woodcut.RED and layers[0][1] == Woodcut.RED:
				svg.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.2f" stroke-linejoin="round"/>' % [l[0], Woodcut.BONE, Woodcut.BONE, RIM + float(l[3])])
	for l: Array in layers:
		var stroke := ' stroke="%s" stroke-width="%.2f" stroke-linejoin="round"' % [l[2], l[3]] if l[2] != "" else ""
		svg.append('<path d="%s" fill="%s" fill-rule="evenodd"%s/>' % [l[0], l[1], stroke])
	svg.append("</svg>")
	var img := Image.new()
	if img.load_svg_from_string("".join(svg), px) != OK:
		return null
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return img


func _svg(layers: Array, s: float, box: Vector2) -> ImageTexture:
	var img := _image(layers, _pixels(s), false, box)
	return ImageTexture.create_from_image(img) if img != null else null


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


static func _path(points: PackedVector2Array) -> String:
	var s := PackedStringArray()
	for p in points:
		s.append("%.1f %.1f" % [p.x, p.y])
	return "M" + " ".join(s) + "Z"


## A closed curve through `points`.
static func _bow(points: PackedVector2Array) -> String:
	var n := points.size()
	var s := PackedStringArray(["M%.1f %.1f" % [points[0].x, points[0].y]])
	for i in n:
		var a := points[i]
		var b := points[(i + 1) % n]
		var c1 := a + (b - points[i - 1]) / 6.0
		var c2 := b - (points[(i + 2) % n] - a) / 6.0
		s.append("C%.1f %.1f %.1f %.1f %.1f %.1f" % [c1.x, c1.y, c2.x, c2.y, b.x, b.y])
	return " ".join(s) + "Z"


# --------------------------------------------------------------------- the gaping rat
func _jaw(n: int) -> Array:
	var out := []
	_put(out, Cuts.JAW_HEAD)
	out.append([Cuts.JAW_GULLET, Woodcut.RED if low() else Woodcut.INK, "", 0.0])
	out.append([Cuts.JAW_GUM, Woodcut.INK, "", 0.0])
	var sound := _standing(_shown)
	var stub := _growing(_shown)
	var late := []
	for k in n:
		var tooth := _tooth(n, k)
		var f := 1.0 if k < sound else (stub if k == sound else 0.0)
		if f <= 0.0:
			late.append([_socket(tooth, k), Woodcut.RED, "", 0.0])
		else:
			_set_tooth(out, late, tooth, f, k)
	return out + late


## Tooth `k` of `n`, counted from the front, upper and lower in turn.
func _tooth(n: int, k: int) -> Dictionary:
	var row := k % 2
	var count := (n + 1) / 2 if row == 0 else n / 2
	var line := PackedVector2Array(Cuts.JAW_UPPER if row == 0 else Cuts.JAW_LOWER)
	var length := 0.0
	for i in line.size() - 1:
		length += line[i].distance_to(line[i + 1])
	# The front one is longest; behind it they crowd and shrink.
	var widths: Array[float] = []
	var sum := 0.0
	for i in count:
		widths.append((1.7 if i == 0 else 1.0) * (0.78 + 0.44 * _rand(i, 3 + row)) * (1.0 - 0.38 * i / maxi(1, count)))
		sum += widths[-1]
	var most := 38.0 if count < 2 else (33.0 if count < 4 else 27.0)
	var wide := minf(most, (length - 4.0) / sum)
	var at := 2.0
	for i in k / 2:
		at += widths[i] * wide
	wide *= widths[k / 2]
	at += wide * 0.5
	var p := line[-1]
	var t := Vector2.LEFT
	for i in line.size() - 1:
		var step := line[i].distance_to(line[i + 1])
		if at <= step:
			p = line[i].lerp(line[i + 1], at / step)
			t = (line[mini(i + 2, line.size() - 1)] - line[maxi(0, i - 1)]).normalized()
			break
		at -= step
	var into := Vector2(-t.y, t.x)
	if (into.y > 0.0) != (row == 0):
		into = -into
	# They point into the mouth and a little towards its corner.
	into = (into + t * (0.10 + 0.22 * _rand(k / 2, 9 + row))).normalized()
	return {"at": p, "t": t, "into": into, "wide": wide, "row": row, "i": k / 2, "count": count}


func _set_tooth(out: Array, late: Array, tooth: Dictionary, f: float, _k: int) -> void:
	var p: Vector2 = tooth["at"]
	var t: Vector2 = tooth["t"]
	var into: Vector2 = tooth["into"]
	var wide: float = tooth["wide"]
	var i: int = tooth["i"]
	var row: int = tooth["row"]
	var half := wide * 0.47
	var long := wide * (1.25 + 0.6 * _rand(i, 5 + row)) * (1.5 if i == 0 else 1.0)
	long = minf(maxf(long, 9.0), 52.0 if i == 0 else 34.0 - 12.0 * i / float(tooth["count"])) * f
	var lean := (_rand(i, 7 + row) - 0.4) * 0.34 * wide
	var root := p - into * 4.0
	var tip := p + into * long + t * lean
	var blunt := 0.40 if i == 0 else 0.13
	var e := PackedVector2Array([root - t * half * 0.92, p - t * half * 1.02 + into * long * 0.22, p - t * half * 0.78 + t * lean * 0.4 + into * long * 0.66,
			tip - t * half * blunt - into * long * 0.02, tip + t * half * blunt - into * long * 0.08, p + t * half * 0.70 + t * lean * 0.4 + into * long * 0.60,
			p + t * half * 1.06 + into * long * 0.18, root + t * half * 0.95])
	var shape := _path(e)
	out.append([shape, Woodcut.BONE, Woodcut.INK, 4.0])
	late.append([shape, Woodcut.BONE, "", 0.0])
	# The side away from the light, sawn by the knife.
	late.append([_path(PackedVector2Array([e[7], e[6], e[5], e[4], p + t * half * 0.30 + t * lean * 0.4 + into * long * 0.58, p + t * half * 0.56 + into * long * 0.44,
			p + t * half * 0.20 + into * long * 0.28, p + t * half * 0.50 + into * long * 0.10])), Woodcut.INK, Woodcut.INK, 1.0])
	if wide <= 10.0 or f < 1.0:
		return
	# Two teeth in front, and the cut between them.
	var a := p - t * half * (0.12 if i == 0 else 0.42) - into * 3.0
	var b := tip - t * half * 0.10 + into * 2.0 if i == 0 else p - t * half * 0.25 + into * long * (0.3 + 0.3 * _rand(i, 11))
	var w := t * wide * (0.065 if i == 0 else 0.055)
	late.append([_path(PackedVector2Array([a - w, a.lerp(b, 0.4) - w * 1.2, b, a.lerp(b, 0.4) + w, a + w])), Woodcut.INK, "", 0.0])


## Blood where a tooth was: a neck, and a fat round end.
func _socket(tooth: Dictionary, k: int) -> String:
	var p: Vector2 = tooth["at"]
	var way: Vector2 = tooth["into"]
	var row: int = tooth["row"]
	var r := clampf(float(tooth["wide"]) * 0.27, 2.6, 6.5)
	var long := r * (2.9 + 2.2 * _rand(k / 2, 21 + row)) * (0.55 if row else 1.0)
	var s: Vector2 = tooth["t"] * r
	var m := p + way * (long - r)
	return _bow(PackedVector2Array([p - s * 1.15 - way * 3.0, p - s * 0.55 + way * r * 0.3, p - s * 0.34 + way * (long - r * 2.2), m - s * 0.92, m - s * 0.55 + way * r * 0.85,
			m + s * 0.25 + way * r, m + s * 0.95 + way * r * 0.2, p + s * 0.28 + way * (long - r * 2.3), p + s * 0.62 + way * r * 0.2, p + s * 1.1 - way * 3.0]))


# ----------------------------------------------------------------- the heart in thorns
func _heart(n: int) -> Array:
	var share := clampf(_shown / n, 0.0, 1.0)
	var y := lerpf(Cuts.HEART_SPAN.y, Cuts.HEART_SPAN.x, share)
	var beat := floori(_struck * FPS)
	var tip := 0.0 if UiKit.reduce_motion() or beat > 4 else [9.0, -7.0, 5.0, -3.0, 2.0][beat] as float
	var out := [[Cuts.HEART_BLACK, Woodcut.INK, "", 0.0], [Cuts.HEART_INNER, Woodcut.RED, "", 0.0], [Cuts.HEART_DARK, Woodcut.INK, "", 0.0], [Cuts.HEART_WET, Woodcut.BONE, "", 0.0]]
	if share < 0.995:
		# What is gone, level and uneven.
		var surface := PackedVector2Array([Vector2(-20, y + 2 + tip), Vector2(34, y + 3 + tip * 0.6), Vector2(52, y - 2), Vector2(74, y + 2.4), Vector2(96, y - 1.6), Vector2(118, y + 3 - tip * 0.3), Vector2(140, y - 1 - tip * 0.6), Vector2(210, y + 2 - tip)])
		var dry := ""
		for part in Geometry2D.intersect_polygons(PackedVector2Array(Cuts.HEART_RING), surface + PackedVector2Array([Vector2(210, -60), Vector2(-20, -60)])):
			dry += _path(part)
		if dry != "":
			out.append([dry, Woodcut.INK, Woodcut.INK, 1.2])
		var line := PackedVector2Array()
		for q in surface:
			line.append(q + Vector2(0, -1.4 + 0.8 * sin(q.x * 0.2)))
		var under := surface.duplicate()
		under.reverse()
		for part in Geometry2D.intersect_polygons(PackedVector2Array(Cuts.HEART_RING), line + under):
			out.append([_path(part), Woodcut.BONE, Woodcut.BONE, 0.9])
		# The knife's light on the empty part.
		for d: String in Cuts.HEART_DRY.split("Z", false):
			var v := d.trim_prefix("M").split_floats(" ", false)
			var lowest := -INF
			for k in range(1, v.size(), 2):
				lowest = maxf(lowest, v[k])
			if lowest < y - 4.0:
				out.append([d + "Z", Woodcut.BONE, "", 0.0])
	out.append([Cuts.HEART_TUBES, Woodcut.BONE, "", 0.0])
	out.append([Cuts.HEART_MOUTHS, Woodcut.INK, "", 0.0])
	for c: Array in [[Cuts.HEART_CANE_B, Cuts.HEART_CUT_B], [Cuts.HEART_CANE_A, Cuts.HEART_CUT_A]]:
		out.append([c[0], Woodcut.INK, Woodcut.BONE, 4.0])
		out.append([c[0], Woodcut.INK, "", 0.0])
		out.append([c[1], Woodcut.BONE, "", 0.0])
	if share < 0.995:
		out.append([Cuts.HEART_DRIPS, Woodcut.RED, "", 0.0])
	return out


# ------------------------------------------------------------------------- the ribs
func _plan(n: int) -> Dictionary:
	var each := ceili(n / float(Cuts.MOST_RIBS))
	var count := ceili(n / float(each))
	return {"each": each, "count": count, "pairs": (count + 1) / 2}


func _ribs(n: int) -> Array:
	var plan := _plan(n)
	var chest: Array = Cuts.CHESTS[plan["pairs"] - 1]
	var out := []
	_put(out, chest[0])
	var h := _standing(_shown) + _growing(_shown)
	for i in int(plan["count"]):
		var rib: Array = chest[1][i]
		var f := clampf((h - i * int(plan["each"])) / float(plan["each"]), 0.0, 1.0)
		if f >= 0.99:
			out.append([rib[0], Woodcut.BONE, Woodcut.INK, 3.4])
			out.append([rib[0], Woodcut.BONE, "", 0.0])
			out.append([rib[1], Woodcut.INK, "", 0.0])
		else:
			var stub: Array = rib[3] if f >= 0.3 else rib[2]
			out.append([stub[0], Woodcut.BONE, Woodcut.INK, 3.4])
			out.append([stub[0], Woodcut.BONE, "", 0.0])
			out.append([stub[1], Woodcut.RED, "", 0.0])
	_put(out, chest[2])
	return out
