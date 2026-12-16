extends "res://scripts/modes/endless/bosses/hunt.gd"
## The Pits' single blows and throws. The ordinary Hunt clock owns their
## warnings, including pauses and cancellation by pursuit, a Ward or death.
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const HarbourMark := preload("res://scripts/modes/endless/bosses/harbour_mark.gd")
var landings: Array[DangerZone] = []
var flights: Array[Node3D] = []
var released_at: Vector3


func mark_landing(at: Vector3, radius: float, delay := 0.0) -> void:
	var mark := world_zone("Landing", at)
	mark.set_meta(&"priority_telegraph", true)
	mark.set_circle(at, radius, duration + delay)
	landings.append(mark)


func clear_zone() -> void:
	super()
	for mark in landings:
		if is_instance_valid(mark):
			mark.retire()
	landings.clear()
	for token in flights:
		if is_instance_valid(token):
			token.hide()
			token.queue_free()
	flights.clear()


func strike_mark(lead: Node3D, mark: DangerZone) -> void:
	smash(mark)
	if colony:
		if mark is HarbourMark:
			colony.kill_followers_where(mark.danger_contains)
		else:
			colony.kill_followers_in_circle(mark.danger_center, mark.danger_radius)
	if mark.danger_contains(lead.global_position):
		lead.hit(1.0, mark.danger_center, kind, self)


func land(lead: Node3D, at: Vector3, strength: float, ahead: Vector3) -> void:
	Impact.land(lead, at, strength, ahead)
	Impact.jolt(lead, at, strength * 2.0)


## Read the release point after Hunt has put this tick's drawing on the page.
func _physics_process(delta: float) -> void:
	super(delta)
	if figure and not is_beaten:
		fly()


func fly() -> void:
	pass
