## The concept-sheet ink look (docs/adr/0002, docs/dev/ink_model_contract.md):
## palette swatches, the shared ink material, and conversion of ordinary
## StandardMaterial3D surfaces into it, so any model can be dropped in.
##
## The surface type comes from the material name prefix ("Cloth_BLUE",
## "Shingle_BROWN_DARK"...) or from an explicit `surface` argument; it only
## tunes shading (tone, hatch, glow). Line detail comes from the albedo texture.
class_name Ink
extends RefCounted

const WIND_SHADER := preload("res://shaders/ink/ink_cloth.gdshader")
const WATER_SHADER := preload("res://shaders/ink/ink_water.gdshader")
const SURFACE_SHADER := preload("res://shaders/ink/ink_surface.gdshader")

# Palette, display sRGB (keep in sync with docs/dev/ink_model_contract.md).
const CREAM := Color("efe3c8")
const CREAM_SHADE := Color("d8c6a2")
const STONE := Color("cbbe9f")
const INK := Color("2a211b")
const BROWN_DARK := Color("5e4a3a")
const BROWN := Color("8b6b4e")
const BROWN_LIGHT := Color("b8946a")
const SKIN := Color("e2c29a")
const RED := Color("b5523b")
const RED_DARK := Color("8e3b2b")
const OCHRE := Color("c9973f")
const OCHRE_LIGHT := Color("ddb46a")
const BLUE := Color("4f6a92")
const BLUE_DARK := Color("3b5072")
const SAGE := Color("6e7f4a")
const SAGE_DARK := Color("55633a")
const METAL := Color("a9a699")
## The page: the ground is drawn as bare parchment.
const PAGE := Color("e4c49c")
## Endless's street, before its colour drains to the four inks, is printed faded:
## every colour that will drain keeps this share of its chroma and gives the rest
## to the paper's hue at the same tone (the page's early_chroma). Our red, the
## enemy's ink, black and bone are not touched.
const EARLY_CHROMA := 0.55

## Per surface type: shader parameter overrides.
const SURFACES := {
	&"Ground": {"shade_tone": 0.92, "mottle": 0.065, "hatch_local": false, "hatch_strength": 0.75,
		"ground_marks": 0.98, "mid_hatch": 0.0},
	&"Cloth": {"shade_tone": 0.92},
	&"Skin": {"shade_tone": 0.92, "hatch_strength": 0.6},
	&"Fur": {"shade_tone": 0.92},
	&"Leather": {"shade_tone": 0.92},
	&"Wood": {"shade_tone": 0.92},
	&"Shingle": {"roof_hatch": true, "roof_front_wash": 0.54, "roof_shadow_wash": 1.86, "line_ink": 0.53, "mottle": 0.14, "shade_tone": 0.92},
	&"Tile": {"roof_hatch": true, "roof_front_wash": 0.75, "roof_shadow_wash": 1.24, "line_ink": 0.72, "mottle": 0.14, "shade_tone": 0.92},
	&"Thatch": {"roof_hatch": true, "roof_front_wash": 1.09, "roof_shadow_wash": 1.31, "line_ink": 0.23, "mid_hatch": 0.22, "mottle": 0.14, "shade_tone": 0.92},
	&"Stone": {"shade_tone": 0.92},
	&"Plaster": {"shade_tone": 0.92},
	&"Metal": {"shade_tone": 0.92},
	&"Rope": {"shade_tone": 0.92},
	&"Wicker": {"shade_tone": 0.92},
	&"Leaf": {"shade_tone": 0.92},
	&"Water": {},
	&"Glow": {"glow": 1.6, "hatch_strength": 0.0},
	&"Ink": {"shade_tone": 1.0, "hatch_strength": 0.0, "mottle": 0.0},
}

## Render tints for roof pigment over the named kit swatches.
const KIT_WASH := {
	"Shingle_BROWN_DARK": Color("#99816a"), "Shingle_BROWN": Color("#99816a"),
	"Tile_STONE": Color("#888b9e"), "Tile_BLUE": Color("#929fb6"), "Tile_RED": Color("#d2774e"), "Tile_OCHRE": Color("#c17350"), "Tile_RED_DARK": Color("#da8050"),
	"Thatch_OCHRE": Color("#e0b374"), "Thatch_OCHRE_LIGHT": Color("#e3b87a"),
	"Thatch_RED": Color("#aa5038"), "Thatch_CREAM_SHADE": Color("#d6b78a"),
	"Shingle_CREAM_SHADE": Color("#c7a983"), "Shingle_BROWN_LIGHT": Color("#c2a27c"),
	"Plaster_STONE": Color("#d0ba94"), "Plaster_OCHRE_LIGHT": Color("#e7cca0"), "Ink_OCHRE_LIGHT": Color("#c8ae80"),
	"Plaster_CREAM": Color("#f1deb7"),
	"Cloth_BLUE_DARK": Color("#263851"),
}

## Strength of ink strokes over the material wash.
const LINE_INK := 0.85
## Folders whose textures are line art drawn to the contract (white paper, grey
## strokes); other textures (bought kits) are colour and stay a multiply.
const LINE_ART_DIRS: Array[String] = ["res://Assets/kit/", "res://Assets/characters/", "res://Assets/ink/"]

static var _by_key := {}


## True for a texture drawn as line art to docs/dev/ink_model_contract.md.
static func is_line_art(t: Texture2D) -> bool:
	var path := t.resource_path
	for d in LINE_ART_DIRS:
		if path.begins_with(d):
			return true
	return false


## Water drawings share one material per profile, including the district ageing state.
static var _waters := {}

static func water_material(deep: bool) -> ShaderMaterial:
	if not _waters.has(deep):
		var water := ShaderMaterial.new()
		water.shader = WATER_SHADER
		water.set_shader_parameter("deep", deep)
		_waters[deep] = water
	return _waters[deep]

## A shared ink material for a flat colour (cached).
static func material(color: Color, surface: StringName = &"", texture: Texture2D = null,
		glow := 0.0) -> ShaderMaterial:
	if surface == &"Water":
		return water_material(color == INK)
	var key := "%s|%s|%s|%s" % [color.to_html(), surface,
		texture.resource_path if texture else "", glow]
	if _by_key.has(key):
		return _by_key[key]
	var m := ShaderMaterial.new()
	m.shader = SURFACE_SHADER
	m.set_shader_parameter("albedo_color", color)
	m.set_shader_parameter("hatch_local", true)
	if texture:
		m.set_shader_parameter("albedo_texture", texture)
		if is_line_art(texture):
			m.set_shader_parameter("line_ink", LINE_INK)
	_apply_surface(m, surface)
	if glow > 0.0:
		m.set_shader_parameter("glow", glow)
		m.set_shader_parameter("hatch_strength", 0.0)
	_by_key[key] = m
	return m


## The ink version of a material, or the material itself when it must stay as
## it is (transparent, unshaded, billboard, custom shaders, opted out).
static func convert_material(src: Material) -> Material:
	if src == null or not (src is BaseMaterial3D):
		return src
	var b := src as BaseMaterial3D
	if b.has_meta(&"no_ink") or b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
			or b.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED \
			or b.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED \
			or b.blend_mode != BaseMaterial3D.BLEND_MODE_MIX:
		return src
	if surface_of(b.resource_name) == &"Water":
		return water_material(b.resource_name == "Water_INK")
	# A streamed street owns its procedural materials. Holding a global strong
	# reference here would retain every Scrap and paving material ever drawn.
	if src.has_meta(&"_ink_conversion"):
		var ref: WeakRef = src.get_meta(&"_ink_conversion")
		var cached := ref.get_ref() as ShaderMaterial
		if cached and cached.get_meta(&"ink_source") == src:
			return cached
	var m := ShaderMaterial.new()
	m.shader = SURFACE_SHADER
	m.resource_name = b.resource_name
	if b.resource_name == "Ink_INK":
		m.set_shader_parameter("ink_hole", true)
	m.set_shader_parameter("albedo_color", KIT_WASH.get(b.resource_name, b.albedo_color))
	m.set_shader_parameter("hatch_local", true)
	if b.albedo_texture:
		m.set_shader_parameter("albedo_texture", b.albedo_texture)
		if is_line_art(b.albedo_texture):
			m.set_shader_parameter("line_ink", LINE_INK)
	if b.vertex_color_use_as_albedo:
		m.set_shader_parameter("use_vertex_color", true)
		m.set_shader_parameter("vertex_color_is_srgb", b.vertex_color_is_srgb)
	_apply_surface(m, surface_of(b.resource_name))
	if b.resource_name in ["Thatch_OCHRE", "Thatch_OCHRE_LIGHT"]:
		m.set_shader_parameter("drawing_bias", -0.8)
		m.set_shader_parameter("line_ink", 0.88)
		m.set_shader_parameter("ink_color", Color("#5a3f22"))
	if b.resource_name.begins_with("Tile_"):
		m.set_shader_parameter("ink_color", Color("#3a1d12"))
		if b.resource_name in ["Tile_BLUE", "Tile_STONE"]:
			m.set_shader_parameter("ink_color", Color("#6d6b6e") if b.resource_name == "Tile_BLUE" else Color("#595963"))
			m.set_shader_parameter("line_ink", 0.88)
		elif b.resource_name in ["Tile_RED", "Tile_OCHRE"]:
			m.set_shader_parameter("line_ink", 0.70)
		elif b.resource_name == "Tile_CREAM_SHADE":
			# Let the pale replacement clay show through the denser tile drawing.
			m.set_shader_parameter("line_ink", 0.30)
		if b.resource_name == "Tile_RED":
			m.set_shader_parameter("ink_color", Color("#3a1d18"))
		if b.resource_name == "Tile_OCHRE":
			m.set_shader_parameter("roof_shadow_wash", 0.99)
			m.set_shader_parameter("hatch_strength", 0.12)
			m.set_shader_parameter("mottle", 0.05)
		if b.resource_name == "Tile_RED_DARK":
			m.set_shader_parameter("albedo_texture", null)
			m.set_shader_parameter("line_ink", 0.0)
		m.set_shader_parameter("drawing_bias", -0.2)
	if b.resource_name == "Plaster_STONE":
		m.set_shader_parameter("uv_edge_ink", true)
	if b.resource_name in ["Shingle_CREAM_SHADE", "Shingle_BROWN_LIGHT"]:
		m.set_shader_parameter("roof_front_wash", 1.18)
		m.set_shader_parameter("roof_shadow_wash", 0.9)
	if b.emission_enabled and b.emission_energy_multiplier > 0.0:
		m.set_shader_parameter("glow", clampf(b.emission_energy_multiplier * 0.6, 0.4, 3.0))
		m.set_shader_parameter("hatch_strength", 0.0)
	if b.has_meta(&"ink_surface"):
		_apply_surface(m, b.get_meta(&"ink_surface"))
	m.set_meta(&"ink_source", src)
	src.set_meta(&"_ink_conversion", weakref(m))
	return m


## Wind variants retain the imported swatch, texture and ink overrides.

static func wind_material(source: Material, kind: int, hanging := false) -> ShaderMaterial:
	var base := convert_material(source) as ShaderMaterial
	var key := StringName("_ink_wind_%d_%d" % [kind, int(hanging)])
	if base.has_meta(key):
		var ref: WeakRef = base.get_meta(key)
		var cached := ref.get_ref() as ShaderMaterial
		if cached and cached.get_meta(&"_wind_base") == base:
			return cached
	var m := base.duplicate() as ShaderMaterial
	m.shader = WIND_SHADER
	m.set_shader_parameter("wind_kind", kind)
	m.set_shader_parameter("free_hanging", hanging)
	m.set_meta(&"_wind_base", base)
	base.set_meta(key, weakref(m))
	return m


## Converts every MeshInstance3D / MultiMeshInstance3D under `root` (inclusive).
## The inks it hands out are kept on `root` too. A converted ink is cached only
## weakly, so otherwise its meshes are its only holders, and a skinned mesh lets
## go of its materials before its skin: the skin's release asks the renderer
## for the freed inks once more (headless: `Parameter "material" is null`).
## `root` is freed after everything under it, so the inks outlive every mesh.
static func apply(root: Node) -> void:
	if root == null:
		return
	var inks: Array[Material] = []
	convert_node(root, inks)
	for c in root.find_children("*", "GeometryInstance3D", true, false):
		convert_node(c, inks)
	if not inks.is_empty():
		root.set_meta(&"_inks", inks)


## Converts one node's materials; each ink handed out is added to `kept` once.
static func convert_node(n: Node, kept: Array[Material] = []) -> void:
	if n.has_meta(&"no_ink"):
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.material_override:
			mi.material_override = _kept(convert_material(mi.material_override), kept)
			return
		if mi.mesh == null:
			return
		for i in mi.mesh.get_surface_count():
			var cur := mi.get_surface_override_material(i)
			var src := cur if cur else mi.mesh.surface_get_material(i)
			var out := convert_material(src)
			if out != src:
				mi.set_surface_override_material(i, _kept(out, kept))
	elif n is MultiMeshInstance3D or n is CSGShape3D:
		var g := n as GeometryInstance3D
		if g.material_override:
			g.material_override = _kept(convert_material(g.material_override), kept)


static func _kept(m: Material, kept: Array[Material]) -> Material:
	if m != null and not kept.has(m):
		kept.append(m)
	return m


## Sets the base colour on either an ink or a standard material.
static func set_color(m: Material, c: Color) -> void:
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("albedo_color", c)
	elif m is BaseMaterial3D:
		(m as BaseMaterial3D).albedo_color = c


## "Cloth_BLUE" -> &"Cloth"; unknown prefixes give &"".
static func surface_of(material_name: String) -> StringName:
	var prefix := material_name.get_slice("_", 0)
	if SURFACES.has(StringName(prefix)):
		return StringName(prefix)
	return &""


static func _apply_surface(m: ShaderMaterial, surface: StringName) -> void:
	if not SURFACES.has(surface):
		return
	var s: Dictionary = SURFACES[surface]
	for k: String in s:
		m.set_shader_parameter(k, s[k])
