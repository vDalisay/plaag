extends RefCounted
## What carries a board in the yards of a run, and the board broken. The places
## themselves are cut in site_meshes.gd.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Block := Shrouds.Block
const BONE := Color("f4e6c3")
const INK := Color("191512")

static func bind(figures: Node, dark: Block, pale: Block, red: Block, width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	dark.commit(mesh, figures.ink(Color.WHITE, BONE, width))
	if pale:
		pale.commit(mesh, figures.ink(Color.WHITE, INK, width * 0.5))
	if red:
		red.commit(mesh, figures.flat(Color.WHITE))
	return mesh


static func pole(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	dark.box(Vector3.ZERO, Vector3.ONE, Basis.IDENTITY, INK)
	return bind(figures, dark, null, null, 0.04)


## The actual yard board in two splinters, face up in the mud. The two
## halves share the same crooked crack and print, but settle at different angles.
static func broken_board(figures: Node, print_: Texture2D) -> ArrayMesh:
	var ink: StandardMaterial3D = figures.flat(Color.WHITE)
	ink.albedo_texture = print_
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	ink.alpha_scissor_threshold = 0.46
	var wood := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	wood.set_material(ink)
	var seam := [0.51, 0.43, 0.55, 0.46, 0.53, 0.45]
	for side in 2:
		var hand := -1.0 if side == 0 else 1.0
		var twist := Basis(Vector3.UP, 0.14 * hand) * Basis(Vector3.RIGHT, -0.13 if side == 0 else 0.28)
		for k in range(seam.size() - 1):
			var top := k / 5.0
			var foot := (k + 1) / 5.0
			var quad := [Vector2(side, top), Vector2(seam[k], top), Vector2(seam[k + 1], foot), Vector2(side, foot)]
			for index in [0, 1, 2, 0, 2, 3]:
				var uv: Vector2 = quad[index]
				var p := Vector3((uv.x - 0.5) * 2.45, 0, (uv.y - 0.5) * 2.65)
				wood.set_uv(uv)
				wood.set_normal(twist * Vector3.UP)
				wood.add_vertex(twist * p + Vector3(hand * 0.19, 0.66, side * 0.20))
	return wood.commit()
