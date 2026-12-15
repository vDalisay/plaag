extends RefCounted
## The enemy's bars as the block cuts them (world_overlay.gd for Journeymen and siege
## engines, hud_marks.gd for a boss): a black strip whose ends are cut on the slant, a splinter standing off
## the far one, printed over its own shape in bone set a little up and along, so the
## light lies on its top and far end and never round the whole; the fill in the
## enemy's ink with its edge cut on the slant; nicks cut up into it from below. A few
## polygons a bar, every point fixed: nothing in it moves but the fill.

const INK := Woodcut.INK_COLOR
const BONE := Woodcut.BONE_COLOR
## Where the bone print sits against the block, in bar units: up and along.
const LIGHT := Vector2(0.8, -1.0)


## The black round a slot `w` x `h` at `o`, `e` thick.
static func block(o: Vector2, w: float, h: float, e: float) -> PackedVector2Array:
	var s := h * 0.5 + e
	return PackedVector2Array([
		o + Vector2(-e - s * 0.60, -e),
		o + Vector2(w * 0.47, -e * 1.18),
		o + Vector2(w + e + s * 0.25, -e),
		o + Vector2(w + e + s * 1.05, h * 0.26),
		o + Vector2(w + e + s * 0.15, h * 0.50),
		o + Vector2(w + e - s * 0.30, h + e),
		o + Vector2(w * 0.31, h + e * 1.15),
		o + Vector2(-e + s * 0.10, h + e),
		o + Vector2(-e - s * 0.30, h * 0.58),
	])


## A share of the slot, from its near end, its edge cut on the slant with a chip
## out of it; square when it is all but full.
static func fill(o: Vector2, w: float, h: float, share: float) -> PackedVector2Array:
	var x := clampf(w * share, minf(2.0, w), w)
	var lean := minf(h * 0.45, 3.0) * clampf((1.0 - share) * 25.0, 0.0, 1.0)
	if lean < 0.4:
		return PackedVector2Array([o, o + Vector2(x, 0.0), o + Vector2(x, h), o + Vector2(0.0, h)])
	var top := minf(x + lean * 0.5, w)
	var low := clampf(x - lean * 0.5, 0.0, w)
	return PackedVector2Array([o, o + Vector2(top, 0.0),
		o + Vector2(lerpf(top, low, 0.42) - lean * 0.30, h * 0.42), o + Vector2(lerpf(top, low, 0.58), h * 0.58),
		o + Vector2(low, h), o + Vector2(0.0, h)])


## The whole bar: block, light, the slot struck in the enemy's ink, the fill.
static func strip(ci: CanvasItem, o: Vector2, w: float, h: float, e: float, share: float, ink: Color, alpha: float, struck := false) -> void:
	var shape := block(o, w, h, e)
	ci.draw_colored_polygon(Transform2D(0.0, LIGHT * maxf(1.0, e / 1.5)) * shape, Color(BONE, alpha))
	ci.draw_colored_polygon(shape, Color(INK, alpha))
	if struck:
		ci.draw_colored_polygon(PackedVector2Array([o, o + Vector2(w, 0.0), o + Vector2(w, h), o + Vector2(0.0, h)]), Color(ink, alpha))
	if share > 0.0001:
		ci.draw_colored_polygon(fill(o, w, h, share), Color(BONE if struck else ink, alpha))


## A nick cut up from under the bar at `x` along it: `deep` of its height, `wide` at the root.
static func nick(ci: CanvasItem, o: Vector2, x: float, h: float, e: float, deep: float, wide: float, colour: Color) -> void:
	var foot := o.y + h + e * 0.55
	ci.draw_colored_polygon(PackedVector2Array([Vector2(o.x + x - wide * 0.5, foot), Vector2(o.x + x + wide * 0.5, foot),
		Vector2(o.x + x + wide * 0.35, o.y + h * (1.0 - deep))]), colour)


## A cut down from the bar's top edge at `x`, leaning on.
static func notch(ci: CanvasItem, o: Vector2, x: float, h: float, e: float, deep: float, wide: float, colour: Color) -> void:
	var head := o.y - e * 0.55
	ci.draw_colored_polygon(PackedVector2Array([Vector2(o.x + x - wide * 0.5, head), Vector2(o.x + x + wide * 0.5, head),
		Vector2(o.x + x + wide * 0.6, o.y + h * deep)]), colour)


## A sliver of light lifted by the knife between `from` and `to` along the bar, `high`
## down from its top, `thick` at its fattest, cut off where the fill ends at `end`.
static func sliver(ci: CanvasItem, o: Vector2, from: float, to: float, high: float, thick: float, end: float, colour: Color) -> void:
	to = minf(to, end)
	if to - from < thick * 2.0:
		return
	ci.draw_colored_polygon(PackedVector2Array([o + Vector2(from, high), o + Vector2(lerpf(from, to, 0.3), high - thick * 0.5),
		o + Vector2(to, high - thick * 0.1), o + Vector2(lerpf(from, to, 0.55), high + thick * 0.5)]), colour)
