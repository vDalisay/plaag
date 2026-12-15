## Fire you can see in the medieval town: torches in iron wall brackets,
## pole torches standing in the street, braziers and burning barrels. Each has
## an ink-drawn flame (shaders/ink/ink_flame.gdshader), a small FireLight and
## a smoke vent that the chimney smoke (scripts/world/chimney_smoke.gd) picks
## up with add_vents(). `k` is the prop kit (scripts/town_props.gd).
##
## Torchlight is the one orange in the street (the owner's ask of 2026-12-16): the
## flame is printed after the page so it keeps its orange (vfx_layers.gd TORCH).
## A standing torch, a brazier and a burning barrel also cast a pool on the page:
## their lights join POOL_GROUP, and parchment_overlay.gd hands the nearest to the
## page pass, which lets a faint share of the street's own colour through inside
## each, warmed orange. A torch by a door flickers orange and casts no pool.
class_name FireProps
extends RefCounted

const VfxLayers := preload("res://scripts/vfx/vfx_layers.gd")
const VENT_GROUP := &"fire_smoke_vents"
## The lights whose fire casts a pool of colour on the page (parchment_overlay.gd).
const POOL_GROUP := &"torch_pools"
const INK := Color(0.06, 0.05, 0.04)
const IRON := Color(0.14, 0.13, 0.13)
const WOOD := Color(0.50, 0.42, 0.33)
const PITCH := Color(0.12, 0.09, 0.07)
const EMBER := Color(0.62, 0.12, 0.06)

static var _flame_mat: ShaderMaterial
static var _flame_quad: QuadMesh
static var _wall_bracket: ArrayMesh


## An ink flame `size` (width, height in m) standing on `base` in parent's
## frame. Smoke rises from its tip every `smoke_interval` s at `smoke_size`
## (0: no smoke).
static func flame(parent: Node3D, base: Vector3, size: Vector2, smoke_size := 0.0,
		smoke_interval := 0.5) -> MeshInstance3D:
	if _flame_mat == null:
		_flame_mat = ShaderMaterial.new()
		_flame_mat.shader = preload("res://shaders/ink/ink_flame.gdshader")
		_flame_mat.render_priority = VfxLayers.TORCH
		_flame_quad = QuadMesh.new()
		_flame_quad.size = Vector2(1.0, 1.0)
		_flame_quad.center_offset = Vector3(0, 0.5, 0)
	var mi := MeshInstance3D.new()
	mi.name = "Flame"
	mi.mesh = _flame_quad
	mi.material_override = _flame_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = base
	mi.scale = Vector3(size.x, size.y, 1.0)
	mi.extra_cull_margin = 1.5
	parent.add_child(mi)
	# The vent (a child) also keeps the MeshBatcher off the billboard.
	var vent := Node3D.new()
	vent.name = "SmokeVent"
	vent.position = Vector3(0, 1.12, 0)
	vent.scale = Vector3(1.0 / size.x, 1.0 / size.y, 1.0)
	vent.set_meta(&"size", smoke_size)
	vent.set_meta(&"interval", smoke_interval)
	mi.add_child(vent)
	if smoke_size > 0.0:
		vent.add_to_group(VENT_GROUP)
	return mi


static func _light(parent: Node3D, at: Vector3, light: FireLight, pool := false) -> void:
	light.position = at
	if pool:
		light.add_to_group(POOL_GROUP)
	parent.add_child(light)


## A torch in an iron wall bracket. `c` is on the wall plane, which faces
## +Z in parent's frame.
static func wall_torch(k, parent: Node3D, c: Vector3) -> void:
	# All wall mounts share one iron mesh. The 14 cm ring occupies about
	# six pixels at gameplay zoom, including its outer ink contour.
	if not _wall_bracket:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.append_from(k.box(Vector3(0.16, 0.3, 0.05)), 0, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.025)))
		st.append_from(k.box(Vector3(0.05, 0.05, 0.3)), 0, Transform3D(Basis.IDENTITY, Vector3(0, -0.06, 0.17)))
		var ring: TorusMesh = k.torus(0.07, 0.022)
		ring.rings = 12
		st.append_from(ring, 0, Transform3D(Basis.IDENTITY, Vector3(0, -0.06, 0.33)))
		_wall_bracket = st.commit()
	k.part(parent, _wall_bracket, IRON, c)
	# The torch leans out of its ring.
	k.part(parent, k.cyl(0.035, 0.026, 0.62, 6), WOOD, c + Vector3(0, 0.08, 0.36), Vector3(18, 0, 0))
	k.part(parent, k.cyl(0.062, 0.05, 0.16, 6), PITCH, c + Vector3(0, 0.36, 0.45), Vector3(18, 0, 0))
	flame(parent, c + Vector3(0, 0.4, 0.47), Vector2(0.62, 1.05), 0.85, 0.9)
	_light(parent, c + Vector3(0, 0.75, 0.6), FireLight.wall_torch())


## A pole torch standing in the street: a lashed post with a pitch basket.
static func standing_torch(k, parent: Node3D, pos: Vector3) -> void:
	var h := 2.1
	k.part(parent, k.cyl(0.045, 0.06, h, 6), WOOD, pos + Vector3(0, h * 0.5, 0))
	for y: float in [0.35, h - 0.55, h - 0.22]:
		k.part(parent, k.cyl(0.07, 0.07, 0.06, 6), INK, pos + Vector3(0, y, 0))
	k.part(parent, k.cyl(0.17, 0.08, 0.26, 8), PITCH, pos + Vector3(0, h + 0.1, 0))
	k.part(parent, k.cyl(0.18, 0.18, 0.035, 8), IRON, pos + Vector3(0, h + 0.22, 0))
	flame(parent, pos + Vector3(0, h + 0.14, 0), Vector2(0.72, 1.25), 0.9, 0.85)
	_light(parent, pos + Vector3(0, h + 0.6, 0), FireLight.pole_torch(), true)


## An iron fire bowl on three legs.
static func brazier(k, parent: Node3D, pos: Vector3) -> void:
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		var dir := Vector3(sin(a), 0, cos(a))
		k.strip(parent, pos + dir * 0.36, pos + dir * 0.2 + Vector3(0, 0.82, 0), 0.05, IRON)
	k.part(parent, k.cyl(0.44, 0.24, 0.3, 10), IRON, pos + Vector3(0, 0.92, 0))
	k.part(parent, k.cyl(0.45, 0.45, 0.04, 10), INK, pos + Vector3(0, 1.07, 0))
	k.part(parent, k.cyl(0.38, 0.38, 0.05, 10), EMBER, pos + Vector3(0, 1.06, 0))
	flame(parent, pos + Vector3(0, 1.0, 0), Vector2(1.25, 1.6), 1.15, 0.7)
	_light(parent, pos + Vector3(0, 1.7, 0), FireLight.brazier(), true)


## A barrel with a fire burning in it (the poor quarters' brazier).
static func fire_barrel(k, parent: Node3D, pos: Vector3) -> void:
	k.barrel(parent, pos)
	k.part(parent, k.cyl(0.38, 0.38, 0.04, 10), EMBER, pos + Vector3(0, 1.13, 0))
	flame(parent, pos + Vector3(0, 1.08, 0), Vector2(1.1, 1.4), 1.15, 0.7)
	_light(parent, pos + Vector3(0, 1.75, 0), FireLight.brazier(), true)
