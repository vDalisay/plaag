## Health as the teeth of a rat's head, cut as an icon: one black head, a jaw, a red
## mouth. Six teeth, each worn down through seven drawings and then gone, in shares of
## the whole; the great front tooth goes last. Sound it snarls, hurt its jaw sinks, at
## the last point it hangs slack. A greater maximum lengthens the teeth and scars the
## head. Parts: health_parts.gd, cut by the icon generator beside the hud2 work notes.
extends "res://scripts/ui/hud_health.gd"

const HINGE := Parts.JAW_HINGE
const ROOTS := Parts.JAW_ROOTS
const STEPS := 7
## The order they go in.
const ORDER := ["um", "lm", "u2", "l2", "l1", "u1"]
const UPPER := ["u2", "um", "u1"]
const LOWER := ["l2", "lm", "l1"]
const FANG := [1.0, 1.07, 1.14, 1.21, 1.28]
const GAPE := [30.0, 24.0, 18.0]
const LAST_GAPE := 40.0
const EAR_PIVOT := Vector2(56, 46)

var _worn := {}
var _had := -1


func _init() -> void:
	super()
	cut = Parts.JAW
	grow = 1.3
	size_of = 0.46
	origin = Vector2(-8, -8)
	middle = Vector2(110, 80)
	reach = Vector2(96, 66)
	cracks = true
	gashes = [1]
	figure_big = 1.42
	figure_small = 0.80


func _moved(_by: float) -> void:
	var lost := roundi((1.0 - share()) * STEPS * ORDER.size())
	if _shown > 0.001 and share() < 0.999 and lost == 0:
		lost = 1
	if _had >= 0 and lost > _had:
		for k: String in ORDER:
			var was: int = _worn.get(k, 0)
			var now := clampi(lost - ORDER.find(k) * STEPS, 0, STEPS)
			if now > was:
				fling("root" if now == STEPS else "chip", _root(k), 1.1 if now == STEPS else 1.0, ORDER.find(k))
	for k: String in ORDER:
		_worn[k] = clampi(lost - ORDER.find(k) * STEPS, 0, STEPS)
	_had = lost


## Where tooth `k` stands now.
func _root(k: String) -> Vector2:
	var at: Vector2 = ROOTS[k]
	return at if k[0] == "u" else hinge(HINGE, Vector2.ZERO, _gape()) * at


func _threw(_points: float) -> void:
	for i in 2:
		fling("drop", middle + _from * reach * 0.4, 0.8 + 0.3 * i, 10 + i)


func _gape() -> float:
	if low():
		return LAST_GAPE
	return GAPE[_mood()]


func _mood() -> int:
	return 0 if share() > 0.66 else (1 if share() > 0.34 else 2)


func _pose() -> void:
	var last := low()
	var mood := _mood()
	var open := _gape()
	var eye: String = "eye_shut" if last else ("eye_open" if mood == 0 else "eye_narrow")
	var ear := -24.0 if last or mood == 2 else 0.0
	var whisk := "whisk0"
	var nod := 0.0
	if not calm():
		var beat := _beat()
		var bite := floori(_snap * FPS)
		if beat < 5:
			# The blow: the jaw flies open, the head snaps back, the eye shuts.
			open += [14.0, 9.0, 5.0, 2.0, 1.0][beat] as float
			nod = [-5.0, -3.0, -1.0, 0.0, 0.0][beat]
			ear = -24.0 if beat < 3 else ear
			whisk = "whisk1" if beat % 2 == 0 else whisk
			eye = "eye_shut" if beat < 3 else eye
		elif bite < 5 and not last:
			# A bite: wide, shut, and back.
			open = [44.0, 4.0, 4.0, 14.0, open][bite]
			nod = [-3.0, 4.0, 3.0, 1.0, 0.0][bite]
			whisk = "whisk1" if bite < 2 else whisk
		else:
			# Breath, and now and then a blink.
			var breath := _frame % (22 if last else 40)
			open += 3.0 if breath in [3, 4, 5, 6, 7] else 0.0
			if not last and _frame % 97 in [12, 13]:
				eye = "eye_shut"
	var skull := hinge(Vector2(60, 110), Vector2.ZERO, nod)
	var fang: float = FANG[tier()]
	# At the last it hangs out of its joint.
	var jaw := skull * hinge(HINGE, Vector2(-5, 7) if last else Vector2.ZERO, open)
	put("throat", HINGE, Vector2.ZERO, open * 0.5 - 2.0, Vector2(1.0, 0.12 + open / 46.0), skull)
	for k: String in UPPER:
		_tooth(k, fang, skull)
	for k: String in LOWER:
		_tooth(k, fang, jaw)
	_on("jaw", jaw)
	_on("head", skull)
	var ear_at := skull * hinge(EAR_PIVOT, Vector2(-4, 6) * (ear / -24.0), ear)
	_on("ear", ear_at)
	_on(eye, skull)
	for i in mini(4, tier()):
		_on("scar%d" % i, ear_at if i == 0 else skull)
	_on(whisk, skull)


func _on(name: String, on: Transform2D) -> void:
	put(name, Vector2.ZERO, Vector2.ZERO, 0.0, Vector2.ONE, on)


func _tooth(k: String, fang: float, on: Transform2D) -> void:
	var worn: int = _worn.get(k, 0)
	put("%s%d" % [k, worn], ROOTS[k], Vector2.ZERO, 0.0, Vector2.ONE * (fang if worn < STEPS else 1.0), on)


func _figure(at: Vector2, s: float) -> void:
	super(at + Vector2(204, 104) * s, s)
