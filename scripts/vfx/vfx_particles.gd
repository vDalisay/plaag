## One particle pool: a MultiMeshInstance3D (one draw call) with per-instance
## colours, `cap` slots, live particles packed in [0, n) and swap-removed when
## they die. When the pool is full the oldest particle (by life fraction) is
## recycled. Particles are opaque meshes, so the parchment shader outlines them;
## they grow in, hold and shrink to nothing (no alpha). The stepping is native
## (native/src/ink_motes.cpp): emit() starts one, update(delta) is called by the
## Vfx node with the scaled delta and flush() before each drawn frame.
extends InkMotes

## Size over life: PUFF swells in and shrinks from 45%; DROP pops in, holds
## and shrinks from 55%; TICK holds to 50% then shrinks; FLAME is a puff
## whose height flickers.
enum Life { PUFF, DROP, TICK, FLAME }

var mmi: MultiMeshInstance3D
var mm: MultiMesh
var cap := 0


func _init(parent: Node3D, pool_name: String, mesh: Mesh, material: Material, capacity: int, is_oriented: bool) -> void:
	cap = capacity
	mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = cap
	mm.visible_instance_count = 0
	mmi = MultiMeshInstance3D.new()
	mmi.name = pool_name
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = AABB(Vector3(-300, -20, -300), Vector3(600, 80, 600))
	mm.custom_aabb = mmi.custom_aabb
	parent.add_child(mmi)
	setup(mm, is_oriented)


func set_full(full: bool) -> void:
	limit = cap if full else maxi(1, cap / 2)
