extends "res://scripts/modes/endless/bosses/hunt.gd"
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const REACH := 5.3
const HALF := 0.78
var score: MeshInstance3D
var scored := PackedVector3Array()
var scored_at := Vector3.INF
var leap_from := Vector3.ZERO
var block_mark: Node3D
var edge: MeshInstance3D
var stroke_frame := -1


func _build() -> void:
	super()
	if figure:
		score = Marks.band(self)
		edge = Marks.band(self)
		block_mark = Marks.token(self, "block", 0.07)
		block_mark.hide()


func attack_reach() -> float:
	return REACH


func travel(delta: float, lead: Node3D) -> void:
	var distance := flat_dist(global_position, lead.global_position)
	approach(lead.global_position, 5.0 if distance > 12 else walk_speed, delta)
	if score and scored_at.distance_to(global_position) > 0.48:
		scored_at = global_position
		var point := flat(global_position) - heading * 0.7 + heading.cross(Vector3.UP) * 1.2
		scored.append(point + Vector3.UP * 0.10)
		if scored.size() > 12:
			scored.remove_at(0)
		Marks.stroke(score, scored, 0.10, Color("221c17"), Marks.over_crowd(self))


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "land":
			beat_count = 0
			enter("walk", 1.3)
		"walk":
			if flat_dist(global_position, target_at) > 8.5:
				enter("walk", 0.4)
				return
			aim(target_at)
			if beat_count < 3:
				beat_count += 1
				enter("arc", 1.1 if beat_count == 1 else 0.86)
				arc(REACH, HALF)
			else:
				leap_from = global_position
				focus = leap_from + flat(focus - leap_from).limit_length(6.5)
				if not _clear(leap_from, focus):
					focus = leap_from
				enter("block", 1.55)
				circle(focus, 2.65)
				if block_mark:
					block_mark.global_position = focus + Vector3.UP * 0.25
					block_mark.show()
		"arc":
			get_parent().squares.fell(get_parent(), func(p: Vector3): return flat_dist(p, position) < REACH + 2.0 and heading.dot(flat(p - position).normalized()) > cos(HALF))
			if colony:
				Impact.sweep(colony, global_position, REACH, REACH + 1.4, 6.0, 1.0, heading, HALF, true, "executioner_arc", self)
			enter("stuck", 1.6 if beat_count == 3 else 0.95, true)
		"stuck":
			enter("walk", 1.45 if beat_count == 3 else 0.6)
		"block":
			if colony:
				Impact.boom(colony, focus, 2.65, 4.7, 8.0, 1.35, -1, true, "impact", self)
			if block_mark:
				block_mark.hide()
			enter("land", 3.3, true)


func during(_delta: float, _lead: Node3D) -> void:
	if edge:
		var cutting := action == "stuck" and duration - remaining < 0.38
		edge.visible = cutting
		var frame := floori(age * 12)
		if cutting and frame != stroke_frame:
			stroke_frame = frame
			var ran := clampf((duration - remaining) / 0.38, 0, 1)
			var rim := PackedVector3Array()
			for i in 12:
				var u := float(i) / 11.0
				var angle := lerpf(-HALF, HALF, lerpf(ran * 0.76, 1.0, u))
				if beat_count % 2:
					angle = -angle
				rim.append(
					(
						global_position
						+ heading.rotated(Vector3.UP, angle) * (REACH - 0.18 * sin(u * PI))
						+ Vector3.UP * (0.16 + 0.75 * (1 - u))
					)
				)
			Marks.stroke(edge, rim, 0.16 * (1.0 - ran) + 0.04, Pigment.KEY, Marks.over_crowd(self))
	if action == "block":
		var t := smoothstep(0.47, 0.94, 1.0 - remaining / duration)
		global_position = leap_from.lerp(focus, t)


func _on_beaten() -> void:
	super()
	if block_mark:
		block_mark.hide()
		edge.hide()
