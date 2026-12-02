## How high the dead lie, over the whole street: a small height map that repeats
## every SPAN metres, so it follows the Lead Rat anywhere. Whoever lays a body
## stamps it here and takes the stamp out again once the body is gone. The rat
## shader reads the map per vertex, so followers climb over heaps instead of
## running inside them; height() is the same for the Lead Rat.
extends RefCounted

const CELLS := 256
const CELL := 0.5
const SPAN := CELLS * CELL
## Top of a heap, however many bodies lie in it.
const MOST := 0.95
const STAMP := 0.95
const RATE := 1.0 / 12.0

var texture: ImageTexture
var _sum := PackedFloat32Array()
var _bytes := PackedByteArray()
var _image: Image
var _dirty := false
var _left := 0.0


func _init() -> void:
	_sum.resize(CELLS * CELLS)
	_bytes.resize(CELLS * CELLS)
	_image = Image.create_from_data(CELLS, CELLS, false, Image.FORMAT_R8, _bytes)
	texture = ImageTexture.create_from_image(_image)


## Lays (`amount` 1) or takes away (-1) a body's half at `at`.
func stamp(at: Vector3, amount: float) -> void:
	var reach := ceili(STAMP / CELL)
	var cx := floori(at.x / CELL)
	var cz := floori(at.z / CELL)
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var off := Vector2((cx + dx + 0.5) * CELL - at.x, (cz + dz + 0.5) * CELL - at.z).length()
			if off >= STAMP:
				continue
			var i := posmod(cz + dz, CELLS) * CELLS + posmod(cx + dx, CELLS)
			_sum[i] = maxf(0.0, _sum[i] + amount * (1.0 - off / STAMP) * 1.5)
			_bytes[i] = int(minf(1.0, 0.38 * minf(_sum[i], 1.0) + 0.15 * maxf(0.0, _sum[i] - 1.0)) * 255.0)
	_dirty = true


func update(delta: float) -> void:
	_left -= delta
	if not _dirty or _left > 0.0:
		return
	_left = RATE
	_dirty = false
	_image.set_data(CELLS, CELLS, false, Image.FORMAT_R8, _bytes)
	texture.update(_image)


## About how many bodies lie over each other here.
func depth(at: Vector3) -> float:
	return _sum[posmod(floori(at.z / CELL), CELLS) * CELLS + posmod(floori(at.x / CELL), CELLS)] * 0.8


func height(at: Vector3) -> float:
	var x := at.x / CELL - 0.5
	var z := at.z / CELL - 0.5
	var ix := floori(x)
	var iz := floori(z)
	var fx := x - ix
	var fz := z - iz
	var a := lerpf(_at(ix, iz), _at(ix + 1, iz), fx)
	var b := lerpf(_at(ix, iz + 1), _at(ix + 1, iz + 1), fx)
	return lerpf(a, b, fz) * MOST


func _at(x: int, z: int) -> float:
	return _bytes[posmod(z, CELLS) * CELLS + posmod(x, CELLS)] / 255.0
