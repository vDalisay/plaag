extends RefCounted
## The Colony's line round its crows (the Murder, the Great Crow and its court): a
## thin line in our red hugging the black and a bone hair outside it, as round the
## Lead Rat (lead_figure.gd), so a crow over the street reads as ours at a glance and
## never as the enemy's (enemy_edge.gd). The bird's place is kept first (stencil 8)
## and the line is printed only outside it, after the page and the Lead Rat's own
## line, and behind whatever stands in front of the bird.

const MASK := preload("res://shaders/ink/colony_mask.gdshader")
const LINE := preload("res://shaders/ink/colony_line.gdshader")
## Over the Lead Rat's line (lead_figure.gd, 7 to 9).
const ORDER := 10


## The place, the bone hair and the red, for drawings that keep a rim of `rim`
## metres; red and bone in pixels on a 1080-line page.
static func chain(red: float, bone: float, rim := 0.0) -> ShaderMaterial:
	var mask := ShaderMaterial.new()
	mask.shader = MASK
	mask.render_priority = ORDER
	mask.set_shader_parameter("rim_width", rim)
	var last := mask
	for ring in 2:
		for k in 6:
			var m := ShaderMaterial.new()
			m.shader = LINE
			m.render_priority = ORDER + 1 + ring
			m.set_shader_parameter("tint", Woodcut.BONE_COLOR if ring == 0 else Woodcut.RED_COLOR)
			m.set_shader_parameter("width", red + bone if ring == 0 else red)
			m.set_shader_parameter("way", Vector2.RIGHT.rotated(TAU * (k + 0.5 * ring) / 6.0))
			last.next_pass = m
			last = m
	return mask


## Hang `line` (chain()) at the end of the first ink of `mesh`, and the place alone at
## the end of the rest, so that nothing of the bird is printed over.
static func hang(mesh: ArrayMesh, line: ShaderMaterial) -> void:
	for surface in mesh.get_surface_count():
		var last := mesh.surface_get_material(surface) as ShaderMaterial
		if last == null:
			continue
		while last.next_pass:
			last = last.next_pass as ShaderMaterial
		if surface == 0:
			last.next_pass = line
		else:
			var place := ShaderMaterial.new()
			place.shader = MASK
			place.render_priority = ORDER
			place.set_shader_parameter("rim_width", line.get_shader_parameter("rim_width"))
			last.next_pass = place
