extends RefCounted
## The Archangel, cut in pieces that lie flat to the page: X to the right, Y up
## it, Z out of it. Bare white robes inside black, six wings of black feathers cut
## with white, eyes in the wings, a wheel of eyes for a halo and a sword of light.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Cut := People.Set
const INK := People.INK
const BONE := People.BONE
const WHITE := People.WHITE
const FOE := People.FOE
const LIT := People.LIT
const GREY := People.GREY
const LINEN := People.LINEN
const TALL := 7.6               # metres, unscaled


## One long along Y. 0 a flight feather, 1 a covert, 2 a small one of the arm.
static func feather(kind: int) -> Cut:
	var s := Cut.new()
	var n := 13
	var half := [0.074, 0.125, 0.19][kind] as float
	var bend := [0.05, 0.02, 0.0][kind] as float
	var left := []
	var right := []
	var spine := []
	for k in n + 1:
		var t := k / float(n)
		var w := half * pow(sin(PI * clampf(t * 0.93 + 0.07, 0.0, 1.0)), 0.55) * (1.0 if t < 0.96 else 0.45)
		if t < 0.08:
			w *= 0.45
		# Where the vane has split.
		var notch := 0.62 if kind == 0 and k in [5, 9] else 1.0
		spine.append(Vector3(bend * sin(t * PI), t, 0))
		left.append(Vector3(bend * sin(t * PI) - w * notch, t - (0.02 if notch < 1.0 else 0.0), 0))
		right.append(Vector3(bend * sin(t * PI) + w * (1.0 if k != 7 or kind != 0 else 0.66), t, 0))
	var deep := Vector3(0, 0, 0.018)
	for k in n:
		var heart: Vector3 = (spine[k] as Vector3).lerp(spine[k + 1], 0.5)
		for f: float in [1.0, -1.0]:
			s.dark.quad(left[k], spine[k] + deep * f, spine[k + 1] + deep * f, left[k + 1], INK, heart - deep * f * 3.0)
			s.dark.quad(right[k], spine[k] + deep * f, spine[k + 1] + deep * f, right[k + 1], INK, heart - deep * f * 3.0)
	var up := Vector3(0, 0, 0.03)
	# The quill, and cuts along the vane that run out to points.
	for k in n - 1:
		var a: Vector3 = spine[k] + up
		var b: Vector3 = spine[k + 1] + up
		var w := lerpf(0.010, 0.002, k / float(n)) * (1.0 if kind == 0 else 1.7)
		s.pale.quad(a - Vector3(w, 0, 0), a + Vector3(w, 0, 0), b + Vector3(w, 0, 0), b - Vector3(w, 0, 0), WHITE, a - up * 9.0)
	var cuts := [6, 3, 2][kind] as int
	for k in cuts:
		var t := (k + 1.3) / (cuts + 1.6)
		var at: Vector3 = Vector3(bend * sin(t * PI), t, 0) + up
		var w := half * pow(sin(PI * clampf(t * 0.93 + 0.07, 0.0, 1.0)), 0.55)
		var thick := (0.011 if kind == 0 else 0.026) * (1.0 + 0.4 * (k % 2))
		# Only on one side does it catch the light.
		s.pale.tri(at + Vector3(0.014, -0.01, 0), at + Vector3(0.014, thick, 0), at + Vector3(w * 0.9, 0.055 + thick, 0), WHITE if kind != 1 else BONE, at - up * 9.0)
		if k % 3 == 0:
			s.pale.tri(at + Vector3(-0.014, -0.01, 0), at + Vector3(-0.014, thick, 0), at + Vector3(-w * 0.75, 0.05 + thick, 0), BONE, at - up * 9.0)
	if kind == 0:
		# White at the tip.
		var tip: Vector3 = spine[n]
		s.pale.tri(tip + up + Vector3(-half * 0.40, -0.10, 0), tip + up + Vector3(half * 0.45, -0.07, 0), tip + up + Vector3(0, -0.012, 0), WHITE, tip - up * 9.0)
		s.pale.tri(tip + up * 1.2 + Vector3(-half * 0.2, -0.20, 0), tip + up * 1.2 + Vector3(half * 0.55, -0.17, 0), tip + up * 1.2 + Vector3(half * 0.1, -0.11, 0), LIT, tip - up * 9.0)
	return s


## The folded bone and muscle along a wing's leading edge. Overlapping the
## next joint leaves a continuous ink silhouette underneath the separate vanes.
static func pinion() -> Cut:
	var s := Cut.new()
	var tips := [Vector2(-0.08, 0.0), Vector2(0.10, 0.55), Vector2(0.37, 0.74), Vector2(0.72, 0.51), Vector2(1.0, 0.06), Vector2(0.89, -0.46), Vector2(0.55, -0.83), Vector2(0.21, -0.61)]
	var heart := Vector3(0.40, 0.0, 0.036)
	for i in tips.size():
		var a: Vector2 = tips[i]
		var b: Vector2 = tips[(i + 1) % tips.size()]
		s.dark.tri(Vector3(a.x, a.y, 0), heart, Vector3(b.x, b.y, 0), INK, heart - Vector3.BACK)
	for i in 4:
		var x := 0.14 + i * 0.16
		s.pale.tri(Vector3(x, 0.25, 0.05), Vector3(x + 0.08, 0.41, 0.05), Vector3(x + 0.17, 0.38, 0.05), BONE, Vector3.FORWARD)
	return s


## An eye among the feathers; `open` 0 shut, 1 looking, 2 burning.
static func eye(open: int) -> Cut:
	var s := Cut.new()
	var tall := [0.07, 0.36, 0.44][open] as float
	var top := []
	var low := []
	for k in 9:
		var x := lerpf(-1.0, 1.0, k / 8.0)
		var y := (1.0 - x * x) * tall
		top.append(Vector3(x, y, 0))
		low.append(Vector3(x, -y * 0.85, 0))
	for k in 8:
		for f: float in [1.0, -1.0]:
			s.dark.quad(top[k] * 1.16, top[k + 1] * 1.16, low[k + 1] * 1.16, low[k] * 1.16, INK, Vector3(0, 0, -f))
		if open:
			s.pale.quad(top[k] + Vector3(0, 0, 0.04), top[k + 1] + Vector3(0, 0, 0.04), low[k + 1] + Vector3(0, 0, 0.04), low[k] + Vector3(0, 0, 0.04), WHITE, Vector3(0, 0, -1))
	if open:
		var r := 0.30
		for k in 12:
			var a := TAU * k / 12
			var b := TAU * (k + 1) / 12
			s.pale.tri(Vector3(0, 0, 0.08), Vector3(cos(a) * r, sin(a) * r, 0.08), Vector3(cos(b) * r, sin(b) * r, 0.08), LIT if open == 2 else FOE, Vector3(0, 0, -1))
			s.dark.tri(Vector3(0, 0, 0.12), Vector3(cos(a) * r * 0.5, sin(a) * r * 0.5, 0.12), Vector3(cos(b) * r * 0.5, sin(b) * r * 0.5, 0.12), INK, Vector3(0, 0, -1))
		# Lashes, as rays.
		for k in 7:
			var x := lerpf(-0.8, 0.8, k / 6.0)
			var y := (1.0 - x * x) * tall
			s.pale.tri(Vector3(x - 0.06, y * 1.15 + 0.06, 0.02), Vector3(x + 0.06, y * 1.15 + 0.06, 0.02), Vector3(x * 1.3, y * 1.2 + 0.36 + (0.2 if open == 2 else 0.0), 0.02), WHITE if open == 2 else BONE, Vector3(0, 0, -1))
	else:
		for k in 7:
			var x := lerpf(-0.8, 0.8, k / 6.0)
			s.pale.tri(Vector3(x - 0.05, -0.1, 0.02), Vector3(x + 0.05, -0.1, 0.02), Vector3(x * 1.1, -0.36, 0.02), BONE, Vector3(0, 0, -1))
	return s


## The wheel behind its head: two rims, spokes of light, and eyes all round it.
static func halo() -> Cut:
	var s := Cut.new()
	_hoop(s, 1.0, 0.10, INK)
	_hoop(s, 0.70, 0.07, INK)
	for k in 24:
		var a := TAU * k / 24
		var d := Vector3(cos(a), sin(a), 0)
		var w := Vector3(-sin(a), cos(a), 0)
		var long := 1.62 if k % 2 == 0 else 1.32
		s.pale.tri(d * 1.10 - w * 0.06, d * 1.10 + w * 0.06, d * long, WHITE if k % 2 == 0 else LIT, Vector3(0, 0, -1))
		s.pale.tri(d * 0.90 - w * 0.03, d * 0.90 + w * 0.03, d * 0.74, BONE, Vector3(0, 0, -1))
		if k % 3 == 0:
			_little_eye(s, d * 0.85, d, 0.115)
	for k in 12:
		var a := TAU * (k + 0.5) / 12
		var d := Vector3(cos(a), sin(a), 0)
		var w := Vector3(-sin(a), cos(a), 0) * 0.022
		s.pale.quad(d * 0.66 - w, d * 0.66 + w, d * 0.30 + w * 0.4, d * 0.30 - w * 0.4, WHITE, Vector3(0, 0, -1))
	return s


static func _hoop(s: Cut, r: float, w: float, ink: Color) -> void:
	for k in 48:
		var a := TAU * k / 48
		var b := TAU * (k + 1) / 48
		var da := Vector3(cos(a), sin(a), 0)
		var db := Vector3(cos(b), sin(b), 0)
		for f: float in [1.0, -1.0]:
			s.dark.quad(da * (r - w), da * (r + w), db * (r + w), db * (r - w), ink, Vector3(0, 0, -f))
		if k % 2 == 0:
			s.pale.tri(da * (r - w * 0.5) + Vector3(0, 0, 0.02), da * (r + w * 0.5) + Vector3(0, 0, 0.02), db * r + Vector3(0, 0, 0.02), BONE, Vector3(0, 0, -1))


static func _little_eye(s: Cut, at: Vector3, out: Vector3, r: float) -> void:
	var w := Vector3(-out.y, out.x, 0)
	var z := Vector3(0, 0, 0.05)
	for f: float in [-1.0, 1.0]:
		s.pale.tri(at - w * r * 1.5 + z, at + w * r * 1.5 + z, at + out * r * f * 0.95 + z, WHITE, at - z * 9.0)
	for k in 8:
		var a := TAU * k / 8
		var b := TAU * (k + 1) / 8
		s.dark.tri(at + z * 1.6, at + (w * cos(a) + out * sin(a)) * r * 0.52 + z * 1.6, at + (w * cos(b) + out * sin(b)) * r * 0.52 + z * 1.6, INK, at - z * 9.0)


## Half of the wheel, after it has broken. `side` -1 or 1.
static func halo_half(side: float) -> Cut:
	var whole := halo()
	var s := Cut.new()
	for part: Array in [[whole.dark, s.dark], [whole.pale, s.pale]]:
		var from: RefCounted = part[0]
		for i in range(0, from.points.size(), 3):
			var c: Vector3 = (from.points[i] + from.points[i + 1] + from.points[i + 2]) / 3.0
			if (c.x + 0.16 * sin(c.y * 9.0)) * side > 0.0:
				for k in 3:
					part[1].points.append(from.points[i + k])
					part[1].colors.append(from.colors[i + k])
	return s


## Along Y from the grip at the origin, `drawn` of two drawings of its flames.
static func sword(drawn: int) -> Cut:
	var s := Cut.new()
	var n := 15
	var left := []
	var right := []
	for k in n + 1:
		var t := k / float(n)
		var w := lerpf(0.30, 0.17, t) if t < 0.9 else 0.17 * (1.0 - t) / 0.1
		var flame := 0.11 * sin(t * 23.0 + drawn * PI) * (1.0 - t * 0.5)
		left.append(Vector3(-w + flame * 0.5, 0.9 + t * 8.6, 0))
		right.append(Vector3(w + flame * 0.5, 0.9 + t * 8.6, 0))
	var up := Vector3(0, 0, 0.12)
	for k in n:
		var mid: Vector3 = (left[k] + right[k]) * 0.5
		var mid2: Vector3 = (left[k + 1] + right[k + 1]) * 0.5
		var edge := Vector3(0.13, 0, 0)
		# A black bevel keeps the white blade visible across paper and rooftops.
		s.dark.quad(left[k] - edge, right[k] + edge, right[k + 1] + edge * 0.7, left[k + 1] - edge * 0.7, INK, mid - up)

		for f: float in [1.0, -1.0]:
			s.pale.quad(left[k], mid + up * f, mid2 + up * f, left[k + 1], WHITE, mid - up * f * 6.0)
			s.pale.quad(right[k], mid + up * f, mid2 + up * f, right[k + 1], WHITE, mid - up * f * 6.0)
		if k < n - 2:
			s.pale.quad(mid + up * 1.4 - Vector3(0.045, 0, 0), mid + up * 1.4 + Vector3(0.045, 0, 0), mid2 + up * 1.4 + Vector3(0.04, 0, 0), mid2 + up * 1.4 - Vector3(0.04, 0, 0), FOE, mid - up * 6.0)
		if (k + drawn) % 2 == 0 and k < n - 1:
			# Tongues off its edges.
			s.pale.tri(left[k], left[k + 1], (left[k] as Vector3) + Vector3(-0.34, 0.75, 0), LIT, mid - up * 6.0)
			s.pale.tri(right[k], right[k + 1], (right[k] as Vector3) + Vector3(0.34, 0.75, 0), LIT, mid - up * 6.0)
	s.dark.tube([Vector3(0, -0.75, 0), Vector3(0, 0.85, 0)], [0.10, 0.11], INK, 7)
	s.pale.tube([Vector3(-0.85, 0.95, 0), Vector3(0, 0.82, 0), Vector3(0.85, 0.95, 0)], [0.05, 0.15, 0.05], BONE, 6)
	s.pale.gem(Vector3(0, -0.85, 0), Vector3.BACK, 0.2, LIT)
	return s


## pose: lean (radians to the right), bow (forward: the head comes down and out of
## the page), arms as hands from the shoulder, kneel, flare (the hem in the wind).
static func body(pose: Dictionary) -> Cut:
	var s := Cut.new()
	var lean: float = pose.get("lean", 0.0)
	var bow: float = pose.get("bow", 0.0)
	var kneel: float = pose.get("kneel", 0.0)
	var flare: float = pose.get("flare", 0.0)
	var rows := []
	# Feet that do not touch the ground, then the long robe, girt high.
	for row: Array in [[-0.9, 0.30], [-0.3, 0.74], [0.4, 0.94], [1.2, 0.96], [2.2, 0.86], [3.2, 0.70], [4.1, 0.56], [4.55, 0.60], [5.0, 0.76], [5.45, 0.82], [5.75, 0.62], [5.95, 0.24]]:
		var h: float = row[0]
		var t := clampf(h / 5.8, 0.0, 1.0)
		var low := 1.0 - smoothstep(0.0, 4.0, h)
		var y := h * (1.0 - 0.36 * kneel) - bow * t * t * 0.9 + (0.55 * kneel if h < 0.0 else 0.0)
		var at := Vector3(lean * t * t * 2.2 - flare * low * 0.9, y, 0.2 + bow * t * t * 1.6)
		var r: float = row[1] * (1.0 + 0.5 * kneel * low)
		var ring := []
		for k in 28:
			var a := TAU * k / 28
			var wave := cos(a * 7.0 + 0.6) * 0.6 + 0.4 * cos(a * 3.0 + h)
			var rr := r * (1.0 + 0.20 * low * wave)
			var p := at + Vector3(cos(a) * rr, 0.16 * wave * low, sin(a) * rr * 0.62)
			if h < -0.8:
				# The hem, blown to points.
				p.y -= 0.55 * float(k % 4 == 0) - 0.22 * float(k % 4 == 2)
				p.x -= flare * 0.5
			ring.append(p)
		rows.append([ring, at])
	for i in rows.size() - 1:
		var heart: Vector3 = (rows[i][1] as Vector3).lerp(rows[i + 1][1], 0.5)
		for k in 28:
			var n := (k + 1) % 28
			s.pale.quad(rows[i][0][k], rows[i + 1][0][k], rows[i + 1][0][n], rows[i][0][n], WHITE, heart)
	# Folds, cut long.
	for k in 28:
		if k % 2 == 1 or k > 14:
			continue
		var start: int = [0, 1, 0, 2, 1, 0, 2, 0][k / 2]
		var stop: int = [4, 6, 5, 6, 6, 5, 6, 4][k / 2]
		var last: Array = []
		for i in range(start, stop + 1):
			var t := (i - start) / float(stop - start)
			var w := 0.11 * sin(PI * clampf(t * 0.9 + 0.1, 0.0, 1.0)) * (1.2 if k % 4 == 0 else 0.7)
			var c: Vector3 = rows[i][0][k]
			var out: Vector3 = (c - (rows[i][1] as Vector3)).normalized() * 0.05
			var now := [c + out - Vector3(w, 0, 0), c + out + Vector3(w, 0, 0)]
			if last.size():
				s.dark.quad(last[0], last[1], now[1], now[0], INK if k % 4 == 0 else FOE, c - out * 30.0)
			last = now
	# A long, inked orphrey hangs from the girdle. Its forked ends make the
	# white robe read against a roof even when the wings have shut about it.
	for i in 6:
		var low: Vector3 = rows[i][0][7] + Vector3.BACK * 0.045
		var high: Vector3 = rows[i + 1][0][7] + Vector3.BACK * 0.045
		var width := lerpf(0.28, 0.18, i / 5.0)
		var left := Vector3.RIGHT * width
		s.dark.quad(low - left, low + left, high + left, high - left, FOE if i % 3 else INK, low + Vector3.FORWARD)
		var mid := low.lerp(high, 0.42) + Vector3.BACK * 0.018
		s.pale.tri(mid - left * 0.74, mid + left * 0.72, mid + Vector3.UP * 0.19, BONE, low + Vector3.FORWARD)
	# The girdle, crossed on its breast.
	var waist: Vector3 = rows[6][1]
	var ring_path := []
	for k in 13:
		var a := TAU * k / 12
		ring_path.append(waist + Vector3(cos(a) * 0.60, 0, sin(a) * 0.40))
	s.dark.tube(ring_path, People._same(0.10, 13), INK, 5)
	var chest: Vector3 = rows[9][1]
	for f: float in [-1.0, 1.0]:
		s.dark.quad(waist + Vector3(f * 0.42, 0.05, 0.40), waist + Vector3(f * 0.56, 0.05, 0.36), chest + Vector3(-f * 0.46, 0.15, 0.50), chest + Vector3(-f * 0.62, 0.10, 0.44), INK, waist - Vector3(0, 0, 4))
	# What burns in it.
	var heart_at := waist.lerp(chest, 0.62) + Vector3(0, 0, 0.62)
	for k in 10:
		var a := TAU * k / 10
		var d := Vector3(cos(a), sin(a), 0)
		var w := Vector3(-sin(a), cos(a), 0) * 0.055
		s.pale.tri(heart_at + d * 0.12 - w, heart_at + d * 0.12 + w, heart_at + d * (0.50 if k % 2 else 0.36), LIT, heart_at - Vector3(0, 0, 3))
	s.dark.gem(heart_at, Vector3.BACK, 0.17, INK)
	var neck: Vector3 = rows[11][1]
	var head := neck + Vector3(lean * 0.5, 0.52 - bow * 0.35, 0.18 + bow * 0.45)
	var head_starts := [s.dark.points.size(), s.pale.points.size()]
	_head(s, neck, head)
	for k in 2:
		var block: RefCounted = [s.dark, s.pale][k]
		for i in range(head_starts[k], block.points.size()):
			block.points[i] = neck + (block.points[i] - neck) * Vector3(1.40, 1.22, 1.20)
	for f: float in [-1.0, 1.0]:
		var to: Vector3 = pose.get("left" if f > 0.0 else "right", Vector3(f * 0.2, -1.3, 0.5))
		var from := chest + Vector3(f * 0.78, 0.12, 0.05)
		var hand := from + to
		var bend: Vector3 = pose.get("bend", Vector3(f * 0.35, -0.35, 0.1) if to.length() < 1.9 else Vector3(0, -0.16, 0.1))
		var elbow := (from + hand) * 0.5 + bend
		var along := (hand - elbow).normalized()
		s.pale.tube([from + Vector3(0, 0.1, 0), elbow, hand - along * 0.2], [0.30, 0.24, 0.30], WHITE, 8)
		# The sleeve hangs open from the wrist.
		var droop := hand - along * 0.25
		s.pale.tri(droop, elbow, droop + Vector3(0, -1.15, 0.0) - along * 0.4, WHITE, droop - Vector3(0, 0, 4))
		s.dark.tri(droop + Vector3(0, -0.1, 0.06), elbow.lerp(droop, 0.6) + Vector3(0, -0.12, 0.06), droop + Vector3(0, -0.95, 0.06) - along * 0.35, INK, droop - Vector3(0, 0, 4))
		s.dark.tube([hand - along * 0.22, hand - along * 0.10], [0.31, 0.31], INK, 8)
		s.pale.tube([hand - along * 0.12, hand + along * 0.22], [0.15, 0.12], WHITE, 6)
		for k in 4:
			# Long fingers.
			var spread := Vector3(along.y, -along.x, 0) * (k - 1.5) * 0.09
			s.pale.tube([hand + along * 0.18 + spread * 0.6, hand + along * 0.56 + spread * 1.7], [0.05, 0.015], WHITE, 4)
	for f: float in [-1.0, 1.0]:
		var foot: Vector3 = rows[0][1] + Vector3(f * 0.2, -0.35, 0.1)
		s.pale.tube([foot + Vector3(0, 0.5, 0), foot, foot + Vector3(f * 0.05, -0.55, 0.1)], [0.13, 0.12, 0.03], WHITE, 6)
	return s


## A long white face with no mouth, and more eyes than two.
static func _head(s: Cut, neck: Vector3, head: Vector3) -> void:
	s.pale.tube([neck - Vector3(0, 0.1, 0), head - Vector3(0, 0.36, 0)], [0.20, 0.17], WHITE, 8)
	s.pale.tube([head + Vector3(0, 0.62, -0.05), head + Vector3(0, 0.48, 0), head + Vector3(0, 0.1, 0.02), head - Vector3(0, 0.28, -0.02), head - Vector3(0, 0.56, -0.06)], [0.10, 0.36, 0.40, 0.30, 0.05], WHITE, 12)
	# Hair, as flames drawn back.
	for k in 11:
		var a := lerpf(-0.35, PI + 0.35, k / 10.0)
		var d := Vector3(cos(a), sin(a), 0)
		var w := Vector3(-sin(a), cos(a), 0) * 0.15
		var base := head + Vector3(0, 0.16, -0.1) + d * 0.34
		s.dark.tri(base - w, base + w, base + d * (0.62 if k % 2 else 0.42) + Vector3(0, 0.1, 0), INK, head + Vector3(0, 0, -4))
	var z := Vector3(0, 0, 0.42)
	for e: Array in [[0.15, 0.10, 0.11], [0.12, -0.12, 0.075], [0.17, 0.30, 0.07]]:
		for f: float in [-1.0, 1.0]:
			var at: Vector3 = head + Vector3(f * e[0], e[1], 0) + z
			var r: float = e[2]
			s.dark.tri(at + Vector3(-r * 1.3, 0, 0), at + Vector3(r * 1.3, 0, 0), at + Vector3(f * r * 0.2, r * 1.0, 0), INK, at - z * 9.0)
			s.dark.tri(at + Vector3(-r * 1.3, 0, 0), at + Vector3(r * 1.3, 0, 0), at + Vector3(0, -r * 0.8, 0), INK, at - z * 9.0)
			s.pale.gem(at + Vector3(0, 0, 0.02), Vector3.BACK, r * 0.45, LIT)
	# It has wept.
	for f: float in [-1.0, 1.0]:
		var at := head + Vector3(f * 0.16, -0.04, 0) + z * 0.98
		s.dark.tri(at + Vector3(-0.03, 0, 0), at + Vector3(0.03, 0, 0), at + Vector3(f * -0.02, -0.40, 0.02), FOE, at - z * 9.0)


const POSES := {
	"hover0": {"right": Vector3(0.45, -0.95, 0.75), "left": Vector3(-0.45, -0.95, 0.75), "flare": 0.10},
	"hover1": {"right": Vector3(0.45, -0.90, 0.75), "left": Vector3(-0.45, -0.90, 0.75), "flare": -0.10},
	"raise": {"right": Vector3(0.55, 1.50, 0.6), "left": Vector3(-0.95, 1.75, 0.6), "lean": 0.06, "flare": 0.3},
	"right": {"right": Vector3(-1.95, 0.25, 0.4), "left": Vector3(0.9, -0.95, 0.4), "lean": -0.20, "flare": -0.5},
	"left": {"right": Vector3(-0.9, -0.95, 0.4), "left": Vector3(1.95, 0.25, 0.4), "lean": 0.20, "flare": 0.5},
	"down": {"right": Vector3(0.45, -1.35, 0.95), "left": Vector3(-0.35, -1.25, 0.95), "bow": 0.28},
	"call": {"right": Vector3(-1.55, 1.15, 0.3), "left": Vector3(1.55, 1.15, 0.3), "flare": 0.0},
	"curse": {"right": Vector3(-1.2, -0.2, 0.9), "left": Vector3(0.5, 1.75, 0.3), "lean": 0.08, "flare": 0.2},
	"kneel0": {"right": Vector3(0.40, -0.75, 1.0), "left": Vector3(-0.40, -0.70, 1.0), "kneel": 1.0, "bow": 0.55},
	"kneel1": {"right": Vector3(0.40, -0.80, 1.0), "left": Vector3(-0.40, -0.75, 1.0), "kneel": 1.0, "bow": 0.68, "lean": 0.05},
	"struck0": {"right": Vector3(-1.5, 0.75, 0.2), "left": Vector3(1.35, 1.2, 0.2), "lean": -0.16, "bow": -0.12, "flare": 0.6},
	"struck1": {"right": Vector3(-1.25, 1.2, 0.2), "left": Vector3(1.5, 0.7, 0.2), "lean": 0.16, "bow": -0.12, "flare": -0.6},
	"die": {"right": Vector3(-1.75, 0.95, 0.1), "left": Vector3(1.75, 0.95, 0.1), "bow": -0.2, "flare": 0.0},
}


## Position of the grip in the baked drawing, in the same frame as the robe.
static func sword_hand(key: String) -> Vector3:
	var pose: Dictionary = POSES[key]
	var side := 1.0 if key == "left" else -1.0
	var t := 5.45 / 5.8
	var chest := Vector3(float(pose.get("lean", 0.0)) * t * t * 2.2, 5.45 - float(pose.get("bow", 0.0)) * t * t * 0.9, 0.2)
	return chest + Vector3(side * 0.78, 0.12, 0.05) + Vector3(pose["left" if side > 0 else "right"])


static func list() -> Dictionary:
	var sets := {"pinion": pinion(), "feather0": feather(0), "feather1": feather(1), "feather2": feather(2), "eye0": eye(0), "eye1": eye(1), "eye2": eye(2),
		"halo": halo(), "halo_l": halo_half(-1.0), "halo_r": halo_half(1.0), "sword0": sword(0), "sword1": sword(1)}
	for key: String in POSES:
		sets["angel_" + key] = body(POSES[key])
	return sets


const SLOTS := {"pinion": 18, "feather0": 96, "feather1": 92, "feather2": 42, "eye0": 24, "eye1": 24, "eye2": 24, "halo": 1, "halo_l": 1, "halo_r": 1, "sword0": 3, "sword1": 3}
