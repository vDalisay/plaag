## Loads, caches, and shader-harmonizes glTF models from the Medieval Village
## MegaKit and Fantasy Props MegaKit so they pair seamlessly with the dark
## gothic woodcut shader (parchment_ink.gdshader).
##
## Structural wood/plaster/brick/tile textures are subtly desaturated below the
## shader's accent_saturation_threshold while preserving all normal maps and
## value contrast, keeping saturated red strictly for the plague and warm amber
## for lanterns/windows.
class_name MedievalAssets
extends RefCounted

const Props := preload("res://scripts/town_props.gd")

const VILLAGE := "res://Assets/Medieval Village MegaKit[Standard]/glTF/"
const PROPS := "res://Assets/Fantasy Props MegaKit[Standard]/Exports/glTF/"

const PATHS := {
	# Architecture (each wall module is 2.0u wide x 3.12u tall, centered on X=0)
	&"wall_plaster": VILLAGE + "Wall_Plaster_Straight.gltf",
	&"wall_woodgrid": VILLAGE + "Wall_Plaster_WoodGrid.gltf",
	&"wall_brick": VILLAGE + "Wall_UnevenBrick_Straight.gltf",
	&"wall_door_plaster": VILLAGE + "Wall_Plaster_Door_RoundInset.gltf",
	&"wall_door_brick": VILLAGE + "Wall_UnevenBrick_Door_Round.gltf",
	&"wall_win_plaster": VILLAGE + "Wall_Plaster_Window_Wide_Round.gltf",
	&"wall_win_flat": VILLAGE + "Wall_Plaster_Window_Wide_Flat.gltf",
	&"wall_win_brick": VILLAGE + "Wall_UnevenBrick_Window_Wide_Round.gltf",
	&"door_round": VILLAGE + "Door_1_Round.gltf",
	&"window_round": VILLAGE + "Window_Wide_Round1.gltf",
	&"window_flat": VILLAGE + "Window_Wide_Flat1.gltf",
	&"shutters_open": VILLAGE + "WindowShutters_Wide_Round_Open.gltf",
	&"corner_wood": VILLAGE + "Corner_Exterior_Wood.gltf",
	&"corner_brick": VILLAGE + "Corner_Exterior_Brick.gltf",
	&"balcony": VILLAGE + "Balcony_Cross_Straight.gltf",
	&"roof_4x6": VILLAGE + "Roof_RoundTiles_4x6.gltf",
	&"roof_4x8": VILLAGE + "Roof_RoundTiles_4x8.gltf",
	&"roof_6x8": VILLAGE + "Roof_RoundTiles_6x8.gltf",
	&"roof_dormer": VILLAGE + "Roof_Dormer_RoundTile.gltf",
	&"chimney": VILLAGE + "Prop_Chimney.gltf",
	&"chimney2": VILLAGE + "Prop_Chimney2.gltf",
	&"vine1": VILLAGE + "Prop_Vine1.gltf",
	&"vine2": VILLAGE + "Prop_Vine2.gltf",
	&"fence_wood": VILLAGE + "Prop_WoodenFence_Single.gltf",
	&"fence_metal": VILLAGE + "Prop_MetalFence_Simple.gltf",
	&"wagon": VILLAGE + "Prop_Wagon.gltf",
	# Street & market props (Fantasy Props MegaKit)
	&"barrel": PROPS + "Barrel.gltf",
	&"barrel_apples": PROPS + "Barrel_Apples.gltf",
	&"crate": PROPS + "Crate_Wooden.gltf",
	&"crate_metal": PROPS + "Crate_Metal.gltf",
	&"stall": PROPS + "Stall_Empty.gltf",
	&"stall_cart": PROPS + "Stall_Cart_Empty.gltf",
	&"lantern_wall": PROPS + "Lantern_Wall.gltf",
	&"bag": PROPS + "Bag.gltf",
	&"bench": PROPS + "Bench.gltf",
	&"cage": PROPS + "Cage_Small.gltf",
	&"cauldron": PROPS + "Cauldron.gltf",
	&"bucket": PROPS + "Bucket_Wooden_1.gltf",
	&"banner": PROPS + "Banner_1.gltf",
	&"rubble": PROPS + "Vase_Rubble_Medium.gltf",
}

## Static cache across rounds so glTF scenes & harmonized materials load once.
static var _scenes := {}
static var _mats := {}  # "mat_id|tone" -> StandardMaterial3D


static func has_asset(key: StringName) -> bool:
	var p: String = PATHS.get(key, "")
	return not p.is_empty() and ResourceLoader.exists(p)


static func _scene(key: StringName) -> PackedScene:
	if _scenes.has(key):
		return _scenes[key] as PackedScene
	var p: String = PATHS.get(key, "")
	if p.is_empty() or not ResourceLoader.exists(p):
		_scenes[key] = null
		return null
	var ps := ResourceLoader.load(p) as PackedScene
	_scenes[key] = ps
	return ps


## Spawns a cached MegaKit glTF model under `parent` with shader-harmonized
## desaturated gothic materials. Returns the spawned Node3D (or null if missing).
static func spawn(parent: Node3D, key: StringName, pos := Vector3.ZERO, rot_deg := Vector3.ZERO,
		scl := Vector3.ONE, tone := &"stone") -> Node3D:
	var ps := _scene(key)
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = scl
	_harmonize_tree(inst, tone)
	parent.add_child(inst)
	return inst


static func _harmonize_tree(root: Node3D, tone: StringName) -> void:
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var orig := mi.get_active_material(s) as StandardMaterial3D
			mi.set_surface_override_material(s, _harmonize_mat(orig, tone))


## Harmonizes MegaKit materials to crisp hand-inked woodcut pigments:
## strips noisy photo-albedo grain and softens normal maps so MegaKit geometry
## silhouettes & beams are inked cleanly by parchment_ink.gdshader without
## muddy PBR speckling.
static func _harmonize_mat(orig: StandardMaterial3D, tone: StringName) -> StandardMaterial3D:
	var id := orig.get_instance_id() if orig != null else 0
	var key := "%d|%s" % [id, tone]
	if _mats.has(key):
		return _mats[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.roughness = 0.96
	var base := Color(0.64, 0.58, 0.50)
	match tone:
		&"roof_dark":
			base = Color(0.30, 0.27, 0.24)
		&"roof_slum":
			base = Color(0.24, 0.21, 0.18)
		&"roof_slate":
			base = Color(0.34, 0.38, 0.42)
		&"wood":
			base = Color(0.44, 0.37, 0.30)
		&"slum_wood":
			base = Color(0.30, 0.25, 0.20)
		&"plaster":
			base = Color(0.84, 0.79, 0.70)
		&"plaster_grime":
			base = Color(0.56, 0.50, 0.42)
		&"slum_plaster":
			base = Color(0.46, 0.41, 0.34)
		&"brick":
			base = Color(0.58, 0.50, 0.43)
		&"vine":
			base = Color(0.30, 0.44, 0.26)
		&"iron":
			base = Color(0.16, 0.15, 0.15)
		&"lantern":
			base = Color(0.22, 0.20, 0.18)
	if orig != null:
		# Subtle geometric normal relief only (prevents noisy PBR micro-speckle in the woodcut shader).
		if orig.normal_enabled and orig.normal_texture != null:
			m.normal_enabled = true
			m.normal_texture = orig.normal_texture
			m.normal_scale = orig.normal_scale * 0.22
		# Preserve subtle tonal hierarchy between sub-materials (e.g. dark timber trim vs pale plaster).
		var c := orig.albedo_color
		var lum := clampf(c.r * 0.299 + c.g * 0.587 + c.b * 0.114, 0.25, 1.0)
		# Keep distinct darker trim surfaces clearly darker than wall fill for woodcut contrast.
		var val_scale := lerpf(0.68, 1.08, lum)
		m.albedo_color = Color(base.r * val_scale, base.g * val_scale, base.b * val_scale)
	else:
		m.albedo_color = base
	_mats[key] = m
	return m


## What the slate roofs are drawn in.
static func roof_slates() -> Array:
	return _mats.keys().filter(func(k: String) -> bool: return k.ends_with("|roof_slate")).map(func(k: String) -> Material: return _mats[k])


## Builds a modular medieval house from MegaKit glTF pieces under a new Node3D
## root at `pos` with yaw `rot_y` (facade faces local +Z, ridge along local X).
## Slums houses are deliberately squat, crooked, boarded-up, soot-grimed hovels;
## Merchant houses are tall, straight, well-lit half-timbered townhouses.
static func build_house(parent: Node3D, kit: Props, pos: Vector3, rot_y: float,
		bays_x: int, depth_bays: int, stories: int, style: String, visual_stage: int,
		rng: RandomNumberGenerator) -> Dictionary:
	var root := kit.node(parent, pos, rot_y)
	var is_merchant := style == "merchant"
	var length := float(bays_x) * 2.0
	var depth := float(depth_bays) * 2.0
	var floor_h := 3.12 if is_merchant else 2.68
	var top := floor_h * float(stories)
	var door_bay := rng.randi_range(0, bays_x - 1)
	var wall_tone := &"plaster" if is_merchant else (&"plaster_grime" if visual_stage >= 2 else &"slum_plaster")
	var wood_tone := &"wood" if is_merchant else &"slum_wood"
	var ground_brick := is_merchant or (visual_stage >= 2 and rng.randf() < 0.25)
	var roof_tone := &"roof_slate" if is_merchant else &"roof_slum"

	# Subtle ramshackle lean on slum hovels so they visibly sag and look crooked!
	var slum_lean := rng.randf_range(-1.9, 1.9) if not is_merchant else 0.0
	var structure := Node3D.new()
	structure.name = "Structure"
	structure.rotation_degrees = Vector3(rng.randf_range(-1.0, 1.0) if not is_merchant else 0.0, 0.0, slum_lean)
	root.add_child(structure)

	# Grounding plinth (clean stone for merchant, uneven muddy foundation for slums)
	kit.part(structure, kit.box(Vector3(length + 0.18, 0.26, depth + 0.18)),
		Props.STONE if is_merchant else Props.WOOD, Vector3(0, 0.13, 0))

	# Build each storey's 4 walls from modular 2u MegaKit wall sections.
	var wall_y_scale := floor_h / 3.05
	for st in stories:
		var y := float(st) * floor_h
		var jetty := (0.30 if is_merchant else 0.16) if (st >= 1) else 0.0
		var fz := depth * 0.5 + jetty
		var bz := -depth * 0.5
		var tone := &"brick" if (st == 0 and ground_brick) else wall_tone

		# Front (+Z) & Back (-Z) walls
		for b in bays_x:
			var cx := -length * 0.5 + (float(b) + 0.5) * 2.0
			var front_key := &"wall_plaster"
			if st == 0 and b == door_bay:
				front_key = &"wall_door_brick" if ground_brick else &"wall_door_plaster"
			elif st == 0:
				front_key = &"wall_win_brick" if ground_brick else (&"wall_win_plaster" if (is_merchant or rng.randf() < 0.65) else &"wall_woodgrid")
			else:
				front_key = &"wall_win_plaster" if rng.randf() < (0.78 if is_merchant else 0.45) else &"wall_woodgrid"
			spawn(structure, front_key, Vector3(cx, y, fz), Vector3.ZERO, Vector3(1.0, wall_y_scale, 1.0), tone)
			if st == 0 and b == door_bay:
				spawn(structure, &"door_round", Vector3(cx - 0.52, y, fz - 0.06), Vector3.ZERO, Vector3(1.0, wall_y_scale, 1.0), wood_tone)
			elif front_key in [&"wall_win_plaster", &"wall_win_brick"]:
				var wy := y + 1.05 * wall_y_scale
				var boarded := (not is_merchant) and rng.randf() < (0.68 if visual_stage <= 1 else 0.35)
				if boarded:
					# Dark hollow opening boarded up with crooked nailed planks!
					kit.part(structure, kit.box(Vector3(0.84, 0.96 * wall_y_scale, 0.08)), Props.INK,
						Vector3(cx, wy + 0.45 * wall_y_scale, fz - 0.04))
					for pk in [-1.0, 1.0]:
						kit.part(structure, kit.box(Vector3(1.12, 0.16, 0.09)), Props.TIMBER,
							Vector3(cx, wy + (0.36 + pk * 0.20) * wall_y_scale, fz + 0.08),
							Vector3(0, 0, pk * rng.randf_range(12.0, 26.0)))
				else:
					spawn(structure, &"window_round", Vector3(cx, wy, fz), Vector3.ZERO, Vector3(1.0, wall_y_scale, 1.0), wood_tone)
					var is_lit := rng.randf() < (0.68 if is_merchant else 0.18)
					kit.part(structure, kit.box(Vector3(0.76, 0.92 * wall_y_scale, 0.08)),
						Props.AMBER if is_lit else Props.INK,
						Vector3(cx, wy + 0.48 * wall_y_scale, fz - 0.08), Vector3.ZERO, Vector3.ONE,
						(Props.WINDOW_LIGHT if is_merchant else Props.WINDOW_LIGHT * 0.65) if is_lit else 0.0)
					if is_merchant:
						spawn(structure, &"shutters_open", Vector3(cx, wy, fz + 0.04), Vector3.ZERO, Vector3(1.0, wall_y_scale, 1.0), wood_tone)
			# Back wall (plain / timber)
			var back_key := &"wall_brick" if (st == 0 and ground_brick) else (&"wall_plaster" if is_merchant else &"wall_woodgrid")
			spawn(structure, back_key, Vector3(cx, y, bz), Vector3(0, 180, 0), Vector3(1.0, wall_y_scale, 1.0), tone)

		# Left (-X) & Right (+X) side walls
		for b in depth_bays:
			var cz := -depth * 0.5 + (float(b) + 0.5) * 2.0 + jetty * 0.5
			var side_key := &"wall_brick" if (st == 0 and ground_brick) else &"wall_woodgrid"
			spawn(structure, side_key, Vector3(-length * 0.5, y, cz), Vector3(0, -90, 0), Vector3(1.0, wall_y_scale, 1.0), tone)
			spawn(structure, side_key, Vector3(length * 0.5, y, cz), Vector3(0, 90, 0), Vector3(1.0, wall_y_scale, 1.0), tone)

		# Exterior corner beams
		var corner_key := &"corner_brick" if (st == 0 and ground_brick) else &"corner_wood"
		for sx: float in [-1.0, 1.0]:
			for sz_v: float in [bz, fz]:
				spawn(structure, corner_key, Vector3(sx * length * 0.5, y, sz_v), Vector3.ZERO, Vector3(1.0, wall_y_scale, 1.0), wood_tone)

		# Merchant upper balconies
		if is_merchant and st == 1 and rng.randf() < 0.55:
			var bx := -length * 0.5 + (float(door_bay) + 0.5) * 2.0
			spawn(structure, &"balcony", Vector3(bx, y, fz + 0.45), Vector3.ZERO, Vector3.ONE, wood_tone)

	# Pitched MegaKit tiled roof (slums roofs are flatter, slightly skewed & patched with dark planks!)
	var roof_key := &"roof_4x6"
	var r_sx := 1.0
	var r_sz := 1.0
	if bays_x >= 4 and depth_bays >= 3:
		roof_key = &"roof_6x8"
	elif bays_x >= 4:
		roof_key = &"roof_4x8"
	else:
		roof_key = &"roof_4x6"
		r_sx = length / 6.0
		r_sz = depth / 4.0
	var jetty_top := (0.30 if is_merchant else 0.16) if stories >= 2 else 0.0
	var roof_rot := Vector3(rng.randf_range(-2.2, 2.2) if not is_merchant else 0.0, 90.0,
		rng.randf_range(-2.4, 2.4) if not is_merchant else 0.0)
	var roof_h_scl := 1.0 if is_merchant else rng.randf_range(0.72, 0.86)
	spawn(structure, roof_key, Vector3(0, top - 0.08, jetty_top * 0.5), roof_rot,
		Vector3(r_sz * 1.03, roof_h_scl, r_sx * 1.03), roof_tone)

	# Slums roof patches & squalid side-wall lean-to junk (bags, broken boards)
	if not is_merchant:
		for _p in rng.randi_range(1, 2):
			var px := rng.randf_range(-length * 0.32, length * 0.32)
			var pz := rng.randf_range(-depth * 0.25, depth * 0.25)
			kit.part(structure, kit.box(Vector3(rng.randf_range(0.9, 1.5), 0.14, rng.randf_range(0.8, 1.2))),
				Props.TIMBER, Vector3(px, top + 0.72, pz), Vector3(24.0 * signf(pz + 0.01), rng.randf_range(-10, 10), 0))
		if rng.randf() < 0.65:
			var jx := rng.randf_range(-length * 0.36, length * 0.36)
			spawn(root, &"bag" if rng.randf() < 0.6 else &"rubble",
				Vector3(jx, 0.0, depth * 0.5 + 0.42), Vector3(0, rng.randf() * 360.0, 0), Vector3.ONE * 0.9, &"slum_wood")

	# Chimney (crooked in slums)
	var has_chimney := rng.randf() < (0.65 if is_merchant else 0.45)
	var chim_local := Vector3(NAN, 0, 0)
	if has_chimney:
		var cx := rng.randf_range(-length * 0.28, length * 0.28)
		var cz := -depth * 0.18
		var c_rot := Vector3(rng.randf_range(-4.0, 4.0), 0, rng.randf_range(-5.0, 5.0)) if not is_merchant else Vector3.ZERO
		spawn(structure, &"chimney" if rng.randf() < 0.6 else &"chimney2",
			Vector3(cx, top + 0.45, cz), c_rot, Vector3.ONE * (1.0 if is_merchant else 0.82), &"brick")
		chim_local = Vector3(cx, top + 3.4, cz)

	# Heavy creeping vines & rot on slum hovels
	if not is_merchant and rng.randf() < 0.75:
		var vx := rng.randf_range(-length * 0.35, length * 0.35)
		spawn(structure, &"vine1" if rng.randf() < 0.5 else &"vine2",
			Vector3(vx, minf(top, 2.5), depth * 0.5 + 0.14), Vector3.ZERO, Vector3.ONE, &"vine")

	# Wall torches in iron brackets: one by most Merchant doors, some in the Slums.
	# A hash of the position, not `rng`: the layout RNG must not shift.
	var torch_roll := fposmod(sin(pos.x * 12.9898 + pos.z * 78.233) * 43758.5453, 1.0)
	if torch_roll < (0.85 if is_merchant else 0.4):
		var bw := length / float(bays_x)
		var door_x := -length * 0.5 + (float(door_bay) + 0.5) * bw
		var side := 1.0 if door_bay < bays_x - 1 else -1.0
		var lx := clampf(door_x + side * 0.95, -length * 0.5 + 0.45, length * 0.5 - 0.45)
		FireProps.wall_torch(kit, structure, Vector3(lx, 1.95, depth * 0.5 + 0.06))

	return {
		"root": root,
		"length": length,
		"depth": depth,
		"top": top,
		"jetty": jetty_top,
		"pitch": 38.0 if is_merchant else 30.0,
		"door_bay": door_bay,
		"n_bays": bays_x,
		"chimney": chim_local,
		"has_chimney": has_chimney,
	}
