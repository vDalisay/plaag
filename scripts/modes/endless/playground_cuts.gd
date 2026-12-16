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
## Cerberus's fire in flight; the Piper's note; what the throwers' throws fly as and leave
## lying (throw_meshes.gd).
const TOKENS := ["hellfire0", "hellfire1", "hellfire2", "note",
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
