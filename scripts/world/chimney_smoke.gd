## Emission and cutaway visibility use a fixed pool. Each billboard draws its
## age, rise, downwind displacement and fade from its spawn timestamp.
extends Node3D

const WorldMesh := preload("res://scripts/world/world_mesh.gd")
const Props := preload("res://scripts/town_props.gd")

## Hard cap of live puffs (Full); Reduced uses half.
var cap := 72
var _mm: MultiMesh
var _src := PackedInt32Array()
var _ring := 0
var _elapsed := 0.0
## {"root": Node3D, "local": Vector3, "house": Node, "interval": float, "left": float, "on": bool}
var _emitters: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _hidden := Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0))


func setup(_kit: Props, cap_full: int, seed_value: int) -> void:
	_rng.seed = seed_value
	var quad := QuadMesh.new()
	quad.size = Vector2(3.4, 4.1)
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/ink/smoke_wisp.gdshader")
	material.render_priority = 2
	var mmi := WorldMesh.multimesh(self, quad, cap_full, material, false, "Wisps")
	_mm = mmi.multimesh
	_mm.instance_count = 0
	_mm.use_custom_data = true
	_mm.instance_count = cap_full
	mmi.extra_cull_margin = 5.0
	_src.resize(cap_full)
	_src.fill(-1)
	for i in cap_full:
		_mm.set_instance_transform(i, _hidden)
	_apply_density()
	Settings.changed.connect(_apply_density)


func _apply_density() -> void:
	if not _src.is_empty():
		set_cap(_src.size() if Settings.effects_level > 0 else maxi(1, _src.size() / 2))


## A chimney: `local` is its cap top in `root`'s frame. `interval` s between puffs.
func add_emitter(root: Node3D, local: Vector3, house: Node, interval: float, size := 1.0) -> void:
	_emitters.append({"root": root, "local": local, "house": house, "interval": interval,
		"left": _rng.randf_range(0.0, interval), "on": true, "cut": false, "size": size})


## Smoke from every fire under `root` (FireProps vents: torches, braziers).
func add_vents(root: Node) -> void:
	for n: Node in root.get_tree().get_nodes_in_group(FireProps.VENT_GROUP):
		if root.is_ancestor_of(n):
			add_emitter(n as Node3D, Vector3.ZERO, null, float(n.get_meta(&"interval")), float(n.get_meta(&"size")))


## Stops the chimneys of `house` (it has died).
func stop(house: Node) -> void:
	for e in _emitters:
		if e["house"] == house:
			e["on"] = false


## Live puffs at most `n` (<= the pool size).
func set_cap(n: int) -> void:
	cap = clampi(n, 1, _src.size())
	_mm.visible_instance_count = cap
	_ring %= cap


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed < 1.0 / 12.0:
		return
	var step := _elapsed
	_elapsed = 0.0
	for ei in _emitters.size():
		var e := _emitters[ei]
		if not e["on"]:
			continue
		var root: Node3D = e["root"]
		if not is_instance_valid(root):
			e["on"] = false
			continue
		var cut := root.global_transform.basis.y.length() < 0.95
		if cut and not e.cut:
			for i in cap:
				if _src[i] == ei:
					_mm.set_instance_transform(i, _hidden)
		e.cut = cut
		e["left"] = float(e["left"]) - step
		if float(e["left"]) > 0.0:
			continue
		e["left"] = float(e["interval"]) * _rng.randf_range(0.75, 1.3)
		if cut:
			continue  # squashed by the cutaway
		_emit(root.global_transform * (e["local"] as Vector3), ei, float(e.get("size", 1.0)))


func _emit(p: Vector3, src: int, size := 1.0) -> void:
	var i := _ring
	_ring = (_ring + 1) % cap
	var origin := p + Vector3(_rng.randf_range(-.08,.08), .05, _rng.randf_range(-.08,.08))
	_src[i] = src
	_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, origin))
	_mm.set_instance_custom_data(i, Color(InkStyle.wind_time, _rng.randf_range(.8,1.2) * size, _rng.randf(), 1))
