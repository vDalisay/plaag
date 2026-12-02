# Headless: every Perk's leaf (or emblem) on one sheet. Args: out.png [leaf]
extends SceneTree
const E := preload("res://scripts/modes/endless/picker_emblems.gd")
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var perks := {}
	for dir in ["res://data/endless/perks/", "C:/Users/Home/Documents/plaag-extremes/data/endless/perks/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".tres"):
				var p = load(dir + f)
				if p and not perks.has(p.id): perks[p.id] = p
	var ids := perks.keys()
	ids.sort_custom(func(a, b): return perks[a].archetype + a < perks[b].archetype + b)
	var only := args[2].split(",") if args.size() > 2 else PackedStringArray()
	if only.size(): ids = Array(only)
	var px := float(args[1])
	var cols := 11 if only.is_empty() else mini(6, only.size())
	var recipes := {}
	for p in perks.values():
		if p.partner != "": recipes[p.id] = p; recipes[p.partner] = p
	var cell := Vector2i(Vector2(284, 450) * px)
	var rows := ceili(float(ids.size()) / cols)
	var im := Image.create(cols * cell.x, rows * cell.y, false, Image.FORMAT_RGBA8)
	im.fill(Color("2a241f"))
	var t := Time.get_ticks_msec()
	for i in ids.size():
		var p = perks[ids[i]]
		var rec = recipes.get(p.id)
		var other = null
		if rec: other = perks[rec.partner if rec.id == p.id else rec.id]
		var info := {"perk": p, "have": 1 if i % 3 == 0 and p.max_stacks != 1 else 0, "need": p.max_stacks if rec and rec.id == p.id else 1, "partner": other,
			"partner_have": i % 2, "partner_need": (1 if rec.id == p.id else rec.max_stacks) if rec else 0, "awakens": rec.evolution if rec and i % 5 == 0 else ""}
		var tex: ImageTexture = E.leaf(info, px)
		print(p.id, " ", Time.get_ticks_msec() - t)
		var l := tex.get_image()
		l.clear_mipmaps()
		im.blend_rect(l, Rect2i(Vector2i.ZERO, l.get_size()), Vector2i(i % cols, i / cols) * cell)
	print("leaves ", ids.size(), " ms each ", float(Time.get_ticks_msec() - t) / ids.size())
	im.save_png(args[0])
	quit()
