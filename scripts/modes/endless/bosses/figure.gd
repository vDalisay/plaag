extends Node3D
## A side-cut figure on the camera's plane. Joints turn in twelfths of a
## second. Both hands, the hanging tools and the feet have independent weight.
const Cuts := preload("res://scripts/modes/endless/bosses/cuts.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const NAMES := {
	"catcher": ["boot", "catcher_body", "catcher_head", "point", "cage"],
	"doctor": ["boot", "doctor_body", "doctor_head", "wing", "wing"],
	"executioner": ["boot", "hood_body", "hood_head", "point", "axe"],
	"piper": ["hose", "piper_body", "piper_head", "dancer_sleeve", "pipe"]
}
const SCALE := {"catcher": 0.052, "doctor": 0.054, "executioner": 0.067, "piper": 0.048}
var kind: String
var body := Node3D.new()
var rear: Sprite3D
var fore: Sprite3D
var head: Sprite3D
var trunk: Sprite3D
var legs: Array[Sprite3D] = []
var block: Sprite3D
var prop: Sprite3D
var tails: Sprite3D
var cape: Array[Sprite3D] = []
var struck := -2.0
var side := 1.0
var frame := -1


static func stamp(key: String) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = Cuts.texture(key)
	s.offset = Cuts.offsets[key]
	s.pixel_size = 0.5
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return s


func setup(id: String) -> void:
	kind = id
	top_level = true
	var names: Array = NAMES[kind]
	for i in 2:
		var leg := stamp(names[0])
		legs.append(leg)
		add_child(leg)
	add_child(body)
	rear = stamp(names[3])
	trunk = stamp(names[1])
	head = stamp(names[2])
	fore = stamp(names[4])
	for s in [rear, trunk, head, fore]:
		body.add_child(s)
	if kind == "catcher":
		tails = stamp("tails")
		head.add_child(tails)
		tails.position = Vector3(-9, 8, 0.12)
	elif kind == "doctor":
		for i in 2:
			var panel := stamp("cape")
			body.add_child(panel)
			cape.append(panel)
	block = stamp("block")
	add_child(block)
	prop = stamp("bottle" if kind == "doctor" else "splinter")
	add_child(prop)


func pose(at: Vector3, dir: Vector3, clock: float, action: String, phase: float, stride: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return
	var plane := cam.global_basis.orthonormalized()
	if absf(dir.dot(plane.x)) > 0.13:
		side = signf(dir.dot(plane.x))
	var unit: float = SCALE[kind]
	global_transform = Transform3D(plane.scaled_local(Vector3(side * unit, unit, unit)), at + plane.z * Layers.OVER_ROOFS)
	var tick := floori(clock * 12.0)
	if frame == tick:
		return
	frame = tick
	var t := floorf(phase * 12.0) / 12.0
	var gait := sin(floorf(clock * 12) / 12 * (4.1 if kind == "executioner" else 5.2 if kind == "doctor" else 8.0))
	var step := gait * stride
	var down := 0.0
	var lean := -0.07 * step
	var nod := -0.06
	var back := -0.8
	var hand := -0.15
	var rise := 0.0
	var fall := action == "death"
	var open := action in ["vapour", "bleed", "bow", "stuck", "curtsy", "whistle", "taunt", "rage"]
	prop.visible = false
	block.visible = kind == "executioner" and (fall or action in ["block", "land"])
	match kind:
		"catcher":
			lean = -0.11 - step * 0.08
			back = -1.08 + 0.19 * step
			hand = -0.15 + 0.11 * step
			if action in ["entrance", "taunt", "rage", "whistle"]:
				back = 0.18 if action != "whistle" else 1.0
				hand = 0.42 + 0.21 * sin(t * 19)
				lean = 0.10
				nod = -0.16
				if action == "rage":
					var slam := smoothstep(0.68, 0.94, t)
					hand -= slam * 1.12
					back -= slam * 0.68
					lean -= slam * 0.45
					down = slam * 6
			if action == "bait":
				lean = -0.36
				down = 6
				hand = -0.35
			if fall:
				hand = -0.8
				back = -1.5
				lean = -1.12 * smoothstep(0.1, 0.8, t)
				down = 23 * t
		"doctor":
			back = -1.42
			hand = -1.10 + step * 0.06
			if action in ["entrance", "bow", "bleed", "death"]:
				var dip := smoothstep(0.02, 0.58, t) if fall else sin(PI * clampf(t, 0.0, 1.0))
				lean = -0.64 * dip
				nod = -0.32 * dip
				down = 6 * dip
				hand = 0.25 + 0.28 * dip
			if action == "vapour":
				back = -2.96 + 0.16 * sin(t * PI)
				hand = 0.22 + 0.23 * sin(t * PI)
				lean = 0.10
			if action == "flask":
				hand = 0.85 * sin(PI * t) + 0.2
				prop.visible = t < 0.55
				prop.position = Vector3(20, 79 + 9 * sin(t * PI), 5)
				prop.rotation.z = t * 1.8
		"executioner":
			lean = -0.18 - step * 0.05
			back = -1.14
			hand = -0.94
			if action in ["arc", "block"]:
				hand = lerpf(-0.88, 1.20, smoothstep(0.03, 0.68, t))
				back = lerpf(-1.09, 0.8, t)
				lean = 0.28 * t
				down = 4 * sin(t * PI)
				if action == "block" and t > 0.45:
					rise = sin(PI * (t - 0.45) / 0.55) * 21
			if action in ["stuck", "land"]:
				hand = -1.09
				back = -0.68
				down = 14
				lean = -0.37 + 0.09 * sin(PI * 2 * t)
			if fall:
				down = 23 * smoothstep(0.04, 0.55, t)
				lean = -0.83 * smoothstep(0.23, 0.82, t)
				hand = -0.72
			block.position = Vector3(25, 7, 2)
		"piper":
			hand = 0.02
			back = -2.7 + 0.45 * step
			nod = -0.14 - step * 0.09
			lean = 0.09 + step * 0.13
			rise = 4 * absf(step)
			if action in ["note", "entrance"]:
				back = -2.5 - 0.35 * sin(t * PI)
				rise += 3 * sin(PI * t)
			if action in ["curtsy", "death"]:
				hand = -0.42 - 0.5 * t
				back = -1.92
				lean = -0.38 - 0.4 * t
				down = 9 + 12 * t
				if fall:
					fore.texture = Cuts.texture("broken_pipe")
					fore.offset = Cuts.offsets.broken_pipe
					prop.visible = true
					prop.position = Vector3(33 + 18 * t, 39 * (1 - t) + 3, 4)
					prop.rotation.z = -t * 2.7
	if UiKit.reduce_motion():
		rise = 0.0
		step *= 0.4
	var hip := 29.0 - down + rise + 1.7 * absf(step)
	if not fall and clock - struck < 0.18 and not UiKit.reduce_motion():
		lean += 0.12
		nod += 0.10
	body.position = Vector3(0, hip, 0)
	body.rotation.z = lean
	trunk.position = Vector3(0, 15, 0.5)
	head.position = Vector3(1, 43 if kind != "piper" else 39, 1)
	head.rotation.z = nod
	if tails:
		tails.rotation.z = 0.14 * step + (0.19 * sin(t * 16.0) if action == "taunt" else 0.0)
	rear.position = Vector3(-9, 33, -1)
	fore.position = Vector3(5, 31, 2)
	if kind == "piper":
		fore.position += Vector3(-5, 7, 0)
		rear.scale = Vector3.ONE * 0.90
	if kind == "executioner":
		trunk.scale = Vector3(1.34, 1.18, 1)
		head.scale = Vector3.ONE * 0.88
		head.position += Vector3(3, 8, 2)
		fore.position += Vector3(3, -5, 0)
		rear.scale = Vector3.ONE * 0.8
	if kind == "doctor" and not open:
		rear.scale = Vector3(0.78, 1, 1)
	for i in cape.size():
		var flank := -1.0 if i == 0 else 1.0
		var spread := sin(PI * clampf(t, 0.0, 1.0)) if action == "vapour" else 0.0
		var panel := cape[i]
		panel.position = Vector3(flank * 9, 31, -1.7)
		panel.scale = Vector3(flank * (0.36 + 0.74 * spread), 1.10, 1)
		panel.rotation.z = flank * (-0.19 + spread * 0.46)
	rear.rotation.z = back
	fore.rotation.z = hand
	for i in 2:
		var sign_leg := -1.0 if i == 0 else 1.0
		legs[i].position = Vector3(sign_leg * 6, hip + 3, -2 - i)
		legs[i].rotation.z = sign_leg * (0.13 + step * (0.68 if kind == "piper" else 0.40)) - (0.8 * t if fall else 0.0)
		legs[i].scale.y = clampf((hip + 2) / 32.0, 0.45, 1.05)
		if fall and kind == "executioner":
			legs[i].rotation.z -= (1.02 if i == 0 else 0.62) * smoothstep(0.0, 0.65, t)
