extends RefCounted
## The drawings of the owner's third beta (docs/work/gods/feedback_beta3.md) against the
## cut budget (20 ms, 6000 triangles; docs/work/gods/anim/gatewarden.md): the first
## hunter's or Elite's every pose, and the thrown and laid drawings of the pass, each
## cut, prepared and made into its mesh on this thread, the best of six. Opt-in
## (--playground-cuts); the Gatewarden and Wrath measure their own (playground_duel.gd).
const Bosses := preload("res://scripts/modes/endless/bosses/foundry.gd")
const Elites := preload("res://scripts/modes/endless/elites/foundry.gd")
const Play := preload("res://scripts/modes/endless/elites/play.gd")
const Young := preload("res://scripts/modes/endless/young_meshes.gd")
const Figures := preload("res://scripts/modes/endless/street_figures.gd")
const Siege := preload("res://scripts/modes/endless/trebuchet_meshes.gd")
## Cerberus's fire in flight; the Piper's note; the Gravedigger Captain's graves and
## quicklime (draw11); the Abbot's wall standing and crumbling, its top cut too; what the
## throwers' throws fly as and leave lying (throw_meshes.gd).
const TOKENS := ["hellfire0", "hellfire1", "hellfire2", "note", "grave_open", "grave_filled", "lime", "lime_burn", "bone_wall2", "bone_wall3", "bone_wall4",
	"cloud0", "cloud1", "cloud2", "burst_pot", "gust0", "gust1", "gust2", "vitriol0", "vitriol1", "vitriol2",
	"jaws", "jaws_wait0", "jaws_wait1", "jaws_shut", "bait", "net_fly0", "net_fly1", "net_fly2", "net_laid",
	"chain_ground", "chain_loose", "chain_fallen"]


static func asked() -> bool:
	return "--playground-cuts" in OS.get_cmdline_user_args() or "--playground-cuts" in OS.get_cmdline_args()


static func measure(entry: String) -> void:
	var kind := entry.get_slice(":", 0)
	var jobs := []
	var elite := kind.capitalize()
	if Play.KINDS.has(elite):
		for pose: String in Play.KINDS[elite].POSES:
			jobs.append([pose, _elite.bind(elite, pose)])
	elif Bosses.KINDS.has(kind):
		var art: GDScript = Bosses.KINDS[kind]
		for pose: String in art.POSES:
			jobs.append([pose, _boss.bind(kind, pose, 0)])
			if bool(art.AIMED.get(pose, false)):
				for q: int in [1, 2, 3]:
					jobs.append(["%s@%d" % [pose, q], _boss.bind(kind, pose, q)])
	_report(kind, jobs)
	var marks := []
	for token: String in TOKENS:
		marks.append(["token_" + token, _boss.bind("token", token, 0)])
	_report("marks", marks)
	# The Perk's rooted Young and the street it breaks, inked as the street inks them.
	var figures: Node3D = Figures.new()
	var rooted := []
	for key: String in Young.ROOTED_KEYS:
		rooted.append([key, func() -> ArrayMesh: return Young.ink(figures, Young.prepared(key))])
	_report("rooted", rooted)
	# The siege stone's crater, cut once when the engines are set up.
	_report("laid", [["crater", func() -> ArrayMesh: return Siege.crater(figures)]])
	figures.free()


## The Church's drawings (beta 4): every set of a Church guest's own list made into its mesh
## on this thread, as its cast does one a frame (church/schedule.gd _print): its prepare
## once, its mesh the best of three. The sets are cut together on a worker (schedule.gd
## _cut), so the whole list's cut is timed once and shared out among them.
const CHURCH := {
	"cherub": "res://scripts/modes/endless/church/cherub_cast.gd",
	"forsworn": "res://scripts/modes/endless/church/forsworn_cast.gd",
	"archangel": "res://scripts/modes/endless/church/seraph.gd",
	"inquisitor": "res://scripts/modes/endless/church/inquisitor_meshes.gd",
	"bell": "res://scripts/modes/endless/church/bell_meshes.gd",
	"reliquary": "res://scripts/modes/endless/church/reliquary_meshes.gd",
	"works": "res://scripts/modes/endless/church/works.gd",
}


static func church(kind: String) -> void:
	for what: String in [kind, "works"] if CHURCH.has(kind) else []:
		var from := Time.get_ticks_usec()
		var sets: Dictionary = (load(CHURCH[what]) as GDScript).call("list")
		var cut_ms := (Time.get_ticks_usec() - from) / 1000.0 / maxf(1.0, sets.size())
		var cast: Node3D = preload("res://scripts/modes/endless/church/cast.gd").new()
		var worst := [0.0, ""]
		var most := [0, ""]
		for key: String in sets:
			var s: RefCounted = sets[key]
			from = Time.get_ticks_usec()
			s.call("prepare")
			var ready_ms := (Time.get_ticks_usec() - from) / 1000.0
			var best := INF
			var tris := 0
			for go in 3:
				from = Time.get_ticks_usec()
				var mesh: ArrayMesh = s.call("mesh", cast)
				best = minf(best, (Time.get_ticks_usec() - from) / 1000.0)
				tris = 0
				for k in mesh.get_surface_count():
					tris += mesh.surface_get_array_len(k) / 3
			var ms := cut_ms + ready_ms + best
			print("PLAYGROUND cut church:%s key=%s ms=%.2f tris=%d" % [what, key, ms, tris])
			if ms > worst[0]:
				worst = [ms, key]
			if tris > most[0]:
				most = [tris, key]
		cast.free()
		print("PLAYGROUND cuts church:%s drawings=%d worst_ms=%.2f (%s) most_tris=%d (%s) %s" % [what, sets.size(), worst[0], worst[1], most[0], most[1],
			"within" if worst[0] < 20.0 and most[0] < 6000 else "OVER"])


static func _report(what: String, jobs: Array) -> void:
	if jobs.is_empty():
		return
	var worst := [0.0, ""]
	var most := [0, ""]
	# The Foundry may be cutting the same kind on its worker at first: the round
	# twice through, the best of six, so that the times are the cuts' own.
	var bests := {}
	for job: Array in jobs + jobs:
		var best: float = bests.get(job[0], INF)
		var tris := 0
		for go in 3:
			var from := Time.get_ticks_usec()
			var mesh: ArrayMesh = (job[1] as Callable).call()
			best = minf(best, (Time.get_ticks_usec() - from) / 1000.0)
			tris = 0
			for s in mesh.get_surface_count():
				var indexed := mesh.surface_get_array_index_len(s)
				tris += (indexed if indexed > 0 else mesh.surface_get_array_len(s)) / 3
		if not bests.has(job[0]):
			bests[job[0]] = best
			continue
		print("PLAYGROUND cut %s key=%s ms=%.2f tris=%d" % [what, job[0], best, tris])
		if best > worst[0]:
			worst = [best, job[0]]
		if tris > most[0]:
			most = [tris, job[0]]
	print("PLAYGROUND cuts %s drawings=%d worst_ms=%.2f (%s) most_tris=%d (%s) %s" % [what, jobs.size(), worst[0], worst[1], most[0], most[1],
		"within" if worst[0] < 20.0 and most[0] < 6000 else "OVER"])


static func _elite(kind: String, pose: String) -> ArrayMesh:
	var k: RefCounted = Play.KINDS[kind].cut(pose)
	k.prepare()
	return k.commit(Elites.ink(kind))


static func _boss(kind: String, pose: String, quarter: int) -> ArrayMesh:
	var k: RefCounted = Bosses.KINDS[kind].cut(pose, quarter)
	k.prepare()
	return k.commit(Bosses.ink(Bosses.token_ink(pose) if kind == "token" else kind))
