## Health as a rat king: rats bound by their knotted tails round the figure. Each is a
## share of the whole and dies through six drawings (gashed, gashed deep, limp, gnawed
## open, half bones, bones); a blow takes it from the one nearest to whoever struck.
## A greater maximum ties in more and bigger rats, never more than seven.
extends "res://scripts/ui/hud_health.gd"

const MID := Vector2(128, 128)
const RING := 44.0
const STEPS := 6
const BOUND := [3, 6, 12, 26]   # up to this much health: three rats, four, five, six

var _life: Array[float] = []    # of every rat, 0 to 1
var _hit := -1


func _init() -> void:
	super()
	cut = Parts.KNOT
	size_of = 0.74
	box = Vector2(264, 256)
	origin = Vector2(-18, -14)
	middle = MID
	reach = Vector2(96, 96)


func _count() -> int:
	var n := 3
	for most: int in BOUND:
		n += int(max_health > most + 0.01)
	return n


func _sized() -> void:
	if _life.size() != _count() and _shown >= 0.0:
		_deal()


## Shares what there is out again: whole rats first.
func _deal() -> void:
	_life.clear()
	_hit = -1
	var n := _count()
	var left := share() * n
	for i in n:
		_life.append(0.0)
	for i in n:
		var k := i * 2 % n if n % 2 else i
		_life[k] = clampf(left, 0.0, 1.0)
		left -= _life[k]


func _moved(by: float) -> void:
	if _life.size() != _count():
		_deal()
		return
	var total := 0.0
	for l in _life:
		total += l
	var owed := share() * _count() - total
	while owed < -0.0005:
		var k := _nearest()
		if k < 0:
			break
		var took := minf(_life[k], -owed)
		if by < 0.0:
			fling("chip" if _life[k] < 0.5 else "drop", _head(k, 0.5), 1.0, k)
		_life[k] -= took
		if _life[k] < 0.0005:
			_life[k] = 0.0
		owed += took
		_hit = k
	while owed > 0.0005:
		# The one begun is finished first; then the last to die.
		var k := -1
		for i in _life.size():
			if _life[i] < 0.9995 and (k < 0 or _life[i] > _life[k] + 0.0005 or (i == _hit and _life[i] > _life[k] - 0.0005)):
				k = i
		if k < 0:
			break
		var gave := minf(1.0 - _life[k], owed)
		_life[k] += gave
		owed -= gave


## The living rat nearest to whoever struck; from nowhere, the one already hurt.
func _nearest() -> int:
	var best := -1
	var close := -INF
	var king: Array = Parts.KINGS[_count()]
	for i in _life.size():
		if _life[i] <= 0.0005:
			continue
		var way := Vector2.from_angle(deg_to_rad(king[i][0]))
		var near := way.dot(_from) if _from != Vector2.ZERO else 0.01 * i - _life[i]
		if near > close:
			close = near
			best = i
	return best


func _head(i: int, along := 1.0) -> Vector2:
	var r: Array = Parts.KINGS[_count()][i]
	return MID + Vector2.from_angle(deg_to_rad(r[0])) * (RING + 20.0 + 70.0 * float(r[1]) * along)


func _threw(points: float) -> void:
	var k := _nearest()
	if k >= 0:
		for i in 2 + mini(2, ceili(points)):
			fling("drop", _head(k, 0.3 + 0.2 * i), 0.7 + 0.25 * i, 10 + i)


func _pose() -> void:
	var n := _count()
	if _life.size() != n:
		_deal()
	var king: Array = Parts.KINGS[n]
	var still := calm()
	var beat := _beat()
	var placed := []
	for i in n:
		var r: Array = king[i]
		var life := _life[i]
		var worn := 0 if life > 0.999 else (STEPS if life <= 0.0005 else clampi(ceili((1.0 - life) * STEPS - 0.01), 1, STEPS - 1))
		var pull := 0.0
		var turn := 0.0
		var pose := 0
		if not still and worn < 3:
			# Each strains in its own time, and all of them at a blow or a bite.
			var f := (_frame + i * 17) % (19 + 3 * i)
			if f < 12:
				pose = int(f in [2, 3, 6, 7, 10, 11])
				pull = [0.0, 2.6, 4.0, 2.0, 0.0, 2.6, 4.0, 2.0, 0.0, 2.0, 3.0, 1.0][f]
				turn = [0.0, 0.0, 0.0, 2.5, 2.5, -2.0, 0.0, 2.5, 0.0, 0.0, -2.0, 0.0][f]
			if beat < 4:
				pose = (beat + i) % 2
				pull = [-4.0, 7.0, 3.0, 1.0][beat]
				turn = (9.0 if i % 2 else -9.0) * float([1.0, -0.6, 0.3, 0.0][beat])
			elif _snap < 3.0 / FPS:
				pose = 1
				pull = 6.0
		elif not still and i == _hit and beat < 4:
			turn = [14.0, -9.0, 5.0, -2.0][beat]
		var way := Vector2.from_angle(deg_to_rad(r[0]))
		var s: float = float(r[1]) * (1.0 if worn < 3 else 0.96)
		var at: Vector2 = MID + way * (RING + 6.0 + 34.0 * float(r[5]) + pull)
		placed.append(["%s%d_%d" % [r[2], pose, worn], at, float(r[0]) + float(r[4]) + turn, Vector2(s * 0.90, s * 1.14 * float(r[3]))])
	for p: Array in placed:
		put("tail", Vector2.ZERO, p[1], p[2], p[3])
	# The dead lie under the living.
	for dead: bool in [true, false]:
		for i in n:
			if (_life[i] < 0.5) == dead:
				put(placed[i][0], Vector2.ZERO, placed[i][1], placed[i][2], placed[i][3])
	for i in Parts.LOOSE.size():
		var l: Array = Parts.LOOSE[i]
		var name: String = l[1]
		if not still and (_frame + i * 23) % 41 in [3, 4, 7, 8]:
			name = "tip1" if name == "tip0" else "tip0"
		put(name, Vector2.ZERO, MID + Vector2.from_angle(deg_to_rad(l[0])) * (RING + 8.0), l[0], Vector2(l[3], float(l[2]) * float(l[3])))
	put("disc")
	put("ring", MID, Vector2.ZERO, (3.0 if beat == 1 else -2.0) if not still and beat in [1, 2] else 0.0)


func _figure(at: Vector2, s: float) -> void:
	var mid := at + MID * s
	_digits(_now(), mid - Vector2(0.0, 11.0 * s), s * (1.66 if calm() or _beat() != 0 else 1.9), Woodcut.BONE)
	_digits(_of(), mid + Vector2(0.0, 27.0 * s), s * 0.88, Woodcut.BONE)
