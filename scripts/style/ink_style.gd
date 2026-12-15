## Autoload that applies the concept-sheet look (docs/adr/0002) to everything
## entering the tree, so any model works without per-asset setup:
## * every mesh is redrawn with the ink material (Ink.convert_node), once, at
##   the end of the frame it arrived in (after its creator set its materials)
##   and before it is drawn;
## * every rigged model's AnimationPlayer poses in steps of POSE_RATE per
##   second, like the six-drawing animation sheets.
## Opt out with the `no_ink` meta (materials) or `smooth_anim` meta (players).
extends Node

const POSE_RATE := 12.0
const Look := preload("res://scripts/style/look.gd")

var wind_time := 0.0

var _pending: Array[Node] = []
var _flush_queued := false


## The shaders' global values. Each is also declared in project.godot's
## [shader_globals], so the editor can compile the shaders when it exports with no game
## running; a game that already has it from there is only given the value.
static func _global(name: StringName, type: RenderingServer.GlobalShaderParameterType, value: Variant) -> void:
	if ProjectSettings.has_setting("shader_globals/" + name):
		RenderingServer.global_shader_parameter_set(name, value)
	else:
		RenderingServer.global_shader_parameter_add(name, type, value)


func _ready() -> void:
	_global("wind_direction", RenderingServer.GLOBAL_VAR_TYPE_VEC2, Vector2(1.0, 0.31).normalized())
	_global("wind_base", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.18)
	_global("wind_time", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	_global("wind_motion", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 1.0)
	_global("endless_lantern_at", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3.ONE * 1.0e6)
	_global("endless_lead_at", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3.ONE * 1.0e6)
	# The street's value ladder (look.gd, docs/adr/0008): 0 today, 1 lantern.
	_global("ink_look", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	# The Archangel's seal (church/archangel.gd): lantern's pool narrows to its ring.
	# x, z the middle on the ground, then the radius, then how far it has closed, 0..1.
	_global("endless_ring", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4.ZERO)
	# Gorging (gorge_mouth.gd): how far the night has closed on the meal, 0..1, and the
	# drawing its torn edge is in.
	_global("endless_gorge", RenderingServer.GLOBAL_VAR_TYPE_VEC2, Vector2.ZERO)
	Look.from_args()
	Settings.changed.connect(_wind_settings)
	_wind_settings()
	Ink.WIND_SHADER.set_default_texture_parameter("wash_texture", preload("res://Assets/ink/textures/wash.png"))
	Ink.SURFACE_SHADER.set_default_texture_parameter("wash_texture", preload("res://Assets/ink/textures/wash.png"))
	preload("res://shaders/ink/page.gdshader").set_default_texture_parameter("paper_texture", preload("res://Assets/ink/textures/paper.png"))
	get_tree().node_added.connect(_on_node_added)
	if OS.get_cmdline_user_args().has("--gpu-perf"):
		add_child(ViewportTimer.new())


func _wind_settings() -> void:
	RenderingServer.global_shader_parameter_set("wind_motion", 0.3 if Settings.reduce_motion else 1.0)


func _process(delta: float) -> void:
	wind_time += delta
	RenderingServer.global_shader_parameter_set("wind_time", wind_time)


func _on_node_added(n: Node) -> void:
	if not (n is GeometryInstance3D or n is AnimationPlayer):
		return
	_pending.append(n)
	if not _flush_queued:
		_flush_queued = true
		_flush.call_deferred()


func _flush() -> void:
	var started := Time.get_ticks_usec() if PerfCounters.on else 0
	_flush_queued = false
	var batch := _pending
	_pending = []
	for n in batch:
		if not is_instance_valid(n) or not n.is_inside_tree():
			continue
		if n is AnimationPlayer:
			_step_poses(n as AnimationPlayer)
		else:
			Ink.convert_node(n)
	if PerfCounters.on:
		PerfCounters.add(&"ink_flush", Time.get_ticks_usec() - started)
		PerfCounters.add(&"ink_count", batch.size())


func _step_poses(p: AnimationPlayer) -> void:
	if p.has_meta(&"smooth_anim") or p.has_node("PoseStepper"):
		return
	var root := p.get_parent()
	if root == null or root.find_children("*", "Skeleton3D", true, false).is_empty():
		return
	var s := PoseStepper.new()
	s.name = "PoseStepper"
	s.rate = POSE_RATE
	p.add_child(s)


## Drives an AnimationPlayer in manual mode, advancing it in fixed pose steps.
class PoseStepper:
	extends Node
	var rate := 12.0
	var _acc := 0.0
	var _player: AnimationPlayer
	var _screen: VisibleOnScreenNotifier3D

	func _ready() -> void:
		_player = get_parent() as AnimationPlayer
		var model := _player.get_parent() as Node3D
		if model != null and DisplayServer.get_name() != "headless":
			_screen = VisibleOnScreenNotifier3D.new()
			_screen.aabb = AABB(Vector3(-5, -2, -5), Vector3(10, 9, 10))
			model.add_child(_screen)
		_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		# Show the first pose at once instead of the rest pose.
		_player.advance(0.0)
		_acc = randf() / rate

	func _process(delta: float) -> void:
		if _player == null:
			return
		_acc += delta
		if _acc < 1.0 / rate:
			return
		var step := floorf(_acc * rate) / rate
		_acc -= step
		# Only looping locomotion can rest off camera. Actions keep their
		# authored beats, including the instant a strike lands.
		if _screen != null and not _screen.is_on_screen() and _player.current_animation in [&"walk", &"run", &"idle"]:
			return
		_player.advance(step)

## Diagnostic sampling uses the same main viewport as the District FPS counter.
class ViewportTimer:
	extends Node
	var samples := PackedFloat64Array()
	var elapsed := 0.0
	var viewport_rid: RID

	func _ready() -> void:
		viewport_rid = get_viewport().get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(viewport_rid, true)

	func _process(delta: float) -> void:
		var ms := RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid)
		if ms > 0:
			samples.append(ms)
		elapsed += delta
		if elapsed >= 2.0 and not samples.is_empty():
			samples.sort()
			var mid := samples.size() >> 1
			print("perf: gpu_median_ms=%.3f frames=%d" % [
				(samples[mid] + samples[(samples.size()-1) >> 1]) * 0.5, samples.size()])
			samples.clear()
			elapsed -= 2.0
