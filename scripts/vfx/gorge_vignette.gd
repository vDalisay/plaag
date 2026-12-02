extends Control
## Gorging, as the Colony sees it: a woodcut mouth closes round the screen. Two
## rows of hand-cut teeth come in from the top and bottom edges, rat heads, snouts
## and claws crawl in from the sides, red strokes flare between them, and every
## bite the Lead Rat takes snaps them shut and back. Drawn at 12 fps in three
## inks, under the HUD; it grows with Colony.gorge_intensity and is gone within
## half a second of the last bite. Reduced motion keeps it still and thin; FX
## Reduced leaves the rats out.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const FPS := 12.0
const GONE := 0.45
## [motif, side (-1 left, 1 right), height 0..1, size, turn, from which strength on]
const RATS := [
	["rat_head", -1, 0.30, 1.30, 4.0, 0.16], ["rat_head", 1, 0.66, 1.36, -6.0, 0.26],
	["snout", -1, 0.60, 1.05, 10.0, 0.40], ["snout", 1, 0.34, 1.10, -8.0, 0.34],
	["rat_head", -1, 0.86, 1.10, -22.0, 0.62], ["rat_head", 1, 0.10, 1.05, 26.0, 0.56],
	["snout", -1, 0.09, 0.95, 24.0, 0.74], ["snout", 1, 0.90, 1.00, -24.0, 0.70],
]
const BOX := Rect2(-15, -15, 130, 130)

static var _cut := {}           # motif -> Texture2D, shared by every Round

var _strength := 0.0            # 0..1, what is drawn
var _snap := 0.0                # 1 at the bite, then back
var _beat := 0
var _clock := 0.0
var _frame := -1
var _task := -1
var _prints := {}
var _wound := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hide()
	if _cut.is_empty():
		_task = WorkerThreadPool.add_task(_print_rats)


func _print_rats() -> void:
	for motif: String in ["rat_head", "snout"]:
		_prints[motif] = Emblems.image(Emblems.svg(BOX, Emblems.figure([[motif, 50, 50, 1.0]], Vector2(50, 50), 1.0)), 2.6)


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


## The Lead Rat's teeth close.
func bite() -> void:
	_snap = 1.0
	_beat += 1


## A blow on the Lead Rat: red cuts in from every edge for a moment.
func wound() -> void:
	_wound = 1.0


func follow(intensity: float, delta: float) -> void:
	var want := clampf((intensity - 0.24) / 0.66, 0.0, 1.0)
	var real := delta / maxf(0.05, Engine.time_scale)
	_strength = move_toward(_strength, want, real * (3.2 if want > _strength else 1.0 / GONE))
	_snap = maxf(0.0, _snap - real * 5.0)
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		for motif: String in _prints:
			_cut[motif] = ImageTexture.create_from_image(_prints[motif])
	_wound = maxf(0.0, _wound - real * 3.2)
	if _strength <= 0.0 and _wound <= 0.0:
		if visible:
			hide()
		return
	show()
	_clock += real
	var frame := floori(_clock * FPS)
	if frame != _frame:
		_frame = frame
		queue_redraw()


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


func _draw() -> void:
	var calm := UiKit.reduce_motion()
	var k := size.y / 720.0
	var snap := 0.0 if calm else [1.0, 0.55, 0.2, 0.0, 0.0, 0.0][clampi(int((1.0 - _snap) * 5.0), 0, 5)] as float
	var grown := 0.35 * _strength if calm else _strength
	if _wound > 0.0 and not calm:
		_strokes(k, 0.55 + 0.6 * _wound, calm)
	_strokes(k, grown, calm)
	if _strength <= 0.0:
		return
	if Settings.effects_level >= 1:
		_rats(k, grown, snap, calm)
	var deep := (lerpf(0.0, 62.0, grown) + snap * 34.0 * grown) * k
	_jaw(k, deep, false, grown)
	_jaw(k, deep * 0.86, true, grown)


## A gum of black with teeth cut out of it, bone with a black shadow side.
func _jaw(k: float, deep: float, lower: bool, grown: float) -> void:
	if deep < 2.0:
		return
	var w := size.x
	var teeth := 30
	var flip := -1.0 if lower else 1.0
	var base := size.y if lower else 0.0
	var gum := PackedVector2Array([Vector2(-20, base - flip * 20.0)])
	var tops: Array[float] = []
	for i in teeth + 1:
		var across := absf(i / float(teeth) - 0.5) * 2.0
		# The mouth is a mouth: the corners close first.
		var line := deep * lerpf(0.52, 1.5, across * across) * (0.86 + 0.28 * _rand(i, 3.0 + float(lower)))
		tops.append(line)
		gum.append(Vector2(w * i / teeth, base + flip * line * 0.62))
	gum.append(Vector2(w + 20, base - flip * 20.0))
	draw_colored_polygon(gum, Woodcut.INK_COLOR)
	for i in teeth:
		var pair := i == teeth / 2 or i == teeth / 2 - 1
		var x0 := w * (i + 0.07) / teeth
		var x1 := w * (i + 0.93) / teeth
		var root0 := base + flip * tops[i] * 0.48
		var root1 := base + flip * tops[i + 1] * 0.48
		var lean := (_rand(i, 5.0 + float(lower)) - 0.5) * 20.0 * k
		var long := (tops[i] + tops[i + 1]) * 0.5 * (0.55 + 0.55 * _rand(i, 7.0 + float(lower))) * (1.9 if pair else 1.0)
		var tip_x := (x0 + x1) * 0.5 + lean
		var tip_y := (root0 + root1) * 0.5 + flip * long
		var bulge := (x1 - x0) * 0.10
		var tooth := PackedVector2Array([Vector2(x0, root0), Vector2(x0 - bulge, lerpf(root0, tip_y, 0.42)),
			Vector2(tip_x - (x1 - x0) * (0.26 if pair else 0.07), tip_y), Vector2(tip_x + (x1 - x0) * (0.22 if pair else 0.05), tip_y + flip * 2.0 * k),
			Vector2(x1 + bulge, lerpf(root1, tip_y, 0.40)), Vector2(x1, root1)])
		var rim := PackedVector2Array()
		var mid := Vector2((x0 + x1) * 0.5, (root0 + tip_y) * 0.5)
		for p in tooth:
			rim.append(p + (p - mid).normalized() * 3.6 * k)
		draw_colored_polygon(rim, Woodcut.INK_COLOR)
		draw_colored_polygon(tooth, Woodcut.BONE_COLOR)
		# The shadow side and a cut or two down the tooth.
		draw_colored_polygon(PackedVector2Array([Vector2(x1, root1), Vector2(x1 + bulge, lerpf(root1, tip_y, 0.40)),
			Vector2(tip_x + 1.0, tip_y), Vector2(lerpf(x0, x1, 0.70), lerpf(root1, tip_y, 0.34))]), Woodcut.INK_COLOR)
		var cut_x := lerpf(x0, x1, 0.30 + 0.2 * _rand(i, 9.0))
		draw_colored_polygon(PackedVector2Array([Vector2(cut_x - 1.6 * k, root0), Vector2(cut_x + 1.6 * k, root0),
			Vector2(lerpf(cut_x, tip_x, 0.6), lerpf(root0, tip_y, 0.5))]), Woodcut.INK_COLOR)
		# Blood runs off every other tooth.
		if _rand(i, 11.0 + float(lower)) < grown * 0.7:
			var run := long * (0.35 + 0.5 * _rand(i, _beat % 7))
			draw_colored_polygon(PackedVector2Array([Vector2(tip_x - 5.0 * k, tip_y - flip * long * 0.25), Vector2(tip_x + 5.0 * k, tip_y - flip * long * 0.25),
				Vector2(tip_x + 2.4 * k, tip_y + flip * run * 0.5), Vector2(tip_x, tip_y + flip * run), Vector2(tip_x - 2.4 * k, tip_y + flip * run * 0.5)]), Woodcut.RED_COLOR)


## Rats push their heads in at the sides, worrying at what is in front of them.
func _rats(k: float, grown: float, snap: float, calm: bool) -> void:
	for i in RATS.size():
		var rat: Array = RATS[i]
		if grown < float(rat[5]) or not _cut.has(rat[0]):
			continue
		var side := float(rat[1])
		var share := clampf((grown - float(rat[5])) / 0.28, 0.0, 1.0)
		var jig := Vector2.ZERO if calm else Vector2(_rand(_frame / 2, i) - 0.5, _rand(_frame / 2, i + 20.0) - 0.5) * 12.0 * k
		var into := (lerpf(-60.0, 62.0, share) + snap * 24.0) * k
		var at := Vector2(size.x if side > 0.0 else 0.0, size.y * float(rat[2])) + Vector2(-side * into, 0.0) + jig
		var s := float(rat[3]) * k
		var turn := deg_to_rad(float(rat[4]) + (0.0 if calm else (14.0 if _frame % 4 < 2 else -4.0) * (0.4 + snap)))
		draw_set_transform(at, turn, Vector2(-side * s, s) * 1.35)
		draw_texture_rect(_cut[rat[0]], Rect2(BOX.position - Vector2(62, 50), BOX.size), false)
	draw_set_transform(Vector2.ZERO)


## Red cuts and claw rakes in from the edges, struck anew with every pose.
func _strokes(k: float, grown: float, calm: bool) -> void:
	var n := int(26.0 * grown)
	var pose := 0 if calm else _frame / 2
	var middle := size * 0.5
	for i in n:
		var turn := TAU * _rand(i, 31.0) + (0.0 if calm else 0.1 * _rand(pose, i))
		var dir := Vector2(cos(turn), sin(turn))
		# From the screen's edge inwards.
		var reach := minf(middle.x / maxf(absf(dir.x), 0.001), middle.y / maxf(absf(dir.y), 0.001))
		var long := lerpf(60.0, 170.0, _rand(i, 41.0 + pose)) * k * (0.5 + 0.6 * grown)
		var out := middle + dir * (reach + 12.0)
		var tip := middle + dir * (reach - long) + dir.orthogonal() * (_rand(i, 51.0 + pose) - 0.5) * 50.0 * k
		var wide := lerpf(4.0, 13.0, _rand(i, 61.0)) * k
		var bone := i % 5 == 0
		var side := dir.orthogonal() * wide
		draw_colored_polygon(PackedVector2Array([out + side * 1.8, tip - dir * 8.0 * k, out - side * 1.8]), Woodcut.INK_COLOR)
		draw_colored_polygon(PackedVector2Array([out + side, tip, out - side]), Woodcut.BONE_COLOR if bone else Woodcut.RED_COLOR)
