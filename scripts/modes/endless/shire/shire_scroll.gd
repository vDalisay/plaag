extends RefCounted
## The Shire as a printed scroll map (docs/adr/0011, the user's decision of
## 2026-12-09; their reference docs/reference/woodcut/shire_scroll_map_by_the_user.png).
## One sheet of cold pale paper, rolled at both ends, torn black along its top and
## foot, printed in our inks: each Area a small black woodcut vignette of its
## buildings standing on the paper, white roads edged in black between them, one
## teal river with its bridges, pine clumps, ploughed patches, mountains.
##
## It is cut as one SVG in metres of the ground (x east, z south, vignettes drawn
## standing up toward the north), rasterized in tiles and laid flat on the ground
## unshaded, so the page pass prints it in its inks: black, the paper, our red (the
## church's cross, the Starstone) and the enemy's teal (the river).
##
## The gnawing is printed apart: bites torn out of a landmark's door, in stages
## (gnaw_svg()), laid over it while the Colony is at it.
##
## In the game the scroll lies on a desk (svg(true)): its margin is left bare for
## the desk's planks, and what moves or grows is printed apart (`prints`): each
## threshold's landmark, which grows while the Lead Rat stands on it, the boat at
## the jetty, and the things on the desk; and, drawn about their own origin, the
## drawings that play in turn (`anims`): chimney smoke, flags, crows, a candle's
## flame, the fires in the ruins. The things on the desk are drawn as the camera sees
## them over the desk, their heights shortened and their shadows thrown on it. The river is drawn
## whole on a ribbon in the game instead (shaders/ink/shire_river.gdshader).
##
## The Areas a run has passed lie ravaged (`ravaged`; Run.is_ravaged(), the user's
## ask of 2026-12-10, their reference docs/reference/woodcut/shire_ravaged_by_the_user.png):
## each landmark is drawn in ruins, its land laid waste (Land.waste(): dead trees and
## snags for the firs, cracked fields, burnt stubble, the ground scorched), and the
## paper wears with every one (burns bitten into its edges, an ink spill, a cup's
## ring); fires burn on in the ruins, their smoke billowing over them (the "blaze",
## "blaze_s" and "plume" anims, after the user's concept of 2026-12-10), and below the Harbour the river
## runs red (Land.BLEEDS; in the game, one of the river's own strands). A ruin and its waste
## are drawn from the dice the standing ones would have
## thrown, and the dice are put back after, so the rest of the sheet is the same
## drawing whatever has burnt. An Area whose ravage is to play (`ravaging`) is
## printed apart both ways, "<id>" and "<id>@ruin", "<id>@land" and "<id>@waste",
## for the game to burn the one into the other.

const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")

## The sheet printed: its world rect (black past the paper's torn edge), pixels a
## metre, and tiles across and down.
const SHEET := Rect2(-66.0, -31.0, 132.0, 62.0)
const PX := 56.0
const TILES := Vector2i(4, 2)
## The paper and the inks, as the page pass reads them.
const PAPER := "#e0effb"
const ROAD := "#f6fafd"
const INK := "#0d0c0b"
const RED := "#b3170f"
const TEAL := "#0d7a66"
const GLINT := "#7cc4b6"
## The light of the things on the desk, swapped in for the paper when they are printed
## apart: a key the page pass prints bone and warm grey (page.gdshader bone_key), so
## they stand in the cards' inks beside the map's cold paper (the user's ask of
## 2026-12-11). Strongly warm, which nothing else on the desk is.
const BONE_KEY := "#fff0a0"

## Pixels a metre of the prints apart: a landmark is printed at the size it grows
## to, and drawn smaller while it stands.
const PRINT_PX := 66.0
## The landmarks printed apart in the game, by the place they are the threshold of.
const MARKS := ["countryside", "harbour", "pits", "town", "nest", "starstone", "night"]
## The things on the desk, by name: where each stands (metres on the ground). They are
## drawn as the camera sees them from over the desk (_stand()), not as the map's
## pictograms are; the candle burns in the room's dark north-east corner, where its
## light shows (shire_light.gdshaderinc).
const PROPS := {"books": Vector2(-50.0, -32.0), "letters": Vector2(-27.0, -31.6), "inkwell": Vector2(30.0, -29.4),
		"candle": Vector2(47.0, -30.6), "skull": Vector2(57.6, -32.4), "lens": Vector2(-38.0, 31.8),
		"dividers": Vector2(-24.0, 31.2), "trap": Vector2(10.0, 32.4), "coins": Vector2(40.0, 30.6), "crust": Vector2(55.0, 32.2)}
## The candle's flame, metres over the desk: where its light comes from.
const CANDLE_H := 7.4
## The window's light: a thing's shadow lies this far south-east on the desk for each
## metre of its height.
const SUN := Vector2(0.5, 0.58)
## Each landmark's shadow on the paper, thrown east by the same light (the user's ask
## of 2026-12-11): the west and east ends of its foot, the foot's line, and how far
## east past its foot it reaches (metres).
const CASTS := {"town": [27.0, 50.0, 10.3, 5.0], "harbour": [-14.5, -3.0, -11.0, 2.6], "pits": [15.0, 30.0, -12.0, 4.2],
		"countryside": [-49.0, -36.0, -9.2, 3.6], "abbey": [-29.0, -18.5, 18.2, 3.2], "nest": [-50.5, -42.0, 17.2, 2.4],
		"starstone": [2.0, 10.0, 15.0, 2.8], "night": [33.0, 37.2, 18.9, 2.4]}
## Sheep at graze on the open land (each where the anim "sheep" stands).
const SHEEP := [Vector2(-32.4, -1.4), Vector2(-35.8, -0.7), Vector2(-33.6, 0.4), Vector2(9.8, -0.3), Vector2(-12.4, 8.8),
		Vector2(-15.4, 9.3), Vector2(30.2, 6.2)]

## Printed apart by svg(true): name -> {"rect": Rect2 (metres), "svg": String,
## "in": the landmark it belongs to or "", "pivot": Vector2 (metres)}. The
## landmarks by their place's id, then "boat" and the PROPS.
var prints := {}
## Drawn about their own origin by svg(true): name -> {"rect": Rect2, "frames":
## [String]}: "smoke", "flag", "crow", "flame", "blaze" (a great fire), "blaze_s" (a
## small one), "plume" (a great fire's smoke), "sheep" (grazing, its head down or
## up), "walker" and "walker_w" (a man on the roads, striding east or west).
var anims := {}
## Where the anims stand: [name, the landmark they belong to or "", Vector2]. One
## standing on a ruin printed apart belongs to "<id>@ruin".
var spots: Array = []
## The Areas drawn in ruins, and those printed both ways for their ravage to play
## (svg(true) only; the whole sheet draws them in ruins). Set before svg().
var ravaged: Array[String] = []
var ravaging: Array[String] = []

var _rng := RandomNumberGenerator.new()
var _out := PackedStringArray()
var _apart := false
var _owner := ""
var _seen := Rect2()
var _seen_any := false
## Above 0 while a drawing is thrown away for its dice (_throw()).
var _quiet := 0
## The waste printed apart, gathered over the sheet: name -> [PackedStringArray, Rect2].
var _regions := {}
## How the camera sees the thing on the desk being drawn (_stand()).
var _up := Vector2(0.0, -0.47)
var _sq := 1.0


# ---------------------------------------------------------------- the sheet
## The whole sheet as SVG (viewBox in decimetres over SHEET). `apart`: the game's
## sheet, its margin bare, with `prints`, `anims` and `spots` filled.
func svg(apart := false) -> String:
	_rng.seed = 1351
	_out.clear()
	_apart = apart
	prints.clear()
	anims.clear()
	spots.clear()
	_regions.clear()
	if apart:
		_shadow()
	else:
		_add('<rect x="0" y="0" width="%d" height="%d" fill="%s"/>' % [int(SHEET.size.x * 10), int(SHEET.size.y * 10), INK])
	_paper()
	_wear()
	for f: Array in Land.FIELDS:
		_land(f[0], _field.bind(f[0], f[1], f[2]), _waste_field.bind(f[0], f[1], f[2]))
	_river()
	_bleed()
	# Every road's black edge first, then every road's white, so where they meet
	# they run into each other.
	var paths: Array = []
	for r: Array in Land.ROADS:
		paths.append(_smooth(r, 0.6, 0.05))
	for path: Array in paths:
		_line(path, INK, 2.1)
	for path: Array in paths:
		_road(path)
	for b: Vector2 in Land.BRIDGES:
		_bridge(b)
	_grounds()
	for p: Array in Land.PINES:
		_land(p[0], _pines.bind(p[0], int(p[1]), float(p[2])), _dead_wood.bind(p[0], int(p[1]), float(p[2])))
	for m: Array in Land.MOUNTAINS:
		_mountains(m[0], float(m[1]))
	for t: Vector2 in Land.TUFTS:
		_land(t, _tuft.bind(t), _stubble.bind(t))
	for at: Vector2 in SHEEP:
		if not _wasted(at):
			_spot("sheep", at)
	for id: String in _burnt():
		_scorch(id)
	for row: Array in [["countryside", _farmstead, _farmstead_ruin], ["harbour", _harbour, _harbour_ruin],
			["pits", _church, _church_ruin], ["town", _city, _city_ruin], ["abbey", _ruins, null], ["nest", _burrow, null],
			["starstone", _ring, null], ["night", _night_tree, null]]:
		_landmark(row[0], _cast_under.bind(row[0], row[1]), _cast_under.bind(row[0], row[2]) if row[2] != null else null)
	_rolls()
	var whole := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">%s</svg>' % [
		int(SHEET.size.x * 10), int(SHEET.size.y * 10), int(SHEET.size.x * 10), int(SHEET.size.y * 10), "".join(_out)]
	if apart:
		for name: String in PROPS:
			var keep := _push(name)
			call("_" + name, PROPS[name])
			_pop(keep, name, "", PROPS[name])
			if prints.has(name):
				prints[name]["svg"] = (prints[name]["svg"] as String).replace(PAPER, BONE_KEY).replace(ROAD, BONE_KEY)
		_anim("smoke", 3, _smoke)
		_anim("flag", 3, _flag)
		_anim("crow", 2, _crow)
		_anim("flame", 4, _flame)
		_anim("blaze", 6, _blaze.bind(1.3))
		_anim("blaze_s", 6, _blaze.bind(0.75))
		_anim("plume", 6, _plume)
		_anim("sheep", 2, _sheep)
		_anim("walker", 4, _walker.bind(1.0))
		_anim("walker_w", 4, _walker.bind(-1.0))
		for name: String in _regions:
			var r: Rect2 = (_regions[name][1] as Rect2).grow(0.25)
			prints[name] = {"rect": r, "svg": _wrap(_regions[name][0], r), "in": "", "pivot": r.get_center()}
	_apart = false
	return whole


## A landmark: standing as `stand` draws it, or in ruins (`ruin`) where its Area lies
## ravaged, or both, each printed apart, where its ravage is to play.
func _landmark(id: String, stand: Callable, ruin: Variant) -> void:
	var b := Land.base(id)
	if ruin == null or not id in _burnt():
		var keep := _push(id if id in MARKS else "")
		stand.call(b)
		_pop(keep, id, "", b)
		return
	var st := _rng.state
	var keep2: Array
	if _apart and id in ravaging:
		keep2 = _push(id)
		stand.call(b)
		_pop(keep2, id, "", b)
	else:
		_throw(stand.bind(b))
	var after := _rng.state
	_rng.state = st
	var name := id + "@ruin" if _apart and id in ravaging else id
	keep2 = _push(name)
	(ruin as Callable).call(b)
	_pop(keep2, name, id if name != id else "", b)
	_rng.state = after


## A thing of the land standing at `at`: drawn by `stand`, or by `waste` where its
## Area lies ravaged, or into both its Area's prints apart ("@land" and "@waste")
## where the ravage is to play. The waste starts from the dice `stand` would have
## thrown (so dead trees stand where the firs stood), and the dice are put back as
## `stand` leaves them.
func _land(at: Vector2, stand: Callable, waste: Callable) -> void:
	var id := ""
	for w: String in _burnt():
		if Land.waste(w).has_point(at):
			id = w
	if id == "":
		stand.call()
		return
	var both := _apart and id in ravaging
	var st := _rng.state
	if both:
		var keep := _push(id + "@land")
		stand.call()
		_gather(keep, id + "@land")
	else:
		_throw(stand)
	var after := _rng.state
	_rng.state = st
	var keep2 := _push(id + "@waste") if both else []
	waste.call()
	_gather(keep2, id + "@waste")
	_rng.state = after


## Whether `at` lies in the waste of an Area drawn ravaged.
func _wasted(at: Vector2) -> bool:
	for id: String in _burnt():
		if Land.waste(id).has_point(at):
			return true
	return false


## A landmark drawn by `draw` at `b`, its shadow (CASTS) thrown on the paper first, in
## its print, so that it comes and goes and grows with it.
func _cast_under(b: Vector2, id: String, draw: Callable) -> void:
	if CASTS.has(id):
		var c: Array = CASTS[id]
		_cast_hatch(c[0], c[1], c[2], c[3], 9 if c[1] - c[0] > 14.0 else 6, id.hash())
	draw.call(b)


## A shadow on the paper east of a thing whose foot runs from `x0` to `x1` along `foot`,
## cut as a woodcut cuts one: a family of ink strokes from under the thing out east,
## thick and close at its foot, thinner, shorter and further apart away from it, one
## or two left out. Its dice are its own (`seed`), so the sheet's are not moved.
func _cast_hatch(x0: float, x1: float, foot: float, reach: float, rows: int, seed: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = seed
	var y := foot - 0.4
	for i in rows:
		var f := float(i) / maxf(rows - 1.0, 1.0)
		var gap := lerpf(0.3, 0.5, f) * r.randf_range(0.8, 1.25)
		if i > 0 and i < rows - 1 and r.randf() < 0.14:
			y += gap
			continue
		var start := lerpf(x1 - (x1 - x0) * 0.2, x0 + (x1 - x0) * 0.55, f * 0.75) + r.randf_range(-0.5, 0.5)
		var end := x1 + reach * (1.0 - 0.62 * f) * r.randf_range(0.55, 1.1)
		_sliver(Vector2(start, y), Vector2(end, y + (end - start) * 0.06), lerpf(0.36, 0.16, f) * r.randf_range(0.85, 1.15), INK)
		y += gap


## The Areas drawn ravaged on this sheet, in or out of their ravage.
func _burnt() -> Array[String]:
	var out: Array[String] = []
	for id: String in ravaged + ravaging:
		if Land.waste(id).has_area() and not id in out:
			out.append(id)
	return out


## Draws `draw` for its dice alone: nothing is kept, no print or spot is made.
func _throw(draw: Callable) -> void:
	var keep := [_out, _seen, _seen_any]
	_out = PackedStringArray()
	_quiet += 1
	draw.call()
	_quiet -= 1
	_out = keep[0]
	_seen = keep[1]
	_seen_any = keep[2]


## Ends what _push() began, adding what was drawn to the gathered print `name`.
func _gather(keep: Array, name: String) -> void:
	if keep.is_empty():
		return
	if _seen_any:
		var parts: PackedStringArray = _regions[name][0] if _regions.has(name) else PackedStringArray()
		var r: Rect2 = (_regions[name][1] as Rect2).merge(_seen) if _regions.has(name) else _seen
		parts.append_array(_out)
		_regions[name] = [parts, r]
	_out = keep[0]
	_seen = keep[1]
	_seen_any = keep[2]
	_owner = keep[3]


## Starts printing apart under `name` ("" prints on the sheet as before, or into
## the print being made); returns what to give back to _pop().
func _push(name: String) -> Array:
	if not _apart or name == "" or _quiet > 0:
		return []
	var keep := [_out, _seen, _seen_any, _owner]
	_out = PackedStringArray()
	_seen_any = false
	if _owner == "":
		_owner = name
	return keep


## Ends what _push() began: keeps the print as `name`, inside landmark `inside`,
## turning on `pivot`.
func _pop(keep: Array, name: String, inside: String, pivot: Vector2) -> void:
	if keep.is_empty():
		return
	if _seen_any:
		var r := _seen.grow(0.25)
		prints[name] = {"rect": r, "svg": _wrap(_out, r), "in": inside, "pivot": pivot}
	_out = keep[0]
	_seen = keep[1]
	_seen_any = keep[2]
	_owner = keep[3]


## An anim's `n` drawings, each drawn about the origin by `draw.call(k)`, all on one
## rect.
func _anim(name: String, n: int, draw: Callable) -> void:
	var outs: Array = []
	var r := Rect2()
	for k in n:
		var keep := _push(name)
		draw.call(k)
		outs.append(_out)
		r = _seen if k == 0 else r.merge(_seen)
		_out = keep[0]
		_seen = keep[1]
		_seen_any = keep[2]
		_owner = keep[3]
	r = r.grow(0.15)
	var frames: Array = []
	for o: PackedStringArray in outs:
		frames.append(_wrap(o, r))
	anims[name] = {"rect": r, "frames": frames}


## `parts` as an SVG whose viewBox is `r` (metres), PRINT_PX pixels a metre.
static func _wrap(parts: PackedStringArray, r: Rect2) -> String:
	var a := _s(r.position)
	return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="%.1f %.1f %.1f %.1f" width="%d" height="%d">%s</svg>' % [
		a.x, a.y, r.size.x * 10.0, r.size.y * 10.0, maxi(4, int(r.size.x * PRINT_PX)), maxi(4, int(r.size.y * PRINT_PX)), "".join(parts)]


## Where an anim stands, in the landmark being printed.
func _spot(name: String, at: Vector2) -> void:
	if _apart and _quiet == 0:
		spots.append([name, _owner, at])


## A fire burning in a ruin at `at`: a great one with its smoke billowing up off it,
## or a small one.
func _fire(at: Vector2, great := true) -> void:
	_spot("blaze" if great else "blaze_s", at)
	if great:
		_spot("plume", at + Vector2(0.45, -3.4))


## An SVG printed, mipmapped, as a texture.
static func texture(svg_text: String) -> ImageTexture:
	var img := Image.new()
	img.load_svg_from_string(svg_text, 1.0)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## The sheet's tiles, [Rect2 world, ImageTexture], rasterized from svg()'s `whole`.
static func tiles(whole: String) -> Array:
	var out: Array = []
	var tw := SHEET.size.x / TILES.x
	var th := SHEET.size.y / TILES.y
	for j in TILES.y:
		for i in TILES.x:
			var r := Rect2(SHEET.position + Vector2(tw * i, th * j), Vector2(tw, th))
			# The same drawing, its viewBox moved onto this tile.
			var box := 'viewBox="%d %d %d %d" width="%d" height="%d"' % [int(tw * 10 * i), int(th * 10 * j), int(tw * 10), int(th * 10), int(tw * PX), int(th * PX)]
			var one := whole.replace('viewBox="0 0 %d %d" width="%d" height="%d"' % [int(SHEET.size.x * 10), int(SHEET.size.y * 10), int(SHEET.size.x * 10), int(SHEET.size.y * 10)], box)
			var img := Image.new()
			img.load_svg_from_string(one, 1.0)
			img.generate_mipmaps()
			out.append([r, ImageTexture.create_from_image(img)])
	return out


# ---------------------------------------------------------------- helpers
func _add(s: String) -> void:
	_out.append(s)


static func _s(p: Vector2) -> Vector2:
	return (p - SHEET.position) * 10.0


## Widens the print being made to take in `p` and `pad` round it.
func _see(p: Vector2, pad: float) -> void:
	var r := Rect2(p - Vector2(pad, pad), Vector2(pad, pad) * 2.0)
	_seen = r if not _seen_any else _seen.merge(r)
	_seen_any = true


func _poly(pts: Array, fill: String, stroke := "", width := 0.0) -> void:
	var d := PackedStringArray()
	for k in pts.size():
		var q := _s(pts[k])
		_see(pts[k], width * 0.5)
		d.append("%s%.1f %.1f" % ["M" if k == 0 else "L", q.x, q.y])
	var extra := ' stroke="%s" stroke-width="%.1f" stroke-linejoin="round"' % [stroke, width * 10.0] if stroke != "" else ""
	_add('<path d="%sZ" fill="%s"%s/>' % [" ".join(d), fill, extra])


func _line(pts: Array, stroke: String, width: float, cap := "round") -> void:
	var d := PackedStringArray()
	for k in pts.size():
		var q := _s(pts[k])
		_see(pts[k], width * 0.5)
		d.append("%s%.1f %.1f" % ["M" if k == 0 else "L", q.x, q.y])
	_add('<path d="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linecap="%s" stroke-linejoin="round"/>' % [" ".join(d), stroke, width * 10.0, cap])


## A path smoothed through `pts` (Catmull-Rom), every `step` metres, wobbled.
func _smooth(pts: Array, step := 0.6, wobble := 0.0) -> Array:
	var out: Array = []
	for k in pts.size() - 1:
		var p0: Vector2 = pts[maxi(k - 1, 0)]
		var p1: Vector2 = pts[k]
		var p2: Vector2 = pts[k + 1]
		var p3: Vector2 = pts[mini(k + 2, pts.size() - 1)]
		var n := maxi(2, int(p1.distance_to(p2) / step))
		for i in n:
			var t := float(i) / n
			var t2 := t * t
			var t3 := t2 * t
			var q := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			out.append(q + Vector2(_rng.randf_range(-wobble, wobble), _rng.randf_range(-wobble, wobble)))
	out.append(pts[-1])
	return out


## `pts` smoothed every `step` metres (as the sheet draws the river).
func smooth(pts: Array, step := 0.6) -> Array:
	return _smooth(pts, step, 0.0)


func _j(v: float) -> float:
	return _rng.randf_range(-v, v)


# ---------------------------------------------------------------- the paper
## The paper between the rolls, torn along its top and foot.
func _paper() -> void:
	var r := Land.PAPER
	var top: Array = []
	var foot: Array = []
	var x := r.position.x
	while x < r.end.x:
		var tear := _rng.randf_range(0.0, 0.7) + (1.3 if _rng.randf() < 0.07 else 0.0)
		top.append(Vector2(x, r.position.y + tear))
		var tear2 := _rng.randf_range(0.0, 0.7) + (1.3 if _rng.randf() < 0.07 else 0.0)
		foot.append(Vector2(x, r.end.y - tear2))
		x += _rng.randf_range(0.5, 1.2)
	top.append(Vector2(r.end.x, r.position.y + 0.3))
	foot.append(Vector2(r.end.x, r.end.y - 0.3))
	foot.reverse()
	_poly(top + foot, PAPER)
	# Black chips bitten into the torn edges, and the grain of the press along them.
	for k in 70:
		var at := Vector2(_rng.randf_range(r.position.x, r.end.x), r.position.y if k % 2 == 0 else r.end.y)
		var into := 1.0 if k % 2 == 0 else -1.0
		var l := _rng.randf_range(0.5, 2.4)
		_poly([at + Vector2(-0.12, 0), at + Vector2(_j(0.3), into * l), at + Vector2(0.12, 0)], INK)


## The rolled ends, as on the user's map (docs/reference/woodcut/
## shire_scroll_map_by_the_user.png; their ask of 2026-12-11: rolls, not boxes): each
## stands a little past the sheet's top and foot, its head a dome with the rolled lip
## curling in it, its foot the roll seen end on, a spiral wider than the roll that
## bulges out past it. Shaded in strokes toward the outer side. Thrown with dice of
## their own, so nothing drawn after them changes with them.
const ROLL_W := 5.6
const ROLL_HEAD := 1.7

## Where a roll's parts lie, in its own measure: u across it from the paper's edge
## (0) outward (ROLL_W), z on the ground.
func _roll_shape() -> Dictionary:
	var top := Land.PAPER.position.y - 1.0
	var foot := Vector2(ROLL_W * 0.5 + 0.9, Land.PAPER.end.y + 0.8)
	var frx := ROLL_W * 0.5 + 0.9
	var frz := 1.8
	var meet := acos(clampf((ROLL_W - foot.x) / frx, -1.0, 1.0))
	return {"top": top, "foot": foot, "frx": frx, "frz": frz, "meet": meet}


## A point of the roll on `side` (-1 west, 1 east) from its own measure.
func _roll_at(side: float, u: float, z: float) -> Vector2:
	var inner := Land.PAPER.position.x if side < 0 else Land.PAPER.end.x
	return Vector2(inner + side * u, z)


## The roll's outline on `side`: over the dome from the paper's edge, down its outer
## side, round its foot and up the paper's edge.
func _roll_outline(side: float) -> Array:
	var r := _roll_shape()
	var top: float = r["top"]
	var foot: Vector2 = r["foot"]
	var pts: Array = []
	for i in 15:
		var a := PI * i / 14.0
		var u := ROLL_W * 0.5 - cos(a) * ROLL_W * 0.5 + 0.4 * sin(a) * sin(a)
		pts.append(_roll_at(side, u, top - sin(a) * ROLL_HEAD))
	var meet_z := foot.y - sin(float(r["meet"])) * float(r["frz"])
	var z := top + 1.2
	while z < meet_z:
		pts.append(_roll_at(side, ROLL_W, z))
		z += 1.2
	for i in 25:
		var a := lerpf(-float(r["meet"]), PI, float(i) / 24.0)
		pts.append(_roll_at(side, foot.x + cos(a) * float(r["frx"]), foot.y + sin(a) * float(r["frz"])))
	z = foot.y - 1.2
	while z > top + 0.6:
		pts.append(_roll_at(side, 0.0, z))
		z -= 1.2
	return pts


func _rolls() -> void:
	var keep := _rng
	var shape := _roll_shape()
	var top: float = shape["top"]
	var foot: Vector2 = shape["foot"]
	var frx: float = shape["frx"]
	var frz: float = shape["frz"]
	var meet_z := foot.y - sin(float(shape["meet"])) * frz
	for side: float in [-1.0, 1.0]:
		_rng = RandomNumberGenerator.new()
		_rng.seed = 2611 if side < 0 else 2617
		var at := func(u: float, z: float) -> Vector2: return _roll_at(side, u, z)
		_poly(_rough(_roll_outline(side), 0.1, 0.9), PAPER, INK, 0.42)
		# The roll's shade, strokes thickening toward its outer edge.
		var u := ROLL_W - 0.5
		for k in 9:
			var w := 0.16 - k * 0.012
			var zz := top + 0.5
			while zz < meet_z - 0.4:
				var l := _rng.randf_range(1.5, 6.0)
				if _rng.randf() < 0.8 - k * 0.06:
					_line([at.call(u + _j(0.05), zz), at.call(u + _j(0.05), minf(zz + l, meet_z - 0.4))], INK, w)
				zz += l + _rng.randf_range(0.4, 2.2)
			u -= _rng.randf_range(0.3, 0.45)
		# The head: the rolled lip curling over in the dome, hooking down on the outer
		# side, and the black under it.
		var lip: Array = []
		for i in 22:
			var a := lerpf(0.3, PI + 0.75, float(i) / 21.0)
			lip.append(at.call(ROLL_W * 0.5 + 0.55 - cos(a) * (ROLL_W * 0.5 - 0.8), top + 0.3 - sin(a) * 1.05))
		_brush(lip, 0.36)
		var under: Array = []
		for i in 9:
			var a := lerpf(PI * 0.55, PI + 0.7, float(i) / 8.0)
			under.append(at.call(ROLL_W * 0.5 + 0.55 - cos(a) * (ROLL_W * 0.5 - 0.6), top + 0.55 - sin(a) * 0.75))
		_brush(under, 0.3, INK, true)
		# The foot: its outer and under side in black, the curl wound in it.
		# A crescent, thinning to nothing at both its horns.
		var rim: Array = []
		var inside: Array = []
		for i in 17:
			var t := float(i) / 16.0
			var a := lerpf(-0.55, PI * 0.82, t)
			var o := Vector2(foot.x + cos(a) * frx, foot.y + sin(a) * frz)
			var n := Vector2(foot.x - 0.45 + cos(a) * frx * 0.8, foot.y - 0.3 + sin(a) * frz * 0.7)
			var q := o.lerp(n, pow(sin(t * PI), 0.7))
			rim.append(at.call(o.x, o.y))
			inside.append(at.call(q.x, q.y))
		inside.reverse()
		_cut(rim + inside, INK, 0.06)
		var curl: Array = []
		var turns := 2.3
		for i in 60:
			var t := float(i) / 59.0
			var a := -PI * 0.5 + t * TAU * turns
			var k := lerpf(0.66, 0.1, t)
			curl.append(at.call(foot.x - 0.3 + cos(a) * frx * k, foot.y - 0.2 + sin(a) * frz * k))
		_brush(curl, 0.34)
	_rng = keep


# ---------------------------------------------------------------- the desk
## The scroll's shadow on the desk, thrown south-east by the window's light. Its
## own dice, so the sheet's are thrown as before.
func _shadow() -> void:
	var r := Land.PAPER
	var off := Vector2(0.8, 1.1)
	_poly(_box(r.position.x + off.x, r.position.y + 0.8 + off.y, r.end.x + off.x, r.end.y + off.y), INK)
	for side: float in [-1.0, 1.0]:
		var pts: Array = []
		for p: Vector2 in _roll_outline(side):
			pts.append(p + off)
		_poly(pts, INK)


## An ellipse about `c`, `rx` by `rz`, as points (from east, turning south).
func _oval(c: Vector2, rx: float, rz: float, n := 20) -> Array:
	var pts: Array = []
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * rz))
	return pts


## A thing's shadow on the desk, an oval thrown south-east.
func _cast(c: Vector2, rx: float, rz: float) -> void:
	_poly(_rough(_oval(c + Vector2(rx * 0.35, rz * 0.3), rx, rz), 0.06), INK)


## How the camera sees a thing standing on the desk at `at`, set for the drawing
## that follows: `_up`, where a metre of its height lies on the desk, and `_sq`, how
## round a level circle is drawn (1 round; under 1, flattened north to south). The
## camera looks down 65 degrees on the middle of its view. The head of the desk is
## mostly seen near the top of the view, from lower (about 56 degrees), and its foot
## near the bottom, from higher (about 72). At the desk's far ends, where the camera
## never stands over them, a height leans a little out from the middle.
func _stand(at: Vector2) -> void:
	var tilt := deg_to_rad(lerpf(56.0, 72.0, clampf((at.y + 31.0) / 62.0, 0.0, 1.0)))
	var s := sin(deg_to_rad(65.0))
	_up = Vector2((at.x - clampf(at.x, -36.0, 36.0)) / 74.0, -cos(tilt) / s)
	_sq = minf(sin(tilt) / s, 1.0)


## `p` on the desk raised `h` metres, where the camera sees it.
func _hi(p: Vector2, h: float) -> Vector2:
	return p + _up * h


## A level ellipse about `c`, `rx` by `rz` turned `a`, raised `h`: points from its
## east turning south, `from` to `to` of a turn (0 east, 0.25 south, 0.5 west, 0.75
## north). A whole turn gives `n` points, a part of one `n` + 1.
func _ell(c: Vector2, rx: float, rz: float, a: float, h: float, n := 24, from := 0.0, to := 1.0) -> Array:
	var pts: Array = []
	var o := _hi(c, h)
	var whole := to - from >= 1.0
	for i in (n if whole else n + 1):
		var t := TAU * lerpf(from, to, float(i) / n)
		var p := Vector2(cos(t) * rx, sin(t) * rz).rotated(a)
		pts.append(o + Vector2(p.x, p.y * _sq))
	return pts


## A level circle about `c`, `r` across, raised `h` (as _ell()).
func _level(c: Vector2, r: float, h: float, n := 24, from := 0.0, to := 1.0) -> Array:
	return _ell(c, r, r, 0.0, h, n, from, to)


## The point `turn` round a level circle about `c`, `r` across, raised `h`.
func _round_at(c: Vector2, r: float, turn: float, h: float) -> Vector2:
	return _hi(c, h) + Vector2(cos(turn * TAU) * r, sin(turn * TAU) * r * _sq)


## An upright drum about `c`, `r` across, from `h0` to `h1`: its outline, the near
## half of its foot and the far half of its head.
func _drum(c: Vector2, r: float, h0: float, h1: float, n := 24) -> Array:
	return _level(c, r, h0, n >> 1, 0.0, 0.5) + _level(c, r, h1, n >> 1, 0.5, 1.0)


## The corners of a block on the desk about `c`, `size` (east-west by north-south)
## turned `a`: north-west, north-east, south-east, south-west before it is turned.
func _corners(c: Vector2, size: Vector2, a: float) -> Array:
	var out: Array = []
	for k: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		out.append(c + (k * size).rotated(a))
	return out


## A block standing on the corners `foot` from `h0` to `h1`: [its sides that face the
## camera, each [quad, the heading it faces], its head].
func _block(foot: Array, h0: float, h1: float) -> Array:
	var mid := Vector2.ZERO
	for p: Vector2 in foot:
		mid += p / foot.size()
	var sides: Array = []
	for i in foot.size():
		var p: Vector2 = foot[i]
		var q: Vector2 = foot[(i + 1) % foot.size()]
		var out := (q - p).orthogonal().normalized()
		if out.dot((p + q) * 0.5 - mid) < 0.0:
			out = -out
		if out.y > 0.05:
			sides.append([[_hi(p, h0), _hi(q, h0), _hi(q, h1), _hi(p, h1)], out])
	var head: Array = []
	for p: Vector2 in foot:
		head.append(_hi(p, h1))
	return [sides, head]


## The outline round `pts`: their convex hull.
func _hull(pts: Array) -> Array:
	var s := pts.duplicate()
	s.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var lower: Array = []
	for p: Vector2 in s:
		while lower.size() >= 2 and ((lower[-1] as Vector2) - (lower[-2] as Vector2)).cross(p - (lower[-2] as Vector2)) <= 0.0:
			lower.pop_back()
		lower.append(p)
	var upper: Array = []
	for i in range(s.size() - 1, -1, -1):
		var p: Vector2 = s[i]
		while upper.size() >= 2 and ((upper[-1] as Vector2) - (upper[-2] as Vector2)).cross(p - (upper[-2] as Vector2)) <= 0.0:
			upper.pop_back()
		upper.append(p)
	lower.pop_back()
	upper.pop_back()
	return lower + upper


## A thing's shadow on the desk: its footprint `foot` and the same carried `dir` (the
## shadow of its head, `h` up), as one black shape.
func _shade(foot: Array, dir: Vector2) -> void:
	var pts: Array = foot.duplicate()
	for p: Vector2 in foot:
		pts.append(p + dir)
	_cut(_hull(pts), INK, 0.06)


## Where the shadow of a head `h` up of a thing at `at` falls from it, in the candle's
## light (away from the flame, longer the nearer the head is to the flame's height).
func _from_candle(at: Vector2, h: float) -> Vector2:
	var c: Vector2 = PROPS["candle"]
	return (at - c).normalized() * minf(at.distance_to(c) * h / maxf(CANDLE_H - h, 0.6), 7.0)


## The inkwell, squat and round: a black pot, its shoulder caught by the window's
## light in a family of cuts that follow it round, its belly lit down its west flank,
## its lip lit, the ink black in its mouth with a glint on it; the quill laid down by
## it on the desk, its nib still wet, its vane cut in barbs.
func _inkwell(b: Vector2) -> void:
	_stand(b)
	_shade(_level(b, 2.6, 0.0, 20), SUN * 2.7)
	var nib := b + Vector2(-2.7, 1.9)
	var tip := b + Vector2(-12.6, -1.4)
	_shade(_rough([nib, tip + Vector2(-0.3, -0.6), tip + Vector2(0.4, 0.9)], 0.05), SUN * 0.35)
	var all: Array = []
	for r: Array in [[2.6, 0.0], [2.8, 0.5], [2.66, 1.0], [2.15, 1.5], [1.4, 1.85], [1.08, 2.0], [1.08, 2.3], [1.36, 2.4], [1.36, 2.64]]:
		all.append_array(_level(b, float(r[0]), float(r[1]), 28))
	_cut(_hull(all), INK, 0.03)
	# The shoulder, lit from the north-west: arcs round it, longest at the turn,
	# thinning toward the shaded east.
	for f: Array in [[2.46, 1.08, 0.34, 0.92, 0.3], [2.2, 1.34, 0.37, 0.86, 0.24], [1.9, 1.58, 0.41, 0.8, 0.18], [1.6, 1.78, 0.46, 0.74, 0.12]]:
		_brush(_level(b, float(f[0]), float(f[1]), 12, float(f[2]), float(f[3])), float(f[4]), PAPER)
	# The belly's west flank, a second cut beside it, and the desk's light thrown back
	# along its shaded foot.
	_sliver(_round_at(b, 2.7, 0.47, 0.15), _round_at(b, 2.78, 0.5, 0.9), 0.34)
	_sliver(_round_at(b, 2.6, 0.41, 0.2), _round_at(b, 2.7, 0.44, 0.8), 0.16)
	_line(_level(b, 2.66, 0.22, 8, 0.03, 0.24), PAPER, 0.08)
	# Its lip, and the ink in its mouth with the window in it: our red, the map's
	# cross and the Starstone written in it.
	_line(_level(b, 1.22, 2.64, 14, 0.42, 1.02), PAPER, 0.22)
	_line(_level(b, 1.24, 2.64, 6, 0.1, 0.3), PAPER, 0.08)
	_cut(_level(b, 0.96, 2.6, 16), RED, 0.02)
	_sliver(_round_at(b, 0.62, 0.6, 2.6), _round_at(b, 0.5, 0.78, 2.6), 0.16)
	# The quill laid on the desk: its shaft from the wet nib, its vane swelling along
	# it and curling up a little toward its tip.
	_brush([nib + Vector2(0.35, -0.1), nib], 0.3, RED, true)
	var dir := (tip - nib).normalized()
	var nrm := dir.orthogonal()
	if nrm.y > 0.0:
		nrm = -nrm
	_line([nib, nib.lerp(tip, 0.5) + nrm * 0.08, tip], INK, 0.18)
	var left: Array = []
	var right: Array = []
	for i in 15:
		var s := lerpf(0.28, 1.0, i / 14.0)
		var at := _hi(nib.lerp(tip, s) + nrm * (sin(s * 3.0) * 0.14), s * s * 0.35)
		var swell := pow(maxf(sin((s - 0.28) / 0.74 * PI), 0.0), 0.7)
		left.append(at + nrm * (1.1 * swell + 0.05) + dir * 0.25 * swell)
		right.append(at - nrm * (0.6 * swell + 0.04) + dir * 0.15 * swell)
	right.reverse()
	_cut(left + right, INK, 0.05)
	var lens := [0.55, 0.8, 0.62, 0.9, 0.7, 0.5, 0.85, 0.6, 0.75]
	for i in lens.size():
		var s := 0.34 + i * 0.066
		var at := _hi(nib.lerp(tip, s) + nrm * (sin(s * 3.0) * 0.14 + 0.12), s * s * 0.35)
		var swell := pow(maxf(sin((s - 0.28) / 0.74 * PI), 0.0), 0.7)
		_sliver(at, at + nrm * swell * float(lens[i]) + dir * 0.55, 0.13)
	for s: float in [0.5, 0.68, 0.84]:
		var at := _hi(nib.lerp(tip, s) - nrm * 0.1, s * s * 0.35)
		_sliver(at, at - nrm * 0.42 + dir * 0.4, 0.1)
	_sliver(nib.lerp(tip, 0.06) + nrm * 0.04, nib.lerp(tip, 0.3) + nrm * 0.04, 0.1)


## A candle burning in its dish in the room's dark corner, its own light on it all:
## a black pewter dish, the light round its far inner rim and on the wax pooled in
## it, its ring handle; the candle pale wax, shaded down its east side and toward its
## foot, wax run down its front, its head melted into a cup round the wick, where
## the flame (an anim) stands.
func _candle(b: Vector2) -> void:
	_stand(b)
	var rim := 3.0
	_cut(_drum(b, rim, 0.0, 0.42, 28), INK, 0.03)
	_cut(_level(b, rim, 0.42, 28), INK, 0.02)
	# The far inner wall of the dish faces the flame and the camera: lit, broken.
	_brush(_level(b, rim - 0.2, 0.42, 14, 0.53, 0.97), 0.26, PAPER)
	_line(_level(b, rim - 0.08, 0.42, 6, 0.1, 0.24), PAPER, 0.08)
	_line(_level(b, rim - 0.08, 0.42, 5, 0.29, 0.41), PAPER, 0.08)
	# Wax pooled on the dish round the candle's foot.
	_poly(_rough(_ell(b + Vector2(0.5, 0.35), 1.7, 1.15, 0.3, 0.44, 16), 0.12, 0.3), PAPER, INK, 0.1)
	_poly(_rough(_ell(b + Vector2(-1.4, 0.9), 0.55, 0.38, -0.4, 0.44, 10), 0.06, 0.25), PAPER, INK, 0.08)
	# The ring handle on its east, lying flat, its top caught.
	var ring := b + Vector2(rim + 0.75, 0.15)
	_line(_level(ring, 0.8, 0.32, 18), INK, 0.4)
	_line(_level(ring, 0.8, 0.36, 8, 0.55, 0.9), PAPER, 0.1)
	# The candle.
	var r := 0.86
	var top := 6.2
	_poly(_rough(_drum(b, r, 0.3, top, 24), 0.02), ROAD, INK, 0.2)
	# Its east side in shade, slivers of the wax's glow left in it.
	_cut([_round_at(b, r, 0.0, top), _round_at(b, r * 0.45, 0.1, top - 0.1), _round_at(b, r * 0.5, 0.1, 0.5),
			_round_at(b, r, 0.06, 0.3), _round_at(b, r, 0.0, 0.3)], INK, 0.02)
	for f: Array in [[0.08, 0.3, 0.12], [0.05, 0.45, 0.09]]:
		_sliver(_round_at(b, r * 0.8, float(f[0]), top - 0.8), _round_at(b, r * 0.85, float(f[0]), top - 0.8 - float(f[1]) * 8.0), float(f[2]))
	# The shade of the room creeping up from its foot in strokes.
	for f: Array in [[0.32, 2.4, 0.2], [0.27, 1.5, 0.16], [0.38, 1.1, 0.12], [0.44, 1.9, 0.12]]:
		_sliver(_round_at(b, r, float(f[0]), 0.35), _round_at(b, r * 0.95, float(f[0]), 0.35 + float(f[1])), float(f[2]), INK)
	# Wax run down its front over its west side.
	var run := [[0.36, 2.2, 0.36], [0.3, 1.2, 0.24], [0.44, 3.1, 0.3]]
	for f: Array in run:
		var at := _round_at(b, r + 0.02, float(f[0]), top)
		var to := _round_at(b, r + 0.06, float(f[0]) + 0.01, top - float(f[1]))
		_poly(_rough([at + Vector2(-float(f[2]) * 0.5, 0.0), at + Vector2(float(f[2]) * 0.5, 0.0), to + Vector2(float(f[2]) * 0.3, 0.0),
				to + Vector2(0.0, 0.18), to + Vector2(-float(f[2]) * 0.4, 0.0)], 0.02, 0.3), ROAD, INK, 0.08)
	# Its head melted into a cup, the wax in it pale, its lip lit; the wick.
	_cut(_level(b, r, top, 20), INK, 0.02)
	_cut(_level(b, r - 0.18, top - 0.05, 18), ROAD, 0.02)
	_line(_level(b, r - 0.2, top - 0.05, 8, 0.05, 0.45), INK, 0.06)
	var wick := _hi(b, top + 0.45)
	_line([_hi(b, top - 0.05), wick], INK, 0.16)
	_spot("flame", wick)


## Dividers lying open on the desk, one point on the scroll: two black legs, their
## north edges lit, the hinge with its ring.
func _dividers(b: Vector2) -> void:
	_stand(b)
	_shade(_level(b, 0.95, 0.0, 12), SUN * 0.6)
	var legs := [Vector2(0.84, -0.54), Vector2(0.997, -0.08)]
	for d: Vector2 in legs:
		var n := d.orthogonal()
		var tip := b + d * 11.5
		_cut([b + n * 0.42, b + d * 6.0 + n * 0.3, tip, b + d * 6.0 - n * 0.28, b - n * 0.4], INK, 0.03)
		_sliver(b + d * 1.4 + n * 0.22, b + d * 9.0 + n * 0.08, 0.16)
		_sliver(b + d * 2.6 + n * 0.12, b + d * 5.2 + n * 0.06, 0.08)
	# The grip above the hinge, and the hinge.
	_cut([b + Vector2(-0.35, -0.2), b + Vector2(-1.9, 0.9), b + Vector2(-2.2, 1.5), b + Vector2(-1.4, 1.3), b + Vector2(0.3, 0.35)], INK, 0.03)
	_sliver(b + Vector2(-0.4, -0.05), b + Vector2(-1.8, 0.95), 0.12)
	_cut(_level(b, 0.95, 0.3, 16), INK, 0.03)
	_line(_level(b, 0.55, 0.3, 8, 0.45, 0.95), PAPER, 0.14)
	_cut(_level(b, 0.2, 0.3, 8), PAPER, 0.01)


## A few coins: a stack of silver, one lying apart, and a black one worn with
## handling. Silver: pale, its milled edge ticked black down the stack's front, a
## rim and a cross struck in its face, the lettering round it in nicks; the black
## one with the light cut round its rim instead.
func _coins(b: Vector2) -> void:
	_stand(b)
	var each := 0.24
	for c: Array in [[Vector2(2.8, 0.9), 1, true, 0.4], [Vector2(0.0, 0.0), 4, true, -0.3], [Vector2(-2.6, 1.3), 1, false, 0.9]]:
		var at: Vector2 = b + (c[0] as Vector2)
		_shade(_level(at, 1.5, 0.0, 16), SUN * each * float(c[1]))
	for c: Array in [[Vector2(-2.6, 1.3), 1, false, 0.9], [Vector2(2.8, 0.9), 1, true, 0.4], [Vector2(0.0, 0.0), 4, true, -0.3]]:
		var at: Vector2 = b + (c[0] as Vector2)
		var n: int = c[1]
		var silver: bool = c[2]
		var h := each * n
		var r := 1.5
		if silver:
			_poly(_rough(_drum(at, r, 0.0, h, 28), 0.02), PAPER, INK, 0.14)
			# The milled edge, and the line between each coin of the stack.
			var ticks := 9
			for i in ticks:
				var t := 0.04 + 0.42 * i / (ticks - 1)
				_line([_round_at(at, r, t, 0.03), _round_at(at, r, t, h - 0.04)], INK, 0.07)
			for k in range(1, n):
				_line(_level(at, r, each * k, 10, 0.02, 0.48), INK, 0.06)
			_line(_level(at, r * 0.82, h, 22), INK, 0.09)
			# Its shaded south-east quarter, and the lettering in nicks.
			_brush(_level(at, r * 0.92, h, 8, 0.02, 0.26), 0.2, INK)
			for i in 11:
				var t := 0.3 + i * 0.062 + _j(0.01)
				_line([_round_at(at, r * 0.86, t, h), _round_at(at, r * 0.95, t + 0.012, h)], INK, 0.07)
		else:
			_cut(_drum(at, r, 0.0, h, 24), INK, 0.03)
			_cut(_level(at, r, h, 24), INK, 0.03)
			_line(_level(at, r * 0.8, h, 9, 0.45, 0.78), PAPER, 0.14)
			_line(_level(at, r * 0.8, h, 4, 0.82, 0.92), PAPER, 0.09)
		var turn := float(c[3])
		var o := _hi(at, h)
		var a := Vector2(cos(turn), sin(turn) * _sq)
		var p := Vector2(-a.y, a.x)
		var ink := INK if silver else PAPER
		_sliver(o - a * 0.55, o + a * 0.55, 0.14, ink)
		_sliver(o - p * 0.45, o + p * 0.5, 0.12, ink)


## Two books, one on the other, each turned its own way: black leather boards, a
## tooled border cut round the upper cover with its light along the north-west, the
## page edges facing the camera pale and ruled, the spine's raised bands caught.
func _books(b: Vector2) -> void:
	_stand(b)
	_shade(_corners(b, Vector2(7.8, 5.4), -0.16), SUN * 3.3)
	_book(b, Vector2(7.8, 5.4), -0.16, 0.0, 1.8, -1.0)
	_book(b + Vector2(0.7, -0.45), Vector2(6.6, 4.6), 0.12, 1.8, 3.3, 1.0)
	# Its marker, our red, out of the upper book's pages and down over the lower's
	# cover, its two tails cut in a fork.
	var top := b + Vector2(0.7, -0.45)
	var mark: Array = [_hi(top + Vector2(-1.3, 2.2).rotated(0.12), 2.5), _hi(top + Vector2(-1.25, 2.45).rotated(0.12), 1.86),
			_hi(b + Vector2(-0.75, 2.3).rotated(-0.16), 1.82), _hi(b + Vector2(-0.6, 2.75).rotated(-0.16), 1.5)]
	_line(mark, RED, 0.38, "butt")
	var end: Vector2 = mark[-1]
	_cut([end + Vector2(-0.24, -0.1), end + Vector2(0.2, -0.12), end + Vector2(0.26, 0.42), end + Vector2(0.02, 0.18), end + Vector2(-0.18, 0.44)], RED, 0.01)


## One book of _books(): about `c`, `size`, turned `a`, from `h0` to `h1`, its spine
## toward `spine` (-1 its west, 1 its east, before it is turned).
func _book(c: Vector2, size: Vector2, a: float, h0: float, h1: float, spine: float) -> void:
	var board := 0.17
	var sp := Vector2(spine, 0.0).rotated(a)
	var foot := _corners(c, size, a)
	var pages := _corners(c - sp * 0.16, size - Vector2(0.32, 0.5), a)
	var low: Array = _block(foot, h0, h0 + board)
	for s: Array in low[0]:
		_cut(s[0], INK, 0.01)
	_cut(low[1], INK, 0.01)
	for s: Array in (_block(pages, h0 + board, h1 - board)[0] as Array):
		var q: Array = s[0]
		_poly(_rough(q, 0.015), PAPER, INK, 0.1)
		for k in 3:
			var t := (k + 1) / 4.0 + _j(0.04)
			var p0: Vector2 = (q[0] as Vector2).lerp(q[3], t)
			var p1: Vector2 = (q[1] as Vector2).lerp(q[2], t)
			_line([p0.lerp(p1, _rng.randf_range(0.02, 0.2)), p0.lerp(p1, _rng.randf_range(0.7, 0.98))], INK, 0.05)
	# The spine over the pages, black, its bands lit.
	for s: Array in (_block(foot, h0, h1)[0] as Array):
		if (s[1] as Vector2).dot(sp) > 0.7:
			var q: Array = s[0]
			_cut(q, INK, 0.01)
			for t: float in [0.2, 0.42, 0.66, 0.86]:
				_sliver((q[0] as Vector2).lerp(q[1], t), (q[3] as Vector2).lerp(q[2], t + 0.01), 0.14)
	var up: Array = _block(foot, h1 - board, h1)
	for s: Array in up[0]:
		_cut(s[0], INK, 0.01)
	var head: Array = up[1]
	_cut(head, INK, 0.02)
	# The tooled border, broken, and the light along the cover's north and west.
	var inner := _corners(c, size - Vector2(1.1, 1.1), a)
	for i in 4:
		var p: Vector2 = _hi(inner[i], h1)
		var q: Vector2 = _hi(inner[(i + 1) % 4], h1)
		var from := _rng.randf_range(0.0, 0.12)
		var to := _rng.randf_range(0.78, 1.0)
		_line([p.lerp(q, from), p.lerp(q, to)], PAPER, 0.07 if i < 2 else 0.05)
	_sliver((head[3] as Vector2).lerp(head[0], 0.1), (head[3] as Vector2).lerp(head[0], 0.95), 0.16)
	_sliver((head[0] as Vector2).lerp(head[1], 0.04), (head[0] as Vector2).lerp(head[1], 0.7), 0.18)
	# A boss in the middle of the cover.
	var mid := _hi(c, h1)
	_cut(_ell(c, 0.7, 0.7, a, h1, 10), PAPER, 0.03)
	_cut(_ell(c, 0.42, 0.42, a, h1, 8), INK, 0.02)
	_sliver(mid + Vector2(-0.6, -0.1), mid + Vector2(-0.2, -0.5), 0.1)


## Letters laid on the desk, one across another: folded paper edged in black, its
## folds creased, the upper written on in a few lines and sealed in our red with
## the rat pressed in it.
func _letters(b: Vector2) -> void:
	_stand(b)
	var sheets := [[b + Vector2(-0.7, 0.35), Vector2(6.4, 4.0), 0.34], [b + Vector2(0.5, -0.25), Vector2(6.0, 3.7), -0.12]]
	for l: Array in sheets:
		var c: Vector2 = l[0]
		var s: Vector2 = l[1]
		var a: float = l[2]
		var f := _corners(c, s, a)
		_shade(f, SUN * 0.3)
		_poly(_rough(f, 0.04), PAPER, INK, 0.14)
		for t: float in [-1.0 / 6.0, 1.0 / 6.0]:
			_line(_rough([c + Vector2(s.x * t, -s.y * 0.5).rotated(a), c + Vector2(s.x * t, s.y * 0.5).rotated(a)], 0.03, 0.6, false), INK, 0.06)
	# The writing on the upper: a few lines of a hand, broken.
	var c2: Vector2 = sheets[1][0]
	var a2: float = sheets[1][2]
	for row in 4:
		var y := -1.15 + row * 0.62
		var x := -2.4 + _rng.randf_range(0.0, 0.3)
		var end := 2.3 - (1.6 if row == 3 else _rng.randf_range(0.0, 0.6))
		while x < end:
			var l := _rng.randf_range(0.3, 0.9)
			var pts: Array = []
			for k in 5:
				pts.append(c2 + Vector2(x + l * k / 4.0, y + (0.08 if k % 2 == 0 else -0.06)).rotated(a2))
			_line(pts, INK, 0.07)
			x += l + _rng.randf_range(0.2, 0.35)
	# The seal: our red, its edge run, the rat pressed in it.
	var seal := c2 + Vector2(1.7, 1.0).rotated(a2)
	_cut(_rough(_level(seal, 0.95, 0.1, 14), 0.09, 0.3), RED, 0.04)
	_line(_level(seal, 0.62, 0.14, 16), INK, 0.07)
	var o := _hi(seal, 0.14)
	var rat := [Vector2(0.5, 0.05), Vector2(0.36, -0.08), Vector2(0.26, -0.12), Vector2(0.24, -0.27), Vector2(0.12, -0.2),
			Vector2(-0.08, -0.22), Vector2(-0.3, -0.13), Vector2(-0.4, 0.04), Vector2(-0.3, 0.13), Vector2(-0.22, 0.2),
			Vector2(-0.16, 0.13), Vector2(0.12, 0.13), Vector2(0.18, 0.2), Vector2(0.24, 0.12), Vector2(0.36, 0.1)]
	var body: Array = []
	for p: Vector2 in rat:
		body.append(o + p * 1.05)
	_poly(body, INK)
	_line([o + Vector2(-0.4, 0.06), o + Vector2(-0.58, 0.02), o + Vector2(-0.66, -0.2), o + Vector2(-0.56, -0.38)], INK, 0.06)


## A skull by the candle, its face to the room, seen from over the desk: bone where
## the flame reaches it (its crown and the west of its face, the brow over each eye,
## its cheekbone, its teeth), black where it does not (its east side, under its brow
## and cheekbone); the sockets and the nose black holes; its sutures and a crack cut
## across its crown; its shadow thrown away from the flame.
func _skull(b: Vector2) -> void:
	_stand(b)
	var a := 0.22
	var k := 1.05
	var to := func(p: Vector2) -> Vector2:
		return b + Vector2(p.x, p.y * _sq).rotated(a) * k
	_shade(_ell(b + Vector2(0.0, 0.6), 2.0, 2.2, a, 0.0, 16), _from_candle(b, 2.4))
	var outline := [Vector2(0.0, -2.7), Vector2(1.2, -2.5), Vector2(1.9, -1.9), Vector2(2.15, -0.9), Vector2(2.1, 0.0),
			Vector2(1.92, 0.55), Vector2(2.02, 1.0), Vector2(1.6, 1.36), Vector2(1.25, 1.5), Vector2(1.16, 1.95),
			Vector2(0.6, 2.15), Vector2(0.0, 2.22), Vector2(-0.6, 2.15), Vector2(-1.16, 1.95), Vector2(-1.25, 1.5),
			Vector2(-1.6, 1.36), Vector2(-2.02, 1.0), Vector2(-1.92, 0.55), Vector2(-2.1, 0.0), Vector2(-2.15, -0.9),
			Vector2(-1.9, -1.9), Vector2(-1.2, -2.5)]
	var pts: Array = []
	for p: Vector2 in outline:
		pts.append(to.call(p))
	_poly(_rough(pts, 0.03, 0.3), PAPER, INK, 0.16)
	# Its east side in the dark, the dark reaching in under the cheekbone.
	var dark := [Vector2(1.2, -2.5), Vector2(1.9, -1.9), Vector2(2.15, -0.9), Vector2(2.1, 0.0), Vector2(1.92, 0.55),
			Vector2(2.02, 1.0), Vector2(1.6, 1.36), Vector2(1.25, 1.5), Vector2(1.16, 1.95), Vector2(0.75, 2.1),
			Vector2(0.95, 1.6), Vector2(1.3, 1.1), Vector2(1.15, 0.75), Vector2(1.5, 0.2), Vector2(1.55, -0.6),
			Vector2(1.35, -1.6), Vector2(0.9, -2.3)]
	pts = []
	for p: Vector2 in dark:
		pts.append(to.call(p))
	_cut(pts, INK, 0.04)
	for f: Array in [[Vector2(1.45, -1.5), Vector2(1.75, -0.4), 0.12], [Vector2(1.6, 0.1), Vector2(1.7, 0.6), 0.08]]:
		_sliver(to.call(f[0]), to.call(f[1]), float(f[2]))
	# The sockets, their outer corners low, and the brow lit over each.
	for side: float in [-1.0, 1.0]:
		var c := Vector2(side * 0.86, 0.55)
		var sock: Array = []
		for i in 12:
			var t := TAU * i / 12.0
			var q := Vector2(cos(t) * 0.56, sin(t) * 0.46) * (1.0 + _j(0.08))
			q.y += side * q.x * 0.18
			sock.append(to.call(c + q))
		_cut(sock, INK, 0.04)
		if side < 0.0:
			_brush([to.call(c + Vector2(-0.7, -0.62)), to.call(c + Vector2(0.0, -0.78)), to.call(c + Vector2(0.62, -0.58))], 0.2, INK)
		_sliver(to.call(c + Vector2(-0.6 * side, -0.95)), to.call(c + Vector2(0.55 * side, -0.88)), 0.14, PAPER if side < 0.0 else INK)
	# The nose.
	var nose := [Vector2(0.0, 0.92), Vector2(0.32, 1.38), Vector2(0.06, 1.5), Vector2(0.0, 1.42), Vector2(-0.06, 1.5), Vector2(-0.32, 1.38)]
	pts = []
	for p: Vector2 in nose:
		pts.append(to.call(p))
	_cut(pts, INK, 0.02)
	# The teeth along its jaw, their gaps black, a tooth gone.
	_line([to.call(Vector2(-1.0, 2.25)), to.call(Vector2(0.0, 2.24)), to.call(Vector2(1.0, 2.26))], INK, 0.16)
	_line([to.call(Vector2(-1.05, 1.84)), to.call(Vector2(0.0, 1.83)), to.call(Vector2(1.05, 1.85))], INK, 0.1)
	for i in 9:
		var x := -0.96 + i * 0.24
		_line([to.call(Vector2(x, 1.82)), to.call(Vector2(x, 2.2))], INK, 0.06 if i != 3 else 0.22)
	# Its sutures across the crown, and a crack.
	var sut: Array = []
	for i in 9:
		var x := lerpf(-1.75, 1.6, i / 8.0)
		sut.append(to.call(Vector2(x, -1.2 - sin(i / 8.0 * PI) * 0.55 + (0.08 if i % 2 == 0 else -0.08))))
	_line(sut, INK, 0.07)
	var mid: Array = []
	for i in 5:
		mid.append(to.call(Vector2((0.08 if i % 2 == 0 else -0.08), lerpf(-1.75, -2.6, i / 4.0))))
	_line(mid, INK, 0.06)
	_line([to.call(Vector2(-1.4, -0.6)), to.call(Vector2(-1.05, -0.35)), to.call(Vector2(-1.15, -0.05)), to.call(Vector2(-0.8, 0.12))], INK, 0.08)


## A rat trap, sprung: its board black with its grain cut along it, the spring coiled
## on it, the bar slammed down across the far end, our red run out from under it, the
## bait gone from its plate but for crumbs.
func _trap(b: Vector2) -> void:
	_stand(b)
	var a := 0.14
	var size := Vector2(7.2, 3.0)
	var foot := _corners(b, size, a)
	_shade(foot, SUN * 0.55)
	var bl: Array = _block(foot, 0.0, 0.55)
	for s: Array in bl[0]:
		_cut(s[0], INK, 0.01)
	var head: Array = bl[1]
	_poly(_rough(head, 0.02), PAPER, INK, 0.12)
	# Its grain, in strokes along it, and its far end in shade.
	for k in 7:
		var p := b + Vector2(_rng.randf_range(-3.4, 0.8), _rng.randf_range(-0.4, 0.4) * size.y).rotated(a)
		var q := p + Vector2(_rng.randf_range(1.0, 2.6), _j(0.04)).rotated(a)
		_sliver(_hi(p, 0.55), _hi(q, 0.55), _rng.randf_range(0.05, 0.09), INK)
	_cut([_hi(b + Vector2(3.0, -1.5).rotated(a), 0.55), _hi(b + Vector2(3.6, -1.5).rotated(a), 0.55),
			_hi(b + Vector2(3.6, 1.5).rotated(a), 0.55), _hi(b + Vector2(3.2, 1.5).rotated(a), 0.55)], INK, 0.02)
	# Iron: black, its upper edge lit.
	var iron := func(pts: Array, w: float) -> void:
		_line(pts, INK, w)
		var lit: Array = []
		for p: Vector2 in pts:
			lit.append(p + Vector2(-0.04, -0.07))
		_line(lit, PAPER, w * 0.34)
	var at := func(x: float, z: float, h: float) -> Vector2:
		return _hi(b + Vector2(x, z).rotated(a), h)
	# The bait plate and its arm, the staple holding it.
	_cut([at.call(-2.5, -0.6, 0.58), at.call(-1.3, -0.6, 0.58), at.call(-1.3, 0.6, 0.58), at.call(-2.5, 0.6, 0.58)], INK, 0.02)
	_line([at.call(-2.4, -0.55, 0.6), at.call(-1.4, -0.55, 0.6)], PAPER, 0.07)
	iron.call([at.call(-1.3, 0.0, 0.6), at.call(1.8, 0.0, 0.6)], 0.18)
	# The spring at the middle: coils about the bar's axle across the board.
	for z: float in [-0.95, -0.6, 0.6, 0.95]:
		iron.call(_ell(b + Vector2(0.2, z).rotated(a), 0.16, 0.42, a + PI * 0.5, 0.55, 10), 0.12)
	iron.call([at.call(0.2, -1.25, 0.6), at.call(0.2, 1.25, 0.6)], 0.14)
	# Our red run out from under where the bar came down, and a drop flung off.
	_cut(_rough([at.call(2.7, -0.7, 0.56), at.call(3.2, -0.9, 0.56), at.call(3.5, -0.2, 0.56), at.call(3.3, 0.6, 0.56),
			at.call(2.9, 0.9, 0.56), at.call(2.55, 0.3, 0.56)], 0.06, 0.2), RED, 0.03)
	_blob(at.call(2.2, 0.75, 0.56), 0.16, RED)
	# The bar slammed down: a U from the axle to the far end, flat on the board.
	iron.call([at.call(0.2, -1.12, 0.6), at.call(3.25, -1.12, 0.58), at.call(3.35, 0.0, 0.58), at.call(3.25, 1.12, 0.58), at.call(0.2, 1.12, 0.6)], 0.2)
	# Crumbs where the bait was, and one bitten away.
	for k in 6:
		var p := b + Vector2(_rng.randf_range(-3.2, -0.8), _rng.randf_range(1.6, 2.6)).rotated(a)
		_blob(p, _rng.randf_range(0.1, 0.2), PAPER if k % 2 == 0 else INK)


## A reading glass laid on the desk: its black rim and turned handle, the light cut
## along the rim's north-west and the handle's top, two curved glints on the glass,
## the desk seen through it; the rim's shadow beside it.
func _lens(b: Vector2) -> void:
	_stand(b)
	var r := 2.3
	var hd := Vector2(-0.86, 0.5)
	var shade_rim: Array = []
	for p: Vector2 in _level(b, r, 0.0, 28):
		shade_rim.append(p + SUN * 0.4)
	_line(shade_rim, INK, 0.5)
	_shade([b + hd * (r + 0.2) + hd.orthogonal() * 0.4, b + hd * (r + 5.6) + hd.orthogonal() * 0.5,
			b + hd * (r + 5.6) - hd.orthogonal() * 0.5, b + hd * (r + 0.2) - hd.orthogonal() * 0.4], SUN * 0.6)
	_line(_level(b, r, 0.36, 32), INK, 0.52)
	_brush(_level(b, r - 0.05, 0.4, 14, 0.42, 0.9), 0.17, PAPER)
	_line(_level(b, r + 0.06, 0.36, 5, 0.12, 0.3), PAPER, 0.06)
	# The glints on the glass.
	_brush(_level(b, r * 0.72, 0.36, 8, 0.56, 0.72), 0.22, PAPER)
	_brush(_level(b, r * 0.52, 0.36, 5, 0.6, 0.68), 0.12, PAPER)
	_brush(_level(b, r * 0.8, 0.36, 5, 0.16, 0.24), 0.1, PAPER)
	# The handle: a ferrule, then the turned wood swelling and narrowing to a knob.
	var n := hd.orthogonal()
	if n.y > 0.0:
		n = -n
	var root := _hi(b + hd * (r + 0.15), 0.4)
	var f0 := root + hd * 0.6
	_cut([root + n * 0.32, f0 + n * 0.36, f0 - n * 0.36, root - n * 0.32], INK, 0.01)
	_line([root + n * 0.2 + hd * 0.15, f0 + n * 0.24 - hd * 0.1], PAPER, 0.08)
	var prof := [[0.0, 0.34], [0.8, 0.46], [2.4, 0.52], [3.6, 0.4], [4.2, 0.3], [4.5, 0.42], [4.9, 0.36], [5.1, 0.0]]
	var side_a: Array = []
	var side_b: Array = []
	for p: Array in prof:
		side_a.append(f0 + hd * float(p[0]) + n * float(p[1]))
		side_b.append(f0 + hd * float(p[0]) - n * float(p[1]))
	side_b.reverse()
	_cut(side_a + side_b, INK, 0.02)
	_sliver(f0 + hd * 0.4 + n * 0.22, f0 + hd * 3.3 + n * 0.2, 0.15)
	_sliver(f0 + hd * 4.45 + n * 0.22, f0 + hd * 4.85 + n * 0.12, 0.08)


## A slice of bread left out, and the rats have been at it: lying flat, its crumb pale
## and full of holes in a rim of black crust, two bites out of its side with the
## grooves of the teeth in them; crumbs about it, and droppings in a trail away over
## the desk.
func _crust(b: Vector2) -> void:
	_stand(b)
	var a := 0.45
	var thick := 0.45
	var outline := [Vector2(-1.7, 1.6), Vector2(-0.4, 1.68), Vector2(1.0, 1.62), Vector2(1.72, 1.55), Vector2(1.78, 0.7),
			Vector2(1.42, 0.62), Vector2(1.08, 0.36), Vector2(1.02, -0.02), Vector2(1.3, -0.36), Vector2(1.62, -0.48),
			Vector2(1.34, -0.72), Vector2(1.18, -1.06), Vector2(1.38, -1.42), Vector2(1.72, -1.5), Vector2(1.3, -1.9),
			Vector2(0.0, -2.08), Vector2(-1.3, -1.92), Vector2(-2.02, -1.42), Vector2(-2.12, -0.7), Vector2(-1.76, 0.0)]
	var bitten := [5, 6, 7, 8, 10, 11, 12]
	var base: Array = []
	var top: Array = []
	var crumb: Array = []
	for i in outline.size():
		var p := (outline[i] as Vector2) * 1.15
		base.append(b + p.rotated(a))
		top.append(_hi(b + p.rotated(a), thick))
		crumb.append(_hi(b + (p * (1.0 if i in bitten else 0.84)).rotated(a), thick))
	_shade(base, SUN * thick)
	_cut(base, INK, 0.03)
	_cut(top, INK, 0.03)
	_poly(_rough(crumb, 0.03, 0.25), PAPER)
	# The holes in the crumb, and the crust's light along its north-west.
	for k in 14:
		var p := Vector2(_rng.randf_range(-1.6, 1.0), _rng.randf_range(-1.7, 1.3)) * 1.15
		_blob(_hi(b + p.rotated(a), thick), _rng.randf_range(0.05, 0.12))
	_brush([_hi(b + Vector2(-2.3, -0.4).rotated(a), thick), _hi(b + Vector2(-1.9, -1.75).rotated(a), thick),
			_hi(b + Vector2(-0.6, -2.35).rotated(a), thick)], 0.16, PAPER)
	# The grooves of the teeth in the bites.
	for f: Array in [[Vector2(1.1, 0.4), 0.0], [Vector2(1.06, -0.05), 0.4], [Vector2(1.2, -0.85), 0.1], [Vector2(1.25, -1.2), -0.3]]:
		var p: Vector2 = _hi(b + ((f[0] as Vector2) * 1.15).rotated(a), thick)
		var d := Vector2(-0.4, 0.0).rotated(a + float(f[1]))
		_line([p, p + d], INK, 0.06)
		_line([p + d.orthogonal().normalized() * 0.14, p + d.orthogonal().normalized() * 0.14 + d * 0.8], INK, 0.06)
	# Crumbs, and the droppings in a trail away over the desk.
	for k in 9:
		var p := b + Vector2(_rng.randf_range(0.8, 4.0), _rng.randf_range(-1.0, 2.6))
		_blob(p, _rng.randf_range(0.1, 0.22), PAPER if k % 3 != 0 else INK)
	for k in 6:
		var p := b + Vector2(3.0 + k * 0.85 + _j(0.2), 2.4 + k * 0.32 + _j(0.25))
		_cut(_rough(_ell(p, 0.22, 0.12, 0.3 + _j(0.4), 0.05, 8), 0.02, 0.2), INK, 0.01)
		_line([p + Vector2(-0.1, -0.08), p + Vector2(0.06, -0.1)], PAPER, 0.05)


# ---------------------------------------------------------------- what moves
## Chimney smoke rising from the origin and bending east in the wind: one column of
## overlapping puffs that swells as it climbs, its last puffs breaking off and
## shrinking away; each drawing has them a third of a puff further up. The light
## is cut along the column's west side in a few curls.
func _smoke(k: int) -> void:
	var n := 6
	var col: Array = []
	for i in n:
		var s := (i + k / 3.0) / n
		var c := Vector2(pow(s, 1.5) * 1.9 + sin(s * 5.0 + 0.6) * 0.12, -0.3 - s * 3.6)
		var r := (0.24 + 0.36 * s) * clampf((1.0 - s) / 0.28, 0.0, 1.0)
		col.append([c, r, s])
	# The column's spine, so the puffs hang together.
	var spine: Array = [Vector2(0.0, 0.05)]
	for p: Array in col:
		if float(p[2]) < 0.72:
			spine.append(p[0])
	_brush(spine, 0.42, INK, true)
	for p: Array in col:
		var c: Vector2 = p[0]
		var r: float = p[1]
		if r < 0.09:
			continue
		var pts: Array = []
		for j in 11:
			var a := TAU * j / 11.0
			pts.append(c + Vector2(cos(a), sin(a) * 0.8) * r * _rng.randf_range(0.82, 1.1))
		_poly(pts, INK)
	for p: Array in col:
		var c: Vector2 = p[0]
		var r: float = p[1]
		if r > 0.34:
			_sliver(c + Vector2(-0.85, 0.1) * r, c + Vector2(-0.05, -0.72) * r, 0.12)


## A pennant on its pole, standing at the origin, streaming east in the wind.
func _flag(k: int) -> void:
	_line([Vector2(0.0, 0.1), Vector2(0.0, -1.95)], INK, 0.13)
	var up: Array = []
	var down: Array = []
	for i in 11:
		var t := i / 10.0
		var y := -1.62 + sin(t * 5.2 - k * 2.1) * 0.18 * t
		var h := 0.28 * (1.0 - 0.5 * t)
		up.append(Vector2(t * 2.0, y - h))
		down.append(Vector2(t * 2.0, y + h))
	var notch := Vector2(1.62, -1.62 + sin(5.2 * 0.81 - k * 2.1) * 0.15)
	down.reverse()
	_poly(up + [notch] + down, INK)
	_sliver(Vector2(0.1, (up[0] as Vector2).y + 0.08), (up[5] as Vector2) + Vector2(0.0, 0.06), 0.09)


## A crow seen as the map draws one: two wings in an M, up (0) or down (1).
func _crow(k: int) -> void:
	var s := 1.6
	var lift := -0.42 if k == 0 else 0.16
	var bend := -0.3 if k == 0 else -0.1
	_brush([Vector2(0.06, 0.02) * s, Vector2(-0.3, bend) * s, Vector2(-0.74, lift) * s], 0.24 * s, INK, true)
	_brush([Vector2(-0.04, 0.02) * s, Vector2(0.32, bend + 0.02) * s, Vector2(0.78, lift + 0.05) * s], 0.24 * s, INK, true)
	_blob(Vector2(0.0, 0.02) * s, 0.16 * s)
	_blob(Vector2(0.05, -0.14) * s, 0.08 * s)
	_poly([Vector2(-0.1, 0.1) * s, Vector2(0.0, 0.34) * s, Vector2(0.12, 0.1) * s], INK)


## A sheep at graze facing west, its feet on the origin: its head down in the grass
## (0) or up (1). Pale wool in an ink rim, its curls cut in ink, its head black.
func _sheep(k: int) -> void:
	var c := Vector2(0.06, -0.46)
	for leg: Vector2 in [Vector2(-0.3, 0.0), Vector2(-0.14, 0.04), Vector2(0.22, 0.0), Vector2(0.36, 0.03)]:
		_brush([Vector2(leg.x + 0.01, -0.34), leg], 0.12, INK, true)
	_poly(_rough(_oval(c, 0.56, 0.34, 14), 0.04), INK)
	_poly(_rough(_oval(c + Vector2(0.04, -0.04), 0.43, 0.23, 12), 0.05), ROAD)
	for curl: Array in [[Vector2(-0.22, -0.06), 0.24], [Vector2(0.04, -0.13), 0.15], [Vector2(0.27, -0.02), 0.3]]:
		var at: Vector2 = c + (curl[0] as Vector2)
		var l: float = curl[1]
		_sliver(at + Vector2(-l * 0.5, l * 0.25), at + Vector2(l * 0.5, -l * 0.25), 0.075, INK)
	# Its long black face, down in the grass or lifted, an ear laid back off it.
	var head: Array = [Vector2(-0.36, -0.66), Vector2(-0.54, -0.58), Vector2(-0.74, -0.12), Vector2(-0.62, -0.04), Vector2(-0.4, -0.34)] if k == 0 \
			else [Vector2(-0.36, -0.68), Vector2(-0.52, -0.86), Vector2(-0.84, -0.7), Vector2(-0.8, -0.58), Vector2(-0.42, -0.42)]
	_poly(_rough(head, 0.02), INK)
	var ear: Vector2 = (head[1] as Vector2).lerp(head[0], 0.3)
	_sliver(ear, ear + (Vector2(0.24, 0.02) if k == 0 else Vector2(0.22, -0.12)), 0.1, INK)


## A man on the roads, bent under the sack on his back, his staff out before him, in
## four drawings of his stride (0 and 2 his feet apart, 1 and 3 passing), facing east
## (`side` 1) or west (-1), his feet on the origin. The sack is the big thing; his
## face stays in the hood's dark.
func _walker(k: int, side: float) -> void:
	var q := func(v: Vector2) -> Vector2: return Vector2(v.x * side, v.y)
	var up := -0.05 if k % 2 == 1 else 0.0
	var feet: Array = [[Vector2(-0.26, 0.0), Vector2(0.27, 0.0)], [Vector2(-0.04, 0.0), Vector2(0.1, -0.13)],
			[Vector2(0.25, 0.0), Vector2(-0.24, 0.0)], [Vector2(0.07, -0.13), Vector2(-0.02, 0.0)]][k]
	var hip := Vector2(0.0, -0.64 + up)
	for f: Vector2 in feet:
		_brush([q.call(hip), q.call(hip.lerp(f, 0.5) + Vector2(0.06, 0.0)), q.call(f)], 0.17, INK, true)
	_poly(_rough([q.call(Vector2(-0.3, -0.5 + up)), q.call(Vector2(-0.4, -0.98 + up)), q.call(Vector2(-0.22, -1.3 + up)),
			q.call(Vector2(0.06, -1.48 + up)), q.call(Vector2(0.29, -1.38 + up)), q.call(Vector2(0.31, -1.17 + up)),
			q.call(Vector2(0.2, -0.96 + up)), q.call(Vector2(0.33, -0.54 + up)), q.call(Vector2(0.0, -0.44 + up))], 0.03), INK)
	var sack := Vector2(-0.44, -1.14 + up)
	_blob(q.call(sack), 0.36)
	_sliver(q.call(sack + Vector2(-0.22, 0.22)), q.call(sack + Vector2(0.24, -0.26)), 0.08)
	_sliver(q.call(Vector2(0.28, -1.35 + up)), q.call(Vector2(0.08, -1.49 + up)), 0.07)
	_sliver(q.call(Vector2(0.27, -0.6 + up)), q.call(Vector2(0.2, -1.0 + up)), 0.065)
	var hand := Vector2(0.36, -0.98 + up)
	var tip := Vector2(0.66, 0.0) if k < 2 else Vector2(0.3, 0.0)
	_brush([q.call(hand + (hand - tip).normalized() * 0.34), q.call(hand), q.call(tip)], 0.1, INK)


## A candle's flame standing on the origin: red tongues in a black rim, a bone heart;
## drawn as the camera sees it over the candle, its height shortened (_stand()).
func _flame(k: int) -> void:
	_stand(PROPS["candle"])
	var h: float = [1.25, 1.45, 1.1, 1.35][k]
	var lean: float = [0.05, -0.14, 0.16, -0.04][k]
	var pts: Array = []
	for i in 7:
		var a := PI * i / 6.0
		pts.append(Vector2(cos(a) * 0.27, -0.26 + sin(a) * 0.26))
	pts.append(Vector2(-0.32, -0.55))
	if k == 1 or k == 3:
		pts.append(Vector2(-0.34, -0.8))
		pts.append(Vector2(-0.52, -1.0 + lean))
		pts.append(Vector2(-0.22, -0.85))
	pts.append(Vector2(-0.16 + lean * 0.5, -h * 0.72))
	pts.append(Vector2(lean, -h))
	pts.append(Vector2(0.18 + lean * 0.6, -h * 0.68))
	if k == 2:
		pts.append(Vector2(0.3, -0.85))
		pts.append(Vector2(0.48, -1.05))
		pts.append(Vector2(0.36, -0.7))
	pts.append(Vector2(0.32, -0.5))
	_poly(_rough(_seen_up(pts), 0.02, 0.2), RED, INK, 0.12)
	_poly(_seen_up([Vector2(-0.1, -0.14), Vector2(-0.12, -0.36), Vector2(lean * 0.3, -0.62), Vector2(0.11, -0.34), Vector2(0.09, -0.12)]), PAPER)


## Points drawn standing up (y up toward the north) as the camera sees them over the
## thing being drawn: a third larger, their heights laid along `_up`.
func _seen_up(pts: Array) -> Array:
	var out: Array = []
	for p: Vector2 in pts:
		out.append(Vector2(p.x * 1.3, 0.0) + _up * (-p.y * 1.45))
	return out


## A fire burning in a ruin, standing on the origin as the map draws it, after the
## user's concept of 2026-12-10: one tall body of flame of five tongues in our red
## inside a single black rim, each tongue swelling above its foot, leaning east in the
## wind and flicking its tip one way and the other; a bone heart low inside it with
## tongues of its own; licks torn off the top rising away; charred beams and coals at
## its foot, a few sparks. Each of its six poses licks it up anew. `size` 1 stands
## about 3.6 m high (a great fire is 1.3, a small one 0.75).
func _blaze(k: int, size: float) -> void:
	var ph := k * TAU / 6.0
	var z := size
	# The tongues: [across, width at the foot, height, its own phase].
	var tongues := [[-1.02, 0.78, 1.5, 0.0], [-0.52, 0.92, 2.5, 1.7], [0.04, 1.08, 3.6, 3.1], [0.6, 0.9, 2.7, 4.4],
			[1.08, 0.74, 1.6, 5.6]]
	var bodies: Array = []
	var hearts: Array = []
	var tip := Vector2.ZERO
	for t: Array in tongues:
		var q: float = t[3]
		var h := float(t[2]) * (1.0 + 0.2 * sin(ph + q))
		var lean := 0.36 + 0.24 * sin(ph + q * 0.7)
		var flick := 0.5 * sin(ph * 2.0 + q)
		var bend := 0.16 * sin(ph + q * 1.3)
		var foot := Vector2(float(t[0]), 0.12)
		var body := _lick(foot * z, float(t[1]) * z, h * z, lean * z, flick * z, bend * z)
		bodies.append(_rough(body, 0.025 * z, 0.3 * z))
		if h > 1.9:
			hearts.append(_lick((foot + Vector2(0.03, -0.05)) * z, float(t[1]) * 0.56 * z, h * 0.58 * z, lean * 0.5 * z,
					flick * 0.35 * z, bend * 0.6 * z))
		if float(t[2]) > 3.0:
			tip = (foot + Vector2(lean + flick, -h)) * z
	# One rim round them all: every body fattened in black first, then the red over.
	for b: Array in bodies:
		_poly(b, INK, INK, 0.26 * z)
	for b: Array in bodies:
		_poly(b, RED)
	for h: Array in hearts:
		_poly(h, PAPER)
	# A lick torn off the top in most poses, rising and shrinking away.
	if k % 3 != 2:
		var u := fposmod(k / 6.0, 1.0)
		var at := tip + Vector2(0.25 + 0.4 * u, -0.45 - 0.9 * u) * z
		var w := 0.36 * (1.0 - 0.5 * u) * z
		var lick := _lick(at, w, w * 2.2, 0.1 * z, 0.14 * sin(ph * 2.0) * z, 0.0)
		_poly(lick, INK, INK, 0.18 * z)
		_poly(lick, RED)
	# Its foot hidden behind what burns: charred beams across it, black lumps, coals.
	_brush([Vector2(-1.5, 0.3) * z, Vector2(1.35, 0.02) * z], 0.36 * z, INK, true)
	_brush([Vector2(-1.2, -0.02) * z, Vector2(1.5, 0.3) * z], 0.3 * z, INK, true)
	for c: Array in [[Vector2(-1.35, 0.22), 0.3], [Vector2(-0.3, 0.3), 0.24], [Vector2(0.75, 0.28), 0.27], [Vector2(1.4, 0.18), 0.22]]:
		_cut(_oval((c[0] as Vector2) * z, float(c[1]) * z, float(c[1]) * 0.7 * z, 9), INK, 0.03 * z)
	for c: Vector2 in [Vector2(-0.75, 0.16), Vector2(0.2, 0.2), Vector2(1.05, 0.12)]:
		_poly(_oval(c * z, 0.14 * z, 0.07 * z, 8), RED)
	_sliver(Vector2(-1.35, 0.14) * z, Vector2(-0.2, -0.06) * z, 0.08 * z)
	# Sparks rising off it.
	for i in 4:
		var u := fposmod(k / 6.0 + i / 4.0, 1.0)
		var p := Vector2(-0.7 + i * 0.45 + u * 0.9 + sin(u * 5.0 + i) * 0.2, -2.0 - u * 2.2) * z
		var r := 0.08 * (1.0 - u * 0.5) * maxf(z, 0.75)
		_poly(_oval(p, r, r, 6), RED if i % 2 == 0 else INK)


## A tongue of flame standing on `base`, `w` across its foot and `h` high: it swells a
## little above its foot, bends `bend` this way and that up its length, leans `lean`
## east by its tip and flicks `flick` there (east if more than 0).
func _lick(base: Vector2, w: float, h: float, lean: float, flick: float, bend := 0.0) -> Array:
	var left: Array = []
	var right: Array = []
	var n := 11
	for i in n:
		var u := i / float(n - 1)
		var mid := lean * u * u + flick * pow(u, 4.0) + bend * sin(u * TAU)
		var half := w * 0.5 * pow(1.0 - u, 0.8) * (1.0 + 0.36 * sin(u * PI))
		left.append(base + Vector2(mid - half, -h * u))
		right.append(base + Vector2(mid + half, -h * u))
	right.reverse()
	return left + right.slice(1)


## Smoke billowing up off a great fire, after the user's concept of 2026-12-10, from
## the origin (in the fire's upper flames): a black column of billows that swells as
## it climbs and bends east in the wind, its billows each a little to one side of the
## last, its head breaking up; each of its six poses has them a sixth of a billow
## further up. A curl of light is cut in its greatest billows, and the light lies
## along its west side.
func _plume(k: int) -> void:
	var n := 7
	var lobes: Array = []
	for i in n:
		var u := (i + k / 6.0) / n
		var r := (0.55 + 1.1 * u) * clampf((1.0 - u) / 0.2, 0.0, 1.0)
		var c := Vector2(3.0 * pow(u, 1.6) + 0.3 * sin(u * 6.5), -0.2 - u * 7.0)
		c.x += 0.24 * r * (1.0 if i % 2 == 0 else -1.0)
		lobes.append([c, r, u])
	# Its spine, so the billows hang together.
	var spine: Array = [Vector2(0.0, 0.1)]
	for l: Array in lobes:
		if float(l[2]) < 0.78:
			spine.append(l[0])
	_brush(spine, 1.05, INK, true)
	for l: Array in lobes:
		var c: Vector2 = l[0]
		var r: float = l[1]
		if r < 0.1:
			continue
		var pts: Array = []
		var bump := _rng.randf_range(0.0, TAU)
		for j in 14:
			var a := TAU * j / 14.0
			var rr := r * (1.0 + 0.13 * sin(a * 3.0 + bump)) * _rng.randf_range(0.93, 1.05)
			pts.append(c + Vector2(cos(a), sin(a) * 0.86) * rr)
		_poly(pts, INK)
	for l: Array in lobes:
		var c: Vector2 = l[0]
		var r: float = l[1]
		if r > 0.95 and r < 1.4:
			# A curl cut in it, turning in from its west side.
			var curl: Array = []
			for j in 8:
				var t := j / 7.0
				var a := PI * 0.85 + t * PI * 1.35
				curl.append(c + Vector2(cos(a), sin(a) * 0.86) * r * lerpf(0.72, 0.28, t))
			_brush(curl, 0.16 * r, PAPER)
		if r > 0.5:
			_sliver(c + Vector2(-0.88, 0.15) * r, c + Vector2(-0.2, -0.78) * r, 0.14)


# ---------------------------------------------------------------- strokes
## `pts` with every edge broken every `step` metres and nudged off its line by up
## to `amp`: a knife's edge, not a ruler's.
func _rough(pts: Array, amp := 0.05, step := 0.45, closed := true) -> Array:
	var out: Array = []
	var n := pts.size()
	for k in (n if closed else n - 1):
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[(k + 1) % n]
		var m := maxi(1, int(a.distance_to(b) / step))
		var nrm := (b - a).normalized().orthogonal()
		out.append(a)
		for i in range(1, m):
			out.append(a.lerp(b, float(i) / m) + nrm * _j(amp))
	if not closed:
		out.append(pts[-1])
	return out


## A shape cut out: `pts` filled, its edges roughened.
func _cut(pts: Array, fill: String, amp := 0.05) -> void:
	_poly(_rough(pts, amp), fill)


## A brush stroke along `path`: `w` wide at its belly, thinning to nothing at both
## ends, or from full at its head to nothing at its tail when `blunt`.
func _brush(path: Array, w: float, fill := INK, blunt := false) -> void:
	var n := path.size()
	if n < 2:
		return
	var l: Array = []
	var r: Array = []
	for i in n:
		var a: Vector2 = path[maxi(i - 1, 0)]
		var b: Vector2 = path[mini(i + 1, n - 1)]
		var nrm := (b - a).normalized().orthogonal()
		var t := float(i) / (n - 1)
		var prof := sin(lerpf(0.5 if blunt else 0.0, 1.0, t) * PI)
		var ww := w * 0.5 * pow(maxf(prof, 0.0), 0.5) * _rng.randf_range(0.8, 1.1)
		l.append((path[i] as Vector2) + nrm * ww)
		r.append((path[i] as Vector2) - nrm * ww)
	r.reverse()
	_poly(l + r, fill)


## A sliver: a cut from `a` tapering to nothing at `b`, `w` at its widest.
func _sliver(a: Vector2, b: Vector2, w: float, fill := PAPER) -> void:
	var nrm := (b - a).normalized().orthogonal() * w * 0.5
	var m := a.lerp(b, 0.28)
	_poly([a, m + nrm, b, m - nrm], fill)


## A round-headed opening, its foot on `foot`, `w` wide and `h` high.
func _arch(cx: float, foot: float, w: float, h: float) -> Array:
	var pts: Array = [Vector2(cx - w * 0.5, foot)]
	for i in 9:
		var a := PI - PI * i / 8.0
		pts.append(Vector2(cx + cos(a) * w * 0.5, foot - h + w * 0.5 - sin(a) * w * 0.5))
	pts.append(Vector2(cx + w * 0.5, foot))
	return pts


func _box(x0: float, z0: float, x1: float, z1: float) -> Array:
	return [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]


## A lump of ink about `c`, `r` across: a bush, a stone.
func _blob(c: Vector2, r: float, fill := INK) -> void:
	var pts: Array = []
	for i in 8:
		var a := TAU * i / 8.0
		pts.append(c + Vector2(cos(a), sin(a) * 0.8) * r * _rng.randf_range(0.75, 1.1))
	_poly(pts, fill)


# ---------------------------------------------------------------- land
## The pale rise a landmark stands on, its front brushed black on both sides of
## where the road comes in.
func _ground(b: Vector2, half: float, back: float, front: float) -> void:
	var c := Vector2(b.x, b.y - back * 0.5 + front * 0.5)
	var ry := (back + front) * 0.5
	var pts: Array = []
	for i in 30:
		var a := TAU * i / 30.0
		var squash := 1.0 if sin(a) > 0.0 else 0.85
		pts.append(c + Vector2(cos(a) * half * _rng.randf_range(0.95, 1.03), sin(a) * ry * squash * _rng.randf_range(0.93, 1.03)))
	_cut(pts, ROAD, 0.08)
	for arc: Vector2 in [Vector2(0.6, 1.0), Vector2(0.0, 0.4)]:
		var path: Array = []
		for i in 14:
			var a := PI * lerpf(arc.x, arc.y, i / 13.0)
			path.append(c + Vector2(cos(a) * half, sin(a) * ry + 0.12))
		_brush(path, 0.46)


func _grounds() -> void:
	_ground(Land.base("town"), 12.8, 5.0, 1.0)
	_ground(Land.base("harbour") + Vector2(-2.6, 0.0), 6.6, 3.6, 1.0)
	_ground(Land.base("pits"), 8.6, 3.6, 0.9)
	_ground(Land.base("countryside") + Vector2(-1.6, 0.0), 7.6, 3.4, 0.7)
	_ground(Land.base("abbey"), 6.8, 2.6, 1.0)
	_ground(Land.base("nest"), 5.6, 2.0, 1.2)
	_ground(Land.base("starstone"), 5.4, 2.4, 1.0)
	_ground(Land.base("night"), 3.4, 1.6, 0.8)


## A hedge from `a` to `b`: a ragged line of bushes.
func _hedge(a: Vector2, b: Vector2, size := 1.0) -> void:
	var n := maxi(2, int(a.distance_to(b) / 0.5))
	var path: Array = []
	for i in n + 1:
		path.append(a.lerp(b, float(i) / n) + Vector2(0.0, _j(0.06)))
	_brush(path, 0.32 * size)
	for i in n:
		if _rng.randf() < 0.75:
			var at := a.lerp(b, (i + _rng.randf()) / n)
			_blob(at + Vector2(0.0, -0.16 * size), _rng.randf_range(0.16, 0.34) * size)


## A patch of ploughland seen across: two plots parted by a hedge, their back edges
## hedged, their furrows thick strokes slanting over them.
func _field(c: Vector2, size: Vector2, lean: float) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var skew := lean * size.y
	var bl := c + Vector2(-hx + skew * 0.5, -hy)
	var br := c + Vector2(hx + skew * 0.5, -hy)
	var fl := c + Vector2(-hx - skew * 0.5, hy)
	var fr := c + Vector2(hx - skew * 0.5, hy)
	var split := 0.46 + _j(0.06)
	var mb := bl.lerp(br, split)
	var mf := fl.lerp(fr, split + 0.06)
	var drop := Vector2(0.0, size.y * 0.16)
	# Furrows: thick strokes, those of the first plot running with its sides, the
	# second's slanting across, each its own length.
	var front := fl.y
	var wide := bl.distance_to(mb)
	var n := int(fl.distance_to(mf) / 0.62)
	for i in n:
		var u := (i + 0.4) / n
		var a := mb.lerp(mf, u * 0.92) + Vector2(-0.45, 0.0)
		var l := minf(wide * _rng.randf_range(0.5, 0.85), (front - a.y) / 0.55)
		if l > 0.8:
			_sliver(a, a + Vector2(-0.84, 0.55) * l, _rng.randf_range(0.2, 0.28), INK)
	n = int(mf.distance_to(mb + drop) / 0.7)
	for i in n:
		var u := (i + 0.5) / n
		var a := (mb + drop).lerp(mf, u)
		var e := (br + drop).lerp(fr, clampf(u + 0.4, 0.0, 1.0))
		_sliver(a.lerp(e, _rng.randf_range(0.08, 0.2)), a.lerp(e, _rng.randf_range(0.55, 0.85)), _rng.randf_range(0.2, 0.28), INK)
	_hedge(bl, mb)
	_hedge(mb + drop, br + drop, 0.9)
	_hedge(mb, mf + Vector2(0.0, -0.4), 0.8)
	_hedge(fl + Vector2(0.4, 0.2), mf + Vector2(-0.6, 0.3), 0.9)


func _river() -> void:
	var pts := _smooth(Land.RIVER, 0.5, 0.0)
	# It runs off the paper at its torn head and foot, not onto the desk.
	var on: Array = []
	for p: Vector2 in pts:
		if p.y > Land.PAPER.position.y + 0.9 and p.y < Land.PAPER.end.y - 0.9:
			on.append(p)
	# In the game the river is drawn whole on its ribbon instead (shire_river.gdshader),
	# over the same stretch.
	if not _apart:
		_line(pts, TEAL, 1.9)
	# Its glints: broken pale lines running with the water.
	var k := 2
	while k < pts.size() - 4:
		var l := _rng.randi_range(2, 6)
		var seg: Array = []
		var off := Vector2(_j(0.35), 0.0)
		for i in l:
			seg.append((pts[mini(k + i, pts.size() - 1)] as Vector2) + off)
		# In the game the river's own cuts run instead (the same dice thrown, so the
		# rest of the sheet is drawn alike).
		if not _apart:
			_line(seg, GLINT, 0.18)
		k += l + _rng.randi_range(2, 6)


## Below a ravaged Area by the water the river runs red (Land.BLEEDS), on the whole
## sheet alone and on its own dice: red from where it seeps up against the stream to
## where it breaks, then red threads drawn out down the stream, fewer as they go,
## clots black in the red. In the game it runs instead, as one of the river's own
## strands (shire_river.gdshader).
func _bleed() -> void:
	if _apart:
		return
	var st := _rng.state
	_rng.seed = 977
	var pts := _smooth(Land.RIVER, 0.5, 0.0)
	for id: String in Land.BLEEDS:
		if not id in _burnt():
			continue
		var span: Vector3 = Land.BLEEDS[id]
		var red: Array = []
		for p: Vector2 in pts:
			if p.y > span.x and p.y < span.y:
				red.append(p)
		_line(red, RED, 1.9)
		for i in red.size() - 1:
			if _rng.randf() < 0.3:
				_line([red[i], red[i + 1]], INK, 0.22)
		for k in 9:
			var lane := _rng.randf_range(-0.6, 0.6)
			var from := _rng.randf_range(span.y - 1.5, lerpf(span.y, span.z, 0.7))
			var l := _rng.randf_range(1.2, 3.2) * (1.0 - (from - span.y) / (span.z - span.y) * 0.6)
			var seg: Array = []
			for p: Vector2 in pts:
				if p.y > from and p.y < from + l:
					seg.append(p)
			if seg.size() >= 2:
				var along := ((seg[seg.size() - 1] as Vector2) - (seg[0] as Vector2)).normalized()
				var off := along.orthogonal() * lane
				_sliver((seg[0] as Vector2) + off, (seg[seg.size() - 1] as Vector2) + off, 0.3, RED)
	_rng.state = st


## A road: white, edged in black that runs on and breaks a little.
func _road(path: Array) -> void:
	_line(path, ROAD, 1.5)
	# Nicks in its edges.
	for k in range(1, path.size() - 1, 3):
		if _rng.randf() < 0.35:
			var p: Vector2 = path[k]
			var along := ((path[k + 1] as Vector2) - (path[k - 1] as Vector2)).normalized()
			var side := along.orthogonal() * (1.0 if _rng.randf() < 0.5 else -1.0)
			_poly([p + side * 0.95 - along * 0.25, p + side * 0.55, p + side * 0.95 + along * 0.25], INK)


## A humped stone bridge seen from its side: the deck arching over the water, the
## arch's black mouth under it, a post at each end.
func _bridge(c: Vector2) -> void:
	var half := 2.7
	var rise := 1.0
	var top: Array = []
	var under: Array = []
	for i in 13:
		var t := float(i) / 12.0
		var x := lerpf(c.x - half, c.x + half, t)
		var y := c.y - 0.75 - sin(t * PI) * rise
		top.append(Vector2(x, y))
		under.append(Vector2(x, y + 1.15))
	# The face below the deck, down to the water, and the arch black in it.
	var face: Array = under.duplicate()
	face.append(Vector2(c.x + half - 0.3, c.y + 1.3))
	face.append(Vector2(c.x - half + 0.3, c.y + 1.3))
	_cut(face, ROAD, 0.03)
	var mouth: Array = [Vector2(c.x - 1.6, c.y + 1.35)]
	for i in 9:
		var a := PI - PI * i / 8.0
		mouth.append(Vector2(c.x + cos(a) * 1.6, c.y + 1.35 - sin(a) * 1.25))
	mouth.append(Vector2(c.x + 1.6, c.y + 1.35))
	_cut(mouth, INK, 0.04)
	var deck: Array = top.duplicate()
	var low := under.duplicate()
	low.reverse()
	_poly(deck + low, ROAD, INK, 0.26)
	# The parapet's stones, a few cut lines along it.
	for i in 4:
		var t := _rng.randf_range(0.15, 0.85)
		var p: Vector2 = (top[int(t * 12)] as Vector2) + Vector2(0.0, 0.5)
		_sliver(p, p + Vector2(_rng.randf_range(0.7, 1.2), _j(0.08)), 0.1, INK)
	for x: float in [c.x - half - 0.2, c.x + half + 0.2]:
		_cut(_box(x - 0.36, c.y - 2.3, x + 0.36, c.y + 1.2), INK, 0.03)
		_cut(_box(x - 0.48, c.y - 2.5, x + 0.48, c.y - 2.1), INK, 0.02)
		_sliver(Vector2(x - 0.12, c.y - 1.9), Vector2(x - 0.12, c.y - 0.6), 0.14)


## A fir: tiers of drooping, ragged boughs to a point, black.
func _pine(base: Vector2, h: float) -> void:
	var w := h * 0.34
	var tiers := 5 if h < 3.8 else 6
	var step := h * 0.84 / tiers
	var left: Array = [Vector2(base.x - 0.2, base.y + 0.4)]
	var right: Array = [Vector2(base.x + 0.2, base.y + 0.4)]
	for t in tiers:
		var f := float(t) / tiers
		var y := base.y - h * (0.04 + 0.84 * f)
		for s: float in [-1.0, 1.0]:
			var ww := w * (1.0 - 0.84 * f) * _rng.randf_range(0.85, 1.12)
			var side: Array = left if s < 0.0 else right
			side.append(Vector2(base.x + s * ww, y + step * 0.22 + _j(0.06)))
			side.append(Vector2(base.x + s * ww * 0.58, y - step * 0.12))
			side.append(Vector2(base.x + s * ww * 0.76, y - step * 0.02))
			side.append(Vector2(base.x + s * ww * 0.3, y - step * 0.58))
	right.reverse()
	_poly(left + [Vector2(base.x + _j(0.04), base.y - h)] + right, INK)


## A clump of firs, the tallest in its middle, standing in one ragged black band.
func _pines(c: Vector2, n: int, spread: float) -> void:
	_cast_hatch(c.x - spread * 0.4, c.x + spread + 1.4, c.y + spread * 0.3 + 0.5, spread * 0.85, 4, int(c.x * 31.0 + c.y * 7.0))
	var trees: Array = []
	for k in n:
		trees.append(Vector2(c.x + _rng.randf_range(-spread, spread), c.y + _rng.randf_range(-spread * 0.3, spread * 0.3)))
	trees.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for t: Vector2 in trees:
		var mid := 1.0 - absf(t.x - c.x) / (spread + 0.01)
		_pine(t, _rng.randf_range(2.8, 3.6) + 2.0 * mid)
	var foot := c.y + spread * 0.3
	var top: Array = []
	var bottom: Array = []
	var x := c.x - spread - 1.4
	var x1 := c.x + spread + 1.4
	while x <= x1:
		var t := (x - (c.x - spread - 1.4)) / (x1 - (c.x - spread - 1.4))
		var thick := sin(t * PI)
		top.append(Vector2(x, foot - 0.3 * thick + _j(0.1)))
		bottom.append(Vector2(x + _j(0.15), foot + thick * _rng.randf_range(0.3, 0.9)))
		x += 0.45
	bottom.reverse()
	_poly(top + bottom, INK)


## Mountains: three ranges, back to front, each black with its snow lying on its
## west faces, the black running down into the snow in streaks.
func _mountains(c: Vector2, size: float) -> void:
	for p: Array in [[Vector2(-0.95, 0.0), 0.75], [Vector2(0.25, -0.15), 1.0], [Vector2(1.25, 0.45), 0.62]]:
		var at := c + (p[0] as Vector2) * size
		var h := size * float(p[1]) * _rng.randf_range(0.9, 1.05)
		var w := h * 1.15
		var peak := at + Vector2(_j(0.3), -h)
		var bl := at + Vector2(-w, 0.0)
		var br := at + Vector2(w * 0.95, 0.0)
		var left: Array = []
		var right: Array = []
		for i in range(1, 6):
			var t := i / 6.0
			left.append(bl.lerp(peak, t) + Vector2(_j(0.15), _rng.randf_range(-0.1, 0.35) * h * 0.12))
			right.append(peak.lerp(br, t) + Vector2(_j(0.15), _rng.randf_range(-0.1, 0.35) * h * 0.12))
		# Its foot ragged, the paper biting up into it.
		var foot: Array = []
		for i in range(1, 9):
			var x := lerpf(br.x, bl.x, i / 9.0)
			foot.append(Vector2(x + _j(0.2), at.y - (h * _rng.randf_range(0.1, 0.22) if i % 2 == 1 else _rng.randf_range(-0.1, 0.1))))
		_poly([bl] + left + [peak] + right + [br] + foot, INK)
		# The snow over the west face, its foot in teeth; the east face black.
		var mid := Vector2(peak.x + w * 0.1, at.y - h * 0.3)
		var snow: Array = [peak + Vector2(0.0, 0.18)]
		for i in range(4, -1, -1):
			snow.append((left[i] as Vector2) + Vector2(0.22, 0.16))
		var from := bl.lerp(peak, 0.1) + Vector2(0.5, 0.0)
		for i in range(1, 8):
			var q := from.lerp(mid, i / 8.0)
			snow.append(q + Vector2(0.0, (-h * 0.13) if i % 2 == 1 else h * 0.02))
		snow.append(mid)
		snow.append(peak.lerp(mid, 0.45) + Vector2(_j(0.15), 0.0))
		snow.append(peak + Vector2(w * 0.04, h * 0.12))
		_cut(snow, PAPER, 0.04)
		# Black running down into the snow from the ridges.
		for i in 3:
			var at2 := peak.lerp(mid, _rng.randf_range(0.2, 0.7))
			_sliver(at2, at2 + Vector2(-w * _rng.randf_range(0.2, 0.35), h * _rng.randf_range(0.15, 0.3)), h * 0.06, INK)
		_sliver((left[2] as Vector2) + Vector2(0.1, 0.1), (left[2] as Vector2) + Vector2(w * 0.3, h * 0.12), h * 0.05, INK)


func _tuft(c: Vector2) -> void:
	for k in 5:
		var a := -PI * 0.5 + (k - 2) * 0.32
		_sliver(c + Vector2((k - 2) * 0.12, 0.05), c + Vector2(cos(a), sin(a)) * _rng.randf_range(0.6, 1.0), 0.14, INK)


# ---------------------------------------------------------------- buildings
## A house in three-quarter view standing on `base`, the middle of its gable end's
## foot. The gable end faces the camera, lit: paper-white, edged black, its door and
## windows black. The long side runs back toward `side` (-1 west, 1 east) in shade,
## its windows cut pale, or lit with them black. The roof is black over both, the
## light caught on it in slivers. `o` may set: lit (the long side lit), arched (its
## windows tall), door (width, 0 for none), door_h, door_at (off the middle),
## wins (front windows' offsets), chimney.
func _house3(base: Vector2, w: float, h: float, roof: float, depth: float, side: float, o := {}) -> void:
	var hw := w * 0.5
	var top := base.y - h
	var back := Vector2(side * depth * 0.6, -depth * 0.42)
	var corner := Vector2(base.x + side * hw, base.y)
	var eave := Vector2(corner.x, top)
	var apex := Vector2(base.x, top - roof)
	var lit: bool = o.get("lit", false)
	# The long side and its windows.
	var wall := [corner, eave, eave + back, corner + back]
	if lit:
		_poly(_rough(wall, 0.03), ROAD, INK, 0.16)
	else:
		_cut(wall, INK, 0.03)
	var along := back.normalized()
	var n := maxi(1, int(depth / 1.8))
	var win := INK if lit else PAPER
	for i in n:
		var p := corner + back * ((i + 0.55) / (n + 0.1)) + Vector2(0.0, -h * 0.22)
		if o.get("arched", false):
			var tall := h * 0.5
			_poly([p, p + along * 0.55, p + along * 0.55 + Vector2(0.0, -tall), p + along * 0.27 + Vector2(0.0, -tall - 0.4), p + Vector2(0.0, -tall)], win)
		else:
			_poly([p + Vector2(0.0, -h * 0.12), p + along * 0.42 + Vector2(0.0, -h * 0.12), p + along * 0.42 + Vector2(0.0, -h * 0.12 - 0.5), p + Vector2(0.0, -h * 0.12 - 0.5)], win)
	# The roof over the long side, overhanging, and the light caught along it.
	var e2 := eave + Vector2(side * 0.35, 0.22)
	var a2 := apex + Vector2(0.0, -0.12)
	_cut([a2, e2, e2 + back, a2 + back], INK, 0.05)
	var slope := e2 - a2
	var ns := clampi(int(depth / 0.8), 2, 4)
	for i in ns:
		var r0 := a2.lerp(a2 + back, (i + 0.3 + _rng.randf() * 0.4) / ns) + slope * 0.12
		_sliver(r0, r0 + slope * _rng.randf_range(0.3, 0.6), _rng.randf_range(0.1, 0.17))
	if o.get("chimney", false):
		var ch := a2 + back * 0.68 + slope * 0.22
		_cut(_box(ch.x - 0.24, ch.y - 0.95, ch.x + 0.24, ch.y + 0.3), INK, 0.02)
		_spot("smoke", ch + Vector2(0.0, -0.95))
	# The gable end, its eaves black and heavy.
	var x0 := base.x - hw
	var x1 := base.x + hw
	_poly(_rough([Vector2(x0, base.y), Vector2(x0, top), apex, Vector2(x1, top), Vector2(x1, base.y)], 0.03), ROAD, INK, 0.2)
	_line([Vector2(x0 - 0.34, top + 0.3), apex + Vector2(0.0, -0.1), Vector2(x1 + 0.34, top + 0.3)], INK, 0.38, "butt")
	# Its door and windows.
	var dw: float = o.get("door", 0.66)
	var dx := base.x + float(o.get("door_at", 0.0))
	if dw > 0.0:
		_poly(_arch(dx, base.y, dw, float(o.get("door_h", minf(h * 0.62, 1.45)))), INK)
	var wins: Array = o.get("wins", [-hw * 0.6, hw * 0.6] if w > 2.7 else [])
	for wx: float in wins:
		var cx := base.x + wx
		_cut(_box(cx - 0.22, top + h * 0.2, cx + 0.22, top + h * 0.2 + 0.52), INK, 0.02)
	if roof > 1.3:
		var g := apex + Vector2(0.0, roof * 0.6)
		_cut(_box(g.x - 0.16, g.y - 0.2, g.x + 0.16, g.y + 0.22), INK, 0.02)
	# Its foot in the ground.
	_brush(_rough([corner + back + Vector2(0.0, 0.08), corner + Vector2(0.0, 0.12), Vector2(base.x - side * (hw + 0.5), base.y + 0.12)], 0.02, 0.4, false), 0.3)


## Merlons along `y` from x0 to x1, `h` high, black.
func _merlons(x0: float, x1: float, y: float, h: float, w := 0.42) -> void:
	var x := x0
	while x < x1 - 0.1:
		_cut(_box(x, y - h, minf(x + w, x1), y + 0.06), INK, 0.02)
		x += w * 2.0


## A square tower in three-quarter view on `base`: its front lit and edged black,
## its side in shade running back toward `side`, and its head: "crenels", "roof"
## (a pyramid `cap` high) or "spire" (`cap` high, pinnacles at its corners).
func _tower3(base: Vector2, w: float, h: float, side: float, head := "crenels", cap := 0.0) -> void:
	var hw := w * 0.5
	var top := base.y - h
	var back := Vector2(side * w * 0.42, -w * 0.3)
	var corner := Vector2(base.x + side * hw, base.y)
	var x0 := base.x - hw
	var x1 := base.x + hw
	_cut([corner, corner + Vector2(0.0, -h), corner + Vector2(0.0, -h) + back, corner + back], INK, 0.03)
	_poly(_rough(_box(x0, top, x1, base.y), 0.03), ROAD, INK, 0.18)
	# Its slits and windows.
	var pair := w > 2.2
	for row: float in [0.3, 0.62]:
		if h * (1.0 - row) < 1.2:
			continue
		if pair:
			for s: float in [-0.25, 0.25]:
				_poly(_arch(base.x + s * w, top + h * row + 1.0, 0.38, 1.0), INK)
		else:
			_poly(_arch(base.x, top + h * row + 0.9, 0.32, 0.9), INK)
	match head:
		"crenels":
			_merlons(x0 - 0.1, x1 + 0.1, top, 0.55)
			var c2 := corner + Vector2(0.0, -h)
			for i in 2:
				var p := c2 + back * (0.3 + 0.45 * i)
				_cut([p, p + back * 0.22, p + back * 0.22 + Vector2(0.0, -0.55), p + Vector2(0.0, -0.55)], INK, 0.01)
		"roof", "spire":
			var tip := Vector2(base.x + back.x * 0.5, top - cap + back.y * 0.5)
			_cut([Vector2(x0 - 0.22, top + 0.12), tip, Vector2(x1 + 0.22, top + 0.12)], INK, 0.03)
			_cut([Vector2(corner.x + side * 0.22, top + 0.12), tip, corner + Vector2(0.0, -h) + back + Vector2(side * 0.1, 0.0)], INK, 0.03)
			_sliver(tip + (Vector2(x0, top) - tip) * 0.12, Vector2(x0 + w * 0.25, top - 0.1), 0.14)
			if head == "spire":
				for x: float in [x0, x1]:
					_poly([Vector2(x - 0.17, top + 0.1), Vector2(x, top - 1.0), Vector2(x + 0.17, top + 0.1)], INK)
				_line([tip, tip + Vector2(0.0, -0.7)], INK, 0.12)


## Where a flag stands on a _tower3(): its roof's tip, or the middle of its leads.
static func _tower_top(base: Vector2, w: float, h: float, side: float, cap := 0.0) -> Vector2:
	var back := Vector2(side * w * 0.42, -w * 0.3)
	return Vector2(base.x + back.x * 0.5, base.y - h - cap + back.y * 0.5)


## A stretch of town wall from `p` to `q` on the ground, `h` high: its face black,
## the walk along its top lit, merlons on its lip, a few stones caught in the light.
func _wall3(p: Vector2, q: Vector2, h: float) -> void:
	var up := Vector2(0.0, -h)
	var walk := Vector2(0.0, -0.5)
	_cut([p, q, q + up, p + up], INK, 0.04)
	_poly(_rough([p + up, q + up, q + up + walk, p + up + walk], 0.02), ROAD, INK, 0.14)
	var n := int(p.distance_to(q) / 0.8)
	for i in n:
		var a := p.lerp(q, (i + 0.15) / n) + up + walk
		var b := p.lerp(q, (i + 0.6) / n) + up + walk
		_cut([a + Vector2(0.0, 0.08), b + Vector2(0.0, 0.08), b + Vector2(0.0, -0.5), a + Vector2(0.0, -0.5)], INK, 0.01)
	for i in int(n * 0.6):
		var t := _rng.randf_range(0.1, 0.9)
		var at := p.lerp(q, t) + up * _rng.randf_range(0.25, 0.8)
		_sliver(at, at + (q - p).normalized() * _rng.randf_range(0.5, 1.1), 0.1)


## A market stall: its canopy pale and edged black, seen from above it, on black
## posts over its counter.
func _stall(base: Vector2, w := 2.2) -> void:
	var d := Vector2(0.8, -0.6)
	var hgt := 1.5
	var x0 := base.x - w * 0.5
	var x1 := base.x + w * 0.5
	for x: float in [x0 + 0.1, x1 - 0.1]:
		_line([Vector2(x, base.y) + d, Vector2(x, base.y - hgt) + d], INK, 0.13)
		_line([Vector2(x, base.y), Vector2(x, base.y - hgt)], INK, 0.18)
	_cut(_box(x0 + 0.1, base.y - 0.85, x1 - 0.1, base.y - 0.55), INK, 0.02)
	var t := base.y - hgt
	_poly(_rough([Vector2(x0 - 0.25, t), Vector2(x1 + 0.25, t), Vector2(x1 + 0.25, t) + d + Vector2(0.0, -0.35), Vector2(x0 - 0.25, t) + d + Vector2(0.0, -0.35)], 0.02), ROAD, INK, 0.2)
	_cut(_box(x0 - 0.25, t, x1 + 0.25, t + 0.32), INK, 0.02)


func _cypress(base: Vector2, h: float) -> void:
	var w := h * 0.17
	_cut([base + Vector2(-w * 0.7, 0.15), base + Vector2(-w, -h * 0.32), base + Vector2(-w * 0.75, -h * 0.68), base + Vector2(0.0, -h),
			base + Vector2(w * 0.7, -h * 0.7), base + Vector2(w, -h * 0.34), base + Vector2(w * 0.7, 0.15)], INK, 0.07)


func _bare_tree(base: Vector2, h: float) -> void:
	_cut([base + Vector2(-0.5, 0.15), base + Vector2(-0.22, -h * 0.42), base + Vector2(0.22, -h * 0.42), base + Vector2(0.5, 0.15)], INK, 0.04)
	_branch(base + Vector2(0.0, -h * 0.4), -PI * 0.5 - 0.45, h * 0.36, 0.42, 3)
	_branch(base + Vector2(0.0, -h * 0.4), -PI * 0.5 + 0.1, h * 0.4, 0.4, 3)
	_branch(base + Vector2(0.0, -h * 0.36), -PI * 0.5 + 0.7, h * 0.3, 0.32, 2)


## A branch from `from` at angle `a`, `l` long and `w` thick, forking `depth` times.
func _branch(from: Vector2, a: float, l: float, w: float, depth: int) -> void:
	var dir := Vector2(cos(a), sin(a))
	var to := from + dir * l
	var bend := dir.orthogonal() * _j(l * 0.12)
	_brush([from, from.lerp(to, 0.35) + bend, from.lerp(to, 0.7) + bend * 0.5, to], w, INK, true)
	if depth <= 0:
		return
	for k in (3 if depth > 1 else 2):
		var at := from.lerp(to, _rng.randf_range(0.55, 0.9))
		_branch(at, a + _rng.randf_range(-0.85, 0.85), l * _rng.randf_range(0.5, 0.7), w * 0.6, depth - 1)


func _stook(base: Vector2, h: float) -> void:
	var w := h * 0.62
	_cut([base + Vector2(-w, 0.12), base + Vector2(-w * 0.72, -h * 0.45), base + Vector2(-w * 0.2, -h * 0.95), base + Vector2(0.1, -h),
			base + Vector2(w * 0.4, -h * 0.72), base + Vector2(w * 0.85, -h * 0.28), base + Vector2(w, 0.12)], INK, 0.06)
	for i in 5:
		var x := lerpf(-w * 0.7, w * 0.05, i / 4.0)
		_sliver(base + Vector2(x * 0.3 - 0.1, -h * 0.82), base + Vector2(x, -0.25), _rng.randf_range(0.1, 0.16))


func _fence(path: Array) -> void:
	var pts := _smooth(path, 0.85, 0.04)
	for p: Vector2 in pts:
		_line([p + Vector2(0.0, 0.1), p + Vector2(0.0, -1.0)], INK, 0.2)
	for y: float in [-0.35, -0.78]:
		var rail: Array = []
		for p: Vector2 in pts:
			rail.append(p + Vector2(0.0, y))
		_line(rail, INK, 0.13)


# ---------------------------------------------------------------- the landmarks
## The Countryside: a farmstead, a bare tree over it, a stook and the fenced yard.
func _farmstead(b: Vector2) -> void:
	_bare_tree(b + Vector2(-5.8, -3.2), 6.4)
	_house3(b + Vector2(-0.4, -1.4), 3.8, 2.4, 2.0, 3.2, -1.0, {"chimney": true})
	_house3(b + Vector2(-4.6, 0.3), 3.0, 1.7, 1.4, 2.6, -1.0, {"door_at": 0.55, "wins": [-0.7]})
	_stook(b + Vector2(3.6, 0.2), 2.4)
	_fence([b + Vector2(-8.2, -2.8), b + Vector2(-8.6, -1.2), b + Vector2(-7.6, 0.2), b + Vector2(-5.6, 0.75), b + Vector2(-3.2, 0.85)])


## The Harbour: a village on the quay, its tower behind, its houses, the hall whose
## great doors are bitten, the stalls before them and a boat at the jetty.
func _harbour(b: Vector2) -> void:
	_tower3(b + Vector2(-3.4, -3.8), 1.8, 5.4, 1.0, "roof", 2.2)
	_house3(b + Vector2(-6.8, -1.8), 3.0, 2.0, 1.8, 3.0, -1.0, {"chimney": true})
	_house3(b + Vector2(-0.4, -3.6), 2.8, 2.0, 1.7, 2.6, 1.0)
	_house3(b + Vector2(-4.4, 0.5), 2.6, 1.8, 1.4, 2.2, -1.0, {"wins": [0.7]})
	_house3(b + Vector2(0.8, 0.0), 3.6, 2.6, 2.0, 3.0, 1.0, {"door": 1.5, "door_h": 2.0, "wins": []})
	_stall(b + Vector2(-8.0, 1.0))
	_stall(b + Vector2(-1.9, 1.4), 1.8)
	# The jetty out into the river and the boat at it.
	for i in 7:
		_line([b + Vector2(3.4 + i * 0.5, -0.1), b + Vector2(3.4 + i * 0.5, 0.7)], INK, 0.16)
	_line([b + Vector2(3.2, -0.1), b + Vector2(6.6, -0.1)], INK, 0.2)
	_spot("flag", _tower_top(b + Vector2(-3.4, -3.8), 1.8, 5.4, 1.0, 2.2))
	# The boat, printed apart in the game: it rocks at the jetty.
	var hull := b + Vector2(6.8, -0.7)
	var keep := _push("boat")
	_cut([hull + Vector2(-2.0, -1.0), hull + Vector2(-1.3, -0.5), hull + Vector2(1.2, -0.5), hull + Vector2(2.1, -1.1),
			hull + Vector2(1.5, 0.25), hull + Vector2(-1.4, 0.3)], INK, 0.03)
	_sliver(hull + Vector2(-1.2, -0.3), hull + Vector2(1.3, -0.32), 0.12)
	_line([hull + Vector2(0.0, -0.5), hull + Vector2(0.0, -4.6)], INK, 0.18)
	_poly(_rough([hull + Vector2(0.15, -4.4), hull + Vector2(1.7, -1.0), hull + Vector2(0.15, -0.95)], 0.03), ROAD, INK, 0.16)
	_poly([hull + Vector2(0.0, -4.6), hull + Vector2(-0.9, -4.35), hull + Vector2(0.0, -4.15)], INK)
	_pop(keep, "boat", "harbour", hull)


## The Plague Pits: the church with our cross bleeding on its front, its nave lit
## with tall black windows, the chapel house and annex, cypresses, graves.
func _church(b: Vector2) -> void:
	for t: Array in [[Vector2(-8.4, 0.4), 3.4], [Vector2(-7.4, -0.5), 5.2], [Vector2(-6.4, 0.2), 4.0], [Vector2(6.0, 0.3), 4.4], [Vector2(7.2, 0.7), 3.2]]:
		_cypress(b + (t[0] as Vector2), t[1])
	_house3(b, 4.4, 4.6, 3.0, 8.0, -1.0, {"lit": true, "arched": true, "door": 1.3, "door_h": 2.5, "wins": []})
	# The cross over the gable.
	var apex := b + Vector2(0.0, -7.6)
	_cut(_box(apex.x - 0.13, apex.y - 1.7, apex.x + 0.13, apex.y), INK, 0.01)
	_cut(_box(apex.x - 0.55, apex.y - 1.3, apex.x + 0.55, apex.y - 1.05), INK, 0.01)
	# Ours on its front, running.
	var c := b + Vector2(0.0, -4.6)
	_cut(_box(c.x - 0.18, c.y - 1.2, c.x + 0.18, c.y + 1.4), RED, 0.03)
	_cut(_box(c.x - 0.75, c.y - 0.6, c.x + 0.75, c.y - 0.3), RED, 0.03)
	for d: Array in [[Vector2(-0.6, -0.3), 0.5], [Vector2(-0.35, -0.3), 0.8], [Vector2(0.5, -0.3), 0.6], [Vector2(-0.08, 1.4), 0.6], [Vector2(0.1, 1.4), 0.35]]:
		var at := c + (d[0] as Vector2)
		_sliver(at + Vector2(0.0, -0.05), at + Vector2(_j(0.03), float(d[1])), 0.12, RED)
	# The annex east, dark, and the chapel house before the nave to the west.
	_house3(b + Vector2(3.8, 0.2), 2.2, 2.4, 1.1, 1.8, 1.0, {"door": 0.0, "wins": [0.0]})
	_house3(b + Vector2(-4.4, 0.9), 2.8, 2.0, 1.5, 2.4, -1.0)
	# Graves before it.
	for i in 6:
		var g := b + Vector2(2.6 + i * 0.95 + _j(0.15), 1.6 + (i % 2) * 0.5 + _j(0.15))
		if i % 2 == 0:
			_cut(_box(g.x - 0.08, g.y - 1.0, g.x + 0.08, g.y + 0.05), INK, 0.01)
			_cut(_box(g.x - 0.32, g.y - 0.75, g.x + 0.32, g.y - 0.6), INK, 0.01)
		else:
			_cut([Vector2(g.x - 0.32, g.y + 0.05), Vector2(g.x - 0.32, g.y - 0.5), Vector2(g.x, g.y - 0.78), Vector2(g.x + 0.32, g.y - 0.5), Vector2(g.x + 0.32, g.y + 0.05)], INK, 0.02)


## The Town: a walled city, the keep on its hill, roofs crowded behind the wall, a
## spire, and the gate in the wall (the door).
func _city(b: Vector2) -> void:
	# The keep: a black mass crenellated, its high tower lit.
	var k := b + Vector2(-1.2, -4.4)
	_cut(_box(k.x - 4.8, k.y - 5.4, k.x + 3.8, k.y + 0.6), INK, 0.05)
	_merlons(k.x - 4.8, k.x + 3.8, k.y - 5.4, 0.6)
	for i in 7:
		var at := k + Vector2(_rng.randf_range(-4.4, -0.6), _rng.randf_range(-4.8, -0.2))
		_sliver(at, at + Vector2(_rng.randf_range(0.6, 1.4), _j(0.08)), 0.12)
	_tower3(k + Vector2(1.0, -2.4), 3.2, 6.4, -1.0, "crenels")
	_tower3(b + Vector2(-8.6, -2.2), 1.6, 5.6, -1.0, "roof", 2.4)
	_tower3(b + Vector2(6.8, -2.8), 1.8, 7.8, -1.0, "spire", 6.0)
	_spot("flag", _tower_top(k + Vector2(1.0, -2.4), 3.2, 6.4, -1.0))
	_spot("flag", _tower_top(b + Vector2(6.8, -2.8), 1.8, 7.8, -1.0, 6.0) + Vector2(0.0, -0.7))
	# Roofs crowded behind the wall.
	_house3(b + Vector2(-1.8, -3.0), 2.8, 2.2, 1.8, 2.4, -1.0)
	_house3(b + Vector2(3.4, -2.6), 3.0, 2.4, 1.9, 3.0, 1.0, {"chimney": true})
	_house3(b + Vector2(-5.4, -1.6), 3.0, 2.0, 1.7, 2.6, -1.0, {"chimney": true})
	_house3(b + Vector2(0.8, -1.4), 2.8, 2.2, 1.7, 2.4, 1.0)
	_house3(b + Vector2(5.4, -0.9), 2.2, 2.0, 1.4, 2.0, 1.0)
	# The wall, curving round to its gate, and its towers.
	var l := b + Vector2(-10.8, -1.6)
	var p1 := b + Vector2(-5.8, -0.4)
	var gl := b + Vector2(-1.8, 0.1)
	var gr := b + Vector2(1.8, 0.1)
	var p2 := b + Vector2(6.0, -0.5)
	var r := b + Vector2(10.4, -1.9)
	for seg: Array in [[l, p1], [p1, gl], [gr, p2], [p2, r]]:
		_wall3(seg[0], seg[1], 3.0)
	_tower3(l, 2.0, 4.6, -1.0, "crenels")
	_tower3(p2, 1.5, 3.9, 1.0, "crenels")
	_tower3(r, 2.0, 4.8, 1.0, "crenels")
	# The gate: its tower lit, its arch black.
	_tower3(b + Vector2(0.0, 0.15), 3.6, 5.4, 1.0, "crenels")
	_poly(_rough(_arch(b.x, b.y + 0.15, 1.9, 2.9), 0.02), INK)
	_brush(_rough([l + Vector2(-1.4, 0.2), p1 + Vector2(0.0, 0.3), b + Vector2(0.0, 0.45), p2 + Vector2(0.0, 0.3), r + Vector2(1.4, 0.2)], 0.06, 0.5, false), 0.55)


## The Abbey: ruins, a tower broken off with a window open high in it, walls
## standing with their arches open, the stones about them.
func _ruins(b: Vector2) -> void:
	# The west wall, its face lit, an arch black in it.
	_cut([b + Vector2(-5.0, 0.15), b + Vector2(-5.0, -2.6), b + Vector2(-4.6, -3.1), b + Vector2(-4.1, -2.6), b + Vector2(-3.4, -3.7),
			b + Vector2(-2.7, -3.5), b + Vector2(-2.3, -2.3), b + Vector2(-1.5, -2.7), b + Vector2(-1.3, 0.15)], INK, 0.05)
	_poly(_rough([b + Vector2(-4.6, 0.0), b + Vector2(-4.6, -2.5), b + Vector2(-4.1, -2.2), b + Vector2(-3.4, -3.2), b + Vector2(-2.9, -3.0), b + Vector2(-2.7, 0.0)], 0.04), ROAD, INK, 0.14)
	_poly(_arch(b.x - 3.65, b.y, 0.9, 1.8), INK)
	# The tower, broken off, its west face lit, the window open high in it.
	_cut([b + Vector2(-1.0, 0.15), b + Vector2(-1.0, -6.3), b + Vector2(-0.6, -6.7), b + Vector2(-0.2, -6.2), b + Vector2(0.3, -6.9),
			b + Vector2(0.8, -6.4), b + Vector2(1.3, -6.8), b + Vector2(1.4, -3.4), b + Vector2(1.6, 0.15)], INK, 0.05)
	_poly(_rough([b + Vector2(-1.0, 0.0), b + Vector2(-1.0, -6.0), b + Vector2(-0.6, -6.3), b + Vector2(-0.35, 0.0)], 0.03), ROAD, INK, 0.12)
	_poly(_arch(b.x + 0.45, b.y - 4.2, 0.7, 1.4), PAPER)
	_poly(_arch(b.x + 0.45, b.y, 0.8, 1.7), PAPER)
	for i in 4:
		var at := b + Vector2(_rng.randf_range(0.0, 1.0), _rng.randf_range(-3.0, -1.8))
		_sliver(at, at + Vector2(_rng.randf_range(0.3, 0.6), _j(0.05)), 0.1)
	# The east arcade, broken.
	_cut([b + Vector2(2.0, 0.15), b + Vector2(2.0, -3.3), b + Vector2(2.6, -3.9), b + Vector2(3.3, -3.2), b + Vector2(3.7, -3.5),
			b + Vector2(4.3, -2.3), b + Vector2(4.9, -1.7), b + Vector2(5.1, 0.15)], INK, 0.05)
	_poly(_arch(b.x + 3.2, b.y, 1.0, 2.2), PAPER)
	# Stubs and stones.
	_cut([b + Vector2(-6.4, 0.2), b + Vector2(-6.3, -0.9), b + Vector2(-5.8, -1.2), b + Vector2(-5.5, 0.2)], INK, 0.03)
	_cut([b + Vector2(5.6, 0.3), b + Vector2(5.7, -1.0), b + Vector2(6.3, -0.7), b + Vector2(6.5, 0.3)], INK, 0.03)
	for i in 11:
		_blob(b + Vector2(_rng.randf_range(-5.6, 6.0), _rng.randf_range(0.3, 1.2)), _rng.randf_range(0.18, 0.42))


## The Nest: a bank with the burrow's black mouth in it, its lip cut in paper,
## grass along its top, roots over the mouth and the bones thrown out.
func _burrow(b: Vector2) -> void:
	var bank: Array = []
	for i in 21:
		var t := float(i) / 20.0
		bank.append(Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 + _j(0.12)))
	_poly(bank, INK)
	for i in 9:
		var t := _rng.randf_range(0.08, 0.92)
		var at := Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 + 0.1)
		for k in 3:
			_sliver(at + Vector2(k * 0.15, 0.0), at + Vector2(k * 0.15 + _j(0.3), -_rng.randf_range(0.5, 0.9)), 0.13, INK)
	for i in 6:
		var t := _rng.randf_range(0.1, 0.9)
		var at := Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 * _rng.randf_range(0.4, 0.85))
		_sliver(at, at + Vector2(_rng.randf_range(0.6, 1.4), _j(0.1)), 0.12)
	# The mouth: its lip in paper, the black in it deeper.
	var lip: Array = []
	var hole: Array = []
	for i in 17:
		var a := PI + PI * i / 16.0
		lip.append(Vector2(b.x + cos(a) * 1.7, b.y + 0.05 + sin(a) * 1.6))
		hole.append(Vector2(b.x + cos(a) * 1.3, b.y + 0.05 + sin(a) * 1.25))
	_cut(lip, PAPER, 0.06)
	_cut(hole, INK, 0.05)
	for i in 4:
		var x := b.x + _rng.randf_range(-1.0, 1.0)
		_sliver(Vector2(x, b.y - 1.5), Vector2(x + _j(0.3), b.y - 0.7), 0.1)
	# Bones in the spoil before it.
	for i in 3:
		var c := b + Vector2(_rng.randf_range(-2.4, 2.4), _rng.randf_range(0.6, 1.3))
		var a := _rng.randf_range(-0.5, 0.5)
		var half := Vector2(cos(a), sin(a)) * 0.4
		_line([c - half, c + half], INK, 0.16)
		for end: Vector2 in [c - half, c + half]:
			_blob(end, 0.14)


## The Starstone: our red stone standing in a ring of black stones, one fallen.
func _ring(b: Vector2) -> void:
	var c := b + Vector2(0.0, -1.2)
	var stones: Array = []
	for i in 7:
		var a := PI * 0.5 + TAU * i / 7.0 + 0.2
		stones.append(c + Vector2(cos(a) * 4.4, sin(a) * 1.7))
	stones.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.y < q.y)
	var red_done := false
	for i in stones.size():
		var s: Vector2 = stones[i]
		if not red_done and s.y > c.y:
			_red_stone(c)
			red_done = true
		if i == stones.size() - 1:
			# The fallen one, lying in front, its top caught in the light.
			_cut([s + Vector2(-1.1, 0.15), s + Vector2(-1.0, -0.45), s + Vector2(0.95, -0.55), s + Vector2(1.1, 0.15)], INK, 0.03)
			_sliver(s + Vector2(-0.8, -0.32), s + Vector2(0.8, -0.42), 0.14)
			continue
		var h := _rng.randf_range(1.7, 2.4)
		var lean := _j(0.2)
		_cut([s + Vector2(-0.45, 0.1), s + Vector2(-0.42 + lean, -h * 0.82), s + Vector2(-0.1 + lean, -h), s + Vector2(0.4 + lean, -h * 0.8), s + Vector2(0.45, 0.1)], INK, 0.04)
		_sliver(s + Vector2(-0.25 + lean, -h * 0.85), s + Vector2(-0.3, -0.15), 0.12)
		_brush([s + Vector2(-0.7, 0.15), s + Vector2(0.0, 0.2), s + Vector2(0.8, 0.15)], 0.22)
	if not red_done:
		_red_stone(c)


## The First Night's tree: a small dead tree bent over the road out of the Town,
## its great bough reaching east with an empty rope hung from it, crows on its
## crown; the window's light (north-west) cut down its west side and along the
## bough's top.
func _night_tree(b: Vector2) -> void:
	_brush(_rough([b + Vector2(-2.2, 0.2), b + Vector2(-0.4, 0.35), b + Vector2(1.6, 0.2)], 0.05, 0.4, false), 0.32)
	# The trunk: wide at the roots, bending west then back, split at the crown.
	var trunk := [b + Vector2(-0.75, 0.2), b + Vector2(-0.95, 0.35), b + Vector2(-0.42, -0.4), b + Vector2(-0.52, -1.6), b + Vector2(-0.72, -2.6),
			b + Vector2(-0.55, -3.5), b + Vector2(-0.18, -3.7), b + Vector2(-0.12, -2.7), b + Vector2(0.12, -1.7), b + Vector2(0.3, -0.5),
			b + Vector2(0.9, 0.3), b + Vector2(0.2, 0.15)]
	_cut(trunk, INK, 0.04)
	# The boughs: the great one east, three thin ones up and west, twigs off them.
	var crown := b + Vector2(-0.4, -3.4)
	var great := [b + Vector2(-0.1, -2.6), b + Vector2(0.9, -2.95), b + Vector2(1.9, -3.0), b + Vector2(2.7, -3.25), b + Vector2(3.1, -3.55)]
	_brush(great, 0.34, INK)
	for bough: Array in [[crown, crown + Vector2(-0.6, -1.3), crown + Vector2(-0.4, -2.1)], [crown, crown + Vector2(-1.3, -0.6), crown + Vector2(-2.3, -1.2)],
			[crown + Vector2(0.1, 0.0), crown + Vector2(0.5, -1.0), crown + Vector2(1.2, -1.5)]]:
		_brush(bough, 0.22, INK)
		var tip: Vector2 = bough[2]
		var mid: Vector2 = bough[1]
		for k in 2:
			var from := mid.lerp(tip, 0.35 + 0.4 * k)
			_sliver(from, from + Vector2(_j(0.6), -_rng.randf_range(0.5, 0.9)), 0.1, INK)
	for k in 3:
		var from: Vector2 = (great[1] as Vector2).lerp(great[4], 0.2 + 0.3 * k)
		_sliver(from, from + Vector2(_rng.randf_range(0.1, 0.5), -_rng.randf_range(0.5, 0.8)), 0.09, INK)
	# The rope from the bough's end, its loop empty.
	var hang := (great[3] as Vector2) + Vector2(0.05, 0.08)
	_line([hang, hang + Vector2(0.06, 0.8), hang + Vector2(0.02, 1.3)], INK, 0.09)
	var loop: Array = []
	for i in 9:
		var a := TAU * i / 8.0
		loop.append(hang + Vector2(0.02, 1.62) + Vector2(cos(a) * 0.24, sin(a) * 0.32))
	_line(loop, INK, 0.08)
	# Three crows on the crown and the bough.
	for at: Vector2 in [crown + Vector2(-0.45, -2.15), crown + Vector2(-2.25, -1.25), (great[2] as Vector2) + Vector2(0.0, -0.15)]:
		_blob(at + Vector2(0.0, -0.18), 0.24)
		_poly([at + Vector2(0.18, -0.3), at + Vector2(0.5, -0.24), at + Vector2(0.2, -0.16)], INK)
		_sliver(at + Vector2(-0.12, -0.12), at + Vector2(-0.48, 0.12), 0.16, INK)
	# The light: down the trunk's west side, and along the top of the great bough.
	_sliver(b + Vector2(-0.6, -3.2), b + Vector2(-0.55, -1.0), 0.13)
	_sliver(b + Vector2(-0.45, -1.4), b + Vector2(-0.6, 0.0), 0.1)
	_sliver((great[0] as Vector2) + Vector2(0.3, -0.12), (great[3] as Vector2) + Vector2(-0.2, -0.12), 0.08)
	# Grass at its foot.
	for x: float in [-1.6, 1.2]:
		_tuft(b + Vector2(x, 0.25))


## The red stone standing on `c`, its shape in metres a quarter larger than drawn.
func _red_stone(c: Vector2) -> void:
	_brush(_rough([c + Vector2(-1.6, 0.25) * 1.25, c + Vector2(1.7, 0.25) * 1.25], 0.05, 0.4, false), 0.4)
	_poly(_rough([c + Vector2(-1.05, 0.2) * 1.25, c + Vector2(-1.2, -0.9) * 1.25, c + Vector2(-0.65, -2.3) * 1.25, c + Vector2(0.05, -2.8) * 1.25, c + Vector2(0.8, -2.1) * 1.25,
			c + Vector2(1.15, -0.7) * 1.25, c + Vector2(1.0, 0.2) * 1.25], 0.03), RED, INK, 0.24)
	# Its shade east, black, and the light cut down its west edge.
	_cut([c + Vector2(0.15, -2.6) * 1.25, c + Vector2(0.8, -2.1) * 1.25, c + Vector2(1.15, -0.7) * 1.25, c + Vector2(1.0, 0.2) * 1.25, c + Vector2(0.35, 0.2) * 1.25, c + Vector2(0.5, -1.2) * 1.25], INK, 0.03)
	_sliver(c + Vector2(-0.6, -2.1) * 1.25, c + Vector2(-0.95, -0.4) * 1.25, 0.14)
	_sliver(c + Vector2(-0.2, -2.4) * 1.25, c + Vector2(-0.35, -1.5) * 1.25, 0.08)


# ---------------------------------------------------------------- the waste
## Burns bitten into the paper's torn edges, a pair more with each Area laid waste:
## [x, -1 the head or 1 the foot, how deep].
const BURNS := [[-14.0, -1.0, 2.6], [34.0, 1.0, 2.9], [-45.0, -1.0, 2.2], [6.0, 1.0, 2.1], [24.0, -1.0, 2.0],
		[-32.0, 1.0, 2.8], [12.0, -1.0, 1.7], [44.0, 1.0, 3.4], [-50.0, 1.0, 3.2]]


## The scroll worn by what the rats have done, on its own dice: burns bitten into its
## edges, more with each Area laid waste; from two, ink spilt under the inkwell;
## from three, a cup's ring.
func _wear() -> void:
	var n := _burnt().size()
	if n == 0:
		return
	var st := _rng.state
	_rng.seed = 4242
	for k in (BURNS.size() if n >= 4 else n * 2):
		var b: Array = BURNS[k]
		_burn_hole(float(b[0]), float(b[1]), float(b[2]))
	if n >= 2:
		_spill(Vector2(26.0, -24.4))
	if n >= 3:
		_ring_stain(Vector2(-35.5, 13.5), 2.0)
	_rng.state = st


## A burn bitten into the paper from its torn edge at `x` (`edge` -1 its head, 1 its
## foot), `r` deep: black, its rim ragged, a few curls of paper caught at its lip, the
## scorch round it hatched in short strokes.
func _burn_hole(x: float, edge: float, r: float) -> void:
	var y := Land.PAPER.position.y if edge < 0.0 else Land.PAPER.end.y
	var c := Vector2(x, y - edge * 0.2)
	var pts: Array = []
	for i in 17:
		var a := PI * i / 16.0
		var rr := r * _rng.randf_range(0.72, 1.08)
		pts.append(c + Vector2(cos(a) * rr * 1.3, -edge * sin(a) * rr))
	_poly(_rough(pts, 0.12, 0.3, false), INK)
	for i in 24:
		var a := PI * _rng.randf_range(0.04, 0.96)
		var out := Vector2(cos(a) * 1.3, -edge * sin(a)).normalized()
		var at := c + Vector2(cos(a) * r * 1.3, -edge * sin(a) * r) * _rng.randf_range(0.95, 1.2)
		_sliver(at, at + out.rotated(_j(0.5)) * _rng.randf_range(0.3, 0.95), _rng.randf_range(0.1, 0.16), INK)
	for i in 3:
		var a := PI * _rng.randf_range(0.2, 0.8)
		var at := c + Vector2(cos(a) * r * 1.3, -edge * sin(a) * r) * 0.8
		_sliver(at, at + Vector2(-sin(a), -edge * cos(a)) * _rng.randf_range(0.4, 0.7), 0.09)


## Ink spilt from the inkwell over the scroll's head: a black pool, the runs it
## came down by, its splashes, the wet light cut along it.
func _spill(c: Vector2) -> void:
	var pts: Array = []
	for i in 14:
		var a := TAU * i / 14.0
		pts.append(c + Vector2(cos(a) * 2.2, sin(a) * 1.4) * _rng.randf_range(0.7, 1.12))
	_poly(_rough(pts, 0.06, 0.3), INK)
	for i in 3:
		var at := c + Vector2(_rng.randf_range(-1.3, 1.3), -0.6)
		_brush([at, at + Vector2(_j(0.3), -_rng.randf_range(1.4, 2.6))], _rng.randf_range(0.35, 0.6), INK, true)
	for i in 9:
		var a := _rng.randf_range(0.0, TAU)
		var d := _rng.randf_range(2.6, 4.0)
		_blob(c + Vector2(cos(a), sin(a)) * d, _rng.randf_range(0.08, 0.22))
	_sliver(c + Vector2(-1.4, -0.4), c + Vector2(0.6, -0.85), 0.16)


## A cup's ring, set down wet: a broken black ring, half another inside it.
func _ring_stain(c: Vector2, r: float) -> void:
	var start := _rng.randf_range(0.0, TAU)
	for arc: Vector2 in [Vector2(0.0, 2.3), Vector2(2.6, 4.1), Vector2(4.4, 5.95)]:
		var path: Array = []
		for i in 12:
			var a := start + lerpf(arc.x, arc.y, i / 11.0)
			path.append(c + Vector2(cos(a), sin(a)) * r * _rng.randf_range(0.98, 1.02))
		_brush(path, 0.2, INK)
	var inner: Array = []
	for i in 10:
		var a := start + 3.4 + 2.4 * i / 9.0
		inner.append(c + Vector2(cos(a), sin(a)) * r * 0.86)
	_brush(inner, 0.12, INK)


## The ground about the ravaged landmark of `id` burnt, on its own dice: rubble
## strewn along the foot of its rise, the scorch hatched round it in short strokes,
## in families, thinning outward, heaps of ash; none on a road or the river.
func _scorch(id: String) -> void:
	var st := _rng.state
	_rng.seed = 900 + absi(id.hash()) % 9000
	var both := _apart and id in ravaging
	var keep := _push(id + "@waste") if both else []
	var f := Land.foot(id)
	var b := Land.base(id)
	var half := f.size.x * 0.5
	for i in 18:
		var t := _rng.randf()
		var at := b + Vector2(lerpf(-half - 1.2, half + 1.2, t), 0.9 + sin(t * PI) * 0.5 + _rng.randf_range(-0.2, 0.7))
		if absf(at.x - b.x) < 1.6 or _near_way(at, 1.3):
			continue
		var r := _rng.randf_range(0.2, 0.48)
		_blob(at, r)
		if _rng.randf() < 0.6:
			_sliver(at + Vector2(-r * 0.7, -r * 0.3), at + Vector2(r * 0.5, -r * 0.7), r * 0.3)
	var area := Rect2(f.position.x - 3.5, b.y - 0.6, f.size.x + 7.0, 6.6)
	for i in 240:
		var at := Vector2(_rng.randf_range(area.position.x, area.end.x), _rng.randf_range(area.position.y, area.end.y))
		var d := absf(at.x - b.x) / (area.size.x * 0.5) * 0.75 + (at.y - area.position.y) / area.size.y * 0.55
		if _rng.randf() < d or _near_way(at, 1.45):
			continue
		var family := 0.62 if int(floor(at.x / 2.6) + floor(at.y / 2.2)) % 2 == 0 else 0.28
		var a := -family + _j(0.1)
		_sliver(at, at + Vector2(cos(a), sin(a)) * _rng.randf_range(0.35, 1.0) * (1.0 - d * 0.5), _rng.randf_range(0.1, 0.16), INK)
	for i in 5:
		var at := b + Vector2(_rng.randf_range(-1.0, 1.0) * (half + 2.5), _rng.randf_range(1.4, 3.8))
		if _near_way(at, 1.7):
			continue
		var r := _rng.randf_range(0.3, 0.55)
		_blob(at, r)
		_sliver(at + Vector2(-r * 0.7, -r * 0.3), at + Vector2(r * 0.6, -r * 0.55), 0.1)
	_gather(keep, id + "@waste")
	_rng.state = st


## Whether `at` lies within `d` of a road's middle, or within a metre more of the river's.
static func _near_way(at: Vector2, d: float) -> bool:
	for r: Array in Land.ROADS:
		for k in r.size() - 1:
			if at.distance_to(Geometry2D.get_closest_point_to_segment(at, r[k], r[k + 1])) < d:
				return true
	for k in Land.RIVER.size() - 1:
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, Land.RIVER[k], Land.RIVER[k + 1])) < d + 1.0:
			return true
	return false


## Woods burnt, where _pines() stood (from the same dice, so they stand where the
## firs stood): bare dead trees, snags and stumps, in a thinner, broken black band.
func _dead_wood(c: Vector2, n: int, spread: float) -> void:
	var trees: Array = []
	for k in n:
		trees.append(Vector2(c.x + _rng.randf_range(-spread, spread), c.y + _rng.randf_range(-spread * 0.3, spread * 0.3)))
	trees.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for t: Vector2 in trees:
		var mid := 1.0 - absf(t.x - c.x) / (spread + 0.01)
		var h := _rng.randf_range(2.8, 3.6) + 2.0 * mid
		var pick := _rng.randf()
		if pick < 0.55 or mid > 0.6:
			_bare_tree(t, h * 0.92)
		elif pick < 0.82:
			_snag(t, h * 0.75)
		else:
			_stump(t, _rng.randf_range(0.5, 0.7))
	var foot := c.y + spread * 0.3
	var top: Array = []
	var bottom: Array = []
	var x0 := c.x - spread - 1.0
	var x1 := c.x + spread + 1.0
	var x := x0
	while x <= x1:
		var thick := sin((x - x0) / (x1 - x0) * PI)
		top.append(Vector2(x, foot - 0.15 * thick + _j(0.1)))
		bottom.append(Vector2(x + _j(0.15), foot + thick * _rng.randf_range(0.12, 0.5)))
		x += 0.45
	bottom.reverse()
	_poly(top + bottom, INK)


## A tree burnt to a snag: a black trunk leaning a little, tapering to a broken point,
## its limbs burnt to stubs pointing up.
func _snag(base: Vector2, h: float) -> void:
	var tip := base + Vector2(_j(0.3) * h * 0.3, -h)
	_brush([base + Vector2(0.0, 0.15), base.lerp(tip, 0.5) + Vector2(_j(0.08), 0.0), tip], h * 0.09 + 0.2, INK, true)
	for i in _rng.randi_range(3, 5):
		var f := _rng.randf_range(0.25, 0.8)
		var at := base.lerp(tip, f)
		var s := 1.0 if i % 2 == 0 else -1.0
		var l := h * _rng.randf_range(0.12, 0.22) * (1.0 - f * 0.5)
		_brush([at, at + Vector2(s * l * 0.8, -l * 0.7)], 0.16, INK, true)
	_blob(base + Vector2(0.0, 0.12), 0.3)


## A stump, `w` across: black, its cut face lit.
func _stump(base: Vector2, w: float) -> void:
	var h := w * _rng.randf_range(0.7, 1.1)
	_cut([base + Vector2(-w * 0.62, 0.12), base + Vector2(-w * 0.45, -h), base + Vector2(w * 0.45, -h + _j(0.1)), base + Vector2(w * 0.62, 0.12)], INK, 0.03)
	_poly(_oval(base + Vector2(0.0, -h), w * 0.4, w * 0.15, 10), ROAD, INK, 0.08)


## Ploughland laid waste, where _field() lay: its edges broken, the ground split
## across in long forked cracks, its furrows burnt to a few black stubs, a dead
## sapling or two, a stump, a lump of ash.
func _waste_field(c: Vector2, size: Vector2, lean: float) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var skew := lean * size.y
	var bl := c + Vector2(-hx + skew * 0.5, -hy)
	var br := c + Vector2(hx + skew * 0.5, -hy)
	var fl := c + Vector2(-hx - skew * 0.5, hy)
	var fr := c + Vector2(hx - skew * 0.5, hy)
	var split := 0.46 + _j(0.06)
	var mb := bl.lerp(br, split)
	var mf := fl.lerp(fr, split + 0.06)
	for edge: Array in [[bl, br], [br, fr], [fr, fl], [fl, bl], [mb, mf]]:
		var a: Vector2 = edge[0]
		var b: Vector2 = edge[1]
		var t := _rng.randf_range(0.0, 0.15)
		while t < 1.0:
			var t1 := minf(1.0, t + _rng.randf_range(0.12, 0.4))
			_brush([a.lerp(b, t) + Vector2(0.0, _j(0.06)), a.lerp(b, t1) + Vector2(0.0, _j(0.06))], 0.15, INK)
			t = t1 + _rng.randf_range(0.06, 0.2)
	for i in int(size.x * size.y / 6.0) + 3:
		var u := _rng.randf_range(0.1, 0.9)
		var at := bl.lerp(br, u).lerp(fl.lerp(fr, u), _rng.randf_range(0.15, 0.85))
		_crack(at, _rng.randf_range(2.0, 3.8), _rng.randf_range(-0.35, 0.35) + (PI if _rng.randf() < 0.5 else 0.0))
	var rows := int(size.x / 1.6)
	for i in rows:
		var u := (i + 0.5) / rows
		var at := bl.lerp(br, u).lerp(fl.lerp(fr, u), _rng.randf_range(0.2, 0.8))
		_sliver(at, at + Vector2(-0.84, 0.55) * _rng.randf_range(0.4, 0.9), _rng.randf_range(0.16, 0.24), INK)
	for i in _rng.randi_range(1, 2):
		var u := _rng.randf_range(0.15, 0.85)
		_bare_tree(bl.lerp(br, u).lerp(fl.lerp(fr, u), _rng.randf_range(0.3, 0.9)), _rng.randf_range(1.3, 2.0))
	var u2 := _rng.randf_range(0.15, 0.85)
	_stump(bl.lerp(br, u2).lerp(fl.lerp(fr, u2), _rng.randf_range(0.3, 0.9)), _rng.randf_range(0.4, 0.55))
	var u3 := _rng.randf_range(0.15, 0.85)
	_rubble(bl.lerp(br, u3).lerp(fl.lerp(fr, u3), _rng.randf_range(0.4, 0.9)), 0.5, 3)


## A crack in burnt ground from `at`: a jagged black rent `l` long heading `a`, a fork
## or two off it.
func _crack(at: Vector2, l: float, a: float) -> void:
	var path: Array = [at]
	var p := at
	for i in 5:
		var d := a + (0.55 if i % 2 == 0 else -0.55) + _j(0.25)
		p += Vector2(cos(d), sin(d) * 0.6) * l * 0.2 * _rng.randf_range(0.6, 1.4)
		path.append(p)
	_brush(path, 0.24, INK)
	for i in _rng.randi_range(1, 2):
		var from: Vector2 = path[_rng.randi_range(1, 3)]
		var d := a + (0.8 if _rng.randf() < 0.5 else -0.8) + _j(0.3)
		var d2 := d + _j(0.4)
		_brush([from, from + Vector2(cos(d), sin(d) * 0.6) * l * 0.25, from + Vector2(cos(d2), sin(d2) * 0.6) * l * 0.45], 0.13, INK)


## A tuft burnt: black stubs in a lump of ash.
func _stubble(c: Vector2) -> void:
	_blob(c + Vector2(0.0, 0.08), 0.3)
	for k in 3:
		var x := (k - 1) * 0.22 + _j(0.05)
		_sliver(c + Vector2(x, 0.05), c + Vector2(x + _j(0.18), -_rng.randf_range(0.3, 0.55)), 0.15, INK)


# ---------------------------------------------------------------- ruins
## The line a wall broke along, from `a` to `b`, down to `bite` below it: it wanders
## a little and falls away to one end, and now and then a chunk is gone from it.
## Points about `step` apart, never evenly.
func _broken(a: Vector2, b: Vector2, bite: float, step := 0.4) -> Array:
	var out: Array = [a]
	var l := maxf(a.distance_to(b), 0.01)
	var tilt := _j(bite * 0.5)
	var deep := _rng.randf_range(0.05, 0.35) * bite
	var t := 0.0
	while true:
		t += step * _rng.randf_range(0.6, 1.7) / l
		if t >= 1.0:
			break
		if _rng.randf() < 0.28:
			deep = _rng.randf_range(0.55, 1.0) * bite
		else:
			deep = clampf(deep * 0.4 + _rng.randf_range(0.0, 0.35) * bite, 0.0, bite * 0.6)
		out.append(a.lerp(b, t) + Vector2(_j(step * 0.2), deep + tilt * t))
	out.append(b)
	return out


## Rubble heaped along `c`, `half` either side: a low black mound, lumps of ink on it
## with the light on their tops, and a squared block or two.
func _rubble(c: Vector2, half: float, n := 5) -> void:
	var mound: Array = []
	for i in 9:
		var t := i / 8.0
		mound.append(c + Vector2(lerpf(-half - 0.3, half + 0.3, t), 0.28 - sin(t * PI) * _rng.randf_range(0.3, 0.55) * minf(1.0, half * 0.8)))
	_poly(mound, INK)
	for i in n:
		var at := c + Vector2(_rng.randf_range(-half, half), _rng.randf_range(-0.2, 0.25))
		var r := _rng.randf_range(0.18, 0.46)
		_blob(at, r)
		if _rng.randf() < 0.5:
			_sliver(at + Vector2(-r * 0.75, -r * 0.35), at + Vector2(r * 0.55, -r * 0.75), r * 0.32)
	for i in maxi(1, int(n / 3.0)):
		var at := c + Vector2(_rng.randf_range(-half, half), _rng.randf_range(-0.15, 0.2))
		var a := _rng.randf_range(-0.7, 0.7)
		var u := Vector2(cos(a), sin(a)) * _rng.randf_range(0.3, 0.55)
		var v := Vector2(sin(a), -cos(a)) * 0.34
		_cut([at - u, at + u, at + u + v, at - u + v], INK, 0.02)
		_sliver(at - u * 0.8 + v * 0.8, at + u * 0.7 + v * 0.85, 0.09)


## A house burnt out, where _house3() stood (the same `base`, `w`, `h`, `roof`, `depth`
## and `side`): its gable end broken away above the eaves but for `keep` of one slope,
## charred black, the sky through its door and windows, the light on its broken
## edge; or, `lit` (the one with the door that is bitten), still pale and edged black,
## black soot licking up the wall from its door and windows. Its long side a black
## stump with charred rafters standing out of it; the roof gone. `o` as _house3()
## (door, door_h, door_at, wins), and lit, keep (0..1), high (the slope left: -1 west,
## 1 east), bite (how deep the break), no_side (its long side drawn by the caller),
## chimney (its stack left standing, smoking).
func _shell3(base: Vector2, w: float, h: float, roof: float, depth: float, side: float, o := {}) -> void:
	var hw := w * 0.5
	var top := base.y - h
	var back := Vector2(side * depth * 0.6, -depth * 0.42)
	var corner := Vector2(base.x + side * hw, base.y)
	var x0 := base.x - hw
	var x1 := base.x + hw
	if not o.get("no_side", false):
		var lo := h * _rng.randf_range(0.45, 0.72)
		var a := corner + Vector2(0.0, -lo)
		var z := corner + back + Vector2(0.0, -lo * _rng.randf_range(0.4, 0.8))
		_cut([corner] + _broken(a, z, 0.55, 0.35) + [corner + back], INK, 0.03)
		if h >= 2.0:
			_rafters(a, z, minf(h, 2.6) * 0.85, 4 if depth > 2.6 else 3, -side * 0.3)
		else:
			for i in 2:
				var at := a.lerp(z, _rng.randf_range(0.2, 0.85))
				_brush([at + Vector2(0.0, 0.2), at + Vector2(side * _rng.randf_range(0.25, 0.6), -_rng.randf_range(0.8, 1.5))], 0.2, INK, true)
	if o.get("chimney", false):
		var ch := Vector2(base.x + side * hw * 0.2, base.y) + back * 0.62
		var tip := ch.y - h - roof * 0.75
		_cut(_box(ch.x - 0.26, tip, ch.x + 0.26, ch.y - h * 0.4), INK, 0.03)
		_sliver(Vector2(ch.x - 0.12, tip + 0.3), Vector2(ch.x - 0.12, tip + 1.3), 0.1)
		_spot("smoke", Vector2(ch.x, tip))
	# The gable end, broken off above its eaves but for one slope.
	var keep: float = o.get("keep", 0.5)
	var high: float = o.get("high", -side)
	var bite: float = o.get("bite", 0.55)
	var apex := Vector2(base.x, top - roof)
	var low_y := top + _rng.randf_range(0.25, 0.7)
	var face: Array
	var hi: Vector2
	if high < 0.0:
		hi = Vector2(x0, top).lerp(apex, keep)
		face = [Vector2(x0, base.y), Vector2(x0, top), hi] + _broken(hi, Vector2(x1, low_y), bite, 0.38).slice(1) + [Vector2(x1, base.y)]
	else:
		hi = Vector2(x1, top).lerp(apex, keep)
		face = [Vector2(x0, base.y), Vector2(x0, low_y)] + _broken(Vector2(x0, low_y), hi, bite, 0.38).slice(1) + [Vector2(x1, top), Vector2(x1, base.y)]
	var lit: bool = o.get("lit", false)
	var hole := INK if lit else PAPER
	if lit:
		_poly(_rough(face, 0.03), ROAD, INK, 0.2)
		# Its broken top charred, the black run down from it in streaks.
		var burnt_top: Array = face.slice(2, face.size() - 1) if high < 0.0 else face.slice(1, face.size() - 2)
		var under: Array = []
		for i in range(burnt_top.size() - 1, -1, -1):
			under.append((burnt_top[i] as Vector2) + Vector2(0.0, _rng.randf_range(0.14, 0.46)))
		_cut(burnt_top + under, INK, 0.03)
		for i in 3:
			var at: Vector2 = burnt_top[_rng.randi_range(0, burnt_top.size() - 1)]
			_sliver(at + Vector2(0.0, 0.2), at + Vector2(_j(0.12), _rng.randf_range(0.5, 1.2)), 0.16, INK)
	else:
		_cut(face, INK, 0.03)
		# The light on its broken edge and on a few stones of its face.
		var edge: Array = face.slice(2, face.size() - 1)
		for i in range(0, edge.size() - 1, 2):
			var p: Vector2 = edge[i]
			var q: Vector2 = edge[i + 1]
			if p.distance_to(q) > 0.3:
				_sliver(p + Vector2(0.0, 0.16), q + Vector2(0.0, 0.18), 0.11)
		for i in 2:
			var at := Vector2(_rng.randf_range(x0 + 0.3, x1 - 0.6), _rng.randf_range(low_y + 0.4, base.y - 0.5))
			_sliver(at, at + Vector2(_rng.randf_range(0.4, 0.8), _j(0.05)), 0.09)
	var eave := Vector2(x0, top) if high < 0.0 else Vector2(x1, top)
	_line([eave + Vector2(-0.34 if high < 0.0 else 0.34, 0.3), eave.lerp(hi, 0.92) + Vector2(0.0, -0.1)], INK, 0.38, "butt")
	# Its door and windows (black on the pale wall, the sky through the charred one),
	# and the soot licked up the pale wall from each.
	var openings: Array = []
	var dw: float = o.get("door", 0.66)
	var dx := base.x + float(o.get("door_at", 0.0))
	if dw > 0.0:
		var dh := float(o.get("door_h", minf(h * 0.62, 1.45)))
		_poly(_rough(_arch(dx, base.y, dw, dh), 0.02), hole)
		openings.append([Vector2(dx, base.y - dh + 0.1), dw])
	var wins: Array = o.get("wins", [-hw * 0.6, hw * 0.6] if w > 2.7 else [])
	for wx: float in wins:
		var cx := base.x + wx
		_cut(_box(cx - 0.22, top + h * 0.2, cx + 0.22, top + h * 0.2 + 0.52), hole, 0.02)
		openings.append([Vector2(cx, top + h * 0.2 + 0.1), 0.44])
	for op: Array in (openings if lit else []):
		_soot(op[0], op[1], maxf((op[0] as Vector2).y - low_y - 0.2, 0.35))
	# A crack down from the break, its foot in the ground, rubble at its corner.
	var c0 := Vector2(base.x + _j(hw * 0.4), low_y + 0.15)
	_brush(_rough([c0, c0 + Vector2(_j(0.3), h * 0.32)], 0.06, 0.25, false), 0.12, INK)
	_brush(_rough([corner + back + Vector2(0.0, 0.08), corner + Vector2(0.0, 0.12), Vector2(base.x - side * (hw + 0.5), base.y + 0.12)], 0.02, 0.4, false), 0.3)
	_rubble(Vector2(base.x + side * hw * 0.85, base.y + 0.15), hw * 0.6, 4)


## Soot licked up a pale wall from an opening whose head is at `at`, `w` wide, at most
## `room` high: black tongues spreading as they rise, their tips ragged.
func _soot(at: Vector2, w: float, room: float) -> void:
	var h := minf(room, _rng.randf_range(1.0, 1.9))
	var lean := h * 0.22
	var pts: Array = [at + Vector2(-w * 0.5, 0.05), at + Vector2(-w * 0.62, -h * 0.3)]
	pts.append(at + Vector2(-w * 0.42 + lean * 0.5, -h * _rng.randf_range(0.5, 0.62)))
	pts.append(at + Vector2(-w * 0.16 + lean * 0.4, -h * 0.4))
	pts.append(at + Vector2(w * 0.02 + lean, -h))
	pts.append(at + Vector2(w * 0.24 + lean * 0.5, -h * 0.5))
	pts.append(at + Vector2(w * 0.44 + lean * 0.7, -h * _rng.randf_range(0.66, 0.78)))
	pts.append(at + Vector2(w * 0.6, -h * 0.28))
	pts.append(at + Vector2(w * 0.5, 0.05))
	_cut(pts, INK, 0.04)


## A charred beam from `a` to its burnt end `b`, `w` thick: a little thinner toward
## its end, which is broken off ragged.
func _beam(a: Vector2, b: Vector2, w: float) -> void:
	var d := (b - a).normalized()
	var n := d.orthogonal()
	var jag := _rng.randf_range(-1.0, 1.0)
	_cut([a + n * w * 0.5, b + n * w * 0.4 - d * w * (0.3 + 0.3 * jag), b + n * w * 0.05 + d * w * 0.2,
			b - n * w * 0.4 - d * w * (0.3 - 0.3 * jag), a - n * w * 0.5], INK, 0.02)


## A roof's charred rafters still standing along a wall's broken top from `a` to `b`:
## black ribs leaning `lean` a metre toward where the ridge was, `h` at the most,
## every third burnt short, a length of the ridge beam fallen across them, the light
## down every other.
func _rafters(a: Vector2, b: Vector2, h: float, n: int, lean := 0.3) -> void:
	var tops: Array = []
	for i in n:
		var foot := a.lerp(b, (i + 0.5 + _j(0.12)) / n) + Vector2(0.0, 0.12)
		var l := h * (_rng.randf_range(0.6, 1.0) if i % 3 != 1 else _rng.randf_range(0.28, 0.45))
		var tip := foot + Vector2((lean + _j(0.16)) * l, -l)
		_beam(foot, tip, 0.27)
		if i % 2 == 0:
			_sliver(foot + Vector2(-0.07, -0.15), foot.lerp(tip, 0.75) + Vector2(-0.07, 0.0), 0.08)
		tops.append(tip)
	if n >= 3:
		var p: Vector2 = tops[0]
		var q: Vector2 = tops[n - 1] if absf((tops[n - 1] as Vector2).y - p.y) < h * 0.5 else tops[n - 2]
		_beam(p + Vector2(-0.15, 0.3), q + Vector2(0.35, -0.08), 0.24)


## A barn burnt to its frame on `c`, `w` across and `h` high: two black trusses, the
## far one leaning, their posts and rafters meeting, a tie beam across the near one,
## a post burnt short; the ridge beam between them; the light down their west edges.
func _barn_frame(c: Vector2, w: float, h: float) -> void:
	var back := Vector2(-1.7, -1.15)
	# The far truss, leaning, one post burnt short.
	var o := c + back
	var fl := o + Vector2(-w * 0.5, 0.0)
	var fr := o + Vector2(w * 0.5, 0.0)
	var fa := o + Vector2(0.55, -h)
	_beam(fl, fl + Vector2(0.28, -h * 0.55), 0.38)
	_beam(fr, fr + Vector2(0.18, -h * 0.28), 0.38)
	_beam(fl + Vector2(0.28, -h * 0.5), fa, 0.34)
	# The plank walls burnt down to a stub: the near end and the long side, the planks
	# caught in the light.
	var nl := c + Vector2(-w * 0.5, 0.0)
	var nr := c + Vector2(w * 0.5, 0.0)
	_cut([nr + back] + _broken(nr + back + Vector2(0.0, -0.6), nr + Vector2(0.0, -0.9), 0.45, 0.3) + [nr], INK, 0.03)
	_cut([nl] + _broken(nl + Vector2(0.0, -1.3), nr + Vector2(0.0, -0.8), 0.55, 0.3) + [nr], INK, 0.03)
	for i in 4:
		var x := nl.x + 0.35 + i * (w - 0.7) / 3.0
		_sliver(Vector2(x, c.y - 0.15), Vector2(x + _j(0.04), c.y - _rng.randf_range(0.45, 0.75)), 0.08)
	# The near truss: its posts, its rafters (one burnt short), its tie beam; the
	# ridge beam fallen from it to the far truss.
	var el := nl + Vector2(0.0, -h * 0.55)
	var er := nr + Vector2(0.0, -h * 0.55)
	var top := c + Vector2(0.0, -h)
	_beam(nl, el, 0.42)
	_beam(nr, er, 0.42)
	_beam(el, top, 0.38)
	_beam(er, er.lerp(top, 0.5), 0.38)
	_beam(el + Vector2(-0.15, 0.32), er + Vector2(0.2, 0.26), 0.32)
	_beam(top + Vector2(0.0, 0.08), fa + Vector2(0.35, 0.7), 0.32)
	_sliver(nl + Vector2(0.08, -1.4), el + Vector2(0.08, 0.3), 0.1)
	_sliver(el + Vector2(0.1, 0.05), el.lerp(top, 0.75) + Vector2(0.08, 0.06), 0.09)
	_rubble(c + Vector2(-0.4, 0.2), w * 0.55, 5)


## A tower broken off, where _tower3() stood: its front and shaded side standing to
## about `h`, their tops broken; the front pale with a black slit and soot over it,
## or, not `lit`, charred black with the sky through the slit and the light down its
## west edge; a crack down from the break.
func _stump3(base: Vector2, w: float, h: float, side: float, slit := true, lit := true) -> void:
	var hw := w * 0.5
	var top := base.y - h
	var back := Vector2(side * w * 0.42, -w * 0.3)
	var corner := Vector2(base.x + side * hw, base.y)
	var x0 := base.x - hw
	var x1 := base.x + hw
	var bite := minf(1.1, h * 0.28)
	var lt := Vector2(x0, top + _rng.randf_range(0.0, bite))
	var rt := Vector2(x1, top + _rng.randf_range(0.0, bite))
	var front := _broken(lt, rt, bite, 0.34)
	var ct: Vector2 = rt if side > 0.0 else lt
	_cut([corner, ct] + _broken(ct, ct + back + Vector2(0.0, _rng.randf_range(0.1, 0.7)), bite * 0.6, 0.3).slice(1) + [corner + back], INK, 0.03)
	if lit:
		_poly(_rough([Vector2(x0, base.y)] + front + [Vector2(x1, base.y)], 0.03), ROAD, INK, 0.18)
	else:
		_cut([Vector2(x0, base.y)] + front + [Vector2(x1, base.y)], INK, 0.03)
		_sliver(Vector2(x0 + 0.14, base.y - 0.3), Vector2(x0 + 0.14, lt.y + 0.35), 0.13)
	if slit and h > 2.6:
		var foot := base.y - h * 0.32
		_poly(_arch(base.x, foot, 0.34 if w < 2.2 else 0.46, 0.95), INK if lit else PAPER)
		if lit:
			_sliver(Vector2(base.x, foot - 0.8), Vector2(base.x + _j(0.15), foot - 0.8 - minf(1.0, h * 0.28)), 0.32, INK)
	var low: Vector2 = front[1]
	for i in range(1, front.size() - 1):
		if (front[i] as Vector2).y > low.y:
			low = front[i]
	_brush(_rough([low, low + Vector2(_j(0.2), minf(h * 0.3, 1.4))], 0.05, 0.25, false), 0.11, INK)


## A roof fallen in: a black slab `w` long and `d` deep lying tilted `a` about `c`,
## its far edge broken, its eave heavy, its boards caught in the light.
func _slab(c: Vector2, w: float, d: float, a: float) -> void:
	var u := Vector2(cos(a), sin(a)) * w * 0.5
	var v := Vector2(-sin(a), cos(a)) * d * 0.5
	_cut([c - u + v, c + u + v] + _broken(c + u - v, c - u - v, d * 0.3, 0.32), INK, 0.03)
	_line([c - u + v, c + u + v], INK, 0.3, "butt")
	var n := maxi(3, int(w / 0.55))
	for i in n:
		var x := c + u * (((i + 0.3 + _rng.randf() * 0.4) / n) * 2.0 - 1.0) * 0.92
		_sliver(x - v * 0.55, x + v * _rng.randf_range(0.3, 0.8), _rng.randf_range(0.1, 0.16))


## A spire or a tower's cone thrown down: lying from its broken foot `a` to its tip
## `b`, `w` across at the foot, the light along its upper flank, its slates cut.
func _fallen_cone(a: Vector2, b: Vector2, w: float) -> void:
	var dir := (b - a).normalized()
	var n := dir.orthogonal() * w * 0.5
	if n.y > 0.0:
		n = -n
	var foot: Array = []
	for i in 6:
		foot.append((a - n).lerp(a + n, i / 5.0) + dir * (_rng.randf_range(0.1, w * 0.35) if i % 2 == 1 else 0.0))
	_cut(foot + [b], INK, 0.03)
	_sliver(a + n * 0.6 + dir * 0.2, b - dir * 0.3, w * 0.16)
	var l := a.distance_to(b)
	for i in 3:
		var at := a.lerp(b, _rng.randf_range(0.2, 0.65))
		_sliver(at - n * 0.2, at + n * 0.25 * (1.0 - a.distance_to(at) / l) - dir * 0.3, 0.08)
	_line([b, b + dir * 0.7], INK, 0.12)
	_rubble(a + Vector2(0.0, 0.3), w * 0.5, 3)


## A stretch of wall thrown down whole: a black block `l` long and `h` high lying
## tilted `a` about the middle of its foot `c`, its merlons along its top, its walk lit.
func _toppled(c: Vector2, l: float, h: float, a: float) -> void:
	var u := Vector2(cos(a), sin(a)) * l * 0.5
	var up := Vector2(sin(a), -cos(a))
	var p := c - u
	var q := c + u
	_cut([p, q, q + up * h, p + up * h], INK, 0.04)
	_poly(_rough([p + up * h * 0.8, q + up * h * 0.8, q + up * h * 0.97, p + up * h * 0.97], 0.02), ROAD, INK, 0.12)
	var n := int(l / 0.84)
	for i in n:
		var m0 := (p + up * h).lerp(q + up * h, (i + 0.15) / n)
		var m1 := (p + up * h).lerp(q + up * h, (i + 0.6) / n)
		_cut([m0, m1, m1 + up * 0.5, m0 + up * 0.5], INK, 0.01)
	for i in 3:
		var at := p.lerp(q, _rng.randf_range(0.15, 0.8)) + up * h * _rng.randf_range(0.25, 0.6)
		_sliver(at, at + u.normalized() * _rng.randf_range(0.5, 1.0), 0.1)
	_rubble(p + Vector2(0.0, 0.2), 0.8, 3)
	_rubble(q + Vector2(0.0, 0.2), 0.8, 3)


## A stretch of town wall from `p` to `q`, `h` high, broken: two pieces standing to
## their own heights, their tops in teeth, rubble choking the breach between.
func _wall_ruin(p: Vector2, q: Vector2, h: float) -> void:
	var cut0 := _rng.randf_range(0.3, 0.45)
	var cut1 := _rng.randf_range(0.58, 0.72)
	for piece: Vector3 in [Vector3(0.0, cut0, _rng.randf_range(0.7, 1.0)), Vector3(cut1, 1.0, _rng.randf_range(0.35, 0.65))]:
		var a := p.lerp(q, piece.x)
		var b := p.lerp(q, piece.y)
		var hh := h * piece.z
		var top := _broken(a + Vector2(0.0, -hh * _rng.randf_range(0.55, 1.0)), b + Vector2(0.0, -hh * _rng.randf_range(0.55, 1.0)), minf(0.9, hh * 0.35), 0.36)
		_cut([a] + top + [b], INK, 0.03)
		for i in maxi(1, int(a.distance_to(b) / 1.1)):
			var at := a.lerp(b, _rng.randf_range(0.1, 0.8)) + Vector2(0.0, -hh * _rng.randf_range(0.2, 0.5))
			_sliver(at, at + (q - p).normalized() * _rng.randf_range(0.4, 0.9), 0.1)
	_rubble(p.lerp(q, (cut0 + cut1) * 0.5), p.distance_to(q) * 0.16, 5)


## A market stall thrown down: one post leaning, one snapped, its canopy fallen
## across the counter, its goods spilt.
func _stall_ruin(base: Vector2, w := 2.2) -> void:
	var x0 := base.x - w * 0.5
	var x1 := base.x + w * 0.5
	_line([Vector2(x0 + 0.1, base.y), Vector2(x0 - 0.35, base.y - 1.35)], INK, 0.18)
	_line([Vector2(x1 - 0.1, base.y), Vector2(x1 - 0.02, base.y - 0.6)], INK, 0.18)
	var a := Vector2(x0 - 0.45, base.y - 1.25)
	var b := Vector2(x1 + 0.3, base.y - 0.45)
	var d := Vector2(0.6, -0.45)
	_poly(_rough([a, b, b + d, a + d], 0.02), ROAD, INK, 0.2)
	_cut([a, b, b + Vector2(0.0, 0.3), a + Vector2(0.0, 0.3)], INK, 0.02)
	_rubble(base + Vector2(0.0, 0.2), w * 0.45, 3)


## A fence broken: posts leaning or gone, rails down between them.
func _fence_ruin(path: Array) -> void:
	var pts := _smooth(path, 0.85, 0.04)
	var stood: Array = []
	for p: Vector2 in pts:
		if _rng.randf() < 0.25:
			stood.append(null)
			continue
		var lean := _j(0.45)
		var top := p + Vector2(sin(lean), -cos(lean)) * _rng.randf_range(0.5, 1.0)
		_line([p + Vector2(0.0, 0.1), top], INK, 0.2)
		stood.append(top)
	for i in stood.size() - 1:
		if stood[i] == null or stood[i + 1] == null or _rng.randf() < 0.4:
			continue
		var a: Vector2 = stood[i]
		var b: Vector2 = (pts[i + 1] as Vector2) + Vector2(0.0, -0.15) if _rng.randf() < 0.5 else stood[i + 1]
		_line([a.lerp(pts[i], 0.3), b], INK, 0.13)


## An iron cross thrown down, lying tilted `a` about `c`.
func _fallen_cross(c: Vector2, a: float) -> void:
	var u := Vector2(cos(a), sin(a))
	var v := u.orthogonal()
	_cut([c - u * 0.9 - v * 0.13, c + u * 0.9 - v * 0.13, c + u * 0.9 + v * 0.13, c - u * 0.9 + v * 0.13], INK, 0.01)
	var arm := c + u * 0.45
	_cut([arm - v * 0.58 - u * 0.12, arm + v * 0.58 - u * 0.12, arm + v * 0.58 + u * 0.12, arm - v * 0.58 + u * 0.12], INK, 0.01)
	_sliver(c - u * 0.8 - v * 0.04, c + u * 0.7 - v * 0.04, 0.06)


## The pit dug for the dead: a black trench `l` long, bones cut pale in it, its spoil
## heaped behind and a spade standing in the heap.
func _plague_pit(c: Vector2, l: float) -> void:
	for i in 5:
		_blob(c + Vector2(lerpf(-l * 0.45, l * 0.45, i / 4.0), -0.72 + _j(0.1)), _rng.randf_range(0.32, 0.5))
	_cut([c + Vector2(-l * 0.5, -0.4), c + Vector2(l * 0.5, -0.5), c + Vector2(l * 0.55, 0.35), c + Vector2(-l * 0.5, 0.45)], INK, 0.06)
	for i in 7:
		var at := c + Vector2(_rng.randf_range(-l * 0.4, l * 0.4), _rng.randf_range(-0.15, 0.2))
		var a := _rng.randf_range(-0.8, 0.8)
		var half := Vector2(cos(a), sin(a)) * _rng.randf_range(0.2, 0.36)
		_line([at - half, at + half], PAPER, 0.08)
		_blob(at - half, 0.08, PAPER)
		_blob(at + half, 0.08, PAPER)
	var s := c + Vector2(l * 0.32, -0.9)
	_line([s, s + Vector2(0.35, -1.3)], INK, 0.12)
	_cut([s + Vector2(-0.18, 0.0), s + Vector2(0.18, 0.0), s + Vector2(0.14, 0.42), s + Vector2(-0.14, 0.42)], INK, 0.01)


# ---------------------------------------------------------------- the landmarks in ruins
## The Countryside laid waste: the farmhouse burnt out, its chimney stack standing;
## the cottage fallen in under its roof; the stook burnt to a smouldering heap; the
## fence broken; the bare tree over it all.
func _farmstead_ruin(b: Vector2) -> void:
	_bare_tree(b + Vector2(-5.8, -3.2), 6.4)
	_barn_frame(b + Vector2(5.6, -1.6), 3.2, 3.4)
	_shell3(b + Vector2(-0.4, -1.4), 3.8, 2.4, 2.0, 3.2, -1.0, {"lit": true, "keep": 0.45, "high": 1.0, "chimney": true})
	_rubble(b + Vector2(-4.6, 0.25), 1.5, 6)
	_slab(b + Vector2(-4.4, -0.55), 3.2, 1.6, 0.28)
	var s := b + Vector2(3.6, 0.2)
	_cut([s + Vector2(-1.4, 0.15), s + Vector2(-1.0, -0.5), s + Vector2(-0.3, -0.8), s + Vector2(0.5, -0.62), s + Vector2(1.2, -0.3), s + Vector2(1.5, 0.15)], INK, 0.08)
	for i in 4:
		var at := s + Vector2(_rng.randf_range(-1.0, 0.7), -_rng.randf_range(0.1, 0.45))
		_sliver(at, at + Vector2(_rng.randf_range(0.3, 0.6), _j(0.06)), 0.08)
	_fire(s + Vector2(-0.3, -0.3), false)
	_spot("smoke", s + Vector2(0.4, -0.6))
	_fire(b + Vector2(-4.4, 0.0))
	_fence_ruin([b + Vector2(-8.2, -2.8), b + Vector2(-8.6, -1.2), b + Vector2(-7.6, 0.2), b + Vector2(-5.6, 0.75), b + Vector2(-3.2, 0.85)])


## The Harbour laid waste: its tower broken off, its houses burnt out or fallen in,
## the hall gutted but standing (its great doors are bitten), the stalls thrown
## down, the jetty broken and the boat sunk at it, her mast down.
func _harbour_ruin(b: Vector2) -> void:
	_stump3(b + Vector2(-3.4, -3.8), 1.8, 3.4, 1.0, true, false)
	_shell3(b + Vector2(-6.8, -1.8), 3.0, 2.0, 1.8, 3.0, -1.0, {"keep": 0.55, "chimney": true})
	_rubble(b + Vector2(-0.4, -3.4), 1.6, 6)
	_slab(b + Vector2(-0.2, -4.0), 3.0, 1.5, 0.25)
	_rubble(b + Vector2(2.8, -2.6), 1.4, 5)
	_rafters(b + Vector2(1.6, -3.3), b + Vector2(4.0, -3.9), 2.2, 4, 0.35)
	_shell3(b + Vector2(-4.4, 0.5), 2.6, 1.8, 1.4, 2.2, -1.0, {"keep": 0.25, "wins": [0.7]})
	_shell3(b + Vector2(0.8, 0.0), 3.6, 2.6, 2.0, 3.0, 1.0, {"lit": true, "keep": 0.7, "door": 1.5, "door_h": 2.0, "wins": []})
	_stall_ruin(b + Vector2(-8.0, 1.0))
	_stall_ruin(b + Vector2(-1.9, 1.4), 1.8)
	for i in 7:
		if i == 2 or i == 5:
			continue
		_line([b + Vector2(3.4 + i * 0.5, -0.1 - _rng.randf_range(0.0, 0.35)), b + Vector2(3.4 + i * 0.5, 0.7)], INK, 0.16)
	_line([b + Vector2(3.2, -0.1), b + Vector2(4.55, -0.12)], INK, 0.2)
	_line([b + Vector2(4.9, 0.0), b + Vector2(6.3, 0.55)], INK, 0.2)
	var hull := b + Vector2(6.9, -0.3)
	_cut([hull + Vector2(-1.9, -0.75), hull + Vector2(-1.2, -0.4), hull + Vector2(0.9, -0.12), hull + Vector2(1.5, 0.22), hull + Vector2(-1.5, 0.3)], INK, 0.03)
	_sliver(hull + Vector2(-1.2, -0.25), hull + Vector2(0.9, 0.02), 0.1)
	_line([hull + Vector2(-0.3, -0.3), hull + Vector2(-1.2, -2.7)], INK, 0.16)
	var m := hull + Vector2(-1.07, -2.34)
	var ya := m + Vector2(-0.5, 0.18)
	var yb := m + Vector2(0.62, -0.16)
	_line([ya + Vector2(-0.15, 0.05), yb + Vector2(0.15, -0.05)], INK, 0.12)
	_cut([ya, yb, yb + Vector2(0.08, 0.95), yb.lerp(ya, 0.3) + Vector2(0.0, 0.55), yb.lerp(ya, 0.55) + Vector2(0.05, 1.05), yb.lerp(ya, 0.8) + Vector2(0.0, 0.5), ya + Vector2(0.0, 0.75)], INK, 0.03)
	_sliver(yb.lerp(ya, 0.15) + Vector2(0.0, 0.2), yb.lerp(ya, 0.25) + Vector2(0.05, 0.8), 0.12)
	for i in 3:
		var at := hull + Vector2(_rng.randf_range(-1.6, 1.4), 0.5 + _rng.randf_range(0.0, 0.25))
		_sliver(at, at + Vector2(_rng.randf_range(0.5, 0.9), _j(0.05)), 0.08, GLINT)
	_spot("smoke", b + Vector2(-3.0, -7.4))
	_fire(b + Vector2(-0.6, -3.2))
	_fire(b + Vector2(-6.6, -1.2))
	_fire(b + Vector2(6.3, -0.5), false)


## The Plague Pits laid waste: the church burnt out, its gable front still standing
## with ours running on it, its peak broken away and its iron cross fallen in the
## grass; the nave's roof gone, its long wall black with its tall windows open to
## the sky; the annex fallen in, the chapel house a shell, the cypresses burnt to
## snags; the graves, and the pit dug behind for the rest.
func _church_ruin(b: Vector2) -> void:
	for t: Array in [[Vector2(-8.4, 0.4), 3.4], [Vector2(-7.4, -0.5), 5.2], [Vector2(-6.4, 0.2), 4.0], [Vector2(6.0, 0.3), 4.4], [Vector2(7.2, 0.7), 3.2]]:
		_snag(b + (t[0] as Vector2), float(t[1]) * 0.85)
	_plague_pit(b + Vector2(6.4, -1.7), 3.4)
	var corner := b + Vector2(-2.2, 0.0)
	var back := Vector2(-8.0 * 0.6, -8.0 * 0.42)
	var hh := 4.6
	_cut([corner] + _broken(corner + Vector2(0.0, -hh * 0.92), corner + back + Vector2(0.0, -hh * 0.55), 1.1, 0.42) + [corner + back], INK, 0.04)
	var along := back.normalized()
	for i in 4:
		var f := (i + 0.55) / 4.1
		var p := corner + back * f + Vector2(0.0, -0.75)
		var tall := lerpf(2.5, 1.4, f)
		_poly(_rough([p, p + along * 0.62, p + along * 0.62 + Vector2(0.0, -tall), p + along * 0.31 + Vector2(0.0, -tall - 0.45), p + Vector2(0.0, -tall)], 0.03), PAPER)
	_rafters(corner + Vector2(0.0, -hh * 0.92), corner + back + Vector2(0.0, -hh * 0.55), 2.6, 6, 0.32)
	_shell3(b, 4.4, 4.6, 3.0, 8.0, -1.0, {"lit": true, "no_side": true, "keep": 0.8, "high": -1.0, "bite": 0.3, "door": 1.3, "door_h": 2.5, "wins": []})
	var c := b + Vector2(0.0, -4.6)
	_cut(_box(c.x - 0.18, c.y - 1.2, c.x + 0.18, c.y + 1.4), RED, 0.03)
	_cut(_box(c.x - 0.75, c.y - 0.6, c.x + 0.75, c.y - 0.3), RED, 0.03)
	for d: Array in [[Vector2(-0.6, -0.3), 0.5], [Vector2(-0.35, -0.3), 0.8], [Vector2(0.5, -0.3), 0.6], [Vector2(-0.08, 1.4), 0.6], [Vector2(0.1, 1.4), 0.35]]:
		var at := c + (d[0] as Vector2)
		_sliver(at + Vector2(0.0, -0.05), at + Vector2(_j(0.03), float(d[1])), 0.12, RED)
	_rubble(b + Vector2(3.8, 0.0), 1.3, 6)
	_slab(b + Vector2(4.0, -0.8), 2.2, 1.0, -0.4)
	_shell3(b + Vector2(-4.4, 0.9), 2.8, 2.0, 1.5, 2.4, -1.0, {"keep": 0.35})
	for i in 6:
		var g := b + Vector2(2.6 + i * 0.95 + _j(0.15), 1.6 + (i % 2) * 0.5 + _j(0.15))
		if i % 2 == 0:
			_cut(_box(g.x - 0.08, g.y - 1.0, g.x + 0.08, g.y + 0.05), INK, 0.01)
			_cut(_box(g.x - 0.32, g.y - 0.75, g.x + 0.32, g.y - 0.6), INK, 0.01)
		else:
			_cut([Vector2(g.x - 0.32, g.y + 0.05), Vector2(g.x - 0.32, g.y - 0.5), Vector2(g.x, g.y - 0.78), Vector2(g.x + 0.32, g.y - 0.5), Vector2(g.x + 0.32, g.y + 0.05)], INK, 0.02)
	_fallen_cross(b + Vector2(9.2, 1.0), -0.3)
	_spot("smoke", b + Vector2(-4.2, -4.4))
	_fire(b + Vector2(4.2, 0.2))
	_fire(b + Vector2(-5.4, -1.3), false)


## The Town laid waste: the keep a black shell broken low, the sky through its
## windows; its high tower and the wall's towers broken off; the west tower's cone
## and the spire thrown down; the houses burnt out or fallen in under their roofs;
## the wall breached, a stretch of it thrown down whole; the gate standing, its head
## broken (its door is bitten).
func _city_ruin(b: Vector2) -> void:
	var k := b + Vector2(-1.2, -4.4)
	_cut([Vector2(k.x - 4.8, k.y + 0.6)] + _broken(Vector2(k.x - 4.8, k.y - 3.2), Vector2(k.x + 3.8, k.y - 4.4), 1.4, 0.5) + [Vector2(k.x + 3.8, k.y + 0.6)], INK, 0.05)
	for x: float in [-3.7, -2.1]:
		_poly(_rough(_arch(k.x + x, k.y - 1.1, 0.62, 1.4), 0.02), PAPER)
	for i in 5:
		var at := k + Vector2(_rng.randf_range(-4.4, -0.6), _rng.randf_range(-2.8, -0.2))
		_sliver(at, at + Vector2(_rng.randf_range(0.6, 1.2), _j(0.08)), 0.12)
	_stump3(k + Vector2(1.0, -2.4), 3.2, 3.9, -1.0)
	_stump3(b + Vector2(-8.6, -2.2), 1.6, 2.6, -1.0, true, false)
	_fallen_cone(b + Vector2(-9.8, -0.9), b + Vector2(-12.6, 0.3), 2.0)
	_stump3(b + Vector2(6.8, -2.8), 1.8, 4.4, -1.0, true, false)
	_shell3(b + Vector2(-1.8, -3.0), 2.8, 2.2, 1.8, 2.4, -1.0, {"keep": 0.6})
	_rubble(b + Vector2(3.4, -2.3), 1.6, 5)
	_slab(b + Vector2(3.6, -2.7), 3.0, 1.4, -0.32)
	_shell3(b + Vector2(-5.4, -1.6), 3.0, 2.0, 1.7, 2.6, -1.0, {"keep": 0.3, "chimney": true})
	_shell3(b + Vector2(0.8, -1.4), 2.8, 2.2, 1.7, 2.4, 1.0, {"keep": 0.7})
	_slab(b + Vector2(5.4, -0.9), 2.4, 1.2, 0.3)
	var l := b + Vector2(-10.8, -1.6)
	var p1 := b + Vector2(-5.8, -0.4)
	var gl := b + Vector2(-1.8, 0.1)
	var gr := b + Vector2(1.8, 0.1)
	var p2 := b + Vector2(6.0, -0.5)
	var r := b + Vector2(10.4, -1.9)
	for seg: Array in [[l, p1], [p1, gl], [gr, p2]]:
		_wall_ruin(seg[0], seg[1], 3.0)
	_toppled(b + Vector2(8.4, -0.6), 4.4, 2.4, 0.3)
	_stump3(l, 2.0, 2.4, -1.0, true, false)
	_stump3(p2, 1.5, 2.1, 1.0, true, false)
	_stump3(r, 2.0, 3.4, 1.0, true, false)
	_fallen_cone(b + Vector2(9.4, -1.4), b + Vector2(13.2, -3.6), 2.3)
	_stump3(b + Vector2(0.0, 0.15), 3.6, 4.4, 1.0, false)
	_poly(_rough(_arch(b.x, b.y + 0.15, 1.9, 2.9), 0.02), INK)
	_brush(_rough([l + Vector2(-1.4, 0.2), p1 + Vector2(0.0, 0.3), b + Vector2(0.0, 0.45), p2 + Vector2(0.0, 0.3), r + Vector2(1.4, 0.2)], 0.06, 0.5, false), 0.55)
	_rubble(b + Vector2(-6.2, 0.5), 2.0, 6)
	_rubble(b + Vector2(4.6, 0.55), 1.6, 5)
	_spot("smoke", k + Vector2(-2.2, -3.4))
	_fire(b + Vector2(-5.6, 0.4))
	_fire(b + Vector2(4.4, 0.35))
	_fire(k + Vector2(-2.9, -0.3), false)


# ---------------------------------------------------------------- the gnawing
## Bites torn out of `id`'s door at drawing `stage` (1..STAGES; 0 draws nothing),
## as SVG over GNAW_BOX (metres round the door's foot).
const STAGES := 4
const GNAW_BOX := Rect2(-1.6, -3.0, 3.2, 3.4)


static func gnaw_svg(id: String, stage: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["gnaw", id])
	var parts := PackedStringArray()
	var w := GNAW_BOX.size.x * 10.0
	var h := GNAW_BOX.size.y * 10.0
	var foot := -GNAW_BOX.position.y * 10.0
	var mid := w * 0.5
	var g := float(stage) / STAGES
	# The torn hole: paper showing through, its rim ragged, growing up from the foot.
	if stage > 0:
		var reach := 6.0 + 22.0 * g
		var pts := PackedStringArray()
		var n := 18
		for i in n + 1:
			var a := PI + PI * i / n
			var r := reach * rng.randf_range(0.7, 1.05)
			var p := Vector2(mid + cos(a) * r * 0.9, foot + sin(a) * r)
			pts.append("%s%.1f %.1f" % ["M" if i == 0 else "L", p.x, p.y])
		parts.append('<path d="%sZ" fill="%s" stroke="%s" stroke-width="2.6" stroke-linejoin="miter"/>' % [" ".join(pts), PAPER, INK])
		# Tooth marks round it: black notches.
		for k in int(4 + 6 * g):
			var a := PI + rng.randf_range(0.1, PI - 0.1)
			var p := Vector2(mid + cos(a) * reach * 1.02 * 0.9, foot + sin(a) * reach * 1.02)
			var out := Vector2(cos(a), sin(a))
			parts.append('<path d="M%.1f %.1f L%.1f %.1f L%.1f %.1f Z" fill="%s"/>' % [p.x - out.y * 1.2, p.y + out.x * 1.2, p.x + out.x * 3.0, p.y + out.y * 3.0, p.x + out.y * 1.2, p.y - out.x * 1.2, INK])
		# Splinters thrown out on the paper.
		for k in int(3 + 5 * g):
			var p := Vector2(rng.randf_range(2.0, w - 2.0), rng.randf_range(foot - reach * 1.3, foot + 3.0))
			var a := rng.randf_range(0.0, TAU)
			parts.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="%s" stroke-width="1.4" stroke-linecap="round"/>' % [p.x, p.y, p.x + cos(a) * 2.6, p.y + sin(a) * 2.6, INK])
	return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">%s</svg>' % [int(w), int(h), int(GNAW_BOX.size.x * PX * 1.5), int(GNAW_BOX.size.y * PX * 1.5), "".join(parts)]
