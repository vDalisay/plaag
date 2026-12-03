extends RefCounted
## The deep part of a breaker, carved once on a worker. Three layers of fur
## follow its turning back. The open space under its chin is unprinted street.
const INK := "#191512"
const PALE := "#fff1cf"
const FUR := "#63574b"
const RED := "#bc2520"

static func path(d: String, fill: String, rim := "", width := 0.0) -> String:
	var stroke := ' stroke="%s" stroke-width="%.2f" stroke-linejoin="round"' % [rim, width] if rim != "" else ""
	return '<path fill="%s"%s d="%s"/>' % [fill, stroke, d]


## A running rat, 28 units nose to rump. Its tail is longer than its body.
static func rat(pose: int, fur: String, pale: String) -> String:
	var tail := [
		"M-7 3 Q-17 8 -22 1 Q-26 -5 -31 -2 Q-25 -9 -20 -1 Q-16 4 -8 0Z",
		"M-6 2 Q-15 6 -21 0 Q-27 -7 -31 -3 Q-29 -10 -22 -5 Q-16 2 -7 0Z",
		"M-8 3 Q-19 6 -23 -3 Q-25 -9 -31 -7 Q-25 -12 -20 -4 Q-16 2 -8 0Z"]
	var legs := ["M-9 2L-15 9 -20 9 -15 7 -11 0Z M2 3L8 9 15 8 9 6 6 1Z",
		"M-8 2L-5 8 -13 8 -8 5 -10 1Z M3 2L6 8 12 9 9 6 8 2Z",
		"M-8 1L-14 6 -20 5 -16 4 -11 -1Z M4 2L12 5 17 2 12 3 6 -1Z"]
	var s := path(tail[pose], pale, INK, 0.75) + path(legs[pose], INK, pale, 0.8)
	s += path("M-12 3 Q-15 -1 -11 -5 L-12 -7 -9 -6 -9 -8 -6 -7 Q-1 -11 5 -6 L8 -4 Q6 -11 10 -11 Q14 -10 12 -5 L15 -3 20 1 17 3 12 3 9 5 Q6 7 0 5 L-4 5 -7 6 -7 4Z", fur, pale, 1.2)
	s += path("M-11 0Q-8 -6 -3 -6L-7 -3Z M-7 -1L0 -6 -3 -3Z M-3 -1L3 -5 1 -2Z M1 1L6 -3 5 -1Z M9 -8Q11 -10 11 -7L10 -5Z M15 2L20 1 17 3Z", pale)
	s += path("M11 -2L14 -3 16 -1 13 0Z", RED)
	return s


static func _print_rat(src: String, at: Vector2, angle: float, size: float) -> String:
	return '<g transform="translate(%.2f %.2f) rotate(%.1f) scale(%.3f)">%s</g>' % [at.x, at.y, angle, size, src]


## Each channel sweeps upward, turns over, then empties into the street.
static func stream(t: float, lane: float) -> Vector2:
	var bottom := Vector2(-4 + 39 * lane, 93 + 4 * lane)
	var crown := Vector2(45 + 9 * lane, 17 + 21 * lane)
	if t < 0.65:
		return bottom.bezier_interpolate(Vector2(17 + 30 * lane, 84), Vector2(21 + 15 * lane, 32 + 22 * lane), crown, t / 0.65)
	return crown.bezier_interpolate(Vector2(63, 3 + lane * 27), Vector2(82 - lane * 8, 8 + lane * 17), Vector2(91 - lane * 9, 33 + lane * 8), (t - 0.65) / 0.35)


static func breaker(pose: int, packed: bool) -> String:
	var cuts := PackedStringArray()
	var body := "M-9 95 Q9 87 16 68 Q21 54 27 37 L25 39 Q35 16 50 11 Q67 3 78 12 Q89 17 94 32 L90 30 88 38 81 30 Q68 27 59 40 Q49 55 59 69 Q69 82 85 85 Q99 88 108 78 L106 84 114 80 Q110 91 96 95 L100 96 Q87 100 73 97 L78 99 60 98 63 100 45 97 48 100 29 98 33 100 16 97 20 99 4 97 8 99 -5 98Z"
	cuts.append(path(body, INK, PALE, 1.45))
	cuts.append(path("M-5 95 Q10 91 20 75 Q25 68 33 48 Q23 81 11 91Z M17 96 Q31 88 36 69 Q42 47 49 43 Q40 58 38 73 Q33 88 17 96Z M39 96 Q49 84 48 68 Q53 82 46 92Z M54 89 Q68 94 81 92 Q69 99 54 89Z M61 73 Q78 89 101 86 Q83 96 61 73Z", PALE))
	if packed:
		# Two low ranks show the extra mouths at street width. Leave the long
		# pale cut up the hollow side all in one piece.
		for row in 2:
			for i in 12:
				var u := (i + 0.3 + row * 0.46) / 12.0
				var toe := Vector2(17 + 81 * u, 95 - 6 * row - 3 * sin(PI * u))
				cuts.append(_print_rat(rat((pose + i) % 3, INK, "#bcad91"), toe, -13 + 19 * sin(u * TAU), 0.24 + 0.035 * row))
	var sprigs := [
		[35, 25, -54, 0.73], [48, 16, -24, 0.83], [63, 12, 4, 0.8],
		[76, 15, 23, 0.83], [82, 20, 43, 0.67], [87, 28, 57, 0.7]]
	var whip := path("M-10 4 Q-4 -1 0 -7 Q6 -17 14 -14 Q20 -12 18 -5 Q16 -13 11 -10 Q6 -7 4 0 Q1 5 -10 4Z M0 4 Q6 0 11 -4 Q17 -8 22 -2 Q17 -5 13 0 Q8 6 0 7Z", PALE, INK, 1.0)
	for sprig: Array in sprigs:
		var turn: float = sprig[2] + 8.0 * sin(pose * TAU / 3.0 + sprig[0])
		cuts.append(_print_rat(whip, Vector2(sprig[0], sprig[1]), turn, sprig[3]))
	# Uneven ribbons of backs. White nicks cross; their eyes stay apart.
	for row in 4:
		var lane := row / 3.0
		var count := (12 if packed else 8) - row
		for i in count:
			var t := clampf((i + 0.28 + 0.2 * sin(i * 3.0 + row) + 0.12 * sin(pose * TAU / 3.0 + i)) / count, 0.0, 0.99)
			var at := stream(t, lane)
			var angle := rad_to_deg((stream(t + 0.009, lane) - at).angle())
			var scale := (0.31 + 0.056 * row) * (1.0 + 0.23 * sin(i * 9.0 + row))
			cuts.append(_print_rat(rat((i + row + pose) % 3, FUR if row == 0 else INK, PALE), at, angle, scale))
	# Three unmistakable profiles: the great rat on the lip, and two in the toe.
	cuts.append(_print_rat(rat(pose, INK, PALE), Vector2(81, 23 + pose), 29 + 4 * pose, 0.81))
	cuts.append(_print_rat(rat(0, INK, PALE), Vector2(74, 88), 15, 0.58))
	cuts.append(_print_rat(rat(2, INK, PALE), Vector2(96, 89), -18, 0.54))
	return "".join(cuts)

