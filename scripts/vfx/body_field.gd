## How high the dead lie, over the whole street: a small height map that repeats
## every SPAN metres, so it follows the Lead Rat anywhere. Whoever lays a body
## stamps it here and takes the stamp out again once the body is gone. The rat
## shader reads the map per vertex, so followers climb over heaps instead of
## running inside them; height() is the same for the Lead Rat.
extends StreetHeap

const CELLS := 256
const CELL := 0.5
const SPAN := CELLS * CELL
## Top of a heap, however many bodies lie in it.
const MOST := 0.95
const STAMP := 0.95
const RATE := 1.0 / 12.0

var texture: ImageTexture
var _image: Image
var _left := 0.0


func _init() -> void:
	setup_heap(CELLS, CELL, STAMP)
	_image = Image.create_from_data(CELLS, CELLS, false, Image.FORMAT_R8, heap_bytes())
	texture = ImageTexture.create_from_image(_image)


func update(delta: float) -> void:
	_left -= delta
	if not heap_dirty() or _left > 0.0:
		return
	_left = RATE
	_image.set_data(CELLS, CELLS, false, Image.FORMAT_R8, heap_bytes())
	texture.update(_image)


func height(at: Vector3) -> float:
	var x := at.x / CELL - 0.5
	var z := at.z / CELL - 0.5
	var ix := floori(x)
	var iz := floori(z)
	var fx := x - ix
	var fz := z - iz
	var a := lerpf(sample_height(ix, iz), sample_height(ix + 1, iz), fx)
	var b := lerpf(sample_height(ix, iz + 1), sample_height(ix + 1, iz + 1), fx)
	return lerpf(a, b, fz) * MOST
