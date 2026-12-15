extends RefCounted
## The street foes' drawings against their budgets (docs/work/gods/anim/church.md): every
## drawing of the Inquisitor, the Bell's ringer and the Reliquary cut, prepared and made into
## its mesh one at a time, the best of three, under 20 ms, and under 6000 triangles. The old
## drawings they stand in for are measured beside them for the record (once: they are cut together).
## Run by tests/boss_review.gd (`--endless-check --boss-review`), on the Church's own cast.

const People := preload("res://scripts/modes/endless/church/people.gd")
const Works := preload("res://scripts/modes/endless/church/works.gd")
const Knife := preload("res://scripts/modes/endless/church/knife.gd")
const Inquisitor := preload("res://scripts/modes/endless/church/inquisitor_meshes.gd")
const Bell := preload("res://scripts/modes/endless/church/bell_meshes.gd")
const Reliquary := preload("res://scripts/modes/endless/church/reliquary_meshes.gd")
const MOST_MS := 20.0
const MOST_TRIS := 6000

var _cast: Node
var _bad := 0


func run(cast: Node) -> bool:
	_cast = cast
	var inquisitor := {}
	for key: String in Inquisitor.keys():
		inquisitor[key] = func() -> Variant: return Inquisitor.figure(Inquisitor.pose(key))
	inquisitor["inq_cross"] = func() -> Variant:
		var s := Knife.Set.new()
		Inquisitor.cross(s)
		return s
	for how: String in ["open", "turn", "shut"]:
		inquisitor["inq_tome_" + how] = func() -> Variant:
			var s := Knife.Set.new()
			Inquisitor.book(s, how)
			return s
	_measure("inquisitor", inquisitor, true)
	var bell := {}
	for key: String in Bell.keys():
		bell[key] = func() -> Variant: return People.person(Bell.pose(key))
	_measure("bell", bell, true)
	var reliquary := {"shrine_strain": func() -> Variant: return Works.shrine(0.12), "shrine_burst": func() -> Variant: return Works.shrine(1.5), "shrine_cock": func() -> Variant: return Reliquary.body(0.0)}
	for key: String in Reliquary.THROWS:
		reliquary[key] = func() -> Variant: return Reliquary.throw(key)
	for key: String in Reliquary.POSES:
		reliquary[key] = func() -> Variant: return People.person(Reliquary.POSES[key])
	_measure("reliquary", reliquary, true)
	# What they were drawn with before (still the sealed fights' drawings).
	var people := People.list()
	people.merge(Works.list())
	var old := {}
	for key: String in people:
		if key.begins_with("inq_") or key.begins_with("ring") or key.begins_with("shrine") or key.begins_with("bear") or key.begins_with("heave") or key == "staff":
			var held: Variant = people[key]
			old[key] = func() -> Variant: return held
	_measure("old", old, false, 1)
	print("CHURCH CUTS %s over=%d" % ["PASS" if _bad == 0 else "FAIL", _bad])
	return _bad == 0


func _measure(kind: String, cuts: Dictionary, judged: bool, goes := 3) -> void:
	var worst_ms := 0.0
	var worst_key := ""
	var most_tris := 0
	var most_key := ""
	for key: String in cuts:
		var best := INF
		var tris := 0
		for go in goes:
			var from := Time.get_ticks_usec()
			var s: Variant = cuts[key].call()
			s.prepare()
			var m: ArrayMesh = s.mesh(_cast)
			best = minf(best, (Time.get_ticks_usec() - from) / 1000.0)
			tris = _triangles(m)
		print("CUT %s key=%s ms=%.2f tris=%d" % [kind, key, best, tris])
		if best > worst_ms:
			worst_ms = best
			worst_key = key
		if tris > most_tris:
			most_tris = tris
			most_key = key
		if judged and (best > MOST_MS or tris > MOST_TRIS):
			_bad += 1
			print("CUT OVER %s key=%s ms=%.2f tris=%d" % [kind, key, best, tris])
	print("CUTS %s drawings=%d worst_ms=%.2f (%s) most_tris=%d (%s)" % [kind, cuts.size(), worst_ms, worst_key, most_tris, most_key])


func _triangles(m: ArrayMesh) -> int:
	var n := 0
	for k in m.get_surface_count():
		var arrays := m.surface_get_arrays(k)
		var index: Variant = arrays[Mesh.ARRAY_INDEX]
		n += (index.size() if index != null and index.size() > 0 else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n
