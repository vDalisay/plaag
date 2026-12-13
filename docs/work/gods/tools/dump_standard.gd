extends SceneTree
## Dumps every drawing of the Standard as triangles for a print outside the engine.

func _init() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	var Meshes := load("res://scripts/modes/endless/standard_meshes.gd")
	var fig: Node3D = load("res://scripts/modes/endless/cut_figures.gd").new()
	var all := {}
	for tails in range(1, 5):
		for wave in 2:
			for torn in [false, true]:
				var mesh: ArrayMesh = Meshes.standard(fig, tails, wave, torn)
				var surfaces := []
				for s in mesh.get_surface_count():
					var arr := mesh.surface_get_arrays(s)
					var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					var c: PackedColorArray = arr[Mesh.ARRAY_COLOR]
					var flat := []
					for i in v.size():
						flat.append([snappedf(v[i].x, 0.0001), snappedf(v[i].y, 0.0001), snappedf(v[i].z, 0.0001), c[i].to_html(false)])
					surfaces.append(flat)
				all[Meshes.key(tails, wave, torn)] = surfaces
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(all))
	f.close()
	fig.free()
	print("dumped ", all.size())
	quit()
