extends Control
## The moment an Abomination wakes: the lord of the swarm comes into its own.
## The street stops behind one black block, the god rises out of it and is struck
## there, then the title. The page catches fire at both feet and the rats rear
## up in front of it; at the roar they go down on their faces. Blood wells at
## both corners, threads part, the block tears across the centre and the street
## is there again with the thing standing in it. Any press plays the rest at 2x.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Blood := preload("res://scripts/modes/endless/awakening_blood.gd")
const FPS := 12.0
const DROP := 0.17              # the block coming down
const RISE := 0.20              # the god coming up out of the black
const STRIKE := 0.50            # and struck in its place
const RED := 0.78               # the red block; the page catches
const KNEEL := 1.10             # the rats rear up in front of the fire
const BEAT := 2.02              # the roar: red again, the rats go down
const TEAR := 3.68              # the tear across the middle
const END := 4.04
const HASTE := 2.0              # after a press
## The fire at each foot of the page, in page units of a 720-line page: how wide
## its field is and how high its tallest tongue at the edge.
const FIRE := Vector2(360.0, 330.0)
const FIRE_FRAMES := 3
## The kneelers at each foot, facing the god: [x in page units from the edge, scale].
const KNEELERS := [[[18.0, 1.34], [128.0, 1.12], [222.0, 0.96]], [[26.0, 1.26], [140.0, 1.04]]]
const ROW := Rect2(-10.0, -10.0, 360.0, 150.0)
const BOX := Rect2(-32, -32, 164, 164)
## On a page 720 high: where the emblem stands, and how far the rays may go up, down
## and to the sides. The words begin at 604; the torn edge ends at 20.
const CENTRE_Y := 312.0
const REACH := Vector3(268.0, 276.0, 560.0)
const RAYS := 34

## Abomination -> its plate, in the picker's motifs.
const PLATES := {
	"wyrm": Emblems.EMBLEMS.manifest_wyrm,
	"rider": Emblems.EMBLEMS.manifest_rider,
	"rat_wheel": [["wheel", 50, 50, 0.62], ["rat_top", 50, 4, 0.36, 90], ["rat_top", 83, 17, 0.36, 135], ["rat_top", 96, 50, 0.36, 180], ["rat_top", 83, 83, 0.36, 225],
		["rat_top", 50, 96, 0.36, 270], ["rat_top", 17, 83, 0.36, 315], ["rat_top", 4, 50, 0.36, 0], ["rat_top", 17, 17, 0.36, 45]],
	"hellmouth": [["hellmouth", 50, 46, 1.18], ["person", 50, 64, 0.24], ["person", 36, 66, 0.17, -14], ["person", 64, 66, 0.17, 14, true], ["rat_run", -14, 100, 0.34], ["rat_run", 114, 100, 0.34, 0, true]],
	"great_bubo": [["sores", 50, 48, 1.22], ["bladderman", -2, 66, 0.42, -10], ["bladderman", 102, 40, 0.36, 12, true]],
	"maw": [["sovereign", 50, 56, 1.24], ["crown", 51, 8, 0.27, 7]],
	"danse": [["mother", 50, 35, 0.96], ["young", -4, 100, 0.42, -6], ["young", 104, 100, 0.42, 6, true]],
	"foundry": [["bell", 50, 46, 1.0], ["grave_young", 8, 90, 0.4, -8], ["grave_young", 50, 94, 0.42, 0, true], ["grave_young", 92, 90, 0.4, 8, true]],
	"clock": [["ring", 50, 50, 1.24], ["bone", 50, 32, 0.52, -45], ["bone", 64, 58, 0.44, 75], ["young", 50, 1, 0.3], ["young", 103, 50, 0.3, 0, true], ["young", 50, 98, 0.3, 0, true], ["young", -3, 50, 0.3]],
	"ship": [["ship", 50, 54, 0.94], ["rat_top", -6, 96, 0.3, 80], ["rat_top", 106, 96, 0.3, -80], ["caul", 8, 14, 0.34, 12, true], ["caul", 92, 14, 0.34, -12]],
	"drowned": [["greatlimb", 10, 45, 0.84, -6], ["greatlimb", 90, 45, 0.84, 6, true], ["godeye", 50, 50, 0.6], ["blackwater", 50, 95, 0.78], ["cultist", 50, 88, 0.36], ["cultist", 22, 92, 0.28], ["cultist", 78, 92, 0.28, 0, true]],
	"tide": [["wave_tide", 50, 50, 1.16], ["rat_run", 92, 84, 0.30, 6]],
	"rat_king": [["rat_top", 50, 8, 0.62, 0], ["rat_top", 80, 20, 0.62, 45], ["rat_top", 92, 50, 0.62, 90], ["rat_top", 80, 80, 0.62, 135], ["rat_top", 50, 92, 0.62, 180],
		["rat_top", 20, 80, 0.62, 225], ["rat_top", 8, 50, 0.62, 270], ["rat_top", 20, 20, 0.62, 315], ["crown", 50, 48, 0.44]],
	"great_crow": [["great_crow", 50, 44, 1.04], ["crow_up", 18, -20, 0.22, -10], ["crow_down", 96, -22, 0.16, 6, true], ["crow_up", 116, 74, 0.2, 4, true],
		["crow_down", -16, 74, 0.22, -4]],
}

signal done

var _t := -1.0
var _title := ""
var _task := -1
var _cut := {}
var _blood: Texture2D
var _plate: Texture2D
var _glory: Array[Texture2D] = []
var _words: Texture2D
var _words_box := Rect2()
var _halves: Array[Control] = []
var _struck := 0
var _haste := 1.0
var _fire: Array = [[], []]       # per side, its drawings
var _rows: Array = [[], []]       # per side, [rearing, bowed]


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 60
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for k in 2:
		var half := Control.new()
		half.clip_contents = true
		half.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(half)
		var page := Control.new()
		page.mouse_filter = MOUSE_FILTER_IGNORE
		page.draw.connect(_draw_page.bind(page))
		half.add_child(page)
		_halves.append(half)
	hide()


func playing() -> bool:
	return _t >= 0.0


## `hasted`: a press in the picker that dealt it already asked for the rest fast (P2).
func play(key: String, title: String, hasted := false) -> void:
	if playing() or not PLATES.has(key):
		return
	_title = title
	_t = 0.0
	_struck = 0
	_haste = HASTE if hasted else 1.0
	_fire = [[], []]
	_rows = [[], []]
	_plate = null
	_blood = null
	_glory.clear()
	_words = null
	_halves[0].position = Vector2.ZERO
	_halves[1].position = Vector2.ZERO
	# Straight after a legendary is chosen the street is still stopped and dark
	# under the picker: the block is already down.
	if get_tree().paused:
		_t = DROP
	show()
	get_tree().paused = true
	Engine.time_scale = 1.0
	Emblems.prime(title)
	var px := Woodcut.pixel_scale(self) * size.y / 720.0
	_task = WorkerThreadPool.add_task(_cut_plate.bind(PLATES[key], title, px))


func _cut_plate(items: Array, title: String, px: float) -> void:
	_cut.plate = Emblems.image(Emblems.svg(BOX, Emblems.figure(items, Vector2(50, 50), 1.0)), px * 3.5)
	_cut.words = Emblems.line(title, 64.0, px)
	_cut.blood = Blood.cut(px)
	_cut.glory = [_rays(0, px), _rays(1, px)]
	_cut.fire = []
	_cut.rows = []
	for side in 2:
		var drawings := []
		for f in FIRE_FRAMES:
			drawings.append(_flames(side, f, px))
		_cut.fire.append(drawings)
		_cut.rows.append([_kneelers(side, "rat_rear", px), _kneelers(side, "rat_bow", px)])


## The fire at one foot of the page: a few big tongues, tallest at the page's
## edge, each bending as it climbs and curling at the tip, some forked, with a
## bone heart low in it and black licks cut along it. Cut for the left foot;
## the right one has its own seed and is mirrored where it is drawn.
static func _flames(side: int, frame: int, px: float) -> Image:
	var body := PackedStringArray()
	var sow := 17.0 + side * 31.0
	var n := 7
	var hearts := PackedStringArray()
	var licks := PackedStringArray()
	for i in n:
		var r1 := fposmod(sin((i + sow) * 12.9898) * 43758.5453, 1.0)
		var r2 := fposmod(sin((i + sow) * 78.233 + frame * 3.1) * 24634.6345, 1.0)
		var r3 := fposmod(sin((i + sow) * 39.346 + frame * 7.7) * 11351.7071, 1.0)
		var u := (i + 0.25 * r1) / float(n)
		var w := lerpf(96.0, 150.0, r1) * (1.0 - 0.4 * u)
		var h := FIRE.y * lerpf(1.0, 0.3, pow(u, 0.75)) * lerpf(0.8, 1.05, r2)
		var x0 := -24.0 + u * FIRE.x
		# Each tongue sways one way and curls back at the tip.
		var sway := lerpf(-0.5, 0.55, r3) * w
		var phase := r2 * TAU
		var fork := r1 > 0.55 and h > 130.0
		body.append('<path d="%s" fill="%s" stroke="%s" stroke-width="3.2" stroke-linejoin="round"/>' % [
			_tongue(x0, w, h, sway, phase, fork), Emblems.RED, Emblems.INK])
		# The bone heart: low, wide at the root, leaning with its tongue.
		hearts.append('<path d="%s" fill="%s"/>' % [_tongue(x0, w, h, sway, phase, false, lerpf(0.26, 0.38, r3), 0.3), Emblems.BONE])
		# Two black licks up the tongue's flanks, tapering out toward the tip.
		for k in 2:
			var from := 0.36 + 0.12 * k
			var pts := PackedVector2Array()
			var back := PackedVector2Array()
			for j in 9:
				var t := lerpf(from, from + 0.38, j / 8.0)
				var at := _spine(x0 + w * 0.5, h, sway, phase, t) + Vector2((0.18 if k == 0 else -0.16) * w * (1.0 - t), 0.0)
				var thick := 3.4 * (1.0 - j / 8.0)
				pts.append(at - Vector2(thick, 0.0))
				back.insert(0, at + Vector2(thick, 0.0))
			licks.append('<path d="%s" fill="%s"/>' % [_path(pts + back), Emblems.INK])
	body.append_array(hearts)
	body.append_array(licks)
	# The root of the fire: a red bed along the foot of the page, torn on top.
	var bed := PackedStringArray(["M-40 6"])
	for i in 15:
		var x := -40.0 + i * (FIRE.x * 0.92 + 40.0) / 14.0
		bed.append("L%.1f %.1f" % [x, -30.0 - 20.0 * fposmod(sin((i + sow) * 91.7 + frame) * 4375.85, 1.0)])
	bed.append("L%.1f 6Z" % (FIRE.x * 0.92))
	body.append('<path d="%s" fill="%s"/>' % [" ".join(bed), Emblems.RED])
	return Emblems.image(Emblems.svg(Rect2(-44.0, -FIRE.y * 1.12 - 8.0, FIRE.x + 90.0, FIRE.y * 1.12 + 16.0), "".join(body)), px)


## Where a tongue's spine is at t (0 the root, 1 the tip).
static func _spine(x: float, h: float, sway: float, phase: float, t: float) -> Vector2:
	# An S up the tongue, then the tip hooks back hard the other way.
	var bend := sway * sin(t * PI * 1.5 + phase * 0.3) * t - sway * 1.1 * pow(maxf(0.0, t - 0.72) / 0.28, 2.0)
	return Vector2(x + bend, -h * t)


## One tongue of fire round its spine, forked at the tip where asked. With a
## reach under 1 and a thin width it is the tongue's own heart, on its spine.
static func _tongue(x0: float, w: float, h: float, sway: float, phase: float, fork: bool, reach := 1.0, thin := 1.0) -> String:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var steps := 14
	for j in steps + 1:
		var t := reach * j / float(steps)
		var at := _spine(x0 + w * 0.5, h, sway, phase, t)
		var half := w * 0.5 * thin * pow(maxf(0.0, 1.0 - t / reach), 0.85) * (1.0 + 0.16 * sin(t * 9.0 + phase))
		left.append(at - Vector2(half, 0.0))
		right.insert(0, at + Vector2(half, 0.0))
	if fork:
		# A second, shorter tip breaks off the far side two thirds up.
		var at := _spine(x0 + w * 0.5, h, sway, phase, 0.62)
		var tip := at + Vector2(-sway * 0.9 + w * 0.42, -h * 0.26)
		right.insert(right.size() - int(steps * 0.62), tip)
	return _path(left + right)


## The rats at one foot of the page, facing the god in the middle, in one pose.
## Drawn for the left foot; the right one is mirrored where it is drawn.
static func _kneelers(side: int, motif: String, px: float) -> Image:
	var items := []
	for each: Array in KNEELERS[side]:
		# The motifs' feet stand near 88 of their 100 units.
		items.append([motif, each[0] + 50.0 * each[1], 132.0 - 40.0 * each[1], each[1]])
	return Emblems.image(Emblems.svg(ROW, Emblems.figure(items, Vector2(50, 50), 1.0)), px)


## The glory, cut for this block: every ray as long as it can be without meeting
## the edge above, the words below or its neighbours' business at the sides.
static func _rays(frame: int, px: float) -> Image:
	var body := PackedStringArray()
	for i in RAYS:
		var r1 := fposmod(sin(i * 12.9898 + 3.0) * 43758.5453, 1.0)
		var r2 := fposmod(sin(i * 78.233 + 1.0) * 24634.6345, 1.0)
		var a := TAU * (i + 0.5 + (r1 - 0.5) * 0.35 + frame * 0.28) / RAYS
		var dir := Vector2(cos(a), sin(a))
		var limit := minf((REACH.x if dir.y < 0.0 else REACH.y) / maxf(0.01, absf(dir.y)), REACH.z / maxf(0.01, absf(dir.x)))
		# No ray is more than twice as long as the shortest way out.
		limit = minf(limit, 330.0 + 190.0 * absf(dir.x))
		var broad := i % 2 == 0
		var tip := limit * (lerpf(0.90, 1.0, r2) if broad else lerpf(0.60, 0.74, r2))
		var side := dir.orthogonal()
		var base := 96.0
		var w := 17.0 if broad else 8.0
		var mid := lerpf(base, tip, 0.46)
		var points := PackedVector2Array([dir * base - side * w * 0.5, dir * mid - side * w, dir * tip, dir * mid + side * w * 0.92, dir * base + side * w * 0.5])
		var path := _path(points)
		body.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.1f" stroke-linejoin="miter" stroke-miterlimit="20"/>' % [path, Emblems.BONE, Emblems.BONE, 3.4 if broad else 1.2])
		if broad:
			body.append('<path d="%s" fill="%s"/>' % [path, Emblems.RED])
			# The knife's own line down the middle of it.
			var from := lerpf(base, tip, 0.34)
			var to := lerpf(base, tip, lerpf(0.72, 0.84, r1))
			body.append('<path d="%s" fill="%s"/>' % [_path(PackedVector2Array([dir * from, dir * lerpf(from, to, 0.3) + side * 2.6, dir * to, dir * lerpf(from, to, 0.3) - side * 1.6])), Emblems.INK])
	return Emblems.image(Emblems.svg(Rect2(-REACH.z - 8.0, -REACH.y - 12.0, REACH.z * 2.0 + 16.0, REACH.y * 2.0 + 24.0), "".join(body)), px)


static func _path(points: PackedVector2Array) -> String:
	var out := PackedStringArray()
	for p in points:
		out.append("%.1f %.1f" % [p.x, p.y])
	return "M" + "L".join(out) + "Z"


func _collect() -> void:
	if _task < 0:
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_blood = ImageTexture.create_from_image(_cut.blood)
	_plate = ImageTexture.create_from_image(_cut.plate)
	for cut: Image in _cut.glory:
		_glory.append(ImageTexture.create_from_image(cut))
	for side in 2:
		_fire[side] = _cut.fire[side].map(func(cut: Image) -> Texture2D: return ImageTexture.create_from_image(cut))
		_rows[side] = _cut.rows[side].map(func(cut: Image) -> Texture2D: return ImageTexture.create_from_image(cut))
	_words = ImageTexture.create_from_image(_cut.words[0])
	_words_box = _cut.words[1]


func _process(delta: float) -> void:
	if not playing():
		return
	_t += minf(delta / maxf(0.01, Engine.time_scale), 0.05) * _haste
	if _task >= 0 and Run.task_done(_task):
		_collect()
	# The emblem waits for its print; nothing is struck on an empty block.
	if _plate == null:
		_t = minf(_t, STRIKE)
	elif UiKit.reduce_motion():
		_t = maxf(_t, RED)
	var calm := UiKit.reduce_motion()
	for n in [1, 2, 3]:
		if _t >= [STRIKE, RED, BEAT][n - 1] and _struck < n and _plate != null:
			_struck = n
	var open := 0.0
	if not calm and _t > TEAR:
		open = floorf((_t - TEAR) * FPS) / FPS / (END - TEAR)
	var drop := 0.0
	if not calm and _t < DROP:
		drop = -1.0 + floorf(_t * FPS) / FPS / DROP
	modulate.a = clampf(_t / 0.15, 0.0, 1.0) * clampf((END - _t) / 0.2, 0.0, 1.0) if calm else 1.0
	var jolt := Vector2.ZERO
	var since := _t - (BEAT if _t >= BEAT else RED if _t >= RED else STRIKE)
	if not calm and _struck > 0 and since >= 0.0 and since < 0.2:
		var f := int(since * 30.0)
		jolt = Vector2(sin(f * 12.9), cos(f * 7.3)) * (9.0 if _t >= BEAT else 14.0) * (1.0 - since / 0.2) * UiKit.shake_scale()
	# The roar: the whole block shudders for a third of a second.
	var roar := _t - BEAT
	if not calm and _plate != null and roar >= 0.0 and roar < 0.34:
		var f := int(roar * 24.0)
		jolt += Vector2(sin(f * 5.1), cos(f * 9.7)) * 20.0 * (1.0 - roar / 0.34) * UiKit.shake_scale()
	var middle := size.y * 0.5
	for k in 2:
		var away := (-1.0 if k == 0 else 1.0) * middle * 1.15 * open * open
		_halves[k].size = Vector2(size.x, middle)
		_halves[k].position = Vector2(0, (0.0 if k == 0 else middle) + away + drop * size.y)
		var page: Control = _halves[k].get_child(0)
		page.position = Vector2(0, 0.0 if k == 0 else -middle) + jolt
		page.size = size
		page.queue_redraw()
	if _t >= END:
		_finish()


func _draw_page(page: Control) -> void:
	var view := size
	page.draw_rect(Rect2(-40, -40, view.x + 80, view.y + 80), Woodcut.INK_COLOR)
	var k := view.y / 720.0
	# Cut rays left standing in the black, turning once every quarter second.
	var centre := Vector2(view.x * 0.5, CENTRE_Y * k)
	if _plate != null and _t >= (RISE if not UiKit.reduce_motion() else STRIKE):
		if _t >= RED:
			var grown := 1.0
			if not UiKit.reduce_motion():
				# The glory opens a step at a time, to its full length and no further.
				grown = 0.78 if _t < BEAT else [0.84, 0.90, 0.95, 0.98, 1.0][clampi(int((_t - BEAT) * 6.0), 0, 4)] as float
			var half := Vector2(REACH.z + 8.0, REACH.y + 12.0) * k * grown
			page.draw_texture_rect(_glory[int(_t * 4.0) % 2 if not UiKit.reduce_motion() else 0], Rect2(centre - half, half * 2.0), false)
		var s := 3.1 * k * (1.16 if _t >= STRIKE and _t < STRIKE + 0.09 and not UiKit.reduce_motion() else 1.0) * (1.06 if _t >= RED and _t < RED + 0.09 and not UiKit.reduce_motion() else 1.0)
		var up := Vector2.ZERO
		if _t < STRIKE and not UiKit.reduce_motion():
			# Up out of the black a drawing at a time, a little past its place.
			var x := floorf((_t - RISE) * FPS) / FPS / (STRIKE - RISE)
			up.y = (1.0 - x) * (1.0 - x) * 330.0 * k - (14.0 * k if x > 0.8 else 0.0)
			s *= lerpf(0.82, 1.0, x)
		if not UiKit.reduce_motion() and _t >= BEAT and _t < BEAT + 0.12:
			s *= 1.09
		page.draw_texture_rect(_plate, Rect2(centre + up + (BOX.position - Vector2(50, 50)) * s, BOX.size * s), false)
		if _t >= STRIKE + 0.17 or UiKit.reduce_motion():
			var at := Vector2(view.x * 0.5 - (_words_box.size.x - 12.0) * 0.5 * k, view.y * 0.5 + 292.0 * k)
			page.draw_texture_rect(_words, Rect2(at + _words_box.position * k, _words_box.size * k), false)
	_draw_fire(page, view, k)
	# The torn edges of the block.
	for edge: float in ([0.0, 0.5, 1.0] if _t > TEAR else [0.0, 1.0]):
		for side: float in ([-1.0, 1.0] if edge == 0.5 else [1.0 - 2.0 * edge]):
			var points := PackedVector2Array()
			for i in 73:
				var x := view.x * i / 72.0
				points.append(Vector2(x, view.y * edge + side * (4.0 + 13.0 * fposmod(sin(i * 12.9898 + edge * 7.0 + side) * 43758.5, 1.0)) * k))
			page.draw_polyline(points, Woodcut.BONE_COLOR, 2.4 * k)
	_draw_kneelers(page, view, k)
	if _t >= RED and _blood != null and not UiKit.reduce_motion():
		Blood.draw(page, _blood, view, floori((minf(_t, TEAR) - RED) * FPS))


## The page burning at both feet, and the swarm before it: rearing up as the
## fire takes, down on their faces at the roar. The right foot is drawn in a
## mirror, so its fire climbs that edge and its rats face the god too.
func _draw_fire(page: Control, view: Vector2, k: float) -> void:
	if _t < RED or _fire[0].is_empty() or UiKit.reduce_motion():
		return
	# It takes a step at a time, leaps at the roar and settles back.
	var grown := [0.34, 0.5, 0.64, 0.76, 0.86, 0.93, 1.0][clampi(int((_t - RED) * FPS), 0, 6)] as float
	if _t >= BEAT and _t < BEAT + 0.25:
		grown = 1.2 if _t < BEAT + 0.12 else 1.1
	var f := int(_t * 8.0) % FIRE_FRAMES
	var box := Rect2(-44.0, -FIRE.y * 1.12 - 8.0, FIRE.x + 90.0, FIRE.y * 1.12 + 16.0)
	for side in 2:
		if side == 1:
			page.draw_set_transform(Vector2(view.x, 0.0), 0.0, Vector2(-1.0, 1.0))
		var h := box.size.y * k * grown
		page.draw_texture_rect(_fire[side][f], Rect2(Vector2(box.position.x * k, view.y + 8.0 * k * grown - h), Vector2(box.size.x * k, h)), false)
	page.draw_set_transform(Vector2.ZERO)


## The swarm at both feet: rearing up as the fire takes, down on their faces at
## the roar. In front of the block's torn foot, their feet on the page's edge.
func _draw_kneelers(page: Control, view: Vector2, k: float) -> void:
	if _t < KNEEL or _rows[0].is_empty() or UiKit.reduce_motion():
		return
	var down := _t >= BEAT
	var rise := 1.0 if down else clampf(floorf((_t - KNEEL) * FPS) / FPS / 0.17, 0.0, 1.0)
	for side in 2:
		if side == 1:
			page.draw_set_transform(Vector2(view.x, 0.0), 0.0, Vector2(-1.0, 1.0))
		var foot := view.y - (ROW.position.y + ROW.size.y) * k + (1.0 - rise) * 60.0 * k
		page.draw_texture_rect(_rows[side][1 if down else 0], Rect2(Vector2(ROW.position.x * k, foot), ROW.size * k), false)
	page.draw_set_transform(Vector2.ZERO)


func _input(event: InputEvent) -> void:
	if not playing():
		return
	var pressed: bool = (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) and event.is_pressed()
	if pressed and _t > DROP:
		_haste = HASTE
	if pressed or event.is_action_type():
		get_viewport().set_input_as_handled()


func _finish() -> void:
	_t = -1.0
	hide()
	get_tree().paused = false
	done.emit()


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
