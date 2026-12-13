extends RefCounted
## How the quest sites are drawn at twelve drawings a second, from the state
## rites.gd keeps: untouched, under its quest, done and failed. Nothing here
## decides anything.

const Plates := preload("res://scripts/modes/endless/site_plates.gd")
const Sign := preload("res://scripts/modes/endless/rite_sign.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
## Feet on the street, upright on the page.
const SHEAR := Basis(Vector3.RIGHT, Vector3(0, 1, -0.45), Vector3.BACK)
const FAMILIES := ["Brood", "Carrion", "Contagion", "Frenzy", "Glutton"]
const STYLE := {"landmark": 0, "altar": 1, "bonfire": 2, "gallows": 3}
const CANDLES := [Vector3(-1.55, 4.1, -0.7), Vector3(-0.95, 4.55, -0.45), Vector3(-0.3, 4.7, -0.1), Vector3(0.45, 4.2, 0.4)]
## Where a rope leaves a beam: the first hangs there from the start.
const ROPES := [Vector3(-1.45, 4.5, 1.18), Vector3(-0.25, 4.45, 1.12), Vector3(1.78, 4.5, 1.02), Vector3(0.78, 4.48, 1.06)]
const PERCHES := [Vector3(-0.2, 4.85, 0.7), Vector3(1.75, 5.1, -0.2), Vector3(-1.75, 5.1, 0.1)]
## How high each stands, for its board.
const TALL := {"landmark": 4.3, "altar": 4.2, "bonfire": 4.0, "gallows": 4.6}

var rites: Node3D
var figures: Node3D
var _left := true               # drawings still to come off the worker
var _skies := 1.0


func setup(owner_: Node3D, to: Node3D) -> void:
	rites = owner_
	figures = to
	Plates.warm()


func turn() -> void:
	if _left:
		_left = Plates.turn(figures)


func begin(camera: Camera3D) -> void:
	# From far up they are drawn a little larger, so that they stay places.
	_skies = 1.0 + 0.45 * smoothstep(34.0, 70.0, camera.size)


func _put(key: String, at: Vector3, local := Vector3.ZERO, turn_ := Basis.IDENTITY, grow := 0.0) -> void:
	if figures.holds(key):
		var g := grow if grow > 0.0 else _skies
		figures.place(key, Transform3D(SHEAR * turn_.scaled(Vector3.ONE * g), at + SHEAR * (local * (grow if grow > 0.0 else _skies))))


static func family_key(family: String) -> String:
	var style: String = preload("res://scripts/modes/endless/lean.gd").CLIMATE.get(family, family)
	return (style if FAMILIES.has(style) else "Glutton").to_lower()


## The board over it, once its reward has risen, is another one.
func board(s: RefCounted) -> void:
	var up: bool = s.state in ["reward", "takes"]
	var shape := "prize" if up else str(s.kind)
	if s.sign_.get_meta(&"shape", "") == shape:
		return
	var print_ := Sign.print_of(shape, s.family, Sign.emblem_of(s.family) if s.family != "" else rites.BONFIRE)
	s.sign_.set_meta(&"shape", shape)
	s.sign_.texture = print_
	s.sign_.material_override.set_shader_parameter("board", print_)


func site(s: RefCounted, beat: int, calm: bool) -> float:
	if s.state in ["stands", "failed"]:
		_put("foot/" + rites.scene.area_id, s.at)
	match s.kind:
		"landmark": _landmark(s, beat, calm)
		"altar": _altar(s, beat, calm)
		"bonfire": _bonfire(s, beat, calm)
		"gallows": _gallows(s, beat, calm)
	if s.state in ["reward", "takes"]:
		_put("bed%d" % (0 if calm else (beat / 4) % 2), s.prize, Vector3.ZERO, Basis.IDENTITY, 1.0)
	return TALL[s.kind] * _skies


func _landmark(s: RefCounted, beat: int, calm: bool) -> void:
	var key := family_key(s.family)
	var turn_ := Basis.IDENTITY
	var local := Vector3.ZERO
	var grow := _skies
	if s.state in ["reward", "takes", "gone"]:
		# Two drawings of it going down; then what is left of it (ruin).
		if not falling(s):
			return
		var u := clampi(floori((0.6 - s.left) * 12.0), 0, 2)
		turn_ = Basis(Vector3.BACK, [0.0, -0.10, 0.16][u] * (0.0 if calm else 1.0))
		local.y = [0.0, -0.5, -1.5][u]
		key += "_hurt"
	elif s.sent and s.progress > 0.5:
		key += "_hurt"
		if not calm and family_key(s.family) == "brood":
			turn_ = _rock(beat, 0.10)
	elif not calm:
		match s.family:
			"Brood":
				turn_ = _rock(beat, 0.12 if s.sent else 0.07)
			"Frenzy":
				# Bites at nothing, twice and a rest.
				key += "1" if (beat / 3) % 6 in [1, 3] else ""
			"Glutton", "":
				key += "1" if (beat / 4) % 5 in [1, 2] else ""
	_put(key, s.at, local, turn_, grow)
	if family_key(s.family) == "contagion" and not (s.state in ["reward", "takes", "gone"]):
		_put("smoke%d" % (1 if calm else (beat / 3) % 4), s.at, Vector3(1.4, 2.4, -0.6), Basis.IDENTITY, 0.42 * _skies)
	if s.state in ["reward", "takes", "gone"]:
		return
	var standing: int = ceili((1.0 - s.progress) * 5.0) if s.sent else 5
	for k in 5:
		var a := -1.75 + k * 0.875
		var at := Vector3(sin(a) * 4.7, 0, 0.2 + cos(a) * 3.6)
		if k < standing:
			_put("stake1" if not calm and (beat / 3 + k) % 2 else "stake", s.at, at, Basis(Vector3.UP, 0.22 * sin(k * 2.3)) * Basis(Vector3.BACK, 0.07 * (k - 2) + (0.2 if s.state == "failed" and k % 2 else 0.0)), 1.0 if _skies < 1.1 else _skies)
		else:
			_put("stake_down", s.at, at, Basis(Vector3.UP, 1.3 * k))


func _rock(beat: int, far: float) -> Basis:
	return Basis(Vector3.BACK, far * [0.0, 0.7, 1.0, 0.7, 0.0, -0.7, -1.0, -0.7][(beat / 2) % 8])


func _altar(s: RefCounted, beat: int, calm: bool) -> void:
	if s.state == "gone":
		return
	_put("altar", s.at, Vector3.ZERO, Basis.IDENTITY, 1.0)
	var lit := 4 if s.state in ["reward", "takes"] else floori(s.progress * 4.99)
	for k in 4:
		var key := "candle_out"
		if s.state != "failed":
			if k >= lit:
				continue
			key = "candle%d" % (0 if calm else (beat / 2 + k) % 3)
		_put(key, s.at, CANDLES[k] + Vector3(0, 0.25, 0), Basis(Vector3.BACK, 0.14 * (1.5 - k)) * Basis.from_scale(Vector3.ONE * 1.4), 1.0)


func _bonfire(s: RefCounted, beat: int, calm: bool) -> void:
	var out: bool = s.state == "failed" or s.state == "gone" and s.left < 7.0
	var size := 0.0
	match s.state:
		"stands":
			size = 0.0 if not s.sent or s.progress <= 0.0 else 0.50 + 0.50 * s.progress
		"reward", "takes":
			size = 1.25
		"gone":
			size = clampf(ceilf(s.left) / 10.0, 0.0, 1.2)
			size = 0.0 if size < 0.18 else size
	_put("pyre_charred" if out else "pyre", s.at)
	for k in s.landed:
		figures_body(_heaped(s, k + 1), k)
	if size > 0.0:
		var f := 0 if calm else (beat / 2) % 5
		_put("fire%d" % f, s.at, Vector3(0.05, 0.75, 0.9), Basis.IDENTITY, size * 1.06 * _skies)
		if size > 0.75:
			# A second fire behind it, so that it has depth.
			_put("fire%d" % ((f + 2) % 5), s.at, Vector3(-0.35, 1.9, -0.2), Basis(Vector3.BACK, 0.10), size * 0.9 * _skies)
	elif s.state == "failed":
		_put("smoke%d" % (2 if calm else (beat / 3) % 4), s.at, Vector3(0.1, 1.5, 0.2), Basis.IDENTITY, 0.75 * _skies)


func figures_body(xf: Transform3D, k: int) -> void:
	var key := "dead1" if k % 2 else "dead"
	if figures.holds(key):
		figures.place(key, xf)


func _heaped(s: RefCounted, k: int) -> Transform3D:
	var n: int = (k - 1) % int(rites.PYRE_BODIES)
	if n == 0:
		# The first slumps against the stake. Later bodies bank around it.
		return Transform3D(SHEAR * (Basis(Vector3.BACK, -0.23) * Basis(Vector3.RIGHT, -0.10)).scaled(Vector3.ONE * _skies), s.at + SHEAR * (Vector3(0.12, 1.0, 0.75) * _skies))
	var layer := (n - 1) / 5
	var a := n * 2.399963
	var r := 2.15 - 0.42 * layer
	var foot := Vector3(cos(a) * r, 0.45 + 0.55 * layer, 0.35 + sin(a) * r * 0.82)
	var lie := Basis(Vector3.UP, -a - 0.9 + 0.24 * (n % 3)) * Basis(Vector3.RIGHT, -1.15 - 0.16 * (n % 3))
	return Transform3D(SHEAR * lie.scaled(Vector3.ONE * 1.05 * _skies), s.at + SHEAR * (foot * _skies))


func _gallows(s: RefCounted, beat: int, calm: bool) -> void:
	if s.state == "gone":
		return
	var won: bool = s.state in ["reward", "takes"]
	_put("gallows_cut" if won else "gallows", s.at)
	var hung := 1
	if s.sent or won:
		hung += int(s.shown >= rites.UNCOMMON_COUNT) + int(s.shown >= rites.RARE_COUNT) + int(s.shown >= rites.LEGENDARY_COUNT)
	for k in hung:
		if won:
			var lie := Basis(Vector3.UP, 0.9 + 2.1 * k) * Basis(Vector3.RIGHT, -1.42)
			figures_body(Transform3D(SHEAR * lie.scaled(Vector3.ONE * 1.25 * _skies), s.at + SHEAR * (Vector3(-1.2 + 1.3 * k, 0.15, 1.4 - 0.5 * k) * _skies)), k)
			continue
		var swing: float = 0.05 * (k - 1) if calm else 0.11 * [0.0, 0.7, 1.0, 0.7, 0.0, -0.7, -1.0, -0.7][(beat / 2 + 3 * k) % 8]
		_put("hanged", s.at, ROPES[k], Basis(Vector3.BACK, swing) * Basis(Vector3.UP, 0.5 * (k - 1) + swing))
	if s.state == "failed" or not s.sent and not won:
		for k in (3 if s.state == "failed" else 1):
			var up := not calm and (beat / 3 + 2 * k) % 7 == 0
			_put("crow1" if up else "crow", s.at, PERCHES[k], Basis(Vector3.UP, 0.4 - 2.6 * float(k % 2)))


## A Landmark going down still hides what will be left of it.
func falling(s: RefCounted) -> bool:
	return s.kind == "landmark" and s.state == "reward" and s.left > 0.36


func ruin(cell: Vector2i, what: Array) -> void:
	var key := "altar_fallen"
	match str(what[2]):
		"landmark": key = family_key(what[0]) + "_fallen"
		"bonfire": key = "pyre_embers"
		"gallows": key = "gallows_fallen"
	_put(key, what[1], Vector3.ZERO, Basis(Vector3.UP, 0.10 * ((cell.x % 5) - 2)))


## The fence round each that is still to be won, in the picture.
func yards(vfx: Object, s: RefCounted) -> void:
	var lost: bool = s.state == "failed"
	vfx.areas.hold(vfx.Areas.Kind.YARD, s.at, rites.radius(s), Knife.RED, -1.0 if lost else s.progress, STYLE[s.kind])
