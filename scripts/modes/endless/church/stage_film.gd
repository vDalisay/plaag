extends Node
## Dev: --church-stage=<row>+<row>... prints the Church's drawings beside what the
## user loves (the Reaper, a Hellmouth), in the street, at four heights of the
## view. A row: people, inq, reliquary, bell, angel, angel2, light, cherub, cherub2, forsworn,
## wyrm (the Bone Wyrm's four stages crawling), wyrm2 (his breath, his hellfire and his flight),
## rider (the Pale Rider walking, at the gallop and rearing, the Hellmouth behind).

const Reaper := preload("res://scripts/modes/endless/reaper_meshes.gd")
const Maws := preload("res://scripts/modes/endless/maw_meshes.gd")
const Works := preload("res://scripts/modes/endless/church/works.gd")
const Encounter := preload("res://scripts/modes/endless/church/encounter.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Cherub := preload("res://scripts/modes/endless/bosses/cherub_meshes.gd")
const Forsworn := preload("res://scripts/modes/endless/bosses/forsworn_meshes.gd")
const Wyrm := preload("res://scripts/modes/endless/wyrm_meshes.gd")
const Rider := preload("res://scripts/modes/endless/rider_meshes.gd")
const Beasts := preload("res://scripts/modes/endless/beast_figures.gd")
const BoneWyrm := preload("res://scripts/modes/endless/bone_wyrm.gd")
const INK := Color("191512")
const BONE := Color("f4e6c3")
## key, x, z, turn in degrees, size
const ROWS := {
	"people": [["bear0", -9.5, 1, 0, 1.35], ["heave1", -7.6, 1, 40, 1.35], ["tired_bald", -5.8, 1.2, 10, 1.35], ["kneel", -4.0, 1, 180, 1.35], ["censer0", -2.2, 1, 0, 1.35], ["whirl1", 0.4, 1, 20, 1.35], ["candle1", 2.8, 1, -20, 1.35], ["tired_cowl", 4.6, 1, 30, 1.35], ["candle0", 6.4, 1, 150, 1.35], ["fall_bald", 8.4, 1, 0, 1.35],
		["pike1", -9.5, 4.6, 0, 1.35], ["pike_up", -7.4, 4.6, 20, 1.35], ["pike_cut", -5.0, 4.6, 60, 1.35], ["pull0", -2.4, 4.6, 0, 1.35], ["pull2", -0.6, 4.6, 90, 1.35], ["ring0", 1.4, 4.6, 0, 1.35], ["ring1", 3.0, 4.6, 0, 1.35], ["ring2", 4.6, 4.6, 0, 1.35], ["tired_cone", 6.4, 4.6, 0, 1.35], ["pike2", 8.2, 4.6, 200, 1.35], ["great", 10.6, 2.5, 0, 1.75]],
	"inq": [["inq_walk0", -9.0, 1.0, 10, 3.1], ["inq_stand", -5.0, 1.0, -30, 3.1], ["inq_raise1", -0.6, 1.0, 0, 3.1], ["inq_strike", 4.0, 1.0, 30, 3.1], ["inq_cast1", 9.2, 1.0, 60, 3.1],
		["inq_stagger1", -9.0, 7.2, 0, 3.1], ["inq_ward1", -5.0, 7.2, 0, 3.1], ["inq_exhausted0", -0.8, 7.2, 0, 3.1], ["inq_pray1", 3.4, 7.2, 150, 3.1], ["great", 6.6, 7.2, 0, 1.75], ["pike1", 8.4, 7.2, 0, 1.35], ["bear0", 10.0, 7.2, 0, 1.35]],
	"reliquary": [["shrine0", -8.0, 2.0, 20, 1.72, 1.98], ["shrine2", -1.5, 2.0, -50, 1.72, 1.98], ["shrine_ward", 4.0, 2.0, 0, 1.72, 1.98], ["shrine_exhausted", 9.5, 2.0, 65, 1.72, 1.98], ["bear0", -9.5, 5.2, 20, 1.35], ["heave1", -6.4, 4.4, 20, 1.35], ["great", 0.6, 6.2, 0, 1.75], ["tired_bald", 9.0, 5.4, 0, 1.35]],
	"bell": [["cart", -9.5, 4.0, 15, 1.48], ["cart", 0.0, 4.0, 25, 1.48], ["bell_split", 9.5, 4.0, -10, 1.48], ["great", 6.0, 9.0, 0, 1.75], ["pull0", -5.4, 9.0, 25, 1.35]],
	"cherub": [["cherub_stand0", -6.0, 6.0, 8, 1.35], ["cherub_roar", 6.0, 6.0, -8, 1.35], ["great", -5.0, 11.0, 0, 1.75]],
	"cherub2": [["cherub_bow", -6.0, 5.2, 15, 1.35], ["cherub_rise1", 6.0, 6.0, 30, 1.35], ["great", 0.5, 11.0, 0, 1.75]],
	"angel": [["great", -9.0, 6.0, 0, 1.75]],
	"angel2": [["great", -9.0, 6.0, 0, 1.75]],
	"maw": [["maw", -6.0, 2.0, 0, 1.0], ["inq_stand", 0.0, 1.0, 0, 3.1], ["great", 4.0, 2.0, 0, 1.75], ["shrine0", 8.5, 2.0, 30, 1.72, 1.98]],
	# The Forsworn as his fight draws him (forsworn_sealed.gd BIG; his sword dragged,
	# his seals on, the eye over his helm) facing the page, turned away as far as he is
	# shown, and split open in Ward III; the Cherub beside him, a great rat for scale.
	# Townsfolk and the Reaper beside the Bone Wyrm (WYRMS).
	"wyrm": [["pike1", 0.6, 3.5, 0, 1.35], ["tired_bald", -0.6, 6.0, 30, 1.35], ["bear0", 0.8, 11.5, 0, 1.35], ["great", 12.5, 4.8, 0, 1.75]],
	"rider": [["pike1", -1.0, 3.0, 0, 1.35], ["tired_bald", 0.6, 4.6, 20, 1.35], ["great", 11.5, 4.0, 0, 1.75], ["maw", -13.0, 5.0, 0, 1.0]],
	"wyrm2": [["kneel", 1.5, 3.0, 180, 1.35], ["pike_up", 2.8, 2.6, 300, 1.35], ["fall_bald", 2.0, 5.0, 0, 1.35], ["great", 13.5, 4.0, 0, 1.75]],
	"forsworn": [["forsworn_stand0", -14.0, 7.0, 0, 1.45], ["forsworn_walk0", -4.5, 7.0, 57, 1.45], ["forsworn_split", 5.0, 7.0, -20, 1.45], ["cherub_stand0", 13.5, 7.0, 0, 1.35], ["great", 0.5, 11.0, 0, 1.75]],
}
## The Bone Wyrm and the Pale Rider are the Colony's, so the street's own figures
## cut them: key, x, z, turn in degrees, height off the street.
const WYRMS := {
	"wyrm": [["wyrm0_crawl1", -3.5, 1.0, 90], ["wyrm1_crawl2", 8.5, 1.0, 90], ["wyrm2_crawl0", -3.5, 8.5, 90], ["wyrm3_crawl3", 8.5, 8.5, 90]],
	"rider": [["rider_walk0", -6.0, 1.0, 90], ["rider_ride1", 4.5, 1.0, 90], ["rider_ride3", -6.0, 8.0, -60], ["rider_rear", 5.0, 8.0, 30]],
	"wyrm2": [["wyrm2_gather", -3.5, 1.0, 90], ["wyrm3_gape", 8.5, 1.0, 90], ["gout1", 9.9, 1.0, 90], ["wyrm3_fly1", -2.0, 9.0, 90, 4.0], ["wyrm3_roar", 9.5, 9.0, 120], ["gout3", 10.7, 8.3, 120]],
}
const VIEWS := [13.0, 34.0, 55.0, 70.0]
var game: Node
var _queue := PackedStringArray()
var _row := ""
var _view := 0
var _t := 0.0
var _street := Vector3.ZERO
var _made := false
var _patches: Array = []
var _lit := 0


func setup(of: Node, args: String) -> void:
	game = of
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 100
	_queue = args.split("+", false)
	game._rat.god_mode = true
	get_parent().set_process(false)
	game.next_hand = INF
	game.quiet_until = INF
	_next()


func _next() -> void:
	_row = _queue[0]
	_queue.remove_at(0)
	if _row == "plates":
		_plates()
		if _queue.is_empty():
			_row = "none"
			_queue.append("none")
		return _next()
	_view = 0
	_t = 0.0
	for p in _patches:
		p.close()
	_patches.clear()
	_lit = 0


## The widest bit of street near by.
func _find() -> Vector3:
	var best: Vector3 = game._rat.position
	var most := -1.0
	for x in range(-44, 45, 2):
		for z in range(-44, 45, 2):
			var at: Vector3 = game._rat.position + Vector3(x, 0, z)
			var free := 0.0
			for dx in range(-11, 12, 2):
				for dz in range(-3, 11, 2):
					if not game._colony.nav.is_blocked_xy(at.x + dx, at.z + dz):
						free += 1.0
			free -= Vector2(x, z).length() * 0.02
			if free > most:
				most = free
				best = at
	return best


func _process(delta: float) -> void:
	var church: Node = game.church
	var cam: Camera3D = game._camera
	cam.least_view = VIEWS[_view]
	cam._steady = VIEWS[_view]
	for crowd in ["townsfolk", "corpses"]:
		for n in get_tree().get_nodes_in_group(crowd):
			if n is Node3D:
				n.visible = false
	if game.director.elapsed < 2.0 or game.picker.visible:
		return
	if not _made:
		_made = true
		church._print()
		var cast: Node = church.cast
		cast.pool("great", Reaper.ink(cast, Reaper.prepared(Reaper.KEYS[0])), 4)
		cast.pool("maw", Maws.maw(cast, 0.7), 2)
		var figures: Node = game.effects.arms.figures
		for row: Array in WYRMS.values():
			for w: Array in row:
				var key: String = w[0]
				if figures.pools.has(key):
					continue
				if key.begins_with("rider_"):
					figures.pool(key, Rider.rider(figures, Rider.POSES[key.substr(6)]), 2, false)
				elif key.begins_with("gout"):
					figures.pool(key, Wyrm.gout(figures, int(key.substr(4))), 2, false)
		_street = _find()
		game._rat.position = _street + Vector3(0, 0, 9.5)
		# --signet-drop: the King's signet lies in the street too, as an Elite drops it.
		if "--signet-drop" in OS.get_cmdline_user_args() and game.get("signet") != null:
			game.signet.drop(_street + Vector3(-2.6, 0.0, 6.6))
	_t += delta
	# The view's middle, as far down the page as the lead will let it be.
	game._rat.position = _street + (Vector3(0, 0, 5.0) if _view == 0 else Vector3(0, 0, 9.0))
	if _view == 0:
		# One half and then the other.
		game._rat.position.x += -5.5 if _t < 1.6 else 5.5
	if _row.begins_with("angel"):
		game._rat.position.z -= [4.0, 12.0, 14.0, 14.0][_view]
	game._rat.velocity = Vector3.ZERO
	var rats := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--church-rats="):
			rats = int(a.trim_prefix("--church-rats="))
	if rats and not _row.begins_with("angel") and _row != "light":
		# In the thick of the Colony.
		game._rat.position = _street + Vector3(-5.5 if _view == 0 and _t < 1.6 else 5.5 if _view == 0 else 0.0, 0, 5.2)
		get_parent()._stock(rats, 6.0)
	_place(church, cam)
	var due := 1.3 if _view == 0 else 2.2
	if _t > due and _t - delta <= due:
		await RenderingServer.frame_post_draw
		_save("%s_%d_a" % [_row, roundi(VIEWS[_view])])
	if _view == 0 and _t < 2.9:
		return
	if _t > 2.4:
		if _view == 0:
			_save("%s_13_b" % _row)
		_view += 1
		_t = 0.0
		if _view >= VIEWS.size():
			if _queue.is_empty():
				print("ENDLESS_SAMPLE {}")
				set_process(false)
				get_tree().quit()
				_view = 0
				return
			_next()


func _save(named: String) -> void:
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("stage_%s.jpg" % named), 0.92)


func _place(church: Node, cam: Camera3D) -> void:
	var cast: Node = church.cast
	cast.open(game._rat.global_position)
	for r: Array in ROWS.get(_row, []):
		var at := _street + Vector3(r[1], r[5] if r.size() > 5 else 0.0, r[2])
		var lean := 0.42
		if r[0] == "cart" or r[0] == "bell_split":
			var xf := Transform3D(Basis(Vector3.RIGHT, -0.62) * Basis(Vector3.UP, deg_to_rad(r[3])) * Basis.from_scale(Vector3.ONE * float(r[4])), at)
			if r[0] == "bell_split":
				# The split bell by itself, to see the fracture through the lip.
				cast.place("bell_split", xf * Transform3D(Basis.IDENTITY, Works.BELL_AT))
				continue
			cast.place("cart", xf)
			for k in 4:
				cast.place("wheel", xf * Transform3D(Basis.IDENTITY, Works.WHEELS[k]))
			var pose := "bell" if r[1] < 0.0 else "bell_spent"
			cast.place(pose, xf * Transform3D(Basis(Vector3.RIGHT, 0.2 if r[1] < 0.0 else 0.0), Works.BELL_AT))
			cast.place("ring1", xf * Transform3D(Basis.from_scale(Vector3.ONE * 1.1), Vector3(0, 1.3, -1.9)))
			continue
		if (r[0] as String).begins_with("cherub_"):
			# As in cherub_sealed.gd the four faces are separate from the body.
			var pose := (r[0] as String).trim_prefix("cherub_")
			var body := Encounter.stand(at, deg_to_rad(r[3]), r[4], lean)
			cast.place(r[0], body)
			for kind: String in Cherub.FACES:
				var front := "man" if pose == "stand0" else "eagle" if pose == "rise1" else "ox" if pose == "bow" else "lion"
				var turn := float(Cherub.TURN[kind]) - float(Cherub.TURN[front])
				var face := Cherub.face_at(body * Cherub.anchor(pose), turn, Cherub.TILT, 0.0)
				var state := "up"
				if pose == "bow":
					face = Cherub.on_stones(kind, face, kind == front, Cherub.FACES.find(kind))
					state = "low" if kind == front else "up"
				elif pose == "roar" and kind == front:
					state = "roar"
				cast.place("cherub_%s_%s" % [kind, state], face)
			var hand: Vector3 = Cherub.POSES[pose].get("right", Vector3(-1.3, 3.7, 1.0))
			var held := Basis(Vector3.BACK, 0.65).scaled(Vector3.ONE * 0.82)
			cast.place("cherub_sword%d" % (0 if pose == "stand0" else 1 if pose == "bow" else 2), body * Transform3D(held, hand))
			continue
		if (r[0] as String).begins_with("forsworn_"):
			# As his fight draws him (forsworn_sealed.gd): the blade dragged out behind his
			# sword side, the three seals on his plate.
			var pose := (r[0] as String).trim_prefix("forsworn_")
			var yaw := deg_to_rad(r[3])
			var big: float = r[4]
			var body := Encounter.stand(at, yaw, big, lean)
			cast.place(r[0], body)
			var open := float((Forsworn.POSES[pose] as Dictionary).get("open", 0.0)) > 0.5
			var gaze := Forsworn.gaze_xf(body, pose)
			cast.place("forsworn_gaze_open" if open else "forsworn_gaze_lid", gaze)
			if open:
				cast.place("forsworn_iris", gaze * Transform3D(Basis.IDENTITY, Vector3(0.0, -0.09, 0.07)))
			var hand := body * Forsworn.hand(pose)
			var tip := Vector3(hand.x, 0.0, hand.z) - (Vector3(sin(yaw), 0.0, cos(yaw)) * 4.6 + Vector3(cos(yaw), 0.0, -sin(yaw)) * 3.0) * big + Vector3.UP * 0.1
			cast.place("forsworn_sword", Forsworn.sword_xf(hand, tip).scaled_local(Vector3.ONE * big))
			if not open:
				for k in 3:
					cast.place("forsworn_seal", body * Forsworn.seal_xf(pose, k))
			continue
		cast.place(r[0], Encounter.stand(at, deg_to_rad(r[3]), r[4], 0.0 if r[0] == "maw" else lean))
	cast.finish()
	if WYRMS.has(_row):
		# After the street's own drawing of its figures this frame.
		var figures: Node = game.effects.arms.figures
		for w: Array in WYRMS[_row]:
			# The Wyrm lies on the street in its pieces at its stage's size, in a wave.
			if (w[0] as String).begins_with("wyrm"):
				var stage := int((w[0] as String)[4])
				var yaw := deg_to_rad(w[3])
				Beasts.wyrm_line(figures, stage, (w[0] as String).substr(6), _street + Vector3(w[1], w[4] if w.size() > 4 else 0.0, w[2]),
						Vector3(sin(yaw), 0.0, cos(yaw)), BoneWyrm.STAGE_SCALE[stage], 1.3)
				continue
			# The Rider stands up and leans back to the page.
			var upright := (w[0] as String).begins_with("rider_")
			figures.place(w[0], Encounter.stand(_street + Vector3(w[1], w[4] if w.size() > 4 else 0.0, w[2]), deg_to_rad(w[3]), 1.3 if upright else 1.0, 0.42 if upright else 0.0))
		figures.finish()
	church.seraph.start()
	if _row.begins_with("angel"):
		_angel(church, cam)
	church.seraph.finish()
	if _row == "light" and _patches.is_empty():
		_lights(church)
	for k in _patches.size():
		var p: RefCounted = _patches[k]
		if _view == 0 and _t < 1.3:
			p.warn(clampf(_t * 0.5 + 0.35, 0.0, 1.0))
		elif _view == 1:
			p.warn(clampf(_t * 0.4, 0.0, 1.0))
		elif _view > 1:
			p.burn()


func _lights(church: Node) -> void:
	_patches.append(church.light.open(Light.ROUND, _street + Vector3(-9, 0, 2), Vector3.RIGHT, Vector2(3.1, 0)))
	for c: Array in [[1.0, 4.0, 0.45], [4.5, 1.0, 1.1], [-2.0, 0.0, 0.1]]:
		_patches.append(church.light.open(Light.CROSS, _street + Vector3(c[0], 0, c[1]), Vector3(cos(c[2]), 0, sin(c[2])), Vector2(8.0, 1.15)))
	_patches.append(church.light.open(Light.LANE, _street + Vector3(8, 0, 0), Vector3(0.3, 0, 0.95).normalized(), Vector2(11, 0.75)))
	_patches.append(church.light.open(Light.CONE, _street + Vector3(-6, 0, 8), Vector3(-0.2, 0, 0.98).normalized(), Vector2(9, 0.5)))


## What is printed over the page: the plates, and the stamps at their size and large.
func _plates() -> void:
	var prints: Dictionary = preload("res://scripts/modes/endless/church/plate_art.gd").list()
	for key: String in prints:
		var print_of: Image = prints[key]
		var ground := Image.create_empty(print_of.get_width(), print_of.get_height(), false, Image.FORMAT_RGBA8)
		ground.fill(INK)
		print_of.convert(Image.FORMAT_RGBA8)
		ground.blend_rect(print_of, Rect2i(Vector2i.ZERO, print_of.get_size()), Vector2i.ZERO)
		ground.save_png(OS.get_environment("PLAAG_TEST_ROOT").path_join("plate_%s.png" % key))
	var sheet := Image.create_empty(1900, 420, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("b9a98a"))
	var x := 10
	for key in ["reliquary", "inquisitor", "bell_roch", "cherub", "archangel", "forsworn", "hanged_tree", "signet"]:
		for px: float in [1.0, 4.5]:
			var stamp: Image = Woodcut.raster(Woodcut.STAMPS[key][0], Woodcut.STAMPS[key][1], px).get_image()
			stamp.convert(Image.FORMAT_RGBA8)
			sheet.blend_rect(stamp, Rect2i(Vector2i.ZERO, stamp.get_size()), Vector2i(x, 20 if px < 2.0 else 110))
		x += 236
	sheet.save_png(OS.get_environment("PLAAG_TEST_ROOT").path_join("plate_stamps.png"))


## The Archangel as its own draw() puts it together, in two states.
func _angel(church: Node, cam: Camera3D) -> void:
	var Wings: GDScript = preload("res://scripts/modes/endless/church/wings.gd")
	var Seraph: GDScript = preload("res://scripts/modes/endless/church/seraph.gd")
	var plane: Node = church.seraph
	var b := cam.global_basis
	var size := clampf(cam.size / 56.0, 0.3, 1.5)
	# Keep the mask clear of the hole the shader opens over the Lead Rat.
	var lift := 2.0 if _view == 0 else 2.0 + cam.size * (0.25 if _row == "angel2" else 0.22)
	plane.global_transform = Transform3D(b.scaled_local(Vector3.ONE * size), _street + Vector3(0, 0, 4) + b.y * lift + b.z * 0.6)
	var long := cam.size / size * 0.40
	var down := _row == "angel2"
	var key := "kneel0" if down else "right"
	var shoulder := Vector2(0.62, 3.4 if down else 5.4)
	# Kneeling, as the game holds it (archangel.gd _open()).
	var wide: Array = Wings.WIDE["fallen" if down else "high"]
	var wide_left: Array = Wings.WIDE["fallen_l" if down else "high"]
	var upper: Array = Wings.UPPER["fallen" if down else "open"]
	var lower: Array = Wings.LOWER["fallen" if down else "open"]
	var eye := func(all: Array, z: float) -> void:
		for e: Array in all:
			plane.place("eye0" if down else "eye1", Transform3D(Basis(Vector3.BACK, e[2]) * Basis.from_scale(Vector3(e[1], e[1], 1)), Vector3(e[0].x, e[0].y, z)))
			if not down:
				plane.place("iris", Transform3D(Basis.from_scale(Vector3(e[1] * 0.4, e[1] * 0.4, 1)), Vector3(e[0].x - 0.2 * e[1], e[0].y - 0.1, z + 0.12)))
	for f: float in [-1.0, 1.0]:
		var arm: Array = wide if f > 0.0 else wide_left
		Wings.mass(plane, shoulder + Vector2(0.0, 0.2), f, long, arm, -2.5, 3, 0.0, 3 + int(f))
		Wings.mass(plane, shoulder + Vector2(-0.1, 0.4), f, 6.4, upper, -1.95, 3, 0.0, 11 + int(f), true)
		Wings.mass(plane, Vector2(0.45, shoulder.y - 2.0), f, 5.6, lower, -1.95, 3, 0.0, 21 + int(f), true)
		eye.call(Wings.mass_eyes(shoulder + Vector2(0.0, 0.2), f, long, arm, 3, 3 + int(f)), -2.0)
	var head: Vector3 = Seraph.head_at(key) + Vector3(0, 0.1, -2.0)
	if down:
		plane.place("maw0", Transform3D(Basis.from_scale(Vector3(1.35, 1.35, 1)), Seraph.head_at(key) + Vector3(0, -1.55, -0.3)))
	else:
		for k in 3:
			var d := Vector2.from_angle(PI * 0.5 + TAU * k / 3 + 0.3 * k)
			eye.call([[Vector2(head.x, head.y) + d * 2.96, 0.66 - 0.08 * k, d.angle() + PI * 0.5]], head.z + 0.2)
		for f: float in [-1.0, 1.0]:
			plane.place("hoop", Transform3D(Basis(Vector3.BACK, f * 0.42) * Basis.from_scale(Vector3(6.2, 1.5, 1.0)), head + Vector3(0, -0.4, -0.5 - 0.2 * f)))
	plane.place("angel_" + key, Transform3D.IDENTITY)
	plane.place("mask2" if down else "mask1", Transform3D(Basis(Vector3.BACK, 0.14) * Basis.from_scale(Vector3.ONE * 1.5), Seraph.head_at(key)))
	plane.place("halo_r" if down else "halo", Transform3D(Basis.from_scale(Vector3(3.4, 3.4, 1)), Seraph.head_at(key) + Vector3(0, 0.1, -2.0)))
	plane.place("sword0", Transform3D(Basis(Vector3.BACK, 1.9 if not down else PI + 0.06) * Basis.from_scale(Vector3(1.15, 1.1 if not down else 0.42, 1)), Seraph.sword_hand(key) + Vector3(0, 0, 0.55)))
