extends RefCounted
## The announcement of an Exterminator whose own page is not cut yet: the head
## plate (plates.gd) at the size of the page. Black wood; his head from
## portraits.gd struck on big and settling, rays of the hunter's ink breaking out
## behind it; his name under it. It tears down the middle and the halves fall
## away. Each kind has a file of its own that names its head (quarantine_master.gd
## and the rest), so its own page can take its place one at a time; what is to be
## drawn is listed in docs/work/modes/endless/harbour_hunt/HULL.md, "Art needed".

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const Portraits := preload("res://scripts/modes/endless/bosses/portraits.gd")
const END := 2.6
const TEAR := 2.24
const STILL := 1.5
const EYE := Vector2(0, 296)
const SIZE := 5.0


static func page(k: Cutter, t: float, f: int, head: String) -> void:
	var b := f / 3
	k.sheet(Cutter.INK)
	# The rays break out from behind him, past their stop, then stand and shiver.
	if t >= 0.17:
		var far: float = k.pose(t, 0.17, [0.4, 0.76, 1.08, 1.0])
		k.rays(EYE, 150.0, 900.0 * far, 34, 3.0 + b % 2 * 0.02, Cutter.FOE, 0.0, TAU, 0.85)
	# The head is struck on: in big, past its stop, and still; the blow jolts it.
	var grow: float = k.pose(t, 0.0, [1.24, 1.1, 0.97, 1.0])
	var jolt := Vector2.ZERO
	if t >= 0.17 and t < 0.42:
		jolt = Vector2(Cutter.roll(f, 3.0) - 0.5, Cutter.roll(f, 5.0) - 0.5) * 18.0
	_head(k, head, EYE + jolt, SIZE * grow)
	if t >= 0.75:
		k.name_at(Vector2(0, 652), k.pose(t, 0.75, [130.0, 98.0, 104.0, 100.0]), 0.0)


## His head as the HUD prints it: the black mass in a bone line, then bone, then
## ink, then the hunter's ink.
static func _head(k: Cutter, head: String, at: Vector2, size: float) -> void:
	if not Portraits.HEADS.has(head):
		return
	k.push(at, 0.0, Vector2(size, size))
	for layer: Array in Portraits.HEADS[head]:
		var d: String = layer[1]
		match str(layer[0]):
			"k":
				k.path(d, Cutter.INK, 1.2, Cutter.WHITE)
			"b":
				k.path(d, Cutter.WHITE)
			"i":
				k.path(d, Cutter.INK)
			"e":
				k.path(d, Cutter.FOE)
	k.pop()


# ------------------------------------------------------------------ how it goes
## Torn down the middle: two halves with a ragged seam between them.
static func pieces(half: float) -> Array:
	var left := [Vector2(-half - 60, -60), Vector2(6, -60)]
	var right := [Vector2(half + 60, 780), Vector2(half + 60, -60), Vector2(6, -60)]
	var seam := []
	for i in 8:
		seam.append(Vector2(-46 + 24.0 * Cutter.roll(i, 2.0), 20 + i * 100))
		seam.append(Vector2(44 - 24.0 * Cutter.roll(i, 5.0), 66 + i * 100))
	left.append_array(seam)
	left.append(Vector2(-half - 60, 780))
	right.append_array(seam)
	return [left, right]


static func behind(_t: float) -> int:
	return -1


static func away(i: int, t: float, half: float) -> Transform2D:
	if t < TEAR:
		return Transform2D.IDENTITY
	var side := -1.0 if i == 0 else 1.0
	var u := floorf((t - TEAR) * 12.0 + 1.01) / 12.0 / (END - TEAR)
	return Transform2D(side * -0.10 * u, Vector2(side * half * 1.2 * u * u, -120.0 * u))
