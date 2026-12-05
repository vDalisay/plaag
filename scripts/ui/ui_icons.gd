## Small ink icons drawn with CanvasItem calls, shared by every screen so a
## currency or a rat looks the same in the HUD, the results and the menus.
## UiIcons.draw(ci, kind, center, size) from any _draw(); IconRect wraps one
## in a Control for containers.
##
## Kinds: "pestilence" (a red plague drop), "bones" (a crossed pair of
## bones), "rat", "pup", "skull", "house", "eye" (Vigilance), "hourglass"
## (time), "door" (Hide), "raid" (an arrow into a house), and the eight Finds of
## Endless as "find_<kind>" (a silhouette of each, red only where the Find has it).
class_name UiIcons
extends RefCounted

const KINDS := ["pestilence", "bones", "rat", "pup", "skull", "house", "eye", "hourglass", "door", "raid",
	"find_knell", "find_censer", "find_hourglass", "find_rind", "find_tithe_purse", "find_plague_cart", "find_black_candle", "find_rat_bell"]


## Draws `kind` centred on `c`, fitting a `s` x `s` box. `ink` is the line /
## silhouette colour; plague icons keep their red.
static func draw(ci: CanvasItem, kind: String, c: Vector2, s: float, ink: Color = UiKit.INK) -> void:
	var r := s * 0.5
	var w := maxf(1.0, s / 14.0)
	match kind:
		"pestilence":
			var drop := PackedVector2Array()
			drop.append(c + Vector2(0, -r * 0.95))
			for i in 13:
				var a := PI * (-0.18 + 1.36 * float(i) / 12.0)
				drop.append(c + Vector2(cos(a), sin(a)) * r * 0.58 + Vector2(0, r * 0.32))
			ci.draw_colored_polygon(drop, UiKit.RED)
			drop.append(drop[0])
			ci.draw_polyline(drop, Color(ink, 0.9), w, true)
			ci.draw_circle(c + Vector2(-r * 0.2, r * 0.22), r * 0.12, Color(1, 1, 1, 0.35))
		"bones":
			for sgn: float in [-1.0, 1.0]:
				var d := Vector2(r * 0.62, r * 0.62 * sgn)
				ci.draw_line(c - d, c + d, ink, r * 0.26, true)
				for end: Vector2 in [c - d, c + d]:
					var n := d.normalized().orthogonal() * r * 0.13
					var out := (end - c).normalized() * r * 0.06
					ci.draw_circle(end + n + out, r * 0.17, ink)
					ci.draw_circle(end - n + out, r * 0.17, ink)
		"rat", "pup":
			var k := 1.0 if kind == "rat" else 0.72
			var body := c + Vector2(r * 0.12, r * 0.1) * k
			_ellipse(ci, body, Vector2(r * 0.55, r * 0.34) * k, ink)
			ci.draw_circle(body + Vector2(-r * 0.55, -r * 0.08) * k, r * 0.22 * k, ink)
			ci.draw_colored_polygon(PackedVector2Array([
				body + Vector2(-r * 0.95, -r * 0.02) * k,
				body + Vector2(-r * 0.62, -r * 0.2) * k,
				body + Vector2(-r * 0.62, r * 0.08) * k]), ink)
			ci.draw_circle(body + Vector2(-r * 0.5, -r * 0.3) * k, r * 0.1 * k, ink)
			var tail := PackedVector2Array()
			for i in 8:
				var t := float(i) / 7.0
				tail.append(body + Vector2(r * (0.5 + 0.45 * t), r * (0.05 - 0.35 * sin(t * PI))) * k)
			ci.draw_polyline(tail, ink, w, true)
		"skull":
			ci.draw_circle(c + Vector2(0, -r * 0.12), r * 0.62, ink)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.36, r * 0.2), Vector2(r * 0.72, r * 0.5)), ink)
			var paper := UiKit.PARCHMENT
			ci.draw_circle(c + Vector2(-r * 0.24, -r * 0.1), r * 0.16, paper)
			ci.draw_circle(c + Vector2(r * 0.24, -r * 0.1), r * 0.16, paper)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, r * 0.08), c + Vector2(-r * 0.08, r * 0.24), c + Vector2(r * 0.08, r * 0.24)]), paper)
			for i in 3:
				var x := -r * 0.2 + r * 0.2 * i
				ci.draw_line(c + Vector2(x, r * 0.45), c + Vector2(x, r * 0.7), paper, w)
		"house":
			var pts := PackedVector2Array([c + Vector2(-r * 0.7, r * 0.75), c + Vector2(-r * 0.7, -r * 0.1),
				c + Vector2(0, -r * 0.8), c + Vector2(r * 0.7, -r * 0.1), c + Vector2(r * 0.7, r * 0.75)])
			pts.append(pts[0])
			ci.draw_polyline(pts, ink, w * 1.4, true)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.18, r * 0.25), Vector2(r * 0.36, r * 0.5)), ink)
		"door":
			var arch := PackedVector2Array([c + Vector2(-r * 0.5, r * 0.85)])
			for i in 9:
				var a := PI + PI * float(i) / 8.0
				arch.append(c + Vector2(cos(a) * r * 0.5, -r * 0.25 + sin(a) * r * 0.5))
			arch.append(c + Vector2(r * 0.5, r * 0.85))
			ci.draw_colored_polygon(arch, ink)
			ci.draw_circle(c + Vector2(r * 0.25, r * 0.25), r * 0.08, UiKit.PARCHMENT)
		"raid":
			draw(ci, "house", c + Vector2(r * 0.2, 0), s * 0.8, ink)
			ci.draw_line(c + Vector2(-r * 0.95, r * 0.35), c + Vector2(-r * 0.05, r * 0.35), ink, w * 1.6, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, r * 0.35), c + Vector2(-r * 0.3, r * 0.12), c + Vector2(-r * 0.3, r * 0.58)]), ink)
		"eye":
			var lid := PackedVector2Array()
			for i in 17:
				var t := float(i) / 16.0
				lid.append(c + Vector2(lerpf(-r * 0.9, r * 0.9, t), -sin(t * PI) * r * 0.5))
			for i in range(15, 0, -1):
				var t := float(i) / 16.0
				lid.append(c + Vector2(lerpf(-r * 0.9, r * 0.9, t), sin(t * PI) * r * 0.5))
			lid.append(lid[0])
			ci.draw_polyline(lid, ink, w * 1.3, true)
			ci.draw_circle(c, r * 0.28, ink)
		"hourglass":
			var top := PackedVector2Array([c + Vector2(-r * 0.5, -r * 0.8), c + Vector2(r * 0.5, -r * 0.8), c])
			var bot := PackedVector2Array([c, c + Vector2(r * 0.5, r * 0.8), c + Vector2(-r * 0.5, r * 0.8)])
			ci.draw_colored_polygon(bot, ink)
			top.append(top[0])
			ci.draw_polyline(top, ink, w * 1.3, true)
			ci.draw_line(c + Vector2(-r * 0.65, -r * 0.85), c + Vector2(r * 0.65, -r * 0.85), ink, w * 1.5)
			ci.draw_line(c + Vector2(-r * 0.65, r * 0.85), c + Vector2(r * 0.65, r * 0.85), ink, w * 1.5)
		"find_knell":
			# A passing bell fallen on its side, cracked, its clapper out, its rope off.
			var t := -0.5
			var o := Vector2(0.06, -0.06)
			_shape(ci, c, r, _moved([Vector2(-0.16, -0.78), Vector2(0.14, -0.8), Vector2(0.3, -0.64), Vector2(0.34, -0.2), Vector2(0.42, 0.18), Vector2(0.62, 0.44),
				Vector2(0.72, 0.6), Vector2(-0.7, 0.6), Vector2(-0.6, 0.42), Vector2(-0.4, 0.16), Vector2(-0.33, -0.22), Vector2(-0.3, -0.62)], t, o), ink)
			ci.draw_circle(c + (Vector2(0.1, 0.84).rotated(t) + o) * r, r * 0.15, ink)
			_line(ci, c, r, _moved([Vector2(0.28, 0.58), Vector2(0.14, 0.24), Vector2(0.22, -0.04)], t, o), UiKit.PARCHMENT, w)
			_line(ci, c, r, _moved([Vector2(0.0, -0.78), Vector2(0.1, -0.98), Vector2(0.46, -1.02), Vector2(0.62, -0.86)], t, o), ink, w)
		"find_censer":
			# A censer on its chains, its lid knocked askew, smoke curling out of the gap.
			_shape(ci, c, r, [Vector2(-0.52, 0.1), Vector2(0.52, 0.1), Vector2(0.48, 0.32), Vector2(0.3, 0.52), Vector2(0.18, 0.58), Vector2(0.26, 0.8),
				Vector2(-0.28, 0.8), Vector2(-0.2, 0.58), Vector2(-0.38, 0.48), Vector2(-0.5, 0.28)], ink)
			_shape(ci, c, r, _moved([Vector2(-0.46, 0.0), Vector2(-0.36, -0.2), Vector2(-0.12, -0.32), Vector2(-0.04, -0.44), Vector2(0.06, -0.44),
				Vector2(0.12, -0.3), Vector2(0.34, -0.18), Vector2(0.46, 0.0)], 0.2, Vector2(0.06, -0.02)), ink)
			_line(ci, c, r, [Vector2(0.5, 0.06), Vector2(0.3, -0.5), Vector2(0.08, -0.84)], ink, w)
			_line(ci, c, r, [Vector2(-0.12, -0.4), Vector2(0.08, -0.84)], ink, w)
			var smoke: Array = []
			for i in 9:
				var t := float(i) / 8.0
				smoke.append(Vector2(-0.48 - 0.2 * sin(t * PI * 1.6), 0.0 - 0.95 * t))
			_line(ci, c, r, smoke, ink, w * 1.5)
		"find_hourglass":
			draw(ci, "hourglass", c, s, ink)
		"find_rind":
			# The heel of a loaf with a bite out of it, and a curl of rind.
			_shape(ci, c, r, [Vector2(-0.86, 0.36), Vector2(-0.82, 0.04), Vector2(-0.66, -0.24), Vector2(-0.42, -0.44), Vector2(-0.12, -0.54), Vector2(-0.04, -0.5),
				Vector2(-0.04, -0.36), Vector2(0.06, -0.26), Vector2(0.2, -0.22), Vector2(0.32, -0.3), Vector2(0.38, -0.42), Vector2(0.56, -0.32),
				Vector2(0.72, -0.12), Vector2(0.84, 0.14), Vector2(0.86, 0.36)], ink)
			_line(ci, c, r, [Vector2(-0.62, -0.06), Vector2(-0.44, -0.28), Vector2(-0.2, -0.38)], UiKit.PARCHMENT, w)
			_line(ci, c, r, [Vector2(-0.78, 0.5), Vector2(-0.5, 0.7), Vector2(-0.1, 0.74), Vector2(0.3, 0.64)], ink, w * 1.6)
		"find_tithe_purse":
			# A purse flopped open, a coin out of it struck with a red cross.
			_shape(ci, c, r, [Vector2(-0.66, 0.3), Vector2(-0.58, 0.0), Vector2(-0.4, -0.18), Vector2(-0.24, -0.28), Vector2(-0.34, -0.42), Vector2(-0.46, -0.62),
				Vector2(-0.26, -0.52), Vector2(-0.14, -0.74), Vector2(-0.02, -0.52), Vector2(0.14, -0.68), Vector2(0.12, -0.46), Vector2(0.04, -0.3),
				Vector2(0.2, -0.16), Vector2(0.36, 0.04), Vector2(0.42, 0.3), Vector2(0.32, 0.54), Vector2(-0.02, 0.66), Vector2(-0.42, 0.6)], ink)
			_line(ci, c, r, [Vector2(-0.3, -0.3), Vector2(-0.1, -0.24), Vector2(0.08, -0.3)], UiKit.PARCHMENT, w)
			ci.draw_circle(c + Vector2(0.62, 0.56) * r, r * 0.3, ink)
			ci.draw_line(c + Vector2(0.62, 0.38) * r, c + Vector2(0.62, 0.74) * r, UiKit.RED, w * 1.3)
			ci.draw_line(c + Vector2(0.48, 0.52) * r, c + Vector2(0.76, 0.52) * r, UiKit.RED, w * 1.3)
		"find_plague_cart":
			# A handcart with its load under a sheet, handles out, red eyes under it.
			_shape(ci, c, r, [Vector2(-0.62, -0.12), Vector2(0.66, -0.12), Vector2(0.6, 0.24), Vector2(-0.56, 0.24)], ink)
			_shape(ci, c, r, [Vector2(-0.56, -0.1), Vector2(-0.4, -0.4), Vector2(-0.1, -0.54), Vector2(0.2, -0.5), Vector2(0.42, -0.36), Vector2(0.62, -0.1)], ink)
			_line(ci, c, r, [Vector2(-0.36, -0.26), Vector2(-0.1, -0.36), Vector2(0.1, -0.3)], UiKit.PARCHMENT, w)
			_line(ci, c, r, [Vector2(-0.56, 0.0), Vector2(-1.0, -0.04)], ink, w * 1.3)
			_line(ci, c, r, [Vector2(-0.56, 0.18), Vector2(-0.98, 0.2)], ink, w * 1.3)
			var hub := c + Vector2(0.1, 0.5) * r
			var ring := PackedVector2Array()
			for i in 15:
				var a := TAU * float(i) / 14.0
				ring.append(hub + Vector2(cos(a), sin(a)) * r * 0.36)
			ci.draw_polyline(ring, ink, w * 1.4, true)
			for i in 4:
				var a := 0.3 + TAU * float(i) / 4.0
				ci.draw_line(hub, hub + Vector2(cos(a), sin(a)) * r * 0.36, ink, w)
			ci.draw_circle(c + Vector2(-0.5, 0.42) * r, r * 0.075, UiKit.RED)
			ci.draw_circle(c + Vector2(-0.32, 0.44) * r, r * 0.075, UiKit.RED)
		"find_black_candle":
			# A black candle on a pricket, wax run down, a flame of three red teeth.
			_shape(ci, c, r, [Vector2(-0.56, 0.6), Vector2(0.56, 0.6), Vector2(0.4, 0.74), Vector2(0.1, 0.76), Vector2(0.3, 0.96), Vector2(-0.34, 0.96),
				Vector2(-0.1, 0.76), Vector2(-0.42, 0.74)], ink)
			_shape(ci, c, r, [Vector2(-0.24, 0.62), Vector2(-0.32, 0.52), Vector2(-0.34, 0.28), Vector2(-0.27, 0.1), Vector2(-0.25, -0.2), Vector2(-0.1, -0.28),
				Vector2(0.06, -0.22), Vector2(0.22, -0.32), Vector2(0.25, 0.2), Vector2(0.31, 0.34), Vector2(0.27, 0.62)], ink)
			var flame := _shape(ci, c, r, [Vector2(-0.26, -0.34), Vector2(-0.32, -0.68), Vector2(-0.12, -0.52), Vector2(0.0, -1.0), Vector2(0.12, -0.54),
				Vector2(0.28, -0.74), Vector2(0.26, -0.34)], UiKit.RED)
			flame.append(flame[0])
			ci.draw_polyline(flame, ink, maxf(1.0, w * 0.6), true)
		"find_rat_bell":
			# A hand bell whose handle is a rat on its hind legs, its tail round the yoke.
			_shape(ci, c, r, [Vector2(-0.5, 0.82), Vector2(-0.42, 0.64), Vector2(-0.34, 0.36), Vector2(-0.28, 0.22), Vector2(-0.12, 0.16), Vector2(0.12, 0.16),
				Vector2(0.28, 0.22), Vector2(0.34, 0.36), Vector2(0.42, 0.64), Vector2(0.52, 0.82)], ink)
			_shape(ci, c, r, [Vector2(-0.1, 0.18), Vector2(-0.2, -0.04), Vector2(-0.2, -0.3), Vector2(-0.14, -0.44), Vector2(-0.24, -0.52), Vector2(-0.66, -0.6),
				Vector2(-0.28, -0.72), Vector2(-0.1, -0.8), Vector2(0.08, -0.74), Vector2(0.16, -0.52), Vector2(0.2, -0.2), Vector2(0.18, 0.18)], ink)
			ci.draw_circle(c + Vector2(0.0, -0.84) * r, r * 0.16, ink)
			ci.draw_circle(c + Vector2(-0.22, -0.64) * r, r * 0.06, UiKit.RED)
			_line(ci, c, r, [Vector2(-0.18, -0.32), Vector2(-0.38, -0.26)], ink, w)
			_line(ci, c, r, [Vector2(0.18, 0.1), Vector2(0.42, 0.0), Vector2(0.58, -0.22), Vector2(0.52, -0.44), Vector2(0.36, -0.42)], ink, w * 1.5)
		_:
			ci.draw_circle(c, r * 0.4, ink)


static func _ellipse(ci: CanvasItem, c: Vector2, radii: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		pts.append(c + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	ci.draw_colored_polygon(pts, col)
## A filled shape of points in a -1..1 box, centred on `c`, `r` to the box's edge.
static func _shape(ci: CanvasItem, c: Vector2, r: float, pts: Array, col: Color) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(c + p * r)
	ci.draw_colored_polygon(out, col)
	return out


static func _line(ci: CanvasItem, c: Vector2, r: float, pts: Array, col: Color, width: float) -> void:
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(c + p * r)
	ci.draw_polyline(out, col, width, true)


## Points of a -1..1 box turned by `turn` and moved by `by`.
static func _moved(pts: Array, turn: float, by: Vector2) -> Array:
	var out := []
	for p: Vector2 in pts:
		out.append(p.rotated(turn) + by)
	return out
