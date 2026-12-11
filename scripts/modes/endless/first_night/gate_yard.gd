extends Node3D
## The gate's yard at the First Night's east end (docs/adr/0013): the Town's wall
## along the yard's back (field_chunk.gd YARD_WALL_Z, solid there) and its gate,
## shut until the Gatewarden falls. Rain falls in the yard while he is fought.
##
## WORK IN PROGRESS: behaviour only. The wall, gatehouse, gate leaves and rain are
## still to be cut (Opus, woodcut-art skill); until then the gate is an unseen box.

const FieldChunk := preload("res://scripts/town/field_chunk.gd")
const FirstNight := preload("res://scripts/modes/endless/first_night/first_night.gd")

var night: Node
var raining := false
var gate_open := false
var _gate: StaticBody3D


func setup(owner_night: Node) -> void:
	night = owner_night
	name = "GateYard"
	_gate = StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(FieldChunk.YARD_GAP, 4.0, 1.8)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = Vector3(gate_x(), 2.0, wall_z())
	_gate.add_child(cs)
	add_child(_gate)


## Where the yard begins (x).
func yard_x() -> float:
	return FirstNight.YARD * 28.0 - 14.0


## The gate's middle (x), in the last street's middle.
func gate_x() -> float:
	return FirstNight.LAST * 28.0


func wall_z() -> float:
	return FieldChunk.YARD_WALL_Z


func warden_spot() -> Vector3:
	return Vector3(gate_x() - 8.0, 0.0, FirstNight.ROAD_Z - 4.0)


## Where the Gatewarden keeps to: the yard, off its wall.
func fight_rect() -> Rect2:
	return Rect2(Vector2(yard_x() + 2.0, wall_z() + 1.5), Vector2(gate_x() + 12.0 - yard_x() - 2.0, 30.0))


func rain(on: bool) -> void:
	raining = on


func open_gate() -> void:
	gate_open = true
	if is_instance_valid(_gate):
		_gate.queue_free()


## Through the open gate, into the Town.
func through(p: Vector3) -> bool:
	return gate_open and p.z < wall_z() - 1.5 and absf(p.x - gate_x()) < FieldChunk.YARD_GAP
