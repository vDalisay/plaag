## Health as the teeth of a starved plague rat: six, each worn down through seven
## drawings (cracked, chipped, split, snapped, a stump, torn out), in shares of the whole.
## It snarls wide when it is sound, its jaw sinks with its wounds and hangs broken at the
## last point. A greater maximum grows the teeth and scars the head.
extends "res://scripts/ui/hud_health.gd"

const HINGE := Vector2(78, 116)
const STEPS := 7
## The order they go in.
const ORDER := ["uf", "lf", "ub", "ln", "lb", "un"]
const ROOTS := {"un": Vector2(187, 98), "uf": Vector2(201, 96), "ub": Vector2(124, 100), "ln": Vector2(164, 111), "lf": Vector2(173, 109), "lb": Vector2(124, 114)}
const FANG := [0.86, 1.0, 1.1, 1.2, 1.3]
const GAPE := [52.0, 40.0, 27.0]

var _worn := {}
var _had := -1
# A bead clings to the growing tooth. The next bite can knock it off early.
const HANG := [0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2]
var _bead := -1
var _tip := Vector2.ZERO
var _drop_size := 1.0


func _init() -> void:
	super()
	cut = Parts.JAW
	grow = 1.15
	size_of = 0.60
	box = Vector2(246, 214)
	origin = Vector2(-16, -18)
	middle = Vector2(112, 98)
	reach = Vector2(92, 76)
	cracks = true


func _moved(_by: float) -> void:
	var lost := roundi((1.0 - share()) * STEPS * ORDER.size())
	if _shown > 0.001 and share() < 0.999 and lost == 0:
		lost = 1
	if _had >= 0 and lost > _had:
		for k: String in ORDER:
			var was: int = _worn.get(k, 0)
			var now := clampi(lost - ORDER.find(k) * STEPS, 0, STEPS)
			if now > was:
				var at := _root(k)
				if now == STEPS:
					fling("root", at, 1.1 if k[1] == "n" else 0.85, ORDER.find(k))
				else:
					fling("chip", at, 0.8 + 0.12 * (now - was), ORDER.find(k))
	for k: String in ORDER:
		_worn[k] = clampi(lost - ORDER.find(k) * STEPS, 0, STEPS)
	_had = lost


## Where tooth `k` stands now.
func _root(k: String) -> Vector2:
	var at: Vector2 = ROOTS[k]
	return at if k[0] == "u" else hinge(HINGE, Vector2.ZERO, _gape()) * at


func _threw(_points: float) -> void:
	for i in 3:
		fling("drop", middle + _from * reach * 0.5, 0.7 + 0.35 * i, 10 + i)


func _gape() -> float:
	if low():
		return 58.0
	return GAPE[0 if share() > 0.66 else (1 if share() > 0.34 else 2)]


func _process(delta: float) -> void:
	var previous := _frame
	super(delta)
	if previous == _frame:
		return
	if calm() or Settings.effects_level < 1 or int(_worn.get("un", 0)) > 1:
		_bead = -1
		return
	var gather := _frame % 53
	var closes := _snap < 3.0 / FPS or _beat() < 3
	if _bead >= 0 and (gather >= HANG.size() or closes):
		# Emit from the last drawn tip once, even if the canvas redraws twice.
		if _bead > 0 and _pieces.size() < 12:
			_pieces.append({"what": "drop", "at": _tip, "born": _t, "size": _drop_size,
					"turn": 0.0, "spin": 0.0, "vel": Vector2(26.0 if closes else 3.0, 20.0)})
		_bead = -1
	elif not closes and gather < HANG.size() and (gather <= 1 or _bead >= 0):
		_bead = HANG[gather]


func _pose() -> void:
	var last := low()
	var mood := 0 if share() > 0.66 else (1 if share() > 0.34 else 2)
	var open := _gape()
	var eye: String = "eye_dead" if last else ["eye_wild", "eye_narrow", "eye_slit"][mood]
	var tongue: String = "tongue_loll" if last else ["tongue_up", "tongue_flat", "tongue_flat"][mood]
	var ear := "ear_low" if last or mood == 2 else "ear"
	var whisk := "whisk0"
	var nod := 0.0
	if not calm():
		var beat := _beat()
		var bite := floori(_snap * FPS)
		var lick := floori(_healed * FPS)
		if beat < 5:
			open += [16.0, 11.0, 7.0, 4.0, 2.0][beat] as float
			nod = [-5.0, -3.0, -1.0, 0.0, 0.0][beat]
			ear = "ear_low" if beat < 3 else ear
			whisk = "whisk1" if beat % 2 == 0 else whisk
			if not last and beat < 4:
				eye = "eye_blink"
		elif bite < 6 and not last:
			open = [66.0, 6.0, 6.0, 18.0, open * 0.8, open][bite]
			nod = [-4.0, 5.0, 4.0, 1.0, 0.0, 0.0][bite]
			whisk = "whisk1" if bite < 3 else whisk
			if bite in [1, 2]:
				eye = "eye_narrow" if mood < 2 else eye
				tongue = "tongue_flat"
		elif lick < 9 and not last:
			open = [30.0, 34.0, 32.0, 30.0, 30.0, 34.0, 30.0, 34.0, open][lick]
			tongue = ["tongue_lick1", "tongue_lick", "tongue_lick", "tongue_lick", "tongue_lick1", "tongue_lick", "tongue_lick", "tongue_lick1", tongue][lick]
			eye = "eye_slit" if lick < 8 else eye
		else:
			# Breath, and now and then a lip that twitches, an eye that rolls.
			var breath := _frame % (22 if last else 38)
			open += 3.0 if breath in [3, 4, 5, 6, 7, 8] else (1.5 if breath in [1, 2, 9, 10] else 0.0)
			nod = -1.0 if breath in [4, 5, 6, 7] else 0.0
			var turn := _frame % 97
			if turn in [30, 32]:
				whisk = "whisk1"
			if turn in [31, 32, 71]:
				ear = "ear1" if not last and mood < 2 else ear
			if not last:
				if turn in [12, 13, 60]:
					eye = "eye_blink"
				elif mood == 0 and turn >= 44 and turn < 54:
					eye = "eye_look"
			if last and _frame % 14 > 6:
				tongue = "tongue_loll1"
	var skull := hinge(Vector2(60, 110), Vector2.ZERO, nod)
	var fang: float = FANG[tier()]
	# At the last it hangs out of its joint.
	var jaw := skull * hinge(HINGE, Vector2(-9, 10) if last else Vector2.ZERO, open + (4.0 if last else 0.0))
	var half := open * 0.5 - 2.0
	var wide := Vector2(1.0, 0.12 + open / 46.0)
	if not last:
		_on("ear_far", skull)
	put("throat", HINGE, Vector2.ZERO, half, wide, skull)
	_tooth("uf", fang, skull)
	_tooth("lf", fang, jaw)
	if tongue.begins_with("tongue_lick"):
		put(tongue, HINGE, Vector2.ZERO, 8.0, Vector2.ONE, skull)
	else:
		_on(tongue, jaw)
	_tooth("ub", fang, skull)
	_tooth("un", fang, skull)
	_on("gum_up", skull)
	_tooth("lb", fang, jaw)
	_tooth("ln", fang, jaw)
	_on("gum_low", jaw)
	put("cheek", HINGE, Vector2.ZERO, half, wide, skull)
	_on("low", jaw)
	if _bead >= 0 and not calm() and open >= 20.0:
		# Use the same hinge and growth as the upper incisor, including its nod.
		var tooth := skull * hinge(ROOTS.un, Vector2.ZERO, 0.0, Vector2.ONE * fang)
		_on("drip%d" % _bead, tooth)
		_tip = tooth * Vector2(188, [155.0, 159.0, 166.0][_bead])
		_drop_size = fang * (0.44 if _bead == 1 else 0.61)
	_on("head", skull)
	_on(ear, skull)
	_on(eye, skull)
	for i in mini(4, tier()):
		_on("scar%d" % i, skull)
	_on(whisk, skull)


func _on(name: String, on: Transform2D) -> void:
	put(name, Vector2.ZERO, Vector2.ZERO, 0.0, Vector2.ONE, on)


func _tooth(k: String, fang: float, on: Transform2D) -> void:
	var worn: int = _worn.get(k, 0)
	put("%s%d" % [k, worn], ROOTS[k], Vector2.ZERO, 0.0, Vector2.ONE * (fang if worn < STEPS else 1.0), on)


func _figure(at: Vector2, s: float) -> void:
	super(at + Vector2(234, 124) * s, s)
