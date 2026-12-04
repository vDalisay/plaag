## Health as the blood in a plague flea: its belly is a clear bag, the red in it stands as
## high as the share that is left. Struck it spurts, dry it shrivels and draws its legs in,
## healed it drinks and swells. A greater maximum makes it fatter and grows it horns.
extends "res://scripts/ui/hud_health.gd"

const FRONT := Vector2(150, 96)
const DRY := 5                  # the shrivelled belly
const FAT := [0.84, 0.92, 0.98, 1.04, 1.10]
const SLOSH := [13.0, -10.0, 8.0, -6.0, 4.0, -2.0]

var _spurt := Vector2.ZERO
var _last_blood := ""


func _init() -> void:
	super()
	cut = Parts.FLEA
	grow = 1.1
	size_of = 0.70
	box = Vector2(250, 220)
	origin = Vector2(-26, -2)
	middle = Vector2(110, 104)
	reach = Vector2(92, 74)


func _swell() -> int:
	if low() and max_health > 1.5:
		return DRY
	return mini(DRY - 1, roundi((1.0 - share()) * DRY))


func _threw(_points: float) -> void:
	# Out of the side that was struck.
	var way := _from if _from != Vector2.ZERO else Vector2(-0.4, -1.0).normalized()
	_spurt = FRONT - Vector2(50, 0)
	var far := -INF
	for p: Vector2 in Parts.BELLY[_swell()]:
		if p.x < FRONT.x - 12.0 and p.dot(way) > far:
			far = p.dot(way)
			_spurt = p
	for i in 4:
		fling("drop", _spurt, 0.6 + 0.3 * i, 10 + i)


func _pose() -> void:
	var k := _swell()
	var last := low()
	var still := calm()
	var beat := _beat()
	var drank := floori(_healed * FPS)
	var fat: float = FAT[tier()]
	var legs := "curl" if k >= DRY else "a"
	var sting := "sting0"
	var feel := "feel0"
	var eye := "eye_dead" if last else ("eye_wild" if share() > 0.5 else "eye_narrow")
	var tilt := 0.0
	var nod := 0.0
	var breath := Vector2.ONE
	if not still:
		if beat < 6:
			tilt = SLOSH[beat]
			nod = [-6.0, 4.0, -2.0, 1.0, 0.0, 0.0][beat]
			if beat < 4 and not last:
				legs = "kick" if beat % 2 == 0 else "b"
				eye = "eye_shut"
			breath = [Vector2(0.94, 1.05), Vector2(1.03, 0.97), Vector2.ONE, Vector2.ONE, Vector2.ONE, Vector2.ONE][beat]
		elif drank < 10 and not last:
			sting = "sting2" if drank < 8 else sting
			nod = 4.0 if drank % 4 < 2 else 1.0
			tilt = [3.0, -3.0, 4.0, -4.0, 3.0, -3.0, 2.0, -2.0, 1.0, 0.0][drank]
			breath = Vector2(1.03, 1.03) if drank % 4 < 2 else Vector2.ONE
			eye = "eye_narrow"
		else:
			var b := _frame % 34
			breath = Vector2(1.012, 1.02) if b in [4, 5, 6, 7, 8, 9] else Vector2.ONE
			var turn := _frame % 89
			if legs == "a" and turn in [20, 21, 24, 25, 66]:
				legs = "b"
			if turn in [31, 32, 70, 71]:
				feel = "feel1"
			if turn in [48, 49, 50, 53, 54]:
				sting = "sting1"
			if turn in [10, 11] and not last:
				eye = "eye_shut"
			if _snap < 3.0 / FPS:
				nod = 6.0
				sting = "sting1"
	var body := hinge(FRONT, Vector2.ZERO, nod * 0.3)
	var fore := hinge(FRONT, Vector2.ZERO, nod)
	var bag := Vector2.ONE * fat * breath
	put("shell%d" % k, FRONT, Vector2.ZERO, 0.0, bag, body)
	var blood := _blood(k, tilt)
	if blood != "":
		put(blood, FRONT, Vector2.ZERO, 0.0, bag, body)
	put("shine%d" % k, FRONT, Vector2.ZERO, 0.0, bag, body)
	put("plates%d" % k, FRONT, Vector2.ZERO, 0.0, bag, body)
	for i in mini(4, tier()):
		_on("horn%d" % i, body if i == 2 else fore)
	for name: String in ["leg0_" + legs, "chest", "leg1_" + legs, "leg2_" + legs]:
		_on(name, body)
	for name: String in [feel, sting, "head", eye]:
		_on(name, fore)
	if not still and beat < 3 and _spurt != Vector2.ZERO:
		put("spurt%d" % beat, Vector2.ZERO, _spurt, rad_to_deg((_spurt - (FRONT - Vector2(56, 0))).angle()), Vector2.ONE * (0.9 + 0.1 * tier()))


func _on(name: String, on: Transform2D) -> void:
	put(name, Vector2.ZERO, Vector2.ZERO, 0.0, Vector2.ONE, on)


## The blood in belly `k`: printed once for every height and slant. The last one stands
## until the next is dry.
func _blood(k: int, tilt: float) -> String:
	var step := roundi(share() * 48.0)
	var name := "_blood %d/%d/%d" % [k, step, int(tilt)]
	if not _prints.has(name):
		var old := _prints.keys().filter(func(n: String) -> bool: return n.begins_with("_blood"))
		if old.size() > 40:
			for n: String in old:
				_prints.erase(n)
		_ask(name, _fill(k, step / 48.0, tilt))
	if _has(name):
		_last_blood = name
	return _last_blood if _has(_last_blood) and _last_blood.begins_with("_blood %d/" % k) else name


func _fill(k: int, part: float, tilt: float) -> Array:
	var ring := PackedVector2Array(Parts.BELLY[k])
	var room := Rect2(ring[0], Vector2.ZERO)
	for p in ring:
		room = room.expand(p)
	var lo := room.position
	var hi := room.end
	var w := room.size.x
	var y := hi.y - 2.0 - (room.size.y - 10.0) * (clampf(part * 0.86 + 0.04, 0.0, 0.92) if k < DRY else 0.14)
	var top := PackedVector2Array([Vector2(lo.x - 9, y + tilt), Vector2(lo.x + w * 0.22, y + 2.4 + tilt * 0.4), Vector2(lo.x + w * 0.42, y - 1.8), Vector2(lo.x + w * 0.62, y + 2.0 - tilt * 0.3),
			Vector2(lo.x + w * 0.82, y - 1.2 - tilt * 0.7), Vector2(hi.x + 9, y + 1 - tilt)])
	var layers := []
	for piece in Geometry2D.intersect_polygons(ring, top + PackedVector2Array([Vector2(hi.x + 9, hi.y + 9), Vector2(lo.x - 9, hi.y + 9)])):
		layers.append(["r", path_of(piece)])
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	for i in top.size():
		var thick := 2.2 + 1.2 * sin(i * 2.1)
		up.append(top[i] - Vector2(0, thick * 0.5))
		down.append(top[i] + Vector2(0, thick * 0.5))
	down.reverse()
	for piece in Geometry2D.intersect_polygons(ring, up + down):
		layers.append(["b", path_of(piece)])
	return [room, false, layers]


func _figure(at: Vector2, s: float) -> void:
	super(at + Vector2(250, 60) * s, s)
