# Windowed, --fixed-fps 30: the real Endless Round with a chosen hand. Args: mode out
extends SceneTree
var game: Node
var out := ""
var worst := 0.0
var sheet: Array[Image] = []
var P: Dictionary

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[1]
	run.call_deferred(a[0])

func frames(n: int) -> void:
	for i in n:
		var q := Time.get_ticks_usec()
		await process_frame
		worst = maxf(worst, (Time.get_ticks_usec() - q) / 1000.0)
		if worst >= 0.0 and OS.get_cmdline_user_args().has("lap"): printraw("%.0f " % ((Time.get_ticks_usec() - q) / 1000.0))

func grab() -> Image:
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im

func still(name: String) -> void:
	(await grab()).save_png(out + "/" + name + ".png")

func film(n: int, every: int, w := 640) -> void:
	for i in n:
		await process_frame
		if i % every == 0:
			var im := await grab()
			im.resize(w, w * im.get_height() / im.get_width(), Image.INTERPOLATE_LANCZOS)
			sheet.append(im)

func save_sheet(name: String, cols := 4) -> void:
	var c := sheet[0].get_size()
	var rows := ceili(float(sheet.size()) / cols)
	var im := Image.create(cols * (c.x + 4), rows * (c.y + 4), false, Image.FORMAT_RGB8)
	for i in sheet.size():
		im.blit_rect(sheet[i], Rect2i(Vector2i.ZERO, c), Vector2i((i % cols) * (c.x + 4), (i / cols) * (c.y + 4)))
	im.save_png(out + "/" + name + ".png")
	sheet.clear()

func deal(ids: String, stacks := {}, reason := "Blight 3", rerolls := 2, skips := 2) -> void:
	var h := []
	for id in ids.split(",", false):
		h.append(P[id])
	game.picker.present(h, stacks, reason, rerolls, skips, game.recipes, P)
	for b: Button in game.picker.buttons:
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE

func run(mode: String) -> void:
	change_scene_to_file("res://scenes/modes/endless/round.tscn")
	await frames(75)
	game = current_scene
	P = game.perks.duplicate()
	game._rat.god_mode = true
	for i in 40:
		game._colony.spawn_adult_at(game._rat.position + Vector3(randf() * 4 - 2, 0, randf() * 4 - 2))
	await frames(30)
	var pk: Control = game.picker


	var args := OS.get_cmdline_user_args()
	var t := Time.get_ticks_usec()
	match mode:
		"stress":
			var ids: Array = P.keys()
			for n in 70:
				ids.shuffle()
				var k := 1 + n % 4
				deal(",".join(ids.slice(0, k)), {}, ["Blight 9", "Landmark", "Exterminator"][n % 3])
				await frames([0, 1, 3, 8, 20][n % 5])
				if n % 3 == 0:
					deal(",".join(ids.slice(5, 5 + k)))
					await frames([0, 2, 9][n % 3])
				pk.select(ids[0] if n % 7 else "")
				await frames([9, 12, 30][n % 3])
			print("stress done ", paused, Engine.time_scale)
		"two":
			deal("birth")
			await frames(45)
			await still("still_one")
			pk.select("")
			await frames(40)
			deal("wake,litters")
			await frames(45)
			var ev := InputEventMouseMotion.new()
			ev.position = pk.buttons[1].get_global_rect().get_center()
			ev.relative = Vector2(3, 0)
			root.push_input(ev, true)
			print("instant hover ", pk.buttons[1].has_focus())
			await frames(10)
			await still("still_two")
			pk.select("")
			await frames(40)
			var odd: PerkDef = P["birth"].duplicate()
			odd.id = "unknown_perk"
			odd.archetype = "Nothing"
			P["unknown_perk"] = odd
			deal("unknown_perk,hollow")
			pk.select("unknown_perk")
			await frames(2)
			print("instant ", paused, pk.visible)
			await frames(40)
			print("after ", paused, pk.visible, Engine.time_scale)
			deal("unknown_perk,hollow")
			await frames(45)
			await still("still_fallback")
		"stills":
			deal("birth,corpse,bubo")
			print("present ms ", (Time.get_ticks_usec() - t) / 1000.0)
			worst = 0.0
			await frames(30)
			print("present ms worst frame ", worst)
			await frames(15)
			await still("still")
			pk.select("")
			await frames(40)
			deal("bell,hollow,wake", {}, "Landmark")
			await frames(45)
			await still("still_rare")
			pk.select("")
			await frames(40)
			deal("wave,maturing,miasma", {"wave": 1, "gnaw": 1, "miasma": 1, "maturing": 3}, "Blight 7", 1, 0)
			await frames(45)
			pk.buttons[0].grab_focus()
			await frames(20)
			await still("still_awaken")
			pk.select("")
			await frames(40)
			deal("crown,fleas,gorge,swift", {"crown": 2}, "Blight 12", 3, 1)
			await frames(20)
			pk.buttons[2].grab_focus()
			await frames(25)
			await still("still_four")
			pk.select("")
			await frames(40)
			deal("", {}, "Blight 30", 0, 0)
			await frames(40)
			await still("still_empty")
		"in":
			game.requests.append("Blight 1")
			await film(24, 2)
			save_sheet("sheet_in")
		"rare":
			deal("bell,hollow,wake", {}, "Landmark")
			await film(24, 2)
			save_sheet("sheet_rare")
		"choose":
			deal("wave,corpse,bubo", {"wave": 1, "gnaw": 1} if args.has("awaken") else {})
			await frames(45)
			pk.select("wave" if args.has("awaken") else "bubo")
			await film(24, 2)
			save_sheet("sheet_choose_awaken" if args.has("awaken") else "sheet_choose")
		"reroll":
			deal("birth,corpse,bubo")
			await frames(45)
			deal("wave,maturing,miasma")
			await film(24, 2)
			save_sheet("sheet_reroll")
		"skip":
			deal("birth,corpse,bubo")
			await frames(45)
			pk.select("")
			await film(24, 2)
			save_sheet("sheet_skip")
		"focus":
			deal("birth,corpse,bubo")
			await frames(45)
			pk.buttons[1].grab_focus()
			await film(24, 2)
			save_sheet("sheet_focus")
	await frames(3)
	quit()
