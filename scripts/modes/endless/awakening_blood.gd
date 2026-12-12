extends RefCounted
## The wet edge of an Awakening. All dimensions are on a page 720 high.
## The two stains and the pendant bead share one small print. Stems change
## length independently of the beads, which keep their volume as they fall.
const Print := preload("res://scripts/modes/endless/picker_emblems.gd")
const SHEET := Vector2(400, 208)
const POOLS := [Rect2(0, 0, 352, 96), Rect2(0, 104, 352, 96)]
const BEAD := Rect2(360, 0, 40, 64)

# From each outside corner: place, start drawing, reach, bead radius,
# bend in the run, drawing of release (-1 stays attached until the tear).
const FALLS := [
	[[19, 1, 107, 6, 3, 17], [55, 0, 210, 12, -6, 20], [76, 5, 76, 4, -2, -1],
	 [126, 4, 117, 8, 6, 15], [170, 2, 60, 4, 3, 24], [227, 7, 86, 6, -4, -1],
	 [279, 8, 24, 3, 3, -1]],
	[[12, 0, 75, 4, 1, -1], [41, 5, 173, 9, 6, 16], [90, 2, 106, 6, -5, 21],
	 [109, 4, 66, 3, 4, -1], [150, 1, 188, 11, -7, 22], [177, 6, 85, 5, -3, 14],
	 [249, 4, 42, 4, 5, 20], [281, 7, 41, 3, -2, -1]],
]

static func cut(px: float) -> Image:
	var paths := """
<g fill="{red}">
<path d="M-3 -1H336 Q313 6 298 11 L310 8 Q291 22 266 15 C243 9 250 26 232 24 C205 21 216 15 194 19 Q178 23 173 31 Q165 14 146 24 Q134 28 126 41 C114 28 104 17 89 29 Q78 33 76 41 Q71 37 67 44 L57 66 Q52 72 49 51 C44 28 27 26 19 47 C13 46 12 37 8 44 Q3 54 0 70Z"/>
<path d="M175 5 Q216 3 232 8 L246 5 Q232 22 202 12Z M255 21 Q273 25 280 19 Q276 27 255 21Z M309 13 L334 6 L320 12Z"/>
<path d="M-2 103H351 L322 111 Q284 112 277 129 Q267 119 253 129 C232 141 233 112 211 122 L194 127 Q183 132 177 147 Q171 126 159 154 L148 175 Q135 138 122 131 Q111 130 109 141 L103 137 Q96 135 89 152 C80 121 58 128 53 141 L40 162 Q35 135 24 133 Q17 132 12 156 Q6 140 -2 142Z"/>
<path d="M192 135 L215 124 L207 132Z M297 120 Q308 115 320 116 L303 119 L292 125Z M70 142 Q73 137 77 147 Q73 143 70 146Z"/>
<path d="M66 54 Q72 45 77 48 L71 51Z M96 32 Q101 28 103 34 Q98 36 96 32Z M109 37 L114 39 L112 42Z M193 24 Q200 21 213 27 Q199 24 193 28Z M218 34 L220 31 L223 32 L221 34Z M260 28 L267 29 L266 31Z M80 145 Q85 148 87 154 L82 150Z M113 144 Q113 139 118 140 L116 145Z M123 151 L126 153 L124 155Z M186 140 Q189 137 193 139 L189 140 L186 144Z M211 137 L219 132 L217 136Z M265 134 L270 135 L267 137Z M47 158 L55 149 L49 159Z"/>
<!-- The bead swells low. The stem joins it at its neck. -->
<path d="M379 3 Q381 15 388 26 C403 48 390 60 378 59 C363 58 359 43 370 28 C375 21 379 7 379 3Z"/>
</g>
<g fill="{ink}">
<path d="M3 19 Q10 55 18 19 Q7 35 3 19Z M18 14 Q32 27 46 13 L39 22 Q47 23 52 42 Q33 20 18 30Z M55 18 Q59 40 56 49 Q66 33 55 18Z M82 15 L99 20 L85 20Z M133 18 Q158 10 178 16 Q163 16 160 19Z M199 11 L226 17 L211 17Z"/>
<path d="M4 123 Q14 136 30 117 Q18 130 14 137Z M52 116 Q40 126 43 143 Q45 131 57 128 L48 127Z M95 121 L103 128 L101 125 L112 123Z M142 123 Q160 126 150 151 L151 138 L147 143Z M168 121 L182 122 L173 125Z M209 119 L228 120 L220 124Z"/>
<path d="M386 30 Q401 54 377 56 Q389 51 388 43 L385 47 Q390 39 386 30Z"/>
</g>
<g fill="{bone}">
<path d="M4 33 Q6 22 11 19 L7 25Z M32 26 Q43 24 47 37 Q43 30 32 26Z M51 23 L53 32 L50 29Z M67 32 Q71 17 84 19 Q75 20 67 32Z M111 19 Q120 22 122 30 L117 24Z M217 16 L231 19 L223 19Z"/>
<path d="M24 128 Q30 124 35 139 L29 131Z M50 132 L60 126 L55 131Z M77 127 Q84 127 87 139 L82 132Z M128 122 Q142 122 144 149 L139 133 L135 128Z M165 132 L173 128 L168 132Z M239 122 L249 124 L245 126Z"/>
<path d="M367 43 Q367 33 376 27 L372 36 L371 34Z M367 46 L370 44 L369 50Z"/>
</g>"""
	paths = paths.replace("{red}", Woodcut.RED).replace("{ink}", Woodcut.INK).replace("{bone}", Woodcut.BONE)
	return Print.image(Print.svg(Rect2(Vector2.ZERO, SHEET), paths), clampf(px * 1.5, 1.5, 3.0))


static func draw(page: Control, sheet: Texture2D, view: Vector2, frame: int) -> void:
	var k := minf(view.y / 720.0, view.x / 1280.0)
	var ratio := sheet.get_size() / SHEET
	for side in 2:
		var age := frame - side * 2
		if age < 0:
			continue
		var anchor := Vector2(0 if side == 0 else view.x, 0)
		var sense := 1.0 if side == 0 else -1.0
		page.draw_set_transform(anchor, 0, Vector2(sense * k, k))
		# The dark edge covers the stems' roots. The upper pool itself
		# rolls over the torn rule in four uneven steps.
		for spec: Array in FALLS[side]:
			var n := age - int(spec[1])
			if n >= 0:
				_run(page, sheet, ratio, spec, n, sense)
		var box: Rect2 = POOLS[side]
		var depth: float = [0.14, 0.30, 0.62, 0.88, 1.0][mini(4, age)]
		page.draw_texture_rect_region(sheet, Rect2(-1, -2, box.size.x, box.size.y * depth), Rect2(box.position * ratio, box.size * ratio))
	page.draw_set_transform(Vector2.ZERO)


static func _run(page: Control, sheet: Texture2D, ratio: Vector2, spec: Array, n: int, sense: float) -> void:
	var x: float = spec[0]
	var reach: float = spec[2]
	var r: float = spec[3]
	var bend: float = spec[4]
	var release: int = spec[5]
	var duration := release if release > 0 else 21
	var u := clampf(float(n + 1) / duration, 0.0, 1.0)
	# Beads gather, catch on the page, then stretch quickly before the neck parts.
	var y := 10.0 + reach * (0.28 * smoothstep(0.0, 0.34, u) + 0.55 * smoothstep(0.22, 1.0, u) + 0.17 * pow(u, 7.0))
	var tip := Vector2(x + bend * smoothstep(0.05, 0.67, u), y)
	var free := release > 0 and n >= release
	var fall := float(n - release)
	var neck := 0.52 - 0.39 * smoothstep(0.72, 1.0, u) if release > 0 else 0.46
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var end := tip
	if free:
		end.y -= r * (1.4 + 0.85 * minf(fall, 2.0))
		neck = 0.17
	for step in 13:
		var t := step / 12.0
		var centre := Vector2(lerpf(x, end.x, smoothstep(0.02, 0.70, t)) + bend * sin(t * TAU) * 0.33, t * end.y)
		var width := r * (neck + 1.7 * pow(1.0 - t, 5) + 0.10 * sin(t * 9.0 + x))
		left.append(centre - Vector2(width, 0))
		right.append(centre + Vector2(width, 0))
	var stem := left.duplicate()
	for i in range(12, -1, -1):
		stem.append(right[i])
	page.draw_colored_polygon(stem, Woodcut.RED_COLOR)
	if r >= 6.0 and end.y > 44.0:
		# The wet side always faces the light, even on the opposite margin.
		var edge := left if sense == 1.0 else right
		var off := Vector2(sense * minf(1.9, r * neck * 0.7), 0.0)
		page.draw_colored_polygon(PackedVector2Array([edge[3], edge[4] + off, edge[5] + off * 0.46, edge[6], edge[5], edge[4]]), Woodcut.BONE_COLOR)
	if not free:
		_drop(page, sheet, ratio, tip, r * minf(1.0, u * 4.0), 0.75 + 0.56 * u, sense)
	else:
		_drop(page, sheet, ratio, end, r * 0.42, 0.82, sense)
		tip.y += r * 1.35 + 5.0 * fall + 5.6 * fall * fall
		_drop(page, sheet, ratio, tip, r * 0.93, 1.18 - minf(0.48, fall * 0.12), sense)
		if r >= 6.0 and fall >= 1.0:
			_drop(page, sheet, ratio, end + Vector2(-1.0, 6.0 + 4.6 * fall * fall), r * 0.31, 1.0, sense)


static func _drop(page: Control, sheet: Texture2D, ratio: Vector2, tip: Vector2, r: float, length: float, sense: float) -> void:
	if tip.y > 760.0:
		return
	var unit := Vector2(r / 16.0, r * length / 16.0)
	var dest := Rect2(tip - Vector2(20, 40) * unit, BEAD.size * unit)
	if sense < 0.0:
		dest.size.x = -dest.size.x
	page.draw_texture_rect_region(sheet, dest, Rect2(BEAD.position * ratio, BEAD.size * ratio))
