## Opt-in film of the Colony's own rats (--endless-probe --rats-film): the Colony
## small and large, a Pup beside an Adult close up, the Lead Rat close up in its
## poses and in a crowd, Blight motes lying and taken, and death bursts one at a
## time and by the dozen, every drawing caught at a slowed clock. Pictures and a
## contact sheet go to PLAAG_TEST_ROOT; a headless run still checks the counts.
extends Node

const SHEET_CELL := Vector2i(480, 270)
const Cut := preload("res://scripts/modes/endless/colony_cut.gd")

var game: Node
var _started := false
var _view := 0.0                 # metres of street the page is high; 0: the game's own
var _shots: Array[Image] = []
var _n := 0
var _notes := PackedStringArray()
var _ok := true
var _hold_lunge := false
var _hint: Control               # the once-a-session Surge prompt, kept out of the pictures


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100


func _process(_delta: float) -> void:
	if game == null or game.director == null:
		return
	# Nothing may end the street or stop it with a page while the film runs.
	game._rat.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	if _view > 0.0:
		var cam: Camera3D = game._camera
		cam.swarm_view = false
		cam.max_swarm_zoom = 0.0
		cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
		cam._cur_distance = cam.distance
	if _hold_lunge:
		game._rat._lunge_t = 0.01
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	if _started or game.director.elapsed < 1.2:
		return
	_started = true
	_run()


func _run() -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony
	var motes: Node = game.motes
	_clear_street()
	# One open patch of street for everything, well away from the people.
	var home := _clear(lead.global_position, 9, 6)
	_put_lead(home)
	await _wait(0.5)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rats-look="):
			await _look(home, arg.get_slice("=", 1))
			return

	# Blight motes lying in the street beside the Lead Rat alone, then taken by
	# three rats running through them, then pulled in by the Lead Rat.
	var heap := home + Vector3(5.2, 0.0, 0.0)
	motes.drop(heap + Vector3(-0.6, 0.0, -0.9), 1.0)
	motes.drop(heap + Vector3(0.9, 0.0, -0.3), 2.0)
	motes.drop(heap + Vector3(-0.4, 0.0, 1.0), 6.0)
	motes.drop(heap + Vector3(0.7, 0.0, 1.1), 12.0)
	var dropped: int = motes.active_count()
	var before_colony: int = motes.collected_by_colony
	var before_lead: int = motes.collected_by_lead
	_view = 13.0
	await _wait(0.6)
	await _save("motes_lying_13")
	_view = 8.0
	await _wait(0.3)
	await _save("motes_lying_close")
	Engine.time_scale = 0.15
	for i in 3:
		colony.spawn_adult_at(_open_near(heap + Vector3(2.4, 0.0, -0.8 + 0.8 * i)))
	for k in 6:
		await _wait(1.0 / 12.0 / 0.15)
		await _save("motes_taken_%d" % k)
	motes.drop(home + Vector3(2.7, 0.0, -1.3), 3.0)
	motes.drop(home + Vector3(2.3, 0.0, 1.5), 5.0)
	for k in 5:
		await _wait(1.0 / 12.0 / 0.15)
		await _save("motes_pulled_%d" % k)
	Engine.time_scale = 1.0
	await _wait(0.8)
	_check(dropped >= 4, "motes dropped %d" % dropped)
	_check(motes.collected_by_colony > before_colony, "colony took %d" % (motes.collected_by_colony - before_colony))
	_check(motes.collected_by_lead > before_lead, "lead took %d" % (motes.collected_by_lead - before_lead))

	# A death burst, one rat, every drawing at a slowed clock.
	_put_lead(home)
	_view = 6.0
	await _wait(0.6)
	var bursts_before: int = game.rat_burst.total_bursts
	var losses_before: int = colony.losses
	Engine.time_scale = 0.08
	game.rat_burst.burst(home + Vector3(2.6, 0.0, -0.6), 1.0)
	game.rat_burst.burst(home + Vector3(-2.4, 0.0, 0.9), 0.72)
	await get_tree().process_frame
	for k in 6:
		await _save("burst_one_%d" % k)
		await _wait(1.0 / 12.0 / 0.08)
	Engine.time_scale = 1.0

	# The Colony small: about twenty, gathered and then on the run.
	for i in 15:
		colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(i * 0.9), 0.0, sin(i * 0.9)) * (1.0 + 0.12 * i)))
	colony._litter = 1000.0
	for i in 5:
		colony.spawn_pup(_open_near(lead.global_position + Vector3(cos(i * 1.7 + 0.4), 0.0, sin(i * 1.7 + 0.4)) * 1.6))
	_view = 16.0
	await _wait(1.6)
	await _save("small_gathered")
	_steer(Vector3(1.0, 0.0, 0.2))
	await _wait(1.1)
	await _save("small_running")
	await _wait(0.17)
	await _save("small_running_b")
	_steer(Vector3.ZERO)

	# A Pup beside an Adult, close up: on the run, then gathered.
	_view = 5.5
	_steer(Vector3(-1.0, 0.0, -0.1))
	await _wait(0.9)
	await _save("close_running")
	await _wait(0.09)
	await _save("close_running_b")
	_steer(Vector3.ZERO)
	await _wait(1.4)
	await _save("close_gathered")
	_view = 13.0
	await _wait(0.4)
	await _save("view13_gathered")

	# The Lead Rat close up: running, gathered, sitting, biting.
	_view = 6.0
	_steer(Vector3(0.3, 0.0, -1.0))
	await _wait(0.7)
	await _save("lead_run_a")
	await _wait(0.09)
	await _save("lead_run_b")
	await _wait(0.09)
	await _save("lead_run_c")
	_steer(Vector3(-0.3, 0.0, 1.0))
	await _wait(0.6)
	_steer(Vector3.ZERO)
	await _wait(0.6)
	await _save("lead_gathered")
	await _wait(2.4)
	await _save("lead_sitting")
	Engine.time_scale = 0.1
	_hold_lunge = true
	await _wait(0.4)
	await _save("lead_bite_gape")
	_hold_lunge = false
	game._rat._lunge_t = lead.LUNGE_OUT + 0.02
	await _wait(0.25)
	await _save("lead_bite_snap")
	Engine.time_scale = 1.0
	await _wait(0.4)

	# The Colony large: about four hundred, gathered and on the run.
	_put_lead(home)
	colony._litter = 1000.0
	for i in 300:
		colony.spawn_adult_at(_open_near(home + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.5)))
	colony._litter = 1000.0
	for i in 80:
		colony.spawn_pup(_open_near(home + Vector3(cos(i * 2.1), 0.0, sin(i * 2.1)) * (1.0 + sqrt(float(i)) * 0.6)))
	colony.settle()
	_view = 34.0
	await _wait(2.5)
	await _save("large_gathered")
	_steer(Vector3(1.0, 0.0, -0.3))
	await _wait(1.6)
	await _save("large_running")
	_steer(Vector3(-1.0, 0.0, 0.3))
	await _wait(1.2)
	_steer(Vector3.ZERO)
	await _wait(1.6)
	_view = 13.0
	await _wait(0.4)
	await _save("lead_in_crowd_13")
	_view = 23.5
	await _wait(0.4)
	await _save("lead_in_crowd_23")

	# Motes lying over the black swarm, out of the rats' reach for the picture.
	motes.magnet = 0.0
	for k in 6:
		var a := TAU * k / 6.0
		motes.drop(_open_near(lead.global_position + Vector3(cos(a), 0.0, sin(a)) * (2.5 + k)), 1.0 + 2.0 * k)
	_view = 13.0
	await _wait(0.5)
	await _save("motes_on_swarm_13")
	_view = 34.0
	await _wait(0.4)
	await _save("motes_on_swarm_34")
	motes.magnet = 1.0

	# Dozens at once: a blow in the middle of the crowd, every drawing.
	_view = 23.5
	await _wait(0.3)
	var at: Vector3 = lead.global_position + Vector3(4.0, 0.0, 0.0)
	Engine.time_scale = 0.08
	var hit: int = colony.kill_followers_in_circle(at, 3.2).size()
	for k in 6:
		await _wait(1.0 / 12.0 / 0.08)
		await _save("burst_many_%d" % k)
	Engine.time_scale = 1.0
	await _wait(0.5)
	var killed: int = colony.losses - losses_before
	var bursts: int = game.rat_burst.total_bursts - bursts_before
	_check(hit >= 10, "blow hit %d" % hit)
	_check(bursts >= killed + 2, "bursts %d for %d dead" % [bursts, killed])
	_check(colony.get_node_or_null("Fallen") == null, "no bodies")
	_sheet()
	print("RATS_FILM ok=%s %s" % [_ok, " ".join(_notes)])
	get_tree().quit(0 if _ok else 1)


## A quick look while cutting (--rats-look=colony|lead|motes|burst): a few
## pictures of one thing and out.
func _look(home: Vector3, what: String) -> void:
	var lead: Node3D = game._rat
	var colony: Colony = game._colony
	if what == "colony":
		# About twenty close up: sixteen Adults and five Pups.
		for i in 16:
			colony.spawn_adult_at(_open_near(home + Vector3(cos(i * 0.9), 0.0, sin(i * 0.9)) * (1.0 + 0.12 * i)))
		colony._litter = 1000.0
		for i in 5:
			colony.spawn_pup(_open_near(home + Vector3(cos(i * 1.7 + 0.4), 0.0, sin(i * 1.7 + 0.4)) * 1.5))
		_view = 5.5
		await _wait(1.6)
		await _save("look_close_gathered")
		_steer(Vector3(1.0, 0.0, 0.15))
		await _wait(0.8)
		await _save("look_close_running")
		await _wait(0.09)
		await _save("look_close_running_b")
		_view = 13.0
		await _wait(0.2)
		await _save("look_13_running")
		_steer(Vector3(-1.0, 0.0, -0.15))
		await _wait(0.8)
		_steer(Vector3.ZERO)
		await _wait(1.0)
		await _save("look_13_gathered")
		# About four hundred: the twenty and three hundred Adults and eighty Pups more.
		for i in 300:
			colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.5)))
		colony._litter = 1000.0
		for i in 80:
			colony.spawn_pup(_open_near(lead.global_position + Vector3(cos(i * 2.1), 0.0, sin(i * 2.1)) * (1.0 + sqrt(float(i)) * 0.6)))
		colony.settle()
		_view = 13.0
		await _wait(2.0)
		await _save("look_400_13")
		_steer(Vector3(1.0, 0.0, 0.3))
		await _wait(1.0)
		await _save("look_400_13_running")
		_steer(Vector3.ZERO)
		await _wait(1.2)
		_view = 34.0
		await _wait(0.3)
		await _save("look_400_34")
		_notes.append("followers=%d" % colony.sim.rat_count())
		for source: MultiMeshInstance3D in [colony._adult_mmi, colony._pup_mmi]:
			var mesh: Mesh = source.multimesh.mesh
			_notes.append("%s_verts=%d/%d" % [source.name, mesh.surface_get_array_len(0), mesh.surface_get_array_index_len(0)])
	elif what == "lead":
		# --rats-view=<m> looks closer while cutting.
		var close := 4.0
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--rats-view="):
				close = float(arg.get_slice("=", 1))
		_view = close
		_steer(Vector3(0.3, 0.0, -1.0))
		await _wait(0.6)
		await _save("look_lead_run_a")
		await _wait(0.09)
		await _save("look_lead_run_b")
		_steer(Vector3(1.0, 0.0, 0.0))
		await _wait(0.5)
		await _save("look_lead_run_side")
		_steer(Vector3.ZERO)
		await _wait(0.6)
		await _save("look_lead_gathered")
		await _wait(2.4)
		await _save("look_lead_sitting")
		# Turned away up the page, then toward it, and the bite toward it.
		_steer(Vector3(0.15, 0.0, -1.0))
		await _wait(0.25)
		_steer(Vector3.ZERO)
		await _wait(0.7)
		await _save("look_lead_away")
		_steer(Vector3(-0.2, 0.0, 1.0))
		await _wait(0.25)
		_steer(Vector3.ZERO)
		await _wait(0.7)
		await _save("look_lead_toward")
		Engine.time_scale = 0.1
		_hold_lunge = true
		await _wait(0.4)
		await _save("look_lead_gape")
		_hold_lunge = false
		game._rat._lunge_t = lead.LUNGE_OUT + 0.02
		await _wait(0.25)
		await _save("look_lead_snap")
		Engine.time_scale = 1.0
		# Side on for the 13 m views, where the crown does not cover the face.
		_steer(Vector3(1.0, 0.0, 0.05))
		await _wait(0.25)
		_steer(Vector3.ZERO)
		_view = 13.0
		await _wait(0.6)
		await _save("look_lead_13")
		for i in 260:
			colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.5)))
		colony._litter = 1000.0
		for i in 40:
			colony.spawn_pup(_open_near(lead.global_position + Vector3(cos(i * 2.1), 0.0, sin(i * 2.1)) * (1.0 + sqrt(float(i)) * 0.6)))
		colony.settle()
		_view = 13.0
		await _wait(1.6)
		await _save("look_lead_crowd_13")
		Engine.time_scale = 0.1
		_hold_lunge = true
		await _wait(0.4)
		await _save("look_lead_crowd_13_gape")
		_hold_lunge = false
		Engine.time_scale = 1.0
		await _wait(0.3)
		_view = 23.5
		await _wait(0.3)
		await _save("look_lead_crowd_23")
	elif what == "marks":
		await _marks()
	elif what == "motes":
		var motes: Node = game.motes
		var heap := home + Vector3(2.4, 0.0, 0.0)
		motes.magnet = 0.0
		for k in 9:
			motes.drop(heap + Vector3(-0.6 + 0.9 * (k % 3), 0.0, -1.1 + 1.1 * (k / 3)), [0.8, 1.6, 3.5][k % 3])
		_view = 4.0
		await _wait(0.6)
		await _save("look_motes_4")
		await _wait(1.0 / 6.0)
		await _save("look_motes_4_b")
		_view = 13.0
		await _wait(0.2)
		await _save("look_motes_13")
		motes.magnet = 1.0
		_put_lead(home + Vector3(-3.0, 0.0, 0.0))
		Engine.time_scale = 0.15
		for i in 3:
			colony.spawn_adult_at(_open_near(heap + Vector3(2.0, 0.0, -0.8 + 0.8 * i)))
		_view = 9.0
		for k in 5:
			await _wait(1.0 / 12.0 / 0.15)
			await _save("look_motes_taken_%d" % k)
		motes.drop(lead.global_position + Vector3(-2.6, 0.0, -1.2), 3.0)
		motes.drop(lead.global_position + Vector3(-2.3, 0.0, 1.4), 1.0)
		for k in 4:
			await _wait(1.0 / 12.0 / 0.15)
			await _save("look_motes_pulled_%d" % k)
		Engine.time_scale = 1.0
		for i in 160:
			colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.5)))
		await _wait(1.2)
		motes.magnet = 0.0
		for k in 14:
			motes.drop(lead.global_position + Vector3(cos(k * 1.3), 0.0, sin(k * 1.3)) * (4.5 + 0.4 * k), 1.0 + 0.5 * (k % 4))
		_view = 23.5
		await _wait(0.5)
		await _save("look_motes_crowd_23")
		_view = 13.0
		await _wait(0.2)
		await _save("look_motes_crowd_13")
		motes.magnet = 1.0
	elif what == "burst":
		_view = 6.0
		await _wait(0.3)
		Engine.time_scale = 0.08
		game.rat_burst.burst(home + Vector3(1.6, 0.0, -0.4), 1.0)
		game.rat_burst.burst(home + Vector3(-1.5, 0.0, 0.7), 0.72)
		await get_tree().process_frame
		for k in 6:
			await _save("look_burst_%d" % k)
			await _wait(1.0 / 12.0 / 0.08)
		Engine.time_scale = 1.0
		for i in 160:
			colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.5)))
		await _wait(1.4)
		_view = 13.0
		await _wait(0.2)
		Engine.time_scale = 0.08
		colony.kill_followers_in_circle(lead.global_position + Vector3(2.5, 0.0, 0.0), 2.6)
		await get_tree().physics_frame
		await get_tree().physics_frame
		await get_tree().process_frame
		for k in 5:
			await _save("look_burst_many_%d" % k)
			await _wait(1.0 / 12.0 / 0.08)
		Engine.time_scale = 1.0
		_view = 6.0
		await _wait(0.2)
		Engine.time_scale = 0.08
		game.rat_burst.burst(lead.global_position + Vector3(-2.0, 0.0, 0.0), 2.2)
		await get_tree().process_frame
		for k in 5:
			await _save("look_burst_lead_%d" % k)
			await _wait(1.0 / 12.0 / 0.08)
		Engine.time_scale = 1.0
	_sheet()
	print("RATS_FILM ok=%s look=%s %s" % [_ok, what, " ".join(_notes)])
	get_tree().quit(0 if _ok else 1)


## Every mark the Colony's rats may carry, side by side on the street, each rat
## at a seed chosen for it: the Adult's six families of gouges; it paler,
## splashed over the shoulders, the flank or the rump, slashed, clawed; one-eyed,
## torn at the left ear or the right, bitten at the tail, shaggy, sleek; the
## Pup's three families, splashed and paler; a plain rat and a hurt one.
## Standing, at the gallop, and from 13 m.
func _marks() -> void:
	var colony: Colony = game._colony
	var lead: Node3D = game._rat
	lead.visible = false
	var adult: Dictionary = Cut.ADULT
	var pup: Dictionary = Cut.PUP
	var rows: Array = [
		[[adult, 0, 0], [adult, 1, 0], [adult, 2, 0], [adult, 3, 0], [adult, 4, 0], [adult, 5, 0]],
		[[adult, -1, Cut.T_PALE], [adult, -1, Cut.T_SADDLE], [adult, -1, Cut.T_FLANK], [adult, -1, Cut.T_RUMP], [adult, -1, Cut.T_SCAR], [adult, -1, Cut.T_CLAWS]],
		[[adult, -1, Cut.T_ONE_EYE], [adult, -1, Cut.T_TORN_L], [adult, -1, Cut.T_TORN_R], [adult, -1, Cut.T_DOCKED], [adult, -1, Cut.T_SHAGGY], [adult, -1, Cut.T_SLEEK]],
		[[pup, 0, 0], [pup, 1, 0], [pup, 2, 0], [pup, -1, Cut.T_SADDLE], [pup, -1, Cut.T_PALE], [adult, -2, 0], [adult, -3, 0]],
	]
	var batches: Array[MultiMesh] = []
	for source: MultiMeshInstance3D in [colony._adult_mmi, colony._pup_mmi]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = source.multimesh.mesh
		mm.instance_count = 32
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = source.material_override
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-1e4, -10, -1e4), Vector3(2e4, 40, 2e4))
		game.add_child(node)
		batches.append(mm)
	var middle := lead.global_position + Vector3(0.0, 0.0, 1.4)
	var placed: Array[Array] = []
	for r in rows.size():
		var row: Array = rows[r]
		for c in row.size():
			var cell: Array = row[c]
			var kind: Dictionary = cell[0]
			var family: int = cell[1]
			var h := 0.2 + 0.8 * _seed_for(kind, family, int(cell[2]))
			var colour := Cut.coat(h, 0.0)
			if family == -2:
				colour = Color(0.0, 0.065, 0.585, 0.25)  # the piebald coat: no seed, the old cut
			elif family == -3:
				colour = Cut.coat(0.62, 0.62)  # a fresh hit
			var mm: MultiMesh = batches[1 if kind.has("pup") else 0]
			var at := middle + Vector3((c - 3.0) * 1.5, 0.0, (r - 1.5) * 1.1)
			var size := 0.54 if kind.has("pup") else 0.92
			var slot := mm.visible_instance_count
			mm.visible_instance_count += 1
			mm.set_instance_transform(slot, Transform3D(Basis(Vector3.UP, -PI * 0.5).scaled(Vector3.ONE * size), Vector3(at.x, 0.02, at.z)))
			mm.set_instance_color(slot, colour)
			placed.append([mm, slot, colour])
	# Past the street's title.
	_put_lead(middle)
	_view = 6.6
	await _wait(2.2)
	await _save("look_marks_standing")
	# The one-eyed rat and the two torn ears, closer still.
	_put_lead(middle + Vector3(-3.4, 0.0, 0.55))
	_view = 2.2
	await _wait(0.7)
	await _save("look_marks_heads")
	# Each row close, in halves.
	for r in rows.size():
		for half in 2:
			var x := (-2.25 + half * 5.25) if r == 3 else (-3.0 + half * 4.5)
			_put_lead(middle + Vector3(x, 0.0, (r - 1.5) * 1.1))
			_view = 3.3
			await _wait(0.7)
			await _save("look_marks_row%d_%d" % [r + 1, half + 1])
	# At the gallop and turned about, so the other flank is seen.
	_put_lead(middle)
	_view = 6.6
	await _wait(0.7)
	for p: Array in placed:
		var colour: Color = p[2]
		colour.a = 0.9
		var mm: MultiMesh = p[0]
		var turned := mm.get_instance_transform(int(p[1]))
		turned.basis = Basis(Vector3.UP, PI) * turned.basis
		mm.set_instance_transform(int(p[1]), turned)
		mm.set_instance_color(int(p[1]), colour)
	await _wait(0.3)
	await _save("look_marks_gallop")
	_view = 13.0
	await _wait(0.3)
	await _save("look_marks_13")
	# How often each mark comes up, over many seeds, as the shader chooses.
	var counts := {}
	for n in 4000:
		var u := Cut.seed_of(randf_range(0.0, 1.0))
		var t := Cut.traits(u, adult)
		counts["F%d" % int(t.family)] = int(counts.get("F%d" % int(t.family), 0)) + 1
		for g: Variant in t:
			if g is int:
				counts[g] = int(counts.get(g, 0)) + 1
	var shares := PackedStringArray()
	for key: Variant in counts:
		shares.append("%s:%.1f%%" % [str(key), 100.0 * int(counts[key]) / 4000.0])
	_notes.append("shares=" + ",".join(shares))
	for source: MultiMeshInstance3D in [colony._adult_mmi, colony._pup_mmi]:
		var mesh: Mesh = source.multimesh.mesh
		_notes.append("%s_verts=%d/%d" % [source.name, mesh.surface_get_array_len(0), mesh.surface_get_array_index_len(0)])


## A seed whose rat has `family` (or any, -1) and of the marks only `want`.
func _seed_for(kind: Dictionary, family: int, want: int) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + family * 31 + want * 101 + (5 if kind.has("pup") else 0)
	var marks: Array[int] = [Cut.T_PALE, Cut.T_SADDLE, Cut.T_FLANK, Cut.T_RUMP, Cut.T_SCAR, Cut.T_CLAWS, Cut.T_ONE_EYE, Cut.T_TORN_L, Cut.T_TORN_R, Cut.T_DOCKED]
	for n in 40000:
		var u := rng.randf_range(0.002, 0.997)
		var t := Cut.traits(u, kind)
		var fits := family < 0 or int(t.family) == family
		for g: int in marks:
			fits = fits and t.has(g) == (g == want)
		if want == Cut.T_SHAGGY or want == Cut.T_SLEEK:
			fits = fits and t.has(want)
		elif want == 0:
			fits = fits and not t.has(Cut.T_SHAGGY) and not t.has(Cut.T_SLEEK)
		if fits and Cut.traits(u - 3e-5, kind) == t and Cut.traits(u + 3e-5, kind) == t:
			return u
	_check(false, "no seed for %d %d" % [family, want])
	return 0.5


func _put_lead(at: Vector3) -> void:
	var lead: Node3D = game._rat
	lead.global_position = Vector3(at.x, lead.global_position.y, at.z)
	if lead is CharacterBody3D:
		(lead as CharacterBody3D).velocity = Vector3.ZERO
	_clear_street()


## The most open street round `around` (`half_x` either way, `half_z` towards
## the page), well away from anyone of the town; the nearest of the best.
func _clear(around: Vector3, half_x: int, half_z: int) -> Vector3:
	var best := around
	var best_open := -1
	for ring in 20:
		for k in 12:
			var a := TAU * k / 12.0
			var p := around + Vector3(cos(a), 0.0, sin(a)) * ring * 4.0
			var near_person := false
			for person: Node3D in get_tree().get_nodes_in_group("townsfolk"):
				near_person = near_person or (not person.is_in_group("prey") and person.global_position.distance_to(p) < 14.0)
			if near_person:
				continue
			var open := 0
			for x in range(-half_x, half_x + 1):
				for z in range(-half_z, half_z + 1):
					open += 0 if game._colony.nav.is_blocked_xy(p.x + x, p.z + z) else 1
			if open > best_open:
				best_open = open
				best = p
	_notes.append("patch_open=%d/%d" % [best_open, (2 * half_x + 1) * (2 * half_z + 1)])
	return best

## People and Prey out of the way, so the rats are what is seen.
func _clear_street() -> void:
	for c: Node3D in game.prey.creatures.duplicate():
		game.prey._leave(c)
	game.prey._direct = 120.0


func _steer(to: Vector3) -> void:
	var dir := to.normalized() if to.length_squared() > 0.0001 else Vector3.ZERO
	for pair: Array in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
		if float(pair[1]) > 0.05:
			Input.action_press(pair[0], float(pair[1]))
		else:
			Input.action_release(pair[0])


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _check(pass_: bool, note: String) -> void:
	_notes.append(("" if pass_ else "FAIL:") + note.replace(" ", "_"))
	_ok = _ok and pass_


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String) -> void:
	_n += 1
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join("rats_%02d_%s.jpg" % [_n, tag]), 0.92)
	img.resize(SHEET_CELL.x, SHEET_CELL.y, Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGB8)
	_shots.append(img)


func _sheet() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if _shots.is_empty() or root.is_empty():
		return
	var cols := 6
	var rows := ceili(_shots.size() / float(cols))
	var sheet := Image.create(SHEET_CELL.x * cols, SHEET_CELL.y * rows, false, Image.FORMAT_RGB8)
	for i in _shots.size():
		sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, SHEET_CELL), Vector2i(i % cols, i / cols) * SHEET_CELL)
	sheet.save_jpg(root.path_join("rats_sheet.jpg"), 0.9)
