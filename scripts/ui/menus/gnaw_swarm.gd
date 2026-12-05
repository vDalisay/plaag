## The swarm at the ESC menu's torn edge (gnaw_menu.gd draws it): small rats gnawing
## between and behind the five great heads, and red eyes in pairs looking out of the
## black, thickest at the edge and thinning to the left, never near the menu's words,
## the run's marks or the Perk tokens. All of it rides the edge, so it comes in with
## the gnawing and goes back with it; the eyes open as the black comes in, shut as it
## goes, and some blink or open and shut on the 12 fps beat. Reduced motion: still
## eyes, still rats.
##
## Cut in menus.py (swarm.py): swarm_bite0-5 and swarm_climb0-3 (the HUD head on a low
## body, lit only from the street), dark_* (eye pairs: front, wide, turned to the street;
## _h half shut; _lit with the lit rim of an ear, a cheek, a snout). Every drawing is
## printed into one atlas on the worker pool, the rats behind the heads also in two
## darker prints (MenuArt's dim 1 and 2: their light fades into the dark), so the eyes
## and the rats behind are one batch and the rats in front another.
extends RefCounted

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

## Print sizes, as a share of the page's pixel scale: the largest a rat or a pair is drawn.
const RAT_PRINT := 0.86
const EYE_PRINT := 1.0
const BITES := [["swarm_bite0", "swarm_bite1", "swarm_bite2", "swarm_bite1"], ["swarm_bite3", "swarm_bite4", "swarm_bite5", "swarm_bite4"]]
const CLIMBS := [["swarm_climb0", "swarm_climb1"], ["swarm_climb2", "swarm_climb3"]]
const EYES := [["dark_front", "dark_front_h"], ["dark_wide", "dark_wide_h"], ["dark_turn", "dark_turn_h"],
	["dark_front_lit", "dark_front_lit_h"], ["dark_wide_lit", "dark_wide_lit_h"], ["dark_turn_lit", "dark_turn_lit_h"]]
## The point of a drawing that is set on its place: a biter's neck, a climber's middle.
const BITE_PIN := Vector2(84, 40)
const CLIMB_PIN := Vector2(40, 44)
## Where a biter's teeth meet, from its pin: the street's scraps fly from there.
const BITE_AT := Vector2(52, 7)
## A biter worrying the paper: back along its line and a nod, by drawing (the heads' own).
const WORRY := [0.0, 3.0, 5.0, 2.0]
const TILT := [-3.0, 0.0, 2.0, 0.0]
## A climber's scramble along its line, by drawing.
const GO := [0.0, 3.0]
## The rats, set by hand round the great heads (gnaw_menu.gd's HEADS at 0.08, 0.29, 0.5,
## 0.7, 0.9): kind (0 bite, 1 climb), kin, share of the height, offset from the edge
## (+ toward the street), scale, turn in degrees, phase, drawings a pose, print (0 lit
## from the street, 1 and 2 further into the dark).
## In front of the heads: two in each notch between them, one biting the street and one
## over it; small ones at the great jaws; a climber over the top crown.
const FRONT := [
	[0, 1, 0.192, 4.0, 0.68, 10.0, 1, 1, 0],
	[1, 0, 0.168, -8.0, 0.46, -30.0, 0, 2, 0],
	[0, 0, 0.400, 0.0, 0.74, 6.0, 3, 1, 0],
	[0, 1, 0.372, 34.0, 0.44, 26.0, 0, 2, 0],
	[0, 1, 0.606, 6.0, 0.66, 12.0, 0, 1, 0],
	[1, 0, 0.578, -6.0, 0.48, -26.0, 1, 2, 0],
	[0, 0, 0.806, 2.0, 0.7, 8.0, 2, 1, 0],
	[0, 1, 0.832, 36.0, 0.42, 30.0, 1, 2, 0],
	[0, 0, 0.134, 46.0, 0.4, 22.0, 2, 2, 0],
	[0, 1, 0.553, 52.0, 0.42, 18.0, 1, 2, 0],
	[0, 0, 0.985, 30.0, 0.52, 4.0, 3, 1, 0],
	[1, 0, 0.012, -6.0, 0.46, 30.0, 1, 3, 0],
]
## Behind the heads, half in the black: in the gaps between the heads' skulls, and deeper.
const BACK := [
	[0, 1, 0.880, 116.0, 0.46, -4.0, 0, 2, 2],
	[0, 1, 0.680, 122.0, 0.46, 10.0, 3, 2, 2],
	[1, 1, 0.470, 108.0, 0.42, -36.0, 1, 3, 2],
	[0, 1, 0.270, 114.0, 0.44, 18.0, 2, 2, 2],
	[0, 1, 0.060, 124.0, 0.46, -6.0, 0, 2, 2],
	[1, 0, 0.965, 50.0, 0.5, -20.0, 1, 3, 1],
	[0, 0, 0.775, 56.0, 0.56, 4.0, 3, 2, 1],
	[0, 0, 0.565, 62.0, 0.52, 14.0, 2, 2, 1],
	[1, 0, 0.370, 52.0, 0.5, -30.0, 0, 3, 1],
	[0, 0, 0.150, 60.0, 0.55, 8.0, 1, 2, 1],
]
## The eyes: how many tries, how many at most, where they start from the edge.
const EYE_TRIES := 5200
const EYE_MAX := 900
const EYE_NEAR := 34.0
## The clear field round the menu's words, marks and tokens: nothing inside the first
## margin, then fewer and fewer out to the second, by each pair's own lot.
const CLEAR := 18.0
const THIN := 60.0

var atlas: Texture2D
var _cells := {}                    # print key -> its rect in the atlas, in pixels
var _boxes := {}                    # print key -> its piece's box in its own units
var _size := Vector2.ZERO           # the page the layout was made for
# the eyes, one entry a pair: distance in from the edge, height, scale, drawing (EYES),
# mirrored, tone, blink kind (0 steady, 1 open and shut, 2 stares), its period, its
# phase, how long it is shut (kind 1), the drawing it opens on as the black comes in,
# the one it shuts on as it goes back, its lot against the clear field.
var _ed := PackedFloat32Array()
var _ey := PackedFloat32Array()
var _es := PackedFloat32Array()
var _ek := PackedByteArray()
var _ef := PackedByteArray()
var _et := PackedFloat32Array()
var _eb := PackedByteArray()
var _ep := PackedInt32Array()
var _eo := PackedInt32Array()
var _eoff := PackedInt32Array()
var _ein := PackedByteArray()
var _eout := PackedByteArray()
var _elot := PackedFloat32Array()


# ---------------------------------------------------------------------- printing
static func _key(piece: String, dim: int) -> String:
	return piece if dim == 0 else "%s~%d" % [piece, dim]


## The prints the atlas needs: [key, piece, px a unit, dim].
static func jobs(ps: float) -> Array:
	var want := {}
	for r: Array in FRONT + BACK:
		var frames: Array = BITES[int(r[1])] if int(r[0]) == 0 else CLIMBS[int(r[1])]
		for n: String in frames:
			want[_key(n, int(r[8]))] = [n, int(r[8])]
	var out: Array = []
	for k: String in want:
		out.append([k, want[k][0], ps * RAT_PRINT, want[k][1]])
	for pair: Array in EYES:
		for n: String in pair:
			out.append([n, n, ps * EYE_PRINT, 0])
	return out


## Lays the prints out in one image (shelves, tallest first) with room round each for
## the mipmaps. Safe off the main thread; returns the image.
func pack(images: Dictionary) -> Image:
	var keys: Array = images.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return (images[a] as Image).get_height() > (images[b] as Image).get_height())
	var pad := 6
	var width := 1024
	for k: String in keys:
		width = maxi(width, (images[k] as Image).get_width() + pad * 2)
	var x := 0
	var y := 0
	var shelf := 0
	var at := {}
	for k: String in keys:
		var img: Image = images[k]
		var w := img.get_width() + pad * 2
		if x + w > width:
			x = 0
			y += shelf
			shelf = 0
		at[k] = Vector2i(x + pad, y + pad)
		x += w
		shelf = maxi(shelf, img.get_height() + pad * 2)
	var height := y + shelf
	var out := Image.create_empty(width, maxi(4, height), false, Image.FORMAT_RGBA8)
	var cells := {}
	for k: String in keys:
		var img: Image = images[k]
		img.convert(Image.FORMAT_RGBA8)
		out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), at[k])
		cells[k] = Rect2(Vector2(at[k]), Vector2(img.get_size()))
	out.generate_mipmaps()
	_cells = cells
	return out


func set_atlas(image: Image) -> void:
	atlas = ImageTexture.create_from_image(image)
	for k: String in _cells:
		_boxes[k] = MenuArt.box(k.get_slice("~", 0))


# ---------------------------------------------------------------------- the eyes
## Places the eyes for a page of `size` whose black, whole, reaches `full`.
func layout(size: Vector2, full: float) -> void:
	if size == _size:
		return
	_size = size
	var rng := RandomNumberGenerator.new()
	rng.seed = 1349
	_place_eyes(rng, size, full)


## How thick the eyes stand at `d` in from the edge: thickest just behind the heads,
## falling away to the left, and in packs with darker gaps between.
func _thick(d: float, y: float, full: float, packs: Array) -> float:
	var fall := full * 0.15
	var t := exp(-maxf(0.0, d - EYE_NEAR - 20.0) / fall)
	var p := 0.0
	for c: Vector3 in packs:
		p = maxf(p, 1.0 - Vector2(d, y).distance_to(Vector2(c.x, c.y)) / c.z)
	return t * (0.18 + 0.82 * sqrt(clampf(p, 0.0, 1.0)))


func _place_eyes(rng: RandomNumberGenerator, size: Vector2, full: float) -> void:
	var packs: Array = []
	for k in 26:
		packs.append(Vector3(rng.randf_range(EYE_NEAR, minf(full, 460.0)), rng.randf_range(-20.0, size.y + 20.0), rng.randf_range(44.0, 104.0)))
	var cell := 12.0
	var grid := {}
	var placed: Array = []        # [d, y, s, lit, room]
	for t in EYE_TRIES:
		if placed.size() >= EYE_MAX:
			break
		var d := EYE_NEAR + pow(rng.randf(), 1.4) * (full - EYE_NEAR)
		var y := rng.randf_range(6.0, size.y - 6.0)
		if rng.randf() > _thick(d, y, full, packs):
			continue
		var u := clampf((d - EYE_NEAR) / 300.0, 0.0, 1.0)
		var s := lerpf(1.0, 0.42, sqrt(u)) * rng.randf_range(0.82, 1.12)
		var lit := d < 110.0 and rng.randf() < lerpf(0.5, 0.15, clampf((d - EYE_NEAR) / 76.0, 0.0, 1.0))
		var wx := 10.0 * (1.55 if lit else 1.0)
		var hy := 4.4 * (2.7 if lit else 1.0)
		# each pair keeps its own room, so the crowd never settles into rows
		var room := rng.randf_range(0.8, 1.7) if not lit else 1.0
		var g := Vector2i(floori(d / cell), floori(y / cell))
		var free := true
		for gx in range(g.x - 5, g.x + 6):
			for gy in range(g.y - 5, g.y + 6):
				for o: Array in grid.get(Vector2i(gx, gy), []):
					var ss: float = s * room + float(o[2]) * float(o[4])
					var ox := (d - float(o[0])) / (wx * ss)
					var oy := (y - float(o[1])) / (hy * ss)
					if ox * ox + oy * oy < 1.0:
						free = false
						break
				if not free:
					break
			if not free:
				break
		if not free:
			continue
		var e := [d, y, s, lit, room]
		placed.append(e)
		if not grid.has(g):
			grid[g] = []
		grid[g].append(e)
	var n := placed.size()
	_ed.resize(n); _ey.resize(n); _es.resize(n); _et.resize(n); _elot.resize(n)
	_ek.resize(n); _ef.resize(n); _eb.resize(n); _ein.resize(n); _eout.resize(n)
	_ep.resize(n); _eo.resize(n); _eoff.resize(n)
	for i in n:
		var e: Array = placed[i]
		var d: float = e[0]
		var lit: bool = e[3]
		var u := clampf((d - EYE_NEAR) / 320.0, 0.0, 1.0)
		_ed[i] = d
		_ey[i] = e[1]
		_es[i] = e[2]
		var r := rng.randf()
		var kind := 0 if r < 0.55 else (1 if r < 0.75 else 2)
		_ek[i] = kind + (3 if lit else 0)
		_ef[i] = 1 if not lit and rng.randf() < 0.4 else 0
		# bright near the edge, dim further in; a lit rim further in is dimmer too
		var b := rng.randf()
		var bright := lerpf(0.62, 0.1, u)
		if lit:
			_et[i] = 1.0 if d < 70.0 else 0.72
		else:
			_et[i] = 1.0 if b < bright else (0.7 if b < bright + 0.4 else 0.46)
		var k := rng.randf()
		_eb[i] = 0 if k < 0.66 else (1 if k < 0.94 else 2)
		_ep[i] = rng.randi_range(14, 50) if _eb[i] == 1 else rng.randi_range(34, 120)
		_eoff[i] = rng.randi_range(8, 56)
		_eo[i] = rng.randi_range(0, 400)
		_ein[i] = rng.randi_range(0, 4) if d < 120.0 else rng.randi_range(1, 5)
		_eout[i] = rng.randi_range(0, 2)
		_elot[i] = rng.randf()


# ---------------------------------------------------------------------- drawing
## Whether page point `p` (with `r` round it) lies in the clear field of the menu's
## parts; `lot` 0..1 decides in the thinning ring.
static func cleared(p: Vector2, r: float, lot: float, keep: Array) -> bool:
	for k: Rect2 in keep:
		var dx := maxf(maxf(k.position.x - p.x, p.x - k.end.x), 0.0)
		var dy := maxf(maxf(k.position.y - p.y, p.y - k.end.y), 0.0)
		var dist := sqrt(dx * dx + dy * dy) - r
		if dist < CLEAR:
			return true
		if dist < THIN and lot > (dist - CLEAR) / (THIN - CLEAR):
			return true
	return false


## Whether a rat set at `at` would reach into the clear field of the menu's parts.
func _covers(kind: int, at: Vector2, s: float, keep: Array) -> bool:
	var piece: String = BITES[0][0] if kind == 0 else CLIMBS[0][0]
	var b: Rect2 = MenuArt.box(piece)
	var r := Rect2(at + (b.position - (BITE_PIN if kind == 0 else CLIMB_PIN)) * s, b.size * s)
	for k: Rect2 in keep:
		var dx := maxf(maxf(k.position.x - r.end.x, r.position.x - k.end.x), 0.0)
		var dy := maxf(maxf(k.position.y - r.end.y, r.position.y - k.end.y), 0.0)
		if dx * dx + dy * dy < CLEAR * CLEAR:
			return true
	return false


## The lid of pair `i` at this drawing: 0 open, 1 half, 2 shut.
func _lid(i: int, step: int, state: String, drawing: int, still: bool) -> int:
	if state == "opening":
		if drawing < _ein[i]:
			return 2
		if drawing == _ein[i]:
			return 1
	elif state == "closing":
		var k := drawing - 1
		if k > _eout[i]:
			return 2
		if k == _eout[i]:
			return 1
	if still or state == "open":
		return 0
	match _eb[i]:
		0:
			var l := posmod(step + _eo[i], _ep[i])
			return 1 if l == 0 or l == 2 else (2 if l == 1 else 0)
		1:
			var on := _ep[i]
			var l := posmod(step + _eo[i], on + _eoff[i])
			if l >= on:
				return 2
			return 1 if l == 0 or l == on - 1 else 0
	return 0


## The eyes and the rats behind the heads, under the heads.
func draw_back(ci: CanvasItem, edge: float, height: float, ps: float, step: int, state: String, drawing: int, still: bool, keep: Array) -> void:
	if atlas == null:
		return
	var snap := maxf(ps, 0.01)
	for i in _ed.size():
		var x := edge - _ed[i]
		if x < -30.0:
			continue
		var lid := _lid(i, step, state, drawing, still)
		if lid == 2:
			continue
		var p := Vector2(x, _ey[i])
		if cleared(p, 10.0 * _es[i], _elot[i], keep):
			continue
		var piece: String = EYES[_ek[i]][lid]
		var b: Rect2 = _boxes[piece]
		var s := _es[i] / EYE_PRINT
		p = (p * snap).round() / snap
		ci.draw_set_transform(p, 0.0, Vector2(-s if _ef[i] == 1 else s, s))
		var t := _et[i]
		ci.draw_texture_rect_region(atlas, Rect2(b.position * EYE_PRINT, b.size * EYE_PRINT), _cells[piece], Color(t, t, t))
	_draw_rats(ci, BACK, edge, height, step, state, still, keep, -1.0)


## The rats in front of the heads.
func draw_front(ci: CanvasItem, edge: float, height: float, step: int, state: String, still: bool, keep: Array) -> void:
	if atlas == null:
		return
	_draw_rats(ci, FRONT, edge, height, step, state, still, keep, 1.0)


## `side` 1: the table's offsets are toward the street; -1: in from the edge.
func _draw_rats(ci: CanvasItem, table: Array, edge: float, height: float, step: int, state: String, still: bool, keep: Array, side: float) -> void:
	for r: Array in table:
		var kind: int = r[0]
		var at := Vector2(edge + float(r[3]) * side, height * float(r[2]))
		if at.x < -160.0:
			continue
		var s: float = r[4]
		if _covers(kind, at, s, keep):
			continue
		var a := deg_to_rad(float(r[5]))
		var rate: int = r[7]
		var piece := ""
		var pin := BITE_PIN
		if kind == 0:
			var f := 0 if still else (step / rate + int(r[6])) % 4
			piece = BITES[int(r[1])][f]
			if not still:
				at += Vector2.from_angle(a) * -WORRY[f] * s * (1.0 if state != "closing" else -1.0)
				a += deg_to_rad(TILT[f])
		else:
			var f := 0 if still else (step / rate + int(r[6])) % 2
			piece = CLIMBS[int(r[1])][f]
			pin = CLIMB_PIN
			if not still:
				at += Vector2.from_angle(a) * GO[f] * s
		var key := _key(piece, int(r[8]))
		var b: Rect2 = _boxes[key]
		ci.draw_set_transform(at, a, Vector2(s, s))
		ci.draw_texture_rect_region(atlas, Rect2(b.position - pin, b.size), _cells[key])
	ci.draw_set_transform(Vector2.ZERO)


## Where the biters in front tear the street this drawing (for the scraps): [page point, scale].
func bites(edge: float, height: float, step: int) -> Array:
	var out: Array = []
	for r: Array in FRONT:
		if int(r[0]) != 0:
			continue
		if (step / int(r[7]) + int(r[6])) % 4 != 2:
			continue
		var s: float = r[4]
		var a := deg_to_rad(float(r[5]))
		out.append([Vector2(edge + float(r[3]), height * float(r[2])) + BITE_AT.rotated(a) * s, s])
	return out
